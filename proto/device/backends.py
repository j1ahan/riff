"""Array backends for the device executor: the same dozen primitives on numpy (CPU), MLX (Apple GPU) and CuPy (CUDA).

The executor (exec.py) is written against this interface only, so a CUDA backend (cuDF / CuPy) is another
class here. Arrays are 1-D; int32 unless noted. Each primitive returns a device array; `.np()` copies back.
"""
from __future__ import annotations

import numpy as np

INT32_MAX = np.iinfo(np.int32).max


class NumpyBackend:
    name = "numpy"
    like_dictionary = None  # the executor uses pyarrow's match_like on the dictionary

    def string_rows(self, offsets, chars, codes, pattern: str, exact: bool):
        """Row-wise string predicate (storage decision string_predicates = "row"): every row's string is
        materialized from the dictionary and matched; NULL (code -1) -> False."""
        import pyarrow as pa
        import pyarrow.compute as pc
        n = len(offsets) - 1
        d = pa.StringArray.from_buffers(pa.string(), n, [None, pa.py_buffer(offsets.tobytes()), pa.py_buffer(chars.tobytes())])
        strings = pc.take(d, pa.array(np.where(codes >= 0, codes, 0), type=pa.int32()))
        m = (pc.equal(strings, pattern) if exact else pc.match_like(strings, pattern)).to_numpy(zero_copy_only=False)
        return np.asarray(m, dtype=bool) & (codes >= 0)

    def arr(self, a: np.ndarray):
        return np.ascontiguousarray(a)

    def np(self, a) -> np.ndarray:
        return np.asarray(a)

    def sync(self, *arrays):
        pass

    def const_like(self, a, value):
        return np.full(len(a), value, dtype=np.asarray(a).dtype)

    # elementwise
    def cmp(self, op, a, b):
        return {"eq": np.equal, "neq": np.not_equal, "lt": np.less, "lte": np.less_equal, "gt": np.greater, "gte": np.greater_equal}[op](a, b)

    def logical_and(self, a, b): return np.logical_and(a, b)
    def logical_or(self, a, b): return np.logical_or(a, b)
    def logical_not(self, a): return np.logical_not(a)
    def where(self, c, a, b): return np.where(c, a, b)

    def gather(self, table, idx):
        return np.take(table, idx)

    def gather_default(self, table, idx, default):
        """table[idx] where 0 <= idx < len(table), else default."""
        ok = (idx >= 0) & (idx < len(table))
        return np.where(ok, np.take(table, np.where(ok, idx, 0)), default)

    def nonzero(self, mask):
        return np.flatnonzero(mask).astype(np.int32)

    def bincount(self, idx, minlength, weights=None):
        return np.bincount(idx, weights=weights, minlength=minlength).astype(np.int32)

    def scatter_set(self, size, idx, values, fill):
        out = np.full(size, fill, dtype=np.asarray(values).dtype)
        out[idx] = values
        return out

    def cumsum_exclusive(self, a):
        c = np.cumsum(a, dtype=np.int64)
        return (c - a).astype(np.int64), int(c[-1]) if len(c) else 0

    def expand(self, probe_pos, counts, offsets, total, build_start, build_order):
        """Many-to-many inner join expansion. For probe row i with counts[i] matches at build positions
        build_order[build_start[i] + t], emit pairs (i, build_row). -> (probe_idx, build_idx) of length total."""
        probe_idx = np.repeat(np.arange(len(counts), dtype=np.int32), counts)
        within = np.arange(total, dtype=np.int64) - np.repeat(offsets, counts)
        build_idx = np.take(build_order, np.repeat(build_start, counts) + within)
        return probe_idx, build_idx.astype(np.int32)

    def sum(self, a): return int(np.sum(a, dtype=np.int64))
    def min(self, a, mask=None):
        v = a if mask is None else a[mask]
        return None if len(v) == 0 else v.min().item()
    def max(self, a, mask=None):
        v = a if mask is None else a[mask]
        return None if len(v) == 0 else v.max().item()
    def count_true(self, mask): return int(np.count_nonzero(mask))
    def arange(self, n): return np.arange(n, dtype=np.int32)
    def argsort(self, a): return np.argsort(a, kind="stable").astype(np.int32)
    def as_int32(self, a): return a.astype(np.int32)
    def to_int64(self, a): return a.astype(np.int64)
    def to_f64(self, a): return a.astype(np.float64)
    def scatter_add(self, size, idx, values):
        out = np.zeros(size, dtype=values.dtype if values.dtype in (np.int64, np.float64) else np.int64)
        np.add.at(out, idx, values)
        return out
    def arith(self, op, a, b):
        return {"add": np.add, "sub": np.subtract, "mul": np.multiply, "div": np.divide}[op](a, b)
    def floordiv_pow10(self, a, k): return a // (10 ** k)
    def floordiv_int(self, a, d): return a // d


class MLXBackend:
    name = "mlx"

    def __init__(self):
        import mlx.core as mx
        self.mx = mx
        self._expand_kernel = mx.fast.metal_kernel(
            name="join_expand", input_names=["counts", "offsets", "bstart", "border", "nprobe"], output_names=["probe_idx", "build_idx"],
            source="""
                uint i = thread_position_in_grid.x;
                if (i >= (uint)nprobe[0]) return;
                int c = counts[i];
                long o = offsets[i];
                int s = bstart[i];
                for (int t = 0; t < c; t++) {
                    probe_idx[o + t] = (int)i;
                    build_idx[o + t] = border[s + t];
                }
            """)

        self._compact_count = mx.fast.metal_kernel(
            name="compact_count", input_names=["mask", "nrows"], output_names=["block_counts"],
            source="""
                uint tid = thread_position_in_threadgroup.x;
                uint g = threadgroup_position_in_grid.x;
                uint n = (uint)nrows[0];
                threadgroup int tcount[256];
                uint base = g * 4096 + tid * 16;
                int c = 0;
                for (uint k = 0; k < 16; k++) { uint i = base + k; if (i < n && mask[i]) c++; }
                tcount[tid] = c;
                threadgroup_barrier(mem_flags::mem_threadgroup);
                if (tid == 0) { int s = 0; for (uint t = 0; t < 256; t++) s += tcount[t]; block_counts[g] = s; }
            """)
        self._compact_write = mx.fast.metal_kernel(
            name="compact_write", input_names=["mask", "nrows", "block_offsets"], output_names=["out"],
            source="""
                uint tid = thread_position_in_threadgroup.x;
                uint g = threadgroup_position_in_grid.x;
                uint n = (uint)nrows[0];
                threadgroup int tcount[256];
                threadgroup int toff[256];
                uint base = g * 4096 + tid * 16;
                int c = 0;
                for (uint k = 0; k < 16; k++) { uint i = base + k; if (i < n && mask[i]) c++; }
                tcount[tid] = c;
                threadgroup_barrier(mem_flags::mem_threadgroup);
                if (tid == 0) { int s = 0; for (uint t = 0; t < 256; t++) { toff[t] = s; s += tcount[t]; } }
                threadgroup_barrier(mem_flags::mem_threadgroup);
                int pos = block_offsets[g] + toff[tid];
                for (uint k = 0; k < 16; k++) { uint i = base + k; if (i < n && mask[i]) { out[pos] = (int)i; pos++; } }
            """)

        self._like_kernel = mx.fast.metal_kernel(
            name="like_dict", input_names=["offsets", "chars", "pat", "params"], output_names=["out"],
            source="""
                uint i = thread_position_in_grid.x;
                uint n = (uint)params[0];
                if (i >= n) return;
                int sb = offsets[i], se = offsets[i + 1];
                int plen = params[1];
                int p = 0, s = sb, star = -1, mark = 0;
                bool ok = true;
                while (s < se) {
                    if (p < plen && (pat[p] == 95 || pat[p] == chars[s])) { p++; s++; }
                    else if (p < plen && pat[p] == 37) { star = p; p++; mark = s; }
                    else if (star >= 0) { p = star + 1; mark++; s = mark; }
                    else { ok = false; break; }
                }
                if (ok) { while (p < plen && pat[p] == 37) p++; ok = (p == plen); }
                out[i] = ok;
            """)
        self._rows_kernel = mx.fast.metal_kernel(
            name="str_rows", input_names=["offsets", "chars", "codes", "pat", "params"], output_names=["out"],
            source="""
                uint i = thread_position_in_grid.x;
                uint n = (uint)params[0];
                if (i >= n) return;
                int code = codes[i];
                if (code < 0) { out[i] = false; return; }
                int sb = offsets[code], se = offsets[code + 1];
                int plen = params[1];
                bool ok = true;
                if (params[2]) {
                    ok = (se - sb) == plen;
                    for (int t = 0; ok && t < plen; t++) ok = (chars[sb + t] == pat[t]);
                } else {
                    int p = 0, s = sb, star = -1, mark = 0;
                    while (s < se) {
                        if (p < plen && (pat[p] == 95 || pat[p] == chars[s])) { p++; s++; }
                        else if (p < plen && pat[p] == 37) { star = p; p++; mark = s; }
                        else if (star >= 0) { p = star + 1; mark++; s = mark; }
                        else { ok = false; break; }
                    }
                    if (ok) { while (p < plen && pat[p] == 37) p++; ok = (p == plen); }
                }
                out[i] = ok;
            """)

    def arr(self, a: np.ndarray):
        a = np.ascontiguousarray(a)
        if a.dtype == np.int64 and np.abs(a).max(initial=0) < 2**31:
            a = a.astype(np.int32)
        return self.mx.array(a)

    def like_dictionary(self, offsets, chars, pattern: str):
        """bool device array over the dictionary entries (SQL LIKE with % and _ on UTF-8 bytes; `_` matches one byte)."""
        mx = self.mx
        pat = np.frombuffer(pattern.encode("utf-8"), dtype=np.uint8)
        n = offsets.shape[0] - 1
        return self._like_kernel(inputs=[offsets, chars, mx.array(pat if len(pat) else np.zeros(1, np.uint8)), mx.array([n, len(pat)], dtype=mx.int32)],
                                 grid=(n, 1, 1), threadgroup=(256, 1, 1), output_shapes=[(n,)], output_dtypes=[mx.bool_])[0]

    def string_rows(self, offsets, chars, codes, pattern: str, exact: bool):
        mx = self.mx
        pat = np.frombuffer(pattern.encode("utf-8"), dtype=np.uint8)
        n = int(codes.shape[0])
        if n == 0:
            return mx.zeros((0,), dtype=mx.bool_)
        return self._rows_kernel(inputs=[offsets, chars, codes, mx.array(pat if len(pat) else np.zeros(1, np.uint8)), mx.array([n, len(pat), int(exact)], dtype=mx.int32)],
                                 grid=(n, 1, 1), threadgroup=(256, 1, 1), output_shapes=[(n,)], output_dtypes=[mx.bool_])[0]

    def np(self, a) -> np.ndarray:
        self.mx.eval(a)
        return np.array(a)

    def sync(self, *arrays):
        self.mx.eval(*arrays)

    def const_like(self, a, value):
        return self.mx.full(a.shape, value, dtype=a.dtype)

    def cmp(self, op, a, b):
        mx = self.mx
        return {"eq": mx.equal, "neq": mx.not_equal, "lt": mx.less, "lte": mx.less_equal, "gt": mx.greater, "gte": mx.greater_equal}[op](a, b)

    def logical_and(self, a, b): return self.mx.logical_and(a, b)
    def logical_or(self, a, b): return self.mx.logical_or(a, b)
    def logical_not(self, a): return self.mx.logical_not(a)
    def where(self, c, a, b): return self.mx.where(c, a, b)

    def gather(self, table, idx):
        return table[idx]

    def gather_default(self, table, idx, default):
        mx = self.mx
        ok = (idx >= 0) & (idx < table.shape[0])
        return mx.where(ok, table[mx.where(ok, idx, 0)], default)

    BLOCK = 4096  # elements per threadgroup in the compaction kernels (256 threads x 16 contiguous elements)

    def nonzero(self, mask):
        """Indices of the true entries, in order (stream compaction): a block-count kernel, a tiny prefix sum
        over the block counts, and a write kernel. MLX has no boolean compression; the obvious cumsum+scatter
        formulation costs ~70 ms for 36M rows (every false entry hits one dummy slot), this takes a few ms."""
        mx = self.mx
        n = mask.shape[0]
        if n == 0:
            return mx.zeros((0,), dtype=mx.int32)
        nblocks = (n + self.BLOCK - 1) // self.BLOCK
        nrows = mx.array([n], dtype=mx.int32)
        counts = self._compact_count(inputs=[mask, nrows], template=[("T", mask.dtype)], grid=(nblocks * 256, 1, 1), threadgroup=(256, 1, 1),
                                     output_shapes=[(nblocks,)], output_dtypes=[mx.int32])[0]
        offsets = mx.cumsum(counts) - counts
        total = int(mx.sum(counts).item())
        if total == 0:
            return mx.zeros((0,), dtype=mx.int32)
        out = self._compact_write(inputs=[mask, nrows, offsets], template=[("T", mask.dtype)], grid=(nblocks * 256, 1, 1), threadgroup=(256, 1, 1),
                                  output_shapes=[(total,)], output_dtypes=[mx.int32])[0]
        return out

    def bincount(self, idx, minlength, weights=None):
        mx = self.mx
        w = mx.ones(idx.shape, dtype=mx.int32) if weights is None else weights.astype(mx.int32)
        return mx.zeros(minlength, dtype=mx.int32).at[idx].add(w)

    def scatter_set(self, size, idx, values, fill):
        mx = self.mx
        # unique idx assumed: fill + (value - fill) scattered once
        base = mx.full((size,), fill, dtype=values.dtype)
        return base.at[idx].add(values - fill)

    def scatter_any(self, size, idx, values, fill):
        """scatter_set with repeated indices (any of the values wins): on the CPU, MLX's scatter is additive."""
        out = np.full(size, fill, dtype=np.asarray(values).dtype)
        out[np.asarray(idx)] = np.asarray(values)
        return self.arr(out)

    def cumsum_exclusive(self, a):
        mx = self.mx
        c = mx.cumsum(a.astype(mx.int64))
        total = int(c[-1].item()) if a.shape[0] else 0
        return c - a.astype(mx.int64), total

    def expand(self, probe_pos, counts, offsets, total, build_start, build_order):
        mx = self.mx
        n = counts.shape[0]
        outs = self._expand_kernel(inputs=[counts, offsets, build_start, build_order, mx.array([n], dtype=mx.int32)],
                                   grid=(n, 1, 1), threadgroup=(256, 1, 1),
                                   output_shapes=[(total,), (total,)], output_dtypes=[mx.int32, mx.int32])
        return outs[0], outs[1]

    def sum(self, a): return int(self.mx.sum(a.astype(self.mx.int64)).item())
    def min(self, a, mask=None):
        mx = self.mx
        if mask is not None:
            if int(mx.sum(mask).item()) == 0:
                return None
            a = mx.where(mask, a, INT32_MAX if a.dtype in (mx.int32, mx.int64) else float("inf"))
        elif a.shape[0] == 0:
            return None
        return mx.min(a).item()
    def max(self, a, mask=None):
        mx = self.mx
        if mask is not None:
            if int(mx.sum(mask).item()) == 0:
                return None
            a = mx.where(mask, a, -INT32_MAX if a.dtype in (mx.int32, mx.int64) else float("-inf"))
        elif a.shape[0] == 0:
            return None
        return mx.max(a).item()
    def count_true(self, mask): return int(self.mx.sum(mask.astype(self.mx.int32)).item())
    def arange(self, n): return self.mx.arange(n, dtype=self.mx.int32)
    def argsort(self, a): return self.mx.argsort(a).astype(self.mx.int32)
    def as_int32(self, a): return a.astype(self.mx.int32)
    def to_int64(self, a): raise NotImplementedError("int64 arithmetic (decimals) needs the cupy or numpy backend (no 64-bit GPU arithmetic in Metal/MLX)")
    def to_f64(self, a): raise NotImplementedError("float64 arithmetic needs the cupy or numpy backend")
    def scatter_add(self, size, idx, values):
        raise NotImplementedError("64-bit sums (decimal aggregates) need the cupy or numpy backend: Metal has no int64/float64 scatter")
    def arith(self, op, a, b):
        mx = self.mx
        return {"add": mx.add, "sub": mx.subtract, "mul": mx.multiply, "div": mx.divide}[op](a, b)
    def floordiv_pow10(self, a, k): return self.mx.floor_divide(a, 10 ** k)
    def floordiv_int(self, a, d): return self.mx.floor_divide(a, d)


class CupyBackend:
    """CUDA via CuPy: the numpy backend on device arrays, plus RawKernels for the join expansion and LIKE over
    the flat dictionary (same kernels as the Metal ones). Stream compaction is cupy.flatnonzero (CUB select)."""
    name = "cupy"

    def __init__(self, device: int = 0):
        import cupy as cp
        self.cp = cp
        cp.cuda.Device(device).use()
        self._expand_kernel = cp.RawKernel(r"""
            extern "C" __global__ void join_expand(const int* counts, const long long* offsets, const int* bstart,
                                                   const int* border, int nprobe, int* probe_idx, int* build_idx) {
                int i = blockDim.x * blockIdx.x + threadIdx.x;
                if (i >= nprobe) return;
                int c = counts[i]; long long o = offsets[i]; int s = bstart[i];
                for (int t = 0; t < c; t++) { probe_idx[o + t] = i; build_idx[o + t] = border[s + t]; }
            }""", "join_expand")
        self._like_kernel = cp.RawKernel(r"""
            extern "C" __global__ void like_dict(const int* offsets, const unsigned char* chars, const unsigned char* pat,
                                                 int n, int plen, bool* out) {
                int i = blockDim.x * blockIdx.x + threadIdx.x;
                if (i >= n) return;
                int sb = offsets[i], se = offsets[i + 1];
                int p = 0, s = sb, star = -1, mark = 0;
                bool ok = true;
                while (s < se) {
                    if (p < plen && (pat[p] == 95 || pat[p] == chars[s])) { p++; s++; }
                    else if (p < plen && pat[p] == 37) { star = p; p++; mark = s; }
                    else if (star >= 0) { p = star + 1; mark++; s = mark; }
                    else { ok = false; break; }
                }
                if (ok) { while (p < plen && pat[p] == 37) p++; ok = (p == plen); }
                out[i] = ok;
            }""", "like_dict")
        self._rows_kernel = cp.RawKernel(r"""
            extern "C" __global__ void str_rows(const int* offsets, const unsigned char* chars, const int* codes,
                                                const unsigned char* pat, int n, int plen, int exact, bool* out) {
                int i = blockDim.x * blockIdx.x + threadIdx.x;
                if (i >= n) return;
                int code = codes[i];
                if (code < 0) { out[i] = false; return; }
                int sb = offsets[code], se = offsets[code + 1];
                bool ok = true;
                if (exact) {
                    ok = (se - sb) == plen;
                    for (int t = 0; ok && t < plen; t++) ok = (chars[sb + t] == pat[t]);
                } else {
                    int p = 0, s = sb, star = -1, mark = 0;
                    while (s < se) {
                        if (p < plen && (pat[p] == 95 || pat[p] == chars[s])) { p++; s++; }
                        else if (p < plen && pat[p] == 37) { star = p; p++; mark = s; }
                        else if (star >= 0) { p = star + 1; mark++; s = mark; }
                        else { ok = false; break; }
                    }
                    if (ok) { while (p < plen && pat[p] == 37) p++; ok = (p == plen); }
                }
                out[i] = ok;
            }""", "str_rows")

    def arr(self, a: np.ndarray):
        a = np.ascontiguousarray(a)
        if a.dtype == np.int64 and np.abs(a).max(initial=0) < 2**31:
            a = a.astype(np.int32)
        return self.cp.asarray(a)

    def like_dictionary(self, offsets, chars, pattern: str):
        cp = self.cp
        pat = np.frombuffer(pattern.encode("utf-8"), dtype=np.uint8)
        n = int(offsets.shape[0]) - 1
        out = cp.empty((n,), dtype=cp.bool_)
        if n:
            self._like_kernel(((n + 255) // 256,), (256,),
                              (offsets, chars, cp.asarray(pat if len(pat) else np.zeros(1, np.uint8)), np.int32(n), np.int32(len(pat)), out))
        return out

    def string_rows(self, offsets, chars, codes, pattern: str, exact: bool):
        cp = self.cp
        pat = np.frombuffer(pattern.encode("utf-8"), dtype=np.uint8)
        n = int(codes.shape[0])
        out = cp.empty((n,), dtype=cp.bool_)
        if n:
            self._rows_kernel(((n + 255) // 256,), (256,),
                              (offsets, chars, codes, cp.asarray(pat if len(pat) else np.zeros(1, np.uint8)), np.int32(n), np.int32(len(pat)), np.int32(exact), out))
        return out

    def np(self, a) -> np.ndarray:
        return self.cp.asnumpy(a)

    def sync(self, *arrays):
        self.cp.cuda.get_current_stream().synchronize()

    def const_like(self, a, value):
        return self.cp.full(a.shape, value, dtype=a.dtype)

    def cmp(self, op, a, b):
        cp = self.cp
        return {"eq": cp.equal, "neq": cp.not_equal, "lt": cp.less, "lte": cp.less_equal, "gt": cp.greater, "gte": cp.greater_equal}[op](a, b)

    def logical_and(self, a, b): return self.cp.logical_and(a, b)
    def logical_or(self, a, b): return self.cp.logical_or(a, b)
    def logical_not(self, a): return self.cp.logical_not(a)
    def where(self, c, a, b): return self.cp.where(c, a, b)

    def gather(self, table, idx):
        return self.cp.take(table, idx)

    def gather_default(self, table, idx, default):
        cp = self.cp
        ok = (idx >= 0) & (idx < table.shape[0])
        return cp.where(ok, cp.take(table, cp.where(ok, idx, 0)), default)

    def nonzero(self, mask):
        return self.cp.flatnonzero(mask).astype(self.cp.int32)

    def bincount(self, idx, minlength, weights=None):
        return self.cp.bincount(idx, weights=weights, minlength=minlength).astype(self.cp.int32)

    def scatter_set(self, size, idx, values, fill):
        out = self.cp.full((size,), fill, dtype=values.dtype)
        out[idx] = values
        return out

    def cumsum_exclusive(self, a):
        cp = self.cp
        c = cp.cumsum(a, dtype=cp.int64)
        total = int(c[-1].item()) if a.shape[0] else 0
        return c - a.astype(cp.int64), total

    def expand(self, probe_pos, counts, offsets, total, build_start, build_order):
        cp = self.cp
        n = int(counts.shape[0])
        probe_idx = cp.empty((total,), dtype=cp.int32)
        build_idx = cp.empty((total,), dtype=cp.int32)
        if n and total:
            self._expand_kernel(((n + 255) // 256,), (256,),
                                (counts.astype(cp.int32), offsets.astype(cp.int64), build_start.astype(cp.int32), build_order.astype(cp.int32),
                                 np.int32(n), probe_idx, build_idx))
        return probe_idx, build_idx

    def sum(self, a): return int(self.cp.sum(a, dtype=self.cp.int64).item())
    def min(self, a, mask=None):
        v = a if mask is None else a[mask]
        return None if v.shape[0] == 0 else v.min().item()
    def max(self, a, mask=None):
        v = a if mask is None else a[mask]
        return None if v.shape[0] == 0 else v.max().item()
    def count_true(self, mask): return int(self.cp.count_nonzero(mask).item())
    def arange(self, n): return self.cp.arange(n, dtype=self.cp.int32)
    def argsort(self, a): return self.cp.argsort(a).astype(self.cp.int32)
    def as_int32(self, a): return a.astype(self.cp.int32)
    def to_int64(self, a): return a.astype(self.cp.int64)
    def to_f64(self, a): return a.astype(self.cp.float64)
    def scatter_add(self, size, idx, values):
        import cupyx
        cp = self.cp
        out = cp.zeros(size, dtype=values.dtype if values.dtype in (cp.int64, cp.float64) else cp.int64)
        cupyx.scatter_add(out, idx, values.astype(out.dtype))
        return out
    def arith(self, op, a, b):
        cp = self.cp
        return {"add": cp.add, "sub": cp.subtract, "mul": cp.multiply, "div": cp.divide}[op](a, b)
    def floordiv_pow10(self, a, k): return self.cp.floor_divide(a, 10 ** k)
    def floordiv_int(self, a, d): return self.cp.floor_divide(a, d)


def make_backend(name: str):
    if name == "numpy":
        return NumpyBackend()
    if name == "mlx":
        return MLXBackend()
    if name == "cupy":
        return CupyBackend()
    raise ValueError(f"unknown backend {name} (numpy | mlx | cupy)")
