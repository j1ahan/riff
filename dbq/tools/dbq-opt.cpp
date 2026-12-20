// dbq-opt: mlir-opt style driver = LingoDB's mlir-db-opt + the dbq dialect and
//   --relalg-to-dbq   lift optimized relalg into the decision IR
//   --dbq-to-relalg   lower the decision IR back to relalg (decision attributes)
// Usage: dbq-opt [--use-db <dir>] --relalg-to-dbq in.mlir -o out.mlir
#include "dbq/Conversion/Passes.h"
#include "dbq/IR/DBQDialect.h"

#include "lingodb/compiler/Conversion/ArrowToStd/ArrowToStd.h"
#include "lingodb/compiler/Conversion/DBToStd/DBToStd.h"
#include "lingodb/compiler/Conversion/RelAlgToSubOp/RelAlgToSubOpPass.h"
#include "lingodb/compiler/Conversion/SubOpToControlFlow/SubOpToControlFlowPass.h"
#include "lingodb/compiler/Conversion/UtilToLLVM/Passes.h"
#include "lingodb/compiler/Dialect/Arrow/IR/ArrowDialect.h"
#include "lingodb/compiler/Dialect/DB/IR/DBDialect.h"
#include "lingodb/compiler/Dialect/RelAlg/IR/RelAlgDialect.h"
#include "lingodb/compiler/Dialect/RelAlg/Passes.h"
#include "lingodb/compiler/Dialect/SubOperator/SubOperatorDialect.h"
#include "lingodb/compiler/Dialect/SubOperator/Transforms/Passes.h"
#include "lingodb/compiler/Dialect/TupleStream/TupleStreamDialect.h"
#include "lingodb/compiler/Dialect/util/UtilDialect.h"
#include "lingodb/compiler/mlir-support/eval.h"
#include "lingodb/execution/BackendPasses.h"

#include "mlir/Dialect/Arith/IR/Arith.h"
#include "mlir/Dialect/Async/IR/Async.h"
#include "mlir/Dialect/ControlFlow/IR/ControlFlow.h"
#include "mlir/Dialect/DLTI/DLTI.h"
#include "mlir/Dialect/Func/IR/FuncOps.h"
#include "mlir/Dialect/GPU/IR/GPUDialect.h"
#include "mlir/Dialect/LLVMIR/LLVMDialect.h"
#include "mlir/Dialect/MemRef/IR/MemRef.h"
#include "mlir/Dialect/SCF/IR/SCF.h"
#include "mlir/IR/Dialect.h"
#include "mlir/InitAllExtensions.h"
#include "mlir/InitAllPasses.h"
#include "mlir/Target/LLVMIR/Dialect/All.h"
#include "mlir/Parser/Parser.h"
#include "mlir/Pass/PassManager.h"
#include "mlir/Tools/mlir-opt/MlirOptMain.h"

#include "llvm/Support/JSON.h"

#include <iostream>

int main(int argc, char** argv) {
   using namespace lingodb::compiler::dialect;
   if (argc > 2 && std::string(argv[1]) == "--use-db") {
      relalg::setStaticCatalog(lingodb::catalog::Catalog::create(std::string(argv[2]), false));
      char** argvReduced = new char*[argc - 2];
      argvReduced[0] = argv[0];
      for (int i = 3; i < argc; i++) argvReduced[i - 2] = argv[i];
      argc -= 2;
      argv = argvReduced;
   }
   mlir::registerAllPasses();
   relalg::registerRelAlgToSubOpConversionPasses();
   relalg::registerQueryOptimizationPasses();
   db::registerDBConversionPasses();
   subop::registerSubOpToControlFlowConversionPasses();
   subop::registerSubOpTransformations();
   dbq::registerDBQConversionPasses();
   ::mlir::registerPass([]() -> std::unique_ptr<::mlir::Pass> { return lingodb::compiler::dialect::arrow::createLowerToStdPass(); });
   ::mlir::registerPass([]() -> std::unique_ptr<::mlir::Pass> { return relalg::createDetachMetaDataPass(); });
   ::mlir::registerPass([]() -> std::unique_ptr<::mlir::Pass> { return util::createUtilToLLVMPass(); });
   lingodb::execution::registerBackendPasses();

   mlir::DialectRegistry registry;
   registry.insert<dbq::DBQDialect>();
   registry.insert<relalg::RelAlgDialect>();
   registry.insert<tuples::TupleStreamDialect>();
   registry.insert<subop::SubOperatorDialect>();
   registry.insert<db::DBDialect>();
   registry.insert<lingodb::compiler::dialect::arrow::ArrowDialect>();
   registry.insert<mlir::func::FuncDialect>();
   registry.insert<mlir::arith::ArithDialect>();
   registry.insert<mlir::DLTIDialect>();
   registry.insert<mlir::memref::MemRefDialect>();
   registry.insert<util::UtilDialect>();
   registry.insert<mlir::cf::ControlFlowDialect>();
   registry.insert<mlir::LLVM::LLVMDialect>();
   registry.insert<mlir::async::AsyncDialect>();
   registry.insert<mlir::gpu::GPUDialect>();
   registry.insert<mlir::scf::SCFDialect>();
   mlir::registerAllExtensions(registry);
   mlir::registerAllToLLVMIRTranslations(registry);
   lingodb::compiler::support::eval::init();
   return failed(mlir::MlirOptMain(argc, argv, "dbq / LingoDB optimization driver\n", registry));
}
