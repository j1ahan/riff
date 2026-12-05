// relalg (post query-optimization) -> dbq ("lift").
//
// Makes LingoDB's implicit physical decisions explicit:
//   * inner join: relalg builds the LEFT operand           -> build = left
//   * semi/anti/outer/mark/single/collection joins: relalg builds the RIGHT operand unless
//     `reverseSides` is set                                   -> build = right / left
//   * useHashJoin / useIndexNestedLoop / none                 -> strategy = hash / index_nl / nested_loop
//   * relalg.topk                                             -> topk strategy = heap
//   * relalg.sort + relalg.limit                              -> kept as sort/limit (strategy sort_limit is
//                                                               only materialised on the way back)
// A relational operator with no dbq counterpart (a set operation, a window function) and a mark join become a
// dbq.fence: the operator itself, unchanged, in the body of the fence, over the body's arguments. dbq-to-relalg puts
// it back, so its lowering is LingoDB's. Its estimate moves to the fence, where every other operator carries it.
#include "dbq/Conversion/Passes.h"
#include "dbq/IR/DBQOps.h"
#include "lingodb/catalog/Catalog.h"
#include "lingodb/catalog/MetaData.h"
#include "lingodb/catalog/TableCatalogEntry.h"
#include "lingodb/compiler/Dialect/RelAlg/IR/RelAlgDialect.h"
#include "lingodb/compiler/Dialect/RelAlg/IR/RelAlgOps.h"
#include "lingodb/compiler/Dialect/SubOperator/SubOperatorDialect.h"
#include "lingodb/compiler/Dialect/SubOperator/SubOperatorOps.h"
#include "lingodb/compiler/Dialect/TupleStream/TupleStreamOps.h"

#include "mlir/Dialect/Func/IR/FuncOps.h"
#include "mlir/IR/Builders.h"
#include "mlir/IR/BuiltinOps.h"
#include "mlir/Pass/Pass.h"
#include "llvm/ADT/TypeSwitch.h"

#include <set>

using namespace mlir;
using namespace lingodb::compiler::dialect;

namespace {

// relalg attributes that are translated into dbq decision attributes and must not be copied verbatim
const std::set<std::string> translatedAttrs = {"useHashJoin", "useIndexNestedLoop", "reverseSides", "leftHash",
                                               "rightHash", "nullsEqual", "impl", "index", "table", "constantJoin"};

void copyOtherAttrs(Operation* from, Operation* to, const std::set<std::string>& skip = translatedAttrs) {
   for (auto attr : from->getDiscardableAttrs()) {
      if (skip.contains(attr.getName().str())) continue;
      to->setAttr(attr.getName(), attr.getValue());
   }
}

dbq::JoinStrategy strategyOf(Operation* op) {
   if (op->hasAttr("useIndexNestedLoop")) return dbq::JoinStrategy::index_nl;
   if (op->hasAttr("useHashJoin")) return dbq::JoinStrategy::hash;
   return dbq::JoinStrategy::nested_loop;
}

class RelAlgToDBQ : public PassWrapper<RelAlgToDBQ, OperationPass<ModuleOp>> {
   lingodb::catalog::Catalog* catalog = nullptr;

   public:
   MLIR_DEFINE_EXPLICIT_INTERNAL_INLINE_TYPE_ID(RelAlgToDBQ)
   RelAlgToDBQ() = default;
   explicit RelAlgToDBQ(lingodb::catalog::Catalog* catalog) : catalog(catalog) {}
   RelAlgToDBQ(const RelAlgToDBQ& o) : PassWrapper(o), catalog(o.catalog) {}
   StringRef getArgument() const final { return "relalg-to-dbq"; }
   StringRef getDescription() const final { return "lift optimized relalg into the dbq decision IR"; }
   void getDependentDialects(DialectRegistry& registry) const override {
      registry.insert<dbq::DBQDialect, relalg::RelAlgDialect, subop::SubOperatorDialect>();
   }

   dbq::JoinOp makeJoin(OpBuilder& b, Operation* op, dbq::JoinKind kind, Value left, Value right, Region& predicate,
                        dbq::Side build, ArrayAttr mapping = {}) {
      auto* ctx = b.getContext();
      auto leftHash = op->getAttrOfType<ArrayAttr>("leftHash");
      auto rightHash = op->getAttrOfType<ArrayAttr>("rightHash");
      auto nullsEqual = op->getAttrOfType<ArrayAttr>("nullsEqual");
      auto index = op->getAttrOfType<StringAttr>("index");
      auto table = op->getAttrOfType<StringAttr>("table");
      UnitAttr constant = op->hasAttr("constantJoin") ? UnitAttr::get(ctx) : UnitAttr();
      auto strategy = strategyOf(op);
      auto j = b.create<dbq::JoinOp>(op->getLoc(), op->getResult(0).getType(), dbq::JoinKindAttr::get(ctx, kind), left, right,
                                     leftHash, rightHash, nullsEqual, mapping, dbq::JoinStrategyAttr::get(ctx, strategy),
                                     dbq::SideAttr::get(ctx, build), index, table, constant);
      j.getPredicate().takeBody(predicate);
      copyOtherAttrs(op, j);
      return j;
   }

   /// A top-level relational operator of relalg (tuple streams in, one tuple stream out) wrapped in a dbq.fence.
   void fence(Operation* op) {
      if (!isa<relalg::RelAlgDialect>(op->getDialect()) || !op->getParentOp() || !isa<func::FuncOp>(op->getParentOp())) return;
      if (op->getNumResults() != 1 || !isa<tuples::TupleStreamType>(op->getResult(0).getType())) return;
      for (Value v : op->getOperands()) {
         if (!isa<tuples::TupleStreamType>(v.getType())) return;
      }
      OpBuilder b(op);
      Location loc = op->getLoc();
      SmallVector<Value, 2> inputs(op->getOperands());
      auto f = b.create<dbq::FenceOp>(loc, op->getResult(0).getType(), inputs);
      auto* block = new Block;
      f.getBody().push_back(block);
      op->getResult(0).replaceAllUsesWith(f.getResult());
      op->moveBefore(block, block->end());
      for (size_t i = 0; i < inputs.size(); ++i) op->setOperand(i, block->addArgument(inputs[i].getType(), loc));
      OpBuilder::atBlockEnd(block).create<tuples::ReturnOp>(loc, op->getResult(0));
      for (const char* estimate : {"rows"}) {
         if (auto a = op->getAttr(estimate)) {
            f->setAttr(estimate, a);
            op->removeAttr(estimate);
         }
      }
   }

   void runOnOperation() override {
      ModuleOp module = getOperation();
      auto* ctx = module.getContext();
      std::vector<Operation*> ops;
      module.walk([&](Operation* op) {
         if (isa<relalg::RelAlgDialect>(op->getDialect()) || isa<subop::SetResultOp>(op)) ops.push_back(op);
      });
      // the indexes the catalog has on every scanned table (name -> key columns), declared on its dbq.table below
      std::map<std::string, DictionaryAttr> tableIndexes;
      // Remember the materialize ops consumed by set_result so we fold both into dbq.result.
      std::vector<Operation*> toErase;
      for (Operation* op : ops) {
         if (!op->getBlock()) continue; // already erased
         OpBuilder b(op);
         Location loc = op->getLoc();
         Type ts = op->getNumResults() ? op->getResult(0).getType() : Type();
         bool handled =
            llvm::TypeSwitch<Operation*, bool>(op)
               .Case<relalg::BaseTableOp>([&](relalg::BaseTableOp bt) {
                  // the table's indexes: from the metadata if the plan still has it, else from the catalog
                  std::vector<std::pair<std::string, std::vector<std::string>>> indices;
                  if (auto meta = dyn_cast_or_null<relalg::TableMetaDataAttr>(op->getAttr("meta")); meta && meta.getMeta()) {
                     indices = meta.getMeta()->getIndices();
                  } else if (catalog) {
                     if (auto relation = catalog->getTypedEntry<lingodb::catalog::TableCatalogEntry>(bt.getTableIdentifier().str())) indices = relation.value()->getIndices();
                  }
                  std::vector<NamedAttribute> idx;
                  for (auto& [name, columns] : indices) {
                     std::vector<Attribute> cols;
                     for (auto& c : columns) cols.push_back(StringAttr::get(ctx, c));
                     if (!cols.empty()) idx.push_back({StringAttr::get(ctx, name), ArrayAttr::get(ctx, cols)});
                  }
                  if (!idx.empty()) tableIndexes[bt.getTableIdentifier().str()] = DictionaryAttr::get(ctx, idx);
                  auto scan = b.create<dbq::ScanOp>(loc, ts, bt.getTableIdentifierAttr(), bt.getColumnsAttr(), bt.getRestriction(),
                                                    dbq::ScanStrategyAttr::get(ctx, dbq::ScanStrategy::full));
                  copyOtherAttrs(op, scan);
                  // the pushed-down scan restrictions in LingoDB's evaluation order (successive selection-vector
                  // filters on every batch); the list is readable and its order is a decision (dbq-to-relalg
                  // reorders the restriction property to match it)
                  std::vector<Attribute> pushdown;
                  for (auto& f : bt.getRestriction().filterDescription) pushdown.push_back(StringAttr::get(ctx, dbq::describeFilter(f)));
                  if (!pushdown.empty()) scan->setAttr("pushdown", ArrayAttr::get(ctx, pushdown));
                  bt.replaceAllUsesWith(scan.getResult());
                  return true;
               })
               .Case<relalg::SelectionOp>([&](relalg::SelectionOp sel) {
                  auto f = b.create<dbq::FilterOp>(loc, ts, sel.getRel());
                  f.getPredicate().takeBody(sel.getPredicate());
                  copyOtherAttrs(op, f);
                  sel.replaceAllUsesWith(f.getResult());
                  return true;
               })
               .Case<relalg::MapOp>([&](relalg::MapOp m) {
                  auto n = b.create<dbq::MapOp>(loc, ts, m.getRel(), m.getComputedColsAttr());
                  n.getPredicate().takeBody(m.getPredicate());
                  copyOtherAttrs(op, n);
                  m.replaceAllUsesWith(n.getResult());
                  return true;
               })
               .Case<relalg::InnerJoinOp>([&](relalg::InnerJoinOp j) {
                  auto n = makeJoin(b, op, dbq::JoinKind::inner, j.getLeft(), j.getRight(), j.getPredicate(), dbq::Side::left);
                  j.replaceAllUsesWith(n.getResult());
                  return true;
               })
               .Case<relalg::SemiJoinOp>([&](relalg::SemiJoinOp j) {
                  auto n = makeJoin(b, op, dbq::JoinKind::semi, j.getLeft(), j.getRight(), j.getPredicate(),
                                    op->hasAttr("reverseSides") ? dbq::Side::left : dbq::Side::right);
                  j.replaceAllUsesWith(n.getResult());
                  return true;
               })
               .Case<relalg::AntiSemiJoinOp>([&](relalg::AntiSemiJoinOp j) {
                  auto n = makeJoin(b, op, dbq::JoinKind::anti, j.getLeft(), j.getRight(), j.getPredicate(),
                                    op->hasAttr("reverseSides") ? dbq::Side::left : dbq::Side::right);
                  j.replaceAllUsesWith(n.getResult());
                  return true;
               })
               .Case<relalg::SingleJoinOp>([&](relalg::SingleJoinOp j) {
                  auto n = makeJoin(b, op, dbq::JoinKind::single, j.getLeft(), j.getRight(), j.getPredicate(),
                                    op->hasAttr("reverseSides") ? dbq::Side::left : dbq::Side::right, j.getMapping());
                  j.replaceAllUsesWith(n.getResult());
                  return true;
               })
               .Case<relalg::CollectionJoinOp>([&](relalg::CollectionJoinOp j) {
                  auto n = makeJoin(b, op, dbq::JoinKind::collection, j.getLeft(), j.getRight(), j.getPredicate(), dbq::Side::left);
                  n->setAttr("cols", j.getColsAttr());
                  n->setAttr("collAttr", j.getCollAttrAttr());
                  j.replaceAllUsesWith(n.getResult());
                  return true;
               })
               .Case<relalg::OuterJoinOp>([&](relalg::OuterJoinOp j) {
                  auto n = makeJoin(b, op, dbq::JoinKind::outer, j.getLeft(), j.getRight(), j.getPredicate(),
                                    op->hasAttr("reverseSides") ? dbq::Side::left : dbq::Side::right, j.getMapping());
                  j.replaceAllUsesWith(n.getResult());
                  return true;
               })
               .Case<relalg::FullOuterJoinOp>([&](relalg::FullOuterJoinOp j) {
                  auto n = makeJoin(b, op, dbq::JoinKind::full, j.getLeft(), j.getRight(), j.getPredicate(), dbq::Side::left, j.getMapping());
                  j.replaceAllUsesWith(n.getResult());
                  return true;
               })
               .Case<relalg::GroupJoinOp>([&](relalg::GroupJoinOp g) {
                  auto behavior = g.getBehavior() == relalg::GroupJoinBehavior::outer ? dbq::GJBehavior::outer : dbq::GJBehavior::inner;
                  auto n = b.create<dbq::GroupJoinOp>(loc, ts, g.getLeft(), g.getRight(), dbq::GJBehaviorAttr::get(ctx, behavior),
                                                      g.getLeftColsAttr(), g.getRightColsAttr(), g.getMappedColsAttr(), g.getComputedColsAttr());
                  n.getPredicate().takeBody(g.getPredicate());
                  n.getMapFunc().takeBody(g.getMapFunc());
                  n.getAggrFunc().takeBody(g.getAggrFunc());
                  copyOtherAttrs(op, n);
                  g.replaceAllUsesWith(n.getResult());
                  return true;
               })
               .Case<relalg::AggregationOp>([&](relalg::AggregationOp a) {
                  auto n = b.create<dbq::AggregateOp>(loc, ts, a.getRel(), a.getGroupByColsAttr(), a.getComputedColsAttr(),
                                                      dbq::AggStrategyAttr::get(ctx, dbq::AggStrategy::hash));
                  n.getAggrFunc().takeBody(a.getAggrFunc());
                  copyOtherAttrs(op, n);
                  a.replaceAllUsesWith(n.getResult());
                  return true;
               })
               .Case<relalg::SortOp>([&](relalg::SortOp s) {
                  auto n = b.create<dbq::SortOp>(loc, ts, s.getRel(), s.getSortspecsAttr());
                  copyOtherAttrs(op, n);
                  s.replaceAllUsesWith(n.getResult());
                  return true;
               })
               .Case<relalg::TopKOp>([&](relalg::TopKOp t) {
                  auto n = b.create<dbq::TopKOp>(loc, ts, t.getMaxRowsAttr(), t.getRel(), t.getSortspecsAttr(),
                                                 dbq::TopKStrategyAttr::get(ctx, dbq::TopKStrategy::heap));
                  copyOtherAttrs(op, n);
                  t.replaceAllUsesWith(n.getResult());
                  return true;
               })
               .Case<relalg::LimitOp>([&](relalg::LimitOp l) {
                  auto n = b.create<dbq::LimitOp>(loc, ts, l.getMaxRowsAttr(), l.getRel());
                  copyOtherAttrs(op, n);
                  l.replaceAllUsesWith(n.getResult());
                  return true;
               })
               .Case<relalg::RenamingOp>([&](relalg::RenamingOp r) {
                  auto n = b.create<dbq::RenameOp>(loc, ts, r.getRel(), r.getColumnsAttr());
                  copyOtherAttrs(op, n);
                  r.replaceAllUsesWith(n.getResult());
                  return true;
               })
               .Case<relalg::ProjectionOp>([&](relalg::ProjectionOp p) {
                  auto sem = p.getSetSemantic() == relalg::SetSemantic::distinct ? dbq::SetSemantic::distinct : dbq::SetSemantic::all;
                  auto n = b.create<dbq::ProjectOp>(loc, ts, dbq::SetSemanticAttr::get(ctx, sem), p.getRel(), p.getColsAttr());
                  copyOtherAttrs(op, n);
                  p.replaceAllUsesWith(n.getResult());
                  return true;
               })
               .Case<relalg::CrossProductOp>([&](relalg::CrossProductOp c) {
                  auto n = b.create<dbq::CrossProductOp>(loc, ts, c.getLeft(), c.getRight());
                  copyOtherAttrs(op, n);
                  c.replaceAllUsesWith(n.getResult());
                  return true;
               })
               .Case<relalg::TmpOp>([&](relalg::TmpOp t) {
                  auto n = b.create<dbq::TmpOp>(loc, t.getResultTypes(), t.getRel(), t.getColsAttr());
                  copyOtherAttrs(op, n);
                  t->replaceAllUsesWith(n->getResults());
                  return true;
               })
               .Case<subop::SetResultOp>([&](subop::SetResultOp sr) {
                  auto mat = sr.getState().getDefiningOp<relalg::MaterializeOp>();
                  if (!mat) return false;
                  b.setInsertionPoint(sr);
                  auto n = b.create<dbq::ResultOp>(loc, mat.getRel(), mat.getColsAttr(), mat.getColumnsAttr(),
                                                   TypeAttr::get(mat.getResult().getType()), b.getI32IntegerAttr(sr.getResultId()));
                  copyOtherAttrs(mat, n);
                  toErase.push_back(sr);
                  toErase.push_back(mat);
                  return false; // erased explicitly below
               })
               .Default([&](Operation* o) {
                  fence(o);
                  return false; // the operator stays, inside the fence
               });
         if (handled) toErase.push_back(op);
      }
      for (Operation* op : toErase) {
         if (op->getBlock()) op->erase();
      }
      // Workload-level table descriptions, derived from the scans (catalog-free v0.1).
      std::map<std::string, DictionaryAttr> tables;
      module.walk([&](dbq::ScanOp scan) {
         std::string name = scan.getTableIdentifier().str();
         std::vector<NamedAttribute> cols;
         for (auto c : scan.getColumns()) {
            auto def = dyn_cast<tuples::ColumnDefAttr>(c.getValue());
            cols.push_back({c.getName(), TypeAttr::get(def.getColumn().type)});
         }
         auto dict = DictionaryAttr::get(ctx, cols);
         if (auto it = tables.find(name); it != tables.end()) {
            // merge columns
            std::vector<NamedAttribute> merged(it->second.begin(), it->second.end());
            for (auto c : dict) {
               if (!it->second.get(c.getName())) merged.push_back(c);
            }
            tables[name] = DictionaryAttr::get(ctx, merged);
         } else {
            tables[name] = dict;
         }
      });
      OpBuilder mb(module.getBodyRegion());
      for (auto& [name, cols] : tables) {
         auto ix = tableIndexes.find(name);
         mb.create<dbq::TableOp>(module.getLoc(), StringAttr::get(ctx, name), cols, ArrayAttr(), ix == tableIndexes.end() ? DictionaryAttr() : ix->second, ArrayAttr(), StringAttr());
      }
   }
};
} // namespace

std::unique_ptr<mlir::Pass> dbq::createRelAlgToDBQPass(lingodb::catalog::Catalog* catalog) { return std::make_unique<RelAlgToDBQ>(catalog); }
