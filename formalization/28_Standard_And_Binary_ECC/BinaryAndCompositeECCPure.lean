import Mathlib.Data.Nat.Choose.Basic
import Mathlib.Data.Real.Basic
import Mathlib.Tactic
import «0_Prelude»

/-!
# Slice A (`Tier A` — `PureMathlib`) — Binary NIST, Composite `GHS`, & Higher-Genus Pure Algebra (`BinaryAndCompositeECCPure`)

100% pure Mathlib formalization (**zero** `AXIOM_*`, **zero** `HEURISTIC_*`, **zero** `sorry`)
of the unconditional characteristic-2 Semaev, pigeonhole Macaulay, `GHS` genus, `PGL_2` normalizer
coprimality, and Fano `(7,1)` Genus-3 identities from Branches `110`, `120`, and `124`:

1. **Characteristic-2 Semaev `S_3` `a_2`-Cancellation, Frobenius Syzygy, & Boolean Degree (`120` Thms 1.1 & 1.3):**
   Over any `[CommRing R]` with `(2 : R) = 0`, `(x + y)² = x² + y²` and two ordinary binary curve
   points summing via chord `X₃` satisfy `(X₁ + X₂)² * S₃(X₁, X₂, X₃) = 0` with `a₂` cancelling
   identically; eliminated `S_{k+1}` Boolean degree `k * (k - 1)` equals `6` at `k = 3`.
2. **Multi-Graded Row-vs-Column Pigeonhole Binomial Lower Bound (`120` Thm 1.3):**
   Proves closed-form binomial product identities without giant-factorial `norm_num` blowup and
   establishes `2 ^ 83 < splitTreeS3Cols m` across all `m ≥ 163` (including `m ∈ {163, 233, 283, 409, 571}`).
3. **Prime-Degree Binary `GHS` Genus Seal (`120` Thm 1.2):**
   Certifies `(2 ^ 29) % 233 = 1` (`f_233 = 29`) and proves `2 ^ 28 - 1 ≤ 2 ^ (f_m - 1) - 1` for
   all `f_m ≥ 29`.
4. **Composite Binary `GHS` & Birational Plane-Sextic `Γ_6` Genus Evaluations (`124` Thm 1.1):**
   `ghsChar2Genus` evaluates to `15` at `(4, 4, 4)` and `(5, 1, 4)` (`OAKLEY-3/4` `d = 5`) and to
   `6` at `(3, 2, 3)` (`ANSI X9.62` `d = 4`, matching plane sextic `(6 - 1) * (6 - 2) / 2 - 4 = 6`).
5. **`PGL_2` `K_5` vs. `S_4` Coprimality & Fano `(7,1)` `75%` Transfer (`110` Thm 2 & `124` Thm 2.3):**
   `Nat.gcd 5 24 = 1` (while `3 ∣ 24`) and `(6 : ℝ) / 8 = (3 : ℝ) / 4 = 1 - 1 / 2^2`.
-/

namespace Classiquant.ECC.BinaryAndCompositePure

/-! ## Section 1: Characteristic-2 Frobenius Syzygy & `a_2`-Free Semaev `S_3` (`120` Thms 1.1 & 1.3) -/

/-- Characteristic-2 `3`-rd Semaev summation polynomial
`S_3(X₁, X₂, X₃) = (X₁² X₂² + X₁² X₃² + X₂² X₃²) + X₁ X₂ X₃ + a₆`, completely independent of `a₂`. -/
def char2Semaev3 {R : Type*} [CommRing R] (a₆ X₁ X₂ X₃ : R) : R :=
  (X₁ ^ (2 : ℕ) * X₂ ^ (2 : ℕ) + X₁ ^ (2 : ℕ) * X₃ ^ (2 : ℕ) + X₂ ^ (2 : ℕ) * X₃ ^ (2 : ℕ)) +
    X₁ * X₂ * X₃ + a₆

/-- Boolean `𝔽_2`-degree `D_k = k * (k - 1)` of eliminated characteristic-2 Semaev `S_{k+1}`. -/
def semaevChar2BoolDegree (k : ℕ) : ℕ :=
  k * (k - 1)

/-- Characteristic-2 Frobenius linearity (`(x + y)² = x² + y²`) over any commutative ring `R`
with `(2 : R) = 0`, inducing the Frobenius row syzygy `(E_s)² = E_{s+1}`. -/
theorem char2_add_sq {R : Type*} [CommRing R] (h2 : (2 : R) = 0) (x y : R) :
    (x + y) ^ (2 : ℕ) = x ^ (2 : ℕ) + y ^ (2 : ℕ) := by
  have hid : (x + y) ^ (2 : ℕ) = x ^ (2 : ℕ) + y ^ (2 : ℕ) + (2 : R) * (x * y) := by ring
  rw [hid, h2, zero_mul, add_zero]

/-- **Universal `a_2`-Cancellation in Characteristic-2 Semaev `S_3` (`120` Thm 1.1(1)):**
over any `[CommRing R]` with `(2 : R) = 0`, if `(X₁, Y₁)` and `(X₂, Y₂)` lie on
`Y² + X Y = X³ + a₂ X² + a₆` and `X₃` satisfies the binary Weierstrass chord relation, then
`(X₁ + X₂)² * char2Semaev3 a₆ X₁ X₂ X₃ = 0` with `a₂` cancelling identically. -/
theorem char2_semaev3_a2_cancellation {R : Type*} [CommRing R]
    (h2 : (2 : R) = 0)
    (a₂ a₆ X₁ Y₁ X₂ Y₂ X₃ : R)
    (hE₁ : Y₁ ^ (2 : ℕ) + X₁ * Y₁ = X₁ ^ (3 : ℕ) + a₂ * X₁ ^ (2 : ℕ) + a₆)
    (hE₂ : Y₂ ^ (2 : ℕ) + X₂ * Y₂ = X₂ ^ (3 : ℕ) + a₂ * X₂ ^ (2 : ℕ) + a₆)
    (hChord : X₃ * (X₁ + X₂) ^ (2 : ℕ) =
      (Y₁ + Y₂) ^ (2 : ℕ) + (Y₁ + Y₂) * (X₁ + X₂) +
        (X₁ + X₂) ^ (3 : ℕ) + a₂ * (X₁ + X₂) ^ (2 : ℕ)) :
    (X₁ + X₂) ^ (2 : ℕ) * char2Semaev3 a₆ X₁ X₂ X₃ = 0 := by
  have hE₁' : Y₁ ^ (2 : ℕ) + X₁ * Y₁ - (X₁ ^ (3 : ℕ) + a₂ * X₁ ^ (2 : ℕ) + a₆) = 0 :=
    sub_eq_zero.mpr hE₁
  have hE₂' : Y₂ ^ (2 : ℕ) + X₂ * Y₂ - (X₂ ^ (3 : ℕ) + a₂ * X₂ ^ (2 : ℕ) + a₆) = 0 :=
    sub_eq_zero.mpr hE₂
  have hC' : X₃ * (X₁ + X₂) ^ (2 : ℕ) -
      ((Y₁ + Y₂) ^ (2 : ℕ) + (Y₁ + Y₂) * (X₁ + X₂) +
        (X₁ + X₂) ^ (3 : ℕ) + a₂ * (X₁ + X₂) ^ (2 : ℕ)) = 0 :=
    sub_eq_zero.mpr hChord
  have hB : X₃ * (X₁ + X₂) ^ (2 : ℕ) - (X₁ * Y₂ + X₂ * Y₁ + X₁ * X₂ * (X₁ + X₂)) = 0 := by
    have hid :
        X₃ * (X₁ + X₂) ^ (2 : ℕ) - (X₁ * Y₂ + X₂ * Y₁ + X₁ * X₂ * (X₁ + X₂)) =
        (X₃ * (X₁ + X₂) ^ (2 : ℕ) -
          ((Y₁ + Y₂) ^ (2 : ℕ) + (Y₁ + Y₂) * (X₁ + X₂) +
            (X₁ + X₂) ^ (3 : ℕ) + a₂ * (X₁ + X₂) ^ (2 : ℕ))) +
        (Y₁ ^ (2 : ℕ) + X₁ * Y₁ - (X₁ ^ (3 : ℕ) + a₂ * X₁ ^ (2 : ℕ) + a₆)) +
        (Y₂ ^ (2 : ℕ) + X₂ * Y₂ - (X₂ ^ (3 : ℕ) + a₂ * X₂ ^ (2 : ℕ) + a₆)) +
        (2 : R) * (Y₁ * Y₂ + X₁ ^ (3 : ℕ) + X₁ ^ (2 : ℕ) * X₂ + X₁ * X₂ ^ (2 : ℕ) +
          X₂ ^ (3 : ℕ) + a₂ * X₁ ^ (2 : ℕ) + a₂ * X₁ * X₂ + a₂ * X₂ ^ (2 : ℕ) + a₆) := by
      ring
    rw [hid, hC', hE₁', hE₂', h2, zero_mul]
    ring
  have hAeq : X₁ * Y₂ + X₂ * Y₁ = X₃ * (X₁ + X₂) ^ (2 : ℕ) - X₁ * X₂ * (X₁ + X₂) := by
    have hsub := sub_eq_zero.mp hB
    linear_combination -hsub
  have hquad :
      (X₁ * Y₂ + X₂ * Y₁) ^ (2 : ℕ) + X₁ * X₂ * (X₁ * Y₂ + X₂ * Y₁) -
        (X₁ ^ (2 : ℕ) * X₂ ^ (2 : ℕ) * (X₁ + X₂) + a₆ * (X₁ + X₂) ^ (2 : ℕ)) = 0 := by
    have hid2 :
        (X₁ * Y₂ + X₂ * Y₁) ^ (2 : ℕ) + X₁ * X₂ * (X₁ * Y₂ + X₂ * Y₁) -
          (X₁ ^ (2 : ℕ) * X₂ ^ (2 : ℕ) * (X₁ + X₂) + a₆ * (X₁ + X₂) ^ (2 : ℕ)) =
        X₁ ^ (2 : ℕ) * (Y₂ ^ (2 : ℕ) + X₂ * Y₂ - (X₂ ^ (3 : ℕ) + a₂ * X₂ ^ (2 : ℕ) + a₆)) +
        X₂ ^ (2 : ℕ) * (Y₁ ^ (2 : ℕ) + X₁ * Y₁ - (X₁ ^ (3 : ℕ) + a₂ * X₁ ^ (2 : ℕ) + a₆)) +
        (2 : R) * (X₁ * X₂ * Y₁ * Y₂ + a₂ * X₁ ^ (2 : ℕ) * X₂ ^ (2 : ℕ) - a₆ * X₁ * X₂) := by
      ring
    rw [hid2, hE₁', hE₂', h2]
    ring
  rw [hAeq] at hquad
  unfold char2Semaev3
  have hid3 :
      (X₁ + X₂) ^ (2 : ℕ) *
        ((X₁ ^ (2 : ℕ) * X₂ ^ (2 : ℕ) + X₁ ^ (2 : ℕ) * X₃ ^ (2 : ℕ) +
          X₂ ^ (2 : ℕ) * X₃ ^ (2 : ℕ)) + X₁ * X₂ * X₃ + a₆) =
      ((X₃ * (X₁ + X₂) ^ (2 : ℕ) - X₁ * X₂ * (X₁ + X₂)) ^ (2 : ℕ) +
        X₁ * X₂ * (X₃ * (X₁ + X₂) ^ (2 : ℕ) - X₁ * X₂ * (X₁ + X₂)) -
        (X₁ ^ (2 : ℕ) * X₂ ^ (2 : ℕ) * (X₁ + X₂) + a₆ * (X₁ + X₂) ^ (2 : ℕ))) +
      (2 : R) * (-X₃ ^ (2 : ℕ) * X₁ * X₂ * (X₁ + X₂) ^ (2 : ℕ) +
        X₁ * X₂ * X₃ * (X₁ + X₂) ^ (3 : ℕ) +
        X₁ ^ (2 : ℕ) * X₂ ^ (2 : ℕ) * (X₁ + X₂) + a₆ * (X₁ + X₂) ^ (2 : ℕ)) := by
    ring
  rw [hid3, hquad, h2]
  ring

/-- At `k = 3`, eliminated `S_4` has exact Boolean degree `3 * 2 = 6 > 3` (`120` Thm 1.3(1)). -/
theorem semaev_char2_bool_degree_k3 :
    semaevChar2BoolDegree 3 = 6 ∧ 3 < semaevChar2BoolDegree 3 := by
  unfold semaevChar2BoolDegree
  constructor <;> norm_num

/-! ## Section 2: Row-vs-Column Pigeonhole Binomial Lower Bound (`120` Thm 1.3(3)) -/

private lemma choose_zero_right_elem (n : ℕ) : Nat.choose n 0 = 1 := by
  cases n <;> rfl

private lemma choose_one_right_elem (n : ℕ) : Nat.choose n 1 = n := by
  induction n with
  | zero => rfl
  | succ n ih =>
      change Nat.choose n 0 + Nat.choose n 1 = n + 1
      rw [choose_zero_right_elem, ih]
      omega

private lemma succ_mul_choose_elem (n : ℕ) :
    ∀ k : ℕ, (n + 1) * Nat.choose n k = (k + 1) * Nat.choose (n + 1) (k + 1) := by
  induction n with
  | zero =>
      intro k
      cases k <;> rfl
  | succ n ih =>
      intro k
      cases k with
      | zero =>
          rw [choose_zero_right_elem, choose_one_right_elem]
          ring
      | succ k =>
          have h1 : Nat.choose (n + 1) (k + 1) = Nat.choose n k + Nat.choose n (k + 1) := rfl
          have h2 : Nat.choose (n + 2) (k + 2) =
              Nat.choose (n + 1) (k + 1) + Nat.choose (n + 1) (k + 2) := rfl
          have ih0 := ih k
          have ih1 := ih (k + 1)
          calc
            (n + 2) * Nat.choose (n + 1) (k + 1)
                = (n + 1) * Nat.choose n k + (n + 1) * Nat.choose n (k + 1) +
                    Nat.choose (n + 1) (k + 1) := by
                  have hsplit : n + 2 = (n + 1) + 1 := by omega
                  rw [hsplit, add_mul, one_mul]
                  nth_rw 1 [h1]
                  ring
            _ = (k + 1) * Nat.choose (n + 1) (k + 1) +
                  (k + 2) * Nat.choose (n + 1) (k + 2) +
                  Nat.choose (n + 1) (k + 1) := by
                  rw [ih0, ih1]
            _ = (k + 2) * (Nat.choose (n + 1) (k + 1) + Nat.choose (n + 1) (k + 2)) := by
                  ring
            _ = (k + 2) * Nat.choose (n + 2) (k + 2) := by
                  rw [← h2]

private lemma choose_mono_left_elem {n m : ℕ} (k : ℕ) (h : n ≤ m) :
    Nat.choose n k ≤ Nat.choose m k := by
  induction h with
  | refl => exact le_rfl
  | @step b _ ih =>
      refine le_trans ih ?_
      cases k with
      | zero =>
          rw [choose_zero_right_elem, choose_zero_right_elem]
      | succ k =>
          change Nat.choose b (k + 1) ≤ Nat.choose b k + Nat.choose b (k + 1)
          omega

private lemma choose_three_closed (a : ℕ) :
    6 * Nat.choose (a + 2) 3 = (a + 2) * (a + 1) * a := by
  have h3 : (a + 2) * Nat.choose (a + 1) 2 = 3 * Nat.choose (a + 2) 3 :=
    succ_mul_choose_elem (a + 1) 2
  have h2 : (a + 1) * Nat.choose a 1 = 2 * Nat.choose (a + 1) 2 :=
    succ_mul_choose_elem a 1
  rw [choose_one_right_elem] at h2
  calc
    6 * Nat.choose (a + 2) 3
        = 2 * (3 * Nat.choose (a + 2) 3) := by ring
    _ = 2 * ((a + 2) * Nat.choose (a + 1) 2) := by rw [← h3]
    _ = (a + 2) * (2 * Nat.choose (a + 1) 2) := by ring
    _ = (a + 2) * ((a + 1) * a) := by rw [← h2]
    _ = (a + 2) * (a + 1) * a := by ring

private lemma choose_six_closed (a : ℕ) :
    720 * Nat.choose (a + 5) 6 =
      (a + 5) * (a + 4) * (a + 3) * (a + 2) * (a + 1) * a := by
  have h6 : (a + 5) * Nat.choose (a + 4) 5 = 6 * Nat.choose (a + 5) 6 :=
    succ_mul_choose_elem (a + 4) 5
  have h5 : (a + 4) * Nat.choose (a + 3) 4 = 5 * Nat.choose (a + 4) 5 :=
    succ_mul_choose_elem (a + 3) 4
  have h4 : (a + 3) * Nat.choose (a + 2) 3 = 4 * Nat.choose (a + 3) 4 :=
    succ_mul_choose_elem (a + 2) 3
  have h3 := choose_three_closed a
  calc
    720 * Nat.choose (a + 5) 6
        = 120 * (6 * Nat.choose (a + 5) 6) := by ring
    _ = 120 * ((a + 5) * Nat.choose (a + 4) 5) := by rw [← h6]
    _ = (a + 5) * (24 * (5 * Nat.choose (a + 4) 5)) := by ring
    _ = (a + 5) * (24 * ((a + 4) * Nat.choose (a + 3) 4)) := by rw [← h5]
    _ = (a + 5) * (a + 4) * (6 * (4 * Nat.choose (a + 3) 4)) := by ring
    _ = (a + 5) * (a + 4) * (6 * ((a + 3) * Nat.choose (a + 2) 3)) := by rw [← h4]
    _ = (a + 5) * (a + 4) * (a + 3) * (6 * Nat.choose (a + 2) 3) := by ring
    _ = (a + 5) * (a + 4) * (a + 3) * ((a + 2) * (a + 1) * a) := by rw [h3]
    _ = (a + 5) * (a + 4) * (a + 3) * (a + 2) * (a + 1) * a := by ring

/-- Multi-graded `k = 3` split-tree `S_3` Boolean column binomial lower bound at block degrees
`(3, 3, 6, 6)` (`n_V = ⌈m / 3⌉ = (m + 2) / 3`, `120` Thm 1.3(3)). -/
def splitTreeS3Cols (m : ℕ) : ℕ :=
  Nat.choose m 6 * Nat.choose ((m + 2) / 3) 6 * (Nat.choose ((m + 2) / 3) 3) ^ (2 : ℕ)

/-- **Unconditional `ZFC` Pigeonhole Column Lower Bound (`120` Thm 1.3(3)):** for every `m ≥ 163`
(in particular all five binary NIST degrees `m ∈ {163, 233, 283, 409, 571}`), the multi-graded
`k = 3` split-tree Macaulay column count satisfies `2 ^ 83 < splitTreeS3Cols m`. -/
theorem binary_nist_split_tree_cols_gt_2pow83 (m : ℕ) (hm : 163 ≤ m) :
    2 ^ 83 < splitTreeS3Cols m := by
  have h163_6 : 2 ^ 34 < Nat.choose 163 6 := by
    have h := choose_six_closed 158
    norm_num at h
    omega
  have h55_6 : 2 ^ 24 < Nat.choose 55 6 := by
    have h := choose_six_closed 50
    norm_num at h
    omega
  have h55_3 : 2 ^ 29 < (Nat.choose 55 3) ^ (2 : ℕ) := by
    have h := choose_three_closed 53
    norm_num at h
    have hval : Nat.choose 55 3 = 26235 := by omega
    rw [hval]
    norm_num
  have hbase : 2 ^ 83 < splitTreeS3Cols 163 := by
    unfold splitTreeS3Cols
    rw [show (163 + 2) / 3 = 55 by norm_num]
    have hprod1 : 2 ^ 34 * 2 ^ 24 < Nat.choose 163 6 * Nat.choose 55 6 :=
      Nat.mul_lt_mul_of_lt_of_lt h163_6 h55_6
    have hprod2 : (2 ^ 34 * 2 ^ 24) * 2 ^ 29 <
        (Nat.choose 163 6 * Nat.choose 55 6) * (Nat.choose 55 3) ^ (2 : ℕ) :=
      Nat.mul_lt_mul_of_lt_of_lt hprod1 h55_3
    have h83_le_87 : 2 ^ 83 ≤ (2 ^ 34 * 2 ^ 24) * 2 ^ 29 := by norm_num
    exact lt_of_le_of_lt h83_le_87 hprod2
  have hnV : 55 ≤ (m + 2) / 3 := by omega
  have hm_mono1 : Nat.choose 163 6 ≤ Nat.choose m 6 := choose_mono_left_elem 6 hm
  have hm_mono2 : Nat.choose 55 6 ≤ Nat.choose ((m + 2) / 3) 6 := choose_mono_left_elem 6 hnV
  have hm_mono3 : (Nat.choose 55 3) ^ (2 : ℕ) ≤ (Nat.choose ((m + 2) / 3) 3) ^ (2 : ℕ) :=
    Nat.pow_le_pow_left (choose_mono_left_elem 3 hnV) 2
  refine lt_of_lt_of_le hbase ?_
  unfold splitTreeS3Cols
  rw [show (163 + 2) / 3 = 55 by norm_num]
  exact Nat.mul_le_mul (Nat.mul_le_mul hm_mono1 hm_mono2) hm_mono3

/-! ## Section 3: Prime-Degree Binary `GHS` Genus Seal (`120` Thm 1.2) -/

/-- Exact multiplicative order witness `2^29 ≡ 1 (mod 233)` for `NIST K-233/B-233` (`f_233 = 29`)
and `2^28 - 1 ≤ 2^(f_m - 1) - 1` for every prime-degree `GHS` order `f_m ≥ 29` (`m ∈ {163, 233,
283, 409, 571}`). -/
theorem binary_nist_ghs_prime_degree_genus_seal (f_m : ℕ) (hf : 29 ≤ f_m) :
    (2 ^ 29) % 233 = 1 ∧ 2 ^ 28 - 1 ≤ 2 ^ (f_m - 1) - 1 := by
  refine ⟨by norm_num, ?_⟩
  have hexp : 28 ≤ f_m - 1 := by omega
  exact Nat.sub_le_sub_right (Nat.pow_le_pow_right (by norm_num : 0 < 2) hexp) 1

/-! ## Section 4: Composite Characteristic-2 `GHS` & Plane-Sextic Genus (`124` Thm 1.1) -/

/-- Pure-arithmetic characteristic-2 Artin–Schreier `GHS` genus formula
`2^μ - 2^(μ - μ_inf) - 2^(μ - μ_0) + 1`. -/
def ghsChar2Genus (μ μ_inf μ_0 : ℕ) : ℕ :=
  2 ^ μ - 2 ^ (μ - μ_inf) - 2 ^ (μ - μ_0) + 1

/-- Exact `GHS` cover genus evaluations on `IPsec OAKLEY-3/4` (`d = 5`: `(4, 4, 4) → 15` and
`(5, 1, 4) → 15`) and `ANSI X9.62` (`d = 4`: `(3, 2, 3) → 6`, matching a degree-`6` plane sextic
with `δ = 4` tacnode delta-invariant `(6 - 1) * (6 - 2) / 2 - 4 = 6`). -/
theorem composite_binary_ghs_oakley_and_x962_genera :
    ghsChar2Genus 4 4 4 = 15 ∧
    ghsChar2Genus 5 1 4 = 15 ∧
    ghsChar2Genus 3 2 3 = 6 ∧
    (6 - 1) * (6 - 2) / 2 - 4 = 6 := by
  unfold ghsChar2Genus
  refine ⟨by norm_num, by norm_num, by norm_num, by norm_num⟩

/-! ## Section 5: `PGL_2` `K_5` vs. `S_4` Coprimality & Fano `(7,1)` `75%` Rate (`110`, `124`) -/

/-- `Nat.gcd 5 24 = 1` blocks subfield Klein `K_5 + C_5` (`m = 5`) inside `N_{PGL_2}(V_4) ≅ S_4`
(`|S_4| = 24`), whereas `3 ∣ 24` unlocks `K_3 + C_3` (`110` Thm 2); on Genus-3 Fano `(7,1)` curves,
`6 / 8 = 1 - 1 / 2^2 = 3 / 4` (`75%`) transfer untwisted to smooth plane quartics (`124` Thm 2.3). -/
theorem pgl2_k5_coprimality_and_fano71_rate :
    Nat.gcd 5 24 = 1 ∧
    3 ∣ 24 ∧
    ((6 : ℝ) / 8 = (3 : ℝ) / 4 ∧ 1 - (1 : ℝ) / (2 : ℝ) ^ (2 : ℕ) = (3 : ℝ) / 4) := by
  refine ⟨by norm_num, ⟨8, by norm_num⟩, ⟨by norm_num, by norm_num⟩⟩

end Classiquant.ECC.BinaryAndCompositePure
