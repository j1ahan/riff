"""Execute a device plan (JSON from dbq-device-cut) on a backend and produce an Arrow table.

Late materialization: a relation is a set of row-id arrays, one per base-table scan it contains (keyed by
the scan's column scope, e.g. "ci"), plus a row count. Columns are gathered from the device-resident base
columns only when a predicate, a join key, an aggregate or the output needs them, so joins manipulate
indices only. Strings are dictionary codes throughout (dictionary sorted in binary order): predicates on
strings are evaluated on the dictionary (CPU, small) and applied by a gather; MIN/MAX of a string column is
the MIN/MAX code. Inner equi-joins on integer keys use the key domain directly: the side with unique keys
(known from the base column statistics, surviving filters) gets a position table over the domain, the other
side gathers; with duplicates on both sides the smaller side becomes a CSR and the probe side is expanded.

Expressions: constants, casts, decimal arithmetic (int64 scaled, division in float64), comparisons, and/or/not,
isnull, between, oneof, LIKE, SUBSTRING (constant bounds, via the dictionary), EXTRACT(year|month|day) (lookup
table), CASE (scf.if), extui. Aggregates: count, sum, avg, min, max, any; group keys int/string/date, several
keys as a dense composite key. map, sort, topk, limit (permutation on the CPU).

Not supported (NotImplementedError naming the construct): non-inner joins, join predicates beyond the
equi-keys, string keys, nullable_get_val etc. on values the executor cannot type.
"""
from __future__ import annotations

import time
from dataclasses import dataclass, field

import numpy as np
import pyarrow as pa
import pyarrow.compute as pc

from .backends import INT32_MAX
from .store import NULL_INT, NULL_INT64, Column, Store

import datetime as _dt
import re as _re
from decimal import Decimal as _Decimal
from decimal import Decimal


@dataclass
class Scalar:
    """A typed constant: decimal (int scaled by 10^scale) or date (days since epoch)."""
    value: int
    kind: str
    scale: int = 0


def _parse_type(ty: str):
    """'decimal(p,s)' -> ('decimal', s); 'date' -> ('date', 0); else (ty, 0)."""
    m = _re.match(r"decimal\((\d+),(\d+)\)", ty or "")
    if m:
        return "decimal", int(m.group(2))
    if ty == "date":
        return "date", 0
    return ty, 0


def to_scaled(const, scale: int) -> int:
    """A constant (int, float, numeric string) as an integer scaled by 10^scale (exact for strings)."""
    if isinstance(const, Scalar):
        return const.value * 10 ** (scale - const.scale) if scale >= const.scale else const.value // 10 ** (const.scale - scale)
    d = _Decimal(str(const))
    return int((d * (10 ** scale)).to_integral_value())


def to_days(const) -> int:
    if isinstance(const, Scalar):
        return const.value
    if isinstance(const, (int, np.integer)):
        return int(const)
    return (_dt.date.fromisoformat(str(const)[:10]) - _dt.date(1970, 1, 1)).days


class DeviceStore:
    """Device-resident copies of base columns (the executor's premise: the data lives on the device)."""

    def __init__(self, store: Store, backend):
        self.store, self.be = store, backend
        self._arrays: dict[tuple[str, str], object] = {}
        self._valid: dict[tuple[str, str], object] = {}
        self.upload_s = 0.0

    def column(self, table: str, name: str) -> Column:
        return self.store.column(table, name)

    def array(self, table: str, name: str):
        k = (table, name)
        if k not in self._arrays:
            t0 = time.perf_counter()
            c = self.store.column(table, name)
            self._arrays[k] = self.be.arr(c.values)
            if c.valid is not None:
                self._valid[k] = self.be.arr(c.valid)
            self.be.sync(self._arrays[k])
            self.upload_s += time.perf_counter() - t0
        return self._arrays[k]

    def valid(self, table: str, name: str):
        self.array(table, name)
        return self._valid.get((table, name))

    def flat_dictionary(self, c: Column):
        """Device copies of (offsets, chars) of a string column's dictionary (uploaded once)."""
        k = ("__dict__", id(c))
        if k not in self._arrays:
            offsets, chars = c.flat_dictionary()
            self._arrays[k] = (self.be.arr(offsets), self.be.arr(chars))
            self.be.sync(*self._arrays[k])
        return self._arrays[k]


@dataclass
class Val:
    """A nullable device value in an expression: array, validity (None = never null), source column (for
    dictionary lookups on strings; None for computed values)."""
    arr: object
    valid: object | None
    meta: Column | None


@dataclass
class ColRef:
    scope: str          # which row-id array of the relation this column follows
    table: str
    column: Column


@dataclass
class Rel:
    n: int
    rids: dict[str, object | None] = field(default_factory=dict)   # scope -> row ids into the base table (None = all rows, identity)
    dup: dict[str, bool] = field(default_factory=dict)             # scope -> rows of this scan may repeat in the relation
    cols: dict[str, ColRef] = field(default_factory=dict)          # key "scope::name" -> base column reference
    computed: dict[str, object] = field(default_factory=dict)      # key -> device array aligned with the relation (aggregates)
    computed_meta: dict[str, Column] = field(default_factory=dict)
    computed_valid: dict[str, object] = field(default_factory=dict)
    _memo: dict = field(default_factory=dict)


class Executor:
    def __init__(self, dstore: DeviceStore, tables: dict | None = None):
        self.tables = tables or {}   # storage decisions per base table from the plan JSON ("tables": {name: {string_predicates, sort_by}})
        self.ds, self.be = dstore, dstore.be
        self.timings: list[tuple[str, float]] = []
        self.notes: list[str] = []
        self.cpu_pred_ms = 0.0  # predicate work done on the CPU side (dictionary lookups, LIKE on dictionaries)

    def _cpu(self, fn, *a):
        t0 = time.perf_counter()
        r = fn(*a)
        self.cpu_pred_ms += (time.perf_counter() - t0) * 1e3
        return r

    # ------------------------------------------------------------------ plan
    def map(self, p: dict, rel: Rel) -> Rel:
        out = Rel(rel.n, dict(rel.rids), dict(rel.dup), dict(rel.cols), dict(rel.computed), dict(rel.computed_meta), dict(rel.computed_valid))
        for c in p["computed"]:
            v = self.expr(rel, c["expr"])
            kind, scale = _parse_type(c["type"])
            if isinstance(v, Scalar) or not isinstance(v, Val):
                val = v.value if isinstance(v, Scalar) else v
                arr = self.be.const_like(self.be.arange(rel.n), 0)
                arr = self.be.to_int64(arr)
                arr = self.be.arith("add", arr, val)
                v = Val(arr, None, Column(c["as"], kind if kind in ("decimal", "date") else "int", None, None, None, scale=scale))
            meta = v.meta if v.meta is not None else Column(c["as"], "int", None, None, None)
            if kind == "decimal" and meta.kind == "decimal" and meta.scale != scale:
                a = self.be.to_int64(v.arr)
                a = self.be.arith("mul", a, 10 ** (scale - meta.scale)) if scale > meta.scale else self.be.floordiv_pow10(a, meta.scale - scale)
                v = Val(a, v.valid, Column(c["as"], "decimal", None, None, None, scale=scale))
            out.computed[c["as"]] = v.arr
            out.computed_meta[c["as"]] = Column(c["as"], v.meta.kind if v.meta is not None else "int", None, None, None, scale=(v.meta.scale if v.meta is not None else 0))
            if v.valid is not None:
                out.computed_valid[c["as"]] = v.valid
        return out

    def sort(self, p: dict, rel: Rel, k: int | None = None) -> Rel:
        """Sort (and optionally keep the first k rows) by the sort specs; the permutation is computed on the
        CPU (numpy lexsort over the key columns) and applied to row ids and computed columns on the device."""
        be = self.be
        if rel.n == 0:
            return rel
        keys = []
        for sp in reversed(p["specs"]):   # lexsort: last key is primary
            v = be.np(self.values(rel, sp["col"]))
            if sp["order"] == "desc":
                v = -v.astype(np.int64) if v.dtype.kind in "iu" else -v
            keys.append(v)
        perm = np.lexsort(keys).astype(np.int32)
        if k is not None:
            perm = perm[:k]
        self.notes.append(f"{'topk' if k is not None else 'sort'} permutation computed on the CPU ({rel.n} rows)")
        return self.permute(rel, be.arr(perm))

    def limit(self, k: int, rel: Rel) -> Rel:
        if rel.n <= k:
            return rel
        return self.permute(rel, self.be.arange(k))

    def permute(self, rel: Rel, idx) -> Rel:
        be = self.be
        out = Rel(int(idx.shape[0]), {}, dict(rel.dup), dict(rel.cols))
        for s, rid in rel.rids.items():
            out.rids[s] = idx if rid is None else be.gather(rid, idx)
        for key, a in rel.computed.items():
            out.computed[key] = be.gather(a, idx)
            out.computed_meta[key] = rel.computed_meta[key]
            if key in rel.computed_valid:
                out.computed_valid[key] = be.gather(rel.computed_valid[key], idx)
        return out

    def run(self, root: dict) -> pa.Table:
        t0 = time.perf_counter()
        rel = self.node(root["plan"])
        table = self.to_arrow(rel, root["output"])
        self.timings.append(("total", (time.perf_counter() - t0) * 1e3))
        return table

    def node(self, p: dict) -> Rel:
        op = p["op"]
        t0 = time.perf_counter()
        if op == "scan":
            r = self.scan(p)
        elif op == "filter":
            r = self.filter(self.node(p["input"]), p["predicate"])
        elif op == "join":
            r = self.join(p, self.node(p["left"]), self.node(p["right"]))
        elif op == "aggregate":
            r = self.aggregate(p, self.node(p["input"]))
        elif op == "map":
            r = self.map(p, self.node(p["input"]))
        elif op == "sort":
            r = self.sort(p, self.node(p["input"]))
        elif op == "topk":
            r = self.sort(p, self.node(p["input"]), k=int(p["k"]))
        elif op == "limit":
            r = self.limit(int(p["k"]), self.node(p["input"]))
        else:
            raise NotImplementedError(f"device executor: operator {op}")
        self.be.sync(*[a for a in r.rids.values() if a is not None], *r.computed.values())
        self.timings.append((op, (time.perf_counter() - t0) * 1e3))
        return r

    # ------------------------------------------------------------------ column access
    def values(self, rel: Rel, key: str):
        """Device array of a column aligned with the relation (gathered through the scan's row ids)."""
        if key in rel.computed:
            return rel.computed[key]
        if ("v", key) in rel._memo:
            return rel._memo[("v", key)]
        c = rel.cols[key]
        base = self.ds.array(c.table, c.column.name)
        rid = rel.rids[c.scope]
        v = base if rid is None else self.be.gather(base, rid)
        rel._memo[("v", key)] = v
        return v

    def valid(self, rel: Rel, key: str):
        if key in rel.computed:
            return rel.computed_valid.get(key)
        c = rel.cols[key]
        base = self.ds.valid(c.table, c.column.name)
        if base is None:
            return None
        rid = rel.rids[c.scope]
        return base if rid is None else self.be.gather(base, rid)

    def meta(self, rel: Rel, key: str) -> Column:
        return rel.computed_meta[key] if key in rel.computed else rel.cols[key].column

    # ------------------------------------------------------------------ scan with pushed-down filters
    def scan(self, p: dict) -> Rel:
        table = p["table"]
        # row-id scope of this scan: the column prefix, made unique per scan instance (two scans of a table can
        # share a prefix, and one scan's columns can carry two prefixes)
        self._scans = getattr(self, "_scans", 0) + 1
        scope = (next(iter(p["columns"])).split("::")[0] if p["columns"] else table) + f"#{self._scans}"
        n = len(self.ds.column(table, next(iter(p["columns"].values()))["column"])) if p["columns"] else self.ds.store.num_rows(table)
        mask = None
        for f in p["filters"]:
            m = self.pushdown_mask(table, f)
            if m is None:
                continue
            mask = m if mask is None else self.be.logical_and(mask, m)
        rel = Rel(n)
        rid = None
        if mask is not None:
            rid = self.be.nonzero(mask)
            rel.n = int(rid.shape[0])
        rel.rids[scope] = rid
        rel.dup[scope] = False
        for key, v in p["columns"].items():
            rel.cols[key] = ColRef(scope, table, self.ds.column(table, v["column"]))
        return rel

    def pushdown_mask(self, table: str, f: dict):
        be, op = self.be, f["op"]
        c = self.ds.column(table, f["column"])
        a = self.ds.array(table, f["column"])
        valid = self.ds.valid(table, f["column"])
        if op == "notnull":
            return valid
        if op == "in":
            vals = f["values"]
            if c.kind == "string":
                return self.string_in(c, a, [str(v) for v in vals])
            m = None
            for v in vals:
                q = be.cmp("eq", a, int(v))
                m = q if m is None else be.logical_or(m, q)
            return m if valid is None else be.logical_and(m, valid)
        m = self.cmp_values(c, a, op, f["value"])
        return m if valid is None else be.logical_and(m, valid)

    def row_predicates(self, c: Column) -> bool:
        return self.tables.get(c.table, {}).get("string_predicates") == "row"

    def string_rows(self, c: Column, codes, pattern: str, exact: bool):
        """string_predicates = "row": match every row's string (materialized from the dictionary) on the device."""
        offsets, chars = self.ds.flat_dictionary(c)
        self.notes.append(f"{c.table}.{c.name}: row-wise string predicate")
        return self.be.string_rows(offsets, chars, codes, pattern, exact)

    def string_in(self, c: Column, codes, values: list[str]):
        """Membership of a string column in a constant list: a bool table over the dictionary (default) or
        one row-wise exact match per value (string_predicates = "row")."""
        be = self.be
        if self.row_predicates(c):
            m = None
            for v in values:
                q = self.string_rows(c, codes, v, True)
                m = q if m is None else be.logical_or(m, q)
            return m if m is not None else be.const_like(codes, False)
        tbl = np.zeros(len(c.dictionary) + 1, dtype=bool)  # slot len(dict) answers code -1 (NULL) -> False
        tbl[self._cpu(c.codes_of, values)] = True
        return be.gather(be.arr(tbl), be.where(be.cmp("gte", codes, 0), codes, len(c.dictionary)))

    def cmp_values(self, c: Column, a, op: str, const):
        """Compare a device array of column c with a constant (strings via the sorted dictionary)."""
        be = self.be
        if c.kind == "string":
            s = str(const)
            if op in ("eq", "neq"):
                if self.row_predicates(c):
                    m = self.string_rows(c, a, s, True)
                else:
                    code = self._cpu(c.code_of, s)
                    m = be.cmp("eq", a, code)
                return m if op == "eq" else be.logical_and(be.logical_not(m), be.cmp("gte", a, 0))
            lb = self._cpu(c.lower_bound_code, s)            # codes < lb are < s
            exact = self._cpu(c.code_of, s)
            if op == "lt":
                m = be.cmp("lt", a, lb)
            elif op == "lte":
                m = be.cmp("lt", a, lb + (1 if exact >= 0 else 0))
            elif op == "gt":
                m = be.cmp("gte", a, lb + (1 if exact >= 0 else 0))
            else:
                m = be.cmp("gte", a, lb)
            return be.logical_and(m, be.cmp("gte", a, 0))
        if c.kind == "bool":
            return be.cmp(op, a, bool(const))
        if c.kind == "decimal":
            return be.cmp(op, a, to_scaled(const, c.scale))
        if c.kind == "date":
            return be.cmp(op, a, to_days(const))
        if isinstance(const, Scalar):
            const = const.value
        return be.cmp(op, a, const)

    # ------------------------------------------------------------------ filter with an expression tree
    def filter(self, rel: Rel, pred: dict) -> Rel:
        mask = self.truth(self.expr(rel, pred))
        if isinstance(mask, bool):  # constant predicate (e.g. a folded `true`)
            return rel if mask else self.select(rel, self.be.arange(0))
        idx = self.be.nonzero(mask)
        return self.select(rel, idx)

    def select(self, rel: Rel, idx) -> Rel:
        """Rows idx (positions in rel) -> new relation."""
        out = Rel(int(idx.shape[0]), {}, dict(rel.dup), dict(rel.cols))
        for s, rid in rel.rids.items():
            out.rids[s] = idx if rid is None else self.be.gather(rid, idx)
        for k, a in rel.computed.items():
            out.computed[k] = self.be.gather(a, idx)
            out.computed_meta[k] = rel.computed_meta[k]
            if k in rel.computed_valid:
                out.computed_valid[k] = self.be.gather(rel.computed_valid[k], idx)
        return out

    def truth(self, v):
        """SQL three-valued -> bool mask (or a Python bool for constants): a Val is true iff valid and value."""
        if isinstance(v, Val):
            return v.arr if v.valid is None else self.be.logical_and(v.arr, v.valid)
        return v

    def _combine(self, parts, is_and):
        """and/or over masks and Python bools."""
        consts = [x for x in parts if isinstance(x, bool)]
        arrays = [x for x in parts if not isinstance(x, bool)]
        if is_and and any(c is False for c in consts):
            return False
        if not is_and and any(c is True for c in consts):
            return True
        if not arrays:
            return is_and  # all-true and / all-false or
        m = arrays[0]
        for q in arrays[1:]:
            m = self.be.logical_and(m, q) if is_and else self.be.logical_or(m, q)
        return m

    def expr(self, rel: Rel, e: dict):
        """-> Val (nullable device value), a device bool mask, or a Python constant."""
        be = self.be
        if "col" in e:
            return Val(self.values(rel, e["col"]), self.valid(rel, e["col"]), self.meta(rel, e["col"]))
        if "const" in e:
            kind, scale = _parse_type(e.get("type"))
            if kind == "decimal":
                return Scalar(to_scaled(e["const"], scale), "decimal", scale)
            if kind == "date":
                return Scalar(to_days(e["const"]), "date")
            return e["const"]
        if "cast" in e:
            v = self.expr(rel, e["cast"])
            kind, scale = _parse_type(e["type"])
            if isinstance(v, Scalar):
                return Scalar(to_scaled(v, scale), "decimal", scale) if kind == "decimal" else v
            if not isinstance(v, Val):
                return Scalar(to_scaled(v, scale), "decimal", scale) if kind == "decimal" else v
            src = v.meta.kind if v.meta is not None else "int"
            if kind == "decimal":
                s0 = v.meta.scale if (v.meta is not None and src == "decimal") else 0
                a = be.to_int64(v.arr)
                if scale > s0:
                    a = be.arith("mul", a, 10 ** (scale - s0))
                elif scale < s0:
                    a = be.floordiv_pow10(a, s0 - scale)
                return Val(a, v.valid, Column("cast", "decimal", None, None, None, scale=scale))
            if kind in ("f64", "f32"):
                a = be.to_f64(v.arr)
                if src == "decimal":
                    a = be.arith("div", a, float(10 ** v.meta.scale))
                return Val(a, v.valid, Column("cast", "float", None, None, None))
            if kind in ("i32", "i64") and src == "decimal":
                return Val(be.floordiv_pow10(be.to_int64(v.arr), v.meta.scale), v.valid, Column("cast", "int", None, None, None))
            return v
        if "arith" in e:
            l, r = self.expr(rel, e["left"]), self.expr(rel, e["right"])
            kind, scale = _parse_type(e["type"])
            op = e["arith"]
            if not isinstance(l, Val) and not isinstance(r, Val):
                raise NotImplementedError("arithmetic on two constants")
            valid = None
            for x in (l, r):
                if isinstance(x, Val) and x.valid is not None:
                    valid = x.valid if valid is None else be.logical_and(valid, x.valid)
            def dec_scale(x):
                return x.scale if isinstance(x, Scalar) else (x.meta.scale if x.meta is not None and x.meta.kind == "decimal" else 0)
            def as_dev(x, target_scale=None):
                if isinstance(x, Val):
                    a = be.to_int64(x.arr) if x.meta is None or x.meta.kind != "float" else x.arr
                    if target_scale is not None and dec_scale(x) != target_scale:
                        a = be.arith("mul", a, 10 ** (target_scale - dec_scale(x))) if target_scale > dec_scale(x) else be.floordiv_pow10(a, dec_scale(x) - target_scale)
                    return a
                return to_scaled(x, target_scale if target_scale is not None else dec_scale(x)) if isinstance(x, Scalar) or kind == "decimal" else x
            if kind == "decimal":
                if op == "mul":
                    res = be.arith("mul", as_dev(l), as_dev(r))
                    got = dec_scale(l) + dec_scale(r)
                    if got != scale:
                        res = be.arith("mul", res, 10 ** (scale - got)) if scale > got else be.floordiv_pow10(res, got - scale)
                elif op in ("add", "sub"):
                    res = be.arith(op, as_dev(l, scale), as_dev(r, scale))
                else:  # div: computed in float64, rounded to the declared scale
                    fl = be.to_f64(as_dev(l)) if isinstance(l, Val) else float(to_scaled(l, dec_scale(l)))
                    fr = be.to_f64(as_dev(r)) if isinstance(r, Val) else float(to_scaled(r, dec_scale(r)))
                    q = be.arith("div", fl, fr)                      # value * 10^(sl - sr)
                    self.notes.append(f"decimal division evaluated in float64 (declared {e['type']})")
                    return Val(be.arith("mul", q, float(10 ** (dec_scale(r) - dec_scale(l)))), valid, Column("div", "float", None, None, None))
                return Val(res, valid, Column(op, "decimal", None, None, None, scale=scale))
            res = be.arith(op, as_dev(l), as_dev(r))
            return Val(res, valid, Column(op, "float" if kind in ("f64", "f32") else "int", None, None, None))
        if "call" in e:
            if e["call"] == "Like":
                v, pat = self.expr(rel, e["args"][0]), self.expr(rel, e["args"][1])
                if not isinstance(v, Val) or v.meta is None or v.meta.kind != "string" or not isinstance(pat, str):
                    raise NotImplementedError("Like only on a string column with a constant pattern")
                if self.row_predicates(v.meta):
                    return Val(self.string_rows(v.meta, v.arr, pat, False), v.valid, None)
                if getattr(be, "like_dictionary", None) is not None:   # LIKE evaluated on the device over the flat dictionary
                    offsets, chars = self.ds.flat_dictionary(v.meta)
                    tbl = be.like_dictionary(offsets, chars, pat)
                    codes = v.arr
                    hit = be.gather_default(tbl, codes, False)             # code -1 (NULL) -> False
                    return Val(hit, v.valid, None)
                tbl = be.arr(self._cpu(v.meta.like_table, pat))
                codes = v.arr
                return Val(be.gather(tbl, be.where(be.cmp("gte", codes, 0), codes, len(v.meta.dictionary))), v.valid, None)
            if e["call"] == "Substring":
                v, start, length = (self.expr(rel, a) for a in e["args"])
                if not isinstance(v, Val) or v.meta is None or v.meta.kind != "string" or isinstance(start, Val) or isinstance(length, Val):
                    raise NotImplementedError("Substring only on a string column with constant start and length")
                return self.substring(v, int(start), int(length))
            if e["call"] == "ExtractFromDate":
                part, v = self.expr(rel, e["args"][0]), self.expr(rel, e["args"][1])
                if not isinstance(v, Val) or v.meta is None or v.meta.kind != "date" or not isinstance(part, str):
                    raise NotImplementedError("ExtractFromDate only on a date column with a constant part")
                return self.extract_date(v, part)
            raise NotImplementedError(f"runtime call {e['call']}")
        if "cmp" in e:
            l, r = self.expr(rel, e["left"]), self.expr(rel, e["right"])
            if isinstance(l, Val) and not isinstance(r, Val):
                return Val(self.cmp_val_const(l, e["cmp"], r), l.valid, None)
            if isinstance(r, Val) and not isinstance(l, Val):
                flip = {"eq": "eq", "neq": "neq", "lt": "gt", "gt": "lt", "lte": "gte", "gte": "lte"}[e["cmp"]]
                return Val(self.cmp_val_const(r, flip, l), r.valid, None)
            if isinstance(l, Val) and isinstance(r, Val):
                valid = l.valid if r.valid is None else (r.valid if l.valid is None else be.logical_and(l.valid, r.valid))
                la, ra = l.arr, r.arr
                if l.meta is not None and r.meta is not None and l.meta.kind == "decimal" and r.meta.kind == "decimal" and l.meta.scale != r.meta.scale:
                    sc = max(l.meta.scale, r.meta.scale)
                    la = be.arith("mul", be.to_int64(la), 10 ** (sc - l.meta.scale))
                    ra = be.arith("mul", be.to_int64(ra), 10 ** (sc - r.meta.scale))
                return Val(be.cmp(e["cmp"], la, ra), valid, None)
            raise NotImplementedError("compare of two constants")
        if "and" in e or "or" in e:
            is_and = "and" in e
            return self._combine([self.truth(self.expr(rel, x)) for x in e["and" if is_and else "or"]], is_and)
        if "not" in e:
            v = self.expr(rel, e["not"])
            if isinstance(v, Val):  # NOT NULL is NULL -> false under truth()
                return Val(be.logical_not(v.arr), v.valid, None)
            if isinstance(v, bool):
                return not v
            return be.logical_not(v)
        if "isnull" in e:
            v = self.expr(rel, e["isnull"])
            if isinstance(v, Val):
                return be.const_like(v.arr, False) if v.valid is None else be.logical_not(v.valid)
            return False
        if "as_nullable" in e:
            return self.expr(rel, e["as_nullable"])
        if "derive_truth" in e:
            return self.truth(self.expr(rel, e["derive_truth"]))
        if "oneof" in e:
            v = self.expr(rel, e["oneof"])
            vals = [x["const"] for x in e["values"]]
            if not isinstance(v, Val):
                raise NotImplementedError("oneof on a constant")
            if v.meta is not None and v.meta.kind == "string":
                return Val(self.string_in(v.meta, v.arr, [str(x) for x in vals]), v.valid, None)
            m = None
            for x in vals:
                q = be.cmp("eq", v.arr, x)
                m = q if m is None else be.logical_or(m, q)
            return Val(m, v.valid, None)
        if "if" in e:
            cond = self.truth(self.expr(rel, e["if"]))
            t, f = self.expr(rel, e["then"]), self.expr(rel, e["else"])
            kind, scale = _parse_type(e["type"])
            if isinstance(cond, bool):
                return t if cond else f
            def branch(x):
                if isinstance(x, Val):
                    a = x.arr
                    if kind == "decimal":
                        s0 = x.meta.scale if x.meta is not None and x.meta.kind == "decimal" else 0
                        a = be.to_int64(a)
                        if scale != s0:
                            a = be.arith("mul", a, 10 ** (scale - s0)) if scale > s0 else be.floordiv_pow10(a, s0 - scale)
                    return a, x.valid
                if kind == "decimal":
                    return to_scaled(x, scale), None
                if kind == "date":
                    return to_days(x), None
                return (x.value if isinstance(x, Scalar) else x), None
            (ta, tv), (fa, fv) = branch(t), branch(f)
            if not isinstance(t, Val) and not isinstance(f, Val):
                raise NotImplementedError("CASE with two constant branches")
            arr = be.where(cond, ta, fa)
            valid = None
            if tv is not None or fv is not None:
                valid = be.where(cond, tv if tv is not None else be.const_like(cond, True), fv if fv is not None else be.const_like(cond, True))
            meta_kind = "decimal" if kind == "decimal" else ("date" if kind == "date" else ("float" if kind in ("f64", "f32") else ("string" if kind == "string" else "int")))
            src = t if isinstance(t, Val) else f
            if meta_kind == "string":   # both branches must share the dictionary (same column)
                return Val(arr, valid, src.meta)
            return Val(arr, valid, Column("case", meta_kind, None, None, None, scale=scale))
        if "extui" in e:
            m = self.truth(self.expr(rel, e["extui"]))
            if isinstance(m, bool):
                return int(m)
            return Val(be.as_int32(m), None, Column("extui", "int", None, None, None))
        if "nullable_get_val" in e:
            return self.expr(rel, e["nullable_get_val"])
        if "between" in e:
            lo = self.expr(rel, {"cmp": "gte" if e["lower_inclusive"] else "gt", "left": e["between"], "right": e["lower"]})
            hi = self.expr(rel, {"cmp": "lte" if e["upper_inclusive"] else "lt", "left": e["between"], "right": e["upper"]})
            return self._combine([self.truth(lo), self.truth(hi)], True)
        raise NotImplementedError(f"expression {list(e.keys())}")

    def substring(self, v: Val, start: int, length: int) -> Val:
        """SUBSTRING(col, start, length) on a dictionary-encoded string column: the substrings of the dictionary
        (CPU, once per column and argument pair) form a new sorted dictionary; the rows are recoded on the device."""
        c = v.meta
        k = ("__substr__", id(c), start, length)
        if k not in self.ds._arrays:
            def build():
                sub = pc.utf8_slice_codeunits(c.dictionary, max(start - 1, 0), max(start - 1, 0) + length)
                uniq = pc.unique(sub).sort()
                recode = pc.index_in(sub, value_set=uniq).to_numpy(zero_copy_only=False).astype(np.int32)
                return uniq, np.append(recode, -1)   # slot len(dict) answers code -1 (NULL) -> -1
            uniq, recode = self._cpu(build)
            newc = Column(f"substring({c.name},{start},{length})", "string", None, None, uniq, table=c.table)
            self.ds._arrays[k] = (self.be.arr(recode), newc)
            self.notes.append(f"{c.table}.{c.name}: substring dictionary ({len(c.dictionary)} -> {len(uniq)} entries) built on the CPU")
        recode, newc = self.ds._arrays[k]
        codes = self.be.gather(recode, self.be.where(self.be.cmp("gte", v.arr, 0), v.arr, len(c.dictionary)))
        return Val(codes, v.valid, newc)

    def extract_date(self, v: Val, part: str) -> Val:
        """EXTRACT(year|month|day FROM date): a lookup table over the day numbers (1970-01-01 .. 2149-12-31)."""
        part = part.lower()
        if part not in ("year", "month", "day"):
            raise NotImplementedError(f"ExtractFromDate {part}")
        k = ("__extract__", part)
        if k not in self.ds._arrays:
            days = np.arange(0, 65536, dtype="datetime64[D]")
            ymd = days.astype("datetime64[Y]").astype(int) + 1970 if part == "year" else (
                  days.astype("datetime64[M]").astype(int) % 12 + 1 if part == "month" else
                  (days - days.astype("datetime64[M]")).astype(int) + 1)
            self.ds._arrays[k] = self.be.arr(ymd.astype(np.int32))
        tbl = self.ds._arrays[k]
        idx = self.be.where(self.be.logical_and(self.be.cmp("gte", v.arr, 0), self.be.cmp("lt", v.arr, 65536)), v.arr, 0)
        return Val(self.be.gather(tbl, idx), v.valid, Column(f"{part}({v.meta.name})", "int", None, None, None))

    def cmp_val_const(self, v: Val, op: str, const):
        if v.meta is not None and v.meta.kind in ("string", "bool", "decimal", "date"):
            return self.cmp_values(v.meta, v.arr, op, const)
        if isinstance(const, str):
            raise NotImplementedError("comparison of a computed value with a string constant")
        return self.be.cmp(op, v.arr, const)

    # ------------------------------------------------------------------ inner equi-join on integer keys
    def key_unique(self, rel: Rel, key: str) -> bool:
        if key in rel.computed:
            return False
        c = rel.cols[key]
        return c.column.unique and not rel.dup[c.scope]

    def join(self, p: dict, left: Rel, right: Rel) -> Rel:
        be = self.be
        if p["kind"] != "inner":
            raise NotImplementedError(f"join kind {p['kind']}")
        if not p["left_keys"]:
            # key-less join (LingoDB's nested-loop form): take column equalities out of the predicate as keys
            eqs, rest = [], []
            parts = p["predicate"]["and"] if p.get("predicate") and "and" in p["predicate"] else ([p["predicate"]] if p.get("predicate") else [])
            for x in parts:
                if x.get("cmp") == "eq" and "col" in x.get("left", {}) and "col" in x.get("right", {}):
                    a, b = x["left"]["col"], x["right"]["col"]
                    if a in left.cols and b in right.cols:
                        eqs.append((a, b))
                        continue
                    if b in left.cols and a in right.cols:
                        eqs.append((b, a))
                        continue
                rest.append(x)
            if not eqs:
                raise NotImplementedError("join without equality keys (cross/theta join)")
            p = {**p, "left_keys": [a for a, _ in eqs], "right_keys": [b for _, b in eqs], "predicate": ({"and": rest} if rest else None)}
            self.notes.append(f"key-less join: {len(eqs)} equalities taken from the predicate as keys")
        if len(p["left_keys"]) != 1:
            # composite key: equi-join on the pair with a unique side (else the first), the rest as a residual predicate
            pairs = list(zip(p["left_keys"], p["right_keys"]))
            best = next((i for i, (a, b) in enumerate(pairs) if self.key_unique(left, a) or self.key_unique(right, b)), 0)
            rest = [{"cmp": "eq", "left": {"col": a}, "right": {"col": b}} for i, (a, b) in enumerate(pairs) if i != best]
            pred = {"and": rest + ([p["predicate"]] if p.get("predicate") else [])}
            p = {**p, "left_keys": [pairs[best][0]], "right_keys": [pairs[best][1]], "predicate": pred}
            self.notes.append(f"composite join key: joined on {pairs[best]}, {len(rest)} equalities as residual predicate")
        lk, rk = p["left_keys"][0], p["right_keys"][0]
        if self.meta(left, lk).kind != "int" or self.meta(right, rk).kind != "int":
            raise NotImplementedError("non-integer join keys")
        # strategy (decision): domain_position = position table over the key domain (needs a unique-key side),
        # csr = CSR over the build side; hash (LingoDB's default) = the executor's policy: position table when a
        # side has unique keys (smaller side first among equals), else CSR over the smaller side
        strat = p.get("strategy", "hash")
        lu, ru = self.key_unique(left, lk), self.key_unique(right, rk)
        if strat == "csr":
            lu = ru = False
        elif strat == "domain_position" and not (lu or ru):
            raise NotImplementedError(f"strategy = domain_position on {lk}={rk}: no side with unique keys")
        if lu and ru:
            side = "left" if left.n <= right.n else "right"
        elif lu or ru:
            side = "left" if lu else "right"
        else:
            side = "left" if left.n <= right.n else "right"
        if side != p.get("build", "left"):
            self.notes.append(f"join {lk}={rk}: built {side} (plan said {p.get('build')})")
        b, bkey, pr, pkey = (left, lk, right, rk) if side == "left" else (right, rk, left, lk)
        unique = lu if side == "left" else ru
        # a column defined by both inputs (LingoDB's optimizer can bind one column symbol on two scans, e.g.
        # @n2::@n_name on both nation scans of TPC-H Q8): the plan's build side wins, as in LingoDB's lowering,
        # where the gather after the hash lookup redefines the column from the build side
        probe_first = (right.cols, left.cols) if p.get("build", "left") == "left" else (left.cols, right.cols)
        out = Rel(0, {}, {**left.dup, **right.dup}, {**probe_first[0], **probe_first[1]})
        if left.n == 0 or right.n == 0:
            for s in out.dup:
                out.rids[s] = be.arange(0)
            return out
        bk, pk = self.values(b, bkey), self.values(pr, pkey)
        bvalid, pvalid = self.valid(b, bkey), self.valid(pr, pkey)
        dom = self.meta(b, bkey).vmax + 1 if bkey not in b.computed else int(be.max(bk)) + 1
        if dom > 200_000_000:
            raise NotImplementedError(f"join key domain {dom} too large for the dense path")
        bk_safe = bk if bvalid is None else be.where(bvalid, bk, -1)
        pk_safe = pk if pvalid is None else be.where(pvalid, pk, -1)
        if unique:
            pos = be.scatter_set(dom + 1, be.where(be.cmp("gte", bk_safe, 0), bk_safe, dom), be.arange(b.n), -1)
            m = be.gather_default(pos, pk_safe, -1)
            pidx = be.nonzero(be.cmp("gte", m, 0))
            bidx = be.gather(m, pidx)
            # rows of the build side may now repeat; probe rows keep their multiplicity
            for s in b.rids:
                out.dup[s] = True
        else:
            counts = be.bincount(be.where(be.cmp("gte", bk_safe, 0), bk_safe, dom), dom + 1)[:dom]
            order = self.argsort(bk_safe)
            start_all, _ = be.cumsum_exclusive(counts)
            cnt_p = be.gather_default(counts, pk_safe, 0)
            hits = be.nonzero(be.cmp("gt", cnt_p, 0))          # probe rows with at least one match (usually few)
            cnt_h = be.gather(cnt_p, hits)
            offsets, total = be.cumsum_exclusive(cnt_h)
            start_h = be.gather_default(start_all, be.gather(pk_safe, hits), 0)
            pidx_h, bidx = be.expand(None, cnt_h, offsets, total, self.as_int32(start_h), order)
            pidx = be.gather(hits, pidx_h)
            self.notes.append(f"join {lk}={rk}: {total} rows via CSR ({'strategy = csr' if strat == 'csr' else 'duplicate keys on both sides'})")
            for s in out.dup:
                out.dup[s] = True
        out.n = int(pidx.shape[0])
        for s, rid in b.rids.items():
            out.rids[s] = bidx if rid is None else be.gather(rid, bidx)
        for s, rid in pr.rids.items():
            out.rids[s] = pidx if rid is None else be.gather(rid, pidx)
        for src, idx in ((b, bidx), (pr, pidx)):
            for k, a in src.computed.items():
                out.computed[k] = be.gather(a, idx)
                out.computed_meta[k] = src.computed_meta[k]
                if k in src.computed_valid:
                    out.computed_valid[k] = be.gather(src.computed_valid[k], idx)
        if p.get("predicate") is not None:  # residual predicate (e.g. a second, redundant equality): filter the joined rows
            out = self.filter(out, p["predicate"])
        return out

    def argsort(self, a):
        return self.be.argsort(a)

    def as_int32(self, a):
        return self.be.as_int32(a)

    # ------------------------------------------------------------------ aggregation
    def aggregate(self, p: dict, rel: Rel) -> Rel:
        be = self.be
        groups = p["group_by"]
        out = Rel(0)
        if not groups:
            out.n = 1
            for a in p["aggregates"]:
                val, valid, meta = self.scalar_agg(rel, a)
                out.computed[a["as"]] = be.arr(np.array([val], dtype=np.int32 if meta.kind in ("int", "string", "bool", "date") else (np.int64 if meta.kind == "decimal" else np.float64)))
                out.computed_meta[a["as"]] = meta
                if not valid:
                    out.computed_valid[a["as"]] = be.arr(np.array([False]))
            return out
        # group keys: one int/string/date column uses its domain directly; several columns are combined into one
        # dense composite key (product of the key domains, rejected when it does not fit)
        kinfo = []
        for g in groups:
            m = self.meta(rel, g)
            if m.kind not in ("int", "string", "date"):
                raise NotImplementedError(f"group-by on a {m.kind} column ({g})")
            v = self.values(rel, g)
            lo = 0 if m.kind in ("int", "string") and g not in rel.computed and m.kind == "string" else None
            if m.kind == "int" and g not in rel.computed:
                lo, hi = 0, m.vmax
            elif m.kind == "string":
                lo, hi = 0, len(m.dictionary) - 1
            else:
                lo, hi = (int(be.min(v)), int(be.max(v))) if rel.n else (0, 0)
            kinfo.append((g, m, v, lo, hi - lo + 1))
        dom = 1
        for _, _, _, _, d in kinfo:
            dom *= max(d, 1)
        if dom > 200_000_000:
            raise NotImplementedError(f"group-by key domain {dom} too large for the dense path ({groups})")
        if len(kinfo) == 1:
            g, gmeta, keys, lo, d = kinfo[0]
            if lo:
                keys = be.arith("sub", be.to_int64(keys), lo)
        else:
            keys = None
            for g, m, v, lo, d in kinfo:
                part = be.to_int64(v)
                if lo:
                    part = be.arith("sub", part, lo)
                keys = part if keys is None else be.arith("add", be.arith("mul", keys, d), part)
            self.notes.append(f"group-by on {len(kinfo)} columns via a dense composite key (domain {dom})")
        keys = self.as_int32(keys) if dom < 2**31 else keys
        present = be.bincount(keys, dom) if rel.n else be.arr(np.zeros(0, dtype=np.int32))
        gidx = be.nonzero(be.cmp("gt", present, 0))
        out.n = int(gidx.shape[0])
        if len(kinfo) == 1:
            g, gmeta, _, lo, _ = kinfo[0]
            out.computed[g] = gidx if not lo else self.as_int32(be.arith("add", be.to_int64(gidx), lo))
            out.computed_meta[g] = gmeta
        else:
            rest = be.to_int64(gidx)
            for g, m, v, lo, d in reversed(kinfo):
                # rest = q * d + r
                r_ = be.arith("sub", rest, be.arith("mul", be.to_int64(self._floordiv(rest, d)), d))
                out.computed[g] = self.as_int32(be.arith("add", r_, lo))
                out.computed_meta[g] = m
                rest = self._floordiv(rest, d)
        for a in p["aggregates"]:
            fn = a["fn"]
            if fn in ("count_rows", "count"):
                out.computed[a["as"]] = be.gather(present, gidx)
                out.computed_meta[a["as"]] = Column(a["as"], "int", None, None, None)
            elif fn in ("sum", "avg"):
                src = self.values(rel, a["column"])
                smeta = self.meta(rel, a["column"])
                vmask = self.valid(rel, a["column"])
                vals = be.to_f64(src) if smeta.kind == "float" else be.to_int64(src)
                if vmask is not None:
                    vals = be.where(vmask, vals, 0)
                sums = be.gather(self.group_sums(dom, keys, vals), gidx)
                if fn == "sum":
                    out.computed[a["as"]] = sums
                    out.computed_meta[a["as"]] = Column(a["as"], smeta.kind, None, None, None, scale=smeta.scale)
                    if vmask is not None:
                        cnt = be.gather(be.bincount(keys, dom, weights=vmask), gidx)
                        out.computed_valid[a["as"]] = be.cmp("gt", cnt, 0)
                else:
                    cnt = be.gather(be.bincount(keys, dom, weights=vmask) if vmask is not None else present, gidx)
                    avg = be.arith("div", be.to_f64(sums), be.to_f64(cnt))
                    if smeta.kind == "decimal":
                        avg = be.arith("div", avg, float(10 ** smeta.scale))
                    out.computed[a["as"]] = avg
                    out.computed_meta[a["as"]] = Column(a["as"], "float", None, None, None)
                    self.notes.append("avg evaluated in float64")
            elif fn in ("min", "max"):
                kn, vn = be.np(keys), be.np(self.values(rel, a["column"]))
                vmask = self.valid(rel, a["column"])
                if vmask is not None:
                    ok = be.np(vmask).astype(bool)
                    kn, vn = kn[ok], vn[ok]
                if self.meta(rel, a["column"]).kind == "string":
                    ok2 = vn >= 0
                    kn, vn = kn[ok2], vn[ok2]
                res = np.full(dom, INT32_MAX if fn == "min" else -INT32_MAX, dtype=np.int64)
                (np.minimum if fn == "min" else np.maximum).at(res, kn, vn)
                vals = res[be.np(gidx)]
                out.computed[a["as"]] = be.arr(vals.astype(np.int32))
                out.computed_valid[a["as"]] = be.arr(vals != (INT32_MAX if fn == "min" else -INT32_MAX))
                out.computed_meta[a["as"]] = self.meta(rel, a["column"])
                self.notes.append(f"group-by {fn} computed on the CPU (numpy ufunc.at)")
            elif fn == "any":
                # any value of the group (the column is functionally dependent on the keys): last write wins
                src, smeta = self.values(rel, a["column"]), self.meta(rel, a["column"])
                vmask = self.valid(rel, a["column"])
                fill = -1 if smeta.kind == "string" else 0
                scatter = getattr(be, "scatter_any", be.scatter_set)
                out.computed[a["as"]] = be.gather(scatter(dom, keys, src, fill), gidx)
                out.computed_meta[a["as"]] = smeta
                if vmask is not None:
                    out.computed_valid[a["as"]] = be.gather(scatter(dom, keys, vmask, False), gidx)
            else:
                raise NotImplementedError(f"aggregate {fn}")
        return out

    def group_sums(self, dom: int, keys, vals):
        """Per-group sums over the key domain. Few groups (<= 64): one masked reduction per group (a
        scatter-add with a handful of bins is an atomic hotspot on the GPU); otherwise scatter-add."""
        be = self.be
        if dom <= 64:
            # few groups: a scatter-add serializes on a handful of addresses (and spreading it over blocks costs
            # more index arithmetic than it saves): one masked reduction per group
            out = np.zeros(dom, dtype=np.int64 if "float" not in str(getattr(vals, "dtype", "")) else np.float64)
            for g in range(dom):
                sel = be.where(be.cmp("eq", keys, g), vals, 0)
                out[g] = be.sum(sel) if out.dtype == np.int64 else float(be.np(sel).sum())
            return be.arr(out)
        return be.scatter_add(dom, keys, vals)

    def _floordiv(self, a, d: int):
        return self.be.to_int64(self.be.floordiv_int(a, d))

    def scalar_agg(self, rel: Rel, a: dict):
        be = self.be
        fn = a["fn"]
        if fn in ("sum", "avg"):
            meta = self.meta(rel, a["column"])
            if rel.n == 0:
                return 0, False, meta
            src = self.values(rel, a["column"])
            mask = self.valid(rel, a["column"])
            vals = be.to_f64(src) if meta.kind == "float" else be.to_int64(src)
            if mask is not None:
                vals = be.where(mask, vals, 0)
            total = be.sum(vals) if meta.kind != "float" else float(be.np(vals).sum())
            if fn == "sum":
                return total, True, Column(a["as"], meta.kind, None, None, None, scale=meta.scale)
            n = be.count_true(mask) if mask is not None else rel.n
            return (total / n) / (10 ** meta.scale if meta.kind == "decimal" else 1), True, Column(a["as"], "float", None, None, None)
        if fn in ("count_rows", "count"):
            if fn == "count" and a.get("column"):
                v = self.valid(rel, a["column"])
                if v is not None:
                    return be.count_true(v), True, Column(a["as"], "int", None, None, None)
            return rel.n, True, Column(a["as"], "int", None, None, None)
        if fn == "any":
            meta = self.meta(rel, a["column"])
            if rel.n == 0:
                return 0, False, meta
            mask = self.valid(rel, a["column"])
            first = be.arange(1)
            ok = True if mask is None else bool(be.np(be.gather(mask, first))[0])
            return int(be.np(be.gather(self.values(rel, a["column"]), first))[0]), ok, meta
        if fn in ("min", "max"):
            meta = self.meta(rel, a["column"])
            if rel.n == 0:
                return 0, False, meta
            src = self.values(rel, a["column"])
            mask = self.valid(rel, a["column"])
            if meta.kind == "string":
                nonnull = be.cmp("gte", src, 0)
                mask = nonnull if mask is None else be.logical_and(mask, nonnull)
            v = be.min(src, mask) if fn == "min" else be.max(src, mask)
            if v is None:
                return 0, False, meta
            return int(v), True, meta
        raise NotImplementedError(f"aggregate {fn}")

    # ------------------------------------------------------------------ output
    def to_arrow(self, rel: Rel, output: list[dict]) -> pa.Table:
        arrays, names = [], []
        for o in output:
            key, name, ty = o["col"], o["name"], o["type"]
            vals = self.be.np(self.values(rel, key))
            meta = self.meta(rel, key)
            v = self.valid(rel, key)
            valid = None if v is None else self.be.np(v).astype(bool)
            if meta is not None and meta.kind == "string":
                codes = vals.astype(np.int64)
                ok = codes >= 0 if valid is None else (valid & (codes >= 0))
                taken = pc.take(meta.dictionary, pa.array(np.where(ok, codes, 0), type=pa.int64()))
                arr = taken if ok.all() else pc.if_else(pa.array(ok), taken, pa.scalar(None, pa.string()))
                arr = arr.cast(pa.string())
                m = _re.match(r"char\((\d+)\)", ty or "")
                if m and int(m.group(1)) <= 2:   # LingoDB stores char(1..2) packed as fixed_size_binary[4 * n]
                    width = 4 * int(m.group(1))
                    raw = [None if v is None else v.encode("utf-8").ljust(width, b"\0")[:width] for v in arr.to_pylist()]
                    arr = pa.array(raw, type=pa.binary(width))
            elif ty in ("i32", "i64"):
                npv = vals.astype(np.int32 if ty == "i32" else np.int64)
                if valid is None and meta is not None and meta.kind == "int" and (npv == NULL_INT).any():
                    valid = npv != NULL_INT
                arr = pa.array(npv, mask=None if valid is None else ~valid)
            elif ty == "bool":
                arr = pa.array(vals.astype(bool), mask=None if valid is None else ~valid)
            elif ty.startswith("decimal"):
                kind, scale = _parse_type(ty)
                prec = int(ty[ty.index("(") + 1: ty.index(",")])
                if prec > 18 or (meta is not None and meta.kind == "float"):
                    # wide decimals (beyond int64) or float-evaluated values (avg, division): exact Python decimals
                    # on the (small, post-aggregate) result
                    if meta is not None and meta.kind == "decimal":
                        pyvals = [None if (valid is not None and not valid[i]) or v == NULL_INT64 else Decimal(int(v)).scaleb(-meta.scale) for i, v in enumerate(vals.astype(np.int64))]
                    else:
                        pyvals = [None if (valid is not None and not valid[i]) or (isinstance(v, float) and np.isnan(v)) else Decimal(repr(float(v))) for i, v in enumerate(vals)]
                    qz = Decimal(1).scaleb(-scale)
                    arr = pa.array([None if v is None else v.quantize(qz) for v in pyvals], type=pa.decimal128(prec, scale))
                    arrays.append(arr)
                    names.append(name)
                    continue
                if meta is not None and meta.kind == "float":   # e.g. an avg: round to the declared scale
                    ints = np.round(vals.astype(np.float64) * 10 ** scale).astype(np.int64)
                else:
                    ints = vals.astype(np.int64)
                    s0 = meta.scale if meta is not None and meta.kind == "decimal" else 0
                    if s0 != scale:
                        ints = ints * 10 ** (scale - s0) if scale > s0 else ints // 10 ** (s0 - scale)
                    if valid is None and (ints == NULL_INT64).any():
                        valid = ints != NULL_INT64
                words = np.empty((len(ints), 2), dtype=np.int64)
                words[:, 0] = ints
                words[:, 1] = np.where(ints < 0, -1, 0)
                arr = pa.Array.from_buffers(pa.decimal128(prec, scale), len(ints), [None, pa.py_buffer(words.tobytes())])
                if valid is not None:
                    arr = pc.if_else(pa.array(valid), arr, pa.scalar(None, pa.decimal128(prec, scale)))
            elif ty == "date":
                npv = vals.astype(np.int32)
                if valid is None and (npv == NULL_INT).any():
                    valid = npv != NULL_INT
                arr = pa.array(npv, mask=None if valid is None else ~valid).cast(pa.date32())
            else:
                arr = pa.array(vals.astype(np.float64), mask=None if valid is None else ~valid)
            arrays.append(arr)
            names.append(name)
        return pa.table(dict(zip(names, arrays)))
