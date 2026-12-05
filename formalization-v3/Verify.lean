import «5_SqrtNontriviality»

/-!
# `Verify` — Mechanical Anti-Cheating & Axiom Lock Harness (`formalization-v3`)

**LOCKED FILE (See `formalization-v3/AGENTS.md`):**
1. Enforces via `#guard_msgs in #print axioms` (combined with `warningAsError = true` in
   `lakefile.toml`) that every headline theorem depends **only** on Lean's standard core foundations
   (`propext`, `Classical.choice`, `Quot.sound`) — mechanically rejecting any `axiom`, `sorry`
   (`sorryAx`), `admit`, `unsafe`, or `native_decide` (`Lean.ofReduceBool`) at `lake build` time.
2. Defines the locked public-input-only target specifications (`IsPublicInputFactoringBound` and
   `IsLasVegasPublicInputFactoringBound`) that forbid passing witness data (`relations`, `M_filt`,
   `kerVec`, `xFactors`, `yFactors`, or execution traces) into `Costed`.
-/

namespace V3.Verify

open V3.CostModel
open V3.Assumptions
open V3.MainTheorem
open V3.SqrtNontriviality

/-! ## 1. Mechanical Kernel Axiom Locks on Existing Theorems -/

/--
info: 'V3.MainTheorem.rsa2048_factoring_idealized_2_pow_98' depends on axioms: [propext, Classical.choice, Quot.sound]
-/
#guard_msgs in
#print axioms V3.MainTheorem.rsa2048_factoring_idealized_2_pow_98

/--
info: 'V3.MainTheorem.rsa2048_factoring_yield_penalized_2_pow_98_7' depends on axioms: [propext, Classical.choice, Quot.sound]
-/
#guard_msgs in
#print axioms V3.MainTheorem.rsa2048_factoring_yield_penalized_2_pow_98_7

/--
info: 'V3.MainTheorem.rsa2048_factoring_unfiltered_2_pow_101' depends on axioms: [propext, Classical.choice, Quot.sound]
-/
#guard_msgs in
#print axioms V3.MainTheorem.rsa2048_factoring_unfiltered_2_pow_101

/--
info: 'V3.SqrtNontriviality.rsa2048_factoring_kernel_crt_idealized_2_pow_98' depends on axioms: [propext,
 Classical.choice,
 Quot.sound]
-/
#guard_msgs in
#print axioms V3.SqrtNontriviality.rsa2048_factoring_kernel_crt_idealized_2_pow_98

/--
info: 'V3.SqrtNontriviality.rsa2048_factoring_kernel_crt_yield_penalized_2_pow_98_7' depends on axioms: [propext,
 Classical.choice,
 Quot.sound]
-/
#guard_msgs in
#print axioms V3.SqrtNontriviality.rsa2048_factoring_kernel_crt_yield_penalized_2_pow_98_7

/--
info: 'V3.SqrtNontriviality.rsa2048_factoring_kernel_crt_unfiltered_2_pow_101' depends on axioms: [propext,
 Classical.choice,
 Quot.sound]
-/
#guard_msgs in
#print axioms V3.SqrtNontriviality.rsa2048_factoring_kernel_crt_unfiltered_2_pow_101

/-! ## 2. Locked Public-Input-Only Target Signatures (Zero Witness Smuggling) -/

/-- **Locked Deterministic Public-Input-Only Specification:**
To inhabit `IsPublicInputFactoringBound PureMathHyp alg boundExp10`:
- `alg : Bits → Costed Bits` receives **only** the 2048-bit public modulus `toBits 2048 N`
  (zero polynomials, zero sieve streams, zero matrices, zero kernel vectors, zero factor lists).
- `PureMathHyp : Nat → Prop` depends **only** on `N : Nat` (never on `Costed`, `Bits`, or runtime
  execution traces).
- `alg (toBits 2048 N)` outputs a non-trivial divisor `1 < d < N` of `N` in `(run.ops)^10 ≤ 2^boundExp10`
  primitive 1-bit gates. -/
def IsPublicInputFactoringBound
    (PureMathHyp : Nat → Prop)
    (alg : Bits → Costed Bits)
    (boundExp10 : Nat) : Prop :=
  ∀ N : Nat,
    IsRSA2048Modulus N →
    PureMathHyp N →
    let run := alg (toBits 2048 N)
    let d := ofBits run.val
    1 < d ∧ d < N ∧ d ∣ N ∧ run.ops ^ 10 ≤ 2 ^ boundExp10

/-- **Locked Las-Vegas Public-Input-Only Specification (Uniform Coin Seed `seed : Bits`):**
`alg : Bits → Bits → Costed Bits` receives **only** `(toBits 2048 N)` and `seedLen` uniform coin bits
`seed` (`seed.length = seedLen`), succeeding on at least half of all `2^seedLen` seeds (`2 * succ ≥ 2^seedLen`)
and executing in `(run.ops)^10 ≤ 2^boundExp10` primitive 1-bit gates on **every** seed. -/
def IsLasVegasPublicInputFactoringBound
    (PureMathHyp : Nat → Prop)
    (seedLen : Nat)
    (alg : Bits → Bits → Costed Bits)
    (boundExp10 : Nat) : Prop :=
  ∀ N : Nat,
    IsRSA2048Modulus N →
    PureMathHyp N →
    (∀ seed : Bits, seed.length = seedLen →
      (alg (toBits 2048 N) seed).ops ^ 10 ≤ 2 ^ boundExp10) ∧
    2 * ((allBitVecs seedLen).filter fun seed =>
      let d := ofBits (alg (toBits 2048 N) seed).val
      decide (1 < d ∧ d < N ∧ d ∣ N)).length ≥ 2 ^ seedLen

/-! ## 3. Inhabited Public-Input-Only Factoring Bounds & Axiom Locks -/

theorem public_input_idealized_2_pow_98 :
    IsPublicInputFactoringBound GNFSIdealizedHyp gnfsFactorIdealized 980 := by
  intro N hRSA hHyp
  obtain ⟨h1, h2, h3, _, _⟩ := rsa2048_factoring_idealized_2_pow_98 hRSA hHyp
  exact ⟨h1, h2, h3, ops_gnfsFactorIdealized_pow10_le (toBits 2048 N)⟩

/--
info: 'V3.Verify.public_input_idealized_2_pow_98' depends on axioms: [propext, Classical.choice, Quot.sound]
-/
#guard_msgs in
#print axioms V3.Verify.public_input_idealized_2_pow_98

theorem public_input_yield_penalized_2_pow_98_7 :
    IsPublicInputFactoringBound GNFSYieldPenalizedHyp gnfsFactorYieldPenalized 987 := by
  intro N hRSA hHyp
  obtain ⟨h1, h2, h3, _, hops⟩ := rsa2048_factoring_yield_penalized_2_pow_98_7 hRSA hHyp
  exact ⟨h1, h2, h3, hops⟩

/--
info: 'V3.Verify.public_input_yield_penalized_2_pow_98_7' depends on axioms: [propext, Classical.choice, Quot.sound]
-/
#guard_msgs in
#print axioms V3.Verify.public_input_yield_penalized_2_pow_98_7

theorem public_input_unfiltered_2_pow_101 :
    IsPublicInputFactoringBound GNFSUnfilteredHyp gnfsFactorUnfiltered 1010 := by
  intro N hRSA hHyp
  obtain ⟨h1, h2, h3, _, _⟩ := rsa2048_factoring_unfiltered_2_pow_101 hRSA hHyp
  exact ⟨h1, h2, h3, ops_gnfsFactorUnfiltered_pow10_le (toBits 2048 N)⟩

/--
info: 'V3.Verify.public_input_unfiltered_2_pow_101' depends on axioms: [propext, Classical.choice, Quot.sound]
-/
#guard_msgs in
#print axioms V3.Verify.public_input_unfiltered_2_pow_101

end V3.Verify
