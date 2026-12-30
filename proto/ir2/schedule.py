#!/usr/bin/env python3
"""dbq v2, the schedule side: the decisions of a plan as an object of their own, and the only thing an edit can write.

A plan is semantics plus a schedule. The semantics are the operators of the optimizer's plan with their predicates,
keys and columns (proto/ir2/plan.py reads them as regions with named leaves). The schedule says how each region is
arranged and how each operator is run:

    workers 12                                   worker threads of the plan
    order mc [2 1 3]                             the scan `mc` evaluates its restrictions in this order; the numbers are
                                                 positions in the alphabetical list of its restrictions
    tree ((ct f2(f1(mc))) (t (it mi_idx) : build=right) : strategy=index_nl index="title.pk" table="title")
                                                 the arrangement of one region, the one that has exactly these leaves:
                                                   name          a leaf (a scan, or a fence seen from above)
                                                   name(X)       the filter, map or semi/anti/... join `name` over X
                                                   (X Y)         an inner join of X and Y; after `:` its decisions
                                                                 (build, strategy, index, table, on=[a.x=b.y, ...])
                                                   X | Y | Z     the same as ((X Y) Z): a left-deep order without
                                                                 nesting; `: ...` after an item decides that join
                                                 A filter, a map or such a join that the tree does not mention is put at
                                                 the lowest place where the columns it reads exist. Join keys are derived
                                                 from the key equalities of the region unless `on=` gives them.
    keys gj1 [2 1]                               the named operator `gj1` compares its key pairs in this order; the numbers are
                                                 positions in the alphabetical list of its pairs (inner joins: `on=` of the tree)
    set semi1 build = right                      any other decision of a named operator
    set (ct mc t) build = right                  a decision of the inner join that joins exactly these leaves in the
                                                 arrangement (the plan's, or the tree this schedule gives), without
                                                 rewriting the tree

Names are those of plan.py: they belong to the query, not to one printed plan, so a schedule written against the plan
of one machine applies to the plan another optimizer run produced, or is refused. Nothing in this language can write
a predicate, a column or an operator.

    schedule_of(plan)          the schedule a plan has (complete: every region with a join or a movable operator)
    apply(reference_ir, text)  the plan the reference plan becomes under a schedule; ScheduleError if the schedule is
                               not legal for it. With check (the default) the result is passed to the verifier
                               (proto/judge.py: the check proven sound in Lean) against the reference plan, so nothing
                               leaves here that the verifier does not accept. The tuning loop passes check=False and
                               asks the verifier itself, so that a rejection is told apart from a refused schedule.

    python proto/ir2/schedule.py show PLAN.mlir            # print its schedule, with the names
    python proto/ir2/schedule.py apply PLAN.mlir SCHED.txt # print the plan under the schedule
"""
from __future__ import annotations

import re
import sys
from collections import Counter
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
sys.path.insert(0, str(Path(__file__).resolve().parent.parent))
import patch as pt  # noqa: E402
import struct_verify as sv  # noqa: E402
from plan import Plan, Region, T, cls, hands_up, long, short  # noqa: E402


class ScheduleError(Exception):
    """The schedule is not legal for the plan; the message is meant for whoever wrote the schedule."""


# ---------------------------------------------------------------------------------------------------- text of a tree
_TOK = re.compile(r'[\w$#~.]+\(|\(|\)|:|=|\||"[^"]*"|\[[^\]]*\]|[^\s()=:|\[\]"]+')


def parse_tree(expr: str) -> T:
    toks = _TOK.findall(expr)
    pos = 0

    def need(tok: str) -> None:
        nonlocal pos
        if pos < len(toks) and tok == ")" and toks[pos] == ":":
            raise ScheduleError("`: key=value` follows a join `(X Y`, inside its parentheses; it cannot follow a leaf or an operator like `f1(...)`")
        if pos >= len(toks) or toks[pos] != tok:
            raise ScheduleError(f"expected `{tok}` in the tree" + (f", found `{toks[pos]}`" if pos < len(toks) else ", it ends early"))
        pos += 1

    def decisions_of(n: T) -> None:
        """`: key=value ...` up to the closing parenthesis or the next `|`, into the join n."""
        nonlocal pos
        pos += 1
        while pos < len(toks) and toks[pos] not in (")", "|"):
            k = toks[pos]
            if pos + 2 >= len(toks) or toks[pos + 1] != "=":
                raise ScheduleError(f"after `:` come `key=value` pairs, found `{k}`")
            v = toks[pos + 2]
            pos += 3
            if k == "on":
                pairs = [p.strip() for p in v.strip("[]").split(",") if p.strip()]
                if not all(p.count("=") == 1 for p in pairs):
                    raise ScheduleError("on=[...] takes pairs `a.x=b.y`")
                n.on = [(long(a.strip()), long(b.strip())) for a, b in (p.split("=") for p in pairs)]
            else:
                n.dec[k] = v

    def bare_join(n: T) -> bool:   # `((X Y) : build=right)` and `f((X Y) : build=right)`: the decisions of the join inside
        return pos < len(toks) and toks[pos] == ":" and n.kind == "join" and not n.dec and n.on is None

    def chain(left: T) -> T:
        """`X | Y | Z`: every `|` joins what stands before it with the next item, so a left-deep order needs no nesting.
        `: key=value` after an item are the decisions of the join that item closes."""
        nonlocal pos
        while pos < len(toks) and toks[pos] == "|":
            pos += 1
            left = T("join", kids=[left, node()])
            if pos < len(toks) and toks[pos] == ":":
                decisions_of(left)
        return left

    def node() -> T:
        nonlocal pos
        if pos >= len(toks):
            raise ScheduleError("the tree ends early")
        t = toks[pos]
        if len(t) > 1 and t.endswith("("):
            pos += 1
            kid = node()
            if bare_join(kid):
                decisions_of(kid)
            kid = chain(kid)
            need(")")
            return T("un", t[:-1], kids=[kid])
        if t == "(":
            pos += 1
            left = node()
            if pos < len(toks) and toks[pos] == "|":   # a chain inside parentheses
                n = chain(left)
                need(")")
                return n
            if pos < len(toks) and toks[pos] == ")":   # parentheses around one subtree
                pos += 1
                return left
            n = left if bare_join(left) else T("join", kids=[left, node()])
            if pos < len(toks) and toks[pos] == ":":
                decisions_of(n)
            n = chain(n)
            need(")")
            return n
        if t == ":":
            raise ScheduleError("`: key=value` follows a join `(X Y`, inside its parentheses; it cannot follow a leaf or an operator like `f1(...)`")
        if t in (")", "=", "|") or t.startswith("[") or t.startswith('"'):
            raise ScheduleError(f"unexpected `{t}` in the tree")
        pos += 1
        return T("leaf", t)

    n = chain(node())
    if pos != len(toks):
        raise ScheduleError(f"the tree has text after its end: {' '.join(toks[pos:])[:60]}")
    return n


def _decs(t: T, need_on) -> str:
    decs = []
    if t.dec.get("build", "left") != "left":
        decs.append(f"build={t.dec['build']}")
    default = "hash" if t.on else "nested_loop"
    strategy = t.dec.get("strategy", default)
    if strategy != default:
        decs.append(f"strategy={strategy}")
    decs += [f"{k}={v}" for k, v in t.dec.items() if k not in ("build", "strategy") and (k not in ("index", "table") or strategy == "index_nl")]
    if t.on and need_on(t):
        decs.append("on=[" + ", ".join(f"{short(a)}={short(b)}" for a, b in t.on) + "]")
    return " ".join(decs)


def show(t: T, need_on=lambda j: False) -> str:
    if t.kind == "leaf":
        return t.name
    if t.kind == "un":
        return f"{t.name}({show(t.kids[0], need_on)})"
    decs = _decs(t, need_on)
    return f"({show(t.kids[0], need_on)} {show(t.kids[1], need_on)}" + (" : " + decs if decs else "") + ")"


def show_chain(t: T, need_on=lambda j: False, top: bool = True) -> str:
    """The same arrangement with every left-deep run of joins written `X | Y | Z` (parse_tree reads both forms)."""
    if t.kind == "leaf":
        return t.name
    if t.kind == "un":
        return f"{t.name}({show_chain(t.kids[0], need_on)})"
    spine, node = [], t
    while node.kind == "join":
        spine.append(node)
        node = node.kids[0]
    parts = [show_chain(node, need_on, False)]
    for j in reversed(spine):
        decs = _decs(j, need_on)
        parts.append(show_chain(j.kids[1], need_on, False) + (" : " + decs if decs else ""))
    return " | ".join(parts) if top else "(" + " | ".join(parts) + ")"


# ------------------------------------------------------------------------------------------- key equalities of a region
class Keys:
    """The key equalities of a region as classes of columns (what a schedule must not change), and the rule that derives
    the key list of a join from them."""

    def __init__(self, plan: Plan, reg: Region):
        self.pairs = plan.region_keys(reg)
        parent: dict[str, str] = {}

        def find(x):
            parent.setdefault(x, x)
            while parent[x] != x:
                parent[x] = parent[parent[x]]
                x = parent[x]
            return x
        for a, b, _ in self.pairs:
            parent[find(a)] = find(b)
        groups: dict[str, set[str]] = {}
        for x in list(parent):
            groups.setdefault(find(x), set()).add(x)
        self.classes = [frozenset(g) for g in groups.values() if len(g) > 1]
        self.class_of = {c: g for g in self.classes for c in g}
        self.flag: dict[frozenset, bool] = {}
        self.mixed = False                       # a class with both kinds of equality cannot be re-keyed
        for a, _, f in self.pairs:
            g = self.class_of.get(a)
            if g is not None:
                self.mixed |= g in self.flag and self.flag[g] != f
                self.flag[g] = f
        self.templates = [list(zip(*j.op.keys)) for j in reg.tree.joins() if j.op.kind == "join" and j.op.keys]

    def cls(self, col: str) -> frozenset:
        return self.class_of.get(col, frozenset({col}))

    def derive(self, av_l: set[str], av_r: set[str], own: list[tuple[str, str]] | None) -> list[tuple[str, str]]:
        """One key pair for every class that has a column on both sides. Which column of a class is used and the order
        of a composite key are decisions; without `on=` they follow the reference plan: the join of the same two inputs
        if there is one (`own`), else the first join keyed on the same classes."""
        spanning = [c for c in self.classes if (c & av_l) and (c & av_r)]
        template = None
        for cand in ([own] if own else []) + self.templates:
            if cand and {self.cls(a) for a, _ in cand} == set(spanning):
                template = cand
                break
        if template is None:
            template = [kp for t in self.templates for kp in t]
        done, out = [], []
        for a, b in template:
            c = self.cls(a)
            if c in spanning and c not in done:
                done.append(c)
                cl, cr = c & av_l, c & av_r
                out.append((a if a in cl else (b if b in cl else sorted(cl)[0]), b if b in cr else (a if a in cr else sorted(cr)[0])))
        for c in sorted(spanning, key=sorted):
            if c not in done:
                done.append(c)
                out.append((sorted(c & av_l)[0], sorted(c & av_r)[0]))
        return out


# ------------------------------------------------------------------------------------------------- reading a schedule
def key_pairs(op: sv.Op) -> list[str]:
    """The key pairs of a named operator that has a key list (a semi/anti/... join with `on` keys, a groupjoin), as
    `a.x=b.y` in the order the operator compares them. Inner joins are not named: their keys are `on=` of the tree."""
    if op.kind == "groupjoin":
        m = sv._GJ_KEYS.search(op.text.splitlines()[0])
        lk, rk = (m.group(2).split(","), m.group(3).split(",")) if m else ([], [])
    elif op.kind == "join" and op.keys:
        lk, rk = op.keys
    else:
        return []
    return [f"{short(a.strip())}={short(b.strip())}" for a, b in zip(lk, rk)]


def settable(op: sv.Op) -> list[str]:
    """The decisions a `set` line may give an operator: those the verifier knows for its kind (struct_verify's
    DECISION_RES) and the common ones. A groupjoin has no build side; `nulls_equal` and `virtual` go with other things."""
    pats = sv.DECISION_RES.get(op.kind, []) + sv.COMMON_DECISION_RES
    names = [re.search(r"[a-z_]+", p.replace("\\b", "")).group(0) for p in pats]
    return [n for n in names if n not in ("nulls_equal", "virtual")]


def settable_common() -> list[str]:
    return [re.search(r"[a-z_]+", p.replace("\\b", "")).group(0) for p in sv.COMMON_DECISION_RES]


def canonical_order(items: list[str]) -> list[int]:
    """The evaluation order of a scan's restrictions as positions in their alphabetical list (1-based)."""
    canon, used, out = sorted(items), set(), []
    for it in items:
        k = next(i for i, c in enumerate(canon) if c == it and i not in used)
        used.add(k)
        out.append(k + 1)
    return out


def schedule_of(plan: Plan, ref: Plan | None = None, complete: bool = False) -> str:
    """The schedule of `plan`.

    With `ref` (the reference plan it will be applied to) the text is relative to it: key lists are written out only
    where the reference plan's rule would derive other ones, and `set` / `keys` lines only for decisions that differ
    from it. With `complete` nothing is left to a reference: every join carries its key list and every decision of a
    named operator is written, so the text gives the same plan on every arrangement of the same query."""
    from plan import _COMMON_DECISIONS, _JOIN_DECISIONS, _SCAN_DECISIONS, decisions
    lines = []
    m = re.search(r"\bworkers = (\d+)", plan.root.text)
    if m:
        lines.append(f"workers {m.group(1)}")
    for o in plan.ops:
        if o.kind == "scan" and len(plan.restrictions(o)) >= 2:
            lines.append(f"order {plan.name[id(o)]} [{' '.join(map(str, canonical_order(plan.restrictions(o))))}]")
    base = ref or plan
    for reg in plan.regions:
        if reg.tree.kind == "leaf":
            continue
        breg = None if complete else base.region_of(reg.leaf_names())
        need_on = lambda j: True  # noqa: E731
        if breg is not None:
            keys = Keys(base, breg)
            own = {(frozenset(x.name for x in j.kids[0].leaves()), frozenset(x.name for x in j.kids[1].leaves())): j.on for j in breg.tree.joins()}
            av = _Avail(plan)

            def need_on(j, keys=keys, own=own, av=av):
                sides = (frozenset(x.name for x in j.kids[0].leaves()), frozenset(x.name for x in j.kids[1].leaves()))
                got = keys.derive(av(j.kids[0]), av(j.kids[1]), own.get(sides))
                if j.op is not None and j.op.kind == "join" and not j.op.keys:   # an equality kept in the predicate has no order and no sides
                    return sorted(tuple(sorted(x)) for x in got) != sorted(tuple(sorted(x)) for x in j.on)
                return got != j.on
        lines.append("tree " + show(reg.tree, need_on))
    ks = _JOIN_DECISIONS + _COMMON_DECISIONS
    for name, o in plan.named.items():
        if o.kind == "result":
            continue
        if o.kind == "scan":      # a scan's decisions beside the order of its restrictions: where it runs (2.0)
            other = ref.named.get(name) if ref is not None and not complete else None
            sk = _COMMON_DECISIONS + _SCAN_DECISIONS
            mine, theirs = decisions(o, sk), (decisions(other, sk) if other is not None else {})
            if complete or other is not None:
                lines += [f"set {name} {k} = {v}" for k, v in mine.items() if theirs.get(k) != v]
            continue
        other = ref.named.get(name) if ref is not None and not complete else None
        if ref is not None and not complete and other is None:
            continue
        kp = key_pairs(o)
        if len(kp) >= 2 and (other is None and (complete or ref is None) or other is not None and key_pairs(other) != kp):
            lines.append(f"keys {name} [{' '.join(map(str, canonical_order(kp)))}]")
        mine, theirs = decisions(o, ks), (decisions(other, ks) if other is not None else {})
        if other is None and not complete:
            continue                       # the plan's own schedule, relative to itself: nothing to say
        lines += [f"set {name} {k} = {v}" for k, v in mine.items() if theirs.get(k) != v]
    return "\n".join(lines) + "\n"


def canonical(plan: Plan) -> dict:
    """The decisions of a plan in a form that depends on nothing else: per region its arrangement with every join
    written build side first, per scan the order of its restrictions, and the remaining decisions per named operator.
    Two plans of one query with the same canonical form are the same plan up to the order of lines."""
    from plan import _COMMON_DECISIONS, _SCAN_DECISIONS, decisions

    def tree(t: T):
        if t.kind == "leaf":
            return t.name
        if t.kind == "un":
            return (t.name, tree(t.kids[0]))
        a, b = tree(t.kids[0]), tree(t.kids[1])
        if t.dec.get("build", "left") == "right":
            a, b = b, a
        strategy = t.dec.get("strategy", "hash" if t.on else "nested_loop")
        return ("join", a, b, strategy, t.dec.get("index", "") if strategy == "index_nl" else "", tuple(tuple(sorted(x)) for x in (t.on or [])),
                tuple(sorted((k, v) for k, v in t.dec.items() if k not in ("build", "strategy", "index", "table"))))
    regions = {" ".join(sorted(r.leaf_names())): tree(r.tree) for r in plan.regions}
    orders = {plan.name[id(o)]: (tuple(plan.restrictions(o)), tuple(sorted(decisions(o, _COMMON_DECISIONS + _SCAN_DECISIONS).items())))
              for o in plan.ops if o.kind == "scan"}
    other = {n: (tuple(sorted(decisions(o, ("strategy", "build", "index", "table", "workers") + _COMMON_DECISIONS).items())), tuple(key_pairs(o)))
             for n, o in plan.named.items() if o.kind != "scan"}
    return {"regions": regions, "orders": orders, "other": other}


class _Avail:
    """What a node of an arrangement hands up (by the operator table)."""

    def __init__(self, plan: Plan):
        self.plan = plan

    def tested(self, t: T) -> set[str]:
        return self.plan.avail(self.plan.by[t.op.operands[1]]) if cls(t.op) == "pjoin" else set()

    def __call__(self, t: T) -> set[str]:
        if t.kind == "leaf":
            return self.plan.avail(t.op)
        if t.kind == "join":
            return self(t.kids[0]) | self(t.kids[1])
        below = self(t.kids[0])
        return hands_up(t.op, [below, self.tested(t)] if cls(t.op) == "pjoin" else [below])

    def need(self, t: T) -> set[str]:
        """The columns a filter, map or pjoin must find below it."""
        return set(t.op.refs) - self.tested(t)


# ------------------------------------------------------------------------------------------------ applying a schedule
def _strip_comment(raw: str) -> str:
    return re.sub(r"(^|\s)#(\s.*)?$", "", raw).strip()


def _statements(text: str):
    """The statements of a schedule: one a line, and a `;` outside a quoted string also ends a statement."""
    for raw in text.splitlines():
        for part in re.split(r';(?=(?:[^"]*"[^"]*")*[^"]*$)', _strip_comment(raw)):
            if part.strip():
                yield part.strip()


def _resolve(plan: Plan, reg: Region, spec: T) -> T:
    """The arrangement a `tree` line asks for, over the operators of the region; operators it leaves out are placed."""
    leaves = {x.name: x for x in reg.tree.leaves()}
    unaries = {x.name: x for x in reg.tree.unaries()}
    seen: Counter = Counter()
    av = _Avail(plan)

    def go(s: T) -> T:
        if s.kind == "leaf":
            if s.name in unaries:
                raise ScheduleError(f"`{s.name}` is an operator over an input: write `{s.name}(...)`")
            seen[s.name] += 1
            x = leaves[s.name]
            return T("leaf", x.name, x.op, x.value)
        if s.kind == "un":
            if s.name not in unaries:
                raise ScheduleError(f"`{s.name}(...)`: this region has no such operator (it has: {', '.join(sorted(unaries)) or 'none'})")
            seen[s.name] += 1
            x = unaries[s.name]
            return T("un", x.name, x.op, x.value, [go(s.kids[0])])
        return T("join", "", None, "", [go(s.kids[0]), go(s.kids[1])], dict(s.dec), s.on)

    t = go(spec)
    twice = [n for n, k in seen.items() if k > 1]
    if twice:
        raise ScheduleError(f"the tree names {', '.join(sorted(twice))} more than once")
    # operators the tree does not mention: at the lowest place where what they read exists
    pending = sorted((u for n, u in unaries.items() if n not in seen), key=lambda u: ({"pjoin": 0, "unary": 1}[cls(u.op)], u.op.kind != "filter", u.name))

    def insert(node: T, u: T, need: set[str]) -> T | None:
        for i, k in enumerate(node.kids):
            if node.kind == "join" and i == 0 and node.dec.get("strategy") == "index_nl" and k.kind == "leaf":
                continue   # the indexed side of an index join is the bare scan: an operator that reads it goes above the join
            r = insert(k, u, need)
            if r is not None:
                node.kids[i] = r
                return node
        return T("un", u.name, u.op, u.value, [node]) if need <= av(node) else None

    while pending:
        for u in pending:
            r = insert(t, u, av.need(u))
            if r is not None:
                t = r
                pending.remove(u)
                break
        else:
            u = pending[0]
            raise ScheduleError(f"`{u.name}` reads {', '.join(short(c) for c in sorted(av.need(u) - av(t))[:4])}, which nothing in this region produces")
    # every operator finds the columns it reads below it
    for u in t.unaries():
        miss = av.need(u) - av(u.kids[0])
        if miss:
            raise ScheduleError(f"`{u.name}` reads {', '.join(short(c) for c in sorted(miss)[:4])}, which is not produced below it in this tree")
    return t


def _set_operands(text: str, new: list[str]) -> str:
    lines = text.split("\n")
    head = lines[0]
    cut = head.find("(%arg")
    pre, post = (head, "") if cut < 0 else (head[:cut], head[cut:])
    eq = pre.find(" = dbq.")
    lhs, rhs = (pre[: eq + 3], pre[eq + 3:]) if eq >= 0 and pre.lstrip().startswith("%") else ("", pre)
    it, count = iter(new), [0]

    def put(part: str) -> str:
        out, k = pt._NAME.subn(lambda m: next(it), part)
        count[0] += k
        return out
    rhs = sv.outside_strings(rhs, put)       # a `%` inside a string literal is no operand
    n = count[0]
    assert n == len(new), (n, new, head[:120])
    lines[0] = lhs + rhs + post
    return "\n".join(lines)


def _join_text(name: str, left: str, right: str, keys: list[tuple[str, str]], flags: list[bool], body: list[str] | None,
               dec: dict[str, str]) -> str:
    strategy = dec.get("strategy", "hash" if keys else "nested_loop")
    build = dec.get("build", "left")
    if build not in ("left", "right"):
        raise ScheduleError("build is left or right")
    on = f"  on [{','.join(a for a, _ in keys)}] = [{','.join(b for _, b in keys)}]" if keys else ""
    tail = f"    }}  strategy = {strategy} build = {build}"
    if keys:
        tail += " attributes {nulls_equal = [" + ", ".join(f"{int(f)} : i8" for f in flags) + "]}"
    seg = pt.Seg([f"    {name} = dbq.join inner {left}, {right}{on} (%arg0: !tuples.tuple){{"] + (body if body is not None else ["      tuples.return"]) + [tail])
    seg.op = sv.Op(kind="join", results=[name], operands=[left, right], text="\n".join(seg.lines))
    sv._annotate(seg.op)
    for k, v in dec.items():
        if k not in ("strategy", "build"):
            try:
                pt._set_attr(seg, k, v)
            except pt.PatchError as e:
                raise ScheduleError(str(e))
    return "\n".join(seg.lines)


_FENCE_TAIL = re.compile(r"^(\s*\})(?:\s+attributes\s+\{(.*)\})?\s*$")


def fence_join_decidable(op: sv.Op) -> bool:
    """A fence whose one outer, semi or anti join, over exactly its two inputs (preserved side first), takes the
    decisions `method` and `build` (`build = "right"`: the tested side is the inner one). Only the PostgreSQL side
    writes such a fence (it marks it with what PostgreSQL chose, `pg_build`), and only it lowers the decisions."""
    return op.kind == "fence" and 'pg_build = "' in op.text.splitlines()[-1]


def fence_join(plan: Plan, names: frozenset):
    """The fence whose join (fence_join_decidable) is over exactly the scans `names`, or None."""
    return next((o for o in plan.ops if fence_join_decidable(o) and plan.scans_below(o) == names), None)


def set_fence_decision(seg, key: str, value: str) -> str:
    v = value.strip().strip('"')
    allowed = sv.DECISION_ENUMS["method"] if key == "method" else {"left", "right"}
    if v not in allowed:
        raise ScheduleError(f"{key} takes one of {', '.join(sorted(allowed))}")
    m = _FENCE_TAIL.match(seg.lines[-1])
    if not m:
        raise ScheduleError("a fence whose last line is not `} attributes {...}`")
    entries = [e.strip() for e in (m.group(2) or "").split(",") if e.strip() and not re.match(rf"{key}\s*=", e.strip())]
    seg.lines[-1] = m.group(1) + " attributes {" + ", ".join(entries + [f'{key} = "{v}"']) + "}"
    pt._refresh(seg)
    return f"{seg.op.results[0] if seg.op.results else 'fence'}: {key} = {v}"


def apply(ref_ir: str, text: str, check: bool = True) -> tuple[str, list[str]]:
    plan = Plan(ref_ir)
    notes: list[str] = []
    targets: dict[int, T] = {}
    join_sets: list[tuple[frozenset, str, str]] = []
    for line in _statements(text):
        head, _, rest = line.partition(" ")
        rest = rest.strip()
        try:
            if head == "workers":
                notes.append(pt._set_attr(plan.seg_of[id(plan.root)], "workers", rest))
            elif head == "order":
                name, _, lst = rest.partition(" ")
                scan = plan.named.get(name)
                if scan is None or scan.kind != "scan":
                    raise ScheduleError(f"order: `{name}` is not a scan of this plan")
                items = plan.restrictions(scan)
                idx = [int(x) for x in re.findall(r"\d+", lst)]
                if sorted(idx) != list(range(1, len(items) + 1)):
                    raise ScheduleError(f"order {name}: a permutation of 1..{len(items)} is needed (the scan has {len(items)} restrictions)")
                canon = sorted(items)
                notes.append(pt._pushdown(plan.seg_of[id(scan)], "[" + ", ".join(canon[i - 1] for i in idx) + "]"))
            elif head == "tree":
                spec = parse_tree(rest)
                names = [x.name for x in spec.leaves()]
                reg = plan.region_of(names)
                if reg is None:
                    known = "; ".join(sorted(" ".join(sorted(r.leaf_names())) for r in plan.regions if r.tree.kind != "leaf"))
                    raise ScheduleError(f"tree: no region of this plan has exactly the leaves {' '.join(sorted(set(names)))} (regions: {known})")
                if len(names) != len(set(names)):
                    raise ScheduleError("tree: a leaf is named more than once")
                if id(reg) in targets:
                    raise ScheduleError("two trees for one region")
                targets[id(reg)] = _resolve(plan, reg, spec)
            elif head == "keys":
                name, _, lst = rest.partition(" ")
                op = plan.named.get(name)
                kp = key_pairs(op) if op is not None else []
                if len(kp) < 2:
                    raise ScheduleError(f"keys: `{name}` is not a named operator with two or more key pairs")
                idx = [int(x) for x in re.findall(r"\d+", lst)]
                if sorted(idx) != list(range(1, len(kp) + 1)):
                    raise ScheduleError(f"keys {name}: a permutation of 1..{len(kp)} is needed (the operator has {len(kp)} key pairs)")
                now = canonical_order(kp)                              # now[i]: canonical position of the pair at place i
                notes.append(pt._keys(plan.seg_of[id(op)], "[" + ", ".join(str(now.index(i) + 1) for i in idx) + "]"))
            elif head == "set" and rest.startswith("("):
                m = re.fullmatch(r"\(([^()]*)\)\s+(\w+)\s*=\s*(.+)", rest)
                if not m or not m.group(1).split():
                    raise ScheduleError(f"set: `set (leaf leaf ...) key = value` for the join over exactly these leaves, got `{rest[:60]}`")
                join_sets.append((frozenset(m.group(1).split()), m.group(2), m.group(3).strip()))
            elif head == "set":
                m = re.fullmatch(r"([\w$#~.]+)\s+(\w+)\s*=\s*(.+)", rest)
                if not m or m.group(1) not in plan.named:
                    raise ScheduleError(f"set: `set NAME key = value` with a named operator, got `{rest[:60]}`")
                op = plan.named[m.group(1)]
                if op.kind == "fence":
                    if fence_join_decidable(op) and m.group(2) in ("method", "build"):
                        notes.append(set_fence_decision(plan.seg_of[id(op)], m.group(2), m.group(3).strip()))
                        continue
                    raise ScheduleError(f"set: `{m.group(1)}` (fence) has no decision `{m.group(2)}`" +
                                        ("; it has: method, build (of its join)" if fence_join_decidable(op) else ""))
                has = settable(op)
                if m.group(2) not in has:
                    what = f"join {op.join_kind}" if op.kind == "join" else op.kind
                    raise ScheduleError(f"set: `{m.group(1)}` ({what}) has no decision `{m.group(2)}`; it has: {', '.join(has) or 'none'}")
                notes.append(pt._set_attr(plan.seg_of[id(op)], m.group(2), m.group(3).strip()))
            else:
                raise ScheduleError(f"`{head}` is not a directive (workers, order, tree, keys, set)")
        except pt.PatchError as e:
            raise ScheduleError(str(e))
    for names, k, v in join_sets:   # after the trees: the join is looked up in the arrangement this schedule gives
        reg = next((r for r in plan.regions if names <= r.leaf_names()), None)
        tree = targets.get(id(reg), reg.tree) if reg is not None else None
        hit = [j for j in tree.joins() if frozenset(x.name for x in j.leaves()) == names] if tree is not None else []
        if not hit:
            fz = fence_join(plan, names)
            if fz is not None:
                if k not in ("method", "build"):
                    raise ScheduleError(f"set ({' '.join(sorted(names))}): this join outside the blocks has the decisions method and build, not `{k}`")
                notes.append(set_fence_decision(plan.seg_of[id(fz)], k, v))
                continue
            raise ScheduleError(f"set ({' '.join(sorted(names))}): no join of the arrangement joins exactly these leaves")
        if k not in ("build", "strategy", "index", "table", "method") + tuple(settable_common()):
            raise ScheduleError(f"set ({' '.join(sorted(names))}): an inner join has no decision `{k}`")
        if k == "build" and v not in ("left", "right"):
            raise ScheduleError("build is left or right")
        hit[0].dec[k] = v
    new_ir = _emit(plan, targets)
    if check:
        import judge            # the verifier (Lean); imported here, so that the schedule layer loads without it
        problems = judge.problems(ref_ir, new_ir)
        if problems:
            raise ScheduleError("not a legal schedule for this plan: " + problems[0][:300])
    return new_ir, notes


def _emit(plan: Plan, targets: dict[int, T]) -> str:
    out: list[str] = []
    done: dict[int, bool] = {}
    counter = [max((int(x) for x in re.findall(r"%(\d+)", plan.ir)), default=0)]   # new joins get numbers above every name in the module
    region_at = {(id(r.consumer), r.slot): r for r in plan.regions}
    av = _Avail(plan)
    text_of = lambda op: "\n".join(plan.seg_of[id(op)].lines)  # noqa: E731

    def emit_region(reg: Region) -> str:
        tree = targets.get(id(reg), reg.tree)
        keys = Keys(plan, reg)
        preds = [[lines, refs, False] for lines, refs in plan.region_join_preds(reg)]
        ref_joins = {(frozenset(x.name for x in j.kids[0].leaves()), frozenset(x.name for x in j.kids[1].leaves())): j for j in reg.tree.joins()}
        cross = [j for j in reg.tree.joins() if j.op.kind == "crossproduct"]
        # the joins of the plan that keep their equality in the predicate (nested loop): a schedule writes no predicate,
        # but it may run a join on the same equality that way, whatever its two inputs are now, with that join's body
        loops = [j for j in reg.tree.joins() if j.op.kind == "join" and not j.op.keys and j.on]
        taken: set[int] = set()

        def go(t: T) -> str:
            if t.kind == "leaf":
                op = t.op
                if id(op) not in done:
                    done[id(op)] = True
                    if cls(op) == "fence":
                        vals = [emit_region(region_at[(id(op), k)]) for k in range(len(op.operands))]
                        out.append(_set_operands(text_of(op), vals))
                    else:
                        out.append(text_of(op))
                return t.value
            if t.kind == "un":
                v = go(t.kids[0])
                vals = [v, emit_region(region_at[(id(t.op), 1)])] if cls(t.op) == "pjoin" else [v]
                out.append(_set_operands(text_of(t.op), vals))
                return t.op.results[0]
            left, right = go(t.kids[0]), go(t.kids[1])
            av_l, av_r = av(t.kids[0]), av(t.kids[1])
            same = ref_joins.get((frozenset(x.name for x in t.kids[0].leaves()), frozenset(x.name for x in t.kids[1].leaves())))
            own, form = None, "none"
            if same is not None and same.op.kind == "join":
                eqs, pure = sv._conjuncts(same.op.text.splitlines())
                own, form = (list(same.on), "on") if same.op.keys else ((list(eqs), "region") if pure and eqs else ([], "none"))
            if t.on is not None and t.op is None:
                pairs = list(t.on)
                for a, b in pairs:
                    if a not in av_l or b not in av_r:
                        raise ScheduleError(f"on=[{short(a)}={short(b)}]: the first column must come from the left input and the second from the right one")
            elif keys.mixed:
                if own is None:
                    raise ScheduleError("this region has key equalities with and without NULL = NULL on the same columns: its joins cannot be re-arranged")
                pairs = list(own)
            else:
                pairs = keys.derive(av_l, av_r, own)
            body = None
            for p in preds:
                if not p[2] and p[1] <= (av_l | av_r) and not p[1] <= av_l and not p[1] <= av_r:
                    if body is not None:
                        raise ScheduleError("two join predicates would land on one join in this tree")
                    body, p[2] = p[0], True
            if not pairs and body is None:
                if not cross:
                    raise ScheduleError(f"({' '.join(sorted(x.name for x in t.kids[0].leaves()))}) and ({' '.join(sorted(x.name for x in t.kids[1].leaves()))}) "
                                        "have no key equality between them: that would be a cross product, and the plan has none")
                c = cross.pop(0)
                out.append(_set_operands(text_of(c.op), [left, right]))
                return c.op.results[0]
            dec = dict(t.dec)
            if dec.get("strategy", "hash") != "index_nl":
                dec.pop("index", None)
                dec.pop("table", None)
            same_pred = same is not None and same.op.kind == "join" and (
                ([ln.strip() for ln in body] == [ln.strip() for ln in same.op.text.splitlines()[1:-1]]) if body is not None
                else (form in ("on", "region") or [ln.strip() for ln in same.op.text.splitlines()[1:-1]] == ["tuples.return"]))
            unordered = lambda ps: sorted(tuple(sorted(x)) for x in ps)  # noqa: E731
            reuse = same_pred and own is not None and unordered(own) == unordered(pairs) and (
                (form == "on" and sorted(own) == sorted(pairs)) or (form == "region" and dec.get("strategy") == "nested_loop") or form == "none")
            if reuse and id(same) in taken:
                reuse = False
            if not reuse and pairs and body is None and dec.get("strategy") == "nested_loop":
                other = next((j for j in loops if id(j) not in taken and unordered(j.on) == unordered(pairs)), None)
                if other is not None:
                    same, form, own, reuse = other, "region", list(other.on), True
            if reuse:   # the join of the same two inputs on the same keys: its own text, with the decisions asked for
                taken.add(id(same))
                text = _set_operands(text_of(same.op), [left, right])
                if form == "on" and own != pairs:   # the same pairs in another order: a decision (keys are compared in list order)
                    m = re.search(r"\bnulls_equal = \[([^\]]*)\]", text)
                    fl = [x.strip() for x in m.group(1).split(",")] if m else []
                    perm = [own.index(pr) for pr in pairs]
                    text = sv._KEYS.sub(lambda _: f" on [{','.join(a for a, _ in pairs)}] = [{','.join(b for _, b in pairs)}]", text, count=1)
                    if m and len(fl) == len(own):
                        text = text.replace(m.group(0), "nulls_equal = [" + ", ".join(fl[i] for i in perm) + "]", 1)
                seg = pt.Seg(text.split("\n"))
                seg.op = sv.Op(kind="join", results=list(same.op.results), operands=[left, right], text="\n".join(seg.lines))
                sv._annotate(seg.op)
                want = {"build": dec.get("build", "left"), "strategy": dec.get("strategy", "hash" if form == "on" else "nested_loop")}
                want.update({k: v for k, v in dec.items() if k not in want})
                try:
                    for k, v in want.items():
                        pt._set_attr(seg, k, v)
                    if want["strategy"] != "index_nl":
                        for k in ("index", "table"):
                            if re.search(rf"\b{k} = ", "\n".join(seg.lines)):
                                pt._unset_attr(seg, k)
                except pt.PatchError as e:
                    raise ScheduleError(str(e))
                out.append("\n".join(seg.lines))
                return same.op.results[0]
            if pairs and dec.get("strategy", "hash") == "nested_loop":
                raise ScheduleError("strategy=nested_loop needs a join of the plan that compares these columns in its predicate (a nested-loop join "
                                    "of the plan may be kept on its equality; no other join can be turned into one)")
            counter[0] += 1
            name = f"%{counter[0]}"
            out.append(_join_text(name, left, right, pairs, [keys.flag.get(keys.cls(a), False) for a, _ in pairs], body, dec))
            return name

        root = go(tree)
        lost = [p for p in preds if not p[2]]
        if lost:
            from view import expressions
            lines, refs, _ = lost[0]
            need = ", ".join(short(c) for c in sorted(refs))
            raise ScheduleError(f"the join predicate `{(', '.join(expressions(lines)) or '?')[:120]}` reads {need}: some join of the tree must have "
                                "all of them below it, with a column on each side (an operator that produces one of them must stay below that join)")
        return root

    root_op = plan.root
    vals = [emit_region(region_at[(id(root_op), k)]) for k in range(len(root_op.operands))]
    out.append(_set_operands(text_of(root_op), vals))
    first = next(i for i, s in enumerate(plan.segs) if s.op is not None and s.op.kind != "table")
    last = max(i for i, s in enumerate(plan.segs) if s.op is not None and s.op.kind != "table")
    head = [ln for s in plan.segs[:first] for ln in s.lines]
    tail = [ln for s in plan.segs[last + 1:] for ln in s.lines]
    return "\n".join(head + out + tail) + "\n"


def describe(plan: Plan) -> str:
    """The names of a plan, for whoever writes a schedule: every leaf and every movable operator with what it is."""
    L = []
    for o in plan.ops:
        n = plan.name.get(id(o))
        if not n:
            continue
        if o.kind == "scan":
            items = plan.restrictions(o)
            canon = sorted(items)
            L.append(f"{n}: scan of {re.search(r'table_identifier = .([^,}}]+?).[,}}]', o.text).group(1)}"
                     + ("; restrictions " + ", ".join(f"{i + 1}: {c}" for i, c in enumerate(canon)) if items else ""))
        else:
            L.append(f"{n}: {o.short()[:110]}")
    return "\n".join(L) + "\n"


def main(argv: list[str]) -> int:
    if len(argv) >= 3 and argv[1] == "show":
        p = Plan(sv.dedupe_columns(Path(argv[2]).read_text())[0])
        sys.stdout.write(describe(p) + "\n" + schedule_of(p))
        return 0
    if len(argv) >= 4 and argv[1] == "apply":
        try:
            ir, notes = apply(sv.dedupe_columns(Path(argv[2]).read_text())[0], Path(argv[3]).read_text())
        except ScheduleError as e:
            print(f"schedule refused: {e}", file=sys.stderr)
            return 1
        sys.stdout.write(ir)
        return 0
    print(__doc__)
    return 2


if __name__ == "__main__":
    sys.exit(main(sys.argv))
