import «0_Prelude»
import «1_RSA_Axioms»
import «2_RSA_Heuristics»
import Mathlib.Analysis.SpecialFunctions.Pow.Real
import Mathlib.Tactic

/-!
# RSA-2048 Dickman/Prime-Counting Bounds & Concrete ASIC Floors (`«3_RSA».RSA2048Floor`)

1. **100% Heuristic-Free Dickman & Factor-Base Bounds (`rsa2048_dickman_and_factor_base_bounds`):**
   Uses Alladi / Hildebrand–Tenenbaum convexity (`AXIOM_dickmanCost_convex`),
   Marsaglia–Zaman–Marsaglia certified `ρ(u)` values (`AXIOM_dickmanCost_certified_values`),
   Dickman positivity (`AXIOM_dickmanRho_pos`), and Rosser–Schoenfeld prime-counting bounds
   (`AXIOM_rosser_schoenfeld_primeCounting`) to certify:
   - midpoint secant upper bounds `dickmanCost (13/2) ≤ 17882/1000` (`u_r ≈ 6.5`) and
     `dickmanCost (17/2) ≤ 27381/1000` (`u_a ≈ 8.5`), with combined smoothness cost
     `dickmanCost (13/2) + dickmanCost (17/2) ≤ 45263/1000` (`45.263` bits), and
   - explicit prime-counting enclosure on the `B = 2^46` factor base.
2. **Flagged Heuristic Concrete ASIC Floors (`rsa2048_ideal_asic_floor`, `rsa2048_honestQ_asic_floor`):**
   Derived strictly from `HEURISTIC_rsa2048_gnfs_smoothness_and_sge` in `2_RSA_Heuristics`:
   - Ideal special-`q` ASIC floor: `idealTotalBitOps ≤ 2 ^ 98.0`.
   - Honest-`q` (`q_penalty ≤ 1.65`) ASIC floor: `honestQTotalBitOps ≤ 2 ^ 98.7`.
-/

namespace Classiquant.RSA.RSA2048Floor

open Classiquant.Prelude
open Classiquant.RSA.Axioms
open Classiquant.RSA.Heuristics

/-! ### 1. Heuristic-Free Dickman Convexity & Rosser–Schoenfeld Factor-Base Bounds -/

/-- **Unconditional Dickman secant & Rosser–Schoenfeld factor-base bounds for `RSA-2048` GNFS**
(zero `HEURISTIC_*` dependencies):
1. `0 < AXIOM_dickmanRho u` for all `u ≥ 0`, and `11459 / 1000 ≤ dickmanCost 5`.
2. By convexity of `dickmanCost = -log₂ ρ` on `[1, ∞)`, at the rational/algebraic `RSA-2048`
   aspect ratios `u_r = 13/2` and `u_a = 17/2`:
   `dickmanCost (13/2) ≤ 17882 / 1000`, `dickmanCost (17/2) ≤ 27381 / 1000`, and
   `dickmanCost (13/2) + dickmanCost (17/2) ≤ 45263 / 1000`.
3. For the `2^46` factor-base bound, `(2^46 : ℝ) / ln(2^46) < π(2^46) < 1.25506 * 2^46 / ln(2^46)`. -/
theorem rsa2048_dickman_and_factor_base_bounds :
    (∀ u : ℝ, 0 ≤ u → 0 < AXIOM_dickmanRho u) ∧
    (11459 : ℝ) / 1000 ≤ dickmanCost 5 ∧
    dickmanCost ((13 : ℝ) / 2) ≤ (17882 : ℝ) / 1000 ∧
    dickmanCost ((17 : ℝ) / 2) ≤ (27381 : ℝ) / 1000 ∧
    dickmanCost ((13 : ℝ) / 2) + dickmanCost ((17 : ℝ) / 2) ≤ (45263 : ℝ) / 1000 ∧
    ((2 ^ 46 : ℕ) : ℝ) / Real.log ((2 ^ 46 : ℕ) : ℝ) < (Nat.primeCounting (2 ^ 46) : ℝ) ∧
    (Nat.primeCounting (2 ^ 46) : ℝ) <
      ((125506 : ℝ) / 100000) * (((2 ^ 46 : ℕ) : ℝ) / Real.log ((2 ^ 46 : ℕ) : ℝ)) := by
  obtain ⟨h5, h6, h7, h8, h9⟩ := AXIOM_dickmanCost_certified_values
  have h5_lo : (11459 : ℝ) / 1000 ≤ dickmanCost 5 := by
    linarith [(abs_le.mp h5).1]
  have h6_hi : dickmanCost 6 ≤ (15637 : ℝ) / 1000 := by
    linarith [(abs_le.mp h6).2]
  have h7_hi : dickmanCost 7 ≤ (20127 : ℝ) / 1000 := by
    linarith [(abs_le.mp h7).2]
  have h8_hi : dickmanCost 8 ≤ (24885 : ℝ) / 1000 := by
    linarith [(abs_le.mp h8).2]
  have h9_hi : dickmanCost 9 ≤ (29876 : ℝ) / 1000 := by
    linarith [(abs_le.mp h9).2]
  have hconv65 : dickmanCost ((13 : ℝ) / 2) ≤ (17882 : ℝ) / 1000 := by
    have hc := AXIOM_dickmanCost_convex 6 7 ((1 : ℝ) / 2)
      (by norm_num) (by norm_num) (by norm_num) (by norm_num)
    have hmid : (1 - (1 : ℝ) / 2) * 6 + ((1 : ℝ) / 2) * 7 = (13 : ℝ) / 2 := by norm_num
    rw [hmid] at hc
    linarith
  have hconv85 : dickmanCost ((17 : ℝ) / 2) ≤ (27381 : ℝ) / 1000 := by
    have hc := AXIOM_dickmanCost_convex 8 9 ((1 : ℝ) / 2)
      (by norm_num) (by norm_num) (by norm_num) (by norm_num)
    have hmid : (1 - (1 : ℝ) / 2) * 8 + ((1 : ℝ) / 2) * 9 = (17 : ℝ) / 2 := by norm_num
    rw [hmid] at hc
    linarith
  have hsum : dickmanCost ((13 : ℝ) / 2) + dickmanCost ((17 : ℝ) / 2) ≤ (45263 : ℝ) / 1000 := by
    linarith
  have hrs := AXIOM_rosser_schoenfeld_primeCounting (2 ^ 46) (by norm_num)
  exact ⟨AXIOM_dickmanRho_pos, h5_lo, hconv65, hconv85, hsum, hrs.1, hrs.2⟩

/-! ### 2. Calibrated Heuristic `RSA-2048` Dedicated-ASIC Floors -/

/-- The calibrated RSA-2048 GNFS heuristic/architectural model imported from `2_RSA_Heuristics`. -/
noncomputable def rsa2048Model : RSA2048GNFSModel :=
  HEURISTIC_rsa2048_gnfs_smoothness_and_sge

/-- Idealized total bit-operations for RSA-2048 GNFS (sieve + Block Wiedemann +
`lingen` + algebraic square root). -/
noncomputable def idealTotalBitOps : ℝ :=
  ((16 : ℝ) / 25) * rsa2048Model.c_cell * rsa2048Model.S_tot +
    rsa2048Model.c_bw * rsa2048Model.N_filt ^ 2 * rsa2048Model.w_row +
    rsa2048Model.T_lingen + rsa2048Model.T_sqrt

/-- Honest-`q` total bit-operations for RSA-2048 GNFS, accounting for the
special-`q` sieve penalty factor `rsa2048Model.q_penalty`. -/
noncomputable def honestQTotalBitOps : ℝ :=
  rsa2048Model.q_penalty * (((16 : ℝ) / 25) * rsa2048Model.c_cell * rsa2048Model.S_tot) +
    rsa2048Model.c_bw * rsa2048Model.N_filt ^ 2 * rsa2048Model.w_row +
    rsa2048Model.T_lingen + rsa2048Model.T_sqrt

private lemma two_pow_93_eq : (2 : ℝ) ^ (93 : ℕ) = (2 : ℝ) ^ (93 : ℝ) := by
  calc
    (2 : ℝ) ^ (93 : ℕ) = (2 : ℝ) ^ ((93 : ℕ) : ℝ) := (Real.rpow_natCast (2 : ℝ) 93).symm
    _ = (2 : ℝ) ^ (93 : ℝ) := by congr 1

private lemma rpow_23_div_4_ge_50 : (50 : ℝ) ≤ (2 : ℝ) ^ ((23 : ℝ) / 4) := by
  apply le_of_pow_le_pow_left₀ (n := 4) (by norm_num) (by positivity)
  have hrhs : ((2 : ℝ) ^ ((23 : ℝ) / 4)) ^ (4 : ℕ) = (2 : ℝ) ^ (23 : ℕ) := by
    calc
      ((2 : ℝ) ^ ((23 : ℝ) / 4)) ^ (4 : ℕ)
          = ((2 : ℝ) ^ ((23 : ℝ) / 4)) ^ ((4 : ℕ) : ℝ) := (Real.rpow_natCast _ _).symm
      _ = (2 : ℝ) ^ (((23 : ℝ) / 4) * ((4 : ℕ) : ℝ)) :=
          (Real.rpow_mul (by norm_num : (0 : ℝ) ≤ 2) _ _).symm
      _ = (2 : ℝ) ^ ((23 : ℕ) : ℝ) := by congr 1; norm_num
      _ = (2 : ℝ) ^ (23 : ℕ) := Real.rpow_natCast _ _
  rw [hrhs]
  norm_num

private lemma rpow_57_div_10_ge_49 : (49 : ℝ) ≤ (2 : ℝ) ^ ((57 : ℝ) / 10) := by
  apply le_of_pow_le_pow_left₀ (n := 10) (by norm_num) (by positivity)
  have hrhs : ((2 : ℝ) ^ ((57 : ℝ) / 10)) ^ (10 : ℕ) = (2 : ℝ) ^ (57 : ℕ) := by
    calc
      ((2 : ℝ) ^ ((57 : ℝ) / 10)) ^ (10 : ℕ)
          = ((2 : ℝ) ^ ((57 : ℝ) / 10)) ^ ((10 : ℕ) : ℝ) := (Real.rpow_natCast _ _).symm
      _ = (2 : ℝ) ^ (((57 : ℝ) / 10) * ((10 : ℕ) : ℝ)) :=
          (Real.rpow_mul (by norm_num : (0 : ℝ) ≤ 2) _ _).symm
      _ = (2 : ℝ) ^ ((57 : ℕ) : ℝ) := by congr 1; norm_num
      _ = (2 : ℝ) ^ (57 : ℕ) := Real.rpow_natCast _ _
  rw [hrhs]
  norm_num

private lemma sieve_term_le :
    ((16 : ℝ) / 25) * rsa2048Model.c_cell * rsa2048Model.S_tot ≤
      ((656 : ℝ) / 25) * (2 : ℝ) ^ (93 : ℝ) := by
  have h1 : ((16 : ℝ) / 25) * rsa2048Model.c_cell ≤ (656 : ℝ) / 25 := by
    linarith [rsa2048Model.hc_cell_le]
  have hS : rsa2048Model.S_tot ≤ (2 : ℝ) ^ (93 : ℝ) :=
    rsa2048Model.hS_tot_le.trans_eq two_pow_93_eq
  exact mul_le_mul h1 hS rsa2048Model.hS_tot_nonneg (by norm_num)

private lemma la_term_le :
    rsa2048Model.c_bw * rsa2048Model.N_filt ^ 2 * rsa2048Model.w_row ≤
      ((11 : ℝ) / 2) * (2 : ℝ) ^ (93 : ℝ) := by
  have hN2 : rsa2048Model.N_filt ^ 2 ≤ (2 : ℝ) ^ ((349 : ℝ) / 4) := by
    have h := sq_le_rpow_two_of_le rsa2048Model.hN_filt_nonneg rsa2048Model.hN_filt_le
    have hexp : 2 * ((349 : ℝ) / 8) = (349 : ℝ) / 4 := by norm_num
    rwa [hexp] at h
  have h1 :
      rsa2048Model.c_bw * rsa2048Model.N_filt ^ 2 ≤
        ((11 : ℝ) / 8) * (2 : ℝ) ^ ((349 : ℝ) / 4) :=
    mul_le_mul rsa2048Model.hc_bw_le hN2 (sq_nonneg rsa2048Model.N_filt) (by norm_num)
  have h2 :
      rsa2048Model.c_bw * rsa2048Model.N_filt ^ 2 * rsa2048Model.w_row ≤
        (((11 : ℝ) / 8) * (2 : ℝ) ^ ((349 : ℝ) / 4)) * 200 :=
    mul_le_mul h1 rsa2048Model.hw_row_le rsa2048Model.hw_row_nonneg (by positivity)
  have hsplit : (2 : ℝ) ^ (93 : ℝ) = (2 : ℝ) ^ ((23 : ℝ) / 4) * (2 : ℝ) ^ ((349 : ℝ) / 4) := by
    rw [← Real.rpow_add (by norm_num : (0 : ℝ) < 2)]
    congr 1
    norm_num
  calc
    rsa2048Model.c_bw * rsa2048Model.N_filt ^ 2 * rsa2048Model.w_row
        ≤ (((11 : ℝ) / 8) * (2 : ℝ) ^ ((349 : ℝ) / 4)) * 200 := h2
    _ = (50 : ℝ) * (((11 : ℝ) / 2) * (2 : ℝ) ^ ((349 : ℝ) / 4)) := by ring
    _ ≤ (2 : ℝ) ^ ((23 : ℝ) / 4) * (((11 : ℝ) / 2) * (2 : ℝ) ^ ((349 : ℝ) / 4)) :=
        mul_le_mul_of_nonneg_right rpow_23_div_4_ge_50 (by positivity)
    _ = ((11 : ℝ) / 2) * ((2 : ℝ) ^ ((23 : ℝ) / 4) * (2 : ℝ) ^ ((349 : ℝ) / 4)) := by ring
    _ = ((11 : ℝ) / 2) * (2 : ℝ) ^ (93 : ℝ) := by rw [← hsplit]

private lemma overhead_le :
    rsa2048Model.T_lingen + rsa2048Model.T_sqrt ≤ ((1 : ℝ) / 100) * (2 : ℝ) ^ (93 : ℝ) := by
  have hsplit : (2 : ℝ) ^ (93 : ℕ) = (2 : ℝ) ^ (13 : ℕ) * (2 : ℝ) ^ (80 : ℕ) := by
    rw [← pow_add]
  have h13 : (2 : ℝ) ^ (13 : ℕ) = 8192 := by norm_num
  have hpow80 : (0 : ℝ) ≤ (2 : ℝ) ^ (80 : ℕ) := by positivity
  calc
    rsa2048Model.T_lingen + rsa2048Model.T_sqrt
        ≤ (2 : ℝ) ^ (80 : ℕ) := rsa2048Model.hT_post_le
    _ ≤ ((8192 : ℝ) / 100) * (2 : ℝ) ^ (80 : ℕ) := by linarith
    _ = ((1 : ℝ) / 100) * ((2 : ℝ) ^ (13 : ℕ) * (2 : ℝ) ^ (80 : ℕ)) := by rw [h13]; ring
    _ = ((1 : ℝ) / 100) * (2 : ℝ) ^ (93 : ℕ) := by rw [← hsplit]
    _ = ((1 : ℝ) / 100) * (2 : ℝ) ^ (93 : ℝ) := by rw [two_pow_93_eq]

/-- Under `HEURISTIC_rsa2048_gnfs_smoothness_and_sge`, the idealized RSA-2048
GNFS ASIC bit-operation count is at most `2 ^ 98.0`. -/
theorem rsa2048_ideal_asic_floor :
    idealTotalBitOps ≤ (2 : ℝ) ^ (98.0 : ℝ) := by
  unfold idealTotalBitOps
  have hsieve := sieve_term_le
  have hla := la_term_le
  have hov := overhead_le
  have hpow93 : (0 : ℝ) ≤ (2 : ℝ) ^ (93 : ℝ) := by positivity
  have h32 : (32 : ℝ) = (2 : ℝ) ^ (5 : ℝ) := by
    calc
      (32 : ℝ) = (2 : ℝ) ^ (5 : ℕ) := by norm_num
      _ = (2 : ℝ) ^ ((5 : ℕ) : ℝ) := (Real.rpow_natCast _ _).symm
      _ = (2 : ℝ) ^ (5 : ℝ) := by congr 1
  have h98 : (2 : ℝ) ^ (5 : ℝ) * (2 : ℝ) ^ (93 : ℝ) = (2 : ℝ) ^ (98.0 : ℝ) := by
    rw [← Real.rpow_add (by norm_num : (0 : ℝ) < 2)]
    congr 1
    norm_num
  calc
    ((16 : ℝ) / 25) * rsa2048Model.c_cell * rsa2048Model.S_tot +
        rsa2048Model.c_bw * rsa2048Model.N_filt ^ 2 * rsa2048Model.w_row +
        rsa2048Model.T_lingen + rsa2048Model.T_sqrt
        ≤ (32 : ℝ) * (2 : ℝ) ^ (93 : ℝ) := by linarith
    _ = (2 : ℝ) ^ (5 : ℝ) * (2 : ℝ) ^ (93 : ℝ) := by rw [h32]
    _ = (2 : ℝ) ^ (98.0 : ℝ) := h98

/-- Under `HEURISTIC_rsa2048_gnfs_smoothness_and_sge`, the honest-`q` RSA-2048
GNFS ASIC bit-operation count is at most `2 ^ 98.7`. -/
theorem rsa2048_honestQ_asic_floor :
    honestQTotalBitOps ≤ (2 : ℝ) ^ (98.7 : ℝ) := by
  unfold honestQTotalBitOps
  have hsieve_nonneg : 0 ≤ ((16 : ℝ) / 25) * rsa2048Model.c_cell * rsa2048Model.S_tot :=
    mul_nonneg (mul_nonneg (by norm_num) rsa2048Model.hc_cell_nonneg) rsa2048Model.hS_tot_nonneg
  have hhonest :
      rsa2048Model.q_penalty * (((16 : ℝ) / 25) * rsa2048Model.c_cell * rsa2048Model.S_tot) ≤
        ((5412 : ℝ) / 125) * (2 : ℝ) ^ (93 : ℝ) := by
    calc
      rsa2048Model.q_penalty * (((16 : ℝ) / 25) * rsa2048Model.c_cell * rsa2048Model.S_tot)
          ≤ ((165 : ℝ) / 100) * (((656 : ℝ) / 25) * (2 : ℝ) ^ (93 : ℝ)) :=
            mul_le_mul rsa2048Model.hq_penalty_le sieve_term_le hsieve_nonneg (by norm_num)
      _ = ((5412 : ℝ) / 125) * (2 : ℝ) ^ (93 : ℝ) := by ring
  have hla := la_term_le
  have hov := overhead_le
  have hpow93 : (0 : ℝ) ≤ (2 : ℝ) ^ (93 : ℝ) := by positivity
  have h987 : (2 : ℝ) ^ ((57 : ℝ) / 10) * (2 : ℝ) ^ (93 : ℝ) = (2 : ℝ) ^ (98.7 : ℝ) := by
    rw [← Real.rpow_add (by norm_num : (0 : ℝ) < 2)]
    congr 1
    norm_num
  calc
    rsa2048Model.q_penalty * (((16 : ℝ) / 25) * rsa2048Model.c_cell * rsa2048Model.S_tot) +
        rsa2048Model.c_bw * rsa2048Model.N_filt ^ 2 * rsa2048Model.w_row +
        rsa2048Model.T_lingen + rsa2048Model.T_sqrt
        ≤ (49 : ℝ) * (2 : ℝ) ^ (93 : ℝ) := by linarith
    _ ≤ (2 : ℝ) ^ ((57 : ℝ) / 10) * (2 : ℝ) ^ (93 : ℝ) :=
        mul_le_mul_of_nonneg_right rpow_57_div_10_ge_49 hpow93
    _ = (2 : ℝ) ^ (98.7 : ℝ) := h987

end Classiquant.RSA.RSA2048Floor
