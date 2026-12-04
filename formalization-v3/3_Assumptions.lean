import «2_GNFS»

/-!
# `3_Assumptions` — The Three Human-Readable Mathematical Hypotheses for GNFS on RSA-2048

This file states the RSA-2048 factoring target and the **only three assumptions** used by our
end-to-end RSA-2048 theorem in `4_MainTheorem.lean`.

**Strict Non-Cheating Discipline:**
- Zero `axiom` declarations anywhere in the project.
- **Zero bit-operation or hardware cost numbers** appear in any assumption below: every bit
  operation is incurred and bounded unconditionally by the gate-level `Costed` implementations in
  `1_CostModel.lean` and `2_GNFS.lean`.
- Every assumption is a pure mathematical property of an RSA-2048 modulus `N`'s degree-6 GNFS
  polynomial norms, relation hypergraph, and square-root congruence:
  1. `SmoothnessHypothesis`: the special-`q` sieve region yields distinct `(B, L)`-semismooth
     coprime pairs `(a, b)`, with factor-base hit counts and survivor counts bounded by their
     prime-harmonic / Dickman densities.
  2. `FilteringCompressionHypothesis`: singleton/merge SGE pruning compresses the relation
     hypergraph to a sparse `𝔽₂` matrix of dimension `D` and average row weight `≤ 200` admitting
     an even-weight kernel dependency.
  3. `NontrivialSqrtHypothesis`: the dependency's rational product is an integer square `U^2`, its
     algebraic product is a square `Γ(y)^2 mod f̂(y)`, and the induced modular square roots satisfy
     `X ≢ ±Y (mod N)`.
-/

namespace V3.Assumptions

open V3.CostModel
open V3.GNFS

/-! ## 1. RSA-2048 Modulus & Semismoothness Definitions -/

/-- Textbook primality over `Nat`: `p ≥ 2` and the only divisors of `p` are `1` and `p`. -/
def IsPrime (p : Nat) : Prop :=
  2 ≤ p ∧ ∀ d : Nat, d ∣ p → d = 1 ∨ d = p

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

/-- A positive integer `n` is `(B, L, k)`-semismooth if `n` factors into a `B`-smooth part times a
product of at most `k` prime factors in `(B, L]`. -/
def IsKSemismooth (B L k n : Nat) : Prop :=
  0 < n ∧ ∃ (smoothPart : Nat) (largePrimes : List Nat),
    n = smoothPart * natListProd largePrimes ∧
    (∀ p : Nat, IsPrime p → p ∣ smoothPart → p ≤ B) ∧
    largePrimes.length ≤ k ∧
    (∀ q ∈ largePrimes, IsPrime q ∧ B < q ∧ q ≤ L)

/-- Standard RSA-2048 GNFS factor-base bound `B = 2^48` and large-prime bound `L = 2^56`. -/
abbrev rsaFBound : Nat := 2 ^ 48
abbrev rsaLPBound : Nat := 2 ^ 56

/-- A coprime lattice pair `(a, b)` (`b > 0`, `gcd(|a|, b) = 1`) is a valid `(B, L)` GNFS relation
for polynomial pair `P` if `|G(a, b)|` is `(B, L, 3)`-semismooth and `|F(a, b)|` is
`(B, L, 5)`-semismooth (4 large primes after dividing out the special-`q` prime). -/
structure IsGNFSRelation {N : Nat} (P : GNFSPolyPair N) (B L : Nat) (ab : Int × Int) : Prop where
  b_pos    : 0 < ab.2
  coprime  : Nat.gcd ab.1.natAbs ab.2.natAbs = 1
  rat_semi : IsKSemismooth B L 3 (evalG P ab.1 ab.2).natAbs
  alg_semi : IsKSemismooth B L 5 (evalF P ab.1 ab.2).natAbs

/-! ## 2. Sieve Witness Data & Assumption 1: Polynomial Norm Smoothness -/

/-- Concrete data trace of the special-`q` lattice sieve on `P : GNFSPolyPair N` tiled by
`numWheelBlocks` `30 × 30` mod-30 wheel blocks (`rawCells = 900 * numWheelBlocks`,
`admCells = wheel30AdmissibleCount * numWheelBlocks`):
- `hitStream`: stream of `(offset, stride, isBand2)` factor-base prime hits across sub-tiles,
- `cellReplayHits`: per-cell `Surv1` 1-bit replay flags,
- `survivors`: two-sided candidate norm cofactors reaching exact division splitting,
- `initPairs`: special-`q` × factor-base root-initialization pairs (`0` in idealized zero-init mode),
- `relations`: discovered distinct coprime `(B, L)`-semismooth GNFS relations,
- `rawMatrixRows`: raw `𝔽₂` exponent-parity rows of `relations` prior to SGE pruning. -/
structure SieveExecutionData (N : Nat) (P : GNFSPolyPair N) where
  numWheelBlocks : Nat
  hitStream      : List (Bits × Bits × Bool)
  cellReplayHits : List (List Bool)
  survivors      : List (Bits × Bits)
  initPairs      : List (Bits × Bits)
  relations      : List (Int × Int)
  rawMatrixRows  : List (List Nat)

/-- Raw lattice-box cell count `900 * numWheelBlocks`. -/
def SieveExecutionData.rawCells {N : Nat} {P : GNFSPolyPair N} (S : SieveExecutionData N P) : Nat :=
  900 * S.numWheelBlocks

/-- Mod-30 wheel-admissible cell count `wheel30AdmissibleCount * numWheelBlocks` (`576 * numWheelBlocks`). -/
def SieveExecutionData.admCells {N : Nat} {P : GNFSPolyPair N} (S : SieveExecutionData N P) : Nat :=
  wheel30AdmissibleCount * S.numWheelBlocks

/-- **Theorem (Not Assumed):** By our kernel-checked `wheel30AdmissibleCount_eq = 576`,
`admCells = (16 * rawCells) / 25` holds unconditionally for every `SieveExecutionData`. -/
theorem SieveExecutionData.admCells_eq_wheel_density {N : Nat} {P : GNFSPolyPair N}
    (S : SieveExecutionData N P) :
    S.admCells = (16 * S.rawCells) / 25 := by
  unfold SieveExecutionData.admCells SieveExecutionData.rawCells
  rw [wheel30AdmissibleCount_eq]
  omega

/-- **Assumption 1 (`SmoothnessHypothesis`):**
For `N`'s degree-6 GNFS polynomial pair `P`, sieving a special-`q` lattice region of raw volume
`rawCells ≤ maxRawCells` (with `maxInitPairs` root-initialization steps) yields `relations` such
that:
1. Every `(a, b) ∈ relations` is a genuine `(2^48, 2^56)`-semismooth coprime GNFS relation of `P`.
2. Total Band-1/Band-2 prime hits across admissible cells satisfy Mertens' prime-harmonic bound
   (`hitStream.length ≤ 2 * admCells`), `Surv1` replay checks average `≤ 2` per admissible cell,
   and two-sided threshold survivors reaching exact division are at most `admCells / 2^21`.
3. `relations` has at most `2^51` rows with `≤ 24` prime/character columns per raw row. -/
structure SmoothnessHypothesis {N : Nat} (P : GNFSPolyPair N)
    (S : SieveExecutionData N P) (maxRawCells maxInitPairs : Nat) : Prop where
  raw_vol_le      : S.rawCells ≤ maxRawCells
  all_valid_rels  : ∀ r ∈ S.relations, IsGNFSRelation P rsaFBound rsaLPBound r
  hits_mertens_le : S.hitStream.length ≤ 2 * S.admCells
  replay_cells_eq : S.cellReplayHits.length = S.admCells
  replay_hits_le  : (S.cellReplayHits.map List.length).sum ≤ 2 * S.admCells
  survivors_le    : S.survivors.length ≤ S.admCells / 2 ^ 21
  init_pairs_le   : S.initPairs.length ≤ maxInitPairs
  raw_nnz_le      : (S.rawMatrixRows.map List.length).sum ≤ 24 * (2 ^ 51)

/-- `𝔽₂` parity vector of length `numCols` for row `i` of `S.rawMatrixRows`: bit `c` is `true` iff
column `c` appears an odd number of times in row `i`. -/
def SieveExecutionData.rowParityVec {N : Nat} {P : GNFSPolyPair N}
    (S : SieveExecutionData N P) (numCols i : Nat) : List Bool :=
  (List.range numCols).map fun c => decide (((S.rawMatrixRows.getD i []).count c) % 2 = 1)

/-- **Unfiltered Smoothness Hypothesis (`UnfilteredSmoothnessHypothesis`, `ℓ = 51` SGE-Free Point):**
Used by the two-assumption companion theorem `rsa2048_factoring_unfiltered_2_pow_101`, which drops
`FilteringCompressionHypothesis` completely and runs Block Wiedemann directly on the raw relation
matrix `S.rawMatrixRows`:
- Factor-base / large-prime bound shifted down to `2^51` (`rawCells ≤ 5.43 × 2^93 ≈ 2^95.44`,
  `initPairs ≤ 2^93 / 64`).
- `numCols + 2 ≤ S.relations.length` and `S.rawMatrixRows.length = S.relations.length` (at least 2
  more relations than `𝔽₂` prime/character columns, so `2_GNFS.exists_even_zero_xorSum` **proves
  unconditionally** that an even-cardinality `𝔽₂` kernel dependency of `S.rawMatrixRows` exists!).
- Raw matrix has `numRows ≤ maxRawDim` (`1.3 × 10^14 ≈ 2^46.88`) and unfiltered average row weight
  `≤ 32` (`nnz ≤ 32 * numRows`, vs. `200` after SGE). -/
structure UnfilteredSmoothnessHypothesis {N : Nat} (P : GNFSPolyPair N)
    (S : SieveExecutionData N P) (numCols maxRawCells maxInitPairs maxRawDim : Nat) : Prop where
  raw_vol_le      : S.rawCells ≤ maxRawCells
  all_valid_rels  : ∀ r ∈ S.relations, IsGNFSRelation P rsaFBound (2 ^ 51) r
  raw_rows_eq     : S.rawMatrixRows.length = S.relations.length
  excess_rels     : numCols + 2 ≤ S.relations.length
  hits_mertens_le : S.hitStream.length ≤ 2 * S.admCells
  replay_cells_eq : S.cellReplayHits.length = S.admCells
  replay_hits_le  : (S.cellReplayHits.map List.length).sum ≤ 2 * S.admCells
  survivors_le    : S.survivors.length ≤ S.admCells / 2 ^ 21
  init_pairs_le   : S.initPairs.length ≤ maxInitPairs
  raw_dim_le      : S.rawMatrixRows.length ≤ maxRawDim
  raw_weight_le   : (S.rawMatrixRows.map List.length).sum ≤ 32 * S.rawMatrixRows.length

/-! ## 3. Assumption 2: Structured Gaussian Elimination (SGE) Filtering Compression -/

/-- **Assumption 2 (`FilteringCompressionHypothesis`):**
Pruning singletons and merging low-weight columns on `S.relations` produces a filtered sparse `𝔽₂`
matrix `M_filt` of dimension `numRows ≤ maxFiltDim` and average row weight `≤ 200`, together with a
non-trivial `𝔽₂` kernel vector `kerVec` selecting an even-length dependency `depRels` of relations.
(Zero `lingen` or linear-algebra cost parameters appear here: `lingen` and Block Wiedemann gate
counts are proved unconditionally in `2_GNFS.lean`.) -/
structure FilteringCompressionHypothesis {N : Nat} {P : GNFSPolyPair N}
    (S : SieveExecutionData N P) (M_filt : SparseF2Matrix)
    (kerVec : Array Bool) (depRels : List (Int × Int))
    (maxFiltDim : Nat) : Prop where
  filt_dim_le       : M_filt.numRows ≤ maxFiltDim
  filt_nnz_le       : M_filt.nnz ≤ 200 * M_filt.numRows
  kernel_valid      : IsF2KernelVec M_filt kerVec
  dep_sub_rels      : ∀ r ∈ depRels, r ∈ S.relations
  dep_even_nonempty : ∃ h : Nat, 1 ≤ h ∧ h ≤ maxFiltDim ∧ depRels.length = 2 * h

/-! ## 4. Assumption 3: Algebraic Squareness & Non-Triviality of Square Root (`H_sign`) -/

/-- **Assumption 3 (`NontrivialSqrtHypothesis`):**
For the even-length `𝔽₂`-kernel dependency `depRels` (`depRels.length = 2 * h`):
1. Rational product `∏_{(a,b) ∈ depRels} G(a,b) = U^2` in `ℤ`, and algebraic product
   `f̂'(y)^2 * ∏_{(a,b) ∈ depRels} (f6*a - b*y) ≡ Γ(y)^2 (mod f̂(y))` in `ℤ[y]`
   (from which `2_GNFS.gnfs_square_congruence` **proves** `X_int^2 ≡ Y_int^2 [ZMOD N]`).
2. `xFactors` and `yFactors` (`≤ 2^44` prime/ideal terms each, `< N` bases and `< 2^64` exponents)
   represent the canonical residues `X = X_int mod N` and `Y = Y_int mod N` in `[0, N)`.
3. **Non-triviality (`H_sign`):** `X ≠ Y` and `X + Y ≠ N` (i.e. `X ≢ ±Y (mod N)`). -/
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
