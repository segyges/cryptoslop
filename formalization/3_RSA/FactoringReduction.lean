import «1_RSA_Axioms»
import Mathlib.Data.Int.GCD
import Mathlib.Data.Int.ModEq
import Mathlib.Tactic

/-!
# GNFS Congruence-of-Squares Factoring Reduction & Square-Root Stage Bound (`«3_RSA».FactoringReduction`)

Formalizes the final stage of the General Number Field Sieve (GNFS):
1. `congruence_of_squares_factor`: A nontrivial congruence of squares `a^2 ≡ b^2 (mod N)`
   with `N ∤ (a - b)` and `N ∤ (a + b)` yields a nontrivial factor `d = gcd(a - b, N)` of `N`
   satisfying `1 < d < N` and `d ∣ N`.
2. `montgomery_sqrt_stage_bound`: Specializes Montgomery's (1994) iterative ideal-reduction
   algebraic square-root bit-complexity bound on `AXIOM_montgomerySqrtBitOps` from `1_RSA_Axioms`.
3. `factoring_reduction_with_sqrt`: Combines deterministic factor extraction with the
   algebraic square-root stage bit-complexity bound (zero heuristics).
-/

namespace Classiquant.RSA.FactoringReduction

open Classiquant.RSA.Axioms

/-- **Congruence-of-squares factoring reduction.**
If `1 < N`, `a^2 ≡ b^2 [ZMOD N]`, `N ∤ (a - b)`, and `N ∤ (a + b)`, then
`d = Int.gcd (a - b) N` is a nontrivial divisor of `N` (`1 < d ∧ d < N ∧ d ∣ N`). -/
theorem congruence_of_squares_factor {N : ℕ} {a b : ℤ}
    (hN : 1 < N)
    (hsq : a ^ 2 ≡ b ^ 2 [ZMOD (N : ℤ)])
    (hsub : ¬((N : ℤ) ∣ a - b))
    (hadd : ¬((N : ℤ) ∣ a + b)) :
    1 < Int.gcd (a - b) N ∧ Int.gcd (a - b) N < N ∧ Int.gcd (a - b) N ∣ N := by
  let d : ℕ := Int.gcd (a - b) (N : ℤ)
  have hsq_dvd : (N : ℤ) ∣ a ^ 2 - b ^ 2 := Int.modEq_iff_dvd.mp hsq.symm
  have hprod : (N : ℤ) ∣ (a - b) * (a + b) := by
    have heq : a ^ 2 - b ^ 2 = (a - b) * (a + b) := by ring
    rwa [heq] at hsq_dvd
  have hd_dvd_int : (d : ℤ) ∣ (N : ℤ) := @Int.gcd_dvd_right (a - b) (N : ℤ)
  have hd_dvd : d ∣ N := Int.ofNat_dvd.mp hd_dvd_int
  have hN_pos : 0 < N := by omega
  have hd_pos : 0 < d := Nat.pos_of_dvd_of_pos hd_dvd hN_pos
  have hd_le : d ≤ N := Nat.le_of_dvd hN_pos hd_dvd
  have hd_ne_N : d ≠ N := by
    intro hdN
    have hd_dvd_sub : (d : ℤ) ∣ a - b := @Int.gcd_dvd_left (a - b) (N : ℤ)
    rw [hdN] at hd_dvd_sub
    exact hsub hd_dvd_sub
  have hd_lt : d < N := Nat.lt_of_le_of_ne hd_le hd_ne_N
  have hd_ne_one : d ≠ 1 := by
    intro hd1
    have hbez : (d : ℤ) = (a - b) * Int.gcdA (a - b) (N : ℤ) +
        (N : ℤ) * Int.gcdB (a - b) (N : ℤ) := @Int.gcd_eq_gcd_ab (a - b) (N : ℤ)
    have hbez1 : (1 : ℤ) = (a - b) * Int.gcdA (a - b) (N : ℤ) +
        (N : ℤ) * Int.gcdB (a - b) (N : ℤ) := by
      rw [hd1, Nat.cast_one] at hbez
      exact hbez
    obtain ⟨k, hk⟩ := hprod
    have hN_dvd_add : (N : ℤ) ∣ a + b := by
      refine ⟨k * Int.gcdA (a - b) (N : ℤ) + Int.gcdB (a - b) (N : ℤ) * (a + b), ?_⟩
      calc
        a + b = (1 : ℤ) * (a + b) := (one_mul _).symm
        _ = ((a - b) * Int.gcdA (a - b) (N : ℤ) +
              (N : ℤ) * Int.gcdB (a - b) (N : ℤ)) * (a + b) := by rw [hbez1]
        _ = (a - b) * (a + b) * Int.gcdA (a - b) (N : ℤ) +
              (N : ℤ) * (Int.gcdB (a - b) (N : ℤ) * (a + b)) := by ring
        _ = (N : ℤ) * k * Int.gcdA (a - b) (N : ℤ) +
              (N : ℤ) * (Int.gcdB (a - b) (N : ℤ) * (a + b)) := by rw [hk]
        _ = (N : ℤ) * (k * Int.gcdA (a - b) (N : ℤ) +
              Int.gcdB (a - b) (N : ℤ) * (a + b)) := by ring
    exact hadd hN_dvd_add
  have hd_gt_one : 1 < d := by omega
  exact ⟨hd_gt_one, hd_lt, hd_dvd⟩

/-- **Montgomery (1994) algebraic square-root stage bit-complexity bound.**
Specializes `AXIOM_montgomery_sqrt_bit_complexity` on `AXIOM_montgomerySqrtBitOps spec`. -/
theorem montgomery_sqrt_stage_bound (spec : AlgebraicSqrtSpec) :
    ∃ C : ℝ, 0 < C ∧
      0 ≤ AXIOM_montgomerySqrtBitOps spec ∧
      AXIOM_montgomerySqrtBitOps spec ≤
        C * (spec.deg : ℝ) ^ 3 * (spec.numRelations : ℝ) *
          (Real.logb 2 ((spec.numRelations : ℝ) + 2)) ^ 2 *
          Real.logb 2 ((spec.coeffHeight : ℝ) + 2) := by
  obtain ⟨C, hC, hbound⟩ := AXIOM_montgomery_sqrt_bit_complexity
  exact ⟨C, hC, hbound spec⟩

/-- **Combined factoring reduction and square-root complexity theorem.** -/
theorem factoring_reduction_with_sqrt {N : ℕ} {a b : ℤ}
    (hN : 1 < N)
    (hsq : a ^ 2 ≡ b ^ 2 [ZMOD (N : ℤ)])
    (hsub : ¬((N : ℤ) ∣ a - b))
    (hadd : ¬((N : ℤ) ∣ a + b))
    (spec : AlgebraicSqrtSpec) :
    (∃ d : ℕ, 1 < d ∧ d < N ∧ d ∣ N) ∧
    (∃ C : ℝ, 0 < C ∧
      0 ≤ AXIOM_montgomerySqrtBitOps spec ∧
      AXIOM_montgomerySqrtBitOps spec ≤
        C * (spec.deg : ℝ) ^ 3 * (spec.numRelations : ℝ) *
          (Real.logb 2 ((spec.numRelations : ℝ) + 2)) ^ 2 *
          Real.logb 2 ((spec.coeffHeight : ℝ) + 2)) :=
  ⟨⟨Int.gcd (a - b) N, congruence_of_squares_factor hN hsq hsub hadd⟩,
    montgomery_sqrt_stage_bound spec⟩

end Classiquant.RSA.FactoringReduction
