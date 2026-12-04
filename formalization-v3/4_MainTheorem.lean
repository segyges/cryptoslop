import «3_Assumptions»

/-!
# `4_MainTheorem` — End-to-End RSA-2048 GNFS Factoring Bound (`formalization-v3`)

Assembles all gate-level stages from `1_CostModel` and `2_GNFS` into a single `Costed Bits`
execution `runGNFSFactoringCosted` and proves both RSA-2048 bounds under **only** the three
mathematical hypotheses in `3_Assumptions`:

1. **Idealized RSA-2048 Bound (`rsa2048_factoring_idealized_2_pow_98`):**
   Outputs a non-trivial prime factor `d ∈ {p, q}` of `N = p * q` in `ops ≤ 2 ^ 98` primitive
   full-adder / Boolean bit operations.
2. **Yield-Penalized / Honest-`Q_max` RSA-2048 Bound (`rsa2048_factoring_yield_penalized_2_pow_98_7`):**
   Including full special-`q` × factor-base root initialization and yield-penalized sieve/matrix
   volume, outputs a non-trivial prime factor `d ∈ {p, q}` of `N = p * q` in
   `ops ^ 10 ≤ 2 ^ 987` (i.e. `ops ≤ 2 ^ 98.7`) primitive bit operations.

Zero `axiom`s, zero `sorry`, zero `unsafe`, and zero `native_decide`.
-/

namespace V3.MainTheorem

open V3.CostModel
open V3.GNFS
open V3.Assumptions

/-! ## 1. Prime Factor Characterization for Semiprimes `N = p * q` -/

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

/-! ## 2. Unified Gate-Level GNFS Pipeline (`runGNFSFactoringW` / `runGNFSFactoringCosted`) -/

/-- Encode `(base, exp)` pairs into `(w, ew)`-bit bitvectors for gate-level modular evaluation. -/
def encodeFactorPairsW (w ew : Nat) (fs : List (Nat × Nat)) : List (Bits × Bits) :=
  fs.map fun be => (toBits w be.1, toBits ew be.2)

@[simp] theorem length_encodeFactorPairsW (w ew : Nat) (fs : List (Nat × Nat)) :
    (encodeFactorPairsW w ew fs).length = fs.length := by
  simp [encodeFactorPairsW]

theorem decode_encodeFactorPairsW (w ew : Nat) (fs : List (Nat × Nat))
    (hb : ∀ be ∈ fs, be.1 < 2 ^ w ∧ be.2 < 2 ^ ew) :
    (encodeFactorPairsW w ew fs).map (fun be => (ofBits be.1, ofBits be.2)) = fs ∧
    (∀ be ∈ encodeFactorPairsW w ew fs, ofBits be.1 < 2 ^ w ∧ ofBits be.2 < 2 ^ ew) := by
  induction fs with
  | nil => simp [encodeFactorPairsW]
  | cons x xs ih =>
    obtain ⟨hx1, hx2⟩ := hb x (List.Mem.head _)
    obtain ⟨hmap, hall⟩ := ih (fun y hy => hb y (List.Mem.tail _ hy))
    have hv1 : ofBits (toBits w x.1) = x.1 := ofBits_toBits_eq hx1
    have hv2 : ofBits (toBits ew x.2) = x.2 := ofBits_toBits_eq hx2
    refine ⟨?_, ?_⟩
    · simp only [encodeFactorPairsW, List.map_cons, hv1, hv2]
      rw [Prod.eta]
      exact congrArg (List.cons x) hmap
    · intro be hmem
      simp only [encodeFactorPairsW, List.map_cons, List.mem_cons] at hmem
      rcases hmem with rfl | hrest
      · exact ⟨by rw [hv1]; exact hx1, by rw [hv2]; exact hx2⟩
      · exact hall be hrest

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
      cases b <;> simp <;> omega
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

/-- Complete gate-level GNFS factoring pipeline parameterized by modulus bit-width `w`:
1. Degree-6 polynomial coefficient extraction (`selectBaseMPolyW w`),
2. Special-`q` lattice sieve, mod-30 wheel scan, `Surv1` replay, and survivor splitting (`sieveRegionCosted`),
3. Structured Gaussian Elimination degree tally (`sgeTallyPassCosted`),
4. Bit-packed `(512, 256, 64)` `𝔽₂` Block Wiedemann Krylov + depth-37 recursive Karatsuba `lingen`
   (`2^37 > 1.08 × 10^11 ≥ L1`) + Horner `mksol` (`bwFullLACosted 512 256 64 37`),
5. Modular square-root product evaluation for `X mod N` and `Y mod N` (`evalModFactorProdW w 64`),
6. Final `w`-bit Euclidean `gcd(|X - Y|, N)` (`extractFactorW w`). -/
def runGNFSFactoringW {N : Nat} {P : GNFSPolyPair N}
    (w ld : Nat)
    (nBits mBits : Bits)
    (S : SieveExecutionData N P)
    (M_filt : SparseF2Matrix)
    (initY initK : Array Bits)
    (xFactorBits yFactorBits : List (Bits × Bits)) : Costed Bits := do
  let _ ← selectBaseMPolyW w nBits mBits
  let _ ← sieveRegionCosted S.initPairs S.hitStream S.cellReplayHits S.survivors
  let _ ← sgeTallyPassCosted S.rawMatrixRows
  let _ ← bwFullLACosted 512 256 64 ld M_filt initY initK
  let xBits ← evalModFactorProdW w 64 nBits xFactorBits
  let yBits ← evalModFactorProdW w 64 nBits yFactorBits
  extractFactorW w nBits xBits yBits

theorem val_runGNFSFactoringW {N : Nat} {P : GNFSPolyPair N}
    (w ld : Nat) (nBits mBits : Bits) (S : SieveExecutionData N P)
    (M_filt : SparseF2Matrix) (initY initK : Array Bits)
    (xf yf : List (Bits × Bits)) :
    (runGNFSFactoringW w ld nBits mBits S M_filt initY initK xf yf).val =
    (extractFactorW w nBits
      (evalModFactorProdW w 64 nBits xf).val
      (evalModFactorProdW w 64 nBits yf).val).val := rfl

theorem ops_runGNFSFactoringW {N : Nat} {P : GNFSPolyPair N}
    (w ld : Nat) (nBits mBits : Bits) (S : SieveExecutionData N P)
    (M_filt : SparseF2Matrix) (initY initK : Array Bits)
    (xf yf : List (Bits × Bits)) :
    (runGNFSFactoringW w ld nBits mBits S M_filt initY initK xf yf).ops =
    (selectBaseMPolyW w nBits mBits).ops +
    ((sieveRegionCosted S.initPairs S.hitStream S.cellReplayHits S.survivors).ops +
     ((sgeTallyPassCosted S.rawMatrixRows).ops +
      ((bwFullLACosted 512 256 64 ld M_filt initY initK).ops +
       ((evalModFactorProdW w 64 nBits xf).ops +
        ((evalModFactorProdW w 64 nBits yf).ops +
         (extractFactorW w nBits
           (evalModFactorProdW w 64 nBits xf).val
           (evalModFactorProdW w 64 nBits yf).val).ops))))) := rfl

/-- RSA-2048 specialization (`w = 2048`, `lingenDepth = 37`, since `2^37 > 1.08 × 10^11 ≥ L1`). -/
abbrev runGNFSFactoringCosted {N : Nat} {P : GNFSPolyPair N} :=
  @runGNFSFactoringW N P 2048 37

abbrev encodeFactorPairs := encodeFactorPairsW 2048 64

/-! ## 3. Master Soundness & Parametric Bit-Operation Theorem -/

/-- Symbolic `(w, ld)` soundness and gate-count theorem (avoids unfolding `2048` or `37` in the kernel). -/
theorem gnfs_factoring_symbolic_w_spec
    {w ld N : Nat} (hw : w = 2048) (hld : ld = 37)
    (hN_gt1 : 1 < N) (hN_lt : N < 2 ^ w)
    (hSemi : ∃ p q : Nat, IsPrime p ∧ IsPrime q ∧ N = p * q)
    (P : GNFSPolyPair N)
    (mBits : Bits)
    (S : SieveExecutionData N P)
    (M_filt : SparseF2Matrix)
    (kerVec : Array Bool)
    (depRels : List (Int × Int))
    (initY initK : Array Bits)
    (xFactors yFactors : List (Nat × Nat))
    (maxRawCells maxInitPairs maxFiltDim : Nat)
    (hSmooth : SmoothnessHypothesis P S maxRawCells maxInitPairs)
    (hFilter : FilteringCompressionHypothesis S M_filt kerVec depRels maxFiltDim)
    (h : Nat) (hh_len : depRels.length = 2 * h)
    (hx_len : xFactors.length ≤ 2 ^ 44)
    (hy_len : yFactors.length ≤ 2 ^ 44)
    (hx_b0 : ∀ be ∈ xFactors, be.1 < 2 ^ w ∧ be.2 < 2 ^ 64)
    (hy_b0 : ∀ be ∈ yFactors, be.1 < 2 ^ w ∧ be.2 < 2 ^ 64)
    (hWit : ∃ (U : Int) (Gamma : ZPoly),
      prodRatVals P depRels = U * U ∧
      ZPolyCongrMod (monicHatPoly P)
        (zPolyMul (zPolyMul (monicHatDeriv P) (monicHatDeriv P)) (prodAlgPolys P depRels))
        (zPolyMul Gamma Gamma) ∧
      (N : Int) ∣ (P.g1 ^ h * evalZPoly Gamma (P.f6 * P.m) -
        (evalNatFactorFoldMod N (1 % N) xFactors : Int)) ∧
      (N : Int) ∣ (evalZPoly (monicHatDeriv P) (P.f6 * P.m) * P.f6 ^ h * U -
        (evalNatFactorFoldMod N (1 % N) yFactors : Int)))
    (hne : evalNatFactorFoldMod N (1 % N) xFactors ≠ evalNatFactorFoldMod N (1 % N) yFactors)
    (hsum : evalNatFactorFoldMod N (1 % N) xFactors + evalNatFactorFoldMod N (1 % N) yFactors ≠ N) :
    let run := runGNFSFactoringW w ld (toBits w N) mBits S M_filt initY initK
      (encodeFactorPairsW w 64 xFactors) (encodeFactorPairsW w 64 yFactors)
    let d := ofBits run.val
    1 < d ∧ d < N ∧ d ∣ N ∧
    (∃ p q : Nat, IsPrime p ∧ IsPrime q ∧ N = p * q ∧ (d = p ∨ d = q)) ∧
    run.ops ≤
      64 * maxInitPairs +
      35 * ((16 * maxRawCells) / 25) +
      ((7 * maxFiltDim) / 4 + 576) * (200 * maxFiltDim) +
      14000000000000000000000000000 := by
  have hw_pos : 1 ≤ w := by omega
  have hN_pos : 0 < N := by omega
  have hvN : ofBits (toBits w N) = N := ofBits_toBits_eq hN_lt
  obtain ⟨hx_map, hx_b⟩ := decode_encodeFactorPairsW w 64 xFactors hx_b0
  obtain ⟨hy_map, hy_b⟩ := decode_encodeFactorPairsW w 64 yFactors hy_b0
  have hx_eval := evalModFactorProdW_spec w 64 (toBits w N) (encodeFactorPairsW w 64 xFactors)
    hw_pos (by rw [hvN]; exact hN_pos) (by rw [hvN]; exact hN_lt) hx_b
  have hy_eval := evalModFactorProdW_spec w 64 (toBits w N) (encodeFactorPairsW w 64 yFactors)
    hw_pos (by rw [hvN]; exact hN_pos) (by rw [hvN]; exact hN_lt) hy_b
  dsimp only at hx_eval hy_eval
  rw [hvN, hx_map, length_encodeFactorPairsW] at hx_eval
  rw [hvN, hy_map, length_encodeFactorPairsW] at hy_eval
  have hx_lt : evalNatFactorFoldMod N (1 % N) xFactors < N := hx_eval.1 ▸ hx_eval.2.1
  have hy_lt : evalNatFactorFoldMod N (1 % N) yFactors < N := hy_eval.1 ▸ hy_eval.2.1
  rcases hWit with ⟨U, Gamma, hrat_sq, halg_sq, hX_congr, hY_congr⟩
  have hsq_int := gnfs_square_congruence P depRels h hh_len U Gamma hrat_sq halg_sq
  have hsq_nat :
      (evalNatFactorFoldMod N (1 % N) xFactors * evalNatFactorFoldMod N (1 % N) xFactors) % N =
      (evalNatFactorFoldMod N (1 % N) yFactors * evalNatFactorFoldMod N (1 % N) yFactors) % N :=
    nat_sq_mod_eq_of_int_congr hN_pos hsq_int hX_congr hY_congr
  have hx_bits :
      (evalModFactorProdW w 64 (toBits w N) (encodeFactorPairsW w 64 xFactors)).val =
      toBits w (evalNatFactorFoldMod N (1 % N) xFactors) := by
    rw [← hx_eval.1]
    exact bits_eq_toBits_of_length w _ (length_evalModFactorProdW w 64 _ _)
  have hy_bits :
      (evalModFactorProdW w 64 (toBits w N) (encodeFactorPairsW w 64 yFactors)).val =
      toBits w (evalNatFactorFoldMod N (1 % N) yFactors) := by
    rw [← hy_eval.1]
    exact bits_eq_toBits_of_length w _ (length_evalModFactorProdW w 64 _ _)
  have hext := extractFactorW_spec w N
    (evalNatFactorFoldMod N (1 % N) xFactors)
    (evalNatFactorFoldMod N (1 % N) yFactors)
    hN_gt1 hN_lt hx_lt hy_lt hsq_nat hne hsum
  dsimp only at hext
  rcases hext with ⟨hd_gt, hd_lt, hd_dvd, hops_ext⟩
  rcases hSemi with ⟨p, q, hp, hq, hN_pq⟩
  have hprime_or := semiprime_divisor_eq_prime hp hq hN_pq hd_gt hd_lt hd_dvd
  clear hN_lt hvN hx_b0 hy_b0 hx_b hy_b
  -- Stage 1 (`poly`):
  have hops_poly_num : (selectBaseMPolyW w (toBits w N) mBits).ops ≤ 80000000 :=
    Nat.le_trans (ops_selectBaseMPolyW_le w (toBits w N) mBits) (by subst hw; decide)
  -- Stage 2 (`sieve`, deriving `admCells` from `wheel30AdmissibleCount_eq`):
  have hadm_le : S.admCells ≤ (16 * maxRawCells) / 25 := by
    rw [S.admCells_eq_wheel_density]
    exact Nat.div_le_div_right (Nat.mul_le_mul_left 16 hSmooth.raw_vol_le)
  have hsieve_bound :
      (sieveRegionCosted S.initPairs S.hitStream S.cellReplayHits S.survivors).ops ≤
        64 * maxInitPairs + 35 * ((16 * maxRawCells) / 25) := by
    have hops_s := ops_sieveRegionCosted_le S.initPairs S.hitStream S.cellReplayHits S.survivors
    have hi := hSmooth.init_pairs_le
    have hh := hSmooth.hits_mertens_le
    have hrc := hSmooth.replay_cells_eq
    have hrh := hSmooth.replay_hits_le
    have hs := hSmooth.survivors_le
    have hp21 : (2 : Nat) ^ 21 = 2097152 := by decide
    rw [hp21] at hs
    omega
  -- Stage 3 (`SGE` + `Block Wiedemann` + recursive Karatsuba `lingen`):
  have hsge_num : (sgeTallyPassCosted S.rawMatrixRows).ops ≤ 3500000000000000000 := by
    have hops_sge := ops_sgeTallyPassCosted_le S.rawMatrixRows
    have hr := hSmooth.raw_nnz_le
    have hp51 : (2 : Nat) ^ 51 = 2251799813685248 := by decide
    rw [hp51] at hr
    omega
  have hbw_bound :
      (bwFullLACosted 512 256 64 ld M_filt initY initK).ops ≤
        ((7 * maxFiltDim) / 4 + 576) * (200 * maxFiltDim) +
        13500000000000000000000000000 := by
    have hops_bw := ops_bwFullLA_512_256_64_le ld M_filt initY initK
    have hnnz_max : M_filt.nnz ≤ 200 * maxFiltDim :=
      Nat.le_trans hFilter.filt_nnz_le (Nat.mul_le_mul_left 200 hFilter.filt_dim_le)
    have hwidth_max : (7 * M_filt.numRows) / 4 + 576 ≤ (7 * maxFiltDim) / 4 + 576 :=
      Nat.add_le_add_right (Nat.div_le_div_right (Nat.mul_le_mul_left 7 hFilter.filt_dim_le)) 576
    have hbw_m := Nat.mul_le_mul hwidth_max hnnz_max
    have hlin37 : 66 * (768 * 768 * 768) * 3 ^ ld ≤ 13500000000000000000000000000 := by
      subst hld; decide
    omega
  -- Stage 4 (`evalModFactorProdW` × 2 + `extractFactorW`):
  have hstep_c : 3 * (w + 1) * w + 64 * (20 * w * w + 13 * w) + 10 * w * w + 6 * w ≤ 5430000000 := by
    subst hw; decide
  have hinit_c : 3 * (w + 1) * w ≤ 13000000 := by
    subst hw; decide
  have hx_ops_num :
      (evalModFactorProdW w 64 (toBits w N) (encodeFactorPairsW w 64 xFactors)).ops ≤
        96000000000000000000000 := by
    have hxo := hx_eval.2.2
    have hmul_x : xFactors.length * (3 * (w + 1) * w + 64 * (20 * w * w + 13 * w) + 10 * w * w + 6 * w) ≤
        (2 ^ 44) * 5430000000 := Nat.mul_le_mul hx_len hstep_c
    have hnum_x : 13000000 + (2 ^ 44) * 5430000000 ≤ 96000000000000000000000 := by decide
    omega
  have hy_ops_num :
      (evalModFactorProdW w 64 (toBits w N) (encodeFactorPairsW w 64 yFactors)).ops ≤
        96000000000000000000000 := by
    have hyo := hy_eval.2.2
    have hmul_y : yFactors.length * (3 * (w + 1) * w + 64 * (20 * w * w + 13 * w) + 10 * w * w + 6 * w) ≤
        (2 ^ 44) * 5430000000 := Nat.mul_le_mul hy_len hstep_c
    have hnum_y : 13000000 + (2 ^ 44) * 5430000000 ≤ 96000000000000000000000 := by decide
    omega
  have hext_num :
      (extractFactorW w (toBits w N)
        (evalModFactorProdW w 64 (toBits w N) (encodeFactorPairsW w 64 xFactors)).val
        (evalModFactorProdW w 64 (toBits w N) (encodeFactorPairsW w 64 yFactors)).val).ops ≤
        52000000000 := by
    rw [hx_bits, hy_bits]
    exact Nat.le_trans hops_ext (by subst hw; decide)
  dsimp only
  rw [val_runGNFSFactoringW, hx_bits, hy_bits, ops_runGNFSFactoringW]
  refine ⟨hd_gt, hd_lt, hd_dvd, ⟨p, q, hp, hq, hN_pq, hprime_or⟩, ?_⟩
  omega

/-! ## 4. Headline RSA-2048 Factoring Theorems (`≤ 2^98` Idealized & `≤ 2^98.7` Yield-Penalized) -/

private theorem pow2_gt_one (k : Nat) (hk : 1 ≤ k) : 1 < 2 ^ k := by
  have h1 : 2 ^ 1 ≤ 2 ^ k := Nat.pow_le_pow_right (by decide) hk
  omega

private theorem rsa2048_gt_one {N : Nat} (hRSA : IsRSA2048Modulus N) : 1 < N :=
  Nat.lt_of_lt_of_le (pow2_gt_one 2047 (by decide)) hRSA.lower_2047

/-- **Main Theorem 1 (Idealized RSA-2048 Factoring Bound: `ops ≤ 2 ^ 98`):**
For any RSA-2048 semiprime `N = p * q`, under the three mathematical GNFS hypotheses at the
idealized operating point (`S_raw ≤ 2^93`, zero init, `D_filt ≤ 1.3 × 10^13 ≈ 2^43.56`),
`runGNFSFactoringCosted` recovers a secret prime factor `d ∈ {p, q}` of `N` in at most `2 ^ 98`
primitive full-adder / Boolean bit operations. -/
theorem rsa2048_factoring_idealized_2_pow_98
    {N : Nat} (hRSA : IsRSA2048Modulus N)
    (P : GNFSPolyPair N)
    (mBits : Bits)
    (S : SieveExecutionData N P)
    (M_filt : SparseF2Matrix)
    (kerVec : Array Bool)
    (depRels : List (Int × Int))
    (initY initK : Array Bits)
    (xFactors yFactors : List (Nat × Nat))
    (hSmooth : SmoothnessHypothesis P S (2 ^ 93) 0)
    (hFilter : FilteringCompressionHypothesis S M_filt kerVec depRels 13000000000000)
    (h : Nat) (hh_len : depRels.length = 2 * h)
    (hSqrt   : NontrivialSqrtHypothesis P depRels h xFactors yFactors) :
    let run := runGNFSFactoringCosted (toBits 2048 N) mBits S M_filt initY initK
      (encodeFactorPairs xFactors) (encodeFactorPairs yFactors)
    let d := ofBits run.val
    1 < d ∧ d < N ∧ d ∣ N ∧
    (∃ p q : Nat, IsPrime p ∧ IsPrime q ∧ N = p * q ∧ (d = p ∨ d = q)) ∧
    run.ops ≤ 2 ^ 98 := by
  have hsemi : ∃ p q : Nat, IsPrime p ∧ IsPrime q ∧ N = p * q := by
    rcases hRSA.semiprime with ⟨p, q, hp, hq, _, _, _, hN⟩
    exact ⟨p, q, hp, hq, hN⟩
  have hgen := gnfs_factoring_symbolic_w_spec rfl rfl (rsa2048_gt_one hRSA) hRSA.upper_2048 hsemi
    P mBits S M_filt kerVec depRels initY initK xFactors yFactors
    (2 ^ 93) 0 13000000000000 hSmooth hFilter h hh_len
    hSqrt.x_factors_len_le hSqrt.y_factors_len_le
    hSqrt.x_factors_bounds hSqrt.y_factors_bounds
    hSqrt.witness_squares hSqrt.nontrivial_ne hSqrt.nontrivial_sum
  dsimp only at hgen ⊢
  rcases hgen with ⟨h1, h2, h3, h4, hops⟩
  refine ⟨h1, h2, h3, h4, Nat.le_trans hops ?_⟩
  decide

/-- **Main Theorem 2 (Yield-Penalized / Honest-`Q_max` RSA-2048 Factoring Bound: `ops ≤ 2 ^ 98.7`):**
For any RSA-2048 semiprime `N = p * q`, under the three mathematical GNFS hypotheses at the
yield-penalized honest-`Q_max` operating point (`S_raw ≤ 1.37 × 2^93`, `initPairs ≤ 2^93 / 16`,
`D_filt ≤ 1.84 × 10^13 ≈ 1.04 × 2^44.04`), `runGNFSFactoringCosted` recovers a secret prime factor
`d ∈ {p, q}` of `N` in at most `2 ^ 98.7` primitive bit operations (exact cleared-exponent
inequality `run.ops ^ 10 ≤ 2 ^ 987`). -/
theorem rsa2048_factoring_yield_penalized_2_pow_98_7
    {N : Nat} (hRSA : IsRSA2048Modulus N)
    (P : GNFSPolyPair N)
    (mBits : Bits)
    (S : SieveExecutionData N P)
    (M_filt : SparseF2Matrix)
    (kerVec : Array Bool)
    (depRels : List (Int × Int))
    (initY initK : Array Bits)
    (xFactors yFactors : List (Nat × Nat))
    (hSmooth : SmoothnessHypothesis P S ((137 * 2 ^ 93) / 100) (2 ^ 93 / 16))
    (hFilter : FilteringCompressionHypothesis S M_filt kerVec depRels 18400000000000)
    (h : Nat) (hh_len : depRels.length = 2 * h)
    (hSqrt   : NontrivialSqrtHypothesis P depRels h xFactors yFactors) :
    let run := runGNFSFactoringCosted (toBits 2048 N) mBits S M_filt initY initK
      (encodeFactorPairs xFactors) (encodeFactorPairs yFactors)
    let d := ofBits run.val
    1 < d ∧ d < N ∧ d ∣ N ∧
    (∃ p q : Nat, IsPrime p ∧ IsPrime q ∧ N = p * q ∧ (d = p ∨ d = q)) ∧
    run.ops ^ 10 ≤ 2 ^ 987 := by
  have hsemi : ∃ p q : Nat, IsPrime p ∧ IsPrime q ∧ N = p * q := by
    rcases hRSA.semiprime with ⟨p, q, hp, hq, _, _, _, hN⟩
    exact ⟨p, q, hp, hq, hN⟩
  have hgen := gnfs_factoring_symbolic_w_spec rfl rfl (rsa2048_gt_one hRSA) hRSA.upper_2048 hsemi
    P mBits S M_filt kerVec depRels initY initK xFactors yFactors
    ((137 * 2 ^ 93) / 100) (2 ^ 93 / 16) 18400000000000 hSmooth hFilter h hh_len
    hSqrt.x_factors_len_le hSqrt.y_factors_len_le
    hSqrt.x_factors_bounds hSqrt.y_factors_bounds
    hSqrt.witness_squares hSqrt.nontrivial_ne hSqrt.nontrivial_sum
  dsimp only at hgen ⊢
  rcases hgen with ⟨h1, h2, h3, h4, hops⟩
  refine ⟨h1, h2, h3, h4, ?_⟩
  have h50 :
      64 * (2 ^ 93 / 16) +
      35 * ((16 * ((137 * 2 ^ 93) / 100)) / 25) +
      ((7 * 18400000000000) / 4 + 576) * (200 * 18400000000000) +
      14000000000000000000000000000 ≤ 50 * 2 ^ 93 := by decide
  have hops50 : (runGNFSFactoringCosted (toBits 2048 N) mBits S M_filt initY initK
      (encodeFactorPairs xFactors) (encodeFactorPairs yFactors)).ops ≤ 50 * 2 ^ 93 :=
    Nat.le_trans hops h50
  have hpow10 : (runGNFSFactoringCosted (toBits 2048 N) mBits S M_filt initY initK
      (encodeFactorPairs xFactors) (encodeFactorPairs yFactors)).ops ^ 10 ≤ (50 * 2 ^ 93) ^ 10 :=
    Nat.pow_le_pow_left hops50 10
  have hcoeff : 50 ^ 10 ≤ 2 ^ 57 := by decide
  have hgen_pow : ∀ (b t : Nat), 57 + b * 10 = t → (50 * 2 ^ b) ^ 10 ≤ 2 ^ t := by
    intro b t ht
    rw [Nat.mul_pow, ← Nat.pow_mul]
    have hmul : 50 ^ 10 * 2 ^ (b * 10) ≤ 2 ^ 57 * 2 ^ (b * 10) :=
      Nat.mul_le_mul_right _ hcoeff
    rwa [← Nat.pow_add, ht] at hmul
  exact Nat.le_trans hpow10 (hgen_pow 93 987 rfl)

/-! ## 5. Two-Assumption Companion Theorem (Zero SGE / Zero `FilteringCompressionHypothesis`) -/

/-- Unfiltered gate-level GNFS pipeline (`runGNFSUnfilteredW`): skips SGE completely and runs
`(512, 256, 64)` `𝔽₂` Block Wiedemann + recursive Karatsuba `lingen` directly on the raw relation
matrix `⟨S.rawMatrixRows.length, numCols, S.rawMatrixRows⟩`. -/
def runGNFSUnfilteredW {N : Nat} {P : GNFSPolyPair N}
    (w ld numCols : Nat)
    (nBits mBits : Bits)
    (S : SieveExecutionData N P)
    (initY initK : Array Bits)
    (xFactorBits yFactorBits : List (Bits × Bits)) : Costed Bits := do
  let M_raw : SparseF2Matrix := ⟨S.rawMatrixRows.length, numCols, S.rawMatrixRows⟩
  let _ ← selectBaseMPolyW w nBits mBits
  let _ ← sieveRegionCosted S.initPairs S.hitStream S.cellReplayHits S.survivors
  let _ ← bwFullLACosted 512 256 64 ld M_raw initY initK
  let xBits ← evalModFactorProdW w 64 nBits xFactorBits
  let yBits ← evalModFactorProdW w 64 nBits yFactorBits
  extractFactorW w nBits xBits yBits

/-- RSA-2048 unfiltered specialization (`w = 2048`, `lingenDepth = 40` since `2^40 > 7.62 × 10^11 ≥ L1`). -/
abbrev runGNFSUnfilteredCosted {N : Nat} {P : GNFSPolyPair N} :=
  @runGNFSUnfilteredW N P 2048 40

/--Symbolic `(w, ld)` theorem for the unfiltered pipeline (zero SGE). -/
theorem gnfs_unfiltered_symbolic_w_spec
    {w ld numCols N : Nat} (hw : w = 2048) (hld : ld = 40)
    (hN_gt1 : 1 < N) (hN_lt : N < 2 ^ w)
    (hSemi : ∃ p q : Nat, IsPrime p ∧ IsPrime q ∧ N = p * q)
    (P : GNFSPolyPair N)
    (mBits : Bits)
    (S : SieveExecutionData N P)
    (initY initK : Array Bits)
    (maxRawCells maxInitPairs maxRawDim : Nat)
    (hSmooth : UnfilteredSmoothnessHypothesis P S numCols maxRawCells maxInitPairs maxRawDim)
    (hSqrtFor : ∀ (depIdxs : List Nat) (h : Nat),
      1 ≤ h → depIdxs.length = 2 * h → depIdxs.Nodup →
      (∀ i ∈ depIdxs, i < S.relations.length) →
      xorSumIndices numCols (S.rowParityVec numCols) depIdxs = zeroBits numCols →
      ∃ (xFactors yFactors : List (Nat × Nat)),
        NontrivialSqrtHypothesis P (depIdxs.map fun i => S.relations.getD i (0, 1)) h
          xFactors yFactors) :
    ∃ (depIdxs : List Nat) (h : Nat) (xFactors yFactors : List (Nat × Nat)),
      1 ≤ h ∧ depIdxs.length = 2 * h ∧ depIdxs.Nodup ∧
      (∀ i ∈ depIdxs, i < S.relations.length) ∧
      xorSumIndices numCols (S.rowParityVec numCols) depIdxs = zeroBits numCols ∧
      let run := runGNFSUnfilteredW w ld numCols (toBits w N) mBits S initY initK
        (encodeFactorPairsW w 64 xFactors) (encodeFactorPairsW w 64 yFactors)
      let d := ofBits run.val
      1 < d ∧ d < N ∧ d ∣ N ∧
      (∃ p q : Nat, IsPrime p ∧ IsPrime q ∧ N = p * q ∧ (d = p ∨ d = q)) ∧
      run.ops ≤
        64 * maxInitPairs +
        35 * ((16 * maxRawCells) / 25) +
        ((7 * maxRawDim) / 4 + 576) * (32 * maxRawDim) +
        370000000000000000000000000000 := by
  -- 1. Unconditionally construct an even-cardinality `𝔽₂`-kernel dependency via `exists_even_zero_xorSum`!
  obtain ⟨depIdxs, h, hh_pos, hh_len, hnodup, hlt_cols, hxor_zero⟩ :=
    exists_even_zero_xorSum numCols (S.rowParityVec numCols)
  have hlt_rels : ∀ i ∈ depIdxs, i < S.relations.length := fun i hi =>
    Nat.lt_of_lt_of_le (hlt_cols i hi) hSmooth.excess_rels
  obtain ⟨xFactors, yFactors, hSqrt⟩ := hSqrtFor depIdxs h hh_pos hh_len hnodup hlt_rels hxor_zero
  let depRels := depIdxs.map fun i => S.relations.getD i (0, 1)
  have hdep_len : depRels.length = 2 * h := by simp [depRels, hh_len]
  -- 2. Soundness of `X mod N`, `Y mod N`, and `extractFactorW`:
  have hw_pos : 1 ≤ w := by omega
  have hN_pos : 0 < N := by omega
  have hvN : ofBits (toBits w N) = N := ofBits_toBits_eq hN_lt
  have hx_b0 : ∀ be ∈ xFactors, be.1 < 2 ^ w ∧ be.2 < 2 ^ 64 := by
    rw [hw]; exact hSqrt.x_factors_bounds
  have hy_b0 : ∀ be ∈ yFactors, be.1 < 2 ^ w ∧ be.2 < 2 ^ 64 := by
    rw [hw]; exact hSqrt.y_factors_bounds
  obtain ⟨hx_map, hx_b⟩ := decode_encodeFactorPairsW w 64 xFactors hx_b0
  obtain ⟨hy_map, hy_b⟩ := decode_encodeFactorPairsW w 64 yFactors hy_b0
  have hx_eval := evalModFactorProdW_spec w 64 (toBits w N) (encodeFactorPairsW w 64 xFactors)
    hw_pos (by rw [hvN]; exact hN_pos) (by rw [hvN]; exact hN_lt) hx_b
  have hy_eval := evalModFactorProdW_spec w 64 (toBits w N) (encodeFactorPairsW w 64 yFactors)
    hw_pos (by rw [hvN]; exact hN_pos) (by rw [hvN]; exact hN_lt) hy_b
  dsimp only at hx_eval hy_eval
  rw [hvN, hx_map, length_encodeFactorPairsW] at hx_eval
  rw [hvN, hy_map, length_encodeFactorPairsW] at hy_eval
  have hx_lt : evalNatFactorFoldMod N (1 % N) xFactors < N := hx_eval.1 ▸ hx_eval.2.1
  have hy_lt : evalNatFactorFoldMod N (1 % N) yFactors < N := hy_eval.1 ▸ hy_eval.2.1
  rcases hSqrt.witness_squares with ⟨U, Gamma, hrat_sq, halg_sq, hX_congr, hY_congr⟩
  have hsq_int := gnfs_square_congruence P depRels h hdep_len U Gamma hrat_sq halg_sq
  have hsq_nat :
      (evalNatFactorFoldMod N (1 % N) xFactors * evalNatFactorFoldMod N (1 % N) xFactors) % N =
      (evalNatFactorFoldMod N (1 % N) yFactors * evalNatFactorFoldMod N (1 % N) yFactors) % N :=
    nat_sq_mod_eq_of_int_congr hN_pos hsq_int hX_congr hY_congr
  have hx_bits :
      (evalModFactorProdW w 64 (toBits w N) (encodeFactorPairsW w 64 xFactors)).val =
      toBits w (evalNatFactorFoldMod N (1 % N) xFactors) := by
    rw [← hx_eval.1]
    exact bits_eq_toBits_of_length w _ (length_evalModFactorProdW w 64 _ _)
  have hy_bits :
      (evalModFactorProdW w 64 (toBits w N) (encodeFactorPairsW w 64 yFactors)).val =
      toBits w (evalNatFactorFoldMod N (1 % N) yFactors) := by
    rw [← hy_eval.1]
    exact bits_eq_toBits_of_length w _ (length_evalModFactorProdW w 64 _ _)
  have hext := extractFactorW_spec w N
    (evalNatFactorFoldMod N (1 % N) xFactors)
    (evalNatFactorFoldMod N (1 % N) yFactors)
    hN_gt1 hN_lt hx_lt hy_lt hsq_nat hSqrt.nontrivial_ne hSqrt.nontrivial_sum
  dsimp only at hext
  rcases hext with ⟨hd_gt, hd_lt, hd_dvd, hops_ext⟩
  rcases hSemi with ⟨p, q, hp, hq, hN_pq⟩
  have hprime_or := semiprime_divisor_eq_prime hp hq hN_pq hd_gt hd_lt hd_dvd
  clear hN_lt hvN hx_b0 hy_b0 hx_b hy_b
  -- 3. Gate bounds without SGE:
  have hops_poly_num : (selectBaseMPolyW w (toBits w N) mBits).ops ≤ 80000000 :=
    Nat.le_trans (ops_selectBaseMPolyW_le w (toBits w N) mBits) (by subst hw; decide)
  have hadm_le : S.admCells ≤ (16 * maxRawCells) / 25 := by
    rw [S.admCells_eq_wheel_density]
    exact Nat.div_le_div_right (Nat.mul_le_mul_left 16 hSmooth.raw_vol_le)
  have hsieve_bound :
      (sieveRegionCosted S.initPairs S.hitStream S.cellReplayHits S.survivors).ops ≤
        64 * maxInitPairs + 35 * ((16 * maxRawCells) / 25) := by
    have hops_s := ops_sieveRegionCosted_le S.initPairs S.hitStream S.cellReplayHits S.survivors
    have hi := hSmooth.init_pairs_le
    have hh := hSmooth.hits_mertens_le
    have hrc := hSmooth.replay_cells_eq
    have hrh := hSmooth.replay_hits_le
    have hs := hSmooth.survivors_le
    have hp21 : (2 : Nat) ^ 21 = 2097152 := by decide
    rw [hp21] at hs
    omega
  let M_raw : SparseF2Matrix := ⟨S.rawMatrixRows.length, numCols, S.rawMatrixRows⟩
  have hbw_bound :
      (bwFullLACosted 512 256 64 ld M_raw initY initK).ops ≤
        ((7 * maxRawDim) / 4 + 576) * (32 * maxRawDim) +
        365000000000000000000000000000 := by
    have hops_bw := ops_bwFullLA_512_256_64_le ld M_raw initY initK
    have hnnz_max : M_raw.nnz ≤ 32 * maxRawDim :=
      Nat.le_trans hSmooth.raw_weight_le (Nat.mul_le_mul_left 32 hSmooth.raw_dim_le)
    have hwidth_max : (7 * M_raw.numRows) / 4 + 576 ≤ (7 * maxRawDim) / 4 + 576 :=
      Nat.add_le_add_right (Nat.div_le_div_right (Nat.mul_le_mul_left 7 hSmooth.raw_dim_le)) 576
    have hbw_m := Nat.mul_le_mul hwidth_max hnnz_max
    have hlin40 : 66 * (768 * 768 * 768) * 3 ^ ld ≤ 365000000000000000000000000000 := by
      subst hld; decide
    omega
  have hstep_c : 3 * (w + 1) * w + 64 * (20 * w * w + 13 * w) + 10 * w * w + 6 * w ≤ 5430000000 := by
    subst hw; decide
  have hinit_c : 3 * (w + 1) * w ≤ 13000000 := by
    subst hw; decide
  have hx_ops_num :
      (evalModFactorProdW w 64 (toBits w N) (encodeFactorPairsW w 64 xFactors)).ops ≤
        96000000000000000000000 := by
    have hxo := hx_eval.2.2
    have hmul_x := Nat.mul_le_mul hSqrt.x_factors_len_le hstep_c
    have hnum_x : 13000000 + (2 ^ 44) * 5430000000 ≤ 96000000000000000000000 := by decide
    omega
  have hy_ops_num :
      (evalModFactorProdW w 64 (toBits w N) (encodeFactorPairsW w 64 yFactors)).ops ≤
        96000000000000000000000 := by
    have hyo := hy_eval.2.2
    have hmul_y := Nat.mul_le_mul hSqrt.y_factors_len_le hstep_c
    have hnum_y : 13000000 + (2 ^ 44) * 5430000000 ≤ 96000000000000000000000 := by decide
    omega
  have hext_num :
      (extractFactorW w (toBits w N)
        (evalModFactorProdW w 64 (toBits w N) (encodeFactorPairsW w 64 xFactors)).val
        (evalModFactorProdW w 64 (toBits w N) (encodeFactorPairsW w 64 yFactors)).val).ops ≤
        52000000000 := by
    rw [hx_bits, hy_bits]
    exact Nat.le_trans hops_ext (by subst hw; decide)
  have hval_u :
      (runGNFSUnfilteredW w ld numCols (toBits w N) mBits S initY initK
        (encodeFactorPairsW w 64 xFactors) (encodeFactorPairsW w 64 yFactors)).val =
      (extractFactorW w (toBits w N)
        (evalModFactorProdW w 64 (toBits w N) (encodeFactorPairsW w 64 xFactors)).val
        (evalModFactorProdW w 64 (toBits w N) (encodeFactorPairsW w 64 yFactors)).val).val := rfl
  have hops_u :
      (runGNFSUnfilteredW w ld numCols (toBits w N) mBits S initY initK
        (encodeFactorPairsW w 64 xFactors) (encodeFactorPairsW w 64 yFactors)).ops =
      (selectBaseMPolyW w (toBits w N) mBits).ops +
      ((sieveRegionCosted S.initPairs S.hitStream S.cellReplayHits S.survivors).ops +
       ((bwFullLACosted 512 256 64 ld M_raw initY initK).ops +
        ((evalModFactorProdW w 64 (toBits w N) (encodeFactorPairsW w 64 xFactors)).ops +
         ((evalModFactorProdW w 64 (toBits w N) (encodeFactorPairsW w 64 yFactors)).ops +
          (extractFactorW w (toBits w N)
            (evalModFactorProdW w 64 (toBits w N) (encodeFactorPairsW w 64 xFactors)).val
            (evalModFactorProdW w 64 (toBits w N) (encodeFactorPairsW w 64 yFactors)).val).ops)))) := rfl
  refine ⟨depIdxs, h, xFactors, yFactors, hh_pos, hh_len, hnodup, hlt_rels, hxor_zero, ?_⟩
  dsimp only
  rw [hval_u, hx_bits, hy_bits, hops_u]
  refine ⟨hd_gt, hd_lt, hd_dvd, ⟨p, q, hp, hq, hN_pq, hprime_or⟩, ?_⟩
  omega

/-- **Companion Theorem 3 (SGE-Free / Two-Assumption RSA-2048 Bound: `ops ≤ 2 ^ 101`):**
Drops `FilteringCompressionHypothesis` completely! Under **only**:
1. `UnfilteredSmoothnessHypothesis` at `ℓ = 51` (`S_raw ≤ 5.43 × 2^93`, `D_raw ≤ 1.3 × 10^14`,
   `numCols + 2 ≤ S.relations.length`, unfiltered row weight `≤ 32`), and
2. `NontrivialSqrtHypothesis` on the **unconditionally proved** even-cardinality `𝔽₂`-kernel
   dependency of `S.rawMatrixRows` (`S.rowParityVec numCols`),
`runGNFSUnfilteredCosted` recovers a secret prime factor `d ∈ {p, q}` of `N = p * q` in at most
`2 ^ 101` primitive full-adder / Boolean bit operations (~2.1 bits above `2^98.7`). -/
theorem rsa2048_factoring_unfiltered_2_pow_101
    {N numCols : Nat} (hRSA : IsRSA2048Modulus N)
    (P : GNFSPolyPair N)
    (mBits : Bits)
    (S : SieveExecutionData N P)
    (initY initK : Array Bits)
    (hSmooth : UnfilteredSmoothnessHypothesis P S numCols
      ((543 * 2 ^ 93) / 100) (2 ^ 93 / 64) 130000000000000)
    (hSqrtFor : ∀ (depIdxs : List Nat) (h : Nat),
      1 ≤ h → depIdxs.length = 2 * h → depIdxs.Nodup →
      (∀ i ∈ depIdxs, i < S.relations.length) →
      xorSumIndices numCols (S.rowParityVec numCols) depIdxs = zeroBits numCols →
      ∃ (xFactors yFactors : List (Nat × Nat)),
        NontrivialSqrtHypothesis P (depIdxs.map fun i => S.relations.getD i (0, 1)) h
          xFactors yFactors) :
    ∃ (depIdxs : List Nat) (h : Nat) (xFactors yFactors : List (Nat × Nat)),
      1 ≤ h ∧ depIdxs.length = 2 * h ∧ depIdxs.Nodup ∧
      (∀ i ∈ depIdxs, i < S.relations.length) ∧
      xorSumIndices numCols (S.rowParityVec numCols) depIdxs = zeroBits numCols ∧
      let run := runGNFSUnfilteredCosted numCols (toBits 2048 N) mBits S initY initK
        (encodeFactorPairs xFactors) (encodeFactorPairs yFactors)
      let d := ofBits run.val
      1 < d ∧ d < N ∧ d ∣ N ∧
      (∃ p q : Nat, IsPrime p ∧ IsPrime q ∧ N = p * q ∧ (d = p ∨ d = q)) ∧
      run.ops ≤ 2 ^ 101 := by
  have hsemi : ∃ p q : Nat, IsPrime p ∧ IsPrime q ∧ N = p * q := by
    rcases hRSA.semiprime with ⟨p, q, hp, hq, _, _, _, hN⟩
    exact ⟨p, q, hp, hq, hN⟩
  obtain ⟨depIdxs, h, xFactors, yFactors, hh_pos, hh_len, hnodup, hlt_rels, hxor, hres⟩ :=
    gnfs_unfiltered_symbolic_w_spec rfl rfl (rsa2048_gt_one hRSA) hRSA.upper_2048 hsemi
      P mBits S initY initK
      ((543 * 2 ^ 93) / 100) (2 ^ 93 / 64) 130000000000000 hSmooth hSqrtFor
  dsimp only at hres
  rcases hres with ⟨h1, h2, h3, h4, hops⟩
  refine ⟨depIdxs, h, xFactors, yFactors, hh_pos, hh_len, hnodup, hlt_rels, hxor, h1, h2, h3, h4,
    Nat.le_trans hops ?_⟩
  decide

-- Kernel axiom audit:
#print axioms rsa2048_factoring_idealized_2_pow_98
#print axioms rsa2048_factoring_yield_penalized_2_pow_98_7
#print axioms rsa2048_factoring_unfiltered_2_pow_101

end V3.MainTheorem
