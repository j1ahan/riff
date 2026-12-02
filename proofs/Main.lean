import DbqCheck.Soundness
import DbqCheck.Cli

/-!
The interpreted path to the same verdicts as the native `dbqcheck`: one JSON object a line,
`{"S": plan, "C": plan}`; one verdict a line (`accept`, `reject`, or `error ...`).

    lake env lean --run Main.lean pairs.jsonl

The reading and `main` are in `DbqCheck/Cli.lean`; the verdict is `Dbq.check S C` from `DbqCheck/Core.lean`,
the function `check_sound` is about. Importing `Soundness` here puts the theorem in the same environment.
-/
