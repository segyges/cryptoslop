import «7_Factory_Heuristics»
import Mathlib.Analysis.Real.Sqrt
import Mathlib.Analysis.SpecialFunctions.Pow.Real
import Mathlib.Tactic

/-!
# ClassiQuant Folder `6` — Exact Lagrange Duality & Optimal Factory Variational Spec (`LagrangeDuality`)

This file proves, **100% unconditionally** (zero `HEURISTIC_*` dependencies), the exact involutive
Lagrange duality between Coppersmith's Rational Factory (`Factoring` / `DLP`) and the Dual
`GJL-Factory` (`DSA` / `MODP`), and constructs the exact optimal variational specification
`optimalFactorySpec : Classiquant.Factory.Heuristics.FactoryVariationalSpec` realizing:
- `c_on = c_space = ((4 * (5 + 2 * √6)) / 9) ^ (1 / 3)`,
- `c_pre = (√6 / 2) * ((4 * (5 + 2 * √6)) / 9) ^ (1 / 3)`.
-/

namespace Classiquant.Factory.LagrangeDuality

/-- Swap the two norm exponents `(z₁, z₂) ↦ (z₂, z₁)`. -/
def swapNorms (p : ℝ × ℝ) : ℝ × ℝ := (p.2, p.1)

theorem swapNorms_involutive (p : ℝ × ℝ) : swapNorms (swapNorms p) = p := by
  cases p
  rfl

theorem swapNorms_mul (p : ℝ × ℝ) : (swapNorms p).1 * (swapNorms p).2 = p.1 * p.2 := by
  dsimp [swapNorms]
  ring

theorem swapNorms_add (p : ℝ × ℝ) : (swapNorms p).1 + (swapNorms p).2 = p.1 + p.2 := by
  dsimp [swapNorms]
  ring

/-- The involutive Lagrange-duality map `𝒟(α, δ) = (α, 1 / (δ * α))` between Coppersmith's
Rational Factory and the Dual `GJL-Factory`. -/
noncomputable def gjlDualMap (p : ℝ × ℝ) : ℝ × ℝ := (p.1, 1 / (p.2 * p.1))

/-- Rational Factory norm-exponent pair `(1 / δ, δ * α)`. -/
noncomputable def ratNorms (p : ℝ × ℝ) : ℝ × ℝ := (1 / p.2, p.2 * p.1)

/-- Dual `GJL-Factory` norm-exponent pair `(δ * α, 1 / δ)`. -/
noncomputable def gjlNorms (p : ℝ × ℝ) : ℝ × ℝ := (p.2 * p.1, 1 / p.2)

theorem gjlDualMap_involutive {α δ : ℝ} (hα : α ≠ 0) (hδ : δ ≠ 0) :
    gjlDualMap (gjlDualMap (α, δ)) = (α, δ) := by
  dsimp [gjlDualMap]
  apply Prod.ext
  · rfl
  · field_simp

theorem gjlNorms_gjlDualMap {α δ : ℝ} (hα : α ≠ 0) (hδ : δ ≠ 0) :
    gjlNorms (gjlDualMap (α, δ)) = ratNorms (α, δ) := by
  dsimp [gjlNorms, gjlDualMap, ratNorms]
  apply Prod.ext
  · field_simp
  · exact one_div_one_div (δ * α)

private noncomputable def cF : ℝ :=
  ((4 * (5 + 2 * Real.sqrt 6)) / 9) ^ ((1 : ℝ) / 3)

private noncomputable def βF : ℝ := cF / 2

private lemma hbase_pos : 0 < (4 * (5 + 2 * Real.sqrt 6)) / 9 := by
  have h6 : 0 ≤ Real.sqrt 6 := Real.sqrt_nonneg 6
  linarith

private lemma cF_pos : 0 < cF :=
  Real.rpow_pos_of_pos hbase_pos ((1 : ℝ) / 3)

private lemma βF_pos : 0 < βF := by
  unfold βF
  linarith [cF_pos]

private lemma cF_cube : cF ^ 3 = (4 * (5 + 2 * Real.sqrt 6)) / 9 := by
  unfold cF
  rw [← Real.rpow_natCast, ← Real.rpow_mul (le_of_lt hbase_pos)]
  have h13 : ((1 : ℝ) / 3) * ((3 : ℕ) : ℝ) = 1 := by norm_num
  rw [h13, Real.rpow_one]

private lemma βF_cube : βF ^ 3 = (5 + 2 * Real.sqrt 6) / 18 := by
  have h : βF ^ 3 = cF ^ 3 / 8 := by
    unfold βF
    ring
  rw [h, cF_cube]
  ring

private lemma βF_mul_sqrt : βF * Real.sqrt βF = (2 + Real.sqrt 6) / 6 := by
  have hsqβ : Real.sqrt βF ^ 2 = βF := Real.sq_sqrt (le_of_lt βF_pos)
  have hsq6 : Real.sqrt 6 ^ 2 = 6 := Real.sq_sqrt (by norm_num)
  have hsq : (βF * Real.sqrt βF) ^ 2 = ((2 + Real.sqrt 6) / 6) ^ 2 := by
    calc
      (βF * Real.sqrt βF) ^ 2 = βF ^ 2 * Real.sqrt βF ^ 2 := by ring
      _ = βF ^ 2 * βF := by rw [hsqβ]
      _ = βF ^ 3 := by ring
      _ = (5 + 2 * Real.sqrt 6) / 18 := βF_cube
      _ = (4 + 4 * Real.sqrt 6 + 6) / 36 := by ring
      _ = (4 + 4 * Real.sqrt 6 + Real.sqrt 6 ^ 2) / 36 := by rw [hsq6]
      _ = ((2 + Real.sqrt 6) / 6) ^ 2 := by ring
  have hdiff :
      (βF * Real.sqrt βF - (2 + Real.sqrt 6) / 6) *
        (βF * Real.sqrt βF + (2 + Real.sqrt 6) / 6) =
        (βF * Real.sqrt βF) ^ 2 - ((2 + Real.sqrt 6) / 6) ^ 2 := by
    ring
  have hfact :
      (βF * Real.sqrt βF - (2 + Real.sqrt 6) / 6) *
        (βF * Real.sqrt βF + (2 + Real.sqrt 6) / 6) = 0 := by
    linarith [hsq, hdiff]
  have hpos : 0 < βF * Real.sqrt βF + (2 + Real.sqrt 6) / 6 := by
    have h1 : 0 ≤ βF * Real.sqrt βF := mul_nonneg (le_of_lt βF_pos) (Real.sqrt_nonneg βF)
    have h2 : 0 ≤ Real.sqrt 6 := Real.sqrt_nonneg 6
    linarith
  rcases mul_eq_zero.mp hfact with h | h
  · linarith
  · linarith

private lemma z_pre_div_three_βF : Real.sqrt βF / (3 * βF) = (Real.sqrt 6 - 2) * βF := by
  have hβ_ne : (3 * βF : ℝ) ≠ 0 := by linarith [βF_pos]
  have hs_ne : Real.sqrt βF ≠ 0 := ne_of_gt (Real.sqrt_pos.mpr βF_pos)
  have hsq6 : Real.sqrt 6 ^ 2 = 6 := Real.sq_sqrt (by norm_num)
  rw [div_eq_iff hβ_ne]
  apply mul_right_cancel₀ hs_ne
  calc
    Real.sqrt βF * Real.sqrt βF = βF := Real.mul_self_sqrt (le_of_lt βF_pos)
    _ = ((Real.sqrt 6 ^ 2 - 4) / 2) * βF := by rw [hsq6]; ring
    _ = 3 * (Real.sqrt 6 - 2) * ((2 + Real.sqrt 6) / 6) * βF := by ring
    _ = 3 * (Real.sqrt 6 - 2) * (βF * Real.sqrt βF) * βF := by rw [βF_mul_sqrt]
    _ = (Real.sqrt 6 - 2) * βF * (3 * βF) * Real.sqrt βF := by ring

private lemma c_space_eq :
    2 * ((Real.sqrt 6 / 2) * βF) - Real.sqrt βF / (3 * βF) = cF := by
  rw [z_pre_div_three_βF]
  unfold βF
  ring

private lemma z_sum_div_three_βF :
    (Real.sqrt βF + (Real.sqrt 6 / 2) * Real.sqrt βF) / (3 * βF) = βF := by
  have hβ_ne : (3 * βF : ℝ) ≠ 0 := by linarith [βF_pos]
  rw [div_eq_iff hβ_ne]
  calc
    Real.sqrt βF + (Real.sqrt 6 / 2) * Real.sqrt βF
        = 3 * ((2 + Real.sqrt 6) / 6) * Real.sqrt βF := by ring
    _ = 3 * (βF * Real.sqrt βF) * Real.sqrt βF := by rw [← βF_mul_sqrt]
    _ = 3 * βF * (Real.sqrt βF * Real.sqrt βF) := by ring
    _ = 3 * βF * βF := by rw [Real.mul_self_sqrt (le_of_lt βF_pos)]
    _ = βF * (3 * βF) := by ring

/-- Exact optimal variational parameter specification for Coppersmith's Rational Factory
and its Lagrange-dual `GJL-Factory`, achieving `c_on = c_space = ((4(5 + 2√6))/9)^(1/3)`
and `c_pre = (√6 / 2) * c_on`. -/
noncomputable def optimalFactorySpec :
    Classiquant.Factory.Heuristics.FactoryVariationalSpec where
  α := (Real.sqrt 6 / 2) * βF
  β_r := βF
  β_a := βF
  z_pre := Real.sqrt βF
  z_ext := (Real.sqrt 6 / 2) * Real.sqrt βF
  c_pre := (Real.sqrt 6 / 2) * cF
  c_space := cF
  c_on := cF
  h_α := by
    have h6 : 0 < Real.sqrt 6 := Real.sqrt_pos.mpr (by norm_num)
    exact mul_pos (by linarith) βF_pos
  h_β_r := βF_pos
  h_β_a := βF_pos
  h_z_pre := Real.sqrt_pos.mpr βF_pos
  h_z_ext := by
    have h6 : 0 < Real.sqrt 6 := Real.sqrt_pos.mpr (by norm_num)
    exact mul_pos (by linarith) (Real.sqrt_pos.mpr βF_pos)
  h_norm_prod := by
    calc
      Real.sqrt βF * ((Real.sqrt 6 / 2) * Real.sqrt βF)
          = (Real.sqrt 6 / 2) * (Real.sqrt βF * Real.sqrt βF) := by ring
      _ = (Real.sqrt 6 / 2) * βF := by rw [Real.mul_self_sqrt (le_of_lt βF_pos)]
  h_c_pre := le_of_eq (by unfold βF; ring)
  h_c_space := le_of_eq c_space_eq
  h_c_space_nonneg := le_of_lt cF_pos
  h_online_list := le_rfl
  h_online_tree := by
    unfold βF
    linarith [cF_pos]
  h_online_la := by
    rw [max_self]
    unfold βF
    linarith
  h_relation_suff := by
    rw [max_self, c_space_eq, z_sum_div_three_βF]
    unfold βF
    linarith

theorem optimalFactorySpec_c_on :
    optimalFactorySpec.c_on = ((4 * (5 + 2 * Real.sqrt 6)) / 9) ^ ((1 : ℝ) / 3) :=
  rfl

theorem optimalFactorySpec_c_space :
    optimalFactorySpec.c_space = ((4 * (5 + 2 * Real.sqrt 6)) / 9) ^ ((1 : ℝ) / 3) :=
  rfl

theorem optimalFactorySpec_c_pre :
    optimalFactorySpec.c_pre =
      (Real.sqrt 6 / 2) * ((4 * (5 + 2 * Real.sqrt 6)) / 9) ^ ((1 : ℝ) / 3) :=
  rfl

end Classiquant.Factory.LagrangeDuality
