import DbqCheck.Core

/-!
# The check against the classical reordering tables

The core search space of join ordering with non-inner joins (Moerkotte, Fender, Eich: On the Correct and Complete
Enumeration of the Core Search Space, SIGMOD 2013) is spanned by commutativity and by three properties of pairs of
binary operators. The tables below were copied from Tables 7.6 and 7.7 of Moerkotte's Building Query Compilers (the
version of June 23, 2026, Sections 7.7.3 and 7.15, which present that material; the SIGMOD article itself was not at
hand):

    assoc(a, b):     (e1 a12 e2) b23 e3  =  e1 a12 (e2 b23 e3)
    l-asscom(a, b):  (e1 a12 e2) b13 e3  =  (e1 b13 e3) a12 e2
    r-asscom(a, b):  e1 a13 (e2 b23 e3)  =  e2 b23 (e1 a13 e3)

where the subscript of an operator names the two operands its predicate reads. For the cross product, the inner join,
the semijoin, the antijoin and the left outer join, this file writes both sides of each of the 75 instances as plans
of the model and asks `check` whether it accepts the right side against the left. The verdicts are compared with the
tables (`audit`): the check accepts every instance the tables give as valid without a condition, and no other. The one
instance of these operators that is valid under a condition on a predicate (assoc of two left outer joins, valid if
the second predicate rejects NULLs) is refused: the check reads no meaning into a predicate.

A semijoin, an antijoin and a left outer join are joins along a preserved side (`pjoin`): the left operand is
preserved, the right one tested. After a left outer join the columns of its right operand are read under the name of
the join; after a semijoin or an antijoin they cannot be read at all, and a side of an instance that would read them
is not a plan (`none`), which counts as not accepted. Of the 36 instances that are not accepted, 20 have such a side
and 16 are two plans that the check refuses (`refusedHow`).
-/

namespace Dbq.Classic

inductive Op where
  | cross | inner | semi | anti | louter
deriving DecidableEq, Repr

def Op.all : List Op := [.cross, .inner, .semi, .anti, .louter]

def Op.text : Op → String
  | .cross => "cross" | .inner => "join" | .semi => "semi" | .anti => "anti" | .louter => "left outer"

/-- A plan with, for each of the relations e1, e2, e3 it holds, the name under which its columns are read from above
(`none`: they cannot be read). -/
structure Built where
  plan : Plan
  vis : Nat → Option String

def rel (i : Nat) : Built :=
  { plan := .scan s!"e{i}" s!"E{i}" [], vis := fun x => if x = i then some s!"e{i}" else none }

/-- Under which name relation `i` is read: in the left operand, or in the right one. -/
def side (L R : Built) (i : Nat) : Option (Bool × String) :=
  match L.vis i, R.vis i with
  | some a, _ => some (false, a)
  | none, some a => some (true, a)
  | none, none => none

/-- `L op R` with a predicate over relations `i` and `j` (their columns `c{i}{j}`); `name`: the name of the join if it
is one along a preserved side. `none`: the predicate reads a relation that is not visible, or both of its relations
on one side. -/
def apply (op : Op) (name : String) (i j : Nat) (L R : Built) : Option Built :=
  let col (rel : Nat) (a : String) : Col := (a, if a = s!"e{rel}" then s!"c{i}{j}" else s!"e{rel}.c{i}{j}")
  match op with
  | .cross => some { plan := .join .left [] L.plan R.plan, vis := fun x => (L.vis x).or (R.vis x) }
  | .inner =>
      match side L R i, side L R j with
      | some (false, a), some (true, b) =>
          some { plan := .join .left [(false, (col i a, col j b))] L.plan R.plan, vis := fun x => (L.vis x).or (R.vis x) }
      | some (true, a), some (false, b) =>
          some { plan := .join .left [(false, (col j b, col i a))] L.plan R.plan, vis := fun x => (L.vis x).or (R.vis x) }
      | _, _ => none
  | _ =>
      -- the preserved side holds one relation of the predicate, the tested side the other
      let go (p t : Nat) : Option Built :=
        match L.vis p, R.vis t with
        | some a, some _ =>
            some { plan := .pjoin name s!"{op.text} on p{i}{j}" [col p a] L.plan R.plan,
                   vis := fun x => (L.vis x).or (if op = .louter then (R.vis x).map (fun _ => name) else none) }
        | _, _ => none
      (go i j).or (go j i)

def e (i : Nat) : Option Built := some (rel i)

def bind2 (f : Built → Built → Option Built) (x y : Option Built) : Option Built :=
  x.bind fun a => y.bind fun b => f a b

/-- Both sides of the three properties for the pair `(a, b)`; the operator `a` is named "A", `b` is named "B". -/
def assocSides (a b : Op) : Option Built × Option Built :=
  (bind2 (apply b "B" 2 3) (bind2 (apply a "A" 1 2) (e 1) (e 2)) (e 3),
   bind2 (apply a "A" 1 2) (e 1) (bind2 (apply b "B" 2 3) (e 2) (e 3)))

def lAsscomSides (a b : Op) : Option Built × Option Built :=
  (bind2 (apply b "B" 1 3) (bind2 (apply a "A" 1 2) (e 1) (e 2)) (e 3),
   bind2 (apply a "A" 1 2) (bind2 (apply b "B" 1 3) (e 1) (e 3)) (e 2))

def rAsscomSides (a b : Op) : Option Built × Option Built :=
  (bind2 (apply a "A" 1 3) (e 1) (bind2 (apply b "B" 2 3) (e 2) (e 3)),
   bind2 (apply b "B" 2 3) (e 2) (bind2 (apply a "A" 1 3) (e 1) (e 3)))

/-- The check accepts the right side against the left one, and the left one against the right one. -/
def accepted (sides : Option Built × Option Built) : Bool :=
  match sides with
  | (some l, some r) => check l.plan r.plan && check r.plan l.plan
  | _ => false

/-- One direction accepted and the other not: never the case below. -/
def lopsided (sides : Option Built × Option Built) : Bool :=
  match sides with
  | (some l, some r) => check l.plan r.plan != check r.plan l.plan
  | _ => false

/-! ## The tables, restricted to the five operators (rows: `a`, columns: `b`; order cross, join, semi, anti, left
outer). `some true`: valid; `some false`: not valid; `none`: valid under a condition on a predicate. -/

def y : Option Bool := some true
def n : Option Bool := some false
def c : Option Bool := none

def assocTable : List (List (Option Bool)) :=
  [[y, y, y, y, y],
   [y, y, y, y, y],
   [n, n, n, n, n],
   [n, n, n, n, n],
   [n, n, n, n, c]]

def lAsscomTable : List (List (Option Bool)) :=
  [[y, y, y, y, y],
   [y, y, y, y, y],
   [y, y, y, y, y],
   [y, y, y, y, y],
   [y, y, y, y, y]]

def rAsscomTable : List (List (Option Bool)) :=
  [[y, y, n, n, n],
   [y, y, n, n, n],
   [n, n, n, n, n],
   [n, n, n, n, n],
   [n, n, n, n, n]]

def verdicts (sides : Op → Op → Option Built × Option Built) : List (List Bool) :=
  Op.all.map fun a => Op.all.map fun b => accepted (sides a b)

/-- The check agrees with a table: it accepts exactly the instances that are valid without a condition. -/
def agrees (table : List (List (Option Bool))) (v : List (List Bool)) : Bool :=
  v == table.map (·.map (· == some true))

def count (p : Option Bool → Bool) (table : List (List (Option Bool))) : Nat :=
  (table.map (fun row => (row.filter p).length)).foldl (· + ·) 0

/-- (instances, valid in the tables, accepted by the check, valid under a condition, of which accepted) -/
def audit : Nat × Nat × Nat × Nat × Nat :=
  let tables := [assocTable, lAsscomTable, rAsscomTable]
  let vs := [verdicts assocSides, verdicts lAsscomSides, verdicts rAsscomSides]
  let acc := (vs.map (fun v => (v.map (fun row => (row.filter id).length)).foldl (· + ·) 0)).foldl (· + ·) 0
  let condAcc := ((tables.zip vs).map (fun (t, v) =>
    ((t.zip v).map (fun (tr, vr) => ((tr.zip vr).filter (fun (x, b) => x == none && b)).length)).foldl (· + ·) 0)).foldl
      (· + ·) 0
  ((tables.map (fun t => (t.map List.length).foldl (· + ·) 0)).foldl (· + ·) 0,
   (tables.map (count (· == some true))).foldl (· + ·) 0, acc,
   (tables.map (count (· == none))).foldl (· + ·) 0, condAcc)

#eval verdicts assocSides
#eval verdicts lAsscomSides
#eval verdicts rAsscomSides
#eval audit                                              -- (75, 39, 39, 1, 0)

#guard agrees assocTable (verdicts assocSides)
#guard agrees lAsscomTable (verdicts lAsscomSides)
#guard agrees rAsscomTable (verdicts rAsscomSides)
#guard audit == (75, 39, 39, 1, 0)
#guard (Op.all.all fun a => Op.all.all fun b =>
  !lopsided (assocSides a b) && !lopsided (lAsscomSides a b) && !lopsided (rAsscomSides a b))

/-- Commutativity: of the five operators only the cross product and the inner join commute, and the check accepts
exactly these two with their operands exchanged. -/
def commSides (a : Op) : Option Built × Option Built :=
  (bind2 (apply a "A" 1 2) (e 1) (e 2), bind2 (apply a "A" 1 2) (e 2) (e 1))

#eval Op.all.map fun a => accepted (commSides a)         -- [true, true, false, false, false]
#guard (Op.all.map fun a => accepted (commSides a)) == [true, true, false, false, false]

end Dbq.Classic

namespace Dbq.Classic

/-- Of the instances the check does not accept: (a side that is no plan of the model, two plans that are refused). -/
def refusedHow : Nat × Nat :=
  let all := Op.all.flatMap fun a => Op.all.flatMap fun b => [assocSides a b, lAsscomSides a b, rAsscomSides a b]
  let notAcc := all.filter (fun s => !accepted s)
  ((notAcc.filter (fun s => s.1.isNone || s.2.isNone)).length, (notAcc.filter (fun s => s.1.isSome && s.2.isSome)).length)

#eval refusedHow                                         -- (20, 16)
#guard refusedHow == (20, 16)
#guard refusedHow.1 + refusedHow.2 == 36

end Dbq.Classic
