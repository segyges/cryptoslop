import «14_DLP_Floors_Axioms»
import Mathlib.Algebra.Polynomial.Basic
import Mathlib.Algebra.Polynomial.Degree.Defs
import Mathlib.Algebra.Polynomial.Degree.Lemmas
import Mathlib.Algebra.Polynomial.FieldDivision
import Mathlib.Algebra.Polynomial.Eval.Defs
import Mathlib.Tactic

/-!
# Unconditional `𝔽_p`-Simplicity of the `BN254` Sextic-Twist Weil Restriction (`G₂`)

This module proves, purely from Mathlib and the verified literature axioms in
`«14_DLP_Floors_Axioms»` (**zero** heuristics from `«15_DLP_Floors_Heuristics»`), that:
1. For every Barreto–Naehrig parameter `u : ℤ`, the `G₂` order factors exactly as
   `p(u)² + 1 - t'(u) = r(u) · c₂(u)` with `c₂(u) = 2p(u) - r(u)`, and
   `2p(u) - t'(u) = (6u² + 6u + 1)²`, `2p(u) + t'(u) = 3(6u² + 2u + 1)²`.
2. The Weil-restriction Frobenius characteristic polynomial
   `P_A(T) = T⁴ - (36u⁴ + 1)T² + p(u)² ∈ ℚ[T]` is **irreducible over `ℚ`** for every `u : ℤ`.
3. By Tate's isogeny theorem and Poincaré reducibility, for every BN parameter `u` producing
   primes `p = bn_p(u) ≡ 3 (mod 4)` and `r = bn_r(u)`—and in particular for concrete `BN254`—
   the Weil restriction `Res_{𝔽_{p²}/𝔽_p}(E')` of the sextic twist `E'/𝔽_{p²}` is `𝔽_p`-simple
   and admits no nonzero `𝔽_p`-homomorphism to or from any elliptic curve over `𝔽_p`.
-/

namespace Classiquant.DLPFloors

open Classiquant.DLPFloors.Axioms

/-! ### 1. Exact Barreto–Naehrig Algebraic Identities -/

theorem bn_g2_order_factorization (u : ℤ) :
    (bn_p u) ^ 2 + 1 - bn_t_twist u = bn_r u * bn_c2 u := by
  simp only [bn_c2, bn_p, bn_r, bn_t_twist]
  ring

theorem bn_c2_eq_two_p_sub_r (u : ℤ) :
    bn_c2 u = 2 * bn_p u - bn_r u := by
  unfold bn_c2 bn_p bn_r
  ring

theorem bn_two_p_sub_t_twist (u : ℤ) :
    2 * bn_p u - bn_t_twist u = (6 * u ^ 2 + 6 * u + 1) ^ 2 := by
  unfold bn_p bn_t_twist
  ring

theorem bn_two_p_add_t_twist (u : ℤ) :
    2 * bn_p u + bn_t_twist u = 3 * (6 * u ^ 2 + 2 * u + 1) ^ 2 := by
  unfold bn_p bn_t_twist
  ring

/-! ### 2. Elementary Irreducibility of `bn_weil_frob_poly u` over `ℚ` -/

private lemma rat_sq_ne_three (q : ℚ) : q ^ 2 ≠ 3 := by
  intro hq
  have hden_ne : (q.den : ℚ) ≠ 0 := Nat.cast_ne_zero.mpr q.den_nz
  have hnum_div : (q.num : ℚ) / (q.den : ℚ) = q := Rat.num_div_den q
  have hsq_rat : (q.num : ℚ) ^ 2 = 3 * (q.den : ℚ) ^ 2 := by
    have h1 : ((q.num : ℚ) / (q.den : ℚ)) ^ 2 = 3 := by
      rw [hnum_div]
      exact hq
    rw [div_pow] at h1
    exact (div_eq_iff (pow_ne_zero 2 hden_ne)).mp h1
  have hsq_int : q.num ^ 2 = 3 * (q.den : ℤ) ^ 2 := by
    exact_mod_cast hsq_rat
  have hsq_nat : q.num.natAbs ^ 2 = 3 * q.den ^ 2 := by
    have h1 : ((q.num.natAbs ^ 2 : ℕ) : ℤ) = ((3 * q.den ^ 2 : ℕ) : ℤ) := by
      push_cast
      rw [sq_abs]
      exact hsq_int
    exact_mod_cast h1
  have h3_dvd_num : 3 ∣ q.num.natAbs := by
    have hmod : q.num.natAbs % 3 = 0 := by
      have hsq_mod : (q.num.natAbs ^ 2) % 3 = 0 := by
        rw [hsq_nat]
        omega
      have hrem :
          q.num.natAbs % 3 = 0 ∨ q.num.natAbs % 3 = 1 ∨ q.num.natAbs % 3 = 2 := by
        omega
      rcases hrem with h0 | h1 | h2
      · exact h0
      · exfalso
        have : (q.num.natAbs ^ 2) % 3 = 1 := by
          rw [pow_two, Nat.mul_mod, h1]
        omega
      · exfalso
        have : (q.num.natAbs ^ 2) % 3 = 1 := by
          rw [pow_two, Nat.mul_mod, h2]
        omega
    exact Nat.dvd_of_mod_eq_zero hmod
  rcases h3_dvd_num with ⟨k, hk⟩
  have hden_sq : q.den ^ 2 = 3 * k ^ 2 := by
    rw [hk] at hsq_nat
    have hmul : 3 * (3 * k ^ 2) = 3 * q.den ^ 2 := by
      calc
        3 * (3 * k ^ 2) = (3 * k) ^ 2 := by ring
        _ = 3 * q.den ^ 2 := hsq_nat
    exact (Nat.mul_left_cancel (by norm_num : 0 < 3) hmul).symm
  have h3_dvd_den : 3 ∣ q.den := by
    have hmod : q.den % 3 = 0 := by
      have hsq_mod : (q.den ^ 2) % 3 = 0 := by
        rw [hden_sq]
        omega
      have hrem : q.den % 3 = 0 ∨ q.den % 3 = 1 ∨ q.den % 3 = 2 := by
        omega
      rcases hrem with h0 | h1 | h2
      · exact h0
      · exfalso
        have : (q.den ^ 2) % 3 = 1 := by
          rw [pow_two, Nat.mul_mod, h1]
        omega
      · exfalso
        have : (q.den ^ 2) % 3 = 1 := by
          rw [pow_two, Nat.mul_mod, h2]
        omega
    exact Nat.dvd_of_mod_eq_zero hmod
  have hcop : Nat.Coprime q.num.natAbs q.den := q.reduced
  have h3_dvd_one : 3 ∣ 1 := by
    have h3_dvd_gcd : 3 ∣ Nat.gcd q.num.natAbs q.den :=
      Nat.dvd_gcd (by rw [hk]; exact dvd_mul_right 3 k) h3_dvd_den
    rwa [hcop.gcd_eq_one] at h3_dvd_gcd
  exact absurd (Nat.le_of_dvd (by norm_num) h3_dvd_one) (by norm_num)

private lemma bn_aux1_ne_zero (u : ℤ) : 6 * u ^ 2 + 6 * u + 1 ≠ 0 := by
  omega

private lemma bn_aux2_ne_zero (u : ℤ) : 6 * u ^ 2 + 2 * u + 1 ≠ 0 := by
  omega

private lemma bn_p_pos (u : ℤ) : 0 < bn_p u := by
  have hsum :
      4 * bn_p u = (6 * u ^ 2 + 6 * u + 1) ^ 2 + 3 * (6 * u ^ 2 + 2 * u + 1) ^ 2 := by
    unfold bn_p
    ring
  have h1 : 0 < (6 * u ^ 2 + 6 * u + 1) ^ 2 := sq_pos_of_ne_zero (bn_aux1_ne_zero u)
  have h2 : 0 < (6 * u ^ 2 + 2 * u + 1) ^ 2 := sq_pos_of_ne_zero (bn_aux2_ne_zero u)
  linarith

private lemma bn_weil_frob_poly_coeff (u : ℤ) (n : ℕ) :
    (bn_weil_frob_poly u).coeff n =
      (if n = 4 then (1 : ℚ) else 0) -
      (if n = 2 then (bn_t_twist u : ℚ) else 0) +
      (if n = 0 then (bn_p u : ℚ) ^ 2 else 0) := by
  unfold bn_weil_frob_poly weilRestrictionFrobPoly
  rw [Polynomial.coeff_add, Polynomial.coeff_sub, Polynomial.coeff_X_pow,
    Polynomial.coeff_C_mul, Polynomial.coeff_X_pow, Polynomial.coeff_C]
  simp only [mul_ite, mul_one, mul_zero]

private lemma bn_weil_frob_poly_natDegree (u : ℤ) :
    (bn_weil_frob_poly u).natDegree = 4 := by
  apply le_antisymm
  · rw [Polynomial.natDegree_le_iff_coeff_eq_zero]
    intro n hn
    rw [bn_weil_frob_poly_coeff]
    have h4 : n ≠ 4 := by omega
    have h2 : n ≠ 2 := by omega
    have h0 : n ≠ 0 := by omega
    simp [h4, h2, h0]
  · apply Polynomial.le_natDegree_of_ne_zero
    rw [bn_weil_frob_poly_coeff]
    norm_num

private lemma bn_weil_frob_poly_monic (u : ℤ) :
    (bn_weil_frob_poly u).Monic := by
  rw [Polynomial.Monic, Polynomial.leadingCoeff, bn_weil_frob_poly_natDegree,
    bn_weil_frob_poly_coeff]
  norm_num

private lemma bn_weil_frob_poly_ne_zero (u : ℤ) :
    bn_weil_frob_poly u ≠ 0 :=
  (bn_weil_frob_poly_monic u).ne_zero

private lemma bn_weil_frob_poly_eval_ne_zero (u : ℤ) (x : ℚ) :
    (bn_weil_frob_poly u).eval x ≠ 0 := by
  intro hx
  have heval :
      (bn_weil_frob_poly u).eval x =
        (x ^ 2 - (bn_p u : ℚ)) ^ 2 +
          ((6 * (u : ℚ) ^ 2 + 6 * (u : ℚ) + 1) * x) ^ 2 := by
    unfold bn_weil_frob_poly weilRestrictionFrobPoly
    simp only [Polynomial.eval_add, Polynomial.eval_sub, Polynomial.eval_mul,
      Polynomial.eval_pow, Polynomial.eval_C, Polynomial.eval_X]
    have h2p :
        2 * (bn_p u : ℚ) - (bn_t_twist u : ℚ) =
          (6 * (u : ℚ) ^ 2 + 6 * (u : ℚ) + 1) ^ 2 := by
      exact_mod_cast bn_two_p_sub_t_twist u
    linear_combination x ^ 2 * h2p
  rw [heval] at hx
  have hsq1 : 0 ≤ (x ^ 2 - (bn_p u : ℚ)) ^ 2 := sq_nonneg _
  have hsq2 : 0 ≤ ((6 * (u : ℚ) ^ 2 + 6 * (u : ℚ) + 1) * x) ^ 2 := sq_nonneg _
  have hzero1 : x ^ 2 - (bn_p u : ℚ) = 0 := by
    have hsq : (x ^ 2 - (bn_p u : ℚ)) ^ 2 = 0 := by linarith
    exact sq_eq_zero_iff.mp hsq
  have hzero2 : (6 * (u : ℚ) ^ 2 + 6 * (u : ℚ) + 1) * x = 0 := by
    have hsq : ((6 * (u : ℚ) ^ 2 + 6 * (u : ℚ) + 1) * x) ^ 2 = 0 := by linarith
    exact sq_eq_zero_iff.mp hsq
  have haux_ne : (6 * (u : ℚ) ^ 2 + 6 * (u : ℚ) + 1) ≠ 0 := by
    exact_mod_cast bn_aux1_ne_zero u
  have hx0 : x = 0 := (mul_eq_zero.mp hzero2).resolve_left haux_ne
  have hp0 : (bn_p u : ℚ) = 0 := by
    rw [hx0] at hzero1
    linarith
  have hp_pos : (0 : ℚ) < (bn_p u : ℚ) := by
    exact_mod_cast bn_p_pos u
  linarith

private lemma exists_root_of_natDegree_eq_one {f : Polynomial ℚ} (hf : f.natDegree = 1) :
    ∃ x : ℚ, f.eval x = 0 := by
  have hf_eq :
      f = Polynomial.C (f.coeff 1) * Polynomial.X + Polynomial.C (f.coeff 0) := by
    ext n
    rw [Polynomial.coeff_add, Polynomial.coeff_C_mul, Polynomial.coeff_X, Polynomial.coeff_C]
    match n with
    | 0 => simp
    | 1 => simp
    | n + 2 =>
      have hlt : f.natDegree < n + 2 := by omega
      rw [Polynomial.coeff_eq_zero_of_natDegree_lt hlt]
      simp
  have hc1 : f.coeff 1 ≠ 0 := by
    have hf0 : f ≠ 0 := by
      intro h0
      rw [h0, Polynomial.natDegree_zero] at hf
      omega
    have hlc : f.leadingCoeff ≠ 0 := Polynomial.leadingCoeff_ne_zero.mpr hf0
    rwa [Polynomial.leadingCoeff, hf] at hlc
  have hev : ∀ x : ℚ, f.eval x = f.coeff 1 * x + f.coeff 0 := by
    intro x
    conv_lhs => rw [hf_eq]
    simp only [Polynomial.eval_add, Polynomial.eval_mul, Polynomial.eval_C, Polynomial.eval_X]
  refine ⟨-(f.coeff 0) / f.coeff 1, ?_⟩
  rw [hev, mul_div_cancel₀ _ hc1]
  ring

private lemma eq_quadratic_of_monic_natDegree_two {f : Polynomial ℚ}
    (hmon : f.Monic) (hdeg : f.natDegree = 2) :
    f = Polynomial.X ^ 2 + Polynomial.C (f.coeff 1) * Polynomial.X +
      Polynomial.C (f.coeff 0) := by
  ext n
  rw [Polynomial.coeff_add, Polynomial.coeff_add, Polynomial.coeff_X_pow,
    Polynomial.coeff_C_mul, Polynomial.coeff_X, Polynomial.coeff_C]
  match n with
  | 0 => simp
  | 1 => simp
  | 2 =>
    have hc2 : f.coeff 2 = 1 := by
      have hlc : f.leadingCoeff = 1 := hmon
      rwa [Polynomial.leadingCoeff, hdeg] at hlc
    simp [hc2]
  | n + 3 =>
    have hlt : f.natDegree < n + 3 := by omega
    rw [Polynomial.coeff_eq_zero_of_natDegree_lt hlt]
    simp

private lemma quadratic_mul_eq (a b c d : ℚ) :
    (Polynomial.X ^ 2 + Polynomial.C a * Polynomial.X + Polynomial.C b) *
      (Polynomial.X ^ 2 + Polynomial.C c * Polynomial.X + Polynomial.C d) =
    Polynomial.X ^ 4 +
      Polynomial.C (a + c) * Polynomial.X ^ 3 +
      Polynomial.C (b + d + a * c) * Polynomial.X ^ 2 +
      Polynomial.C (a * d + b * c) * Polynomial.X +
      Polynomial.C (b * d) := by
  simp only [map_add, map_mul]
  ring

theorem bn_weil_frob_poly_irreducible (u : ℤ) :
    Irreducible (bn_weil_frob_poly u) := by
  rw [irreducible_iff]
  refine ⟨?_, ?_⟩
  · intro hunit
    rcases hunit.exists_right_inv with ⟨g, hg⟩
    have hP0 : bn_weil_frob_poly u ≠ 0 := bn_weil_frob_poly_ne_zero u
    have hg0 : g ≠ 0 := by
      intro h0
      rw [h0, mul_zero] at hg
      exact zero_ne_one hg
    have hdeg := congrArg Polynomial.natDegree hg
    rw [Polynomial.natDegree_mul hP0 hg0, bn_weil_frob_poly_natDegree,
      Polynomial.natDegree_one] at hdeg
    omega
  · intro f g hfg
    have hP0 : bn_weil_frob_poly u ≠ 0 := bn_weil_frob_poly_ne_zero u
    have hf0 : f ≠ 0 := by
      intro h0
      rw [h0, zero_mul] at hfg
      exact hP0 hfg
    have hg0 : g ≠ 0 := by
      intro h0
      rw [h0, mul_zero] at hfg
      exact hP0 hfg
    have hdeg_sum : f.natDegree + g.natDegree = 4 := by
      have h := congrArg Polynomial.natDegree hfg
      rw [bn_weil_frob_poly_natDegree, Polynomial.natDegree_mul hf0 hg0] at h
      exact h.symm
    have hcases :
        f.natDegree = 0 ∨ f.natDegree = 1 ∨ f.natDegree = 2 ∨
          f.natDegree = 3 ∨ f.natDegree = 4 := by
      omega
    rcases hcases with hf0d | hf1d | hf2d | hf3d | hf4d
    · left
      have hfC : f = Polynomial.C (f.coeff 0) :=
        Polynomial.eq_C_of_natDegree_eq_zero hf0d
      have hc0 : f.coeff 0 ≠ 0 := by
        intro hc
        apply hf0
        rw [hfC, hc, map_zero]
      rw [hfC]
      exact isUnit_iff_exists_inv.mpr ⟨Polynomial.C (f.coeff 0)⁻¹, by
        rw [← map_mul, mul_inv_cancel₀ hc0, map_one]⟩
    · exfalso
      rcases exists_root_of_natDegree_eq_one hf1d with ⟨x, hx⟩
      apply bn_weil_frob_poly_eval_ne_zero u x
      rw [hfg, Polynomial.eval_mul, hx, zero_mul]
    · exfalso
      have hg2d : g.natDegree = 2 := by omega
      set α : ℚ := f.leadingCoeff
      have hα : α ≠ 0 := Polynomial.leadingCoeff_ne_zero.mpr hf0
      have hlc_prod : α * g.leadingCoeff = 1 := by
        dsimp [α]
        rw [← Polynomial.leadingCoeff_mul, ← hfg]
        exact bn_weil_frob_poly_monic u
      let f₁ : Polynomial ℚ := Polynomial.C α⁻¹ * f
      let g₁ : Polynomial ℚ := Polynomial.C α * g
      have hfg₁ : bn_weil_frob_poly u = f₁ * g₁ := by
        dsimp [f₁, g₁]
        calc
          bn_weil_frob_poly u = f * g := hfg
          _ = Polynomial.C (α⁻¹ * α) * (f * g) := by
            rw [inv_mul_cancel₀ hα, map_one, one_mul]
          _ = (Polynomial.C α⁻¹ * f) * (Polynomial.C α * g) := by
            rw [map_mul]
            ring
      have hf₁_deg : f₁.natDegree = 2 := by
        dsimp [f₁]
        rw [Polynomial.natDegree_C_mul (inv_ne_zero hα), hf2d]
      have hg₁_deg : g₁.natDegree = 2 := by
        dsimp [g₁]
        rw [Polynomial.natDegree_C_mul hα, hg2d]
      have hf₁_mon : f₁.Monic := by
        dsimp [f₁]
        rw [Polynomial.Monic, Polynomial.leadingCoeff_mul, Polynomial.leadingCoeff_C]
        exact inv_mul_cancel₀ hα
      have hg₁_mon : g₁.Monic := by
        dsimp [g₁]
        rw [Polynomial.Monic, Polynomial.leadingCoeff_mul, Polynomial.leadingCoeff_C]
        exact hlc_prod
      set a : ℚ := f₁.coeff 1
      set b : ℚ := f₁.coeff 0
      set c : ℚ := g₁.coeff 1
      set d : ℚ := g₁.coeff 0
      have hpoly :
          bn_weil_frob_poly u =
            Polynomial.X ^ 4 +
              Polynomial.C (a + c) * Polynomial.X ^ 3 +
              Polynomial.C (b + d + a * c) * Polynomial.X ^ 2 +
              Polynomial.C (a * d + b * c) * Polynomial.X +
              Polynomial.C (b * d) := by
        rw [hfg₁, eq_quadratic_of_monic_natDegree_two hf₁_mon hf₁_deg,
          eq_quadratic_of_monic_natDegree_two hg₁_mon hg₁_deg, quadratic_mul_eq]
      have h3 : a + c = 0 := by
        have h := congrArg (fun q => q.coeff 3) hpoly
        rw [bn_weil_frob_poly_coeff] at h
        simp only [Polynomial.coeff_add, Polynomial.coeff_C_mul, Polynomial.coeff_X_pow,
          Polynomial.coeff_X, Polynomial.coeff_C] at h
        norm_num at h
        linarith
      have h2 : b + d + a * c = -(bn_t_twist u : ℚ) := by
        have h := congrArg (fun q => q.coeff 2) hpoly
        rw [bn_weil_frob_poly_coeff] at h
        simp only [Polynomial.coeff_add, Polynomial.coeff_C_mul, Polynomial.coeff_X_pow,
          Polynomial.coeff_X, Polynomial.coeff_C] at h
        norm_num at h
        linarith
      have h1 : a * d + b * c = 0 := by
        have h := congrArg (fun q => q.coeff 1) hpoly
        rw [bn_weil_frob_poly_coeff] at h
        simp only [Polynomial.coeff_add, Polynomial.coeff_C_mul, Polynomial.coeff_X_pow,
          Polynomial.coeff_X, Polynomial.coeff_C] at h
        norm_num at h
        linarith
      have h0 : b * d = (bn_p u : ℚ) ^ 2 := by
        have h := congrArg (fun q => q.coeff 0) hpoly
        rw [bn_weil_frob_poly_coeff] at h
        simp only [Polynomial.coeff_add, Polynomial.coeff_C_mul, Polynomial.coeff_X_pow,
          Polynomial.coeff_X, Polynomial.coeff_C] at h
        norm_num at h
        linarith
      have hc : c = -a := by linarith
      have hadb : a * (d - b) = 0 := by
        linear_combination h1 - b * h3
      have h2p_sub :
          2 * (bn_p u : ℚ) - (bn_t_twist u : ℚ) =
            (6 * (u : ℚ) ^ 2 + 6 * (u : ℚ) + 1) ^ 2 := by
        exact_mod_cast bn_two_p_sub_t_twist u
      have h2p_add :
          2 * (bn_p u : ℚ) + (bn_t_twist u : ℚ) =
            3 * (6 * (u : ℚ) ^ 2 + 2 * (u : ℚ) + 1) ^ 2 := by
        exact_mod_cast bn_two_p_add_t_twist u
      have haux1_ne : (6 * (u : ℚ) ^ 2 + 6 * (u : ℚ) + 1) ≠ 0 := by
        exact_mod_cast bn_aux1_ne_zero u
      have haux2_ne : (6 * (u : ℚ) ^ 2 + 2 * (u : ℚ) + 1) ≠ 0 := by
        exact_mod_cast bn_aux2_ne_zero u
      rcases mul_eq_zero.mp hadb with ha0 | hdb
      · have hbd_sum : b + d = -(bn_t_twist u : ℚ) := by
          rw [ha0, hc] at h2
          linarith
        have hdiff :
            (b - d) ^ 2 = (bn_t_twist u : ℚ) ^ 2 - 4 * (bn_p u : ℚ) ^ 2 := by
          linear_combination (b + d - (bn_t_twist u : ℚ)) * hbd_sum - 4 * h0
        have hbd_sq :
            (b - d) ^ 2 =
              -(3 * ((6 * (u : ℚ) ^ 2 + 6 * (u : ℚ) + 1) ^ 2 *
                (6 * (u : ℚ) ^ 2 + 2 * (u : ℚ) + 1) ^ 2)) := by
          rw [hdiff]
          have hfac :
              (bn_t_twist u : ℚ) ^ 2 - 4 * (bn_p u : ℚ) ^ 2 =
                -((2 * (bn_p u : ℚ) - (bn_t_twist u : ℚ)) *
                  (2 * (bn_p u : ℚ) + (bn_t_twist u : ℚ))) := by
            ring
          rw [hfac, h2p_sub, h2p_add]
          ring
        have hnonneg : 0 ≤ (b - d) ^ 2 := sq_nonneg _
        have hpos :
            0 < (6 * (u : ℚ) ^ 2 + 6 * (u : ℚ) + 1) ^ 2 *
              (6 * (u : ℚ) ^ 2 + 2 * (u : ℚ) + 1) ^ 2 :=
          mul_pos (sq_pos_of_ne_zero haux1_ne) (sq_pos_of_ne_zero haux2_ne)
        linarith
      · have hd : d = b := by linarith
        have hb_fac : (b - (bn_p u : ℚ)) * (b + (bn_p u : ℚ)) = 0 := by
          rw [hd] at h0
          linear_combination h0
        rcases mul_eq_zero.mp hb_fac with hbp | hbnp
        · have hb : b = (bn_p u : ℚ) := by linarith
          have ha_sq : a ^ 2 = 3 * (6 * (u : ℚ) ^ 2 + 2 * (u : ℚ) + 1) ^ 2 := by
            rw [hd, hb, hc] at h2
            linear_combination -h2 + h2p_add
          have hq_sq : (a / (6 * (u : ℚ) ^ 2 + 2 * (u : ℚ) + 1)) ^ 2 = 3 := by
            rw [div_pow, ha_sq, mul_div_cancel_right₀ _ (pow_ne_zero 2 haux2_ne)]
          exact rat_sq_ne_three (a / (6 * (u : ℚ) ^ 2 + 2 * (u : ℚ) + 1)) hq_sq
        · have hb : b = -(bn_p u : ℚ) := by linarith
          have ha_sq : a ^ 2 = -(6 * (u : ℚ) ^ 2 + 6 * (u : ℚ) + 1) ^ 2 := by
            rw [hd, hb, hc] at h2
            linear_combination -h2 - h2p_sub
          have hnonneg : 0 ≤ a ^ 2 := sq_nonneg a
          have hpos : 0 < (6 * (u : ℚ) ^ 2 + 6 * (u : ℚ) + 1) ^ 2 :=
            sq_pos_of_ne_zero haux1_ne
          linarith
    · exfalso
      have hg1d : g.natDegree = 1 := by omega
      rcases exists_root_of_natDegree_eq_one hg1d with ⟨x, hx⟩
      apply bn_weil_frob_poly_eval_ne_zero u x
      rw [hfg, Polynomial.eval_mul, hx, mul_zero]
    · right
      have hg0d : g.natDegree = 0 := by omega
      have hgC : g = Polynomial.C (g.coeff 0) :=
        Polynomial.eq_C_of_natDegree_eq_zero hg0d
      have hc0 : g.coeff 0 ≠ 0 := by
        intro hc
        apply hg0
        rw [hgC, hc, map_zero]
      rw [hgC]
      exact isUnit_iff_exists_inv.mpr ⟨Polynomial.C (g.coeff 0)⁻¹, by
        rw [← map_mul, mul_inv_cancel₀ hc0, map_one]⟩

/-! ### 3. Unconditional Universal & Concrete `BN254` `G₂` `𝔽_p`-Simplicity -/

theorem bn254_g2_universal_fp_simplicity_unconditional
    (u : ℤ) (p r : ℕ)
    (hp_eq : (p : ℤ) = bn_p u)
    (hr_eq : (r : ℤ) = bn_r u)
    (hp_prime : Nat.Prime p)
    (hr_prime : Nat.Prime r)
    (hp_mod4 : p % 4 = 3) :
    ∃ E' : AXIOM_EllipticCurveOverFp2 p,
      AXIOM_ecFp2_frobTrace E' = bn_t_twist u ∧
      AXIOM_IsFpSimple (AXIOM_weilRestriction E') ∧
      ¬ AXIOM_HasNonzeroFpHomToElliptic (AXIOM_weilRestriction E') := by
  rcases AXIOM_bn_sextic_twist_exists u p r hp_eq hr_eq hp_prime hr_prime hp_mod4 with
    ⟨E', htrace⟩
  have hfrob :
      AXIOM_abelianSurface_frobPoly (AXIOM_weilRestriction E') = bn_weil_frob_poly u := by
    rw [AXIOM_weil_restriction_frob_poly p E' hp_prime, hp_eq, htrace]
    rfl
  have hirr : Irreducible (AXIOM_abelianSurface_frobPoly (AXIOM_weilRestriction E')) := by
    rw [hfrob]
    exact bn_weil_frob_poly_irreducible u
  have hsimple : AXIOM_IsFpSimple (AXIOM_weilRestriction E') :=
    AXIOM_tate_isogeny_fp_simple_of_irreducible p (AXIOM_weilRestriction E') hp_prime hirr
  have hno_hom : ¬ AXIOM_HasNonzeroFpHomToElliptic (AXIOM_weilRestriction E') :=
    AXIOM_fp_simple_no_elliptic_hom p (AXIOM_weilRestriction E') hp_prime hsimple
  exact ⟨E', htrace, hsimple, hno_hom⟩

theorem bn254_concrete_g2_fp_simple_unconditional :
    ∃ E' : AXIOM_EllipticCurveOverFp2 AXIOM_bn254_curve_exists.p,
      AXIOM_ecFp2_frobTrace E' = bn_t_twist bn254_u ∧
      AXIOM_IsFpSimple (AXIOM_weilRestriction E') ∧
      ¬ AXIOM_HasNonzeroFpHomToElliptic (AXIOM_weilRestriction E') :=
  bn254_g2_universal_fp_simplicity_unconditional
    bn254_u
    AXIOM_bn254_curve_exists.p
    AXIOM_bn254_curve_exists.r
    AXIOM_bn254_curve_exists.hp_eq
    AXIOM_bn254_curve_exists.hr_eq
    AXIOM_bn254_curve_exists.hp_prime
    AXIOM_bn254_curve_exists.hr_prime
    AXIOM_bn254_curve_exists.hp_mod4

/-- **Barreto–Naehrig `(2, 6, 2)` `SexTNFS` Norm-Product Lower Bound (`λ = 4`):**
Specializes `AXIOM_extnfs_general_lam_norm_product_lower_bound` to `(κ, η, λ) = (2, 6, 4)`
(`t = 2`), yielding `X(2, 6, 2) = 6`, `Y(2, 6, 2, 4) = 5`, and
`6 log₂|u| + (5/2) log₂|N_{K_h}(β)| + 5 log₂|Δ_{K_h}| + 5 s_amb - C_geom ≤ avg_log2_norm_prod`. -/
theorem bn_sextnfs_general_norm_lower_bound :
    ∃ C_geom : ℝ, 0 ≤ C_geom ∧
      ∀ (spec : Classiquant.MNT4.Axioms.ExTNFSSplitSpec),
        spec.kappa = 2 →
        spec.eta = 6 →
        spec.lam = 4 →
        spec.t = 2 →
        6 * spec.log2_x +
          ((5 : ℝ) / 2) * spec.log2_norm_beta +
          5 * spec.log2_disc +
          5 * spec.s_amb - C_geom ≤
          Classiquant.MNT4.Axioms.AXIOM_extnfs_avg_log2_norm_prod spec := by
  obtain ⟨C_geom, hC, hbound⟩ :=
    AXIOM_extnfs_general_lam_norm_product_lower_bound 2 6 4 (by decide) (by decide) (by decide)
  refine ⟨C_geom, hC, fun spec hk he hl ht => ?_⟩
  have h := hbound spec hk he hl ht
  unfold Classiquant.MNT4.Axioms.extnfs_X_exp Classiquant.MNT4.Axioms.extnfs_Y_exp at h
  rw [hk, he, hl, ht] at h
  norm_num at h
  linarith

end Classiquant.DLPFloors
