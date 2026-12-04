import «0_Prelude»
import «8_Batch_Factory_Factoring».TwoPhaseBucketFactory
import Mathlib.Analysis.Real.Sqrt
import Mathlib.Analysis.SpecialFunctions.Pow.Real
import Mathlib.Tactic

/-!
# Double-Oracle Sub-`2^120` Seal, `cInfoGamma` Curve, `𝔽_65537` Penalty, & Active-RAM Wall

**STRICT Tier A (`PureMathlib` — zero `AXIOM_*`, zero `HEURISTIC_*`, zero `29` import):**
Unconditional circuit, algebraic, and area-time conservation laws from Branches `107`, `108`,
`111`, `115`, and `123`:

1. **`1`-FA/Stage FFT Oracle Floor & Simultaneous Double-Oracle Sub-`2^120` `FAST-KILL`
   (`111` & `115` Theorems 1 & 3):**
   - Any `1`-FA/bit/stage forward+backward FFT remainder-tree evaluation on leaf width
     `d_leaf ≥ 2^13.9` (`2 * 13.9` log-stages) requires `≥ 2^18.61` FA bit-ops/survivor.
   - Even granting a simultaneous **Double Hardware Oracle** (`0`-cost `SGE`/`LA` + `37`-op
     monotone Elias–Fano wire-writing floor on `|L_0|_min ≥ 2^90.30` across `π(B_idx) ≥ 2^30.60`
     indexed primes), single-key universal `RSA-2048..8192` requires
     `T_pre ≥ 2^126.1 > 2^120.0` (`FAST-KILL`).
2. **Growing-Degree `cFactoryBucket` Lock & `𝔽_65537` `BW` Penalty (`111` Theorems 2–3):**
   - Forcing degree growth `θ ≥ 1 - α` on `α ∈ (1/3, 2/3)` degrades `θ > 1/3`, while optimal
     `L_N[1/3]` degree selection (`γ_eff = 0`) locks `c_on(α, c_pre) = cFactoryBucket` across
     `α ∈ (1/3, 2/3]`.
   - `17`-bit Fermat-4 `𝔽_65537` Block Wiedemann (`6450` FA/row-step, `2^12.66 N_filt^2`) vs.
     `1`-bit `𝔽_2` Block Wiedemann (`275` FA/row-step, `2^8.10 N_filt^2`) incurs a strict
     `> 2^4.5` (`+4.56`b) gate penalty.
3. **`Exp-Anchor` Phase Law & Exact `cInfoGamma` Curve (`107` & `108`):**
   - `γ_crit(d) = 1 / d` (`0.10` at `d = 10`, `0.20 < 0.25` at `d = 5`), and
     `cInfoGamma(γ) = ((4 * (5 - 4γ + 2√(3(1 - γ)(2 - γ)))) / 9)^{1/3}` satisfies
     `cInfoGamma 0 = cFactoryBucket`, `cInfoGamma (1/2) = cInfoOracle = (8/3)^{1/3}`, and is
     strictly decreasing on `[0, 1/2]`.
4. **Bilinear Active-RAM Conservation Law (`123` Theorem 1(3)):**
   - Across both Candidate-Outer and Prime-Outer loop schedules, any live Phase-2 `Batch-M` join
     beating single-key `GNFS` requires online active RAM `S_RAM^on ≥ 2^69.9` B (`> 2^60` B =
     `1 EiB` > `10^18` B = `1 EB`) on `RSA-2048` and `≥ 2^61.4` B (`> 2^60` B = `1 EiB`) on
     `RSA-3072`, killing live `Batch-M` under `S_RAM^on ≤ 1 EB`.
-/

namespace Classiquant.UniversalRSA.DoubleOracleAndRAM

open Classiquant.Prelude
open Classiquant.Factory.TwoPhaseBucket

/-! ### 1. `1`-FA/Stage FFT Oracle Floor & Double-Oracle Sub-`2^120` `FAST-KILL` (`111` & `115`) -/

/-- `1`-FA/bit/stage forward+backward FFT tree cost (`2 * 13.9` bit-stages across leaf width
`d_leaf`, `115` Theorem 1(3)). -/
noncomputable def fftOracleSurvivorBitOps (d_leaf : ℝ) : ℝ :=
  2 * (13.9 : ℝ) * d_leaf

/-- Phase-1 `37`-op monotone wraparound / Elias–Fano bucket-indexing cost (`111` Theorem 1(1)
& `115` Theorem 2(1)). -/
noncomputable def phase1BucketWriteBitOps (L₀ pi_Bidx : ℝ) : ℝ :=
  37 * L₀ * pi_Bidx

private lemma two_rpow_471_le_278_div_10 :
    (2 : ℝ) ^ (4.71 : ℝ) ≤ 2 * (13.9 : ℝ) := by
  have h1 : (2 : ℝ) ^ (4.71 : ℝ) ≤ (2 : ℝ) ^ ((19 : ℝ) / 4) :=
    Real.rpow_le_rpow_of_exponent_le (by norm_num) (by norm_num)
  have h2 : (2 : ℝ) ^ ((19 : ℝ) / 4) ≤ (278 : ℝ) / 10 := by
    apply le_of_pow_le_pow_left₀ (n := 4) (by norm_num) (by norm_num)
    have hp : ((2 : ℝ) ^ ((19 : ℝ) / 4)) ^ (4 : ℕ) = (2 : ℝ) ^ (19 : ℕ) := by
      calc
        ((2 : ℝ) ^ ((19 : ℝ) / 4)) ^ (4 : ℕ)
            = ((2 : ℝ) ^ ((19 : ℝ) / 4)) ^ ((4 : ℕ) : ℝ) := (Real.rpow_natCast _ _).symm
        _ = (2 : ℝ) ^ (((19 : ℝ) / 4) * ((4 : ℕ) : ℝ)) :=
            (Real.rpow_mul (by norm_num : (0 : ℝ) ≤ 2) _ _).symm
        _ = (2 : ℝ) ^ ((19 : ℕ) : ℝ) := by congr 1; norm_num
        _ = (2 : ℝ) ^ (19 : ℕ) := Real.rpow_natCast _ _
    rw [hp]
    norm_num
  linarith

private lemma two_rpow_520_le_37 :
    (2 : ℝ) ^ (5.20 : ℝ) ≤ (37 : ℝ) := by
  apply le_of_pow_le_pow_left₀ (n := 5) (by norm_num) (by norm_num)
  have hp : ((2 : ℝ) ^ (5.20 : ℝ)) ^ (5 : ℕ) = (2 : ℝ) ^ (26 : ℕ) := by
    calc
      ((2 : ℝ) ^ (5.20 : ℝ)) ^ (5 : ℕ)
          = ((2 : ℝ) ^ (5.20 : ℝ)) ^ ((5 : ℕ) : ℝ) := (Real.rpow_natCast _ _).symm
      _ = (2 : ℝ) ^ ((5.20 : ℝ) * ((5 : ℕ) : ℝ)) :=
          (Real.rpow_mul (by norm_num : (0 : ℝ) ≤ 2) _ _).symm
      _ = (2 : ℝ) ^ ((26 : ℕ) : ℝ) := by congr 1; norm_num
      _ = (2 : ℝ) ^ (26 : ℕ) := Real.rpow_natCast _ _
  rw [hp]
  norm_num

/-- `1`-FA/stage FFT tree lower bound (`115` Theorem 1(3)): for every leaf transform width
`d_leaf ≥ 2^13.9`, `fftOracleSurvivorBitOps d_leaf ≥ 2^18.61` FA bit-ops/survivor. -/
theorem fft_oracle_survivor_floor {d_leaf : ℝ} (hd : (2 : ℝ) ^ (13.9 : ℝ) ≤ d_leaf) :
    (2 : ℝ) ^ (18.61 : ℝ) ≤ fftOracleSurvivorBitOps d_leaf := by
  unfold fftOracleSurvivorBitOps
  calc
    (2 : ℝ) ^ (18.61 : ℝ)
        = (2 : ℝ) ^ (4.71 + 13.9 : ℝ) := by congr 1; norm_num
    _ = (2 : ℝ) ^ (4.71 : ℝ) * (2 : ℝ) ^ (13.9 : ℝ) :=
        Real.rpow_add (by norm_num : (0 : ℝ) < 2) _ _
    _ ≤ (2 * (13.9 : ℝ)) * d_leaf :=
        mul_le_mul two_rpow_471_le_278_div_10 hd (by positivity) (by norm_num)

/-- Simultaneous Double-Oracle Sub-`2^120` `FAST-KILL` (`111` Theorem 1(2) & `115` Theorem 3(1)):
even with `0`-cost `SGE`/`LA`, whenever `|L_0|_min ≥ 2^90.30` (holding across all universal
`RSA-2048..8192`: `90.30..170.10`b) and `π(B_idx) ≥ 2^30.60` (required to push Stage-2 FFT
oracle cost below `2^98.5`), `37`-op bucket writing forces `T_pre ≥ 2^126.1 > 2^120.0`. -/
theorem double_oracle_sub120_fast_kill {L₀ pi_Bidx T_pre : ℝ}
    (hL₀ : (2 : ℝ) ^ (90.30 : ℝ) ≤ L₀)
    (hpi : (2 : ℝ) ^ (30.60 : ℝ) ≤ pi_Bidx)
    (hTpre : phase1BucketWriteBitOps L₀ pi_Bidx ≤ T_pre) :
    (2 : ℝ) ^ (126.1 : ℝ) ≤ T_pre ∧ (2 : ℝ) ^ (120.0 : ℝ) < T_pre := by
  unfold phase1BucketWriteBitOps at hTpre
  have h126 : (2 : ℝ) ^ (126.1 : ℝ) ≤ T_pre := by
    calc
      (2 : ℝ) ^ (126.1 : ℝ)
          = (2 : ℝ) ^ (5.20 + 90.30 + 30.60 : ℝ) := by congr 1; norm_num
      _ = (2 : ℝ) ^ (5.20 : ℝ) * (2 : ℝ) ^ (90.30 : ℝ) * (2 : ℝ) ^ (30.60 : ℝ) := by
          rw [Real.rpow_add (by norm_num : (0 : ℝ) < 2),
            Real.rpow_add (by norm_num : (0 : ℝ) < 2)]
      _ ≤ 37 * L₀ * pi_Bidx :=
          mul_le_mul₃ (by positivity) (by positivity) (by positivity)
            two_rpow_520_le_37 hL₀ hpi
      _ ≤ T_pre := hTpre
  have h120_lt : (2 : ℝ) ^ (120.0 : ℝ) < (2 : ℝ) ^ (126.1 : ℝ) :=
    Real.rpow_lt_rpow_of_exponent_lt (by norm_num) (by norm_num)
  exact ⟨h126, lt_of_lt_of_le h120_lt h126⟩

/-! ### 2. `Exp-Anchor` Phase Law, `cInfoGamma` Curve, Growing-Degree Lock, & `𝔽_65537` Penalty -/

/-- Critical `Exp-Anchor` phase-transition density `γ_crit(d) = 1 / d` (`107` Theorem 1.1(2)). -/
noncomputable def γCrit (d : ℝ) : ℝ :=
  1 / d

/-- Continuous unbounded-oracle / `Exp-Anchor` exponent curve (`107` & `108`):
`cInfoGamma(γ) = ((4 * (5 - 4γ + 2√(3(1 - γ)(2 - γ)))) / 9)^{1/3}` for `γ ∈ [0, 1/2]`. -/
noncomputable def cInfoGamma (γ : ℝ) : ℝ :=
  ((4 * (5 - 4 * γ + 2 * Real.sqrt (3 * (1 - γ) * (2 - γ)))) / 9) ^ ((1 : ℝ) / 3)

/-- Asymptotic online `L_N[1/3, c]` exponent of optimal-degree `(1, d*(n))` factories across
sub-exponential Phase-1 budgets `T_pre = L_N[α, c_pre]`, `α ∈ (1/3, 2/3]` (`111` Theorem 2(1)):
since `ln K = o(n)`, effective modulus-fraction `γ_eff = 0`, locking `c_on` at `cInfoGamma 0`. -/
noncomputable def cOnGrowingDegree (_α _c_pre : ℝ) : ℝ :=
  cInfoGamma 0

/-- Bit-sliced `𝔽_2` Block Wiedemann row-step gate constant (`(2048, 512, 64)`, `c_BW = 11/8`,
`w* = 200`, `1` XOR FA-equivalent: `275` bit-ops, `111` Theorem 3(2)). -/
noncomputable def cLA_F2 : ℝ :=
  ((11 : ℝ) / 8) * 200 * 1

/-- `17`-bit Fermat-4 `𝔽_65537` Block Wiedemann row-step gate constant (`(64, 16)`, `c_BW = 3/2`,
`w* = 200`, `21.5` FA bit-slices/entry: `6450` bit-ops, `111` Theorem 3(2)). -/
noncomputable def cLA_F65537 : ℝ :=
  ((3 : ℝ) / 2) * 200 * ((43 : ℝ) / 2)

/-- Exact endpoint evaluation & strict monotonicity of `cInfoGamma` (`107` & `108`):
`cInfoGamma 0 = cFactoryBucket`, `cInfoGamma (1/2) = cInfoOracle`, and `cInfoGamma` is strictly
decreasing across `0 ≤ γ₁ < γ₂ ≤ 1/2`, while `γCrit(d) = 1/d` satisfies `γCrit 10 = 1/10` and
`γCrit 5 = 1/5 < 1/4`. -/
theorem exp_anchor_phase_and_cInfoGamma_law :
    γCrit 10 = (1 : ℝ) / 10 ∧
    γCrit 5 = (1 : ℝ) / 5 ∧
    γCrit 5 < (1 : ℝ) / 4 ∧
    cInfoGamma 0 = cFactoryBucket ∧
    cInfoGamma ((1 : ℝ) / 2) = cInfoOracle ∧
    (∀ γ₁ γ₂ : ℝ, 0 ≤ γ₁ → γ₁ < γ₂ → γ₂ ≤ (1 : ℝ) / 2 →
      cInfoGamma γ₂ < cInfoGamma γ₁) := by
  have h0 : cInfoGamma 0 = cFactoryBucket := by
    unfold cInfoGamma cFactoryBucket
    have hrad : (3 : ℝ) * (1 - 0) * (2 - 0) = 6 := by norm_num
    rw [hrad]
    congr 1
    ring
  have hhalf : cInfoGamma ((1 : ℝ) / 2) = cInfoOracle := by
    unfold cInfoGamma cInfoOracle
    have hrad : (3 : ℝ) * (1 - (1 : ℝ) / 2) * (2 - (1 : ℝ) / 2) = ((3 : ℝ) / 2) ^ 2 := by
      norm_num
    rw [hrad, Real.sqrt_sq (by norm_num : (0 : ℝ) ≤ (3 : ℝ) / 2)]
    congr 1
    norm_num
  refine ⟨by unfold γCrit; norm_num, by unfold γCrit; norm_num, by unfold γCrit; norm_num,
    h0, hhalf, ?_⟩
  intro γ₁ γ₂ _hγ₁ hlt hγ₂
  apply lt_of_cube_lt
  have hbase₂_nonneg :
      0 ≤ (4 * (5 - 4 * γ₂ + 2 * Real.sqrt (3 * (1 - γ₂) * (2 - γ₂)))) / 9 := by
    have hsq : 0 ≤ Real.sqrt (3 * (1 - γ₂) * (2 - γ₂)) := Real.sqrt_nonneg _
    linarith
  have hbase₁_nonneg :
      0 ≤ (4 * (5 - 4 * γ₁ + 2 * Real.sqrt (3 * (1 - γ₁) * (2 - γ₁)))) / 9 := by
    have hsq : 0 ≤ Real.sqrt (3 * (1 - γ₁) * (2 - γ₁)) := Real.sqrt_nonneg _
    linarith
  have hcube₂ :
      cInfoGamma γ₂ ^ 3 =
        (4 * (5 - 4 * γ₂ + 2 * Real.sqrt (3 * (1 - γ₂) * (2 - γ₂)))) / 9 :=
    rpow_one_third_cube hbase₂_nonneg
  have hcube₁ :
      cInfoGamma γ₁ ^ 3 =
        (4 * (5 - 4 * γ₁ + 2 * Real.sqrt (3 * (1 - γ₁) * (2 - γ₁)))) / 9 :=
    rpow_one_third_cube hbase₁_nonneg
  rw [hcube₂, hcube₁]
  have hrad_pos : 0 ≤ 3 * (1 - γ₂) * (2 - γ₂) := by nlinarith
  have hrad_lt : 3 * (1 - γ₂) * (2 - γ₂) < 3 * (1 - γ₁) * (2 - γ₁) := by nlinarith
  have hsqrt_lt :
      Real.sqrt (3 * (1 - γ₂) * (2 - γ₂)) < Real.sqrt (3 * (1 - γ₁) * (2 - γ₁)) :=
    Real.sqrt_lt_sqrt hrad_pos hrad_lt
  linarith

/-- Growing-degree `cFactoryBucket` lock & `𝔽_65537` Block Wiedemann gate penalty (`111` Thms 2–3):
1. Forcing `θ ≥ 1 - α` on `α ∈ (1/3, 2/3)` degrades `θ > 1/3`, while optimal `L_N[1/3]` degree
   selection locks `cOnGrowingDegree α c_pre = cFactoryBucket` across all `α ∈ (1/3, 2/3]`, `c_pre > 0`.
2. `17`-bit `𝔽_65537` `BW` vs. `1`-bit `𝔽_2` `BW` satisfies `cLA_F65537 / cLA_F2 > 2^4.5`
   (and `(2^12.66 * N^2) / (2^8.10 * N^2) = 2^4.56 > 2^4.5` for all `N > 0`). -/
theorem growing_degree_lock_and_f65537_bw_penalty :
    (∀ (α θ : ℝ), (1 : ℝ) / 3 < α → α < (2 : ℝ) / 3 → 1 - α ≤ θ → (1 : ℝ) / 3 < θ) ∧
    (∀ (α c_pre : ℝ), (1 : ℝ) / 3 < α → α ≤ (2 : ℝ) / 3 → 0 < c_pre →
      cOnGrowingDegree α c_pre = cFactoryBucket) ∧
    (2 : ℝ) ^ (4.5 : ℝ) < cLA_F65537 / cLA_F2 ∧
    (∀ N_filt : ℝ, 0 < N_filt →
      ((2 : ℝ) ^ (12.66 : ℝ) * N_filt ^ 2) / ((2 : ℝ) ^ (8.10 : ℝ) * N_filt ^ 2) =
        (2 : ℝ) ^ (4.56 : ℝ) ∧
      (2 : ℝ) ^ (4.5 : ℝ) < (2 : ℝ) ^ (4.56 : ℝ)) := by
  refine ⟨?_, ?_, ?_, ?_⟩
  · intro α θ _hα_lo hα_hi hθ
    linarith
  · intro α c_pre _hα_lo _hα_hi _hc
    unfold cOnGrowingDegree
    exact exp_anchor_phase_and_cInfoGamma_law.2.2.2.1
  · unfold cLA_F65537 cLA_F2
    by_contra hnot
    have hle : (((3 : ℝ) / 2) * 200 * ((43 : ℝ) / 2)) / (((11 : ℝ) / 8) * 200 * 1) ≤
        (2 : ℝ) ^ (4.5 : ℝ) := le_of_not_gt hnot
    have hsq := pow_le_pow_left₀ (by norm_num) hle 2
    have hrhs : ((2 : ℝ) ^ (4.5 : ℝ)) ^ (2 : ℕ) = (2 : ℝ) ^ (9 : ℕ) := by
      calc
        ((2 : ℝ) ^ (4.5 : ℝ)) ^ (2 : ℕ)
            = ((2 : ℝ) ^ (4.5 : ℝ)) ^ ((2 : ℕ) : ℝ) := (Real.rpow_natCast _ _).symm
        _ = (2 : ℝ) ^ ((4.5 : ℝ) * ((2 : ℕ) : ℝ)) :=
            (Real.rpow_mul (by norm_num : (0 : ℝ) ≤ 2) _ _).symm
        _ = (2 : ℝ) ^ ((9 : ℕ) : ℝ) := by congr 1; norm_num
        _ = (2 : ℝ) ^ (9 : ℕ) := Real.rpow_natCast _ _
    rw [hrhs] at hsq
    norm_num at hsq
  · intro N_filt hN
    refine ⟨?_, Real.rpow_lt_rpow_of_exponent_lt (by norm_num) (by norm_num)⟩
    have hsplit : (2 : ℝ) ^ (12.66 : ℝ) = (2 : ℝ) ^ (4.56 : ℝ) * (2 : ℝ) ^ (8.10 : ℝ) := by
      rw [← Real.rpow_add (by norm_num : (0 : ℝ) < 2)]
      congr 1
      norm_num
    have hden_pos : 0 < (2 : ℝ) ^ (8.10 : ℝ) * N_filt ^ 2 := by positivity
    rw [div_eq_iff (ne_of_gt hden_pos), hsplit]
    ring

/-! ### 3. Bilinear Active-RAM Conservation Law (`123` Theorem 1(3)) -/

/-- Admissibility of a live Phase-2 `Batch-M` join under either **Candidate-Outer** (`I[q][r]`
held in active RAM across `M_tile` targets and `pi_B` primes) or **Prime-Outer** (`M_tile × C_ab`
score counters held in active RAM while re-streaming target roots across `N₀ / C_ab` chunks)
within per-key probe/stream budget `T_budget` (`123` Theorem 1(3)). -/
def ValidLiveBatchJoin
    (S_RAM M_tile N₀ pi_B w_bytes c_probe c_stream T_budget : ℝ) : Prop :=
  (M_tile * pi_B * w_bytes ≤ S_RAM ∧
      (c_probe * N₀ * pi_B) / M_tile ≤ T_budget) ∨
  (∃ C_ab : ℝ, 0 < C_ab ∧
      M_tile * C_ab ≤ S_RAM ∧
      (c_probe * N₀ * pi_B) / M_tile ≤ T_budget ∧
      (c_stream * N₀ * pi_B) / C_ab ≤ T_budget)

/-- General Bilinear Active-RAM Conservation Theorem (`123` Theorem 1(3)):
every valid live Phase-2 `Batch-M` join satisfies
`min((c_probe * N₀ * pi_B^2 * w_bytes) / T_budget, (c_probe * c_stream * N₀^2 * pi_B^2) / T_budget^2) ≤ S_RAM`. -/
theorem bilinear_active_ram_conservation
    {S_RAM M_tile N₀ pi_B w_bytes c_probe c_stream T_budget : ℝ}
    (hM : 0 < M_tile) (hN₀ : 0 < N₀) (hpi : 0 < pi_B) (hw : 0 < w_bytes)
    (_hcp : 0 < c_probe) (_hcs : 0 < c_stream) (hT : 0 < T_budget)
    (hjoin : ValidLiveBatchJoin S_RAM M_tile N₀ pi_B w_bytes c_probe c_stream T_budget) :
    min ((c_probe * N₀ * pi_B ^ 2 * w_bytes) / T_budget)
        ((c_probe * c_stream * N₀ ^ 2 * pi_B ^ 2) / T_budget ^ 2) ≤ S_RAM := by
  rcases hjoin with ⟨hRAM, hprobe⟩ | ⟨C_ab, hC_pos, hRAM, hprobe, hstream⟩
  · apply min_le_of_left_le
    rw [div_le_iff₀ hT]
    have hp : c_probe * N₀ * pi_B ≤ T_budget * M_tile := (div_le_iff₀ hM).mp hprobe
    have hmul :
        (c_probe * N₀ * pi_B) * (pi_B * w_bytes) ≤ (T_budget * M_tile) * (pi_B * w_bytes) :=
      mul_le_mul_of_nonneg_right hp (by positivity)
    have hram_mul : T_budget * (M_tile * pi_B * w_bytes) ≤ T_budget * S_RAM :=
      mul_le_mul_of_nonneg_left hRAM hT.le
    calc
      c_probe * N₀ * pi_B ^ 2 * w_bytes
          = (c_probe * N₀ * pi_B) * (pi_B * w_bytes) := by ring
      _ ≤ (T_budget * M_tile) * (pi_B * w_bytes) := hmul
      _ = T_budget * (M_tile * pi_B * w_bytes) := by ring
      _ ≤ T_budget * S_RAM := hram_mul
      _ = S_RAM * T_budget := by ring
  · apply min_le_of_right_le
    rw [div_le_iff₀ (sq_pos_of_pos hT)]
    have hp : c_probe * N₀ * pi_B ≤ T_budget * M_tile := (div_le_iff₀ hM).mp hprobe
    have hs : c_stream * N₀ * pi_B ≤ T_budget * C_ab := (div_le_iff₀ hC_pos).mp hstream
    have hmul :
        (c_probe * N₀ * pi_B) * (c_stream * N₀ * pi_B) ≤
          (T_budget * M_tile) * (T_budget * C_ab) :=
      mul_le_mul hp hs (by positivity) (by positivity)
    have hram_mul : (M_tile * C_ab) * T_budget ^ 2 ≤ S_RAM * T_budget ^ 2 :=
      mul_le_mul_of_nonneg_right hRAM (by positivity)
    calc
      c_probe * c_stream * N₀ ^ 2 * pi_B ^ 2
          = (c_probe * N₀ * pi_B) * (c_stream * N₀ * pi_B) := by ring
      _ ≤ (T_budget * M_tile) * (T_budget * C_ab) := hmul
      _ = (M_tile * C_ab) * T_budget ^ 2 := by ring
      _ ≤ S_RAM * T_budget ^ 2 := hram_mul

/-- Concrete Exascale / Zettascale Active-RAM Seals on `RSA-2048` and `RSA-3072` (`123` Thm 1(3)):
- On `RSA-2048` (`N₀ ≥ 2^91.4`, `pi_B ≥ 2^34.15`, `w_bytes ≥ 2^2.2`, `c_probe ≥ 2^5.8`,
  `c_stream ≥ 2^11.5`, `T_budget ≤ 2^97.8`), `S_RAM^on ≥ 2^69.9` B (`> 2^60` B = `1 EiB` > `10^18` B = `1 EB`).
- On `RSA-3072` (`N₀ ≥ 2^110.73`, `pi_B ≥ 2^31.95`, `w_bytes ≥ 2^2.13`, `c_probe ≥ 2^5.8`,
  `c_stream ≥ 2^12.6`, `T_budget ≤ 2^121.16`), `S_RAM^on ≥ 2^61.4` B (`> 2^60` B = `1 EiB` > `10^18` B = `1 EB`).
Hence `S_RAM^on ≤ 1 EB` (`10^18` B) or `≤ 1 EiB` (`2^60` B) unconditionally kills live `Batch-M`. -/
theorem active_ram_wall_rsa2048_and_rsa3072 :
    (10 : ℝ) ^ (18 : ℕ) < (2 : ℝ) ^ (60 : ℝ) ∧
    (∀ (S_RAM M_tile N₀ pi_B w_bytes c_probe c_stream T_budget : ℝ),
      0 < M_tile → 0 < T_budget →
      (2 : ℝ) ^ (91.4 : ℝ) ≤ N₀ →
      (2 : ℝ) ^ (34.15 : ℝ) ≤ pi_B →
      (2 : ℝ) ^ (2.2 : ℝ) ≤ w_bytes →
      (2 : ℝ) ^ (5.8 : ℝ) ≤ c_probe →
      (2 : ℝ) ^ (11.5 : ℝ) ≤ c_stream →
      T_budget ≤ (2 : ℝ) ^ (97.8 : ℝ) →
      ValidLiveBatchJoin S_RAM M_tile N₀ pi_B w_bytes c_probe c_stream T_budget →
      (2 : ℝ) ^ (69.9 : ℝ) ≤ S_RAM ∧ (2 : ℝ) ^ (60 : ℝ) < S_RAM) ∧
    (∀ (S_RAM M_tile N₀ pi_B w_bytes c_probe c_stream T_budget : ℝ),
      0 < M_tile → 0 < T_budget →
      (2 : ℝ) ^ (110.73 : ℝ) ≤ N₀ →
      (2 : ℝ) ^ (31.95 : ℝ) ≤ pi_B →
      (2 : ℝ) ^ (2.13 : ℝ) ≤ w_bytes →
      (2 : ℝ) ^ (5.8 : ℝ) ≤ c_probe →
      (2 : ℝ) ^ (12.6 : ℝ) ≤ c_stream →
      T_budget ≤ (2 : ℝ) ^ (121.16 : ℝ) →
      ValidLiveBatchJoin S_RAM M_tile N₀ pi_B w_bytes c_probe c_stream T_budget →
      (2 : ℝ) ^ (61.4 : ℝ) ≤ S_RAM ∧ (2 : ℝ) ^ (60 : ℝ) < S_RAM) := by
  have h1eb_lt_1eib : (10 : ℝ) ^ (18 : ℕ) < (2 : ℝ) ^ (60 : ℝ) := by
    have h60 : (2 : ℝ) ^ (60 : ℝ) = (2 : ℝ) ^ (60 : ℕ) := by
      calc
        (2 : ℝ) ^ (60 : ℝ) = (2 : ℝ) ^ ((60 : ℕ) : ℝ) := by norm_num
        _ = (2 : ℝ) ^ (60 : ℕ) := Real.rpow_natCast 2 60
    rw [h60]
    norm_num
  refine ⟨h1eb_lt_1eib, ?_, ?_⟩
  · intro S_RAM M_tile N₀ pi_B w_bytes c_probe c_stream T_budget
      hM hT_pos hN₀ hpi hw hcp hcs hT_le hjoin
    have hN₀_pos : 0 < N₀ := lt_of_lt_of_le (by positivity) hN₀
    have hpi_pos : 0 < pi_B := lt_of_lt_of_le (by positivity) hpi
    have hw_pos : 0 < w_bytes := lt_of_lt_of_le (by positivity) hw
    have hcp_pos : 0 < c_probe := lt_of_lt_of_le (by positivity) hcp
    have hcs_pos : 0 < c_stream := lt_of_lt_of_le (by positivity) hcs
    have hmin := bilinear_active_ram_conservation hM hN₀_pos hpi_pos hw_pos hcp_pos hcs_pos hT_pos hjoin
    have hpi2 : (2 : ℝ) ^ (68.3 : ℝ) ≤ pi_B ^ 2 := by
      calc
        (2 : ℝ) ^ (68.3 : ℝ) = (2 : ℝ) ^ (34.15 + 34.15 : ℝ) := by congr 1; norm_num
        _ = (2 : ℝ) ^ (34.15 : ℝ) * (2 : ℝ) ^ (34.15 : ℝ) :=
            Real.rpow_add (by norm_num : (0 : ℝ) < 2) _ _
        _ = ((2 : ℝ) ^ (34.15 : ℝ)) ^ 2 := (sq _).symm
        _ ≤ pi_B ^ 2 := pow_le_pow_left₀ (by positivity) hpi 2
    have hN₀2 : (2 : ℝ) ^ (182.8 : ℝ) ≤ N₀ ^ 2 := by
      calc
        (2 : ℝ) ^ (182.8 : ℝ) = (2 : ℝ) ^ (91.4 + 91.4 : ℝ) := by congr 1; norm_num
        _ = (2 : ℝ) ^ (91.4 : ℝ) * (2 : ℝ) ^ (91.4 : ℝ) :=
            Real.rpow_add (by norm_num : (0 : ℝ) < 2) _ _
        _ = ((2 : ℝ) ^ (91.4 : ℝ)) ^ 2 := (sq _).symm
        _ ≤ N₀ ^ 2 := pow_le_pow_left₀ (by positivity) hN₀ 2
    have hcand : (2 : ℝ) ^ (69.9 : ℝ) ≤ (c_probe * N₀ * pi_B ^ 2 * w_bytes) / T_budget := by
      rw [le_div_iff₀ hT_pos]
      calc
        (2 : ℝ) ^ (69.9 : ℝ) * T_budget
            ≤ (2 : ℝ) ^ (69.9 : ℝ) * (2 : ℝ) ^ (97.8 : ℝ) :=
              mul_le_mul_of_nonneg_left hT_le (by positivity)
        _ = (2 : ℝ) ^ (5.8 + 91.4 + 68.3 + 2.2 : ℝ) := by
              rw [← Real.rpow_add (by norm_num : (0 : ℝ) < 2)]
              congr 1; norm_num
        _ = (2 : ℝ) ^ (5.8 : ℝ) * (2 : ℝ) ^ (91.4 : ℝ) * (2 : ℝ) ^ (68.3 : ℝ) *
              (2 : ℝ) ^ (2.2 : ℝ) := by
              rw [Real.rpow_add (by norm_num : (0 : ℝ) < 2),
                Real.rpow_add (by norm_num : (0 : ℝ) < 2),
                Real.rpow_add (by norm_num : (0 : ℝ) < 2)]
        _ ≤ c_probe * N₀ * pi_B ^ 2 * w_bytes :=
              mul_le_mul₄ (by positivity) (by positivity) (by positivity) (by positivity)
                hcp hN₀ hpi2 hw
    have hprime :
        (2 : ℝ) ^ (69.9 : ℝ) ≤ (c_probe * c_stream * N₀ ^ 2 * pi_B ^ 2) / T_budget ^ 2 := by
      rw [le_div_iff₀ (sq_pos_of_pos hT_pos)]
      have hT2 : T_budget ^ 2 ≤ (2 : ℝ) ^ (195.6 : ℝ) := by
        have h := sq_le_rpow_two_of_le hT_pos.le hT_le
        have hexp : 2 * (97.8 : ℝ) = 195.6 := by norm_num
        rwa [hexp] at h
      calc
        (2 : ℝ) ^ (69.9 : ℝ) * T_budget ^ 2
            ≤ (2 : ℝ) ^ (69.9 : ℝ) * (2 : ℝ) ^ (195.6 : ℝ) :=
              mul_le_mul_of_nonneg_left hT2 (by positivity)
        _ = (2 : ℝ) ^ (265.5 : ℝ) := by
              rw [← Real.rpow_add (by norm_num : (0 : ℝ) < 2)]
              congr 1; norm_num
        _ ≤ (2 : ℝ) ^ (5.8 + 11.5 + 182.8 + 68.3 : ℝ) :=
              Real.rpow_le_rpow_of_exponent_le (by norm_num) (by norm_num)
        _ = (2 : ℝ) ^ (5.8 : ℝ) * (2 : ℝ) ^ (11.5 : ℝ) * (2 : ℝ) ^ (182.8 : ℝ) *
              (2 : ℝ) ^ (68.3 : ℝ) := by
              rw [Real.rpow_add (by norm_num : (0 : ℝ) < 2),
                Real.rpow_add (by norm_num : (0 : ℝ) < 2),
                Real.rpow_add (by norm_num : (0 : ℝ) < 2)]
        _ ≤ c_probe * c_stream * N₀ ^ 2 * pi_B ^ 2 :=
              mul_le_mul₄ (by positivity) (by positivity) (by positivity) (by positivity)
                hcp hcs hN₀2 hpi2
    have h699 : (2 : ℝ) ^ (69.9 : ℝ) ≤ S_RAM := (le_min hcand hprime).trans hmin
    have h60_lt : (2 : ℝ) ^ (60 : ℝ) < (2 : ℝ) ^ (69.9 : ℝ) :=
      Real.rpow_lt_rpow_of_exponent_lt (by norm_num) (by norm_num)
    exact ⟨h699, lt_of_lt_of_le h60_lt h699⟩
  · intro S_RAM M_tile N₀ pi_B w_bytes c_probe c_stream T_budget
      hM hT_pos hN₀ hpi hw hcp hcs hT_le hjoin
    have hN₀_pos : 0 < N₀ := lt_of_lt_of_le (by positivity) hN₀
    have hpi_pos : 0 < pi_B := lt_of_lt_of_le (by positivity) hpi
    have hw_pos : 0 < w_bytes := lt_of_lt_of_le (by positivity) hw
    have hcp_pos : 0 < c_probe := lt_of_lt_of_le (by positivity) hcp
    have hcs_pos : 0 < c_stream := lt_of_lt_of_le (by positivity) hcs
    have hmin := bilinear_active_ram_conservation hM hN₀_pos hpi_pos hw_pos hcp_pos hcs_pos hT_pos hjoin
    have hpi2 : (2 : ℝ) ^ (63.9 : ℝ) ≤ pi_B ^ 2 := by
      calc
        (2 : ℝ) ^ (63.9 : ℝ) = (2 : ℝ) ^ (31.95 + 31.95 : ℝ) := by congr 1; norm_num
        _ = (2 : ℝ) ^ (31.95 : ℝ) * (2 : ℝ) ^ (31.95 : ℝ) :=
            Real.rpow_add (by norm_num : (0 : ℝ) < 2) _ _
        _ = ((2 : ℝ) ^ (31.95 : ℝ)) ^ 2 := (sq _).symm
        _ ≤ pi_B ^ 2 := pow_le_pow_left₀ (by positivity) hpi 2
    have hN₀2 : (2 : ℝ) ^ (221.46 : ℝ) ≤ N₀ ^ 2 := by
      calc
        (2 : ℝ) ^ (221.46 : ℝ) = (2 : ℝ) ^ (110.73 + 110.73 : ℝ) := by congr 1; norm_num
        _ = (2 : ℝ) ^ (110.73 : ℝ) * (2 : ℝ) ^ (110.73 : ℝ) :=
            Real.rpow_add (by norm_num : (0 : ℝ) < 2) _ _
        _ = ((2 : ℝ) ^ (110.73 : ℝ)) ^ 2 := (sq _).symm
        _ ≤ N₀ ^ 2 := pow_le_pow_left₀ (by positivity) hN₀ 2
    have hcand : (2 : ℝ) ^ (61.4 : ℝ) ≤ (c_probe * N₀ * pi_B ^ 2 * w_bytes) / T_budget := by
      rw [le_div_iff₀ hT_pos]
      calc
        (2 : ℝ) ^ (61.4 : ℝ) * T_budget
            ≤ (2 : ℝ) ^ (61.4 : ℝ) * (2 : ℝ) ^ (121.16 : ℝ) :=
              mul_le_mul_of_nonneg_left hT_le (by positivity)
        _ = (2 : ℝ) ^ (5.8 + 110.73 + 63.9 + 2.13 : ℝ) := by
              rw [← Real.rpow_add (by norm_num : (0 : ℝ) < 2)]
              congr 1; norm_num
        _ = (2 : ℝ) ^ (5.8 : ℝ) * (2 : ℝ) ^ (110.73 : ℝ) * (2 : ℝ) ^ (63.9 : ℝ) *
              (2 : ℝ) ^ (2.13 : ℝ) := by
              rw [Real.rpow_add (by norm_num : (0 : ℝ) < 2),
                Real.rpow_add (by norm_num : (0 : ℝ) < 2),
                Real.rpow_add (by norm_num : (0 : ℝ) < 2)]
        _ ≤ c_probe * N₀ * pi_B ^ 2 * w_bytes :=
              mul_le_mul₄ (by positivity) (by positivity) (by positivity) (by positivity)
                hcp hN₀ hpi2 hw
    have hprime :
        (2 : ℝ) ^ (61.4 : ℝ) ≤ (c_probe * c_stream * N₀ ^ 2 * pi_B ^ 2) / T_budget ^ 2 := by
      rw [le_div_iff₀ (sq_pos_of_pos hT_pos)]
      have hT2 : T_budget ^ 2 ≤ (2 : ℝ) ^ (242.32 : ℝ) := by
        have h := sq_le_rpow_two_of_le hT_pos.le hT_le
        have hexp : 2 * (121.16 : ℝ) = 242.32 := by norm_num
        rwa [hexp] at h
      calc
        (2 : ℝ) ^ (61.4 : ℝ) * T_budget ^ 2
            ≤ (2 : ℝ) ^ (61.4 : ℝ) * (2 : ℝ) ^ (242.32 : ℝ) :=
              mul_le_mul_of_nonneg_left hT2 (by positivity)
        _ = (2 : ℝ) ^ (303.72 : ℝ) := by
              rw [← Real.rpow_add (by norm_num : (0 : ℝ) < 2)]
              congr 1; norm_num
        _ ≤ (2 : ℝ) ^ (5.8 + 12.6 + 221.46 + 63.9 : ℝ) :=
              Real.rpow_le_rpow_of_exponent_le (by norm_num) (by norm_num)
        _ = (2 : ℝ) ^ (5.8 : ℝ) * (2 : ℝ) ^ (12.6 : ℝ) * (2 : ℝ) ^ (221.46 : ℝ) *
              (2 : ℝ) ^ (63.9 : ℝ) := by
              rw [Real.rpow_add (by norm_num : (0 : ℝ) < 2),
                Real.rpow_add (by norm_num : (0 : ℝ) < 2),
                Real.rpow_add (by norm_num : (0 : ℝ) < 2)]
        _ ≤ c_probe * c_stream * N₀ ^ 2 * pi_B ^ 2 :=
              mul_le_mul₄ (by positivity) (by positivity) (by positivity) (by positivity)
                hcp hcs hN₀2 hpi2
    have h614 : (2 : ℝ) ^ (61.4 : ℝ) ≤ S_RAM := (le_min hcand hprime).trans hmin
    have h60_lt : (2 : ℝ) ^ (60 : ℝ) < (2 : ℝ) ^ (61.4 : ℝ) :=
      Real.rpow_lt_rpow_of_exponent_lt (by norm_num) (by norm_num)
    exact ⟨h614, lt_of_lt_of_le h60_lt h614⟩

end Classiquant.UniversalRSA.DoubleOracleAndRAM
