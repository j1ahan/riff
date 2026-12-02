"""Decision patches: a short list of edits the LLM returns instead of a whole module.

A patch is applied to the start plan here and the result is a full dbq module that goes through the usual path
(dbq-opt re-print, structural verifier, execution, DuckDB diff, timing), so a patch can never bypass a check; it
saves the LLM from re-emitting 50-200 lines of IR and from touching anything that is not a decision. One directive
per line inside a ```patch block (`#` comments and blank lines are ignored; `%names` are those of the IR shown):

    set %5 build = right                  a decision attribute of one operator: build, strategy, device,
    set %7 device = "gpu"                 index, table, string_predicates (value copied verbatim);
    set %7 gpu_exec = "fused_jit"         device-engine decisions: gpu_exec, agg_strategy, block_threads, sm_blocks,
                                          probe_filter, residency (closed enumerations, struct_verify.DECISION_ENUMS)
    set result workers = 4                number of LingoDB worker threads for this plan (on dbq.result), at least 2
    unset %7 device                       remove a decision attribute
    keys %5 [2, 1]                        order of a composite join key: 1-based positions in the `on` lists
    swap %2 %3                            exchange two adjacent dbq.filter ops (%3 consumes %2): the chain is
                                          evaluated in order, so the more selective / cheaper one goes first
    pushdown %3 [2, 3, 1]                 new evaluation order of the scan's restrictions: 1-based positions in the
                                          `pushdown` list shown on the scan (a permutation), or the quoted entries
    tree %11 = ((%2 %3 : build = right) (%8 %1))
                                          re-associate the cluster of inner joins rooted at %11: the expression names
                                          every leaf of the cluster (operands that are not inner joins) exactly once,
                                          `(L R)` is a new inner join of L and R (hash, build = left unless decisions
                                          follow a `:`), the root keeps its name; join keys follow from the start
                                          plan's key equalities, a non-key join predicate stays at the lowest new
                                          join that can evaluate it

    apply(start_ir, patch_text) -> (ir, log lines); raises PatchError with a message meant for the LLM.
    python proto/patch.py START.mlir PATCH.txt   # prints the patched module
"""
from __future__ import annotations

import re
import sys
from collections import Counter
from dataclasses import dataclass, field
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import struct_verify as sv  # noqa: E402
from device import mark  # noqa: E402

DECISION_KEYS = {"build", "strategy", "device", "index", "table", "string_predicates", "virtual", "workers",
                 "gpu_exec", "agg_strategy", "block_threads", "sm_blocks", "probe_filter", "residency",
                 "method", "access", "access_index"}
_VALUE = r"(\"[^\"]*\"|\[[^\]]*\]|[\w.+-]+(?: : [\w<>]+)?)"
_NAME = re.compile(r"%[\w$.#]+")   # `%3#1`: the second result of a multi-result op (dbq.tmp)


class PatchError(Exception):
    pass


@dataclass
class Seg:
    """One top-level line, or one top-level dbq operator (its whole text, regions included)."""
    lines: list[str]
    op: sv.Op | None = None


def _segments(ir: str) -> list[Seg]:
    out: list[Seg] = []
    lines = ir.splitlines()
    i = 0
    while i < len(lines):
        s = lines[i].strip()
        if (s.startswith("%") and " = dbq." in s) or s.startswith("dbq."):
            depth = sv._brace_delta(lines[i])
            chunk = [lines[i]]
            i += 1
            while depth > 0 and i < len(lines):
                depth += sv._brace_delta(lines[i])
                chunk.append(lines[i])
                i += 1
            m = sv._HEAD.match(chunk[0].strip())
            if m is None:
                out.append(Seg(chunk))
                continue
            res_base, nres, kind = m.group(1), m.group(2), m.group(3)
            results = [] if res_base is None else ([res_base] if nres is None else [f"{res_base}#{k}" for k in range(int(nres))])
            head = chunk[0].strip()
            head_rhs = head.split(" = ", 1)[1] if res_base else head
            op = sv.Op(kind=kind, results=results, operands=_NAME.findall(sv.strip_strings(head_rhs.split("(%arg")[0])), text="\n".join(chunk))
            sv._annotate(op)
            out.append(Seg(chunk, op))
        else:
            out.append(Seg([lines[i]]))
            i += 1
    return out


def _join(segs: list[Seg]) -> str:
    return "\n".join(l for s in segs for l in s.lines) + "\n"


def _find(segs: list[Seg], name: str) -> Seg:
    for s in segs:
        if s.op and (name in s.op.results or (name == "result" and s.op.kind == "result")):
            return s
    raise PatchError(f"no operator in the plan defines {name}")


def _refresh(seg: Seg) -> None:
    seg.op.text = "\n".join(seg.lines)
    sv._annotate(seg.op)


def _set_attr(seg: Seg, key: str, value: str) -> str:
    if key not in DECISION_KEYS:
        raise PatchError(f"`{key}` is not a decision attribute (allowed: {', '.join(sorted(DECISION_KEYS))})")
    if key == "build" and value not in ("left", "right"):
        raise PatchError("build must be left or right")
    if key in ("method", "access", "access_index") and re.fullmatch(r"[\w.$]+", value):
        value = f'"{value}"'                     # the quotes of these values may be left out
    if key == "access_index" and not re.fullmatch(r'"[\w.$]+"', value):
        raise PatchError('access_index takes the name of an index of the table, e.g. access_index = "title_pkey"')
    if key == "device" and not re.fullmatch(r"\"\w+\"", value):
        raise PatchError('device takes a quoted name, e.g. device = "gpu"')
    if key in sv.DECISION_ENUMS and key != "string_predicates":
        if key in ("block_threads", "sm_blocks"):
            if value not in sv.DECISION_ENUMS[key]:
                raise PatchError(f"{key} takes one of {sorted(sv.DECISION_ENUMS[key], key=int)}")
        elif not re.fullmatch(r"\"\w+\"", value) or value.strip('"') not in sv.DECISION_ENUMS[key]:
            raise PatchError(f"{key} takes one of " + ", ".join(f'"{v}"' for v in sorted(sv.DECISION_ENUMS[key])))
    if key == "workers":
        if seg.op.kind != "result":
            raise PatchError("workers is set on the result: `set result workers = N`")
        if not re.fullmatch(r"[1-9]\d*", value):
            raise PatchError("workers takes a positive integer")
        if int(value) < sv.MIN_WORKERS:
            raise PatchError(f"workers takes at least {sv.MIN_WORKERS} (this LingoDB returns wrong results with one worker)")
    text = "\n".join(seg.lines)
    pat = re.compile(rf"\b{key} = {_VALUE}")
    m = pat.search(text)
    if m:
        if m.group(1) == value:
            return f"{seg.op.results[0] if seg.op.results else seg.op.kind}: {key} = {value} already"
        text = text[: m.start()] + f"{key} = {value}" + text[m.end():]
        seg.lines = text.splitlines()
    elif seg.op.kind == "result":   # attr-dict at the end of the line: `... : <type> {result_id = 0 : i32}`
        line = seg.lines[0]
        m = re.search(r" \{([^{}]*)\}\s*$", line)
        seg.lines[0] = (line[: m.start()] + " {" + f"{key} = {value}, " + m.group(1) + "}") if m else line.rstrip() + f" {{{key} = {value}}}"
    else:
        k = seg.op.kind
        j = len(seg.lines) - 1 if k in ("filter", "map", "join", "aggregate", "groupjoin") else 0
        seg.lines[j] = mark._add_attr(seg.lines[j], k, f"{key} = {value}")
    _refresh(seg)
    return f"{seg.op.results[0] if seg.op.results else seg.op.kind}: {key} = {value}"


def _label(seg: Seg) -> str:
    return seg.op.results[0] if seg.op.results else seg.op.kind


def _unset_attr(seg: Seg, key: str) -> str:
    if key not in DECISION_KEYS:
        raise PatchError(f"`{key}` is not a decision attribute")
    text = "\n".join(seg.lines)
    t = re.sub(rf"\b{key} = {_VALUE}", "", text)
    if t == text:
        return f"{_label(seg)}: no `{key}` to remove"
    while True:
        u = re.sub(r"\{\s*,\s*", "{", t)
        u = re.sub(r",\s*\}", "}", u)
        u = re.sub(r",\s*,", ",", u)
        u = re.sub(r"\s*attributes\s*\{[ \t]*\}", "", u)
        u = re.sub(r"(dbq\.\w+)\s+\{[ \t]*\}", r"\1 ", u)
        u = re.sub(r"[ \t]*\{[ \t]*\}[ \t]*$", "", u, flags=re.M)
        if u == t:
            break
        t = u
    seg.lines = t.splitlines()
    _refresh(seg)
    return f"{_label(seg)}: removed {key}"


def _pushdown(seg: Seg, arg: str) -> str:
    if seg.op.kind != "scan":
        raise PatchError(f"pushdown applies to a dbq.scan, {seg.op.results[0]} is a dbq.{seg.op.kind}")
    text = "\n".join(seg.lines)
    span = sv.pushdown_span(text)
    if not span:
        raise PatchError(f"{seg.op.results[0]} has no pushed-down restrictions")
    s_pos, e_pos, items = span
    arg = arg.strip()
    if not (arg.startswith("[") and arg.endswith("]")):
        raise PatchError("pushdown takes a list: [2, 3, 1] or [\"...\", ...]")
    inner = arg[1:-1].strip()
    if re.fullmatch(r"[\d,\s]+", inner):
        idx = [int(x) for x in inner.replace(",", " ").split()]
        if sorted(idx) != list(range(1, len(items) + 1)):
            raise PatchError(f"pushdown positions must be a permutation of 1..{len(items)} (the scan has {len(items)} restrictions)")
        new = [items[i - 1] for i in idx]
    else:
        new = re.findall(r'"[^"]*"', inner)
        if Counter(new) != Counter(items):
            raise PatchError(f"pushdown entries must be exactly the scan's restrictions in a new order: {', '.join(items)}")
    text = text[:s_pos] + "pushdown = [" + ", ".join(new) + "]" + text[e_pos:]
    seg.lines = text.splitlines()
    _refresh(seg)
    return f"{seg.op.results[0]}: restrictions evaluated in the order {', '.join(new)}"


def _keys(seg: Seg, arg: str) -> str:
    gj = sv._GJ_KEYS.search(seg.lines[0]) if seg.op.kind == "groupjoin" else None
    if gj:
        lk, rk = gj.group(2).split(","), gj.group(3).split(",")
    elif seg.op.kind != "join" or not seg.op.keys:
        raise PatchError(f"keys applies to a dbq.join with `on` keys or a dbq.groupjoin, {seg.op.results[0]} has none")
    else:
        lk, rk = seg.op.keys
    m = re.fullmatch(r"\[([\d,\s]+)\]", arg.strip())
    if not m:
        raise PatchError("keys takes 1-based positions, e.g. keys %5 [2, 1]")
    idx = [int(x) for x in m.group(1).replace(",", " ").split()]
    if sorted(idx) != list(range(1, len(lk) + 1)):
        raise PatchError(f"keys positions must be a permutation of 1..{len(lk)} (the join has {len(lk)} keys)")
    if idx == list(range(1, len(lk) + 1)):
        return f"{seg.op.results[0]}: key order unchanged"
    if gj:
        seg.lines[0] = sv._GJ_KEYS.sub(lambda m: f"{m.group(1)} [{','.join(lk[i - 1] for i in idx)}] = [{','.join(rk[i - 1] for i in idx)}]", seg.lines[0], count=1)
    else:
        new = f" on [{','.join(lk[i - 1] for i in idx)}] = [{','.join(rk[i - 1] for i in idx)}]"
        seg.lines[0] = sv._KEYS.sub(lambda _: new, seg.lines[0], count=1)
    # the NULL = NULL flags go with their key pairs (rule 7 compares them pair by pair)
    for k, line in enumerate(seg.lines):
        ne = re.search(r"\bnulls_equal = \[([^\]]*)\]", line)
        if ne:
            flags = [x.strip() for x in ne.group(1).split(",")]
            if len(flags) == len(lk):
                seg.lines[k] = line[:ne.start(1)] + ", ".join(flags[i - 1] for i in idx) + line[ne.end(1):]
            break
    _refresh(seg)
    return f"{seg.op.results[0]}: keys {', '.join(f'{lk[i - 1]} = {rk[i - 1]}' for i in idx)}"


_FILTER_HEAD = re.compile(r"^(\s*)(%[\w$.#]+) = dbq\.filter (%[\w$.#]+)(.*)$")


def _swap(segs: list[Seg], a: Seg, b: Seg) -> str:
    """Exchange two adjacent filters: b consumes a. The predicate regions and attributes trade places, the
    operand chain stays, so the plan evaluates b's predicate first."""
    for s in (a, b):
        if s.op.kind != "filter":
            raise PatchError(f"swap applies to two dbq.filter ops, {s.op.results[0]} is a dbq.{s.op.kind}")
    if b.op.operands[:1] != a.op.results[:1]:
        if a.op.operands[:1] == b.op.results[:1]:
            a, b = b, a
        else:
            raise PatchError(f"swap needs adjacent filters: {b.op.results[0]} must consume {a.op.results[0]} directly")
    ha, hb = _FILTER_HEAD.match(a.lines[0]), _FILTER_HEAD.match(b.lines[0])
    if not ha or not hb:
        raise PatchError("cannot parse the filter heads")
    a_body, b_body = a.lines[1:], b.lines[1:]
    a_tail, b_tail = ha.group(4), hb.group(4)
    a.lines = [f"{ha.group(1)}{ha.group(2)} = dbq.filter {ha.group(3)}{b_tail}"] + b_body
    b.lines = [f"{hb.group(1)}{hb.group(2)} = dbq.filter {hb.group(3)}{a_tail}"] + a_body
    _refresh(a); _refresh(b)
    return f"{a.op.results[0]} and {b.op.results[0]} swapped: the predicate formerly on {b.op.results[0]} is evaluated first"


# ---- tree: re-association of an inner-join cluster ----
@dataclass
class Node:
    leaf: str | None = None
    left: "Node | None" = None
    right: "Node | None" = None
    decisions: dict[str, str] = field(default_factory=dict)
    name: str = ""
    avail: set[str] = field(default_factory=set)
    region: list[str] | None = None


def _parse_tree(expr: str) -> Node:
    toks = re.findall(r"\(|\)|:|%[\w$.#]+|\"[^\"]*\"|[^\s()]+", expr)
    pos = 0

    def node() -> Node:
        nonlocal pos
        if pos >= len(toks):
            raise PatchError("tree expression ended early")
        t = toks[pos]
        if t.startswith("%"):
            pos += 1
            return Node(leaf=t)
        if t != "(":
            raise PatchError(f"unexpected `{t}` in tree expression")
        pos += 1
        l = node()
        if pos < len(toks) and toks[pos] in (")", ":"):   # `( X )` or `( X : decisions )`: parentheses around one subtree
            n = l
            if toks[pos] == ":" and n.leaf:
                raise PatchError(f"decisions after `:` need a join `(L R : ...)`, {n.leaf} is a leaf")
        else:
            r = node()
            n = Node(left=l, right=r)
        if pos < len(toks) and toks[pos] == ":":
            pos += 1
            while pos < len(toks) and toks[pos] != ")":
                key = toks[pos]
                if pos + 2 >= len(toks) or toks[pos + 1] != "=":
                    raise PatchError(f"decisions after `:` are `key = value` pairs, got `{key}`")
                n.decisions[key] = toks[pos + 2]
                pos += 3
        if pos >= len(toks) or toks[pos] != ")":
            raise PatchError("missing `)` in tree expression (every join is a pair `(L R)`)")
        pos += 1
        return n

    n = node()
    if pos != len(toks):
        raise PatchError(f"trailing tokens in tree expression: {' '.join(toks[pos:])}")
    return n


def _leaves(n: Node) -> list[str]:
    return [n.leaf] if n.leaf else _leaves(n.left) + _leaves(n.right)


def _tree(segs: list[Seg], root_name: str, expr: str) -> str:
    root = _find(segs, root_name)
    if root.op.kind != "join" or root.op.join_kind != "inner":
        raise PatchError(f"tree needs an inner join as root, {root_name} is a dbq.{root.op.kind} {root.op.join_kind or ''}".strip())
    by_res = {r: s for s in segs if s.op for r in s.op.results}
    cluster: list[Seg] = []
    leaves: list[str] = []

    def collect(s: Seg) -> None:
        cluster.append(s)
        for v in s.op.operands[:2]:
            d = by_res.get(v)
            if d is not None and d.op.kind == "join" and d.op.join_kind == "inner":
                collect(d)
            else:
                leaves.append(v)

    collect(root)
    tree = _parse_tree(expr)
    want = _leaves(tree)
    if Counter(want) != Counter(leaves):
        raise PatchError(f"tree for {root_name} must use each leaf of its inner-join cluster exactly once: {', '.join(leaves)} (got {', '.join(want)})")
    # everything the cluster's joins assert: key equalities and extra predicates
    cluster_ops = [s.op for s in cluster]
    classes = sv._partition(cluster_ops)
    defs = {r: s.op for s in segs if s.op for r in s.op.results}
    memo: dict[int, set[str]] = {}
    extra: list[tuple[list[str], set[str]]] = []   # (region lines, referenced columns)
    for op in cluster_ops:
        lines = op.text.splitlines()
        body = [l.strip() for l in lines[1:-1]]
        if body == ["tuples.return"]:
            continue
        if sv._strip_equality_region(lines) is not lines:
            continue   # equality-only predicate: carried by the key partition
        refs = set(sv._COLREF.findall("\n".join(lines[1:-1])))
        extra.append((lines[1:-1], refs))
    class_of: dict[str, frozenset[str]] = {col: c for c in classes for col in c}

    def _class_of(col: str) -> frozenset[str]:
        return class_of.get(col, frozenset({col}))

    counter = [0]
    new_segs: list[Seg] = []
    log: list[str] = []

    def build(n: Node) -> str:
        if n.leaf:
            n.name = n.leaf
            n.avail = sv._available(defs[n.leaf], defs, memo)
            return n.leaf
        l, r = build(n.left), build(n.right)
        n.avail = n.left.avail | n.right.avail
        # key pairs: one per equivalence class that spans both inputs. The order of a composite key and the
        # column chosen per side are physical details too (LingoDB hashes and compares the keys in list order:
        # on SEC-EDGAR Q6c [tag, adsh, version] runs 1.24x faster than [adsh, tag, version]), so follow the
        # start plan's join with the same set of classes when there is one, else the first join that used each class
        spanning = [c for c in classes if (c & n.left.avail) and (c & n.right.avail)]
        template: list[tuple[str, str]] | None = None
        for op in cluster_ops:
            if op.keys and {_class_of(a) for a in op.keys[0]} == set(spanning):
                template = list(zip(*op.keys))
                break
        if template is None:
            template = [kp for op in cluster_ops if op.keys for kp in zip(*op.keys)]
        ordered_classes, lk, rk = [], [], []
        for a, b in template:
            c = _class_of(a)
            if c in spanning and c not in ordered_classes:
                ordered_classes.append(c)
                cl, cr = c & n.left.avail, c & n.right.avail
                lk.append(a if a in cl else (b if b in cl else sorted(cl)[0]))
                rk.append(b if b in cr else (a if a in cr else sorted(cr)[0]))
        for c in sorted(spanning, key=lambda c: sorted(c)):   # classes no original join keyed on (region equalities)
            if c not in ordered_classes:
                ordered_classes.append(c)
                lk.append(sorted(c & n.left.avail)[0]); rk.append(sorted(c & n.right.avail)[0])
        region = None
        for i, (lines, refs) in enumerate(extra):
            if refs <= n.avail and not (refs <= n.left.avail or refs <= n.right.avail):
                if region is not None:
                    raise PatchError("two non-key join predicates would land on the same new join; send a full module for this tree")
                region = lines
                extra[i] = (lines, {"<placed>"})
        if not lk and region is None:
            raise PatchError(f"({l} {r}) has no join key between its inputs: that would be a cross product")
        counter[0] += 1
        n.name = root_name if n is tree else f"%p{counter[0]}"
        strategy = n.decisions.pop("strategy", "hash" if lk else "nested_loop")
        build_side = n.decisions.pop("build", "left")
        if build_side not in ("left", "right"):
            raise PatchError("build must be left or right")
        if not lk and strategy == "hash":
            strategy = "nested_loop"
        keys = f"  on [{','.join(lk)}] = [{','.join(rk)}]" if lk else ""
        body = region if region is not None else ["      tuples.return"]
        tail = f"    }}  strategy = {strategy} build = {build_side}"
        if lk:
            tail += " attributes {nulls_equal = [" + ", ".join("0 : i8" for _ in lk) + "]}"
        seg = Seg([f"    {n.name} = dbq.join inner {l}, {r}{keys} (%arg0: !tuples.tuple){{"] + body + [tail])
        seg.op = sv.Op(kind="join", results=[n.name], operands=[l, r], text="\n".join(seg.lines))
        sv._annotate(seg.op)
        for k, v in n.decisions.items():
            _set_attr(seg, k, v)
        new_segs.append(seg)
        log.append(f"{n.name} = join({l}, {r}) on {', '.join(f'{a} = {b}' for a, b in zip(lk, rk)) or 'predicate only'}, {strategy}, build = {build_side}")
        return n.name

    build(tree)
    left_over = [refs for _, refs in extra if refs != {"<placed>"}]
    if left_over:
        raise PatchError("a non-key join predicate of the cluster could not be placed (internal error)")
    pos = segs.index(root)
    cluster_ids = {id(s) for s in cluster}
    kept = [s for s in segs[:pos] if id(s) not in cluster_ids]
    segs[:] = kept + new_segs + [s for s in segs[pos + 1:] if id(s) not in cluster_ids]
    return f"{root_name}: new join tree over {', '.join(leaves)}: " + "; ".join(log)


_DIRECTIVE = re.compile(r"^(set|unset|pushdown|tree|keys|swap)\s+(%[\w$.#]+|result|@\w+)\s*(.*)$")


def _find_table(segs: list[Seg], name: str) -> Seg:
    for s in segs:
        if s.op is not None and s.op.kind == "table" and re.match(rf"\s*dbq\.table {re.escape(name)}\b", s.lines[0]):
            return s
    raise PatchError(f"no dbq.table {name} in the plan")


def _set_table_attr(seg: Seg, key: str, value: str) -> str:
    """Storage decisions of a base table: `set @lineitem residency = "pinned_stream"`."""
    if key not in ("residency", "string_predicates"):
        raise PatchError(f"`{key}` is not a table decision (allowed: residency, string_predicates)")
    if not re.fullmatch(r"\"\w+\"", value) or value.strip('"') not in sv.DECISION_ENUMS[key]:
        raise PatchError(f"{key} takes one of " + ", ".join(f'"{v}"' for v in sorted(sv.DECISION_ENUMS[key])))
    line = seg.lines[0]
    m = re.search(rf"\b{key} = \"\w+\"", line)
    if m:
        seg.lines[0] = line[: m.start()] + f"{key} = {value}" + line[m.end():]
    else:
        m = re.match(r"(\s*dbq\.table @\w+ \{)", line)
        if not m:
            raise PatchError("cannot place a table attribute on: " + line.strip()[:80])
        seg.lines[0] = m.group(1) + f"{key} = {value}, " + line[m.end():]
    _refresh(seg)
    return f"{seg.lines[0].split()[1]}: {key} = {value}"


def apply(start_ir: str, patch_text: str) -> tuple[str, list[str]]:
    segs = _segments(start_ir)
    directives = []
    for raw in patch_text.splitlines():
        line = re.split(r"(?:^|\s)#", raw, maxsplit=1)[0].strip()   # a comment starts with `#` at the line start or after a space (`%3#1` is a name)
        if not line:
            continue
        m = _DIRECTIVE.match(line)
        if not m:
            raise PatchError(f"cannot parse patch line `{raw.strip()}` (expected set / unset / pushdown / keys / swap / tree)")
        directives.append(m.groups())
    if not directives:
        raise PatchError("empty patch")
    log: list[str] = []
    for kind, name, rest in directives:          # trees first: they create the joins later directives may address
        if kind == "tree":
            if not rest.startswith("="):
                raise PatchError(f"tree {name} needs `= (...)`")
            log.append(_tree(segs, name, rest[1:].strip()))
    for kind, name, rest in directives:
        if kind == "tree":
            continue
        if name.startswith("@"):   # a base table: storage decisions only
            seg = _find_table(segs, name)
            if kind == "set":
                m = re.fullmatch(r"(\w+)\s*=\s*(.+)", rest.strip())
                if not m:
                    raise PatchError(f"set {name} needs `key = value`")
                log.append(_set_table_attr(seg, m.group(1), m.group(2).strip()))
            elif kind == "unset":
                key = rest.strip()
                t = re.sub(rf"\b{key} = \"\w+\",? ?", "", seg.lines[0])
                seg.lines[0] = t
                _refresh(seg)
                log.append(f"{name}: removed {key}")
            else:
                raise PatchError(f"`{kind}` does not apply to a table")
            continue
        seg = _find(segs, name)
        if kind == "set":
            m = re.fullmatch(r"(\w+)\s*=\s*(.+)", rest.strip())
            if not m:
                raise PatchError(f"set {name} needs `key = value`")
            log.append(_set_attr(seg, m.group(1), m.group(2).strip()))
        elif kind == "unset":
            log.append(_unset_attr(seg, rest.strip()))
        elif kind == "keys":
            log.append(_keys(seg, rest))
        elif kind == "swap":
            other = rest.strip()
            if not other.startswith("%"):
                raise PatchError("swap takes two filter names: swap %2 %3")
            log.append(_swap(segs, seg, _find(segs, other)))
        else:
            log.append(_pushdown(seg, rest))
    return _join(segs), log


def main(argv: list[str]) -> int:
    if len(argv) != 2:
        print(__doc__)
        return 2
    try:
        ir, log = apply(Path(argv[0]).read_text(), Path(argv[1]).read_text())
    except PatchError as e:
        print("patch error:", e, file=sys.stderr)
        return 1
    print(ir, end="")
    print("\n".join("# " + l for l in log), file=sys.stderr)
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
