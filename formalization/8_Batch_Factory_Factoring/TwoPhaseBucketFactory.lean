import Mathlib.Analysis.Real.Sqrt
import Mathlib.Analysis.SpecialFunctions.Pow.Real
import Mathlib.Tactic

/-!
# ClassiQuant Folder `6` — Two-Phase Pre-Indexed Residue-Bucket Factory (`TwoPhaseBucketFactory`)

Unconditional algebraic and asymptotic exponent theorems from Branch `103`
(*Two-Phase Pre-Indexed Residue-Bucket Factory & Exponential-Anchor Entropy*):

1. **Exact Continuous Bucket-Factory Tradeoff Curve (`103` Theorem 1.1):**
   - `cFactoryBucket = ((4 * (5 + 2 √6)) / 9)^{1/3}`,
   - `cSpaceBucket β_idx = cFactoryBucket + β_idx`,
   - `cPreBucket β_idx = max ((√6 / 2) * cFactoryBucket) (cFactoryBucket + β_idx)`,
   - `βIdxCrit = (√6 / 2 - 1) * cFactoryBucket`,
   with zero asymptotic space overhead at `β_idx = 0`, zero asymptotic precomputation
   overhead for `β_idx ≤ βIdxCrit`, exact crossover `cPreBucket β_idx = cSpaceBucket β_idx`
   for `β_idx ≥ βIdxCrit`, and exact full-indexing point
   `cPreBucket (cFactoryBucket / 2) = cSpaceBucket (cFactoryBucket / 2) = (3 / 2) * cFactoryBucket`.

2. **Projective-Residue Divisibility Invariance (`103` §1.1):**
   - For any integer modulus `p`, modular inverse `b_inv` of `b` mod `p`, and any linear form
     `a - r * b` or homogeneous form `evalHomog d c a b = ∑_{i=0}^d c_i a^i b^{d-i}`,
     divisibility by `p` depends strictly on the target-independent projective residue
     `a * b_inv mod p` (and at infinity `p ∣ b` with `IsCoprime a b`, iff `p ∣ c d`).

3. **Unconditional Anchor-Set Entropy & Oracle Lower Bound (`103` Theorem 2.1):**
   - `cInfoOracle = (8 / 3)^{1/3}` satisfies `cInfoOracle ^ 3 = 8 / 3`,
     `138 / 100 < cInfoOracle < 139 / 100`, and `cInfoOracle < cFactoryBucket`.

All proofs in this file are 100% pure Mathlib (zero `axiom`, zero `sorry`, zero heuristics).
-/

namespace Classiquant.Factory.TwoPhaseBucket

/-! ### Private Algebraic Helpers -/

private lemma rpow_one_third_cube {x : ℝ} (hx : 0 ≤ x) :
    (x ^ ((1 : ℝ) / 3)) ^ (3 : ℕ) = x := by
  rw [← Real.rpow_natCast, ← Real.rpow_mul hx]
  have h : ((1 : ℝ) / 3) * ((3 : ℕ) : ℝ) = 1 := by norm_num
  rw [h, Real.rpow_one]

private lemma sqrt_six_gt_two : (2 : ℝ) < Real.sqrt 6 := by
  rw [Real.lt_sqrt (by norm_num)]
  norm_num

private lemma sqrt_six_lt_five_halves : Real.sqrt 6 < (5 : ℝ) / 2 :=
  (Real.sqrt_lt' (by norm_num)).mpr (by norm_num)

private lemma lt_of_cube_lt {a b : ℝ} (h : a ^ 3 < b ^ 3) : a < b := by
  by_contra hnot
  have hle : b ≤ a := le_of_not_gt hnot
  have hsq : 0 ≤ (a + b / 2) ^ 2 + (3 : ℝ) / 4 * b ^ 2 := by positivity
  have hdiff : 0 ≤ a - b := by linarith
  have hprod : 0 ≤ (a - b) * ((a + b / 2) ^ 2 + (3 : ℝ) / 4 * b ^ 2) :=
    mul_nonneg hdiff hsq
  have hid : a ^ 3 - b ^ 3 = (a - b) * ((a + b / 2) ^ 2 + (3 : ℝ) / 4 * b ^ 2) := by ring
  linarith

private lemma dvd_pow_sub_one {p x : ℤ} (h : p ∣ x - 1) : ∀ k : ℕ, p ∣ x ^ k - 1 := by
  intro k
  induction k with
  | zero =>
    simp
  | succ k ih =>
    have hid : x ^ (k + 1) - 1 = (x ^ k - 1) * x + (x - 1) := by ring
    rw [hid]
    exact dvd_add (dvd_mul_of_dvd_left ih x) h

private lemma dvd_pow_sub_pow {p x y : ℤ} (h : p ∣ x - y) : ∀ k : ℕ, p ∣ x ^ k - y ^ k := by
  intro k
  induction k with
  | zero =>
    simp
  | succ k ih =>
    have hid : x ^ (k + 1) - y ^ (k + 1) = (x ^ k - y ^ k) * x + y ^ k * (x - y) := by ring
    rw [hid]
    exact dvd_add (dvd_mul_of_dvd_left ih x) (dvd_mul_of_dvd_right h (y ^ k))

private lemma dvd_iff_of_dvd_sub {p u v : ℤ} (h : p ∣ u - v) : p ∣ u ↔ p ∣ v := by
  constructor
  · intro hu
    have hv : v = u - (u - v) := by ring
    rw [hv]
    exact dvd_sub hu h
  · intro hv
    have hu : u = v + (u - v) := by ring
    rw [hu]
    exact dvd_add hv h

/-! ### Part 1: Exact Continuous Bucket-Factory Tradeoff Curve (`103` Theorem 1.1) -/

/-- The online `L_N[1/3, c]` exponent of the Two-Phase Pre-Indexed Residue-Bucket Factory:
`c_Factory = ((4 * (5 + 2 √6)) / 9)^{1/3} ≈ 1.6385861`. -/
noncomputable def cFactoryBucket : ℝ :=
  ((4 * (5 + 2 * Real.sqrt 6)) / 9) ^ ((1 : ℝ) / 3)

/-- Offline storage exponent `c_space(β_idx) = c_Factory + β_idx` as a function of the
bucket pre-indexing exponent `β_idx`. -/
noncomputable def cSpaceBucket (β_idx : ℝ) : ℝ :=
  cFactoryBucket + β_idx

/-- Offline precomputation exponent
`c_pre(β_idx) = max((√6 / 2) * c_Factory, c_Factory + β_idx)`. -/
noncomputable def cPreBucket (β_idx : ℝ) : ℝ :=
  max ((Real.sqrt 6 / 2) * cFactoryBucket) (cFactoryBucket + β_idx)

/-- Phase-transition indexing exponent
`β_idx^crit = (√6 / 2 - 1) * c_Factory ≈ 0.3682639`. -/
noncomputable def βIdxCrit : ℝ :=
  (Real.sqrt 6 / 2 - 1) * cFactoryBucket

theorem cFactoryBucket_pos : 0 < cFactoryBucket := by
  unfold cFactoryBucket
  apply Real.rpow_pos_of_pos
  have hsqrt : 0 ≤ Real.sqrt 6 := Real.sqrt_nonneg 6
  linarith

theorem cFactoryBucket_cube : cFactoryBucket ^ 3 = (4 * (5 + 2 * Real.sqrt 6)) / 9 := by
  unfold cFactoryBucket
  apply rpow_one_third_cube
  have hsqrt : 0 ≤ Real.sqrt 6 := Real.sqrt_nonneg 6
  linarith

theorem βIdxCrit_pos : 0 < βIdxCrit := by
  unfold βIdxCrit
  have hsq6 : (2 : ℝ) < Real.sqrt 6 := sqrt_six_gt_two
  have hcoef : 0 < Real.sqrt 6 / 2 - 1 := by linarith
  exact mul_pos hcoef cFactoryBucket_pos

theorem βIdxCrit_lt_half_cFactoryBucket : βIdxCrit < cFactoryBucket / 2 := by
  unfold βIdxCrit
  have hsq6 : Real.sqrt 6 < (5 : ℝ) / 2 := sqrt_six_lt_five_halves
  have hc : 0 < cFactoryBucket := cFactoryBucket_pos
  have hcoef : Real.sqrt 6 / 2 - 1 < (1 : ℝ) / 2 := by linarith
  have hmul : (Real.sqrt 6 / 2 - 1) * cFactoryBucket < ((1 : ℝ) / 2) * cFactoryBucket :=
    mul_lt_mul_of_pos_right hcoef hc
  linarith

/-- Zero asymptotic space overhead at hybrid indexing `β_idx = 0⁺`. -/
theorem cSpaceBucket_zero : cSpaceBucket 0 = cFactoryBucket := by
  unfold cSpaceBucket
  ring

/-- Zero asymptotic precomputation overhead for all `β_idx ≤ βIdxCrit`. -/
theorem cPreBucket_eq_of_le_crit (β_idx : ℝ) (h : β_idx ≤ βIdxCrit) :
    cPreBucket β_idx = (Real.sqrt 6 / 2) * cFactoryBucket := by
  unfold cPreBucket
  apply max_eq_left
  have hexp : cFactoryBucket + βIdxCrit = (Real.sqrt 6 / 2) * cFactoryBucket := by
    unfold βIdxCrit
    ring
  linarith

/-- At hybrid indexing `β_idx = 0`, precomputation stays at `(√6 / 2) * cFactoryBucket`. -/
theorem cPreBucket_zero : cPreBucket 0 = (Real.sqrt 6 / 2) * cFactoryBucket :=
  cPreBucket_eq_of_le_crit 0 (le_of_lt βIdxCrit_pos)

/-- Above the critical indexing exponent `β_idx ≥ βIdxCrit`, precomputation matches storage. -/
theorem cPreBucket_eq_cSpaceBucket_of_ge_crit (β_idx : ℝ) (h : βIdxCrit ≤ β_idx) :
    cPreBucket β_idx = cSpaceBucket β_idx := by
  unfold cPreBucket cSpaceBucket
  apply max_eq_right
  have hexp : cFactoryBucket + βIdxCrit = (Real.sqrt 6 / 2) * cFactoryBucket := by
    unfold βIdxCrit
    ring
  linarith

/-- At full indexing `β_idx = cFactoryBucket / 2`, storage equals `(3 / 2) * cFactoryBucket`. -/
theorem cSpaceBucket_full :
    cSpaceBucket (cFactoryBucket / 2) = (3 / 2) * cFactoryBucket := by
  unfold cSpaceBucket
  ring

/-- At full indexing `β_idx = cFactoryBucket / 2`, precomputation equals `(3 / 2) * cFactoryBucket`. -/
theorem cPreBucket_full :
    cPreBucket (cFactoryBucket / 2) = (3 / 2) * cFactoryBucket := by
  rw [cPreBucket_eq_cSpaceBucket_of_ge_crit (cFactoryBucket / 2)
        (le_of_lt βIdxCrit_lt_half_cFactoryBucket),
      cSpaceBucket_full]

/-- Exact cube of the full-indexing exponent: `((3 / 2) * c_Factory)^3 = 3 * (5 + 2 √6) / 2`. -/
theorem cPreBucket_full_cube :
    cPreBucket (cFactoryBucket / 2) ^ 3 = (3 * (5 + 2 * Real.sqrt 6)) / 2 := by
  rw [cPreBucket_full, mul_pow, cFactoryBucket_cube]
  ring

theorem cSpaceBucket_monotone {β₁ β₂ : ℝ} (h : β₁ ≤ β₂) :
    cSpaceBucket β₁ ≤ cSpaceBucket β₂ := by
  unfold cSpaceBucket
  linarith

theorem cPreBucket_monotone {β₁ β₂ : ℝ} (h : β₁ ≤ β₂) :
    cPreBucket β₁ ≤ cPreBucket β₂ := by
  unfold cPreBucket
  exact max_le_max_left _ (by linarith)

/-! ### Part 2: Projective-Residue Divisibility Invariance (`103` §1.1) -/

/-- Evaluation of a degree-`d` homogeneous polynomial
`F(X, Y) = ∑_{i=0}^d c_i X^i Y^{d - i}` at `(a, b) ∈ ℤ²`. -/
def evalHomog (d : ℕ) (c : ℕ → ℤ) (a b : ℤ) : ℤ :=
  ∑ i ∈ Finset.range (d + 1), c i * a ^ i * b ^ (d - i)

/-- Evaluation of the dehomogenized univariate polynomial
`f(x) = ∑_{i=0}^d c_i x^i` at `x ∈ ℤ`. -/
def evalPoly (d : ℕ) (c : ℕ → ℤ) (x : ℤ) : ℤ :=
  ∑ i ∈ Finset.range (d + 1), c i * x ^ i

/-- Every coprime pair `(p, b)` admits a modular inverse `b_inv` satisfying `p ∣ b * b_inv - 1`. -/
theorem exists_modInv_of_isCoprime {p b : ℤ} (h : IsCoprime p b) :
    ∃ b_inv : ℤ, p ∣ b * b_inv - 1 := by
  rcases h with ⟨x, y, hxy⟩
  refine ⟨y, ⟨-x, ?_⟩⟩
  have h1 : b * y - 1 = (x * p + y * b - 1) + p * (-x) := by ring
  rw [hxy] at h1
  linarith

/-- If `(a, b)` are coprime and `p ∣ b`, then `p` is coprime to `a`. -/
theorem isCoprime_of_isCoprime_of_dvd {p a b : ℤ}
    (hab : IsCoprime a b) (hpb : p ∣ b) : IsCoprime p a := by
  rcases hab with ⟨x, y, hxy⟩
  rcases hpb with ⟨k, rfl⟩
  refine ⟨y * k, x, ?_⟩
  have h1 : y * k * p + x * a = x * a + y * (p * k) := by ring
  rw [h1, hxy]

/-- Linear-form projective-residue characterization: whenever `b_inv` is a modular inverse
of `b` mod `p`, `p ∣ (a - r * b)` holds iff `p ∣ (a * b_inv - r)`. -/
theorem linear_dvd_iff_projResidue (p a b b_inv r : ℤ)
    (hinv : p ∣ b * b_inv - 1) :
    p ∣ a - r * b ↔ p ∣ a * b_inv - r := by
  constructor
  · intro h
    have hid : a * b_inv - r = (a - r * b) * b_inv + r * (b * b_inv - 1) := by ring
    rw [hid]
    exact dvd_add (dvd_mul_of_dvd_left h b_inv) (dvd_mul_of_dvd_right hinv r)
  · intro h
    have hid : a - r * b = (a * b_inv - r) * b - a * (b * b_inv - 1) := by ring
    rw [hid]
    exact dvd_sub (dvd_mul_of_dvd_left h b) (dvd_mul_of_dvd_right hinv a)

/-- Linear-form projective-residue invariance: if `(a₁, b₁)` and `(a₂, b₂)` share the same
target-independent projective residue `a * b⁻¹ mod p`, then `p ∣ (a₁ - r * b₁) ↔ p ∣ (a₂ - r * b₂)`
for every target root `r`. -/
theorem linear_dvd_invariance (p a₁ b₁ u₁ a₂ b₂ u₂ r : ℤ)
    (hu₁ : p ∣ b₁ * u₁ - 1) (hu₂ : p ∣ b₂ * u₂ - 1)
    (hres : p ∣ a₁ * u₁ - a₂ * u₂) :
    p ∣ a₁ - r * b₁ ↔ p ∣ a₂ - r * b₂ := by
  rw [linear_dvd_iff_projResidue p a₁ b₁ u₁ r hu₁,
      linear_dvd_iff_projResidue p a₂ b₂ u₂ r hu₂]
  have hdiff : p ∣ (a₁ * u₁ - r) - (a₂ * u₂ - r) := by
    have hid : (a₁ * u₁ - r) - (a₂ * u₂ - r) = a₁ * u₁ - a₂ * u₂ := by ring
    rw [hid]
    exact hres
  exact dvd_iff_of_dvd_sub hdiff

/-- Homogeneous-polynomial projective-residue characterization: whenever `p ∣ b * b_inv - 1`,
`p ∣ F(a, b)` holds iff `p ∣ f(a * b_inv)`. -/
theorem evalHomog_dvd_iff_evalPoly_projResidue (d : ℕ) (c : ℕ → ℤ) (p a b b_inv : ℤ)
    (hinv : p ∣ b * b_inv - 1) :
    p ∣ evalHomog d c a b ↔ p ∣ evalPoly d c (a * b_inv) := by
  constructor
  · intro h
    have hdiff : p ∣ b_inv ^ d * evalHomog d c a b - evalPoly d c (a * b_inv) := by
      unfold evalHomog evalPoly
      rw [Finset.mul_sum, ← Finset.sum_sub_distrib]
      apply Finset.dvd_sum
      intro i hi
      have hid_le : i ≤ d := Nat.lt_succ_iff.mp (Finset.mem_range.mp hi)
      have hpow : b_inv ^ d = b_inv ^ i * b_inv ^ (d - i) := by
        rw [← pow_add, Nat.add_sub_of_le hid_le]
      have hterm :
          b_inv ^ d * (c i * a ^ i * b ^ (d - i)) - c i * (a * b_inv) ^ i =
            c i * (a * b_inv) ^ i * ((b * b_inv) ^ (d - i) - 1) := by
        rw [hpow, mul_pow, mul_pow]
        ring
      rw [hterm]
      exact dvd_mul_of_dvd_right (dvd_pow_sub_one hinv (d - i)) _
    exact (dvd_iff_of_dvd_sub hdiff).mp (dvd_mul_of_dvd_right h (b_inv ^ d))
  · intro h
    have hdiff : p ∣ b ^ d * evalPoly d c (a * b_inv) - evalHomog d c a b := by
      unfold evalHomog evalPoly
      rw [Finset.mul_sum, ← Finset.sum_sub_distrib]
      apply Finset.dvd_sum
      intro i hi
      have hid_le : i ≤ d := Nat.lt_succ_iff.mp (Finset.mem_range.mp hi)
      have hpow : b ^ d = b ^ i * b ^ (d - i) := by
        rw [← pow_add, Nat.add_sub_of_le hid_le]
      have hterm :
          b ^ d * (c i * (a * b_inv) ^ i) - c i * a ^ i * b ^ (d - i) =
            c i * a ^ i * b ^ (d - i) * ((b * b_inv) ^ i - 1) := by
        rw [hpow, mul_pow, mul_pow]
        ring
      rw [hterm]
      exact dvd_mul_of_dvd_right (dvd_pow_sub_one hinv i) _
    exact (dvd_iff_of_dvd_sub hdiff).mp (dvd_mul_of_dvd_right h (b ^ d))

/-- Homogeneous-polynomial projective-residue invariance: if `(a₁, b₁)` and `(a₂, b₂)` share
the same target-independent projective residue mod `p`, then `p ∣ F(a₁, b₁) ↔ p ∣ F(a₂, b₂)`
for every target homogeneous form `F`. -/
theorem evalHomog_dvd_invariance (d : ℕ) (c : ℕ → ℤ) (p a₁ b₁ u₁ a₂ b₂ u₂ : ℤ)
    (hu₁ : p ∣ b₁ * u₁ - 1) (hu₂ : p ∣ b₂ * u₂ - 1)
    (hres : p ∣ a₁ * u₁ - a₂ * u₂) :
    p ∣ evalHomog d c a₁ b₁ ↔ p ∣ evalHomog d c a₂ b₂ := by
  rw [evalHomog_dvd_iff_evalPoly_projResidue d c p a₁ b₁ u₁ hu₁,
      evalHomog_dvd_iff_evalPoly_projResidue d c p a₂ b₂ u₂ hu₂]
  have hdiff : p ∣ evalPoly d c (a₁ * u₁) - evalPoly d c (a₂ * u₂) := by
    unfold evalPoly
    rw [← Finset.sum_sub_distrib]
    apply Finset.dvd_sum
    intro i _
    have hterm :
        c i * (a₁ * u₁) ^ i - c i * (a₂ * u₂) ^ i =
          c i * ((a₁ * u₁) ^ i - (a₂ * u₂) ^ i) := by ring
    rw [hterm]
    exact dvd_mul_of_dvd_right (dvd_pow_sub_pow hres i) (c i)
  exact dvd_iff_of_dvd_sub hdiff

/-- Point at infinity `∞ ∈ ℙ¹(𝔽_p)` characterization: when `p ∣ b` and `a` is invertible mod `p`,
`p ∣ F(a, b)` holds iff `p` divides the leading coefficient `c d`. -/
theorem evalHomog_dvd_at_infinity (d : ℕ) (c : ℕ → ℤ) (p a b a_inv : ℤ)
    (hb : p ∣ b) (hinv : p ∣ a * a_inv - 1) :
    p ∣ evalHomog d c a b ↔ p ∣ c d := by
  have hsplit :
      evalHomog d c a b - c d * a ^ d =
        ∑ i ∈ Finset.range d, c i * a ^ i * b ^ (d - i) := by
    unfold evalHomog
    rw [Finset.sum_range_succ, Nat.sub_self, pow_zero, mul_one, add_sub_cancel_right]
  have hlow : p ∣ evalHomog d c a b - c d * a ^ d := by
    rw [hsplit]
    apply Finset.dvd_sum
    intro i hi
    have hlt : i < d := Finset.mem_range.mp hi
    have hpos : 1 ≤ d - i := Nat.sub_pos_of_lt hlt
    have hsub : d - i = (d - i - 1) + 1 := (Nat.sub_add_cancel hpos).symm
    rw [hsub, pow_succ]
    exact dvd_mul_of_dvd_right (dvd_mul_of_dvd_right hb _) _
  rw [dvd_iff_of_dvd_sub hlow]
  constructor
  · intro h
    have hid : c d = (c d * a ^ d) * a_inv ^ d - c d * ((a * a_inv) ^ d - 1) := by
      rw [mul_pow]
      ring
    rw [hid]
    exact dvd_sub (dvd_mul_of_dvd_left h (a_inv ^ d))
      (dvd_mul_of_dvd_right (dvd_pow_sub_one hinv d) (c d))
  · intro h
    exact dvd_mul_of_dvd_left h (a ^ d)

/-- Point at infinity `∞ ∈ ℙ¹(𝔽_p)` for any coprime pair `(a, b)` with `p ∣ b`. -/
theorem evalHomog_dvd_at_infinity_of_coprime (d : ℕ) (c : ℕ → ℤ) (p a b : ℤ)
    (hab : IsCoprime a b) (hb : p ∣ b) :
    p ∣ evalHomog d c a b ↔ p ∣ c d := by
  obtain ⟨a_inv, hinv⟩ := exists_modInv_of_isCoprime (isCoprime_of_isCoprime_of_dvd hab hb)
  exact evalHomog_dvd_at_infinity d c p a b a_inv hb hinv

/-! ### Part 3: Unconditional Anchor-Set Entropy & Oracle Lower Bound (`103` Theorem 2.1) -/

/-- Unconditional unbounded-oracle lower bound on the online exponent for exponential-anchor
factories (`K = 2^{γ n}`, `γ ∈ (0, 1/2]`): `c_info = (8 / 3)^{1/3} ≈ 1.3867225`. -/
noncomputable def cInfoOracle : ℝ :=
  ((8 : ℝ) / 3) ^ ((1 : ℝ) / 3)

theorem cInfoOracle_pos : 0 < cInfoOracle := by
  unfold cInfoOracle
  exact Real.rpow_pos_of_pos (by norm_num) _

theorem cInfoOracle_cube : cInfoOracle ^ 3 = 8 / 3 := by
  unfold cInfoOracle
  exact rpow_one_third_cube (by norm_num)

theorem cInfoOracle_bounds :
    (138 : ℝ) / 100 < cInfoOracle ∧ cInfoOracle < (139 : ℝ) / 100 := by
  constructor
  · apply lt_of_cube_lt
    rw [cInfoOracle_cube]
    norm_num
  · apply lt_of_cube_lt
    rw [cInfoOracle_cube]
    norm_num

theorem cInfoOracle_lt_cFactoryBucket : cInfoOracle < cFactoryBucket := by
  apply lt_of_cube_lt
  rw [cInfoOracle_cube, cFactoryBucket_cube]
  have hsq6 : (2 : ℝ) < Real.sqrt 6 := sqrt_six_gt_two
  linarith

/-- Sign inequality `(u - 1) * ((1 - γ) * u - γ) ≥ 0` for `γ ≤ 1/2` and `u ≥ 1`,
used in `103` Theorem 2.1(1)'s anchor-set entropy minimization. -/
theorem anchor_ratio_nonneg {γ u : ℝ} (hγ : γ ≤ (1 : ℝ) / 2) (hu : 1 ≤ u) :
    0 ≤ (u - 1) * ((1 - γ) * u - γ) := by
  have h1 : 0 ≤ u - 1 := by linarith
  have h2 : 0 ≤ 1 - γ := by linarith
  have h3 : (1 - γ) * 1 ≤ (1 - γ) * u := mul_le_mul_of_nonneg_left hu h2
  have h4 : 0 ≤ (1 - γ) * u - γ := by linarith
  exact mul_nonneg h1 h4

end Classiquant.Factory.TwoPhaseBucket
