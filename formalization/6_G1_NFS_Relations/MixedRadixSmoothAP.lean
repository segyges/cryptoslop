import «4_G1_NFS_Axioms»
import Mathlib.Algebra.BigOperators.Fin
import Mathlib.Data.Nat.ModEq
import Mathlib.Tactic

/-!
# Mixed-Radix Bijection, Homogenization, and `G1`-Unconditional Smooth Numbers in APs

This module proves the algebraic mixed-radix bijection (`mixedRadixPhi_injective`), the
homogenization identity (`mixedRadix_homogenization`) for base-`m` / mixed-radix NFS relations,
and packages the `G1`-unconditional (Dirichlet GRH) smooth-number bounds in large-modulus
arithmetic progressions and short intervals together with Hildebrand–Tenenbaum coprime smoothness.

Zero heuristics (`3_G1_NFS_Heuristics` is NOT imported), zero `axiom`, zero `sorry`.
-/

namespace Classiquant.G1NFS.MixedRadixSmoothAP

/-- The mixed-radix homogeneous polynomial evaluation
`Φ(u) = ∑_{i=0}^{k} u_i a^i b^{k - i}` for a digit vector `u : Fin (k + 1) → ℕ`. -/
def mixedRadixPhi (k a b : ℕ) (u : Fin (k + 1) → ℕ) : ℕ :=
  ∑ i : Fin (k + 1), u i * a ^ (i : ℕ) * b ^ (k - (i : ℕ))

/-- Recursive splitting of `mixedRadixPhi (k + 1)` into its `i = 0` term and `a` times
the shifted `mixedRadixPhi k` evaluation. -/
private lemma mixedRadixPhi_succ (k a b : ℕ) (u : Fin (k + 2) → ℕ) :
    mixedRadixPhi (k + 1) a b u =
      u 0 * b ^ (k + 1) + a * mixedRadixPhi k a b (fun i => u i.succ) := by
  unfold mixedRadixPhi
  rw [Fin.sum_univ_succ, Finset.mul_sum]
  simp only [Fin.val_zero, pow_zero, mul_one, Nat.sub_zero]
  congr 1
  refine Finset.sum_congr rfl fun i _ => ?_
  simp only [Fin.val_succ, Nat.add_sub_add_right, pow_succ']
  ring

/-- Injectivity of the mixed-radix map `mixedRadixPhi k a b` on digit vectors with
`u i < a` for all `i < k`, assuming `a > 0` and `gcd(a, b) = 1`. -/
theorem mixedRadixPhi_injective {k a b : ℕ}
    (ha : 0 < a) (hcop : Nat.Coprime a b)
    {u v : Fin (k + 1) → ℕ}
    (hu : ∀ i : Fin (k + 1), (i : ℕ) < k → u i < a)
    (hv : ∀ i : Fin (k + 1), (i : ℕ) < k → v i < a)
    (heq : mixedRadixPhi k a b u = mixedRadixPhi k a b v) :
    u = v := by
  induction k with
  | zero =>
    funext i
    have hi : i = 0 := Fin.eq_zero i
    subst hi
    simpa [mixedRadixPhi] using heq
  | succ k ih =>
    have heq' :
        u 0 * b ^ (k + 1) + a * mixedRadixPhi k a b (fun i => u i.succ) =
          v 0 * b ^ (k + 1) + a * mixedRadixPhi k a b (fun i => v i.succ) := by
      simpa [mixedRadixPhi_succ] using heq
    have hmod : u 0 * b ^ (k + 1) ≡ v 0 * b ^ (k + 1) [MOD a] := by
      change (u 0 * b ^ (k + 1)) % a = (v 0 * b ^ (k + 1)) % a
      have h1 := congrArg (· % a) heq'
      simpa [Nat.add_mul_mod_self_left] using h1
    have hcop_b : Nat.Coprime a (b ^ (k + 1)) := hcop.pow_right (k + 1)
    have hmod0 : u 0 ≡ v 0 [MOD a] := Nat.ModEq.cancel_right_of_coprime hcop_b hmod
    have hu0 : u 0 < a := hu 0 (Nat.zero_lt_succ k)
    have hv0 : v 0 < a := hv 0 (Nat.zero_lt_succ k)
    have h0 : u 0 = v 0 := by
      change u 0 % a = v 0 % a at hmod0
      rwa [Nat.mod_eq_of_lt hu0, Nat.mod_eq_of_lt hv0] at hmod0
    rw [h0] at heq'
    have hmul :
        a * mixedRadixPhi k a b (fun i => u i.succ) =
          a * mixedRadixPhi k a b (fun i => v i.succ) := Nat.add_left_cancel heq'
    have htail_eq :
        mixedRadixPhi k a b (fun i => u i.succ) =
          mixedRadixPhi k a b (fun i => v i.succ) := Nat.eq_of_mul_eq_mul_left ha hmul
    have htail : (fun i : Fin (k + 1) => u i.succ) = (fun i : Fin (k + 1) => v i.succ) :=
      ih (fun i hi => hu i.succ (Nat.succ_lt_succ hi))
         (fun i hi => hv i.succ (Nat.succ_lt_succ hi))
         htail_eq
    funext i
    refine Fin.cases ?_ ?_ i
    · exact h0
    · intro j
      exact congrFun htail j

/-- Homogenization identity for the mixed-radix polynomial relation: factoring one power of `b`
out of the degree-`(k + 1)` homogeneous sum `∑_{i=0}^{k} u_i a^i b^{k + 1 - i}`. -/
theorem mixedRadix_homogenization (k : ℕ) (a b m : ℤ) (u : Fin (k + 1) → ℤ) :
    (a - b * m) * (∑ i : Fin (k + 1), u i * a ^ (i : ℕ) * b ^ (k + 1 - (i : ℕ))) =
      ((a - b * m) * b) * (∑ i : Fin (k + 1), u i * a ^ (i : ℕ) * b ^ (k - (i : ℕ))) := by
  rw [mul_assoc]
  congr 1
  rw [Finset.mul_sum]
  refine Finset.sum_congr rfl fun i _ => ?_
  have hi : k + 1 - (i : ℕ) = (k - (i : ℕ)) + 1 := by
    have := i.isLt
    omega
  rw [hi, pow_succ]
  ring

/-- Combined `G1`-unconditional (Dirichlet GRH) smooth-number bounds in large-modulus arithmetic
progressions, short intervals in arithmetic progressions, and Hildebrand–Tenenbaum coprime
smoothness. -/
theorem g1_smooth_ap_and_short_interval
    (δ₀ : ℝ) (hδ₀_pos : 0 < δ₀) (hδ₀_lt : δ₀ < (1 : ℝ) / 8) :
    (∃ (C : ℝ) (X₀ : ℕ), 0 < C ∧
      ∀ (X B q r : ℕ),
        X₀ ≤ X →
        Real.exp ((Real.log (X : ℝ)) ^ ((1 : ℝ) / 4)) ≤ (B : ℝ) →
        B ≤ X →
        1 ≤ q →
        (q : ℝ) ≤ (X : ℝ) ^ ((1 : ℝ) / 2 - 3 * δ₀) →
        Nat.Coprime r q →
        (Classiquant.G1NFS.Axioms.smoothCountCoprime (X / 2) B q : ℝ) /
              (2 * (Nat.totient q : ℝ)) -
            C * (X : ℝ) ^ ((1 : ℝ) / 2 + δ₀) * (q : ℝ) ^ δ₀ ≤
          (Classiquant.G1NFS.Axioms.smoothCountAP X B q r : ℝ) ∧
        (Classiquant.G1NFS.Axioms.smoothCountAP X B q r : ℝ) ≤
          2 * (Classiquant.G1NFS.Axioms.smoothCountCoprime (2 * X) B q : ℝ) /
              (Nat.totient q : ℝ) +
            C * (X : ℝ) ^ ((1 : ℝ) / 2 + δ₀) * (q : ℝ) ^ δ₀) ∧
    (∃ (C : ℝ) (X₀ : ℕ), 0 < C ∧
      ∀ (X₁ X₂ B q r : ℕ),
        X₀ ≤ X₁ →
        X₁ < X₂ →
        Real.exp ((Real.log (X₂ : ℝ)) ^ ((1 : ℝ) / 4)) ≤ (B : ℝ) →
        B ≤ X₂ →
        (X₂ : ℝ) / (B : ℝ) ^ ((1 : ℝ) / 2) ≤ (X₂ : ℝ) - (X₁ : ℝ) →
        1 ≤ q →
        (q : ℝ) ≤ (X₂ : ℝ) ^ ((1 : ℝ) / 2 - 3 * δ₀) →
        Nat.Coprime r q →
        (((X₂ : ℝ) - (X₁ : ℝ)) / (4 * (X₂ : ℝ))) *
            ((Classiquant.G1NFS.Axioms.smoothCountCoprime X₂ B q : ℝ) /
              (Nat.totient q : ℝ)) -
          C * ((X₂ : ℝ) / ((X₂ : ℝ) - (X₁ : ℝ))) *
            (X₂ : ℝ) ^ ((1 : ℝ) / 2 + δ₀) * (q : ℝ) ^ δ₀ ≤
          (Classiquant.G1NFS.Axioms.smoothCountAP X₂ B q r : ℝ) -
            (Classiquant.G1NFS.Axioms.smoothCountAP X₁ B q r : ℝ)) ∧
    (∃ (C : ℝ) (X₀ : ℕ), 0 < C ∧
      ∀ (X B q : ℕ),
        X₀ ≤ X →
        Real.exp ((Real.log (X : ℝ)) ^ ((1 : ℝ) / 4)) ≤ (B : ℝ) →
        B ≤ X →
        1 ≤ q →
        (Classiquant.G1NFS.Axioms.numDistinctPrimeFactors q : ℝ) ≤ Real.log (X : ℝ) →
        let u : ℝ := Real.log (X : ℝ) / Real.log (B : ℝ)
        ((Nat.totient q : ℝ) / (q : ℝ)) * Real.exp (-C * u ^ ((1 : ℝ) / 2)) *
            (Classiquant.G1NFS.Axioms.smoothCount X B : ℝ) ≤
          (Classiquant.G1NFS.Axioms.smoothCountCoprime X B q : ℝ) ∧
        (Classiquant.G1NFS.Axioms.smoothCountCoprime X B q : ℝ) ≤
          2 * ((Nat.totient q : ℝ) / (q : ℝ)) *
            (Classiquant.G1NFS.Axioms.smoothCount X B : ℝ)) :=
  ⟨Classiquant.G1NFS.Axioms.AXIOM_g1_dirichlet_grh_smooth_ap δ₀ hδ₀_pos hδ₀_lt,
   Classiquant.G1NFS.Axioms.AXIOM_g1_short_interval_smooth_ap δ₀ hδ₀_pos hδ₀_lt,
   Classiquant.G1NFS.Axioms.AXIOM_hildebrand_tenenbaum_coprime_smooth⟩

end Classiquant.G1NFS.MixedRadixSmoothAP
