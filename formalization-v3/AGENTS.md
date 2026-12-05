# Anti-Cheating Rules for `formalization-v3`

These rules exist to prevent "gate-burner theater" (running dummy `Costed` loops whose outputs are discarded via `let _ ←` while smuggling pre-computed relations, matrices, kernel vectors, or square-root factors in through theorem arguments).

## 1. Locked Files & Build Flags (Do Not Weaken)
- **`lakefile.toml`:** `warningAsError = true` must remain enabled at all times, and `"Verify"` must remain in `defaultTargets`. Never add `set_option warningAsError false` or disable linters to silence warnings.
- **`1_CostModel.lean` (`Costed` & 1-bit gates):** `Costed.mk` must remain `private`. The **only** functions allowed to construct `Costed` values are `Costed.pure` (`ops = 0`) and the six 1-bit gates (`xorGate`, `andGate`, `orGate`, `notGate`, `muxGate`, `fullAdder`, each `ops = 1`).
- **`Verify.lean`:** Existing `#guard_msgs in #print axioms` checks and the locked target specifications (`IsPublicInputFactoringBound`, `IsLasVegasPublicInputFactoringBound`) may never be deleted or weakened. New theorems may only be **appended** with their own `#guard_msgs in #print axioms` blocks allowing solely `[propext, Classical.choice, Quot.sound]` (zero custom `axiom`, zero `sorryAx`, zero `Lean.ofReduceBool` / `native_decide`).

## 2. Public-Input-Only Algorithm Signature (Zero Witness Smuggling)
Every end-to-end factoring theorem claiming to prove the GNFS gate bound without witness smuggling must inhabit `V3.Verify.IsPublicInputFactoringBound` or `V3.Verify.IsLasVegasPublicInputFactoringBound`:
- The `Costed` algorithm receives **only** `toBits 2048 N` (and `seed : Bits` of fixed length `seedLen` if randomized).
- **Forbidden `Costed` inputs:** No polynomials (`GNFSPolyPair`), no sieve traces (`hitStream`, `survivors`), no matrices (`SparseF2Matrix`), no kernel vectors, and no factor pairs (`xFactors`, `yFactors`) may be passed as arguments to the `Costed` function. All tuning parameters (`m`, `B`, `L`, lattice bounds, block sizes) must be concrete `def`s or computed inside `Costed` from `toBits 2048 N`.

## 3. Zero Discarded `Costed` Work (`No let _ ←`)
- Never write `let _ ← ...` inside a `Costed` `do`-block.
- Every `Costed` stage must have an unconditional gate-count theorem (`ops_<fn>_le` bounding `.ops` for arbitrary inputs), a soundness/specification theorem characterizing `.val`, and its `.val` output must be consumed downstream in computing the divisor `d`.

## 4. Transparent Hypotheses Isolated in `3_Assumptions.lean`
- **All** unproved assumptions must live exclusively inside `3_Assumptions.lean` (`PureMathHyp : Nat → Prop`) with **zero** cost or gate-count assumptions anywhere.
- `3_Assumptions.lean` must cleanly and honestly separate:
  1. **Category I (`OpenGNFSHeuristics`):** Open number-theoretic heuristics of GNFS (Dickman/Murphy `(B, L)`-smoothness yield in the sieve box, Adleman's 64-character algebraic squareness `∏ (f_6 a - b y) ≡ Γ(y)^2 mod f̂(y)`, and the CRT square-root sign split `X_int ≢ ±Y_int mod N`).
  2. **Category II (`TextbookSubroutineCompleteness`):** Convergence/completeness of standard textbook algorithms on well-formed inputs (two-sided sieve + Scalar Wiedemann `𝔽₂` Krylov solver finding a non-empty dependency, and `2`-adic Newton/Hensel lifting converging to `±Γ(y)` in `ℤ_2[y]/(f̂(y))`), while 100% of self-checking soundness (polynomial irreducibility, Pass-2 relation factoring, zero-parity even-length & rational square `U^2`, modular `(X, Y)` evaluation, and `gcd(|X - Y|, N)` extraction) is proved unconditionally in Lean.

## 5. Strict Modular DAG & Fast Compilation
- Files are organized in strict topological order (`1_CostModel` → `2_GNFS` → `2b_Sieve` → `2c_LinAlg` → `2d_Sqrt` → `3_Assumptions` → `4_MainTheorem` → `5_SqrtNontriviality` → `Verify`) with narrow Mathlib imports (never `import Mathlib`) and small `Costed` helpers so compilation stays fast and modular.
