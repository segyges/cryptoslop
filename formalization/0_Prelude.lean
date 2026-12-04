import Mathlib.Data.Nat.Prime.Basic
import Mathlib.Analysis.SpecialFunctions.ExpDeriv
import Mathlib.Analysis.SpecialFunctions.Log.Basic
import Mathlib.Analysis.SpecialFunctions.Pow.Real
import Mathlib.Tactic

/-!
# ClassiQuant Folder `0` — Shared Pure-Mathlib Prelude (`0_Prelude`)

Shared definitions and elementary real-arithmetic lemmas used across the formalization DAG.
This module contains **zero** `axiom` declarations, **zero** heuristics, and **zero** `sorry`s,
so importing `«0_Prelude»` never introduces any assumption into `#print axioms`.

## Contents
1. `IsSmooth B n`: standard `B`-smoothness predicate on positive integers.
2. `L_func N α c`: standard subexponential complexity notation `L_N[α, c]`.
3. Reusable real-power (`(·)^{1/3}`, `(·)^{1/6}`, `(2 : ℝ) ^ (·)`), cube/sixth-power
   monotonicity/injectivity, and nonnegative product monotonicity lemmas.
-/

namespace Classiquant.Prelude

/-! ### 1. Shared Cryptographic & Analytic Definitions -/

/-- A natural number `n` is `B`-smooth if `n > 0` and every prime divisor of `n` is at most `B`. -/
def IsSmooth (B n : ℕ) : Prop :=
  0 < n ∧ ∀ p : ℕ, Nat.Prime p → p ∣ n → p ≤ B

/-- Standard subexponential complexity function
`L_N[α, c] = exp(c · (ln N)^α · (ln ln N)^{1 - α})`. -/
noncomputable def L_func (N α c : ℝ) : ℝ :=
  Real.exp (c * (Real.log N) ^ α * (Real.log (Real.log N)) ^ (1 - α))

/-! ### 2. Cube, Sixth-Power, and Fractional `rpow` Identities -/

/-- `(x^{1/3})^3 = x` for all `x ≥ 0`. -/
lemma rpow_one_third_cube {x : ℝ} (hx : 0 ≤ x) :
    (x ^ ((1 : ℝ) / 3)) ^ (3 : ℕ) = x := by
  rw [← Real.rpow_natCast, ← Real.rpow_mul hx]
  have h : ((1 : ℝ) / 3) * ((3 : ℕ) : ℝ) = 1 := by norm_num
  rw [h, Real.rpow_one]

/-- `(x^{1/6})^6 = x` for all `x ≥ 0`. -/
lemma rpow_one_sixth_pow_six {x : ℝ} (hx : 0 ≤ x) :
    (x ^ ((1 : ℝ) / 6)) ^ (6 : ℕ) = x := by
  rw [← Real.rpow_natCast, ← Real.rpow_mul hx]
  have h : ((1 : ℝ) / 6) * ((6 : ℕ) : ℝ) = 1 := by norm_num
  rw [h, Real.rpow_one]

/-- Strict monotonicity of `t ↦ t^3` in reverse: `a^3 < b^3 → a < b` for all real `a, b`. -/
lemma lt_of_cube_lt {a b : ℝ} (h : a ^ 3 < b ^ 3) : a < b := by
  by_contra hle
  push Not at hle
  have hsq : 0 ≤ (a + b / 2) ^ 2 + (3 : ℝ) / 4 * b ^ 2 := by positivity
  have hdiff : 0 ≤ a - b := by linarith
  have hprod : 0 ≤ (a - b) * ((a + b / 2) ^ 2 + (3 : ℝ) / 4 * b ^ 2) :=
    mul_nonneg hdiff hsq
  have hid : a ^ 3 - b ^ 3 = (a - b) * ((a + b / 2) ^ 2 + (3 : ℝ) / 4 * b ^ 2) := by ring
  linarith

/-- Forward strict monotonicity of `t ↦ t^3` on `ℝ`: `a < b → a^3 < b^3`. -/
lemma cube_lt_cube_of_lt {a b : ℝ} (h : a < b) : a ^ 3 < b ^ 3 := by
  have hdiff : 0 < b - a := sub_pos.mpr h
  have hquad : 0 < (a + b / 2) ^ 2 + (3 : ℝ) / 4 * b ^ 2 ∨ (a = 0 ∧ b = 0) := by
    by_cases hb : b = 0
    · subst hb
      have ha2 : 0 < a ^ 2 := sq_pos_of_ne_zero (ne_of_lt h)
      left; linarith
    · have hb2 : 0 < b ^ 2 := sq_pos_of_ne_zero hb
      left; positivity
  rcases hquad with hq | ⟨rfl, rfl⟩
  · have hprod : 0 < (b - a) * ((a + b / 2) ^ 2 + (3 : ℝ) / 4 * b ^ 2) := mul_pos hdiff hq
    have hid : b ^ 3 - a ^ 3 = (b - a) * ((a + b / 2) ^ 2 + (3 : ℝ) / 4 * b ^ 2) := by ring
    linarith
  · exact False.elim (lt_irrefl 0 h)

/-- Injectivity of `t ↦ t^3` on `ℝ`: `a^3 = b^3 → a = b`. -/
lemma eq_of_cube_eq {a b : ℝ} (h : a ^ 3 = b ^ 3) : a = b := by
  by_contra hne
  rcases lt_or_gt_of_ne hne with hlt | hgt
  · exact ne_of_lt (cube_lt_cube_of_lt hlt) h
  · exact ne_of_gt (cube_lt_cube_of_lt hgt) h

/-- Injectivity of `t ↦ t^6` on `[0, ∞)`: `a ≥ 0 → b ≥ 0 → a^6 = b^6 → a = b`. -/
lemma eq_of_pow_six_eq {a b : ℝ} (ha : 0 ≤ a) (hb : 0 ≤ b) (h : a ^ 6 = b ^ 6) : a = b := by
  have h3 : (a ^ 2) ^ 3 = (b ^ 2) ^ 3 := by
    calc
      (a ^ 2) ^ 3 = a ^ 6 := by ring
      _ = b ^ 6 := h
      _ = (b ^ 2) ^ 3 := by ring
  have hsq : a ^ 2 = b ^ 2 := eq_of_cube_eq h3
  nlinarith [sq_nonneg (a - b), sq_nonneg (a + b)]

/-- Reverse strict monotonicity of `t ↦ t^6` on `[0, ∞)`: `b ≥ 0 → a^6 < b^6 → a < b`. -/
lemma lt_of_pow_six_lt {a b : ℝ} (_ha : 0 ≤ a) (hb : 0 ≤ b) (h : a ^ 6 < b ^ 6) : a < b := by
  by_contra hle
  push Not at hle
  have hpow : b ^ 6 ≤ a ^ 6 := pow_le_pow_left₀ hb hle 6
  linarith

/-! ### 3. Base-2 Rational Exponent (`(2 : ℝ) ^ (p / q)`) & Product Helpers -/

/-- If `c ≥ 0` (or `c ^ n ≤ 2 ^ k` with `n > 0`), then `c ≤ 2 ^ (k / n)`. -/
lemma rpow_two_ge_of_pow_le {c : ℝ} {k n : ℕ}
    (hn : 0 < n) (h : c ^ n ≤ (2 : ℝ) ^ k) :
    c ≤ (2 : ℝ) ^ ((k : ℝ) / (n : ℝ)) := by
  have hpow : ((2 : ℝ) ^ ((k : ℝ) / (n : ℝ))) ^ n = (2 : ℝ) ^ k := by
    rw [← Real.rpow_natCast ((2 : ℝ) ^ ((k : ℝ) / (n : ℝ))) n,
      ← Real.rpow_mul (by norm_num : (0 : ℝ) ≤ 2),
      div_mul_cancel₀ (k : ℝ) (Nat.cast_ne_zero.mpr (Nat.ne_of_gt hn)),
      Real.rpow_natCast]
  exact le_of_pow_le_pow_left₀ (Nat.ne_of_gt hn)
    (Real.rpow_nonneg (by norm_num : (0 : ℝ) ≤ 2) _) (hpow.symm ▸ h)

/-- `2^m * c ≤ 2^(m + k/n)` whenever `c^n ≤ 2^k` (`n > 0`). -/
lemma rpow_two_add_div_ge {c : ℝ} {m k n : ℕ}
    (hn : 0 < n) (h : c ^ n ≤ (2 : ℝ) ^ k) :
    (2 : ℝ) ^ m * c ≤ (2 : ℝ) ^ ((m : ℝ) + (k : ℝ) / (n : ℝ)) := by
  have hc : c ≤ (2 : ℝ) ^ ((k : ℝ) / (n : ℝ)) := rpow_two_ge_of_pow_le hn h
  calc
    (2 : ℝ) ^ m * c ≤ (2 : ℝ) ^ m * (2 : ℝ) ^ ((k : ℝ) / (n : ℝ)) :=
      mul_le_mul_of_nonneg_left hc (by positivity)
    _ = (2 : ℝ) ^ (m : ℝ) * (2 : ℝ) ^ ((k : ℝ) / (n : ℝ)) := by rw [Real.rpow_natCast]
    _ = (2 : ℝ) ^ ((m : ℝ) + (k : ℝ) / (n : ℝ)) :=
      (Real.rpow_add (by norm_num : (0 : ℝ) < 2) (m : ℝ) ((k : ℝ) / (n : ℝ))).symm

/-- `2^m ≤ (2 : ℝ)^x` whenever `(m : ℝ) ≤ x`. -/
lemma rpow_two_ge_pow_nat {m : ℕ} {x : ℝ} (hx : (m : ℝ) ≤ x) :
    (2 : ℝ) ^ m ≤ (2 : ℝ) ^ x := by
  rw [← Real.rpow_natCast (2 : ℝ) m]
  exact Real.rpow_le_rpow_of_exponent_le (by norm_num : (1 : ℝ) ≤ 2) hx

/-- `A * 2^e ≤ f * 2^E` whenever `A ≤ f * 2^(E - e)`. -/
lemma mul_rpow_two_le_frac {A f e E : ℝ}
    (h : A ≤ f * (2 : ℝ) ^ (E - e)) :
    A * (2 : ℝ) ^ e ≤ f * (2 : ℝ) ^ E := by
  have h1 : A * (2 : ℝ) ^ e ≤ f * (2 : ℝ) ^ (E - e) * (2 : ℝ) ^ e :=
    mul_le_mul_of_nonneg_right h (Real.rpow_nonneg (by norm_num : (0 : ℝ) ≤ 2) e)
  have h2 : (2 : ℝ) ^ (E - e) * (2 : ℝ) ^ e = (2 : ℝ) ^ E := by
    rw [← Real.rpow_add (by norm_num : (0 : ℝ) < 2), sub_add_cancel]
  calc
    A * (2 : ℝ) ^ e ≤ f * (2 : ℝ) ^ (E - e) * (2 : ℝ) ^ e := h1
    _ = f * ((2 : ℝ) ^ (E - e) * (2 : ℝ) ^ e) := by ring
    _ = f * (2 : ℝ) ^ E := by rw [h2]

/-- If `0 ≤ x ≤ 2^e`, then `x^2 ≤ 2^(2 * e)`. -/
lemma sq_le_rpow_two_of_le {x e : ℝ} (hx0 : 0 ≤ x) (hx : x ≤ (2 : ℝ) ^ e) :
    x ^ 2 ≤ (2 : ℝ) ^ (2 * e) := by
  calc
    x ^ 2 ≤ ((2 : ℝ) ^ e) ^ 2 := pow_le_pow_left₀ hx0 hx 2
    _ = (2 : ℝ) ^ e * (2 : ℝ) ^ e := sq _
    _ = (2 : ℝ) ^ (e + e) := (Real.rpow_add (by norm_num : (0 : ℝ) < 2) e e).symm
    _ = (2 : ℝ) ^ (2 * e) := by rw [two_mul]

/-- Three-factor nonnegative product inequality. -/
lemma mul_le_mul₃ {a b c a' b' c' : ℝ}
    (ha : 0 ≤ a) (hb : 0 ≤ b) (hc : 0 ≤ c)
    (haa' : a ≤ a') (hbb' : b ≤ b') (hcc' : c ≤ c') :
    a * b * c ≤ a' * b' * c' :=
  mul_le_mul (mul_le_mul haa' hbb' hb (ha.trans haa')) hcc' hc
    (mul_nonneg (ha.trans haa') (hb.trans hbb'))

/-- Four-factor nonnegative product inequality. -/
lemma mul_le_mul₄ {a b c d a' b' c' d' : ℝ}
    (ha : 0 ≤ a) (hb : 0 ≤ b) (hc : 0 ≤ c) (hd : 0 ≤ d)
    (haa' : a ≤ a') (hbb' : b ≤ b') (hcc' : c ≤ c') (hdd' : d ≤ d') :
    a * b * c * d ≤ a' * b' * c' * d' :=
  mul_le_mul (mul_le_mul₃ ha hb hc haa' hbb' hcc') hdd' hd
    (mul_nonneg (mul_nonneg (ha.trans haa') (hb.trans hbb')) (hc.trans hcc'))

end Classiquant.Prelude
