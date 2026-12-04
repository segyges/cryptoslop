import «0_Prelude»
import «6_G1_NFS_Relations».ExponentConstants
import Mathlib.Analysis.Real.Sqrt
import Mathlib.Analysis.SpecialFunctions.Pow.Real
import Mathlib.Tactic

/-!
# ClassiQuant Folder `8` — Batch Factory Factoring Exponent Constants (`FactoryConstants`)

Exact algebraic identities and strict inequalities for the batch NFS factoring-factory
`L_N[1/3, c]` exponent constants:
- `cFactory = ((4 * (5 + 2 √6)) / 9)^{1/3}` (amortized per-modulus factory exponent),
- `cPreFactory = (√6 / 2) * cFactory` (precomputation exponent, with
  `cPreFactory ^ 3 = (12 + 5 √6) / 3`),
- `γSat = ((√6 - 2) / 9)^{1/3}` (batch saturation exponent, satisfying
  `γSat = cPreFactory - cFactory`),
- Strict ordering `cFactory < cMNFS < cTheta 1`.

All proofs in this file are completely unconditional (zero `axiom`, zero `sorry`, zero heuristics).
-/

namespace Classiquant.Factory.Constants

open Classiquant.Prelude

/-- The amortized per-modulus batch factory NFS exponent constant
`c_factory = ((4 * (5 + 2 √6)) / 9)^{1/3}`. -/
noncomputable def cFactory : ℝ :=
  ((4 * (5 + 2 * Real.sqrt 6)) / 9) ^ ((1 : ℝ) / 3)

/-- The batch factory precomputation exponent constant
`c_pre = (√6 / 2) * c_factory`. -/
noncomputable def cPreFactory : ℝ :=
  (Real.sqrt 6 / 2) * cFactory

/-- The batch saturation exponent constant
`γ_sat = ((√6 - 2) / 9)^{1/3}`. -/
noncomputable def γSat : ℝ :=
  ((Real.sqrt 6 - 2) / 9) ^ ((1 : ℝ) / 3)

private lemma sqrt_six_gt_two : (2 : ℝ) < Real.sqrt 6 := by
  rw [Real.lt_sqrt (by norm_num)]
  norm_num

private lemma sqrt_six_lt_five_halves : Real.sqrt 6 < (5 : ℝ) / 2 :=
  (Real.sqrt_lt' (by norm_num)).mpr (by norm_num)

private lemma sqrt_thirteen_gt_three : (3 : ℝ) < Real.sqrt 13 := by
  rw [Real.lt_sqrt (by norm_num)]
  norm_num

theorem cFactory_pos : 0 < cFactory := by
  unfold cFactory
  apply Real.rpow_pos_of_pos
  have hsqrt : 0 ≤ Real.sqrt 6 := Real.sqrt_nonneg 6
  linarith

theorem cFactory_cube : cFactory ^ 3 = 4 * (5 + 2 * Real.sqrt 6) / 9 := by
  unfold cFactory
  apply rpow_one_third_cube
  have hsqrt : 0 ≤ Real.sqrt 6 := Real.sqrt_nonneg 6
  linarith

theorem cFactory_lt_cMNFS : cFactory < Classiquant.G1NFS.ExponentConstants.cMNFS := by
  unfold cFactory Classiquant.G1NFS.ExponentConstants.cMNFS
  have hsq6_nonneg : 0 ≤ Real.sqrt 6 := Real.sqrt_nonneg 6
  have hsq6_lt : Real.sqrt 6 < (5 : ℝ) / 2 := sqrt_six_lt_five_halves
  have hsq13_gt : (3 : ℝ) < Real.sqrt 13 := sqrt_thirteen_gt_three
  have hbase_nonneg : 0 ≤ (4 * (5 + 2 * Real.sqrt 6)) / 9 := by linarith
  have hbase_lt :
      (4 * (5 + 2 * Real.sqrt 6)) / 9 < (92 + 26 * Real.sqrt 13) / 27 := by
    linarith
  exact Real.rpow_lt_rpow hbase_nonneg hbase_lt (by norm_num)

theorem cFactory_lt_cTheta_one : cFactory < Classiquant.G1NFS.ExponentConstants.cTheta 1 :=
  lt_trans cFactory_lt_cMNFS Classiquant.G1NFS.ExponentConstants.cMNFS_lt_cTheta_one

theorem cPreFactory_cube : cPreFactory ^ 3 = (12 + 5 * Real.sqrt 6) / 3 := by
  have h6 : Real.sqrt 6 ^ 2 = 6 := Real.sq_sqrt (by norm_num)
  calc
    cPreFactory ^ 3 = (Real.sqrt 6 / 2) ^ 3 * cFactory ^ 3 := by
      unfold cPreFactory
      rw [mul_pow]
    _ = (Real.sqrt 6 / 2) ^ 3 * (4 * (5 + 2 * Real.sqrt 6) / 9) := by
      rw [cFactory_cube]
    _ = (Real.sqrt 6 ^ 2 * Real.sqrt 6 * (5 + 2 * Real.sqrt 6)) / 18 := by
      ring
    _ = (6 * Real.sqrt 6 * (5 + 2 * Real.sqrt 6)) / 18 := by
      rw [h6]
    _ = (5 * Real.sqrt 6 + 2 * Real.sqrt 6 ^ 2) / 3 := by
      ring
    _ = (12 + 5 * Real.sqrt 6) / 3 := by
      rw [h6]
      ring

theorem γSat_pos : 0 < γSat := by
  unfold γSat
  apply Real.rpow_pos_of_pos
  have hgt : (2 : ℝ) < Real.sqrt 6 := sqrt_six_gt_two
  linarith

theorem γSat_cube : γSat ^ 3 = (Real.sqrt 6 - 2) / 9 := by
  unfold γSat
  apply rpow_one_third_cube
  have hgt : (2 : ℝ) < Real.sqrt 6 := sqrt_six_gt_two
  linarith

theorem γSat_eq_cPre_sub_cFactory : γSat = cPreFactory - cFactory := by
  have h6 : Real.sqrt 6 ^ 2 = 6 := Real.sq_sqrt (by norm_num)
  have hcube_rhs : (cPreFactory - cFactory) ^ 3 = (Real.sqrt 6 - 2) / 9 := by
    have hdiff : cPreFactory - cFactory = ((Real.sqrt 6 - 2) / 2) * cFactory := by
      unfold cPreFactory
      ring
    rw [hdiff, mul_pow, cFactory_cube]
    have hnum :
        (Real.sqrt 6 - 2) ^ 3 * (5 + 2 * Real.sqrt 6) = 2 * (Real.sqrt 6 - 2) := by
      linear_combination (2 * Real.sqrt 6 ^ 2 - 7 * Real.sqrt 6 + 6) * h6
    calc
      ((Real.sqrt 6 - 2) / 2) ^ 3 * (4 * (5 + 2 * Real.sqrt 6) / 9)
          = ((Real.sqrt 6 - 2) ^ 3 * (5 + 2 * Real.sqrt 6)) / 18 := by ring
      _ = (2 * (Real.sqrt 6 - 2)) / 18 := by rw [hnum]
      _ = (Real.sqrt 6 - 2) / 9 := by ring
  apply eq_of_cube_eq
  rw [γSat_cube, hcube_rhs]

end Classiquant.Factory.Constants
