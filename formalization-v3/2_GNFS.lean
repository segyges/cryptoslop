import «1_CostModel»
import Mathlib.Data.Nat.Prime.Basic
import Mathlib.Data.Fintype.Card
import Mathlib.Data.Fintype.Pi
import Mathlib.Data.ZMod.Basic
import Mathlib.Algebra.Polynomial.Basic
import Mathlib.Algebra.Polynomial.Eval.Defs
import Mathlib.Algebra.Polynomial.Degree.Defs
import Mathlib.Algebra.Polynomial.FieldDivision
import Mathlib.RingTheory.Polynomial.GaussLemma
import Mathlib.FieldTheory.Finite.Basic
import Mathlib.Tactic.Ring
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.ComputeDegree

/-!
# `2_GNFS` — Genuine Gate-Level GNFS Subroutines & Functional Specifications

Every `Costed` subroutine in this file is 100% computable, contains **zero** `let _ ←` discarded
stages, and comes with:
1. A functional correctness theorem (`*_spec`) characterizing `.val`, and
2. An explicit gate-count bound (`ops_*_le`) in primitive 1-bit Boolean / `fullAdder` operations.

Standard textbook algebra and number theory (Gauss's Lemma, `ZMod`, polynomial Euclidean division,
`Nat.minFac` cofactor primality, commutative ring identities) are imported directly from Mathlib.
-/

namespace V3.GNFS

open V3.CostModel
open scoped Polynomial

/-! ## 1. Modular Arithmetic, Factor Extraction & Irreducible Base-`2^292` Polynomial Selection -/

/-- Textbook primality over `Nat` (equivalent to `Nat.Prime` via `isPrime_iff_natPrime`). -/
def IsPrime (p : Nat) : Prop :=
  2 ≤ p ∧ ∀ d : Nat, d ∣ p → d = 1 ∨ d = p

theorem isPrime_iff_natPrime (p : Nat) : IsPrime p ↔ Nat.Prime p :=
  Nat.prime_def.symm

theorem IsPrime.dvd_mul {p a b : Nat} (hp : IsPrime p) (hdvd : p ∣ a * b) :
    p ∣ a ∨ p ∣ b :=
  ((isPrime_iff_natPrime p).mp hp).dvd_mul.mp hdvd

/-- **1-LP Cofactor Primality Theorem (`cofactor_prime_of_lt_sq`) via Mathlib's `Nat.minFac`:**
If `1 < C`, `C < B * B`, and no prime `p ≤ B` divides `C`, then `C` is unconditionally prime. -/
theorem cofactor_prime_of_lt_sq {B C : Nat}
    (hC_gt1 : 1 < C) (hC_lt : C < B * B)
    (hno_small : ∀ p : Nat, IsPrime p → p ≤ B → ¬ p ∣ C) :
    IsPrime C := by
  rw [isPrime_iff_natPrime]
  by_contra hnot
  have hsq : C.minFac ^ 2 ≤ C := Nat.minFac_sq_le_self (by omega) hnot
  have hmf_prime : Nat.Prime C.minFac := Nat.minFac_prime (by omega)
  have hmf_dvd : C.minFac ∣ C := Nat.minFac_dvd C
  have hgt : B < C.minFac := by
    by_contra hle
    exact hno_small C.minFac ((isPrime_iff_natPrime _).mpr hmf_prime) (by omega) hmf_dvd
  have hbb : B * B ≤ C.minFac ^ 2 := by
    rw [sq]
    exact Nat.mul_le_mul (by omega) (by omega)
  omega

/-- Gate-level modular multiplication `(a * b) % m` for `w`-bit inputs (`≤ 10 * w^2 + 6 * w` ops). -/
def modMulBits (w : Nat) (a b m : Bits) : Costed Bits := do
  let prod ← mulBits w a b
  let qr ← divModBits (2 * w) w prod m
  pure qr.2

theorem ops_modMulBits_le (w : Nat) (a b m : Bits) (hw : 1 ≤ w) :
    (modMulBits w a b m).ops ≤ 10 * w * w + 6 * w := by
  have hm := (mulBits_spec w a b hw).2.2
  have hd := ops_divModBits_le (2 * w) w (mulBits w a b).val m
  simp only [modMulBits, Costed.monad_bind_ops, Costed.monad_pure_ops, Nat.add_zero]
  have hexp : 3 * (w + 1) * (2 * w) = 6 * w * w + 6 * w := by ring
  linarith

theorem modMulBits_spec (w : Nat) (a b m : Bits)
    (hw : 1 ≤ w)
    (ha : ofBits a < 2 ^ w) (hb : ofBits b < 2 ^ w)
    (hm_pos : 0 < ofBits m) (hm_lt : ofBits m < 2 ^ w) :
    (modMulBits w a b m).val.length = w ∧
    ofBits (modMulBits w a b m).val = (ofBits a * ofBits b) % ofBits m ∧
    (modMulBits w a b m).ops ≤ 10 * w * w + 6 * w := by
  obtain ⟨_, hmul_val, _⟩ := mulBits_spec w a b hw
  rw [Nat.mod_eq_of_lt ha, Nat.mod_eq_of_lt hb] at hmul_val
  have hprod_lt : ofBits (mulBits w a b).val < 2 ^ (2 * w) := by
    rw [hmul_val]
    have hexp : 2 ^ w * 2 ^ w = 2 ^ (2 * w) := by ring
    have hlt : ofBits a * ofBits b < 2 ^ w * 2 ^ w :=
      Nat.mul_lt_mul'' ha hb
    omega
  obtain ⟨_, hr_len, _, hr_val, _⟩ :=
    divModBits_spec (2 * w) w (mulBits w a b).val m hprod_lt hm_pos hm_lt
  rw [hmul_val] at hr_val
  exact ⟨by simpa only [modMulBits, Costed.monad_bind_val, Costed.monad_pure_val] using hr_len,
    by simpa only [modMulBits, Costed.monad_bind_val, Costed.monad_pure_val] using hr_val,
    ops_modMulBits_le w a b m hw⟩

/-- Right-to-left binary modular exponentiation `base ^ (ofBits expBits) % m` in `Costed`. -/
def modPowBits (w : Nat) (base : Bits) (m : Bits) : Bits → Costed Bits
  | [] => do
    let qr ← divModBits w w (toBits w 1) m
    pure qr.2
  | e :: es => do
    let hi ← modPowBits w base m es
    let sq ← modMulBits w hi hi m
    let mulB ← modMulBits w sq base m
    muxBits e mulB sq

theorem ops_modPowBits_le (w : Nat) (base m expBits : Bits) (hw : 1 ≤ w) :
    (modPowBits w base m expBits).ops ≤
      3 * (w + 1) * w + expBits.length * (20 * w * w + 13 * w) := by
  induction expBits with
  | nil =>
    simp only [modPowBits, Costed.monad_bind_ops, Costed.monad_pure_ops, List.length_nil,
      Nat.zero_mul, Nat.add_zero]
    exact ops_divModBits_le w w (toBits w 1) m
  | cons e es ih =>
    have hsq_len :
        (modMulBits w (modPowBits w base m es).val (modPowBits w base m es).val m).val.length = w := by
      simp only [modMulBits, divModBits, Costed.monad_bind_val, Costed.monad_pure_val, length_fitBits]
    have hmb_len :
        (modMulBits w (modMulBits w (modPowBits w base m es).val (modPowBits w base m es).val m).val
          base m).val.length = w := by
      simp only [modMulBits, divModBits, Costed.monad_bind_val, Costed.monad_pure_val, length_fitBits]
    have hlen_eq :
        (modMulBits w (modMulBits w (modPowBits w base m es).val (modPowBits w base m es).val m).val
          base m).val.length =
        (modMulBits w (modPowBits w base m es).val (modPowBits w base m es).val m).val.length := by
      rw [hmb_len, hsq_len]
    have hm1 := ops_modMulBits_le w (modPowBits w base m es).val (modPowBits w base m es).val m hw
    have hm2 := ops_modMulBits_le w
      (modMulBits w (modPowBits w base m es).val (modPowBits w base m es).val m).val base m hw
    simp only [modPowBits, Costed.monad_bind_ops, List.length_cons]
    rw [ops_muxBits _ _ _ hlen_eq, hmb_len]
    have hexp : (es.length + 1) * (20 * w * w + 13 * w) =
        es.length * (20 * w * w + 13 * w) + 20 * w * w + 13 * w := by ring
    linarith

theorem modPowBits_spec (w : Nat) (base m expBits : Bits)
    (hw : 1 ≤ w)
    (hbase : ofBits base < 2 ^ w)
    (hm_pos : 0 < ofBits m) (hm_lt : ofBits m < 2 ^ w) :
    (modPowBits w base m expBits).val.length = w ∧
    ofBits (modPowBits w base m expBits).val = (ofBits base ^ ofBits expBits) % ofBits m := by
  induction expBits with
  | nil =>
    have h1_lt : ofBits (toBits w 1) < 2 ^ w := by
      rw [ofBits_toBits]; exact Nat.mod_lt 1 (Nat.pow_pos (by decide))
    have hpow : 2 ≤ 2 ^ w := by
      have : 2 ^ 1 ≤ 2 ^ w := Nat.pow_le_pow_right (by decide) hw
      simpa using this
    have h1_val : ofBits (toBits w 1) = 1 := ofBits_toBits_eq (by omega)
    obtain ⟨_, hr_len, _, hr_val, _⟩ := divModBits_spec w w (toBits w 1) m h1_lt hm_pos hm_lt
    rw [h1_val] at hr_val
    exact ⟨by simpa only [modPowBits, Costed.monad_bind_val, Costed.monad_pure_val] using hr_len,
      by simpa only [modPowBits, Costed.monad_bind_val, Costed.monad_pure_val] using hr_val⟩
  | cons e es ih =>
    rcases ih with ⟨_, hhi_val⟩
    have hhi_lt : ofBits (modPowBits w base m es).val < 2 ^ w := by
      rw [hhi_val]; exact Nat.lt_trans (Nat.mod_lt _ hm_pos) hm_lt
    obtain ⟨hsq_len, hsq_val, _⟩ := modMulBits_spec w (modPowBits w base m es).val
      (modPowBits w base m es).val m hw hhi_lt hhi_lt hm_pos hm_lt
    have hsq_lt :
        ofBits (modMulBits w (modPowBits w base m es).val (modPowBits w base m es).val m).val < 2 ^ w := by
      rw [hsq_val]; exact Nat.lt_trans (Nat.mod_lt _ hm_pos) hm_lt
    obtain ⟨hmb_len, hmb_val, _⟩ := modMulBits_spec w
      (modMulBits w (modPowBits w base m es).val (modPowBits w base m es).val m).val
      base m hw hsq_lt hbase hm_pos hm_lt
    have hlen_eq :
        (modMulBits w (modMulBits w (modPowBits w base m es).val (modPowBits w base m es).val m).val
          base m).val.length =
        (modMulBits w (modPowBits w base m es).val (modPowBits w base m es).val m).val.length := by
      rw [hmb_len, hsq_len]
    have hsq_mod :
        ofBits (modMulBits w (modPowBits w base m es).val (modPowBits w base m es).val m).val =
        (ofBits base ^ (2 * ofBits es)) % ofBits m := by
      rw [hsq_val, hhi_val, ← Nat.mul_mod, ← Nat.pow_add, ← Nat.two_mul]
    refine ⟨?_, ?_⟩
    · simp only [modPowBits, Costed.monad_bind_val]
      rw [muxBits_val_eq _ _ _ hlen_eq]
      cases e <;> simp [hsq_len, hmb_len]
    · simp only [modPowBits, Costed.monad_bind_val, ofBits_cons]
      rw [muxBits_val_eq _ _ _ hlen_eq]
      cases e with
      | false =>
        simp only [Bool.false_eq_true, ↓reduceIte, Bool.toNat_false, Nat.zero_add]
        exact hsq_mod
      | true =>
        simp only [↓reduceIte, Bool.toNat_true]
        rw [hmb_val, hsq_mod, Nat.mod_mul_mod, Nat.pow_add, Nat.pow_one, Nat.mul_comm (ofBits base)]

/-- Pure `Nat` specification for modular factor-list product `(acc * ∏ base_i ^ exp_i) % N`. -/
def evalNatFactorFoldMod (N : Nat) (acc : Nat) : List (Nat × Nat) → Nat
  | [] => acc
  | (b, e) :: rest => evalNatFactorFoldMod N ((acc * ((b ^ e) % N)) % N) rest

/-- Gate-level modular product accumulator over `(baseBits, expBits)` factors modulo `N`. -/
def evalModFactorProdW (w ew : Nat) (nBits : Bits) (factors : List (Bits × Bits)) : Costed Bits := do
  let qr ← divModBits w w (toBits w 1) nBits
  Costed.foldlM (fun acc be => do
    let p ← modPowBits w be.1 nBits (fitBits ew be.2)
    modMulBits w acc p nBits) qr.2 factors

theorem evalModFactorProdW_spec (w ew : Nat) (nBits : Bits) (factors : List (Bits × Bits))
    (hw : 1 ≤ w)
    (hm_pos : 0 < ofBits nBits) (hm_lt : ofBits nBits < 2 ^ w)
    (hbounds : ∀ be ∈ factors, ofBits be.1 < 2 ^ w ∧ ofBits be.2 < 2 ^ ew) :
    let c := evalModFactorProdW w ew nBits factors
    let N := ofBits nBits
    ofBits c.val = evalNatFactorFoldMod N (1 % N) (factors.map fun be => (ofBits be.1, ofBits be.2)) ∧
    ofBits c.val < N ∧
    c.ops ≤ 3 * (w + 1) * w +
      factors.length * (3 * (w + 1) * w + ew * (20 * w * w + 13 * w) + 10 * w * w + 6 * w) := by
  let N := ofBits nBits
  have h1_lt : ofBits (toBits w 1) < 2 ^ w := by
    rw [ofBits_toBits]; exact Nat.mod_lt 1 (Nat.pow_pos (by decide))
  have hpow : 2 ≤ 2 ^ w := by
    have : 2 ^ 1 ≤ 2 ^ w := Nat.pow_le_pow_right (by decide) hw
    simpa using this
  have h1_val : ofBits (toBits w 1) = 1 := ofBits_toBits_eq (by omega)
  obtain ⟨_, _, _, hr_one, hops_one⟩ := divModBits_spec w w (toBits w 1) nBits h1_lt hm_pos hm_lt
  rw [h1_val] at hr_one
  let stepCost := 3 * (w + 1) * w + ew * (20 * w * w + 13 * w) + 10 * w * w + 6 * w
  have hfold_val : ∀ (acc : Bits) (fs : List (Bits × Bits)),
      ofBits acc < N →
      (∀ be ∈ fs, ofBits be.1 < 2 ^ w ∧ ofBits be.2 < 2 ^ ew) →
      let res := (Costed.foldlM (fun a be => do
        let p ← modPowBits w be.1 nBits (fitBits ew be.2)
        modMulBits w a p nBits) acc fs).val
      ofBits res = evalNatFactorFoldMod N (ofBits acc) (fs.map fun be => (ofBits be.1, ofBits be.2)) ∧
      ofBits res < N := by
    intro acc fs
    induction fs generalizing acc with
    | nil =>
      intro hacc _
      exact ⟨rfl, hacc⟩
    | cons be fs' ih =>
      intro hacc hfs
      obtain ⟨hb_lt, he_lt⟩ := hfs be (List.Mem.head _)
      have hacc_w : ofBits acc < 2 ^ w := Nat.lt_trans hacc hm_lt
      have hp_spec := modPowBits_spec w be.1 nBits (fitBits ew be.2) hw hb_lt hm_pos hm_lt
      have he_fit : ofBits (fitBits ew be.2) = ofBits be.2 := by
        rw [ofBits_fitBits, Nat.mod_eq_of_lt he_lt]
      rw [he_fit] at hp_spec
      have hp_lt_w : ofBits (modPowBits w be.1 nBits (fitBits ew be.2)).val < 2 ^ w := by
        rw [hp_spec.2]; exact Nat.lt_trans (Nat.mod_lt _ hm_pos) hm_lt
      obtain ⟨_, hm_val, _⟩ := modMulBits_spec w acc
        (modPowBits w be.1 nBits (fitBits ew be.2)).val nBits hw hacc_w hp_lt_w hm_pos hm_lt
      rw [hp_spec.2] at hm_val
      have hm_lt_N : ofBits (modMulBits w acc (modPowBits w be.1 nBits (fitBits ew be.2)).val nBits).val < N := by
        rw [hm_val]; exact Nat.mod_lt _ hm_pos
      have hrec := ih _ hm_lt_N (fun x hx => hfs x (List.Mem.tail _ hx))
      simp only [Costed.foldlM, Costed.monad_bind_val, List.map_cons, evalNatFactorFoldMod]
      rw [← hm_val]
      exact hrec
  have hfold_ops : ∀ (acc : Bits) (fs : List (Bits × Bits)),
      (Costed.foldlM (fun a be => do
        let p ← modPowBits w be.1 nBits (fitBits ew be.2)
        modMulBits w a p nBits) acc fs).ops ≤ fs.length * stepCost := by
    intro acc fs
    apply Costed.ops_foldlM_le stepCost
    intro a be
    have hp := ops_modPowBits_le w be.1 nBits (fitBits ew be.2) hw
    rw [length_fitBits] at hp
    have hm := ops_modMulBits_le w a (modPowBits w be.1 nBits (fitBits ew be.2)).val nBits hw
    simp only [Costed.monad_bind_ops]
    unfold stepCost
    omega
  have hone_lt_N : ofBits (divModBits w w (toBits w 1) nBits).val.2 < N := by
    rw [hr_one]; exact Nat.mod_lt 1 hm_pos
  obtain ⟨hv_eq, hv_lt⟩ := hfold_val (divModBits w w (toBits w 1) nBits).val.2 factors hone_lt_N hbounds
  rw [hr_one] at hv_eq
  have hops_f := hfold_ops (divModBits w w (toBits w 1) nBits).val.2 factors
  refine ⟨hv_eq, hv_lt, ?_⟩
  simp only [evalModFactorProdW, Costed.monad_bind_ops]
  unfold stepCost at hops_f
  omega

/-- Gate-level final GNFS extraction: `gcd(|X - Y|, N)` on `w`-bit integers. -/
def extractFactorW (w : Nat) (nBits xBits yBits : Bits) : Costed Bits := do
  let diff ← absDiffBits w xBits yBits
  gcdBits w diff nBits

theorem extractFactorW_spec (w N X Y : Nat)
    (hN_gt : 1 < N) (hN_lt : N < 2 ^ w)
    (hX_lt : X < N) (hY_lt : Y < N)
    (hsq : (X * X) % N = (Y * Y) % N)
    (hne : X ≠ Y)
    (hsum : X + Y ≠ N) :
    let c := extractFactorW w (toBits w N) (toBits w X) (toBits w Y)
    let d := ofBits c.val
    1 < d ∧ d < N ∧ d ∣ N ∧
    c.ops ≤ 5 * w + (2 * w + 2) * (3 * (w + 1) * w + 3 * w) := by
  have hX_pow : X < 2 ^ w := Nat.lt_trans hX_lt hN_lt
  have hY_pow : Y < 2 ^ w := Nat.lt_trans hY_lt hN_lt
  have hvN : ofBits (toBits w N) = N := ofBits_toBits_eq hN_lt
  have hvX : ofBits (toBits w X) = X := ofBits_toBits_eq hX_pow
  have hvY : ofBits (toBits w Y) = Y := ofBits_toBits_eq hY_pow
  obtain ⟨_, hdiff_val, hdiff_ops⟩ := absDiffBits_spec w (toBits w X) (toBits w Y)
    (by rw [hvX]; exact hX_pow) (by rw [hvY]; exact hY_pow)
  rw [hvX, hvY] at hdiff_val
  have hhi_lt : max X Y < N := Nat.max_lt.mpr ⟨hX_lt, hY_lt⟩
  have hlo_lt_hi : min X Y < max X Y := by
    rcases Nat.lt_or_gt_of_ne hne with hlt | hgt
    · rw [Nat.min_eq_left (Nat.le_of_lt hlt), Nat.max_eq_right (Nat.le_of_lt hlt)]; exact hlt
    · rw [Nat.min_eq_right (Nat.le_of_lt hgt), Nat.max_eq_left (Nat.le_of_lt hgt)]; exact hgt
  have hdiff_pos : 0 < max X Y - min X Y := by omega
  have hdiff_lt_N : max X Y - min X Y < N := by omega
  have hdiff_lt_pow :
      ofBits (absDiffBits w (toBits w X) (toBits w Y)).val < 2 ^ w := by
    rw [hdiff_val]; exact Nat.lt_trans hdiff_lt_N hN_lt
  obtain ⟨_, hgcd_val, hgcd_ops⟩ := gcdBits_spec w
    (absDiffBits w (toBits w X) (toBits w Y)).val (toBits w N)
    hdiff_lt_pow (by rw [hvN]; exact hN_lt)
  rw [hdiff_val, hvN] at hgcd_val
  have hsq_hi_lo : (max X Y * max X Y) % N = (min X Y * min X Y) % N := by
    rcases Nat.lt_or_gt_of_ne hne with hlt | hgt
    · rw [Nat.max_eq_right (Nat.le_of_lt hlt), Nat.min_eq_left (Nat.le_of_lt hlt)]
      exact hsq.symm
    · rw [Nat.max_eq_left (Nat.le_of_lt hgt), Nat.min_eq_right (Nat.le_of_lt hgt)]
      exact hsq
  have hlo_sq_le : min X Y * min X Y ≤ max X Y * max X Y :=
    Nat.mul_le_mul (Nat.le_of_lt hlo_lt_hi) (Nat.le_of_lt hlo_lt_hi)
  have hdvd_diff_sq : N ∣ max X Y * max X Y - min X Y * min X Y := by
    have hd1 := Nat.div_add_mod (max X Y * max X Y) N
    have hd2 := Nat.div_add_mod (min X Y * min X Y) N
    rw [hsq_hi_lo] at hd1
    have hq_le : (min X Y * min X Y) / N ≤ (max X Y * max X Y) / N :=
      Nat.div_le_div_right hlo_sq_le
    refine ⟨(max X Y * max X Y) / N - (min X Y * min X Y) / N, ?_⟩
    rw [Nat.mul_sub_left_distrib]
    omega
  have hfac_id :
      (max X Y - min X Y) * (max X Y + min X Y) = max X Y * max X Y - min X Y * min X Y := by
    have hle : min X Y ≤ max X Y := Nat.le_of_lt hlo_lt_hi
    zify [hle, hlo_sq_le]
    ring
  rw [← hfac_id] at hdvd_diff_sq
  have hd_dvd_N : Nat.gcd (max X Y - min X Y) N ∣ N := Nat.gcd_dvd_right _ N
  have hd_dvd_diff : Nat.gcd (max X Y - min X Y) N ∣ (max X Y - min X Y) := Nat.gcd_dvd_left _ N
  have hd_le_diff : Nat.gcd (max X Y - min X Y) N ≤ max X Y - min X Y :=
    Nat.le_of_dvd hdiff_pos hd_dvd_diff
  have hd_lt_N : Nat.gcd (max X Y - min X Y) N < N := Nat.lt_of_le_of_lt hd_le_diff hdiff_lt_N
  have hd_ne_one : Nat.gcd (max X Y - min X Y) N ≠ 1 := by
    intro hd1
    have hcop : Nat.Coprime N (max X Y - min X Y) := by
      unfold Nat.Coprime; rw [Nat.gcd_comm]; exact hd1
    rw [Nat.mul_comm] at hdvd_diff_sq
    have hdvd_sum : N ∣ (max X Y + min X Y) := hcop.dvd_of_dvd_mul_right hdvd_diff_sq
    have hsum_eq : max X Y + min X Y = X + Y := by omega
    rw [hsum_eq] at hdvd_sum
    rcases hdvd_sum with ⟨k, hk⟩
    have hk_pos : 0 < k := by
      rcases Nat.eq_zero_or_pos k with rfl | hpos
      · simp at hk; omega
      · exact hpos
    have hk1 : k = 1 := by
      by_contra hne1
      have : N * 2 ≤ N * k := Nat.mul_le_mul_left N (by omega)
      omega
    rw [hk1, Nat.mul_one] at hk
    exact hsum hk
  have hd_gt_one : 1 < Nat.gcd (max X Y - min X Y) N := by
    have hd_pos : 0 < Nat.gcd (max X Y - min X Y) N := Nat.pos_of_dvd_of_pos hd_dvd_N (by omega)
    omega
  have hval_eq :
      ofBits (extractFactorW w (toBits w N) (toBits w X) (toBits w Y)).val =
      Nat.gcd (max X Y - min X Y) N := by
    simp only [extractFactorW, Costed.monad_bind_val]
    exact hgcd_val
  have hops_bound :
      (extractFactorW w (toBits w N) (toBits w X) (toBits w Y)).ops ≤
      5 * w + (2 * w + 2) * (3 * (w + 1) * w + 3 * w) := by
    simp only [extractFactorW, Costed.monad_bind_ops]
    omega
  dsimp only
  rw [hval_eq]
  exact ⟨hd_gt_one, hd_lt_N, hd_dvd_N, hops_bound⟩

/-- Polynomials over `ℤ` represented as little-endian coefficient lists `c_0 + c_1 y + ⋯`. -/
abbrev ZPoly := List Int

def evalZPoly : ZPoly → Int → Int
  | [], _ => 0
  | c :: cs, x => c + x * evalZPoly cs x

def zPolyAdd : ZPoly → ZPoly → ZPoly
  | [], qs => qs
  | ps, [] => ps
  | p :: ps, q :: qs => (p + q) :: zPolyAdd ps qs

def zPolyScale (k : Int) : ZPoly → ZPoly
  | [] => []
  | p :: ps => (k * p) :: zPolyScale k ps

def zPolyMul : ZPoly → ZPoly → ZPoly
  | [], _ => []
  | p :: ps, qs => zPolyAdd (zPolyScale p qs) (0 :: zPolyMul ps qs)

theorem evalZPoly_add (P Q : ZPoly) (x : Int) :
    evalZPoly (zPolyAdd P Q) x = evalZPoly P x + evalZPoly Q x := by
  induction P generalizing Q with
  | nil => simp [zPolyAdd, evalZPoly]
  | cons p ps ih =>
    cases Q with
    | nil => simp [zPolyAdd, evalZPoly]
    | cons q qs => simp only [zPolyAdd, evalZPoly, ih qs]; ring

theorem evalZPoly_scale (k : Int) (P : ZPoly) (x : Int) :
    evalZPoly (zPolyScale k P) x = k * evalZPoly P x := by
  induction P with
  | nil => simp [zPolyScale, evalZPoly]
  | cons p ps ih => simp only [zPolyScale, evalZPoly, ih]; ring

theorem evalZPoly_mul (P Q : ZPoly) (x : Int) :
    evalZPoly (zPolyMul P Q) x = evalZPoly P x * evalZPoly Q x := by
  induction P with
  | nil => simp [zPolyMul, evalZPoly]
  | cons p ps ih =>
    simp only [zPolyMul, evalZPoly_add, evalZPoly_scale, evalZPoly, ih]
    ring

def ZPolyCongrMod (H A B : ZPoly) : Prop :=
  ∃ Q : ZPoly, ∀ x : Int, evalZPoly A x - evalZPoly B x = evalZPoly H x * evalZPoly Q x

structure GNFSPolyPair (N : Nat) where
  f0 : Int
  f1 : Int
  f2 : Int
  f3 : Int
  f4 : Int
  f5 : Int
  f6 : Int
  g0 : Int
  g1 : Int
  m  : Int
  hf6_pos  : 0 < f6
  hg1_root : (N : Int) ∣ (g1 * m - g0)
  hf_root  : (N : Int) ∣ evalZPoly [f0, f1, f2, f3, f4, f5, f6] m

def evalG (P : GNFSPolyPair N) (a b : Int) : Int :=
  P.g1 * a - P.g0 * b

def evalF (P : GNFSPolyPair N) (a b : Int) : Int :=
  P.f0 * b ^ 6 + P.f1 * a * b ^ 5 + P.f2 * a ^ 2 * b ^ 4 +
  P.f3 * a ^ 3 * b ^ 3 + P.f4 * a ^ 4 * b ^ 2 + P.f5 * a ^ 5 * b + P.f6 * a ^ 6

def monicHatPoly (P : GNFSPolyPair N) : ZPoly :=
  [P.f0 * P.f6 ^ 5, P.f1 * P.f6 ^ 4, P.f2 * P.f6 ^ 3,
   P.f3 * P.f6 ^ 2, P.f4 * P.f6, P.f5, 1]

def monicHatDeriv (P : GNFSPolyPair N) : ZPoly :=
  [P.f1 * P.f6 ^ 4, 2 * P.f2 * P.f6 ^ 3, 3 * P.f3 * P.f6 ^ 2,
   4 * P.f4 * P.f6, 5 * P.f5, 6]

def algLinearPoly (P : GNFSPolyPair N) (a b : Int) : ZPoly :=
  [P.f6 * a, -b]

def prodAlgPolys (P : GNFSPolyPair N) : List (Int × Int) → ZPoly
  | [] => [1]
  | (a, b) :: rest => zPolyMul (algLinearPoly P a b) (prodAlgPolys P rest)

def prodRatVals (P : GNFSPolyPair N) : List (Int × Int) → Int
  | [] => 1
  | (a, b) :: rest => evalG P a b * prodRatVals P rest

theorem eval_monicHatPoly_root (P : GNFSPolyPair N) :
    (N : Int) ∣ evalZPoly (monicHatPoly P) (P.f6 * P.m) := by
  rcases P.hf_root with ⟨k, hk⟩
  refine ⟨P.f6 ^ 5 * k, ?_⟩
  simp only [monicHatPoly, evalZPoly] at hk ⊢
  linear_combination P.f6 ^ 5 * hk

theorem eval_algLinearPoly_mod_N (P : GNFSPolyPair N) (a b : Int) :
    (N : Int) ∣ (P.g1 * evalZPoly (algLinearPoly P a b) (P.f6 * P.m) - P.f6 * evalG P a b) := by
  rcases P.hg1_root with ⟨k, hk⟩
  refine ⟨-(b * P.f6 * k), ?_⟩
  simp only [algLinearPoly, evalZPoly, evalG]
  linear_combination -(b * P.f6) * hk

private theorem int_dvd_mul_diff {m x y u v : Int} (hxy : m ∣ (x - y)) (huv : m ∣ (u - v)) :
    m ∣ (x * u - y * v) := by
  rcases hxy with ⟨k1, hk1⟩
  rcases huv with ⟨k2, hk2⟩
  refine ⟨k1 * u + y * k2, ?_⟩
  linear_combination u * hk1 + y * hk2

theorem eval_prodAlgPolys_mod_N (P : GNFSPolyPair N) (rels : List (Int × Int)) :
    (N : Int) ∣
      (P.g1 ^ rels.length * evalZPoly (prodAlgPolys P rels) (P.f6 * P.m) -
       P.f6 ^ rels.length * prodRatVals P rels) := by
  induction rels with
  | nil => simp [prodAlgPolys, prodRatVals, evalZPoly]
  | cons ab rest ih =>
    rcases ab with ⟨a, b⟩
    simp only [List.length_cons, pow_succ, prodAlgPolys, prodRatVals, evalZPoly_mul]
    have hcomb := int_dvd_mul_diff (eval_algLinearPoly_mod_N P a b) ih
    convert hcomb using 1
    ring

theorem gnfs_square_congruence (P : GNFSPolyPair N) (rels : List (Int × Int))
    (h : Nat) (hlen : rels.length = 2 * h)
    (U : Int) (Gamma : ZPoly)
    (hrat_sq : prodRatVals P rels = U * U)
    (halg_sq : ZPolyCongrMod (monicHatPoly P)
      (zPolyMul (zPolyMul (monicHatDeriv P) (monicHatDeriv P)) (prodAlgPolys P rels))
      (zPolyMul Gamma Gamma)) :
    let X := P.g1 ^ h * evalZPoly Gamma (P.f6 * P.m)
    let Y := evalZPoly (monicHatDeriv P) (P.f6 * P.m) * P.f6 ^ h * U
    (N : Int) ∣ (X * X - Y * Y) := by
  rcases halg_sq with ⟨Q, hQ⟩
  have hQ_at := hQ (P.f6 * P.m)
  simp only [evalZPoly_mul] at hQ_at
  rcases eval_monicHatPoly_root P with ⟨kH, hkH⟩
  have hdvd_hom := eval_prodAlgPolys_mod_N P rels
  rw [hlen, hrat_sq, Nat.two_mul, pow_add, pow_add] at hdvd_hom
  rcases hdvd_hom with ⟨kR, hkR⟩
  let D := evalZPoly (monicHatDeriv P) (P.f6 * P.m)
  refine ⟨D * D * kR - P.g1 ^ h * P.g1 ^ h * (kH * evalZPoly Q (P.f6 * P.m)), ?_⟩
  dsimp only
  linear_combination D * D * hkR - P.g1 ^ h * P.g1 ^ h * hQ_at -
    P.g1 ^ h * P.g1 ^ h * evalZPoly Q (P.f6 * P.m) * hkH

theorem nat_sq_mod_eq_of_int_congr {N X Y : Nat} {X_int Y_int : Int}
    (hN_pos : 0 < N)
    (hsq_int : (N : Int) ∣ (X_int * X_int - Y_int * Y_int))
    (hX_congr : (N : Int) ∣ (X_int - (X : Int)))
    (hY_congr : (N : Int) ∣ (Y_int - (Y : Int))) :
    (X * X) % N = (Y * Y) % N := by
  have hx2 := int_dvd_mul_diff hX_congr hX_congr
  have hy2 := int_dvd_mul_diff hY_congr hY_congr
  rcases hsq_int with ⟨ks, hks⟩
  rcases hx2 with ⟨kx, hkx⟩
  rcases hy2 with ⟨ky, hky⟩
  have hnat_diff : (N : Int) ∣ ((X * X : Nat) : Int) - ((Y * Y : Nat) : Int) := by
    refine ⟨ks - kx + ky, ?_⟩
    push_cast
    linear_combination hks - hkx + hky
  rcases hnat_diff with ⟨k, hk⟩
  have hd1 := Nat.div_add_mod (X * X) N
  have hd2 := Nat.div_add_mod (Y * Y) N
  have hr1 : (X * X) % N < N := Nat.mod_lt _ hN_pos
  have hr2 : (Y * Y) % N < N := Nat.mod_lt _ hN_pos
  have hmod_dvd : (N : Int) ∣ (((X * X) % N : Nat) : Int) - (((Y * Y) % N : Nat) : Int) := by
    refine ⟨k - ((X * X) / N : Int) + ((Y * Y) / N : Int), ?_⟩
    have hi1 : ((X * X : Nat) : Int) = (N : Int) * ((X * X) / N : Int) + (((X * X) % N : Nat) : Int) := by
      exact_mod_cast hd1.symm
    have hi2 : ((Y * Y : Nat) : Int) = (N : Int) * ((Y * Y) / N : Int) + (((Y * Y) % N : Nat) : Int) := by
      exact_mod_cast hd2.symm
    linear_combination hk - hi1 + hi2
  rcases hmod_dvd with ⟨m, hm⟩
  have hm0 : m = 0 := by
    by_contra hne0
    rcases lt_or_gt_of_ne hne0 with hneg | hpos
    · have : (N : Int) * m ≤ (N : Int) * (-1) :=
        Int.mul_le_mul_of_nonneg_left (by omega) (by omega)
      omega
    · have : (N : Int) * 1 ≤ (N : Int) * m :=
        Int.mul_le_mul_of_nonneg_left (by omega) (by omega)
      omega
  rw [hm0, Int.mul_zero] at hm
  omega

/-- Also `±X` sign-invariance: if `X` splits `N`, then `(N - X) % N` ALSO splits `N`! -/
theorem neg_mod_preserves_nontrivial_sq {N X Y : Nat}
    (hN_gt : 1 < N) (hX_pos : 0 < X) (hX_lt : X < N) (_hY_lt : Y < N)
    (hsq : (X * X) % N = (Y * Y) % N) (hne : X ≠ Y) (hsum : X + Y ≠ N) :
    let X' := N - X
    X' < N ∧ (X' * X') % N = (Y * Y) % N ∧ X' ≠ Y ∧ X' + Y ≠ N := by
  dsimp only
  have hlt' : N - X < N := by omega
  have hne' : N - X ≠ Y := by omega
  have hsum' : N - X + Y ≠ N := by omega
  have hsq' : ((N - X) * (N - X)) % N = (Y * Y) % N := by
    apply nat_sq_mod_eq_of_int_congr (by omega) (X_int := -(X : Int)) (Y_int := (Y : Int))
    · have hd1 := Nat.div_add_mod (X * X) N
      have hd2 := Nat.div_add_mod (Y * Y) N
      rw [hsq] at hd1
      refine ⟨((X * X) / N : Int) - ((Y * Y) / N : Int), ?_⟩
      have hi1 : ((X * X : Nat) : Int) = (N : Int) * ((X * X) / N : Int) + (((Y * Y) % N : Nat) : Int) := by
        exact_mod_cast hd1.symm
      have hi2 : ((Y * Y : Nat) : Int) = (N : Int) * ((Y * Y) / N : Int) + (((Y * Y) % N : Nat) : Int) := by
        exact_mod_cast hd2.symm
      push_cast at hi1 hi2
      linear_combination hi1 - hi2
    · refine ⟨-1, ?_⟩
      have hle : X ≤ N := Nat.le_of_lt hX_lt
      zify [hle]; ring
    · exact ⟨0, by simp⟩
  exact ⟨hlt', hsq', hne', hsum'⟩

/-- Gate-level base-`m` degree-6 polynomial coefficient extractor returning ALL 7 coefficients
`(c0, c1, c2, c3, c4, c5, c6)` with zero discarded computations (`q6 = c6`). -/
def selectBaseMPolyFullW (w mw : Nat) (nBits mBits : Bits) :
    Costed (Bits × Bits × Bits × Bits × Bits × Bits × Bits) := do
  let (q1, c0) ← divModBits w mw nBits mBits
  let (q2, c1) ← divModBits w mw q1 mBits
  let (q3, c2) ← divModBits w mw q2 mBits
  let (q4, c3) ← divModBits w mw q3 mBits
  let (q5, c4) ← divModBits w mw q4 mBits
  let (c6, c5) ← divModBits w mw q5 mBits
  pure (c0, c1, c2, c3, c4, c5, c6)

theorem selectBaseMPolyFullW_spec (w mw N M : Nat)
    (hM_pos : 0 < M) (hM_lt : M < 2 ^ mw)
    (hN_lt : N < 2 ^ w) :
    let run := selectBaseMPolyFullW w mw (toBits w N) (toBits mw M)
    let (c0, c1, c2, c3, c4, c5, c6) := run.val
    ofBits c0 < M ∧ ofBits c1 < M ∧ ofBits c2 < M ∧
    ofBits c3 < M ∧ ofBits c4 < M ∧ ofBits c5 < M ∧
    ofBits c6 = N / M ^ 6 ∧
    ofBits c0 + M * (ofBits c1 + M * (ofBits c2 + M * (ofBits c3 +
      M * (ofBits c4 + M * (ofBits c5 + M * ofBits c6))))) = N ∧
    run.ops ≤ 18 * (mw + 1) * w := by
  have hvN : ofBits (toBits w N) = N := ofBits_toBits_eq hN_lt
  have hvM : ofBits (toBits mw M) = M := ofBits_toBits_eq hM_lt
  have divStep : ∀ (xBits : Bits), ofBits xBits < 2 ^ w →
      let c := divModBits w mw xBits (toBits mw M)
      ofBits c.val.1 < 2 ^ w ∧
      ofBits c.val.1 = ofBits xBits / M ∧
      ofBits c.val.2 < M ∧
      ofBits c.val.2 + M * ofBits c.val.1 = ofBits xBits ∧
      c.ops ≤ 3 * (mw + 1) * w := by
    intro xBits hx
    have hs := divModBits_spec w mw xBits (toBits mw M) hx (by rw [hvM]; exact hM_pos) (by rw [hvM]; exact hM_lt)
    dsimp only at hs
    rcases hs with ⟨_, _, hq, hr, hops⟩
    rw [hvM] at hq hr
    have hq_lt : ofBits (divModBits w mw xBits (toBits mw M)).val.1 < 2 ^ w := by
      have := Nat.div_le_self (ofBits xBits) M; omega
    have hr_lt : ofBits (divModBits w mw xBits (toBits mw M)).val.2 < M := by
      rw [hr]; exact Nat.mod_lt _ hM_pos
    have hsum : ofBits (divModBits w mw xBits (toBits mw M)).val.2 +
        M * ofBits (divModBits w mw xBits (toBits mw M)).val.1 = ofBits xBits := by
      rw [hq, hr, Nat.add_comm]; exact Nat.div_add_mod _ M
    exact ⟨hq_lt, hq, hr_lt, hsum, hops⟩
  let d1 := divModBits w mw (toBits w N) (toBits mw M)
  obtain ⟨hl1, hq1, hr1, hs1, ho1⟩ := divStep (toBits w N) (by rw [hvN]; exact hN_lt)
  let d2 := divModBits w mw d1.val.1 (toBits mw M)
  obtain ⟨hl2, hq2, hr2, hs2, ho2⟩ := divStep d1.val.1 hl1
  let d3 := divModBits w mw d2.val.1 (toBits mw M)
  obtain ⟨hl3, hq3, hr3, hs3, ho3⟩ := divStep d2.val.1 hl2
  let d4 := divModBits w mw d3.val.1 (toBits mw M)
  obtain ⟨hl4, hq4, hr4, hs4, ho4⟩ := divStep d3.val.1 hl3
  let d5 := divModBits w mw d4.val.1 (toBits mw M)
  obtain ⟨hl5, hq5, hr5, hs5, ho5⟩ := divStep d4.val.1 hl4
  let d6 := divModBits w mw d5.val.1 (toBits mw M)
  obtain ⟨_, hq6, hr6, hs6, ho6⟩ := divStep d5.val.1 hl5
  have hc6 : ofBits d6.val.1 = N / M ^ 6 := by
    rw [hq6, hq5, hq4, hq3, hq2, hq1, hvN,
        Nat.div_div_eq_div_mul, Nat.div_div_eq_div_mul, Nat.div_div_eq_div_mul,
        Nat.div_div_eq_div_mul, Nat.div_div_eq_div_mul]
    congr 1; ring
  have hsum_N :
      ofBits d1.val.2 + M * (ofBits d2.val.2 + M * (ofBits d3.val.2 + M * (ofBits d4.val.2 +
        M * (ofBits d5.val.2 + M * (ofBits d6.val.2 + M * ofBits d6.val.1))))) = N := by
    rw [hs6, hs5, hs4, hs3, hs2, hs1, hvN]
  refine ⟨hr1, hr2, hr3, hr4, hr5, hr6, hc6, hsum_N, ?_⟩
  change d1.ops + (d2.ops + (d3.ops + (d4.ops + (d5.ops + (d6.ops + 0))))) ≤ 18 * (mw + 1) * w
  unfold d6 d5 d4 d3 d2 d1 at *
  have h18 : 18 * (mw + 1) * w = 6 * (3 * (mw + 1) * w) := by ring
  omega

/-- Helper gate circuit: if `hi` is odd (`lsb = true`), replace `(hi, lo)` with `(hi - 1, lo + M)`
so `hi' * M + lo' = hi * M + lo` and `hi'` becomes **even** (`cw`-bit arithmetic). -/
def forceHiEvenStepCosted (cw : Nat) (mBits hi lo : Bits) : Costed (Bits × Bits) := do
  let isOdd := hi.headD false
  let (hiDec, _) ← subGeBits cw hi (toBits cw 1)
  let (loInc, _) ← addBits cw lo mBits
  let hi' ← muxBits isOdd hiDec (fitBits cw hi)
  let lo' ← muxBits isOdd loInc (fitBits cw lo)
  pure (hi', lo')

theorem forceHiEvenStepCosted_spec (cw M hiVal loVal : Nat)
    (hcw : 1 ≤ cw)
    (hM_even : M % 2 = 0)
    (hhi_eq : ofBits hi = hiVal) (hlo_eq : ofBits lo = loVal)
    (hM_eq : ofBits mBits = M)
    (hhi_lt : hiVal < 2 ^ cw) (hlo_M_lt : loVal + M < 2 ^ cw) :
    let run := forceHiEvenStepCosted cw mBits hi lo
    run.val.1.length = cw ∧ run.val.2.length = cw ∧
    ofBits run.val.1 % 2 = 0 ∧
    ofBits run.val.1 ≤ hiVal ∧
    ofBits run.val.2 ≤ loVal + M ∧
    ofBits run.val.2 + M * ofBits run.val.1 = loVal + M * hiVal ∧
    run.ops ≤ 5 * cw := by
  have h1_lt : 1 < 2 ^ cw := by
    have : 2 ^ 1 ≤ 2 ^ cw := Nat.pow_le_pow_right (by decide) hcw
    omega
  have hv1 : ofBits (toBits cw 1) = 1 := ofBits_toBits_eq h1_lt
  have hM_lt : M < 2 ^ cw := by omega
  have hlo_lt : loVal < 2 ^ cw := by omega
  have hlsb : hi.headD false = decide (hiVal % 2 = 1) := by
    cases hi with
    | nil => simp [ofBits] at hhi_eq; subst hhi_eq; rfl
    | cons b bs =>
      simp only [ofBits_cons] at hhi_eq
      subst hhi_eq
      cases b <;> simp [List.headD]
  have hsub := ofBits_subGeBits cw hi (toBits cw 1)
  dsimp only at hsub
  rw [hhi_eq, hv1, Nat.mod_eq_of_lt hhi_lt, Nat.mod_eq_of_lt h1_lt] at hsub
  have hadd := ofBits_addBits cw lo mBits
  dsimp only at hadd
  rw [hlo_eq, hM_eq, Nat.mod_eq_of_lt hlo_lt, Nat.mod_eq_of_lt hM_lt] at hadd
  have hcout0 : (addBits cw lo mBits).val.2 = false := by
    cases hc : (addBits cw lo mBits).val.2 with
    | false => rfl
    | true => rw [hc] at hadd; simp at hadd; omega
  rw [hcout0] at hadd
  simp only [Bool.toNat_false, Nat.zero_mul, Nat.add_zero] at hadd
  have hl_hiDec : (subGeBits cw hi (toBits cw 1)).val.1.length = cw := length_subGeBits _ _ _
  have hl_loInc : (addBits cw lo mBits).val.1.length = cw := length_addBits _ _ _
  have hl_fhi : (fitBits cw hi).length = cw := length_fitBits _ _
  have hl_flo : (fitBits cw lo).length = cw := length_fitBits _ _
  have hv_fhi : ofBits (fitBits cw hi) = hiVal := by
    rw [ofBits_fitBits, hhi_eq, Nat.mod_eq_of_lt hhi_lt]
  have hv_flo : ofBits (fitBits cw lo) = loVal := by
    rw [ofBits_fitBits, hlo_eq, Nat.mod_eq_of_lt hlo_lt]
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_, ?_⟩
  · simp only [forceHiEvenStepCosted, Costed.monad_bind_val, Costed.monad_pure_val]
    rw [muxBits_val_eq _ _ _ (hl_hiDec.trans hl_fhi.symm)]
    cases hi.headD false <;> simp [hl_hiDec, hl_fhi]
  · simp only [forceHiEvenStepCosted, Costed.monad_bind_val, Costed.monad_pure_val]
    rw [muxBits_val_eq _ _ _ (hl_loInc.trans hl_flo.symm)]
    cases hi.headD false <;> simp [hl_loInc, hl_flo]
  · simp only [forceHiEvenStepCosted, Costed.monad_bind_val, Costed.monad_pure_val]
    rw [muxBits_val_eq _ _ _ (hl_hiDec.trans hl_fhi.symm), hlsb]
    by_cases hodd : hiVal % 2 = 1
    · simp only [hodd, decide_true, ↓reduceIte]
      rw [hsub.2 (by omega)]; omega
    · simp only [hodd, decide_false, Bool.false_eq_true, ↓reduceIte, hv_fhi]; omega
  · simp only [forceHiEvenStepCosted, Costed.monad_bind_val, Costed.monad_pure_val]
    rw [muxBits_val_eq _ _ _ (hl_hiDec.trans hl_fhi.symm), hlsb]
    by_cases hodd : hiVal % 2 = 1
    · simp only [hodd, decide_true, ↓reduceIte]; rw [hsub.2 (by omega)]; omega
    · simp [hodd, hv_fhi]
  · simp only [forceHiEvenStepCosted, Costed.monad_bind_val, Costed.monad_pure_val]
    rw [muxBits_val_eq _ _ _ (hl_loInc.trans hl_flo.symm), hlsb]
    by_cases hodd : hiVal % 2 = 1
    · simp [hodd, hadd]
    · simp [hodd, hv_flo]
  · simp only [forceHiEvenStepCosted, Costed.monad_bind_val, Costed.monad_pure_val]
    rw [muxBits_val_eq _ _ _ (hl_hiDec.trans hl_fhi.symm),
        muxBits_val_eq _ _ _ (hl_loInc.trans hl_flo.symm), hlsb]
    by_cases hodd : hiVal % 2 = 1
    · simp only [hodd, decide_true, ↓reduceIte, hadd, hsub.2 (by omega)]
      have hge1 : 1 ≤ hiVal := by omega
      zify [hge1]; ring
    · simp [hodd, hv_fhi, hv_flo]
  · simp only [forceHiEvenStepCosted, Costed.monad_bind_ops, Costed.monad_pure_ops,
      ops_subGeBits, ops_addBits]
    rw [ops_muxBits _ _ _ (hl_hiDec.trans hl_fhi.symm),
        ops_muxBits _ _ _ (hl_loInc.trans hl_flo.symm), hl_hiDec, hl_loInc]
    omega

/-- Gate-level parity-adjusted base-`2^292` polynomial selector (`selectIrredPolyCosted`):
For any odd RSA-2048 modulus `N ∈ [2^2047, 2^2048)`, computes `(f0, f1, f2, f3, f4, f5, f6)` with:
- `∑_{i=0}^6 f_i (2^292)^i = N` identically,
- `(f6, f5, f4, f3, f2, f1, f0) ≡ (1, 1, 0, 0, 0, 0, 1) (mod 2)` (`f̂(y) ≡ y^6 + y^5 + 1 mod 2`),
- hence `f̂(y)` is **unconditionally irreducible over `ℚ`**! -/
def rsaEvenBaseM : Nat := 2 ^ 292

def selectIrredPolyCostedW (w mw cw : Nat) (nBits mBits mCw m2Cw oneCw twoCw : Bits) :
    Costed (Bits × Bits × Bits × Bits × Bits × Bits × Bits) := do
  let (c0, c1, c2, c3, c4, c5, c6) ← selectBaseMPolyFullW w mw nBits mBits
  let (d6, _) ← subGeBits cw c6 twoCw
  let (d5, _) ← addBits cw c5 m2Cw
  let d6Even ← notGate (d6.headD false)
  let (d6Dec, _) ← subGeBits cw d6 oneCw
  let (d5Inc, _) ← addBits cw d5 mCw
  let f6 ← muxBits d6Even d6Dec (fitBits cw d6)
  let e5 ← muxBits d6Even d5Inc (fitBits cw d5)
  let e5Even ← notGate (e5.headD false)
  let (e5Dec, _) ← subGeBits cw e5 oneCw
  let (c4Inc, _) ← addBits cw c4 mCw
  let f5 ← muxBits e5Even e5Dec (fitBits cw e5)
  let e4 ← muxBits e5Even c4Inc (fitBits cw c4)
  let (f4, e3) ← forceHiEvenStepCosted cw mCw e4 c3
  let (f3, e2) ← forceHiEvenStepCosted cw mCw e3 c2
  let (f2, e1) ← forceHiEvenStepCosted cw mCw e2 c1
  let (f1, f0) ← forceHiEvenStepCosted cw mCw e1 c0
  pure (f0, f1, f2, f3, f4, f5, f6)

def selectIrredPolyCosted (nBits : Bits) :
    Costed (Bits × Bits × Bits × Bits × Bits × Bits × Bits) :=
  selectIrredPolyCostedW 2048 293 300 nBits
    (toBits 293 (2 ^ 292)) (toBits 300 (2 ^ 292))
    (toBits 300 (2 ^ 293)) (toBits 300 1) (toBits 300 2)

theorem selectIrredPolyCostedW_spec {w mw cw bM bM2 b6 bLo bHi maxOps N : Nat}
    {nBits mMw mCw m2Cw oneCw twoCw : Bits}
    (hbM2 : bM + 1 = bM2)
    (hb6 : 6 * bM = b6) (hlo : 3 + b6 ≤ bLo) (hhi : bHi + b6 = w)
    (hbm_pos : 1 ≤ bM) (hbm_mw : bM < mw) (hbm_hi : 2 + bM < bHi) (hhi_cw : bHi < cw)
    (hcost : 18 * (mw + 1) * w + 33 * cw + 2 ≤ maxOps)
    (hN_lo : 2 ^ bLo ≤ N) (hN_hi : N < 2 ^ w) (hN_odd : N % 2 = 1)
    (hnBits : nBits = toBits w N)
    (hmMw : mMw = toBits mw (2 ^ bM))
    (hmCw : mCw = toBits cw (2 ^ bM))
    (hm2Cw : m2Cw = toBits cw (2 ^ bM2))
    (honeCw : oneCw = toBits cw 1)
    (htwoCw : twoCw = toBits cw 2) :
    (selectIrredPolyCostedW w mw cw nBits mMw mCw m2Cw oneCw twoCw).ops ≤ maxOps ∧
    ∃ f0 f1 f2 f3 f4 f5 f6 : Bits,
      (selectIrredPolyCostedW w mw cw nBits mMw mCw m2Cw oneCw twoCw).val =
        (f0, f1, f2, f3, f4, f5, f6) ∧
      0 < ofBits f6 ∧
      ofBits f0 < 2 ^ bHi ∧ ofBits f1 < 2 ^ bHi ∧ ofBits f2 < 2 ^ bHi ∧
      ofBits f3 < 2 ^ bHi ∧ ofBits f4 < 2 ^ bHi ∧ ofBits f5 < 2 ^ bHi ∧
      ofBits f6 < 2 ^ bHi ∧
      ofBits f0 % 2 = 1 ∧ ofBits f1 % 2 = 0 ∧ ofBits f2 % 2 = 0 ∧
      ofBits f3 % 2 = 0 ∧ ofBits f4 % 2 = 0 ∧ ofBits f5 % 2 = 1 ∧
      ofBits f6 % 2 = 1 ∧
      ofBits f0 + 2 ^ bM * (ofBits f1 + 2 ^ bM * (ofBits f2 + 2 ^ bM * (ofBits f3 +
        2 ^ bM * (ofBits f4 + 2 ^ bM * (ofBits f5 + 2 ^ bM * ofBits f6))))) = N := by
  subst hnBits hmMw hmCw hm2Cw honeCw htwoCw
  let M := 2 ^ bM
  have hM2_eq : 2 ^ bM2 = 2 * M := by
    rw [← hbM2, pow_succ']
  have hM_pos : 0 < M := Nat.pow_pos (by decide)
  have hM_lt_mw : M < 2 ^ mw := Nat.pow_lt_pow_right (by decide) hbm_mw
  have hM6_eq : M ^ 6 = 2 ^ b6 := by
    unfold M; rw [← pow_mul, Nat.mul_comm, hb6]
  have hbase := selectBaseMPolyFullW_spec w mw N M hM_pos hM_lt_mw hN_hi
  let sel := selectBaseMPolyFullW w mw (toBits w N) (toBits mw M)
  rcases hsel : sel.val with ⟨c0, c1, c2, c3, c4, c5, c6⟩
  have hbase' :
      ofBits c0 < M ∧ ofBits c1 < M ∧ ofBits c2 < M ∧
      ofBits c3 < M ∧ ofBits c4 < M ∧ ofBits c5 < M ∧
      ofBits c6 = N / M ^ 6 ∧
      ofBits c0 + M * (ofBits c1 + M * (ofBits c2 + M * (ofBits c3 +
        M * (ofBits c4 + M * (ofBits c5 + M * ofBits c6))))) = N ∧
      sel.ops ≤ 18 * (mw + 1) * w := by
    change (let (c0', c1', c2', c3', c4', c5', c6') := sel.val
      ofBits c0' < M ∧ ofBits c1' < M ∧ ofBits c2' < M ∧
      ofBits c3' < M ∧ ofBits c4' < M ∧ ofBits c5' < M ∧
      ofBits c6' = N / M ^ 6 ∧
      ofBits c0' + M * (ofBits c1' + M * (ofBits c2' + M * (ofBits c3' +
        M * (ofBits c4' + M * (ofBits c5' + M * ofBits c6'))))) = N ∧
      sel.ops ≤ 18 * (mw + 1) * w) at hbase
    rw [hsel] at hbase
    exact hbase
  rcases hbase' with ⟨hc0, hc1, hc2, hc3, hc4, hc5, hc6_div, hsum0, hops_sel⟩
  have hc6_lo : 8 ≤ ofBits c6 := by
    rw [hc6_div, hM6_eq]
    have h8 : 8 * 2 ^ b6 ≤ 2 ^ bLo := by
      have : 8 * 2 ^ b6 = 2 ^ (3 + b6) := by
        calc 8 * 2 ^ b6 = 2 ^ 3 * 2 ^ b6 := rfl
          _ = 2 ^ (3 + b6) := (pow_add 2 3 b6).symm
      rw [this]; exact Nat.pow_le_pow_right (by decide) hlo
    exact (Nat.le_div_iff_mul_le (Nat.pow_pos (by decide))).mpr (by linarith)
  have hc6_hi : ofBits c6 < 2 ^ bHi := by
    rw [hc6_div, hM6_eq]
    have hsplit : 2 ^ w = 2 ^ bHi * 2 ^ b6 := by
      rw [← pow_add, hhi]
    exact Nat.div_lt_of_lt_mul (by linarith)
  have hM_even : M % 2 = 0 := by
    have hbM_succ : bM = 1 + (bM - 1) := by omega
    unfold M; rw [hbM_succ, pow_add, pow_one]; simp
  have hbi_lt_cw : 2 ^ bHi < 2 ^ cw := Nat.pow_lt_pow_right (by decide) hhi_cw
  have h4M_lt_bHi : 4 * M < 2 ^ bHi := by
    have : 4 * M = 2 ^ (2 + bM) := by
      calc 4 * M = 2 ^ 2 * 2 ^ bM := rfl
        _ = 2 ^ (2 + bM) := (pow_add 2 2 bM).symm
    rw [this]; exact Nat.pow_lt_pow_right (by decide) hbm_hi
  have h4M_lt_cw : 4 * M < 2 ^ cw := by omega
  have hvm_cw : ofBits (toBits cw M) = M := ofBits_toBits_eq (by omega)
  have hvm2_cw : ofBits (toBits cw (2 ^ bM2)) = 2 * M := by
    rw [hM2_eq]; exact ofBits_toBits_eq (by omega)
  have h2_lt_cw : 2 < 2 ^ cw := by
    calc 2 = 2 ^ 1 := rfl
      _ < 2 ^ cw := Nat.pow_lt_pow_right (by decide) (by omega)
  have h1_lt_cw : 1 < 2 ^ cw := by omega
  have hv1_cw : ofBits (toBits cw 1) = 1 := ofBits_toBits_eq h1_lt_cw
  have hv2_cw : ofBits (toBits cw 2) = 2 := ofBits_toBits_eq h2_lt_cw
  have hsd6 := ofBits_subGeBits cw c6 (toBits cw 2)
  dsimp only at hsd6
  rw [hv2_cw, Nat.mod_eq_of_lt (by omega : ofBits c6 < 2 ^ cw),
      Nat.mod_eq_of_lt h2_lt_cw] at hsd6
  have hvd6 : ofBits (subGeBits cw c6 (toBits cw 2)).val.1 = ofBits c6 - 2 := hsd6.2 (by omega)
  have had5 := ofBits_addBits cw c5 (toBits cw (2 ^ bM2))
  dsimp only at had5
  rw [hvm2_cw, Nat.mod_eq_of_lt (by omega : ofBits c5 < 2 ^ cw),
      Nat.mod_eq_of_lt (by omega : 2 * M < 2 ^ cw)] at had5
  have hcd5 : (addBits cw c5 (toBits cw (2 ^ bM2))).val.2 = false := by
    cases hc : (addBits cw c5 (toBits cw (2 ^ bM2))).val.2 with
    | false => rfl
    | true => rw [hc] at had5; simp only [Bool.toNat_true, Nat.one_mul] at had5; omega
  rw [hcd5] at had5; simp only [Bool.toNat_false, Nat.zero_mul, Nat.add_zero] at had5
  let d6 := (subGeBits cw c6 (toBits cw 2)).val.1
  let d5 := (addBits cw c5 (toBits cw (2 ^ bM2))).val.1
  have hlsb_bits : ∀ (bs : Bits), bs.headD false = decide (ofBits bs % 2 = 1) := by
    intro bs
    cases bs with
    | nil => rfl
    | cons b rest => cases b <;> simp [List.headD, ofBits_cons]
  have hsd6_1 := ofBits_subGeBits cw d6 (toBits cw 1)
  dsimp only at hsd6_1
  rw [hvd6, hv1_cw, Nat.mod_eq_of_lt (by omega : ofBits c6 - 2 < 2 ^ cw),
      Nat.mod_eq_of_lt h1_lt_cw] at hsd6_1
  have had5_1 := ofBits_addBits cw d5 (toBits cw M)
  dsimp only at had5_1
  rw [had5, hvm_cw, Nat.mod_eq_of_lt (by omega : ofBits c5 + 2 * M < 2 ^ cw),
      Nat.mod_eq_of_lt (by omega : M < 2 ^ cw)] at had5_1
  have hcd5_1 : (addBits cw d5 (toBits cw M)).val.2 = false := by
    cases hc : (addBits cw d5 (toBits cw M)).val.2 with
    | false => rfl
    | true => rw [hc] at had5_1; simp only [Bool.toNat_true, Nat.one_mul] at had5_1; omega
  rw [hcd5_1] at had5_1; simp only [Bool.toNat_false, Nat.zero_mul, Nat.add_zero] at had5_1
  let d6Even := !(d6.headD false)
  let f6 := (muxBits d6Even (subGeBits cw d6 (toBits cw 1)).val.1 (fitBits cw d6)).val
  let e5 := (muxBits d6Even (addBits cw d5 (toBits cw M)).val.1 (fitBits cw d5)).val
  have hf6_e5 :
      0 < ofBits f6 ∧ ofBits f6 < 2 ^ bHi ∧ ofBits f6 % 2 = 1 ∧
      2 * M ≤ ofBits e5 ∧ ofBits e5 < 4 * M ∧
      ofBits e5 + M * ofBits f6 = ofBits c5 + M * ofBits c6 := by
    have hl1 : (subGeBits cw d6 (toBits cw 1)).val.1.length = (fitBits cw d6).length := by
      simp [length_subGeBits]
    have hl2 : (addBits cw d5 (toBits cw M)).val.1.length = (fitBits cw d5).length := by
      simp [length_addBits]
    have hv_fd6 : ofBits (fitBits cw d6) = ofBits c6 - 2 := by
      rw [ofBits_fitBits, hvd6, Nat.mod_eq_of_lt (by omega)]
    have hv_fd5 : ofBits (fitBits cw d5) = ofBits c5 + 2 * M := by
      rw [ofBits_fitBits, had5, Nat.mod_eq_of_lt (by omega)]
    unfold f6 e5 d6Even
    rw [muxBits_val_eq _ _ _ hl1, muxBits_val_eq _ _ _ hl2, hlsb_bits d6, hvd6]
    by_cases hodd : (ofBits c6 - 2) % 2 = 1
    · simp only [hodd, decide_true, Bool.not_true, Bool.false_eq_true, ↓reduceIte, hv_fd6, hv_fd5]
      refine ⟨by omega, by omega, trivial, by omega, by omega, ?_⟩
      have hge2 : 2 ≤ ofBits c6 := by omega
      zify [hge2]; ring
    · simp only [hodd, decide_false, Bool.not_false, ↓reduceIte, hsd6_1.2 (by omega), had5_1]
      refine ⟨by omega, by omega, by omega, by omega, by omega, ?_⟩
      have hge3 : 3 ≤ ofBits c6 := by omega
      have hsub3 : ofBits c6 - 2 - 1 = ofBits c6 - 3 := by omega
      rw [hsub3]; zify [hge3]; ring
  rcases hf6_e5 with ⟨hf6_pos, hf6_lt, hf6_odd, he5_lo, he5_hi, hsum_56⟩
  have hse5_1 := ofBits_subGeBits cw e5 (toBits cw 1)
  dsimp only at hse5_1
  rw [hv1_cw, Nat.mod_eq_of_lt (by omega : ofBits e5 < 2 ^ cw),
      Nat.mod_eq_of_lt h1_lt_cw] at hse5_1
  have hac4_1 := ofBits_addBits cw c4 (toBits cw M)
  dsimp only at hac4_1
  rw [hvm_cw, Nat.mod_eq_of_lt (by omega : ofBits c4 < 2 ^ cw),
      Nat.mod_eq_of_lt (by omega : M < 2 ^ cw)] at hac4_1
  have hcc4_1 : (addBits cw c4 (toBits cw M)).val.2 = false := by
    cases hc : (addBits cw c4 (toBits cw M)).val.2 with
    | false => rfl
    | true => rw [hc] at hac4_1; simp only [Bool.toNat_true, Nat.one_mul] at hac4_1; omega
  rw [hcc4_1] at hac4_1; simp only [Bool.toNat_false, Nat.zero_mul, Nat.add_zero] at hac4_1
  let e5Even := !(e5.headD false)
  let f5 := (muxBits e5Even (subGeBits cw e5 (toBits cw 1)).val.1 (fitBits cw e5)).val
  let e4 := (muxBits e5Even (addBits cw c4 (toBits cw M)).val.1 (fitBits cw c4)).val
  have hf5_e4 :
      ofBits f5 < 2 ^ bHi ∧ ofBits f5 % 2 = 1 ∧
      ofBits e4 < 2 * M ∧
      ofBits e4 + M * ofBits f5 = ofBits c4 + M * ofBits e5 := by
    have hl1 : (subGeBits cw e5 (toBits cw 1)).val.1.length = (fitBits cw e5).length := by
      simp [length_subGeBits]
    have hl2 : (addBits cw c4 (toBits cw M)).val.1.length = (fitBits cw c4).length := by
      simp [length_addBits]
    have hv_fe5 : ofBits (fitBits cw e5) = ofBits e5 := by
      rw [ofBits_fitBits, Nat.mod_eq_of_lt (by omega)]
    have hv_fc4 : ofBits (fitBits cw c4) = ofBits c4 := by
      rw [ofBits_fitBits, Nat.mod_eq_of_lt (by omega)]
    unfold f5 e4 e5Even
    rw [muxBits_val_eq _ _ _ hl1, muxBits_val_eq _ _ _ hl2, hlsb_bits e5]
    by_cases hodd : ofBits e5 % 2 = 1
    · simp only [hodd, decide_true, Bool.not_true, Bool.false_eq_true, ↓reduceIte, hv_fe5, hv_fc4]
      exact ⟨by omega, trivial, by omega, trivial⟩
    · simp only [hodd, decide_false, Bool.not_false, ↓reduceIte, hse5_1.2 (by omega), hac4_1]
      refine ⟨by omega, by omega, by omega, ?_⟩
      have hge1 : 1 ≤ ofBits e5 := by omega
      zify [hge1]; ring
  rcases hf5_e4 with ⟨hf5_lt, hf5_odd, he4_lt, hsum_45⟩
  have hcw_pos : 1 ≤ cw := by omega
  let r4 := forceHiEvenStepCosted cw (toBits cw M) e4 c3
  have hs4 := forceHiEvenStepCosted_spec cw M (ofBits e4) (ofBits c3)
    (mBits := toBits cw M) (hi := e4) (lo := c3)
    hcw_pos hM_even rfl rfl hvm_cw (by omega) (by omega)
  change r4.val.1.length = cw ∧ r4.val.2.length = cw ∧
    ofBits r4.val.1 % 2 = 0 ∧ ofBits r4.val.1 ≤ ofBits e4 ∧
    ofBits r4.val.2 ≤ ofBits c3 + M ∧
    ofBits r4.val.2 + M * ofBits r4.val.1 = ofBits c3 + M * ofBits e4 ∧
    r4.ops ≤ 5 * cw at hs4
  rcases hs4 with ⟨_, _, hf4_even, hf4_le, he3_le, hsum_34, ho_s4⟩
  let r3 := forceHiEvenStepCosted cw (toBits cw M) r4.val.2 c2
  have hs3 := forceHiEvenStepCosted_spec cw M (ofBits r4.val.2) (ofBits c2)
    (mBits := toBits cw M) (hi := r4.val.2) (lo := c2)
    hcw_pos hM_even rfl rfl hvm_cw (by omega) (by omega)
  change r3.val.1.length = cw ∧ r3.val.2.length = cw ∧
    ofBits r3.val.1 % 2 = 0 ∧ ofBits r3.val.1 ≤ ofBits r4.val.2 ∧
    ofBits r3.val.2 ≤ ofBits c2 + M ∧
    ofBits r3.val.2 + M * ofBits r3.val.1 = ofBits c2 + M * ofBits r4.val.2 ∧
    r3.ops ≤ 5 * cw at hs3
  rcases hs3 with ⟨_, _, hf3_even, hf3_le, he2_le, hsum_23, ho_s3⟩
  let r2 := forceHiEvenStepCosted cw (toBits cw M) r3.val.2 c1
  have hs2 := forceHiEvenStepCosted_spec cw M (ofBits r3.val.2) (ofBits c1)
    (mBits := toBits cw M) (hi := r3.val.2) (lo := c1)
    hcw_pos hM_even rfl rfl hvm_cw (by omega) (by omega)
  change r2.val.1.length = cw ∧ r2.val.2.length = cw ∧
    ofBits r2.val.1 % 2 = 0 ∧ ofBits r2.val.1 ≤ ofBits r3.val.2 ∧
    ofBits r2.val.2 ≤ ofBits c1 + M ∧
    ofBits r2.val.2 + M * ofBits r2.val.1 = ofBits c1 + M * ofBits r3.val.2 ∧
    r2.ops ≤ 5 * cw at hs2
  rcases hs2 with ⟨_, _, hf2_even, hf2_le, he1_le, hsum_12, ho_s2⟩
  let r1 := forceHiEvenStepCosted cw (toBits cw M) r2.val.2 c0
  have hs1 := forceHiEvenStepCosted_spec cw M (ofBits r2.val.2) (ofBits c0)
    (mBits := toBits cw M) (hi := r2.val.2) (lo := c0)
    hcw_pos hM_even rfl rfl hvm_cw (by omega) (by omega)
  change r1.val.1.length = cw ∧ r1.val.2.length = cw ∧
    ofBits r1.val.1 % 2 = 0 ∧ ofBits r1.val.1 ≤ ofBits r2.val.2 ∧
    ofBits r1.val.2 ≤ ofBits c0 + M ∧
    ofBits r1.val.2 + M * ofBits r1.val.1 = ofBits c0 + M * ofBits r2.val.2 ∧
    r1.ops ≤ 5 * cw at hs1
  rcases hs1 with ⟨_, _, hf1_even, hf1_le, hf0_le, hsum_01, ho_s1⟩
  have htotal_sum :
      ofBits r1.val.2 + M * (ofBits r1.val.1 + M * (ofBits r2.val.1 + M * (ofBits r3.val.1 +
        M * (ofBits r4.val.1 + M * (ofBits f5 + M * ofBits f6))))) = N := by
    calc ofBits r1.val.2 + M * (ofBits r1.val.1 + M * (ofBits r2.val.1 + M * (ofBits r3.val.1 +
          M * (ofBits r4.val.1 + M * (ofBits f5 + M * ofBits f6)))))
        = (ofBits r1.val.2 + M * ofBits r1.val.1) + M * M * (ofBits r2.val.1 + M * (ofBits r3.val.1 +
          M * (ofBits r4.val.1 + M * (ofBits f5 + M * ofBits f6)))) := by ring
      _ = ofBits c0 + M * ((ofBits r2.val.2 + M * ofBits r2.val.1) + M * M * (ofBits r3.val.1 +
          M * (ofBits r4.val.1 + M * (ofBits f5 + M * ofBits f6)))) := by rw [hsum_01]; ring
      _ = ofBits c0 + M * (ofBits c1 + M * ((ofBits r3.val.2 + M * ofBits r3.val.1) + M * M *
          (ofBits r4.val.1 + M * (ofBits f5 + M * ofBits f6)))) := by rw [hsum_12]; ring
      _ = ofBits c0 + M * (ofBits c1 + M * (ofBits c2 + M * ((ofBits r4.val.2 + M * ofBits r4.val.1) +
          M * M * (ofBits f5 + M * ofBits f6)))) := by rw [hsum_23]; ring
      _ = ofBits c0 + M * (ofBits c1 + M * (ofBits c2 + M * (ofBits c3 + M *
          ((ofBits e4 + M * ofBits f5) + M * M * ofBits f6)))) := by rw [hsum_34]; ring
      _ = ofBits c0 + M * (ofBits c1 + M * (ofBits c2 + M * (ofBits c3 + M *
          (ofBits c4 + M * (ofBits e5 + M * ofBits f6))))) := by rw [hsum_45]; ring
      _ = ofBits c0 + M * (ofBits c1 + M * (ofBits c2 + M * (ofBits c3 + M *
          (ofBits c4 + M * (ofBits c5 + M * ofBits c6))))) := by rw [hsum_56]
      _ = N := hsum0
  have hf0_odd : ofBits r1.val.2 % 2 = 1 := by
    have hm := congrArg (· % 2) htotal_sum
    dsimp only at hm
    rw [hN_odd, Nat.add_mod, Nat.mul_mod, hM_even] at hm
    omega
  have hrun_val : (selectIrredPolyCostedW w mw cw (toBits w N)
      (toBits mw M) (toBits cw M) (toBits cw (2 ^ bM2)) (toBits cw 1) (toBits cw 2)).val =
      (r1.val.2, r1.val.1, r2.val.1, r3.val.1, r4.val.1, f5, f6) := by
    simp only [selectIrredPolyCostedW, Costed.monad_bind_val, Costed.monad_pure_val]
    change (let x := sel.val; _) = _
    rw [hsel]; rfl
  have hrun_ops : (selectIrredPolyCostedW w mw cw (toBits w N)
      (toBits mw M) (toBits cw M) (toBits cw (2 ^ bM2)) (toBits cw 1) (toBits cw 2)).ops ≤ maxOps := by
    have hl_m1 : (subGeBits cw d6 (toBits cw 1)).val.1.length = (fitBits cw d6).length := by
      simp [length_subGeBits]
    have hl_m2 : (addBits cw d5 (toBits cw M)).val.1.length = (fitBits cw d5).length := by
      simp [length_addBits]
    have hl_m3 : (subGeBits cw e5 (toBits cw 1)).val.1.length = (fitBits cw e5).length := by
      simp [length_subGeBits]
    have hl_m4 : (addBits cw c4 (toBits cw M)).val.1.length = (fitBits cw c4).length := by
      simp [length_addBits]
    simp only [selectIrredPolyCostedW, Costed.monad_bind_ops, Costed.monad_pure_ops]
    change sel.ops + (let x := sel.val; _) ≤ maxOps
    rw [hsel]; dsimp only
    simp only [ops_subGeBits, ops_addBits, notGate_ops]
    change sel.ops + (2 * cw + (cw + (1 + (2 * cw + (cw +
      ((muxBits d6Even (subGeBits cw d6 (toBits cw 1)).val.1 (fitBits cw d6)).ops +
       ((muxBits d6Even (addBits cw d5 (toBits cw M)).val.1 (fitBits cw d5)).ops +
        (1 + (2 * cw + (cw +
         ((muxBits e5Even (subGeBits cw e5 (toBits cw 1)).val.1 (fitBits cw e5)).ops +
          ((muxBits e5Even (addBits cw c4 (toBits cw M)).val.1 (fitBits cw c4)).ops +
           (r4.ops + (r3.ops + (r2.ops + (r1.ops + 0)))))))))))))))) ≤ maxOps
    rw [ops_muxBits _ _ _ hl_m1, ops_muxBits _ _ _ hl_m2,
        ops_muxBits _ _ _ hl_m3, ops_muxBits _ _ _ hl_m4]
    simp only [length_subGeBits, length_addBits]
    linarith
  exact ⟨hrun_ops, r1.val.2, r1.val.1, r2.val.1, r3.val.1, r4.val.1, f5, f6, hrun_val,
    hf6_pos, by omega, by omega, by omega, by omega, by omega, hf5_lt, hf6_lt,
    hf0_odd, hf1_even, hf2_even, hf3_even, hf4_even, hf5_odd, hf6_odd, htotal_sum⟩

theorem selectIrredPolyCosted_spec (N : Nat) {nBits : Bits}
    (hnBits : nBits = toBits 2048 N)
    (hN_lo : 2 ^ 2047 ≤ N) (hN_hi : N < 2 ^ 2048) (hN_odd : N % 2 = 1) :
    (selectIrredPolyCosted nBits).ops ≤ 11000000 ∧
    ∃ f0 f1 f2 f3 f4 f5 f6 : Bits,
      (selectIrredPolyCosted nBits).val = (f0, f1, f2, f3, f4, f5, f6) ∧
      0 < ofBits f6 ∧
      ofBits f0 < 2 ^ 296 ∧ ofBits f1 < 2 ^ 296 ∧ ofBits f2 < 2 ^ 296 ∧
      ofBits f3 < 2 ^ 296 ∧ ofBits f4 < 2 ^ 296 ∧ ofBits f5 < 2 ^ 296 ∧
      ofBits f6 < 2 ^ 296 ∧
      ofBits f0 % 2 = 1 ∧ ofBits f1 % 2 = 0 ∧ ofBits f2 % 2 = 0 ∧
      ofBits f3 % 2 = 0 ∧ ofBits f4 % 2 = 0 ∧ ofBits f5 % 2 = 1 ∧
      ofBits f6 % 2 = 1 ∧
      ofBits f0 + rsaEvenBaseM * (ofBits f1 + rsaEvenBaseM * (ofBits f2 + rsaEvenBaseM * (ofBits f3 +
        rsaEvenBaseM * (ofBits f4 + rsaEvenBaseM * (ofBits f5 + rsaEvenBaseM * ofBits f6))))) = N :=
  selectIrredPolyCostedW_spec (w := 2048) (mw := 293) (cw := 300)
    (bM := 292) (bM2 := 293) (b6 := 1752) (bLo := 2047) (bHi := 296) (maxOps := 11000000)
    (by decide) (by decide) (by decide) (by decide) (by decide) (by decide) (by decide) (by decide) (by decide)
    hN_lo hN_hi hN_odd hnBits rfl rfl rfl rfl rfl

/-- Construct the canonical `GNFSPolyPair N` from `selectIrredPolyCosted (toBits 2048 N)`. -/
def polyPairOfSelected (N M : Nat)
    (coeffs : Bits × Bits × Bits × Bits × Bits × Bits × Bits)
    (hf6_pos : 0 < ofBits coeffs.2.2.2.2.2.2)
    (hsum : ofBits coeffs.1 + M * (ofBits coeffs.2.1 + M * (ofBits coeffs.2.2.1 +
      M * (ofBits coeffs.2.2.2.1 + M * (ofBits coeffs.2.2.2.2.1 +
        M * (ofBits coeffs.2.2.2.2.2.1 + M * ofBits coeffs.2.2.2.2.2.2))))) = N) :
    GNFSPolyPair N where
  f0 := (ofBits coeffs.1 : Int)
  f1 := (ofBits coeffs.2.1 : Int)
  f2 := (ofBits coeffs.2.2.1 : Int)
  f3 := (ofBits coeffs.2.2.2.1 : Int)
  f4 := (ofBits coeffs.2.2.2.2.1 : Int)
  f5 := (ofBits coeffs.2.2.2.2.2.1 : Int)
  f6 := (ofBits coeffs.2.2.2.2.2.2 : Int)
  g0 := (M : Int)
  g1 := 1
  m  := (M : Int)
  hf6_pos := by omega
  hg1_root := ⟨0, by simp⟩
  hf_root := by
    refine ⟨1, ?_⟩
    simp only [evalZPoly, Int.mul_zero, Int.add_zero, Int.mul_one]
    exact_mod_cast hsum

/-! ## 2. Unconditional Irreducibility of `X^6 + X^5 + 1` over `𝔽₂` & `f̂(y)` over `ℚ` (via Mathlib) -/

/-- `X^6 + X^5 + 1` is irreducible over `𝔽₂ = ZMod 2`. -/
theorem f2_poly_X6_X5_1_irreducible :
    Irreducible ((Polynomial.X ^ 6 + Polynomial.X ^ 5 + 1 : Polynomial (ZMod 2))) := by
  let p : Polynomial (ZMod 2) := Polynomial.X ^ 6 + Polynomial.X ^ 5 + 1
  have hp_monic : p.Monic := by unfold p; monicity!
  have hp_deg : p.natDegree = 6 := by unfold p; compute_degree!
  have hchar2 : (2 : Polynomial (ZMod 2)) = 0 := by
    rw [show (2 : Polynomial (ZMod 2)) = Polynomial.C (2 : ZMod 2) from
      (map_ofNat Polynomial.C 2).symm]
    have h2z : (2 : ZMod 2) = 0 := by decide
    rw [h2z, Polynomial.C_0]
  have hno_root : ∀ x : ZMod 2, p.eval x ≠ 0 := by
    intro x; fin_cases x <;> simp [p] <;> decide
  rw [irreducible_iff]
  refine ⟨?_, fun a b hab => ?_⟩
  · intro hu
    have h0 := Polynomial.natDegree_eq_zero_of_isUnit hu
    change p.natDegree = 0 at h0
    omega
  · by_contra hboth
    rw [not_or] at hboth
    rcases hboth with ⟨hna, hnb⟩
    have ha0 : a ≠ 0 := by rintro rfl; simp at hab; exact hp_monic.ne_zero hab
    have hb0 : b ≠ 0 := by rintro rfl; simp at hab; exact hp_monic.ne_zero hab
    have had : 1 ≤ a.natDegree := by
      by_contra h0
      have hd0 : a.natDegree = 0 := by omega
      exact hna (Polynomial.isUnit_iff.mpr ⟨a.coeff 0, by
        have heq := Polynomial.eq_C_of_natDegree_eq_zero hd0
        rw [heq] at ha0
        have hc0 : a.coeff 0 ≠ 0 := fun hz => ha0 (by simp [hz])
        exact ⟨hc0.isUnit, heq.symm⟩⟩)
    have hbd : 1 ≤ b.natDegree := by
      by_contra h0
      have hd0 : b.natDegree = 0 := by omega
      exact hnb (Polynomial.isUnit_iff.mpr ⟨b.coeff 0, by
        have heq := Polynomial.eq_C_of_natDegree_eq_zero hd0
        rw [heq] at hb0
        have hc0 : b.coeff 0 ≠ 0 := fun hz => hb0 (by simp [hz])
        exact ⟨hc0.isUnit, heq.symm⟩⟩)
    have hsum_deg : a.natDegree + b.natDegree = 6 := by
      rw [← Polynomial.natDegree_mul ha0 hb0, ← hab]; exact hp_deg
    have monic_of_ne_zero : ∀ q : Polynomial (ZMod 2), q ≠ 0 → q.Monic := by
      intro q hq0
      have hlc : q.leadingCoeff ≠ 0 := Polynomial.leadingCoeff_ne_zero.mpr hq0
      unfold Polynomial.Monic
      generalize q.leadingCoeff = c at hlc ⊢
      fin_cases c
      · exact absurd rfl hlc
      · rfl
    have hex_small : ∃ g : Polynomial (ZMod 2), g ∣ p ∧ g.Monic ∧
        (g.natDegree = 1 ∨ g.natDegree = 2 ∨ g.natDegree = 3) := by
      by_cases ha3 : a.natDegree ≤ 3
      · exact ⟨a, ⟨b, hab⟩, monic_of_ne_zero a ha0, by omega⟩
      · exact ⟨b, ⟨a, mul_comm a b ▸ hab⟩, monic_of_ne_zero b hb0, by omega⟩
    rcases hex_small with ⟨g, ⟨q, hq⟩, hgm, hg_deg⟩
    have hg_no_root : ∀ x : ZMod 2, g.eval x ≠ 0 := by
      intro x hx
      apply hno_root x
      rw [hq, Polynomial.eval_mul, hx, zero_mul]
    have eq_of_deg_le : ∀ (u v : Polynomial (ZMod 2)) (d : Nat),
        u.natDegree ≤ d → v.natDegree ≤ d → (∀ i ≤ d, u.coeff i = v.coeff i) → u = v := by
      intro u v d hu hv hc
      ext i
      by_cases hi : i ≤ d
      · exact hc i hi
      · rw [Polynomial.coeff_eq_zero_of_natDegree_lt (by omega),
            Polynomial.coeff_eq_zero_of_natDegree_lt (by omega)]
    have zmod2_eq_one_of_ne_zero : ∀ c : ZMod 2, c ≠ 0 → c = 1 := by
      intro c hc; fin_cases c
      · exact absurd rfl hc
      · rfl
    rcases hg_deg with hd1 | hd2 | hd3
    · have hlc1 : g.coeff 1 = 1 := by
        have h := hgm.leadingCoeff; rw [Polynomial.leadingCoeff, hd1] at h; exact h
      let c0 := g.coeff 0
      have hg_eq : g = Polynomial.X + Polynomial.C c0 := by
        apply eq_of_deg_le _ _ 1 (by omega) (by compute_degree!)
        intro i hi; interval_cases i <;> simp [hlc1, c0]
      have hroot : g.eval (-c0) = 0 := by
        rw [hg_eq, Polynomial.eval_add, Polynomial.eval_X, Polynomial.eval_C, neg_add_cancel]
      exact hg_no_root (-c0) hroot
    · have hlc2 : g.coeff 2 = 1 := by
        have h := hgm.leadingCoeff; rw [Polynomial.leadingCoeff, hd2] at h; exact h
      have hg_decomp : g = Polynomial.X ^ 2 + Polynomial.C (g.coeff 1) * Polynomial.X + Polynomial.C (g.coeff 0) := by
        apply eq_of_deg_le _ _ 2 (by omega) (by compute_degree!)
        intro i hi; interval_cases i <;> simp [hlc2]
      have hc0 : g.coeff 0 = 1 := by
        have h0 := hg_no_root 0
        rw [hg_decomp] at h0; simp at h0
        exact zmod2_eq_one_of_ne_zero _ h0
      have hc1 : g.coeff 1 = 1 := by
        have h1 := hg_no_root 1
        rw [hg_decomp, hc0] at h1; simp at h1
        generalize g.coeff 1 = c at h1 ⊢
        fin_cases c
        · exfalso; exact h1 (by decide)
        · rfl
      have hg_eq2 : g = Polynomial.X ^ 2 + Polynomial.X + 1 := by
        rw [hg_decomp, hc1, hc0, Polynomial.C_1, one_mul]
      have hp_id : p = (Polynomial.X ^ 4 + Polynomial.X ^ 2 + Polynomial.X) *
          (Polynomial.X ^ 2 + Polynomial.X + 1) + (Polynomial.X + 1) := by
        unfold p; ring_nf; simp [hchar2]
      let d := q - (Polynomial.X ^ 4 + Polynomial.X ^ 2 + Polynomial.X)
      have hrem : (Polynomial.X + 1 : Polynomial (ZMod 2)) = g * d := by
        unfold d; rw [hg_eq2] at hq ⊢; linear_combination hq - hp_id
      have hd_ne : d ≠ 0 := by
        intro hz; rw [hz, mul_zero] at hrem
        have := congrArg (fun f => f.coeff 1) hrem
        simp [Polynomial.coeff_one] at this
      have hdeg_ge : 2 ≤ ((Polynomial.X + 1 : Polynomial (ZMod 2))).natDegree := by
        rw [hrem, Polynomial.natDegree_mul hgm.ne_zero hd_ne, hd2]; omega
      have hdeg_le : ((Polynomial.X + 1 : Polynomial (ZMod 2))).natDegree ≤ 1 := by compute_degree!
      omega
    · have hlc3 : g.coeff 3 = 1 := by
        have h := hgm.leadingCoeff; rw [Polynomial.leadingCoeff, hd3] at h; exact h
      have hg_decomp : g = Polynomial.X ^ 3 + Polynomial.C (g.coeff 2) * Polynomial.X ^ 2 +
          Polynomial.C (g.coeff 1) * Polynomial.X + Polynomial.C (g.coeff 0) := by
        apply eq_of_deg_le _ _ 3 (by omega) (by compute_degree!)
        intro i hi; interval_cases i <;> simp [hlc3]
      have hc0 : g.coeff 0 = 1 := by
        have h0 := hg_no_root 0
        rw [hg_decomp] at h0; simp at h0
        exact zmod2_eq_one_of_ne_zero _ h0
      have h1 := hg_no_root 1
      rw [hg_decomp, hc0] at h1; simp at h1
      generalize g.coeff 2 = c2 at hg_decomp h1
      generalize g.coeff 1 = c1 at hg_decomp h1
      rw [hc0, Polynomial.C_1] at hg_decomp
      have zmod2_cases : ∀ x : ZMod 2, x = 0 ∨ x = 1 := by
        intro x; by_cases hx : x = 0
        · exact Or.inl hx
        · exact Or.inr (zmod2_eq_one_of_ne_zero x hx)
      rcases zmod2_cases c2 with rfl | rfl <;> rcases zmod2_cases c1 with rfl | rfl
      · exfalso; exact h1 (by decide)
      · have hg_eq3 : g = Polynomial.X ^ 3 + Polynomial.X + 1 := by
          rw [hg_decomp, Polynomial.C_0, Polynomial.C_1]; ring
        have hp_id : p = (Polynomial.X ^ 3 + Polynomial.X ^ 2 + Polynomial.X) *
            (Polynomial.X ^ 3 + Polynomial.X + 1) + (Polynomial.X + 1) := by
          unfold p; ring_nf; simp [hchar2]
        let d := q - (Polynomial.X ^ 3 + Polynomial.X ^ 2 + Polynomial.X)
        have hrem : (Polynomial.X + 1 : Polynomial (ZMod 2)) = g * d := by
          unfold d; rw [hg_eq3] at hq ⊢; linear_combination hq - hp_id
        have hd_ne : d ≠ 0 := by
          intro hz; rw [hz, mul_zero] at hrem
          have := congrArg (fun f => f.coeff 1) hrem
          simp [Polynomial.coeff_one] at this
        have hdeg_ge : 3 ≤ ((Polynomial.X + 1 : Polynomial (ZMod 2))).natDegree := by
          rw [hrem, Polynomial.natDegree_mul hgm.ne_zero hd_ne, hd3]; omega
        have hdeg_le : ((Polynomial.X + 1 : Polynomial (ZMod 2))).natDegree ≤ 1 := by compute_degree!
        omega
      · have hg_eq3 : g = Polynomial.X ^ 3 + Polynomial.X ^ 2 + 1 := by
          rw [hg_decomp, Polynomial.C_0, Polynomial.C_1]; ring
        have hp_id : p = (Polynomial.X ^ 3 + 1) * (Polynomial.X ^ 3 + Polynomial.X ^ 2 + 1) +
            Polynomial.X ^ 2 := by
          unfold p; ring_nf; simp [hchar2]
        let d := q - (Polynomial.X ^ 3 + 1)
        have hrem : (Polynomial.X ^ 2 : Polynomial (ZMod 2)) = g * d := by
          unfold d; rw [hg_eq3] at hq ⊢; linear_combination hq - hp_id
        have hd_ne : d ≠ 0 := by
          intro hz; rw [hz, mul_zero] at hrem
          have := congrArg (fun f => f.coeff 2) hrem; simp at this
        have hdeg_ge : 3 ≤ ((Polynomial.X ^ 2 : Polynomial (ZMod 2))).natDegree := by
          rw [hrem, Polynomial.natDegree_mul hgm.ne_zero hd_ne, hd3]; omega
        simp at hdeg_ge
      · exfalso; exact h1 (by decide)

/-- Lift a monic degree-6 `ℤ[X]` polynomial congruent to `X^6 + X^5 + 1 (mod 2)` to unconditional
irreducibility over `ℚ` (via Gauss's Lemma in Mathlib!). -/
noncomputable def mathlibHatPoly {N : Nat} (P : GNFSPolyPair N) : Polynomial ℤ :=
  Polynomial.X ^ 6 +
  Polynomial.C P.f5 * Polynomial.X ^ 5 +
  Polynomial.C (P.f4 * P.f6) * Polynomial.X ^ 4 +
  Polynomial.C (P.f3 * P.f6 ^ 2) * Polynomial.X ^ 3 +
  Polynomial.C (P.f2 * P.f6 ^ 3) * Polynomial.X ^ 2 +
  Polynomial.C (P.f1 * P.f6 ^ 4) * Polynomial.X +
  Polynomial.C (P.f0 * P.f6 ^ 5)

theorem mathlibHatPoly_eval (P : GNFSPolyPair N) (x : Int) :
    (mathlibHatPoly P).eval x = evalZPoly (monicHatPoly P) x := by
  simp only [mathlibHatPoly, monicHatPoly, evalZPoly, Polynomial.eval_add,
    Polynomial.eval_mul, Polynomial.eval_pow, Polynomial.eval_X, Polynomial.eval_C]
  ring

theorem mathlibHatPoly_monic {N : Nat} (P : GNFSPolyPair N) :
    (mathlibHatPoly P).Monic := by
  unfold mathlibHatPoly; monicity!

theorem mathlibHatPoly_natDegree {N : Nat} (P : GNFSPolyPair N) :
    (mathlibHatPoly P).natDegree = 6 := by
  unfold mathlibHatPoly; compute_degree!

theorem mathlibHatPoly_irreducible_rat {N : Nat} (P : GNFSPolyPair N)
    (hf0 : P.f0 % 2 = 1) (hf1 : P.f1 % 2 = 0) (hf2 : P.f2 % 2 = 0)
    (hf3 : P.f3 % 2 = 0) (hf4 : P.f4 % 2 = 0) (hf5 : P.f5 % 2 = 1)
    (hf6 : P.f6 % 2 = 1) :
    Irreducible ((mathlibHatPoly P).map (algebraMap ℤ ℚ)) := by
  have hmonic : (mathlibHatPoly P).Monic := mathlibHatPoly_monic P
  have hcast_eq : (mathlibHatPoly P).map (algebraMap ℤ ℚ) = (mathlibHatPoly P).map (Int.castRingHom ℚ) := rfl
  rw [hcast_eq, ← Polynomial.IsPrimitive.Int.irreducible_iff_irreducible_map_cast hmonic.isPrimitive]
  let φ : ℤ →+* ZMod 2 := Int.castRingHom (ZMod 2)
  have hphi2 : φ 2 = 0 := by decide
  have hcast_even : ∀ z : Int, z % 2 = 0 → (φ z) = 0 := by
    intro z hz
    rcases Int.dvd_of_emod_eq_zero hz with ⟨k, rfl⟩
    rw [map_mul, hphi2, zero_mul]
  have hcast_odd : ∀ z : Int, z % 2 = 1 → (φ z) = 1 := by
    intro z hz
    have h := Int.mul_ediv_add_emod z 2
    rw [hz] at h
    have hz_eq : z = 2 * (z / 2) + 1 := by omega
    rw [hz_eq, map_add, map_mul, hphi2, zero_mul, zero_add, map_one]
  have hmap_eq : (mathlibHatPoly P).map φ = Polynomial.X ^ 6 + Polynomial.X ^ 5 + 1 := by
    unfold mathlibHatPoly
    simp only [Polynomial.map_add, Polynomial.map_mul, Polynomial.map_pow,
      Polynomial.map_X, Polynomial.map_C]
    have h4 : φ (P.f4 * P.f6) = 0 := by rw [map_mul, hcast_even P.f4 hf4, zero_mul]
    have h3 : φ (P.f3 * P.f6 ^ 2) = 0 := by rw [map_mul, hcast_even P.f3 hf3, zero_mul]
    have h2 : φ (P.f2 * P.f6 ^ 3) = 0 := by rw [map_mul, hcast_even P.f2 hf2, zero_mul]
    have h1 : φ (P.f1 * P.f6 ^ 4) = 0 := by rw [map_mul, hcast_even P.f1 hf1, zero_mul]
    have h0 : φ (P.f0 * P.f6 ^ 5) = 1 := by
      rw [map_mul, map_pow, hcast_odd P.f0 hf0, hcast_odd P.f6 hf6]; ring
    rw [hcast_odd P.f5 hf5, h4, h3, h2, h1, h0]
    simp
  rw [irreducible_iff]
  refine ⟨?_, fun a b hab => ?_⟩
  · intro hu
    have h0 := Polynomial.natDegree_eq_zero_of_isUnit (hu.map (Polynomial.mapRingHom φ))
    rw [Polynomial.coe_mapRingHom, hmap_eq] at h0
    have h6 : (Polynomial.X ^ 6 + Polynomial.X ^ 5 + 1 : Polynomial (ZMod 2)).natDegree = 6 := by
      compute_degree!
    omega
  · have hmul_map : (a.map φ) * (b.map φ) = Polynomial.X ^ 6 + Polynomial.X ^ 5 + 1 := by
      rw [← Polynomial.map_mul, ← hab, hmap_eq]
    have ha_lc_unit : IsUnit a.leadingCoeff ∧ IsUnit b.leadingCoeff := by
      have hprod_lc : a.leadingCoeff * b.leadingCoeff = 1 := by
        have h1 : (a * b).leadingCoeff = 1 := hab ▸ hmonic.leadingCoeff
        rwa [Polynomial.leadingCoeff_mul] at h1
      exact ⟨IsUnit.of_mul_eq_one b.leadingCoeff hprod_lc,
             IsUnit.of_mul_eq_one a.leadingCoeff (mul_comm a.leadingCoeff b.leadingCoeff ▸ hprod_lc)⟩
    have ha_lc_pm1 : φ a.leadingCoeff ≠ 0 := by
      rcases Int.isUnit_iff.mp ha_lc_unit.1 with h1 | hm1
      · rw [h1]; decide
      · rw [hm1]; decide
    have hb_lc_pm1 : φ b.leadingCoeff ≠ 0 := by
      rcases Int.isUnit_iff.mp ha_lc_unit.2 with h1 | hm1
      · rw [h1]; decide
      · rw [hm1]; decide
    rcases f2_poly_X6_X5_1_irreducible.isUnit_or_isUnit hmul_map.symm with hua | hub
    · left
      have hda : a.degree = 0 := by
        rw [← Polynomial.degree_map_eq_of_leadingCoeff_ne_zero φ ha_lc_pm1]
        exact Polynomial.degree_eq_zero_of_isUnit hua
      rw [Polynomial.eq_C_of_degree_eq_zero hda]
      have hlc_eq : a.coeff 0 = a.leadingCoeff := by
        rw [Polynomial.leadingCoeff, Polynomial.natDegree_eq_of_degree_eq_some hda]; rfl
      rw [hlc_eq]
      exact Polynomial.isUnit_C.mpr ha_lc_unit.1
    · right
      have hdb : b.degree = 0 := by
        rw [← Polynomial.degree_map_eq_of_leadingCoeff_ne_zero φ hb_lc_pm1]
        exact Polynomial.degree_eq_zero_of_isUnit hub
      rw [Polynomial.eq_C_of_degree_eq_zero hdb]
      have hlc_eq : b.coeff 0 = b.leadingCoeff := by
        rw [Polynomial.leadingCoeff, Polynomial.natDegree_eq_of_degree_eq_some hdb]; rfl
      rw [hlc_eq]
      exact Polynomial.isUnit_C.mpr ha_lc_unit.2

/-- **Unconditional Non-Vanishing of `evalF P a b` (`evalF_ne_zero_of_irred`):**
When `f̂(y)` is irreducible over `ℚ` (guaranteed unconditionally for `selectIrredPolyCosted`!),
`evalF P a b ≠ 0` for EVERY `(a, b)` with `b ≠ 0`! -/
theorem evalF_ne_zero_of_irred {N : Nat} (P : GNFSPolyPair N)
    (hirr : Irreducible ((mathlibHatPoly P).map (algebraMap ℤ ℚ)))
    (a b : Int) (hb : b ≠ 0) :
    evalF P a b ≠ 0 := by
  intro hz
  let q : ℚ := (P.f6 * a : ℚ) / (b : ℚ)
  have hb_q : (b : ℚ) ≠ 0 := Int.cast_ne_zero.mpr hb
  have hroot : ((mathlibHatPoly P).map (algebraMap ℤ ℚ)).eval q = 0 := by
    rw [Polynomial.eval_map]
    unfold mathlibHatPoly q
    simp only [Polynomial.eval₂_add, Polynomial.eval₂_mul, Polynomial.eval₂_pow,
      Polynomial.eval₂_X, Polynomial.eval₂_C]
    simp only [eq_intCast]
    have hz_q : (evalF P a b : ℚ) = 0 := by rw [hz]; rfl
    unfold evalF at hz_q
    push_cast at hz_q ⊢
    field_simp [hb_q]
    linear_combination (P.f6 : ℚ) ^ 5 * hz_q
  have hdvd : (Polynomial.X - Polynomial.C q) ∣ (mathlibHatPoly P).map (algebraMap ℤ ℚ) :=
    Polynomial.dvd_iff_isRoot.mpr hroot
  rcases hdvd with ⟨g, hg⟩
  have hdeg6 : ((mathlibHatPoly P).map (algebraMap ℤ ℚ)).natDegree = 6 := by
    rw [(mathlibHatPoly_monic P).natDegree_map, mathlibHatPoly_natDegree P]
  rcases hirr.isUnit_or_isUnit hg with hu1 | hu2
  · have h0 := Polynomial.natDegree_eq_zero_of_isUnit hu1
    rw [Polynomial.natDegree_X_sub_C] at h0
    omega
  · have hg0 : g ≠ 0 := hu2.ne_zero
    have hdeg_g := Polynomial.natDegree_eq_zero_of_isUnit hu2
    have h1_ne : (Polynomial.X - Polynomial.C q) ≠ 0 := Polynomial.X_sub_C_ne_zero q
    rw [hg, Polynomial.natDegree_mul h1_ne hg0, Polynomial.natDegree_X_sub_C, hdeg_g] at hdeg6
    omega

/-! ## 3. Carry-Split Unsigned Karatsuba Multiplication (`ops + 16 * 2^r ≤ 15 * 3^r`) -/

theorem ofBits_append : ∀ (xs ys : Bits),
    ofBits (xs ++ ys) = ofBits xs + 2 ^ xs.length * ofBits ys
  | [], ys => by simp
  | b :: xs, ys => by
    simp only [List.cons_append, ofBits_cons, List.length_cons, pow_succ, ofBits_append xs ys]
    ring

theorem ofBits_take_drop (h : Nat) (bs : Bits) :
    (bs.take h).length ≤ h ∧
    ofBits bs = ofBits (bs.take h) + 2 ^ h * ofBits (bs.drop h) := by
  induction h generalizing bs with
  | zero => simp
  | succ h ih =>
    cases bs with
    | nil => simp
    | cons b rest =>
      obtain ⟨hl, heq⟩ := ih rest
      simp only [List.take_succ_cons, List.drop_succ_cons, List.length_cons,
        ofBits_cons, pow_succ']
      refine ⟨by omega, ?_⟩
      rw [heq]; ring

/-- Split `bs` (fitted to `2 * h` bits) into `(lo, hi)` each of exact length `h` (0 gates). -/
def splitHalfBits (h : Nat) (bs : Bits) : Bits × Bits :=
  let f := fitBits (2 * h) bs
  (f.take h, f.drop h)

theorem splitHalfBits_spec (h : Nat) (bs : Bits) :
    let (lo, hi) := splitHalfBits h bs
    lo.length = h ∧ hi.length = h ∧
    ofBits lo < 2 ^ h ∧ ofBits hi < 2 ^ h ∧
    ofBits lo + 2 ^ h * ofBits hi = ofBits bs % 2 ^ (2 * h) := by
  let f := fitBits (2 * h) bs
  have hf_len : f.length = 2 * h := length_fitBits (2 * h) bs
  have hl_lo : (f.take h).length = h := by simp [hf_len]; omega
  have hl_hi : (f.drop h).length = h := by simp [hf_len]; omega
  have hlt_lo : ofBits (f.take h) < 2 ^ h := by
    calc ofBits (f.take h) < 2 ^ (f.take h).length := ofBits_lt_two_pow (f.take h)
      _ = 2 ^ h := by rw [hl_lo]
  have hlt_hi : ofBits (f.drop h) < 2 ^ h := by
    calc ofBits (f.drop h) < 2 ^ (f.drop h).length := ofBits_lt_two_pow (f.drop h)
      _ = 2 ^ h := by rw [hl_hi]
  have hsum : ofBits (f.take h) + 2 ^ h * ofBits (f.drop h) = ofBits bs % 2 ^ (2 * h) := by
    rw [← (ofBits_take_drop h f).2]
    exact ofBits_fitBits (2 * h) bs
  exact ⟨hl_lo, hl_hi, hlt_lo, hlt_hi, hsum⟩

/-- Recursive carry-split unsigned Karatsuba multiplier on `2^r`-bit bitvectors (`karatsubaMulBits r`):
computes exact `(ofBits xs % 2^(2^r)) * (ofBits ys % 2^(2^r))` of width `2 * 2^r` in
`ops + 16 * 2^r ≤ 15 * 3^r` primitive 1-bit gates for all `r ≥ 3`! -/
def karatsubaMulBits : Nat → Bits → Bits → Costed Bits
  | 0, xs, ys => mulBits 1 xs ys
  | 1, xs, ys => mulBits 2 xs ys
  | 2, xs, ys => mulBits 4 xs ys
  | 3, xs, ys => mulBits 8 xs ys
  | r + 4, xs, ys => do
    let recDepth := r + 3
    let h := 2 ^ recDepth
    let (x0, x1) := splitHalfBits h xs
    let (y0, y1) := splitHalfBits h ys
    let (sx, cx) ← addBits h x0 x1
    let (sy, cy) ← addBits h y0 y1
    let z0 ← karatsubaMulBits recDepth x0 y0
    let z2 ← karatsubaMulBits recDepth x1 y1
    let pLow ← karatsubaMulBits recDepth sx sy
    -- Top carry adjustment so `pMid = (x0 + x1) * (y0 + y1)` in `2*h + 2` bits:
    let mx ← muxBits cx sy (zeroBits h)
    let my ← muxBits cy sx (zeroBits h)
    let (mxy, cm) ← addBits h mx my
    let cxy ← andGate cx cy
    let pLowLo := pLow.take h
    let pLowHi := pLow.drop h
    let crossTerm := mxy ++ [cm]
    let hiTerm := pLowHi ++ [cxy]
    let (midHi, midCout) ← addBits (h + 2) crossTerm hiTerm
    let pMid := pLowLo ++ midHi ++ [midCout]
    -- `z1 = pMid - (z0 + z2)` in `2*h + 2` bits:
    let (s02, c02) ← addBits (2 * h) z0 z2
    let (z1, _) ← subGeBits (2 * h + 2) pMid (s02 ++ [c02, false])
    -- Combine `z0 + 2^h * z1 + 2^(2*h) * z2` in `4*h` bits:
    let z0Lo := z0.take h
    let z0Hi := z0.drop h
    let combA := z0Hi ++ z2
    let (combHi, _) ← addBits (3 * h) combA z1
    pure (z0Lo ++ combHi)

theorem karatsubaMulBits_spec (r : Nat) (xs ys : Bits) :
    let w := 2 ^ r
    (karatsubaMulBits r xs ys).val.length = 2 * w ∧
    ofBits (karatsubaMulBits r xs ys).val = (ofBits xs % 2 ^ w) * (ofBits ys % 2 ^ w) ∧
    (3 ≤ r → (karatsubaMulBits r xs ys).ops + 16 * 2 ^ r ≤ 15 * 3 ^ r) := by
  induction r generalizing xs ys with
  | zero =>
    obtain ⟨hl, hv, _⟩ := mulBits_spec 1 xs ys (by decide)
    exact ⟨hl, hv, fun h => by omega⟩
  | succ r0 ih0 =>
    rcases r0 with _ | r1
    · obtain ⟨hl, hv, _⟩ := mulBits_spec 2 xs ys (by decide)
      exact ⟨hl, hv, fun h => by omega⟩
    · rcases r1 with _ | r2
      · obtain ⟨hl, hv, _⟩ := mulBits_spec 4 xs ys (by decide)
        exact ⟨hl, hv, fun h => by omega⟩
      · rcases r2 with _ | r
        · obtain ⟨hl, hv, ho⟩ := mulBits_spec 8 xs ys (by decide)
          refine ⟨hl, hv, fun _ => ?_⟩
          change (mulBits 8 xs ys).ops + 16 * 8 ≤ 15 * 27
          omega
        · -- Inductive step `r + 4`, where `recDepth = r + 3 ≥ 3`, `h = 2^(r + 3) ≥ 8`:
          let d := r + 3
          let h := 2 ^ d
          have hd_ge3 : 3 ≤ d := by omega
          have hh_ge8 : 8 ≤ h := by
            calc 8 = 2 ^ 3 := rfl
              _ ≤ 2 ^ d := Nat.pow_le_pow_right (by decide) hd_ge3
          have hw_eq : 2 ^ (r + 4) = 2 * h := by
            change 2 ^ (d + 1) = 2 * 2 ^ d
            rw [pow_succ']
          let x0 := (splitHalfBits h xs).1
          let x1 := (splitHalfBits h xs).2
          let y0 := (splitHalfBits h ys).1
          let y1 := (splitHalfBits h ys).2
          have hs_x := splitHalfBits_spec h xs
          change x0.length = h ∧ x1.length = h ∧ ofBits x0 < 2 ^ h ∧ ofBits x1 < 2 ^ h ∧
            ofBits x0 + 2 ^ h * ofBits x1 = ofBits xs % 2 ^ (2 * h) at hs_x
          rcases hs_x with ⟨hl_x0, hl_x1, hx0_lt, hx1_lt, hx_split⟩
          have hs_y := splitHalfBits_spec h ys
          change y0.length = h ∧ y1.length = h ∧ ofBits y0 < 2 ^ h ∧ ofBits y1 < 2 ^ h ∧
            ofBits y0 + 2 ^ h * ofBits y1 = ofBits ys % 2 ^ (2 * h) at hs_y
          rcases hs_y with ⟨hl_y0, hl_y1, hy0_lt, hy1_lt, hy_split⟩
          -- `sx + cx * 2^h = x0 + x1` and `sy + cy * 2^h = y0 + y1`:
          have hadd_x := ofBits_addBits h x0 x1
          dsimp only at hadd_x
          rw [Nat.mod_eq_of_lt hx0_lt, Nat.mod_eq_of_lt hx1_lt] at hadd_x
          have hadd_y := ofBits_addBits h y0 y1
          dsimp only at hadd_y
          rw [Nat.mod_eq_of_lt hy0_lt, Nat.mod_eq_of_lt hy1_lt] at hadd_y
          let sx := (addBits h x0 x1).val.1
          let cx := (addBits h x0 x1).val.2
          let sy := (addBits h y0 y1).val.1
          let cy := (addBits h y0 y1).val.2
          have hl_sx : sx.length = h := length_addBits h x0 x1
          have hl_sy : sy.length = h := length_addBits h y0 y1
          have hsx_lt : ofBits sx < 2 ^ h := hl_sx ▸ ofBits_lt_two_pow sx
          have hsy_lt : ofBits sy < 2 ^ h := hl_sy ▸ ofBits_lt_two_pow sy
          -- Recursive calls `z0`, `z2`, `pLow`:
          obtain ⟨hl_z0, hv_z0, ho_z0_imp⟩ := ih0 x0 y0
          obtain ⟨hl_z2, hv_z2, ho_z2_imp⟩ := ih0 x1 y1
          obtain ⟨hl_pl, hv_pl, ho_pl_imp⟩ := ih0 sx sy
          have ho_z0 := ho_z0_imp hd_ge3
          have ho_z2 := ho_z2_imp hd_ge3
          have ho_pl := ho_pl_imp hd_ge3
          rw [Nat.mod_eq_of_lt hx0_lt, Nat.mod_eq_of_lt hy0_lt] at hv_z0
          rw [Nat.mod_eq_of_lt hx1_lt, Nat.mod_eq_of_lt hy1_lt] at hv_z2
          rw [Nat.mod_eq_of_lt hsx_lt, Nat.mod_eq_of_lt hsy_lt] at hv_pl
          generalize hz0_def : (karatsubaMulBits (r + 1 + 1 + 1) x0 y0).val = z0 at hl_z0 hv_z0
          generalize hz2_def : (karatsubaMulBits (r + 1 + 1 + 1) x1 y1).val = z2 at hl_z2 hv_z2
          generalize hpl_def : (karatsubaMulBits (r + 1 + 1 + 1) sx sy).val = pLow at hl_pl hv_pl
          have hl_z0' : z0.length = 2 * h := hl_z0
          have hl_z2' : z2.length = 2 * h := hl_z2
          have hl_pl' : pLow.length = 2 * h := hl_pl
          -- `mx`, `my`, `mxy`, `cm`, `cxy`:
          have hl_mx0 : sy.length = (zeroBits h).length := by simp [hl_sy]
          have hl_my0 : sx.length = (zeroBits h).length := by simp [hl_sx]
          let mx := (muxBits cx sy (zeroBits h)).val
          let my := (muxBits cy sx (zeroBits h)).val
          have hv_mx : ofBits mx = cx.toNat * ofBits sy := by
            unfold mx; rw [muxBits_val_eq _ _ _ hl_mx0]; cases cx <;> simp
          have hv_my : ofBits my = cy.toNat * ofBits sx := by
            unfold my; rw [muxBits_val_eq _ _ _ hl_my0]; cases cy <;> simp
          have hl_mx : mx.length = h := by
            unfold mx; rw [muxBits_val_eq _ _ _ hl_mx0]; cases cx <;> simp [hl_sy]
          have hl_my : my.length = h := by
            unfold my; rw [muxBits_val_eq _ _ _ hl_my0]; cases cy <;> simp [hl_sx]
          have hmx_lt : ofBits mx < 2 ^ h := by
            calc ofBits mx < 2 ^ mx.length := ofBits_lt_two_pow mx
              _ = 2 ^ h := by rw [hl_mx]
          have hmy_lt : ofBits my < 2 ^ h := by
            calc ofBits my < 2 ^ my.length := ofBits_lt_two_pow my
              _ = 2 ^ h := by rw [hl_my]
          have hadd_mxy := ofBits_addBits h mx my
          dsimp only at hadd_mxy
          rw [Nat.mod_eq_of_lt hmx_lt, Nat.mod_eq_of_lt hmy_lt] at hadd_mxy
          let mxy := (addBits h mx my).val.1
          let cm := (addBits h mx my).val.2
          have hl_mxy : mxy.length = h := length_addBits h mx my
          let cxy : Bool := cx && cy
          have hv_cxy : cxy.toNat = cx.toNat * cy.toNat := by
            unfold cxy; cases cx <;> cases cy <;> rfl
          -- Split `pLow` of length `2 * h`:
          have hpl_split := ofBits_take_drop h pLow
          have hl_pl_lo : (pLow.take h).length = h := by simp [hl_pl']; omega
          have hl_pl_hi : (pLow.drop h).length = h := by simp [hl_pl']; omega
          have hv_cross : ofBits (mxy ++ [cm]) = cx.toNat * ofBits sy + cy.toNat * ofBits sx := by
            rw [ofBits_append, hl_mxy]
            simp only [ofBits_cons, ofBits_nil, Nat.mul_zero, Nat.add_zero]
            change ofBits (addBits h mx my).val.1 + 2 ^ h * (addBits h mx my).val.2.toNat =
              cx.toNat * ofBits sy + cy.toNat * ofBits sx
            linarith only [hadd_mxy, hv_mx, hv_my]
          have hlt_cross : ofBits (mxy ++ [cm]) < 2 ^ (h + 2) := by
            rw [hv_cross, pow_add]
            have hcx1 : cx.toNat ≤ 1 := by cases cx <;> decide
            have hcy1 : cy.toNat ≤ 1 := by cases cy <;> decide
            have hm1 : cx.toNat * ofBits sy ≤ 1 * ofBits sy := Nat.mul_le_mul_right _ hcx1
            have hm2 : cy.toNat * ofBits sx ≤ 1 * ofBits sx := Nat.mul_le_mul_right _ hcy1
            linarith only [hm1, hm2, hsx_lt, hsy_lt]
          have hv_hiterm : ofBits (pLow.drop h ++ [cxy]) =
              ofBits (pLow.drop h) + 2 ^ h * (cx.toNat * cy.toNat) := by
            rw [ofBits_append, hl_pl_hi]
            simp [hv_cxy]
          have hlt_pl_hi : ofBits (pLow.drop h) < 2 ^ h := by
            calc ofBits (pLow.drop h) < 2 ^ (pLow.drop h).length := ofBits_lt_two_pow _
              _ = 2 ^ h := by rw [hl_pl_hi]
          have hlt_hiterm : ofBits (pLow.drop h ++ [cxy]) < 2 ^ (h + 2) := by
            rw [hv_hiterm, pow_add]
            have hcxy1 : cx.toNat * cy.toNat ≤ 1 := by cases cx <;> cases cy <;> decide
            have hm3 : 2 ^ h * (cx.toNat * cy.toNat) ≤ 2 ^ h * 1 := Nat.mul_le_mul_left _ hcxy1
            linarith only [hlt_pl_hi, hm3]
          have hadd_mid := ofBits_addBits (h + 2) (mxy ++ [cm]) (pLow.drop h ++ [cxy])
          dsimp only at hadd_mid
          rw [Nat.mod_eq_of_lt hlt_cross, Nat.mod_eq_of_lt hlt_hiterm] at hadd_mid
          let midHi := (addBits (h + 2) (mxy ++ [cm]) (pLow.drop h ++ [cxy])).val.1
          let midCout := (addBits (h + 2) (mxy ++ [cm]) (pLow.drop h ++ [cxy])).val.2
          have hl_midHi : midHi.length = h + 2 := length_addBits _ _ _
          let pMid := pLow.take h ++ midHi ++ [midCout]
          have hv_pmid : ofBits pMid = (ofBits x0 + ofBits x1) * (ofBits y0 + ofBits y1) := by
            unfold pMid
            rw [List.append_assoc, ofBits_append, ofBits_append, hl_pl_lo, hl_midHi]
            simp only [ofBits_cons, ofBits_nil, Nat.mul_zero, Nat.add_zero]
            have h1 : ofBits midHi + 2 ^ (h + 2) * midCout.toNat =
                ofBits (mxy ++ [cm]) + ofBits (pLow.drop h ++ [cxy]) := by
              change ofBits (addBits (h + 2) (mxy ++ [cm]) (pLow.drop h ++ [cxy])).val.1 +
                  2 ^ (h + 2) * (addBits (h + 2) (mxy ++ [cm]) (pLow.drop h ++ [cxy])).val.2.toNat =
                ofBits (mxy ++ [cm]) + ofBits (pLow.drop h ++ [cxy])
              linarith only [hadd_mid]
            have h2 : 2 ^ h * (ofBits midHi + 2 ^ (h + 2) * midCout.toNat) =
                2 ^ h * ofBits (mxy ++ [cm]) + 2 ^ h * ofBits (pLow.drop h ++ [cxy]) := by
              rw [h1, mul_add]
            calc ofBits (pLow.take h) + 2 ^ h * (ofBits midHi + 2 ^ (h + 2) * midCout.toNat)
                = (ofBits (pLow.take h) + 2 ^ h * ofBits (pLow.drop h)) +
                  2 ^ h * (cx.toNat * ofBits sy + cy.toNat * ofBits sx + 2 ^ h * (cx.toNat * cy.toNat)) := by
                    rw [h2, hv_cross, hv_hiterm]; ring
              _ = ofBits sx * ofBits sy +
                  2 ^ h * (cx.toNat * ofBits sy + cy.toNat * ofBits sx + 2 ^ h * (cx.toNat * cy.toNat)) := by
                    rw [← hpl_split.2, hv_pl]
              _ = (ofBits sx + cx.toNat * 2 ^ h) * (ofBits sy + cy.toNat * 2 ^ h) := by ring
              _ = (ofBits x0 + ofBits x1) * (ofBits y0 + ofBits y1) := by
                    rw [hadd_x, hadd_y]
          have hlt_pmid : ofBits pMid < 2 ^ (2 * h + 2) := by
            rw [hv_pmid]
            have hsum_x : ofBits x0 + ofBits x1 < 2 * 2 ^ h := by linarith only [hx0_lt, hx1_lt]
            have hsum_y : ofBits y0 + ofBits y1 < 2 * 2 ^ h := by linarith only [hy0_lt, hy1_lt]
            have hmul : (ofBits x0 + ofBits x1) * (ofBits y0 + ofBits y1) < (2 * 2 ^ h) * (2 * 2 ^ h) :=
              Nat.mul_lt_mul'' hsum_x hsum_y
            have hexp : (2 * 2 ^ h) * (2 * 2 ^ h) = 2 ^ (2 * h + 2) := by
              have hh2 : h + h + 2 = 2 * h + 2 := by omega
              calc (2 * 2 ^ h) * (2 * 2 ^ h) = 2 ^ h * 2 ^ h * 2 ^ 2 := by ring
                _ = 2 ^ (h + h + 2) := by rw [← pow_add, ← pow_add]
                _ = 2 ^ (2 * h + 2) := by rw [hh2]
            linarith only [hmul, hexp]
          -- `s02 + c02 * 2^(2*h) = z0 + z2`:
          have hz0_lt : ofBits z0 < 2 ^ (2 * h) := by
            calc ofBits z0 < 2 ^ z0.length := ofBits_lt_two_pow z0
              _ = 2 ^ (2 * h) := by rw [hl_z0']
          have hz2_lt : ofBits z2 < 2 ^ (2 * h) := by
            calc ofBits z2 < 2 ^ z2.length := ofBits_lt_two_pow z2
              _ = 2 ^ (2 * h) := by rw [hl_z2']
          have hadd_02 := ofBits_addBits (2 * h) z0 z2
          dsimp only at hadd_02
          rw [Nat.mod_eq_of_lt hz0_lt, Nat.mod_eq_of_lt hz2_lt] at hadd_02
          let s02 := (addBits (2 * h) z0 z2).val.1
          let c02 := (addBits (2 * h) z0 z2).val.2
          have hl_s02 : s02.length = 2 * h := length_addBits _ _ _
          have hv_s02_ext : ofBits (s02 ++ [c02, false]) = ofBits z0 + ofBits z2 := by
            rw [ofBits_append, hl_s02]
            simp only [ofBits_cons, ofBits_nil, Bool.toNat_false, Nat.mul_zero, Nat.add_zero]
            change ofBits (addBits (2 * h) z0 z2).val.1 +
                2 ^ (2 * h) * (addBits (2 * h) z0 z2).val.2.toNat =
              ofBits z0 + ofBits z2
            linarith only [hadd_02]
          have hle_02_pmid : ofBits z0 + ofBits z2 ≤ ofBits pMid := by
            rw [hv_z0, hv_z2, hv_pmid]
            have hid : (ofBits x0 + ofBits x1) * (ofBits y0 + ofBits y1) =
                (ofBits x0 * ofBits y0 + ofBits x1 * ofBits y1) +
                (ofBits x0 * ofBits y1 + ofBits x1 * ofBits y0) := by ring
            rw [hid]; omega
          have hlt_02_ext : ofBits (s02 ++ [c02, false]) < 2 ^ (2 * h + 2) := by
            rw [hv_s02_ext]; exact Nat.lt_of_le_of_lt hle_02_pmid hlt_pmid
          have hsub_z1 := ofBits_subGeBits (2 * h + 2) pMid (s02 ++ [c02, false])
          dsimp only at hsub_z1
          rw [Nat.mod_eq_of_lt hlt_pmid, Nat.mod_eq_of_lt hlt_02_ext, hv_s02_ext] at hsub_z1
          let z1 := (subGeBits (2 * h + 2) pMid (s02 ++ [c02, false])).val.1
          have hv_z1 : ofBits z1 = ofBits x0 * ofBits y1 + ofBits x1 * ofBits y0 := by
            have hz1_sub := hsub_z1.2 hle_02_pmid
            change ofBits z1 = ofBits pMid - (ofBits z0 + ofBits z2) at hz1_sub
            rw [hz1_sub, hv_pmid, hv_z0, hv_z2]
            have hid : (ofBits x0 + ofBits x1) * (ofBits y0 + ofBits y1) =
                (ofBits x0 * ofBits y1 + ofBits x1 * ofBits y0) +
                (ofBits x0 * ofBits y0 + ofBits x1 * ofBits y1) := by ring
            rw [hid, Nat.add_sub_cancel]
          -- Final combination `z0Lo ++ combHi`:
          have hz0_split := ofBits_take_drop h z0
          have hl_z0_lo : (z0.take h).length = h := by simp [hl_z0']; omega
          have hl_z0_hi : (z0.drop h).length = h := by simp [hl_z0']; omega
          have hl_combA : (z0.drop h ++ z2).length = 3 * h := by
            simp [hl_z0_hi, hl_z2']; omega
          have hv_combA : ofBits (z0.drop h ++ z2) = ofBits (z0.drop h) + 2 ^ h * ofBits z2 := by
            rw [ofBits_append, hl_z0_hi]
          have hlt_combA : ofBits (z0.drop h ++ z2) < 2 ^ (3 * h) := by
            calc ofBits (z0.drop h ++ z2) < 2 ^ (z0.drop h ++ z2).length := ofBits_lt_two_pow _
              _ = 2 ^ (3 * h) := by rw [hl_combA]
          have hlt_z1_3h : ofBits z1 < 2 ^ (3 * h) := by
            have hlt_2h2 : ofBits z1 < 2 ^ (2 * h + 2) := by
              have hle_z1 : ofBits z1 ≤ ofBits pMid := by
                rw [hv_z1, hv_pmid]
                have hid : (ofBits x0 + ofBits x1) * (ofBits y0 + ofBits y1) =
                    (ofBits x0 * ofBits y1 + ofBits x1 * ofBits y0) +
                    (ofBits x0 * ofBits y0 + ofBits x1 * ofBits y1) := by ring
                rw [hid]; omega
              exact Nat.lt_of_le_of_lt hle_z1 hlt_pmid
            have hle_pow : 2 ^ (2 * h + 2) ≤ 2 ^ (3 * h) :=
              Nat.pow_le_pow_right (by decide) (by omega)
            exact Nat.lt_of_lt_of_le hlt_2h2 hle_pow
          have hadd_comb := ofBits_addBits (3 * h) (z0.drop h ++ z2) z1
          dsimp only at hadd_comb
          rw [Nat.mod_eq_of_lt hlt_combA, Nat.mod_eq_of_lt hlt_z1_3h] at hadd_comb
          -- Show `combCout = false` because total product `< 2^(4*h)`:
          have hprod_lt_4h :
              (ofBits x0 + 2 ^ h * ofBits x1) * (ofBits y0 + 2 ^ h * ofBits y1) < 2 ^ (4 * h) := by
            have hx_lt_2h : ofBits x0 + 2 ^ h * ofBits x1 < 2 ^ (2 * h) := by
              rw [hx_split]; exact Nat.mod_lt _ (Nat.pow_pos (by decide))
            have hy_lt_2h : ofBits y0 + 2 ^ h * ofBits y1 < 2 ^ (2 * h) := by
              rw [hy_split]; exact Nat.mod_lt _ (Nat.pow_pos (by decide))
            have hm := Nat.mul_lt_mul'' hx_lt_2h hy_lt_2h
            have hexp : 2 ^ (2 * h) * 2 ^ (2 * h) = 2 ^ (4 * h) := by
              have hh4 : 2 * h + 2 * h = 4 * h := by omega
              rw [← pow_add, hh4]
            linarith only [hm, hexp]
          have hcomb_sum_eq :
              ofBits (z0.take h) + 2 ^ h * (ofBits (z0.drop h ++ z2) + ofBits z1) =
              (ofBits x0 + 2 ^ h * ofBits x1) * (ofBits y0 + 2 ^ h * ofBits y1) := by
            calc ofBits (z0.take h) + 2 ^ h * (ofBits (z0.drop h ++ z2) + ofBits z1)
                = (ofBits (z0.take h) + 2 ^ h * ofBits (z0.drop h)) +
                  2 ^ h * ofBits z1 + 2 ^ h * 2 ^ h * ofBits z2 := by
                    rw [hv_combA]; ring
              _ = ofBits x0 * ofBits y0 +
                  2 ^ h * (ofBits x0 * ofBits y1 + ofBits x1 * ofBits y0) +
                  2 ^ h * 2 ^ h * (ofBits x1 * ofBits y1) := by
                    rw [← hz0_split.2, hv_z0, hv_z1, hv_z2]
              _ = (ofBits x0 + 2 ^ h * ofBits x1) * (ofBits y0 + 2 ^ h * ofBits y1) := by ring
          have hcomb_cout0 : (addBits (3 * h) (z0.drop h ++ z2) z1).val.2 = false := by
            cases hc : (addBits (3 * h) (z0.drop h ++ z2) z1).val.2 with
            | false => rfl
            | true =>
              rw [hc] at hadd_comb
              simp only [Bool.toNat_true, Nat.one_mul] at hadd_comb
              have h4 : 2 ^ h * 2 ^ (3 * h) = 2 ^ (4 * h) := by
                have hh4 : h + 3 * h = 4 * h := by omega
                rw [← pow_add, hh4]
              have hge_3h : 2 ^ (3 * h) ≤ ofBits (z0.drop h ++ z2) + ofBits z1 := by
                linarith only [hadd_comb, Nat.zero_le (ofBits (addBits (3 * h) (z0.drop h ++ z2) z1).val.1)]
              have hmul_ge : 2 ^ h * 2 ^ (3 * h) ≤
                  2 ^ h * (ofBits (z0.drop h ++ z2) + ofBits z1) :=
                Nat.mul_le_mul_left (2 ^ h) hge_3h
              linarith only [hmul_ge, h4, hcomb_sum_eq, hprod_lt_4h, Nat.zero_le (ofBits (z0.take h))]
          rw [hcomb_cout0] at hadd_comb
          simp only [Bool.toNat_false, Nat.zero_mul, Nat.add_zero] at hadd_comb
          let combHi := (addBits (3 * h) (z0.drop h ++ z2) z1).val.1
          have hl_combHi : combHi.length = 3 * h := length_addBits _ _ _
          refine ⟨?_, ?_, ?_⟩
          · -- Length = `2 * 2^(r + 4) = 4 * h`:
            simp only [karatsubaMulBits, Costed.monad_bind_val, Costed.monad_pure_val]
            have hz0_eq : (karatsubaMulBits (r + 3) (splitHalfBits (2 ^ (r + 3)) xs).1
              (splitHalfBits (2 ^ (r + 3)) ys).1).val = z0 := hz0_def
            rw [hz0_eq, List.length_append, hl_z0_lo, length_addBits]
            change h + 3 * h = 2 * 2 ^ (r + 4)
            rw [hw_eq]
            omega
          · -- Exact unsigned product value:
            simp only [karatsubaMulBits, Costed.monad_bind_val, Costed.monad_pure_val, andGate_val]
            have hz0_eq : (karatsubaMulBits (r + 3) (splitHalfBits (2 ^ (r + 3)) xs).1
              (splitHalfBits (2 ^ (r + 3)) ys).1).val = z0 := hz0_def
            have hz2_eq : (karatsubaMulBits (r + 3) (splitHalfBits (2 ^ (r + 3)) xs).2
              (splitHalfBits (2 ^ (r + 3)) ys).2).val = z2 := hz2_def
            have hpl_eq : (karatsubaMulBits (r + 3)
              (addBits (2 ^ (r + 3)) (splitHalfBits (2 ^ (r + 3)) xs).1 (splitHalfBits (2 ^ (r + 3)) xs).2).val.1
              (addBits (2 ^ (r + 3)) (splitHalfBits (2 ^ (r + 3)) ys).1 (splitHalfBits (2 ^ (r + 3)) ys).2).val.1).val =
              pLow := hpl_def
            rw [hz0_eq, hz2_eq, hpl_eq]
            change ofBits (z0.take h ++ combHi) =
              (ofBits xs % 2 ^ (2 ^ (r + 4))) * (ofBits ys % 2 ^ (2 ^ (r + 4)))
            rw [ofBits_append, hl_z0_lo, hadd_comb, hcomb_sum_eq, hw_eq, hx_split, hy_split]
          · -- Gate bound: `ops + 16 * (2 * h) ≤ 15 * 3^(r + 4)`:
            intro _
            simp only [karatsubaMulBits, Costed.monad_bind_ops, Costed.monad_pure_ops,
              ops_addBits, ops_subGeBits, andGate_ops]
            change h + (h + ((karatsubaMulBits (r + 1 + 1 + 1) x0 y0).ops +
              ((karatsubaMulBits (r + 1 + 1 + 1) x1 y1).ops +
               ((karatsubaMulBits (r + 1 + 1 + 1) sx sy).ops +
                ((muxBits cx sy (zeroBits h)).ops +
                 ((muxBits cy sx (zeroBits h)).ops +
                  (h + (1 + ((h + 2) + (2 * h + (2 * (2 * h + 2) + (3 * h + 0)))))))))))) +
              16 * 2 ^ (r + 4) ≤ 15 * 3 ^ (r + 4)
            rw [ops_muxBits _ _ _ hl_mx0, ops_muxBits _ _ _ hl_my0, hl_sy, hl_sx, hw_eq]
            have h3_step : 15 * 3 ^ (r + 4) = 3 * (15 * 3 ^ (r + 1 + 1 + 1)) := by
              change 15 * 3 ^ ((r + 1 + 1 + 1) + 1) = 3 * (15 * 3 ^ (r + 1 + 1 + 1))
              rw [pow_succ']; ring
            have hh_def : 2 ^ (r + 1 + 1 + 1) = h := rfl
            rw [hh_def] at ho_z0 ho_z2 ho_pl
            linarith only [ho_z0, ho_z2, ho_pl, hh_ge8, h3_step]

/-! ## 4. Constructive `𝔽₂` Even-Cardinality Kernel Existence (`exists_even_zero_xorSum`) -/

/-- Pure bitwise `XOR` of two `Bool` lists. -/
def xorBoolList : List Bool → List Bool → List Bool
  | [], _ => []
  | _, [] => []
  | x :: xs, y :: ys => xor x y :: xorBoolList xs ys

theorem length_xorBoolList :
    ∀ (xs ys : List Bool), xs.length = ys.length → (xorBoolList xs ys).length = xs.length
  | [], [], _ => rfl
  | [], _ :: _, h => by simp at h
  | _ :: _, [], h => by simp at h
  | _ :: xs, _ :: ys, h => by simp at h; simp [xorBoolList, length_xorBoolList xs ys h]

theorem xorBoolList_self : ∀ (xs : List Bool), xorBoolList xs xs = zeroBits xs.length
  | [] => rfl
  | b :: xs => by
    simp [xorBoolList, zeroBits, List.replicate_succ, xorBoolList_self xs]

theorem xorBoolList_zero_right :
    ∀ (w : Nat) (xs : List Bool), xs.length = w → xorBoolList xs (zeroBits w) = xs
  | 0, [], _ => rfl
  | 0, _ :: _, h => by simp at h
  | w + 1, [], h => by simp at h
  | w + 1, b :: xs, h => by
    simp at h
    have ih := xorBoolList_zero_right w xs h
    unfold zeroBits at ih ⊢
    simp [xorBoolList, List.replicate_succ, ih]

theorem xorBoolList_zero_left :
    ∀ (w : Nat) (xs : List Bool), xs.length = w → xorBoolList (zeroBits w) xs = xs
  | 0, [], _ => rfl
  | 0, _ :: _, h => by simp at h
  | w + 1, [], h => by simp at h
  | w + 1, b :: xs, h => by
    simp at h
    have ih := xorBoolList_zero_left w xs h
    unfold zeroBits at ih ⊢
    simp [xorBoolList, List.replicate_succ, ih]

theorem xorBoolList_comm :
    ∀ (xs ys : List Bool), xs.length = ys.length → xorBoolList xs ys = xorBoolList ys xs
  | [], [], _ => rfl
  | [], _ :: _, h => by simp at h
  | _ :: _, [], h => by simp at h
  | x :: xs, y :: ys, h => by
    simp at h
    simp [xorBoolList, Bool.xor_comm x y, xorBoolList_comm xs ys h]

theorem xorBoolList_assoc :
    ∀ (xs ys zs : List Bool), xs.length = ys.length → ys.length = zs.length →
      xorBoolList (xorBoolList xs ys) zs = xorBoolList xs (xorBoolList ys zs)
  | [], [], [], _, _ => rfl
  | _ :: _, [], _, h1, _ => by simp at h1
  | [], _ :: _, _, h1, _ => by simp at h1
  | _ :: _, _ :: _, [], _, h2 => by simp at h2
  | x :: xs, y :: ys, z :: zs, h1, h2 => by
    simp at h1 h2
    simp [xorBoolList, xorBoolList_assoc xs ys zs h1 h2]

def xorSumIndices (numCols : Nat) (rowFn : Nat → List Bool) : List Nat → List Bool
  | [] => zeroBits numCols
  | i :: is => xorBoolList (fitBits numCols (rowFn i)) (xorSumIndices numCols rowFn is)

@[simp] theorem length_xorSumIndices (numCols : Nat) (rowFn : Nat → List Bool) (idxs : List Nat) :
    (xorSumIndices numCols rowFn idxs).length = numCols := by
  induction idxs with
  | nil => simp [xorSumIndices]
  | cons i is ih =>
    simp only [xorSumIndices]
    rw [length_xorBoolList _ _ (by simp [ih]), length_fitBits]

/-- **Even-Cardinality `𝔽₂` Kernel Existence (`exists_even_zero_xorSum`) via Mathlib Pigeonhole:**
Among `numCols + 2` rows in `𝔽₂^numCols`, there always exists a duplicate-free non-empty subset
`depIdxs` of **even** length `2 * h` (`h ≥ 1`) summing to `zeroBits numCols`! -/
theorem exists_even_zero_xorSum (numCols : Nat) (rowFn : Nat → List Bool) :
    ∃ (depIdxs : List Nat) (h : Nat),
      1 ≤ h ∧ depIdxs.length = 2 * h ∧ depIdxs.Nodup ∧
      (∀ i ∈ depIdxs, i < numCols + 2) ∧
      xorSumIndices numCols rowFn depIdxs = zeroBits numCols := by
  -- Map `mask : Fin (numCols + 2) → Bool` to `(parity, bit 0 .. bit (numCols-1)) : Fin (numCols + 1) → Bool`:
  let idxsOf (m : Fin (numCols + 2) → Bool) : List Nat :=
    (List.range (numCols + 2)).filter fun i =>
      if hi : i < numCols + 2 then m ⟨i, hi⟩ else false
  let evalMap (m : Fin (numCols + 2) → Bool) : Fin (numCols + 1) → Bool := fun j =>
    if hj0 : j.1 = 0 then decide ((idxsOf m).length % 2 = 1)
    else (xorSumIndices numCols rowFn (idxsOf m))[j.1 - 1]'(by rw [length_xorSumIndices]; omega)
  have hcard_lt : Fintype.card (Fin (numCols + 1) → Bool) < Fintype.card (Fin (numCols + 2) → Bool) := by
    simp only [Fintype.card_fun, Fintype.card_fin, Fintype.card_bool]
    exact Nat.pow_lt_pow_right (by decide) (by omega)
  obtain ⟨m1, m2, hne, heq_map⟩ := Fintype.exists_ne_map_eq_of_card_lt evalMap hcard_lt
  let mDiff : Fin (numCols + 2) → Bool := fun i => xor (m1 i) (m2 i)
  let depIdxs := idxsOf mDiff
  -- `depIdxs` is non-empty since `m1 ≠ m2`:
  have hex_i : ∃ k : Fin (numCols + 2), mDiff k = true := by
    by_contra hno
    apply hne
    funext k
    have hk : ¬ (mDiff k = true) := fun ht => hno ⟨k, ht⟩
    unfold mDiff at hk
    cases h1 : m1 k <;> cases h2 : m2 k <;> simp [h1, h2] at hk ⊢
  rcases hex_i with ⟨k0, hk0⟩
  have hk0_mem : k0.1 ∈ depIdxs := by
    simp only [depIdxs, idxsOf, List.mem_filter, List.mem_range]
    exact ⟨k0.2, by simp [k0.2, hk0]⟩
  have hnd : depIdxs.Nodup := List.Nodup.filter _ List.nodup_range
  have hlt_all : ∀ i ∈ depIdxs, i < numCols + 2 := by
    intro i hi
    simp only [depIdxs, idxsOf, List.mem_filter, List.mem_range] at hi
    exact hi.1
  -- Relate parity and `xorSumIndices` over arbitrary `L : List Nat`:
  have hfilt_step : ∀ (L : List Nat),
      (∀ i ∈ L, i < numCols + 2) →
      let s1 := L.filter fun i => if hi : i < numCols + 2 then m1 ⟨i, hi⟩ else false
      let s2 := L.filter fun i => if hi : i < numCols + 2 then m2 ⟨i, hi⟩ else false
      let sd := L.filter fun i => if hi : i < numCols + 2 then mDiff ⟨i, hi⟩ else false
      ((sd.length + s1.length + s2.length) % 2 = 0) ∧
      xorSumIndices numCols rowFn sd =
        xorBoolList (xorSumIndices numCols rowFn s1) (xorSumIndices numCols rowFn s2) := by
    intro L
    induction L with
    | nil =>
      intro _
      simp [xorSumIndices, xorBoolList_zero_left]
    | cons x xs ih =>
      intro hall
      have hx : x < numCols + 2 := hall x (List.Mem.head _)
      obtain ⟨ih_par, ih_xor⟩ := ih (fun y hy => hall y (List.Mem.tail _ hy))
      dsimp only at ih_par ih_xor ⊢
      let s1 := xs.filter fun i => if hi : i < numCols + 2 then m1 ⟨i, hi⟩ else false
      let s2 := xs.filter fun i => if hi : i < numCols + 2 then m2 ⟨i, hi⟩ else false
      let sd := xs.filter fun i => if hi : i < numCols + 2 then mDiff ⟨i, hi⟩ else false
      change ((sd.length + s1.length + s2.length) % 2 = 0) at ih_par
      change xorSumIndices numCols rowFn sd =
        xorBoolList (xorSumIndices numCols rowFn s1) (xorSumIndices numCols rowFn s2) at ih_xor
      simp only [List.filter, hx, ↓reduceDIte]
      let r := fitBits numCols (rowFn x)
      let X1 := xorSumIndices numCols rowFn s1
      let X2 := xorSumIndices numCols rowFn s2
      have hlr : r.length = numCols := length_fitBits _ _
      have hl1 : X1.length = numCols := length_xorSumIndices _ _ _
      have hl2 : X2.length = numCols := length_xorSumIndices _ _ _
      have add2_mod : ∀ a : Nat, (a + 2) % 2 = a % 2 := fun a => Nat.add_mod_right a 2
      unfold mDiff
      cases b1 : m1 ⟨x, hx⟩ <;> cases b2 : m2 ⟨x, hx⟩
      · exact ⟨ih_par, ih_xor⟩
      · change (((x :: sd).length + s1.length + (x :: s2).length) % 2 = 0) ∧
          xorSumIndices numCols rowFn (x :: sd) =
            xorBoolList X1 (xorSumIndices numCols rowFn (x :: s2))
        simp only [List.length_cons, xorSumIndices]
        refine ⟨by
          have heq : (sd.length + 1) + s1.length + (s2.length + 1) =
              (sd.length + s1.length + s2.length) + 2 := by ring
          rw [heq, add2_mod]; exact ih_par, ?_⟩
        rw [ih_xor]
        change xorBoolList r (xorBoolList X1 X2) = xorBoolList X1 (xorBoolList r X2)
        rw [← xorBoolList_assoc r X1 X2 (hlr.trans hl1.symm) (hl1.trans hl2.symm),
            xorBoolList_comm r X1 (hlr.trans hl1.symm),
            xorBoolList_assoc X1 r X2 (hl1.trans hlr.symm) (hlr.trans hl2.symm)]
      · change (((x :: sd).length + (x :: s1).length + s2.length) % 2 = 0) ∧
          xorSumIndices numCols rowFn (x :: sd) =
            xorBoolList (xorSumIndices numCols rowFn (x :: s1)) X2
        simp only [List.length_cons, xorSumIndices]
        refine ⟨by
          have heq : (sd.length + 1) + (s1.length + 1) + s2.length =
              (sd.length + s1.length + s2.length) + 2 := by ring
          rw [heq, add2_mod]; exact ih_par, ?_⟩
        rw [ih_xor]
        exact (xorBoolList_assoc r X1 X2 (hlr.trans hl1.symm) (hl1.trans hl2.symm)).symm
      · change ((sd.length + (x :: s1).length + (x :: s2).length) % 2 = 0) ∧
          xorSumIndices numCols rowFn sd =
            xorBoolList (xorSumIndices numCols rowFn (x :: s1)) (xorSumIndices numCols rowFn (x :: s2))
        simp only [List.length_cons, xorSumIndices]
        refine ⟨by
          have heq : sd.length + (s1.length + 1) + (s2.length + 1) =
              (sd.length + s1.length + s2.length) + 2 := by ring
          rw [heq, add2_mod]; exact ih_par, ?_⟩
        rw [ih_xor]
        change xorBoolList X1 X2 = xorBoolList (xorBoolList r X1) (xorBoolList r X2)
        have hrr : xorBoolList r r = zeroBits numCols := hlr ▸ xorBoolList_self r
        calc xorBoolList X1 X2
            = xorBoolList (zeroBits numCols) (xorBoolList X1 X2) :=
                (xorBoolList_zero_left numCols _ (length_xorBoolList X1 X2 (hl1.trans hl2.symm) ▸ hl1)).symm
          _ = xorBoolList (xorBoolList r r) (xorBoolList X1 X2) := by rw [hrr]
          _ = xorBoolList r (xorBoolList r (xorBoolList X1 X2)) :=
                xorBoolList_assoc r r _ rfl (hlr.trans (length_xorBoolList X1 X2 (hl1.trans hl2.symm) ▸ hl1).symm)
          _ = xorBoolList r (xorBoolList (xorBoolList r X1) X2) := by
                rw [xorBoolList_assoc r X1 X2 (hlr.trans hl1.symm) (hl1.trans hl2.symm)]
          _ = xorBoolList r (xorBoolList (xorBoolList X1 r) X2) := by
                rw [xorBoolList_comm r X1 (hlr.trans hl1.symm)]
          _ = xorBoolList r (xorBoolList X1 (xorBoolList r X2)) := by
                rw [xorBoolList_assoc X1 r X2 (hl1.trans hlr.symm) (hlr.trans hl2.symm)]
          _ = xorBoolList (xorBoolList r X1) (xorBoolList r X2) :=
                (xorBoolList_assoc r X1 _ (hlr.trans hl1.symm)
                  (hl1.trans (length_xorBoolList r X2 (hlr.trans hl2.symm) ▸ hlr).symm)).symm
  obtain ⟨hpar_eq, hxor_eq⟩ := hfilt_step (List.range (numCols + 2)) (fun _ hi => List.mem_range.mp hi)
  have hpar12 : decide ((idxsOf m1).length % 2 = 1) = decide ((idxsOf m2).length % 2 = 1) := by
    simpa [evalMap] using congrFun heq_map ⟨0, by omega⟩
  have heven : depIdxs.length % 2 = 0 := by
    change ((depIdxs.length + (idxsOf m1).length + (idxsOf m2).length) % 2 = 0) at hpar_eq
    let a1 := (idxsOf m1).length
    let a2 := (idxsOf m2).length
    let ad := depIdxs.length
    change (ad + a1 + a2) % 2 = 0 at hpar_eq
    change decide (a1 % 2 = 1) = decide (a2 % 2 = 1) at hpar12
    by_cases h1 : a1 % 2 = 1
    · rw [decide_eq_true h1] at hpar12
      have h2 : a2 % 2 = 1 := of_decide_eq_true hpar12.symm
      omega
    · rw [decide_eq_false h1] at hpar12
      have h2 : ¬ (a2 % 2 = 1) := of_decide_eq_false hpar12.symm
      omega
  have hsum12 : xorSumIndices numCols rowFn (idxsOf m1) = xorSumIndices numCols rowFn (idxsOf m2) := by
    let Y1 := xorSumIndices numCols rowFn (idxsOf m1)
    let Y2 := xorSumIndices numCols rowFn (idxsOf m2)
    have hlY1 : Y1.length = numCols := length_xorSumIndices _ _ _
    have hlY2 : Y2.length = numCols := length_xorSumIndices _ _ _
    apply List.ext_getElem (hlY1.trans hlY2.symm)
    intro c hc1 hc2
    have hc : c < numCols := hlY1 ▸ hc1
    have hj := congrFun heq_map ⟨c + 1, by omega⟩
    simpa [evalMap] using hj
  have hxor0 : xorSumIndices numCols rowFn depIdxs = zeroBits numCols := by
    change xorSumIndices numCols rowFn ((List.range (numCols + 2)).filter _) = zeroBits numCols
    rw [hxor_eq]
    change xorBoolList (xorSumIndices numCols rowFn (idxsOf m1))
      (xorSumIndices numCols rowFn (idxsOf m2)) = zeroBits numCols
    rw [hsum12]
    have hs := xorBoolList_self (xorSumIndices numCols rowFn (idxsOf m2))
    rwa [length_xorSumIndices] at hs
  have hpos_len : 0 < depIdxs.length := List.length_pos_of_mem hk0_mem
  refine ⟨depIdxs, depIdxs.length / 2, by omega, by omega, hnd, hlt_all, hxor0⟩

/-! ## 5. Unconditional Gate-Cost Helpers & Direct Square Congruence -/

/-- Metavariable-free sequential gate-cost lemma: reduces `(c >>= k).ops ≤ total` to
`(k x).ops ≤ total - b1` for an opaque `x`, preventing any nested `.val` unfolding. -/
theorem bind_ops_sub {α β : Type} {c : Costed α} {k : α → Costed β} {b1 total : Nat}
    (h1 : c.ops ≤ b1) (hb : b1 ≤ total) (h2 : ∀ x, (k x).ops ≤ total - b1) :
    (c >>= k).ops ≤ total := by
  simp only [Costed.monad_bind_ops]
  have := h2 c.val
  omega

theorem bind_ops_add {α β : Type} {c : Costed α} {k : α → Costed β} {b1 b2 : Nat}
    (h1 : c.ops ≤ b1) (h2 : ∀ x, (k x).ops ≤ b2) :
    (c >>= k).ops ≤ b1 + b2 := by
  simp only [Costed.monad_bind_ops]
  have := h2 c.val
  omega

theorem bind_val_any {α β : Type} {P : β → Prop} {c : Costed α} {k : α → Costed β}
    (h : ∀ x, P (k x).val) : P (c >>= k).val :=
  h c.val

theorem bind_val_eq {α β : Type} {P : β → Prop} {c : Costed α} {k : α → Costed β}
    (h : ∀ x, c.val = x → P (k x).val) : P (c >>= k).val :=
  h c.val rfl

theorem bind_val_at {α β : Type} {P : β → Prop} {c : Costed α} {k : α → Costed β}
    (h : P (c >>= k).val) : ∃ x, c.val = x ∧ P (k x).val :=
  ⟨c.val, rfl, h⟩

theorem ops_gcdBits_le (w : Nat) (a b : Bits) :
    (gcdBits w a b).ops ≤ (2 * w + 2) * (3 * (w + 1) * w + 3 * w) := by
  simp only [gcdBits, Costed.monad_bind_ops, Costed.monad_pure_ops, Nat.add_zero]
  exact Costed.ops_repeatN_le (2 * w + 2) _ _ _ (ops_gcdStepBits_le w)

theorem ops_muxBits_le_left (s : Bool) (xs ys : Bits) :
    (muxBits s xs ys).ops ≤ xs.length := by
  induction xs generalizing ys with
  | nil => simp [muxBits]
  | cons x xs ih =>
    cases ys with
    | nil => simp [muxBits]
    | cons y ys =>
      simp only [muxBits, Costed.monad_bind_ops, Costed.monad_pure_ops, muxGate_ops, List.length_cons]
      have h := ih ys
      omega

theorem ops_muxBits_le_right (s : Bool) (xs ys : Bits) :
    (muxBits s xs ys).ops ≤ ys.length := by
  induction xs generalizing ys with
  | nil => simp [muxBits]
  | cons x xs ih =>
    cases ys with
    | nil => simp [muxBits]
    | cons y ys =>
      simp only [muxBits, Costed.monad_bind_ops, Costed.monad_pure_ops, muxGate_ops, List.length_cons]
      have h := ih ys
      omega

theorem ops_muxBits_fitBits_right (w : Nat) (s : Bool) (xs ys : Bits) :
    (muxBits s xs (fitBits w ys)).ops ≤ w := by
  calc (muxBits s xs (fitBits w ys)).ops
      ≤ (fitBits w ys).length := ops_muxBits_le_right s xs (fitBits w ys)
    _ = w := length_fitBits w ys

theorem ops_muxBits_zeroBits_right (w : Nat) (s : Bool) (xs : Bits) :
    (muxBits s xs (zeroBits w)).ops ≤ w := by
  calc (muxBits s xs (zeroBits w)).ops
      ≤ (zeroBits w).length := ops_muxBits_le_right s xs (zeroBits w)
    _ = w := length_zeroBits w

theorem ops_extractFactorW_le (w : Nat) (nBits xBits yBits : Bits) :
    (extractFactorW w nBits xBits yBits).ops ≤ 5 * w + (2 * w + 2) * (3 * (w + 1) * w + 3 * w) := by
  have hl : (subGeBits w xBits yBits).val.1.length = (subGeBits w yBits xBits).val.1.length := by
    simp [length_subGeBits]
  have habs : (absDiffBits w xBits yBits).ops = 5 * w := by
    simp only [absDiffBits, Costed.monad_bind_ops, ops_subGeBits, ops_muxBits _ _ _ hl, length_subGeBits]
    omega
  simp only [extractFactorW, Costed.monad_bind_ops, habs]
  have hg := ops_gcdBits_le w (absDiffBits w xBits yBits).val nBits
  omega

theorem ops_selectBaseMPolyFullW_le (w mw : Nat) (nBits mBits : Bits) :
    (selectBaseMPolyFullW w mw nBits mBits).ops ≤ 18 * (mw + 1) * w := by
  unfold selectBaseMPolyFullW
  dsimp only
  apply Nat.le_trans
  · apply bind_ops_add (ops_divModBits_le w mw _ _); intro qr1
    apply bind_ops_add (ops_divModBits_le w mw _ _); intro qr2
    apply bind_ops_add (ops_divModBits_le w mw _ _); intro qr3
    apply bind_ops_add (ops_divModBits_le w mw _ _); intro qr4
    apply bind_ops_add (ops_divModBits_le w mw _ _); intro qr5
    apply bind_ops_add (ops_divModBits_le w mw _ _); intro _
    exact Nat.le_refl 0
  · have : 18 * (mw + 1) * w = 6 * (3 * (mw + 1) * w) := by ring
    omega

theorem ops_forceHiEvenStepCosted_le (cw : Nat) (mBits hi lo : Bits) :
    (forceHiEvenStepCosted cw mBits hi lo).ops ≤ 5 * cw := by
  have hl1 : (subGeBits cw hi (toBits cw 1)).val.1.length = (fitBits cw hi).length := by
    simp [length_subGeBits]
  have hl2 : (addBits cw lo mBits).val.1.length = (fitBits cw lo).length := by
    simp [length_addBits]
  simp only [forceHiEvenStepCosted, Costed.monad_bind_ops, Costed.monad_pure_ops,
    ops_subGeBits, ops_addBits, ops_muxBits _ _ _ hl1, ops_muxBits _ _ _ hl2,
    length_subGeBits, length_addBits]
  omega

theorem ops_selectIrredPolyCostedW_le (w mw cw : Nat) (nBits mBits mCw m2Cw oneCw twoCw : Bits) :
    (selectIrredPolyCostedW w mw cw nBits mBits mCw m2Cw oneCw twoCw).ops ≤
      18 * (mw + 1) * w + 33 * cw + 2 := by
  unfold selectIrredPolyCostedW
  dsimp only
  apply Nat.le_trans
  · apply bind_ops_add (ops_selectBaseMPolyFullW_le w mw nBits mBits); intro c
    apply bind_ops_add (Nat.le_of_eq (ops_subGeBits cw c.2.2.2.2.2.2 twoCw)); intro d6
    apply bind_ops_add (Nat.le_of_eq (ops_addBits cw c.2.2.2.2.2.1 m2Cw)); intro d5
    apply bind_ops_add (Nat.le_of_eq (notGate_ops _)); intro d6Even
    apply bind_ops_add (Nat.le_of_eq (ops_subGeBits cw d6.1 oneCw)); intro d6Dec
    apply bind_ops_add (Nat.le_of_eq (ops_addBits cw d5.1 mCw)); intro d5Inc
    apply bind_ops_add (ops_muxBits_fitBits_right cw d6Even d6Dec.1 d6.1); intro _
    apply bind_ops_add (ops_muxBits_fitBits_right cw d6Even d5Inc.1 d5.1); intro e5
    apply bind_ops_add (Nat.le_of_eq (notGate_ops _)); intro e5Even
    apply bind_ops_add (Nat.le_of_eq (ops_subGeBits cw e5 oneCw)); intro e5Dec
    apply bind_ops_add (Nat.le_of_eq (ops_addBits cw c.2.2.2.2.1 mCw)); intro c4Inc
    apply bind_ops_add (ops_muxBits_fitBits_right cw e5Even e5Dec.1 e5); intro _
    apply bind_ops_add (ops_muxBits_fitBits_right cw e5Even c4Inc.1 c.2.2.2.2.1); intro e4
    apply bind_ops_add (ops_forceHiEvenStepCosted_le cw mCw e4 c.2.2.2.1); intro p4
    apply bind_ops_add (ops_forceHiEvenStepCosted_le cw mCw p4.2 c.2.2.1); intro p3
    apply bind_ops_add (ops_forceHiEvenStepCosted_le cw mCw p3.2 c.2.1); intro p2
    apply bind_ops_add (ops_forceHiEvenStepCosted_le cw mCw p2.2 c.1); intro _
    exact Nat.le_refl 0
  · omega

theorem ops_selectIrredPolyCosted_le (nBits : Bits) :
    (selectIrredPolyCosted nBits).ops ≤ 11000000 :=
  Nat.le_trans (ops_selectIrredPolyCostedW_le 2048 293 300 nBits _ _ _ _ _) (by decide)

/-- Direct GNFS congruence of squares (`∏ (f_6 a - b y) ≡ Γ(y)^2 (mod f̂(y))`, without `f̂'(y)^2` factor). -/
theorem gnfs_square_congruence_direct {N : Nat} (P : GNFSPolyPair N) (rels : List (Int × Int))
    (h : Nat) (hlen : rels.length = 2 * h)
    (U : Int) (Gamma : ZPoly)
    (hrat_sq : prodRatVals P rels = U * U)
    (halg_sq : ZPolyCongrMod (monicHatPoly P) (prodAlgPolys P rels) (zPolyMul Gamma Gamma)) :
    let X := P.g1 ^ h * evalZPoly Gamma (P.f6 * P.m)
    let Y := P.f6 ^ h * U
    (N : Int) ∣ (X * X - Y * Y) := by
  rcases halg_sq with ⟨Q, hQ⟩
  have hQ_at := hQ (P.f6 * P.m)
  simp only [evalZPoly_mul] at hQ_at
  rcases eval_monicHatPoly_root P with ⟨kH, hkH⟩
  have hdvd_hom := eval_prodAlgPolys_mod_N P rels
  rw [hlen, hrat_sq, Nat.two_mul, pow_add, pow_add] at hdvd_hom
  rcases hdvd_hom with ⟨kR, hkR⟩
  refine ⟨kR - P.g1 ^ h * P.g1 ^ h * (kH * evalZPoly Q (P.f6 * P.m)), ?_⟩
  dsimp only
  linear_combination hkR - P.g1 ^ h * P.g1 ^ h * hQ_at -
    P.g1 ^ h * P.g1 ^ h * evalZPoly Q (P.f6 * P.m) * hkH


end V3.GNFS
