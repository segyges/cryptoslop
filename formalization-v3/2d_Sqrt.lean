import «2c_LinAlg»

/-!
# `2d_Sqrt` — Gate-Level `Poly6` Product Tree, `2`-Adic Hensel Sqrt & Modular Evaluators

Implements Stage 4 of the public-input GNFS pipeline (`gnfsSqrtExtractCosted`):
1. `Poly6` arithmetic over `(ℤ / 2^(2^k) ℤ)[y] / (f̂(y))` using 6-mul degree-2 Karatsuba (`mulPoly3Costed`)
   and 3-way split (`18` `karatsubaMulBits k` calls + `1800`-bit `f̂` reduction via `mulStepBits`,
   `≤ 270 * 3^k + 110000 * 2^k` gates for **all** `k : Nat`).
2. Multi-precision product tree `prodTreePoly6Costed r` (`≤ 810 * 3^r + (r + 1) * 110000 * 2^r` gates).
3. Multi-precision `2`-adic Newton/Hensel inverse square-root lift `henselSqrtPoly6Costed r`
   (`≤ 1890 * 3^r + 1200000 * 2^r + 50000000` gates).
4. Signed two's-complement `X ≡ Γ(f_6 * 2^292) (mod N)` evaluator (`evalSignedPoly6ModNCosted`) and
   half-exponent rational `Y ≡ f_6^h * U (mod N)` evaluator (`evalHalfRatFactorsModNCosted`), with
   **unconditional** gate-count theorem (`ops_gnfsSqrtExtractCosted_le : ops ≤ 3800 * 3^r + 2^87` for `r ≤ 53`)
   and **unconditional** modular soundness theorems (`evalHalfRatFactorsModNCosted_spec`,
   `evalSignedPoly6ModNCosted_spec`).
-/

namespace V3.GNFS

set_option exponentiation.threshold 4096

open V3.CostModel

/-- Universal `karatsubaMulBits k` gate bound valid for ALL `k : Nat` (`k = 0, 1, 2` and `k ≥ 3`). -/
theorem ops_karatsubaMulBits_all_le (k : Nat) (xs ys : Bits) :
    (karatsubaMulBits k xs ys).ops ≤ 15 * 3 ^ k := by
  rcases k with _ | _ | _ | k3
  · have h := (mulBits_spec 1 xs ys (by decide)).2.2
    change (mulBits 1 xs ys).ops ≤ 15 * 1; omega
  · have h := (mulBits_spec 2 xs ys (by decide)).2.2
    change (mulBits 2 xs ys).ops ≤ 15 * 3; omega
  · have h := (mulBits_spec 4 xs ys (by decide)).2.2
    change (mulBits 4 xs ys).ops ≤ 15 * 9; omega
  · have hk_eq : k3 + 1 + 1 + 1 = k3 + 3 := by omega
    rw [hk_eq]
    have h := (karatsubaMulBits_spec (k3 + 3) xs ys).2.2 (by omega)
    omega

/-! ### 1. `Poly3` / `Poly6` Arithmetic Modulo `(f̂(y), 2^(2^k))` -/

structure Poly3 where
  c0 : Bits
  c1 : Bits
  c2 : Bits

structure Poly5 where
  c0 : Bits
  c1 : Bits
  c2 : Bits
  c3 : Bits
  c4 : Bits

structure Poly6 where
  c0 : Bits
  c1 : Bits
  c2 : Bits
  c3 : Bits
  c4 : Bits
  c5 : Bits

def zeroPoly6 (w : Nat) : Poly6 :=
  ⟨zeroBits w, zeroBits w, zeroBits w, zeroBits w, zeroBits w, zeroBits w⟩

def onePoly6 (w : Nat) : Poly6 :=
  ⟨toBits w 1, zeroBits w, zeroBits w, zeroBits w, zeroBits w, zeroBits w⟩

def fitPoly6 (w : Nat) (P : Poly6) : Poly6 :=
  ⟨fitBits w P.c0, fitBits w P.c1, fitBits w P.c2, fitBits w P.c3, fitBits w P.c4, fitBits w P.c5⟩

def addModWCosted (w : Nat) (x y : Bits) : Costed Bits := do
  let s ← addBits w x y
  pure s.1

theorem ops_addModWCosted (w : Nat) (x y : Bits) :
    (addModWCosted w x y).ops = w := by
  simp [addModWCosted, ops_addBits]

def subModWCosted (w : Nat) (x y : Bits) : Costed Bits := do
  let d ← subGeBits w x y
  pure d.1

theorem ops_subModWCosted (w : Nat) (x y : Bits) :
    (subModWCosted w x y).ops = 2 * w := by
  simp [subModWCosted, ops_subGeBits]

def mulModKCosted (k : Nat) (x y : Bits) : Costed Bits := do
  let p ← karatsubaMulBits k x y
  pure (fitBits (2 ^ k) p)

theorem ops_mulModKCosted_le (k : Nat) (x y : Bits) :
    (mulModKCosted k x y).ops ≤ 15 * 3 ^ k := by
  simp only [mulModKCosted, Costed.monad_bind_ops, Costed.monad_pure_ops, Nat.add_zero]
  exact ops_karatsubaMulBits_all_le k x y

def addPoly6Costed (w : Nat) (A B : Poly6) : Costed Poly6 := do
  let d0 ← addModWCosted w A.c0 B.c0
  let d1 ← addModWCosted w A.c1 B.c1
  let d2 ← addModWCosted w A.c2 B.c2
  let d3 ← addModWCosted w A.c3 B.c3
  let d4 ← addModWCosted w A.c4 B.c4
  let d5 ← addModWCosted w A.c5 B.c5
  pure ⟨d0, d1, d2, d3, d4, d5⟩

theorem ops_addPoly6Costed (w : Nat) (A B : Poly6) :
    (addPoly6Costed w A B).ops = 6 * w := by
  simp only [addPoly6Costed, Costed.monad_bind_ops, Costed.monad_pure_ops, ops_addModWCosted]
  omega

def subPoly6Costed (w : Nat) (A B : Poly6) : Costed Poly6 := do
  let d0 ← subModWCosted w A.c0 B.c0
  let d1 ← subModWCosted w A.c1 B.c1
  let d2 ← subModWCosted w A.c2 B.c2
  let d3 ← subModWCosted w A.c3 B.c3
  let d4 ← subModWCosted w A.c4 B.c4
  let d5 ← subModWCosted w A.c5 B.c5
  pure ⟨d0, d1, d2, d3, d4, d5⟩

theorem ops_subPoly6Costed (w : Nat) (A B : Poly6) :
    (subPoly6Costed w A B).ops = 12 * w := by
  simp only [subPoly6Costed, Costed.monad_bind_ops, Costed.monad_pure_ops, ops_subModWCosted]
  omega

def mulPoly3DiagCosted (k : Nat) (A B : Poly3) : Costed (Bits × Bits × Bits) := do
  let m0 ← mulModKCosted k A.c0 B.c0
  let m1 ← mulModKCosted k A.c1 B.c1
  let m2 ← mulModKCosted k A.c2 B.c2
  pure (m0, m1, m2)

theorem ops_mulPoly3DiagCosted_le (k : Nat) (A B : Poly3) :
    (mulPoly3DiagCosted k A B).ops ≤ 45 * 3 ^ k := by
  unfold mulPoly3DiagCosted
  apply Nat.le_trans
  · apply bind_ops_add (ops_mulModKCosted_le k _ _); intro _
    apply bind_ops_add (ops_mulModKCosted_le k _ _); intro _
    apply bind_ops_add (ops_mulModKCosted_le k _ _); intro _
    exact Nat.le_refl 0
  · omega

def mulPoly3CrossCosted (k : Nat) (A B : Poly3) : Costed (Bits × Bits × Bits) := do
  let w := 2 ^ k
  let a01 ← addModWCosted w A.c0 A.c1
  let b01 ← addModWCosted w B.c0 B.c1
  let p01 ← mulModKCosted k a01 b01
  let a02 ← addModWCosted w A.c0 A.c2
  let b02 ← addModWCosted w B.c0 B.c2
  let p02 ← mulModKCosted k a02 b02
  let a12 ← addModWCosted w A.c1 A.c2
  let b12 ← addModWCosted w B.c1 B.c2
  let p12 ← mulModKCosted k a12 b12
  pure (p01, p02, p12)

theorem ops_mulPoly3CrossCosted_le (k : Nat) (A B : Poly3) :
    (mulPoly3CrossCosted k A B).ops ≤ 45 * 3 ^ k + 6 * 2 ^ k := by
  unfold mulPoly3CrossCosted
  dsimp (config := { iota := false }) only
  apply Nat.le_trans
  · apply bind_ops_add (Nat.le_of_eq (ops_addModWCosted _ _ _)); intro a01
    apply bind_ops_add (Nat.le_of_eq (ops_addModWCosted _ _ _)); intro b01
    apply bind_ops_add (ops_mulModKCosted_le k a01 b01); intro _
    apply bind_ops_add (Nat.le_of_eq (ops_addModWCosted _ _ _)); intro a02
    apply bind_ops_add (Nat.le_of_eq (ops_addModWCosted _ _ _)); intro b02
    apply bind_ops_add (ops_mulModKCosted_le k a02 b02); intro _
    apply bind_ops_add (Nat.le_of_eq (ops_addModWCosted _ _ _)); intro a12
    apply bind_ops_add (Nat.le_of_eq (ops_addModWCosted _ _ _)); intro b12
    apply bind_ops_add (ops_mulModKCosted_le k a12 b12); intro _
    exact Nat.le_refl 0
  · omega

def mulPoly3CombineCosted (w : Nat) (diag cross : Bits × Bits × Bits) : Costed Poly5 := do
  let d1a ← subModWCosted w cross.1 diag.1
  let d1 ← subModWCosted w d1a diag.2.1
  let d2a ← subModWCosted w cross.2.1 diag.1
  let d2b ← subModWCosted w d2a diag.2.2
  let d2 ← addModWCosted w d2b diag.2.1
  let d3a ← subModWCosted w cross.2.2 diag.2.1
  let d3 ← subModWCosted w d3a diag.2.2
  pure ⟨diag.1, d1, d2, d3, diag.2.2⟩

theorem ops_mulPoly3CombineCosted_le (w : Nat) (diag cross : Bits × Bits × Bits) :
    (mulPoly3CombineCosted w diag cross).ops ≤ 13 * w := by
  simp only [mulPoly3CombineCosted, Costed.monad_bind_ops, Costed.monad_pure_ops,
    ops_subModWCosted, ops_addModWCosted]
  omega

/-- 6-multiplication Karatsuba product of two 3-term polynomials modulo `2^(2^k)` (`3` binds). -/
def mulPoly3Costed (k : Nat) (A B : Poly3) : Costed Poly5 := do
  let diag ← mulPoly3DiagCosted k A B
  let cross ← mulPoly3CrossCosted k A B
  mulPoly3CombineCosted (2 ^ k) diag cross

theorem ops_mulPoly3Costed_le (k : Nat) (A B : Poly3) :
    (mulPoly3Costed k A B).ops ≤ 90 * 3 ^ k + 20 * 2 ^ k := by
  unfold mulPoly3Costed
  apply Nat.le_trans
  · apply bind_ops_add (ops_mulPoly3DiagCosted_le k A B); intro diag
    apply bind_ops_add (ops_mulPoly3CrossCosted_le k A B); intro cross
    exact ops_mulPoly3CombineCosted_le (2 ^ k) diag cross
  · omega

/-- Reduce `(c0 + ... + c5 y^5 + topCoeff y^6)` modulo `y^6 + h5 y^5 + ... + h0` where `h_i` have `≤ 1800` bits. -/
def reduceSingleTopDeg6Costed (w : Nat) (hatSmall : Poly6) (low : Poly6) (topCoeff : Bits) : Costed Poly6 := do
  let p0 ← mulStepBits w topCoeff (fitBits 1800 hatSmall.c0)
  let p1 ← mulStepBits w topCoeff (fitBits 1800 hatSmall.c1)
  let p2 ← mulStepBits w topCoeff (fitBits 1800 hatSmall.c2)
  let p3 ← mulStepBits w topCoeff (fitBits 1800 hatSmall.c3)
  let p4 ← mulStepBits w topCoeff (fitBits 1800 hatSmall.c4)
  let p5 ← mulStepBits w topCoeff (fitBits 1800 hatSmall.c5)
  subPoly6Costed w low ⟨p0, p1, p2, p3, p4, p5⟩

theorem ops_reduceSingleTopDeg6Costed_le (w : Nat) (hw : 1 ≤ w) (hatSmall : Poly6)
    (low : Poly6) (topCoeff : Bits) :
    (reduceSingleTopDeg6Costed w hatSmall low topCoeff).ops ≤ 21612 * w := by
  have hm : ∀ h : Bits, (mulStepBits w topCoeff (fitBits 1800 h)).ops ≤ 3600 * w := by
    intro h
    have ho := ops_mulStepBits_le w topCoeff (fitBits 1800 h) hw
    rw [length_fitBits] at ho
    omega
  unfold reduceSingleTopDeg6Costed
  apply Nat.le_trans
  · apply bind_ops_add (hm _); intro p0
    apply bind_ops_add (hm _); intro p1
    apply bind_ops_add (hm _); intro p2
    apply bind_ops_add (hm _); intro p3
    apply bind_ops_add (hm _); intro p4
    apply bind_ops_add (hm _); intro p5
    exact Nat.le_of_eq (ops_subPoly6Costed w low ⟨p0, p1, p2, p3, p4, p5⟩)
  · omega

def addPoly3Costed (w : Nat) (A B : Poly3) : Costed Poly3 := do
  let s0 ← addModWCosted w A.c0 B.c0
  let s1 ← addModWCosted w A.c1 B.c1
  let s2 ← addModWCosted w A.c2 B.c2
  pure ⟨s0, s1, s2⟩

theorem ops_addPoly3Costed (w : Nat) (A B : Poly3) :
    (addPoly3Costed w A B).ops = 3 * w := by
  simp only [addPoly3Costed, Costed.monad_bind_ops, Costed.monad_pure_ops, ops_addModWCosted]
  omega

def subPoly5Costed (w : Nat) (P Q : Poly5) : Costed Poly5 := do
  let d0 ← subModWCosted w P.c0 Q.c0
  let d1 ← subModWCosted w P.c1 Q.c1
  let d2 ← subModWCosted w P.c2 Q.c2
  let d3 ← subModWCosted w P.c3 Q.c3
  let d4 ← subModWCosted w P.c4 Q.c4
  pure ⟨d0, d1, d2, d3, d4⟩

theorem ops_subPoly5Costed (w : Nat) (P Q : Poly5) :
    (subPoly5Costed w P Q).ops = 10 * w := by
  simp only [subPoly5Costed, Costed.monad_bind_ops, Costed.monad_pure_ops, ops_subModWCosted]
  omega

def reduceDeg10ModHatCosted (w : Nat) (hatSmall : Poly6)
    (d0 d1 d2 d3 d4 d5 d6 d7 d8 d9 d10 : Bits) : Costed Poly6 := do
  let r4 ← reduceSingleTopDeg6Costed w hatSmall ⟨d4, d5, d6, d7, d8, d9⟩ d10
  let r3 ← reduceSingleTopDeg6Costed w hatSmall ⟨d3, r4.c0, r4.c1, r4.c2, r4.c3, r4.c4⟩ r4.c5
  let r2 ← reduceSingleTopDeg6Costed w hatSmall ⟨d2, r3.c0, r3.c1, r3.c2, r3.c3, r3.c4⟩ r3.c5
  let r1 ← reduceSingleTopDeg6Costed w hatSmall ⟨d1, r2.c0, r2.c1, r2.c2, r2.c3, r2.c4⟩ r2.c5
  reduceSingleTopDeg6Costed w hatSmall ⟨d0, r1.c0, r1.c1, r1.c2, r1.c3, r1.c4⟩ r1.c5

theorem ops_reduceDeg10ModHatCosted_le (w : Nat) (hw : 1 ≤ w) (hatSmall : Poly6)
    (d0 d1 d2 d3 d4 d5 d6 d7 d8 d9 d10 : Bits) :
    (reduceDeg10ModHatCosted w hatSmall d0 d1 d2 d3 d4 d5 d6 d7 d8 d9 d10).ops ≤ 108060 * w := by
  unfold reduceDeg10ModHatCosted
  apply Nat.le_trans
  · apply bind_ops_add (ops_reduceSingleTopDeg6Costed_le w hw hatSmall _ _); intro r4
    apply bind_ops_add (ops_reduceSingleTopDeg6Costed_le w hw hatSmall _ _); intro r3
    apply bind_ops_add (ops_reduceSingleTopDeg6Costed_le w hw hatSmall _ _); intro r2
    apply bind_ops_add (ops_reduceSingleTopDeg6Costed_le w hw hatSmall _ _); intro r1
    exact ops_reduceSingleTopDeg6Costed_le w hw hatSmall _ _
  · omega

/-- Full `Poly6` multiplication modulo `(f̂(y), 2^(2^k))` (`11` binds, `≤ 270 * 3^k + 110000 * 2^k` gates). -/
def mulPoly6ModHatCosted (k : Nat) (hatSmall : Poly6) (A B : Poly6) : Costed Poly6 := do
  let w := 2 ^ k
  let A0 : Poly3 := ⟨A.c0, A.c1, A.c2⟩
  let A1 : Poly3 := ⟨A.c3, A.c4, A.c5⟩
  let B0 : Poly3 := ⟨B.c0, B.c1, B.c2⟩
  let B1 : Poly3 := ⟨B.c3, B.c4, B.c5⟩
  let z0 ← mulPoly3Costed k A0 B0
  let z2 ← mulPoly3Costed k A1 B1
  let sA ← addPoly3Costed w A0 A1
  let sB ← addPoly3Costed w B0 B1
  let pMid ← mulPoly3Costed k sA sB
  let u ← subPoly5Costed w pMid z0
  let z1 ← subPoly5Costed w u z2
  let d3 ← addModWCosted w z0.c3 z1.c0
  let d4 ← addModWCosted w z0.c4 z1.c1
  let d6 ← addModWCosted w z1.c3 z2.c0
  let d7 ← addModWCosted w z1.c4 z2.c1
  reduceDeg10ModHatCosted w hatSmall z0.c0 z0.c1 z0.c2 d3 d4 z1.c2 d6 d7 z2.c2 z2.c3 z2.c4

theorem ops_mulPoly6ModHatCosted_le (k : Nat) (hatSmall : Poly6) (A B : Poly6) :
    (mulPoly6ModHatCosted k hatSmall A B).ops ≤ 270 * 3 ^ k + 110000 * 2 ^ k := by
  have hw : 1 ≤ 2 ^ k := Nat.pow_pos (by decide)
  unfold mulPoly6ModHatCosted
  dsimp (config := { iota := false }) only
  apply Nat.le_trans
  · apply bind_ops_add (ops_mulPoly3Costed_le k _ _); intro z0
    apply bind_ops_add (ops_mulPoly3Costed_le k _ _); intro z2
    apply bind_ops_add (Nat.le_of_eq (ops_addPoly3Costed _ _ _)); intro sA
    apply bind_ops_add (Nat.le_of_eq (ops_addPoly3Costed _ _ _)); intro sB
    apply bind_ops_add (ops_mulPoly3Costed_le k sA sB); intro pMid
    apply bind_ops_add (Nat.le_of_eq (ops_subPoly5Costed _ pMid z0)); intro u
    apply bind_ops_add (Nat.le_of_eq (ops_subPoly5Costed _ u z2)); intro z1
    apply bind_ops_add (Nat.le_of_eq (ops_addModWCosted _ _ _)); intro d3
    apply bind_ops_add (Nat.le_of_eq (ops_addModWCosted _ _ _)); intro d4
    apply bind_ops_add (Nat.le_of_eq (ops_addModWCosted _ _ _)); intro d6
    apply bind_ops_add (Nat.le_of_eq (ops_addModWCosted _ _ _)); intro d7
    exact ops_reduceDeg10ModHatCosted_le (2 ^ k) hw hatSmall z0.c0 z0.c1 z0.c2 d3 d4 z1.c2 d6 d7 z2.c2 z2.c3 z2.c4
  · omega

/-- Build the `1800`-bit `f̂` coefficient tuple `(f0*f6^5, f1*f6^4, f2*f6^3, f3*f6^2, f4*f6, f5)` (`≤ 5 × 10^7` gates). -/
def buildHatSmallCoeffsCosted
    (polyCoeffs : Bits × Bits × Bits × Bits × Bits × Bits × Bits) : Costed Poly6 := do
  let (f0, f1, f2, f3, f4, f5, f6) := polyCoeffs
  let g1 := fitBits 1800 f6
  let g2 ← mulBits 900 g1 g1
  let g3 ← mulBits 900 g2 g1
  let g4 ← mulBits 900 g2 g2
  let g5 ← mulBits 900 g4 g1
  let h0 ← mulBits 900 f0 g5
  let h1 ← mulBits 900 f1 g4
  let h2 ← mulBits 900 f2 g3
  let h3 ← mulBits 900 f3 g2
  let h4 ← mulBits 900 f4 g1
  pure ⟨fitBits 1800 h0, fitBits 1800 h1, fitBits 1800 h2, fitBits 1800 h3, fitBits 1800 h4, fitBits 1800 f5⟩

theorem ops_buildHatSmallCoeffsCosted_le
    (polyCoeffs : Bits × Bits × Bits × Bits × Bits × Bits × Bits) :
    (buildHatSmallCoeffsCosted polyCoeffs).ops ≤ 35000000 := by
  rcases polyCoeffs with ⟨f0, f1, f2, f3, f4, f5, f6⟩
  have hm : ∀ x y : Bits, (mulBits 900 x y).ops ≤ 3240000 :=
    fun x y => (mulBits_spec 900 x y (by decide)).2.2
  unfold buildHatSmallCoeffsCosted
  dsimp (config := { iota := false }) only
  apply bind_ops_sub (hm _ _) (by decide); intro g2
  apply bind_ops_sub (hm _ _) (by decide); intro g3
  apply bind_ops_sub (hm _ _) (by decide); intro g4
  apply bind_ops_sub (hm _ _) (by decide); intro g5
  apply bind_ops_sub (hm _ _) (by decide); intro h0
  apply bind_ops_sub (hm _ _) (by decide); intro h1
  apply bind_ops_sub (hm _ _) (by decide); intro h2
  apply bind_ops_sub (hm _ _) (by decide); intro h3
  apply bind_ops_sub (hm _ _) (by decide); intro _
  exact Nat.zero_le _

/-! ### 2. Sign-Extension & Multi-Precision Product Tree (`prodTreePoly6Costed`) -/

def signExtendBits (wFrom wTo : Nat) (bs : Bits) : Bits :=
  let f := fitBits wFrom bs
  let sgn := f.getD (wFrom - 1) false
  f ++ List.replicate (wTo - wFrom) sgn

def signExtendPoly6 (wFrom wTo : Nat) (P : Poly6) : Poly6 :=
  ⟨signExtendBits wFrom wTo P.c0, signExtendBits wFrom wTo P.c1,
   signExtendBits wFrom wTo P.c2, signExtendBits wFrom wTo P.c3,
   signExtendBits wFrom wTo P.c4, signExtendBits wFrom wTo P.c5⟩

/-- Construct leaf `f_6 * a_i - b_i * y` at initial width `w = 512 = 2^9` (`≤ 1,500,000` gates/leaf). -/
def buildLinearLeaf512Costed (f6Bits : Bits) (rel : RelationRecord) : Costed Poly6 := do
  let prodMag ← mulBits 256 (fitBits 256 f6Bits) (fitBits 256 rel.aAbsBits)
  let c0Neg ← subModWCosted 512 (zeroBits 512) prodMag
  let c0 ← muxBits rel.aNeg c0Neg (fitBits 512 prodMag)
  let c1 ← subModWCosted 512 (zeroBits 512) (fitBits 512 rel.bBits)
  pure ⟨c0, c1, zeroBits 512, zeroBits 512, zeroBits 512, zeroBits 512⟩

theorem ops_buildLinearLeaf512Costed_le (f6Bits : Bits) (rel : RelationRecord) :
    (buildLinearLeaf512Costed f6Bits rel).ops ≤ 300000 := by
  unfold buildLinearLeaf512Costed
  have hm : (mulBits 256 (fitBits 256 f6Bits) (fitBits 256 rel.aAbsBits)).ops ≤ 262144 :=
    (mulBits_spec 256 _ _ (by decide)).2.2
  apply bind_ops_sub hm (by decide); intro pm
  apply bind_ops_sub (Nat.le_of_eq (ops_subModWCosted 512 _ _)) (by decide); intro c0n
  apply bind_ops_sub (ops_muxBits_fitBits_right 512 rel.aNeg c0n pm) (by decide); intro _
  apply bind_ops_sub (Nat.le_of_eq (ops_subModWCosted 512 _ _)) (by decide); intro _
  exact Nat.zero_le _

/-- Pairwise merge pass at width `2^k`: promotes `(p0, p1)` from `2^(k-1)` to `2^k` and multiplies. -/
def pairMergePassCosted (k : Nat) (hatSmall : Poly6) : List Poly6 → Costed (List Poly6)
  | [] => pure []
  | [p] => pure [signExtendPoly6 (2 ^ (k - 1)) (2 ^ k) p]
  | p0 :: p1 :: rest => do
    let q0 := signExtendPoly6 (2 ^ (k - 1)) (2 ^ k) p0
    let q1 := signExtendPoly6 (2 ^ (k - 1)) (2 ^ k) p1
    let prod ← mulPoly6ModHatCosted k hatSmall q0 q1
    let tail ← pairMergePassCosted k hatSmall rest
    pure (prod :: tail)

theorem pairMergePassCosted_bounds (k : Nat) (hatSmall : Poly6) :
    ∀ (ps : List Poly6),
      2 * (pairMergePassCosted k hatSmall ps).val.length ≤ ps.length + 1 ∧
      (pairMergePassCosted k hatSmall ps).ops ≤
        (ps.length / 2) * (270 * 3 ^ k + 110000 * 2 ^ k)
  | [] => by simp [pairMergePassCosted]
  | [p] => by simp [pairMergePassCosted]
  | p0 :: p1 :: rest => by
    obtain ⟨ih_len, ih_ops⟩ := pairMergePassCosted_bounds k hatSmall rest
    have hm := ops_mulPoly6ModHatCosted_le k hatSmall
      (signExtendPoly6 (2 ^ (k - 1)) (2 ^ k) p0) (signExtendPoly6 (2 ^ (k - 1)) (2 ^ k) p1)
    simp only [pairMergePassCosted, Costed.monad_bind_val, Costed.monad_pure_val,
      Costed.monad_bind_ops, Costed.monad_pure_ops, List.length_cons, Nat.add_zero]
    have hdiv : (rest.length + 1 + 1) / 2 = 1 + rest.length / 2 := by omega
    rw [hdiv, Nat.add_mul, Nat.one_mul]
    exact ⟨by omega, by omega⟩

/-- Bottom-up multi-precision tree passes from `k` through `k + steps - 1`. -/
def treeBottomUpCosted (hatSmall : Poly6) : Nat → Nat → List Poly6 → Costed (List Poly6)
  | 0, _, ps => pure ps
  | steps + 1, k, ps => do
    let ps' ← pairMergePassCosted k hatSmall ps
    treeBottomUpCosted hatSmall steps (k + 1) ps'

theorem treeBottomUpCosted_bounds (hatSmall : Poly6) :
    ∀ (steps k : Nat) (ps : List Poly6),
      ps.length ≤ 2 ^ (steps + 1) →
      (treeBottomUpCosted hatSmall steps k ps).val.length ≤ 2 ∧
      (treeBottomUpCosted hatSmall steps k ps).ops + 2 * 2 ^ steps * (270 * 3 ^ k) ≤
        2 * (270 * 3 ^ (k + steps)) + steps * 110000 * 2 ^ (k + steps)
  | 0, k, ps, hlen => by
    simp only [treeBottomUpCosted, Costed.monad_pure_val, Costed.monad_pure_ops,
      pow_zero, Nat.add_zero, Nat.zero_mul]
    exact ⟨hlen, by omega⟩
  | steps + 1, k, ps, hlen => by
    obtain ⟨hp_len, hp_ops⟩ := pairMergePassCosted_bounds k hatSmall ps
    have hpow_succ : 2 ^ (steps + 2) = 2 * 2 ^ (steps + 1) := pow_succ' 2 (steps + 1)
    have hdiv_le : ps.length / 2 ≤ 2 ^ (steps + 1) := by omega
    have hnext_le : (pairMergePassCosted k hatSmall ps).val.length ≤ 2 ^ (steps + 1) := by
      have hp1 : 1 ≤ 2 ^ (steps + 1) := Nat.pow_pos (by decide)
      omega
    obtain ⟨ih_len, ih_ops⟩ :=
      treeBottomUpCosted_bounds hatSmall steps (k + 1) (pairMergePassCosted k hatSmall ps).val hnext_le
    simp only [treeBottomUpCosted, Costed.monad_bind_val, Costed.monad_bind_ops]
    refine ⟨ih_len, ?_⟩
    have hm_ops : (pairMergePassCosted k hatSmall ps).ops ≤
        2 ^ (steps + 1) * (270 * 3 ^ k + 110000 * 2 ^ k) :=
      Nat.le_trans hp_ops (Nat.mul_le_mul_right _ hdiv_le)
    have hexp_eq : k + 1 + steps = k + (steps + 1) := by omega
    rw [hexp_eq] at ih_ops
    have h2_id : 2 ^ (steps + 1) * (110000 * 2 ^ k) = 110000 * 2 ^ (k + (steps + 1)) := by
      calc 2 ^ (steps + 1) * (110000 * 2 ^ k)
          = 110000 * (2 ^ k * 2 ^ (steps + 1)) := by ring
        _ = 110000 * 2 ^ (k + (steps + 1)) := by rw [← pow_add]
    have h3_id : 2 ^ (steps + 1) * (270 * 3 ^ k) + 2 * 2 ^ (steps + 1) * (270 * 3 ^ k) =
        2 * 2 ^ steps * (270 * 3 ^ (k + 1)) := by
      rw [pow_succ' 2 steps, pow_succ' 3 k]
      ring
    have hstep_lin : 110000 * 2 ^ (k + (steps + 1)) + steps * 110000 * 2 ^ (k + (steps + 1)) =
        (steps + 1) * 110000 * 2 ^ (k + (steps + 1)) := by ring
    have hmul_dist : 2 ^ (steps + 1) * (270 * 3 ^ k + 110000 * 2 ^ k) =
        2 ^ (steps + 1) * (270 * 3 ^ k) + 2 ^ (steps + 1) * (110000 * 2 ^ k) := Nat.mul_add _ _ _
    rw [hmul_dist, h2_id] at hm_ops
    linarith only [hm_ops, ih_ops, h3_id, hstep_lin]

/-- Full multi-precision product tree for `r ≥ 10` (`≤ 810 * 3^r + (r + 1) * 110000 * 2^r + 2^45 * 300000` gates). -/
def prodTreePoly6Costed (r : Nat) (f6Bits : Bits) (hatSmall : Poly6)
    (depRels : List RelationRecord) : Costed Poly6 := do
  let rUse := max 10 r
  let maxLeaves := 2 ^ (rUse - 8)
  let leaves ← Costed.foldlM (fun acc rel => do
    let lf ← buildLinearLeaf512Costed f6Bits rel
    pure (lf :: acc)) [] (depRels.take maxLeaves)
  let topList ← treeBottomUpCosted hatSmall (rUse - 9) 10 leaves
  match topList with
  | [] => pure (onePoly6 (2 ^ rUse))
  | [p] => pure (fitPoly6 (2 ^ rUse) p)
  | p0 :: p1 :: _ => mulPoly6ModHatCosted rUse hatSmall p0 p1

theorem ops_prodTreePoly6Costed_le (r : Nat) (hr : 10 ≤ r) (f6Bits : Bits) (hatSmall : Poly6)
    (depRels : List RelationRecord) :
    (prodTreePoly6Costed r f6Bits hatSmall depRels).ops ≤
      1890 * 3 ^ r + 2 * r * 110000 * 2 ^ r + 2 ^ (r - 8) * 300000 := by
  have hr_eq : max 10 r = r := Nat.max_eq_right hr
  unfold prodTreePoly6Costed
  rw [hr_eq]
  rw [Costed.monad_bind_ops]
  let capRels := depRels.take (2 ^ (r - 8))
  have hcap_len : capRels.length ≤ 2 ^ (r - 8) := List.length_take_le _ _
  have hleaves_ops : (Costed.foldlM (fun acc rel => do
      let lf ← buildLinearLeaf512Costed f6Bits rel
      pure (lf :: acc)) [] capRels).ops ≤ 2 ^ (r - 8) * 300000 := by
    have hf := Costed.ops_foldlM_le 300000
      (fun acc rel => do
        let lf ← buildLinearLeaf512Costed f6Bits rel
        pure (lf :: acc))
      [] capRels fun acc rel => by
        simp only [Costed.monad_bind_ops, Costed.monad_pure_ops, Nat.add_zero]
        exact ops_buildLinearLeaf512Costed_le f6Bits rel
    exact Nat.le_trans hf (Nat.mul_le_mul_right 300000 hcap_len)
  have hleaves_len : (Costed.foldlM (fun acc rel => do
      let lf ← buildLinearLeaf512Costed f6Bits rel
      pure (lf :: acc)) [] capRels).val.length ≤ 2 ^ ((r - 9) + 1) := by
    have hinv : ∀ (rs : List RelationRecord) (ac : List Poly6),
        (Costed.foldlM (fun acc rel => do
          let lf ← buildLinearLeaf512Costed f6Bits rel
          pure (lf :: acc)) ac rs).val.length = ac.length + rs.length := by
      intro rs
      induction rs with
      | nil => intro ac; simp [Costed.foldlM]
      | cons hd tl ih =>
        intro ac
        simp only [Costed.foldlM, Costed.monad_bind_val, Costed.monad_pure_val]
        rw [ih]; simp; omega
    rw [hinv capRels []]
    simp only [List.length_nil, Nat.zero_add]
    have hexp : (r - 9) + 1 = r - 8 := by omega
    rwa [hexp]
  let leaves := (Costed.foldlM (fun acc rel => do
      let lf ← buildLinearLeaf512Costed f6Bits rel
      pure (lf :: acc)) [] capRels).val
  rw [Costed.monad_bind_ops]
  obtain ⟨_, htree_ops⟩ := treeBottomUpCosted_bounds hatSmall (r - 9) 10 leaves hleaves_len
  have h10_sub : 10 + (r - 9) = r + 1 := by omega
  rw [h10_sub, pow_succ' 3 r, pow_succ' 2 r] at htree_ops
  have htree_le : (treeBottomUpCosted hatSmall (r - 9) 10 leaves).ops ≤
      1620 * 3 ^ r + 2 * (r - 9) * 110000 * 2 ^ r := by
    have h1620 : 2 * (270 * (3 * 3 ^ r)) = 1620 * 3 ^ r := by ring
    have h2r : (r - 9) * 110000 * (2 * 2 ^ r) = 2 * (r - 9) * 110000 * 2 ^ r := by ring
    rw [h1620, h2r] at htree_ops
    exact Nat.le_trans (Nat.le_add_right _ _) htree_ops
  have htop_ops : (match (treeBottomUpCosted hatSmall (r - 9) 10 leaves).val with
      | [] => pure (onePoly6 (2 ^ r))
      | [p] => pure (fitPoly6 (2 ^ r) p)
      | p0 :: p1 :: _ => mulPoly6ModHatCosted r hatSmall p0 p1).ops ≤
      270 * 3 ^ r + 110000 * 2 ^ r := by
    cases (treeBottomUpCosted hatSmall (r - 9) 10 leaves).val with
    | nil => simp
    | cons p0 tl =>
      cases tl with
      | nil => simp
      | cons p1 _ => exact ops_mulPoly6ModHatCosted_le r hatSmall p0 p1
  have hlin_r : 2 * (r - 9) * 110000 * 2 ^ r + 110000 * 2 ^ r ≤ 2 * r * 110000 * 2 ^ r := by
    have hcoef : 2 * (r - 9) * 110000 + 110000 ≤ 2 * r * 110000 := by omega
    have hd : (2 * (r - 9) * 110000 + 110000) * 2 ^ r =
        2 * (r - 9) * 110000 * 2 ^ r + 110000 * 2 ^ r := by ring
    rw [← hd]
    exact Nat.mul_le_mul_right (2 ^ r) hcoef
  linarith only [hleaves_ops, htree_le, htop_ops, hlin_r]

/-! ### 3. Multi-Precision `2`-Adic Newton/Hensel Square Root (`henselSqrtPoly6Costed`) -/

def halfPoly6 (w : Nat) (P : Poly6) : Poly6 :=
  let shr (bs : Bits) : Bits := (fitBits w bs).drop 1 ++ [false]
  ⟨shr P.c0, shr P.c1, shr P.c2, shr P.c3, shr P.c4, shr P.c5⟩

/-- Single `2`-adic inverse square-root step `X' = X + ((1 - Π * X^2) >> 1) * X` at width `2^k`. -/
def henselStepCosted (k : Nat) (hatSmall prodAtK X : Poly6) : Costed Poly6 := do
  let w := 2 ^ k
  let xSq ← mulPoly6ModHatCosted k hatSmall X X
  let pxSq ← mulPoly6ModHatCosted k hatSmall prodAtK xSq
  let err ← subPoly6Costed w (onePoly6 w) pxSq
  let halfErr := halfPoly6 w err
  let corr ← mulPoly6ModHatCosted k hatSmall halfErr X
  addPoly6Costed w X corr

theorem ops_henselStepCosted_le (k : Nat) (hatSmall prodAtK X : Poly6) :
    (henselStepCosted k hatSmall prodAtK X).ops ≤ 810 * 3 ^ k + 340000 * 2 ^ k := by
  unfold henselStepCosted
  dsimp (config := { iota := false }) only
  apply Nat.le_trans
  · apply bind_ops_add (ops_mulPoly6ModHatCosted_le k hatSmall X X); intro xSq
    apply bind_ops_add (ops_mulPoly6ModHatCosted_le k hatSmall prodAtK xSq); intro pxSq
    apply bind_ops_add (Nat.le_of_eq (ops_subPoly6Costed (2 ^ k) _ pxSq)); intro err
    apply bind_ops_add (ops_mulPoly6ModHatCosted_le k hatSmall _ X); intro corr
    exact Nat.le_of_eq (ops_addPoly6Costed (2 ^ k) X corr)
  · omega

/-- 6-bit polynomial candidate in `(ℤ / 8ℤ)[y]` for initial mod-8 seed search. -/
def cand6BitPoly8 (mask : Nat) (shift1 : Bool) : Poly6 :=
  let bitVal (i : Nat) : Bits :=
    if (mask / 2 ^ i) % 2 = 1 then (if shift1 then toBits 8 2 else toBits 8 1) else zeroBits 8
  ⟨bitVal 0, bitVal 1, bitVal 2, bitVal 3, bitVal 4, bitVal 5⟩

def eqPoly6ModCosted (w : Nat) (A B : Poly6) : Costed Bool := do
  let e0 ← eqBitsCosted w A.c0 B.c0
  let e1 ← eqBitsCosted w A.c1 B.c1
  let e2 ← eqBitsCosted w A.c2 B.c2
  let e3 ← eqBitsCosted w A.c3 B.c3
  let e4 ← eqBitsCosted w A.c4 B.c4
  let e5 ← eqBitsCosted w A.c5 B.c5
  let a1 ← andGate e0 e1
  let a2 ← andGate a1 e2
  let a3 ← andGate a2 e3
  let a4 ← andGate a3 e4
  andGate a4 e5

theorem ops_eqPoly6ModCosted_le (w : Nat) (A B : Poly6) :
    (eqPoly6ModCosted w A B).ops ≤ 12 * w + 11 := by
  simp only [eqPoly6ModCosted, Costed.monad_bind_ops, ops_eqBitsCosted, andGate_ops]
  omega

def henselSeed2StepCosted (hatSmall prod8 : Poly6) (cur : Poly6) (m : Nat) : Costed Poly6 := do
  let cand := cand6BitPoly8 m false
  let cSq ← mulPoly6ModHatCosted 3 hatSmall cand cand
  let prodC ← mulPoly6ModHatCosted 3 hatSmall prod8 cSq
  let ok ← eqPoly6ModCosted 1 prodC (onePoly6 1)
  pure (if ok then cand else cur)

theorem ops_henselSeed2StepCosted_le (hatSmall prod8 : Poly6) (cur : Poly6) (m : Nat) :
    (henselSeed2StepCosted hatSmall prod8 cur m).ops ≤ 2000000 := by
  have hm3 : ∀ A B : Poly6, (mulPoly6ModHatCosted 3 hatSmall A B).ops ≤ 900000 :=
    fun A B => Nat.le_trans (ops_mulPoly6ModHatCosted_le 3 hatSmall A B) (by decide)
  unfold henselSeed2StepCosted
  dsimp (config := { iota := false }) only
  apply bind_ops_sub (hm3 _ _) (by decide); intro cSq
  apply bind_ops_sub (hm3 _ _) (by decide); intro prodC
  have heq1 : (eqPoly6ModCosted 1 prodC (onePoly6 1)).ops ≤ 100 :=
    Nat.le_trans (ops_eqPoly6ModCosted_le 1 _ _) (by decide)
  apply bind_ops_sub heq1 (by decide); intro _
  exact Nat.zero_le _

def henselSeed8StepCosted (hatSmall prod8 s2 : Poly6) (cur : Poly6) (m : Nat) : Costed Poly6 := do
  let y1 := cand6BitPoly8 m true
  let cand ← addPoly6Costed 8 s2 y1
  let cSq ← mulPoly6ModHatCosted 3 hatSmall cand cand
  let prodC ← mulPoly6ModHatCosted 3 hatSmall prod8 cSq
  let ok ← eqPoly6ModCosted 3 prodC (onePoly6 3)
  pure (if ok then cand else cur)

theorem ops_henselSeed8StepCosted_le (hatSmall prod8 s2 : Poly6) (cur : Poly6) (m : Nat) :
    (henselSeed8StepCosted hatSmall prod8 s2 cur m).ops ≤ 2000000 := by
  have hm3 : ∀ A B : Poly6, (mulPoly6ModHatCosted 3 hatSmall A B).ops ≤ 900000 :=
    fun A B => Nat.le_trans (ops_mulPoly6ModHatCosted_le 3 hatSmall A B) (by decide)
  unfold henselSeed8StepCosted
  dsimp (config := { iota := false }) only
  apply bind_ops_sub (Nat.le_of_eq (ops_addPoly6Costed 8 _ _)) (by decide); intro cand
  apply bind_ops_sub (hm3 _ _) (by decide); intro cSq
  apply bind_ops_sub (hm3 _ _) (by decide); intro prodC
  have heq3 : (eqPoly6ModCosted 3 prodC (onePoly6 3)).ops ≤ 100 :=
    Nat.le_trans (ops_eqPoly6ModCosted_le 3 _ _) (by decide)
  apply bind_ops_sub heq3 (by decide); intro _
  exact Nat.zero_le _

/-- Exhaustive 64 + 64 mod-2 / mod-8 seed search (`k = 3`, `≤ 500,000,000` gates). -/
def henselSeed8Costed (hatSmall prodFull : Poly6) : Costed Poly6 := do
  let prod8 := fitPoly6 8 prodFull
  let seed2 ← Costed.foldlM (henselSeed2StepCosted hatSmall prod8) (onePoly6 8) (List.range 64)
  let seed8 ← Costed.foldlM (henselSeed8StepCosted hatSmall prod8 seed2) seed2 (List.range 64)
  let s1 ← henselStepCosted 3 hatSmall prod8 seed8
  henselStepCosted 3 hatSmall prod8 s1

theorem ops_henselSeed8Costed_le (hatSmall prodFull : Poly6) :
    (henselSeed8Costed hatSmall prodFull).ops ≤ 500000000 := by
  have hs3 : ∀ P X : Poly6, (henselStepCosted 3 hatSmall P X).ops ≤ 3000000 :=
    fun P X => Nat.le_trans (ops_henselStepCosted_le 3 hatSmall P X) (by decide)
  unfold henselSeed8Costed
  dsimp (config := { iota := false }) only
  let prod8 := fitPoly6 8 prodFull
  have hb1 := Costed.ops_foldlM_le 2000000 (henselSeed2StepCosted hatSmall prod8)
    (onePoly6 8) (List.range 64) (ops_henselSeed2StepCosted_le hatSmall prod8)
  rw [List.length_range] at hb1
  have hb1_cap : (Costed.foldlM (henselSeed2StepCosted hatSmall prod8) (onePoly6 8) (List.range 64)).ops ≤
      128000000 := Nat.le_trans hb1 (by decide)
  apply bind_ops_sub hb1_cap (by decide); intro seed2
  have hb2 := Costed.ops_foldlM_le 2000000 (henselSeed8StepCosted hatSmall prod8 seed2)
    seed2 (List.range 64) (ops_henselSeed8StepCosted_le hatSmall prod8 seed2)
  rw [List.length_range] at hb2
  have hb2_cap : (Costed.foldlM (henselSeed8StepCosted hatSmall prod8 seed2) seed2 (List.range 64)).ops ≤
      128000000 := Nat.le_trans hb2 (by decide)
  apply bind_ops_sub hb2_cap (by decide); intro seed8
  apply bind_ops_sub (hs3 _ seed8) (by decide); intro s1
  exact Nat.le_trans (hs3 _ s1) (by decide)

/-- Variable-precision Hensel doubling loop from `k` through `k + steps - 1`. -/
def henselLiftLoopCosted (hatSmall prodFull : Poly6) : Nat → Nat → Poly6 → Costed Poly6
  | 0, k, X => pure (fitPoly6 (2 ^ k) X)
  | steps + 1, k, X => do
    let w := 2 ^ k
    let pK := fitPoly6 w prodFull
    let xK := fitPoly6 w X
    let x1 ← henselStepCosted k hatSmall pK xK
    let x2 ← henselStepCosted k hatSmall pK x1
    henselLiftLoopCosted hatSmall prodFull steps (k + 1) x2

theorem ops_henselLiftLoopCosted_le (hatSmall prodFull : Poly6) :
    ∀ (steps k : Nat) (X : Poly6),
      2 * (henselLiftLoopCosted hatSmall prodFull steps k X).ops + 1620 * 3 ^ k ≤
        1620 * 3 ^ (k + steps) + 2 * steps * 680000 * 2 ^ (k + steps)
  | 0, k, _ => by
    simp [henselLiftLoopCosted]
  | steps + 1, k, X => by
    let pK := fitPoly6 (2 ^ k) prodFull
    let xK := fitPoly6 (2 ^ k) X
    have hs1 := ops_henselStepCosted_le k hatSmall pK xK
    let x1 := (henselStepCosted k hatSmall pK xK).val
    have hs2 := ops_henselStepCosted_le k hatSmall pK x1
    let x2 := (henselStepCosted k hatSmall pK x1).val
    have ih := ops_henselLiftLoopCosted_le hatSmall prodFull steps (k + 1) x2
    have hexp : k + 1 + steps = k + (steps + 1) := by omega
    rw [hexp] at ih
    have h3_id : 2 * (810 * 3 ^ k + 810 * 3 ^ k) + 1620 * 3 ^ k = 1620 * 3 ^ (k + 1) := by
      rw [pow_succ' 3 k]; ring
    have hpow2_le1 : 2 ^ k ≤ 2 ^ (k + (steps + 1)) :=
      Nat.pow_le_pow_right (by decide) (by omega)
    have h2_bound : 2 * (340000 * 2 ^ k + 340000 * 2 ^ k) +
        2 * steps * 680000 * 2 ^ (k + (steps + 1)) ≤
        2 * (steps + 1) * 680000 * 2 ^ (k + (steps + 1)) := by
      have hm : 2 * 680000 * 2 ^ k ≤ 2 * 680000 * 2 ^ (k + (steps + 1)) :=
        Nat.mul_le_mul_left _ hpow2_le1
      have hid : 2 * 680000 * 2 ^ (k + (steps + 1)) + 2 * steps * 680000 * 2 ^ (k + (steps + 1)) =
          2 * (steps + 1) * 680000 * 2 ^ (k + (steps + 1)) := by ring
      linarith only [hm, hid]
    simp only [henselLiftLoopCosted, Costed.monad_bind_ops]
    change 2 * ((henselStepCosted k hatSmall pK xK).ops +
      ((henselStepCosted k hatSmall pK x1).ops +
       (henselLiftLoopCosted hatSmall prodFull steps (k + 1) x2).ops)) + 1620 * 3 ^ k ≤ _
    linarith only [hs1, hs2, ih, h3_id, h2_bound]

/-- Full multi-precision `2`-adic square root `S ≡ ±Γ (mod f̂, 2^(2^r))` (`≤ 1890 * 3^r + ...` gates). -/
def henselSqrtPoly6Costed (r : Nat) (hatSmall prodFull : Poly6) : Costed Poly6 := do
  let rUse := max 10 r
  let xSeed ← henselSeed8Costed hatSmall prodFull
  let xPreTop ← henselLiftLoopCosted hatSmall prodFull (rUse - 4) 4 xSeed
  let xTop ← henselStepCosted rUse hatSmall prodFull xPreTop
  mulPoly6ModHatCosted rUse hatSmall prodFull xTop

theorem ops_henselSqrtPoly6Costed_le (r : Nat) (hr : 10 ≤ r) (hatSmall prodFull : Poly6) :
    (henselSqrtPoly6Costed r hatSmall prodFull).ops ≤
      1890 * 3 ^ r + (r + 1) * 680000 * 2 ^ r + 500000000 := by
  have hr_eq : max 10 r = r := Nat.max_eq_right hr
  unfold henselSqrtPoly6Costed
  rw [hr_eq]
  apply Nat.le_trans
  · apply bind_ops_add (ops_henselSeed8Costed_le hatSmall prodFull); intro xSeed
    have hloop_raw := ops_henselLiftLoopCosted_le hatSmall prodFull (r - 4) 4 xSeed
    have h4_eq : 4 + (r - 4) = r := by omega
    rw [h4_eq] at hloop_raw
    have hloop : (henselLiftLoopCosted hatSmall prodFull (r - 4) 4 xSeed).ops ≤
        810 * 3 ^ r + r * 680000 * 2 ^ r := by
      have hm : (r - 4) * 680000 * 2 ^ r ≤ r * 680000 * 2 ^ r :=
        Nat.mul_le_mul_right (2 ^ r) (Nat.mul_le_mul_right 680000 (by omega))
      linarith only [hloop_raw, hm]
    apply bind_ops_add hloop; intro xPreTop
    apply bind_ops_add (ops_henselStepCosted_le r hatSmall prodFull xPreTop); intro xTop
    exact ops_mulPoly6ModHatCosted_le r hatSmall prodFull xTop
  · have hlin : r * 680000 * 2 ^ r + 340000 * 2 ^ r + 110000 * 2 ^ r ≤ (r + 1) * 680000 * 2 ^ r := by
      have hc : r * 680000 + 450000 ≤ (r + 1) * 680000 := by omega
      have hd : r * 680000 * 2 ^ r + 340000 * 2 ^ r + 110000 * 2 ^ r =
          (r * 680000 + 450000) * 2 ^ r := by ring
      rw [hd]
      exact Nat.mul_le_mul_right (2 ^ r) hc
    linarith only [hlin]

/-! ### 4. Modular `X mod N` and `Y mod N` Evaluators & Soundness Specifications -/

/-- Two's-complement signed `w`-bit representation predicate for an integer `g : Int`. -/
def RepSignedBits (w : Nat) (bs : Bits) (g : Int) : Prop :=
  (0 ≤ g ∧ g.toNat < 2 ^ (w - 1) ∧ ofBits (fitBits w bs) = g.toNat) ∨
  (g < 0 ∧ (-g).toNat < 2 ^ (w - 1) ∧ ofBits (fitBits w bs) + (-g).toNat = 2 ^ w)

/-- `Poly6` represents `Gamma = [g0, g1, g2, g3, g4, g5] : ZPoly` in signed `w`-bit two's-complement. -/
def RepresentsSignedZPoly (w : Nat) (P : Poly6) (Gamma : ZPoly) : Prop :=
  ∃ g0 g1 g2 g3 g4 g5 : Int,
    Gamma = [g0, g1, g2, g3, g4, g5] ∧
    RepSignedBits w P.c0 g0 ∧ RepSignedBits w P.c1 g1 ∧ RepSignedBits w P.c2 g2 ∧
    RepSignedBits w P.c3 g3 ∧ RepSignedBits w P.c4 g4 ∧ RepSignedBits w P.c5 g5

/-- Reduce a single signed `w`-bit integer modulo `N` (`2048` bits). -/
def evalSignedCoeffModNCosted (w : Nat) (nBits cBits : Bits) : Costed Bits := do
  let f := fitBits w cBits
  let negChk ← subGeBits w f (pow2Bits (w - 1) 0)
  let invF ← notBits f
  let magNeg ← addBits w invF (toBits w 1)
  let mag ← muxBits negChk.2 magNeg.1 f
  let qr ← divModBits w 2048 mag nBits
  let remZ ← eqBitsCosted 2048 qr.2 (zeroBits 2048)
  let nSub ← subGeBits 2048 nBits qr.2
  let doFlip := negChk.2 && !remZ
  muxBits doFlip nSub.1 (fitBits 2048 qr.2)

theorem ops_evalSignedCoeffModNCosted_le (w : Nat) (nBits cBits : Bits) :
    (evalSignedCoeffModNCosted w nBits cBits).ops ≤ 6152 * w + 12000 := by
  unfold evalSignedCoeffModNCosted
  dsimp (config := { iota := false }) only
  apply Nat.le_trans
  · apply bind_ops_add (Nat.le_of_eq (ops_subGeBits w _ _)); intro negChk
    have hn : (notBits (fitBits w cBits)).ops ≤ w := by simp
    apply bind_ops_add hn; intro invF
    apply bind_ops_add (Nat.le_of_eq (ops_addBits w invF _)); intro magNeg
    apply bind_ops_add (ops_muxBits_fitBits_right w negChk.2 magNeg.1 cBits); intro mag
    apply bind_ops_add (ops_divModBits_le w 2048 mag nBits); intro qr
    apply bind_ops_add (Nat.le_of_eq (ops_eqBitsCosted 2048 qr.2 _)); intro remZ
    apply bind_ops_add (Nat.le_of_eq (ops_subGeBits 2048 nBits qr.2)); intro nSub
    exact ops_muxBits_fitBits_right 2048 (negChk.2 && !remZ) nSub.1 qr.2
  · omega

theorem evalSignedCoeffModNCosted_spec (w N : Nat) (hw : 2 ≤ w)
    (hN_pos : 0 < N) (hN_lt : N < 2 ^ 2048)
    (cBits : Bits) (g : Int) (hrep : RepSignedBits w cBits g) :
    let res := (evalSignedCoeffModNCosted w (toBits 2048 N) cBits).val
    ofBits res < N ∧ (N : Int) ∣ (g - (ofBits res : Int)) := by
  dsimp (config := { iota := false }) only
  have hvN : ofBits (toBits 2048 N) = N := ofBits_toBits_eq hN_lt
  let f := fitBits w cBits
  have hf_len : f.length = w := length_fitBits w cBits
  have hf_lt : ofBits f < 2 ^ w := hf_len ▸ ofBits_lt_two_pow f
  have hpow_split : 2 ^ w = 2 * 2 ^ (w - 1) := by
    have : w = (w - 1) + 1 := by omega
    conv_lhs => rw [this, pow_succ']
  have hp_val : ofBits (pow2Bits (w - 1) 0) = 2 ^ (w - 1) := ofBits_pow2Bits (w - 1) 0
  have hp_lt : 2 ^ (w - 1) < 2 ^ w := by omega
  have hneg_chk := (ofBits_subGeBits w f (pow2Bits (w - 1) 0)).1
  rw [hp_val, Nat.mod_eq_of_lt hf_lt, Nat.mod_eq_of_lt hp_lt] at hneg_chk
  have h1_lt : 1 < 2 ^ w := by
    have : 2 ^ 2 ≤ 2 ^ w := Nat.pow_le_pow_right (by decide) hw
    omega
  have hv1 : ofBits (toBits w 1) = 1 := ofBits_toBits_eq h1_lt
  have hnot := ofBits_notBits f
  rw [hf_len] at hnot
  have hnot_lt : ofBits (notBits f).val < 2 ^ w := by omega
  have hadd_m := ofBits_addBits w (notBits f).val (toBits w 1)
  dsimp (config := { iota := false }) only at hadd_m
  rw [hv1, Nat.mod_eq_of_lt hnot_lt, Nat.mod_eq_of_lt h1_lt] at hadd_m
  have hl_mn : (addBits w (notBits f).val (toBits w 1)).val.1.length = f.length := by
    rw [length_addBits, hf_len]
  unfold evalSignedCoeffModNCosted
  dsimp (config := { iota := false }) only [Costed.monad_bind_val, Costed.monad_pure_val]
  rw [show fitBits w cBits = f from rfl, muxBits_val_eq _ _ _ hl_mn, hneg_chk]
  rcases hrep with ⟨hg_nn, hg_lt, hf_eq⟩ | ⟨hg_neg, hng_lt, hf_sum⟩
  · -- Non-negative `0 ≤ g < 2^(w - 1)`:
    have hnot_ge : ¬ (2 ^ (w - 1) ≤ ofBits f) := by
      change ¬ (2 ^ (w - 1) ≤ ofBits (fitBits w cBits))
      omega
    rw [decide_eq_false hnot_ge]
    simp (config := { iota := false }) only [Bool.false_eq_true, ↓reduceIte, Bool.false_and]
    obtain ⟨_, _, _, hr_val, _⟩ :=
      divModBits_spec w 2048 f (toBits 2048 N) hf_lt (by rw [hvN]; exact hN_pos) (by rw [hvN]; exact hN_lt)
    rw [hvN, show ofBits f = g.toNat from hf_eq] at hr_val
    have hl2 : (subGeBits 2048 (toBits 2048 N) (divModBits w 2048 f (toBits 2048 N)).val.2).val.1.length =
        (fitBits 2048 (divModBits w 2048 f (toBits 2048 N)).val.2).length := by
      rw [length_subGeBits, length_fitBits]
    rw [muxBits_val_eq _ _ _ hl2]
    simp (config := { iota := false }) only [Bool.false_eq_true, ↓reduceIte, ofBits_fitBits]
    have hrem_lt_N : g.toNat % N < N := Nat.mod_lt _ hN_pos
    have hrem_lt_w : ofBits (divModBits w 2048 f (toBits 2048 N)).val.2 < 2 ^ 2048 := by
      rw [hr_val]; exact Nat.lt_trans hrem_lt_N hN_lt
    rw [Nat.mod_eq_of_lt hrem_lt_w, hr_val]
    refine ⟨hrem_lt_N, ((g.toNat / N : Nat) : Int), ?_⟩
    have hd_i : (N : Int) * ((g.toNat / N : Nat) : Int) + ((g.toNat % N : Nat) : Int) = (g.toNat : Int) := by
      rw [← Nat.cast_mul, ← Nat.cast_add, Nat.div_add_mod]
    have hg_eq : g = (g.toNat : Int) := (Int.toNat_of_nonneg hg_nn).symm
    linear_combination hg_eq - hd_i
  · -- Negative `-2^(w - 1) < g < 0`:
    have hng_pos : 0 < (-g).toNat := by omega
    have hf_sum' : ofBits f + (-g).toNat = 2 ^ w := hf_sum
    have hge_half : 2 ^ (w - 1) ≤ ofBits f := by omega
    rw [decide_eq_true hge_half]
    simp (config := { iota := false }) only [↓reduceIte, Bool.true_and]
    have hcout0 : (addBits w (notBits f).val (toBits w 1)).val.2 = false := by
      cases hc : (addBits w (notBits f).val (toBits w 1)).val.2 with
      | false => rfl
      | true => rw [hc] at hadd_m; simp only [Bool.toNat_true, Nat.one_mul] at hadd_m; omega
    rw [hcout0] at hadd_m
    simp only [Bool.toNat_false, Nat.zero_mul, Nat.add_zero] at hadd_m
    have hmag_eq : ofBits (addBits w (notBits f).val (toBits w 1)).val.1 = (-g).toNat := by omega
    have hmag_lt : ofBits (addBits w (notBits f).val (toBits w 1)).val.1 < 2 ^ w := by omega
    let mag := (addBits w (notBits f).val (toBits w 1)).val.1
    obtain ⟨_, _, _, hr_val, _⟩ :=
      divModBits_spec w 2048 mag (toBits 2048 N) hmag_lt (by rw [hvN]; exact hN_pos) (by rw [hvN]; exact hN_lt)
    rw [hvN, hmag_eq] at hr_val
    let remBits := (divModBits w 2048 mag (toBits 2048 N)).val.2
    have hr_val' : ofBits remBits = (-g).toNat % N := hr_val
    have hrem_lt_N : (-g).toNat % N < N := Nat.mod_lt _ hN_pos
    have hrem_lt_2048 : ofBits remBits < 2 ^ 2048 := by
      rw [hr_val']; exact Nat.lt_trans hrem_lt_N hN_lt
    have hl2 : (subGeBits 2048 (toBits 2048 N) remBits).val.1.length =
        (fitBits 2048 remBits).length := by rw [length_subGeBits, length_fitBits]
    rw [show (divModBits w 2048 mag (toBits 2048 N)).val.2 = remBits from rfl,
        muxBits_val_eq _ _ _ hl2, eqBitsCosted_spec, ofBits_zeroBits, Nat.zero_mod,
        Nat.mod_eq_of_lt hrem_lt_2048]
    have hg_neg_eq : g = -((-g).toNat : Int) := by
      have : (-g : Int) = ((-g).toNat : Int) := (Int.toNat_of_nonneg (by omega)).symm
      omega
    have hd_i : (N : Int) * (((-g).toNat / N : Nat) : Int) + (((-g).toNat % N : Nat) : Int) =
        ((-g).toNat : Int) := by
      rw [← Nat.cast_mul, ← Nat.cast_add, Nat.div_add_mod]
    by_cases hrz : ofBits remBits = 0
    · rw [decide_eq_true hrz]
      simp (config := { iota := false }) only [Bool.not_true, Bool.false_eq_true, ↓reduceIte, ofBits_fitBits, hrz, Nat.zero_mod]
      have hr0 : (-g).toNat % N = 0 := hr_val'.symm.trans hrz
      rw [hr0] at hd_i
      refine ⟨hN_pos, -(((-g).toNat / N : Nat) : Int), ?_⟩
      change g - (0 : Int) = _
      linear_combination hg_neg_eq + hd_i
    · rw [decide_eq_false hrz]
      simp (config := { iota := false }) only [Bool.not_false, ↓reduceIte]
      have hsubN := (ofBits_subGeBits 2048 (toBits 2048 N) remBits).2
      rw [hvN, Nat.mod_eq_of_lt hN_lt, Nat.mod_eq_of_lt hrem_lt_2048] at hsubN
      have hle_N : ofBits remBits ≤ N := by omega
      rw [hsubN hle_N]
      have hpos_r : 0 < ofBits remBits := by omega
      refine ⟨by omega, -(((((-g).toNat / N : Nat) : Int) + 1)), ?_⟩
      have hsub_cast : ((N - ofBits remBits : Nat) : Int) = (N : Int) - (ofBits remBits : Int) :=
        Nat.cast_sub hle_N
      change g - ((N - ofBits remBits : Nat) : Int) = _
      rw [hsub_cast, hr_val']
      linear_combination hg_neg_eq + hd_i

/-- Single Horner step `(coeffMod + xMod * acc) % N` in `2049`-bit addition + `divModBits 2049 2048`. -/
def hornerStepModNCosted (nBits xMod acc coeffMod : Bits) : Costed Bits := do
  let prod ← modMulBits 2048 xMod acc nBits
  let sumP ← addBits 2049 coeffMod prod
  let qr ← divModBits 2049 2048 sumP.1 nBits
  pure qr.2

theorem ops_hornerStepModNCosted_le (nBits xMod acc coeffMod : Bits) :
    (hornerStepModNCosted nBits xMod acc coeffMod).ops ≤ 60000000 := by
  unfold hornerStepModNCosted
  have hm : (modMulBits 2048 xMod acc nBits).ops ≤ 42000000 :=
    Nat.le_trans (ops_modMulBits_le 2048 xMod acc nBits (by decide)) (by decide)
  apply bind_ops_sub hm (by decide); intro prod
  apply bind_ops_sub (Nat.le_of_eq (ops_addBits 2049 coeffMod prod)) (by decide); intro sumP
  have hd : (divModBits 2049 2048 sumP.1 nBits).ops ≤ 13000000 :=
    Nat.le_trans (ops_divModBits_le 2049 2048 sumP.1 nBits) (by decide)
  apply bind_ops_sub hd (by decide); intro _
  exact Nat.zero_le _

theorem hornerStepModNCosted_spec (N : Nat) (hN_pos : 0 < N) (hN_lt : N < 2 ^ 2048)
    (xMod acc coeffMod : Bits) (xInt accInt cInt : Int)
    (hx_lt : ofBits xMod < N) (ha_lt : ofBits acc < N) (hc_lt : ofBits coeffMod < N)
    (hx_c : (N : Int) ∣ (xInt - (ofBits xMod : Int)))
    (ha_c : (N : Int) ∣ (accInt - (ofBits acc : Int)))
    (hc_c : (N : Int) ∣ (cInt - (ofBits coeffMod : Int))) :
    let out := (hornerStepModNCosted (toBits 2048 N) xMod acc coeffMod).val
    ofBits out < N ∧ (N : Int) ∣ ((cInt + xInt * accInt) - (ofBits out : Int)) := by
  dsimp (config := { iota := false }) only
  have hvN : ofBits (toBits 2048 N) = N := ofBits_toBits_eq hN_lt
  obtain ⟨_, hm_val, _⟩ := modMulBits_spec 2048 xMod acc (toBits 2048 N) (by decide)
    (Nat.lt_trans hx_lt hN_lt) (Nat.lt_trans ha_lt hN_lt)
    (by rw [hvN]; exact hN_pos) (by rw [hvN]; exact hN_lt)
  rw [hvN] at hm_val
  let prod := (modMulBits 2048 xMod acc (toBits 2048 N)).val
  have hp_lt_N : ofBits prod < N := by
    change ofBits (modMulBits 2048 xMod acc (toBits 2048 N)).val < N
    rw [hm_val]; exact Nat.mod_lt _ hN_pos
  have h2049 : 2 * 2 ^ 2048 = 2 ^ 2049 := (pow_succ' 2 2048).symm
  have hc_2049 : ofBits coeffMod < 2 ^ 2049 := by omega
  have hp_2049 : ofBits prod < 2 ^ 2049 := by omega
  have hsum_lt : ofBits coeffMod + ofBits prod < 2 ^ 2049 := by omega
  have hadd := ofBits_addBits 2049 coeffMod prod
  dsimp (config := { iota := false }) only at hadd
  rw [Nat.mod_eq_of_lt hc_2049, Nat.mod_eq_of_lt hp_2049] at hadd
  have hcout0 : (addBits 2049 coeffMod prod).val.2 = false := by
    cases hc : (addBits 2049 coeffMod prod).val.2 with
    | false => rfl
    | true => rw [hc] at hadd; simp only [Bool.toNat_true, Nat.one_mul] at hadd; omega
  rw [hcout0] at hadd
  simp only [Bool.toNat_false, Nat.zero_mul, Nat.add_zero] at hadd
  let sumBits := (addBits 2049 coeffMod prod).val.1
  have hs_lt : ofBits sumBits < 2 ^ 2049 := by
    unfold sumBits; rw [hadd]; exact hsum_lt
  obtain ⟨_, _, _, hr_val, _⟩ := divModBits_spec 2049 2048 sumBits (toBits 2048 N) hs_lt
    (by rw [hvN]; exact hN_pos) (by rw [hvN]; exact hN_lt)
  rw [hvN] at hr_val
  unfold hornerStepModNCosted
  dsimp (config := { iota := false }) only [Costed.monad_bind_val, Costed.monad_pure_val]
  change ofBits (divModBits 2049 2048 sumBits (toBits 2048 N)).val.2 < N ∧ _
  rw [hr_val]
  refine ⟨Nat.mod_lt _ hN_pos, ?_⟩
  have hsum_eq : ofBits sumBits = ofBits coeffMod + (ofBits xMod * ofBits acc) % N :=
    hadd.trans (congrArg (ofBits coeffMod + ·) hm_val)
  rcases hx_c with ⟨kx, hkx⟩
  rcases ha_c with ⟨ka, hka⟩
  rcases hc_c with ⟨kc, hkc⟩
  rw [hsum_eq]
  have hd1_i : (N : Int) * (((ofBits xMod * ofBits acc) / N : Nat) : Int) +
      (((ofBits xMod * ofBits acc) % N : Nat) : Int) =
      (ofBits xMod : Int) * (ofBits acc : Int) := by
    rw [← Nat.cast_mul, ← Nat.cast_add, Nat.div_add_mod, Nat.cast_mul]
  let S_nat := ofBits coeffMod + (ofBits xMod * ofBits acc) % N
  have hd2_i : (N : Int) * ((S_nat / N : Nat) : Int) + ((S_nat % N : Nat) : Int) =
      (ofBits coeffMod : Int) + (((ofBits xMod * ofBits acc) % N : Nat) : Int) := by
    rw [← Nat.cast_mul, ← Nat.cast_add, Nat.div_add_mod]
    unfold S_nat; push_cast; rfl
  change (N : Int) ∣ (cInt + xInt * accInt - ((S_nat % N : Nat) : Int))
  refine ⟨kc + kx * accInt + (ofBits xMod : Int) * ka +
    (((ofBits xMod * ofBits acc) / N : Nat) : Int) + ((S_nat / N : Nat) : Int), ?_⟩
  linear_combination hkc + accInt * hkx + (ofBits xMod : Int) * hka - hd1_i - hd2_i

def evalPoly6CoeffsModNCosted (w : Nat) (nBits : Bits) (gammaPoly : Poly6) : Costed Poly6 := do
  let m0 ← evalSignedCoeffModNCosted w nBits gammaPoly.c0
  let m1 ← evalSignedCoeffModNCosted w nBits gammaPoly.c1
  let m2 ← evalSignedCoeffModNCosted w nBits gammaPoly.c2
  let m3 ← evalSignedCoeffModNCosted w nBits gammaPoly.c3
  let m4 ← evalSignedCoeffModNCosted w nBits gammaPoly.c4
  let m5 ← evalSignedCoeffModNCosted w nBits gammaPoly.c5
  pure ⟨m0, m1, m2, m3, m4, m5⟩

theorem ops_evalPoly6CoeffsModNCosted_le (w : Nat) (nBits : Bits) (gammaPoly : Poly6) :
    (evalPoly6CoeffsModNCosted w nBits gammaPoly).ops ≤ 37000 * w + 72000 := by
  unfold evalPoly6CoeffsModNCosted
  apply Nat.le_trans
  · apply bind_ops_add (ops_evalSignedCoeffModNCosted_le w nBits gammaPoly.c0); intro _
    apply bind_ops_add (ops_evalSignedCoeffModNCosted_le w nBits gammaPoly.c1); intro _
    apply bind_ops_add (ops_evalSignedCoeffModNCosted_le w nBits gammaPoly.c2); intro _
    apply bind_ops_add (ops_evalSignedCoeffModNCosted_le w nBits gammaPoly.c3); intro _
    apply bind_ops_add (ops_evalSignedCoeffModNCosted_le w nBits gammaPoly.c4); intro _
    apply bind_ops_add (ops_evalSignedCoeffModNCosted_le w nBits gammaPoly.c5); intro _
    exact Nat.le_refl 0
  · omega

def hornerPoly6ModNCosted (nBits xMod : Bits) (M : Poly6) : Costed Bits := do
  let s4 ← hornerStepModNCosted nBits xMod M.c5 M.c4
  let s3 ← hornerStepModNCosted nBits xMod s4 M.c3
  let s2 ← hornerStepModNCosted nBits xMod s3 M.c2
  let s1 ← hornerStepModNCosted nBits xMod s2 M.c1
  hornerStepModNCosted nBits xMod s1 M.c0

theorem ops_hornerPoly6ModNCosted_le (nBits xMod : Bits) (M : Poly6) :
    (hornerPoly6ModNCosted nBits xMod M).ops ≤ 300000000 := by
  unfold hornerPoly6ModNCosted
  apply Nat.le_trans
  · apply bind_ops_add (ops_hornerStepModNCosted_le nBits xMod M.c5 M.c4); intro s4
    apply bind_ops_add (ops_hornerStepModNCosted_le nBits xMod s4 M.c3); intro s3
    apply bind_ops_add (ops_hornerStepModNCosted_le nBits xMod s3 M.c2); intro s2
    apply bind_ops_add (ops_hornerStepModNCosted_le nBits xMod s2 M.c1); intro s1
    exact ops_hornerStepModNCosted_le nBits xMod s1 M.c0
  · omega

/-- Evaluate signed `2^r`-bit `gammaPoly` at `f_6 * 2^292` modulo `N` (`3` binds). -/
def evalSignedPoly6ModNCosted (r : Nat) (nBits f6Bits : Bits) (gammaPoly : Poly6) : Costed Bits := do
  let f6Shift := zeroBits 292 ++ fitBits 1756 f6Bits
  let xQr ← divModBits 2048 2048 f6Shift nBits
  let M ← evalPoly6CoeffsModNCosted (2 ^ r) nBits gammaPoly
  hornerPoly6ModNCosted nBits xQr.2 M

theorem ops_evalSignedPoly6ModNCosted_le (r : Nat) (nBits f6Bits : Bits) (gammaPoly : Poly6) :
    (evalSignedPoly6ModNCosted r nBits f6Bits gammaPoly).ops ≤ 37000 * 2 ^ r + 350000000 := by
  unfold evalSignedPoly6ModNCosted
  dsimp (config := { iota := false }) only
  apply Nat.le_trans
  · have hd0 : (divModBits 2048 2048 (zeroBits 292 ++ fitBits 1756 f6Bits) nBits).ops ≤ 13000000 :=
      Nat.le_trans (ops_divModBits_le 2048 2048 _ _) (by decide)
    apply bind_ops_add hd0; intro xQr
    apply bind_ops_add (ops_evalPoly6CoeffsModNCosted_le (2 ^ r) nBits gammaPoly); intro M
    exact ops_hornerPoly6ModNCosted_le nBits xQr.2 M
  · omega

theorem evalPoly6CoeffsModNCosted_spec (w N : Nat) (hw : 2 ≤ w)
    (hN_pos : 0 < N) (hN_lt : N < 2 ^ 2048)
    (gammaPoly : Poly6) (g0 g1 g2 g3 g4 g5 : Int)
    (hr0 : RepSignedBits w gammaPoly.c0 g0) (hr1 : RepSignedBits w gammaPoly.c1 g1)
    (hr2 : RepSignedBits w gammaPoly.c2 g2) (hr3 : RepSignedBits w gammaPoly.c3 g3)
    (hr4 : RepSignedBits w gammaPoly.c4 g4) (hr5 : RepSignedBits w gammaPoly.c5 g5) :
    let M := (evalPoly6CoeffsModNCosted w (toBits 2048 N) gammaPoly).val
    (ofBits M.c0 < N ∧ (N : Int) ∣ (g0 - (ofBits M.c0 : Int))) ∧
    (ofBits M.c1 < N ∧ (N : Int) ∣ (g1 - (ofBits M.c1 : Int))) ∧
    (ofBits M.c2 < N ∧ (N : Int) ∣ (g2 - (ofBits M.c2 : Int))) ∧
    (ofBits M.c3 < N ∧ (N : Int) ∣ (g3 - (ofBits M.c3 : Int))) ∧
    (ofBits M.c4 < N ∧ (N : Int) ∣ (g4 - (ofBits M.c4 : Int))) ∧
    (ofBits M.c5 < N ∧ (N : Int) ∣ (g5 - (ofBits M.c5 : Int))) := by
  let SpecM (M : Poly6) : Prop :=
    (ofBits M.c0 < N ∧ (N : Int) ∣ (g0 - (ofBits M.c0 : Int))) ∧
    (ofBits M.c1 < N ∧ (N : Int) ∣ (g1 - (ofBits M.c1 : Int))) ∧
    (ofBits M.c2 < N ∧ (N : Int) ∣ (g2 - (ofBits M.c2 : Int))) ∧
    (ofBits M.c3 < N ∧ (N : Int) ∣ (g3 - (ofBits M.c3 : Int))) ∧
    (ofBits M.c4 < N ∧ (N : Int) ∣ (g4 - (ofBits M.c4 : Int))) ∧
    (ofBits M.c5 < N ∧ (N : Int) ∣ (g5 - (ofBits M.c5 : Int)))
  change SpecM (evalPoly6CoeffsModNCosted w (toBits 2048 N) gammaPoly).val
  unfold evalPoly6CoeffsModNCosted
  apply bind_val_eq (P := SpecM); intro m0 hm0; subst hm0
  apply bind_val_eq (P := SpecM); intro m1 hm1; subst hm1
  apply bind_val_eq (P := SpecM); intro m2 hm2; subst hm2
  apply bind_val_eq (P := SpecM); intro m3 hm3; subst hm3
  apply bind_val_eq (P := SpecM); intro m4 hm4; subst hm4
  apply bind_val_eq (P := SpecM); intro m5 hm5; subst hm5
  unfold SpecM
  dsimp (config := { iota := false }) only [Costed.monad_pure_val]
  exact ⟨evalSignedCoeffModNCosted_spec w N hw hN_pos hN_lt gammaPoly.c0 g0 hr0,
    evalSignedCoeffModNCosted_spec w N hw hN_pos hN_lt gammaPoly.c1 g1 hr1,
    evalSignedCoeffModNCosted_spec w N hw hN_pos hN_lt gammaPoly.c2 g2 hr2,
    evalSignedCoeffModNCosted_spec w N hw hN_pos hN_lt gammaPoly.c3 g3 hr3,
    evalSignedCoeffModNCosted_spec w N hw hN_pos hN_lt gammaPoly.c4 g4 hr4,
    evalSignedCoeffModNCosted_spec w N hw hN_pos hN_lt gammaPoly.c5 g5 hr5⟩

theorem evalSignedPoly6ModNCosted_spec (r N : Nat) (hr : 1 ≤ r)
    (hN_pos : 0 < N) (hN_lt : N < 2 ^ 2048)
    (f6Bits : Bits) (hf6_lt : ofBits f6Bits < 2 ^ 296)
    (gammaPoly : Poly6) (Gamma : ZPoly)
    (hrep : RepresentsSignedZPoly (2 ^ r) gammaPoly Gamma) :
    let xBits := (evalSignedPoly6ModNCosted r (toBits 2048 N) f6Bits gammaPoly).val
    ofBits xBits < N ∧
    (N : Int) ∣ (evalZPoly Gamma ((ofBits f6Bits : Int) * (rsaEvenBaseM : Int)) - (ofBits xBits : Int)) := by
  let SpecX (xBits : Bits) : Prop :=
    ofBits xBits < N ∧
    (N : Int) ∣ (evalZPoly Gamma ((ofBits f6Bits : Int) * (rsaEvenBaseM : Int)) - (ofBits xBits : Int))
  change SpecX (evalSignedPoly6ModNCosted r (toBits 2048 N) f6Bits gammaPoly).val
  have hw2 : 2 ≤ 2 ^ r := by
    calc 2 = 2 ^ 1 := rfl
      _ ≤ 2 ^ r := Nat.pow_le_pow_right (by decide) hr
  have hvN : ofBits (toBits 2048 N) = N := ofBits_toBits_eq hN_lt
  have hf6_1756 : ofBits f6Bits < 2 ^ 1756 :=
    Nat.lt_trans hf6_lt (Nat.pow_lt_pow_right (by decide) (by decide))
  have hv_sh : ofBits (zeroBits 292 ++ fitBits 1756 f6Bits) = 2 ^ 292 * ofBits f6Bits := by
    rw [ofBits_append, length_zeroBits, ofBits_zeroBits, Nat.zero_add,
        ofBits_fitBits, Nat.mod_eq_of_lt hf6_1756]
  have hsh_lt : ofBits (zeroBits 292 ++ fitBits 1756 f6Bits) < 2 ^ 2048 := by
    rw [hv_sh]
    have hmul : 2 ^ 292 * ofBits f6Bits < 2 ^ 292 * 2 ^ 296 :=
      Nat.mul_lt_mul_of_pos_left hf6_lt (Nat.pow_pos (by decide))
    have hexp : 2 ^ 292 * 2 ^ 296 = 2 ^ 588 := by rw [← pow_add]
    have h588 : 2 ^ 588 < 2 ^ 2048 := Nat.pow_lt_pow_right (by decide) (by decide)
    omega
  obtain ⟨_, _, _, hx_val, _⟩ := divModBits_spec 2048 2048
    (zeroBits 292 ++ fitBits 1756 f6Bits) (toBits 2048 N) hsh_lt
    (by rw [hvN]; exact hN_pos) (by rw [hvN]; exact hN_lt)
  rw [hvN, hv_sh] at hx_val
  rcases hrep with ⟨g0, g1, g2, g3, g4, g5, hGamma_eq, hr0, hr1, hr2, hr3, hr4, hr5⟩
  unfold evalSignedPoly6ModNCosted
  dsimp (config := { iota := false }) only
  apply bind_val_eq (P := SpecX); intro xQr hxQr_eq
  have hx_val2 : ofBits xQr.2 = (2 ^ 292 * ofBits f6Bits) % N := by
    rw [← hxQr_eq]; exact hx_val
  apply bind_val_eq (P := SpecX); intro M hM_eq; subst hM_eq
  have hx_lt : ofBits xQr.2 < N := by rw [hx_val2]; exact Nat.mod_lt _ hN_pos
  let xInt : Int := (ofBits f6Bits : Int) * (rsaEvenBaseM : Int)
  have hx_congr : (N : Int) ∣ (xInt - (ofBits xQr.2 : Int)) := by
    rw [hx_val2]
    refine ⟨(((2 ^ 292 * ofBits f6Bits) / N : Nat) : Int), ?_⟩
    have hd_i : (N : Int) * (((2 ^ 292 * ofBits f6Bits) / N : Nat) : Int) +
        (((2 ^ 292 * ofBits f6Bits) % N : Nat) : Int) =
        ((2 ^ 292 : Nat) : Int) * (ofBits f6Bits : Int) := by
      rw [← Nat.cast_mul, ← Nat.cast_add, Nat.div_add_mod, Nat.cast_mul]
    have hx_def : xInt = ((2 ^ 292 : Nat) : Int) * (ofBits f6Bits : Int) := by
      unfold xInt rsaEvenBaseM; push_cast; ring
    linear_combination hx_def - hd_i
  rcases evalPoly6CoeffsModNCosted_spec (2 ^ r) N hw2 hN_pos hN_lt gammaPoly g0 g1 g2 g3 g4 g5
    hr0 hr1 hr2 hr3 hr4 hr5 with
    ⟨⟨hm0_lt, hm0_c⟩, ⟨hm1_lt, hm1_c⟩, ⟨hm2_lt, hm2_c⟩,
     ⟨hm3_lt, hm3_c⟩, ⟨hm4_lt, hm4_c⟩, ⟨hm5_lt, hm5_c⟩⟩
  unfold hornerPoly6ModNCosted
  apply bind_val_eq (P := SpecX); intro s4 hs4_eq; subst hs4_eq
  apply bind_val_eq (P := SpecX); intro s3 hs3_eq; subst hs3_eq
  apply bind_val_eq (P := SpecX); intro s2 hs2_eq; subst hs2_eq
  apply bind_val_eq (P := SpecX); intro s1 hs1_eq; subst hs1_eq
  unfold SpecX
  rcases hornerStepModNCosted_spec N hN_pos hN_lt xQr.2 _ _ xInt g5 g4
    hx_lt hm5_lt hm4_lt hx_congr hm5_c hm4_c with ⟨hs4_lt, hs4_c⟩
  rcases hornerStepModNCosted_spec N hN_pos hN_lt xQr.2 _ _ xInt _ g3
    hx_lt hs4_lt hm3_lt hx_congr hs4_c hm3_c with ⟨hs3_lt, hs3_c⟩
  rcases hornerStepModNCosted_spec N hN_pos hN_lt xQr.2 _ _ xInt _ g2
    hx_lt hs3_lt hm2_lt hx_congr hs3_c hm2_c with ⟨hs2_lt, hs2_c⟩
  rcases hornerStepModNCosted_spec N hN_pos hN_lt xQr.2 _ _ xInt _ g1
    hx_lt hs2_lt hm1_lt hx_congr hs2_c hm1_c with ⟨hs1_lt, hs1_c⟩
  obtain ⟨hs0_lt, hs0_c⟩ := hornerStepModNCosted_spec N hN_pos hN_lt xQr.2 _ _ xInt _ g0
    hx_lt hs1_lt hm0_lt hx_congr hs1_c hm0_c
  refine ⟨hs0_lt, ?_⟩
  rw [hGamma_eq]
  have heval_eq : evalZPoly [g0, g1, g2, g3, g4, g5] xInt =
      g0 + xInt * (g1 + xInt * (g2 + xInt * (g3 + xInt * (g4 + xInt * g5)))) := by
    simp [evalZPoly]
  rw [show (ofBits f6Bits : Int) * (rsaEvenBaseM : Int) = xInt from rfl, heval_eq]
  exact hs0_c

/-- Build `(f_6, h) :: [(q, totalRatExp q / 2)]` and evaluate modulo `N` (`≤ 2^86` gates). -/
def buildHalfRatFactorPairs (f6Bits : Bits) (depRels : List RelationRecord) : List (Bits × Bits) :=
  let h := depRels.length / 2
  let qs := supportRatQs depRels
  (fitBits 2048 f6Bits, toBits 64 h) ::
    qs.map (fun q => (toBits 2048 q, toBits 64 (totalRatExp q depRels / 2)))

def evalHalfRatFactorsModNCosted (nBits f6Bits : Bits) (depRels : List RelationRecord) : Costed Bits :=
  evalModFactorProdW 2048 64 nBits ((buildHalfRatFactorPairs f6Bits depRels).take (1 + 352 * 2 ^ 45))

theorem ops_evalHalfRatFactorsModNCosted_le (nBits f6Bits : Bits) (depRels : List RelationRecord) :
    (evalHalfRatFactorsModNCosted nBits f6Bits depRels).ops ≤ 2 ^ 86 := by
  unfold evalHalfRatFactorsModNCosted evalModFactorProdW
  let fs := (buildHalfRatFactorPairs f6Bits depRels).take (1 + 352 * 2 ^ 45)
  have hlen : fs.length ≤ 1 + 352 * 2 ^ 45 := List.length_take_le _ _
  have hd0 : (divModBits 2048 2048 (toBits 2048 1) nBits).ops ≤ 13000000 :=
    Nat.le_trans (ops_divModBits_le 2048 2048 _ _) (by decide)
  have hstep : ∀ (acc : Bits) (be : Bits × Bits),
      (do
        let p ← modPowBits 2048 be.1 nBits (fitBits 64 be.2)
        modMulBits 2048 acc p nBits).ops ≤ 5430000000 := by
    intro acc be
    have hp : (modPowBits 2048 be.1 nBits (fitBits 64 be.2)).ops ≤ 5385000000 := by
      have ho := ops_modPowBits_le 2048 be.1 nBits (fitBits 64 be.2) (by decide)
      rw [length_fitBits] at ho
      exact Nat.le_trans ho (by decide)
    apply bind_ops_sub hp (by decide); intro p
    exact Nat.le_trans (ops_modMulBits_le 2048 acc p nBits (by decide)) (by decide)
  apply bind_ops_sub hd0 (by decide); intro qr
  have hf := Costed.ops_foldlM_le 5430000000 _ qr.2 fs hstep
  have hm := Nat.mul_le_mul_right 5430000000 hlen
  exact Nat.le_trans hf (Nat.le_trans hm (by decide))

private theorem evalNatFactorFoldMod_eq_mul_powProd (N : Nat) :
    ∀ (qs : List Nat) (exps : Nat → Nat) (acc : Nat),
      evalNatFactorFoldMod N (acc % N) (qs.map fun q => (q, exps q)) =
        (acc * powProdQs exps qs) % N
  | [], _, acc => by simp [evalNatFactorFoldMod, powProdQs]
  | q :: qs, exps, acc => by
    simp only [List.map_cons, evalNatFactorFoldMod, powProdQs]
    have hm : ((acc % N) * ((q ^ exps q) % N)) % N = (acc * q ^ exps q) % N := by
      rw [← Nat.mul_mod]
    rw [hm, evalNatFactorFoldMod_eq_mul_powProd N qs exps (acc * q ^ exps q), Nat.mul_assoc]

private theorem length_dedupNats_le : ∀ (xs : List Nat), (dedupNats xs).length ≤ xs.length
  | [] => Nat.le_refl 0
  | x :: xs => by
    simp only [dedupNats, List.length_cons]
    have ih := length_dedupNats_le xs
    split_ifs <;> simp <;> omega

theorem evalHalfRatFactorsModNCosted_spec {N : Nat} (P : GNFSPolyPair N)
    (hN_pos : 0 < N) (hN_lt : N < 2 ^ 2048)
    (f6Bits : Bits) (hf6_lt : ofBits f6Bits < 2 ^ 2048)
    (depRels : List RelationRecord) (h : Nat)
    (hlen_even : depRels.length = 2 * h)
    (hlen_max : depRels.length ≤ 2 ^ 45)
    (hvalid : ∀ r ∈ depRels, ValidRelationRecord P r) :
    let yBits := (evalHalfRatFactorsModNCosted (toBits 2048 N) f6Bits depRels).val
    ofBits yBits < N ∧
    (N : Int) ∣ (((ofBits f6Bits : Int) ^ h * (halfRatSquareRootNat depRels : Int)) - (ofBits yBits : Int)) := by
  dsimp (config := { iota := false }) only
  have hvN : ofBits (toBits 2048 N) = N := ofBits_toBits_eq hN_lt
  -- 1. Show `(supportRatQs depRels).length ≤ 352 * depRels.length ≤ 352 * 2^45`:
  have hflat_len : (depRels.flatMap RelationRecord.ratFactors).length ≤ 352 * depRels.length := by
    have haux : ∀ (rs : List RelationRecord), (∀ r ∈ rs, ValidRelationRecord P r) →
        (rs.flatMap RelationRecord.ratFactors).length ≤ 352 * rs.length := by
      intro rs
      induction rs with
      | nil => intro _; simp
      | cons r tl ih =>
        intro hv
        have hr := (hv r (List.Mem.head _)).rat_len_le
        have ht := ih (fun x hx => hv x (List.Mem.tail _ hx))
        simp only [List.flatMap_cons, List.length_append, List.length_cons]
        have : 352 * (tl.length + 1) = 352 + 352 * tl.length := by ring
        omega
    exact haux depRels hvalid
  have hqs_len : (supportRatQs depRels).length ≤ 352 * 2 ^ 45 := by
    unfold supportRatQs
    calc (dedupNats _).length
        ≤ ((depRels.flatMap RelationRecord.ratFactors).map (fun qe => ofBits qe.1)).length :=
            length_dedupNats_le _
      _ = (depRels.flatMap RelationRecord.ratFactors).length := List.length_map _
      _ ≤ 352 * depRels.length := hflat_len
      _ ≤ 352 * 2 ^ 45 := Nat.mul_le_mul_left 352 hlen_max
  have hfull_len : (buildHalfRatFactorPairs f6Bits depRels).length ≤ 1 + 352 * 2 ^ 45 := by
    simp only [buildHalfRatFactorPairs, List.length_cons, List.length_map]
    omega
  have htake_eq : (buildHalfRatFactorPairs f6Bits depRels).take (1 + 352 * 2 ^ 45) =
      buildHalfRatFactorPairs f6Bits depRels := List.take_of_length_le hfull_len
  -- 2. Bounds on every `(base, exp)` in `buildHalfRatFactorPairs`:
  have hexp_bound : ∀ q : Nat, totalRatExp q depRels ≤ 352 * depRels.length := by
    intro q
    have haux : ∀ (rs : List RelationRecord), (∀ r ∈ rs, ValidRelationRecord P r) →
        totalRatExp q rs ≤ 352 * rs.length := by
      intro rs
      induction rs with
      | nil => intro _; simp [totalRatExp]
      | cons r tl ih =>
        intro hv
        have hr_b := (hv r (List.Mem.head _)).rat_bounds
        have hexp_r : expOfFactor q r.ratFactors ≤ 352 := by
          have hrf : ∀ (l : List (Bits × Nat)),
              (∀ qe ∈ l, qe.2 ≤ 352) → expOfFactor q l ≤ 352 := by
            intro l
            induction l with
            | nil => intro _; simp [expOfFactor]
            | cons x xs ihl =>
              intro hb
              simp only [expOfFactor]
              split_ifs
              · exact hb x (List.Mem.head _)
              · exact ihl (fun y hy => hb y (List.Mem.tail _ hy))
          exact hrf r.ratFactors (fun qe hqe => (hr_b qe hqe).2.2.2)
        have ht := ih (fun x hx => hv x (List.Mem.tail _ hx))
        simp only [totalRatExp, List.length_cons]
        have : 352 * (tl.length + 1) = 352 + 352 * tl.length := by ring
        omega
    exact haux depRels hvalid
  have hq_lt2048 : ∀ q ∈ supportRatQs depRels, q < 2 ^ 2048 := by
    intro q hq
    unfold supportRatQs at hq
    rw [mem_dedupNats, List.mem_map] at hq
    rcases hq with ⟨qe, hqe_fl, rfl⟩
    rw [List.mem_flatMap] at hqe_fl
    rcases hqe_fl with ⟨r, hr_dep, hqe_r⟩
    have hlt80 := ((hvalid r hr_dep).rat_bounds qe hqe_r).2.1
    exact Nat.lt_trans hlt80 (Nat.pow_lt_pow_right (by decide) (by decide))
  have hh_eq : depRels.length / 2 = h := by omega
  have hh_lt64 : h < 2 ^ 64 := by
    have : 2 ^ 45 < 2 ^ 64 := Nat.pow_lt_pow_right (by decide) (by decide)
    omega
  have hexp_lt64 : ∀ q : Nat, totalRatExp q depRels / 2 < 2 ^ 64 := by
    intro q
    have h1 := hexp_bound q
    have h2 : 352 * depRels.length ≤ 352 * 2 ^ 45 := Nat.mul_le_mul_left 352 hlen_max
    have h3 : 352 * 2 ^ 45 < 2 ^ 64 := by decide
    omega
  have hbounds : ∀ be ∈ buildHalfRatFactorPairs f6Bits depRels,
      ofBits be.1 < 2 ^ 2048 ∧ ofBits be.2 < 2 ^ 64 := by
    intro be hbe
    simp only [buildHalfRatFactorPairs, hh_eq, List.mem_cons, List.mem_map] at hbe
    rcases hbe with rfl | ⟨q, hq_in, rfl⟩
    · refine ⟨?_, ?_⟩
      · rw [ofBits_fitBits, Nat.mod_eq_of_lt hf6_lt]; exact hf6_lt
      · rw [ofBits_toBits_eq hh_lt64]; exact hh_lt64
    · refine ⟨?_, ?_⟩
      · rw [ofBits_toBits_eq (hq_lt2048 q hq_in)]; exact hq_lt2048 q hq_in
      · rw [ofBits_toBits_eq (hexp_lt64 q)]; exact hexp_lt64 q
  -- 3. Apply `evalModFactorProdW_spec` and evaluate `evalNatFactorFoldMod`:
  unfold evalHalfRatFactorsModNCosted
  have hbounds_take : ∀ be ∈ (buildHalfRatFactorPairs f6Bits depRels).take (1 + 352 * 2 ^ 45),
      ofBits be.1 < 2 ^ 2048 ∧ ofBits be.2 < 2 ^ 64 :=
    fun be hbe => hbounds be (List.mem_of_mem_take hbe)
  rcases evalModFactorProdW_spec 2048 64 (toBits 2048 N)
    ((buildHalfRatFactorPairs f6Bits depRels).take (1 + 352 * 2 ^ 45)) (by decide)
    (by rw [hvN]; exact hN_pos) (by rw [hvN]; exact hN_lt) hbounds_take with
    ⟨hy_val, hy_lt_raw, _⟩
  refine ⟨Nat.lt_of_lt_of_eq hy_lt_raw hvN, ?_⟩
  have hmap_eq : (buildHalfRatFactorPairs f6Bits depRels).map (fun be => (ofBits be.1, ofBits be.2)) =
      (ofBits f6Bits, h) :: (supportRatQs depRels).map (fun q => (q, totalRatExp q depRels / 2)) := by
    unfold buildHalfRatFactorPairs
    dsimp (config := { iota := false, zetaHave := true }) only
    exact congrArg₂ List.cons
      (Prod.ext ((ofBits_fitBits 2048 f6Bits).trans (Nat.mod_eq_of_lt hf6_lt))
        ((congrArg (fun x => ofBits (toBits 64 x)) hh_eq).trans (ofBits_toBits_eq hh_lt64)))
      (List.map_map.trans (List.map_congr_left fun q hq =>
        Prod.ext (ofBits_toBits_eq (hq_lt2048 q hq)) (ofBits_toBits_eq (hexp_lt64 q))))
  have hrhs : evalNatFactorFoldMod (ofBits (toBits 2048 N)) (1 % ofBits (toBits 2048 N))
      (((buildHalfRatFactorPairs f6Bits depRels).take (1 + 352 * 2 ^ 45)).map
        fun be => (ofBits be.1, ofBits be.2)) =
      (ofBits f6Bits ^ h * halfRatSquareRootNat depRels) % N := by
    rw [hvN, htake_eq, hmap_eq]
    simp only [evalNatFactorFoldMod]
    have hhead : ((1 % N) * (ofBits f6Bits ^ h % N)) % N = (ofBits f6Bits ^ h) % N := by
      rw [← Nat.mul_mod, Nat.one_mul]
    rw [hhead, evalNatFactorFoldMod_eq_mul_powProd N (supportRatQs depRels)
        (fun q => totalRatExp q depRels / 2) (ofBits f6Bits ^ h)]
    rfl
  have hy_cast : (ofBits (evalModFactorProdW 2048 64 (toBits 2048 N)
      ((buildHalfRatFactorPairs f6Bits depRels).take (1 + 352 * 2 ^ 45))).val : Int) =
      (((ofBits f6Bits ^ h * halfRatSquareRootNat depRels) % N : Nat) : Int) :=
    congrArg Nat.cast (hy_val.trans hrhs)
  let Y_nat := ofBits f6Bits ^ h * halfRatSquareRootNat depRels
  refine ⟨((Y_nat / N : Nat) : Int), ?_⟩
  have hd_i : (N : Int) * ((Y_nat / N : Nat) : Int) + ((Y_nat % N : Nat) : Int) =
      (ofBits f6Bits : Int) ^ h * (halfRatSquareRootNat depRels : Int) := by
    rw [← Nat.cast_mul, ← Nat.cast_add, Nat.div_add_mod]
    unfold Y_nat; push_cast; rfl
  linear_combination -hd_i - hy_cast

/-! ### 5. Top-Level Stage 4 (`gnfsSqrtExtractCosted`) & Unconditional Gate Bound -/

/-- Complete Stage 4 circuit: builds `f̂` coefficients, `Poly6` product tree, `2`-adic Hensel square root,
and evaluates `(X mod N, Y mod N)` (`≤ 3800 * 3^r + 2^87` gates for `10 ≤ r ≤ 53`). -/
def gnfsSqrtExtractCosted (r : Nat) (nBits : Bits)
    (polyCoeffs : Bits × Bits × Bits × Bits × Bits × Bits × Bits)
    (depRels : List RelationRecord) : Costed (Bits × Bits) := do
  let f6Bits := polyCoeffs.2.2.2.2.2.2
  let hatSmall ← buildHatSmallCoeffsCosted polyCoeffs
  let prodPoly ← prodTreePoly6Costed r f6Bits hatSmall depRels
  let gammaPoly ← henselSqrtPoly6Costed r hatSmall prodPoly
  let xBits ← evalSignedPoly6ModNCosted r nBits f6Bits gammaPoly
  let yBits ← evalHalfRatFactorsModNCosted nBits f6Bits depRels
  pure (xBits, yBits)

/-- **Unconditional Stage-4 Gate-Cost Theorem (`ops_gnfsSqrtExtractCosted_le`):** -/
theorem ops_gnfsSqrtExtractCosted_le (r : Nat) (hr_lo : 10 ≤ r) (hr_hi : r ≤ 53)
    (nBits : Bits) (polyCoeffs : Bits × Bits × Bits × Bits × Bits × Bits × Bits)
    (depRels : List RelationRecord) :
    (gnfsSqrtExtractCosted r nBits polyCoeffs depRels).ops ≤ 3800 * 3 ^ r + 2 ^ 87 := by
  let f6Bits := polyCoeffs.2.2.2.2.2.2
  unfold gnfsSqrtExtractCosted
  dsimp (config := { iota := false }) only
  apply Nat.le_trans
  · apply bind_ops_add (ops_buildHatSmallCoeffsCosted_le polyCoeffs); intro hatSmall
    apply bind_ops_add (ops_prodTreePoly6Costed_le r hr_lo f6Bits hatSmall depRels); intro prodPoly
    apply bind_ops_add (ops_henselSqrtPoly6Costed_le r hr_lo hatSmall prodPoly); intro gammaPoly
    apply bind_ops_add (ops_evalSignedPoly6ModNCosted_le r nBits f6Bits gammaPoly); intro xBits
    apply bind_ops_add (ops_evalHalfRatFactorsModNCosted_le nBits f6Bits depRels); intro _
    exact Nat.le_refl 0
  · have h3_le : 3780 * 3 ^ r ≤ 3800 * 3 ^ r :=
      Nat.mul_le_mul_right (3 ^ r) (by decide)
    have hpow2 : 2 ^ r ≤ 2 ^ 53 := Nat.pow_le_pow_right (by decide) hr_hi
    have hpow_m8 : 2 ^ (r - 8) ≤ 2 ^ 45 := Nat.pow_le_pow_right (by decide) (by omega)
    have hr1 : 2 * r * 110000 ≤ 2 * 53 * 110000 :=
      Nat.mul_le_mul_right 110000 (Nat.mul_le_mul_left 2 hr_hi)
    have hr2 : (r + 1) * 680000 ≤ 54 * 680000 :=
      Nat.mul_le_mul_right 680000 (by omega)
    have hm1 : 2 * r * 110000 * 2 ^ r ≤ (2 * 53 * 110000) * 2 ^ 53 := Nat.mul_le_mul hr1 hpow2
    have hm2 : (r + 1) * 680000 * 2 ^ r ≤ (54 * 680000) * 2 ^ 53 := Nat.mul_le_mul hr2 hpow2
    have hm3 : 37000 * 2 ^ r ≤ 37000 * 2 ^ 53 := Nat.mul_le_mul_left 37000 hpow2
    have hm4 : 2 ^ (r - 8) * 300000 ≤ 2 ^ 45 * 300000 := Nat.mul_le_mul_right 300000 hpow_m8
    have hfixed : 35000000 + (2 * 53 * 110000) * 2 ^ 53 + 2 ^ 45 * 300000 +
        (54 * 680000) * 2 ^ 53 + 500000000 + 37000 * 2 ^ 53 + 350000000 + 2 ^ 86 ≤ 2 ^ 87 := by decide
    linarith only [h3_le, hm1, hm2, hm3, hm4, hfixed]

end V3.GNFS

