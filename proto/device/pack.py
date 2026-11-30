"""Pack device-cache columns for the native CUDA engine (dbq/cuda, `dbq-run --serve`).

`store.py` keeps every column as a dictionary-encoded numpy array (`data/devcache/<db>/<table>.<col>.*.npy`).
The native engine maps a second, flat representation of the same column into memory and uploads it as is:

    <table>.<col>.pack.json   {"kind", "scale", "n", "ptype", "vmin", "vmax", "unique", "has_valid", "dict_n", "dict_bytes"}
    <table>.<col>.values.bin  the values in their narrowest physical type (ptype = i8 | i16 | i32 | i64 | f64 | u8)
    <table>.<col>.valid.bin   one byte per row (only when the column has NULLs)
    <table>.<col>.dict.off.bin, .dict.chr.bin   the sorted dictionary of a string column: int32 offsets [n+1], UTF-8 bytes

Narrowing: integers, dates, decimals (int64 scaled) and dictionary codes are stored in the smallest signed
integer type that holds [vmin, vmax] (TPC-H l_discount: 1 byte, l_shipdate: 2 bytes, l_extendedprice: 4 bytes),
which is what bounds both the VRAM footprint and the PCIe transfer of a column. NULL rows hold 0 (strings: -1)
and are identified by the validity bytes. `pack.json` is written last and marks a complete entry.

    python proto/device/pack.py --workload tpch10 [--tables lineitem orders] [--columns l_shipdate ...]
    ensure_plan(store, plans)   # every column the scans of a device plan (dbq-device-cut JSON) read
"""
from __future__ import annotations

import argparse
import json
import sys
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parent.parent))

from device.store import Store  # noqa: E402

_INT_TYPES = [("i8", np.int8), ("i16", np.int16), ("i32", np.int32), ("i64", np.int64)]


def _narrow(vmin: int, vmax: int):
    for name, dt in _INT_TYPES:
        info = np.iinfo(dt)
        if info.min <= vmin and vmax <= info.max:
            return name, dt
    raise ValueError(f"value range [{vmin}, {vmax}] exceeds int64")


def max_freq(values: np.ndarray, vmin: int, vmax: int) -> int:
    """Rows of the most frequent value of an integer-coded column (NULL codes included: an upper bound)."""
    if len(values) == 0:
        return 0
    lo = min(int(vmin), int(values.min()))
    span = max(int(vmax), int(values.max())) - lo + 1
    if span <= max(4 * len(values), 1 << 24):
        best = 0
        for at in range(0, len(values), 1 << 26):   # in chunks: the difference is widened to int64
            part = values[at:at + (1 << 26)].astype(np.int64) - lo
            counts = np.bincount(part, minlength=span) if at == 0 else counts + np.bincount(part, minlength=span)
        best = int(counts.max())
        return best
    _, c = np.unique(values, return_counts=True)
    return int(c.max())


def ensure(store: Store, table: str, name: str) -> dict:
    """Write the packed files of one column if they are missing; -> its pack.json. `max_freq` (rows of the most
    frequent value: the fan-out bound of a join on the column, read by the static sizing) is added to a pack that
    lacks it."""
    base = store.cache / f"{table}.{name}"
    meta_p = Path(f"{base}.pack.json")
    if meta_p.exists():
        meta = json.loads(meta_p.read_text())
        if "max_freq" not in meta and meta.get("ptype") != "f64":
            dt = dict(_INT_TYPES)[meta["ptype"]] if meta["ptype"] in dict(_INT_TYPES) else np.uint8
            v = np.memmap(f"{base}.values.bin", dtype=dt, mode="r") if meta["n"] else np.zeros(0, dtype=dt)
            meta["max_freq"] = 1 if meta.get("unique") else max_freq(v, meta.get("vmin", 0), meta.get("vmax", 0))
            tmp = meta_p.with_suffix(".json.tmp")
            tmp.write_text(json.dumps(meta))
            tmp.rename(meta_p)
        return meta
    col = store.column(table, name)
    values, valid = col.values, col.valid
    n = len(values)
    meta = {"kind": col.kind, "scale": col.scale, "n": n, "unique": bool(col.unique), "has_valid": valid is not None,
            "dict_n": 0, "dict_bytes": 0}
    if col.kind == "float":
        out = np.ascontiguousarray(values, dtype=np.float64)
        ok = out if valid is None else out[valid]
        meta.update(ptype="f64", vmin=float(ok.min()) if len(ok) else 0.0, vmax=float(ok.max()) if len(ok) else 0.0)
    elif col.kind == "bool":
        out = np.ascontiguousarray(values, dtype=np.uint8)
        meta.update(ptype="u8", vmin=0, vmax=1, max_freq=max_freq(out, 0, 1))
    else:
        v = values.astype(np.int64, copy=True)
        if col.kind == "string":
            if valid is not None:
                v[~valid] = -1
            nn = v
        else:
            if valid is not None:
                v[~valid] = 0
            nn = v if valid is None else v[valid]
        vmin, vmax = (int(nn.min()), int(nn.max())) if len(nn) else (0, 0)
        ptype, dt = _narrow(min(vmin, int(v.min()) if n else 0), max(vmax, int(v.max()) if n else 0))
        out = np.ascontiguousarray(v, dtype=dt)
        meta.update(ptype=ptype, vmin=vmin, vmax=vmax, max_freq=1 if col.unique else max_freq(out, vmin, vmax))
    out.tofile(f"{base}.values.bin")
    if valid is not None:
        np.ascontiguousarray(valid, dtype=np.uint8).tofile(f"{base}.valid.bin")
    if col.kind == "string":
        offsets, chars = col.flat_dictionary()
        np.ascontiguousarray(offsets, dtype=np.int32).tofile(f"{base}.dict.off.bin")
        np.ascontiguousarray(chars, dtype=np.uint8).tofile(f"{base}.dict.chr.bin")
        meta.update(dict_n=int(len(offsets) - 1), dict_bytes=int(len(chars)))
    meta_p.write_text(json.dumps(meta))
    store._cols.pop((table, name), None)   # the numpy copy is not needed again in this process
    return meta


def plan_columns(node: dict, out: set[tuple[str, str]]) -> None:
    """(table, column) of every scan below a device-plan node (columns and pushed-down filter columns); a scan
    that reads no column (COUNT(*)) is recorded as (table, "") so that the row count is available."""
    if not isinstance(node, dict):
        return
    if node.get("op") == "scan" and not node.get("extern"):
        for v in node.get("columns", {}).values():
            out.add((node["table"], v["column"]))
        for f in node.get("filters", []):
            out.add((node["table"], f["column"]))
        if not node.get("columns") and not node.get("filters"):
            out.add((node["table"], ""))
    for k in ("input", "left", "right"):
        if k in node:
            plan_columns(node[k], out)


def ensure_plan(store: Store, plans: dict) -> int:
    """Pack every column the device plans read; -> number of columns."""
    cols: set[tuple[str, str]] = set()
    for root in plans.get("roots", []):
        plan_columns(root["plan"], cols)
    for t, c in sorted(cols):
        if not c:   # any column gives the engine the table's row count: the first one that is not a string
            import pyarrow as pa
            import pyarrow.ipc as ipc
            schema = ipc.open_file(store.db_dir / f"{t}.arrow").schema
            c = next((f.name for f in schema if not (pa.types.is_string(f.type) or pa.types.is_large_string(f.type))), schema[0].name)
        ensure(store, t, c)
    return len(cols)


def main() -> int:
    import pyarrow.ipc as ipc

    import ldb
    ap = argparse.ArgumentParser()
    ap.add_argument("--workload", default=ldb.WORKLOAD, choices=list(ldb.WORKLOADS))
    ap.add_argument("--tables", nargs="*", default=None)
    ap.add_argument("--columns", nargs="*", default=None, help="restrict to these column names")
    ap.add_argument("--skip", nargs="*", default=["l_comment", "o_comment", "c_comment", "ps_comment"], help="columns never packed by a bulk run")
    args = ap.parse_args()
    ldb.set_workload(args.workload)
    store = Store(ldb.DB_DIR)
    tables = args.tables or sorted(p.stem for p in ldb.DB_DIR.glob("*.arrow"))
    for t in tables:
        schema = ipc.open_file(ldb.DB_DIR / f"{t}.arrow").schema
        for f in schema:
            if (args.columns and f.name not in args.columns) or f.name in args.skip:
                continue
            try:
                m = ensure(store, t, f.name)
                print(f"{t}.{f.name}: {m['kind']} {m['ptype']} n={m['n']} [{m['vmin']}, {m['vmax']}]"
                      f"{' dict=' + str(m['dict_n']) if m['dict_n'] else ''}{' nulls' if m['has_valid'] else ''}", flush=True)
            except NotImplementedError as e:
                print(f"{t}.{f.name}: skipped ({e})", flush=True)
    return 0


if __name__ == "__main__":
    sys.exit(main())
