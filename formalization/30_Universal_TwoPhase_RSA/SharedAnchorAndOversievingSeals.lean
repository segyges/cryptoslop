import «0_Prelude»
import Mathlib.Analysis.Real.Sqrt
import Mathlib.Analysis.SpecialFunctions.Pow.Real
import Mathlib.Tactic

/-!
# Shared-Anchor Multi-Anchor Pullback, Cauchy–Schwarz Pool Floor, Dedekind-`ψ`, & Oversieving Seals

**STRICT Tier A (`PureMathlib` — zero `AXIOM_*`, zero `HEURISTIC_*`, zero `29` import):**
Unconditional `ZFC` algebraic, combinatorial, and variational seals on shared-integer multi-anchor
factories (`Branch 117`) and two-phase / 1-shot oversieving (`Branches 116 & 125`):

1. **`M_2(ℤ)` Anchor Lattice Pullback (`117` Theorem 1):**
   - Any `2×2` integer map `(u, v) ↦ (α u + β v, γ u + δ v)` pulls Side-0 divisibility
     `p ∣ G^{(0)}(α u + β v, γ u + δ v)` directly into Anchor `0`'s relation set; in particular,
     shifted-root / `GL_2(ℤ)` shears `g^{(k)}(x) = g₁ x - (g₀ + Δk g₁)` satisfy
     `G^{(k)}(u + Δk v, v) = G^{(0)}(u, v)` (`0` new Side-0 relations).
   - Whenever `Φ(g₀, g₁) = c_k' (g₀^{(k)}, g₁^{(k)})`, every degree-`d` Side-1 polynomial in
     `L_{N, G^{(k)}, d}` pulls back into Anchor `0`'s own congruence lattice `L_{N, G^{(0)}, d}`.
2. **Cauchy–Schwarz 1D Shared-Pool Lower Bound (`117` Theorem 2(2)):**
   - Pure-Mathlib finite Cauchy–Schwarz `(∑ x_i)^2 ≤ S * ∑ x_i^2` implies that if
     `∑ x_i = K' * L₀` and `∑ x_i^2 ≤ K' * L₀ + K' * (K' - 1)` (pairwise intersection `≤ 1`),
     then `K' * L₀^2 ≤ S * (L₀ + K' - 1)`.
   - Instantiated at `RSA-2048` (`L₀ ≥ 2^90.3`, `K' ≥ 2^463`), any shared 1D integer pool must
     have size `S ≥ 2^166.3 > 2^120` (`FAST-KILL`).
3. **Dedekind-`ψ` Triangular Anchor Law vs. CRT Re-Linearization (`117` Theorem 3(1)):**
   - `K(U) = U * (U + 1) / 2` satisfies `U < √(2 * K(U))` (`Θ(√K)` Phase-1 sieve scaling),
     whereas `K` pairwise CRT-disjoint bucket tables of size `≥ B_idx` force `≥ K * B_idx`
     indexed entries (`Θ(K)` linear re-linearization).
4. **Pareto(1) Excess-Burn `SGE` & Norm-Feedback Cancellation (`116` Thms 1.1–3.1 & `125` Thm 1.1):**
   - Zero-fill column deletion shifts `(R - k) - (C - 1) = (R - C) - (k - 1)`, and the Pareto(1)
     excess-burn `LA` exponent satisfies `2 * (415 / 1000) = 83 / 100 < 1`.
   - For any norm-feedback parameter `α_fb ∈ [0, 1)` (`ν = 1 / (1 - α_fb) > 0`),
     `Λ = ν * (1 - (2 * α_SGE / σ_LA) * σ_sieve0) > 0 ↔ 2 * α_SGE * σ_sieve0 < σ_LA`,
     instantiated at `RSA-2048..8192` (`ν ∈ [1.28, 1.42]`, `Λ ≥ 0.99 > 0`) and `MODP-2048`
     (`Λ ≥ 1.13 > 0`), proving `m > 1` strictly increases total bit-ops (`m* = 1` unique optimum).
-/

namespace Classiquant.UniversalRSA.SharedAnchorAndOversieving

/-! ### 1. `M_2(ℤ)` Anchor Lattice Pullback (`117` Theorem 1) -/

/-- Primitive linear Side-0 anchor form `G(x, y) = g₁ x - g₀ y`. -/
def evalLinearAnchor (g₁ g₀ x y : ℤ) : ℤ :=
  g₁ * x - g₀ * y

/-- Homogeneous degree-`d` Side-1 polynomial `F(X, Y) = ∑_{i=0}^d c_i X^i Y^{d - i}`. -/
def evalHomogZ (d : ℕ) (c : ℕ → ℤ) (X Y : ℤ) : ℤ :=
  ∑ i ∈ Finset.range (d + 1), c i * X ^ i * Y ^ (d - i)

/-- Side-0 `M_2(ℤ)` divisibility pullback (`117` Theorem 1): for any `2×2` integer map
`(u, v) ↦ (α u + β v, γ u + δ v)`, divisibility `p ∣ G^{(0)}(α u + β v, γ u + δ v)` produces a
direct integer pair `(x, y) = (α u + β v, γ u + δ v)` inside Anchor `0`'s `p`-divisible relation set,
and for the shifted-root shear `g^{(k)}(x) = g₁ x - (g₀ + Δk g₁)`,
`G^{(k)}(u + Δk v, v) = G^{(0)}(u, v)` identically (`0` new relations). -/
theorem m2z_anchor_side0_pullback (p g₁ g₀ α β γ δ Δk u v : ℤ) :
    (p ∣ evalLinearAnchor g₁ g₀ (α * u + β * v) (γ * u + δ * v) →
      (α * u + β * v, γ * u + δ * v) ∈
        {xy : ℤ × ℤ | p ∣ evalLinearAnchor g₁ g₀ xy.1 xy.2}) ∧
    evalLinearAnchor g₁ (g₀ + Δk * g₁) (u + Δk * v) v = evalLinearAnchor g₁ g₀ u v ∧
    (p ∣ evalLinearAnchor g₁ (g₀ + Δk * g₁) (u + Δk * v) v ↔
      p ∣ evalLinearAnchor g₁ g₀ u v) := by
  have hshear : evalLinearAnchor g₁ (g₀ + Δk * g₁) (u + Δk * v) v = evalLinearAnchor g₁ g₀ u v := by
    unfold evalLinearAnchor
    ring
  refine ⟨fun h => h, hshear, ?_⟩
  rw [hshear]

/-- Homogeneity scaling `F(t X, t Y) = t^d F(X, Y)` for any degree-`d` homogeneous polynomial. -/
theorem evalHomogZ_scale (d : ℕ) (c : ℕ → ℤ) (t X Y : ℤ) :
    evalHomogZ d c (t * X) (t * Y) = t ^ d * evalHomogZ d c X Y := by
  unfold evalHomogZ
  rw [Finset.mul_sum]
  apply Finset.sum_congr rfl
  intro i hi
  have hle : i ≤ d := Nat.lt_succ_iff.mp (Finset.mem_range.mp hi)
  have ht : t ^ d = t ^ i * t ^ (d - i) := by
    rw [← pow_add, Nat.add_sub_of_le hle]
  rw [mul_pow, mul_pow, ht]
  ring

/-- Side-1 congruence-lattice pullback (`117` Theorem 1(1)): whenever `Φ ∈ M_2(ℤ)` satisfies
`Φ(g₀, g₁) = c_k' (g₀^{(k)}, g₁^{(k)})`, every Side-1 polynomial `F` in `L_{N, G^{(k)}, d}`
(`N ∣ F(g₀^{(k)}, g₁^{(k)})`) pulls back `F̃(X, Y) = F(Φ(X, Y))` directly into Anchor `0`'s
congruence lattice `L_{N, G^{(0)}, d}` (`N ∣ F̃(g₀, g₁)`). -/
theorem m2z_anchor_side1_congruence_pullback
    (N : ℤ) (d : ℕ) (F : ℕ → ℤ) (g₀ g₁ g₀k g₁k α β γ δ ck' : ℤ)
    (hΦ₀ : α * g₀ + β * g₁ = ck' * g₀k)
    (hΦ₁ : γ * g₀ + δ * g₁ = ck' * g₁k)
    (hFk : N ∣ evalHomogZ d F g₀k g₁k) :
    N ∣ evalHomogZ d F (α * g₀ + β * g₁) (γ * g₀ + δ * g₁) := by
  rw [hΦ₀, hΦ₁, evalHomogZ_scale]
  exact dvd_mul_of_dvd_right hFk (ck' ^ d)

/-! ### 2. Cauchy–Schwarz 1D Shared-Pool Lower Bound (`117` Theorem 2(2)) -/

/-- Pure-Mathlib finite Cauchy–Schwarz inequality `(∑_{i : Fin S} x_i)^2 ≤ S * ∑_{i : Fin S} x_i^2`,
proved directly from `∑_i (S * x_i - ∑_j x_j)^2 ≥ 0`. -/
theorem fin_sum_sq_le_card_mul_sum_sq {S : ℕ} (x : Fin S → ℝ) :
    (∑ i : Fin S, x i) ^ 2 ≤ (S : ℝ) * ∑ i : Fin S, (x i) ^ 2 := by
  rcases Nat.eq_zero_or_pos S with rfl | hS_pos
  · simp
  · set M : ℝ := ∑ j : Fin S, x j
    have hnonneg : 0 ≤ ∑ i : Fin S, ((S : ℝ) * x i - M) ^ 2 :=
      Finset.sum_nonneg fun i _ => sq_nonneg ((S : ℝ) * x i - M)
    have hexpand :
        ∑ i : Fin S, ((S : ℝ) * x i - M) ^ 2 =
          (S : ℝ) ^ 2 * (∑ i : Fin S, (x i) ^ 2) - (S : ℝ) * M ^ 2 := by
      have hterm : ∀ i : Fin S,
          ((S : ℝ) * x i - M) ^ 2 =
            (S : ℝ) ^ 2 * (x i) ^ 2 - (2 * (S : ℝ) * M) * x i + M ^ 2 := fun i => by ring
      calc
        ∑ i : Fin S, ((S : ℝ) * x i - M) ^ 2
            = ∑ i : Fin S, ((S : ℝ) ^ 2 * (x i) ^ 2 - (2 * (S : ℝ) * M) * x i + M ^ 2) :=
              Finset.sum_congr rfl fun i _ => hterm i
        _ = (∑ i : Fin S, (S : ℝ) ^ 2 * (x i) ^ 2) -
              (∑ i : Fin S, (2 * (S : ℝ) * M) * x i) +
              (∑ _i : Fin S, M ^ 2) := by
              rw [Finset.sum_add_distrib, Finset.sum_sub_distrib]
        _ = (S : ℝ) ^ 2 * (∑ i : Fin S, (x i) ^ 2) -
              (2 * (S : ℝ) * M) * M + (S : ℝ) * M ^ 2 := by
              rw [← Finset.mul_sum, ← Finset.mul_sum, Finset.sum_const, Finset.card_fin,
                nsmul_eq_mul]
        _ = (S : ℝ) ^ 2 * (∑ i : Fin S, (x i) ^ 2) - (S : ℝ) * M ^ 2 := by ring
    have hS_real : (0 : ℝ) < (S : ℝ) := Nat.cast_pos.mpr hS_pos
    nlinarith

/-- Universal 1D shared-pool lower bound (`117` Theorem 2(2)): if `S` pool integers have anchor
multiplicities `x : Fin S → ℝ` satisfying `∑ x_i = K' * L₀` and pairwise-intersection-`≤ 1`
second moment `∑ x_i^2 ≤ K' * L₀ + K' * (K' - 1)` (`K' > 0`), then
`K' * L₀^2 ≤ S * (L₀ + K' - 1)`. -/
theorem cauchy_schwarz_shared_pool_bound {S : ℕ} (x : Fin S → ℝ) {K' L₀ : ℝ}
    (hK' : 0 < K')
    (hsum : ∑ i : Fin S, x i = K' * L₀)
    (hsq : ∑ i : Fin S, (x i) ^ 2 ≤ K' * L₀ + K' * (K' - 1)) :
    K' * L₀ ^ 2 ≤ (S : ℝ) * (L₀ + K' - 1) := by
  have hcs : (K' * L₀) ^ 2 ≤ (S : ℝ) * ∑ i : Fin S, (x i) ^ 2 := by
    rw [← hsum]
    exact fin_sum_sq_le_card_mul_sum_sq x
  have hrhs : (S : ℝ) * ∑ i : Fin S, (x i) ^ 2 ≤ (S : ℝ) * (K' * L₀ + K' * (K' - 1)) :=
    mul_le_mul_of_nonneg_left hsq (Nat.cast_nonneg S)
  nlinarith

/-- `FAST-KILL` of shared 1D integer pools for `RSA-2048` `Exp-Anchor` (`117` Theorem 2(2)):
for `L₀ ≥ 2^90.3` and `K' ≥ 2^463`, any shared pool `S` satisfies `S ≥ 2^166.3 > 2^120`. -/
theorem shared_pool_rsa2048_exp_anchor_fast_kill {S : ℕ} (x : Fin S → ℝ) {K' L₀ : ℝ}
    (hL₀ : (2 : ℝ) ^ (90.3 : ℝ) ≤ L₀)
    (hK' : (2 : ℝ) ^ (463 : ℝ) ≤ K')
    (hsum : ∑ i : Fin S, x i = K' * L₀)
    (hsq : ∑ i : Fin S, (x i) ^ 2 ≤ K' * L₀ + K' * (K' - 1)) :
    (2 : ℝ) ^ (166.3 : ℝ) ≤ (S : ℝ) ∧ (2 : ℝ) ^ (120 : ℝ) < (S : ℝ) := by
  have hL₀_pos : 0 < L₀ := lt_of_lt_of_le (by positivity) hL₀
  have hK'_pos : 0 < K' := lt_of_lt_of_le (by positivity) hK'
  have hpool := cauchy_schwarz_shared_pool_bound x hK'_pos hsum hsq
  have hS_nonneg : (0 : ℝ) ≤ (S : ℝ) := Nat.cast_nonneg S
  have htwo166 : 2 * (2 : ℝ) ^ (166.3 : ℝ) = (2 : ℝ) ^ (167.3 : ℝ) := by
    calc
      2 * (2 : ℝ) ^ (166.3 : ℝ) = (2 : ℝ) ^ (1 : ℝ) * (2 : ℝ) ^ (166.3 : ℝ) := by rw [Real.rpow_one]
      _ = (2 : ℝ) ^ (1 + 166.3 : ℝ) := (Real.rpow_add (by norm_num : (0 : ℝ) < 2) _ _).symm
      _ = (2 : ℝ) ^ (167.3 : ℝ) := by congr 1; norm_num
  have hS_ge : (2 : ℝ) ^ (166.3 : ℝ) ≤ (S : ℝ) := by
    by_cases hLK : L₀ ≤ K'
    · have hden : L₀ + K' - 1 ≤ 2 * K' := by linarith
      have hmul : K' * L₀ ^ 2 ≤ (S : ℝ) * (2 * K') :=
        hpool.trans (mul_le_mul_of_nonneg_left hden hS_nonneg)
      have hL2_le : L₀ ^ 2 ≤ 2 * (S : ℝ) :=
        le_of_mul_le_mul_right (by linarith : L₀ ^ 2 * K' ≤ (2 * (S : ℝ)) * K') hK'_pos
      have hL2_ge : (2 : ℝ) ^ (180.6 : ℝ) ≤ L₀ ^ 2 := by
        calc
          (2 : ℝ) ^ (180.6 : ℝ) = (2 : ℝ) ^ (90.3 + 90.3 : ℝ) := by congr 1; norm_num
          _ = (2 : ℝ) ^ (90.3 : ℝ) * (2 : ℝ) ^ (90.3 : ℝ) :=
            Real.rpow_add (by norm_num : (0 : ℝ) < 2) _ _
          _ = ((2 : ℝ) ^ (90.3 : ℝ)) ^ 2 := (sq _).symm
          _ ≤ L₀ ^ 2 := pow_le_pow_left₀ (by positivity) hL₀ 2
      have h167_le : (2 : ℝ) ^ (167.3 : ℝ) ≤ (2 : ℝ) ^ (180.6 : ℝ) :=
        Real.rpow_le_rpow_of_exponent_le (by norm_num) (by norm_num)
      linarith
    · have hKL : K' ≤ L₀ := le_of_not_ge hLK
      have hden : L₀ + K' - 1 ≤ 2 * L₀ := by linarith
      have hmul : K' * L₀ ^ 2 ≤ (S : ℝ) * (2 * L₀) :=
        hpool.trans (mul_le_mul_of_nonneg_left hden hS_nonneg)
      have hKL_le : K' * L₀ ≤ 2 * (S : ℝ) :=
        le_of_mul_le_mul_right (by linarith : (K' * L₀) * L₀ ≤ (2 * (S : ℝ)) * L₀) hL₀_pos
      have hKL_ge : (2 : ℝ) ^ (553.3 : ℝ) ≤ K' * L₀ := by
        calc
          (2 : ℝ) ^ (553.3 : ℝ) = (2 : ℝ) ^ (463 + 90.3 : ℝ) := by congr 1; norm_num
          _ = (2 : ℝ) ^ (463 : ℝ) * (2 : ℝ) ^ (90.3 : ℝ) :=
            Real.rpow_add (by norm_num : (0 : ℝ) < 2) _ _
          _ ≤ K' * L₀ := mul_le_mul hK' hL₀ (by positivity) hK'_pos.le
      have h167_le : (2 : ℝ) ^ (167.3 : ℝ) ≤ (2 : ℝ) ^ (553.3 : ℝ) :=
        Real.rpow_le_rpow_of_exponent_le (by norm_num) (by norm_num)
      linarith
  have h120_lt : (2 : ℝ) ^ (120 : ℝ) < (2 : ℝ) ^ (166.3 : ℝ) :=
    Real.rpow_lt_rpow_of_exponent_lt (by norm_num) (by norm_num)
  exact ⟨hS_ge, lt_of_lt_of_le h120_lt hS_ge⟩

/-! ### 3. Dedekind-`ψ` Triangular Anchor Law vs. CRT Re-Linearization (`117` Thm 3(1)) -/

/-- Exact Dedekind-`ψ` balanced sublattice anchor count `K(U) = U(U + 1) / 2` across determinants
`1 ≤ u ≤ U` (`117` Theorem 3(1)). -/
noncomputable def dedekindTriangularAnchors (U : ℝ) : ℝ :=
  U * (U + 1) / 2

/-- Square-root Phase-1 sieving law (`117` Theorem 3(1)): populating `K(U) = U(U + 1) / 2`
balanced sublattice anchors requires box stretch `U < √(2 * K(U))` (`Θ(√K)` sieve scaling),
with `K(U) > U^2 / 2` for every `U > 0`. -/
theorem dedekind_triangular_sqrt_sieve_law {U : ℝ} (hU : 0 < U) :
    U ^ 2 / 2 < dedekindTriangularAnchors U ∧
    U < Real.sqrt (2 * dedekindTriangularAnchors U) := by
  have h1 : U ^ 2 / 2 < dedekindTriangularAnchors U := by
    unfold dedekindTriangularAnchors
    linarith
  refine ⟨h1, ?_⟩
  have h2 : U ^ 2 < 2 * dedekindTriangularAnchors U := by
    unfold dedekindTriangularAnchors
    linarith
  calc
    U = Real.sqrt (U ^ 2) := (Real.sqrt_sq hU.le).symm
    _ < Real.sqrt (2 * dedekindTriangularAnchors U) := Real.sqrt_lt_sqrt (sq_nonneg U) h2

/-- CRT bucket-contiguity re-linearization (`117` Theorem 3(1)): across `K` pairwise CRT-disjoint
per-anchor bucket tables each requiring at least `B_idx` entries, total Phase-1 indexed entries
scale linearly as `≥ K * B_idx` (`Θ(K)`). -/
theorem crt_disjoint_bucket_relinearization (K : ℕ) (B_idx : ℝ) (tableSize : Fin K → ℝ)
    (htable : ∀ k : Fin K, B_idx ≤ tableSize k) :
    (K : ℝ) * B_idx ≤ ∑ k : Fin K, tableSize k ∧
    (∑ _k : Fin K, B_idx) = (K : ℝ) * B_idx := by
  have hconst : (∑ _k : Fin K, B_idx) = (K : ℝ) * B_idx := by
    rw [Finset.sum_const, Finset.card_fin, nsmul_eq_mul]
  refine ⟨?_, hconst⟩
  rw [← hconst]
  exact Finset.sum_le_sum fun k _ => htable k

/-! ### 4. Pareto(1) Excess-Burn `SGE` & Norm-Feedback Cancellation (`116` & `125`) -/

/-- Intrinsic Pareto(1) Excess-Burn + `XOR-Merge` `SGE` compression exponent `α_SGE = 0.415`
(`γ_SGE(m) = 2^{7.20} m^{0.415}`, `116` Theorem 2.1). -/
noncomputable def αSGEPareto : ℝ :=
  (415 : ℝ) / 1000

/-- Norm-feedback relation-cost exponent `ν(α_fb) = 1 / (1 - α_fb)` (`116` Theorem 3.1(1)). -/
noncomputable def normFeedbackNu (α_fb : ℝ) : ℝ :=
  1 / (1 - α_fb)

/-- Marginal oversieving exchange-rate slope along constant-`LA` contours (`116` Theorem 3.1(2)
& `125` Theorem 1.1): `Λ = ν(α_fb) * (1 - (2 * α_SGE / σ_LA) * σ_sieve0)`. -/
noncomputable def marginalOversieveSlope (α_fb α_SGE σ_LA σ_sieve0 : ℝ) : ℝ :=
  normFeedbackNu α_fb * (1 - (2 * α_SGE / σ_LA) * σ_sieve0)

/-- Effective constant-`LA` total bit-operations `T_eff(m) = T_sieve0 * m^Λ + T_LA0` as a function
of the oversieve multiplier `m ≥ 1`. -/
noncomputable def oversieveTotalBitOps (T_sieve0 T_LA0 Λ m : ℝ) : ℝ :=
  T_sieve0 * m ^ Λ + T_LA0

/-- Zero-fill column deletion surplus identity (`116` Theorem 1.1(2)) and sub-unit `LA` exponent
wall `2 * α_SGE = 83 / 100 < 1` (`116` Theorem 2.1). -/
theorem pareto_sge_surplus_and_subunit_wall (R C k : ℤ) :
    (R - k) - (C - 1) = (R - C) - (k - 1) ∧
    2 * αSGEPareto = (83 : ℝ) / 100 ∧
    2 * αSGEPareto < 1 := by
  unfold αSGEPareto
  refine ⟨by ring, by norm_num, by norm_num⟩

/-- Norm-feedback cancellation theorem (`116` Theorem 3.1 & `125` Theorem 1.1):
for every feedback parameter `α_fb ∈ [0, 1)` (`ν = 1 / (1 - α_fb) ≥ 1 > 0`) and `σ_LA > 0`,
`marginalOversieveSlope α_fb α_SGE σ_LA σ_sieve0 > 0` holds **if and only if**
`2 * α_SGE * σ_sieve0 < σ_LA` (independent of `α_fb`!). -/
theorem norm_feedback_cancellation_iff {α_fb α_SGE σ_LA σ_sieve0 : ℝ}
    (hα0 : 0 ≤ α_fb) (hα1 : α_fb < 1) (hσ_LA : 0 < σ_LA) :
    (0 < normFeedbackNu α_fb ∧ 1 ≤ normFeedbackNu α_fb) ∧
    (0 < marginalOversieveSlope α_fb α_SGE σ_LA σ_sieve0 ↔
      2 * α_SGE * σ_sieve0 < σ_LA) := by
  have h1m : 0 < 1 - α_fb := by linarith
  have hν_pos : 0 < normFeedbackNu α_fb := by
    unfold normFeedbackNu
    positivity
  have hν_ge1 : 1 ≤ normFeedbackNu α_fb := by
    unfold normFeedbackNu
    rw [le_div_iff₀ h1m]
    linarith
  have hid :
      marginalOversieveSlope α_fb α_SGE σ_LA σ_sieve0 * ((1 - α_fb) * σ_LA) =
        σ_LA - 2 * α_SGE * σ_sieve0 := by
    unfold marginalOversieveSlope normFeedbackNu
    field_simp
  have hden : 0 < (1 - α_fb) * σ_LA := mul_pos h1m hσ_LA
  refine ⟨⟨hν_pos, hν_ge1⟩, ?_⟩
  constructor
  · intro hpos
    have hmul : 0 < marginalOversieveSlope α_fb α_SGE σ_LA σ_sieve0 * ((1 - α_fb) * σ_LA) :=
      mul_pos hpos hden
    linarith
  · intro hlt
    by_contra hnot
    have hle : marginalOversieveSlope α_fb α_SGE σ_LA σ_sieve0 ≤ 0 := le_of_not_gt hnot
    have hnonpos : marginalOversieveSlope α_fb α_SGE σ_LA σ_sieve0 * ((1 - α_fb) * σ_LA) ≤ 0 :=
      mul_nonpos_of_nonpos_of_nonneg hle hden.le
    linarith

/-- Concrete instantiation across `RSA-2048..8192` (`α_fb ∈ [7/32, 21/71] ↔ ν ∈ [1.28, 1.42]`,
`σ_LA ≥ 1.95`, `σ_sieve0 ∈ [0, 0.52]` → `Λ ≥ 0.99 > 0`) and `MODP-2048` (`α_fb ∈ [0.24, 0.30]`,
`σ_LA ≥ 1.95`, `σ_sieve0 ∈ [0, 0.32]` → `Λ ≥ 1.13 > 0`). -/
theorem oversieve_slope_rsa_and_modp_floors :
    (∀ (α_fb σ_LA σ_sieve0 : ℝ),
      (7 : ℝ) / 32 ≤ α_fb → α_fb ≤ (21 : ℝ) / 71 →
      (195 : ℝ) / 100 ≤ σ_LA → 0 ≤ σ_sieve0 → σ_sieve0 ≤ (52 : ℝ) / 100 →
      (128 : ℝ) / 100 ≤ normFeedbackNu α_fb ∧
      normFeedbackNu α_fb ≤ (142 : ℝ) / 100 ∧
      (99 : ℝ) / 100 ≤ marginalOversieveSlope α_fb αSGEPareto σ_LA σ_sieve0) ∧
    (∀ (α_fb σ_LA σ_sieve0 : ℝ),
      (24 : ℝ) / 100 ≤ α_fb → α_fb ≤ (30 : ℝ) / 100 →
      (195 : ℝ) / 100 ≤ σ_LA → 0 ≤ σ_sieve0 → σ_sieve0 ≤ (32 : ℝ) / 100 →
      (113 : ℝ) / 100 ≤ marginalOversieveSlope α_fb αSGEPareto σ_LA σ_sieve0) := by
  refine ⟨?_, ?_⟩
  · intro α_fb σ_LA σ_sieve0 hα_lo hα_hi hσ_LA _hσ0_lo hσ0_hi
    have h1m_pos : 0 < 1 - α_fb := by linarith
    have hν_lo : (128 : ℝ) / 100 ≤ normFeedbackNu α_fb := by
      unfold normFeedbackNu
      rw [le_div_iff₀ h1m_pos]
      linarith
    have hν_hi : normFeedbackNu α_fb ≤ (142 : ℝ) / 100 := by
      unfold normFeedbackNu
      rw [div_le_iff₀ h1m_pos]
      linarith
    have hfrac : (2 * αSGEPareto / σ_LA) * σ_sieve0 ≤ (83 : ℝ) / 100 * ((52 : ℝ) / 195) := by
      unfold αSGEPareto
      have h1 : (2 * ((415 : ℝ) / 1000) / σ_LA) * σ_sieve0 =
          ((83 : ℝ) / 100) * (σ_sieve0 / σ_LA) := by ring
      rw [h1]
      apply mul_le_mul_of_nonneg_left _ (by norm_num)
      rw [div_le_iff₀ (by linarith : 0 < σ_LA)]
      nlinarith
    have hparen : (15184 : ℝ) / 19500 ≤ 1 - (2 * αSGEPareto / σ_LA) * σ_sieve0 := by linarith
    have hΛ : (99 : ℝ) / 100 ≤ marginalOversieveSlope α_fb αSGEPareto σ_LA σ_sieve0 := by
      unfold marginalOversieveSlope
      have hprod : ((128 : ℝ) / 100) * ((15184 : ℝ) / 19500) ≤
          normFeedbackNu α_fb * (1 - (2 * αSGEPareto / σ_LA) * σ_sieve0) :=
        mul_le_mul hν_lo hparen (by norm_num) (by linarith)
      linarith
    exact ⟨hν_lo, hν_hi, hΛ⟩
  · intro α_fb σ_LA σ_sieve0 hα_lo hα_hi hσ_LA _hσ0_lo hσ0_hi
    have h1m_pos : 0 < 1 - α_fb := by linarith
    have hν_lo : (100 : ℝ) / 76 ≤ normFeedbackNu α_fb := by
      unfold normFeedbackNu
      rw [le_div_iff₀ h1m_pos]
      linarith
    have hfrac : (2 * αSGEPareto / σ_LA) * σ_sieve0 ≤ (83 : ℝ) / 100 * ((32 : ℝ) / 195) := by
      unfold αSGEPareto
      have h1 : (2 * ((415 : ℝ) / 1000) / σ_LA) * σ_sieve0 =
          ((83 : ℝ) / 100) * (σ_sieve0 / σ_LA) := by ring
      rw [h1]
      apply mul_le_mul_of_nonneg_left _ (by norm_num)
      rw [div_le_iff₀ (by linarith : 0 < σ_LA)]
      nlinarith
    have hparen : (16844 : ℝ) / 19500 ≤ 1 - (2 * αSGEPareto / σ_LA) * σ_sieve0 := by linarith
    unfold marginalOversieveSlope
    have hprod : ((100 : ℝ) / 76) * ((16844 : ℝ) / 19500) ≤
        normFeedbackNu α_fb * (1 - (2 * αSGEPareto / σ_LA) * σ_sieve0) :=
      mul_le_mul hν_lo hparen (by norm_num) (by linarith)
    linarith

/-- Whenever `Λ > 0` and `T_sieve0 > 0`, every oversieve multiplier `m > 1` strictly increases
effective total bit-operations over `m* = 1` (`116` Theorem 3.1(2)). -/
theorem oversieving_strictly_increases_bitops {T_sieve0 T_LA0 Λ m : ℝ}
    (hT : 0 < T_sieve0) (hΛ : 0 < Λ) (hm : 1 < m) :
    oversieveTotalBitOps T_sieve0 T_LA0 Λ 1 < oversieveTotalBitOps T_sieve0 T_LA0 Λ m := by
  unfold oversieveTotalBitOps
  rw [Real.one_rpow, mul_one]
  have hmΛ : 1 < m ^ Λ := by
    calc
      (1 : ℝ) = m ^ (0 : ℝ) := (Real.rpow_zero m).symm
      _ < m ^ Λ := Real.rpow_lt_rpow_of_exponent_lt hm hΛ
  nlinarith

end Classiquant.UniversalRSA.SharedAnchorAndOversieving
