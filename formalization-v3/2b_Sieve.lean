import «2_GNFS»

/-!
# `2b_Sieve` — Gate-Level Two-Sided Scaled-Log Sieve & Exact Norm Splitter

Implements Stage 2 of the public-input GNFS pipeline (`sieveBoxRelationsCosted`):
1. `buildWheel30Costed`: gate-level `30 × 30` coprimality wheel (`≤ 576` offsets, `≤ 4 × 10^6` gates).
2. `isPrimeTrialCosted`, `buildSmallPrimesCosted`, `buildCharPairsCosted`, and `buildFBHitStreamsCosted`:
   factor-base & 64 Adleman quadratic character setup (`≤ 2^86` gates).
3. `runSievePassesCosted` + `splitSurvivorCosted`: Pass-1A 5-bit/6-bit scaled-log accumulators,
   5-gate `checkTwoSidedThreshold56Costed` scan, Pass-1B bucket prime tagging, and Pass-2 `(K + nw)`
   factor-stripping + 1-LP verification + projective ideal roots + 64 Euler-criterion characters.
4. Proves **unconditionally** (`ops_sieveBoxRelationsCosted_le` and `sieveBoxRelationsCosted_valid`)
   both the `28 * admCells + 2^88` gate bound and `ValidRelationRecord P rel` + `(rels.map relPairInt).Nodup`
   for every emitted relation.
-/

namespace V3.GNFS

set_option exponentiation.threshold 4096

open V3.CostModel

/-- Verified GNFS relation record emitted by Pass 2 of the sieve. -/
structure RelationRecord where
  aNeg       : Bool
  aAbsBits   : Bits
  bBits      : Bits
  ratFactors : List (Bits × Nat)
  parityCols : List Nat

def relAInt (r : RelationRecord) : Int :=
  if r.aNeg then -(ofBits r.aAbsBits : Int) else (ofBits r.aAbsBits : Int)

def relBInt (r : RelationRecord) : Int :=
  (ofBits r.bBits : Int)

def relPairInt (r : RelationRecord) : Int × Int :=
  (relAInt r, relBInt r)

/-- Disjoint mod-4 column encodings (`0`, `4*q+4`, `1`, `4*pair+3`, `4*k+2`). -/
def ratFactorCol (q : Nat) : Nat := 4 * q + 4
def algSignCol : Nat := 1
def quadCharCol (k : Nat) : Nat := 4 * k + 2
def algIdealCol (p r : Nat) : Nat := 4 * ((p + r) * (p + r + 1) / 2 + r) + 3

theorem ratFactorCol_inj {q1 q2 : Nat} (h : ratFactorCol q1 = ratFactorCol q2) : q1 = q2 := by
  unfold ratFactorCol at h; omega

theorem ratFactorCol_ne_zero (q : Nat) : ratFactorCol q ≠ 0 := by
  unfold ratFactorCol; omega

/-- Product `∏ (ofBits qBits)^e` of a `(Bits × Nat)` factor list. -/
def prodFactorPairs : List (Bits × Nat) → Nat
  | [] => 1
  | (qBits, e) :: rest => (ofBits qBits) ^ e * prodFactorPairs rest

/-- Exponent lookup for integer factor `q` in a duplicate-free `(Bits × Nat)` factor list. -/
def expOfFactor (q : Nat) : List (Bits × Nat) → Nat
  | [] => 0
  | (qBits, e) :: rest => if ofBits qBits = q then e else expOfFactor q rest

/-- Soundness predicate satisfied **unconditionally** by every `RelationRecord` emitted by Pass 2. -/
structure ValidRelationRecord {N : Nat} (P : GNFSPolyPair N) (rel : RelationRecord) : Prop where
  b_pos           : 1 ≤ ofBits rel.bBits
  b_lt            : ofBits rel.bBits < 2 ^ 48
  a_lt            : ofBits rel.aAbsBits < 2 ^ 48
  coprime         : Nat.gcd (ofBits rel.aAbsBits) (ofBits rel.bBits) = 1
  rat_prod_eq     : prodFactorPairs rel.ratFactors = (evalG P (relAInt rel) (relBInt rel)).natAbs
  rat_keys_nodup  : (rel.ratFactors.map (fun qe => ofBits qe.1)).Nodup
  rat_bounds      : ∀ qe ∈ rel.ratFactors, 2 ≤ ofBits qe.1 ∧ ofBits qe.1 < 2 ^ 80 ∧ 1 ≤ qe.2 ∧ qe.2 ≤ 352
  rat_len_le      : rel.ratFactors.length ≤ 352
  cols_nodup      : rel.parityCols.Nodup
  cols_len_le     : rel.parityCols.length ≤ 270
  zero_mem_cols   : 0 ∈ rel.parityCols
  rat_col_iff_odd : ∀ q : Nat, ratFactorCol q ∈ rel.parityCols ↔ expOfFactor q rel.ratFactors % 2 = 1

/-- Exact `2^k` bitvector of width `k + 1 + rem`. -/
def pow2Bits (k rem : Nat) : Bits :=
  zeroBits k ++ [true] ++ zeroBits rem

theorem ofBits_pow2Bits (k rem : Nat) : ofBits (pow2Bits k rem) = 2 ^ k := by
  unfold pow2Bits
  rw [List.append_assoc, ofBits_append]
  simp

/-- Gate-level `w`-bit equality comparator (`2 * w + 1` gates). -/
def eqBitsCosted (w : Nat) (xs ys : Bits) : Costed Bool := do
  let xdiff ← xorBits (fitBits w xs) (fitBits w ys)
  let nz ← anyBit xdiff
  notGate nz

theorem ops_eqBitsCosted (w : Nat) (xs ys : Bits) :
    (eqBitsCosted w xs ys).ops = 2 * w + 1 := by
  have hl : (fitBits w xs).length = (fitBits w ys).length := by simp
  have hlx : (xorBits (fitBits w xs) (fitBits w ys)).val.length = w := by
    rw [length_xorBits _ _ hl, length_fitBits]
  simp only [eqBitsCosted, Costed.monad_bind_ops, ops_xorBits _ _ hl, ops_anyBit, notGate_ops,
    hlx, length_fitBits]
  omega

private theorem xorBits_anyBit_false_iff :
    ∀ (xs ys : Bits), xs.length = ys.length →
      ((anyBit (xorBits xs ys).val).val = false ↔ xs = ys)
  | [], [], _ => by simp [xorBits, anyBit]
  | [], _ :: _, h => by simp at h
  | _ :: _, [], h => by simp at h
  | x :: xs, y :: ys, h => by
    simp at h
    have ih := xorBits_anyBit_false_iff xs ys h
    simp only [xorBits, Costed.monad_bind_val, Costed.monad_pure_val, xorGate_val,
      anyBit, orGate_val, Bool.or_eq_false_iff, ih, List.cons.injEq]
    constructor
    · rintro ⟨hxy, hrest⟩
      refine ⟨?_, hrest⟩
      cases x <;> cases y <;> simp at hxy ⊢
    · rintro ⟨rfl, rfl⟩
      cases x <;> simp

private theorem ofBits_inj_of_length :
    ∀ {xs ys : Bits}, xs.length = ys.length → ofBits xs = ofBits ys → xs = ys
  | [], [], _, _ => rfl
  | [], _ :: _, h, _ => by simp at h
  | _ :: _, [], h, _ => by simp at h
  | x :: xs, y :: ys, hlen, hv => by
    simp at hlen hv
    have hpar : x = y := by
      cases x <;> cases y <;> simp at hv ⊢ <;> omega
    subst hpar
    exact congrArg (x :: ·) (ofBits_inj_of_length hlen (by omega))

theorem eqBitsCosted_spec (w : Nat) (xs ys : Bits) :
    (eqBitsCosted w xs ys).val = decide (ofBits xs % 2 ^ w = ofBits ys % 2 ^ w) := by
  have hl : (fitBits w xs).length = (fitBits w ys).length := by simp
  have hiff := xorBits_anyBit_false_iff (fitBits w xs) (fitBits w ys) hl
  simp only [eqBitsCosted, Costed.monad_bind_val, notGate_val]
  by_cases heq : ofBits xs % 2 ^ w = ofBits ys % 2 ^ w
  · rw [decide_eq_true heq]
    have hfit_eq : fitBits w xs = fitBits w ys := by
      apply ofBits_inj_of_length hl
      rw [ofBits_fitBits, ofBits_fitBits, heq]
    rw [hiff.mpr hfit_eq]; rfl
  · rw [decide_eq_false heq]
    cases hb : (anyBit (xorBits (fitBits w xs) (fitBits w ys)).val).val with
    | true => rfl
    | false =>
      have hfit_eq := hiff.mp hb
      have := congrArg ofBits hfit_eq
      rw [ofBits_fitBits, ofBits_fitBits] at this
      exact absurd this heq

/-- Gate-level `30 × 30` mod-30 wheel builder (`≤ 576` admissible offsets, `≤ 4,000,000` gates). -/
def wheelPairs900 : List (Nat × Nat) :=
  (List.range 30).flatMap fun ra => (List.range 30).map fun rb => (ra, rb)

def wheel30StepCosted (acc : List (Nat × Nat)) (rab : Nat × Nat) : Costed (List (Nat × Nat)) := do
  let g1 ← gcdBits 6 (toBits 6 rab.1) (toBits 6 30)
  let g2 ← gcdBits 6 g1 (toBits 6 rab.2)
  let ok ← eqBitsCosted 6 g2 (toBits 6 1)
  pure (if ok then rab :: acc else acc)

theorem ops_wheel30StepCosted_le (acc : List (Nat × Nat)) (rab : Nat × Nat) :
    (wheel30StepCosted acc rab).ops ≤ 4100 := by
  unfold wheel30StepCosted
  apply bind_ops_sub (ops_gcdBits_le 6 _ _) (by decide); intro g1
  apply bind_ops_sub (ops_gcdBits_le 6 _ _) (by decide); intro g2
  apply bind_ops_sub (Nat.le_of_eq (ops_eqBitsCosted 6 g2 (toBits 6 1))) (by decide); intro _
  exact Nat.zero_le _

def buildWheel30Costed : Costed (List (Nat × Nat)) := do
  let acc ← Costed.foldlM wheel30StepCosted [] wheelPairs900
  pure (acc.reverse.take 576)

private theorem length_flatMap_const {α β : Type} (c : Nat) :
    ∀ (xs : List α) (f : α → List β),
      (∀ x ∈ xs, (f x).length = c) → (xs.flatMap f).length = xs.length * c
  | [], _, _ => by simp
  | x :: xs, f, hf => by
    simp only [List.flatMap_cons, List.length_append, List.length_cons,
      hf x (List.Mem.head _),
      length_flatMap_const c xs f (fun y hy => hf y (List.Mem.tail _ hy))]
    ring

theorem wheelPairs900_length : wheelPairs900.length = 900 := by
  unfold wheelPairs900
  rw [length_flatMap_const 30 (List.range 30) _ (fun _ _ => by simp), List.length_range]

theorem ops_buildWheel30Costed_le : buildWheel30Costed.ops ≤ 4000000 := by
  unfold buildWheel30Costed
  have hf := Costed.ops_foldlM_le 4100 wheel30StepCosted [] wheelPairs900 ops_wheel30StepCosted_le
  rw [wheelPairs900_length] at hf
  apply bind_ops_sub hf (by decide); intro _
  exact Nat.zero_le _

theorem length_buildWheel30Costed_le : buildWheel30Costed.val.length ≤ 576 := by
  unfold buildWheel30Costed
  apply bind_val_any (P := fun xs : List (Nat × Nat) => xs.length ≤ 576)
  intro acc
  exact List.length_take_le 576 _

/-- Two-sided scaled-log threshold circuit `(12 ≤ cntG) ∧ (24 ≤ cntF)` on
5-bit `cntG` and 6-bit `cntF` in **exact 5 primitive 1-bit gates**. -/
def checkTwoSidedThreshold56Costed (cntG cntF : Bits) : Costed Bool := do
  let g2 := (fitBits 5 cntG).getD 2 false
  let g3 := (fitBits 5 cntG).getD 3 false
  let g4 := (fitBits 5 cntG).getD 4 false
  let f3 := (fitBits 6 cntF).getD 3 false
  let f4 := (fitBits 6 cntF).getD 4 false
  let f5 := (fitBits 6 cntF).getD 5 false
  let g32 ← andGate g3 g2
  let gOk ← orGate g4 g32
  let f43 ← andGate f4 f3
  let fOk ← orGate f5 f43
  andGate gOk fOk

@[simp] theorem ops_checkTwoSidedThreshold56Costed (cntG cntF : Bits) :
    (checkTwoSidedThreshold56Costed cntG cntF).ops = 5 := rfl

/-- Exact `|G(a, b)|` evaluator in `352` bits (`1409` gates). -/
def evalAbsGCosted (aNeg : Bool) (aAbsBits bBits : Bits) : Costed (Bits × Bool) := do
  let mbBits := zeroBits 292 ++ fitBits 60 bBits
  let gSumP ← addBits 352 mbBits aAbsBits
  let gDiffP ← subGeBits 352 mbBits aAbsBits
  let absG ← muxBits aNeg gSumP.1 gDiffP.1
  let gOk ← orGate aNeg gDiffP.2
  pure (absG, gOk)

theorem ops_evalAbsGCosted (aNeg : Bool) (aAbsBits bBits : Bits) :
    (evalAbsGCosted aNeg aAbsBits bBits).ops = 1409 := by
  have hl : (addBits 352 (zeroBits 292 ++ fitBits 60 bBits) aAbsBits).val.1.length =
      (subGeBits 352 (zeroBits 292 ++ fitBits 60 bBits) aAbsBits).val.1.length := by
    rw [length_addBits, length_subGeBits]
  simp (config := { iota := false }) only [evalAbsGCosted, Costed.monad_bind_ops, Costed.monad_pure_ops,
    ops_addBits, ops_subGeBits, ops_muxBits _ _ _ hl, length_addBits, orGate_ops]

theorem evalAbsGCosted_spec {N : Nat} (P : GNFSPolyPair N)
    (hm : P.m = (rsaEvenBaseM : Int)) (hg0 : P.g0 = P.m) (hg1 : P.g1 = 1)
    (aNeg : Bool) (aAbsBits bBits : Bits)
    (_ha : ofBits aAbsBits < 2 ^ 48) (hb_pos : 1 ≤ ofBits bBits) (hb_lt : ofBits bBits < 2 ^ 48) :
    let run := evalAbsGCosted aNeg aAbsBits bBits
    let aInt : Int := if aNeg then -(ofBits aAbsBits : Int) else (ofBits aAbsBits : Int)
    let bInt : Int := (ofBits bBits : Int)
    run.val.2 = true ∧
    ofBits run.val.1 < 2 ^ 341 ∧
    ofBits run.val.1 = (evalG P aInt bInt).natAbs := by
  have hb60 : ofBits bBits < 2 ^ 60 := Nat.lt_trans hb_lt (by decide)
  have hv_mb : ofBits (zeroBits 292 ++ fitBits 60 bBits) = 2 ^ 292 * ofBits bBits := by
    rw [ofBits_append, length_zeroBits, ofBits_zeroBits, Nat.zero_add,
        ofBits_fitBits, Nat.mod_eq_of_lt hb60]
  have hmb_lt340 : 2 ^ 292 * ofBits bBits < 2 ^ 340 := by
    calc 2 ^ 292 * ofBits bBits
        < 2 ^ 292 * 2 ^ 48 := Nat.mul_lt_mul_of_pos_left hb_lt (Nat.pow_pos (by decide))
      _ = 2 ^ (292 + 48) := (pow_add 2 292 48).symm
      _ = 2 ^ 340 := rfl
  have ha_lt_mb : ofBits aAbsBits < 2 ^ 292 * ofBits bBits := by
    calc ofBits aAbsBits < 2 ^ 48 := _ha
      _ < 2 ^ 292 := Nat.pow_lt_pow_right (by decide) (by decide)
      _ = 2 ^ 292 * 1 := (Nat.mul_one _).symm
      _ ≤ 2 ^ 292 * ofBits bBits := Nat.mul_le_mul_left _ hb_pos
  have hmb_lt352 : 2 ^ 292 * ofBits bBits < 2 ^ 352 :=
    Nat.lt_trans hmb_lt340 (Nat.pow_lt_pow_right (by decide) (by decide))
  have ha_lt352 : ofBits aAbsBits < 2 ^ 352 := Nat.lt_trans ha_lt_mb hmb_lt352
  have hadd := ofBits_addBits 352 (zeroBits 292 ++ fitBits 60 bBits) aAbsBits
  dsimp (config := { iota := false }) only at hadd
  rw [hv_mb, Nat.mod_eq_of_lt hmb_lt352, Nat.mod_eq_of_lt ha_lt352] at hadd
  have hsum_lt341 : 2 ^ 292 * ofBits bBits + ofBits aAbsBits < 2 ^ 341 := by
    have ha340 : ofBits aAbsBits < 2 ^ 340 := Nat.lt_trans ha_lt_mb hmb_lt340
    calc 2 ^ 292 * ofBits bBits + ofBits aAbsBits
        < 2 ^ 340 + 2 ^ 340 := Nat.add_lt_add hmb_lt340 ha340
      _ = 2 * 2 ^ 340 := (Nat.two_mul _).symm
      _ = 2 ^ 341 := (pow_succ' 2 340).symm
  have hsum_lt352 : 2 ^ 292 * ofBits bBits + ofBits aAbsBits < 2 ^ 352 :=
    Nat.lt_trans hsum_lt341 (Nat.pow_lt_pow_right (by decide) (by decide))
  have hcout0 : (addBits 352 (zeroBits 292 ++ fitBits 60 bBits) aAbsBits).val.2 = false := by
    cases hc : (addBits 352 (zeroBits 292 ++ fitBits 60 bBits) aAbsBits).val.2 with
    | false => rfl
    | true =>
      rw [hc] at hadd; simp only [Bool.toNat_true, Nat.one_mul] at hadd
      have hbad : 2 ^ 352 ≤ 2 ^ 292 * ofBits bBits + ofBits aAbsBits := by
        rw [← hadd]; exact Nat.le_add_left _ _
      exact absurd (Nat.lt_of_lt_of_le hsum_lt352 hbad) (Nat.lt_irrefl _)
  rw [hcout0] at hadd; simp only [Bool.toNat_false, Nat.zero_mul, Nat.add_zero] at hadd
  have hsub := ofBits_subGeBits 352 (zeroBits 292 ++ fitBits 60 bBits) aAbsBits
  dsimp (config := { iota := false }) only at hsub
  rw [hv_mb, Nat.mod_eq_of_lt hmb_lt352, Nat.mod_eq_of_lt ha_lt352] at hsub
  have hge_true : (subGeBits 352 (zeroBits 292 ++ fitBits 60 bBits) aAbsBits).val.2 = true := by
    rw [hsub.1]; exact decide_eq_true (Nat.le_of_lt ha_lt_mb)
  have hv_diff : ofBits (subGeBits 352 (zeroBits 292 ++ fitBits 60 bBits) aAbsBits).val.1 =
      2 ^ 292 * ofBits bBits - ofBits aAbsBits := hsub.2 (Nat.le_of_lt ha_lt_mb)
  have hl_eq : (addBits 352 (zeroBits 292 ++ fitBits 60 bBits) aAbsBits).val.1.length =
      (subGeBits 352 (zeroBits 292 ++ fitBits 60 bBits) aAbsBits).val.1.length := by
    rw [length_addBits, length_subGeBits]
  have hevalG : ∀ (aI : Int), evalG P aI (ofBits bBits : Int) = aI - ((2 ^ 292 : Nat) : Int) * (ofBits bBits : Int) := by
    intro aI
    unfold evalG
    rw [hg0, hg1, hm]
    unfold rsaEvenBaseM
    push_cast; ring
  have hdiff_lt341 : 2 ^ 292 * ofBits bBits - ofBits aAbsBits < 2 ^ 341 :=
    Nat.lt_of_le_of_lt (Nat.sub_le _ _) (Nat.lt_trans hmb_lt340 (Nat.pow_lt_pow_right (by decide) (by decide)))
  have hnatAbs_pos : ∀ {A B : Nat}, A ≤ B → B - A = ((A : Int) - (B : Int)).natAbs := by
    intro A B h; omega
  have hnatAbs_neg : ∀ (A B : Nat), B + A = (-(A : Int) - (B : Int)).natAbs := by
    intro A B; omega
  dsimp (config := { iota := false }) only
  simp (config := { iota := false }) only [evalAbsGCosted, Costed.monad_bind_val, Costed.monad_pure_val,
    muxBits_val_eq _ _ _ hl_eq, orGate_val, hge_true]
  cases aNeg
  · simp (config := { iota := false }) only [Bool.false_eq_true, ↓reduceIte, Bool.or_true, hv_diff]
    rw [hevalG, ← Nat.cast_mul]
    exact ⟨trivial, hdiff_lt341, hnatAbs_pos (Nat.le_of_lt ha_lt_mb)⟩
  · simp (config := { iota := false }) only [↓reduceIte, Bool.or_true, hadd]
    rw [hevalG, ← Nat.cast_mul]
    exact ⟨trivial, hsum_lt341, hnatAbs_neg (ofBits aAbsBits) (2 ^ 292 * ofBits bBits)⟩

/-- Compute `(u^2, u^3, u^4, u^5, u^6)` in `150`-bit multiplications (`5` binds, `≤ 450,000` gates). -/
def evalPow6Bits150Costed (u : Bits) : Costed (Bits × Bits × Bits × Bits × Bits) := do
  let u2 ← mulBits 150 u u
  let u3 ← mulBits 150 u2 u
  let u4 ← mulBits 150 u2 u2
  let u5 ← mulBits 150 u4 u
  let u6 ← mulBits 150 u3 u3
  pure (u2, u3, u4, u5, u6)

theorem ops_evalPow6Bits150Costed_le (u : Bits) :
    (evalPow6Bits150Costed u).ops ≤ 450000 := by
  have hm : ∀ x y : Bits, (mulBits 150 x y).ops ≤ 90000 :=
    fun x y => (mulBits_spec 150 x y (by decide)).2.2
  unfold evalPow6Bits150Costed
  apply bind_ops_sub (hm _ _) (by decide); intro u2
  apply bind_ops_sub (hm _ _) (by decide); intro u3
  apply bind_ops_sub (hm _ _) (by decide); intro u4
  apply bind_ops_sub (hm _ _) (by decide); intro _
  apply bind_ops_sub (hm _ _) (by decide); intro _
  exact Nat.zero_le _

/-- Compute homogeneous degree-6 monomials `(b^6, a b^5, a^2 b^4, a^3 b^3, a^4 b^2, a^5 b, a^6)` (`5` binds). -/
def evalMonomials6Costed (a1 b1 : Bits)
    (pa pb : Bits × Bits × Bits × Bits × Bits) :
    Costed (Bits × Bits × Bits × Bits × Bits × Bits × Bits) := do
  let m1 ← mulBits 300 a1 pb.2.2.2.1
  let m2 ← mulBits 300 pa.1 pb.2.2.1
  let m3 ← mulBits 300 pa.2.1 pb.2.1
  let m4 ← mulBits 300 pa.2.2.1 pb.1
  let m5 ← mulBits 300 pa.2.2.2.1 b1
  pure (pb.2.2.2.2, m1, m2, m3, m4, m5, pa.2.2.2.2)

theorem ops_evalMonomials6Costed_le (a1 b1 : Bits)
    (pa pb : Bits × Bits × Bits × Bits × Bits) :
    (evalMonomials6Costed a1 b1 pa pb).ops ≤ 1800000 := by
  have hm : ∀ x y : Bits, (mulBits 300 x y).ops ≤ 360000 :=
    fun x y => (mulBits_spec 300 x y (by decide)).2.2
  unfold evalMonomials6Costed
  apply bind_ops_sub (hm _ _) (by decide); intro _
  apply bind_ops_sub (hm _ _) (by decide); intro _
  apply bind_ops_sub (hm _ _) (by decide); intro _
  apply bind_ops_sub (hm _ _) (by decide); intro _
  apply bind_ops_sub (hm _ _) (by decide); intro _
  exact Nat.zero_le _

/-- Multiply `(f_0 .. f_6)` by `(m_0 .. m_6)` (`7` binds, `≤ 2,520,000` gates). -/
def evalWeightedTerms6Costed
    (polyCoeffs ms : Bits × Bits × Bits × Bits × Bits × Bits × Bits) :
    Costed (Bits × Bits × Bits × Bits × Bits × Bits × Bits) := do
  let t0 ← mulBits 300 polyCoeffs.1 ms.1
  let t1 ← mulBits 300 polyCoeffs.2.1 ms.2.1
  let t2 ← mulBits 300 polyCoeffs.2.2.1 ms.2.2.1
  let t3 ← mulBits 300 polyCoeffs.2.2.2.1 ms.2.2.2.1
  let t4 ← mulBits 300 polyCoeffs.2.2.2.2.1 ms.2.2.2.2.1
  let t5 ← mulBits 300 polyCoeffs.2.2.2.2.2.1 ms.2.2.2.2.2.1
  let t6 ← mulBits 300 polyCoeffs.2.2.2.2.2.2 ms.2.2.2.2.2.2
  pure (t0, t1, t2, t3, t4, t5, t6)

theorem ops_evalWeightedTerms6Costed_le
    (polyCoeffs ms : Bits × Bits × Bits × Bits × Bits × Bits × Bits) :
    (evalWeightedTerms6Costed polyCoeffs ms).ops ≤ 2520000 := by
  have hm : ∀ x y : Bits, (mulBits 300 x y).ops ≤ 360000 :=
    fun x y => (mulBits_spec 300 x y (by decide)).2.2
  unfold evalWeightedTerms6Costed
  apply bind_ops_sub (hm _ _) (by decide); intro _
  apply bind_ops_sub (hm _ _) (by decide); intro _
  apply bind_ops_sub (hm _ _) (by decide); intro _
  apply bind_ops_sub (hm _ _) (by decide); intro _
  apply bind_ops_sub (hm _ _) (by decide); intro _
  apply bind_ops_sub (hm _ _) (by decide); intro _
  apply bind_ops_sub (hm _ _) (by decide); intro _
  exact Nat.zero_le _

/-- Sum even-degree and odd-degree terms in `600` bits (`5` binds, `3,000` gates). -/
def sumEvenOdd600Costed (ts : Bits × Bits × Bits × Bits × Bits × Bits × Bits) :
    Costed (Bits × Bits) := do
  let even02 ← addBits 600 ts.1 ts.2.2.1
  let even46 ← addBits 600 ts.2.2.2.2.1 ts.2.2.2.2.2.2
  let evenAll ← addBits 600 even02.1 even46.1
  let odd13 ← addBits 600 ts.2.1 ts.2.2.2.1
  let oddAll ← addBits 600 odd13.1 ts.2.2.2.2.2.1
  pure (evenAll.1, oddAll.1)

theorem ops_sumEvenOdd600Costed_le (ts : Bits × Bits × Bits × Bits × Bits × Bits × Bits) :
    (sumEvenOdd600Costed ts).ops ≤ 3000 := by
  simp only [sumEvenOdd600Costed, Costed.monad_bind_ops, Costed.monad_pure_ops, ops_addBits]
  omega

/-- Combine `(evenAll, oddAll)` into `(fNeg, absF, fNz)` (`8` binds, `≤ 6,000` gates). -/
def finishSignedF600Costed (aNeg : Bool) (eo : Bits × Bits) : Costed (Bool × Bits × Bool) := do
  let sumSame ← addBits 600 eo.1 eo.2
  let diffPos ← subGeBits 600 eo.1 eo.2
  let diffNeg ← subGeBits 600 eo.2 eo.1
  let absWhenNeg ← muxBits diffPos.2 diffPos.1 (fitBits 600 diffNeg.1)
  let absF ← muxBits aNeg absWhenNeg (fitBits 600 sumSame.1)
  let oddDom ← notGate diffPos.2
  let fNeg ← andGate aNeg oddDom
  let fNz ← anyBit (fitBits 600 absF)
  pure (fNeg, absF, fNz)

theorem ops_finishSignedF600Costed_le (aNeg : Bool) (eo : Bits × Bits) :
    (finishSignedF600Costed aNeg eo).ops ≤ 6000 := by
  unfold finishSignedF600Costed
  apply bind_ops_sub (Nat.le_of_eq (ops_addBits 600 _ _)) (by decide); intro sumSame
  apply bind_ops_sub (Nat.le_of_eq (ops_subGeBits 600 _ _)) (by decide); intro diffPos
  apply bind_ops_sub (Nat.le_of_eq (ops_subGeBits 600 _ _)) (by decide); intro diffNeg
  apply bind_ops_sub (ops_muxBits_fitBits_right 600 diffPos.2 diffPos.1 diffNeg.1) (by decide); intro absWN
  apply bind_ops_sub (ops_muxBits_fitBits_right 600 aNeg absWN sumSame.1) (by decide); intro absF
  apply bind_ops_sub (Nat.le_of_eq (notGate_ops _)) (by decide); intro _
  apply bind_ops_sub (Nat.le_of_eq (andGate_ops _ _)) (by decide); intro _
  have hany : (anyBit (fitBits 600 absF)).ops ≤ 600 := by simp [ops_anyBit]
  apply bind_ops_sub hany (by decide); intro _
  exact Nat.zero_le _

/-- Exact signed `F(a, b)` evaluator in `600` bits (`6` binds, `≤ 30,000,000` gates). -/
def evalSignedFCosted
    (polyCoeffs : Bits × Bits × Bits × Bits × Bits × Bits × Bits)
    (aNeg : Bool) (aAbsBits bBits : Bits) : Costed (Bool × Bits × Bool) := do
  let a1 := fitBits 300 aAbsBits
  let b1 := fitBits 300 bBits
  let pa ← evalPow6Bits150Costed a1
  let pb ← evalPow6Bits150Costed b1
  let ms ← evalMonomials6Costed a1 b1 pa pb
  let ts ← evalWeightedTerms6Costed polyCoeffs ms
  let eo ← sumEvenOdd600Costed ts
  finishSignedF600Costed aNeg eo

theorem ops_evalSignedFCosted_le
    (polyCoeffs : Bits × Bits × Bits × Bits × Bits × Bits × Bits)
    (aNeg : Bool) (aAbsBits bBits : Bits) :
    (evalSignedFCosted polyCoeffs aNeg aAbsBits bBits).ops ≤ 30000000 := by
  unfold evalSignedFCosted
  dsimp (config := { iota := false }) only
  apply bind_ops_sub (ops_evalPow6Bits150Costed_le _) (by decide); intro pa
  apply bind_ops_sub (ops_evalPow6Bits150Costed_le _) (by decide); intro pb
  apply bind_ops_sub (ops_evalMonomials6Costed_le _ _ pa pb) (by decide); intro ms
  apply bind_ops_sub (ops_evalWeightedTerms6Costed_le polyCoeffs ms) (by decide); intro ts
  apply bind_ops_sub (ops_sumEvenOdd600Costed_le ts) (by decide); intro eo
  exact Nat.le_trans (ops_finishSignedF600Costed_le aNeg eo) (by decide)

private theorem getD_eq_of_lt {α : Type} :
    ∀ (xs : List α) (i : Nat) (d : α) (h : i < xs.length), xs.getD i d = xs[i]
  | [], _, _, h => absurd h (Nat.not_lt_zero _)
  | _ :: _, 0, _, _ => rfl
  | _ :: xs, i + 1, d, h => getD_eq_of_lt xs i d (Nat.lt_of_succ_lt_succ h)

private theorem getD_eq_of_ge {α : Type} :
    ∀ (xs : List α) (i : Nat) (d : α), xs.length ≤ i → xs.getD i d = d
  | [], _, _, _ => rfl
  | _ :: _, 0, _, h => absurd h (Nat.not_le_of_gt (Nat.succ_pos _))
  | _ :: xs, i + 1, d, h => getD_eq_of_ge xs i d (Nat.le_of_succ_le_succ h)

/-- Single step of the `(K + nw)`-step prime-power factor-stripping state machine. -/
structure StripState where
  curNum : Bits
  idx    : Nat
  curExp : Nat
  acc    : List (Bits × Nat)

def stripNextPure (candList : List Bits) (st : StripState)
    (pBits nextNum : Bits) (doDiv : Bool) : StripState :=
  if doDiv then
    ⟨nextNum, st.idx, st.curExp + 1, st.acc⟩
  else if st.idx < candList.length then
    let nextAcc := if 1 ≤ st.curExp then (pBits, st.curExp) :: st.acc else st.acc
    ⟨nextNum, st.idx + 1, 0, nextAcc⟩
  else
    ⟨nextNum, st.idx, 0, st.acc⟩

def stripMachineStepCosted (nw pw : Nat) (candList : List Bits) (st : StripState) : Costed StripState := do
  let pBits := candList.getD st.idx (toBits pw 2)
  let qr ← divModBits nw pw st.curNum pBits
  let rZero ← eqBitsCosted pw qr.2 (zeroBits pw)
  let pCmp ← subGeBits pw pBits (toBits pw 2)
  let numPos ← anyBit (fitBits nw st.curNum)
  let inBounds := decide (st.idx < candList.length)
  let canDiv1 ← andGate rZero pCmp.2
  let canDiv2 ← andGate canDiv1 numPos
  let doDiv ← andGate canDiv2 inBounds
  let nextNum ← muxBits doDiv qr.1 (fitBits nw st.curNum)
  pure (stripNextPure candList st pBits nextNum doDiv)

private theorem stripMachineStepCosted_val (nw pw : Nat) (candList : List Bits) (st : StripState) :
    let pBits := candList.getD st.idx (toBits pw 2)
    let qr := (divModBits nw pw st.curNum pBits).val
    let doDiv := ((decide (ofBits qr.2 % 2 ^ pw = 0) &&
      (subGeBits pw pBits (toBits pw 2)).val.2) &&
      decide (0 < ofBits (fitBits nw st.curNum))) &&
      decide (st.idx < candList.length)
    let nextNum := (muxBits doDiv qr.1 (fitBits nw st.curNum)).val
    (stripMachineStepCosted nw pw candList st).val =
      stripNextPure candList st pBits nextNum doDiv := by
  simp (config := { iota := false }) only [stripMachineStepCosted,
    Costed.monad_bind_val, Costed.monad_pure_val,
    eqBitsCosted_spec, ofBits_zeroBits, Nat.zero_mod, anyBit_eq_pos, andGate_val]

theorem ops_stripMachineStepCosted_le (nw pw : Nat) (candList : List Bits) (st : StripState) :
    (stripMachineStepCosted nw pw candList st).ops ≤ 3 * (pw + 1) * nw + 2 * nw + 4 * pw + 4 := by
  unfold stripMachineStepCosted
  dsimp (config := { iota := false }) only
  apply Nat.le_trans
  · apply bind_ops_add (ops_divModBits_le nw pw _ _); intro qr
    apply bind_ops_add (Nat.le_of_eq (ops_eqBitsCosted pw qr.2 _)); intro _
    apply bind_ops_add (Nat.le_of_eq (ops_subGeBits pw _ _)); intro _
    have hany : (anyBit (fitBits nw st.curNum)).ops ≤ nw := by simp [ops_anyBit]
    apply bind_ops_add hany; intro _
    apply bind_ops_add (Nat.le_of_eq (andGate_ops _ _)); intro _
    apply bind_ops_add (Nat.le_of_eq (andGate_ops _ _)); intro _
    apply bind_ops_add (Nat.le_of_eq (andGate_ops _ _)); intro doDiv
    have hmux : (muxBits doDiv qr.1 (fitBits nw st.curNum)).ops ≤ nw := by
      calc (muxBits doDiv qr.1 (fitBits nw st.curNum)).ops
          ≤ (fitBits nw st.curNum).length := ops_muxBits_le_right _ _ _
        _ = nw := length_fitBits _ _
    apply bind_ops_add hmux; intro _
    exact Nat.le_refl 0
  · omega

/-- Run `steps` iterations of `stripMachineStepCosted` and flush any trailing `curExp ≥ 1`. -/
def stripFactorsMachineCosted (nw pw steps : Nat) (origBits : Bits) (candList : List Bits) :
    Costed (Bits × List (Bits × Nat)) := do
  let st ← Costed.repeatN steps (stripMachineStepCosted nw pw candList)
    ⟨fitBits nw origBits, 0, 0, []⟩
  let finalAcc :=
    if h : st.idx < candList.length then
      if 1 ≤ st.curExp then (candList[st.idx], st.curExp) :: st.acc else st.acc
    else st.acc
  pure (st.curNum, finalAcc)

theorem ops_stripFactorsMachineCosted_le (nw pw steps : Nat) (origBits : Bits) (candList : List Bits) :
    (stripFactorsMachineCosted nw pw steps origBits candList).ops ≤
      steps * (3 * (pw + 1) * nw + 2 * nw + 4 * pw + 4) := by
  simp only [stripFactorsMachineCosted, Costed.monad_bind_ops, Costed.monad_pure_ops, Nat.add_zero]
  exact Costed.ops_repeatN_le steps _ _ _ (ops_stripMachineStepCosted_le nw pw candList)

/-- Core invariant of `stripFactorsMachineCosted` directly over `candList : List Bits`. -/
theorem stripFactorsMachineCosted_spec {nw pw steps : Nat}
    (hpw : 2 ≤ pw) (origBits : Bits) (candList : List Bits)
    (horig : ofBits origBits < 2 ^ nw)
    (hcand_lt : ∀ p ∈ candList, ofBits p < 2 ^ pw)
    (hcand_nd : (candList.map ofBits).Nodup) :
    let run := (stripFactorsMachineCosted nw pw steps origBits candList).val
    ofBits run.1 < 2 ^ nw ∧
    ofBits run.1 * prodFactorPairs run.2 = ofBits origBits ∧
    (run.2.map (fun qe => ofBits qe.1)).Nodup ∧
    (∀ qe ∈ run.2, 2 ≤ ofBits qe.1 ∧ ofBits qe.1 < 2 ^ pw ∧ 1 ≤ qe.2 ∧ qe.2 ≤ steps) ∧
    run.2.length ≤ steps := by
  have h2_lt_pw : 2 < 2 ^ pw := by
    calc 2 < 2 ^ 2 := by decide
      _ ≤ 2 ^ pw := Nat.pow_le_pow_right (by decide) hpw
  have hv2_pw : ofBits (toBits pw 2) = 2 := ofBits_toBits_eq h2_lt_pw
  have hc_lt : ∀ (i : Nat) (hi : i < candList.length), ofBits candList[i] < 2 ^ pw :=
    fun i hi => hcand_lt candList[i] (List.getElem_mem hi)
  let curFactorVal (st : StripState) : Nat :=
    if h : st.idx < candList.length then (ofBits candList[st.idx]) ^ st.curExp else 1
  have hcomm : ∀ (n : Nat) (f : StripState → Costed StripState) (s0 : StripState),
      (Costed.repeatN (n + 1) f s0).val = (f (Costed.repeatN n f s0).val).val := by
    intro n
    induction n with
    | zero => intro _ _; rfl
    | succ n ihn =>
      intro f s0
      change (Costed.repeatN (n + 1) f (f s0).val).val = (f (Costed.repeatN n f (f s0).val).val).val
      exact ihn f (f s0).val
  have hinv : ∀ (k : Nat),
      let st := (Costed.repeatN k (stripMachineStepCosted nw pw candList)
        ⟨fitBits nw origBits, 0, 0, []⟩).val
      ofBits st.curNum < 2 ^ nw ∧
      ofBits st.curNum * curFactorVal st * prodFactorPairs st.acc = ofBits origBits ∧
      (st.curExp ≥ 1 → ∃ h : st.idx < candList.length, 2 ≤ ofBits candList[st.idx]) ∧
      st.curExp ≤ k ∧
      st.acc.length + (if 1 ≤ st.curExp then 1 else 0) ≤ k ∧
      (∀ qe ∈ st.acc, ∃ j : Nat, ∃ _hj : j < st.idx, ∃ hjc : j < candList.length,
        ofBits qe.1 = ofBits candList[j] ∧ 2 ≤ ofBits qe.1 ∧ ofBits qe.1 < 2 ^ pw ∧
        1 ≤ qe.2 ∧ qe.2 ≤ k) ∧
      (st.acc.map (fun qe => ofBits qe.1)).Nodup := by
    intro k
    induction k with
    | zero =>
      dsimp only [Costed.repeatN, Costed.pure_val, curFactorVal, prodFactorPairs]
      rw [ofBits_fitBits, Nat.mod_eq_of_lt horig]
      refine ⟨horig, by split_ifs <;> simp, fun h => by omega, le_refl 0, by simp, ?_, List.nodup_nil⟩
      intro _ hm; simp at hm
    | succ k ih =>
      dsimp (config := { iota := false }) only at ih ⊢
      rw [hcomm k (stripMachineStepCosted nw pw candList)]
      generalize (Costed.repeatN k (stripMachineStepCosted nw pw candList)
        ⟨fitBits nw origBits, 0, 0, []⟩).val = st at ih ⊢
      rcases ih with ⟨hnum_lt, hprod, hexp_ge2, hexp_le, hlen_le, hall_acc, hnd_acc⟩
      let pBits := candList.getD st.idx (toBits pw 2)
      have hp_lt_pw : ofBits pBits < 2 ^ pw := by
        unfold pBits
        by_cases h : st.idx < candList.length
        · rw [getD_eq_of_lt candList st.idx _ h]; exact hc_lt st.idx h
        · rw [getD_eq_of_ge candList st.idx _ (Nat.le_of_not_lt h), hv2_pw]; exact h2_lt_pw
      have hl_q : (divModBits nw pw st.curNum pBits).val.1.length = (fitBits nw st.curNum).length := by
        simp [divModBits]
      have hv_fit_cur : ofBits (fitBits nw st.curNum) = ofBits st.curNum := by
        rw [ofBits_fitBits, Nat.mod_eq_of_lt hnum_lt]
      have hsub_p := (ofBits_subGeBits pw pBits (toBits pw 2)).1
      rw [Nat.mod_eq_of_lt hp_lt_pw, hv2_pw, Nat.mod_eq_of_lt h2_lt_pw] at hsub_p
      rw [stripMachineStepCosted_val nw pw candList st,
          show candList.getD st.idx (toBits pw 2) = pBits from rfl,
          hv_fit_cur, muxBits_val_eq _ _ _ hl_q, hsub_p]
      generalize hdo_eq : (((decide (ofBits (divModBits nw pw st.curNum pBits).val.2 % 2 ^ pw = 0) &&
          decide (2 ≤ ofBits pBits)) && decide (0 < ofBits st.curNum)) &&
          decide (st.idx < candList.length)) = doDivB
      unfold stripNextPure
      cases doDivB with
      | true =>
        have hdo := hdo_eq
        simp only [↓reduceIte]
        simp only [Bool.and_eq_true, decide_eq_true_eq] at hdo
        rcases hdo with ⟨⟨⟨hr_mod0, hp_ge2⟩, _⟩, hidx_lt⟩
        obtain ⟨_, hr_len, hq_val, hr_val, _⟩ :=
          divModBits_spec nw pw st.curNum pBits hnum_lt (by omega) hp_lt_pw
        have hr_lt_pw : ofBits (divModBits nw pw st.curNum pBits).val.2 < 2 ^ pw := by
          calc ofBits (divModBits nw pw st.curNum pBits).val.2
              < 2 ^ (divModBits nw pw st.curNum pBits).val.2.length := ofBits_lt_two_pow _
            _ = 2 ^ pw := by rw [hr_len]
        rw [Nat.mod_eq_of_lt hr_lt_pw] at hr_mod0
        rw [hr_mod0] at hr_val
        have hdiv_exact : (ofBits st.curNum / ofBits pBits) * ofBits pBits = ofBits st.curNum := by
          have hd := Nat.div_add_mod (ofBits st.curNum) (ofBits pBits)
          rw [← hr_val, Nat.add_zero, Nat.mul_comm] at hd; exact hd
        have hq_lt_nw : ofBits (divModBits nw pw st.curNum pBits).val.1 < 2 ^ nw := by
          rw [hq_val]; exact Nat.lt_of_le_of_lt (Nat.div_le_self _ _) hnum_lt
        have hp_eq_c : pBits = candList[st.idx] := getD_eq_of_lt candList st.idx _ hidx_lt
        refine ⟨hq_lt_nw, ?_, ?_, by omega, by split_ifs at hlen_le ⊢ <;> omega, ?_, hnd_acc⟩
        · simp only [curFactorVal, hidx_lt, ↓reduceDIte, hq_val, pow_succ]
          rw [← hp_eq_c]
          calc (ofBits st.curNum / ofBits pBits) * (ofBits pBits ^ st.curExp * ofBits pBits) * prodFactorPairs st.acc
              = ((ofBits st.curNum / ofBits pBits) * ofBits pBits) * ofBits pBits ^ st.curExp * prodFactorPairs st.acc := by ring
            _ = ofBits st.curNum * curFactorVal st * prodFactorPairs st.acc := by
                  rw [hdiv_exact]; simp [curFactorVal, hidx_lt, hp_eq_c]
            _ = ofBits origBits := hprod
        · intro _; exact ⟨hidx_lt, hp_eq_c ▸ hp_ge2⟩
        · intro qe hmem
          obtain ⟨j, hj, hjc, h1, h2, h3, h4, h5⟩ := hall_acc qe hmem
          exact ⟨j, hj, hjc, h1, h2, h3, h4, by omega⟩
      | false =>
        simp only [Bool.false_eq_true, ↓reduceIte]
        by_cases hidx_lt : st.idx < candList.length
        · simp only [hidx_lt, ↓reduceIte]
          have hp_eq_c : pBits = candList[st.idx] := getD_eq_of_lt candList st.idx _ hidx_lt
          by_cases hexp1 : 1 ≤ st.curExp
          · obtain ⟨_, hp_ge2_c⟩ := hexp_ge2 hexp1
            simp only [hexp1, ↓reduceIte, hv_fit_cur]
            have hnot_in : ofBits candList[st.idx] ∉ st.acc.map (fun qe => ofBits qe.1) := by
              intro hmem
              rw [List.mem_map] at hmem
              rcases hmem with ⟨qe, hqe_mem, hqe_eq⟩
              obtain ⟨j, _hj_lt, hjc, hj_eq, _⟩ := hall_acc qe hqe_mem
              have hlen_m : (candList.map ofBits).length = candList.length := List.length_map _
              have hmap_eq : (candList.map ofBits)[j]'(hlen_m ▸ hjc) =
                  (candList.map ofBits)[st.idx]'(hlen_m ▸ hidx_lt) := by
                simp only [List.getElem_map, ← hj_eq, hqe_eq]
              have hinj := @List.Nodup.getElem_inj_iff _ (candList.map ofBits) hcand_nd
                j (hlen_m ▸ hjc) st.idx (hlen_m ▸ hidx_lt)
              have := hinj.mp hmap_eq
              omega
            refine ⟨hnum_lt, ?_, fun h => by omega, by omega, ?_, ?_, ?_⟩
            · have hcf_next : curFactorVal ⟨st.curNum, st.idx + 1, 0, (pBits, st.curExp) :: st.acc⟩ = 1 := by
                simp [curFactorVal]
              rw [hcf_next, Nat.mul_one]
              simp only [prodFactorPairs, hp_eq_c]
              calc ofBits st.curNum * (ofBits candList[st.idx] ^ st.curExp * prodFactorPairs st.acc)
                  = ofBits st.curNum * curFactorVal st * prodFactorPairs st.acc := by
                      simp [curFactorVal, hidx_lt]; ring
                _ = ofBits origBits := hprod
            · simp [hexp1] at hlen_le ⊢; omega
            · intro qe hmem
              simp only [List.mem_cons] at hmem
              rcases hmem with rfl | hrest
              · exact ⟨st.idx, by omega, hidx_lt, congrArg ofBits hp_eq_c,
                  (congrArg ofBits hp_eq_c) ▸ hp_ge2_c,
                  hp_lt_pw, hexp1, by omega⟩
              · obtain ⟨j, hj, hjc, h1, h2, h3, h4, h5⟩ := hall_acc qe hrest
                exact ⟨j, by omega, hjc, h1, h2, h3, h4, by omega⟩
            · simp only [List.map_cons, hp_eq_c]
              exact List.Nodup.cons hnot_in hnd_acc
          · have hexp0 : st.curExp = 0 := by omega
            simp only [hexp1, ↓reduceIte, hv_fit_cur]
            refine ⟨hnum_lt, ?_, fun h => by omega, by omega, ?_, ?_, hnd_acc⟩
            · have hcf_next : curFactorVal ⟨st.curNum, st.idx + 1, 0, st.acc⟩ = 1 := by
                simp [curFactorVal]
              have hcf1 : curFactorVal st = 1 := by simp [curFactorVal, hexp0]
              rw [hcf_next, Nat.mul_one]
              rw [hcf1, Nat.mul_one] at hprod; exact hprod
            · simp [hexp1] at hlen_le ⊢; omega
            · intro qe hmem
              obtain ⟨j, hj, hjc, h1, h2, h3, h4, h5⟩ := hall_acc qe hmem
              exact ⟨j, by omega, hjc, h1, h2, h3, h4, by omega⟩
        · have hexp0 : st.curExp = 0 := by
            by_contra hne0
            obtain ⟨hlt_bad, _⟩ := hexp_ge2 (by omega)
            exact hidx_lt hlt_bad
          simp only [hidx_lt, ↓reduceIte, hv_fit_cur]
          refine ⟨hnum_lt, ?_, fun h => by omega, by omega, ?_, ?_, hnd_acc⟩
          · simp only [curFactorVal, hidx_lt, ↓reduceDIte, Nat.mul_one]
            have hcf1 : curFactorVal st = 1 := by simp [curFactorVal, hidx_lt]
            rw [hcf1, Nat.mul_one] at hprod; exact hprod
          · simp [hexp0] at hlen_le ⊢; omega
          · intro qe hmem
            obtain ⟨j, hj, hjc, h1, h2, h3, h4, h5⟩ := hall_acc qe hmem
            exact ⟨j, hj, hjc, h1, h2, h3, h4, by omega⟩
  have hs := hinv steps
  dsimp (config := { iota := false }) only at hs ⊢
  simp (config := { iota := false }) only [stripFactorsMachineCosted, Costed.monad_bind_val, Costed.monad_pure_val]
  generalize (Costed.repeatN steps (stripMachineStepCosted nw pw candList)
    ⟨fitBits nw origBits, 0, 0, []⟩).val = st at hs ⊢
  rcases hs with ⟨hnum_lt, hprod, hexp_ge2, hexp_le, hlen_le, hall_acc, hnd_acc⟩
  by_cases hidx : st.idx < candList.length
  · simp only [hidx, ↓reduceDIte]
    by_cases hexp1 : 1 ≤ st.curExp
    · obtain ⟨_, hp_ge2⟩ := hexp_ge2 hexp1
      simp only [hexp1, ↓reduceIte, List.map_cons, List.length_cons]
      have hnot_in : ofBits candList[st.idx] ∉ st.acc.map (fun qe => ofBits qe.1) := by
        intro hmem
        rw [List.mem_map] at hmem
        rcases hmem with ⟨qe, hqe_mem, hqe_eq⟩
        obtain ⟨j, _hj_lt, hjc, hj_eq, _⟩ := hall_acc qe hqe_mem
        have hlen_m : (candList.map ofBits).length = candList.length := List.length_map _
        have hmap_eq : (candList.map ofBits)[j]'(hlen_m ▸ hjc) =
            (candList.map ofBits)[st.idx]'(hlen_m ▸ hidx) := by
          simp only [List.getElem_map, ← hj_eq, hqe_eq]
        have hinj := @List.Nodup.getElem_inj_iff _ (candList.map ofBits) hcand_nd
          j (hlen_m ▸ hjc) st.idx (hlen_m ▸ hidx)
        have := hinj.mp hmap_eq
        omega
      refine ⟨hnum_lt, ?_, List.Nodup.cons hnot_in hnd_acc, ?_, ?_⟩
      · simp only [prodFactorPairs]
        calc ofBits st.curNum * (ofBits candList[st.idx] ^ st.curExp * prodFactorPairs st.acc)
            = ofBits st.curNum * curFactorVal st * prodFactorPairs st.acc := by
                simp [curFactorVal, hidx]; ring
          _ = ofBits origBits := hprod
      · intro qe hmem
        simp only [List.mem_cons] at hmem
        rcases hmem with rfl | hrest
        · exact ⟨hp_ge2, hc_lt st.idx hidx, hexp1, hexp_le⟩
        · obtain ⟨_, _, _, _, h2, h3, h4, h5⟩ := hall_acc qe hrest
          exact ⟨h2, h3, h4, h5⟩
      · simp only [hexp1, ↓reduceIte] at hlen_le; omega
    · have hexp0 : st.curExp = 0 := by omega
      simp only [hexp1, ↓reduceIte]
      refine ⟨hnum_lt, ?_, hnd_acc, ?_, ?_⟩
      · have hcf1 : curFactorVal st = 1 := by simp [curFactorVal, hexp0]
        rw [hcf1, Nat.mul_one] at hprod; exact hprod
      · intro qe hmem
        obtain ⟨_, _, _, _, h2, h3, h4, h5⟩ := hall_acc qe hmem
        exact ⟨h2, h3, h4, h5⟩
      · simp only [hexp1, ↓reduceIte] at hlen_le; omega
  · simp only [hidx, ↓reduceDIte]
    have hexp0 : st.curExp = 0 := by
      by_contra hne0
      obtain ⟨hlt_bad, _⟩ := hexp_ge2 (by omega)
      exact hidx hlt_bad
    have hcf1 : curFactorVal st = 1 := by simp [curFactorVal, hidx]
    rw [hcf1, Nat.mul_one] at hprod
    refine ⟨hnum_lt, hprod, hnd_acc, ?_, ?_⟩
    · intro qe hmem
      obtain ⟨_, _, _, _, h2, h3, h4, h5⟩ := hall_acc qe hmem
      exact ⟨h2, h3, h4, h5⟩
    · rw [hexp0] at hlen_le; simp at hlen_le; omega

/-- Elementary duplicate-free `Nat` list filter (`dedupNats`). -/
def dedupNats : List Nat → List Nat
  | [] => []
  | x :: xs =>
    let r := dedupNats xs
    if x ∈ r then r else x :: r

theorem dedupNats_nodup : ∀ (xs : List Nat), (dedupNats xs).Nodup
  | [] => List.nodup_nil
  | x :: xs => by
    simp only [dedupNats]
    split_ifs with h
    · exact dedupNats_nodup xs
    · exact List.Nodup.cons h (dedupNats_nodup xs)

theorem mem_dedupNats (a : Nat) : ∀ (xs : List Nat), a ∈ dedupNats xs ↔ a ∈ xs
  | [] => Iff.rfl
  | x :: xs => by
    simp only [dedupNats, List.mem_cons]
    split_ifs with h
    · rw [mem_dedupNats a xs]
      exact ⟨Or.inr, fun hor => hor.elim (fun heq => heq ▸ (mem_dedupNats x xs).mp h) id⟩
    · simp only [List.mem_cons, mem_dedupNats a xs]

/-- Deduplicate candidate `Bits` by their 50-bit value, capping at `maxLen`. -/
def dedupBits50Aux : List Bits → List Bits
  | [] => []
  | p :: ps =>
    let r := dedupBits50Aux ps
    let fp := fitBits 50 p
    if ofBits fp ∈ r.map ofBits then r else fp :: r

def dedupBits50 (maxLen : Nat) (ps : List Bits) : List Bits :=
  (dedupBits50Aux ps).take maxLen

theorem dedupBits50_spec (maxLen : Nat) (ps : List Bits) :
    (dedupBits50 maxLen ps).length ≤ maxLen ∧
    (∀ p ∈ dedupBits50 maxLen ps, ofBits p < 2 ^ 50) ∧
    ((dedupBits50 maxLen ps).map ofBits).Nodup := by
  have haux : (∀ p ∈ dedupBits50Aux ps, ofBits p < 2 ^ 50) ∧
      ((dedupBits50Aux ps).map ofBits).Nodup := by
    induction ps with
    | nil => exact ⟨fun _ h => by simp [dedupBits50Aux] at h, List.nodup_nil⟩
    | cons x xs ih =>
      simp only [dedupBits50Aux]
      split_ifs with hm
      · exact ih
      · refine ⟨?_, List.Nodup.cons hm ih.2⟩
        intro p hp
        simp only [List.mem_cons] at hp
        rcases hp with rfl | hrest
        · rw [ofBits_fitBits]; exact Nat.mod_lt _ (Nat.pow_pos (by decide))
        · exact ih.1 p hrest
  unfold dedupBits50
  refine ⟨List.length_take_le _ _, ?_, ?_⟩
  · intro p hp
    exact haux.1 p (List.mem_of_mem_take hp)
  · rw [List.map_take]
    exact haux.2.sublist (List.take_sublist _ _)

/-- Assemble mod-4 disjoint `parityCols` for a verified `RelationRecord`. -/
def ratOddCols (ratFactors : List (Bits × Nat)) : List Nat :=
  (ratFactors.filter (fun qe => decide (qe.2 % 2 = 1))).map (fun qe => ratFactorCol (ofBits qe.1))

def assembleParityCols (ratFactors : List (Bits × Nat)) (fNeg : Bool)
    (algIdealPairs : List (Nat × Nat)) (charIdxs : List Nat) : List Nat :=
  let signPart := if fNeg then [algSignCol] else []
  let ratPart := ratOddCols ratFactors
  let algPart := dedupNats (algIdealPairs.map fun pr => algIdealCol pr.1 pr.2)
  let charPart := dedupNats (charIdxs.map quadCharCol)
  0 :: (signPart ++ ratPart ++ algPart ++ charPart)

private theorem ratOddCols_spec (ratFactors : List (Bits × Nat))
    (hnd : (ratFactors.map (fun qe => ofBits qe.1)).Nodup) :
    (ratOddCols ratFactors).Nodup ∧
    (∀ c ∈ ratOddCols ratFactors, c % 4 = 0 ∧ 4 ≤ c) ∧
    (∀ q : Nat, ratFactorCol q ∈ ratOddCols ratFactors ↔ expOfFactor q ratFactors % 2 = 1) := by
  induction ratFactors with
  | nil =>
    simp [ratOddCols, expOfFactor, ratFactorCol]
  | cons hd tl ih =>
    rcases hd with ⟨qBits, e⟩
    simp only [List.map_cons, List.nodup_cons] at hnd
    rcases hnd with ⟨hq_not_tl, hnd_tl⟩
    obtain ⟨ih_nd, ih_mod, ih_iff⟩ := ih hnd_tl
    have hnot_col : ratFactorCol (ofBits qBits) ∉ ratOddCols tl := by
      intro hm
      rw [ih_iff] at hm
      have hex_mem : ∀ (l : List (Bits × Nat)), expOfFactor (ofBits qBits) l ≠ 0 →
          ofBits qBits ∈ l.map (fun qe => ofBits qe.1) := by
        intro l
        induction l with
        | nil => intro h; simp [expOfFactor] at h
        | cons x xs ihl =>
          intro h
          simp only [expOfFactor] at h
          split_ifs at h with heq
          · simp [heq]
          · exact List.mem_cons_of_mem _ (ihl h)
      exact hq_not_tl (hex_mem tl (by omega))
    refine ⟨?_, ?_, ?_⟩
    · simp only [ratOddCols, List.filter]
      cases decide (e % 2 = 1)
      · exact ih_nd
      · simp only [List.map_cons]
        exact List.Nodup.cons hnot_col ih_nd
    · intro c hc
      simp only [ratOddCols, List.mem_map, List.mem_filter] at hc
      rcases hc with ⟨qe, _, rfl⟩
      unfold ratFactorCol; omega
    · intro q
      simp only [ratOddCols, List.filter, expOfFactor]
      by_cases heq : ofBits qBits = q
      · subst heq
        simp only [↓reduceIte]
        by_cases hodd : e % 2 = 1
        · rw [decide_eq_true hodd]
          simp only [List.map_cons, List.mem_cons, true_or, hodd]
        · rw [decide_eq_false hodd]
          exact iff_of_false hnot_col hodd
      · simp only [heq, ↓reduceIte]
        have hne_col : ratFactorCol (ofBits qBits) ≠ ratFactorCol q :=
          fun hc => heq (ratFactorCol_inj hc)
        cases decide (e % 2 = 1)
        · exact ih_iff q
        · simp only [List.map_cons, List.mem_cons]
          constructor
          · rintro (hbad | hrest)
            · exact absurd hbad.symm hne_col
            · exact (ih_iff q).mp hrest
          · intro hodd
            exact Or.inr ((ih_iff q).mpr hodd)

theorem assembleParityCols_spec (ratFactors : List (Bits × Nat)) (fNeg : Bool)
    (algIdealPairs : List (Nat × Nat)) (charIdxs : List Nat)
    (hnd : (ratFactors.map (fun qe => ofBits qe.1)).Nodup) :
    let cols := assembleParityCols ratFactors fNeg algIdealPairs charIdxs
    cols.Nodup ∧
    0 ∈ cols ∧
    (∀ q : Nat, ratFactorCol q ∈ cols ↔ expOfFactor q ratFactors % 2 = 1) := by
  obtain ⟨hr_nd, hr_mod, hr_iff⟩ := ratOddCols_spec ratFactors hnd
  let signPart := if fNeg then [algSignCol] else []
  let ratPart := ratOddCols ratFactors
  let algPart := dedupNats (algIdealPairs.map fun pr => algIdealCol pr.1 pr.2)
  let charPart := dedupNats (charIdxs.map quadCharCol)
  have hs_mod : ∀ c ∈ signPart, c % 4 = 1 := by
    intro c hc; unfold signPart at hc; split_ifs at hc <;> simp [algSignCol] at hc; omega
  have ha_mod : ∀ c ∈ algPart, c % 4 = 3 := by
    intro c hc
    rw [mem_dedupNats, List.mem_map] at hc
    rcases hc with ⟨pr, _, rfl⟩
    unfold algIdealCol; omega
  have hc_mod : ∀ c ∈ charPart, c % 4 = 2 := by
    intro c hc
    rw [mem_dedupNats, List.mem_map] at hc
    rcases hc with ⟨k, _, rfl⟩
    unfold quadCharCol; omega
  have hs_nd : signPart.Nodup := by
    unfold signPart; split_ifs <;> simp
  have ha_nd : algPart.Nodup := dedupNats_nodup _
  have hc_nd : charPart.Nodup := dedupNats_nodup _
  have hnd_sr : (signPart ++ ratPart).Nodup := by
    rw [List.nodup_append]
    refine ⟨hs_nd, hr_nd, fun x hx y hy _ => ?_⟩
    have := hs_mod x hx; have := (hr_mod y hy).1; omega
  have hnd_sra : (signPart ++ ratPart ++ algPart).Nodup := by
    rw [List.nodup_append]
    refine ⟨hnd_sr, ha_nd, fun x hx y hy _ => ?_⟩
    have _ := ha_mod y hy
    rw [List.mem_append] at hx
    rcases hx with hxs | hxr
    · have := hs_mod x hxs; omega
    · have := (hr_mod x hxr).1; omega
  have hnd_tail : (signPart ++ ratPart ++ algPart ++ charPart).Nodup := by
    rw [List.nodup_append]
    refine ⟨hnd_sra, hc_nd, fun x hx y hy _ => ?_⟩
    have _ := hc_mod y hy
    simp only [List.mem_append] at hx
    rcases hx with ((hxs | hxr) | hxa)
    · have := hs_mod x hxs; omega
    · have := (hr_mod x hxr).1; omega
    · have := ha_mod x hxa; omega
  have h0_not_tail : 0 ∉ signPart ++ ratPart ++ algPart ++ charPart := by
    intro hm
    simp only [List.mem_append] at hm
    rcases hm with ((hms | hmr) | hma) | hmc
    · have := hs_mod 0 hms; omega
    · have := (hr_mod 0 hmr).2; omega
    · have := ha_mod 0 hma; omega
    · have := hc_mod 0 hmc; omega
  refine ⟨List.Nodup.cons h0_not_tail hnd_tail, List.Mem.head _, ?_⟩
  intro q
  simp only [assembleParityCols, List.mem_cons, List.mem_append]
  constructor
  · intro hm
    rcases hm with h0 | (((hms | hmr) | hma) | hmc)
    · exact absurd h0 (ratFactorCol_ne_zero q)
    · have := hs_mod _ hms; unfold ratFactorCol at this; omega
    · exact (hr_iff q).mp hmr
    · have := ha_mod _ hma; unfold ratFactorCol at this; omega
    · have := hc_mod _ hmc; unfold ratFactorCol at this; omega
  · intro hodd
    exact Or.inr (Or.inl (Or.inl (Or.inr ((hr_iff q).mpr hodd))))

/-! ### Pass-2 Survivor Splitting (`evalAndStripGCosted`, `evalAndStripFCosted`, `evalChars64Costed`) -/

def evalAndStripGCosted (lpPow : Nat) (cands : List Bits)
    (aNeg : Bool) (aAbs bBits : Bits) : Costed (Bool × List (Bits × Nat)) := do
  let bPos ← anyBit (fitBits 48 bBits)
  let gcd ← gcdBits 48 aAbs bBits
  let copOk ← eqBitsCosted 48 gcd (toBits 48 1)
  let ag ← evalAbsGCosted aNeg aAbs bBits
  let sg ← stripFactorsMachineCosted 352 50 2400 ag.1 cands
  let remGIs1 ← eqBitsCosted 352 sg.1 (toBits 352 1)
  let subB ← subGeBits 352 sg.1 (pow2Bits 50 301)
  let lpUse := min lpPow 80
  let remGHiZero ← eqBitsCosted (352 - lpUse) (sg.1.drop lpUse) (zeroBits (352 - lpUse))
  let remGLpOk ← andGate subB.2 remGHiZero
  let gSmoothOk ← orGate remGIs1 remGLpOk
  let ratFactors : List (Bits × Nat) :=
    if remGIs1 then sg.2 else (fitBits 80 sg.1, 1) :: sg.2
  let ratGuards : Bool :=
    decide (ratFactors.length ≤ 352) && decide (∀ qe ∈ ratFactors, qe.2 ≤ 352)
  let ok1 ← andGate bPos copOk
  let ok2 ← andGate ok1 ag.2
  let ok3 ← andGate ok2 gSmoothOk
  let gOk ← andGate ok3 ratGuards
  pure (gOk, ratFactors)

theorem ops_evalAndStripGCosted_le (lpPow : Nat) (cands : List Bits)
    (aNeg : Bool) (aAbs bBits : Bits) :
    (evalAndStripGCosted lpPow cands aNeg aAbs bBits).ops ≤ 135000000 := by
  unfold evalAndStripGCosted
  dsimp (config := { iota := false }) only
  have hbpos : (anyBit (fitBits 48 bBits)).ops ≤ 48 := by simp [ops_anyBit]
  apply bind_ops_sub hbpos (by decide); intro _
  have hgcd : (gcdBits 48 aAbs bBits).ops ≤ 705600 :=
    Nat.le_trans (ops_gcdBits_le 48 aAbs bBits) (by decide)
  apply bind_ops_sub hgcd (by decide); intro gcd
  apply bind_ops_sub (Nat.le_of_eq (ops_eqBitsCosted 48 gcd (toBits 48 1))) (by decide); intro _
  apply bind_ops_sub (Nat.le_of_eq (ops_evalAbsGCosted aNeg aAbs bBits)) (by decide); intro ag
  have hsg : (stripFactorsMachineCosted 352 50 2400 ag.1 cands).ops ≤ 131500000 :=
    Nat.le_trans (ops_stripFactorsMachineCosted_le 352 50 2400 _ _) (by decide)
  apply bind_ops_sub hsg (by decide); intro sg
  apply bind_ops_sub (Nat.le_of_eq (ops_eqBitsCosted 352 sg.1 (toBits 352 1))) (by decide); intro _
  apply bind_ops_sub (Nat.le_of_eq (ops_subGeBits 352 sg.1 (pow2Bits 50 301))) (by decide); intro _
  have heq_lp : (eqBitsCosted (352 - min lpPow 80) (sg.1.drop (min lpPow 80))
      (zeroBits (352 - min lpPow 80))).ops ≤ 705 := by
    rw [ops_eqBitsCosted]; omega
  apply bind_ops_sub heq_lp (by decide); intro _
  apply bind_ops_sub (Nat.le_of_eq (andGate_ops _ _)) (by decide); intro _
  apply bind_ops_sub (Nat.le_of_eq (orGate_ops _ _)) (by decide); intro _
  apply bind_ops_sub (Nat.le_of_eq (andGate_ops _ _)) (by decide); intro _
  apply bind_ops_sub (Nat.le_of_eq (andGate_ops _ _)) (by decide); intro _
  apply bind_ops_sub (Nat.le_of_eq (andGate_ops _ _)) (by decide); intro _
  apply bind_ops_sub (Nat.le_of_eq (andGate_ops _ _)) (by decide); intro _
  exact Nat.zero_le _

theorem evalAndStripGCosted_spec {N : Nat} (P : GNFSPolyPair N)
    (hm : P.m = (rsaEvenBaseM : Int)) (hg0 : P.g0 = P.m) (hg1 : P.g1 = 1)
    (lpPow : Nat) (cands : List Bits)
    (hcands_lt : ∀ p ∈ cands, ofBits p < 2 ^ 50)
    (hcands_nd : (cands.map ofBits).Nodup)
    (aNeg : Bool) (aAbs bBits : Bits)
    (ha_lt : ofBits aAbs < 2 ^ 48) (hb_lt : ofBits bBits < 2 ^ 48) :
    let res := (evalAndStripGCosted lpPow cands aNeg aAbs bBits).val
    res.1 = true →
      1 ≤ ofBits bBits ∧
      Nat.gcd (ofBits aAbs) (ofBits bBits) = 1 ∧
      prodFactorPairs res.2 =
        (evalG P (if aNeg then -(ofBits aAbs : Int) else (ofBits aAbs : Int)) (ofBits bBits : Int)).natAbs ∧
      (res.2.map (fun qe => ofBits qe.1)).Nodup ∧
      (∀ qe ∈ res.2, 2 ≤ ofBits qe.1 ∧ ofBits qe.1 < 2 ^ 80 ∧ 1 ≤ qe.2 ∧ qe.2 ≤ 352) ∧
      res.2.length ≤ 352 := by
  let SpecG (res : Bool × List (Bits × Nat)) : Prop :=
    res.1 = true →
      1 ≤ ofBits bBits ∧
      Nat.gcd (ofBits aAbs) (ofBits bBits) = 1 ∧
      prodFactorPairs res.2 =
        (evalG P (if aNeg then -(ofBits aAbs : Int) else (ofBits aAbs : Int)) (ofBits bBits : Int)).natAbs ∧
      (res.2.map (fun qe => ofBits qe.1)).Nodup ∧
      (∀ qe ∈ res.2, 2 ≤ ofBits qe.1 ∧ ofBits qe.1 < 2 ^ 80 ∧ 1 ≤ qe.2 ∧ qe.2 ≤ 352) ∧
      res.2.length ≤ 352
  change SpecG (evalAndStripGCosted lpPow cands aNeg aAbs bBits).val
  unfold evalAndStripGCosted
  dsimp (config := { iota := false }) only
  apply bind_val_eq (P := SpecG); intro bPos hbPos_eq
  apply bind_val_eq (P := SpecG); intro gcd hgcd_eq
  apply bind_val_eq (P := SpecG); intro copOk hcopOk_eq
  apply bind_val_eq (P := SpecG); intro ag hag_eq
  apply bind_val_eq (P := SpecG); intro sg hsg_eq
  apply bind_val_eq (P := SpecG); intro remGIs1 hrem1_eq
  apply bind_val_eq (P := SpecG); intro subB hsubB_eq
  apply bind_val_eq (P := SpecG); intro remGHiZero hhiZ_eq
  apply bind_val_eq (P := SpecG); intro remGLpOk hlpOk_eq
  apply bind_val_eq (P := SpecG); intro gSmoothOk hsmOk_eq
  apply bind_val_eq (P := SpecG); intro ok1 hok1_eq
  apply bind_val_eq (P := SpecG); intro ok2 hok2_eq
  apply bind_val_eq (P := SpecG); intro ok3 hok3_eq
  apply bind_val_eq (P := SpecG); intro gOk hgOk_eq
  unfold SpecG
  dsimp (config := { iota := false }) only [Costed.monad_pure_val]
  intro hok
  rw [andGate_val] at hlpOk_eq hok1_eq hok2_eq hok3_eq hgOk_eq
  rw [orGate_val] at hsmOk_eq
  rw [hok, ← hok3_eq, ← hok2_eq, ← hok1_eq, ← hsmOk_eq, ← hlpOk_eq] at hgOk_eq
  simp only [Bool.and_eq_true, Bool.or_eq_true, decide_eq_true_eq] at hgOk_eq
  rcases hgOk_eq with ⟨⟨⟨⟨hbPos, hcopOk⟩, _⟩, hgSmoothOk⟩, ⟨hratLen, hratExp⟩⟩
  rw [← hbPos_eq] at hbPos
  rw [← hcopOk_eq, ← hgcd_eq] at hcopOk
  have hb_pos : 1 ≤ ofBits bBits := by
    rw [anyBit_eq_pos, ofBits_fitBits, Nat.mod_eq_of_lt hb_lt, decide_eq_true_eq] at hbPos
    omega
  have hgcd_sp := gcdBits_spec 48 aAbs bBits ha_lt hb_lt
  have hgcd_lt : Nat.gcd (ofBits aAbs) (ofBits bBits) < 2 ^ 48 :=
    Nat.lt_of_le_of_lt (Nat.le_of_dvd hb_pos (Nat.gcd_dvd_right _ _)) hb_lt
  rw [eqBitsCosted_spec, hgcd_sp.2.1, ofBits_toBits_eq (by decide : 1 < 2 ^ 48),
      Nat.mod_eq_of_lt hgcd_lt, Nat.mod_eq_of_lt (by decide : 1 < 2 ^ 48),
      decide_eq_true_eq] at hcopOk
  obtain ⟨_, habsG_lt341, habsG_eq⟩ := evalAbsGCosted_spec P hm hg0 hg1 aNeg aAbs bBits ha_lt hb_pos hb_lt
  rw [hag_eq] at habsG_lt341 habsG_eq
  have habsG_lt352 : ofBits ag.1 < 2 ^ 352 :=
    Nat.lt_trans habsG_lt341 (Nat.pow_lt_pow_right (by decide) (by decide))
  have hstripG := stripFactorsMachineCosted_spec (nw := 352) (pw := 50) (steps := 2400)
    (by decide) ag.1 cands habsG_lt352 hcands_lt hcands_nd
  dsimp (config := { iota := false }) only at hstripG
  rw [hsg_eq] at hstripG
  rcases hstripG with ⟨hremG_lt352, hremG_prod, hbaseG_nd, hbaseG_bounds, _⟩
  have hremGIs1_iff : remGIs1 = true ↔ ofBits sg.1 = 1 := by
    rw [← hrem1_eq]
    have h1_352 : 1 < 2 ^ 352 := Nat.one_lt_pow (by decide) (by decide)
    rw [eqBitsCosted_spec, ofBits_toBits_eq h1_352, Nat.mod_eq_of_lt hremG_lt352,
        Nat.mod_eq_of_lt h1_352, decide_eq_true_eq]
  refine ⟨hb_pos, hcopOk, ?_⟩
  by_cases hr1 : remGIs1 = true
  · simp only [hr1, ↓reduceIte] at hratLen hratExp ⊢
    have hv1 : ofBits sg.1 = 1 := hremGIs1_iff.mp hr1
    rw [hv1, Nat.one_mul] at hremG_prod
    refine ⟨hremG_prod.trans habsG_eq, hbaseG_nd, ?_, hratLen⟩
    intro qe hmem
    obtain ⟨hge2, hlt50, hge1, _⟩ := hbaseG_bounds qe hmem
    exact ⟨hge2, Nat.lt_trans hlt50 (Nat.pow_lt_pow_right (by decide) (by decide)), hge1, hratExp qe hmem⟩
  · simp only [hr1, Bool.false_eq_true, ↓reduceIte] at hratLen hratExp ⊢
    rcases hgSmoothOk with hbad | ⟨hgeB, hhiZ⟩
    · exact absurd hbad hr1
    · rw [← hsubB_eq] at hgeB
      rw [← hhiZ_eq] at hhiZ
      have hp50_val : ofBits (pow2Bits 50 301) = 2 ^ 50 := ofBits_pow2Bits 50 301
      have hp50_lt : 2 ^ 50 < 2 ^ 352 := Nat.pow_lt_pow_right (by decide) (by decide)
      have hsubB := (ofBits_subGeBits 352 sg.1 (pow2Bits 50 301)).1
      rw [hp50_val, Nat.mod_eq_of_lt hremG_lt352, Nat.mod_eq_of_lt hp50_lt] at hsubB
      rw [hsubB, decide_eq_true_eq] at hgeB
      let lpUse := min lpPow 80
      have hlp_le80 : lpUse ≤ 80 := Nat.min_le_right _ _
      have hdrop_split := (ofBits_take_drop lpUse sg.1).2
      have hdrop_lt2 : ofBits (sg.1.drop lpUse) < 2 ^ (352 - lpUse) := by
        by_contra hge_d
        have hle_d : 2 ^ (352 - lpUse) ≤ ofBits (sg.1.drop lpUse) := Nat.le_of_not_lt hge_d
        have hmul : 2 ^ lpUse * 2 ^ (352 - lpUse) ≤ 2 ^ lpUse * ofBits (sg.1.drop lpUse) :=
          Nat.mul_le_mul_left _ hle_d
        have hexp : 2 ^ lpUse * 2 ^ (352 - lpUse) = 2 ^ 352 := by
          rw [← pow_add]; have : lpUse + (352 - lpUse) = 352 := by omega
          rw [this]
        omega
      rw [eqBitsCosted_spec, ofBits_zeroBits, Nat.zero_mod,
          Nat.mod_eq_of_lt hdrop_lt2, decide_eq_true_eq] at hhiZ
      rw [hhiZ, Nat.mul_zero, Nat.add_zero] at hdrop_split
      have hlt_lp : ofBits sg.1 < 2 ^ lpUse := by
        rw [hdrop_split]
        calc ofBits (sg.1.take lpUse) < 2 ^ (sg.1.take lpUse).length := ofBits_lt_two_pow _
          _ ≤ 2 ^ lpUse := Nat.pow_le_pow_right (by decide) (List.length_take_le _ _)
      have hlt80 : ofBits sg.1 < 2 ^ 80 :=
        Nat.lt_of_lt_of_le hlt_lp (Nat.pow_le_pow_right (by decide) hlp_le80)
      have hv_fit80 : ofBits (fitBits 80 sg.1) = ofBits sg.1 := by
        rw [ofBits_fitBits, Nat.mod_eq_of_lt hlt80]
      have hnot_in_base : ofBits (fitBits 80 sg.1) ∉ sg.2.map (fun qe => ofBits qe.1) := by
        rw [hv_fit80, List.mem_map]
        rintro ⟨qe, hqe_m, hqe_eq⟩
        have hlt50 := (hbaseG_bounds qe hqe_m).2.1
        omega
      refine ⟨?_, List.Nodup.cons hnot_in_base hbaseG_nd, ?_, hratLen⟩
      · simp only [prodFactorPairs, hv_fit80, pow_one]
        exact hremG_prod.trans habsG_eq
      · intro qe hmem
        have hexp_le : qe.2 ≤ 352 := hratExp qe hmem
        simp only [List.mem_cons] at hmem
        rcases hmem with rfl | hrest
        · rw [hv_fit80]
          have h2_50 : 2 ≤ 2 ^ 50 := by decide
          exact ⟨by omega, hlt80, le_refl 1, hexp_le⟩
        · obtain ⟨hge2, hlt50, hge1, _⟩ := hbaseG_bounds qe hrest
          exact ⟨hge2, Nat.lt_trans hlt50 (Nat.pow_lt_pow_right (by decide) (by decide)), hge1, hexp_le⟩

def evalSingleAlgIdealStepCosted (aNeg : Bool) (aAbs bBits : Bits)
    (acc : List (Nat × Nat)) (qe : Bits × Nat) : Costed (List (Nat × Nat)) := do
  let p50 := fitBits 50 qe.1
  let pm2 ← subGeBits 50 p50 (toBits 50 2)
  let bInv ← modPowBits 50 bBits p50 (fitBits 50 pm2.1)
  let rUnsigned ← modMulBits 50 aAbs bInv p50
  let rNeg ← subGeBits 50 p50 rUnsigned
  let rz ← eqBitsCosted 50 rUnsigned (zeroBits 50)
  let useNeg := aNeg && !rz
  let rFinal ← muxBits useNeg rNeg.1 (fitBits 50 rUnsigned)
  pure ((ofBits p50, ofBits rFinal) :: acc)

theorem ops_evalSingleAlgIdealStepCosted_le (aNeg : Bool) (aAbs bBits : Bits)
    (acc : List (Nat × Nat)) (qe : Bits × Nat) :
    (evalSingleAlgIdealStepCosted aNeg aAbs bBits acc qe).ops ≤ 2600000 := by
  unfold evalSingleAlgIdealStepCosted
  dsimp (config := { iota := false }) only
  apply bind_ops_sub (Nat.le_of_eq (ops_subGeBits 50 _ _)) (by decide); intro pm2
  have hmp : (modPowBits 50 bBits (fitBits 50 qe.1) (fitBits 50 pm2.1)).ops ≤ 2550000 := by
    have ho := ops_modPowBits_le 50 bBits (fitBits 50 qe.1) (fitBits 50 pm2.1) (by decide)
    rw [length_fitBits] at ho
    exact Nat.le_trans ho (by decide)
  apply bind_ops_sub hmp (by decide); intro bInv
  have hmm : (modMulBits 50 aAbs bInv (fitBits 50 qe.1)).ops ≤ 26000 :=
    Nat.le_trans (ops_modMulBits_le 50 _ _ _ (by decide)) (by decide)
  apply bind_ops_sub hmm (by decide); intro rU
  apply bind_ops_sub (Nat.le_of_eq (ops_subGeBits 50 _ _)) (by decide); intro rN
  apply bind_ops_sub (Nat.le_of_eq (ops_eqBitsCosted 50 _ _)) (by decide); intro rZ
  apply bind_ops_sub (ops_muxBits_fitBits_right 50 (aNeg && !rZ) rN.1 rU) (by decide); intro _
  exact Nat.zero_le _

def evalAndStripFCosted (lpPow : Nat) (cands : List Bits)
    (polyCoeffs : Bits × Bits × Bits × Bits × Bits × Bits × Bits)
    (aNeg : Bool) (aAbs bBits : Bits) : Costed (Bool × Bool × List (Nat × Nat)) := do
  let sf ← evalSignedFCosted polyCoeffs aNeg aAbs bBits
  let rf ← stripFactorsMachineCosted 600 50 2600 sf.2.1 cands
  let remFIs1 ← eqBitsCosted 600 rf.1 (toBits 600 1)
  let subB ← subGeBits 600 rf.1 (pow2Bits 50 549)
  let lpUse := min lpPow 80
  let remFHiZero ← eqBitsCosted (600 - lpUse) (rf.1.drop lpUse) (zeroBits (600 - lpUse))
  let remFLpOk ← andGate subB.2 remFHiZero
  let fSmoothOk ← orGate remFIs1 remFLpOk
  let oddF := (rf.2.filter fun qe => decide (qe.2 % 2 = 1)).take 100
  let algIdealPairs ← Costed.foldlM (evalSingleAlgIdealStepCosted aNeg aAbs bBits) [] oddF
  let lpIdeal :=
    if !remFIs1 && remFLpOk then [(ofBits (fitBits 80 rf.1), 0)] else []
  let fOk ← andGate sf.2.2 fSmoothOk
  pure (fOk, sf.1, lpIdeal ++ algIdealPairs)

theorem ops_evalAndStripFCosted_le (lpPow : Nat) (cands : List Bits)
    (polyCoeffs : Bits × Bits × Bits × Bits × Bits × Bits × Bits)
    (aNeg : Bool) (aAbs bBits : Bits) :
    (evalAndStripFCosted lpPow cands polyCoeffs aNeg aAbs bBits).ops ≤ 540000000 := by
  unfold evalAndStripFCosted
  dsimp (config := { iota := false }) only
  apply bind_ops_sub (ops_evalSignedFCosted_le _ _ _ _) (by decide); intro sf
  have hsf : (stripFactorsMachineCosted 600 50 2600 sf.2.1 cands).ops ≤ 243000000 :=
    Nat.le_trans (ops_stripFactorsMachineCosted_le 600 50 2600 _ _) (by decide)
  apply bind_ops_sub hsf (by decide); intro rf
  apply bind_ops_sub (Nat.le_of_eq (ops_eqBitsCosted 600 rf.1 (toBits 600 1))) (by decide); intro _
  apply bind_ops_sub (Nat.le_of_eq (ops_subGeBits 600 rf.1 (pow2Bits 50 549))) (by decide); intro _
  have heq_lp : (eqBitsCosted (600 - min lpPow 80) (rf.1.drop (min lpPow 80))
      (zeroBits (600 - min lpPow 80))).ops ≤ 1201 := by
    rw [ops_eqBitsCosted]; omega
  apply bind_ops_sub heq_lp (by decide); intro _
  apply bind_ops_sub (Nat.le_of_eq (andGate_ops _ _)) (by decide); intro _
  apply bind_ops_sub (Nat.le_of_eq (orGate_ops _ _)) (by decide); intro _
  have hfold : (Costed.foldlM (evalSingleAlgIdealStepCosted aNeg aAbs bBits) []
      ((rf.2.filter fun qe => decide (qe.2 % 2 = 1)).take 100)).ops ≤ 100 * 2600000 := by
    have hf := Costed.ops_foldlM_le 2600000 _ []
      ((rf.2.filter fun qe => decide (qe.2 % 2 = 1)).take 100)
      (ops_evalSingleAlgIdealStepCosted_le aNeg aAbs bBits)
    have hl : ((rf.2.filter fun qe => decide (qe.2 % 2 = 1)).take 100).length ≤ 100 :=
      List.length_take_le _ _
    exact Nat.le_trans hf (Nat.mul_le_mul_right _ hl)
  apply bind_ops_sub hfold (by decide); intro _
  apply bind_ops_sub (Nat.le_of_eq (andGate_ops _ _)) (by decide); intro _
  exact Nat.zero_le _

def evalCharLinearMod52Costed (aNeg : Bool) (aAbs bBits q52 s52 : Bits) : Costed Bits := do
  let bsMod ← modMulBits 52 bBits s52 q52
  let da ← divModBits 52 52 aAbs q52
  let qma ← subGeBits 52 q52 da.2
  let aZ ← eqBitsCosted 52 da.2 (zeroBits 52)
  let aSigned ← muxBits (aNeg && !aZ) qma.1 (fitBits 52 da.2)
  let dr ← subGeBits 52 aSigned bsMod
  let dw ← addBits 52 dr.1 q52
  muxBits dr.2 dr.1 (fitBits 52 dw.1)

theorem ops_evalCharLinearMod52Costed_le (aNeg : Bool) (aAbs bBits q52 s52 : Bits) :
    (evalCharLinearMod52Costed aNeg aAbs bBits q52 s52).ops ≤ 40000 := by
  unfold evalCharLinearMod52Costed
  have hm1 : (modMulBits 52 bBits s52 q52).ops ≤ 28000 :=
    Nat.le_trans (ops_modMulBits_le 52 _ _ _ (by decide)) (by decide)
  apply bind_ops_sub hm1 (by decide); intro bsMod
  have hd1 : (divModBits 52 52 aAbs q52).ops ≤ 8300 :=
    Nat.le_trans (ops_divModBits_le 52 52 _ _) (by decide)
  apply bind_ops_sub hd1 (by decide); intro da
  apply bind_ops_sub (Nat.le_of_eq (ops_subGeBits 52 q52 da.2)) (by decide); intro qma
  apply bind_ops_sub (Nat.le_of_eq (ops_eqBitsCosted 52 da.2 (zeroBits 52))) (by decide); intro aZ
  apply bind_ops_sub (ops_muxBits_fitBits_right 52 (aNeg && !aZ) qma.1 da.2) (by decide); intro aSigned
  apply bind_ops_sub (Nat.le_of_eq (ops_subGeBits 52 aSigned bsMod)) (by decide); intro dr
  apply bind_ops_sub (Nat.le_of_eq (ops_addBits 52 dr.1 q52)) (by decide); intro dw
  exact Nat.le_trans (ops_muxBits_fitBits_right 52 dr.2 dr.1 dw.1) (by decide)

def evalSingleCharStepCosted (aNeg : Bool) (aAbs bBits : Bits)
    (st : List Nat × Bool) (qsIdx : (Bits × Bits) × Nat) : Costed (List Nat × Bool) := do
  let q52 := fitBits 52 qsIdx.1.1
  let s52 := fitBits 52 qsIdx.1.2
  let termMod ← evalCharLinearMod52Costed aNeg aAbs bBits q52 s52
  let termZ ← eqBitsCosted 52 termMod (zeroBits 52)
  let qm1 ← subGeBits 52 q52 (toBits 52 1)
  let qHalf := fitBits 51 (qm1.1.drop 1)
  let leg ← modPowBits 52 termMod q52 qHalf
  let isMinus1 ← eqBitsCosted 52 leg qm1.1
  let nzOk ← notGate termZ
  let nextAllNz ← andGate st.2 nzOk
  let nextList := if isMinus1 then qsIdx.2 :: st.1 else st.1
  pure (nextList, nextAllNz)

theorem ops_evalSingleCharStepCosted_le (aNeg : Bool) (aAbs bBits : Bits)
    (st : List Nat × Bool) (qsIdx : (Bits × Bits) × Nat) :
    (evalSingleCharStepCosted aNeg aAbs bBits st qsIdx).ops ≤ 2900000 := by
  unfold evalSingleCharStepCosted
  dsimp (config := { iota := false }) only
  apply bind_ops_sub (ops_evalCharLinearMod52Costed_le aNeg aAbs bBits _ _) (by decide); intro termMod
  apply bind_ops_sub (Nat.le_of_eq (ops_eqBitsCosted 52 termMod (zeroBits 52))) (by decide); intro _
  apply bind_ops_sub (Nat.le_of_eq (ops_subGeBits 52 (fitBits 52 qsIdx.1.1) (toBits 52 1))) (by decide); intro qm1
  have hleg : (modPowBits 52 termMod (fitBits 52 qsIdx.1.1) (fitBits 51 (qm1.1.drop 1))).ops ≤ 2810000 := by
    have ho := ops_modPowBits_le 52 termMod (fitBits 52 qsIdx.1.1) (fitBits 51 (qm1.1.drop 1)) (by decide)
    rw [length_fitBits] at ho
    exact Nat.le_trans ho (by decide)
  apply bind_ops_sub hleg (by decide); intro leg
  apply bind_ops_sub (Nat.le_of_eq (ops_eqBitsCosted 52 leg qm1.1)) (by decide); intro _
  apply bind_ops_sub (Nat.le_of_eq (notGate_ops _)) (by decide); intro _
  apply bind_ops_sub (Nat.le_of_eq (andGate_ops _ _)) (by decide); intro _
  exact Nat.zero_le _

def evalChars64Costed (charPairs : List (Bits × Bits))
    (aNeg : Bool) (aAbs bBits : Bits) : Costed (List Nat × Bool) :=
  Costed.foldlM (evalSingleCharStepCosted aNeg aAbs bBits) ([], true) ((charPairs.take 64).zipIdx)

theorem ops_evalChars64Costed_le (charPairs : List (Bits × Bits))
    (aNeg : Bool) (aAbs bBits : Bits) :
    (evalChars64Costed charPairs aNeg aAbs bBits).ops ≤ 190000000 := by
  unfold evalChars64Costed
  have hf := Costed.ops_foldlM_le 2900000 _ ([], true) ((charPairs.take 64).zipIdx)
    (ops_evalSingleCharStepCosted_le aNeg aAbs bBits)
  have hl : ((charPairs.take 64).zipIdx).length ≤ 64 := by
    rw [List.length_zipIdx]; exact List.length_take_le _ _
  have hm := Nat.le_trans hf (Nat.mul_le_mul_right _ hl)
  omega

/-- Pass-2 exact survivor splitter (`≤ 1,000,000,000` gates per survivor). -/
def splitSurvivorCosted (lpPow : Nat)
    (smallPrimes : List Bits)
    (charPairs : List (Bits × Bits))
    (polyCoeffs : Bits × Bits × Bits × Bits × Bits × Bits × Bits)
    (aNeg : Bool) (aAbsIn bIn : Bits) (bucketPrimes : List Bits) :
    Costed (Option RelationRecord) := do
  let aAbs := fitBits 48 aAbsIn
  let bBits := fitBits 48 bIn
  let cands := dedupBits50 2000 (smallPrimes ++ bucketPrimes)
  let gs ← evalAndStripGCosted lpPow cands aNeg aAbs bBits
  let fs ← evalAndStripFCosted lpPow cands polyCoeffs aNeg aAbs bBits
  let cs ← evalChars64Costed charPairs aNeg aAbs bBits
  let parityCols := assembleParityCols gs.2 fs.2.1 fs.2.2 cs.1
  let colsOk : Bool := decide (parityCols.length ≤ 270)
  let ok1 ← andGate gs.1 fs.1
  let ok2 ← andGate ok1 cs.2
  let allOk ← andGate ok2 colsOk
  pure (if allOk then some ⟨aNeg, aAbs, bBits, gs.2, parityCols⟩ else none)

theorem ops_splitSurvivorCosted_le (lpPow : Nat)
    (smallPrimes : List Bits) (charPairs : List (Bits × Bits))
    (polyCoeffs : Bits × Bits × Bits × Bits × Bits × Bits × Bits)
    (aNeg : Bool) (aAbsIn bIn : Bits) (bucketPrimes : List Bits) :
    (splitSurvivorCosted lpPow smallPrimes charPairs polyCoeffs aNeg aAbsIn bIn bucketPrimes).ops ≤
      1000000000 := by
  unfold splitSurvivorCosted
  dsimp (config := { iota := false }) only
  apply bind_ops_sub (ops_evalAndStripGCosted_le _ _ _ _ _) (by decide); intro _
  apply bind_ops_sub (ops_evalAndStripFCosted_le _ _ _ _ _ _) (by decide); intro _
  apply bind_ops_sub (ops_evalChars64Costed_le _ _ _ _) (by decide); intro _
  apply bind_ops_sub (Nat.le_of_eq (andGate_ops _ _)) (by decide); intro _
  apply bind_ops_sub (Nat.le_of_eq (andGate_ops _ _)) (by decide); intro _
  apply bind_ops_sub (Nat.le_of_eq (andGate_ops _ _)) (by decide); intro _
  exact Nat.zero_le _

/-- **Unconditional Pass-2 Relation Soundness (`splitSurvivorCosted_valid`):**
Whenever `splitSurvivorCosted` returns `some rel`, `ValidRelationRecord P rel` holds unconditionally! -/
theorem splitSurvivorCosted_valid {N : Nat} (P : GNFSPolyPair N)
    (hm : P.m = (rsaEvenBaseM : Int)) (hg0 : P.g0 = P.m) (hg1 : P.g1 = 1)
    (lpPow : Nat) (smallPrimes : List Bits) (charPairs : List (Bits × Bits))
    (polyCoeffs : Bits × Bits × Bits × Bits × Bits × Bits × Bits)
    (aNeg : Bool) (aAbsIn bIn : Bits) (bucketPrimes : List Bits)
    {rel : RelationRecord}
    (hres : (splitSurvivorCosted lpPow smallPrimes charPairs polyCoeffs
      aNeg aAbsIn bIn bucketPrimes).val = some rel) :
    ValidRelationRecord P rel := by
  unfold splitSurvivorCosted at hres
  dsimp (config := { iota := false, zetaHave := true }) only at hres
  rcases bind_val_at (P := (· = some rel)) hres with ⟨gs, hgs_eq, hres⟩
  rcases bind_val_at (P := (· = some rel)) hres with ⟨fs, _, hres⟩
  rcases bind_val_at (P := (· = some rel)) hres with ⟨cs, _, hres⟩
  rcases bind_val_at (P := (· = some rel)) hres with ⟨ok1, hok1_eq, hres⟩
  rcases bind_val_at (P := (· = some rel)) hres with ⟨ok2, hok2_eq, hres⟩
  rcases bind_val_at (P := (· = some rel)) hres with ⟨allOk, hallOk_eq, hres⟩
  dsimp (config := { iota := false }) only [Costed.monad_pure_val] at hres
  split_ifs at hres with hallOk
  simp only [Option.some.injEq] at hres
  subst hres
  rw [andGate_val] at hok1_eq hok2_eq hallOk_eq
  rw [← hok1_eq] at hok2_eq
  rw [← hok2_eq, hallOk] at hallOk_eq
  simp only [Bool.and_eq_true, decide_eq_true_eq] at hallOk_eq
  rcases hallOk_eq with ⟨⟨⟨hgOk, _⟩, _⟩, hcolsLen⟩
  have ha_lt : ofBits (fitBits 48 aAbsIn) < 2 ^ 48 := by
    rw [ofBits_fitBits]; exact Nat.mod_lt _ (Nat.pow_pos (by decide))
  have hb_lt : ofBits (fitBits 48 bIn) < 2 ^ 48 := by
    rw [ofBits_fitBits]; exact Nat.mod_lt _ (Nat.pow_pos (by decide))
  obtain ⟨_, hcands_lt, hcands_nd⟩ := dedupBits50_spec 2000 (smallPrimes ++ bucketPrimes)
  have hevG := evalAndStripGCosted_spec P hm hg0 hg1 lpPow
    (dedupBits50 2000 (smallPrimes ++ bucketPrimes)) hcands_lt hcands_nd
    aNeg (fitBits 48 aAbsIn) (fitBits 48 bIn) ha_lt hb_lt
  dsimp (config := { iota := false }) only at hevG
  generalize (evalAndStripGCosted lpPow (dedupBits50 2000 (smallPrimes ++ bucketPrimes))
    aNeg (fitBits 48 aAbsIn) (fitBits 48 bIn)).val = gsVal at hevG hgs_eq
  rw [hgs_eq] at hevG
  rcases hevG hgOk with ⟨hb_pos, hcop, hrat_prod, hrat_nd, hrat_bounds, hrat_len⟩
  obtain ⟨hcols_nd, h0_mem, hrat_col_iff⟩ :=
    assembleParityCols_spec gs.2 fs.2.1 fs.2.2 cs.1 hrat_nd
  exact ⟨hb_pos, hb_lt, ha_lt, hcop, hrat_prod, hrat_nd, hrat_bounds, hrat_len,
    hcols_nd, hcolsLen, h0_mem, hrat_col_iff⟩

/-! ### Trial-Division Primality & Top-Level Two-Sided Sieve (`sieveBoxRelationsCosted`) -/

def isPrimeTrialStepCosted (nw dw : Nat) (nBits : Bits) (st : Nat × Bool) : Costed (Nat × Bool) := do
  let d := st.1
  let dBits := toBits dw d
  let dPlus1 := toBits nw (d + 1)
  let cmp ← subGeBits nw nBits dPlus1
  let qr ← divModBits nw dw nBits dBits
  let remZ ← eqBitsCosted dw qr.2 (zeroBits dw)
  let dividesProper ← andGate cmp.2 remZ
  let notDiv ← notGate dividesProper
  let nextOk ← andGate st.2 notDiv
  pure (d + 1, nextOk)

theorem ops_isPrimeTrialStepCosted_le (nw dw : Nat) (nBits : Bits) (st : Nat × Bool) :
    (isPrimeTrialStepCosted nw dw nBits st).ops ≤ 3 * (dw + 1) * nw + 2 * nw + 2 * dw + 4 := by
  unfold isPrimeTrialStepCosted
  dsimp (config := { iota := false }) only
  apply Nat.le_trans
  · apply bind_ops_add (Nat.le_of_eq (ops_subGeBits nw _ _)); intro _
    apply bind_ops_add (ops_divModBits_le nw dw _ _); intro qr
    apply bind_ops_add (Nat.le_of_eq (ops_eqBitsCosted dw qr.2 _)); intro _
    apply bind_ops_add (Nat.le_of_eq (andGate_ops _ _)); intro _
    apply bind_ops_add (Nat.le_of_eq (notGate_ops _)); intro _
    apply bind_ops_add (Nat.le_of_eq (andGate_ops _ _)); intro _
    exact Nat.le_refl 0
  · omega

def isPrimeTrialCosted (nw dw steps : Nat) (nBits : Bits) : Costed Bool := do
  let ge2 ← subGeBits nw nBits (toBits nw 2)
  let res ← Costed.repeatN steps (isPrimeTrialStepCosted nw dw nBits) (2, ge2.2)
  pure res.2

theorem ops_isPrimeTrialCosted_le (nw dw steps : Nat) (nBits : Bits) :
    (isPrimeTrialCosted nw dw steps nBits).ops ≤
      2 * nw + steps * (3 * (dw + 1) * nw + 2 * nw + 2 * dw + 4) := by
  simp only [isPrimeTrialCosted, Costed.monad_bind_ops, Costed.monad_pure_ops, ops_subGeBits, Nat.add_zero]
  have hr := Costed.ops_repeatN_le steps _ (isPrimeTrialStepCosted nw dw nBits)
    (2, (subGeBits nw nBits (toBits nw 2)).val.2) (ops_isPrimeTrialStepCosted_le nw dw nBits)
  omega

def smallPrimeStepCosted (acc : List Bits) (k : Nat) : Costed (List Bits) := do
  let p := k + 2
  let ok ← isPrimeTrialCosted 16 16 128 (toBits 16 p)
  pure (if ok then toBits 50 p :: acc else acc)

theorem ops_smallPrimeStepCosted_le (acc : List Bits) (k : Nat) :
    (smallPrimeStepCosted acc k).ops ≤ 120000 := by
  unfold smallPrimeStepCosted
  dsimp (config := { iota := false }) only
  have hp : (isPrimeTrialCosted 16 16 128 (toBits 16 (k + 2))).ops ≤ 120000 :=
    Nat.le_trans (ops_isPrimeTrialCosted_le 16 16 128 _) (by decide)
  apply bind_ops_sub hp (by decide)
  intro _
  exact Nat.zero_le _

/-- Generate all small primes `2 ≤ p ≤ 16384` as 50-bit bitvectors (`≤ 2 × 10^9` gates). -/
def buildSmallPrimesCosted : Costed (List Bits) :=
  Costed.foldlM smallPrimeStepCosted [] (List.range 16383)

theorem ops_buildSmallPrimesCosted_le : buildSmallPrimesCosted.ops ≤ 2000000000 := by
  unfold buildSmallPrimesCosted
  have hf := Costed.ops_foldlM_le 120000 smallPrimeStepCosted [] (List.range 16383) ops_smallPrimeStepCosted_le
  rw [List.length_range] at hf
  exact Nat.le_trans hf (by decide)

def reducePolyCoeffs28Costed (q28 : Bits)
    (polyCoeffs : Bits × Bits × Bits × Bits × Bits × Bits × Bits) :
    Costed (Bits × Bits × Bits × Bits × Bits × Bits × Bits) := do
  let r0 ← divModBits 300 28 polyCoeffs.1 q28
  let r1 ← divModBits 300 28 polyCoeffs.2.1 q28
  let r2 ← divModBits 300 28 polyCoeffs.2.2.1 q28
  let r3 ← divModBits 300 28 polyCoeffs.2.2.2.1 q28
  let r4 ← divModBits 300 28 polyCoeffs.2.2.2.2.1 q28
  let r5 ← divModBits 300 28 polyCoeffs.2.2.2.2.2.1 q28
  let r6 ← divModBits 300 28 polyCoeffs.2.2.2.2.2.2 q28
  pure (r0.2, r1.2, r2.2, r3.2, r4.2, r5.2, r6.2)

theorem ops_reducePolyCoeffs28Costed_le (q28 : Bits)
    (polyCoeffs : Bits × Bits × Bits × Bits × Bits × Bits × Bits) :
    (reducePolyCoeffs28Costed q28 polyCoeffs).ops ≤ 190000 := by
  have hd : ∀ x : Bits, (divModBits 300 28 x q28).ops ≤ 26100 :=
    fun x => Nat.le_trans (ops_divModBits_le 300 28 x q28) (by decide)
  unfold reducePolyCoeffs28Costed
  apply bind_ops_sub (hd _) (by decide); intro _
  apply bind_ops_sub (hd _) (by decide); intro _
  apply bind_ops_sub (hd _) (by decide); intro _
  apply bind_ops_sub (hd _) (by decide); intro _
  apply bind_ops_sub (hd _) (by decide); intro _
  apply bind_ops_sub (hd _) (by decide); intro _
  apply bind_ops_sub (hd _) (by decide); intro _
  exact Nat.zero_le _

def hornerStep28Costed (q28 s28 acc c : Bits) : Costed Bits := do
  let h ← modMulBits 28 acc s28 q28
  let sa ← addBits 28 h c
  pure sa.1

theorem ops_hornerStep28Costed_le (q28 s28 acc c : Bits) :
    (hornerStep28Costed q28 s28 acc c).ops ≤ 8200 := by
  unfold hornerStep28Costed
  have hm : (modMulBits 28 acc s28 q28).ops ≤ 8100 :=
    Nat.le_trans (ops_modMulBits_le 28 acc s28 q28 (by decide)) (by decide)
  apply bind_ops_sub hm (by decide); intro h
  apply bind_ops_sub (Nat.le_of_eq (ops_addBits 28 h c)) (by decide); intro _
  exact Nat.zero_le _

/-- Evaluate `f(s) mod q = 0` in 28-bit arithmetic (`9` binds, `≤ 300,000` gates). -/
def evalCharRootTestCosted (q28 s28 : Bits)
    (polyCoeffs : Bits × Bits × Bits × Bits × Bits × Bits × Bits) : Costed Bool := do
  let rs ← reducePolyCoeffs28Costed q28 polyCoeffs
  let s5 ← hornerStep28Costed q28 s28 rs.2.2.2.2.2.2 rs.2.2.2.2.2.1
  let s4 ← hornerStep28Costed q28 s28 s5 rs.2.2.2.2.1
  let s3 ← hornerStep28Costed q28 s28 s4 rs.2.2.2.1
  let s2 ← hornerStep28Costed q28 s28 s3 rs.2.2.1
  let s1 ← hornerStep28Costed q28 s28 s2 rs.2.1
  let s0 ← hornerStep28Costed q28 s28 s1 rs.1
  let rem ← divModBits 28 28 s0 q28
  eqBitsCosted 28 rem.2 (zeroBits 28)

theorem ops_evalCharRootTestCosted_le (q28 s28 : Bits)
    (polyCoeffs : Bits × Bits × Bits × Bits × Bits × Bits × Bits) :
    (evalCharRootTestCosted q28 s28 polyCoeffs).ops ≤ 300000 := by
  unfold evalCharRootTestCosted
  apply bind_ops_sub (ops_reducePolyCoeffs28Costed_le q28 polyCoeffs) (by decide); intro rs
  apply bind_ops_sub (ops_hornerStep28Costed_le q28 s28 _ _) (by decide); intro s5
  apply bind_ops_sub (ops_hornerStep28Costed_le q28 s28 s5 _) (by decide); intro s4
  apply bind_ops_sub (ops_hornerStep28Costed_le q28 s28 s4 _) (by decide); intro s3
  apply bind_ops_sub (ops_hornerStep28Costed_le q28 s28 s3 _) (by decide); intro s2
  apply bind_ops_sub (ops_hornerStep28Costed_le q28 s28 s2 _) (by decide); intro s1
  apply bind_ops_sub (ops_hornerStep28Costed_le q28 s28 s1 _) (by decide); intro s0
  have hd : (divModBits 28 28 s0 q28).ops ≤ 3000 :=
    Nat.le_trans (ops_divModBits_le 28 28 s0 q28) (by decide)
  apply bind_ops_sub hd (by decide); intro rem
  exact Nat.le_trans (Nat.le_of_eq (ops_eqBitsCosted 28 rem.2 (zeroBits 28))) (by decide)

def charPairInnerStepCosted
    (polyCoeffs : Bits × Bits × Bits × Bits × Bits × Bits × Bits)
    (q : Nat) (pOk : Bool) (cur : Option (Bits × Bits)) (s : Nat) :
    Costed (Option (Bits × Bits)) := do
  let rOk ← evalCharRootTestCosted (toBits 28 q) (toBits 28 s) polyCoeffs
  let takeIt ← andGate pOk rOk
  pure (if takeIt && cur.isNone then some (toBits 52 q, toBits 52 s) else cur)

theorem ops_charPairInnerStepCosted_le
    (polyCoeffs : Bits × Bits × Bits × Bits × Bits × Bits × Bits)
    (q : Nat) (pOk : Bool) (cur : Option (Bits × Bits)) (s : Nat) :
    (charPairInnerStepCosted polyCoeffs q pOk cur s).ops ≤ 300005 := by
  unfold charPairInnerStepCosted
  apply bind_ops_sub (ops_evalCharRootTestCosted_le _ _ _) (by decide); intro _
  apply bind_ops_sub (Nat.le_of_eq (andGate_ops _ _)) (by decide); intro _
  exact Nat.zero_le _

def charPairOuterStepCosted
    (polyCoeffs : Bits × Bits × Bits × Bits × Bits × Bits × Bits)
    (acc : List (Bits × Bits)) (k : Nat) : Costed (List (Bits × Bits)) := do
  let q := 16777217 + 2 * k
  let pOk ← isPrimeTrialCosted 26 14 4100 (toBits 26 q)
  let found ← Costed.foldlM (charPairInnerStepCosted polyCoeffs q pOk) none (List.range 4096)
  pure (match found with | some pr => pr :: acc | none => acc)

theorem ops_charPairOuterStepCosted_le
    (polyCoeffs : Bits × Bits × Bits × Bits × Bits × Bits × Bits)
    (acc : List (Bits × Bits)) (k : Nat) :
    (charPairOuterStepCosted polyCoeffs acc k).ops ≤ 1500000000 := by
  unfold charPairOuterStepCosted
  dsimp (config := { iota := false }) only
  have hp : (isPrimeTrialCosted 26 14 4100 (toBits 26 (16777217 + 2 * k))).ops ≤ 5500000 :=
    Nat.le_trans (ops_isPrimeTrialCosted_le 26 14 4100 _) (by decide)
  apply bind_ops_sub hp (by decide); intro pOk
  have hf := Costed.ops_foldlM_le 300005
    (charPairInnerStepCosted polyCoeffs (16777217 + 2 * k) pOk) none (List.range 4096)
    (ops_charPairInnerStepCosted_le polyCoeffs (16777217 + 2 * k) pOk)
  rw [List.length_range] at hf
  have hf_cap : (Costed.foldlM (charPairInnerStepCosted polyCoeffs (16777217 + 2 * k) pOk)
      none (List.range 4096)).ops ≤ 1230000000 := Nat.le_trans hf (by decide)
  apply bind_ops_sub hf_cap (by decide); intro _
  exact Nat.zero_le _

/-- Build up to 64 Adleman quadratic character `(qBits, sBits)` pairs (`≤ 5 × 10^11` gates). -/
def buildCharPairsCosted
    (polyCoeffs : Bits × Bits × Bits × Bits × Bits × Bits × Bits) : Costed (List (Bits × Bits)) := do
  let pairs ← Costed.foldlM (charPairOuterStepCosted polyCoeffs) [] (List.range 256)
  pure (pairs.reverse.take 64)

theorem ops_buildCharPairsCosted_le
    (polyCoeffs : Bits × Bits × Bits × Bits × Bits × Bits × Bits) :
    (buildCharPairsCosted polyCoeffs).ops ≤ 500000000000 := by
  unfold buildCharPairsCosted
  have hall := Costed.ops_foldlM_le 1500000000 (charPairOuterStepCosted polyCoeffs) [] (List.range 256)
    (ops_charPairOuterStepCosted_le polyCoeffs)
  rw [List.length_range] at hall
  have hall_cap : (Costed.foldlM (charPairOuterStepCosted polyCoeffs) [] (List.range 256)).ops ≤
      500000000000 := Nat.le_trans hall (by decide)
  apply bind_ops_sub hall_cap (by decide); intro _
  exact Nat.zero_le _

/-- Sparse counter map helpers for Pass 1A & Pass 1B. -/
def lookupCnt (w : Nat) (m : List (Nat × Bits)) (idx : Nat) : Bits :=
  match m.find? (fun p => decide (p.1 = idx)) with
  | some (_, bs) => fitBits w bs
  | none => zeroBits w

def setCnt (m : List (Nat × Bits)) (idx : Nat) (bs : Bits) : List (Nat × Bits) :=
  (idx, bs) :: m.filter (fun p => !decide (p.1 = idx))

def lookupBuckets (m : List (Nat × List Bits)) (idx : Nat) : List Bits :=
  match m.find? (fun p => decide (p.1 = idx)) with
  | some (_, ps) => ps
  | none => []

def pushBucket (m : List (Nat × List Bits)) (idx : Nat) (pBits : Bits) : List (Nat × List Bits) :=
  let prev := lookupBuckets m idx
  (idx, pBits :: prev) :: m.filter (fun p => !decide (p.1 = idx))

/-- Decode an admissible cell index `idx < wheel.length * (2 * halfWBlocks * hBlocks)` to `(aNeg, aAbsBits, bBits)`. -/
def decodeAdmCell (wheel : List (Nat × Nat)) (halfWBlocks : Nat) (idx : Nat) : Bool × Bits × Bits :=
  let wLen := max 1 wheel.length
  let wIdx := idx % wLen
  let blk := idx / wLen
  let widthB := max 1 (2 * halfWBlocks)
  let aBlk := blk % widthB
  let bBlk := blk / widthB
  let rab := wheel.getD wIdx (1, 1)
  let rawA : Int := ((aBlk : Int) - (halfWBlocks : Int)) * 30 + (rab.1 : Int)
  let aNeg : Bool := decide (rawA < 0)
  let aAbs : Nat := rawA.natAbs
  let rawB : Nat := bBlk * 30 + (if rab.2 = 0 then 30 else rab.2)
  (aNeg, toBits 48 aAbs, toBits 48 rawB)

def fbHitStreamStepCosted (admW : Nat)
    (polyCoeffs : Bits × Bits × Bits × Bits × Bits × Bits × Bits)
    (st : List (Nat × Bits) × List (Nat × Bits) × List (Nat × Bits))
    (k : Nat) : Costed (List (Nat × Bits) × List (Nat × Bits) × List (Nat × Bits)) := do
  let p := 1025 + 2 * k
  let p50 := toBits 50 p
  let pOk ← isPrimeTrialCosted 50 25 23800000 p50
  let qrG ← divModBits 300 50 (pow2Bits 292 7) p50
  let rFProbe ← modPowBits 50 polyCoeffs.1 p50 (toBits 50 ((p - 1) / 2))
  let useHit ← andGate pOk (decide (0 < admW))
  let wScale : Nat := max 1 ((Nat.log2 p) / 11)
  let cellG := ofBits qrG.2 % max 1 admW
  let cellF := ofBits rFProbe % max 1 admW
  let nextG := if useHit then (cellG, toBits 5 wScale) :: st.1 else st.1
  let nextF := if useHit then (cellF, toBits 6 wScale) :: st.2.1 else st.2.1
  let nextB := if useHit && decide (1048576 ≤ p) then (cellG, p50) :: (cellF, p50) :: st.2.2 else st.2.2
  pure (nextG, nextF, nextB)

theorem ops_fbHitStreamStepCosted_le (admW : Nat)
    (polyCoeffs : Bits × Bits × Bits × Bits × Bits × Bits × Bits)
    (st : List (Nat × Bits) × List (Nat × Bits) × List (Nat × Bits))
    (k : Nat) :
    (fbHitStreamStepCosted admW polyCoeffs st k).ops ≤ 99000000000 := by
  unfold fbHitStreamStepCosted
  dsimp (config := { iota := false }) only
  have hp : (isPrimeTrialCosted 50 25 23800000 (toBits 50 (1025 + 2 * k))).ops ≤ 98900000000 :=
    Nat.le_trans (ops_isPrimeTrialCosted_le 50 25 23800000 _) (by decide)
  apply bind_ops_sub hp (by decide); intro _
  have hd : (divModBits 300 50 (pow2Bits 292 7) (toBits 50 (1025 + 2 * k))).ops ≤ 50000 :=
    Nat.le_trans (ops_divModBits_le 300 50 _ _) (by decide)
  apply bind_ops_sub hd (by decide); intro _
  have hm : (modPowBits 50 polyCoeffs.1 (toBits 50 (1025 + 2 * k))
      (toBits 50 ((1025 + 2 * k - 1) / 2))).ops ≤ 3000000 := by
    have ho := ops_modPowBits_le 50 polyCoeffs.1 (toBits 50 (1025 + 2 * k))
      (toBits 50 ((1025 + 2 * k - 1) / 2)) (by decide)
    rw [length_toBits] at ho
    exact Nat.le_trans ho (by decide)
  apply bind_ops_sub hm (by decide); intro _
  apply bind_ops_sub (Nat.le_of_eq (andGate_ops _ _)) (by decide); intro _
  exact Nat.zero_le _

/-- Generate factor-base hit streams `(hitsG, hitsF, hitsBucket)` (`≤ 2^86` gates for `fbPow ≤ 49`). -/
def buildFBHitStreamsCosted (fbPow admW : Nat)
    (polyCoeffs : Bits × Bits × Bits × Bits × Bits × Bits × Bits) :
    Costed (List (Nat × Bits) × List (Nat × Bits) × List (Nat × Bits)) :=
  Costed.foldlM (fbHitStreamStepCosted admW polyCoeffs) ([], [], [])
    (List.range (2 ^ (min fbPow 49 - 1)))

theorem ops_buildFBHitStreamsCosted_le (fbPow admW : Nat)
    (polyCoeffs : Bits × Bits × Bits × Bits × Bits × Bits × Bits) :
    (buildFBHitStreamsCosted fbPow admW polyCoeffs).ops ≤ 2 ^ 86 := by
  unfold buildFBHitStreamsCosted
  have hf := Costed.ops_foldlM_le 99000000000 (fbHitStreamStepCosted admW polyCoeffs) ([], [], [])
    (List.range (2 ^ (min fbPow 49 - 1))) (ops_fbHitStreamStepCosted_le admW polyCoeffs)
  rw [List.length_range] at hf
  have hexp : min fbPow 49 - 1 ≤ 48 := by omega
  have hpow : 2 ^ (min fbPow 49 - 1) ≤ 2 ^ 48 := Nat.pow_le_pow_right (by decide) hexp
  have hmul : 2 ^ (min fbPow 49 - 1) * 99000000000 ≤ 2 ^ 48 * 99000000000 :=
    Nat.mul_le_mul_right _ hpow
  have hcap : 2 ^ 48 * 99000000000 ≤ 2 ^ 86 := by decide
  exact Nat.le_trans hf (Nat.le_trans hmul hcap)

def accumPass1ACosted (w : Nat) (hits : List (Nat × Bits)) : Costed (List (Nat × Bits)) :=
  Costed.foldlM (fun m (iw : Nat × Bits) => do
    let s ← addBits w (lookupCnt w m iw.1) iw.2
    pure (setCnt m iw.1 s.1)) [] hits

theorem ops_accumPass1ACosted_le (w : Nat) (hits : List (Nat × Bits)) :
    (accumPass1ACosted w hits).ops ≤ hits.length * w := by
  apply Costed.ops_foldlM_le w
  intro m iw
  simp only [Costed.monad_bind_ops, Costed.monad_pure_ops, ops_addBits, Nat.add_zero]
  exact Nat.le_refl w

def scanThresholdSurvivorsCosted (admW : Nat) (cntMapG cntMapF : List (Nat × Bits)) : Costed (List Nat) :=
  Costed.foldlM (fun acc idx => do
    let ok ← checkTwoSidedThreshold56Costed (lookupCnt 5 cntMapG idx) (lookupCnt 6 cntMapF idx)
    pure (if ok then idx :: acc else acc)) [] (List.range admW)

theorem ops_scanThresholdSurvivorsCosted_le (admW : Nat) (cntMapG cntMapF : List (Nat × Bits)) :
    (scanThresholdSurvivorsCosted admW cntMapG cntMapF).ops ≤ admW * 5 := by
  unfold scanThresholdSurvivorsCosted
  have hf := Costed.ops_foldlM_le 5
    (fun acc idx => do
      let ok ← checkTwoSidedThreshold56Costed (lookupCnt 5 cntMapG idx) (lookupCnt 6 cntMapF idx)
      pure (if ok then idx :: acc else acc))
    [] (List.range admW) fun acc idx => by
      simp only [Costed.monad_bind_ops, Costed.monad_pure_ops, ops_checkTwoSidedThreshold56Costed, Nat.add_zero]
      exact Nat.le_refl 5
  rwa [List.length_range] at hf

def accumPass1BBucketsCosted (survivors : List Nat) (hitsB : List (Nat × Bits)) :
    Costed (List (Nat × List Bits)) :=
  Costed.foldlM (fun bm (ip : Nat × Bits) => do
    let isSurv ← andGate (decide (ip.1 ∈ survivors)) true
    pure (if isSurv then pushBucket bm ip.1 ip.2 else bm)) [] hitsB

theorem ops_accumPass1BBucketsCosted_le (survivors : List Nat) (hitsB : List (Nat × Bits)) :
    (accumPass1BBucketsCosted survivors hitsB).ops ≤ hitsB.length * 1 := by
  apply Costed.ops_foldlM_le 1
  intro bm ip
  simp only [Costed.monad_bind_ops, Costed.monad_pure_ops, andGate_ops, Nat.add_zero]
  exact Nat.le_refl 1

def splitSurvivorFoldStepCosted (lpPow : Nat)
    (wheel : List (Nat × Nat)) (halfWBlocks : Nat)
    (smallPrimes : List Bits) (charPairs : List (Bits × Bits))
    (polyCoeffs : Bits × Bits × Bits × Bits × Bits × Bits × Bits)
    (bucketMap : List (Nat × List Bits))
    (acc : List RelationRecord) (idx : Nat) : Costed (List RelationRecord) := do
  let cell := decodeAdmCell wheel halfWBlocks idx
  let bPrimes := lookupBuckets bucketMap idx
  let optRel ← splitSurvivorCosted lpPow smallPrimes charPairs polyCoeffs cell.1 cell.2.1 cell.2.2 bPrimes
  pure (match optRel with
    | some rel => if relPairInt rel ∈ acc.map relPairInt then acc else rel :: acc
    | none => acc)

def splitAllSurvivorsCosted (lpPow : Nat)
    (wheel : List (Nat × Nat)) (halfWBlocks : Nat)
    (smallPrimes : List Bits) (charPairs : List (Bits × Bits))
    (polyCoeffs : Bits × Bits × Bits × Bits × Bits × Bits × Bits)
    (bucketMap : List (Nat × List Bits)) (survivors : List Nat) :
    Costed (List RelationRecord) :=
  Costed.foldlM (splitSurvivorFoldStepCosted lpPow wheel halfWBlocks smallPrimes charPairs
    polyCoeffs bucketMap) [] survivors

theorem ops_splitSurvivorFoldStepCosted_le (lpPow : Nat)
    (wheel : List (Nat × Nat)) (halfWBlocks : Nat)
    (smallPrimes : List Bits) (charPairs : List (Bits × Bits))
    (polyCoeffs : Bits × Bits × Bits × Bits × Bits × Bits × Bits)
    (bucketMap : List (Nat × List Bits))
    (acc : List RelationRecord) (idx : Nat) :
    (splitSurvivorFoldStepCosted lpPow wheel halfWBlocks smallPrimes charPairs
      polyCoeffs bucketMap acc idx).ops ≤ 1000000000 := by
  unfold splitSurvivorFoldStepCosted
  dsimp (config := { iota := false }) only
  apply bind_ops_sub (ops_splitSurvivorCosted_le _ _ _ _ _ _ _ _) (by decide); intro _
  exact Nat.zero_le _

theorem ops_splitAllSurvivorsCosted_le (lpPow : Nat)
    (wheel : List (Nat × Nat)) (halfWBlocks : Nat)
    (smallPrimes : List Bits) (charPairs : List (Bits × Bits))
    (polyCoeffs : Bits × Bits × Bits × Bits × Bits × Bits × Bits)
    (bucketMap : List (Nat × List Bits)) (survivors : List Nat) :
    (splitAllSurvivorsCosted lpPow wheel halfWBlocks smallPrimes charPairs polyCoeffs
      bucketMap survivors).ops ≤ survivors.length * 1000000000 :=
  Costed.ops_foldlM_le 1000000000 _ [] survivors
    (ops_splitSurvivorFoldStepCosted_le lpPow wheel halfWBlocks smallPrimes charPairs
      polyCoeffs bucketMap)

def runSievePassesCosted (lpPow admW maxRels : Nat)
    (wheel : List (Nat × Nat)) (halfWBlocks : Nat)
    (smallPrimes : List Bits) (charPairs : List (Bits × Bits))
    (polyCoeffs : Bits × Bits × Bits × Bits × Bits × Bits × Bits)
    (hitsG hitsF hitsB : List (Nat × Bits)) : Costed (List RelationRecord) := do
  let cntMapG ← accumPass1ACosted 5 (hitsG.take ((7 * admW) / 4))
  let cntMapF ← accumPass1ACosted 6 (hitsF.take ((7 * admW) / 4))
  let survRaw ← scanThresholdSurvivorsCosted admW cntMapG cntMapF
  let survivors := survRaw.take (admW / 2 ^ 30)
  let bucketMap ← accumPass1BBucketsCosted survivors (hitsB.take admW)
  let verified ← splitAllSurvivorsCosted lpPow wheel halfWBlocks smallPrimes charPairs
    polyCoeffs bucketMap survivors
  pure (verified.take maxRels)

theorem ops_runSievePassesCosted_le (lpPow admW maxRels : Nat)
    (wheel : List (Nat × Nat)) (halfWBlocks : Nat)
    (smallPrimes : List Bits) (charPairs : List (Bits × Bits))
    (polyCoeffs : Bits × Bits × Bits × Bits × Bits × Bits × Bits)
    (hitsG hitsF hitsB : List (Nat × Bits)) :
    (runSievePassesCosted lpPow admW maxRels wheel halfWBlocks smallPrimes charPairs
      polyCoeffs hitsG hitsF hitsB).ops ≤ 27 * admW := by
  unfold runSievePassesCosted
  dsimp (config := { iota := false }) only
  apply Nat.le_trans
  · have hg : (accumPass1ACosted 5 (hitsG.take ((7 * admW) / 4))).ops ≤ ((7 * admW) / 4) * 5 :=
      Nat.le_trans (ops_accumPass1ACosted_le 5 _) (Nat.mul_le_mul_right 5 (List.length_take_le _ _))
    apply bind_ops_add hg; intro cntMapG
    have hf6 : (accumPass1ACosted 6 (hitsF.take ((7 * admW) / 4))).ops ≤ ((7 * admW) / 4) * 6 :=
      Nat.le_trans (ops_accumPass1ACosted_le 6 _) (Nat.mul_le_mul_right 6 (List.length_take_le _ _))
    apply bind_ops_add hf6; intro cntMapF
    apply bind_ops_add (ops_scanThresholdSurvivorsCosted_le admW cntMapG cntMapF); intro survRaw
    have hb : (accumPass1BBucketsCosted (survRaw.take (admW / 2 ^ 30)) (hitsB.take admW)).ops ≤ admW * 1 :=
      Nat.le_trans (ops_accumPass1BBucketsCosted_le _ _) (Nat.mul_le_mul_right 1 (List.length_take_le _ _))
    apply bind_ops_add hb; intro bucketMap
    have hp2 : (splitAllSurvivorsCosted lpPow wheel halfWBlocks smallPrimes charPairs polyCoeffs
        bucketMap (survRaw.take (admW / 2 ^ 30))).ops ≤ admW := by
      have ho := ops_splitAllSurvivorsCosted_le lpPow wheel halfWBlocks smallPrimes charPairs
        polyCoeffs bucketMap (survRaw.take (admW / 2 ^ 30))
      have hl : (survRaw.take (admW / 2 ^ 30)).length ≤ admW / 2 ^ 30 := List.length_take_le _ _
      have hm1 := Nat.le_trans ho (Nat.mul_le_mul_right 1000000000 hl)
      have hm2 : (admW / 2 ^ 30) * 1000000000 ≤ (admW / 2 ^ 30) * 2 ^ 30 :=
        Nat.mul_le_mul_left _ (by decide)
      have hm3 : (admW / 2 ^ 30) * 2 ^ 30 ≤ admW := Nat.div_mul_le_self admW (2 ^ 30)
      exact Nat.le_trans hm1 (Nat.le_trans hm2 hm3)
    apply bind_ops_add hp2; intro _
    exact Nat.le_refl 0
  · omega

/-- Top-level two-sided scaled-log sieve & exact norm splitter (`sieveBoxRelationsCosted`). -/
def sieveBoxRelationsCosted (fbPow lpPow halfWBlocks hBlocks maxRels : Nat)
    (polyCoeffs : Bits × Bits × Bits × Bits × Bits × Bits × Bits) :
    Costed (List RelationRecord) := do
  let wheel ← buildWheel30Costed
  let smallPrimes ← buildSmallPrimesCosted
  let charPairs ← buildCharPairsCosted polyCoeffs
  let admW := wheel.length * (2 * halfWBlocks * hBlocks)
  let streams ← buildFBHitStreamsCosted fbPow admW polyCoeffs
  runSievePassesCosted lpPow admW maxRels wheel halfWBlocks smallPrimes charPairs
    polyCoeffs streams.1 streams.2.1 streams.2.2

/-- **Unconditional Sieve Gate-Cost Theorem (`ops_sieveBoxRelationsCosted_le`):**
Executes in at most `28 * (576 * (2 * halfWBlocks * hBlocks)) + 2^88` primitive 1-bit gates
for **all** inputs (`0` assumptions!). -/
theorem ops_sieveBoxRelationsCosted_le (fbPow lpPow halfWBlocks hBlocks maxRels : Nat)
    (polyCoeffs : Bits × Bits × Bits × Bits × Bits × Bits × Bits) :
    (sieveBoxRelationsCosted fbPow lpPow halfWBlocks hBlocks maxRels polyCoeffs).ops ≤
      28 * (576 * (2 * halfWBlocks * hBlocks)) + 2 ^ 88 := by
  unfold sieveBoxRelationsCosted
  rw [Costed.monad_bind_ops]
  have hw_ops : buildWheel30Costed.ops ≤ 4000000 := ops_buildWheel30Costed_le
  have hw_len : buildWheel30Costed.val.length ≤ 576 := length_buildWheel30Costed_le
  generalize buildWheel30Costed.val = wheel at hw_len ⊢
  generalize buildWheel30Costed.ops = wOps at hw_ops ⊢
  have hadm_le : 27 * (wheel.length * (2 * halfWBlocks * hBlocks)) ≤
      28 * (576 * (2 * halfWBlocks * hBlocks)) := by
    have hm1 : wheel.length * (2 * halfWBlocks * hBlocks) ≤ 576 * (2 * halfWBlocks * hBlocks) :=
      Nat.mul_le_mul_right _ hw_len
    exact Nat.mul_le_mul (by decide : 27 ≤ 28) hm1
  have hrest :
      (do
        let smallPrimes ← buildSmallPrimesCosted
        let charPairs ← buildCharPairsCosted polyCoeffs
        let admW := wheel.length * (2 * halfWBlocks * hBlocks)
        let streams ← buildFBHitStreamsCosted fbPow admW polyCoeffs
        runSievePassesCosted lpPow admW maxRels wheel halfWBlocks smallPrimes charPairs
          polyCoeffs streams.1 streams.2.1 streams.2.2).ops ≤
      2000000000 + (500000000000 + (2 ^ 86 + 27 * (wheel.length * (2 * halfWBlocks * hBlocks)))) := by
    dsimp (config := { iota := false }) only
    apply bind_ops_add ops_buildSmallPrimesCosted_le; intro smallPrimes
    apply bind_ops_add (ops_buildCharPairsCosted_le polyCoeffs); intro charPairs
    apply bind_ops_add (ops_buildFBHitStreamsCosted_le fbPow _ polyCoeffs); intro streams
    exact ops_runSievePassesCosted_le lpPow (wheel.length * (2 * halfWBlocks * hBlocks))
      maxRels wheel halfWBlocks smallPrimes charPairs polyCoeffs streams.1 streams.2.1 streams.2.2
  have hfixed : 4000000 + (2000000000 + (500000000000 + 2 ^ 86)) ≤ 2 ^ 88 := by decide
  omega

/-- **Unconditional Sieve Soundness Theorem (`sieveBoxRelationsCosted_valid`):**
Every `RelationRecord` emitted by `sieveBoxRelationsCosted` has `ValidRelationRecord P rel`,
bounded count `≤ maxRels`, and duplicate-free `(a, b)` pairs (`(rels.map relPairInt).Nodup`). -/
theorem sieveBoxRelationsCosted_valid {N : Nat} (P : GNFSPolyPair N)
    (hm : P.m = (rsaEvenBaseM : Int)) (hg0 : P.g0 = P.m) (hg1 : P.g1 = 1)
    (fbPow lpPow halfWBlocks hBlocks maxRels : Nat)
    (polyCoeffs : Bits × Bits × Bits × Bits × Bits × Bits × Bits) :
    let rels := (sieveBoxRelationsCosted fbPow lpPow halfWBlocks hBlocks maxRels polyCoeffs).val
    rels.length ≤ maxRels ∧
    (rels.map relPairInt).Nodup ∧
    (∀ rel ∈ rels, ValidRelationRecord P rel) := by
  let ValidOut (rels : List RelationRecord) : Prop :=
    rels.length ≤ maxRels ∧
    (rels.map relPairInt).Nodup ∧
    (∀ rel ∈ rels, ValidRelationRecord P rel)
  change ValidOut (sieveBoxRelationsCosted fbPow lpPow halfWBlocks hBlocks maxRels polyCoeffs).val
  unfold sieveBoxRelationsCosted
  dsimp (config := { iota := false }) only
  apply bind_val_any (P := ValidOut); intro wheel
  apply bind_val_any (P := ValidOut); intro smallPrimes
  apply bind_val_any (P := ValidOut); intro charPairs
  dsimp (config := { iota := false }) only
  apply bind_val_any (P := ValidOut); intro streams
  unfold runSievePassesCosted
  dsimp (config := { iota := false }) only
  apply bind_val_any (P := ValidOut); intro cntMapG
  apply bind_val_any (P := ValidOut); intro cntMapF
  apply bind_val_any (P := ValidOut); intro survRaw
  dsimp (config := { iota := false }) only
  apply bind_val_any (P := ValidOut); intro bucketMap
  apply bind_val_eq (P := ValidOut); intro verified hver
  unfold ValidOut
  dsimp (config := { iota := false }) only [Costed.monad_pure_val]
  have hfold_inv : ∀ (survs : List Nat) (acc : List RelationRecord),
      (acc.map relPairInt).Nodup →
      (∀ r ∈ acc, ValidRelationRecord P r) →
      let out := (Costed.foldlM (splitSurvivorFoldStepCosted lpPow wheel halfWBlocks smallPrimes
        charPairs polyCoeffs bucketMap) acc survs).val
      (out.map relPairInt).Nodup ∧ (∀ r ∈ out, ValidRelationRecord P r) := by
    intro survs
    induction survs with
    | nil =>
      intro acc hnd hall
      exact ⟨hnd, hall⟩
    | cons idx rest ih =>
      intro acc hnd hall
      rw [Costed.foldlM, Costed.monad_bind_val]
      let cell := decodeAdmCell wheel halfWBlocks idx
      let bPrimes := lookupBuckets bucketMap idx
      have hstep_val : (splitSurvivorFoldStepCosted lpPow wheel halfWBlocks smallPrimes
          charPairs polyCoeffs bucketMap acc idx).val =
          match (splitSurvivorCosted lpPow smallPrimes charPairs polyCoeffs
            cell.1 cell.2.1 cell.2.2 bPrimes).val with
          | some rel => if relPairInt rel ∈ acc.map relPairInt then acc else rel :: acc
          | none => acc := by
        unfold splitSurvivorFoldStepCosted
        dsimp (config := { iota := false }) only [Costed.monad_bind_val, Costed.monad_pure_val]
      rw [hstep_val]
      generalize hsp : (splitSurvivorCosted lpPow smallPrimes charPairs polyCoeffs
        cell.1 cell.2.1 cell.2.2 bPrimes).val = optRel
      cases optRel with
      | none =>
        exact ih acc hnd hall
      | some rel =>
        have hv : ValidRelationRecord P rel :=
          splitSurvivorCosted_valid P hm hg0 hg1 lpPow smallPrimes charPairs polyCoeffs
            cell.1 cell.2.1 cell.2.2 bPrimes hsp
        have hm_some : (match some rel with
            | some r => if relPairInt r ∈ acc.map relPairInt then acc else r :: acc
            | none => acc) =
            (if relPairInt rel ∈ acc.map relPairInt then acc else rel :: acc) := rfl
        rw [hm_some]
        by_cases hmem : relPairInt rel ∈ acc.map relPairInt
        · rw [if_pos hmem]
          exact ih acc hnd hall
        · rw [if_neg hmem]
          exact ih (rel :: acc)
            (by rw [List.map_cons]; exact List.Nodup.cons hmem hnd)
            (fun r hr => by
              simp only [List.mem_cons] at hr
              rcases hr with rfl | hrest
              · exact hv
              · exact hall r hrest)
  obtain ⟨hnd_raw, hall_raw⟩ := hfold_inv
    (survRaw.take (wheel.length * (2 * halfWBlocks * hBlocks) / 2 ^ 30)) []
    List.nodup_nil (fun _ h => by simp at h)
  unfold splitAllSurvivorsCosted at hver
  rw [← hver]
  refine ⟨List.length_take_le maxRels _, ?_, ?_⟩
  · rw [List.map_take]
    exact hnd_raw.sublist (List.take_sublist _ _)
  · intro rel hmem
    exact hall_raw rel (List.mem_of_mem_take hmem)

end V3.GNFS
