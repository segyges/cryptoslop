import «9_Reductions_Axioms»
import Mathlib.Algebra.Group.Basic
import Mathlib.GroupTheory.OrderOfElement
import Mathlib.Data.Nat.Prime.Basic
import Mathlib.Data.Nat.Squarefree
import Mathlib.Tactic

/-!
# Class-Number Factoring Reduction under `G1` (Dirichlet GRH)

This file formalizes the purely algebraic `2`-Sylow descent and involution-avoiding
extraction that turn `G1`-guaranteed split prime forms in `Cl(Δ₀)` (Gauss 1801; Schoof 1982;
Alpöge Nov 2026) and knowledge of the class number `h(Δ₀) = |Cl(Δ₀)|` into a nontrivial
factor of every squarefree odd composite `N ≥ 15`:

1. `two_power_descent`: repeated squaring descent in any monoid from `g^(2^e * m) = 1`
   with `g^m ≠ 1` to an element of exact order `2`.
2. `odd_pow_nonsquare`: raising a non-square in a commutative group to an odd power
   preserves non-squareness.
3. `two_group_involution_avoiding`: in any commutative group, two `2`-power torsion
   elements `u₁, u₂` generating an `𝔽₂`-plane of non-squares (`u₁, u₂, u₁ * u₂` all
   non-squares) yield an involution `z ≠ 1, z^2 = 1` avoiding any single prescribed
   involution `t` (in particular, the trivial ambiguous form `t ∈ Cl(-4N)[2]`).
4. `class_number_factors_composite_under_g1`: combining `h(Δ₀) = 2^e * m`,
   `AXIOM_g1_dirichlet_genus_split_primes`, and `AXIOM_gauss_schoof_ambiguous_form_factoring`
   yields a nontrivial divisor `1 < d < N` of every squarefree odd composite `N ≥ 15`.
-/

namespace Classiquant.Reductions.ClassNumberFactoring

open Classiquant.Reductions.Axioms

/-- Repeated squaring descent in a monoid: if `g ^ (2 ^ e * m) = 1` and `g ^ m ≠ 1`,
then some `j < e` gives an element `z = g ^ (2 ^ j * m)` with `z ≠ 1` and `z ^ 2 = 1`. -/
theorem two_power_descent {G : Type*} [Monoid G] {g : G} {e m : ℕ}
    (hpow : g ^ (2 ^ e * m) = 1) (hne : g ^ m ≠ 1) :
    ∃ j : ℕ, j < e ∧ g ^ (2 ^ j * m) ≠ 1 ∧ (g ^ (2 ^ j * m)) ^ 2 = 1 := by
  induction e with
  | zero =>
    simp at hpow
    exact False.elim (hne hpow)
  | succ e ih =>
    have hsq : (g ^ (2 ^ e * m)) ^ 2 = 1 := by
      rw [← pow_mul]
      have hexp : 2 ^ e * m * 2 = 2 ^ (e + 1) * m := by
        rw [pow_succ]
        ring
      rw [hexp]
      exact hpow
    by_cases ha : g ^ (2 ^ e * m) = 1
    · obtain ⟨j, hjlt, hjne, hjsq⟩ := ih ha
      exact ⟨j, Nat.lt_succ_of_lt hjlt, hjne, hjsq⟩
    · exact ⟨e, Nat.lt_succ_self e, ha, hsq⟩

/-- Raising a non-square in a commutative group to an odd power preserves non-squareness. -/
theorem odd_pow_nonsquare {G : Type*} [CommGroup G] {g : G} {m : ℕ}
    (hm : m % 2 = 1) (hnsq : ∀ x : G, x ^ 2 ≠ g) :
    ∀ x : G, x ^ 2 ≠ g ^ m := by
  intro x hx
  have hm_eq : m = 2 * (m / 2) + 1 := by omega
  have hg_m : g ^ m = g ^ (2 * (m / 2)) * g := by
    rw [← pow_succ, ← hm_eq]
  have hsq : (x * (g ^ (m / 2))⁻¹) ^ 2 = g := by
    rw [mul_pow, inv_pow, hx, hg_m, ← pow_mul, mul_comm (m / 2) 2,
      mul_comm (g ^ (2 * (m / 2))) g, mul_assoc, mul_inv_cancel, mul_one]
  exact hnsq (x * (g ^ (m / 2))⁻¹) hsq

/-- Multiplying a non-square in a commutative group by a square preserves non-squareness. -/
private lemma nonsquare_mul_sq {G : Type*} [CommGroup G] {u s : G}
    (hnsq : ∀ x : G, x ^ 2 ≠ u) : ∀ x : G, x ^ 2 ≠ u * s ^ 2 := by
  intro x hx
  apply hnsq (x * s⁻¹)
  rw [mul_pow, inv_pow, hx, mul_assoc, mul_inv_cancel, mul_one]

/-- Inductive core of `two_group_involution_avoiding`, parameterized by `e₁ + e₂ ≤ k`. -/
private lemma two_group_involution_avoiding_aux {G : Type*} [CommGroup G]
    (t : G) (ht : t ^ 2 = 1) :
    ∀ (k e₁ e₂ : ℕ) (u₁ u₂ : G),
      e₁ + e₂ ≤ k →
      u₁ ^ (2 ^ e₁) = 1 →
      u₂ ^ (2 ^ e₂) = 1 →
      (∀ x : G, x ^ 2 ≠ u₁) →
      (∀ x : G, x ^ 2 ≠ u₂) →
      (∀ x : G, x ^ 2 ≠ u₁ * u₂) →
      ∃ z : G, z ≠ 1 ∧ z ^ 2 = 1 ∧ z ≠ t := by
  intro k
  induction k with
  | zero =>
    intro e₁ e₂ u₁ u₂ hsum h₁ _ hnsq₁ _ _
    have he₁ : e₁ = 0 := by omega
    rw [he₁] at h₁
    simp at h₁
    exact False.elim (hnsq₁ 1 (by rw [h₁]; exact one_pow 2))
  | succ k ih =>
    intro e₁ e₂ u₁ u₂ hsum h₁ h₂ hnsq₁ hnsq₂ hnsq₁₂
    have hu₁_ne : u₁ ≠ 1 := fun h => hnsq₁ 1 (by rw [h]; exact one_pow 2)
    have hu₂_ne : u₂ ≠ 1 := fun h => hnsq₂ 1 (by rw [h]; exact one_pow 2)
    have h₁' : u₁ ^ (2 ^ e₁ * 1) = 1 := by simpa using h₁
    have hu₁_ne' : u₁ ^ 1 ≠ 1 := by simpa using hu₁_ne
    obtain ⟨a₁, ha₁_lt, hz₁_ne, hz₁_sq⟩ := two_power_descent h₁' hu₁_ne'
    simp only [mul_one] at hz₁_ne hz₁_sq
    have h₂' : u₂ ^ (2 ^ e₂ * 1) = 1 := by simpa using h₂
    have hu₂_ne' : u₂ ^ 1 ≠ 1 := by simpa using hu₂_ne
    obtain ⟨a₂, ha₂_lt, hz₂_ne, hz₂_sq⟩ := two_power_descent h₂' hu₂_ne'
    simp only [mul_one] at hz₂_ne hz₂_sq
    by_cases h1t : u₁ ^ (2 ^ a₁) = t
    · by_cases h2t : u₂ ^ (2 ^ a₂) = t
      · rcases Nat.lt_trichotomy a₁ a₂ with hlt | heq | hgt
        · let s : G := u₂ ^ (2 ^ (a₂ - a₁ - 1))
          let v : G := u₁ * s ^ 2
          have hs_sq : s ^ 2 = u₂ ^ (2 ^ (a₂ - a₁)) := by
            dsimp only [s]
            rw [← pow_mul, ← pow_succ]
            have hexp : a₂ - a₁ - 1 + 1 = a₂ - a₁ := by omega
            rw [hexp]
          have hv_pow : v ^ (2 ^ a₁) = 1 := by
            dsimp only [v]
            rw [mul_pow, hs_sq, ← pow_mul, ← pow_add]
            have hexp : a₂ - a₁ + a₁ = a₂ := by omega
            rw [hexp, h1t, h2t, ← sq]
            exact ht
          have hu₂' : u₂ ^ (2 ^ (a₂ + 1)) = 1 := by
            rw [pow_succ, pow_mul]
            exact hz₂_sq
          have hv_nsq : ∀ x : G, x ^ 2 ≠ v := nonsquare_mul_sq hnsq₁
          have hv_u₂_nsq : ∀ x : G, x ^ 2 ≠ v * u₂ := by
            have heq_mul : v * u₂ = (u₁ * u₂) * s ^ 2 := by
              dsimp only [v]
              exact mul_right_comm u₁ (s ^ 2) u₂
            rw [heq_mul]
            exact nonsquare_mul_sq hnsq₁₂
          exact ih a₁ (a₂ + 1) v u₂ (by omega) hv_pow hu₂' hv_nsq hnsq₂ hv_u₂_nsq
        · have hu₁' : u₁ ^ (2 ^ (a₁ + 1)) = 1 := by
            rw [pow_succ, pow_mul]
            exact hz₁_sq
          have hu₂' : (u₁ * u₂) ^ (2 ^ a₁) = 1 := by
            rw [mul_pow, h1t, heq, h2t, ← sq]
            exact ht
          have hnsq' : ∀ x : G, x ^ 2 ≠ u₁ * (u₁ * u₂) := by
            have heq_mul : u₁ * (u₁ * u₂) = u₂ * u₁ ^ 2 := by
              rw [← mul_assoc, ← sq, mul_comm]
            rw [heq_mul]
            exact nonsquare_mul_sq hnsq₂
          exact ih (a₁ + 1) a₁ u₁ (u₁ * u₂) (by omega) hu₁' hu₂' hnsq₁ hnsq₁₂ hnsq'
        · let s : G := u₁ ^ (2 ^ (a₁ - a₂ - 1))
          let v : G := u₂ * s ^ 2
          have hs_sq : s ^ 2 = u₁ ^ (2 ^ (a₁ - a₂)) := by
            dsimp only [s]
            rw [← pow_mul, ← pow_succ]
            have hexp : a₁ - a₂ - 1 + 1 = a₁ - a₂ := by omega
            rw [hexp]
          have hu₁' : u₁ ^ (2 ^ (a₁ + 1)) = 1 := by
            rw [pow_succ, pow_mul]
            exact hz₁_sq
          have hv_pow : v ^ (2 ^ a₂) = 1 := by
            dsimp only [v]
            rw [mul_pow, hs_sq, ← pow_mul, ← pow_add]
            have hexp : a₁ - a₂ + a₂ = a₁ := by omega
            rw [hexp, h2t, h1t, ← sq]
            exact ht
          have hv_nsq : ∀ x : G, x ^ 2 ≠ v := nonsquare_mul_sq hnsq₂
          have hu₁_v_nsq : ∀ x : G, x ^ 2 ≠ u₁ * v := by
            have heq_mul : u₁ * v = (u₁ * u₂) * s ^ 2 := by
              dsimp only [v]
              rw [← mul_assoc]
            rw [heq_mul]
            exact nonsquare_mul_sq hnsq₁₂
          exact ih (a₁ + 1) a₂ u₁ v (by omega) hu₁' hv_pow hnsq₁ hv_nsq hu₁_v_nsq
      · exact ⟨u₂ ^ (2 ^ a₂), hz₂_ne, hz₂_sq, h2t⟩
    · exact ⟨u₁ ^ (2 ^ a₁), hz₁_ne, hz₁_sq, h1t⟩

/-- Involution-avoiding descent in a commutative `2`-group: two `2`-power torsion elements
`u₁, u₂` such that `u₁`, `u₂`, and `u₁ * u₂` are all non-squares yield a nontrivial
involution `z ≠ 1, z ^ 2 = 1` avoiding any prescribed involution `t`. -/
theorem two_group_involution_avoiding {G : Type*} [CommGroup G]
    (t : G) (ht : t ^ 2 = 1) (e₁ e₂ : ℕ) (u₁ u₂ : G)
    (h₁ : u₁ ^ (2 ^ e₁) = 1) (h₂ : u₂ ^ (2 ^ e₂) = 1)
    (hnsq₁ : ∀ x : G, x ^ 2 ≠ u₁)
    (hnsq₂ : ∀ x : G, x ^ 2 ≠ u₂)
    (hnsq₁₂ : ∀ x : G, x ^ 2 ≠ u₁ * u₂) :
    ∃ z : G, z ≠ 1 ∧ z ^ 2 = 1 ∧ z ≠ t :=
  two_group_involution_avoiding_aux t ht (e₁ + e₂) e₁ e₂ u₁ u₂ le_rfl h₁ h₂ hnsq₁ hnsq₂ hnsq₁₂

/-- Every nonzero natural number factors as `2 ^ e * m` with `m` odd. -/
private lemma exists_two_pow_mul_odd (n : ℕ) (hn : n ≠ 0) :
    ∃ e m : ℕ, n = 2 ^ e * m ∧ m % 2 = 1 := by
  induction n using Nat.strong_induction_on with
  | h n ih =>
    by_cases hodd : n % 2 = 1
    · exact ⟨0, n, by simp, hodd⟩
    · have hhalf_lt : n / 2 < n := by omega
      have hhalf_ne : n / 2 ≠ 0 := by omega
      obtain ⟨e, m, heq, hm⟩ := ih (n / 2) hhalf_lt hhalf_ne
      refine ⟨e + 1, m, ?_, hm⟩
      have hn_eq : n = 2 * (n / 2) := by omega
      calc
        n = 2 * (n / 2) := hn_eq
        _ = 2 * (2 ^ e * m) := by rw [heq]
        _ = 2 ^ (e + 1) * m := by rw [pow_succ]; ring

/-- Under `G1` (Dirichlet GRH), the class number `h(Δ₀)` and small split prime forms
factor every squarefree odd composite `N ≥ 15` into a nontrivial divisor `1 < d < N`. -/
theorem class_number_factors_composite_under_g1 {N : ℕ}
    (hN15 : 15 ≤ N) (hNodd : N % 2 = 1) (hNsqf : Squarefree N) (hNnp : ¬ Nat.Prime N) :
    ∃ d : ℕ, 1 < d ∧ d < N ∧ d ∣ N := by
  have hcard_ne : classNumber N ≠ 0 := by
    unfold classNumber
    exact (Fintype.card_pos_iff.mpr ⟨(1 : AXIOM_ClassGroup N)⟩).ne'
  obtain ⟨e, m, hcard_eq, hm_odd⟩ := exists_two_pow_mul_odd (classNumber N) hcard_ne
  have hpow_all : ∀ g : AXIOM_ClassGroup N, g ^ (2 ^ e * m) = 1 := by
    intro g
    rw [← hcard_eq]
    unfold classNumber
    exact pow_card_eq_one
  obtain ⟨C, _, hG1⟩ := AXIOM_g1_dirichlet_genus_split_primes
  obtain ⟨hG1_3, hG1_1⟩ := hG1 N hN15 hNodd hNsqf hNnp
  have hmod4 : N % 4 = 3 ∨ N % 4 = 1 := by omega
  rcases hmod4 with h3 | h1
  · obtain ⟨ℓ, _, _, hnsq⟩ := hG1_3 h3
    let g : AXIOM_ClassGroup N := AXIOM_splitPrimeForm N ℓ
    have hgm_nsq : ∀ x : AXIOM_ClassGroup N, x ^ 2 ≠ g ^ m :=
      odd_pow_nonsquare hm_odd hnsq
    have hgm_ne : g ^ m ≠ 1 := fun h => hgm_nsq 1 (by rw [h]; exact one_pow 2)
    obtain ⟨j, _, hz_ne, hz_sq⟩ := two_power_descent (hpow_all g) hgm_ne
    exact AXIOM_gauss_schoof_ambiguous_form_factoring N (g ^ (2 ^ j * m))
      hN15 hNodd hNsqf hNnp hz_ne hz_sq (Or.inl h3)
  · obtain ⟨ℓ₁, ℓ₂, _, _, _, _, hnsq₁, hnsq₂, hnsq₁₂⟩ := hG1_1 h1
    let g₁ : AXIOM_ClassGroup N := AXIOM_splitPrimeForm N ℓ₁
    let g₂ : AXIOM_ClassGroup N := AXIOM_splitPrimeForm N ℓ₂
    let u₁ : AXIOM_ClassGroup N := g₁ ^ m
    let u₂ : AXIOM_ClassGroup N := g₂ ^ m
    have hu₁_pow : u₁ ^ (2 ^ e) = 1 := by
      dsimp only [u₁]
      rw [← pow_mul, mul_comm m (2 ^ e)]
      exact hpow_all g₁
    have hu₂_pow : u₂ ^ (2 ^ e) = 1 := by
      dsimp only [u₂]
      rw [← pow_mul, mul_comm m (2 ^ e)]
      exact hpow_all g₂
    have hu₁_nsq : ∀ x : AXIOM_ClassGroup N, x ^ 2 ≠ u₁ :=
      odd_pow_nonsquare hm_odd hnsq₁
    have hu₂_nsq : ∀ x : AXIOM_ClassGroup N, x ^ 2 ≠ u₂ :=
      odd_pow_nonsquare hm_odd hnsq₂
    have hu₁₂_nsq : ∀ x : AXIOM_ClassGroup N, x ^ 2 ≠ u₁ * u₂ := by
      have heq_mul : u₁ * u₂ = (g₁ * g₂) ^ m := by
        dsimp only [u₁, u₂]
        rw [mul_pow]
      rw [heq_mul]
      exact odd_pow_nonsquare hm_odd hnsq₁₂
    obtain ⟨z, hz_ne, hz_sq, hz_ne_t⟩ :=
      two_group_involution_avoiding
        (AXIOM_trivialAmbiguousForm N)
        (AXIOM_trivialAmbiguousForm_sq N h1)
        e e u₁ u₂ hu₁_pow hu₂_pow hu₁_nsq hu₂_nsq hu₁₂_nsq
    exact AXIOM_gauss_schoof_ambiguous_form_factoring N z
      hN15 hNodd hNsqf hNnp hz_ne hz_sq (Or.inr ⟨h1, hz_ne_t⟩)

end Classiquant.Reductions.ClassNumberFactoring
