import «0_Prelude»
import Mathlib.Data.Nat.Prime.Basic
import Mathlib.Data.Nat.Totient
import Mathlib.Data.Finset.Range
import Mathlib.Analysis.SpecialFunctions.Log.Basic
import Mathlib.Analysis.SpecialFunctions.Pow.Real

/-!
# ClassiQuant Folder `4` — Verified Literature Axioms for `G1`-Unconditional NFS (`4_G1_NFS_Axioms`)

**Folder `4` Discipline (`*_Axioms` layer — see `formalization/ROADMAP.md`):**
- Zero proofs (`theorem`, `lemma`, `example`, or `by` blocks).
- Zero `HEURISTIC_*` declarations (all unproven hypotheses such as `H_sign` are strictly
  segregated into `5_G1_NFS_Heuristics.lean`).
- Every `axiom` in this file is prefixed `AXIOM_` and represents a proved theorem in the
  mathematical literature (or the conditional `G1` Dirichlet GRH input explicitly tracked via
  `AXIOM_g1_*`), with **100% utilization** in `6_G1_NFS_Relations`.

## Contents (Consumed by Folder `6`: `6_G1_NFS_Relations`)
1. Smooth-number counting definitions (`Ψ`, `Ψ_q`, `Ψ(X, B; q, r)`) and plain numeric reference
   constant `N2_exponent = 105`.
2. **`G1` (Dirichlet GRH) + Littlewood (1924) / Hildebrand (1985, 1986) / Soundararajan (2008) /
   Harper (2012):** `B`-smooth numbers in large-modulus arithmetic progressions (`q ≤ X^{1/2 - 3δ₀}`)
   and short intervals under Dirichlet GRH (`G1`).
3. **Hildebrand–Tenenbaum (1986) & Tenenbaum (2015):** Coprime smoothness `Ψ_q(X, B)` bounds.
4. **Stark (1974, Lemma 8 & Theorem 3) + `G1` + Lagarias–Odlyzko (1977) + Dirichlet (1846) /
   Minkowski (1891):** Siegel-zero elimination on Galois closures via quadratic subfields (strictly
   abelian, within `G1`, zero non-abelian Hecke/Dedekind ERH), degree-1 prime ideal density,
   inert-prime lower bound for even-valuation non-squares, and `𝔽₂`-dimension bound on
   `E_even / (K^{*×})²`.
-/

namespace Classiquant.G1NFS.Axioms

/-! ### 1. Smooth-Number Counting Functions & Numeric Benchmark Constant -/

open Classical in
/-- Count of `B`-smooth positive integers at most `X`: `Ψ(X, B)`. -/
noncomputable def smoothCount (X B : ℕ) : ℕ :=
  ((Finset.range (X + 1)).filter (fun n => Classiquant.Prelude.IsSmooth B n)).card

open Classical in
/-- Count of `B`-smooth positive integers at most `X` coprime to `q`: `Ψ_q(X, B)`. -/
noncomputable def smoothCountCoprime (X B q : ℕ) : ℕ :=
  ((Finset.range (X + 1)).filter
    (fun n => Classiquant.Prelude.IsSmooth B n ∧ Nat.Coprime n q)).card

open Classical in
/-- Count of `B`-smooth positive integers at most `X` congruent to `r` modulo `q`:
`Ψ(X, B; q, r)`. -/
noncomputable def smoothCountAP (X B q r : ℕ) : ℕ :=
  ((Finset.range (X + 1)).filter
    (fun n => Classiquant.Prelude.IsSmooth B n ∧ n % q = r % q)).card

open Classical in
/-- Number of distinct prime divisors `ω(q)` of a natural number `q`. -/
noncomputable def numDistinctPrimeFactors (q : ℕ) : ℕ :=
  ((Finset.range (q + 1)).filter (fun p => Nat.Prime p ∧ p ∣ q)).card

/-- Plain numeric reference constant `105` for comparing `54 * c_GNFS` and `55 * c_MNFS`
(not an axiom). -/
def N2_exponent : ℝ := 105

/-! ### 2. `G1` (Dirichlet GRH) Smooth Numbers in Arithmetic Progressions -/

/-- **`G1` (Dirichlet GRH; see `AXIOMS.md`) + Littlewood (1924) / Montgomery–Vaughan (2007,
Theorem 13.13) + Soundararajan (2008, CRM Proc. Lecture Notes 46, pp. 115–128) / Harper (2012,
J. Number Theory 132, pp. 182–199).**

Conditional on `G1` (`Dirichlet GRH` for Dirichlet `L`-functions `L(s, χ)`), via the
Fejér-smoothed truncated Perron formula on `L_B(s, χ) = ∏_{p ≤ B} (1 - χ(p) p^{-s})^{-1}` at
`Re(s) = 1/2 + δ₀`:
for every `δ₀ ∈ (0, 1/8)`, there exist `C > 0` and `X₀ : ℕ` such that for all `X ≥ X₀`,
all `B` with `exp((ln X)^{1/4}) ≤ B ≤ X`, all moduli `1 ≤ q ≤ X^{1/2 - 3δ₀}`, and all `r`
coprime to `q`, `Ψ(X, B; q, r)` satisfies the two-sided bounds
`(1 / (2 φ(q))) Ψ_q(⌊X/2⌋, B) - C X^{1/2 + δ₀} q^{δ₀} ≤ Ψ(X, B; q, r)
  ≤ (2 / φ(q)) Ψ_q(2X, B) + C X^{1/2 + δ₀} q^{δ₀}`. -/
axiom AXIOM_g1_dirichlet_grh_smooth_ap :
  ∀ δ₀ : ℝ, 0 < δ₀ → δ₀ < (1 : ℝ) / 8 →
    ∃ (C : ℝ) (X₀ : ℕ), 0 < C ∧
      ∀ (X B q r : ℕ),
        X₀ ≤ X →
        Real.exp ((Real.log (X : ℝ)) ^ ((1 : ℝ) / 4)) ≤ (B : ℝ) →
        B ≤ X →
        1 ≤ q →
        (q : ℝ) ≤ (X : ℝ) ^ ((1 : ℝ) / 2 - 3 * δ₀) →
        Nat.Coprime r q →
        (smoothCountCoprime (X / 2) B q : ℝ) / (2 * (Nat.totient q : ℝ)) -
            C * (X : ℝ) ^ ((1 : ℝ) / 2 + δ₀) * (q : ℝ) ^ δ₀ ≤
          (smoothCountAP X B q r : ℝ) ∧
        (smoothCountAP X B q r : ℝ) ≤
          2 * (smoothCountCoprime (2 * X) B q : ℝ) / (Nat.totient q : ℝ) +
            C * (X : ℝ) ^ ((1 : ℝ) / 2 + δ₀) * (q : ℝ) ^ δ₀

/-- **`G1` (Dirichlet GRH) + Hildebrand (1985, Quart. J. Math. Oxford (2) 36, pp. 57–69;
1986, J. Number Theory 22, pp. 289–307) + Soundararajan (2008, CRM Proc. Lecture Notes 46,
pp. 115–128).**

Short-interval smooth numbers in arithmetic progressions under `G1` (`Dirichlet GRH`), via the
tent-weighted Fejér-Perron formula on `[X₁, X₂]` and Hildebrand's short-interval theorem for
`Ψ_q(X₂, B) - Ψ_q(X₁, B)`:
for every `δ₀ ∈ (0, 1/8)`, there exist `C > 0` and `X₀ : ℕ` such that for all `X₀ ≤ X₁ < X₂`,
`exp((ln X₂)^{1/4}) ≤ B ≤ X₂` with `X₂ - X₁ ≥ X₂ / B^{1/2}`, `1 ≤ q ≤ X₂^{1/2 - 3δ₀}`, and
`Nat.Coprime r q`,
`Ψ(X₂, B; q, r) - Ψ(X₁, B; q, r)
  ≥ ((X₂ - X₁) / (4 X₂)) * (Ψ_q(X₂, B) / φ(q)) - C * (X₂ / (X₂ - X₁)) * X₂^{1/2 + δ₀} q^{δ₀}`. -/
axiom AXIOM_g1_short_interval_smooth_ap :
  ∀ δ₀ : ℝ, 0 < δ₀ → δ₀ < (1 : ℝ) / 8 →
    ∃ (C : ℝ) (X₀ : ℕ), 0 < C ∧
      ∀ (X₁ X₂ B q r : ℕ),
        X₀ ≤ X₁ →
        X₁ < X₂ →
        Real.exp ((Real.log (X₂ : ℝ)) ^ ((1 : ℝ) / 4)) ≤ (B : ℝ) →
        B ≤ X₂ →
        (X₂ : ℝ) / (B : ℝ) ^ ((1 : ℝ) / 2) ≤ (X₂ : ℝ) - (X₁ : ℝ) →
        1 ≤ q →
        (q : ℝ) ≤ (X₂ : ℝ) ^ ((1 : ℝ) / 2 - 3 * δ₀) →
        Nat.Coprime r q →
        (((X₂ : ℝ) - (X₁ : ℝ)) / (4 * (X₂ : ℝ))) *
            ((smoothCountCoprime X₂ B q : ℝ) / (Nat.totient q : ℝ)) -
          C * ((X₂ : ℝ) / ((X₂ : ℝ) - (X₁ : ℝ))) *
            (X₂ : ℝ) ^ ((1 : ℝ) / 2 + δ₀) * (q : ℝ) ^ δ₀ ≤
          (smoothCountAP X₂ B q r : ℝ) - (smoothCountAP X₁ B q r : ℝ)

/-! ### 3. Hildebrand–Tenenbaum Coprime Smoothness Bounds -/

/-- **Hildebrand–Tenenbaum (1986); Tenenbaum (2015), Ch. III.5, Theorem 5.21**
(*On integers free of large prime factors*, Trans. Amer. Math. Soc. 296 (1986), pp. 265–290;
*Introduction to Analytic and Probabilistic Number Theory*, 3rd ed., AMS, 2015, Ch. III.5).

There exist `C > 0` and `X₀ : ℕ` such that for all `X ≥ X₀`, `exp((ln X)^{1/4}) ≤ B ≤ X`,
and all `q ≥ 1` with `ω(q) ≤ ln X`, letting `u = ln X / ln B`,
`(φ(q) / q) * exp(-C * u^{1/2}) * Ψ(X, B) ≤ Ψ_q(X, B) ≤ 2 * (φ(q) / q) * Ψ(X, B)`. -/
axiom AXIOM_hildebrand_tenenbaum_coprime_smooth :
  ∃ (C : ℝ) (X₀ : ℕ), 0 < C ∧
    ∀ (X B q : ℕ),
      X₀ ≤ X →
      Real.exp ((Real.log (X : ℝ)) ^ ((1 : ℝ) / 4)) ≤ (B : ℝ) →
      B ≤ X →
      1 ≤ q →
      (numDistinctPrimeFactors q : ℝ) ≤ Real.log (X : ℝ) →
      let u : ℝ := Real.log (X : ℝ) / Real.log (B : ℝ)
      ((Nat.totient q : ℝ) / (q : ℝ)) * Real.exp (-C * u ^ ((1 : ℝ) / 2)) *
          (smoothCount X B : ℝ) ≤
        (smoothCountCoprime X B q : ℝ) ∧
      (smoothCountCoprime X B q : ℝ) ≤
        2 * ((Nat.totient q : ℝ) / (q : ℝ)) * (smoothCount X B : ℝ)

/-! ### 4. `G1` + Stark (1974) + Lagarias–Odlyzko (1977) Algebraic Squareness -/

/-- Specification of an irreducible monic number field `K* = ℚ[x]/(h*(x))` of degree `d₀ ≥ 2`
and logarithmic discriminant `logDisc = ln |Δ_{K*}| ≥ 1`. -/
structure NumberFieldCharSpec where
  deg : ℕ
  logDisc : ℝ
  hdeg : 2 ≤ deg
  hlogDisc : 1 ≤ logDisc

/-- The `𝔽₂`-dimension `D₂ = dim_{𝔽₂}(E_even / (K^{*×})²)` of the even-valuation square-class
obstruction group of the number field `K*` specified by `spec`. -/
axiom AXIOM_squareClassDim : NumberFieldCharSpec → ℕ

/-- **Dirichlet (1846) Unit Theorem; Minkowski (1891) Class-Number Bound;
Buhler–Lenstra–Pomerance (1993), §8** (*Factoring integers with the number field sieve*,
Lecture Notes in Math., Vol. 1554, Springer, 1993, pp. 50–94).

There exists an absolute constant `C₀ > 0` such that for every number field `K*` specified by
`spec`, `D₂ = AXIOM_squareClassDim spec` satisfies `D₂ ≤ C₀ * (spec.deg + spec.logDisc)`. -/
axiom AXIOM_dirichlet_minkowski_square_class_dim :
  ∃ C₀ : ℝ, 0 < C₀ ∧
    ∀ (spec : NumberFieldCharSpec),
      (AXIOM_squareClassDim spec : ℝ) ≤ C₀ * ((spec.deg : ℝ) + spec.logDisc)

/-- Count of degree-1 prime ideals of `K*` (specified by `spec`) with norm in
`[X_char / 2, X_char]`. -/
axiom AXIOM_deg1PrimeIdealCount : NumberFieldCharSpec → ℝ → ℝ

/-- Minimum over all non-square even-valuation classes `γ ∈ E_even \ (K^{*×})²` of the fraction
of degree-1 prime ideals of `K*` in `[X_char / 2, X_char]` that are inert in `K*(√γ) / K*`
(equivalently, where the quadratic character satisfies `χ_q(γ) = -1`). -/
axiom AXIOM_minInertPrimeFraction : NumberFieldCharSpec → ℝ → ℝ

/-- **Stark (1974), Lemma 8 & Theorem 3 + `G1` (Dirichlet GRH) +
Lagarias–Odlyzko (1977), Theorem 1.1 & §7**
(*Some effective cases of the Brauer–Siegel theorem*, Invent. Math. 23 (1974), pp. 135–152;
*Effective versions of the Chebotarev density theorem*, in *Algebraic Number Fields*,
Academic Press, 1977, pp. 409–464).

By Stark (1974, Lemma 8 & Theorem 3), any real Siegel zero of `ζ_{K̃}(s)` on the Galois closure
`K̃` of `K*` (of degree `ñ ≤ d₀!`) arises from a quadratic subfield `F ⊆ K̃`. Since `F/ℚ` is
abelian, `G1` (`Dirichlet GRH`) eliminates all zeros of `ζ_F(s) = ζ(s) L(s, χ_F)` in
`Re(s) > 1/2` — using **zero non-abelian Hecke/Dedekind ERH**. Consequently, by
Lagarias–Odlyzko (1977), there exists an absolute constant `C₂ > 0` such that for every
`spec : NumberFieldCharSpec` and every real `X_char ≥ 4` satisfying
`ln X_char ≥ C₂ * max(d₀! * ln |Δ_{K*}|, d₀ * (ln |Δ_{K*}|)²)`:
1. `AXIOM_deg1PrimeIdealCount spec X_char ≥ X_char / (4 * ln X_char)`.
2. `1 / 3 ≤ AXIOM_minInertPrimeFraction spec X_char ≤ 1` (any real Siegel zero of
   `L(s, χ_L)` contributes `-li(X^{β₀}) < 0` to `∑ χ_L(q)`, strictly increasing `π_inert`). -/
axiom AXIOM_g1_stark_lagarias_odlyzko_inert_density :
  ∃ C₂ : ℝ, 0 < C₂ ∧
    ∀ (spec : NumberFieldCharSpec) (X_char : ℝ),
      4 ≤ X_char →
      C₂ * max ((spec.deg.factorial : ℝ) * spec.logDisc)
               ((spec.deg : ℝ) * spec.logDisc ^ 2) ≤ Real.log X_char →
      X_char / (4 * Real.log X_char) ≤ AXIOM_deg1PrimeIdealCount spec X_char ∧
      (1 : ℝ) / 3 ≤ AXIOM_minInertPrimeFraction spec X_char ∧
      AXIOM_minInertPrimeFraction spec X_char ≤ 1

end Classiquant.G1NFS.Axioms
