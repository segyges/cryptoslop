import «0_Prelude»
namespace RSAArgument

/-- 4 times the counted width is 7*d plus an explicit ceiling correction.
The bound uses integer block lengths, with no distribution assumptions. -/
theorem ceilingCorrection (d : Nat) :
    7*d ≤ 4*blockWidth d ∧ 4*blockWidth d < 7*d + 2304 := by
  unfold blockWidth
  omega

theorem alignedWidth (b : Nat) : blockWidth (512*b) = 896*b := by
  unfold blockWidth
  omega

/-- A counterexample with a dimension larger than all three block widths. -/
theorem unalignedWidth : 4*blockWidth 513 ≠ 7*513 := by decide

end RSAArgument
