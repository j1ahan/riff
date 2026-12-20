#include "dbq/IR/DBQOps.h"

#include "lingodb/compiler/Dialect/DB/IR/DBOps.h"
#include "lingodb/compiler/Dialect/RelAlg/IR/RelAlgOps.h"
#include "lingodb/compiler/Dialect/TupleStream/TupleStreamOps.h"
#include "lingodb/utility/Serialization.h"

#include "llvm/ADT/DenseSet.h"
#include "llvm/ADT/SmallVector.h"
#include "mlir/IR/DialectImplementation.h"
#include <unordered_map>
#include "mlir/IR/OpImplementation.h"

using namespace mlir;

// ---- Property plumbing for DatasourceRestrictionProperty (mirrors RelAlgOps.cpp) ----
namespace llvm {
static hash_code hash_value(const lingodb::runtime::DatasourceRestrictionProperty& datasource) { // NOLINT
   return datasource.hash();
}
} // namespace llvm
namespace {
using namespace lingodb::compiler::dialect;

mlir::Attribute convertToAttribute(MLIRContext* ctx, lingodb::runtime::DatasourceRestrictionProperty datasource) {
   return mlir::StringAttr::get(ctx, lingodb::utility::serializeToHexString(datasource));
}
mlir::LogicalResult convertFromAttribute(lingodb::runtime::DatasourceRestrictionProperty& datasource, mlir::Attribute attr,
                                         std::function<mlir::InFlightDiagnostic()> emitError) {
   if (auto stringAttr = mlir::cast_or_null<mlir::StringAttr>(attr)) {
      datasource = lingodb::utility::deserializeFromHexString<lingodb::runtime::DatasourceRestrictionProperty>(stringAttr.getValue().str());
      return mlir::success();
   }
   return mlir::failure();
}
void writeToMlirBytecode(mlir::DialectBytecodeWriter&, const lingodb::runtime::DatasourceRestrictionProperty&) {}
mlir::LogicalResult readFromMlirBytecode(mlir::DialectBytecodeReader&, const lingodb::runtime::DatasourceRestrictionProperty&) {
   return mlir::failure();
}

} // namespace

std::string dbq::describeFilter(const lingodb::runtime::FilterDescription& f, bool legacy) {
   static const char* opNames[] = {"==", "!=", "<", "<=", ">", ">=", "not null", "in"};
   auto one = [](const std::variant<std::string, int64_t, double>& v) {
      if (std::holds_alternative<std::string>(v)) return "'" + std::get<std::string>(v) + "'";
      if (std::holds_alternative<int64_t>(v)) return std::to_string(std::get<int64_t>(v));
      return std::to_string(std::get<double>(v));
   };
   std::string s = f.columnName + " " + opNames[static_cast<int>(f.op)];
   if (f.op == lingodb::runtime::FilterOp::NOTNULL) return legacy ? s + " 0" : s;   // the old lift printed the unused value
   if (f.op != lingodb::runtime::FilterOp::IN || legacy) return s + " " + one(f.value);
   std::vector<std::string> vals;
   std::visit([&](auto& vec) { for (auto& x : vec) vals.push_back(one(x)); }, f.values);
   s += " (";
   for (size_t i = 0; i < vals.size(); ++i) s += (i ? ", " : "") + vals[i];
   return s + ")";
}

namespace {
// ---- custom assembly helpers (same syntax as relalg so regions/columns look identical) ----
tuples::ColumnManager& getColumnManager(::mlir::OpAsmParser& parser) {
   return parser.getBuilder().getContext()->getLoadedDialect<tuples::TupleStreamDialect>()->getColumnManager();
}
ParseResult parseCustRef(OpAsmParser& parser, tuples::ColumnRefAttr& attr) {
   ::mlir::SymbolRefAttr parsedSymbolRefAttr;
   if (parser.parseAttribute(parsedSymbolRefAttr, parser.getBuilder().getType<::mlir::NoneType>())) { return failure(); }
   attr = getColumnManager(parser).createRef(parsedSymbolRefAttr);
   return success();
}
ParseResult parseCustRegion(OpAsmParser& parser, Region& result) {
   OpAsmParser::Argument predArgument;
   SmallVector<OpAsmParser::Argument, 4> regionArgs;
   if (parser.parseLParen()) return failure();
   while (true) {
      Type predArgType;
      if (!parser.parseOptionalRParen()) break;
      if (parser.parseArgument(predArgument) || parser.parseColonType(predArgType)) return failure();
      predArgument.type = predArgType;
      regionArgs.push_back(predArgument);
      if (!parser.parseOptionalComma()) continue;
      if (parser.parseRParen()) return failure();
      break;
   }
   if (parser.parseRegion(result, regionArgs)) return failure();
   return success();
}
void printCustRegion(OpAsmPrinter& p, Operation* op, Region& r) {
   p << "(";
   bool first = true;
   for (auto arg : r.front().getArguments()) {
      if (first) first = false; else p << ",";
      p << arg << ": " << arg.getType();
   }
   p << ")";
   p.printRegion(r, false, true);
}
ParseResult parseCustRefArr(OpAsmParser& parser, ArrayAttr& attr) {
   ArrayAttr parsedAttr;
   std::vector<Attribute> attributes;
   if (parser.parseAttribute(parsedAttr, parser.getBuilder().getType<::mlir::NoneType>())) return failure();
   for (auto a : parsedAttr) {
      attributes.push_back(getColumnManager(parser).createRef(mlir::dyn_cast<SymbolRefAttr>(a)));
   }
   attr = ArrayAttr::get(parser.getBuilder().getContext(), attributes);
   return success();
}
void printCustRefArr(OpAsmPrinter& p, mlir::Operation* op, ArrayAttr arrayAttr) {
   p << "[";
   bool first = true;
   for (auto a : arrayAttr) {
      if (first) first = false; else p << ",";
      p << mlir::dyn_cast<tuples::ColumnRefAttr>(a).getName();
   }
   p << "]";
}
::mlir::ParseResult parseSortSpec(::mlir::OpAsmParser& parser, relalg::SortSpec& spec) {
   ::llvm::StringRef attrStr;
   auto loc = parser.getCurrentLocation();
   if (parser.parseOptionalKeyword(&attrStr, {"desc", "asc"})) {
      return parser.emitError(loc, "expected one of [desc,asc]");
   }
   auto parsedSpec = relalg::symbolizeSortSpec(attrStr);
   if (!parsedSpec) return parser.emitError(loc, "invalid sort spec");
   spec = parsedSpec.value();
   return success();
}
ParseResult parseSortSpecs(OpAsmParser& parser, mlir::ArrayAttr& result) {
   if (parser.parseLSquare()) return failure();
   std::vector<mlir::Attribute> mapping;
   while (true) {
      if (!parser.parseOptionalRSquare()) break;
      tuples::ColumnRefAttr attrRefAttr;
      if (parser.parseLParen() || parseCustRef(parser, attrRefAttr) || parser.parseComma()) return failure();
      relalg::SortSpec spec;
      if (parseSortSpec(parser, spec) || parser.parseRParen()) return failure();
      mapping.push_back(relalg::SortSpecificationAttr::get(parser.getBuilder().getContext(), attrRefAttr, spec));
      if (!parser.parseOptionalComma()) continue;
      if (parser.parseRSquare()) return failure();
      break;
   }
   result = mlir::ArrayAttr::get(parser.getBuilder().getContext(), mapping);
   return success();
}
void printSortSpecs(OpAsmPrinter& p, mlir::Operation* op, ArrayAttr arrayAttr) {
   p << "[";
   bool first = true;
   for (auto a : arrayAttr) {
      if (first) first = false; else p << ",";
      auto s = mlir::dyn_cast<relalg::SortSpecificationAttr>(a);
      p << "(" << s.getAttr().getName() << "," << relalg::stringifySortSpec(s.getSortSpec()) << ")";
   }
   p << "]";
}
ParseResult parseCustDef(OpAsmParser& parser, tuples::ColumnDefAttr& attr) {
   SymbolRefAttr attrSymbolAttr;
   if (parser.parseAttribute(attrSymbolAttr, parser.getBuilder().getType<::mlir::NoneType>())) return failure();
   if (parser.parseLParen()) return failure();
   DictionaryAttr dictAttr;
   if (parser.parseAttribute(dictAttr)) return failure();
   mlir::ArrayAttr fromExisting;
   if (parser.parseRParen()) return failure();
   if (parser.parseOptionalEqual().succeeded()) {
      if (parseCustRefArr(parser, fromExisting)) return failure();
   }
   attr = getColumnManager(parser).createDef(attrSymbolAttr, fromExisting);
   attr.getColumn().type = mlir::dyn_cast<TypeAttr>(dictAttr.get("type")).getValue();
   return success();
}
void printCustDef(OpAsmPrinter& p, mlir::Operation* op, tuples::ColumnDefAttr attr) {
   p << attr.getName();
   std::vector<mlir::NamedAttribute> props;
   MLIRContext* context = attr.getContext();
   props.push_back({mlir::StringAttr::get(context, "type"), mlir::TypeAttr::get(attr.getColumn().type)});
   p << "(" << mlir::DictionaryAttr::get(context, props) << ")";
   if (Attribute fromExisting = attr.getFromExisting()) {
      p << "=";
      printCustRefArr(p, op, mlir::dyn_cast_or_null<ArrayAttr>(fromExisting));
   }
}
ParseResult parseCustDefArr(OpAsmParser& parser, ArrayAttr& attr) {
   std::vector<Attribute> attributes;
   if (parser.parseLSquare()) return failure();
   while (true) {
      if (!parser.parseOptionalRSquare()) break;
      tuples::ColumnDefAttr attrDefAttr;
      if (parseCustDef(parser, attrDefAttr)) return failure();
      attributes.push_back(attrDefAttr);
      if (!parser.parseOptionalComma()) continue;
      if (parser.parseRSquare()) return failure();
      break;
   }
   attr = parser.getBuilder().getArrayAttr(attributes);
   return success();
}
void printCustDefArr(OpAsmPrinter& p, mlir::Operation* op, ArrayAttr arrayAttr) {
   p << "[";
   bool first = true;
   for (auto a : arrayAttr) {
      if (first) first = false; else p << ",";
      printCustDef(p, op, mlir::dyn_cast<tuples::ColumnDefAttr>(a));
   }
   p << "]";
}
// `mapping: {defs}` is optional
ParseResult parseOptMapping(OpAsmParser& parser, ArrayAttr& res) {
   if (parser.parseOptionalKeyword("mapping")) return success();
   if (parser.parseColon() || parser.parseLBrace()) return failure();
   std::vector<mlir::Attribute> mapping;
   while (true) {
      if (!parser.parseOptionalRBrace()) break;
      tuples::ColumnDefAttr attrDefAttr;
      if (parseCustDef(parser, attrDefAttr)) return failure();
      mapping.push_back(attrDefAttr);
      if (!parser.parseOptionalComma()) continue;
      if (parser.parseRBrace()) return failure();
      break;
   }
   res = mlir::ArrayAttr::get(parser.getBuilder().getContext(), mapping);
   return success();
}
void printOptMapping(OpAsmPrinter& p, mlir::Operation* op, Attribute mapping) {
   if (!mapping) return;
   p << " mapping: {";
   bool first = true;
   for (auto attr : mlir::dyn_cast_or_null<ArrayAttr>(mapping)) {
      if (first) first = false; else p << ", ";
      printCustDef(p, op, mlir::dyn_cast_or_null<tuples::ColumnDefAttr>(attr));
   }
   p << "}";
}
// `on [lkeys] = [rkeys]` is optional (absent for nested-loop joins without equi-keys)
ParseResult parseOptKeys(OpAsmParser& parser, ArrayAttr& left, ArrayAttr& right) {
   if (parser.parseOptionalKeyword("on")) return success();
   if (parseCustRefArr(parser, left) || parser.parseEqual() || parseCustRefArr(parser, right)) return failure();
   return success();
}
void printOptKeys(OpAsmPrinter& p, mlir::Operation* op, ArrayAttr left, ArrayAttr right) {
   if (!left || !right) return;
   p << " on ";
   printCustRefArr(p, op, left);
   p << " = ";
   printCustRefArr(p, op, right);
}
} // namespace

// ---- ScanOp custom assembly (same surface syntax as relalg.basetable) ----
ParseResult dbq::ScanOp::parse(OpAsmParser& parser, OperationState& result) {
   if (parser.parseOptionalAttrDict(result.attributes)) return failure();
   if (succeeded(parser.parseOptionalKeyword("strategy"))) {
      StringRef kw;
      if (parser.parseEqual() || parser.parseKeyword(&kw)) return failure();
      auto s = dbq::symbolizeScanStrategy(kw);
      if (!s) return parser.emitError(parser.getCurrentLocation(), "unknown scan strategy ") << kw;
      result.addAttribute("strategy", dbq::ScanStrategyAttr::get(parser.getBuilder().getContext(), *s));
   }
   if (parser.parseKeyword("columns") || parser.parseColon() || parser.parseLBrace()) return failure();
   std::vector<mlir::NamedAttribute> columns;
   while (true) {
      if (!parser.parseOptionalRBrace()) break;
      StringRef colName;
      if (parser.parseKeyword(&colName)) return failure();
      if (parser.parseEqual() || parser.parseGreater()) return failure();
      tuples::ColumnDefAttr attrDefAttr;
      if (parseCustDef(parser, attrDefAttr)) return failure();
      columns.push_back({StringAttr::get(parser.getBuilder().getContext(), colName), attrDefAttr});
      if (!parser.parseOptionalComma()) continue;
      if (parser.parseRBrace()) return failure();
      break;
   }
   result.addAttribute("columns", mlir::DictionaryAttr::get(parser.getBuilder().getContext(), columns));
   if (!result.attributes.get("strategy")) {
      result.addAttribute("strategy", dbq::ScanStrategyAttr::get(parser.getBuilder().getContext(), dbq::ScanStrategy::full));
   }
   if (parser.parseOptionalKeyword("datasource") || parser.parseColon()) {
      return parser.addTypeToList(tuples::TupleStreamType::get(parser.getBuilder().getContext()), result.types);
   }
   std::string hex;
   if (parser.parseString(&hex)) return failure();
   result.getOrAddProperties<Properties>().restriction = lingodb::utility::deserializeFromHexString<lingodb::runtime::DatasourceRestrictionProperty>(hex);
   return parser.addTypeToList(tuples::TupleStreamType::get(parser.getBuilder().getContext()), result.types);
}
void dbq::ScanOp::print(OpAsmPrinter& p) {
   p << " ";
   p.printOptionalAttrDict(this->getOperation()->getAttrs(), /*elidedAttrs=*/{"sym_name", "columns", "strategy"});
   p << " strategy = " << dbq::stringifyScanStrategy(getStrategy());
   p << " columns: {";
   bool first = true;
   for (auto mapping : getColumns()) {
      if (first) first = false; else p << ", ";
      p << mapping.getName().getValue() << " => ";
      printCustDef(p, *this, mlir::dyn_cast_or_null<tuples::ColumnDefAttr>(mapping.getValue()));
   }
   p << "}";
   p << " datasource: \"" << lingodb::utility::serializeToHexString(getRestriction()) << "\"";
}

// ---- verifiers ----
::mlir::LogicalResult dbq::TableOp::verify() {
   if (auto sp = getStringPredicates()) {
      if (*sp != "dictionary" && *sp != "row") return emitOpError("string_predicates must be \"dictionary\" or \"row\"");
   }
   // where the table's columns live for the device engine (a decision of a device path not part of this version)
   if (auto rs = (*this)->getAttrOfType<::mlir::StringAttr>("residency")) {
      auto v = rs.getValue();
      if (v != "vram" && v != "pinned_stream" && v != "host") return emitOpError("residency must be \"vram\", \"pinned_stream\" or \"host\"");
   }
   // catalog fact: index name -> key columns
   if (auto ix = getIndexes()) {
      for (auto na : *ix) {
         auto cols = ::mlir::dyn_cast<::mlir::ArrayAttr>(na.getValue());
         if (!cols || cols.empty()) return emitOpError("indexes: `") << na.getName().getValue() << "` must list its key columns";
         for (auto c : cols)
            if (!::mlir::isa<::mlir::StringAttr>(c)) return emitOpError("indexes: the key columns of `") << na.getName().getValue() << "` are column names (strings)";
      }
   }
   return success();
}

::mlir::LogicalResult dbq::JoinOp::verify() {
   bool hasKeys = getLeftKeys() && getRightKeys();
   if (hasKeys && getLeftKeys()->size() != getRightKeys()->size()) {
      return emitOpError("left and right key lists must have the same length");
   }
   switch (getStrategy()) {
      case dbq::JoinStrategy::hash:
         if (!hasKeys) return emitOpError("strategy = hash requires `on [left keys] = [right keys]`");
         break;
      case dbq::JoinStrategy::index_nl:
         if (!hasKeys) return emitOpError("strategy = index_nl requires `on [left keys] = [right keys]`");
         if (!getIndex() || !getTable()) return emitOpError("strategy = index_nl requires `index` and `table` attributes");
         if (getBuild() != dbq::Side::left) return emitOpError("strategy = index_nl requires build = left (the indexed table)");
         break;
      case dbq::JoinStrategy::nested_loop:
         // LingoDB's nested-loop lowering evaluates only the predicate region and ignores
         // leftHash/rightHash, so a keyed join lowered as nested_loop would become a cross product.
         if (hasKeys) return emitOpError("strategy = nested_loop cannot be used on a join with `on [...] = [...]` keys (the keys would be dropped by the lowering); keep hash/index_nl or move the equality into the predicate region");
         break;
      case dbq::JoinStrategy::domain_position:
      case dbq::JoinStrategy::csr: {
         // keys may also come from equalities in the predicate region (LingoDB's key-less inner joins);
         // the executor rejects a join without any equality
         auto dev = (*this)->getAttrOfType<StringAttr>("device");
         if (!dev || dev.getValue() != "gpu") return emitOpError("strategy = domain_position/csr is executable only by the device executor (requires device = \"gpu\")");
         break;
      }
   }
   if (getKind() == dbq::JoinKind::full && getBuild() != dbq::Side::left) {
      return emitOpError("full outer join only supports build = left");
   }
   return success();
}

::mlir::LogicalResult dbq::TopKOp::verify() {
   // LingoDB's relalg.limit lowering materializes into a heap with a constant-false comparator and
   // does not preserve the input order, so sort + limit returns the sorted rows rotated (TPC-H Q18:
   // the maximum row comes out last). Only the fused heap top-k is executable by this backend.
   if (getStrategy() == dbq::TopKStrategy::sort_limit) {
      return emitOpError("strategy = sort_limit is not executable by the LingoDB backend (relalg.limit does not preserve order); use strategy = heap");
   }
   return success();
}

::mlir::LogicalResult dbq::ResultOp::verify() {
   // `workers` (LingoDB worker threads for this plan) is a decision with a floor: LingoDB fab813e with one worker
   // loses hash-join matches (31 of 113 JOB queries) and reads a table handed over from the device several times.
   if (auto w = (*this)->getAttrOfType<IntegerAttr>("workers")) {
      if (w.getInt() < 2) return emitOpError("workers must be at least 2 (this LingoDB returns wrong results with one worker)");
   }
   return success();
}

::mlir::LogicalResult dbq::FenceOp::verify() {
   // the body is one piece of plan over the inputs: an argument per input, one tuple stream returned
   Block& block = getBody().front();
   if (block.getNumArguments() != getInputs().size()) return emitOpError("the body takes one argument per input");
   for (auto arg : block.getArguments()) {
      if (!isa<tuples::TupleStreamType>(arg.getType())) return emitOpError("the arguments of the body are tuple streams");
   }
   auto ret = block.empty() ? tuples::ReturnOp() : dyn_cast<tuples::ReturnOp>(&block.back());
   if (!ret || ret.getResults().size() != 1 || !isa<tuples::TupleStreamType>(ret.getResults()[0].getType()) || !ret.getResults()[0].getDefiningOp() || ret.getResults()[0].getDefiningOp()->getBlock() != &block)
      return emitOpError("the body returns the tuple stream of one of its operators");
   return success();
}

namespace {
void collectColumnDefs(Attribute a, std::vector<std::pair<const tuples::Column*, std::string>>& out) {
   if (!a) return;
   if (auto def = dyn_cast<tuples::ColumnDefAttr>(a)) { // (its fromExisting holds references, not definitions)
      std::string name;
      llvm::raw_string_ostream os(name);
      os << def.getName();
      out.emplace_back(&def.getColumn(), os.str());
   } else if (auto arr = dyn_cast<ArrayAttr>(a)) {
      for (Attribute x : arr) collectColumnDefs(x, out);
   } else if (auto dict = dyn_cast<DictionaryAttr>(a)) {
      for (auto na : dict) collectColumnDefs(na.getValue(), out);
   }
}
/// is `a` among the transitive inputs of `b`
bool isBelow(Operation* a, Operation* b) {
   llvm::SmallVector<Operation*, 16> stack{b};
   llvm::DenseSet<Operation*> seen;
   while (!stack.empty()) {
      Operation* x = stack.pop_back_val();
      for (Value v : x->getOperands()) {
         Operation* d = v.getDefiningOp();
         if (!d || !seen.insert(d).second) continue;
         if (d == a) return true;
         stack.push_back(d);
      }
   }
   return false;
}
} // namespace

bool dbq::verifyColumnDefinitions(mlir::ModuleOp module) {
   std::vector<std::pair<const tuples::Column*, std::vector<Operation*>>> defs; // in order of first definition
   std::unordered_map<const tuples::Column*, size_t> index;
   std::unordered_map<const tuples::Column*, std::string> names;
   module.walk([&](Operation* op) {
      if (!isa<dbq::DBQDialect>(op->getDialect()) || isa<dbq::TableOp>(op)) return;
      std::vector<std::pair<const tuples::Column*, std::string>> here;
      for (auto na : op->getAttrs()) collectColumnDefs(na.getValue(), here);
      if (isa<dbq::FenceOp>(op)) { // what the operators of its body define is defined by the fence
         op->walk([&](Operation* inner) {
            if (inner == op || isa<dbq::DBQDialect>(inner->getDialect())) return;
            for (auto na : inner->getAttrs()) collectColumnDefs(na.getValue(), here);
         });
      }
      for (auto& [col, name] : here) {
         auto it = index.find(col);
         if (it == index.end()) {
            index[col] = defs.size();
            names[col] = name;
            defs.push_back({col, {op}});
         } else if (defs[it->second].second.back() != op) {
            defs[it->second].second.push_back(op);
         }
      }
   });
   bool ok = true;
   for (auto& [col, ops] : defs) {
      for (size_t i = 0; i < ops.size(); ++i) {
         for (size_t j = i + 1; j < ops.size(); ++j) {
            if (isBelow(ops[i], ops[j]) || isBelow(ops[j], ops[i])) continue; // a redefinition along one path shadows
            ops[j]->emitError("column ") << names[col] << " is defined in two branches of the plan (by this operator and by another that is "
                                          "neither below nor above it): which one a reference reads would depend on a join's build side";
            ok = false;
         }
      }
   }
   return ok;
}

#define GET_OP_CLASSES
#include "dbq/IR/DBQOps.cpp.inc"
#include "dbq/IR/DBQOpsEnums.cpp.inc"
