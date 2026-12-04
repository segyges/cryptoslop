import «4_MainTheorem»

/-!
# `5_SqrtNontriviality` — Algebraic & CRT Decomposition of GNFS Square-Root Non-Triviality

Placed at the tip of the DAG (`1_CostModel → 2_GNFS → 3_Assumptions → 4_MainTheorem → 5_SqrtNontriviality`),
this module unpacks `NontrivialSqrtHypothesis` from `3_Assumptions.lean`, proves every unconditional
ZFC component, proves why naive unconditional non-triviality is false on degenerate dependencies, and
reduces the remaining sign condition to its exact atomic CRT homomorphism core (`H_sign`,
Buhler–Lenstra–Pomerance 1993, §6 & §9):

1. **Degeneracy Obstruction (`int_sq_eq_forces_trivial_mod`):**
   Whenever a congruence of squares lifts to an equality `X_int^2 = Y_int^2` in `ℤ` (for instance on
   duplicate relations `[r, r]` or when `Γ(y)^2` requires zero reduction modulo `f̂(y)`), the modular
   residues provably satisfy `X = Y ∨ X + Y = N` (`gcd(|X - Y|, N) ∈ {1, N}`). Hence non-triviality
   cannot hold unconditionally without non-degeneracy of the mod-`p` vs. mod-`q` square-root signs.
2. **Unconditional Rational Square Formation (`rat_square_of_even_exponents`):**
   Every dependency whose rational prime exponents sum to even numbers `2 * k_j` and whose negative
   signs occur an even number of times satisfies `prodRatVals P depRels = U * U` in `ℤ`
   **unconditionally** (eliminating rational squareness as an assumption).
3. **Exact CRT Sign-Discrepancy Homomorphism (`crt_nontrivial_iff_sign_xor`, `crtDiscrepancy_pm_mul_hom`):**
   For any odd semiprime `N = p * q` (`2 < p < q` primes) and coprime congruence `(X * X) % N = (Y * Y) % N`:
   - `(X ≠ Y ∧ X + Y ≠ N)` holds **if and only if** the mod-`p` sign `p ∣ (X + Y)` and mod-`q` sign
     `q ∣ (X + Y)` disagree (`crtDiscrepancy p q X Y = true`).
   - `crtDiscrepancy p q` is invariant under `±U` / `±Γ` sign choices and is an exact `𝔽₂`-group
     homomorphism under `±`-projective multiplication of square congruences.
4. **Exact `50%` (`2^(k-1)` of `2^k`) Kernel Equidistribution & 4-to-1 CRT Fibre Contrast:**
   - Across `𝔽₂^k` (`k = 64` in Block Wiedemann), a non-trivial square root exists in the `2^k`
     kernel space **iff** at least one of the `k` basis vectors is already non-trivial, in which case
     **literally `2^(k-1)` out of `2^k` vectors (exact fraction `1/2`)** split `N = p * q`
     (`f2_hom_exists_iff_basis`, `f2_hom_exact_half`).
   - Constructive Bézout/CRT proof (`crt_four_roots_two_nontrivial`) that every coprime square
     `z = Y^2 mod N` has **4** distinct square roots in `[0, N)`, **2** trivial and **2** non-trivial
     — explaining why 4-to-1 `r^2 mod N` blinding (Dixon / Quadratic Sieve, `L[1/2]`) discharges
     non-triviality unconditionally while unblinded integer-pair GNFS (`L[1/3]`) reduces to
     `KernelCRTNonDegenerate`.
5. **Upgraded End-to-End RSA-2048 Theorems (`≤ 2^98`, `≤ 2^98.7`, and SGE-Free `≤ 2^101`):**
   Derives `NontrivialSqrtHypothesis` from `KernelSquareBasis` + `KernelCRTNonDegenerate` and chains
   directly into `4_MainTheorem`.

Zero `axiom`s, zero `sorry`, zero `unsafe`, and zero `native_decide`.
-/

namespace V3.SqrtNontriviality

open V3.CostModel
open V3.GNFS
open V3.Assumptions
open V3.MainTheorem

/-! ## 1. Elementary `Nat` / `Int` Divisibility & Primality Lemmas (Pure Lean 4 Core) -/

/-- Unsigned absolute difference `|X - Y|` on `Nat`. -/
def natAbsDiff (x y : Nat) : Nat :=
  max x y - min x y

theorem natAbsDiff_comm (x y : Nat) : natAbsDiff x y = natAbsDiff y x := by
  simp [natAbsDiff, Nat.max_comm, Nat.min_comm]

theorem natAbsDiff_eq_zero_iff (x y : Nat) : natAbsDiff x y = 0 ↔ x = y := by
  unfold natAbsDiff
  constructor
  · intro h
    by_cases hle : x ≤ y
    · rw [Nat.max_eq_right hle, Nat.min_eq_left hle] at h; omega
    · have hge : y ≤ x := by omega
      rw [Nat.max_eq_left hge, Nat.min_eq_right hge] at h; omega
  · intro h; subst h; simp

theorem dvd_of_add_mod_eq {a b m : Nat} (h : (a + b) % m = a % m) : m ∣ b := by
  have h1 := Nat.div_add_mod (a + b) m
  have h2 := Nat.div_add_mod a m
  rw [h] at h1
  have hle : a / m ≤ (a + b) / m := Nat.div_le_div_right (Nat.le_add_right a b)
  refine ⟨(a + b) / m - a / m, ?_⟩
  rw [Nat.mul_sub_left_distrib]
  omega

theorem dvd_natAbsDiff_iff_mod_eq (m x y : Nat) : m ∣ natAbsDiff x y ↔ x % m = y % m := by
  unfold natAbsDiff
  constructor
  · rintro ⟨k, hk⟩
    by_cases hle : x ≤ y
    · rw [Nat.max_eq_right hle, Nat.min_eq_left hle] at hk
      have hy : y = x + m * k := by omega
      rw [hy, Nat.add_mul_mod_self_left]
    · have hge : y ≤ x := by omega
      rw [Nat.max_eq_left hge, Nat.min_eq_right hge] at hk
      have hx : x = y + m * k := by omega
      rw [hx, Nat.add_mul_mod_self_left]
  · intro hmod
    by_cases hle : x ≤ y
    · rw [Nat.max_eq_right hle, Nat.min_eq_left hle]
      have hx : x + (y - x) = y := by omega
      rw [← hx] at hmod
      exact dvd_of_add_mod_eq hmod.symm
    · have hge : y ≤ x := by omega
      rw [Nat.max_eq_left hge, Nat.min_eq_right hge]
      have hy : y + (x - y) = x := by omega
      rw [← hy] at hmod
      exact dvd_of_add_mod_eq hmod

theorem diff_sq_dvd_of_sq_mod_eq {m x y : Nat} (h : (x * x) % m = (y * y) % m) :
    m ∣ natAbsDiff x y * (x + y) := by
  have hdvd_sq : m ∣ natAbsDiff (x * x) (y * y) :=
    (dvd_natAbsDiff_iff_mod_eq m (x * x) (y * y)).mpr h
  unfold natAbsDiff at hdvd_sq ⊢
  by_cases hle : x ≤ y
  · have hsq_le : x * x ≤ y * y := Nat.mul_le_mul hle hle
    rw [Nat.max_eq_right hsq_le, Nat.min_eq_left hsq_le] at hdvd_sq
    rw [Nat.max_eq_right hle, Nat.min_eq_left hle]
    have hid : (y - x) * (x + y) = y * y - x * x := by
      have h1 : (y - x) * (x + y) = (y - x) * x + (y - x) * y := Nat.mul_add _ _ _
      have h2 : (y - x) * x = y * x - x * x := Nat.sub_mul y x x
      have h3 : (y - x) * y = y * y - x * y := Nat.sub_mul y x y
      have h4 : y * x = x * y := Nat.mul_comm y x
      have h5 : x * y ≤ y * y := Nat.mul_le_mul_right y hle
      have h6 : x * x ≤ x * y := Nat.mul_le_mul_left x hle
      omega
    rwa [hid]
  · have hge : y ≤ x := by omega
    have hsq_ge : y * y ≤ x * x := Nat.mul_le_mul hge hge
    rw [Nat.max_eq_left hsq_ge, Nat.min_eq_right hsq_ge] at hdvd_sq
    rw [Nat.max_eq_left hge, Nat.min_eq_right hge]
    have hid : (x - y) * (x + y) = x * x - y * y := by
      have h1 : (x - y) * (x + y) = (x - y) * x + (x - y) * y := Nat.mul_add _ _ _
      have h2 : (x - y) * x = x * x - y * x := Nat.sub_mul x y x
      have h3 : (x - y) * y = x * y - y * y := Nat.sub_mul x y y
      have h4 : y * x = x * y := Nat.mul_comm y x
      have h5 : x * y ≤ x * x := Nat.mul_le_mul_left x hge
      have h6 : y * y ≤ x * y := Nat.mul_le_mul_right y hge
      omega
    rwa [hid]

/-- Euclid's Lemma for `IsPrime`. -/
theorem IsPrime.dvd_mul {p a b : Nat} (hp : IsPrime p) (hdvd : p ∣ a * b) :
    p ∣ a ∨ p ∣ b := by
  rcases hp.2 (Nat.gcd p a) (Nat.gcd_dvd_left p a) with h1 | hp_eq
  · have hcop : Nat.Coprime p a := h1
    exact Or.inr (hcop.dvd_of_dvd_mul_left hdvd)
  · exact Or.inl (hp_eq ▸ Nat.gcd_dvd_right p a)

/-- If distinct primes `p ≠ q` both divide `m`, then `p * q ∣ m`. -/
theorem distinct_primes_mul_dvd {p q m : Nat} (hp : IsPrime p) (hq : IsPrime q) (hne : p ≠ q)
    (hpm : p ∣ m) (hqm : q ∣ m) : p * q ∣ m := by
  rcases hpm with ⟨k, rfl⟩
  rcases IsPrime.dvd_mul hq hqm with hqp | hqk
  · rcases hp.2 q hqp with hq1 | hqp_eq
    · have := hq.1; omega
    · exact absurd hqp_eq.symm hne
  · rcases hqk with ⟨t, rfl⟩
    exact ⟨t, by rw [Nat.mul_assoc]⟩

/-! ## 2. Degeneracy Obstruction: Why Unconditional Non-Triviality Fails on `ℤ`-Lifted Squares -/

/-- **Degeneracy Obstruction Theorem (`int_sq_eq_forces_trivial_mod`):**
If a GNFS dependency produces integer square roots satisfying `X_int * X_int = Y_int * Y_int`
already in `ℤ` (for instance `depRels = [r, r]`, or whenever `Γ(y)^2` equals `f̂'(y)^2 * ∏ (f6*a - b*y)`
in `ℤ[y]` without wrapping modulo `f̂(y)`), then the canonical modular residues `X, Y < N` satisfy
`X = Y ∨ X + Y = N` — so `gcd(|X - Y|, N) ∈ {1, N}` is **provably trivial**. -/
theorem int_sq_eq_forces_trivial_mod {N X Y : Nat} {X_int Y_int : Int}
    (hN : 1 < N) (hX : X < N) (hY : Y < N)
    (hX_congr : (N : Int) ∣ (X_int - (X : Int)))
    (hY_congr : (N : Int) ∣ (Y_int - (Y : Int)))
    (hsq_eq : X_int * X_int = Y_int * Y_int) :
    X = Y ∨ X + Y = N := by
  have hdiff_zero : (X_int - Y_int) * (X_int + Y_int) = 0 := by
    have : (X_int - Y_int) * (X_int + Y_int) = X_int * X_int - Y_int * Y_int := by
      rw [Int.sub_mul, Int.mul_add, Int.mul_add, Int.mul_comm Y_int X_int]
      omega
    omega
  rcases Int.mul_eq_zero.mp hdiff_zero with hsub | hadd
  · have heq_int : X_int = Y_int := by omega
    have hdvd_diff : (N : Int) ∣ ((X : Int) - (Y : Int)) := by
      have h1 : (X : Int) - (Y : Int) = (Y_int - (Y : Int)) - (X_int - (X : Int)) := by omega
      rw [h1]
      exact Int.dvd_sub hY_congr hX_congr
    rcases hdvd_diff with ⟨k, hk⟩
    by_cases hkz : k = 0
    · subst hkz; omega
    · by_cases hkpos : 0 < k
      · have hge : (N : Int) ≤ (N : Int) * k := by
          have hk1 : 1 ≤ k := by omega
          have := Int.mul_le_mul_of_nonneg_left hk1 (by omega : (0 : Int) ≤ (N : Int))
          simpa using this
        omega
      · have hle : (N : Int) * k ≤ -(N : Int) := by
          have hk1 : k ≤ -1 := by omega
          have := Int.mul_le_mul_of_nonneg_left hk1 (by omega : (0 : Int) ≤ (N : Int))
          simpa using this
        omega
  · have hdvd_sum : (N : Int) ∣ ((X : Int) + (Y : Int)) := by
      have h1 : (X : Int) + (Y : Int) = -((X_int - (X : Int)) + (Y_int - (Y : Int))) := by omega
      rw [h1]
      exact Int.dvd_neg.mpr (Int.dvd_add hX_congr hY_congr)
    have hdvd_nat : N ∣ (X + Y) := by
      rcases hdvd_sum with ⟨k, hk⟩
      have hk_nn : 0 ≤ k := by
        by_cases hneg : k < 0
        · have hk1 : k ≤ -1 := by omega
          have := Int.mul_le_mul_of_nonneg_left hk1 (by omega : (0 : Int) ≤ (N : Int))
          omega
        · omega
      refine ⟨k.toNat, ?_⟩
      have hcast : ((X + Y : Nat) : Int) = ((N * k.toNat : Nat) : Int) := by
        rw [Int.natCast_mul, Int.toNat_of_nonneg hk_nn]
        omega
      exact Int.ofNat.inj hcast
    rcases hdvd_nat with ⟨m, hm⟩
    by_cases hm0 : m = 0
    · subst hm0; left; omega
    · by_cases hm1 : m = 1
      · subst hm1; right; omega
      · have hge2 : 2 * N ≤ N * m := by
          have hm2 : 2 ≤ m := by omega
          calc 2 * N = N * 2 := Nat.mul_comm 2 N
            _ ≤ N * m := Nat.mul_le_mul_left N hm2
        omega

/-! ## 3. Unconditional Rational Square Formation (`prodRatVals P depRels = U * U`) -/

/-- Product `∏_j bases[j] ^ exps[j]` over `Nat` lists. -/
def natPowProd : List Nat → List Nat → Nat
  | [], _ => 1
  | _, [] => 1
  | b :: bs, e :: es => (b ^ e) * natPowProd bs es

/-- Componentwise addition of two exponent vectors of equal length. -/
def addExpVecs : List Nat → List Nat → List Nat
  | [], _ => []
  | _, [] => []
  | a :: as, b :: bs => (a + b) :: addExpVecs as bs

theorem natPowProd_addExpVecs :
    ∀ (bases e1 e2 : List Nat),
      e1.length = bases.length → e2.length = bases.length →
      natPowProd bases (addExpVecs e1 e2) = natPowProd bases e1 * natPowProd bases e2
  | [], _, _, _, _ => by simp [natPowProd]
  | _ :: _, [], _, h1, _ => by simp at h1
  | _ :: _, _, [], _, h2 => by simp at h2
  | b :: bs, a1 :: e1, a2 :: e2, h1, h2 => by
    simp at h1 h2
    simp only [addExpVecs, natPowProd, Nat.pow_add]
    rw [natPowProd_addExpVecs bs e1 e2 h1 h2]
    -- Rearrange `(b^a1 * b^a2) * (P1 * P2) = (b^a1 * P1) * (b^a2 * P2)`:
    let x1 := b ^ a1
    let x2 := b ^ a2
    let p1 := natPowProd bs e1
    let p2 := natPowProd bs e2
    change (x1 * x2) * (p1 * p2) = (x1 * p1) * (x2 * p2)
    rw [Nat.mul_assoc x1 x2 (p1 * p2), ← Nat.mul_assoc x2 p1 p2,
        Nat.mul_comm x2 p1, Nat.mul_assoc p1 x2 p2, ← Nat.mul_assoc x1 p1 (x2 * p2)]

theorem natPowProd_double :
    ∀ (bases halfExps : List Nat),
      halfExps.length = bases.length →
      natPowProd bases (halfExps.map (2 * ·)) =
        natPowProd bases halfExps * natPowProd bases halfExps
  | [], _, _ => by simp [natPowProd]
  | _ :: _, [], h => by simp at h
  | b :: bs, k :: ks, h => by
    simp at h
    simp only [List.map_cons, natPowProd]
    have h2k : 2 * k = k + k := by omega
    rw [h2k, Nat.pow_add, natPowProd_double bs ks h]
    let x := b ^ k
    let p := natPowProd bs ks
    calc (x * x) * (p * p)
      _ = x * (x * (p * p)) := Nat.mul_assoc x x (p * p)
      _ = x * ((x * p) * p) := by rw [← Nat.mul_assoc x p p]
      _ = x * ((p * x) * p) := by rw [Nat.mul_comm x p]
      _ = x * (p * (x * p)) := by rw [Nat.mul_assoc p x p]
      _ = (x * p) * (x * p) := (Nat.mul_assoc x p (x * p)).symm

/-- Folded exponent sum across a list of exponent vectors of width `R`. -/
def sumExpMatrix (R : Nat) : List (List Nat) → List Nat
  | [] => List.replicate R 0
  | row :: rows => addExpVecs row (sumExpMatrix R rows)

theorem length_addExpVecs :
    ∀ (e1 e2 : List Nat), e1.length = e2.length → (addExpVecs e1 e2).length = e1.length
  | [], [], _ => rfl
  | [], _ :: _, h => by simp at h
  | _ :: _, [], h => by simp at h
  | _ :: as, _ :: bs, h => by simp at h; simp [addExpVecs, length_addExpVecs as bs h]

theorem length_sumExpMatrix (R : Nat) :
    ∀ (rows : List (List Nat)),
      (∀ r ∈ rows, r.length = R) → (sumExpMatrix R rows).length = R
  | [], _ => by simp [sumExpMatrix]
  | r :: rs, hr => by
    have hhead := hr r (List.Mem.head _)
    have htail := length_sumExpMatrix R rs (fun x hx => hr x (List.Mem.tail _ hx))
    simp only [sumExpMatrix]
    rw [length_addExpVecs r _ (by rw [hhead, htail]), hhead]

theorem natPowProd_replicate_zero :
    ∀ (bases : List Nat), natPowProd bases (List.replicate bases.length 0) = 1
  | [] => rfl
  | _ :: bs => by simp [List.replicate_succ, natPowProd, natPowProd_replicate_zero bs]

/-- **Unconditional Rational Square Theorem (`rat_square_of_even_exponents`):**
Whenever each relation `r_i ∈ depRels` has signed prime factorization
`evalG P r_i.1 r_i.2 = (if negs[i] then -1 else 1) * natPowProd bases expRows[i]`
with an even number of negative signs (`negs.foldl xor false = false`) and even summed prime
exponents (`sumExpMatrix bases.length expRows = halfExps.map (2 * ·)`), the rational product is
unconditionally an exact integer square:
`prodRatVals P depRels = U * U` for `U = (natPowProd bases halfExps : Int)`. -/
theorem rat_square_of_even_exponents {N : Nat} (P : GNFSPolyPair N)
    (bases halfExps : List Nat)
    (depRels : List (Int × Int))
    (negs : List Bool)
    (expRows : List (List Nat))
    (hhalf_len : halfExps.length = bases.length)
    (hlen_negs : negs.length = depRels.length)
    (hlen_rows : expRows.length = depRels.length)
    (hrow_widths : ∀ row ∈ expRows, row.length = bases.length)
    (hfact : ∀ i : Nat, i < depRels.length →
      let ab := depRels.getD i (0, 1)
      evalG P ab.1 ab.2 =
        (if negs.getD i false then (-1 : Int) else 1) *
          (natPowProd bases (expRows.getD i []) : Int))
    (heven_sign : negs.foldr xor false = false)
    (heven_exps : sumExpMatrix bases.length expRows = halfExps.map (2 * ·)) :
    let U : Int := (natPowProd bases halfExps : Int)
    prodRatVals P depRels = U * U := by
  -- First prove the general product formula before specializing to `2 * halfExps`:
  have hprod_gen :
      ∀ (rels : List (Int × Int)) (ns : List Bool) (rows : List (List Nat)),
        ns.length = rels.length →
        rows.length = rels.length →
        (∀ row ∈ rows, row.length = bases.length) →
        (∀ i : Nat, i < rels.length →
          let ab := rels.getD i (0, 1)
          evalG P ab.1 ab.2 =
            (if ns.getD i false then (-1 : Int) else 1) *
              (natPowProd bases (rows.getD i []) : Int)) →
        prodRatVals P rels =
          (if ns.foldr xor false then (-1 : Int) else 1) *
            (natPowProd bases (sumExpMatrix bases.length rows) : Int) := by
    intro rels
    induction rels with
    | nil =>
      intro ns rows hns hrows _ _
      cases ns with
      | nil =>
        cases rows with
        | nil =>
          simp [prodRatVals, sumExpMatrix, natPowProd_replicate_zero]
        | cons _ _ => simp at hrows
      | cons _ _ => simp at hns
    | cons ab rels' ih =>
      intro ns rows hns hrows hwidths hf
      cases ns with
      | nil => simp at hns
      | cons b ns' =>
        cases rows with
        | nil => simp at hrows
        | cons row rows' =>
          simp at hns hrows
          have hf0 : evalG P ab.1 ab.2 =
              (if b then (-1 : Int) else 1) * (natPowProd bases row : Int) := by
            simpa [List.getD] using hf 0 (by simp)
          have hrec := ih ns' rows' hns hrows
            (fun r hr => hwidths r (List.Mem.tail _ hr))
            (fun i hi => hf (i + 1) (by simp; omega))
          have hw0 : row.length = bases.length := hwidths row (List.Mem.head _)
          have hw_rest : (sumExpMatrix bases.length rows').length = bases.length :=
            length_sumExpMatrix bases.length rows' (fun r hr => hwidths r (List.Mem.tail _ hr))
          cases ab with
          | mk a b_coord =>
            simp only [prodRatVals, sumExpMatrix, List.foldr_cons]
            rw [hf0, hrec]
            rw [natPowProd_addExpVecs bases row _ hw0 hw_rest, Int.natCast_mul]
            let s1 : Int := if b then -1 else 1
            let s2 : Int := if ns'.foldr xor false then -1 else 1
            let s12 : Int := if xor b (ns'.foldr xor false) then -1 else 1
            have hs_mul : s1 * s2 = s12 := by
              unfold s1 s2 s12
              cases b <;> cases (ns'.foldr xor false) <;> rfl
            let p1 : Int := (natPowProd bases row : Int)
            let p2 : Int := (natPowProd bases (sumExpMatrix bases.length rows') : Int)
            change (s1 * p1) * (s2 * p2) = s12 * (p1 * p2)
            rw [Int.mul_assoc s1 p1 (s2 * p2), ← Int.mul_assoc p1 s2 p2,
                Int.mul_comm p1 s2, Int.mul_assoc s2 p1 p2, ← Int.mul_assoc s1 s2 (p1 * p2), hs_mul]
  have hmain := hprod_gen depRels negs expRows hlen_negs hlen_rows hrow_widths hfact
  rw [heven_sign, heven_exps, natPowProd_double bases halfExps hhalf_len] at hmain
  simpa [Int.natCast_mul] using hmain

/-! ## 4. Exact CRT Sign-Discrepancy Homomorphism on `μ₂(ℤ/pqℤ)` -/

/-- Mod-`p` square-root sign bit (`true` when `X ≡ -Y (mod p)`, `false` when `X ≡ +Y (mod p)`). -/
def signBitMod (p X Y : Nat) : Bool :=
  decide (p ∣ X + Y)

/-- CRT sign-discrepancy bit (`true` iff mod-`p` and mod-`q` square-root signs disagree). -/
def crtDiscrepancy (p q X Y : Nat) : Bool :=
  xor (signBitMod p X Y) (signBitMod q X Y)

/-- For an odd prime `p > 2` with `¬ p ∣ Y`, `p` cannot divide both `|X - Y|` and `X + Y`. -/
theorem odd_prime_sign_exclusive {p X Y : Nat}
    (hp : IsPrime p) (hp_odd : 2 < p) (hY_not : ¬ p ∣ Y)
    (hdvd_diff : p ∣ natAbsDiff X Y) (hdvd_sum : p ∣ X + Y) : False := by
  have hdvd_2Y : p ∣ 2 * Y := by
    unfold natAbsDiff at hdvd_diff
    by_cases hle : X ≤ Y
    · rw [Nat.max_eq_right hle, Nat.min_eq_left hle] at hdvd_diff
      have h2Y : (X + Y) - (Y - X) = 2 * X := by omega
      -- Instead use `(X + Y) + (Y - X) = 2 * Y`:
      have hsum2Y : (X + Y) + (Y - X) = 2 * Y := by omega
      rw [← hsum2Y]
      exact Nat.dvd_add hdvd_sum hdvd_diff
    · have hge : Y ≤ X := by omega
      rw [Nat.max_eq_left hge, Nat.min_eq_right hge] at hdvd_diff
      have hsub2Y : (X + Y) - (X - Y) = 2 * Y := by omega
      rw [← hsub2Y]
      exact Nat.dvd_sub hdvd_sum hdvd_diff
  rcases IsPrime.dvd_mul hp hdvd_2Y with hp2 | hpY
  · have hle2 : p ≤ 2 := Nat.le_of_dvd (by omega) hp2
    omega
  · exact hY_not hpY

/-- Over an odd prime `p > 2` with `¬ p ∣ Y` and `(X * X) % p = (Y * Y) % p`,
`signBitMod p X Y = false ↔ X % p = Y % p`, and `signBitMod p X Y = true ↔ p ∣ X + Y`. -/
theorem signBitMod_dichotomy {p X Y : Nat}
    (hp : IsPrime p) (hp_odd : 2 < p) (hY_not : ¬ p ∣ Y)
    (hsq : (X * X) % p = (Y * Y) % p) :
    (signBitMod p X Y = true ↔ p ∣ X + Y) ∧
    (signBitMod p X Y = false ↔ p ∣ natAbsDiff X Y) := by
  have hor : p ∣ natAbsDiff X Y ∨ p ∣ X + Y :=
    IsPrime.dvd_mul hp (diff_sq_dvd_of_sq_mod_eq hsq)
  refine ⟨by simp [signBitMod], ?_⟩
  constructor
  · intro hf
    have hnot_sum : ¬ p ∣ X + Y := by
      unfold signBitMod at hf
      exact of_decide_eq_false hf
    rcases hor with hd | hs
    · exact hd
    · exact absurd hs hnot_sum
  · intro hd
    unfold signBitMod
    apply decide_eq_false
    intro hs
    exact odd_prime_sign_exclusive hp hp_odd hY_not hd hs

theorem mod_factor_of_mod_mul {a b p k : Nat} (h : a % (p * k) = b % (p * k)) :
    a % p = b % p := by
  have hdvd : p * k ∣ natAbsDiff a b := (dvd_natAbsDiff_iff_mod_eq (p * k) a b).mpr h
  have hp_dvd : p ∣ natAbsDiff a b := by
    rcases hdvd with ⟨t, ht⟩
    exact ⟨k * t, by rw [← Nat.mul_assoc]; exact ht⟩
  exact (dvd_natAbsDiff_iff_mod_eq p a b).mp hp_dvd

/-- **Exact CRT Criterion for Non-Triviality (`crt_nontrivial_iff_sign_xor`):**
For any odd semiprime `N = p * q` (`2 < p`, `2 < q`, `p ≠ q` primes) and canonical residues
`X, Y < N` with `Nat.gcd Y N = 1` and `(X * X) % N = (Y * Y) % N`:
`(X ≠ Y ∧ X + Y ≠ N) ↔ crtDiscrepancy p q X Y = true`. -/
theorem crt_nontrivial_iff_sign_xor {N p q X Y : Nat}
    (hp : IsPrime p) (hq : IsPrime q) (hp_odd : 2 < p) (hq_odd : 2 < q) (hpq_ne : p ≠ q)
    (hN : N = p * q)
    (hX_lt : X < N) (hY_lt : Y < N)
    (hcop : Nat.gcd Y N = 1)
    (hsq : (X * X) % N = (Y * Y) % N) :
    (X ≠ Y ∧ X + Y ≠ N) ↔ crtDiscrepancy p q X Y = true := by
  have hp_not_Y : ¬ p ∣ Y := by
    intro hpy
    have hgp : p ∣ Nat.gcd Y N := Nat.dvd_gcd hpy ⟨q, hN⟩
    rw [hcop] at hgp
    have := Nat.le_of_dvd (by omega) hgp
    omega
  have hq_not_Y : ¬ q ∣ Y := by
    intro hqy
    have hgq : q ∣ Nat.gcd Y N := Nat.dvd_gcd hqy ⟨p, by rw [Nat.mul_comm]; exact hN⟩
    rw [hcop] at hgq
    have := Nat.le_of_dvd (by omega) hgq
    omega
  have hY_pos : 0 < Y := by
    by_cases hy0 : Y = 0
    · subst hy0; exfalso; exact hp_not_Y ⟨0, by simp⟩
    · omega
  have hsq_p : (X * X) % p = (Y * Y) % p := by
    rw [hN] at hsq; exact mod_factor_of_mod_mul hsq
  have hsq_q : (X * X) % q = (Y * Y) % q := by
    rw [hN, Nat.mul_comm p q] at hsq; exact mod_factor_of_mod_mul hsq
  have hX_pos : 0 < X := by
    by_cases hx0 : X = 0
    · subst hx0
      simp at hsq_p
      have hp_y2 : p ∣ Y * Y := Nat.dvd_of_mod_eq_zero hsq_p.symm
      rcases IsPrime.dvd_mul hp hp_y2 with h1 | h2 <;> exact absurd ‹_› hp_not_Y
    · omega
  obtain ⟨hp_t, hp_f⟩ := signBitMod_dichotomy hp hp_odd hp_not_Y hsq_p
  obtain ⟨hq_t, hq_f⟩ := signBitMod_dichotomy hq hq_odd hq_not_Y hsq_q
  -- Characterize `X = Y`:
  have hXY_eq : X = Y ↔ (signBitMod p X Y = false ∧ signBitMod q X Y = false) := by
    rw [hp_f, hq_f, ← natAbsDiff_eq_zero_iff X Y]
    constructor
    · intro hz; rw [hz]; exact ⟨⟨0, by simp⟩, ⟨0, by simp⟩⟩
    · rintro ⟨hpd, hqd⟩
      have hNd : N ∣ natAbsDiff X Y := by
        rw [hN]; exact distinct_primes_mul_dvd hp hq hpq_ne hpd hqd
      have hlt_diff : natAbsDiff X Y < N := by
        unfold natAbsDiff
        have : max X Y < N := Nat.max_lt.mpr ⟨hX_lt, hY_lt⟩
        omega
      by_cases hz : natAbsDiff X Y = 0
      · exact hz
      · have hge := Nat.le_of_dvd (by omega) hNd
        omega
  -- Characterize `X + Y = N`:
  have hXY_sum : X + Y = N ↔ (signBitMod p X Y = true ∧ signBitMod q X Y = true) := by
    rw [hp_t, hq_t]
    constructor
    · intro hs; rw [hs, hN]; exact ⟨⟨q, rfl⟩, ⟨p, Nat.mul_comm p q⟩⟩
    · rintro ⟨hps, hqs⟩
      have hNs : N ∣ X + Y := by
        rw [hN]; exact distinct_primes_mul_dvd hp hq hpq_ne hps hqs
      rcases hNs with ⟨m, hm⟩
      by_cases hm0 : m = 0
      · subst hm0; omega
      · by_cases hm1 : m = 1
        · subst hm1; omega
        · have hm2 : 2 ≤ m := by omega
          have h2N : N * 2 ≤ N * m := Nat.mul_le_mul_left N hm2
          omega
  unfold crtDiscrepancy
  cases hsp : signBitMod p X Y <;> cases hsqb : signBitMod q X Y
  · simp [hXY_eq, hsp, hsqb]
  · simp [hXY_eq, hXY_sum, hsp, hsqb]
  · simp [hXY_eq, hXY_sum, hsp, hsqb]
  · simp [hXY_sum, hsp, hsqb]

/-- Helper: over an odd prime `r > 2`, multiplicative compatibility `r ∣ natAbsDiff (X3*Y1*Y2) (X1*X2*Y3)`
implies `signBitMod r X3 Y3 = xor (signBitMod r X1 Y1) (signBitMod r X2 Y2)`. -/
theorem signBitMod_mul_pos {r X1 Y1 X2 Y2 X3 Y3 : Nat}
    (hr : IsPrime r) (hr_odd : 2 < r)
    (hY1 : ¬ r ∣ Y1) (hY2 : ¬ r ∣ Y2) (hY3 : ¬ r ∣ Y3)
    (hsq1 : (X1 * X1) % r = (Y1 * Y1) % r)
    (hsq2 : (X2 * X2) % r = (Y2 * Y2) % r)
    (hsq3 : (X3 * X3) % r = (Y3 * Y3) % r)
    (hmul : (X3 * Y1 * Y2) % r = (X1 * X2 * Y3) % r) :
    signBitMod r X3 Y3 = xor (signBitMod r X1 Y1) (signBitMod r X2 Y2) := by
  obtain ⟨ht1, hf1⟩ := signBitMod_dichotomy hr hr_odd hY1 hsq1
  obtain ⟨ht2, hf2⟩ := signBitMod_dichotomy hr hr_odd hY2 hsq2
  obtain ⟨ht3, hf3⟩ := signBitMod_dichotomy hr hr_odd hY3 hsq3
  have hY12_not : ¬ r ∣ Y1 * Y2 := fun hd => by
    rcases IsPrime.dvd_mul hr hd with h1 | h2
    · exact hY1 h1
    · exact hY2 h2
  cases hs1 : signBitMod r X1 Y1 <;> cases hs2 : signBitMod r X2 Y2
  · -- `false, false`: `X1 ≡ Y1`, `X2 ≡ Y2` → `X3 ≡ Y3`
    have hm1 : X1 % r = Y1 % r := (dvd_natAbsDiff_iff_mod_eq r X1 Y1).mp (hf1.mp hs1)
    have hm2 : X2 % r = Y2 % r := (dvd_natAbsDiff_iff_mod_eq r X2 Y2).mp (hf2.mp hs2)
    have hrhs : (X1 * X2 * Y3) % r = (Y3 * (Y1 * Y2)) % r := by
      rw [Nat.mul_mod, Nat.mul_mod X1 X2, hm1, hm2, ← Nat.mul_mod Y1 Y2, ← Nat.mul_mod,
          Nat.mul_comm (Y1 * Y2) Y3]
    have hlhs : (X3 * (Y1 * Y2)) % r = (Y3 * (Y1 * Y2)) % r := by
      rwa [← Nat.mul_assoc, hmul]
    have hdvd_prod : r ∣ natAbsDiff (X3 * (Y1 * Y2)) (Y3 * (Y1 * Y2)) :=
      (dvd_natAbsDiff_iff_mod_eq r _ _).mpr hlhs
    have hdvd_fact : natAbsDiff (X3 * (Y1 * Y2)) (Y3 * (Y1 * Y2)) =
        natAbsDiff X3 Y3 * (Y1 * Y2) := by
      unfold natAbsDiff
      by_cases hle : X3 ≤ Y3
      · have hle_m : X3 * (Y1 * Y2) ≤ Y3 * (Y1 * Y2) := Nat.mul_le_mul_right _ hle
        rw [Nat.max_eq_right hle, Nat.min_eq_left hle,
            Nat.max_eq_right hle_m, Nat.min_eq_left hle_m, Nat.sub_mul]
      · have hge : Y3 ≤ X3 := by omega
        have hge_m : Y3 * (Y1 * Y2) ≤ X3 * (Y1 * Y2) := Nat.mul_le_mul_right _ hge
        rw [Nat.max_eq_left hge, Nat.min_eq_right hge,
            Nat.max_eq_left hge_m, Nat.min_eq_right hge_m, Nat.sub_mul]
    rw [hdvd_fact] at hdvd_prod
    rcases IsPrime.dvd_mul hr hdvd_prod with hd3 | hy12
    · simp [hf3.mpr hd3]
    · exact absurd hy12 hY12_not
  · -- `false, true`: `X1 ≡ Y1`, `r ∣ X2 + Y2` → `r ∣ X3 + Y3`
    have hm1 : X1 % r = Y1 % r := (dvd_natAbsDiff_iff_mod_eq r X1 Y1).mp (hf1.mp hs1)
    have hd2 : r ∣ X2 + Y2 := ht2.mp hs2
    have hsum_mod : ((X3 + Y3) * (Y1 * Y2)) % r = 0 := by
      rw [Nat.add_mul, ← Nat.mul_assoc X3 Y1 Y2, Nat.add_mod, hmul]
      have hterm1 : (X1 * X2 * Y3) % r = (Y1 * X2 * Y3) % r := by
        rw [Nat.mul_mod (X1 * X2), Nat.mul_mod X1 X2, hm1, ← Nat.mul_mod Y1 X2, ← Nat.mul_mod]
      rw [hterm1, ← Nat.add_mod]
      rcases hd2 with ⟨k, hk⟩
      have hcomb2 : Y1 * X2 * Y3 + Y3 * (Y1 * Y2) = Y1 * Y3 * (X2 + Y2) := by
        rw [Nat.mul_add]
        have h1 : Y1 * X2 * Y3 = Y1 * Y3 * X2 := by
          rw [Nat.mul_assoc Y1 X2 Y3, Nat.mul_comm X2 Y3, ← Nat.mul_assoc]
        have h2 : Y3 * (Y1 * Y2) = Y1 * Y3 * Y2 := by
          rw [← Nat.mul_assoc Y3 Y1 Y2, Nat.mul_comm Y3 Y1]
        rw [h1, h2]
      rw [hcomb2, hk, ← Nat.mul_assoc, Nat.mul_comm _ r, Nat.mul_assoc]
      exact Nat.mul_mod_right r _
    rcases IsPrime.dvd_mul hr (Nat.dvd_of_mod_eq_zero hsum_mod) with hs3 | hy12
    · simp [ht3.mpr hs3]
    · exact absurd hy12 hY12_not
  · -- `true, false`: `r ∣ X1 + Y1`, `X2 ≡ Y2` → `r ∣ X3 + Y3`
    have hd1 : r ∣ X1 + Y1 := ht1.mp hs1
    have hm2 : X2 % r = Y2 % r := (dvd_natAbsDiff_iff_mod_eq r X2 Y2).mp (hf2.mp hs2)
    have hsum_mod : ((X3 + Y3) * (Y1 * Y2)) % r = 0 := by
      rw [Nat.add_mul, ← Nat.mul_assoc X3 Y1 Y2, Nat.add_mod, hmul]
      have hterm1 : (X1 * X2 * Y3) % r = (X1 * Y2 * Y3) % r := by
        rw [Nat.mul_mod (X1 * X2), Nat.mul_mod X1 X2, hm2, ← Nat.mul_mod X1 Y2, ← Nat.mul_mod]
      rw [hterm1, ← Nat.add_mod]
      rcases hd1 with ⟨k, hk⟩
      have hcomb : X1 * Y2 * Y3 + Y3 * (Y1 * Y2) = Y2 * Y3 * (X1 + Y1) := by
        rw [Nat.mul_add]
        have h1 : X1 * Y2 * Y3 = Y2 * Y3 * X1 := by
          rw [Nat.mul_assoc X1 Y2 Y3, Nat.mul_comm X1 (Y2 * Y3)]
        have h2 : Y3 * (Y1 * Y2) = Y2 * Y3 * Y1 := by
          rw [Nat.mul_comm Y1 Y2, ← Nat.mul_assoc Y3 Y2 Y1, Nat.mul_comm Y3 Y2]
        rw [h1, h2]
      rw [hcomb, hk, ← Nat.mul_assoc, Nat.mul_comm _ r, Nat.mul_assoc]
      exact Nat.mul_mod_right r _
    rcases IsPrime.dvd_mul hr (Nat.dvd_of_mod_eq_zero hsum_mod) with hs3 | hy12
    · simp [ht3.mpr hs3]
    · exact absurd hy12 hY12_not
  · -- `true, true`: `r ∣ X1 + Y1` and `r ∣ X2 + Y2` → `(X1 * X2) % r = (Y1 * Y2) % r` → `X3 ≡ Y3`
    have hd1 : r ∣ X1 + Y1 := ht1.mp hs1
    have hd2 : r ∣ X2 + Y2 := ht2.mp hs2
    have h12_eq : (X1 * X2) % r = (Y1 * Y2) % r := by
      have ha : (X1 * X2 + Y1 * X2) % r = 0 := by
        rw [← Nat.add_mul]
        rcases hd1 with ⟨k, hk⟩
        rw [hk, Nat.mul_assoc]
        exact Nat.mul_mod_right r _
      have hb : (Y1 * Y2 + Y1 * X2) % r = 0 := by
        rw [Nat.add_comm (Y1 * Y2), ← Nat.mul_add]
        rcases hd2 with ⟨k, hk⟩
        rw [hk, ← Nat.mul_assoc, Nat.mul_comm Y1 r, Nat.mul_assoc]
        exact Nat.mul_mod_right r _
      have heq_w : (Y1 * X2 + X1 * X2) % r = (Y1 * X2 + Y1 * Y2) % r := by
        rw [Nat.add_comm (Y1 * X2) (X1 * X2), ha, Nat.add_comm (Y1 * X2) (Y1 * Y2), hb]
      have hdvd_diff : r ∣ natAbsDiff (X1 * X2) (Y1 * Y2) := by
        unfold natAbsDiff
        by_cases hle : X1 * X2 ≤ Y1 * Y2
        · rw [Nat.max_eq_right hle, Nat.min_eq_left hle]
          have hsub : (Y1 * X2 + X1 * X2) + (Y1 * Y2 - X1 * X2) = Y1 * X2 + Y1 * Y2 := by omega
          rw [← hsub] at heq_w
          exact dvd_of_add_mod_eq heq_w.symm
        · have hge : Y1 * Y2 ≤ X1 * X2 := by omega
          rw [Nat.max_eq_left hge, Nat.min_eq_right hge]
          have hsub : (Y1 * X2 + Y1 * Y2) + (X1 * X2 - Y1 * Y2) = Y1 * X2 + X1 * X2 := by omega
          rw [← hsub] at heq_w
          exact dvd_of_add_mod_eq heq_w
      exact (dvd_natAbsDiff_iff_mod_eq r _ _).mp hdvd_diff
    have hrhs : (X1 * X2 * Y3) % r = (Y3 * (Y1 * Y2)) % r := by
      rw [Nat.mul_mod (X1 * X2) Y3, h12_eq, ← Nat.mul_mod, Nat.mul_comm (Y1 * Y2) Y3]
    have hlhs : (X3 * (Y1 * Y2)) % r = (Y3 * (Y1 * Y2)) % r := by
      rwa [← Nat.mul_assoc, hmul]
    have hdvd_prod : r ∣ natAbsDiff X3 Y3 * (Y1 * Y2) := by
      have hd := (dvd_natAbsDiff_iff_mod_eq r _ _).mpr hlhs
      have hfact : natAbsDiff (X3 * (Y1 * Y2)) (Y3 * (Y1 * Y2)) =
          natAbsDiff X3 Y3 * (Y1 * Y2) := by
        unfold natAbsDiff
        by_cases hle : X3 ≤ Y3
        · have hle_m : X3 * (Y1 * Y2) ≤ Y3 * (Y1 * Y2) := Nat.mul_le_mul_right _ hle
          rw [Nat.max_eq_right hle, Nat.min_eq_left hle,
              Nat.max_eq_right hle_m, Nat.min_eq_left hle_m, Nat.sub_mul]
        · have hge : Y3 ≤ X3 := by omega
          have hge_m : Y3 * (Y1 * Y2) ≤ X3 * (Y1 * Y2) := Nat.mul_le_mul_right _ hge
          rw [Nat.max_eq_left hge, Nat.min_eq_right hge,
              Nat.max_eq_left hge_m, Nat.min_eq_right hge_m, Nat.sub_mul]
      rwa [hfact] at hd
    rcases IsPrime.dvd_mul hr hdvd_prod with hd3 | hy12
    · simp [hf3.mpr hd3]
    · exact absurd hy12 hY12_not

/-- Negated-sign helper: if `r ∣ X3*Y1*Y2 + X1*X2*Y3`, then `signBitMod r X3 Y3` flips! -/
theorem signBitMod_mul_neg {r X1 Y1 X2 Y2 X3 Y3 : Nat}
    (hr : IsPrime r) (hr_odd : 2 < r)
    (hY1 : ¬ r ∣ Y1) (hY2 : ¬ r ∣ Y2) (hY3 : ¬ r ∣ Y3)
    (hsq1 : (X1 * X1) % r = (Y1 * Y1) % r)
    (hsq2 : (X2 * X2) % r = (Y2 * Y2) % r)
    (hsq3 : (X3 * X3) % r = (Y3 * Y3) % r)
    (hmul_neg : r ∣ X3 * Y1 * Y2 + X1 * X2 * Y3) :
    signBitMod r X3 Y3 = !(xor (signBitMod r X1 Y1) (signBitMod r X2 Y2)) := by
  -- Replace `X3` with `X3' := r - (X3 % r)` so `(X3' * Y1 * Y2) % r = (X1 * X2 * Y3) % r`:
  let X3' : Nat := r - (X3 % r)
  have hrmod_lt : X3 % r < r := Nat.mod_lt X3 (by omega)
  have hsum_r : X3' + X3 % r = r := by unfold X3'; omega
  have hsum_dvd : r ∣ X3' + X3 := by
    have hdiv := Nat.div_add_mod X3 r
    refine ⟨X3 / r + 1, ?_⟩
    rw [Nat.mul_add, Nat.mul_one]
    omega
  -- `(X3' * X3') % r = (Y3 * Y3) % r`:
  have hsq3' : (X3' * X3') % r = (Y3 * Y3) % r := by
    have hdiff_dvd : r ∣ (X3' + X3) * natAbsDiff X3' X3 := by
      rcases hsum_dvd with ⟨k, hk⟩
      exact ⟨k * natAbsDiff X3' X3, by rw [hk, Nat.mul_assoc]⟩
    have hsq_eq : (X3' * X3') % r = (X3 * X3) % r := by
      apply (dvd_natAbsDiff_iff_mod_eq r _ _).mp
      unfold natAbsDiff at hdiff_dvd ⊢
      by_cases hle : X3' ≤ X3
      · have hsq_le : X3' * X3' ≤ X3 * X3 := Nat.mul_le_mul hle hle
        rw [Nat.max_eq_right hle, Nat.min_eq_left hle] at hdiff_dvd
        rw [Nat.max_eq_right hsq_le, Nat.min_eq_left hsq_le]
        have hid : (X3' + X3) * (X3 - X3') = X3 * X3 - X3' * X3' := by
          rw [Nat.mul_comm (X3' + X3), Nat.add_comm X3' X3]
          have h1 := Nat.mul_add (X3 - X3') X3 X3'
          have h2 := Nat.sub_mul X3 X3' X3
          have h3 := Nat.sub_mul X3 X3' X3'
          have h4 := Nat.mul_comm X3' X3
          have h5 := Nat.mul_le_mul_left X3 hle
          have h6 := Nat.mul_le_mul_right X3' hle
          omega
        rwa [← hid]
      · have hge : X3 ≤ X3' := by omega
        have hsq_ge : X3 * X3 ≤ X3' * X3' := Nat.mul_le_mul hge hge
        rw [Nat.max_eq_left hge, Nat.min_eq_right hge] at hdiff_dvd
        rw [Nat.max_eq_left hsq_ge, Nat.min_eq_right hsq_ge]
        have hid : (X3' + X3) * (X3' - X3) = X3' * X3' - X3 * X3 := by
          rw [Nat.mul_comm (X3' + X3)]
          have h1 := Nat.mul_add (X3' - X3) X3' X3
          have h2 := Nat.sub_mul X3' X3 X3'
          have h3 := Nat.sub_mul X3' X3 X3
          have h4 := Nat.mul_comm X3 X3'
          have h5 := Nat.mul_le_mul_left X3' hge
          have h6 := Nat.mul_le_mul_right X3 hge
          omega
        rwa [← hid]
    exact hsq_eq.trans hsq3
  -- `(X3' * Y1 * Y2) % r = (X1 * X2 * Y3) % r`:
  have hmul_pos : (X3' * Y1 * Y2) % r = (X1 * X2 * Y3) % r := by
    have ha : (X3 * Y1 * Y2 + X3' * Y1 * Y2) % r = 0 := by
      have hc : X3 * Y1 * Y2 + X3' * Y1 * Y2 = (X3' + X3) * (Y1 * Y2) := by
        rw [Nat.add_comm X3', Nat.add_mul, ← Nat.mul_assoc, ← Nat.mul_assoc]
      rcases hsum_dvd with ⟨k, hk⟩
      rw [hc, hk, Nat.mul_assoc]
      exact Nat.mul_mod_right r _
    have hb : (X3 * Y1 * Y2 + X1 * X2 * Y3) % r = 0 := Nat.mod_eq_zero_of_dvd hmul_neg
    have heq_w : (X3 * Y1 * Y2 + X3' * Y1 * Y2) % r = (X3 * Y1 * Y2 + X1 * X2 * Y3) % r :=
      ha.trans hb.symm
    apply (dvd_natAbsDiff_iff_mod_eq r _ _).mp
    unfold natAbsDiff
    by_cases hle : X3' * Y1 * Y2 ≤ X1 * X2 * Y3
    · rw [Nat.max_eq_right hle, Nat.min_eq_left hle]
      have hs : (X3 * Y1 * Y2 + X3' * Y1 * Y2) + (X1 * X2 * Y3 - X3' * Y1 * Y2) =
          X3 * Y1 * Y2 + X1 * X2 * Y3 := by omega
      rw [← hs] at heq_w
      exact dvd_of_add_mod_eq heq_w.symm
    · have hge : X1 * X2 * Y3 ≤ X3' * Y1 * Y2 := by omega
      rw [Nat.max_eq_left hge, Nat.min_eq_right hge]
      have hs : (X3 * Y1 * Y2 + X1 * X2 * Y3) + (X3' * Y1 * Y2 - X1 * X2 * Y3) =
          X3 * Y1 * Y2 + X3' * Y1 * Y2 := by omega
      rw [← hs] at heq_w
      exact dvd_of_add_mod_eq heq_w
  have hpos := signBitMod_mul_pos hr hr_odd hY1 hY2 hY3 hsq1 hsq2 hsq3' hmul_pos
  -- Show `signBitMod r X3 Y3 = !(signBitMod r X3' Y3)`:
  obtain ⟨ht3, hf3⟩ := signBitMod_dichotomy hr hr_odd hY3 hsq3
  obtain ⟨ht3', hf3'⟩ := signBitMod_dichotomy hr hr_odd hY3 hsq3'
  have hflip : signBitMod r X3 Y3 = !(signBitMod r X3' Y3) := by
    cases hs3' : signBitMod r X3' Y3
    · -- `X3' ≡ Y3 (mod r)` → `r ∣ X3 + Y3`
      have hm3' : X3' % r = Y3 % r := (dvd_natAbsDiff_iff_mod_eq r X3' Y3).mp (hf3'.mp hs3')
      have hdvd_s3 : r ∣ X3 + Y3 := by
        apply Nat.dvd_of_mod_eq_zero
        rw [Nat.add_mod X3 Y3, ← hm3', ← Nat.add_mod, Nat.add_comm X3 X3']
        exact Nat.mod_eq_zero_of_dvd hsum_dvd
      simp [ht3.mpr hdvd_s3]
    · -- `r ∣ X3' + Y3` and `r ∣ X3' + X3` → `X3 % r = Y3 % r` → `signBitMod r X3 Y3 = false`
      have hd3' : r ∣ X3' + Y3 := ht3'.mp hs3'
      have heq_w : (X3' + X3) % r = (X3' + Y3) % r :=
        (Nat.mod_eq_zero_of_dvd hsum_dvd).trans (Nat.mod_eq_zero_of_dvd hd3').symm
      have hdvd_d3 : r ∣ natAbsDiff X3 Y3 := by
        unfold natAbsDiff
        by_cases hle : X3 ≤ Y3
        · rw [Nat.max_eq_right hle, Nat.min_eq_left hle]
          have hs : (X3' + X3) + (Y3 - X3) = X3' + Y3 := by omega
          rw [← hs] at heq_w
          exact dvd_of_add_mod_eq heq_w.symm
        · have hge : Y3 ≤ X3 := by omega
          rw [Nat.max_eq_left hge, Nat.min_eq_right hge]
          have hs : (X3' + Y3) + (X3 - Y3) = X3' + X3 := by omega
          rw [← hs] at heq_w
          exact dvd_of_add_mod_eq heq_w
      simp [hf3.mpr hdvd_d3]
  rw [hflip, hpos]

/-- **Exact `𝔽₂`-Group Homomorphism & `±`-Choice Invariance (`crtDiscrepancy_pm_mul_hom`):**
For any odd semiprime `N = p * q`, if three coprime congruences of squares `(X1, Y1), (X2, Y2), (X3, Y3)`
satisfy **either** `(X3 * Y1 * Y2) % N = (X1 * X2 * Y3) % N` **or** `N ∣ X3 * Y1 * Y2 + X1 * X2 * Y3`
(reflecting the `±1` choice ambiguity of rational/algebraic square roots `±U` and `±Γ`), then
`crtDiscrepancy p q X3 Y3 = xor (crtDiscrepancy p q X1 Y1) (crtDiscrepancy p q X2 Y2)`. -/
theorem crtDiscrepancy_pm_mul_hom {N p q X1 Y1 X2 Y2 X3 Y3 : Nat}
    (hp : IsPrime p) (hq : IsPrime q) (hp_odd : 2 < p) (hq_odd : 2 < q)
    (hN : N = p * q)
    (hcop1 : Nat.gcd Y1 N = 1) (hcop2 : Nat.gcd Y2 N = 1) (hcop3 : Nat.gcd Y3 N = 1)
    (hsq1 : (X1 * X1) % N = (Y1 * Y1) % N)
    (hsq2 : (X2 * X2) % N = (Y2 * Y2) % N)
    (hsq3 : (X3 * X3) % N = (Y3 * Y3) % N)
    (hpm : (X3 * Y1 * Y2) % N = (X1 * X2 * Y3) % N ∨ N ∣ X3 * Y1 * Y2 + X1 * X2 * Y3) :
    crtDiscrepancy p q X3 Y3 =
      xor (crtDiscrepancy p q X1 Y1) (crtDiscrepancy p q X2 Y2) := by
  have not_dvd_p : ∀ {Y}, Nat.gcd Y N = 1 → ¬ p ∣ Y := by
    intro Y hc hpy
    have hgp : p ∣ Nat.gcd Y N := Nat.dvd_gcd hpy ⟨q, hN⟩
    rw [hc] at hgp; have := Nat.le_of_dvd (by omega) hgp; omega
  have not_dvd_q : ∀ {Y}, Nat.gcd Y N = 1 → ¬ q ∣ Y := by
    intro Y hc hqy
    have hgq : q ∣ Nat.gcd Y N := Nat.dvd_gcd hqy ⟨p, by rw [Nat.mul_comm]; exact hN⟩
    rw [hc] at hgq; have := Nat.le_of_dvd (by omega) hgq; omega
  have hsq1p : (X1 * X1) % p = (Y1 * Y1) % p := mod_factor_of_mod_mul (hN ▸ hsq1)
  have hsq2p : (X2 * X2) % p = (Y2 * Y2) % p := mod_factor_of_mod_mul (hN ▸ hsq2)
  have hsq3p : (X3 * X3) % p = (Y3 * Y3) % p := mod_factor_of_mod_mul (hN ▸ hsq3)
  have hsq1q : (X1 * X1) % q = (Y1 * Y1) % q :=
    mod_factor_of_mod_mul ((Nat.mul_comm p q ▸ hN) ▸ hsq1)
  have hsq2q : (X2 * X2) % q = (Y2 * Y2) % q :=
    mod_factor_of_mod_mul ((Nat.mul_comm p q ▸ hN) ▸ hsq2)
  have hsq3q : (X3 * X3) % q = (Y3 * Y3) % q :=
    mod_factor_of_mod_mul ((Nat.mul_comm p q ▸ hN) ▸ hsq3)
  rcases hpm with hpos | hneg
  · have hp_hom := signBitMod_mul_pos hp hp_odd
      (not_dvd_p hcop1) (not_dvd_p hcop2) (not_dvd_p hcop3) hsq1p hsq2p hsq3p
      (mod_factor_of_mod_mul (hN ▸ hpos))
    have hq_hom := signBitMod_mul_pos hq hq_odd
      (not_dvd_q hcop1) (not_dvd_q hcop2) (not_dvd_q hcop3) hsq1q hsq2q hsq3q
      (mod_factor_of_mod_mul ((Nat.mul_comm p q ▸ hN) ▸ hpos))
    unfold crtDiscrepancy
    rw [hp_hom, hq_hom]
    cases signBitMod p X1 Y1 <;> cases signBitMod p X2 Y2 <;>
      cases signBitMod q X1 Y1 <;> cases signBitMod q X2 Y2 <;> rfl
  · rcases hneg with ⟨t, ht⟩
    have hp_neg : p ∣ X3 * Y1 * Y2 + X1 * X2 * Y3 :=
      ⟨q * t, by rw [← Nat.mul_assoc, ← hN]; exact ht⟩
    have hq_neg : q ∣ X3 * Y1 * Y2 + X1 * X2 * Y3 :=
      ⟨p * t, by rw [← Nat.mul_assoc, Nat.mul_comm q p, ← hN]; exact ht⟩
    have hp_hom := signBitMod_mul_neg hp hp_odd
      (not_dvd_p hcop1) (not_dvd_p hcop2) (not_dvd_p hcop3) hsq1p hsq2p hsq3p hp_neg
    have hq_hom := signBitMod_mul_neg hq hq_odd
      (not_dvd_q hcop1) (not_dvd_q hcop2) (not_dvd_q hcop3) hsq1q hsq2q hsq3q hq_neg
    unfold crtDiscrepancy
    rw [hp_hom, hq_hom]
    cases signBitMod p X1 Y1 <;> cases signBitMod p X2 Y2 <;>
      cases signBitMod q X1 Y1 <;> cases signBitMod q X2 Y2 <;> rfl

/-! ## 5. Exact `50%` (`2^(k-1)` out of `2^k`) Kernel Equidistribution & 4-to-1 CRT Fibre Theorem -/

/-- Enumerate all `2^k` bit-vectors of length `k` over `𝔽₂`. -/
def allBitVecs : Nat → List (List Bool)
  | 0 => [[]]
  | k + 1 => (allBitVecs k).map (false :: ·) ++ (allBitVecs k).map (true :: ·)

/-- `j`-th standard basis vector `e_j` of length `k` over `𝔽₂`. -/
def basisBitVec : Nat → Nat → List Bool
  | 0, _ => []
  | k + 1, 0 => true :: zeroBits k
  | k + 1, j + 1 => false :: basisBitVec k j

@[simp] theorem length_allBitVecs (k : Nat) : (allBitVecs k).length = 2 ^ k := by
  induction k with
  | zero => rfl
  | succ k ih =>
    simp [allBitVecs, ih, Nat.pow_succ]
    omega

theorem mem_allBitVecs_length {k : Nat} {v : List Bool} (h : v ∈ allBitVecs k) :
    v.length = k := by
  induction k generalizing v with
  | zero => simp [allBitVecs] at h; subst h; rfl
  | succ k ih =>
    simp [allBitVecs] at h
    rcases h with ⟨w, hw, rfl⟩ | ⟨w, hw, rfl⟩ <;> simp [ih hw]

theorem basisBitVec_mem_allBitVecs (k j : Nat) (hj : j < k) :
    basisBitVec k j ∈ allBitVecs k := by
  induction k generalizing j with
  | zero => omega
  | succ k ih =>
    cases j with
    | zero =>
      simp only [basisBitVec, allBitVecs, List.mem_append, List.mem_map]
      right
      refine ⟨zeroBits k, ?_, rfl⟩
      clear hj ih
      induction k with
      | zero => simp [zeroBits, allBitVecs]
      | succ m ihm =>
        simp only [zeroBits, List.replicate_succ, allBitVecs, List.mem_append, List.mem_map]
        left
        exact ⟨zeroBits m, ihm, rfl⟩
    | succ j' =>
      simp only [basisBitVec, allBitVecs, List.mem_append, List.mem_map]
      left
      exact ⟨basisBitVec k j', ih j' (by omega), rfl⟩

theorem length_basisBitVec (k j : Nat) : (basisBitVec k j).length = k := by
  induction k generalizing j with
  | zero => rfl
  | succ k ih =>
    cases j <;> simp [basisBitVec, ih]

theorem filter_compl_sum {α : Type} (p : α → Bool) (xs : List α) :
    (xs.filter p).length + (xs.filter fun x => !(p x)).length = xs.length := by
  induction xs with
  | nil => rfl
  | cons x xs ih =>
    cases hp : p x <;> simp [List.filter, hp] <;> omega

/-- **Basis Reduction & Exact `1/2` Kernel Equidistribution (`f2_hom_exists_iff_basis`, `f2_hom_exact_half`):**
For any `𝔽₂`-linear functional `χ : List Bool → Bool` on `𝔽₂^k`:
1. `∃ v ∈ allBitVecs k, χ v = true` **if and only if** `∃ j < k, χ (basisBitVec k j) = true`.
2. Whenever `∃ v ∈ allBitVecs k, χ v = true`, **literally `2^(k-1)` out of `2^k` vectors**
   (`2 * nontrivialCount = 2 ^ k`, exact density `1/2`) satisfy `χ v = true`. -/
theorem f2_hom_exists_iff_basis (k : Nat) (χ : List Bool → Bool)
    (hzero : χ (zeroBits k) = false)
    (hhom : ∀ u v, u.length = k → v.length = k → χ (xorBoolList u v) = xor (χ u) (χ v)) :
    (∃ v ∈ allBitVecs k, χ v = true) ↔ (∃ j : Nat, j < k ∧ χ (basisBitVec k j) = true) := by
  constructor
  · intro ⟨v, hv_mem, hv_true⟩
    induction k generalizing v χ with
    | zero =>
      simp [allBitVecs] at hv_mem
      subst hv_mem
      simp [zeroBits] at hzero
      rw [hzero] at hv_true; contradiction
    | succ k ih =>
      simp [allBitVecs] at hv_mem
      let χ' : List Bool → Bool := fun w => χ (false :: w)
      have hzero' : χ' (zeroBits k) = false := by
        simpa [χ', zeroBits, List.replicate_succ] using hzero
      have hhom' : ∀ u w, u.length = k → w.length = k →
          χ' (xorBoolList u w) = xor (χ' u) (χ' w) := by
        intro u w hu hw
        have hf : false :: xorBoolList u w = xorBoolList (false :: u) (false :: w) := rfl
        rw [show χ' (xorBoolList u w) = χ (false :: xorBoolList u w) from rfl, hf]
        exact hhom (false :: u) (false :: w) (by simp [hu]) (by simp [hw])
      rcases hv_mem with ⟨w, hw_mem, rfl⟩ | ⟨w, hw_mem, rfl⟩
      · obtain ⟨j, hj_lt, hj_true⟩ := ih χ' hzero' hhom' w hw_mem hv_true
        exact ⟨j + 1, by omega, hj_true⟩
      · by_cases he0 : χ (true :: zeroBits k) = true
        · exact ⟨0, by omega, he0⟩
        · have he0_f : χ (true :: zeroBits k) = false := by
            cases h : χ (true :: zeroBits k) with
            | false => rfl
            | true => exact absurd h he0
          have hw_len := mem_allBitVecs_length hw_mem
          have hsplit : (true :: w) = xorBoolList (true :: zeroBits k) (false :: w) := by
            simp [xorBoolList, xorBoolList_zero_left k w hw_len]
          rw [hsplit, hhom _ _ (by simp) (by simp [hw_len]), he0_f, Bool.false_xor] at hv_true
          obtain ⟨j, hj_lt, hj_true⟩ := ih χ' hzero' hhom' w hw_mem hv_true
          exact ⟨j + 1, by omega, hj_true⟩
  · rintro ⟨j, hj_lt, hj_true⟩
    exact ⟨basisBitVec k j, basisBitVec_mem_allBitVecs k j hj_lt, hj_true⟩

theorem f2_hom_exact_half (k : Nat) (χ : List Bool → Bool)
    (hzero : χ (zeroBits k) = false)
    (hhom : ∀ u v, u.length = k → v.length = k → χ (xorBoolList u v) = xor (χ u) (χ v))
    (hex : ∃ v ∈ allBitVecs k, χ v = true) :
    2 * ((allBitVecs k).filter χ).length = 2 ^ k := by
  induction k generalizing χ with
  | zero =>
    rcases hex with ⟨v, hv_m, hv_t⟩
    simp [allBitVecs] at hv_m
    subst hv_m
    simp [zeroBits] at hzero
    rw [hzero] at hv_t; contradiction
  | succ k ih =>
    let χ' : List Bool → Bool := fun w => χ (false :: w)
    have hzero' : χ' (zeroBits k) = false := by
      simpa [χ', zeroBits, List.replicate_succ] using hzero
    have hhom' : ∀ u w, u.length = k → w.length = k →
        χ' (xorBoolList u w) = xor (χ' u) (χ' w) := by
      intro u w hu hw
      exact hhom (false :: u) (false :: w) (by simp [hu]) (by simp [hw])
    have htrue_decomp : ∀ w ∈ allBitVecs k,
        χ (true :: w) = xor (χ (true :: zeroBits k)) (χ' w) := by
      intro w hw
      have hw_len := mem_allBitVecs_length hw
      have hsplit : (true :: w) = xorBoolList (true :: zeroBits k) (false :: w) := by
        simp [xorBoolList, xorBoolList_zero_left k w hw_len]
      rw [hsplit]
      exact hhom _ _ (by simp) (by simp [hw_len])
    have hfilter_map_eq :
        ∀ (f : List Bool → List Bool) (p q : List Bool → Bool),
          (∀ w ∈ allBitVecs k, p (f w) = q w) →
          (((allBitVecs k).map f).filter p).length = ((allBitVecs k).filter q).length := by
      intro f p q hpq
      have hgen : ∀ (L : List (List Bool)), (∀ w ∈ L, p (f w) = q w) →
          ((L.map f).filter p).length = (L.filter q).length := by
        intro L
        induction L with
        | nil => intro _; rfl
        | cons x xs ihL =>
          intro hL
          have hx := hL x (List.Mem.head _)
          have hxs := ihL (fun y hy => hL y (List.Mem.tail _ hy))
          simp only [List.map_cons, List.filter, hx]
          cases q x <;> simp [hxs]
      exact hgen (allBitVecs k) hpq
    simp only [allBitVecs, List.filter_append, List.length_append]
    rw [hfilter_map_eq (false :: ·) χ χ' (fun _ _ => rfl)]
    by_cases hb0 : χ (true :: zeroBits k) = true
    · rw [hfilter_map_eq (true :: ·) χ (fun w => !(χ' w))
        (fun w hw => by rw [htrue_decomp w hw, hb0]; simp)]
      rw [filter_compl_sum χ' (allBitVecs k), length_allBitVecs, Nat.pow_succ]
      omega
    · have hb0_f : χ (true :: zeroBits k) = false := by
        cases h : χ (true :: zeroBits k) with
        | false => rfl
        | true => exact absurd h hb0
      rw [hfilter_map_eq (true :: ·) χ χ'
        (fun w hw => by rw [htrue_decomp w hw, hb0_f, Bool.false_xor])]
      -- Extract `∃ w ∈ allBitVecs k, χ' w = true` from `hex`:
      have hex' : ∃ w ∈ allBitVecs k, χ' w = true := by
        rcases hex with ⟨v, hv_m, hv_t⟩
        simp [allBitVecs] at hv_m
        rcases hv_m with ⟨w, hw_m, rfl⟩ | ⟨w, hw_m, rfl⟩
        · exact ⟨w, hw_m, hv_t⟩
        · rw [htrue_decomp w hw_m, hb0_f, Bool.false_xor] at hv_t
          exact ⟨w, hw_m, hv_t⟩
      have hih := ih χ' hzero' hhom' hex'
      rw [Nat.pow_succ]
      omega

/-- Constructive Extended Euclidean Algorithm over `Nat → Nat → Int × Int`. -/
def extGcd : Nat → Nat → Int × Int
  | 0, _ => (0, 1)
  | a + 1, b =>
    let uv := extGcd (b % (a + 1)) (a + 1)
    (uv.2 - (b / (a + 1) : Int) * uv.1, uv.1)
termination_by a _ => a
decreasing_by
  exact Nat.mod_lt b (Nat.succ_pos a)

theorem extGcd_spec (a b : Nat) :
    (a : Int) * (extGcd a b).1 + (b : Int) * (extGcd a b).2 = (Nat.gcd a b : Int) := by
  induction a using Nat.strongRecOn generalizing b with
  | ind a ih =>
    cases a with
    | zero =>
      simp [extGcd, Nat.gcd_zero_left]
    | succ a' =>
      have hlt : b % (a' + 1) < a' + 1 := Nat.mod_lt b (Nat.succ_pos a')
      have hrec := ih (b % (a' + 1)) hlt (a' + 1)
      rw [extGcd]
      dsimp only
      rw [Nat.gcd_succ]
      rw [← hrec]
      let u := (extGcd (b % (a' + 1)) (a' + 1)).1
      let v := (extGcd (b % (a' + 1)) (a' + 1)).2
      have hdiv_nat := Nat.div_add_mod b (a' + 1)
      have hdiv_int : ((a' + 1 : Nat) : Int) * (b / (a' + 1) : Int) + (b % (a' + 1) : Int) = (b : Int) := by
        exact_mod_cast hdiv_nat
      change ((a' + 1 : Nat) : Int) * (v - (b / (a' + 1) : Int) * u) + (b : Int) * u =
        (b % (a' + 1) : Int) * u + ((a' + 1 : Nat) : Int) * v
      rw [Int.mul_sub, ← Int.mul_assoc ((a' + 1 : Nat) : Int) (b / (a' + 1) : Int) u]
      have hrem : (b : Int) * u - ((a' + 1 : Nat) : Int) * (b / (a' + 1) : Int) * u =
          (b % (a' + 1) : Int) * u := by
        rw [← Int.sub_mul]
        have hb_sub : (b : Int) - ((a' + 1 : Nat) : Int) * (b / (a' + 1) : Int) = (b % (a' + 1) : Int) := by
          omega
        rw [hb_sub]
      omega

/-- **Dixon / Quadratic-Sieve 4-to-1 CRT Fibre Theorem (`crt_four_roots_two_nontrivial`):**
For any odd semiprime `N = p * q` (`2 < p`, `2 < q`, `p ≠ q` primes) and **every** coprime
residue `Y < N` (`Nat.gcd Y N = 1`), there exist **4 pairwise distinct** square roots
`[r0, r1, r2, r3]` in `[0, N)` of `(Y * Y) % N`, of which **literally 2** (`r0 = Y`, `r1 = N - Y`)
are trivial and **literally 2** (`r2`, `r3`) satisfy `r ≠ Y ∧ r + Y ≠ N`.
Consequently, any algorithm blinded via `z = r^2 mod N` (Dixon / QS) succeeds with unconditional
probability `2 / 4 = 1 / 2`, whereas unblinded integer-pair GNFS requires `KernelCRTNonDegenerate`. -/
theorem crt_four_roots_two_nontrivial {N p q Y : Nat}
    (hp : IsPrime p) (hq : IsPrime q) (hp_odd : 2 < p) (hq_odd : 2 < q) (hpq_ne : p ≠ q)
    (hN : N = p * q) (hY_lt : Y < N) (hcop : Nat.gcd Y N = 1) :
    ∃ r0 r1 r2 r3 : Nat,
      r0 < N ∧ r1 < N ∧ r2 < N ∧ r3 < N ∧
      r0 ≠ r1 ∧ r0 ≠ r2 ∧ r0 ≠ r3 ∧ r1 ≠ r2 ∧ r1 ≠ r3 ∧ r2 ≠ r3 ∧
      (r0 * r0) % N = (Y * Y) % N ∧
      (r1 * r1) % N = (Y * Y) % N ∧
      (r2 * r2) % N = (Y * Y) % N ∧
      (r3 * r3) % N = (Y * Y) % N ∧
      (r0 = Y ∨ r0 + Y = N) ∧
      (r1 = Y ∨ r1 + Y = N) ∧
      (r2 ≠ Y ∧ r2 + Y ≠ N) ∧
      (r3 ≠ Y ∧ r3 + Y ≠ N) := by
  have hN_pos : 0 < N := by rw [hN]; exact Nat.mul_pos (by omega) (by omega)
  have hp_not_Y : ¬ p ∣ Y := by
    intro hpy
    have hgp : p ∣ Nat.gcd Y N := Nat.dvd_gcd hpy ⟨q, hN⟩
    rw [hcop] at hgp; have := Nat.le_of_dvd (by omega) hgp; omega
  have hq_not_Y : ¬ q ∣ Y := by
    intro hqy
    have hgq : q ∣ Nat.gcd Y N := Nat.dvd_gcd hqy ⟨p, by rw [Nat.mul_comm]; exact hN⟩
    rw [hcop] at hgq; have := Nat.le_of_dvd (by omega) hgq; omega
  have hY_pos : 0 < Y := by
    by_cases hy0 : Y = 0
    · subst hy0; exfalso; exact hp_not_Y ⟨0, by simp⟩
    · omega
  -- Constructive Bézout `p * u + q * v = 1`:
  have hpq_gcd : Nat.gcd p q = 1 := by
    rcases hp.2 (Nat.gcd p q) (Nat.gcd_dvd_left p q) with h1 | hpeq
    · exact h1
    · have hqp : p ∣ q := hpeq ▸ Nat.gcd_dvd_right p q
      rcases hq.2 p hqp with hp1 | hpq_eq
      · omega
      · exact absurd hpq_eq hpq_ne
  have hbez := extGcd_spec p q
  rw [hpq_gcd] at hbez
  let u := (extGcd p q).1
  let v := (extGcd p q).2
  -- Define integer CRT twist `W_int := q * v * Y - p * u * Y`:
  -- Notice `W_int - Y = (q * v - 1) * Y = -p * u * Y` (`≡ +Y mod p`)
  -- and `W_int + Y = (q * v + 1 - p * u) * Y = (2 * q * v) * Y`? Wait:
  -- `W_int + Y = (q * v - p * u + 1) * Y = 2 * q * v * Y` (`≡ -Y mod q`)!
  let W_int : Int := (q : Int) * v * (Y : Int) - (p : Int) * u * (Y : Int)
  let r2_int : Int := W_int % (N : Int)
  have hN_int_pos : (0 : Int) < (N : Int) := by omega
  have hr2_nn : 0 ≤ r2_int := Int.emod_nonneg W_int (by omega)
  have hr2_lt_int : r2_int < (N : Int) := Int.emod_lt_of_pos W_int hN_int_pos
  let r2 : Nat := r2_int.toNat
  have hr2_cast : (r2 : Int) = r2_int := Int.toNat_of_nonneg hr2_nn
  have hr2_lt : r2 < N := by
    have : (r2 : Int) < (N : Int) := by rw [hr2_cast]; exact hr2_lt_int
    omega
  -- Show `(N : Int) ∣ (W_int - r2)`:
  have hW_r2 : (N : Int) ∣ (W_int - (r2 : Int)) := by
    rw [hr2_cast]
    refine ⟨W_int / (N : Int), ?_⟩
    have := Int.mul_ediv_add_emod W_int (N : Int)
    omega
  -- Show `(p : Int) ∣ (r2 - Y)` and `(q : Int) ∣ (r2 + Y)`:
  have hp_r2_sub : (p : Int) ∣ ((r2 : Int) - (Y : Int)) := by
    have hW_sub : W_int - (Y : Int) = (p : Int) * (-(2 * u * (Y : Int))) := by
      have h1 : (q : Int) * v = 1 - (p : Int) * u := by
        change (q : Int) * (extGcd p q).2 = 1 - (p : Int) * (extGcd p q).1
        omega
      unfold W_int
      rw [h1, Int.sub_mul, Int.one_mul]
      have : (Y : Int) - (p : Int) * u * (Y : Int) - (p : Int) * u * (Y : Int) - (Y : Int) =
          (p : Int) * (-(2 * u * (Y : Int))) := by
        rw [Int.mul_neg]
        have h2 : (p : Int) * (2 * u * (Y : Int)) =
            (p : Int) * u * (Y : Int) + (p : Int) * u * (Y : Int) := by
          have : (2 : Int) = 1 + 1 := rfl
          rw [this, Int.add_mul, Int.one_mul, Int.add_mul, Int.mul_add, ← Int.mul_assoc]
        omega
      exact this
    rcases hW_r2 with ⟨k, hk⟩
    have hN_int : (N : Int) = (p : Int) * (q : Int) := by exact_mod_cast hN
    refine ⟨-(2 * u * (Y : Int)) - (q : Int) * k, ?_⟩
    rw [Int.mul_sub, ← Int.mul_assoc (p : Int) (q : Int) k, ← hN_int]
    omega
  have hq_r2_add : (q : Int) ∣ ((r2 : Int) + (Y : Int)) := by
    have hW_add : W_int + (Y : Int) = (q : Int) * (2 * v * (Y : Int)) := by
      have h1 : (p : Int) * u = 1 - (q : Int) * v := by
        change (p : Int) * (extGcd p q).1 = 1 - (q : Int) * (extGcd p q).2
        omega
      unfold W_int
      rw [h1, Int.sub_mul, Int.one_mul]
      have h2 : (q : Int) * (2 * v * (Y : Int)) =
          (q : Int) * v * (Y : Int) + (q : Int) * v * (Y : Int) := by
        have : (2 : Int) = 1 + 1 := rfl
        rw [this, Int.add_mul, Int.one_mul, Int.add_mul, Int.mul_add, ← Int.mul_assoc]
      omega
    rcases hW_r2 with ⟨k, hk⟩
    have hN_int : (N : Int) = (q : Int) * (p : Int) := by rw [Nat.mul_comm] at hN; exact_mod_cast hN
    refine ⟨2 * v * (Y : Int) - (p : Int) * k, ?_⟩
    rw [Int.mul_sub, ← Int.mul_assoc (q : Int) (p : Int) k, ← hN_int]
    omega
  -- Hence `(N : Int) ∣ (r2 * r2 - Y * Y)`:
  have hr2_sq : (r2 * r2) % N = (Y * Y) % N := by
    rcases hp_r2_sub with ⟨kp, hkp⟩
    rcases hq_r2_add with ⟨kq, hkq⟩
    have hprod_int : ((r2 : Int) - (Y : Int)) * ((r2 : Int) + (Y : Int)) =
        (N : Int) * (kp * kq) := by
      have hN_int : (N : Int) = (p : Int) * (q : Int) := by exact_mod_cast hN
      rw [hkp, hkq, hN_int]
      -- `(p * kp) * (q * kq) = (p * q) * (kp * kq)`:
      rw [Int.mul_assoc (p : Int) kp, ← Int.mul_assoc kp (q : Int) kq,
          Int.mul_comm kp (q : Int), Int.mul_assoc (q : Int) kp kq, ← Int.mul_assoc]
    have hsq_int : (N : Int) ∣ ((r2 : Int) * (r2 : Int) - (Y : Int) * (Y : Int)) := by
      refine ⟨kp * kq, ?_⟩
      have hid : ((r2 : Int) - (Y : Int)) * ((r2 : Int) + (Y : Int)) =
          (r2 : Int) * (r2 : Int) - (Y : Int) * (Y : Int) := by
        rw [Int.sub_mul, Int.mul_add, Int.mul_add, Int.mul_comm (Y : Int) (r2 : Int)]
        omega
      omega
    exact nat_sq_mod_eq_of_int_congr hN_pos hsq_int ⟨0, by simp⟩ ⟨0, by simp⟩
  -- `r2 > 0` (since `p ∤ Y`):
  have hr2_pos : 0 < r2 := by
    by_cases hz : r2 = 0
    · rcases hp_r2_sub with ⟨kp, hkp⟩
      rw [hz] at hkp
      have hpY_int : (p : Int) ∣ (Y : Int) := ⟨-kp, by rw [Int.mul_neg]; omega⟩
      exact absurd (Int.ofNat_dvd.mp hpY_int) hp_not_Y
    · omega
  -- `signBitMod p r2 Y = false` and `signBitMod q r2 Y = true`:
  have hq_r2Y_nat : q ∣ r2 + Y := Int.ofNat_dvd.mp (by exact_mod_cast hq_r2_add)
  have hp_r2Y_diff : p ∣ natAbsDiff r2 Y := by
    unfold natAbsDiff
    rcases hp_r2_sub with ⟨kp, hkp⟩
    by_cases hle : r2 ≤ Y
    · rw [Nat.max_eq_right hle, Nat.min_eq_left hle]
      apply Int.ofNat_dvd.mp
      refine ⟨-kp, ?_⟩
      rw [Int.mul_neg]
      have : ((Y - r2 : Nat) : Int) = (Y : Int) - (r2 : Int) := Int.ofNat_sub hle
      omega
    · have hge : Y ≤ r2 := by omega
      rw [Nat.max_eq_left hge, Nat.min_eq_right hge]
      apply Int.ofNat_dvd.mp
      refine ⟨kp, ?_⟩
      have : ((r2 - Y : Nat) : Int) = (r2 : Int) - (Y : Int) := Int.ofNat_sub hge
      omega
  have hp_r2Y_not_sum : ¬ p ∣ r2 + Y := fun hs =>
    odd_prime_sign_exclusive hp hp_odd hp_not_Y hp_r2Y_diff hs
  have hr2_disc : crtDiscrepancy p q r2 Y = true := by
    unfold crtDiscrepancy signBitMod
    rw [decide_eq_false hp_r2Y_not_sum, decide_eq_true hq_r2Y_nat]
    rfl
  have hr2_nontriv : r2 ≠ Y ∧ r2 + Y ≠ N :=
    (crt_nontrivial_iff_sign_xor hp hq hp_odd hq_odd hpq_ne hN hr2_lt hY_lt hcop hr2_sq).mpr hr2_disc
  -- Now define `r0 := Y`, `r1 := N - Y`, `r3 := N - r2`:
  let r0 := Y
  let r1 := N - Y
  let r3 := N - r2
  have hr1_lt : r1 < N := by unfold r1; omega
  have hr3_lt : r3 < N := by unfold r3; omega
  -- Helper: `((N - x) * (N - x)) % N = (x * x) % N` for `x ≤ N`:
  have hneg_sq : ∀ (x : Nat), x ≤ N → ((N - x) * (N - x)) % N = (x * x) % N := by
    intro x hx
    apply (dvd_natAbsDiff_iff_mod_eq N _ _).mp
    have hsum_N : (N - x) + x = N := by omega
    unfold natAbsDiff
    by_cases hle : N - x ≤ x
    · have hsq_le : (N - x) * (N - x) ≤ x * x := Nat.mul_le_mul hle hle
      rw [Nat.max_eq_right hsq_le, Nat.min_eq_left hsq_le]
      refine ⟨x - (N - x), ?_⟩
      have hid : N * (x - (N - x)) = ((N - x) + x) * (x - (N - x)) := by rw [hsum_N]
      rw [hid, Nat.add_comm (N - x) x, Nat.mul_comm (x + (N - x))]
      have h1 := Nat.mul_add (x - (N - x)) x (N - x)
      have h2 := Nat.sub_mul x (N - x) x
      have h3 := Nat.sub_mul x (N - x) (N - x)
      have h4 := Nat.mul_comm (N - x) x
      have h5 := Nat.mul_le_mul_left x hle
      have h6 := Nat.mul_le_mul_right (N - x) hle
      omega
    · have hge : x ≤ N - x := by omega
      have hsq_ge : x * x ≤ (N - x) * (N - x) := Nat.mul_le_mul hge hge
      rw [Nat.max_eq_left hsq_ge, Nat.min_eq_right hsq_ge]
      refine ⟨(N - x) - x, ?_⟩
      have hid : N * ((N - x) - x) = ((N - x) + x) * ((N - x) - x) := by rw [hsum_N]
      rw [hid, Nat.mul_comm ((N - x) + x)]
      have h1 := Nat.mul_add ((N - x) - x) (N - x) x
      have h2 := Nat.sub_mul (N - x) x (N - x)
      have h3 := Nat.sub_mul (N - x) x x
      have h4 := Nat.mul_comm x (N - x)
      have h5 := Nat.mul_le_mul_left (N - x) hge
      have h6 := Nat.mul_le_mul_right x hge
      omega
  have hr1_sq : (r1 * r1) % N = (Y * Y) % N := hneg_sq Y (Nat.le_of_lt hY_lt)
  have hr3_sq : (r3 * r3) % N = (Y * Y) % N :=
    (hneg_sq r2 (Nat.le_of_lt hr2_lt)).trans hr2_sq
  have hN_odd : ¬ 2 ∣ N := by
    intro h2N
    rw [hN] at h2N
    have hprime2 : IsPrime 2 := ⟨ Nat.le_refl 2, fun d hd => by
      have := Nat.le_of_dvd (by omega) hd
      have := Nat.pos_of_dvd_of_pos hd (by omega)
      omega ⟩
    rcases IsPrime.dvd_mul hprime2 h2N with h2p | h2q
    · rcases hp.2 2 h2p with h | h <;> omega
    · rcases hq.2 2 h2q with h | h <;> omega
  have hr0_ne_r1 : r0 ≠ r1 := by
    intro heq
    have : N = 2 * Y := by unfold r0 r1 at heq; omega
    exact hN_odd ⟨Y, this⟩
  have hr2_ne_r3 : r2 ≠ r3 := by
    intro heq
    have : N = 2 * r2 := by unfold r3 at heq; omega
    exact hN_odd ⟨r2, this⟩
  have hr3_nontriv : r3 ≠ Y ∧ r3 + Y ≠ N := by
    refine ⟨?_, ?_⟩
    · intro heq
      have : r2 + Y = N := by unfold r3 at heq; omega
      exact hr2_nontriv.2 this
    · intro hsum
      have : r2 = Y := by unfold r3 at hsum; omega
      exact hr2_nontriv.1 this
  refine ⟨r0, r1, r2, r3, hY_lt, hr1_lt, hr2_lt, hr3_lt,
    hr0_ne_r1, hr2_nontriv.1.symm, hr3_nontriv.1.symm,
    ?_, ?_, hr2_ne_r3,
    rfl, hr1_sq, hr2_sq, hr3_sq,
    Or.inl rfl, Or.inr (by unfold r1; omega), hr2_nontriv, hr3_nontriv⟩
  · -- `r1 ≠ r2`
    intro heq
    exact hr2_nontriv.2 (by unfold r1 at heq; omega)
  · -- `r1 ≠ r3`
    intro heq
    exact hr2_nontriv.1 (by unfold r1 r3 at heq; omega)

/-! ## 6. Upgraded End-to-End RSA-2048 Theorems Discharging `NontrivialSqrtHypothesis` -/

/-- A `k`-dimensional square-congruence kernel basis for `(N, P)` (`k = 64` in `(512, 256, 64)`
Block Wiedemann). Notice:
- **Rational squareness (`prodRatVals = U^2`) is NOT assumed**: it is proved unconditionally from
  even rational prime exponent sums (`rat_even_sign` and `rat_even_exps`) via `rat_square_of_even_exponents`!
- **`X ≠ Y ∧ X + Y ≠ N` is NOT assumed**: non-triviality and exact `50%` kernel splitting are
  proved from `KernelCRTNonDegenerate` below! -/
structure KernelSquareBasis {N : Nat} (P : GNFSPolyPair N) (rels : List (Int × Int)) (k : Nat) where
  ratBases     : List Nat
  depRels      : List Bool → List (Int × Int)
  halfLen      : List Bool → Nat
  ratNegs      : List Bool → List Bool
  ratExpRows   : List Bool → List (List Nat)
  ratHalfExps  : List Bool → List Nat
  algGamma     : List Bool → ZPoly
  xFactors     : List Bool → List (Nat × Nat)
  yFactors     : List Bool → List (Nat × Nat)
  -- Zero-vector identity `(X(0), Y(0)) = (1, 1)`:
  zero_x       : evalNatFactorFoldMod N (1 % N) (xFactors (zeroBits k)) = 1
  zero_y       : evalNatFactorFoldMod N (1 % N) (yFactors (zeroBits k)) = 1
  -- Support & even-length bounds for every non-zero `v ∈ 𝔽₂^k`:
  dep_sub      : ∀ v, v.length = k → v ≠ zeroBits k → ∀ r ∈ depRels v, r ∈ rels
  dep_even     : ∀ v, v.length = k → v ≠ zeroBits k →
                   1 ≤ halfLen v ∧ (depRels v).length = 2 * halfLen v
  -- Rational prime factorizations with even `𝔽₂` parity (proving `prodRatVals = U^2`!):
  rat_half_len : ∀ v, v.length = k → (ratHalfExps v).length = ratBases.length
  rat_negs_len : ∀ v, v.length = k → (ratNegs v).length = (depRels v).length
  rat_rows_len : ∀ v, v.length = k → (ratExpRows v).length = (depRels v).length
  rat_row_w    : ∀ v, v.length = k → ∀ row ∈ ratExpRows v, row.length = ratBases.length
  rat_fact     : ∀ v, v.length = k → ∀ i < (depRels v).length,
                   let ab := (depRels v).getD i (0, 1)
                   evalG P ab.1 ab.2 =
                     (if (ratNegs v).getD i false then (-1 : Int) else 1) *
                       (natPowProd ratBases ((ratExpRows v).getD i []) : Int)
  rat_even_sgn : ∀ v, v.length = k → (ratNegs v).foldr xor false = false
  rat_even_exp : ∀ v, v.length = k →
                   sumExpMatrix ratBases.length (ratExpRows v) = (ratHalfExps v).map (2 * ·)
  -- Algebraic square congruence `f̂'(y)^2 * ∏ (f6*a - b*y) ≡ Γ_v(y)^2 (mod f̂(y))` & factor reps:
  alg_sq       : ∀ v, v.length = k →
                   ZPolyCongrMod (monicHatPoly P)
                     (zPolyMul (zPolyMul (monicHatDeriv P) (monicHatDeriv P)) (prodAlgPolys P (depRels v)))
                     (zPolyMul (algGamma v) (algGamma v))
  x_congr      : ∀ v, v.length = k →
                   let X_int := P.g1 ^ (halfLen v) * evalZPoly (algGamma v) (P.f6 * P.m)
                   let X := evalNatFactorFoldMod N (1 % N) (xFactors v)
                   (N : Int) ∣ (X_int - (X : Int))
  y_congr      : ∀ v, v.length = k →
                   let U : Int := (natPowProd ratBases (ratHalfExps v) : Int)
                   let Y_int := evalZPoly (monicHatDeriv P) (P.f6 * P.m) * P.f6 ^ (halfLen v) * U
                   let Y := evalNatFactorFoldMod N (1 % N) (yFactors v)
                   (N : Int) ∣ (Y_int - (Y : Int))
  y_coprime    : ∀ v, v.length = k → Nat.gcd (evalNatFactorFoldMod N (1 % N) (yFactors v)) N = 1
  x_len_le     : ∀ v, v.length = k → (xFactors v).length ≤ 2 ^ 44
  y_len_le     : ∀ v, v.length = k → (yFactors v).length ≤ 2 ^ 44
  x_bounds     : ∀ v, v.length = k → ∀ be ∈ xFactors v, be.1 < 2 ^ 2048 ∧ be.2 < 2 ^ 64
  y_bounds     : ∀ v, v.length = k → ∀ be ∈ yFactors v, be.1 < 2 ^ 2048 ∧ be.2 < 2 ^ 64
  -- `±`-projective multiplicativity of `(X(v), Y(v))` across `u, v ∈ 𝔽₂^k`:
  pm_mul_compat :
    ∀ u v, u.length = k → v.length = k →
      let X_uv := evalNatFactorFoldMod N (1 % N) (xFactors (xorBoolList u v))
      let Y_uv := evalNatFactorFoldMod N (1 % N) (yFactors (xorBoolList u v))
      let X_u  := evalNatFactorFoldMod N (1 % N) (xFactors u)
      let Y_u  := evalNatFactorFoldMod N (1 % N) (yFactors u)
      let X_v  := evalNatFactorFoldMod N (1 % N) (xFactors v)
      let Y_v  := evalNatFactorFoldMod N (1 % N) (yFactors v)
      (X_uv * Y_u * Y_v) % N = (X_u * X_v * Y_uv) % N ∨
      N ∣ X_uv * Y_u * Y_v + X_u * X_v * Y_uv

/-- Canonical modular `X(v)` and `Y(v)` of a `KernelSquareBasis`. -/
def KernelSquareBasis.X {N : Nat} {P : GNFSPolyPair N} {rels : List (Int × Int)} {k : Nat}
    (K : KernelSquareBasis P rels k) (v : List Bool) : Nat :=
  evalNatFactorFoldMod N (1 % N) (K.xFactors v)

def KernelSquareBasis.Y {N : Nat} {P : GNFSPolyPair N} {rels : List (Int × Int)} {k : Nat}
    (K : KernelSquareBasis P rels k) (v : List Bool) : Nat :=
  evalNatFactorFoldMod N (1 % N) (K.yFactors v)

theorem evalNatFactorFoldMod_lt_N {N : Nat} (hN : 0 < N) :
    ∀ (acc : Nat) (fs : List (Nat × Nat)), acc < N → evalNatFactorFoldMod N acc fs < N
  | _, [], hacc => hacc
  | _, _ :: fs', _ =>
    evalNatFactorFoldMod_lt_N hN _ fs' (Nat.mod_lt _ hN)

private theorem pow2_gt_one (b : Nat) (hb : 1 ≤ b) : 1 < 2 ^ b := by
  have h1 : 2 ^ 1 ≤ 2 ^ b := Nat.pow_le_pow_right (by decide) hb
  omega

private theorem pow2_gt_two (b : Nat) (hb : 2 ≤ b) : 2 < 2 ^ b := by
  have h2 : 2 ^ 2 ≤ 2 ^ b := Nat.pow_le_pow_right (by decide) hb
  omega

private theorem rsa2048_gt_one {N : Nat} (hRSA : IsRSA2048Modulus N) : 1 < N :=
  Nat.lt_of_lt_of_le (pow2_gt_one 2047 (by decide)) hRSA.lower_2047

/-- **The Irreducible Human-Readable Sign Non-Degeneracy Condition (`KernelCRTNonDegenerate` / `H_sign`):**
For `N = p * q`, the `k`-vector Block Wiedemann kernel basis is not 100% trapped inside the diagonal
subgroup `{±1} ⊂ μ₂(ℤ/Nℤ)`: at least one basis dependency `j < k` (`basisBitVec k j`) induces
disagreeing mod-`p` and mod-`q` square-root signs (`signBitMod p ≠ signBitMod q`). -/
def KernelCRTNonDegenerate {N : Nat} {P : GNFSPolyPair N} {rels : List (Int × Int)} {k : Nat}
    (K : KernelSquareBasis P rels k) : Prop :=
  ∀ p q : Nat, IsPrime p → IsPrime q → p < q → N = p * q →
    ∃ j : Nat, j < k ∧
      signBitMod p (K.X (basisBitVec k j)) (K.Y (basisBitVec k j)) ≠
      signBitMod q (K.X (basisBitVec k j)) (K.Y (basisBitVec k j))

/-- **Master Bridge Theorem (`kernel_derives_nontrivial_sqrt_and_half_density`):**
For any RSA-2048 modulus `N` (`IsRSA2048Modulus N`), any `K : KernelSquareBasis P rels k`
satisfying `KernelCRTNonDegenerate K`:
1. **Exact `50%` Kernel Splitting:** Literally `2^(k-1)` out of all `2^k` kernel vectors
   `v ∈ allBitVecs k` (`2 * nontrivialCount = 2 ^ k`) satisfy `K.X v ≠ K.Y v ∧ K.X v + K.Y v ≠ N`!
2. **Constructive `NontrivialSqrtHypothesis` Discharge:** There exists an explicit basis index
   `j < k` (`v = basisBitVec k j`) for which **all** clauses of `NontrivialSqrtHypothesis` hold! -/
theorem kernel_derives_nontrivial_sqrt_and_half_density
    {N k : Nat} {P : GNFSPolyPair N} {rels : List (Int × Int)}
    (hRSA : IsRSA2048Modulus N)
    (K : KernelSquareBasis P rels k)
    (hNonDeg : KernelCRTNonDegenerate K) :
    (2 * ((allBitVecs k).filter fun v => decide (K.X v ≠ K.Y v ∧ K.X v + K.Y v ≠ N)).length = 2 ^ k) ∧
    (∃ j : Nat, j < k ∧
      1 ≤ K.halfLen (basisBitVec k j) ∧
      (K.depRels (basisBitVec k j)).length = 2 * K.halfLen (basisBitVec k j) ∧
      (∀ r ∈ K.depRels (basisBitVec k j), r ∈ rels) ∧
      NontrivialSqrtHypothesis P (K.depRels (basisBitVec k j)) (K.halfLen (basisBitVec k j))
        (K.xFactors (basisBitVec k j)) (K.yFactors (basisBitVec k j))) := by
  have hN_gt1 : 1 < N := rsa2048_gt_one hRSA
  rcases hRSA.semiprime with ⟨p, q, hp, hq, hp_lt_q, hp_gt, hq_lt_unused, hN_pq⟩
  have hp2_1023 : 2 < 2 ^ 1023 := pow2_gt_two 1023 (by decide)
  have hp_odd : 2 < p := Nat.lt_trans hp2_1023 hp_gt
  have hq_odd : 2 < q := Nat.lt_trans hp_odd hp_lt_q
  have hpq_ne : p ≠ q := Nat.ne_of_lt hp_lt_q
  clear hRSA hp2_1023 hp_gt hq_lt_unused
  have hN_pos : 0 < N := by omega
  -- Every `v` of length `k` satisfies `(K.X v * K.X v) % N = (K.Y v * K.Y v) % N`:
  have hsq_all : ∀ v : List Bool, v.length = k → (K.X v * K.X v) % N = (K.Y v * K.Y v) % N := by
    intro v hv_len
    by_cases hv0 : v = zeroBits k
    · subst hv0
      unfold KernelSquareBasis.X KernelSquareBasis.Y
      rw [K.zero_x, K.zero_y]
    · obtain ⟨_, hdep_even⟩ := K.dep_even v hv_len hv0
      have hrat_sq := rat_square_of_even_exponents P K.ratBases (K.ratHalfExps v) (K.depRels v)
        (K.ratNegs v) (K.ratExpRows v)
        (K.rat_half_len v hv_len) (K.rat_negs_len v hv_len) (K.rat_rows_len v hv_len)
        (K.rat_row_w v hv_len) (K.rat_fact v hv_len) (K.rat_even_sgn v hv_len) (K.rat_even_exp v hv_len)
      have hsq_int := gnfs_square_congruence P (K.depRels v) (K.halfLen v) hdep_even
        (natPowProd K.ratBases (K.ratHalfExps v) : Int) (K.algGamma v) hrat_sq (K.alg_sq v hv_len)
      exact nat_sq_mod_eq_of_int_congr hN_pos hsq_int (K.x_congr v hv_len) (K.y_congr v hv_len)
  have hX_lt : ∀ v : List Bool, K.X v < N := fun v =>
    evalNatFactorFoldMod_lt_N hN_pos (1 % N) (K.xFactors v) (Nat.mod_lt 1 hN_pos)
  have hY_lt : ∀ v : List Bool, K.Y v < N := fun v =>
    evalNatFactorFoldMod_lt_N hN_pos (1 % N) (K.yFactors v) (Nat.mod_lt 1 hN_pos)
  -- Define `χ v := crtDiscrepancy p q (K.X v) (K.Y v)`:
  let χ : List Bool → Bool := fun v => crtDiscrepancy p q (K.X v) (K.Y v)
  have hχ_zero : χ (zeroBits k) = false := by
    unfold χ crtDiscrepancy signBitMod KernelSquareBasis.X KernelSquareBasis.Y
    rw [K.zero_x, K.zero_y]
    have hp_not2 : ¬ p ∣ 2 := fun hd => by have := Nat.le_of_dvd (by omega) hd; omega
    have hq_not2 : ¬ q ∣ 2 := fun hd => by have := Nat.le_of_dvd (by omega) hd; omega
    rw [decide_eq_false hp_not2, decide_eq_false hq_not2]
    rfl
  have hχ_hom : ∀ u v, u.length = k → v.length = k → χ (xorBoolList u v) = xor (χ u) (χ v) := by
    intro u v hu hv
    have huv : (xorBoolList u v).length = k := by
      rw [length_xorBoolList u v (hu.trans hv.symm)]; exact hu
    exact crtDiscrepancy_pm_mul_hom hp hq hp_odd hq_odd hN_pq
      (K.y_coprime u hu) (K.y_coprime v hv) (K.y_coprime _ huv)
      (hsq_all u hu) (hsq_all v hv) (hsq_all _ huv)
      (K.pm_mul_compat u v hu hv)
  -- Obtain basis generator `j < k` from `KernelCRTNonDegenerate`:
  obtain ⟨j, hj_lt, hj_ne⟩ := hNonDeg p q hp hq hp_lt_q hN_pq
  let ej := basisBitVec k j
  have hej_len : ej.length = k := length_basisBitVec k j
  have hχ_ej : χ ej = true := by
    unfold χ crtDiscrepancy
    cases h1 : signBitMod p (K.X ej) (K.Y ej) <;>
      cases h2 : signBitMod q (K.X ej) (K.Y ej)
    · exfalso; exact hj_ne (h1.trans h2.symm)
    · rfl
    · rfl
    · exfalso; exact hj_ne (h1.trans h2.symm)
  have hex_all : ∃ v ∈ allBitVecs k, χ v = true :=
    ⟨ej, basisBitVec_mem_allBitVecs k j hj_lt, hχ_ej⟩
  have hhalf_χ := f2_hom_exact_half k χ hχ_zero hχ_hom hex_all
  -- Identify `decide (K.X v ≠ K.Y v ∧ K.X v + K.Y v ≠ N)` with `χ v` across `allBitVecs k`:
  have hfilter_eq :
      ((allBitVecs k).filter fun v => decide (K.X v ≠ K.Y v ∧ K.X v + K.Y v ≠ N)).length =
      ((allBitVecs k).filter χ).length := by
    let pred : List Bool → Bool := fun v => decide (K.X v ≠ K.Y v ∧ K.X v + K.Y v ≠ N)
    have hpt : ∀ v ∈ allBitVecs k, pred v = χ v := by
      intro v hv_m
      have hv_len := mem_allBitVecs_length hv_m
      have hiff := crt_nontrivial_iff_sign_xor hp hq hp_odd hq_odd hpq_ne hN_pq
        (hX_lt v) (hY_lt v) (K.y_coprime v hv_len) (hsq_all v hv_len)
      cases hχv : crtDiscrepancy p q (K.X v) (K.Y v)
      · change pred v = crtDiscrepancy p q (K.X v) (K.Y v)
        rw [hχv]
        apply decide_eq_false
        intro hc
        have ht := hiff.mp hc
        rw [hχv] at ht
        exact Bool.noConfusion ht
      · change pred v = crtDiscrepancy p q (K.X v) (K.Y v)
        rw [hχv]
        exact decide_eq_true (hiff.mpr hχv)
    have hgen : ∀ (p1 p2 : List Bool → Bool) (L : List (List Bool)),
        (∀ v ∈ L, p1 v = p2 v) → (L.filter p1).length = (L.filter p2).length := by
      intro p1 p2 L
      induction L with
      | nil => intro _; rfl
      | cons x xs ihL =>
        intro hL
        have hx := hL x (List.Mem.head _)
        have hxs := ihL (fun y hy => hL y (List.Mem.tail _ hy))
        simp only [List.filter, hx]
        cases p2 x <;> simp [hxs]
    exact hgen pred χ (allBitVecs k) hpt
  rw [← hfilter_eq] at hhalf_χ
  -- Show `ej ≠ zeroBits k` and build `NontrivialSqrtHypothesis` on `ej`:
  have hej_nz : ej ≠ zeroBits k := by
    intro heq
    rw [heq, hχ_zero] at hχ_ej
    exact Bool.noConfusion hχ_ej
  obtain ⟨hh_pos, hh_even⟩ := K.dep_even ej hej_len hej_nz
  have hrat_ej := rat_square_of_even_exponents P K.ratBases (K.ratHalfExps ej) (K.depRels ej)
    (K.ratNegs ej) (K.ratExpRows ej)
    (K.rat_half_len ej hej_len) (K.rat_negs_len ej hej_len) (K.rat_rows_len ej hej_len)
    (K.rat_row_w ej hej_len) (K.rat_fact ej hej_len) (K.rat_even_sgn ej hej_len)
    (K.rat_even_exp ej hej_len)
  have hej_nontriv : K.X ej ≠ K.Y ej ∧ K.X ej + K.Y ej ≠ N :=
    (crt_nontrivial_iff_sign_xor hp hq hp_odd hq_odd hpq_ne hN_pq
      (hX_lt ej) (hY_lt ej) (K.y_coprime ej hej_len) (hsq_all ej hej_len)).mpr hχ_ej
  refine ⟨hhalf_χ, j, hj_lt, hh_pos, hh_even, K.dep_sub ej hej_len hej_nz, ?_⟩
  refine ⟨⟨(natPowProd K.ratBases (K.ratHalfExps ej) : Int), K.algGamma ej,
    hrat_ej, K.alg_sq ej hej_len, K.x_congr ej hej_len, K.y_congr ej hej_len⟩,
    K.x_len_le ej hej_len, K.y_len_le ej hej_len,
    K.x_bounds ej hej_len, K.y_bounds ej hej_len,
    hej_nontriv.1, hej_nontriv.2⟩

/-- **Upgraded Theorem 5.1 (Idealized RSA-2048 `≤ 2^98` via CRT Sign Homomorphism):**
Replaces `NontrivialSqrtHypothesis` with `KernelSquareBasis` (`k = 64`) + `KernelCRTNonDegenerate`:
proves **both** exact `50%` kernel splitting (`2 * nontrivialCount = 2 ^ 64`) **and** constructs a
basis index `j < 64` for which `runGNFSFactoringCosted` recovers `d ∈ {p, q}` in `ops ≤ 2 ^ 98`. -/
theorem rsa2048_factoring_kernel_crt_idealized_2_pow_98
    {N : Nat} (hRSA : IsRSA2048Modulus N)
    (P : GNFSPolyPair N)
    (mBits : Bits)
    (S : SieveExecutionData N P)
    (M_filt : SparseF2Matrix)
    (kerVec : Array Bool)
    (initY initK : Array Bits)
    (K : KernelSquareBasis P S.relations 64)
    (hSmooth : SmoothnessHypothesis P S (2 ^ 93) 0)
    (hFiltFor : ∀ j : Nat, j < 64 →
      FilteringCompressionHypothesis S M_filt kerVec (K.depRels (basisBitVec 64 j))
        13000000000000)
    (hNonDeg : KernelCRTNonDegenerate K) :
    (2 * ((allBitVecs 64).filter fun v => decide (K.X v ≠ K.Y v ∧ K.X v + K.Y v ≠ N)).length = 2 ^ 64) ∧
    ∃ j : Nat, j < 64 ∧
      let ej := basisBitVec 64 j
      let run := runGNFSFactoringCosted (toBits 2048 N) mBits S M_filt initY initK
        (encodeFactorPairs (K.xFactors ej)) (encodeFactorPairs (K.yFactors ej))
      let d := ofBits run.val
      1 < d ∧ d < N ∧ d ∣ N ∧
      (∃ p q : Nat, IsPrime p ∧ IsPrime q ∧ N = p * q ∧ (d = p ∨ d = q)) ∧
      run.ops ≤ 2 ^ 98 := by
  obtain ⟨hhalf, j, hj_lt, _, hh_even, _, hSqrt⟩ :=
    kernel_derives_nontrivial_sqrt_and_half_density hRSA K hNonDeg
  have hmain := rsa2048_factoring_idealized_2_pow_98 hRSA P mBits S M_filt kerVec
    (K.depRels (basisBitVec 64 j)) initY initK
    (K.xFactors (basisBitVec 64 j)) (K.yFactors (basisBitVec 64 j))
    hSmooth (hFiltFor j hj_lt) (K.halfLen (basisBitVec 64 j)) hh_even hSqrt
  exact ⟨hhalf, j, hj_lt, hmain⟩

/-- **Upgraded Theorem 5.2 (Yield-Penalized RSA-2048 `ops^10 ≤ 2^987` via CRT Sign Homomorphism):**
Replaces `NontrivialSqrtHypothesis` with `KernelSquareBasis` (`k = 64`) + `KernelCRTNonDegenerate`
at the honest-`Q_max` operating point (`ops ≤ 2^98.7`). -/
theorem rsa2048_factoring_kernel_crt_yield_penalized_2_pow_98_7
    {N : Nat} (hRSA : IsRSA2048Modulus N)
    (P : GNFSPolyPair N)
    (mBits : Bits)
    (S : SieveExecutionData N P)
    (M_filt : SparseF2Matrix)
    (kerVec : Array Bool)
    (initY initK : Array Bits)
    (K : KernelSquareBasis P S.relations 64)
    (hSmooth : SmoothnessHypothesis P S ((137 * 2 ^ 93) / 100) (2 ^ 93 / 16))
    (hFiltFor : ∀ j : Nat, j < 64 →
      FilteringCompressionHypothesis S M_filt kerVec (K.depRels (basisBitVec 64 j))
        18400000000000)
    (hNonDeg : KernelCRTNonDegenerate K) :
    (2 * ((allBitVecs 64).filter fun v => decide (K.X v ≠ K.Y v ∧ K.X v + K.Y v ≠ N)).length = 2 ^ 64) ∧
    ∃ j : Nat, j < 64 ∧
      let ej := basisBitVec 64 j
      let run := runGNFSFactoringCosted (toBits 2048 N) mBits S M_filt initY initK
        (encodeFactorPairs (K.xFactors ej)) (encodeFactorPairs (K.yFactors ej))
      let d := ofBits run.val
      1 < d ∧ d < N ∧ d ∣ N ∧
      (∃ p q : Nat, IsPrime p ∧ IsPrime q ∧ N = p * q ∧ (d = p ∨ d = q)) ∧
      run.ops ^ 10 ≤ 2 ^ 987 := by
  obtain ⟨hhalf, j, hj_lt, _, hh_even, _, hSqrt⟩ :=
    kernel_derives_nontrivial_sqrt_and_half_density hRSA K hNonDeg
  have hmain := rsa2048_factoring_yield_penalized_2_pow_98_7 hRSA P mBits S M_filt kerVec
    (K.depRels (basisBitVec 64 j)) initY initK
    (K.xFactors (basisBitVec 64 j)) (K.yFactors (basisBitVec 64 j))
    hSmooth (hFiltFor j hj_lt) (K.halfLen (basisBitVec 64 j)) hh_even hSqrt
  exact ⟨hhalf, j, hj_lt, hmain⟩

/-- **Upgraded Theorem 5.3 (SGE-Free / Unfiltered RSA-2048 `≤ 2^101` via CRT Sign Homomorphism):**
Combines **zero** `FilteringCompressionHypothesis` with `KernelSquareBasis` (`k = 64`) +
`KernelCRTNonDegenerate`: proves exact `50%` kernel splitting and `run.ops ≤ 2 ^ 101` under only
`UnfilteredSmoothnessHypothesis` and `KernelCRTNonDegenerate`! -/
theorem rsa2048_factoring_kernel_crt_unfiltered_2_pow_101
    {N numCols : Nat} (hRSA : IsRSA2048Modulus N)
    (P : GNFSPolyPair N)
    (mBits : Bits)
    (S : SieveExecutionData N P)
    (initY initK : Array Bits)
    (K : KernelSquareBasis P S.relations 64)
    (hSmooth : UnfilteredSmoothnessHypothesis P S numCols
      ((543 * 2 ^ 93) / 100) (2 ^ 93 / 64) 130000000000000)
    (hNonDeg : KernelCRTNonDegenerate K) :
    (2 * ((allBitVecs 64).filter fun v => decide (K.X v ≠ K.Y v ∧ K.X v + K.Y v ≠ N)).length = 2 ^ 64) ∧
    ∃ j : Nat, j < 64 ∧
      let ej := basisBitVec 64 j
      let run := runGNFSUnfilteredCosted numCols (toBits 2048 N) mBits S initY initK
        (encodeFactorPairs (K.xFactors ej)) (encodeFactorPairs (K.yFactors ej))
      let d := ofBits run.val
      1 < d ∧ d < N ∧ d ∣ N ∧
      (∃ p q : Nat, IsPrime p ∧ IsPrime q ∧ N = p * q ∧ (d = p ∨ d = q)) ∧
      run.ops ≤ 2 ^ 101 := by
  obtain ⟨hhalf, j, hj_lt, _, hh_even, _, hSqrt⟩ :=
    kernel_derives_nontrivial_sqrt_and_half_density hRSA K hNonDeg
  have hsemi : ∃ p q : Nat, IsPrime p ∧ IsPrime q ∧ N = p * q := by
    rcases hRSA.semiprime with ⟨p, q, hp, hq, _, _, _, hN⟩
    exact ⟨p, q, hp, hq, hN⟩
  have hsym :
      ∀ {w ld maxRawCells maxInitPairs maxRawDim : Nat} (xF yF : List (Nat × Nat)),
        w = 2048 → ld = 40 → 1 < N → N < 2 ^ w →
        UnfilteredSmoothnessHypothesis P S numCols maxRawCells maxInitPairs maxRawDim →
        NontrivialSqrtHypothesis P (K.depRels (basisBitVec 64 j)) (K.halfLen (basisBitVec 64 j)) xF yF →
        let run := runGNFSUnfilteredW w ld numCols (toBits w N) mBits S initY initK
          (encodeFactorPairsW w 64 xF) (encodeFactorPairsW w 64 yF)
        let d := ofBits run.val
        1 < d ∧ d < N ∧ d ∣ N ∧
        (∃ p q : Nat, IsPrime p ∧ IsPrime q ∧ N = p * q ∧ (d = p ∨ d = q)) ∧
        run.ops ≤
          64 * maxInitPairs +
          35 * ((16 * maxRawCells) / 25) +
          ((7 * maxRawDim) / 4 + 576) * (32 * maxRawDim) +
          370000000000000000000000000000 := by
    clear hRSA hhalf hSmooth hNonDeg hSqrt
    intro w ld maxRawCells maxInitPairs maxRawDim xF yF hw hld hN_gt1 hN_lt hSm hSq
    have hw_pos : 1 ≤ w := by omega
    have hN_pos : 0 < N := by omega
    have hvN : ofBits (toBits w N) = N := ofBits_toBits_eq hN_lt
    have hx_b0 : ∀ be ∈ xF, be.1 < 2 ^ w ∧ be.2 < 2 ^ 64 := by
      rw [hw]; exact hSq.x_factors_bounds
    have hy_b0 : ∀ be ∈ yF, be.1 < 2 ^ w ∧ be.2 < 2 ^ 64 := by
      rw [hw]; exact hSq.y_factors_bounds
    obtain ⟨hx_map, hx_b⟩ := decode_encodeFactorPairsW w 64 xF hx_b0
    obtain ⟨hy_map, hy_b⟩ := decode_encodeFactorPairsW w 64 yF hy_b0
    have hx_eval := evalModFactorProdW_spec w 64 (toBits w N) (encodeFactorPairsW w 64 xF)
      hw_pos (by rw [hvN]; exact hN_pos) (by rw [hvN]; exact hN_lt) hx_b
    have hy_eval := evalModFactorProdW_spec w 64 (toBits w N) (encodeFactorPairsW w 64 yF)
      hw_pos (by rw [hvN]; exact hN_pos) (by rw [hvN]; exact hN_lt) hy_b
    dsimp only at hx_eval hy_eval
    rw [hvN, hx_map, length_encodeFactorPairsW] at hx_eval
    rw [hvN, hy_map, length_encodeFactorPairsW] at hy_eval
    have hx_lt : evalNatFactorFoldMod N (1 % N) xF < N := hx_eval.1 ▸ hx_eval.2.1
    have hy_lt : evalNatFactorFoldMod N (1 % N) yF < N := hy_eval.1 ▸ hy_eval.2.1
    rcases hSq.witness_squares with ⟨U, Gamma, hrat_sq, halg_sq, hX_c, hY_c⟩
    have hsq_int := gnfs_square_congruence P (K.depRels (basisBitVec 64 j))
      (K.halfLen (basisBitVec 64 j)) hh_even U Gamma hrat_sq halg_sq
    have hsq_nat := nat_sq_mod_eq_of_int_congr hN_pos hsq_int hX_c hY_c
    have hx_bits :
        (evalModFactorProdW w 64 (toBits w N) (encodeFactorPairsW w 64 xF)).val =
        toBits w (evalNatFactorFoldMod N (1 % N) xF) := by
      rw [← hx_eval.1]
      exact bits_eq_toBits_of_length w _ (length_evalModFactorProdW w 64 _ _)
    have hy_bits :
        (evalModFactorProdW w 64 (toBits w N) (encodeFactorPairsW w 64 yF)).val =
        toBits w (evalNatFactorFoldMod N (1 % N) yF) := by
      rw [← hy_eval.1]
      exact bits_eq_toBits_of_length w _ (length_evalModFactorProdW w 64 _ _)
    have hext := extractFactorW_spec w N
      (evalNatFactorFoldMod N (1 % N) xF)
      (evalNatFactorFoldMod N (1 % N) yF)
      hN_gt1 hN_lt hx_lt hy_lt hsq_nat hSq.nontrivial_ne hSq.nontrivial_sum
    dsimp only at hext
    rcases hext with ⟨hd_gt, hd_lt, hd_dvd, hops_ext⟩
    rcases hsemi with ⟨p, q, hp, hq, hN_pq⟩
    have hprime_or := semiprime_divisor_eq_prime hp hq hN_pq hd_gt hd_lt hd_dvd
    clear hN_lt hvN hx_b0 hy_b0 hx_b hy_b
    have hops_poly_num : (selectBaseMPolyW w (toBits w N) mBits).ops ≤ 80000000 :=
      Nat.le_trans (ops_selectBaseMPolyW_le w (toBits w N) mBits) (by subst hw; decide)
    have hadm_le : S.admCells ≤ (16 * maxRawCells) / 25 := by
      rw [S.admCells_eq_wheel_density]
      exact Nat.div_le_div_right (Nat.mul_le_mul_left 16 hSm.raw_vol_le)
    have hsieve_bound :
        (sieveRegionCosted S.initPairs S.hitStream S.cellReplayHits S.survivors).ops ≤
          64 * maxInitPairs + 35 * ((16 * maxRawCells) / 25) := by
      have hops_s := ops_sieveRegionCosted_le S.initPairs S.hitStream S.cellReplayHits S.survivors
      have hi := hSm.init_pairs_le
      have hh := hSm.hits_mertens_le
      have hrc := hSm.replay_cells_eq
      have hrh := hSm.replay_hits_le
      have hs := hSm.survivors_le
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
        Nat.le_trans hSm.raw_weight_le (Nat.mul_le_mul_left 32 hSm.raw_dim_le)
      have hwidth_max : (7 * M_raw.numRows) / 4 + 576 ≤ (7 * maxRawDim) / 4 + 576 :=
        Nat.add_le_add_right (Nat.div_le_div_right (Nat.mul_le_mul_left 7 hSm.raw_dim_le)) 576
      have hbw_m := Nat.mul_le_mul hwidth_max hnnz_max
      have hlin40 : 66 * (768 * 768 * 768) * 3 ^ ld ≤ 365000000000000000000000000000 := by
        subst hld; decide
      omega
    have hstep_c : 3 * (w + 1) * w + 64 * (20 * w * w + 13 * w) + 10 * w * w + 6 * w ≤ 5430000000 := by
      subst hw; decide
    have hinit_c : 3 * (w + 1) * w ≤ 13000000 := by
      subst hw; decide
    have hx_ops_num :
        (evalModFactorProdW w 64 (toBits w N) (encodeFactorPairsW w 64 xF)).ops ≤
          96000000000000000000000 := by
      have hxo := hx_eval.2.2
      have hmul_x := Nat.mul_le_mul hSq.x_factors_len_le hstep_c
      have hnum_x : 13000000 + (2 ^ 44) * 5430000000 ≤ 96000000000000000000000 := by decide
      omega
    have hy_ops_num :
        (evalModFactorProdW w 64 (toBits w N) (encodeFactorPairsW w 64 yF)).ops ≤
          96000000000000000000000 := by
      have hyo := hy_eval.2.2
      have hmul_y := Nat.mul_le_mul hSq.y_factors_len_le hstep_c
      have hnum_y : 13000000 + (2 ^ 44) * 5430000000 ≤ 96000000000000000000000 := by decide
      omega
    have hext_num :
        (extractFactorW w (toBits w N)
          (evalModFactorProdW w 64 (toBits w N) (encodeFactorPairsW w 64 xF)).val
          (evalModFactorProdW w 64 (toBits w N) (encodeFactorPairsW w 64 yF)).val).ops ≤
          52000000000 := by
      rw [hx_bits, hy_bits]
      exact Nat.le_trans hops_ext (by subst hw; decide)
    have hval_u :
        (runGNFSUnfilteredW w ld numCols (toBits w N) mBits S initY initK
          (encodeFactorPairsW w 64 xF) (encodeFactorPairsW w 64 yF)).val =
        (extractFactorW w (toBits w N)
          (evalModFactorProdW w 64 (toBits w N) (encodeFactorPairsW w 64 xF)).val
          (evalModFactorProdW w 64 (toBits w N) (encodeFactorPairsW w 64 yF)).val).val := rfl
    have hops_u :
        (runGNFSUnfilteredW w ld numCols (toBits w N) mBits S initY initK
          (encodeFactorPairsW w 64 xF) (encodeFactorPairsW w 64 yF)).ops =
        (selectBaseMPolyW w (toBits w N) mBits).ops +
        ((sieveRegionCosted S.initPairs S.hitStream S.cellReplayHits S.survivors).ops +
         ((bwFullLACosted 512 256 64 ld M_raw initY initK).ops +
          ((evalModFactorProdW w 64 (toBits w N) (encodeFactorPairsW w 64 xF)).ops +
           ((evalModFactorProdW w 64 (toBits w N) (encodeFactorPairsW w 64 yF)).ops +
            (extractFactorW w (toBits w N)
              (evalModFactorProdW w 64 (toBits w N) (encodeFactorPairsW w 64 xF)).val
              (evalModFactorProdW w 64 (toBits w N) (encodeFactorPairsW w 64 yF)).val).ops)))) := rfl
    dsimp only
    rw [hval_u, hx_bits, hy_bits, hops_u]
    refine ⟨hd_gt, hd_lt, hd_dvd, ⟨p, q, hp, hq, hN_pq, hprime_or⟩, ?_⟩
    omega
  have hinst := hsym (K.xFactors (basisBitVec 64 j)) (K.yFactors (basisBitVec 64 j))
    rfl rfl (rsa2048_gt_one hRSA) hRSA.upper_2048 hSmooth hSqrt
  dsimp only at hinst
  rcases hinst with ⟨h1, h2, h3, h4, hops⟩
  refine ⟨hhalf, j, hj_lt, h1, h2, h3, h4, Nat.le_trans hops ?_⟩
  decide

-- Kernel axiom audit across all headline theorems in `5_SqrtNontriviality`:
#print axioms int_sq_eq_forces_trivial_mod
#print axioms rat_square_of_even_exponents
#print axioms crt_nontrivial_iff_sign_xor
#print axioms crtDiscrepancy_pm_mul_hom
#print axioms f2_hom_exact_half
#print axioms crt_four_roots_two_nontrivial
#print axioms kernel_derives_nontrivial_sqrt_and_half_density
#print axioms rsa2048_factoring_kernel_crt_idealized_2_pow_98
#print axioms rsa2048_factoring_kernel_crt_yield_penalized_2_pow_98_7
#print axioms rsa2048_factoring_kernel_crt_unfiltered_2_pow_101

end V3.SqrtNontriviality
