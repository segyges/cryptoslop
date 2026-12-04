import «15_DLP_Floors_Heuristics»
import Mathlib.Analysis.SpecialFunctions.Pow.Real
import Mathlib.Tactic

/-!
# ClassiQuant Folder `14` — Higher-Embedding-Degree Pairing-Curve ASIC Collapses (Branch `97`)

This module derives the four dedicated-ASIC bit-operation collapses from Branch `97` for higher
embedding-degree and 2-chain pairing curves:
1. `BLS48-581` (`k = 48`, non-Galois Martinet tower `(1, 48, 2)`): `≤ 2^(2574/10)` (`2^257.4`),
   beating `G₁` Pollard-`ρ` (`≥ 2^(2704/10)`) by `≥ 13.0` bits.
2. `KSS18-638` (`k = 18`, non-Galois `(1, 18, 2)`): `≤ 2^(1831/10)` (`2^183.1`).
3. `KSS16-330` (`k = 16`, non-Galois `(1, 16, 2)`): `≤ 2^(1257/10)` (`2^125.7`).
4. `BW6-509` (`k = 6`, outer 2-chain over `BN254`, `(1, 6, 2)`): `≤ 2^(898/10)` (`2^89.8`).

All `*_of_model` theorems are unconditional derivations over arbitrary instances of the model
structures in `«15_DLP_Floors_Heuristics»` (zero `HEURISTIC_*` axioms). The concrete `*_asic_total`
definitions and `*_heuristic` corollaries instantiate those models at the explicitly flagged
`HEURISTIC_*` axioms from Folder `13`.
-/

namespace Classiquant.DLPFloors.HigherPairingCollapses

open Classiquant.DLPFloors.Heuristics

/-! ### Private Arithmetic Helpers -/

private lemma rpow_two_ge_of_pow_le {c : ℝ} {k n : ℕ}
    (hn : 0 < n) (h : c ^ n ≤ (2 : ℝ) ^ k) :
    c ≤ (2 : ℝ) ^ ((k : ℝ) / (n : ℝ)) := by
  have hpow : ((2 : ℝ) ^ ((k : ℝ) / (n : ℝ))) ^ n = (2 : ℝ) ^ k := by
    rw [← Real.rpow_natCast ((2 : ℝ) ^ ((k : ℝ) / (n : ℝ))) n,
      ← Real.rpow_mul (by norm_num : (0 : ℝ) ≤ 2),
      div_mul_cancel₀ (k : ℝ) (Nat.cast_ne_zero.mpr (Nat.ne_of_gt hn)),
      Real.rpow_natCast]
  exact le_of_pow_le_pow_left₀ (Nat.ne_of_gt hn)
    (Real.rpow_nonneg (by norm_num : (0 : ℝ) ≤ 2) _) (hpow.symm ▸ h)

private lemma rpow_two_add_div_ge {c : ℝ} {m k n : ℕ}
    (hn : 0 < n) (h : c ^ n ≤ (2 : ℝ) ^ k) :
    (2 : ℝ) ^ m * c ≤ (2 : ℝ) ^ ((m : ℝ) + (k : ℝ) / (n : ℝ)) := by
  have hc : c ≤ (2 : ℝ) ^ ((k : ℝ) / (n : ℝ)) := rpow_two_ge_of_pow_le hn h
  calc
    (2 : ℝ) ^ m * c ≤ (2 : ℝ) ^ m * (2 : ℝ) ^ ((k : ℝ) / (n : ℝ)) :=
      mul_le_mul_of_nonneg_left hc (by positivity)
    _ = (2 : ℝ) ^ (m : ℝ) * (2 : ℝ) ^ ((k : ℝ) / (n : ℝ)) := by rw [Real.rpow_natCast]
    _ = (2 : ℝ) ^ ((m : ℝ) + (k : ℝ) / (n : ℝ)) :=
      (Real.rpow_add (by norm_num : (0 : ℝ) < 2) (m : ℝ) ((k : ℝ) / (n : ℝ))).symm

private lemma rpow_two_ge_pow_nat {m : ℕ} {x : ℝ} (hx : (m : ℝ) ≤ x) :
    (2 : ℝ) ^ m ≤ (2 : ℝ) ^ x := by
  rw [← Real.rpow_natCast (2 : ℝ) m]
  exact Real.rpow_le_rpow_of_exponent_le (by norm_num : (1 : ℝ) ≤ 2) hx

private lemma mul_rpow_two_le_frac {A f e E : ℝ}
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

private lemma sq_le_rpow_two_of_le {x e : ℝ} (hx0 : 0 ≤ x) (hx : x ≤ (2 : ℝ) ^ e) :
    x ^ 2 ≤ (2 : ℝ) ^ (2 * e) := by
  calc
    x ^ 2 ≤ ((2 : ℝ) ^ e) ^ 2 := pow_le_pow_left₀ hx0 hx 2
    _ = (2 : ℝ) ^ e * (2 : ℝ) ^ e := sq _
    _ = (2 : ℝ) ^ (e + e) := (Real.rpow_add (by norm_num : (0 : ℝ) < 2) e e).symm
    _ = (2 : ℝ) ^ (2 * e) := by rw [two_mul]

private lemma mul_le_mul₃ {a b c a' b' c' : ℝ}
    (ha : 0 ≤ a) (hb : 0 ≤ b) (hc : 0 ≤ c)
    (haa' : a ≤ a') (hbb' : b ≤ b') (hcc' : c ≤ c') :
    a * b * c ≤ a' * b' * c' :=
  mul_le_mul (mul_le_mul haa' hbb' hb (ha.trans haa')) hcc' hc
    (mul_nonneg (ha.trans haa') (hb.trans hbb'))

private lemma mul_le_mul₄ {a b c d a' b' c' d' : ℝ}
    (ha : 0 ≤ a) (hb : 0 ≤ b) (hc : 0 ≤ c) (hd : 0 ≤ d)
    (haa' : a ≤ a') (hbb' : b ≤ b') (hcc' : c ≤ c') (hdd' : d ≤ d') :
    a * b * c * d ≤ a' * b' * c' * d' :=
  mul_le_mul (mul_le_mul₃ ha hb hc haa' hbb' hcc') hdd' hd
    (mul_nonneg (mul_nonneg (ha.trans haa') (hb.trans hbb')) (hc.trans hcc'))

/-! ### Model-Parameterized Dedicated-ASIC Cost Functions -/

/-- Total dedicated-ASIC bit-operation cost for an arbitrary `BLS48-581` `STNFS` model. -/
noncomputable def bls48_581_asic_total_of_model (m : BLS48_581_TNFSModel) : ℝ :=
  m.S_tot * m.c_cell +
    m.c_bw * m.w_eff * m.B_add * m.N_filt ^ 2 +
    (m.T_lingen + m.T_online)

/-- Total dedicated-ASIC bit-operation cost for an arbitrary `KSS18-638` `STNFS` model. -/
noncomputable def kss18_638_asic_total_of_model (m : KSS18_638_TNFSModel) : ℝ :=
  m.S_tot * m.c_cell +
    m.c_bw * m.w_eff * m.B_add * m.N_filt ^ 2 +
    (m.T_lingen + m.T_online)

/-- Total dedicated-ASIC bit-operation cost for an arbitrary `KSS16-330` `STNFS` model. -/
noncomputable def kss16_330_asic_total_of_model (m : KSS16_330_TNFSModel) : ℝ :=
  m.S_tot * m.c_cell +
    m.c_bw * m.w_eff * m.B_add * m.N_filt ^ 2 +
    (m.T_lingen + m.T_online)

/-- Total dedicated-ASIC bit-operation cost for an arbitrary `BW6-509` `STNFS` model. -/
noncomputable def bw6_509_asic_total_of_model (m : BW6_509_TNFSModel) : ℝ :=
  m.S_tot * m.c_cell +
    m.c_bw * m.w_eff * m.B_add * m.N_filt ^ 2 +
    (m.T_lingen + m.T_online)

/-! ### Unconditional Model-Implied ASIC Collapse Theorems -/

/-- Any `BLS48_581_TNFSModel` satisfies the `2^(2574/10)` (`2^257.4`) bit-operation floor. -/
theorem bls48_581_asic_floor_of_model (m : BLS48_581_TNFSModel) :
    bls48_581_asic_total_of_model m ≤ (2 : ℝ) ^ ((2574 : ℝ) / 10) := by
  have hSieve_raw :
      m.S_tot * m.c_cell ≤ (45 : ℝ) * (2 : ℝ) ^ (251 : ℝ) := by
    calc
      m.S_tot * m.c_cell ≤ (2 : ℝ) ^ (251 : ℝ) * 45 :=
        mul_le_mul m.hS_tot_le m.hc_cell_le m.hc_cell_nonneg
          (Real.rpow_nonneg (by norm_num : (0 : ℝ) ≤ 2) _)
      _ = (45 : ℝ) * (2 : ℝ) ^ (251 : ℝ) := by ring
  have hSieve_pow :
      (2 : ℝ) ^ (6 : ℕ) * ((13 : ℝ) / 10) ≤
        (2 : ℝ) ^ ((2574 : ℝ) / 10 - (251 : ℝ)) := by
    have h0 := rpow_two_add_div_ge (m := 6) (k := 2) (n := 5) (c := (13 : ℝ) / 10)
      (by norm_num) (by norm_num)
    have heq : ((6 : ℕ) : ℝ) + ((2 : ℕ) : ℝ) / ((5 : ℕ) : ℝ) =
        (2574 : ℝ) / 10 - (251 : ℝ) := by norm_num
    rw [heq] at h0
    exact h0
  have hSieve_coeff :
      (45 : ℝ) ≤
        ((55 : ℝ) / 100) * (2 : ℝ) ^ ((2574 : ℝ) / 10 - (251 : ℝ)) := by
    calc
      (45 : ℝ) ≤ ((55 : ℝ) / 100) * ((2 : ℝ) ^ (6 : ℕ) * ((13 : ℝ) / 10)) := by norm_num
      _ ≤ ((55 : ℝ) / 100) * (2 : ℝ) ^ ((2574 : ℝ) / 10 - (251 : ℝ)) :=
        mul_le_mul_of_nonneg_left hSieve_pow (by norm_num)
  have hSieve :
      m.S_tot * m.c_cell ≤ ((55 : ℝ) / 100) * (2 : ℝ) ^ ((2574 : ℝ) / 10) :=
    hSieve_raw.trans (mul_rpow_two_le_frac hSieve_coeff)
  have hNsq : m.N_filt ^ 2 ≤ (2 : ℝ) ^ (238 : ℝ) := by
    have h0 := sq_le_rpow_two_of_le m.hN_filt_nonneg m.hN_filt_le
    have heq : 2 * (119 : ℝ) = (238 : ℝ) := by norm_num
    rw [heq] at h0
    exact h0
  have hLA_raw :
      m.c_bw * m.w_eff * m.B_add * m.N_filt ^ 2 ≤
        (255255 : ℝ) * (2 : ℝ) ^ (238 : ℝ) := by
    calc
      m.c_bw * m.w_eff * m.B_add * m.N_filt ^ 2
          ≤ ((33 : ℝ) / 16) * 238 * 520 * (2 : ℝ) ^ (238 : ℝ) :=
        mul_le_mul₄ m.hc_bw_nonneg m.hw_eff_nonneg m.hB_add_nonneg (sq_nonneg _)
          m.hc_bw_le m.hw_eff_le m.hB_add_le hNsq
      _ = (255255 : ℝ) * (2 : ℝ) ^ (238 : ℝ) := by ring
  have hLA_pow :
      (2 : ℝ) ^ (19 : ℕ) * ((13 : ℝ) / 10) ≤
        (2 : ℝ) ^ ((2574 : ℝ) / 10 - (238 : ℝ)) := by
    have h0 := rpow_two_add_div_ge (m := 19) (k := 2) (n := 5) (c := (13 : ℝ) / 10)
      (by norm_num) (by norm_num)
    have heq : ((19 : ℕ) : ℝ) + ((2 : ℕ) : ℝ) / ((5 : ℕ) : ℝ) =
        (2574 : ℝ) / 10 - (238 : ℝ) := by norm_num
    rw [heq] at h0
    exact h0
  have hLA_coeff :
      (255255 : ℝ) ≤
        ((40 : ℝ) / 100) * (2 : ℝ) ^ ((2574 : ℝ) / 10 - (238 : ℝ)) := by
    calc
      (255255 : ℝ) ≤ ((40 : ℝ) / 100) * ((2 : ℝ) ^ (19 : ℕ) * ((13 : ℝ) / 10)) := by norm_num
      _ ≤ ((40 : ℝ) / 100) * (2 : ℝ) ^ ((2574 : ℝ) / 10 - (238 : ℝ)) :=
        mul_le_mul_of_nonneg_left hLA_pow (by norm_num)
  have hLA :
      m.c_bw * m.w_eff * m.B_add * m.N_filt ^ 2 ≤
        ((40 : ℝ) / 100) * (2 : ℝ) ^ ((2574 : ℝ) / 10) :=
    hLA_raw.trans (mul_rpow_two_le_frac hLA_coeff)
  have hOv_pow : (2 : ℝ) ^ (17 : ℕ) ≤ (2 : ℝ) ^ ((2574 : ℝ) / 10 - (240 : ℝ)) :=
    rpow_two_ge_pow_nat (m := 17) (by norm_num)
  have hOv_coeff :
      (1 : ℝ) ≤ ((5 : ℝ) / 100) * (2 : ℝ) ^ ((2574 : ℝ) / 10 - (240 : ℝ)) := by
    calc
      (1 : ℝ) ≤ ((5 : ℝ) / 100) * (2 : ℝ) ^ (17 : ℕ) := by norm_num
      _ ≤ ((5 : ℝ) / 100) * (2 : ℝ) ^ ((2574 : ℝ) / 10 - (240 : ℝ)) :=
        mul_le_mul_of_nonneg_left hOv_pow (by norm_num)
  have hOv :
      m.T_lingen + m.T_online ≤ ((5 : ℝ) / 100) * (2 : ℝ) ^ ((2574 : ℝ) / 10) := by
    have h1 : (2 : ℝ) ^ (240 : ℝ) ≤ ((5 : ℝ) / 100) * (2 : ℝ) ^ ((2574 : ℝ) / 10) := by
      have h0 := mul_rpow_two_le_frac (e := (240 : ℝ)) hOv_coeff
      rwa [one_mul] at h0
    exact m.hT_overhead_le.trans h1
  unfold bls48_581_asic_total_of_model
  linarith

/-- Any `BLS48_581_TNFSModel` beats the `2^(2704/10)` (`2^270.4`) `G₁` Pollard-`ρ` barrier by
at least `2^13`. -/
theorem bls48_581_beats_g1_rho_of_model (m : BLS48_581_TNFSModel) :
    bls48_581_asic_total_of_model m * (2 : ℝ) ^ (13 : ℝ) ≤ (2 : ℝ) ^ ((2704 : ℝ) / 10) := by
  calc
    bls48_581_asic_total_of_model m * (2 : ℝ) ^ (13 : ℝ)
        ≤ (2 : ℝ) ^ ((2574 : ℝ) / 10) * (2 : ℝ) ^ (13 : ℝ) :=
      mul_le_mul_of_nonneg_right (bls48_581_asic_floor_of_model m)
        (Real.rpow_nonneg (by norm_num : (0 : ℝ) ≤ 2) _)
    _ = (2 : ℝ) ^ ((2574 : ℝ) / 10 + (13 : ℝ)) :=
      (Real.rpow_add (by norm_num : (0 : ℝ) < 2) _ _).symm
    _ = (2 : ℝ) ^ ((2704 : ℝ) / 10) := by
      congr 1
      norm_num

/-- Any `KSS18_638_TNFSModel` satisfies the `2^(1831/10)` (`2^183.1`) bit-operation floor. -/
theorem kss18_638_asic_floor_of_model (m : KSS18_638_TNFSModel) :
    kss18_638_asic_total_of_model m ≤ (2 : ℝ) ^ ((1831 : ℝ) / 10) := by
  have hSieve_raw :
      m.S_tot * m.c_cell ≤ (34 : ℝ) * (2 : ℝ) ^ ((1773 : ℝ) / 10) := by
    calc
      m.S_tot * m.c_cell ≤ (2 : ℝ) ^ ((1773 : ℝ) / 10) * 34 :=
        mul_le_mul m.hS_tot_le m.hc_cell_le m.hc_cell_nonneg
          (Real.rpow_nonneg (by norm_num : (0 : ℝ) ≤ 2) _)
      _ = (34 : ℝ) * (2 : ℝ) ^ ((1773 : ℝ) / 10) := by ring
  have hSieve_pow :
      (2 : ℝ) ^ (5 : ℕ) * ((17 : ℝ) / 10) ≤
        (2 : ℝ) ^ ((1831 : ℝ) / 10 - (1773 : ℝ) / 10) := by
    have h0 := rpow_two_add_div_ge (m := 5) (k := 4) (n := 5) (c := (17 : ℝ) / 10)
      (by norm_num) (by norm_num)
    have heq : ((5 : ℕ) : ℝ) + ((4 : ℕ) : ℝ) / ((5 : ℕ) : ℝ) =
        (1831 : ℝ) / 10 - (1773 : ℝ) / 10 := by norm_num
    rw [heq] at h0
    exact h0
  have hSieve_coeff :
      (34 : ℝ) ≤
        ((63 : ℝ) / 100) * (2 : ℝ) ^ ((1831 : ℝ) / 10 - (1773 : ℝ) / 10) := by
    calc
      (34 : ℝ) ≤ ((63 : ℝ) / 100) * ((2 : ℝ) ^ (5 : ℕ) * ((17 : ℝ) / 10)) := by norm_num
      _ ≤ ((63 : ℝ) / 100) * (2 : ℝ) ^ ((1831 : ℝ) / 10 - (1773 : ℝ) / 10) :=
        mul_le_mul_of_nonneg_left hSieve_pow (by norm_num)
  have hSieve :
      m.S_tot * m.c_cell ≤ ((63 : ℝ) / 100) * (2 : ℝ) ^ ((1831 : ℝ) / 10) :=
    hSieve_raw.trans (mul_rpow_two_le_frac hSieve_coeff)
  have hNsq : m.N_filt ^ 2 ≤ (2 : ℝ) ^ ((1634 : ℝ) / 10) := by
    have h0 := sq_le_rpow_two_of_le m.hN_filt_nonneg m.hN_filt_le
    have heq : 2 * ((817 : ℝ) / 10) = (1634 : ℝ) / 10 := by norm_num
    rw [heq] at h0
    exact h0
  have hLA_raw :
      m.c_bw * m.w_eff * m.B_add * m.N_filt ^ 2 ≤
        (235620 : ℝ) * (2 : ℝ) ^ ((1634 : ℝ) / 10) := by
    calc
      m.c_bw * m.w_eff * m.B_add * m.N_filt ^ 2
          ≤ ((33 : ℝ) / 16) * 238 * 480 * (2 : ℝ) ^ ((1634 : ℝ) / 10) :=
        mul_le_mul₄ m.hc_bw_nonneg m.hw_eff_nonneg m.hB_add_nonneg (sq_nonneg _)
          m.hc_bw_le m.hw_eff_le m.hB_add_le hNsq
      _ = (235620 : ℝ) * (2 : ℝ) ^ ((1634 : ℝ) / 10) := by ring
  have hLA_pow :
      (2 : ℝ) ^ (19 : ℕ) * ((3 : ℝ) / 2) ≤
        (2 : ℝ) ^ ((1831 : ℝ) / 10 - (1634 : ℝ) / 10) := by
    have h0 := rpow_two_add_div_ge (m := 19) (k := 7) (n := 10) (c := (3 : ℝ) / 2)
      (by norm_num) (by norm_num)
    have heq : ((19 : ℕ) : ℝ) + ((7 : ℕ) : ℝ) / ((10 : ℕ) : ℝ) =
        (1831 : ℝ) / 10 - (1634 : ℝ) / 10 := by norm_num
    rw [heq] at h0
    exact h0
  have hLA_coeff :
      (235620 : ℝ) ≤
        ((35 : ℝ) / 100) * (2 : ℝ) ^ ((1831 : ℝ) / 10 - (1634 : ℝ) / 10) := by
    calc
      (235620 : ℝ) ≤ ((35 : ℝ) / 100) * ((2 : ℝ) ^ (19 : ℕ) * ((3 : ℝ) / 2)) := by norm_num
      _ ≤ ((35 : ℝ) / 100) * (2 : ℝ) ^ ((1831 : ℝ) / 10 - (1634 : ℝ) / 10) :=
        mul_le_mul_of_nonneg_left hLA_pow (by norm_num)
  have hLA :
      m.c_bw * m.w_eff * m.B_add * m.N_filt ^ 2 ≤
        ((35 : ℝ) / 100) * (2 : ℝ) ^ ((1831 : ℝ) / 10) :=
    hLA_raw.trans (mul_rpow_two_le_frac hLA_coeff)
  have hOv_pow : (2 : ℝ) ^ (18 : ℕ) ≤ (2 : ℝ) ^ ((1831 : ℝ) / 10 - (165 : ℝ)) :=
    rpow_two_ge_pow_nat (m := 18) (by norm_num)
  have hOv_coeff :
      (1 : ℝ) ≤ ((2 : ℝ) / 100) * (2 : ℝ) ^ ((1831 : ℝ) / 10 - (165 : ℝ)) := by
    calc
      (1 : ℝ) ≤ ((2 : ℝ) / 100) * (2 : ℝ) ^ (18 : ℕ) := by norm_num
      _ ≤ ((2 : ℝ) / 100) * (2 : ℝ) ^ ((1831 : ℝ) / 10 - (165 : ℝ)) :=
        mul_le_mul_of_nonneg_left hOv_pow (by norm_num)
  have hOv :
      m.T_lingen + m.T_online ≤ ((2 : ℝ) / 100) * (2 : ℝ) ^ ((1831 : ℝ) / 10) := by
    have h1 : (2 : ℝ) ^ (165 : ℝ) ≤ ((2 : ℝ) / 100) * (2 : ℝ) ^ ((1831 : ℝ) / 10) := by
      have h0 := mul_rpow_two_le_frac (e := (165 : ℝ)) hOv_coeff
      rwa [one_mul] at h0
    exact m.hT_overhead_le.trans h1
  unfold kss18_638_asic_total_of_model
  linarith

/-- Any `KSS16_330_TNFSModel` satisfies the `2^(1257/10)` (`2^125.7`) bit-operation floor. -/
theorem kss16_330_asic_floor_of_model (m : KSS16_330_TNFSModel) :
    kss16_330_asic_total_of_model m ≤ (2 : ℝ) ^ ((1257 : ℝ) / 10) := by
  have hSieve_raw :
      m.S_tot * m.c_cell ≤ (32 : ℝ) * (2 : ℝ) ^ (120 : ℝ) := by
    calc
      m.S_tot * m.c_cell ≤ (2 : ℝ) ^ (120 : ℝ) * 32 :=
        mul_le_mul m.hS_tot_le m.hc_cell_le m.hc_cell_nonneg
          (Real.rpow_nonneg (by norm_num : (0 : ℝ) ≤ 2) _)
      _ = (32 : ℝ) * (2 : ℝ) ^ (120 : ℝ) := by ring
  have hSieve_pow :
      (2 : ℝ) ^ (5 : ℕ) * ((8 : ℝ) / 5) ≤
        (2 : ℝ) ^ ((1257 : ℝ) / 10 - (120 : ℝ)) := by
    have h0 := rpow_two_add_div_ge (m := 5) (k := 7) (n := 10) (c := (8 : ℝ) / 5)
      (by norm_num) (by norm_num)
    have heq : ((5 : ℕ) : ℝ) + ((7 : ℕ) : ℝ) / ((10 : ℕ) : ℝ) =
        (1257 : ℝ) / 10 - (120 : ℝ) := by norm_num
    rw [heq] at h0
    exact h0
  have hSieve_coeff :
      (32 : ℝ) ≤
        ((63 : ℝ) / 100) * (2 : ℝ) ^ ((1257 : ℝ) / 10 - (120 : ℝ)) := by
    calc
      (32 : ℝ) ≤ ((63 : ℝ) / 100) * ((2 : ℝ) ^ (5 : ℕ) * ((8 : ℝ) / 5)) := by norm_num
      _ ≤ ((63 : ℝ) / 100) * (2 : ℝ) ^ ((1257 : ℝ) / 10 - (120 : ℝ)) :=
        mul_le_mul_of_nonneg_left hSieve_pow (by norm_num)
  have hSieve :
      m.S_tot * m.c_cell ≤ ((63 : ℝ) / 100) * (2 : ℝ) ^ ((1257 : ℝ) / 10) :=
    hSieve_raw.trans (mul_rpow_two_le_frac hSieve_coeff)
  have hNsq : m.N_filt ^ 2 ≤ (2 : ℝ) ^ ((1072 : ℝ) / 10) := by
    have h0 := sq_le_rpow_two_of_le m.hN_filt_nonneg m.hN_filt_le
    have heq : 2 * ((536 : ℝ) / 10) = (1072 : ℝ) / 10 := by norm_num
    rw [heq] at h0
    exact h0
  have hLA_raw :
      m.c_bw * m.w_eff * m.B_add * m.N_filt ^ 2 ≤
        (121440 : ℝ) * (2 : ℝ) ^ ((1072 : ℝ) / 10) := by
    calc
      m.c_bw * m.w_eff * m.B_add * m.N_filt ^ 2
          ≤ ((33 : ℝ) / 16) * 230 * 256 * (2 : ℝ) ^ ((1072 : ℝ) / 10) :=
        mul_le_mul₄ m.hc_bw_nonneg m.hw_eff_nonneg m.hB_add_nonneg (sq_nonneg _)
          m.hc_bw_le m.hw_eff_le m.hB_add_le hNsq
      _ = (121440 : ℝ) * (2 : ℝ) ^ ((1072 : ℝ) / 10) := by ring
  have hLA_pow :
      (2 : ℝ) ^ (18 : ℕ) * ((7 : ℝ) / 5) ≤
        (2 : ℝ) ^ ((1257 : ℝ) / 10 - (1072 : ℝ) / 10) := by
    have h0 := rpow_two_add_div_ge (m := 18) (k := 1) (n := 2) (c := (7 : ℝ) / 5)
      (by norm_num) (by norm_num)
    have heq : ((18 : ℕ) : ℝ) + ((1 : ℕ) : ℝ) / ((2 : ℕ) : ℝ) =
        (1257 : ℝ) / 10 - (1072 : ℝ) / 10 := by norm_num
    rw [heq] at h0
    exact h0
  have hLA_coeff :
      (121440 : ℝ) ≤
        ((35 : ℝ) / 100) * (2 : ℝ) ^ ((1257 : ℝ) / 10 - (1072 : ℝ) / 10) := by
    calc
      (121440 : ℝ) ≤ ((35 : ℝ) / 100) * ((2 : ℝ) ^ (18 : ℕ) * ((7 : ℝ) / 5)) := by norm_num
      _ ≤ ((35 : ℝ) / 100) * (2 : ℝ) ^ ((1257 : ℝ) / 10 - (1072 : ℝ) / 10) :=
        mul_le_mul_of_nonneg_left hLA_pow (by norm_num)
  have hLA :
      m.c_bw * m.w_eff * m.B_add * m.N_filt ^ 2 ≤
        ((35 : ℝ) / 100) * (2 : ℝ) ^ ((1257 : ℝ) / 10) :=
    hLA_raw.trans (mul_rpow_two_le_frac hLA_coeff)
  have hOv_pow : (2 : ℝ) ^ (17 : ℕ) ≤ (2 : ℝ) ^ ((1257 : ℝ) / 10 - (108 : ℝ)) :=
    rpow_two_ge_pow_nat (m := 17) (by norm_num)
  have hOv_coeff :
      (1 : ℝ) ≤ ((2 : ℝ) / 100) * (2 : ℝ) ^ ((1257 : ℝ) / 10 - (108 : ℝ)) := by
    calc
      (1 : ℝ) ≤ ((2 : ℝ) / 100) * (2 : ℝ) ^ (17 : ℕ) := by norm_num
      _ ≤ ((2 : ℝ) / 100) * (2 : ℝ) ^ ((1257 : ℝ) / 10 - (108 : ℝ)) :=
        mul_le_mul_of_nonneg_left hOv_pow (by norm_num)
  have hOv :
      m.T_lingen + m.T_online ≤ ((2 : ℝ) / 100) * (2 : ℝ) ^ ((1257 : ℝ) / 10) := by
    have h1 : (2 : ℝ) ^ (108 : ℝ) ≤ ((2 : ℝ) / 100) * (2 : ℝ) ^ ((1257 : ℝ) / 10) := by
      have h0 := mul_rpow_two_le_frac (e := (108 : ℝ)) hOv_coeff
      rwa [one_mul] at h0
    exact m.hT_overhead_le.trans h1
  unfold kss16_330_asic_total_of_model
  linarith

/-- Any `BW6_509_TNFSModel` satisfies the `2^(898/10)` (`2^89.8`) bit-operation floor. -/
theorem bw6_509_asic_floor_of_model (m : BW6_509_TNFSModel) :
    bw6_509_asic_total_of_model m ≤ (2 : ℝ) ^ ((898 : ℝ) / 10) := by
  have hSieve_raw :
      m.S_tot * m.c_cell ≤ (29 : ℝ) * (2 : ℝ) ^ ((843 : ℝ) / 10) := by
    calc
      m.S_tot * m.c_cell ≤ (2 : ℝ) ^ ((843 : ℝ) / 10) * 29 :=
        mul_le_mul m.hS_tot_le m.hc_cell_le m.hc_cell_nonneg
          (Real.rpow_nonneg (by norm_num : (0 : ℝ) ≤ 2) _)
      _ = (29 : ℝ) * (2 : ℝ) ^ ((843 : ℝ) / 10) := by ring
  have hSieve_pow :
      (2 : ℝ) ^ (5 : ℕ) * ((7 : ℝ) / 5) ≤
        (2 : ℝ) ^ ((898 : ℝ) / 10 - (843 : ℝ) / 10) := by
    have h0 := rpow_two_add_div_ge (m := 5) (k := 1) (n := 2) (c := (7 : ℝ) / 5)
      (by norm_num) (by norm_num)
    have heq : ((5 : ℕ) : ℝ) + ((1 : ℕ) : ℝ) / ((2 : ℕ) : ℝ) =
        (898 : ℝ) / 10 - (843 : ℝ) / 10 := by norm_num
    rw [heq] at h0
    exact h0
  have hSieve_coeff :
      (29 : ℝ) ≤
        ((65 : ℝ) / 100) * (2 : ℝ) ^ ((898 : ℝ) / 10 - (843 : ℝ) / 10) := by
    calc
      (29 : ℝ) ≤ ((65 : ℝ) / 100) * ((2 : ℝ) ^ (5 : ℕ) * ((7 : ℝ) / 5)) := by norm_num
      _ ≤ ((65 : ℝ) / 100) * (2 : ℝ) ^ ((898 : ℝ) / 10 - (843 : ℝ) / 10) :=
        mul_le_mul_of_nonneg_left hSieve_pow (by norm_num)
  have hSieve :
      m.S_tot * m.c_cell ≤ ((65 : ℝ) / 100) * (2 : ℝ) ^ ((898 : ℝ) / 10) :=
    hSieve_raw.trans (mul_rpow_two_le_frac hSieve_coeff)
  have hNsq : m.N_filt ^ 2 ≤ (2 : ℝ) ^ ((712 : ℝ) / 10) := by
    have h0 := sq_le_rpow_two_of_le m.hN_filt_nonneg m.hN_filt_le
    have heq : 2 * ((356 : ℝ) / 10) = (712 : ℝ) / 10 := by norm_num
    rw [heq] at h0
    exact h0
  have hLA_raw :
      m.c_bw * m.w_eff * m.B_add * m.N_filt ^ 2 ≤
        (125664 : ℝ) * (2 : ℝ) ^ ((712 : ℝ) / 10) := by
    calc
      m.c_bw * m.w_eff * m.B_add * m.N_filt ^ 2
          ≤ ((33 : ℝ) / 16) * 238 * 256 * (2 : ℝ) ^ ((712 : ℝ) / 10) :=
        mul_le_mul₄ m.hc_bw_nonneg m.hw_eff_nonneg m.hB_add_nonneg (sq_nonneg _)
          m.hc_bw_le m.hw_eff_le m.hB_add_le hNsq
      _ = (125664 : ℝ) * (2 : ℝ) ^ ((712 : ℝ) / 10) := by ring
  have hLA_pow :
      (2 : ℝ) ^ (18 : ℕ) * ((3 : ℝ) / 2) ≤
        (2 : ℝ) ^ ((898 : ℝ) / 10 - (712 : ℝ) / 10) := by
    have h0 := rpow_two_add_div_ge (m := 18) (k := 3) (n := 5) (c := (3 : ℝ) / 2)
      (by norm_num) (by norm_num)
    have heq : ((18 : ℕ) : ℝ) + ((3 : ℕ) : ℝ) / ((5 : ℕ) : ℝ) =
        (898 : ℝ) / 10 - (712 : ℝ) / 10 := by norm_num
    rw [heq] at h0
    exact h0
  have hLA_coeff :
      (125664 : ℝ) ≤
        ((33 : ℝ) / 100) * (2 : ℝ) ^ ((898 : ℝ) / 10 - (712 : ℝ) / 10) := by
    calc
      (125664 : ℝ) ≤ ((33 : ℝ) / 100) * ((2 : ℝ) ^ (18 : ℕ) * ((3 : ℝ) / 2)) := by norm_num
      _ ≤ ((33 : ℝ) / 100) * (2 : ℝ) ^ ((898 : ℝ) / 10 - (712 : ℝ) / 10) :=
        mul_le_mul_of_nonneg_left hLA_pow (by norm_num)
  have hLA :
      m.c_bw * m.w_eff * m.B_add * m.N_filt ^ 2 ≤
        ((33 : ℝ) / 100) * (2 : ℝ) ^ ((898 : ℝ) / 10) :=
    hLA_raw.trans (mul_rpow_two_le_frac hLA_coeff)
  have hOv_pow : (2 : ℝ) ^ (17 : ℕ) ≤ (2 : ℝ) ^ ((898 : ℝ) / 10 - (72 : ℝ)) :=
    rpow_two_ge_pow_nat (m := 17) (by norm_num)
  have hOv_coeff :
      (1 : ℝ) ≤ ((2 : ℝ) / 100) * (2 : ℝ) ^ ((898 : ℝ) / 10 - (72 : ℝ)) := by
    calc
      (1 : ℝ) ≤ ((2 : ℝ) / 100) * (2 : ℝ) ^ (17 : ℕ) := by norm_num
      _ ≤ ((2 : ℝ) / 100) * (2 : ℝ) ^ ((898 : ℝ) / 10 - (72 : ℝ)) :=
        mul_le_mul_of_nonneg_left hOv_pow (by norm_num)
  have hOv :
      m.T_lingen + m.T_online ≤ ((2 : ℝ) / 100) * (2 : ℝ) ^ ((898 : ℝ) / 10) := by
    have h1 : (2 : ℝ) ^ (72 : ℝ) ≤ ((2 : ℝ) / 100) * (2 : ℝ) ^ ((898 : ℝ) / 10) := by
      have h0 := mul_rpow_two_le_frac (e := (72 : ℝ)) hOv_coeff
      rwa [one_mul] at h0
    exact m.hT_overhead_le.trans h1
  unfold bw6_509_asic_total_of_model
  linarith

/-! ### Heuristic-Instantiated Concrete ASIC Totals & Collapses -/

/-- Dedicated-ASIC `BLS48-581` total bit-operation cost under
`HEURISTIC_bls48_581_tnfs_smoothness_and_sge`. -/
noncomputable def bls48_581_asic_total : ℝ :=
  bls48_581_asic_total_of_model HEURISTIC_bls48_581_tnfs_smoothness_and_sge

/-- Dedicated-ASIC `KSS18-638` total bit-operation cost under
`HEURISTIC_kss18_638_tnfs_smoothness_and_sge`. -/
noncomputable def kss18_638_asic_total : ℝ :=
  kss18_638_asic_total_of_model HEURISTIC_kss18_638_tnfs_smoothness_and_sge

/-- Dedicated-ASIC `KSS16-330` total bit-operation cost under
`HEURISTIC_kss16_330_tnfs_smoothness_and_sge`. -/
noncomputable def kss16_330_asic_total : ℝ :=
  kss16_330_asic_total_of_model HEURISTIC_kss16_330_tnfs_smoothness_and_sge

/-- Dedicated-ASIC `BW6-509` total bit-operation cost under
`HEURISTIC_bw6_509_tnfs_smoothness_and_sge`. -/
noncomputable def bw6_509_asic_total : ℝ :=
  bw6_509_asic_total_of_model HEURISTIC_bw6_509_tnfs_smoothness_and_sge

/-- Dedicated-ASIC `BLS48-581` floor (`≤ 2^(2574/10)`), conditional on
`HEURISTIC_bls48_581_tnfs_smoothness_and_sge`. -/
theorem bls48_581_asic_floor_heuristic :
    bls48_581_asic_total ≤ (2 : ℝ) ^ ((2574 : ℝ) / 10) :=
  bls48_581_asic_floor_of_model HEURISTIC_bls48_581_tnfs_smoothness_and_sge

/-- Dedicated-ASIC `BLS48-581` beats the `2^(2704/10)` `G₁` Pollard-`ρ` barrier by at least
`2^13`, conditional on `HEURISTIC_bls48_581_tnfs_smoothness_and_sge`. -/
theorem bls48_581_beats_g1_rho :
    bls48_581_asic_total * (2 : ℝ) ^ (13 : ℝ) ≤ (2 : ℝ) ^ ((2704 : ℝ) / 10) :=
  bls48_581_beats_g1_rho_of_model HEURISTIC_bls48_581_tnfs_smoothness_and_sge

/-- Dedicated-ASIC `KSS18-638` floor (`≤ 2^(1831/10)`), conditional on
`HEURISTIC_kss18_638_tnfs_smoothness_and_sge`. -/
theorem kss18_638_asic_floor_heuristic :
    kss18_638_asic_total ≤ (2 : ℝ) ^ ((1831 : ℝ) / 10) :=
  kss18_638_asic_floor_of_model HEURISTIC_kss18_638_tnfs_smoothness_and_sge

/-- Dedicated-ASIC `KSS16-330` floor (`≤ 2^(1257/10)`), conditional on
`HEURISTIC_kss16_330_tnfs_smoothness_and_sge`. -/
theorem kss16_330_asic_floor_heuristic :
    kss16_330_asic_total ≤ (2 : ℝ) ^ ((1257 : ℝ) / 10) :=
  kss16_330_asic_floor_of_model HEURISTIC_kss16_330_tnfs_smoothness_and_sge

/-- Dedicated-ASIC `BW6-509` floor (`≤ 2^(898/10)`), conditional on
`HEURISTIC_bw6_509_tnfs_smoothness_and_sge`. -/
theorem bw6_509_asic_floor_heuristic :
    bw6_509_asic_total ≤ (2 : ℝ) ^ ((898 : ℝ) / 10) :=
  bw6_509_asic_floor_of_model HEURISTIC_bw6_509_tnfs_smoothness_and_sge

/-- Combined dedicated-ASIC collapse summary for `BLS48-581`, `KSS18-638`, `KSS16-330`, and
`BW6-509` (Branch `97`), conditional on the four corresponding Folder-`13` heuristics. -/
theorem higher_pairing_collapses_heuristic :
    bls48_581_asic_total ≤ (2 : ℝ) ^ ((2574 : ℝ) / 10) ∧
    bls48_581_asic_total * (2 : ℝ) ^ (13 : ℝ) ≤ (2 : ℝ) ^ ((2704 : ℝ) / 10) ∧
    kss18_638_asic_total ≤ (2 : ℝ) ^ ((1831 : ℝ) / 10) ∧
    kss16_330_asic_total ≤ (2 : ℝ) ^ ((1257 : ℝ) / 10) ∧
    bw6_509_asic_total ≤ (2 : ℝ) ^ ((898 : ℝ) / 10) :=
  ⟨bls48_581_asic_floor_heuristic,
   bls48_581_beats_g1_rho,
   kss18_638_asic_floor_heuristic,
   kss16_330_asic_floor_heuristic,
   bw6_509_asic_floor_heuristic⟩

end Classiquant.DLPFloors.HigherPairingCollapses
