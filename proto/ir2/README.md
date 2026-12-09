# The schedule layer

A plan is its semantics plus a schedule (`docs/DESIGN.md`). This directory is the schedule side and the loop that
uses it. It works on the printed form of a `dbq` plan and is the same code for every engine.

| file | what it is |
|---|---|
| `plan.py` | reads a plan: its operators by the operator table (`proto/optable.py`), their names, the regions between fences, the key equalities of a region |
| `schedule.py` | the schedule language: `schedule_of(plan)` reads a schedule off a plan (relative to a reference, or complete), `apply(reference, text)` builds the plan a schedule asks for from the reference plan's own operators, derives the join keys, and passes the result to the check |
| `view.py` | what a writer of schedules reads in place of IR text: names, predicates as expressions, key equalities, every region's arrangement with estimated or measured rows |
| `policy.py` | the default policies: restriction order by the rank rule, build side of a hash join to the smaller input |
| `prompt.py`, `schedule_ref.md` | the prompt of a model and the reference of the language it is given |
| `loop.py` | the tuning loop (`--engine lingodb|duckdb|postgres|datafusion`, `--model NAME|random`, `--blind`, `--start-dir`, `--gate lean` (the default) or `none`) |

    python proto/ir2/loop.py --workload job --local-rpc DIR --model haiku --rounds 3 --k 4 --tag NAME

The loop talks to a worker of the engine through a directory of request files (`docs/RUN.md`).
