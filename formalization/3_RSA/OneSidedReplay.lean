import «1_RSA_Axioms»
import Mathlib.FieldTheory.Finite.Basic
import Mathlib.Data.ZMod.Basic
import Mathlib.Data.Nat.ModEq
import Mathlib.Tactic

/-!
# One-Sided Replay Filter & Stage-2 Bernstein Batch Smoothness (`«3_RSA».OneSidedReplay`)

Formalizes the zero-false-negative base-2 Fermat probable-prime filter, the exactness of
masked replay on Stage-1 survivors (and suppression on non-survivors), and the Stage-2
Bernstein scaled remainder-tree batch smoothness bit-complexity on `AXIOM_bernsteinBatchBitOps`
(zero heuristics).
-/

namespace Classiquant.RSA.OneSidedReplay

open Classiquant.RSA.Axioms

/-- Base-2 Fermat probable-prime predicate: `n = 2` or `2^(n - 1) ≡ 1 [MOD n]`. -/
def fermatPRP2 (n : ℕ) : Prop :=
  n = 2 ∨ 2 ^ (n - 1) ≡ 1 [MOD n]

/-- Every odd prime `p ≠ 2` satisfies Fermat's little theorem base 2: `2^(p - 1) ≡ 1 [MOD p]`. -/
theorem fermatPRP2_odd_prime {p : ℕ} (hp : Nat.Prime p) (hodd : p ≠ 2) :
    2 ^ (p - 1) ≡ 1 [MOD p] := by
  have : Fact (Nat.Prime p) := ⟨hp⟩
  have h2ne : (2 : ZMod p) ≠ 0 := by
    intro hzero
    have hdvd : p ∣ 2 := by
      rw [← ZMod.natCast_eq_zero_iff]
      rw [Nat.cast_ofNat]
      exact hzero
    have hle : p ≤ 2 := Nat.le_of_dvd (by decide) hdvd
    exact hodd (le_antisymm hle hp.two_le)
  have hpow : (2 : ZMod p) ^ (p - 1) = 1 := ZMod.pow_card_sub_one_eq_one h2ne
  rw [← ZMod.natCast_eq_natCast_iff]
  rw [Nat.cast_pow, Nat.cast_ofNat, Nat.cast_one]
  exact hpow

/-- The base-2 Fermat PRP filter has zero false negatives on prime numbers. -/
theorem fermatPRP2_zero_false_negatives {p : ℕ} (hp : Nat.Prime p) : fermatPRP2 p := by
  by_cases h2 : p = 2
  · exact Or.inl h2
  · exact Or.inr (fermatPRP2_odd_prime hp h2)

/-- Masked Stage-2 replay: evaluates `hit b x` gated by the Stage-1 survivor predicate `surv1 x`. -/
def maskedReplay {α β : Type*} (surv1 : α → Bool) (hit : β → α → Bool)
    (b : β) (x : α) : Bool :=
  surv1 x && hit b x

/-- On any Stage-1 survivor (`surv1 x = true`), masked replay agrees identically with `hit b x`. -/
theorem maskedReplay_exact_on_survivors {α β : Type*} (surv1 : α → Bool)
    (hit : β → α → Bool) (b : β) (x : α) (hx : surv1 x = true) :
    maskedReplay surv1 hit b x = hit b x := by
  simp [maskedReplay, hx]

/-- On any Stage-1 non-survivor (`surv1 x = false`), masked replay unconditionally returns `false`. -/
theorem maskedReplay_false_on_non_survivors {α β : Type*} (surv1 : α → Bool)
    (hit : β → α → Bool) (b : β) (x : α) (hx : surv1 x = false) :
    maskedReplay surv1 hit b x = false := by
  simp [maskedReplay, hx]

/-- Stage-2 Bernstein scaled remainder-tree batch smoothness bit-complexity bound on
`AXIOM_bernsteinBatchBitOps spec`. -/
theorem stage2_bernstein_bound (spec : BatchSmoothnessSpec) :
    ∃ C : ℝ, 0 < C ∧
      0 ≤ AXIOM_bernsteinBatchBitOps spec ∧
      AXIOM_bernsteinBatchBitOps spec ≤
        C * (spec.M : ℝ) * (spec.w : ℝ) *
          Real.logb 2 ((spec.K : ℝ) + 2) *
          Real.logb 2 (Real.logb 2 ((spec.K : ℝ) + 4) + 2) *
          Real.logb 2 ((spec.K : ℝ) / (spec.w : ℝ) + 2) := by
  rcases AXIOM_bernstein_batch_smoothness_complexity with ⟨C, hC, hbound⟩
  exact ⟨C, hC, hbound spec⟩

end Classiquant.RSA.OneSidedReplay
