import DbqCheck.Complete

/-!
# Where the check stops: the boundary of schedule equivalence

`Soundness.lean` proves that a plan the check accepts returns the bag of the start plan under every interpretation
(`check_sound`), and `Complete.lean` that a well-scoped arrangement is never refused (`applySchedule_complete`). This
file closes the circle on the space a schedule writes. For an arrangement `A` of the region of a reference plan `S`
(its leaves and its predicates, in any order and any tree), with join keys derived from `S`:

  `applySchedule S A` returns a plan  ⟺  `A` is well scoped  ⟺  `A` returns the bag of `S` under every interpretation.

So on this space the check is exact: it accepts every arrangement that no interpretation of predicates, maps, joins
along a preserved side and fences can tell apart from `S`, and for every arrangement it refuses there is a database and
an interpretation on which the two plans differ (`schedule_boundary`). Nothing an uninterpreted check could accept is
refused; what it refuses beyond that needs an interpretation (what a predicate or a fence computes), which is the
business of an equivalence prover, not of this check.

The witness is one interpretation over the values `Unit`: a predicate holds, and a map or a join along a preserved side
extends a row once, exactly when every column it reads is present in the row; key equality always holds; every table
and every fence has one row. A well-scoped plan then returns one row (`witness_single`), and a plan in which some
operator reads a column that is not produced below it returns none (`witness_empty`).
-/

namespace Dbq

/-! ## The witness interpretation -/

/-- Every value is present. -/
def present (vs : List (Option Unit)) : Bool := vs.all (fun v => v.isSome)

/-- The one row of every table, fence and extension. -/
def unitRow : Row Unit := fun _ => ()

def witness : Interp Unit where
  pred _ vs := present vs
  keq _ _ _ := true
  keq_symm := by intros; rfl
  keq_trans := by intros; rfl
  ext1 _ vs := if present vs then {unitRow} else 0
  ext2 _ vs _ := if present vs then {unitRow} else 0
  op1 _ _ := {unitRow}
  op2 _ _ _ := {unitRow}

/-- One row in every table. -/
def wdb : String → Multiset (Row Unit) := fun _ => {unitRow}

theorem present_map_val (ρ : Asg Unit) (cs : List Col) :
    present (cs.map (val ρ)) = true ↔ ∀ c ∈ cs, (ρ c.1).isSome = true := by
  simp [present, val, List.all_eq_true]

theorem single_isSome (a : String) (r : Row Unit) (x : String) :
    (single a r x).isSome = true ↔ x = a := by
  unfold single
  by_cases h : x = a <;> simp [h]

theorem merge_isSome (ρ₁ ρ₂ : Asg Unit) (x : String) :
    (merge ρ₁ ρ₂ x).isSome = true ↔ (ρ₁ x).isSome = true ∨ (ρ₂ x).isSome = true := by
  unfold merge
  cases h : ρ₁ x <;> simp

/-! ## Scoping does not read keys -/

theorem wellScoped_rekey (K : List Key) : ∀ A : Plan, wellScoped (rekey K A) = wellScoped A := by
  intro A
  induction A with
  | scan a t restr => rfl
  | filter p c ih => simp [rekey, wellScoped, ih, aliases_rekey]
  | join b ks l r ihl ihr => simp [rekey, wellScoped, ihl, ihr, aliases_rekey]
  | map a op reads c ih => simp [rekey, wellScoped, ih, aliases_rekey]
  | pjoin a op reads c t ih _ => simp [rekey, wellScoped, ih, aliases_rekey]
  | fence1 a op c _ => rfl
  | fence2 a op c₁ c₂ _ _ => rfl

theorem wellScoped_of_wf : ∀ P : Plan, wf P = true → wellScoped P = true := by
  intro P
  induction P with
  | scan a t restr => intro h; simpa [wf, wellScoped] using h
  | filter p c ih =>
    intro h
    simp only [wf, Bool.and_eq_true] at h
    simp only [wellScoped, Bool.and_eq_true]
    exact ⟨ih h.1, h.2⟩
  | join b ks l r ihl ihr =>
    intro h
    simp only [wf, Bool.and_eq_true] at h
    simp only [wellScoped, Bool.and_eq_true]
    exact ⟨⟨ihl h.1.1.1, ihr h.1.1.2⟩, h.1.2⟩
  | map a op reads c ih =>
    intro h
    simp only [wf, Bool.and_eq_true] at h
    simp only [wellScoped, Bool.and_eq_true]
    exact ⟨⟨ih h.1.1, h.1.2⟩, h.2⟩
  | pjoin a op reads c t ih _ =>
    intro h
    simp only [wf, Bool.and_eq_true] at h
    simp only [wellScoped, Bool.and_eq_true]
    exact ⟨⟨ih h.1.1, h.1.2⟩, h.2⟩
  | fence1 a op c _ => intro _; rfl
  | fence2 a op c₁ c₂ _ _ => intro _; rfl

/-! ## A well-scoped plan returns one row -/

theorem witness_single : ∀ P : Plan, wellScoped P = true →
    ∃ ρ : Asg Unit, denote witness wdb P = {ρ} ∧ ∀ x, (ρ x).isSome = true ↔ x ∈ aliases P := by
  intro P
  induction P with
  | scan a t restr =>
    intro h
    simp only [wellScoped, List.all_eq_true, decide_eq_true_eq] at h
    refine ⟨single a unitRow, ?_, fun x => by simp [single_isSome, aliases]⟩
    have hall : allHold witness restr [] (single a unitRow) = true := by
      simp only [allHold, List.all_eq_true, Bool.and_eq_true, List.all_nil, and_true]
      intro p hp
      show present (p.reads.map (val (single a unitRow))) = true
      rw [present_map_val]
      intro c hc
      rw [single_isSome]
      exact h p hp c hc
    simp [denote, wdb, Multiset.filter_singleton, hall]
  | filter p c ih =>
    intro h
    simp only [wellScoped, Bool.and_eq_true, List.all_eq_true, decide_eq_true_eq] at h
    obtain ⟨ρ, hd, hs⟩ := ih h.1
    refine ⟨ρ, ?_, fun x => by simpa [aliases] using hs x⟩
    have hh : holds witness p ρ = true := by
      show present (p.reads.map (val ρ)) = true
      rw [present_map_val]
      intro col hcol
      exact (hs col.1).2 (h.2 col hcol)
    simp [denote, hd, Multiset.filter_singleton, hh]
  | join b ks l r ihl ihr =>
    intro h
    simp only [wellScoped, Bool.and_eq_true] at h
    obtain ⟨ρl, hdl, hsl⟩ := ihl h.1.1
    obtain ⟨ρr, hdr, hsr⟩ := ihr h.1.2
    refine ⟨merge ρl ρr, ?_, fun x => ?_⟩
    · have hk : allHold witness [] ks (merge ρl ρr) = true := by
        simp [allHold, keyHolds, witness]
      simp [denote, hdl, hdr, Multiset.filter_singleton, hk]
    · rw [merge_isSome, hsl, hsr]
      simp [aliases]
  | map a op reads c ih =>
    intro h
    simp only [wellScoped, Bool.and_eq_true, List.all_eq_true, decide_eq_true_eq] at h
    obtain ⟨ρ, hd, hs⟩ := ih h.1.1
    have hp : present (reads.map (val ρ)) = true := by
      rw [present_map_val]
      intro col hcol
      exact (hs col.1).2 (h.1.2 col hcol)
    refine ⟨merge ρ (single a unitRow), ?_, fun x => ?_⟩
    · simp only [denote]
      rw [hd]
      simp [applyItem, witness, hp]
    · rw [merge_isSome, hs, single_isSome]
      simp [aliases]
  | pjoin a op reads c t ih _ =>
    intro h
    simp only [wellScoped, Bool.and_eq_true, List.all_eq_true, decide_eq_true_eq] at h
    obtain ⟨ρ, hd, hs⟩ := ih h.1.1
    have hp : present (reads.map (val ρ)) = true := by
      rw [present_map_val]
      intro col hcol
      exact (hs col.1).2 (h.1.2 col hcol)
    refine ⟨merge ρ (single a unitRow), ?_, fun x => ?_⟩
    · simp only [denote]
      rw [hd]
      simp [applyItem, witness, hp]
    · rw [merge_isSome, hs, single_isSome]
      simp [aliases]
  | fence1 a op c _ =>
    intro _
    exact ⟨single a unitRow, by simp [denote, witness], fun x => by simp [single_isSome, aliases]⟩
  | fence2 a op c₁ c₂ _ _ =>
    intro _
    exact ⟨single a unitRow, by simp [denote, witness], fun x => by simp [single_isSome, aliases]⟩

/-! ## A plan that reads out of scope returns nothing -/

theorem witness_empty : ∀ P : Plan, (aliases P).Nodup → wellScoped P = false → denote witness wdb P = 0 := by
  intro P
  induction P with
  | scan a t restr =>
    intro _ h
    have hall : allHold witness restr [] (single a unitRow) = false := by
      by_contra hne
      simp only [Bool.not_eq_false, allHold, List.all_eq_true, Bool.and_eq_true, List.all_nil, and_true] at hne
      have : wellScoped (.scan a t restr) = true := by
        simp only [wellScoped, List.all_eq_true, decide_eq_true_eq]
        intro p hp c hc
        have := hne p hp
        change present (p.reads.map (val (single a unitRow))) = true at this
        rw [present_map_val] at this
        exact (single_isSome a unitRow c.1).1 (this c hc)
      rw [this] at h
      exact Bool.noConfusion h
    simp [denote, wdb, Multiset.filter_singleton, hall]
  | filter p c ih =>
    intro hn h
    have hn' : (aliases c).Nodup := by simpa [aliases] using hn
    by_cases hc : wellScoped c = true
    · obtain ⟨ρ, hd, hs⟩ := witness_single c hc
      have hh : holds witness p ρ = false := by
        by_contra hne
        simp only [Bool.not_eq_false] at hne
        change present (p.reads.map (val ρ)) = true at hne
        rw [present_map_val] at hne
        have : wellScoped (.filter p c) = true := by
          simp only [wellScoped, Bool.and_eq_true, List.all_eq_true, decide_eq_true_eq]
          exact ⟨hc, fun col hcol => (hs col.1).1 (hne col hcol)⟩
        rw [this] at h
        exact Bool.noConfusion h
      simp [denote, hd, Multiset.filter_singleton, hh]
    · simp only [Bool.not_eq_true] at hc
      simp [denote, ih hn' hc]
  | join b ks l r ihl ihr =>
    intro hn h
    simp only [aliases, List.nodup_append] at hn
    obtain ⟨hnl, hnr, hdis⟩ := hn
    simp only [wellScoped, Bool.and_eq_false_iff] at h
    rcases h with (hl | hr) | hd
    · simp [denote, ihl hnl hl]
    · simp [denote, ihr hnr hr]
    · exfalso
      have : ((aliases l).all fun a => decide (a ∉ aliases r)) = true := by
        simp only [List.all_eq_true, decide_eq_true_eq]
        intro x hx hxr
        exact hdis x hx x hxr rfl
      rw [this] at hd
      exact Bool.noConfusion hd
  | map a op reads c ih =>
    intro hn h
    simp only [aliases, List.nodup_append, List.nodup_cons, List.not_mem_nil, not_false_eq_true,
      List.nodup_nil, and_self, true_and] at hn
    obtain ⟨hnc, hdis⟩ := hn
    have ha : a ∉ aliases c := fun hac => hdis a hac a (List.mem_singleton_self a) rfl
    by_cases hc : wellScoped c = true
    · obtain ⟨ρ, hd, hs⟩ := witness_single c hc
      have hp : present (reads.map (val ρ)) = false := by
        by_contra hne
        simp only [Bool.not_eq_false] at hne
        rw [present_map_val] at hne
        have : wellScoped (.map a op reads c) = true := by
          simp only [wellScoped, Bool.and_eq_true, List.all_eq_true, decide_eq_true_eq]
          exact ⟨⟨hc, fun col hcol => (hs col.1).1 (hne col hcol)⟩, ha⟩
        rw [this] at h
        exact Bool.noConfusion h
      simp only [denote]
      rw [hd]
      simp [applyItem, witness, hp]
    · simp only [Bool.not_eq_true] at hc
      simp [denote, applyItem, ih hnc hc]
  | pjoin a op reads c t ih _ =>
    intro hn h
    simp only [aliases, List.nodup_append, List.nodup_cons, List.not_mem_nil, not_false_eq_true,
      List.nodup_nil, and_self, true_and] at hn
    obtain ⟨hnc, hdis⟩ := hn
    have ha : a ∉ aliases c := fun hac => hdis a hac a (List.mem_singleton_self a) rfl
    by_cases hc : wellScoped c = true
    · obtain ⟨ρ, hd, hs⟩ := witness_single c hc
      have hp : present (reads.map (val ρ)) = false := by
        by_contra hne
        simp only [Bool.not_eq_false] at hne
        rw [present_map_val] at hne
        have : wellScoped (.pjoin a op reads c t) = true := by
          simp only [wellScoped, Bool.and_eq_true, List.all_eq_true, decide_eq_true_eq]
          exact ⟨⟨hc, fun col hcol => (hs col.1).1 (hne col hcol)⟩, ha⟩
        rw [this] at h
        exact Bool.noConfusion h
      simp only [denote]
      rw [hd]
      simp [applyItem, witness, hp]
    · simp only [Bool.not_eq_true] at hc
      simp [denote, applyItem, ih hnc hc]
  | fence1 a op c _ => intro _ h; exact absurd h (by simp [wellScoped])
  | fence2 a op c₁ c₂ _ _ => intro _ h; exact absurd h (by simp [wellScoped])

/-! ## The boundary -/

/-- **The check is exact on the schedule space.** For an arrangement `A` with the leaves and the predicates of a
well-formed reference plan `S` whose key equalities are over columns of leaves, keyed from `S` as a schedule is: the
schedule is accepted exactly when the arrangement is well scoped, and exactly when it returns the bag of `S` under every
interpretation and on every database. A refused arrangement is told apart from `S` by one database and one
interpretation (`witness`, `wdb`). -/
theorem schedule_boundary (S A : Plan) (hS : wf S = true) (hSb : wfBelow S = true)
    (hl : (leaves A).Perm (leaves S)) (hp : (preds A).Perm (preds S))
    (hk : ∀ k ∈ keys S, k.2.1.1 ∈ leafAliases A ∧ k.2.2.1 ∈ leafAliases A) :
    ((applySchedule S A).isSome = true ↔ wellScoped A = true) ∧
    (wellScoped A = true ↔
      ∀ (Val : Type) (I : Interp Val) (db : String → Multiset (Row Val)),
        denote I db (rekey (keys S) A) = denote I db S) := by
  have hcomp := applySchedule_complete S A hS hSb hl hp hk
  have hnodup : (aliases (rekey (keys S) A)).Nodup := by
    rw [aliases_rekey, aliases_eq, ((hl.map Leaf.name).nodup_iff), ← aliases_eq]
    exact wf_nodup S hS
  refine ⟨⟨fun h => ?_, fun h => by simp [hcomp h]⟩, ⟨fun h Val I db => ?_, fun h => ?_⟩⟩
  · by_contra hA
    simp only [Bool.not_eq_true] at hA
    have hnone : applySchedule S A = none := by
      unfold applySchedule
      have : check S (rekey (keys S) A) = false := by
        by_contra hc
        simp only [Bool.not_eq_false] at hc
        -- an accepted plan is well-formed, hence well scoped
        have hw : wf (rekey (keys S) A) = true := by
          unfold check at hc
          obtain ⟨n, hn⟩ : ∃ n, size S + size (rekey (keys S) A) = n + 1 :=
            ⟨size S + size (rekey (keys S) A) - 1, by have := size_pos S; omega⟩
          rw [hn] at hc
          simp only [checkN, Bool.and_eq_true] at hc
          exact hc.1.1.1.2
        have := wellScoped_of_wf _ hw
        rw [wellScoped_rekey, hA] at this
        exact Bool.noConfusion this
      simp [this]
    rw [hnone] at h
    exact Bool.noConfusion h
  · exact applySchedule_sound I db S A _ (hcomp h)
  · by_contra hA
    simp only [Bool.not_eq_true] at hA
    have hC := witness_empty (rekey (keys S) A) hnodup (by rw [wellScoped_rekey]; exact hA)
    obtain ⟨ρ, hd, _⟩ := witness_single S (wellScoped_of_wf S hS)
    have := h Unit witness wdb
    rw [hC, hd] at this
    exact Multiset.singleton_ne_zero ρ this.symm

/-! ## The closure the check computes is complete

`connected E c d` runs `step E` as many times as `E` has equalities. Each round either adds nothing (and then nothing
is ever added again) or makes one more equality have both of its columns inside, so after `E.length` rounds the set is
closed under the equalities: `reach E c` is the whole class of `c`. -/

section Reach

variable (E : List (Col × Col))

/-- How many equalities have both columns in `S`. -/
def inside (S : List Col) : Nat := E.countP (fun k => decide (k.1 ∈ S) && decide (k.2 ∈ S))

theorem mem_step_iff {S : List Col} {x : Col} :
    x ∈ step E S ↔ x ∈ S ∨ ∃ k ∈ E, (k.1 ∈ S ∧ x = k.2) ∨ (k.1 ∉ S ∧ k.2 ∈ S ∧ x = k.1) := by
  simp only [step, List.mem_append, List.mem_filterMap]
  constructor
  · rintro (h | ⟨k, hk, hkx⟩)
    · exact Or.inl h
    · right
      refine ⟨k, hk, ?_⟩
      by_cases h1 : k.1 ∈ S
      · simp only [h1, ite_true, Option.some.injEq] at hkx
        exact Or.inl ⟨h1, hkx.symm⟩
      · by_cases h2 : k.2 ∈ S
        · simp only [h1, h2, ite_true, ite_false, Option.some.injEq] at hkx
          exact Or.inr ⟨h1, h2, hkx.symm⟩
        · simp [h1, h2] at hkx
  · rintro (h | ⟨k, hk, (⟨h1, rfl⟩ | ⟨h1, h2, rfl⟩)⟩)
    · exact Or.inl h
    · exact Or.inr ⟨k, hk, by simp [h1]⟩
    · exact Or.inr ⟨k, hk, by simp [h1, h2]⟩

theorem step_congr {S S' : List Col} (h : ∀ x, x ∈ S ↔ x ∈ S') : ∀ x, x ∈ step E S ↔ x ∈ step E S' := by
  intro x
  simp only [mem_step_iff, h]

theorem countP_lt {α : Type} (l : List α) (p q : α → Bool) (hpq : ∀ x ∈ l, p x = true → q x = true)
    (hx : ∃ x ∈ l, p x = false ∧ q x = true) : l.countP p < l.countP q := by
  induction l with
  | nil => obtain ⟨x, hx, _⟩ := hx; simp at hx
  | cons a l ih =>
    simp only [List.countP_cons]
    have hmono : l.countP p ≤ l.countP q :=
      List.countP_mono_left (fun x hx hp => hpq x (List.mem_cons_of_mem a hx) hp)
    have ha : (if p a = true then 1 else 0) ≤ (if q a = true then 1 else 0) := by
      by_cases hpa : p a = true
      · simp [hpa, hpq a List.mem_cons_self hpa]
      · simp [hpa]
    obtain ⟨x, hxm, hpx, hqx⟩ := hx
    rcases List.mem_cons.mp hxm with rfl | hxl
    · simp [hpx, hqx]
      omega
    · have := ih (fun y hy => hpq y (List.mem_cons_of_mem a hy)) ⟨x, hxl, hpx, hqx⟩
      omega

/-- A round that adds a column makes one more equality lie inside. -/
theorem inside_lt {S : List Col} (h : ∃ w ∈ step E S, w ∉ S) : inside E S < inside E (step E S) := by
  obtain ⟨w, hw, hwS⟩ := h
  rw [mem_step_iff] at hw
  rcases hw with hw | ⟨k, hk, hkw⟩
  · exact absurd hw hwS
  · unfold inside
    refine countP_lt E _ _ (fun x _ hx => ?_) ⟨k, hk, ?_, ?_⟩
    · simp only [Bool.and_eq_true, decide_eq_true_eq] at hx ⊢
      exact ⟨mem_step_of_mem hx.1, mem_step_of_mem hx.2⟩
    · rcases hkw with ⟨_, rfl⟩ | ⟨_, _, rfl⟩ <;> simp [hwS]
    · simp only [Bool.and_eq_true, decide_eq_true_eq]
      rcases hkw with ⟨h1, rfl⟩ | ⟨h1, h2, rfl⟩
      · exact ⟨mem_step_of_mem h1, edge_step hk h1⟩
      · exact ⟨edge_step_flip hk h2, mem_step_of_mem h2⟩

/-- After `n` rounds the set is closed already, or `n` equalities lie inside it. -/
theorem reach_fix (c : Col) : ∀ n : ℕ,
    (∀ x, x ∈ Nat.repeat (step E) (n + 1) [c] → x ∈ Nat.repeat (step E) n [c]) ∨
      n ≤ inside E (Nat.repeat (step E) n [c]) := by
  intro n
  induction n with
  | zero => exact Or.inr (Nat.zero_le _)
  | succ n ih =>
    by_cases hfix : ∀ x, x ∈ Nat.repeat (step E) (n + 1) [c] → x ∈ Nat.repeat (step E) n [c]
    · left
      have heq : ∀ x, x ∈ Nat.repeat (step E) (n + 1) [c] ↔ x ∈ Nat.repeat (step E) n [c] :=
        fun x => ⟨hfix x, fun hx => mem_step_of_mem hx⟩
      intro x hx
      exact (step_congr E heq x).mp hx
    · right
      push Not at hfix
      rcases ih with ih | ih
      · obtain ⟨x, hx, hxn⟩ := hfix
        exact absurd (ih x hx) hxn
      · have := inside_lt E hfix
        change n + 1 ≤ inside E (step E (Nat.repeat (step E) n [c]))
        omega

/-- One more round adds nothing to `reach`. -/
theorem reach_step_sub (c : Col) : ∀ x, x ∈ step E (reach E c) → x ∈ reach E c := by
  rcases reach_fix E c E.length with h | h
  · exact h
  · have hlen : inside E (reach E c) = E.length :=
      le_antisymm (List.countP_le_length) h
    have hall : ∀ k ∈ E, k.1 ∈ reach E c ∧ k.2 ∈ reach E c := by
      intro k hk
      have := (List.countP_eq_length.mp hlen) k hk
      simpa using this
    intro x hx
    rw [mem_step_iff] at hx
    rcases hx with hx | ⟨k, hk, (⟨_, rfl⟩ | ⟨_, _, rfl⟩)⟩
    · exact hx
    · exact (hall k hk).2
    · exact (hall k hk).1

theorem self_mem_reach (c : Col) : c ∈ reach E c :=
  mem_iterate_of_mem E _ [c] c (List.mem_singleton_self c)

/-- `reach` is closed under the equalities, in both directions. -/
theorem reach_closed (c : Col) {u w : Col} (h : (u, w) ∈ E) : u ∈ reach E c ↔ w ∈ reach E c :=
  ⟨fun hu => reach_step_sub E c w (edge_step h hu), fun hw => reach_step_sub E c u (edge_step_flip h hw)⟩

end Reach

/-! ## A candidate whose keys are written out

A plan may reach the check without a schedule: as a whole module, from a patch, or from the engine's enumerator. If it
has the leaves and the predicates of `S` and is well-formed, the check refuses it only for its key equalities, and then
one database tells the two apart: values in `Bool`, every table, extension and fence returning one row per name of the
plan, and the row of a name read off a valuation of the columns that satisfies the key equalities of one plan and not
an equality of the other. -/

section Keys

/-- Key equality of flag `f` is equality of values; the other flag always holds; predicates always hold; every table,
extension and fence returns the rows `U`. -/
def kwit (f : Bool) (U : Multiset (Row Bool)) : Interp Bool where
  pred _ _ := true
  keq b x y := if b = f then decide (x = y) else true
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
  ext2 _ _ _ := U
  op1 _ _ := U
  op2 _ _ _ := U

def kdb (U : Multiset (Row Bool)) : String → Multiset (Row Bool) := fun _ => U

/-- The row of a name, read off a valuation of the columns. -/
def rowOf (v : Col → Bool) (a : String) : Row Bool := fun n => v (a, n)

/-- Every name of `A` with its row, and nothing else. -/
def star (v : Col → Bool) (A : List String) : Asg Bool := fun a => if a ∈ A then some (rowOf v a) else none

theorem val_star (v : Col → Bool) (A : List String) {c : Col} (h : c.1 ∈ A) : val (star v A) c = some (v c) := by
  simp [val, star, h, rowOf]

theorem evalItems_star (v : Col → Bool) : ∀ (L : List (Item Bool)) (X : Multiset (Asg Bool)) (ρ : Asg Bool),
    (L.map Item.name).Nodup → (∀ x ∈ L, ∀ vs, rowOf v x.name ∈ x.g vs) → ρ ∈ X →
    (∀ a ∈ L.map Item.name, ρ a = none) →
    (fun a => if a ∈ L.map Item.name then some (rowOf v a) else ρ a) ∈ evalItems L X := by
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
    have hρ' : merge ρ (single x.name (rowOf v x.name)) ∈ applyItem x X := by
      simp only [applyItem, Multiset.mem_bind, Multiset.mem_map]
      exact ⟨ρ, hρ, rowOf v x.name, hg x List.mem_cons_self _, rfl⟩
    have hnone' : ∀ a ∈ L.map Item.name, merge ρ (single x.name (rowOf v x.name)) a = none := by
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

/-- On this database, the row `star` is in the rows of a well-formed region whose names are among `A`. -/
theorem star_mem_rows (f : Bool) (v : Col → Bool) (A : List String) (P : Plan) (hP : wf P = true)
    (hA : ∀ a ∈ aliases P, a ∈ A) :
    star v (aliases P) ∈ rows (kwit f ((A.map (rowOf v) : List (Row Bool)) : Multiset (Row Bool)))
      (kdb ((A.map (rowOf v) : List (Row Bool)) : Multiset (Row Bool))) P := by
  unfold rows
  have hnames : ((leaves P).map (Leaf.item (kwit f ((A.map (rowOf v) : List (Row Bool)) : Multiset (Row Bool)))
      (kdb ((A.map (rowOf v) : List (Row Bool)) : Multiset (Row Bool))))).map Item.name = aliases P := by
    rw [items_alias, ← aliases_eq]
  have := evalItems_star v ((leaves P).map (Leaf.item _ _)) {emptyAsg} emptyAsg
    (by rw [hnames]; exact wf_nodup P hP)
    (by
      intro x hx vs
      simp only [List.mem_map] at hx
      obtain ⟨l, hl, rfl⟩ := hx
      have hname : l.name ∈ A := hA _ (by rw [aliases_eq]; exact List.mem_map_of_mem hl)
      have hmem : rowOf v l.name ∈ ((A.map (rowOf v) : List (Row Bool)) : Multiset (Row Bool)) := by
        simp only [Multiset.mem_coe, List.mem_map]
        exact ⟨l.name, hname, rfl⟩
      cases l <;> simpa [Leaf.item, kwit, kdb, Leaf.name] using hmem)
    (Multiset.mem_singleton_self _) (fun _ _ => rfl)
  rw [hnames] at this
  convert this using 1
  funext a
  simp [star, emptyAsg]

/-- On this database, `star` is in the result of a well-formed region exactly when the valuation satisfies its key
equalities of flag `f`. -/
theorem star_mem_denote (f : Bool) (v : Col → Bool) (A : List String) (P : Plan) (hP : wf P = true)
    (hA : ∀ a ∈ aliases P, a ∈ A) :
    star v (aliases P) ∈ denote (kwit f ((A.map (rowOf v) : List (Row Bool)) : Multiset (Row Bool)))
        (kdb ((A.map (rowOf v) : List (Row Bool)) : Multiset (Row Bool))) P ↔
      ∀ e ∈ sel f (keys P), v e.1 = v e.2 := by
  rw [denote_eq _ _ P hP, Multiset.mem_filter]
  simp only [star_mem_rows f v A P hP hA, true_and]
  simp only [allHold, holds, kwit, List.all_eq_true, Bool.and_eq_true, List.all_eq_true]
  constructor
  · rintro ⟨_, hk⟩ e he
    have hke := hk (f, e) (mem_sel.mp he)
    have hs := keys_scoped P hP (f, e) (mem_sel.mp he)
    simp only [keyHolds, ite_true, val_star v _ hs.1, val_star v _ hs.2.1, decide_eq_true_eq,
      Option.some.injEq] at hke
    exact hke
  · intro h
    refine ⟨fun _ _ => trivial, fun k hk => ?_⟩
    have hs := keys_scoped P hP k hk
    simp only [keyHolds, val_star v _ hs.1, val_star v _ hs.2.1]
    by_cases hkf : k.1 = f
    · simp only [hkf, ite_true, decide_eq_true_eq, Option.some.injEq]
      exact h k.2 (mem_sel.mpr (by rw [← hkf]; exact hk))
    · simp [hkf]

/-- Two lists of equalities that do not generate the same classes are told apart by a valuation that satisfies one
of them: the columns tied to the first column of the missing equality get `true`, all others `false`. -/
theorem separate (E₁ : List (Col × Col)) (e : Col × Col) (he : connected E₁ e.1 e.2 = false) :
    (∀ e' ∈ E₁, (fun c => connected E₁ e.1 c) e'.1 = (fun c => connected E₁ e.1 c) e'.2) ∧
      (fun c => connected E₁ e.1 c) e.1 ≠ (fun c => connected E₁ e.1 c) e.2 := by
  refine ⟨fun e' he' => ?_, ?_⟩
  · simp only [connected]
    have := reach_closed E₁ e.1 (u := e'.1) (w := e'.2) he'
    by_cases h1 : e'.1 ∈ reach E₁ e.1
    · simp [h1, this.mp h1]
    · have h2 : e'.2 ∉ reach E₁ e.1 := fun h => h1 (this.mpr h)
      simp [h1, h2]
  · simp only [connected] at he ⊢
    simp [self_mem_reach, he]

end Keys

/-- **The check is exact on rearrangements with written keys.** A well-formed candidate `C` with the leaves and the
predicates of a well-formed reference plan `S` passes the check exactly when it returns the bag of `S` under every
interpretation and on every database. When it fails, its key equalities and those of `S` generate different classes,
and one database with values in `Bool` tells the two plans apart. -/
theorem candidate_boundary (S C : Plan) (hS : wf S = true) (hSb : wfBelow S = true) (hC : wf C = true)
    (hl : (leaves C).Perm (leaves S)) (hp : (preds C).Perm (preds S)) :
    check S C = true ↔
      ∀ (Val : Type) (I : Interp Val) (db : String → Multiset (Row Val)), denote I db C = denote I db S := by
  constructor
  · intro h Val I db
    exact check_sound I db S C h
  · intro h
    by_contra hc
    simp only [Bool.not_eq_true] at hc
    have hal : ∀ a, a ∈ aliases C ↔ a ∈ aliases S := by
      intro a
      rw [aliases_eq, aliases_eq]
      exact (hl.map Leaf.name).mem_iff
    -- everything but the key classes holds
    obtain ⟨n, hn⟩ : ∃ n, size S + size C = n + 1 := ⟨size S + size C - 1, by have := size_pos S; omega⟩
    have hleaves : leavesOk (checkN n) (leaves S) (leaves C) = true :=
      leavesOk_of_perm (checkN n) n (fun t a b c => checkN_refl n t c a b) _ _ hl
        (fun l hl' => Leaf.good_mono (by have := size_pos C; omega) l (leaves_good S hSb l hl'))
    have hkeys : ∃ f, keysEquiv (sel f (keys S)) (sel f (keys C)) = false := by
      by_contra hno
      push Not at hno
      have : check S C = true := by
        unfold check
        rw [hn]
        simp [checkN, hS, hC, hp, hleaves, hno false, hno true]
      rw [this] at hc
      exact Bool.noConfusion hc
    obtain ⟨f, hf⟩ := hkeys
    simp only [keysEquiv, Bool.and_eq_false_iff, List.all_eq_false] at hf
    -- the database of one side's classes, over the names of S
    have go : ∀ (P Q : Plan), wf P = true → wf Q = true → (∀ a, a ∈ aliases P ↔ a ∈ aliases S) →
        (∀ a, a ∈ aliases Q ↔ a ∈ aliases S) →
        ∀ e ∈ sel f (keys Q), connected (sel f (keys P)) e.1 e.2 = false →
        ∃ (I : Interp Bool) (db : String → Multiset (Row Bool)), denote I db P ≠ denote I db Q := by
      intro P Q hP hQ hPS hQS e he hne
      let v : Col → Bool := fun c => connected (sel f (keys P)) e.1 c
      let A := aliases S
      have hsep := separate (sel f (keys P)) e hne
      refine ⟨kwit f ((A.map (rowOf v) : List (Row Bool)) : Multiset (Row Bool)),
        kdb ((A.map (rowOf v) : List (Row Bool)) : Multiset (Row Bool)), fun hPQ => ?_⟩
      have hstar : star v (aliases P) = star v (aliases Q) := by
        funext a
        simp only [star, hPS a, hQS a]
      have hinP := (star_mem_denote f v A P hP (fun a ha => (hPS a).mp ha)).mpr hsep.1
      rw [hPQ, hstar] at hinP
      have := (star_mem_denote f v A Q hQ (fun a ha => (hQS a).mp ha)).mp hinP e he
      exact hsep.2 this
    rcases hf with ⟨e, he, hne⟩ | ⟨e, he, hne⟩
    · -- an equality of C that S's classes do not give
      obtain ⟨I, db, hd⟩ := go S C hS hC (fun _ => Iff.rfl) hal e he (by simpa using hne)
      exact hd (h Bool I db).symm
    · -- an equality of S that C's classes do not give
      obtain ⟨I, db, hd⟩ := go C S hC hS hal (fun _ => Iff.rfl) e he (by simpa using hne)
      exact hd (h Bool I db)

end Dbq

#print axioms Dbq.schedule_boundary
#print axioms Dbq.candidate_boundary
