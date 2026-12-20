//! dbq-df: the DataFusion side of dbq.
//!
//! DataFusion is a library, so nothing in it is changed: this program links it, reads the plans it makes and gives
//! it plans back. One process serves requests, one JSON object per line on stdin, one answer per line on stdout:
//!
//!   {"op":"describe","sql":S,"threads":N}       DataFusion's own plan of S as the description that
//!                                               proto/duck/engine.py lifts (scans with their restrictions, blocks of
//!                                               inner joins with their key equalities, everything else as fences,
//!                                               and the arrangement DataFusion chose for every block)
//!   {"op":"run","sql":S,"threads":N,"trees":T,"reps":K,"timeout":SEC,"out":FILE}
//!                                               execute S under the arrangement T (null: DataFusion's own plan),
//!                                               K times, a fresh physical plan each time; only the execution is
//!                                               timed; the rows of the last one go to FILE (Arrow IPC)
//!   {"op":"explain","sql":S,"threads":N,"trees":T}   the physical plan that `run` would execute, as text
//!   {"op":"tables"}                             the registered tables and their row counts
//!   any request may carry "settings":{KEY:VALUE}  configuration options of DataFusion set for that request only
//!                                               (e.g. "datafusion.optimizer.prefer_hash_join":"false")
//!   {"op":"judge_plan","sql":S,"threads":N,"plan":P}   a physical plan of S written by another tool (DBPlanBench's
//!                                               format), against DataFusion's own plan of S: DataFusion's rule
//!                                               `SanityCheckPlan`, every operator outside the blocks the same, and
//!                                               the arrangement of every block with the keys of its joins, written as
//!                                               the description writes DataFusion's own arrangement, for the check
//!   {"op":"succinct","sql":S,"threads":N}       DataFusion's own plan of S in DBPlanBench's format (as its PLAN
//!                                               operation writes it, without the shortened copy of the scans)
//!   {"op":"run_plan","plan":P,"threads":N,"reps":K,"timeout":SEC,"out":FILE}
//!                                               execute a plan in DBPlanBench's format K times, read back afresh
//!                                               each time (a hash join keeps its build side in the plan object);
//!                                               only the execution is timed, as `run` times it
//!
//! Semantics are read from the optimized logical plan, where columns have qualified names. A block is a maximal
//! tree of inner joins on column equalities (through projections that only select columns); its inputs are its
//! leaves: scans of base tables with their filters, or anything else (a derived table), which is a fence.
//!
//! The arrangement is read from the physical plan. DataFusion fixes the join tree in its logical plan and chooses
//! the build side (the left input of a hash join) and the mode of every hash join in one rule of its physical
//! optimizer, `join_selection`. The rules are run here one by one, as DataFusion runs them; around that rule the
//! leaves of the blocks carry a mark, so that the sides it chose can be read.
//!
//! An arrangement is imposed in the same pipeline: the joins of a block are rebuilt in the logical plan in the tree
//! asked for (its build side as the left input; keys derived from the key equalities of the block, see `derive`),
//! DataFusion's own rule prunes the columns again (`optimize_projections`), its planner makes the physical plan,
//! and `join_selection` runs with the rebuilt joins hidden from it, so that it decides every other join as it
//! does in its own plan. Every other rule of the physical optimizer runs unchanged.
//!
//! An arrangement T is a list with one tree per block, in the order of the description's blocks; a tree is a leaf
//! number or {"l": probe side, "r": build side, "mode": null | "collect_left" | "partitioned"}.

use std::any::Any;
use std::collections::{BTreeMap, BTreeSet, HashMap};
use std::fmt;
use std::io::{BufRead, Write};
use std::sync::Arc;
use std::time::{Duration, Instant};

use datafusion::arrow::datatypes::DataType;
use datafusion::arrow::ipc::writer::FileWriter;
use datafusion::common::tree_node::{Transformed, TransformedResult, TreeNode};
use datafusion::common::{Column, DataFusionError, Result, Statistics};
use datafusion::execution::session_state::{SessionState, SessionStateBuilder};
use datafusion::execution::{SendableRecordBatchStream, TaskContext};
use datafusion::logical_expr::logical_plan::builder::build_join_schema;
use datafusion::logical_expr::utils::{conjunction, split_conjunction};
use datafusion::logical_expr::{Expr, Join, JoinConstraint, JoinType, LogicalPlan, Operator, Projection};
use datafusion::optimizer::optimize_projections::OptimizeProjections;
use datafusion::optimizer::{OptimizerContext, OptimizerRule};
use datafusion::physical_plan::joins::{CrossJoinExec, HashJoinExec, NestedLoopJoinExec, PartitionMode, SortMergeJoinExec, SymmetricHashJoinExec};
use datafusion::physical_plan::coalesce_batches::CoalesceBatchesExec;
use datafusion::physical_plan::coalesce_partitions::CoalescePartitionsExec;
use datafusion::physical_plan::filter::FilterExec;
use datafusion::physical_plan::aggregates::AggregateExec;
use datafusion::physical_plan::windows::{BoundedWindowAggExec, WindowAggExec, WindowUDFExpr};
use datafusion::physical_expr::window::{PlainAggregateWindowExpr, SlidingAggregateWindowExpr, StandardWindowExpr, WindowExpr};
use datafusion::physical_plan::limit::{GlobalLimitExec, LocalLimitExec};
use datafusion::physical_plan::sorts::sort::SortExec;
use datafusion::physical_plan::sorts::sort_preserving_merge::SortPreservingMergeExec;
use datafusion::common::JoinSide;
use datafusion::physical_expr::split_conjunction as split_physical;
use datafusion::physical_plan::expressions::Column as PCol;
use datafusion::physical_plan::expressions::{BinaryExpr, InListExpr, IsNotNullExpr, IsNullExpr, LikeExpr, Literal as PLit, NotExpr};
use datafusion::physical_plan::PhysicalExpr;
use datafusion::physical_plan::projection::ProjectionExec;
use datafusion::physical_plan::repartition::RepartitionExec;
use datafusion_proto::physical_plan::{AsExecutionPlan, DefaultPhysicalExtensionCodec};
use datafusion_proto::protobuf::PhysicalPlanNode;
use datafusion::physical_plan::{collect, displayable, DisplayAs, DisplayFormatType, ExecutionPlan, PlanProperties};
use datafusion::prelude::*;
use serde_json::{json, Value};

#[global_allocator]
static GLOBAL: mimalloc::MiMalloc = mimalloc::MiMalloc;

fn refused<T>(why: impl Into<String>) -> Result<T> {
    Err(DataFusionError::Plan(why.into()))
}

// ---------------------------------------------------------------- two nodes that live around `join_selection` only

/// A mark on a leaf of a block: one input, everything passed through.
#[derive(Debug)]
struct Tag {
    id: usize,
    inner: Arc<dyn ExecutionPlan>,
}

/// A hash join that `join_selection` is not to decide: it does not see a HashJoinExec.
#[derive(Debug)]
struct Held {
    join: Arc<dyn ExecutionPlan>,
}

macro_rules! passthrough {
    ($t:ty, $field:ident, $name:expr, $kids:expr, $new:expr) => {
        impl DisplayAs for $t {
            fn fmt_as(&self, _t: DisplayFormatType, f: &mut fmt::Formatter) -> fmt::Result {
                write!(f, $name)
            }
        }
        impl ExecutionPlan for $t {
            fn name(&self) -> &str {
                $name
            }
            fn as_any(&self) -> &dyn Any {
                self
            }
            fn properties(&self) -> &PlanProperties {
                self.$field.properties()
            }
            fn children(&self) -> Vec<&Arc<dyn ExecutionPlan>> {
                $kids(self)
            }
            fn with_new_children(self: Arc<Self>, children: Vec<Arc<dyn ExecutionPlan>>) -> Result<Arc<dyn ExecutionPlan>> {
                $new(&self, children)
            }
            fn execute(&self, _partition: usize, _context: Arc<TaskContext>) -> Result<SendableRecordBatchStream> {
                refused(concat!($name, " is not executed"))
            }
            fn statistics(&self) -> Result<Statistics> {
                self.$field.statistics()
            }
        }
    };
}
fn tag_kids(s: &Tag) -> Vec<&Arc<dyn ExecutionPlan>> {
    vec![&s.inner]
}
fn tag_new(s: &Tag, mut c: Vec<Arc<dyn ExecutionPlan>>) -> Result<Arc<dyn ExecutionPlan>> {
    Ok(Arc::new(Tag { id: s.id, inner: c.remove(0) }))
}
fn held_kids(s: &Held) -> Vec<&Arc<dyn ExecutionPlan>> {
    s.join.children()
}
fn held_new(s: &Held, c: Vec<Arc<dyn ExecutionPlan>>) -> Result<Arc<dyn ExecutionPlan>> {
    Ok(Arc::new(Held { join: Arc::clone(&s.join).with_new_children(c)? }))
}
passthrough!(Tag, inner, "DbqTag", tag_kids, tag_new);
passthrough!(Held, join, "DbqHeld", held_kids, held_new);

fn is_join(p: &Arc<dyn ExecutionPlan>) -> bool {
    let a = p.as_any();
    a.is::<HashJoinExec>() || a.is::<NestedLoopJoinExec>() || a.is::<CrossJoinExec>() || a.is::<SortMergeJoinExec>() || a.is::<SymmetricHashJoinExec>()
}

fn rows_of(p: &Arc<dyn ExecutionPlan>) -> Value {
    match p.statistics() {
        Ok(s) => s.num_rows.get_value().map(|v| json!(*v as f64)).unwrap_or(Value::Null),
        Err(_) => Value::Null,
    }
}

// ---------------------------------------------------------------- the logical plan, read

fn ptr(p: &LogicalPlan) -> usize {
    p as *const LogicalPlan as usize
}

fn type_name(t: &DataType) -> String {
    match t {
        DataType::Int8 | DataType::Int16 | DataType::Int32 | DataType::UInt8 | DataType::UInt16 => "INTEGER".into(),
        DataType::Int64 | DataType::UInt32 | DataType::UInt64 => "BIGINT".into(),
        DataType::Utf8 | DataType::LargeUtf8 | DataType::Utf8View => "VARCHAR".into(),
        DataType::Decimal128(_, _) | DataType::Decimal256(_, _) => "DECIMAL".into(),
        DataType::Float64 => "DOUBLE".into(),
        DataType::Float32 | DataType::Float16 => "FLOAT".into(),
        DataType::Date32 | DataType::Date64 => "DATE".into(),
        DataType::Boolean => "BOOLEAN".into(),
        DataType::Timestamp(_, _) => "TIMESTAMP".into(),
        other => format!("{other:?}").chars().filter(|c| c.is_ascii_alphanumeric()).collect::<String>().to_uppercase(),
    }
}

/// A projection that only selects columns: no decision and no computation, so a block reads through it.
fn pure(p: &LogicalPlan) -> bool {
    matches!(p, LogicalPlan::Projection(pr) if pr.expr.iter().all(|e| matches!(e, Expr::Column(_))))
}

fn skip_pure(mut p: &LogicalPlan) -> &LogicalPlan {
    while pure(p) {
        p = p.inputs()[0];
    }
    p
}

/// An expression that cannot fail and reads only columns and constants: a comparison, a test for NULL, a LIKE, a
/// list of constants, and their conjunctions. A join whose residual condition is anything else stays where it is.
fn total(e: &Expr) -> bool {
    match e {
        Expr::Column(_) | Expr::Literal(_) => true,
        Expr::BinaryExpr(b) => {
            matches!(b.op, Operator::Eq | Operator::NotEq | Operator::Lt | Operator::LtEq | Operator::Gt | Operator::GtEq | Operator::And | Operator::Or)
                && total(&b.left)
                && total(&b.right)
        }
        Expr::Not(x) | Expr::IsNull(x) | Expr::IsNotNull(x) => total(x),
        Expr::Between(b) => total(&b.expr) && total(&b.low) && total(&b.high),
        Expr::Like(l) => total(&l.expr) && total(&l.pattern),
        Expr::InList(l) => total(&l.expr) && l.list.iter().all(total),
        _ => false,
    }
}

fn block_join(j: &Join) -> bool {
    j.join_type == JoinType::Inner
        && !j.on.is_empty()
        && !j.null_equals_null
        && j.on.iter().all(|(a, b)| matches!(a, Expr::Column(_)) && matches!(b, Expr::Column(_)))
        && j.filter.as_ref().map(total).unwrap_or(true)
}

/// A scan of a base table with what the plan puts directly on it: (alias, the scan, its filters), or None.
fn base_chain(p: &LogicalPlan) -> Option<(Option<String>, &datafusion::logical_expr::TableScan, Vec<&Expr>)> {
    let (mut alias, mut filters, mut n) = (None, vec![], p);
    loop {
        match n {
            LogicalPlan::SubqueryAlias(s) => {
                if alias.is_none() {
                    alias = Some(s.alias.table().to_string());
                }
                n = &s.input;
            }
            LogicalPlan::Projection(_) if pure(n) => n = n.inputs()[0],
            LogicalPlan::Filter(f) => {
                filters.extend(split_conjunction(&f.predicate));
                n = &f.input;
            }
            LogicalPlan::TableScan(t) if t.fetch.is_none() => {
                filters.extend(t.filters.iter().flat_map(split_conjunction));
                return Some((alias, t, filters));
            }
            _ => return None,
        }
    }
}

#[derive(Clone, Debug)]
struct Col {
    leaf: usize,
    text: String,
    col: Column,
}

struct BJoin {
    left: BTreeSet<usize>,
    right: BTreeSet<usize>,
    on: Vec<(Col, Col)>,
    side_leaf: [Option<usize>; 2],
}

struct Block<'a> {
    root: &'a LogicalPlan,
    leaves: Vec<(usize, bool, &'a LogicalPlan)>,
    joins: Vec<BJoin>,
    equalities: Vec<(Col, Col)>,
    filters: Vec<(Expr, BTreeSet<usize>, String)>,
    order: (usize, usize),
}

enum Shape<'a> {
    Scan(usize),
    Block(usize),
    Op(&'a LogicalPlan, Vec<Shape<'a>>),
}

enum Origin {
    Base(usize, String),
    Derived(usize, usize),
    Local,
}

#[derive(Default)]
struct Analysis<'a> {
    scans: Vec<Value>,
    scan_at: HashMap<usize, usize>,
    derived_at: HashMap<usize, usize>,
    blocks: Vec<Block<'a>>,
    block_at: HashMap<usize, usize>,
    join_role: HashMap<usize, (usize, usize)>,
    n_joins: usize,
    top_id: usize,
    shape_of_leaf: HashMap<usize, Shape<'a>>,
}

/// First pass: the scans and the derived tables in the order in which the plan is walked, so that they can be
/// numbered by something that does not depend on the arrangement (scans by alias, derived tables by their scans).
#[derive(Default)]
struct Survey {
    scans: Vec<(usize, String, String)>,
    derived: Vec<(usize, usize, usize)>,
}

/// An operator of a fence: not a scan with its filters and not a join of a block.
fn is_op(p: &LogicalPlan) -> bool {
    base_chain(p).is_none() && !matches!(p, LogicalPlan::Join(j) if block_join(j))
}

impl Survey {
    fn walk(&mut self, p: &LogicalPlan) {
        if let Some((alias, scan, _)) = base_chain(p) {
            let table = scan.table_name.table().to_string();
            self.scans.push((ptr(p), alias.unwrap_or_else(|| table.clone()), table));
            return;
        }
        if let LogicalPlan::Join(j) = p {
            if block_join(j) {
                self.block(j);
                return;
            }
        }
        self.inside(p);
    }
    /// The inputs of an operator of a fence. Below an operator with several inputs every input that is an operator
    /// is a derived table, a fence of its own: no fence has more inputs than its top operator.
    fn inside(&mut self, p: &LogicalPlan) {
        let inputs = p.inputs();
        let cut = inputs.len() >= 2;
        for c in inputs {
            if cut && is_op(c) {
                self.derived_table(c);
            } else {
                self.walk(c);
            }
        }
    }
    fn derived_table(&mut self, c: &LogicalPlan) {
        let at = self.derived.len();
        self.derived.push((ptr(c), self.scans.len(), 0));
        self.inside(c);
        self.derived[at].2 = self.scans.len();
    }
    fn block(&mut self, j: &Join) {
        for side in [&j.left, &j.right] {
            let c = skip_pure(side);
            match c {
                LogicalPlan::Join(jj) if block_join(jj) => self.block(jj),
                _ if base_chain(c).is_some() => self.walk(c),
                _ => self.derived_table(c),
            }
        }
    }
}

impl<'a> Analysis<'a> {
    fn new(root: &'a LogicalPlan) -> Result<(Self, Shape<'a>)> {
        let mut s = Survey::default();
        s.walk(root);
        let mut a = Analysis::default();
        // scans: an alias met twice gets a number, then by alias
        let mut seen: HashMap<String, usize> = HashMap::new();
        let mut named: Vec<(String, usize)> = vec![];
        for (k, (_, alias, _)) in s.scans.iter().enumerate() {
            let n = seen.entry(alias.clone()).or_insert(0);
            *n += 1;
            named.push((if *n == 1 { alias.clone() } else { format!("{alias}_{n}") }, k));
        }
        named.sort();
        let mut index_of = vec![0usize; named.len()];
        for (i, (alias, k)) in named.iter().enumerate() {
            index_of[*k] = i;
            a.scan_at.insert(s.scans[*k].0, i);
            a.scans.push(json!({"index": i, "table": s.scans[*k].2, "alias": alias}));
        }
        let n = named.len();
        let mut ds: Vec<(Vec<usize>, usize)> = s
            .derived
            .iter()
            .enumerate()
            .map(|(k, (_, lo, hi))| {
                let mut below: Vec<usize> = (*lo..*hi).map(|x| index_of[x]).collect();
                below.sort();
                (below, k)
            })
            .collect();
        ds.sort();
        for (rank, (_, k)) in ds.iter().enumerate() {
            a.derived_at.insert(s.derived[*k].0, n + rank);
        }
        a.top_id = n + ds.len();
        let shape = a.shape(root)?;
        // the blocks in an order that does not depend on the arrangement: by their smallest scan
        let mut order: Vec<usize> = (0..a.blocks.len()).collect();
        order.sort_by_key(|b| a.blocks[*b].order);
        let mut blocks: Vec<Option<Block<'a>>> = std::mem::take(&mut a.blocks).into_iter().map(Some).collect();
        let mut renumber = vec![0usize; blocks.len()];
        for (new, old) in order.iter().enumerate() {
            renumber[*old] = new;
            a.blocks.push(blocks[*old].take().unwrap());
        }
        for v in a.block_at.values_mut() {
            *v = renumber[*v];
        }
        for v in a.join_role.values_mut() {
            v.0 = renumber[v.0];
        }
        fn fix(s: &mut Shape, renumber: &[usize]) {
            match s {
                Shape::Block(b) => *b = renumber[*b],
                Shape::Op(_, kids) => kids.iter_mut().for_each(|k| fix(k, renumber)),
                Shape::Scan(_) => {}
            }
        }
        let mut shape = shape;
        fix(&mut shape, &renumber);
        let mut leaves = std::mem::take(&mut a.shape_of_leaf);
        leaves.values_mut().for_each(|s| fix(s, &renumber));
        a.shape_of_leaf = leaves;
        Ok((a, shape))
    }

    /// Where the column at position `idx` of the output of `p` comes from.
    fn origin(&self, p: &LogicalPlan, idx: usize) -> Origin {
        if let Some(i) = self.scan_at.get(&ptr(p)) {
            return Origin::Base(*i, p.schema().field(idx).name().clone());
        }
        if let Some(n) = self.derived_at.get(&ptr(p)) {
            return Origin::Derived(*n, idx);
        }
        match p {
            LogicalPlan::Projection(pr) => match &pr.expr[idx] {
                Expr::Column(c) => match pr.input.schema().maybe_index_of_column(c) {
                    Some(i) => self.origin(&pr.input, i),
                    None => Origin::Local,
                },
                _ => Origin::Local,
            },
            LogicalPlan::SubqueryAlias(s) => self.origin(&s.input, idx),
            LogicalPlan::Filter(f) => self.origin(&f.input, idx),
            LogicalPlan::Sort(s) => self.origin(&s.input, idx),
            LogicalPlan::Limit(l) => self.origin(&l.input, idx),
            LogicalPlan::Join(j) => {
                let nl = j.left.schema().fields().len();
                match j.join_type {
                    JoinType::Inner | JoinType::Left | JoinType::Right | JoinType::Full => {
                        if idx < nl {
                            self.origin(&j.left, idx)
                        } else {
                            self.origin(&j.right, idx - nl)
                        }
                    }
                    JoinType::LeftSemi | JoinType::LeftAnti => self.origin(&j.left, idx),
                    JoinType::RightSemi | JoinType::RightAnti => self.origin(&j.right, idx),
                    _ => Origin::Local,
                }
            }
            _ => Origin::Local,
        }
    }

    fn col_of(&self, c: &Column, inputs: &[&LogicalPlan]) -> Option<(usize, String)> {
        for inp in inputs {
            if let Some(i) = inp.schema().maybe_index_of_column(c) {
                return match self.origin(inp, i) {
                    Origin::Base(s, name) => Some((s, format!("#{s}.{name}"))),
                    Origin::Derived(n, k) => Some((n, format!("#{n}.c{k}"))),
                    Origin::Local => None,
                };
            }
        }
        None
    }

    /// An expression of an operator over `inputs`, with every column that a scan or a derived table hands up
    /// written as `#leaf.column`; a column computed in the same fence keeps its name.
    fn text(&self, e: &Expr, inputs: &[&LogicalPlan]) -> String {
        let t = e.clone().transform(|x| match x {
            Expr::Column(c) => match self.col_of(&c, inputs) {
                Some((_, t)) => Ok(Transformed::yes(Expr::Column(Column::new_unqualified(t)))),
                None => Ok(Transformed::no(Expr::Column(c))),
            },
            other => Ok(Transformed::no(other)),
        });
        match t.data() {
            Ok(x) => format!("{x}"),
            Err(_) => format!("{e}"),
        }
    }

    fn shape(&mut self, p: &'a LogicalPlan) -> Result<Shape<'a>> {
        if let Some((_, scan, filters)) = base_chain(p) {
            let i = self.scan_at[&ptr(p)];
            let mut restrictions: Vec<String> = vec![];
            for f in filters {
                let t = f.clone().transform(|x| match x {
                    Expr::Column(c) => Ok(Transformed::yes(Expr::Column(Column::new_unqualified(format!("#{i}.{}", c.name))))),
                    other => Ok(Transformed::no(other)),
                });
                let s = format!("{}", t.data()?);
                if !restrictions.contains(&s) {
                    restrictions.push(s);
                }
            }
            let cols: Vec<Value> = scan.projected_schema.fields().iter().map(|f| json!([f.name(), type_name(f.data_type())])).collect();
            self.scans[i]["restrictions"] = json!(restrictions);
            self.scans[i]["columns"] = json!(cols);
            return Ok(Shape::Scan(i));
        }
        if let LogicalPlan::Join(j) = p {
            if block_join(j) {
                let me = self.n_joins;
                self.n_joins += 1;
                let bi = self.blocks.len();
                self.blocks.push(Block { root: p, leaves: vec![], joins: vec![], equalities: vec![], filters: vec![], order: (usize::MAX, me) });
                self.block_at.insert(ptr(p), bi);
                self.block_join(j, me, bi)?;
                let b = &mut self.blocks[bi];
                b.leaves.sort_by_key(|l| l.0);
                b.order.0 = b.leaves.iter().filter(|l| l.1).map(|l| l.0).min().unwrap_or(usize::MAX - 1);
                return Ok(Shape::Block(bi));
            }
        }
        self.op_shape(p)
    }

    /// An operator of a fence and what is below it. A join that is not a join of a block is counted here: the
    /// joins of the logical plan and those of the physical plan are matched by their number in pre-order.
    fn op_shape(&mut self, p: &'a LogicalPlan) -> Result<Shape<'a>> {
        if matches!(p, LogicalPlan::Join(_)) {
            self.n_joins += 1;
        }
        let mut kids = vec![];
        for c in p.inputs() {
            kids.push(self.shape(c)?);
        }
        Ok(Shape::Op(p, kids))
    }

    /// One join of a block, numbered `me` among the joins of the plan in pre-order; returns the leaves below it.
    fn block_join(&mut self, j: &'a Join, me: usize, bi: usize) -> Result<BTreeSet<usize>> {
        let ji = self.blocks[bi].joins.len();
        self.blocks[bi].joins.push(BJoin { left: BTreeSet::new(), right: BTreeSet::new(), on: vec![], side_leaf: [None, None] });
        self.join_role.insert(me, (bi, ji));
        let mut sets = [BTreeSet::new(), BTreeSet::new()];
        for (k, side) in [&j.left, &j.right].into_iter().enumerate() {
            let c = skip_pure(side);
            match c {
                LogicalPlan::Join(jj) if block_join(jj) => {
                    let no = self.n_joins;
                    self.n_joins += 1;
                    sets[k] = self.block_join(jj, no, bi)?;
                }
                _ => {
                    let (id, base) = match self.scan_at.get(&ptr(c)) {
                        Some(i) => (*i, true),
                        None => (self.derived_at[&ptr(c)], false),
                    };
                    let shape = if base { self.shape(c)? } else { self.op_shape(c)? };
                    self.shape_of_leaf.insert(id, shape);
                    self.blocks[bi].leaves.push((id, base, c));
                    self.blocks[bi].joins[ji].side_leaf[k] = Some(id);
                    sets[k].insert(id);
                }
            }
        }
        let inputs = [j.left.as_ref(), j.right.as_ref()];
        let mut on = vec![];
        for (a, b) in &j.on {
            let (Expr::Column(ca), Expr::Column(cb)) = (a, b) else { unreachable!() };
            let (Some((la, ta)), Some((lb, tb))) = (self.col_of(ca, &inputs[..1]), self.col_of(cb, &inputs[1..])) else {
                return refused(format!("a join key that no leaf of its block hands up: {a} = {b}"));
            };
            on.push((Col { leaf: la, text: ta, col: ca.clone() }, Col { leaf: lb, text: tb, col: cb.clone() }));
        }
        let mut filters = vec![];
        if let Some(f) = &j.filter {
            for c in split_conjunction(f) {
                let mut used = BTreeSet::new();
                for col in c.column_refs() {
                    match self.col_of(col, &inputs) {
                        Some((leaf, _)) => {
                            used.insert(leaf);
                        }
                        None => return refused(format!("a join condition reads a column that no leaf of its block hands up: {c}")),
                    }
                }
                filters.push((c.clone(), used, self.text(c, &inputs)));
            }
        }
        let b = &mut self.blocks[bi];
        b.equalities.extend(on.iter().cloned());
        b.filters.extend(filters);
        b.joins[ji].left = sets[0].clone();
        b.joins[ji].right = sets[1].clone();
        b.joins[ji].on = on;
        Ok(sets[0].union(&sets[1]).cloned().collect())
    }

    // -------------------------------------------------- the description

    fn describe_shape(&self, s: &Shape, derived: Option<usize>) -> Value {
        match s {
            Shape::Scan(i) => json!({"scan": i}),
            Shape::Block(b) => {
                let inputs: Vec<Value> = self.blocks[*b]
                    .leaves
                    .iter()
                    .map(|(id, base, _)| self.describe_shape(&self.shape_of_leaf[id], if *base { None } else { Some(*id) }))
                    .collect();
                json!({"block": b, "inputs": inputs})
            }
            Shape::Op(p, kids) => {
                let inputs = p.inputs();
                let fields = p.schema().fields();
                let (mut exprs, mut extra) = (vec![], serde_json::Map::new());
                let name: String = format!("{p:?}").split(|c: char| !c.is_ascii_alphanumeric()).next().unwrap_or("").to_string();
                let mut op = match p {
                    LogicalPlan::Projection(_) => "PROJECTION".to_string(),
                    LogicalPlan::Aggregate(_) => "AGGREGATE".to_string(),
                    LogicalPlan::Join(_) => "JOIN".to_string(),
                    _ => name.to_uppercase(),
                };
                if op.is_empty() {
                    op = "OPERATOR".into();
                }
                match p {
                    LogicalPlan::Projection(pr) => {
                        for (e, f) in pr.expr.iter().zip(fields.iter()) {
                            exprs.push(json!([self.text(e, &inputs), f.name(), type_name(f.data_type())]));
                        }
                    }
                    LogicalPlan::Aggregate(ag) => {
                        for (e, f) in ag.group_expr.iter().chain(ag.aggr_expr.iter()).zip(fields.iter()) {
                            exprs.push(json!([self.text(e, &inputs), f.name(), type_name(f.data_type())]));
                        }
                        extra.insert("groups".into(), json!(ag.group_expr.len()));
                    }
                    other => {
                        exprs.push(json!([format!("{}", other.display()), "", "VARCHAR"]));
                        if let LogicalPlan::Join(j) = other {
                            extra.insert("join".into(), json!(format!("{:?}", j.join_type).to_uppercase()));
                        }
                    }
                }
                let defs: Vec<Value> = match derived {
                    Some(n) => fields.iter().enumerate().map(|(k, f)| json!([format!("#{n}.c{k}"), type_name(f.data_type())])).collect(),
                    None => vec![],
                };
                // an input that is a derived table (below an operator with several inputs): a fence of its own
                let children: Vec<Value> = kids
                    .iter()
                    .map(|k| match k {
                        Shape::Op(kp, _) => match self.derived_at.get(&ptr(kp)) {
                            Some(n) => {
                                let mut v = self.describe_shape(k, Some(*n));
                                v["cut"] = json!(true);
                                v
                            }
                            None => self.describe_shape(k, None),
                        },
                        _ => self.describe_shape(k, None),
                    })
                    .collect();
                let mut v = json!({"op": op, "exprs": exprs, "defs": defs, "children": children});
                for (k, x) in extra {
                    v[k] = x;
                }
                v
            }
        }
    }

    fn describe(&self, shape: &Shape, arrangements: &[Arr]) -> Result<Value> {
        let mut plan = self.describe_shape(shape, None);
        if plan.get("op").is_some() {
            // the top fence defines the result columns under the number that follows the derived tables
            let n = self.top_id;
            let fields: Vec<String> = match shape {
                Shape::Op(p, _) => p.schema().fields().iter().map(|f| type_name(f.data_type())).collect(),
                _ => vec![],
            };
            plan["defs"] = json!(fields.iter().enumerate().map(|(k, t)| json!([format!("#{n}.c{k}"), t])).collect::<Vec<_>>());
            plan["defs"] = json!([]);
        }
        let mut by_leaves: HashMap<BTreeSet<usize>, &Arr> = HashMap::new();
        for a in arrangements {
            by_leaves.insert(a.leaves(), a);
        }
        let (mut blocks, mut arrs, mut texts) = (vec![], vec![], vec![]);
        let mut scan_rows: BTreeMap<String, Value> = (0..self.scans.len()).map(|i| (i.to_string(), Value::Null)).collect();
        for b in &self.blocks {
            let ids: BTreeSet<usize> = b.leaves.iter().map(|l| l.0).collect();
            let Some(a) = by_leaves.get(&ids) else {
                return refused("a block of the logical plan has no tree of hash joins in the physical plan");
            };
            blocks.push(json!({
                "leaves": b.leaves.iter().map(|(id, base, _)| json!({"id": id, "base": base})).collect::<Vec<_>>(),
                "equalities": b.equalities.iter().map(|(x, y)| json!([x.text, y.text])).collect::<Vec<_>>(),
                "filters": b.filters.iter().map(|f| f.2.clone()).collect::<Vec<_>>(),
            }));
            let tree = a.json(b, &mut scan_rows)?;
            texts.push(a.text());
            arrs.push(json!({"tree": tree, "arrangement": a.text(), "shared": false}));
        }
        Ok(json!({"ok": true, "leaves": self.scans, "blocks": blocks, "plan": plan, "arrangements": arrs, "arrangement": texts.join(";"),
                  "scans": scan_rows, "fixed": [], "tops": [], "optimizations": 1}))
    }

    // -------------------------------------------------- an arrangement imposed: the logical plan rebuilt

    fn rebuild(&self, p: &LogicalPlan, trees: &[Value], mine: &mut HashMap<usize, Spec>) -> Result<LogicalPlan> {
        if let Some(bi) = self.block_at.get(&ptr(p)) {
            let b = &self.blocks[*bi];
            let Some(tree) = trees.get(*bi) else { return refused("fewer trees than the plan has blocks") };
            let mut leaves = BTreeMap::new();
            for (id, base, plan) in &b.leaves {
                leaves.insert(*id, Arc::new(if *base { (*plan).clone() } else { self.rebuild_inputs(plan, trees, mine)? }));
            }
            let mut tied = Tied::default();
            let mut classes = Tied::default();
            for (x, y) in &b.equalities {
                classes.union(&x.text, &y.text);
            }
            let mut members: BTreeMap<String, Vec<Col>> = BTreeMap::new();
            let mut seen = BTreeSet::new();
            for c in b.equalities.iter().flat_map(|(x, y)| [x, y]) {
                if seen.insert(c.text.clone()) {
                    members.entry(classes.find(&c.text)).or_default().push(c.clone());
                }
            }
            let mut st = Build { b, leaves, tied: &mut tied, classes: members.into_values().collect(), placed: vec![false; b.filters.len()], used: BTreeSet::new(), mine };
            let (plan, got) = st.tree(tree)?;
            let want: BTreeSet<usize> = b.leaves.iter().map(|l| l.0).collect();
            if got != want {
                return refused(format!("the tree names the leaves {got:?}, the block has {want:?}"));
            }
            if st.placed.iter().any(|x| !x) {
                return refused("a condition of the block found no join");
            }
            for class in &st.classes {
                let first = st.tied.find(&class[0].text);
                if class.iter().any(|c| st.tied.find(&c.text) != first) {
                    return refused("a key equality of the block is applied by no join of the tree");
                }
            }
            let exprs: Vec<Expr> = p.schema().columns().into_iter().map(Expr::Column).collect();
            return Ok(LogicalPlan::Projection(Projection::try_new(exprs, plan)?));
        }
        self.rebuild_inputs(p, trees, mine)
    }

    fn rebuild_inputs(&self, p: &LogicalPlan, trees: &[Value], mine: &mut HashMap<usize, Spec>) -> Result<LogicalPlan> {
        let inputs = p.inputs();
        if inputs.is_empty() {
            return Ok(p.clone());
        }
        let mut new = vec![];
        for c in inputs {
            new.push(self.rebuild(c, trees, mine)?);
        }
        p.with_new_exprs(p.expressions(), new)
    }
}

/// What is asked of a rebuilt join: its mode (None: DataFusion's threshold), and whether the logical join has the
/// probe side as its left input, as DataFusion's own logical plan has it for the same two inputs; the physical
/// join is then swapped the way `join_selection` swaps one, so that an arrangement that is DataFusion's own gives
/// DataFusion's own physical plan.
#[derive(Clone, Copy, Debug)]
struct Spec {
    mode: Option<PartitionMode>,
    swap: bool,
}

/// Which columns the joins made so far have made equal.
#[derive(Default)]
struct Tied {
    parent: HashMap<String, String>,
}

impl Tied {
    fn find(&mut self, x: &str) -> String {
        let p = self.parent.get(x).cloned().unwrap_or_else(|| x.to_string());
        if p == x {
            return p;
        }
        let r = self.find(&p);
        self.parent.insert(x.to_string(), r.clone());
        r
    }
    fn union(&mut self, a: &str, b: &str) {
        let (ra, rb) = (self.find(a), self.find(b));
        if ra != rb {
            self.parent.insert(ra, rb);
        }
    }
}

struct Build<'x, 'a> {
    b: &'x Block<'a>,
    leaves: BTreeMap<usize, Arc<LogicalPlan>>,
    tied: &'x mut Tied,
    classes: Vec<Vec<Col>>,
    placed: Vec<bool>,
    used: BTreeSet<usize>,
    mine: &'x mut HashMap<usize, Spec>,
}

impl Build<'_, '_> {
    fn tree(&mut self, t: &Value) -> Result<(Arc<LogicalPlan>, BTreeSet<usize>)> {
        if let Some(id) = t.as_u64() {
            let id = id as usize;
            let Some(p) = self.leaves.get(&id) else { return refused(format!("the block has no leaf {id}")) };
            if !self.used.insert(id) {
                return refused(format!("the tree names leaf {id} twice"));
            }
            return Ok((Arc::clone(p), BTreeSet::from([id])));
        }
        let (Some(l), Some(r)) = (t.get("l"), t.get("r")) else { return refused("a tree is a leaf number or {l, r, mode}") };
        let mode = match t.get("mode").and_then(|m| m.as_str()) {
            None => None,
            Some("collect_left") => Some(PartitionMode::CollectLeft),
            Some("partitioned") => Some(PartitionMode::Partitioned),
            Some(other) => return refused(format!("mode `{other}`: collect_left or partitioned")),
        };
        let (probe, pl) = self.tree(l)?;
        let (build, bl) = self.tree(r)?;
        // DataFusion builds the hash table on the left input of a hash join
        let swap = self.b.joins.iter().any(|j| j.left == pl && j.right == bl);
        let (left, ls, right, rs) = if swap { (probe, &pl, build, &bl) } else { (build, &bl, probe, &pl) };
        let on = self.derive(ls, rs);
        if on.is_empty() {
            return refused(format!("no key equality between {bl:?} and {pl:?}: that would be a cross product"));
        }
        let all: BTreeSet<usize> = bl.union(&pl).cloned().collect();
        let mut residual = vec![];
        for (k, (e, used, _)) in self.b.filters.iter().enumerate() {
            if !self.placed[k] && used.is_subset(&all) {
                self.placed[k] = true;
                residual.push(e.clone());
            }
        }
        let schema = build_join_schema(left.schema(), right.schema(), &JoinType::Inner)?;
        let join = Arc::new(LogicalPlan::Join(Join {
            left,
            right,
            on,
            filter: conjunction(residual),
            join_type: JoinType::Inner,
            join_constraint: JoinConstraint::On,
            schema: Arc::new(schema),
            null_equals_null: false,
        }));
        self.mine.insert(Arc::as_ptr(&join) as usize, Spec { mode, swap });
        Ok((join, all))
    }

    /// The keys of a join of `left` and `right`. First every key equality of the query that has a column on each
    /// side: DataFusion itself applies an equality at the join where its two columns meet, so a tree that is
    /// DataFusion's own gets DataFusion's own keys. Then, for every class of equal columns, pairs across the two
    /// sides until nothing more can be tied: the keys of a join whose inputs the query connects only through a
    /// third table (a.k = b.k and b.k = c.k give a join of a and c its key), where DataFusion would have none.
    fn derive(&mut self, left: &BTreeSet<usize>, right: &BTreeSet<usize>) -> Vec<(Expr, Expr)> {
        let mut on: Vec<(Expr, Expr)> = vec![];
        for (a, b) in &self.b.equalities {
            let (x, y) = if left.contains(&a.leaf) && right.contains(&b.leaf) {
                (a, b)
            } else if left.contains(&b.leaf) && right.contains(&a.leaf) {
                (b, a)
            } else {
                continue;
            };
            self.tied.union(&x.text, &y.text);
            let pair = (Expr::Column(x.col.clone()), Expr::Column(y.col.clone()));
            if !on.contains(&pair) {
                on.push(pair);
            }
        }
        for class in &self.classes {
            loop {
                let mut found = None;
                'search: for x in class.iter().filter(|c| left.contains(&c.leaf)) {
                    for y in class.iter().filter(|c| right.contains(&c.leaf)) {
                        if self.tied.find(&x.text) != self.tied.find(&y.text) {
                            found = Some((x, y));
                            break 'search;
                        }
                    }
                }
                let Some((x, y)) = found else { break };
                self.tied.union(&x.text, &y.text);
                on.push((Expr::Column(x.col.clone()), Expr::Column(y.col.clone())));
            }
        }
        on
    }
}

// ---------------------------------------------------------------- the physical plan

/// The tree of hash joins DataFusion made of a block, read after `join_selection`.
enum Arr {
    Leaf(usize, Value),
    Join { build: Box<Arr>, probe: Box<Arr>, mode: String, rows: Value },
}

impl Arr {
    fn leaves(&self) -> BTreeSet<usize> {
        match self {
            Arr::Leaf(i, _) => BTreeSet::from([*i]),
            Arr::Join { build, probe, .. } => build.leaves().union(&probe.leaves()).cloned().collect(),
        }
    }
    fn text(&self) -> String {
        match self {
            Arr::Leaf(i, _) => i.to_string(),
            Arr::Join { build, probe, .. } => format!("({} {})", probe.text(), build.text()),
        }
    }
    fn json(&self, b: &Block, scan_rows: &mut BTreeMap<String, Value>) -> Result<Value> {
        match self {
            Arr::Leaf(i, rows) => {
                if b.leaves.iter().any(|l| l.0 == *i && l.1) {
                    scan_rows.insert(i.to_string(), rows.clone());
                }
                Ok(json!({"leaf": i, "rows": rows}))
            }
            Arr::Join { build, probe, mode, rows } => {
                let (bs, ps) = (build.leaves(), probe.leaves());
                let Some(j) = b.joins.iter().find(|j| (j.left == bs && j.right == ps) || (j.left == ps && j.right == bs)) else {
                    return refused("a hash join of the physical plan joins other inputs than any join of the logical plan");
                };
                let keys: Vec<Value> = j.on.iter().map(|(l, r)| if j.left == ps { json!([l.text, r.text]) } else { json!([r.text, l.text]) }).collect();
                Ok(json!({"left": probe.json(b, scan_rows)?, "right": build.json(b, scan_rows)?, "rows": rows, "keys": keys, "info": {"df_mode": mode}}))
            }
        }
    }
}

fn mode_name(m: &PartitionMode) -> &'static str {
    match m {
        PartitionMode::CollectLeft => "collect_left",
        PartitionMode::Partitioned => "partitioned",
        PartitionMode::Auto => "auto",
    }
}

fn read_block(p: &Arc<dyn ExecutionPlan>) -> Option<Arr> {
    if let Some(t) = p.as_any().downcast_ref::<Tag>() {
        // the mark of an input of a join that is no join of a block: nothing of a block is above it
        return if t.id == OUTSIDE { None } else { Some(Arr::Leaf(t.id, rows_of(&t.inner))) };
    }
    if p.as_any().is::<ProjectionExec>() {
        return read_block(p.children()[0]);
    }
    let hj = p.as_any().downcast_ref::<HashJoinExec>()?;
    if hj.join_type != JoinType::Inner {
        return None;
    }
    Some(Arr::Join { build: Box::new(read_block(&hj.left)?), probe: Box::new(read_block(&hj.right)?), mode: mode_name(&hj.mode).into(), rows: rows_of(p) })
}

fn find_blocks(p: &Arc<dyn ExecutionPlan>, out: &mut Vec<Arr>) {
    if p.as_any().is::<HashJoinExec>() {
        if let Some(a) = read_block(p) {
            out.push(a);
            fn below(p: &Arc<dyn ExecutionPlan>, out: &mut Vec<Arr>) {
                if let Some(t) = p.as_any().downcast_ref::<Tag>() {
                    find_blocks(&t.inner, out);
                } else {
                    p.children().into_iter().for_each(|c| below(c, out));
                }
            }
            below(p, out);
            return;
        }
    }
    p.children().into_iter().for_each(|c| find_blocks(c, out));
}

fn with_kids(p: &Arc<dyn ExecutionPlan>, kids: Vec<Arc<dyn ExecutionPlan>>) -> Result<Arc<dyn ExecutionPlan>> {
    if kids.is_empty() {
        Ok(Arc::clone(p))
    } else {
        Arc::clone(p).with_new_children(kids)
    }
}

const OUTSIDE: usize = usize::MAX;

/// The marks: every input of a join of a block that is a leaf of the block, and (OUTSIDE) every input of any other
/// join, so that a tree of hash joins is read as far as its block goes.
fn tag(a: &Analysis, p: &Arc<dyn ExecutionPlan>, no: &mut usize) -> Result<Arc<dyn ExecutionPlan>> {
    let role = if is_join(p) {
        *no += 1;
        a.join_role.get(&(*no - 1))
    } else {
        None
    };
    let mut kids = vec![];
    for (k, c) in p.children().into_iter().enumerate() {
        let t = tag(a, c, no)?;
        let id = match role {
            Some((bi, ji)) => a.blocks[*bi].joins[*ji].side_leaf[k],
            None if is_join(p) => Some(OUTSIDE),
            None => None,
        };
        kids.push(match id {
            Some(id) => Arc::new(Tag { id, inner: t }) as Arc<dyn ExecutionPlan>,
            None => t,
        });
    }
    if let Some(_) = role {
        let ok = p.as_any().downcast_ref::<HashJoinExec>().map(|h| h.join_type == JoinType::Inner).unwrap_or(false);
        if !ok {
            return refused("a join of a block is not an inner hash join in the physical plan");
        }
    }
    with_kids(p, kids)
}

fn strip(p: &Arc<dyn ExecutionPlan>) -> Result<Arc<dyn ExecutionPlan>> {
    if let Some(t) = p.as_any().downcast_ref::<Tag>() {
        return strip(&t.inner);
    }
    if let Some(h) = p.as_any().downcast_ref::<Held>() {
        let kids = h.join.children().into_iter().map(strip).collect::<Result<Vec<_>>>()?;
        return Arc::clone(&h.join).with_new_children(kids);
    }
    let kids = p.children().into_iter().map(strip).collect::<Result<Vec<_>>>()?;
    with_kids(p, kids)
}

/// The joins of an imposed arrangement, with their modes, hidden from `join_selection`. `specs`: per join of the
/// plan in pre-order, None for a join that is DataFusion's to decide.
fn hold(specs: &[Option<Spec>], p: &Arc<dyn ExecutionPlan>, no: &mut usize, bytes: usize, rows: usize) -> Result<Arc<dyn ExecutionPlan>> {
    let me = if is_join(p) {
        *no += 1;
        Some(*no - 1)
    } else {
        None
    };
    let kids = p.children().into_iter().map(|c| hold(specs, c, no, bytes, rows)).collect::<Result<Vec<_>>>()?;
    if let Some(Some(spec)) = me.and_then(|m| specs.get(m)) {
        let Some(hj) = p.as_any().downcast_ref::<HashJoinExec>() else { return refused("a join of the arrangement is not a hash join in the physical plan") };
        let build = if spec.swap { &kids[1] } else { &kids[0] };
        let mode = match spec.mode {
            Some(m) => m,
            // no mode asked for: DataFusion's own threshold for a build side that is collected into one hash table
            None if hj.mode == PartitionMode::Auto => {
                let small = match build.statistics() {
                    Ok(s) => match (s.total_byte_size.get_value(), s.num_rows.get_value()) {
                        (Some(b), _) => *b != 0 && *b < bytes,
                        (None, Some(r)) => *r != 0 && *r < rows,
                        _ => false,
                    },
                    Err(_) => false,
                };
                if small {
                    PartitionMode::CollectLeft
                } else {
                    PartitionMode::Partitioned
                }
            }
            None => hj.mode,
        };
        let new = HashJoinExec::try_new(Arc::clone(&kids[0]), Arc::clone(&kids[1]), hj.on.clone(), hj.filter.clone(), &hj.join_type, hj.projection.clone(), mode, hj.null_equals_null)?;
        if !spec.swap {
            return Ok(Arc::new(Held { join: Arc::new(new) }));
        }
        // as `join_selection` swaps: the join with its inputs exchanged, below a projection that restores the order
        let swapped = new.swap_inputs(mode)?;
        if swapped.as_any().is::<HashJoinExec>() {
            return Ok(Arc::new(Held { join: swapped }));
        }
        let inner = Arc::clone(swapped.children()[0]);
        if !swapped.as_any().is::<ProjectionExec>() || !inner.as_any().is::<HashJoinExec>() {
            return refused("a swapped join is not a projection over a hash join");
        }
        return swapped.with_new_children(vec![Arc::new(Held { join: inner })]);
    }
    with_kids(p, kids)
}

fn joins_of(p: &Arc<dyn ExecutionPlan>, out: &mut Vec<String>) {
    if is_join(p) {
        let mode = p.as_any().downcast_ref::<HashJoinExec>().map(|h| mode_name(&h.mode)).unwrap_or("");
        out.push(format!("{} {}", p.name(), mode));
    }
    p.children().into_iter().for_each(|c| joins_of(c, out));
}

// ---------------------------------------------------------------- a physical plan written by another tool

/// DBPlanBench's format of a physical plan read back: `structure` holds the nodes by number, each naming its inputs by
/// number, and `full_table_info` the scans. This is the function `execution_plan_from_succinct_json` of DBPlanBench's
/// patched datafusion-python (src/physical_plan.rs, Apache License 2.0), without its Python wrapper and with the same
/// choices: one input becomes `input`, two become `left` and `right`, more fill `inputs`. Of the nodes that no node
/// names as an input, the plan is node 0 (the root of every plan DBPlanBench writes); a patch may leave others.
fn from_succinct(ctx: &SessionContext, text: &str) -> Result<(Arc<dyn ExecutionPlan>, usize)> {
    let v: Value = serde_json::from_str(text).map_err(|e| DataFusionError::Plan(format!("not JSON: {e}")))?;
    let mut nodes: HashMap<usize, (Value, Vec<usize>, bool)> = HashMap::new();
    let Some(structure) = v["structure"].as_object() else {
        return refused("no `structure`");
    };
    for (k, node) in structure {
        let Ok(id) = k.parse::<usize>() else {
            return refused(format!("a node numbered `{k}`"));
        };
        nodes.insert(id, (node.clone(), succinct_inputs(node), false));
    }
    let Some(scans) = v["full_table_info"].as_array() else {
        return refused("no `full_table_info`");
    };
    for s in scans {
        let Some(id) = s["id"].as_u64() else {
            return refused("a scan without `id`");
        };
        nodes.insert(id as usize, (s["node"].clone(), vec![], true));
    }
    let named: BTreeSet<usize> = nodes.values().flat_map(|n| n.1.iter().cloned()).collect();
    let mut roots: Vec<usize> = nodes.keys().filter(|k| !named.contains(k)).cloned().collect();
    roots.sort();
    let Some(&root) = roots.first() else {
        return refused("every node is named as an input");
    };
    Ok((succinct_node(root, &nodes, ctx, &mut BTreeSet::new())?, roots.len()))
}

fn succinct_inputs(node: &Value) -> Vec<usize> {
    let mut out = vec![];
    if let Some(o) = node.as_object().and_then(|o| o.values().next()).and_then(|v| v.as_object()) {
        for k in ["input", "left", "right"] {
            if let Some(i) = o.get(k).and_then(|x| x.as_u64()) {
                out.push(i as usize);
            }
        }
        if let Some(a) = o.get("inputs").and_then(|x| x.as_array()) {
            out.extend(a.iter().filter_map(|x| x.as_u64()).map(|i| i as usize));
        }
    }
    out
}

fn succinct_node(id: usize, nodes: &HashMap<usize, (Value, Vec<usize>, bool)>, ctx: &SessionContext, path: &mut BTreeSet<usize>) -> Result<Arc<dyn ExecutionPlan>> {
    let Some((node, kids, scan)) = nodes.get(&id) else {
        return refused(format!("node {id} is named as an input but not given"));
    };
    if *scan {
        return datafusion_proto::bytes::physical_plan_from_json(&node.to_string(), ctx);
    }
    if !path.insert(id) {
        return refused(format!("node {id} is an input of itself"));
    }
    let mut node = node.clone();
    if !kids.is_empty() {
        let mut built = vec![];
        for k in kids {
            built.push(succinct_node(*k, nodes, ctx, path)?);
        }
        let proto = |p: Arc<dyn ExecutionPlan>| -> Result<Value> {
            let n = PhysicalPlanNode::try_from_physical_plan(p, &DefaultPhysicalExtensionCodec {})?;
            serde_json::to_value(n).map_err(|e| DataFusionError::Plan(e.to_string()))
        };
        let Some(o) = node.as_object_mut().and_then(|o| o.values_mut().next()).and_then(|v| v.as_object_mut()) else {
            return refused(format!("node {id} is not an operator"));
        };
        match built.len() {
            1 => {
                o.insert("input".into(), proto(built.pop().unwrap())?);
            }
            2 => {
                let r = built.pop().unwrap();
                let l = built.pop().unwrap();
                o.insert("left".into(), proto(l)?);
                o.insert("right".into(), proto(r)?);
            }
            _ => {
                if !o.contains_key("inputs") {
                    return refused(format!("node {id} has {} inputs", built.len()));
                }
                let v: Result<Vec<Value>> = built.into_iter().map(proto).collect();
                o.insert("inputs".into(), Value::Array(v?));
            }
        }
    }
    path.remove(&id);
    datafusion_proto::bytes::physical_plan_from_json(&node.to_string(), ctx)
}

/// A plan in DBPlanBench's format: `execution_plan_to_succinct_json` of its patched datafusion-python, without the
/// shortened copy of the scans that it shows the model (`succinct_table_info` is the full one here). Nodes are
/// numbered in pre-order from 0; an input is written as its number.
fn to_succinct(plan: &Arc<dyn ExecutionPlan>) -> Result<Value> {
    let mut order: Vec<Arc<dyn ExecutionPlan>> = vec![];
    plan.apply(|p| {
        order.push(Arc::clone(p));
        Ok(datafusion::common::tree_node::TreeNodeRecursion::Continue)
    })?;
    let (mut structure, mut scans) = (serde_json::Map::new(), vec![]);
    for (id, p) in order.iter().enumerate() {
        let n = PhysicalPlanNode::try_from_physical_plan(Arc::clone(p), &DefaultPhysicalExtensionCodec {})?;
        let mut v = serde_json::to_value(n).map_err(|e| DataFusionError::Plan(e.to_string()))?;
        if v.as_object().map(|o| o.contains_key("parquetScan")).unwrap_or(false) {
            scans.push(json!({"id": id, "node": v}));
            continue;
        }
        let kids: Vec<usize> = p.children().iter().map(|c| order.iter().position(|x| Arc::ptr_eq(c, x)).unwrap()).collect();
        if let Some(o) = v.as_object_mut().and_then(|o| o.values_mut().next()).and_then(|x| x.as_object_mut()) {
            for k in ["input", "left", "right"] {
                if o.contains_key(k) {
                    o.insert(k.into(), json!({}));
                }
            }
            if o.contains_key("inputs") {
                o.insert("inputs".into(), json!([]));
            }
            match kids.len() {
                0 => {}
                1 => {
                    if o.contains_key("input") {
                        o.insert("input".into(), json!(kids[0]));
                    }
                }
                2 => {
                    if o.contains_key("left") {
                        o.insert("left".into(), json!(kids[0]));
                    }
                    if o.contains_key("right") {
                        o.insert("right".into(), json!(kids[1]));
                    }
                }
                _ => {
                    if o.contains_key("inputs") {
                        o.insert("inputs".into(), json!(kids));
                    }
                }
            }
        }
        structure.insert(id.to_string(), v);
    }
    Ok(json!({"structure": structure, "succinct_table_info": scans.clone(), "full_table_info": scans, "v": "3"}))
}

/// The place of a node in a plan.
fn addr(p: &Arc<dyn ExecutionPlan>) -> usize {
    Arc::as_ptr(p) as *const () as usize
}

/// A node that only distributes or batches rows. Whatever such nodes do, the plan returns the same rows, provided
/// that every operator still receives the distribution of rows it requires, which `SanityCheckPlan` checks.
fn physical_only(p: &Arc<dyn ExecutionPlan>) -> bool {
    let a = p.as_any();
    a.is::<RepartitionExec>() || a.is::<CoalesceBatchesExec>() || a.is::<CoalescePartitionsExec>()
}

/// A projection that only selects columns of its input, under their names: the physical form of what `pure` reads
/// through in the logical plan (a renaming projection, `n_name AS supp_nation`, is an operator there).
fn pure_projection(p: &Arc<dyn ExecutionPlan>) -> Option<&ProjectionExec> {
    let pr = p.as_any().downcast_ref::<ProjectionExec>()?;
    let input = pr.input().schema();
    pr.expr()
        .iter()
        .all(|(e, name)| match e.as_any().downcast_ref::<PCol>() {
            Some(c) => c.index() < input.fields().len() && input.field(c.index()).name() == name,
            None => false,
        })
        .then_some(pr)
}

/// `total` of a physical expression: one that cannot fail.
fn total_physical(e: &Arc<dyn PhysicalExpr>) -> bool {
    let a = e.as_any();
    if a.is::<PCol>() || a.is::<PLit>() {
        return true;
    }
    if let Some(b) = a.downcast_ref::<BinaryExpr>() {
        return matches!(b.op(), Operator::Eq | Operator::NotEq | Operator::Lt | Operator::LtEq | Operator::Gt | Operator::GtEq | Operator::And | Operator::Or)
            && total_physical(b.left())
            && total_physical(b.right());
    }
    if let Some(x) = a.downcast_ref::<NotExpr>() {
        return total_physical(x.arg());
    }
    if let Some(x) = a.downcast_ref::<IsNullExpr>() {
        return total_physical(x.arg());
    }
    if let Some(x) = a.downcast_ref::<IsNotNullExpr>() {
        return total_physical(x.arg());
    }
    if let Some(l) = a.downcast_ref::<LikeExpr>() {
        return total_physical(l.expr()) && total_physical(l.pattern());
    }
    if let Some(l) = a.downcast_ref::<InListExpr>() {
        return total_physical(l.expr()) && l.list().iter().all(total_physical);
    }
    false
}

/// A join of a block as a physical plan has it, by the test `block_join` makes in the logical plan: an inner hash join
/// on columns with the ordinary equality, whose residual condition, if any, cannot fail. Such a condition is a filter
/// of the block; where it is evaluated among the inner joins of a block does not change the result.
fn region_join(p: &Arc<dyn ExecutionPlan>) -> Option<&HashJoinExec> {
    p.as_any().downcast_ref::<HashJoinExec>().filter(|hj| {
        hj.join_type == JoinType::Inner
            && !hj.null_equals_null
            && !hj.on.is_empty()
            && hj.on.iter().all(|(l, r)| l.as_any().is::<PCol>() && r.as_any().is::<PCol>())
            && hj.filter.as_ref().map(|f| total_physical(f.expression())).unwrap_or(true)
    })
}

/// Below the nodes that a block reads through: those that only distribute or batch rows, and projections that only
/// select columns.
fn through(mut p: &Arc<dyn ExecutionPlan>) -> &Arc<dyn ExecutionPlan> {
    while physical_only(p) || pure_projection(p).is_some() {
        p = p.children()[0];
    }
    p
}

fn skip_physical(mut p: &Arc<dyn ExecutionPlan>) -> &Arc<dyn ExecutionPlan> {
    while physical_only(p) {
        p = p.children()[0];
    }
    p
}

/// The inputs of the block whose top join is `p`, in the order in which they are reached.
fn region_leaves<'p>(p: &'p Arc<dyn ExecutionPlan>, out: &mut Vec<&'p Arc<dyn ExecutionPlan>>) {
    let p = through(p);
    match region_join(p) {
        Some(hj) => {
            region_leaves(&hj.left, out);
            region_leaves(&hj.right, out);
        }
        None => out.push(p),
    }
}

/// The top joins of the blocks of a plan in pre-order, the order in which `find_blocks` reads them.
fn region_tops<'p>(p: &'p Arc<dyn ExecutionPlan>, out: &mut Vec<&'p Arc<dyn ExecutionPlan>>) {
    let q = through(p);
    if region_join(q).is_some() {
        out.push(q);
        let mut leaves = vec![];
        region_leaves(q, &mut leaves);
        for l in leaves {
            l.children().into_iter().for_each(|c| region_tops(c, out));
        }
    } else {
        q.children().into_iter().for_each(|c| region_tops(c, out));
    }
}

/// The inputs of a block of DataFusion's own final plan, numbered by the arrangement read at `join_selection` (the
/// rules after it do not change the joins).
fn map_ref(a: &Arr, p: &Arc<dyn ExecutionPlan>, ids: &mut HashMap<usize, usize>) -> Result<()> {
    let p = through(p);
    match a {
        Arr::Leaf(i, _) => {
            if region_join(p).is_some() {
                return refused("an input of a block is a join that could belong to the block");
            }
            ids.insert(addr(p), *i);
            Ok(())
        }
        Arr::Join { build, probe, .. } => {
            let Some(hj) = region_join(p) else {
                return refused(format!("a join of a block is not an inner hash join on columns: {}", one_line(p)));
            };
            map_ref(build, &hj.left, ids)?;
            map_ref(probe, &hj.right, ids)
        }
    }
}

/// A node without its inputs, as DataFusion prints it, without the mode of a hash join (DataFusion's choice of how
/// to distribute the rows, which `SanityCheckPlan` checks).
/// The functions that an aggregate or a window operator runs, written out; None for any other operator. DataFusion's
/// display text names each of them by its alias (`sum(t.x)`), not by the function that runs, so a plan that changes only
/// a function reads like the reference plan (found by the DataFusion mutants, proto/dbpb/df_mutants.py).
/// For an aggregate: the function, DISTINCT, its arguments, IGNORE NULLS, FILTER, ORDER BY and whether it is reversed;
/// for a window expression: the function, its arguments, PARTITION BY, ORDER BY and the frame. `col` rewrites the text
/// of one expression: column tokens in a rendering (`Phys::op_text`), nothing in `Judge::same`, where both operators
/// read their input's columns in the same order.
fn fun_texts(p: &Arc<dyn ExecutionPlan>, col: &dyn Fn(String) -> String) -> Option<String> {
    let a = p.as_any();
    if let Some(g) = a.downcast_ref::<AggregateExec>() {
        let funs: Vec<String> = g.aggr_expr().iter().zip(g.filter_expr().iter()).map(|(e, f)| {
            let args: Vec<String> = e.expressions().iter().map(|x| col(format!("{x}"))).collect();
            let filt = f.as_ref().map(|x| col(format!("{x}"))).unwrap_or_default();
            let ord = e.order_bys().map(|o| col(format!("{o}"))).unwrap_or_default();
            format!("{}({}{}){}{}{}{}", e.fun().name(), if e.is_distinct() { "DISTINCT " } else { "" }, args.join(", "),
                    if e.ignore_nulls() { " IGNORE NULLS" } else { "" },
                    if filt.is_empty() { String::new() } else { format!(" FILTER({filt})") },
                    if ord.is_empty() { String::new() } else { format!(" ORDER BY [{ord}]") },
                    if e.is_reversed() { " REVERSED" } else { "" })
        }).collect();
        return Some(funs.join(", "));
    }
    let ws: &[Arc<dyn WindowExpr>] = if let Some(w) = a.downcast_ref::<BoundedWindowAggExec>() {
        w.window_expr()
    } else if let Some(w) = a.downcast_ref::<WindowAggExec>() {
        w.window_expr()
    } else {
        return None;
    };
    let fns: Vec<String> = ws.iter().map(|w| {
        let any = w.as_any();
        let agg = |e: &datafusion::physical_expr::aggregate::AggregateFunctionExpr| format!("{}{}{}", e.fun().name(),
            if e.is_distinct() { " DISTINCT" } else { "" }, if e.ignore_nulls() { " IGNORE NULLS" } else { "" });
        let fun = if let Some(s) = any.downcast_ref::<StandardWindowExpr>() {
            match s.get_standard_func_expr().as_any().downcast_ref::<WindowUDFExpr>() {
                Some(u) => u.fun().name().to_string(),
                None => format!("{:?}", s.get_standard_func_expr()),
            }
        } else if let Some(x) = any.downcast_ref::<PlainAggregateWindowExpr>() {
            agg(x.get_aggregate_expr())
        } else if let Some(x) = any.downcast_ref::<SlidingAggregateWindowExpr>() {
            agg(x.get_aggregate_expr())
        } else {
            format!("{w:?}")
        };
        let args: Vec<String> = w.expressions().iter().map(|x| col(format!("{x}"))).collect();
        let part: Vec<String> = w.partition_by().iter().map(|x| col(format!("{x}"))).collect();
        let ord: Vec<String> = w.order_by().iter().map(|s| col(format!("{s}"))).collect();
        format!("{fun}({}) partition=[{}] order=[{}] frame=[{}]", args.join(", "), part.join(", "), ord.join(", "), w.get_window_frame())
    }).collect();
    Some(fns.join("; "))
}

fn one_line(p: &Arc<dyn ExecutionPlan>) -> String {
    let mut s = displayable(p.as_ref()).one_line().to_string().trim_end().to_string();
    if p.as_any().is::<HashJoinExec>() {
        if let Some(i) = s.find("mode=") {
            let j = s[i..].find(", ").map(|k| i + k + 2).unwrap_or(s.len());
            s.replace_range(i..j, "");
        }
    }
    s
}

type Prov = Vec<(usize, usize, String)>;

/// The classes of columns that the key equalities of a block's join tree (the `keys` of each join, as column texts)
/// make equal: each class sorted, the list sorted; columns that no key names are left out.
fn key_classes(t: &Value) -> Vec<Vec<String>> {
    fn walk(t: &Value, pairs: &mut Vec<(String, String)>) {
        if let Some(ks) = t.get("keys").and_then(|k| k.as_array()) {
            for k in ks {
                if let (Some(a), Some(b)) = (k.get(0).and_then(|v| v.as_str()), k.get(1).and_then(|v| v.as_str())) {
                    pairs.push((a.to_string(), b.to_string()));
                }
            }
        }
        for side in ["left", "right"] {
            if let Some(s) = t.get(side) {
                walk(s, pairs);
            }
        }
    }
    fn find(p: &HashMap<String, String>, x: &str) -> String {
        let mut r = x.to_string();
        while let Some(q) = p.get(&r) {
            if *q == r {
                break;
            }
            r = q.clone();
        }
        r
    }
    let mut pairs = vec![];
    walk(t, &mut pairs);
    let mut parent: HashMap<String, String> = HashMap::new();
    for (a, b) in &pairs {
        parent.entry(a.clone()).or_insert_with(|| a.clone());
        parent.entry(b.clone()).or_insert_with(|| b.clone());
        let (ra, rb) = (find(&parent, a), find(&parent, b));
        if ra != rb {
            parent.insert(ra, rb);
        }
    }
    let mut groups: HashMap<String, Vec<String>> = HashMap::new();
    for x in parent.keys() {
        groups.entry(find(&parent, x)).or_default().push(x.clone());
    }
    let mut out: Vec<Vec<String>> = groups.into_values().map(|mut v| {
        v.sort();
        v
    }).collect();
    out.sort();
    out
}

/// The first one-to-one pairing, in lexicographic order, of items 0..n with members of a pool of `pool` items, item
/// i taking one of `opts[i]` (pool indices), for which `ok` holds; at most `limit` complete pairings are tried. The
/// pairing is returned as, for each item, the position of its choice in `opts[i]`.
fn first_pairing(opts: &[Vec<usize>], pool: usize, limit: usize, ok: &mut dyn FnMut(&[usize]) -> bool) -> Option<Vec<usize>> {
    fn go(i: usize, opts: &[Vec<usize>], used: &mut Vec<bool>, sel: &mut Vec<usize>, left: &mut usize, ok: &mut dyn FnMut(&[usize]) -> bool) -> bool {
        if *left == 0 {
            return false;
        }
        if i == opts.len() {
            *left -= 1;
            return ok(sel);
        }
        for (j, &k) in opts[i].iter().enumerate() {
            if used[k] {
                continue;
            }
            used[k] = true;
            sel.push(j);
            if go(i + 1, opts, used, sel, left, ok) {
                return true;
            }
            sel.pop();
            used[k] = false;
        }
        false
    }
    let (mut used, mut sel, mut left) = (vec![false; pool], vec![], limit);
    if go(0, opts, &mut used, &mut sel, &mut left, ok) {
        Some(sel)
    } else {
        None
    }
}

/// Columns named so that the reference plan and a candidate agree on them: (the place in the reference plan of the
/// node that computes the column, its position in that node's result).
type Ids = Vec<(usize, usize)>;

fn fresh(r: &Arc<dyn ExecutionPlan>) -> Ids {
    (0..r.schema().fields().len()).map(|k| (addr(r), k)).collect()
}

/// A join type with its inputs exchanged; None for the one DataFusion does not exchange.
fn swapped(t: &JoinType) -> Option<JoinType> {
    (*t != JoinType::LeftMark).then(|| t.swap())
}

/// The text of a node with every column it reads, `name@position`, written as the column it is (`name@node:k`).
fn with_ids(s: &str, ids: &Ids) -> Option<String> {
    let mut out = String::new();
    let mut it = s.char_indices().peekable();
    while let Some((i, ch)) = it.next() {
        if ch == '@' && it.peek().map(|(_, d)| d.is_ascii_digit()).unwrap_or(false) {
            let mut j = i + 1;
            while let Some(&(k, d)) = it.peek() {
                if !d.is_ascii_digit() {
                    break;
                }
                j = k + 1;
                it.next();
            }
            let n: usize = s[i + 1..j].parse().ok()?;
            let (a, k) = ids.get(n)?;
            out.push_str(&format!("@{a}:{k}"));
        } else {
            out.push(ch);
        }
    }
    Some(out)
}

/// A plan written by another tool, rendered whole for the check: every scan a leaf of the description,
/// every other operator a fence of its own, whose text names each column it reads by the column it is: a column of a
/// scan (`#<leaf>.<name>`), or an output of an operator (`#<id>.c<k>`, `id` a hash of that operator's text and of its
/// inputs, so that the same subplan has the same names in the reference and in the candidate). Nodes that only
/// distribute or batch rows are left out, and so is the mode of a hash join; a join whose inputs can be exchanged is
/// written with them in one order. Used where the candidate's operators outside the blocks are not the reference's:
/// the check decides on the two renderings (proto/dbpb/verdict.py).
#[derive(Default)]
struct Phys {
    leaves: Vec<Value>,
    texts: Vec<String>,
    in_ref: Vec<bool>,
    taken: Vec<bool>,
}

fn phys_hash(s: &str) -> u64 {
    use std::hash::{Hash, Hasher};
    let mut h = std::collections::hash_map::DefaultHasher::new();
    s.hash(&mut h);
    h.finish()
}

/// `name@<position>` in a node's text, written `name <token>`: the column the position reads (a position the node
/// does not have stays `name?<position>`; braces become parentheses, other `@` question marks, so that the plan text
/// holds no symbol but its columns).
fn with_tokens(s: &str, toks: &[String]) -> String {
    let mut out = String::new();
    let mut it = s.char_indices().peekable();
    while let Some((i, ch)) = it.next() {
        if ch == '@' && it.peek().map(|(_, d)| d.is_ascii_digit()).unwrap_or(false) {
            let mut j = i + 1;
            while let Some(&(k, d)) = it.peek() {
                if !d.is_ascii_digit() {
                    break;
                }
                j = k + 1;
                it.next();
            }
            match s[i + 1..j].parse::<usize>().ok().and_then(|n| toks.get(n)) {
                Some(t) => out.push_str(&format!(" {t}")),
                None => out.push_str(&format!("?{}", &s[i + 1..j])),
            }
        } else if ch == '@' {
            out.push('?');      // the plan text's symbols are columns `@scope::@name` only
        } else if ch == '{' || ch == '}' {
            out.push(if ch == '{' { '(' } else { ')' });
        } else {
            out.push(ch);
        }
    }
    out
}

/// The table a scan reads: the stem of the first Parquet file its text names.
fn table_of(text: &str) -> String {
    match text.find(".parquet") {
        Some(e) => {
            let s = text[..e].rfind(|c: char| c == '/' || c == '[' || c == ' ').map(|k| k + 1).unwrap_or(0);
            text[s..e].to_string()
        }
        None => "t".to_string(),
    }
}

impl Phys {
    fn render(&mut self, plan: &Arc<dyn ExecutionPlan>, reference: bool) -> Value {
        self.taken = vec![false; self.leaves.len()];
        let (mut node, toks, _, _) = self.node(plan, reference);
        if node.get("op").is_some() {
            node["cut"] = json!(true);
        }
        let schema = plan.schema();
        let exprs: Vec<Value> = toks.iter().zip(schema.fields()).map(|(t, f)| json!([t, f.name(), type_name(f.data_type())])).collect();
        json!({"op": "PROJECTION", "exprs": exprs, "defs": [], "children": [node]})
    }

    fn scan(&mut self, p: &Arc<dyn ExecutionPlan>, reference: bool) -> (Value, Vec<String>, u64, bool) {
        let text = one_line(p);
        let hit = if reference { None } else { (0..self.leaves.len()).find(|&i| self.in_ref[i] && !self.taken[i] && self.texts[i] == text) };
        let i = match hit {
            Some(i) => i,
            None => {
                let i = self.leaves.len();
                let table = table_of(&text);
                let same = self.leaves.iter().filter(|l| l["table"].as_str() == Some(table.as_str())).count();
                let alias = if same == 0 { table.clone() } else { format!("{table}_{}", same + 1) };
                let cols: Vec<Value> = p.schema().fields().iter().map(|f| json!([f.name(), type_name(f.data_type())])).collect();
                self.leaves.push(json!({"index": i, "alias": alias, "table": table, "columns": cols, "restrictions": []}));
                self.texts.push(text.clone());
                self.in_ref.push(reference);
                self.taken.push(false);
                i
            }
        };
        self.taken[i] = true;
        let toks = p.schema().fields().iter().map(|f| format!("#{i}.{}", f.name())).collect();
        (json!({"scan": i}), toks, phys_hash(&format!("{text}#{i}")), true)
    }

    /// A node, the columns it returns as tokens, its hash, and whether a scan is below it.
    fn node(&mut self, p: &Arc<dyn ExecutionPlan>, reference: bool) -> (Value, Vec<String>, u64, bool) {
        let p = skip_physical(p);
        let kids = p.children();
        if kids.is_empty() {
            let text = one_line(p);
            if text.contains(".parquet") {
                return self.scan(p, reference);
            }
            let h = phys_hash(&text);
            let id = 1_000_000 + h % 1_000_000_000;
            let fields = p.schema().fields().clone();
            let toks: Vec<String> = (0..fields.len()).map(|k| format!("#{id}.c{k}")).collect();
            let defs: Vec<Value> = toks.iter().zip(fields.iter()).map(|(t, f)| json!([t, type_name(f.data_type())])).collect();
            return (json!({"op": "CONSTANT", "exprs": [[text, "", "VARCHAR"]], "defs": defs, "children": []}), toks, h, false);
        }
        let mut rendered = vec![];
        for k in kids {
            rendered.push(self.node(k, reference));
        }
        let ins: Vec<Vec<String>> = rendered.iter().map(|r| r.1.clone()).collect();
        let mut order: Vec<usize> = (0..rendered.len()).collect();
        let (op, join, text) = self.op_text(p, &ins, &rendered.iter().map(|r| r.2).collect::<Vec<_>>(), &mut order);
        let below = rendered.iter().any(|r| r.3);
        let h = phys_hash(&format!("{op}|{text}|{:?}", order.iter().map(|&k| rendered[k].2).collect::<Vec<_>>()));
        let id = 1_000_000 + h % 1_000_000_000;
        let fields = p.schema().fields().clone();
        let toks: Vec<String> = (0..fields.len()).map(|k| format!("#{id}.c{k}")).collect();
        let defs: Vec<Value> = toks.iter().zip(fields.iter()).map(|(t, f)| json!([t, type_name(f.data_type())])).collect();
        let children: Vec<Value> = order.iter().map(|&k| {
            let mut c = rendered[k].0.clone();
            if c.get("op").is_some() && rendered[k].3 {
                c["cut"] = json!(true);
            }
            c
        }).collect();
        let mut n = json!({"op": op, "exprs": [[text, "", "VARCHAR"]], "defs": defs, "children": children});
        if let Some(j) = join {
            n["join"] = json!(j);
        }
        (n, toks, h, below)
    }

    /// The kind of an operator, the join kind of a join, and its text with every column it reads as a token; `order`:
    /// the order its inputs are written in (exchanged for a join whose inputs can be).
    fn op_text(&self, p: &Arc<dyn ExecutionPlan>, ins: &[Vec<String>], hs: &[u64], order: &mut Vec<usize>) -> (String, Option<String>, String) {
        let kind = p.name().trim_end_matches("Exec").to_uppercase();
        let all: Vec<String> = ins.iter().flatten().cloned().collect();
        let join_text = |jt: &JoinType, on: &[(Arc<dyn PhysicalExpr>, Arc<dyn PhysicalExpr>)], filter: Option<&datafusion::physical_plan::joins::utils::JoinFilter>,
                         projection: Option<&Vec<usize>>, nulls: bool, order: &mut Vec<usize>| -> (String, Option<String>, String) {
            let (l, r) = (&ins[0], &ins[1]);
            let tok = |e: &Arc<dyn PhysicalExpr>, side: &[String]| -> String {
                match e.as_any().downcast_ref::<PCol>() {
                    Some(c) => side.get(c.index()).cloned().unwrap_or_else(|| format!("?{}", c.index())),
                    None => with_tokens(&format!("{e}"), side),
                }
            };
            let mut keys: Vec<String> = on.iter().map(|(a, b)| {
                let (x, y) = (tok(a, l), tok(b, r));
                if x <= y { format!("{x} = {y}") } else { format!("{y} = {x}") }
            }).collect();
            keys.sort();
            let filt = match filter {
                Some(f) => {
                    let cols: Vec<String> = f.column_indices().iter().map(|x| match x.side {
                        JoinSide::Left => l.get(x.index).cloned().unwrap_or_default(),
                        JoinSide::Right => r.get(x.index).cloned().unwrap_or_default(),
                        _ => "mark".to_string(),
                    }).collect();
                    with_tokens(&format!("{}", f.expression()), &cols)
                }
                None => String::new(),
            };
            let natural: Vec<String> = match jt {
                JoinType::LeftSemi | JoinType::LeftAnti => l.clone(),
                JoinType::RightSemi | JoinType::RightAnti => r.clone(),
                JoinType::LeftMark => l.iter().cloned().chain(["mark".to_string()]).collect(),
                _ => l.iter().chain(r.iter()).cloned().collect(),
            };
            let outputs: Vec<String> = match projection {
                Some(v) => v.iter().map(|&i| natural.get(i).cloned().unwrap_or_default()).collect(),
                None => natural,
            };
            let (canon, swap) = match jt {
                JoinType::Right => (JoinType::Left, true),
                JoinType::RightSemi => (JoinType::LeftSemi, true),
                JoinType::RightAnti => (JoinType::LeftAnti, true),
                JoinType::Inner | JoinType::Full => (*jt, hs[1] < hs[0]),
                _ => (*jt, false),
            };
            if swap {
                order.swap(0, 1);
            }
            let name = format!("{canon:?}");
            (format!("JOIN"), Some(name.to_lowercase()),
             format!("{name} on=[{}] filter=[{filt}] nulls_equal={nulls} outputs=[{}]", keys.join(", "), outputs.join(", ")))
        };
        let a = p.as_any();
        if let Some(j) = a.downcast_ref::<HashJoinExec>() {
            return join_text(&j.join_type, &j.on, j.filter.as_ref(), j.projection.as_ref(), j.null_equals_null, order);
        }
        if let Some(j) = a.downcast_ref::<SortMergeJoinExec>() {
            return join_text(&j.join_type, &j.on, j.filter.as_ref(), None, j.null_equals_null, order);
        }
        if let Some(j) = a.downcast_ref::<NestedLoopJoinExec>() {
            return join_text(j.join_type(), &[], j.filter(), j.projection(), false, order);
        }
        if a.is::<CrossJoinExec>() {
            return join_text(&JoinType::Inner, &[], None, None, false, order);
        }
        if let Some(funs) = fun_texts(p, &|s| with_tokens(&s, &all)) {
            return (kind, None, format!("{} funs=[{}]", with_tokens(&one_line(p), &all), funs));
        }
        (kind, None, with_tokens(&one_line(p), &all))
    }
}

struct Judge<'a> {
    leaf_info: &'a HashMap<usize, (bool, Vec<String>)>,
    /// the place of every input of a block of the reference plan -> its number
    ref_ids: HashMap<usize, usize>,
    /// the place of the top join of every block of the reference plan -> the block's place in the description
    tops: HashMap<usize, usize>,
    /// per block: its inputs in the reference plan
    ref_leaves: Vec<Vec<&'a Arc<dyn ExecutionPlan>>>,
}

impl<'a> Judge<'a> {
    /// A column of an input of a block as the description writes it: `#<scan>.<name>`, or `#<derived table>.c<k>`.
    fn text(&self, c: &(usize, usize, String)) -> std::result::Result<String, String> {
        let (leaf, _, name) = c;
        match self.leaf_info.get(leaf) {
            Some((true, _)) => Ok(format!("#{leaf}.{name}")),
            Some((false, names)) => match names.iter().position(|n| n == name) {
                Some(k) => Ok(format!("#{leaf}.c{k}")),
                None => Err(format!("input {leaf} of a block has no column {name} in the logical plan")),
            },
            None => Err(format!("no input {leaf}")),
        }
    }

    /// The joins of a block below `p` as the description writes them ({left: probe side, right: build side, keys:
    /// [[probe column, build column]]}), and the columns `p` returns, each as (input, column, name). The residual
    /// conditions of the joins go to `filters`, one text per conjunct, with every column written as the description
    /// writes it.
    fn region_tree(&self, p: &Arc<dyn ExecutionPlan>, ids: &HashMap<usize, usize>, filters: &mut Vec<String>) -> std::result::Result<(Value, Prov), String> {
        if physical_only(p) {
            return self.region_tree(p.children()[0], ids, filters);
        }
        if let Some(pr) = pure_projection(p) {
            let (t, cols) = self.region_tree(p.children()[0], ids, filters)?;
            let mut out = vec![];
            for (e, _) in pr.expr() {
                let i = e.as_any().downcast_ref::<PCol>().unwrap().index();
                out.push(cols.get(i).ok_or("a projection reads a column its input does not have")?.clone());
            }
            return Ok((t, out));
        }
        if let Some(hj) = region_join(p) {
            let (bt, bc) = self.region_tree(&hj.left, ids, filters)?;
            let (pt, pc) = self.region_tree(&hj.right, ids, filters)?;
            if let Some(f) = &hj.filter {
                let mut ci = vec![];
                for x in f.column_indices() {
                    let c = match x.side {
                        JoinSide::Left => bc.get(x.index),
                        JoinSide::Right => pc.get(x.index),
                        _ => None,
                    };
                    ci.push(c.ok_or("a join condition reads a column its inputs do not have")?.clone());
                }
                for conj in split_physical(f.expression()) {
                    let mut bad = None;
                    let e = Arc::clone(conj)
                        .transform(|e| {
                            if let Some(c) = e.as_any().downcast_ref::<PCol>() {
                                match ci.get(c.index()).map(|x| self.text(x)) {
                                    Some(Ok(t)) => return Ok(Transformed::yes(Arc::new(PCol::new(&t, 0)) as Arc<dyn PhysicalExpr>)),
                                    Some(Err(m)) => bad = Some(m),
                                    None => bad = Some("a join condition reads a column it does not have".to_string()),
                                }
                            }
                            Ok(Transformed::no(e))
                        })
                        .data()
                        .map_err(|e| e.to_string())?;
                    if let Some(m) = bad {
                        return Err(m);
                    }
                    filters.push(format!("{e}"));
                }
            }
            let mut keys = vec![];
            for (l, r) in &hj.on {
                let (l, r) = (l.as_any().downcast_ref::<PCol>().unwrap(), r.as_any().downcast_ref::<PCol>().unwrap());
                let (Some(b), Some(q)) = (bc.get(l.index()), pc.get(r.index())) else {
                    return Err("a join key reads a column its input does not have".into());
                };
                keys.push(json!([self.text(q)?, self.text(b)?]));
            }
            let mut cols: Prov = bc.into_iter().chain(pc).collect();
            if let Some(proj) = &hj.projection {
                let mut out = vec![];
                for &i in proj {
                    out.push(cols.get(i).ok_or("the projection of a join reads a column the join does not have")?.clone());
                }
                cols = out;
            }
            return Ok((json!({"left": pt, "right": bt, "rows": null, "keys": keys, "info": {"df_mode": mode_name(&hj.mode)}}), cols));
        }
        let Some(&leaf) = ids.get(&addr(p)) else {
            return Err(format!("an input of a block that is no input of the reference plan's block: {}", one_line(p)));
        };
        let cols = p.schema().fields().iter().enumerate().map(|(k, f)| (leaf, k, f.name().clone())).collect();
        Ok((json!({"leaf": leaf, "rows": null}), cols))
    }

    /// Whether the candidate `c` is the reference `r` outside the blocks, reading the arrangement of every block met
    /// into `out`; Ok: the columns that `r` and `c` return, each named by the column of the reference plan it is (a
    /// candidate may return them in another order, which the operators above it then read); Err: the first difference.
    fn same(&self, r: &Arc<dyn ExecutionPlan>, c: &Arc<dyn ExecutionPlan>, out: &mut Vec<(usize, Value)>) -> std::result::Result<(Ids, Ids), String> {
        let (r, c) = (skip_physical(r), skip_physical(c));
        if let Some(&b) = self.tops.get(&addr(through(r))) {
            return self.same_block(b, r, c, out);
        }
        if let (Some(rh), Some(ch)) = (r.as_any().downcast_ref::<HashJoinExec>(), c.as_any().downcast_ref::<HashJoinExec>()) {
            return self.same_hash_join(r, c, rh, ch, out);
        }
        let (a, z) = (one_line(r), one_line(c));
        let (rk, ck) = (r.children(), c.children());
        if r.name() != c.name() || rk.len() != ck.len() {
            return Err(format!("an operator differs: `{a}` in the reference plan, `{z}` in the candidate"));
        }
        let mut kids = vec![];
        for (x, y) in rk.into_iter().zip(ck) {
            kids.push(self.same(x, y, out)?);
        }
        // operators whose text shows every column they read: these may read their input's columns in another order
        let ra = r.as_any();
        if kids.len() == 1 && (ra.is::<ProjectionExec>() || ra.is::<FilterExec>() || ra.is::<SortExec>() || ra.is::<SortPreservingMergeExec>() || ra.is::<GlobalLimitExec>() || ra.is::<LocalLimitExec>()) {
            let (ri, ci) = &kids[0];
            let (a2, z2) = (with_ids(&a, ri), with_ids(&z, ci));
            if a2.is_none() || a2 != z2 {
                return Err(format!("an operator differs: `{a}` in the reference plan, `{z}` in the candidate"));
            }
            if let (Some(pr), Some(pc)) = (ra.downcast_ref::<ProjectionExec>(), c.as_any().downcast_ref::<ProjectionExec>()) {
                let ids = |p: &ProjectionExec, input: &Ids| -> Option<Ids> {
                    p.expr().iter().enumerate().map(|(k, (e, _))| match e.as_any().downcast_ref::<PCol>() {
                        Some(col) => input.get(col.index()).cloned(),
                        None => Some((addr(r), k)),
                    }).collect()
                };
                return match (ids(pr, ri), ids(pc, ci)) {
                    (Some(x), Some(y)) => Ok((x, y)),
                    _ => Err("a projection reads a column its input does not have".into()),
                };
            }
            if let (Some(fr), Some(fc)) = (ra.downcast_ref::<FilterExec>(), c.as_any().downcast_ref::<FilterExec>()) {
                let ids = |p: Option<&Vec<usize>>, input: &Ids| -> Option<Ids> {
                    match p {
                        Some(v) => v.iter().map(|&i| input.get(i).cloned()).collect(),
                        None => Some(input.clone()),
                    }
                };
                return match (ids(fr.projection(), ri), ids(fc.projection(), ci)) {
                    (Some(x), Some(y)) => Ok((x, y)),
                    _ => Err("a filter returns a column its input does not have".into()),
                };
            }
            return Ok((ri.clone(), ci.clone()));
        }
        // any other operator: the same text, and its inputs' columns in the same order. An aggregate or a window operator
        // must also run the same functions, which its text does not show (`fun_texts`). Before this was added, only the
        // rendering of `Phys::op_text` wrote them, and that rendering is asked for only once this comparison has found a
        // difference: a plan that changed nothing but a function was accepted.
        let (fa, fz) = (fun_texts(r, &|s| s), fun_texts(c, &|s| s));
        if a != z || fa != fz {
            let show = |f: &Option<String>| f.as_ref().map(|x| format!(" funs=[{x}]")).unwrap_or_default();
            return Err(format!("an operator differs: `{a}{}` in the reference plan, `{z}{}` in the candidate", show(&fa), show(&fz)));
        }
        if kids.iter().any(|(ri, ci)| ri != ci) {
            return Err(format!("`{a}` reads the columns of its input in another order in the candidate"));
        }
        Ok((fresh(r), fresh(r)))
    }

    /// A block: its inputs matched one to one with the reference plan's, its join conditions the same, and its
    /// arrangement, with the keys of its joins, read into `out`.
    fn same_block(&self, b: usize, r: &Arc<dyn ExecutionPlan>, c: &Arc<dyn ExecutionPlan>, out: &mut Vec<(usize, Value)>) -> std::result::Result<(Ids, Ids), String> {
        let ct = through(c);
        if region_join(ct).is_none() {
            return Err(format!("block {b}: the candidate has no join of the block here but {}", one_line(ct)));
        }
        let mut cl = vec![];
        region_leaves(ct, &mut cl);
        let rl = &self.ref_leaves[b];
        if cl.len() != rl.len() {
            return Err(format!("block {b}: {} inputs instead of {}", cl.len(), rl.len()));
        }
        // Each input of the candidate is paired with an input of the reference plan that is the same. Inputs can be the
        // same as more than one (two scans of a table with the same columns and predicate, e.g. two copies of a date
        // dimension): such inputs are interchangeable, so every one-to-one pairing describes the candidate truly, but
        // only one names its keys as the reference does. The pairing in order (first fit) is taken unless its join
        // conditions or the classes of columns its keys make equal differ from the reference's; then the other
        // pairings are tried, in order, and the first that agrees is taken (first fit if none does). The check decides
        // in every case.
        let mut opts: Vec<Vec<(usize, Vec<(usize, Value)>, (Ids, Ids))>> = vec![];
        for x in &cl {
            let mut v = vec![];
            for (k, y) in rl.iter().enumerate() {
                let mut nested = vec![];
                if let Ok(pair) = self.same(y, x, &mut nested) {
                    v.push((k, nested, pair));
                }
            }
            opts.push(v);
        }
        let mut used = vec![false; rl.len()];
        let mut first = vec![];
        for (i, x) in cl.iter().enumerate() {
            let Some(j) = opts[i].iter().position(|(k, _, _)| !used[*k]) else {
                return Err(format!("block {b}: an input of the candidate is no input of the reference plan: {}", one_line(x)));
            };
            used[opts[i][j].0] = true;
            first.push(j);
        }
        let mut rf = vec![];
        let (rtree, rcols) = self.region_tree(r, &self.ref_ids, &mut rf)?;
        rf.sort();
        let rclasses = key_classes(&rtree);
        let mut agrees = |sel: &[usize]| -> bool {
            let ids: HashMap<usize, usize> = cl.iter().enumerate().map(|(i, x)| (addr(x), self.ref_ids[&addr(rl[opts[i][sel[i]].0])])).collect();
            let mut cf = vec![];
            match self.region_tree(c, &ids, &mut cf) {
                Ok((t, _)) => {
                    cf.sort();
                    cf == rf && key_classes(&t) == rclasses
                }
                Err(_) => false,
            }
        };
        let mut sel = first.clone();
        if opts.iter().any(|v| v.len() > 1) && !agrees(&first) {
            let refs: Vec<Vec<usize>> = opts.iter().map(|v| v.iter().map(|(k, _, _)| *k).collect()).collect();
            if let Some(s) = first_pairing(&refs, rl.len(), 5040, &mut agrees) {
                sel = s;
            }
        }
        let (mut ids, mut leaf_ids) = (HashMap::new(), HashMap::new());
        for (i, x) in cl.iter().enumerate() {
            let (k, nested, pair) = &opts[i][sel[i]];
            let leaf = self.ref_ids[&addr(rl[*k])];
            ids.insert(addr(x), leaf);
            leaf_ids.insert(leaf, pair.clone());
            out.extend(nested.iter().cloned());
        }
        let mut cf = vec![];
        let (tree, ccols) = self.region_tree(c, &ids, &mut cf)?;
        cf.sort();
        if cf != rf {
            return Err(format!("block {b}: the conditions of its joins are not the reference plan's: {cf:?} instead of {rf:?}"));
        }
        let name = |cols: &Prov, side: usize| -> Option<Ids> {
            cols.iter().map(|(leaf, k, _)| leaf_ids.get(leaf).and_then(|p: &(Ids, Ids)| if side == 0 { p.0.get(*k) } else { p.1.get(*k) }).cloned()).collect()
        };
        let (Some(ro), Some(co)) = (name(&rcols, 0), name(&ccols, 1)) else {
            return Err(format!("block {b}: a column of an input is not found"));
        };
        out.push((b, tree));
        Ok((ro, co))
    }

    /// A hash join outside the blocks. Which input it builds on is a decision: the candidate may have the reference's
    /// inputs exchanged, with the join type mirrored (a left semi join of A and B is a right semi join of B and A),
    /// the keys and the residual condition the same, and its projection choosing the same columns.
    fn same_hash_join(&self, r: &Arc<dyn ExecutionPlan>, c: &Arc<dyn ExecutionPlan>, rh: &HashJoinExec, ch: &HashJoinExec, out: &mut Vec<(usize, Value)>) -> std::result::Result<(Ids, Ids), String> {
        let differs = || format!("a join differs: `{}` in the reference plan, `{}` in the candidate", one_line(r), one_line(c));
        let mut last = differs();
        for flip in [false, true] {
            let expected = if flip { swapped(&rh.join_type) } else { Some(rh.join_type) };
            if expected != Some(ch.join_type) || rh.null_equals_null != ch.null_equals_null || rh.on.len() != ch.on.len() {
                continue;
            }
            let (cx, cy) = if flip { (&ch.right, &ch.left) } else { (&ch.left, &ch.right) };
            let mut tmp = vec![];
            let (rl, cxl) = match self.same(&rh.left, cx, &mut tmp) {
                Ok(v) => v,
                Err(e) => {
                    last = e;
                    continue;
                }
            };
            let (rr, cyr) = match self.same(&rh.right, cy, &mut tmp) {
                Ok(v) => v,
                Err(e) => {
                    last = e;
                    continue;
                }
            };
            let (cl, cr) = if flip { (cyr, cxl) } else { (cxl, cyr) };
            let keys = |h: &HashJoinExec, l: &Ids, rr: &Ids| -> Option<Vec<((usize, usize), (usize, usize))>> {
                let mut v = vec![];
                for (a, b) in &h.on {
                    let (a, b) = (a.as_any().downcast_ref::<PCol>()?, b.as_any().downcast_ref::<PCol>()?);
                    let (x, y) = (*l.get(a.index())?, *rr.get(b.index())?);
                    v.push(if x <= y { (x, y) } else { (y, x) });
                }
                v.sort();
                Some(v)
            };
            let (kr, kc) = (keys(rh, &rl, &rr), keys(ch, &cl, &cr));
            if kr.is_none() || kr != kc {
                last = differs();
                continue;
            }
            let cond = |h: &HashJoinExec, l: &Ids, rr: &Ids| -> Option<Option<String>> {
                let Some(f) = &h.filter else {
                    return Some(None);
                };
                let mut ids = vec![];
                for x in f.column_indices() {
                    ids.push(*match x.side {
                        JoinSide::Left => l.get(x.index),
                        JoinSide::Right => rr.get(x.index),
                        _ => None,
                    }?);
                }
                Some(Some(with_ids(&format!("{}", f.expression()), &ids)?))
            };
            let (fr, fc) = (cond(rh, &rl, &rr), cond(ch, &cl, &cr));
            if fr.is_none() || fr != fc {
                last = differs();
                continue;
            }
            let joined = |h: &HashJoinExec, l: &Ids, rr: &Ids| -> Ids {
                let mut v: Ids = match h.join_type {
                    JoinType::LeftSemi | JoinType::LeftAnti | JoinType::LeftMark => l.clone(),
                    JoinType::RightSemi | JoinType::RightAnti => rr.clone(),
                    _ => l.iter().chain(rr.iter()).cloned().collect(),
                };
                if h.join_type == JoinType::LeftMark {
                    v.push((addr(r), usize::MAX));
                }
                match &h.projection {
                    Some(p) => p.iter().filter_map(|&i| v.get(i).cloned()).collect(),
                    None => v,
                }
            };
            out.extend(tmp);
            return Ok((joined(rh, &rl, &rr), joined(ch, &cl, &cr)));
        }
        Err(last)
    }
}

fn logical_joins(p: &LogicalPlan, mine: &HashMap<usize, Spec>, out: &mut Vec<Option<Spec>>) {
    if let LogicalPlan::Join(_) = p {
        out.push(mine.get(&ptr(p)).cloned());
    }
    p.inputs().into_iter().for_each(|c| logical_joins(c, mine, out));
}

/// The plan with no node in two places. A subplan the query uses twice (a common table expression) is one node
/// that two operators point to in DataFusion's logical plan; here a place of the plan is identified by its node.
fn unshared(p: LogicalPlan) -> Result<LogicalPlan> {
    p.transform_up(|n| Ok(Transformed::no(n))).data()
}

struct Planned {
    plan: Arc<dyn ExecutionPlan>,
    arrangements: Vec<Arr>,
    description: Option<Value>,
    kept: bool,
    /// per input of a block: whether it is a scan of a base table, and the names of the columns of the logical plan
    leaf_info: HashMap<usize, (bool, Vec<String>)>,
    /// the inputs of every block, in the order of the description
    block_sets: Vec<BTreeSet<usize>>,
}

struct Engine {
    ctx: SessionContext,
    /// the configuration options of the request being served (`"settings"`: {key: value}), on top of the session's:
    /// DataFusion's own planner steered by its options, a baseline (proto/steersets.py)
    settings: std::cell::RefCell<Vec<(String, String)>>,
}

impl Engine {
    fn state(&self, threads: usize) -> SessionState {
        let s = self.ctx.state();
        // not a new default catalog: building a state would put an empty one in the place of the registered tables
        let mut config = s.config().clone().with_create_default_catalog_and_schema(false);
        config.options_mut().execution.target_partitions = threads;
        for (k, v) in self.settings.borrow().iter() {
            let _ = config.options_mut().set(k, v);   // checked when the request came in
        }
        SessionStateBuilder::new_from_existing(s).with_config(config).build()
    }

    /// The physical plan of `sql`: DataFusion's own (`trees` None), or under an arrangement. `describe`: also the
    /// description of DataFusion's own plan.
    async fn plan(&self, sql: &str, threads: usize, trees: Option<&[Value]>, describe: bool) -> Result<Planned> {
        let state = self.state(threads);
        let logical = state.create_logical_plan(sql.trim().trim_end_matches(';')).await?;
        let optimized = unshared(state.optimize(&logical)?)?;
        let (analysis, shape) = Analysis::new(&optimized)?;
        let mut specs: Option<Vec<Option<Spec>>> = None;
        let to_plan = match trees {
            None => optimized.clone(),
            Some(t) => {
                if t.len() != analysis.blocks.len() {
                    return refused(format!("{} trees for a plan with {} blocks", t.len(), analysis.blocks.len()));
                }
                let mut mine = HashMap::new();
                let rebuilt = analysis.rebuild(&optimized, t, &mut mine)?;
                let mut list = vec![];
                logical_joins(&rebuilt, &mine, &mut list);
                if list.iter().filter(|x| x.is_some()).count() != mine.len() {
                    return refused("a rebuilt join is not found again in the rebuilt plan");
                }
                specs = Some(list);
                OptimizeProjections::new().rewrite(rebuilt, &OptimizerContext::new())?.data
            }
        };
        let bare = SessionStateBuilder::new_from_existing(state.clone()).with_physical_optimizer_rules(vec![]).build();
        let mut plan = bare.query_planner().create_physical_plan(&to_plan, &bare).await?;
        let (mut arrangements, mut after_selection, mut kept) = (vec![], vec![], true);
        let opt = &state.config_options().optimizer;
        let (bytes, rows) = (opt.hash_join_single_partition_threshold, opt.hash_join_single_partition_threshold_rows);
        for rule in state.physical_optimizers() {
            if rule.name() != "join_selection" {
                plan = rule.optimize(plan, state.config_options())?;
                continue;
            }
            let mut no = 0;
            match &specs {
                Some(specs) => {
                    let mut all = vec![];
                    joins_of(&plan, &mut all);
                    if all.len() != specs.len() {
                        return refused(format!("the physical plan has {} joins, the logical plan {}", all.len(), specs.len()));
                    }
                    plan = hold(specs, &plan, &mut no, bytes, rows)?;
                    plan = rule.optimize(plan, state.config_options())?;
                    plan = strip(&plan)?;
                    joins_of(&plan, &mut after_selection);
                }
                None => {
                    plan = tag(&analysis, &plan, &mut no)?;
                    if no != analysis.n_joins {
                        return refused(format!("the physical plan has {no} joins, the logical plan {}", analysis.n_joins));
                    }
                    plan = rule.optimize(plan, state.config_options())?;
                    find_blocks(&plan, &mut arrangements);
                    plan = strip(&plan)?;
                }
            }
        }
        if specs.is_some() {
            let mut now = vec![];
            joins_of(&plan, &mut now);
            kept = now == after_selection;
        }
        let description = if describe && trees.is_none() { Some(analysis.describe(&shape, &arrangements)?) } else { None };
        let mut leaf_info = HashMap::new();
        let mut block_sets = vec![];
        for b in &analysis.blocks {
            for (id, base, lp) in &b.leaves {
                leaf_info.insert(*id, (*base, lp.schema().fields().iter().map(|f| f.name().clone()).collect()));
            }
            block_sets.push(b.leaves.iter().map(|l| l.0).collect());
        }
        Ok(Planned { plan, arrangements, description, kept, leaf_info, block_sets })
    }

    async fn handle(&self, r: &Value) -> Result<Value> {
        let op = r["op"].as_str().unwrap_or("");
        let threads = r["threads"].as_u64().unwrap_or(1) as usize;
        let sql = r["sql"].as_str().unwrap_or("");
        let trees: Option<Vec<Value>> = r.get("trees").and_then(|t| t.as_array()).cloned();
        let mut settings = vec![];
        if let Some(m) = r.get("settings").and_then(|s| s.as_object()) {
            let mut probe = self.ctx.state().config().options().clone();
            for (k, v) in m {
                let v = v.as_str().map(|s| s.to_string()).unwrap_or_else(|| v.to_string());
                probe.set(k, &v)?;                     // an unknown option or a value it does not take: an error
                settings.push((k.clone(), v));
            }
        }
        *self.settings.borrow_mut() = settings;
        match op {
            "tables" => {
                let mut out = serde_json::Map::new();
                for name in self.ctx.catalog("datafusion").unwrap().schema("public").unwrap().table_names() {
                    let n = self.ctx.table(&name).await?.count().await?;
                    out.insert(name, json!(n));
                }
                Ok(json!({"ok": true, "tables": out, "datafusion": datafusion::DATAFUSION_VERSION}))
            }
            "describe" => {
                let p = self.plan(sql, threads, None, true).await?;
                let mut d = p.description.unwrap();
                // the same pipeline with nothing marked is DataFusion's own
                let state = self.state(threads);
                let own = state.create_physical_plan(&state.create_logical_plan(sql.trim().trim_end_matches(';')).await?).await?;
                d["same_as_own_pipeline"] = json!(displayable(own.as_ref()).indent(false).to_string() == displayable(p.plan.as_ref()).indent(false).to_string());
                d["physical"] = json!(displayable(p.plan.as_ref()).indent(false).to_string());
                d["blocks_read"] = json!(p.arrangements.len());
                Ok(d)
            }
            "debug" => {
                let state = self.state(threads);
                let optimized = state.optimize(&state.create_logical_plan(sql.trim().trim_end_matches(';')).await?)?;
                let bare = SessionStateBuilder::new_from_existing(state.clone()).with_physical_optimizer_rules(vec![]).build();
                let initial = bare.query_planner().create_physical_plan(&optimized, &bare).await?;
                Ok(json!({"ok": true, "logical": format!("{}", optimized.display_indent()), "initial": displayable(initial.as_ref()).indent(false).to_string()}))
            }
            "explain" => {
                let p = self.plan(sql, threads, trees.as_deref(), false).await?;
                Ok(json!({"ok": true, "physical": displayable(p.plan.as_ref()).indent(false).to_string(), "kept": p.kept}))
            }
            "run" => {
                let reps = r["reps"].as_u64().unwrap_or(1) as usize;
                let timeout = r["timeout"].as_f64();
                let (mut times, mut last, mut text, mut plan_ms) = (vec![], None, String::new(), vec![]);
                for _ in 0..reps {
                    let t0 = Instant::now();
                    let p = self.plan(sql, threads, trees.as_deref(), false).await?;
                    plan_ms.push(t0.elapsed().as_secs_f64() * 1e3);
                    if !p.kept {
                        return Ok(json!({"ok": false, "error": "the rules after join_selection changed the joins of the plan"}));
                    }
                    text = displayable(p.plan.as_ref()).indent(false).to_string();
                    let task = self.state(threads).task_ctx();
                    let schema = p.plan.schema();
                    let t0 = Instant::now();
                    let batches = match timeout {
                        Some(s) => match tokio::time::timeout(Duration::from_secs_f64(s), collect(p.plan, task)).await {
                            Ok(b) => b?,
                            Err(_) => return Ok(json!({"ok": false, "error": format!("timeout after {s} s"), "times": times})),
                        },
                        None => collect(p.plan, task).await?,
                    };
                    times.push(t0.elapsed().as_secs_f64() * 1e3);
                    last = Some((schema, batches));
                }
                let mut nrows = 0;
                if let (Some(path), Some((schema, batches))) = (r["out"].as_str(), last.as_ref()) {
                    let mut w = FileWriter::try_new(std::fs::File::create(path)?, schema)?;
                    for b in batches {
                        nrows += b.num_rows();
                        w.write(b)?;
                    }
                    w.finish()?;
                }
                Ok(json!({"ok": true, "times": times, "plan_ms": plan_ms, "rows": nrows, "physical": text}))
            }
            "succinct" => {
                let state = self.state(threads);
                let own = state.create_physical_plan(&state.create_logical_plan(sql.trim().trim_end_matches(';')).await?).await?;
                Ok(json!({"ok": true, "plan": to_succinct(&own)?, "physical": displayable(own.as_ref()).indent(false).to_string()}))
            }
            "run_plan" => {
                let reps = r["reps"].as_u64().unwrap_or(1) as usize;
                let timeout = r["timeout"].as_f64();
                let text = match r["plan"].as_str() {
                    Some(s) => s.to_string(),
                    None => r["plan"].to_string(),
                };
                let (mut times, mut last, mut physical) = (vec![], None, String::new());
                for _ in 0..reps {
                    let (plan, _) = from_succinct(&self.ctx, &text)?;
                    physical = displayable(plan.as_ref()).indent(false).to_string();
                    let task = self.state(threads).task_ctx();
                    let schema = plan.schema();
                    let t0 = Instant::now();
                    let batches = match timeout {
                        Some(s) => match tokio::time::timeout(Duration::from_secs_f64(s), collect(plan, task)).await {
                            Ok(b) => b?,
                            Err(_) => return Ok(json!({"ok": false, "error": format!("timeout after {s} s"), "times": times})),
                        },
                        None => collect(plan, task).await?,
                    };
                    times.push(t0.elapsed().as_secs_f64() * 1e3);
                    last = Some((schema, batches));
                }
                let mut nrows = 0;
                if let (Some(path), Some((schema, batches))) = (r["out"].as_str(), last.as_ref()) {
                    let mut w = FileWriter::try_new(std::fs::File::create(path)?, schema)?;
                    for b in batches {
                        nrows += b.num_rows();
                        w.write(b)?;
                    }
                    w.finish()?;
                }
                Ok(json!({"ok": true, "times": times, "rows": nrows, "physical": physical}))
            }
            "judge_plan" => {
                let p = self.plan(sql, threads, None, true).await?;
                let description = p.description.clone().unwrap();
                let text = match r["plan"].as_str() {
                    Some(s) => s.to_string(),
                    None => r["plan"].to_string(),
                };
                let (cand, roots) = match from_succinct(&self.ctx, &text) {
                    Ok(x) => x,
                    Err(e) => return Ok(json!({"ok": true, "read": false, "error": e.to_string()})),
                };
                let state = self.state(threads);
                let sanity = match state.physical_optimizers().iter().find(|x| x.name() == "SanityCheckPlan") {
                    Some(rule) => rule.optimize(Arc::clone(&cand), state.config_options()).err().map(|e| e.to_string()),
                    None => Some("DataFusion has no rule SanityCheckPlan".to_string()),
                };
                let own_text = displayable(p.plan.as_ref()).indent(false).to_string();
                let cand_text = displayable(cand.as_ref()).indent(false).to_string();
                // the blocks of the reference plan, their top joins and inputs in the final plan
                let mut tops_v = vec![];
                region_tops(&p.plan, &mut tops_v);
                let mut judge = Judge { leaf_info: &p.leaf_info, ref_ids: HashMap::new(), tops: HashMap::new(), ref_leaves: vec![vec![]; p.block_sets.len()] };
                let mut reference = None;
                if tops_v.len() != p.arrangements.len() {
                    reference = Some(format!("{} blocks in the final plan, {} read at join_selection", tops_v.len(), p.arrangements.len()));
                } else {
                    for (top, a) in tops_v.iter().zip(&p.arrangements) {
                        if let Err(e) = map_ref(a, top, &mut judge.ref_ids) {
                            reference = Some(e.to_string());
                            break;
                        }
                        let Some(b) = p.block_sets.iter().position(|s| *s == a.leaves()) else {
                            reference = Some("a block of the final plan is no block of the description".into());
                            break;
                        };
                        judge.tops.insert(addr(top), b);
                        region_leaves(top, &mut judge.ref_leaves[b]);
                    }
                }
                let (mut outside, mut arrangements) = (None, vec![Value::Null; p.block_sets.len()]);
                if reference.is_none() {
                    let mut found = vec![];
                    match judge.same(&p.plan, &cand, &mut found) {
                        Ok((ro, co)) if ro != co => {
                            outside = Some("the candidate returns the result's columns in another order".to_string());
                        }
                        Ok(_) => {
                            for (b, tree) in found {
                                arrangements[b] = tree;
                            }
                            if arrangements.iter().any(|a| a.is_null()) {
                                outside = Some("a block of the reference plan is not met in the candidate".to_string());
                            }
                        }
                        Err(e) => outside = Some(e),
                    }
                }
                // where the operators outside the blocks differ, both plans rendered whole, for the check
                let rendered = if outside.is_some() && reference.is_none() {
                    let mut ph = Phys::default();
                    let a = ph.render(&p.plan, true);
                    let b = ph.render(&cand, false);
                    json!({"leaves": ph.leaves, "ref": a, "cand": b})
                } else {
                    Value::Null
                };
                Ok(json!({"ok": true, "read": true, "roots": roots, "sanity": sanity, "identical": own_text == cand_text,
                          "reference": reference, "outside": outside, "arrangements": arrangements, "description": description,
                          "physical": cand_text, "own_physical": own_text, "rendered": rendered}))
            }
            other => refused(format!("unknown op `{other}`")),
        }
    }
}

fn main() -> Result<()> {
    let args: Vec<String> = std::env::args().collect();
    let (mut data, mut threads, mut sets, mut memory) = (String::new(), 4usize, vec![], None::<f64>);
    let mut i = 1;
    while i + 1 < args.len() {
        match args[i].as_str() {
            "--data" => data = args[i + 1].clone(),
            "--threads" => threads = args[i + 1].parse().expect("--threads N"),
            "--set" => sets.push(args[i + 1].clone()),
            "--memory-gb" => memory = Some(args[i + 1].parse().expect("--memory-gb N")),
            other => panic!("unknown argument {other}"),
        }
        i += 2;
    }
    let rt = tokio::runtime::Builder::new_multi_thread().worker_threads(threads).enable_all().build()?;
    rt.block_on(async move {
        // the session of DBPlanBench's harness (modal_controller/db_base.py), so that both run one configuration
        let mut config = SessionConfig::new()
            .set_str("datafusion.sql_parser.dialect", "postgresql")
            .set_str("datafusion.execution.parquet.schema_force_view_types", "false")
            .set_str("datafusion.optimizer.expand_views_at_output", "true")
            .with_target_partitions(threads);
        for kv in &sets {
            let (k, v) = kv.split_once('=').expect("--set key=value");
            config = config.set_str(k, v);
        }
        // a limit on the memory of the operators that account for it (hash joins, aggregates, sorts): an arrangement
        // that would outgrow the machine fails with an error instead
        let mut env = datafusion::execution::runtime_env::RuntimeEnvBuilder::new();
        if let Some(gb) = memory {
            env = env.with_memory_limit((gb * 1e9) as usize, 1.0);
        }
        let ctx = SessionContext::new_with_config_rt(config, env.build_arc()?);
        let mut names = vec![];
        for e in std::fs::read_dir(&data)? {
            let p = e?.path();
            if p.extension().map(|x| x == "parquet").unwrap_or(false) {
                let name = p.file_stem().unwrap().to_str().unwrap().to_string();
                ctx.register_parquet(&name, p.to_str().unwrap(), ParquetReadOptions::default()).await?;
                names.push(name);
            }
        }
        let engine = Engine { ctx, settings: std::cell::RefCell::new(vec![]) };
        println!("{}", json!({"ok": true, "ready": true, "datafusion": datafusion::DATAFUSION_VERSION, "tables": names.len(), "threads": threads, "memory_gb": memory}));
        let stdin = std::io::stdin();
        for line in stdin.lock().lines() {
            let line = line?;
            if line.trim().is_empty() {
                continue;
            }
            let answer = match serde_json::from_str::<Value>(&line) {
                Ok(r) => match engine.handle(&r).await {
                    Ok(v) => v,
                    Err(e) => json!({"ok": false, "error": e.to_string()}),
                },
                Err(e) => json!({"ok": false, "error": format!("not JSON: {e}")}),
            };
            let mut out = std::io::stdout().lock();
            writeln!(out, "{answer}")?;
            out.flush()?;
        }
        Ok(())
    })
}
