#!/usr/bin/env python3
"""dbq v2, what the writer of a schedule reads: a plan without its IR text.

The schedule language names operators and arranges regions; it cannot write a predicate, a key or a column. So its
writer (a person, a rule, a model) needs no MLIR: this module prints, from a plan,

  the names      every scan with its table, size and numbered restrictions; every operator a tree can place (filter,
                 map, semi/anti/... join) with its predicate as an expression; every fixed point (aggregate, sort, ...)
  the regions    per region its leaves, its key equalities, the `tree` line it has now, and that arrangement as an
                 outline with the rows of every node: the optimizer's estimate, and the measured count when the plan
                 was executed with tuple counting (`rows`: operator -> count, see rows_of)
  the rest       the other lines of the plan's schedule (workers, order, keys, set)

Everything here is description: nothing of it is read back. A wrong word in an expression printed here cannot change
a plan, because the plan is only ever built by schedule.apply from the reference plan's own operators.

    python proto/ir2/view.py PLAN.mlir [ANNOTATED.mlir]
"""
from __future__ import annotations

import re
import struct
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
sys.path.insert(0, str(Path(__file__).resolve().parent.parent))
import struct_verify as sv  # noqa: E402
from plan import Plan, T, attr_lines, cls, short  # noqa: E402
from schedule import Keys, canonical_order, fence_join_decidable, key_pairs, schedule_of, show, show_chain  # noqa: E402

_NUM = r"(0x[0-9A-Fa-f]{16}|-?\d[\d.]*(?:e[+-]?\d+)?)"
_CMP = {"eq": "=", "neq": "<>", "lt": "<", "lte": "<=", "gt": ">", "gte": ">=", "isa": "IS NOT DISTINCT FROM"}
_ARITH = {"db.add": "+", "db.sub": "-", "db.mul": "*", "db.div": "/", "db.mod": "%"}
_THROUGH = {"db.cast", "db.as_nullable", "db.nullable_get_val", "db.derive_truth", "arith.extui", "arith.trunci", "arith.sitofp"}


def number(text: str, key: str) -> float | None:
    """An attribute printed as a float (decimal, or the bit pattern MLIR prints for a double) or as an integer."""
    m = re.search(rf"\b{key} = {_NUM} : (?:f64|i64)", text)
    if not m:
        return None
    v = m.group(1)
    return struct.unpack(">d", bytes.fromhex(v[2:]))[0] if v.startswith("0x") else float(v)


def n(v: float | None) -> str:
    return "?" if v is None else f"{int(round(v)):,}"


def expressions(lines: list[str]) -> list[str]:
    """The values a region returns, as expressions over columns (for reading: nothing parses them back)."""
    env: dict[str, str] = {}
    rets: list[str] = []
    for ln in lines:
        s = ln.strip()
        if s.startswith("tuples.return"):
            rets = [env.get(a, a) for a in re.findall(r"%[\w.]+", s.split(" : ")[0])]
            continue
        m = re.match(r"(%[\w.]+)(?::\d+)? = ([\w.]+)\s*(.*)$", s)
        if not m:
            continue
        name, kind, rest = m.groups()
        a = [env.get(x, x) for x in re.findall(r"%[\w.]+", rest)]
        if kind == "db.constant":
            c = re.match(r"\((.*)\) : ", rest)
            v = c.group(1) if c else rest
            env[name] = "'" + v[1:-1] + "'" if v.startswith('"') else v.split(" : ")[0]
        elif kind == "tuples.getcol":
            c = sv._COLREF.search(rest)
            env[name] = short(c.group(0)) if c else rest
        elif kind == "db.compare" and len(a) == 2:
            env[name] = f"{a[0]} {_CMP.get(rest.split()[0], rest.split()[0])} {a[1]}"
        elif kind in ("db.and", "db.or") and a:
            env[name] = "(" + f" {kind[3:].upper()} ".join(a) + ")"
        elif kind == "db.not" and a:
            env[name] = f"NOT ({a[0]})"
        elif kind == "db.runtime_call":
            fn = re.match(r'"(\w+)"', rest)
            fn = fn.group(1) if fn else "call"
            env[name] = f"{a[0]} LIKE {a[1]}" if fn == "Like" and len(a) == 2 else f"{fn}({', '.join(a)})"
        elif kind == "db.between" and len(a) == 3:
            lo = ">=" if "lowerInclusive : true" in rest else ">"
            hi = "<=" if "upperInclusive : true" in rest else "<"
            env[name] = f"({a[0]} {lo} {a[1]} AND {a[0]} {hi} {a[2]})"
        elif kind == "db.oneof" and a:
            env[name] = f"{a[0]} IN ({', '.join(a[1:])})"
        elif kind == "db.isnull" and a:
            env[name] = f"{a[0]} IS NULL"
        elif kind == "db.null":
            env[name] = "NULL"
        elif kind in _ARITH and len(a) == 2:
            env[name] = f"({a[0]} {_ARITH[kind]} {a[1]})"
        elif kind in _THROUGH and a:
            env[name] = a[0]
        elif kind == "scf.if" and a:
            env[name] = f"CASE WHEN {a[0]} ... END"
        elif kind == "arith.select" and len(a) == 3:
            env[name] = f"CASE WHEN {a[0]} THEN {a[1]} ELSE {a[2]} END"
        else:
            env[name] = f"{kind.split('.')[-1]}({', '.join(a)})"
    return rets


def predicate(op: sv.Op, limit: int = 300) -> str:
    e = expressions(op.text.splitlines()[1:-1])
    s = ", ".join(e)
    s = s[1:-1] if len(e) == 1 and s.startswith("(") and s.endswith(")") and s.count("(") == 1 else s
    return s if len(s) <= limit else s[: limit - 4] + " ..."


def rows_of(plan: Plan, annotated_ir: str) -> dict[int, float]:
    """Measured rows per operator of `plan` (by id), read from the same plan printed with `rows_actual` attributes."""
    ann = [o for o in sv.parse(annotated_ir) if o.kind != "table"]
    out: dict[int, float] = {}
    if len(ann) != len(plan.ops) or any(a.kind != o.kind or a.results != o.results for a, o in zip(ann, plan.ops)):
        return out                       # not the same plan text: no measured rows rather than rows of other operators
    for a, o in zip(ann, plan.ops):
        v = number(attr_lines(a), "rows_actual")
        if v is not None:
            out[id(o)] = v
    return out


_PG_METHOD = {"hash": "hash join", "merge": "merge join", "merge_materialize": "merge join over a materialized inner side",
              "nested_loop": "nested loop (the inner side read again for every outer row)",
              "nested_loop_materialize": "nested loop over a materialized inner side",
              "nested_loop_memoize": "nested loop with a cache of inner results (memoize)"}
_PG_ACCESS = {"seq": "a sequential scan", "index": "an index scan", "index_only": "an index-only scan", "bitmap": "a bitmap heap scan"}


def _info(op: sv.Op | None, key: str) -> str | None:
    """A read-only attribute an engine side wrote (pg_method, pg_access, ...), or a decision `key` set on the operator."""
    if op is None:
        return None
    m = re.search(rf'\b{key} = "([^"]*)"', op.text)
    return m.group(1) if m else None


def _table(op: sv.Op) -> str:
    m = re.search(r'table_identifier = "([^"]+)"', op.text)
    return m.group(1) if m else "?"


def indexes(plan: Plan) -> dict[str, dict[str, list[str]]]:
    """The indexes the plan's tables declare: table -> index -> key columns."""
    out: dict[str, dict[str, list[str]]] = {}
    for s in plan.segs:
        if s.op is not None and s.op.kind == "table":
            head = s.lines[0]
            t = re.search(r"dbq\.table @([\w$]+)", head)
            m = re.search(r"\bindexes = \{(.*?\])\}", head)
            if t and m:
                out[t.group(1)] = {k.strip('"'): re.findall(r'"([^"]+)"', v) for k, v in re.findall(r'("?[\w.$]+"?) = \[([^\]]*)\]', m.group(1))}
    return out


def _fence_line(plan: Plan, op: sv.Op) -> str:
    head = op.text.splitlines()[0].strip()
    head = re.sub(r"^%[\w.:#]+ = ", "", head)
    head = re.sub(r"\(\{[^{}]*\}\)|\{type = [^{}]*\}", "", head)
    head = re.sub(r"\s*\(%arg\d+.*$", "", head).replace("dbq.", "")
    head = re.sub(r"@([\w$]+)::@([\w$]+)", r"\1.\2", head)
    head = re.sub(r"\s*\{rows[^{}]*\}", "", head)
    head = re.sub(r"\s+%[\w.#]+,?", "", head)                 # its inputs are the regions listed below
    lines = op.text.splitlines()
    if head == "fence" and len(lines) > 1 and (m := re.match(r"\s*%[\w.]+ = relalg\.(.*)$", lines[1])):
        # LingoDB's own operator in the body of the fence (a set operation, a window function, a mark join)
        body = re.sub(r"\(\{[^{}]*\}\)|\{type = [^{}]*\}", "", m.group(1))
        body = re.sub(r"\s*\(%arg\d+.*$", "", body)
        body = re.sub(r"@([\w$]+)::@([\w$]+)", r"\1.\2", body)
        body = re.sub(r"\s+%[\w.#]+,?", "", body)
        head = "fence over " + re.sub(r"\s+", " ", body).strip()
    return head[:150]


def view(plan: Plan, rows: dict[int, float] | None = None, ref: Plan | None = None) -> str:
    """The plan for the writer of a schedule. `rows`: measured rows (rows_of). `ref`: the plan schedules are applied
    to, when it is another arrangement than `plan` (the `tree` lines shown are then relative to it)."""
    rows = rows or {}
    measured = bool(rows)
    idx = indexes(plan)
    region_no = {id(r): k for k, r in enumerate([r for r in plan.regions if r.tree.kind != "leaf"], 1)}
    tested = {id(r.consumer): r for r in plan.regions if r.slot == 1 and cls(r.consumer) == "pjoin"}
    consumers: dict[int, int] = {}
    for o in plan.ops:
        for v in o.operands:
            consumers[id(plan.by[v])] = consumers.get(id(plan.by[v]), 0) + 1

    def count(op: sv.Op | None) -> str:
        if op is None:
            return ""
        est = number(attr_lines(op), "rows")
        if measured:
            return f"{n(rows[id(op)])} rows" if id(op) in rows else "not counted"
        return f"~{n(est)} rows" if est is not None else ""

    L = ["### Scans (the leaves)"]
    for o in plan.ops:
        if o.kind != "scan":
            continue
        name, table, items = plan.name[id(o)], _table(o), plan.restrictions(o)
        line = f"- `{name}`: table {table}, {n(number(o.text, 'total_rows'))} rows"
        if items:
            canon, now = sorted(items), canonical_order(items)
            line += "; restrictions " + "; ".join(f"{i + 1}: {c.strip().strip(chr(34))}" for i, c in enumerate(canon))
            if len(items) >= 2:
                line += f" (evaluated now in the order [{' '.join(map(str, now))}])"
            line += f"; after them {count(o)}" if count(o) else ""
        for iname, cols in sorted(idx.get(table, {}).items()):
            if not items and consumers.get(id(o), 0) == 1:
                line += f'; index "{iname}" on ({", ".join(f"{name}.{c}" for c in cols)})'
        if _info(o, "pg_access"):
            via = f' through index {_info(o, "pg_index")}' if _info(o, "pg_index") else ""
            line += f"; PostgreSQL reads it now by {_PG_ACCESS.get(_info(o, 'pg_access'), _info(o, 'pg_access'))}{via}"
            if _info(o, "access"):
                line += f"; access set to {_info(o, 'access')}" + (f" through {_info(o, 'access_index')}" if _info(o, "access_index") else "")
            if _info(o, "pg_indexes"):
                line += f"; its indexes: {_info(o, 'pg_indexes')}"
        L.append(line)
    movable = [o for o in plan.ops if cls(o) in ("unary", "pjoin")]
    if movable:
        L += ["", "### Operators a tree places"]
    for o in movable:
        name = plan.name[id(o)]
        if o.kind == "filter":
            L.append(f"- `{name}`: filter {predicate(o)}")
        elif o.kind == "map":
            defs = ", ".join(short(d).split(".")[-1] for d in sorted(o.defs))
            L.append(f"- `{name}`: computes {defs} = {predicate(o)}")
        else:
            reg = tested.get(id(o))
            other = f"`{show(reg.tree)}`" if reg is not None else "its second input"
            kp = key_pairs(o)
            pred = predicate(o)
            dec = " ".join(f"{k}={v}" for k, v in re.findall(r"\b(strategy|build) = (\w+)", attr_lines(o)))
            what = {"semi": "keeps the rows of its input that have a match in", "anti": "keeps the rows of its input that have no match in",
                    "mark": "marks the rows of its input that have a match in", "single": "joins its input with at most one row of",
                    "outer": "joins its input with the rows of (keeping unmatched input rows)"}.get(o.join_kind or "", "joins its input with")
            L.append(f"- `{name}`: {o.join_kind} join, {what} {other}" + (f" on {', '.join(kp)}" if kp else "") + (f" and {pred}" if pred else "")
                     + (f"; now {dec}" if dec else "") + (f"; the other side has {count(plan.by[o.operands[1]])}" if count(plan.by[o.operands[1]]) else ""))
    fences = [o for o in plan.ops if cls(o) == "fence" and o.kind != "result"]
    if fences:
        L += ["", "### Fixed points (nothing moves across them; from above each one is a leaf)"]
    region_at = {(id(r.consumer), r.slot): r for r in plan.regions}

    def input_of(o: sv.Op, slot: int) -> str:
        r = region_at.get((id(o), slot))
        return "?" if r is None else f"`{r.tree.name}`" if r.tree.kind == "leaf" else f"Region {region_no[id(r)]}"
    for o in fences:
        kp = key_pairs(o)
        L.append(f"- `{plan.name[id(o)]}`: {_fence_line(plan, o)}; reads {' and '.join(input_of(o, k) for k in range(len(o.operands)))}"
                 + (f"; {count(o)}" if count(o) else "")
                 + (f"; key pairs {', '.join(f'{i + 1}: {p}' for i, p in enumerate(sorted(kp)))} (compared now in the order [{' '.join(map(str, canonical_order(kp)))}])" if len(kp) >= 2 else ""))
        if fence_join_decidable(o):
            # PostgreSQL: the outer, semi or anti join of this fence, preserved side first
            kind = (re.search(r"duck\.join (\w+)", o.text) or re.search(r"(\w+)", "outer")).group(1)
            sides = [" ".join(sorted(plan.scans_below(plan.by[v]))) for v in o.operands]
            pgm, pgb = _info(o, "pg_method"), _info(o, "pg_build")
            inner = sides[1] if (_info(o, "build") or pgb) == "right" else sides[0]
            setm = re.search(r'\bmethod = "(\w+)"', o.text.splitlines()[-1].replace("pg_method", ""))
            L.append(f"  its {kind} join of ({sides[0]}) (kept) with ({sides[1]}) (tested) runs now as "
                     f"{_PG_METHOD.get(setm.group(1) if setm else pgm, pgm)} with ({inner}) as the inner side; "
                     f"`set ({' '.join(sorted((sides[0] + ' ' + sides[1]).split()))}) method = ...` and `... build = left|right` "
                     f"(right: the tested side is the inner one) change that")

    def outline(t: T, depth: int, via_index: bool = False) -> None:
        pad = "    " + "  " * depth
        if t.kind == "leaf":
            c = "read through its index, not scanned" if via_index else count(t.op)
            L.append(f"{pad}{t.name}" + (f": {c}" if c else ""))
        elif t.kind == "un":
            c = count(t.op)
            L.append(f"{pad}{t.name}" + (f": {c}" if c else ""))
            outline(t.kids[0], depth + 1)
        else:
            strategy = t.dec.get("strategy", "hash" if t.on else "nested_loop")
            pgm, setm = _info(t.op, "pg_method"), t.dec.get("method", "").strip('"')
            how = (f"{_PG_METHOD.get(setm, setm)} as set, inner side the {'second' if t.dec.get('build', 'left') == 'right' else 'first'} input" if setm else
                   f"{_PG_METHOD.get(pgm, pgm)}, PostgreSQL's choice now, inner side the {'second' if t.dec.get('build', 'left') == 'right' else 'first'} input" if pgm else
                   f"index join through {t.dec.get('index', '?')}" if strategy == "index_nl" else
                   f"hash join, hash table on the {'second' if t.dec.get('build', 'left') == 'right' else 'first'} input" if strategy == "hash" else
                   "cross product" if t.op is not None and t.op.kind == "crossproduct" else f"{strategy} join")
            on = ", ".join(f"{short(a)}={short(b)}" for a, b in (t.on or []))
            body = t.op.text.splitlines()[1:-1] if t.op is not None and t.op.kind == "join" else []
            extra = ""
            if body and [ln.strip() for ln in body] != ["tuples.return"] and not sv._conjuncts(t.op.text.splitlines())[1]:
                extra = "; and " + (", ".join(expressions(body)) or "a predicate")[:120]
            L.append(f"{pad}({how}{'; on ' + on if on else ''}{extra}): {count(t.op)}")
            outline(t.kids[0], depth + 1, strategy == "index_nl")
            outline(t.kids[1], depth + 1)

    L += ["", "### Regions"]
    for reg in plan.regions:
        if reg.tree.kind == "leaf":
            continue
        k = region_no[id(reg)]
        feeds = plan.name.get(id(reg.consumer), reg.consumer.kind) + (" (the side it tests against)" if reg.slot == 1 and cls(reg.consumer) == "pjoin" else "")
        leaves, uns = sorted(reg.leaf_names()), sorted(u.name for u in reg.tree.unaries())
        L.append(f"- Region {k}, read by `{feeds}`: leaves {' '.join(f'`{x}`' for x in leaves)}" + (f"; operators {' '.join(f'`{x}`' for x in uns)}" if uns else ""))
        keys = Keys(plan, reg)
        if keys.classes:
            L.append("    key equalities: " + "; ".join(" = ".join(short(c) for c in sorted(g)) for g in sorted(keys.classes, key=sorted)))
        for lines, refs in plan.region_join_preds(reg):
            e = ", ".join(expressions(lines)) or "?"
            L.append(f"    join predicate (evaluated by the lowest join that has all of {', '.join(short(c) for c in sorted(refs))} "
                     f"below it, so whatever produces them stays below that join): {e[:200]}")
        if len(leaves) == 1 and len(uns) <= 1:
            L.append("    (one arrangement only)")
        L.append("    now: `tree " + show(reg.tree) + "`")
        if len(leaves) >= 3:
            L.append("    the same as a chain: `tree " + show_chain(reg.tree) + "`")
        L.append("    this arrangement with the optimizer's row ESTIMATES (the first input of a join above the second):" if not measured else
                 "    this arrangement with the rows MEASURED on it (the first input of a join above the second):")
        outline(reg.tree, 1)
    rest = [ln for ln in schedule_of(plan).splitlines() if ln.split(" ")[0] in ("workers", "keys")]
    rest += [ln for ln in schedule_of(plan, ref).splitlines() if ln.startswith("set ")] if ref is not None else []
    if rest:
        L += ["", "### Other lines of the schedule now"] + [f"    {ln}" for ln in rest]
    return "\n".join(L) + "\n"


def main(argv: list[str]) -> int:
    if len(argv) < 2:
        print(__doc__)
        return 2
    p = Plan(sv.dedupe_columns(Path(argv[1]).read_text())[0])
    rows = rows_of(p, Path(argv[2]).read_text()) if len(argv) > 2 else None
    sys.stdout.write(view(p, rows))
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
