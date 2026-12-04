import «0_Prelude»
import Mathlib.Analysis.Real.Sqrt
import Mathlib.Analysis.SpecialFunctions.Pow.Real
import Mathlib.Tactic

/-!
# ClassiQuant Folder `16` — Online Preprocessed `DLP` Variational Floors & `vOW` Crossovers (`OnlineDLPFloors`)

100% pure Mathlib formalization (**ZERO `AXIOM_*`, ZERO `HEURISTIC_*`, ZERO `sorry`**) of the
variational exponent floors and concrete multi-target crossovers from **Branches `38`, `44`, `63`,
& `104`**:

1. **Continuous Early-Abort ECM Online `𝔽_p^*` `DLP` Floor (Branch `38`, Theorems 1.1 & 1.2):**
   `cOnlineFp := (4 / 3) ^ (1 / 3) ≈ 1.1006424`, exact variational optimality, and Stage-1 `1/3` wall.
2. **Even-`k` Pairing Online `𝔽_{p^k}^*` `DLP` Floor (Branch `44`, Theorem 1.1):**
   `cOnlinePairing := (2 / 3) ^ (1 / 3) ≈ 0.8735805`, exact variational optimality, and standard-
   preprocessing dominance `betaStdTNFS μ < cStage1 θ₀ ↔ μ < 3 * θ₀`.
3. **Hidden `L_Q[1/4]` Stage-2 Smoothness-Testing Floor (Branch `44`, Theorems 1.2 & 2.1(3)):**
   `1 / 4 ≤ stage2DirectExp α` and `max ((1 - α) / 2) (1 / 4) ≤ stage2SmoothTestExp α α'`.
4. **Wave 19 Branch `104` — Sublattice Norm Amplification, Cyclotomic `G_T` Inversion, Shell
   Bootstrapping, & Exact `vOW` Crossover:**
   - Stage-1 `(r / s)` sublattice norm amplification (`stage1SublatticeLogNorm`),
   - Zero-cost cyclotomic `G_T` Frobenius inversion (`z^(p^m) * z = 1`),
   - Quasi-linear shell bootstrapping threshold (`(1 - γ) / 2 < γ ↔ 1 / 3 < γ`),
   - Exact `vOW` distinguished-point multi-target crossover law (`s_mem ≥ n_grp - 2 * e_online`)
     and concrete crossovers (`DSA-2048` `146`b, `BN254` `160`b, `BLS12-381` `143`b).
-/

namespace Classiquant.DLPFloors.OnlineDLPFloors

open Classiquant.Prelude

/-! ### 1. General Stage-1 Continuous Early-Abort ECM Variational Floor -/

/-- General continuous early-abort ECM Stage-1 `L_Q[1/3, ·]` constant `((4 / 3) * θ₀) ^ (1 / 3)`
for lift norm exponent `θ₀ > 0` (`θ₀ = 1` for `𝔽_p^*`, `θ₀ = 1 / 2` for even-`k` pairing fields). -/
noncomputable def cStage1 (θ₀ : ℝ) : ℝ := (4 * θ₀ / 3) ^ ((1 : ℝ) / 3)

/-- Optimal top smoothness-bound `L_Q[2/3, ·]` constant `((3 / 4) * θ₀ ^ 2) ^ (1 / 3)` attained
by continuous early-abort ECM for lift norm exponent `θ₀ > 0`. -/
noncomputable def betaMaxStage1 (θ₀ : ℝ) : ℝ := (3 * θ₀ ^ 2 / 4) ^ ((1 : ℝ) / 3)

/-- Continuous early-abort ECM variational objective `T_EA(θ₀, x) = (2 / 3) * x + 4 * θ₀ / (9 * x ^ 2)`
parameterized by the top ECM exponent `x > 0` (Branches `38` & `44`, Theorem 1.1). -/
noncomputable def continuousEarlyAbortObj (θ₀ x : ℝ) : ℝ :=
  (2 : ℝ) / 3 * x + 4 * θ₀ / (9 * x ^ 2)

/-- Continuous early-abort ECM variational objective parameterized by the top smoothness bound
exponent `β > 0` (`x = √(4 / 3 * β)`): `(2 / 3) * √(4 / 3 * β) + θ₀ / (3 * β)`. -/
noncomputable def continuousEarlyAbortBetaObj (θ₀ β : ℝ) : ℝ :=
  (2 : ℝ) / 3 * Real.sqrt (4 / 3 * β) + θ₀ / (3 * β)

lemma cStage1_cube {θ₀ : ℝ} (hθ : 0 ≤ θ₀) : cStage1 θ₀ ^ 3 = 4 * θ₀ / 3 := by
  unfold cStage1
  exact rpow_one_third_cube (by positivity)

lemma cStage1_pos {θ₀ : ℝ} (hθ : 0 < θ₀) : 0 < cStage1 θ₀ := by
  unfold cStage1
  exact Real.rpow_pos_of_pos (by positivity) _

lemma betaMaxStage1_cube {θ₀ : ℝ} (_hθ : 0 ≤ θ₀) : betaMaxStage1 θ₀ ^ 3 = 3 * θ₀ ^ 2 / 4 := by
  unfold betaMaxStage1
  exact rpow_one_third_cube (by positivity)

lemma betaMaxStage1_pos {θ₀ : ℝ} (hθ : 0 < θ₀) : 0 < betaMaxStage1 θ₀ := by
  unfold betaMaxStage1
  exact Real.rpow_pos_of_pos (by positivity) _

lemma betaMaxStage1_eq_three_fourths_cStage1_sq {θ₀ : ℝ} (hθ : 0 ≤ θ₀) :
    betaMaxStage1 θ₀ = (3 : ℝ) / 4 * cStage1 θ₀ ^ 2 := by
  apply eq_of_cube_eq
  rw [betaMaxStage1_cube hθ]
  have hc : cStage1 θ₀ ^ 3 = 4 * θ₀ / 3 := cStage1_cube hθ
  calc
    3 * θ₀ ^ 2 / 4 = 27 / 64 * (4 * θ₀ / 3) ^ 2 := by ring
    _ = 27 / 64 * (cStage1 θ₀ ^ 3) ^ 2 := by rw [hc]
    _ = ((3 : ℝ) / 4 * cStage1 θ₀ ^ 2) ^ 3 := by ring

/-- Exact algebraic excess identity for the continuous early-abort variational objective:
`T_EA(θ₀, x) - cStage1 θ₀ = (x - cStage1 θ₀) ^ 2 * (2 * x + cStage1 θ₀) / (3 * x ^ 2)`. -/
theorem continuousEarlyAbortObj_sub_eq {θ₀ x : ℝ} (hθ : 0 ≤ θ₀) (hx : x ≠ 0) :
    continuousEarlyAbortObj θ₀ x - cStage1 θ₀ =
      (x - cStage1 θ₀) ^ 2 * (2 * x + cStage1 θ₀) / (3 * x ^ 2) := by
  unfold continuousEarlyAbortObj
  have hc : cStage1 θ₀ ^ 3 = 4 * θ₀ / 3 := cStage1_cube hθ
  have hθ' : 4 * θ₀ = 3 * cStage1 θ₀ ^ 3 := by linarith
  rw [hθ']
  field_simp [hx]
  ring

/-- Exact variational lower bound: for every `θ₀ > 0` and `x > 0`,
`cStage1 θ₀ ≤ (2 / 3) * x + 4 * θ₀ / (9 * x ^ 2)`. -/
theorem continuousEarlyAbortObj_ge {θ₀ x : ℝ} (hθ : 0 < θ₀) (hx : 0 < x) :
    cStage1 θ₀ ≤ continuousEarlyAbortObj θ₀ x := by
  have hsub := continuousEarlyAbortObj_sub_eq (le_of_lt hθ) (ne_of_gt hx)
  have hc : 0 < cStage1 θ₀ := cStage1_pos hθ
  have hnn : 0 ≤ (x - cStage1 θ₀) ^ 2 * (2 * x + cStage1 θ₀) / (3 * x ^ 2) := by positivity
  linarith

/-- Unique minimizer characterization: `continuousEarlyAbortObj θ₀ x = cStage1 θ₀ ↔ x = cStage1 θ₀`. -/
theorem continuousEarlyAbortObj_eq_iff {θ₀ x : ℝ} (hθ : 0 < θ₀) (hx : 0 < x) :
    continuousEarlyAbortObj θ₀ x = cStage1 θ₀ ↔ x = cStage1 θ₀ := by
  constructor
  · intro heq
    have hsub := continuousEarlyAbortObj_sub_eq (le_of_lt hθ) (ne_of_gt hx)
    have hzero : (x - cStage1 θ₀) ^ 2 * (2 * x + cStage1 θ₀) / (3 * x ^ 2) = 0 := by linarith
    have hc : 0 < cStage1 θ₀ := cStage1_pos hθ
    have hden : 0 < 3 * x ^ 2 := by positivity
    have hnum : (x - cStage1 θ₀) ^ 2 * (2 * x + cStage1 θ₀) = 0 :=
      (div_eq_zero_iff.mp hzero).resolve_right (ne_of_gt hden)
    have hfac : 0 < 2 * x + cStage1 θ₀ := by linarith
    have hsq : (x - cStage1 θ₀) ^ 2 = 0 :=
      (mul_eq_zero.mp hnum).resolve_right (ne_of_gt hfac)
    have hdiff : x - cStage1 θ₀ = 0 := sq_eq_zero_iff.mp hsq
    linarith
  · intro heq
    have hsub := continuousEarlyAbortObj_sub_eq (le_of_lt hθ) (ne_of_gt hx)
    rw [heq] at hsub ⊢
    have h0 :
        (cStage1 θ₀ - cStage1 θ₀) ^ 2 * (2 * cStage1 θ₀ + cStage1 θ₀) /
          (3 * cStage1 θ₀ ^ 2) = 0 := by
      ring
    linarith

lemma continuousEarlyAbortBetaObj_eq_obj {θ₀ β : ℝ} (hβ : 0 < β) :
    continuousEarlyAbortBetaObj θ₀ β = continuousEarlyAbortObj θ₀ (Real.sqrt (4 / 3 * β)) := by
  unfold continuousEarlyAbortBetaObj continuousEarlyAbortObj
  rw [Real.sq_sqrt (by positivity)]
  field_simp [ne_of_gt hβ]
  ring

/-- Top-smoothness-bound variational lower bound: for every `θ₀ > 0` and `β > 0`,
`cStage1 θ₀ ≤ (2 / 3) * √(4 / 3 * β) + θ₀ / (3 * β)`. -/
theorem continuousEarlyAbortBetaObj_ge {θ₀ β : ℝ} (hθ : 0 < θ₀) (hβ : 0 < β) :
    cStage1 θ₀ ≤ continuousEarlyAbortBetaObj θ₀ β := by
  rw [continuousEarlyAbortBetaObj_eq_obj hβ]
  exact continuousEarlyAbortObj_ge hθ (Real.sqrt_pos.mpr (by positivity))

/-- Unique top-smoothness-bound minimizer:
`continuousEarlyAbortBetaObj θ₀ β = cStage1 θ₀ ↔ β = betaMaxStage1 θ₀`. -/
theorem continuousEarlyAbortBetaObj_eq_iff {θ₀ β : ℝ} (hθ : 0 < θ₀) (hβ : 0 < β) :
    continuousEarlyAbortBetaObj θ₀ β = cStage1 θ₀ ↔ β = betaMaxStage1 θ₀ := by
  rw [continuousEarlyAbortBetaObj_eq_obj hβ,
    continuousEarlyAbortObj_eq_iff hθ (Real.sqrt_pos.mpr (by positivity)),
    betaMaxStage1_eq_three_fourths_cStage1_sq (le_of_lt hθ)]
  have hc : 0 < cStage1 θ₀ := cStage1_pos hθ
  constructor
  · intro h
    have hsq : (Real.sqrt (4 / 3 * β)) ^ 2 = cStage1 θ₀ ^ 2 := by rw [h]
    rw [Real.sq_sqrt (by positivity)] at hsq
    linarith
  · intro h
    rw [h]
    have hmul : (4 : ℝ) / 3 * ((3 : ℝ) / 4 * cStage1 θ₀ ^ 2) = cStage1 θ₀ ^ 2 := by ring
    rw [hmul, Real.sqrt_sq (le_of_lt hc)]

/-! ### 2. Continuous Early-Abort ECM Online `𝔽_p^*` `DLP` Exponent (Branch `38`) -/

/-- Continuous early-abort ECM online `𝔽_p^*` `DLP` exponent `cOnlineFp := (4 / 3) ^ (1 / 3) ≈ 1.10064`
(Branch `38`, Theorem 1.1). -/
noncomputable def cOnlineFp : ℝ := ((4 : ℝ) / 3) ^ ((1 : ℝ) / 3)

/-- Single-stage (`K = 1`, no early abort) ECM online `𝔽_p^*` `DLP` exponent `3 ^ (1 / 3) ≈ 1.44225`
(Branch `38`, Theorem 1.1). -/
noncomputable def cOnlineFpNoAbort : ℝ := (3 : ℝ) ^ ((1 : ℝ) / 3)

lemma cOnlineFp_eq_cStage1 : cOnlineFp = cStage1 1 := by
  unfold cOnlineFp cStage1
  norm_num

theorem cOnlineFp_cube : cOnlineFp ^ 3 = (4 : ℝ) / 3 := by
  unfold cOnlineFp
  exact rpow_one_third_cube (by norm_num)

lemma cOnlineFp_pos : 0 < cOnlineFp := by
  unfold cOnlineFp
  exact Real.rpow_pos_of_pos (by norm_num) _

/-- Verified numerical bracket `1.10 < cOnlineFp < 1.11` (`cOnlineFp ≈ 1.1006424`). -/
theorem cOnlineFp_bounds : (11 : ℝ) / 10 < cOnlineFp ∧ cOnlineFp < (111 : ℝ) / 100 := by
  constructor
  · apply lt_of_cube_lt
    rw [cOnlineFp_cube]
    norm_num
  · apply lt_of_cube_lt
    rw [cOnlineFp_cube]
    norm_num

/-- Exact variational lower bound for online `𝔽_p^*` `DLP` continuous early-abort ECM:
for all `x > 0`, `cOnlineFp ≤ (2 / 3) * x + 4 / (9 * x ^ 2)`. -/
theorem cOnlineFp_variational_ge {x : ℝ} (hx : 0 < x) :
    cOnlineFp ≤ (2 : ℝ) / 3 * x + 4 / (9 * x ^ 2) := by
  rw [cOnlineFp_eq_cStage1]
  have h := continuousEarlyAbortObj_ge (θ₀ := 1) (by norm_num) hx
  unfold continuousEarlyAbortObj at h
  rw [mul_one] at h
  exact h

/-- Unique minimizer for online `𝔽_p^*` `DLP` continuous early-abort ECM:
`(2 / 3) * x + 4 / (9 * x ^ 2) = cOnlineFp ↔ x = cOnlineFp`. -/
theorem cOnlineFp_variational_eq_iff {x : ℝ} (hx : 0 < x) :
    (2 : ℝ) / 3 * x + 4 / (9 * x ^ 2) = cOnlineFp ↔ x = cOnlineFp := by
  rw [cOnlineFp_eq_cStage1]
  have h := continuousEarlyAbortObj_eq_iff (θ₀ := 1) (by norm_num) hx
  unfold continuousEarlyAbortObj at h
  rw [mul_one] at h
  exact h

/-- Top-smoothness-bound variational lower bound for online `𝔽_p^*` `DLP`:
for all `β > 0`, `cOnlineFp ≤ (2 / 3) * √(4 / 3 * β) + 1 / (3 * β)`, with equality iff
`β = (3 / 4) ^ (1 / 3)`. -/
theorem cOnlineFp_beta_variational_ge {β : ℝ} (hβ : 0 < β) :
    cOnlineFp ≤ (2 : ℝ) / 3 * Real.sqrt (4 / 3 * β) + 1 / (3 * β) := by
  rw [cOnlineFp_eq_cStage1]
  exact continuousEarlyAbortBetaObj_ge (θ₀ := 1) (by norm_num) hβ

theorem cOnlineFp_beta_variational_eq_iff {β : ℝ} (hβ : 0 < β) :
    (2 : ℝ) / 3 * Real.sqrt (4 / 3 * β) + 1 / (3 * β) = cOnlineFp ↔
      β = ((3 : ℝ) / 4) ^ ((1 : ℝ) / 3) := by
  rw [cOnlineFp_eq_cStage1]
  have h := continuousEarlyAbortBetaObj_eq_iff (θ₀ := 1) (by norm_num) hβ
  have hbm : betaMaxStage1 1 = ((3 : ℝ) / 4) ^ ((1 : ℝ) / 3) := by
    unfold betaMaxStage1
    norm_num
  rw [hbm] at h
  exact h

theorem cOnlineFpNoAbort_cube : cOnlineFpNoAbort ^ 3 = 3 := by
  unfold cOnlineFpNoAbort
  exact rpow_one_third_cube (by norm_num)

/-- Continuous early-abort strictly improves single-stage (`K = 1`) ECM:
`cOnlineFp = (4 / 3) ^ (1 / 3) < 3 ^ (1 / 3) = cOnlineFpNoAbort`. -/
theorem cOnlineFp_lt_noAbort : cOnlineFp < cOnlineFpNoAbort := by
  apply lt_of_cube_lt
  rw [cOnlineFp_cube, cOnlineFpNoAbort_cube]
  norm_num

/-- Single-stage (`K = 1`) ECM variational lower bound: for all `x > 0`,
`3 ^ (1 / 3) ≤ x + 4 / (9 * x ^ 2)` (attained at `x = (8 / 9) ^ (1 / 3)`). -/
theorem cOnlineFpNoAbort_variational_ge {x : ℝ} (hx : 0 < x) :
    cOnlineFpNoAbort ≤ x + 4 / (9 * x ^ 2) := by
  set x₀ : ℝ := ((8 : ℝ) / 9) ^ ((1 : ℝ) / 3)
  have hx0_cube : x₀ ^ 3 = (8 : ℝ) / 9 := rpow_one_third_cube (by norm_num)
  have hx0_pos : 0 < x₀ := Real.rpow_pos_of_pos (by norm_num) _
  have hc_eq : cOnlineFpNoAbort = (3 : ℝ) / 2 * x₀ := by
    apply eq_of_cube_eq
    rw [cOnlineFpNoAbort_cube]
    calc
      (3 : ℝ) = 27 / 8 * ((8 : ℝ) / 9) := by norm_num
      _ = 27 / 8 * x₀ ^ 3 := by rw [hx0_cube]
      _ = ((3 : ℝ) / 2 * x₀) ^ 3 := by ring
  have hid : x + 4 / (9 * x ^ 2) - (3 : ℝ) / 2 * x₀ =
      (x - x₀) ^ 2 * (2 * x + x₀) / (2 * x ^ 2) := by
    have h49 : (4 : ℝ) = 9 / 2 * x₀ ^ 3 := by linarith
    rw [h49]
    field_simp [ne_of_gt hx]
    ring
  have hnn : 0 ≤ (x - x₀) ^ 2 * (2 * x + x₀) / (2 * x ^ 2) := by positivity
  rw [hc_eq]
  linarith

/-- Universal Stage-1 `1 / 3` exponent wall (Branches `38` & `44`): balancing smoothness-probability
inverse `1 - α₁` against ECM extraction `α₁ / 2` forces `max (1 - α₁) (α₁ / 2) ≥ 1 / 3`. -/
theorem stage1_ecm_exponent_floor (α₁ : ℝ) :
    (1 : ℝ) / 3 ≤ max (1 - α₁) (α₁ / 2) := by
  by_cases h : α₁ ≤ (2 : ℝ) / 3
  · exact le_trans (by linarith) (le_max_left _ _)
  · exact le_trans (by linarith) (le_max_right _ _)

/-- Exact attainment of the Stage-1 `1 / 3` exponent wall iff `α₁ = 2 / 3`. -/
theorem stage1_ecm_exponent_floor_eq_iff (α₁ : ℝ) :
    max (1 - α₁) (α₁ / 2) = (1 : ℝ) / 3 ↔ α₁ = (2 : ℝ) / 3 := by
  constructor
  · intro h
    have h1 : 1 - α₁ ≤ (1 : ℝ) / 3 := h ▸ le_max_left _ _
    have h2 : α₁ / 2 ≤ (1 : ℝ) / 3 := h ▸ le_max_right _ _
    linarith
  · intro h
    rw [h]
    norm_num

/-- Bernstein batch product-tree Stage-1 floor: `max (1 - α₁) α₁ ≥ 1 / 2` (equality iff `α₁ = 1 / 2`). -/
theorem stage1_batch_tree_exponent_floor (α₁ : ℝ) :
    (1 : ℝ) / 2 ≤ max (1 - α₁) α₁ := by
  by_cases h : α₁ ≤ (1 : ℝ) / 2
  · exact le_trans (by linarith) (le_max_left _ _)
  · exact le_trans (by linarith) (le_max_right _ _)

/-! ### 3. Even-`k` Pairing Online `𝔽_{p^k}^*` `DLP` Exponent (Branch `44`) -/

/-- Even-`k` pairing online `𝔽_{p^k}^*` `DLP` continuous early-abort ECM exponent
`cOnlinePairing := (2 / 3) ^ (1 / 3) ≈ 0.87358` (`BN254`, `BLS12-381`, `BLS24-315`;
Branch `44`, Theorem 1.1). -/
noncomputable def cOnlinePairing : ℝ := ((2 : ℝ) / 3) ^ ((1 : ℝ) / 3)

lemma cOnlinePairing_eq_cStage1 : cOnlinePairing = cStage1 ((1 : ℝ) / 2) := by
  unfold cOnlinePairing cStage1
  norm_num

theorem cOnlinePairing_cube : cOnlinePairing ^ 3 = (2 : ℝ) / 3 := by
  unfold cOnlinePairing
  exact rpow_one_third_cube (by norm_num)

lemma cOnlinePairing_pos : 0 < cOnlinePairing := by
  unfold cOnlinePairing
  exact Real.rpow_pos_of_pos (by norm_num) _

/-- Verified numerical bracket `0.87 < cOnlinePairing < 0.88` (`cOnlinePairing ≈ 0.8735805`). -/
theorem cOnlinePairing_bounds :
    (87 : ℝ) / 100 < cOnlinePairing ∧ cOnlinePairing < (88 : ℝ) / 100 := by
  constructor
  · apply lt_of_cube_lt
    rw [cOnlinePairing_cube]
    norm_num
  · apply lt_of_cube_lt
    rw [cOnlinePairing_cube]
    norm_num

/-- Exact cube-scaling identity between prime-field `𝔽_p^*` (`θ₀ = 1`) and even-`k` pairing-field
`𝔽_{p^k}^*` (`θ₀ = 1 / 2`) online `DLP` exponents: `cOnlineFp ^ 3 = 2 * cOnlinePairing ^ 3`. -/
theorem cOnlineFp_cube_eq_two_mul_cOnlinePairing_cube :
    cOnlineFp ^ 3 = 2 * cOnlinePairing ^ 3 := by
  rw [cOnlineFp_cube, cOnlinePairing_cube]
  norm_num

/-- Strict separation `cOnlinePairing < cOnlineFp`. -/
theorem cOnlinePairing_lt_cOnlineFp : cOnlinePairing < cOnlineFp := by
  apply lt_of_cube_lt
  rw [cOnlinePairing_cube, cOnlineFp_cube]
  norm_num

/-- Exact variational lower bound for even-`k` pairing online `𝔽_{p^k}^*` `DLP`:
for all `x > 0`, `cOnlinePairing ≤ (2 / 3) * x + 2 / (9 * x ^ 2)`. -/
theorem cOnlinePairing_variational_ge {x : ℝ} (hx : 0 < x) :
    cOnlinePairing ≤ (2 : ℝ) / 3 * x + 2 / (9 * x ^ 2) := by
  rw [cOnlinePairing_eq_cStage1]
  have h := continuousEarlyAbortObj_ge (θ₀ := (1 : ℝ) / 2) (by norm_num) hx
  unfold continuousEarlyAbortObj at h
  have hnorm : (4 : ℝ) * ((1 : ℝ) / 2) = 2 := by norm_num
  rw [hnorm] at h
  exact h

theorem cOnlinePairing_variational_eq_iff {x : ℝ} (hx : 0 < x) :
    (2 : ℝ) / 3 * x + 2 / (9 * x ^ 2) = cOnlinePairing ↔ x = cOnlinePairing := by
  rw [cOnlinePairing_eq_cStage1]
  have h := continuousEarlyAbortObj_eq_iff (θ₀ := (1 : ℝ) / 2) (by norm_num) hx
  unfold continuousEarlyAbortObj at h
  have hnorm : (4 : ℝ) * ((1 : ℝ) / 2) = 2 := by norm_num
  rw [hnorm] at h
  exact h

/-- Standard `exTNFS`/`SexTNFS` preprocessing factor-base exponent `β_std(μ) = (4 * μ / 9) ^ (1 / 3)`
(Branch `44`, Theorem 1.1(2)). -/
noncomputable def betaStdTNFS (μ : ℝ) : ℝ := (4 * μ / 9) ^ ((1 : ℝ) / 3)

lemma betaStdTNFS_cube {μ : ℝ} (hμ : 0 ≤ μ) : betaStdTNFS μ ^ 3 = 4 * μ / 9 := by
  unfold betaStdTNFS
  exact rpow_one_third_cube (by positivity)

/-- Exact Stage-1 dominance threshold at standard preprocessing (Branch `44`, Theorem 1.1(2)):
`betaStdTNFS μ < cStage1 θ₀ ↔ μ < 3 * θ₀`. -/
theorem betaStdTNFS_lt_cStage1_iff {μ θ₀ : ℝ} (hμ : 0 ≤ μ) (hθ : 0 ≤ θ₀) :
    betaStdTNFS μ < cStage1 θ₀ ↔ μ < 3 * θ₀ := by
  constructor
  · intro h
    have hc := cube_lt_cube_of_lt h
    rw [betaStdTNFS_cube hμ, cStage1_cube hθ] at hc
    linarith
  · intro h
    apply lt_of_cube_lt
    rw [betaStdTNFS_cube hμ, cStage1_cube hθ]
    linarith

/-- For even-`k` pairing fields (`θ₀ = 1 / 2`), Stage-1 ECM `cOnlinePairing` already dominates
Stage 2 at standard preprocessing iff `μ < 3 / 2`. -/
theorem betaStdTNFS_lt_cOnlinePairing_iff {μ : ℝ} (hμ : 0 ≤ μ) :
    betaStdTNFS μ < cOnlinePairing ↔ μ < (3 : ℝ) / 2 := by
  rw [cOnlinePairing_eq_cStage1, betaStdTNFS_lt_cStage1_iff hμ (by norm_num)]
  norm_num

/-- Concrete `SexTNFS` family verification (Branch `44`, Theorem 1.1(2)):
Stage-1 ECM `(2 / 3) ^ (1 / 3)` strictly dominates Stage 2 at standard preprocessing for
`BN` (`μ = 5 / 4`), `BLS12` (`μ = 7 / 6`), `BLS24` (`μ = 11 / 10`), and asymptotic `SexTNFS`
(`μ = 1`), and ties `exTNFS-Conj` at `μ = 3 / 2`. -/
theorem betaStdTNFS_sexTNFS_families_vs_cOnlinePairing :
    betaStdTNFS ((5 : ℝ) / 4) < cOnlinePairing ∧
    betaStdTNFS ((7 : ℝ) / 6) < cOnlinePairing ∧
    betaStdTNFS ((11 : ℝ) / 10) < cOnlinePairing ∧
    betaStdTNFS 1 < cOnlinePairing ∧
    betaStdTNFS ((3 : ℝ) / 2) = cOnlinePairing := by
  refine ⟨?_, ?_, ?_, ?_, ?_⟩
  · exact (betaStdTNFS_lt_cOnlinePairing_iff (by norm_num)).mpr (by norm_num)
  · exact (betaStdTNFS_lt_cOnlinePairing_iff (by norm_num)).mpr (by norm_num)
  · exact (betaStdTNFS_lt_cOnlinePairing_iff (by norm_num)).mpr (by norm_num)
  · exact (betaStdTNFS_lt_cOnlinePairing_iff (by norm_num)).mpr (by norm_num)
  · apply eq_of_cube_eq
    rw [betaStdTNFS_cube (by norm_num), cOnlinePairing_cube]
    norm_num

/-! ### 4. Hidden `L_Q[1/4]` Stage-2 Smoothness-Testing Floor (Branch `44`, Theorem 1.2 & 2.1(3)) -/

/-- Direct Stage-2 balance between descent smoothness inverse `(1 - α) / 2` and ECM smoothness
testing `α / 2` up to `B = L_Q[α, c_B]`. -/
noncomputable def stage2DirectExp (α : ℝ) : ℝ := max ((1 - α) / 2) (α / 2)

/-- Exact `L_Q[1/4]` floor for direct Stage-2 smoothness testing:
`1 / 4 ≤ max ((1 - α) / 2) (α / 2)` for every advice exponent `α : ℝ`. -/
theorem stage2DirectExp_ge_one_fourth (α : ℝ) :
    (1 : ℝ) / 4 ≤ stage2DirectExp α := by
  unfold stage2DirectExp
  by_cases h : α ≤ (1 : ℝ) / 2
  · exact le_trans (by linarith) (le_max_left _ _)
  · exact le_trans (by linarith) (le_max_right _ _)

/-- Unique attainment of the `L_Q[1/4]` floor:
`max ((1 - α) / 2) (α / 2) = 1 / 4 ↔ α = 1 / 2`. -/
theorem stage2DirectExp_eq_one_fourth_iff (α : ℝ) :
    stage2DirectExp α = (1 : ℝ) / 4 ↔ α = (1 : ℝ) / 2 := by
  unfold stage2DirectExp
  constructor
  · intro h
    have h1 : (1 - α) / 2 ≤ (1 : ℝ) / 4 := h ▸ le_max_left _ _
    have h2 : α / 2 ≤ (1 : ℝ) / 4 := h ▸ le_max_right _ _
    linarith
  · intro h
    rw [h]
    norm_num

/-- Full Stage-2 smoothness-testing exponent `E_Stg2(α, α')` (Branch `44`, Theorem 1.2(3)),
combining Dickman-`ρ` candidate count `(1 + α) / 2 - α'` against the faster of ECM (`α' / 2`)
and GNFS cofactor factoring (`(1 + α) / 6`) for any target smoothness bound `B' = L_Q[α'] ≤ B`. -/
noncomputable def stage2SmoothTestExp (α α' : ℝ) : ℝ :=
  max ((1 + α) / 2 - α') (min (α' / 2) ((1 + α) / 6))

/-- Universal GNFS-cofactor lower bound on `stage2SmoothTestExp`:
`(1 + α) / 6 ≤ stage2SmoothTestExp α α'` for all `α, α' : ℝ`. -/
theorem stage2SmoothTestExp_ge_gnfs (α α' : ℝ) :
    (1 + α) / 6 ≤ stage2SmoothTestExp α α' := by
  unfold stage2SmoothTestExp
  by_cases h : α' ≤ (1 + α) / 3
  · exact le_trans (by linarith) (le_max_left _ _)
  · have hmin : (1 + α) / 6 ≤ min (α' / 2) ((1 + α) / 6) :=
      le_min (by linarith) le_rfl
    exact le_trans hmin (le_max_right _ _)

/-- Refutation of sub-`L_Q[1/4]` Stage-2 claims for `α > 1 / 2` (Branch `44`, Theorem 1.2(3)):
for every `α > 1 / 2` and every `α' : ℝ`, `1 / 4 < stage2SmoothTestExp α α'`. -/
theorem stage2SmoothTestExp_gt_one_fourth_of_gt_half {α : ℝ} (hα : (1 : ℝ) / 2 < α) (α' : ℝ) :
    (1 : ℝ) / 4 < stage2SmoothTestExp α α' := by
  have h1 : (1 : ℝ) / 4 < (1 + α) / 6 := by linarith
  exact lt_of_lt_of_le h1 (stage2SmoothTestExp_ge_gnfs α α')

/-- Universal Stage-2 floor across all `α' ≤ α` (Branch `44`, Theorem 1.2):
`max ((1 - α) / 2) (1 / 4) ≤ stage2SmoothTestExp α α'`. -/
theorem stage2SmoothTestExp_ge_universal_floor {α α' : ℝ} (hα' : α' ≤ α) :
    max ((1 - α) / 2) ((1 : ℝ) / 4) ≤ stage2SmoothTestExp α α' := by
  by_cases h : α ≤ (1 : ℝ) / 2
  · have hmax : max ((1 - α) / 2) ((1 : ℝ) / 4) = (1 - α) / 2 := max_eq_left (by linarith)
    rw [hmax]
    unfold stage2SmoothTestExp
    exact le_trans (by linarith) (le_max_left _ _)
  · have hmax : max ((1 - α) / 2) ((1 : ℝ) / 4) = (1 : ℝ) / 4 := max_eq_right (by linarith)
    rw [hmax]
    exact le_of_lt (stage2SmoothTestExp_gt_one_fourth_of_gt_half (by linarith) α')

/-- Every `α' ≤ α` obeys the `1 / 4` Stage-2 smoothness-testing floor. -/
theorem stage2SmoothTestExp_ge_one_fourth {α α' : ℝ} (hα' : α' ≤ α) :
    (1 : ℝ) / 4 ≤ stage2SmoothTestExp α α' :=
  le_trans (le_max_right _ _) (stage2SmoothTestExp_ge_universal_floor hα')

/-- Exact attainment of the `L_Q[1/4]` Stage-2 floor at `α = α' = 1 / 2`. -/
theorem stage2SmoothTestExp_half_half :
    stage2SmoothTestExp ((1 : ℝ) / 2) ((1 : ℝ) / 2) = (1 : ℝ) / 4 := by
  unfold stage2SmoothTestExp
  norm_num

/-- Unconditional prime-norm skip-ECM cofactor lower bound (Branch `44`, Theorem 2.1(3)):
for all `μ ≥ 1` and `β ∈ (0, 1]` with `β < 1 ∨ 1 < μ`, the Stage-2 special-`q` cofactor
log-exponent satisfies `β < 2 * √(μ * β) - β`, ruling out single-prime descent `q' < q`. -/
theorem prime_norm_skip_ecm_cofactor_gt {μ β : ℝ} (hμ : 1 ≤ μ) (hβpos : 0 < β) (hβle : β ≤ 1)
    (hstrict : β < 1 ∨ 1 < μ) :
    β < 2 * Real.sqrt (μ * β) - β := by
  have hlt : β < μ := by
    rcases hstrict with h1 | h2
    · linarith
    · linarith
  have hsq : β ^ 2 < μ * β := by nlinarith
  have hsqrt : β < Real.sqrt (μ * β) := by
    have hnn : 0 ≤ μ * β := by positivity
    have hsq' : β ^ 2 < Real.sqrt (μ * β) ^ 2 := by rw [Real.sq_sqrt hnn]; exact hsq
    have hs : 0 ≤ Real.sqrt (μ * β) := Real.sqrt_nonneg _
    nlinarith
  linarith

/-! ### 5. Wave 19 Branch `104` — Sublattice Norm Amplification, Cyclotomic `G_T` Inversion, Shell Bootstrapping, & `vOW` Crossover -/

/-- **Stage-1 `(r, s)` Sublattice Lift Norm Exponent (Branch `104`, Theorem 1.1):**
Restricting Stage-1 lattice reduction from an `r`-dimensional coefficient lattice to an
`s`-dimensional sublattice (`1 ≤ s ≤ r`) scales the Minkowski lift log-norm exponent from `θ_lift`
to `(r / s) * θ_lift`. -/
noncomputable def stage1SublatticeLogNorm (r s : ℕ) (θ_lift : ℝ) : ℝ :=
  ((r : ℝ) / (s : ℝ)) * θ_lift

/-- **Sublattice Norm Amplification Barrier (Branch `104`, Theorem 1.1):**
Whenever `1 ≤ s < r` and `0 < θ_lift`, sublattice restriction strictly inflates the Stage-1 norm
exponent (`θ_lift < stage1SublatticeLogNorm r s θ_lift`), whereas full-dimensional `s = r`
preserves `θ_lift` (`stage1SublatticeLogNorm r r θ_lift = θ_lift`), and `(r, s) = (2, 1)` on an
even-`k` pairing lift (`θ_lift = 1 / 2`) doubles the norm back to `1` (`cStage1 1 = cOnlineFp`). -/
theorem stage1_sublattice_norm_amplification :
    (∀ (r s : ℕ) (θ_lift : ℝ),
      1 ≤ s → s < r → 0 < θ_lift → θ_lift < stage1SublatticeLogNorm r s θ_lift) ∧
    (∀ (r : ℕ) (θ_lift : ℝ), 1 ≤ r → stage1SublatticeLogNorm r r θ_lift = θ_lift) ∧
    cStage1 (stage1SublatticeLogNorm 2 1 ((1 : ℝ) / 2)) = cOnlineFp := by
  refine ⟨?_, ?_, ?_⟩
  · intro r s θ_lift hs1 hsr hθ
    unfold stage1SublatticeLogNorm
    have hs_pos : (0 : ℝ) < (s : ℝ) := by positivity
    have hsr_real : (s : ℝ) < (r : ℝ) := by exact_mod_cast hsr
    have hgt1 : (1 : ℝ) < (r : ℝ) / (s : ℝ) := (one_lt_div hs_pos).mpr hsr_real
    nlinarith
  · intro r θ_lift hr1
    unfold stage1SublatticeLogNorm
    have hr_ne : (r : ℝ) ≠ 0 := by positivity
    rw [div_self hr_ne, one_mul]
  · unfold stage1SublatticeLogNorm
    norm_num
    exact cOnlineFp_eq_cStage1.symm

/-- **Zero-Cost Cyclotomic `G_T` Frobenius Inversion (Branch `104`, §1.3):**
In any monoid `G`, an element `z` of the cyclotomic subgroup satisfying `z ^ (p ^ m + 1) = 1`
(`Φ_{2m}(p) ∣ p^m + 1`) has exact two-sided inverse `z ^ (p ^ m)` computable by a single `p^m`-th
Frobenius conjugation (zero field inversions). -/
theorem cyclotomic_gt_frobenius_inversion {G : Type*} [Monoid G]
    (p m : ℕ) (z : G) (hcyc : z ^ (p ^ m + 1) = 1) :
    z ^ (p ^ m) * z = 1 ∧ z * z ^ (p ^ m) = 1 := by
  constructor
  · rw [← pow_succ, hcyc]
  · rw [← pow_succ', hcyc]

/-- **Quasi-Linear Shell Bootstrapping Threshold (Branch `104`, Theorem 1.2):**
With an offline virtual-log advice table of scale `L_Q[γ]` (`0 < γ < 1`), the Dickman trial
exponent `(1 - γ) / 2` to hit the precomputed shell is strictly below the `L_Q[γ]` table scale if
and only if `1 / 3 < γ` (with exact equality `(1 - γ) / 2 = γ = 1 / 3` at `γ = 1 / 3`). -/
theorem shell_bootstrapping_sub_step_iff (γ : ℝ) :
    ((1 - γ) / 2 < γ ↔ (1 : ℝ) / 3 < γ) ∧
    (1 - (1 : ℝ) / 3) / 2 = (1 : ℝ) / 3 := by
  constructor
  · constructor <;> intro h <;> linarith
  · norm_num

/-- Amortized base-2 log-cost `(n_grp - s_mem) / 2` per target of van Oorschot–Wiener (`vOW`)
parallel collision search on a prime-order-`2^{n_grp}` group with `W = 2^{s_mem}` distinguished
points. -/
noncomputable def vowAmortizedLogCost (n_grp s_mem : ℝ) : ℝ :=
  (n_grp - s_mem) / 2

/-- **Exact `vOW` Multi-Target Crossover Law (Branch `104`, Theorem 1.3 & Table 1.3):**
`vOW` amortized cost `(n_grp - s_mem) / 2` beats an online `NFS-DL` / `TNFS-DL` cost exponent
`e_online` if and only if `n_grp - 2 * e_online ≤ s_mem`, yielding the exact concrete memory
crossovers `146` bits (`DSA-2048` at `2^55`), `160` bits (`BN254` at `2^47`), and `143` bits
(`BLS12-381` at `2^56`). -/
theorem vow_crossover_and_concrete_tables :
    (∀ n_grp s_mem e_online : ℝ,
      vowAmortizedLogCost n_grp s_mem ≤ e_online ↔ n_grp - 2 * e_online ≤ s_mem) ∧
    vowAmortizedLogCost 256 146 = 55 ∧
    vowAmortizedLogCost 254 160 = 47 ∧
    vowAmortizedLogCost 255 143 = 56 := by
  refine ⟨?_, ?_, ?_, ?_⟩
  · intro n_grp s_mem e_online
    unfold vowAmortizedLogCost
    constructor <;> intro h <;> linarith
  · unfold vowAmortizedLogCost; norm_num
  · unfold vowAmortizedLogCost; norm_num
  · unfold vowAmortizedLogCost; norm_num

/-! ### 6. Master Packaging Theorem -/

/-- **100% Pure Mathlib Online `DLP` Variational Floors & `vOW` Crossover Master Theorem
(Branches `38`, `44`, `63`, & `104`):** -/
theorem online_dlp_floors_master :
    cOnlineFp ^ 3 = (4 : ℝ) / 3 ∧
    ((11 : ℝ) / 10 < cOnlineFp ∧ cOnlineFp < (111 : ℝ) / 100) ∧
    (∀ x : ℝ, 0 < x → cOnlineFp ≤ (2 : ℝ) / 3 * x + 4 / (9 * x ^ 2)) ∧
    cOnlinePairing ^ 3 = (2 : ℝ) / 3 ∧
    ((87 : ℝ) / 100 < cOnlinePairing ∧ cOnlinePairing < (88 : ℝ) / 100) ∧
    cOnlinePairing < cOnlineFp ∧
    cOnlineFp ^ 3 = 2 * cOnlinePairing ^ 3 ∧
    (∀ x : ℝ, 0 < x → cOnlinePairing ≤ (2 : ℝ) / 3 * x + 2 / (9 * x ^ 2)) ∧
    (∀ α₁ : ℝ, (1 : ℝ) / 3 ≤ max (1 - α₁) (α₁ / 2)) ∧
    (∀ α : ℝ, (1 : ℝ) / 4 ≤ stage2DirectExp α) ∧
    (∀ α : ℝ, stage2DirectExp α = (1 : ℝ) / 4 ↔ α = (1 : ℝ) / 2) ∧
    (∀ α α' : ℝ, α' ≤ α → max ((1 - α) / 2) ((1 : ℝ) / 4) ≤ stage2SmoothTestExp α α') ∧
    (∀ (r s : ℕ) (θ_lift : ℝ),
      1 ≤ s → s < r → 0 < θ_lift → θ_lift < stage1SublatticeLogNorm r s θ_lift) ∧
    (∀ γ : ℝ, (1 - γ) / 2 < γ ↔ (1 : ℝ) / 3 < γ) ∧
    (∀ n_grp s_mem e_online : ℝ,
      vowAmortizedLogCost n_grp s_mem ≤ e_online ↔ n_grp - 2 * e_online ≤ s_mem) ∧
    (vowAmortizedLogCost 256 146 = 55 ∧
      vowAmortizedLogCost 254 160 = 47 ∧
      vowAmortizedLogCost 255 143 = 56) :=
  ⟨cOnlineFp_cube,
   cOnlineFp_bounds,
   fun _ hx => cOnlineFp_variational_ge hx,
   cOnlinePairing_cube,
   cOnlinePairing_bounds,
   cOnlinePairing_lt_cOnlineFp,
   cOnlineFp_cube_eq_two_mul_cOnlinePairing_cube,
   fun _ hx => cOnlinePairing_variational_ge hx,
   stage1_ecm_exponent_floor,
   stage2DirectExp_ge_one_fourth,
   stage2DirectExp_eq_one_fourth_iff,
   fun _ _ hα' => stage2SmoothTestExp_ge_universal_floor hα',
   stage1_sublattice_norm_amplification.1,
   fun γ => (shell_bootstrapping_sub_step_iff γ).1,
   vow_crossover_and_concrete_tables.1,
   ⟨vow_crossover_and_concrete_tables.2.1,
    vow_crossover_and_concrete_tables.2.2.1,
    vow_crossover_and_concrete_tables.2.2.2⟩⟩

end Classiquant.DLPFloors.OnlineDLPFloors
