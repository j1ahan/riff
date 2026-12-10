import DbqCheck.Boundary

/-!
# The boundary across fences

`Boundary.lean` shows that the check is exact on one region: for a candidate with the leaves of the reference plan,
the plans below its fences and tested sides included, the check accepts exactly the candidates that no interpretation
tells apart from the reference plan (`candidate_boundary`). Here the plans below fences and tested sides may be
rearranged as well, at every depth. `shape S C` is the check without its key rule: at every depth the same operators
and the same predicates, in well-formed regions. On this space,

  `check S C = true  ⟺  C returns the bag of S under every interpretation and on every database`

(`compose_boundary`). A difference deep below a fence cannot be hidden by the operators above it, because the theorem
quantifies over what fences and joins along a preserved side compute: the witness lets every such operator return one
extra row, a marker, exactly when the bag of its operand contains one particular row, and that row is the witness of
the region below. All values are pairs of a truth value and a tag; key equality compares the truth values, so the
marker rows, which differ from the ordinary row only in the tag, satisfy every key equality of the regions above.
-/

namespace Dbq

variable {Val : Type}

/-! ## Rows of a list of items, by name -/

/-- If every item can return the row `r` gives its name, the row made of these is among the results. -/
theorem evalItems_fill (r : String → Row Val) : ∀ (L : List (Item Val)) (X : Multiset (Asg Val)) (ρ : Asg Val),
    (L.map Item.name).Nodup → (∀ x ∈ L, ∀ vs, r x.name ∈ x.g vs) → ρ ∈ X →
    (∀ a ∈ L.map Item.name, ρ a = none) →
    (fun a => if a ∈ L.map Item.name then some (r a) else ρ a) ∈ evalItems L X := by
  intro L
  induction L with
  | nil =>
    intro X ρ _ _ hρ _
    change _ ∈ X
    convert hρ using 1
    funext a
    simp
  | cons x L ih =>
    intro X ρ hnd hg hρ hnone
    simp only [List.map_cons, List.nodup_cons] at hnd
    have hρ' : merge ρ (single x.name (r x.name)) ∈ applyItem x X := by
      simp only [applyItem, Multiset.mem_bind, Multiset.mem_map]
      exact ⟨ρ, hρ, r x.name, hg x List.mem_cons_self _, rfl⟩
    have hnone' : ∀ a ∈ L.map Item.name, merge ρ (single x.name (r x.name)) a = none := by
      intro a ha
      have hax : a ≠ x.name := fun h => hnd.1 (h ▸ ha)
      rw [merge_single_apply ρ x.name _ hax]
      exact hnone a (List.mem_cons_of_mem _ ha)
    have := ih (applyItem x X) _ hnd.2 (fun y hy => hg y (List.mem_cons_of_mem _ hy)) hρ' hnone'
    simp only [evalItems]
    convert this using 1
    funext a
    by_cases ha : a ∈ L.map Item.name
    · simp [ha]
    · by_cases hx : a = x.name
      · subst hx
        have h0 : ρ x.name = none := hnone x.name List.mem_cons_self
        simp [ha, merge, h0, single]
      · simp only [List.map_cons, List.mem_cons, hx, ha, or_self, ite_false]
        rw [merge_single_apply ρ x.name _ hx]

/-- A result of a list of items extends a row of the input, and under every name of an item it carries a row that
the item returned. -/
theorem evalItems_back : ∀ (L : List (Item Val)) (X : Multiset (Asg Val)) (ρ : Asg Val), ρ ∈ evalItems L X →
    ∃ ρ₁ ∈ X, (∀ a, a ∉ L.map Item.name → ρ a = ρ₁ a) ∧
      ((L.map Item.name).Nodup → (∀ x ∈ L, ρ₁ x.name = none) →
        ∀ x ∈ L, ∃ vs, ∃ e ∈ x.g vs, ρ x.name = some e) := by
  intro L
  induction L with
  | nil =>
    intro X ρ hρ
    exact ⟨ρ, hρ, fun _ _ => rfl, fun _ _ x hx => absurd hx (by simp)⟩
  | cons x L ih =>
    intro X ρ hρ
    simp only [evalItems] at hρ
    obtain ⟨ρ₂, hρ₂, hsame, hrows⟩ := ih (applyItem x X) ρ hρ
    simp only [applyItem, Multiset.mem_bind, Multiset.mem_map] at hρ₂
    obtain ⟨ρ₁, hρ₁, e, he, rfl⟩ := hρ₂
    refine ⟨ρ₁, hρ₁, fun a ha => ?_, fun hnd hnone y hy => ?_⟩
    · simp only [List.map_cons, List.mem_cons, not_or] at ha
      rw [hsame a ha.2, merge_single_apply ρ₁ x.name e ha.1]
    · simp only [List.map_cons, List.nodup_cons] at hnd
      rcases List.mem_cons.mp hy with rfl | hyL
      · refine ⟨_, e, he, ?_⟩
        rw [hsame y.name hnd.1]
        have h0 : ρ₁ y.name = none := hnone y List.mem_cons_self
        simp [merge, h0, single]
      · refine hrows hnd.2 (fun z hz => ?_) y hyL
        have hzx : z.name ≠ x.name := fun h => hnd.1 (h ▸ List.mem_map_of_mem hz)
        rw [merge_single_apply ρ₁ x.name e hzx]
        exact hnone z (List.mem_cons_of_mem _ hz)

/-! ## The shape of a plan -/

/-- The check without its key rule, with a bound on the nesting of fences it follows. -/
def shapeN : Nat → Plan → Plan → Bool
  | 0, _, _ => false
  | n + 1, S, C =>
      wf S && wf C && decide ((preds C).Perm (preds S)) && leavesOk (shapeN n) (leaves S) (leaves C)

/-- `C` has, at every depth, the operators and the predicates of `S`, in well-formed regions; its join trees and its
key equalities are free. -/
def shape (S C : Plan) : Bool := shapeN (size S + size C) S C

theorem leafOk_name (rec : Plan → Plan → Bool) : ∀ ls lc : Leaf, leafOk rec ls lc = true → lc.name = ls.name := by
  intro ls lc h
  cases ls <;> cases lc <;> simp only [leafOk, Bool.and_eq_true, decide_eq_true_eq] at h <;>
    first
      | exact absurd h Bool.false_ne_true
      | (obtain ⟨rfl, _⟩ := h; rfl)
      | (obtain ⟨⟨rfl, _⟩, _⟩ := h; rfl)
      | (obtain ⟨⟨⟨rfl, _⟩, _⟩, _⟩ := h; rfl)

/-- Leaves that pass rules 1 and 3 carry the names of the reference plan's leaves. -/
theorem names_of_leavesOk (rec : Plan → Plan → Bool) (LS LC : List Leaf) (h : leavesOk rec LS LC = true)
    (nd : (LC.map Leaf.name).Nodup) : (LC.map Leaf.name).Perm (LS.map Leaf.name) := by
  simp only [leavesOk, Bool.and_eq_true, decide_eq_true_eq, List.all_eq_true, List.any_eq_true] at h
  obtain ⟨hlen, hall⟩ := h
  have hsub : LC.map Leaf.name ⊆ LS.map Leaf.name := by
    intro x hx
    obtain ⟨lc, hlc, rfl⟩ := List.mem_map.mp hx
    obtain ⟨ls, hls, hok⟩ := hall lc hlc
    rw [leafOk_name rec ls lc hok]
    exact List.mem_map_of_mem hls
  exact (List.subperm_of_subset nd hsub).perm_of_length_le (by simpa using hlen)

/-- Where two lists of leaves pass with one test of the fenced plans and fail with another, a pair of leaves does. -/
theorem leavesOk_split (r₁ r₂ : Plan → Plan → Bool) (LS LC : List Leaf) (h₁ : leavesOk r₁ LS LC = true)
    (h₂ : leavesOk r₂ LS LC = false) :
    ∃ ls ∈ LS, ∃ lc ∈ LC, leafOk r₁ ls lc = true ∧ leafOk r₂ ls lc = false := by
  simp only [leavesOk, Bool.and_eq_true, decide_eq_true_eq, List.all_eq_true, List.any_eq_true] at h₁
  obtain ⟨hlen, hall⟩ := h₁
  simp only [leavesOk, Bool.and_eq_false_iff, decide_eq_false_iff_not, List.all_eq_false] at h₂
  rcases h₂ with h₂ | ⟨lc, hlc, hno⟩
  · exact absurd hlen h₂
  · obtain ⟨ls, hls, hok⟩ := hall lc hlc
    refine ⟨ls, hls, lc, hlc, hok, ?_⟩
    simp only [List.any_eq_true, not_exists, not_and, Bool.not_eq_true] at hno
    exact hno ls hls

/-! ## The witness -/

/-- Values: a truth value, which key equality compares, and a tag, which it does not. -/
abbrev CV := Bool × Nat

/-- The row every operator returns. -/
def urow : Row CV := fun _ => (true, 0)

/-- Marker `j`: the ordinary row with another tag. -/
def mrow (j : Nat) : Row CV := fun _ => (true, j + 1)

theorem mrow_inj {i j : Nat} (h : mrow i = mrow j) : i = j := by
  have := congrFun h ""
  simpa [mrow] using this

/-- No row of `U` is a marker: its tags are 0. -/
def Plain (U : Multiset (Row CV)) : Prop := ∀ r ∈ U, ∀ n, (r n).2 = 0

theorem mrow_not_mem {U : Multiset (Row CV)} (hU : Plain U) (j : Nat) : mrow j ∉ U := fun h => by
  have := hU _ h ""
  simp [mrow] at this

/-- Key equality of flag `f` is equality of truth values; a predicate holds; every table, map, join along a preserved
side and fence returns the rows `U`, and a join along a preserved side or a fence returns besides what `E₁` (and, for
its second operand, `E₂`) makes of the bag of its operand. -/
def cwit (f : Bool) (U : Multiset (Row CV)) (E₁ E₂ : Multiset (Asg CV) → Multiset (Row CV)) : Interp CV where
  pred _ _ := true
  keq b x y := if b = f then decide (x.map Prod.fst = y.map Prod.fst) else true
  keq_symm := by
    intro b x y h
    by_cases hb : b = f
    · simp only [hb, ite_true, decide_eq_true_eq] at h ⊢; exact h.symm
    · simp [hb]
  keq_trans := by
    intro b x y z h₁ h₂
    by_cases hb : b = f
    · simp only [hb, ite_true, decide_eq_true_eq] at h₁ h₂ ⊢; exact h₁.trans h₂
    · simp [hb]
  ext1 _ _ := U
  ext2 _ _ T := U + E₁ T
  op1 _ X := U + E₁ X
  op2 _ X Y := U + E₁ X + E₂ Y

def cdb (U : Multiset (Row CV)) : String → Multiset (Row CV) := fun _ => U

section Witness

variable (f : Bool) (U : Multiset (Row CV)) (E₁ E₂ : Multiset (Asg CV) → Multiset (Row CV))

/-- What an operator returns does not depend on the values it reads. -/
theorem item_const (l : Leaf) (vs vs' : List (Option CV)) :
    (l.item (cwit f U E₁ E₂) (cdb U)).g vs = (l.item (cwit f U E₁ E₂) (cdb U)).g vs' := by
  cases l <;> rfl

/-- Every operator returns the rows of `U`. -/
theorem mem_item {r : Row CV} (hr : r ∈ U) (l : Leaf) (vs : List (Option CV)) :
    r ∈ (l.item (cwit f U E₁ E₂) (cdb U)).g vs := by
  cases l <;> simp [Leaf.item, cwit, cdb, hr]

/-- A key equality holds on a row whose two columns carry the same truth value. -/
theorem keyHolds_cwit (k : Key) (ρ : Asg CV) (h : k.1 = f → (val ρ k.2.1).map Prod.fst = (val ρ k.2.2).map Prod.fst) :
    keyHolds (cwit f U E₁ E₂) k ρ = true := by
  simp only [keyHolds, cwit]
  by_cases hkf : k.1 = f
  · simp [hkf, h hkf]
  · simp [hkf]

theorem keyHolds_cwit_iff (k : Key) (ρ : Asg CV) :
    keyHolds (cwit f U E₁ E₂) k ρ = true ↔
      (k.1 = f → (val ρ k.2.1).map Prod.fst = (val ρ k.2.2).map Prod.fst) := by
  simp only [keyHolds, cwit]
  by_cases hkf : k.1 = f <;> simp [hkf]

/-- On a row on which the equalities of a region hold, its predicates and its join keys hold. -/
theorem allHold_cwit (P : Plan) (ρ : Asg CV)
    (h : ∀ k ∈ ties P, keyHolds (cwit f U E₁ E₂) k ρ = true) :
    allHold (cwit f U E₁ E₂) (preds P) (keys P) ρ = true := by
  simp only [allHold, List.all_eq_true, Bool.and_eq_true]
  refine ⟨fun p hp => ?_, fun k hk => h k (keys_sub_ties P k hk)⟩
  simp only [holds, Bool.and_eq_true]
  refine ⟨rfl, ?_⟩
  split
  · rename_i k hpk
    have hmem : k ∈ ties P := by
      simp only [ties, eqs, List.mem_append, List.mem_filterMap]
      exact Or.inr ⟨p, hp, hpk⟩
    exact h k hmem
  · rfl

/-! ### A region above the difference -/

/-- The row of a region above the difference: marker `j` under the name `a`, the ordinary row under every other
name of `A`. -/
def tau (A : List String) (a : String) (j : Nat) : Asg CV :=
  fun x => if x = a then some (mrow j) else if x ∈ A then some urow else none

theorem val_tau (A : List String) (a : String) (j : Nat) (c : Col) (h : c.1 ∈ A ∨ c.1 = a) :
    (val (tau A a j) c).map Prod.fst = some true := by
  unfold val tau
  by_cases hc : c.1 = a
  · simp [hc, mrow]
  · rcases h with h | h
    · simp [hc, h, urow]
    · exact absurd h hc

/-- The row `tau` is in the result of a well-formed region exactly when the operator named `a` returns marker `j`. -/
theorem tau_mem_denote (hu : urow ∈ U) (Q : Plan) (hQ : wf Q = true) (A : List String)
    (hA : ∀ x, x ∈ A ↔ x ∈ aliases Q) (l : Leaf) (hl : l ∈ leaves Q) (j : Nat) :
    tau A l.name j ∈ denote (cwit f U E₁ E₂) (cdb U) Q ↔
      mrow j ∈ (l.item (cwit f U E₁ E₂) (cdb U)).g [] := by
  have hnames : ((leaves Q).map (Leaf.item (cwit f U E₁ E₂) (cdb U))).map Item.name = aliases Q := by
    rw [items_alias, ← aliases_eq]
  have hnd : (((leaves Q).map (Leaf.item (cwit f U E₁ E₂) (cdb U))).map Item.name).Nodup := by
    rw [hnames]; exact wf_nodup Q hQ
  have hla : l.name ∈ aliases Q := by rw [aliases_eq]; exact List.mem_map_of_mem hl
  have hall : allHold (cwit f U E₁ E₂) (preds Q) (keys Q) (tau A l.name j) = true := by
    refine allHold_cwit f U E₁ E₂ Q _ (fun k hk => keyHolds_cwit f U E₁ E₂ k _ (fun _ => ?_))
    obtain ⟨h1, h2, _⟩ := ties_scoped Q hQ k hk
    rw [val_tau A l.name j k.2.1 (Or.inl ((hA _).mpr h1)), val_tau A l.name j k.2.2 (Or.inl ((hA _).mpr h2))]
  rw [denote_eq _ _ Q hQ, Multiset.mem_filter]
  simp only [hall, and_true]
  unfold rows
  constructor
  · intro h
    obtain ⟨ρ₁, hρ₁, _, hrows⟩ := evalItems_back _ _ _ h
    simp only [Multiset.mem_singleton] at hρ₁
    subst hρ₁
    obtain ⟨vs, e, he, hτ⟩ := hrows hnd (fun _ _ => rfl) (l.item (cwit f U E₁ E₂) (cdb U)) (List.mem_map_of_mem hl)
    rw [Leaf.item_alias] at hτ
    have : e = mrow j := by
      have : tau A l.name j l.name = some (mrow j) := by simp [tau]
      rw [this] at hτ
      exact (Option.some.inj hτ).symm
    subst this
    rw [item_const f U E₁ E₂ l [] vs]
    exact he
  · intro h
    have := evalItems_fill (fun x => if x = l.name then mrow j else urow)
      ((leaves Q).map (Leaf.item (cwit f U E₁ E₂) (cdb U))) {emptyAsg} emptyAsg hnd
      (by
        intro x hx vs
        simp only [List.mem_map] at hx
        obtain ⟨l', hl', rfl⟩ := hx
        rw [Leaf.item_alias]
        by_cases hn : l'.name = l.name
        · have : l' = l := List.inj_on_of_nodup_map (by rw [← aliases_eq]; exact wf_nodup Q hQ) hl' hl hn
          subst this
          simp only [ite_true]
          rw [item_const f U E₁ E₂ l' vs []]
          exact h
        · simp only [hn, ite_false]
          exact mem_item f U E₁ E₂ hu l' vs)
      (Multiset.mem_singleton_self _) (fun _ _ => rfl)
    rw [hnames] at this
    convert this using 1
    funext x
    by_cases hx : x = l.name
    · subst hx
      simp [tau, hla]
    · by_cases hxA : x ∈ aliases Q
      · simp [tau, hx, hxA, (hA x).mpr hxA]
      · have : x ∉ A := fun h' => hxA ((hA x).mp h')
        simp [tau, hx, hxA, this, emptyAsg]

/-! ### The region of the difference -/

/-- The row of a name, read off a valuation of the columns. -/
def crow (v : Col → Bool) (a : String) : Row CV := fun n => (v (a, n), 0)

/-- Every name of `A` with its row, and nothing else. -/
def cstar (v : Col → Bool) (A : List String) : Asg CV := fun a => if a ∈ A then some (crow v a) else none

theorem val_cstar (v : Col → Bool) (A : List String) {c : Col} (h : c.1 ∈ A) :
    (val (cstar v A) c).map Prod.fst = some (v c) := by
  simp [val, cstar, h, crow]

/-- `cstar` is in the result of a well-formed region exactly when the valuation satisfies its equalities of flag
`f`. -/
theorem cstar_mem_denote (v : Col → Bool) (P : Plan) (hP : wf P = true)
    (hU : ∀ a ∈ aliases P, crow v a ∈ U) :
    cstar v (aliases P) ∈ denote (cwit f U E₁ E₂) (cdb U) P ↔ ∀ e ∈ sel f (ties P), v e.1 = v e.2 := by
  have hnames : ((leaves P).map (Leaf.item (cwit f U E₁ E₂) (cdb U))).map Item.name = aliases P := by
    rw [items_alias, ← aliases_eq]
  have hrows : cstar v (aliases P) ∈ rows (cwit f U E₁ E₂) (cdb U) P := by
    unfold rows
    have := evalItems_fill (crow v) ((leaves P).map (Leaf.item (cwit f U E₁ E₂) (cdb U))) {emptyAsg} emptyAsg
      (by rw [hnames]; exact wf_nodup P hP)
      (by
        intro x hx vs
        simp only [List.mem_map] at hx
        obtain ⟨l, hl, rfl⟩ := hx
        rw [Leaf.item_alias]
        exact mem_item f U E₁ E₂ (hU _ (by rw [aliases_eq]; exact List.mem_map_of_mem hl)) l vs)
      (Multiset.mem_singleton_self _) (fun _ _ => rfl)
    rw [hnames] at this
    convert this using 1
    funext a
    simp [cstar, emptyAsg]
  have hkey : ∀ k ∈ ties P,
      (keyHolds (cwit f U E₁ E₂) k (cstar v (aliases P)) = true ↔ (k.1 = f → v k.2.1 = v k.2.2)) := by
    intro k hk
    obtain ⟨h1, h2, _⟩ := ties_scoped P hP k hk
    rw [keyHolds_cwit_iff, val_cstar v _ h1, val_cstar v _ h2]
    simp
  rw [denote_eq _ _ P hP, Multiset.mem_filter]
  simp only [hrows, true_and]
  constructor
  · intro h e he
    simp only [allHold, List.all_eq_true, Bool.and_eq_true] at h
    have hmem : (f, e) ∈ ties P := mem_sel.mp he
    exact (hkey (f, e) hmem).mp (ties_hold _ P _ h.1 h.2 (f, e) hmem) rfl
  · intro h
    refine allHold_cwit f U E₁ E₂ P _ (fun k hk => (hkey k hk).mpr (fun hkf => ?_))
    exact h k.2 (mem_sel.mpr (by rw [← hkf]; exact hk))

end Witness

/-! ## From the region of the difference to the top -/

/-- What the operators must make of the bags of their operands: for an entry `(second, j, τ)`, marker `j` is
returned for the first (the second, if `second`) operand exactly when its bag contains `τ`, and never for the other
operand. -/
def Resp (E₁ E₂ : Multiset (Asg CV) → Multiset (Row CV)) (spec : List (Bool × Nat × Asg CV)) : Prop :=
  ∀ e ∈ spec, (∀ X, mrow e.2.1 ∈ (if e.1 then E₂ else E₁) X ↔ e.2.2 ∈ X) ∧
    (∀ X, mrow e.2.1 ∉ (if e.1 then E₁ else E₂) X)

theorem Resp.tail {E₁ E₂ : Multiset (Asg CV) → Multiset (Row CV)} {e : Bool × Nat × Asg CV}
    {spec : List (Bool × Nat × Asg CV)} (h : Resp E₁ E₂ (e :: spec)) : Resp E₁ E₂ spec :=
  fun e' he' => h e' (List.mem_cons_of_mem _ he')

/-- The conclusion of the induction: a row that is in the result of exactly one of the two plans, under every
interpretation `cwit` whose operators treat the markers as `spec` says. -/
def Told (S C : Plan) : Prop :=
  ∃ (f : Bool) (U : Multiset (Row CV)) (spec : List (Bool × Nat × Asg CV)) (k : Nat) (τ : Asg CV),
    urow ∈ U ∧ Plain U ∧ (∀ e ∈ spec, e.2.1 < k) ∧ (spec.map (fun e => e.2.1)).Nodup ∧
    ∀ E₁ E₂, Resp E₁ E₂ spec →
      (τ ∈ denote (cwit f U E₁ E₂) (cdb U) S ↔ ¬ τ ∈ denote (cwit f U E₁ E₂) (cdb U) C)

/-- One step up: if the operands `c` of the leaf `ls` of `S` and `c'` of the leaf `lc` of `C` are told apart, and
the two leaves return marker `k` exactly when the bag of that operand contains the row that tells them apart, then
`S` and `C` are told apart. `second`: the operand is the second one of a fence. -/
theorem told_up (S C c c' : Plan) (hS : wf S = true) (hC : wf C = true)
    (hal : ∀ x, x ∈ aliases S ↔ x ∈ aliases C) (ls lc : Leaf) (hls : ls ∈ leaves S) (hlc : lc ∈ leaves C)
    (hname : lc.name = ls.name) (second : Bool)
    (hgS : ∀ f U E₁ E₂ j, Plain U → (∀ X, mrow j ∉ (if second then E₁ else E₂) X) →
      (mrow j ∈ (ls.item (cwit f U E₁ E₂) (cdb U)).g [] ↔
        mrow j ∈ (if second then E₂ else E₁) (denote (cwit f U E₁ E₂) (cdb U) c)))
    (hgC : ∀ f U E₁ E₂ j, Plain U → (∀ X, mrow j ∉ (if second then E₁ else E₂) X) →
      (mrow j ∈ (lc.item (cwit f U E₁ E₂) (cdb U)).g [] ↔
        mrow j ∈ (if second then E₂ else E₁) (denote (cwit f U E₁ E₂) (cdb U) c')))
    (h : Told c c') : Told S C := by
  obtain ⟨f, U, spec, k, τ, hu, hplain, hlt, hnd, hτ⟩ := h
  refine ⟨f, U, (second, k, τ) :: spec, k + 1, tau (aliases S) ls.name k, hu, hplain, ?_, ?_, ?_⟩
  · intro e he
    rcases List.mem_cons.mp he with rfl | he
    · exact Nat.lt_succ_self k
    · exact Nat.lt_succ_of_lt (hlt e he)
  · simp only [List.map_cons, List.nodup_cons]
    refine ⟨fun hk => ?_, hnd⟩
    obtain ⟨e, he, hek⟩ := List.mem_map.mp hk
    exact absurd (hlt e he) (by rw [hek]; exact Nat.lt_irrefl k)
  · intro E₁ E₂ hresp
    obtain ⟨hin, hout⟩ := hresp (second, k, τ) List.mem_cons_self
    have h1 := tau_mem_denote f U E₁ E₂ hu S hS (aliases S) (fun _ => Iff.rfl) ls hls k
    have h2 := tau_mem_denote f U E₁ E₂ hu C hC (aliases S) hal lc hlc k
    rw [hname] at h2
    rw [h1, h2, hgS f U E₁ E₂ k hplain hout, hgC f U E₁ E₂ k hplain hout, hin, hin]
    exact hτ E₁ E₂ hresp.tail

/-- Marker `j` among the rows of `U` and what was made of two bags: only where it was made. -/
theorem mrow_mem_add {U : Multiset (Row CV)} (hU : Plain U) (j : Nat) (M : Multiset (Row CV)) :
    mrow j ∈ U + M ↔ mrow j ∈ M := by
  rw [Multiset.mem_add]
  exact ⟨fun h => h.resolve_left (mrow_not_mem hU j), Or.inr⟩

/-- **Two plans of one shape that the check does not accept are told apart.** -/
theorem compose_told : ∀ (n : Nat) (S C : Plan), shapeN n S C = true → checkN n S C = false → Told S C := by
  intro n
  induction n with
  | zero => intro S C h; simp [shapeN] at h
  | succ n ih =>
    intro S C hsh hck
    simp only [shapeN, Bool.and_eq_true, decide_eq_true_eq] at hsh
    obtain ⟨⟨⟨hS, hC⟩, hpreds⟩, hleaves⟩ := hsh
    have ndC : ((leaves C).map Leaf.name).Nodup := by rw [← aliases_eq]; exact wf_nodup C hC
    have hal : ∀ x, x ∈ aliases S ↔ x ∈ aliases C := by
      intro x
      rw [aliases_eq, aliases_eq]
      exact (names_of_leavesOk _ _ _ hleaves ndC).mem_iff.symm
    by_cases hkeys : ∃ f, keysEquiv (sel f (ties S)) (sel f (ties C)) = false
    · -- the two regions differ in their key classes
      obtain ⟨f, hf⟩ := hkeys
      simp only [keysEquiv, Bool.and_eq_false_iff, List.all_eq_false] at hf
      have go : ∀ (P Q : Plan), wf P = true → wf Q = true → (∀ x, x ∈ aliases P ↔ x ∈ aliases Q) →
          ∀ e ∈ sel f (ties Q), connected (sel f (ties P)) e.1 e.2 = false →
          ∃ (U : Multiset (Row CV)) (τ : Asg CV), urow ∈ U ∧ Plain U ∧ ∀ E₁ E₂,
            τ ∈ denote (cwit f U E₁ E₂) (cdb U) P ∧ ¬ τ ∈ denote (cwit f U E₁ E₂) (cdb U) Q := by
        intro P Q hP hQ hPQ e he hne
        let v : Col → Bool := fun c => connected (sel f (ties P)) e.1 c
        have hsep := separate (sel f (ties P)) e hne
        let U : Multiset (Row CV) := (((aliases P).map (crow v) : List (Row CV)) : Multiset (Row CV)) + {urow}
        have hUP : ∀ a ∈ aliases P, crow v a ∈ U := by
          intro a ha
          simp only [U, Multiset.mem_add, Multiset.mem_coe, List.mem_map]
          exact Or.inl ⟨a, ha, rfl⟩
        have hUQ : ∀ a ∈ aliases Q, crow v a ∈ U := fun a ha => hUP a ((hPQ a).mpr ha)
        have hstar : cstar v (aliases P) = cstar v (aliases Q) := by
          funext a
          simp only [cstar, hPQ a]
        refine ⟨U, cstar v (aliases P), ?_, ?_, fun E₁ E₂ => ⟨?_, fun hin => ?_⟩⟩
        · simp [U]
        · intro r hr n
          simp only [U, Multiset.mem_add, Multiset.mem_coe, List.mem_map, Multiset.mem_singleton] at hr
          rcases hr with ⟨a, _, rfl⟩ | rfl
          · rfl
          · rfl
        · exact (cstar_mem_denote f U E₁ E₂ v P hP hUP).mpr hsep.1
        · rw [hstar] at hin
          exact hsep.2 ((cstar_mem_denote f U E₁ E₂ v Q hQ hUQ).mp hin e he)
      rcases hf with ⟨e, he, hne⟩ | ⟨e, he, hne⟩
      · -- an equality of C that the classes of S do not give
        obtain ⟨U, τ, hu, hplain, hτ⟩ := go S C hS hC hal e he (by simpa using hne)
        exact ⟨f, U, [], 0, τ, hu, hplain, by simp, by simp, fun E₁ E₂ _ =>
          ⟨fun _ => (hτ E₁ E₂).2, fun _ => (hτ E₁ E₂).1⟩⟩
      · -- an equality of S that the classes of C do not give
        obtain ⟨U, τ, hu, hplain, hτ⟩ := go C S hC hS (fun x => (hal x).symm) e he (by simpa using hne)
        exact ⟨f, U, [], 0, τ, hu, hplain, by simp, by simp, fun E₁ E₂ _ =>
          ⟨fun h => absurd h (hτ E₁ E₂).2, fun h => absurd (hτ E₁ E₂).1 h⟩⟩
    · -- the key classes agree: a plan below a fence or a tested side is not accepted
      push Not at hkeys
      have hk0 := hkeys false
      have hk1 := hkeys true
      simp only [Bool.not_eq_false] at hk0 hk1
      have hlv : leavesOk (checkN n) (leaves S) (leaves C) = false := by
        by_contra hne
        simp only [Bool.not_eq_false] at hne
        have : checkN (n + 1) S C = true := by
          simp [checkN, hS, hC, hpreds, hk0, hk1, hne]
        rw [this] at hck
        exact Bool.noConfusion hck
      obtain ⟨ls, hls, lc, hlc, hok, hno⟩ := leavesOk_split _ _ _ _ hleaves hlv
      have hname := leafOk_name _ ls lc hok
      cases ls <;> cases lc <;> simp only [leafOk, Bool.and_eq_true, decide_eq_true_eq] at hok <;>
        try (exact absurd hok Bool.false_ne_true)
      · -- two scans
        obtain ⟨rfl, rfl⟩ := hok
        simp [leafOk] at hno
      · -- two maps
        obtain ⟨⟨rfl, rfl⟩, rfl⟩ := hok
        simp [leafOk] at hno
      · -- two joins along a preserved side: their tested sides
        rename_i a op reads t a' op' reads' t'
        obtain ⟨⟨⟨rfl, rfl⟩, rfl⟩, ht⟩ := hok
        have hnt : checkN n t t' = false := by simpa [leafOk] using hno
        refine told_up S C t t' hS hC hal _ _ hls hlc hname false ?_ ?_ (ih t t' ht hnt)
        · intro f U E₁ E₂ j hplain _
          simp only [Leaf.item, cwit, Bool.false_eq_true, ite_false]
          exact mrow_mem_add hplain j _
        · intro f U E₁ E₂ j hplain _
          simp only [Leaf.item, cwit, Bool.false_eq_true, ite_false]
          exact mrow_mem_add hplain j _
      · -- two fences with one operand
        rename_i a op c a' op' c'
        obtain ⟨⟨rfl, rfl⟩, hc⟩ := hok
        have hnc : checkN n c c' = false := by simpa [leafOk] using hno
        refine told_up S C c c' hS hC hal _ _ hls hlc hname false ?_ ?_ (ih c c' hc hnc)
        · intro f U E₁ E₂ j hplain _
          simp only [Leaf.item, cwit, Bool.false_eq_true, ite_false]
          exact mrow_mem_add hplain j _
        · intro f U E₁ E₂ j hplain _
          simp only [Leaf.item, cwit, Bool.false_eq_true, ite_false]
          exact mrow_mem_add hplain j _
      · -- two fences with two operands
        rename_i a op c d a' op' c' d'
        obtain ⟨⟨⟨rfl, rfl⟩, hc⟩, hd⟩ := hok
        have hncd : checkN n c c' = false ∨ checkN n d d' = false := by
          by_contra hboth
          push Not at hboth
          simp only [Bool.not_eq_false] at hboth
          simp [leafOk, hboth.1, hboth.2] at hno
        rcases hncd with hnc | hnd
        · refine told_up S C c c' hS hC hal _ _ hls hlc hname false ?_ ?_ (ih c c' hc hnc)
          · intro f U E₁ E₂ j hplain hout
            simp only [Leaf.item, cwit, Bool.false_eq_true, ite_false] at hout ⊢
            rw [Multiset.mem_add, mrow_mem_add hplain j _]
            exact ⟨fun h => h.resolve_right (hout _), Or.inl⟩
          · intro f U E₁ E₂ j hplain hout
            simp only [Leaf.item, cwit, Bool.false_eq_true, ite_false] at hout ⊢
            rw [Multiset.mem_add, mrow_mem_add hplain j _]
            exact ⟨fun h => h.resolve_right (hout _), Or.inl⟩
        · refine told_up S C d d' hS hC hal _ _ hls hlc hname true ?_ ?_ (ih d d' hd hnd)
          · intro f U E₁ E₂ j hplain hout
            simp only [Leaf.item, cwit, ite_true] at hout ⊢
            rw [Multiset.mem_add, mrow_mem_add hplain j _]
            exact ⟨fun h => h.resolve_left (hout _), Or.inr⟩
          · intro f U E₁ E₂ j hplain hout
            simp only [Leaf.item, cwit, ite_true] at hout ⊢
            rw [Multiset.mem_add, mrow_mem_add hplain j _]
            exact ⟨fun h => h.resolve_left (hout _), Or.inr⟩

/-! ## Operators that treat the markers as asked -/

open Classical in
/-- For every entry of `spec` for the first (`second = false`) or the second operand whose row is in the bag `X`,
its marker. -/
noncomputable def emit (second : Bool) (spec : List (Bool × Nat × Asg CV)) (X : Multiset (Asg CV)) :
    Multiset (Row CV) :=
  (((spec.filter (fun e => decide (e.1 = second ∧ e.2.2 ∈ X))).map (fun e => mrow e.2.1) : List (Row CV)) :
    Multiset (Row CV))

theorem mem_emit (second : Bool) (spec : List (Bool × Nat × Asg CV)) (X : Multiset (Asg CV)) (j : Nat) :
    mrow j ∈ emit second spec X ↔ ∃ e ∈ spec, e.1 = second ∧ e.2.2 ∈ X ∧ e.2.1 = j := by
  classical
  simp only [emit, Multiset.mem_coe, List.mem_map, List.mem_filter, decide_eq_true_eq]
  constructor
  · rintro ⟨e, ⟨he, hs, hX⟩, hm⟩
    exact ⟨e, he, hs, hX, mrow_inj hm⟩
  · rintro ⟨e, he, hs, hX, rfl⟩
    exact ⟨e, ⟨he, hs, hX⟩, rfl⟩

theorem resp_emit (spec : List (Bool × Nat × Asg CV)) (hnd : (spec.map (fun e => e.2.1)).Nodup) :
    Resp (emit false spec) (emit true spec) spec := by
  intro e he
  have huniq : ∀ e' ∈ spec, e'.2.1 = e.2.1 → e' = e := fun e' he' h =>
    List.inj_on_of_nodup_map hnd he' he h
  constructor
  · intro X
    have key : mrow e.2.1 ∈ emit e.1 spec X ↔ e.2.2 ∈ X := by
      rw [mem_emit]
      constructor
      · rintro ⟨e', he', _, hX, hj⟩
        rw [huniq e' he' hj] at hX
        exact hX
      · intro hX
        exact ⟨e, he, rfl, hX, rfl⟩
    cases hs : e.1 <;> simp only [hs] at key <;> simpa [hs] using key
  · intro X
    have key : mrow e.2.1 ∉ emit (!e.1) spec X := by
      rw [mem_emit]
      rintro ⟨e', he', hs, _, hj⟩
      rw [huniq e' he' hj] at hs
      cases h : e.1 <;> simp [h] at hs
    cases hs : e.1 <;> simp only [hs] at key <;> simpa [hs] using key

/-! ## The boundary -/

/-- **The check is exact across fences.** For a candidate `C` that has, at every depth, the operators and the
predicates of the reference plan `S` in well-formed regions, with any join trees and any key equalities: the check
accepts `C` exactly when `C` returns the bag of `S` under every interpretation and on every database. -/
theorem compose_boundary (S C : Plan) (h : shape S C = true) :
    check S C = true ↔
      ∀ (Val : Type) (I : Interp Val) (db : String → Multiset (Row Val)), denote I db C = denote I db S := by
  constructor
  · intro hc Val I db
    exact check_sound I db S C hc
  · intro heq
    by_contra hc
    simp only [Bool.not_eq_true] at hc
    obtain ⟨f, U, spec, k, τ, _, _, _, hnd, hτ⟩ := compose_told (size S + size C) S C h hc
    have := hτ (emit false spec) (emit true spec) (resp_emit spec hnd)
    rw [heq CV (cwit f U (emit false spec) (emit true spec)) (cdb U)] at this
    exact iff_not_self this

/-! ## The space of `candidate_boundary` is part of this one -/

theorem leafOk_mono (r₁ r₂ : Plan → Plan → Bool) (h : ∀ a b, r₁ a b = true → r₂ a b = true) :
    ∀ ls lc : Leaf, leafOk r₁ ls lc = true → leafOk r₂ ls lc = true := by
  intro ls lc hok
  cases ls <;> cases lc <;> simp only [leafOk, Bool.and_eq_true, decide_eq_true_eq] at hok ⊢ <;>
    first
      | exact absurd hok Bool.false_ne_true
      | exact hok
      | exact ⟨hok.1, h _ _ hok.2⟩
      | exact ⟨⟨hok.1.1, h _ _ hok.1.2⟩, h _ _ hok.2⟩

theorem leavesOk_mono (r₁ r₂ : Plan → Plan → Bool) (h : ∀ a b, r₁ a b = true → r₂ a b = true)
    (LS LC : List Leaf) (hok : leavesOk r₁ LS LC = true) : leavesOk r₂ LS LC = true := by
  simp only [leavesOk, Bool.and_eq_true, decide_eq_true_eq, List.all_eq_true, List.any_eq_true] at hok ⊢
  exact ⟨hok.1, fun lc hlc => by
    obtain ⟨ls, hls, hl⟩ := hok.2 lc hlc
    exact ⟨ls, hls, leafOk_mono r₁ r₂ h ls lc hl⟩⟩

/-- A plan the check accepts has the shape of the reference plan. -/
theorem shapeN_of_checkN : ∀ (n : Nat) (S C : Plan), checkN n S C = true → shapeN n S C = true := by
  intro n
  induction n with
  | zero => intro S C h; simp [checkN] at h
  | succ n ih =>
    intro S C h
    simp only [checkN, Bool.and_eq_true, decide_eq_true_eq] at h
    obtain ⟨⟨⟨⟨hS, hC⟩, hpreds⟩, _⟩, hleaves⟩ := h
    simp only [shapeN, Bool.and_eq_true, decide_eq_true_eq]
    exact ⟨⟨⟨hS, hC⟩, hpreds⟩, leavesOk_mono _ _ ih _ _ hleaves⟩

/-- The candidates of `candidate_boundary` (the leaves of the reference plan, the plans below its fences and tested
sides unchanged) have the shape of the reference plan, so `compose_boundary` covers them. -/
theorem shape_of_same_leaves (S C : Plan) (hS : wf S = true) (hSb : wfBelow S = true) (hC : wf C = true)
    (hl : (leaves C).Perm (leaves S)) (hp : (preds C).Perm (preds S)) : shape S C = true := by
  unfold shape
  obtain ⟨n, hn⟩ : ∃ n, size S + size C = n + 1 := ⟨size S + size C - 1, by have := size_pos S; omega⟩
  rw [hn]
  have hleaves : leavesOk (checkN n) (leaves S) (leaves C) = true :=
    leavesOk_of_perm (checkN n) n (fun t a b c => checkN_refl n t c a b) _ _ hl
      (fun l hl' => Leaf.good_mono (by have := size_pos C; omega) l (leaves_good S hSb l hl'))
  simp only [shapeN, Bool.and_eq_true, decide_eq_true_eq]
  exact ⟨⟨⟨hS, hC⟩, hp⟩, leavesOk_mono _ _ (shapeN_of_checkN n) _ _ hleaves⟩

/-- **No sound check accepts more.** A test of candidates that is sound under every interpretation accepts, among
the candidates with the shape of the reference plan, only candidates that `check` accepts. -/
theorem check_maximal (other : Plan → Plan → Bool)
    (hsound : ∀ S C, other S C = true →
      ∀ (Val : Type) (I : Interp Val) (db : String → Multiset (Row Val)), denote I db C = denote I db S)
    (S C : Plan) (h : shape S C = true) (ho : other S C = true) : check S C = true :=
  (compose_boundary S C h).mpr (hsound S C ho)

end Dbq

#print axioms Dbq.compose_boundary
#print axioms Dbq.check_maximal

/-! ## Examples: the space of `compose_boundary` -/

namespace Dbq.Examples

/-- The tree of `start` with `c` joined on another column: the same operators and predicates, well-formed, other
classes of equal columns. -/
def otherKey : Plan :=
  .filter p2 (.join .left [k "a" "id" "c" "k"]
    (.join .left [k "a" "id" "b" "id"] (.scan "a" "A" [p1]) (.scan "b" "B" [p3]))
    (.scan "c" "C" []))

#eval shape (nested start false) (nested edited true)    -- true: re-arranged below and above the fence
#eval check (nested start false) (nested edited true)    -- true
#eval shape (nested start false) (nested otherKey true)  -- true: below the fence, other key classes
#eval check (nested start false) (nested otherKey true)  -- false: by `compose_boundary`, some database tells them apart
#eval shape (nested start false) (nested mutant true)    -- false: a predicate replaced, not of this space
#eval shape semiStart semiTested                         -- false: another predicate in the tested side
#eval shape nestedFiltered crossed                       -- false: a filter crossed the fence

end Dbq.Examples
