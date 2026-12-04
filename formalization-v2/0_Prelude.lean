namespace RSAArgument

/-- Width of the matrix products counted by study 88 §1.1, using its upper
iteration count for the final phase. Each width unit costs one traversal. -/
def blockWidth (d : Nat) : Nat :=
  256 * ((d+511)/512 + (d+255)/256) + 64 * ((d+255)/256)

/-- Study 94's eligibility predicate on a complete 30-by-30 residue tile. -/
def keptOnRow (j : Nat) : Nat :=
  ((List.range 30).filter fun i => Nat.gcd (Nat.gcd i j) 30 == 1).length

/-- After factoring out 2^93 in study 88's row at ell=55, and clearing
denominators: (16/25)*41 + (7/4)*200*(2^(1/10))/64.
Here t/u denotes the positive tenth root of two or an enclosing endpoint.
The common denominator is 1600*u. -/
def rowNumerator (t u : Nat) : Nat := 41984*u + 8750*t

end RSAArgument
