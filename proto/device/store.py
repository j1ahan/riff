"""Column store for the device executor: LingoDB's `.arrow` table files as dictionary-encoded numpy columns.

Integers are int32/int64 with nulls replaced by NULL_INT (and a `valid` mask kept only if any null exists).
Strings are dictionary-encoded with a dictionary sorted in binary (UTF-8 byte) order, so that comparisons
and MIN/MAX on codes equal comparisons on the strings (LingoDB and DuckDB compare strings bytewise); the
code of NULL is -1. Encoded columns are cached as .npy next to the data (`data/devcache/<db>/`), so a cold
start costs one pass over the Arrow files and a warm start is a few hundred milliseconds.
"""
from __future__ import annotations

import time
from dataclasses import dataclass
from pathlib import Path

import numpy as np
import pyarrow as pa
import pyarrow.compute as pc
import pyarrow.ipc as ipc

NULL_INT = np.iinfo(np.int32).min
NULL_INT64 = np.iinfo(np.int64).min


@dataclass
class Column:
    name: str
    kind: str                      # "int" | "string" | "float" | "bool" | "decimal" (int64 scaled by 10^scale) | "date" (int32 days)
    values: np.ndarray             # int: values with NULL_INT; string: int32 codes (-1 = NULL); float: float64 with nan
    valid: np.ndarray | None       # bool mask or None if no nulls
    dictionary: pa.Array | None    # sorted string dictionary (pyarrow StringArray) for kind == "string"
    vmax: int = -1                 # int columns: maximum non-null value (join-key domain = vmax + 1)
    unique: bool = False           # int columns: no duplicate non-null value (a key column)
    table: str = ""                # base table (storage decisions are per table)
    scale: int = 0                 # decimal columns: values are integers scaled by 10^scale

    def __len__(self):
        return len(self.values)

    # ---- dictionary helpers (CPU side; the dictionary is small compared to the column) ----
    def code_of(self, s: str) -> int:
        """Code of an exact string, or -2 if the string is not in the column (matches nothing). Binary search
        on the sorted dictionary (pyarrow's index_in would hash the whole dictionary per call)."""
        lb = self.lower_bound_code(s)
        if lb < len(self.dictionary) and self.dictionary[lb].as_py() == s:
            return lb
        return -2

    def codes_of(self, strings: list[str]) -> np.ndarray:
        """Codes of the strings that occur in the column."""
        return np.array([c for c in (self.code_of(x) for x in strings) if c >= 0], dtype=np.int32)

    def like_table(self, pattern: str) -> np.ndarray:
        """bool table over codes (index code; code -1 is appended as False at the end via index len)."""
        m = pc.match_like(self.dictionary, pattern).to_numpy(zero_copy_only=False)
        return np.append(np.asarray(m, dtype=bool), False)  # position len(dict) answers code -1 -> False

    def lower_bound_code(self, s: str) -> int:
        """Number of dictionary entries < s (binary order): codes [0, lb) are < s. Binary search on the
        sorted dictionary, comparing UTF-8 bytes."""
        d, key = self.dictionary, s.encode("utf-8")
        lo, hi = 0, len(d)
        while lo < hi:
            mid = (lo + hi) // 2
            if d[mid].as_py().encode("utf-8") < key:
                lo = mid + 1
            else:
                hi = mid
        return lo

    def flat_dictionary(self) -> tuple[np.ndarray, np.ndarray]:
        """(offsets int32 [n+1], chars uint8) of the dictionary for device-side string predicates."""
        if not hasattr(self, "_flat"):
            d = self.dictionary
            bufs = d.buffers()  # [validity, offsets, data]
            offsets = np.frombuffer(bufs[1], dtype=np.int32, count=len(d) + 1, offset=d.offset * 4).copy()
            chars = np.frombuffer(bufs[2], dtype=np.uint8)[offsets[0]: offsets[-1]].copy()
            offsets = offsets - offsets[0]
            self._flat = (offsets, chars)
        return self._flat


class Store:
    def __init__(self, db_dir: Path, cache_dir: Path | None = None):
        self.db_dir = Path(db_dir)
        self.cache = Path(cache_dir) if cache_dir else self.db_dir.parent / "devcache" / self.db_dir.name
        self.cache.mkdir(parents=True, exist_ok=True)
        self._cols: dict[tuple[str, str], Column] = {}
        self.load_s = 0.0

    def column(self, table: str, name: str) -> Column:
        key = (table, name)
        if key not in self._cols:
            t0 = time.time()
            self._cols[key] = self._load(table, name)
            self.load_s += time.time() - t0
        return self._cols[key]

    def num_rows(self, table: str) -> int:
        f = self.db_dir / f"{table}.arrow"
        if not f.exists():  # cache-only deployment: any cached column of the table has the row count
            cached = sorted(self.cache.glob(f"{table}.*.values.npy"))
            if not cached:
                raise FileNotFoundError(f"{f} and no cached column of {table}")
            return int(np.load(cached[0], mmap_mode="r").shape[0])
        with pa.memory_map(str(f)) as src:
            r = ipc.open_file(src)
            return sum(r.get_batch(i).num_rows for i in range(r.num_record_batches))

    def _load(self, table: str, name: str) -> Column:
        import json as _json
        base = self.cache / f"{table}.{name}"
        meta, values_p, valid_p, dict_p = (Path(f"{base}.meta.json"), Path(f"{base}.values.npy"), Path(f"{base}.valid.npy"), Path(f"{base}.dict.arrow"))
        if meta.exists():
            m = _json.loads(meta.read_text())
            values = np.load(values_p)
            valid = np.load(valid_p) if valid_p.exists() else None
            dictionary = None
            if m["kind"] == "string":
                with pa.memory_map(str(dict_p)) as src:
                    dictionary = ipc.open_file(src).read_all().column(0).combine_chunks()
            return Column(name, m["kind"], values, valid, dictionary, m.get("vmax", -1), m.get("unique", False), table, m.get("scale", 0))
        # One column at a time through a memory map: a record batch read from a plain file is one allocation that
        # every column of the batch keeps alive, so collecting one column of all batches held the whole file in
        # memory (23 GB for lineitem at SF25).
        with pa.memory_map(str(self.db_dir / f"{table}.arrow")) as src:
            reader = ipc.open_file(src)
            arr = pa.concat_arrays([reader.get_batch(i).column(name) for i in range(reader.num_record_batches)])
        col = self._encode(name, arr)
        col.table = table
        if col.kind == "int":
            nn = col.values if col.valid is None else col.values[col.valid]
            col.vmax = int(nn.max()) if len(nn) else -1
            col.unique = bool(len(np.unique(nn)) == len(nn))
        np.save(values_p, col.values)
        if col.valid is not None:
            np.save(valid_p, col.valid)
        if col.dictionary is not None:
            with ipc.new_file(str(dict_p), pa.schema([("d", pa.string())])) as w:
                w.write_table(pa.table({"d": col.dictionary}))
        meta.write_text(_json.dumps({"kind": col.kind, "vmax": col.vmax, "unique": col.unique, "scale": col.scale}))  # last: marks a complete entry
        return col

    @staticmethod
    def _encode(name: str, arr: pa.Array) -> Column:
        t = arr.type
        if pa.types.is_fixed_size_binary(t):  # LingoDB char(n): n UTF-8 bytes zero-padded -> string column
            arr = pc.utf8_rtrim(pc.cast(arr, pa.string()), "\x00")
            t = arr.type
        if pa.types.is_decimal(t):
            if t.bit_width != 128 or t.precision > 18:
                raise NotImplementedError(f"decimal type {t} ({name}): only decimal128 with precision <= 18 (int64 words)")
            bufs = arr.buffers()  # [validity, data: int128 little-endian]
            vals = np.frombuffer(bufs[1], dtype=np.int64)[arr.offset * 2::2][: len(arr)].copy()  # low words (value fits in int64)
            valid = None if arr.null_count == 0 else pc.is_valid(arr).to_numpy(zero_copy_only=False)
            if valid is not None:
                vals[~valid] = NULL_INT64
            return Column(name, "decimal", vals, valid, None, scale=t.scale)
        if pa.types.is_date32(t):
            valid = None if arr.null_count == 0 else pc.is_valid(arr).to_numpy(zero_copy_only=False)
            vals = pc.fill_null(arr.cast(pa.int32()), NULL_INT).to_numpy(zero_copy_only=False).astype(np.int32)
            return Column(name, "date", vals, valid, None)
        if pa.types.is_string(t) or pa.types.is_large_string(t):
            u = pc.unique(arr)
            u = u.filter(pc.is_valid(u))
            d = u.take(pc.sort_indices(u))  # binary order
            codes = pc.index_in(arr, value_set=d)
            codes = pc.fill_null(codes, -1).to_numpy(zero_copy_only=False).astype(np.int32)
            valid = None if arr.null_count == 0 else codes >= 0
            return Column(name, "string", codes, valid, pa.array(d, type=pa.string()) if not isinstance(d, pa.Array) else d.cast(pa.string()))
        if pa.types.is_integer(t):
            valid = None if arr.null_count == 0 else pc.is_valid(arr).to_numpy(zero_copy_only=False)
            vals = pc.fill_null(arr, NULL_INT).to_numpy(zero_copy_only=False)
            vals = vals.astype(np.int64 if t.bit_width > 32 else np.int32)
            return Column(name, "int", vals, valid, None)
        if pa.types.is_floating(t):
            vals = arr.to_numpy(zero_copy_only=False).astype(np.float64)
            valid = None if arr.null_count == 0 else ~np.isnan(vals)
            return Column(name, "float", vals, valid, None)
        if pa.types.is_boolean(t):
            valid = None if arr.null_count == 0 else pc.is_valid(arr).to_numpy(zero_copy_only=False)
            return Column(name, "bool", pc.fill_null(arr, False).to_numpy(zero_copy_only=False), valid, None)
        raise NotImplementedError(f"column type {t} ({name})")
