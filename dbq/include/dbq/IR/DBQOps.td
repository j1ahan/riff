#ifndef DBQ_OPS
#define DBQ_OPS

include "mlir/IR/OpBase.td"
include "mlir/IR/EnumAttr.td"
include "mlir/IR/Properties.td"
include "mlir/Interfaces/SideEffectInterfaces.td"
include "mlir/IR/SymbolInterfaces.td"

//===----------------------------------------------------------------------===//
// dbq: a "decision IR" for query execution.
//
// Operands, regions and column definitions are *semantics* (not to be changed
// by an LLM); attributes named strategy / build / ... are *physical decisions*
// drawn from closed enumerations. Every decision has a semantics-preserving
// lowering to LingoDB's relalg dialect (see Conversion/DBQ).
//===----------------------------------------------------------------------===//

def DBQ_Dialect : Dialect {
  let name = "dbq";
  let cppNamespace = "::lingodb::compiler::dialect::dbq";
  let summary = "decision-level query IR on top of relalg";
  let useDefaultAttributePrinterParser = 0;
}

def DBQ_TupleStream : Type<CPred<"mlir::isa<::lingodb::compiler::dialect::tuples::TupleStreamType>($_self)">, "tuple stream"> {
  let builderCall = "::lingodb::compiler::dialect::tuples::TupleStreamType::get($_builder.getContext())";
}

class DBQ_Op<string mnemonic, list<Trait> traits = []> : Op<DBQ_Dialect, mnemonic, traits>;

//===----------------------------------------------------------------------===//
// Enumerations (closed decision sets)
//===----------------------------------------------------------------------===//

def DBQ_JoinKind_Inner      : I64EnumAttrCase<"inner", 0>;
def DBQ_JoinKind_Semi       : I64EnumAttrCase<"semi", 1>;
def DBQ_JoinKind_Anti       : I64EnumAttrCase<"anti", 2>;
def DBQ_JoinKind_Outer      : I64EnumAttrCase<"outer", 3>;
def DBQ_JoinKind_Full       : I64EnumAttrCase<"full", 4>;
def DBQ_JoinKind_Single     : I64EnumAttrCase<"single", 5>;
def DBQ_JoinKind_Mark       : I64EnumAttrCase<"mark", 6>;
def DBQ_JoinKind_Collection : I64EnumAttrCase<"collection", 7>;
def DBQ_JoinKind : I64EnumAttr<"JoinKind", "join kind (semantics)",
  [DBQ_JoinKind_Inner, DBQ_JoinKind_Semi, DBQ_JoinKind_Anti, DBQ_JoinKind_Outer, DBQ_JoinKind_Full,
   DBQ_JoinKind_Single, DBQ_JoinKind_Mark, DBQ_JoinKind_Collection]> {
  let cppNamespace = "::lingodb::compiler::dialect::dbq";
}

def DBQ_JoinStrategy_Hash       : I64EnumAttrCase<"hash", 0>;
def DBQ_JoinStrategy_IndexNL    : I64EnumAttrCase<"index_nl", 1>;
def DBQ_JoinStrategy_NestedLoop : I64EnumAttrCase<"nested_loop", 2>;
// device-only strategies (executor over dictionary-encoded columns): position table over the key domain
// (one side has unique keys), CSR over the build side (duplicate keys on both sides)
def DBQ_JoinStrategy_DomainPosition : I64EnumAttrCase<"domain_position", 3>;
def DBQ_JoinStrategy_CSR            : I64EnumAttrCase<"csr", 4>;
def DBQ_JoinStrategy : I64EnumAttr<"JoinStrategy", "join algorithm (decision)",
  [DBQ_JoinStrategy_Hash, DBQ_JoinStrategy_IndexNL, DBQ_JoinStrategy_NestedLoop,
   DBQ_JoinStrategy_DomainPosition, DBQ_JoinStrategy_CSR]> {
  let cppNamespace = "::lingodb::compiler::dialect::dbq";
}

def DBQ_Side_Left  : I64EnumAttrCase<"left", 0>;
def DBQ_Side_Right : I64EnumAttrCase<"right", 1>;
def DBQ_Side : I64EnumAttr<"Side", "which operand is materialized / built (decision)",
  [DBQ_Side_Left, DBQ_Side_Right]> {
  let cppNamespace = "::lingodb::compiler::dialect::dbq";
}

def DBQ_AggStrategy_Hash : I64EnumAttrCase<"hash", 0>;
def DBQ_AggStrategy : I64EnumAttr<"AggStrategy", "aggregation algorithm (decision)",
  [DBQ_AggStrategy_Hash]> {
  let cppNamespace = "::lingodb::compiler::dialect::dbq";
}

def DBQ_TopKStrategy_Heap      : I64EnumAttrCase<"heap", 0>;
def DBQ_TopKStrategy_SortLimit : I64EnumAttrCase<"sort_limit", 1>;
def DBQ_TopKStrategy : I64EnumAttr<"TopKStrategy", "top-k algorithm (decision)",
  [DBQ_TopKStrategy_Heap, DBQ_TopKStrategy_SortLimit]> {
  let cppNamespace = "::lingodb::compiler::dialect::dbq";
}

def DBQ_ScanStrategy_Full : I64EnumAttrCase<"full", 0>;
def DBQ_ScanStrategy : I64EnumAttr<"ScanStrategy", "scan strategy (decision)",
  [DBQ_ScanStrategy_Full]> {
  let cppNamespace = "::lingodb::compiler::dialect::dbq";
}

def DBQ_GJBehavior_Inner : I64EnumAttrCase<"inner", 0>;
def DBQ_GJBehavior_Outer : I64EnumAttrCase<"outer", 1>;
def DBQ_GJBehavior : I64EnumAttr<"GJBehavior", "groupjoin behavior (semantics)",
  [DBQ_GJBehavior_Inner, DBQ_GJBehavior_Outer]> {
  let cppNamespace = "::lingodb::compiler::dialect::dbq";
}

def DBQ_SetSemantic_Distinct : I64EnumAttrCase<"distinct", 0>;
def DBQ_SetSemantic_All      : I64EnumAttrCase<"all", 1>;
def DBQ_SetSemantic : I64EnumAttr<"SetSemantic", "", [DBQ_SetSemantic_Distinct, DBQ_SetSemantic_All]> {
  let cppNamespace = "::lingodb::compiler::dialect::dbq";
}

//===----------------------------------------------------------------------===//
// Workload-level: storage description (decisions here are Phase D; v0.1 records
// only what the catalog knows).
//===----------------------------------------------------------------------===//

def DBQ_TableOp : DBQ_Op<"table", [Symbol]> {
  let summary = "base table with storage decisions";
  let arguments = (ins SymbolNameAttr:$sym_name, DictionaryAttr:$columns,
                       OptionalAttr<ArrayAttr>:$primary_key,
                       // catalog fact, not a decision: index name -> its key columns in the index's order
                       // (`indexes = {orders.pk = ["o_orderkey"]}`). What the check's rule for index joins checks a
                       // `strategy = index_nl` join against.
                       OptionalAttr<DictionaryAttr>:$indexes,
                       OptionalAttr<ArrayAttr>:$sort_by,
                       // storage decision: string predicates evaluated once on the sorted dictionary and
                       // applied by a gather ("dictionary", default) or row by row on the stored strings ("row")
                       OptionalAttr<StrAttr>:$string_predicates);
  let assemblyFormat = [{ $sym_name attr-dict }];
  let hasVerifier = 1;
}

//===----------------------------------------------------------------------===//
// Query operators
//===----------------------------------------------------------------------===//

def DBQ_ScanOp : DBQ_Op<"scan", [Pure]> {
  let summary = "scan a base table; `pushdown` lists the pushed-down scan restrictions in evaluation order (the order is a decision, the set is semantics)";
  let arguments = (ins StrAttr:$table_identifier, DictionaryAttr:$columns,
                       Property<"lingodb::runtime::DatasourceRestrictionProperty">:$restriction,
                       DBQ_ScanStrategy:$strategy);
  let results = (outs DBQ_TupleStream:$result);
  let hasCustomAssemblyFormat = 1;
}

def DBQ_FilterOp : DBQ_Op<"filter", [Pure]> {
  let summary = "filter tuples (predicate region is semantics)";
  let arguments = (ins DBQ_TupleStream:$rel);
  let results = (outs DBQ_TupleStream:$result);
  let regions = (region SizedRegion<1>:$predicate);
  let assemblyFormat = [{ $rel custom<CustRegion>($predicate) attr-dict-with-keyword }];
}

def DBQ_MapOp : DBQ_Op<"map", [Pure]> {
  let summary = "compute new columns";
  let arguments = (ins DBQ_TupleStream:$rel, ArrayAttr:$computed_cols);
  let results = (outs DBQ_TupleStream:$result);
  let regions = (region SizedRegion<1>:$predicate);
  let assemblyFormat = [{ $rel `computes` `:` custom<CustDefArr>($computed_cols) custom<CustRegion>($predicate) attr-dict-with-keyword }];
}

def DBQ_JoinOp : DBQ_Op<"join", [Pure]> {
  let summary = "join with explicit algorithm and build side";
  let description = [{
    `kind`, operands, `on` keys, the predicate region and `mapping` are semantics.
    `strategy` and `build` are decisions. `build = left` means the left operand is
    materialized (hash table / buffer) and the right operand is streamed through it.
    `strategy = index_nl` additionally needs `index` and `table` (the left operand must
    be a scan of `table`, which has a hash index `index` on exactly the left keys).
  }];
  let arguments = (ins DBQ_JoinKind:$kind, DBQ_TupleStream:$left, DBQ_TupleStream:$right,
                       OptionalAttr<ArrayAttr>:$left_keys, OptionalAttr<ArrayAttr>:$right_keys,
                       OptionalAttr<ArrayAttr>:$nulls_equal,
                       OptionalAttr<ArrayAttr>:$mapping,
                       DBQ_JoinStrategy:$strategy, DBQ_Side:$build,
                       OptionalAttr<StrAttr>:$index, OptionalAttr<StrAttr>:$table,
                       UnitAttr:$constant);
  let results = (outs DBQ_TupleStream:$result);
  let regions = (region SizedRegion<1>:$predicate);
  let assemblyFormat = [{ $kind $left `,` $right custom<OptKeys>($left_keys, $right_keys) custom<CustRegion>($predicate)
                          custom<OptMapping>($mapping) `strategy` `=` $strategy `build` `=` $build attr-dict-with-keyword }];
  let hasVerifier = 1;
}

def DBQ_GroupJoinOp : DBQ_Op<"groupjoin", [Pure]> {
  let summary = "fused join + aggregation (left is built, right is probed and aggregated)";
  let arguments = (ins DBQ_TupleStream:$left, DBQ_TupleStream:$right, DBQ_GJBehavior:$behavior,
                       ArrayAttr:$leftCols, ArrayAttr:$rightCols, ArrayAttr:$mapped_cols, ArrayAttr:$computed_cols);
  let results = (outs DBQ_TupleStream:$result);
  let regions = (region SizedRegion<1>:$predicate, SizedRegion<1>:$map_func, SizedRegion<1>:$aggr_func);
  let assemblyFormat = [{ $left `,` $right `behavior` `=` $behavior custom<CustRefArr>($leftCols) `=` custom<CustRefArr>($rightCols)
                          custom<CustRegion>($predicate) `mapped` `:` custom<CustDefArr>($mapped_cols) custom<CustRegion>($map_func)
                          `computes` `:` custom<CustDefArr>($computed_cols) custom<CustRegion>($aggr_func) attr-dict-with-keyword }];
}

def DBQ_AggregateOp : DBQ_Op<"aggregate", [Pure]> {
  let summary = "group-by aggregation";
  let arguments = (ins DBQ_TupleStream:$rel, ArrayAttr:$group_by_cols, ArrayAttr:$computed_cols, DBQ_AggStrategy:$strategy);
  let results = (outs DBQ_TupleStream:$result);
  let regions = (region SizedRegion<1>:$aggr_func);
  let assemblyFormat = [{ $rel custom<CustRefArr>($group_by_cols) `computes` `:` custom<CustDefArr>($computed_cols)
                          custom<CustRegion>($aggr_func) `strategy` `=` $strategy attr-dict-with-keyword }];
}

def DBQ_SortOp : DBQ_Op<"sort", [Pure]> {
  let summary = "sort";
  let arguments = (ins DBQ_TupleStream:$rel, ArrayAttr:$sortspecs);
  let results = (outs DBQ_TupleStream:$result);
  let assemblyFormat = [{ $rel custom<SortSpecs>($sortspecs) attr-dict }];
}

def DBQ_TopKOp : DBQ_Op<"topk", [Pure]> {
  let summary = "top-k with explicit algorithm";
  let arguments = (ins I32Attr:$max_rows, DBQ_TupleStream:$rel, ArrayAttr:$sortspecs, DBQ_TopKStrategy:$strategy);
  let results = (outs DBQ_TupleStream:$result);
  let assemblyFormat = [{ $max_rows $rel custom<SortSpecs>($sortspecs) `strategy` `=` $strategy attr-dict }];
  let hasVerifier = 1;
}

def DBQ_LimitOp : DBQ_Op<"limit", [Pure]> {
  let summary = "limit";
  let arguments = (ins I32Attr:$max_rows, DBQ_TupleStream:$rel);
  let results = (outs DBQ_TupleStream:$result);
  let assemblyFormat = [{ $max_rows $rel attr-dict }];
}

def DBQ_RenameOp : DBQ_Op<"rename", [Pure]> {
  let summary = "rename columns";
  let arguments = (ins DBQ_TupleStream:$rel, ArrayAttr:$columns);
  let results = (outs DBQ_TupleStream:$result);
  let assemblyFormat = [{ $rel `renamed` `:` custom<CustDefArr>($columns) attr-dict-with-keyword }];
}

def DBQ_ProjectOp : DBQ_Op<"project", [Pure]> {
  let summary = "projection";
  let arguments = (ins DBQ_SetSemantic:$set_semantic, DBQ_TupleStream:$rel, ArrayAttr:$cols);
  let results = (outs DBQ_TupleStream:$result);
  let assemblyFormat = [{ $set_semantic custom<CustRefArr>($cols) $rel attr-dict }];
}

def DBQ_CrossProductOp : DBQ_Op<"crossproduct", [Pure]> {
  let summary = "cross product";
  let arguments = (ins DBQ_TupleStream:$left, DBQ_TupleStream:$right);
  let results = (outs DBQ_TupleStream:$result);
  let assemblyFormat = [{ $left `,` $right attr-dict }];
}

def DBQ_FenceOp : DBQ_Op<"fence", [Pure]> {
  let summary = "an operator the plan does not take apart";
  let description = [{
    A set operation, a window function or a mark join: the body holds LingoDB's own operator, applied to the
    body's arguments (one per input, in order). Inputs and body are semantics; the operator has no decision.
    Nothing moves across it. Lowering puts the body's operator back in the plan.
  }];
  let arguments = (ins Variadic<DBQ_TupleStream>:$inputs);
  let results = (outs DBQ_TupleStream:$result);
  let regions = (region SizedRegion<1>:$body);
  let assemblyFormat = [{ $inputs custom<CustRegion>($body) attr-dict-with-keyword }];
  let hasVerifier = 1;
}

def DBQ_TmpOp : DBQ_Op<"tmp", [Pure]> {
  let summary = "temporary materialization shared by several consumers";
  let arguments = (ins DBQ_TupleStream:$rel, ArrayAttr:$cols);
  let results = (outs Variadic<DBQ_TupleStream>:$resulting);
  let assemblyFormat = [{ $rel custom<CustRefArr>($cols) `->` type($resulting) attr-dict }];
}

def DBQ_ResultOp : DBQ_Op<"result"> {
  let summary = "materialize the query result (replaces relalg.materialize + subop.set_result)";
  let arguments = (ins DBQ_TupleStream:$rel, ArrayAttr:$cols, ArrayAttr:$columns, TypeAttr:$table_type, I32Attr:$result_id);
  let assemblyFormat = [{ $rel custom<CustRefArr>($cols) `=` `>` $columns `:` $table_type attr-dict }];
  let hasVerifier = 1;
}

#endif // DBQ_OPS
