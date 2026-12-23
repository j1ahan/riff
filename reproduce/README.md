# Reproducing the numbers of the paper

Every number of the paper that is not a constant of the setup is an `\N` macro (72 of them, listed with where the paper
uses them in `reproduce/paper_macros.txt`), and the figures of Section 6 are drawn by scripts. This directory recomputes
all of them from the records of our runs, and compares the numbers with those of the submitted paper
(`reproduce/expected_numbers.tex`).

```bash
scripts/get-lingodb.sh      # LingoDB's checkout: the query lists of TPC-H and JOB are its files (only the query texts are read here)
reproduce/run_all.sh        # unpacks reproduce/records.tar.gz into proto/runs/, runs the scripts below, compares
```

The last line it prints is `72 of 72 numbers of the paper reproduced from the records`. `NO_FIGURES=1` skips the
figures, which need matplotlib and a LaTeX installation (they set their text in LaTeX). Nothing here executes a query or
calls a model: it takes seconds.

## What computes what

`reproduce/records.tar.gz` (4 MB, 82 MB unpacked) holds the records the scripts read, at their paths under
`proto/runs/`; `scripts/repro_records.txt` lists them. Each script writes its macros into `reproduce/numbers.tex` (in our
own tree, into the paper's sources) and prints them.

| paper | numbers | script | records read (under `proto/runs/`) | records written by |
|---|---|---|---|---|
| Section 6.2, equivalent plan rearrangements: rule-derived join trees written as IR and given to the verifier | `NRearrPairs`, `NRearrSplit` | `proto/rearr_macros.py` | `rearr_ir/summary_n4.json`, `rearr_ir/summary_n5.json` | `proto/rearr_ir.py` (the trees and the rules: `proto/birler_space.py`) |
| Section 6.2, mutants that fail on the benchmark database; mutants equivalent only under `NOT NULL` | `NFailLd`, `NFailDf`, `NFailPb`, `NFailPbAcc`, `NMutLdEquiv` | `proto/failure_macros.py` | `mutants_<W>_vm/`, `dfmut/<W>/`, `dfcounter_dbpb/stats_1219.json` | `proto/mutants.py` (LingoDB), `proto/dbpb/df_mutants.py` (DataFusion), `proto/dbpb/dbpb_stats2.py` |
| Figure 4, Section 6.2 and the abstract: false positive rates of result comparison on the mutants | `NMutLdWrong`, `NMutDfWrong`, `NMutLdFpr`, `NMutDfFpr`, `NMutSemN`, `NMutSemMaxPct`, `NMutSemMaxWl` | `proto/abstract_mutant_macros.py`, figure `reproduce/fig_mutations.py` | the per-workload counts in `reproduce/fig_mutations.py` (see below) | `proto/mutants.py`, `proto/dbpb/df_mutants.py`, `proto/counterdb.py` |
| Section 6.2: DBPlanBench's proposals | `NPb*` (16) | `proto/dbpb_macros.py` | `dfcounter_dbpb/stats_1219.json`, `dbpb_rejected/rejected585_1221.json` | `proto/dbpb/dbpb_stats2.py`, `proto/dbpb/rejected_nocex.py` |
| Figure 5, Section 6.4 and the abstract: execution time of reference and tuned plans | `NPort*` (7), `NMainMax` | `proto/portability_64.py`, `proto/performance_64.py`, figure `proto/fig_performance_64.py` | `device/xu_<W>_<engine>_u1/` and the other timing sessions of `device/` | `proto/ir2/loop.py` (tuning), `proto/retime_set.py` (timing), `proto/fallback_test.py` (acceptance) |
| Table 3, Section 6.5: rule ablation | `NAbl*` (21) | `proto/ablation_macros.py` | `gate_audit_vm_1221/rules.json` | `proto/gate_audit.py` |
| Sections 4 and 6.5: latency of translation and verification | `NGateMs`, `NGateMsPNinetyNine`, `NGateCands`, `NGateSharePct` | `proto/sec6_numbers.py` | `gate_latency_cf/summary.json` | `proto/gate_latency.py` |
| Section 6.6: trusted components | `NTrans*` (4), `NReaderAggDiff`, `NReaderControl`, `NDfMutAll`, `NLoopExec`, `NRecheckQueries` | `proto/trusted_macros.py` | `gate_audit_vm_1221x/translator.json`, `dfmut/`, `dfstrict/`, the loops of `device/`, `device/recheck_*.json`, `pg/` | `proto/gate_audit.py`, `proto/dbpb/df_mutants.py`, `proto/recheck_results.py` |

`abstract_mutant_macros.py` reads the counts of the figure script `reproduce/fig_mutations.py`; the other scripts are
independent of each other.

## Rerunning the rearrangement experiment

Unlike the other experiments, the one on equivalent plan rearrangements needs no engine and no data, and takes minutes:

```bash
(cd proofs && lake build)                        # the verifier, proofs/.lake/build/bin/dbqcheck
python3 -B proto/rearr_ir.py --n 4 --jobs 4      # seconds;  writes proto/runs/rearr_ir/summary_n4.json
python3 -B proto/rearr_ir.py --n 5 --jobs 6      # minutes;  writes proto/runs/rearr_ir/summary_n5.json
```

It enumerates the initial join trees over four and five relations, closes each under the reordering rules, writes every
tree as IR and gives each pair to the verifier through `proto/lean_gate.py`, the entry point of the tuning loops. The
summaries also count pairs from steps that the rules exclude; `proto/rearr_macros.py` stops if one of them that differs
on a counterexample database is accepted.

## What is not covered here

- **The experiments themselves.** The records come from tuning loops, timing sessions, mutant generators and audits that
  ran for days on the machine of `docs/ENGINES.md`. The scripts in the last column produce them; `docs/RUN.md` says how
  to set up each engine. DBPlanBench's own runs (its proposals) are not included; `proto/dbpb/dbpb_stats2.py` and
  `proto/dbpb/rejected_nocex.py` read them.
- **The per-workload counts of Figure 4** are entered in `reproduce/fig_mutations.py` (`DATA`) from the mutant runs, the
  counterexample search and the strict re-executions that its docstring names; the script that recounts them from those
  records is not part of this version.
- **Section 6.3** (the comparison with a hint-based oracle): its experiment is still running.
- **The font of Figure 5.** The paper's figure sets its text in Linux Biolinum, converted to TrueType and read from
  `.local/fonts/LinBiolinum_R.ttf` and `LinBiolinum_RB.ttf`, which are not included; without them `proto/fig_main.py`
  uses matplotlib's default font. The bars and every number on them are the same.
