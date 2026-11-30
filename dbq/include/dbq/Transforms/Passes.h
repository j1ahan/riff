// Oracle join ordering: LingoDB's own join enumerator (QueryGraph + DPhyp, copied from
// lib/RelAlg/Transforms/OptimizeJoinOrder.cpp of the pinned LingoDB revision) with the cardinality
// source replaced by true cardinalities measured in DuckDB (proto/truecard.py), following the
// methodology of Leis et al., "How Good Are Query Optimizers, Really?" (VLDB 2015).
#ifndef DBQ_TRANSFORMS_PASSES_H
#define DBQ_TRANSFORMS_PASSES_H
#include "mlir/IR/BuiltinOps.h"
#include "mlir/Pass/Pass.h"
#include <memory>
#include <string>
#include <vector>

namespace lingodb::catalog {
class Catalog;
}
namespace lingodb::compiler::dialect::dbq {
struct OracleOptions {
   std::string truthPath;        // JSON written by proto/truecard.py ("card": {"a,b": rows, ...}); may be empty for level 0
   int level = 0;                // 0: LingoDB's estimates (DP forced); 1: true filtered base-table cardinalities;
                                 // 2: + true pairwise join selectivities; 3: + true cardinality of every subset in the file
   size_t maxSubgraphs = 1000000; // dynamic programming unless the connected-subgraph count reaches this (then LingoDB's GOO)
   bool lingodbPass = false;     // run LingoDB's stock relalg-optimize-join-order instead (sanity check: must reproduce the optimizer)
};
std::unique_ptr<mlir::Pass> createOracleJoinOrderPass(const OracleOptions& options);
/// LingoDB's createQueryOptPipeline (same revision) with the join-order pass swapped for the oracle pass.
void createOracleQueryOptPipeline(mlir::OpPassManager& pm, lingodb::catalog::Catalog* catalog, const OracleOptions& options);

/// dbq-device-cut (phase D, heterogeneous execution): every maximal subtree of operators carrying
/// `device = "gpu"` is exported as a backend-neutral JSON plan (option plan-out=<file>) and replaced in the
/// module by `dbq.scan` of an external table `<prefix><i>` whose columns are the subtree's columns used
/// downstream. proto/device executes the plans and `dbq-run --extern <name>=<file.arrow>` registers the results.
/// With jsonOut the plans are also written to that string (dbq-run cuts and executes in one process).
std::unique_ptr<mlir::Pass> createDeviceCutPass(std::string* jsonOut = nullptr);
void registerDeviceCutPass();

/// dbq-verify-edit (option start=<file>): the structural verifier as a compiler pass. The module must differ from the
/// start plan only in decisions (closed attributes) and in the place of the movable operators (filters, maps, cross
/// products, inner joins); see lib/Transforms/VerifyEdit.cpp for the rules (the same as proto/struct_verify.py, on
/// the IR instead of on its text). verifyEdit parses the start plan into the candidate's context and returns false
/// with one line per problem.
bool verifyEdit(const std::string& startPath, mlir::ModuleOp candidate, std::vector<std::string>& problems);
std::unique_ptr<mlir::Pass> createVerifyEditPass();
void registerVerifyEditPass();
} // namespace lingodb::compiler::dialect::dbq
#endif
