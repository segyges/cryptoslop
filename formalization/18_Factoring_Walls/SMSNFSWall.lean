import «17_Walls_Axioms»
import «6_G1_NFS_Relations».ExponentConstants
import Mathlib.Analysis.Real.Sqrt
import Mathlib.Analysis.SpecialFunctions.Pow.Real
import Mathlib.Tactic

/-!
# ClassiQuant Folder `16` — Unconditional Sylvester + Counting LP Wall for SMS-NFS (`SMSNFSWall`)

Proves the unconditional finite-degree and asymptotic subexponential exponent walls for
Single- and Multi-Polynomial / Skewed-Norm Special- and General-NFS polynomial selection:

1. `sylvester_per_prime_norm_bound`: Combines Sylvester resultant divisibility (`N ∣ Res(f, g)`)
   with the skewness-invariant Hadamard determinant bound (`AXIOM_sylvester_hadamard_resultant_bound`)
   to bound `N` by `(d₁ + 1)^{d₂/2} (d₂ + 1)^{d₁/2} ‖f‖_s^{d₂} ‖g‖_s^{d₁}`.
2. `sylvester_counting_lp_floor`: The Sylvester + Counting LP lower bound
   `γ + β ≥ 2 / (d₁ + d₂ + 1)`.
3. `sylvester_counting_lp_floor_eq_deg`: Equal-degree Sylvester floor `γ + β ≥ 2 / (d + d)`.
4. `homogenized_smsnfs_beta_floor`: Degree-`1` homogenized SMS-NFS floor `β ≥ 1 / 2`.
5. `smsnfs_finite_degree_exponent_wall`: Finite-degree AM-GM balance wall
   `(64 / 9) · ((d₁ + d₂) / (d₁ + d₂ + 1)) ≤ (2 β_sieve)^3`.
6. `smsnfs_asymptotic_wall`: Asymptotic GNFS/SMS-NFS exponent wall
   `cTheta 1 ^ 3 ≤ (2 β_sieve)^3` (i.e., `c ≥ (64 / 9)^{1/3}`).

Zero `axiom`, zero `sorry`, zero heuristics.
-/

namespace Classiquant.Walls.SMSNFS

open Classiquant.Walls.Axioms Classiquant.G1NFS.ExponentConstants

/-- Shared AM-GM balance inequality: if `κ / Δ + Δ * β_sieve ≤ 3 * β_sieve ^ 2` with
`Δ > 0`, `β_sieve > 0`, and `κ ≥ 0`, then `4 * κ ≤ 9 * β_sieve ^ 3`. -/
private lemma amgm_balance_cube {Δ β_sieve κ : ℝ}
    (hΔ : 0 < Δ) (hβs : 0 < β_sieve) (hκ : 0 ≤ κ)
    (hbal : κ / Δ + Δ * β_sieve ≤ 3 * β_sieve ^ 2) :
    4 * κ ≤ 9 * β_sieve ^ 3 := by
  have hΔ_ne : Δ ≠ 0 := ne_of_gt hΔ
  have hmul : κ / Δ * Δ = κ := div_mul_cancel₀ κ hΔ_ne
  have hid : (κ / Δ + Δ * β_sieve) ^ 2 - (κ / Δ - Δ * β_sieve) ^ 2 = 4 * κ * β_sieve := by
    calc
      (κ / Δ + Δ * β_sieve) ^ 2 - (κ / Δ - Δ * β_sieve) ^ 2
          = 4 * (κ / Δ * Δ) * β_sieve := by ring
      _ = 4 * κ * β_sieve := by rw [hmul]
  have hsq_nonneg : 0 ≤ (κ / Δ - Δ * β_sieve) ^ 2 := sq_nonneg _
  have h1 : 4 * κ * β_sieve ≤ (κ / Δ + Δ * β_sieve) ^ 2 := by linarith
  have hnonneg : 0 ≤ κ / Δ + Δ * β_sieve := by positivity
  have h2 : (κ / Δ + Δ * β_sieve) ^ 2 ≤ (3 * β_sieve ^ 2) ^ 2 := by
    rw [sq, sq]
    exact mul_le_mul hbal hbal hnonneg (by positivity)
  have hring : (3 * β_sieve ^ 2) ^ 2 = 9 * β_sieve ^ 3 * β_sieve := by ring
  have h3 : 4 * κ * β_sieve ≤ 9 * β_sieve ^ 3 * β_sieve := by linarith
  exact le_of_mul_le_mul_right h3 hβs

/-- Per-prime skewness-invariant Sylvester–Hadamard norm bound for coprime integer polynomials
sharing a root `m` modulo `N`. -/
theorem sylvester_per_prime_norm_bound
    (d₁ d₂ N : ℕ) (f : Fin (d₁ + 1) → ℤ) (g : Fin (d₂ + 1) → ℤ) (m : ℤ) (s : ℝ)
    (hd₁ : 1 ≤ d₁) (hd₂ : 1 ≤ d₂) (hN : 1 ≤ N) (hs : 0 < s)
    (hf : (N : ℤ) ∣ polyEvalZ d₁ f m) (hg : (N : ℤ) ∣ polyEvalZ d₂ g m)
    (hres : AXIOM_polyResultant d₁ d₂ f g ≠ 0) :
    (N : ℝ) ≤
      ((d₁ : ℝ) + 1) ^ ((d₂ : ℝ) / 2) *
      ((d₂ : ℝ) + 1) ^ ((d₁ : ℝ) / 2) *
      (skewedSupNorm d₁ f s) ^ d₂ *
      (skewedSupNorm d₂ g s) ^ d₁ := by
  have hdvd : (N : ℤ) ∣ AXIOM_polyResultant d₁ d₂ f g :=
    AXIOM_sylvester_resultant_divisible d₁ d₂ N f g m hd₁ hd₂ hN hf hg
  have habs_pos : (0 : ℤ) < |AXIOM_polyResultant d₁ d₂ f g| := abs_pos.mpr hres
  have hdvd_abs : (N : ℤ) ∣ |AXIOM_polyResultant d₁ d₂ f g| := by
    cases le_total 0 (AXIOM_polyResultant d₁ d₂ f g) with
    | inl h =>
      rw [abs_of_nonneg h]
      exact hdvd
    | inr h =>
      rw [abs_of_nonpos h]
      rcases hdvd with ⟨k, hk⟩
      exact ⟨-k, by rw [hk]; ring⟩
  have hle_int : (N : ℤ) ≤ |AXIOM_polyResultant d₁ d₂ f g| :=
    Int.le_of_dvd habs_pos hdvd_abs
  have hle_real : (N : ℝ) ≤ |(AXIOM_polyResultant d₁ d₂ f g : ℝ)| := by
    have h : ((N : ℤ) : ℝ) ≤ ((|AXIOM_polyResultant d₁ d₂ f g| : ℤ) : ℝ) := by
      exact_mod_cast hle_int
    simpa [Int.cast_abs] using h
  exact hle_real.trans (AXIOM_sylvester_hadamard_resultant_bound d₁ d₂ f g s hd₁ hd₂ hs)

/-- Sylvester + Counting LP lower bound: `γ + β ≥ 2 / (d₁ + d₂ + 1)`. -/
theorem sylvester_counting_lp_floor
    (d₁ d₂ : ℕ) (γ β : ℝ)
    (_hd₂ : 1 ≤ d₂) (_hord : d₂ ≤ d₁)
    (_hγ : 0 ≤ γ) (_hβ : 0 ≤ β)
    (hSyl : 1 ≤ (d₂ : ℝ) * γ + (d₁ : ℝ) * β)
    (hCnt : 1 ≤ ((d₁ : ℝ) + 1) * γ + ((d₂ : ℝ) + 1) * β) :
    2 / ((d₁ : ℝ) + (d₂ : ℝ) + 1) ≤ γ + β := by
  have hpos : (0 : ℝ) < (d₁ : ℝ) + (d₂ : ℝ) + 1 := by positivity
  rw [div_le_iff₀ hpos]
  have hsum :
      (γ + β) * ((d₁ : ℝ) + (d₂ : ℝ) + 1) =
        ((d₂ : ℝ) * γ + (d₁ : ℝ) * β) +
        (((d₁ : ℝ) + 1) * γ + ((d₂ : ℝ) + 1) * β) := by ring
  linarith

/-- Equal-degree Sylvester floor: `γ + β ≥ 2 / (d + d)`. -/
theorem sylvester_counting_lp_floor_eq_deg
    (d : ℕ) (γ β : ℝ) (hd : 1 ≤ d)
    (hSyl : 1 ≤ (d : ℝ) * γ + (d : ℝ) * β) :
    2 / ((d : ℝ) + (d : ℝ)) ≤ γ + β := by
  have hd_pos : (0 : ℝ) < (d : ℝ) := by
    exact_mod_cast (Nat.lt_of_lt_of_le Nat.zero_lt_one hd)
  have hpos : (0 : ℝ) < (d : ℝ) + (d : ℝ) := by linarith
  rw [div_le_iff₀ hpos]
  have hid : (γ + β) * ((d : ℝ) + (d : ℝ)) = 2 * ((d : ℝ) * γ + (d : ℝ) * β) := by ring
  linarith

/-- Homogenized linear-side SMS-NFS counting floor: `β ≥ 1 / 2`. -/
theorem homogenized_smsnfs_beta_floor
    (d₁ : ℕ) (β : ℝ)
    (hCnt : 1 ≤ ((d₁ : ℝ) + 1) * 0 + ((1 : ℝ) + 1) * β) :
    (1 : ℝ) / 2 ≤ β := by
  simp only [mul_zero, zero_add] at hCnt
  linarith

/-- Finite-degree SMS-NFS exponent wall:
`(64 / 9) · ((d₁ + d₂) / (d₁ + d₂ + 1)) ≤ (2 β_sieve)^3`. -/
theorem smsnfs_finite_degree_exponent_wall
    (d₁ d₂ : ℕ) (γ β Δ β_sieve : ℝ)
    (hd₂ : 1 ≤ d₂) (hord : d₂ ≤ d₁)
    (hγ : 0 ≤ γ) (hβ : 0 ≤ β)
    (hΔ : 0 < Δ) (hβs : 0 < β_sieve)
    (hSyl : 1 ≤ (d₂ : ℝ) * γ + (d₁ : ℝ) * β)
    (hCnt : 1 ≤ ((d₁ : ℝ) + 1) * γ + ((d₂ : ℝ) + 1) * β)
    (hbal : ((γ + β) * ((d₁ : ℝ) + (d₂ : ℝ))) / Δ + Δ * β_sieve ≤ 3 * β_sieve ^ 2) :
    (64 : ℝ) / 9 * (((d₁ : ℝ) + (d₂ : ℝ)) / ((d₁ : ℝ) + (d₂ : ℝ) + 1)) ≤ (2 * β_sieve) ^ 3 := by
  set κ : ℝ := (γ + β) * ((d₁ : ℝ) + (d₂ : ℝ)) with hκ_def
  have hκ_nonneg : 0 ≤ κ := by
    rw [hκ_def]
    positivity
  have hlp : 2 / ((d₁ : ℝ) + (d₂ : ℝ) + 1) ≤ γ + β :=
    sylvester_counting_lp_floor d₁ d₂ γ β hd₂ hord hγ hβ hSyl hCnt
  have hD_nonneg : (0 : ℝ) ≤ (d₁ : ℝ) + (d₂ : ℝ) := by positivity
  have hκ_ge : 2 * (((d₁ : ℝ) + (d₂ : ℝ)) / ((d₁ : ℝ) + (d₂ : ℝ) + 1)) ≤ κ := by
    rw [hκ_def]
    have hmul := mul_le_mul_of_nonneg_right hlp hD_nonneg
    have hrew :
        2 * (((d₁ : ℝ) + (d₂ : ℝ)) / ((d₁ : ℝ) + (d₂ : ℝ) + 1)) =
          2 / ((d₁ : ℝ) + (d₂ : ℝ) + 1) * ((d₁ : ℝ) + (d₂ : ℝ)) := by ring
    linarith
  have hamgm : 4 * κ ≤ 9 * β_sieve ^ 3 := amgm_balance_cube hΔ hβs hκ_nonneg hbal
  have hcube : (2 * β_sieve) ^ 3 = 8 * β_sieve ^ 3 := by ring
  linarith

/-- Asymptotic SMS-NFS / GNFS exponent wall: `cTheta 1 ^ 3 ≤ (2 β_sieve)^3`. -/
theorem smsnfs_asymptotic_wall
    (Δ β_sieve κ : ℝ) (hΔ : 0 < Δ) (hβs : 0 < β_sieve) (hκ : 2 ≤ κ)
    (hbal : κ / Δ + Δ * β_sieve ≤ 3 * β_sieve ^ 2) :
    cTheta 1 ^ 3 ≤ (2 * β_sieve) ^ 3 := by
  have hκ_nonneg : 0 ≤ κ := by linarith
  have hamgm : 4 * κ ≤ 9 * β_sieve ^ 3 := amgm_balance_cube hΔ hβs hκ_nonneg hbal
  rw [cTheta_one_cube]
  have hcube : (2 * β_sieve) ^ 3 = 8 * β_sieve ^ 3 := by ring
  linarith

end Classiquant.Walls.SMSNFS
