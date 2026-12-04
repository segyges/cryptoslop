import Mathlib.Data.Nat.Prime.Basic
import Mathlib.Data.Nat.Squarefree
import Mathlib.Data.Fintype.Card
import Mathlib.Data.Finset.Range
import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Analysis.Real.Sqrt
import Mathlib.Analysis.SpecialFunctions.Log.Basic
import Mathlib.Analysis.SpecialFunctions.Log.Base
import Mathlib.Analysis.SpecialFunctions.Pow.Real

/-!
# ClassiQuant Folder `23` — Verified Literature Axioms for Class-Group `DLP`, `CL`, & `VDF` (`23_ClassGroup_Axioms`)

**Folder `23` Discipline (`*_Axioms` layer — see `formalization/ROADMAP.md`):**
- Zero proofs (`theorem`, `lemma`, `example`, or `by` blocks).
- Zero `HEURISTIC_*` declarations (all unproven `SIQS-M16` / `3LP` / `SGE` / `Wiedemann-Dixon`
  models are strictly segregated into `24_ClassGroup_Heuristics.lean`).
- Every `axiom` in this file is prefixed `AXIOM_`, cites a published source (with `G1`
  explicitly named where Dirichlet GRH is used), uses explicit uninterpreted cost functions
  (zero vacuous `∃ T`), and has **100% utilization** in `25_ClassGroup_DLP`.

## Contents (Consumed by Folder `25`: `25_ClassGroup_DLP`)
1. **Gauss (1801) & Cox (1989):** Negative discriminants, positive-definite binary quadratic forms,
   reduced-form uniqueness (`a ≤ √(|Δ|/3)`), and ideal class groups `Cl(Δ)`.
2. **Littlewood (1928) & Davenport (2000) under `G1` (Dirichlet GRH):**
   Class-number bounds `c₁ √|Δ| / ln ln |Δ| ≤ h(Δ) ≤ c₂ √|Δ| (ln ln |Δ|)²` and split-prime
   Chebyshev asymptotics `|θ_+(Δ, y) - y / 2| ≤ C √y ln²(y |Δ|)`.
3. **Cox (1989, Theorem 7.24) & Castagnos–Laguillaumie (2015, CT-RSA):**
   Non-maximal order exact sequence `1 → 𝒦_f → Cl(f² Δ_K) → Cl(Δ_K) → 1`, prime-conductor kernel
   cardinalities (`q`, `q - 1`, `q + 1`), `CL` subgroup isomorphism `Cl(q² Δ_K)^q ≅ Cl(Δ_K)`,
   and explicit projection / ramified-kernel `DLP` cost functions (`AXIOM_clProjBitOps`,
   `AXIOM_clRamifiedKernelDlpBitOps`).
4. **Dedekind (1882), Minkowski (1891), & Neukirch (1999, Ch. III, Cor. 2.10):**
   Relative discriminant tower formula `|Δ_L| = |Δ_K|^{[L:K]} · N_{K/ℚ}(𝔇_{L/K})`.
-/

namespace Classiquant.ClassGroup.Axioms

/-! ### 1. Negative Discriminants, Binary Quadratic Forms, & Class Groups (Gauss 1801) -/

/-- A negative integer `Δ < 0` is a quadratic discriminant iff `Δ ≡ 0` or `1 (mod 4)`. -/
def IsNegDiscriminant (Δ : ℤ) : Prop :=
  Δ < 0 ∧ (Δ % 4 = 0 ∨ Δ % 4 = 1)

/-- A negative integer `Δ < 0` is a fundamental discriminant iff either `Δ ≡ 1 (mod 4)` and `|Δ|`
is squarefree, or `Δ ≡ 0 (mod 4)` with `Δ / 4 ≡ 2` or `3 (mod 4)` and `|Δ / 4|` squarefree. -/
def IsFundamentalNegDiscriminant (Δ : ℤ) : Prop :=
  Δ < 0 ∧
    ((Δ % 4 = 1 ∧ Squarefree Δ.natAbs) ∨
     (Δ % 4 = 0 ∧ ((Δ / 4) % 4 = 2 ∨ (Δ / 4) % 4 = 3) ∧ Squarefree (Δ / 4).natAbs))

/-- A positive-definite binary quadratic form `Q(x, y) = a x² + b x y + c y²` of discriminant
`b² - 4 a c = Δ`. -/
structure PosDefBQF (Δ : ℤ) where
  a : ℤ
  b : ℤ
  c : ℤ
  ha : 0 < a
  hdisc : b ^ 2 - 4 * a * c = Δ

/-- Evaluation of a positive-definite binary quadratic form `Q` at integer coordinates `(x, y)`. -/
def evalBQF {Δ : ℤ} (Q : PosDefBQF Δ) (x y : ℤ) : ℤ :=
  Q.a * x ^ 2 + Q.b * x * y + Q.c * y ^ 2

/-- A positive-definite binary quadratic form `(a, b, c)` is reduced iff `|b| ≤ a ≤ c` and
`b ≥ 0` whenever `|b| = a` or `a = c`. -/
def IsReducedBQF {Δ : ℤ} (Q : PosDefBQF Δ) : Prop :=
  |Q.b| ≤ Q.a ∧ Q.a ≤ Q.c ∧ (|Q.b| = Q.a ∨ Q.a = Q.c → 0 ≤ Q.b)

/-- **Gauss (1801), §§234–261; Cox (1989), §7**: The ideal class group `Cl(Δ)` of primitive
positive-definite binary quadratic forms of arbitrary negative discriminant `Δ < 0`. -/
axiom AXIOM_DiscClassGroup (Δ : ℤ) : Type

/-- `Cl(Δ)` is a commutative group under Gauss composition. -/
axiom AXIOM_discClassGroup_commGroup (Δ : ℤ) : CommGroup (AXIOM_DiscClassGroup Δ)
attribute [instance] AXIOM_discClassGroup_commGroup

/-- `Cl(Δ)` is a finite group (`h(Δ) = |Cl(Δ)| < ∞`). -/
axiom AXIOM_discClassGroup_fintype (Δ : ℤ) : Fintype (AXIOM_DiscClassGroup Δ)
attribute [instance] AXIOM_discClassGroup_fintype

/-- The class number `h(Δ) := |Cl(Δ)|` of the quadratic order of discriminant `Δ`. -/
noncomputable def discClassNumber (Δ : ℤ) : ℕ :=
  Fintype.card (AXIOM_DiscClassGroup Δ)

/-- The canonical reduced positive-definite binary quadratic form representing a class in `Cl(Δ)`. -/
axiom AXIOM_reducedFormRep (Δ : ℤ) : AXIOM_DiscClassGroup Δ → PosDefBQF Δ

/-- **Gauss (1801), §§171–174; Cox (1989), Theorem 2.8; Cohen (1993), Theorem 5.3.5**
(*Disquisitiones Arithmeticae*, 1801; *Primes of the Form x² + n y²*, Wiley, 1989;
*A Course in Computational Algebraic Number Theory*, Springer GTM 138, 1993).

For every negative discriminant `Δ < 0`, `AXIOM_reducedFormRep Δ` is injective and maps every
class in `Cl(Δ)` to a reduced form `(a, b, c)` satisfying `a ≤ √(|Δ| / 3)`. -/
axiom AXIOM_gauss_reduced_form_bound :
  ∀ Δ : ℤ,
    IsNegDiscriminant Δ →
    Function.Injective (AXIOM_reducedFormRep Δ) ∧
    ∀ g : AXIOM_DiscClassGroup Δ,
      IsReducedBQF (AXIOM_reducedFormRep Δ g) ∧
      ((AXIOM_reducedFormRep Δ g).a : ℝ) ≤ Real.sqrt ((Δ.natAbs : ℝ) / 3)

/-! ### 2. `G1` Analytic Bounds: Littlewood Class Number & Split-Prime Chebyshev -/

/-- **Littlewood (1928), Theorems 1–2 + `G1` (Dirichlet GRH)**
(*On the class-number of the corpus P(√-k)*, Proc. London Math. Soc. (2) 27 (1928), pp. 358–372).

Conditional on `G1` (`Dirichlet GRH`), there exist absolute constants `c₁, c₂ > 0` and
`X₀ ≥ 16` such that for every negative discriminant `Δ < 0` with `|Δ| ≥ X₀`,
`c₁ * √|Δ| / ln(ln |Δ|) ≤ h(Δ) ≤ c₂ * √|Δ| * (ln(ln |Δ|))²`. -/
axiom AXIOM_g1_littlewood_class_number_bounds :
  ∃ (c₁ c₂ : ℝ) (X₀ : ℕ), 0 < c₁ ∧ 0 < c₂ ∧ 16 ≤ X₀ ∧
    ∀ Δ : ℤ, IsNegDiscriminant Δ → X₀ ≤ Δ.natAbs →
      c₁ * Real.sqrt (Δ.natAbs : ℝ) / Real.log (Real.log (Δ.natAbs : ℝ)) ≤
        (discClassNumber Δ : ℝ) ∧
      (discClassNumber Δ : ℝ) ≤
        c₂ * Real.sqrt (Δ.natAbs : ℝ) * (Real.log (Real.log (Δ.natAbs : ℝ))) ^ 2

/-- Predicate indicating that an odd prime `p` splits in the imaginary quadratic order of
discriminant `Δ` (i.e., `p ∤ 2 f` and Kronecker symbol `(Δ / p) = +1`). -/
axiom AXIOM_isSplitPrime (Δ : ℤ) (p : ℕ) : Prop

open Classical in
/-- The split-prime Chebyshev function `θ_+(Δ, y) := ∑_{p ≤ y, p prime, (Δ/p) = +1} ln p`. -/
noncomputable def splitPrimeTheta (Δ : ℤ) (y : ℕ) : ℝ :=
  ((Finset.range (y + 1)).filter (fun p => Nat.Prime p ∧ AXIOM_isSplitPrime Δ p)).sum
    (fun p => Real.log (p : ℝ))

/-- **`G1` (Dirichlet GRH) + Davenport (2000), Ch. 20 / Montgomery–Vaughan (2007), Theorem 13.13**
(*Multiplicative Number Theory*, 3rd ed., Springer, 2000; *Multiplicative Number Theory I:
Classical Theory*, Cambridge Univ. Press, 2007).

Conditional on `G1` (`Dirichlet GRH`), there exists an absolute constant `C > 0` such that
for every negative discriminant `Δ < 0` and every integer `y ≥ 2`,
`|θ_+(Δ, y) - y / 2| ≤ C * √y * (ln(y * |Δ|))²`. -/
axiom AXIOM_g1_split_prime_chebyshev :
  ∃ C : ℝ, 0 < C ∧
    ∀ (Δ : ℤ) (y : ℕ),
      IsNegDiscriminant Δ →
      2 ≤ y →
      |splitPrimeTheta Δ y - (y : ℝ) / 2| ≤
        C * Real.sqrt (y : ℝ) * (Real.log ((y : ℝ) * (Δ.natAbs : ℝ))) ^ 2

/-! ### 3. Non-Maximal Orders, Cox's Exact Sequence, & `CL` Decomposition (Cox 1989; Castagnos–Laguillaumie 2015) -/

/-- The conductor kernel `𝒦_f := (𝒪_K / f 𝒪_K)ˣ / (ℤ / f ℤ)ˣ` for the non-maximal order
`𝒪_f = ℤ + f 𝒪_K` of discriminant `f² Δ_K` (Cox 1989, Theorem 7.24). -/
axiom AXIOM_ConductorKernel (Δ_K : ℤ) (f : ℕ) : Type

/-- `𝒦_f` is a commutative group. -/
axiom AXIOM_conductorKernel_commGroup (Δ_K : ℤ) (f : ℕ) :
  CommGroup (AXIOM_ConductorKernel Δ_K f)
attribute [instance] AXIOM_conductorKernel_commGroup

/-- `𝒦_f` is a finite group. -/
axiom AXIOM_conductorKernel_fintype (Δ_K : ℤ) (f : ℕ) :
  Fintype (AXIOM_ConductorKernel Δ_K f)
attribute [instance] AXIOM_conductorKernel_fintype

/-- The canonical projection `π_f : Cl(f² Δ_K) → Cl(Δ_K)` induced by ideal extension
`𝔞 ↦ 𝔞 𝒪_K` (Cox 1989, Theorem 7.24). -/
axiom AXIOM_nonmaxProj (Δ_K : ℤ) (f : ℕ) :
  AXIOM_DiscClassGroup ((f : ℤ) ^ 2 * Δ_K) → AXIOM_DiscClassGroup Δ_K

/-- The canonical inclusion `ι_f : 𝒦_f → Cl(f² Δ_K)` of the conductor kernel into the
non-maximal class group (Cox 1989, Theorem 7.24). -/
axiom AXIOM_nonmaxKernelIncl (Δ_K : ℤ) (f : ℕ) :
  AXIOM_ConductorKernel Δ_K f → AXIOM_DiscClassGroup ((f : ℤ) ^ 2 * Δ_K)

/-- **Cox (1989), Proposition 7.22 & Theorem 7.24**
(*Primes of the Form x² + n y²: Fermat, Class Field Theory, and Complex Multiplication*,
Wiley, 1989, Theorem 7.24).

For every fundamental negative discriminant `Δ_K < -4` (so `𝒪_Kˣ = {±1}`) and every conductor
`f ≥ 1`, there is a short exact sequence of finite abelian groups
`1 → 𝒦_f --ι_f--> Cl(f² Δ_K) --π_f--> Cl(Δ_K) → 1`,
yielding `h(f² Δ_K) = |𝒦_f| * h(Δ_K)`. Moreover, for any odd prime conductor `f = q`:
- Ramified (`q ∣ Δ_K`): `|𝒦_q| = q`;
- Split (`(Δ_K / q) = +1`): `|𝒦_q| = q - 1`;
- Inert (`(Δ_K / q) = -1`): `|𝒦_q| = q + 1`. -/
axiom AXIOM_cox_nonmaximal_order_exact_sequence :
  ∀ (Δ_K : ℤ) (f : ℕ),
    IsFundamentalNegDiscriminant Δ_K →
    Δ_K < -4 →
    1 ≤ f →
    (∀ k₁ k₂ : AXIOM_ConductorKernel Δ_K f,
      AXIOM_nonmaxKernelIncl Δ_K f (k₁ * k₂) =
        AXIOM_nonmaxKernelIncl Δ_K f k₁ * AXIOM_nonmaxKernelIncl Δ_K f k₂) ∧
    Function.Injective (AXIOM_nonmaxKernelIncl Δ_K f) ∧
    (∀ x y : AXIOM_DiscClassGroup ((f : ℤ) ^ 2 * Δ_K),
      AXIOM_nonmaxProj Δ_K f (x * y) =
        AXIOM_nonmaxProj Δ_K f x * AXIOM_nonmaxProj Δ_K f y) ∧
    Function.Surjective (AXIOM_nonmaxProj Δ_K f) ∧
    (∀ x : AXIOM_DiscClassGroup ((f : ℤ) ^ 2 * Δ_K),
      AXIOM_nonmaxProj Δ_K f x = 1 ↔
        ∃ k : AXIOM_ConductorKernel Δ_K f, AXIOM_nonmaxKernelIncl Δ_K f k = x) ∧
    discClassNumber ((f : ℤ) ^ 2 * Δ_K) =
      Fintype.card (AXIOM_ConductorKernel Δ_K f) * discClassNumber Δ_K ∧
    (Nat.Prime f → f % 2 = 1 →
      ((f : ℤ) ∣ Δ_K → Fintype.card (AXIOM_ConductorKernel Δ_K f) = f) ∧
      (AXIOM_isSplitPrime Δ_K f → Fintype.card (AXIOM_ConductorKernel Δ_K f) = f - 1) ∧
      (¬ ((f : ℤ) ∣ Δ_K) → ¬ AXIOM_isSplitPrime Δ_K f →
        Fintype.card (AXIOM_ConductorKernel Δ_K f) = f + 1))

/-- Deterministic bit-operation cost of evaluating the Castagnos–Laguillaumie projection
`π_q : Cl(q² Δ_K) → Cl(Δ_K)`. -/
axiom AXIOM_clProjBitOps : ℤ → ℕ → ℝ

/-- Deterministic bit-operation cost of solving the discrete logarithm in the Castagnos–Laguillaumie
ramified conductor kernel `𝒦_q ≅ (ℤ/qℤ, +)`. -/
axiom AXIOM_clRamifiedKernelDlpBitOps : ℤ → ℕ → ℝ

/-- **Castagnos–Laguillaumie (2015), §§3–4**
(*Linearly homomorphic encryption from DDH*, in *Topics in Cryptology — CT-RSA 2015*,
LNCS 9048, Springer, 2015, pp. 487–505, §§3–4).

There exists an absolute constant `C > 0` such that for every fundamental negative discriminant
`Δ_K < -4` and every odd prime `q` dividing `Δ_K` with `Nat.Coprime q (discClassNumber Δ_K)`:
1. `0 ≤ AXIOM_clProjBitOps Δ_K q ≤ C * (log₂(|q² Δ_K| + 2))²`.
2. Restricting `π_q` to the `q`-th power subgroup `G := {x^q : x ∈ Cl(q² Δ_K)}` gives a
   bijection onto `Cl(Δ_K)`.
3. `0 ≤ AXIOM_clRamifiedKernelDlpBitOps Δ_K q ≤ C * (log₂(q + 2))²`. -/
axiom AXIOM_castagnos_laguillaumie_subgroup_iso :
  ∃ C : ℝ, 0 < C ∧
    ∀ (Δ_K : ℤ) (q : ℕ),
      IsFundamentalNegDiscriminant Δ_K →
      Δ_K < -4 →
      Nat.Prime q →
      q % 2 = 1 →
      (q : ℤ) ∣ Δ_K →
      Nat.Coprime q (discClassNumber Δ_K) →
      (0 ≤ AXIOM_clProjBitOps Δ_K q ∧
        AXIOM_clProjBitOps Δ_K q ≤
          C * (Real.logb 2 (((((q : ℤ) ^ 2 * Δ_K).natAbs : ℝ)) + 2)) ^ 2) ∧
      (∀ y : AXIOM_DiscClassGroup Δ_K,
        ∃! g : AXIOM_DiscClassGroup ((q : ℤ) ^ 2 * Δ_K),
          (∃ x : AXIOM_DiscClassGroup ((q : ℤ) ^ 2 * Δ_K), x ^ q = g) ∧
          AXIOM_nonmaxProj Δ_K q g = y) ∧
      (0 ≤ AXIOM_clRamifiedKernelDlpBitOps Δ_K q ∧
        AXIOM_clRamifiedKernelDlpBitOps Δ_K q ≤
          C * (Real.logb 2 ((q : ℝ) + 2)) ^ 2)

/-! ### 4. Dedekind–Minkowski Discriminant Tower Formula (Dedekind 1882; Neukirch 1999) -/

/-- An abstract finite field extension `L / K` of relative degree `d = [L : K]` over
`K = ℚ(√Δ_K)`. -/
axiom AXIOM_ExtensionOf (Δ_K : ℤ) (d : ℕ) : Type

/-- The absolute discriminant `|Δ_L| ∈ ℕ` of a finite extension `L / ℚ(√Δ_K)`. -/
axiom AXIOM_towerAbsDisc {Δ_K : ℤ} {d : ℕ} : AXIOM_ExtensionOf Δ_K d → ℕ

/-- The absolute norm `N_{K/ℚ}(𝔇_{L/K}) ∈ ℕ` of the relative discriminant ideal of `L / K`. -/
axiom AXIOM_towerRelDiscNorm {Δ_K : ℤ} {d : ℕ} : AXIOM_ExtensionOf Δ_K d → ℕ

/-- **Dedekind (1882); Minkowski (1891); Neukirch (1999), Ch. III, Corollary 2.10**
(*Über die Discriminanten endlicher Körper*, Abh. Königl. Ges. Wiss. Göttingen 29 (1882),
pp. 1–56; *Algebraic Number Theory*, Grundlehren math. Wiss. 322, Springer, 1999, Ch. III,
Corollary 2.10).

For every negative fundamental discriminant `Δ_K < 0`, every degree `d ≥ 1`, and every degree-`d`
extension `L / ℚ(√Δ_K)`, the relative discriminant norm satisfies `1 ≤ N_{K/ℚ}(𝔇_{L/K})` and the
absolute discriminants obey the exact tower formula
`|Δ_L| = |Δ_K|^d * N_{K/ℚ}(𝔇_{L/K})`. -/
axiom AXIOM_dedekind_minkowski_discriminant_tower :
  ∀ (Δ_K : ℤ) (d : ℕ) (L : AXIOM_ExtensionOf Δ_K d),
    IsFundamentalNegDiscriminant Δ_K →
    1 ≤ d →
    1 ≤ AXIOM_towerRelDiscNorm L ∧
    AXIOM_towerAbsDisc L = Δ_K.natAbs ^ d * AXIOM_towerRelDiscNorm L

end Classiquant.ClassGroup.Axioms
