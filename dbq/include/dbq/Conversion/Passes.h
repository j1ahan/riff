#ifndef DBQ_CONVERSION_PASSES_H
#define DBQ_CONVERSION_PASSES_H
#include "mlir/Pass/Pass.h"
#include <memory>

namespace mlir {
class ModuleOp;
}
namespace lingodb::catalog {
class Catalog;
}
namespace lingodb::compiler::dialect::dbq {
/// relalg (after LingoDB's query optimizer) -> dbq: makes every physical decision explicit. With a catalog, every
/// dbq.table also declares the indexes the catalog has on it (the query optimizer removes the tables' metadata
/// from the plan when it is done, so the plan alone no longer has them).
std::unique_ptr<mlir::Pass> createRelAlgToDBQPass(lingodb::catalog::Catalog* catalog = nullptr);
/// dbq -> relalg with the decision attributes LingoDB's lowering honors. Semantics preserving.
std::unique_ptr<mlir::Pass> createDBQToRelAlgPass();
void registerDBQConversionPasses();
/// true iff the module contains any dbq operation
bool containsDBQ(mlir::ModuleOp module);
} // namespace lingodb::compiler::dialect::dbq
#endif // DBQ_CONVERSION_PASSES_H
