import Mathlib.Data.Multiset.Bind
import Mathlib.Data.Multiset.Filter
import Mathlib.Logic.Function.Iterate

/-!
# A checked plan edit returns the same bag

A plan is built from

* scans, with the restrictions pushed into them;
* filters and inner joins (a join without keys is a cross product);
* maps, which add computed columns to every row;
* joins along a *preserved side* (semi, anti, mark, single and left outer joins): for every row of
  the preserved operand they return that row extended in zero or more ways, and the extensions
  depend on the row and on the bag of the other, *tested* operand;
* *fences*: operators with one or two operands whose result is some function of the bags of their
  operands (an aggregation, a sort, a limit, a projection, a full outer join).

A plan denotes a bag (`Multiset`) of rows. `check S C` is an executable function over the syntax of
two plans, and `check_sound` says that a candidate `C` accepted against a start plan `S` denotes the
same bag as `S`: on every database, and under every interpretation of predicates, key equality,
maps, joins and fences.

What may differ between two plans that pass:

* the join tree: association and commutation of inner joins, the place of filters and maps, and the
  place of all of these relative to a join along its preserved side;
* the build side of a join (an attribute the meaning does not read: the assumption that every decision value is implemented correctly);
* the order of a scan's restrictions, of a chain of filters and of the keys of a join;
* which key equalities are written, as long as they generate the same classes of columns.

Nothing moves across a fence or into the tested side of a join: such operands of `C` must pass the
check against the operands of the operator of `S` with the same name, and that is the induction of
the proof.

The rules of the check (docs/DESIGN.md), as modelled here:

1. the same operators: the same scans, maps, joins along a preserved side and fences (`leavesOk`),
   and the same predicates (`preds`);
2. the key equalities generate the same classes of columns (`keysEquiv`), in every region;
3. every result is used: by construction, a plan is a tree;
4. below a fence and below a tested side, the operators of the start plan: the recursion of `checkN`;
5. every column an operator reads is produced below it, each join key by the operand of its side (`wf`);
6. a column has one definition: no name is produced twice in a region (`wf`);
7. keys that treat two NULLs as equal are kept apart from those that do not (the flag of a key).

Nothing is assumed about a predicate, a map or a join along a preserved side beyond that it is a
function of the columns it says it reads (and, for the join, of the bag of its tested side); nothing
about key equality beyond symmetry and transitivity (SQL's `=` is not reflexive: NULL = NULL does not
hold); nothing about a fence beyond that its result is a function of the bags of its operands.

Not modelled: the order of rows (a sort is a fence here and its result a bag), the two rules about
the host engine (worker threads, declared indexes), and the correspondence between this syntax and
the engine's operators, which is the lift's.
-/

namespace Dbq

/-! ## Plans -/

/-- A column: the name of the operator that produces it (a scan's name), and its name there. -/
abbrev Col := String × String

/-- A predicate is opaque: an identifier (its text) and the columns it reads. -/
structure Pred where
  id : String
  reads : List Col
deriving DecidableEq, Repr

/-- A key equality of an inner join; the flag says whether two NULLs count as equal. -/
abbrev Key := Bool × (Col × Col)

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

/-! ## Meaning -/

/-- A row of a table: a value for every column name. -/
abbrev Row (Val : Type) := String → Val

/-- A row of an intermediate result: for every name produced so far, the row it contributes. -/
abbrev Asg (Val : Type) := String → Option (Row Val)

/-- How the opaque parts of a plan are evaluated. All of it is arbitrary, up to the two laws of key
equality. -/
structure Interp (Val : Type) where
  pred : String → List (Option Val) → Bool
  keq : Bool → Option Val → Option Val → Bool
  keq_symm : ∀ b x y, keq b x y = true → keq b y x = true
  keq_trans : ∀ b x y z, keq b x y = true → keq b y z = true → keq b x z = true
  /-- a map: the columns it adds, from the values it reads -/
  ext1 : String → List (Option Val) → Multiset (Row Val)
  /-- a join along its preserved side: what a row is extended by, from the values it reads of that
  row and the bag of the tested side -/
  ext2 : String → List (Option Val) → Multiset (Asg Val) → Multiset (Row Val)
  op1 : String → Multiset (Asg Val) → Multiset (Row Val)
  op2 : String → Multiset (Asg Val) → Multiset (Asg Val) → Multiset (Row Val)

variable {Val : Type}

def val (ρ : Asg Val) (c : Col) : Option Val := (ρ c.1).map (fun row => row c.2)

def single (a : String) (row : Row Val) : Asg Val := fun a' => if a' = a then some row else none

def emptyAsg : Asg Val := fun _ => none

def merge (ρ₁ ρ₂ : Asg Val) : Asg Val := fun a =>
  match ρ₁ a with
  | some r => some r
  | none => ρ₂ a

def holds (I : Interp Val) (p : Pred) (ρ : Asg Val) : Bool := I.pred p.id (p.reads.map (val ρ))

def keyHolds (I : Interp Val) (k : Key) (ρ : Asg Val) : Bool := I.keq k.1 (val ρ k.2.1) (val ρ k.2.2)

/-- All predicates of `ps` and all key equalities of `ks` hold on `ρ`. -/
def allHold (I : Interp Val) (ps : List Pred) (ks : List Key) (ρ : Asg Val) : Bool :=
  ps.all (fun p => holds I p ρ) && ks.all (fun k => keyHolds I k ρ)

/-- An operator that adds a name to every row: from the values the row has in `reads`, the bag of
rows the name may take. A scan and a fence read nothing. -/
structure Item (Val : Type) where
  name : String
  reads : List Col
  g : List (Option Val) → Multiset (Row Val)

/-- Every row of `X`, extended in every way the item allows. -/
def applyItem (x : Item Val) (X : Multiset (Asg Val)) : Multiset (Asg Val) :=
  X.bind fun ρ => (x.g (x.reads.map (val ρ))).map (fun e => merge ρ (single x.name e))

/-- The bag a plan returns on a database. The build side is not read. -/
def denote (I : Interp Val) (db : String → Multiset (Row Val)) : Plan → Multiset (Asg Val)
  | .scan a t restr => ((db t).map (single a)).filter (fun ρ => allHold I restr [] ρ = true)
  | .filter p c => (denote I db c).filter (fun ρ => holds I p ρ = true)
  | .join _ ks l r =>
      ((denote I db l).bind fun ρl => (denote I db r).map (merge ρl)).filter
        (fun ρ => allHold I [] ks ρ = true)
  | .map a op reads c => applyItem ⟨a, reads, I.ext1 op⟩ (denote I db c)
  | .pjoin a op reads c t =>
      applyItem ⟨a, reads, fun vs => I.ext2 op vs (denote I db t)⟩ (denote I db c)
  | .fence1 a op c => (I.op1 op (denote I db c)).map (single a)
  | .fence2 a op c₁ c₂ => (I.op2 op (denote I db c₁) (denote I db c₂)).map (single a)

/-- What a leaf of a region means. -/
def Leaf.item (I : Interp Val) (db : String → Multiset (Row Val)) : Leaf → Item Val
  | .scan a t => ⟨a, [], fun _ => db t⟩
  | .map a op reads => ⟨a, reads, I.ext1 op⟩
  | .pjoin a op reads t => ⟨a, reads, fun vs => I.ext2 op vs (denote I db t)⟩
  | .fence1 a op c => ⟨a, [], fun _ => I.op1 op (denote I db c)⟩
  | .fence2 a op c₁ c₂ => ⟨a, [], fun _ => I.op2 op (denote I db c₁) (denote I db c₂)⟩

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

/-- The columns that the equalities `E` tie to `c`. -/
def reach (E : List (Col × Col)) (c : Col) : List Col := (step E)^[E.length] [c]

def connected (E : List (Col × Col)) (c d : Col) : Bool := decide (d ∈ reach E c)

/-- Every equality of one list follows from the other list, in both directions. -/
def keysEquiv (E₁ E₂ : List (Col × Col)) : Bool :=
  E₂.all (fun k => connected E₁ k.1 k.2) && E₁.all (fun k => connected E₂ k.1 k.2)

/-- The key equalities with a given NULL flag. -/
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
        (keysEquiv (sel false (keys S)) (sel false (keys C)) &&
          keysEquiv (sel true (keys S)) (sel true (keys C))) &&
        leavesOk (checkN n) (leaves S) (leaves C)

/-- The check of a candidate `C` against a start plan `S`. -/
def check (S C : Plan) : Bool := checkN (size S + size C) S C

/-! ## Rows -/

theorem merge_assoc (ρ₁ ρ₂ ρ₃ : Asg Val) : merge (merge ρ₁ ρ₂) ρ₃ = merge ρ₁ (merge ρ₂ ρ₃) := by
  funext a
  cases h : ρ₁ a <;> simp [merge, h]

theorem empty_merge (ρ : Asg Val) : merge emptyAsg ρ = ρ := by
  funext a
  simp [merge, emptyAsg]

theorem merge_empty (ρ : Asg Val) : merge ρ emptyAsg = ρ := by
  funext a
  cases h : ρ a <;> simp [merge, emptyAsg, h]

theorem merge_single_swap {a b : String} (hab : a ≠ b) (ρ : Asg Val) (e f : Row Val) :
    merge (merge ρ (single a e)) (single b f) = merge (merge ρ (single b f)) (single a e) := by
  funext x
  cases hρ : ρ x with
  | some r => simp [merge, hρ]
  | none =>
    by_cases hxa : x = a
    · subst hxa
      simp [merge, hρ, single, hab]
    · by_cases hxb : x = b
      · subst hxb
        simp [merge, hρ, single, hxa]
      · simp [merge, hρ, single, hxa, hxb]

theorem merge_single_apply (ρ : Asg Val) (a : String) (e : Row Val) {x : String} (h : x ≠ a) :
    merge ρ (single a e) x = ρ x := by
  cases hρ : ρ x <;> simp [merge, hρ, single, h]

theorem val_congr {ρ ρ' : Asg Val} {c : Col} (h : ρ c.1 = ρ' c.1) : val ρ c = val ρ' c := by
  simp [val, h]

/-! ## Items: extending rows, and why the order of independent extensions does not matter -/

/-- The items of a list applied one after the other. -/
def evalItems : List (Item Val) → Multiset (Asg Val) → Multiset (Asg Val)
  | [], X => X
  | x :: L, X => evalItems L (applyItem x X)

theorem evalItems_append (L₁ L₂ : List (Item Val)) (X : Multiset (Asg Val)) :
    evalItems (L₁ ++ L₂) X = evalItems L₂ (evalItems L₁ X) := by
  induction L₁ generalizing X with
  | nil => rfl
  | cons x L ih => simp [evalItems, ih]

theorem applyItem_none (x : Item Val) (X : Multiset (Asg Val)) (a : String) (ha : a ≠ x.name)
    (hX : ∀ ρ ∈ X, ρ a = none) : ∀ ρ ∈ applyItem x X, ρ a = none := by
  intro ρ hρ
  simp only [applyItem, Multiset.mem_bind, Multiset.mem_map] at hρ
  obtain ⟨ρ₀, hρ₀, e, _, rfl⟩ := hρ
  rw [merge_single_apply ρ₀ x.name e ha]
  exact hX ρ₀ hρ₀

/-- A row carries nothing under a name that no item produced. -/
theorem evalItems_none : ∀ (L : List (Item Val)) (X : Multiset (Asg Val)) (a : String),
    a ∉ L.map Item.name → (∀ ρ ∈ X, ρ a = none) → ∀ ρ ∈ evalItems L X, ρ a = none := by
  intro L
  induction L with
  | nil => intro X a _ hX ρ hρ; exact hX ρ hρ
  | cons x L ih =>
    intro X a ha hX
    simp only [List.map_cons, List.mem_cons, not_or] at ha
    exact ih (applyItem x X) a ha.2 (applyItem_none x X a ha.1 hX)

/-- Two items that do not read each other can be applied in either order. -/
theorem applyItem_comm (x y : Item Val) (X : Multiset (Asg Val)) (hxy : x.name ≠ y.name)
    (hx : ∀ c ∈ x.reads, c.1 ≠ y.name) (hy : ∀ c ∈ y.reads, c.1 ≠ x.name) :
    applyItem y (applyItem x X) = applyItem x (applyItem y X) := by
  have h1 : ∀ (ρ : Asg Val) (e : Row Val),
      y.reads.map (val (merge ρ (single x.name e))) = y.reads.map (val ρ) := fun ρ e =>
    List.map_congr_left (fun c hc => val_congr (merge_single_apply ρ x.name e (hy c hc)))
  have h2 : ∀ (ρ : Asg Val) (f : Row Val),
      x.reads.map (val (merge ρ (single y.name f))) = x.reads.map (val ρ) := fun ρ f =>
    List.map_congr_left (fun c hc => val_congr (merge_single_apply ρ y.name f (hx c hc)))
  simp only [applyItem, Multiset.bind_assoc, Multiset.bind_map, h1, h2]
  refine Multiset.bind_congr (fun ρ _ => ?_)
  rw [Multiset.bind_map_comm]
  refine Multiset.bind_congr (fun f _ => Multiset.map_congr rfl (fun e _ => ?_))
  exact merge_single_swap hxy ρ e f

/-- An item that reads none of the items before it, and is read by none of them, can come first. -/
theorem evalItems_move (x : Item Val) :
    ∀ (u v : List (Item Val)) (X : Multiset (Asg Val)),
      (∀ y ∈ u, x.name ≠ y.name ∧ (∀ c ∈ x.reads, c.1 ≠ y.name) ∧
        (∀ c ∈ y.reads, c.1 ≠ x.name)) →
      evalItems (u ++ x :: v) X = evalItems (x :: (u ++ v)) X := by
  intro u
  induction u with
  | nil => intro v X _; rfl
  | cons y u ih =>
    intro v X h
    have hy := h y (by simp)
    have hu : ∀ z ∈ u, x.name ≠ z.name ∧ (∀ c ∈ x.reads, c.1 ≠ z.name) ∧
        (∀ c ∈ z.reads, c.1 ≠ x.name) := fun z hz => h z (by simp [hz])
    simp only [List.cons_append, evalItems]
    rw [ih v (applyItem y X) hu]
    simp only [evalItems]
    rw [applyItem_comm x y X hy.1 hy.2.1 hy.2.2]

/-- Every item reads only names that are in `A` or produced by an item before it. -/
def Scoped : List String → List (Item Val) → Prop
  | _, [] => True
  | A, x :: L => (∀ c ∈ x.reads, c.1 ∈ A) ∧ Scoped (x.name :: A) L

theorem Scoped.mono : ∀ (L : List (Item Val)) (A A' : List String),
    (∀ a ∈ A, a ∈ A') → Scoped A L → Scoped A' L := by
  intro L
  induction L with
  | nil => intro _ _ _ _; trivial
  | cons x L ih =>
    intro A A' hA h
    refine ⟨fun c hc => hA _ (h.1 c hc), ih (x.name :: A) (x.name :: A') ?_ h.2⟩
    intro a ha
    simp only [List.mem_cons] at ha ⊢
    exact ha.imp id (hA a)

theorem Scoped.append : ∀ (L₁ L₂ : List (Item Val)) (A : List String),
    Scoped A L₁ → Scoped A L₂ → Scoped A (L₁ ++ L₂) := by
  intro L₁
  induction L₁ with
  | nil => intro _ _ _ h; exact h
  | cons x L ih =>
    intro L₂ A h₁ h₂
    exact ⟨h₁.1, ih L₂ _ h₁.2 (Scoped.mono L₂ A _ (fun a ha => List.mem_cons_of_mem _ ha) h₂)⟩

theorem Scoped.snoc : ∀ (L : List (Item Val)) (x : Item Val) (A : List String),
    Scoped A L → (∀ c ∈ x.reads, c.1 ∈ L.map Item.name ∨ c.1 ∈ A) → Scoped A (L ++ [x]) := by
  intro L
  induction L with
  | nil =>
    intro x A _ h
    exact ⟨fun c hc => (h c hc).resolve_left (by simp), trivial⟩
  | cons y L ih =>
    intro x A h hx
    refine ⟨h.1, ih x _ h.2 (fun c hc => ?_)⟩
    rcases hx c hc with h' | h'
    · simp only [List.map_cons, List.mem_cons] at h'
      rcases h' with h' | h'
      · exact Or.inr (by simp [h'])
      · exact Or.inl h'
    · exact Or.inr (List.mem_cons_of_mem _ h')

theorem Scoped.reads_mem : ∀ (u w : List (Item Val)) (A : List String), Scoped A (u ++ w) →
    ∀ y ∈ u, ∀ c ∈ y.reads, c.1 ∈ A ∨ c.1 ∈ u.map Item.name := by
  intro u
  induction u with
  | nil => intro _ _ _ y hy; simp at hy
  | cons z u ih =>
    intro w A h y hy c hc
    simp only [List.mem_cons] at hy
    rcases hy with rfl | hy
    · exact Or.inl (h.1 c hc)
    · rcases ih w _ h.2 y hy c hc with h' | h'
      · simp only [List.mem_cons] at h'
        rcases h' with h' | h'
        · exact Or.inr (by simp [h'])
        · exact Or.inl h'
      · exact Or.inr (by simp [h'])

theorem Scoped.remove_middle : ∀ (u v : List (Item Val)) (x : Item Val) (A : List String),
    Scoped A (u ++ x :: v) → Scoped (x.name :: A) (u ++ v) := by
  intro u
  induction u with
  | nil => intro v x A h; exact h.2
  | cons y u ih =>
    intro v x A h
    refine ⟨fun c hc => List.mem_cons_of_mem _ (h.1 c hc), ?_⟩
    refine Scoped.mono _ _ _ ?_ (ih v x _ h.2)
    intro a ha
    simp only [List.mem_cons] at ha ⊢
    tauto

/-- Two orders of the same items, each of which reads only what comes before it, extend rows in the
same way. -/
theorem evalItems_perm : ∀ (L₁ L₂ : List (Item Val)) (A : List String) (X : Multiset (Asg Val)),
    L₁.Perm L₂ → Scoped A L₁ → Scoped A L₂ → (L₁.map Item.name).Nodup → (∀ x ∈ L₁, x.name ∉ A) →
    evalItems L₁ X = evalItems L₂ X := by
  intro L₁
  induction L₁ with
  | nil =>
    intro L₂ A X hp _ _ _ _
    rw [List.Perm.nil_eq hp]
  | cons x L ih =>
    intro L₂ A X hp h₁ h₂ nd hA
    have hx : x ∈ L₂ := hp.mem_iff.mp (by simp)
    obtain ⟨u, v, rfl⟩ := List.append_of_mem hx
    have hp' : L.Perm (u ++ v) := (hp.trans List.perm_middle).cons_inv
    simp only [List.map_cons, List.nodup_cons] at nd
    have hmem : ∀ y, y ∈ u → y ∈ L := fun y hy => hp'.mem_iff.mpr (by simp [hy])
    have hux : ∀ y ∈ u, x.name ≠ y.name := fun y hy heq =>
      nd.1 (heq ▸ List.mem_map_of_mem (hmem y hy))
    have hindep : ∀ y ∈ u, x.name ≠ y.name ∧ (∀ c ∈ x.reads, c.1 ≠ y.name) ∧
        (∀ c ∈ y.reads, c.1 ≠ x.name) := by
      intro y hy
      refine ⟨hux y hy, fun c hc heq => ?_, fun c hc heq => ?_⟩
      · exact hA y (by simp [hmem y hy]) (heq ▸ h₁.1 c hc)
      · rcases Scoped.reads_mem u (x :: v) A h₂ y hy c hc with h' | h'
        · exact hA x (by simp) (heq ▸ h')
        · obtain ⟨z, hz, hzx⟩ := List.mem_map.mp h'
          exact hux z hz (by rw [hzx, heq])
    rw [evalItems_move x u v X hindep]
    simp only [evalItems]
    refine ih (u ++ v) (x.name :: A) (applyItem x X) hp' h₁.2
      (Scoped.remove_middle u v x A h₂) nd.2 ?_
    intro y hy hmemA
    simp only [List.mem_cons] at hmemA
    rcases hmemA with h' | h'
    · exact nd.1 (h' ▸ List.mem_map_of_mem hy)
    · exact hA y (by simp [hy]) h'

/-- Rows that carry nothing the items read can be merged in before or after the items. -/
theorem evalItems_bind_merge : ∀ (L : List (Item Val)) (X Y : Multiset (Asg Val)),
    (∀ ρl ∈ X, ∀ x ∈ L, ∀ c ∈ x.reads, ρl c.1 = none) →
    evalItems L (X.bind fun ρl => Y.map (merge ρl)) =
      X.bind fun ρl => (evalItems L Y).map (merge ρl) := by
  intro L
  induction L with
  | nil => intro _ _ _; rfl
  | cons x L ih =>
    intro X Y h
    simp only [evalItems]
    have hstep : applyItem x (X.bind fun ρl => Y.map (merge ρl)) =
        X.bind fun ρl => (applyItem x Y).map (merge ρl) := by
      simp only [applyItem, Multiset.bind_assoc, Multiset.bind_map, Multiset.map_bind,
        Multiset.map_map, Function.comp_def]
      refine Multiset.bind_congr (fun ρl hρl => Multiset.bind_congr (fun ρ' _ => ?_))
      have hv : x.reads.map (val (merge ρl ρ')) = x.reads.map (val ρ') :=
        List.map_congr_left (fun c hc => val_congr (by simp [merge, h ρl hρl x (by simp) c hc]))
      rw [hv]
      exact Multiset.map_congr rfl (fun e _ => merge_assoc _ _ _)
    rw [hstep]
    exact ih X (applyItem x Y) (fun ρl hρl y hy c hc => h ρl hρl y (by simp [hy]) c hc)

/-- A condition that does not read what an item adds can be tested before or after the item. -/
theorem applyItem_filter (x : Item Val) (X : Multiset (Asg Val)) (Q : Asg Val → Bool)
    (h : ∀ ρ ∈ X, ∀ e, Q (merge ρ (single x.name e)) = Q ρ) :
    applyItem x (X.filter (fun ρ => Q ρ = true)) =
      (applyItem x X).filter (fun ρ => Q ρ = true) := by
  induction X using Multiset.induction_on with
  | empty => simp [applyItem]
  | cons ρ X ih =>
    have ih' := ih (fun ρ' hρ' => h ρ' (Multiset.mem_cons_of_mem hρ'))
    have hρ := h ρ (Multiset.mem_cons_self ρ X)
    unfold applyItem at ih' ⊢
    rw [Multiset.cons_bind, Multiset.filter_add, ← ih']
    by_cases hq : Q ρ = true
    · rw [Multiset.filter_cons_of_pos (p := fun ρ => Q ρ = true) X hq, Multiset.cons_bind]
      congr 1
      symm
      rw [Multiset.filter_eq_self]
      intro ρ' hρ'
      obtain ⟨e, _, rfl⟩ := Multiset.mem_map.mp hρ'
      rw [hρ e]
      exact hq
    · rw [Multiset.filter_cons_of_neg (p := fun ρ => Q ρ = true) X hq]
      have : Multiset.filter (fun ρ => Q ρ = true)
          (Multiset.map (fun e => merge ρ (single x.name e)) (x.g (x.reads.map (val ρ)))) = 0 := by
        rw [Multiset.filter_eq_nil]
        intro ρ' hρ'
        obtain ⟨e, _, rfl⟩ := Multiset.mem_map.mp hρ'
        rw [hρ e]
        exact hq
      rw [this, zero_add]

/-! ## Predicates read what they say they read -/

theorem holds_congr (I : Interp Val) (p : Pred) {ρ ρ' : Asg Val}
    (h : ∀ c ∈ p.reads, ρ c.1 = ρ' c.1) : holds I p ρ = holds I p ρ' := by
  unfold holds
  congr 1
  exact List.map_congr_left (fun c hc => val_congr (h c hc))

theorem keyHolds_congr (I : Interp Val) (k : Key) {ρ ρ' : Asg Val}
    (h₁ : ρ k.2.1.1 = ρ' k.2.1.1) (h₂ : ρ k.2.2.1 = ρ' k.2.2.1) :
    keyHolds I k ρ = keyHolds I k ρ' := by
  simp [keyHolds, val_congr h₁, val_congr h₂]

theorem aliases_eq (P : Plan) : aliases P = (leaves P).map Leaf.name := by
  induction P with
  | scan a t restr => rfl
  | filter p c ih => simpa [aliases, leaves] using ih
  | join b ks l r ihl ihr => simp [aliases, leaves, ihl, ihr]
  | map a op reads c ih => simp [aliases, leaves, ih, Leaf.name]
  | pjoin a op reads c t ih _ => simp [aliases, leaves, ih, Leaf.name]
  | fence1 a op c _ => rfl
  | fence2 a op c₁ c₂ _ _ => rfl

theorem Leaf.item_alias (I : Interp Val) (db : String → Multiset (Row Val)) (l : Leaf) :
    (l.item I db).name = l.name := by
  cases l <;> rfl

theorem items_alias (I : Interp Val) (db : String → Multiset (Row Val)) (L : List Leaf) :
    (L.map (Leaf.item I db)).map Item.name = L.map Leaf.name := by
  simp [List.map_map, Function.comp_def, Leaf.item_alias]

theorem wf_nodup : ∀ P : Plan, wf P = true → (aliases P).Nodup := by
  intro P
  induction P with
  | scan a t restr => intro _; simp [aliases]
  | filter p c ih =>
    intro h
    simp only [wf, Bool.and_eq_true] at h
    exact ih h.1
  | join b ks l r ihl ihr =>
    intro h
    simp only [wf, Bool.and_eq_true, List.all_eq_true, decide_eq_true_eq] at h
    obtain ⟨⟨⟨hl, hr⟩, hd⟩, _⟩ := h
    simp only [aliases]
    exact List.nodup_append.mpr ⟨ihl hl, ihr hr, fun a ha b hb hab => hd a ha (hab ▸ hb)⟩
  | map a op reads c ih =>
    intro h
    simp only [wf, Bool.and_eq_true, decide_eq_true_eq] at h
    simp only [aliases]
    refine List.nodup_append.mpr ⟨ih h.1.1, by simp, fun x hx y hy hxy => ?_⟩
    simp only [List.mem_singleton] at hy
    exact h.2 (hy ▸ hxy ▸ hx)
  | pjoin a op reads c t ih _ =>
    intro h
    simp only [wf, Bool.and_eq_true, decide_eq_true_eq] at h
    simp only [aliases]
    refine List.nodup_append.mpr ⟨ih h.1.1, by simp, fun x hx y hy hxy => ?_⟩
    simp only [List.mem_singleton] at hy
    exact h.2 (hy ▸ hxy ▸ hx)
  | fence1 a op c _ => intro _; simp [aliases]
  | fence2 a op c₁ c₂ _ _ => intro _; simp [aliases]

theorem preds_scoped : ∀ P : Plan, wf P = true → ∀ p ∈ preds P, ∀ c ∈ p.reads, c.1 ∈ aliases P := by
  intro P
  induction P with
  | scan a t restr =>
    intro h p hp c hc
    simp only [wf, List.all_eq_true, decide_eq_true_eq] at h
    simp [aliases, h p hp c hc]
  | filter q c ih =>
    intro h p hp col hcol
    simp only [wf, Bool.and_eq_true, List.all_eq_true, decide_eq_true_eq] at h
    simp only [preds, List.mem_cons] at hp
    rcases hp with rfl | hp
    · exact h.2 col hcol
    · exact ih h.1 p hp col hcol
  | join b ks l r ihl ihr =>
    intro h p hp c hc
    simp only [wf, Bool.and_eq_true, List.all_eq_true, decide_eq_true_eq] at h
    obtain ⟨⟨⟨hl, hr⟩, _⟩, _⟩ := h
    simp only [preds, List.mem_append] at hp
    simp only [aliases, List.mem_append]
    rcases hp with hp | hp
    · exact Or.inl (ihl hl p hp c hc)
    · exact Or.inr (ihr hr p hp c hc)
  | map a op reads c ih =>
    intro h p hp col hcol
    simp only [wf, Bool.and_eq_true] at h
    simp only [aliases, List.mem_append]
    exact Or.inl (ih h.1.1 p hp col hcol)
  | pjoin a op reads c t ih _ =>
    intro h p hp col hcol
    simp only [wf, Bool.and_eq_true] at h
    simp only [aliases, List.mem_append]
    exact Or.inl (ih h.1.1 p hp col hcol)
  | fence1 a op c _ => intro _ p hp; simp [preds] at hp
  | fence2 a op c₁ c₂ _ _ => intro _ p hp; simp [preds] at hp

theorem keys_scoped : ∀ P : Plan, wf P = true →
    ∀ k ∈ keys P, k.2.1.1 ∈ aliases P ∧ k.2.2.1 ∈ aliases P ∧ k.2.1 ≠ k.2.2 := by
  intro P
  induction P with
  | scan a t restr => intro _ k hk; simp [keys] at hk
  | filter q c ih =>
    intro h k hk
    simp only [wf, Bool.and_eq_true] at h
    exact ih h.1 k hk
  | join b ks l r ihl ihr =>
    intro h k hk
    simp only [wf, Bool.and_eq_true, List.all_eq_true, decide_eq_true_eq] at h
    obtain ⟨⟨⟨hl, hr⟩, hd⟩, hks⟩ := h
    simp only [keys, List.mem_append] at hk
    simp only [aliases, List.mem_append]
    rcases hk with hk | hk | hk
    · obtain ⟨h1, h2⟩ := hks k hk
      refine ⟨Or.inl h1, Or.inr h2, fun heq => hd _ h1 ?_⟩
      rw [heq]
      exact h2
    · obtain ⟨h1, h2, h3⟩ := ihl hl k hk
      exact ⟨Or.inl h1, Or.inl h2, h3⟩
    · obtain ⟨h1, h2, h3⟩ := ihr hr k hk
      exact ⟨Or.inr h1, Or.inr h2, h3⟩
  | map a op reads c ih =>
    intro h k hk
    simp only [wf, Bool.and_eq_true] at h
    simp only [aliases, List.mem_append]
    obtain ⟨h1, h2, h3⟩ := ih h.1.1 k hk
    exact ⟨Or.inl h1, Or.inl h2, h3⟩
  | pjoin a op reads c t ih _ =>
    intro h k hk
    simp only [wf, Bool.and_eq_true] at h
    simp only [aliases, List.mem_append]
    obtain ⟨h1, h2, h3⟩ := ih h.1.1 k hk
    exact ⟨Or.inl h1, Or.inl h2, h3⟩
  | fence1 a op c _ => intro _ k hk; simp [keys] at hk
  | fence2 a op c₁ c₂ _ _ => intro _ k hk; simp [keys] at hk

/-- The leaves of a well-formed region, in the order of the plan, read only what is below them. -/
theorem wf_scoped (I : Interp Val) (db : String → Multiset (Row Val)) :
    ∀ P : Plan, wf P = true → Scoped [] ((leaves P).map (Leaf.item I db)) := by
  intro P
  induction P with
  | scan a t restr => intro _; exact ⟨by simp [Leaf.item], trivial⟩
  | filter p c ih =>
    intro h
    simp only [wf, Bool.and_eq_true] at h
    exact ih h.1
  | join b ks l r ihl ihr =>
    intro h
    simp only [wf, Bool.and_eq_true] at h
    simp only [leaves, List.map_append]
    exact Scoped.append _ _ _ (ihl h.1.1.1) (ihr h.1.1.2)
  | map a op reads c ih =>
    intro h
    simp only [wf, Bool.and_eq_true, List.all_eq_true, decide_eq_true_eq] at h
    simp only [leaves, List.map_append, List.map_cons, List.map_nil]
    refine Scoped.snoc _ _ _ (ih h.1.1) (fun col hcol => Or.inl ?_)
    rw [items_alias, ← aliases_eq]
    exact h.1.2 col hcol
  | pjoin a op reads c t ih _ =>
    intro h
    simp only [wf, Bool.and_eq_true, List.all_eq_true, decide_eq_true_eq] at h
    simp only [leaves, List.map_append, List.map_cons, List.map_nil]
    refine Scoped.snoc _ _ _ (ih h.1.1) (fun col hcol => Or.inl ?_)
    rw [items_alias, ← aliases_eq]
    exact h.1.2 col hcol
  | fence1 a op c _ => intro _; exact ⟨by simp [Leaf.item], trivial⟩
  | fence2 a op c₁ c₂ _ _ => intro _; exact ⟨by simp [Leaf.item], trivial⟩

theorem all_congr_mem {α : Type} (l : List α) (f g : α → Bool) (h : ∀ x ∈ l, f x = g x) :
    l.all f = l.all g := by
  induction l with
  | nil => rfl
  | cons a l ih =>
    simp only [List.all_cons]
    rw [h a (by simp), ih (fun x hx => h x (by simp [hx]))]

/-- The conditions of a well-formed region read only the rows of its own names. -/
theorem allHold_congr (I : Interp Val) (P : Plan) (hwf : wf P = true) {ρ ρ' : Asg Val}
    (h : ∀ a ∈ aliases P, ρ a = ρ' a) :
    allHold I (preds P) (keys P) ρ = allHold I (preds P) (keys P) ρ' := by
  unfold allHold
  congr 1
  · exact all_congr_mem _ _ _ (fun p hp =>
      holds_congr I p (fun c hc => h _ (preds_scoped P hwf p hp c hc)))
  · exact all_congr_mem _ _ _ (fun k hk =>
      keyHolds_congr I k (h _ (keys_scoped P hwf k hk).1) (h _ (keys_scoped P hwf k hk).2.1))

theorem allHold_append (I : Interp Val) (ps₁ ps₂ : List Pred) (ks₁ ks₂ : List Key) (ρ : Asg Val) :
    allHold I (ps₁ ++ ps₂) (ks₁ ++ ks₂) ρ = true ↔
      allHold I ps₁ ks₁ ρ = true ∧ allHold I ps₂ ks₂ ρ = true := by
  simp only [allHold, List.all_append, Bool.and_eq_true]
  tauto

/-! ## The normal form: a region is a selection over its leaves, applied in the order of the plan -/

theorem filter_bind_map (A B : Multiset (Asg Val)) (Ql Qr K Q : Asg Val → Bool)
    (h : ∀ ρl ∈ A, ∀ ρr ∈ B,
      (Q (merge ρl ρr) = true ↔ Ql ρl = true ∧ Qr ρr = true ∧ K (merge ρl ρr) = true)) :
    (((A.filter (fun ρ => Ql ρ = true)).bind fun ρl =>
        (B.filter (fun ρ => Qr ρ = true)).map (merge ρl)).filter (fun ρ => K ρ = true)) =
      ((A.bind fun ρl => B.map (merge ρl)).filter (fun ρ => Q ρ = true)) := by
  induction A using Multiset.induction_on with
  | empty => simp
  | cons a A ih =>
    have ih' := ih (fun ρl hρl => h ρl (Multiset.mem_cons_of_mem hρl))
    have ha := h a (Multiset.mem_cons_self a A)
    rw [Multiset.cons_bind, Multiset.filter_add, ← ih']
    by_cases hq : Ql a = true
    · rw [Multiset.filter_cons_of_pos (p := fun ρ => Ql ρ = true) A hq, Multiset.cons_bind,
        Multiset.filter_add]
      congr 1
      rw [Multiset.filter_map, Multiset.filter_map, Multiset.filter_filter]
      congr 1
      refine Multiset.filter_congr (fun ρr hρr => ?_)
      have := ha ρr hρr
      simp only [Function.comp]
      tauto
    · rw [Multiset.filter_cons_of_neg (p := fun ρ => Ql ρ = true) A hq]
      have : Multiset.filter (fun ρ => Q ρ = true) (Multiset.map (merge a) B) = 0 := by
        rw [Multiset.filter_eq_nil]
        intro ρ hρ
        obtain ⟨ρr, hρr, rfl⟩ := Multiset.mem_map.mp hρ
        intro hQ
        exact hq ((ha ρr hρr).mp hQ).1
      rw [this, zero_add]

/-- The rows of a region before its conditions are tested. -/
def rows (I : Interp Val) (db : String → Multiset (Row Val)) (P : Plan) : Multiset (Asg Val) :=
  evalItems ((leaves P).map (Leaf.item I db)) {emptyAsg}

theorem rows_none (I : Interp Val) (db : String → Multiset (Row Val)) (P : Plan) (a : String)
    (ha : a ∉ aliases P) : ∀ ρ ∈ rows I db P, ρ a = none := by
  refine evalItems_none _ _ a ?_ ?_
  · rw [items_alias, ← aliases_eq]
    exact ha
  · intro ρ hρ
    simp only [Multiset.mem_singleton] at hρ
    simp [hρ, emptyAsg]

theorem applyItem_rows (I : Interp Val) (db : String → Multiset (Row Val)) (c : Plan) (l : Leaf)
    (hwf : wf c = true) (ha : l.name ∉ aliases c) :
    applyItem (l.item I db)
        ((rows I db c).filter (fun ρ => allHold I (preds c) (keys c) ρ = true)) =
      (evalItems ((leaves c ++ [l]).map (Leaf.item I db)) {emptyAsg}).filter
        (fun ρ => allHold I (preds c) (keys c) ρ = true) := by
  rw [List.map_append, evalItems_append]
  simp only [List.map_cons, List.map_nil, evalItems]
  refine applyItem_filter _ _ _ (fun ρ _ e => allHold_congr I c hwf (fun a' ha' => ?_))
  rw [Leaf.item_alias]
  exact merge_single_apply ρ l.name e (fun heq => ha (heq ▸ ha'))

theorem rows_join (I : Interp Val) (db : String → Multiset (Row Val)) (b : Side) (ks : List Key)
    (l r : Plan) (hr : wf r = true) (hd : ∀ a ∈ aliases l, a ∉ aliases r) :
    rows I db (.join b ks l r) = (rows I db l).bind fun ρl => (rows I db r).map (merge ρl) := by
  have hX : rows I db l =
      (rows I db l).bind fun ρl => ({emptyAsg} : Multiset (Asg Val)).map (merge ρl) := by
    have h : ((rows I db l).bind fun ρ => ({ρ} : Multiset (Asg Val))) = rows I db l := by
      rw [Multiset.bind_singleton, Multiset.map_id']
    simp only [Multiset.map_singleton, merge_empty]
    exact h.symm
  have hnone : ∀ ρl ∈ rows I db l, ∀ x ∈ (leaves r).map (Leaf.item I db), ∀ c ∈ x.reads,
      ρl c.1 = none := by
    intro ρl hρl x hx c hc
    refine rows_none I db l c.1 (fun hcl => hd _ hcl ?_) ρl hρl
    have hsc : Scoped [] ((leaves r).map (Leaf.item I db) ++ []) := by
      simpa using wf_scoped I db r hr
    rcases Scoped.reads_mem _ [] [] hsc x hx c hc with h' | h'
    · simp at h'
    · rw [items_alias, ← aliases_eq] at h'
      exact h'
  calc rows I db (.join b ks l r)
      = evalItems ((leaves r).map (Leaf.item I db)) (rows I db l) := by
        simp only [rows, leaves, List.map_append, evalItems_append]
    _ = evalItems ((leaves r).map (Leaf.item I db))
          ((rows I db l).bind fun ρl => ({emptyAsg} : Multiset (Asg Val)).map (merge ρl)) := by
        rw [← hX]
    _ = (rows I db l).bind fun ρl => (rows I db r).map (merge ρl) :=
        evalItems_bind_merge _ _ _ hnone

theorem denote_eq (I : Interp Val) (db : String → Multiset (Row Val)) :
    ∀ P : Plan, wf P = true →
      denote I db P = (rows I db P).filter (fun ρ => allHold I (preds P) (keys P) ρ = true) := by
  intro P
  induction P with
  | scan a t restr =>
    intro _
    simp [denote, rows, leaves, Leaf.item, preds, keys, evalItems, applyItem, empty_merge]
  | filter p c ih =>
    intro h
    simp only [wf, Bool.and_eq_true] at h
    simp only [denote, ih h.1, rows, leaves, preds, keys, Multiset.filter_filter]
    refine Multiset.filter_congr (fun ρ _ => ?_)
    simp only [allHold, List.all_cons, Bool.and_eq_true]
    tauto
  | join b ks l r ihl ihr =>
    intro h
    simp only [wf, Bool.and_eq_true, List.all_eq_true, decide_eq_true_eq] at h
    obtain ⟨⟨⟨hl, hr⟩, hd⟩, _⟩ := h
    simp only [denote, ihl hl, ihr hr, rows_join I db b ks l r hr hd, preds, keys]
    refine filter_bind_map _ _ _ _ _ _ (fun ρl hρl ρr hρr => ?_)
    have hL : allHold I (preds l) (keys l) (merge ρl ρr) = allHold I (preds l) (keys l) ρl := by
      refine allHold_congr I l hl (fun a ha => ?_)
      have := rows_none I db r a (hd a ha) ρr hρr
      cases hρ : ρl a <;> simp [merge, hρ, this]
    have hR : allHold I (preds r) (keys r) (merge ρl ρr) = allHold I (preds r) (keys r) ρr := by
      refine allHold_congr I r hr (fun a ha => ?_)
      have := rows_none I db l a (fun hal => hd a hal ha) ρl hρl
      simp [merge, this]
    have e2 := allHold_append I (preds l) (preds r) (keys l) (keys r) (merge ρl ρr)
    have e3 := allHold_append I [] (preds l ++ preds r) ks (keys l ++ keys r) (merge ρl ρr)
    simp only [List.nil_append] at e3
    rw [e3, e2, hL, hR]
    tauto
  | map a op reads c ih =>
    intro h
    simp only [wf, Bool.and_eq_true, decide_eq_true_eq] at h
    simp only [denote, ih h.1.1, preds, keys]
    exact applyItem_rows I db c (.map a op reads) h.1.1 h.2
  | pjoin a op reads c t ih _ =>
    intro h
    simp only [wf, Bool.and_eq_true, decide_eq_true_eq] at h
    simp only [denote, ih h.1.1, preds, keys]
    exact applyItem_rows I db c (.pjoin a op reads t) h.1.1 h.2
  | fence1 a op c _ =>
    intro _
    simp [denote, rows, leaves, Leaf.item, preds, keys, evalItems, applyItem, allHold, empty_merge]
  | fence2 a op c₁ c₂ _ _ =>
    intro _
    simp [denote, rows, leaves, Leaf.item, preds, keys, evalItems, applyItem, allHold, empty_merge]

/-! ## Key equalities: the same classes of columns give the same condition -/

section Closure

variable (R : Option Val → Option Val → Bool)

theorem step_sound (hs : ∀ x y, R x y = true → R y x = true)
    (ht : ∀ x y z, R x y = true → R y z = true → R x z = true) (ρ : Asg Val)
    (E : List (Col × Col)) (hE : ∀ k ∈ E, R (val ρ k.1) (val ρ k.2) = true) (c : Col)
    (S : List Col) (hS : ∀ x ∈ S, x = c ∨ R (val ρ c) (val ρ x) = true) :
    ∀ x ∈ step E S, x = c ∨ R (val ρ c) (val ρ x) = true := by
  intro x hx
  simp only [step, List.mem_append, List.mem_filterMap] at hx
  rcases hx with hx | ⟨k, hk, hkx⟩
  · exact hS x hx
  · have hkeq := hE k hk
    by_cases h1 : k.1 ∈ S
    · simp only [h1, ite_true, Option.some.injEq] at hkx
      subst hkx
      rcases hS k.1 h1 with h | h
      · right; rw [← h]; exact hkeq
      · right; exact ht _ _ _ h hkeq
    · by_cases h2 : k.2 ∈ S
      · simp only [h1, h2, ite_true, ite_false, Option.some.injEq] at hkx
        subst hkx
        have hsymm := hs _ _ hkeq
        rcases hS k.2 h2 with h | h
        · right; rw [← h]; exact hsymm
        · right; exact ht _ _ _ h hsymm
      · simp [h1, h2] at hkx

theorem reach_sound (hs : ∀ x y, R x y = true → R y x = true)
    (ht : ∀ x y z, R x y = true → R y z = true → R x z = true) (ρ : Asg Val)
    (E : List (Col × Col)) (hE : ∀ k ∈ E, R (val ρ k.1) (val ρ k.2) = true) (c : Col) :
    ∀ n : ℕ, ∀ x ∈ (step E)^[n] [c], x = c ∨ R (val ρ c) (val ρ x) = true := by
  intro n
  induction n with
  | zero =>
    intro x hx
    simp only [Function.iterate_zero, id_eq, List.mem_singleton] at hx
    exact Or.inl hx
  | succ n ih =>
    intro x hx
    rw [Function.iterate_succ_apply'] at hx
    exact step_sound R hs ht ρ E hE c _ ih x hx

/-- If the equalities `E₁` hold on a row and every equality of `E₂` joins two different columns that
`E₁` ties together, the equalities `E₂` hold on it. -/
theorem keys_follow (hs : ∀ x y, R x y = true → R y x = true)
    (ht : ∀ x y z, R x y = true → R y z = true → R x z = true) (ρ : Asg Val)
    (E₁ E₂ : List (Col × Col)) (hconn : ∀ k ∈ E₂, connected E₁ k.1 k.2 = true)
    (hne : ∀ k ∈ E₂, k.1 ≠ k.2) (hE : ∀ k ∈ E₁, R (val ρ k.1) (val ρ k.2) = true) :
    ∀ k ∈ E₂, R (val ρ k.1) (val ρ k.2) = true := by
  intro k hk
  have hc : k.2 ∈ (step E₁)^[E₁.length] [k.1] := of_decide_eq_true (hconn k hk)
  rcases reach_sound R hs ht ρ E₁ hE k.1 _ k.2 hc with h | h
  · exact absurd h.symm (hne k hk)
  · exact h

end Closure

theorem mem_sel {b : Bool} {ks : List Key} {e : Col × Col} : e ∈ sel b ks ↔ (b, e) ∈ ks := by
  simp only [sel, List.mem_filterMap]
  constructor
  · rintro ⟨k, hk, hke⟩
    by_cases hb : k.1 = b
    · simp only [hb, ite_true, Option.some.injEq] at hke
      rw [← hke, ← hb]
      exact hk
    · simp [hb] at hke
  · intro h
    exact ⟨(b, e), h, by simp⟩

/-- Rules 2 and 7 give the same key condition on every row. -/
theorem keys_iff (I : Interp Val) (ρ : Asg Val) (K₁ K₂ : List Key)
    (h : ∀ b, ∀ k ∈ sel b K₂, connected (sel b K₁) k.1 k.2 = true)
    (hne : ∀ k ∈ K₂, k.2.1 ≠ k.2.2) (h₁ : ∀ k ∈ K₁, keyHolds I k ρ = true) :
    ∀ k ∈ K₂, keyHolds I k ρ = true := by
  rintro ⟨b, e⟩ hk
  exact keys_follow (I.keq b) (I.keq_symm b) (I.keq_trans b) ρ (sel b K₁) (sel b K₂) (h b)
    (fun e' he' => hne (b, e') (mem_sel.mp he'))
    (fun e' he' => h₁ (b, e') (mem_sel.mp he')) e (mem_sel.mpr hk)

/-! ## Soundness -/

theorem leafOk_sound (I : Interp Val) (db : String → Multiset (Row Val)) (rec : Plan → Plan → Bool)
    (hrec : ∀ S C, rec S C = true → denote I db C = denote I db S) :
    ∀ ls lc : Leaf, leafOk rec ls lc = true → lc.item I db = ls.item I db := by
  intro ls lc h
  cases ls <;> cases lc <;> simp only [leafOk, Bool.and_eq_true, decide_eq_true_eq] at h <;>
    first
      | exact absurd h Bool.false_ne_true
      | (obtain ⟨rfl, rfl⟩ := h; rfl)
      | (obtain ⟨⟨rfl, rfl⟩, rfl⟩ := h; rfl)
      | (obtain ⟨⟨⟨rfl, rfl⟩, rfl⟩, ht⟩ := h; simp [Leaf.item, hrec _ _ ht])
      | (obtain ⟨⟨⟨rfl, rfl⟩, hc⟩, hd⟩ := h; simp [Leaf.item, hrec _ _ hc, hrec _ _ hd])

/-- The leaves of the candidate's region are the leaves of the start plan's, with the same meaning. -/
theorem items_perm (I : Interp Val) (db : String → Multiset (Row Val)) (rec : Plan → Plan → Bool)
    (hrec : ∀ S C, rec S C = true → denote I db C = denote I db S) (LS LC : List Leaf)
    (h : leavesOk rec LS LC = true) (nd : (LC.map Leaf.name).Nodup) :
    (LC.map (Leaf.item I db)).Perm (LS.map (Leaf.item I db)) := by
  simp only [leavesOk, Bool.and_eq_true, decide_eq_true_eq, List.all_eq_true, List.any_eq_true] at h
  obtain ⟨hlen, hall⟩ := h
  have nd' : (LC.map (Leaf.item I db)).Nodup := by
    refine List.Nodup.of_map Item.name ?_
    rw [items_alias]
    exact nd
  have hsub : LC.map (Leaf.item I db) ⊆ LS.map (Leaf.item I db) := by
    intro x hx
    obtain ⟨lc, hlc, rfl⟩ := List.mem_map.mp hx
    obtain ⟨ls, hls, hok⟩ := hall lc hlc
    rw [leafOk_sound I db rec hrec ls lc hok]
    exact List.mem_map_of_mem hls
  exact (List.subperm_of_subset nd' hsub).perm_of_length_le (by simpa using hlen)

theorem checkN_sound (I : Interp Val) (db : String → Multiset (Row Val)) :
    ∀ (n : ℕ) (S C : Plan), checkN n S C = true → denote I db C = denote I db S := by
  intro n
  induction n with
  | zero => intro S C h; simp [checkN] at h
  | succ n ih =>
    intro S C h
    simp only [checkN, Bool.and_eq_true, decide_eq_true_eq, keysEquiv, List.all_eq_true] at h
    obtain ⟨⟨⟨⟨hS, hC⟩, hpreds⟩, ⟨hSC0, hCS0⟩, hSC1, hCS1⟩, hleaves⟩ := h
    rw [denote_eq I db C hC, denote_eq I db S hS]
    have nd : ((leaves C).map Leaf.name).Nodup := by
      rw [← aliases_eq]
      exact wf_nodup C hC
    have hperm := items_perm I db (checkN n) ih (leaves S) (leaves C) hleaves nd
    have hrows : rows I db C = rows I db S :=
      evalItems_perm _ _ [] _ hperm (wf_scoped I db C hC) (wf_scoped I db S hS)
        (by rw [items_alias]; exact nd) (fun _ _ => by simp)
    rw [hrows]
    refine Multiset.filter_congr (fun ρ _ => ?_)
    simp only [allHold, Bool.and_eq_true, List.all_eq_true]
    have hCtoS : ∀ b, ∀ k ∈ sel b (keys S), connected (sel b (keys C)) k.1 k.2 = true := by
      intro b
      cases b
      · exact hCS0
      · exact hCS1
    have hStoC : ∀ b, ∀ k ∈ sel b (keys C), connected (sel b (keys S)) k.1 k.2 = true := by
      intro b
      cases b
      · exact hSC0
      · exact hSC1
    constructor
    · rintro ⟨hp, hk⟩
      exact ⟨fun p hp' => hp p (hpreds.mem_iff.mpr hp'),
        keys_iff I ρ (keys C) (keys S) hCtoS (fun k hk' => (keys_scoped S hS k hk').2.2) hk⟩
    · rintro ⟨hp, hk⟩
      exact ⟨fun p hp' => hp p (hpreds.mem_iff.mp hp'),
        keys_iff I ρ (keys S) (keys C) hStoC (fun k hk' => (keys_scoped C hC k hk').2.2) hk⟩

/-- A candidate that passes the check returns the bag of the start plan: on every database, and
however predicates, key equality, maps, joins along a preserved side and fences are evaluated. -/
theorem check_sound (I : Interp Val) (db : String → Multiset (Row Val)) (S C : Plan)
    (h : check S C = true) : denote I db C = denote I db S :=
  checkN_sound I db _ S C h

end Dbq

/-! ## What the theorem rests on, and that the check is not vacuous -/

#print axioms Dbq.check_sound

namespace Dbq.Examples

def p1 : Pred := ⟨"a.x > 3", [("a", "x")]⟩
def p2 : Pred := ⟨"b.y like '%z%'", [("b", "y")]⟩
def p3 : Pred := ⟨"b.w = 1", [("b", "w")]⟩

def k (a x b y : String) : Key := (false, ((a, x), (b, y)))

/-- (a ⋈ b) ⋈ c with a filter on top. -/
def start : Plan :=
  .filter p2 (.join .left [k "b" "k" "c" "k"]
    (.join .left [k "a" "id" "b" "id"] (.scan "a" "A" [p1]) (.scan "b" "B" [p3]))
    (.scan "c" "C" []))

/-- a ⋈ (c ⋈ b): another tree, the filter pushed into the scan, the other build side, the keys
written from the other side. -/
def edited : Plan :=
  .join .right [k "a" "id" "b" "id"] (.scan "a" "A" [p1])
    (.join .left [k "c" "k" "b" "k"] (.scan "c" "C" []) (.scan "b" "B" [p2, p3]))

/-- The same tree as `start` with a predicate replaced. -/
def mutant : Plan :=
  .filter p2 (.join .left [k "b" "k" "c" "k"]
    (.join .left [k "a" "id" "b" "id"] (.scan "a" "A" [p3]) (.scan "b" "B" [p3]))
    (.scan "c" "C" []))

/-- A join that takes its key from the wrong side. -/
def misplaced : Plan :=
  .filter p2 (.join .left [k "a" "id" "b" "id"]
    (.join .left [k "b" "k" "c" "k"] (.scan "a" "A" [p1]) (.scan "b" "B" [p3]))
    (.scan "c" "C" []))

/-- The same as `start` with one key equality now treating two NULLs as equal. -/
def nullFlag : Plan :=
  .filter p2 (.join .left [(true, (("b", "k"), ("c", "k")))]
    (.join .left [k "a" "id" "b" "id"] (.scan "a" "A" [p1]) (.scan "b" "B" [p3]))
    (.scan "c" "C" []))

/-- An aggregation over the join, joined with a fourth table; and the same with the join below
the aggregation re-arranged and the upper join commuted. -/
def nested (inner : Plan) (flip : Bool) : Plan :=
  let agg := Plan.fence1 "g" "aggregate min(b.w) by a.id" inner
  let d := Plan.scan "d" "D" []
  if flip then .join .right [k "d" "id" "g" "a.id"] d agg
  else .join .left [k "g" "a.id" "d" "id"] agg d

/-- A filter of the start plan moved below the aggregation. -/
def crossed : Plan :=
  .join .left [k "g" "a.id" "d" "id"]
    (.fence1 "g" "aggregate min(b.w) by a.id" (.filter ⟨"d.v = 0", [("d", "v")]⟩ start))
    (.scan "d" "D" [])

def nestedFiltered : Plan := .filter ⟨"d.v = 0", [("d", "v")]⟩ (nested start false)

/-- A semi join along `a` (tested side `t`), a map over `a`, then a join with `b`. -/
def semiStart : Plan :=
  .join .left [k "a" "id" "b" "id"]
    (.map "m" "a.x + 1" [("a", "x")]
      (.pjoin "s" "semi on a.id = t.id" [("a", "id")] (.scan "a" "A" [p1]) (.scan "t" "T" [])))
    (.scan "b" "B" [p3])

/-- The join with `b` moved below the semi join and the map, and the two of them exchanged. -/
def semiEdited : Plan :=
  .pjoin "s" "semi on a.id = t.id" [("a", "id")]
    (.map "m" "a.x + 1" [("a", "x")]
      (.join .right [k "b" "id" "a" "id"] (.scan "b" "B" [p3]) (.scan "a" "A" [p1])))
    (.scan "t" "T" [])

/-- A filter on the map's column placed below the map. -/
def belowMap : Plan :=
  .map "m" "a.x + 1" [("a", "x")] (.filter ⟨"m.v > 0", [("m", "v")]⟩ (.scan "a" "A" []))

def aboveMap : Plan :=
  .filter ⟨"m.v > 0", [("m", "v")]⟩ (.map "m" "a.x + 1" [("a", "x")] (.scan "a" "A" []))

/-- The tested side of the semi join changed. -/
def semiTested : Plan :=
  .join .left [k "a" "id" "b" "id"]
    (.map "m" "a.x + 1" [("a", "x")]
      (.pjoin "s" "semi on a.id = t.id" [("a", "id")] (.scan "a" "A" [p1]) (.scan "t" "T" [p3])))
    (.scan "b" "B" [p3])

/-- Two readers of one intermediate, joined on a column of the first. -/
def twice (ks : List Key) : Plan :=
  .join .left ks (.fence1 "g" "rename of tmp" (.scan "a" "A" []))
    (.fence1 "h" "rename of tmp" (.scan "a" "A" []))

#eval check start edited                                 -- true
#eval check start start                                  -- true
#eval check start mutant                                 -- false: a predicate replaced
#eval check start misplaced                              -- false: a key from the wrong side
#eval check start nullFlag                               -- false: the NULL flag of a key changed
#eval check (nested start false) (nested edited true)    -- true: re-arranged below and above the fence
#eval check (nested start false) (nested mutant true)    -- false
#eval check nestedFiltered crossed                       -- false: a filter crossed the fence
#eval check semiStart semiEdited                         -- true: a join moved along the preserved side
#eval check aboveMap belowMap                            -- false: a filter below the map it reads
#eval check semiStart semiTested                         -- false: the tested side changed
#eval check (twice [k "g" "c" "h" "c"]) (twice [k "g" "c" "g" "c"])  -- false: a key that names one column twice

end Dbq.Examples
