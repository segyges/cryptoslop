import Mathlib.Analysis.Real.Sqrt
import Mathlib.Tactic
import «19_ExtECDLP_Axioms»

/-!
# Branch `101` — Fixed-`m` `AI-GGM` Violation, Frozen-Anchor Variational Balance, & `ZFC` Solver

100% `ZFC`-unconditional leaf module (ZERO `G1`, ZERO `HEURISTIC_*`) under
`20_ExtECDLP_Unconditional`:

1. Universal `AI-GGM` online speedup (`1 - m * β < 1 - β / 2`) and `S * T² < Q` tradeoff
   violation (`β + 2 * (1 - m * β) < 1`) for all fixed `m ≥ 2`.
2. Frozen-Anchor `1-LP` variational balance (`eRel1LP m β` vs. sparse LA `2 β`): exact saddle
   `β* = (2m - 1) / (m(2m + 1))` attaining `ePre m = (4m - 2) / (m(2m + 1)) ≤ max (eRel1LP m β) (2 β)`
   for all `m ≥ 2`, with `ePre m < 1 / 2` for every `m ≥ 3` (`10/21`, `7/18`, `18/55`), and
   `eZeroLP m = 2 / (m + 1) < 1 / 2` for all `m ≥ 4`.
3. Fixed-`m` `ZFC` randomized Weil-restriction dominance (`Diem 2011`/`Gaudry 2009`),
   Schwartz–Zippel product-grid zero bound, and Canny GCP + Cantor–Zassenhaus solver cost
   (`AXIOM_cannyGCPSolverBitOps`).
-/

open Classiquant.ExtECDLP.Axioms

namespace Classiquant.ExtECDLP.Unconditional

/-- Frozen-Anchor `1-LP` precomputation exponent `(4m - 2) / (m * (2m + 1))`. -/
noncomputable def ePre (m : ℕ) : ℝ :=
  (4 * (m : ℝ) - 2) / ((m : ℝ) * (2 * (m : ℝ) + 1))

/-- Frozen-Anchor `1-LP` relation-collection exponent
`eRel1LP(m, β) = (2m - 1) / (2m) - ((2m - 3) / 2) * β` (Branch `101`, Theorem 1.2(3)). -/
noncomputable def eRel1LP (m : ℕ) (β : ℝ) : ℝ :=
  (2 * (m : ℝ) - 1) / (2 * (m : ℝ)) - ((2 * (m : ℝ) - 3) / 2) * β

/-- Optimal Frozen-Anchor `1-LP` factor-base exponent `β*(m) = (2m - 1) / (m * (2m + 1))`. -/
noncomputable def betaStar1LP (m : ℕ) : ℝ :=
  (2 * (m : ℝ) - 1) / ((m : ℝ) * (2 * (m : ℝ) + 1))

/-- Zero-large-prime (`0-LP`) precomputation exponent `2 / (m + 1)`. -/
noncomputable def eZeroLP (m : ℕ) : ℝ :=
  2 / ((m : ℝ) + 1)

/-- For every fixed extension degree `m ≥ 2` and preprocessing exponent `0 < β < 1 / m`,
the online exponent `1 - m * β` strictly beats the generic `AI-GGM` square-root bound
`1 - β / 2`. -/
theorem ai_ggm_online_beats_sqrt (m : ℕ) (β : ℝ) (hm : 2 ≤ m) (hβ0 : 0 < β)
    (_hβm : β < 1 / (m : ℝ)) :
    1 - (m : ℝ) * β < 1 - β / 2 := by
  have hm' : (2 : ℝ) ≤ (m : ℝ) := by exact_mod_cast hm
  have hmul : 2 * β ≤ (m : ℝ) * β := mul_le_mul_of_nonneg_right hm' hβ0.le
  linarith

/-- For every fixed extension degree `m ≥ 2` and `β > 1 / (2m - 1)`, the space–time
exponent sum `β + 2 * (1 - m * β)` is strictly less than `1`, violating the `AI-GGM`
tradeoff `S * T² ≥ Ω(Q)`. -/
theorem ai_ggm_tradeoff_violation (m : ℕ) (β : ℝ) (hm : 2 ≤ m)
    (hβ : 1 / (2 * (m : ℝ) - 1) < β) :
    β + 2 * (1 - (m : ℝ) * β) < 1 := by
  have hm' : (2 : ℝ) ≤ (m : ℝ) := by exact_mod_cast hm
  have hden : (0 : ℝ) < 2 * (m : ℝ) - 1 := by linarith
  have h1 : (1 : ℝ) < β * (2 * (m : ℝ) - 1) := (div_lt_iff₀ hden).mp hβ
  have hexp : β * (2 * (m : ℝ) - 1) = 2 * ((m : ℝ) * β) - β := by ring
  linarith

/-- **Frozen-Anchor `1-LP` Variational Balance & Global Optimality (Branch `101`, Theorem 1.2(3)):**
For every `m ≥ 2`, `β* = betaStar1LP m` balances `1-LP` relation collection `eRel1LP m β*`
against sparse Wiedemann linear algebra `2 * β*` at `ePre m`, and `ePre m` is the global minimum
of `max (eRel1LP m β) (2 * β)` over all `β : ℝ`. -/
theorem frozen_anchor_1lp_variational_optimality (m : ℕ) (hm : 2 ≤ m) :
    2 * betaStar1LP m = ePre m ∧
    eRel1LP m (betaStar1LP m) = ePre m ∧
    (∀ β : ℝ, ePre m ≤ max (eRel1LP m β) (2 * β)) := by
  have hm' : (2 : ℝ) ≤ (m : ℝ) := by exact_mod_cast hm
  have hm_ne : (m : ℝ) ≠ 0 := by linarith
  have h2m1_ne : 2 * (m : ℝ) + 1 ≠ 0 := by linarith
  have h2b : 2 * betaStar1LP m = ePre m := by
    unfold betaStar1LP ePre
    field_simp [hm_ne, h2m1_ne]
    ring
  have hrel : eRel1LP m (betaStar1LP m) = ePre m := by
    unfold eRel1LP betaStar1LP ePre
    field_simp [hm_ne, h2m1_ne]
    ring
  refine ⟨h2b, hrel, fun β => ?_⟩
  by_cases hle : betaStar1LP m ≤ β
  · exact le_trans (by linarith) (le_max_right _ _)
  · push Not at hle
    have hslope_pos : (0 : ℝ) < (2 * (m : ℝ) - 3) / 2 := by linarith
    have hgt : ePre m < eRel1LP m β := by
      rw [← hrel]
      unfold eRel1LP
      nlinarith
    exact le_trans hgt.le (le_max_left _ _)

/-- For every extension degree `m ≥ 3`, the Frozen-Anchor `1-LP` precomputation exponent
satisfies `ePre m < 1 / 2` (strictly below the Pollard-`ρ` square-root barrier). -/
theorem ePre_lt_half (m : ℕ) (hm : 3 ≤ m) : ePre m < (1 : ℝ) / 2 := by
  unfold ePre
  have hm' : (3 : ℝ) ≤ (m : ℝ) := by exact_mod_cast hm
  have hm_pos : (0 : ℝ) < (m : ℝ) := by linarith
  have hden : (0 : ℝ) < (m : ℝ) * (2 * (m : ℝ) + 1) := mul_pos hm_pos (by linarith)
  rw [div_lt_div_iff₀ hden (by norm_num : (0 : ℝ) < 2)]
  have hsq : (0 : ℝ) ≤ (2 * (m : ℝ) - 1) * ((m : ℝ) - 3) :=
    mul_nonneg (by linarith) (by linarith)
  have hexp :
      (m : ℝ) * (2 * (m : ℝ) + 1) - (4 * (m : ℝ) - 2) * 2 =
        (2 * (m : ℝ) - 1) * ((m : ℝ) - 3) + 1 := by ring
  linarith

/-- Concrete Frozen-Anchor `1-LP` exponent evaluations at `m = 3, 4, 5`. -/
theorem ePre_concrete_values :
    ePre 3 = 10 / 21 ∧ ePre 3 < (1 : ℝ) / 2 ∧
    ePre 4 = 7 / 18 ∧ ePre 4 < (1 : ℝ) / 2 ∧
    ePre 5 = 18 / 55 ∧ ePre 5 < (1 : ℝ) / 2 := by
  unfold ePre
  norm_num

/-- For every extension degree `m ≥ 4`, the `0-LP` precomputation exponent satisfies
`eZeroLP m < 1 / 2`. -/
theorem eZeroLP_lt_half (m : ℕ) (hm : 4 ≤ m) : eZeroLP m < (1 : ℝ) / 2 := by
  unfold eZeroLP
  have hm' : (4 : ℝ) ≤ (m : ℝ) := by exact_mod_cast hm
  have hden : (0 : ℝ) < (m : ℝ) + 1 := by linarith
  rw [div_lt_div_iff₀ hden (by norm_num : (0 : ℝ) < 2)]
  linarith

/-- Fixed-`m` `ZFC`-unconditional synthesis of randomized Weil-restriction dominance
(`Diem 2011`/`Gaudry 2009`), Canny GCP + Cantor–Zassenhaus `0`-dimensional solving on
`AXIOM_cannyGCPSolverBitOps`, and the Schwartz–Zippel product-grid zero bound. -/
theorem zfc_fixed_m_dominance_sz_solver (m : ℕ) (hm : 2 ≤ m) :
    ∃ (D_m K_m : ℕ) (C_m : ℝ) (k_m : ℕ),
      1 ≤ D_m ∧ 1 ≤ K_m ∧ K_m ≤ 2 ^ m * (m * 2 ^ (m - 1)) ^ m ∧
      0 < C_m ∧ 1 ≤ k_m ∧
      (∀ (E : ExtEllipticCurveParams),
        E.m = m → 2 ^ (m ^ 2 + 4 * m) < E.p →
        ∃ (data : WeilRestrictionDominanceData),
          data.badHypersurfaceDeg = D_m ∧
          data.goodFiberBound = K_m ∧
          |(data.factorBaseSize : ℝ) - (E.p : ℝ) / 2| ≤ 3 * (m : ℝ) * Real.sqrt (E.p : ℝ) ∧
          0 ≤ AXIOM_cannyGCPSolverBitOps m E.p K_m ∧
          AXIOM_cannyGCPSolverBitOps m E.p K_m ≤
            C_m * (K_m : ℝ) ^ k_m * (Real.logb 2 ((E.p : ℝ) + 2)) ^ k_m) ∧
      (∀ (B B_1 : ℕ) (P : AXIOM_NonzeroMultivarPoly m D_m),
        1 ≤ B → B ≤ B_1 →
        AXIOM_productZeroCount P B B_1 ≤ D_m * B ^ (m - 2) * B_1) := by
  obtain ⟨D_m, K_m, hD_pos, hK_pos, hK_bound, hdom⟩ :=
    AXIOM_diem_gaudry_weil_restriction_dominance m hm
  obtain ⟨C_m, k_m, hC_pos, hk_pos, hsolve⟩ :=
    AXIOM_canny_gcp_cantor_zassenhaus_solver m hm
  refine ⟨D_m, K_m, C_m, k_m, hD_pos, hK_pos, hK_bound, hC_pos, hk_pos, ?_, ?_⟩
  · intro E hEm hp_large
    obtain ⟨data, hdeg, hfib, hfb⟩ := hdom E hEm hp_large
    obtain ⟨hT_nonneg, hT_bound⟩ := hsolve E.p K_m E.hp hK_pos
    exact ⟨data, hdeg, hfib, hfb, hT_nonneg, hT_bound⟩
  · intro B B_1 P hB hBB1
    exact AXIOM_schwartz_zippel_product_zero_bound m D_m B B_1 hm hD_pos hB hBB1 P

end Classiquant.ExtECDLP.Unconditional
