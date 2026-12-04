import «0_Prelude»
set_option exponentiation.threshold 600
namespace RSAArgument

theorem wheelCount : ((List.range 30).map keptOnRow).sum = 576 := by decide
theorem wheelCharge : 576*41*25 = (30*30)*656 := by decide

/-- Rational certificates enclosing 2^(1/10) between 1.071 and 1.072. -/
theorem tenthRootBracket : 1071^10 < 2*1000^10 ∧ 2*1000^10 < 1072^10 := by decide

/-- Monotonicity on rational enclosures; the same cleared linear inequalities
apply at the positive algebraic root. Result lies between 32.09 and 32.11
in units of 2^93. No assumed upper bound on a total. -/
theorem printedRowBracket (t u : Nat) (hu : 0 < u)
    (lo : 1071*u ≤ 1000*t) (hi : 1000*t ≤ 1072*u) :
    3209*(1600*u) < 100*rowNumerator t u ∧
    100*rowNumerator t u < 3211*(1600*u) := by
  unfold rowNumerator
  omega

/-- Convert the rational endpoints to logarithmic bounds using positivity
and hundredth powers: exponent strictly between 98 and 98.01. -/
theorem rowExponentCertificates :
    32*100 < 3209 ∧ 3211^100 < 2^501 * 100^100 := by decide

end RSAArgument
