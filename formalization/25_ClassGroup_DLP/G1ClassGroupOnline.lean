import «0_Prelude»
import «16_BN254_DSA_MODP_Floors».OnlineDLPFloors
import «23_ClassGroup_Axioms»
import Mathlib.Analysis.Real.Sqrt
import Mathlib.Analysis.SpecialFunctions.Pow.Real
import Mathlib.Data.Nat.Prime.Basic
import Mathlib.Tactic

/-!
# ClassiQuant Folder `25` — `G1`-Rigorous Class-Group `DLP`, BQF Uniqueness, LA Saturation, `CL` Splitting, & `PRP` Bypass (`25_ClassGroup_DLP.G1ClassGroupOnline`)

Strict epistemic isolation (**ZERO** import of `«24_ClassGroup_Heuristics»`, **ZERO** `HEURISTIC_*`
dependencies, **ZERO** `sorry`):

1. **Pure-Mathlib BQF Sub-`√|Δ|/2` Uniqueness & `L_{|Δ|}[1/2]` LA Saturation (Branch `50`):**
   - `bqf_sub_half_sqrt_disc_unique` (Lemma 1.1): for every positive-definite binary quadratic form
     `Q(x, y)` of discriminant `Δ = -X < 0`, at most one integer `x ∈ ℤ` satisfies `Q(x, 1) < √X / 2`.
   - `classGroup_la_saturation_variational` (Theorem 1): exact minimax curve
     `c(γ) = 1` (`0 ≤ γ ≤ 2`) and `c(γ) = γ / (2 √(γ - 1)) > 1` (`γ > 2`), proving sparse Block
     Wiedemann (`γ = 2`) saturates the `T_LA = 0` sieve floor `L_{|Δ|}[1/2, 1]`.

2. **Online Class-Group `DLP` Variational Floors (Branch `47`, pure Mathlib):**
   - Standard `α = 1 / 2` preprocessing at `c_S = 1 / 2` halves online `DLP` to `L[1/2, 1/2]`.
   - Heavy preprocessing `α ∈ (1 / 2, 2 / 3)` breaks `1 / 2` (`1 / 3 < 1 - α < 1 / 2`), and
     continuous early-abort ECM on `α ∈ [2 / 3, 1)` locks at `cClassGroupOnline = (2 / 3) ^ (1 / 3)`.

3. **Unconditional Discriminant-Norm Conservation & Non-Maximal `CL` Splitting (Branches `50` & `87`):**
   - Dedekind–Minkowski discriminant-tower conservation `|Δ_K|^d ≤ |Δ_L|`.
   - Cox's exact sequence (including prime-conductor trichotomy `q`, `q - 1`, `q + 1`) +
     Castagnos–Laguillaumie subgroup isomorphism (`AXIOM_clProjBitOps`, `AXIOM_clRamifiedKernelDlpBitOps`).

4. **`G1` Class-Number, Split-Prime Chebyshev, & Gauss Reduced-Form Bounds (Branches `47` & `50`):**
   - `g1_classgroup_analytic_and_reduced_form_bounds`: Littlewood class-number bounds, split-prime
     Chebyshev `θ_+(Δ, y)` asymptotics, and Gauss reduced-form injectivity & `a ≤ √(|Δ| / 3)`.

5. **100% Pure-Mathlib `PRP` Top-Shell `ECM` Bypass (Branch `106`, Lemma 1.2):**
   - `prp_top_shell_ecm_bypass`: `IsSmooth B_FB C ↔ ¬ Nat.Prime C` on `(B_FB, B₁ · B_FB]`.
-/

namespace Classiquant.ClassGroup.G1ClassGroupOnline

open Classiquant.Prelude
open Classiquant.ClassGroup.Axioms

/-! ### 1. Pure-Mathlib BQF Sub-`√|Δ|/2` Uniqueness & LA Saturation Curve (Branch `50`) -/

/-- **Branch `50`, Lemma 1.1 (One-Point Sub-`√|Δ|/2` Uniqueness for Binary Quadratic Forms):**
For any negative integer `Δ < 0`, any positive-definite binary quadratic form `Q : PosDefBQF Δ`,
and any two distinct integers `x₁ ≠ x₂`, at least one satisfies `Q(xᵢ, 1) ≥ √|Δ| / 2`. -/
theorem bqf_sub_half_sqrt_disc_unique
    {Δ : ℤ} (hΔ : Δ < 0) (Q : PosDefBQF Δ) {x₁ x₂ : ℤ} (hne : x₁ ≠ x₂) :
    Real.sqrt (Δ.natAbs : ℝ) / 2 ≤ (evalBQF Q x₁ 1 : ℝ) ∨
    Real.sqrt (Δ.natAbs : ℝ) / 2 ≤ (evalBQF Q x₂ 1 : ℝ) := by
  let X : ℝ := (Δ.natAbs : ℝ)
  have hΔ_abs_int : (Δ.natAbs : ℤ) = -Δ := Int.ofNat_natAbs_of_nonpos hΔ.le
  have hX_eq : X = -(Δ : ℝ) := by
    dsimp [X]
    have hcast : ((Δ.natAbs : ℤ) : ℝ) = ((-Δ : ℤ) : ℝ) := congrArg Int.cast hΔ_abs_int
    simpa using hcast
  have hX_nn : 0 ≤ X := by positivity
  have ha_pos : (0 : ℝ) < (Q.a : ℝ) := by exact_mod_cast Q.ha
  have hquad : ∀ x : ℤ,
      4 * (Q.a : ℝ) * (evalBQF Q x 1 : ℝ) =
        (2 * (Q.a : ℝ) * (x : ℝ) + (Q.b : ℝ)) ^ 2 + X := by
    intro x
    have hdisc_real : (Q.b : ℝ) ^ 2 - 4 * (Q.a : ℝ) * (Q.c : ℝ) = (Δ : ℝ) := by
      exact_mod_cast Q.hdisc
    have heval_real :
        (evalBQF Q x 1 : ℝ) = (Q.a : ℝ) * (x : ℝ) ^ 2 + (Q.b : ℝ) * (x : ℝ) + (Q.c : ℝ) := by
      unfold evalBQF
      push_cast
      ring
    rw [heval_real, hX_eq]
    linear_combination -hdisc_real
  have hdiff_ge1 : (1 : ℝ) ≤ |(x₁ : ℝ) - (x₂ : ℝ)| := by
    have h1 : (1 : ℤ) ≤ |x₁ - x₂| := Int.one_le_abs (sub_ne_zero.mpr hne)
    have h1' : (1 : ℝ) ≤ ((|x₁ - x₂| : ℤ) : ℝ) := by exact_mod_cast h1
    simpa [Int.cast_abs, Int.cast_sub] using h1'
  let u₁ : ℝ := 2 * (Q.a : ℝ) * (x₁ : ℝ) + (Q.b : ℝ)
  let u₂ : ℝ := 2 * (Q.a : ℝ) * (x₂ : ℝ) + (Q.b : ℝ)
  have hu_diff : 2 * (Q.a : ℝ) ≤ |u₁ - u₂| := by
    have heq : u₁ - u₂ = 2 * (Q.a : ℝ) * ((x₁ : ℝ) - (x₂ : ℝ)) := by dsimp [u₁, u₂]; ring
    rw [heq, abs_mul, abs_of_pos (by linarith)]
    nlinarith
  have htri : |u₁ - u₂| ≤ |u₁| + |u₂| := by
    simpa [sub_eq_add_neg] using abs_add_le u₁ (-u₂)
  have hbound_of_ge : ∀ (x : ℤ), (Q.a : ℝ) ≤ |2 * (Q.a : ℝ) * (x : ℝ) + (Q.b : ℝ)| →
      Real.sqrt X / 2 ≤ (evalBQF Q x 1 : ℝ) := by
    intro x hu
    have hu_sq : (Q.a : ℝ) ^ 2 ≤ (2 * (Q.a : ℝ) * (x : ℝ) + (Q.b : ℝ)) ^ 2 := by
      have hsq_abs : (Q.a : ℝ) ^ 2 ≤ |2 * (Q.a : ℝ) * (x : ℝ) + (Q.b : ℝ)| ^ 2 :=
        pow_le_pow_left₀ ha_pos.le hu 2
      rwa [sq_abs] at hsq_abs
    have hamgm : 2 * (Q.a : ℝ) * Real.sqrt X ≤ (Q.a : ℝ) ^ 2 + X := by
      have hsq : 0 ≤ ((Q.a : ℝ) - Real.sqrt X) ^ 2 := sq_nonneg _
      have hX_sq : Real.sqrt X ^ 2 = X := Real.sq_sqrt hX_nn
      nlinarith
    have h4a : 2 * (Q.a : ℝ) * Real.sqrt X ≤ 4 * (Q.a : ℝ) * (evalBQF Q x 1 : ℝ) := by
      rw [hquad x]
      linarith
    nlinarith
  by_cases h1 : (Q.a : ℝ) ≤ |u₁|
  · exact Or.inl (hbound_of_ge x₁ h1)
  · have h2 : (Q.a : ℝ) ≤ |u₂| := by linarith
    exact Or.inr (hbound_of_ge x₂ h2)

/-- **Branch `50`, Theorem 1(2) (`L_{|Δ|}[1/2, c(γ)]` Precomputation Exponent Curve):**
Minimax exponent `c(γ) = min_{c_S > 0} max(c_S + 1 / (4 c_S), γ c_S)` when linear algebra on
`t = L_{|Δ|}[1/2, c_S]` columns takes `t^γ` operations:
`c(γ) = 1` for `γ ≤ 2`, and `c(γ) = γ / (2 √(γ - 1))` for `γ > 2`. -/
noncomputable def cClassGroupLACurve (γ : ℝ) : ℝ :=
  if γ ≤ 2 then 1 else γ / (2 * Real.sqrt (γ - 1))

/-- **Branch `50`, Theorem 1 (Universal `c = 1` Sieve Floor & Linear-Algebra Saturation):**
1. For every `c_S > 0`, relation collection satisfies `1 ≤ c_S + 1 / (4 * c_S)` (attained at
   `c_S = 1 / 2`).
2. For all `γ ≤ 2` (including `γ = 0` zero-cost LA and `γ = 2` sparse Block Wiedemann),
   `cClassGroupLACurve γ = 1` and `1 ≤ max (c_S + 1 / (4 * c_S)) (γ * c_S)` for all `c_S > 0`
   (attained at `c_S = 1 / 2`).
3. For all `γ > 2`, `1 < cClassGroupLACurve γ`, `cClassGroupLACurve γ` is attained at
   `c_S* = 1 / (2 √(γ - 1))`, and `cClassGroupLACurve γ ≤ max (c_S + 1 / (4 * c_S)) (γ * c_S)`
   for all `c_S > 0`. -/
theorem classGroup_la_saturation_variational :
    (∀ c_S : ℝ, 0 < c_S → 1 ≤ c_S + 1 / (4 * c_S)) ∧
    cClassGroupLACurve 0 = 1 ∧
    cClassGroupLACurve 2 = 1 ∧
    (∀ γ : ℝ, γ ≤ 2 →
      cClassGroupLACurve γ = 1 ∧
      max ((1 : ℝ) / 2 + 1 / (4 * ((1 : ℝ) / 2))) (γ * ((1 : ℝ) / 2)) = 1 ∧
      (∀ c_S : ℝ, 0 < c_S → cClassGroupLACurve γ ≤ max (c_S + 1 / (4 * c_S)) (γ * c_S))) ∧
    (∀ γ : ℝ, 2 < γ →
      1 < cClassGroupLACurve γ ∧
      (∀ c_S : ℝ, 0 < c_S → cClassGroupLACurve γ ≤ max (c_S + 1 / (4 * c_S)) (γ * c_S))) := by
  have hsieve : ∀ c_S : ℝ, 0 < c_S → 1 ≤ c_S + 1 / (4 * c_S) := by
    intro c_S hcS
    have hsq : 0 ≤ (2 * c_S - 1) ^ 2 / (4 * c_S) := by positivity
    have hid : c_S + 1 / (4 * c_S) - 1 = (2 * c_S - 1) ^ 2 / (4 * c_S) := by
      field_simp [ne_of_gt hcS]
      ring
    linarith
  refine ⟨hsieve, ?_, ?_, ?_, ?_⟩
  · unfold cClassGroupLACurve; norm_num
  · unfold cClassGroupLACurve; norm_num
  · intro γ hγ
    have hc : cClassGroupLACurve γ = 1 := if_pos hγ
    refine ⟨hc, ?_, fun c_S hcS => ?_⟩
    · have hmax : max (1 : ℝ) (γ * ((1 : ℝ) / 2)) = 1 := max_eq_left (by linarith)
      norm_num
      linarith
    · rw [hc]
      exact le_trans (hsieve c_S hcS) (le_max_left _ _)
  · intro γ hγ
    have hc : cClassGroupLACurve γ = γ / (2 * Real.sqrt (γ - 1)) := if_neg (by linarith)
    have hγ1_pos : 0 < γ - 1 := by linarith
    have hsqrt_pos : 0 < Real.sqrt (γ - 1) := Real.sqrt_pos.mpr hγ1_pos
    have hsqrt_sq : Real.sqrt (γ - 1) ^ 2 = γ - 1 := Real.sq_sqrt hγ1_pos.le
    have hgt1 : 1 < cClassGroupLACurve γ := by
      rw [hc, one_lt_div (by positivity)]
      have hdiff : 0 < γ ^ 2 - (2 * Real.sqrt (γ - 1)) ^ 2 := by
        calc
          γ ^ 2 - (2 * Real.sqrt (γ - 1)) ^ 2 = γ ^ 2 - 4 * Real.sqrt (γ - 1) ^ 2 := by ring
          _ = γ ^ 2 - 4 * (γ - 1) := by rw [hsqrt_sq]
          _ = (γ - 2) ^ 2 := by ring
          _ > 0 := sq_pos_of_ne_zero (by linarith)
      nlinarith
    refine ⟨hgt1, fun c_S hcS => ?_⟩
    rw [hc]
    let c_star : ℝ := 1 / (2 * Real.sqrt (γ - 1))
    have hc_star_pos : 0 < c_star := by positivity
    have hc_star_lt_half : c_star < (1 : ℝ) / 2 := by
      dsimp [c_star]
      have hgt_sqrt : 1 < Real.sqrt (γ - 1) := by
        rw [Real.lt_sqrt (by norm_num)]
        linarith
      rw [div_lt_div_iff₀ (by positivity) (by norm_num)]
      linarith
    by_cases hle : c_star ≤ c_S
    · have h1 : γ / (2 * Real.sqrt (γ - 1)) ≤ γ * c_S := by
        have heq : γ / (2 * Real.sqrt (γ - 1)) = γ * c_star := by dsimp [c_star]; ring
        rw [heq]
        nlinarith
      exact le_trans h1 (le_max_right _ _)
    · push Not at hle
      have hbal : c_star + 1 / (4 * c_star) = γ / (2 * Real.sqrt (γ - 1)) := by
        dsimp [c_star]
        field_simp [ne_of_gt hsqrt_pos]
        nlinarith [hsqrt_sq]
      have hmono : c_star + 1 / (4 * c_star) < c_S + 1 / (4 * c_S) := by
        have hid :
            (c_S + 1 / (4 * c_S)) - (c_star + 1 / (4 * c_star)) =
              (c_star - c_S) * (1 - 4 * c_S * c_star) / (4 * c_S * c_star) := by
          field_simp [ne_of_gt hcS, ne_of_gt hc_star_pos]
          ring
        have hprod_lt1 : 4 * c_S * c_star < 1 := by nlinarith
        have hpos_num : 0 < (c_star - c_S) * (1 - 4 * c_S * c_star) :=
          mul_pos (by linarith) (by linarith)
        have hpos_frac : 0 < (c_star - c_S) * (1 - 4 * c_S * c_star) / (4 * c_S * c_star) :=
          div_pos hpos_num (by positivity)
        linarith
      exact le_trans (by linarith) (le_max_left _ _)

/-! ### 2. Online Class-Group `DLP` Precomputation & Variational Constants (Branch `47`) -/

/-- `L_{|Δ|}[1/2, ·]` precomputation constant `max 1 (c_S + 1 / (4 * c_S))`. -/
noncomputable def classGroupPrecompConst (c_S : ℝ) : ℝ :=
  max 1 (c_S + 1 / (4 * c_S))

/-- `L_{|Δ|}[1/2, ·]` online `DLP` constant `1 / (4 * c_S)`. -/
noncomputable def classGroupOnlineConst (c_S : ℝ) : ℝ :=
  1 / (4 * c_S)

/-- Continuous early-abort ECM online class-group `DLP` constant `c* := (2 / 3) ^ (1 / 3) ≈ 0.87358`. -/
noncomputable def cClassGroupOnline : ℝ :=
  Classiquant.DLPFloors.OnlineDLPFloors.cOnlinePairing

theorem standard_precomp_halves_online :
    classGroupPrecompConst ((1 : ℝ) / 2) = 1 ∧
      classGroupOnlineConst ((1 : ℝ) / 2) = (1 : ℝ) / 2 := by
  unfold classGroupPrecompConst classGroupOnlineConst
  norm_num

theorem triangular_precomp_beats_naive {c_S : ℝ} (hc : (1 : ℝ) / 2 < c_S) :
    c_S + 1 / (4 * c_S) < 2 * c_S := by
  have hpos : 0 < 4 * c_S := by linarith
  have hdiv : 1 / (4 * c_S) < c_S :=
    (div_lt_iff₀ hpos).mpr (by nlinarith [sq_nonneg (c_S - (1 : ℝ) / 2)])
  linarith

theorem heavy_precomp_breaks_half (α : ℝ) (h1 : (1 : ℝ) / 2 < α) (h2 : α < (2 : ℝ) / 3) :
    (1 : ℝ) / 3 < 1 - α ∧ 1 - α < (1 : ℝ) / 2 :=
  ⟨by linarith, by linarith⟩

theorem cClassGroupOnline_cube : cClassGroupOnline ^ 3 = (2 : ℝ) / 3 :=
  Classiquant.DLPFloors.OnlineDLPFloors.cOnlinePairing_cube

theorem cClassGroupOnline_bounds :
    (87 : ℝ) / 100 < cClassGroupOnline ∧ cClassGroupOnline < (88 : ℝ) / 100 :=
  Classiquant.DLPFloors.OnlineDLPFloors.cOnlinePairing_bounds

theorem cClassGroupOnline_variational_ge {x : ℝ} (hx : 0 < x) :
    cClassGroupOnline ≤ (2 : ℝ) / 3 * x + 2 / (9 * x ^ 2) :=
  Classiquant.DLPFloors.OnlineDLPFloors.cOnlinePairing_variational_ge hx

theorem stage1_wall (α₁ : ℝ) : (1 : ℝ) / 3 ≤ max (1 - α₁) (α₁ / 2) :=
  Classiquant.DLPFloors.OnlineDLPFloors.stage1_ecm_exponent_floor α₁

/-! ### 3. Discriminant-Tower Conservation, Cox Trichotomy, & Non-Maximal `CL` Splitting (Branches `50` & `87`) -/

/-- **Unconditional Discriminant-Tower Conservation (Branch `87`):**
`|Δ_K|^d ≤ |Δ_L|` across all degree-`d` extensions `L / ℚ(√Δ_K)`. -/
theorem discriminant_tower_conservation
    (Δ_K : ℤ) (d : ℕ) (L : AXIOM_ExtensionOf Δ_K d)
    (hfund : IsFundamentalNegDiscriminant Δ_K)
    (hd : 1 ≤ d) :
    Δ_K.natAbs ^ d ≤ AXIOM_towerAbsDisc L := by
  have ⟨hrel, heq⟩ := AXIOM_dedekind_minkowski_discriminant_tower Δ_K d L hfund hd
  rw [heq]
  calc
    Δ_K.natAbs ^ d = Δ_K.natAbs ^ d * 1 := (Nat.mul_one _).symm
    _ ≤ Δ_K.natAbs ^ d * AXIOM_towerRelDiscNorm L := Nat.mul_le_mul_left _ hrel

/-- Real root-discriminant form of `discriminant_tower_conservation`:
`|Δ_K| ≤ |Δ_L| ^ (1 / d)`. -/
theorem root_discriminant_lock
    (Δ_K : ℤ) (d : ℕ) (L : AXIOM_ExtensionOf Δ_K d)
    (hfund : IsFundamentalNegDiscriminant Δ_K)
    (hd : 1 ≤ d) :
    (Δ_K.natAbs : ℝ) ≤ (AXIOM_towerAbsDisc L : ℝ) ^ ((1 : ℝ) / (d : ℝ)) := by
  have hcons : Δ_K.natAbs ^ d ≤ AXIOM_towerAbsDisc L :=
    discriminant_tower_conservation Δ_K d L hfund hd
  have hreal : (Δ_K.natAbs : ℝ) ^ d ≤ (AXIOM_towerAbsDisc L : ℝ) := by exact_mod_cast hcons
  have hd_pos : (0 : ℝ) < (d : ℝ) := by
    exact_mod_cast Nat.lt_of_lt_of_le Nat.zero_lt_one hd
  have hrpow :
      ((Δ_K.natAbs : ℝ) ^ d) ^ ((1 : ℝ) / (d : ℝ)) ≤
        (AXIOM_towerAbsDisc L : ℝ) ^ ((1 : ℝ) / (d : ℝ)) :=
    Real.rpow_le_rpow (by positivity) hreal (by positivity)
  have hlhs : ((Δ_K.natAbs : ℝ) ^ d) ^ ((1 : ℝ) / (d : ℝ)) = (Δ_K.natAbs : ℝ) := by
    rw [← Real.rpow_natCast, ← Real.rpow_mul (Nat.cast_nonneg _)]
    have hmul : (d : ℝ) * ((1 : ℝ) / (d : ℝ)) = 1 := mul_one_div_cancel (ne_of_gt hd_pos)
    rw [hmul, Real.rpow_one]
  linarith

/-- **Cox Prime-Conductor Kernel Trichotomy (`q`, `q - 1`, `q + 1`):**
For any fundamental negative discriminant `Δ_K < -4` and odd prime `q`:
`h(q² Δ_K) = |𝒦_q| * h(Δ_K)` with `|𝒦_q| = q` (ramified), `q - 1` (split), or `q + 1` (inert). -/
theorem cox_prime_conductor_trichotomy
    (Δ_K : ℤ) (q : ℕ)
    (hfund : IsFundamentalNegDiscriminant Δ_K) (hlt4 : Δ_K < -4)
    (hq : Nat.Prime q) (hodd : q % 2 = 1) :
    discClassNumber ((q : ℤ) ^ 2 * Δ_K) =
      Fintype.card (AXIOM_ConductorKernel Δ_K q) * discClassNumber Δ_K ∧
    ((q : ℤ) ∣ Δ_K → Fintype.card (AXIOM_ConductorKernel Δ_K q) = q) ∧
    (AXIOM_isSplitPrime Δ_K q → Fintype.card (AXIOM_ConductorKernel Δ_K q) = q - 1) ∧
    (¬ ((q : ℤ) ∣ Δ_K) → ¬ AXIOM_isSplitPrime Δ_K q →
      Fintype.card (AXIOM_ConductorKernel Δ_K q) = q + 1) := by
  have hcox := AXIOM_cox_nonmaximal_order_exact_sequence Δ_K q hfund hlt4 hq.one_lt.le
  obtain ⟨hram, hspl, hinert⟩ := hcox.2.2.2.2.2.2 hq hodd
  exact ⟨hcox.2.2.2.2.2.1, hram, hspl, hinert⟩

/-- **Unconditional Non-Maximal `CL` Subgroup Splitting (Branches `50` & `87`):**
Combines Cox's non-maximal exact sequence and Castagnos–Laguillaumie's subgroup isomorphism
with explicit bit-operation cost bounds on `AXIOM_clProjBitOps` and `AXIOM_clRamifiedKernelDlpBitOps`. -/
theorem nonmaximal_cl_subgroup_splitting :
    ∃ C : ℝ, 0 < C ∧
      ∀ (Δ_K : ℤ) (q : ℕ),
        IsFundamentalNegDiscriminant Δ_K →
        Δ_K < -4 →
        Nat.Prime q →
        q % 2 = 1 →
        (q : ℤ) ∣ Δ_K →
        Nat.Coprime q (discClassNumber Δ_K) →
        discClassNumber ((q : ℤ) ^ 2 * Δ_K) = q * discClassNumber Δ_K ∧
        (∀ y : AXIOM_DiscClassGroup Δ_K,
          ∃! g : AXIOM_DiscClassGroup ((q : ℤ) ^ 2 * Δ_K),
            (∃ x : AXIOM_DiscClassGroup ((q : ℤ) ^ 2 * Δ_K), x ^ q = g) ∧
            AXIOM_nonmaxProj Δ_K q g = y) ∧
        (0 ≤ AXIOM_clProjBitOps Δ_K q ∧
          AXIOM_clProjBitOps Δ_K q ≤
            C * (Real.logb 2 (((((q : ℤ) ^ 2 * Δ_K).natAbs : ℝ)) + 2)) ^ 2) ∧
        (0 ≤ AXIOM_clRamifiedKernelDlpBitOps Δ_K q ∧
          AXIOM_clRamifiedKernelDlpBitOps Δ_K q ≤
            C * (Real.logb 2 ((q : ℝ) + 2)) ^ 2) := by
  obtain ⟨C, hCpos, hCL⟩ := AXIOM_castagnos_laguillaumie_subgroup_iso
  refine ⟨C, hCpos, ?_⟩
  intro Δ_K q hfund hlt4 hq hodd hdvd hcop
  obtain ⟨hcard, hram, _, _⟩ := cox_prime_conductor_trichotomy Δ_K q hfund hlt4 hq hodd
  have hcl := hCL Δ_K q hfund hlt4 hq hodd hdvd hcop
  refine ⟨?_, hcl.2.1, hcl.1, hcl.2.2⟩
  rw [hcard, hram hdvd]

/-! ### 4. `G1` Class-Number, Split-Prime Chebyshev, & Gauss Reduced-Form Synthesis -/

/-- **`G1` Analytic Class-Group & Gauss Reduced-Form Bounds (`g1_classgroup_analytic_and_reduced_form_bounds`):**
Synthesizes Gauss's reduced-form injectivity and `a ≤ √(|Δ| / 3)` norm bound
(`AXIOM_gauss_reduced_form_bound`), Littlewood's `G1` class-number enclosure
(`AXIOM_g1_littlewood_class_number_bounds`), and `G1` split-prime Chebyshev equidistribution
(`AXIOM_g1_split_prime_chebyshev`), with zero heuristics. -/
theorem g1_classgroup_analytic_and_reduced_form_bounds :
    (∀ Δ : ℤ, IsNegDiscriminant Δ →
      Function.Injective (AXIOM_reducedFormRep Δ) ∧
      ∀ g : AXIOM_DiscClassGroup Δ,
        IsReducedBQF (AXIOM_reducedFormRep Δ g) ∧
        ((AXIOM_reducedFormRep Δ g).a : ℝ) ≤ Real.sqrt ((Δ.natAbs : ℝ) / 3)) ∧
    (∃ (c₁ c₂ C : ℝ) (X₀ : ℕ),
      0 < c₁ ∧ 0 < c₂ ∧ 0 < C ∧ 16 ≤ X₀ ∧
      (∀ Δ : ℤ, IsNegDiscriminant Δ → X₀ ≤ Δ.natAbs →
        c₁ * Real.sqrt (Δ.natAbs : ℝ) / Real.log (Real.log (Δ.natAbs : ℝ)) ≤
          (discClassNumber Δ : ℝ) ∧
        (discClassNumber Δ : ℝ) ≤
          c₂ * Real.sqrt (Δ.natAbs : ℝ) * (Real.log (Real.log (Δ.natAbs : ℝ))) ^ 2) ∧
      (∀ (Δ : ℤ) (y : ℕ), IsNegDiscriminant Δ → 2 ≤ y →
        |splitPrimeTheta Δ y - (y : ℝ) / 2| ≤
          C * Real.sqrt (y : ℝ) * (Real.log ((y : ℝ) * (Δ.natAbs : ℝ))) ^ 2)) := by
  obtain ⟨c₁, c₂, X₀, hc₁, hc₂, hX₀, hlit⟩ := AXIOM_g1_littlewood_class_number_bounds
  obtain ⟨C, hC, hcheb⟩ := AXIOM_g1_split_prime_chebyshev
  exact ⟨AXIOM_gauss_reduced_form_bound, ⟨c₁, c₂, C, X₀, hc₁, hc₂, hC, hX₀, hlit, hcheb⟩⟩

/-! ### 5. 100% Pure-Mathlib `PRP` Top-Shell `ECM` Bypass (Branch `106`, Lemma 1.2) -/

/-- **100% Pure-Mathlib `PRP` Top-Shell `ECM` Bypass (Branch `106`, Lemma 1.2 — ZERO `AXIOM_*`):**
If a cofactor `C > 1` satisfies `B_FB < C ≤ B₁ * B_FB` and has no prime divisor `≤ B₁`, then `C`
is `B_FB`-smooth if and only if `C` is composite (`¬ Nat.Prime C`). -/
theorem prp_top_shell_ecm_bypass (B₁ B_FB C : ℕ)
    (hC1 : 1 < C)
    (hB_FB_lt : B_FB < C)
    (hC_le : C ≤ B₁ * B_FB)
    (hno_small : ∀ p : ℕ, Nat.Prime p → p ∣ C → B₁ < p) :
    IsSmooth B_FB C ↔ ¬ Nat.Prime C := by
  constructor
  · intro hsmooth hprime
    have hle : C ≤ B_FB := hsmooth.2 C hprime (dvd_refl C)
    omega
  · intro hnotprime
    refine ⟨by omega, ?_⟩
    intro p hp hpC
    obtain ⟨q, hq⟩ := hpC
    have hq_ne_zero : q ≠ 0 := by
      intro h0
      rw [h0, mul_zero] at hq
      omega
    have hq_ne_one : q ≠ 1 := by
      intro h1
      rw [h1, mul_one] at hq
      exact hnotprime (hq ▸ hp)
    have hr_prime : Nat.Prime q.minFac := Nat.minFac_prime hq_ne_one
    have hr_dvd_q : q.minFac ∣ q := Nat.minFac_dvd q
    have hr_dvd_C : q.minFac ∣ C := by
      rw [hq]
      exact dvd_mul_of_dvd_right hr_dvd_q p
    have hB1_lt_r : B₁ < q.minFac := hno_small q.minFac hr_prime hr_dvd_C
    have hr_le_q : q.minFac ≤ q := Nat.le_of_dvd (Nat.pos_of_ne_zero hq_ne_zero) hr_dvd_q
    have hB1_lt_q : B₁ < q := lt_of_lt_of_le hB1_lt_r hr_le_q
    have hp_mul_lt : p * B₁ < B_FB * B₁ := by
      calc
        p * B₁ < p * q := Nat.mul_lt_mul_of_pos_left hB1_lt_q hp.pos
        _ = C := hq.symm
        _ ≤ B₁ * B_FB := hC_le
        _ = B_FB * B₁ := Nat.mul_comm B₁ B_FB
    exact le_of_lt (Nat.lt_of_mul_lt_mul_right hp_mul_lt)

/-! ### 6. Master Packaging Theorem -/

/-- **Unconditional Class-Group Structural, Saturation, Conservation, & `PRP` Top-Shell Master
Theorem (Branches `47`, `50`, `87`, & `106` — ZERO `G1`, ZERO `HEURISTIC_*` dependency).** -/
theorem classgroup_dlp_structural_and_conservation_master :
    (∀ (Δ : ℤ) (Q : PosDefBQF Δ) (x₁ x₂ : ℤ),
      Δ < 0 → x₁ ≠ x₂ →
      Real.sqrt (Δ.natAbs : ℝ) / 2 ≤ (evalBQF Q x₁ 1 : ℝ) ∨
      Real.sqrt (Δ.natAbs : ℝ) / 2 ≤ (evalBQF Q x₂ 1 : ℝ)) ∧
    ((∀ γ : ℝ, γ ≤ 2 →
        cClassGroupLACurve γ = 1 ∧
        (∀ c_S : ℝ, 0 < c_S → cClassGroupLACurve γ ≤ max (c_S + 1 / (4 * c_S)) (γ * c_S))) ∧
      (∀ γ : ℝ, 2 < γ →
        1 < cClassGroupLACurve γ ∧
        (∀ c_S : ℝ, 0 < c_S → cClassGroupLACurve γ ≤ max (c_S + 1 / (4 * c_S)) (γ * c_S)))) ∧
    (classGroupPrecompConst ((1 : ℝ) / 2) = 1 ∧
      classGroupOnlineConst ((1 : ℝ) / 2) = (1 : ℝ) / 2) ∧
    (∀ α : ℝ, (1 : ℝ) / 2 < α → α < (2 : ℝ) / 3 →
      (1 : ℝ) / 3 < 1 - α ∧ 1 - α < (1 : ℝ) / 2) ∧
    (cClassGroupOnline ^ 3 = (2 : ℝ) / 3 ∧
      ((87 : ℝ) / 100 < cClassGroupOnline ∧
        cClassGroupOnline < (88 : ℝ) / 100) ∧
      (∀ x : ℝ, 0 < x →
        cClassGroupOnline ≤ (2 : ℝ) / 3 * x + 2 / (9 * x ^ 2)) ∧
      (∀ α₁ : ℝ, (1 : ℝ) / 3 ≤ max (1 - α₁) (α₁ / 2))) ∧
    (∀ (Δ_K : ℤ) (d : ℕ) (L : AXIOM_ExtensionOf Δ_K d),
      IsFundamentalNegDiscriminant Δ_K → 1 ≤ d →
      Δ_K.natAbs ^ d ≤ AXIOM_towerAbsDisc L) ∧
    (∃ C : ℝ, 0 < C ∧
      ∀ (Δ_K : ℤ) (q : ℕ),
        IsFundamentalNegDiscriminant Δ_K →
        Δ_K < -4 →
        Nat.Prime q →
        q % 2 = 1 →
        (q : ℤ) ∣ Δ_K →
        Nat.Coprime q (discClassNumber Δ_K) →
        discClassNumber ((q : ℤ) ^ 2 * Δ_K) = q * discClassNumber Δ_K ∧
        (∀ y : AXIOM_DiscClassGroup Δ_K,
          ∃! g : AXIOM_DiscClassGroup ((q : ℤ) ^ 2 * Δ_K),
            (∃ x : AXIOM_DiscClassGroup ((q : ℤ) ^ 2 * Δ_K), x ^ q = g) ∧
            AXIOM_nonmaxProj Δ_K q g = y) ∧
        (0 ≤ AXIOM_clProjBitOps Δ_K q ∧
          AXIOM_clProjBitOps Δ_K q ≤
            C * (Real.logb 2 (((((q : ℤ) ^ 2 * Δ_K).natAbs : ℝ)) + 2)) ^ 2) ∧
        (0 ≤ AXIOM_clRamifiedKernelDlpBitOps Δ_K q ∧
          AXIOM_clRamifiedKernelDlpBitOps Δ_K q ≤
            C * (Real.logb 2 ((q : ℝ) + 2)) ^ 2)) ∧
    (∀ (B₁ B_FB C : ℕ),
      1 < C → B_FB < C → C ≤ B₁ * B_FB →
      (∀ p : ℕ, Nat.Prime p → p ∣ C → B₁ < p) →
      (IsSmooth B_FB C ↔ ¬ Nat.Prime C)) := by
  obtain ⟨_, _, _, hle2, hgt2⟩ := classGroup_la_saturation_variational
  refine ⟨fun Δ Q x₁ x₂ hΔ hne => bqf_sub_half_sqrt_disc_unique hΔ Q hne,
    ⟨fun γ hγ => ⟨(hle2 γ hγ).1, (hle2 γ hγ).2.2⟩, hgt2⟩,
    standard_precomp_halves_online,
    heavy_precomp_breaks_half,
    ⟨cClassGroupOnline_cube, cClassGroupOnline_bounds,
      fun _ hx => cClassGroupOnline_variational_ge hx, stage1_wall⟩,
    discriminant_tower_conservation,
    nonmaximal_cl_subgroup_splitting,
    prp_top_shell_ecm_bypass⟩

end Classiquant.ClassGroup.G1ClassGroupOnline
