/-!
# `1_CostModel` — Full-Adder & Boolean Gate Bit-Operation Model

This file defines the computation and cost model from scratch in Lean 4 Core (zero external
dependencies, zero `axiom` declarations, zero `sorry`):

1. `Costed α`: a value paired with an exact count of primitive 1-bit operations (`ops : Nat`).
   Its constructor is `private`: outside these 1-bit gates, costs can **only** be accumulated by
   invoking `xorGate`, `andGate`, `orGate`, `notGate`, `muxGate`, and `fullAdder`, each charging
   `1` bit operation.
2. Little-endian binary bitvectors (`Bits = List Bool`, `toBits`, `ofBits`) with exact conversion
   theorems.
3. Gate-level multi-bit arithmetic built strictly out of the 1-bit primitives, with proven
   correctness and explicit concrete bit-operation bounds:
   - ripple-carry addition (`addCarryBits`, `addBits`),
   - two's-complement subtraction and `≤` comparison (`subGeBits`, `absDiffBits`),
   - bitwise `NOT`, `XOR`, `MUX`, and nonzero test (`anyBit`),
   - shift-and-add multiplication (`mulBits`),
   - binary restoring division & remainder (`divModBits`),
   - bounded Euclidean greatest common divisor (`gcdBits`).
-/

namespace V3.CostModel

/-- A computation producing `val : α` using `ops : Nat` primitive 1-bit full-adder / Boolean
operations. `private mk` prevents downstream modules from fabricating arbitrary costs. -/
structure Costed (α : Type u) where
  private mk ::
  val : α
  ops : Nat

namespace Costed

/-- Pure wire routing / data grouping (0 arithmetic bit operations). -/
@[inline] def pure (x : α) : Costed α := ⟨x, 0⟩

/-- Sequential composition: sums exact bit operations of both stages. -/
@[inline] def bind (c : Costed α) (k : α → Costed β) : Costed β :=
  let r := k c.val
  ⟨r.val, c.ops + r.ops⟩

instance : Monad Costed where
  pure := Costed.pure
  bind := Costed.bind

@[simp] theorem pure_val (x : α) : (pure x : Costed α).val = x := rfl
@[simp] theorem pure_ops (x : α) : (pure x : Costed α).ops = 0 := rfl
@[simp] theorem bind_val (c : Costed α) (k : α → Costed β) :
    (bind c k).val = (k c.val).val := rfl
@[simp] theorem bind_ops (c : Costed α) (k : α → Costed β) :
    (bind c k).ops = c.ops + (k c.val).ops := rfl

@[simp] theorem monad_pure_val (x : α) : (Pure.pure x : Costed α).val = x := rfl
@[simp] theorem monad_pure_ops (x : α) : (Pure.pure x : Costed α).ops = 0 := rfl
@[simp] theorem monad_bind_val (c : Costed α) (k : α → Costed β) :
    (c >>= k).val = (k c.val).val := rfl
@[simp] theorem monad_bind_ops (c : Costed α) (k : α → Costed β) :
    (c >>= k).ops = c.ops + (k c.val).ops := rfl

/-- Repeat a state transition `n` times in `Costed`, accumulating exact bit operations. -/
def repeatN : Nat → (α → Costed α) → α → Costed α
  | 0, _, s => pure s
  | n + 1, step, s => do
    let s' ← step s
    repeatN n step s'

theorem ops_repeatN_le (n B : Nat) (step : α → Costed α) (s : α)
    (hstep : ∀ x, (step x).ops ≤ B) :
    (repeatN n step s).ops ≤ n * B := by
  induction n generalizing s with
  | zero => simp [repeatN]
  | succ n ih =>
    simp only [repeatN, monad_bind_ops]
    have h1 := hstep s
    have h2 := ih (step s).val
    have : (n + 1) * B = B + n * B := by rw [Nat.add_mul, Nat.one_mul, Nat.add_comm]
    omega

/-- Fold a `Costed` step over a list, accumulating exact bit operations. -/
def foldlM (step : α → β → Costed α) (init : α) : List β → Costed α
  | [] => pure init
  | x :: xs => do
    let s' ← step init x
    foldlM step s' xs

theorem ops_foldlM_le (B : Nat) (step : α → β → Costed α) (init : α) (xs : List β)
    (hstep : ∀ s x, (step s x).ops ≤ B) :
    (foldlM step init xs).ops ≤ xs.length * B := by
  induction xs generalizing init with
  | nil => simp [foldlM]
  | cons x xs ih =>
    simp only [foldlM, monad_bind_ops, List.length_cons]
    have h1 := hstep init x
    have h2 := ih (step init x).val
    have : (xs.length + 1) * B = B + xs.length * B := by
      rw [Nat.add_mul, Nat.one_mul, Nat.add_comm]
    omega

end Costed

/-! ## 1. Primitive 1-Bit Gates (`ops = 1` each) -/

/-- 1-bit `XOR` gate (1 bit-op). -/
def xorGate (a b : Bool) : Costed Bool := ⟨xor a b, 1⟩

/-- 1-bit `AND` gate (1 bit-op). -/
def andGate (a b : Bool) : Costed Bool := ⟨a && b, 1⟩

/-- 1-bit `OR` gate (1 bit-op). -/
def orGate (a b : Bool) : Costed Bool := ⟨a || b, 1⟩

/-- 1-bit `NOT` inverter (1 bit-op). -/
def notGate (a : Bool) : Costed Bool := ⟨!a, 1⟩

/-- 1-bit 2-to-1 multiplexer `if s then a else b` (1 bit-op). -/
def muxGate (s a b : Bool) : Costed Bool := ⟨if s then a else b, 1⟩

/-- 1-bit Full Adder `(a, b, cin) ↦ (sum, cout)` (1 full-adder bit-op). -/
def fullAdder (a b cin : Bool) : Costed (Bool × Bool) :=
  ⟨(xor (xor a b) cin, (a && b) || (cin && xor a b)), 1⟩

@[simp] theorem xorGate_val (a b : Bool) : (xorGate a b).val = xor a b := rfl
@[simp] theorem xorGate_ops (a b : Bool) : (xorGate a b).ops = 1 := rfl
@[simp] theorem andGate_val (a b : Bool) : (andGate a b).val = (a && b) := rfl
@[simp] theorem andGate_ops (a b : Bool) : (andGate a b).ops = 1 := rfl
@[simp] theorem orGate_val (a b : Bool) : (orGate a b).val = (a || b) := rfl
@[simp] theorem orGate_ops (a b : Bool) : (orGate a b).ops = 1 := rfl
@[simp] theorem notGate_val (a : Bool) : (notGate a).val = !a := rfl
@[simp] theorem notGate_ops (a : Bool) : (notGate a).ops = 1 := rfl
@[simp] theorem muxGate_val (s a b : Bool) : (muxGate s a b).val = (if s then a else b) := rfl
@[simp] theorem muxGate_ops (s a b : Bool) : (muxGate s a b).ops = 1 := rfl
@[simp] theorem fullAdder_ops (a b cin : Bool) : (fullAdder a b cin).ops = 1 := rfl

/-- Exact arithmetic soundness of a 1-bit full adder over `Nat`. -/
theorem fullAdder_arith (a b cin : Bool) :
    let sc := (fullAdder a b cin).val
    sc.1.toNat + 2 * sc.2.toNat = a.toNat + b.toNat + cin.toNat := by
  cases a <;> cases b <;> cases cin <;> rfl

/-! ## 2. Little-Endian Bitvectors (`Bits = List Bool`) -/

abbrev Bits := List Bool

/-- Decode a little-endian bit-list to a natural number. -/
def ofBits : Bits → Nat
  | [] => 0
  | b :: bs => b.toNat + 2 * ofBits bs

/-- Encode `n : Nat` into `w` little-endian bits (`n mod 2^w`). -/
def toBits : Nat → Nat → Bits
  | 0, _ => []
  | w + 1, n => decide (n % 2 = 1) :: toBits w (n / 2)

/-- Zero bitvector of width `w`. -/
def zeroBits (w : Nat) : Bits := List.replicate w false

@[simp] theorem length_toBits (w n : Nat) : (toBits w n).length = w := by
  induction w generalizing n with
  | zero => rfl
  | succ w ih => simp [toBits, ih]

@[simp] theorem length_zeroBits (w : Nat) : (zeroBits w).length = w := by
  simp [zeroBits]

@[simp] theorem ofBits_nil : ofBits [] = 0 := rfl
@[simp] theorem ofBits_cons (b : Bool) (bs : Bits) :
    ofBits (b :: bs) = b.toNat + 2 * ofBits bs := rfl

@[simp] theorem ofBits_zeroBits (w : Nat) : ofBits (zeroBits w) = 0 := by
  induction w with
  | zero => rfl
  | succ w ih =>
    unfold zeroBits at ih ⊢
    simp [List.replicate_succ, ih]

theorem ofBits_lt_two_pow (bs : Bits) : ofBits bs < 2 ^ bs.length := by
  induction bs with
  | nil => simp
  | cons b bs ih =>
    have hb : b.toNat ≤ 1 := by cases b <;> decide
    simp [List.length_cons, Nat.pow_succ]
    omega

private theorem mod_mul_two_add (a k m : Nat) (ha : a < 2) (hm : 0 < m) :
    (a + 2 * k) % (m * 2) = a + 2 * (k % m) := by
  have hk := Nat.div_add_mod k m
  have hlt : a + 2 * (k % m) < m * 2 := by
    have := Nat.mod_lt k hm
    omega
  have heq : a + 2 * k = (m * 2) * (k / m) + (a + 2 * (k % m)) := by
    have : 2 * k = 2 * (m * (k / m) + k % m) := by rw [hk]
    rw [this, Nat.mul_add]
    have : 2 * (m * (k / m)) = (m * 2) * (k / m) := by
      rw [← Nat.mul_assoc, Nat.mul_comm 2 m, Nat.mul_assoc]
    omega
  rw [heq, Nat.mul_add_mod, Nat.mod_eq_of_lt hlt]

theorem ofBits_toBits (w n : Nat) : ofBits (toBits w n) = n % 2 ^ w := by
  induction w generalizing n with
  | zero =>
    simp [toBits, Nat.mod_one]
  | succ w ih =>
    simp only [toBits, ofBits_cons, ih, Nat.pow_succ]
    have hbit : (decide (n % 2 = 1)).toNat = n % 2 := by
      have hlt : n % 2 < 2 := Nat.mod_lt n (by decide)
      cases hmod : n % 2 with
      | zero => simp
      | succ k =>
        have hk0 : k = 0 := by omega
        subst hk0; simp
    rw [hbit]
    have hn : n = n % 2 + 2 * (n / 2) := by
      have := Nat.div_add_mod n 2
      omega
    have hm := mod_mul_two_add (n % 2) (n / 2) (2 ^ w) (Nat.mod_lt n (by decide))
      (Nat.pow_pos (by decide))
    rw [← hn] at hm
    exact hm.symm

theorem ofBits_toBits_eq {w n : Nat} (hn : n < 2 ^ w) : ofBits (toBits w n) = n := by
  rw [ofBits_toBits, Nat.mod_eq_of_lt hn]

/-- Pad or truncate `bs` to exact width `w` (pure wire routing, 0 gates). -/
def fitBits : Nat → Bits → Bits
  | 0, _ => []
  | w + 1, [] => false :: fitBits w []
  | w + 1, b :: bs => b :: fitBits w bs

@[simp] theorem length_fitBits (w : Nat) (bs : Bits) : (fitBits w bs).length = w := by
  induction w generalizing bs with
  | zero => rfl
  | succ w ih =>
    cases bs <;> simp [fitBits, ih]

private theorem fitBits_nil (w : Nat) : fitBits w [] = zeroBits w := by
  induction w with
  | zero => rfl
  | succ w ih => simp [fitBits, zeroBits, List.replicate_succ, ih]

theorem ofBits_fitBits (w : Nat) (bs : Bits) : ofBits (fitBits w bs) = ofBits bs % 2 ^ w := by
  induction w generalizing bs with
  | zero => simp [fitBits, Nat.mod_one]
  | succ w ih =>
    cases bs with
    | nil =>
      rw [fitBits_nil, ofBits_zeroBits]
      simp
    | cons b bs =>
      simp only [fitBits, ofBits_cons, ih, Nat.pow_succ]
      have hb : b.toNat < 2 := by cases b <;> decide
      exact (mod_mul_two_add b.toNat (ofBits bs) (2 ^ w) hb (Nat.pow_pos (by decide))).symm

theorem fitBits_eq_self {w : Nat} {bs : Bits} (h : bs.length = w) : fitBits w bs = bs := by
  induction w generalizing bs with
  | zero =>
    cases bs with
    | nil => rfl
    | cons _ _ => simp at h
  | succ w ih =>
    cases bs with
    | nil => simp at h
    | cons b bs =>
      simp at h
      simp [fitBits, ih h]

/-! ## 3. Gate-Level Multi-Bit Arithmetic (`XOR`, `MUX`, `NOT`, `ADD`, `SUB`) -/

/-- Bitwise `NOT` of a bit-list (`bs.length` gates). -/
def notBits : Bits → Costed Bits
  | [] => pure []
  | b :: bs => do
    let b' ← notGate b
    let bs' ← notBits bs
    pure (b' :: bs')

@[simp] theorem length_notBits (bs : Bits) : (notBits bs).val.length = bs.length := by
  induction bs with
  | nil => rfl
  | cons b bs ih => simp [notBits, ih]

@[simp] theorem ops_notBits (bs : Bits) : (notBits bs).ops = bs.length := by
  induction bs with
  | nil => rfl
  | cons b bs ih => simp [notBits, ih]; omega

theorem ofBits_notBits (bs : Bits) :
    ofBits (notBits bs).val + ofBits bs + 1 = 2 ^ bs.length := by
  induction bs with
  | nil => rfl
  | cons b bs ih =>
    simp only [notBits, Costed.monad_bind_val, Costed.monad_pure_val, notGate_val,
      ofBits_cons, List.length_cons, Nat.pow_succ]
    have hb : (!b).toNat + b.toNat = 1 := by cases b <;> decide
    omega

/-- Bitwise `XOR` of two equal-width bit-lists (`xs.length` XOR gates). -/
def xorBits : Bits → Bits → Costed Bits
  | [], _ => pure []
  | _, [] => pure []
  | x :: xs, y :: ys => do
    let z ← xorGate x y
    let zs ← xorBits xs ys
    pure (z :: zs)

theorem length_xorBits (xs ys : Bits) (h : xs.length = ys.length) :
    (xorBits xs ys).val.length = xs.length := by
  induction xs generalizing ys with
  | nil => rfl
  | cons x xs ih =>
    cases ys with
    | nil => simp at h
    | cons y ys =>
      simp at h
      simp [xorBits, ih ys h]

theorem ops_xorBits (xs ys : Bits) (h : xs.length = ys.length) :
    (xorBits xs ys).ops = xs.length := by
  induction xs generalizing ys with
  | nil => rfl
  | cons x xs ih =>
    cases ys with
    | nil => simp at h
    | cons y ys =>
      simp at h
      simp [xorBits, ih ys h]
      omega

/-- Bitwise 2-to-1 multiplexer `if s then xs else ys` (`xs.length` MUX gates). -/
def muxBits (s : Bool) : Bits → Bits → Costed Bits
  | [], _ => pure []
  | _, [] => pure []
  | x :: xs, y :: ys => do
    let z ← muxGate s x y
    let zs ← muxBits s xs ys
    pure (z :: zs)

theorem muxBits_val_eq (s : Bool) (xs ys : Bits) (h : xs.length = ys.length) :
    (muxBits s xs ys).val = if s then xs else ys := by
  induction xs generalizing ys with
  | nil =>
    cases ys with
    | nil => cases s <;> rfl
    | cons _ _ => simp at h
  | cons x xs ih =>
    cases ys with
    | nil => simp at h
    | cons y ys =>
      simp at h
      simp [muxBits, ih ys h]
      cases s <;> rfl

theorem ops_muxBits (s : Bool) (xs ys : Bits) (h : xs.length = ys.length) :
    (muxBits s xs ys).ops = xs.length := by
  induction xs generalizing ys with
  | nil => rfl
  | cons x xs ih =>
    cases ys with
    | nil => simp at h
    | cons y ys =>
      simp at h
      simp [muxBits, ih ys h]
      omega

/-- Ripple-carry `w`-bit adder built from `w` `fullAdder` slices. -/
def addCarryBits : Bits → Bits → Bool → Costed (Bits × Bool)
  | [], _, cin => pure ([], cin)
  | _, [], cin => pure ([], cin)
  | x :: xs, y :: ys, cin => do
    let (s, c1) ← fullAdder x y cin
    let (ss, cout) ← addCarryBits xs ys c1
    pure (s :: ss, cout)

theorem length_addCarryBits (xs ys : Bits) (cin : Bool) (h : xs.length = ys.length) :
    (addCarryBits xs ys cin).val.1.length = xs.length := by
  induction xs generalizing ys cin with
  | nil => rfl
  | cons x xs ih =>
    cases ys with
    | nil => simp at h
    | cons y ys =>
      simp at h
      simp [addCarryBits, ih ys _ h]

theorem ops_addCarryBits (xs ys : Bits) (cin : Bool) (h : xs.length = ys.length) :
    (addCarryBits xs ys cin).ops = xs.length := by
  induction xs generalizing ys cin with
  | nil => rfl
  | cons x xs ih =>
    cases ys with
    | nil => simp at h
    | cons y ys =>
      simp at h
      simp [addCarryBits, ih ys _ h]
      omega

/-- Exact arithmetic theorem for the ripple-carry full-adder chain. -/
theorem ofBits_addCarryBits (xs ys : Bits) (cin : Bool) (h : xs.length = ys.length) :
    let res := (addCarryBits xs ys cin).val
    ofBits res.1 + res.2.toNat * 2 ^ xs.length = ofBits xs + ofBits ys + cin.toNat := by
  induction xs generalizing ys cin with
  | nil =>
    cases ys with
    | nil => simp [addCarryBits]
    | cons _ _ => simp at h
  | cons x xs ih =>
    cases ys with
    | nil => simp at h
    | cons y ys =>
      simp at h
      have hfa := fullAdder_arith x y cin
      dsimp only at hfa
      have hrec := ih ys (fullAdder x y cin).val.2 h
      dsimp only at hrec
      simp only [addCarryBits, Costed.monad_bind_val, Costed.monad_pure_val,
        ofBits_cons, List.length_cons, Nat.pow_succ]
      have hmul2 : (addCarryBits xs ys (fullAdder x y cin).val.2).val.2.toNat * (2 ^ xs.length * 2) =
          2 * ((addCarryBits xs ys (fullAdder x y cin).val.2).val.2.toNat * 2 ^ xs.length) := by
        rw [← Nat.mul_assoc, Nat.mul_comm _ 2]
      omega

/-- Fixed-width `w`-bit modular addition (`w` bit-ops). -/
def addBits (w : Nat) (xs ys : Bits) : Costed (Bits × Bool) :=
  addCarryBits (fitBits w xs) (fitBits w ys) false

theorem length_addBits (w : Nat) (xs ys : Bits) :
    (addBits w xs ys).val.1.length = w := by
  simp [addBits, length_addCarryBits]

theorem ops_addBits (w : Nat) (xs ys : Bits) :
    (addBits w xs ys).ops = w := by
  simp [addBits, ops_addCarryBits]

theorem ofBits_addBits (w : Nat) (xs ys : Bits) :
    let res := (addBits w xs ys).val
    ofBits res.1 + res.2.toNat * 2 ^ w = ofBits xs % 2 ^ w + ofBits ys % 2 ^ w := by
  have h := ofBits_addCarryBits (fitBits w xs) (fitBits w ys) false (by simp)
  simpa [addBits, ofBits_fitBits] using h

/-- Two's-complement `w`-bit subtraction `xs - ys` (`2 * w` bit-ops).
Returns `(diff, geFlag)` where `geFlag = true ↔ ofBits ys % 2^w ≤ ofBits xs % 2^w`,
and when `geFlag = true`, `ofBits diff = ofBits xs % 2^w - ofBits ys % 2^w`. -/
def subGeBits (w : Nat) (xs ys : Bits) : Costed (Bits × Bool) := do
  let ny ← notBits (fitBits w ys)
  addCarryBits (fitBits w xs) ny true

theorem length_subGeBits (w : Nat) (xs ys : Bits) :
    (subGeBits w xs ys).val.1.length = w := by
  simp [subGeBits, length_addCarryBits]

theorem ops_subGeBits (w : Nat) (xs ys : Bits) :
    (subGeBits w xs ys).ops = 2 * w := by
  simp [subGeBits, ops_addCarryBits]
  omega

theorem ofBits_subGeBits (w : Nat) (xs ys : Bits) :
    let res := (subGeBits w xs ys).val
    let a := ofBits xs % 2 ^ w
    let b := ofBits ys % 2 ^ w
    (res.2 = decide (b ≤ a)) ∧ (b ≤ a → ofBits res.1 = a - b) := by
  have hnot := ofBits_notBits (fitBits w ys)
  have hadd := ofBits_addCarryBits (fitBits w xs) (notBits (fitBits w ys)).val true (by simp)
  simp only [length_fitBits, ofBits_fitBits, Bool.toNat_true] at hnot hadd
  have hlt_d : ofBits (addCarryBits (fitBits w xs) (notBits (fitBits w ys)).val true).val.1 < 2 ^ w := by
    have := ofBits_lt_two_pow (addCarryBits (fitBits w xs) (notBits (fitBits w ys)).val true).val.1
    rw [length_addCarryBits _ _ _ (by simp), length_fitBits] at this
    exact this
  have hlt_a : ofBits xs % 2 ^ w < 2 ^ w := Nat.mod_lt _ (Nat.pow_pos (by decide))
  have hlt_b : ofBits ys % 2 ^ w < 2 ^ w := Nat.mod_lt _ (Nat.pow_pos (by decide))
  have hkey :
      ofBits (addCarryBits (fitBits w xs) (notBits (fitBits w ys)).val true).val.1 +
      (addCarryBits (fitBits w xs) (notBits (fitBits w ys)).val true).val.2.toNat * 2 ^ w +
      ofBits ys % 2 ^ w = ofBits xs % 2 ^ w + 2 ^ w := by omega
  simp only [subGeBits, Costed.monad_bind_val]
  cases hc : (addCarryBits (fitBits w xs) (notBits (fitBits w ys)).val true).val.2 with
  | false =>
    rw [hc] at hkey
    simp only [Bool.toNat_false, Nat.zero_mul, Nat.add_zero] at hkey
    have hgt : ¬(ofBits ys % 2 ^ w ≤ ofBits xs % 2 ^ w) := by omega
    simp [hgt]
  | true =>
    rw [hc] at hkey
    simp only [Bool.toNat_true, Nat.one_mul] at hkey
    have hle : ofBits ys % 2 ^ w ≤ ofBits xs % 2 ^ w := by omega
    simp [hle]
    omega

/-- Absolute difference `|xs - ys|` of two `w`-bit unsigned integers (`5 * w` bit-ops). -/
def absDiffBits (w : Nat) (xs ys : Bits) : Costed Bits := do
  let (d1, ge) ← subGeBits w xs ys
  let (d2, _) ← subGeBits w ys xs
  muxBits ge d1 d2

theorem absDiffBits_spec (w : Nat) (xs ys : Bits)
    (hx : ofBits xs < 2 ^ w) (hy : ofBits ys < 2 ^ w) :
    (absDiffBits w xs ys).val.length = w ∧
    ofBits (absDiffBits w xs ys).val =
      max (ofBits xs) (ofBits ys) - min (ofBits xs) (ofBits ys) ∧
    (absDiffBits w xs ys).ops = 5 * w := by
  have h1 := ofBits_subGeBits w xs ys
  have h2 := ofBits_subGeBits w ys xs
  simp only [Nat.mod_eq_of_lt hx, Nat.mod_eq_of_lt hy] at h1 h2
  have hl1 : (subGeBits w xs ys).val.1.length = w := length_subGeBits w xs ys
  have hl2 : (subGeBits w ys xs).val.1.length = w := length_subGeBits w ys xs
  have hlen_eq : (subGeBits w xs ys).val.1.length = (subGeBits w ys xs).val.1.length := by
    rw [hl1, hl2]
  refine ⟨?_, ?_, ?_⟩
  · simp only [absDiffBits, Costed.monad_bind_val]
    rw [muxBits_val_eq _ _ _ hlen_eq]
    cases (subGeBits w xs ys).val.2 <;> simp [hl1, hl2]
  · simp only [absDiffBits, Costed.monad_bind_val]
    rw [muxBits_val_eq _ _ _ hlen_eq]
    by_cases hle : ofBits ys ≤ ofBits xs
    · have hge : (subGeBits w xs ys).val.2 = true := by rw [h1.1]; simp [hle]
      rw [hge]; simp [h1.2 hle]; omega
    · have hge : (subGeBits w xs ys).val.2 = false := by rw [h1.1]; simp [hle]
      have hle' : ofBits xs ≤ ofBits ys := by omega
      rw [hge]; simp [h2.2 hle']; omega
  · simp only [absDiffBits, Costed.monad_bind_ops, ops_subGeBits]
    rw [ops_muxBits _ _ _ hlen_eq, hl1]
    omega

/-- OR-tree test for whether any bit in `bs` is `true` (`bs.length` gates). -/
def anyBit : Bits → Costed Bool
  | [] => pure false
  | b :: bs => do
    let rest ← anyBit bs
    orGate b rest

theorem ops_anyBit (bs : Bits) : (anyBit bs).ops = bs.length := by
  induction bs with
  | nil => rfl
  | cons b bs ih => simp [anyBit, ih]

theorem anyBit_eq_pos (bs : Bits) : (anyBit bs).val = decide (0 < ofBits bs) := by
  induction bs with
  | nil => rfl
  | cons b bs ih =>
    simp only [anyBit, Costed.monad_bind_val, orGate_val, ofBits_cons, ih]
    cases b with
    | false =>
      by_cases h : 0 < ofBits bs <;> simp [h] <;> omega
    | true =>
      have hpos : 0 < 1 + 2 * ofBits bs := by omega
      simp [hpos]

/-! ## 4. Gate-Level Shift-and-Add Multiplication (`mulBits`) -/

/-- Recursive shift-and-add loop computing `x * y` in width `outW` (`ys.length` steps). -/
def mulStepBits (outW : Nat) (x : Bits) : Bits → Costed Bits
  | [] => pure (zeroBits outW)
  | b :: bs => do
    let hi ← mulStepBits outW x bs
    let shifted := false :: fitBits (outW - 1) hi
    let (added, _) ← addBits outW shifted x
    muxBits b added shifted

/-- Multiply two `w`-bit unsigned bitvectors into a `2 * w`-bit product (`≤ 4 * w^2` bit-ops). -/
def mulBits (w : Nat) (xs ys : Bits) : Costed Bits :=
  mulStepBits (2 * w) (fitBits (2 * w) (fitBits w xs)) (fitBits w ys)

theorem length_mulStepBits (outW : Nat) (x ys : Bits) (hout : 1 ≤ outW) :
    (mulStepBits outW x ys).val.length = outW := by
  induction ys with
  | nil => simp [mulStepBits]
  | cons b bs ih =>
    have hsh : (false :: fitBits (outW - 1) (mulStepBits outW x bs).val).length = outW := by
      simp; omega
    have hadd : (addBits outW (false :: fitBits (outW - 1) (mulStepBits outW x bs).val) x).val.1.length = outW :=
      length_addBits _ _ _
    have hlen_eq : (addBits outW (false :: fitBits (outW - 1) (mulStepBits outW x bs).val) x).val.1.length =
        (false :: fitBits (outW - 1) (mulStepBits outW x bs).val).length := by rw [hadd, hsh]
    simp only [mulStepBits, Costed.monad_bind_val]
    rw [muxBits_val_eq _ _ _ hlen_eq]
    cases b <;> simp [hsh, hadd]

theorem ops_mulStepBits_le (outW : Nat) (x ys : Bits) (hout : 1 ≤ outW) :
    (mulStepBits outW x ys).ops ≤ 2 * outW * ys.length := by
  induction ys with
  | nil => simp [mulStepBits]
  | cons b bs ih =>
    have hsh : (false :: fitBits (outW - 1) (mulStepBits outW x bs).val).length = outW := by
      simp; omega
    have hadd : (addBits outW (false :: fitBits (outW - 1) (mulStepBits outW x bs).val) x).val.1.length = outW :=
      length_addBits _ _ _
    have hlen_eq : (addBits outW (false :: fitBits (outW - 1) (mulStepBits outW x bs).val) x).val.1.length =
        (false :: fitBits (outW - 1) (mulStepBits outW x bs).val).length := by rw [hadd, hsh]
    simp only [mulStepBits, Costed.monad_bind_ops, ops_addBits, List.length_cons]
    rw [ops_muxBits _ _ _ hlen_eq, hadd]
    have : 2 * outW * (bs.length + 1) = 2 * outW * bs.length + 2 * outW := by
      rw [Nat.mul_add, Nat.mul_one]
    omega

theorem ofBits_mulStepBits (outW : Nat) (x ys : Bits)
    (hout : 1 ≤ outW)
    (hx : ofBits x * 2 ^ ys.length ≤ 2 ^ outW) :
    ofBits (mulStepBits outW x ys).val = ofBits x * ofBits ys := by
  induction ys with
  | nil =>
    simp [mulStepBits]
  | cons b bs ih =>
    simp only [List.length_cons, Nat.pow_succ] at hx
    have hmul2_x : ofBits x * (2 ^ bs.length * 2) = 2 * (ofBits x * 2 ^ bs.length) := by
      rw [← Nat.mul_assoc, Nat.mul_comm (ofBits x * 2 ^ bs.length) 2]
    have hx_bs : ofBits x * 2 ^ bs.length ≤ 2 ^ outW := by omega
    have hrec := ih hx_bs
    have hpow : 2 ^ outW = 2 ^ (outW - 1) * 2 := by
      have hsub : outW - 1 + 1 = outW := by omega
      rw [← hsub, Nat.pow_succ, hsub]
    have hhi_bound : ofBits (mulStepBits outW x bs).val < 2 ^ (outW - 1) := by
      rw [hrec]
      have hlt_bs := ofBits_lt_two_pow bs
      by_cases hx0 : ofBits x = 0
      · rw [hx0, Nat.zero_mul]
        exact Nat.pow_pos (by decide)
      · have hmul_lt : ofBits x * ofBits bs < ofBits x * 2 ^ bs.length :=
          Nat.mul_lt_mul_of_pos_left hlt_bs (Nat.pos_of_ne_zero hx0)
        omega
    have hsh_len : (false :: fitBits (outW - 1) (mulStepBits outW x bs).val).length = outW := by
      simp; omega
    have hsh_val : ofBits (false :: fitBits (outW - 1) (mulStepBits outW x bs).val) =
        2 * ofBits (mulStepBits outW x bs).val := by
      simp only [ofBits_cons, Bool.toNat_false, Nat.zero_add, ofBits_fitBits,
        Nat.mod_eq_of_lt hhi_bound]
    have hx_lt : ofBits x < 2 ^ outW := by
      have h1 : 1 ≤ 2 ^ bs.length := Nat.pow_pos (by decide)
      have : ofBits x * 1 ≤ ofBits x * 2 ^ bs.length := Nat.mul_le_mul_left _ h1
      omega
    have hsum_lt : ofBits (false :: fitBits (outW - 1) (mulStepBits outW x bs).val) + ofBits x < 2 ^ outW := by
      rw [hsh_val, hrec]
      have hlt_bs := ofBits_lt_two_pow bs
      by_cases hx0 : ofBits x = 0
      · simp [hx0]; exact Nat.pow_pos (by decide)
      · have h1 : ofBits x * (2 * ofBits bs + 1) < ofBits x * (2 ^ bs.length * 2) :=
          Nat.mul_lt_mul_of_pos_left (by omega) (Nat.pos_of_ne_zero hx0)
        have h2 : ofBits x * (2 * ofBits bs + 1) = 2 * (ofBits x * ofBits bs) + ofBits x := by
          rw [Nat.mul_add, Nat.mul_one, ← Nat.mul_assoc (ofBits x) 2,
            Nat.mul_comm (ofBits x) 2, Nat.mul_assoc]
        omega
    have hadd_len : (addBits outW (false :: fitBits (outW - 1) (mulStepBits outW x bs).val) x).val.1.length = outW :=
      length_addBits _ _ _
    have hlen_eq : (addBits outW (false :: fitBits (outW - 1) (mulStepBits outW x bs).val) x).val.1.length =
        (false :: fitBits (outW - 1) (mulStepBits outW x bs).val).length := by
      rw [hadd_len, hsh_len]
    have hadd_eq := ofBits_addBits outW (false :: fitBits (outW - 1) (mulStepBits outW x bs).val) x
    dsimp only at hadd_eq
    have hsh_lt : ofBits (false :: fitBits (outW - 1) (mulStepBits outW x bs).val) < 2 ^ outW := by omega
    rw [Nat.mod_eq_of_lt hsh_lt, Nat.mod_eq_of_lt hx_lt] at hadd_eq
    have hcarry0 : (addBits outW (false :: fitBits (outW - 1) (mulStepBits outW x bs).val) x).val.2 = false := by
      cases hc : (addBits outW (false :: fitBits (outW - 1) (mulStepBits outW x bs).val) x).val.2 with
      | false => rfl
      | true =>
        rw [hc] at hadd_eq
        simp only [Bool.toNat_true, Nat.one_mul] at hadd_eq
        omega
    rw [hcarry0] at hadd_eq
    simp only [Bool.toNat_false, Nat.zero_mul, Nat.add_zero] at hadd_eq
    simp only [mulStepBits, Costed.monad_bind_val]
    rw [muxBits_val_eq b _ _ hlen_eq]
    cases b with
    | false =>
      simp only [Bool.false_eq_true, ↓reduceIte]
      rw [hsh_val, hrec, ofBits_cons, Bool.toNat_false, Nat.zero_add,
        ← Nat.mul_assoc 2, Nat.mul_comm 2 (ofBits x), Nat.mul_assoc]
    | true =>
      simp only [↓reduceIte]
      rw [hadd_eq, hsh_val, hrec, ofBits_cons, Bool.toNat_true,
        Nat.mul_add, Nat.mul_one, ← Nat.mul_assoc (ofBits x) 2,
        Nat.mul_comm (ofBits x) 2, Nat.mul_assoc]
      omega

/-- Exact multiplication theorem: `mulBits w xs ys` computes `(xs mod 2^w) * (ys mod 2^w)`
in at most `4 * w^2` primitive bit operations. -/
theorem mulBits_spec (w : Nat) (xs ys : Bits) (hw : 1 ≤ w) :
    (mulBits w xs ys).val.length = 2 * w ∧
    ofBits (mulBits w xs ys).val = (ofBits xs % 2 ^ w) * (ofBits ys % 2 ^ w) ∧
    (mulBits w xs ys).ops ≤ 4 * w * w := by
  have hout : 1 ≤ 2 * w := by omega
  have hlt_x : ofBits xs % 2 ^ w < 2 ^ w := Nat.mod_lt _ (Nat.pow_pos (by decide))
  have hpow2w : 2 ^ w ≤ 2 ^ (2 * w) := Nat.pow_le_pow_right (by decide) (by omega)
  have hlt_x2w : ofBits xs % 2 ^ w < 2 ^ (2 * w) := Nat.lt_of_lt_of_le hlt_x hpow2w
  have hx_val : ofBits (fitBits (2 * w) (fitBits w xs)) = ofBits xs % 2 ^ w := by
    rw [ofBits_fitBits, ofBits_fitBits, Nat.mod_eq_of_lt hlt_x2w]
  have hx_bound : ofBits (fitBits (2 * w) (fitBits w xs)) * 2 ^ (fitBits w ys).length ≤ 2 ^ (2 * w) := by
    rw [hx_val, length_fitBits]
    have hmul : (ofBits xs % 2 ^ w) * 2 ^ w ≤ 2 ^ w * 2 ^ w :=
      Nat.mul_le_mul_right _ (Nat.le_of_lt hlt_x)
    have hexp : 2 ^ w * 2 ^ w = 2 ^ (2 * w) := by
      rw [← Nat.pow_add, Nat.two_mul]
    omega
  refine ⟨length_mulStepBits _ _ _ hout, ?_, ?_⟩
  · unfold mulBits
    rw [ofBits_mulStepBits _ _ _ hout hx_bound, hx_val, ofBits_fitBits]
  · unfold mulBits
    have hops := ops_mulStepBits_le (2 * w) (fitBits (2 * w) (fitBits w xs)) (fitBits w ys) hout
    rw [length_fitBits] at hops
    have : 2 * (2 * w) * w = 4 * w * w := by
      calc 2 * (2 * w) * w = (2 * 2) * w * w := by rw [Nat.mul_assoc 2 2 w]
      _ = 4 * w * w := rfl
    omega

/-! ## 5. Gate-Level Restoring Division (`divModBits`) & Euclidean GCD (`gcdBits`) -/

/-- Restoring binary division step over dividend bit-list `num`, with `den` fitted to `w + 1` bits. -/
def divModStepBits (w : Nat) (den : Bits) : Bits → Costed (Bits × Bits)
  | [] => pure ([], zeroBits (w + 1))
  | b :: bs => do
    let (qHi, rHi) ← divModStepBits w den bs
    let rShift := b :: fitBits w rHi
    let (diff, ge) ← subGeBits (w + 1) rShift den
    let rNext ← muxBits ge diff rShift
    pure (ge :: qHi, rNext)

theorem ops_divModStepBits_le (w : Nat) (den num : Bits) :
    (divModStepBits w den num).ops ≤ 3 * (w + 1) * num.length := by
  induction num with
  | nil => simp [divModStepBits]
  | cons b bs ih =>
    let rHi := (divModStepBits w den bs).val.2
    let rShift := b :: fitBits w rHi
    have hl1 : (subGeBits (w + 1) rShift den).val.1.length = w + 1 := length_subGeBits _ _ _
    have hl2 : rShift.length = w + 1 := by simp [rShift]
    have hlen_eq : (subGeBits (w + 1) rShift den).val.1.length = rShift.length := by rw [hl1, hl2]
    simp only [divModStepBits, Costed.monad_bind_ops, Costed.monad_pure_ops,
      ops_subGeBits, List.length_cons]
    rw [ops_muxBits _ _ _ hlen_eq, hl1]
    have : 3 * (w + 1) * (bs.length + 1) = 3 * (w + 1) * bs.length + 3 * (w + 1) := by
      rw [Nat.mul_add, Nat.mul_one]
    omega

theorem divModStepBits_spec (w : Nat) (den num : Bits)
    (_hden_len : den.length = w + 1)
    (hden_pos : 0 < ofBits den)
    (hden_lt : ofBits den < 2 ^ w) :
    let res := (divModStepBits w den num).val
    res.1.length = num.length ∧
    res.2.length = w + 1 ∧
    ofBits res.1 * ofBits den + ofBits res.2 = ofBits num ∧
    ofBits res.2 < ofBits den ∧
    (divModStepBits w den num).ops ≤ 3 * (w + 1) * num.length := by
  induction num with
  | nil =>
    simp [divModStepBits, hden_pos]
  | cons b bs ih =>
    rcases ih with ⟨hq_len, hr_len, hdiv_eq, hr_lt, _⟩
    have hrHi_lt_2w : ofBits (divModStepBits w den bs).val.2 < 2 ^ w := Nat.lt_trans hr_lt hden_lt
    have hrShift_len : (b :: fitBits w (divModStepBits w den bs).val.2).length = w + 1 := by simp
    have hrShift_val : ofBits (b :: fitBits w (divModStepBits w den bs).val.2) =
        b.toNat + 2 * ofBits (divModStepBits w den bs).val.2 := by
      simp only [ofBits_cons, ofBits_fitBits, Nat.mod_eq_of_lt hrHi_lt_2w]
    have hb_le : b.toNat ≤ 1 := by cases b <;> decide
    have hrShift_lt_2den : ofBits (b :: fitBits w (divModStepBits w den bs).val.2) < 2 * ofBits den := by
      rw [hrShift_val]; omega
    have hrShift_lt_pow : ofBits (b :: fitBits w (divModStepBits w den bs).val.2) < 2 ^ (w + 1) := by
      rw [Nat.pow_succ]; omega
    have hden_lt_pow : ofBits den < 2 ^ (w + 1) := by
      rw [Nat.pow_succ]; omega
    have hsub := ofBits_subGeBits (w + 1) (b :: fitBits w (divModStepBits w den bs).val.2) den
    dsimp only at hsub
    simp only [Nat.mod_eq_of_lt hrShift_lt_pow, Nat.mod_eq_of_lt hden_lt_pow] at hsub
    have hdiff_len : (subGeBits (w + 1) (b :: fitBits w (divModStepBits w den bs).val.2) den).val.1.length = w + 1 :=
      length_subGeBits (w + 1) _ den
    have hlen_eq : (subGeBits (w + 1) (b :: fitBits w (divModStepBits w den bs).val.2) den).val.1.length =
        (b :: fitBits w (divModStepBits w den bs).val.2).length := by
      rw [hdiff_len, hrShift_len]
    refine ⟨?_, ?_, ?_, ?_, ops_divModStepBits_le w den (b :: bs)⟩
    · simp [divModStepBits, hq_len]
    · simp only [divModStepBits, Costed.monad_bind_val, Costed.monad_pure_val]
      rw [muxBits_val_eq _ _ _ hlen_eq]
      cases (subGeBits (w + 1) (b :: fitBits w (divModStepBits w den bs).val.2) den).val.2 <;>
        simp [hrShift_len, hdiff_len]
    · simp only [divModStepBits, Costed.monad_bind_val, Costed.monad_pure_val, ofBits_cons]
      rw [muxBits_val_eq _ _ _ hlen_eq]
      by_cases hle : ofBits den ≤ ofBits (b :: fitBits w (divModStepBits w den bs).val.2)
      · have hge : (subGeBits (w + 1) (b :: fitBits w (divModStepBits w den bs).val.2) den).val.2 = true := by
          rw [hsub.1]; exact decide_eq_true hle
        have hdiff_eq := hsub.2 hle
        rw [hge]; simp only [Bool.toNat_true, ↓reduceIte, hdiff_eq]
        rw [hrShift_val]
        have : (1 + 2 * ofBits (divModStepBits w den bs).val.1) * ofBits den =
            ofBits den + 2 * (ofBits (divModStepBits w den bs).val.1 * ofBits den) := by
          rw [Nat.add_mul, Nat.one_mul, Nat.mul_assoc 2]
        omega
      · have hge : (subGeBits (w + 1) (b :: fitBits w (divModStepBits w den bs).val.2) den).val.2 = false := by
          rw [hsub.1]; exact decide_eq_false hle
        rw [hge]; simp only [Bool.toNat_false, Nat.zero_add, Bool.false_eq_true, ↓reduceIte]
        rw [hrShift_val]
        have : 2 * ofBits (divModStepBits w den bs).val.1 * ofBits den =
            2 * (ofBits (divModStepBits w den bs).val.1 * ofBits den) := by
          rw [Nat.mul_assoc 2]
        omega
    · simp only [divModStepBits, Costed.monad_bind_val, Costed.monad_pure_val]
      rw [muxBits_val_eq _ _ _ hlen_eq]
      by_cases hle : ofBits den ≤ ofBits (b :: fitBits w (divModStepBits w den bs).val.2)
      · have hge : (subGeBits (w + 1) (b :: fitBits w (divModStepBits w den bs).val.2) den).val.2 = true := by
          rw [hsub.1]; exact decide_eq_true hle
        have hdiff_eq := hsub.2 hle
        rw [hge]; simp only [↓reduceIte, hdiff_eq]; omega
      · have hge : (subGeBits (w + 1) (b :: fitBits w (divModStepBits w den bs).val.2) den).val.2 = false := by
          rw [hsub.1]; exact decide_eq_false hle
        rw [hge]; simp only [Bool.false_eq_true, ↓reduceIte]; omega

private theorem euclid_div_mod_unique {n d q r : Nat}
    (hd : 0 < d) (heq : q * d + r = n) (hr : r < d) :
    q = n / d ∧ r = n % d := by
  have hm := Nat.div_add_mod n d
  rw [Nat.mul_comm d (n / d)] at hm
  have hlt_m : n % d < d := Nat.mod_lt n hd
  have hq_eq : q = n / d := by
    apply Classical.byContradiction
    intro hne
    rcases Nat.lt_or_gt_of_ne hne with hlt_q | hgt_q
    · have hle1 : (q + 1) * d ≤ (n / d) * d := Nat.mul_le_mul_right d hlt_q
      rw [Nat.add_mul, Nat.one_mul] at hle1
      omega
    · have hle1 : (n / d + 1) * d ≤ q * d := Nat.mul_le_mul_right d hgt_q
      rw [Nat.add_mul, Nat.one_mul] at hle1
      omega
  rw [hq_eq] at heq
  exact ⟨hq_eq, by omega⟩

/-- Divide `nw`-bit `num` by `w`-bit `den > 0`, returning `(quotient, remainder)` fitted to `(nw, w)` bits. -/
def divModBits (nw w : Nat) (num den : Bits) : Costed (Bits × Bits) := do
  let (q, r) ← divModStepBits w (fitBits (w + 1) (fitBits w den)) (fitBits nw num)
  pure (fitBits nw q, fitBits w r)

theorem ops_divModBits_le (nw w : Nat) (num den : Bits) :
    (divModBits nw w num den).ops ≤ 3 * (w + 1) * nw := by
  simp only [divModBits, Costed.monad_bind_ops, Costed.monad_pure_ops, Nat.add_zero]
  have h := ops_divModStepBits_le w (fitBits (w + 1) (fitBits w den)) (fitBits nw num)
  rwa [length_fitBits] at h

theorem divModBits_spec (nw w : Nat) (num den : Bits)
    (hnum : ofBits num < 2 ^ nw)
    (hden_pos : 0 < ofBits den)
    (hden_lt : ofBits den < 2 ^ w) :
    let res := (divModBits nw w num den).val
    res.1.length = nw ∧
    res.2.length = w ∧
    ofBits res.1 = ofBits num / ofBits den ∧
    ofBits res.2 = ofBits num % ofBits den ∧
    (divModBits nw w num den).ops ≤ 3 * (w + 1) * nw := by
  have hden_lt1 : ofBits den < 2 ^ (w + 1) := by rw [Nat.pow_succ]; omega
  have hden1_val : ofBits (fitBits (w + 1) (fitBits w den)) = ofBits den := by
    simp only [ofBits_fitBits, Nat.mod_eq_of_lt hden_lt, Nat.mod_eq_of_lt hden_lt1]
  have hstep := divModStepBits_spec w (fitBits (w + 1) (fitBits w den)) (fitBits nw num)
    (by simp) (by omega) (by omega)
  dsimp only at hstep
  rcases hstep with ⟨hq_len, _, hdiv_eq, hr_lt, _⟩
  rw [hden1_val, ofBits_fitBits, Nat.mod_eq_of_lt hnum] at hdiv_eq
  rw [hden1_val] at hr_lt
  rw [length_fitBits] at hq_len
  have hr_lt_2w : ofBits (divModStepBits w (fitBits (w + 1) (fitBits w den)) (fitBits nw num)).val.2 < 2 ^ w :=
    Nat.lt_trans hr_lt hden_lt
  have hq_eq_self : fitBits nw (divModStepBits w (fitBits (w + 1) (fitBits w den)) (fitBits nw num)).val.1 =
      (divModStepBits w (fitBits (w + 1) (fitBits w den)) (fitBits nw num)).val.1 := fitBits_eq_self hq_len
  obtain ⟨hq_u, hr_u⟩ := euclid_div_mod_unique hden_pos hdiv_eq hr_lt
  refine ⟨by simp [divModBits], by simp [divModBits], ?_, ?_, ops_divModBits_le nw w num den⟩
  · simp only [divModBits, Costed.monad_bind_val, Costed.monad_pure_val, hq_eq_self, hq_u]
  · simp only [divModBits, Costed.monad_bind_val, Costed.monad_pure_val, ofBits_fitBits]
    rw [Nat.mod_eq_of_lt hr_lt_2w, hr_u]

/-- One step of gate-level Euclidean GCD `(a, b) ↦ if b > 0 then (b, a % b) else (a, 0)`. -/
def gcdStepBits (w : Nat) (ab : Bits × Bits) : Costed (Bits × Bits) := do
  let (a, b) := ab
  let bPos ← anyBit (fitBits w b)
  let (_, r) ← divModBits w w a b
  let aNext ← muxBits bPos (fitBits w b) (fitBits w a)
  let bNext ← muxBits bPos r (zeroBits w)
  pure (aNext, bNext)

/-- Gate-level Euclidean GCD running `2 * w + 2` bounded iterations (`≤ (2w+2)*(3w^2+6w)` ops). -/
def gcdBits (w : Nat) (a b : Bits) : Costed Bits := do
  let (g, _) ← Costed.repeatN (2 * w + 2) (gcdStepBits w) (fitBits w a, fitBits w b)
  pure g

private theorem two_mul_mod_lt {b r : Nat} (hr_pos : 0 < r) (hr_lt : r < b) :
    2 * (b % r) < b := by
  by_cases h2r : 2 * r ≤ b
  · have hm : b % r < r := Nat.mod_lt b hr_pos
    omega
  · have hge1 : 1 ≤ b / r := Nat.div_pos (Nat.le_of_lt hr_lt) hr_pos
    have hlt2 : b / r < 2 := by
      apply Classical.byContradiction
      intro hge2
      have hle : r * 2 ≤ r * (b / r) := Nat.mul_le_mul_left r (by omega)
      have hd := Nat.div_add_mod b r
      omega
    have hdiv1 : b / r = 1 := by omega
    have hd := Nat.div_add_mod b r
    rw [hdiv1, Nat.mul_one] at hd
    omega

theorem ops_gcdStepBits_le (w : Nat) (ab : Bits × Bits) :
    (gcdStepBits w ab).ops ≤ 3 * (w + 1) * w + 3 * w := by
  rcases ab with ⟨a, b⟩
  have hl_ab : (fitBits w b).length = (fitBits w a).length := by simp
  have hr_len : (divModBits w w a b).val.2.length = w := by simp [divModBits]
  have hl_rz : (divModBits w w a b).val.2.length = (zeroBits w).length := by simp [hr_len]
  have hops_div := ops_divModBits_le w w a b
  simp only [gcdStepBits, Costed.monad_bind_ops, Costed.monad_pure_ops, ops_anyBit]
  rw [ops_muxBits _ _ _ hl_ab, ops_muxBits _ _ _ hl_rz, hr_len, length_fitBits]
  omega

theorem gcdStepBits_spec (w : Nat) (a b : Bits)
    (ha : ofBits a < 2 ^ w) (hb : ofBits b < 2 ^ w) :
    let res := (gcdStepBits w (a, b)).val
    res.1.length = w ∧
    res.2.length = w ∧
    ofBits res.1 < 2 ^ w ∧
    ofBits res.2 < 2 ^ w ∧
    Nat.gcd (ofBits res.1) (ofBits res.2) = Nat.gcd (ofBits a) (ofBits b) ∧
    (ofBits b = 0 → ofBits res.1 = ofBits a ∧ ofBits res.2 = 0) ∧
    (0 < ofBits b → ofBits res.1 = ofBits b ∧ ofBits res.2 = ofBits a % ofBits b) := by
  have hb_fit : ofBits (fitBits w b) = ofBits b := by
    rw [ofBits_fitBits, Nat.mod_eq_of_lt hb]
  have ha_fit : ofBits (fitBits w a) = ofBits a := by
    rw [ofBits_fitBits, Nat.mod_eq_of_lt ha]
  have hany := anyBit_eq_pos (fitBits w b)
  rw [hb_fit] at hany
  have hl_ab : (fitBits w b).length = (fitBits w a).length := by simp
  have hr_len : (divModBits w w a b).val.2.length = w := by simp [divModBits]
  have hl_rz : (divModBits w w a b).val.2.length = (zeroBits w).length := by simp [hr_len]
  by_cases hb0 : ofBits b = 0
  · have hbPos : (anyBit (fitBits w b)).val = false := by rw [hany]; simp [hb0]
    refine ⟨?_, ?_, ?_, ?_, ?_, ?_, ?_⟩
    · simp only [gcdStepBits, Costed.monad_bind_val, Costed.monad_pure_val, hbPos]
      rw [muxBits_val_eq false _ _ hl_ab]; simp
    · simp only [gcdStepBits, Costed.monad_bind_val, Costed.monad_pure_val, hbPos]
      rw [muxBits_val_eq false _ _ hl_rz]; simp
    · simp only [gcdStepBits, Costed.monad_bind_val, Costed.monad_pure_val, hbPos]
      rw [muxBits_val_eq false _ _ hl_ab]; simp [ha_fit, ha]
    · simp only [gcdStepBits, Costed.monad_bind_val, Costed.monad_pure_val, hbPos]
      rw [muxBits_val_eq false _ _ hl_rz]; simp; exact Nat.pow_pos (by decide)
    · simp only [gcdStepBits, Costed.monad_bind_val, Costed.monad_pure_val, hbPos]
      rw [muxBits_val_eq false _ _ hl_ab, muxBits_val_eq false _ _ hl_rz]
      simp [ha_fit, hb0]
    · intro _; simp only [gcdStepBits, Costed.monad_bind_val, Costed.monad_pure_val, hbPos]
      rw [muxBits_val_eq false _ _ hl_ab, muxBits_val_eq false _ _ hl_rz]
      simp [ha_fit]
    · intro hpos; omega
  · have hb_pos : 0 < ofBits b := Nat.pos_of_ne_zero hb0
    have hbPos : (anyBit (fitBits w b)).val = true := by rw [hany]; simp [hb_pos]
    have hdiv := divModBits_spec w w a b ha hb_pos hb
    rcases hdiv with ⟨_, _, _, hr_val, _⟩
    have hr_lt_b : ofBits (divModBits w w a b).val.2 < ofBits b := by
      rw [hr_val]; exact Nat.mod_lt _ hb_pos
    have hr_lt_pow : ofBits (divModBits w w a b).val.2 < 2 ^ w := Nat.lt_trans hr_lt_b hb
    refine ⟨?_, ?_, ?_, ?_, ?_, ?_, ?_⟩
    · simp only [gcdStepBits, Costed.monad_bind_val, Costed.monad_pure_val, hbPos]
      rw [muxBits_val_eq true _ _ hl_ab]; simp
    · simp only [gcdStepBits, Costed.monad_bind_val, Costed.monad_pure_val, hbPos]
      rw [muxBits_val_eq true _ _ hl_rz]; simp [hr_len]
    · simp only [gcdStepBits, Costed.monad_bind_val, Costed.monad_pure_val, hbPos]
      rw [muxBits_val_eq true _ _ hl_ab]; simp [hb_fit, hb]
    · simp only [gcdStepBits, Costed.monad_bind_val, Costed.monad_pure_val, hbPos]
      rw [muxBits_val_eq true _ _ hl_rz]; simpa using hr_lt_pow
    · simp only [gcdStepBits, Costed.monad_bind_val, Costed.monad_pure_val, hbPos]
      rw [muxBits_val_eq true _ _ hl_ab, muxBits_val_eq true _ _ hl_rz]
      simp only [ ↓reduceIte, hb_fit, hr_val]
      rw [Nat.gcd_comm (ofBits a) (ofBits b), Nat.gcd_rec (ofBits b) (ofBits a), Nat.gcd_comm]
    · intro h0; omega
    · intro _; simp only [gcdStepBits, Costed.monad_bind_val, Costed.monad_pure_val, hbPos]
      rw [muxBits_val_eq true _ _ hl_ab, muxBits_val_eq true _ _ hl_rz]
      simp [hb_fit, hr_val]

/-- Exact Euclidean GCD theorem: for `w`-bit unsigned inputs `a, b < 2^w`, `gcdBits w a b`
computes `Nat.gcd (ofBits a) (ofBits b)` in at most `(2 * w + 2) * (3 * w^2 + 6 * w)` bit-ops. -/
theorem gcdBits_spec (w : Nat) (a b : Bits)
    (ha : ofBits a < 2 ^ w) (hb : ofBits b < 2 ^ w) :
    (gcdBits w a b).val.length = w ∧
    ofBits (gcdBits w a b).val = Nat.gcd (ofBits a) (ofBits b) ∧
    (gcdBits w a b).ops ≤ (2 * w + 2) * (3 * (w + 1) * w + 3 * w) := by
  have hloop : ∀ (k : Nat) (x y : Bits),
      ofBits x < 2 ^ w → ofBits y < 2 ^ w → ofBits y < 2 ^ k →
      ((Costed.repeatN (2 * k + 2) (gcdStepBits w) (x, y)).val.1.length = w ∧
       ofBits (Costed.repeatN (2 * k + 2) (gcdStepBits w) (x, y)).val.1 =
         Nat.gcd (ofBits x) (ofBits y)) := by
    intro k
    induction k with
    | zero =>
      intro x y hx hy hy0
      have hy_zero : ofBits y = 0 := by simp at hy0; exact hy0
      have s1 := gcdStepBits_spec w x y hx hy
      rcases s1 with ⟨_, _, hx1, hy1, _, hz1, _⟩
      obtain ⟨hx1_eq, hy1_eq⟩ := hz1 hy_zero
      let p1 := (gcdStepBits w (x, y)).val
      have hp1_eta : p1 = (p1.1, p1.2) := rfl
      have s2 := gcdStepBits_spec w p1.1 p1.2 hx1 hy1
      rcases s2 with ⟨hl2, _, _, _, _, hz2, _⟩
      obtain ⟨hx2_eq, _⟩ := hz2 hy1_eq
      change (gcdStepBits w p1).val.1.length = w ∧
        ofBits (gcdStepBits w p1).val.1 = Nat.gcd (ofBits x) (ofBits y)
      rw [hp1_eta]
      refine ⟨hl2, ?_⟩
      rw [hx2_eq, hx1_eq, hy_zero, Nat.gcd_zero_right]
    | succ k ih =>
      intro x y hx hy hyk
      have s1 := gcdStepBits_spec w x y hx hy
      rcases s1 with ⟨_, _, hx1, hy1, hgcd1, hz1, hp1⟩
      let p1 := (gcdStepBits w (x, y)).val
      have hp1_eta : p1 = (p1.1, p1.2) := rfl
      have s2 := gcdStepBits_spec w p1.1 p1.2 hx1 hy1
      rcases s2 with ⟨_, _, hx2, hy2, hgcd2, hz2, hp2⟩
      let p2 := (gcdStepBits w (p1.1, p1.2)).val
      have hy2_lt : ofBits p2.2 < 2 ^ k := by
        by_cases hy0 : ofBits y = 0
        · obtain ⟨_, hy1_0⟩ := hz1 hy0
          obtain ⟨_, hy2_0⟩ := hz2 hy1_0
          rw [hy2_0]; exact Nat.pow_pos (by decide)
        · obtain ⟨hx1_eq, hy1_eq⟩ := hp1 (Nat.pos_of_ne_zero hy0)
          by_cases hy1_0 : ofBits p1.2 = 0
          · obtain ⟨_, hy2_0⟩ := hz2 hy1_0
            rw [hy2_0]; exact Nat.pow_pos (by decide)
          · obtain ⟨_, hy2_eq⟩ := hp2 (Nat.pos_of_ne_zero hy1_0)
            have hy1_lt_y : ofBits p1.2 < ofBits y := by
              rw [hy1_eq]; exact Nat.mod_lt _ (Nat.pos_of_ne_zero hy0)
            have hhalf := two_mul_mod_lt (Nat.pos_of_ne_zero hy1_0) hy1_lt_y
            rw [hx1_eq] at hy2_eq
            rw [hy2_eq]
            rw [Nat.pow_succ] at hyk
            omega
      have hrec := ih p2.1 p2.2 hx2 hy2 hy2_lt
      have hunroll : (Costed.repeatN (2 * (k + 1) + 2) (gcdStepBits w) (x, y)).val =
          (Costed.repeatN (2 * k + 2) (gcdStepBits w) (p2.1, p2.2)).val := by
        have hstep : 2 * (k + 1) + 2 = Nat.succ (Nat.succ (2 * k + 2)) := by omega
        rw [hstep]
        rfl
      rw [hunroll]
      exact ⟨hrec.1, by rw [hrec.2, hgcd2, hgcd1]⟩
  have hx_fit : ofBits (fitBits w a) = ofBits a := by rw [ofBits_fitBits, Nat.mod_eq_of_lt ha]
  have hy_fit : ofBits (fitBits w b) = ofBits b := by rw [ofBits_fitBits, Nat.mod_eq_of_lt hb]
  have hmain := hloop w (fitBits w a) (fitBits w b) (by rw [hx_fit]; exact ha)
    (by rw [hy_fit]; exact hb) (by rw [hy_fit]; exact hb)
  rw [hx_fit, hy_fit] at hmain
  have hops := Costed.ops_repeatN_le (2 * w + 2) (3 * (w + 1) * w + 3 * w)
    (gcdStepBits w) (fitBits w a, fitBits w b) (ops_gcdStepBits_le w)
  exact ⟨hmain.1, hmain.2, by simpa [gcdBits] using hops⟩

end V3.CostModel
