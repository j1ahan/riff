"""Mark dbq operators with `device = "gpu"` in the printed IR (test/driver helper).

The decision IR carries the placement as an operator attribute; the LLM (or a placement policy) sets it.
This module sets it textually on a printed module so experiments can place subtrees without an LLM:

    mark_all(ir)                 every top-level relational operator except dbq.result
    mark_subtrees(ir, ["%7"])    the operators %7 and everything they transitively consume
    mark_tables(ir, {"cast_info", "movie_keyword"})  scans of these tables and the operators above them
                                 whose inputs are all marked (the maximal subtree over big tables)

Top-level operators are the lines `    %N = dbq.<op> ...` at indentation 4 inside func.func @main; region
bodies are indented deeper. The attribute dictionary is inserted where the op's assembly format puts it:
scan/result: right after the op name (`dbq.scan  {`), join/aggregate: in the trailing `attributes {...}`,
filter/map: `attributes {...}` after the region.
"""
from __future__ import annotations

import re

OP_LINE = re.compile(r"^    (%\d+)(?::\d+)? = dbq\.(\w+)\b(.*)$")   # `%3:2 = dbq.tmp ...` has two results (%3#0, %3#1)
OPERAND = re.compile(r"%\d+")


def top_level_ops(ir: str) -> list[tuple[int, str, str, list[str]]]:
    """-> [(line index, result, op name, operands)] for top-level dbq ops (operands = %refs in the op head)."""
    out = []
    for i, line in enumerate(ir.splitlines()):
        m = OP_LINE.match(line)
        if not m:
            continue
        res, op, rest = m.groups()
        head = re.split(r"\s+on\s+|\s+\[|\s+computes|\s*\(%arg|\s+\{|\s+strategy|\s+behavior", rest, maxsplit=1)[0]
        ops = OPERAND.findall(head)
        out.append((i, res, op, ops))
    return out


def _closing_line(lines: list[str], start: int) -> int:
    """Index of the line that closes the (last) region opened on `start` (same indentation `    }`); start if no
    region. A groupjoin has three regions (`    } mapped : [] (){`, `    } computes : ... {`): the last close counts."""
    if not lines[start].rstrip().endswith("{"):
        return start
    for j in range(start + 1, len(lines)):
        if lines[j].startswith("    }") and not lines[j].startswith("     ") and not lines[j].rstrip().endswith("{"):
            return j
    raise ValueError(f"unclosed region at line {start}")


def _add_attr(line: str, op: str, attr: str) -> str:
    if op in ("sort", "topk", "limit", "tmp"):  # plain attr-dict at the end of the op line
        m = re.search(r" \{([^{}]*)\}\s*$", line)
        if m:
            return line[: m.start()] + " {" + attr + ", " + m.group(1) + "}" + line[m.end():]
        return line.rstrip() + " {" + attr + "}"
    if op in ("scan", "result"):
        m = re.search(r"dbq\.\w+\s+\{", line)
        if m:
            return line[: m.end()] + attr + ", " + line[m.end():]
        return re.sub(r"(dbq\.\w+)\s", r"\1 {" + attr + "} ", line, count=1)
    if "attributes {" in line:
        k = line.index("attributes {") + len("attributes {")
        return line[:k] + attr + ", " + line[k:]
    return line.rstrip() + " attributes {" + attr + "}"


def mark(ir: str, results: set[str], device: str = "gpu") -> str:
    lines = ir.splitlines()
    for i, res, op, _ in top_level_ops(ir):
        if res not in results:
            continue
        j = _closing_line(lines, i) if op in ("filter", "map", "join", "aggregate", "groupjoin") else i
        lines[j] = _add_attr(lines[j], op, f'device = "{device}"')
    return "\n".join(lines) + "\n"


UNSUPPORTED_RE = re.compile(r"dbq\.join (semi|anti|outer|full|single|mark|collection)\b|dbq\.groupjoin\b|dbq\.tmp\b|dbq\.rename\b")
# the native engine (dbq/cuda) also takes semi/anti joins, groupjoin, tmp and rename
UNSUPPORTED_NATIVE_RE = re.compile(r"dbq\.join (outer|full|single|mark|collection)\b|dbq\.project\b|dbq\.crossproduct\b")
ROWS_RE = re.compile(r"\brows = (0x[0-9A-Fa-f]+|[0-9.eE+-]+) : f64")


def est_rows(line: str) -> float | None:
    """The optimizer's `rows` estimate printed on an operator line (MLIR prints some f64 as IEEE hex bit patterns)."""
    m = ROWS_RE.search(line)
    if not m:
        return None
    v = m.group(1)
    if v.startswith("0x"):
        import struct
        return struct.unpack(">d", bytes.fromhex(v[2:].rjust(16, "0")))[0]
    return float(v)


def _wide_decimal(scan_line: str) -> bool:
    """A scan that reads a decimal column of more than 18 digits (does not fit the device engine's 64-bit words)."""
    return any(int(p) > 18 for p in re.findall(r"!db\.decimal<(\d+),", scan_line))


def mark_all(ir: str, max_handoff_rows: float | None = None, scale: float = 1.0, native: bool = False, cpu_inputs: bool = False) -> str:
    """Every scan plus every operator all of whose inputs are marked (bottom-up closure), skipping the
    operators the device executor does not take (non-inner joins, groupjoin, tmp, rename, result): the cut
    then yields the maximal leaf-rooted gpu subtrees and the rest stays on the CPU.
    native: the operator set of the native engine (semi/anti joins, groupjoin, tmp, rename).
    cpu_inputs (native): a join or groupjoin with one marked input is marked too; its other input is computed by
    LingoDB and handed to the device (CPU -> GPU input)."""
    lines = ir.splitlines()
    info = top_level_ops(ir)
    unsupported = UNSUPPORTED_NATIVE_RE if native else UNSUPPORTED_RE
    # the native engine keeps decimals in 64-bit words: a scan that reads a wider column (SEC-EDGAR `num.value`,
    # decimal(28, 4)) stays on the CPU, and with it everything that needs that column
    sel = {res for i, res, op, _ in info if op == "scan" and not (native and _wide_decimal(lines[i]))}
    by_op = {res: op for _, res, op, _ in info}
    cpu_fed: set[str] = set()   # marked operators with a CPU-side input
    changed = True
    while changed:
        changed = False
        for i, res, op, operands in info:
            if op in ("result", "scan") or res in sel or not operands or unsupported.search(lines[i]):
                continue
            if all(o in sel for o in operands):
                sel.add(res)
                changed = True
            elif cpu_inputs and op in ("join", "groupjoin") and any(o in sel for o in operands) and \
                    not any(o not in sel and by_op.get(o) == "tmp" for o in operands):
                sel.add(res)
                cpu_fed.add(res)
                changed = True
    # a shared intermediate (dbq.tmp) is placed only with all of its consumers: when one of them stays on the CPU
    # the tmp and everything above it stay there too
    users = {res: [r2 for _, r2, op2, operands in info if res in operands and op2 != "result"] + (["<result>"] if any(res in operands and op2 == "result" for _, _, op2, operands in info) else [])
             for _, res, _, _ in info}

    def fix_shared() -> bool:
        any_change, changed = False, True
        while changed:
            changed = False
            for i, res, op, operands in info:
                if res not in sel:
                    continue
                if (op == "tmp" and any(u not in sel for u in users[res])) or (op != "scan" and res not in cpu_fed and any(o not in sel for o in operands)):
                    sel.discard(res)
                    changed = any_change = True
        return any_change

    fix_shared()
    # a device root whose subtree does not reduce the data (no pushed-down scan predicate, filter, join,
    # aggregate, top-k or limit) would only copy tables through the device: such roots stay on the CPU, and
    # their inputs become the new roots (repeated until every root reduces)
    REDUCING = {"filter", "join", "aggregate", "topk", "limit", "groupjoin"}
    by_res = {res: (i, op, operands) for i, res, op, operands in info}

    def reduces(res: str) -> bool:
        i, op, operands = by_res[res]
        if op in REDUCING or (op == "scan" and "pushdown" in lines[i]):
            return True
        return any(o in sel and reduces(o) for o in operands)

    # placement rule: a root whose estimated output (optimizer `rows`, times `scale` when the plan's estimates
    # come from a smaller scale factor) exceeds max_handoff_rows would cost more at the CPU/GPU boundary than it
    # saves: it stays on the CPU and its inputs become the roots
    def rows_of(res: str) -> float | None:
        i, op, _ = by_res[res]
        r = est_rows(lines[i])
        if r is None and op in ("filter", "map", "join", "sort", "aggregate", "groupjoin", "rename"):
            r = est_rows(lines[_closing_line(lines, i)])
        return r

    def subtree(res: str) -> set[str]:
        out, stack = set(), [res]
        while stack:
            r = stack.pop()
            if r in out or r not in sel:
                continue
            out.add(r)
            stack.extend(by_res[r][2])
        return out

    changed = True
    while changed:
        changed = fix_shared()
        for res in list(sel):
            if res not in sel:
                continue
            is_root = not any(res in operands and r2 in sel for _, r2, _, operands in info)
            if not is_root:
                continue
            if not reduces(res):
                sel.discard(res)
                changed = True
                continue
            r = rows_of(res)
            final = any(re.match(r"\s*dbq\.result " + re.escape(res) + r"\b", l) for l in lines)   # the query result itself: no hand-off to avoid
            if native and not final and by_res[res][1] in ("sort", "topk", "limit"):
                # the hand-off table is scanned in parallel: an ordered root must be the query result itself
                sel.discard(res)
                changed = True
                continue
            if not final and max_handoff_rows is not None and r is not None and r * scale > max_handoff_rows:
                # the hand-off would be too large: move the boundary down when a device input is estimated
                # smaller, otherwise the whole subtree is not worth the device
                ins = [rows_of(o) for o in by_res[res][2] if o in sel]
                if any(x is not None and x < r for x in ins):
                    sel.discard(res)
                else:
                    sel -= subtree(res)
                changed = True
    return mark(ir, sel)


def mark_subtrees(ir: str, roots: list[str]) -> str:
    ops = {res: operands for _, res, op, operands in top_level_ops(ir) if op != "result"}
    sel, stack = set(), list(roots)
    while stack:
        r = stack.pop()
        if r in sel or r not in ops:
            continue
        sel.add(r)
        stack.extend(ops[r])
    return mark(ir, sel)


def mark_tables(ir: str, tables: set[str]) -> str:
    """Scans of `tables` plus every operator all of whose inputs are marked (bottom-up closure)."""
    info = top_level_ops(ir)
    lines = ir.splitlines()
    sel = set()
    for i, res, op, _ in info:
        if op == "scan":
            m = re.search(r'table_identifier = "(\w+)"', lines[i])
            if m and m.group(1) in tables:
                sel.add(res)
    changed = True
    while changed:
        changed = False
        for _, res, op, operands in info:
            if op in ("result", "scan") or res in sel or not operands:
                continue
            if all(o in sel for o in operands):
                sel.add(res)
                changed = True
    # a device root whose subtree does not reduce the data (no pushed-down scan predicate, filter, join,
    # aggregate, top-k or limit) would only copy tables through the device: such roots stay on the CPU, and
    # their inputs become the new roots (repeated until every root reduces)
    REDUCING = {"filter", "join", "aggregate", "topk", "limit", "groupjoin"}
    by_res = {res: (i, op, operands) for i, res, op, operands in info}

    def reduces(res: str) -> bool:
        i, op, operands = by_res[res]
        if op in REDUCING or (op == "scan" and "pushdown" in lines[i]):
            return True
        return any(o in sel and reduces(o) for o in operands)

    # placement rule: a root whose estimated output (optimizer `rows`, times `scale` when the plan's estimates
    # come from a smaller scale factor) exceeds max_handoff_rows would cost more at the CPU/GPU boundary than it
    # saves: it stays on the CPU and its inputs become the roots
    def rows_of(res: str) -> float | None:
        i, op, _ = by_res[res]
        r = est_rows(lines[i])
        if r is None and op in ("filter", "map", "join", "sort", "aggregate"):
            r = est_rows(lines[_closing_line(lines, i)])
        return r

    def subtree(res: str) -> set[str]:
        out, stack = set(), [res]
        while stack:
            r = stack.pop()
            if r in out or r not in sel:
                continue
            out.add(r)
            stack.extend(by_res[r][2])
        return out

    changed = True
    while changed:
        changed = False
        for res in list(sel):
            if res not in sel:
                continue
            is_root = not any(res in operands and r2 in sel for _, r2, _, operands in info)
            if not is_root:
                continue
            if not reduces(res):
                sel.discard(res)
                changed = True
                continue
            r = rows_of(res)
            final = any(re.match(r"\s*dbq\.result " + re.escape(res) + r"\b", l) for l in lines)   # the query result itself: no hand-off to avoid
            if not final and max_handoff_rows is not None and r is not None and r * scale > max_handoff_rows:
                # the hand-off would be too large: move the boundary down when a device input is estimated
                # smaller, otherwise the whole subtree is not worth the device
                ins = [rows_of(o) for o in by_res[res][2] if o in sel]
                if any(x is not None and x < r for x in ins):
                    sel.discard(res)
                else:
                    sel -= subtree(res)
                changed = True
    return mark(ir, sel)


def set_join_strategy(ir: str, strategy: str, only: set[str] | None = None) -> str:
    """Set `strategy = <strategy>` on every top-level dbq.join (or on `only`, by result name)."""
    lines = ir.splitlines()
    for i, res, op, _ in top_level_ops(ir):
        if op != "join" or (only is not None and res not in only):
            continue
        j = _closing_line(lines, i)
        lines[j] = re.sub(r"strategy = \w+", f"strategy = {strategy}", lines[j], count=1)
    return "\n".join(lines) + "\n"


def set_table_attr(ir: str, attr: str, tables: set[str] | None = None) -> str:
    """Add `attr` (e.g. 'string_predicates = "row"') to the attribute dictionary of every dbq.table (or of `tables`)."""
    out = []
    for line in ir.splitlines():
        m = re.match(r"^(\s*dbq\.table @(\w+) \{)(.*)$", line)
        if m and (tables is None or m.group(2) in tables):
            line = m.group(1) + attr + ", " + m.group(3)
        out.append(line)
    return "\n".join(out) + "\n"


def strip_device(ir: str) -> str:
    return re.sub(r'device = "\w+", ?', "", re.sub(r' attributes \{device = "\w+"\}', "", ir)).replace(", }", "}")


if __name__ == "__main__":
    import sys

    text = open(sys.argv[1]).read()
    mode = sys.argv[2] if len(sys.argv) > 2 else "all"
    if mode == "all":
        print(mark_all(text), end="")
    elif mode == "tables":
        print(mark_tables(text, set(sys.argv[3:])), end="")
    else:
        print(mark_subtrees(text, sys.argv[3:]), end="")
