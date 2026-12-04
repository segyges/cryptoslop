import «6_G1_NFS_Relations».ExponentConstants
import Mathlib.Analysis.Real.Sqrt
import Mathlib.Analysis.SpecialFunctions.Pow.Real
import Mathlib.Tactic

/-!
# ClassiQuant Folder `16` — Polynomial Selection & 2-MNFS Variational Walls (`PolySelectionWalls`)

Exact unconditional algebraic walls for polynomial selection in GNFS and 2-MNFS:
- `c2MNFS = (4 (7 + 4 √3) / 9)^{1/3}`, with strict ordering `c2MNFS < cMNFS < cTheta 1`.
- `dual_resultant_counting_floor`: Hadamard + Wigert dual resultant counting forces `η₁ + η₂ ≥ 2`.
- `single_poly_variational_floor`: single-polynomial GNFS balance implies `(2 β)³ ≥ cTheta 1³ = 64/9`.
- `two_mnfs_excess_identity` and `two_mnfs_universal_floor`: 2-MNFS variational balance with
  intra-family resultant floor implies `(2 β)³ ≥ c2MNFS³ = 4 (7 + 4 √3) / 9`.

All proofs in this file are completely unconditional (zero `axiom`, zero `sorry`, zero heuristics).
-/

namespace Classiquant.Walls.PolySelection

open Classiquant.G1NFS.ExponentConstants

/-- The 2-MNFS universal variational floor exponent constant
`c_2MNFS = (4 (7 + 4 √3) / 9)^{1/3}`. -/
noncomputable def c2MNFS : ℝ :=
  ((4 * (7 + 4 * Real.sqrt 3)) / 9) ^ ((1 : ℝ) / 3)

private lemma rpow_one_third_cube {x : ℝ} (hx : 0 ≤ x) :
    (x ^ ((1 : ℝ) / 3)) ^ (3 : ℕ) = x := by
  rw [← Real.rpow_natCast, ← Real.rpow_mul hx]
  have h : ((1 : ℝ) / 3) * ((3 : ℕ) : ℝ) = 1 := by norm_num
  rw [h, Real.rpow_one]

theorem c2MNFS_cube : c2MNFS ^ 3 = (4 * (7 + 4 * Real.sqrt 3)) / 9 := by
  unfold c2MNFS
  apply rpow_one_third_cube
  have hsqrt : 0 ≤ Real.sqrt 3 := Real.sqrt_nonneg 3
  linarith

theorem c2MNFS_lt_cMNFS : c2MNFS < cMNFS := by
  unfold c2MNFS cMNFS
  have hsqrt3_nonneg : 0 ≤ Real.sqrt 3 := Real.sqrt_nonneg 3
  have hsqrt3_lt : Real.sqrt 3 < (174 : ℝ) / 100 :=
    (Real.sqrt_lt' (by norm_num)).mpr (by norm_num)
  have hsqrt13_gt : (360 : ℝ) / 100 < Real.sqrt 13 :=
    (Real.lt_sqrt (by norm_num)).mpr (by norm_num)
  have hbase_nonneg : 0 ≤ (4 * (7 + 4 * Real.sqrt 3)) / 9 := by linarith
  have hbase_lt : (4 * (7 + 4 * Real.sqrt 3)) / 9 < (92 + 26 * Real.sqrt 13) / 27 := by
    linarith
  exact Real.rpow_lt_rpow hbase_nonneg hbase_lt (by norm_num)

theorem c2MNFS_lt_cTheta_one : c2MNFS < cTheta 1 :=
  lt_trans c2MNFS_lt_cMNFS cMNFS_lt_cTheta_one

theorem dual_resultant_counting_floor
    (θ η₁ η₂ : ℝ)
    (hHadamard : 1 ≤ (1 - θ) * η₁ + θ * η₂)
    (hWigert : 1 ≤ θ * η₁ + (1 - θ) * η₂) :
    2 ≤ η₁ + η₂ := by
  have hsum : ((1 - θ) * η₁ + θ * η₂) + (θ * η₁ + (1 - θ) * η₂) = η₁ + η₂ := by ring
  linarith

theorem single_poly_variational_floor
    (Δ β η₁ η₂ : ℝ) (hΔ : 0 < Δ) (hβ : 0 < β)
    (hη : 2 ≤ η₁ + η₂)
    (hbal : (η₁ + η₂) / Δ + Δ * β ≤ 3 * β ^ 2) :
    cTheta 1 ^ 3 ≤ (2 * β) ^ 3 := by
  rw [cTheta_one_cube]
  have hdiv : 2 / Δ ≤ (η₁ + η₂) / Δ := div_le_div_of_nonneg_right hη hΔ.le
  have h1 : 2 / Δ + Δ * β ≤ 3 * β ^ 2 := by linarith
  have hpos : 0 ≤ 2 / Δ + Δ * β := by positivity
  have hsq_le : (2 / Δ + Δ * β) ^ 2 ≤ (3 * β ^ 2) ^ 2 := by
    rw [sq, sq]
    exact mul_le_mul h1 h1 hpos (by positivity)
  have hid : (2 / Δ + Δ * β) ^ 2 = (2 / Δ - Δ * β) ^ 2 + 8 * β := by
    have hΔ0 : Δ ≠ 0 := hΔ.ne'
    field_simp
    ring
  have hsq_nonneg : 0 ≤ (2 / Δ - Δ * β) ^ 2 := sq_nonneg _
  have h8 : 8 * β ≤ 9 * β ^ 4 := by
    have h9 : (3 * β ^ 2) ^ 2 = 9 * β ^ 4 := by ring
    linarith
  have h8' : 8 * β ≤ (9 * β ^ 3) * β := by
    have hpow : (9 * β ^ 3) * β = 9 * β ^ 4 := by ring
    linarith
  have hcube : 8 ≤ 9 * β ^ 3 := le_of_mul_le_mul_right h8' hβ
  have hgoal : (2 * β) ^ 3 = 8 * β ^ 3 := by ring
  linarith

theorem two_mnfs_excess_identity
    (δ y : ℝ) (hδ : 1 - 2 * δ ≠ 0) :
    (2 * (1 - y) + y / (1 - 2 * δ)) * ((2 - y) / 2 - δ * y) =
      (2 - y) ^ 2 / 2 + 4 * δ ^ 2 * y * (1 - y) / (1 - 2 * δ) := by
  field_simp
  ring

theorem two_mnfs_universal_floor
    (Δ β θ y η₁ η₂ : ℝ)
    (hΔ : 0 < Δ) (hβ : 0 < β)
    (hθ0 : 0 < θ) (hθ1 : θ < 1)
    (hy0 : 0 ≤ y) (hy1 : y < 1)
    (hsum : 2 ≤ η₁ + η₂)
    (hintra : 1 ≤ 2 * (1 - θ) * η₂)
    (hbal : (1 / Δ) * (η₁ + η₂ / (1 - y)) + Δ * β * (θ + (1 - θ) / (1 - y)) ≤
      3 * β ^ 2 * (1 + y)) :
    c2MNFS ^ 3 ≤ (2 * β) ^ 3 := by
  set δ : ℝ := θ - 1 / 2
  have h1y_pos : 0 < 1 - y := by linarith
  have h1y_ne : 1 - y ≠ 0 := h1y_pos.ne'
  have h12δ_eq : 1 - 2 * δ = 2 * (1 - θ) := by
    dsimp [δ]
    ring
  have h12δ_pos : 0 < 1 - 2 * δ := by linarith
  have h12δ_ne : 1 - 2 * δ ≠ 0 := h12δ_pos.ne'
  have hη₂_ge : 1 / (1 - 2 * δ) ≤ η₂ := by
    rw [div_le_iff₀ h12δ_pos]
    have hmul : η₂ * (1 - 2 * δ) = 2 * (1 - θ) * η₂ := by
      rw [h12δ_eq]
      ring
    linarith
  have hu_ge : 2 * (1 - y) + y / (1 - 2 * δ) ≤ η₁ * (1 - y) + η₂ := by
    have hdecomp : η₁ * (1 - y) + η₂ = (η₁ + η₂) * (1 - y) + y * η₂ := by ring
    have hterm1 : 2 * (1 - y) ≤ (η₁ + η₂) * (1 - y) :=
      mul_le_mul_of_nonneg_right hsum h1y_pos.le
    have hterm2 : y / (1 - 2 * δ) ≤ y * η₂ := by
      have hydiv : y / (1 - 2 * δ) = y * (1 / (1 - 2 * δ)) := by ring
      rw [hydiv]
      exact mul_le_mul_of_nonneg_left hη₂_ge hy0
    linarith
  have hθy_eq : 1 - θ * y = (2 - y) / 2 - δ * y := by
    dsimp [δ]
    ring
  have hθy_pos : 0 < 1 - θ * y := by
    have hθy_lt : θ * y ≤ 1 * y := mul_le_mul_of_nonneg_right hθ1.le hy0
    linarith
  have hStepA : (2 - y) ^ 2 / 2 ≤ (η₁ * (1 - y) + η₂) * (1 - θ * y) := by
    have hexcess : 0 ≤ 4 * δ ^ 2 * y * (1 - y) / (1 - 2 * δ) := by positivity
    calc
      (2 - y) ^ 2 / 2
          ≤ (2 - y) ^ 2 / 2 + 4 * δ ^ 2 * y * (1 - y) / (1 - 2 * δ) := by linarith
      _ = (2 * (1 - y) + y / (1 - 2 * δ)) * ((2 - y) / 2 - δ * y) :=
            (two_mnfs_excess_identity δ y h12δ_ne).symm
      _ = (2 * (1 - y) + y / (1 - 2 * δ)) * (1 - θ * y) := by rw [← hθy_eq]
      _ ≤ (η₁ * (1 - y) + η₂) * (1 - θ * y) :=
            mul_le_mul_of_nonneg_right hu_ge hθy_pos.le
  set u : ℝ := η₁ * (1 - y) + η₂
  set v : ℝ := β * (1 - θ * y)
  have hbal_scaled : u / Δ + Δ * v ≤ 3 * β ^ 2 * (1 - y ^ 2) := by
    have hmul := mul_le_mul_of_nonneg_right hbal h1y_pos.le
    have hΔ0 : Δ ≠ 0 := hΔ.ne'
    have hlhs : ((1 / Δ) * (η₁ + η₂ / (1 - y)) + Δ * β * (θ + (1 - θ) / (1 - y))) * (1 - y) =
        u / Δ + Δ * v := by
      dsimp [u, v]
      field_simp
      ring
    have hrhs : 3 * β ^ 2 * (1 + y) * (1 - y) = 3 * β ^ 2 * (1 - y ^ 2) := by ring
    linarith
  have hu_nonneg : 0 ≤ u := by
    have h0 : 0 ≤ 2 * (1 - y) + y / (1 - 2 * δ) := by positivity
    dsimp [u]
    linarith
  have hv_nonneg : 0 ≤ v := by
    dsimp [v]
    exact mul_nonneg hβ.le hθy_pos.le
  have hsum_nonneg : 0 ≤ u / Δ + Δ * v := by positivity
  have h1y2_pos : 0 < 1 - y ^ 2 := by
    have hfac : 1 - y ^ 2 = (1 - y) * (1 + y) := by ring
    rw [hfac]
    have h1py : 0 < 1 + y := by linarith
    exact mul_pos h1y_pos h1py
  have hsq_le : (u / Δ + Δ * v) ^ 2 ≤ (3 * β ^ 2 * (1 - y ^ 2)) ^ 2 := by
    rw [sq, sq]
    exact mul_le_mul hbal_scaled hbal_scaled hsum_nonneg (by positivity)
  have hamgm : 4 * u * v ≤ (u / Δ + Δ * v) ^ 2 := by
    have hΔ0 : Δ ≠ 0 := hΔ.ne'
    have hid : (u / Δ + Δ * v) ^ 2 - 4 * u * v = (u / Δ - Δ * v) ^ 2 := by
      field_simp
      ring
    have hsq : 0 ≤ (u / Δ - Δ * v) ^ 2 := sq_nonneg _
    linarith
  have h4uv : 2 * (2 - y) ^ 2 * β ≤ 4 * u * v := by
    have h4β : 0 ≤ 4 * β := by positivity
    have hmul := mul_le_mul_of_nonneg_left hStepA h4β
    have hlhs : 4 * β * ((2 - y) ^ 2 / 2) = 2 * (2 - y) ^ 2 * β := by ring
    have hrhs : 4 * β * ((η₁ * (1 - y) + η₂) * (1 - θ * y)) = 4 * u * v := by
      dsimp [u, v]
      ring
    linarith
  have hStepB : 2 * (2 - y) ^ 2 ≤ 9 * β ^ 3 * (1 - y ^ 2) ^ 2 := by
    have hβ_ineq : 2 * (2 - y) ^ 2 * β ≤ (9 * β ^ 3 * (1 - y ^ 2) ^ 2) * β := by
      have hrhs : (3 * β ^ 2 * (1 - y ^ 2)) ^ 2 = (9 * β ^ 3 * (1 - y ^ 2) ^ 2) * β := by ring
      linarith
    exact le_of_mul_le_mul_right hβ_ineq hβ
  have hsqrt3_sq : Real.sqrt 3 ^ 2 = 3 := Real.sq_sqrt (by norm_num)
  have hsqrt3_nonneg : 0 ≤ Real.sqrt 3 := Real.sqrt_nonneg 3
  have hlin_id : 2 * (2 - y) - (2 + Real.sqrt 3) * (1 - y ^ 2) =
      (2 + Real.sqrt 3) * (y - (2 - Real.sqrt 3)) ^ 2 := by
    have h1 : (2 + Real.sqrt 3) * (y - (2 - Real.sqrt 3)) ^ 2 =
        (2 + Real.sqrt 3) * y ^ 2 - 2 * (4 - Real.sqrt 3 ^ 2) * y +
          (4 - Real.sqrt 3 ^ 2) * (2 - Real.sqrt 3) := by ring
    rw [h1, hsqrt3_sq]
    ring
  have hlin_le : (2 + Real.sqrt 3) * (1 - y ^ 2) ≤ 2 * (2 - y) := by
    have hnonneg : 0 ≤ (2 + Real.sqrt 3) * (y - (2 - Real.sqrt 3)) ^ 2 := by positivity
    linarith
  have hlin_nonneg : 0 ≤ (2 + Real.sqrt 3) * (1 - y ^ 2) := by positivity
  have h2y_nonneg : 0 ≤ 2 * (2 - y) := by linarith
  have hsq_stepC : ((2 + Real.sqrt 3) * (1 - y ^ 2)) ^ 2 ≤ (2 * (2 - y)) ^ 2 := by
    have hprod :
        ((2 + Real.sqrt 3) * (1 - y ^ 2)) * ((2 + Real.sqrt 3) * (1 - y ^ 2)) ≤
          (2 * (2 - y)) * (2 * (2 - y)) :=
      mul_le_mul hlin_le hlin_le hlin_nonneg h2y_nonneg
    rw [sq ((2 + Real.sqrt 3) * (1 - y ^ 2)), sq (2 * (2 - y))]
    exact hprod
  have h7_id : ((2 + Real.sqrt 3) * (1 - y ^ 2)) ^ 2 =
      (7 + 4 * Real.sqrt 3) * (1 - y ^ 2) ^ 2 := by
    have h1 : ((2 + Real.sqrt 3) * (1 - y ^ 2)) ^ 2 =
        (4 + 4 * Real.sqrt 3 + Real.sqrt 3 ^ 2) * (1 - y ^ 2) ^ 2 := by ring
    rw [h1, hsqrt3_sq]
    ring
  have h4_id : (2 * (2 - y)) ^ 2 = 2 * (2 * (2 - y) ^ 2) := by ring
  have hcomb : (7 + 4 * Real.sqrt 3) * (1 - y ^ 2) ^ 2 ≤
      (18 * β ^ 3) * (1 - y ^ 2) ^ 2 := by
    have h18 : 2 * (9 * β ^ 3 * (1 - y ^ 2) ^ 2) = (18 * β ^ 3) * (1 - y ^ 2) ^ 2 := by ring
    linarith
  have h1y2_sq_pos : 0 < (1 - y ^ 2) ^ 2 := sq_pos_of_pos h1y2_pos
  have h7_le : 7 + 4 * Real.sqrt 3 ≤ 18 * β ^ 3 :=
    le_of_mul_le_mul_right hcomb h1y2_sq_pos
  rw [c2MNFS_cube]
  have hgoal : (2 * β) ^ 3 = 8 * β ^ 3 := by ring
  linarith

end Classiquant.Walls.PolySelection
