// dbq-device-cut: export the maximal subtrees of operators marked `device = "gpu"` as backend-neutral JSON
// plans and replace each of them in the module by a scan of an external table (`dev<i>`) that the device
// executor (proto/device) materializes. See include/dbq/Transforms/Passes.h.
//
// Supported inside a device subtree (what the JOB plans contain): dbq.scan (with pushed-down predicates),
// dbq.filter, dbq.join (inner, equi-keys, optional residual predicate), dbq.aggregate. Expression ops in
// regions: tuples.getcol, db.constant, db.runtime_call, db.compare, db.and/or/not, db.isnull, db.as_nullable,
// db.derive_truth, db.between, db.oneof, db.nullable_get_val, db.cast, db.add/sub/mul/div, arith.extui, scf.if (CASE),
// relalg.aggrfn, relalg.count. Anything else fails the pass with a
// diagnostic naming the op, so that unsupported plans are refused rather than silently misexecuted.
#include "dbq/IR/DBQOps.h"
#include "dbq/Transforms/Passes.h"

#include "lingodb/compiler/Dialect/DB/IR/DBOps.h"
#include "lingodb/compiler/Dialect/RelAlg/IR/RelAlgDialect.h"
#include "lingodb/compiler/Dialect/RelAlg/IR/RelAlgOps.h"
#include "lingodb/compiler/Dialect/DB/IR/DBDialect.h"
#include "lingodb/compiler/Dialect/TupleStream/TupleStreamDialect.h"
#include "lingodb/compiler/Dialect/TupleStream/TupleStreamOps.h"
#include "lingodb/compiler/Dialect/TupleStream/ColumnManager.h"

#include "mlir/AsmParser/AsmParser.h"
#include "mlir/Dialect/Arith/IR/Arith.h"
#include "mlir/Dialect/Func/IR/FuncOps.h"
#include "mlir/Dialect/SCF/IR/SCF.h"
#include "mlir/IR/Builders.h"
#include "mlir/IR/BuiltinOps.h"
#include "mlir/IR/IRMapping.h"
#include "mlir/Pass/Pass.h"
#include "llvm/ADT/SetVector.h"
#include "llvm/ADT/SmallPtrSet.h"
#include "llvm/ADT/TypeSwitch.h"
#include "llvm/Support/JSON.h"
#include "llvm/Support/raw_ostream.h"

#include <fstream>
#include <functional>
#include <map>
#include <string>
#include <vector>

using namespace mlir;
namespace arith = mlir::arith;
namespace scf = mlir::scf;
namespace dbq = lingodb::compiler::dialect::dbq;
namespace db = lingodb::compiler::dialect::db;
namespace relalg = lingodb::compiler::dialect::relalg;
namespace tuples = lingodb::compiler::dialect::tuples;

namespace {

bool isGpu(Operation* op) {
   auto a = op->getAttrOfType<StringAttr>("device");
   return a && a.getValue() == "gpu";
}

std::string colKey(SymbolRefAttr name) {
   // @scope::@name -> "scope::name"
   if (!name) return "<null-name>";
   std::string s = name.getRootReference().str();
   if (!name.getNestedReferences().empty()) s += "::" + name.getNestedReferences().front().getValue().str();
   return s;
}
std::string colKey(tuples::ColumnRefAttr r) {
   if (getenv("DBQ_DEVICE_TRACE")) llvm::errs() << "  ref attr: " << r << "\n";
   return colKey(r.getName());
}
std::string colKey(tuples::ColumnDefAttr d) {
   if (getenv("DBQ_DEVICE_TRACE")) llvm::errs() << "  def attr: " << d << "\n";
   return colKey(d.getName());
}

/// MLIR column type -> ("i32"|"i64"|"string"|"f64"|"f32"|"bool"|"i1"|...), nullable
std::pair<std::string, bool> typeInfo(Type t) {
   bool nullable = false;
   if (auto n = dyn_cast<db::NullableType>(t)) {
      nullable = true;
      t = n.getType();
   }
   std::string s;
   if (auto it = dyn_cast<IntegerType>(t)) {
      s = it.getWidth() == 1 ? "bool" : ("i" + std::to_string(it.getWidth()));
   } else if (isa<db::StringType>(t)) {
      s = "string";
   } else if (t.isF64()) {
      s = "f64";
   } else if (t.isF32()) {
      s = "f32";
   } else if (auto dec = dyn_cast<db::DecimalType>(t)) {
      s = "decimal(" + std::to_string(dec.getP()) + "," + std::to_string(dec.getS()) + ")";
   } else if (auto dt = dyn_cast<db::DateType>(t)) {
      s = dt.getUnit() == db::DateUnitAttr::day ? "date" : "date_ms";
   } else if (auto ch = dyn_cast<db::CharType>(t)) {
      s = "char(" + std::to_string(ch.getLen()) + ")";
   } else {
      std::string raw;
      llvm::raw_string_ostream os(raw);
      t.print(os);
      s = "unsupported:" + raw;
   }
   return {s, nullable};
}

llvm::json::Value constantValue(Attribute v) {
   if (auto s = dyn_cast<StringAttr>(v)) return s.getValue().str();
   if (auto i = dyn_cast<IntegerAttr>(v)) {
      if (i.getType().isInteger(1)) return i.getValue().getBoolValue();
      return i.getValue().getSExtValue();
   }
   if (auto f = dyn_cast<FloatAttr>(v)) return f.getValueAsDouble();
   std::string raw;
   llvm::raw_string_ostream os(raw);
   v.print(os);
   return raw;
}

struct Exporter {
   Operation* failOp = nullptr;
   std::string failMsg;

   bool fail(Operation* op, const std::string& msg) {
      if (!failOp) {
         failOp = op;
         failMsg = msg;
      }
      return false;
   }

   // ---- expressions ----
   llvm::json::Value expr(Value v) {
      Operation* op = v.getDefiningOp();
      if (!op) {
         if (auto ba = dyn_cast<BlockArgument>(v)) return llvm::json::Object{{"arg", (int64_t) ba.getArgNumber()}};
         return llvm::json::Object{{"error", "value without defining op"}};
      }
      return llvm::TypeSwitch<Operation*, llvm::json::Value>(op)
         .Case<tuples::GetColumnOp>([&](tuples::GetColumnOp g) {
            auto [ty, nul] = typeInfo(g.getType());
            return llvm::json::Object{{"col", colKey(g.getAttr())}, {"type", ty}, {"nullable", nul}};
         })
         .Case<db::ConstantOp>([&](db::ConstantOp c) {
            auto [ty, nul] = typeInfo(c.getType());
            return llvm::json::Object{{"const", constantValue(c.getValue())}, {"type", ty}};
         })
         .Case<arith::ConstantOp>([&](arith::ConstantOp c) {
            auto [ty, nul] = typeInfo(c.getType());
            return llvm::json::Object{{"const", constantValue(c.getValue())}, {"type", ty}};
         })
         .Case<db::RuntimeCall>([&](db::RuntimeCall rc) {
            llvm::json::Array args;
            for (Value a : rc.getArgs()) args.push_back(expr(a));
            return llvm::json::Object{{"call", rc.getFn().str()}, {"args", std::move(args)}};
         })
         .Case<db::CmpOp>([&](db::CmpOp c) {
            return llvm::json::Object{{"cmp", db::stringifyDBCmpPredicate(c.getPredicate()).str()}, {"left", expr(c.getLeft())}, {"right", expr(c.getRight())}};
         })
         .Case<db::AndOp>([&](db::AndOp a) {
            llvm::json::Array vals;
            for (Value x : a.getVals()) vals.push_back(expr(x));
            return llvm::json::Object{{"and", std::move(vals)}};
         })
         .Case<db::OrOp>([&](db::OrOp a) {
            llvm::json::Array vals;
            for (Value x : a.getVals()) vals.push_back(expr(x));
            return llvm::json::Object{{"or", std::move(vals)}};
         })
         .Case<db::NotOp>([&](db::NotOp n) { return llvm::json::Object{{"not", expr(n.getVal())}}; })
         .Case<db::IsNullOp>([&](db::IsNullOp n) { return llvm::json::Object{{"isnull", expr(n.getVal())}}; })
         .Case<db::AsNullableOp>([&](db::AsNullableOp n) { return llvm::json::Object{{"as_nullable", expr(n.getVal())}}; })
         .Case<db::DeriveTruth>([&](db::DeriveTruth d) { return llvm::json::Object{{"derive_truth", expr(d.getVal())}}; })
         .Case<db::BetweenOp>([&](db::BetweenOp b) {
            return llvm::json::Object{{"between", expr(b.getVal())}, {"lower", expr(b.getLower())}, {"upper", expr(b.getUpper())},
                                      {"lower_inclusive", b.getLowerInclusive()}, {"upper_inclusive", b.getUpperInclusive()}};
         })
         .Case<db::OneOfOp>([&](db::OneOfOp o) {
            llvm::json::Array vals;
            for (Value x : o.getVals()) vals.push_back(expr(x));
            return llvm::json::Object{{"oneof", expr(o.getVal())}, {"values", std::move(vals)}};
         })
         .Case<db::CastOp>([&](db::CastOp c) {
            auto [ty, nul] = typeInfo(c.getType());
            return llvm::json::Object{{"cast", expr(c.getVal())}, {"type", ty}, {"nullable", nul}};
         })
         .Case<db::AddOp, db::SubOp, db::MulOp, db::DivOp>([&](Operation* a) {
            auto [ty, nul] = typeInfo(a->getResult(0).getType());
            return llvm::json::Object{{"arith", a->getName().stripDialect().str()}, {"left", expr(a->getOperand(0))}, {"right", expr(a->getOperand(1))}, {"type", ty}, {"nullable", nul}};
         })
         .Case<db::NullableGetVal>([&](db::NullableGetVal n) { return llvm::json::Object{{"nullable_get_val", expr(n.getVal())}}; })
         .Case<arith::ExtUIOp>([&](arith::ExtUIOp x) {
            auto [ty, nul] = typeInfo(x.getType());
            return llvm::json::Object{{"extui", expr(x.getIn())}, {"type", ty}};
         })
         .Case<scf::IfOp>([&](scf::IfOp i) {
            // CASE WHEN: both branches are plain regions ending in scf.yield of one value
            auto [ty, nul] = typeInfo(i.getResult(0).getType());
            auto branch = [&](Region& r) -> llvm::json::Value {
               if (r.empty() || i.getNumResults() != 1) { fail(i, "scf.if without a single yielded value"); return nullptr; }
               auto y = dyn_cast<scf::YieldOp>(r.front().getTerminator());
               if (!y || y.getNumOperands() != 1) { fail(i, "scf.if branch without a single scf.yield"); return nullptr; }
               return expr(y.getOperand(0));
            };
            return llvm::json::Object{{"if", expr(i.getCondition())}, {"then", branch(i.getThenRegion())}, {"else", branch(i.getElseRegion())}, {"type", ty}, {"nullable", nul}};
         })
         .Default([&](Operation* o) {
            fail(o, "unsupported expression op in device subtree: " + o->getName().getStringRef().str());
            return llvm::json::Object{{"error", o->getName().getStringRef().str()}};
         });
   }

   llvm::DenseMap<Operation*, int64_t> tmpIds;
   // CPU-side inputs of the subtree being exported: the operator that produces the relation -> its scan node
   const llvm::SmallPtrSetImpl<Operation*>* sub = nullptr;
   std::map<Operation*, llvm::json::Value> inputNodes;
   std::map<Operation*, std::vector<tuples::Column*>> inputCols;

   /// the aggregate functions of an aggregation region (dbq.aggregate, dbq.groupjoin): one entry per computed column
   llvm::json::Value aggregates(Operation* owner, Region& region, ArrayAttr computedCols) {
      llvm::json::Array aggs;
      auto ret = dyn_cast<tuples::ReturnOp>(region.front().getTerminator());
      if (!ret || ret.getNumOperands() != computedCols.size()) {
         fail(owner, "aggregate: computed columns and returned values differ");
         return aggs;
      }
      Value stream = region.front().getArgument(0);
      for (auto [i, def] : llvm::enumerate(computedCols)) {
         auto d = cast<tuples::ColumnDefAttr>(def);
         auto [ty, nul] = typeInfo(d.getColumn().type);
         llvm::json::Object ao{{"as", colKey(d)}, {"type", ty}, {"nullable", nul}};
         Operation* fn = ret.getOperand(i).getDefiningOp();
         if (auto af = dyn_cast_or_null<relalg::AggrFuncOp>(fn)) {
            ao["fn"] = relalg::stringifyAggrFunc(af.getFn()).str();
            ao["column"] = colKey(af.getAttr());
            if (af.getRel() != stream) {
               // COUNT(DISTINCT col): the function ranges over a distinct projection of exactly that column
               auto proj = dyn_cast_or_null<dbq::ProjectOp>(af.getRel().getDefiningOp());
               bool ok = proj && proj.getRel() == stream && proj.getSetSemantic() == dbq::SetSemantic::distinct && proj.getCols().size() == 1 &&
                         &cast<tuples::ColumnRefAttr>(proj.getCols()[0]).getColumn() == &af.getAttr().getColumn() && af.getFn() == relalg::AggrFunc::count;
               if (!ok) fail(fn, "aggregate function over a derived stream (only COUNT(DISTINCT column) is supported)");
               ao["distinct"] = true;
            }
         } else if (auto cr = dyn_cast_or_null<relalg::CountRowsOp>(fn)) {
            ao["fn"] = "count_rows";
            if (cr.getRel() != stream) fail(fn, "count(*) over a derived stream");
         } else {
            fail(fn ? fn : owner, "unsupported aggregate function in device subtree");
         }
         aggs.push_back(std::move(ao));
      }
      return aggs;
   }

   /// predicate region: the value returned by tuples.return (null -> JSON null)
   llvm::json::Value predicate(Region& r) {
      if (r.empty()) return nullptr;
      auto ret = dyn_cast<tuples::ReturnOp>(r.front().getTerminator());
      if (!ret || ret.getNumOperands() == 0) return nullptr;
      return expr(ret.getOperand(0));
   }

   // ---- relational plan ----
   /// The device-engine decisions of an operator (closed enumerations; an unknown value fails the pass).
   void decisions(Operation* op, llvm::json::Object& node) {
      static const std::map<std::string, std::vector<std::string>> strings = {
         {"gpu_exec", {"cub", "fused_jit"}}, {"agg_strategy", {"hash", "shared_warp", "sort_reduce"}}, {"probe_filter", {"bitmap", "none"}},
         {"residency", {"vram", "pinned_stream", "host"}}};
      static const std::map<std::string, std::vector<int64_t>> ints = {{"block_threads", {64, 128, 256, 512}}, {"sm_blocks", {1, 2, 4, 6, 12, 24}}};
      for (auto& [key, values] : strings)
         if (Attribute a = op->getAttr(key)) {
            auto sa = dyn_cast<StringAttr>(a);
            if (!sa || !llvm::is_contained(values, sa.getValue().str())) {
               fail(op, "decision " + key + " has a value outside its enumeration");
               continue;
            }
            node[key] = sa.getValue().str();
         }
      for (auto& [key, values] : ints)
         if (Attribute a = op->getAttr(key)) {
            auto ia = dyn_cast<IntegerAttr>(a);
            if (!ia || !llvm::is_contained(values, ia.getInt())) {
               fail(op, "decision " + key + " has a value outside its enumeration");
               continue;
            }
            node[key] = ia.getInt();
         }
   }
   llvm::json::Value plan(Operation* op) {
      llvm::json::Value v = planNode(op);
      if (auto* o = v.getAsObject(); o && (!sub || sub->contains(op))) {
         decisions(op, *o);
         // the optimizer's estimate and, when the plan was profiled, the measured output rows: read by the static
         // sizing of the device engine (dbqc_size), never by execution
         if (auto a = op->getAttrOfType<mlir::FloatAttr>("rows")) (*o)["rows"] = a.getValueAsDouble();
         if (auto a = op->getAttrOfType<mlir::IntegerAttr>("rows_actual")) (*o)["rows_actual"] = a.getInt();
      }
      return v;
   }
   llvm::json::Value planNode(Operation* op) {
      if (getenv("DBQ_DEVICE_TRACE")) llvm::errs() << "plan: " << op->getName() << "\n";
      if (sub && !sub->contains(op)) {
         auto it = inputNodes.find(op);
         if (it != inputNodes.end()) return it->second;
         fail(op, "CPU-side input of a device subtree was not prepared");
         return llvm::json::Object{{"error", "input"}};
      }
      return llvm::TypeSwitch<Operation*, llvm::json::Value>(op)
         .Case<dbq::ScanOp>([&](dbq::ScanOp s) {
            llvm::json::Object cols;
            for (auto nv : s.getColumns()) {
               auto def = dyn_cast<tuples::ColumnDefAttr>(nv.getValue());
               if (!def) continue;
               auto [ty, nul] = typeInfo(def.getColumn().type);
               cols[colKey(def)] = llvm::json::Object{{"column", nv.getName().str()}, {"type", ty}, {"nullable", nul}};
            }
            llvm::json::Array filters;
            static const char* opNames[] = {"eq", "neq", "lt", "lte", "gt", "gte", "notnull", "in"};
            for (auto& f : s.getRestriction().filterDescription) {
               llvm::json::Object fo{{"column", f.columnName}, {"op", opNames[static_cast<int>(f.op)]}};
               if (f.op == lingodb::runtime::FilterOp::IN) {
                  llvm::json::Array vals;
                  if (std::holds_alternative<std::vector<std::string>>(f.values))
                     for (auto& v : std::get<std::vector<std::string>>(f.values)) vals.push_back(v);
                  else if (std::holds_alternative<std::vector<int64_t>>(f.values))
                     for (auto v : std::get<std::vector<int64_t>>(f.values)) vals.push_back(v);
                  else
                     for (auto v : std::get<std::vector<double>>(f.values)) vals.push_back(v);
                  fo["values"] = std::move(vals);
               } else if (f.op != lingodb::runtime::FilterOp::NOTNULL) {
                  if (std::holds_alternative<std::string>(f.value)) fo["value"] = std::get<std::string>(f.value);
                  else if (std::holds_alternative<int64_t>(f.value)) fo["value"] = std::get<int64_t>(f.value);
                  else fo["value"] = std::get<double>(f.value);
               }
               filters.push_back(std::move(fo));
            }
            return llvm::json::Object{{"op", "scan"}, {"table", s.getTableIdentifier().str()}, {"columns", std::move(cols)}, {"filters", std::move(filters)}};
         })
         .Case<dbq::FilterOp>([&](dbq::FilterOp f) {
            return llvm::json::Object{{"op", "filter"}, {"input", plan(f.getRel().getDefiningOp())}, {"predicate", predicate(f.getPredicate())}};
         })
         .Case<dbq::JoinOp>([&](dbq::JoinOp j) {
            if (j.getKind() != dbq::JoinKind::inner && j.getKind() != dbq::JoinKind::semi && j.getKind() != dbq::JoinKind::anti)
               fail(j, "only inner, semi and anti joins are supported in device subtrees");
            llvm::json::Array lk, rk;
            ArrayAttr leftKeys = j.getLeftKeysAttr(), rightKeys = j.getRightKeysAttr(); // (optional attrs: never range-for over *getLeftKeys())
            if (leftKeys)
               for (Attribute a : leftKeys) lk.push_back(colKey(cast<tuples::ColumnRefAttr>(a)));
            if (rightKeys)
               for (Attribute a : rightKeys) rk.push_back(colKey(cast<tuples::ColumnRefAttr>(a)));
            return llvm::json::Object{{"op", "join"}, {"kind", dbq::stringifyJoinKind(j.getKind()).str()},
                                      {"left", plan(j.getLeft().getDefiningOp())}, {"right", plan(j.getRight().getDefiningOp())},
                                      {"left_keys", std::move(lk)}, {"right_keys", std::move(rk)},
                                      {"predicate", predicate(j.getPredicate())},
                                      {"strategy", dbq::stringifyJoinStrategy(j.getStrategy()).str()},
                                      {"build", dbq::stringifySide(j.getBuild()).str()}};
         })
         .Case<dbq::AggregateOp>([&](dbq::AggregateOp a) {
            llvm::json::Array groups;
            for (Attribute g : a.getGroupByCols()) groups.push_back(colKey(cast<tuples::ColumnRefAttr>(g)));
            return llvm::json::Value(llvm::json::Object{{"op", "aggregate"}, {"input", plan(a.getRel().getDefiningOp())}, {"group_by", std::move(groups)},
                                                        {"aggregates", aggregates(a, a.getAggrFunc(), a.getComputedCols())}});
         })
         .Case<dbq::GroupJoinOp>([&](dbq::GroupJoinOp g) {
            // left is built, right is probed; one output row per left row (inner: with at least one partner),
            // the aggregates range over its partners
            llvm::json::Array lk, rk;
            for (Attribute a : g.getLeftCols()) lk.push_back(colKey(cast<tuples::ColumnRefAttr>(a)));
            for (Attribute a : g.getRightCols()) rk.push_back(colKey(cast<tuples::ColumnRefAttr>(a)));
            llvm::json::Array mapped;
            auto mret = dyn_cast<tuples::ReturnOp>(g.getMapFunc().front().getTerminator());
            if (!mret || mret.getNumOperands() != g.getMappedCols().size()) {
               fail(g, "groupjoin: mapped columns and returned values differ");
               return llvm::json::Value(llvm::json::Object{{"op", "groupjoin"}});
            }
            for (auto [i, def] : llvm::enumerate(g.getMappedCols())) {
               auto d = cast<tuples::ColumnDefAttr>(def);
               auto [ty, nul] = typeInfo(d.getColumn().type);
               mapped.push_back(llvm::json::Object{{"as", colKey(d)}, {"type", ty}, {"nullable", nul}, {"expr", expr(mret.getOperand(i))}});
            }
            return llvm::json::Value(llvm::json::Object{{"op", "groupjoin"}, {"behavior", dbq::stringifyGJBehavior(g.getBehavior()).str()},
                                                        {"left", plan(g.getLeft().getDefiningOp())}, {"right", plan(g.getRight().getDefiningOp())},
                                                        {"left_keys", std::move(lk)}, {"right_keys", std::move(rk)},
                                                        {"predicate", predicate(g.getPredicate())}, {"mapped", std::move(mapped)},
                                                        {"aggregates", aggregates(g, g.getAggrFunc(), g.getComputedCols())}});
         })
         .Case<dbq::RenameOp>([&](dbq::RenameOp r) {
            llvm::json::Array cols;
            for (Attribute a : r.getColumns()) {
               auto d = cast<tuples::ColumnDefAttr>(a);
               auto from = dyn_cast_or_null<ArrayAttr>(d.getFromExisting());
               if (!from || from.size() != 1) {
                  fail(r, "rename: a column without a single source column");
                  continue;
               }
               cols.push_back(llvm::json::Object{{"as", colKey(d)}, {"from", colKey(cast<tuples::ColumnRefAttr>(from[0]))}});
            }
            return llvm::json::Value(llvm::json::Object{{"op", "rename"}, {"input", plan(r.getRel().getDefiningOp())}, {"columns", std::move(cols)}});
         })
         .Case<dbq::TmpOp>([&](dbq::TmpOp t) {
            // a shared intermediate: every consumer refers to it by id, the executor evaluates it once
            auto it = tmpIds.find(t.getOperation());
            if (it != tmpIds.end()) return llvm::json::Value(llvm::json::Object{{"op", "tmp"}, {"id", it->second}});
            int64_t id = static_cast<int64_t>(tmpIds.size());
            tmpIds[t.getOperation()] = id;
            return llvm::json::Value(llvm::json::Object{{"op", "tmp"}, {"id", id}, {"input", plan(t.getRel().getDefiningOp())}});
         })
         .Case<dbq::MapOp>([&](dbq::MapOp m) {
            llvm::json::Array computed;
            auto ret = dyn_cast<tuples::ReturnOp>(m.getPredicate().front().getTerminator());
            if (!ret || ret.getNumOperands() != m.getComputedCols().size()) {
               fail(m, "map: computed columns and returned values differ");
               return llvm::json::Object{{"op", "map"}};
            }
            for (auto [i, def] : llvm::enumerate(m.getComputedCols())) {
               auto d = cast<tuples::ColumnDefAttr>(def);
               auto [ty, nul] = typeInfo(d.getColumn().type);
               computed.push_back(llvm::json::Object{{"as", colKey(d)}, {"type", ty}, {"nullable", nul}, {"expr", expr(ret.getOperand(i))}});
            }
            return llvm::json::Object{{"op", "map"}, {"input", plan(m.getRel().getDefiningOp())}, {"computed", std::move(computed)}};
         })
         .Case<dbq::SortOp, dbq::TopKOp>([&](Operation* o) {
            llvm::json::Array specs;
            ArrayAttr sortspecs = isa<dbq::SortOp>(o) ? cast<dbq::SortOp>(o).getSortspecs() : cast<dbq::TopKOp>(o).getSortspecs();
            for (Attribute a : sortspecs) {
               auto sp = cast<relalg::SortSpecificationAttr>(a);
               specs.push_back(llvm::json::Object{{"col", colKey(sp.getAttr())}, {"order", relalg::stringifySortSpec(sp.getSortSpec()).str()}});
            }
            llvm::json::Object r{{"op", isa<dbq::SortOp>(o) ? "sort" : "topk"}, {"input", plan(o->getOperand(0).getDefiningOp())}, {"specs", std::move(specs)}};
            if (auto t = dyn_cast<dbq::TopKOp>(o)) r["k"] = (int64_t) t.getMaxRows();
            return llvm::json::Value(std::move(r));
         })
         .Case<dbq::LimitOp>([&](dbq::LimitOp l) {
            return llvm::json::Object{{"op", "limit"}, {"input", plan(l.getRel().getDefiningOp())}, {"k", (int64_t) l.getMaxRows()}};
         })
         .Default([&](Operation* o) {
            fail(o, "unsupported operator in device subtree: " + o->getName().getStringRef().str());
            return llvm::json::Object{{"error", o->getName().getStringRef().str()}};
         });
   }

   /// Columns a subtree produces, in a deterministic order (scan order, then aggregate outputs).
   void produced(Operation* op, llvm::SetVector<tuples::Column*>& out, llvm::DenseMap<tuples::Column*, tuples::ColumnDefAttr>& defs) {
      if (auto it = inputCols.find(op); sub && !sub->contains(op) && it != inputCols.end()) {
         for (tuples::Column* c : it->second) out.insert(c);
         return;
      }
      llvm::TypeSwitch<Operation*>(op)
         .Case<dbq::ScanOp>([&](dbq::ScanOp s) {
            for (auto nv : s.getColumns())
               if (auto def = dyn_cast<tuples::ColumnDefAttr>(nv.getValue())) {
                  out.insert(&def.getColumn());
                  defs[&def.getColumn()] = def;
               }
         })
         .Case<dbq::FilterOp>([&](dbq::FilterOp f) { produced(f.getRel().getDefiningOp(), out, defs); })
         .Case<dbq::SortOp, dbq::TopKOp, dbq::LimitOp>([&](Operation* o) { produced(o->getOperand(0).getDefiningOp(), out, defs); })
         .Case<dbq::MapOp>([&](dbq::MapOp m) {
            produced(m.getRel().getDefiningOp(), out, defs);
            for (Attribute def : m.getComputedCols()) {
               auto d = cast<tuples::ColumnDefAttr>(def);
               out.insert(&d.getColumn());
               defs[&d.getColumn()] = d;
            }
         })
         .Case<dbq::JoinOp>([&](dbq::JoinOp j) {
            produced(j.getLeft().getDefiningOp(), out, defs);
            if (j.getKind() != dbq::JoinKind::semi && j.getKind() != dbq::JoinKind::anti) produced(j.getRight().getDefiningOp(), out, defs);
         })
         .Case<dbq::CrossProductOp>([&](dbq::CrossProductOp c) {
            produced(c.getLeft().getDefiningOp(), out, defs);
            produced(c.getRight().getDefiningOp(), out, defs);
         })
         .Case<dbq::ProjectOp>([&](dbq::ProjectOp p) {
            for (Attribute a : p.getCols()) out.insert(&cast<tuples::ColumnRefAttr>(a).getColumn());
         })
         .Case<dbq::GroupJoinOp>([&](dbq::GroupJoinOp g) {
            produced(g.getLeft().getDefiningOp(), out, defs);
            for (Attribute r : g.getRightCols()) out.insert(&cast<tuples::ColumnRefAttr>(r).getColumn()); // equal to the left keys
            for (Attribute d : g.getComputedCols()) {
               auto def = cast<tuples::ColumnDefAttr>(d);
               out.insert(&def.getColumn());
               defs[&def.getColumn()] = def;
            }
         })
         .Case<dbq::RenameOp>([&](dbq::RenameOp r) {
            produced(r.getRel().getDefiningOp(), out, defs);
            for (Attribute d : r.getColumns()) {
               auto def = cast<tuples::ColumnDefAttr>(d);
               out.insert(&def.getColumn());
               defs[&def.getColumn()] = def;
            }
         })
         .Case<dbq::TmpOp>([&](dbq::TmpOp t) { produced(t.getRel().getDefiningOp(), out, defs); })
         .Case<dbq::AggregateOp>([&](dbq::AggregateOp a) {
            llvm::SetVector<tuples::Column*> in;
            produced(a.getRel().getDefiningOp(), in, defs);
            for (Attribute g : a.getGroupByCols()) {
               auto* c = &cast<tuples::ColumnRefAttr>(g).getColumn();
               out.insert(c);
            }
            for (Attribute d : a.getComputedCols()) {
               auto def = cast<tuples::ColumnDefAttr>(d);
               out.insert(&def.getColumn());
               defs[&def.getColumn()] = def;
            }
         })
         .Default([&](Operation* o) {
            // an operator this pass does not model (CPU-side inputs only: outer joins, set operations, windows, ...):
            // the columns of its inputs plus the columns it creates itself
            for (Value v : o->getOperands())
               if (Operation* d = v.getDefiningOp(); d && isa<tuples::TupleStreamType>(v.getType())) produced(d, out, defs);
            for (NamedAttribute na : o->getAttrs())
               na.getValue().walk([&](tuples::ColumnDefAttr d) { out.insert(&d.getColumn()); });
         });
   }
};

struct DeviceCutPass : public PassWrapper<DeviceCutPass, OperationPass<ModuleOp>> {
   MLIR_DEFINE_EXPLICIT_INTERNAL_INLINE_TYPE_ID(DeviceCutPass)
   DeviceCutPass() = default;
   explicit DeviceCutPass(std::string* jsonOut) : jsonOut(jsonOut) {}
   DeviceCutPass(const DeviceCutPass& o) : PassWrapper(o), jsonOut(o.jsonOut) {}
   std::string* jsonOut = nullptr; // in-process callers (dbq-run) take the device plans as a string instead of a file
   Option<std::string> planOut{*this, "plan-out", llvm::cl::desc("write the device plans (JSON) to this file"), llvm::cl::init("")};
   Option<std::string> prefix{*this, "prefix", llvm::cl::desc("name prefix of the external tables"), llvm::cl::init("dev")};

   StringRef getArgument() const override { return "dbq-device-cut"; }
   StringRef getDescription() const override { return "export device = \"gpu\" subtrees as JSON plans and replace them by external-table scans"; }
   void getDependentDialects(DialectRegistry& registry) const override {
      registry.insert<dbq::DBQDialect, relalg::RelAlgDialect, db::DBDialect, tuples::TupleStreamDialect>();
   }

   void runOnOperation() override {
      ModuleOp module = getOperation();
      if (!dbq::verifyColumnDefinitions(module)) { // one definition per column, also for what goes to the device
         signalPassFailure();
         return;
      }
      auto& colManager = getContext().getLoadedDialect<tuples::TupleStreamDialect>()->getColumnManager();
      // gpu ops and their roots (a gpu op none of whose users is a gpu op)
      std::vector<Operation*> gpuOps, roots;
      module.walk([&](Operation* op) {
         if (!isGpu(op)) return;
         gpuOps.push_back(op);
         bool rootOp = true;
         for (Operation* u : op->getUsers())
            if (isGpu(u)) rootOp = false;
         if (rootOp) roots.push_back(op);
      });
      llvm::json::Array rootsJson, inputsJson;
      Exporter ex;
      int idx = 0, inputIdx = 0;
      for (Operation* root : roots) {
         // the subtree: gpu ops reachable through operands; every operand must be a gpu op (no CPU -> device input)
         llvm::SmallPtrSet<Operation*, 16> sub;
         std::vector<Operation*> stack{root};
         std::vector<Operation*> inputOps;
         bool ok = true;
         while (!stack.empty()) {
            Operation* op = stack.back();
            stack.pop_back();
            if (!sub.insert(op).second) continue;
            for (Value v : op->getOperands()) {
               Operation* d = v.getDefiningOp();
               if (!d) {
                  op->emitError("device subtree operand without a defining operator");
                  ok = false;
                  break;
               }
               if (!isGpu(d)) { // a relation computed on the CPU and handed to the device
                  if (isa<dbq::TmpOp>(d) || !v.hasOneUse()) {
                     d->emitError("a CPU-side input of a device subtree must have the device operator as its only consumer");
                     ok = false;
                     break;
                  }
                  if (!llvm::is_contained(inputOps, d)) inputOps.push_back(d);
                  continue;
               }
               if (!isa<dbq::TmpOp>(d) && d->getResult(0).hasOneUse() == false) {
                  d->emitError("device subtree operator has more than one use");
                  ok = false;
                  break;
               }
               if (isa<dbq::TmpOp>(d)) {
                  // a shared intermediate must be consumed entirely on the device (no hand-off of it in this version)
                  for (Value res : d->getResults())
                     for (Operation* u : res.getUsers())
                        if (!isGpu(u)) {
                           d->emitError("dbq.tmp in a device subtree has a CPU-side consumer");
                           ok = false;
                        }
                  if (!ok) break;
               }
               stack.push_back(d);
            }
            if (!ok) break;
         }
         for (Operation* op : sub)
            if (ok && isa<dbq::TmpOp>(op))
               for (Value res : op->getResults())
                  for (Operation* u : res.getUsers())
                     if (ok && !sub.contains(u)) {
                        op->emitError("dbq.tmp is shared between two device subtrees");
                        ok = false;
                     }
         if (!ok) return signalPassFailure();
         // columns referenced by operators outside a set (and outside the regions of its members)
         auto referencedOutside = [&](const llvm::SmallPtrSetImpl<Operation*>& inside) {
            llvm::SmallPtrSet<tuples::Column*, 32> cols;
            module.walk([&](Operation* op) {
               if (inside.contains(op)) return;
               for (Operation* p = op->getParentOp(); p; p = p->getParentOp())
                  if (inside.contains(p)) return;
               for (NamedAttribute na : op->getAttrs())
                  na.getValue().walk([&](tuples::ColumnRefAttr r) { cols.insert(&r.getColumn()); });
            });
            return cols;
         };
         // CPU-side inputs: each becomes a query of its own (a module that materializes the columns used outside
         // it) whose result the device reads as an external table
         ex.sub = &sub;
         ex.inputNodes.clear();
         ex.inputCols.clear();
         std::vector<llvm::SmallPtrSet<Operation*, 16>> inputClosures;
         for (Operation* d : inputOps) {
            llvm::SmallPtrSet<Operation*, 16> closure;
            std::vector<Operation*> st{d};
            while (!st.empty()) {
               Operation* o = st.back();
               st.pop_back();
               if (!closure.insert(o).second) continue;
               for (Value v : o->getOperands())
                  if (Operation* dd = v.getDefiningOp()) st.push_back(dd);
            }
            llvm::SetVector<tuples::Column*> prodIn;
            llvm::DenseMap<tuples::Column*, tuples::ColumnDefAttr> defsIn;
            Exporter plain; // the CPU operators' own columns, independent of this subtree's inputs
            plain.produced(d, prodIn, defsIn);
            auto used = referencedOutside(closure);
            std::string inName = prefix + "_in" + std::to_string(inputIdx++);
            llvm::json::Object scanCols;
            llvm::json::Array colsJson;
            std::vector<Attribute> refs, names;
            std::string members, nameList;
            std::vector<tuples::Column*> cols;
            for (tuples::Column* c : prodIn) {
               if (!used.contains(c)) continue;
               std::string key = colKey(colManager.createDef(c));
               std::string arrowName = key;
               for (char& ch : arrowName)
                  if (!isalnum(static_cast<unsigned char>(ch))) ch = '_';
               auto [ty, nul] = typeInfo(c->type);
               if (ty.rfind("unsupported", 0) == 0) {
                  d->emitError("CPU-side input column " + key + " has a type the device does not take");
                  return signalPassFailure();
               }
               scanCols[key] = llvm::json::Object{{"column", arrowName}, {"type", ty}, {"nullable", nul}};
               colsJson.push_back(llvm::json::Object{{"name", arrowName}, {"col", key}, {"type", ty}, {"nullable", nul}});
               refs.push_back(colManager.createRef(c));
               names.push_back(StringAttr::get(&getContext(), arrowName));
               std::string tyText;
               llvm::raw_string_ostream os(tyText);
               c->type.print(os);
               members += (members.empty() ? "" : ", ") + arrowName + "$0 : " + tyText;
               nameList += (nameList.empty() ? "\"" : ", \"") + arrowName + "\"";
               cols.push_back(c);
            }
            if (cols.empty()) {
               d->emitError("CPU-side input of a device subtree provides no column that is used outside it");
               return signalPassFailure();
            }
            Type tableType = mlir::parseType("!subop.local_table<[" + members + "], [" + nameList + "]>", &getContext());
            if (!tableType) {
               d->emitError("cannot build the result type of a CPU-side input");
               return signalPassFailure();
            }
            // the input query: the table declarations and a copy of the operators below the input, ending in dbq.result
            OwningOpRef<ModuleOp> im = ModuleOp::create(d->getLoc());
            OpBuilder mb(im->getBody(), im->getBody()->end());
            module.walk([&](dbq::TableOp t) { mb.insert(t->clone()); });
            auto fn = func::FuncOp::create(d->getLoc(), "main", FunctionType::get(&getContext(), {}, {}));
            im->push_back(fn);
            Block* blk = fn.addEntryBlock();
            OpBuilder fb(blk, blk->end());
            IRMapping mapping;
            for (Operation& o : *d->getBlock())
               if (closure.contains(&o)) fb.insert(o.clone(mapping));
            fb.create<dbq::ResultOp>(d->getLoc(), mapping.lookup(d->getResult(0)), ArrayAttr::get(&getContext(), refs), ArrayAttr::get(&getContext(), names),
                                     TypeAttr::get(tableType), fb.getI32IntegerAttr(0));
            fb.create<func::ReturnOp>(d->getLoc());
            std::string text;
            {
               llvm::raw_string_ostream os(text);
               im->print(os);
            }
            inputsJson.push_back(llvm::json::Object{{"table", inName}, {"root", idx}, {"module", text}, {"columns", std::move(colsJson)}});
            ex.inputNodes.emplace(d, llvm::json::Value(llvm::json::Object{{"op", "scan"}, {"extern", true}, {"table", inName}, {"columns", std::move(scanCols)}, {"filters", llvm::json::Array{}}}));
            ex.inputCols[d] = cols;
            inputClosures.push_back(std::move(closure));
         }
         llvm::json::Value planJson = ex.plan(root);
         if (ex.failOp) {
            ex.failOp->emitError(ex.failMsg);
            return signalPassFailure();
         }
         // output columns = produced by the subtree and referenced outside it
         llvm::SetVector<tuples::Column*> prod;
         llvm::DenseMap<tuples::Column*, tuples::ColumnDefAttr> defs;
         ex.produced(root, prod, defs);
         llvm::SmallPtrSet<tuples::Column*, 32> needed;
         auto inInput = [&](Operation* op) {
            for (auto& closure : inputClosures)
               if (closure.contains(op)) return true;
            return false;
         };
         module.walk([&](Operation* op) {
            if (sub.contains(op) || inInput(op)) return;
            // skip ops nested inside subtree ops (their regions) and inside the CPU-side inputs below the subtree
            for (Operation* p = op->getParentOp(); p; p = p->getParentOp())
               if (sub.contains(p) || inInput(p)) return;
            for (NamedAttribute na : op->getAttrs())
               na.getValue().walk([&](tuples::ColumnRefAttr r) { needed.insert(&r.getColumn()); });
         });
         // the consumer of the root: the query result itself (the executor's table is the answer, in its order), or
         // CPU operators, which scan the hand-off table in parallel and so must not depend on its row order
         dbq::ResultOp resultOp;
         if (root->getResult(0).hasOneUse()) resultOp = dyn_cast<dbq::ResultOp>(*root->getResult(0).getUsers().begin());
         if (!resultOp && (isa<dbq::SortOp>(root) || isa<dbq::TopKOp>(root) || isa<dbq::LimitOp>(root))) {
            root->emitError("a device subtree that ends in sort/topk/limit must feed the query result directly (the hand-off does not keep the row order)");
            return signalPassFailure();
         }
         std::string tableName = prefix + std::to_string(idx++);
         llvm::json::Array outCols;
         NamedAttrList scanCols, tableCols;
         for (tuples::Column* c : prod) {
            if (!needed.contains(c)) continue;
            tuples::ColumnDefAttr def = defs.count(c) ? defs[c] : colManager.createDef(c);
            std::string key = colKey(def);
            std::string arrowName = key;
            for (char& ch : arrowName)
               if (!isalnum(static_cast<unsigned char>(ch))) ch = '_';
            auto [ty, nul] = typeInfo(c->type);
            outCols.push_back(llvm::json::Object{{"name", arrowName}, {"col", key}, {"type", ty}, {"nullable", nul}});
            scanCols.append(arrowName, colManager.createDef(c));
            tableCols.append(arrowName, TypeAttr::get(c->type));
         }
         if (outCols.empty()) {
            root->emitError("device subtree produces no column that is used downstream");
            return signalPassFailure();
         }
         // replace the subtree by a scan of the external table
         OpBuilder b(root);
         auto scan = b.create<dbq::ScanOp>(root->getLoc(), root->getResult(0).getType(), b.getStringAttr(tableName),
                                           scanCols.getDictionary(&getContext()), lingodb::runtime::DatasourceRestrictionProperty{},
                                           dbq::ScanStrategyAttr::get(&getContext(), dbq::ScanStrategy::full));
         scan->setAttr("extern", b.getUnitAttr());
         root->getResult(0).replaceAllUsesWith(scan.getResult());
         OpBuilder tb(module.getBody(), module.getBody()->begin());
         tb.create<dbq::TableOp>(root->getLoc(), tableName, tableCols.getDictionary(&getContext()), ArrayAttr(), DictionaryAttr(), ArrayAttr(), StringAttr());
         // erase the subtree: users before their operands (a dbq.tmp is reached through each of its consumers)
         std::vector<Operation*> order;
         llvm::SmallPtrSet<Operation*, 16> seen;
         std::function<void(Operation*)> visit = [&](Operation* op) {
            if (!sub.contains(op) || !seen.insert(op).second) return;
            for (Value v : op->getOperands()) visit(v.getDefiningOp());
            order.push_back(op); // post-order: operands first
         };
         visit(root);
         for (auto it = order.rbegin(); it != order.rend(); ++it) {
            (*it)->dropAllReferences();
         }
         for (auto it = order.rbegin(); it != order.rend(); ++it) {
            if (sub.contains(*it)) (*it)->erase();
         }
         // the CPU operators that fed the subtree now run as input queries: remove them here once nothing uses them
         for (auto& closure : inputClosures) {
            bool progress = true;
            while (progress) {
               progress = false;
               for (Operation* o : llvm::make_early_inc_range(closure)) {
                  if (!o->use_empty()) continue;
                  closure.erase(o);
                  o->erase();
                  progress = true;
               }
            }
         }
         llvm::json::Object rootJson{{"table", tableName}, {"output", std::move(outCols)}, {"plan", std::move(planJson)}};
         if (resultOp) {
            llvm::json::Array rcols, rnames;
            for (Attribute a : resultOp.getCols()) rcols.push_back(colKey(cast<tuples::ColumnRefAttr>(a)));
            for (Attribute a : resultOp.getColumns()) rnames.push_back(cast<StringAttr>(a).getValue().str());
            rootJson["final"] = llvm::json::Object{{"cols", std::move(rcols)}, {"names", std::move(rnames)}};
         }
         rootsJson.push_back(std::move(rootJson));
      }
      if (!planOut.empty() || jsonOut) {
         // storage decisions of the base tables (dbq.table attributes) for the executor
         llvm::json::Object tablesJson;
         module.walk([&](dbq::TableOp t) {
            llvm::json::Object o;
            if (auto sp = t.getStringPredicates()) o["string_predicates"] = sp->str();
            if (auto rs = t->getAttrOfType<StringAttr>("residency")) o["residency"] = rs.getValue().str();
            if (auto sb = t.getSortBy()) {
               llvm::json::Array arr;
               for (Attribute x : *sb) arr.push_back(cast<StringAttr>(x).getValue());
               o["sort_by"] = std::move(arr);
            }
            if (!o.empty()) tablesJson[t.getSymName()] = std::move(o);
         });
         llvm::json::Value plans(llvm::json::Object{{"version", 1}, {"tables", std::move(tablesJson)}, {"roots", std::move(rootsJson)}, {"inputs", std::move(inputsJson)}});
         if (jsonOut) {
            llvm::raw_string_ostream ss(*jsonOut);
            ss << plans;
         }
         if (!planOut.empty()) {
            std::error_code ec;
            llvm::raw_fd_ostream os(planOut, ec);
            if (ec) {
               module.emitError("cannot write " + planOut + ": " + ec.message());
               return signalPassFailure();
            }
            os << llvm::formatv("{0:2}", plans) << "\n";
         }
      }
   }
};

} // namespace

std::unique_ptr<mlir::Pass> dbq::createDeviceCutPass(std::string* jsonOut) {
   return std::make_unique<DeviceCutPass>(jsonOut);
}
void dbq::registerDeviceCutPass() {
   ::mlir::registerPass([]() -> std::unique_ptr<::mlir::Pass> { return createDeviceCutPass(nullptr); });
}
