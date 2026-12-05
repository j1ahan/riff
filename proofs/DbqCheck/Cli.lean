import DbqCheck.Core
import Lean.Data.Json

/-!
# `dbqcheck`: the proven check as a native program

Reads one JSON object a line, `{"S": plan, "C": plan}`, and prints one verdict a line: `accept`, `reject`, or
`error ...` for a line that is not a pair of plans.

    lake build dbqcheck
    .lake/build/bin/dbqcheck pairs.jsonl     # a file
    .lake/build/bin/dbqcheck -               # stdin, one verdict (flushed) per line read: for a long-lived gate

Only the reading is done here. The verdict is `Dbq.check S C` from `DbqCheck.Core`, the function `check_sound`
(`Soundness.lean`) is about; this module imports no Mathlib, so it compiles to native code. The plans are written
by `proto/lean_agree.py`, which translates printed dbq plans into the model.
-/

open Lean

namespace Dbq.Cli

def colOfJson (j : Json) : Except String Col := do
  let a ← (← j.getArrVal? 0).getStr?
  let c ← (← j.getArrVal? 1).getStr?
  return (a, c)

def colsOfJson (j : Json) : Except String (List Col) := do
  (← j.getArr?).toList.mapM colOfJson

def keyOfJson (j : Json) : Except String Key := do
  let b ← (← j.getArrVal? 0).getBool?
  return (b, (← colOfJson (← j.getArrVal? 1), ← colOfJson (← j.getArrVal? 2)))

/-- A predicate; `"eq": [flag, column, column]` when it is an equality of two of the columns it reads. -/
def predOfJson (j : Json) : Except String Pred := do
  let eq ← match j.getObjVal? "eq" with
    | .ok Json.null => pure none
    | .ok v => some <$> keyOfJson v
    | .error _ => pure none
  return { id := ← j.getObjValAs? String "id", reads := ← colsOfJson (← j.getObjVal? "reads"), eq := eq }

partial def planOfJson (j : Json) : Except String Plan := do
  let str (k : String) : Except String String := j.getObjValAs? String k
  let sub (k : String) : Except String Plan := do planOfJson (← j.getObjVal? k)
  match ← str "op" with
  | "scan" =>
    return .scan (← str "a") (← str "t") (← (← (← j.getObjVal? "restr").getArr?).toList.mapM predOfJson)
  | "filter" => return .filter (← predOfJson (← j.getObjVal? "p")) (← sub "c")
  | "join" =>
    return .join .left (← (← (← j.getObjVal? "keys").getArr?).toList.mapM keyOfJson) (← sub "l") (← sub "r")
  | "map" => return .map (← str "a") (← str "o") (← colsOfJson (← j.getObjVal? "reads")) (← sub "c")
  | "pjoin" =>
    return .pjoin (← str "a") (← str "o") (← colsOfJson (← j.getObjVal? "reads")) (← sub "c") (← sub "t")
  | "fence1" => return .fence1 (← str "a") (← str "o") (← sub "c")
  | "fence2" => return .fence2 (← str "a") (← str "o") (← sub "c1") (← sub "c2")
  | other => throw s!"unknown operator {other}"

def ixOfJson (j : Json) : Except String IndexJoin := do
  let keyCols ← match j.getObjVal? "keyCols" with
    | .ok Json.null => pure none
    | .ok v => some <$> ((← v.getArr?).toList.mapM (·.getStr?))
    | .error _ => pure none
  return { key := ← j.getObjValAs? String "key", inner := ← j.getObjValAs? Bool "inner",
           probesScanOfTable := ← j.getObjValAs? Bool "probesScanOfTable", pushdown := ← j.getObjValAs? Bool "pushdown",
           readers := ← j.getObjValAs? Nat "readers",
           declared := ← (← (← j.getObjVal? "declared").getArr?).toList.mapM (·.getStr?),
           keyCols := keyCols, extraReads := ← j.getObjValAs? Bool "extraReads" }

def engineOfJson (j : Json) : Except String Engine := do
  let workers ← match j.getObjVal? "workers" with
    | .ok Json.null => pure none
    | .ok v => some <$> v.getNat?
    | .error _ => pure none
  return { workers := workers, joins := ← (← (← j.getObjVal? "joins").getArr?).toList.mapM ixOfJson }

/-- The verdict on one line of input: `check S C`, and with the engine facts `SE`, `CE` also `engineOk SE CE`. -/
def verdict (line : String) : String :=
  let v : Except String Bool := do
    let j ← Json.parse line
    let s ← planOfJson (← j.getObjVal? "S")
    let c ← planOfJson (← j.getObjVal? "C")
    match j.getObjVal? "SE", j.getObjVal? "CE" with
    | .ok se, .ok ce => return check s c && engineOk (← engineOfJson se) (← engineOfJson ce)
    | _, _ => return check s c
  match v with
  | .ok true => "accept"
  | .ok false => "reject"
  | .error e => s!"error {e}"

/-- A line read from a stream without its line end, as `IO.FS.lines` returns it. -/
def chomp (line : String) : String :=
  let line := if line.back == '\n' then (line.dropEnd 1).copy else line
  if line.back == '\r' then (line.dropEnd 1).copy else line

/-- Verdicts for the lines of stdin, each printed and flushed before the next line is read. -/
partial def serve (stdin : IO.FS.Stream) (stdout : IO.FS.Stream) : IO Unit := do
  let line ← stdin.getLine
  if line.isEmpty then return
  stdout.putStrLn (verdict (chomp line))
  stdout.flush
  serve stdin stdout

def run (args : List String) : IO UInt32 := do
  match args with
  | ["-"] =>
    serve (← IO.getStdin) (← IO.getStdout)
    return 0
  | [path] =>
    for line in ← IO.FS.lines path do
      IO.println (verdict line)
    return 0
  | _ =>
    IO.eprintln "usage: dbqcheck PAIRS.jsonl | dbqcheck -   (one {\"S\": plan, \"C\": plan} a line)"
    return 2

end Dbq.Cli

def main (args : List String) : IO UInt32 := Dbq.Cli.run args
