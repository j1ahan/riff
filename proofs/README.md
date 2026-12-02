# A mechanized model of the verifier's rules

`DbqCheck/Core.lean` (Lean 4.36, core only, no Mathlib) defines a model of dbq plans (scans, filters, inner joins,
maps, joins along a preserved side, fences) and an executable `check S C`. `DbqCheck/Soundness.lean` (Mathlib
v4.36.0) imports it, gives plans their meaning as bags, and proves

    theorem check_sound : check S C = true → denote I db C = denote I db S

for every database and every interpretation of predicates, key equality, maps, joins and fences. It is a proof
about the model: the two implementations of the rules (`proto/struct_verify.py`, `dbq-opt --dbq-verify-edit`) are
not derived from it. The header of the file says which rule of the check (docs/DESIGN.md) is which definition.

`DbqCheck/Schedule.lean` models the step a schedule takes (`proto/ir2/schedule.py`): an arrangement of a region's
operators is keyed from the key equalities of the reference plan (`rekey`) and returned if the check accepts it
(`applySchedule`). `applySchedule_sound`: what it returns denotes the bag of the reference plan. `tree_keys_ok`: no
join tree over the leaves of a region can change the classes of equal columns, so the key rule holds by construction.

`DbqCheck/Complete.lean` is the other direction: `applySchedule_complete` shows that an arrangement with the leaves
and the predicates of the reference plan that is well scoped (every operator above the columns it reads, no name
twice) is returned, so in the model a schedule is refused only for scoping; `check_refl`: a plan passes the check
against itself. Both assume that the plans below fences are well-formed at every depth (`wfBelow`).

`DbqCheck/Boundary.lean` shows that on these spaces the check is exact: it refuses nothing that no
interpretation can tell apart from the reference plan, and for everything it refuses it exhibits one database and one
interpretation on which the two plans differ.

    theorem schedule_boundary : ((applySchedule S A).isSome ↔ wellScoped A) ∧
        (wellScoped A ↔ ∀ Val I db, denote I db (rekey (keys S) A) = denote I db S)
    theorem candidate_boundary : check S C = true ↔ ∀ Val I db, denote I db C = denote I db S

`schedule_boundary` is about an arrangement `A` of the reference plan's leaves and predicates, keyed as a schedule is
(same hypotheses as `applySchedule_complete`); its witness (`witness`, `wdb`, values `Unit`) lets a predicate hold and
a map extend a row exactly when every column it reads is present, so a well-scoped plan returns one row and a plan
that reads a column below its producer returns none. `candidate_boundary` is about a well-formed candidate `C` with the
reference plan's leaves and predicates and key equalities written out (a whole module, a patch, an enumerator plan):
the check refuses it only for its key classes, and the witness (`kwit`, `kdb`, values `Bool`) gives every table,
extension and fence one row per name, read off a valuation that satisfies the key equalities of one plan and violates
an equality of the other. The valuation needs the closure that `connected` computes to be complete: `reach_closed`
proves that `E.length` rounds of `step` reach a set closed under the equalities (each round either adds nothing or
brings one more equality inside, `reach_fix`). Moves across a fence or into a tested side, and plans with other
operators than the reference plan, are outside both theorems.

Build (no sudo; the toolchain lives in `.local/elan`, Mathlib and the build in `.local/lean` behind the link `.lake`):

    export ELAN_HOME=$PWD/../.local/elan PATH=$PWD/../.local/elan/bin:$PATH
    lake exe cache get      # once: the prebuilt Mathlib
    lake build              # the proofs (prints the axioms of check_sound, the verdicts of the examples) and dbqcheck

The check as a native program (`DbqCheck/Cli.lean`: imports `DbqCheck.Core` and `Lean.Data.Json` only, so no
Mathlib is compiled; the verdict is the same `Dbq.check` constant the theorems are about):

    lake build dbqcheck
    .lake/build/bin/dbqcheck pairs.jsonl    # one {"S": plan, "C": plan} a line -> accept / reject / error ...
    .lake/build/bin/dbqcheck -              # the same on stdin, one flushed verdict per line (a long-lived gate)
    lake env lean --run Main.lean pairs.jsonl   # the interpreted path, same verdicts, about 1.5 s to load Mathlib

On the 6,827 pairs of `proto/runs/lean_agree_all_1126/pairs.jsonl` the three give identical verdicts; the exe
takes 1.05 s for the file (0.15 ms a pair with the JSON reading), 0.12 ms a pair round trip on stdin, and about
35 ms for a process checking one pair, of which about 30 ms is the start-up of `Lean.Data.Json`.

A fresh machine needs elan first (`elan-init -y --no-modify-path --default-toolchain none` with `ELAN_HOME` set);
`lean-toolchain` then selects the compiler.
