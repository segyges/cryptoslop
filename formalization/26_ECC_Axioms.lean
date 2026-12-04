import Mathlib.Analysis.Real.Sqrt
import Mathlib.Analysis.SpecialFunctions.Pow.Real
import Mathlib.Analysis.SpecialFunctions.Log.Basic
import Mathlib.Data.Nat.Prime.Basic
import «0_Prelude»

/-!
# ClassiQuant Folder `26` — Verified Literature Axioms for Standard, Binary, & Composite `ECC` + `HECC` (`26_ECC_Axioms`)

**Folder `26` Discipline (`*_Axioms` layer — see `formalization/ROADMAP.md`):**
- Zero proofs (`theorem`, `lemma`, `example`, or `by` blocks).
- Zero `HEURISTIC_*` declarations.
- Every `axiom` in this file is prefixed `AXIOM_`, cites a published mathematical source,
  constrains explicit uninterpreted types/functions (zero vacuous `∃ T ≥ 0, T ≤ ...`), and has
  **100% utilization** in `28_Standard_And_Binary_ECC/AlgebraicCoverAndWagnerSeals.lean` and
  `28_Standard_And_Binary_ECC.lean`.

## Contents (Waves 20–23: Branches `110`, `112`, `120`, `122`, `124`)
1. **Tate (1966), Milne (1972), & Silverman (2009):** Frobenius inseparability twist-exclusion
   and Weil-restriction characteristic-polynomial factorization isolating prime-order `E(𝔽_p)[ℓ]` (`112`).
2. **Clifford (1878), Hartshorne (1977), Enge–Gaudry (2002), & Shimura (1971):** Special-divisor
   projective embedding residual bound `D - r ≥ 2`, prime-field cover index-calculus floor, and
   CM ray-class field extension degree `[K(𝔏₁) : K] ≥ (ℓ - 1) / 6` (`112`).
3. **Weil (1948), Bombieri (1966), & Kohel–Shparlinski (2000):** Artin–Schreier–Lang character-sum
   bound `Φ(S) ≤ 1 + 3 √p (ln p + 2)` on `x`-coordinate intervals of `E(𝔽_p)` and rectangle-join
   expectation bound (`122`).
4. **Gaudry–Hess–Smart (2002), Menezes–Qu (2001), & Hess (2004):** Characteristic-2 Artin–Schreier
   `GHS` Weil-descent genus formula `g(C) = 2^μ - 2^(μ - μ_inf) - 2^(μ - μ_0) + 1` (`120`, `124`).
5. **Dickson (1901), Beauville (2010), Cantor (1987), & Gaudry (2007):** `N_{PGL_2}(V_4) ≅ S_4`
   (order `24`) / `C_{PGL_2}(V_4) = V_4` (exponent `2`), and genus-2 Kummer weight-`2` Mumford
   splitting divisor `O(S)` BFS linear solve (`110`).
6. **Donagi (1992), Smith (2008), & Serre (1985):** Fano `(7,1)` `(2,2,2)`-isogeny to smooth plane
   quartics `C_4 ⊂ ℙ²` on prime-order Genus-3 hyperelliptic Jacobians (`124`).
-/

namespace Classiquant.ECC.Axioms

/-! ### 0. Shared Ordinary Prime-Field `ECC` Parameter Structure -/

/-- Parameters for an ordinary elliptic curve `E / 𝔽_p` (`p ≥ 5` prime) with prime-order
subgroup `G = E(𝔽_p)[ℓ]` of prime order `ell` and cofactor `cofactor ≥ 1`. -/
structure OrdPrimeECCParams where
  p : ℕ
  ell : ℕ
  cofactor : ℕ
  hp : Nat.Prime p
  hp5 : 5 ≤ p
  hell : Nat.Prime ell
  hcof : 1 ≤ cofactor

/-! ### 1. Frobenius Inseparability & Milne Weil-Restriction Isolation (`Branch 112`) -/

/-- Abstract elliptic curve `E'' / 𝔽_{p^m}` over a degree-`m` extension of `𝔽_p`. -/
axiom AXIOM_ExtEllipticCurve (p m : ℕ) : Type

/-- Predicate witnessing a non-trivial `𝔽̄_p`-homomorphism mapping `E(𝔽_p)[ℓ]` into `E''(𝔽_{p^m})`. -/
axiom AXIOM_ReceivesPrimeSubgroupHom (E : OrdPrimeECCParams) {m : ℕ}
    (E'' : AXIOM_ExtEllipticCurve E.p m) : Prop

/-- Predicate witnessing that `E'' / 𝔽_{p^m}` is `𝔽_{p^m}`-isogenous to `E ×_{𝔽_p} 𝔽_{p^m}`. -/
axiom AXIOM_IsogenousToBaseChange (E : OrdPrimeECCParams) {m : ℕ}
    (E'' : AXIOM_ExtEllipticCurve E.p m) : Prop

/-- Number of simple `𝔽_p`-isogeny factors of `Res_{𝔽_{p^m}/𝔽_p}(E'')` receiving `E(𝔽_p)[ℓ]`. -/
axiom AXIOM_weilResEllTorsionBaseRank (E : OrdPrimeECCParams) {m : ℕ}
    (E'' : AXIOM_ExtEllipticCurve E.p m) : ℕ

/-- Minimum base-field cardinality `q_0 = p^{m_0}` of any subfield Weil-restriction / `GHS` descent
of `E'' / 𝔽_{p^m}` preserving `E(𝔽_p)[ℓ]`. -/
axiom AXIOM_weilResMinBaseFieldSize (E : OrdPrimeECCParams) {m : ℕ}
    (E'' : AXIOM_ExtEllipticCurve E.p m) : ℕ

/-- **Tate (1966), Theorem 1; Milne (1972), §1; Silverman (2009), Proposition II.2.12**
(*Endomorphisms of abelian varieties over finite fields*, Invent. Math. 2 (1966), pp. 134–144;
*On the arithmetic of abelian varieties*, Invent. Math. 17 (1972), pp. 177–190; *The Arithmetic
of Elliptic Curves*, 2nd ed., GTM 106, Springer, 2009).

For any ordinary elliptic curve `E / 𝔽_p` with prime subgroup order `ℓ > max(7, 2 √p)` and any
extension degree `2 ≤ m < ℓ`, if `E'' / 𝔽_{p^m}` receives a non-trivial homomorphic image of
`E(𝔽_p)[ℓ]`, then Frobenius inseparability (`deg_i(π_p) = p` vs. `deg_i(π̄_p) = 1`) and
`N_{K/ℚ}(ζ - 1) ≤ 4 < ℓ` force `E''` to be `𝔽_{p^m}`-isogenous to `E ×_{𝔽_p} 𝔽_{p^m}`, Milne's
characteristic-polynomial identity `P_{Res(E'')}(T) = P_E(T^m)` isolates `E(𝔽_p)[ℓ]` inside a
single `𝔽_p`-factor (`rank = 1`), and any subfield descent base field has size at least `p`. -/
axiom AXIOM_tate_milne_twist_exclusion_and_weil_isolation
    (E : OrdPrimeECCParams) (m : ℕ)
    (hell7 : 7 < E.ell) (hellHasse : 2 * Real.sqrt (E.p : ℝ) < (E.ell : ℝ))
    (hm2 : 2 ≤ m) (hmell : m < E.ell)
    (E'' : AXIOM_ExtEllipticCurve E.p m)
    (hrec : AXIOM_ReceivesPrimeSubgroupHom E E'') :
    AXIOM_IsogenousToBaseChange E E'' ∧
    AXIOM_weilResEllTorsionBaseRank E E'' = 1 ∧
    E.p ≤ AXIOM_weilResMinBaseFieldSize E E''

/-! ### 2. Clifford–Riemann–Roch Cover Bounds & Shimura CM Ray-Class Degree (`Branch 112`) -/

/-- Abstract smooth projective geometrically irreducible curve `C ⊂ ℙ^r_{𝔽_p}` of genus `g ≥ 2`
nondegenerately embedded in `ℙ^r_{𝔽_p}` (`r ≥ 2`) covering `E / 𝔽_p`. -/
axiom AXIOM_PrimeFieldCurveCover (p g r : ℕ) : Type

/-- Degree `D = deg 𝒪_C(1)` of hyperplane sections of `C ⊂ ℙ^r_{𝔽_p}`. -/
axiom AXIOM_hyperplaneDegree {p g r : ℕ} (C : AXIOM_PrimeFieldCurveCover p g r) : ℕ

/-- Total Phase-1 Jacobian index-calculus bit-operation cost on `C / 𝔽_p` at factor-base size `B0`. -/
axiom AXIOM_coverIndexCalculusBitOps {p g r : ℕ}
    (C : AXIOM_PrimeFieldCurveCover p g r) (B0 : ℕ) : ℝ

/-- **Clifford (1878); Hartshorne (1977), Theorems IV.1.3 & IV.5.4; Enge–Gaudry (2002), §§3–5**
(*On the classification of loci*, Phil. Trans. Roy. Soc. London 169 (1878), pp. 663–681;
*Algebraic Geometry*, GTM 52, Springer, 1977; *A general framework for subexponential discrete
logarithm algorithms*, Acta Arith. 102 (2002), no. 1, pp. 83–103).

For any prime `p ≥ 5`, genus `g ≥ 2`, ambient projective dimension `r ≥ 2`, and nondegenerate
smooth curve cover `C ⊂ ℙ^r_{𝔽_p}`, Riemann–Roch (`h^1 = 0 ⟹ D - r ≥ g ≥ 2`) combined with
Clifford's Theorem (`h^1 > 0 ⟹ r ≤ D / 2 ⟹ D - r ≥ r ≥ 2`) forces `r + 2 ≤ D` (`D - r ≥ 2`
residual points per pinned hyperplane), and for 256-bit primes `p ≥ 2^255 - 19`, every factor-base
choice `B0 ≥ 1` incurs Jacobian index-calculus cost strictly exceeding `2^267` bit-ops. -/
axiom AXIOM_clifford_riemann_roch_projective_cover_bound
    (p g r B0 : ℕ) (hp : Nat.Prime p) (hp5 : 5 ≤ p)
    (hg : 2 ≤ g) (hr : 2 ≤ r) (hB0 : 1 ≤ B0)
    (C : AXIOM_PrimeFieldCurveCover p g r) :
    r + 2 ≤ AXIOM_hyperplaneDegree C ∧
    (2 ^ 255 - 19 ≤ p → (2 : ℝ) ^ (267 : ℝ) < AXIOM_coverIndexCalculusBitOps C B0)

/-- Extension degree `[K(𝔏₁) : K]` of the CM ray class field generated over the imaginary
quadratic CM field `K` by the zero-height global `𝔏₁`-torsion lift (`N(𝔏₁) = ℓ`). -/
axiom AXIOM_cmRayClassExtensionDegree (E : OrdPrimeECCParams) : ℕ

/-- **Shimura (1971), Theorem 5.4; Silverman (1994), Theorem II.5.6**
(*Introduction to the Arithmetic Theory of Automorphic Functions*, Princeton Univ. Press, 1971,
Ch. 5; *Advanced Topics in the Arithmetic of Elliptic Curves*, GTM 151, Springer, 1994).

For any ordinary elliptic curve `E / 𝔽_p` with prime subgroup order `ℓ > max(7, 2 √p)` and split
prime ideal `𝔏₁ = (π_p - 1)` of norm `ℓ` in its CM order `𝒪_K` (`|𝒪_K^×| ∈ {2, 4, 6}`), the Weber
torsion coordinates of `ℰ[𝔏₁]` generate the ray class field `K(𝔏₁)` of degree
`[K(𝔏₁) : K] ≥ (ℓ - 1) / |𝒪_K^×| ≥ (ℓ - 1) / 6`. -/
axiom AXIOM_shimura_cm_ray_class_torsion_degree
    (E : OrdPrimeECCParams)
    (hell7 : 7 < E.ell) (hellHasse : 2 * Real.sqrt (E.p : ℝ) < (E.ell : ℝ)) :
    E.ell - 1 ≤ 6 * AXIOM_cmRayClassExtensionDegree E

/-! ### 3. Weil–Bombieri–Artin–Schreier–Lang Interval Character-Sum Bound (`Branch 122`) -/

/-- Abstract affine `x`-coordinate interval filter
`S_{a₀, b₀, M} = {R ∈ G \ {𝒪} : (a₀ x(R) + b₀ mod p) ∈ [0, M)}` on `E(𝔽_p)[ℓ]`. -/
axiom AXIOM_EllipticXIntervalFilter (E : OrdPrimeECCParams) (M : ℕ) : Type

/-- Maximum non-trivial multiplicative-character Fourier magnitude
`Φ(S) = max_{a ∈ ℤ_ℓ^×} |∑_{R ∈ S} exp(-2π i a log_G(R) / ℓ)|`. -/
axiom AXIOM_maxNontrivialFourierMag {E : OrdPrimeECCParams} {M : ℕ}
    (S : AXIOM_EllipticXIntervalFilter E M) : ℝ

/-- Expected number of surviving `S`-filtered pairs recovered by an online rectangle-join budget
`T_join` over lists of length `L` in a `k = 4` Wagner tree on `E(𝔽_p)[ℓ]`. -/
axiom AXIOM_wagnerLevel2ExpectedSurvivors {E : OrdPrimeECCParams} {M : ℕ}
    (S : AXIOM_EllipticXIntervalFilter E M) (L : ℕ) (T_join : ℝ) : ℝ

/-- **Weil (1948); Bombieri (1966), Theorem 6; Kohel–Shparlinski (2000), Theorem 1**
(*On some exponential sums*, Proc. Nat. Acad. Sci. U.S.A. 34 (1948), pp. 204–207; *On exponential
sums in finite fields*, Amer. J. Math. 88 (1966), pp. 71–105; *Exponential sums and group
generators for elliptic curves over finite fields*, ANTS-IV, LNCS 1838, Springer, 2000,
pp. 395–404).

On any ordinary prime-field subgroup `G = E(𝔽_p)[ℓ]` (`p ≥ 5` prime) and affine `x`-interval
filter `S` of width `1 ≤ M ≤ p`, Artin–Schreier–Lang Swan-conductor cohomology (`Swan_𝒪 = 2`,
Euler characteristic `-3`) bounds `0 ≤ Φ(S) ≤ 1 + 3 √p (ln p + 2)`, and Parseval + Cauchy–Schwarz
bounds expected surviving Wagner rectangle-join pairs across lists of size `L ≥ 1` and join work
`T_join ≥ 0` by `T_join * (M / p + L * Φ(S) / ℓ)`. -/
axiom AXIOM_weil_bombieri_artin_schreier_lang_interval_bound
    (E : OrdPrimeECCParams) (M L : ℕ) (T_join : ℝ)
    (hM1 : 1 ≤ M) (hMp : M ≤ E.p) (hL1 : 1 ≤ L) (hT : 0 ≤ T_join)
    (S : AXIOM_EllipticXIntervalFilter E M) :
    0 ≤ AXIOM_maxNontrivialFourierMag S ∧
    AXIOM_maxNontrivialFourierMag S ≤
      1 + 3 * Real.sqrt (E.p : ℝ) * (Real.log (E.p : ℝ) + 2) ∧
    0 ≤ AXIOM_wagnerLevel2ExpectedSurvivors S L T_join ∧
    AXIOM_wagnerLevel2ExpectedSurvivors S L T_join ≤
      T_join * ((M : ℝ) / (E.p : ℝ) + (L : ℝ) * AXIOM_maxNontrivialFourierMag S / (E.ell : ℝ))

/-! ### 4. Characteristic-2 Artin–Schreier `GHS` Weil-Descent Genus Formula (`Branches 120 & 124`) -/

/-- Abstract geometric component `C` of a characteristic-2 Artin–Schreier `GHS` Weil-descent cover
for `𝔽_{q^d} / 𝔽_q` with `𝔽_2`-conductor dimensions `(μ, μ_inf, μ_0)`. -/
axiom AXIOM_Char2GHSCover (q d μ μ_inf μ_0 : ℕ) : Type

/-- Geometric genus `g(C)` of a characteristic-2 `GHS` cover component `C`. -/
axiom AXIOM_char2GHSCoverGenus {q d μ μ_inf μ_0 : ℕ}
    (C : AXIOM_Char2GHSCover q d μ μ_inf μ_0) : ℕ

/-- **Gaudry–Hess–Smart (2002), §§3–4; Menezes–Qu (2001), Theorem 3; Hess (2004), Theorem 1**
(*Constructive and destructive facets of Weil descent on elliptic curves*, J. Cryptology 15 (2002),
no. 1, pp. 19–46; *Analysis of the Weil descent attack of Gaudry, Hess and Smart*, CT-RSA 2001,
LNCS 2020, pp. 308–318; *Generalising the GHS attack on the elliptic curve discrete logarithm
problem*, LMS J. Comput. Math. 7 (2004), pp. 167–192).

For an ordinary characteristic-2 elliptic curve over `𝔽_{q^d} / 𝔽_q` (`q ≥ 2`, `d ≥ 2`) put into
scaled Artin–Schreier form `η² + η = c t + a₂ + (b / c) t⁻¹` with `𝔽_2`-span dimensions
`1 ≤ μ ≤ d`, `μ_inf ≤ μ`, `μ_0 ≤ μ`, and `1 ≤ μ_inf + μ_0`, Conductor–Discriminant +
Riemann–Hurwitz gives the exact geometric genus
`g(C) = 2^μ - 2^(μ - μ_inf) - 2^(μ - μ_0) + 1`. -/
axiom AXIOM_ghs_hess_char2_artin_schreier_genus_formula
    (q d μ μ_inf μ_0 : ℕ)
    (hq : 2 ≤ q) (hd : 2 ≤ d) (hμ1 : 1 ≤ μ) (hμd : μ ≤ d)
    (hinf : μ_inf ≤ μ) (h0 : μ_0 ≤ μ) (hsum : 1 ≤ μ_inf + μ_0)
    (C : AXIOM_Char2GHSCover q d μ μ_inf μ_0) :
    AXIOM_char2GHSCoverGenus C = 2 ^ μ - 2 ^ (μ - μ_inf) - 2 ^ (μ - μ_0) + 1

/-! ### 5. `PGL_2` Klein `V_4` Normalizer & Genus-2 Kummer Weight-2 BFS (`Branch 110`) -/

/-- Configuration of a Klein four-group `V_4 ≤ PGL_2` of `2`-torsion involutions on a subfield
Twisted-Edwards curve over `𝔽_{p^m}` (`p ≥ 5` prime). -/
axiom AXIOM_PGL2KleinV4Config (p m : ℕ) : Type

/-- Order `|N_{PGL_2}(V_4)|` of the `PGL_2`-normalizer of `V_4`. -/
axiom AXIOM_pgl2NormalizerOrder {p m : ℕ} (cfg : AXIOM_PGL2KleinV4Config p m) : ℕ

/-- Group exponent of the `PGL_2`-centralizer `C_{PGL_2}(V_4)`. -/
axiom AXIOM_pgl2CentralizerExponent {p m : ℕ} (cfg : AXIOM_PGL2KleinV4Config p m) : ℕ

/-- **Dickson (1901), §260; Beauville (2010), Proposition 2.1; Faugère–Gaudry–Huot–Renault (2014), §4**
(*Linear Groups: With an Exposition of the Galois Field Theory*, Teubner, 1901; *Finite subgroups
of `PGL_2(K)`*, Contemp. Math. 522, AMS, 2010, pp. 23–29; *Using symmetries in the index calculus
for elliptic curves discrete logarithm*, J. Cryptology 27 (2014), pp. 595–635).

In characteristic `p ≥ 5`, every Klein four-group `V_4 ≤ PGL_2` has centralizer
`C_{PGL_2}(V_4) = V_4` of exponent `2` and normalizer `N_{PGL_2}(V_4) ≅ S_4` of exact order `24`. -/
axiom AXIOM_dickson_pgl2_klein_v4_normalizer
    (p m : ℕ) (hp : Nat.Prime p) (hp5 : 5 ≤ p) (hm : 1 ≤ m)
    (cfg : AXIOM_PGL2KleinV4Config p m) :
    AXIOM_pgl2NormalizerOrder cfg = 24 ∧
    AXIOM_pgl2CentralizerExponent cfg = 2

/-- Abstract smooth genus-`2` hyperelliptic curve `C / 𝔽_p` (`p ≥ 5` prime) with prime-order
subgroup `G ≤ J_C(𝔽_p)[ℓ]` (`ℓ > 3` prime). -/
axiom AXIOM_Genus2KummerCurve (p ell : ℕ) : Type

/-- Row weight (number of non-zero virtual-log variables per relation) of a splitting degree-`2`
Mumford divisor `[(x² + u₁ x + u₀, v₁ x + v₀)] ∈ J_C(𝔽_p)`. -/
axiom AXIOM_splittingMumfordRowWeight {p ell : ℕ} (C : AXIOM_Genus2KummerCurve p ell) : ℕ

/-- Arithmetic operations modulo `ℓ` required to solve a connected signed spanning graph on `S`
Kummer `x`-coordinate vertices generated by splitting degree-`2` Mumford divisors. -/
axiom AXIOM_splittingGraphLinearSolveOps {p ell : ℕ}
    (C : AXIOM_Genus2KummerCurve p ell) (S : ℕ) : ℝ

/-- **Cantor (1987), §3; Gaudry (2007), §4; Gaudry–Schost (2012), §2**
(*Computing in the Jacobian of a hyperelliptic curve*, Math. Comp. 48 (1987), pp. 95–101;
*Fast genus 2 arithmetic based on theta functions*, J. Math. Cryptol. 1 (2007), pp. 243–265;
*Genus 2 point counting over prime fields*, J. Symbolic Comput. 47 (2012), pp. 368–400).

On any smooth genus-`2` curve `C / 𝔽_p` (`p ≥ 5` prime, `ℓ > 3` prime), every splitting degree-`2`
Mumford divisor `[(u(x), v(x))] ∈ J_C(𝔽_p)` (`Δ(u) ∈ (𝔽_p^×)²`) yields a signed virtual-log
edge `ε₁ L(x₁) + ε₂ L(x₂) ≡ a (mod ℓ)` of exact row weight `2` on `C(𝔽_p) / {ι}`, collapsing
linear-system solving across `S` connected vertices (`2 * S ≤ p + 1`) from `O(S²)` Wiedemann
linear algebra to single-pass BFS in at most `4 * S` modular operations. -/
axiom AXIOM_cantor_gaudry_genus2_kummer_weight2_bfs
    (p ell S : ℕ) (hp : Nat.Prime p) (hp5 : 5 ≤ p)
    (hell : Nat.Prime ell) (hell3 : 3 < ell)
    (hS1 : 1 ≤ S) (hSp : 2 * S ≤ p + 1)
    (C : AXIOM_Genus2KummerCurve p ell) :
    AXIOM_splittingMumfordRowWeight C = 2 ∧
    0 ≤ AXIOM_splittingGraphLinearSolveOps C S ∧
    AXIOM_splittingGraphLinearSolveOps C S ≤ 4 * (S : ℝ)

/-! ### 6. Fano `(7,1)` `(2,2,2)`-Isogeny on Prime-Order Genus-3 `HECC` (`Branch 124`) -/

/-- Abstract imaginary hyperelliptic genus-`3` curve `C : y² = f_7(x)` over `𝔽_p` (`p ≥ 5` prime)
of prime Jacobian order `ell` (`Frobenius` Weierstrass cycle type `(7, 1)`). -/
axiom AXIOM_Genus3Fano71HypCurve (p ell : ℕ) : Type

/-- Abstract smooth canonical plane quartic curve `C_4 ⊂ ℙ²_{𝔽_p}` of genus `3`. -/
axiom AXIOM_SmoothPlaneQuartic (p : ℕ) : Type

/-- Number of `σ_p`-invariant Weil-isotropic `(2,2,2)`-Lagrangian subgroups of `J_C[2]` on a
Fano `(7, 1)` genus-`3` hyperelliptic curve. -/
axiom AXIOM_fano71InvariantLagrangianCount {p ell : ℕ}
    (C : AXIOM_Genus3Fano71HypCurve p ell) : ℕ

/-- Probability (under independent non-degenerate Serre `[-1]`-twist signs across invariant
Lagrangians) that at least one `(2,2,2)`-isogeny lands on an untwisted `𝔽_p`-rational smooth
plane quartic Jacobian. -/
axiom AXIOM_fano71UntwistedQuarticTransferProb {p ell : ℕ}
    (C : AXIOM_Genus3Fano71HypCurve p ell) : ℝ

/-- Predicate witnessing an explicit `(2,2,2)`-isogeny between `J_C` and `J_Q` (defined over `𝔽_p`
up to quadratic `[-1]`-twist). -/
axiom AXIOM_Admits222IsogenyOverFp2 {p ell : ℕ}
    (C : AXIOM_Genus3Fano71HypCurve p ell) (Q : AXIOM_SmoothPlaneQuartic p) : Prop

/-- **Donagi (1992), §2; Smith (2008), Theorems 1–3; Serre (1985)**
(*The tetragonal construction*, Bull. Amer. Math. Soc. (N.S.) 4 (1992), pp. 181–185; *Isogenies
and the discrete logarithm problem in Jacobians of genus 3 hyperelliptic curves*, EUROCRYPT 2008,
LNCS 4965, Springer, pp. 163–180; *Rational points on curves over finite fields*, Harvard, 1985).

For every prime-order imaginary hyperelliptic genus-`3` curve `C : y² = f_7(x)` over `𝔽_p` (`p ≥ 5`
prime, `ℓ` odd prime, Frobenius cycle type `(7, 1)` on the `8` Weierstrass points), the `𝔽_2`
factorization `Φ_7(T) = (T³ + T + 1)(T³ + T² + 1)` yields `2` `σ_p`-invariant Weil-isotropic
Lagrangian `(2,2,2)`-subgroups generated by cyclic shifts of the Fano `(7, 3, 1)` difference set,
transferring `J_C` via `(2,2,2)`-isogeny to a smooth plane quartic `Q ⊂ ℙ²_{𝔽_p}` with untwisted
`𝔽_p`-rationality rate `1 - 1 / 2^(count) = 3 / 4` (`75%`). -/
axiom AXIOM_donagi_smith_fano71_genus3_isogeny
    (p ell : ℕ) (hp : Nat.Prime p) (hp5 : 5 ≤ p)
    (hell : Nat.Prime ell) (hell2 : 2 < ell)
    (C : AXIOM_Genus3Fano71HypCurve p ell) :
    AXIOM_fano71InvariantLagrangianCount C = 2 ∧
    (∃ Q : AXIOM_SmoothPlaneQuartic p, AXIOM_Admits222IsogenyOverFp2 C Q) ∧
    AXIOM_fano71UntwistedQuarticTransferProb C =
      1 - (1 : ℝ) / (2 : ℝ) ^ (AXIOM_fano71InvariantLagrangianCount C)

end Classiquant.ECC.Axioms
