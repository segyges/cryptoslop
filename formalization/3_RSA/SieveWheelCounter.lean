import Mathlib.Data.Finset.Card
import Mathlib.Data.Nat.GCD.Basic
import Mathlib.Data.Real.Basic
import Mathlib.Tactic

/-!
# Mod-30 Wheel Sieve Density & 4-Bit Unary Saturating Counter (`«3_RSA».SieveWheelCounter`)

Pure-Mathlib formalization (zero axioms, zero heuristics):
1. Exact mod-30 coprime lattice-point count `mod30CoprimeCount = 576` and density
   `mod30CoprimeDensity = 576 / 900 = 16 / 25` (zero `native_decide`; proved via
   `Finset.range` → `List.range` bridge and kernel `decide`).
2. 4-bit unary saturating accumulator `satAdd4` (saturating at `8`), its fold
   `runUnaryCounter`, the exact invariant `runUnaryCounter hits = min 8 hits.sum`, and
   the zero-false-negatives theorem `unary_counter_zero_false_negatives`.
3. Per-lattice-point bit-operation accounting `rsaPerPointBitOps` (`656 / 25` at `c_cell = 41`).
-/

namespace Classiquant.RSA.SieveWheelCounter

/-! ### 1. Private `Finset.range` / `List.range` Bridge Lemmas -/

private lemma card_filter_range (n : ℕ) (p : ℕ → Prop) [DecidablePred p] :
    ((Finset.range n).filter p).card = (List.range n).countP (fun x => decide (p x)) := by
  induction n with
  | zero =>
    simp
  | succ n ih =>
    rw [Finset.range_add_one, Finset.filter_insert, List.range_succ, List.countP_append]
    by_cases h : p n
    · rw [if_pos h, Finset.card_insert_of_notMem (by simp), ih]
      simp [h]
    · rw [if_neg h, ih]
      simp [h]

private lemma sum_range_eq_list_sum (n : ℕ) (f : ℕ → ℕ) :
    (Finset.range n).sum f = ((List.range n).map f).sum := by
  induction n with
  | zero =>
    simp
  | succ n ih =>
    rw [Finset.sum_range_succ, List.range_succ, List.map_append, List.sum_append, ih]
    simp

/-! ### 2. Mod-30 Wheel Coprime Count & Density -/

/-- Number of residue pairs `(i, j) ∈ {0, ..., 29}²` with `gcd(gcd(i, j), 30) = 1`. -/
def mod30CoprimeCount : ℕ :=
  (Finset.range 30).sum (fun i =>
    ((Finset.range 30).filter (fun j => Nat.gcd (Nat.gcd i j) 30 = 1)).card)

/-- Exact count of mod-30 primitive residue pairs: `(2² - 1)(3² - 1)(5² - 1) = 3 · 8 · 24 = 576`. -/
theorem mod30CoprimeCount_eq : mod30CoprimeCount = 576 := by
  unfold mod30CoprimeCount
  rw [sum_range_eq_list_sum]
  simp_rw [card_filter_range]
  decide

/-- Fraction of lattice points surviving the mod-30 wheel filter: `576 / 900`. -/
noncomputable def mod30CoprimeDensity : ℝ := (mod30CoprimeCount : ℝ) / (900 : ℝ)

/-- Exact reduced density of the mod-30 wheel filter: `16 / 25`. -/
theorem mod30CoprimeDensity_eq : mod30CoprimeDensity = 16 / 25 := by
  unfold mod30CoprimeDensity
  rw [mod30CoprimeCount_eq]
  norm_num

/-! ### 3. 4-Bit Unary Saturating Sieve Counter & Zero False Negatives -/

/-- Saturating addition capped at `8` (modeling the 4-bit unary saturating counter). -/
def satAdd4 (c step : ℕ) : ℕ := min 8 (c + step)

/-- Threshold flag `c3Flag`: true iff the saturating counter has reached `8`. -/
def c3Flag (c : ℕ) : Bool := decide (8 ≤ c)

/-- Run the saturating counter from `0` over a list of sieve-hit increments. -/
def runUnaryCounter (hits : List ℕ) : ℕ := hits.foldl satAdd4 0

private lemma foldl_satAdd4 (hits : List ℕ) (init : ℕ) (hinit : init ≤ 8) :
    hits.foldl satAdd4 init = min 8 (init + hits.sum) := by
  induction hits generalizing init with
  | nil =>
    simp only [List.foldl_nil, List.sum_nil, Nat.add_zero]
    omega
  | cons h t ih =>
    simp only [List.foldl_cons, List.sum_cons]
    rw [ih (satAdd4 init h) (by unfold satAdd4; omega)]
    unfold satAdd4
    omega

/-- Exact state of the unary saturating counter after processing `hits`. -/
theorem runUnaryCounter_eq_min (hits : List ℕ) :
    runUnaryCounter hits = min 8 hits.sum := by
  unfold runUnaryCounter
  rw [foldl_satAdd4 hits 0 (by omega)]
  simp

/-- Any smooth candidate whose true sieve-hit sum is at least `8` triggers `c3Flag = true`. -/
theorem unary_counter_zero_false_negatives (hits : List ℕ) (hsmooth : 8 ≤ hits.sum) :
    c3Flag (runUnaryCounter hits) = true := by
  rw [runUnaryCounter_eq_min]
  unfold c3Flag
  simp [hsmooth]

/-! ### 4. Per-Point Bit-Operation Accounting -/

/-- Amortized per-lattice-point bit-operations given per-surviving-cell cost `c_cell`. -/
noncomputable def rsaPerPointBitOps (c_cell : ℝ) : ℝ := mod30CoprimeDensity * c_cell

/-- Exact per-point bit-operation cost at `c_cell = 41`: `(16 / 25) * 41 = 656 / 25 = 26.24`. -/
theorem rsaPerPointBitOps_41 : rsaPerPointBitOps 41 = 656 / 25 := by
  unfold rsaPerPointBitOps
  rw [mod30CoprimeDensity_eq]
  norm_num

/-- Upper bound on per-point bit-operations whenever `c_cell ≤ 41`. -/
theorem rsaPerPointBitOps_le {c_cell : ℝ} (hc : c_cell ≤ 41) :
    rsaPerPointBitOps c_cell ≤ 656 / 25 := by
  unfold rsaPerPointBitOps
  rw [mod30CoprimeDensity_eq]
  linarith

end Classiquant.RSA.SieveWheelCounter
