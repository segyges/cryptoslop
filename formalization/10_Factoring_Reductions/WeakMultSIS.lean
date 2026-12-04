import «9_Reductions_Axioms»
import «3_RSA».FactoringReduction
import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Algebra.Group.Subgroup.Defs
import Mathlib.Data.ZMod.Basic

/-!
# Regev Relation Lattice, Even-Relation Factoring, & Weak-MultSIS Bounds

This file formalizes the algebraic and geometric foundations of Regev's (2023/2025)
multiplicative relation lattice `ℒ(b; N) = ker(Φ_b) ⊆ ℤ^d` and the LLL / Minkowski
bounds used in the Weak-MultSIS factoring reduction (Branch 12):

1. Homomorphism properties of `relationMap b : (Fin d → ℤ) → (ZMod N)ˣ`
   (`relationMap_zero`, `relationMap_add`, `relationMap_neg`, `relationMap_nsmul`).
2. `relationLatticeSubgroup`: packages `ℒ(b; N)` as an `AddSubgroup (Fin d → ℤ)`.
3. `even_relation_factors`: an even relation `2 • z ∈ ℒ(b; N)` whose half-relation
   `Φ_b(z)` lifts to a nontrivial square root of `1 (mod N)` yields a nontrivial
   divisor `1 < d_fac < N` of `N` via `congruence_of_squares_factor`.
4. `short_relation_exists`: Minkowski's First Convex Body Theorem specialized to
   `relationLatticeSubgroup b`.
5. `lll_reduced_basis_exists`: LLL basis reduction norm bound for full-rank real lattices.
-/

namespace Classiquant.Reductions.WeakMultSIS

open Classiquant.Reductions.Axioms
open Classiquant.RSA.FactoringReduction

/-- `Φ_b(0) = 1`. -/
theorem relationMap_zero {N d : ℕ} (b : Fin d → (ZMod N)ˣ) :
    relationMap b 0 = 1 := by
  simp [relationMap]

/-- `Φ_b(z₁ + z₂) = Φ_b(z₁) · Φ_b(z₂)`. -/
theorem relationMap_add {N d : ℕ} (b : Fin d → (ZMod N)ˣ) (z₁ z₂ : Fin d → ℤ) :
    relationMap b (z₁ + z₂) = relationMap b z₁ * relationMap b z₂ := by
  simp only [relationMap, Pi.add_apply, zpow_add, Finset.prod_mul_distrib]

/-- `Φ_b(-z) = Φ_b(z)⁻¹`. -/
theorem relationMap_neg {N d : ℕ} (b : Fin d → (ZMod N)ˣ) (z : Fin d → ℤ) :
    relationMap b (-z) = (relationMap b z)⁻¹ := by
  apply eq_inv_of_mul_eq_one_left
  rw [← relationMap_add, neg_add_cancel, relationMap_zero]

/-- `Φ_b(k • z) = Φ_b(z)^k` for `k : ℕ`. -/
theorem relationMap_nsmul {N d : ℕ} (b : Fin d → (ZMod N)ˣ) (k : ℕ) (z : Fin d → ℤ) :
    relationMap b (k • z) = (relationMap b z) ^ k := by
  induction k with
  | zero =>
    simp [relationMap_zero]
  | succ k ih =>
    rw [succ_nsmul, relationMap_add, ih, pow_succ]

/-- Regev's multiplicative relation lattice `ℒ(b; N) = ker(Φ_b)` as an `AddSubgroup (Fin d → ℤ)`. -/
def relationLatticeSubgroup {N d : ℕ} (b : Fin d → (ZMod N)ˣ) : AddSubgroup (Fin d → ℤ) where
  carrier := {z | inRelationLattice b z}
  zero_mem' := relationMap_zero b
  add_mem' {x y} hx hy := by
    change relationMap b x = 1 at hx
    change relationMap b y = 1 at hy
    change relationMap b (x + y) = 1
    rw [relationMap_add, hx, hy, mul_one]
  neg_mem' {x} hx := by
    change relationMap b x = 1 at hx
    change relationMap b (-x) = 1
    rw [relationMap_neg, hx, inv_one]

/-- **Even-relation factoring reduction.**
If `2 • z ∈ ℒ(b; N)` and `a ∈ ℤ` lifts `Φ_b(z) ∈ (ℤ/Nℤ)ˣ` with `N ∤ (a - 1)` and `N ∤ (a + 1)`,
then `N` has a nontrivial divisor `1 < d_fac < N`. -/
theorem even_relation_factors {N d : ℕ} (b : Fin d → (ZMod N)ˣ) (z : Fin d → ℤ) (a : ℤ)
    (hN : 1 < N)
    (heven : inRelationLattice b (2 • z))
    (hlift : (a : ZMod N) = ((relationMap b z : (ZMod N)ˣ) : ZMod N))
    (hsub : ¬((N : ℤ) ∣ a - 1))
    (hadd : ¬((N : ℤ) ∣ a + 1)) :
    ∃ d_fac : ℕ, 1 < d_fac ∧ d_fac < N ∧ d_fac ∣ N := by
  have hsq_unit : (relationMap b z) ^ 2 = 1 := by
    rw [← relationMap_nsmul]
    exact heven
  have hsq_val : (((relationMap b z : (ZMod N)ˣ) : ZMod N)) ^ 2 = (1 : ZMod N) := by
    rw [← Units.val_pow_eq_pow_val, hsq_unit, Units.val_one]
  have hsq_zmod : ((a ^ 2 : ℤ) : ZMod N) = (((1 : ℤ) ^ 2 : ℤ) : ZMod N) := by
    rw [Int.cast_pow, one_pow, Int.cast_one, hlift, hsq_val]
  have hsq : a ^ 2 ≡ (1 : ℤ) ^ 2 [ZMOD (N : ℤ)] :=
    (ZMod.intCast_eq_intCast_iff (a ^ 2) ((1 : ℤ) ^ 2) N).mp hsq_zmod
  exact ⟨Int.gcd (a - 1) N, congruence_of_squares_factor hN hsq hsub hadd⟩

/-- **Minkowski short vector in `relationLatticeSubgroup b`.**
For `N ≥ 2` and `d ≥ 1`, `ℒ(b; N)` contains a nonzero vector `z` with
`‖z‖₂² ≤ d · φ(N)^{2/d}`. -/
theorem short_relation_exists {N d : ℕ} (b : Fin d → (ZMod N)ˣ)
    (hN : 2 ≤ N) (hd : 1 ≤ d) :
    ∃ z : Fin d → ℤ, z ≠ 0 ∧ z ∈ relationLatticeSubgroup b ∧
      intNormSq z ≤ (d : ℝ) * (Nat.totient N : ℝ) ^ ((2 : ℝ) / (d : ℝ)) := by
  obtain ⟨z, hz_ne, hz_lat, hz_norm⟩ :=
    AXIOM_minkowski_relation_lattice_short_vector N d b hN hd
  exact ⟨z, hz_ne, hz_lat, hz_norm⟩

/-- **LLL reduced basis existence and norm bound.**
Applies `AXIOM_lll_basis_reduction_bound` to any full-rank basis `B : Fin D → (Fin D → ℝ)`
with `D ≥ 1`. -/
theorem lll_reduced_basis_exists {D : ℕ} (B : Fin D → (Fin D → ℝ))
    (hD : 1 ≤ D) (hB : AreLinIndepReal B) :
    ∃ W : Fin D → (Fin D → ℝ),
      AreLinIndepReal W ∧
      (∀ i : Fin D, ∃ c : Fin D → ℤ, ∀ j : Fin D, W i j = ∑ m : Fin D, (c m : ℝ) * B m j) ∧
      (∀ i : Fin D, ∃ c : Fin D → ℤ, ∀ j : Fin D, B i j = ∑ m : Fin D, (c m : ℝ) * W m j) ∧
      (∀ (k : ℕ) (T : ℝ) (V : Fin k → (Fin D → ℝ)),
        1 ≤ k → k ≤ D → 0 ≤ T → AreLinIndepReal V →
        (∀ r : Fin k, ∃ c : Fin D → ℤ, ∀ j : Fin D, V r j = ∑ m : Fin D, (c m : ℝ) * B m j) →
        (∀ r : Fin k, euclideanNormSq (V r) ≤ T ^ 2) →
        ∀ i : Fin D, i.val < k → euclideanNormSq (W i) ≤ (2 : ℝ) ^ (D - 1) * T ^ 2) :=
  AXIOM_lll_basis_reduction_bound D B hD hB

end Classiquant.Reductions.WeakMultSIS
