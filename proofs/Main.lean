import DbqCheck.Soundness
import Lean.Data.Json

/-!
The proven `Dbq.check` on plans read from a file: one JSON object a line, `{"S": plan, "C": plan}`;
one verdict a line (`accept`, `reject`, or `error ...` for a line that is not a pair of plans).

    lake env lean --run Main.lean pairs.jsonl

Only the reading is done here. The verdict is `Dbq.check S C`, the function `check_sound` is about.
The plans are written by `proto/lean_agree.py`, which translates printed dbq plans into the model.
-/

open Lean Dbq

def colOfJson (j : Json) : Except String Col := do
  let a ← (← j.getArrVal? 0).getStr?
  let c ← (← j.getArrVal? 1).getStr?
  return (a, c)

def colsOfJson (j : Json) : Except String (List Col) := do
  (← j.getArr?).toList.mapM colOfJson

def predOfJson (j : Json) : Except String Pred := do
  return ⟨← j.getObjValAs? String "id", ← colsOfJson (← j.getObjVal? "reads")⟩

def keyOfJson (j : Json) : Except String Key := do
  let b ← (← j.getArrVal? 0).getBool?
  return (b, (← colOfJson (← j.getArrVal? 1), ← colOfJson (← j.getArrVal? 2)))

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

def main (args : List String) : IO UInt32 := do
  let some path := args.head? | do
    IO.eprintln "usage: lean --run Main.lean pairs.jsonl"
    return 2
  for line in ← IO.FS.lines path do
    let verdict : Except String Bool := do
      let j ← Json.parse line
      let s ← planOfJson (← j.getObjVal? "S")
      let c ← planOfJson (← j.getObjVal? "C")
      return check s c
    match verdict with
    | .ok true => IO.println "accept"
    | .ok false => IO.println "reject"
    | .error e => IO.println s!"error {e}"
  return 0
