// dbq for DuckDB (written against DuckDB v2.0.1): the two things the schedule layer needs from an engine.
//
//   lift     What DuckDB's optimizer made of a query, as data. A plan is read as blocks and what stands between them.
//            A block is a tree of inner joins (and cross products) with the filter on it; its leaves are base-table
//            scans or any other operator (a derived table, an aggregate: such a leaf is not looked into, except for
//            further blocks below it). A block is offered when every predicate over two of its leaves is an equality
//            of two columns. Per block: the leaves, the restrictions the query puts on base-table leaves, the key
//            equalities, and the arrangement the optimizer chose (join tree, which side each hash join builds on, its
//            row estimates). The semantics are read from the plan before optimization, the arrangements from the plan
//            after it. Everything else (aggregates, outer and anti joins, joins on an inequality, set operations) is
//            described as it stands and takes no decision.
//   impose   Another arrangement of the leaves of each block, written as trees over leaf numbers. It is applied before
//            DuckDB's optimizer runs, and what it does to the plan is two things that change no row: an inner join of
//            the block is written as a cross product with its conditions in the filter above, and the cross products
//            are re-ordered. DuckDB's own passes then turn the cross products into joins, exactly as they do for the
//            order the SQL text has. With `join_order` and `build_side_probe_side` disabled the optimizer keeps the
//            trees; after it has run, the plan is read again and the query is refused if a block's arrangement is not
//            the one that was asked for.
//
//            DuckDB's join ordering is also what estimates the scans and joins of a plan, so a tree imposed this way
//            is planned without those estimates. `SET dbq_estimates = true` imposes it another way: every join that
//            is an input of another join gets a projection of all its columns above it. DuckDB's join ordering takes
//            a projection as one relation, so it finds two relations at every join: it stays on, re-orders nothing,
//            and estimates the tree (`build_side_probe_side` and `projection_pullup` are the passes to disable then).
//            The price is measured in proto/duck/README.md: DuckDB's runtime filters from a join into the scans below
//            it stop at these projections.
//
// Nothing here writes a predicate; the only expressions it writes are the column references of those projections.
//
//   SET dbq_lift = true;      the next query's plan is described; SELECT dbq_last_plan() returns the description (JSON)
//   SET dbq_tree = '((2 0) (1 3));(8 7)';   impose: one tree per block. (L R) is a join whose right input builds the
//                                     hash table (DuckDB's convention). A number is a leaf: the table index of a
//                                     base-table leaf, the smallest table index below any other leaf.
//
// Two blocks that are the same joins of the same tables (a subquery that repeats the outer query) are planned once by
// DuckDB when their arrangements agree (its common-subplan pass). The plan then holds one of them, and the other is
// read as that one.
//
// Built as a loadable extension against the headers only (scripts/build-duckdb-ext.sh); proto/duck/ is the Python side.
#include "duckdb.hpp"
#include "duckdb/catalog/catalog_entry/table_catalog_entry.hpp"
#include "duckdb/execution/expression_executor_state.hpp"
#include "duckdb/function/scalar_function.hpp"
#include "duckdb/main/client_context.hpp"
#include "duckdb/main/client_context_state.hpp"
#include "duckdb/main/config.hpp"
#include "duckdb/main/extension/extension_loader.hpp"
#include "duckdb/optimizer/column_binding_replacer.hpp"
#include "duckdb/optimizer/optimizer.hpp"
#include "duckdb/optimizer/optimizer_extension.hpp"
#include "duckdb/planner/binder.hpp"
#include "duckdb/planner/expression/bound_columnref_expression.hpp"
#include "duckdb/planner/expression/bound_comparison_expression.hpp"
#include "duckdb/planner/expression/bound_conjunction_expression.hpp"
#include "duckdb/planner/expression_iterator.hpp"
#include "duckdb/planner/operator/logical_aggregate.hpp"
#include "duckdb/planner/operator/logical_comparison_join.hpp"
#include "duckdb/planner/operator/logical_cross_product.hpp"
#include "duckdb/planner/operator/logical_filter.hpp"
#include "duckdb/planner/operator/logical_get.hpp"
#include "duckdb/planner/operator/logical_projection.hpp"
#include "duckdb/common/enums/join_type.hpp"

#include <algorithm>
#include <chrono>
#include <map>
#include <set>
#include <sstream>

namespace duckdb {
namespace {

struct DbqError : public std::runtime_error {
	explicit DbqError(const string &what) : std::runtime_error(what) {
	}
};

string Quote(const string &s) {
	string out = "\"";
	for (unsigned char c : s) {
		if (c == '"' || c == '\\') {
			out += '\\';
			out += static_cast<char>(c);
		} else if (c < 0x20) {
			char buf[8];
			snprintf(buf, sizeof(buf), "\\u%04x", c);
			out += buf;
		} else {
			out += static_cast<char>(c);
		}
	}
	return out + "\"";
}

//! A leaf of a block as the plan after optimization is searched for it: by the base tables below it
struct LeafShape {
	idx_t id = 0;            // the number an arrangement names it by
	bool base = false;       // a base-table scan (anything else is not looked into)
	std::set<idx_t> gets;    // the table indices of the base tables below it
	string table;            // base: the table's name
};

struct BlockShape {
	vector<LeafShape> leaves;
	std::set<idx_t> all;     // the base tables below the block
};

//! What one optimization leaves for the caller and, between the two hooks, for itself
struct DbqState : public ClientContextState {
	string last;        // the description of the last plan that was lifted (JSON)
	string semantics;   // the part of it that the hook before optimization wrote
	vector<BlockShape> shapes;    // the blocks that hook found, in the order of the description
	vector<string> requested;     // per block: the arrangement that hook imposed ("" if none)
	bool have_plan = false;
	idx_t optimizations = 0;
	//! The time the optimizer took for the last query over base tables, from the entry of the first hook to the exit of
	//! the second (DuckDB plans a prepared statement again on every execution: a timing of executions subtracts this)
	std::chrono::steady_clock::time_point entered;
	bool timing = false;
	idx_t timed = 0;
	double optimize_ms = 0;
};

DbqState &State(ClientContext &context) {
	return *context.registered_state->GetOrCreate<DbqState>("dbq");
}

bool IsBaseGet(const LogicalOperator &op) {
	return op.type == LogicalOperatorType::LOGICAL_GET && op.Cast<LogicalGet>().GetTable();
}

void BaseGets(LogicalOperator &op, vector<reference<LogicalGet>> &out) {
	if (IsBaseGet(op)) {
		out.push_back(op.Cast<LogicalGet>());
	}
	for (auto &child : op.children) {
		BaseGets(*child, out);
	}
}

std::set<idx_t> GetSet(LogicalOperator &op) {
	vector<reference<LogicalGet>> gets;
	BaseGets(op, gets);
	std::set<idx_t> out;
	for (auto &g : gets) {
		out.insert(g.get().table_index.index);
	}
	return out;
}

//! A join of a block: a cross product, or an inner join with its conditions (`FROM a, b` gives cross products,
//! `a JOIN b ON ...` an inner join)
bool JoinNode(const LogicalOperator &op) {
	if (op.children.size() != 2) {
		return false;
	}
	if (op.type == LogicalOperatorType::LOGICAL_CROSS_PRODUCT) {
		return true;
	}
	if (op.type != LogicalOperatorType::LOGICAL_COMPARISON_JOIN) {
		return false;
	}
	auto &join = op.Cast<LogicalComparisonJoin>();
	return join.join_type == JoinType::INNER && !join.HasProjectionMap() && join.duplicate_eliminated_columns.empty();
}

//! The conditions of the inner joins of a block, each as a predicate: an inner join is a filter over a cross product
void JoinPredicates(const LogicalOperator &op, vector<unique_ptr<Expression>> &out) {
	if (!JoinNode(op)) {
		return;
	}
	if (op.type == LogicalOperatorType::LOGICAL_COMPARISON_JOIN) {
		for (auto &cond : op.Cast<LogicalComparisonJoin>().conditions) {
			out.push_back(JoinCondition::CreateExpression(cond.Copy()));
		}
	}
	for (auto &child : op.children) {
		JoinPredicates(*child, out);
	}
}

//! Column references are written `#<table index>.<column name>` for a column of a base table (the Python side puts
//! the alias in) and `#<table index>.c<position>` for a column another operator defines
struct Names {
	std::map<idx_t, reference<LogicalGet>> gets;

	explicit Names(LogicalOperator &op) {
		vector<reference<LogicalGet>> all;
		BaseGets(op, all);
		for (auto &g : all) {
			gets.emplace(g.get().table_index.index, g);
		}
	}

	bool Has(const ColumnBinding &b) const {
		return gets.count(b.table_index.index) > 0;
	}

	//! The name of a base-table column, without the table index
	string ColumnName(const ColumnBinding &b) const {
		auto it = gets.find(b.table_index.index);
		if (it == gets.end()) {
			throw DbqError("a column of table index " + to_string(b.table_index.index) + ", which is no base table of the plan");
		}
		auto &get = it->second.get();
		auto &ids = get.GetColumnIds();
		if (b.column_index.GetIndexUnsafe() >= ids.size()) {
			throw DbqError("a column binding outside the columns of its scan");
		}
		auto primary = ids[b.column_index.GetIndexUnsafe()].GetPrimaryIndex();
		if (primary >= get.names.size()) {
			throw DbqError("a column that is not a column of its table (a row id or a virtual column)");
		}
		return get.names[primary].GetIdentifierName();
	}

	string Column(const ColumnBinding &b) const {
		return "#" + to_string(b.table_index.index) + "." + ColumnName(b);
	}

	//! Any column: of a base table, or of another operator
	string Ref(const ColumnBinding &b) const {
		if (Has(b)) {
			return Column(b);
		}
		return "#" + to_string(b.table_index.index) + ".c" + to_string(b.column_index.GetIndexUnsafe());
	}

	//! The expression as text, columns written as above. A column of another operator keeps the name DuckDB prints it
	//! with, between \x01 and \x02 after the reference: the Python side writes the one or the other.
	string Render(const Expression &expr) const {
		auto copy = expr.Copy();
		ExpressionIterator::VisitExpressionMutable<BoundColumnRefExpression>(
		    copy, [&](BoundColumnRefExpression &ref, unique_ptr<Expression> &) {
			    if (Has(ref.Binding())) {
				    ref.SetAlias(Identifier(Column(ref.Binding())));
			    } else {
				    ref.SetAlias(Identifier(Ref(ref.Binding()) + "\x01" + ref.ToString() + "\x02"));
			    }
		    });
		return copy->ToString();
	}

	static std::set<idx_t> Tables(const Expression &expr) {
		std::set<idx_t> out;
		ExpressionIterator::VisitExpression<BoundColumnRefExpression>(
		    expr, [&](const BoundColumnRefExpression &ref) { out.insert(ref.Binding().table_index.index); });
		return out;
	}
};

void Conjuncts(const Expression &expr, vector<reference<const Expression>> &out) {
	if (expr.GetExpressionClass() == ExpressionClass::BOUND_CONJUNCTION &&
	    expr.GetExpressionType() == ExpressionType::CONJUNCTION_AND) {
		for (auto &child : expr.Cast<BoundConjunctionExpression>().GetChildren()) {
			Conjuncts(*child, out);
		}
		return;
	}
	out.push_back(expr);
}

// ---------------------------------------------------------------------------------------------------------------
// the arrangement text: `(L R)` nested over leaf numbers; one tree per block, separated by `;`
struct Tree {
	bool leaf = false;
	idx_t index = 0;
	unique_ptr<Tree> left, right;

	idx_t First() const {
		return leaf ? index : left->First();
	}
};

struct TreeParser {
	const string &text;
	idx_t pos = 0;

	explicit TreeParser(const string &text) : text(text) {
	}
	void Skip() {
		while (pos < text.size() && isspace(static_cast<unsigned char>(text[pos]))) {
			pos++;
		}
	}
	unique_ptr<Tree> Parse() {
		Skip();
		auto node = make_uniq<Tree>();
		if (pos < text.size() && text[pos] == '(') {
			pos++;
			node->left = Parse();
			node->right = Parse();
			Skip();
			if (pos >= text.size() || text[pos] != ')') {
				throw DbqError("dbq_tree: `)` expected at position " + to_string(pos));
			}
			pos++;
			return node;
		}
		idx_t start = pos;
		while (pos < text.size() && isdigit(static_cast<unsigned char>(text[pos]))) {
			pos++;
		}
		if (pos == start || pos - start > 9) {
			throw DbqError("dbq_tree: a table index or `(` expected at position " + to_string(start));
		}
		node->leaf = true;
		node->index = static_cast<idx_t>(std::stoull(text.substr(start, pos - start)));
		return node;
	}
	//! One tree per block
	vector<unique_ptr<Tree>> ParseAll() {
		vector<unique_ptr<Tree>> out;
		while (true) {
			out.push_back(Parse());
			Skip();
			if (pos == text.size()) {
				return out;
			}
			if (text[pos] != ';') {
				throw DbqError("dbq_tree: text after the tree at position " + to_string(pos));
			}
			pos++;
		}
	}
};

string Show(const Tree &t) {
	return t.leaf ? to_string(t.index) : "(" + Show(*t.left) + " " + Show(*t.right) + ")";
}

void LeavesOf(const Tree &t, std::set<idx_t> &out) {
	if (t.leaf) {
		out.insert(t.index);
	} else {
		LeavesOf(*t.left, out);
		LeavesOf(*t.right, out);
	}
}

//! A subtree of an imposed arrangement with, for every column it hands up, the binding the column had in the plan
//! and the binding it has now
struct Built {
	unique_ptr<LogicalOperator> op;
	vector<std::pair<ColumnBinding, ColumnBinding>> columns;
};

//! The tree as cross products. Unless `plain` (the default way), every join that is an input of another join gets a
//! projection of all its columns above it: DuckDB's join ordering takes a projection as one relation and orders below
//! it separately, so every join of the tree is a problem of two relations. Its join ordering then runs, re-orders
//! nothing, keeps the sides, and gives every scan and every join of the tree its estimate.
Built Build(const Tree &t, std::map<idx_t, unique_ptr<LogicalOperator>> &leaves, Binder &binder, bool top, bool plain) {
	Built out;
	if (t.leaf) {
		auto it = leaves.find(t.index);
		if (it == leaves.end() || !it->second) {
			throw DbqError("dbq_tree: table index " + to_string(t.index) + " is no leaf of the block, or is named twice");
		}
		out.op = std::move(it->second);
		for (auto &b : out.op->GetColumnBindings()) {
			out.columns.emplace_back(b, b);
		}
		return out;
	}
	auto left = Build(*t.left, leaves, binder, false, plain);
	auto right = Build(*t.right, leaves, binder, false, plain);
	out.columns = std::move(left.columns);
	out.columns.insert(out.columns.end(), right.columns.begin(), right.columns.end());
	out.op = make_uniq<LogicalCrossProduct>(std::move(left.op), std::move(right.op));
	if (top || plain) {
		return out;
	}
	out.op->ResolveOperatorTypes();
	auto bindings = out.op->GetColumnBindings();
	if (bindings.size() != out.columns.size() || out.op->types.size() != bindings.size()) {
		throw DbqError("the columns of a join of the tree do not line up");
	}
	auto index = binder.GenerateTableIndex();
	vector<unique_ptr<Expression>> expressions;
	for (idx_t i = 0; i < bindings.size(); i++) {
		expressions.push_back(make_uniq<BoundColumnRefExpression>(out.op->types[i], bindings[i]));
		out.columns[i].second = ColumnBinding(index, ProjectionIndex(i));
	}
	auto projection = make_uniq<LogicalProjection>(index, std::move(expressions));
	projection->children.push_back(std::move(out.op));
	out.op = std::move(projection);
	return out;
}

// ---------------------------------------------------------------------------------------------------------------
// before DuckDB's optimizer: find the blocks, read their semantics, impose arrangements
struct PreLeaf {
	unique_ptr<LogicalOperator> *slot = nullptr;
	LeafShape shape;
};

struct PreBlock {
	unique_ptr<LogicalOperator> *top = nullptr;   // the place in the plan that holds the block's top
	bool filtered = false;                        // the top is a filter over the joins
	vector<PreLeaf> leaves;
	bool offered = false;
	idx_t number = 0;                             // among the offered blocks
	vector<string> equalities, filters;
	std::map<idx_t, vector<string>> restrictions; // per base-table leaf
};

void LeafSlots(unique_ptr<LogicalOperator> &op, vector<unique_ptr<LogicalOperator> *> &out) {
	if (JoinNode(*op)) {
		for (auto &child : op->children) {
			LeafSlots(child, out);
		}
	} else {
		out.push_back(&op);
	}
}

//! The blocks of the plan, a block below a leaf of another one before that one
void Collect(unique_ptr<LogicalOperator> &slot, vector<PreBlock> &blocks) {
	auto &cur = *slot;
	bool filtered = cur.type == LogicalOperatorType::LOGICAL_FILTER && cur.children.size() == 1 &&
	                !cur.Cast<LogicalFilter>().HasProjectionMap() && JoinNode(*cur.children[0]);
	if (!filtered && !JoinNode(cur)) {
		for (auto &child : cur.children) {
			Collect(child, blocks);
		}
		return;
	}
	PreBlock block;
	block.top = &slot;
	block.filtered = filtered;
	vector<unique_ptr<LogicalOperator> *> slots;
	LeafSlots(filtered ? cur.children[0] : slot, slots);
	for (auto leaf_slot : slots) {
		PreLeaf leaf;
		leaf.slot = leaf_slot;
		auto &op = **leaf_slot;
		leaf.shape.base = IsBaseGet(op);
		leaf.shape.gets = GetSet(op);
		leaf.shape.id = leaf.shape.gets.empty() ? 0 : *leaf.shape.gets.begin();
		if (leaf.shape.base) {
			leaf.shape.table = op.Cast<LogicalGet>().GetTable()->name.GetIdentifierName();
		} else {
			Collect(*leaf_slot, blocks);
		}
		block.leaves.push_back(std::move(leaf));
	}
	blocks.push_back(std::move(block));
}

//! Whether the block is offered: every leaf holds a base table, and every predicate over two leaves is an equality of
//! two columns. Fills in what the description says of it.
void Analyse(PreBlock &block, const Names &names) {
	if (block.leaves.size() < 2) {
		return;
	}
	std::map<idx_t, idx_t> owner;   // table index of a column -> the leaf that hands it up
	for (idx_t k = 0; k < block.leaves.size(); k++) {
		auto &leaf = block.leaves[k];
		if (leaf.shape.gets.empty()) {
			return;
		}
		for (auto &b : (*leaf.slot)->GetColumnBindings()) {
			owner[b.table_index.index] = k;
		}
	}
	auto &top = **block.top;
	vector<reference<const Expression>> conjuncts;
	vector<unique_ptr<Expression>> join_predicates;
	if (block.filtered) {
		for (auto &expr : top.expressions) {
			Conjuncts(*expr, conjuncts);
		}
	}
	JoinPredicates(block.filtered ? *top.children[0] : top, join_predicates);
	for (auto &expr : join_predicates) {
		Conjuncts(*expr, conjuncts);
	}
	for (auto &c : conjuncts) {
		auto &expr = c.get();
		std::set<idx_t> touched;
		for (auto t : Names::Tables(expr)) {
			auto it = owner.find(t);
			if (it == owner.end()) {
				return;   // a column from outside the block
			}
			touched.insert(it->second);
		}
		if (touched.empty()) {
			block.filters.push_back(names.Render(expr));
			continue;
		}
		if (touched.size() == 1) {
			auto &leaf = block.leaves[*touched.begin()];
			if (leaf.shape.base) {
				block.restrictions[leaf.shape.id].push_back(names.Render(expr));
			} else {
				block.filters.push_back(names.Render(expr));
			}
			continue;
		}
		if (touched.size() == 2 && BoundComparisonExpression::IsComparison(expr) &&
		    expr.GetExpressionType() == ExpressionType::COMPARE_EQUAL) {
			auto &cmp = expr.Cast<BoundFunctionExpression>();
			auto &l = BoundComparisonExpression::Left(cmp);
			auto &r = BoundComparisonExpression::Right(cmp);
			if (l.GetExpressionClass() == ExpressionClass::BOUND_COLUMN_REF &&
			    r.GetExpressionClass() == ExpressionClass::BOUND_COLUMN_REF && l.GetReturnType() == r.GetReturnType()) {
				block.equalities.push_back("[" + Quote(names.Ref(l.Cast<BoundColumnRefExpression>().Binding())) + "," +
				                           Quote(names.Ref(r.Cast<BoundColumnRefExpression>().Binding())) + "]");
				continue;
			}
		}
		return;   // a predicate over several leaves that is not a column equality: the block stays as DuckDB plans it
	}
	block.offered = true;
}

struct PlanWriter {
	const Names &names;
	std::map<const LogicalOperator *, const PreBlock *> tops;
	std::ostringstream o;

	explicit PlanWriter(const Names &names) : names(names) {
	}

	void Expr(const Expression &e, bool &first) {
		o << (first ? "" : ",") << "[" << Quote(names.Render(e)) << "," << Quote(e.GetName().GetIdentifierName()) << ","
		  << Quote(e.GetReturnType().ToString()) << "]";
		first = false;
	}

	void Node(LogicalOperator &op) {
		if (op.type == LogicalOperatorType::LOGICAL_EXPLAIN && op.children.size() == 1) {
			Node(*op.children[0]);
			return;
		}
		if (IsBaseGet(op)) {
			o << "{\"scan\":" << op.Cast<LogicalGet>().table_index.index << "}";
			return;
		}
		auto it = tops.find(&op);
		if (it != tops.end()) {
			o << "{\"block\":" << it->second->number << ",\"inputs\":[";
			for (idx_t i = 0; i < it->second->leaves.size(); i++) {
				o << (i ? "," : "");
				Node(**it->second->leaves[i].slot);
			}
			o << "]}";
			return;
		}
		o << "{\"op\":" << Quote(LogicalOperatorToString(op.type));
		if (op.type == LogicalOperatorType::LOGICAL_COMPARISON_JOIN || op.type == LogicalOperatorType::LOGICAL_ANY_JOIN ||
		    op.type == LogicalOperatorType::LOGICAL_DELIM_JOIN || op.type == LogicalOperatorType::LOGICAL_ASOF_JOIN) {
			o << ",\"join\":" << Quote(JoinTypeToString(op.Cast<LogicalJoin>().join_type));
		}
		o << ",\"exprs\":[";
		bool first = true;
		if (op.type == LogicalOperatorType::LOGICAL_AGGREGATE_AND_GROUP_BY) {
			for (auto &g : op.Cast<LogicalAggregate>().groups) {
				Expr(*g, first);
			}
		}
		if (op.type == LogicalOperatorType::LOGICAL_COMPARISON_JOIN || op.type == LogicalOperatorType::LOGICAL_DELIM_JOIN ||
		    op.type == LogicalOperatorType::LOGICAL_ASOF_JOIN) {
			for (auto &cond : op.Cast<LogicalComparisonJoin>().conditions) {
				Expr(*JoinCondition::CreateExpression(cond.Copy()), first);
			}
		}
		for (auto &e : op.expressions) {
			Expr(*e, first);
		}
		o << "]";
		if (op.type == LogicalOperatorType::LOGICAL_AGGREGATE_AND_GROUP_BY) {
			o << ",\"groups\":" << op.Cast<LogicalAggregate>().groups.size();
		}
		// the columns this operator defines: those of its output that no input hands up
		std::set<idx_t> below;
		for (auto &child : op.children) {
			for (auto &b : child->GetColumnBindings()) {
				below.insert(b.table_index.index);
			}
		}
		o << ",\"defs\":[";
		auto bindings = op.GetColumnBindings();
		bool first_def = true;
		for (idx_t i = 0; i < bindings.size(); i++) {
			if (below.count(bindings[i].table_index.index) || names.Has(bindings[i])) {
				continue;
			}
			o << (first_def ? "" : ",") << "[" << Quote(names.Ref(bindings[i])) << ","
			  << Quote(i < op.types.size() ? op.types[i].ToString() : string("?")) << "]";
			first_def = false;
		}
		o << "],\"children\":[";
		for (idx_t i = 0; i < op.children.size(); i++) {
			o << (i ? "," : "");
			Node(*op.children[i]);
		}
		o << "]}";
	}
};

string Semantics(LogicalOperator &plan, const Names &names, const vector<PreBlock> &blocks) {
	std::map<idx_t, const vector<string> *> restrictions;
	for (auto &block : blocks) {
		if (block.offered) {
			for (auto &entry : block.restrictions) {
				restrictions[entry.first] = &entry.second;
			}
		}
	}
	std::ostringstream o;
	o << "\"leaves\":[";
	bool first = true;
	for (auto &entry : names.gets) {
		auto &get = entry.second.get();
		o << (first ? "" : ",") << "{\"index\":" << entry.first << ",\"table\":"
		  << Quote(get.GetTable()->name.GetIdentifierName()) << ",\"columns\":[";
		first = false;
		auto &ids = get.GetColumnIds();
		bool first_col = true;
		for (idx_t i = 0; i < ids.size(); i++) {
			auto primary = ids[i].GetPrimaryIndex();
			if (primary >= get.names.size()) {
				continue;
			}
			o << (first_col ? "" : ",") << "[" << Quote(get.names[primary].GetIdentifierName()) << ","
			  << Quote(get.returned_types[primary].ToString()) << "]";
			first_col = false;
		}
		o << "],\"restrictions\":[";
		auto it = restrictions.find(entry.first);
		if (it != restrictions.end()) {
			for (idx_t i = 0; i < it->second->size(); i++) {
				o << (i ? "," : "") << Quote((*it->second)[i]);
			}
		}
		o << "]}";
	}
	o << "],\"blocks\":[";
	first = true;
	PlanWriter writer(names);
	for (auto &block : blocks) {
		if (!block.offered) {
			continue;
		}
		writer.tops[block.top->get()] = &block;
		o << (first ? "" : ",") << "{\"leaves\":[";
		first = false;
		for (idx_t i = 0; i < block.leaves.size(); i++) {
			o << (i ? "," : "") << "{\"id\":" << block.leaves[i].shape.id << ",\"base\":"
			  << (block.leaves[i].shape.base ? "true" : "false") << "}";
		}
		o << "],\"equalities\":[";
		for (idx_t i = 0; i < block.equalities.size(); i++) {
			o << (i ? "," : "") << block.equalities[i];
		}
		o << "],\"filters\":[";
		for (idx_t i = 0; i < block.filters.size(); i++) {
			o << (i ? "," : "") << Quote(block.filters[i]);
		}
		o << "]}";
	}
	writer.Node(plan);
	o << "],\"plan\":" << writer.o.str();
	return o.str();
}

bool Setting(ClientContext &context, const char *name, Value &value) {
	return static_cast<bool>(context.TryGetCurrentSetting(Identifier(name), value)) && !value.IsNull();
}

//! The block as a filter over cross products in the order of `tree`: the conditions of its inner joins become
//! conjuncts of the filter
void Impose(PreBlock &block, const Tree &tree, Binder &binder, LogicalOperator &plan, bool plain) {
	auto &top = *block.top;
	auto &joins = block.filtered ? top->children[0] : top;
	vector<unique_ptr<Expression>> predicates;
	JoinPredicates(*joins, predicates);
	std::map<idx_t, unique_ptr<LogicalOperator>> leaves;
	for (auto &leaf : block.leaves) {
		leaves[leaf.shape.id] = std::move(*leaf.slot);
	}
	auto n = leaves.size();
	auto built = Build(tree, leaves, binder, true, plain);
	auto root = std::move(built.op);
	auto stop = root.get();
	for (auto &entry : leaves) {
		if (entry.second) {
			throw DbqError("dbq_tree: leaf " + to_string(entry.first) + " of the block is not in the tree (" + to_string(n) +
			               " leaves)");
		}
	}
	if (block.filtered) {
		for (auto &predicate : predicates) {
			top->expressions.push_back(std::move(predicate));
		}
		top->children[0] = std::move(root);
	} else if (!predicates.empty()) {
		auto filter = make_uniq<LogicalFilter>();
		filter->expressions = std::move(predicates);
		filter->children.push_back(std::move(root));
		top = std::move(filter);
	} else {
		top = std::move(root);
	}
	// what stands above the joins reads their columns through the projections now
	ColumnBindingReplacer replacer;
	for (auto &column : built.columns) {
		if (column.first != column.second) {
			replacer.replacement_bindings.emplace_back(column.first, column.second);
		}
	}
	if (!replacer.replacement_bindings.empty()) {
		replacer.stop_operator = stop;
		replacer.VisitOperator(plan);
	}
}

void BeforeOptimizer(OptimizerExtensionInput &input, unique_ptr<LogicalOperator> &plan) {
	auto &context = input.context;
	if (GetSet(*plan).empty()) {
		return;
	}
	auto &state = State(context);
	state.entered = std::chrono::steady_clock::now();
	state.timing = true;
	Value v;
	bool lift = Setting(context, "dbq_lift", v) && v.GetValue<bool>();
	string tree_text = Setting(context, "dbq_tree", v) ? v.ToString() : string();
	bool plain = !(Setting(context, "dbq_estimates", v) && v.GetValue<bool>());
	if (!lift && tree_text.empty()) {
		return;
	}
	// dbq_skip: blocks that are not offered, each named by one of its leaves. A block is offered before DuckDB's
	// optimizer runs; if the optimized plan then does not hold it as one tree of inner joins (a projection or a
	// semi join was put between its joins, it was taken apart), the description fails and names the block, and the
	// caller describes the query again without that block: its joins are then part of a fence, as DuckDB plans them.
	std::set<idx_t> skip;
	{
		string text = Setting(context, "dbq_skip", v) ? v.ToString() : string();
		idx_t pos = 0;
		while (pos < text.size()) {
			idx_t end = text.find(',', pos);
			end = end == string::npos ? text.size() : end;
			if (end > pos) {
				skip.insert(idx_t(std::stoull(text.substr(pos, end - pos))));
			}
			pos = end + 1;
		}
	}
	state.have_plan = false;
	state.requested.clear();
	state.shapes.clear();
	state.semantics.clear();
	try {
		plan->ResolveOperatorTypes();
		Names names(*plan);
		vector<PreBlock> blocks;
		Collect(plan, blocks);
		idx_t offered = 0;
		for (auto &block : blocks) {
			Analyse(block, names);
			for (auto &leaf : block.leaves) {
				if (skip.count(leaf.shape.id)) {
					block.offered = false;
				}
			}
			if (block.offered) {
				block.number = offered++;
			}
		}
		state.semantics = Semantics(*plan, names, blocks);
		vector<reference<PreBlock>> numbered;
		for (auto &block : blocks) {
			if (!block.offered) {
				continue;
			}
			numbered.push_back(block);
			BlockShape shape;
			for (auto &leaf : block.leaves) {
				shape.leaves.push_back(leaf.shape);
				shape.all.insert(leaf.shape.gets.begin(), leaf.shape.gets.end());
			}
			state.shapes.push_back(std::move(shape));
		}
		state.requested.assign(numbered.size(), string());
		if (!tree_text.empty()) {
			auto trees = TreeParser(tree_text).ParseAll();
			vector<const Tree *> tree_of(numbered.size(), nullptr);
			// A tree belongs to the block that has exactly its leaves. (Not: the block that has its first leaf. An input
			// of a block that is not a base table is numbered by the smallest table below it, and a block below that
			// input may have a leaf of the same number.)
			for (auto &tree : trees) {
				auto first = tree->First();
				std::set<idx_t> wanted;
				LeavesOf(*tree, wanted);
				bool placed = false;
				for (idx_t b = 0; b < numbered.size() && !placed; b++) {
					std::set<idx_t> have;
					for (auto &leaf : numbered[b].get().leaves) {
						have.insert(leaf.shape.id);
					}
					if (have != wanted) {
						continue;
					}
					if (tree_of[b]) {
						throw DbqError("dbq_tree: two trees for one block (leaf " + to_string(first) + ")");
					}
					tree_of[b] = tree.get();
					placed = true;
				}
				if (!placed) {
					throw DbqError("dbq_tree: the plan has no block of inner joins with the leaves of the tree that starts with " +
					               to_string(first));
				}
			}
			// a block below a leaf of another one comes first in `blocks`: what its rewrite replaces stays in place
			for (idx_t b = 0; b < numbered.size(); b++) {
				if (!tree_of[b]) {
					throw DbqError("dbq_tree: no tree for the block with leaf " +
					               to_string(numbered[b].get().leaves[0].shape.id) + " (an arrangement names every block)");
				}
				Impose(numbered[b].get(), *tree_of[b], input.optimizer.binder, *plan, plain);
				state.requested[b] = Show(*tree_of[b]);
			}
			plan->ResolveOperatorTypes();
		}
		state.have_plan = true;
	} catch (DbqError &e) {
		state.last = "{\"ok\":false,\"error\":" + Quote(e.what()) + "}";
		if (!tree_text.empty()) {
			throw InvalidInputException("dbq: %s", e.what());
		}
	}
}

// ---------------------------------------------------------------------------------------------------------------
// after DuckDB's optimizer: read the arrangements
struct Arrangement {
	const Names &names;
	const BlockShape &shape;
	//! An imposed arrangement is compared by its shape; its plan may carry projections and filters between the joins
	//! (DuckDB compresses join payloads when it has no join estimates, and derives range filters from the statistics
	//! of join keys), and a key read through a projection is then not named
	bool imposed;
	//! A block that DuckDB planned once for two blocks is read under the leaf numbers of the other one
	const std::map<idx_t, idx_t> *rename;
	std::set<idx_t> seen;
	std::set<const LogicalOperator *> joins;
	vector<reference<LogicalOperator>> leaf_ops;
	std::ostringstream json;

	Arrangement(const Names &names, const BlockShape &shape, bool imposed, const std::map<idx_t, idx_t> *rename = nullptr)
	    : names(names), shape(shape), imposed(imposed), rename(rename) {
	}

	static string Estimate(const LogicalOperator &op) {
		return op.has_estimated_cardinality ? to_string(op.estimated_cardinality) : "null";
	}

	idx_t Map(idx_t index) const {
		if (!rename) {
			return index;
		}
		auto it = rename->find(index);
		return it == rename->end() ? index : it->second;
	}

	string Key(const ColumnBinding &b) const {
		return "#" + to_string(Map(b.table_index.index)) + "." + names.ColumnName(b);
	}

	//! Writes the node as JSON and returns it as arrangement text
	string Walk(LogicalOperator &op) {
		auto gets = GetSet(op);
		idx_t inside = 0;
		for (auto &leaf : shape.leaves) {
			if (leaf.gets == gets) {
				if (!seen.insert(leaf.id).second) {
					throw DbqError("the optimizer's plan reads leaf " + to_string(leaf.id) + " of the block twice");
				}
				leaf_ops.push_back(op);
				json << "{\"leaf\":" << Map(leaf.id) << ",\"rows\":" << Estimate(op) << ",\"operator\":"
				     << Quote(LogicalOperatorToString(op.type)) << "}";
				return to_string(Map(leaf.id));
			}
			bool any = false, all = true;
			for (auto g : leaf.gets) {
				if (gets.count(g)) {
					any = true;
				} else {
					all = false;
				}
			}
			if (any && !all) {
				throw DbqError("the optimizer's plan takes leaf " + to_string(leaf.id) + " of a block apart");
			}
			inside += any;
		}
		if (inside < 2) {
			throw DbqError("a join input of the optimizer's plan is no leaf of the block");
		}
		if (imposed && op.children.size() == 1 &&
		    (op.type == LogicalOperatorType::LOGICAL_PROJECTION || op.type == LogicalOperatorType::LOGICAL_FILTER ||
		     op.type == LogicalOperatorType::LOGICAL_AGGREGATE_AND_GROUP_BY)) {
			// neither re-arranges anything. The aggregate is the partial aggregation that DuckDB's pass
			// partial_aggregate_pushdown puts below a join after the join order is fixed (a block has none of its own)
			return Walk(*op.children[0]);
		}
		if (op.type != LogicalOperatorType::LOGICAL_COMPARISON_JOIN) {
			throw DbqError("the optimizer's plan has a " + LogicalOperatorToString(op.type) +
			               " above more than one leaf of a block (a block is inner equi-joins only)");
		}
		auto &join = op.Cast<LogicalComparisonJoin>();
		if (join.join_type != JoinType::INNER) {
			throw DbqError("the optimizer's plan has a join inside a block that is not an inner join");
		}
		joins.insert(&op);
		string keys;
		for (auto &cond : join.conditions) {
			if (!cond.IsComparison() || cond.GetComparisonType() != ExpressionType::COMPARE_EQUAL) {
				throw DbqError("a join condition of the optimizer's plan is not an equality");
			}
			auto &l = cond.GetLHS();
			auto &r = cond.GetRHS();
			bool named = l.GetExpressionClass() == ExpressionClass::BOUND_COLUMN_REF &&
			             r.GetExpressionClass() == ExpressionClass::BOUND_COLUMN_REF &&
			             names.Has(l.Cast<BoundColumnRefExpression>().Binding()) &&
			             names.Has(r.Cast<BoundColumnRefExpression>().Binding());
			keys += string(keys.empty() ? "" : ",") +
			        (named ? "[" + Quote(Key(l.Cast<BoundColumnRefExpression>().Binding())) + "," +
			                     Quote(Key(r.Cast<BoundColumnRefExpression>().Binding())) + "]"
			               : string("null"));
		}
		json << "{\"rows\":" << Estimate(op) << ",\"keys\":[" << keys << "],\"left\":";
		auto left = Walk(*op.children[0]);
		json << ",\"right\":";
		auto right = Walk(*op.children[1]);
		json << "}";
		return "(" + left + " " + right + ")";
	}
};

struct Reader {
	const Names &names;
	DbqState &state;
	const vector<string> &requested;
	vector<bool> found;
	vector<string> json, text;
	vector<LogicalOperator *> top;
	std::set<const LogicalOperator *> block_joins;

	Reader(const Names &names, DbqState &state, const vector<string> &requested)
	    : names(names), state(state), requested(requested), found(state.shapes.size(), false), json(state.shapes.size()),
	      text(state.shapes.size()), top(state.shapes.size(), nullptr) {
	}

	void Visit(LogicalOperator &op) {
		auto gets = GetSet(op);
		for (idx_t b = 0; b < state.shapes.size(); b++) {
			if (found[b] || state.shapes[b].all != gets) {
				continue;
			}
			// the top of the block's joins: the lowest operator that still has every base table of the block below it
			auto cur = &op;
			while (true) {
				LogicalOperator *next = nullptr;
				for (auto &child : cur->children) {
					if (GetSet(*child) == gets) {
						next = child.get();
					}
				}
				if (!next) {
					break;
				}
				cur = next;
			}
			Arrangement arrangement(names, state.shapes[b], !requested[b].empty());
			try {
				text[b] = arrangement.Walk(*cur);
			} catch (DbqError &e) {   // name the block, so that the caller can leave it out (dbq_skip)
				throw DbqError(string(e.what()) + " (block with leaf " + to_string(state.shapes[b].leaves[0].id) + ")");
			}
			json[b] = arrangement.json.str();
			top[b] = cur;
			found[b] = true;
			block_joins.insert(arrangement.joins.begin(), arrangement.joins.end());
			for (auto &leaf : arrangement.leaf_ops) {
				Visit(leaf.get());   // a block below a leaf
			}
			return;
		}
		for (auto &child : op.children) {
			Visit(*child);
		}
	}

	//! A block that is not in the plan: DuckDB plans two blocks once when they are the same joins of the same tables
	//! in the same arrangement. Such a block is read as its twin, under its own leaf numbers.
	void Twin(idx_t b) {
		auto &shape = state.shapes[b];
		for (auto g : shape.all) {
			if (names.gets.count(g)) {
				throw DbqError("the optimizer's plan does not hold the block with leaf " + to_string(shape.leaves[0].id) +
				               " as one tree of joins");
			}
		}
		for (idx_t a = 0; a < state.shapes.size(); a++) {
			auto &other = state.shapes[a];
			if (!top[a] || other.leaves.size() != shape.leaves.size()) {
				continue;
			}
			std::map<idx_t, idx_t> rename;
			bool same = true;
			for (idx_t k = 0; k < shape.leaves.size() && same; k++) {
				same = shape.leaves[k].base && other.leaves[k].base && shape.leaves[k].table == other.leaves[k].table;
				rename[other.leaves[k].id] = shape.leaves[k].id;
			}
			if (!same) {
				continue;
			}
			Arrangement arrangement(names, other, !requested[b].empty(), &rename);
			text[b] = arrangement.Walk(*top[a]);
			json[b] = arrangement.json.str();
			found[b] = true;
			return;
		}
		throw DbqError("the optimizer's plan has no block with leaf " + to_string(shape.leaves[0].id));
	}
};

//! The joins outside the blocks, each by its kind (a join that DuckDB turned around has another kind: RIGHT for LEFT,
//! RIGHT_ANTI for ANTI; the sides of an inner join on an inequality are not told apart). With an arrangement
//! imposed, the two passes that are off are off for these joins as well: the caller compares this list with the one
//! of DuckDB's own plan.
void FixedJoins(const LogicalOperator &op, const std::set<const LogicalOperator *> &block_joins, vector<string> &out) {
	if (op.children.size() == 2 && !block_joins.count(&op)) {
		string kind;
		switch (op.type) {
		case LogicalOperatorType::LOGICAL_COMPARISON_JOIN:
		case LogicalOperatorType::LOGICAL_DELIM_JOIN:
		case LogicalOperatorType::LOGICAL_ANY_JOIN:
		case LogicalOperatorType::LOGICAL_ASOF_JOIN:
			kind = JoinTypeToString(op.Cast<LogicalJoin>().join_type);
			break;
		case LogicalOperatorType::LOGICAL_CROSS_PRODUCT:
			kind = "CROSS";
			break;
		default:
			break;
		}
		if (!kind.empty()) {
			out.push_back(kind);
		}
	}
	for (auto &child : op.children) {
		FixedJoins(*child, block_joins, out);
	}
}

void Describe(ClientContext &context, DbqState &state, unique_ptr<LogicalOperator> &plan);

void AfterOptimizer(OptimizerExtensionInput &input, unique_ptr<LogicalOperator> &plan) {
	auto &context = input.context;
	auto &state = State(context);
	bool timing = state.timing;
	state.timing = false;
	Describe(context, state, plan);
	if (timing) {
		state.optimize_ms = std::chrono::duration<double, std::milli>(std::chrono::steady_clock::now() - state.entered).count();
		state.timed++;
	}
}

void Describe(ClientContext &context, DbqState &state, unique_ptr<LogicalOperator> &plan) {
	if (!state.have_plan) {
		return;
	}
	state.have_plan = false;
	state.optimizations++;
	vector<string> requested = std::move(state.requested);
	state.requested.clear();
	bool imposed = false;
	for (auto &r : requested) {
		imposed = imposed || !r.empty();
	}
	try {
		Names names(*plan);
		Reader reader(names, state, requested);
		reader.Visit(*plan);
		for (idx_t b = 0; b < state.shapes.size(); b++) {
			if (!reader.found[b]) {
				reader.Twin(b);
			}
			if (!requested[b].empty() && reader.text[b] != requested[b]) {
				throw DbqError("the optimizer did not keep the arrangement: asked for " + requested[b] + ", its plan has " +
				               reader.text[b] + " (are the passes that re-arrange joins disabled?) (block with leaf " +
				               to_string(state.shapes[b].leaves[0].id) + ")");
			}
		}
		std::ostringstream o;
		o << "{\"ok\":true," << state.semantics << ",\"arrangements\":[";
		string all;
		for (idx_t b = 0; b < state.shapes.size(); b++) {
			o << (b ? "," : "") << "{\"tree\":" << reader.json[b] << ",\"arrangement\":" << Quote(reader.text[b])
			  << ",\"shared\":" << (reader.top[b] ? "false" : "true") << "}";
			all += string(b ? ";" : "") + reader.text[b];
		}
		o << "],\"arrangement\":" << Quote(all) << ",\"scans\":{";
		bool first = true;
		for (auto &entry : names.gets) {
			auto &get = entry.second.get();
			o << (first ? "" : ",") << Quote(to_string(entry.first)) << ":" << Arrangement::Estimate(get);
			first = false;
		}
		vector<string> fixed;
		FixedJoins(*plan, reader.block_joins, fixed);
		std::sort(fixed.begin(), fixed.end());
		o << "},\"fixed\":[";
		for (idx_t i = 0; i < fixed.size(); i++) {
			o << (i ? "," : "") << Quote(fixed[i]);
		}
		o << "],\"imposed\":" << (imposed ? "true" : "false") << ",\"optimizations\":" << state.optimizations << "}";
		state.last = o.str();
	} catch (DbqError &e) {
		state.last = "{\"ok\":false,\"error\":" + Quote(e.what()) + "}";
		if (imposed) {
			throw InvalidInputException("dbq: %s", e.what());
		}
	}
}

void LastPlan(DataChunk &args, ExpressionState &state, Vector &result) {
	result.SetVectorType(VectorType::CONSTANT_VECTOR);
	result.SetValue(0, Value(State(state.GetContext()).last));
}

//! "<number of timed optimizations> <milliseconds of the last one>"
void LastOptimize(DataChunk &args, ExpressionState &state, Vector &result) {
	auto &s = State(state.GetContext());
	result.SetVectorType(VectorType::CONSTANT_VECTOR);
	result.SetValue(0, Value(to_string(s.timed) + " " + to_string(s.optimize_ms)));
}

} // namespace
} // namespace duckdb

extern "C" {
DUCKDB_CPP_EXTENSION_ENTRY(dbq, loader) {
	using namespace duckdb;
	auto &config = DBConfig::GetConfig(loader.GetDatabaseInstance());
	config.AddExtensionOption(Identifier("dbq_lift"), "describe the plan of the next queries (SELECT dbq_last_plan())",
	                          LogicalType::BOOLEAN, Value::BOOLEAN(false));
	config.AddExtensionOption(Identifier("dbq_tree"), "the arrangement to impose on the next queries, as a tree over table indices",
	                          LogicalType::VARCHAR, Value(""));
	config.AddExtensionOption(Identifier("dbq_skip"), "blocks that are not offered: one leaf of each, comma-separated",
	                          LogicalType::VARCHAR, Value(""));
	config.AddExtensionOption(Identifier("dbq_estimates"),
	                          "impose a tree with a projection above every inner join: join_order stays on and estimates the tree",
	                          LogicalType::BOOLEAN, Value::BOOLEAN(false));
	OptimizerExtension extension;
	extension.pre_optimize_function = BeforeOptimizer;
	extension.optimize_function = AfterOptimizer;
	OptimizerExtension::Register(config, std::move(extension));
	ScalarFunction last("dbq_last_plan", {}, LogicalType::VARCHAR, LastPlan);
	last.SetVolatile();
	loader.RegisterFunction(last);
	ScalarFunction optimize("dbq_last_optimize", {}, LogicalType::VARCHAR, LastOptimize);
	optimize.SetVolatile();
	loader.RegisterFunction(optimize);
}
}
