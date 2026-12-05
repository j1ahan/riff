import DbqCheck.Schedule

/-!
# A schedule is refused only for scoping

`Schedule.lean` shows that whatever `applySchedule` returns is right. This file shows the other direction for the
model: it returns something for every arrangement that a schedule can sensibly write. If the arrangement `A`

* has the leaves of the reference plan `S` (in any order) and its predicates (in any order),
* is *well scoped*: every filter, map and preserved-side join stands above the operators whose columns it reads, and no
  name is produced twice (`wellScoped`, rules 5 and 6 without the keys, which a schedule does not write),
* and the key equalities of `S` are over columns of leaves,

then `applySchedule S A = some (rekey (keys S) A)` (`applySchedule_complete`). So in the model the check behind a
schedule has no false refusals: join order, build side, the place of a filter along its region are all free, and
only scoping can make a schedule illegal. `check_refl` is the special case that a plan passes against itself.

Both need the plans below fences and on tested sides to be well-formed at every depth (`wfBelow`), because the
check descends into them.
-/

namespace Dbq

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

/-- `reach` is the least set that holds its start and is closed under the equalities. -/
theorem reach_min (E : List (Col × Col)) (T : Col → Prop) (hT : ∀ u w, (u, w) ∈ E → (T u ↔ T w)) :
    ∀ (n : ℕ) (S : List Col), (∀ x ∈ S, T x) → ∀ x ∈ Nat.repeat (step E) n S, T x := by
  intro n
  induction n with
  | zero => intro S hS x hx; exact hS x hx
  | succ n ih =>
    intro S hS x hx
    change x ∈ step E (Nat.repeat (step E) n S) at hx
    rw [mem_step_iff] at hx
    rcases hx with hx | ⟨k, hk, (⟨h1, rfl⟩ | ⟨_, h2, rfl⟩)⟩
    · exact ih S hS x hx
    · exact (hT k.1 k.2 hk).mp (ih S hS _ h1)
    · exact (hT k.1 k.2 hk).mpr (ih S hS _ h2)

/-- More equalities tie more columns together. -/
theorem connected_mono {E E' : List (Col × Col)} (h : ∀ e ∈ E, e ∈ E') {a b : Col}
    (hc : connected E a b = true) : connected E' a b = true := by
  simp only [connected, decide_eq_true_eq] at hc ⊢
  exact reach_min E (fun x => x ∈ reach E' a) (fun u w huw => reach_closed E' a (h _ huw)) E.length [a]
    (fun x hx => by rw [List.mem_singleton.mp hx]; exact self_mem_reach E' a) b hc

theorem sel_append (b : Bool) (K F : List Key) : sel b (K ++ F) = sel b K ++ sel b F := by
  simp [sel, List.filterMap_append]

/-- Rule 2 over all the equalities of two regions follows from rule 2 over their join keys, when the two have the
same predicates: the equalities that predicates carry are then the same on both sides. -/
theorem keysEquiv_ties (S C : Plan) (hp : (preds C).Perm (preds S)) (f : Bool)
    (h : keysEquiv (sel f (keys S)) (sel f (keys C)) = true) :
    keysEquiv (sel f (ties S)) (sel f (ties C)) = true := by
  have heq : ∀ e, e ∈ sel f (eqs C) ↔ e ∈ sel f (eqs S) := by
    intro e
    simp only [mem_sel, eqs, List.mem_filterMap]
    constructor
    · rintro ⟨p, hp', hk⟩; exact ⟨p, hp.mem_iff.mp hp', hk⟩
    · rintro ⟨p, hp', hk⟩; exact ⟨p, hp.mem_iff.mpr hp', hk⟩
  simp only [keysEquiv, Bool.and_eq_true, List.all_eq_true] at h ⊢
  simp only [ties, sel_append, List.mem_append]
  constructor
  · rintro e (he | he)
    · exact connected_mono (fun x hx => List.mem_append_left _ hx) (h.1 e he)
    · exact connected_edge (a := e.1) (b := e.2) (List.mem_append_right _ ((heq e).mp he))
  · rintro e (he | he)
    · exact connected_mono (fun x hx => List.mem_append_left _ hx) (h.2 e he)
    · exact connected_edge (a := e.1) (b := e.2) (List.mem_append_right _ ((heq e).mpr he))

/-! ## Derived keys come from the two sides -/

theorem mem_derive_sides {E : List (Col × Col)} {al ar : List String} {e : Col × Col} (h : e ∈ derive E al ar) :
    e.1.1 ∈ al ∧ e.2.1 ∈ ar := by
  simp only [derive, List.mem_flatMap, List.mem_map, List.mem_filter, decide_eq_true_eq] at h
  obtain ⟨a, ⟨_, ha⟩, b, ⟨⟨_, hb⟩, _⟩, rfl⟩ := h
  exact ⟨ha, hb⟩

theorem mem_deriveKeys_sides {K : List Key} {al ar : List String} {k : Key} (h : k ∈ deriveKeys K al ar) :
    k.2.1.1 ∈ al ∧ k.2.2.1 ∈ ar := by
  simp only [deriveKeys, List.mem_append, List.mem_map] at h
  rcases h with ⟨e, he, rfl⟩ | ⟨e, he, rfl⟩ <;> exact mem_derive_sides he

/-! ## Scoping -/

/-- Rules 5 and 6 for an arrangement, without the keys: every column is read above the operator that produces it
and no name is produced twice. This is all a tree written in a schedule can get wrong. -/
def wellScoped : Plan → Bool
  | .scan a _ restr => restr.all (fun p => p.reads.all (fun c => decide (c.1 = a)))
  | .filter p c => wellScoped c && p.reads.all (fun col => decide (col.1 ∈ aliases c))
  | .join _ _ l r => wellScoped l && wellScoped r && (aliases l).all (fun a => decide (a ∉ aliases r))
  | .map a _ reads c =>
      wellScoped c && reads.all (fun col => decide (col.1 ∈ aliases c)) && decide (a ∉ aliases c)
  | .pjoin a _ reads c _ =>
      wellScoped c && reads.all (fun col => decide (col.1 ∈ aliases c)) && decide (a ∉ aliases c)
  | .fence1 _ _ _ => true
  | .fence2 _ _ _ _ => true

/-- A well-scoped arrangement, keyed from any list of equalities, is well-formed: derived keys are sided by
construction. -/
theorem wf_rekey (K : List Key) : ∀ A : Plan, wellScoped A = true → wf (rekey K A) = true := by
  intro A
  induction A with
  | scan a t restr => intro h; simpa [rekey, wf, wellScoped] using h
  | filter p c ih =>
      intro h
      simp only [wellScoped, Bool.and_eq_true] at h
      simp only [rekey, wf, Bool.and_eq_true, aliases_rekey]
      exact ⟨ih h.1, h.2⟩
  | join b ks l r ihl ihr =>
      intro h
      simp only [wellScoped, Bool.and_eq_true] at h
      simp only [rekey, wf, Bool.and_eq_true, aliases_rekey]
      refine ⟨⟨⟨ihl h.1.1, ihr h.1.2⟩, h.2⟩, ?_⟩
      rw [List.all_eq_true]
      intro k hk
      have hs := mem_deriveKeys_sides hk
      simp [hs.1, hs.2]
  | map a op reads c ih =>
      intro h
      simp only [wellScoped, Bool.and_eq_true] at h
      simp only [rekey, wf, Bool.and_eq_true, aliases_rekey]
      exact ⟨⟨ih h.1.1, h.1.2⟩, h.2⟩
  | pjoin a op reads c t ih _ =>
      intro h
      simp only [wellScoped, Bool.and_eq_true] at h
      simp only [rekey, wf, Bool.and_eq_true, aliases_rekey]
      exact ⟨⟨ih h.1.1, h.1.2⟩, h.2⟩
  | fence1 a op c _ => intro _; rfl
  | fence2 a op c₁ c₂ _ _ => intro _; rfl

theorem leaves_rekey (K : List Key) : ∀ A : Plan, leaves (rekey K A) = leaves A := by
  intro A
  induction A with
  | scan a t restr => rfl
  | filter p c ih => simpa [rekey, leaves] using ih
  | join b ks l r ihl ihr => simp [rekey, leaves, ihl, ihr]
  | map a op reads c ih => simp [rekey, leaves, ih]
  | pjoin a op reads c t ih _ => simp [rekey, leaves, ih]
  | fence1 a op c _ => rfl
  | fence2 a op c₁ c₂ _ _ => rfl

theorem preds_rekey (K : List Key) : ∀ A : Plan, preds (rekey K A) = preds A := by
  intro A
  induction A with
  | scan a t restr => rfl
  | filter p c ih => simp [rekey, preds, ih]
  | join b ks l r ihl ihr => simp [rekey, preds, ihl, ihr]
  | map a op reads c ih => simpa [rekey, preds] using ih
  | pjoin a op reads c t ih _ => simpa [rekey, preds] using ih
  | fence1 a op c _ => rfl
  | fence2 a op c₁ c₂ _ _ => rfl

/-! ## The plans below fences -/

/-- Every plan below a fence or on a tested side is well-formed, at every depth. -/
def wfBelow : Plan → Bool
  | .scan _ _ _ => true
  | .filter _ c => wfBelow c
  | .join _ _ l r => wfBelow l && wfBelow r
  | .map _ _ _ c => wfBelow c
  | .pjoin _ _ _ c t => wfBelow c && (wf t && wfBelow t)
  | .fence1 _ _ c => wf c && wfBelow c
  | .fence2 _ _ c₁ c₂ => (wf c₁ && wfBelow c₁) && (wf c₂ && wfBelow c₂)

theorem size_pos (P : Plan) : 0 < size P := by
  cases P <;> simp only [size] <;> omega

/-- What the check needs of a leaf to accept it against itself: the plans it fences are well-formed at every depth
and of size at most `n`. -/
def Leaf.good (n : Nat) : Leaf → Prop
  | .scan _ _ => True
  | .map _ _ _ => True
  | .pjoin _ _ _ t => wf t = true ∧ wfBelow t = true ∧ size t ≤ n
  | .fence1 _ _ c => wf c = true ∧ wfBelow c = true ∧ size c ≤ n
  | .fence2 _ _ c₁ c₂ =>
      (wf c₁ = true ∧ wfBelow c₁ = true ∧ size c₁ ≤ n) ∧ (wf c₂ = true ∧ wfBelow c₂ = true ∧ size c₂ ≤ n)

theorem Leaf.good_mono {n m : Nat} (h : n ≤ m) : ∀ l : Leaf, l.good n → l.good m
  | .scan _ _, _ => trivial
  | .map _ _ _, _ => trivial
  | .pjoin _ _ _ _, ⟨a, b, c⟩ => ⟨a, b, Nat.le_trans c h⟩
  | .fence1 _ _ _, ⟨a, b, c⟩ => ⟨a, b, Nat.le_trans c h⟩
  | .fence2 _ _ _ _, ⟨⟨a, b, c⟩, ⟨a', b', c'⟩⟩ => ⟨⟨a, b, Nat.le_trans c h⟩, ⟨a', b', Nat.le_trans c' h⟩⟩

/-- The leaves of a plan whose fenced plans are well-formed fence plans smaller than the plan. -/
theorem leaves_good : ∀ S : Plan, wfBelow S = true → ∀ l ∈ leaves S, l.good (size S - 1) := by
  intro S
  induction S with
  | scan a t restr =>
      intro _ l hl
      simp only [leaves, List.mem_singleton] at hl
      subst hl
      trivial
  | filter p c ih =>
      intro h l hl
      simp only [wfBelow] at h
      simp only [leaves] at hl
      exact Leaf.good_mono (by simp only [size]; omega) l (ih h l hl)
  | join b ks l r ihl ihr =>
      intro h x hx
      simp only [wfBelow, Bool.and_eq_true] at h
      simp only [leaves, List.mem_append] at hx
      rcases hx with hx | hx
      · exact Leaf.good_mono (by simp only [size]; omega) x (ihl h.1 x hx)
      · exact Leaf.good_mono (by simp only [size]; omega) x (ihr h.2 x hx)
  | map a op reads c ih =>
      intro h l hl
      simp only [wfBelow] at h
      simp only [leaves, List.mem_append, List.mem_singleton] at hl
      rcases hl with hl | hl
      · exact Leaf.good_mono (by simp only [size]; omega) l (ih h l hl)
      · subst hl; trivial
  | pjoin a op reads c t ih _ =>
      intro h l hl
      simp only [wfBelow, Bool.and_eq_true] at h
      simp only [leaves, List.mem_append, List.mem_singleton] at hl
      rcases hl with hl | hl
      · exact Leaf.good_mono (by simp only [size]; omega) l (ih h.1 l hl)
      · subst hl
        exact ⟨h.2.1, h.2.2, by simp only [size]; omega⟩
  | fence1 a op c _ =>
      intro h l hl
      simp only [wfBelow, Bool.and_eq_true] at h
      simp only [leaves, List.mem_singleton] at hl
      subst hl
      exact ⟨h.1, h.2, by simp only [size]; omega⟩
  | fence2 a op c₁ c₂ _ _ =>
      intro h l hl
      simp only [wfBelow, Bool.and_eq_true] at h
      simp only [leaves, List.mem_singleton] at hl
      subst hl
      exact ⟨⟨h.1.1, h.1.2, by simp only [size]; omega⟩, ⟨h.2.1, h.2.2, by simp only [size]; omega⟩⟩

/-! ## The check accepts what it should -/

theorem keysEquiv_refl (E : List (Col × Col)) : keysEquiv E E = true := by
  have h : E.all (fun k => connected E k.1 k.2) = true := by
    rw [List.all_eq_true]
    intro k hk
    exact connected_edge (a := k.1) (b := k.2) hk
  simp [keysEquiv, h]

theorem leafOk_refl (rec : Plan → Plan → Bool) (n : Nat)
    (hrec : ∀ t : Plan, wf t = true → wfBelow t = true → size t ≤ n → rec t t = true) :
    ∀ l : Leaf, l.good n → leafOk rec l l = true
  | .scan _ _, _ => by simp [leafOk]
  | .map _ _ _, _ => by simp [leafOk]
  | .pjoin _ _ _ t, ⟨a, b, c⟩ => by simp [leafOk, hrec t a b c]
  | .fence1 _ _ c, ⟨a, b, h⟩ => by simp [leafOk, hrec c a b h]
  | .fence2 _ _ c₁ c₂, ⟨⟨a, b, h⟩, ⟨a', b', h'⟩⟩ => by simp [leafOk, hrec c₁ a b h, hrec c₂ a' b' h']

/-- The leaves of the reference plan in any order pass the leaf rule. -/
theorem leavesOk_of_perm (rec : Plan → Plan → Bool) (n : Nat)
    (hrec : ∀ t : Plan, wf t = true → wfBelow t = true → size t ≤ n → rec t t = true)
    (LS LC : List Leaf) (hp : LC.Perm LS) (hg : ∀ l ∈ LS, l.good n) : leavesOk rec LS LC = true := by
  have hlen : LS.length ≤ LC.length := by rw [hp.length_eq]
  have hall : LC.all (fun lc => LS.any (fun ls => leafOk rec ls lc)) = true := by
    rw [List.all_eq_true]
    intro lc hlc
    rw [List.any_eq_true]
    exact ⟨lc, hp.mem_iff.mp hlc, leafOk_refl rec n hrec lc (hg lc (hp.mem_iff.mp hlc))⟩
  simp [leavesOk, hlen, hall]

/-- With enough fuel, the check accepts a plan against itself. -/
theorem checkN_refl : ∀ (n : Nat) (S : Plan), size S ≤ n → wf S = true → wfBelow S = true →
    checkN n S S = true
  | 0, S, h, _, _ => absurd h (by have := size_pos S; omega)
  | n + 1, S, h, hw, hb => by
      have hl : leavesOk (checkN n) (leaves S) (leaves S) = true :=
        leavesOk_of_perm (checkN n) n (fun t a b c => checkN_refl n t c a b) _ _ (List.Perm.refl _)
          (fun l hl => Leaf.good_mono (by omega) l (leaves_good S hb l hl))
      simp [checkN, hw, keysEquiv_refl, hl]

/-- A plan passes the check against itself. -/
theorem check_refl (S : Plan) (hw : wf S = true) (hb : wfBelow S = true) : check S S = true := by
  unfold check
  exact checkN_refl _ S (Nat.le_add_right _ _) hw hb

/-- **No false refusals.** An arrangement with the leaves and the predicates of the reference plan, well scoped, over a
reference plan whose key equalities are over columns of leaves, is what `applySchedule` returns: the check behind a
schedule refuses a tree only for scoping. -/
theorem applySchedule_complete (S A : Plan) (hS : wf S = true) (hSb : wfBelow S = true)
    (hl : (leaves A).Perm (leaves S)) (hp : (preds A).Perm (preds S))
    (hk : ∀ k ∈ keys S, k.2.1.1 ∈ leafAliases A ∧ k.2.2.1 ∈ leafAliases A)
    (hA : wellScoped A = true) : applySchedule S A = some (rekey (keys S) A) := by
  have hc : check S (rekey (keys S) A) = true := by
    unfold check
    obtain ⟨n, hn⟩ : ∃ n, size S + size (rekey (keys S) A) = n + 1 :=
      ⟨size S + size (rekey (keys S) A) - 1, by have := size_pos S; omega⟩
    rw [hn]
    have hleaves : leavesOk (checkN n) (leaves S) (leaves (rekey (keys S) A)) = true := by
      rw [leaves_rekey]
      exact leavesOk_of_perm (checkN n) n (fun t a b c => checkN_refl n t c a b) _ _ hl
        (fun l hl' => Leaf.good_mono (by have := size_pos (rekey (keys S) A); omega) l
          (leaves_good S hSb l hl'))
    have hpred : decide ((preds (rekey (keys S) A)).Perm (preds S)) = true := by
      rw [preds_rekey]
      exact decide_eq_true hp
    have hpC : (preds (rekey (keys S) A)).Perm (preds S) := by rw [preds_rekey]; exact hp
    have hties : ∀ f, keysEquiv (sel f (ties S)) (sel f (ties (rekey (keys S) A))) = true :=
      fun f => keysEquiv_ties S _ hpC f (tree_keys_ok S A hS hk f)
    simp [checkN, hS, wf_rekey (keys S) A hA, hpred, hties, hleaves]
  simp [applySchedule, hc]

end Dbq

#print axioms Dbq.check_refl
#print axioms Dbq.applySchedule_complete
