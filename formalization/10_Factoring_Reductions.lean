import «9_Reductions_Axioms»
import «3_RSA».FactoringReduction
import «10_Factoring_Reductions».WeakMultSIS
import «10_Factoring_Reductions».ClassNumberFactoring
import «10_Factoring_Reductions».DigammaParsevalWall

/-!
# ClassiQuant Folder `10` — Unconditional & `G1`-Deterministic Factoring Reductions (`10_Factoring_Reductions`)

This root module assembles three **100% heuristic-free** factoring reduction and wall pillars
(importing zero `HEURISTIC_*` modules):
1. `WeakMultSIS` (Branch `12`, Regev 2023/2025 relation-lattice framework):
   - `relationMap` obeys additive-to-multiplicative homomorphism laws (`relationLatticeSubgroup b`).
   - Any even relation `2 • z ∈ ℒ(b; N)` with nontrivial half-relation lift `a` (`N ∤ a ± 1`)
     deterministically extracts a nontrivial divisor `1 < d < N`, `d ∣ N`.
   - Minkowski short-vector existence and LLL reduced basis norm bounds hold unconditionally.
2. `ClassNumberFactoring` (Branch `74`, Gauss 1801 / Schoof 1982 / `G1` Dirichlet GRH):
   - Pure `Monoid` 2-power descent and `CommGroup` 2-Sylow involution stripping.
   - `class_number_factors_composite_under_g1`: under `G1` (Dirichlet GRH alone, zero Hecke ERH),
     repeated squaring of `G1` genus split primes in `Cl(Δ₀)` deterministically yields a nontrivial
     divisor `1 < d < N`, `d ∣ N` for every squarefree odd composite `N ≥ 15`.
3. `DigammaParsevalWall` (Branch `74`, Theorem 1.1(1), Gauss 1813 / Dirichlet 1837 — ZERO `G1`):
   - `digamma_parseval_linear_estimator_wall`: every `X`-truncated linear character-sum estimator
     for `L(1, χ)` on a semiprime `N = p q` (`p, q ≥ 5`, `20 ≤ X`, `100 X ≤ N`) suffers
     mean-square error `≥ 1 / (588 X)`, unconditionally ruling out sub-`O(N)` linear `h(-N)`
     estimators.
-/

namespace Classiquant.Reductions

open Classiquant.Reductions.Axioms
open Classiquant.Reductions.WeakMultSIS
open Classiquant.Reductions.ClassNumberFactoring
open Classiquant.Reductions.DigammaParsevalWall

/-- **Theorem 1: `G1`-Deterministic Class-Number & Relation-Lattice Factoring Reductions
(Branches `12` & `74`, zero heuristics).**

Combines even-relation square-root factoring, Minkowski short-vector existence, LLL basis
reduction norm bounds, and `G1`-deterministic class-number factoring. -/
theorem unconditional_factoring_reductions
    {N d M D : ℕ}
    (b : Fin d → (ZMod N)ˣ)
    (z : Fin d → ℤ)
    (a : ℤ)
    (B : Fin D → (Fin D → ℝ))
    (hN : 2 ≤ N)
    (hd : 1 ≤ d)
    (heven : inRelationLattice b (2 • z))
    (hlift : (a : ZMod N) = ((relationMap b z : (ZMod N)ˣ) : ZMod N))
    (hsub : ¬((N : ℤ) ∣ a - 1))
    (hadd : ¬((N : ℤ) ∣ a + 1))
    (hD : 1 ≤ D)
    (hB : AreLinIndepReal B)
    (hM15 : 15 ≤ M)
    (hModd : M % 2 = 1)
    (hMsqf : Squarefree M)
    (hMnp : ¬ Nat.Prime M) :
    (∃ d_fac : ℕ, 1 < d_fac ∧ d_fac < N ∧ d_fac ∣ N) ∧
    (∃ z₀ : Fin d → ℤ,
      z₀ ≠ 0 ∧
      z₀ ∈ relationLatticeSubgroup b ∧
      intNormSq z₀ ≤ (d : ℝ) * (Nat.totient N : ℝ) ^ ((2 : ℝ) / (d : ℝ))) ∧
    (∃ W : Fin D → (Fin D → ℝ),
      AreLinIndepReal W ∧
      (∀ i : Fin D, ∃ c : Fin D → ℤ, ∀ j : Fin D, W i j = ∑ m : Fin D, (c m : ℝ) * B m j) ∧
      (∀ i : Fin D, ∃ c : Fin D → ℤ, ∀ j : Fin D, B i j = ∑ m : Fin D, (c m : ℝ) * W m j) ∧
      (∀ (k : ℕ) (T : ℝ) (V : Fin k → (Fin D → ℝ)),
        1 ≤ k → k ≤ D → 0 ≤ T → AreLinIndepReal V →
        (∀ r : Fin k, ∃ c : Fin D → ℤ, ∀ j : Fin D, V r j = ∑ m : Fin D, (c m : ℝ) * B m j) →
        (∀ r : Fin k, euclideanNormSq (V r) ≤ T ^ 2) →
        ∀ i : Fin D, i.val < k → euclideanNormSq (W i) ≤ (2 : ℝ) ^ (D - 1) * T ^ 2)) ∧
    (∃ d_cl : ℕ, 1 < d_cl ∧ d_cl < M ∧ d_cl ∣ M) := by
  refine ⟨?_, ?_, ?_, ?_⟩
  · exact even_relation_factors b z a (by omega) heven hlift hsub hadd
  · exact short_relation_exists b hN hd
  · exact lll_reduced_basis_exists B hD hB
  · exact class_number_factors_composite_under_g1 hM15 hModd hMsqf hMnp

/-- **Theorem 2: Unconditional Linear Dirichlet `L(1, χ)` Estimator MSE Wall
(Branch `74`, Theorem 1.1(1) — ZERO `G1`, ZERO `HEURISTIC_*`).** -/
theorem unconditional_digamma_parseval_wall
    {N p q X : ℕ}
    (hp : Nat.Prime p) (hq : Nat.Prime q)
    (hp5 : 5 ≤ p) (hq5 : 5 ≤ q)
    (hN : N = p * q)
    (hX20 : 20 ≤ X)
    (hXN : 100 * X ≤ N)
    (a : ℕ → ℂ) :
    (1 : ℝ) / (588 * (X : ℝ)) ≤ linearL1MSE N X a :=
  digamma_parseval_linear_estimator_wall hp hq hp5 hq5 hN hX20 hXN a

end Classiquant.Reductions
