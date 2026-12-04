import «0_Prelude»
import «15_DLP_Floors_Heuristics»
import Mathlib.Analysis.SpecialFunctions.Pow.Real
import Mathlib.Tactic

/-!
# ClassiQuant Folder `16` — Concrete Dedicated-ASIC DLP Floors (`DSA-2048`, `MODP-2048`, `BN254`)

This module derives the three single-key (`K = 1`, zero-setup) dedicated-ASIC bit-operation floors
from Branches `66`, `69`, `71`, and `94`:
1. `DSA-2048`: `≤ 2^(997/10)` (`2^99.7`)
2. `MODP-2048`: `≤ 2^(1005/10)` (`2^100.5`)
3. `BN254`: `≤ 2^(1011/10)` (`2^101.1`)

All `*_of_model` theorems are unconditional derivations over arbitrary instances of the model
structures in `«15_DLP_Floors_Heuristics»` (zero `HEURISTIC_*` axioms). The `*_heuristic`
corollaries instantiate those theorems at the explicitly flagged `HEURISTIC_*` axioms from
Folder `15`.
-/

namespace Classiquant.DLPFloors

open Classiquant.Prelude
open Classiquant.DLPFloors.Heuristics

/-! ### Total Dedicated-ASIC Bit-Operation Cost Models -/

/-- Total dedicated-ASIC bit-operation cost for `DSA-2048` NFS-DL. -/
noncomputable def dsa2048_asic_total (m : DSA2048NFSModel) : ℝ :=
  (16 : ℝ) / 25 * m.S_tot * m.c_cell +
    m.c_bw * m.w_eff * m.B_add * m.N_filt ^ 2 +
    (m.T_poly + m.T_lingen + m.T_online)

/-- Total dedicated-ASIC bit-operation cost for `MODP-2048` NFS-DL. -/
noncomputable def modp2048_asic_total (m : MODP2048NFSModel) : ℝ :=
  (16 : ℝ) / 25 * m.S_tot * m.c_cell +
    m.c_bw * m.w_eff * m.B_add * m.N_filt ^ 2 +
    (m.T_poly + m.T_lingen + m.T_online)

/-- Total dedicated-ASIC bit-operation cost for `BN254` `SexTNFS`. -/
noncomputable def bn254_asic_total (m : BN254TNFSModel) : ℝ :=
  (9 : ℝ) / 10 * m.S_tot * m.c_cell +
    m.c_bw * m.w_eff * m.B_add * m.N_filt ^ 2 +
    (m.T_lingen + m.T_online)

/-! ### Unconditional Model-Implied ASIC Floor Theorems -/

/-- Any `DSA2048NFSModel` satisfies the `2^(997/10)` (`2^99.7`) bit-operation floor. -/
theorem dsa2048_asic_floor_of_model (m : DSA2048NFSModel) :
    dsa2048_asic_total m ≤ (2 : ℝ) ^ ((997 : ℝ) / 10) := by
  have hSieve_raw :
      (16 : ℝ) / 25 * m.S_tot * m.c_cell ≤
        ((616 : ℝ) / 25) * (2 : ℝ) ^ ((1893 : ℝ) / 20) := by
    calc
      (16 : ℝ) / 25 * m.S_tot * m.c_cell
          ≤ (16 : ℝ) / 25 * (2 : ℝ) ^ ((1893 : ℝ) / 20) * ((77 : ℝ) / 2) :=
        mul_le_mul₃ (by norm_num) m.hS_tot_nonneg m.hc_cell_nonneg
          le_rfl m.hS_tot_le m.hc_cell_le
      _ = ((616 : ℝ) / 25) * (2 : ℝ) ^ ((1893 : ℝ) / 20) := by ring
  have hSieve_pow :
      (2 : ℝ) ^ (5 : ℕ) * ((207 : ℝ) / 200) ≤
        (2 : ℝ) ^ ((997 : ℝ) / 10 - (1893 : ℝ) / 20) := by
    have h0 := rpow_two_add_div_ge (m := 5) (k := 1) (n := 20) (c := (207 : ℝ) / 200)
      (by norm_num) (by norm_num)
    have heq : ((5 : ℕ) : ℝ) + ((1 : ℕ) : ℝ) / ((20 : ℕ) : ℝ) =
        (997 : ℝ) / 10 - (1893 : ℝ) / 20 := by norm_num
    rw [heq] at h0
    exact h0
  have hSieve_coeff :
      (616 : ℝ) / 25 ≤
        ((75 : ℝ) / 100) * (2 : ℝ) ^ ((997 : ℝ) / 10 - (1893 : ℝ) / 20) := by
    calc
      (616 : ℝ) / 25 ≤ ((75 : ℝ) / 100) * ((2 : ℝ) ^ (5 : ℕ) * ((207 : ℝ) / 200)) := by
        norm_num
      _ ≤ ((75 : ℝ) / 100) * (2 : ℝ) ^ ((997 : ℝ) / 10 - (1893 : ℝ) / 20) :=
        mul_le_mul_of_nonneg_left hSieve_pow (by norm_num)
  have hSieve :
      (16 : ℝ) / 25 * m.S_tot * m.c_cell ≤
        ((75 : ℝ) / 100) * (2 : ℝ) ^ ((997 : ℝ) / 10) :=
    hSieve_raw.trans (mul_rpow_two_le_frac hSieve_coeff)
  have hNsq : m.N_filt ^ 2 ≤ (2 : ℝ) ^ ((1601 : ℝ) / 20) := by
    have h0 := sq_le_rpow_two_of_le m.hN_filt_nonneg m.hN_filt_le
    have heq : 2 * ((1601 : ℝ) / 40) = (1601 : ℝ) / 20 := by norm_num
    rw [heq] at h0
    exact h0
  have hLA_raw :
      m.c_bw * m.w_eff * m.B_add * m.N_filt ^ 2 ≤
        (190080 : ℝ) * (2 : ℝ) ^ ((1601 : ℝ) / 20) := by
    calc
      m.c_bw * m.w_eff * m.B_add * m.N_filt ^ 2
          ≤ ((33 : ℝ) / 16) * 360 * 256 * (2 : ℝ) ^ ((1601 : ℝ) / 20) :=
        mul_le_mul₄ m.hc_bw_nonneg m.hw_eff_nonneg m.hB_add_nonneg (sq_nonneg _)
          m.hc_bw_le m.hw_eff_le m.hB_add_le hNsq
      _ = (190080 : ℝ) * (2 : ℝ) ^ ((1601 : ℝ) / 20) := by ring
  have hLA_pow :
      (2 : ℝ) ^ (19 : ℕ) * ((39 : ℝ) / 25) ≤
        (2 : ℝ) ^ ((997 : ℝ) / 10 - (1601 : ℝ) / 20) := by
    have h0 := rpow_two_add_div_ge (m := 19) (k := 13) (n := 20) (c := (39 : ℝ) / 25)
      (by norm_num) (by norm_num)
    have heq : ((19 : ℕ) : ℝ) + ((13 : ℕ) : ℝ) / ((20 : ℕ) : ℝ) =
        (997 : ℝ) / 10 - (1601 : ℝ) / 20 := by norm_num
    rw [heq] at h0
    exact h0
  have hLA_coeff :
      (190080 : ℝ) ≤
        ((24 : ℝ) / 100) * (2 : ℝ) ^ ((997 : ℝ) / 10 - (1601 : ℝ) / 20) := by
    calc
      (190080 : ℝ) ≤ ((24 : ℝ) / 100) * ((2 : ℝ) ^ (19 : ℕ) * ((39 : ℝ) / 25)) := by
        norm_num
      _ ≤ ((24 : ℝ) / 100) * (2 : ℝ) ^ ((997 : ℝ) / 10 - (1601 : ℝ) / 20) :=
        mul_le_mul_of_nonneg_left hLA_pow (by norm_num)
  have hLA :
      m.c_bw * m.w_eff * m.B_add * m.N_filt ^ 2 ≤
        ((24 : ℝ) / 100) * (2 : ℝ) ^ ((997 : ℝ) / 10) :=
    hLA_raw.trans (mul_rpow_two_le_frac hLA_coeff)
  have hOv_pow : (2 : ℝ) ^ (18 : ℕ) ≤ (2 : ℝ) ^ ((997 : ℝ) / 10 - (81 : ℝ)) :=
    rpow_two_ge_pow_nat (m := 18) (by norm_num)
  have hOv_coeff :
      (1 : ℝ) ≤ ((1 : ℝ) / 100) * (2 : ℝ) ^ ((997 : ℝ) / 10 - (81 : ℝ)) := by
    calc
      (1 : ℝ) ≤ ((1 : ℝ) / 100) * (2 : ℝ) ^ (18 : ℕ) := by norm_num
      _ ≤ ((1 : ℝ) / 100) * (2 : ℝ) ^ ((997 : ℝ) / 10 - (81 : ℝ)) :=
        mul_le_mul_of_nonneg_left hOv_pow (by norm_num)
  have hOv :
      m.T_poly + m.T_lingen + m.T_online ≤
        ((1 : ℝ) / 100) * (2 : ℝ) ^ ((997 : ℝ) / 10) := by
    have h1 : (2 : ℝ) ^ (81 : ℝ) ≤ ((1 : ℝ) / 100) * (2 : ℝ) ^ ((997 : ℝ) / 10) := by
      have h0 := mul_rpow_two_le_frac (e := (81 : ℝ)) hOv_coeff
      rwa [one_mul] at h0
    exact m.hT_overhead_le.trans h1
  unfold dsa2048_asic_total
  linarith

/-- Any `MODP2048NFSModel` satisfies the `2^(1005/10)` (`2^100.5`) bit-operation floor. -/
theorem modp2048_asic_floor_of_model (m : MODP2048NFSModel) :
    modp2048_asic_total m ≤ (2 : ℝ) ^ ((1005 : ℝ) / 10) := by
  have hSieve_raw :
      (16 : ℝ) / 25 * m.S_tot * m.c_cell ≤
        ((616 : ℝ) / 25) * (2 : ℝ) ^ ((953 : ℝ) / 10) := by
    calc
      (16 : ℝ) / 25 * m.S_tot * m.c_cell
          ≤ (16 : ℝ) / 25 * (2 : ℝ) ^ ((953 : ℝ) / 10) * ((77 : ℝ) / 2) :=
        mul_le_mul₃ (by norm_num) m.hS_tot_nonneg m.hc_cell_nonneg
          le_rfl m.hS_tot_le m.hc_cell_le
      _ = ((616 : ℝ) / 25) * (2 : ℝ) ^ ((953 : ℝ) / 10) := by ring
  have hSieve_pow :
      (2 : ℝ) ^ (5 : ℕ) * ((57 : ℝ) / 50) ≤
        (2 : ℝ) ^ ((1005 : ℝ) / 10 - (953 : ℝ) / 10) := by
    have h0 := rpow_two_add_div_ge (m := 5) (k := 1) (n := 5) (c := (57 : ℝ) / 50)
      (by norm_num) (by norm_num)
    have heq : ((5 : ℕ) : ℝ) + ((1 : ℕ) : ℝ) / ((5 : ℕ) : ℝ) =
        (1005 : ℝ) / 10 - (953 : ℝ) / 10 := by norm_num
    rw [heq] at h0
    exact h0
  have hSieve_coeff :
      (616 : ℝ) / 25 ≤
        ((680 : ℝ) / 1000) * (2 : ℝ) ^ ((1005 : ℝ) / 10 - (953 : ℝ) / 10) := by
    calc
      (616 : ℝ) / 25 ≤ ((680 : ℝ) / 1000) * ((2 : ℝ) ^ (5 : ℕ) * ((57 : ℝ) / 50)) := by
        norm_num
      _ ≤ ((680 : ℝ) / 1000) * (2 : ℝ) ^ ((1005 : ℝ) / 10 - (953 : ℝ) / 10) :=
        mul_le_mul_of_nonneg_left hSieve_pow (by norm_num)
  have hSieve :
      (16 : ℝ) / 25 * m.S_tot * m.c_cell ≤
        ((680 : ℝ) / 1000) * (2 : ℝ) ^ ((1005 : ℝ) / 10) :=
    hSieve_raw.trans (mul_rpow_two_le_frac hSieve_coeff)
  have hNsq : m.N_filt ^ 2 ≤ (2 : ℝ) ^ ((783 : ℝ) / 10) := by
    have h0 := sq_le_rpow_two_of_le m.hN_filt_nonneg m.hN_filt_le
    have heq : 2 * ((783 : ℝ) / 20) = (783 : ℝ) / 10 := by norm_num
    rw [heq] at h0
    exact h0
  have hLA_raw :
      m.c_bw * m.w_eff * m.B_add * m.N_filt ^ 2 ≤
        (1520640 : ℝ) * (2 : ℝ) ^ ((783 : ℝ) / 10) := by
    calc
      m.c_bw * m.w_eff * m.B_add * m.N_filt ^ 2
          ≤ ((33 : ℝ) / 16) * 360 * 2048 * (2 : ℝ) ^ ((783 : ℝ) / 10) :=
        mul_le_mul₄ m.hc_bw_nonneg m.hw_eff_nonneg m.hB_add_nonneg (sq_nonneg _)
          m.hc_bw_le m.hw_eff_le m.hB_add_le hNsq
      _ = (1520640 : ℝ) * (2 : ℝ) ^ ((783 : ℝ) / 10) := by ring
  have hLA_pow :
      (2 : ℝ) ^ (22 : ℕ) * ((57 : ℝ) / 50) ≤
        (2 : ℝ) ^ ((1005 : ℝ) / 10 - (783 : ℝ) / 10) := by
    have h0 := rpow_two_add_div_ge (m := 22) (k := 1) (n := 5) (c := (57 : ℝ) / 50)
      (by norm_num) (by norm_num)
    have heq : ((22 : ℕ) : ℝ) + ((1 : ℕ) : ℝ) / ((5 : ℕ) : ℝ) =
        (1005 : ℝ) / 10 - (783 : ℝ) / 10 := by norm_num
    rw [heq] at h0
    exact h0
  have hLA_coeff :
      (1520640 : ℝ) ≤
        ((319 : ℝ) / 1000) * (2 : ℝ) ^ ((1005 : ℝ) / 10 - (783 : ℝ) / 10) := by
    calc
      (1520640 : ℝ) ≤ ((319 : ℝ) / 1000) * ((2 : ℝ) ^ (22 : ℕ) * ((57 : ℝ) / 50)) := by
        norm_num
      _ ≤ ((319 : ℝ) / 1000) * (2 : ℝ) ^ ((1005 : ℝ) / 10 - (783 : ℝ) / 10) :=
        mul_le_mul_of_nonneg_left hLA_pow (by norm_num)
  have hLA :
      m.c_bw * m.w_eff * m.B_add * m.N_filt ^ 2 ≤
        ((319 : ℝ) / 1000) * (2 : ℝ) ^ ((1005 : ℝ) / 10) :=
    hLA_raw.trans (mul_rpow_two_le_frac hLA_coeff)
  have hOv_pow : (2 : ℝ) ^ (19 : ℕ) ≤ (2 : ℝ) ^ ((1005 : ℝ) / 10 - (81 : ℝ)) :=
    rpow_two_ge_pow_nat (m := 19) (by norm_num)
  have hOv_coeff :
      (1 : ℝ) ≤ ((1 : ℝ) / 1000) * (2 : ℝ) ^ ((1005 : ℝ) / 10 - (81 : ℝ)) := by
    calc
      (1 : ℝ) ≤ ((1 : ℝ) / 1000) * (2 : ℝ) ^ (19 : ℕ) := by norm_num
      _ ≤ ((1 : ℝ) / 1000) * (2 : ℝ) ^ ((1005 : ℝ) / 10 - (81 : ℝ)) :=
        mul_le_mul_of_nonneg_left hOv_pow (by norm_num)
  have hOv :
      m.T_poly + m.T_lingen + m.T_online ≤
        ((1 : ℝ) / 1000) * (2 : ℝ) ^ ((1005 : ℝ) / 10) := by
    have h1 : (2 : ℝ) ^ (81 : ℝ) ≤ ((1 : ℝ) / 1000) * (2 : ℝ) ^ ((1005 : ℝ) / 10) := by
      have h0 := mul_rpow_two_le_frac (e := (81 : ℝ)) hOv_coeff
      rwa [one_mul] at h0
    exact m.hT_overhead_le.trans h1
  unfold modp2048_asic_total
  linarith

/-- Any `BN254TNFSModel` satisfies the `2^(1011/10)` (`2^101.1`) bit-operation floor. -/
theorem bn254_asic_floor_of_model (m : BN254TNFSModel) :
    bn254_asic_total m ≤ (2 : ℝ) ^ ((1011 : ℝ) / 10) := by
  have hSieve_raw :
      (9 : ℝ) / 10 * m.S_tot * m.c_cell ≤
        ((2871 : ℝ) / 100) * (2 : ℝ) ^ ((958 : ℝ) / 10) := by
    calc
      (9 : ℝ) / 10 * m.S_tot * m.c_cell
          ≤ (9 : ℝ) / 10 * (2 : ℝ) ^ ((958 : ℝ) / 10) * ((319 : ℝ) / 10) :=
        mul_le_mul₃ (by norm_num) m.hS_tot_nonneg m.hc_cell_nonneg
          le_rfl m.hS_tot_le m.hc_cell_le
      _ = ((2871 : ℝ) / 100) * (2 : ℝ) ^ ((958 : ℝ) / 10) := by ring
  have hSieve_pow :
      (2 : ℝ) ^ (5 : ℕ) * ((61 : ℝ) / 50) ≤
        (2 : ℝ) ^ ((1011 : ℝ) / 10 - (958 : ℝ) / 10) := by
    have h0 := rpow_two_add_div_ge (m := 5) (k := 3) (n := 10) (c := (61 : ℝ) / 50)
      (by norm_num) (by norm_num)
    have heq : ((5 : ℕ) : ℝ) + ((3 : ℕ) : ℝ) / ((10 : ℕ) : ℝ) =
        (1011 : ℝ) / 10 - (958 : ℝ) / 10 := by norm_num
    rw [heq] at h0
    exact h0
  have hSieve_coeff :
      (2871 : ℝ) / 100 ≤
        ((74 : ℝ) / 100) * (2 : ℝ) ^ ((1011 : ℝ) / 10 - (958 : ℝ) / 10) := by
    calc
      (2871 : ℝ) / 100 ≤ ((74 : ℝ) / 100) * ((2 : ℝ) ^ (5 : ℕ) * ((61 : ℝ) / 50)) := by
        norm_num
      _ ≤ ((74 : ℝ) / 100) * (2 : ℝ) ^ ((1011 : ℝ) / 10 - (958 : ℝ) / 10) :=
        mul_le_mul_of_nonneg_left hSieve_pow (by norm_num)
  have hSieve :
      (9 : ℝ) / 10 * m.S_tot * m.c_cell ≤
        ((74 : ℝ) / 100) * (2 : ℝ) ^ ((1011 : ℝ) / 10) :=
    hSieve_raw.trans (mul_rpow_two_le_frac hSieve_coeff)
  have hNsq : m.N_filt ^ 2 ≤ (2 : ℝ) ^ ((818 : ℝ) / 10) := by
    have h0 := sq_le_rpow_two_of_le m.hN_filt_nonneg m.hN_filt_le
    have heq : 2 * ((409 : ℝ) / 10) = (818 : ℝ) / 10 := by norm_num
    rw [heq] at h0
    exact h0
  have hLA_raw :
      m.c_bw * m.w_eff * m.B_add * m.N_filt ^ 2 ≤
        (134112 : ℝ) * (2 : ℝ) ^ ((818 : ℝ) / 10) := by
    calc
      m.c_bw * m.w_eff * m.B_add * m.N_filt ^ 2
          ≤ ((33 : ℝ) / 16) * 254 * 256 * (2 : ℝ) ^ ((818 : ℝ) / 10) :=
        mul_le_mul₄ m.hc_bw_nonneg m.hw_eff_nonneg m.hB_add_nonneg (sq_nonneg _)
          m.hc_bw_le m.hw_eff_le m.hB_add_le hNsq
      _ = (134112 : ℝ) * (2 : ℝ) ^ ((818 : ℝ) / 10) := by ring
  have hLA_pow :
      (2 : ℝ) ^ (19 : ℕ) * ((61 : ℝ) / 50) ≤
        (2 : ℝ) ^ ((1011 : ℝ) / 10 - (818 : ℝ) / 10) := by
    have h0 := rpow_two_add_div_ge (m := 19) (k := 3) (n := 10) (c := (61 : ℝ) / 50)
      (by norm_num) (by norm_num)
    have heq : ((19 : ℕ) : ℝ) + ((3 : ℕ) : ℝ) / ((10 : ℕ) : ℝ) =
        (1011 : ℝ) / 10 - (818 : ℝ) / 10 := by norm_num
    rw [heq] at h0
    exact h0
  have hLA_coeff :
      (134112 : ℝ) ≤
        ((25 : ℝ) / 100) * (2 : ℝ) ^ ((1011 : ℝ) / 10 - (818 : ℝ) / 10) := by
    calc
      (134112 : ℝ) ≤ ((25 : ℝ) / 100) * ((2 : ℝ) ^ (19 : ℕ) * ((61 : ℝ) / 50)) := by
        norm_num
      _ ≤ ((25 : ℝ) / 100) * (2 : ℝ) ^ ((1011 : ℝ) / 10 - (818 : ℝ) / 10) :=
        mul_le_mul_of_nonneg_left hLA_pow (by norm_num)
  have hLA :
      m.c_bw * m.w_eff * m.B_add * m.N_filt ^ 2 ≤
        ((25 : ℝ) / 100) * (2 : ℝ) ^ ((1011 : ℝ) / 10) :=
    hLA_raw.trans (mul_rpow_two_le_frac hLA_coeff)
  have hOv_pow : (2 : ℝ) ^ (20 : ℕ) ≤ (2 : ℝ) ^ ((1011 : ℝ) / 10 - (81 : ℝ)) :=
    rpow_two_ge_pow_nat (m := 20) (by norm_num)
  have hOv_coeff :
      (1 : ℝ) ≤ ((1 : ℝ) / 100) * (2 : ℝ) ^ ((1011 : ℝ) / 10 - (81 : ℝ)) := by
    calc
      (1 : ℝ) ≤ ((1 : ℝ) / 100) * (2 : ℝ) ^ (20 : ℕ) := by norm_num
      _ ≤ ((1 : ℝ) / 100) * (2 : ℝ) ^ ((1011 : ℝ) / 10 - (81 : ℝ)) :=
        mul_le_mul_of_nonneg_left hOv_pow (by norm_num)
  have hOv :
      m.T_lingen + m.T_online ≤
        ((1 : ℝ) / 100) * (2 : ℝ) ^ ((1011 : ℝ) / 10) := by
    have h1 : (2 : ℝ) ^ (81 : ℝ) ≤ ((1 : ℝ) / 100) * (2 : ℝ) ^ ((1011 : ℝ) / 10) := by
      have h0 := mul_rpow_two_le_frac (e := (81 : ℝ)) hOv_coeff
      rwa [one_mul] at h0
    exact m.hT_overhead_le.trans h1
  unfold bn254_asic_total
  linarith

/-! ### Heuristic-Instantiated Concrete ASIC Floors -/

/-- Dedicated-ASIC `DSA-2048` floor (`≤ 2^(997/10)`), conditional on
`HEURISTIC_dsa2048_nfs_smoothness_and_sge`. -/
theorem dsa2048_asic_floor_heuristic :
    dsa2048_asic_total HEURISTIC_dsa2048_nfs_smoothness_and_sge ≤ (2 : ℝ) ^ ((997 : ℝ) / 10) :=
  dsa2048_asic_floor_of_model HEURISTIC_dsa2048_nfs_smoothness_and_sge

/-- Dedicated-ASIC `MODP-2048` floor (`≤ 2^(1005/10)`), conditional on
`HEURISTIC_modp2048_nfs_smoothness_and_sge`. -/
theorem modp2048_asic_floor_heuristic :
    modp2048_asic_total HEURISTIC_modp2048_nfs_smoothness_and_sge ≤ (2 : ℝ) ^ ((1005 : ℝ) / 10) :=
  modp2048_asic_floor_of_model HEURISTIC_modp2048_nfs_smoothness_and_sge

/-- Dedicated-ASIC `BN254` floor (`≤ 2^(1011/10)`), conditional on
`HEURISTIC_bn254_tnfs_smoothness_and_sge`. -/
theorem bn254_asic_floor_heuristic :
    bn254_asic_total HEURISTIC_bn254_tnfs_smoothness_and_sge ≤ (2 : ℝ) ^ ((1011 : ℝ) / 10) :=
  bn254_asic_floor_of_model HEURISTIC_bn254_tnfs_smoothness_and_sge

/-- Combined dedicated-ASIC floor summary for `DSA-2048`, `MODP-2048`, and `BN254`,
conditional on the three Folder-`13` heuristics. -/
theorem dlp_concrete_asic_floors_heuristic :
    dsa2048_asic_total HEURISTIC_dsa2048_nfs_smoothness_and_sge ≤ (2 : ℝ) ^ ((997 : ℝ) / 10) ∧
    modp2048_asic_total HEURISTIC_modp2048_nfs_smoothness_and_sge ≤ (2 : ℝ) ^ ((1005 : ℝ) / 10) ∧
    bn254_asic_total HEURISTIC_bn254_tnfs_smoothness_and_sge ≤ (2 : ℝ) ^ ((1011 : ℝ) / 10) :=
  ⟨dsa2048_asic_floor_heuristic, modp2048_asic_floor_heuristic, bn254_asic_floor_heuristic⟩

end Classiquant.DLPFloors
