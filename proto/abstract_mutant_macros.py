#!/usr/bin/env python3
"""The two numbers of the abstract's sentence on mutants, from the data of Figure fig:mutations.

"rejects all \\NMutSemN semantically incorrect plans, although up to \\NMutSemSecPct\\% of them produce identical results ..."
\\NMutSemN = both engines together (LingoDB and DataFusion mutants that execute on the benchmark database and are
confirmed incorrect: 1,830 + 1,528 = 3,358); \\NMutSemSecPct = the highest false positive rate of result comparison over the two
engines and six workloads (LingoDB, JOB-Complex, 48/161 = 29.8%). Source of the counts: DATA in paper/vldb/figures/fig_mutations.py,
so the abstract cannot disagree with the figure. The two macros are replaced in place in paper/vldb/gen/numbers.tex.

    .venv/bin/python proto/abstract_mutant_macros.py [--write]
"""
import argparse
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
FIG = ROOT / "paper" / "vldb" / "figures" / "fig_mutations.py"
if not FIG.is_file():                      # the artifact: the figure scripts are in reproduce/
    FIG = ROOT / "reproduce" / "fig_mutations.py"
sys.path.insert(0, str(ROOT / "proto"))
from paper_paths import IN_PAPER, NUMS  # noqa: E402  (paper/vldb/gen/numbers.tex, or reproduce/numbers.tex in the artifact)


def fig_data() -> dict:
    """DATA of fig_mutations.py, read without drawing the figure (its drawing code runs at import)."""
    src = FIG.read_text()
    m = re.search(r"^DATA = \{.*?^\}\n", src, re.S | re.M)
    if not m:
        raise SystemExit(f"no DATA block in {FIG}")
    env: dict = {}
    exec(m.group(0), env)  # noqa: S102  (a literal dict of the repository's own figure script)
    return env["DATA"]


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--write", action="store_true")
    a = ap.parse_args()
    data = fig_data()
    total = sum(n for eng in data.values() for _, n in eng.values())
    rates = [(100.0 * acc / n, eng, w) for eng, d in data.items() for w, (acc, n) in d.items()]
    top, eng, w = max(rates)
    print(f"incorrect mutants that execute, both engines: {total:,}; highest rate {top:.2f}% ({eng}, {w})")
    if (eng, w) != ("LingoDB", "JOB-Complex"):
        raise SystemExit(f"the highest rate is now {eng} {w}: 6.2 names LingoDB JOB-Complex")
    # NMutSemMaxPct: the name the text uses; NMutSemSecPct, its older name (SEC-EDGAR held the maximum once), kept equal
    m = {"NMutSemN": f"{total:,}\\xspace", "NMutSemMaxPct": f"{top:.1f}\\xspace", "NMutSemMaxWl": f"{w}\\xspace",
         "NMutSemSecPct": f"{top:.1f}\\xspace"}
    # 6.2's text: the two denominators (they add up to NMutSemN) and the two overall rates, in their own block
    blk = {}
    for e, k in (("LingoDB", "Ld"), ("DataFusion", "Df")):
        acc, tot = sum(a_ for a_, _ in data[e].values()), sum(t_ for _, t_ in data[e].values())
        blk[f"NMut{k}Wrong"] = f"{tot:,}".replace(",", "{,}")
        blk[f"NMut{k}Fpr"] = f"{100 * acc / tot:.1f}"
        blk[f"NMut{k}RcAcc"] = f"{acc:,}".replace(",", "{,}")       # accepted by result comparison (Table tab:detection)
        if e == "DataFusion":
            # Section 6.2 reports both engines' peaks on the same workload.
            df_acc, df_total = data[e][w]
            if any(a_ * df_total > df_acc * n_ for a_, n_ in data[e].values()):
                raise SystemExit(f"DataFusion's highest FPR is no longer on {w}. Revisit Section 6.2.")
            blk["NMutDfJobcFpr"] = f"{100 * df_acc / df_total:.1f}"
            # ORDER BY-only counterexamples excluded from DATA after the DuckDB recheck
            # (see the source notes of fig_mutations.py). DBPlanBench accepts all of these.
            order_only = 66
            blk["NMutDfOrderOnly"] = str(order_only)
            blk["NMutDfInclusiveFpr"] = f"{100 * (acc + order_only) / (tot + order_only):.1f}"
    # 6.2's analysis of the highest rate: the kinds of the LingoDB JOB-Complex mutants that result comparison accepts
    # (the counterexample search; the file is not part of the artifact, where these three macros are then left out)
    kinds = ROOT / "proto" / "runs" / "counterdb_vm" / "mutants_jobc_vm" / "summary.json"
    if kinds.is_file():
        ks = __import__("json").loads(kinds.read_text())
        by = {k: int(v.split()[0]) for k, v in ks["by kind"].items()}
        acc_max = data["LingoDB"]["JOB-Complex"][0]
        if ks["found"] != acc_max or sum(by.values()) != acc_max or set(by) != {"dropfilter", "aggfn", "cmp"} or by["cmp"] != 1:
            raise SystemExit(f"{kinds}: {ks['found']} found, {by}; the figure has {acc_max} and 6.2 names three kinds, one cmp")
        blk["NMutMaxAcc"], blk["NMutMaxDropFilter"], blk["NMutMaxAggFn"] = str(acc_max), str(by["dropfilter"]), str(by["aggfn"])
    else:
        print(f"  no {kinds.relative_to(ROOT)}: NMutMaxAcc, NMutMaxDropFilter, NMutMaxAggFn left out")
    text = NUMS.read_text()
    for k, v in m.items():
        old = re.findall(r"^\\newcommand\{\\" + k + r"\}\{.*\}$", text, re.M)
        if not old and not IN_PAPER:          # the artifact: added, not replaced
            text = text.rstrip("\n") + ("\n" if text.strip() else "") + f"\\newcommand{{\\{k}}}{{{v}}}\n"
            print(f"  added \\{k}")
            continue
        if len(old) != 1:
            raise SystemExit(f"{k}: {len(old)} definitions in {NUMS}")
        new = f"\\newcommand{{\\{k}}}{{{v}}}"
        print(f"  {old[0]}  ->  {new}")
        text = text.replace(old[0], new)
    BEGIN, END = "% >>> section 6.2 mutations (proto/abstract_mutant_macros.py)", "% <<< section 6.2 mutations"
    block = [BEGIN] + [f"\\newcommand{{\\{k}}}{{{v}\\xspace}}" for k, v in blk.items()] + [END]
    print("\n".join(block))
    if BEGIN in text:
        text = re.sub(re.escape(BEGIN) + r".*?" + re.escape(END), lambda _: "\n".join(block), text, flags=re.S)
    else:
        text = text.rstrip("\n") + "\n" + "\n".join(block) + "\n"
    if a.write:
        NUMS.write_text(text)
        print("written", NUMS)
    return 0


if __name__ == "__main__":
    sys.exit(main())
