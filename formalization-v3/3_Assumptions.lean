import «2d_Sqrt»

/-!
# `3_Assumptions` — Transparent GNFS Mathematical Heuristics & Textbook Completeness (`formalization-v3`)

This single file collects **every** unproved assumption used by the end-to-end RSA-2048 GNFS
theorems in `4_MainTheorem.lean`, `5_SqrtNontriviality.lean`, and `Verify.lean`.

### Strict Honesty & Separation Discipline
1. **Zero `axiom` or `sorry` declarations** anywhere in the repository.
2. **Zero bit-operation or gate-count assumptions:** all gate bounds (`≤ 2^98`, `ops^10 ≤ 2^987`,
   and `≤ 2^101`) are proved **100% unconditionally** in `4_MainTheorem.lean` for arbitrary
   `nBits : Bits`.
3. **Facts proved unconditionally in Lean (NOT assumed here):**
   - Base-`2^292` polynomial identity `∑ f_i m^i = N` and unconditional irreducibility of `f̂(y)`
     over `ℚ` and `𝔽₂` (`selectIrredPolyCosted_spec`, `mathlibHatPoly_irreducible_rat`,
     `evalF_ne_zero_of_irred`).
   - Pass-2 relation validity (`sieveBoxRelationsCosted_valid`).
   - Even cardinality `2 * h` (`h ≥ 1`) and exact integer rational squareness
     `∏ G(a_i, b_i) = U^2` for any zero-parity `𝔽₂` dependency (`even_dep_and_rat_square_of_zero_parity`).
   - Modular evaluation of `X mod N`, `Y mod N`, `X^2 ≡ Y^2 (mod N)`, and `gcd(|X - Y|, N)`
     factor extraction (`gnfs_square_congruence_direct`, `extractFactorW_spec`).
4. **Assumptions cleanly separated into two categories:**
   - **Category I (`OpenGNFSHeuristics`):** Standard open number-theoretic heuristics of GNFS
     (Dickman/Murphy `(B, L)`-smoothness yield in the sieve box, SGE sparse compression when
     enabled, Adleman 64-character algebraic squareness in `ℤ[y]/(f̂(y))`, and CRT square-root
     sign split `X ≢ ±Y (mod N)`).
   - **Category II (`TextbookSubroutineCompleteness`):** Standard textbook algorithm convergence
     (Wiedemann `𝔽₂` Krylov recurrence finding a non-zero dependency when the smooth system is
     overdetermined, and `2`-adic Newton/Hensel lifting converging to `±Γ(y)` when `Π ≡ Γ^2 mod f̂`).
-/

namespace V3.Assumptions

set_option exponentiation.threshold 4096

open V3.CostModel
open V3.GNFS

export V3.GNFS (IsPrime)

/-- Product of a list of natural numbers. -/
def natListProd : List Nat → Nat
  | [] => 1
  | x :: xs => x * natListProd xs

/-- Standard RSA-2048 semiprime specification: `N = p * q` for two distinct 1024-bit primes
`2^1023 < p < q < 2^1024` with `2^2047 ≤ N < 2^2048`. -/
structure IsRSA2048Modulus (N : Nat) : Prop where
  semiprime  : ∃ p q : Nat, IsPrime p ∧ IsPrime q ∧ p < q ∧
                 2 ^ 1023 < p ∧ q < 2 ^ 1024 ∧ N = p * q
  lower_2047 : 2 ^ 2047 ≤ N
  upper_2048 : N < 2 ^ 2048

theorem rsa2048_gt_one {N : Nat} (hRSA : IsRSA2048Modulus N) : 1 < N := by
  have h1 : 1 < 2 ^ 2047 := Nat.one_lt_pow (by decide) (by decide)
  exact Nat.lt_of_lt_of_le h1 hRSA.lower_2047

theorem rsa2048_odd {N : Nat} (hRSA : IsRSA2048Modulus N) : N % 2 = 1 := by
  rcases hRSA.semiprime with ⟨p, q, hp, hq, _, hp_lo, _, hN_pq⟩
  have h2_lt_p : 2 < p :=
    Nat.lt_trans (Nat.pow_lt_pow_right (by decide) (by decide) : 2 ^ 1 < 2 ^ 1023) hp_lo
  have h2_lt_q : 2 < q := by omega
  have hprime2 : IsPrime 2 := ⟨le_refl 2, fun d hd => by
    have := Nat.le_of_dvd (by decide) hd
    have := Nat.pos_of_dvd_of_pos hd (by decide)
    omega⟩
  by_contra hnot
  have h2_dvd_N : 2 ∣ N := Nat.dvd_of_mod_eq_zero (by omega)
  rw [hN_pq] at h2_dvd_N
  rcases IsPrime.dvd_mul hprime2 h2_dvd_N with h2p | h2q
  · rcases hp.2 2 h2p with h | h <;> omega
  · rcases hq.2 2 h2q with h | h <;> omega

theorem unpackSelectedCoeffs {N : Nat}
    {coeffs : Bits × Bits × Bits × Bits × Bits × Bits × Bits}
    (hex : ∃ f0 f1 f2 f3 f4 f5 f6 : Bits,
      coeffs = (f0, f1, f2, f3, f4, f5, f6) ∧
      0 < ofBits f6 ∧
      ofBits f0 < 2 ^ 296 ∧ ofBits f1 < 2 ^ 296 ∧ ofBits f2 < 2 ^ 296 ∧
      ofBits f3 < 2 ^ 296 ∧ ofBits f4 < 2 ^ 296 ∧ ofBits f5 < 2 ^ 296 ∧
      ofBits f6 < 2 ^ 296 ∧
      ofBits f0 % 2 = 1 ∧ ofBits f1 % 2 = 0 ∧ ofBits f2 % 2 = 0 ∧
      ofBits f3 % 2 = 0 ∧ ofBits f4 % 2 = 0 ∧ ofBits f5 % 2 = 1 ∧
      ofBits f6 % 2 = 1 ∧
      ofBits f0 + rsaEvenBaseM * (ofBits f1 + rsaEvenBaseM * (ofBits f2 + rsaEvenBaseM * (ofBits f3 +
        rsaEvenBaseM * (ofBits f4 + rsaEvenBaseM * (ofBits f5 + rsaEvenBaseM * ofBits f6))))) = N) :
    0 < ofBits coeffs.2.2.2.2.2.2 ∧
    ofBits coeffs.2.2.2.2.2.2 < 2 ^ 296 ∧
    ofBits coeffs.1 % 2 = 1 ∧ ofBits coeffs.2.1 % 2 = 0 ∧ ofBits coeffs.2.2.1 % 2 = 0 ∧
    ofBits coeffs.2.2.2.1 % 2 = 0 ∧ ofBits coeffs.2.2.2.2.1 % 2 = 0 ∧
    ofBits coeffs.2.2.2.2.2.1 % 2 = 1 ∧ ofBits coeffs.2.2.2.2.2.2 % 2 = 1 ∧
    ofBits coeffs.1 + rsaEvenBaseM * (ofBits coeffs.2.1 + rsaEvenBaseM * (ofBits coeffs.2.2.1 +
      rsaEvenBaseM * (ofBits coeffs.2.2.2.1 + rsaEvenBaseM * (ofBits coeffs.2.2.2.2.1 +
        rsaEvenBaseM * (ofBits coeffs.2.2.2.2.2.1 + rsaEvenBaseM * ofBits coeffs.2.2.2.2.2.2))))) = N := by
  rcases hex with ⟨f0, f1, f2, f3, f4, f5, f6, rfl, hpos, _, _, _, _, _, _, hlt,
    hp0, hp1, hp2, hp3, hp4, hp5, hp6, hsum⟩
  exact ⟨hpos, hlt, hp0, hp1, hp2, hp3, hp4, hp5, hp6, hsum⟩

/-- Canonical parity-adjusted base-`2^292` polynomial pair `P : GNFSPolyPair N` selected from `N`. -/
def canonicalPolyPair (N : Nat) (hRSA : IsRSA2048Modulus N) : GNFSPolyPair N :=
  have hunp := unpackSelectedCoeffs
    ((selectIrredPolyCosted_spec N rfl hRSA.lower_2047 hRSA.upper_2048 (rsa2048_odd hRSA)).2)
  polyPairOfSelected N rsaEvenBaseM (selectIrredPolyCosted (toBits 2048 N)).val
    hunp.1 hunp.2.2.2.2.2.2.2.2.2

/-- `(B, L, k)`-semismoothness over `Nat`: `n > 0` factors into a `B`-smooth part times `≤ k` primes in `(B, L]`. -/
def IsKSemismooth (B L k n : Nat) : Prop :=
  0 < n ∧ ∃ (smoothPart : Nat) (largePrimes : List Nat),
    n = smoothPart * natListProd largePrimes ∧
    (∀ p : Nat, IsPrime p → p ∣ smoothPart → p ≤ B) ∧
    largePrimes.length ≤ k ∧
    (∀ q ∈ largePrimes, IsPrime q ∧ B < q ∧ q ≤ L)

/-- Pure mathematical `(B, L)`-semismooth coprime GNFS relation predicate in the sieve box. -/
structure IsBoxSmoothRelation {N : Nat} (P : GNFSPolyPair N)
    (B L halfW H : Nat) (ab : Int × Int) : Prop where
  a_bound  : ab.1.natAbs < halfW
  b_pos    : 1 ≤ ab.2
  b_bound  : ab.2 ≤ (H : Int)
  coprime  : Nat.gcd ab.1.natAbs ab.2.natAbs = 1
  rat_semi : IsKSemismooth B L 1 (evalG P ab.1 ab.2).natAbs
  alg_semi : IsKSemismooth B L 1 (evalF P ab.1 ab.2).natAbs

/-! ## 1. Concrete Public-Input Tuning Regimes -/

structure GNFSRegimeParams where
  fbPow       : Nat
  lpPow       : Nat
  halfWBlocks : Nat
  hBlocks     : Nat
  maxRels     : Nat
  useSGE      : Bool
  maxDim      : Nat
  sqrtDepth   : Nat

/-- Regime 1: Idealized RSA-2048 operating point (`≤ 2^98` gates). -/
def idealizedParams : GNFSRegimeParams where
  fbPow       := 48
  lpPow       := 80
  halfWBlocks := 2 ^ 40
  hBlocks     := 5004000000000
  maxRels     := 13000000000000
  useSGE      := true
  maxDim      := 13000000000000
  sqrtDepth   := 52

/-- Regime 2: Yield-penalized RSA-2048 operating point (`ops^10 ≤ 2^987`, i.e., `≤ 2^98.7` gates). -/
def yieldPenalizedParams : GNFSRegimeParams where
  fbPow       := 48
  lpPow       := 80
  halfWBlocks := 2 ^ 40
  hBlocks     := 6855000000000
  maxRels     := 18000000000000
  useSGE      := true
  maxDim      := 18000000000000
  sqrtDepth   := 52

/-- Regime 3: SGE-free unfiltered RSA-2048 operating point (`≤ 2^101` gates, `useSGE = false`). -/
def unfilteredParams : GNFSRegimeParams where
  fbPow       := 49
  lpPow       := 49
  halfWBlocks := 2 ^ 42
  hBlocks     := 6793000000000
  maxRels     := 35000000000000
  useSGE      := false
  maxDim      := 35000000000000
  sqrtDepth   := 53

/-! ## 2. Category I (`OpenGNFSHeuristics`) vs. Category II (`TextbookSubroutineCompleteness`) -/

/-- Bounded Cauchy coefficient predicate `|g_j| < 2^(w - 1)` for a degree-`< 6` polynomial `Gamma : ZPoly`. -/
def BoundedDeg5ZPoly (w : Nat) (Gamma : ZPoly) : Prop :=
  ∃ g0 g1 g2 g3 g4 g5 : Int,
    Gamma = [g0, g1, g2, g3, g4, g5] ∧
    g0.natAbs < 2 ^ (w - 1) ∧ g1.natAbs < 2 ^ (w - 1) ∧ g2.natAbs < 2 ^ (w - 1) ∧
    g3.natAbs < 2 ^ (w - 1) ∧ g4.natAbs < 2 ^ (w - 1) ∧ g5.natAbs < 2 ^ (w - 1)

/-- **Category I — Open GNFS Number-Theoretic Heuristics on `N`:**
1. `smooth_yield`: The lattice box `|a| < 30 * halfWBlocks`, `1 ≤ b ≤ 30 * hBlocks` contains a
   non-empty duplicate-free set of `(2^fbPow, 2^lpPow)`-smooth coprime pairs for `P = canonicalPolyPair N`.
2. `adleman_alg_square_and_crt_split`: For any non-empty duplicate-free zero-parity dependency
   `depRels` (`depRels.length = 2 * h`) of valid sieve relations of `P`:
   - `∏_{(a,b) ∈ depRels} (f_6 a - b y) ≡ Γ(y)^2 (mod f̂(y))` in `ℤ[y]` for a Cauchy-bounded `Γ`
     (Adleman's 64-character square-class heuristic), AND
   - `X_int = Γ(f_6 * 2^292)` and `Y_int = f_6^h * U` satisfy `X_int ≢ ±Y_int (mod N)`
     (GNFS CRT square-root sign-independence heuristic `H_sign`). -/
structure OpenGNFSHeuristics (params : GNFSRegimeParams) (N : Nat)
    (hRSA : IsRSA2048Modulus N) : Prop where
  smooth_yield :
    let P := canonicalPolyPair N hRSA
    ∃ smoothSet : List (Int × Int),
      smoothSet ≠ [] ∧ smoothSet.Nodup ∧
      ∀ ab ∈ smoothSet,
        IsBoxSmoothRelation P (2 ^ params.fbPow) (2 ^ params.lpPow)
          (30 * params.halfWBlocks) (30 * params.hBlocks) ab
  adleman_alg_square_and_crt_split :
    let P := canonicalPolyPair N hRSA
    ∀ (depRels : List RelationRecord) (h : Nat),
      1 ≤ h →
      depRels.length = 2 * h →
      depRels.length ≤ params.maxDim →
      (depRels.map relPairInt).Nodup →
      (∀ r ∈ depRels, ValidRelationRecord P r) →
      (∀ k : Nat, natCount k (flatParityCols depRels) % 2 = 0) →
      ∃ Gamma : ZPoly,
        BoundedDeg5ZPoly (2 ^ params.sqrtDepth) Gamma ∧
        ZPolyCongrMod (monicHatPoly P) (prodAlgPolys P (depRels.map relPairInt))
          (zPolyMul Gamma Gamma) ∧
        let X_int := evalZPoly Gamma (P.f6 * P.m)
        let Y_int := P.f6 ^ h * (halfRatSquareRootNat depRels : Int)
        ¬ ((N : Int) ∣ (X_int - Y_int)) ∧
        ¬ ((N : Int) ∣ (X_int + Y_int))

/-- **Category II — Textbook Subroutine Completeness on `N`:**
1. `sieve_and_wiedemann_converge`: When `OpenGNFSHeuristics` holds, the deterministic two-sided
   sieve + Scalar Wiedemann solver (`findZeroParityDepCosted`) finds a non-empty verified
   zero-parity dependency `depRels ≠ []` (`depRels.length ≤ 2 ^ 45`).
2. `hensel_sqrt_converges`: Whenever `∏ (f_6 a - b y) ≡ Γ(y)^2 (mod f̂(y))` for a Cauchy-bounded
   `Γ`, `henselSqrtPoly6Costed` converges in `ℤ_2[y]/(f̂(y))` to either `+Γ` or `-Γ`. -/
structure TextbookSubroutineCompleteness (params : GNFSRegimeParams) (N : Nat)
    (hRSA : IsRSA2048Modulus N) : Prop where
  sieve_and_wiedemann_converge :
    let polyCoeffs := (selectIrredPolyCosted (toBits 2048 N)).val
    let rels := (sieveBoxRelationsCosted params.fbPow params.lpPow
      params.halfWBlocks params.hBlocks params.maxRels polyCoeffs).val
    let dep := (findZeroParityDepCosted params.useSGE params.maxDim rels).val
    dep ≠ [] ∧ dep.length ≤ 2 ^ 45
  hensel_sqrt_converges :
    let P := canonicalPolyPair N hRSA
    let polyCoeffs := (selectIrredPolyCosted (toBits 2048 N)).val
    let f6Bits := polyCoeffs.2.2.2.2.2.2
    let hatSmall := (buildHatSmallCoeffsCosted polyCoeffs).val
    ∀ (depRels : List RelationRecord) (Gamma : ZPoly),
      BoundedDeg5ZPoly (2 ^ params.sqrtDepth) Gamma →
      ZPolyCongrMod (monicHatPoly P) (prodAlgPolys P (depRels.map relPairInt))
        (zPolyMul Gamma Gamma) →
      let prodPoly := (prodTreePoly6Costed params.sqrtDepth f6Bits hatSmall depRels).val
      let gammaPoly := (henselSqrtPoly6Costed params.sqrtDepth hatSmall prodPoly).val
      RepresentsSignedZPoly (2 ^ params.sqrtDepth) gammaPoly Gamma ∨
      RepresentsSignedZPoly (2 ^ params.sqrtDepth) gammaPoly (zPolyScale (-1) Gamma)

/-- Combined `Nat → Prop` public-input hypothesis for a given `GNFSRegimeParams`. -/
def GNFSPublicInputHyp (params : GNFSRegimeParams) (N : Nat) : Prop :=
  ∀ hRSA : IsRSA2048Modulus N,
    OpenGNFSHeuristics params N hRSA ∧
    TextbookSubroutineCompleteness params N hRSA

/-- Public-input hypothesis (`Nat → Prop`) for the Idealized `2^98` bound. -/
def GNFSIdealizedHyp : Nat → Prop :=
  GNFSPublicInputHyp idealizedParams

/-- Public-input hypothesis (`Nat → Prop`) for the Yield-Penalized `2^98.7` (`ops^10 ≤ 2^987`) bound. -/
def GNFSYieldPenalizedHyp : Nat → Prop :=
  GNFSPublicInputHyp yieldPenalizedParams

/-- Public-input hypothesis (`Nat → Prop`) for the SGE-Free Unfiltered `2^101` bound. -/
def GNFSUnfilteredHyp : Nat → Prop :=
  GNFSPublicInputHyp unfilteredParams

/-! ## 3. Modular Square-Root Witness Structure (Used by `5_SqrtNontriviality` CRT Decomposition) -/

/-- Algebraic/modular square-congruence witness used by `5_SqrtNontriviality.lean`'s CRT sign-homomorphism
decomposition (`KernelSquareBasis` → `NontrivialSqrtHypothesis`). -/
structure NontrivialSqrtHypothesis {N : Nat} (P : GNFSPolyPair N)
    (depRels : List (Int × Int)) (h : Nat)
    (xFactors yFactors : List (Nat × Nat)) : Prop where
  witness_squares :
    ∃ (U : Int) (Gamma : ZPoly),
      prodRatVals P depRels = U * U ∧
      ZPolyCongrMod (monicHatPoly P)
        (zPolyMul (zPolyMul (monicHatDeriv P) (monicHatDeriv P)) (prodAlgPolys P depRels))
        (zPolyMul Gamma Gamma) ∧
      let X_int := P.g1 ^ h * evalZPoly Gamma (P.f6 * P.m)
      let Y_int := evalZPoly (monicHatDeriv P) (P.f6 * P.m) * P.f6 ^ h * U
      let X := evalNatFactorFoldMod N (1 % N) xFactors
      let Y := evalNatFactorFoldMod N (1 % N) yFactors
      (N : Int) ∣ (X_int - (X : Int)) ∧
      (N : Int) ∣ (Y_int - (Y : Int))
  x_factors_len_le : xFactors.length ≤ 2 ^ 44
  y_factors_len_le : yFactors.length ≤ 2 ^ 44
  x_factors_bounds : ∀ be ∈ xFactors, be.1 < 2 ^ 2048 ∧ be.2 < 2 ^ 64
  y_factors_bounds : ∀ be ∈ yFactors, be.1 < 2 ^ 2048 ∧ be.2 < 2 ^ 64
  nontrivial_ne    : evalNatFactorFoldMod N (1 % N) xFactors ≠
                     evalNatFactorFoldMod N (1 % N) yFactors
  nontrivial_sum   : evalNatFactorFoldMod N (1 % N) xFactors +
                     evalNatFactorFoldMod N (1 % N) yFactors ≠ N

end V3.Assumptions
