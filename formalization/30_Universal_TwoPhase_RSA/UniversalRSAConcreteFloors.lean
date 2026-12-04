import «0_Prelude»
import «29_UniversalRSA_Heuristics»
import Mathlib.Analysis.SpecialFunctions.Pow.Real
import Mathlib.Tactic

/-!
# Concrete Heuristic Floors: Universal `Exp-Anchor`, Fermat-NTT Knee, Streaming `Batch-M`, & Multi-Prime `RSA`

**Tier D (`CalibratedHeuristics` — imports `29_UniversalRSA_Heuristics`):**
Exercises **100%** of the `HEURISTIC_*` declarations in `29_UniversalRSA_Heuristics.lean` to
machine-check the concrete dedicated-ASIC bit-operation floors across Branches `107`, `115`, `116`,
and `123`:

1. **Unconstrained Universal `Exp-Anchor` Online Floors (`107` Thm 1.1 & `116` Thm 3.1(3)):**
   - `RSA-2048` gradient-rebalanced (`m* = 1`) `≤ 2^89.5` and equal-cost `≤ 2^89.8`,
   - `RSA-3072 ≤ 2^108.9`, `RSA-4096 ≤ 2^124.4`, `RSA-6144 ≤ 2^149.7`, `RSA-8192 ≤ 2^170.3`.
2. **Gate-Exact 3-Tier Fermat-NTT Cascade & `RSA-8192` Hybrid-Knee Drop (`115` Thms 1 & 3):**
   - `fermatCascadeBitOps ≤ 2^23.87` FA bit-ops/survivor,
   - `hybridKneeTpre8192 ≤ 2^218.8`, achieving a `≥ 43.3`-bit (`2^43.3 ×`) reduction below
     `103` Full-Bucket `fullBucketTpre8192 ≥ 2^262.1`.
3. **Zero-Storage Unbounded-RAM Streaming `Batch-M` Floors (`123` Theorem 1(2)):**
   - `RSA-2048`: `< 2^98.5`/key for `M ≥ 2^34.5` and `≤ 2^97.1`/key for `M ≥ 2^37.0`,
   - `RSA-3072`: `< 2^120.0`/key for `M ≥ 2^30.9` and `≤ 2^116.6 < 2^120.0`/key for `M ≥ 2^37.0`.
4. **Multi-Prime `RSA` `EECM` vs. `GNFS` (`123` Theorem 2):**
   - `4-Prime RSA-2048`: `GNFS ≤ 2^98.5 < 2^102.07 ≤ EECM`,
   - `5-Prime` (`k* = 5`) breakthroughs: `RSA-2048 ≤ 2^90.85`, `RSA-3072 ≤ 2^112.94 < 2^120.0`,
     and `RSA-4096 ≤ 2^131.68` (strictly beating `GNFS` across all three sizes).
-/

namespace Classiquant.UniversalRSA.ConcreteFloors

open Classiquant.UniversalRSA.Heuristics

/-! ### Private Base-2 Rational-Multiplier Helpers -/

/-- If `c > 0`, `1 / c = q`, `a ≤ E - (k : ℝ) / (n : ℝ)`, and `c ^ n ≤ 2 ^ k` (`n > 0`),
then `(2 : ℝ) ^ a ≤ q * (2 : ℝ) ^ E`. -/
private lemma rpow_two_sub_le_frac {c q E a : ℝ} {k n : ℕ}
    (hn : 0 < n) (hc : 0 < c) (hq : 1 / c = q)
    (ha : a ≤ E - (k : ℝ) / (n : ℝ)) (hpow : c ^ n ≤ (2 : ℝ) ^ k) :
    (2 : ℝ) ^ a ≤ q * (2 : ℝ) ^ E := by
  have h1 : (2 : ℝ) ^ a ≤ (2 : ℝ) ^ (E - (k : ℝ) / (n : ℝ)) :=
    Real.rpow_le_rpow_of_exponent_le (by norm_num) ha
  have hc_le : c ≤ (2 : ℝ) ^ ((k : ℝ) / (n : ℝ)) :=
    Classiquant.Prelude.rpow_two_ge_of_pow_le hn hpow
  have hmul : c * (2 : ℝ) ^ (E - (k : ℝ) / (n : ℝ)) ≤ (2 : ℝ) ^ E := by
    calc
      c * (2 : ℝ) ^ (E - (k : ℝ) / (n : ℝ))
          ≤ (2 : ℝ) ^ ((k : ℝ) / (n : ℝ)) * (2 : ℝ) ^ (E - (k : ℝ) / (n : ℝ)) :=
            mul_le_mul_of_nonneg_right hc_le (by positivity)
      _ = (2 : ℝ) ^ (((k : ℝ) / (n : ℝ)) + (E - (k : ℝ) / (n : ℝ))) :=
            (Real.rpow_add (by norm_num : (0 : ℝ) < 2) _ _).symm
      _ = (2 : ℝ) ^ E := by congr 1; ring
  have hinv : (2 : ℝ) ^ (E - (k : ℝ) / (n : ℝ)) ≤ q * (2 : ℝ) ^ E := by
    rw [← hq, one_div, le_inv_mul_iff₀ hc]
    exact hmul
  exact h1.trans hinv

private lemma two_equal_halves_le {x y E : ℝ}
    (hx : x ≤ (2 : ℝ) ^ (E - 1)) (hy : y ≤ (2 : ℝ) ^ (E - 1)) :
    x + y ≤ (2 : ℝ) ^ E := by
  calc
    x + y ≤ 2 * (2 : ℝ) ^ (E - 1) := by linarith
    _ = (2 : ℝ) ^ (1 : ℝ) * (2 : ℝ) ^ (E - 1) := by rw [Real.rpow_one]
    _ = (2 : ℝ) ^ (1 + (E - 1)) := (Real.rpow_add (by norm_num : (0 : ℝ) < 2) _ _).symm
    _ = (2 : ℝ) ^ E := by congr 1; ring

private lemma div_le_rpow_two_sub {x a m M : ℝ}
    (hx : x ≤ (2 : ℝ) ^ a) (hM_pos : 0 < M) (hM : (2 : ℝ) ^ m ≤ M) :
    x / M ≤ (2 : ℝ) ^ (a - m) := by
  have hdiv : x / M ≤ (2 : ℝ) ^ a / M := div_le_div_of_nonneg_right hx hM_pos.le
  refine hdiv.trans ?_
  rw [div_le_iff₀ hM_pos]
  calc
    (2 : ℝ) ^ a = (2 : ℝ) ^ ((a - m) + m) := by congr 1; ring
    _ = (2 : ℝ) ^ (a - m) * (2 : ℝ) ^ m := Real.rpow_add (by norm_num : (0 : ℝ) < 2) _ _
    _ ≤ (2 : ℝ) ^ (a - m) * M := mul_le_mul_of_nonneg_left hM (by positivity)

/-! ### 1. Unconstrained Universal `Exp-Anchor` Floors (`107` & `116`) -/

/-- The calibrated `Exp-Anchor` model from `29_UniversalRSA_Heuristics`. -/
noncomputable def expAnchorModel : ExpAnchorUniversalRSAModel :=
  HEURISTIC_universal_rsa_exp_anchor_floors

noncomputable def expAnchorGradBitOps2048 : ℝ :=
  expAnchorModel.L0_grad_2048 * expAnchorModel.c_bkt_grad_2048 +
    expAnchorModel.T_LA_grad_2048 + expAnchorModel.T_rot_grad_2048

noncomputable def expAnchorEqBitOps2048 : ℝ :=
  expAnchorModel.T_bkt_eq_2048 + expAnchorModel.T_LA_eq_2048

noncomputable def expAnchorBitOps3072 : ℝ :=
  expAnchorModel.T_bkt_3072 + expAnchorModel.T_LA_3072

noncomputable def expAnchorBitOps4096 : ℝ :=
  expAnchorModel.T_bkt_4096 + expAnchorModel.T_LA_4096

noncomputable def expAnchorBitOps6144 : ℝ :=
  expAnchorModel.T_bkt_6144 + expAnchorModel.T_LA_6144

noncomputable def expAnchorBitOps8192 : ℝ :=
  expAnchorModel.T_bkt_8192 + expAnchorModel.T_LA_8192

/-- Under `HEURISTIC_universal_rsa_exp_anchor_floors`, unconstrained universal (`n`-only)
Multi-`a_d` `Exp-Anchor` online complexity achieves `≤ 2^89.5` (`m* = 1` gradient rebalance) and
`≤ 2^89.8` (`107` equal-cost) on `RSA-2048`, and `≤ 2^108.9, 2^124.4, 2^149.7, 2^170.3` across
`RSA-3072..8192`. -/
theorem universal_rsa_exp_anchor_floors :
    expAnchorGradBitOps2048 ≤ (2 : ℝ) ^ (89.5 : ℝ) ∧
    expAnchorEqBitOps2048 ≤ (2 : ℝ) ^ (89.8 : ℝ) ∧
    expAnchorBitOps3072 ≤ (2 : ℝ) ^ (108.9 : ℝ) ∧
    expAnchorBitOps4096 ≤ (2 : ℝ) ^ (124.4 : ℝ) ∧
    expAnchorBitOps6144 ≤ (2 : ℝ) ^ (149.7 : ℝ) ∧
    expAnchorBitOps8192 ≤ (2 : ℝ) ^ (170.3 : ℝ) := by
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_⟩
  · unfold expAnchorGradBitOps2048
    have hbkt :
        expAnchorModel.L0_grad_2048 * expAnchorModel.c_bkt_grad_2048 ≤
          ((10 : ℝ) / 13) * (2 : ℝ) ^ (89.5 : ℝ) := by
      have hprod :
          expAnchorModel.L0_grad_2048 * expAnchorModel.c_bkt_grad_2048 ≤ (2 : ℝ) ^ (89.1 : ℝ) := by
        calc
          expAnchorModel.L0_grad_2048 * expAnchorModel.c_bkt_grad_2048
              ≤ (2 : ℝ) ^ (83.9 : ℝ) * (2 : ℝ) ^ (5.2 : ℝ) :=
                mul_le_mul expAnchorModel.hL0_grad_2048_le expAnchorModel.hc_bkt_grad_2048_le
                  expAnchorModel.hc_bkt_grad_2048_nonneg (by positivity)
          _ = (2 : ℝ) ^ (83.9 + 5.2 : ℝ) := (Real.rpow_add (by norm_num : (0 : ℝ) < 2) _ _).symm
          _ = (2 : ℝ) ^ (89.1 : ℝ) := by congr 1; norm_num
      exact hprod.trans (rpow_two_sub_le_frac (c := (13 : ℝ) / 10) (q := (10 : ℝ) / 13)
        (E := 89.5) (a := 89.1) (k := 2) (n := 5)
        (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num))
    have hla : expAnchorModel.T_LA_grad_2048 ≤ ((1 : ℝ) / 5) * (2 : ℝ) ^ (89.5 : ℝ) :=
      expAnchorModel.hT_LA_grad_2048_le.trans (rpow_two_sub_le_frac (c := 5) (q := (1 : ℝ) / 5)
        (E := 89.5) (a := 87.0) (k := 5) (n := 2)
        (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num))
    have hrot : expAnchorModel.T_rot_grad_2048 ≤ ((1 : ℝ) / 128) * (2 : ℝ) ^ (89.5 : ℝ) :=
      expAnchorModel.hT_rot_grad_2048_le.trans (rpow_two_sub_le_frac (c := 128)
        (q := (1 : ℝ) / 128) (E := 89.5) (a := 82.0) (k := 7) (n := 1)
        (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num))
    have hpow_pos : 0 < (2 : ℝ) ^ (89.5 : ℝ) := by positivity
    linarith
  · unfold expAnchorEqBitOps2048
    exact two_equal_halves_le
      (expAnchorModel.hT_bkt_eq_2048_le.trans_eq (by congr 1; norm_num))
      (expAnchorModel.hT_LA_eq_2048_le.trans_eq (by congr 1; norm_num))
  · unfold expAnchorBitOps3072
    exact two_equal_halves_le
      (expAnchorModel.hT_bkt_3072_le.trans_eq (by congr 1; norm_num))
      (expAnchorModel.hT_LA_3072_le.trans_eq (by congr 1; norm_num))
  · unfold expAnchorBitOps4096
    exact two_equal_halves_le
      (expAnchorModel.hT_bkt_4096_le.trans_eq (by congr 1; norm_num))
      (expAnchorModel.hT_LA_4096_le.trans_eq (by congr 1; norm_num))
  · unfold expAnchorBitOps6144
    exact two_equal_halves_le
      (expAnchorModel.hT_bkt_6144_le.trans_eq (by congr 1; norm_num))
      (expAnchorModel.hT_LA_6144_le.trans_eq (by congr 1; norm_num))
  · unfold expAnchorBitOps8192
    exact two_equal_halves_le
      (expAnchorModel.hT_bkt_8192_le.trans_eq (by congr 1; norm_num))
      (expAnchorModel.hT_LA_8192_le.trans_eq (by congr 1; norm_num))

/-! ### 2. 3-Tier Fermat-NTT Cascade & `RSA-8192` Hybrid-Knee Collapse (`115`) -/

/-- The calibrated Fermat-NTT & `RSA-8192` Hybrid-Knee model from `29_UniversalRSA_Heuristics`. -/
noncomputable def fermatModel : FermatNTTAndHybridKneeModel :=
  HEURISTIC_fermat_ntt_and_rsa8192_hybrid_knee

noncomputable def fermatCascadeBitOps : ℝ :=
  fermatModel.c_tier1 + fermatModel.c_tier23_weighted

noncomputable def hybridKneeTpre8192 : ℝ :=
  fermatModel.T_sieve0_sp_8192 + fermatModel.T_idx_knee_8192

noncomputable def fullBucketTpre8192 : ℝ :=
  fermatModel.T_pre_full_8192

/-- Under `HEURISTIC_fermat_ntt_and_rsa8192_hybrid_knee`, the 3-tier Fermat-NTT cascade costs
`≤ 2^23.87` FA bit-ops/survivor, and the `RSA-8192` Hybrid Knee achieves `T_pre ≤ 2^218.8` — a
`≥ 43.3`-bit (`2^43.3 ×`) reduction below `103` Full-Bucket `T_pre ≥ 2^262.1`. -/
theorem fermat_ntt_and_rsa8192_hybrid_knee_floors :
    fermatCascadeBitOps ≤ (2 : ℝ) ^ (23.87 : ℝ) ∧
    hybridKneeTpre8192 ≤ (2 : ℝ) ^ (218.8 : ℝ) ∧
    (2 : ℝ) ^ (43.3 : ℝ) * hybridKneeTpre8192 ≤ fullBucketTpre8192 := by
  have hcasc : fermatCascadeBitOps ≤ (2 : ℝ) ^ (23.87 : ℝ) := by
    unfold fermatCascadeBitOps
    have ht1 : fermatModel.c_tier1 ≤ ((4 : ℝ) / 5) * (2 : ℝ) ^ (23.87 : ℝ) :=
      fermatModel.hc_tier1_le.trans (rpow_two_sub_le_frac (c := (5 : ℝ) / 4) (q := (4 : ℝ) / 5)
        (E := 23.87) (a := 23.52) (k := 1) (n := 3)
        (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num))
    have ht23 : fermatModel.c_tier23_weighted ≤ ((5 : ℝ) / 26) * (2 : ℝ) ^ (23.87 : ℝ) :=
      fermatModel.hc_tier23_le.trans (rpow_two_sub_le_frac (c := (26 : ℝ) / 5) (q := (5 : ℝ) / 26)
        (E := 23.87) (a := 21.45) (k := 12) (n := 5)
        (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num))
    have hpow_pos : 0 < (2 : ℝ) ^ (23.87 : ℝ) := by positivity
    linarith
  have hknee : hybridKneeTpre8192 ≤ (2 : ℝ) ^ (218.8 : ℝ) := by
    unfold hybridKneeTpre8192
    have hs0 : fermatModel.T_sieve0_sp_8192 ≤ ((1 : ℝ) / 8192) * (2 : ℝ) ^ (218.8 : ℝ) :=
      fermatModel.hT_sieve0_8192_le.trans (rpow_two_sub_le_frac (c := 8192)
        (q := (1 : ℝ) / 8192) (E := 218.8) (a := 205.7) (k := 13) (n := 1)
        (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num))
    have hidx : fermatModel.T_idx_knee_8192 ≤ ((100 : ℝ) / 107) * (2 : ℝ) ^ (218.8 : ℝ) :=
      fermatModel.hT_idx_knee_8192_le.trans (rpow_two_sub_le_frac (c := (107 : ℝ) / 100)
        (q := (100 : ℝ) / 107) (E := 218.8) (a := 218.7) (k := 1) (n := 10)
        (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num))
    have hpow_pos : 0 < (2 : ℝ) ^ (218.8 : ℝ) := by positivity
    linarith
  refine ⟨hcasc, hknee, ?_⟩
  unfold fullBucketTpre8192
  calc
    (2 : ℝ) ^ (43.3 : ℝ) * hybridKneeTpre8192
        ≤ (2 : ℝ) ^ (43.3 : ℝ) * (2 : ℝ) ^ (218.8 : ℝ) :=
          mul_le_mul_of_nonneg_left hknee (by positivity)
    _ = (2 : ℝ) ^ (43.3 + 218.8 : ℝ) := (Real.rpow_add (by norm_num : (0 : ℝ) < 2) _ _).symm
    _ = (2 : ℝ) ^ (262.1 : ℝ) := by congr 1; norm_num
    _ ≤ fermatModel.T_pre_full_8192 := fermatModel.hT_pre_full_8192_ge

/-! ### 3. Zero-Storage Live Phase-2 Streaming `Batch-M` Floors (`123` Theorem 1(2)) -/

/-- The calibrated streaming `Batch-M` model from `29_UniversalRSA_Heuristics`. -/
noncomputable def streamModel : StreamingBatchMRSAModel :=
  HEURISTIC_streaming_batchM_rsa_floors

noncomputable def streamingCrossPerKey2048 (M : ℝ) : ℝ :=
  streamModel.T_sieve0_2048 / M + streamModel.T_probe_cross_2048 / M + streamModel.T_fixed_cross_2048

noncomputable def streamingKneePerKey2048 (M : ℝ) : ℝ :=
  streamModel.T_sieve0_2048 / M + streamModel.T_probe_knee_2048 / M + streamModel.T_fixed_knee_2048

noncomputable def streamingCrossPerKey3072 (M : ℝ) : ℝ :=
  streamModel.T_sieve0_3072 / M + streamModel.T_probe_cross_3072 / M + streamModel.T_fixed_cross_3072

noncomputable def streamingKneePerKey3072 (M : ℝ) : ℝ :=
  streamModel.T_sieve0_3072 / M + streamModel.T_probe_knee_3072 / M + streamModel.T_fixed_knee_3072

/-- Under `HEURISTIC_streaming_batchM_rsa_floors`, zero-storage live Phase-2 streaming `Batch-M`
(`T_pre = 0, S_pre = 0 B`, unbounded online RAM) achieves:
- `RSA-2048`: `< 2^98.5`/key for all `M ≥ 2^34.5` and `≤ 2^97.1`/key for all `M ≥ 2^37.0`,
- `RSA-3072`: `< 2^120.0`/key for all `M ≥ 2^30.9` and `≤ 2^116.6 < 2^120.0`/key for all `M ≥ 2^37.0`. -/
theorem streaming_batchM_rsa_floors :
    (∀ M : ℝ, (2 : ℝ) ^ (34.5 : ℝ) ≤ M → streamingCrossPerKey2048 M < (2 : ℝ) ^ (98.5 : ℝ)) ∧
    (∀ M : ℝ, (2 : ℝ) ^ (37.0 : ℝ) ≤ M → streamingKneePerKey2048 M ≤ (2 : ℝ) ^ (97.1 : ℝ)) ∧
    (∀ M : ℝ, (2 : ℝ) ^ (30.9 : ℝ) ≤ M → streamingCrossPerKey3072 M < (2 : ℝ) ^ (120.0 : ℝ)) ∧
    (∀ M : ℝ, (2 : ℝ) ^ (37.0 : ℝ) ≤ M →
      streamingKneePerKey3072 M ≤ (2 : ℝ) ^ (116.6 : ℝ) ∧
      streamingKneePerKey3072 M < (2 : ℝ) ^ (120.0 : ℝ)) := by
  refine ⟨?_, ?_, ?_, ?_⟩
  · intro M hM
    unfold streamingCrossPerKey2048
    have hM_pos : 0 < M := lt_of_lt_of_le (by positivity) hM
    have hs0 : streamModel.T_sieve0_2048 / M ≤ ((1 : ℝ) / 8388608) * (2 : ℝ) ^ (98.5 : ℝ) :=
      (div_le_rpow_two_sub streamModel.hT_sieve0_2048_le hM_pos hM).trans
        (rpow_two_sub_le_frac (c := 8388608) (q := (1 : ℝ) / 8388608)
          (E := 98.5) (a := 110.0 - 34.5) (k := 23) (n := 1)
          (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num))
    have hpr : streamModel.T_probe_cross_2048 / M ≤ ((3 : ℝ) / 8) * (2 : ℝ) ^ (98.5 : ℝ) :=
      (div_le_rpow_two_sub streamModel.hT_probe_cross_2048_le hM_pos hM).trans
        (rpow_two_sub_le_frac (c := (8 : ℝ) / 3) (q := (3 : ℝ) / 8)
          (E := 98.5) (a := 131.3 - 34.5) (k := 3) (n := 2)
          (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num))
    have hfx : streamModel.T_fixed_cross_2048 ≤ ((10 : ℝ) / 17) * (2 : ℝ) ^ (98.5 : ℝ) :=
      streamModel.hT_fixed_cross_2048_le.trans
        (rpow_two_sub_le_frac (c := (17 : ℝ) / 10) (q := (10 : ℝ) / 17)
          (E := 98.5) (a := 97.6) (k := 4) (n := 5)
          (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num))
    have hpow_pos : 0 < (2 : ℝ) ^ (98.5 : ℝ) := by positivity
    linarith
  · intro M hM
    unfold streamingKneePerKey2048
    have hM_pos : 0 < M := lt_of_lt_of_le (by positivity) hM
    have hs0 : streamModel.T_sieve0_2048 / M ≤ ((1 : ℝ) / 16777216) * (2 : ℝ) ^ (97.1 : ℝ) :=
      (div_le_rpow_two_sub streamModel.hT_sieve0_2048_le hM_pos hM).trans
        (rpow_two_sub_le_frac (c := 16777216) (q := (1 : ℝ) / 16777216)
          (E := 97.1) (a := 110.0 - 37.0) (k := 24) (n := 1)
          (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num))
    have hpr : streamModel.T_probe_knee_2048 / M ≤ ((1 : ℝ) / 5) * (2 : ℝ) ^ (97.1 : ℝ) :=
      (div_le_rpow_two_sub streamModel.hT_probe_knee_2048_le hM_pos hM).trans
        (rpow_two_sub_le_frac (c := 5) (q := (1 : ℝ) / 5)
          (E := 97.1) (a := 131.6 - 37.0) (k := 5) (n := 2)
          (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num))
    have hfx : streamModel.T_fixed_knee_2048 ≤ ((10 : ℝ) / 13) * (2 : ℝ) ^ (97.1 : ℝ) :=
      streamModel.hT_fixed_knee_2048_le.trans
        (rpow_two_sub_le_frac (c := (13 : ℝ) / 10) (q := (10 : ℝ) / 13)
          (E := 97.1) (a := 96.7) (k := 2) (n := 5)
          (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num))
    have hpow_pos : 0 < (2 : ℝ) ^ (97.1 : ℝ) := by positivity
    linarith
  · intro M hM
    unfold streamingCrossPerKey3072
    have hM_pos : 0 < M := lt_of_lt_of_le (by positivity) hM
    have hs0 : streamModel.T_sieve0_3072 / M ≤ ((1 : ℝ) / 2097152) * (2 : ℝ) ^ (120.0 : ℝ) :=
      (div_le_rpow_two_sub streamModel.hT_sieve0_3072_le hM_pos hM).trans
        (rpow_two_sub_le_frac (c := 2097152) (q := (1 : ℝ) / 2097152)
          (E := 120.0) (a := 129.0 - 30.9) (k := 21) (n := 1)
          (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num))
    have hpr : streamModel.T_probe_cross_3072 / M ≤ ((5 : ℝ) / 9) * (2 : ℝ) ^ (120.0 : ℝ) :=
      (div_le_rpow_two_sub streamModel.hT_probe_cross_3072_le hM_pos hM).trans
        (rpow_two_sub_le_frac (c := (9 : ℝ) / 5) (q := (5 : ℝ) / 9)
          (E := 120.0) (a := 150.0 - 30.9) (k := 9) (n := 10)
          (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num))
    have hfx : streamModel.T_fixed_cross_3072 ≤ ((7 : ℝ) / 16) * (2 : ℝ) ^ (120.0 : ℝ) :=
      streamModel.hT_fixed_cross_3072_le.trans
        (rpow_two_sub_le_frac (c := (16 : ℝ) / 7) (q := (7 : ℝ) / 16)
          (E := 120.0) (a := 118.8) (k := 6) (n := 5)
          (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num))
    have hpow_pos : 0 < (2 : ℝ) ^ (120.0 : ℝ) := by positivity
    linarith
  · intro M hM
    unfold streamingKneePerKey3072
    have hM_pos : 0 < M := lt_of_lt_of_le (by positivity) hM
    have hs0 : streamModel.T_sieve0_3072 / M ≤ ((1 : ℝ) / 16777216) * (2 : ℝ) ^ (116.6 : ℝ) :=
      (div_le_rpow_two_sub streamModel.hT_sieve0_3072_le hM_pos hM).trans
        (rpow_two_sub_le_frac (c := 16777216) (q := (1 : ℝ) / 16777216)
          (E := 116.6) (a := 129.0 - 37.0) (k := 24) (n := 1)
          (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num))
    have hpr : streamModel.T_probe_knee_3072 / M ≤ ((1 : ℝ) / 4) * (2 : ℝ) ^ (116.6 : ℝ) :=
      (div_le_rpow_two_sub streamModel.hT_probe_knee_3072_le hM_pos hM).trans
        (rpow_two_sub_le_frac (c := 4) (q := (1 : ℝ) / 4)
          (E := 116.6) (a := 151.6 - 37.0) (k := 2) (n := 1)
          (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num))
    have hfx : streamModel.T_fixed_knee_3072 ≤ ((5 : ℝ) / 7) * (2 : ℝ) ^ (116.6 : ℝ) :=
      streamModel.hT_fixed_knee_3072_le.trans
        (rpow_two_sub_le_frac (c := (7 : ℝ) / 5) (q := (5 : ℝ) / 7)
          (E := 116.6) (a := 116.1) (k := 1) (n := 2)
          (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num))
    have hpow_pos : 0 < (2 : ℝ) ^ (116.6 : ℝ) := by positivity
    have h1166 :
        streamModel.T_sieve0_3072 / M + streamModel.T_probe_knee_3072 / M +
          streamModel.T_fixed_knee_3072 ≤ (2 : ℝ) ^ (116.6 : ℝ) := by linarith
    have hlt120 : (2 : ℝ) ^ (116.6 : ℝ) < (2 : ℝ) ^ (120.0 : ℝ) :=
      Real.rpow_lt_rpow_of_exponent_lt (by norm_num) (by norm_num)
    exact ⟨h1166, lt_of_le_of_lt h1166 hlt120⟩

/-! ### 4. Multi-Prime `RSA` Gate-Exact `EECM` vs. `GNFS` (`123` Theorem 2) -/

/-- The calibrated Multi-Prime `RSA` `EECM` vs. `GNFS` model from `29_UniversalRSA_Heuristics`. -/
noncomputable def mpModel : MultiPrimeRSAEECMModel :=
  HEURISTIC_multiprime_rsa_eecm_vs_gnfs

noncomputable def gnfsBitOps2048 : ℝ := mpModel.gnfs_2048
noncomputable def gnfsBitOps3072 : ℝ := mpModel.gnfs_3072
noncomputable def gnfsBitOps4096 : ℝ := mpModel.gnfs_4096

noncomputable def eecm4PrimeBitOps2048 : ℝ :=
  mpModel.work_B1_4prime_2048 * mpModel.c_curve_2048

noncomputable def eecm5PrimeBitOps2048 : ℝ :=
  mpModel.work_B1_5prime_2048 * mpModel.c_curve_2048

noncomputable def eecm5PrimeBitOps3072 : ℝ :=
  mpModel.work_B1_5prime_3072 * mpModel.c_curve_3072

noncomputable def eecm5PrimeBitOps4096 : ℝ :=
  mpModel.work_B1_5prime_4096 * mpModel.c_curve_4096

/-- Under `HEURISTIC_multiprime_rsa_eecm_vs_gnfs`:
- On `4-Prime RSA-2048`, `gnfsBitOps2048 ≤ 2^98.5 < 2^102.07 ≤ eecm4PrimeBitOps2048` (`GNFS` beats `EECM`).
- At `k* = 5` (`5-Prime RSA`), `EECM` breaks below `GNFS` across `RSA-2048` (`≤ 2^90.85`),
  `RSA-3072` (`≤ 2^112.94 < 2^120.0`), and `RSA-4096` (`≤ 2^131.68`). -/
theorem multiprime_rsa_eecm_vs_gnfs_floors :
    gnfsBitOps2048 ≤ (2 : ℝ) ^ (98.5 : ℝ) ∧
    (2 : ℝ) ^ (102.07 : ℝ) ≤ eecm4PrimeBitOps2048 ∧
    gnfsBitOps2048 < eecm4PrimeBitOps2048 ∧
    eecm5PrimeBitOps2048 ≤ (2 : ℝ) ^ (90.85 : ℝ) ∧
    eecm5PrimeBitOps3072 ≤ (2 : ℝ) ^ (112.94 : ℝ) ∧
    eecm5PrimeBitOps3072 < (2 : ℝ) ^ (120.0 : ℝ) ∧
    eecm5PrimeBitOps3072 < gnfsBitOps3072 ∧
    eecm5PrimeBitOps4096 ≤ (2 : ℝ) ^ (131.68 : ℝ) ∧
    eecm5PrimeBitOps4096 < gnfsBitOps4096 := by
  have h4p : (2 : ℝ) ^ (102.07 : ℝ) ≤ eecm4PrimeBitOps2048 := by
    unfold eecm4PrimeBitOps2048
    have hwork_pos : 0 ≤ mpModel.work_B1_4prime_2048 :=
      le_trans (by positivity) mpModel.hwork_4p_2048_ge
    calc
      (2 : ℝ) ^ (102.07 : ℝ)
          = (2 : ℝ) ^ (78.62 + 23.45 : ℝ) := by congr 1; norm_num
      _ = (2 : ℝ) ^ (78.62 : ℝ) * (2 : ℝ) ^ (23.45 : ℝ) :=
          Real.rpow_add (by norm_num : (0 : ℝ) < 2) _ _
      _ ≤ mpModel.work_B1_4prime_2048 * mpModel.c_curve_2048 :=
          mul_le_mul mpModel.hwork_4p_2048_ge mpModel.hc_curve_2048_ge (by positivity) hwork_pos
  have h98_lt_102 : (2 : ℝ) ^ (98.5 : ℝ) < (2 : ℝ) ^ (102.07 : ℝ) :=
    Real.rpow_lt_rpow_of_exponent_lt (by norm_num) (by norm_num)
  have h5p_2048 : eecm5PrimeBitOps2048 ≤ (2 : ℝ) ^ (90.85 : ℝ) := by
    unfold eecm5PrimeBitOps2048
    have hc_nonneg : 0 ≤ mpModel.c_curve_2048 :=
      le_trans (by positivity) mpModel.hc_curve_2048_ge
    calc
      mpModel.work_B1_5prime_2048 * mpModel.c_curve_2048
          ≤ (2 : ℝ) ^ (67.40 : ℝ) * (2 : ℝ) ^ (23.45 : ℝ) :=
            mul_le_mul mpModel.hwork_5p_2048_le mpModel.hc_curve_2048_le hc_nonneg (by positivity)
      _ = (2 : ℝ) ^ (67.40 + 23.45 : ℝ) := (Real.rpow_add (by norm_num : (0 : ℝ) < 2) _ _).symm
      _ = (2 : ℝ) ^ (90.85 : ℝ) := by congr 1; norm_num
  have h5p_3072 : eecm5PrimeBitOps3072 ≤ (2 : ℝ) ^ (112.94 : ℝ) := by
    unfold eecm5PrimeBitOps3072
    calc
      mpModel.work_B1_5prime_3072 * mpModel.c_curve_3072
          ≤ (2 : ℝ) ^ (88.43 : ℝ) * (2 : ℝ) ^ (24.51 : ℝ) :=
            mul_le_mul mpModel.hwork_5p_3072_le mpModel.hc_curve_3072_le
              mpModel.hc_curve_3072_nonneg (by positivity)
      _ = (2 : ℝ) ^ (88.43 + 24.51 : ℝ) := (Real.rpow_add (by norm_num : (0 : ℝ) < 2) _ _).symm
      _ = (2 : ℝ) ^ (112.94 : ℝ) := by congr 1; norm_num
  have h112_lt_120 : (2 : ℝ) ^ (112.94 : ℝ) < (2 : ℝ) ^ (120.0 : ℝ) :=
    Real.rpow_lt_rpow_of_exponent_lt (by norm_num) (by norm_num)
  have h120_lt_121 : (2 : ℝ) ^ (120.0 : ℝ) < (2 : ℝ) ^ (121.4 : ℝ) :=
    Real.rpow_lt_rpow_of_exponent_lt (by norm_num) (by norm_num)
  have h5p_4096 : eecm5PrimeBitOps4096 ≤ (2 : ℝ) ^ (131.68 : ℝ) := by
    unfold eecm5PrimeBitOps4096
    calc
      mpModel.work_B1_5prime_4096 * mpModel.c_curve_4096
          ≤ (2 : ℝ) ^ (106.63 : ℝ) * (2 : ℝ) ^ (25.05 : ℝ) :=
            mul_le_mul mpModel.hwork_5p_4096_le mpModel.hc_curve_4096_le
              mpModel.hc_curve_4096_nonneg (by positivity)
      _ = (2 : ℝ) ^ (106.63 + 25.05 : ℝ) := (Real.rpow_add (by norm_num : (0 : ℝ) < 2) _ _).symm
      _ = (2 : ℝ) ^ (131.68 : ℝ) := by congr 1; norm_num
  have h131_lt_137 : (2 : ℝ) ^ (131.68 : ℝ) < (2 : ℝ) ^ (137.3 : ℝ) :=
    Real.rpow_lt_rpow_of_exponent_lt (by norm_num) (by norm_num)
  unfold gnfsBitOps2048 gnfsBitOps3072 gnfsBitOps4096
  exact ⟨mpModel.hgnfs_2048_le, h4p,
    lt_of_le_of_lt mpModel.hgnfs_2048_le (lt_of_lt_of_le h98_lt_102 h4p),
    h5p_2048, h5p_3072, lt_of_le_of_lt h5p_3072 h112_lt_120,
    lt_of_lt_of_le (lt_of_le_of_lt h5p_3072 (lt_trans h112_lt_120 h120_lt_121)) mpModel.hgnfs_3072_ge,
    h5p_4096,
    lt_of_lt_of_le (lt_of_le_of_lt h5p_4096 h131_lt_137) mpModel.hgnfs_4096_ge⟩

end Classiquant.UniversalRSA.ConcreteFloors
