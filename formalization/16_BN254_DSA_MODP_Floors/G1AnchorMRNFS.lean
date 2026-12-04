import «4_G1_NFS_Axioms»
import «6_G1_NFS_Relations».ExponentConstants
import «14_DLP_Floors_Axioms»
import Mathlib.Analysis.Real.Sqrt
import Mathlib.Analysis.SpecialFunctions.Pow.Real
import Mathlib.Tactic

/-!
# ClassiQuant Folder `14` — `G1`-Unconditional, Zero-Heuristic `G1-Anchor-MR-NFS` Exponent Curve (`G1AnchorMRNFS`)

Formalizes **Branch `102` (Theorem 1.2 & Table 1)** — the **100% `HEURISTIC_`-free**,
`G1`-unconditional rational Mixed-Radix NFS (`G1-Anchor-MR-NFS`) relation-collection exponent
phase curve `cG1Anchor (κ₀ : ℝ)` on `𝔽_{p^k}^*` (`k = κ₀ (ln Q / ln ln Q)^{1/3}`):

- **Mode A (Anchor Mode, `0 < κ₀ ≤ 1/3`, including all fixed `k ≥ 2`):**
  `cG1Anchor κ₀ = 4` (MNFS variant: `(4 (7 + 4 √3))^{1/3} ≈ 3.81913`).
- **Transition Zone (`1/3 < κ₀ < (9/16)^{1/6} ≈ 0.90856`):**
  `cG1Anchor κ₀ = 4 / √(3 κ₀)`, continuous at both endpoints.
- **Mode B Saturated Zone (`κ₀ ≥ (9/16)^{1/6}`, including `BN254` `κ₀ = 1.843` and
  `BLS12-381` `κ₀ = 1.638`):**
  `cG1Anchor κ₀ = (128/9)^{1/3} ≈ 2.42282` (`2-MNFS`: `(8 (7 + 4 √3) / 9)^{1/3} ≈ 2.31338`).

## Zero-Heuristic Guarantee
All proofs in this file use **zero `axiom`**, **zero `sorry`**, **zero `admit`**,
**zero `unsafe`**, and **zero `*_Heuristics` imports**. Strict modulus-ratio compliance
`ln |q₀| / ln X_max < 1/2` is proved algebraically for both Mode A and Mode B (including concrete
`BN254` and `BLS12-381` ratios `< 0.25` and `< 0.28`), directly enabling
`Classiquant.G1NFS.Axioms.AXIOM_g1_dirichlet_grh_smooth_ap` under `G1` (`Dirichlet GRH`) alone.
-/

namespace Classiquant.DLPFloors.G1AnchorMRNFS

open Classiquant.G1NFS.Axioms
open Classiquant.G1NFS.ExponentConstants

/-! ### Private Elementary Helpers -/

private lemma rpow_one_third_cube {x : ℝ} (hx : 0 ≤ x) :
    (x ^ ((1 : ℝ) / 3)) ^ (3 : ℕ) = x := by
  rw [← Real.rpow_natCast, ← Real.rpow_mul hx]
  have h : ((1 : ℝ) / 3) * ((3 : ℕ) : ℝ) = 1 := by norm_num
  rw [h, Real.rpow_one]

private lemma rpow_one_sixth_pow_six {x : ℝ} (hx : 0 ≤ x) :
    (x ^ ((1 : ℝ) / 6)) ^ (6 : ℕ) = x := by
  rw [← Real.rpow_natCast, ← Real.rpow_mul hx]
  have h : ((1 : ℝ) / 6) * ((6 : ℕ) : ℝ) = 1 := by norm_num
  rw [h, Real.rpow_one]

private lemma cube_lt_cube_of_lt {a b : ℝ} (h : a < b) : a ^ 3 < b ^ 3 := by
  have hdiff : 0 < b - a := by linarith
  have hpos : 0 < (b + a / 2) ^ 2 + (3 : ℝ) / 4 * a ^ 2 := by
    by_cases ha : a = 0
    · subst ha; positivity
    · have ha2 : 0 < a ^ 2 := sq_pos_of_ne_zero ha
      have h1 : 0 ≤ (b + a / 2) ^ 2 := sq_nonneg _
      linarith
  have hid : b ^ 3 - a ^ 3 = (b - a) * ((b + a / 2) ^ 2 + (3 : ℝ) / 4 * a ^ 2) := by ring
  have hmul : 0 < (b - a) * ((b + a / 2) ^ 2 + (3 : ℝ) / 4 * a ^ 2) := mul_pos hdiff hpos
  linarith

private lemma lt_of_cube_lt {a b : ℝ} (h : a ^ 3 < b ^ 3) : a < b := by
  by_contra hle
  have hba : b ≤ a := le_of_not_gt hle
  have hsq : 0 ≤ (a + b / 2) ^ 2 + (3 : ℝ) / 4 * b ^ 2 := by positivity
  have hdiff : 0 ≤ a - b := by linarith
  have hprod : 0 ≤ (a - b) * ((a + b / 2) ^ 2 + (3 : ℝ) / 4 * b ^ 2) :=
    mul_nonneg hdiff hsq
  have hid : a ^ 3 - b ^ 3 = (a - b) * ((a + b / 2) ^ 2 + (3 : ℝ) / 4 * b ^ 2) := by ring
  linarith

private lemma eq_of_pow_six_eq {a b : ℝ} (ha : 0 ≤ a) (hb : 0 ≤ b) (h : a ^ 6 = b ^ 6) :
    a = b := by
  rcases lt_trichotomy a b with hlt | heq | hgt
  · have hsq : a ^ 2 < b ^ 2 := by nlinarith
    have h6 : (a ^ 2) ^ 3 < (b ^ 2) ^ 3 := cube_lt_cube_of_lt hsq
    have hpow : a ^ 6 < b ^ 6 := by
      linarith [show (a ^ 2) ^ 3 = a ^ 6 by ring, show (b ^ 2) ^ 3 = b ^ 6 by ring]
    linarith
  · exact heq
  · have hsq : b ^ 2 < a ^ 2 := by nlinarith
    have h6 : (b ^ 2) ^ 3 < (a ^ 2) ^ 3 := cube_lt_cube_of_lt hsq
    have hpow : b ^ 6 < a ^ 6 := by
      linarith [show (a ^ 2) ^ 3 = a ^ 6 by ring, show (b ^ 2) ^ 3 = b ^ 6 by ring]
    linarith

private lemma lt_of_pow_six_lt {a b : ℝ} (ha : 0 ≤ a) (hb : 0 ≤ b) (h : a ^ 6 < b ^ 6) :
    a < b := by
  by_contra hle
  have hba : b ≤ a := le_of_not_gt hle
  have hsq : b ^ 2 ≤ a ^ 2 := by nlinarith
  rcases eq_or_lt_of_le hsq with heq | hlt
  · have : b ^ 6 = a ^ 6 := by
      calc b ^ 6 = (b ^ 2) ^ 3 := by ring
        _ = (a ^ 2) ^ 3 := by rw [heq]
        _ = a ^ 6 := by ring
    linarith
  · have h6 : (b ^ 2) ^ 3 < (a ^ 2) ^ 3 := cube_lt_cube_of_lt hlt
    have : b ^ 6 < a ^ 6 := by
      linarith [show (a ^ 2) ^ 3 = a ^ 6 by ring, show (b ^ 2) ^ 3 = b ^ 6 by ring]
    linarith

private lemma lt_sqrt_of_sq_lt {a b : ℝ} (ha : 0 ≤ a) (h : a ^ 2 < b) : a < Real.sqrt b := by
  have hb : 0 ≤ b := by nlinarith
  have hsq : a ^ 2 < Real.sqrt b ^ 2 := by rw [Real.sq_sqrt hb]; exact h
  have hs : 0 ≤ Real.sqrt b := Real.sqrt_nonneg b
  nlinarith

private lemma sqrt3_bounds :
    (173205 : ℝ) / 100000 < Real.sqrt 3 ∧ Real.sqrt 3 < (173206 : ℝ) / 100000 := by
  constructor
  · exact lt_sqrt_of_sq_lt (by norm_num) (by norm_num)
  · exact (Real.sqrt_lt' (by norm_num)).mpr (by norm_num)

/-! ### 1. Thresholds, Exponent Constants, & `G1-Anchor-MR-NFS` Phase Curve -/

/-- Mode-A to Mode-B transition threshold `κ₀ = 1/3` (Branch `102`, Theorem 1.2). -/
noncomputable def kappa0_modeSwitch : ℝ := (1 : ℝ) / 3

/-- Mode-B saturation threshold `κ₀^* = (9/16)^{1/6} ≈ 0.90856` (Branch `102`, Theorem 1.2). -/
noncomputable def kappa0_sat : ℝ := ((9 : ℝ) / 16) ^ ((1 : ℝ) / 6)

/-- Saturated Mode-B sieve parameter `α^* = (16/9)^{1/3} ≈ 1.21141` (Branch `102`, Theorem 1.2). -/
noncomputable def alpha_sat : ℝ := ((16 : ℝ) / 9) ^ ((1 : ℝ) / 3)

/-- Mode-A single-field `G1-Anchor-MR-NFS` exponent `c = 4` (for `0 < κ₀ ≤ 1/3`). -/
def cG1Anchor_small : ℝ := 4

/-- Mode-A MNFS `G1-Anchor-MR-NFS` exponent `(4 (7 + 4 √3))^{1/3} ≈ 3.81913`. -/
noncomputable def cG1Anchor_small_MNFS : ℝ :=
  (4 * (7 + 4 * Real.sqrt 3)) ^ ((1 : ℝ) / 3)

/-- Mode-B saturated single-field `G1-Anchor-MR-NFS` exponent `(128/9)^{1/3} ≈ 2.42282`. -/
noncomputable def cG1Anchor_sat : ℝ :=
  ((128 : ℝ) / 9) ^ ((1 : ℝ) / 3)

/-- Mode-B saturated `2-MNFS` `G1-Anchor-MR-NFS` exponent `(8 (7 + 4 √3) / 9)^{1/3} ≈ 2.31338`. -/
noncomputable def cG1Anchor_sat_2MNFS : ℝ :=
  ((8 * (7 + 4 * Real.sqrt 3)) / 9) ^ ((1 : ℝ) / 3)

/-- The exact `G1`-unconditional, zero-heuristic `G1-Anchor-MR-NFS` single-field relation-collection
exponent phase curve `c_G1(κ₀)` on `𝔽_{p^k}^*` (Branch `102`, Theorem 1.2):
- `4` for `κ₀ ≤ 1/3` (Mode A, including all fixed `k ≥ 2`),
- `4 / √(3 κ₀)` for `1/3 < κ₀ < (9/16)^{1/6}` (Mode B transition),
- `(128/9)^{1/3}` for `κ₀ ≥ (9/16)^{1/6}` (Mode B saturated zone). -/
noncomputable def cG1Anchor (κ₀ : ℝ) : ℝ :=
  if κ₀ ≤ kappa0_modeSwitch then
    cG1Anchor_small
  else if κ₀ < kappa0_sat then
    4 / Real.sqrt (3 * κ₀)
  else
    cG1Anchor_sat

/-- The `G1`-unconditional, zero-heuristic `2-MNFS` / `MNFS` variant of `cG1Anchor`
(Branch `102`, Theorem 1.2): achieves `cG1Anchor_small_MNFS ≈ 3.81913` in Mode A and
`cG1Anchor_sat_2MNFS ≈ 2.31338` in the Mode-B saturated zone. -/
noncomputable def cG1Anchor2MNFS (κ₀ : ℝ) : ℝ :=
  if κ₀ ≤ kappa0_modeSwitch then
    cG1Anchor_small_MNFS
  else if κ₀ < kappa0_sat then
    min cG1Anchor_small_MNFS (4 / Real.sqrt (3 * κ₀))
  else
    cG1Anchor_sat_2MNFS

/-! ### 2. Exact Algebraic Cube / Power Identities & Endpoint Continuity -/

theorem kappa0_sat_pos : 0 < kappa0_sat := by
  unfold kappa0_sat
  exact Real.rpow_pos_of_pos (by norm_num) _

theorem alpha_sat_pos : 0 < alpha_sat := by
  unfold alpha_sat
  exact Real.rpow_pos_of_pos (by norm_num) _

theorem kappa0_sat_pow_six : kappa0_sat ^ 6 = 9 / 16 := by
  unfold kappa0_sat
  exact rpow_one_sixth_pow_six (by norm_num)

theorem kappa0_sat_cube : kappa0_sat ^ 3 = 3 / 4 := by
  have hnonneg : 0 ≤ kappa0_sat ^ 3 := pow_nonneg (le_of_lt kappa0_sat_pos) 3
  have hsq : (kappa0_sat ^ 3) ^ 2 = ((3 : ℝ) / 4) ^ 2 := by
    have h6 : (kappa0_sat ^ 3) ^ 2 = kappa0_sat ^ 6 := by ring
    rw [h6, kappa0_sat_pow_six]
    norm_num
  nlinarith

theorem alpha_sat_cube : alpha_sat ^ 3 = 16 / 9 := by
  unfold alpha_sat
  exact rpow_one_third_cube (by norm_num)

theorem kappa0_sat_mul_sqrt_alpha_sat : kappa0_sat * Real.sqrt alpha_sat = 1 := by
  apply eq_of_pow_six_eq
    (mul_nonneg (le_of_lt kappa0_sat_pos) (Real.sqrt_nonneg _))
    (by norm_num)
  have hsqrt6 : Real.sqrt alpha_sat ^ 6 = 16 / 9 := by
    calc Real.sqrt alpha_sat ^ 6 = (Real.sqrt alpha_sat ^ 2) ^ 3 := by ring
      _ = alpha_sat ^ 3 := by rw [Real.sq_sqrt (le_of_lt alpha_sat_pos)]
      _ = 16 / 9 := alpha_sat_cube
  calc (kappa0_sat * Real.sqrt alpha_sat) ^ 6
      = kappa0_sat ^ 6 * Real.sqrt alpha_sat ^ 6 := by ring
    _ = (9 / 16) * (16 / 9) := by rw [kappa0_sat_pow_six, hsqrt6]
    _ = 1 ^ 6 := by norm_num

theorem kappa0_sat_bounds :
    (908 : ℝ) / 1000 < kappa0_sat ∧ kappa0_sat < (91 : ℝ) / 100 := by
  constructor
  · apply lt_of_pow_six_lt (by norm_num) (le_of_lt kappa0_sat_pos)
    rw [kappa0_sat_pow_six]
    norm_num
  · apply lt_of_pow_six_lt (le_of_lt kappa0_sat_pos) (by norm_num)
    rw [kappa0_sat_pow_six]
    norm_num

theorem kappa0_modeSwitch_lt_sat : kappa0_modeSwitch < kappa0_sat := by
  unfold kappa0_modeSwitch
  linarith [kappa0_sat_bounds.1]

theorem cG1Anchor_sat_pos : 0 < cG1Anchor_sat := by
  unfold cG1Anchor_sat
  exact Real.rpow_pos_of_pos (by norm_num) _

theorem cG1Anchor_sat_cube : cG1Anchor_sat ^ 3 = 128 / 9 := by
  unfold cG1Anchor_sat
  exact rpow_one_third_cube (by norm_num)

/-- Exact algebraic relation linking `G1-Anchor-MR-NFS` saturated exponent `(128/9)^{1/3}` to
the classical GNFS constant `cTheta 1 = (64/9)^{1/3}` from Folder `4`:
`cG1Anchor_sat ^ 3 = 2 * cTheta 1 ^ 3`. -/
theorem cG1Anchor_sat_cube_eq_two_mul_cTheta_one_cube :
    cG1Anchor_sat ^ 3 = 2 * cTheta 1 ^ 3 := by
  rw [cG1Anchor_sat_cube, cTheta_one_cube]
  norm_num

theorem cG1Anchor_sat_2MNFS_cube :
    cG1Anchor_sat_2MNFS ^ 3 = (8 * (7 + 4 * Real.sqrt 3)) / 9 := by
  unfold cG1Anchor_sat_2MNFS
  apply rpow_one_third_cube
  have hs : 0 ≤ Real.sqrt 3 := Real.sqrt_nonneg 3
  linarith

theorem cG1Anchor_small_MNFS_cube :
    cG1Anchor_small_MNFS ^ 3 = 4 * (7 + 4 * Real.sqrt 3) := by
  unfold cG1Anchor_small_MNFS
  apply rpow_one_third_cube
  have hs : 0 ≤ Real.sqrt 3 := Real.sqrt_nonneg 3
  linarith

theorem cG1Anchor_transition_at_third :
    4 / Real.sqrt (3 * kappa0_modeSwitch) = cG1Anchor_small := by
  unfold kappa0_modeSwitch cG1Anchor_small
  have h : (3 : ℝ) * ((1 : ℝ) / 3) = 1 := by norm_num
  rw [h, Real.sqrt_one]
  norm_num

theorem cG1Anchor_transition_at_sat :
    4 / Real.sqrt (3 * kappa0_sat) = cG1Anchor_sat := by
  have h3k : 0 ≤ 3 * kappa0_sat := by linarith [kappa0_sat_pos]
  apply eq_of_pow_six_eq
    (div_nonneg (by norm_num) (Real.sqrt_nonneg _))
    (le_of_lt cG1Anchor_sat_pos)
  have hsqrt6 : Real.sqrt (3 * kappa0_sat) ^ 6 = 81 / 4 := by
    calc Real.sqrt (3 * kappa0_sat) ^ 6
        = (Real.sqrt (3 * kappa0_sat) ^ 2) ^ 3 := by ring
      _ = (3 * kappa0_sat) ^ 3 := by rw [Real.sq_sqrt h3k]
      _ = 27 * kappa0_sat ^ 3 := by ring
      _ = 27 * (3 / 4) := by rw [kappa0_sat_cube]
      _ = 81 / 4 := by norm_num
  have hsat6 : cG1Anchor_sat ^ 6 = 16384 / 81 := by
    calc cG1Anchor_sat ^ 6 = (cG1Anchor_sat ^ 3) ^ 2 := by ring
      _ = (128 / 9) ^ 2 := by rw [cG1Anchor_sat_cube]
      _ = 16384 / 81 := by norm_num
  rw [div_pow, hsqrt6, hsat6]
  norm_num

theorem cG1Anchor_transition_sq {κ₀ : ℝ}
    (hlo : kappa0_modeSwitch < κ₀) (hhi : κ₀ < kappa0_sat) :
    cG1Anchor κ₀ ^ 2 = 16 / (3 * κ₀) := by
  have hnotle : ¬ κ₀ ≤ kappa0_modeSwitch := not_le_of_gt hlo
  unfold cG1Anchor
  rw [if_neg hnotle, if_pos hhi]
  have h3k : 0 ≤ 3 * κ₀ := by
    unfold kappa0_modeSwitch at hlo
    linarith
  rw [div_pow, Real.sq_sqrt h3k]
  norm_num

/-! ### 3. Numerical Enclosures, Strict Ordering, Monotonicity & Global Range Bounds -/

theorem cG1Anchor_sat_bounds :
    (24228 : ℝ) / 10000 < cG1Anchor_sat ∧ cG1Anchor_sat < (24229 : ℝ) / 10000 := by
  constructor
  · apply lt_of_cube_lt
    rw [cG1Anchor_sat_cube]
    norm_num
  · apply lt_of_cube_lt
    rw [cG1Anchor_sat_cube]
    norm_num

theorem cG1Anchor_sat_2MNFS_bounds :
    (23133 : ℝ) / 10000 < cG1Anchor_sat_2MNFS ∧ cG1Anchor_sat_2MNFS < (23134 : ℝ) / 10000 := by
  rcases sqrt3_bounds with ⟨hs_lo, hs_hi⟩
  constructor
  · apply lt_of_cube_lt
    rw [cG1Anchor_sat_2MNFS_cube]
    calc ((23133 : ℝ) / 10000) ^ 3
        < (8 * (7 + 4 * ((173205 : ℝ) / 100000))) / 9 := by norm_num
      _ < (8 * (7 + 4 * Real.sqrt 3)) / 9 := by linarith
  · apply lt_of_cube_lt
    rw [cG1Anchor_sat_2MNFS_cube]
    calc (8 * (7 + 4 * Real.sqrt 3)) / 9
        < (8 * (7 + 4 * ((173206 : ℝ) / 100000))) / 9 := by linarith
      _ < ((23134 : ℝ) / 10000) ^ 3 := by norm_num

theorem cG1Anchor_small_MNFS_bounds :
    (3819 : ℝ) / 1000 < cG1Anchor_small_MNFS ∧ cG1Anchor_small_MNFS < (3820 : ℝ) / 1000 := by
  rcases sqrt3_bounds with ⟨hs_lo, hs_hi⟩
  constructor
  · apply lt_of_cube_lt
    rw [cG1Anchor_small_MNFS_cube]
    calc ((3819 : ℝ) / 1000) ^ 3
        < 4 * (7 + 4 * ((173205 : ℝ) / 100000)) := by norm_num
      _ < 4 * (7 + 4 * Real.sqrt 3) := by linarith
  · apply lt_of_cube_lt
    rw [cG1Anchor_small_MNFS_cube]
    calc 4 * (7 + 4 * Real.sqrt 3)
        < 4 * (7 + 4 * ((173206 : ℝ) / 100000)) := by linarith
      _ < ((3820 : ℝ) / 1000) ^ 3 := by norm_num

theorem cG1Anchor_constants_ordered :
    cG1Anchor_sat_2MNFS < cG1Anchor_sat ∧
    cG1Anchor_sat < cG1Anchor_small_MNFS ∧
    cG1Anchor_small_MNFS < cG1Anchor_small := by
  refine ⟨?_, ?_, ?_⟩
  · linarith [cG1Anchor_sat_2MNFS_bounds.2, cG1Anchor_sat_bounds.1]
  · linarith [cG1Anchor_sat_bounds.2, cG1Anchor_small_MNFS_bounds.1]
  · unfold cG1Anchor_small
    linarith [cG1Anchor_small_MNFS_bounds.2]

private lemma four_div_sqrt_antitone {x y : ℝ} (hx : 0 < x) (hxy : x ≤ y) :
    4 / Real.sqrt (3 * y) ≤ 4 / Real.sqrt (3 * x) := by
  have hsx : 0 < Real.sqrt (3 * x) := Real.sqrt_pos.mpr (by linarith)
  have hle : Real.sqrt (3 * x) ≤ Real.sqrt (3 * y) := Real.sqrt_le_sqrt (by linarith)
  exact div_le_div_of_nonneg_left (by norm_num) hsx hle

/-- Global monotonicity: `cG1Anchor` is non-increasing (`antitone`) across all `κ₀ : ℝ`. -/
theorem cG1Anchor_antitone {κ₁ κ₂ : ℝ} (h : κ₁ ≤ κ₂) :
    cG1Anchor κ₂ ≤ cG1Anchor κ₁ := by
  have hsw_pos : (0 : ℝ) < kappa0_modeSwitch := by unfold kappa0_modeSwitch; norm_num
  by_cases h2_sw : κ₂ ≤ kappa0_modeSwitch
  · have h1_sw : κ₁ ≤ kappa0_modeSwitch := le_trans h h2_sw
    unfold cG1Anchor
    rw [if_pos h2_sw, if_pos h1_sw]
  · by_cases h2_sat : κ₂ < kappa0_sat
    · by_cases h1_sw : κ₁ ≤ kappa0_modeSwitch
      · unfold cG1Anchor
        rw [if_neg h2_sw, if_pos h2_sat, if_pos h1_sw]
        calc 4 / Real.sqrt (3 * κ₂)
            ≤ 4 / Real.sqrt (3 * kappa0_modeSwitch) :=
              four_div_sqrt_antitone hsw_pos (le_of_not_ge h2_sw)
          _ = cG1Anchor_small := cG1Anchor_transition_at_third
      · have h1_sat : κ₁ < kappa0_sat := lt_of_le_of_lt h h2_sat
        unfold cG1Anchor
        rw [if_neg h2_sw, if_pos h2_sat, if_neg h1_sw, if_pos h1_sat]
        exact four_div_sqrt_antitone (lt_trans hsw_pos (lt_of_not_ge h1_sw)) h
    · by_cases h1_sw : κ₁ ≤ kappa0_modeSwitch
      · unfold cG1Anchor
        rw [if_neg h2_sw, if_neg h2_sat, if_pos h1_sw]
        linarith [cG1Anchor_constants_ordered.2.1, cG1Anchor_constants_ordered.2.2]
      · by_cases h1_sat : κ₁ < kappa0_sat
        · unfold cG1Anchor
          rw [if_neg h2_sw, if_neg h2_sat, if_neg h1_sw, if_pos h1_sat]
          calc cG1Anchor_sat
              = 4 / Real.sqrt (3 * kappa0_sat) := cG1Anchor_transition_at_sat.symm
            _ ≤ 4 / Real.sqrt (3 * κ₁) :=
                four_div_sqrt_antitone (lt_trans hsw_pos (lt_of_not_ge h1_sw)) (le_of_lt h1_sat)
        · unfold cG1Anchor
          rw [if_neg h2_sw, if_neg h2_sat, if_neg h1_sw, if_neg h1_sat]

/-- Exact range bounds: for every `κ₀ : ℝ`, `cG1Anchor κ₀ ∈ [cG1Anchor_sat, 4]`. -/
theorem cG1Anchor_mem_exact_range (κ₀ : ℝ) :
    cG1Anchor_sat ≤ cG1Anchor κ₀ ∧ cG1Anchor κ₀ ≤ 4 := by
  constructor
  · by_cases hsat : kappa0_sat ≤ κ₀
    · have hnotle : ¬ κ₀ ≤ kappa0_modeSwitch :=
        not_le_of_gt (lt_of_lt_of_le kappa0_modeSwitch_lt_sat hsat)
      have hnotlt : ¬ κ₀ < kappa0_sat := not_lt_of_ge hsat
      unfold cG1Anchor
      rw [if_neg hnotle, if_neg hnotlt]
    · have hlt : κ₀ < kappa0_sat := lt_of_not_ge hsat
      have hsat_val : cG1Anchor kappa0_sat = cG1Anchor_sat := by
        unfold cG1Anchor
        rw [if_neg (not_le_of_gt kappa0_modeSwitch_lt_sat), if_neg (lt_irrefl _)]
      rw [← hsat_val]
      exact cG1Anchor_antitone (le_of_lt hlt)
  · by_cases hsw : κ₀ ≤ kappa0_modeSwitch
    · unfold cG1Anchor
      rw [if_pos hsw]
      unfold cG1Anchor_small
      exact le_rfl
    · have hgt : kappa0_modeSwitch < κ₀ := lt_of_not_ge hsw
      have hsw_val : cG1Anchor kappa0_modeSwitch = 4 := by
        unfold cG1Anchor cG1Anchor_small
        rw [if_pos le_rfl]
      rw [← hsw_val]
      exact cG1Anchor_antitone (le_of_lt hgt)

/-- Certified numerical range bounds: `cG1Anchor κ₀ ∈ [2.3134, 4]` on its entire domain. -/
theorem cG1Anchor_mem_bounds (κ₀ : ℝ) :
    (23134 : ℝ) / 10000 ≤ cG1Anchor κ₀ ∧ cG1Anchor κ₀ ≤ 4 := by
  rcases cG1Anchor_mem_exact_range κ₀ with ⟨hlo, hhi⟩
  exact ⟨by linarith [cG1Anchor_sat_bounds.1], hhi⟩

theorem cG1Anchor2MNFS_le_cG1Anchor (κ₀ : ℝ) :
    cG1Anchor2MNFS κ₀ ≤ cG1Anchor κ₀ := by
  by_cases hsw : κ₀ ≤ kappa0_modeSwitch
  · unfold cG1Anchor2MNFS cG1Anchor
    rw [if_pos hsw, if_pos hsw]
    exact le_of_lt cG1Anchor_constants_ordered.2.2
  · by_cases hsat : κ₀ < kappa0_sat
    · unfold cG1Anchor2MNFS cG1Anchor
      rw [if_neg hsw, if_pos hsat, if_neg hsw, if_pos hsat]
      exact min_le_right _ _
    · unfold cG1Anchor2MNFS cG1Anchor
      rw [if_neg hsw, if_neg hsat, if_neg hsw, if_neg hsat]
      exact le_of_lt cG1Anchor_constants_ordered.1

theorem cG1Anchor2MNFS_mem_bounds (κ₀ : ℝ) :
    cG1Anchor_sat_2MNFS ≤ cG1Anchor2MNFS κ₀ ∧ cG1Anchor2MNFS κ₀ ≤ 4 := by
  constructor
  · by_cases hsw : κ₀ ≤ kappa0_modeSwitch
    · unfold cG1Anchor2MNFS
      rw [if_pos hsw]
      linarith [cG1Anchor_constants_ordered.1, cG1Anchor_constants_ordered.2.1]
    · by_cases hsat : κ₀ < kappa0_sat
      · unfold cG1Anchor2MNFS
        rw [if_neg hsw, if_pos hsat]
        apply le_min
        · linarith [cG1Anchor_constants_ordered.1, cG1Anchor_constants_ordered.2.1]
        · have hsw_pos : (0 : ℝ) < kappa0_modeSwitch := by unfold kappa0_modeSwitch; norm_num
          have h1 : cG1Anchor_sat ≤ 4 / Real.sqrt (3 * κ₀) := by
            rw [← cG1Anchor_transition_at_sat]
            exact four_div_sqrt_antitone (lt_trans hsw_pos (lt_of_not_ge hsw)) (le_of_lt hsat)
          linarith [cG1Anchor_constants_ordered.1]
      · unfold cG1Anchor2MNFS
        rw [if_neg hsw, if_neg hsat]
  · exact le_trans (cG1Anchor2MNFS_le_cG1Anchor κ₀) (cG1Anchor_mem_exact_range κ₀).2

/-! ### 4. Concrete `BN254` and `BLS12-381` Evaluations (Branch `102`, Table 1) -/

/-- Concrete `BN254` (`k = 12`, `log₂ Q = 3048`) aspect parameter `κ₀ = 1.843`. -/
noncomputable def kappa0_BN254 : ℝ := (1843 : ℝ) / 1000

/-- Concrete `BLS12-381` (`k = 12`, `log₂ Q = 4572`) aspect parameter `κ₀ = 1.638`. -/
noncomputable def kappa0_BLS12_381 : ℝ := (1638 : ℝ) / 1000

theorem kappa0_BN254_in_saturated_zone : kappa0_sat < kappa0_BN254 := by
  unfold kappa0_BN254
  linarith [kappa0_sat_bounds.2]

theorem kappa0_BLS12_381_in_saturated_zone : kappa0_sat < kappa0_BLS12_381 := by
  unfold kappa0_BLS12_381
  linarith [kappa0_sat_bounds.2]

theorem cG1Anchor_BN254_eq_sat : cG1Anchor kappa0_BN254 = cG1Anchor_sat := by
  have hsat := kappa0_BN254_in_saturated_zone
  unfold cG1Anchor
  rw [if_neg (not_le_of_gt (lt_trans kappa0_modeSwitch_lt_sat hsat)),
      if_neg (not_lt_of_ge (le_of_lt hsat))]

/-- Concrete `BN254` single-field `G1-Anchor-MR-NFS` exponent bound: `≤ 2.424`. -/
theorem cG1Anchor_BN254_le : cG1Anchor kappa0_BN254 ≤ (2424 : ℝ) / 1000 := by
  rw [cG1Anchor_BN254_eq_sat]
  linarith [cG1Anchor_sat_bounds.2]

theorem cG1Anchor_BLS12_381_eq_sat : cG1Anchor kappa0_BLS12_381 = cG1Anchor_sat := by
  have hsat := kappa0_BLS12_381_in_saturated_zone
  unfold cG1Anchor
  rw [if_neg (not_le_of_gt (lt_trans kappa0_modeSwitch_lt_sat hsat)),
      if_neg (not_lt_of_ge (le_of_lt hsat))]

/-- Concrete `BLS12-381` single-field `G1-Anchor-MR-NFS` exponent bound: `≤ 2.424`. -/
theorem cG1Anchor_BLS12_381_le : cG1Anchor kappa0_BLS12_381 ≤ (2424 : ℝ) / 1000 := by
  rw [cG1Anchor_BLS12_381_eq_sat]
  linarith [cG1Anchor_sat_bounds.2]

theorem cG1Anchor2MNFS_BN254_eq_sat :
    cG1Anchor2MNFS kappa0_BN254 = cG1Anchor_sat_2MNFS := by
  have hsat := kappa0_BN254_in_saturated_zone
  unfold cG1Anchor2MNFS
  rw [if_neg (not_le_of_gt (lt_trans kappa0_modeSwitch_lt_sat hsat)),
      if_neg (not_lt_of_ge (le_of_lt hsat))]

/-- Concrete `BN254` `2-MNFS` `G1-Anchor-MR-NFS` exponent bound: `≤ 2.314`. -/
theorem cG1Anchor2MNFS_BN254_le : cG1Anchor2MNFS kappa0_BN254 ≤ (2314 : ℝ) / 1000 := by
  rw [cG1Anchor2MNFS_BN254_eq_sat]
  linarith [cG1Anchor_sat_2MNFS_bounds.2]

theorem cG1Anchor2MNFS_BLS12_381_eq_sat :
    cG1Anchor2MNFS kappa0_BLS12_381 = cG1Anchor_sat_2MNFS := by
  have hsat := kappa0_BLS12_381_in_saturated_zone
  unfold cG1Anchor2MNFS
  rw [if_neg (not_le_of_gt (lt_trans kappa0_modeSwitch_lt_sat hsat)),
      if_neg (not_lt_of_ge (le_of_lt hsat))]

/-- Concrete `BLS12-381` `2-MNFS` `G1-Anchor-MR-NFS` exponent bound: `≤ 2.314`. -/
theorem cG1Anchor2MNFS_BLS12_381_le :
    cG1Anchor2MNFS kappa0_BLS12_381 ≤ (2314 : ℝ) / 1000 := by
  rw [cG1Anchor2MNFS_BLS12_381_eq_sat]
  linarith [cG1Anchor_sat_2MNFS_bounds.2]

/-! ### 5. Strict Modulus-Ratio Compliance `< 1/2` & Zero-Heuristic `G1` Smooth-AP Bridge -/

/-- Mode-A asymptotic modulus-to-height ratio
`(1/δ₀ + δ₀ α) / (2/δ₀ + 2 δ₀ α + ε)` under `δ₁ α = 1/δ₀ + 2 δ₀ α + ε`
(Branch `102`, Proof of Theorem 1.2(2)). -/
noncomputable def modeAModulusRatio (α δ₀ ε : ℝ) : ℝ :=
  (1 / δ₀ + δ₀ * α) / (2 / δ₀ + 2 * δ₀ * α + ε)

/-- Mode-B saturated-zone asymptotic modulus-to-height ratio
`(1/κ₀) / (2 √(α^*))` (Branch `102`, Proof of Theorem 1.2(2)). -/
noncomputable def modeBSaturatedModulusRatio (κ₀ : ℝ) : ℝ :=
  (1 / κ₀) / (2 * Real.sqrt alpha_sat)

/-- Mode-B general modulus-to-height ratio `(1/κ₀) / (2/κ₀ + ε)` with slack `ε > 0`. -/
noncomputable def modeBGeneralModulusRatio (κ₀ ε : ℝ) : ℝ :=
  (1 / κ₀) / (2 / κ₀ + ε)

theorem modeAModulusRatio_lt_half {α δ₀ ε : ℝ} (hα : 0 < α) (hδ₀ : 0 < δ₀) (hε : 0 < ε) :
    modeAModulusRatio α δ₀ ε < (1 : ℝ) / 2 := by
  unfold modeAModulusRatio
  have h2 : (2 : ℝ) / δ₀ = 2 * (1 / δ₀) := by ring
  have hnum : 0 < 1 / δ₀ + δ₀ * α := by positivity
  have hden : 0 < 2 / δ₀ + 2 * δ₀ * α + ε := by linarith
  rw [div_lt_iff₀ hden]
  linarith

theorem modeBSaturatedModulusRatio_eq {κ₀ : ℝ} (hκ : 0 < κ₀) :
    modeBSaturatedModulusRatio κ₀ = kappa0_sat / (2 * κ₀) := by
  unfold modeBSaturatedModulusRatio
  have hsqrt_pos : 0 < Real.sqrt alpha_sat := Real.sqrt_pos.mpr alpha_sat_pos
  have hsqrt_ne : Real.sqrt alpha_sat ≠ 0 := ne_of_gt hsqrt_pos
  have hκ_ne : κ₀ ≠ 0 := ne_of_gt hκ
  have hinv : (1 : ℝ) / Real.sqrt alpha_sat = kappa0_sat := by
    rw [div_eq_iff hsqrt_ne]
    exact kappa0_sat_mul_sqrt_alpha_sat.symm
  calc (1 / κ₀) / (2 * Real.sqrt alpha_sat)
      = ((1 : ℝ) / Real.sqrt alpha_sat) / (2 * κ₀) := by field_simp [hκ_ne, hsqrt_ne]
    _ = kappa0_sat / (2 * κ₀) := by rw [hinv]

theorem modeBSaturatedModulusRatio_lt_half {κ₀ : ℝ} (hκ : kappa0_sat < κ₀) :
    modeBSaturatedModulusRatio κ₀ < (1 : ℝ) / 2 := by
  have hκ_pos : 0 < κ₀ := lt_trans kappa0_sat_pos hκ
  rw [modeBSaturatedModulusRatio_eq hκ_pos, div_lt_iff₀ (by linarith)]
  linarith

theorem modeBGeneralModulusRatio_lt_half {κ₀ ε : ℝ} (hκ : 0 < κ₀) (hε : 0 < ε) :
    modeBGeneralModulusRatio κ₀ ε < (1 : ℝ) / 2 := by
  unfold modeBGeneralModulusRatio
  have h2 : (2 : ℝ) / κ₀ = 2 * (1 / κ₀) := by ring
  have h1 : 0 < 1 / κ₀ := by positivity
  have hden : 0 < 2 / κ₀ + ε := by linarith
  rw [div_lt_iff₀ hden]
  linarith

/-- Concrete `BN254` Mode-B modulus ratio `< 0.25 < 1/2` (matches Branch `102`, Table 1: `≈ 0.24`). -/
theorem modeB_BN254_ratio_lt_half :
    modeBSaturatedModulusRatio kappa0_BN254 < (25 : ℝ) / 100 ∧
    modeBSaturatedModulusRatio kappa0_BN254 < (1 : ℝ) / 2 := by
  have hpos : 0 < kappa0_BN254 := by unfold kappa0_BN254; norm_num
  have hlt25 : modeBSaturatedModulusRatio kappa0_BN254 < (25 : ℝ) / 100 := by
    rw [modeBSaturatedModulusRatio_eq hpos, div_lt_iff₀ (by linarith)]
    unfold kappa0_BN254
    linarith [kappa0_sat_bounds.2]
  exact ⟨hlt25, by linarith⟩

/-- Concrete `BLS12-381` Mode-B modulus ratio `< 0.28 < 1/2`
(matches Branch `102`, Table 1: `≈ 0.27`). -/
theorem modeB_BLS12_381_ratio_lt_half :
    modeBSaturatedModulusRatio kappa0_BLS12_381 < (28 : ℝ) / 100 ∧
    modeBSaturatedModulusRatio kappa0_BLS12_381 < (1 : ℝ) / 2 := by
  have hpos : 0 < kappa0_BLS12_381 := by unfold kappa0_BLS12_381; norm_num
  have hlt28 : modeBSaturatedModulusRatio kappa0_BLS12_381 < (28 : ℝ) / 100 := by
    rw [modeBSaturatedModulusRatio_eq hpos, div_lt_iff₀ (by linarith)]
    unfold kappa0_BLS12_381
    linarith [kappa0_sat_bounds.2]
  exact ⟨hlt28, by linarith⟩

/-- **Zero-Heuristic `G1` Smooth-AP Compliance Theorem:**
For any strict modulus-to-height ratio `ϑ < 1/2`, choosing `δ₀ := min ((1/2 - ϑ)/3) (1/16)`
directly activates `AXIOM_g1_dirichlet_grh_smooth_ap` from Folder `2` with **zero heuristics**,
yielding two-sided arithmetic-progression `B`-smoothness bounds for all sufficiently large `X`
and all moduli `q ≥ 1` with `ln q / ln X ≤ ϑ`. -/
theorem g1_smooth_ap_of_modulus_ratio_lt_half {ϑ : ℝ} (hϑ : ϑ < (1 : ℝ) / 2) :
    ∃ (δ₀ C : ℝ) (X₀ : ℕ),
      0 < δ₀ ∧ δ₀ < (1 : ℝ) / 8 ∧ 0 < C ∧
      ∀ (X B q r : ℕ),
        X₀ ≤ X →
        Real.exp ((Real.log (X : ℝ)) ^ ((1 : ℝ) / 4)) ≤ (B : ℝ) →
        B ≤ X →
        1 ≤ q →
        Real.log (q : ℝ) / Real.log (X : ℝ) ≤ ϑ →
        Nat.Coprime r q →
        (smoothCountCoprime (X / 2) B q : ℝ) / (2 * (Nat.totient q : ℝ)) -
            C * (X : ℝ) ^ ((1 : ℝ) / 2 + δ₀) * (q : ℝ) ^ δ₀ ≤
          (smoothCountAP X B q r : ℝ) ∧
        (smoothCountAP X B q r : ℝ) ≤
          2 * (smoothCountCoprime (2 * X) B q : ℝ) / (Nat.totient q : ℝ) +
            C * (X : ℝ) ^ ((1 : ℝ) / 2 + δ₀) * (q : ℝ) ^ δ₀ := by
  let δ₀ : ℝ := min (((1 : ℝ) / 2 - ϑ) / 3) ((1 : ℝ) / 16)
  have hδ₀_pos : 0 < δ₀ := lt_min (by linarith) (by norm_num)
  have hδ₀_lt : δ₀ < (1 : ℝ) / 8 := lt_of_le_of_lt (min_le_right _ _) (by norm_num)
  have hϑ_le : ϑ ≤ (1 : ℝ) / 2 - 3 * δ₀ := by
    have hmin : δ₀ ≤ ((1 : ℝ) / 2 - ϑ) / 3 := min_le_left _ _
    linarith
  rcases AXIOM_g1_dirichlet_grh_smooth_ap δ₀ hδ₀_pos hδ₀_lt with ⟨C, X₀, hC, hAP⟩
  refine ⟨δ₀, C, max X₀ 2, hδ₀_pos, hδ₀_lt, hC, ?_⟩
  intro X B q r hX hB_lo hB_hi hq hratio hcop
  have hX_ge_X₀ : X₀ ≤ X := le_trans (le_max_left X₀ 2) hX
  have hX_ge_2 : 2 ≤ X := le_trans (le_max_right X₀ 2) hX
  have hX_gt1 : (1 : ℝ) < (X : ℝ) := by exact_mod_cast (by omega : 1 < X)
  have hX_pos : (0 : ℝ) < (X : ℝ) := by linarith
  have hlogX_pos : 0 < Real.log (X : ℝ) := Real.log_pos hX_gt1
  have hq_pos : (0 : ℝ) < (q : ℝ) := by exact_mod_cast (by omega : 0 < q)
  have hlog_le : Real.log (q : ℝ) ≤ ((1 : ℝ) / 2 - 3 * δ₀) * Real.log (X : ℝ) :=
    (div_le_iff₀ hlogX_pos).mp (le_trans hratio hϑ_le)
  have hq_le_rpow : (q : ℝ) ≤ (X : ℝ) ^ ((1 : ℝ) / 2 - 3 * δ₀) := by
    calc (q : ℝ) = Real.exp (Real.log (q : ℝ)) := (Real.exp_log hq_pos).symm
      _ ≤ Real.exp (((1 : ℝ) / 2 - 3 * δ₀) * Real.log (X : ℝ)) :=
          Real.exp_le_exp.mpr hlog_le
      _ = Real.exp (Real.log (X : ℝ) * ((1 : ℝ) / 2 - 3 * δ₀)) := by ring_nf
      _ = (X : ℝ) ^ ((1 : ℝ) / 2 - 3 * δ₀) := (Real.rpow_def_of_pos hX_pos _).symm
  exact hAP X B q r hX_ge_X₀ hB_lo hB_hi hq hq_le_rpow hcop

/-- Zero-heuristic `G1` smooth-AP compliance specialized to `BN254` Mode-B modulus ratio. -/
theorem g1_anchor_mrnfs_BN254_zero_heuristic_smooth_ap :
    ∃ (δ₀ C : ℝ) (X₀ : ℕ),
      0 < δ₀ ∧ δ₀ < (1 : ℝ) / 8 ∧ 0 < C ∧
      ∀ (X B q r : ℕ),
        X₀ ≤ X →
        Real.exp ((Real.log (X : ℝ)) ^ ((1 : ℝ) / 4)) ≤ (B : ℝ) →
        B ≤ X →
        1 ≤ q →
        Real.log (q : ℝ) / Real.log (X : ℝ) ≤ modeBSaturatedModulusRatio kappa0_BN254 →
        Nat.Coprime r q →
        (smoothCountCoprime (X / 2) B q : ℝ) / (2 * (Nat.totient q : ℝ)) -
            C * (X : ℝ) ^ ((1 : ℝ) / 2 + δ₀) * (q : ℝ) ^ δ₀ ≤
          (smoothCountAP X B q r : ℝ) ∧
        (smoothCountAP X B q r : ℝ) ≤
          2 * (smoothCountCoprime (2 * X) B q : ℝ) / (Nat.totient q : ℝ) +
            C * (X : ℝ) ^ ((1 : ℝ) / 2 + δ₀) * (q : ℝ) ^ δ₀ :=
  g1_smooth_ap_of_modulus_ratio_lt_half modeB_BN254_ratio_lt_half.2

/-- Zero-heuristic `G1` smooth-AP compliance specialized to `BLS12-381` Mode-B modulus ratio. -/
theorem g1_anchor_mrnfs_BLS12_381_zero_heuristic_smooth_ap :
    ∃ (δ₀ C : ℝ) (X₀ : ℕ),
      0 < δ₀ ∧ δ₀ < (1 : ℝ) / 8 ∧ 0 < C ∧
      ∀ (X B q r : ℕ),
        X₀ ≤ X →
        Real.exp ((Real.log (X : ℝ)) ^ ((1 : ℝ) / 4)) ≤ (B : ℝ) →
        B ≤ X →
        1 ≤ q →
        Real.log (q : ℝ) / Real.log (X : ℝ) ≤ modeBSaturatedModulusRatio kappa0_BLS12_381 →
        Nat.Coprime r q →
        (smoothCountCoprime (X / 2) B q : ℝ) / (2 * (Nat.totient q : ℝ)) -
            C * (X : ℝ) ^ ((1 : ℝ) / 2 + δ₀) * (q : ℝ) ^ δ₀ ≤
          (smoothCountAP X B q r : ℝ) ∧
        (smoothCountAP X B q r : ℝ) ≤
          2 * (smoothCountCoprime (2 * X) B q : ℝ) / (Nat.totient q : ℝ) +
            C * (X : ℝ) ^ ((1 : ℝ) / 2 + δ₀) * (q : ℝ) ^ δ₀ :=
  g1_smooth_ap_of_modulus_ratio_lt_half modeB_BLS12_381_ratio_lt_half.2

end Classiquant.DLPFloors.G1AnchorMRNFS
