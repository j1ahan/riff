// dbq-run: execute a dbq (or already-optimized relalg) module on a LingoDB database.
//
//   dbq-run <query.mlir> <database-dir> [--track <counts.json>] [--annotate <out.mlir>]
//
// 1. parses the module in a context that knows the dbq dialect
// 2. if it contains dbq ops, runs dbq-to-relalg (decisions -> relalg attributes)
// 3. hands the resulting relalg text to LingoDB's stock executer with the relalg
//    query optimizer DISABLED, so the decisions in the input are exactly what runs
//    (lowering to sub-operators, imperative code and LLVM JIT is unchanged)
//
// Output (result table + timing line) is identical in format to LingoDB's run-mlir.
// Settings: LINGODB_PARALLELISM, LINGODB_EXECUTION_MODE, LINGODB_SNAPSHOT_* as usual.
//
// --track <file> (phase C, true cardinalities): every dbq op that produces a tuple stream gets an id
// (one per result, in module order), the id travels through dbq-to-relalg as a `track` attribute, a
// `relalg.track_tuples` counter is inserted after the lowered op (LingoDB's own tuple-tracking op, the
// one its TrackTuples pass uses), and after execution the counts are written as JSON:
//   {"ops": [{"id": 0, "op": "dbq.scan", "line": 6, "col": 10, "result": 0}, ...],
//    "counts": {"0": 150000, ...}}
// `line`/`col` are the op's position in the input file, so a caller can map ids back to its own
// parse of the dbq text without assuming anything about op order. Counting adds a per-tuple
// increment, so timings of a tracked run are not comparable to untracked ones.
// --annotate <out.mlir> (with --track): re-parses the input dbq module after the run and prints it with
// `rows_actual = <count> : i64` on every tracked op (an array for multi-result ops), next to the
// optimizer's `rows` estimate. The attribute is read-only feedback; dbq-to-relalg drops it.
//
// --sql <query.sql> <database-dir> [--oracle <truth.json> --oracle-level N] [--max-subgraphs N]
//       [--lingodb-join-order] [--plan-out <plan.dbq.mlir>]
// Oracle baseline: the input is SQL, LingoDB's frontend produces relalg, and the query optimizer is
// LingoDB's pipeline with the join-order pass replaced by dbq-oracle-join-order (its DPhyp with true
// cardinalities from proto/truecard.py, see include/dbq/Transforms/Passes.h). --plan-out writes the
// optimized plan lifted to dbq, so it can be verified, diff-tested and timed like an LLM candidate.
#include "dbq/Conversion/Passes.h"
#include "dbq/Transforms/Passes.h"
#include "dbq/IR/DBQDialect.h"

#include "lingodb/compiler/Dialect/RelAlg/IR/RelAlgOps.h"
#include "lingodb/compiler/Dialect/TupleStream/TupleStreamOps.h"
#include "lingodb/compiler/mlir-support/eval.h"
#include "lingodb/catalog/Catalog.h"
#include "lingodb/catalog/Column.h"
#include "lingodb/catalog/Defs.h"
#include "lingodb/catalog/TableCatalogEntry.h"
#include "lingodb/catalog/Types.h"
#include "lingodb/execution/Execution.h"
#include "lingodb/execution/Frontend.h"
#include "lingodb/execution/ResultProcessing.h"
#include "lingodb/execution/Timing.h"
#include "lingodb/runtime/ArrowTable.h"
#include "lingodb/runtime/ExecutionContext.h"
#include "lingodb/runtime/Session.h"
#include "lingodb/runtime/storage/LingoDBTable.h"
#include "lingodb/scheduler/Scheduler.h"

#include "mlir/Dialect/Func/IR/FuncOps.h"
#include "mlir/IR/Builders.h"
#include "mlir/IR/BuiltinOps.h"
#include "mlir/IR/Location.h"
#include "mlir/IR/MLIRContext.h"
#include "mlir/Parser/Parser.h"
#include "mlir/Pass/PassManager.h"
#include "llvm/Support/FormatVariadic.h"
#include "llvm/Support/JSON.h"
#include "llvm/Support/raw_ostream.h"

#ifdef DBQ_CUDA
#include "dbq_cuda.h"
#endif

#include <arrow/api.h>
#include <arrow/pretty_print.h>
#include <arrow/io/api.h>
#include <arrow/ipc/api.h>

#include <chrono>
#include <fstream>
#include <iomanip>
#include <iostream>
#include <sstream>
#include <memory>
#include <string>
#include <unordered_map>
#include <vector>

namespace {
struct TrackedOp {
   uint32_t id;
   std::string opName;
   unsigned line;
   unsigned col;
   unsigned result;
};

/// Prints the result table like the default executer, then dumps the tuple counts as JSON.
class TrackingResultProcessor : public lingodb::execution::ResultProcessor {
   std::unique_ptr<lingodb::execution::ResultProcessor> inner;
   std::string path;
   std::vector<TrackedOp> ops;
   std::shared_ptr<std::unordered_map<uint32_t, int64_t>> countsOut;

   public:
   TrackingResultProcessor(std::unique_ptr<lingodb::execution::ResultProcessor> inner, std::string path, std::vector<TrackedOp> ops,
                           std::shared_ptr<std::unordered_map<uint32_t, int64_t>> countsOut)
      : inner(std::move(inner)), path(std::move(path)), ops(std::move(ops)), countsOut(std::move(countsOut)) {}
   void process(lingodb::runtime::ExecutionContext* executionContext) override {
      inner->process(executionContext);
      const auto& counts = executionContext->getTupleCounts();
      *countsOut = counts;
      std::ofstream out(path);
      out << "{\"ops\": [";
      for (size_t i = 0; i < ops.size(); i++) {
         const auto& o = ops[i];
         out << (i ? ", " : "") << "{\"id\": " << o.id << ", \"op\": \"" << o.opName << "\", \"line\": " << o.line
             << ", \"col\": " << o.col << ", \"result\": " << o.result << "}";
      }
      out << "], \"counts\": {";
      bool first = true;
      for (const auto& o : ops) {
         auto it = counts.find(o.id);
         if (it == counts.end()) continue;
         out << (first ? "" : ", ") << "\"" << o.id << "\": " << it->second;
         first = false;
      }
      out << "}}\n";
   }
};

/// Numbers every tuple-stream result of every dbq op (module order) and leaves the base id on the op.
std::vector<TrackedOp> assignTrackIds(mlir::ModuleOp module) {
   using namespace lingodb::compiler::dialect;
   std::vector<TrackedOp> ops;
   uint32_t next = 0;
   module.walk([&](mlir::Operation* op) {
      if (!mlir::isa<dbq::DBQDialect>(op->getDialect())) return;
      bool any = false;
      for (auto r : op->getResults())
         if (mlir::isa<tuples::TupleStreamType>(r.getType())) any = true;
      if (!any) return;
      // a `virtual` scan is only probed through an index (index_nl); it never flows as a stream and
      // LingoDB's own TrackTuples pass skips it too
      if (op->hasAttr("virtual")) return;
      // only top-level operators (direct children of the function) are pipeline streams; a dbq op
      // nested in another op's region (e.g. the distinct projection inside count(distinct)) is not
      if (!mlir::isa<mlir::func::FuncOp>(op->getParentOp())) return;
      unsigned line = 0, col = 0;
      if (auto flc = mlir::dyn_cast<mlir::FileLineColLoc>(op->getLoc())) {
         line = flc.getLine();
         col = flc.getColumn();
      }
      uint32_t base = next;
      for (auto r : op->getResults()) {
         if (!mlir::isa<tuples::TupleStreamType>(r.getType())) continue;
         ops.push_back({next++, op->getName().getStringRef().str(), line, col, r.getResultNumber()});
      }
      op->setAttr("track", mlir::IntegerAttr::get(mlir::IntegerType::get(op->getContext(), 32), base));
   });
   return ops;
}

/// After dbq-to-relalg: turn the `track` attribute into relalg.track_tuples counters.
void insertTrackTuples(mlir::ModuleOp module) {
   using namespace lingodb::compiler::dialect;
   std::vector<mlir::Operation*> tracked;
   module.walk([&](mlir::Operation* op) {
      if (op->hasAttr("track")) tracked.push_back(op);
   });
   for (auto* op : tracked) {
      uint32_t id = mlir::cast<mlir::IntegerAttr>(op->getAttr("track")).getInt();
      op->removeAttr("track");
      mlir::OpBuilder b(op->getContext());
      b.setInsertionPointAfter(op);
      for (auto r : op->getResults()) {
         if (!mlir::isa<tuples::TupleStreamType>(r.getType())) continue;
         b.create<relalg::TrackTuplesOP>(op->getLoc(), r, id++);
      }
   }
}

/// Re-parses the input, numbers the ops exactly like assignTrackIds and prints the module with rows_actual.
int annotateActuals(const std::string& inputFileName, const std::string& outPath,
                    const std::unordered_map<uint32_t, int64_t>& counts) {
   using namespace lingodb;
   mlir::MLIRContext context;
   execution::initializeContext(context, /*includeLLVM=*/false);
   context.getOrLoadDialect<lingodb::compiler::dialect::dbq::DBQDialect>();
   auto module = mlir::parseSourceFile<mlir::ModuleOp>(inputFileName, &context);
   if (!module) return 1;
   auto ops = assignTrackIds(*module);
   std::vector<mlir::Operation*> tracked;
   module->walk([&](mlir::Operation* op) {
      if (op->hasAttr("track")) tracked.push_back(op);
   });
   auto i64 = mlir::IntegerType::get(&context, 64);
   for (auto* op : tracked) {
      uint32_t base = mlir::cast<mlir::IntegerAttr>(op->getAttr("track")).getInt();
      op->removeAttr("track");
      std::vector<mlir::Attribute> vals;
      uint32_t id = base;
      for (auto r : op->getResults()) {
         if (!mlir::isa<lingodb::compiler::dialect::tuples::TupleStreamType>(r.getType())) continue;
         auto it = counts.find(id++);
         vals.push_back(mlir::IntegerAttr::get(i64, it == counts.end() ? -1 : it->second));
      }
      if (vals.size() == 1) op->setAttr("rows_actual", vals[0]);
      else op->setAttr("rows_actual", mlir::ArrayAttr::get(&context, vals));
   }
   std::error_code ec;
   llvm::raw_fd_ostream out(outPath, ec);
   if (ec) return 1;
   module->print(out);
   out << "\n";
   return 0;
}

/// LingoDB's query optimizer with the oracle join-order pass; optionally writes the plan lifted to dbq.
class OracleQueryOptimizer : public lingodb::execution::QueryOptimizer {
   lingodb::compiler::dialect::dbq::OracleOptions opts;
   std::string planOut;

   public:
   OracleQueryOptimizer(lingodb::compiler::dialect::dbq::OracleOptions opts, std::string planOut) : opts(std::move(opts)), planOut(std::move(planOut)) {}
   void optimize(mlir::ModuleOp& moduleOp) override {
      auto start = std::chrono::high_resolution_clock::now();
      mlir::PassManager pm(moduleOp.getContext());
      pm.enableVerifier(verify);
      lingodb::compiler::dialect::dbq::createOracleQueryOptPipeline(pm, catalog, opts);
      if (mlir::failed(pm.run(moduleOp))) {
         error.emit() << "oracle query optimization failed";
         return;
      }
      auto end = std::chrono::high_resolution_clock::now();
      timing["QOpt"] = std::chrono::duration_cast<std::chrono::microseconds>(end - start).count() / 1000.0;
      if (planOut.empty()) return;
      mlir::OwningOpRef<mlir::ModuleOp> clone = moduleOp.clone();
      mlir::PassManager lift(moduleOp.getContext());
      lift.addPass(lingodb::compiler::dialect::dbq::createRelAlgToDBQPass(catalog));
      if (mlir::failed(lift.run(*clone))) {
         error.emit() << "relalg-to-dbq failed on the oracle plan";
         return;
      }
      std::error_code ec;
      llvm::raw_fd_ostream out(planOut, ec);
      if (ec) {
         error.emit() << "cannot write " << planOut;
         return;
      }
      clone->print(out);
      out << "\n";
   }
};
} // namespace

// --- phase D: external tables (device-executor results) registered in the session's catalog ---
// `--extern name=file.arrow`: the Arrow IPC file becomes an in-memory table `name` (never persisted).
static bool registerExternTables(lingodb::runtime::Session& session, const std::vector<std::pair<std::string, std::string>>& externs) {
   using namespace lingodb;
   if (externs.empty()) return true;
   auto cat = session.getCatalog();
   cat->setShouldPersist(false); // the real database directory must not be touched
   for (auto& [name, path] : externs) {
      auto in = arrow::io::ReadableFile::Open(path);
      if (!in.ok()) {
         std::cerr << "dbq-run: --extern " << name << ": cannot open " << path << ": " << in.status().ToString() << std::endl;
         return false;
      }
      auto reader = arrow::ipc::RecordBatchFileReader::Open(*in);
      if (!reader.ok()) {
         std::cerr << "dbq-run: --extern " << name << ": not an Arrow IPC file: " << reader.status().ToString() << std::endl;
         return false;
      }
      auto table = (*reader)->ToTable();
      if (!table.ok()) {
         std::cerr << "dbq-run: --extern " << name << ": " << table.status().ToString() << std::endl;
         return false;
      }
      catalog::CreateTableDef def;
      def.name = name;
      for (auto& f : (*table)->schema()->fields()) {
         catalog::Type t = catalog::Type::int32();
         switch (f->type()->id()) {
            case arrow::Type::INT32: t = catalog::Type::int32(); break;
            case arrow::Type::INT64: t = catalog::Type::int64(); break;
            case arrow::Type::STRING: t = catalog::Type::stringType(); break;
            case arrow::Type::DOUBLE: t = catalog::Type::f64(); break;
            case arrow::Type::FLOAT: t = catalog::Type::f32(); break;
            case arrow::Type::BOOL: t = catalog::Type::boolean(); break;
            case arrow::Type::DECIMAL128: {
               auto d = std::static_pointer_cast<arrow::Decimal128Type>(f->type());
               t = catalog::Type::decimal(d->precision(), d->scale());
               break;
            }
            case arrow::Type::FIXED_SIZE_BINARY: {   // LingoDB char(n), n <= 2, stored as 4n bytes
               auto w = std::static_pointer_cast<arrow::FixedSizeBinaryType>(f->type())->byte_width();
               t = catalog::Type::charType(w / 4);
               break;
            }
            case arrow::Type::DATE32: t = catalog::Type(catalog::LogicalTypeId::DATE, std::make_shared<catalog::DateTypeInfo>(catalog::DateTypeInfo::DateUnit::DAY)); break;
            default:
               std::cerr << "dbq-run: --extern " << name << ": unsupported Arrow type " << f->type()->ToString() << " for column " << f->name() << std::endl;
               return false;
         }
         def.columns.emplace_back(f->name(), t, f->nullable());
      }
      auto entry = catalog::LingoDBTableCatalogEntry::createFromCreateTable(def);
      cat->insertEntry(entry);
      entry->setShouldPersist(false);
      entry->getTableStorage().append(*table);
      std::cerr << "dbq-run: extern table " << name << " = " << path << " (" << (*table)->num_rows() << " rows, " << (*table)->num_columns() << " columns)" << std::endl;
   }
   return true;
}

// --- device execution in process (libdbq_cuda): cut, execute, hand the results over without copying ---
namespace {
struct PlanOptions {
   std::string trackPath, annotatePath;
   std::string resultArrow; // write the complete result as an Arrow IPC file (differential tests on all rows)
   std::string deviceOpts = "{}";
   std::vector<std::pair<std::string, std::string>> externs;
   bool exitOnError = true;
   bool print = true;
   bool direct = true; // a plan that is entirely on the device answers with the device's table (no LingoDB pipeline)
};
struct PlanStats {
   bool ok = true, unsupported = false;
   std::string error;
   std::string deviceStats; // JSON of libdbq_cuda
   double deviceMs = 0, handoffMs = 0, wallMs = 0;
   double inputMs = 0; // CPU -> GPU inputs: LingoDB's execution time of the input queries plus conversion and upload
   int64_t inputRows = 0;
   int64_t handoffRows = 0;
   int64_t resultRows = -1;
   std::unordered_map<std::string, double> timing;
};
struct DeviceState {
   std::string cacheDir, kernelCache;
   double budgetMb = 0;
#ifdef DBQ_CUDA
   dbqc_engine* engine = nullptr;
#endif
};

double nowMs() {
   return std::chrono::duration<double, std::milli>(std::chrono::steady_clock::now().time_since_epoch()).count();
}

/// Prints the timing line like LingoDB's TimingPrinter and keeps the values.
class TimingCollector : public lingodb::execution::TimingProcessor {
   std::unique_ptr<lingodb::execution::TimingProcessor> inner;
   std::unordered_map<std::string, double>& target;

   public:
   TimingCollector(std::unique_ptr<lingodb::execution::TimingProcessor> inner, std::unordered_map<std::string, double>& target) : inner(std::move(inner)), target(target) {}
   void addTiming(const std::unordered_map<std::string, double>& timing) override {
      target.insert(timing.begin(), timing.end());
      if (inner) inner->addTiming(timing);
   }
   void process() override {
      if (inner) inner->process();
   }
};

/// Result processor of the serve mode: prints like the default one (optional), counts the rows, and can write the
/// complete result table as an Arrow IPC file.
class ResultTap : public lingodb::execution::ResultProcessor {
   std::unique_ptr<lingodb::execution::ResultProcessor> inner;
   std::string arrowPath;
   int64_t& rows;

   public:
   ResultTap(std::unique_ptr<lingodb::execution::ResultProcessor> inner, std::string arrowPath, int64_t& rows) : inner(std::move(inner)), arrowPath(std::move(arrowPath)), rows(rows) {}
   void process(lingodb::runtime::ExecutionContext* executionContext) override {
      if (inner) inner->process(executionContext);
      auto resultTable = executionContext->getResultOfType<lingodb::runtime::ArrowTable>(0);
      if (!resultTable) return;
      auto table = resultTable.value()->get();
      rows = table->num_rows();
      if (arrowPath.empty()) return;
      auto out = arrow::io::FileOutputStream::Open(arrowPath);
      if (!out.ok()) return;
      auto writer = arrow::ipc::MakeFileWriter(*out, table->schema());
      if (!writer.ok()) return;
      (void) (*writer)->WriteTable(*table);
      (void) (*writer)->Close();
      (void) (*out)->Close();
   }
};

#ifdef DBQ_CUDA
bool deviceType(const std::string& ty, lingodb::catalog::Type& ct, std::shared_ptr<arrow::DataType>& at) {
   using namespace lingodb;
   int p = 0, s = 0;
   if (ty == "i32") {
      ct = catalog::Type::int32();
      at = arrow::int32();
   } else if (ty == "i64") {
      ct = catalog::Type::int64();
      at = arrow::int64();
   } else if (ty == "f64") {
      ct = catalog::Type::f64();
      at = arrow::float64();
   } else if (ty == "bool") {
      ct = catalog::Type::boolean();
      at = arrow::boolean();
   } else if (ty == "date") {
      ct = catalog::Type(catalog::LogicalTypeId::DATE, std::make_shared<catalog::DateTypeInfo>(catalog::DateTypeInfo::DateUnit::DAY));
      at = arrow::date32();
   } else if (ty == "string") {
      ct = catalog::Type::stringType();
      at = arrow::utf8();
   } else if (sscanf(ty.c_str(), "decimal(%d,%d)", &p, &s) == 2) {
      ct = catalog::Type::decimal(p, s);
      at = arrow::decimal128(p, s);
   } else if (sscanf(ty.c_str(), "char(%d)", &p) == 1) {
      ct = catalog::Type::charType(p);
      at = p == 1 ? arrow::fixed_size_binary(4) : arrow::utf8();
   } else {
      return false;
   }
   return true;
}

/// Rows [off, off + len) of a device result column as an Arrow array over the result's buffers (no copy).
std::shared_ptr<arrow::Array> deviceArray(const dbqc_column& col, const std::shared_ptr<arrow::DataType>& type, int64_t off, int64_t len) {
   std::vector<std::shared_ptr<arrow::Buffer>> bufs;
   bufs.push_back(col.validity ? std::make_shared<arrow::Buffer>(col.validity + off / 8, (len + 7) / 8) : nullptr);
   const auto* data = static_cast<const uint8_t*>(col.data);
   if (col.offsets) {
      bufs.push_back(std::make_shared<arrow::Buffer>(reinterpret_cast<const uint8_t*>(col.offsets + off), (len + 1) * 4));
      bufs.push_back(std::make_shared<arrow::Buffer>(data, col.data_bytes));
   } else if (type->id() == arrow::Type::BOOL) {
      bufs.push_back(std::make_shared<arrow::Buffer>(data + off / 8, (len + 7) / 8));
   } else {
      bufs.push_back(std::make_shared<arrow::Buffer>(data + off * col.byte_width, len * col.byte_width));
   }
   auto arr = arrow::MakeArray(arrow::ArrayData::Make(type, len, std::move(bufs), col.validity ? arrow::kUnknownNullCount : 0, 0));
   if (col.validity) (void) arr->null_count();
   return arr;
}

// LingoDB's result printer (src/execution/ResultProcessor.cpp of the pinned revision, verbatim), so that a result
// that comes straight from the device prints exactly like one that went through LingoDB's pipeline.
unsigned char hexval(unsigned char c) {
   if ('0' <= c && c <= '9')
      return c - '0';
   else if ('a' <= c && c <= 'f')
      return c - 'a' + 10;
   else if ('A' <= c && c <= 'F')
      return c - 'A' + 10;
   else
      abort();
}

void printArrowTable(const std::shared_ptr<arrow::Table>& table) {
   // Do not output anything for insert or copy statements
   if (table->columns().empty()) {
      std::cout << "Statement executed successfully." << std::endl;
      return;
   }

   std::vector<std::string> columnReps;
   std::vector<size_t> positions;
   arrow::PrettyPrintOptions options;
   options.indent_size = 0;
   options.window = 100;
   options.element_size_limit = 10000;
   std::cout << "|";
   std::string rowSep = "-";
   std::vector<bool> convertHex;
   for (auto c : table->columns()) {
      std::cout << std::setw(30) << table->schema()->field(positions.size())->name() << "  |";
      convertHex.push_back(table->schema()->field(positions.size())->type()->id() == arrow::Type::FIXED_SIZE_BINARY);
      rowSep += std::string(33, '-');
      std::string str;
      arrow::PrettyPrint(*c.get(), options, &str); //NOLINT (clang-diagnostic-unused-result)
      columnReps.push_back(str);
      positions.push_back(0);
   }
   std::cout << std::endl
             << rowSep << std::endl;
   bool cont = true;
   while (cont) {
      cont = false;
      bool skipNL = false;
      for (size_t column = 0; column < columnReps.size(); column++) {
         char32_t currChar = U'\0';
         uint8_t currCharSize = 0;

         bool first = true;
         std::stringstream out;
         while (positions[column] < columnReps[column].size()) {
            cont = true;
            char curr = columnReps[column][positions[column]];
            char next = columnReps[column][positions[column] + 1];
            positions[column]++;
            if (first && (curr == '[' || curr == ']' || curr == ',')) {
               continue;
            }
            if (curr == ',' && next == '\n') {
               continue;
            }
            if (curr == '\n') {
               break;
            } else {
               first = false;
               if (convertHex[column] && isxdigit(curr)) {
                  if (currCharSize % 2 == 0)
                     currChar |= hexval(curr) << (currCharSize++ * 4 + 4);
                  else
                     currChar |= hexval(curr) << (currCharSize++ * 4 - 4);
               } else if ((curr & (1 << 7)) == (1 << 7)) {
                  const auto extendedCurr = static_cast<char32_t>(curr) & 0xFF;
                  currChar |= static_cast<char32_t>(extendedCurr << (currCharSize * 4));
                  currCharSize += 2;
               } else {
                  if (currChar != U'\0') {
                     for (size_t i = 0; i < currCharSize / 2; i++) {
                        const char slice = reinterpret_cast<char*>(&currChar)[i];
                        if (slice != 0) {
                           out << slice;
                        }
                     }
                     currChar = U'\0';
                     currCharSize = 0;
                  }
                  out << curr;
               }
            }
         }
         if (currChar != U'\0') {
            for (size_t i = 0; i < currCharSize / 2; i++) {
               const char slice = reinterpret_cast<char*>(&currChar)[i];
               if (slice != 0) {
                  out << slice;
               }
            }
         }
         if (first) {
            skipNL = true;
         } else {
            if (column == 0) {
               std::cout << "|";
            }
            std::cout << std::setw(30) << out.str() << "  |";
         }
      }
      if (!skipNL) {
         std::cout << "\n";
      }
   }
}


/// The device's table of a `final` root as the query result: the result columns in order, under their result names.
std::shared_ptr<arrow::Table> finalTable(const dbqc_table* t, const llvm::json::Object& root, std::string& err) {
   auto* fin = root.getObject("final");
   auto* output = root.getArray("output");
   auto* cols = fin ? fin->getArray("cols") : nullptr;
   auto* names = fin ? fin->getArray("names") : nullptr;
   if (!output || !cols || !names || cols->size() != names->size()) {
      err = "malformed final root";
      return nullptr;
   }
   arrow::FieldVector fields;
   arrow::ArrayVector arrays;
   for (size_t i = 0; i < cols->size(); i++) {
      std::string key = (*cols)[i].getAsString().value_or("").str(), arrowName;
      for (auto& o : *output)
         if (auto* oo = o.getAsObject(); oo && oo->getString("col").value_or("") == key) arrowName = oo->getString("name").value_or("").str();
      const dbqc_column* col = nullptr;
      for (int c = 0; c < t->ncols; c++)
         if (arrowName == t->cols[c].name) col = &t->cols[c];
      lingodb::catalog::Type ct = lingodb::catalog::Type::int32();
      std::shared_ptr<arrow::DataType> at;
      if (!col || !deviceType(col->type, ct, at)) {
         err = "result column " + key + " is not in the device table";
         return nullptr;
      }
      fields.push_back(arrow::field((*names)[i].getAsString().value_or("").str(), at));
      arrays.push_back(deviceArray(*col, at, 0, t->rows));
   }
   return arrow::Table::Make(arrow::schema(fields), arrays, t->rows);
}

/// Registers every result table of the device as an in-memory catalog table whose Arrow arrays point into the
/// result's page-locked buffers (no copy; batches of 2^20 rows because LingoDB shares one all-valid bitmap of that
/// size between columns without NULLs).
bool registerDeviceTables(lingodb::runtime::Session& session, const dbqc_result* res, std::vector<lingodb::catalog::CreateTableDef>& defs,
                          int64_t& rows, std::string& err) {
   using namespace lingodb;
   auto cat = session.getCatalog();
   const int64_t chunk = int64_t(1) << 20;
   for (int ti = 0; ti < dbqc_result_num_tables(res); ti++) {
      const dbqc_table* t = dbqc_result_table(res, ti);
      catalog::CreateTableDef def;
      def.name = t->name;
      arrow::FieldVector fields;
      std::vector<std::shared_ptr<arrow::DataType>> types;
      for (int c = 0; c < t->ncols; c++) {
         catalog::Type ct = catalog::Type::int32();
         std::shared_ptr<arrow::DataType> at;
         if (!deviceType(t->cols[c].type, ct, at)) {
            err = std::string("device result column ") + t->cols[c].name + " has type " + t->cols[c].type + ", which has no hand-off";
            return false;
         }
         def.columns.emplace_back(t->cols[c].name, ct, t->cols[c].nullable != 0);
         fields.push_back(arrow::field(t->cols[c].name, at));
         types.push_back(at);
      }
      auto schema = arrow::schema(fields);
      std::vector<std::shared_ptr<arrow::RecordBatch>> batches;
      for (int64_t off = 0; off < t->rows; off += chunk) {
         int64_t len = std::min(chunk, t->rows - off);
         arrow::ArrayVector arrays;
         for (int c = 0; c < t->ncols; c++) arrays.push_back(deviceArray(t->cols[c], types[c], off, len));
         batches.push_back(arrow::RecordBatch::Make(schema, len, arrays));
      }
      auto entry = catalog::LingoDBTableCatalogEntry::createFromCreateTable(def);
      cat->insertEntry(entry, /*replace=*/true);
      entry->setShouldPersist(false);
      // registration only: the remainder plan is already optimized, so LingoDB's per-value column statistics
      // (HyperLogLog) and sample are not needed (DBQ_HANDOFF_STATS=1 computes them, for the ablation)
      static const bool withStats = getenv("DBQ_HANDOFF_STATS") != nullptr;
      if (!batches.empty()) {
         if (withStats) entry->getTableStorage().append(batches);
         else static_cast<runtime::LingoDBTable&>(entry->getTableStorage()).appendWithoutStatistics(batches);
      }
      rows += t->rows;
      defs.push_back(def);
   }
   return true;
}
#endif

#ifdef DBQ_CUDA
/// A CPU-side input of a device subtree: the input query (a dbq module) runs in LingoDB and its result table is
/// handed to the device engine as the external table `name`.
bool runDeviceInput(lingodb::runtime::Session& session, dbqc_engine* engine, const llvm::json::Object& input, PlanStats& st) {
   using namespace lingodb;
   std::string name = input.getString("table").value_or("").str();
   std::string relalgText;
   {
      mlir::MLIRContext context;
      execution::initializeContext(context, /*includeLLVM=*/false);
      context.getOrLoadDialect<lingodb::compiler::dialect::dbq::DBQDialect>();
      auto module = mlir::parseSourceString<mlir::ModuleOp>(input.getString("module").value_or(""), &context);
      if (!module) {
         st.error = "cannot parse the input query of " + name;
         return false;
      }
      mlir::PassManager pm(&context);
      pm.addPass(lingodb::compiler::dialect::dbq::createDBQToRelAlgPass());
      if (mlir::failed(pm.run(*module))) {
         st.error = "dbq-to-relalg failed on the input query of " + name;
         return false;
      }
      llvm::raw_string_ostream os(relalgText);
      module->print(os);
   }
   auto config = execution::createQueryExecutionConfig(execution::getExecutionMode(), /*sqlInput=*/false);
   config->queryOptimizer = {};
   std::unordered_map<std::string, double> timing;
   config->timingProcessor = std::make_unique<TimingCollector>(nullptr, timing);
   std::shared_ptr<arrow::Table> table;
   config->resultProcessor = execution::createTableRetriever(table);
   auto executer = execution::QueryExecuter::createDefaultExecuter(std::move(config), session);
   executer->setExitOnError(false);
   std::shared_ptr<execution::Error> error = executer->getError();
   executer->fromData(relalgText);
   scheduler::awaitEntryTask(std::make_unique<execution::QueryExecutionTask>(std::move(executer)));
   if ((error && *error) || !table) {
      st.error = "input query of " + name + " failed: " + (error ? error->getMessage() : std::string("no result"));
      return false;
   }
   st.inputMs += timing.count("executionTime") ? timing["executionTime"] : 0.0;
   double t0 = nowMs();
   auto combined = table->CombineChunks();
   if (!combined.ok()) {
      st.error = "input query of " + name + ": " + combined.status().ToString();
      return false;
   }
   table = *combined;
   auto* cols = input.getArray("columns");
   std::vector<dbqc_column> ccols;
   std::vector<std::string> names, types;
   if (cols) {
      names.reserve(cols->size());
      types.reserve(cols->size());
   }
   for (size_t i = 0; cols && i < cols->size(); i++) {
      auto* co = (*cols)[i].getAsObject();
      names.push_back(co->getString("name").value_or("").str());
      types.push_back(co->getString("type").value_or("").str());
      auto chunked = table->GetColumnByName(names.back());
      if (!chunked) {
         st.error = "input query of " + name + " returned no column " + names.back();
         return false;
      }
      dbqc_column c{};
      c.name = names.back().c_str();
      c.type = types.back().c_str();
      c.nullable = co->getBoolean("nullable").value_or(false);
      c.rows = table->num_rows();
      if (chunked->num_chunks() > 0 && table->num_rows() > 0) {
         auto data = chunked->chunk(0)->data();
         if (data->offset != 0) {
            st.error = "input query of " + name + ": sliced result array";
            return false;
         }
         c.null_count = data->GetNullCount();
         c.validity = data->buffers[0] ? data->buffers[0]->data() : nullptr;
         if (data->type->id() == arrow::Type::STRING) {
            c.offsets = reinterpret_cast<const int32_t*>(data->buffers[1]->data());
            c.data = data->buffers[2] ? data->buffers[2]->data() : reinterpret_cast<const uint8_t*>("");
         } else {
            c.data = data->buffers[1]->data();
            c.byte_width = data->type->id() == arrow::Type::BOOL ? 0 : static_cast<int32_t>(data->type->byte_width());
         }
      }
      ccols.push_back(c);
   }
   dbqc_table ct{name.c_str(), table->num_rows(), static_cast<int32_t>(ccols.size()), ccols.data()};
   int rc = dbqc_set_input(engine, &ct);
   if (rc != 0) {
      st.error = std::string("device: ") + dbqc_input_error(engine);
      st.unsupported = rc == 1;
      return false;
   }
   st.inputMs += nowMs() - t0;
   st.inputRows += table->num_rows();
   return true;
}
#endif

/// One plan: parse, cut and run the `device = "gpu"` subtrees (if any), lower the rest to relalg and execute it with
/// LingoDB's stock pipeline (relalg optimizer disabled). Returns 0 on success.
int executePlan(lingodb::runtime::Session& session, const std::string& inputFileName, const PlanOptions& opt, DeviceState& dev, PlanStats& st) {
   using namespace lingodb;
   double tStart = nowMs();
   std::string relalgText, devicePlans;
   std::vector<TrackedOp> trackedOps;
   {
      mlir::MLIRContext context;
      execution::initializeContext(context, /*includeLLVM=*/false);
      context.getOrLoadDialect<lingodb::compiler::dialect::dbq::DBQDialect>();
      auto module = mlir::parseSourceFile<mlir::ModuleOp>(inputFileName, &context);
      if (!module) {
         st.ok = false;
         st.error = "failed to parse " + inputFileName;
         return 1;
      }
      bool hasDevice = false;
      module->walk([&](mlir::Operation* op) {
         if (auto a = op->getAttrOfType<mlir::StringAttr>("device"))
            if (a.getValue() == "gpu") hasDevice = true;
      });
      if (hasDevice) {
         mlir::PassManager pm(&context);
         pm.addPass(lingodb::compiler::dialect::dbq::createDeviceCutPass(&devicePlans));
         if (mlir::failed(pm.run(*module))) {
            st.ok = false;
            st.error = "dbq-device-cut failed";
            return 1;
         }
      }
      if (lingodb::compiler::dialect::dbq::containsDBQ(*module)) {
         if (!opt.trackPath.empty()) trackedOps = assignTrackIds(*module);
         mlir::PassManager pm(&context);
         pm.addPass(lingodb::compiler::dialect::dbq::createDBQToRelAlgPass());
         if (mlir::failed(pm.run(*module))) {
            st.ok = false;
            st.error = "dbq-to-relalg failed";
            return 1;
         }
         if (!opt.trackPath.empty()) insertTrackTuples(*module);
      } else if (!opt.trackPath.empty()) {
         st.ok = false;
         st.error = "--track needs a dbq module";
         return 1;
      }
      llvm::raw_string_ostream os(relalgText);
      module->print(os);
   }

   // --- device subtrees ---
   std::vector<catalog::CreateTableDef> deviceDefs;
#ifdef DBQ_CUDA
   std::vector<dbqc_result*> deviceResults;
   auto freeDeviceResults = [&]() {
      // the catalog must not keep arrays that point into the results' buffers
      for (auto& def : deviceDefs) {
         auto entry = catalog::LingoDBTableCatalogEntry::createFromCreateTable(def);
         session.getCatalog()->insertEntry(entry, /*replace=*/true);
         entry->setShouldPersist(false);
      }
      for (auto* r : deviceResults) dbqc_result_free(r);
      deviceResults.clear();
   };
#endif
   if (!devicePlans.empty()) {
#ifdef DBQ_CUDA
      if (!dev.engine) {
         char err[2048] = {0};
         llvm::json::Object o{{"cache_dir", dev.cacheDir}, {"kernel_cache", dev.kernelCache}, {"vram_budget_mb", dev.budgetMb}};
         std::string optsText = llvm::formatv("{0}", llvm::json::Value(std::move(o))).str();
         dev.engine = dbqc_open(optsText.c_str(), err, sizeof(err));
         if (!dev.engine) {
            st.ok = false;
            st.error = std::string("device engine: ") + err;
            return 1;
         }
      }
      auto parsedPlans = llvm::json::parse(devicePlans);
      if (!parsedPlans || !parsedPlans->getAsObject() || !parsedPlans->getAsObject()->getArray("roots")) {
         if (!parsedPlans) llvm::consumeError(parsedPlans.takeError());
         st.ok = false;
         st.error = "malformed device plans";
         return 1;
      }
      const llvm::json::Object& po = *parsedPlans->getAsObject();
      const llvm::json::Array& roots = *po.getArray("roots");
      const llvm::json::Array* inputs = po.getArray("inputs");
      bool staged = inputs && !inputs->empty();
      session.getCatalog()->setShouldPersist(false);
      auto fail = [&](int rc) {
         st.ok = false;
         dbqc_clear_inputs(dev.engine);
         freeDeviceResults();
         return rc;
      };
      // Without CPU-side inputs all device subtrees run in one call. With inputs the subtrees run in order: the
      // input queries of a subtree may scan the results of earlier subtrees (device -> CPU -> device).
      size_t nCalls = staged ? roots.size() : 1;
      const llvm::json::Object* finalRoot = nullptr;
      const dbqc_table* finalTableC = nullptr;
      std::vector<std::string> deviceStatsParts;
      for (size_t call = 0; call < nCalls; call++) {
         std::string callOpts = opt.deviceOpts;
         if (staged) {
            for (auto& in : *inputs) {
               auto* io = in.getAsObject();
               if (!io || io->getInteger("root").value_or(-1) != static_cast<int64_t>(call)) continue;
               if (!runDeviceInput(session, dev.engine, *io, st)) return fail(st.unsupported ? 2 : 1);
            }
            auto optsParsed = llvm::json::parse(opt.deviceOpts.empty() ? "{}" : opt.deviceOpts);
            llvm::json::Object oo;
            if (optsParsed && optsParsed->getAsObject()) oo = *optsParsed->getAsObject();
            else if (!optsParsed) llvm::consumeError(optsParsed.takeError());
            oo["root"] = static_cast<int64_t>(call);
            callOpts = llvm::formatv("{0}", llvm::json::Value(std::move(oo))).str();
         }
         double t0 = nowMs();
         dbqc_result* res = dbqc_execute(dev.engine, devicePlans.c_str(), callOpts.c_str());
         st.deviceMs += nowMs() - t0;
         dbqc_clear_inputs(dev.engine);
         deviceResults.push_back(res);
         deviceStatsParts.push_back(dbqc_result_stats(res));
         if (!dbqc_result_ok(res)) {
            st.unsupported = dbqc_result_unsupported(res);
            st.error = std::string("device: ") + dbqc_result_error(res);
            st.deviceStats = deviceStatsParts.back();
            return fail(2);
         }
         // a root that feeds the query result directly is not handed to LingoDB (see below)
         size_t firstRoot = staged ? call : 0;
         bool registerAll = true;
         for (int ti = 0; ti < dbqc_result_num_tables(res); ti++) {
            auto* ro = roots[firstRoot + static_cast<size_t>(ti)].getAsObject();
            if (ro && ro->getObject("final") && opt.direct && !getenv("DBQ_NO_DIRECT_RESULT")) {
               finalRoot = ro;
               finalTableC = dbqc_result_table(res, ti);
               registerAll = dbqc_result_num_tables(res) == 1 ? false : registerAll;
            }
         }
         if (registerAll || dbqc_result_num_tables(res) > 1) {
            double t1 = nowMs();
            if (!registerDeviceTables(session, res, deviceDefs, st.handoffRows, st.error)) return fail(1);
            st.handoffMs += nowMs() - t1;
         }
      }
      if (deviceStatsParts.size() == 1) {
         st.deviceStats = deviceStatsParts[0];
      } else { // staged: the statistics of every call
         st.deviceStats = "{\"calls\": [";
         for (size_t i = 0; i < deviceStatsParts.size(); i++) st.deviceStats += (i ? ", " : "") + deviceStatsParts[i];
         st.deviceStats += "]}";
      }
      // the plan ends on the device: its table is the result (in the device's row order; LingoDB would scan a
      // hand-off table in parallel and lose an ORDER BY)
      if (finalRoot) {
         double t1 = nowMs();
         auto table = finalTable(finalTableC, *finalRoot, st.error);
         if (!table) return fail(1);
         st.resultRows = table->num_rows();
         st.handoffRows += table->num_rows();
         st.handoffMs += nowMs() - t1;
         if (opt.print) printArrowTable(table);
         if (!opt.resultArrow.empty()) {
            if (auto out = arrow::io::FileOutputStream::Open(opt.resultArrow); out.ok())
               if (auto writer = arrow::ipc::MakeFileWriter(*out, table->schema()); writer.ok()) {
                  (void) (*writer)->WriteTable(*table);
                  (void) (*writer)->Close();
                  (void) (*out)->Close();
               }
         }
         table.reset();
         freeDeviceResults();
         st.timing["executionTime"] = 0.0;
         st.timing["total"] = 0.0;
         std::cout << "\n\n" << std::setw(20) << "name" << std::setw(19) << "executionTime" << std::setw(19) << "total" << "\n"
                   << std::setw(20) << "device" << std::setw(19) << 0.0 << std::setw(19) << 0.0 << std::endl;
         st.wallMs = nowMs() - tStart;
         return 0;
      }
#else
      st.ok = false;
      st.error = "the plan has device = \"gpu\" operators but dbq-run was built without libdbq_cuda";
      return 1;
#endif
   }

   // --- stock LingoDB execution, optimizer disabled ---
   execution::ExecutionMode runMode = execution::getExecutionMode();
   auto queryExecutionConfig = execution::createQueryExecutionConfig(runMode, /*sqlInput=*/false);
   queryExecutionConfig->queryOptimizer = {};
   queryExecutionConfig->timingProcessor = std::make_unique<TimingCollector>(std::make_unique<execution::TimingPrinter>(inputFileName), st.timing);
   if (!opt.print) queryExecutionConfig->resultProcessor = {};
   queryExecutionConfig->resultProcessor = std::make_unique<ResultTap>(std::move(queryExecutionConfig->resultProcessor), opt.resultArrow, st.resultRows);
   auto counts = std::make_shared<std::unordered_map<uint32_t, int64_t>>();
   if (!opt.trackPath.empty()) {
      queryExecutionConfig->resultProcessor = std::make_unique<TrackingResultProcessor>(
         std::move(queryExecutionConfig->resultProcessor), opt.trackPath, std::move(trackedOps), counts);
   }
   if (!registerExternTables(session, opt.externs)) {
      st.ok = false;
      st.error = "--extern failed";
      return 1;
   }
   auto executer = execution::QueryExecuter::createDefaultExecuter(std::move(queryExecutionConfig), session);
   executer->setExitOnError(opt.exitOnError);
   std::shared_ptr<execution::Error> error = executer->getError();
   executer->fromData(relalgText);
   scheduler::awaitEntryTask(std::make_unique<execution::QueryExecutionTask>(std::move(executer)));
   if (error && *error) {
      st.ok = false;
      st.error = error->getMessage();
   }
#ifdef DBQ_CUDA
   freeDeviceResults();
#endif
   st.wallMs = nowMs() - tStart;
   if (!st.ok) return 1;
   if (!opt.annotatePath.empty()) {
      if (counts->empty()) {
         st.ok = false;
         st.error = "no tuple counts recorded, not annotating";
         return 1;
      }
      if (annotateActuals(inputFileName, opt.annotatePath, *counts)) {
         st.ok = false;
         st.error = "--annotate failed";
         return 1;
      }
   }
   return 0;
}

llvm::json::Object statsJson(const PlanStats& st) {
   llvm::json::Object o{{"ok", st.ok}, {"wall_ms", st.wallMs}, {"device_ms", st.deviceMs}, {"handoff_ms", st.handoffMs}, {"handoff_rows", st.handoffRows}, {"result_rows", st.resultRows},
                        {"input_ms", st.inputMs}, {"input_rows", st.inputRows}};
   if (!st.ok) {
      o["error"] = st.error;
      o["unsupported"] = st.unsupported;
   }
   llvm::json::Object timing;
   for (auto& [k, v] : st.timing) timing[k] = v;
   o["timing"] = std::move(timing);
   if (!st.deviceStats.empty()) {
      if (auto parsed = llvm::json::parse(st.deviceStats)) o["device"] = std::move(*parsed);
      else llvm::consumeError(parsed.takeError());
   }
   return o;
}

/// dbq-run --serve <database-dir>: one request per line on stdin, {"id": .., "plan": "<file>", "track": "<file>",
/// "annotate": "<file>", "result_arrow": "<file>", "device_opts": {..}, "print": true}; the session, the catalog and
/// the device engine (resident columns, compiled kernels) stay warm between requests. Every request answers with the
/// usual output (result table, timing line) followed by one line `@@DBQ-END <json>`. {"op": "quit"} ends the server.
int serve(const std::string& directory, DeviceState& dev) {
   using namespace lingodb;
   lingodb::compiler::support::eval::init();
   auto scheduler = scheduler::startScheduler();
   auto session = runtime::Session::createSession(directory, /*eagerLoading=*/false);
   session->getCatalog()->setShouldPersist(false);
   std::cout << "@@DBQ-READY " << llvm::formatv("{0}", llvm::json::Value(llvm::json::Object{{"workers", static_cast<int64_t>(scheduler::getNumWorkers())}, {"database", directory}})).str() << std::endl;
   std::string line;
   while (std::getline(std::cin, line)) {
      if (line.empty()) continue;
      auto parsed = llvm::json::parse(line);
      llvm::json::Object reply;
      if (!parsed || !parsed->getAsObject()) {
         if (!parsed) llvm::consumeError(parsed.takeError());
         reply = llvm::json::Object{{"ok", false}, {"error", "request is not a JSON object"}};
      } else {
         auto& req = *parsed->getAsObject();
         if (req.getString("op").value_or("") == "quit") break;
         if (req.getString("op").value_or("") == "device_stats") {
#ifdef DBQ_CUDA
            if (dev.engine) {
               if (auto ds = llvm::json::parse(dbqc_engine_stats(dev.engine))) reply["device"] = std::move(*ds);
               else llvm::consumeError(ds.takeError());
            }
#endif
            reply["ok"] = true;
         } else {
            PlanOptions opt;
            opt.exitOnError = false;
            opt.trackPath = req.getString("track").value_or("").str();
            opt.annotatePath = req.getString("annotate").value_or("").str();
            opt.resultArrow = req.getString("result_arrow").value_or("").str();
            opt.print = req.getBoolean("print").value_or(true);
            opt.direct = req.getBoolean("direct").value_or(true);
            if (auto* d = req.get("device_opts")) opt.deviceOpts = llvm::formatv("{0}", *d).str();
            PlanStats st;
            std::string plan = req.getString("plan").value_or("").str();
            if (plan.empty()) {
               st.ok = false;
               st.error = "request without a plan file";
            } else {
               executePlan(*session, plan, opt, dev, st);
            }
            reply = statsJson(st);
         }
         if (auto* id = req.get("id")) reply["id"] = *id;
      }
      std::cout.flush();
      fflush(stdout);
      std::cout << "\n@@DBQ-END " << llvm::formatv("{0}", llvm::json::Value(std::move(reply))).str() << std::endl;
   }
#ifdef DBQ_CUDA
   if (dev.engine) dbqc_close(dev.engine);
#endif
   return 0;
}
} // namespace

int main(int argc, char** argv) {
   using namespace lingodb;
   std::vector<std::string> positional;
   std::string planOut;
   PlanOptions popt;
   DeviceState dev;
   bool sqlInput = false, oracle = false, serveMode = false, deviceStats = false, indexesMode = false;
   lingodb::compiler::dialect::dbq::OracleOptions oracleOpts;
   for (int i = 1; i < argc; i++) {
      std::string a = argv[i];
      if (a == "--track" && i + 1 < argc) {
         popt.trackPath = argv[++i];
      } else if (a == "--annotate" && i + 1 < argc) {
         popt.annotatePath = argv[++i];
      } else if (a == "--sql") {
         sqlInput = true;
      } else if (a == "--serve") {
         serveMode = true;
      } else if (a == "--indexes") {
         indexesMode = true;
      } else if (a == "--devcache" && i + 1 < argc) {
         dev.cacheDir = argv[++i];
      } else if (a == "--kernel-cache" && i + 1 < argc) {
         dev.kernelCache = argv[++i];
      } else if (a == "--vram-budget-mb" && i + 1 < argc) {
         dev.budgetMb = std::stod(argv[++i]);
      } else if (a == "--device-opts" && i + 1 < argc) {
         popt.deviceOpts = argv[++i];
      } else if (a == "--device-stats") {
         deviceStats = true;
      } else if (a == "--result-arrow" && i + 1 < argc) {
         popt.resultArrow = argv[++i];
      } else if (a == "--oracle" && i + 1 < argc) {
         oracle = true;
         oracleOpts.truthPath = argv[++i];
      } else if (a == "--oracle-level" && i + 1 < argc) {
         oracle = true;
         oracleOpts.level = std::stoi(argv[++i]);
      } else if (a == "--max-subgraphs" && i + 1 < argc) {
         oracleOpts.maxSubgraphs = std::stoul(argv[++i]);
      } else if (a == "--lingodb-join-order") {
         oracle = true;
         oracleOpts.lingodbPass = true;
      } else if (a == "--plan-out" && i + 1 < argc) {
         oracle = true;
         planOut = argv[++i];
      } else if (a == "--extern" && i + 1 < argc) {
         std::string spec = argv[++i];
         auto eq = spec.find('=');
         if (eq == std::string::npos) {
            std::cerr << "dbq-run: --extern expects name=file.arrow" << std::endl;
            return 1;
         }
         popt.externs.emplace_back(spec.substr(0, eq), spec.substr(eq + 1));
      } else {
         positional.push_back(a);
      }
   }
   if (indexesMode && !positional.empty()) {
      // the catalog's indexes of the named tables as JSON {table: {index: [key columns]}}: what relalg-to-dbq
      // declares on dbq.table, for plans that were lifted before it did (proto/ldb.py table_indexes)
      auto scheduler = scheduler::startScheduler();
      llvm::json::Object out;
      {
         auto session = runtime::Session::createSession(positional[0], /*eagerLoading=*/false);
         session->getCatalog()->setShouldPersist(false);
         for (size_t k = 1; k < positional.size(); ++k) {
            llvm::json::Object idx;
            if (auto entry = session->getCatalog()->getTypedEntry<lingodb::catalog::TableCatalogEntry>(positional[k])) {
               for (auto& [name, columns] : entry.value()->getIndices()) {
                  llvm::json::Array cols;
                  for (auto& c : columns) cols.push_back(c);
                  idx[name] = std::move(cols);
               }
            }
            out[positional[k]] = std::move(idx);
         }
      }
      std::cout << llvm::formatv("{0}", llvm::json::Value(std::move(out))).str() << std::endl;
      return 0;
   }
   if (positional.size() < (serveMode ? 1u : 2u)) {
      std::cerr << "USAGE: dbq-run <query.mlir> <database-dir> [--track <counts.json>] [--annotate <out.mlir>] [--extern <name>=<file.arrow>]...\n"
                << "               [--devcache <dir>] [--kernel-cache <dir>] [--vram-budget-mb N] [--device-opts <json>] [--device-stats] [--result-arrow <file>]\n"
                << "       dbq-run --serve <database-dir> [--devcache <dir>] [--kernel-cache <dir>] [--vram-budget-mb N]\n"
                << "       dbq-run --sql <query.sql> <database-dir> [--oracle <truth.json> --oracle-level N] [--max-subgraphs N] [--lingodb-join-order] [--plan-out <plan.mlir>]\n"
                << "       dbq-run --indexes <database-dir> <table>..." << std::endl;
      return 1;
   }
   if (oracle && !sqlInput) {
      std::cerr << "dbq-run: --oracle/--plan-out need --sql" << std::endl;
      return 1;
   }
   if (sqlInput) {
      // --- oracle mode: SQL in, LingoDB frontend, oracle optimizer, stock execution ---
      lingodb::compiler::support::eval::init();
      execution::ExecutionMode runMode = execution::getExecutionMode();
      auto queryExecutionConfig = execution::createQueryExecutionConfig(runMode, /*sqlInput=*/true);
      if (oracle) queryExecutionConfig->queryOptimizer = std::make_unique<OracleQueryOptimizer>(oracleOpts, planOut);
      queryExecutionConfig->timingProcessor = std::make_unique<execution::TimingPrinter>(positional[0]);
      auto scheduler = scheduler::startScheduler();
      auto session = runtime::Session::createSession(positional[1], /*eagerLoading=*/false);
      auto executer = execution::QueryExecuter::createDefaultExecuter(std::move(queryExecutionConfig), *session);
      executer->fromFile(positional[0]);
      scheduler::awaitEntryTask(std::make_unique<execution::QueryExecutionTask>(std::move(executer)));
      return 0;
   }
   std::string directory = serveMode ? positional[0] : positional[1];
   // device cache of the database: <data>/devcache/<database dir name> (proto/device/store.py, pack.py)
   if (dev.cacheDir.empty()) {
      std::string d = directory;
      while (d.size() > 1 && d.back() == '/') d.pop_back();
      auto slash = d.find_last_of('/');
      std::string parent = slash == std::string::npos ? "." : d.substr(0, slash);
      dev.cacheDir = parent + "/devcache/" + (slash == std::string::npos ? d : d.substr(slash + 1));
   }
   if (dev.kernelCache.empty()) {
      if (const char* kc = getenv("DBQ_KERNEL_CACHE")) dev.kernelCache = kc;
   }
   if (serveMode) return serve(directory, dev);
   if (!popt.annotatePath.empty() && popt.trackPath.empty()) {
      std::cerr << "dbq-run: --annotate needs --track" << std::endl;
      return 1;
   }
   lingodb::compiler::support::eval::init();
   auto scheduler = scheduler::startScheduler();
   auto session = runtime::Session::createSession(directory, /*eagerLoading=*/false);
   PlanStats st;
   int rc = executePlan(*session, positional[0], popt, dev, st);
   if (!st.ok) std::cerr << "dbq-run: " << st.error << std::endl;
   if (deviceStats) std::cerr << "dbq-run: " << llvm::formatv("{0}", llvm::json::Value(statsJson(st))).str() << std::endl;
#ifdef DBQ_CUDA
   if (dev.engine) dbqc_close(dev.engine);
#endif
   return rc;
}
