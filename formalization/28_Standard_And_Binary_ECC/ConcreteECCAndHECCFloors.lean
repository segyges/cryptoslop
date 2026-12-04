import Mathlib.Analysis.SpecialFunctions.Pow.Real
import Mathlib.Tactic
import «0_Prelude»
import «27_ECC_Heuristics»

/-!
# Slice A (`Tier D` — `CalibratedHeuristics`) — Dedicated-ASIC Floors & Sub-`2^120` Collapses (`ConcreteECCAndHECCFloors`)

Exercises **100%** of the calibrated `HEURISTIC_*` models in `«27_ECC_Heuristics»` (**zero** `sorry`):

1. **Standard Prime-Field & Goldilocks `vOW` FA Floors & Strict Ordering (`113`, `121`, `122`):**
   `Ed25519 ≤ 2^143.19`, `secp256k1 ≤ 2^144.52`, `NIST P-256 ≤ 2^145.29`, `NIST P-384 ≤ 2^210.20`,
   `Curve448 ≤ 2^241.44`, with strict chain
   `2^143.19 < 2^144.52 < 2^145.29 < 2^210.20 < 2^241.44`.
2. **Binary NIST Carry-Less FA Floors & Sub-`2^120` `163`-Bit Collapses (`120`):**
   `K-233 ≤ 2^126.35`, `K-283 ≤ 2^151.66`, `B-283 ≤ 2^156.17`, and sub-`2^120` two-phase collapses
   of `K-163` (`1-phase ≤ 2^91.31`, `2-phase ≤ 2^61.98`, `≥ 29.3`b drop) and `B-163`
   (`1-phase ≤ 2^94.92`, `2-phase ≤ 2^69.19`, `≥ 25.7`b drop).
3. **Sub-`2^120` Composite Binary, `Kum1271`, & 256-Bit Genus-3 `HECC` Collapses (`110`, `124`):**
   `OAKLEY-3` (`T_pre ≤ 2^106.8 ≤ 2^120`, `T_on ≤ 2^34.84`), `OAKLEY-4` (`T_pre ≤ 2^119.4 ≤ 2^120`,
   `T_on ≤ 2^39.52`), `X9.62 c2pnb272w1` (`T_pre ≤ 2^118.23 ≤ 2^120`, `T_on ≤ 2^28.15`),
   `Kum1271` (`T_pre ≤ 2^146.5`, `T_on ≤ 2^19.9`, `≥ 60`b below `AI-GGM`), and 256-bit Genus-3
   `HECC` (`T_pre ≤ 2^118.86 ≤ 2^120`, `T_on ≤ 2^24.55` / `≤ 2^28.0`).
-/

namespace Classiquant.ECC.ConcreteFloors

open Classiquant.Prelude
open Classiquant.ECC.Heuristics

/-! ### Helper Base-`2` `rpow` Lemmas -/

private lemma rpow_two_pos (x : ℝ) : 0 < (2 : ℝ) ^ x := by
  have hprod : (2 : ℝ) ^ x * (2 : ℝ) ^ (-x) = 1 := by
    rw [← Real.rpow_add (by norm_num : (0 : ℝ) < 2)]
    norm_num
  have hnn : 0 ≤ (2 : ℝ) ^ x := Real.rpow_nonneg (by norm_num : (0 : ℝ) ≤ 2) x
  rcases eq_or_lt_of_le hnn with heq | hlt
  · exfalso; rw [← heq, zero_mul] at hprod; norm_num at hprod
  · exact hlt

private lemma one_lt_rpow_two_hundredth : 1 < (2 : ℝ) ^ ((1 : ℝ) / 100) := by
  by_contra hnot
  have hle : (2 : ℝ) ^ ((1 : ℝ) / 100) ≤ 1 := le_of_not_gt hnot
  have hpow : ((2 : ℝ) ^ ((1 : ℝ) / 100)) ^ (100 : ℕ) ≤ 1 ^ (100 : ℕ) :=
    pow_le_pow_left₀ (Real.rpow_nonneg (by norm_num : (0 : ℝ) ≤ 2) _) hle 100
  have h2 : ((2 : ℝ) ^ ((1 : ℝ) / 100)) ^ (100 : ℕ) = 2 := by
    rw [← Real.rpow_natCast, ← Real.rpow_mul (by norm_num : (0 : ℝ) ≤ 2)]
    rw [show ((1 : ℝ) / 100) * ((100 : ℕ) : ℝ) = ((1 : ℕ) : ℝ) by norm_num, Real.rpow_natCast]
    norm_num
  rw [h2] at hpow
  norm_num at hpow

private lemma rpow_two_strict_lt {x y : ℝ} (h : x + 1 / 100 ≤ y) :
    (2 : ℝ) ^ x < (2 : ℝ) ^ y := by
  have hpos : 0 < (2 : ℝ) ^ x := rpow_two_pos x
  have hstep : (2 : ℝ) ^ x < (2 : ℝ) ^ (x + 1 / 100) := by
    calc
      (2 : ℝ) ^ x = (2 : ℝ) ^ x * 1 := (mul_one _).symm
      _ < (2 : ℝ) ^ x * (2 : ℝ) ^ ((1 : ℝ) / 100) :=
            mul_lt_mul_of_pos_left one_lt_rpow_two_hundredth hpos
      _ = (2 : ℝ) ^ (x + 1 / 100) :=
            (Real.rpow_add (by norm_num : (0 : ℝ) < 2) x (1 / 100)).symm
  exact lt_of_lt_of_le hstep
    (Real.rpow_le_rpow_of_exponent_le (by norm_num : (1 : ℝ) ≤ 2) h)

/-- Total 1-phase `vOW` FA bit-operations `kappa_vow * √(r / u) * C_step`. -/
noncomputable def vowTotal {eh es ek : ℝ} (M : CalibratedVOWModel eh es ek) : ℝ :=
  M.kappa_vow * M.sqrt_N_orb * M.C_step

private lemma vow_total_le_rpow {eh es ek E : ℝ}
    (M : CalibratedVOWModel eh es ek) (hexp : ek + eh + es ≤ E) :
    vowTotal M ≤ (2 : ℝ) ^ E := by
  unfold vowTotal
  calc
    M.kappa_vow * M.sqrt_N_orb * M.C_step
        ≤ (2 : ℝ) ^ ek * (2 : ℝ) ^ eh * (2 : ℝ) ^ es :=
          mul_le_mul₃ M.h_kappa_nonneg M.h_sqrt_nonneg M.h_step_nonneg
            M.h_kappa_le M.h_sqrt_le M.h_step_le
    _ = (2 : ℝ) ^ (ek + eh + es) := by
          rw [← Real.rpow_add (by norm_num : (0 : ℝ) < 2),
            ← Real.rpow_add (by norm_num : (0 : ℝ) < 2)]
    _ ≤ (2 : ℝ) ^ E :=
          Real.rpow_le_rpow_of_exponent_le (by norm_num : (1 : ℝ) ≤ 2) hexp

/-! ## Section 1: Standard Prime-Field & Goldilocks `vOW` FA Floors (`113`, `121`, `122`) -/

/-- Calibrated `Ed25519`/`X25519` 1-phase `vOW` FA bit-operations. -/
noncomputable def ed25519_vow_total : ℝ := vowTotal HEURISTIC_ed25519_vow_asic

/-- Calibrated `secp256k1` 1-phase `vOW` FA bit-operations (`121` trimmed `GLV`). -/
noncomputable def secp256k1_vow_total : ℝ := vowTotal HEURISTIC_secp256k1_vow_asic

/-- Calibrated `NIST P-256` 1-phase `vOW` FA bit-operations. -/
noncomputable def nist_p256_vow_total : ℝ := vowTotal HEURISTIC_nist_p256_vow_asic

/-- Calibrated `NIST P-384` 1-phase `vOW` FA bit-operations. -/
noncomputable def nist_p384_vow_total : ℝ := vowTotal HEURISTIC_nist_p384_vow_asic

/-- Calibrated `Curve448`/`Ed448-Goldilocks` 1-phase `vOW` FA bit-operations. -/
noncomputable def curve448_vow_total : ℝ := vowTotal HEURISTIC_curve448_vow_asic

/-- **Standard Prime-Field & Goldilocks `vOW` FA Floors & Strict Ordering (`113`, `121`, `122`):**
`Ed25519 ≤ 2^143.19`, `secp256k1 ≤ 2^144.52`, `P-256 ≤ 2^145.29`, `P-384 ≤ 2^210.20`,
`Curve448 ≤ 2^241.44`, and `2^143.19 < 2^144.52 < 2^145.29 < 2^210.20 < 2^241.44`. -/
theorem prime_field_ecc_fa_floors_and_ordering :
    ed25519_vow_total ≤ (2 : ℝ) ^ ((14319 : ℝ) / 100) ∧
    secp256k1_vow_total ≤ (2 : ℝ) ^ ((14452 : ℝ) / 100) ∧
    nist_p256_vow_total ≤ (2 : ℝ) ^ ((14529 : ℝ) / 100) ∧
    nist_p384_vow_total ≤ (2 : ℝ) ^ ((21020 : ℝ) / 100) ∧
    curve448_vow_total ≤ (2 : ℝ) ^ ((24144 : ℝ) / 100) ∧
    (2 : ℝ) ^ ((14319 : ℝ) / 100) < (2 : ℝ) ^ ((14452 : ℝ) / 100) ∧
    (2 : ℝ) ^ ((14452 : ℝ) / 100) < (2 : ℝ) ^ ((14529 : ℝ) / 100) ∧
    (2 : ℝ) ^ ((14529 : ℝ) / 100) < (2 : ℝ) ^ ((21020 : ℝ) / 100) ∧
    (2 : ℝ) ^ ((21020 : ℝ) / 100) < (2 : ℝ) ^ ((24144 : ℝ) / 100) := by
  refine ⟨vow_total_le_rpow HEURISTIC_ed25519_vow_asic (by norm_num),
    vow_total_le_rpow HEURISTIC_secp256k1_vow_asic (by norm_num),
    vow_total_le_rpow HEURISTIC_nist_p256_vow_asic (by norm_num),
    vow_total_le_rpow HEURISTIC_nist_p384_vow_asic (by norm_num),
    vow_total_le_rpow HEURISTIC_curve448_vow_asic (by norm_num),
    rpow_two_strict_lt (by norm_num),
    rpow_two_strict_lt (by norm_num),
    rpow_two_strict_lt (by norm_num),
    rpow_two_strict_lt (by norm_num)⟩

/-! ## Section 2: Binary NIST Carry-Less Floors & Sub-`2^120` `163`-Bit Collapses (`120`) -/

/-- 1-phase `vOW` FA cost for a 163-bit binary NIST model. -/
noncomputable def bin163OnePhaseTotal {elo ehi es eq eon : ℝ}
    (M : Binary163TwoPhaseModel elo ehi es eq eon) : ℝ :=
  M.kappa_vow * M.sqrt_N_orb * M.C_step

/-- Phase-1 FA cost `Q_pre * C_step` for a 163-bit binary NIST model. -/
noncomputable def bin163PreTotal {elo ehi es eq eon : ℝ}
    (M : Binary163TwoPhaseModel elo ehi es eq eon) : ℝ :=
  M.Q_pre * M.C_step

/-- Phase-2 online FA cost `T_on_steps * C_step` for a 163-bit binary NIST model. -/
noncomputable def bin163OnTotal {elo ehi es eq eon : ℝ}
    (M : Binary163TwoPhaseModel elo ehi es eq eon) : ℝ :=
  M.T_on_steps * M.C_step

/-- Calibrated `NIST K-233` 1-phase `vOW` FA bit-operations. -/
noncomputable def nist_k233_vow_total : ℝ := vowTotal HEURISTIC_nist_k233_vow_asic

/-- Calibrated `NIST K-283` 1-phase `vOW` FA bit-operations. -/
noncomputable def nist_k283_vow_total : ℝ := vowTotal HEURISTIC_nist_k283_vow_asic

/-- Calibrated `NIST B-283` 1-phase `vOW` FA bit-operations. -/
noncomputable def nist_b283_vow_total : ℝ := vowTotal HEURISTIC_nist_b283_vow_asic

private lemma bin163_bounds {elo ehi es eq eon E_on E_drop : ℝ}
    (M : Binary163TwoPhaseModel elo ehi es eq eon)
    (hpre : eq + es ≤ 120)
    (hon : eon + es ≤ E_on)
    (hdrop : E_on + E_drop ≤ elo) :
    bin163OnePhaseTotal M ≤ (2 : ℝ) ^ ehi ∧
    bin163PreTotal M ≤ (2 : ℝ) ^ (120 : ℝ) ∧
    bin163OnTotal M ≤ (2 : ℝ) ^ E_on ∧
    bin163OnTotal M * (2 : ℝ) ^ E_drop ≤ bin163OnePhaseTotal M := by
  have hpre_le : bin163PreTotal M ≤ (2 : ℝ) ^ (120 : ℝ) := by
    unfold bin163PreTotal
    calc
      M.Q_pre * M.C_step
          ≤ (2 : ℝ) ^ eq * (2 : ℝ) ^ es :=
            mul_le_mul M.h_qpre_le M.h_step_le M.h_step_nonneg
              (Real.rpow_nonneg (by norm_num : (0 : ℝ) ≤ 2) _)
      _ = (2 : ℝ) ^ (eq + es) := (Real.rpow_add (by norm_num : (0 : ℝ) < 2) eq es).symm
      _ ≤ (2 : ℝ) ^ (120 : ℝ) :=
            Real.rpow_le_rpow_of_exponent_le (by norm_num : (1 : ℝ) ≤ 2) hpre
  have hon_le : bin163OnTotal M ≤ (2 : ℝ) ^ E_on := by
    unfold bin163OnTotal
    calc
      M.T_on_steps * M.C_step
          ≤ (2 : ℝ) ^ eon * (2 : ℝ) ^ es :=
            mul_le_mul M.h_on_steps_le M.h_step_le M.h_step_nonneg
              (Real.rpow_nonneg (by norm_num : (0 : ℝ) ≤ 2) _)
      _ = (2 : ℝ) ^ (eon + es) := (Real.rpow_add (by norm_num : (0 : ℝ) < 2) eon es).symm
      _ ≤ (2 : ℝ) ^ E_on :=
            Real.rpow_le_rpow_of_exponent_le (by norm_num : (1 : ℝ) ≤ 2) hon
  refine ⟨M.h_1ph_le, hpre_le, hon_le, ?_⟩
  unfold bin163OnePhaseTotal
  calc
    bin163OnTotal M * (2 : ℝ) ^ E_drop
        ≤ (2 : ℝ) ^ E_on * (2 : ℝ) ^ E_drop :=
          mul_le_mul_of_nonneg_right hon_le (Real.rpow_nonneg (by norm_num : (0 : ℝ) ≤ 2) _)
    _ = (2 : ℝ) ^ (E_on + E_drop) := (Real.rpow_add (by norm_num : (0 : ℝ) < 2) E_on E_drop).symm
    _ ≤ (2 : ℝ) ^ elo := Real.rpow_le_rpow_of_exponent_le (by norm_num : (1 : ℝ) ≤ 2) hdrop
    _ ≤ M.kappa_vow * M.sqrt_N_orb * M.C_step := M.h_1ph_ge

/-- **Binary NIST Carry-Less FA Floors & Sub-`2^120` Two-Phase Collapses (`120` Thms 2.1–2.2):**
`K-233 ≤ 2^126.35`, `K-283 ≤ 2^151.66`, `B-283 ≤ 2^156.17`, `K-163` (`1-phase ≤ 2^91.31`,
`T_pre ≤ 2^120`, `T_on ≤ 2^61.98`, `≥ 29.3`b drop), and `B-163` (`1-phase ≤ 2^94.92`,
`T_pre ≤ 2^120`, `T_on ≤ 2^69.19`, `≥ 25.7`b drop). -/
theorem binary_nist_ecc_fa_floors_and_163_collapses :
    nist_k233_vow_total ≤ (2 : ℝ) ^ ((12635 : ℝ) / 100) ∧
    nist_k283_vow_total ≤ (2 : ℝ) ^ ((15166 : ℝ) / 100) ∧
    nist_b283_vow_total ≤ (2 : ℝ) ^ ((15617 : ℝ) / 100) ∧
    (bin163OnePhaseTotal HEURISTIC_nist_k163_twophase_asic ≤ (2 : ℝ) ^ ((9131 : ℝ) / 100) ∧
      bin163PreTotal HEURISTIC_nist_k163_twophase_asic ≤ (2 : ℝ) ^ (120 : ℝ) ∧
      bin163OnTotal HEURISTIC_nist_k163_twophase_asic ≤ (2 : ℝ) ^ ((6198 : ℝ) / 100) ∧
      bin163OnTotal HEURISTIC_nist_k163_twophase_asic * (2 : ℝ) ^ ((293 : ℝ) / 10) ≤
        bin163OnePhaseTotal HEURISTIC_nist_k163_twophase_asic) ∧
    (bin163OnePhaseTotal HEURISTIC_nist_b163_twophase_asic ≤ (2 : ℝ) ^ ((9492 : ℝ) / 100) ∧
      bin163PreTotal HEURISTIC_nist_b163_twophase_asic ≤ (2 : ℝ) ^ (120 : ℝ) ∧
      bin163OnTotal HEURISTIC_nist_b163_twophase_asic ≤ (2 : ℝ) ^ ((6919 : ℝ) / 100) ∧
      bin163OnTotal HEURISTIC_nist_b163_twophase_asic * (2 : ℝ) ^ ((257 : ℝ) / 10) ≤
        bin163OnePhaseTotal HEURISTIC_nist_b163_twophase_asic) := by
  refine ⟨vow_total_le_rpow HEURISTIC_nist_k233_vow_asic (by norm_num),
    vow_total_le_rpow HEURISTIC_nist_k283_vow_asic (by norm_num),
    vow_total_le_rpow HEURISTIC_nist_b283_vow_asic (by norm_num),
    bin163_bounds HEURISTIC_nist_k163_twophase_asic (by norm_num) (by norm_num) (by norm_num),
    bin163_bounds HEURISTIC_nist_b163_twophase_asic (by norm_num) (by norm_num) (by norm_num)⟩

/-! ## Section 3: Composite Binary `GHS`, `Kum1271`, & Genus-3 `HECC` Collapses (`110`, `124`) -/

/-- Phase-1 FA cost `T_pre_sieve + T_pre_aux` of an algebraic cover two-phase model. -/
noncomputable def coverPreTotal {ep ek ec er : ℝ}
    (M : AlgebraicCoverTwoPhaseModel ep ek ec er) : ℝ :=
  M.T_pre_sieve + M.T_pre_aux

/-- Phase-2 online FA cost `K_on_trials * C_on_trial` of an algebraic cover two-phase model. -/
noncomputable def coverOnTotal {ep ek ec er : ℝ}
    (M : AlgebraicCoverTwoPhaseModel ep ek ec er) : ℝ :=
  M.K_on_trials * M.C_on_trial

private lemma cover_model_bounds {ep ek ec er E_on E_drop : ℝ}
    (M : AlgebraicCoverTwoPhaseModel ep ek ec er)
    (hon : ek + ec ≤ E_on)
    (hdrop : E_on + E_drop ≤ er) :
    coverPreTotal M ≤ (2 : ℝ) ^ ep ∧
    coverOnTotal M ≤ (2 : ℝ) ^ E_on ∧
    coverOnTotal M * (2 : ℝ) ^ E_drop ≤ M.T_rho_baseline := by
  have hpre : coverPreTotal M ≤ (2 : ℝ) ^ ep := by
    unfold coverPreTotal
    calc
      M.T_pre_sieve + M.T_pre_aux
          ≤ (3 : ℝ) / 4 * (2 : ℝ) ^ ep + (1 : ℝ) / 4 * (2 : ℝ) ^ ep :=
            add_le_add M.h_sieve_le M.h_aux_le
      _ = (2 : ℝ) ^ ep := by ring
  have hon_le : coverOnTotal M ≤ (2 : ℝ) ^ E_on := by
    unfold coverOnTotal
    calc
      M.K_on_trials * M.C_on_trial
          ≤ (2 : ℝ) ^ ek * (2 : ℝ) ^ ec :=
            mul_le_mul M.h_ktrials_le M.h_ctrial_le M.h_ctrial_nonneg
              (Real.rpow_nonneg (by norm_num : (0 : ℝ) ≤ 2) _)
      _ = (2 : ℝ) ^ (ek + ec) := (Real.rpow_add (by norm_num : (0 : ℝ) < 2) ek ec).symm
      _ ≤ (2 : ℝ) ^ E_on :=
            Real.rpow_le_rpow_of_exponent_le (by norm_num : (1 : ℝ) ≤ 2) hon
  refine ⟨hpre, hon_le, ?_⟩
  calc
    coverOnTotal M * (2 : ℝ) ^ E_drop
        ≤ (2 : ℝ) ^ E_on * (2 : ℝ) ^ E_drop :=
          mul_le_mul_of_nonneg_right hon_le (Real.rpow_nonneg (by norm_num : (0 : ℝ) ≤ 2) _)
    _ = (2 : ℝ) ^ (E_on + E_drop) := (Real.rpow_add (by norm_num : (0 : ℝ) < 2) E_on E_drop).symm
    _ ≤ (2 : ℝ) ^ er := Real.rpow_le_rpow_of_exponent_le (by norm_num : (1 : ℝ) ≤ 2) hdrop
    _ ≤ M.T_rho_baseline := M.h_rho_ge

/-- Phase-1 FA cost `T_pre_pairs + T_pre_la` for 256-bit Genus-3 `HECC`. -/
noncomputable def genus3_hecc_pre_total : ℝ :=
  let M := HEURISTIC_genus3_hecc256_quartic_fano_asic
  M.T_pre_pairs + M.T_pre_la

/-- Phase-2 online FA cost on smooth plane quartics (`C_4 ⊂ ℙ²` / Fano `(2,2,2)`). -/
noncomputable def genus3_hecc_quartic_on_total : ℝ :=
  let M := HEURISTIC_genus3_hecc256_quartic_fano_asic
  M.K_quartic_trials * M.C_quartic_trial

/-- Phase-2 online FA cost including odd `(ℓ,ℓ,ℓ)`-isogeny correspondence pushforward. -/
noncomputable def genus3_hecc_isog_on_total : ℝ :=
  genus3_hecc_quartic_on_total + HEURISTIC_genus3_hecc256_quartic_fano_asic.T_isog_pushforward

/-- **Composite Binary `ECC`, `Kum1271`, & 256-Bit Genus-3 `HECC` Collapses (`110`, `124`):**
- `OAKLEY-3`: `T_pre ≤ 2^106.8 ≤ 2^120` and `T_on ≤ 2^34.84` (`≥ 55.4`b break),
- `OAKLEY-4`: `T_pre ≤ 2^119.4 ≤ 2^120` and `T_on ≤ 2^39.52` (`≥ 66.1`b break),
- `X9.62 c2pnb272w1`: `T_pre ≤ 2^118.23 ≤ 2^120` and `T_on ≤ 2^28.15` (`≥ 114.9`b break),
- `Kum1271`: `T_pre ≤ 2^146.5` and `T_on ≤ 2^19.9` (`≥ 60`b below `AI-GGM`),
- 256-bit Genus-3 `HECC`: `T_pre ≤ 2^118.86 ≤ 2^120`, `T_on ≤ 2^24.55` (plane quartic), and
  `T_on ≤ 2^28.0` (with `(ℓ,ℓ,ℓ)`-isogeny pushforward). -/
theorem composite_binary_kum1271_and_genus3_collapses :
    (coverPreTotal HEURISTIC_oakley3_ghs_twophase_asic ≤ (2 : ℝ) ^ ((1068 : ℝ) / 10) ∧
      coverPreTotal HEURISTIC_oakley3_ghs_twophase_asic ≤ (2 : ℝ) ^ (120 : ℝ) ∧
      coverOnTotal HEURISTIC_oakley3_ghs_twophase_asic ≤ (2 : ℝ) ^ ((3484 : ℝ) / 100) ∧
      coverOnTotal HEURISTIC_oakley3_ghs_twophase_asic * (2 : ℝ) ^ ((554 : ℝ) / 10) ≤
        HEURISTIC_oakley3_ghs_twophase_asic.T_rho_baseline) ∧
    (coverPreTotal HEURISTIC_oakley4_ghs_twophase_asic ≤ (2 : ℝ) ^ ((1194 : ℝ) / 10) ∧
      coverPreTotal HEURISTIC_oakley4_ghs_twophase_asic ≤ (2 : ℝ) ^ (120 : ℝ) ∧
      coverOnTotal HEURISTIC_oakley4_ghs_twophase_asic ≤ (2 : ℝ) ^ ((3952 : ℝ) / 100) ∧
      coverOnTotal HEURISTIC_oakley4_ghs_twophase_asic * (2 : ℝ) ^ ((661 : ℝ) / 10) ≤
        HEURISTIC_oakley4_ghs_twophase_asic.T_rho_baseline) ∧
    (coverPreTotal HEURISTIC_x962_c2pnb272w1_sextic_asic ≤ (2 : ℝ) ^ ((11823 : ℝ) / 100) ∧
      coverPreTotal HEURISTIC_x962_c2pnb272w1_sextic_asic ≤ (2 : ℝ) ^ (120 : ℝ) ∧
      coverOnTotal HEURISTIC_x962_c2pnb272w1_sextic_asic ≤ (2 : ℝ) ^ ((2815 : ℝ) / 100) ∧
      coverOnTotal HEURISTIC_x962_c2pnb272w1_sextic_asic * (2 : ℝ) ^ ((1149 : ℝ) / 10) ≤
        HEURISTIC_x962_c2pnb272w1_sextic_asic.T_rho_baseline) ∧
    (coverPreTotal HEURISTIC_kum1271_bfs_twophase_asic ≤ (2 : ℝ) ^ ((1465 : ℝ) / 10) ∧
      coverOnTotal HEURISTIC_kum1271_bfs_twophase_asic ≤ (2 : ℝ) ^ ((199 : ℝ) / 10) ∧
      coverOnTotal HEURISTIC_kum1271_bfs_twophase_asic * (2 : ℝ) ^ (60 : ℝ) ≤
        HEURISTIC_kum1271_bfs_twophase_asic.T_rho_baseline) ∧
    (genus3_hecc_pre_total ≤ (2 : ℝ) ^ ((11886 : ℝ) / 100) ∧
      genus3_hecc_pre_total ≤ (2 : ℝ) ^ (120 : ℝ) ∧
      genus3_hecc_quartic_on_total ≤ (2 : ℝ) ^ ((2455 : ℝ) / 100) ∧
      genus3_hecc_isog_on_total ≤ (2 : ℝ) ^ (28 : ℝ) ∧
      genus3_hecc_isog_on_total * (2 : ℝ) ^ ((11848 : ℝ) / 100) ≤
        HEURISTIC_genus3_hecc256_quartic_fano_asic.T_rho_baseline) := by
  obtain ⟨ho3_pre, ho3_on, ho3_drop⟩ :=
    cover_model_bounds (E_on := 3484 / 100) (E_drop := 554 / 10)
      HEURISTIC_oakley3_ghs_twophase_asic (by norm_num) (by norm_num)
  obtain ⟨ho4_pre, ho4_on, ho4_drop⟩ :=
    cover_model_bounds (E_on := 3952 / 100) (E_drop := 661 / 10)
      HEURISTIC_oakley4_ghs_twophase_asic (by norm_num) (by norm_num)
  obtain ⟨hx9_pre, hx9_on, hx9_drop⟩ :=
    cover_model_bounds (E_on := 2815 / 100) (E_drop := 1149 / 10)
      HEURISTIC_x962_c2pnb272w1_sextic_asic (by norm_num) (by norm_num)
  obtain ⟨hkum_pre, hkum_on, hkum_drop⟩ :=
    cover_model_bounds (E_on := 199 / 10) (E_drop := 60)
      HEURISTIC_kum1271_bfs_twophase_asic (by norm_num) (by norm_num)
  have ho3_120 : coverPreTotal HEURISTIC_oakley3_ghs_twophase_asic ≤ (2 : ℝ) ^ (120 : ℝ) :=
    le_trans ho3_pre (Real.rpow_le_rpow_of_exponent_le (by norm_num : (1 : ℝ) ≤ 2) (by norm_num))
  have ho4_120 : coverPreTotal HEURISTIC_oakley4_ghs_twophase_asic ≤ (2 : ℝ) ^ (120 : ℝ) :=
    le_trans ho4_pre (Real.rpow_le_rpow_of_exponent_le (by norm_num : (1 : ℝ) ≤ 2) (by norm_num))
  have hx9_120 : coverPreTotal HEURISTIC_x962_c2pnb272w1_sextic_asic ≤ (2 : ℝ) ^ (120 : ℝ) :=
    le_trans hx9_pre (Real.rpow_le_rpow_of_exponent_le (by norm_num : (1 : ℝ) ≤ 2) (by norm_num))
  set G := HEURISTIC_genus3_hecc256_quartic_fano_asic
  have hg_pre : genus3_hecc_pre_total ≤ (2 : ℝ) ^ ((11886 : ℝ) / 100) := by
    change G.T_pre_pairs + G.T_pre_la ≤ (2 : ℝ) ^ ((11886 : ℝ) / 100)
    calc
      G.T_pre_pairs + G.T_pre_la
          ≤ (3 : ℝ) / 4 * (2 : ℝ) ^ ((11886 : ℝ) / 100) +
              (1 : ℝ) / 4 * (2 : ℝ) ^ ((11886 : ℝ) / 100) :=
            add_le_add G.h_pairs_le G.h_la_le
      _ = (2 : ℝ) ^ ((11886 : ℝ) / 100) := by ring
  have hg_120 : genus3_hecc_pre_total ≤ (2 : ℝ) ^ (120 : ℝ) :=
    le_trans hg_pre (Real.rpow_le_rpow_of_exponent_le (by norm_num : (1 : ℝ) ≤ 2) (by norm_num))
  have hg_qon : genus3_hecc_quartic_on_total ≤ (2 : ℝ) ^ ((2455 : ℝ) / 100) := by
    change G.K_quartic_trials * G.C_quartic_trial ≤ (2 : ℝ) ^ ((2455 : ℝ) / 100)
    calc
      G.K_quartic_trials * G.C_quartic_trial
          ≤ (2 : ℝ) ^ ((259 : ℝ) / 100) * (2 : ℝ) ^ ((2196 : ℝ) / 100) :=
            mul_le_mul G.h_ktrials_le G.h_ctrial_le G.h_ctrial_nonneg
              (Real.rpow_nonneg (by norm_num : (0 : ℝ) ≤ 2) _)
      _ = (2 : ℝ) ^ ((2455 : ℝ) / 100) := by
            rw [← Real.rpow_add (by norm_num : (0 : ℝ) < 2)]
            norm_num
  have hg_ion : genus3_hecc_isog_on_total ≤ (2 : ℝ) ^ (28 : ℝ) := by
    unfold genus3_hecc_isog_on_total
    have hq26 : genus3_hecc_quartic_on_total ≤ (1 : ℝ) / 4 * (2 : ℝ) ^ (28 : ℝ) := by
      have hle26 : (2 : ℝ) ^ ((2455 : ℝ) / 100) ≤ (2 : ℝ) ^ (26 : ℝ) :=
        Real.rpow_le_rpow_of_exponent_le (by norm_num : (1 : ℝ) ≤ 2) (by norm_num)
      have h26_eq : (2 : ℝ) ^ (26 : ℝ) = (1 : ℝ) / 4 * (2 : ℝ) ^ (28 : ℝ) := by
        have h28 : (2 : ℝ) ^ (28 : ℝ) = (2 : ℝ) ^ (2 : ℝ) * (2 : ℝ) ^ (26 : ℝ) := by
          rw [← Real.rpow_add (by norm_num : (0 : ℝ) < 2)]
          norm_num
        have h2_2 : (2 : ℝ) ^ (2 : ℝ) = 4 := by
          rw [show (2 : ℝ) = ((2 : ℕ) : ℝ) by norm_num, Real.rpow_natCast]
          norm_num
        rw [h28, h2_2]
        ring
      rw [← h26_eq]
      exact le_trans hg_qon hle26
    calc
      genus3_hecc_quartic_on_total + G.T_isog_pushforward
          ≤ (1 : ℝ) / 4 * (2 : ℝ) ^ (28 : ℝ) + (3 : ℝ) / 4 * (2 : ℝ) ^ (28 : ℝ) :=
            add_le_add hq26 G.h_isog_le
      _ = (2 : ℝ) ^ (28 : ℝ) := by ring
  have hg_drop :
      genus3_hecc_isog_on_total * (2 : ℝ) ^ ((11848 : ℝ) / 100) ≤ G.T_rho_baseline := by
    calc
      genus3_hecc_isog_on_total * (2 : ℝ) ^ ((11848 : ℝ) / 100)
          ≤ (2 : ℝ) ^ (28 : ℝ) * (2 : ℝ) ^ ((11848 : ℝ) / 100) :=
            mul_le_mul_of_nonneg_right hg_ion (Real.rpow_nonneg (by norm_num : (0 : ℝ) ≤ 2) _)
      _ = (2 : ℝ) ^ ((14648 : ℝ) / 100) := by
            rw [← Real.rpow_add (by norm_num : (0 : ℝ) < 2)]
            norm_num
      _ ≤ G.T_rho_baseline := G.h_rho_ge
  exact ⟨⟨ho3_pre, ho3_120, ho3_on, ho3_drop⟩,
    ⟨ho4_pre, ho4_120, ho4_on, ho4_drop⟩,
    ⟨hx9_pre, hx9_120, hx9_on, hx9_drop⟩,
    ⟨hkum_pre, hkum_on, hkum_drop⟩,
    ⟨hg_pre, hg_120, hg_qon, hg_ion, hg_drop⟩⟩

end Classiquant.ECC.ConcreteFloors
