import «7_Factory_Heuristics»
import «6_G1_NFS_Relations».ExponentConstants
import Mathlib.Analysis.Real.Sqrt
import Mathlib.Analysis.SpecialFunctions.Pow.Real
import Mathlib.Analysis.Calculus.Deriv.Pow
import Mathlib.Analysis.Calculus.Deriv.Add
import Mathlib.Analysis.Calculus.Deriv.Mul
import Mathlib.Tactic

/-!
# ClassiQuant Folder `6` — Zero-Setup Streaming Batch-`K` GNFS Variational Curve (`BatchStreaming`)

Unconditional algebraic and calculus formalization of the zero-setup streaming Batch-`K` GNFS
variational curve (`Branch 92`, Theorem 1.1):
- Saturation point `optimalBatchSpec` at batch-size exponent
  `γ_* = ((√6 - 2) / 9)^{1/3}`, achieving amortized per-modulus exponent
  `c_Factory = ((4 (5 + 2√6)) / 9)^{1/3}` in `Õ(B_0 + B_1)` working RAM (`max b_0 b_1 = c_Factory / 2`).
- Phase 1 streaming family `phaseOneBatchSpec` on `0 ≤ γ ≤ c / 6` governed by the implicit curve
  `9 c^2 (c + 2γ)^2 = 64 (c + γ)`.
- Exact endpoint verification at `γ = 0` (`c = cTheta 1 = (64/9)^{1/3}`) and at the Phase 1→2
  transition `γ₁ = (7/324)^{1/3}`, `c₁ = (14/3)^{1/3} = 6 γ₁`.
- Exact initial slope `c'(0) = -1` via implicit differentiation (`HasDerivAt`).

All constructions and theorems in this file are 100% unconditional (zero `axiom`, zero `sorry`,
zero `HEURISTIC_*` dependencies).
-/

namespace Classiquant.Factory.BatchStreaming

private lemma rpow_one_third_cube {x : ℝ} (hx : 0 ≤ x) :
    (x ^ ((1 : ℝ) / 3)) ^ (3 : ℕ) = x := by
  rw [← Real.rpow_natCast, ← Real.rpow_mul hx]
  have h : ((1 : ℝ) / 3) * ((3 : ℕ) : ℝ) = 1 := by norm_num
  rw [h, Real.rpow_one]

private lemma eq_of_sq_eq_pos {a b : ℝ} (ha : 0 < a) (hb : 0 < b) (h : a ^ 2 = b ^ 2) :
    a = b := by
  have hfactor : (a - b) * (a + b) = 0 := by
    linarith [show a ^ 2 - b ^ 2 = (a - b) * (a + b) by ring]
  have hpos : 0 < a + b := by linarith
  rcases mul_eq_zero.mp hfactor with hsub | hzero
  · linarith
  · linarith

private lemma eq_of_cube_eq_pos {a b : ℝ} (ha : 0 < a) (hb : 0 < b) (h : a ^ 3 = b ^ 3) :
    a = b := by
  have hfactor : (a - b) * (a ^ 2 + a * b + b ^ 2) = 0 := by
    linarith [show a ^ 3 - b ^ 3 = (a - b) * (a ^ 2 + a * b + b ^ 2) by ring]
  have hpos : 0 < a ^ 2 + a * b + b ^ 2 := by positivity
  rcases mul_eq_zero.mp hfactor with hsub | hzero
  · linarith
  · linarith

private lemma two_lt_sqrt_six : (2 : ℝ) < Real.sqrt 6 := by
  have hsq : Real.sqrt 6 ^ 2 = 6 := Real.sq_sqrt (by norm_num)
  have hnn : 0 ≤ Real.sqrt 6 := Real.sqrt_nonneg 6
  by_contra h
  have hle : Real.sqrt 6 ≤ 2 := le_of_not_gt h
  nlinarith

private noncomputable def cF : ℝ :=
  ((4 * (5 + 2 * Real.sqrt 6)) / 9) ^ ((1 : ℝ) / 3)

private noncomputable def βF : ℝ := cF / 2

private noncomputable def γS : ℝ :=
  ((Real.sqrt 6 - 2) / 9) ^ ((1 : ℝ) / 3)

private lemma cF_pos : 0 < cF := by
  unfold cF
  apply Real.rpow_pos_of_pos
  have := two_lt_sqrt_six
  linarith

private lemma βF_pos : 0 < βF := by
  unfold βF
  linarith [cF_pos]

private lemma γS_pos : 0 < γS := by
  unfold γS
  apply Real.rpow_pos_of_pos
  have := two_lt_sqrt_six
  linarith

private lemma cF_cube : cF ^ 3 = (4 * (5 + 2 * Real.sqrt 6)) / 9 := by
  unfold cF
  apply rpow_one_third_cube
  have := two_lt_sqrt_six
  linarith

private lemma βF_cube : βF ^ 3 = (5 + 2 * Real.sqrt 6) / 18 := by
  unfold βF
  rw [div_pow, cF_cube]
  ring

private lemma γS_cube : γS ^ 3 = (Real.sqrt 6 - 2) / 9 := by
  unfold γS
  apply rpow_one_third_cube
  have := two_lt_sqrt_six
  linarith

private lemma βF_mul_sqrt_βF : βF * Real.sqrt βF = (2 + Real.sqrt 6) / 6 := by
  apply eq_of_sq_eq_pos
  · exact mul_pos βF_pos (Real.sqrt_pos.mpr βF_pos)
  · have := two_lt_sqrt_six
    linarith
  · have hsqβ : Real.sqrt βF ^ 2 = βF := Real.sq_sqrt (le_of_lt βF_pos)
    have hsq6 : Real.sqrt 6 ^ 2 = 6 := Real.sq_sqrt (by norm_num)
    have hlhs : (βF * Real.sqrt βF) ^ 2 = βF ^ 3 := by
      calc
        (βF * Real.sqrt βF) ^ 2 = βF ^ 2 * Real.sqrt βF ^ 2 := by ring
        _ = βF ^ 2 * βF := by rw [hsqβ]
        _ = βF ^ 3 := by ring
    have hrhs : ((2 + Real.sqrt 6) / 6) ^ 2 = (5 + 2 * Real.sqrt 6) / 18 := by
      calc
        ((2 + Real.sqrt 6) / 6) ^ 2 = (4 + 4 * Real.sqrt 6 + Real.sqrt 6 ^ 2) / 36 := by ring
        _ = (4 + 4 * Real.sqrt 6 + 6) / 36 := by rw [hsq6]
        _ = (5 + 2 * Real.sqrt 6) / 18 := by ring
    rw [hlhs, βF_cube, hrhs]

private lemma γS_eq : γS = (Real.sqrt 6 - 2) * βF := by
  apply eq_of_cube_eq_pos γS_pos
  · exact mul_pos (by have := two_lt_sqrt_six; linarith) βF_pos
  · have hsq6 : Real.sqrt 6 ^ 2 = 6 := Real.sq_sqrt (by norm_num)
    rw [γS_cube, mul_pow, βF_cube]
    calc
      (Real.sqrt 6 - 2) / 9
          = (Real.sqrt 6 - 2) * (Real.sqrt 6 ^ 2 - 4) ^ 2 / 36 := by rw [hsq6]; ring
      _ = (Real.sqrt 6 - 2) ^ 3 * (Real.sqrt 6 + 2) ^ 2 / 36 := by ring
      _ = (Real.sqrt 6 - 2) ^ 3 * (Real.sqrt 6 ^ 2 + 4 * Real.sqrt 6 + 4) / 36 := by ring
      _ = (Real.sqrt 6 - 2) ^ 3 * (6 + 4 * Real.sqrt 6 + 4) / 36 := by rw [hsq6]
      _ = (Real.sqrt 6 - 2) ^ 3 * ((5 + 2 * Real.sqrt 6) / 18) := by ring

private lemma sqrt_βF_div_three_βF : Real.sqrt βF / (3 * βF) = (Real.sqrt 6 - 2) * βF := by
  have hsq6 : Real.sqrt 6 ^ 2 = 6 := Real.sq_sqrt (by norm_num)
  have hsqβ : Real.sqrt βF ^ 2 = βF := Real.sq_sqrt (le_of_lt βF_pos)
  have hprod : (Real.sqrt 6 - 2) * (3 * (βF * Real.sqrt βF)) = 1 := by
    rw [βF_mul_sqrt_βF]
    calc
      (Real.sqrt 6 - 2) * (3 * ((2 + Real.sqrt 6) / 6))
          = (Real.sqrt 6 ^ 2 - 4) / 2 := by ring
      _ = (6 - 4) / 2 := by rw [hsq6]
      _ = 1 := by norm_num
  have h3β_ne : (3 * βF : ℝ) ≠ 0 := ne_of_gt (by linarith [βF_pos])
  rw [div_eq_iff h3β_ne]
  apply mul_right_cancel₀ (ne_of_gt (Real.sqrt_pos.mpr βF_pos))
  calc
    Real.sqrt βF * Real.sqrt βF = Real.sqrt βF ^ 2 := by ring
    _ = βF := hsqβ
    _ = 1 * βF := by ring
    _ = ((Real.sqrt 6 - 2) * (3 * (βF * Real.sqrt βF))) * βF := by rw [hprod]
    _ = (Real.sqrt 6 - 2) * βF * (3 * βF) * Real.sqrt βF := by ring

/-- Optimal saturation-point variational specification for zero-setup streaming Batch-`K` GNFS
at batch-size exponent `γ_* = ((√6 - 2) / 9)^{1/3}`, attaining amortized per-modulus exponent
`c_Factory = ((4 (5 + 2√6)) / 9)^{1/3}` and working RAM exponent `c_Factory / 2`. -/
noncomputable def optimalBatchSpec :
    Classiquant.Factory.Heuristics.BatchGNFSVariationalSpec where
  γ := γS
  e := (Real.sqrt 6 / 2) * βF
  b_0 := βF
  b_1 := βF
  ν_0 := Real.sqrt βF
  ν_ext := (Real.sqrt 6 / 2) * Real.sqrt βF
  c_batch := cF
  h_γ := le_of_lt γS_pos
  h_e := mul_pos (by have := two_lt_sqrt_six; linarith) βF_pos
  h_b_0 := βF_pos
  h_b_1 := βF_pos
  h_ν_0 := Real.sqrt_pos.mpr βF_pos
  h_ν_ext := mul_pos (by have := two_lt_sqrt_six; linarith) (Real.sqrt_pos.mpr βF_pos)
  h_norm_prod := by
    calc
      Real.sqrt βF * ((Real.sqrt 6 / 2) * Real.sqrt βF)
          = (Real.sqrt 6 / 2) * Real.sqrt βF ^ 2 := by ring
      _ = (Real.sqrt 6 / 2) * βF := by rw [Real.sq_sqrt (le_of_lt βF_pos)]
  h_sieve_amort := by
    rw [γS_eq]
    unfold βF
    exact le_of_eq (by ring)
  h_surv_amort := by
    rw [sqrt_βF_div_three_βF]
    unfold βF
    exact le_of_eq (by ring)
  h_la := by
    rw [max_self]
    unfold βF
    linarith
  h_relation_suff := by
    have hsq6 : Real.sqrt 6 ^ 2 = 6 := Real.sq_sqrt (by norm_num)
    have hterm2 :
        (Real.sqrt βF + (Real.sqrt 6 / 2) * Real.sqrt βF) / (3 * βF) = βF := by
      calc
        (Real.sqrt βF + (Real.sqrt 6 / 2) * Real.sqrt βF) / (3 * βF)
            = (1 + Real.sqrt 6 / 2) * (Real.sqrt βF / (3 * βF)) := by ring
        _ = (1 + Real.sqrt 6 / 2) * ((Real.sqrt 6 - 2) * βF) := by rw [sqrt_βF_div_three_βF]
        _ = ((Real.sqrt 6 ^ 2 - 4) / 2) * βF := by ring
        _ = ((6 - 4) / 2) * βF := by rw [hsq6]
        _ = βF := by ring
    rw [max_self, hterm2, sqrt_βF_div_three_βF]
    exact le_of_eq (by ring)

theorem optimalBatchSpec_γ :
    optimalBatchSpec.γ = ((Real.sqrt 6 - 2) / 9) ^ ((1 : ℝ) / 3) :=
  rfl

theorem optimalBatchSpec_c_batch :
    optimalBatchSpec.c_batch = ((4 * (5 + 2 * Real.sqrt 6)) / 9) ^ ((1 : ℝ) / 3) :=
  rfl

theorem optimalBatchSpec_max_b :
    max optimalBatchSpec.b_0 optimalBatchSpec.b_1 =
      (((4 * (5 + 2 * Real.sqrt 6)) / 9) ^ ((1 : ℝ) / 3)) / 2 := by
  simp [optimalBatchSpec, βF, cF]

/-- Phase 1 zero-setup streaming Batch-`K` GNFS variational specification for any `(γ, c)`
with `0 ≤ γ`, `0 < c`, `6 * γ ≤ c`, lying on the implicit curve
`9 * c ^ 2 * (c + 2 * γ) ^ 2 = 64 * (c + γ)`. -/
noncomputable def phaseOneBatchSpec
    (γ c : ℝ) (hγ : 0 ≤ γ) (hc_pos : 0 < c) (hphase : 6 * γ ≤ c)
    (heq : 9 * c ^ 2 * (c + 2 * γ) ^ 2 = 64 * (c + γ)) :
    Classiquant.Factory.Heuristics.BatchGNFSVariationalSpec := by
  have hcg_pos : 0 < c + γ := by linarith
  have hsqrt_pos : 0 < Real.sqrt (c + γ) := Real.sqrt_pos.mpr hcg_pos
  have hsqrt_eq : 3 * c * (c + 2 * γ) = 8 * Real.sqrt (c + γ) := by
    apply eq_of_sq_eq_pos
      (mul_pos (mul_pos (by norm_num) hc_pos) (by linarith))
      (mul_pos (by norm_num) hsqrt_pos)
    calc
      (3 * c * (c + 2 * γ)) ^ 2 = 9 * c ^ 2 * (c + 2 * γ) ^ 2 := by ring
      _ = 64 * (c + γ) := heq
      _ = 64 * Real.sqrt (c + γ) ^ 2 := by rw [Real.sq_sqrt (le_of_lt hcg_pos)]
      _ = (8 * Real.sqrt (c + γ)) ^ 2 := by ring
  have h_div0 : (Real.sqrt (c + γ) / 2) / (3 * (c / 2)) = (c + 2 * γ) / 8 := by
    rw [div_eq_iff (by linarith : (3 * (c / 2) : ℝ) ≠ 0)]
    calc
      Real.sqrt (c + γ) / 2 = (8 * Real.sqrt (c + γ)) / 16 := by ring
      _ = (3 * c * (c + 2 * γ)) / 16 := by rw [← hsqrt_eq]
      _ = (c + 2 * γ) / 8 * (3 * (c / 2)) := by ring
  have h_div1 :
      (Real.sqrt (c + γ) / 2 + Real.sqrt (c + γ)) / (3 * (c / 2)) = 3 * (c + 2 * γ) / 8 := by
    calc
      (Real.sqrt (c + γ) / 2 + Real.sqrt (c + γ)) / (3 * (c / 2))
          = 3 * ((Real.sqrt (c + γ) / 2) / (3 * (c / 2))) := by ring
      _ = 3 * ((c + 2 * γ) / 8) := by rw [h_div0]
      _ = 3 * (c + 2 * γ) / 8 := by ring
  exact
    { γ := γ
      e := (c + γ) / 2
      b_0 := c / 2
      b_1 := c / 2
      ν_0 := Real.sqrt (c + γ) / 2
      ν_ext := Real.sqrt (c + γ)
      c_batch := c
      h_γ := hγ
      h_e := by linarith
      h_b_0 := by linarith
      h_b_1 := by linarith
      h_ν_0 := by linarith
      h_ν_ext := hsqrt_pos
      h_norm_prod := by
        calc
          Real.sqrt (c + γ) / 2 * Real.sqrt (c + γ)
              = Real.sqrt (c + γ) ^ 2 / 2 := by ring
          _ = (c + γ) / 2 := by rw [Real.sq_sqrt (le_of_lt hcg_pos)]
      h_sieve_amort := by linarith
      h_surv_amort := by
        rw [h_div0]
        linarith
      h_la := by
        rw [max_self]
        linarith
      h_relation_suff := by
        rw [max_self, h_div0, h_div1]
        linarith }

theorem phaseOneBatchSpec_γ
    (γ c : ℝ) (hγ : 0 ≤ γ) (hc_pos : 0 < c) (hphase : 6 * γ ≤ c)
    (heq : 9 * c ^ 2 * (c + 2 * γ) ^ 2 = 64 * (c + γ)) :
    (phaseOneBatchSpec γ c hγ hc_pos hphase heq).γ = γ :=
  rfl

theorem phaseOneBatchSpec_c_batch
    (γ c : ℝ) (hγ : 0 ≤ γ) (hc_pos : 0 < c) (hphase : 6 * γ ≤ c)
    (heq : 9 * c ^ 2 * (c + 2 * γ) ^ 2 = 64 * (c + γ)) :
    (phaseOneBatchSpec γ c hγ hc_pos hphase heq).c_batch = c :=
  rfl

theorem phaseOne_at_zero :
    9 * (Classiquant.G1NFS.ExponentConstants.cTheta 1) ^ 2 *
      (Classiquant.G1NFS.ExponentConstants.cTheta 1 + 2 * 0) ^ 2 =
      64 * (Classiquant.G1NFS.ExponentConstants.cTheta 1 + 0) := by
  have hcube : Classiquant.G1NFS.ExponentConstants.cTheta 1 ^ 3 = 64 / 9 :=
    Classiquant.G1NFS.ExponentConstants.cTheta_one_cube
  calc
    9 * (Classiquant.G1NFS.ExponentConstants.cTheta 1) ^ 2 *
        (Classiquant.G1NFS.ExponentConstants.cTheta 1 + 2 * 0) ^ 2
        = 9 * (Classiquant.G1NFS.ExponentConstants.cTheta 1 ^ 3) *
            Classiquant.G1NFS.ExponentConstants.cTheta 1 := by ring
    _ = 9 * (64 / 9) * Classiquant.G1NFS.ExponentConstants.cTheta 1 := by rw [hcube]
    _ = 64 * (Classiquant.G1NFS.ExponentConstants.cTheta 1 + 0) := by ring

theorem phaseOne_at_transition :
    9 * (((14 : ℝ) / 3) ^ ((1 : ℝ) / 3)) ^ 2 *
      (((14 : ℝ) / 3) ^ ((1 : ℝ) / 3) + 2 * (((7 : ℝ) / 324) ^ ((1 : ℝ) / 3))) ^ 2 =
      64 * (((14 : ℝ) / 3) ^ ((1 : ℝ) / 3) + ((7 : ℝ) / 324) ^ ((1 : ℝ) / 3)) := by
  let γ₁ : ℝ := ((7 : ℝ) / 324) ^ ((1 : ℝ) / 3)
  let c₁ : ℝ := ((14 : ℝ) / 3) ^ ((1 : ℝ) / 3)
  have hγ₁_pos : 0 < γ₁ := Real.rpow_pos_of_pos (by norm_num) _
  have hc₁_pos : 0 < c₁ := Real.rpow_pos_of_pos (by norm_num) _
  have hγ₁_cube : γ₁ ^ 3 = 7 / 324 := rpow_one_third_cube (by norm_num)
  have hc₁_cube : c₁ ^ 3 = 14 / 3 := rpow_one_third_cube (by norm_num)
  have hc₁_eq : c₁ = 6 * γ₁ := by
    apply eq_of_cube_eq_pos hc₁_pos (by linarith)
    rw [hc₁_cube, mul_pow, hγ₁_cube]
    norm_num
  change 9 * c₁ ^ 2 * (c₁ + 2 * γ₁) ^ 2 = 64 * (c₁ + γ₁)
  rw [hc₁_eq]
  calc
    9 * (6 * γ₁) ^ 2 * (6 * γ₁ + 2 * γ₁) ^ 2
        = 20736 * (γ₁ ^ 3) * γ₁ := by ring
    _ = 20736 * (7 / 324) * γ₁ := by rw [hγ₁_cube]
    _ = 64 * (6 * γ₁ + γ₁) := by ring

theorem phaseOne_initial_slope_neg_one
    (c : ℝ → ℝ) (c' : ℝ)
    (hc0 : c 0 = Classiquant.G1NFS.ExponentConstants.cTheta 1)
    (hderiv : HasDerivAt c c' 0)
    (heq : ∀ᶠ γ in nhds (0 : ℝ), 9 * (c γ) ^ 2 * (c γ + 2 * γ) ^ 2 = 64 * (c γ + γ)) :
    c' = -1 := by
  have h_id : HasDerivAt (fun γ : ℝ => γ) 1 0 := hasDerivAt_id 0
  have h_c2 := hderiv.pow 2
  have h_lin := hderiv.add (h_id.const_mul 2)
  have h_lin2 := h_lin.pow 2
  have h_lhs := (h_c2.const_mul 9).mul h_lin2
  have h_rhs := (hderiv.add h_id).const_mul 64
  have h_eq := h_lhs.unique (h_rhs.congr_of_eventuallyEq heq)
  norm_num at h_eq
  rw [hc0] at h_eq
  have h_simp :
      36 * Classiquant.G1NFS.ExponentConstants.cTheta 1 ^ 3 * (c' + 1) = 64 * (c' + 1) := by
    calc
      36 * Classiquant.G1NFS.ExponentConstants.cTheta 1 ^ 3 * (c' + 1)
          = _ := by ring
      _ = 64 * (c' + 1) := h_eq
  rw [Classiquant.G1NFS.ExponentConstants.cTheta_one_cube] at h_simp
  linarith

end Classiquant.Factory.BatchStreaming
