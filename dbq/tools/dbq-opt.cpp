// dbq-opt: mlir-opt style driver = LingoDB's mlir-db-opt + the dbq dialect and
//   --relalg-to-dbq   lift optimized relalg into the decision IR
//   --dbq-to-relalg   lower the decision IR back to relalg (decision attributes)
//   --dbq-verify-edit="start=START.mlir"   is the input a legal edit of the start plan (decisions and moves only)
//   --dbq-device-size="devcache=DIR budget-mb=N rows=bound|estimate|actual"
//                                          static sizing of the device subplans (dbqc_size of libdbq_cuda: no kernel
//                                          runs, no data is read): fails when they are not certified to fit the budget
//   dbq-opt --serve-cut                    resident device cut: one module file name per line on stdin, one line
//                                          {"ok": true, "plans": <JSON of dbq-device-cut>} | {"ok": false, "error"} each
// Usage: dbq-opt [--use-db <dir>] --relalg-to-dbq in.mlir -o out.mlir
#include "dbq/Conversion/Passes.h"
#include "dbq/Transforms/Passes.h"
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

#ifdef DBQ_CUDA
#include "dbq_cuda.h"
namespace {
/// Analysis only: the module is cut in a copy, the device plans are sized by the engine's static walk, and the pass
/// fails unless the walk gives a bound (no reason for inexactness) within the budget. The verdict and the numbers
/// go to stderr as one line `dbq-size: {...}`.
struct DeviceSizePass : public mlir::PassWrapper<DeviceSizePass, mlir::OperationPass<mlir::ModuleOp>> {
   MLIR_DEFINE_EXPLICIT_INTERNAL_INLINE_TYPE_ID(DeviceSizePass)
   DeviceSizePass() = default;
   DeviceSizePass(const DeviceSizePass& other) : PassWrapper(other) {}
   llvm::StringRef getArgument() const final { return "dbq-device-size"; }
   llvm::StringRef getDescription() const final { return "bound the device memory of the placed subplans before running (static walk of the device engine)"; }
   Option<std::string> devcache{*this, "devcache", llvm::cl::desc("directory of the packed columns (their metadata is all that is read)"), llvm::cl::init("")};
   Option<double> budgetMb{*this, "budget-mb", llvm::cl::desc("device-memory budget in MiB (0 = report only)"), llvm::cl::init(0.0)};
   Option<std::string> rows{*this, "rows", llvm::cl::desc("row counts the walk may use: bound | estimate | actual"), llvm::cl::init("bound")};
   void runOnOperation() override {
      mlir::ModuleOp module = getOperation();
      mlir::OwningOpRef<mlir::ModuleOp> copy(module.clone());
      std::string plans;
      {
         mlir::PassManager pm(module->getContext());
         pm.addPass(lingodb::compiler::dialect::dbq::createDeviceCutPass(&plans));
         if (mlir::failed(pm.run(*copy))) {
            module->emitError("dbq-device-size: the placement cannot be cut");
            return signalPassFailure();
         }
      }
      if (plans.empty()) {
         llvm::errs() << "dbq-size: {\"ok\": true, \"peak_bytes\": 0, \"device\": false}\n";
         return;
      }
      std::string eo = llvm::formatv("{0}", llvm::json::Value(llvm::json::Object{{"cache_dir", devcache.getValue()}})).str();
      std::string oo = llvm::formatv("{0}", llvm::json::Value(llvm::json::Object{{"size_rows", rows.getValue()}})).str();
      std::string result = dbqc_size(eo.c_str(), plans.c_str(), oo.c_str());
      llvm::errs() << "dbq-size: " << result << "\n";
      auto parsed = llvm::json::parse(result);
      if (!parsed || !parsed->getAsObject()) {
         if (!parsed) llvm::consumeError(parsed.takeError());
         module->emitError("dbq-device-size: no result");
         return signalPassFailure();
      }
      const llvm::json::Object& r = *parsed->getAsObject();
      if (!r.getBoolean("ok").value_or(false)) {
         module->emitError("dbq-device-size: " + r.getString("error").value_or("the walk failed").str());
         return signalPassFailure();
      }
      const llvm::json::Array* inexact = r.getArray("inexact");
      double peakMb = static_cast<double>(r.getInteger("peak_bytes").value_or(0)) / 1048576.0;
      if (budgetMb.getValue() <= 0) return;
      if (inexact && !inexact->empty()) {
         module->emitError("dbq-device-size: " + llvm::formatv("{0:F0}", peakMb).str() + " MiB is an estimate, not a bound: " + (*inexact)[0].getAsString().value_or("").str());
         return signalPassFailure();
      }
      if (peakMb > budgetMb.getValue()) {
         module->emitError("dbq-device-size: the device subplans may need " + llvm::formatv("{0:F0}", peakMb).str() + " MiB, the budget is " + llvm::formatv("{0:F0}", budgetMb.getValue()).str() + " MiB");
         return signalPassFailure();
      }
   }
};
} // namespace
#endif

// Planners size hundreds of placements of one query; starting a process per placement costs more than the cut.
static int serveCut(const mlir::DialectRegistry& registry) {
   std::string path;
   while (std::getline(std::cin, path)) {
      if (path.empty()) continue;
      llvm::json::Object reply;
      {
         mlir::MLIRContext context(registry);
         context.loadAllAvailableDialects();
         std::string diag;
         mlir::ScopedDiagnosticHandler handler(&context, [&](mlir::Diagnostic& d) {
            if (diag.size() < 600) diag += d.str() + " ";
            return mlir::success();
         });
         std::string plans;
         auto module = mlir::parseSourceFile<mlir::ModuleOp>(path, &context);
         bool ok = static_cast<bool>(module);
         if (ok) {
            mlir::PassManager pm(&context);
            pm.addPass(lingodb::compiler::dialect::dbq::createDeviceCutPass(&plans));
            ok = mlir::succeeded(pm.run(*module));
         }
         if (ok) {
            auto parsed = llvm::json::parse(plans.empty() ? "{}" : plans);
            if (parsed) {
               reply = llvm::json::Object{{"ok", true}, {"plans", std::move(*parsed)}};
            } else {
               llvm::consumeError(parsed.takeError());
               reply = llvm::json::Object{{"ok", false}, {"error", "the cut wrote no JSON"}};
            }
         } else {
            reply = llvm::json::Object{{"ok", false}, {"error", diag.empty() ? std::string("failed") : diag}};
         }
      }
      std::cout << llvm::formatv("{0}", llvm::json::Value(std::move(reply))).str() << std::endl;
   }
   return 0;
}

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
   dbq::registerDeviceCutPass();
   dbq::registerVerifyEditPass();
#ifdef DBQ_CUDA
   ::mlir::registerPass([]() -> std::unique_ptr<::mlir::Pass> { return std::make_unique<DeviceSizePass>(); });
#endif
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
   if (argc == 2 && std::string(argv[1]) == "--serve-cut") return serveCut(registry);
   return failed(mlir::MlirOptMain(argc, argv, "dbq / LingoDB optimization driver\n", registry));
}
