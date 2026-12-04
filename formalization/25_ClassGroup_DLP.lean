import «25_ClassGroup_DLP».G1ClassGroupOnline
import «25_ClassGroup_DLP».CLAndVDFFloors

/-!
# ClassiQuant Folder `25` — Class-Group `DLP`, `CL-2048`, `VDF-2048`, & Branch `106` `PRP` Top-Shell Bypass (`25_ClassGroup_DLP`)

Root module for Folder `25` (Branches `47`, `50`, `57`, `87`, & `106`), cleanly separating
three epistemic tiers so `#print axioms` isolates every guarantee:

1. **`classgroup_dlp_structural_and_conservation_unconditional`** (ZERO `G1`, ZERO `HEURISTIC_*`):
   - One-point sub-`√|Δ|/2` uniqueness for binary quadratic forms (`bqf_sub_half_sqrt_disc_unique`)
     and universal `L_{|Δ|}[1/2, c(γ)]` linear-algebra saturation curve (`c(γ) = 1` for `γ ≤ 2`).
   - Online class-group `DLP` variational floors (`c* = (2/3)^(1/3)`, `1/3` Stage-1 wall).
   - Dedekind–Minkowski discriminant-norm conservation (`|Δ_K|^d ≤ |Δ_L|`) and Cox /
     Castagnos–Laguillaumie non-maximal `CL` subgroup splitting (`AXIOM_clProjBitOps`,
     `AXIOM_clRamifiedKernelDlpBitOps`).
   - Pure-Mathlib `PRP` top-shell `ECM` bypass (`IsSmooth B_FB C ↔ ¬ Nat.Prime C`).
2. **`g1_classgroup_analytic_bounds`** (`G1` + Gauss reduced forms, ZERO `HEURISTIC_*`):
   - Gauss reduced-form injectivity & `a ≤ √(|Δ| / 3)`, Littlewood `G1` class-number bounds, and
     `G1` split-prime Chebyshev equidistribution.
3. **`cl2048_and_vdf2048_floors_heuristic`** (`HEURISTIC_*` from `24_ClassGroup_Heuristics`):
   - `cl2048_nq512_total ≤ 2^89` and `vdf2048_maximal_total ≤ 2^(1325/10)`.
-/

namespace Classiquant.ClassGroup

open Classiquant.Prelude
open Classiquant.ClassGroup.Axioms

/-- Concrete `CL-2048` (`n_q = 512`, `n_K = 1024`) total bit-operation cost evaluated at
`HEURISTIC_cl2048_nq512_concrete_floor`. -/
noncomputable abbrev cl2048_nq512_total : ℝ :=
  CLAndVDFFloors.cl2048_nq512_total

/-- Concrete `VDF-2048` (maximal fundamental `Δ_K`, `n_K = 2048`) total bit-operation cost
evaluated at `HEURISTIC_vdf2048_maximal_concrete_floor`. -/
noncomputable abbrev vdf2048_maximal_total : ℝ :=
  CLAndVDFFloors.vdf2048_maximal_total

/-- **Unconditional Class-Group `DLP` Structural, Saturation, Conservation, & `PRP` Master Theorem**
(ZERO `G1`, ZERO `HEURISTIC_*`). -/
theorem classgroup_dlp_structural_and_conservation_unconditional :
    (∀ (Δ : ℤ) (Q : PosDefBQF Δ) (x₁ x₂ : ℤ),
      Δ < 0 → x₁ ≠ x₂ →
      Real.sqrt (Δ.natAbs : ℝ) / 2 ≤ (evalBQF Q x₁ 1 : ℝ) ∨
      Real.sqrt (Δ.natAbs : ℝ) / 2 ≤ (evalBQF Q x₂ 1 : ℝ)) ∧
    ((∀ γ : ℝ, γ ≤ 2 →
        G1ClassGroupOnline.cClassGroupLACurve γ = 1 ∧
        (∀ c_S : ℝ, 0 < c_S →
          G1ClassGroupOnline.cClassGroupLACurve γ ≤ max (c_S + 1 / (4 * c_S)) (γ * c_S))) ∧
      (∀ γ : ℝ, 2 < γ →
        1 < G1ClassGroupOnline.cClassGroupLACurve γ ∧
        (∀ c_S : ℝ, 0 < c_S →
          G1ClassGroupOnline.cClassGroupLACurve γ ≤ max (c_S + 1 / (4 * c_S)) (γ * c_S)))) ∧
    (G1ClassGroupOnline.classGroupPrecompConst ((1 : ℝ) / 2) = 1 ∧
      G1ClassGroupOnline.classGroupOnlineConst ((1 : ℝ) / 2) = (1 : ℝ) / 2) ∧
    (∀ α : ℝ, (1 : ℝ) / 2 < α → α < (2 : ℝ) / 3 →
      (1 : ℝ) / 3 < 1 - α ∧ 1 - α < (1 : ℝ) / 2) ∧
    (G1ClassGroupOnline.cClassGroupOnline ^ 3 = (2 : ℝ) / 3 ∧
      ((87 : ℝ) / 100 < G1ClassGroupOnline.cClassGroupOnline ∧
        G1ClassGroupOnline.cClassGroupOnline < (88 : ℝ) / 100) ∧
      (∀ x : ℝ, 0 < x →
        G1ClassGroupOnline.cClassGroupOnline ≤ (2 : ℝ) / 3 * x + 2 / (9 * x ^ 2)) ∧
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
      (IsSmooth B_FB C ↔ ¬ Nat.Prime C)) :=
  G1ClassGroupOnline.classgroup_dlp_structural_and_conservation_master

/-- **`G1` Class-Number, Split-Prime Chebyshev, & Gauss Reduced-Form Synthesis**
(`G1` + Gauss reduced forms, ZERO `HEURISTIC_*`). -/
theorem g1_classgroup_analytic_bounds :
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
          C * Real.sqrt (y : ℝ) * (Real.log ((y : ℝ) * (Δ.natAbs : ℝ))) ^ 2)) :=
  G1ClassGroupOnline.g1_classgroup_analytic_and_reduced_form_bounds

/-- **Concrete Heuristic `CL-2048` & `VDF-2048` Bit-Operation Floors (Branches `50` & `57`).** -/
theorem cl2048_and_vdf2048_floors_heuristic :
    cl2048_nq512_total ≤ (2 : ℝ) ^ (89 : ℝ) ∧
    vdf2048_maximal_total ≤ (2 : ℝ) ^ ((1325 : ℝ) / 10) :=
  CLAndVDFFloors.cl2048_and_vdf2048_floors_heuristic

end Classiquant.ClassGroup
