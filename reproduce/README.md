# Reproducing the numbers of the paper

The scripts in this directory regenerate Figures 4, 5 and 6 and compare the 79 macros listed in
`reproduce/paper_macros.txt` with the values in `reproduce/expected_numbers.tex`.

```bash
scripts/get-lingodb.sh      # LingoDB's checkout: the query lists of TPC-H and JOB are its files (only the query texts are read here)
reproduce/run_all.sh        # unpacks reproduce/records.tar.gz into proto/runs/, runs the scripts below, compares
```

The last line it prints is `77 of 77 numbers of the paper reproduced from the records; 2 more need the benchmark data`.
The two other numbers are row counts of JOB-Complex Query 24 (Section 6.4). `proto/jobc_first_join.py` counts them in
the JOB data; when the Parquet files of `proto/df/setup.py` are under `data/job-parquet/`, `run_all.sh` runs it too and
prints `79 of 79`. `NO_FIGURES=1` skips the figures, which need matplotlib and a LaTeX installation (they set their text
in LaTeX). Nothing here executes a query of the evaluation or calls a model: it takes seconds.

## What computes what

`reproduce/records.tar.gz` holds the records the scripts read, at their paths under
`proto/runs/`; `scripts/repro_records.txt` lists them. Each script writes its macros into `reproduce/numbers.tex` (in our
own tree, into the paper's sources) and prints them. The scripts also print numbers that the paper does not use.

| paper | numbers | script | records read (under `proto/runs/`) | records written by |
|---|---|---|---|---|
| Section 6.2, equivalent plan rearrangements | `NRearrBenchPairs` | `proto/rearr_macros.py` | `rearr_bench/summary.json` | `proto/rearr_bench.py` (the transformation rules: `proto/birler_space.py`) |
| Figure 4, Section 6.2 and the abstract: false positive rates of result comparison on the mutants | `NMutLdWrong`, `NMutDfWrong`, `NMutLdFpr`, `NMutDfFpr`, `NMutDfJobcFpr`, `NMutDfOrderOnly`, `NMutSemN`, `NMutSemMaxPct`, `NMutSemMaxWl` | `proto/abstract_mutant_macros.py`, figure `reproduce/fig_mutations.py` | the per-workload counts in `reproduce/fig_mutations.py` (see below), `counterdb_vm/` | `proto/mutants.py` (LingoDB), `proto/dbpb/df_mutants.py` (DataFusion), `proto/counterdb.py` |
| Table 3, Section 6.2: DBPlanBench proposals | `NPbQueries`, `NPbProposals`, `NPbCands`, `NPbWrong`, `NPbRcAcc`, `NPbRcRej`, `NPbFpr` | `proto/dbpb_macros.py` | `dfcounter_dbpb/stats_1219.json`, `dbpb_rejected/rejected585_1221.json` | `proto/dbpb/dbpb_stats2.py`, `proto/dbpb/rejected_nocex.py` |
| Figure 5 and Section 6.3: the tuner against the hint-based oracle on PostgreSQL | `NOrQ`, `NOrAll*Sec` (4), `NOrOsSavingsPct`, `NOrQTwentyTwoSavingsPct` | `proto/oracle_63.py`, figure `reproduce/fig_oracle_rounds.py` | `device/xo_<W>_pg_o1/` and `_o2/` (timing sessions), `device/acc63_<W>/` (acceptance tests), `pg/oraclestart_<W>_cf/` | `proto/pg/hintsets.py` (the oracle), `proto/ir2/loop.py` (tuning), `proto/retime_set.py` (timing), `proto/fallback_test.py` (acceptance) |
| Section 6.3: queries whose join order the tuner changes | `NOrSnOrderJobPct`, `NOrSnOrderTpcPct` | `proto/join_order_63.py` | the reference plans and schedules of `device/ir2_sonnet_<W>_pgm_r10_cf1/` | `proto/ir2/loop.py` |
| Figure 6, Section 6.4 and the abstract: execution times and speedups on the four engines | `NPort*` (21), `NMainMax`, `NMainDkTpch`, `NMainDkTpcds` | `proto/portability_64.py`, `proto/performance_64.py`, figure `proto/fig_performance_64.py` | `device/xu_<W>_<engine>_u1/` and the other timing sessions of `device/` | `proto/ir2/loop.py` (tuning), `proto/retime_set.py` (timing), `proto/fallback_test.py` (acceptance) |
| Section 6.4: cost of the model calls | `NPortCostUsd` | `proto/cost_64.py` | `log.json` of the tuning runs (`device/ir2_haiku_<W>_<engine>_cf1/`, `device/u1merged_<W>_pgm/`) | `proto/ir2/loop.py` |
| Section 6.4: JOB Query 17d on DuckDB | `NExStartMs`, `NExBestMs` | `proto/example_17d_numbers.py` | `device/xu_job_duck_u1/` | `proto/retime_set.py` |
| Section 6.4: first join of JOB-Complex Query 24 on DataFusion | `NPortDfFirstRefM`, `NPortDfFirstTuned` | `proto/jobc_first_join.py` | none: the JOB data (`data/job-parquet/`) | |
| Table 4 and Section 6.5: rule ablation | `NAbl*` (20) | `proto/ablation_macros.py` | `gate_audit_vm_1224/rules.json` | `proto/gate_audit.py` |
| Sections 1, 4, 6.5 and 8 and the abstract: latency of translation and verification | `NGateMs`, `NGateRatioMean`, `NGateRatioMedian`, `NGateRatioPNinetyNine` | `proto/sec6_numbers.py` | `gate_latency_cf3/summary.json`, `gate_latency_cf3/pairs.jsonl` | `proto/gate_latency.py` |

`abstract_mutant_macros.py` reads the counts of the figure script `reproduce/fig_mutations.py`, and
`join_order_63.py` and `reproduce/fig_oracle_rounds.py` use `proto/oracle_63.py`; the other scripts are independent of
each other.

We sum the per-query median execution times for each engine and workload. The speedup is computed from
the unrounded totals. For verification overhead, divide each plan's combined translation and verification time
(`total_ms`) by its recorded execution time (`exec_ms`). Only plans with execution times contribute to the mean,
median and 99th percentile of these ratios.

In Section 6.3, the oracle's plan of a query is the fastest of the 49 hint sets as measured, and each tuner's plan is
the plan it selected after ten rounds. A tuner's plan replaces PostgreSQL's reference plan only if it passes the
acceptance test (three alternating pairs of executions, at most 97% of the reference plan's time); otherwise the
reference plan's time counts for that query. `docs/QUERIES.md` lists the 11 queries left out on PostgreSQL.

## DBPlanBench execution failures

Table 3 measures false positives among 272 confirmed incorrect plans that executed successfully on the benchmark
database. We count repeated proposals separately. A further 3,499 proposals produced plans that failed to execute.
RIFF rejected 3,489 of these plans and accepted 10 (0.29% of the execution failures).

In all 10 cases, the inputs to a partitioned hash join had different numbers of partitions. DataFusion pairs
corresponding partitions from the two inputs and requires the counts to match. Partition counts fall outside
the plan model in Section 4.1. The adapter's checks did not detect the mismatch before execution.

The [ten proposal records](dbplanbench_failures.csv) identify each case by run, workload, query, tuning round
and sample. The replay logs number rounds from 1 and samples within a round from 0. Six proposals concern JOB
Query 17a, two concern JOB Query 32b, and one each concerns JOB Query 26c and TPC-H Query 7.

After unpacking the records, run `python3 -B proto/failure_macros.py` from the repository root to reproduce
the counts. In `proto/runs/dfcounter_dbpb/stats_1219.json`, the `fails|acc` and `fails|rej` entries under `totals.all`
give the two counts. The same fields under `runs` give the breakdown by run.

## Verifying the equivalent plan rearrangements again

Section 6.2 reports that RIFF accepts all 1,349 equivalent plan rearrangements. The records hold the 288 reference
plans (`proto/runs/rearr_bench/inputs/`), the 1,349 rearranged plans (`candidates/`) and the recorded verdicts
(`verdicts.jsonl`). Verifying them again needs only the verifier, no database engine and no benchmark data:

```bash
(cd proofs && lake build)                                 # the verifier, proofs/.lake/build/bin/dbqcheck
python3 -B proto/rearr_bench.py --steps verify audit      # half a minute; rewrites verdicts.jsonl and summary.json
python3 -B proto/rearr_macros.py                          # NRearrBenchPairs and the counts beside it
```

Each reference plan is LingoDB's plan of one of the 288 queries, written in the IR. A rearranged plan applies one
join transformation (associativity, l-asscom or r-asscom) to two adjacent joins of the reference plan, where the join
types and predicates meet the conditions of the transformation (`proto/birler_space.py`). Its equivalence follows from
the transformation; the verifier is asked afterwards. Of the 288 queries, 259 have at least one such pair; the other
29 have no join that reads the result of another join. In 33 pairs one of the two joins is a semi, anti or left outer
join. The `audit` step checks that each pair changes exactly the two joins and keeps every other operator, column and
key pair. As a cross-check, 164 pairs were also executed on LingoDB, and both plans returned DuckDB's result
(`execution/`). The step `generate` produces the rearranged plans again from the reference plans; the check that every
plan lowers to LingoDB's relational algebra (`lower.json`) needs LingoDB's build and is skipped without it.

`proto/rearr_ir.py` is a second generator that the paper does not report: it enumerates join trees on four or five
relations, applies the same transformations repeatedly, and writes both trees in the IR
(`proto/runs/rearr_ir/summary_n4.json`, `summary_n5.json`).

## What is not covered here

- **The experiments themselves.** The records come from tuning loops, timing sessions, mutant generators and audits that
  ran for days on the machine of `docs/ENGINES.md`. The scripts in the last column produce them; `docs/RUN.md` says how
  to set up each engine. DBPlanBench's own runs (its proposals) are not included; `proto/dbpb/dbpb_stats2.py` and
  `proto/dbpb/rejected_nocex.py` read them.
- **The per-workload counts of Figure 4** are entered in `reproduce/fig_mutations.py` (`DATA`) from the mutant runs, the
  counterexample search and the strict re-executions that its docstring names; the script that recounts them from those
  records is not part of this version.
- **The two row counts of JOB-Complex Query 24** need the JOB data (above).
- **The font of Figure 6.** The paper's figure sets its text in Linux Biolinum, converted to TrueType and read from
  `.local/fonts/LinBiolinum_R.ttf` and `LinBiolinum_RB.ttf`, which are not included; without them `proto/fig_main.py`
  uses matplotlib's default font. The bars and every number on them are the same.
