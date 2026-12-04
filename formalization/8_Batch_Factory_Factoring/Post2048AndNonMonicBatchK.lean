import «7_Factory_Heuristics»
import Mathlib.Analysis.SpecialFunctions.Pow.Real
import Mathlib.Tactic

/-!
# ClassiQuant Folder `6` — Post-2048 `RSA-3072..8192` ASIC Floors & Non-Monic `(1, d)` `Batch-K` Gains (Branch `98`)

This module derives the concrete Branch `98` dedicated-ASIC GNFS bit-operation floors and
non-monic `(1, d)` streaming `Batch-K` amortized gains from the component-level models in
`«7_Factory_Heuristics»`:
1. `RSA-3072` (`d = 8`): single-group ASIC cost `≤ 2^(1214/10)` (`2^121.4`).
2. `RSA-4096` (`d = 9`): single-group ASIC cost `≤ 2^(1373/10)` (`2^137.3`).
3. `RSA-6144` (`d = 10`): single-group ASIC cost `≤ 2^(1673/10)` (`2^167.3`).
4. `RSA-8192` (`d = 11`): single-group ASIC cost `≤ 2^(1901/10)` (`2^190.1`).
5. `RSA-6144` non-monic `(1, 8)` `Batch-K` (`K = 2^24`): amortized cost beats `2^(1673/10)` by
   `≥ 5.4` bits (`amortizedCost * 2^(54/10) ≤ 2^(1673/10)`).
6. `RSA-8192` non-monic `(1, 10)` `Batch-K` (`K = 2^26`): amortized cost beats `2^(1901/10)` by
   `≥ 7.4` bits (`amortizedCost * 2^(74/10) ≤ 2^(1901/10)`).

All `*_of_model` theorems are unconditional derivations over arbitrary instances of
`Post2048RSAASICModel` and `NonMonicBatchKModel` (zero `HEURISTIC_*` axioms). The `*_heuristic`
corollaries instantiate those theorems at `HEURISTIC_post2048_rsa_asic_floors` and
`HEURISTIC_nonmonic_batchk_gains`.
-/

namespace Classiquant.Factory.Post2048BatchK

open Classiquant.Factory.Heuristics

/-! ### Private Arithmetic Helpers -/

private lemma rpow_two_ge_of_pow_le {c : ℝ} {k n : ℕ}
    (hn : 0 < n) (h : c ^ n ≤ (2 : ℝ) ^ k) :
    c ≤ (2 : ℝ) ^ ((k : ℝ) / (n : ℝ)) := by
  have hpow : ((2 : ℝ) ^ ((k : ℝ) / (n : ℝ))) ^ n = (2 : ℝ) ^ k := by
    rw [← Real.rpow_natCast ((2 : ℝ) ^ ((k : ℝ) / (n : ℝ))) n,
      ← Real.rpow_mul (by norm_num : (0 : ℝ) ≤ 2),
      div_mul_cancel₀ (k : ℝ) (Nat.cast_ne_zero.mpr (Nat.ne_of_gt hn)),
      Real.rpow_natCast]
  exact le_of_pow_le_pow_left₀ (Nat.ne_of_gt hn)
    (Real.rpow_nonneg (by norm_num : (0 : ℝ) ≤ 2) _) (hpow.symm ▸ h)

private lemma rpow_two_le_mul_of_pow_le {e E f c : ℝ} {k n : ℕ}
    (hn : 0 < n) (hf : 0 ≤ f)
    (h1 : 1 ≤ f * c)
    (h2 : c ^ n ≤ (2 : ℝ) ^ k)
    (h3 : (k : ℝ) / (n : ℝ) ≤ E - e) :
    (2 : ℝ) ^ e ≤ f * (2 : ℝ) ^ E := by
  have hc : c ≤ (2 : ℝ) ^ ((k : ℝ) / (n : ℝ)) := rpow_two_ge_of_pow_le hn h2
  have hexp : (2 : ℝ) ^ ((k : ℝ) / (n : ℝ)) ≤ (2 : ℝ) ^ (E - e) :=
    Real.rpow_le_rpow_of_exponent_le (by norm_num : (1 : ℝ) ≤ 2) h3
  have hfc : (1 : ℝ) ≤ f * (2 : ℝ) ^ (E - e) :=
    h1.trans (mul_le_mul_of_nonneg_left (hc.trans hexp) hf)
  have hmul : (1 : ℝ) * (2 : ℝ) ^ e ≤ f * (2 : ℝ) ^ (E - e) * (2 : ℝ) ^ e :=
    mul_le_mul_of_nonneg_right hfc (Real.rpow_nonneg (by norm_num : (0 : ℝ) ≤ 2) e)
  rw [one_mul, mul_assoc, ← Real.rpow_add (by norm_num : (0 : ℝ) < 2), sub_add_cancel] at hmul
  exact hmul

private lemma mul_three_rpow_two_le {a b c ea eb ec : ℝ}
    (ha0 : 0 ≤ a) (hb0 : 0 ≤ b) (hc0 : 0 ≤ c)
    (ha : a ≤ (2 : ℝ) ^ ea) (hb : b ≤ (2 : ℝ) ^ eb) (hc : c ≤ (2 : ℝ) ^ ec) :
    a * b * c ≤ (2 : ℝ) ^ (ea + eb + ec) := by
  have h1 : a * b * c ≤ (2 : ℝ) ^ ea * (2 : ℝ) ^ eb * (2 : ℝ) ^ ec :=
    mul_le_mul (mul_le_mul ha hb hb0 (ha0.trans ha)) hc hc0
      (mul_nonneg (ha0.trans ha) (hb0.trans hb))
  calc
    a * b * c ≤ (2 : ℝ) ^ ea * (2 : ℝ) ^ eb * (2 : ℝ) ^ ec := h1
    _ = (2 : ℝ) ^ (ea + eb) * (2 : ℝ) ^ ec := by
      rw [← Real.rpow_add (by norm_num : (0 : ℝ) < 2)]
    _ = (2 : ℝ) ^ (ea + eb + ec) := by
      rw [← Real.rpow_add (by norm_num : (0 : ℝ) < 2)]

/-! ### Unconditional Model-Implied Post-2048 Single-Group ASIC Floors -/

/-- Any `Post2048RSAASICModel` satisfies the `RSA-3072` dedicated-ASIC floor `≤ 2^(1214/10)`. -/
theorem rsa3072_asic_floor_of_model (m : Post2048RSAASICModel) :
    m.rsa3072.totalCost ≤ (2 : ℝ) ^ ((1214 : ℝ) / 10) := by
  have hSieve0 :
      m.rsa3072.q_penalty * m.rsa3072.c_cell * m.rsa3072.S_tot ≤
        (2 : ℝ) ^ ((38 : ℝ) / 100 + (433 : ℝ) / 100 + (11598 : ℝ) / 100) :=
    mul_three_rpow_two_le m.rsa3072.hq_penalty_nonneg m.rsa3072.hc_cell_nonneg
      m.rsa3072.hS_tot_nonneg m.h3072_q_penalty m.h3072_c_cell m.h3072_S_tot
  have hSieve :
      m.rsa3072.q_penalty * m.rsa3072.c_cell * m.rsa3072.S_tot ≤
        ((65 : ℝ) / 100) * (2 : ℝ) ^ ((1214 : ℝ) / 10) :=
    hSieve0.trans (rpow_two_le_mul_of_pow_le (c := (31 : ℝ) / 20) (k := 2) (n := 3)
      (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num))
  have hLA :
      m.rsa3072.T_LA ≤ ((34 : ℝ) / 100) * (2 : ℝ) ^ ((1214 : ℝ) / 10) :=
    m.h3072_T_LA.trans (rpow_two_le_mul_of_pow_le (c := (3 : ℝ)) (k := 8) (n := 5)
      (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num))
  have hPost :
      m.rsa3072.T_post ≤ ((1 : ℝ) / 100) * (2 : ℝ) ^ ((1214 : ℝ) / 10) :=
    m.h3072_T_post.trans (rpow_two_le_mul_of_pow_le (c := (100 : ℝ)) (k := 7) (n := 1)
      (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num))
  unfold Post2048OperatingPoint.totalCost
  linarith

/-- Any `Post2048RSAASICModel` satisfies the `RSA-4096` dedicated-ASIC floor `≤ 2^(1373/10)`. -/
theorem rsa4096_asic_floor_of_model (m : Post2048RSAASICModel) :
    m.rsa4096.totalCost ≤ (2 : ℝ) ^ ((1373 : ℝ) / 10) := by
  have hSieve0 :
      m.rsa4096.q_penalty * m.rsa4096.c_cell * m.rsa4096.S_tot ≤
        (2 : ℝ) ^ ((40 : ℝ) / 100 + (441 : ℝ) / 100 + (13179 : ℝ) / 100) :=
    mul_three_rpow_two_le m.rsa4096.hq_penalty_nonneg m.rsa4096.hc_cell_nonneg
      m.rsa4096.hS_tot_nonneg m.h4096_q_penalty m.h4096_c_cell m.h4096_S_tot
  have hSieve :
      m.rsa4096.q_penalty * m.rsa4096.c_cell * m.rsa4096.S_tot ≤
        ((640 : ℝ) / 1000) * (2 : ℝ) ^ ((1373 : ℝ) / 10) :=
    hSieve0.trans (rpow_two_le_mul_of_pow_le (c := (11 : ℝ) / 7) (k := 2) (n := 3)
      (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num))
  have hLA :
      m.rsa4096.T_LA ≤ ((355 : ℝ) / 1000) * (2 : ℝ) ^ ((1373 : ℝ) / 10) :=
    m.h4096_T_LA.trans (rpow_two_le_mul_of_pow_le (c := (31 : ℝ) / 11) (k := 3) (n := 2)
      (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num))
  have hPost :
      m.rsa4096.T_post ≤ ((5 : ℝ) / 1000) * (2 : ℝ) ^ ((1373 : ℝ) / 10) :=
    m.h4096_T_post.trans (rpow_two_le_mul_of_pow_le (c := (200 : ℝ)) (k := 8) (n := 1)
      (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num))
  unfold Post2048OperatingPoint.totalCost
  linarith

/-- Any `Post2048RSAASICModel` satisfies the `RSA-6144` dedicated-ASIC floor `≤ 2^(1673/10)`. -/
theorem rsa6144_asic_floor_of_model (m : Post2048RSAASICModel) :
    m.rsa6144.totalCost ≤ (2 : ℝ) ^ ((1673 : ℝ) / 10) := by
  have hSieve0 :
      m.rsa6144.q_penalty * m.rsa6144.c_cell * m.rsa6144.S_tot ≤
        (2 : ℝ) ^ ((40 : ℝ) / 100 + (453 : ℝ) / 100 + (16167 : ℝ) / 100) :=
    mul_three_rpow_two_le m.rsa6144.hq_penalty_nonneg m.rsa6144.hc_cell_nonneg
      m.rsa6144.hS_tot_nonneg m.h6144_q_penalty m.h6144_c_cell m.h6144_S_tot
  have hSieve :
      m.rsa6144.q_penalty * m.rsa6144.c_cell * m.rsa6144.S_tot ≤
        ((640 : ℝ) / 1000) * (2 : ℝ) ^ ((1673 : ℝ) / 10) :=
    hSieve0.trans (rpow_two_le_mul_of_pow_le (c := (11 : ℝ) / 7) (k := 2) (n := 3)
      (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num))
  have hLA :
      m.rsa6144.T_LA ≤ ((355 : ℝ) / 1000) * (2 : ℝ) ^ ((1673 : ℝ) / 10) :=
    m.h6144_T_LA.trans (rpow_two_le_mul_of_pow_le (c := (31 : ℝ) / 11) (k := 3) (n := 2)
      (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num))
  have hPost :
      m.rsa6144.T_post ≤ ((5 : ℝ) / 1000) * (2 : ℝ) ^ ((1673 : ℝ) / 10) :=
    m.h6144_T_post.trans (rpow_two_le_mul_of_pow_le (c := (200 : ℝ)) (k := 8) (n := 1)
      (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num))
  unfold Post2048OperatingPoint.totalCost
  linarith

/-- Any `Post2048RSAASICModel` satisfies the `RSA-8192` dedicated-ASIC floor `≤ 2^(1901/10)`. -/
theorem rsa8192_asic_floor_of_model (m : Post2048RSAASICModel) :
    m.rsa8192.totalCost ≤ (2 : ℝ) ^ ((1901 : ℝ) / 10) := by
  have hSieve0 :
      m.rsa8192.q_penalty * m.rsa8192.c_cell * m.rsa8192.S_tot ≤
        (2 : ℝ) ^ ((35 : ℝ) / 100 + (463 : ℝ) / 100 + (18425 : ℝ) / 100) :=
    mul_three_rpow_two_le m.rsa8192.hq_penalty_nonneg m.rsa8192.hc_cell_nonneg
      m.rsa8192.hS_tot_nonneg m.h8192_q_penalty m.h8192_c_cell m.h8192_S_tot
  have hSieve :
      m.rsa8192.q_penalty * m.rsa8192.c_cell * m.rsa8192.S_tot ≤
        ((17 : ℝ) / 31) * (2 : ℝ) ^ ((1901 : ℝ) / 10) :=
    hSieve0.trans (rpow_two_le_mul_of_pow_le (c := (31 : ℝ) / 17) (k := 20) (n := 23)
      (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num))
  have hLA :
      m.rsa8192.T_LA ≤ ((23 : ℝ) / 51) * (2 : ℝ) ^ ((1901 : ℝ) / 10) :=
    m.h8192_T_LA.trans (rpow_two_le_mul_of_pow_le (c := (51 : ℝ) / 23) (k := 23) (n := 20)
      (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num))
  have hPost :
      m.rsa8192.T_post ≤ ((1 : ℝ) / 1581) * (2 : ℝ) ^ ((1901 : ℝ) / 10) :=
    m.h8192_T_post.trans (rpow_two_le_mul_of_pow_le (c := (1581 : ℝ)) (k := 11) (n := 1)
      (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num))
  unfold Post2048OperatingPoint.totalCost
  linarith

/-! ### Unconditional Model-Implied Non-Monic `(1, d)` `Batch-K` Gains -/

/-- Any `NonMonicBatchKModel` achieves `RSA-6144` amortized cost `≤ 2^(1619/10)`. -/
theorem batch6144_amortized_floor_of_model (m : NonMonicBatchKModel) :
    m.batch6144.amortizedCost ≤ (2 : ℝ) ^ ((1619 : ℝ) / 10) := by
  have hSieve :
      m.batch6144.c_0 * m.batch6144.S_tot / m.batch6144.K ≤
        ((315 : ℝ) / 1000) * (2 : ℝ) ^ ((1619 : ℝ) / 10) :=
    m.h6144_sieve_amort.trans (rpow_two_le_mul_of_pow_le (c := (200 : ℝ) / 63) (k := 5) (n := 3)
      (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num))
  have hCand :
      m.batch6144.c_cand * m.batch6144.S_surv0 ≤
        ((315 : ℝ) / 1000) * (2 : ℝ) ^ ((1619 : ℝ) / 10) :=
    m.h6144_cand.trans (rpow_two_le_mul_of_pow_le (c := (200 : ℝ) / 63) (k := 5) (n := 3)
      (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num))
  have hLA :
      m.batch6144.T_LA ≤ ((370 : ℝ) / 1000) * (2 : ℝ) ^ ((1619 : ℝ) / 10) :=
    m.h6144_la.trans (rpow_two_le_mul_of_pow_le (c := (19 : ℝ) / 7) (k := 13) (n := 9)
      (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num))
  unfold NonMonicBatchKOperatingPoint.amortizedCost
  linarith

/-- Any `NonMonicBatchKModel` beats the `RSA-6144` single-group ASIC floor `2^(1673/10)` by at
least `5.4` bits (`2^(54/10)`). -/
theorem batch6144_nonmonic_gain_of_model (m : NonMonicBatchKModel) :
    m.batch6144.amortizedCost * (2 : ℝ) ^ ((54 : ℝ) / 10) ≤ (2 : ℝ) ^ ((1673 : ℝ) / 10) := by
  calc
    m.batch6144.amortizedCost * (2 : ℝ) ^ ((54 : ℝ) / 10)
        ≤ (2 : ℝ) ^ ((1619 : ℝ) / 10) * (2 : ℝ) ^ ((54 : ℝ) / 10) :=
      mul_le_mul_of_nonneg_right (batch6144_amortized_floor_of_model m)
        (Real.rpow_nonneg (by norm_num : (0 : ℝ) ≤ 2) _)
    _ = (2 : ℝ) ^ ((1619 : ℝ) / 10 + (54 : ℝ) / 10) :=
      (Real.rpow_add (by norm_num : (0 : ℝ) < 2) _ _).symm
    _ = (2 : ℝ) ^ ((1673 : ℝ) / 10) := by
      congr 1
      norm_num

/-- Any `NonMonicBatchKModel` achieves `RSA-8192` amortized cost `≤ 2^(1827/10)`. -/
theorem batch8192_amortized_floor_of_model (m : NonMonicBatchKModel) :
    m.batch8192.amortizedCost ≤ (2 : ℝ) ^ ((1827 : ℝ) / 10) := by
  have hSieve :
      m.batch8192.c_0 * m.batch8192.S_tot / m.batch8192.K ≤
        ((25 : ℝ) / 100) * (2 : ℝ) ^ ((1827 : ℝ) / 10) :=
    m.h8192_sieve_amort.trans (rpow_two_le_mul_of_pow_le (c := (4 : ℝ)) (k := 2) (n := 1)
      (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num))
  have hCand :
      m.batch8192.c_cand * m.batch8192.S_surv0 ≤
        ((32 : ℝ) / 100) * (2 : ℝ) ^ ((1827 : ℝ) / 10) :=
    m.h8192_cand.trans (rpow_two_le_mul_of_pow_le (c := (19 : ℝ) / 6) (k := 5) (n := 3)
      (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num))
  have hLA :
      m.batch8192.T_LA ≤ ((43 : ℝ) / 100) * (2 : ℝ) ^ ((1827 : ℝ) / 10) :=
    m.h8192_la.trans (rpow_two_le_mul_of_pow_le (c := (7 : ℝ) / 3) (k := 5) (n := 4)
      (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num))
  unfold NonMonicBatchKOperatingPoint.amortizedCost
  linarith

/-- Any `NonMonicBatchKModel` beats the `RSA-8192` single-group ASIC floor `2^(1901/10)` by at
least `7.4` bits (`2^(74/10)`). -/
theorem batch8192_nonmonic_gain_of_model (m : NonMonicBatchKModel) :
    m.batch8192.amortizedCost * (2 : ℝ) ^ ((74 : ℝ) / 10) ≤ (2 : ℝ) ^ ((1901 : ℝ) / 10) := by
  calc
    m.batch8192.amortizedCost * (2 : ℝ) ^ ((74 : ℝ) / 10)
        ≤ (2 : ℝ) ^ ((1827 : ℝ) / 10) * (2 : ℝ) ^ ((74 : ℝ) / 10) :=
      mul_le_mul_of_nonneg_right (batch8192_amortized_floor_of_model m)
        (Real.rpow_nonneg (by norm_num : (0 : ℝ) ≤ 2) _)
    _ = (2 : ℝ) ^ ((1827 : ℝ) / 10 + (74 : ℝ) / 10) :=
      (Real.rpow_add (by norm_num : (0 : ℝ) < 2) _ _).symm
    _ = (2 : ℝ) ^ ((1901 : ℝ) / 10) := by
      congr 1
      norm_num

/-! ### Heuristic-Instantiated Concrete Post-2048 Floors & `Batch-K` Gains -/

/-- Dedicated-ASIC `RSA-3072` floor (`≤ 2^(1214/10)`), conditional on
`HEURISTIC_post2048_rsa_asic_floors`. -/
theorem rsa3072_asic_floor_heuristic :
    HEURISTIC_post2048_rsa_asic_floors.rsa3072.totalCost ≤ (2 : ℝ) ^ ((1214 : ℝ) / 10) :=
  rsa3072_asic_floor_of_model HEURISTIC_post2048_rsa_asic_floors

/-- Dedicated-ASIC `RSA-4096` floor (`≤ 2^(1373/10)`), conditional on
`HEURISTIC_post2048_rsa_asic_floors`. -/
theorem rsa4096_asic_floor_heuristic :
    HEURISTIC_post2048_rsa_asic_floors.rsa4096.totalCost ≤ (2 : ℝ) ^ ((1373 : ℝ) / 10) :=
  rsa4096_asic_floor_of_model HEURISTIC_post2048_rsa_asic_floors

/-- Dedicated-ASIC `RSA-6144` floor (`≤ 2^(1673/10)`), conditional on
`HEURISTIC_post2048_rsa_asic_floors`. -/
theorem rsa6144_asic_floor_heuristic :
    HEURISTIC_post2048_rsa_asic_floors.rsa6144.totalCost ≤ (2 : ℝ) ^ ((1673 : ℝ) / 10) :=
  rsa6144_asic_floor_of_model HEURISTIC_post2048_rsa_asic_floors

/-- Dedicated-ASIC `RSA-8192` floor (`≤ 2^(1901/10)`), conditional on
`HEURISTIC_post2048_rsa_asic_floors`. -/
theorem rsa8192_asic_floor_heuristic :
    HEURISTIC_post2048_rsa_asic_floors.rsa8192.totalCost ≤ (2 : ℝ) ^ ((1901 : ℝ) / 10) :=
  rsa8192_asic_floor_of_model HEURISTIC_post2048_rsa_asic_floors

/-- Non-monic `(1, 8)` streaming `Batch-K` (`K = 2^24`) at `RSA-6144` beats `2^(1673/10)` by at
least `5.4` bits, conditional on `HEURISTIC_nonmonic_batchk_gains`. -/
theorem batch6144_nonmonic_gain_heuristic :
    HEURISTIC_nonmonic_batchk_gains.batch6144.amortizedCost * (2 : ℝ) ^ ((54 : ℝ) / 10) ≤
      (2 : ℝ) ^ ((1673 : ℝ) / 10) :=
  batch6144_nonmonic_gain_of_model HEURISTIC_nonmonic_batchk_gains

/-- Non-monic `(1, 10)` streaming `Batch-K` (`K = 2^26`) at `RSA-8192` beats `2^(1901/10)` by at
least `7.4` bits, conditional on `HEURISTIC_nonmonic_batchk_gains`. -/
theorem batch8192_nonmonic_gain_heuristic :
    HEURISTIC_nonmonic_batchk_gains.batch8192.amortizedCost * (2 : ℝ) ^ ((74 : ℝ) / 10) ≤
      (2 : ℝ) ^ ((1901 : ℝ) / 10) :=
  batch8192_nonmonic_gain_of_model HEURISTIC_nonmonic_batchk_gains

/-- Combined Branch `98` summary: post-2048 `RSA-3072/4096/6144/8192` dedicated-ASIC floors and
non-monic `(1, d)` `Batch-K` gains at `RSA-6144` and `RSA-8192`. -/
theorem post2048_and_nonmonic_batchk_heuristic :
    HEURISTIC_post2048_rsa_asic_floors.rsa3072.totalCost ≤ (2 : ℝ) ^ ((1214 : ℝ) / 10) ∧
    HEURISTIC_post2048_rsa_asic_floors.rsa4096.totalCost ≤ (2 : ℝ) ^ ((1373 : ℝ) / 10) ∧
    HEURISTIC_post2048_rsa_asic_floors.rsa6144.totalCost ≤ (2 : ℝ) ^ ((1673 : ℝ) / 10) ∧
    HEURISTIC_post2048_rsa_asic_floors.rsa8192.totalCost ≤ (2 : ℝ) ^ ((1901 : ℝ) / 10) ∧
    HEURISTIC_nonmonic_batchk_gains.batch6144.amortizedCost * (2 : ℝ) ^ ((54 : ℝ) / 10) ≤
      (2 : ℝ) ^ ((1673 : ℝ) / 10) ∧
    HEURISTIC_nonmonic_batchk_gains.batch8192.amortizedCost * (2 : ℝ) ^ ((74 : ℝ) / 10) ≤
      (2 : ℝ) ^ ((1901 : ℝ) / 10) :=
  ⟨rsa3072_asic_floor_heuristic,
   rsa4096_asic_floor_heuristic,
   rsa6144_asic_floor_heuristic,
   rsa8192_asic_floor_heuristic,
   batch6144_nonmonic_gain_heuristic,
   batch8192_nonmonic_gain_heuristic⟩

end Classiquant.Factory.Post2048BatchK
