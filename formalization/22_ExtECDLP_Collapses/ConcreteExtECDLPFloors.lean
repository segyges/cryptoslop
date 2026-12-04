import Mathlib.Analysis.SpecialFunctions.Pow.Real
import Mathlib.Tactic
import «21_ExtECDLP_Heuristics»

/-!
# ClassiQuant Folder `20` — Concrete 256-Bit Extension-Field `ECDLP` ASIC Floors

Formalizes the concrete calibrated dedicated-ASIC cost ceilings and Branch `59` speedup gaps
for the three 256-bit extension-field `ECDLP` collapse regimes from Branches `95` and `96`,
consuming the explicitly flagged `HEURISTIC_*` hardware/splitting models in
`«21_ExtECDLP_Heuristics»`:

1. `gls256_m4_asic_floor`: Quartic `GLS-256` (`m = 4`) Kani + Recillas genus-`4` coplanar-pencil
   `2-LP` ASIC floor `≤ 2^102`, beating Branch `59`'s `≥ 2^131` baseline by `≥ 29` bits.
2. `quartic_g3_m36_asic_floor`: `m = 3` / `m = 6` smooth plane quartic (`g = 3`, `Diem 2006`
   `2-LP`) ASIC floor `≤ 2^106`, beating Branch `59`'s `≥ 2^(1426/10)` baseline by `≥ 36.6` bits.
3. `twisted_edwards_m5_asic_floor`: `m = 5` Twisted-Edwards intrinsic Klein-ring `K₅`
   `F4-Trace` `0-LP` ASIC floor `≤ 2^(1162/10)`, beating Branch `59`'s `≥ 2^(1328/10)` baseline
   by `≥ 16.6` bits.
-/

namespace Classiquant.ExtECDLP.Collapses.ConcreteExtECDLPFloors

open Classiquant.ExtECDLP.Heuristics

/-! ### Helper Small-Integer `rpow` Lemmas -/

private lemma rpow_two_sq (a : ℝ) : ((2 : ℝ) ^ a) ^ (2 : ℕ) = (2 : ℝ) ^ (a + a) := by
  rw [sq, ← Real.rpow_add (by norm_num : (0 : ℝ) < 2)]

private lemma rpow_two_four_fifths_le : (2 : ℝ) ^ ((4 : ℝ) / 5) ≤ (7 : ℝ) / 4 := by
  apply le_of_pow_le_pow_left₀ (by norm_num : (5 : ℕ) ≠ 0) (by norm_num : (0 : ℝ) ≤ (7 : ℝ) / 4)
  have hpow : ((2 : ℝ) ^ ((4 : ℝ) / 5)) ^ (5 : ℕ) = 16 := by
    rw [← Real.rpow_natCast, ← Real.rpow_mul (by norm_num : (0 : ℝ) ≤ 2)]
    rw [show ((4 : ℝ) / 5) * ((5 : ℕ) : ℝ) = ((4 : ℕ) : ℝ) by norm_num, Real.rpow_natCast]
    norm_num
  rw [hpow]
  norm_num

private lemma rpow_two_two_fifths_ge : (13 : ℝ) / 10 ≤ (2 : ℝ) ^ ((2 : ℝ) / 5) := by
  apply le_of_pow_le_pow_left₀ (by norm_num : (5 : ℕ) ≠ 0)
    (Real.rpow_nonneg (by norm_num : (0 : ℝ) ≤ 2) _)
  have hpow : ((2 : ℝ) ^ ((2 : ℝ) / 5)) ^ (5 : ℕ) = 4 := by
    rw [← Real.rpow_natCast, ← Real.rpow_mul (by norm_num : (0 : ℝ) ≤ 2)]
    rw [show ((2 : ℝ) / 5) * ((5 : ℕ) : ℝ) = ((2 : ℕ) : ℝ) by norm_num, Real.rpow_natCast]
    norm_num
  rw [hpow]
  norm_num

/-! ### Concrete Calibrated ASIC Total Cost Definitions -/

noncomputable def gls256_m4_asic_total : ℝ :=
  let M := HEURISTIC_gls256_m4_kani_recillas_asic
  M.N_proj * M.c_proj + M.c_bw * M.w_eff * M.B_add * M.N_filt ^ (2 : ℕ) + M.T_overhead

noncomputable def quartic_g3_m36_asic_total : ℝ :=
  let M := HEURISTIC_quartic_g3_m36_asic
  M.N_lines * M.c_line + M.c_bw * M.w_eff * M.B_add * M.N_filt ^ (2 : ℕ) + M.T_overhead

noncomputable def twisted_edwards_m5_asic_total : ℝ :=
  let M := HEURISTIC_twisted_edwards_m5_klein_asic
  M.K_trials * M.c_dec_mults * M.M_bit_asic +
    M.c_bw * M.w_dlp * M.N_bits * M.B_core ^ (2 : ℕ) + M.T_overhead

/-! ### Concrete ASIC Floor and Branch `59` Speedup Theorems -/

theorem gls256_m4_asic_floor :
    gls256_m4_asic_total ≤ (2 : ℝ) ^ (102 : ℝ) ∧
    gls256_m4_asic_total * (2 : ℝ) ^ (29 : ℝ) ≤
      HEURISTIC_gls256_m4_kani_recillas_asic.T_br59_baseline := by
  set M := HEURISTIC_gls256_m4_kani_recillas_asic
  have hB : 0 ≤ (2 : ℝ) ^ (90 : ℝ) := Real.rpow_nonneg (by norm_num : (0 : ℝ) ≤ 2) _
  have h2_6 : (2 : ℝ) ^ (6 : ℝ) = 64 := by
    rw [show (6 : ℝ) = ((6 : ℕ) : ℝ) by norm_num, Real.rpow_natCast]; norm_num
  have h2_9 : (2 : ℝ) ^ (9 : ℝ) = 512 := by
    rw [show (9 : ℝ) = ((9 : ℕ) : ℝ) by norm_num, Real.rpow_natCast]; norm_num
  have h2_12 : (2 : ℝ) ^ (12 : ℝ) = 4096 := by
    rw [show (12 : ℝ) = ((12 : ℕ) : ℝ) by norm_num, Real.rpow_natCast]; norm_num
  have ht1 : M.N_proj * M.c_proj ≤ 2688 * (2 : ℝ) ^ (90 : ℝ) := by
    have hmul :
        M.N_proj * M.c_proj ≤ (3 * (2 : ℝ) ^ (85 : ℝ)) * (2 : ℝ) ^ ((74 : ℝ) / 5) :=
      mul_le_mul M.hN_proj_le M.hc_proj_le M.hc_proj_nonneg
        (mul_nonneg (by norm_num) (Real.rpow_nonneg (by norm_num : (0 : ℝ) ≤ 2) _))
    refine hmul.trans ?_
    calc
      (3 * (2 : ℝ) ^ (85 : ℝ)) * (2 : ℝ) ^ ((74 : ℝ) / 5)
          = 3 * ((2 : ℝ) ^ (85 : ℝ) * (2 : ℝ) ^ ((74 : ℝ) / 5)) := by ring
      _ = 3 * (2 : ℝ) ^ ((85 : ℝ) + (74 : ℝ) / 5) := by
            rw [← Real.rpow_add (by norm_num : (0 : ℝ) < 2)]
      _ = 3 * (2 : ℝ) ^ (((90 : ℝ) + (9 : ℝ)) + (4 : ℝ) / 5) := by
            rw [show (85 : ℝ) + (74 : ℝ) / 5 = ((90 : ℝ) + (9 : ℝ)) + (4 : ℝ) / 5 by norm_num]
      _ = 3 * (((2 : ℝ) ^ (90 : ℝ) * (2 : ℝ) ^ (9 : ℝ)) * (2 : ℝ) ^ ((4 : ℝ) / 5)) := by
            rw [Real.rpow_add (by norm_num : (0 : ℝ) < 2),
                Real.rpow_add (by norm_num : (0 : ℝ) < 2)]
      _ = (3 * 512 * (2 : ℝ) ^ (90 : ℝ)) * (2 : ℝ) ^ ((4 : ℝ) / 5) := by
            rw [h2_9]; ring
      _ ≤ (3 * 512 * (2 : ℝ) ^ (90 : ℝ)) * ((7 : ℝ) / 4) :=
            mul_le_mul_of_nonneg_left rpow_two_four_fifths_le (mul_nonneg (by norm_num) hB)
      _ = 2688 * (2 : ℝ) ^ (90 : ℝ) := by ring
  have ht2 :
      M.c_bw * M.w_eff * M.B_add * M.N_filt ^ (2 : ℕ) ≤ 1320 * (2 : ℝ) ^ (90 : ℝ) := by
    have h12 : M.c_bw * M.w_eff ≤ ((33 : ℝ) / 16) * 160 :=
      mul_le_mul M.hc_bw_le M.hw_eff_le M.hw_eff_nonneg (by norm_num)
    have h123 : M.c_bw * M.w_eff * M.B_add ≤ ((33 : ℝ) / 16) * 160 * 256 :=
      mul_le_mul h12 M.hB_add_le M.hB_add_nonneg (by norm_num)
    have h4 : M.N_filt ^ (2 : ℕ) ≤ ((2 : ℝ) ^ (42 : ℝ)) ^ (2 : ℕ) :=
      pow_le_pow_left₀ M.hN_filt_nonneg M.hN_filt_le 2
    have hmul :
        M.c_bw * M.w_eff * M.B_add * M.N_filt ^ (2 : ℕ) ≤
          ((33 : ℝ) / 16) * 160 * 256 * ((2 : ℝ) ^ (42 : ℝ)) ^ (2 : ℕ) :=
      mul_le_mul h123 h4 (sq_nonneg M.N_filt) (by norm_num)
    have h84 : (2 : ℝ) ^ (84 : ℝ) * 64 = (2 : ℝ) ^ (90 : ℝ) := by
      rw [← h2_6, ← Real.rpow_add (by norm_num : (0 : ℝ) < 2),
          show (84 : ℝ) + 6 = 90 by norm_num]
    refine hmul.trans ?_
    rw [rpow_two_sq, show (42 : ℝ) + 42 = 84 by norm_num]
    linarith
  have ht3 : M.T_overhead ≤ (2 : ℝ) ^ (90 : ℝ) := M.hT_overhead_le
  have hfloor : gls256_m4_asic_total ≤ (2 : ℝ) ^ (102 : ℝ) := by
    change M.N_proj * M.c_proj + M.c_bw * M.w_eff * M.B_add * M.N_filt ^ (2 : ℕ) + M.T_overhead ≤
      (2 : ℝ) ^ (102 : ℝ)
    have h4096 : 4096 * (2 : ℝ) ^ (90 : ℝ) = (2 : ℝ) ^ (102 : ℝ) := by
      rw [← h2_12, ← Real.rpow_add (by norm_num : (0 : ℝ) < 2),
          show (12 : ℝ) + 90 = 102 by norm_num]
    linarith
  refine ⟨hfloor, ?_⟩
  calc
    gls256_m4_asic_total * (2 : ℝ) ^ (29 : ℝ)
        ≤ (2 : ℝ) ^ (102 : ℝ) * (2 : ℝ) ^ (29 : ℝ) :=
          mul_le_mul_of_nonneg_right hfloor (Real.rpow_nonneg (by norm_num : (0 : ℝ) ≤ 2) _)
    _ = (2 : ℝ) ^ (131 : ℝ) := by
          rw [← Real.rpow_add (by norm_num : (0 : ℝ) < 2),
              show (102 : ℝ) + 29 = 131 by norm_num]
    _ ≤ M.T_br59_baseline := M.hT_br59_ge

theorem quartic_g3_m36_asic_floor :
    quartic_g3_m36_asic_total ≤ (2 : ℝ) ^ (106 : ℝ) ∧
    quartic_g3_m36_asic_total * (2 : ℝ) ^ ((366 : ℝ) / 10) ≤
      HEURISTIC_quartic_g3_m36_asic.T_br59_baseline := by
  set M := HEURISTIC_quartic_g3_m36_asic
  have hB : 0 ≤ (2 : ℝ) ^ (86 : ℝ) := Real.rpow_nonneg (by norm_num : (0 : ℝ) ≤ 2) _
  have h2_2 : (2 : ℝ) ^ (2 : ℝ) = 4 := by
    rw [show (2 : ℝ) = ((2 : ℕ) : ℝ) by norm_num, Real.rpow_natCast]; norm_num
  have h2_6 : (2 : ℝ) ^ (6 : ℝ) = 64 := by
    rw [show (6 : ℝ) = ((6 : ℕ) : ℝ) by norm_num, Real.rpow_natCast]; norm_num
  have h2_20 : (2 : ℝ) ^ (20 : ℝ) = 1048576 := by
    rw [show (20 : ℝ) = ((20 : ℕ) : ℝ) by norm_num, Real.rpow_natCast]; norm_num
  have ht1 : M.N_lines * M.c_line ≤ 1026270 * (2 : ℝ) ^ (86 : ℝ) := by
    have hmul :
        M.N_lines * M.c_line ≤ ((189 : ℝ) / 100 * (2 : ℝ) ^ (86 : ℝ)) * 543000 :=
      mul_le_mul M.hN_lines_le M.hc_line_le M.hc_line_nonneg
        (mul_nonneg (by norm_num) hB)
    linarith
  have ht2 :
      M.c_bw * M.w_eff * M.B_add * M.N_filt ^ (2 : ℕ) ≤
        ((202836480 : ℝ) / 10000) * (2 : ℝ) ^ (86 : ℝ) := by
    have h12 : M.c_bw * M.w_eff ≤ ((33 : ℝ) / 16) * 160 :=
      mul_le_mul M.hc_bw_le M.hw_eff_le M.hw_eff_nonneg (by norm_num)
    have h123 : M.c_bw * M.w_eff * M.B_add ≤ ((33 : ℝ) / 16) * 160 * 256 :=
      mul_le_mul h12 M.hB_add_le M.hB_add_nonneg (by norm_num)
    have h4 : M.N_filt ^ (2 : ℕ) ≤ ((98 : ℝ) / 100 * (2 : ℝ) ^ (42 : ℝ)) ^ (2 : ℕ) :=
      pow_le_pow_left₀ M.hN_filt_nonneg M.hN_filt_le 2
    have hmul :
        M.c_bw * M.w_eff * M.B_add * M.N_filt ^ (2 : ℕ) ≤
          ((33 : ℝ) / 16) * 160 * 256 * ((98 : ℝ) / 100 * (2 : ℝ) ^ (42 : ℝ)) ^ (2 : ℕ) :=
      mul_le_mul h123 h4 (sq_nonneg M.N_filt) (by norm_num)
    have h84 : (2 : ℝ) ^ (84 : ℝ) * 4 = (2 : ℝ) ^ (86 : ℝ) := by
      rw [← h2_2, ← Real.rpow_add (by norm_num : (0 : ℝ) < 2),
          show (84 : ℝ) + 2 = 86 by norm_num]
    refine hmul.trans ?_
    rw [mul_pow, show ((98 : ℝ) / 100) ^ (2 : ℕ) = (9604 : ℝ) / 10000 by norm_num,
        rpow_two_sq, show (42 : ℝ) + 42 = 84 by norm_num]
    linarith
  have ht3 : M.T_overhead ≤ 64 * (2 : ℝ) ^ (86 : ℝ) := by
    have h92 : (2 : ℝ) ^ (92 : ℝ) = 64 * (2 : ℝ) ^ (86 : ℝ) := by
      rw [← h2_6, ← Real.rpow_add (by norm_num : (0 : ℝ) < 2),
          show (6 : ℝ) + 86 = 92 by norm_num]
    linarith [M.hT_overhead_le]
  have hfloor : quartic_g3_m36_asic_total ≤ (2 : ℝ) ^ (106 : ℝ) := by
    change M.N_lines * M.c_line + M.c_bw * M.w_eff * M.B_add * M.N_filt ^ (2 : ℕ) + M.T_overhead ≤
      (2 : ℝ) ^ (106 : ℝ)
    have h1048576 : 1048576 * (2 : ℝ) ^ (86 : ℝ) = (2 : ℝ) ^ (106 : ℝ) := by
      rw [← h2_20, ← Real.rpow_add (by norm_num : (0 : ℝ) < 2),
          show (20 : ℝ) + 86 = 106 by norm_num]
    linarith
  refine ⟨hfloor, ?_⟩
  calc
    quartic_g3_m36_asic_total * (2 : ℝ) ^ ((366 : ℝ) / 10)
        ≤ (2 : ℝ) ^ (106 : ℝ) * (2 : ℝ) ^ ((366 : ℝ) / 10) :=
          mul_le_mul_of_nonneg_right hfloor (Real.rpow_nonneg (by norm_num : (0 : ℝ) ≤ 2) _)
    _ = (2 : ℝ) ^ ((1426 : ℝ) / 10) := by
          rw [← Real.rpow_add (by norm_num : (0 : ℝ) < 2),
              show (106 : ℝ) + (366 : ℝ) / 10 = (1426 : ℝ) / 10 by norm_num]
    _ ≤ M.T_br59_baseline := M.hT_br59_ge

theorem twisted_edwards_m5_asic_floor :
    twisted_edwards_m5_asic_total ≤ (2 : ℝ) ^ ((1162 : ℝ) / 10) ∧
    twisted_edwards_m5_asic_total * (2 : ℝ) ^ ((166 : ℝ) / 10) ≤
      HEURISTIC_twisted_edwards_m5_klein_asic.T_br59_baseline := by
  set M := HEURISTIC_twisted_edwards_m5_klein_asic
  have hB : 0 ≤ (2 : ℝ) ^ ((524 : ℝ) / 5) := Real.rpow_nonneg (by norm_num : (0 : ℝ) ≤ 2) _
  have h2_4 : (2 : ℝ) ^ (4 : ℝ) = 16 := by
    rw [show (4 : ℝ) = ((4 : ℕ) : ℝ) by norm_num, Real.rpow_natCast]; norm_num
  have h2_8 : (2 : ℝ) ^ (8 : ℝ) = 256 := by
    rw [show (8 : ℝ) = ((8 : ℕ) : ℝ) by norm_num, Real.rpow_natCast]; norm_num
  have h2_11 : (2 : ℝ) ^ (11 : ℝ) = 2048 := by
    rw [show (11 : ℝ) = ((11 : ℕ) : ℝ) by norm_num, Real.rpow_natCast]; norm_num
  have ht1 :
      M.K_trials * M.c_dec_mults * M.M_bit_asic ≤
        ((15 : ℝ) / 16 * 2622) * (2 : ℝ) ^ ((524 : ℝ) / 5) := by
    have h12 :
        M.K_trials * M.c_dec_mults ≤
          ((15 : ℝ) / 16 * (2 : ℝ) ^ ((316 : ℝ) / 5)) * (2 : ℝ) ^ ((208 : ℝ) / 5) :=
      mul_le_mul M.hK_trials_le M.hc_dec_mults_le M.hc_dec_mults_nonneg
        (mul_nonneg (by norm_num) (Real.rpow_nonneg (by norm_num : (0 : ℝ) ≤ 2) _))
    have h123 :
        M.K_trials * M.c_dec_mults * M.M_bit_asic ≤
          (((15 : ℝ) / 16 * (2 : ℝ) ^ ((316 : ℝ) / 5)) * (2 : ℝ) ^ ((208 : ℝ) / 5)) * 2622 :=
      mul_le_mul h12 M.hM_bit_asic_le M.hM_bit_asic_nonneg
        (mul_nonneg
          (mul_nonneg (by norm_num) (Real.rpow_nonneg (by norm_num : (0 : ℝ) ≤ 2) _))
          (Real.rpow_nonneg (by norm_num : (0 : ℝ) ≤ 2) _))
    refine h123.trans_eq ?_
    calc
      (((15 : ℝ) / 16 * (2 : ℝ) ^ ((316 : ℝ) / 5)) * (2 : ℝ) ^ ((208 : ℝ) / 5)) * 2622
          = ((15 : ℝ) / 16 * 2622) *
              ((2 : ℝ) ^ ((316 : ℝ) / 5) * (2 : ℝ) ^ ((208 : ℝ) / 5)) := by ring
      _ = ((15 : ℝ) / 16 * 2622) * (2 : ℝ) ^ ((524 : ℝ) / 5) := by
            rw [← Real.rpow_add (by norm_num : (0 : ℝ) < 2),
                show (316 : ℝ) / 5 + (208 : ℝ) / 5 = (524 : ℝ) / 5 by norm_num]
  have ht2 :
      M.c_bw * M.w_dlp * M.N_bits * M.B_core ^ (2 : ℕ) ≤
        ((33 : ℝ) * 40 / 16) * (2 : ℝ) ^ ((524 : ℝ) / 5) := by
    have h12 : M.c_bw * M.w_dlp ≤ ((33 : ℝ) / 16) * 40 :=
      mul_le_mul M.hc_bw_le M.hw_dlp_le M.hw_dlp_nonneg (by norm_num)
    have h123 : M.c_bw * M.w_dlp * M.N_bits ≤ ((33 : ℝ) / 16) * 40 * 256 :=
      mul_le_mul h12 M.hN_bits_le M.hN_bits_nonneg (by norm_num)
    have h4 : M.B_core ^ (2 : ℕ) ≤ ((2 : ℝ) ^ ((241 : ℝ) / 5)) ^ (2 : ℕ) :=
      pow_le_pow_left₀ M.hB_core_nonneg M.hB_core_le 2
    have hmul :
        M.c_bw * M.w_dlp * M.N_bits * M.B_core ^ (2 : ℕ) ≤
          ((33 : ℝ) / 16) * 40 * 256 * ((2 : ℝ) ^ ((241 : ℝ) / 5)) ^ (2 : ℕ) :=
      mul_le_mul h123 h4 (sq_nonneg M.B_core) (by norm_num)
    have h482 : (2 : ℝ) ^ ((482 : ℝ) / 5) * 256 ≤ (2 : ℝ) ^ ((524 : ℝ) / 5) := by
      rw [← h2_8, ← Real.rpow_add (by norm_num : (0 : ℝ) < 2)]
      exact Real.rpow_le_rpow_of_exponent_le (by norm_num : (1 : ℝ) ≤ 2)
        (by norm_num : (482 : ℝ) / 5 + 8 ≤ (524 : ℝ) / 5)
    refine hmul.trans ?_
    rw [rpow_two_sq, show (241 : ℝ) / 5 + (241 : ℝ) / 5 = (482 : ℝ) / 5 by norm_num]
    linarith
  have ht3 : M.T_overhead ≤ ((1 : ℝ) / 16) * (2 : ℝ) ^ ((524 : ℝ) / 5) := by
    have h100 : (2 : ℝ) ^ (100 : ℝ) * 16 ≤ (2 : ℝ) ^ ((524 : ℝ) / 5) := by
      rw [← h2_4, ← Real.rpow_add (by norm_num : (0 : ℝ) < 2)]
      exact Real.rpow_le_rpow_of_exponent_le (by norm_num : (1 : ℝ) ≤ 2)
        (by norm_num : (100 : ℝ) + 4 ≤ (524 : ℝ) / 5)
    linarith [M.hT_overhead_le]
  have hfloor : twisted_edwards_m5_asic_total ≤ (2 : ℝ) ^ ((1162 : ℝ) / 10) := by
    change M.K_trials * M.c_dec_mults * M.M_bit_asic +
      M.c_bw * M.w_dlp * M.N_bits * M.B_core ^ (2 : ℕ) + M.T_overhead ≤
      (2 : ℝ) ^ ((1162 : ℝ) / 10)
    have hsum :
        M.K_trials * M.c_dec_mults * M.M_bit_asic +
          M.c_bw * M.w_dlp * M.N_bits * M.B_core ^ (2 : ℕ) + M.T_overhead ≤
          2048 * ((13 : ℝ) / 10) * (2 : ℝ) ^ ((524 : ℝ) / 5) := by
      linarith
    refine hsum.trans ?_
    calc
      2048 * ((13 : ℝ) / 10) * (2 : ℝ) ^ ((524 : ℝ) / 5)
          = (2048 * (2 : ℝ) ^ ((524 : ℝ) / 5)) * ((13 : ℝ) / 10) := by ring
      _ ≤ (2048 * (2 : ℝ) ^ ((524 : ℝ) / 5)) * (2 : ℝ) ^ ((2 : ℝ) / 5) :=
            mul_le_mul_of_nonneg_left rpow_two_two_fifths_ge (mul_nonneg (by norm_num) hB)
      _ = ((2 : ℝ) ^ (11 : ℝ) * (2 : ℝ) ^ ((2 : ℝ) / 5)) * (2 : ℝ) ^ ((524 : ℝ) / 5) := by
            rw [h2_11]; ring
      _ = (2 : ℝ) ^ ((11 : ℝ) + (2 : ℝ) / 5 + (524 : ℝ) / 5) := by
            rw [← Real.rpow_add (by norm_num : (0 : ℝ) < 2),
                ← Real.rpow_add (by norm_num : (0 : ℝ) < 2)]
      _ = (2 : ℝ) ^ ((1162 : ℝ) / 10) := by
            rw [show (11 : ℝ) + (2 : ℝ) / 5 + (524 : ℝ) / 5 = (1162 : ℝ) / 10 by norm_num]
  refine ⟨hfloor, ?_⟩
  calc
    twisted_edwards_m5_asic_total * (2 : ℝ) ^ ((166 : ℝ) / 10)
        ≤ (2 : ℝ) ^ ((1162 : ℝ) / 10) * (2 : ℝ) ^ ((166 : ℝ) / 10) :=
          mul_le_mul_of_nonneg_right hfloor (Real.rpow_nonneg (by norm_num : (0 : ℝ) ≤ 2) _)
    _ = (2 : ℝ) ^ ((1328 : ℝ) / 10) := by
          rw [← Real.rpow_add (by norm_num : (0 : ℝ) < 2),
              show (1162 : ℝ) / 10 + (166 : ℝ) / 10 = (1328 : ℝ) / 10 by norm_num]
    _ ≤ M.T_br59_baseline := M.hT_br59_ge

end Classiquant.ExtECDLP.Collapses.ConcreteExtECDLPFloors
