# `formalization-v3` — Public-Input-Only Gate-Level Proof of the RSA-2048 GNFS Bound

Lean 4 (`leanprover/lean4:v4.30.0-rc2` + Mathlib `v4.30.0-rc2`) formalization of the RSA-2048
General Number Field Sieve (GNFS) primitive 1-bit gate bounds (`≤ 2^98` idealized,
`ops^10 ≤ 2^987` / `≤ 2^98.7` yield-penalized, and `≤ 2^101` SGE-free unfiltered) on
**public-input-only circuits** (`alg : Bits → Costed Bits` receiving **only** `toBits 2048 N`),
inhabiting `V3.Verify.IsPublicInputFactoringBound` in [`Verify.lean`](./Verify.lean):

- **Zero `axiom` declarations** (`#guard_msgs in #print axioms` locks every theorem to standard
  Lean core `[propext, Classical.choice, Quot.sound]`),
- **Zero `sorry` / `admit` / `unsafe` / `native_decide`**, `warningAsError = true`,
- **Zero witness smuggling & zero discarded `let _ ←` work:** `Costed.mk` is `private` inside
  `1_CostModel.lean`; every stage consumes the previous stage's `.val` output from `toBits 2048 N`
  down to `gcd(|X - Y|, N)`,
- **100% unconditional gate-count bounds:** `ops_gnfsFactorIdealized_le` (`≤ 2^98`),
  `ops_gnfsFactorYieldPenalized_le` (`≤ 50 * 2^93`, `ops^10 ≤ 2^987`), and
  `ops_gnfsFactorUnfiltered_le` (`≤ 2^101`) hold unconditionally for **every** `nBits : Bits`,
- **All unproved assumptions isolated in [`3_Assumptions.lean`](./3_Assumptions.lean)** and
  explicitly separated into Category I (`OpenGNFSHeuristics`) vs. Category II
  (`TextbookSubroutineCompleteness`).

## What Is Proved Unconditionally vs. Assumed in `3_Assumptions.lean`

### Proved 100% Unconditionally in Lean
1. **Primitive Gate Cost Model & Exact Gate Budgets (`1_CostModel`, `2_GNFS`..`2d_Sqrt`, `4_MainTheorem`):**
   Every arithmetic and linear-algebra primitive (ripple-carry add/sub, carry-split Karatsuba
   multiplication `≤ 15 * 3^r`, restoring `divModBits`, bounded Euclidean `gcdBits`, `modMulBits`,
   `modPowBits`, two-sided sieve passes, SGE / raw `𝔽₂` Scalar Wiedemann, degree-6 polynomial
   Karatsuba multiplication modulo `f̂(y)`, `Poly6` product tree, `2`-adic Newton/Hensel lifting,
   and Horner evaluation modulo `N`) is built strictly out of the six 1-bit gates (`XOR`, `AND`,
   `OR`, `NOT`, `MUX`, `fullAdder`), with unconditional gate bounds summing to `≤ 2^98`,
   `≤ 2^98.7`, and `≤ 2^101`.
2. **Base-`2^292` Polynomial Selection & Irreducibility over `ℚ` and `𝔽₂` (`2_GNFS`):**
   `selectIrredPolyCosted` adjusts base-`2^292` digits so `∑ f_i (2^292)^i = N` identically while
   forcing `f̂(y) ≡ y^6 + y^5 + 1 (mod 2)`. Using Gauss's Lemma in Mathlib, `f̂(y)` is proved
   unconditionally irreducible over `𝔽₂` (`f2_poly_X6_X5_1_irreducible`) and over `ℚ`
   (`mathlibHatPoly_irreducible_rat`), guaranteeing `evalF P a b ≠ 0` for all `b ≠ 0`
   (`evalF_ne_zero_of_irred`).
3. **Pass-2 Sieve Relation Soundness & Cofactor Primality (`2_GNFS`, `2b_Sieve`):**
   Every `RelationRecord` emitted by `sieveBoxRelationsCosted` is unconditionally proved to have
   coprime `(a, b)`, exact `|evalG P a b|` prime-power factorization, and duplicate-free `(a, b)`
   pairs (`sieveBoxRelationsCosted_valid`), with 1-large-prime cofactor primality proved via
   Mathlib's `Nat.minFac` (`cofactor_prime_of_lt_sq`).
4. **Zero-Parity `𝔽₂` Dependency Soundness → Even Cardinality & Exact Rational Square (`2c_LinAlg`):**
   Any non-empty output of `findZeroParityDepCosted` is gate-checked to have all column counts even,
   which unconditionally forces even cardinality `dep.length = 2 * h` (`h ≥ 1`, via constant column
   `0`) and exact integer rational squareness `prodRatVals P dep = U^2`
   (`even_dep_and_rat_square_of_zero_parity`, `findZeroParityDepCosted_sound`). In addition,
   `exists_even_zero_xorSum` proves unconditionally via `Fintype.card` pigeonhole over `𝔽₂` that
   any `numCols + 2` parity rows contain a non-empty even-cardinality zero-XOR subset.
5. **Congruence of Squares, Factor Extraction & CRT `50%` Kernel Equidistribution (`2_GNFS`, `2d_Sqrt`, `4_MainTheorem`, `5_SqrtNontriviality`):**
   `gnfs_square_congruence_direct`, `evalSignedPoly6ModNCosted_spec`,
   `evalHalfRatFactorsModNCosted_spec`, and `extractFactorW_spec` prove unconditionally that
   `gcd(|X - Y|, N)` outputs `d ∈ {p, q}` whenever `X ≢ ±Y (mod N)`; `5_SqrtNontriviality.lean`
   further proves `int_sq_eq_forces_trivial_mod`, `crt_nontrivial_iff_sign_xor`,
   `crtDiscrepancy_pm_mul_hom`, `f2_hom_exact_half` (exact `2^63 / 2^64 = 1/2` splitting across
   `𝔽₂^64` under `KernelCRTNonDegenerate`), and `crt_four_roots_two_nontrivial`.

### Collected in `3_Assumptions.lean` (`GNFSPublicInputHyp`)
1. **Category I — `OpenGNFSHeuristics` (Open Number Theory):**
   - `smooth_yield`: Existence of a non-empty duplicate-free set of `(2^fbPow, 2^lpPow)`-semismooth
     coprime pairs in the sieve box (Dickman–de Bruijn / Murphy yield heuristic).
   - `adleman_alg_square_and_crt_split`: On a verified zero-parity dependency, the algebraic product
     `∏ (f_6 a - b y)` is congruent modulo `f̂(y)` to `Γ(y)^2` for a Cauchy-bounded degree-`< 6`
     polynomial `Γ ∈ ℤ[y]` (Adleman's quadratic-character square-class heuristic), and
     `X_int = Γ(f_6 m)` and `Y_int = f_6^h U` satisfy `X_int ≢ ±Y_int (mod N)` (CRT sign split
     `H_sign`).
2. **Category II — `TextbookSubroutineCompleteness` (Standard Algorithm Convergence):**
   - `sieve_and_wiedemann_converge`: The deterministic two-sided threshold sieve + Scalar Wiedemann
     `𝔽₂` Krylov recurrence produces a non-empty verified zero-parity dependency (`≤ 2^45` rows).
   - `hensel_sqrt_converges`: When `∏ (f_6 a - b y) ≡ Γ(y)^2 (mod f̂(y))` for a Cauchy-bounded `Γ`,
     `2`-adic Newton/Hensel lifting (`henselSqrtPoly6Costed`) converges in `ℤ_2[y]/(f̂(y))` to
     either `+Γ` or `-Γ`.

## Modular File DAG

1. [`1_CostModel.lean`](./1_CostModel.lean): Locked `private Costed.mk` 1-bit gate monad and basic multi-bit arithmetic.
2. [`2_GNFS.lean`](./2_GNFS.lean): Modular arithmetic, `selectIrredPolyCosted`, `𝔽₂`/`ℚ` polynomial irreducibility, carry-split Karatsuba, and `gnfs_square_congruence_direct`.
3. [`2b_Sieve.lean`](./2b_Sieve.lean): Gate-level mod-30 wheel, FB root/hit streams, two-sided threshold sieve, bucket cofactors, and Pass-2 relation verification (`sieveBoxRelationsCosted`).
4. [`2c_LinAlg.lean`](./2c_LinAlg.lean): Gate-level SGE / raw sparse `𝔽₂` matrix assembly, Scalar Wiedemann solver, zero-parity checker, and unconditional rational square proof (`findZeroParityDepCosted`).
5. [`2d_Sqrt.lean`](./2d_Sqrt.lean): Gate-level `Poly6` Karatsuba arithmetic modulo `f̂(y)`, product tree, `2`-adic Hensel square root, and `(X mod N, Y mod N)` evaluation (`gnfsSqrtExtractCosted`).
6. [`3_Assumptions.lean`](./3_Assumptions.lean): Single file isolating `OpenGNFSHeuristics` and `TextbookSubroutineCompleteness` (`GNFSIdealizedHyp`, `GNFSYieldPenalizedHyp`, `GNFSUnfilteredHyp`).
7. [`4_MainTheorem.lean`](./4_MainTheorem.lean): Public-input-only circuits (`gnfsFactorIdealized`, `gnfsFactorYieldPenalized`, `gnfsFactorUnfiltered`), unconditional gate bounds, and end-to-end factoring proofs.
8. [`5_SqrtNontriviality.lean`](./5_SqrtNontriviality.lean): CRT sign-discrepancy `𝔽₂`-homomorphism, `50%` kernel equidistribution (`f2_hom_exact_half`), and upgraded CRT factoring theorems.
9. [`Verify.lean`](./Verify.lean): Locked `#guard_msgs in #print axioms` harness + `IsPublicInputFactoringBound` verifications (`public_input_idealized_2_pow_98`, `public_input_yield_penalized_2_pow_98_7`, `public_input_unfiltered_2_pow_101`).

## Build & Verify

```bash
~/.elan/bin/lake +leanprover/lean4:v4.30.0-rc2 --dir=formalization-v3 build
```
