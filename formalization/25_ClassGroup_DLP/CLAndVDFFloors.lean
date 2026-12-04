import «24_ClassGroup_Heuristics»
import Mathlib.Analysis.SpecialFunctions.Pow.Real
import Mathlib.Tactic

/-!
# ClassiQuant Folder `23` — Concrete Heuristic `CL-2048` & `VDF-2048` Bit-Operation Floors

This module derives the two concrete calibrated `SIQS-M16` + `3LP` + `SGE` + Sparse-Accumulate
`Wiedemann-Dixon` `ℤ`-LIF bit-operation floors from Branches `50` & `57`:
1. `CL-2048` (`n_q = 512`, `n_K = 1024`): `≤ 2^89` (`2^89.0`)
2. `VDF-2048` (maximal fundamental `Δ_K`, `n_K = 2048`): `≤ 2^(1325/10)` (`2^132.5`)

The `*_floor_of_model` theorems are unconditional derivations over arbitrary instances of the
model structures in `«24_ClassGroup_Heuristics»` (zero `HEURISTIC_*` axioms). The `*_heuristic`
corollaries instantiate those theorems at the explicitly flagged `HEURISTIC_*` axioms from
Folder `22`.
-/

namespace Classiquant.ClassGroup.CLAndVDFFloors

open Classiquant.ClassGroup.Heuristics

/-! ### Private Arithmetic Helpers -/

private lemma rpow_two_ge_pow_nat {m : ℕ} {x : ℝ} (hx : (m : ℝ) ≤ x) :
    (2 : ℝ) ^ m ≤ (2 : ℝ) ^ x := by
  rw [← Real.rpow_natCast (2 : ℝ) m]
  exact Real.rpow_le_rpow_of_exponent_le (by norm_num : (1 : ℝ) ≤ 2) hx

private lemma mul_rpow_two_le_frac {A f e E : ℝ}
    (h : A ≤ f * (2 : ℝ) ^ (E - e)) :
    A * (2 : ℝ) ^ e ≤ f * (2 : ℝ) ^ E := by
  have h1 : A * (2 : ℝ) ^ e ≤ f * (2 : ℝ) ^ (E - e) * (2 : ℝ) ^ e :=
    mul_le_mul_of_nonneg_right h (Real.rpow_nonneg (by norm_num : (0 : ℝ) ≤ 2) e)
  have h2 : (2 : ℝ) ^ (E - e) * (2 : ℝ) ^ e = (2 : ℝ) ^ E := by
    rw [← Real.rpow_add (by norm_num : (0 : ℝ) < 2), sub_add_cancel]
  calc
    A * (2 : ℝ) ^ e ≤ f * (2 : ℝ) ^ (E - e) * (2 : ℝ) ^ e := h1
    _ = f * ((2 : ℝ) ^ (E - e) * (2 : ℝ) ^ e) := by ring
    _ = f * (2 : ℝ) ^ E := by rw [h2]

private lemma sq_le_rpow_two_of_le {x e : ℝ} (hx0 : 0 ≤ x) (hx : x ≤ (2 : ℝ) ^ e) :
    x ^ 2 ≤ (2 : ℝ) ^ (2 * e) := by
  calc
    x ^ 2 ≤ ((2 : ℝ) ^ e) ^ 2 := pow_le_pow_left₀ hx0 hx 2
    _ = (2 : ℝ) ^ e * (2 : ℝ) ^ e := sq _
    _ = (2 : ℝ) ^ (e + e) := (Real.rpow_add (by norm_num : (0 : ℝ) < 2) e e).symm
    _ = (2 : ℝ) ^ (2 * e) := by rw [two_mul]

private lemma mul_le_mul₃ {a b c a' b' c' : ℝ}
    (ha : 0 ≤ a) (hb : 0 ≤ b) (hc : 0 ≤ c)
    (haa' : a ≤ a') (hbb' : b ≤ b') (hcc' : c ≤ c') :
    a * b * c ≤ a' * b' * c' :=
  mul_le_mul (mul_le_mul haa' hbb' hb (ha.trans haa')) hcc' hc
    (mul_nonneg (ha.trans haa') (hb.trans hbb'))

private lemma mul_le_mul₄ {a b c d a' b' c' d' : ℝ}
    (ha : 0 ≤ a) (hb : 0 ≤ b) (hc : 0 ≤ c) (hd : 0 ≤ d)
    (haa' : a ≤ a') (hbb' : b ≤ b') (hcc' : c ≤ c') (hdd' : d ≤ d') :
    a * b * c * d ≤ a' * b' * c' * d' :=
  mul_le_mul (mul_le_mul₃ ha hb hc haa' hbb' hcc') hdd' hd
    (mul_nonneg (mul_nonneg (ha.trans haa') (hb.trans hbb')) (hc.trans hcc'))

/-! ### Total Bit-Operation Cost Models -/

/-- Total bit-operation cost for `CL-2048` (`n_q = 512`, `n_K = 1024`) in an arbitrary
`CL2048_Nq512_Model`. -/
noncomputable def cl2048_nq512_total_of
    (m : Classiquant.ClassGroup.Heuristics.CL2048_Nq512_Model) : ℝ :=
  m.V_sieve * m.c_sieve + m.N_passes * m.w_red * m.t_red ^ 2 * m.c_nz + m.T_overhead

/-- Total bit-operation cost for maximal-order `VDF-2048` (`n_K = 2048`) in an arbitrary
`VDF2048_Maximal_Model`. -/
noncomputable def vdf2048_maximal_total_of
    (m : Classiquant.ClassGroup.Heuristics.VDF2048_Maximal_Model) : ℝ :=
  m.V_sieve * m.c_sieve + m.N_passes * m.w_red * m.t_red ^ 2 * m.c_nz + m.T_overhead

/-- Concrete `CL-2048` (`n_q = 512`, `n_K = 1024`) total bit-operation cost evaluated at
`HEURISTIC_cl2048_nq512_concrete_floor`. -/
noncomputable def cl2048_nq512_total : ℝ :=
  cl2048_nq512_total_of Classiquant.ClassGroup.Heuristics.HEURISTIC_cl2048_nq512_concrete_floor

/-- Concrete `VDF-2048` (maximal fundamental `Δ_K`, `n_K = 2048`) total bit-operation cost
evaluated at `HEURISTIC_vdf2048_maximal_concrete_floor`. -/
noncomputable def vdf2048_maximal_total : ℝ :=
  vdf2048_maximal_total_of Classiquant.ClassGroup.Heuristics.HEURISTIC_vdf2048_maximal_concrete_floor

/-! ### Unconditional Model-Implied Floor Theorems -/

/-- Any `CL2048_Nq512_Model` satisfies the `2^89` (`2^89.0`) bit-operation floor. -/
theorem cl2048_nq512_floor_of_model
    (m : Classiquant.ClassGroup.Heuristics.CL2048_Nq512_Model) :
    cl2048_nq512_total_of m ≤ (2 : ℝ) ^ (89 : ℝ) := by
  have hSieve_raw :
      m.V_sieve * m.c_sieve ≤ ((115 : ℝ) / 2) * (2 : ℝ) ^ (82 : ℝ) := by
    calc
      m.V_sieve * m.c_sieve
          ≤ ((5 : ℝ) / 4 * (2 : ℝ) ^ (82 : ℝ)) * 46 :=
        mul_le_mul m.hV_sieve_le m.hc_sieve_le m.hc_sieve_nonneg
          (mul_nonneg (by norm_num) (Real.rpow_nonneg (by norm_num) _))
      _ = ((115 : ℝ) / 2) * (2 : ℝ) ^ (82 : ℝ) := by ring
  have hSieve_pow : (2 : ℝ) ^ (7 : ℕ) ≤ (2 : ℝ) ^ ((89 : ℝ) - (82 : ℝ)) :=
    rpow_two_ge_pow_nat (m := 7) (by norm_num)
  have hSieve_coeff :
      (115 : ℝ) / 2 ≤ ((115 : ℝ) / 256) * (2 : ℝ) ^ ((89 : ℝ) - (82 : ℝ)) := by
    calc
      (115 : ℝ) / 2 ≤ ((115 : ℝ) / 256) * (2 : ℝ) ^ (7 : ℕ) := by norm_num
      _ ≤ ((115 : ℝ) / 256) * (2 : ℝ) ^ ((89 : ℝ) - (82 : ℝ)) :=
        mul_le_mul_of_nonneg_left hSieve_pow (by norm_num)
  have hSieve :
      m.V_sieve * m.c_sieve ≤ ((115 : ℝ) / 256) * (2 : ℝ) ^ (89 : ℝ) :=
    hSieve_raw.trans (mul_rpow_two_le_frac hSieve_coeff)
  have ht_sq : m.t_red ^ 2 ≤ (2 : ℝ) ^ (69 : ℝ) := by
    have h0 := sq_le_rpow_two_of_le m.ht_red_nonneg m.ht_red_le
    have heq : 2 * ((69 : ℝ) / 2) = (69 : ℝ) := by norm_num
    rw [heq] at h0
    exact h0
  have hLA_raw :
      m.N_passes * m.w_red * m.t_red ^ 2 * m.c_nz ≤
        (437760 : ℝ) * (2 : ℝ) ^ (69 : ℝ) := by
    calc
      m.N_passes * m.w_red * m.t_red ^ 2 * m.c_nz
          ≤ 19 * 160 * (2 : ℝ) ^ (69 : ℝ) * 144 :=
        mul_le_mul₄ m.hN_passes_nonneg m.hw_red_nonneg (sq_nonneg _) m.hc_nz_nonneg
          m.hN_passes_le m.hw_red_le ht_sq m.hc_nz_le
      _ = (437760 : ℝ) * (2 : ℝ) ^ (69 : ℝ) := by ring
  have hLA_pow : (2 : ℝ) ^ (20 : ℕ) ≤ (2 : ℝ) ^ ((89 : ℝ) - (69 : ℝ)) :=
    rpow_two_ge_pow_nat (m := 20) (by norm_num)
  have hLA_coeff :
      (437760 : ℝ) ≤ ((855 : ℝ) / 2048) * (2 : ℝ) ^ ((89 : ℝ) - (69 : ℝ)) := by
    calc
      (437760 : ℝ) ≤ ((855 : ℝ) / 2048) * (2 : ℝ) ^ (20 : ℕ) := by norm_num
      _ ≤ ((855 : ℝ) / 2048) * (2 : ℝ) ^ ((89 : ℝ) - (69 : ℝ)) :=
        mul_le_mul_of_nonneg_left hLA_pow (by norm_num)
  have hLA :
      m.N_passes * m.w_red * m.t_red ^ 2 * m.c_nz ≤
        ((855 : ℝ) / 2048) * (2 : ℝ) ^ (89 : ℝ) :=
    hLA_raw.trans (mul_rpow_two_le_frac hLA_coeff)
  have hOv_pow : (2 : ℝ) ^ (14 : ℕ) ≤ (2 : ℝ) ^ ((89 : ℝ) - (75 : ℝ)) :=
    rpow_two_ge_pow_nat (m := 14) (by norm_num)
  have hOv_coeff :
      (1 : ℝ) ≤ ((1 : ℝ) / 16384) * (2 : ℝ) ^ ((89 : ℝ) - (75 : ℝ)) := by
    calc
      (1 : ℝ) ≤ ((1 : ℝ) / 16384) * (2 : ℝ) ^ (14 : ℕ) := by norm_num
      _ ≤ ((1 : ℝ) / 16384) * (2 : ℝ) ^ ((89 : ℝ) - (75 : ℝ)) :=
        mul_le_mul_of_nonneg_left hOv_pow (by norm_num)
  have hOv :
      m.T_overhead ≤ ((1 : ℝ) / 16384) * (2 : ℝ) ^ (89 : ℝ) := by
    have h1 : (2 : ℝ) ^ (75 : ℝ) ≤ ((1 : ℝ) / 16384) * (2 : ℝ) ^ (89 : ℝ) := by
      have h0 := mul_rpow_two_le_frac (e := (75 : ℝ)) hOv_coeff
      rwa [one_mul] at h0
    exact m.hT_overhead_le.trans h1
  have hpos : (0 : ℝ) ≤ (2 : ℝ) ^ (89 : ℝ) :=
    Real.rpow_nonneg (by norm_num) _
  unfold cl2048_nq512_total_of
  linarith

/-- Any `VDF2048_Maximal_Model` satisfies the `2^(1325/10)` (`2^132.5`) bit-operation floor. -/
theorem vdf2048_maximal_floor_of_model
    (m : Classiquant.ClassGroup.Heuristics.VDF2048_Maximal_Model) :
    vdf2048_maximal_total_of m ≤ (2 : ℝ) ^ ((1325 : ℝ) / 10) := by
  have hSieve_raw :
      m.V_sieve * m.c_sieve ≤ ((115 : ℝ) / 2) * (2 : ℝ) ^ ((251 : ℝ) / 2) := by
    calc
      m.V_sieve * m.c_sieve
          ≤ ((5 : ℝ) / 4 * (2 : ℝ) ^ ((251 : ℝ) / 2)) * 46 :=
        mul_le_mul m.hV_sieve_le m.hc_sieve_le m.hc_sieve_nonneg
          (mul_nonneg (by norm_num) (Real.rpow_nonneg (by norm_num) _))
      _ = ((115 : ℝ) / 2) * (2 : ℝ) ^ ((251 : ℝ) / 2) := by ring
  have hSieve_pow :
      (2 : ℝ) ^ (7 : ℕ) ≤ (2 : ℝ) ^ ((1325 : ℝ) / 10 - (251 : ℝ) / 2) :=
    rpow_two_ge_pow_nat (m := 7) (by norm_num)
  have hSieve_coeff :
      (115 : ℝ) / 2 ≤
        ((115 : ℝ) / 256) * (2 : ℝ) ^ ((1325 : ℝ) / 10 - (251 : ℝ) / 2) := by
    calc
      (115 : ℝ) / 2 ≤ ((115 : ℝ) / 256) * (2 : ℝ) ^ (7 : ℕ) := by norm_num
      _ ≤ ((115 : ℝ) / 256) * (2 : ℝ) ^ ((1325 : ℝ) / 10 - (251 : ℝ) / 2) :=
        mul_le_mul_of_nonneg_left hSieve_pow (by norm_num)
  have hSieve :
      m.V_sieve * m.c_sieve ≤
        ((115 : ℝ) / 256) * (2 : ℝ) ^ ((1325 : ℝ) / 10) :=
    hSieve_raw.trans (mul_rpow_two_le_frac hSieve_coeff)
  have ht_sq : m.t_red ^ 2 ≤ (2 : ℝ) ^ ((223 : ℝ) / 2) := by
    have h0 := sq_le_rpow_two_of_le m.ht_red_nonneg m.ht_red_le
    have heq : 2 * ((223 : ℝ) / 4) = (223 : ℝ) / 2 := by norm_num
    rw [heq] at h0
    exact h0
  have hLA_raw :
      m.N_passes * m.w_red * m.t_red ^ 2 * m.c_nz ≤
        (829440 : ℝ) * (2 : ℝ) ^ ((223 : ℝ) / 2) := by
    calc
      m.N_passes * m.w_red * m.t_red ^ 2 * m.c_nz
          ≤ 36 * 160 * (2 : ℝ) ^ ((223 : ℝ) / 2) * 144 :=
        mul_le_mul₄ m.hN_passes_nonneg m.hw_red_nonneg (sq_nonneg _) m.hc_nz_nonneg
          m.hN_passes_le m.hw_red_le ht_sq m.hc_nz_le
      _ = (829440 : ℝ) * (2 : ℝ) ^ ((223 : ℝ) / 2) := by ring
  have hLA_pow :
      (2 : ℝ) ^ (21 : ℕ) ≤ (2 : ℝ) ^ ((1325 : ℝ) / 10 - (223 : ℝ) / 2) :=
    rpow_two_ge_pow_nat (m := 21) (by norm_num)
  have hLA_coeff :
      (829440 : ℝ) ≤
        ((405 : ℝ) / 1024) * (2 : ℝ) ^ ((1325 : ℝ) / 10 - (223 : ℝ) / 2) := by
    calc
      (829440 : ℝ) ≤ ((405 : ℝ) / 1024) * (2 : ℝ) ^ (21 : ℕ) := by norm_num
      _ ≤ ((405 : ℝ) / 1024) * (2 : ℝ) ^ ((1325 : ℝ) / 10 - (223 : ℝ) / 2) :=
        mul_le_mul_of_nonneg_left hLA_pow (by norm_num)
  have hLA :
      m.N_passes * m.w_red * m.t_red ^ 2 * m.c_nz ≤
        ((405 : ℝ) / 1024) * (2 : ℝ) ^ ((1325 : ℝ) / 10) :=
    hLA_raw.trans (mul_rpow_two_le_frac hLA_coeff)
  have hOv_pow :
      (2 : ℝ) ^ (14 : ℕ) ≤ (2 : ℝ) ^ ((1325 : ℝ) / 10 - (237 : ℝ) / 2) :=
    rpow_two_ge_pow_nat (m := 14) (by norm_num)
  have hOv_coeff :
      (1 : ℝ) ≤
        ((1 : ℝ) / 16384) * (2 : ℝ) ^ ((1325 : ℝ) / 10 - (237 : ℝ) / 2) := by
    calc
      (1 : ℝ) ≤ ((1 : ℝ) / 16384) * (2 : ℝ) ^ (14 : ℕ) := by norm_num
      _ ≤ ((1 : ℝ) / 16384) * (2 : ℝ) ^ ((1325 : ℝ) / 10 - (237 : ℝ) / 2) :=
        mul_le_mul_of_nonneg_left hOv_pow (by norm_num)
  have hOv :
      m.T_overhead ≤ ((1 : ℝ) / 16384) * (2 : ℝ) ^ ((1325 : ℝ) / 10) := by
    have h1 :
        (2 : ℝ) ^ ((237 : ℝ) / 2) ≤
          ((1 : ℝ) / 16384) * (2 : ℝ) ^ ((1325 : ℝ) / 10) := by
      have h0 := mul_rpow_two_le_frac (e := ((237 : ℝ) / 2)) hOv_coeff
      rwa [one_mul] at h0
    exact m.hT_overhead_le.trans h1
  have hpos : (0 : ℝ) ≤ (2 : ℝ) ^ ((1325 : ℝ) / 10) :=
    Real.rpow_nonneg (by norm_num) _
  unfold vdf2048_maximal_total_of
  linarith

/-! ### Heuristic-Instantiated Concrete Floors -/

/-- Concrete `CL-2048` (`n_q = 512`, `n_K = 1024`) bit-operation floor (`≤ 2^89`), conditional on
`HEURISTIC_cl2048_nq512_concrete_floor`. -/
theorem cl2048_nq512_floor_heuristic :
    cl2048_nq512_total ≤ (2 : ℝ) ^ (89 : ℝ) :=
  cl2048_nq512_floor_of_model HEURISTIC_cl2048_nq512_concrete_floor

/-- Concrete maximal-order `VDF-2048` (`n_K = 2048`) bit-operation floor (`≤ 2^(1325/10)`),
conditional on `HEURISTIC_vdf2048_maximal_concrete_floor`. -/
theorem vdf2048_maximal_floor_heuristic :
    vdf2048_maximal_total ≤ (2 : ℝ) ^ ((1325 : ℝ) / 10) :=
  vdf2048_maximal_floor_of_model HEURISTIC_vdf2048_maximal_concrete_floor

/-- Combined concrete heuristic bit-operation floor summary for `CL-2048` and `VDF-2048`,
conditional on the two Folder-`22` heuristics. -/
theorem cl2048_and_vdf2048_floors_heuristic :
    cl2048_nq512_total ≤ (2 : ℝ) ^ (89 : ℝ) ∧
    vdf2048_maximal_total ≤ (2 : ℝ) ^ ((1325 : ℝ) / 10) :=
  ⟨cl2048_nq512_floor_heuristic, vdf2048_maximal_floor_heuristic⟩

end Classiquant.ClassGroup.CLAndVDFFloors
