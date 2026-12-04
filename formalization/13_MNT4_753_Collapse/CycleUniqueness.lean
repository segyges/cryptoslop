import «11_MNT4_Axioms»
import Mathlib.Data.Nat.Prime.Basic
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring

/-!
# ClassiQuant Folder `11` — Prime-Order MNT4/MNT6 2-Cycle Algebraic Uniqueness

This file proves the elementary polynomial identities for the Miyaji–Nakabayashi–Takano
`k = 4` / `k = 6` parameterization and establishes the algebraic uniqueness theorem for
prime-order `(4, 6)` elliptic-curve 2-cycles (`PrimeOrderMNT46Cycle`):
every prime-order `(4, 6)` 2-cycle with primes `p₄, p₆ > 30` satisfies `t₄ + t₆ = 2`
and is uniquely parameterized by a nonzero even integer `x` via
`p₄ = x² + x + 1`, `p₆ = x² + 1`, `t₄ = x + 1`, `t₆ = 1 - x`.

Zero `axiom`, zero `sorry`, and zero imports from `«12_MNT4_Heuristics»`.
-/

namespace Classiquant.MNT4.CycleUniqueness

open Classiquant.MNT4.Axioms

theorem mnt4_mnt6_reciprocity (x : ℤ) :
    mnt4_p x = mnt6_r x ∧ mnt4_r x = mnt6_p x :=
  ⟨rfl, rfl⟩

theorem mnt4_mnt6_order_and_trace_identities (x : ℤ) :
    mnt4_p x + 1 - mnt4_t x = mnt4_r x ∧
    mnt6_p x + 1 - mnt6_t x = mnt6_r x ∧
    mnt4_t x + mnt6_t x = 2 := by
  refine ⟨?_, ?_, ?_⟩
  · unfold mnt4_p mnt4_t mnt4_r; ring
  · unfold mnt6_p mnt6_t mnt6_r; ring
  · unfold mnt4_t mnt6_t; ring

theorem mnt4_mnt6_cm_disc_identity (x : ℤ) :
    4 * mnt4_p x - (mnt4_t x) ^ 2 = mnt46_cm_disc_quad x ∧
    4 * mnt6_p x - (mnt6_t x) ^ 2 = mnt46_cm_disc_quad x := by
  refine ⟨?_, ?_⟩
  · unfold mnt4_p mnt4_t mnt46_cm_disc_quad; ring
  · unfold mnt6_p mnt6_t mnt46_cm_disc_quad; ring

theorem mnt4_mnt6_cyclotomic_and_modular_identities (x : ℤ) :
    (mnt4_p x) ^ 2 + 1 = mnt4_r x * (x ^ 2 + 2 * x + 2) ∧
    (mnt6_p x) ^ 2 - mnt6_p x + 1 = mnt6_r x * (x ^ 2 - x + 1) ∧
    mnt4_p x - mnt4_r x = x ∧
    mnt6_p x - mnt6_r x = -x ∧
    x ^ 4 - x = x * (x - 1) * mnt4_p x := by
  refine ⟨?_, ?_, ?_, ?_, ?_⟩
  · unfold mnt4_p mnt4_r; ring
  · unfold mnt6_p mnt6_r; ring
  · unfold mnt4_p mnt4_r; ring
  · unfold mnt6_p mnt6_r; ring
  · unfold mnt4_p; ring

private lemma int_one_le_of_mul_pos {a b : ℤ} (ha : 0 < a) (hab : 0 < a * b) : 1 ≤ b := by
  by_contra h
  have hb : b ≤ 0 := by omega
  have hle : a * b ≤ 0 := mul_nonpos_of_nonneg_of_nonpos ha.le hb
  linarith only [hab, hle]

private lemma int_mod_two_cases (x : ℤ) :
    (∃ k : ℤ, x = 2 * k) ∨ (∃ k : ℤ, x = 2 * k + 1) := by
  by_cases h : x % 2 = 0
  · left; exact ⟨x / 2, by omega⟩
  · right; exact ⟨x / 2, by omega⟩

private lemma not_nat_odd_and_int_even {p : ℕ} {q : ℤ}
    (hp_odd : p % 2 = 1) (hp_even : (p : ℤ) = 2 * q) : False := by
  omega

theorem prime_order_mnt46_cycle_uniqueness (c : PrimeOrderMNT46Cycle) :
    c.t4 + c.t6 = 2 ∧
    ∃! x : ℤ,
      x ≠ 0 ∧
      (2 : ℤ) ∣ x ∧
      (c.p4 : ℤ) = mnt4_p x ∧
      (c.p6 : ℤ) = mnt6_p x ∧
      c.t4 = mnt4_t x ∧
      c.t6 = mnt6_t x := by
  have ht_sum : c.t4 + c.t6 = 2 := by linarith only [c.horder4, c.horder6]
  obtain ⟨x, hx_def⟩ : ∃ x : ℤ, x = c.t4 - 1 := ⟨c.t4 - 1, rfl⟩
  have ht4_eq : c.t4 = mnt4_t x := by
    unfold mnt4_t
    linarith only [hx_def]
  have ht6_eq : c.t6 = mnt6_t x := by
    unfold mnt6_t
    linarith only [hx_def, ht_sum]
  have hdiff : (c.p4 : ℤ) - (c.p6 : ℤ) = x := by
    linarith only [hx_def, c.horder4]
  have hp4_gt : (30 : ℤ) < (c.p4 : ℤ) := by exact_mod_cast c.hp4_gt
  have hp6_gt : (30 : ℤ) < (c.p6 : ℤ) := by exact_mod_cast c.hp6_gt
  have hm_exists : ∃ m : ℤ, x ^ 2 + 1 = (c.p6 : ℤ) * m := by
    rcases c.hphi4 with ⟨k4, hk4⟩
    refine ⟨k4 - ((c.p6 : ℤ) + 2 * x), ?_⟩
    have hp4_sub : (c.p4 : ℤ) = (c.p6 : ℤ) + x := by linarith only [hdiff]
    rw [hp4_sub] at hk4
    linarith only [hk4,
      show ((c.p6 : ℤ) + x) ^ 2 + 1 =
        (c.p6 : ℤ) ^ 2 + 2 * (c.p6 : ℤ) * x + (x ^ 2 + 1) by ring,
      show (c.p6 : ℤ) * (k4 - ((c.p6 : ℤ) + 2 * x)) =
        (c.p6 : ℤ) * k4 - (c.p6 : ℤ) ^ 2 - 2 * (c.p6 : ℤ) * x by ring]
  rcases hm_exists with ⟨m, hm_eq⟩
  have hn_exists : ∃ n : ℤ, x ^ 2 + x + 1 = (c.p4 : ℤ) * n := by
    rcases c.hphi6 with ⟨k6, hk6⟩
    refine ⟨k6 - ((c.p4 : ℤ) - 2 * x - 1), ?_⟩
    have hp6_sub : (c.p6 : ℤ) = (c.p4 : ℤ) - x := by linarith only [hdiff]
    rw [hp6_sub] at hk6
    linarith only [hk6,
      show ((c.p4 : ℤ) - x) ^ 2 - ((c.p4 : ℤ) - x) + 1 =
        (c.p4 : ℤ) ^ 2 - 2 * (c.p4 : ℤ) * x - (c.p4 : ℤ) + (x ^ 2 + x + 1) by ring,
      show (c.p4 : ℤ) * (k6 - ((c.p4 : ℤ) - 2 * x - 1)) =
        (c.p4 : ℤ) * k6 - (c.p4 : ℤ) ^ 2 + 2 * (c.p4 : ℤ) * x + (c.p4 : ℤ) by ring]
  rcases hn_exists with ⟨n, hn_eq⟩
  have hm_ge : 1 ≤ m :=
    int_one_le_of_mul_pos (by linarith only [hp6_gt])
      (by linarith only [hm_eq, sq_nonneg x])
  have hn_ge : 1 ≤ n :=
    int_one_le_of_mul_pos (by linarith only [hp4_gt])
      (by linarith only [hn_eq, sq_nonneg (2 * x + 1),
        show 4 * (x ^ 2 + x + 1) = (2 * x + 1) ^ 2 + 3 by ring])
  have ht4_lower : -((c.p4 : ℤ) - 1) < c.t4 := by
    by_contra h
    have h1 : (c.p4 : ℤ) - 1 ≤ -c.t4 := by linarith only [h]
    have h0 : (0 : ℤ) ≤ (c.p4 : ℤ) - 1 := by linarith only [hp4_gt]
    have hdiff_sq : (0 : ℤ) ≤ (-c.t4 - ((c.p4 : ℤ) - 1)) * (-c.t4 + ((c.p4 : ℤ) - 1)) :=
      mul_nonneg (by linarith only [h1]) (by linarith only [h0, h1])
    have hpos_prod : (0 : ℤ) < ((c.p4 : ℤ) - 6) * (c.p4 : ℤ) :=
      mul_pos (by linarith only [hp4_gt]) (by linarith only [hp4_gt])
    linarith only [c.hhasse4, hdiff_sq, hpos_prod,
      show (-c.t4 - ((c.p4 : ℤ) - 1)) * (-c.t4 + ((c.p4 : ℤ) - 1)) =
        c.t4 ^ 2 - ((c.p4 : ℤ) - 1) ^ 2 by ring,
      show ((c.p4 : ℤ) - 1) ^ 2 - 4 * (c.p4 : ℤ) =
        ((c.p4 : ℤ) - 6) * (c.p4 : ℤ) + 1 by ring]
  have hn_le : n ≤ 4 := by
    have hlt : x ^ 2 + x + 1 < 5 * (c.p4 : ℤ) := by
      have hx_id : x ^ 2 + x + 1 = c.t4 ^ 2 - c.t4 + 1 := by
        rw [hx_def]
        ring
      linarith only [hx_id, c.hhasse4, ht4_lower]
    have h5n : 1 ≤ 5 - n :=
      int_one_le_of_mul_pos (by linarith only [hp4_gt])
        (by linarith only [hn_eq, hlt,
          show (c.p4 : ℤ) * (5 - n) = 5 * (c.p4 : ℤ) - (c.p4 : ℤ) * n by ring])
    linarith only [h5n]
  have hrel : (n - 1) * (c.p4 : ℤ) = (m - 1) * (c.p6 : ℤ) := by
    linarith only [hn_eq, hm_eq, hdiff,
      show (n - 1) * (c.p4 : ℤ) = (c.p4 : ℤ) * n - (c.p4 : ℤ) by ring,
      show (m - 1) * (c.p6 : ℤ) = (c.p6 : ℤ) * m - (c.p6 : ℤ) by ring]
  have hp4_ne_p6 : c.p4 ≠ c.p6 := by
    intro h_eq
    have hx0 : x = 0 := by
      have h_eq' : (c.p4 : ℤ) = (c.p6 : ℤ) := by rw [h_eq]
      linarith only [hdiff, h_eq']
    have hmp : (0 : ℤ) ≤ (c.p6 : ℤ) * (m - 1) :=
      mul_nonneg (by linarith only [hp6_gt]) (by linarith only [hm_ge])
    have hm_eq0 : (1 : ℤ) = (c.p6 : ℤ) * m := by
      have hm' := hm_eq
      rw [hx0, show (0 : ℤ) ^ 2 + 1 = 1 by ring] at hm'
      exact hm'
    linarith only [hmp, hm_eq0, hp6_gt,
      show (c.p6 : ℤ) * (m - 1) = (c.p6 : ℤ) * m - (c.p6 : ℤ) by ring]
  have ha_exists : ∃ a : ℕ, (a : ℤ) = n - 1 :=
    ⟨(n - 1).toNat, Int.toNat_of_nonneg (by linarith only [hn_ge])⟩
  rcases ha_exists with ⟨a, ha_cast⟩
  have hb_exists : ∃ b : ℕ, (b : ℤ) = m - 1 :=
    ⟨(m - 1).toNat, Int.toNat_of_nonneg (by linarith only [hm_ge])⟩
  rcases hb_exists with ⟨b, hb_cast⟩
  have hab : a * c.p4 = b * c.p6 := by
    have hZ : ((a * c.p4 : ℕ) : ℤ) = ((b * c.p6 : ℕ) : ℤ) := by
      rw [Nat.cast_mul, Nat.cast_mul, ha_cast, hb_cast]
      exact hrel
    exact Int.ofNat.inj hZ
  have hp6_dvd_mul : c.p6 ∣ a * c.p4 := ⟨b, by rw [hab, mul_comm]⟩
  have hp6_dvd_a : c.p6 ∣ a := by
    rcases c.hp6_prime.dvd_mul.mp hp6_dvd_mul with h_dvd_a | h_dvd_p4
    · exact h_dvd_a
    · rcases c.hp4_prime.eq_one_or_self_of_dvd c.p6 h_dvd_p4 with h1 | hself
      · exact absurd h1 c.hp6_prime.ne_one
      · exact absurd hself.symm hp4_ne_p6
  have ha_lt : a < c.p6 := by
    have ha_lt_Z : (a : ℤ) < (c.p6 : ℤ) := by linarith only [ha_cast, hn_le, hp6_gt]
    exact_mod_cast ha_lt_Z
  have ha_zero : a = 0 := Nat.eq_zero_of_dvd_of_lt hp6_dvd_a ha_lt
  have hn_one : n = 1 := by
    have ha0_Z : (a : ℤ) = 0 := by rw [ha_zero]; rfl
    linarith only [ha_cast, ha0_Z]
  have hm_one : m = 1 := by
    have h0 : (m - 1) * (c.p6 : ℤ) = 0 := by
      rw [hn_one] at hrel
      linarith only [hrel]
    have hp6_ne : (c.p6 : ℤ) ≠ 0 := by linarith only [hp6_gt]
    have hm_sub : m - 1 = 0 := (mul_eq_zero.mp h0).resolve_right hp6_ne
    linarith only [hm_sub]
  have hp4_eq : (c.p4 : ℤ) = mnt4_p x := by
    unfold mnt4_p
    rw [hn_one] at hn_eq
    linarith only [hn_eq]
  have hp6_eq : (c.p6 : ℤ) = mnt6_p x := by
    unfold mnt6_p
    rw [hm_one] at hm_eq
    linarith only [hm_eq]
  have hx_ne : x ≠ 0 := by
    intro hx0
    have hp6_1 : (c.p6 : ℤ) = 1 := by
      have h6 := hp6_eq
      unfold mnt6_p at h6
      rw [hx0, show (0 : ℤ) ^ 2 + 1 = 1 by ring] at h6
      exact h6
    linarith only [hp6_1, hp6_gt]
  have hx_even : (2 : ℤ) ∣ x := by
    have hp6_odd : c.p6 % 2 = 1 := by
      rcases c.hp6_prime.eq_two_or_odd with h2 | hodd
      · exfalso; linarith only [h2, c.hp6_gt]
      · exact hodd
    rcases int_mod_two_cases x with ⟨k, hk⟩ | ⟨k, hk⟩
    · exact ⟨k, hk⟩
    · exfalso
      have hp6_even : (c.p6 : ℤ) = 2 * (2 * k ^ 2 + 2 * k + 1) := by
        have h6 := hp6_eq
        unfold mnt6_p at h6
        rw [h6, hk]
        ring
      exact not_nat_odd_and_int_even hp6_odd hp6_even
  refine ⟨ht_sum, ⟨x, ⟨hx_ne, hx_even, hp4_eq, hp6_eq, ht4_eq, ht6_eq⟩, ?_⟩⟩
  rintro x' ⟨_, _, _, _, ht4', _⟩
  unfold mnt4_t at ht4'
  linarith only [hx_def, ht4']

/-- **Concrete 753-Bit `(MNT4-753, MNT6-753)` 2-Cycle Parameterization**
(combines `AXIOM_mnt4_753_cycle_exists` with `prime_order_mnt46_cycle_uniqueness`, zero heuristics):
there exists a prime-order `(4, 6)` 2-cycle `c` with `p₄, p₆ ∈ [2^752, 2^753)` whose primes and
traces are uniquely given by a nonzero even integer `x`. -/
theorem mnt4_753_concrete_cycle_parameterization :
    ∃ c : PrimeOrderMNT46Cycle,
      2 ^ 752 ≤ c.p4 ∧ c.p4 < 2 ^ 753 ∧
      2 ^ 752 ≤ c.p6 ∧ c.p6 < 2 ^ 753 ∧
      c.t4 + c.t6 = 2 ∧
      (∃! x : ℤ,
        x ≠ 0 ∧
        (2 : ℤ) ∣ x ∧
        (c.p4 : ℤ) = mnt4_p x ∧
        (c.p6 : ℤ) = mnt6_p x ∧
        c.t4 = mnt4_t x ∧
        c.t6 = mnt6_t x) := by
  obtain ⟨c, hp4_lo, hp4_hi, hp6_lo, hp6_hi⟩ := AXIOM_mnt4_753_cycle_exists
  obtain ⟨ht, hx⟩ := prime_order_mnt46_cycle_uniqueness c
  exact ⟨c, hp4_lo, hp4_hi, hp6_lo, hp6_hi, ht, hx⟩

end Classiquant.MNT4.CycleUniqueness
