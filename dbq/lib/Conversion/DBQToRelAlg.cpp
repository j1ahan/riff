// dbq -> relalg (with the decision attributes LingoDB's RelAlgToSubOp lowering honors).
// Inverse of RelAlgToDBQ.cpp. Semantics preserving by construction: only operand order and
// attributes change, never predicates, columns or regions.
#include "dbq/Conversion/Passes.h"
#include "dbq/IR/DBQOps.h"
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
// rows_actual: phase-C feedback (true cardinality from a tracked run); read-only for the LLM and
// meaningless to the relalg lowering, so it is dropped here. `track` is copied through (see dbq-run --track).
// `workers` (LingoDB worker threads for this plan) is read by the harness before execution, not by the lowering.
// The device-engine decisions (gpu_exec, agg_strategy, block_threads, sm_blocks, probe_filter, residency) are read by
// dbq-device-cut; on an operator that stays on the CPU they have no meaning and are dropped as well.
const std::set<std::string> dbqOnlyAttrs = {"pushdown", "markattr", "cols", "collAttr", "rows_actual", "workers",
                                            "gpu_exec", "agg_strategy", "block_threads", "sm_blocks", "probe_filter", "residency"};

void copyOtherAttrs(Operation* from, Operation* to) {
   for (auto attr : from->getDiscardableAttrs()) {
      if (dbqOnlyAttrs.contains(attr.getName().str())) continue;
      to->setAttr(attr.getName(), attr.getValue());
   }
}

/// Applies strategy / build decisions of a dbq.join to the freshly created relalg join op.
/// `relalgBuildsLeftByDefault` is true for inner/collection/full joins (relalg builds the left
/// operand) and false for semi/anti/outer/mark/single joins (relalg builds the right operand
/// unless `reverseSides`).
static bool g_lowerFailed = false; // set by applyJoinDecisions when a decision has no LingoDB lowering
void applyJoinDecisions(dbq::JoinOp j, Operation* r, bool relalgBuildsLeftByDefault, bool& swapOperands) {
   auto* ctx = j.getContext();
   ArrayAttr leftKeys = j.getLeftKeysAttr(), rightKeys = j.getRightKeysAttr();
   swapOperands = false;
   if (relalgBuildsLeftByDefault) {
      if (j.getBuild() == dbq::Side::right) {
         swapOperands = true;
         std::swap(leftKeys, rightKeys);
      }
   } else {
      if (j.getBuild() == dbq::Side::left) r->setAttr("reverseSides", UnitAttr::get(ctx));
   }
   if (leftKeys) r->setAttr("leftHash", leftKeys);
   if (rightKeys) r->setAttr("rightHash", rightKeys);
   if (auto ne = j.getNullsEqualAttr()) {
      r->setAttr("nullsEqual", ne);
   } else if (leftKeys) {
      // LingoDB's hash-join and index-nested-loop lowerings dereference nullsEqual; a hand-written module may
      // lack the attribute, so default to "nulls are not equal" for every key (SQL semantics)
      SmallVector<Attribute> zeros(leftKeys.size(), IntegerAttr::get(IntegerType::get(ctx, 8), 0));
      r->setAttr("nullsEqual", ArrayAttr::get(ctx, zeros));
   }
   switch (j.getStrategy()) {
      case dbq::JoinStrategy::hash: {
         r->setAttr("useHashJoin", UnitAttr::get(ctx));
         // LingoDB's optimizer labels reversed semi/anti/mark/outer hash joins "markhash" (informational)
         bool markhash = !relalgBuildsLeftByDefault && j.getBuild() == dbq::Side::left;
         r->setAttr("impl", StringAttr::get(ctx, markhash ? "markhash" : "hash"));
         break;
      }
      case dbq::JoinStrategy::index_nl:
         r->setAttr("useIndexNestedLoop", UnitAttr::get(ctx));
         r->setAttr("impl", StringAttr::get(ctx, "indexNestedLoop"));
         r->setAttr("index", j.getIndexAttr());
         r->setAttr("table", j.getTableAttr());
         break;
      case dbq::JoinStrategy::nested_loop:
         break;
      case dbq::JoinStrategy::domain_position:
      case dbq::JoinStrategy::csr:
         j.emitOpError("strategy = domain_position/csr has no LingoDB implementation; place the join on the device (dbq-device-cut) or use hash");
         g_lowerFailed = true;
         break;
   }
   if (j.getConstant()) {
      r->setAttr("constantJoin", UnitAttr::get(ctx));
      r->setAttr("impl", StringAttr::get(ctx, "constant"));
   }
   copyOtherAttrs(j, r);
}

template <class RelAlgJoin>
Operation* makeRelAlgJoin(OpBuilder& b, dbq::JoinOp j, bool relalgBuildsLeftByDefault, ArrayAttr mapping = {}) {
   bool swap = false;
   Operation* r;
   // create with a dummy then set attributes; operands may be swapped afterwards
   if constexpr (std::is_same_v<RelAlgJoin, relalg::OuterJoinOp> || std::is_same_v<RelAlgJoin, relalg::FullOuterJoinOp> ||
                 std::is_same_v<RelAlgJoin, relalg::SingleJoinOp>) {
      r = b.create<RelAlgJoin>(j.getLoc(), j.getResult().getType(), j.getLeft(), j.getRight(), mapping);
   } else if constexpr (std::is_same_v<RelAlgJoin, relalg::MarkJoinOp>) {
      r = b.create<RelAlgJoin>(j.getLoc(), j.getResult().getType(), j->getAttrOfType<tuples::ColumnDefAttr>("markattr"), j.getLeft(), j.getRight());
   } else if constexpr (std::is_same_v<RelAlgJoin, relalg::CollectionJoinOp>) {
      r = b.create<RelAlgJoin>(j.getLoc(), j.getResult().getType(), j->getAttrOfType<ArrayAttr>("cols"),
                               j->getAttrOfType<tuples::ColumnDefAttr>("collAttr"), j.getLeft(), j.getRight());
   } else {
      r = b.create<RelAlgJoin>(j.getLoc(), j.getResult().getType(), j.getLeft(), j.getRight());
   }
   applyJoinDecisions(j, r, relalgBuildsLeftByDefault, swap);
   if (swap) r->setOperands({j.getRight(), j.getLeft()});
   if (auto track = j->getAttr("track")) r->setAttr("track", track); // dbq-run --track: tuple-count id
   cast<RelAlgJoin>(r).getPredicate().takeBody(j.getPredicate());
   return r;
}

class DBQToRelAlg : public PassWrapper<DBQToRelAlg, OperationPass<ModuleOp>> {
   public:
   MLIR_DEFINE_EXPLICIT_INTERNAL_INLINE_TYPE_ID(DBQToRelAlg)
   StringRef getArgument() const final { return "dbq-to-relalg"; }
   StringRef getDescription() const final { return "lower the dbq decision IR to relalg with decision attributes"; }
   void getDependentDialects(DialectRegistry& registry) const override {
      registry.insert<dbq::DBQDialect, relalg::RelAlgDialect, subop::SubOperatorDialect>();
   }

   void runOnOperation() override {
      ModuleOp module = getOperation();
      auto* ctx = module.getContext();
      std::vector<Operation*> ops;
      module.walk([&](Operation* op) {
         if (isa<dbq::DBQDialect>(op->getDialect())) ops.push_back(op);
      });
      if (!dbq::verifyColumnDefinitions(module)) { // one definition per column, before any decision is applied
         signalPassFailure();
         return;
      }
      std::vector<Operation*> toErase;
      g_lowerFailed = false;
      for (Operation* op : ops) {
         OpBuilder b(op);
         Location loc = op->getLoc();
         Type ts = op->getNumResults() ? op->getResult(0).getType() : Type();
         bool handled =
            llvm::TypeSwitch<Operation*, bool>(op)
               .Case<dbq::TableOp>([&](dbq::TableOp) { return true; }) // storage decisions: not lowered in v0.1
               .Case<dbq::ScanOp>([&](dbq::ScanOp s) {
                  // `pushdown` is the evaluation order of the scan's restrictions: a permutation of the lifted list
                  lingodb::runtime::DatasourceRestrictionProperty restr = s.getRestriction();
                  if (auto pd = s->getAttrOfType<ArrayAttr>("pushdown")) {
                     auto& fs = restr.filterDescription;
                     std::vector<lingodb::runtime::FilterDescription> ordered;
                     std::vector<bool> used(fs.size(), false);
                     bool bad = pd.size() != fs.size();
                     for (auto a : pd) {
                        auto sa = dyn_cast<StringAttr>(a);
                        bool found = false;
                        for (size_t i = 0; sa && i < fs.size() && !found; ++i) {
                           if (!used[i] && (dbq::describeFilter(fs[i]) == sa.getValue() || dbq::describeFilter(fs[i], true) == sa.getValue())) {
                              used[i] = true; ordered.push_back(fs[i]); found = true;
                           }
                        }
                        if (!found) { bad = true; break; }
                     }
                     if (bad) {
                        std::string expected;
                        for (auto& f : fs) expected += (expected.empty() ? "\"" : ", \"") + dbq::describeFilter(f) + "\"";
                        s.emitOpError("pushdown must list exactly this scan's restrictions, only their order may change; expected a permutation of [") << expected << "]";
                        g_lowerFailed = true;
                     } else {
                        fs = ordered;
                     }
                  }
                  auto bt = b.create<relalg::BaseTableOp>(loc, ts, s.getTableIdentifierAttr(), s.getColumnsAttr(), restr);
                  copyOtherAttrs(op, bt);
                  s.replaceAllUsesWith(bt.getResult());
                  return true;
               })
               .Case<dbq::FilterOp>([&](dbq::FilterOp f) {
                  auto sel = b.create<relalg::SelectionOp>(loc, ts, f.getRel());
                  sel.getPredicate().takeBody(f.getPredicate());
                  copyOtherAttrs(op, sel);
                  f.replaceAllUsesWith(sel.getResult());
                  return true;
               })
               .Case<dbq::MapOp>([&](dbq::MapOp m) {
                  auto n = b.create<relalg::MapOp>(loc, ts, m.getRel(), m.getComputedColsAttr());
                  n.getPredicate().takeBody(m.getPredicate());
                  copyOtherAttrs(op, n);
                  m.replaceAllUsesWith(n.getResult());
                  return true;
               })
               .Case<dbq::JoinOp>([&](dbq::JoinOp j) {
                  Operation* r = nullptr;
                  switch (j.getKind()) {
                     case dbq::JoinKind::inner: r = makeRelAlgJoin<relalg::InnerJoinOp>(b, j, true); break;
                     case dbq::JoinKind::collection: r = makeRelAlgJoin<relalg::CollectionJoinOp>(b, j, true); break;
                     case dbq::JoinKind::full: r = makeRelAlgJoin<relalg::FullOuterJoinOp>(b, j, true, j.getMappingAttr()); break;
                     case dbq::JoinKind::semi: r = makeRelAlgJoin<relalg::SemiJoinOp>(b, j, false); break;
                     case dbq::JoinKind::anti: r = makeRelAlgJoin<relalg::AntiSemiJoinOp>(b, j, false); break;
                     case dbq::JoinKind::mark: r = makeRelAlgJoin<relalg::MarkJoinOp>(b, j, false); break;
                     case dbq::JoinKind::outer: r = makeRelAlgJoin<relalg::OuterJoinOp>(b, j, false, j.getMappingAttr()); break;
                     case dbq::JoinKind::single: r = makeRelAlgJoin<relalg::SingleJoinOp>(b, j, false, j.getMappingAttr()); break;
                  }
                  j.replaceAllUsesWith(r->getResult(0));
                  return true;
               })
               .Case<dbq::GroupJoinOp>([&](dbq::GroupJoinOp g) {
                  auto behavior = g.getBehavior() == dbq::GJBehavior::outer ? relalg::GroupJoinBehavior::outer : relalg::GroupJoinBehavior::inner;
                  auto n = b.create<relalg::GroupJoinOp>(loc, g.getLeft(), g.getRight(), behavior, g.getLeftColsAttr(), g.getRightColsAttr(),
                                                         g.getMappedColsAttr(), g.getComputedColsAttr());
                  n.getPredicate().takeBody(g.getPredicate());
                  n.getMapFunc().takeBody(g.getMapFunc());
                  n.getAggrFunc().takeBody(g.getAggrFunc());
                  copyOtherAttrs(op, n);
                  g.replaceAllUsesWith(n.getResult());
                  return true;
               })
               .Case<dbq::AggregateOp>([&](dbq::AggregateOp a) {
                  auto n = b.create<relalg::AggregationOp>(loc, ts, a.getRel(), a.getGroupByColsAttr(), a.getComputedColsAttr());
                  n.getAggrFunc().takeBody(a.getAggrFunc());
                  copyOtherAttrs(op, n);
                  a.replaceAllUsesWith(n.getResult());
                  return true;
               })
               .Case<dbq::SortOp>([&](dbq::SortOp s) {
                  auto n = b.create<relalg::SortOp>(loc, ts, s.getRel(), s.getSortspecsAttr());
                  copyOtherAttrs(op, n);
                  s.replaceAllUsesWith(n.getResult());
                  return true;
               })
               .Case<dbq::TopKOp>([&](dbq::TopKOp t) {
                  Value res;
                  if (t.getStrategy() == dbq::TopKStrategy::heap) {
                     auto n = b.create<relalg::TopKOp>(loc, ts, t.getMaxRowsAttr(), t.getRel(), t.getSortspecsAttr());
                     copyOtherAttrs(op, n);
                     res = n.getResult();
                  } else {
                     auto s = b.create<relalg::SortOp>(loc, ts, t.getRel(), t.getSortspecsAttr());
                     auto l = b.create<relalg::LimitOp>(loc, ts, t.getMaxRowsAttr(), s.getResult());
                     copyOtherAttrs(op, l);
                     res = l.getResult();
                  }
                  t.replaceAllUsesWith(res);
                  return true;
               })
               .Case<dbq::LimitOp>([&](dbq::LimitOp l) {
                  auto n = b.create<relalg::LimitOp>(loc, ts, l.getMaxRowsAttr(), l.getRel());
                  copyOtherAttrs(op, n);
                  l.replaceAllUsesWith(n.getResult());
                  return true;
               })
               .Case<dbq::RenameOp>([&](dbq::RenameOp r) {
                  auto n = b.create<relalg::RenamingOp>(loc, ts, r.getRel(), r.getColumnsAttr());
                  copyOtherAttrs(op, n);
                  r.replaceAllUsesWith(n.getResult());
                  return true;
               })
               .Case<dbq::ProjectOp>([&](dbq::ProjectOp p) {
                  auto sem = p.getSetSemantic() == dbq::SetSemantic::distinct ? relalg::SetSemantic::distinct : relalg::SetSemantic::all;
                  auto n = b.create<relalg::ProjectionOp>(loc, ts, sem, p.getRel(), p.getColsAttr());
                  copyOtherAttrs(op, n);
                  p.replaceAllUsesWith(n.getResult());
                  return true;
               })
               .Case<dbq::CrossProductOp>([&](dbq::CrossProductOp c) {
                  auto n = b.create<relalg::CrossProductOp>(loc, ts, c.getLeft(), c.getRight());
                  copyOtherAttrs(op, n);
                  c.replaceAllUsesWith(n.getResult());
                  return true;
               })
               .Case<dbq::FenceOp>([&](dbq::FenceOp f) {
                  // the operators of the body, back in the plan over the inputs; the fence's estimate and
                  // `track` go to the one whose stream the body returns
                  Block& block = f.getBody().front();
                  auto ret = cast<tuples::ReturnOp>(block.getTerminator());
                  Value out = ret.getResults()[0];
                  Operation* top = out.getDefiningOp();
                  for (size_t i = 0; i < block.getNumArguments(); ++i) block.getArgument(i).replaceAllUsesWith(f.getInputs()[i]);
                  for (Operation& inner : llvm::make_early_inc_range(block)) {
                     if (&inner != ret.getOperation()) inner.moveBefore(op);
                  }
                  copyOtherAttrs(op, top);
                  f.replaceAllUsesWith(out);
                  return true;
               })
               .Case<dbq::TmpOp>([&](dbq::TmpOp t) {
                  auto n = b.create<relalg::TmpOp>(loc, t.getResultTypes(), t.getRel(), t.getColsAttr());
                  copyOtherAttrs(op, n);
                  t->replaceAllUsesWith(n->getResults());
                  return true;
               })
               .Case<dbq::ResultOp>([&](dbq::ResultOp r) {
                  auto mat = b.create<relalg::MaterializeOp>(loc, r.getTableType(), r.getRel(), r.getColsAttr(), r.getColumnsAttr());
                  copyOtherAttrs(op, mat);
                  b.create<subop::SetResultOp>(loc, r.getResultId(), mat.getResult());
                  return true;
               })
               .Default([](Operation*) { return false; });
         if (handled) toErase.push_back(op);
         else op->emitError("dbq-to-relalg: unsupported operation");
      }
      for (Operation* op : toErase) op->erase();
      (void) ctx;
      if (g_lowerFailed) {
         g_lowerFailed = false;
         signalPassFailure();
      }
   }
};
} // namespace

std::unique_ptr<mlir::Pass> dbq::createDBQToRelAlgPass() { return std::make_unique<DBQToRelAlg>(); }

void dbq::registerDBQConversionPasses() {
   ::mlir::registerPass([]() -> std::unique_ptr<::mlir::Pass> { return dbq::createRelAlgToDBQPass(); });
   ::mlir::registerPass([]() -> std::unique_ptr<::mlir::Pass> { return dbq::createDBQToRelAlgPass(); });
}

bool dbq::containsDBQ(mlir::ModuleOp module) {
   bool found = false;
   module.walk([&](Operation* op) {
      if (isa<dbq::DBQDialect>(op->getDialect())) found = true;
   });
   return found;
}
