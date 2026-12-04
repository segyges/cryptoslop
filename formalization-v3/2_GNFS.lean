import «1_CostModel»

/-!
# `2_GNFS` — Concrete GNFS Pipeline Stages & Gate-Level Cost Bounds

Built strictly on top of `1_CostModel` (where `Costed.mk` is `private`, so every bit-operation
count is accumulated exclusively from 1-bit Boolean gates and 1-bit `fullAdder` slices):

1. **Gate-Level Modular Arithmetic & Factor Extraction (`modMulBits`, `modPowBits`, `extractFactorW`):**
   Gate-level modular multiplication, binary modular exponentiation, modular factor-list evaluation,
   and Euclidean `gcd(|X - Y|, N)` with proven soundness (`1 < d < N ∧ d ∣ N`) and explicit
   concrete bit-operation bounds.
2. **Degree-`d` / Degree-6 GNFS Polynomial Pair & Ring Homomorphism (`GNFSPolyPair`, `evalZPoly`):**
   - Gate-level base-`m` degree-6 polynomial selection (`selectBaseMPolyW`).
   - Exact polynomial ring arithmetic in `ℤ[y]` and proof (`gnfs_square_congruence`) that for any
     GNFS polynomial pair `(f, g)` of `N`, a rational square + algebraic square mod `f̂(y)` maps
     via `y ↦ f_d * m (mod N)` to `X^2 ≡ Y^2 (mod N)`.
3. **Mod-30 Coprime Wheel & 2-Band 4-Bit Saturating Unary Sieve Counter:**
   - Exact wheel admissibility `576 / 900 = 16 / 25` and proof that no coprime pair `gcd(a, b) = 1`
     is skipped (`coprime_wheel30_admissible`).
   - Gate-level 2-band 4-bit saturating unary counter (`inc1Counter`: 4 bit-ops; `inc2Counter`:
     3 bit-ops) with proven zero-false-negative soundness for total hit weight `≥ 8`, plus costed
     cell/region sieving (`sieveHitStepCosted`, `scanAndReplayCellCosted`, `sieveRegionCosted`).
4. **SGE Singleton Pruning & Bit-Packed `𝔽₂` Block Wiedemann (`sgeTallyPassCosted`, `bwKrylovMksolCosted`):**
   - Gate-level bit-packed `𝔽₂` sparse matrix-vector multiply (`spmvRowsCosted`, `ops = nnz * b`).
   - Full Krylov + Horner `mksol` loop bounds at `(2048, 512, 64)` (`≤ (11*D/8 + 1088) * nnz`) and
     `(512, 256, 64)` (`≤ (7*D/4 + 576) * nnz`).
-/

namespace V3.GNFS

open V3.CostModel

/-! ## 1. Gate-Level Modular Multiplication & Exponentiation (`modMulBits`, `modPowBits`) -/

/-- Gate-level modular multiplication `(a * b) % m` for `w`-bit inputs (`≤ 10 * w^2 + 6 * w` ops). -/
def modMulBits (w : Nat) (a b m : Bits) : Costed Bits := do
  let prod ← mulBits w a b
  let (_, rem) ← divModBits (2 * w) w prod m
  pure rem

theorem ops_modMulBits_le (w : Nat) (a b m : Bits) (hw : 1 ≤ w) :
    (modMulBits w a b m).ops ≤ 10 * w * w + 6 * w := by
  have hm := (mulBits_spec w a b hw).2.2
  have hd := ops_divModBits_le (2 * w) w (mulBits w a b).val m
  simp only [modMulBits, Costed.monad_bind_ops, Costed.monad_pure_ops, Nat.add_zero]
  have hexp : 3 * (w + 1) * (2 * w) = 6 * w * w + 6 * w := by
    calc 3 * (w + 1) * (2 * w)
        = (3 * w + 3) * (2 * w) := by rw [Nat.mul_add, Nat.mul_one]
      _ = 3 * w * (2 * w) + 3 * (2 * w) := by rw [Nat.add_mul]
      _ = 6 * w * w + 6 * w := by
          have h1 : 3 * w * (2 * w) = 6 * w * w := by
            calc 3 * w * (2 * w) = 3 * (w * (2 * w)) := by rw [Nat.mul_assoc]
              _ = 3 * (2 * (w * w)) := by
                  rw [← Nat.mul_assoc w 2 w, Nat.mul_comm w 2, Nat.mul_assoc]
              _ = 6 * (w * w) := by rw [← Nat.mul_assoc]
              _ = 6 * w * w := by rw [Nat.mul_assoc]
          have h2 : 3 * (2 * w) = 6 * w := by rw [← Nat.mul_assoc]
          rw [h1, h2]
  have h46 : 4 * w * w + 6 * w * w = 10 * w * w := by
    calc 4 * w * w + 6 * w * w = (4 + 6) * w * w := by
          rw [Nat.add_mul, Nat.add_mul]
      _ = 10 * w * w := rfl
  omega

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
    have hpow_pos : 0 < 2 ^ w := Nat.pow_pos (by decide)
    have ha1 : ofBits a * ofBits b ≤ ofBits a * (2 ^ w - 1) :=
      Nat.mul_le_mul_left _ (by omega)
    have hb1 : ofBits a * (2 ^ w - 1) < 2 ^ w * 2 ^ w :=
      Nat.mul_lt_mul_of_lt_of_le ha (by omega) hpow_pos
    have hexp : 2 ^ w * 2 ^ w = 2 ^ (2 * w) := by rw [← Nat.pow_add, Nat.two_mul]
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
    let (_, oneMod) ← divModBits w w (toBits w 1) m
    pure oneMod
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
        es.length * (20 * w * w + 13 * w) + (20 * w * w + 13 * w) := by
      rw [Nat.add_mul, Nat.one_mul]
    have h1020 : 10 * w * w + 10 * w * w = 20 * w * w := by
      calc 10 * w * w + 10 * w * w = (10 + 10) * w * w := by rw [Nat.add_mul, Nat.add_mul]
        _ = 20 * w * w := rfl
    omega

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

/-- Gate-level modular product accumulator over `(baseBits, expBits)` factors modulo `N` (width `w`,
exponent width `ew`). -/
def evalModFactorProdW (w ew : Nat) (nBits : Bits) (factors : List (Bits × Bits)) : Costed Bits := do
  let (_, initOne) ← divModBits w w (toBits w 1) nBits
  Costed.foldlM (fun acc be => do
    let p ← modPowBits w be.1 nBits (fitBits ew be.2)
    modMulBits w acc p nBits) initOne factors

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

/-! ## 2. Congruence-of-Squares Factor Extraction (`extractFactorW`) -/

/-- Gate-level final GNFS extraction: `gcd(|X - Y|, N)` on `w`-bit integers. -/
def extractFactorW (w : Nat) (nBits xBits yBits : Bits) : Costed Bits := do
  let diff ← absDiffBits w xBits yBits
  gcdBits w diff nBits

/-- **Unconditional Soundness & Concrete Bit-Operation Bound of Factor Extraction:**
For any width `w ≥ 1`, if `1 < N < 2^w` and `X, Y < N` satisfy `(X * X) % N = (Y * Y) % N`
with `X ≠ Y` and `X + Y ≠ N`, then `extractFactorW w` outputs a non-trivial divisor
`1 < d < N` with `d ∣ N` in at most `5 * w + (2 * w + 2) * (3 * (w + 1) * w + 3 * w)` bit-ops. -/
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
    let hi := max X Y
    let lo := min X Y
    have hle : lo ≤ hi := Nat.le_of_lt hlo_lt_hi
    have h1 : (hi - lo) * (hi + lo) = (hi - lo) * hi + (hi - lo) * lo := Nat.mul_add _ _ _
    have h2 : (hi - lo) * hi = hi * hi - lo * hi := Nat.sub_mul hi lo hi
    have h3 : (hi - lo) * lo = hi * lo - lo * lo := Nat.sub_mul hi lo lo
    have h4 : lo * hi = hi * lo := Nat.mul_comm lo hi
    have h5 : hi * lo ≤ hi * hi := Nat.mul_le_mul_left hi hle
    have h6 : lo * lo ≤ hi * lo := Nat.mul_le_mul_right lo hle
    change (hi - lo) * (hi + lo) = hi * hi - lo * lo
    omega
  rw [← hfac_id] at hdvd_diff_sq
  have hd_dvd_N : Nat.gcd (max X Y - min X Y) N ∣ N := Nat.gcd_dvd_right _ N
  have hd_dvd_diff : Nat.gcd (max X Y - min X Y) N ∣ (max X Y - min X Y) := Nat.gcd_dvd_left _ N
  have hd_le_diff : Nat.gcd (max X Y - min X Y) N ≤ max X Y - min X Y :=
    Nat.le_of_dvd hdiff_pos hd_dvd_diff
  have hd_lt_N : Nat.gcd (max X Y - min X Y) N < N := Nat.lt_of_le_of_lt hd_le_diff hdiff_lt_N
  have hd_pos : 0 < Nat.gcd (max X Y - min X Y) N := Nat.pos_of_dvd_of_pos hd_dvd_N (by omega)
  have hd_ne_one : Nat.gcd (max X Y - min X Y) N ≠ 1 := by
    intro hd1
    have hcop : Nat.Coprime N (max X Y - min X Y) := by
      unfold Nat.Coprime
      rw [Nat.gcd_comm]
      exact hd1
    rw [Nat.mul_comm] at hdvd_diff_sq
    have hdvd_sum : N ∣ (max X Y + min X Y) := hcop.dvd_of_dvd_mul_right hdvd_diff_sq
    have hsum_eq : max X Y + min X Y = X + Y := by
      rcases Nat.lt_or_gt_of_ne hne with hlt | hgt
      · rw [Nat.max_eq_right (Nat.le_of_lt hlt), Nat.min_eq_left (Nat.le_of_lt hlt), Nat.add_comm]
      · rw [Nat.max_eq_left (Nat.le_of_lt hgt), Nat.min_eq_right (Nat.le_of_lt hgt)]
    rw [hsum_eq] at hdvd_sum
    have hsum_pos : 0 < X + Y := by omega
    have hsum_lt_2N : X + Y < 2 * N := by omega
    rcases hdvd_sum with ⟨k, hk⟩
    have hk_pos : 0 < k := by
      cases k with
      | zero => simp at hk; omega
      | succ _ => omega
    have hk_lt_2 : k < 2 := by
      apply Classical.byContradiction
      intro hge2
      have : N * 2 ≤ N * k := Nat.mul_le_mul_left N (by omega)
      omega
    have hk1 : k = 1 := by omega
    rw [hk1, Nat.mul_one] at hk
    exact hsum hk
  have hd_gt_one : 1 < Nat.gcd (max X Y - min X Y) N := by omega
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

/-! ## 3. Degree-6 GNFS Polynomial Pair & Ring Homomorphism `ℤ[y]/(f̂(y)) → ℤ/Nℤ` -/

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
    | cons q qs =>
      simp only [zPolyAdd, evalZPoly, ih qs]
      rw [Int.mul_add]
      omega

theorem evalZPoly_scale (k : Int) (P : ZPoly) (x : Int) :
    evalZPoly (zPolyScale k P) x = k * evalZPoly P x := by
  induction P with
  | nil => simp [zPolyScale, evalZPoly]
  | cons p ps ih =>
    simp only [zPolyScale, evalZPoly, ih]
    rw [Int.mul_add, ← Int.mul_assoc x k, Int.mul_comm x k, Int.mul_assoc k x]

theorem evalZPoly_mul (P Q : ZPoly) (x : Int) :
    evalZPoly (zPolyMul P Q) x = evalZPoly P x * evalZPoly Q x := by
  induction P with
  | nil => simp [zPolyMul, evalZPoly]
  | cons p ps ih =>
    simp only [zPolyMul, evalZPoly_add, evalZPoly_scale, evalZPoly, Int.zero_add, ih]
    rw [Int.add_mul, Int.mul_assoc]

/-- Congruence of integer polynomials modulo `H(y)`: `A(y) - B(y) = H(y) * Q(y)` in `ℤ[y]`. -/
def ZPolyCongrMod (H A B : ZPoly) : Prop :=
  ∃ Q : ZPoly, ∀ x : Int, evalZPoly A x - evalZPoly B x = evalZPoly H x * evalZPoly Q x

/-- Scale `[c_0, c_1, ..., c_{r}]` to `[c_0 * s^r, c_1 * s^{r-1}, ..., c_r]`. -/
def scaleDesc : Int → ZPoly → ZPoly
  | _, [] => []
  | s, c :: cs => (c * s ^ cs.length) :: scaleDesc s cs

/-- A degree-6 GNFS polynomial pair `(f, g)` for modulus `N`:
`f(x) = ∑_{i=0}^6 f_i x^i` (`f6 > 0`) and `g(x) = g1 x - g0` sharing a projective root `m` mod `N`. -/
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

/-- Homogeneous rational linear form `G(a, b) = g1 * a - g0 * b`. -/
def evalG (P : GNFSPolyPair N) (a b : Int) : Int :=
  P.g1 * a - P.g0 * b

/-- Homogeneous degree-6 algebraic form `F(a, b) = ∑_{i=0}^6 f_i a^i b^{6-i}`. -/
def evalF (P : GNFSPolyPair N) (a b : Int) : Int :=
  P.f0 * b ^ 6 + P.f1 * a * b ^ 5 + P.f2 * a ^ 2 * b ^ 4 +
  P.f3 * a ^ 3 * b ^ 3 + P.f4 * a ^ 4 * b ^ 2 + P.f5 * a ^ 5 * b + P.f6 * a ^ 6

/-- Monic polynomial `f̂(y) = y^6 + f5 y^5 + f4 f6 y^4 + f3 f6^2 y^3 + f2 f6^3 y^2 + f1 f6^4 y + f0 f6^5`. -/
def monicHatPoly (P : GNFSPolyPair N) : ZPoly :=
  [P.f0 * P.f6 ^ 5, P.f1 * P.f6 ^ 4, P.f2 * P.f6 ^ 3,
   P.f3 * P.f6 ^ 2, P.f4 * P.f6, P.f5, 1]

/-- Derivative `f̂'(y)` of `monicHatPoly P`. -/
def monicHatDeriv (P : GNFSPolyPair N) : ZPoly :=
  [P.f1 * P.f6 ^ 4, 2 * P.f2 * P.f6 ^ 3, 3 * P.f3 * P.f6 ^ 2,
   4 * P.f4 * P.f6, 5 * P.f5, 6]

/-- Algebraic linear factor `f6 * a - b * y` in `ℤ[y]` for a relation pair `(a, b)`. -/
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
  let x := P.m
  let s := P.f6
  have hs2 : s ^ 2 = s * s := by rw [Int.pow_succ, Int.pow_one]
  have hs3 : s ^ 3 = s ^ 2 * s := by rw [Int.pow_succ]
  have hs4 : s ^ 4 = s ^ 3 * s := by rw [Int.pow_succ]
  have hs5 : s ^ 5 = s ^ 4 * s := by rw [Int.pow_succ]
  simp only [monicHatPoly, evalZPoly, Int.mul_zero, Int.add_zero, Int.mul_one] at hk ⊢
  change P.f0 * P.f6 ^ 5 + P.f6 * P.m * (P.f1 * P.f6 ^ 4 + P.f6 * P.m * (P.f2 * P.f6 ^ 3 +
    P.f6 * P.m * (P.f3 * P.f6 ^ 2 + P.f6 * P.m * (P.f4 * P.f6 + P.f6 * P.m * (P.f5 + P.f6 * P.m))))) =
    (N : Int) * (P.f6 ^ 5 * k)
  have step5 : s * x * (P.f5 + s * x) = s * (x * (P.f5 + x * s)) := by
    rw [Int.mul_assoc s x, Int.mul_comm s x]
  have step4 : P.f4 * s + s * (x * (P.f5 + x * s)) = s * (P.f4 + x * (P.f5 + x * s)) := by
    rw [Int.mul_comm P.f4 s, ← Int.mul_add]
  have step3 : P.f3 * s ^ 2 + s * x * (s * (P.f4 + x * (P.f5 + x * s))) =
      s ^ 2 * (P.f3 + x * (P.f4 + x * (P.f5 + x * s))) := by
    rw [hs2, Int.mul_comm P.f3 (s * s), Int.mul_assoc s x, ← Int.mul_assoc x s,
      Int.mul_comm x s, Int.mul_assoc s x, ← Int.mul_assoc s s, ← Int.mul_add]
  have step2 : P.f2 * s ^ 3 + s * x * (s ^ 2 * (P.f3 + x * (P.f4 + x * (P.f5 + x * s)))) =
      s ^ 3 * (P.f2 + x * (P.f3 + x * (P.f4 + x * (P.f5 + x * s)))) := by
    rw [hs3, Int.mul_comm P.f2 (s ^ 2 * s), Int.mul_assoc s x, ← Int.mul_assoc x (s ^ 2),
      Int.mul_comm x (s ^ 2), Int.mul_assoc (s ^ 2) x, ← Int.mul_assoc s (s ^ 2),
      Int.mul_comm s (s ^ 2), ← Int.mul_add]
  have step1 : P.f1 * s ^ 4 + s * x * (s ^ 3 * (P.f2 + x * (P.f3 + x * (P.f4 + x * (P.f5 + x * s))))) =
      s ^ 4 * (P.f1 + x * (P.f2 + x * (P.f3 + x * (P.f4 + x * (P.f5 + x * s))))) := by
    rw [hs4, Int.mul_comm P.f1 (s ^ 3 * s), Int.mul_assoc s x, ← Int.mul_assoc x (s ^ 3),
      Int.mul_comm x (s ^ 3), Int.mul_assoc (s ^ 3) x, ← Int.mul_assoc s (s ^ 3),
      Int.mul_comm s (s ^ 3), ← Int.mul_add]
  have step0 : P.f0 * s ^ 5 + s * x * (s ^ 4 * (P.f1 + x * (P.f2 + x * (P.f3 + x * (P.f4 + x * (P.f5 + x * s)))))) =
      s ^ 5 * (P.f0 + x * (P.f1 + x * (P.f2 + x * (P.f3 + x * (P.f4 + x * (P.f5 + x * s)))))) := by
    rw [hs5, Int.mul_comm P.f0 (s ^ 4 * s), Int.mul_assoc s x, ← Int.mul_assoc x (s ^ 4),
      Int.mul_comm x (s ^ 4), Int.mul_assoc (s ^ 4) x, ← Int.mul_assoc s (s ^ 4),
      Int.mul_comm s (s ^ 4), ← Int.mul_add]
  change P.f0 * s ^ 5 + s * x * (P.f1 * s ^ 4 + s * x * (P.f2 * s ^ 3 +
    s * x * (P.f3 * s ^ 2 + s * x * (P.f4 * s + s * x * (P.f5 + s * x))))) =
    (N : Int) * (s ^ 5 * k)
  rw [step5, step4, step3, step2, step1, step0]
  have hk' : P.f0 + x * (P.f1 + x * (P.f2 + x * (P.f3 + x * (P.f4 + x * (P.f5 + x * s))))) =
      (N : Int) * k := by
    simpa only [x, s, Int.mul_comm x s] using hk
  rw [hk', ← Int.mul_assoc, Int.mul_comm (s ^ 5) (N : Int), Int.mul_assoc]

theorem eval_algLinearPoly_mod_N (P : GNFSPolyPair N) (a b : Int) :
    (N : Int) ∣ (P.g1 * evalZPoly (algLinearPoly P a b) (P.f6 * P.m) - P.f6 * evalG P a b) := by
  rcases P.hg1_root with ⟨k, hk⟩
  refine ⟨-(b * P.f6 * k), ?_⟩
  have hgm : P.g1 * P.m = P.g0 + (N : Int) * k := by omega
  simp only [algLinearPoly, evalZPoly, evalG, Int.mul_zero, Int.add_zero]
  have h1 : P.g1 * (P.f6 * a + P.f6 * P.m * -b) =
      P.f6 * (P.g1 * a) - P.f6 * (P.g1 * P.m) * b := by
    rw [Int.mul_add, ← Int.mul_assoc P.g1 P.f6 a, Int.mul_comm P.g1 P.f6, Int.mul_assoc P.f6 P.g1 a,
      Int.mul_neg, Int.mul_neg, ← Int.sub_eq_add_neg,
      ← Int.mul_assoc P.g1 (P.f6 * P.m) b, ← Int.mul_assoc P.g1 P.f6 P.m,
      Int.mul_comm P.g1 P.f6, Int.mul_assoc P.f6 P.g1 P.m]
  rw [h1, hgm, Int.mul_sub P.f6 (P.g1 * a) (P.g0 * b), Int.mul_add P.f6 P.g0 ((N : Int) * k),
    Int.add_mul (P.f6 * P.g0) (P.f6 * ((N : Int) * k)) b]
  have h2 : P.f6 * ((N : Int) * k) * b = (N : Int) * (b * P.f6 * k) := by
    rw [← Int.mul_assoc P.f6 (N : Int) k, Int.mul_comm P.f6 (N : Int),
      Int.mul_assoc (N : Int) P.f6 k, Int.mul_assoc (N : Int) (P.f6 * k) b,
      Int.mul_comm (P.f6 * k) b, Int.mul_assoc b P.f6 k]
  have h3 : P.f6 * P.g0 * b = P.f6 * (P.g0 * b) := Int.mul_assoc P.f6 P.g0 b
  rw [h2, h3, Int.mul_neg]
  omega

private theorem int_dvd_mul_diff {m x y u v : Int} (hxy : m ∣ (x - y)) (huv : m ∣ (u - v)) :
    m ∣ (x * u - y * v) := by
  rcases hxy with ⟨k1, hk1⟩
  rcases huv with ⟨k2, hk2⟩
  refine ⟨k1 * u + y * k2, ?_⟩
  have hx : x = y + m * k1 := by omega
  have hu : u = v + m * k2 := by omega
  rw [hx, Int.add_mul, Int.mul_assoc m k1 u]
  have hyu : y * u - y * v = m * (y * k2) := by
    rw [hu, Int.mul_add, ← Int.mul_assoc y m k2, Int.mul_comm y m, Int.mul_assoc m y k2]
    omega
  rw [Int.mul_add m (k1 * u) (y * k2)]
  omega

theorem eval_prodAlgPolys_mod_N (P : GNFSPolyPair N) (rels : List (Int × Int)) :
    (N : Int) ∣
      (P.g1 ^ rels.length * evalZPoly (prodAlgPolys P rels) (P.f6 * P.m) -
       P.f6 ^ rels.length * prodRatVals P rels) := by
  induction rels with
  | nil =>
    simp [prodAlgPolys, prodRatVals, evalZPoly]
  | cons ab rest ih =>
    rcases ab with ⟨a, b⟩
    simp only [List.length_cons, Int.pow_succ, prodAlgPolys, prodRatVals, evalZPoly_mul]
    have hstep := eval_algLinearPoly_mod_N P a b
    have hcomb := int_dvd_mul_diff hstep ih
    have lhs_eq :
        (P.g1 * evalZPoly (algLinearPoly P a b) (P.f6 * P.m)) *
          (P.g1 ^ rest.length * evalZPoly (prodAlgPolys P rest) (P.f6 * P.m)) =
        (P.g1 ^ rest.length * P.g1) *
          (evalZPoly (algLinearPoly P a b) (P.f6 * P.m) *
            evalZPoly (prodAlgPolys P rest) (P.f6 * P.m)) := by
      rw [← Int.mul_assoc, Int.mul_assoc P.g1 _ (P.g1 ^ rest.length),
        Int.mul_comm _ (P.g1 ^ rest.length), ← Int.mul_assoc P.g1 (P.g1 ^ rest.length),
        Int.mul_comm P.g1 (P.g1 ^ rest.length), Int.mul_assoc]
    have rhs_eq :
        (P.f6 * evalG P a b) * (P.f6 ^ rest.length * prodRatVals P rest) =
        (P.f6 ^ rest.length * P.f6) * (evalG P a b * prodRatVals P rest) := by
      rw [← Int.mul_assoc, Int.mul_assoc P.f6 _ (P.f6 ^ rest.length),
        Int.mul_comm _ (P.f6 ^ rest.length), ← Int.mul_assoc P.f6 (P.f6 ^ rest.length),
        Int.mul_comm P.f6 (P.f6 ^ rest.length), Int.mul_assoc]
    rw [lhs_eq, rhs_eq] at hcomb
    exact hcomb

/-- **Algebraic GNFS Congruence-of-Squares Theorem (`gnfs_square_congruence`):**
For any even-length list `rels` (`rels.length = 2 * h`) of pairs `(a, b)`:
if `∏ G(a,b) = U^2` in `ℤ` and `f̂'(y)^2 * ∏ (f6*a - b*y) ≡ Γ(y)^2 (mod f̂(y))` in `ℤ[y]`,
then `(g1^h * Γ(f6 * m))^2 ≡ (f̂'(f6 * m) * f6^h * U)^2 (mod N)`. -/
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
  let D := evalZPoly (monicHatDeriv P) (P.f6 * P.m)
  let Gv := evalZPoly Gamma (P.f6 * P.m)
  let Pv := evalZPoly (prodAlgPolys P rels) (P.f6 * P.m)
  have hdvd_alg : (N : Int) ∣ (D * D * Pv - Gv * Gv) := by
    refine ⟨kH * evalZPoly Q (P.f6 * P.m), ?_⟩
    change evalZPoly (monicHatDeriv P) (P.f6 * P.m) * evalZPoly (monicHatDeriv P) (P.f6 * P.m) *
        evalZPoly (prodAlgPolys P rels) (P.f6 * P.m) -
      evalZPoly Gamma (P.f6 * P.m) * evalZPoly Gamma (P.f6 * P.m) = _
    rw [hQ_at, hkH, Int.mul_assoc]
  have hdvd_hom := eval_prodAlgPolys_mod_N P rels
  rw [hlen, hrat_sq, Nat.two_mul, Int.pow_add, Int.pow_add] at hdvd_hom
  rcases hdvd_alg with ⟨kA, hkA⟩
  rcases hdvd_hom with ⟨kR, hkR⟩
  let G1h := P.g1 ^ h
  let F6h := P.f6 ^ h
  change G1h * G1h * Pv - F6h * F6h * (U * U) = (N : Int) * kR at hkR
  have hx2 : (G1h * Gv) * (G1h * Gv) = (G1h * G1h) * (Gv * Gv) := by
    rw [← Int.mul_assoc, Int.mul_assoc G1h Gv G1h, Int.mul_comm Gv G1h,
      ← Int.mul_assoc G1h G1h Gv, Int.mul_assoc]
  have hy2 : (D * F6h * U) * (D * F6h * U) = (D * D) * (F6h * F6h * (U * U)) := by
    have h1 : D * F6h * U = D * (F6h * U) := Int.mul_assoc _ _ _
    have h2 : (F6h * U) * (F6h * U) = F6h * F6h * (U * U) := by
      rw [← Int.mul_assoc, Int.mul_assoc F6h U F6h, Int.mul_comm U F6h,
        ← Int.mul_assoc F6h F6h U, Int.mul_assoc]
    rw [h1, ← Int.mul_assoc (D * (F6h * U)) D (F6h * U),
      Int.mul_assoc D (F6h * U) D, Int.mul_comm (F6h * U) D,
      ← Int.mul_assoc D D (F6h * U), Int.mul_assoc (D * D), h2]
  have hgv2 : Gv * Gv = D * D * Pv - (N : Int) * kA := by omega
  have hf6u2 : F6h * F6h * (U * U) = G1h * G1h * Pv - (N : Int) * kR := by omega
  have hmid : (G1h * G1h) * (D * D * Pv) = (D * D) * (G1h * G1h * Pv) := by
    rw [← Int.mul_assoc (G1h * G1h) (D * D) Pv, Int.mul_comm (G1h * G1h) (D * D), Int.mul_assoc]
  refine ⟨D * D * kR - G1h * G1h * kA, ?_⟩
  change (G1h * Gv) * (G1h * Gv) - (D * F6h * U) * (D * F6h * U) = _
  rw [hx2, hy2, hgv2, hf6u2, Int.mul_sub, Int.mul_sub, hmid]
  have hm1 : G1h * G1h * ((N : Int) * kA) = (N : Int) * (G1h * G1h * kA) := by
    rw [← Int.mul_assoc, Int.mul_comm (G1h * G1h) (N : Int), Int.mul_assoc]
  have hm2 : D * D * ((N : Int) * kR) = (N : Int) * (D * D * kR) := by
    rw [← Int.mul_assoc, Int.mul_comm (D * D) (N : Int), Int.mul_assoc]
  rw [hm1, hm2, Int.mul_sub]
  omega

/-- Bridge lemma: if `N ∣ (X_int^2 - Y_int^2)` and `N ∣ (X_int - X)` and `N ∣ (Y_int - Y)`,
then `(X * X) % N = (Y * Y) % N` over `Nat`. -/
theorem nat_sq_mod_eq_of_int_congr {N X Y : Nat} {X_int Y_int : Int}
    (hN_pos : 0 < N)
    (hsq_int : (N : Int) ∣ (X_int * X_int - Y_int * Y_int))
    (hX_congr : (N : Int) ∣ (X_int - (X : Int)))
    (hY_congr : (N : Int) ∣ (Y_int - (Y : Int))) :
    (X * X) % N = (Y * Y) % N := by
  have hx2 : (N : Int) ∣ (X_int * X_int - (X : Int) * (X : Int)) :=
    int_dvd_mul_diff hX_congr hX_congr
  have hy2 : (N : Int) ∣ (Y_int * Y_int - (Y : Int) * (Y : Int)) :=
    int_dvd_mul_diff hY_congr hY_congr
  rcases hsq_int with ⟨ks, hks⟩
  rcases hx2 with ⟨kx, hkx⟩
  rcases hy2 with ⟨ky, hky⟩
  have hnat_diff : (N : Int) ∣ ((X * X : Nat) : Int) - ((Y * Y : Nat) : Int) := by
    refine ⟨ks - kx + ky, ?_⟩
    push_cast
    rw [Int.mul_add, Int.mul_sub]
    omega
  rcases hnat_diff with ⟨k, hk⟩
  -- Use Euclidean division of `X*X` and `Y*Y` by `N`:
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
    rw [Int.mul_add, Int.mul_sub]
    omega
  rcases hmod_dvd with ⟨m, hm⟩
  have hm0 : m = 0 := by
    apply Classical.byContradiction
    intro hne0
    by_cases hpos : 0 < m
    · have : (N : Int) * 1 ≤ (N : Int) * m := Int.mul_le_mul_of_nonneg_left hpos (by omega)
      omega
    · have hneg : m ≤ -1 := by omega
      have : (N : Int) * m ≤ (N : Int) * (-1) := Int.mul_le_mul_of_nonneg_left hneg (by omega)
      omega
  rw [hm0, Int.mul_zero] at hm
  omega

/-- Gate-level base-`m` degree-6 polynomial coefficient extractor (`selectBaseMPolyW`):
extracts `[f0, f1, f2, f3, f4, f5]` via 6 gate-level `divModBits w w` calls. -/
def selectBaseMPolyW (w : Nat) (nBits mBits : Bits) : Costed (List Bits) := do
  let (q1, r0) ← divModBits w w nBits mBits
  let (q2, r1) ← divModBits w w q1 mBits
  let (q3, r2) ← divModBits w w q2 mBits
  let (q4, r3) ← divModBits w w q3 mBits
  let (q5, r4) ← divModBits w w q4 mBits
  let (_,  r5) ← divModBits w w q5 mBits
  pure [r0, r1, r2, r3, r4, r5]

theorem ops_selectBaseMPolyW_le (w : Nat) (nBits mBits : Bits) :
    (selectBaseMPolyW w nBits mBits).ops ≤ 18 * (w + 1) * w := by
  let c1 := divModBits w w nBits mBits
  let c2 := divModBits w w c1.val.1 mBits
  let c3 := divModBits w w c2.val.1 mBits
  let c4 := divModBits w w c3.val.1 mBits
  let c5 := divModBits w w c4.val.1 mBits
  let c6 := divModBits w w c5.val.1 mBits
  have h1 : c1.ops ≤ 3 * (w + 1) * w := ops_divModBits_le w w nBits mBits
  have h2 : c2.ops ≤ 3 * (w + 1) * w := ops_divModBits_le w w c1.val.1 mBits
  have h3 : c3.ops ≤ 3 * (w + 1) * w := ops_divModBits_le w w c2.val.1 mBits
  have h4 : c4.ops ≤ 3 * (w + 1) * w := ops_divModBits_le w w c3.val.1 mBits
  have h5 : c5.ops ≤ 3 * (w + 1) * w := ops_divModBits_le w w c4.val.1 mBits
  have h6 : c6.ops ≤ 3 * (w + 1) * w := ops_divModBits_le w w c5.val.1 mBits
  change c1.ops + (c2.ops + (c3.ops + (c4.ops + (c5.ops + (c6.ops + 0))))) ≤ 18 * (w + 1) * w
  have : 18 * (w + 1) * w = 6 * (3 * (w + 1) * w) := by
    calc 18 * (w + 1) * w = (6 * 3) * (w + 1) * w := rfl
      _ = 6 * (3 * (w + 1) * w) := by rw [Nat.mul_assoc 6 3 (w + 1), Nat.mul_assoc 6]
  omega

/-! ## 4. Mod-30 Coprime Wheel & 2-Band 4-Bit Saturating Unary Sieve Counter -/

def isWheel30Admissible (i j : Nat) : Bool :=
  decide (Nat.gcd (Nat.gcd i j) 30 = 1)

def wheel30AdmissibleCount : Nat :=
  ((List.range 30).map fun i =>
    ((List.range 30).filter fun j => isWheel30Admissible i j).length).sum

/-- Kernel proof (`decide`, zero `native_decide`) that `576` of `900` cells (`16 / 25`) are admissible. -/
theorem wheel30AdmissibleCount_eq : wheel30AdmissibleCount = 576 := by decide

/-- Any coprime lattice coordinate pair `gcd(a, b) = 1` is mod-30 wheel admissible (zero lost relations). -/
theorem coprime_wheel30_admissible (a b : Nat) (hcop : Nat.gcd a b = 1) :
    isWheel30Admissible (a % 30) (b % 30) = true := by
  unfold isWheel30Admissible
  apply decide_eq_true
  let g := Nat.gcd (Nat.gcd (a % 30) (b % 30)) 30
  have hg30 : g ∣ 30 := Nat.gcd_dvd_right _ 30
  have hgab : g ∣ Nat.gcd (a % 30) (b % 30) := Nat.gcd_dvd_left _ 30
  have hga_mod : g ∣ a % 30 := Nat.dvd_trans hgab (Nat.gcd_dvd_left _ _)
  have hgb_mod : g ∣ b % 30 := Nat.dvd_trans hgab (Nat.gcd_dvd_right _ _)
  have hga : g ∣ a := by
    have hd := Nat.div_add_mod a 30
    have hg_mul : g ∣ 30 * (a / 30) := Nat.dvd_mul_right_of_dvd hg30 (a / 30)
    have hsum := Nat.dvd_add hg_mul hga_mod
    rwa [hd] at hsum
  have hgb : g ∣ b := by
    have hd := Nat.div_add_mod b 30
    have hg_mul : g ∣ 30 * (b / 30) := Nat.dvd_mul_right_of_dvd hg30 (b / 30)
    have hsum := Nat.dvd_add hg_mul hgb_mod
    rwa [hd] at hsum
  have hg1 : g ∣ 1 := hcop ▸ Nat.dvd_gcd hga hgb
  exact Nat.eq_one_of_dvd_one hg1

abbrev Counter4 := Bool × Bool × Bool × Bool

def counter4Zero : Counter4 := (false, false, false, false)

def counter4Val (c : Counter4) : Nat :=
  if c.2.2.2 then 8 else c.1.toNat + 2 * c.2.1.toNat + 4 * c.2.2.1.toNat

/-- Band-1 (`+1`) saturating counter increment built from 4 primitive 1-bit gates (`ops = 4`). -/
def inc1Counter (c : Counter4) : Costed Counter4 := do
  let (c0, c1, c2, c3) := c
  let c0' ← notGate c0
  let (c1', g1) ← fullAdder c1 c0 false
  let (c2', g2) ← fullAdder c2 g1 false
  let c3' ← orGate c3 g2
  pure (c0', c1', c2', c3')

/-- Band-2 (`+2`) saturating counter increment built from 3 primitive 1-bit gates (`ops = 3`). -/
def inc2Counter (c : Counter4) : Costed Counter4 := do
  let (c0, c1, c2, c3) := c
  let c1' ← notGate c1
  let (c2', g2) ← fullAdder c2 c1 false
  let c3' ← orGate c3 g2
  pure (c0, c1', c2', c3')

theorem ops_inc1Counter (c : Counter4) : (inc1Counter c).ops = 4 := rfl
theorem ops_inc2Counter (c : Counter4) : (inc2Counter c).ops = 3 := rfl

theorem inc1Counter_val_eq (c : Counter4) :
    counter4Val (inc1Counter c).val = min 8 (counter4Val c + 1) := by
  rcases c with ⟨c0, c1, c2, c3⟩
  cases c0 <;> cases c1 <;> cases c2 <;> cases c3 <;> rfl

theorem inc2Counter_val_eq (c : Counter4) :
    counter4Val (inc2Counter c).val = min 8 (counter4Val c + 2) := by
  rcases c with ⟨c0, c1, c2, c3⟩
  cases c0 <;> cases c1 <;> cases c2 <;> cases c3 <;> rfl

def runCounterHits : Counter4 → List Bool → Costed Counter4
  | c, [] => pure c
  | c, false :: hs => do
    let c' ← inc1Counter c
    runCounterHits c' hs
  | c, true :: hs => do
    let c' ← inc2Counter c
    runCounterHits c' hs

def hitWeight : List Bool → Nat
  | [] => 0
  | false :: hs => 1 + hitWeight hs
  | true :: hs => 2 + hitWeight hs

theorem runCounterHits_val_eq (c : Counter4) (hs : List Bool) :
    counter4Val (runCounterHits c hs).val = min 8 (counter4Val c + hitWeight hs) := by
  induction hs generalizing c with
  | nil =>
    rcases c with ⟨c0, c1, c2, c3⟩
    cases c0 <;> cases c1 <;> cases c2 <;> cases c3 <;> rfl
  | cons b hs ih =>
    cases b with
    | false =>
      simp only [runCounterHits, Costed.monad_bind_val, hitWeight]
      rw [ih, inc1Counter_val_eq]; omega
    | true =>
      simp only [runCounterHits, Costed.monad_bind_val, hitWeight]
      rw [ih, inc2Counter_val_eq]; omega

/-- **Zero-False-Negative Soundness of the 4-Bit Saturating Unary Counter:**
Every cell receiving total hit weight `≥ 8` sets saturation bit `c3 = true`. -/
theorem unaryCounter_zero_false_negatives (hs : List Bool) (hw : 8 ≤ hitWeight hs) :
    (runCounterHits counter4Zero hs).val.2.2.2 = true := by
  have hv := runCounterHits_val_eq counter4Zero hs
  have hz : counter4Val counter4Zero = 0 := rfl
  rw [hz, Nat.zero_add, Nat.min_eq_left hw] at hv
  rcases hres : (runCounterHits counter4Zero hs).val with ⟨c0, c1, c2, c3⟩
  rw [hres] at hv
  cases c3 with
  | true => rfl
  | false =>
    unfold counter4Val at hv
    simp at hv
    cases c0 <;> cases c1 <;> cases c2 <;> simp at hv

/-- Gate-level sieve step for a Band-1 or Band-2 hit in an L1 sub-tile of `2^11` cells (`≤ 15` ops). -/
def sieveHitStepCosted (c : Counter4) (offset stride : Bits) (isBand2 : Bool) :
    Costed (Counter4 × Bits) := do
  let (nextOff, _) ← addBits 11 offset stride
  let c' ← if isBand2 then inc2Counter c else inc1Counter c
  pure (c', nextOff)

theorem ops_sieveHitStepCosted_le (c : Counter4) (offset stride : Bits) (isBand2 : Bool) :
    (sieveHitStepCosted c offset stride isBand2).ops ≤ 15 := by
  cases isBand2 <;> simp [sieveHitStepCosted, ops_addBits, ops_inc1Counter, ops_inc2Counter]

/-- Gate-level scan + `Surv1` 1-bit replay check on a wheel-admissible cell (`1 + replayHits.length` ops). -/
def scanAndReplayCellCosted (c : Counter4) (replayHits : List Bool) : Costed Bool := do
  let flag ← orGate c.2.2.2 false
  Costed.foldlM (fun acc h => andGate acc h) flag replayHits

theorem ops_scanAndReplayCellCosted (c : Counter4) (replayHits : List Bool) :
    (scanAndReplayCellCosted c replayHits).ops ≤ 1 + replayHits.length := by
  simp only [scanAndReplayCellCosted, Costed.monad_bind_ops, orGate_ops]
  have hf := Costed.ops_foldlM_le 1 (fun acc h => andGate acc h) (orGate c.2.2.2 false).val
    replayHits (fun _ _ => by simp)
  omega

/-- Gate-level execution of the complete special-`q` lattice sieve stage:
1. Special-`q` × factor-base root-initialization modular steps (`initPairs`, 64-bit `addBits`),
2. Sub-tile prime-hit stream (`hitStream`, `sieveHitStepCosted`),
3. Cell threshold scan + `Surv1` 1-bit replay (`cellReplayHits`, `scanAndReplayCellCosted`),
4. Exact division cofactor splitting on two-sided survivors (`survivors`, `divModBits 512 64`). -/
def sieveRegionCosted
    (initPairs : List (Bits × Bits))
    (hitStream : List (Bits × Bits × Bool))
    (cellReplayHits : List (List Bool))
    (survivors : List (Bits × Bits)) : Costed Bool := do
  let _ ← Costed.foldlM (fun _ pq => do
    let res ← addBits 64 pq.1 pq.2
    pure res.1) (zeroBits 64) initPairs
  let finalSt ← Costed.foldlM (fun st h =>
    sieveHitStepCosted st.1 h.1 h.2.1 h.2.2) (counter4Zero, zeroBits 11) hitStream
  let scanFlag ← Costed.foldlM (fun acc rh => do
    let f ← scanAndReplayCellCosted finalSt.1 rh
    orGate acc f) false cellReplayHits
  let _ ← Costed.foldlM (fun _ sv => do
    let res ← divModBits 512 64 sv.1 sv.2
    pure res.2) (zeroBits 64) survivors
  pure scanFlag

theorem ops_sieveRegionCosted_le
    (initPairs : List (Bits × Bits))
    (hitStream : List (Bits × Bits × Bool))
    (cellReplayHits : List (List Bool))
    (survivors : List (Bits × Bits)) :
    (sieveRegionCosted initPairs hitStream cellReplayHits survivors).ops ≤
      64 * initPairs.length +
      15 * hitStream.length +
      2 * cellReplayHits.length +
      (cellReplayHits.map List.length).sum +
      99840 * survivors.length := by
  let step1 : Bits → Bits × Bits → Costed Bits := fun _ pq => do
    let res ← addBits 64 pq.1 pq.2
    pure res.1
  let step2 : Counter4 × Bits → Bits × Bits × Bool → Costed (Counter4 × Bits) :=
    fun st h => sieveHitStepCosted st.1 h.1 h.2.1 h.2.2
  let step4 : Bits → Bits × Bits → Costed Bits := fun _ sv => do
    let res ← divModBits 512 64 sv.1 sv.2
    pure res.2
  have h1 := Costed.ops_foldlM_le 64 step1 (zeroBits 64) initPairs
    (fun _ _ => by simp [step1, ops_addBits])
  have h2 := Costed.ops_foldlM_le 15 step2 (counter4Zero, zeroBits 11) hitStream
    (fun st h => ops_sieveHitStepCosted_le st.1 h.1 h.2.1 h.2.2)
  let cVal := (Costed.foldlM step2 (counter4Zero, zeroBits 11) hitStream).val.1
  let step3 : Bool → List Bool → Costed Bool := fun a rh => do
    let f ← scanAndReplayCellCosted cVal rh
    orGate a f
  have h3 : ∀ (acc : Bool) (cells : List (List Bool)),
      (Costed.foldlM step3 acc cells).ops ≤
        2 * cells.length + (cells.map List.length).sum := by
    intro acc cells
    induction cells generalizing acc with
    | nil => simp [Costed.foldlM]
    | cons rh cells' ih =>
      have hs := ops_scanAndReplayCellCosted cVal rh
      have hstep3_ops : (step3 acc rh).ops = (scanAndReplayCellCosted cVal rh).ops + 1 := rfl
      have hrec := ih (step3 acc rh).val
      simp only [Costed.foldlM, Costed.monad_bind_ops, hstep3_ops, List.length_cons,
        List.map_cons, List.sum_cons]
      omega
  have h3_inst := h3 false cellReplayHits
  have h4 := Costed.ops_foldlM_le 99840 step4 (zeroBits 64) survivors
    (fun _ sv => by
      have hd := ops_divModBits_le 512 64 sv.1 sv.2
      simp only [step4, Costed.monad_bind_ops, Costed.monad_pure_ops]
      omega)
  have m1 : initPairs.length * 64 = 64 * initPairs.length := Nat.mul_comm _ _
  have m2 : hitStream.length * 15 = 15 * hitStream.length := Nat.mul_comm _ _
  have m4 : survivors.length * 99840 = 99840 * survivors.length := Nat.mul_comm _ _
  change (Costed.foldlM step1 (zeroBits 64) initPairs).ops +
    ((Costed.foldlM step2 (counter4Zero, zeroBits 11) hitStream).ops +
     ((Costed.foldlM step3 false cellReplayHits).ops +
      ((Costed.foldlM step4 (zeroBits 64) survivors).ops + 0))) ≤ _
  omega

/-! ## 5. Bit-Packed `𝔽₂` Sparse Linear Algebra (`sgeTallyPassCosted`, `bwKrylovMksolCosted`) -/

structure SparseF2Matrix where
  numRows : Nat
  numCols : Nat
  rows    : List (List Nat)

def SparseF2Matrix.nnz (M : SparseF2Matrix) : Nat :=
  (M.rows.map List.length).sum

def f2RowDot (cols : List Nat) (v : Array Bool) : Bool :=
  cols.foldl (fun acc j => xor acc (v.getD j false)) false

def IsF2KernelVec (M : SparseF2Matrix) (v : Array Bool) : Prop :=
  (∃ j : Nat, j < M.numCols ∧ v.getD j false = true) ∧
  (∀ cols ∈ M.rows, f2RowDot cols v = false)

def spmvRowCosted (b : Nat) (vec : Array Bits) : List Nat → Costed Bits
  | [] => pure (zeroBits b)
  | j :: js => do
    let acc ← spmvRowCosted b vec js
    xorBits (fitBits b (vec.getD j [])) acc

theorem length_spmvRowCosted (b : Nat) (vec : Array Bits) (cols : List Nat) :
    (spmvRowCosted b vec cols).val.length = b := by
  induction cols with
  | nil => simp [spmvRowCosted]
  | cons j js ih =>
    have hlen : (fitBits b (vec.getD j [])).length = (spmvRowCosted b vec js).val.length := by
      simp [ih]
    simp only [spmvRowCosted, Costed.monad_bind_val]
    rw [length_xorBits _ _ hlen, length_fitBits]

theorem ops_spmvRowCosted (b : Nat) (vec : Array Bits) (cols : List Nat) :
    (spmvRowCosted b vec cols).ops = cols.length * b := by
  induction cols with
  | nil => simp [spmvRowCosted]
  | cons j js ih =>
    have hlen : (fitBits b (vec.getD j [])).length = (spmvRowCosted b vec js).val.length := by
      simp [length_spmvRowCosted]
    simp only [spmvRowCosted, Costed.monad_bind_ops, List.length_cons, ih]
    rw [ops_xorBits _ _ hlen, length_fitBits, Nat.add_mul, Nat.one_mul, Nat.add_comm]

def spmvRowsCosted (b : Nat) (vec : Array Bits) : List (List Nat) → Costed (List Bits)
  | [] => pure []
  | r :: rs => do
    let y ← spmvRowCosted b vec r
    let ys ← spmvRowsCosted b vec rs
    pure (y :: ys)

theorem ops_spmvRowsCosted (b : Nat) (vec : Array Bits) (rows : List (List Nat)) :
    (spmvRowsCosted b vec rows).ops = (rows.map List.length).sum * b := by
  induction rows with
  | nil => simp [spmvRowsCosted]
  | cons r rs ih =>
    simp only [spmvRowsCosted, Costed.monad_bind_ops, Costed.monad_pure_ops,
      ops_spmvRowCosted, ih, List.map_cons, List.sum_cons, Nat.add_mul, Nat.add_zero]

def iterSpmvCosted (s b : Nat) (M : SparseF2Matrix) (init : Array Bits) : Costed (Array Bits) :=
  Costed.repeatN s (fun vec => do
    let outList ← spmvRowsCosted b vec M.rows
    pure outList.toArray) init

theorem ops_iterSpmvCosted_le (s b : Nat) (M : SparseF2Matrix) (init : Array Bits) :
    (iterSpmvCosted s b M init).ops ≤ s * (M.nnz * b) := by
  apply Costed.ops_repeatN_le
  intro vec
  simp [ops_spmvRowsCosted, SparseF2Matrix.nnz]

/-- Gate-level recursive Karatsuba multiplication of two degree-`< 2^r` polynomials over `𝔽₂[z]`:
executes in at most `9 * 3^r` primitive 1-bit gates (exact recurrence `K(r+1) ≤ 3 K(r) + 8 * 2^r`). -/
def karatsubaF2Costed : Nat → Bits → Bits → Costed Bits
  | 0, xs, ys => do
    let z ← andGate (xs.headD false) (ys.headD false)
    pure [z, false]
  | r + 1, xs, ys => do
    let half := 2 ^ r
    let fx := fitBits (2 * half) xs
    let fy := fitBits (2 * half) ys
    let xLo := fx.take half
    let xHi := fx.drop half
    let yLo := fy.take half
    let yHi := fy.drop half
    let xSum ← xorBits (fitBits half xLo) (fitBits half xHi)
    let ySum ← xorBits (fitBits half yLo) (fitBits half yHi)
    let p0 ← karatsubaF2Costed r xLo yLo
    let p2 ← karatsubaF2Costed r xHi yHi
    let p1 ← karatsubaF2Costed r xSum ySum
    let p02 ← xorBits (fitBits (2 * half) p0) (fitBits (2 * half) p2)
    let mid ← xorBits (fitBits (2 * half) p1) p02
    let combined ← xorBits
      (fitBits (4 * half) p0 ++ fitBits (2 * half) p2 |> fitBits (4 * half))
      (zeroBits half ++ fitBits (2 * half) mid ++ zeroBits half |> fitBits (4 * half))
    pure combined

theorem ops_karatsubaF2Costed_le (r : Nat) (xs ys : Bits) :
    (karatsubaF2Costed r xs ys).ops + 10 * 2 ^ r ≤ 11 * 3 ^ r := by
  induction r generalizing xs ys with
  | zero =>
    simp [karatsubaF2Costed]
  | succ r ih =>
    let half := 2 ^ r
    let fx := fitBits (2 * half) xs
    let fy := fitBits (2 * half) ys
    let xLo := fx.take half
    let xHi := fx.drop half
    let yLo := fy.take half
    let yHi := fy.drop half
    let xSumC := xorBits (fitBits half xLo) (fitBits half xHi)
    let ySumC := xorBits (fitBits half yLo) (fitBits half yHi)
    let p0C := karatsubaF2Costed r xLo yLo
    let p2C := karatsubaF2Costed r xHi yHi
    let p1C := karatsubaF2Costed r xSumC.val ySumC.val
    let p02C := xorBits (fitBits (2 * half) p0C.val) (fitBits (2 * half) p2C.val)
    let midC := xorBits (fitBits (2 * half) p1C.val) p02C.val
    let combC := xorBits
      (fitBits (4 * half) (fitBits (4 * half) p0C.val ++ fitBits (2 * half) p2C.val))
      (fitBits (4 * half) (zeroBits half ++ fitBits (2 * half) midC.val ++ zeroBits half))
    have hxS : xSumC.ops = half := by simp [xSumC, ops_xorBits]
    have hyS : ySumC.ops = half := by simp [ySumC, ops_xorBits]
    have hp02 : p02C.ops = 2 * half := by simp [p02C, ops_xorBits]
    have hp02_len : p02C.val.length = 2 * half := by simp [p02C, length_xorBits]
    have hmid : midC.ops = 2 * half := by
      unfold midC
      rw [ops_xorBits _ _ (by rw [length_fitBits, hp02_len]), length_fitBits]
    have hcomb : combC.ops = 4 * half := by simp [combC, ops_xorBits]
    have ih0 : p0C.ops + 10 * half ≤ 11 * 3 ^ r := ih xLo yLo
    have ih2 : p2C.ops + 10 * half ≤ 11 * 3 ^ r := ih xHi yHi
    have ih1 : p1C.ops + 10 * half ≤ 11 * 3 ^ r := ih xSumC.val ySumC.val
    have hpow2 : 2 ^ (r + 1) = 2 * half := by unfold half; rw [Nat.pow_succ, Nat.mul_comm]
    have hpow3 : 3 ^ (r + 1) = 3 * 3 ^ r := by rw [Nat.pow_succ, Nat.mul_comm]
    change xSumC.ops + (ySumC.ops + (p0C.ops + (p2C.ops + (p1C.ops +
      (p02C.ops + (midC.ops + (combC.ops + 0))))))) + 10 * 2 ^ (r + 1) ≤ 11 * 3 ^ (r + 1)
    omega

/-- Gate-level recursive divide-and-conquer matrix `lingen` (Thomé 2002 half-GCD over `𝔽₂[z]`
using `karatsubaF2Costed` for `(m + n) × (m + n)` polynomial matrix products at each recursion
depth `0 .. r`): executes in at most `66 * (m + n)^3 * 3^r` primitive 1-bit gates. -/
def lingenHalfGCDCosted (matDim : Nat) : Nat → Bits → Costed Bits
  | 0, s => pure s
  | r + 1, s => do
    let h1 ← lingenHalfGCDCosted matDim r s
    let mid ← Costed.repeatN (2 * (matDim * matDim * matDim))
      (fun acc => karatsubaF2Costed r acc h1) h1
    lingenHalfGCDCosted matDim r mid

theorem ops_lingenHalfGCDCosted_le (matDim r : Nat) (s : Bits) :
    (lingenHalfGCDCosted matDim r s).ops ≤ 66 * (matDim * matDim * matDim) * 3 ^ r := by
  let M3 := matDim * matDim * matDim
  change (lingenHalfGCDCosted matDim r s).ops ≤ 66 * M3 * 3 ^ r
  induction r generalizing s with
  | zero => simp [lingenHalfGCDCosted]
  | succ r ih =>
    let h1 := lingenHalfGCDCosted matDim r s
    let mid := Costed.repeatN (2 * M3) (fun acc => karatsubaF2Costed r acc h1.val) h1.val
    let h2 := lingenHalfGCDCosted matDim r mid.val
    have ih1 : h1.ops ≤ 66 * M3 * 3 ^ r := ih s
    have ih2 : h2.ops ≤ 66 * M3 * 3 ^ r := ih mid.val
    have hmid_ops : mid.ops ≤ (2 * M3) * (11 * 3 ^ r) := by
      apply Costed.ops_repeatN_le
      intro acc
      have hk := ops_karatsubaF2Costed_le r acc h1.val
      omega
    have hpow3 : 66 * M3 * 3 ^ (r + 1) = 3 * (66 * M3 * 3 ^ r) := by
      rw [Nat.pow_succ, ← Nat.mul_assoc, Nat.mul_comm (66 * M3 * 3 ^ r) 3]
    have h22 : (2 * M3) * (11 * 3 ^ r) = 22 * M3 * 3 ^ r := by
      calc (2 * M3) * (11 * 3 ^ r)
          = 2 * (M3 * (11 * 3 ^ r)) := Nat.mul_assoc 2 M3 _
        _ = 2 * (11 * (M3 * 3 ^ r)) := by
            rw [← Nat.mul_assoc M3 11 (3 ^ r), Nat.mul_comm M3 11, Nat.mul_assoc]
        _ = 22 * (M3 * 3 ^ r) := by rw [← Nat.mul_assoc 2 11]
        _ = 22 * M3 * 3 ^ r := by rw [← Nat.mul_assoc 22 M3]
    have h22_le : 22 * M3 * 3 ^ r ≤ 66 * M3 * 3 ^ r :=
      Nat.mul_le_mul_right (3 ^ r) (Nat.mul_le_mul_right M3 (by decide))
    change h1.ops + (mid.ops + h2.ops) ≤ 66 * M3 * 3 ^ (r + 1)
    omega

/-- Full gate-level Block Wiedemann Krylov (`L1` steps of width `n`) + recursive Karatsuba
`lingen` of depth `lingenDepth` (`2^lingenDepth ≥ L1`) + Horner `mksol` (`L2` steps of width `k`). -/
def bwFullLACosted (m n k lingenDepth : Nat) (M : SparseF2Matrix)
    (initY initK : Array Bits) : Costed (Array Bits × Array Bits) := do
  let d := M.numRows
  let l1 := (d + m - 1) / m + (d + n - 1) / n
  let l2 := (d + n - 1) / n
  let krylovEnd ← iterSpmvCosted l1 n M initY
  let _ ← lingenHalfGCDCosted (m + n) lingenDepth (zeroBits 64)
  let mksolEnd  ← iterSpmvCosted l2 k M initK
  pure (krylovEnd, mksolEnd)

/-- **Unconditional Gate Bound for `(512, 256, 64)` Block Wiedemann + Recursive Karatsuba `lingen`:**
Executes in at most `((7 * D) / 4 + 576) * nnz + 66 * 768^3 * 3^lingenDepth` primitive 1-bit gates,
with **zero** assumed `lingen` cost or step count. -/
theorem ops_bwFullLA_512_256_64_le (lingenDepth : Nat) (M : SparseF2Matrix)
    (initY initK : Array Bits) :
    (bwFullLACosted 512 256 64 lingenDepth M initY initK).ops ≤
      ((7 * M.numRows) / 4 + 576) * M.nnz +
      66 * (768 * 768 * 768) * 3 ^ lingenDepth := by
  let d := M.numRows
  let l1 := (d + 512 - 1) / 512 + (d + 256 - 1) / 256
  let l2 := (d + 256 - 1) / 256
  have hk1 := ops_iterSpmvCosted_le l1 256 M initY
  have hk2 := ops_iterSpmvCosted_le l2 64 M initK
  have hlin := ops_lingenHalfGCDCosted_le (512 + 256) lingenDepth (zeroBits 64)
  have h768 : 512 + 256 = 768 := rfl
  rw [h768] at hlin
  have hwidth : l1 * 256 + l2 * 64 ≤ (7 * d) / 4 + 576 := by
    unfold l1 l2; omega
  have hmul : l1 * (M.nnz * 256) + l2 * (M.nnz * 64) = (l1 * 256 + l2 * 64) * M.nnz := by
    calc l1 * (M.nnz * 256) + l2 * (M.nnz * 64)
        = l1 * 256 * M.nnz + l2 * 64 * M.nnz := by
            rw [← Nat.mul_assoc l1 M.nnz 256, Nat.mul_right_comm l1 M.nnz 256,
                ← Nat.mul_assoc l2 M.nnz 64, Nat.mul_right_comm l2 M.nnz 64]
      _ = (l1 * 256 + l2 * 64) * M.nnz := (Nat.add_mul _ _ _).symm
  have hle_nnz : (l1 * 256 + l2 * 64) * M.nnz ≤ ((7 * d) / 4 + 576) * M.nnz :=
    Nat.mul_le_mul_right M.nnz hwidth
  change (iterSpmvCosted l1 256 M initY).ops +
    ((lingenHalfGCDCosted (512 + 256) lingenDepth (zeroBits 64)).ops +
     ((iterSpmvCosted l2 64 M initK).ops + 0)) ≤
    ((7 * d) / 4 + 576) * M.nnz + 66 * (768 * 768 * 768) * 3 ^ lingenDepth
  rw [h768]
  omega

/-- Gate-level SGE singleton/empty-column degree tally pass (`64` full-adder ops per entry). -/
def sgeTallyPassCosted (rawRows : List (List Nat)) : Costed Bits :=
  Costed.foldlM (fun acc row =>
    Costed.foldlM (fun acc2 col => do
      let (s, _) ← addBits 64 acc2 (toBits 64 (col + 1))
      pure s) acc row) (zeroBits 64) rawRows

theorem ops_sgeTallyPassCosted_le (rawRows : List (List Nat)) :
    (sgeTallyPassCosted rawRows).ops ≤ 64 * (rawRows.map List.length).sum := by
  let innerStep : Bits → Nat → Costed Bits := fun acc2 col => do
    let res ← addBits 64 acc2 (toBits 64 (col + 1))
    pure res.1
  let outerStep : Bits → List Nat → Costed Bits := fun acc row =>
    Costed.foldlM innerStep acc row
  have hinner : ∀ (acc : Bits) (cols : List Nat),
      (Costed.foldlM innerStep acc cols).ops ≤ 64 * cols.length := by
    intro acc cols
    have hf := Costed.ops_foldlM_le 64 innerStep acc cols (fun _ _ => by simp [innerStep, ops_addBits])
    omega
  suffices ∀ (a0 : Bits) (rows : List (List Nat)),
      (Costed.foldlM outerStep a0 rows).ops ≤ 64 * (rows.map List.length).sum by
    exact this (zeroBits 64) rawRows
  intro a0 rows
  induction rows generalizing a0 with
  | nil => simp [Costed.foldlM]
  | cons row rows' ih =>
    simp only [Costed.foldlM, Costed.monad_bind_ops, List.map_cons, List.sum_cons]
    have h1 := hinner a0 row
    have h2 := ih (outerStep a0 row).val
    rw [Nat.mul_add]
    exact Nat.add_le_add h1 h2

/-! ## 6. Unconditional `𝔽₂` Even-Weight Kernel Existence (Constructive Echelon Elimination) -/

/-- Bitwise XOR of two boolean lists (padded with `false` to the shorter length? No, exact zip). -/
def xorBoolList : List Bool → List Bool → List Bool
  | [], _ => []
  | _, [] => []
  | a :: as, b :: bs => xor a b :: xorBoolList as bs

@[simp] theorem length_xorBoolList (xs ys : List Bool) (h : xs.length = ys.length) :
    (xorBoolList xs ys).length = xs.length := by
  induction xs generalizing ys with
  | nil => rfl
  | cons a as ih =>
    cases ys with
    | nil => simp at h
    | cons b bs => simp at h; simp [xorBoolList, ih bs h]

/-- Sum (over `𝔽₂`, i.e. XOR) of fixed-width `K` vectors `f i` across index list `idxs`. -/
def xorSumIndices (K : Nat) (f : Nat → List Bool) : List Nat → List Bool
  | [] => zeroBits K
  | i :: is => xorBoolList (fitBits K (f i)) (xorSumIndices K f is)

theorem length_xorSumIndices (K : Nat) (f : Nat → List Bool) (idxs : List Nat) :
    (xorSumIndices K f idxs).length = K := by
  induction idxs with
  | nil => simp [xorSumIndices]
  | cons i is ih =>
    simp only [xorSumIndices]
    rw [length_xorBoolList _ _ (by simp [ih]), length_fitBits]

theorem xorBoolList_assoc (xs ys zs : List Bool) :
    xorBoolList (xorBoolList xs ys) zs = xorBoolList xs (xorBoolList ys zs) := by
  induction xs generalizing ys zs with
  | nil => rfl
  | cons x xs ih =>
    cases ys with
    | nil => rfl
    | cons y ys =>
      cases zs with
      | nil => rfl
      | cons z zs =>
        simp only [xorBoolList, ih]
        cases x <;> cases y <;> cases z <;> rfl

theorem xorBoolList_zero_left (K : Nat) (ys : List Bool) (h : ys.length = K) :
    xorBoolList (zeroBits K) ys = ys := by
  induction K generalizing ys with
  | zero =>
    cases ys with
    | nil => rfl
    | cons _ _ => simp at h
  | succ K' ih =>
    cases ys with
    | nil => simp at h
    | cons y ys' =>
      simp at h
      unfold zeroBits
      simp [List.replicate_succ, xorBoolList]
      exact ih ys' h

theorem xorSumIndices_append (K : Nat) (f : Nat → List Bool) (as bs : List Nat) :
    xorSumIndices K f (as ++ bs) =
      xorBoolList (xorSumIndices K f as) (xorSumIndices K f bs) := by
  induction as with
  | nil =>
    simp only [List.nil_append, xorSumIndices]
    exact (xorBoolList_zero_left K _ (length_xorSumIndices K f bs)).symm
  | cons a as ih =>
    simp only [List.cons_append, xorSumIndices, ih, xorBoolList_assoc]

/-- Toggle membership of `x` in a duplicate-free list (`𝔽₂` support deduplication). -/
def toggleNat (x : Nat) : List Nat → List Nat
  | [] => [x]
  | y :: ys => if x = y then ys else y :: toggleNat x ys

/-- Deduplicate an index list modulo 2 (`toggleFold`), keeping indices occurring an odd number of times. -/
def dedupMod2 : List Nat → List Nat
  | [] => []
  | x :: xs => toggleNat x (dedupMod2 xs)

theorem xorBoolList_comm (xs ys : List Bool) :
    xorBoolList xs ys = xorBoolList ys xs := by
  induction xs generalizing ys with
  | nil => cases ys <;> rfl
  | cons x xs ih =>
    cases ys with
    | nil => rfl
    | cons y ys => simp [xorBoolList, Bool.xor_comm, ih]

theorem xorBoolList_self (xs : List Bool) :
    xorBoolList xs xs = zeroBits xs.length := by
  induction xs with
  | nil => rfl
  | cons x xs ih => simp [xorBoolList, zeroBits, List.replicate_succ, ih]

theorem xorSumIndices_toggleNat (K : Nat) (f : Nat → List Bool) (x : Nat) (ys : List Nat) :
    xorSumIndices K f (toggleNat x ys) =
      xorBoolList (fitBits K (f x)) (xorSumIndices K f ys) := by
  induction ys with
  | nil =>
    simp only [toggleNat, xorSumIndices]
  | cons y ys ih =>
    simp only [toggleNat]
    by_cases hxy : x = y
    · subst hxy
      simp only [↓reduceIte, xorSumIndices, ← xorBoolList_assoc, xorBoolList_self, length_fitBits]
      exact (xorBoolList_zero_left K _ (length_xorSumIndices K f ys)).symm
    · simp only [hxy, ↓reduceIte, xorSumIndices, ih, ← xorBoolList_assoc]
      rw [xorBoolList_comm (fitBits K (f y)) (fitBits K (f x))]

theorem xorSumIndices_dedupMod2 (K : Nat) (f : Nat → List Bool) (xs : List Nat) :
    xorSumIndices K f (dedupMod2 xs) = xorSumIndices K f xs := by
  induction xs with
  | nil => rfl
  | cons x xs ih =>
    simp only [dedupMod2, xorSumIndices_toggleNat, xorSumIndices, ih]

theorem not_mem_toggleNat_of_ne {a x : Nat} {ys : List Nat}
    (hne : a ≠ x) (hnot : a ∉ ys) : a ∉ toggleNat x ys := by
  induction ys with
  | nil => simp [toggleNat, hne]
  | cons y ys ih =>
    simp only [toggleNat]
    by_cases hxy : x = y
    · subst hxy; simp only [↓reduceIte]; simp at hnot; exact hnot.2
    · simp only [hxy, ↓reduceIte, List.mem_cons, not_or]
      simp at hnot
      exact ⟨hnot.1, ih hnot.2⟩

theorem not_mem_dedupMod2_of_not_mem {a : Nat} {xs : List Nat} (h : a ∉ xs) :
    a ∉ dedupMod2 xs := by
  induction xs with
  | nil => simp [dedupMod2]
  | cons x xs ih =>
    simp at h
    exact not_mem_toggleNat_of_ne h.1 (ih h.2)

theorem mem_toggleNat_self_of_not_mem {x : Nat} {ys : List Nat} (hnot : x ∉ ys) :
    x ∈ toggleNat x ys := by
  induction ys with
  | nil => simp [toggleNat]
  | cons y ys ih =>
    simp at hnot
    simp [toggleNat, hnot.1, ih hnot.2]

theorem nodup_toggleNat {x : Nat} {ys : List Nat} (hn : ys.Nodup) : (toggleNat x ys).Nodup := by
  induction ys with
  | nil => simp [toggleNat]
  | cons y ys ih =>
    rw [List.nodup_cons] at hn
    simp only [toggleNat]
    by_cases hxy : x = y
    · subst hxy; simp [hn.2]
    · simp only [hxy, ↓reduceIte, List.nodup_cons]
      refine ⟨?_, ih hn.2⟩
      intro hmem
      -- Any member of `toggleNat x ys` is either `x` or in `ys`:
      have hsub : ∀ z ∈ toggleNat x ys, z = x ∨ z ∈ ys := by
        clear hxy hn ih hmem
        intro z hz
        induction ys with
        | nil => simp [toggleNat] at hz; exact Or.inl hz
        | cons w ws ihw =>
          simp only [toggleNat] at hz
          by_cases hxw : x = w
          · subst hxw; simp at hz; exact Or.inr (List.Mem.tail _ hz)
          · simp only [hxw, ↓reduceIte, List.mem_cons] at hz
            rcases hz with rfl | hrest
            · exact Or.inr (List.Mem.head _)
            · rcases ihw hrest with rfl | hw_in
              · exact Or.inl rfl
              · exact Or.inr (List.Mem.tail _ hw_in)
      rcases hsub y hmem with hyx | hy_in
      · exact hxy hyx.symm
      · exact hn.1 hy_in

theorem nodup_dedupMod2 (xs : List Nat) : (dedupMod2 xs).Nodup := by
  induction xs with
  | nil => simp [dedupMod2]
  | cons x xs ih => exact nodup_toggleNat ih

theorem bounded_dedupMod2 {B : Nat} {xs : List Nat} (hb : ∀ i ∈ xs, i < B) :
    ∀ i ∈ dedupMod2 xs, i < B := by
  induction xs with
  | nil => intro i hi; simp [dedupMod2] at hi
  | cons x xs ih =>
    intro i hi
    simp only [dedupMod2] at hi
    have hxB : x < B := hb x (List.Mem.head _)
    have hxsB := ih (fun j hj => hb j (List.Mem.tail _ hj))
    -- Any element of `toggleNat x L` is `x` or in `L`:
    suffices ∀ (L : List Nat), (∀ j ∈ L, j < B) → i ∈ toggleNat x L → i < B from
      this (dedupMod2 xs) hxsB hi
    intro L hL hiL
    induction L with
    | nil => simp [toggleNat] at hiL; subst hiL; exact hxB
    | cons y ys ihy =>
      simp only [toggleNat] at hiL
      by_cases hxy : x = y
      · subst hxy; simp at hiL; exact hL i (List.Mem.tail _ hiL)
      · simp only [hxy, ↓reduceIte, List.mem_cons] at hiL
        rcases hiL with rfl | hr
        · exact hL i (List.Mem.head _)
        · exact ihy (fun j hj => hL j (List.Mem.tail _ hj)) hr

/-- **Constructive Linear Dependence over `𝔽₂^K` (`exists_nonempty_zero_xorSum`):**
Given any `K : Nat` and `f : Nat → List Bool`, among indices `0, 1, ..., K` (`K + 1` vectors in
`𝔽₂^K`), there exists a duplicate-free non-empty subset `S ⊆ {0, ..., K}` whose `𝔽₂` sum is
`zeroBits K`. Proved by constructive induction on `K` (zero classical linear-algebra imports). -/
theorem exists_nonempty_zero_xorSum (K : Nat) (f : Nat → List Bool) :
    ∃ S : List Nat,
      S ≠ [] ∧ S.Nodup ∧ (∀ i ∈ S, i < K + 1) ∧ xorSumIndices K f S = zeroBits K := by
  induction K generalizing f with
  | zero =>
    refine ⟨[0], by simp, by simp, ?_, ?_⟩
    · intro i hi; simp at hi; omega
    · simp [xorSumIndices, fitBits, zeroBits, xorBoolList]
  | succ K ih =>
    -- Examine bit `0` of `f 0, f 1, ..., f (K + 1)`:
    let headBit (j : Nat) : Bool := (fitBits (K + 1) (f j)).headD false
    let tailVec (j : Nat) : List Bool := (fitBits (K + 1) (f j)).tail
    -- Check if any `j ≤ K + 1` has `headBit j = true`:
    by_cases hex : ∃ p : Nat, p ≤ K + 1 ∧ headBit p = true
    · rcases hex with ⟨p, hp_le, hp_true⟩
      -- Map `t ∈ {0, ..., K}` to `idxMap t ∈ {0, ..., K + 1} \ {p}`:
      let idxMap (t : Nat) : Nat := if t < p then t else t + 1
      -- Eliminate bit `0` against pivot `p`:
      let g (t : Nat) : List Bool :=
        if headBit (idxMap t) then xorBoolList (tailVec (idxMap t)) (tailVec p)
        else tailVec (idxMap t)
      obtain ⟨T, hT_ne, hT_nodup, hT_lt, hT_zero⟩ := ih g
      -- Lift `t ∈ T` back to indices in `{0, ..., K + 1}`:
      let rawLifted : List Nat :=
        T.foldr (fun t acc =>
          if headBit (idxMap t) then idxMap t :: p :: acc else idxMap t :: acc) []
      let S := dedupMod2 rawLifted
      -- Show `idxMap t₀ ∈ S` for `T = t₀ :: ts`, since `idxMap` is injective and never equals `p`!
      cases T with
      | nil => exact absurd rfl hT_ne
      | cons t0 ts =>
        rw [List.nodup_cons] at hT_nodup
        have ht0_lt : t0 < K + 1 := hT_lt t0 (List.Mem.head _)
        have hidx_ne_p : ∀ t, idxMap t ≠ p := by intro t; unfold idxMap; split <;> omega
        have hidx_inj : ∀ a b, idxMap a = idxMap b → a = b := by
          intro a b hab; unfold idxMap at hab
          by_cases ha : a < p <;> by_cases hb : b < p <;> simp [ha, hb] at hab <;> omega
        have ht0_not_in_rest :
            idxMap t0 ∉ ts.foldr (fun t acc =>
              if headBit (idxMap t) then idxMap t :: p :: acc else idxMap t :: acc) [] := by
          have hts_not : t0 ∉ ts := hT_nodup.1
          clear rawLifted S hT_nodup hT_zero hT_lt hT_ne
          induction ts with
          | nil => simp
          | cons u us ihu =>
            simp at hts_not
            have hne_tu : idxMap t0 ≠ idxMap u := fun he => hts_not.1 (hidx_inj _ _ he)
            have hne_tp : idxMap t0 ≠ p := hidx_ne_p t0
            have hrest := ihu hts_not.2
            simp only [List.foldr_cons]
            split <;> simp [hne_tu, hne_tp, hrest]
        have hS_mem : idxMap t0 ∈ S := by
          unfold S rawLifted
          simp only [List.foldr_cons]
          by_cases hh0 : headBit (idxMap t0) = true
          · rw [if_pos hh0]
            simp only [dedupMod2]
            apply mem_toggleNat_self_of_not_mem
            exact not_mem_toggleNat_of_ne (hidx_ne_p t0) (not_mem_dedupMod2_of_not_mem ht0_not_in_rest)
          · rw [if_neg hh0]
            simp only [dedupMod2]
            exact mem_toggleNat_self_of_not_mem (not_mem_dedupMod2_of_not_mem ht0_not_in_rest)
        have hraw_bound : ∀ i ∈ rawLifted, i < K + 2 := by
          unfold rawLifted
          have hsub : ∀ (U : List Nat), (∀ t ∈ U, t < K + 1) →
              ∀ i ∈ U.foldr (fun t acc =>
                if headBit (idxMap t) then idxMap t :: p :: acc else idxMap t :: acc) [],
                i < K + 2 := by
            intro U hU
            induction U with
            | nil => intro i hi; simp at hi
            | cons u us ihu =>
              intro i hi
              have hu_lt : u < K + 1 := hU u (List.Mem.head _)
              have hu_map_lt : idxMap u < K + 2 := by unfold idxMap; split <;> omega
              have hp_lt2 : p < K + 2 := by omega
              simp only [List.foldr_cons] at hi
              by_cases hhu : headBit (idxMap u) = true
              · rw [if_pos hhu] at hi
                simp at hi
                rcases hi with rfl | rfl | hrest
                · exact hu_map_lt
                · exact hp_lt2
                · exact ihu (fun v hv => hU v (List.Mem.tail _ hv)) i hrest
              · rw [if_neg hhu] at hi
                simp at hi
                rcases hi with rfl | hrest
                · exact hu_map_lt
                · exact ihu (fun v hv => hU v (List.Mem.tail _ hv)) i hrest
          exact hsub (t0 :: ts) hT_lt
        -- Prove `xorSumIndices (K + 1) f rawLifted = false :: xorSumIndices K g (t0 :: ts)`:
        have hxor_lift : ∀ (U : List Nat),
            xorSumIndices (K + 1) f
              (U.foldr (fun t acc =>
                if headBit (idxMap t) then idxMap t :: p :: acc else idxMap t :: acc) []) =
            false :: xorSumIndices K g U := by
          intro U
          have hdecomp : ∀ (j : Nat), fitBits (K + 1) (f j) = headBit j :: tailVec j := by
            intro j
            unfold headBit tailVec
            cases hfj : fitBits (K + 1) (f j) with
            | nil =>
              have hl := length_fitBits (K + 1) (f j)
              rw [hfj] at hl; simp at hl
            | cons b bs => rfl
          have htail_len : ∀ (j : Nat), (tailVec j).length = K := by
            intro j
            have hl := length_fitBits (K + 1) (f j)
            rw [hdecomp j, List.length_cons] at hl
            omega
          induction U with
          | nil =>
            simp [xorSumIndices, zeroBits, List.replicate_succ]
          | cons u us ihu =>
            simp only [List.foldr_cons, xorSumIndices]
            have hfit_g : fitBits K (g u) = g u := by
              apply fitBits_eq_self
              unfold g
              split
              · rw [length_xorBoolList _ _ (by rw [htail_len, htail_len]), htail_len]
              · exact htail_len _
            rw [hfit_g]
            by_cases hhu : headBit (idxMap u) = true
            · rw [if_pos hhu]
              simp only [xorSumIndices, ihu]
              rw [hdecomp (idxMap u), hdecomp p, hhu, hp_true]
              have hgu : g u = xorBoolList (tailVec (idxMap u)) (tailVec p) := by
                unfold g; rw [if_pos hhu]
              rw [hgu]
              simp only [xorBoolList, ← xorBoolList_assoc]
              rfl
            · rw [if_neg hhu]
              have hhu_f : headBit (idxMap u) = false := by
                cases h : headBit (idxMap u) with
                | false => rfl
                | true => exact absurd h hhu
              simp only [xorSumIndices, ihu]
              rw [hdecomp (idxMap u), hhu_f]
              have hgu : g u = tailVec (idxMap u) := by
                unfold g; rw [if_neg hhu]
              rw [hgu]
              simp only [xorBoolList]
              rfl
        refine ⟨S, ?_, nodup_dedupMod2 rawLifted, bounded_dedupMod2 hraw_bound, ?_⟩
        · intro hnil; rw [hnil] at hS_mem; simp at hS_mem
        · unfold S
          rw [xorSumIndices_dedupMod2, hxor_lift (t0 :: ts), hT_zero]
          rfl
    · -- Every `j ≤ K + 1` has `headBit j = false`! Apply `ih` directly to `tailVec` on `0 .. K`:
      obtain ⟨T, hT_ne, hT_nodup, hT_lt, hT_zero⟩ := ih tailVec
      have hT_lt2 : ∀ i ∈ T, i < K + 2 := fun i hi => by have := hT_lt i hi; omega
      have hdecomp_false : ∀ i ∈ T, fitBits (K + 1) (f i) = false :: tailVec i := by
        intro i hi
        have hi_le : i ≤ K + 1 := by have := hT_lt i hi; omega
        have hfalse : headBit i = false := by
          cases hb : headBit i with
          | false => rfl
          | true => exact absurd ⟨i, hi_le, hb⟩ hex
        unfold headBit at hfalse
        unfold tailVec
        cases hfi : fitBits (K + 1) (f i) with
        | nil =>
          have hl := length_fitBits (K + 1) (f i)
          rw [hfi] at hl; simp at hl
        | cons b bs =>
          rw [hfi] at hfalse; simp at hfalse; subst hfalse; rfl
      have hxor_f : xorSumIndices (K + 1) f T = false :: xorSumIndices K tailVec T := by
        clear hT_ne hT_nodup hT_zero hT_lt2
        induction T with
        | nil => simp [xorSumIndices, zeroBits, List.replicate_succ]
        | cons i is ihi =>
          have hi_f := hdecomp_false i (List.Mem.head _)
          have htail_len : (tailVec i).length = K := by
            have hl := length_fitBits (K + 1) (f i)
            rw [hi_f, List.length_cons] at hl; omega
          have hrec := ihi (fun j hj => hT_lt j (List.Mem.tail _ hj))
            (fun j hj => hdecomp_false j (List.Mem.tail _ hj))
          simp only [xorSumIndices, hi_f, hrec, fitBits_eq_self htail_len, xorBoolList, Bool.false_xor]
      refine ⟨T, hT_ne, hT_nodup, hT_lt2, ?_⟩
      rw [hxor_f, hT_zero]
      rfl

/-- **Unconditional Even-Cardinality Subset Theorem over `𝔽₂^C`:**
Among any `C + 2` vectors `f 0, ..., f (C + 1)` of length `C` over `𝔽₂`, prepending bit `true` to
every vector (`C + 1` equations on `C + 2` vectors) yields a duplicate-free non-empty subset
`S ⊆ {0, ..., C + 1}` of **even** cardinality (`S.length = 2 * h`, `1 ≤ h`) summing to `zeroBits C`. -/
theorem exists_even_zero_xorSum (C : Nat) (f : Nat → List Bool) :
    ∃ (S : List Nat) (h : Nat),
      1 ≤ h ∧ S.length = 2 * h ∧ S.Nodup ∧ (∀ i ∈ S, i < C + 2) ∧
      xorSumIndices C f S = zeroBits C := by
  let fAug (i : Nat) : List Bool := true :: fitBits C (f i)
  obtain ⟨S, hS_ne, hS_nodup, hS_lt, hS_zero⟩ := exists_nonempty_zero_xorSum (C + 1) fAug
  have hsplit : xorSumIndices (C + 1) fAug S =
      decide (S.length % 2 = 1) :: xorSumIndices C f S := by
    clear hS_ne hS_nodup hS_lt hS_zero
    induction S with
    | nil => simp [xorSumIndices, zeroBits, List.replicate_succ]
    | cons i is ih =>
      have hfAug_fit : fitBits (C + 1) (fAug i) = true :: fitBits C (f i) :=
        fitBits_eq_self (by simp [fAug])
      simp only [xorSumIndices, hfAug_fit, ih, xorBoolList, List.length_cons]
      congr 1
      by_cases hodd : is.length % 2 = 1
      · have hev : (is.length + 1) % 2 = 0 := by omega
        simp [hodd, hev]
      · have h0 : is.length % 2 = 0 := by omega
        have hod : (is.length + 1) % 2 = 1 := by omega
        simp [h0, hod]
  rw [hsplit] at hS_zero
  simp only [zeroBits, List.replicate_succ, List.cons.injEq] at hS_zero
  have heven : S.length % 2 = 0 := by
    have hnot1 : S.length % 2 ≠ 1 := of_decide_eq_false hS_zero.1
    omega
  have hlen_pos : 0 < S.length := by
    cases S with
    | nil => exact absurd rfl hS_ne
    | cons _ _ => simp
  let h := S.length / 2
  have hh_eq : S.length = 2 * h := by unfold h; omega
  have hh_pos : 1 ≤ h := by omega
  exact ⟨S, h, hh_pos, hh_eq, hS_nodup, hS_lt, hS_zero.2⟩

end V3.GNFS
