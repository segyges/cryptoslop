import Mathlib.Data.Nat.Prime.Basic
import Mathlib.Data.ZMod.Basic
import Mathlib.Data.Fintype.Pi
import Mathlib.Data.Fintype.Card

/-!
# ClassiQuant Folder `5` — Explicitly Flagged Unproven Heuristics for `G1`-NFS (`5_G1_NFS_Heuristics`)

**Folder `5` Discipline (`*_Heuristics` layer — see `formalization/ROADMAP.md` & Branch `36`):**
- Zero proofs (`theorem`, `lemma`, `example`, or `by` blocks).
- Zero `AXIOM_*` declarations.
- Flat declarations only: minimal type/structure specifications and **UNPROVEN** heuristic
  declarations prefixed `HEURISTIC_`, so `#print axioms` transparently surfaces every unproven
  dependency in downstream derivations (`6_G1_NFS_Relations`).

## Scope (Branch `36` — Exact Isolation of `H_sign`)
In Branch `36`, both:
1. Mixed-radix `G1`-NFS / `G1`-MNFS relation collection at the exact heuristic constants
   `c_GNFS = (64/9)^(1/3) ≈ 1.9230` and `c_MNFS = (1/3)(92 + 26√13)^(1/3) ≈ 1.9019`
   (Branch `36`, Theorems 1.2–1.3), and
2. Algebraic squareness (`H_split` Issue A) via Stark (1974) + `G1` + Lagarias–Odlyzko (1977)
   without Hecke ERH (Branch `36`, Theorem 2.1)

are proved in `6_G1_NFS_Relations` using **zero** `HEURISTIC_*` assumptions.

By Branch `36`, Theorem 2.2(1), the residual square-root sign map
`σ : ker_{𝔽₂}(M_aug) → μ₂(N) / {±1}` is an exact group homomorphism, isolating the **sole**
remaining unproven heuristic for full Las Vegas factoring in Branch `36`:
- `HEURISTIC_H_sign_nontrivial_congruence` (`H_sign`): non-degeneracy of the congruence-of-squares
  sign map (`σ ≢ 1`), yielding `X(v) ≢ ±Y(v) (mod N)` with probability `≥ 1/2` across uniformly
  random kernel vectors `v ∈ ker_{𝔽₂}(M_aug) ≅ 𝔽₂^k`.
-/

namespace Classiquant.G1NFS.Heuristics

/-- An odd composite natural number `N ≥ 15` having at least two distinct prime factors
(`ω(N) ≥ 2`), matching the standing factoring target hypothesis of Branch `36` (`T12`). -/
structure OddCompositeFactoringTarget (N : ℕ) : Prop where
  ge_fifteen : 15 ≤ N
  odd : N % 2 = 1
  two_distinct_primes : ∃ p q : ℕ, Nat.Prime p ∧ Nat.Prime q ∧ p ≠ q ∧ p ∣ N ∧ q ∣ N

/-- A pair `(x, y)` in `ZMod N` is a non-trivial congruence of squares modulo `N` if
`x ^ 2 = y ^ 2` in `ZMod N` while `x ≠ y` and `x ≠ -y` (so `gcd((x - y).val, N)` splits `N`). -/
abbrev IsNontrivialSquareCongruence (N : ℕ) (x y : ZMod N) : Prop :=
  x ^ 2 = y ^ 2 ∧ x ≠ y ∧ x ≠ -y

/-- Congruence-of-squares output of the `G1`-unconditional NFS/MNFS augmented kernel
`ker_{𝔽₂}(M_aug) ≅ (Fin k → ZMod 2)` modulo `N` satisfying `H_sign` (Branch `36`, Theorem 2.2(1)):
- `X`, `Y`: rational-side and algebraic-side square roots modulo `N` indexed by kernel vectors.
- `congruence`: every kernel vector `v` yields `X(v)^2 = Y(v)^2` in `ZMod N`.
- `nontrivial_exists`: minimal non-degeneracy (`σ ≢ 1`), i.e., some kernel vector yields
  `X(v) ≠ ±Y(v)` in `ZMod N`.
- `splitting_prob_ge_half`: at least half of the `2^k` kernel vectors yield a non-trivial
  congruence of squares (`Pr_v[X(v) ≢ ±Y(v) (mod N)] ≥ 1/2`). -/
structure HSignKernelWitness (N k : ℕ) where
  X : (Fin k → ZMod 2) → ZMod N
  Y : (Fin k → ZMod 2) → ZMod N
  congruence : ∀ v : Fin k → ZMod 2, (X v) ^ 2 = (Y v) ^ 2
  nontrivial_exists : ∃ v : Fin k → ZMod 2, IsNontrivialSquareCongruence N (X v) (Y v)
  splitting_prob_ge_half :
    2 ^ k ≤
      2 * ((Finset.univ : Finset (Fin k → ZMod 2)).filter
        (fun v => IsNontrivialSquareCongruence N (X v) (Y v))).card

/-- **UNPROVEN HEURISTIC** (`H_sign`, Branch `36`, Theorem 2.2(1) — NOT an unconditionally proved
theorem):

For any odd composite `N ≥ 15` with at least two distinct prime factors (`ω(N) ≥ 2`) and any
positive augmented-kernel dimension `k ≥ 1`, the congruence-of-squares sign homomorphism
`σ : ker_{𝔽₂}(M_aug) → μ₂(N) / {±1}` produced by the `G1`-unconditional mixed-radix NFS/MNFS
pipeline (Theorems 1.3 & 2.1) is non-trivial (`σ ≢ 1`), so a uniformly random kernel vector
`v ∈ 𝔽₂^k` satisfies `X(v)^2 ≡ Y(v)^2 (mod N)` with `X(v) ≢ ±Y(v) (mod N)` with probability
at least `1/2`.

This is the **sole** unproven heuristic required for full `G1`-NFS / `G1`-MNFS factoring at
`L_N[1/3, 1.9230]` and `L_N[1/3, 1.9019]`; relation collection and algebraic squareness are
proved in `6_G1_NFS_Relations` using `G1` alone. Prefixed `HEURISTIC_` per
`formalization/ROADMAP.md` so `#print axioms` transparently surfaces this unproven dependency. -/
axiom HEURISTIC_H_sign_nontrivial_congruence
    (N k : ℕ)
    (hN : OddCompositeFactoringTarget N)
    (hk : 1 ≤ k) :
    HSignKernelWitness N k

end Classiquant.G1NFS.Heuristics
