# A mechanized model of the verifier's rules

`DbqCheck/Soundness.lean` (Lean 4.36, Mathlib v4.36.0) defines a model of dbq plans (scans, filters, inner joins,
maps, joins along a preserved side, fences), their meaning as bags, an executable `check S C`, and proves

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

Build (no sudo; the toolchain lives in `.local/elan`, Mathlib and the build in `.local/lean` behind the link `.lake`):

    export ELAN_HOME=$PWD/../.local/elan PATH=$PWD/../.local/elan/bin:$PATH
    lake exe cache get      # once: the prebuilt Mathlib
    lake build              # prints the axioms of check_sound and the verdicts of the examples

A fresh machine needs elan first (`elan-init -y --no-modify-path --default-toolchain none` with `ELAN_HOME` set);
`lean-toolchain` then selects the compiler.
