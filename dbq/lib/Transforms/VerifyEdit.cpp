// dbq-verify-edit: is the module a legal edit of a start plan? The rules of proto/struct_verify.py, on the IR
// instead of on its text. A candidate may differ from the start plan in decisions (closed attributes) and in the
// place of the movable operators (filters, maps, cross products, inner joins); everything else is semantics.
//
//   dbq-opt --dbq-verify-edit="start=START.mlir" CANDIDATE.mlir -o /dev/null
//
// prints one `dbq-verify: rule N: ...` line per problem on stderr and fails if there is any.
//
// Signatures. An operator is compared by the text MLIR prints for a detached copy of it from which the decisions
// and the estimates were removed, the key pairs and the pushed-down restrictions sorted, and whose operands print as
// unknown values: what is left is the operator's kind, its semantic attributes and its regions with region-local
// numbering. Columns read and defined come from the attributes themselves (ColumnRefAttr / ColumnDefAttr), not from
// the text.
#include "dbq/IR/DBQOps.h"
#include "dbq/Transforms/Passes.h"

#include "lingodb/compiler/Dialect/DB/IR/DBDialect.h"
#include "lingodb/compiler/Dialect/DB/IR/DBOps.h"
#include "lingodb/compiler/Dialect/RelAlg/IR/RelAlgDialect.h"
#include "lingodb/compiler/Dialect/RelAlg/IR/RelAlgOps.h"
#include "lingodb/compiler/Dialect/TupleStream/TupleStreamDialect.h"
#include "lingodb/compiler/Dialect/TupleStream/TupleStreamOps.h"

#include "mlir/Dialect/Func/IR/FuncOps.h"
#include "mlir/IR/BuiltinOps.h"
#include "mlir/Parser/Parser.h"
#include "mlir/Pass/Pass.h"
#include "llvm/Support/raw_ostream.h"

#include <algorithm>
#include <functional>
#include <map>
#include <memory>
#include <set>
#include <string>
#include <unordered_map>
#include <vector>

using namespace mlir;

namespace {
using namespace lingodb::compiler::dialect;

const char* const estimateAttrs[] = {"rows", "total_rows", "selectivity", "evaluationCost", "rows_actual"};
// decisions legal on every operator (placement and the device engine's own), with their closed value sets
const std::map<std::string, std::set<std::string>> commonDecisions = {
   {"device", {"gpu"}},
   {"gpu_exec", {"cub", "fused_jit"}},
   {"agg_strategy", {"hash", "shared_warp", "sort_reduce"}},
   {"block_threads", {"64", "128", "256", "512"}},
   {"sm_blocks", {"1", "2", "4", "6", "12", "24"}},
   {"probe_filter", {"bitmap", "none"}},
   {"residency", {"vram", "pinned_stream", "host"}},
};
// The operator table (generated from proto/optable.py, which the Python verifier and the schedule layer read too):
// per operator kind its class and the columns it hands up.
struct OpRow {
   const char* cls;
   const char* hands;
};
const std::map<std::string, OpRow> opTable = {
#define DBQ_OP(KEY, CLS, HANDS) {KEY, {CLS, HANDS}},
#define DBQ_OP_UNKNOWN(CLS, HANDS)
#include "dbq/Transforms/OpTable.inc"
#undef DBQ_OP
#undef DBQ_OP_UNKNOWN
};
const OpRow unknownRow = {
#define DBQ_OP(KEY, CLS, HANDS)
#define DBQ_OP_UNKNOWN(CLS, HANDS) CLS, HANDS
#include "dbq/Transforms/OpTable.inc"
#undef DBQ_OP
#undef DBQ_OP_UNKNOWN
};

using Counter = std::map<std::string, int>;

std::string str(Attribute a) {
   std::string s;
   llvm::raw_string_ostream os(s);
   os << a;
   return os.str();
}

struct Node {
   Operation* op = nullptr;
   std::string kind;                // "scan", "join", ...
   std::string joinKind;            // "inner", "semi", ... (joins only)
   std::string name;                // for messages: kind and position in the module
   std::string sig;                 // semantic signature
   std::string cmpSig;              // inner joins: without the keys and without a pure equality predicate
   std::set<std::string> defs, refs;
   std::vector<std::string> lkeys, rkeys;
   bool hasKeys = false;
   std::vector<std::pair<std::string, std::string>> conj; // column equalities enforced by the first region
   bool pureEq = false;             // ... and the region is nothing else
   std::vector<Node*> in;           // defining operator of each operand
   bool unused = false;             // a result without a user
};

void collectColumns(Attribute a, std::set<std::string>& defs, std::set<std::string>& refs) {
   if (!a) return;
   if (auto d = dyn_cast<tuples::ColumnDefAttr>(a)) {
      defs.insert(str(d.getName()));
      collectColumns(d.getFromExisting(), defs, refs);
   } else if (auto r = dyn_cast<tuples::ColumnRefAttr>(a)) {
      refs.insert(str(r.getName()));
   } else if (auto s = dyn_cast<relalg::SortSpecificationAttr>(a)) {
      refs.insert(str(s.getAttr().getName()));
   } else if (auto arr = dyn_cast<ArrayAttr>(a)) {
      for (Attribute x : arr) collectColumns(x, defs, refs);
   } else if (auto dict = dyn_cast<DictionaryAttr>(a)) {
      for (auto na : dict) collectColumns(na.getValue(), defs, refs);
   }
}

std::vector<std::string> columnNames(Attribute a) {
   std::vector<std::string> out;
   if (auto arr = dyn_cast_or_null<ArrayAttr>(a))
      for (Attribute x : arr)
         if (auto r = dyn_cast<tuples::ColumnRefAttr>(x)) out.push_back(str(r.getName()));
   return out;
}

/// The column equalities the first region enforces: its returned value is such an equality or a conjunction that
/// contains it. `pure`: the region computes nothing else.
void conjuncts(Operation* op, std::vector<std::pair<std::string, std::string>>& out, bool& pure) {
   pure = false;
   if (op->getNumRegions() == 0 || op->getRegion(0).empty()) return;
   Block& block = op->getRegion(0).front();
   if (block.empty()) return;
   auto ret = dyn_cast<tuples::ReturnOp>(&block.back());
   if (!ret || ret.getResults().size() != 1) return;
   std::set<Operation*> eqs, ands, used;
   bool other = false;
   for (Operation& o : block) {
      if (isa<tuples::GetColumnOp>(o) || isa<tuples::ReturnOp>(o)) continue;
      if (auto cmp = dyn_cast<db::CmpOp>(&o); cmp && cmp.getPredicate() == db::DBCmpPredicate::eq) {
         eqs.insert(&o);
      } else if (isa<db::AndOp>(o)) {
         ands.insert(&o);
      } else {
         other = true;
      }
   }
   bool allColumnEqualities = true;
   std::vector<Value> stack{ret.getResults()[0]};
   while (!stack.empty()) {
      Value v = stack.back();
      stack.pop_back();
      Operation* d = v.getDefiningOp();
      if (d && ands.count(d)) {
         used.insert(d);
         for (Value x : d->getOperands()) stack.push_back(x);
         continue;
      }
      if (d && eqs.count(d)) {
         auto cmp = cast<db::CmpOp>(d);
         auto l = dyn_cast_or_null<tuples::GetColumnOp>(cmp.getLeft().getDefiningOp());
         auto r = dyn_cast_or_null<tuples::GetColumnOp>(cmp.getRight().getDefiningOp());
         if (l && r) {
            used.insert(d);
            out.emplace_back(str(l.getAttr().getName()), str(r.getAttr().getName()));
            continue;
         }
      }
      allColumnEqualities = false;
   }
   std::set<Operation*> all = eqs;
   all.insert(ands.begin(), ands.end());
   pure = !other && allColumnEqualities && !out.empty() && used == all;
}

std::string printDetached(Operation* op) {
   std::string s;
   llvm::raw_string_ostream os(s);
   op->print(os, OpPrintingFlags().useLocalScope());
   return os.str();
}

ArrayAttr sortedStrings(ArrayAttr a) {
   std::vector<Attribute> v(a.begin(), a.end());
   std::stable_sort(v.begin(), v.end(), [](Attribute x, Attribute y) { return str(x) < str(y); });
   return ArrayAttr::get(a.getContext(), v);
}

/// key pairs as a set: both lists reordered by (left, right)
void sortKeyPairs(Operation* op, StringRef leftName, StringRef rightName) {
   auto l = op->getAttrOfType<ArrayAttr>(leftName), r = op->getAttrOfType<ArrayAttr>(rightName);
   if (!l || !r || l.size() != r.size()) return;
   std::vector<std::pair<Attribute, Attribute>> pairs;
   for (size_t i = 0; i < l.size(); ++i) pairs.emplace_back(l[i], r[i]);
   auto name = [](Attribute a) { auto c = dyn_cast<tuples::ColumnRefAttr>(a); return c ? str(c.getName()) : str(a); };
   std::stable_sort(pairs.begin(), pairs.end(), [&](auto& x, auto& y) {
      return std::make_pair(name(x.first), name(x.second)) < std::make_pair(name(y.first), name(y.second));
   });
   std::vector<Attribute> ls, rs;
   for (auto& [a, b] : pairs) {
      ls.push_back(a);
      rs.push_back(b);
   }
   op->setAttr(leftName, ArrayAttr::get(op->getContext(), ls));
   op->setAttr(rightName, ArrayAttr::get(op->getContext(), rs));
}

/// A detached copy without decisions and estimates, printed. `innerShape`: for an inner join also without its keys
/// and, when its predicate is nothing but column equalities, without that predicate (rule 2 checks the equalities).
std::string signature(const Node& n, bool innerShape) {
   Operation* c = n.op->clone();
   for (const char* a : estimateAttrs) c->removeAttr(a);
   for (auto& [key, values] : commonDecisions) c->removeAttr(key);
   if (auto j = dyn_cast<dbq::JoinOp>(c)) {
      j.setStrategy(dbq::JoinStrategy::hash);
      j.setBuild(dbq::Side::left);
      for (const char* a : {"nulls_equal", "index", "table"}) c->removeAttr(a);
      sortKeyPairs(c, "left_keys", "right_keys");
      if (innerShape) {
         c->removeAttr("left_keys");
         c->removeAttr("right_keys");
         if (n.pureEq) {
            Block& block = c->getRegion(0).front();
            while (!block.empty()) block.back().erase();
            OperationState st(c->getLoc(), tuples::ReturnOp::getOperationName());
            block.push_back(Operation::create(st));
         }
      }
   } else if (auto t = dyn_cast<dbq::TopKOp>(c)) {
      t.setStrategy(dbq::TopKStrategy::heap);
   } else if (isa<dbq::ScanOp>(c)) {
      c->removeAttr("virtual");
      if (auto pd = c->getAttrOfType<ArrayAttr>("pushdown")) c->setAttr("pushdown", sortedStrings(pd)); // the order is a decision
   } else if (isa<dbq::TableOp>(c)) {
      c->removeAttr("string_predicates");
   } else if (isa<dbq::ResultOp>(c)) {
      c->removeAttr("workers");
   } else if (isa<dbq::GroupJoinOp>(c)) {
      c->removeAttr("nulls_equal");
      sortKeyPairs(c, "leftCols", "rightCols");
   }
   std::string s = printDetached(c);
   c->destroy();
   // the result names of the copy are local (%0, %1): drop the left-hand side
   if (n.op->getNumResults() > 0) {
      auto eq = s.find(" = ");
      if (eq != std::string::npos && s.rfind('%', 0) == 0) s = s.substr(eq + 3);
   }
   return s;
}

struct Plan {
   std::vector<std::unique_ptr<Node>> nodes;
   bool hasResult = false;
   std::vector<std::string> foreign; // operations of the query function that are not dbq operators
};

Plan analyze(ModuleOp module) {
   Plan plan;
   std::unordered_map<Operation*, Node*> byOp;
   std::vector<Operation*> top;
   for (Operation& o : *module.getBody()) {
      if (isa<dbq::DBQDialect>(o.getDialect())) top.push_back(&o);
      if (auto f = dyn_cast<func::FuncOp>(&o); f && !f.isExternal())
         for (Operation& x : f.getBody().front()) {
            if (isa<dbq::DBQDialect>(x.getDialect())) top.push_back(&x);
            else if (!isa<func::ReturnOp>(x)) plan.foreign.push_back(x.getName().getStringRef().str());
         }
   }
   size_t pos = 0;
   for (Operation* op : top) {
      auto n = std::make_unique<Node>();
      n->op = op;
      n->kind = op->getName().stripDialect().str();
      n->name = "dbq." + n->kind + " #" + std::to_string(pos++);
      if (auto j = dyn_cast<dbq::JoinOp>(op)) {
         n->joinKind = dbq::stringifyJoinKind(j.getKind()).str();
         n->name += " (" + n->joinKind + ")";
         if (op->getAttr("left_keys") && op->getAttr("right_keys")) {
            n->hasKeys = true;
            n->lkeys = columnNames(op->getAttr("left_keys"));
            n->rkeys = columnNames(op->getAttr("right_keys"));
         }
      } else if (isa<dbq::GroupJoinOp>(op)) {
         n->hasKeys = true;
         n->lkeys = columnNames(op->getAttr("leftCols"));
         n->rkeys = columnNames(op->getAttr("rightCols"));
      }
      if (isa<dbq::ResultOp>(op)) plan.hasResult = true;
      op->walk([&](Operation* x) {
         for (auto na : x->getAttrs()) collectColumns(na.getValue(), n->defs, n->refs);
      });
      for (auto& d : n->defs) n->refs.erase(d);
      conjuncts(op, n->conj, n->pureEq);
      for (Value r : op->getResults())
         if (r.use_empty()) n->unused = true;
      n->sig = signature(*n, false);
      n->cmpSig = n->kind == "join" && n->joinKind == "inner" ? signature(*n, true) : n->sig;
      byOp[op] = n.get();
      plan.nodes.push_back(std::move(n));
   }
   for (auto& n : plan.nodes)
      for (Value v : n->op->getOperands()) {
         Operation* d = v.getDefiningOp();
         auto it = d ? byOp.find(d) : byOp.end();
         n->in.push_back(it == byOp.end() ? nullptr : it->second);
      }
   return plan;
}

const OpRow& rowOf(const Node& n) {
   auto it = opTable.find(n.kind == "join" ? "join/" + n.joinKind : n.kind);
   return it == opTable.end() ? unknownRow : it->second;
}

// leaf, unary, join, pjoin or fence; a preserved-side join without exactly two operands is a fence
std::string classOf(const Node& n) {
   std::string c = rowOf(n).cls;
   return c == "pjoin" && n.in.size() != 2 ? "fence" : c;
}

std::vector<size_t> fencedOperands(const Node& n) {
   std::vector<size_t> all;
   for (size_t i = 0; i < n.in.size(); ++i) all.push_back(i);
   std::string c = classOf(n);
   if (c == "fence") return all;
   if (c == "pjoin") return {1};
   return {};
}

/// Equivalence classes (two or more columns) of the equalities of inner-join keys and of the predicates of inner
/// joins and filters, canonically printed.
std::string partition(const std::vector<const Node*>& nodes) {
   std::map<std::string, std::string> parent;
   std::function<std::string(const std::string&)> find = [&](const std::string& x) -> std::string {
      auto it = parent.find(x);
      if (it == parent.end()) {
         parent[x] = x;
         return x;
      }
      if (it->second == x) return x;
      std::string r = find(it->second);
      parent[x] = r;
      return r;
   };
   auto unite = [&](const std::string& a, const std::string& b) {
      std::string ra = find(a), rb = find(b);
      if (ra != rb) parent[ra] = rb;
   };
   for (const Node* n : nodes) {
      bool inner = n->kind == "join" && n->joinKind == "inner";
      if (inner && n->hasKeys)
         for (size_t i = 0; i < std::min(n->lkeys.size(), n->rkeys.size()); ++i) unite(n->lkeys[i], n->rkeys[i]);
      if (inner || n->kind == "filter")
         for (auto& [a, b] : n->conj) unite(a, b);
   }
   std::map<std::string, std::set<std::string>> classes;
   std::vector<std::string> names;
   for (auto& [x, p] : parent) names.push_back(x);
   for (auto& x : names) classes[find(x)].insert(x);
   std::set<std::string> printed;
   for (auto& [root, members] : classes) {
      if (members.size() < 2) continue;
      std::string s;
      for (auto& m : members) s += (s.empty() ? "" : ",") + m;
      printed.insert(s);
   }
   std::string out;
   for (auto& s : printed) out += s + ";";
   return out;
}

struct Verifier {
   std::vector<std::string> problems;
   void problem(int rule, const std::string& text) { problems.push_back("rule " + std::to_string(rule) + ": " + text); }

   // ---- rule 3: child regions ----
   std::unordered_map<const Node*, Counter> sigMemo;
   const Counter& subtreeSigs(const Node* n) { // signatures below n, once per path (as struct_verify counts them)
      auto it = sigMemo.find(n);
      if (it != sigMemo.end()) return it->second;
      Counter c;
      for (const Node* d : n->in) {
         if (!d) continue;
         c[d->cmpSig] += 1;
         for (auto& [s, k] : subtreeSigs(d)) c[s] += k;
      }
      return sigMemo[n] = c;
   }
   void below(const Node* n, std::set<const Node*>& seen, std::vector<const Node*>& out) {
      if (!n || !seen.insert(n).second) return;
      out.push_back(n);
      for (const Node* d : n->in) below(d, seen, out);
   }
   std::map<std::string, std::multiset<std::string>> fenceState(const Plan& plan) {
      std::map<std::string, std::multiset<std::string>> out;
      for (auto& n : plan.nodes) {
         auto fenced = fencedOperands(*n);
         if (fenced.empty()) continue;
         std::string sides;
         for (size_t k : fenced) {
            const Node* d = n->in[k];
            Counter cnt;
            std::vector<const Node*> sub;
            if (d) {
               cnt[d->cmpSig] += 1;
               for (auto& [s, c] : subtreeSigs(d)) cnt[s] += c;
               std::set<const Node*> seen;
               below(d, seen, sub);
            }
            for (auto& [s, c] : cnt) sides += s + "\x01" + std::to_string(c) + "\x02";
            sides += "\x03" + partition(sub) + "\x04";
         }
         out[n->sig].insert(sides);
      }
      return out;
   }

   // ---- rule 5 ----
   std::unordered_map<const Node*, std::set<std::string>> availMemo;
   const std::set<std::string>& available(const Node* n) {
      auto it = availMemo.find(n);
      if (it != availMemo.end()) return it->second;
      std::set<std::string> out;
      auto add = [&](const std::set<std::string>& s) { out.insert(s.begin(), s.end()); };
      const Node* left = !n->in.empty() ? n->in[0] : nullptr;
      const std::string rule = rowOf(*n).hands;   // the operator table
      if (rule == "defs") {
         add(n->defs);
      } else if (rule == "groupby+defs") {
         for (auto& c : columnNames(n->op->getAttr("group_by_cols"))) out.insert(c);
         add(n->defs);
      } else if (rule == "left+defs+rightkeys") {
         if (left) add(available(left));
         add(n->defs);
         out.insert(n->rkeys.begin(), n->rkeys.end()); // the right keys of a groupjoin stay readable
      } else if (rule == "left+defs") {
         if (left) add(available(left));
         add(n->defs);
      } else if (rule == "refs") {
         add(n->refs);
      } else if (rule == "renamed") {
         // A rename hands up the new names and hides the ones it renames: both results of a dbq.tmp carry the same
         // column names, and the rename above one of them is what tells the two streams apart (TPC-DS Q64: a tree
         // that joined the renamed stream with the other one on `hd_demo_sk = hd_demo_sk` returned 0 rows for 29).
         if (left)
            for (auto& c : available(left))
               if (!n->refs.count(c)) out.insert(c);
         add(n->defs);
      } else { // "inputs", "inputs+defs"
         for (const Node* d : n->in)
            if (d) add(available(d));
         add(n->defs);
      }
      return availMemo[n] = out;
   }
   std::vector<std::string> availability(const Plan& plan) {
      std::vector<std::string> out;
      for (auto& n : plan.nodes) {
         if (n->kind == "table" || n->kind == "scan") continue;
         std::set<std::string> have;
         for (const Node* d : n->in)
            if (d) have.insert(available(d).begin(), available(d).end());
         std::string miss;
         for (auto& r : n->refs)
            if (!have.count(r)) miss += (miss.empty() ? "" : ", ") + r;
         if (!miss.empty()) out.push_back(n->name + " reads columns its inputs do not produce: " + miss);
         if (n->hasKeys && n->in.size() == 2 && n->in[0] && n->in[1]) {
            for (auto& k : n->lkeys)
               if (!available(n->in[0]).count(k)) out.push_back(n->name + ": left key " + k + " is not produced by the left operand");
            for (auto& k : n->rkeys)
               if (!available(n->in[1]).count(k)) out.push_back(n->name + ": right key " + k + " is not produced by the right operand");
         }
         // a column handed up by both operands names two streams: what reads it, here or above, is ambiguous
         if ((n->kind == "join" || n->kind == "groupjoin" || n->kind == "crossproduct") && n->in.size() == 2 && n->in[0] && n->in[1]) {
            const auto& a = available(n->in[0]);
            for (auto& c : available(n->in[1]))
               if (a.count(c)) {
                  out.push_back(n->name + ": both operands produce " + c);
                  break;
               }
         }
      }
      return out;
   }

   // ---- rule 2, the NULL-equality flags ----
   static void nullsEqual(const Plan& plan, Counter& set, int& absent) {
      for (auto& n : plan.nodes) {
         if (n->kind != "join" && n->kind != "groupjoin") continue;
         auto ne = n->op->getAttrOfType<ArrayAttr>("nulls_equal");
         if (!ne) {
            if (n->kind == "groupjoin" || (n->hasKeys && !n->lkeys.empty())) ++absent;
            continue;
         }
         // the flags go with their key pairs (a reordered key list with the vector left as it is moves NULL = NULL)
         bool any = false;
         std::vector<std::string> flags;
         size_t k = 0;
         for (Attribute a : ne) {
            auto i = dyn_cast<IntegerAttr>(a);
            int64_t v = i ? i.getInt() : 1;
            any |= v != 0;
            std::string pair = ne.size() == n->lkeys.size() && ne.size() == n->rkeys.size() ? n->lkeys[k] + " = " + n->rkeys[k] : "? = ?";
            flags.push_back(pair + ": " + std::to_string(v));
            ++k;
         }
         std::sort(flags.begin(), flags.end());
         std::string vec;
         for (auto& f : flags) vec += f + ", ";
         if (any) set[n->sig + " || nulls_equal = " + vec] += 1;
      }
   }

   // ---- rule 9 ----
   static Counter indexJoins(const Plan& plan) {
      Counter out;
      for (auto& n : plan.nodes) {
         auto j = dyn_cast<dbq::JoinOp>(n->op);
         if (j && j.getStrategy() == dbq::JoinStrategy::index_nl) out[indexJoinKey(*n)] += 1;
      }
      return out;
   }

   /// An index nested-loop join as kind, index, table, key pairs, build side and the scans of that table it reads.
   static std::string indexJoinKey(const Node& node) {
      const Node* n = &node;
      {
         auto j = cast<dbq::JoinOp>(n->op);
         std::string table = j.getTable() ? j.getTable()->str() : "", index = j.getIndex() ? j.getIndex()->str() : "";
         std::vector<std::pair<std::string, std::string>> pairs;
         for (size_t i = 0; i < std::min(n->lkeys.size(), n->rkeys.size()); ++i) pairs.emplace_back(n->lkeys[i], n->rkeys[i]);
         std::sort(pairs.begin(), pairs.end());
         std::string key = n->joinKind + "|" + index + "|" + table + "|";
         for (auto& [a, b] : pairs) key += a + "=" + b + ",";
         key += "|" + dbq::stringifySide(j.getBuild()).str() + "|";
         std::vector<std::string> scans;
         for (size_t k = 0; k < n->in.size(); ++k) {
            const Node* d = n->in[k];
            auto scan = d ? dyn_cast<dbq::ScanOp>(d->op) : dbq::ScanOp();
            if (!scan || scan.getTableIdentifier() != table) continue;
            scans.push_back(d->sig + (d->op->hasAttr("virtual") ? "|virtual|" : "|read|") + std::to_string(k));
         }
         std::sort(scans.begin(), scans.end());
         for (auto& s : scans) key += s + ";";
         return key;
      }
   }

   /// Rule 9, the check: is this index nested-loop join one the plan's own declarations allow? Empty if so.
   /// The engine replaces the scan on the build (left) side by lookups in the index, with the join's left keys as the
   /// index key. So: an inner join; its left operand is a scan of `table` that nothing else reads and that has no
   /// pushed-down restriction (the lookup would drop it); `index` is declared on that table's dbq.table; the left keys
   /// are that scan's columns for exactly the index's key columns; and the join reads no other column of that scan
   /// in its predicate (the condition LingoDB's optimizer has for its own index joins).
   static std::string indexProblem(const Node& n, const std::map<std::string, DictionaryAttr>& declared) {
      auto j = cast<dbq::JoinOp>(n.op);
      std::string table = j.getTable() ? j.getTable()->str() : "", index = j.getIndex() ? j.getIndex()->str() : "";
      if (n.joinKind != "inner") return "a " + n.joinKind + " join does not probe an index";
      const Node* d = n.in.empty() ? nullptr : n.in[0];
      auto scan = d ? dyn_cast<dbq::ScanOp>(d->op) : dbq::ScanOp();
      if (!scan || scan.getTableIdentifier() != table) return "its left operand is not a scan of " + table;
      if (!scan.getRestriction().filterDescription.empty() || d->op->hasAttr("pushdown")) return "the probed scan of " + table + " has a pushed-down restriction, which an index lookup drops";
      if (!scan.getResult().hasOneUse()) return "the probed scan of " + table + " has another reader";
      auto it = declared.find(table);
      ArrayAttr cols = it == declared.end() ? ArrayAttr() : dyn_cast_or_null<ArrayAttr>(it->second.get(index));
      if (!cols) return "dbq.table @" + table + " declares no index " + index;
      std::map<std::string, std::string> base; // column of the scan -> column of the table
      for (auto c : scan.getColumns())
         if (auto def = dyn_cast<tuples::ColumnDefAttr>(c.getValue())) base[str(def.getName())] = c.getName().str();
      std::multiset<std::string> keyCols, indexCols;
      for (auto& k : n.lkeys) {
         auto b = base.find(k);
         if (b == base.end()) return "its key " + k + " is not a column of the probed scan";
         keyCols.insert(b->second);
      }
      for (Attribute c : cols)
         if (auto s = dyn_cast<StringAttr>(c)) indexCols.insert(s.getValue().str());
      if (keyCols != indexCols) return "its keys are not exactly the key columns of " + index;
      std::set<std::string> keys(n.lkeys.begin(), n.lkeys.end());
      for (auto& r : n.refs)
         if (d->defs.count(r) && !keys.count(r)) return "its predicate reads " + r + ", a column of the probed scan that is not an index key";
      return "";
   }

   static std::string shortSig(const std::string& sig) {
      std::string s = sig.substr(0, sig.find('\n'));
      return s.size() > 180 ? s.substr(0, 180) + "..." : s;
   }

   void decisions(const Plan& cand) {
      for (auto& n : cand.nodes) {
         for (auto& [key, values] : commonDecisions) {
            Attribute a = n->op->getAttr(key);
            if (!a) continue;
            std::string v;
            if (auto s = dyn_cast<StringAttr>(a)) v = s.getValue().str();
            else if (auto i = dyn_cast<IntegerAttr>(a)) v = std::to_string(i.getInt());
            else v = str(a);
            if (!values.count(v)) problem(0, n->name + ": decision " + key + " = " + v + " is not one of its values");
         }
      }
   }

   void run(ModuleOp startModule, ModuleOp candModule) {
      Plan S = analyze(startModule), C = analyze(candModule);
      if (C.nodes.empty() || !C.hasResult) {
         problem(0, "the candidate has no dbq operators / no dbq.result");
         return;
      }
      decisions(C);
      // rule 1: the multiset of semantic signatures
      Counter cs, cc;
      for (auto& n : S.nodes) cs[n->cmpSig] += 1;
      for (auto& n : C.nodes) cc[n->cmpSig] += 1;
      for (auto& [sig, k] : cs)
         if (cc[sig] < k) problem(1, "missing or altered semantic operator (x" + std::to_string(k - cc[sig]) + "): " + shortSig(sig));
      for (auto& [sig, k] : cc)
         if (cs[sig] < k) problem(1, "operator not in the start plan (x" + std::to_string(k - cs[sig]) + "): " + shortSig(sig));
      // rule 2: the key equalities of the whole plan
      auto all = [](const Plan& p) {
         std::vector<const Node*> v;
         for (auto& n : p.nodes) v.push_back(n.get());
         return v;
      };
      if (partition(all(S)) != partition(all(C))) problem(2, "inner-join key equalities changed: start " + partition(all(S)) + " | candidate " + partition(all(C)));
      // rule 4: every result is used, and the plan is made of dbq operators only (a relalg operator between two of
      // them would be outside every rule)
      for (auto& f : C.foreign) problem(4, "operation " + f + " is not a dbq operator");
      for (auto& n : C.nodes)
         for (const Node* d : n->in)
            if (!d) problem(4, n->name + ": an operand is not the result of a dbq operator");
      for (auto& n : C.nodes)
         if (n->unused) problem(4, n->name + ": a result is never used (operator effectively deleted)");
      if (!problems.empty()) return; // the remaining rules assume a complete candidate

      // rule 3: child regions (fences)
      auto fs = fenceState(S), fc = fenceState(C);
      for (auto& [sig, sides] : fs) {
         auto it = fc.find(sig);
         if (it == fc.end() || it->second != sides) problem(3, "operators or key equalities moved across " + shortSig(sig));
      }
      // rule 5: availability (a start plan that does not pass is refused)
      Verifier sv;
      auto startAvail = sv.availability(S);
      for (auto& p : startAvail) problem(5, "the start plan does not pass the availability check: " + p);
      if (startAvail.empty())
         for (auto& p : availability(C)) problem(5, p);
      // rule 6: one definition per column
      if (!dbq::verifyColumnDefinitions(startModule)) problem(6, "the start plan defines a column in two branches");
      if (!dbq::verifyColumnDefinitions(candModule)) problem(6, "a column is defined in two branches");
      // rule 2, the NULL-equality flags: nulls_equal is semantics
      Counter setS, setC;
      int absentS = 0, absentC = 0;
      nullsEqual(S, setS, absentS);
      nullsEqual(C, setC, absentC);
      if (setS != setC) problem(2, "nulls_equal changed (NULL = NULL semantics of a join are not a decision)");
      if (absentC > absentS) problem(2, "a join lost its nulls_equal attribute");
      // rule 9: an index nested-loop join is one of the start plan's, or one the declared indexes allow
      std::map<std::string, DictionaryAttr> declared;
      for (auto& n : C.nodes)
         if (auto tb = dyn_cast<dbq::TableOp>(n->op); tb && tb.getIndexes()) declared[tb.getSymName().str()] = *tb.getIndexes();
      Counter is = indexJoins(S), seen;
      for (auto& n : C.nodes) {
         auto j = dyn_cast<dbq::JoinOp>(n->op);
         if (!j || j.getStrategy() != dbq::JoinStrategy::index_nl) continue;
         std::string key = indexJoinKey(*n);
         if (++seen[key] <= is[key]) continue; // kept from the start plan
         std::string why = indexProblem(*n, declared);
         if (!why.empty()) problem(9, "an index nested-loop join is neither a join of the start plan nor allowed by the declared indexes (" + why + "): " + key.substr(0, 160));
      }
   }
};

struct VerifyEditPass : public PassWrapper<VerifyEditPass, OperationPass<ModuleOp>> {
   MLIR_DEFINE_EXPLICIT_INTERNAL_INLINE_TYPE_ID(VerifyEditPass)
   VerifyEditPass() = default;
   VerifyEditPass(const VerifyEditPass& o) : PassWrapper(o) {}
   Option<std::string> start{*this, "start", llvm::cl::desc("the start plan (dbq module) the input is an edit of"), llvm::cl::init("")};

   StringRef getArgument() const override { return "dbq-verify-edit"; }
   StringRef getDescription() const override { return "check that the module differs from the start plan only in decisions and in the place of movable operators"; }
   void getDependentDialects(DialectRegistry& registry) const override {
      registry.insert<dbq::DBQDialect, relalg::RelAlgDialect, db::DBDialect, tuples::TupleStreamDialect>();
   }

   void runOnOperation() override {
      ModuleOp cand = getOperation();
      std::vector<std::string> problems;
      if (!dbq::verifyEdit(start, cand, problems)) {
         for (auto& p : problems) llvm::errs() << "dbq-verify: " << p << "\n";
         signalPassFailure();
      }
   }
};
} // namespace

bool dbq::verifyEdit(const std::string& startPath, mlir::ModuleOp candidate, std::vector<std::string>& problems) {
   ParserConfig config(candidate.getContext());
   OwningOpRef<ModuleOp> startModule = parseSourceFile<ModuleOp>(startPath, config);
   if (!startModule) {
      problems.push_back("rule 0: cannot parse the start plan " + startPath);
      return false;
   }
   Verifier v;
   v.run(*startModule, candidate);
   problems = v.problems;
   return problems.empty();
}

std::unique_ptr<mlir::Pass> dbq::createVerifyEditPass() { return std::make_unique<VerifyEditPass>(); }
void dbq::registerVerifyEditPass() {
   ::mlir::registerPass([]() -> std::unique_ptr<::mlir::Pass> { return createVerifyEditPass(); });
}
