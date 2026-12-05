import DbqCheck.Core
import Lean.Data.Json

/-!
# `dbqablate`: the check with one rule switched off

For the ablation of the rules (which wrong plans pass when a rule is missing). `checkA o` is `check` with the parts
named in `o` left out; `checkA_none` proves that with nothing left out it is `check`, the function `check_sound` is
about. Nothing is proven about a check with a rule left out: it is unsound, and the experiment counts by how much.

    lake build dbqablate
    .lake/build/bin/dbqablate RULES pairs.jsonl     # RULES: none, or a comma-separated list of
                                                    # preds leaves fences classes flags reads names workers index

The switches, by the rules of the check:

* `preds`    rule 1, for predicates: the two regions need not have the same restrictions and filters;
* `leaves`   rules 1 and 4, for every other operator: the leaves of the two regions are not compared at all;
* `fences`   rule 4: the operators are compared, the plans below a fence and on a tested side are not
  (both below the fence `result`, which is the whole plan);
* `classes`  rule 2: any key equalities;
* `flags`    rule 7: a key on which NULLs are equal counts as an ordinary one;
* `reads`    rule 5: a column may be read where it is not produced, a key may come from either side;
* `names`    rule 6: a name may be produced twice;
* `workers`, `index`   the two engine rules.

Rule 3 (every result is used) is not a part of `check`: a plan of the model is a tree. It is the translator's.
-/

namespace Dbq.Ablate

structure Off where
  preds : Bool := false
  leaves : Bool := false
  fences : Bool := false
  classes : Bool := false
  flags : Bool := false
  reads : Bool := false
  names : Bool := false
  workers : Bool := false
  index : Bool := false

def wfA (o : Off) : Plan → Bool
  | .scan a _ restr => o.reads || restr.all (fun p => p.reads.all (fun c => decide (c.1 = a)))
  | .filter p c => wfA o c && (o.reads || p.reads.all (fun col => decide (col.1 ∈ aliases c)))
  | .join _ ks l r =>
      wfA o l && wfA o r && (o.names || (aliases l).all (fun a => decide (a ∉ aliases r))) &&
        (o.reads || ks.all (fun k => decide (k.2.1.1 ∈ aliases l) && decide (k.2.2.1 ∈ aliases r)))
  | .map a _ reads c =>
      wfA o c && (o.reads || reads.all (fun col => decide (col.1 ∈ aliases c))) && (o.names || decide (a ∉ aliases c))
  | .pjoin a _ reads c _ =>
      wfA o c && (o.reads || reads.all (fun col => decide (col.1 ∈ aliases c))) && (o.names || decide (a ∉ aliases c))
  | .fence1 _ _ _ => true
  | .fence2 _ _ _ _ => true

/-- The equalities without their NULL flags. -/
def unflag (ks : List Key) : List (Col × Col) := ks.map (·.2)

/-- `d` is the depth of the region: 0 for the plan itself, which the translator gives as the one fence `result` over
everything else. `leaves` and `fences` act below it (at depth 0 they would switch the whole check off). -/
def checkNA (o : Off) : Nat → Nat → Plan → Plan → Bool
  | 0, _, _, _ => false
  | n + 1, d, S, C =>
      wfA o S && wfA o C && (o.preds || decide ((preds C).Perm (preds S))) &&
        (o.classes ||
          (if o.flags then keysEquiv (unflag (ties S)) (unflag (ties C))
           else keysEquiv (sel false (ties S)) (sel false (ties C)) &&
             keysEquiv (sel true (ties S)) (sel true (ties C)))) &&
        ((o.leaves && decide (1 ≤ d)) ||
          leavesOk (if o.fences && decide (1 ≤ d) then fun _ _ => true else checkNA o n (d + 1)) (leaves S) (leaves C))

def checkA (o : Off) (S C : Plan) : Bool := checkNA o (size S + size C) 0 S C

def engineOkA (o : Off) (S C : Engine) : Bool :=
  (o.workers || (match C.workers with
    | some w => decide (2 ≤ w)
    | none => true)) && (o.index || ixOk (S.joins.map (·.key)) C.joins)

/-! ## With nothing switched off, the check itself -/

theorem wfA_none : ∀ P : Plan, wfA {} P = wf P := by
  intro P
  induction P with
  | scan a t restr => simp [wfA, wf]
  | filter p c ih => simp [wfA, wf, ih]
  | join b ks l r ihl ihr => simp [wfA, wf, ihl, ihr]
  | map a op reads c ih => simp [wfA, wf, ih]
  | pjoin a op reads c t ih _ => simp [wfA, wf, ih]
  | fence1 a op c _ => rfl
  | fence2 a op c₁ c₂ _ _ => rfl

theorem checkNA_none : ∀ (n d : Nat) (S C : Plan), checkNA {} n d S C = checkN n S C := by
  intro n
  induction n with
  | zero => intro d S C; rfl
  | succ n ih =>
    intro d S C
    have h : checkNA {} n (d + 1) = checkN n := by
      funext S' C'
      exact ih (d + 1) S' C'
    simp [checkNA, checkN, wfA_none, h]

theorem checkA_none (S C : Plan) : checkA {} S C = check S C := by
  simp [checkA, check, checkNA_none]

theorem engineOkA_none (S C : Engine) : engineOkA {} S C = engineOk S C := by
  unfold engineOkA engineOk
  cases C.workers <;> rfl

/-! ## The program

The readers are those of `Cli.lean`, copied: that module defines `main`, so this one cannot import it. -/

section Readers
open Lean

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

end Readers

def switch (o : Off) : String → Option Off
  | "none" => some o
  | "preds" => some { o with preds := true }
  | "leaves" => some { o with leaves := true }
  | "fences" => some { o with fences := true }
  | "classes" => some { o with classes := true }
  | "flags" => some { o with flags := true }
  | "reads" => some { o with reads := true }
  | "names" => some { o with names := true }
  | "workers" => some { o with workers := true }
  | "index" => some { o with index := true }
  | _ => none

/-- `preds,classes`: these rules switched off. -/
def offOf (rules : String) : Option Off :=
  (rules.splitOn ",").foldlM switch {}

open Lean in
def verdict (o : Off) (line : String) : String :=
  let v : Except String Bool := do
    let j ← Json.parse line
    let s ← planOfJson (← j.getObjVal? "S")
    let c ← planOfJson (← j.getObjVal? "C")
    match j.getObjVal? "SE", j.getObjVal? "CE" with
    | .ok se, .ok ce => return checkA o s c && engineOkA o (← engineOfJson se) (← engineOfJson ce)
    | _, _ => return checkA o s c
  match v with
  | .ok true => "accept"
  | .ok false => "reject"
  | .error e => s!"error {e}"

def run (args : List String) : IO UInt32 := do
  match args with
  | [rule, path] =>
    match offOf rule with
    | some o =>
      for line in ← IO.FS.lines path do
        IO.println (verdict o line)
      return 0
    | none =>
      IO.eprintln s!"unknown rule {rule}"
      return 2
  | _ =>
    IO.eprintln "usage: dbqablate RULE PAIRS.jsonl   (RULE: none preds leaves fences classes flags reads names workers index)"
    return 2

end Dbq.Ablate

def main (args : List String) : IO UInt32 := Dbq.Ablate.run args

#print axioms Dbq.Ablate.checkA_none
