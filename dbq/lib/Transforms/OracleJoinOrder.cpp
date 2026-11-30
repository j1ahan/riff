// See include/dbq/Transforms/Passes.h. The pass body (isUnsupportedOp, isOptimizationRoot,
// estimateUnsupported, optimize) and OracleDP (DPhyp + Plan::joinPlans) are copies of LingoDB fab813e's
// OptimizeJoinOrder.cpp, queryopt/DPhyp.cpp and queryopt/utils.cpp; the only changes are marked ORACLE.
#include "dbq/Transforms/Passes.h"

#include "lingodb/compiler/Dialect/RelAlg/IR/RelAlgOps.h"
#include "lingodb/compiler/Dialect/RelAlg/Passes.h"
#include "lingodb/compiler/Dialect/RelAlg/Transforms/queryopt/GOO.h"
#include "lingodb/compiler/Dialect/RelAlg/Transforms/queryopt/QueryGraphBuilder.h"
#include "lingodb/compiler/Dialect/TupleStream/TupleStreamOps.h"
#include "lingodb/compiler/helper.h"

#include "mlir/Dialect/Func/IR/FuncOps.h"
#include "mlir/Transforms/Passes.h"
#include "llvm/ADT/EquivalenceClasses.h"
#include "llvm/ADT/SmallPtrSet.h"
#include "llvm/ADT/TypeSwitch.h"
#include "llvm/Support/JSON.h"
#include "llvm/Support/MemoryBuffer.h"
#include "llvm/Support/raw_ostream.h"

#include <algorithm>
#include <optional>
#include <unordered_map>
#include <unordered_set>

namespace {
using namespace lingodb::compiler::dialect;
using relalg::NodeSet;
using relalg::Plan;
using relalg::QueryGraph;

/// True cardinalities keyed by the sorted, comma-joined SQL aliases of a relation set.
struct Truth {
   std::unordered_map<std::string, double> card;
   bool loaded = false;
   bool load(const std::string& path, std::string& err) {
      auto buf = llvm::MemoryBuffer::getFile(path);
      if (!buf) {
         err = "cannot read " + path;
         return false;
      }
      auto parsed = llvm::json::parse((*buf)->getBuffer());
      if (!parsed) {
         err = llvm::toString(parsed.takeError());
         return false;
      }
      auto* obj = parsed->getAsObject();
      auto* c = obj ? obj->getObject("card") : nullptr;
      if (!c) {
         err = "no \"card\" object in " + path;
         return false;
      }
      for (auto& kv : *c) {
         if (auto v = kv.second.getAsNumber()) card[kv.first.str()] = *v;
      }
      loaded = true;
      return true;
   }
   std::optional<double> get(std::vector<std::string> aliases) const {
      std::sort(aliases.begin(), aliases.end());
      std::string key;
      for (size_t i = 0; i < aliases.size(); i++) key += (i ? "," : "") + aliases[i];
      auto it = card.find(key);
      if (it == card.end()) return {};
      return it->second;
   }
};

/// DPhyp over LingoDB's QueryGraph; identical to relalg::DPHyp except that joinPlans can take the
/// cardinality of a subset from the truth table (level 3).
class OracleDP {
   llvm::DenseMap<NodeSet, std::shared_ptr<Plan>, relalg::HashNodeSet> dpTable;
   QueryGraph& queryGraph;
   const std::vector<std::optional<std::string>>& alias;
   const Truth& truth;
   bool subsetTruth;

   public:
   OracleDP(QueryGraph& qg, const std::vector<std::optional<std::string>>& alias, const Truth& truth, bool subsetTruth)
      : queryGraph(qg), alias(alias), truth(truth), subsetTruth(subsetTruth) {}

   std::optional<double> truthFor(const NodeSet& s) const {
      std::vector<std::string> names;
      for (auto v : s) {
         if (v >= alias.size() || !alias[v]) return {};
         names.push_back(*alias[v]);
      }
      if (names.empty()) return {};
      return truth.get(names);
   }

   // ORACLE: copy of Plan::joinPlans with a truth lookup for the result size of inner joins
   std::shared_ptr<Plan> joinPlans(NodeSet s1, NodeSet s2, std::shared_ptr<Plan> p1, std::shared_ptr<Plan> p2, NodeSet& s) {
      s = s1 | s2;
      struct HashOp {
         size_t operator()(const Operator& op) const { return (size_t) op.operator mlir::Operation*(); }
      };
      std::unordered_set<Operator, HashOp> predicates;
      Operator specialJoin{};
      double totalSelectivity = 1;
      llvm::EquivalenceClasses<const tuples::Column*> equivalentColumns;
      for (auto& edge : queryGraph.joins) {
         if (!edge.connects(s1, s2) && edge.left.isSubsetOf(s) && edge.right.isSubsetOf(s) && edge.equality) {
            equivalentColumns.unionSets(edge.equality->first, edge.equality->second);
         }
      }
      for (auto& edge : queryGraph.joins) {
         if (edge.connects(s1, s2)) {
            if (!edge.op) {
               // forced cross product
            } else if (!mlir::isa<relalg::SelectionOp>(edge.op.getOperation()) && !mlir::isa<relalg::InnerJoinOp>(edge.op.getOperation())) {
               specialJoin = edge.op;
               if (!edge.left.isSubsetOf(s1)) {
                  std::swap(s1, s2);
                  std::swap(p1, p2);
               }
               totalSelectivity *= edge.selectivity;
            } else {
               bool useSelection = true;
               if (edge.equality && equivalentColumns.isEquivalent(edge.equality->first, edge.equality->second)) {
                  useSelection = false;
               }
               if (useSelection) {
                  totalSelectivity *= edge.selectivity;
                  predicates.insert(edge.op);
               }
            }
            if (edge.equality) {
               equivalentColumns.unionSets(edge.equality->first, edge.equality->second);
            }
            if (edge.createdNode) {
               s |= NodeSet::single(queryGraph.numNodes, edge.createdNode.value());
            }
         }
      }
      for (auto& edge : queryGraph.selections) {
         if (edge.connects2(s, s1, s2)) {
            totalSelectivity *= queryGraph.calculateSelectivity(edge, s1, s2);
            predicates.insert(edge.op);
         }
      }
      std::shared_ptr<Plan> currPlan;
      if (specialJoin) {
         double estimatedResultSize;
         switch (relalg::detail::getBinaryOperatorType(specialJoin)) {
            case relalg::detail::BinaryOperatorType::AntiSemiJoin: estimatedResultSize = p1->getRows() - std::min(p1->getRows(), p1->getRows() * p2->getRows() * totalSelectivity); break;
            case relalg::detail::BinaryOperatorType::SemiJoin: estimatedResultSize = std::min(p1->getRows(), p1->getRows() * p2->getRows() * totalSelectivity); break;
            case relalg::detail::BinaryOperatorType::CollectionJoin:
            case relalg::detail::BinaryOperatorType::OuterJoin:
            case relalg::detail::BinaryOperatorType::MarkJoin: estimatedResultSize = p1->getRows(); break;
            default: estimatedResultSize = p1->getRows() * p2->getRows() * totalSelectivity;
         }
         currPlan = std::make_shared<Plan>(specialJoin, std::vector<std::shared_ptr<Plan>>({p1, p2}), std::vector<Operator>(predicates.begin(), predicates.end()), estimatedResultSize);
      } else {
         double estimatedResultSize = p1->getRows() * p2->getRows() * totalSelectivity;
         if (subsetTruth) { // ORACLE
            if (auto t = truthFor(s)) estimatedResultSize = *t;
         }
         if (!predicates.empty()) {
            if (p1->getRows() > p2->getRows()) {
               std::swap(p1, p2);
            }
            currPlan = std::make_shared<Plan>(*predicates.begin(), std::vector<std::shared_ptr<Plan>>({p1, p2}), std::vector<Operator>(++predicates.begin(), predicates.end()), estimatedResultSize);
         } else {
            currPlan = std::make_shared<Plan>(Operator(), std::vector<std::shared_ptr<Plan>>({p1, p2}), std::vector<Operator>({}), estimatedResultSize);
         }
      }
      currPlan->setDescription("(" + p1->getDescription() + ") join (" + p2->getDescription() + ")");
      return currPlan;
   }

   void emitCsgCmp(const NodeSet& s1, const NodeSet& s2) {
      auto p1 = dpTable[s1];
      auto p2 = dpTable[s2];
      NodeSet s;
      auto currPlan = joinPlans(s1, s2, p1, p2, s);
      if (!dpTable.count(s) || currPlan->getCost() < dpTable[s]->getCost()) {
         dpTable[s] = currPlan;
      }
   }
   void enumerateCsgRec(NodeSet s1, NodeSet x) {
      auto neighbors = queryGraph.getNeighbors(s1, x);
      neighbors.iterateSubsets([&](const NodeSet& n) {
         auto s1N = s1 | n;
         if (dpTable.count(s1N)) {
            emitCsg(s1N);
         }
      });
      neighbors.iterateSubsets([&](const NodeSet& n) {
         enumerateCsgRec(s1 | n, x | neighbors);
      });
   }
   void enumerateCmpRec(NodeSet s1, NodeSet s2, NodeSet x) {
      auto neighbors = queryGraph.getNeighbors(s2, x);
      neighbors.iterateSubsets([&](const NodeSet& n) {
         auto s2N = s2 | n;
         if (dpTable.count(s2N) && queryGraph.isConnected(s1, s2N)) {
            emitCsgCmp(s1, s2N);
         }
      });
      x = x | neighbors;
      neighbors.iterateSubsets([&](const NodeSet& n) {
         enumerateCmpRec(s1, s2 | n, x);
      });
   }
   void emitCsg(NodeSet s1) {
      NodeSet x = s1 | NodeSet::fillUntil(queryGraph.numNodes, s1.findFirst());
      auto neighbors = queryGraph.getNeighbors(s1, x);
      QueryGraph::iterateSetDec(neighbors, [&](size_t pos) {
         auto s2 = NodeSet::single(queryGraph.numNodes, pos);
         if (queryGraph.isConnected(s1, s2)) {
            emitCsgCmp(s1, s2);
         }
         enumerateCmpRec(s1, s2, x);
      });
   }
   std::shared_ptr<Plan> createInitialPlan(QueryGraph::Node& n) {
      std::string description = std::to_string(n.id);
      if (auto baseTableOp = mlir::dyn_cast_or_null<relalg::BaseTableOp>(n.op.getOperation())) {
         description = baseTableOp.getTableIdentifier().str();
      }
      auto currPlan = std::make_shared<Plan>(n.op, std::vector<std::shared_ptr<Plan>>({}), std::vector<Operator>({n.additionalPredicates}), n.rows * n.selectivity);
      currPlan->setDescription(description);
      return currPlan;
   }
   std::shared_ptr<Plan> solve() {
      for (auto v : queryGraph.getNodes()) {
         dpTable.insert({NodeSet::single(queryGraph.numNodes, v.id), createInitialPlan(v)});
      }
      queryGraph.iterateNodesDesc([&](QueryGraph::Node& v) {
         auto onlyV = NodeSet::single(queryGraph.numNodes, v.id);
         emitCsg(onlyV);
         auto bv = NodeSet::fillUntil(queryGraph.numNodes, v.id);
         enumerateCsgRec(onlyV, bv);
      });
      return dpTable[NodeSet::ones(queryGraph.numNodes)];
   }
   void countSubGraphsRec(NodeSet s1, NodeSet x, size_t& count, size_t maxCount) {
      auto neighbors = queryGraph.getNeighbors(s1, x);
      neighbors.iterateSubsets([&](const NodeSet& n) {
         if ((++count) >= maxCount) return;
         countSubGraphsRec(s1 | n, x | neighbors, count, maxCount);
      });
   }
   size_t countSubGraphs(size_t maxCount) {
      size_t count = 0;
      queryGraph.iterateNodesDesc([&](QueryGraph::Node& v) {
         auto onlyV = NodeSet::single(queryGraph.numNodes, v.id);
         if ((++count) >= maxCount) return;
         auto bv = NodeSet::fillUntil(queryGraph.numNodes, v.id);
         countSubGraphsRec(onlyV, bv, count, maxCount);
      });
      return count;
   }
};

class OracleJoinOrder : public mlir::PassWrapper<OracleJoinOrder, mlir::OperationPass<mlir::func::FuncOp>> {
   virtual llvm::StringRef getArgument() const override { return "dbq-oracle-join-order"; }

   public:
   MLIR_DEFINE_EXPLICIT_INTERNAL_INLINE_TYPE_ID(OracleJoinOrder)
   OracleJoinOrder(const dbq::OracleOptions& opts) : opts(opts) {}
   OracleJoinOrder(const OracleJoinOrder& other) : mlir::PassWrapper<OracleJoinOrder, mlir::OperationPass<mlir::func::FuncOp>>(other), opts(other.opts) {}

   private:
   dbq::OracleOptions opts;
   Truth truth;
   llvm::SmallPtrSet<mlir::Operation*, 12> alreadyOptimized;
   size_t statNodesWithTruth = 0, statNodes = 0, statEdgesWithTruth = 0, statEdges = 0, statGoo = 0;

   bool isUnsupportedOp(mlir::Operation* op) {
      return ::llvm::TypeSwitch<mlir::Operation*, bool>(op)
         .Case<relalg::CrossProductOp, relalg::SelectionOp>([&](mlir::Operation* op) { return false; })
         .Case<BinaryOperator>([&](mlir::Operation* op) {
            if (relalg::detail::isJoin(op)) {
               Operator asOperator = mlir::cast<Operator>(op);
               auto subOps = asOperator.getAllSubOperators();
               auto used = asOperator.getUsedColumns();
               relalg::AvailabilityCache cache;
               return !(used.intersects(subOps[0].getAvailableColumns(cache)) && used.intersects(subOps[1].getAvailableColumns(cache)));
            } else {
               return true;
            }
         })
         .Default([&](auto x) { return true; });
   }
   bool isOptimizationRoot(mlir::Operation* op) {
      auto users = op->getUsers();
      if (!users.empty() && ++users.begin() != users.end()) {
         return true;
      }
      if (llvm::any_of(op->getUsers(), [](mlir::OpOperand user) { return !mlir::isa<Operator>(user.getOwner()); })) {
         return true;
      }
      return isUnsupportedOp(op);
   }
   void estimateUnsupported(Operator op) {
      auto children = op.getChildren();
      llvm::TypeSwitch<mlir::Operation*>(op.getOperation())
         .Case<relalg::MapOp>([&](relalg::MapOp mapOp) {
            if (children.size() == 1 && children[0]->hasAttr("rows")) {
               mapOp->setAttr("rows", children[0]->getAttr("rows"));
            }
         })
         .Case<relalg::LimitOp>([&](relalg::LimitOp limitOp) {
            if (children.size() == 1 && children[0]->hasAttr("rows")) {
               limitOp->setAttr("rows", mlir::FloatAttr::get(mlir::Float64Type::get(&getContext()), std::min(mlir::cast<mlir::FloatAttr>(children[0]->getAttr("rows")).getValueAsDouble(), (double) limitOp.getMaxRows())));
            }
         })
         .Case<relalg::BaseTableOp>([&](relalg::BaseTableOp baseTableOp) {
            relalg::annotateBaseTable(baseTableOp);
         })
         .Case<relalg::UnionOp>([&](relalg::UnionOp unionOp) {
            double sum = 0;
            for (auto child : children) {
               if (child->hasAttr("rows")) {
                  sum += mlir::cast<mlir::FloatAttr>(child->getAttr("rows")).getValueAsDouble();
               }
            }
            if (sum != 0) {
               unionOp->setAttr("rows", mlir::FloatAttr::get(mlir::Float64Type::get(&getContext()), sum));
            }
         })
         .Case<relalg::AggregationOp>([&](relalg::AggregationOp aggregationOp) {
            if (aggregationOp.getGroupByCols().empty()) {
               aggregationOp->setAttr("rows", mlir::FloatAttr::get(mlir::Float64Type::get(&getContext()), 1.0));
            } else if (children.size() == 1 && children[0]->hasAttr("rows")) {
               aggregationOp->setAttr("rows", children[0]->getAttr("rows"));
            }
         })
         .Case<UnaryOperator>([&](UnaryOperator unaryOperator) {
            if (children.size() == 1 && children[0]->hasAttr("rows")) {
               unaryOperator->setAttr("rows", children[0]->getAttr("rows"));
            }
         });
   }

   // ORACLE: the SQL alias of a base-table node = the scope of its columns (@alias::@column)
   static std::optional<std::string> aliasOf(QueryGraph::Node& n) {
      auto baseTableOp = mlir::dyn_cast_or_null<relalg::BaseTableOp>(n.op.getOperation());
      if (!baseTableOp) return {};
      for (auto c : baseTableOp.getColumns()) {
         auto def = mlir::dyn_cast<tuples::ColumnDefAttr>(c.getValue());
         if (!def) continue;
         return def.getName().getRootReference().getValue().str();
      }
      return {};
   }

   // ORACLE: overwrite the estimates with true values
   void applyTruth(QueryGraph& qg, std::vector<std::optional<std::string>>& alias) {
      alias.assign(qg.nodes.size(), std::nullopt);
      for (auto& n : qg.nodes) alias[n.id] = aliasOf(n);
      if (opts.level >= 1) {
         for (auto& n : qg.nodes) {
            statNodes++;
            if (!alias[n.id]) continue;
            if (auto t = truth.get({*alias[n.id]})) {
               n.rows = std::max(*t, 1.0);
               n.selectivity = 1;
               statNodesWithTruth++;
            }
         }
      }
      if (opts.level >= 2) {
         auto names = [&](const NodeSet& s) -> std::optional<std::vector<std::string>> {
            std::vector<std::string> v;
            for (auto i : s) {
               if (i >= alias.size() || !alias[i]) return {};
               v.push_back(*alias[i]);
            }
            if (v.empty()) return {};
            return v;
         };
         for (auto& e : qg.joins) {
            if (!e.op) continue;
            statEdges++;
            auto l = names(e.left), r = names(e.right);
            if (!l || !r) continue;
            auto both = *l;
            both.insert(both.end(), r->begin(), r->end());
            auto tl = truth.get(*l), tr = truth.get(*r), tlr = truth.get(both);
            if (!tl || !tr || !tlr) continue;
            double denom = std::max(*tl, 1.0) * std::max(*tr, 1.0);
            e.selectivity = *tlr / denom;
            statEdgesWithTruth++;
         }
      }
   }

   Operator optimize(Operator op) {
      if (alreadyOptimized.count(op.getOperation())) {
         return op;
      }
      if (isUnsupportedOp(op)) {
         auto children = op.getChildren();
         for (size_t i = 0; i < children.size(); i++) {
            children[i] = optimize(children[i]);
         }
         op.setChildren(children);
         estimateUnsupported(op);
         alreadyOptimized.insert(op.getOperation());
         return op;
      } else {
         relalg::QueryGraphBuilder queryGraphBuilder(op, alreadyOptimized);
         queryGraphBuilder.generate();
         relalg::QueryGraph& queryGraph = queryGraphBuilder.getQueryGraph();
         queryGraph.estimate();
         std::vector<std::optional<std::string>> alias; // ORACLE
         applyTruth(queryGraph, alias);
         std::shared_ptr<relalg::Plan> solution;
         OracleDP solver(queryGraph, alias, truth, opts.level >= 3);
         if (solver.countSubGraphs(opts.maxSubgraphs) < opts.maxSubgraphs) {
            solution = solver.solve();
         } else {
            statGoo++;
            relalg::GOO fallBackSolver(queryGraph);
            solution = fallBackSolver.solve();
         }
         if (!solution) {
            llvm::errs() << "oracle: no valid join order found\n";
            return op;
         }
         llvm::SmallVector<Operator, 4> before = op.getAllSubOperators();
         llvm::SmallPtrSet<mlir::Operation*, 8> prevUsers{op->user_begin(), op->user_end()};
         Operator realized = solution->realizePlan();
         llvm::SmallVector<Operator, 4> after = realized.getAllSubOperators();
         if (realized != op) {
            op->getResult(0).replaceUsesWithIf(realized->getResult(0), [prevUsers](mlir::OpOperand& operand) {
               return prevUsers.contains(operand.getOwner());
            });
         }
         llvm::SmallPtrSet<mlir::Operation*, 8> afterHt;
         for (auto op : after) {
            afterHt.insert(op.getOperation());
         }
         for (auto op : before) {
            if (!afterHt.contains(op.getOperation())) {
               op->dropAllUses();
               op->dropAllReferences();
               op->remove();
               op->erase();
            }
         }
         alreadyOptimized.insert(realized);
         return realized;
      }
   }

   void runOnOperation() override {
      if (opts.level >= 1 && !truth.loaded) {
         std::string err;
         if (!truth.load(opts.truthPath, err)) {
            llvm::errs() << "oracle: " << err << "\n";
            signalPassFailure();
            return;
         }
      }
      alreadyOptimized.clear();
      getOperation()->walk([&](Operator op) {
         if (isOptimizationRoot(op.getOperation())) {
            optimize(op);
         }
      });
      // one line of statistics on stderr: the Python harness records it
      llvm::errs() << "oracle-stats: level=" << opts.level << " nodes_with_truth=" << statNodesWithTruth << "/" << statNodes
                   << " edges_with_truth=" << statEdgesWithTruth << "/" << statEdges << " goo_fallbacks=" << statGoo << "\n";
   }
};
} // namespace

namespace lingodb::compiler::dialect::dbq {
std::unique_ptr<mlir::Pass> createOracleJoinOrderPass(const OracleOptions& options) {
   return std::make_unique<OracleJoinOrder>(options);
}

void createOracleQueryOptPipeline(mlir::OpPassManager& pm, lingodb::catalog::Catalog* catalog, const OracleOptions& options) {
   // copy of relalg::createQueryOptPipeline (LingoDB fab813e, src/compiler/Dialect/RelAlg/Passes.cpp)
   pm.addNestedPass<mlir::func::FuncOp>(relalg::createSimplifyAggregationsPass());
   pm.addNestedPass<mlir::func::FuncOp>(relalg::createExtractNestedOperatorsPass());
   pm.addPass(mlir::createCSEPass());
   pm.addPass(lingodb::compiler::createCanonicalizerPass());
   pm.addNestedPass<mlir::func::FuncOp>(relalg::createInferNotNullConditionsPass());
   pm.addNestedPass<mlir::func::FuncOp>(relalg::createDecomposeLambdasPass(true));
   pm.addPass(lingodb::compiler::createCanonicalizerPass());
   pm.addNestedPass<mlir::func::FuncOp>(relalg::createImplicitToExplicitJoinsPass());
   pm.addNestedPass<mlir::func::FuncOp>(relalg::createInferNotNullConditionsPass());
   pm.addNestedPass<mlir::func::FuncOp>(relalg::createDecomposeLambdasPass());
   pm.addNestedPass<mlir::func::FuncOp>(relalg::createPushdownPass());
   pm.addNestedPass<mlir::func::FuncOp>(relalg::createUnnestingPass());
   pm.addNestedPass<mlir::func::FuncOp>(relalg::createColumnFoldingPass());
   pm.addNestedPass<mlir::func::FuncOp>(relalg::createDecomposeLambdasPass());
   if (catalog) {
      pm.addNestedPass<mlir::func::FuncOp>(relalg::createAttachMetaDataPass(*catalog));
   }
   pm.addNestedPass<mlir::func::FuncOp>(relalg::createEliminateTrivialJoinPass());
   pm.addNestedPass<mlir::func::FuncOp>(relalg::createPushdownPass());
   pm.addNestedPass<mlir::func::FuncOp>(relalg::createReduceGroupByKeysPass());
   pm.addNestedPass<mlir::func::FuncOp>(relalg::createExpandTransitiveEqualities());
   if (options.lingodbPass) {
      pm.addNestedPass<mlir::func::FuncOp>(relalg::createOptimizeJoinOrderPass());
   } else {
      pm.addNestedPass<mlir::func::FuncOp>(createOracleJoinOrderPass(options)); // ORACLE
   }
   pm.addNestedPass<mlir::func::FuncOp>(relalg::createCombinePredicatesPass());
   pm.addNestedPass<mlir::func::FuncOp>(relalg::createEliminateNullableTypesPass());
   pm.addNestedPass<mlir::func::FuncOp>(relalg::createOptimizeImplementationsPass());
   if (catalog) {
      pm.addNestedPass<mlir::func::FuncOp>(relalg::createDetachMetaDataPass());
   }
   pm.addNestedPass<mlir::func::FuncOp>(relalg::createCommonSubtreeEliminationPass());
   pm.addPass(lingodb::compiler::createCanonicalizerPass());
   pm.addNestedPass<mlir::func::FuncOp>(relalg::createIntroduceTmpPass());
}
} // namespace lingodb::compiler::dialect::dbq
