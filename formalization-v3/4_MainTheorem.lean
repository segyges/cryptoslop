import «3_Assumptions»

/-!
# `4_MainTheorem` — Public-Input-Only End-to-End RSA-2048 GNFS Factoring Bounds (`formalization-v3`)

Assembles all genuine gate-level stages from `1_CostModel`, `2_GNFS`, `2b_Sieve`, `2c_LinAlg`, and
`2d_Sqrt` into a single **public-input-only** `Costed Bits` circuit (`gnfsFactorPublicCosted params`)
that receives **only** the 2048-bit public modulus `nBits = toBits 2048 N`, contains **zero**
discarded `let _ ←` stages, and proves:

1. **100% Unconditional Gate-Count Bounds (for ANY `nBits : Bits`):**
   - `ops_gnfsFactorIdealized_le`: `(gnfsFactorIdealized nBits).ops ≤ 2 ^ 98`
     (`(gnfsFactorIdealized nBits).ops ^ 10 ≤ 2 ^ 980`).
   - `ops_gnfsFactorYieldPenalized_le`: `(gnfsFactorYieldPenalized nBits).ops ≤ 50 * 2 ^ 93`
     (`(gnfsFactorYieldPenalized nBits).ops ^ 10 ≤ 2 ^ 987`, i.e., `≤ 2 ^ 98.7`).
   - `ops_gnfsFactorUnfiltered_le`: `(gnfsFactorUnfiltered nBits).ops ≤ 2 ^ 101`
     (`(gnfsFactorUnfiltered nBits).ops ^ 10 ≤ 2 ^ 1010`, SGE-free `useSGE = false`).

2. **End-to-End Factoring Correctness Under `3_Assumptions.lean` (`GNFSPublicInputHyp`):**
   - `rsa2048_factoring_idealized_2_pow_98`
   - `rsa2048_factoring_yield_penalized_2_pow_98_7`
   - `rsa2048_factoring_unfiltered_2_pow_101`

Zero `axiom`s, zero `sorry`, zero `unsafe`, zero `native_decide`, and zero witness smuggling.
-/

namespace V3.MainTheorem

set_option exponentiation.threshold 4096

open V3.CostModel
open V3.GNFS
open V3.Assumptions

/-! ## 1. Semiprime Divisor & Bitvector Length Lemmas -/

/-- Any non-trivial divisor `1 < d < N` of a semiprime `N = p * q` (`p, q` prime) is equal to
either `p` or `q`. -/
theorem semiprime_divisor_eq_prime {N p q d : Nat}
    (hp : IsPrime p) (hq : IsPrime q) (hN : N = p * q)
    (hd_gt : 1 < d) (hd_lt : d < N) (hd_dvd : d ∣ N) :
    d = p ∨ d = q := by
  rw [hN] at hd_dvd hd_lt
  have hgp_dvd_p : Nat.gcd p d ∣ p := Nat.gcd_dvd_left p d
  rcases hp.2 (Nat.gcd p d) hgp_dvd_p with hcop | hp_eq
  · have hc : Nat.Coprime p d := hcop
    have hd_dvd_q : d ∣ q := hc.symm.dvd_of_dvd_mul_left hd_dvd
    rcases hq.2 d hd_dvd_q with hd1 | hdq
    · omega
    · exact Or.inr hdq
  · have hp_dvd_d : p ∣ d := hp_eq ▸ Nat.gcd_dvd_right p d
    rcases hp_dvd_d with ⟨k, hk⟩
    rw [hk] at hd_dvd hd_lt
    have hp_pos : 0 < p := by have := hp.1; omega
    have hk_dvd_q : k ∣ q := by
      rcases hd_dvd with ⟨m, hm⟩
      refine ⟨m, ?_⟩
      have : p * (k * m) = p * q := by rw [← Nat.mul_assoc]; exact hm.symm
      exact (Nat.mul_left_cancel hp_pos this).symm
    rcases hq.2 k hk_dvd_q with hk1 | hkq
    · rw [hk1, Nat.mul_one] at hk
      exact Or.inl hk
    · rw [hkq] at hd_lt
      omega

private theorem mk_eq_ref {α : Type u} (x : α) : ∃ y : α, x = y := ⟨x, rfl⟩

private theorem eq_subst {α : Sort u} {a b : α} (P : α → Prop) (h : a = b) (pa : P a) : P b :=
  Eq.mp (congrArg P h) pa

private theorem dvd_sub_of_eq {N A A' B : Int} (hA : A = A') (h : N ∣ (A - B)) :
    N ∣ (A' - B) :=
  eq_subst (fun z => N ∣ (z - B)) hA h

private theorem nat_ne_and_sum_ne_of_int_congr {N x y : Nat} {Xi Yi : Int}
    (hx_c : (N : Int) ∣ (Xi - (x : Int)))
    (hy_c : (N : Int) ∣ (Yi - (y : Int)))
    (hnot_sub : ¬ ((N : Int) ∣ (Xi - Yi)))
    (hnot_add : ¬ ((N : Int) ∣ (Xi + Yi))) :
    x ≠ y ∧ x + y ≠ N := by
  rcases hx_c with ⟨kx, hkx⟩
  rcases hy_c with ⟨ky, hky⟩
  refine ⟨?_, ?_⟩
  · intro heq
    apply hnot_sub
    have heq_i : (x : Int) = (y : Int) := congrArg Nat.cast heq
    exact ⟨kx - ky, by linear_combination hkx - hky + heq_i⟩
  · intro hs
    apply hnot_add
    have hs_i : (x : Int) + (y : Int) = (N : Int) := by exact_mod_cast hs
    exact ⟨kx + ky + 1, by linear_combination hkx + hky + hs_i⟩

theorem bits_eq_toBits_of_length : ∀ (w : Nat) (bs : Bits), bs.length = w → bs = toBits w (ofBits bs)
  | 0, [], _ => rfl
  | 0, _ :: _, h => by simp at h
  | _ + 1, [], h => by simp at h
  | w + 1, b :: bs', h => by
    simp at h
    have hrec := bits_eq_toBits_of_length w bs' h
    simp only [toBits, ofBits_cons]
    have hb_mod : decide ((b.toNat + 2 * ofBits bs') % 2 = 1) = b := by
      cases b <;> simp
    have hb_div : (b.toNat + 2 * ofBits bs') / 2 = ofBits bs' := by
      cases b
      · simp
      · simp; omega
    rw [hb_div, ← hrec]
    exact congrArg (fun z => z :: bs') hb_mod.symm

theorem length_evalModFactorProdW (w ew : Nat) (nBits : Bits) (factors : List (Bits × Bits)) :
    (evalModFactorProdW w ew nBits factors).val.length = w := by
  simp only [evalModFactorProdW, Costed.monad_bind_val]
  suffices ∀ (acc : Bits) (fs : List (Bits × Bits)), acc.length = w →
      (Costed.foldlM (fun a be => do
        let p ← modPowBits w be.1 nBits (fitBits ew be.2)
        modMulBits w a p nBits) acc fs).val.length = w by
    apply this
    simp only [divModBits, Costed.monad_bind_val, Costed.monad_pure_val, length_fitBits]
  intro acc fs
  induction fs generalizing acc with
  | nil => intro h; exact h
  | cons _ fs' ih =>
    intro _
    simp only [Costed.foldlM, Costed.monad_bind_val]
    apply ih
    simp only [modMulBits, divModBits, Costed.monad_bind_val, Costed.monad_pure_val, length_fitBits]

theorem length_divModBits_snd (dw w : Nat) (x y : Bits) :
    (divModBits dw w x y).val.2.length = w := by
  simp only [divModBits, Costed.monad_bind_val, Costed.monad_pure_val, length_fitBits]

theorem length_hornerStepModNCosted (nBits xMod acc coeffMod : Bits) :
    (hornerStepModNCosted nBits xMod acc coeffMod).val.length = 2048 := by
  unfold hornerStepModNCosted
  apply bind_val_any (P := fun bs : Bits => bs.length = 2048); intro _
  apply bind_val_any (P := fun bs : Bits => bs.length = 2048); intro sumP
  rw [Costed.monad_bind_val, Costed.monad_pure_val]
  exact length_divModBits_snd 2049 2048 sumP.1 nBits

theorem length_evalSignedPoly6ModNCosted (r : Nat) (nBits f6Bits : Bits) (gammaPoly : Poly6) :
    (evalSignedPoly6ModNCosted r nBits f6Bits gammaPoly).val.length = 2048 := by
  unfold evalSignedPoly6ModNCosted
  apply bind_val_any (P := fun bs : Bits => bs.length = 2048); intro xQr
  apply bind_val_any (P := fun bs : Bits => bs.length = 2048); intro M
  unfold hornerPoly6ModNCosted
  apply bind_val_any (P := fun bs : Bits => bs.length = 2048); intro s4
  apply bind_val_any (P := fun bs : Bits => bs.length = 2048); intro s3
  apply bind_val_any (P := fun bs : Bits => bs.length = 2048); intro s2
  apply bind_val_any (P := fun bs : Bits => bs.length = 2048); intro s1
  exact length_hornerStepModNCosted nBits xQr.2 s1 M.c0

theorem length_evalHalfRatFactorsModNCosted (nBits f6Bits : Bits) (depRels : List RelationRecord) :
    (evalHalfRatFactorsModNCosted nBits f6Bits depRels).val.length = 2048 :=
  length_evalModFactorProdW 2048 64 nBits _

/-! ## 2. Public-Input-Only Gate-Level GNFS Factoring Pipeline (Zero `let _ ←`) -/

/-- Complete public-input-only GNFS factoring circuit (`Bits → Costed Bits`):
1. `selectIrredPolyCosted`: base-`2^292` parity-adjusted degree-6 polynomial selection (`f̂` irreducible),
2. `sieveBoxRelationsCosted`: mod-30 wheel construction, factor-base root/hit-stream generation,
   two-sided threshold sieve scan, bucket cofactor accumulation, and Pass-2 relation splitting,
3. `findZeroParityDepCosted`: optional SGE pruning + Scalar Wiedemann `𝔽₂` solver + gate-level
   zero-parity verification,
4. `gnfsSqrtExtractCosted`: multi-precision `Poly6` product tree + `2`-adic Newton/Hensel square root
   in `ℤ_2[y]/(f̂(y))` + modular evaluation of `(X mod N, Y mod N)`,
5. `extractFactorW 2048`: `2048`-bit Euclidean `gcd(|X - Y|, N)`. -/
def gnfsFactorPublicCosted (params : GNFSRegimeParams) (nBits : Bits) : Costed Bits := do
  let polyCoeffs ← selectIrredPolyCosted nBits
  let rels ← sieveBoxRelationsCosted params.fbPow params.lpPow
    params.halfWBlocks params.hBlocks params.maxRels polyCoeffs
  let depRels ← findZeroParityDepCosted params.useSGE params.maxDim rels
  let xyBits ← gnfsSqrtExtractCosted params.sqrtDepth nBits polyCoeffs depRels
  extractFactorW 2048 nBits xyBits.1 xyBits.2

private theorem gnfsSqrtExtractCosted_val_of_eqs (r : Nat) (nBits : Bits)
    (polyCoeffs : Bits × Bits × Bits × Bits × Bits × Bits × Bits)
    (depRels : List RelationRecord)
    {f6Bits hatSmall prodPoly gammaPoly xBits yBits}
    (hf6 : polyCoeffs.2.2.2.2.2.2 = f6Bits)
    (h1 : (buildHatSmallCoeffsCosted polyCoeffs).val = hatSmall)
    (h2 : (prodTreePoly6Costed r f6Bits hatSmall depRels).val = prodPoly)
    (h3 : (henselSqrtPoly6Costed r hatSmall prodPoly).val = gammaPoly)
    (h4 : (evalSignedPoly6ModNCosted r nBits f6Bits gammaPoly).val = xBits)
    (h5 : (evalHalfRatFactorsModNCosted nBits f6Bits depRels).val = yBits) :
    (gnfsSqrtExtractCosted r nBits polyCoeffs depRels).val = (xBits, yBits) := by
  cases hf6
  let P (v : Bits × Bits) : Prop := v = (xBits, yBits)
  change P (gnfsSqrtExtractCosted r nBits polyCoeffs depRels).val
  unfold gnfsSqrtExtractCosted
  dsimp (config := { iota := false, zetaHave := true }) only
  apply bind_val_eq (P := P); intro hatSmall' e1
  cases e1.symm.trans h1
  apply bind_val_eq (P := P); intro prodPoly' e2
  cases e2.symm.trans h2
  apply bind_val_eq (P := P); intro gammaPoly' e3
  cases e3.symm.trans h3
  apply bind_val_eq (P := P); intro xBits' e4
  cases e4.symm.trans h4
  apply bind_val_eq (P := P); intro yBits' e5
  cases e5.symm.trans h5
  rfl

private theorem gnfsFactorPublicCosted_val_of_eqs (params : GNFSRegimeParams) (nBits : Bits)
    {polyCoeffs rels dep f6Bits hatSmall prodPoly gammaPoly xBits yBits}
    (h1 : (selectIrredPolyCosted nBits).val = polyCoeffs)
    (h2 : (sieveBoxRelationsCosted params.fbPow params.lpPow params.halfWBlocks params.hBlocks params.maxRels polyCoeffs).val = rels)
    (h3 : (findZeroParityDepCosted params.useSGE params.maxDim rels).val = dep)
    (h4 : polyCoeffs.2.2.2.2.2.2 = f6Bits)
    (h5 : (buildHatSmallCoeffsCosted polyCoeffs).val = hatSmall)
    (h6 : (prodTreePoly6Costed params.sqrtDepth f6Bits hatSmall dep).val = prodPoly)
    (h7 : (henselSqrtPoly6Costed params.sqrtDepth hatSmall prodPoly).val = gammaPoly)
    (h8 : (evalSignedPoly6ModNCosted params.sqrtDepth nBits f6Bits gammaPoly).val = xBits)
    (h9 : (evalHalfRatFactorsModNCosted nBits f6Bits dep).val = yBits) :
    (gnfsFactorPublicCosted params nBits).val =
      (extractFactorW 2048 nBits xBits yBits).val := by
  let P (v : Bits) : Prop := v = (extractFactorW 2048 nBits xBits yBits).val
  change P (gnfsFactorPublicCosted params nBits).val
  unfold gnfsFactorPublicCosted
  apply bind_val_eq (P := P); intro polyCoeffs' e1
  cases e1.symm.trans h1
  apply bind_val_eq (P := P); intro rels' e2
  cases e2.symm.trans h2
  apply bind_val_eq (P := P); intro dep' e3
  cases e3.symm.trans h3
  apply bind_val_eq (P := P); intro xyBits e4
  have hsq : xyBits = (xBits, yBits) :=
    e4.symm.trans (gnfsSqrtExtractCosted_val_of_eqs params.sqrtDepth nBits polyCoeffs dep h4 h5 h6 h7 h8 h9)
  have hx1 : xyBits.1 = xBits := congrArg Prod.fst hsq
  have hy2 : xyBits.2 = yBits := congrArg Prod.snd hsq
  unfold P
  exact congrArg₂ (fun x y => (extractFactorW 2048 nBits x y).val) hx1 hy2

/-- Public-input-only RSA-2048 GNFS circuit at the Idealized operating point (`≤ 2^98` gates). -/
def gnfsFactorIdealized : Bits → Costed Bits :=
  gnfsFactorPublicCosted idealizedParams

/-- Public-input-only RSA-2048 GNFS circuit at the Yield-Penalized operating point (`≤ 2^98.7` gates). -/
def gnfsFactorYieldPenalized : Bits → Costed Bits :=
  gnfsFactorPublicCosted yieldPenalizedParams

/-- Public-input-only SGE-free RSA-2048 GNFS circuit (`useSGE = false`, `≤ 2^101` gates). -/
def gnfsFactorUnfiltered : Bits → Costed Bits :=
  gnfsFactorPublicCosted unfilteredParams

/-! ## 3. 100% Unconditional Gate-Count Bounds (Arbitrary `nBits : Bits`) -/

theorem ops_extractFactor2048_le (nBits xBits yBits : Bits) :
    (extractFactorW 2048 nBits xBits yBits).ops ≤ 52000000000 :=
  Nat.le_trans (ops_extractFactorW_le 2048 nBits xBits yBits) (by decide)

theorem ops_gnfsFactorPublicCosted_sge_le (params : GNFSRegimeParams)
    (hsge : params.useSGE = true)
    (hr_lo : 10 ≤ params.sqrtDepth) (hr_hi : params.sqrtDepth ≤ 53)
    (nBits : Bits) :
    (gnfsFactorPublicCosted params nBits).ops ≤
      11000000 +
      (28 * (576 * (2 * params.halfWBlocks * params.hBlocks)) + 2 ^ 88 +
       (620 * params.maxDim * params.maxDim + 550 * params.maxDim + 2 +
        (3800 * 3 ^ params.sqrtDepth + 2 ^ 87 + 52000000000))) := by
  unfold gnfsFactorPublicCosted
  rw [hsge]
  apply bind_ops_add (ops_selectIrredPolyCosted_le nBits); intro polyCoeffs
  apply bind_ops_add (ops_sieveBoxRelationsCosted_le params.fbPow params.lpPow
    params.halfWBlocks params.hBlocks params.maxRels polyCoeffs); intro rels
  apply bind_ops_add (ops_findZeroParityDepCosted_sge_le params.maxDim rels); intro depRels
  apply bind_ops_add (ops_gnfsSqrtExtractCosted_le params.sqrtDepth hr_lo hr_hi
    nBits polyCoeffs depRels); intro xyBits
  exact ops_extractFactor2048_le nBits xyBits.1 xyBits.2

theorem ops_gnfsFactorPublicCosted_raw_le (params : GNFSRegimeParams)
    (hraw : params.useSGE = false)
    (hr_lo : 10 ≤ params.sqrtDepth) (hr_hi : params.sqrtDepth ≤ 53)
    (nBits : Bits) :
    (gnfsFactorPublicCosted params nBits).ops ≤
      11000000 +
      (28 * (576 * (2 * params.halfWBlocks * params.hBlocks)) + 2 ^ 88 +
       (830 * params.maxDim * params.maxDim + 300 * params.maxDim + 2 +
        (3800 * 3 ^ params.sqrtDepth + 2 ^ 87 + 52000000000))) := by
  unfold gnfsFactorPublicCosted
  rw [hraw]
  apply bind_ops_add (ops_selectIrredPolyCosted_le nBits); intro polyCoeffs
  apply bind_ops_add (ops_sieveBoxRelationsCosted_le params.fbPow params.lpPow
    params.halfWBlocks params.hBlocks params.maxRels polyCoeffs); intro rels
  apply bind_ops_add (ops_findZeroParityDepCosted_raw_le params.maxDim rels); intro depRels
  apply bind_ops_add (ops_gnfsSqrtExtractCosted_le params.sqrtDepth hr_lo hr_hi
    nBits polyCoeffs depRels); intro xyBits
  exact ops_extractFactor2048_le nBits xyBits.1 xyBits.2

/-- **Unconditional Gate Bound 1 (`ops_gnfsFactorIdealized_le`):**
For ANY `nBits : Bits`, `gnfsFactorIdealized nBits` executes at most `2 ^ 98` 1-bit gates. -/
theorem ops_gnfsFactorIdealized_le (nBits : Bits) :
    (gnfsFactorIdealized nBits).ops ≤ 2 ^ 98 := by
  unfold gnfsFactorIdealized
  refine Nat.le_trans (ops_gnfsFactorPublicCosted_sge_le idealizedParams rfl (by decide) (by decide) nBits) ?_
  unfold idealizedParams
  decide

theorem ops_gnfsFactorIdealized_pow10_le (nBits : Bits) :
    (gnfsFactorIdealized nBits).ops ^ 10 ≤ 2 ^ 980 := by
  calc (gnfsFactorIdealized nBits).ops ^ 10
      ≤ (2 ^ 98) ^ 10 := Nat.pow_le_pow_left (ops_gnfsFactorIdealized_le nBits) 10
    _ = 2 ^ 980 := by rw [← Nat.pow_mul]

/-- **Unconditional Gate Bound 2 (`ops_gnfsFactorYieldPenalized_le`):**
For ANY `nBits : Bits`, `gnfsFactorYieldPenalized nBits` executes at most `50 * 2 ^ 93` gates,
hence `(ops)^10 ≤ 2 ^ 987` (`ops ≤ 2 ^ 98.7`). -/
theorem ops_gnfsFactorYieldPenalized_le (nBits : Bits) :
    (gnfsFactorYieldPenalized nBits).ops ≤ 50 * 2 ^ 93 := by
  unfold gnfsFactorYieldPenalized
  refine Nat.le_trans (ops_gnfsFactorPublicCosted_sge_le yieldPenalizedParams rfl (by decide) (by decide) nBits) ?_
  unfold yieldPenalizedParams
  decide

theorem ops_gnfsFactorYieldPenalized_pow10_le (nBits : Bits) :
    (gnfsFactorYieldPenalized nBits).ops ^ 10 ≤ 2 ^ 987 := by
  have hpow10 : (gnfsFactorYieldPenalized nBits).ops ^ 10 ≤ (50 * 2 ^ 93) ^ 10 :=
    Nat.pow_le_pow_left (ops_gnfsFactorYieldPenalized_le nBits) 10
  have hcoeff : 50 ^ 10 ≤ 2 ^ 57 := by decide
  have h50 : (50 * 2 ^ 93) ^ 10 ≤ 2 ^ 987 := by
    rw [Nat.mul_pow, ← Nat.pow_mul]
    have hm : 50 ^ 10 * 2 ^ (93 * 10) ≤ 2 ^ 57 * 2 ^ (93 * 10) :=
      Nat.mul_le_mul_right _ hcoeff
    rwa [← Nat.pow_add] at hm
  exact Nat.le_trans hpow10 h50

/-- **Unconditional Gate Bound 3 (`ops_gnfsFactorUnfiltered_le`):**
For ANY `nBits : Bits`, the SGE-free circuit `gnfsFactorUnfiltered nBits` executes at most
`2 ^ 101` 1-bit gates. -/
theorem ops_gnfsFactorUnfiltered_le (nBits : Bits) :
    (gnfsFactorUnfiltered nBits).ops ≤ 2 ^ 101 := by
  unfold gnfsFactorUnfiltered
  refine Nat.le_trans (ops_gnfsFactorPublicCosted_raw_le unfilteredParams rfl (by decide) (by decide) nBits) ?_
  unfold unfilteredParams
  decide

theorem ops_gnfsFactorUnfiltered_pow10_le (nBits : Bits) :
    (gnfsFactorUnfiltered nBits).ops ^ 10 ≤ 2 ^ 1010 := by
  calc (gnfsFactorUnfiltered nBits).ops ^ 10
      ≤ (2 ^ 101) ^ 10 := Nat.pow_le_pow_left (ops_gnfsFactorUnfiltered_le nBits) 10
    _ = 2 ^ 1010 := by rw [← Nat.pow_mul]

/-! ## 4. Master Functional Correctness Theorem (`gnfsFactorPublicCosted_spec`) -/

/-- Master functional correctness theorem for `gnfsFactorPublicCosted`:
Under `GNFSPublicInputHyp params N` (`OpenGNFSHeuristics` + `TextbookSubroutineCompleteness` in
`3_Assumptions.lean`), `gnfsFactorPublicCosted params (toBits 2048 N)` outputs a non-trivial prime
factor `d ∈ {p, q}` of `N = p * q`. -/
theorem gnfsFactorPublicCosted_spec (params : GNFSRegimeParams)
    (hr_pos : 1 ≤ params.sqrtDepth)
    {N : Nat} (hRSA : IsRSA2048Modulus N)
    (hHyp : GNFSPublicInputHyp params N) :
    let run := gnfsFactorPublicCosted params (toBits 2048 N)
    let d := ofBits run.val
    1 < d ∧ d < N ∧ d ∣ N ∧
    (∃ p q : Nat, IsPrime p ∧ IsPrime q ∧ N = p * q ∧ (d = p ∨ d = q)) := by
  dsimp (config := { iota := false }) only
  obtain ⟨hOpen, hComp⟩ := hHyp hRSA
  have hN_gt1 : 1 < N := rsa2048_gt_one hRSA
  have hN_pos : 0 < N := by omega
  have hN_odd : N % 2 = 1 := rsa2048_odd hRSA
  let P := canonicalPolyPair N hRSA
  obtain ⟨polyCoeffs, h_poly⟩ := mk_eq_ref (selectIrredPolyCosted (toBits 2048 N)).val
  obtain ⟨f6Bits, h_f6⟩ := mk_eq_ref polyCoeffs.2.2.2.2.2.2
  -- 1. Unconditional polynomial selection bounds & irreducibility of `f̂(y)` over `ℚ`:
  rcases unpackSelectedCoeffs
    ((selectIrredPolyCosted_spec N rfl hRSA.lower_2047 hRSA.upper_2048 hN_odd).2) with
    ⟨_, hf6_296_raw, hf0_p, hf1_p, hf2_p, hf3_p, hf4_p, hf5_p, hf6_p, _⟩
  have hf6_eq_sel : (selectIrredPolyCosted (toBits 2048 N)).val.2.2.2.2.2.2 = f6Bits :=
    (congrArg (fun c => c.2.2.2.2.2.2) h_poly).trans h_f6
  have hf6_296 : ofBits f6Bits < 2 ^ 296 :=
    eq_subst (fun b => ofBits b < 2 ^ 296) hf6_eq_sel hf6_296_raw
  have hf6_2048 : ofBits f6Bits < 2 ^ 2048 :=
    Nat.lt_trans hf6_296 (Nat.pow_lt_pow_right (by decide) (by decide))
  have int_mod2_of_nat : ∀ {k r : Nat}, k % 2 = r → (k : Int) % 2 = (r : Int) := by
    intro k r h; exact_mod_cast h
  have hP_f0 : P.f0 % 2 = 1 := int_mod2_of_nat hf0_p
  have hP_f1 : P.f1 % 2 = 0 := int_mod2_of_nat hf1_p
  have hP_f2 : P.f2 % 2 = 0 := int_mod2_of_nat hf2_p
  have hP_f3 : P.f3 % 2 = 0 := int_mod2_of_nat hf3_p
  have hP_f4 : P.f4 % 2 = 0 := int_mod2_of_nat hf4_p
  have hP_f5 : P.f5 % 2 = 1 := int_mod2_of_nat hf5_p
  have hP_f6 : P.f6 % 2 = 1 := int_mod2_of_nat hf6_p
  obtain ⟨_, _⟩ := mathlibHatPoly_irreducible_rat P hP_f0 hP_f1 hP_f2 hP_f3 hP_f4 hP_f5 hP_f6
  -- 2. Unconditional Pass-2 sieve soundness (`ValidRelationRecord` + `Nodup`):
  obtain ⟨rels, h_rels⟩ := mk_eq_ref (sieveBoxRelationsCosted params.fbPow params.lpPow
    params.halfWBlocks params.hBlocks params.maxRels polyCoeffs).val
  obtain ⟨_, hrels_nd, hrels_valid⟩ := eq_subst
    (fun r => r.length ≤ params.maxRels ∧ (r.map relPairInt).Nodup ∧ ∀ rel ∈ r, ValidRelationRecord P rel)
    h_rels
    (sieveBoxRelationsCosted_valid P rfl rfl rfl
      params.fbPow params.lpPow params.halfWBlocks params.hBlocks params.maxRels polyCoeffs)
  -- 3. Verified zero-parity dependency soundness → even length `2 * h` + rational square `U^2`:
  obtain ⟨dep, h_dep⟩ := mk_eq_ref (findZeroParityDepCosted params.useSGE params.maxDim rels).val
  have hsw1 := eq_subst
    (fun c =>
      let r := (sieveBoxRelationsCosted params.fbPow params.lpPow params.halfWBlocks params.hBlocks params.maxRels c).val
      let d := (findZeroParityDepCosted params.useSGE params.maxDim r).val
      d ≠ [] ∧ d.length ≤ 2 ^ 45)
    h_poly hComp.sieve_and_wiedemann_converge
  have hsw2 := eq_subst
    (fun r =>
      let d := (findZeroParityDepCosted params.useSGE params.maxDim r).val
      d ≠ [] ∧ d.length ≤ 2 ^ 45)
    h_rels hsw1
  obtain ⟨_, hdep_45⟩ := eq_subst (fun d => d ≠ [] ∧ d.length ≤ 2 ^ 45) h_dep hsw2
  obtain ⟨hdep_max, hdep_nd, hdep_valid, hdep_even_cols, h, hh_pos, hh_len, hrat_sq⟩ := eq_subst
    (fun d => d.length ≤ params.maxDim ∧ (d.map relPairInt).Nodup ∧
      (∀ r ∈ d, ValidRelationRecord P r) ∧
      (∀ k : Nat, natCount k (flatParityCols d) % 2 = 0) ∧
      ∃ h : Nat, 1 ≤ h ∧ d.length = 2 * h ∧
        prodRatVals P (d.map relPairInt) = (halfRatSquareRootNat d : Int) * (halfRatSquareRootNat d : Int))
    h_dep
    (findZeroParityDepCosted_sound P rfl rfl rfl params.useSGE params.maxDim rels
      hrels_nd hrels_valid hsw2.1)
  -- 4. Adleman algebraic square `Γ(y)^2 mod f̂(y)` & CRT sign split, unified across `±Γ`:
  obtain ⟨Gamma0, hGamma0_bd, halg_sq0, hnot_sub0, hnot_add0⟩ :=
    hOpen.adleman_alg_square_and_crt_split dep h hh_pos hh_len hdep_max hdep_nd
      hdep_valid hdep_even_cols
  obtain ⟨hatSmall, h_hat⟩ := mk_eq_ref (buildHatSmallCoeffsCosted polyCoeffs).val
  obtain ⟨prodPoly, h_prod⟩ := mk_eq_ref (prodTreePoly6Costed params.sqrtDepth f6Bits hatSmall dep).val
  obtain ⟨gammaPoly, h_gamma⟩ := mk_eq_ref (henselSqrtPoly6Costed params.sqrtDepth hatSmall prodPoly).val
  have hhen1 := eq_subst
    (fun c =>
      let f6 := c.2.2.2.2.2.2
      let hs := (buildHatSmallCoeffsCosted c).val
      let pp := (prodTreePoly6Costed params.sqrtDepth f6 hs dep).val
      let gp := (henselSqrtPoly6Costed params.sqrtDepth hs pp).val
      RepresentsSignedZPoly (2 ^ params.sqrtDepth) gp Gamma0 ∨
      RepresentsSignedZPoly (2 ^ params.sqrtDepth) gp (zPolyScale (-1) Gamma0))
    h_poly (hComp.hensel_sqrt_converges dep Gamma0 hGamma0_bd halg_sq0)
  have hhen2 := eq_subst
    (fun f6 =>
      let hs := (buildHatSmallCoeffsCosted polyCoeffs).val
      let pp := (prodTreePoly6Costed params.sqrtDepth f6 hs dep).val
      let gp := (henselSqrtPoly6Costed params.sqrtDepth hs pp).val
      RepresentsSignedZPoly (2 ^ params.sqrtDepth) gp Gamma0 ∨
      RepresentsSignedZPoly (2 ^ params.sqrtDepth) gp (zPolyScale (-1) Gamma0))
    h_f6 hhen1
  have hhen3 := eq_subst
    (fun hs =>
      let pp := (prodTreePoly6Costed params.sqrtDepth f6Bits hs dep).val
      let gp := (henselSqrtPoly6Costed params.sqrtDepth hs pp).val
      RepresentsSignedZPoly (2 ^ params.sqrtDepth) gp Gamma0 ∨
      RepresentsSignedZPoly (2 ^ params.sqrtDepth) gp (zPolyScale (-1) Gamma0))
    h_hat hhen2
  have hhen4 := eq_subst
    (fun pp =>
      let gp := (henselSqrtPoly6Costed params.sqrtDepth hatSmall pp).val
      RepresentsSignedZPoly (2 ^ params.sqrtDepth) gp Gamma0 ∨
      RepresentsSignedZPoly (2 ^ params.sqrtDepth) gp (zPolyScale (-1) Gamma0))
    h_prod hhen3
  have hhensel := eq_subst
    (fun gp =>
      RepresentsSignedZPoly (2 ^ params.sqrtDepth) gp Gamma0 ∨
      RepresentsSignedZPoly (2 ^ params.sqrtDepth) gp (zPolyScale (-1) Gamma0))
    h_gamma hhen4
  have hGamma_signed :
      ∃ Gamma : ZPoly,
        RepresentsSignedZPoly (2 ^ params.sqrtDepth) gammaPoly Gamma ∧
        ZPolyCongrMod (monicHatPoly P) (prodAlgPolys P (dep.map relPairInt))
          (zPolyMul Gamma Gamma) ∧
        ¬ ((N : Int) ∣ (evalZPoly Gamma (P.f6 * P.m) - P.f6 ^ h * (halfRatSquareRootNat dep : Int))) ∧
        ¬ ((N : Int) ∣ (evalZPoly Gamma (P.f6 * P.m) + P.f6 ^ h * (halfRatSquareRootNat dep : Int))) := by
    rcases hhensel with hpos | hneg
    · exact ⟨Gamma0, hpos, halg_sq0, hnot_sub0, hnot_add0⟩
    · refine ⟨zPolyScale (-1) Gamma0, hneg, ?_, ?_, ?_⟩
      · rcases halg_sq0 with ⟨Q, hQ⟩
        refine ⟨Q, fun x => ?_⟩
        rw [evalZPoly_mul, evalZPoly_scale]
        have hmul0 := evalZPoly_mul Gamma0 Gamma0 x
        linear_combination hQ x + hmul0
      · intro hd
        rcases hd with ⟨k, hk⟩
        rw [evalZPoly_scale] at hk
        exact hnot_add0 ⟨-k, by linear_combination -hk⟩
      · intro hd
        rcases hd with ⟨k, hk⟩
        rw [evalZPoly_scale] at hk
        exact hnot_sub0 ⟨-k, by linear_combination -hk⟩
  rcases hGamma_signed with ⟨Gamma, hrep, halg_sq, hnot_sub, hnot_add⟩
  -- 5. Modular `(X mod N, Y mod N)` evaluation, `X^2 ≡ Y^2 (mod N)`, and `X ≢ ±Y (mod N)`:
  obtain ⟨xBits, h_x⟩ := mk_eq_ref
    (evalSignedPoly6ModNCosted params.sqrtDepth (toBits 2048 N) f6Bits gammaPoly).val
  obtain ⟨yBits, h_y⟩ := mk_eq_ref
    (evalHalfRatFactorsModNCosted (toBits 2048 N) f6Bits dep).val
  obtain ⟨hx_lt, hx_c0_raw⟩ := eq_subst
    (fun b => ofBits b < N ∧
      (N : Int) ∣ (evalZPoly Gamma ((ofBits f6Bits : Int) * (rsaEvenBaseM : Int)) - (ofBits b : Int)))
    h_x
    (evalSignedPoly6ModNCosted_spec params.sqrtDepth N hr_pos
      hN_pos hRSA.upper_2048 f6Bits hf6_296 gammaPoly Gamma hrep)
  have hx_f6_sel : (ofBits (selectIrredPolyCosted (toBits 2048 N)).val.2.2.2.2.2.2 : Int) = P.f6 := rfl
  have hx_f6_eq : (ofBits f6Bits : Int) = P.f6 :=
    (congrArg (fun b : Bits => (ofBits b : Int)) hf6_eq_sel.symm).trans hx_f6_sel
  have hm_eq : (rsaEvenBaseM : Int) = P.m := rfl
  have hx_lhs_eq : evalZPoly Gamma ((ofBits f6Bits : Int) * (rsaEvenBaseM : Int)) =
      evalZPoly Gamma (P.f6 * P.m) :=
    congrArg (evalZPoly Gamma) (congrArg₂ (· * ·) hx_f6_eq hm_eq)
  have hx_c0 : (N : Int) ∣ (evalZPoly Gamma (P.f6 * P.m) - (ofBits xBits : Int)) :=
    dvd_sub_of_eq hx_lhs_eq hx_c0_raw
  have hx_g1_eq : evalZPoly Gamma (P.f6 * P.m) = P.g1 ^ h * evalZPoly Gamma (P.f6 * P.m) := by
    have hg1 : P.g1 = 1 := rfl
    rw [hg1, one_pow, one_mul]
  have hx_congr : (N : Int) ∣ (P.g1 ^ h * evalZPoly Gamma (P.f6 * P.m) - (ofBits xBits : Int)) :=
    dvd_sub_of_eq hx_g1_eq hx_c0
  obtain ⟨hy_lt, hy_c0_raw⟩ := eq_subst
    (fun b => ofBits b < N ∧
      (N : Int) ∣ ((ofBits f6Bits : Int) ^ h * (halfRatSquareRootNat dep : Int) - (ofBits b : Int)))
    h_y
    (evalHalfRatFactorsModNCosted_spec P hN_pos hRSA.upper_2048
      f6Bits hf6_2048 dep h hh_len hdep_45 hdep_valid)
  have hy_lhs_eq : (ofBits f6Bits : Int) ^ h * (halfRatSquareRootNat dep : Int) =
      P.f6 ^ h * (halfRatSquareRootNat dep : Int) :=
    congrArg (fun z : Int => z ^ h * (halfRatSquareRootNat dep : Int)) hx_f6_eq
  have hy_congr : (N : Int) ∣ (P.f6 ^ h * (halfRatSquareRootNat dep : Int) - (ofBits yBits : Int)) :=
    dvd_sub_of_eq hy_lhs_eq hy_c0_raw
  have hsq_int := gnfs_square_congruence_direct P (dep.map relPairInt) h
    ((List.length_map _).trans hh_len) (halfRatSquareRootNat dep : Int) Gamma hrat_sq halg_sq
  have hsq_nat : (ofBits xBits * ofBits xBits) % N = (ofBits yBits * ofBits yBits) % N :=
    nat_sq_mod_eq_of_int_congr hN_pos hsq_int hx_congr hy_congr
  obtain ⟨hne, hsum⟩ := nat_ne_and_sum_ne_of_int_congr
    (Xi := evalZPoly Gamma (P.f6 * P.m))
    (Yi := P.f6 ^ h * (halfRatSquareRootNat dep : Int))
    hx_c0 hy_congr hnot_sub hnot_add
  -- 6. Final `2048`-bit Euclidean `gcd(|X - Y|, N)` factor extraction:
  have hx_len : xBits.length = 2048 :=
    eq_subst (fun b : Bits => b.length = 2048) h_x
      (length_evalSignedPoly6ModNCosted params.sqrtDepth (toBits 2048 N) f6Bits gammaPoly)
  have hy_len : yBits.length = 2048 :=
    eq_subst (fun b : Bits => b.length = 2048) h_y
      (length_evalHalfRatFactorsModNCosted (toBits 2048 N) f6Bits dep)
  have hx_toBits : xBits = toBits 2048 (ofBits xBits) :=
    bits_eq_toBits_of_length 2048 xBits hx_len
  have hy_toBits : yBits = toBits 2048 (ofBits yBits) :=
    bits_eq_toBits_of_length 2048 yBits hy_len
  have hpub_val : (gnfsFactorPublicCosted params (toBits 2048 N)).val =
      (extractFactorW 2048 (toBits 2048 N) xBits yBits).val :=
    gnfsFactorPublicCosted_val_of_eqs params (toBits 2048 N)
      h_poly h_rels h_dep h_f6 h_hat h_prod h_gamma h_x h_y
  have hd_eq : ofBits (gnfsFactorPublicCosted params (toBits 2048 N)).val =
      ofBits (extractFactorW 2048 (toBits 2048 N) (toBits 2048 (ofBits xBits))
        (toBits 2048 (ofBits yBits))).val :=
    congrArg ofBits (hpub_val.trans
      (congrArg₂ (fun x y => (extractFactorW 2048 (toBits 2048 N) x y).val) hx_toBits hy_toBits))
  obtain ⟨hd_gt, hd_lt, hd_dvd, _⟩ := extractFactorW_spec 2048 N (ofBits xBits) (ofBits yBits)
    hN_gt1 hRSA.upper_2048 hx_lt hy_lt hsq_nat hne hsum
  rcases hRSA.semiprime with ⟨p, q, hp, hq, _, _, _, hN_pq⟩
  have hd_gt' : 1 < ofBits (gnfsFactorPublicCosted params (toBits 2048 N)).val :=
    eq_subst (fun d => 1 < d) hd_eq.symm hd_gt
  have hd_lt' : ofBits (gnfsFactorPublicCosted params (toBits 2048 N)).val < N :=
    eq_subst (fun d => d < N) hd_eq.symm hd_lt
  have hd_dvd' : ofBits (gnfsFactorPublicCosted params (toBits 2048 N)).val ∣ N :=
    eq_subst (fun d => d ∣ N) hd_eq.symm hd_dvd
  exact ⟨hd_gt', hd_lt', hd_dvd', p, q, hp, hq, hN_pq,
    semiprime_divisor_eq_prime hp hq hN_pq hd_gt' hd_lt' hd_dvd'⟩

/-! ## 5. Headline Public-Input-Only RSA-2048 Factoring Theorems (`≤ 2^98`, `≤ 2^98.7`, `≤ 2^101`) -/

/-- **Main Theorem 1 (Idealized Public-Input RSA-2048 Bound: `ops ≤ 2 ^ 98`):**
Under `GNFSIdealizedHyp N` (solely from `3_Assumptions.lean`), `gnfsFactorIdealized (toBits 2048 N)`
recovers a prime factor `d ∈ {p, q}` of `N = p * q` in at most `2 ^ 98` primitive 1-bit gates. -/
theorem rsa2048_factoring_idealized_2_pow_98
    {N : Nat} (hRSA : IsRSA2048Modulus N)
    (hHyp : GNFSIdealizedHyp N) :
    let run := gnfsFactorIdealized (toBits 2048 N)
    let d := ofBits run.val
    1 < d ∧ d < N ∧ d ∣ N ∧
    (∃ p q : Nat, IsPrime p ∧ IsPrime q ∧ N = p * q ∧ (d = p ∨ d = q)) ∧
    run.ops ≤ 2 ^ 98 := by
  obtain ⟨h1, h2, h3, h4⟩ := gnfsFactorPublicCosted_spec idealizedParams (by decide) hRSA hHyp
  exact ⟨h1, h2, h3, h4, ops_gnfsFactorIdealized_le (toBits 2048 N)⟩

/-- **Main Theorem 2 (Yield-Penalized Public-Input RSA-2048 Bound: `ops ^ 10 ≤ 2 ^ 987`):**
Under `GNFSYieldPenalizedHyp N`, `gnfsFactorYieldPenalized (toBits 2048 N)` recovers a prime factor
`d ∈ {p, q}` of `N = p * q` in `(run.ops)^10 ≤ 2 ^ 987` (`run.ops ≤ 2 ^ 98.7`) primitive 1-bit gates. -/
theorem rsa2048_factoring_yield_penalized_2_pow_98_7
    {N : Nat} (hRSA : IsRSA2048Modulus N)
    (hHyp : GNFSYieldPenalizedHyp N) :
    let run := gnfsFactorYieldPenalized (toBits 2048 N)
    let d := ofBits run.val
    1 < d ∧ d < N ∧ d ∣ N ∧
    (∃ p q : Nat, IsPrime p ∧ IsPrime q ∧ N = p * q ∧ (d = p ∨ d = q)) ∧
    run.ops ^ 10 ≤ 2 ^ 987 := by
  obtain ⟨h1, h2, h3, h4⟩ := gnfsFactorPublicCosted_spec yieldPenalizedParams (by decide) hRSA hHyp
  exact ⟨h1, h2, h3, h4, ops_gnfsFactorYieldPenalized_pow10_le (toBits 2048 N)⟩

/-- **Companion Theorem 3 (SGE-Free / Unfiltered Public-Input RSA-2048 Bound: `ops ≤ 2 ^ 101`):**
Under `GNFSUnfilteredHyp N` (`useSGE = false`), `gnfsFactorUnfiltered (toBits 2048 N)` recovers a
prime factor `d ∈ {p, q}` of `N = p * q` in at most `2 ^ 101` primitive 1-bit gates. -/
theorem rsa2048_factoring_unfiltered_2_pow_101
    {N : Nat} (hRSA : IsRSA2048Modulus N)
    (hHyp : GNFSUnfilteredHyp N) :
    let run := gnfsFactorUnfiltered (toBits 2048 N)
    let d := ofBits run.val
    1 < d ∧ d < N ∧ d ∣ N ∧
    (∃ p q : Nat, IsPrime p ∧ IsPrime q ∧ N = p * q ∧ (d = p ∨ d = q)) ∧
    run.ops ≤ 2 ^ 101 := by
  obtain ⟨h1, h2, h3, h4⟩ := gnfsFactorPublicCosted_spec unfilteredParams (by decide) hRSA hHyp
  exact ⟨h1, h2, h3, h4, ops_gnfsFactorUnfiltered_le (toBits 2048 N)⟩

end V3.MainTheorem
