"""Phase C: true cardinalities as feedback.

`annotate(ir)` runs a dbq module once with tuple tracking (dbq-run --track --annotate) and returns the
same module with `rows_actual = <n> : i64` next to the optimizer's `rows` estimate on every operator,
plus a per-operator table (estimate, actual, q-error). `summary(...)` renders the table for the LLM
prompt: operators sorted by estimation error, and for every join the actual size of both inputs and
which one is the build side, so "the estimate was wrong here" is visible instead of guessed.

Tracked runs count tuples with a per-tuple increment; their timing is never used.

CLI:
    actuals.py <dbq.mlir> [--out annotated.mlir]      print the table for one module
    actuals.py --check <run dir>...                   acceptance over run dirs (optimizer_dbq.mlir)
"""
from __future__ import annotations

import argparse
import math
import re
import struct
import sys
from dataclasses import dataclass
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import ldb  # noqa: E402
import struct_verify  # noqa: E402

_EST = re.compile(r"\brows = ([^,}\s]+) : f64")
_ACT = re.compile(r"\brows_actual = (\[[^\]]*\]|-?\d+)")
_BUILD = re.compile(r"\bbuild = (left|right)")
_STRATEGY = re.compile(r"\bstrategy = (\w+)")


def _num(s: str) -> float:
    s = s.strip()
    if s.startswith("0x"):  # MLIR prints some f64 as raw hex bits
        return struct.unpack(">d", int(s, 16).to_bytes(8, "big"))[0]
    return float(s)


@dataclass
class OpStat:
    result: str          # "%7" (first result)
    kind: str            # scan, filter, join, ...
    est: float | None    # optimizer estimate (rows)
    actual: int | None   # tracked count (first result)
    operands: list[str]
    text: str

    @property
    def qerror(self) -> float | None:
        if self.est is None or self.actual is None:
            return None
        return max(self.est, 1.0) / max(self.actual, 1.0) if self.est >= self.actual else max(self.actual, 1.0) / max(self.est, 1.0)

    @property
    def direction(self) -> str:
        if self.est is None or self.actual is None:
            return ""
        return "over" if self.est > self.actual else "under"

    def head(self) -> str:
        h = self.text.splitlines()[0].strip()
        h = re.sub(r"\s*datasource: \"[^\"]*\"", "", h)
        h = re.sub(r"\s*\{rows = [^}]*\}", "", h)              # scan's leading attr dict
        h = re.sub(r"columns: \{.*", "", h)                     # scan column list
        h = re.sub(r"computes : \[.*", "", h)
        h = re.sub(r"\(%arg\d+: [^)]*\)\{?$", "", h).strip()
        return h[:160]


def stats_from_ir(annotated: str) -> list[OpStat]:
    out = []
    for op in struct_verify.parse(annotated):
        if not op.results:
            continue
        m_est = _EST.search(op.text)
        acts = _ACT.findall(op.text)  # the op's own attr dict closes the chunk; nested ops come first
        actual = None
        if acts:
            v = acts[-1]
            if v.startswith("["):
                v = re.findall(r"-?\d+", v)[0]
            actual = int(v)
            if actual < 0:
                actual = None
        out.append(OpStat(result=op.results[0].split("#")[0], kind=op.kind,
                          est=_num(m_est.group(1)) if m_est else None, actual=actual,
                          operands=[o for o in op.operands], text=op.text))
    return out


def annotate(ir: str) -> tuple[str, list[OpStat], ldb.RunResult]:
    """Run `ir` once with tracking. Returns (annotated ir, per-op stats, run result)."""
    res = ldb.run_mlir(ir, track=True, annotate=True)
    if not res.ok or not res.annotated:
        return ir, [], res
    return res.annotated, stats_from_ir(res.annotated), res


def _fmt(n: float | int | None) -> str:
    if n is None:
        return "?"
    n = float(n)
    if n >= 1e6:
        return f"{n/1e6:.2f}M"
    if n >= 1e4:
        return f"{n/1e3:.0f}K"
    return f"{n:.0f}"


def summary(stats: list[OpStat], min_qerror: float = 2.0, max_rows: int = 12, joins_only: bool = False) -> str:
    """Markdown for the prompt: estimation errors sorted by q-error, then every join's input sizes.
    joins_only: just the join table (feedback on a candidate; its estimates are the start plan's)."""
    by_res = {s.result: s for s in stats}
    lines = []
    bad = [s for s in stats if s.qerror is not None and s.qerror >= min_qerror]
    bad.sort(key=lambda s: -(s.qerror or 0))
    if joins_only:
        pass
    elif bad:
        lines.append(f"Operators where the optimizer's row estimate is off by >= {min_qerror:g}x (actual rows measured by running this exact plan):")
        lines.append("")
        lines.append("| op | estimate | actual | error |")
        lines.append("|---|---|---|---|")
        for s in bad[:max_rows]:
            lines.append(f"| `{s.result}` {s.kind} | {_fmt(s.est)} | {_fmt(s.actual)} | {s.qerror:.0f}x {s.direction} |")
    else:
        lines.append(f"Every operator's row estimate is within {min_qerror:g}x of the actual count.")
    joins = [s for s in stats if s.kind in ("join", "groupjoin")]
    if joins:
        if lines:
            lines.append("")
        lines.append("Join inputs (actual rows; the build side is hashed, the other side probes):")
        lines.append("")
        lines.append("| op | left | right | build |")
        lines.append("|---|---|---|---|")
        for s in joins:
            l = by_res.get(s.operands[0]) if len(s.operands) > 0 else None
            r = by_res.get(s.operands[1]) if len(s.operands) > 1 else None
            mb = _BUILD.search(s.text)
            build = mb.group(1) if mb else ("right (groupjoin hashes the right/group input)" if s.kind == "groupjoin" else "?")
            kindtxt = re.match(r"(?:%\d+ = )?dbq\.join (\w+)", s.text.strip())
            k = f"{s.kind} {kindtxt.group(1)}" if kindtxt else s.kind
            lines.append(f"| `{s.result}` {k} | `{s.operands[0]}` {_fmt(l.actual if l else None)} | `{s.operands[1]}` {_fmt(r.actual if r else None)} | {build} |")
    return "\n".join(lines)


def check_runs(dirs: list[Path]) -> int:
    """Acceptance: annotate each run's optimizer plan; every non-virtual op counted; the count of the
    last stream op equals the query's result size (from DuckDB: LingoDB's printer truncates long results)."""
    import reference  # noqa
    print("| Q | ops | counted | last op rows | result rows (DuckDB) | max q-error (op) | tracked ms | plain ms |")
    print("|---|---|---|---|---|---|---|---|")
    failures = 0
    for d in dirs:
        q = re.search(r"q(\d+[a-z]*)_", d.name)
        qn = q.group(1) if q else ""
        ir = (d / "optimizer_dbq.mlir").read_text()
        ann, stats, res = annotate(ir)
        plain = ldb.run_mlir(ir)
        if not res.ok:
            print(f"| {qn} | run failed: {res.stderr[-200:]!r} |")
            failures += 1
            continue
        counted = sum(1 for s in stats if s.actual is not None)
        virtual = sum(1 for s in stats if "virtual" in s.text.splitlines()[0])
        last = stats[-1].actual if stats else None
        worst = max((s for s in stats if s.qerror is not None), key=lambda s: s.qerror, default=None)
        n_ref = len(reference.duck_rows(ldb.query_path(qn).read_text())[1]) if qn else len(res.rows)
        ok = counted == len(stats) - virtual and last == n_ref
        if not ok:
            failures += 1
        print(f"| {qn} | {len(stats)}{f' ({virtual} virtual)' if virtual else ''} | {counted} | {last} | {n_ref} | "
              f"{worst.qerror:.0f}x ({worst.result} {worst.kind}, est {_fmt(worst.est)} act {_fmt(worst.actual)}) | "
              f"{res.exec_ms:.1f} | {plain.exec_ms:.1f} |" + ("" if ok else " **mismatch**"))
        sys.stdout.flush()
    return failures


def main(argv: list[str]) -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("mlir", nargs="?")
    ap.add_argument("--out")
    ap.add_argument("--check", nargs="*")
    ap.add_argument("--workload", choices=list(ldb.WORKLOADS), default=ldb.WORKLOAD)
    a = ap.parse_args(argv)
    ldb.set_workload(a.workload)
    if a.check is not None:
        return 1 if check_runs([Path(p) for p in a.check]) else 0
    ir = Path(a.mlir).read_text()
    ann, stats, res = annotate(ir)
    if not res.ok:
        print(res.stderr[-2000:], file=sys.stderr)
        return 1
    if a.out:
        Path(a.out).write_text(ann)
    print(summary(stats))
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
