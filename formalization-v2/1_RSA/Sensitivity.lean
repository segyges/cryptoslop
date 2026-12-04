import «0_Prelude»
namespace RSAArgument

/-- Both ways of reading the printed cell charge (26.2 or 26.24) give less
than 1.79 bits improvement, by clearing the hundredth root. -/
theorem cellRatioUpper :
    900^100 < 262^100 * 2^179 ∧ 2250^100 < 656^100 * 2^179 := by decide

/-- If the displayed sensitivity approximation is read as an equality,
even its largest weight gives less than the quoted 1.48-bit change.
Products are in units of 0.0001 bits. -/
theorem sensitivityGap (weight gain : Nat) (hw : weight ≤ 82) (hg : gain ≤ 179) :
    weight * gain < 14800 := by
  exact Nat.lt_of_le_of_lt (Nat.mul_le_mul hw hg) (by decide)

/-- This is the downstream arithmetic given the quoted change, not a proof
of that change. Both projections fall within the paper's printed bands. -/
theorem reportedProjection :
    9948-148 = 9800 ∧ 9948-148+72 = 9872 ∧ 9850 ≤ 9872 ∧ 9872 ≤ 9890 := by decide

end RSAArgument
