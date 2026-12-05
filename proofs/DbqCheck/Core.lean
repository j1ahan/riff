/-!
# The executable check, without Mathlib

The plan syntax and the function `check S C` that `Soundness.lean` proves sound. This module imports nothing but
core Lean, so the check compiles to native code on its own (the executable `dbqcheck`, `DbqCheck/Cli.lean`) and
`check_sound` is a theorem about exactly the function that executable calls. The meaning of a plan and all proofs
are in `Soundness.lean`, which imports this file; the rules of the check are listed in its header.
-/

namespace Dbq

/-! ## Plans -/

/-- A column: the name of the operator that produces it (a scan's name), and its name there. -/
abbrev Col := String × String

/-- An equality of two columns: a key of an inner join, or what a predicate that is such an equality says; the flag
says whether two NULLs count as equal. -/
abbrev Key := Bool × (Col × Col)

/-- A predicate is opaque: an identifier (its text) and the columns it reads. It may also say that it implies an
equality of two of the columns it reads (`eq`): a filter `a.x = a.y` is such a predicate. The check uses that
equality with the join keys (rule 2), and the meaning of the predicate includes it (`holds` in `Soundness.lean`). -/
structure Pred where
  id : String
  reads : List Col
  eq : Option Key := none
deriving DecidableEq, Repr

/-- The equality a predicate carries, when it is one of two different columns that the predicate reads; any other
`eq` is ignored, by the check and by the meaning alike. -/
def Pred.key (p : Pred) : Option Key :=
  match p.eq with
  | some k =>
      if decide (k.2.1 ∈ p.reads) && decide (k.2.2 ∈ p.reads) && decide (k.2.1 ≠ k.2.2) then some k else none
  | none => none

inductive Side where
  | left
  | right
deriving DecidableEq, Repr

/-- Plans. `build` is a decision, and so is the order of every list. Maps, joins along a preserved
side and fences hand up what they add under a name of their own (`a`), like a scan; `op` stands for
the kind and the semantic attributes of the operator. In `pjoin`, `c` is the preserved side and `t`
the tested side. -/
inductive Plan where
  | scan (a : String) (t : String) (restr : List Pred)
  | filter (p : Pred) (c : Plan)
  | join (build : Side) (keys : List Key) (l r : Plan)
  | map (a : String) (op : String) (reads : List Col) (c : Plan)
  | pjoin (a : String) (op : String) (reads : List Col) (c t : Plan)
  | fence1 (a : String) (op : String) (c : Plan)
  | fence2 (a : String) (op : String) (c₁ c₂ : Plan)
deriving Repr

/-- What a region of movable operators is made of, besides its predicates: every operator that adds
a name to the rows. -/
inductive Leaf where
  | scan (a : String) (t : String)
  | map (a : String) (op : String) (reads : List Col)
  | pjoin (a : String) (op : String) (reads : List Col) (t : Plan)
  | fence1 (a : String) (op : String) (c : Plan)
  | fence2 (a : String) (op : String) (c₁ c₂ : Plan)
deriving Repr

def Leaf.name : Leaf → String
  | .scan a _ => a
  | .map a _ _ => a
  | .pjoin a _ _ _ => a
  | .fence1 a _ _ => a
  | .fence2 a _ _ _ => a

def Leaf.reads : Leaf → List Col
  | .map _ _ reads => reads
  | .pjoin _ _ reads _ => reads
  | _ => []

/-! ## What the check reads off a plan

All of these stop at a fence and at a tested side: they describe the region of movable operators at
the top of the plan. -/

def aliases : Plan → List String
  | .scan a _ _ => [a]
  | .filter _ c => aliases c
  | .join _ _ l r => aliases l ++ aliases r
  | .map a _ _ c => aliases c ++ [a]
  | .pjoin a _ _ c _ => aliases c ++ [a]
  | .fence1 a _ _ => [a]
  | .fence2 a _ _ _ => [a]

/-- The leaves of the region, every operator after the operators below it. -/
def leaves : Plan → List Leaf
  | .scan a t _ => [.scan a t]
  | .filter _ c => leaves c
  | .join _ _ l r => leaves l ++ leaves r
  | .map a op reads c => leaves c ++ [.map a op reads]
  | .pjoin a op reads c t => leaves c ++ [.pjoin a op reads t]
  | .fence1 a op c => [.fence1 a op c]
  | .fence2 a op c₁ c₂ => [.fence2 a op c₁ c₂]

def preds : Plan → List Pred
  | .scan _ _ restr => restr
  | .filter p c => p :: preds c
  | .join _ _ l r => preds l ++ preds r
  | .map _ _ _ c => preds c
  | .pjoin _ _ _ c _ => preds c
  | .fence1 _ _ _ => []
  | .fence2 _ _ _ _ => []

def keys : Plan → List Key
  | .scan _ _ _ => []
  | .filter _ c => keys c
  | .join _ ks l r => ks ++ (keys l ++ keys r)
  | .map _ _ _ c => keys c
  | .pjoin _ _ _ c _ => keys c
  | .fence1 _ _ _ => []
  | .fence2 _ _ _ _ => []

/-- The equalities that the predicates of the region imply. -/
def eqs (P : Plan) : List Key := (preds P).filterMap Pred.key

/-- Everything that ties two columns of a region together: the keys of its joins and the equalities of its
predicates. -/
def ties (P : Plan) : List Key := keys P ++ eqs P

def size : Plan → Nat
  | .scan _ _ _ => 1
  | .filter _ c => size c + 1
  | .join _ _ l r => size l + size r + 1
  | .map _ _ _ c => size c + 1
  | .pjoin _ _ _ c t => size c + size t + 1
  | .fence1 _ _ c => size c + 1
  | .fence2 _ _ c₁ c₂ => size c₁ + size c₂ + 1

/-- Rules 5 and 6 for a region: every column is read above the operator that produces it, each join
key comes from the operand of its side, and no name is produced twice. -/
def wf : Plan → Bool
  | .scan a _ restr => restr.all (fun p => p.reads.all (fun c => decide (c.1 = a)))
  | .filter p c => wf c && p.reads.all (fun col => decide (col.1 ∈ aliases c))
  | .join _ ks l r =>
      wf l && wf r && (aliases l).all (fun a => decide (a ∉ aliases r)) &&
        ks.all (fun k => decide (k.2.1.1 ∈ aliases l) && decide (k.2.2.1 ∈ aliases r))
  | .map a _ reads c =>
      wf c && reads.all (fun col => decide (col.1 ∈ aliases c)) && decide (a ∉ aliases c)
  | .pjoin a _ reads c _ =>
      wf c && reads.all (fun col => decide (col.1 ∈ aliases c)) && decide (a ∉ aliases c)
  | .fence1 _ _ _ => true
  | .fence2 _ _ _ _ => true

/-- One round of the closure of a set of columns under a list of equalities. -/
def step (E : List (Col × Col)) (S : List Col) : List Col :=
  S ++ E.filterMap (fun k => if k.1 ∈ S then some k.2 else if k.2 ∈ S then some k.1 else none)

/-- The columns that the equalities `E` tie to `c`: `step` applied `E.length` times (core's
`Nat.repeat`, which the compiler runs as a loop). -/
def reach (E : List (Col × Col)) (c : Col) : List Col := Nat.repeat (step E) E.length [c]

def connected (E : List (Col × Col)) (c d : Col) : Bool := decide (d ∈ reach E c)

/-- Every equality of one list follows from the other list, in both directions. -/
def keysEquiv (E₁ E₂ : List (Col × Col)) : Bool :=
  E₂.all (fun k => connected E₁ k.1 k.2) && E₁.all (fun k => connected E₂ k.1 k.2)

/-- The equalities with a given NULL flag. -/
def sel (b : Bool) (ks : List Key) : List (Col × Col) :=
  ks.filterMap (fun k => if k.1 = b then some k.2 else none)

/-- A leaf of the candidate against a leaf of the start plan: the same operator, over operands that
pass `rec` where it has fenced operands. -/
def leafOk (rec : Plan → Plan → Bool) : Leaf → Leaf → Bool
  | .scan a t, .scan a' t' => decide (a = a') && decide (t = t')
  | .map a op reads, .map a' op' reads' =>
      decide (a = a') && decide (op = op') && decide (reads = reads')
  | .pjoin a op reads t, .pjoin a' op' reads' t' =>
      decide (a = a') && decide (op = op') && decide (reads = reads') && rec t t'
  | .fence1 a op c, .fence1 a' op' c' => decide (a = a') && decide (op = op') && rec c c'
  | .fence2 a op c d, .fence2 a' op' c' d' =>
      decide (a = a') && decide (op = op') && rec c c' && rec d d'
  | _, _ => false

/-- Rules 1 and 4 for the leaves of a region: as many as in the start plan, and each of them one of
the start plan's. -/
def leavesOk (rec : Plan → Plan → Bool) (LS LC : List Leaf) : Bool :=
  decide (LS.length ≤ LC.length) && LC.all (fun lc => LS.any (fun ls => leafOk rec ls lc))

/-- The check with a bound on the nesting of fences it follows. -/
def checkN : Nat → Plan → Plan → Bool
  | 0, _, _ => false
  | n + 1, S, C =>
      wf S && wf C && decide ((preds C).Perm (preds S)) &&
        (keysEquiv (sel false (ties S)) (sel false (ties C)) &&
          keysEquiv (sel true (ties S)) (sel true (ties C))) &&
        leavesOk (checkN n) (leaves S) (leaves C)

/-- The check of a candidate `C` against a start plan `S`. -/
def check (S C : Plan) : Bool := checkN (size S + size C) S C

/-! ## The two engine rules

Not semantics. They exclude decision values for which the host engine (LingoDB fab813e) was seen to compute something
other than the operator's meaning, the values for which assumption A1 fails: one worker thread (lost hash-join
matches), and an index nested-loop join over an index that does not cover its keys. Nothing is proven about them; they
are here so that one function decides. The facts they read are written by the translator (proto/lean_gate.py). -/

/-- An index nested-loop join of a plan, as the engine rules read it. -/
structure IndexJoin where
  /-- its kind, index, table, key pairs, build side and probed scans: equal keys, the same join -/
  key : String
  inner : Bool
  /-- its left operand is a scan of the index's table -/
  probesScanOfTable : Bool
  /-- that scan has a pushed-down restriction, which an index lookup drops -/
  pushdown : Bool
  /-- the operators that read that scan -/
  readers : Nat
  /-- the key columns of the index as the plan's catalog declares them; [] when it declares none -/
  declared : List String
  /-- the scan's columns its left keys name; none when a key is not a column of the scan -/
  keyCols : Option (List String)
  /-- its predicate reads a column of that scan that is not an index key -/
  extraReads : Bool
deriving Repr

/-- What the engine rules read of a plan: its worker threads (none: not written) and its index joins. -/
structure Engine where
  workers : Option Nat
  joins : List IndexJoin
deriving Repr

/-- An index join the declared indexes allow. -/
def ixAllowed (j : IndexJoin) : Bool :=
  j.inner && j.probesScanOfTable && !j.pushdown && j.readers == 1 && !j.extraReads && !j.declared.isEmpty &&
    match j.keyCols with
    | some k => k.isPerm j.declared
    | none => false

/-- Rule 9: every index join of the candidate is one of the start plan's (as many times as there), or allowed. -/
def ixOk : List String → List IndexJoin → Bool
  | _, [] => true
  | avail, j :: js => if avail.contains j.key then ixOk (avail.erase j.key) js else ixAllowed j && ixOk avail js

/-- Rules 8 and 9 for a candidate with engine facts `C` against a start plan with engine facts `S`. -/
def engineOk (S C : Engine) : Bool :=
  (match C.workers with
   | some w => decide (2 ≤ w)
   | none => true) && ixOk (S.joins.map (·.key)) C.joins

end Dbq
