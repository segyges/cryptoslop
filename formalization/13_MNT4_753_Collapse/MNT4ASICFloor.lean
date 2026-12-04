import «12_MNT4_Heuristics»
import Mathlib.Analysis.SpecialFunctions.Pow.Real
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Positivity

/-!
# `MNT4-753` Calibrated ASIC Floor and Collapse vs. Legacy `MNT6-753` Baseline

This file derives the concrete calibrated `MNT4-753` `(κ, η, t) = (4, 1, 2)` polar-`C₄` ASIC
bit-operation upper bounds (`≤ 2^114.43` under `L₁`-mean calibration and `≤ 2^113.86` under
Jensen geometric-mean calibration) and the resulting asymmetric collapse factors (`≥ 2^24.67`
and `≥ 2^25.24`) against the legacy Branch `58` `MNT6-753` (`a_Gal = 3`) baseline (`≥ 2^139.1`),
from the explicitly flagged Folder `10` heuristic models in `10_MNT4_Heuristics`.
-/

namespace Classiquant.MNT4.ASICFloor

noncomputable def mnt4Model : Classiquant.MNT4.Heuristics.MNT4753TNFSModel :=
  Classiquant.MNT4.Heuristics.HEURISTIC_mnt4_753_tnfs_smoothness_and_sge

noncomputable def mnt6Model : Classiquant.MNT4.Heuristics.MNT6753TNFSModel :=
  Classiquant.MNT4.Heuristics.HEURISTIC_mnt6_753_tnfs_smoothness_and_sge

noncomputable def mnt4_753_l1_asic_total : ℝ :=
  mnt4Model.S_tot * mnt4Model.c_tot_asic +
  mnt4Model.N_filt ^ 2 * (mnt4Model.c_bw * mnt4Model.w_eff + mnt4Model.bw_overhead) * mnt4Model.B_add +
  mnt4Model.T_lingen +
  mnt4Model.T_online

noncomputable def mnt4_753_ideal_asic_total : ℝ :=
  mnt4Model.S_tot_geom * mnt4Model.c_tot_asic +
  mnt4Model.N_filt_geom ^ 2 * (mnt4Model.c_bw * mnt4Model.w_eff + mnt4Model.bw_overhead) * mnt4Model.B_add +
  mnt4Model.T_lingen +
  mnt4Model.T_online

private lemma sq_le_sq_of_le {u v : ℝ} (hu : 0 ≤ u) (huv : u ≤ v) : u ^ 2 ≤ v ^ 2 := by
  rw [sq, sq]
  exact mul_le_mul huv huv hu (le_trans hu huv)

private lemma rpow_two_ge_of_pow_le {a : ℝ} (ha : 0 ≤ a) {p q : ℕ} (hq : 0 < q)
    (h : a ^ q ≤ (2 : ℝ) ^ p) :
    a ≤ (2 : ℝ) ^ ((p : ℝ) / (q : ℝ)) := by
  have hq_pos : (0 : ℝ) < (q : ℝ) := Nat.cast_pos.mpr hq
  have hq_ne : (q : ℝ) ≠ 0 := ne_of_gt hq_pos
  have h1 : (a ^ q) ^ ((1 : ℝ) / (q : ℝ)) ≤ ((2 : ℝ) ^ p) ^ ((1 : ℝ) / (q : ℝ)) :=
    Real.rpow_le_rpow (pow_nonneg ha q) h (by positivity)
  have h_lhs : (a ^ q) ^ ((1 : ℝ) / (q : ℝ)) = a := by
    rw [← Real.rpow_natCast a q, ← Real.rpow_mul ha, mul_one_div_cancel hq_ne, Real.rpow_one]
  have h_rhs : ((2 : ℝ) ^ p) ^ ((1 : ℝ) / (q : ℝ)) = (2 : ℝ) ^ ((p : ℝ) / (q : ℝ)) := by
    rw [← Real.rpow_natCast (2 : ℝ) p, ← Real.rpow_mul (by norm_num : (0 : ℝ) ≤ 2), mul_one_div]
  rwa [h_lhs, h_rhs] at h1

private lemma pow_159_le_two_pow_67 : ((159 : ℝ) / 100) ^ 100 ≤ (2 : ℝ) ^ 67 := by
  let x : ℝ := (159 : ℝ) / 100
  have hx : 0 ≤ x := by norm_num [x]
  have h4 : x ^ 4 ≤ 63913 / 10000 := by norm_num [x]
  have h8 : x ^ 8 ≤ 408488 / 10000 := by
    calc x ^ 8 = (x ^ 4) ^ 2 := by rw [← pow_mul]
      _ ≤ (63913 / 10000 : ℝ) ^ 2 := sq_le_sq_of_le (pow_nonneg hx 4) h4
      _ ≤ 408488 / 10000 := by norm_num
  have h16 : x ^ 16 ≤ 166863 / 100 := by
    calc x ^ 16 = (x ^ 8) ^ 2 := by rw [← pow_mul]
      _ ≤ (408488 / 10000 : ℝ) ^ 2 := sq_le_sq_of_le (pow_nonneg hx 8) h8
      _ ≤ 166863 / 100 := by norm_num
  have h32 : x ^ 32 ≤ 2784327 := by
    calc x ^ 32 = (x ^ 16) ^ 2 := by rw [← pow_mul]
      _ ≤ (166863 / 100 : ℝ) ^ 2 := sq_le_sq_of_le (pow_nonneg hx 16) h16
      _ ≤ 2784327 := by norm_num
  have h64 : x ^ 64 ≤ 7752476843000 := by
    calc x ^ 64 = (x ^ 32) ^ 2 := by rw [← pow_mul]
      _ ≤ (2784327 : ℝ) ^ 2 := sq_le_sq_of_le (pow_nonneg hx 32) h32
      _ ≤ 7752476843000 := by norm_num
  have h64_32 : x ^ 64 * x ^ 32 ≤ 7752476843000 * 2784327 :=
    mul_le_mul h64 h32 (pow_nonneg hx 32) (by norm_num)
  calc x ^ 100 = x ^ 64 * x ^ 32 * x ^ 4 := by rw [← pow_add, ← pow_add]
    _ ≤ 7752476843000 * 2784327 * (63913 / 10000) :=
        mul_le_mul h64_32 h4 (pow_nonneg hx 4) (by norm_num)
    _ ≤ (2 : ℝ) ^ 67 := by norm_num

private lemma rpow_two_67_ge : (159 : ℝ) / 100 ≤ (2 : ℝ) ^ ((67 : ℝ) / 100) := by
  have h := rpow_two_ge_of_pow_le (by norm_num : (0 : ℝ) ≤ (159 : ℝ) / 100)
    (by decide : 0 < 100) pow_159_le_two_pow_67
  have hexp : ((67 : ℕ) : ℝ) / ((100 : ℕ) : ℝ) = (67 : ℝ) / 100 := by norm_num
  rwa [hexp] at h

private lemma pow_14535_le_two_pow_27 : ((14535 : ℝ) / 10000) ^ 50 ≤ (2 : ℝ) ^ 27 := by
  let y : ℝ := (14535 : ℝ) / 10000
  have hy : 0 ≤ y := by norm_num [y]
  have h2 : y ^ 2 ≤ 21127 / 10000 := by norm_num [y]
  have h4 : y ^ 4 ≤ 44636 / 10000 := by
    calc y ^ 4 = (y ^ 2) ^ 2 := by rw [← pow_mul]
      _ ≤ (21127 / 10000 : ℝ) ^ 2 := sq_le_sq_of_le (pow_nonneg hy 2) h2
      _ ≤ 44636 / 10000 := by norm_num
  have h8 : y ^ 8 ≤ 199238 / 10000 := by
    calc y ^ 8 = (y ^ 4) ^ 2 := by rw [← pow_mul]
      _ ≤ (44636 / 10000 : ℝ) ^ 2 := sq_le_sq_of_le (pow_nonneg hy 4) h4
      _ ≤ 199238 / 10000 := by norm_num
  have h16 : y ^ 16 ≤ 396958 / 1000 := by
    calc y ^ 16 = (y ^ 8) ^ 2 := by rw [← pow_mul]
      _ ≤ (199238 / 10000 : ℝ) ^ 2 := sq_le_sq_of_le (pow_nonneg hy 8) h8
      _ ≤ 396958 / 1000 := by norm_num
  have h32 : y ^ 32 ≤ 157576 := by
    calc y ^ 32 = (y ^ 16) ^ 2 := by rw [← pow_mul]
      _ ≤ (396958 / 1000 : ℝ) ^ 2 := sq_le_sq_of_le (pow_nonneg hy 16) h16
      _ ≤ 157576 := by norm_num
  have h32_16 : y ^ 32 * y ^ 16 ≤ 157576 * (396958 / 1000) :=
    mul_le_mul h32 h16 (pow_nonneg hy 16) (by norm_num)
  calc y ^ 50 = y ^ 32 * y ^ 16 * y ^ 2 := by rw [← pow_add, ← pow_add]
    _ ≤ 157576 * (396958 / 1000) * (21127 / 10000) :=
        mul_le_mul h32_16 h2 (pow_nonneg hy 2) (by norm_num)
    _ ≤ (2 : ℝ) ^ 27 := by norm_num

private lemma rpow_two_54_ge : (14535 : ℝ) / 10000 ≤ (2 : ℝ) ^ ((54 : ℝ) / 100) := by
  have h := rpow_two_ge_of_pow_le (by norm_num : (0 : ℝ) ≤ (14535 : ℝ) / 10000)
    (by decide : 0 < 50) pow_14535_le_two_pow_27
  have hexp : ((27 : ℕ) : ℝ) / ((50 : ℕ) : ℝ) = (54 : ℝ) / 100 := by norm_num
  rwa [hexp] at h

private lemma la_factor_nonneg :
    0 ≤ (mnt4Model.c_bw * mnt4Model.w_eff + mnt4Model.bw_overhead) * mnt4Model.B_add :=
  mul_nonneg
    (add_nonneg (mul_nonneg mnt4Model.hc_bw_nonneg mnt4Model.hw_eff_nonneg)
      mnt4Model.hbw_overhead_nonneg)
    mnt4Model.hB_add_nonneg

private lemma la_factor_le :
    (mnt4Model.c_bw * mnt4Model.w_eff + mnt4Model.bw_overhead) * mnt4Model.B_add ≤
      ((45323 : ℝ) / 100000) * (2 : ℝ) ^ ((1967 : ℝ) / 100) := by
  have hcw : mnt4Model.c_bw * mnt4Model.w_eff ≤ (33 : ℝ) / 16 * 220 :=
    mul_le_mul mnt4Model.hc_bw_le mnt4Model.hw_eff_le mnt4Model.hw_eff_nonneg (by norm_num)
  have hrow : mnt4Model.c_bw * mnt4Model.w_eff + mnt4Model.bw_overhead ≤
      (33 : ℝ) / 16 * 220 + 48 :=
    add_le_add hcw mnt4Model.hbw_overhead_le
  have hla : (mnt4Model.c_bw * mnt4Model.w_eff + mnt4Model.bw_overhead) * mnt4Model.B_add ≤
      ((33 : ℝ) / 16 * 220 + 48) * 753 :=
    mul_le_mul hrow mnt4Model.hB_add_le mnt4Model.hB_add_nonneg (by norm_num)
  have hpow : (2 : ℝ) ^ (19 : ℕ) * ((159 : ℝ) / 100) ≤ (2 : ℝ) ^ ((1967 : ℝ) / 100) := by
    rw [show (1967 : ℝ) / 100 = ((19 : ℕ) : ℝ) + (67 : ℝ) / 100 by norm_num,
        Real.rpow_add (by norm_num : (0 : ℝ) < 2), Real.rpow_natCast]
    exact mul_le_mul_of_nonneg_left rpow_two_67_ge (by positivity)
  calc (mnt4Model.c_bw * mnt4Model.w_eff + mnt4Model.bw_overhead) * mnt4Model.B_add
      ≤ ((33 : ℝ) / 16 * 220 + 48) * 753 := hla
    _ ≤ ((45323 : ℝ) / 100000) * ((2 : ℝ) ^ (19 : ℕ) * ((159 : ℝ) / 100)) := by norm_num
    _ ≤ ((45323 : ℝ) / 100000) * (2 : ℝ) ^ ((1967 : ℝ) / 100) :=
        mul_le_mul_of_nonneg_left hpow (by norm_num)

private lemma rpow_two_le_div_pow_mul {a b : ℝ} {k : ℕ} (h : a + (k : ℝ) ≤ b) :
    (2 : ℝ) ^ a ≤ ((1 : ℝ) / (2 : ℝ) ^ k) * (2 : ℝ) ^ b := by
  have h2k : (2 : ℝ) ^ k ≠ 0 := ne_of_gt (by positivity)
  have h1 : (2 : ℝ) ^ a = ((1 : ℝ) / (2 : ℝ) ^ k) * (2 : ℝ) ^ ((k : ℝ) + a) := by
    rw [Real.rpow_add (by norm_num : (0 : ℝ) < 2), Real.rpow_natCast,
        ← mul_assoc, one_div_mul_cancel h2k, one_mul]
  rw [h1]
  exact mul_le_mul_of_nonneg_left
    (Real.rpow_le_rpow_of_exponent_le (by norm_num) (by linarith)) (by positivity)

private lemma coeff_sum_le :
    1 + (45323 : ℝ) / 100000 + (1 : ℝ) / (2 : ℝ) ^ (17 : ℕ) + (1 : ℝ) / (2 : ℝ) ^ (57 : ℕ) ≤
      (14535 : ℝ) / 10000 := by
  norm_num

theorem mnt4_753_l1_asic_total_le :
    mnt4_753_l1_asic_total ≤ (2 : ℝ) ^ ((11443 : ℝ) / 100) := by
  unfold mnt4_753_l1_asic_total
  have h1 : mnt4Model.S_tot * mnt4Model.c_tot_asic ≤ (2 : ℝ) ^ ((11389 : ℝ) / 100) := by
    calc mnt4Model.S_tot * mnt4Model.c_tot_asic
        ≤ (2 : ℝ) ^ ((10744 : ℝ) / 100) * (2 : ℝ) ^ ((645 : ℝ) / 100) :=
          mul_le_mul mnt4Model.hS_tot_le mnt4Model.hc_tot_asic_le
            mnt4Model.hc_tot_asic_nonneg (by positivity)
      _ = (2 : ℝ) ^ ((11389 : ℝ) / 100) := by
          rw [← Real.rpow_add (by norm_num : (0 : ℝ) < 2)]
          norm_num
  have hN2 : mnt4Model.N_filt ^ 2 ≤ (2 : ℝ) ^ ((9422 : ℝ) / 100) := by
    rw [sq, show (9422 : ℝ) / 100 = (4711 : ℝ) / 100 + (4711 : ℝ) / 100 by norm_num,
        Real.rpow_add (by norm_num : (0 : ℝ) < 2)]
    exact mul_le_mul mnt4Model.hN_filt_le mnt4Model.hN_filt_le
      mnt4Model.hN_filt_nonneg (by positivity)
  have h2 :
      mnt4Model.N_filt ^ 2 * (mnt4Model.c_bw * mnt4Model.w_eff + mnt4Model.bw_overhead) *
          mnt4Model.B_add ≤
        ((45323 : ℝ) / 100000) * (2 : ℝ) ^ ((11389 : ℝ) / 100) := by
    rw [mul_assoc]
    calc mnt4Model.N_filt ^ 2 *
            ((mnt4Model.c_bw * mnt4Model.w_eff + mnt4Model.bw_overhead) * mnt4Model.B_add)
        ≤ (2 : ℝ) ^ ((9422 : ℝ) / 100) *
            (((45323 : ℝ) / 100000) * (2 : ℝ) ^ ((1967 : ℝ) / 100)) :=
          mul_le_mul hN2 la_factor_le la_factor_nonneg (by positivity)
      _ = ((45323 : ℝ) / 100000) *
            ((2 : ℝ) ^ ((9422 : ℝ) / 100) * (2 : ℝ) ^ ((1967 : ℝ) / 100)) := by
          rw [mul_left_comm]
      _ = ((45323 : ℝ) / 100000) * (2 : ℝ) ^ ((11389 : ℝ) / 100) := by
          rw [← Real.rpow_add (by norm_num : (0 : ℝ) < 2)]
          norm_num
  have h3 :
      mnt4Model.T_lingen ≤
        ((1 : ℝ) / (2 : ℝ) ^ (17 : ℕ)) * (2 : ℝ) ^ ((11389 : ℝ) / 100) :=
    le_trans mnt4Model.hT_lingen_le
      (rpow_two_le_div_pow_mul (k := 17) (by norm_num))
  have h4 :
      mnt4Model.T_online ≤
        ((1 : ℝ) / (2 : ℝ) ^ (57 : ℕ)) * (2 : ℝ) ^ ((11389 : ℝ) / 100) :=
    le_trans mnt4Model.hT_online_le
      (rpow_two_le_div_pow_mul (k := 57) (by norm_num))
  have hsum :
      mnt4Model.S_tot * mnt4Model.c_tot_asic +
          mnt4Model.N_filt ^ 2 * (mnt4Model.c_bw * mnt4Model.w_eff + mnt4Model.bw_overhead) *
            mnt4Model.B_add +
          mnt4Model.T_lingen +
          mnt4Model.T_online ≤
        (1 + (45323 : ℝ) / 100000 + (1 : ℝ) / (2 : ℝ) ^ (17 : ℕ) +
          (1 : ℝ) / (2 : ℝ) ^ (57 : ℕ)) * (2 : ℝ) ^ ((11389 : ℝ) / 100) := by
    linarith
  calc mnt4Model.S_tot * mnt4Model.c_tot_asic +
          mnt4Model.N_filt ^ 2 * (mnt4Model.c_bw * mnt4Model.w_eff + mnt4Model.bw_overhead) *
            mnt4Model.B_add +
          mnt4Model.T_lingen +
          mnt4Model.T_online
      ≤ (1 + (45323 : ℝ) / 100000 + (1 : ℝ) / (2 : ℝ) ^ (17 : ℕ) +
          (1 : ℝ) / (2 : ℝ) ^ (57 : ℕ)) * (2 : ℝ) ^ ((11389 : ℝ) / 100) := hsum
    _ ≤ ((14535 : ℝ) / 10000) * (2 : ℝ) ^ ((11389 : ℝ) / 100) :=
        mul_le_mul_of_nonneg_right coeff_sum_le (by positivity)
    _ ≤ (2 : ℝ) ^ ((54 : ℝ) / 100) * (2 : ℝ) ^ ((11389 : ℝ) / 100) :=
        mul_le_mul_of_nonneg_right rpow_two_54_ge (by positivity)
    _ = (2 : ℝ) ^ ((11443 : ℝ) / 100) := by
        rw [← Real.rpow_add (by norm_num : (0 : ℝ) < 2)]
        norm_num

theorem mnt4_753_ideal_asic_total_le :
    mnt4_753_ideal_asic_total ≤ (2 : ℝ) ^ ((11386 : ℝ) / 100) := by
  unfold mnt4_753_ideal_asic_total
  have h1 : mnt4Model.S_tot_geom * mnt4Model.c_tot_asic ≤ (2 : ℝ) ^ ((11332 : ℝ) / 100) := by
    calc mnt4Model.S_tot_geom * mnt4Model.c_tot_asic
        ≤ (2 : ℝ) ^ ((10687 : ℝ) / 100) * (2 : ℝ) ^ ((645 : ℝ) / 100) :=
          mul_le_mul mnt4Model.hS_tot_geom_le mnt4Model.hc_tot_asic_le
            mnt4Model.hc_tot_asic_nonneg (by positivity)
      _ = (2 : ℝ) ^ ((11332 : ℝ) / 100) := by
          rw [← Real.rpow_add (by norm_num : (0 : ℝ) < 2)]
          norm_num
  have hN2 : mnt4Model.N_filt_geom ^ 2 ≤ (2 : ℝ) ^ ((9365 : ℝ) / 100) := by
    rw [sq, show (9365 : ℝ) / 100 = (46825 : ℝ) / 1000 + (46825 : ℝ) / 1000 by norm_num,
        Real.rpow_add (by norm_num : (0 : ℝ) < 2)]
    exact mul_le_mul mnt4Model.hN_filt_geom_le mnt4Model.hN_filt_geom_le
      mnt4Model.hN_filt_geom_nonneg (by positivity)
  have h2 :
      mnt4Model.N_filt_geom ^ 2 * (mnt4Model.c_bw * mnt4Model.w_eff + mnt4Model.bw_overhead) *
          mnt4Model.B_add ≤
        ((45323 : ℝ) / 100000) * (2 : ℝ) ^ ((11332 : ℝ) / 100) := by
    rw [mul_assoc]
    calc mnt4Model.N_filt_geom ^ 2 *
            ((mnt4Model.c_bw * mnt4Model.w_eff + mnt4Model.bw_overhead) * mnt4Model.B_add)
        ≤ (2 : ℝ) ^ ((9365 : ℝ) / 100) *
            (((45323 : ℝ) / 100000) * (2 : ℝ) ^ ((1967 : ℝ) / 100)) :=
          mul_le_mul hN2 la_factor_le la_factor_nonneg (by positivity)
      _ = ((45323 : ℝ) / 100000) *
            ((2 : ℝ) ^ ((9365 : ℝ) / 100) * (2 : ℝ) ^ ((1967 : ℝ) / 100)) := by
          rw [mul_left_comm]
      _ = ((45323 : ℝ) / 100000) * (2 : ℝ) ^ ((11332 : ℝ) / 100) := by
          rw [← Real.rpow_add (by norm_num : (0 : ℝ) < 2)]
          norm_num
  have h3 :
      mnt4Model.T_lingen ≤
        ((1 : ℝ) / (2 : ℝ) ^ (17 : ℕ)) * (2 : ℝ) ^ ((11332 : ℝ) / 100) :=
    le_trans mnt4Model.hT_lingen_le
      (rpow_two_le_div_pow_mul (k := 17) (by norm_num))
  have h4 :
      mnt4Model.T_online ≤
        ((1 : ℝ) / (2 : ℝ) ^ (57 : ℕ)) * (2 : ℝ) ^ ((11332 : ℝ) / 100) :=
    le_trans mnt4Model.hT_online_le
      (rpow_two_le_div_pow_mul (k := 57) (by norm_num))
  have hsum :
      mnt4Model.S_tot_geom * mnt4Model.c_tot_asic +
          mnt4Model.N_filt_geom ^ 2 * (mnt4Model.c_bw * mnt4Model.w_eff + mnt4Model.bw_overhead) *
            mnt4Model.B_add +
          mnt4Model.T_lingen +
          mnt4Model.T_online ≤
        (1 + (45323 : ℝ) / 100000 + (1 : ℝ) / (2 : ℝ) ^ (17 : ℕ) +
          (1 : ℝ) / (2 : ℝ) ^ (57 : ℕ)) * (2 : ℝ) ^ ((11332 : ℝ) / 100) := by
    linarith
  calc mnt4Model.S_tot_geom * mnt4Model.c_tot_asic +
          mnt4Model.N_filt_geom ^ 2 * (mnt4Model.c_bw * mnt4Model.w_eff + mnt4Model.bw_overhead) *
            mnt4Model.B_add +
          mnt4Model.T_lingen +
          mnt4Model.T_online
      ≤ (1 + (45323 : ℝ) / 100000 + (1 : ℝ) / (2 : ℝ) ^ (17 : ℕ) +
          (1 : ℝ) / (2 : ℝ) ^ (57 : ℕ)) * (2 : ℝ) ^ ((11332 : ℝ) / 100) := hsum
    _ ≤ ((14535 : ℝ) / 10000) * (2 : ℝ) ^ ((11332 : ℝ) / 100) :=
        mul_le_mul_of_nonneg_right coeff_sum_le (by positivity)
    _ ≤ (2 : ℝ) ^ ((54 : ℝ) / 100) * (2 : ℝ) ^ ((11332 : ℝ) / 100) :=
        mul_le_mul_of_nonneg_right rpow_two_54_ge (by positivity)
    _ = (2 : ℝ) ^ ((11386 : ℝ) / 100) := by
        rw [← Real.rpow_add (by norm_num : (0 : ℝ) < 2)]
        norm_num

theorem mnt4_753_l1_collapse_vs_legacy_mnt6 :
    mnt4_753_l1_asic_total * (2 : ℝ) ^ ((2467 : ℝ) / 100) ≤ mnt6Model.T_legacy_baseline_gal3 := by
  calc mnt4_753_l1_asic_total * (2 : ℝ) ^ ((2467 : ℝ) / 100)
      ≤ (2 : ℝ) ^ ((11443 : ℝ) / 100) * (2 : ℝ) ^ ((2467 : ℝ) / 100) :=
        mul_le_mul_of_nonneg_right mnt4_753_l1_asic_total_le (by positivity)
    _ = (2 : ℝ) ^ ((1391 : ℝ) / 10) := by
        rw [← Real.rpow_add (by norm_num : (0 : ℝ) < 2)]
        norm_num
    _ ≤ mnt6Model.T_legacy_baseline_gal3 := mnt6Model.hT_legacy_gal3_ge

theorem mnt4_753_ideal_collapse_vs_legacy_mnt6 :
    mnt4_753_ideal_asic_total * (2 : ℝ) ^ ((2524 : ℝ) / 100) ≤ mnt6Model.T_legacy_baseline_gal3 := by
  calc mnt4_753_ideal_asic_total * (2 : ℝ) ^ ((2524 : ℝ) / 100)
      ≤ (2 : ℝ) ^ ((11386 : ℝ) / 100) * (2 : ℝ) ^ ((2524 : ℝ) / 100) :=
        mul_le_mul_of_nonneg_right mnt4_753_ideal_asic_total_le (by positivity)
    _ = (2 : ℝ) ^ ((1391 : ℝ) / 10) := by
        rw [← Real.rpow_add (by norm_num : (0 : ℝ) < 2)]
        norm_num
    _ ≤ mnt6Model.T_legacy_baseline_gal3 := mnt6Model.hT_legacy_gal3_ge

end Classiquant.MNT4.ASICFloor
