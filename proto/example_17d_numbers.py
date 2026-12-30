#!/usr/bin/env python3
"""The times of Figure fig:sched:ex (JOB Query 17d on DuckDB) from the unified session, as \\N macros.

The unified session xu_job_duck_u1 times the same run
(its loop arm is ir2_haiku_job_duck_gate_cf1, the run the figure draws): reference plan 108 ms, final plan 40 ms, the
row of JOB 17d in clean/results/main_per_query.csv. The macros NExStartMs, NExBestMs and NExX are replaced in place in
paper/vldb/gen/numbers.tex; the other NEx macros (estimates and row counts) do not depend on a timing.

    .venv/bin/python proto/example_17d_numbers.py [--write]
"""
import argparse
import json
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "proto"))
from paper_paths import NUMS  # noqa: E402
SESSION = ROOT / "proto" / "runs" / "device" / "xu_job_duck_u1" / "retime_set.json"
RUN = "proto/runs/device/ir2_haiku_job_duck_gate_cf1"


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--write", action="store_true")
    a = ap.parse_args()
    s = json.loads(SESSION.read_text())
    if s["meta"]["arms"]["loop"] != RUN:
        raise SystemExit(f"the loop arm of {SESSION.parent.name} is {s['meta']['arms']['loop']}, not {RUN}")
    row = next(r for r in s["rows"] if r["q"] == "17d")
    t0, t1 = (row["plans"][row["slot"][k]]["ms"] for k in ("start", "loop"))
    fb = json.loads((SESSION.parent / "fallback.json").read_text()) if (SESSION.parent / "fallback.json").exists() else {}
    m = {"NExStartMs": f"{t0:,.0f}\\xspace", "NExBestMs": f"{t1:,.0f}\\xspace", "NExX": f"{t0 / t1:.1f}\\x"}
    print(f"JOB 17d on DuckDB, {SESSION.parent.name}: reference {t0:.3f} ms, final {t1:.3f} ms, {t0 / t1:.3f}x"
          f"{'; fallback entry: ' + json.dumps(fb.get('17d'))[:120] if fb else ''}")
    text = NUMS.read_text()
    for k, v in m.items():
        line = f"\\newcommand{{\\{k}}}{{{v}}}"
        old = re.findall(r"^\\newcommand\{\\" + k + r"\}\{.*\}$", text, re.M)
        if len(old) > 1:
            raise SystemExit(f"{k}: {len(old)} definitions in {NUMS}")
        if not old:          # a numbers file that starts empty (the artifact's reproduce/numbers.tex)
            print(f"  {line}")
            text = text.rstrip("\n") + "\n" + line + "\n"
            continue
        print(f"  {old[0]}  ->  {line}")
        text = text.replace(old[0], line)
    if a.write:
        NUMS.write_text(text)
        print("written", NUMS)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
