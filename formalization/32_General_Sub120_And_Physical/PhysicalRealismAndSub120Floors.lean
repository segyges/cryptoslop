import «0_Prelude»
import «31_Physical_And_Sub120_Heuristics»
import Mathlib.Analysis.SpecialFunctions.ExpDeriv
import Mathlib.Analysis.SpecialFunctions.Log.Basic
import Mathlib.Analysis.SpecialFunctions.Pow.Real
import Mathlib.Tactic

/-!
# ClassiQuant Module `32` — Sub-`2^120` Backports & the 3nm Physical-Realism Master Blueprint (`PhysicalRealismAndSub120Floors`)

**Tier D (`CalibratedHeuristics` — exercises 100% of `HEURISTIC_*` axioms in `31_Physical_And_Sub120_Heuristics`):**
Machine-checked derivations of all concrete sub-`2^120` and 3nm wafer/Joule bounds from **Branches
`114`, `125`, & `126`**:

1. **Branch `125` Backported 1-Shot Fixed-Group Floors (`Fermat-NTT` + `k = 1` Horner `BW`):**
   - `DSA-2048`: `≤ 2^99.37` (`2^(9937/100)`),
   - `MODP-2048`: `≤ 2^100.24` (`2^(10024/100)`),
   - `BN-254`: `≤ 2^100.7` (`2^(1007/10)`),
   - `MNT4-753`: `≤ 2^113.0` (`2^113`).
2. **Branches `114` & `125` Sub-`2^120` Fresh-Curve & Batched `CL-2048` Collapses:**
   - Fresh `BN-254`: `T_pre ≤ 2^120` and `T_on ≤ 2^94.2`,
   - Fresh `BW6-633`: `T_pre ≤ 2^120`, `T_on ≤ 2^84.1` (`R = 8`), and `T_on ≤ 2^77.8` (`R = 1`),
   - Batched `CL-2048` (`n_q = 512`, `M = 2^20`): `T_pre ≤ 2^120` and `T_on / M ≤ 2^36.7` (`< 2^38.5`).
3. **Branch `126` 3nm Physical-Realism Wafer-Year & Joule Master Blueprint:**
   - 1-shot `RSA-2048`: `≥ 14.1 TWh` and `≥ 223 wy`,
   - **3nm Inversion (`RSA-4096 > Ed25519`):** 1-shot `RSA-4096` (`≥ 1.07 × 10^13 TWh`, `≥ 1.8 × 10^14 wy`)
     strictly exceeds Zero-DRAM `Ed25519` (`≤ 8.6 × 10^12 TWh`, `≤ 9.2 × 10^13 wy`) in **both**
     `TWh` and `wafer-years`, while `RSA-4096` serial `BW` exceeds `1 yr` at `1.5 GHz`,
   - `RSA-8192` at `1 PB`: Zero-RAM `ECM` (`≤ 2^322.8`) `<` `1-PB` `GNFS` (`≥ 2^360`),
   - `MNT4-753`: `FAST-KILL`ed at `1 PB` (`> 2^120`), whereas at `1 EB` (`T_pre ≤ 2^120`) it hits
     `T_on ≤ 2^65.1` and `≤ 0.31 kWh`,
   - Fixed-`Δ` `CL-2048` (`≤ 2.0 wy`, `≤ 0.22 GWh`, `T_on ≤ 2^43.5`) vs Rotating `Chia VDF-2048`
     (`≥ 2^131.9` FA/epoch `> 2^120`).
-/

namespace Classiquant.PhysicalSub120.ConcreteBlueprint

open Classiquant.Prelude
open Classiquant.PhysicalSub120.Heuristics

/-! ### 1. Reusable Base-2 Exponent Summation Helpers -/

private lemma rpow_two_lt {a b : ℝ} (hab : a < b) : (2 : ℝ) ^ a < (2 : ℝ) ^ b := by
  rw [Real.rpow_def_of_pos (by norm_num : (0 : ℝ) < 2) a,
    Real.rpow_def_of_pos (by norm_num : (0 : ℝ) < 2) b]
  exact Real.exp_lt_exp.mpr (mul_lt_mul_of_pos_left hab (Real.log_pos (by norm_num)))

/-- Three-term base-2 bound: if `a ≤ 2^e₁`, `b ≤ (35/32) * 2^e₂`, and `c ≤ 2^e₃` with
`e₁ ≤ E - 1/2`, `e₂ ≤ E - 2`, and `e₃ ≤ E - 10`, then `a + b + c ≤ 2^E`. -/
private lemma three_term_rpow_sum_le {a b c e₁ e₂ e₃ E : ℝ}
    (ha : a ≤ (2 : ℝ) ^ e₁)
    (hb : b ≤ ((35 : ℝ) / 32) * (2 : ℝ) ^ e₂)
    (hc : c ≤ (2 : ℝ) ^ e₃)
    (he₁ : e₁ ≤ E - (1 : ℝ) / 2) (he₂ : e₂ ≤ E - 2) (he₃ : e₃ ≤ E - 10) :
    a + b + c ≤ (2 : ℝ) ^ E := by
  have hhalf_ge : (41 : ℝ) / 29 ≤ (2 : ℝ) ^ ((1 : ℝ) / 2) := by
    have h0 := rpow_two_ge_of_pow_le (c := (41 : ℝ) / 29) (k := 1) (n := 2)
      (by norm_num) (by norm_num)
    norm_num at h0
    exact h0
  have ha' : a ≤ ((29 : ℝ) / 41) * (2 : ℝ) ^ E := by
    have hmon : (2 : ℝ) ^ e₁ ≤ (2 : ℝ) ^ (E - (1 : ℝ) / 2) :=
      Real.rpow_le_rpow_of_exponent_le (by norm_num : (1 : ℝ) ≤ 2) he₁
    have hcoef : (1 : ℝ) ≤ ((29 : ℝ) / 41) * (2 : ℝ) ^ (E - (E - (1 : ℝ) / 2)) := by
      have hexp : E - (E - (1 : ℝ) / 2) = (1 : ℝ) / 2 := by ring
      rw [hexp]
      linarith
    have hmul := mul_rpow_two_le_frac (e := E - (1 : ℝ) / 2) hcoef
    rw [one_mul] at hmul
    exact ha.trans (hmon.trans hmul)
  have hb' : b ≤ ((35 : ℝ) / 128) * (2 : ℝ) ^ E := by
    have hmon : (2 : ℝ) ^ e₂ ≤ (2 : ℝ) ^ (E - 2) :=
      Real.rpow_le_rpow_of_exponent_le (by norm_num : (1 : ℝ) ≤ 2) he₂
    have hpow2 : (2 : ℝ) ^ (2 : ℕ) ≤ (2 : ℝ) ^ (E - (E - 2)) :=
      rpow_two_ge_pow_nat (m := 2) (by push_cast; linarith)
    have hcoef : (35 : ℝ) / 32 ≤ ((35 : ℝ) / 128) * (2 : ℝ) ^ (E - (E - 2)) := by
      calc
        (35 : ℝ) / 32 = ((35 : ℝ) / 128) * (2 : ℝ) ^ (2 : ℕ) := by norm_num
        _ ≤ ((35 : ℝ) / 128) * (2 : ℝ) ^ (E - (E - 2)) :=
          mul_le_mul_of_nonneg_left hpow2 (by norm_num)
    have hmul := mul_rpow_two_le_frac (e := E - 2) hcoef
    have hb_step : ((35 : ℝ) / 32) * (2 : ℝ) ^ e₂ ≤ ((35 : ℝ) / 32) * (2 : ℝ) ^ (E - 2) :=
      mul_le_mul_of_nonneg_left hmon (by norm_num)
    exact hb.trans (hb_step.trans hmul)
  have hc' : c ≤ ((1 : ℝ) / 1024) * (2 : ℝ) ^ E := by
    have hmon : (2 : ℝ) ^ e₃ ≤ (2 : ℝ) ^ (E - 10) :=
      Real.rpow_le_rpow_of_exponent_le (by norm_num : (1 : ℝ) ≤ 2) he₃
    have hpow10 : (2 : ℝ) ^ (10 : ℕ) ≤ (2 : ℝ) ^ (E - (E - 10)) :=
      rpow_two_ge_pow_nat (m := 10) (by push_cast; linarith)
    have hcoef : (1 : ℝ) ≤ ((1 : ℝ) / 1024) * (2 : ℝ) ^ (E - (E - 10)) := by
      calc
        (1 : ℝ) = ((1 : ℝ) / 1024) * (2 : ℝ) ^ (10 : ℕ) := by norm_num
        _ ≤ ((1 : ℝ) / 1024) * (2 : ℝ) ^ (E - (E - 10)) :=
          mul_le_mul_of_nonneg_left hpow10 (by norm_num)
    have hmul := mul_rpow_two_le_frac (e := E - 10) hcoef
    rw [one_mul] at hmul
    exact hc.trans (hmon.trans hmul)
  have hpos : 0 ≤ (2 : ℝ) ^ E := Real.rpow_nonneg (by norm_num) E
  have hsum_coef : (29 : ℝ) / 41 + 35 / 128 + 1 / 1024 ≤ 1 := by norm_num
  nlinarith

/-! ### 2. Branch `125` Backported 1-Shot Fixed-Group Floors (`DSA-2048`, `MODP-2048`, `BN-254`, `MNT4-753`) -/

/-- Total 1-shot dedicated-ASIC bit-operation cost for backported `DSA-2048`. -/
noncomputable def dsa2048BackportTotal (m : DSA2048BackportModel) : ℝ :=
  m.T_sieve + m.c_bw * m.T_LA_core + m.T_overhead

/-- Total 1-shot dedicated-ASIC bit-operation cost for backported `MODP-2048`. -/
noncomputable def modp2048BackportTotal (m : MODP2048BackportModel) : ℝ :=
  m.T_sieve + m.c_bw * m.T_LA_core + m.T_overhead

/-- Total 1-shot dedicated-ASIC bit-operation cost for backported `BN-254`. -/
noncomputable def bn254BackportTotal (m : BN254BackportModel) : ℝ :=
  m.T_sieve + m.c_bw * m.T_LA_core + m.T_overhead

/-- Total 1-shot dedicated-ASIC bit-operation cost for backported `MNT4-753`. -/
noncomputable def mnt4_753BackportTotal (m : MNT4_753BackportModel) : ℝ :=
  m.T_sieve + m.c_bw * m.T_LA_core + m.T_overhead

theorem dsa2048_backport_floor_of_model (m : DSA2048BackportModel) :
    dsa2048BackportTotal m ≤ (2 : ℝ) ^ ((9937 : ℝ) / 100) := by
  have hSieve_pow : (73 : ℝ) / 54 ≤ (2 : ℝ) ^ ((9937 : ℝ) / 100 - (9893 : ℝ) / 100) := by
    have h0 := rpow_two_ge_of_pow_le (c := (73 : ℝ) / 54) (k := 7) (n := 16)
      (by norm_num) (by norm_num)
    have hmon : (2 : ℝ) ^ (((7 : ℕ) : ℝ) / ((16 : ℕ) : ℝ)) ≤
        (2 : ℝ) ^ ((9937 : ℝ) / 100 - (9893 : ℝ) / 100) :=
      Real.rpow_le_rpow_of_exponent_le (by norm_num : (1 : ℝ) ≤ 2) (by norm_num)
    exact h0.trans hmon
  have hSieve : m.T_sieve ≤ ((54 : ℝ) / 73) * (2 : ℝ) ^ ((9937 : ℝ) / 100) := by
    have hcoef : (1 : ℝ) ≤ ((54 : ℝ) / 73) * (2 : ℝ) ^ ((9937 : ℝ) / 100 - (9893 : ℝ) / 100) := by
      linarith
    have hmul := mul_rpow_two_le_frac (e := (9893 : ℝ) / 100) hcoef
    rw [one_mul] at hmul
    exact m.hT_sieve_le.trans hmul
  have hLA_raw : m.c_bw * m.T_LA_core ≤ ((35 : ℝ) / 32) * (2 : ℝ) ^ ((9728 : ℝ) / 100) :=
    mul_le_mul m.hc_bw_le m.hT_LA_core_le m.hT_LA_core_nonneg (m.hc_bw_nonneg.trans m.hc_bw_le)
  have hLA_pow : (72 : ℝ) / 17 ≤ (2 : ℝ) ^ ((9937 : ℝ) / 100 - (9728 : ℝ) / 100) := by
    have h0 := rpow_two_add_div_ge (m := 2) (k := 1) (n := 12) (c := (18 : ℝ) / 17)
      (by norm_num) (by norm_num)
    have hmon : (2 : ℝ) ^ (((2 : ℕ) : ℝ) + ((1 : ℕ) : ℝ) / ((12 : ℕ) : ℝ)) ≤
        (2 : ℝ) ^ ((9937 : ℝ) / 100 - (9728 : ℝ) / 100) :=
      Real.rpow_le_rpow_of_exponent_le (by norm_num : (1 : ℝ) ≤ 2) (by norm_num)
    calc
      (72 : ℝ) / 17 = (2 : ℝ) ^ (2 : ℕ) * ((18 : ℝ) / 17) := by norm_num
      _ ≤ (2 : ℝ) ^ ((9937 : ℝ) / 100 - (9728 : ℝ) / 100) := h0.trans hmon
  have hLA : m.c_bw * m.T_LA_core ≤ ((595 : ℝ) / 2304) * (2 : ℝ) ^ ((9937 : ℝ) / 100) := by
    have hcoef :
        (35 : ℝ) / 32 ≤ ((595 : ℝ) / 2304) * (2 : ℝ) ^ ((9937 : ℝ) / 100 - (9728 : ℝ) / 100) := by
      calc
        (35 : ℝ) / 32 = ((595 : ℝ) / 2304) * ((72 : ℝ) / 17) := by norm_num
        _ ≤ ((595 : ℝ) / 2304) * (2 : ℝ) ^ ((9937 : ℝ) / 100 - (9728 : ℝ) / 100) :=
          mul_le_mul_of_nonneg_left hLA_pow (by norm_num)
    exact hLA_raw.trans (mul_rpow_two_le_frac hcoef)
  have hOv : m.T_overhead ≤ ((1 : ℝ) / 1024) * (2 : ℝ) ^ ((9937 : ℝ) / 100) := by
    have hpow10 : (2 : ℝ) ^ (10 : ℕ) ≤ (2 : ℝ) ^ ((9937 : ℝ) / 100 - 81) :=
      rpow_two_ge_pow_nat (m := 10) (by norm_num)
    have hcoef : (1 : ℝ) ≤ ((1 : ℝ) / 1024) * (2 : ℝ) ^ ((9937 : ℝ) / 100 - 81) := by
      calc
        (1 : ℝ) = ((1 : ℝ) / 1024) * (2 : ℝ) ^ (10 : ℕ) := by norm_num
        _ ≤ ((1 : ℝ) / 1024) * (2 : ℝ) ^ ((9937 : ℝ) / 100 - 81) :=
          mul_le_mul_of_nonneg_left hpow10 (by norm_num)
    have hmul := mul_rpow_two_le_frac (e := (81 : ℝ)) hcoef
    rw [one_mul] at hmul
    exact m.hT_overhead_le.trans hmul
  unfold dsa2048BackportTotal
  have hpos : 0 ≤ (2 : ℝ) ^ ((9937 : ℝ) / 100) := Real.rpow_nonneg (by norm_num) _
  have hsum : (54 : ℝ) / 73 + 595 / 2304 + 1 / 1024 ≤ 1 := by norm_num
  nlinarith

theorem modp2048_backport_floor_of_model (m : MODP2048BackportModel) :
    modp2048BackportTotal m ≤ (2 : ℝ) ^ ((10024 : ℝ) / 100) := by
  have hSieve_pow : (13 : ℝ) / 9 ≤ (2 : ℝ) ^ ((10024 : ℝ) / 100 - (9970 : ℝ) / 100) := by
    have h0 := rpow_two_ge_of_pow_le (c := (13 : ℝ) / 9) (k := 8) (n := 15)
      (by norm_num) (by norm_num)
    have hmon : (2 : ℝ) ^ (((8 : ℕ) : ℝ) / ((15 : ℕ) : ℝ)) ≤
        (2 : ℝ) ^ ((10024 : ℝ) / 100 - (9970 : ℝ) / 100) :=
      Real.rpow_le_rpow_of_exponent_le (by norm_num : (1 : ℝ) ≤ 2) (by norm_num)
    exact h0.trans hmon
  have hSieve : m.T_sieve ≤ ((9 : ℝ) / 13) * (2 : ℝ) ^ ((10024 : ℝ) / 100) := by
    have hcoef : (1 : ℝ) ≤ ((9 : ℝ) / 13) * (2 : ℝ) ^ ((10024 : ℝ) / 100 - (9970 : ℝ) / 100) := by
      linarith
    have hmul := mul_rpow_two_le_frac (e := (9970 : ℝ) / 100) hcoef
    rw [one_mul] at hmul
    exact m.hT_sieve_le.trans hmul
  have hLA_raw : m.c_bw * m.T_LA_core ≤ ((35 : ℝ) / 32) * (2 : ℝ) ^ ((9838 : ℝ) / 100) :=
    mul_le_mul m.hc_bw_le m.hT_LA_core_le m.hT_LA_core_nonneg (m.hc_bw_nonneg.trans m.hc_bw_le)
  have hLA_pow : (18 : ℝ) / 5 ≤ (2 : ℝ) ^ ((10024 : ℝ) / 100 - (9838 : ℝ) / 100) := by
    have h0 := rpow_two_add_div_ge (m := 1) (k := 6) (n := 7) (c := (9 : ℝ) / 5)
      (by norm_num) (by norm_num)
    have hmon : (2 : ℝ) ^ (((1 : ℕ) : ℝ) + ((6 : ℕ) : ℝ) / ((7 : ℕ) : ℝ)) ≤
        (2 : ℝ) ^ ((10024 : ℝ) / 100 - (9838 : ℝ) / 100) :=
      Real.rpow_le_rpow_of_exponent_le (by norm_num : (1 : ℝ) ≤ 2) (by norm_num)
    calc
      (18 : ℝ) / 5 = (2 : ℝ) ^ (1 : ℕ) * ((9 : ℝ) / 5) := by norm_num
      _ ≤ (2 : ℝ) ^ ((10024 : ℝ) / 100 - (9838 : ℝ) / 100) := h0.trans hmon
  have hLA : m.c_bw * m.T_LA_core ≤ ((175 : ℝ) / 576) * (2 : ℝ) ^ ((10024 : ℝ) / 100) := by
    have hcoef :
        (35 : ℝ) / 32 ≤ ((175 : ℝ) / 576) * (2 : ℝ) ^ ((10024 : ℝ) / 100 - (9838 : ℝ) / 100) := by
      calc
        (35 : ℝ) / 32 = ((175 : ℝ) / 576) * ((18 : ℝ) / 5) := by norm_num
        _ ≤ ((175 : ℝ) / 576) * (2 : ℝ) ^ ((10024 : ℝ) / 100 - (9838 : ℝ) / 100) :=
          mul_le_mul_of_nonneg_left hLA_pow (by norm_num)
    exact hLA_raw.trans (mul_rpow_two_le_frac hcoef)
  have hOv : m.T_overhead ≤ ((1 : ℝ) / 1024) * (2 : ℝ) ^ ((10024 : ℝ) / 100) := by
    have hpow10 : (2 : ℝ) ^ (10 : ℕ) ≤ (2 : ℝ) ^ ((10024 : ℝ) / 100 - 81) :=
      rpow_two_ge_pow_nat (m := 10) (by norm_num)
    have hcoef : (1 : ℝ) ≤ ((1 : ℝ) / 1024) * (2 : ℝ) ^ ((10024 : ℝ) / 100 - 81) := by
      calc
        (1 : ℝ) = ((1 : ℝ) / 1024) * (2 : ℝ) ^ (10 : ℕ) := by norm_num
        _ ≤ ((1 : ℝ) / 1024) * (2 : ℝ) ^ ((10024 : ℝ) / 100 - 81) :=
          mul_le_mul_of_nonneg_left hpow10 (by norm_num)
    have hmul := mul_rpow_two_le_frac (e := (81 : ℝ)) hcoef
    rw [one_mul] at hmul
    exact m.hT_overhead_le.trans hmul
  unfold modp2048BackportTotal
  have hpos : 0 ≤ (2 : ℝ) ^ ((10024 : ℝ) / 100) := Real.rpow_nonneg (by norm_num) _
  have hsum : (9 : ℝ) / 13 + 175 / 576 + 1 / 1024 ≤ 1 := by norm_num
  nlinarith

theorem bn254_backport_floor_of_model (m : BN254BackportModel) :
    bn254BackportTotal m ≤ (2 : ℝ) ^ ((1007 : ℝ) / 10) := by
  have hLA : m.c_bw * m.T_LA_core ≤ ((35 : ℝ) / 32) * (2 : ℝ) ^ ((987 : ℝ) / 10) :=
    mul_le_mul m.hc_bw_le m.hT_LA_core_le m.hT_LA_core_nonneg (m.hc_bw_nonneg.trans m.hc_bw_le)
  exact three_term_rpow_sum_le (E := (1007 : ℝ) / 10) m.hT_sieve_le hLA m.hT_overhead_le
    (by norm_num) (by norm_num) (by norm_num)

theorem mnt4_753_backport_floor_of_model (m : MNT4_753BackportModel) :
    mnt4_753BackportTotal m ≤ (2 : ℝ) ^ (113 : ℝ) := by
  have hLA : m.c_bw * m.T_LA_core ≤ ((35 : ℝ) / 32) * (2 : ℝ) ^ ((1110 : ℝ) / 10) :=
    mul_le_mul m.hc_bw_le m.hT_LA_core_le m.hT_LA_core_nonneg (m.hc_bw_nonneg.trans m.hc_bw_le)
  exact three_term_rpow_sum_le (E := 113) m.hT_sieve_le hLA m.hT_overhead_le
    (by norm_num) (by norm_num) (by norm_num)

/-- **Branch `125` 1-Shot Backported Fixed-Group Floors (`HEURISTIC_*`):**
`DSA-2048 ≤ 2^99.37`, `MODP-2048 ≤ 2^100.24`, `BN-254 ≤ 2^100.7`, `MNT4-753 ≤ 2^113.0`. -/
theorem backported_fixed_group_floors_heuristic :
    dsa2048BackportTotal HEURISTIC_dsa2048_fermat_ntt_horner_bw ≤ (2 : ℝ) ^ ((9937 : ℝ) / 100) ∧
    modp2048BackportTotal HEURISTIC_modp2048_fermat_ntt_horner_bw ≤ (2 : ℝ) ^ ((10024 : ℝ) / 100) ∧
    bn254BackportTotal HEURISTIC_bn254_fermat_ntt_horner_bw ≤ (2 : ℝ) ^ ((1007 : ℝ) / 10) ∧
    mnt4_753BackportTotal HEURISTIC_mnt4_753_fermat_ntt_horner_bw ≤ (2 : ℝ) ^ (113 : ℝ) :=
  ⟨dsa2048_backport_floor_of_model HEURISTIC_dsa2048_fermat_ntt_horner_bw,
   modp2048_backport_floor_of_model HEURISTIC_modp2048_fermat_ntt_horner_bw,
   bn254_backport_floor_of_model HEURISTIC_bn254_fermat_ntt_horner_bw,
   mnt4_753_backport_floor_of_model HEURISTIC_mnt4_753_fermat_ntt_horner_bw⟩

/-! ### 3. Branches `114` & `125` Sub-`2^120` Fresh-Curve & Batched `CL-2048` Collapses -/

noncomputable def freshBN254Precomp (m : FreshBN254Sub120Model) : ℝ :=
  m.T_sieve_f + m.T_idx

noncomputable def freshBN254Online (m : FreshBN254Sub120Model) : ℝ :=
  m.T_bucket_on + m.T_LA_on + m.T_desc_on

noncomputable def freshBW6_633PrecompR8 (m : FreshBW6_633Sub120Model) : ℝ :=
  m.T_sieve_f_R8 + m.T_idx_R8

noncomputable def freshBW6_633OnlineR8 (m : FreshBW6_633Sub120Model) : ℝ :=
  m.T_bucket_R8 + m.T_LA_R8 + m.T_desc_R8

noncomputable def freshBW6_633PrecompR1 (m : FreshBW6_633Sub120Model) : ℝ :=
  m.T_sieve_f_R1 + m.T_idx_R1

noncomputable def freshBW6_633OnlineR1 (m : FreshBW6_633Sub120Model) : ℝ :=
  m.T_bucket_R1 + m.T_LA_R1 + m.T_desc_R1

noncomputable def batchedCL2048Precomp (m : BatchedCL2048Sub120Model) : ℝ :=
  m.T_boot + m.T_pre_core

noncomputable def batchedCL2048AmortOnline (m : BatchedCL2048Sub120Model) : ℝ :=
  m.T_sieve_amort + m.T_bern_amort + m.T_siqs_amort

private lemma le_thirty_five_thirty_seconds_mul {x B : ℝ} (hx : x ≤ B) (hB : 0 ≤ B) :
    x ≤ ((35 : ℝ) / 32) * B := by
  nlinarith

/-- **Sub-`2^120` Fresh-Curve & Batched `CL-2048` Collapses (`HEURISTIC_*`):**
- Fresh `BN-254`: `T_pre ≤ 2^120` and `T_on ≤ 2^94.2`,
- Fresh `BW6-633`: `T_pre ≤ 2^120`, `T_on ≤ 2^84.1` (`R = 8`), and `T_on ≤ 2^77.8` (`R = 1`),
- Batched `CL-2048` (`n_q = 512`, `M = 2^20`): `T_pre ≤ 2^120` and `T_on / M ≤ 2^36.7 < 2^38.5`. -/
theorem sub120_fresh_pairings_and_batched_cl_heuristic :
    (freshBN254Precomp HEURISTIC_fresh_bn254_sub120_bucket ≤ (2 : ℝ) ^ (120 : ℝ) ∧
      freshBN254Online HEURISTIC_fresh_bn254_sub120_bucket ≤ (2 : ℝ) ^ ((942 : ℝ) / 10)) ∧
    (freshBW6_633PrecompR8 HEURISTIC_fresh_bw6_633_sub120_asymmetry_reversal ≤ (2 : ℝ) ^ (120 : ℝ) ∧
      freshBW6_633OnlineR8 HEURISTIC_fresh_bw6_633_sub120_asymmetry_reversal ≤
        (2 : ℝ) ^ ((841 : ℝ) / 10) ∧
      freshBW6_633PrecompR1 HEURISTIC_fresh_bw6_633_sub120_asymmetry_reversal ≤ (2 : ℝ) ^ (120 : ℝ) ∧
      freshBW6_633OnlineR1 HEURISTIC_fresh_bw6_633_sub120_asymmetry_reversal ≤
        (2 : ℝ) ^ ((778 : ℝ) / 10)) ∧
    (batchedCL2048Precomp HEURISTIC_batched_cl2048_nq512_sub120 ≤ (2 : ℝ) ^ (120 : ℝ) ∧
      batchedCL2048AmortOnline HEURISTIC_batched_cl2048_nq512_sub120 ≤
        (2 : ℝ) ^ ((367 : ℝ) / 10) ∧
      batchedCL2048AmortOnline HEURISTIC_batched_cl2048_nq512_sub120 <
        (2 : ℝ) ^ ((385 : ℝ) / 10)) := by
  set bn := HEURISTIC_fresh_bn254_sub120_bucket
  set bw := HEURISTIC_fresh_bw6_633_sub120_asymmetry_reversal
  set cl := HEURISTIC_batched_cl2048_nq512_sub120
  have h0_le : ∀ e : ℝ, (0 : ℝ) ≤ (2 : ℝ) ^ e := fun e => Real.rpow_nonneg (by norm_num) e
  have hbn_pre : freshBN254Precomp bn ≤ (2 : ℝ) ^ (120 : ℝ) := by
    have hsum := three_term_rpow_sum_le (E := 120) bn.hT_sieve_f_le
      (le_thirty_five_thirty_seconds_mul bn.hT_idx_le (h0_le _)) (h0_le (110 : ℝ))
      (by norm_num) (by norm_num) (by norm_num)
    unfold freshBN254Precomp; linarith
  have hbn_on : freshBN254Online bn ≤ (2 : ℝ) ^ ((942 : ℝ) / 10) :=
    three_term_rpow_sum_le (E := (942 : ℝ) / 10) bn.hT_bucket_on_le
      (le_thirty_five_thirty_seconds_mul bn.hT_LA_on_le (h0_le _)) bn.hT_desc_on_le
      (by norm_num) (by norm_num) (by norm_num)
  have hbw_pre8 : freshBW6_633PrecompR8 bw ≤ (2 : ℝ) ^ (120 : ℝ) := by
    have hsum := three_term_rpow_sum_le (E := 120) bw.hT_sieve_f_R8_le
      (le_thirty_five_thirty_seconds_mul bw.hT_idx_R8_le (h0_le _)) (h0_le (110 : ℝ))
      (by norm_num) (by norm_num) (by norm_num)
    unfold freshBW6_633PrecompR8; linarith
  have hbw_on8 : freshBW6_633OnlineR8 bw ≤ (2 : ℝ) ^ ((841 : ℝ) / 10) :=
    three_term_rpow_sum_le (E := (841 : ℝ) / 10) bw.hT_bucket_R8_le
      (le_thirty_five_thirty_seconds_mul bw.hT_LA_R8_le (h0_le _)) bw.hT_desc_R8_le
      (by norm_num) (by norm_num) (by norm_num)
  have hbw_pre1 : freshBW6_633PrecompR1 bw ≤ (2 : ℝ) ^ (120 : ℝ) := by
    have hsum := three_term_rpow_sum_le (E := 120) bw.hT_sieve_f_R1_le
      (le_thirty_five_thirty_seconds_mul bw.hT_idx_R1_le (h0_le _)) (h0_le (110 : ℝ))
      (by norm_num) (by norm_num) (by norm_num)
    unfold freshBW6_633PrecompR1; linarith
  have hbw_on1 : freshBW6_633OnlineR1 bw ≤ (2 : ℝ) ^ ((778 : ℝ) / 10) :=
    three_term_rpow_sum_le (E := (778 : ℝ) / 10) bw.hT_bucket_R1_le
      (le_thirty_five_thirty_seconds_mul bw.hT_LA_R1_le (h0_le _)) bw.hT_desc_R1_le
      (by norm_num) (by norm_num) (by norm_num)
  have hcl_pre : batchedCL2048Precomp cl ≤ (2 : ℝ) ^ (120 : ℝ) := by
    have hsum := three_term_rpow_sum_le (E := 120) cl.hT_boot_le
      (le_thirty_five_thirty_seconds_mul cl.hT_pre_core_le (h0_le _)) (h0_le (110 : ℝ))
      (by norm_num) (by norm_num) (by norm_num)
    unfold batchedCL2048Precomp; linarith
  have hcl_on : batchedCL2048AmortOnline cl ≤ (2 : ℝ) ^ ((367 : ℝ) / 10) :=
    three_term_rpow_sum_le (E := (367 : ℝ) / 10) cl.hT_sieve_amort_le
      (le_thirty_five_thirty_seconds_mul cl.hT_bern_amort_le (h0_le _)) cl.hT_siqs_amort_le
      (by norm_num) (by norm_num) (by norm_num)
  have hcl_lt : batchedCL2048AmortOnline cl < (2 : ℝ) ^ ((385 : ℝ) / 10) :=
    lt_of_le_of_lt hcl_on (rpow_two_lt (by norm_num))
  exact ⟨⟨hbn_pre, hbn_on⟩, ⟨hbw_pre8, hbw_on8, hbw_pre1, hbw_on1⟩, ⟨hcl_pre, hcl_on, hcl_lt⟩⟩

/-! ### 4. Branch `126` 3nm Physical-Realism Wafer-Year & Joule Master Blueprint -/

/-- 1-shot `RSA-2048` 3nm physical energy in `TWh`. -/
noncomputable def rsa2048EnergyTWh (m : RSA2048Physical3nmModel) : ℝ :=
  (sieveJouleMult * m.T_sieve_E + bwLAJouleMult * m.T_LA_E) / faPerTWh

/-- 1-shot `RSA-2048` 3nm wafer-years (`wy`). -/
noncomputable def rsa2048WaferYears (m : RSA2048Physical3nmModel) : ℝ :=
  m.W_sieve_wy + m.W_LA_wy

/-- 1-shot `RSA-4096` 3nm physical energy in `TWh`. -/
noncomputable def rsa4096EnergyTWh (m : RSA4096Physical3nmModel) : ℝ :=
  (sieveJouleMult * m.T_sieve_E + bwLAJouleMult * m.T_LA_E) / faPerTWh

/-- 1-shot `RSA-4096` 3nm wafer-years (`wy`). -/
noncomputable def rsa4096WaferYears (m : RSA4096Physical3nmModel) : ℝ :=
  m.W_sieve_wy + m.W_LA_wy

/-- Serial Block Wiedemann wall-clock duration in years at `1.5 GHz` (`1 cy`/SpMV). -/
noncomputable def rsa4096SerialBWYears (m : RSA4096Physical3nmModel) : ℝ :=
  m.N_seq_bw / cyclesPerYear1p5GHz

/-- Zero-DRAM `vOW` `Ed25519` 3nm physical energy in `TWh`. -/
noncomputable def ed25519EnergyTWh (m : Ed25519Physical3nmModel) : ℝ :=
  (vowJouleMult * m.T_alg) / faPerTWh

/-- Two-Phase `MNT4-753` (`1 EB`) online Stage-1 energy in `kWh`. -/
noncomputable def mnt4_753OnlineEnergyKWh (m : MNT4_753At1EBModel) : ℝ :=
  (m.M_E_on * m.T_on_1eb) / faPerKWh

theorem rsa2048_3nm_physical_bounds :
    (141 : ℝ) / 10 ≤ rsa2048EnergyTWh HEURISTIC_rsa2048_3nm_physical_model ∧
    223 ≤ rsa2048WaferYears HEURISTIC_rsa2048_3nm_physical_model := by
  set m := HEURISTIC_rsa2048_3nm_physical_model
  constructor
  · unfold rsa2048EnergyTWh sieveJouleMult bwLAJouleMult faPerTWh
    have hs := m.hT_sieve_E_ge
    have hl := m.hT_LA_E_ge
    rw [le_div_iff₀ (by positivity)]
    linarith
  · unfold rsa2048WaferYears
    linarith [m.hW_sieve_wy_ge, m.hW_LA_wy_ge]

theorem rsa4096_3nm_physical_and_bw_wall_bounds :
    (107 : ℝ) / 100 * (10 : ℝ) ^ (13 : ℕ) ≤ rsa4096EnergyTWh HEURISTIC_rsa4096_3nm_physical_model ∧
    (18 : ℝ) / 10 * (10 : ℝ) ^ (14 : ℕ) ≤ rsa4096WaferYears HEURISTIC_rsa4096_3nm_physical_model ∧
    1 < rsa4096SerialBWYears HEURISTIC_rsa4096_3nm_physical_model := by
  set m := HEURISTIC_rsa4096_3nm_physical_model
  refine ⟨?_, ?_, ?_⟩
  · unfold rsa4096EnergyTWh sieveJouleMult bwLAJouleMult faPerTWh
    have hs := m.hT_sieve_E_ge
    have hl := m.hT_LA_E_ge
    rw [le_div_iff₀ (by positivity)]
    linarith
  · unfold rsa4096WaferYears
    linarith [m.hW_sieve_wy_ge, m.hW_LA_wy_ge]
  · unfold rsa4096SerialBWYears cyclesPerYear1p5GHz
    have hpow : (2 : ℝ) ^ (55 : ℕ) * ((7 : ℝ) / 5) ≤ (2 : ℝ) ^ ((1111 : ℝ) / 20) := by
      have h0 := rpow_two_add_div_ge (m := 55) (k := 1) (n := 2) (c := (7 : ℝ) / 5)
        (by norm_num) (by norm_num)
      have hmon : (2 : ℝ) ^ (((55 : ℕ) : ℝ) + ((1 : ℕ) : ℝ) / ((2 : ℕ) : ℝ)) ≤
          (2 : ℝ) ^ ((1111 : ℝ) / 20) :=
        Real.rpow_le_rpow_of_exponent_le (by norm_num : (1 : ℝ) ≤ 2) (by norm_num)
      exact h0.trans hmon
    have hseq := hpow.trans m.hN_seq_bw_ge
    rw [lt_div_iff₀ (by positivity)]
    linarith [show 1 * ((15 : ℝ) / 10 * (10 : ℝ) ^ (9 : ℕ) * 31557600) <
        (2 : ℝ) ^ (55 : ℕ) * ((7 : ℝ) / 5) by norm_num]

theorem ed25519_3nm_physical_bounds :
    ed25519EnergyTWh HEURISTIC_ed25519_3nm_physical_model ≤
      (86 : ℝ) / 10 * (10 : ℝ) ^ (12 : ℕ) ∧
    HEURISTIC_ed25519_3nm_physical_model.W_wy ≤
      (92 : ℝ) / 10 * (10 : ℝ) ^ (13 : ℕ) := by
  set m := HEURISTIC_ed25519_3nm_physical_model
  refine ⟨?_, m.hW_wy_le⟩
  unfold ed25519EnergyTWh vowJouleMult faPerTWh
  have hfifth : (2 : ℝ) ^ ((1 : ℝ) / 5) ≤ (23 : ℝ) / 20 := by
    have hp5 : ((2 : ℝ) ^ ((1 : ℝ) / 5)) ^ (5 : ℕ) ≤ ((23 : ℝ) / 20) ^ (5 : ℕ) := by
      rw [← Real.rpow_natCast ((2 : ℝ) ^ ((1 : ℝ) / 5)) 5,
        ← Real.rpow_mul (by norm_num : (0 : ℝ) ≤ 2)]
      have hexp : ((1 : ℝ) / 5) * ((5 : ℕ) : ℝ) = 1 := by norm_num
      rw [hexp, Real.rpow_one]
      norm_num
    exact le_of_pow_le_pow_left₀ (by norm_num : 5 ≠ 0) (by positivity) hp5
  have hT_bound : m.T_alg ≤ (2 : ℝ) ^ (143 : ℕ) * ((23 : ℝ) / 20) := by
    have hmon : (2 : ℝ) ^ ((14319 : ℝ) / 100) ≤ (2 : ℝ) ^ ((143 : ℝ) + (1 : ℝ) / 5) :=
      Real.rpow_le_rpow_of_exponent_le (by norm_num : (1 : ℝ) ≤ 2) (by norm_num)
    rw [Real.rpow_add (by norm_num : (0 : ℝ) < 2),
      show ((143 : ℝ)) = ((143 : ℕ) : ℝ) by norm_num, Real.rpow_natCast] at hmon
    exact m.hT_alg_le.trans (hmon.trans (mul_le_mul_of_nonneg_left hfifth (by positivity)))
  rw [div_le_iff₀ (by positivity)]
  have hnum :
      (106 : ℝ) / 100 * ((2 : ℝ) ^ (143 : ℕ) * ((23 : ℝ) / 20)) ≤
        (86 : ℝ) / 10 * (10 : ℝ) ^ (12 : ℕ) * ((8 : ℝ) / 5 * (10 : ℝ) ^ (30 : ℕ)) := by
    norm_num
  linarith

/-- **Headline 3nm Inversion Theorem (`126` Theorem 1.1(3)):**
1-shot `RSA-4096` strictly exceeds Zero-DRAM `Ed25519` in **both** physical energy (`TWh`) and
silicon wafer-years (`wy`). -/
theorem rsa4096_strictly_exceeds_ed25519_in_twh_and_wy :
    ed25519EnergyTWh HEURISTIC_ed25519_3nm_physical_model <
      rsa4096EnergyTWh HEURISTIC_rsa4096_3nm_physical_model ∧
    HEURISTIC_ed25519_3nm_physical_model.W_wy <
      rsa4096WaferYears HEURISTIC_rsa4096_3nm_physical_model := by
  have hR := rsa4096_3nm_physical_and_bw_wall_bounds
  have hE := ed25519_3nm_physical_bounds
  constructor
  · have hsep : (86 : ℝ) / 10 * (10 : ℝ) ^ (12 : ℕ) < (107 : ℝ) / 100 * (10 : ℝ) ^ (13 : ℕ) := by
      norm_num
    linarith [hE.1, hR.1, hsep]
  · have hsep : (92 : ℝ) / 10 * (10 : ℝ) ^ (13 : ℕ) < (18 : ℝ) / 10 * (10 : ℝ) ^ (14 : ℕ) := by
      norm_num
    linarith [hE.2, hR.2.1, hsep]

/-- **Storage-Capped `RSA-8192` (`1 PB`), `MNT4-753` (`1 PB` vs `1 EB`), & `CL-2048` vs `Chia VDF-2048`
(`126` Theorem 1.2(1),(3)):** -/
theorem storage_capped_rsa8192_mnt4_and_cl_vs_chia_heuristic :
    eFA_fJ = (9 : ℝ) / 4 ∧
    (HEURISTIC_rsa8192_1pb_ecm_vs_gnfs_model.T_ecm_zero_ram ≤ (2 : ℝ) ^ ((3228 : ℝ) / 10) ∧
      (2 : ℝ) ^ (360 : ℝ) ≤ HEURISTIC_rsa8192_1pb_ecm_vs_gnfs_model.T_gnfs_1pb ∧
      HEURISTIC_rsa8192_1pb_ecm_vs_gnfs_model.T_ecm_zero_ram <
        HEURISTIC_rsa8192_1pb_ecm_vs_gnfs_model.T_gnfs_1pb) ∧
    ((2 : ℝ) ^ (120 : ℝ) < HEURISTIC_mnt4_753_1eb_physical_model.T_1pb ∧
      HEURISTIC_mnt4_753_1eb_physical_model.T_pre_1eb ≤ (2 : ℝ) ^ (120 : ℝ) ∧
      HEURISTIC_mnt4_753_1eb_physical_model.T_on_1eb ≤ (2 : ℝ) ^ ((651 : ℝ) / 10) ∧
      mnt4_753OnlineEnergyKWh HEURISTIC_mnt4_753_1eb_physical_model ≤ (31 : ℝ) / 100) ∧
    (HEURISTIC_cl2048_vs_chia_vdf2048_model.W_cl_wy ≤ 2 ∧
      HEURISTIC_cl2048_vs_chia_vdf2048_model.E_cl_GWh ≤ (22 : ℝ) / 100 ∧
      HEURISTIC_cl2048_vs_chia_vdf2048_model.T_cl_on_1eb ≤ (2 : ℝ) ^ ((435 : ℝ) / 10) ∧
      (2 : ℝ) ^ ((1319 : ℝ) / 10) ≤ HEURISTIC_cl2048_vs_chia_vdf2048_model.T_chia_epoch ∧
      (2 : ℝ) ^ (120 : ℝ) < HEURISTIC_cl2048_vs_chia_vdf2048_model.T_chia_epoch) := by
  set r8 := HEURISTIC_rsa8192_1pb_ecm_vs_gnfs_model
  set mnt := HEURISTIC_mnt4_753_1eb_physical_model
  set clv := HEURISTIC_cl2048_vs_chia_vdf2048_model
  have hr8_lt : r8.T_ecm_zero_ram < r8.T_gnfs_1pb :=
    lt_of_le_of_lt r8.hT_ecm_le (lt_of_lt_of_le (rpow_two_lt (by norm_num)) r8.hT_gnfs_1pb_ge)
  have hmnt_kill : (2 : ℝ) ^ (120 : ℝ) < mnt.T_1pb :=
    lt_of_lt_of_le (rpow_two_lt (by norm_num)) mnt.hT_1pb_ge
  have hmnt_pre : mnt.T_pre_1eb ≤ (2 : ℝ) ^ (120 : ℝ) :=
    mnt.hT_pre_1eb_le.trans
      (Real.rpow_le_rpow_of_exponent_le (by norm_num : (1 : ℝ) ≤ 2) (by norm_num))
  have hmnt_kwh : mnt4_753OnlineEnergyKWh mnt ≤ (31 : ℝ) / 100 := by
    unfold mnt4_753OnlineEnergyKWh faPerKWh
    have htenth : (2 : ℝ) ^ ((1 : ℝ) / 10) ≤ (27 : ℝ) / 25 := by
      have hp10 : ((2 : ℝ) ^ ((1 : ℝ) / 10)) ^ (10 : ℕ) ≤ ((27 : ℝ) / 25) ^ (10 : ℕ) := by
        rw [← Real.rpow_natCast ((2 : ℝ) ^ ((1 : ℝ) / 10)) 10,
          ← Real.rpow_mul (by norm_num : (0 : ℝ) ≤ 2)]
        have hexp : ((1 : ℝ) / 10) * ((10 : ℕ) : ℝ) = 1 := by norm_num
        rw [hexp, Real.rpow_one]
        norm_num
      exact le_of_pow_le_pow_left₀ (by norm_num : 10 ≠ 0) (by positivity) hp10
    have h651 : mnt.T_on_1eb ≤ (2 : ℝ) ^ (65 : ℕ) * ((27 : ℝ) / 25) := by
      have hsplit : (651 : ℝ) / 10 = ((65 : ℕ) : ℝ) + (1 : ℝ) / 10 := by norm_num
      have hpow : (2 : ℝ) ^ ((651 : ℝ) / 10) ≤ (2 : ℝ) ^ (65 : ℕ) * ((27 : ℝ) / 25) := by
        rw [hsplit, Real.rpow_add (by norm_num : (0 : ℝ) < 2), Real.rpow_natCast]
        exact mul_le_mul_of_nonneg_left htenth (by positivity)
      exact mnt.hT_on_1eb_le.trans hpow
    have hprod : mnt.M_E_on * mnt.T_on_1eb ≤
        ((124 : ℝ) / 10) * ((2 : ℝ) ^ (65 : ℕ) * ((27 : ℝ) / 25)) :=
      mul_le_mul mnt.hM_E_on_le h651 mnt.hT_on_1eb_nonneg (mnt.hM_E_on_nonneg.trans mnt.hM_E_on_le)
    rw [div_le_iff₀ (by positivity)]
    have hnum :
        ((124 : ℝ) / 10) * ((2 : ℝ) ^ (65 : ℕ) * ((27 : ℝ) / 25)) ≤
          (31 : ℝ) / 100 * ((8 : ℝ) / 5 * (10 : ℝ) ^ (21 : ℕ)) := by
      norm_num
    linarith
  have hchia_gt : (2 : ℝ) ^ (120 : ℝ) < clv.T_chia_epoch :=
    lt_of_lt_of_le (rpow_two_lt (by norm_num)) clv.hT_chia_epoch_ge
  exact ⟨rfl,
    ⟨r8.hT_ecm_le, r8.hT_gnfs_1pb_ge, hr8_lt⟩,
    ⟨hmnt_kill, hmnt_pre, mnt.hT_on_1eb_le, hmnt_kwh⟩,
    ⟨clv.hW_cl_wy_le, clv.hE_cl_GWh_le, clv.hT_cl_on_1eb_le, clv.hT_chia_epoch_ge, hchia_gt⟩⟩

end Classiquant.PhysicalSub120.ConcreteBlueprint
