import «0_Prelude»
import «4_G1_NFS_Axioms»
import Mathlib.Analysis.Real.Sqrt
import Mathlib.Analysis.SpecialFunctions.Pow.Real
import Mathlib.Tactic

/-!
# ClassiQuant Folder `6` — NFS/MNFS Subexponential Exponent Constants (`ExponentConstants`)

Exact algebraic identities and strict inequalities for the `L_N[1/3, c]` relation-collection
and factoring exponent constants:
- `cTheta θ = (32 (θ + 1) / (9 θ²))^{1/3}`, with `cTheta (1/2) = (64/3)^{1/3}` and
  `cTheta 1 = (64/9)^{1/3}`.
- `cMNFS = ((92 + 26 √13) / 27)^{1/3}`.
- Strict ordering `cMNFS < cTheta 1 < cTheta (1/2)`.
- Strict separation below the reference constant `N2_exponent = 105`:
  `54 * cTheta 1 < 105` and `55 * cMNFS < 105`.

All proofs in this file are completely unconditional (zero `axiom`, zero `sorry`, zero heuristics).
-/

namespace Classiquant.G1NFS.ExponentConstants

open Classiquant.Prelude

/-- The `θ`-parameterized GNFS subexponential exponent constant
`c_θ = (32 (θ + 1) / (9 θ²))^{1/3}`. -/
noncomputable def cTheta (θ : ℝ) : ℝ :=
  ((32 * (θ + 1)) / (9 * θ ^ 2)) ^ ((1 : ℝ) / 3)

/-- The Coppersmith Multiple Number Field Sieve (MNFS) exponent constant
`c_MNFS = ((92 + 26 √13) / 27)^{1/3}`. -/
noncomputable def cMNFS : ℝ :=
  ((92 + 26 * Real.sqrt 13) / 27) ^ ((1 : ℝ) / 3)

theorem cTheta_half_cube : cTheta ((1 : ℝ) / 2) ^ 3 = 64 / 3 := by
  unfold cTheta
  rw [rpow_one_third_cube (by norm_num)]
  norm_num

theorem cTheta_one_cube : cTheta 1 ^ 3 = 64 / 9 := by
  unfold cTheta
  rw [rpow_one_third_cube (by norm_num)]
  norm_num

theorem cMNFS_cube : cMNFS ^ 3 = (92 + 26 * Real.sqrt 13) / 27 := by
  unfold cMNFS
  apply rpow_one_third_cube
  have hsqrt : 0 ≤ Real.sqrt 13 := Real.sqrt_nonneg 13
  linarith

theorem cMNFS_lt_cTheta_one : cMNFS < cTheta 1 := by
  unfold cMNFS cTheta
  have hsqrt_nonneg : 0 ≤ Real.sqrt 13 := Real.sqrt_nonneg 13
  have hsqrt_lt : Real.sqrt 13 < (50 : ℝ) / 13 :=
    (Real.sqrt_lt' (by norm_num)).mpr (by norm_num)
  have hbase_nonneg : 0 ≤ (92 + 26 * Real.sqrt 13) / 27 := by linarith
  have hbase_lt : (92 + 26 * Real.sqrt 13) / 27 < (32 * ((1 : ℝ) + 1)) / (9 * (1 : ℝ) ^ 2) := by
    have hnorm : (32 * ((1 : ℝ) + 1)) / (9 * (1 : ℝ) ^ 2) = 64 / 9 := by norm_num
    linarith
  exact Real.rpow_lt_rpow hbase_nonneg hbase_lt (by norm_num)

theorem cTheta_one_lt_cTheta_half : cTheta 1 < cTheta ((1 : ℝ) / 2) := by
  unfold cTheta
  exact Real.rpow_lt_rpow (by norm_num) (by norm_num) (by norm_num)

theorem gnfs_crushes_N2 : 54 * cTheta 1 < Classiquant.G1NFS.Axioms.N2_exponent := by
  unfold Classiquant.G1NFS.Axioms.N2_exponent
  apply lt_of_cube_lt
  rw [mul_pow, cTheta_one_cube]
  norm_num

theorem mnfs_crushes_N2 : 55 * cMNFS < Classiquant.G1NFS.Axioms.N2_exponent := by
  unfold Classiquant.G1NFS.Axioms.N2_exponent
  apply lt_of_cube_lt
  rw [mul_pow, cMNFS_cube]
  have hsqrt_lt : Real.sqrt 13 < (361 : ℝ) / 100 :=
    (Real.sqrt_lt' (by norm_num)).mpr (by norm_num)
  calc
    (55 : ℝ) ^ 3 * ((92 + 26 * Real.sqrt 13) / 27)
        < (55 : ℝ) ^ 3 * ((92 + 26 * ((361 : ℝ) / 100)) / 27) := by linarith
    _ < (105 : ℝ) ^ 3 := by norm_num

end Classiquant.G1NFS.ExponentConstants
