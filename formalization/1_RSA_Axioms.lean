import «0_Prelude»
import Mathlib.Data.ZMod.Basic
import Mathlib.Data.Matrix.Mul
import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Analysis.SpecialFunctions.Log.Base
import Mathlib.NumberTheory.PrimeCounting

/-!
# ClassiQuant Folder `1` — Verified RSA / GNFS Literature Axioms (`1_RSA_Axioms`)

**Folder `1` Discipline (`*_Axioms` layer — see `formalization/ROADMAP.md`):**
- Zero proofs (`theorem`, `lemma`, `example`, or `by` blocks).
- Zero `HEURISTIC_*` declarations (all unproven `RSA-2048` smoothness/SGE/ASIC model
  assumptions are strictly isolated in `2_RSA_Heuristics.lean`).
- Every `AXIOM_*` declaration represents a published theorem in the mathematical literature
  not yet formalized in Mathlib `v4.33.1`, accompanied by an explicit citation, and every
  runtime bound constrains an explicit uninterpreted cost function (never a vacuous `∃ T`).

## Contents (Consumed by Folder `3`: `3_RSA`)
1. **Montgomery (1994):** Iterative ideal-reduction algebraic square-root bit-complexity.
2. **Coppersmith (1994) & Kaltofen (1995):** Block Wiedemann over `𝔽₂` minimal generator existence.
3. **Thomé (2002):** Subquadratic `lingen` bit-complexity for Block Wiedemann over `𝔽₂`.
4. **Bernstein (2004, 2008):** Scaled remainder-tree batch smoothness bit-complexity.
5. **Dickman (1930), Alladi (1982), Hildebrand–Tenenbaum (1993), Marsaglia–Zaman–Marsaglia (1989):**
   Dickman's `ρ(u)` function, log-concavity (`-log₂ ρ(u)` convexity), and certified values.
6. **Rosser–Schoenfeld (1962):** Explicit `π(n)` upper and lower bounds for `n ≥ 17`.
-/

namespace Classiquant.RSA.Axioms

/-! ### 1. GNFS Algebraic Square Root (Montgomery 1994) -/

/-- Specification of a GNFS algebraic square-root instance in a degree-`deg` number field
with `numRelations` smooth relations of coefficient height at most `coeffHeight`. -/
structure AlgebraicSqrtSpec where
  deg : ℕ
  numRelations : ℕ
  coeffHeight : ℕ
  hdeg : 1 ≤ deg
  hR : 1 ≤ numRelations
  hH : 2 ≤ coeffHeight

/-- Exact deterministic bit-operation cost of Montgomery's (1994) iterative ideal-reduction
algebraic square-root algorithm on an `AlgebraicSqrtSpec` instance. -/
axiom AXIOM_montgomerySqrtBitOps : AlgebraicSqrtSpec → ℝ

/-- **Montgomery (1994), §§2–5** (*Square roots of products of algebraic numbers*,
in *Mathematics of Computation 1943–1993: A Half-Century of Computational Mathematics*,
Proc. Sympos. Appl. Math., Vol. 48, AMS, 1994, pp. 567–571).

Given a GNFS algebraic square-root instance in a number field of degree `d ≥ 1` with
`R ≥ 1` relations of height at most `H ≥ 2`, Montgomery's iterative ideal-reduction
square-root algorithm runs in non-negative bit-operation cost `AXIOM_montgomerySqrtBitOps spec`
bounded by `C * d^3 * R * (log₂ (R + 2))^2 * log₂ (H + 2)` for an absolute constant `C > 0`. -/
axiom AXIOM_montgomery_sqrt_bit_complexity :
  ∃ C : ℝ, 0 < C ∧
    ∀ (spec : AlgebraicSqrtSpec),
      0 ≤ AXIOM_montgomerySqrtBitOps spec ∧
      AXIOM_montgomerySqrtBitOps spec ≤
        C * (spec.deg : ℝ) ^ 3 * (spec.numRelations : ℝ) *
          (Real.logb 2 ((spec.numRelations : ℝ) + 2)) ^ 2 *
          Real.logb 2 ((spec.coeffHeight : ℝ) + 2)

/-! ### 2. Bit-Packed `𝔽₂` Block Wiedemann (Coppersmith 1994; Kaltofen 1995; Thomé 2002) -/

/-- Blocking parameters `(N, m, n, k)` for Asymmetric Block Wiedemann over `𝔽₂`:
an `N × N` matrix over `ZMod 2`, projection widths `m ≥ n ≥ k ≥ 1`. -/
structure BlockWiedemannParams where
  N : ℕ
  m : ℕ
  n : ℕ
  k : ℕ
  hN : 1 ≤ N
  hm : 1 ≤ m
  hn : 1 ≤ n
  hk : 1 ≤ k
  hkn : k ≤ n
  hnm : n ≤ m

/-- **Coppersmith (1994), §§2–6; Kaltofen (1995), Theorem 1 & §3**
(*Solving homogeneous linear equations over GF(2) via block Wiedemann algorithm*,
Math. Comp. 62 (1994), no. 205, pp. 333–350; *Analysis of Coppersmith's block Wiedemann
algorithm for the parallel solution of sparse linear systems*, Math. Comp. 64 (1995),
no. 210, pp. 777–806).

For any `N × N` matrix `M` over `𝔽₂`, blocking parameters `p`, and projection matrices
`X : 𝔽₂^{N × m}` and `Y : 𝔽₂^{N × n}`, there exists a degree `D ≤ ⌈N / n⌉` and a nonzero
vector polynomial `f(z) = ∑_{j=0}^{D} f_j z^j` (`f_j : Fin n → ZMod 2`) annihilating the
block Krylov sequence `A_i = Xᵀ M^i Y` for all `i : ℕ`. -/
axiom AXIOM_coppersmith_kaltofen_block_wiedemann_generator
    (p : BlockWiedemannParams)
    (M : Matrix (Fin p.N) (Fin p.N) (ZMod 2))
    (X : Matrix (Fin p.N) (Fin p.m) (ZMod 2))
    (Y : Matrix (Fin p.N) (Fin p.n) (ZMod 2)) :
    ∃ (D : ℕ) (f : Fin (D + 1) → (Fin p.n → ZMod 2)),
      D ≤ (p.N + p.n - 1) / p.n ∧
      (∃ j : Fin (D + 1), f j ≠ 0) ∧
      (∀ i : ℕ,
        (∑ j : Fin (D + 1), (X.transpose * (M ^ (i + j.val)) * Y).mulVec (f j)) = 0)

/-- Exact deterministic bit-operation cost of Thomé's (2002) matrix half-GCD (`lingen`)
step over `𝔽₂` on `BlockWiedemannParams`. -/
axiom AXIOM_thomeLingenBitOps : BlockWiedemannParams → ℝ

/-- **Thomé (2002), Theorem 3.3 & §4**
(*Subquadratic computation of vector generating polynomials and improvement of the block
Wiedemann algorithm*, J. Symbolic Comput. 33 (2002), no. 5, pp. 757–775).

Over `𝔽₂`, given the block Krylov sequence `A₀, …, A_{L₁}` (`L₁ = ⌈N/m⌉ + ⌈N/n⌉`) for
blocking parameters `p`, Thomé's deterministic matrix half-GCD (`lingen`) algorithm computes
the matrix linear generator in non-negative bit-operation cost `AXIOM_thomeLingenBitOps p`
bounded by `C * m * (m + n) * N * (log₂ (N + 2))^2` for an absolute constant `C > 0`. -/
axiom AXIOM_thome_lingen_bit_complexity :
  ∃ C : ℝ, 0 < C ∧
    ∀ (p : BlockWiedemannParams),
      0 ≤ AXIOM_thomeLingenBitOps p ∧
      AXIOM_thomeLingenBitOps p ≤
        C * (p.m : ℝ) * ((p.m : ℝ) + (p.n : ℝ)) * (p.N : ℝ) *
          (Real.logb 2 ((p.N : ℝ) + 2)) ^ 2

/-! ### 3. Scaled Remainder-Tree Batch Smoothness (Bernstein 2004, 2008) -/

/-- Parameters for Bernstein's scaled remainder-tree batch smoothness algorithm:
smoothness bound `B ≥ 2`, prime-product bit-length `K ≥ 1`, batch size `M ≥ 1`,
and maximum candidate bit-length `w ≥ 1` with `K ≤ M * w`. -/
structure BatchSmoothnessSpec where
  B : ℕ
  K : ℕ
  M : ℕ
  w : ℕ
  hB : 2 ≤ B
  hK : 1 ≤ K
  hM : 1 ≤ M
  hw : 1 ≤ w
  hbatch : K ≤ M * w

/-- Exact deterministic bit-operation cost of Bernstein's (2004) scaled remainder-tree
batch smoothness algorithm on a `BatchSmoothnessSpec` instance. -/
axiom AXIOM_bernsteinBatchBitOps : BatchSmoothnessSpec → ℝ

/-- **Bernstein (2004), §2**
(*How to find smooth parts of integers*, preprint `https://cr.yp.to/factorization/smoothparts-20040510.pdf`,
2004; scaled remainder-tree foundation also in *Fast multiplication and its applications*,
in *Algorithmic Number Theory: Lattices, Number Fields, Curves and Cryptography*,
MSRI Publications, Vol. 44, Cambridge Univ. Press, 2008, pp. 325–384, §§18–20).

Given a batch of `M` positive integers each of bit-length at most `w` and a smoothness
bound `B` whose prime product `∏_{p ≤ B} p` has bit-length `K ≤ M * w`, Bernstein's
product-tree and scaled-remainder-tree algorithm decides `Classiquant.Prelude.IsSmooth B xᵢ`
(and extracts the exact `B`-smooth part) for every candidate in the batch deterministically in
non-negative bit-operation cost `AXIOM_bernsteinBatchBitOps spec` bounded by
`C * M * w * log₂(K + 2) * log₂(log₂(K + 4) + 2) * log₂(K / w + 2)` for an absolute `C > 0`. -/
axiom AXIOM_bernstein_batch_smoothness_complexity :
  ∃ C : ℝ, 0 < C ∧
    ∀ (spec : BatchSmoothnessSpec),
      0 ≤ AXIOM_bernsteinBatchBitOps spec ∧
      AXIOM_bernsteinBatchBitOps spec ≤
        C * (spec.M : ℝ) * (spec.w : ℝ) *
          Real.logb 2 ((spec.K : ℝ) + 2) *
          Real.logb 2 (Real.logb 2 ((spec.K : ℝ) + 4) + 2) *
          Real.logb 2 ((spec.K : ℝ) / (spec.w : ℝ) + 2)

/-! ### 4. Dickman's `ρ` Function (Dickman 1930; Alladi 1982; Marsaglia–Zaman–Marsaglia 1989) -/

/-- **Dickman (1930)** (*On the frequency of numbers containing prime factors of a certain
relative magnitude*, Ark. Mat. Astron. Fys. 22A (1930), no. 10, pp. 1–14).

Dickman's continuous function `ρ : ℝ → ℝ`, uniquely determined on `[0, ∞)` by `ρ(u) = 1`
for `0 ≤ u ≤ 1` and the delay-differential equation `u * ρ'(u) = -ρ(u - 1)` for `u > 1`. -/
axiom AXIOM_dickmanRho : ℝ → ℝ

/-- The base-2 negative logarithm `f(u) := -log₂(ρ(u))` of Dickman's function. -/
noncomputable def dickmanCost (u : ℝ) : ℝ :=
  -Real.logb 2 (AXIOM_dickmanRho u)

/-- **Dickman (1930); Hildebrand–Tenenbaum (1993), §2**: `ρ(u) > 0` for all `u ≥ 0`. -/
axiom AXIOM_dickmanRho_pos : ∀ u : ℝ, 0 ≤ u → 0 < AXIOM_dickmanRho u

/-- **Alladi (1982), §2; Hildebrand–Tenenbaum (1993), §2**
(*The Turán–Kubilius inequality for integers without large prime factors*, J. Reine Angew.
Math. 335 (1982), pp. 180–196; *Integers without large prime factors*, J. Théor. Nombres
Bordeaux 5 (1993), no. 2, pp. 411–484).

Dickman's function `ρ(u)` is log-concave on `[1, ∞)`, equivalently `dickmanCost u = -log₂(ρ(u))`
is convex on `[1, ∞)`. -/
axiom AXIOM_dickmanCost_convex :
  ∀ u v t : ℝ, 1 ≤ u → 1 ≤ v → 0 ≤ t → t ≤ 1 →
    dickmanCost ((1 - t) * u + t * v) ≤ (1 - t) * dickmanCost u + t * dickmanCost v

/-- **Marsaglia–Zaman–Marsaglia (1989), §§2–4 & Tables**
(*Numerical solution of some classical differential-difference equations*, Math. Comp. 53
(1989), no. 187, pp. 191–201; see also Bach–Peralta, Math. Comp. 65 (1996), no. 216,
pp. 1701–1715).

Certified numerical enclosures of `dickmanCost u = -log₂(ρ(u))` at `u ∈ {5, 6, 7, 8, 9}`
derived from Marsaglia–Zaman–Marsaglia's high-precision Taylor series for `ρ(u)`
(`-log₂ ρ(5..9) ≈ 11.4610, 15.6351, 20.1249, 24.8830, 29.8741`), each accurate within `2 × 10⁻³`. -/
axiom AXIOM_dickmanCost_certified_values :
  |dickmanCost 5 - (11461 : ℝ) / 1000| ≤ (2 : ℝ) / 1000 ∧
  |dickmanCost 6 - (15635 : ℝ) / 1000| ≤ (2 : ℝ) / 1000 ∧
  |dickmanCost 7 - (20125 : ℝ) / 1000| ≤ (2 : ℝ) / 1000 ∧
  |dickmanCost 8 - (24883 : ℝ) / 1000| ≤ (2 : ℝ) / 1000 ∧
  |dickmanCost 9 - (29874 : ℝ) / 1000| ≤ (2 : ℝ) / 1000

/-! ### 5. Explicit Prime-Counting Bounds (Rosser–Schoenfeld 1962) -/

/-- **Rosser–Schoenfeld (1962), Theorem 1, Corollary 1, eqs. (3.5)–(3.6)**
(*Approximate formulas for some functions of prime numbers*, Illinois J. Math. 6 (1962),
no. 1, pp. 64–94).

For every integer `n ≥ 17`, the prime-counting function `π(n) = Nat.primeCounting n` satisfies
`n / ln n < π(n) < 1.25506 * n / ln n`. -/
axiom AXIOM_rosser_schoenfeld_primeCounting :
  ∀ n : ℕ, 17 ≤ n →
    (n : ℝ) / Real.log (n : ℝ) < (Nat.primeCounting n : ℝ) ∧
    (Nat.primeCounting n : ℝ) < ((125506 : ℝ) / 100000) * ((n : ℝ) / Real.log (n : ℝ))

end Classiquant.RSA.Axioms
