import DbqCheck.Soundness

/-!
# Schedules: an arrangement is keyed from the reference plan, and a join tree cannot break the key rule

`Soundness.lean` compares two plans. A schedule (proto/ir2/schedule.py) does not give a second plan: it gives an
*arrangement* of the operators of a region, and the keys of its joins are derived from the key equalities of the
reference plan. This file models that step and proves three things.

* `applySchedule_sound`: what `applySchedule` returns denotes the bag of the reference plan (it returns a plan only
  if the check of `Soundness.lean` accepts it, so this is `check_sound`).
* `rekey_connected`: every derived key follows from the reference plan's key equalities.
* `rekey_keysEquiv`: if every key equality of the reference plan has its two columns on the two sides of some join
  of the arrangement, the derived keys generate the same classes of columns as the reference plan's: rule 2 holds
  by construction. `separated_of_leafAliases` shows that this premise holds for every binary tree whenever the two
  columns belong to leaves (scans or fences). So, for a region whose keys are over leaf columns, no join tree over
  its leaves can change which rows the joins keep: the mistake is not representable.

The derivation here takes every pair that the equalities tie together across the two inputs. The implementation
takes one pair per class (and falls back on the check); both generate the same classes when a leaf holds at most
one column of a class.
-/

namespace Dbq

/-! ## Deriving the keys of a join -/

/-- Every column that occurs in a list of equalities. -/
def colsOf (E : List (Col × Col)) : List Col := E.flatMap (fun k => [k.1, k.2])

/-- The keys of a join of two inputs that produce the names `al` and `ar`: every pair of a column on the left and
a column on the right that the equalities `E` tie together. -/
def derive (E : List (Col × Col)) (al ar : List String) : List (Col × Col) :=
  ((colsOf E).filter (fun a => decide (a.1 ∈ al))).flatMap fun a =>
    (((colsOf E).filter (fun b => decide (b.1 ∈ ar))).filter (fun b => connected E a b)).map (fun b => (a, b))

/-- The same for both kinds of key equality (NULLs equal or not). -/
def deriveKeys (K : List Key) (al ar : List String) : List Key :=
  (derive (sel false K) al ar).map (fun e => (false, e)) ++ (derive (sel true K) al ar).map (fun e => (true, e))

/-- An arrangement with its joins keyed from `K`; whatever keys it carried are dropped. Only the region at the
top is touched: below a fence and on a tested side the plan stays as it is. -/
def rekey (K : List Key) : Plan → Plan
  | .scan a t restr => .scan a t restr
  | .filter p c => .filter p (rekey K c)
  | .join b _ l r => .join b (deriveKeys K (aliases l) (aliases r)) (rekey K l) (rekey K r)
  | .map a op reads c => .map a op reads (rekey K c)
  | .pjoin a op reads c t => .pjoin a op reads (rekey K c) t
  | .fence1 a op c => .fence1 a op c
  | .fence2 a op c₁ c₂ => .fence2 a op c₁ c₂

/-- A schedule applied to a reference plan `S`: the arrangement `A`, keyed from `S`, if the check accepts it. -/
def applySchedule (S A : Plan) : Option Plan :=
  if check S (rekey (keys S) A) = true then some (rekey (keys S) A) else none

/-- Whatever a schedule yields returns the bag of the reference plan. -/
theorem applySchedule_sound {Val : Type} (I : Interp Val) (db : String → Multiset (Row Val)) (S A C : Plan)
    (h : applySchedule S A = some C) : denote I db C = denote I db S := by
  unfold applySchedule at h
  by_cases hc : check S (rekey (keys S) A) = true
  · simp only [hc, ite_true, Option.some.injEq] at h
    subst h
    exact check_sound I db S _ hc
  · simp [hc] at h

theorem aliases_rekey (K : List Key) : ∀ A : Plan, aliases (rekey K A) = aliases A := by
  intro A
  induction A with
  | scan a t restr => rfl
  | filter p c ih => simpa [rekey, aliases] using ih
  | join b ks l r ihl ihr => simp [rekey, aliases, ihl, ihr]
  | map a op reads c ih => simp [rekey, aliases, ih]
  | pjoin a op reads c t ih _ => simp [rekey, aliases, ih]
  | fence1 a op c _ => rfl
  | fence2 a op c₁ c₂ _ _ => rfl

/-! ## Derived keys follow from the reference keys -/

theorem mem_derive {E : List (Col × Col)} {al ar : List String} {e : Col × Col} (h : e ∈ derive E al ar) :
    connected E e.1 e.2 = true := by
  simp only [derive, List.mem_flatMap, List.mem_map, List.mem_filter] at h
  obtain ⟨a, _, b, ⟨_, hc⟩, rfl⟩ := h
  exact hc

theorem mem_derive_of {E : List (Col × Col)} {al ar : List String} {a b : Col} (ha : a ∈ colsOf E)
    (hb : b ∈ colsOf E) (hal : a.1 ∈ al) (hbr : b.1 ∈ ar) (hc : connected E a b = true) :
    (a, b) ∈ derive E al ar := by
  simp only [derive, List.mem_flatMap, List.mem_map, List.mem_filter, decide_eq_true_eq]
  exact ⟨a, ⟨ha, hal⟩, b, ⟨⟨hb, hbr⟩, hc⟩, rfl⟩

theorem mem_deriveKeys {K : List Key} {al ar : List String} {k : Key} (h : k ∈ deriveKeys K al ar) :
    connected (sel k.1 K) k.2.1 k.2.2 = true := by
  simp only [deriveKeys, List.mem_append, List.mem_map] at h
  rcases h with ⟨e, he, rfl⟩ | ⟨e, he, rfl⟩ <;> exact mem_derive he

/-- Every key of a re-keyed arrangement ties two columns that the reference keys tie together. -/
theorem rekey_connected (K : List Key) :
    ∀ A : Plan, ∀ k ∈ keys (rekey K A), connected (sel k.1 K) k.2.1 k.2.2 = true := by
  intro A
  induction A with
  | scan a t restr => intro k hk; simp [rekey, keys] at hk
  | filter p c ih => intro k hk; exact ih k (by simpa [rekey, keys] using hk)
  | join b ks l r ihl ihr =>
    intro k hk
    simp only [rekey, keys, List.mem_append] at hk
    rcases hk with hk | hk | hk
    · exact mem_deriveKeys hk
    · exact ihl k hk
    · exact ihr k hk
  | map a op reads c ih => intro k hk; exact ih k (by simpa [rekey, keys] using hk)
  | pjoin a op reads c t ih _ => intro k hk; exact ih k (by simpa [rekey, keys] using hk)
  | fence1 a op c _ => intro k hk; simp [rekey, keys] at hk
  | fence2 a op c₁ c₂ _ _ => intro k hk; simp [rekey, keys] at hk

/-! ## An equality that is in the list is found by the closure -/

theorem mem_step_of_mem {E : List (Col × Col)} {S : List Col} {x : Col} (h : x ∈ S) : x ∈ step E S := by
  simp only [step, List.mem_append]
  exact Or.inl h

theorem mem_iterate_of_mem (E : List (Col × Col)) :
    ∀ (n : ℕ) (S : List Col) (x : Col), x ∈ S → x ∈ Nat.repeat (step E) n S := by
  intro n
  induction n with
  | zero => intro S x h; exact h
  | succ n ih =>
    intro S x h
    exact mem_step_of_mem (ih S x h)

theorem repeat_succ_apply {α : Type} (f : α → α) :
    ∀ (n : ℕ) (a : α), Nat.repeat f (n + 1) a = Nat.repeat f n (f a) := by
  intro n
  induction n with
  | zero => intro a; rfl
  | succ n ih => intro a; exact congrArg f (ih a)

theorem edge_step {E : List (Col × Col)} {S : List Col} {a b : Col} (h : (a, b) ∈ E) (ha : a ∈ S) :
    b ∈ step E S := by
  simp only [step, List.mem_append, List.mem_filterMap]
  exact Or.inr ⟨(a, b), h, by simp [ha]⟩

theorem edge_step_flip {E : List (Col × Col)} {S : List Col} {a b : Col} (h : (b, a) ∈ E) (ha : a ∈ S) :
    b ∈ step E S := by
  by_cases hb : b ∈ S
  · exact mem_step_of_mem hb
  · simp only [step, List.mem_append, List.mem_filterMap]
    exact Or.inr ⟨(b, a), h, by simp [hb, ha]⟩

theorem connected_of_step {E : List (Col × Col)} {a b : Col} (hE : E ≠ []) (h : b ∈ step E [a]) :
    connected E a b = true := by
  obtain ⟨n, hn⟩ : ∃ n, E.length = n + 1 := by
    cases E with
    | nil => exact absurd rfl hE
    | cons x xs => exact ⟨xs.length, rfl⟩
  simp only [connected, reach, decide_eq_true_eq, hn]
  rw [repeat_succ_apply]
  exact mem_iterate_of_mem E n _ b h

theorem connected_edge {E : List (Col × Col)} {a b : Col} (h : (a, b) ∈ E) : connected E a b = true :=
  connected_of_step (List.ne_nil_of_mem h) (edge_step h (by simp))

theorem connected_edge_flip {E : List (Col × Col)} {a b : Col} (h : (b, a) ∈ E) : connected E a b = true :=
  connected_of_step (List.ne_nil_of_mem h) (edge_step_flip h (by simp))

theorem mem_colsOf_left {E : List (Col × Col)} {a b : Col} (h : (a, b) ∈ E) : a ∈ colsOf E := by
  simp only [colsOf, List.mem_flatMap]
  exact ⟨(a, b), h, by simp⟩

theorem mem_colsOf_right {E : List (Col × Col)} {a b : Col} (h : (a, b) ∈ E) : b ∈ colsOf E := by
  simp only [colsOf, List.mem_flatMap]
  exact ⟨(a, b), h, by simp⟩

/-! ## A reference key is a key of the arrangement, if a join separates its two columns -/

/-- Some join of the region at the top of the plan has the name `x` on one side and `y` on the other. -/
def separated : Plan → String → String → Bool
  | .scan _ _ _, _, _ => false
  | .filter _ c, x, y => separated c x y
  | .join _ _ l r, x, y =>
      (decide (x ∈ aliases l) && decide (y ∈ aliases r)) || (decide (y ∈ aliases l) && decide (x ∈ aliases r)) ||
        separated l x y || separated r x y
  | .map _ _ _ c, x, y => separated c x y
  | .pjoin _ _ _ c _, x, y => separated c x y
  | .fence1 _ _ _, _, _ => false
  | .fence2 _ _ _ _, _, _ => false

theorem mem_deriveKeys_of {K : List Key} {al ar : List String} {f : Bool} {a b : Col}
    (ha : a ∈ colsOf (sel f K)) (hb : b ∈ colsOf (sel f K)) (hal : a.1 ∈ al) (hbr : b.1 ∈ ar)
    (hc : connected (sel f K) a b = true) : (f, (a, b)) ∈ deriveKeys K al ar := by
  have hm := mem_derive_of ha hb hal hbr hc
  simp only [deriveKeys, List.mem_append, List.mem_map]
  cases f
  · exact Or.inl ⟨(a, b), hm, rfl⟩
  · exact Or.inr ⟨(a, b), hm, rfl⟩

theorem key_of_separated (K : List Key) (f : Bool) (a b : Col) (hk : (f, (a, b)) ∈ K) :
    ∀ A : Plan, separated A a.1 b.1 = true →
      (f, (a, b)) ∈ keys (rekey K A) ∨ (f, (b, a)) ∈ keys (rekey K A) := by
  have he : (a, b) ∈ sel f K := mem_sel.mpr hk
  intro A
  induction A with
  | scan x t restr => intro h; simp [separated] at h
  | filter p c ih => intro h; simpa [rekey, keys] using ih (by simpa [separated] using h)
  | join bd ks l r ihl ihr =>
    intro h
    simp only [separated, Bool.or_eq_true, Bool.and_eq_true, decide_eq_true_eq] at h
    simp only [rekey, keys, List.mem_append]
    rcases h with ((⟨hl, hr⟩ | ⟨hl, hr⟩) | h) | h
    · exact Or.inl (Or.inl (mem_deriveKeys_of (mem_colsOf_left he) (mem_colsOf_right he) hl hr (connected_edge he)))
    · exact Or.inr (Or.inl (mem_deriveKeys_of (mem_colsOf_right he) (mem_colsOf_left he) hl hr (connected_edge_flip he)))
    · rcases ihl h with h' | h'
      · exact Or.inl (Or.inr (Or.inl h'))
      · exact Or.inr (Or.inr (Or.inl h'))
    · rcases ihr h with h' | h'
      · exact Or.inl (Or.inr (Or.inr h'))
      · exact Or.inr (Or.inr (Or.inr h'))
  | map x op reads c ih => intro h; simpa [rekey, keys] using ih (by simpa [separated] using h)
  | pjoin x op reads c t ih _ => intro h; simpa [rekey, keys] using ih (by simpa [separated] using h)
  | fence1 x op c _ => intro h; simp [separated] at h
  | fence2 x op c₁ c₂ _ _ => intro h; simp [separated] at h

/-- Rule 2 by construction: if every key equality of the reference plan is separated by a join of the
arrangement, the derived keys generate the classes of the reference plan's keys. -/
theorem rekey_keysEquiv (S A : Plan) (hsep : ∀ k ∈ keys S, separated A k.2.1.1 k.2.2.1 = true) (f : Bool) :
    keysEquiv (sel f (keys S)) (sel f (keys (rekey (keys S) A))) = true := by
  simp only [keysEquiv, Bool.and_eq_true, List.all_eq_true]
  constructor
  · intro e he
    exact rekey_connected (keys S) A (f, e) (mem_sel.mp he)
  · intro e he
    obtain ⟨a, b⟩ := e
    have hk : (f, (a, b)) ∈ keys S := mem_sel.mp he
    rcases key_of_separated (keys S) f a b hk A (hsep (f, (a, b)) hk) with h | h
    · exact connected_edge (mem_sel.mpr h)
    · exact connected_edge_flip (mem_sel.mpr h)

/-! ## Every binary tree separates two leaves -/

/-- The names of the scans and fences of the region at the top of a plan. -/
def leafAliases : Plan → List String
  | .scan a _ _ => [a]
  | .filter _ c => leafAliases c
  | .join _ _ l r => leafAliases l ++ leafAliases r
  | .map _ _ _ c => leafAliases c
  | .pjoin _ _ _ c _ => leafAliases c
  | .fence1 a _ _ => [a]
  | .fence2 a _ _ _ => [a]

theorem leafAliases_sub : ∀ (A : Plan) (x : String), x ∈ leafAliases A → x ∈ aliases A := by
  intro A
  induction A with
  | scan a t restr => intro x h; simpa [leafAliases, aliases] using h
  | filter p c ih => intro x h; exact ih x (by simpa [leafAliases] using h)
  | join b ks l r ihl ihr =>
    intro x h
    simp only [leafAliases, List.mem_append] at h
    simp only [aliases, List.mem_append]
    exact h.imp (ihl x) (ihr x)
  | map a op reads c ih =>
    intro x h
    simp only [aliases, List.mem_append]
    exact Or.inl (ih x (by simpa [leafAliases] using h))
  | pjoin a op reads c t ih _ =>
    intro x h
    simp only [aliases, List.mem_append]
    exact Or.inl (ih x (by simpa [leafAliases] using h))
  | fence1 a op c _ => intro x h; simpa [leafAliases, aliases] using h
  | fence2 a op c₁ c₂ _ _ => intro x h; simpa [leafAliases, aliases] using h

/-- Two different leaves of a region are on the two sides of one of its joins, whatever the tree. -/
theorem separated_of_leafAliases : ∀ (A : Plan) (x y : String),
    x ∈ leafAliases A → y ∈ leafAliases A → x ≠ y → separated A x y = true := by
  intro A
  induction A with
  | scan a t restr =>
    intro x y hx hy hne
    simp only [leafAliases, List.mem_singleton] at hx hy
    exact absurd (hx.trans hy.symm) hne
  | filter p c ih => intro x y hx hy hne; simpa [separated] using ih x y (by simpa [leafAliases] using hx) (by simpa [leafAliases] using hy) hne
  | join b ks l r ihl ihr =>
    intro x y hx hy hne
    simp only [leafAliases, List.mem_append] at hx hy
    simp only [separated, Bool.or_eq_true, Bool.and_eq_true, decide_eq_true_eq]
    rcases hx with hx | hx <;> rcases hy with hy | hy
    · exact Or.inl (Or.inr (ihl x y hx hy hne))
    · exact Or.inl (Or.inl (Or.inl ⟨leafAliases_sub l x hx, leafAliases_sub r y hy⟩))
    · exact Or.inl (Or.inl (Or.inr ⟨leafAliases_sub l y hy, leafAliases_sub r x hx⟩))
    · exact Or.inr (ihr x y hx hy hne)
  | map a op reads c ih => intro x y hx hy hne; simpa [separated] using ih x y (by simpa [leafAliases] using hx) (by simpa [leafAliases] using hy) hne
  | pjoin a op reads c t ih _ => intro x y hx hy hne; simpa [separated] using ih x y (by simpa [leafAliases] using hx) (by simpa [leafAliases] using hy) hne
  | fence1 a op c _ =>
    intro x y hx hy hne
    simp only [leafAliases, List.mem_singleton] at hx hy
    exact absurd (hx.trans hy.symm) hne
  | fence2 a op c₁ c₂ _ _ =>
    intro x y hx hy hne
    simp only [leafAliases, List.mem_singleton] at hx hy
    exact absurd (hx.trans hy.symm) hne

/-- The two columns of a key of a well-formed plan come from different names. -/
theorem keys_alias_ne : ∀ P : Plan, wf P = true → ∀ k ∈ keys P, k.2.1.1 ≠ k.2.2.1 := by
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
    rcases hk with hk | hk | hk
    · obtain ⟨h1, h2⟩ := hks k hk
      exact fun heq => hd _ h1 (heq ▸ h2)
    · exact ihl hl k hk
    · exact ihr hr k hk
  | map a op reads c ih =>
    intro h k hk
    simp only [wf, Bool.and_eq_true] at h
    exact ih h.1.1 k hk
  | pjoin a op reads c t ih _ =>
    intro h k hk
    simp only [wf, Bool.and_eq_true] at h
    exact ih h.1.1 k hk
  | fence1 a op c _ => intro _ k hk; simp [keys] at hk
  | fence2 a op c₁ c₂ _ _ => intro _ k hk; simp [keys] at hk

/-- No join tree over the leaves of a region can break the key rule: if the keys of the reference plan `S` are
over columns of leaves that the arrangement `A` has, then `A`, keyed from `S`, has keys that generate the same
classes of columns as those of `S`. -/
theorem tree_keys_ok (S A : Plan) (hS : wf S = true)
    (hleaf : ∀ k ∈ keys S, k.2.1.1 ∈ leafAliases A ∧ k.2.2.1 ∈ leafAliases A) (f : Bool) :
    keysEquiv (sel f (keys S)) (sel f (keys (rekey (keys S) A))) = true :=
  rekey_keysEquiv S A (fun k hk =>
    separated_of_leafAliases A _ _ (hleaf k hk).1 (hleaf k hk).2 (keys_alias_ne S hS k hk)) f

end Dbq

#print axioms Dbq.applySchedule_sound
#print axioms Dbq.tree_keys_ok
