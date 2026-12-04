# `formalization-v3` — Gate-Level Proof of the RSA-2048 GNFS Bound

Standalone Lean 4 (`leanprover/lean4:v4.30.0-rc2`, zero external dependencies) formalization of the
RSA-2048 General Number Field Sieve (GNFS) bit-operation bound (`≤ 2^98` idealized; `≤ 2^98.7`
yield-penalized / honest-`Q_max`), built from scratch with:

- **Zero `axiom` declarations** (`#print axioms` prints only standard Lean core logic),
- **Zero `sorry` / `admit` / `unsafe` / `native_decide`**,
- **Zero assumed cost numbers:** `Costed.mk` is `private` inside `1_CostModel.lean`, so every
  bit-operation count is accumulated strictly from executing 1-bit Boolean gates (`XOR`, `AND`,
  `OR`, `NOT`, `MUX`) and 1-bit `fullAdder` slices.

## File Structure

1. [`1_CostModel.lean`](./1_CostModel.lean):
   Primitive 1-bit gate monad (`Costed α`), little-endian bitvectors (`Bits = List Bool`), and
   proven gate-level multi-bit addition, subtraction, multiplication, restoring division, and
   bounded Euclidean `gcd`.
2. [`2_GNFS.lean`](./2_GNFS.lean):
   Gate-level modular arithmetic (`modMulBits`, `modPowBits`, `evalModFactorProdW`), degree-6 GNFS
   polynomial homomorphism `ℤ[y]/(f̂(y)) → ℤ/Nℤ` (`gnfs_square_congruence`), mod-30 coprime wheel
   (`576 / 900 = 16 / 25`, zero lost coprime pairs), 2-band 4-bit saturating unary counter
   (`unaryCounter_zero_false_negatives`), special-`q` lattice sieve pass (`sieveRegionCosted`), SGE
   degree tally (`sgeTallyPassCosted`), bit-packed `𝔽₂` Block Wiedemann (`bwFullLACosted`), and
   `2048`-bit congruence-of-squares factor extraction (`extractFactorW_spec`).
3. [`3_Assumptions.lean`](./3_Assumptions.lean):
   States `IsRSA2048Modulus N` (`N = p * q`, `2^1023 < p < q < 2^1024`, `2^2047 ≤ N < 2^2048`) and
   isolates the **only three mathematical assumptions** (with zero cost or bit-op parameters):
   - `SmoothnessHypothesis`: `(2^48, 2^56)`-semismooth relation yield, Mertens hit density, and
     two-sided survivor density on the special-`q` sieve region.
   - `FilteringCompressionHypothesis`: SGE pruning compresses the relation hypergraph to dimension
     `≤ D_max` and average row weight `≤ 200` with an even-length `𝔽₂` kernel dependency.
   - `NontrivialSqrtHypothesis`: rational square `U^2` and algebraic square `Γ(y)^2 mod f̂(y)` on
     that dependency satisfy `X ≢ ±Y (mod N)`.
4. [`4_MainTheorem.lean`](./4_MainTheorem.lean):
   Runs the unified gate-level pipeline `runGNFSFactoringCosted` on `N` and proves:
   - `rsa2048_factoring_idealized_2_pow_98`: outputs `d ∈ {p, q}` in `run.ops ≤ 2 ^ 98` bit-ops.
   - `rsa2048_factoring_yield_penalized_2_pow_98_7`: outputs `d ∈ {p, q}` in
     `run.ops ^ 10 ≤ 2 ^ 987` (`run.ops ≤ 2 ^ 98.7`) bit-ops.
   - `rsa2048_factoring_unfiltered_2_pow_101`: drops `FilteringCompressionHypothesis` completely
     (skipping SGE and proving even-cardinality `𝔽₂`-kernel existence unconditionally via
     `exists_even_zero_xorSum`), recovering `d ∈ {p, q}` in `run.ops ≤ 2 ^ 101` bit-ops under
     **only** smoothness and square-root non-triviality.
5. [`5_SqrtNontriviality.lean`](./5_SqrtNontriviality.lean):
   Appended at the tip of the DAG (`1 → 2 → 3 → 4 → 5`) to unpack and discharge
   `NontrivialSqrtHypothesis`:
   - Proves `int_sq_eq_forces_trivial_mod` (`X_int^2 = Y_int^2` in `ℤ` forces `X = Y ∨ X + Y = N`,
     showing why naive unconditional non-triviality is false on degenerate dependencies).
   - Proves `rat_square_of_even_exponents` unconditionally (`prodRatVals P depRels = U * U` from
     even rational prime exponent parities and even sign count).
   - Proves `crt_nontrivial_iff_sign_xor`, `crtDiscrepancy_pm_mul_hom`, and `f2_hom_exact_half`:
     mod-`p` vs. mod-`q` square-root sign discrepancy is `±`-choice-invariant and an exact `𝔽₂`
     homomorphism, so whenever at least one basis dependency `j < k` (`k = 64`) is non-degenerate
     (`KernelCRTNonDegenerate`), **literally `2^(k-1)` out of `2^k` (`50%`)** of kernel vectors
     satisfy `X ≠ Y ∧ X + Y ≠ N` (contrasted with `crt_four_roots_two_nontrivial`, which proves
     why 4-to-1 `r^2 mod N` blinding in Dixon/QS is unconditional).
   - Proves upgraded end-to-end RSA-2048 theorems (`rsa2048_factoring_kernel_crt_idealized_2_pow_98`,
     `rsa2048_factoring_kernel_crt_yield_penalized_2_pow_98_7`, and SGE-free
     `rsa2048_factoring_kernel_crt_unfiltered_2_pow_101`) chaining directly into `4_MainTheorem`.

## Build & Verify

```bash
~/.elan/bin/lake +leanprover/lean4:v4.30.0-rc2 --dir=formalization-v3 build
```
