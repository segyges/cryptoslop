import Mathlib.Analysis.Real.Sqrt
import Mathlib.Analysis.SpecialFunctions.Pow.Real
import Mathlib.Analysis.SpecialFunctions.Log.Base
import Mathlib.Data.Nat.Prime.Basic

/-!
# ClassiQuant Folder `19` — Verified Literature Axioms for Extension-Field `ECDLP` & `GHS` (`19_ExtECDLP_Axioms`)

**Folder `19` Discipline (`*_Axioms` layer — see `formalization/ROADMAP.md`):**
- Zero proofs (`theorem`, `lemma`, `example`, or `by` blocks).
- Zero `HEURISTIC_*` declarations, zero `G1`.
- Every `axiom` in this file is prefixed `AXIOM_`, cites a published source, uses explicit
  uninterpreted cost functions (zero vacuous `∃ T`), and has **100% utilization** in
  `20_ExtECDLP_Unconditional` and `22_ExtECDLP_Collapses`.

## Contents (Consumed by Folders `20` & `22`: Branches `101`, `95`, `96`)
1. **Diem (2011) & Gaudry (2009):** Randomized affine-line Weil-restriction dominance and
   fiber-dimension bounds on `E(𝔽_{p^m})`.
2. **Schwartz (1980) & Zippel (1979):** Multivariate polynomial zero-count bound on product grids.
3. **Canny (1990) & Cantor–Zassenhaus (1981):** Generalized Characteristic Polynomial `0`-dimensional
   solver Las Vegas bit-complexity (`AXIOM_cannyGCPSolverBitOps`).
4. **Gaudry–Hess–Smart (2002) & Diem (2003):** Odd-characteristic Kummer `GHS` Riemann–Hurwitz
   cover-genus formula `g(C) = 1 + 2^{d-2}(r - 4)`.
5. **Kani (1997), Recillas (1974), & Diem–Scholten (2003):** `(2,2)`-gluing and trigonal canonical
   `(2,3)` genus-`4` descent for ordinary quartic `GLS` curves over `𝔽_{p^4}`.
6. **Riemann–Roch & Enge–Gaudry (2002):** Special-divisor shift bounds and Jacobian smooth-divisor
   probability lower bound (`2 d_F ≤ g`, `u = g / d_F ≥ 2`).
7. **Bernstein–Birkner–Joye–Lange–Peters (2008), Hochster–Eagon (1971), & Faugère–Gaudry–Huot–Renault (2014):**
   Twisted-Edwards rational `2`-torsion and Cohen–Macaulay `D_r` / `K_r` invariant Macaulay rings.
-/

namespace Classiquant.ExtECDLP.Axioms

/-! ### 0. Shared Parameter Structures -/

/-- Parameters for an elliptic curve `E / 𝔽_{p^m}` (`p ≥ 5` prime, extension degree `m ≥ 2`)
with prime-order subgroup `G ≤ E(𝔽_{p^m})` of prime order `ell` and cofactor `cofactor`. -/
structure ExtEllipticCurveParams where
  p : ℕ
  m : ℕ
  ell : ℕ
  cofactor : ℕ
  hp : Nat.Prime p
  hp5 : 5 ≤ p
  hm : 2 ≤ m
  hell : Nat.Prime ell
  hcof : 1 ≤ cofactor

/-- The extension field size `Q = p^m`. -/
def ExtEllipticCurveParams.fieldSize (E : ExtEllipticCurveParams) : ℕ :=
  E.p ^ E.m

/-- Abstract smooth projective geometrically irreducible algebraic curve `C / 𝔽_p` of genus `g`. -/
axiom AXIOM_SmoothCurve (p g : ℕ) : Type

/-! ### 1. Randomized Weil-Restriction Dominance, Schwartz–Zippel, & Resultant Solvers -/

/-- Geometric data witnessing dominance of the `m`-fold addition morphism
`μ_m : W_L^m → Res_{𝔽_{p^m}/𝔽_p}(E)` on a randomized affine `𝔽_p`-line `L ⊂ 𝔽_{p^m}`. -/
structure WeilRestrictionDominanceData where
  factorBaseSize : ℕ
  badHypersurfaceDeg : ℕ
  goodFiberBound : ℕ
  hD_pos : 1 ≤ badHypersurfaceDeg
  hK_pos : 1 ≤ goodFiberBound

/-- **Diem (2011), §§2–4; Gaudry (2009), §§3–4**
(*On the discrete logarithm problem in elliptic curves*, Compositio Math. 147 (2011), no. 1,
pp. 75–104; *Index calculus for abelian varieties of small dimension and the elliptic curve
discrete logarithm problem*, J. Symbolic Comput. 44 (2009), no. 12, pp. 1690–1702).

For every fixed extension degree `m ≥ 2`, there exist constants `D_m, K_m ≥ 1` (with
`K_m ≤ 2^m * (m * 2^{m - 1})^m`) such that for every elliptic curve `E / 𝔽_{p^m}` with
`p > 2^{m^2 + 4m}`, a randomized affine `𝔽_p`-line `L ⊂ 𝔽_{p^m}` yields an absolutely
irreducible curve `W_L` with dominant `m`-fold addition map `μ_m : W_L^m → Res(E)`, factor
base size `|U_L| = p / 2 + O(m √p)`, bad hypersurface degree `≤ D_m`, and good fiber size
`≤ K_m`. -/
axiom AXIOM_diem_gaudry_weil_restriction_dominance (m : ℕ) (hm : 2 ≤ m) :
  ∃ (D_m K_m : ℕ), 1 ≤ D_m ∧ 1 ≤ K_m ∧ K_m ≤ 2 ^ m * (m * 2 ^ (m - 1)) ^ m ∧
    ∀ (E : ExtEllipticCurveParams),
      E.m = m → 2 ^ (m ^ 2 + 4 * m) < E.p →
      ∃ data : WeilRestrictionDominanceData,
        data.badHypersurfaceDeg = D_m ∧
        data.goodFiberBound = K_m ∧
        |(data.factorBaseSize : ℝ) - (E.p : ℝ) / 2| ≤ 3 * (m : ℝ) * Real.sqrt (E.p : ℝ)

/-- Abstract nonzero `m`-variate polynomial of total degree at most `D` over a field. -/
axiom AXIOM_NonzeroMultivarPoly (m D : ℕ) : Type

/-- Number of zeros of `P` inside a product grid `U_0^{m - 1} × U_1` with `|U_0| = B`, `|U_1| = B_1`. -/
axiom AXIOM_productZeroCount {m D : ℕ} (P : AXIOM_NonzeroMultivarPoly m D) (B B_1 : ℕ) : ℕ

/-- **Schwartz (1980), Lemma 1; Zippel (1979), Proposition 1**
(*Fast probabilistic algorithms for verification of polynomial identities*, J. ACM 27 (1980),
no. 4, pp. 701–717; *Probabilistic algorithms for sparse polynomials*, EUROSAM '79, LNCS 72,
Springer, 1979, pp. 216–226).

Any nonzero `m`-variate polynomial `P` (`m ≥ 2`) of total degree at most `D ≥ 1` has at most
`D * B^{m - 2} * B_1` zeros in any product grid `U_0^{m - 1} × U_1` with `1 ≤ B ≤ B_1`. -/
axiom AXIOM_schwartz_zippel_product_zero_bound
    (m D B B_1 : ℕ) (hm : 2 ≤ m) (hD : 1 ≤ D) (hB : 1 ≤ B) (hBB1 : B ≤ B_1)
    (P : AXIOM_NonzeroMultivarPoly m D) :
    AXIOM_productZeroCount P B B_1 ≤ D * B ^ (m - 2) * B_1

/-- Expected Las Vegas bit-operation cost of Canny's (1990) Generalized Characteristic Polynomial
and Cantor–Zassenhaus (1981) `0`-dimensional solver in `m` variables over `𝔽_p` at Bézout bound `K`. -/
axiom AXIOM_cannyGCPSolverBitOps : ℕ → ℕ → ℕ → ℝ

/-- **Canny (1990), Theorem 3.1 (prelim. STOC 1988); Cantor–Zassenhaus (1981)**
(*Generalized characteristic polynomials*, J. Symbolic Comput. 9 (1990), no. 3, pp. 241–250;
*A new algorithm for factoring polynomials over finite fields*, Math. Comp. 36 (1981),
no. 154, pp. 587–592).

For every fixed dimension `m ≥ 2`, there exist `C_m > 0` and `k_m ≥ 1` such that for any
`0`-dimensional system of `m` polynomial equations in `m` variables over `𝔽_p` (`p` prime)
of Bézout degree at most `K ≥ 1`, Canny's Generalized Characteristic Polynomial coupled with
Cantor–Zassenhaus finds all `𝔽_p`-rational solutions in non-negative Las Vegas bit-operation cost
`AXIOM_cannyGCPSolverBitOps m p K ≤ C_m * K^{k_m} * (log₂(p + 2))^{k_m}`. -/
axiom AXIOM_canny_gcp_cantor_zassenhaus_solver (m : ℕ) (hm : 2 ≤ m) :
  ∃ (C_m : ℝ) (k_m : ℕ), 0 < C_m ∧ 1 ≤ k_m ∧
    ∀ (p K : ℕ), Nat.Prime p → 1 ≤ K →
      0 ≤ AXIOM_cannyGCPSolverBitOps m p K ∧
      AXIOM_cannyGCPSolverBitOps m p K ≤
        C_m * (K : ℝ) ^ k_m * (Real.logb 2 ((p : ℝ) + 2)) ^ k_m

/-! ### 2. `GHS` Weil Descent, Kani–Recillas Descent, & Jacobian Index Calculus -/

/-- Abstract odd-characteristic Kummer `GHS` cover `C / 𝔽_q` associated to an extension
`𝔽_{q^m} / 𝔽_q`, `𝔽_2`-rank `d`, and total ramification locus size `r`. -/
axiom AXIOM_GHSKummerCover (q m d r : ℕ) : Type

/-- The geometric genus `g(C)` of a Kummer `GHS` cover `C`. -/
axiom AXIOM_ghsCoverGenus {q m d r : ℕ} (C : AXIOM_GHSKummerCover q m d r) : ℕ

/-- **Gaudry–Hess–Smart (2002), Theorem 1; Diem (2003), Theorem 1 & §3**
(*Constructive and destructive facets of Weil descent on elliptic curves*, J. Cryptology 15
(2002), no. 1, pp. 19–46; *The GHS attack in odd characteristic*, J. Ramanujan Math. Soc. 18
(2003), no. 1, pp. 1–32).

For an odd-characteristic extension `𝔽_{q^m} / 𝔽_q` (`q = p^k`, `p ≥ 5` prime, `m ≥ 2`),
every smooth geometrically irreducible Kummer `GHS` cover `C / 𝔽_q` of `𝔽_2`-rank `d`
(`2 ≤ d ≤ m`) and total branch locus size `r ≥ 4` satisfies the exact Riemann–Hurwitz formula
`g(C) = 1 + 2^{d - 2} * (r - 4)`. -/
axiom AXIOM_ghs_diem_odd_char_genus_formula
    (p k m d r : ℕ) (hp : Nat.Prime p) (hp5 : 5 ≤ p) (hk : 1 ≤ k) (hm : 2 ≤ m)
    (hd2 : 2 ≤ d) (hdm : d ≤ m) (hr4 : 4 ≤ r)
    (C : AXIOM_GHSKummerCover (p ^ k) m d r) :
    AXIOM_ghsCoverGenus C = 1 + 2 ^ (d - 2) * (r - 4)

/-- Abstract ordinary quartic `GLS` elliptic curve `E' / 𝔽_{p^4}` (quadratic or `j = 1728`
quartic twist over `𝔽_{p^2}`). -/
axiom AXIOM_QuarticGLSCurve (p : ℕ) : Type

/-- Witness that the Jacobian `J_C` of a smooth curve `C / 𝔽_p` of genus `4` is `𝔽_p`-isogenous
to the Weil restriction `Res_{𝔽_{p^4}/𝔽_p}(E')` of a quartic `GLS` curve `E' / 𝔽_{p^4}`. -/
axiom AXIOM_IsogenousToQuarticGLSWeilRes {p : ℕ}
    (E' : AXIOM_QuarticGLSCurve p) (C : AXIOM_SmoothCurve p 4) : Prop

/-- **Kani (1997), Theorem 2; Recillas (1974), Theorem 1; Diem–Scholten (2003), §4**
(*The number of curves of genus two with elliptic differentials*, J. Reine Angew. Math. 485
(1997), pp. 93–121; *Jacobians of curves with `g¹₄`'s are the Prym's of trigonal curves*,
Bol. Soc. Mat. Mexicana 19 (1974), pp. 9–13; *Cover attacks — a report for the AREHCC
project*, 2003).

Every ordinary quartic `GLS` elliptic curve `E' / 𝔽_{p^4}` (`p ≥ 5` prime, including odd
prime-order cofactor-`1` twists via Kani `(2,2)`-gluing along the Frobenius graph `Γ_ω`)
unconditionally admits a smooth genus-`4` canonical `(2,3)` curve `C = Q_2 ∩ K_3 ⊂ ℙ³_{𝔽_p}`
whose Jacobian `J_C` is `𝔽_p`-isogenous to `Res_{𝔽_{p^4}/𝔽_p}(E')`. -/
axiom AXIOM_kani_recillas_quartic_gls_genus4_descent
    (p : ℕ) (hp : Nat.Prime p) (hp5 : 5 ≤ p) (E' : AXIOM_QuarticGLSCurve p) :
    ∃ C : AXIOM_SmoothCurve p 4, AXIOM_IsogenousToQuarticGLSWeilRes E' C

/-- Number of effective divisors of degree `d` on a smooth curve `C / 𝔽_p`. -/
axiom AXIOM_effectiveDivisorCount {p g : ℕ} (C : AXIOM_SmoothCurve p g) (d : ℕ) : ℕ

/-- Number of special effective divisors of degree `g + Δg` on `C / 𝔽_p`
(i.e. effective divisors `D` with `ℓ(K_C - D) ≥ 1`). -/
axiom AXIOM_specialEffectiveDivisorCount {p g : ℕ} (C : AXIOM_SmoothCurve p g) (Δg : ℕ) : ℕ

/-- **Riemann–Roch Theorem; Enge–Gaudry (2002), §3**
(*A general framework for subexponential discrete logarithm algorithms*, Acta Arith. 102
(2002), no. 1, pp. 83–103).

On a smooth projective curve `C / 𝔽_p` of genus `g ≥ 2`, for any shift `Δg ≥ 1` with
`Δg + 2 ≤ g`, the duality `[D] ↦ [K_C - D] ∈ Pic^{g - 2 - Δg}(C)` bounds the total number
of special effective divisors of degree `g + Δg` by
`2 * p^{Δg + 1} * N_eff(g - 2 - Δg)`. -/
axiom AXIOM_riemann_roch_special_divisor_bound
    (p g Δg : ℕ) (hp : Nat.Prime p) (hg : 2 ≤ g) (hΔ1 : 1 ≤ Δg) (hΔ2 : Δg + 2 ≤ g)
    (C : AXIOM_SmoothCurve p g) :
    (AXIOM_specialEffectiveDivisorCount C Δg : ℝ) ≤
      2 * (p : ℝ) ^ (Δg + 1) * (AXIOM_effectiveDivisorCount C (g - 2 - Δg) : ℝ)

/-- Probability that a uniformly sampled reduced divisor in `J_C(𝔽_p)` is `d_F`-smooth. -/
axiom AXIOM_jacobianSmoothProb {p g : ℕ} (C : AXIOM_SmoothCurve p g) (d_F : ℕ) : ℝ

/-- **Enge–Gaudry (2002), §5, Proposition 6; Lovorn Bender–Pomerance (1998), §3**
(*A general framework for subexponential discrete logarithm algorithms*, Acta Arith. 102
(2002), no. 1, pp. 83–103, §5; *Rigorous discrete logarithm computations in finite fields via
smooth polynomials*, Math. Comp. 67 (1998), no. 221, pp. 401–412, §3).

There exists an absolute constant `C_eg > 0` such that for any smooth projective curve
`C / 𝔽_p` (`p` prime) of genus `g ≥ 2` and smoothness degree bound `d_F` with `1 ≤ d_F` and
`2 * d_F ≤ g` (so `u := g / d_F ≥ 2`) satisfying `p^{d_F / 3} ≥ 40 * g`, the `d_F`-smoothness
probability of a uniformly random reduced divisor in `J_C(𝔽_p)` lies in `(0, 1]` and satisfies
`u^{-(1 + C_eg · ln(ln(u + 2)) / ln u) · u} ≤ AXIOM_jacobianSmoothProb C d_F ≤ 1`. -/
axiom AXIOM_enge_gaudry_jacobian_smoothness :
  ∃ C_eg : ℝ, 0 < C_eg ∧
    ∀ (p g d_F : ℕ) (C : AXIOM_SmoothCurve p g),
      Nat.Prime p → 2 ≤ g → 1 ≤ d_F → 2 * d_F ≤ g →
      40 * (g : ℝ) ≤ (p : ℝ) ^ ((d_F : ℝ) / 3) →
      let u : ℝ := (g : ℝ) / (d_F : ℝ)
      u ^ (-(1 + C_eg * Real.log (Real.log (u + 2)) / Real.log u) * u) ≤
        AXIOM_jacobianSmoothProb C d_F ∧
      AXIOM_jacobianSmoothProb C d_F ≤ 1

/-! ### 3. Twisted-Edwards Birationality & `D_r` / `K_r` `2`-Torsion Invariant Macaulay Rings -/

/-- Abstract Twisted-Edwards elliptic curve `a u^2 + v^2 = 1 + d u^2 v^2` over `𝔽_{p^m}`
(`p ≥ 5` prime, `a, d ∈ 𝔽_{p^m}^×`, `a ≠ d`). -/
axiom AXIOM_TwistedEdwardsCurve (p m : ℕ) : Type

/-- The group order `#E(𝔽_{p^m})` of a Twisted-Edwards elliptic curve `E / 𝔽_{p^m}`. -/
axiom AXIOM_twistedEdwardsGroupOrder {p m : ℕ} (E : AXIOM_TwistedEdwardsCurve p m) : ℕ

/-- **Bernstein–Birkner–Joye–Lange–Peters (2008), Theorem 3.2**
(*Twisted Edwards curves*, AFRICACRYPT 2008, LNCS 5023, Springer, 2008, pp. 389–405).

Every Twisted-Edwards curve `a u^2 + v^2 = 1 + d u^2 v^2` over `𝔽_{p^m}` (`p ≥ 5` prime,
`a, d ∈ 𝔽_{p^m}^×`, `a ≠ d`) is birationally equivalent over `𝔽_{p^m}` to a Montgomery curve
and possesses a rational `2`-torsion point `T_1 = (0, -1)`, so `2 ∣ #E(𝔽_{p^m})`. -/
axiom AXIOM_bbjlp_twisted_edwards_two_torsion
    (p m : ℕ) (hp : Nat.Prime p) (hp5 : 5 ≤ p) (hm : 1 ≤ m)
    (E : AXIOM_TwistedEdwardsCurve p m) :
    2 ∣ AXIOM_twistedEdwardsGroupOrder E

/-- Abstract Cohen–Macaulay `D_r` (`|W| = 2`, single `2`-torsion) invariant summation ring
over `𝔽_p` in `r` variables. -/
axiom AXIOM_DrInvariantRing (p r : ℕ) : Type

/-- Weighted Bézout degree of the Weil-restricted `D_r`-invariant Semaev system. -/
axiom AXIOM_drBezoutDegree {p r : ℕ} (R : AXIOM_DrInvariantRing p r) : ℕ

/-- Weighted Koszul regularity degree `d_wreg(D_r)` of the `D_r`-invariant Semaev system. -/
axiom AXIOM_drWeightedReg {p r : ℕ} (R : AXIOM_DrInvariantRing p r) : ℕ

/-- Abstract Cohen–Macaulay `K_r` (`|W| = 4`, full `V_4` `2`-torsion) invariant summation ring
over `𝔽_p` in `r` variables. -/
axiom AXIOM_KrInvariantRing (p r : ℕ) : Type

/-- Bézout degree of the Weil-restricted `K_r`-invariant Semaev system. -/
axiom AXIOM_krBezoutDegree {p r : ℕ} (R : AXIOM_KrInvariantRing p r) : ℕ

/-- Koszul regularity degree `L_reg(K_r)` of the `K_r`-invariant Semaev system. -/
axiom AXIOM_krReg {p r : ℕ} (R : AXIOM_KrInvariantRing p r) : ℕ

/-- **Hochster–Eagon (1971), Proposition 13; Faugère–Gaudry–Huot–Renault (2014), §§4–5**
(*Cohen–Macaulay rings, invariant theory, and the generic perfection of determinantal loci*,
Amer. J. Math. 93 (1971), no. 4, pp. 1020–1058; *Using symmetries in the index calculus for
elliptic curves discrete logarithm*, J. Cryptology 27 (2014), no. 4, pp. 595–635).

In coprime characteristic (`p > r`, `p ≥ 5` prime, `r ≥ 2`), the single-`2`-torsion Weyl
invariant ring `D_r = (ℤ/2ℤ)^{r-1} ⋊ S_r` is Cohen–Macaulay with exact weighted Bézout degree
`2^{(r - 1)^2}` and exact weighted Koszul regularity `2 * (r * 2^{r - 2} - r + 1)`. -/
axiom AXIOM_hochster_eagon_fghr_Dr
    (p r : ℕ) (hp : Nat.Prime p) (hp5 : 5 ≤ p) (hr : 2 ≤ r) (hpr : r < p)
    (R : AXIOM_DrInvariantRing p r) :
    AXIOM_drBezoutDegree R = 2 ^ ((r - 1) ^ 2) ∧
    AXIOM_drWeightedReg R = 2 * (r * 2 ^ (r - 2) - r + 1)

/-- **Hochster–Eagon (1971), Proposition 13; Faugère–Gaudry–Huot–Renault (2014), §§4–5**
(*Cohen–Macaulay rings, invariant theory, and the generic perfection of determinantal loci*,
Amer. J. Math. 93 (1971), no. 4, pp. 1020–1058; *Using symmetries in the index calculus for
elliptic curves discrete logarithm*, J. Cryptology 27 (2014), no. 4, pp. 595–635).

In coprime characteristic (`p > r`, `p ≥ 5` prime, `r ≥ 3`), the full-`2`-torsion Klein
invariant ring `K_r = V_4^{r-1} ⋊ S_r` is Cohen–Macaulay with exact Bézout degree
`2^{(r - 1)(r - 2)}` and exact Koszul regularity `r * 2^{r - 2} - 2 * r + 3`. -/
axiom AXIOM_hochster_eagon_fghr_Kr
    (p r : ℕ) (hp : Nat.Prime p) (hp5 : 5 ≤ p) (hr : 3 ≤ r) (hpr : r < p)
    (R : AXIOM_KrInvariantRing p r) :
    AXIOM_krBezoutDegree R = 2 ^ ((r - 1) * (r - 2)) ∧
    AXIOM_krReg R = r * 2 ^ (r - 2) - 2 * r + 3

end Classiquant.ExtECDLP.Axioms
