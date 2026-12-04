import «8_Batch_Factory_Factoring».TwoPhaseBucketFactory
import «30_Universal_TwoPhase_RSA».VietaAndCoppersmithSeals
import «30_Universal_TwoPhase_RSA».SharedAnchorAndOversievingSeals
import «30_Universal_TwoPhase_RSA».DoubleOracleSub120AndActiveRAM
import «30_Universal_TwoPhase_RSA».UniversalRSAConcreteFloors
import Mathlib.LinearAlgebra.Matrix.Determinant.Basic
import Mathlib.Analysis.Real.Sqrt
import Mathlib.Analysis.SpecialFunctions.Pow.Real
import Mathlib.Tactic

/-!
# ClassiQuant Module `30` — Universal (`n`-Only) Two-Phase `RSA`, Sub-`2^120` Seals, Oversieving, Shared-Anchor, Non-`GNFS`, & Multi-Prime `RSA` (`30_Universal_TwoPhase_RSA`)

Unifies Waves 20–23 (Branches `107`, `111`, `115`, `116`, `117`, `118`, `123`) into four cleanly
separated master theorems across two epistemic tiers:

1. **Tier A (`PureMathlib` — zero `AXIOM_*`, zero `HEURISTIC_*`):**
   - `universal_rsa_vieta_and_coppersmith_seals_master` (`VietaAndCoppersmithSeals.lean`):
     unit-triangular determinants, negative-discriminant Vieta Witness-MPS minor (`det = 1`,
     `K > 2^120` for `m ≥ 244`), Coppersmith `γ_copp(D) < 1/4` (`> 512 > 510` unresolved bits on
     `RSA-2048`), and Takagi `N = p^r q` `BDHG` & `d_{p^r}` thresholds (`2/9`, `3/8`, `12/25`).
   - `universal_rsa_shared_anchor_and_oversieving_master` (`SharedAnchorAndOversievingSeals.lean`):
     `M_2(ℤ)` Side-0/Side-1 anchor lattice pullback, Cauchy–Schwarz 1D shared-pool floor
     (`S ≥ 2^166.3 > 2^120` on `RSA-2048`), Dedekind-`ψ` `Θ(√K)` sieve vs. CRT `Θ(K)` indexing,
     and Pareto(1) Excess-Burn `SGE` (`2 α_SGE = 83/100 < 1`) + norm-feedback cancellation
     (`Λ ≥ 0.99 > 0` on `RSA-2048..8192`, `Λ ≥ 1.13 > 0` on `MODP-2048`, `m* = 1` unique optimum).
   - `universal_rsa_sub120_and_active_ram_master` (`DoubleOracleSub120AndActiveRAM.lean`):
     `1`-FA/stage FFT tree floor (`≥ 2^18.61`), simultaneous Double-Oracle sub-`2^120` `FAST-KILL`
     (`T_pre ≥ 2^126.1 > 2^120.0`), `Exp-Anchor` `γ_crit(d) = 1/d` & `cInfoGamma` curve
     (`cInfoGamma 0 = cFactoryBucket`, `cInfoGamma (1/2) = cInfoOracle`), growing-degree lock &
     `𝔽_65537` `> 2^4.5` `BW` penalty, and Bilinear Active-RAM Conservation (`≥ 2^69.9` B on
     `RSA-2048`, `≥ 2^61.4` B on `RSA-3072`, `> 2^60` B = `1 EiB` > `10^18` B = `1 EB`).

2. **Tier D (`CalibratedHeuristics` — exercising 100% of `29_UniversalRSA_Heuristics`):**
   - `universal_rsa_concrete_floors_heuristic` (`UniversalRSAConcreteFloors.lean`):
     unconstrained universal `Exp-Anchor` `RSA-2048 ≤ 2^89.5` (`≤ 2^89.8` equal-cost) and
     `RSA-3072..8192 ≤ 2^108.9..2^170.3`, Fermat-NTT cascade `≤ 2^23.87` & `RSA-8192` Hybrid-Knee
     `T_pre ≤ 2^218.8` (`≥ 43.3`b drop below `2^262.1`), streaming `Batch-M` `RSA-2048 ≤ 2^97.1`/key
     & `RSA-3072 ≤ 2^116.6 < 2^120`/key, and Multi-Prime `RSA` (`GNFS ≤ 2^98.5 < 2^102.07 ≤ EECM`
     on `4-Prime RSA-2048`; `5-Prime` `k* = 5` `≤ 2^90.85, 2^112.94 < 2^120, 2^131.68`).
-/

namespace Classiquant.UniversalRSA

open Classiquant.Factory.TwoPhaseBucket
open Classiquant.UniversalRSA.VietaAndCoppersmith
open Classiquant.UniversalRSA.SharedAnchorAndOversieving
open Classiquant.UniversalRSA.DoubleOracleAndRAM
open Classiquant.UniversalRSA.ConcreteFloors

/-- **Tier A Master Theorem 1 (`universal_rsa_vieta_and_coppersmith_seals_master`):**
100% pure-Mathlib non-`GNFS` Witness-MPS Vieta minor, unknown-divisor Coppersmith `1/4` ceiling,
and Takagi `N = p^r q` lattice thresholds (Branches `118` & `123`). -/
theorem universal_rsa_vieta_and_coppersmith_seals_master :
    (∀ (R : Type) [CommRing R] (k : ℕ) (M : Matrix (Fin k) (Fin k) R),
      (∀ i : Fin k, M i i = 1) →
      (∀ i j : Fin k, j < i → M i j = 0) →
      M.det = 1) ∧
    (∀ (R : Type) [CommRing R] (K : ℕ), (vietaMatrix R K).det = 1) ∧
    (∀ m : ℕ, 244 ≤ m → 2 ^ 120 < vietaRank m) ∧
    (vietaRank 1023 = 2 ^ 510 - 1 ∧ 2 ^ 120 < vietaRank 1023) ∧
    (∀ D : ℝ, 0 < D → γ_copp D < (1 : ℝ) / 4) ∧
    (∀ D n : ℝ, 0 < D → 0 < n → n / 4 < n / 2 - γ_copp D * n) ∧
    (∀ D : ℝ, 0 < D →
      (512 : ℝ) < (2048 : ℝ) / 2 - γ_copp D * 2048 ∧
      (510 : ℝ) < (2048 : ℝ) / 2 - γ_copp D * 2048) ∧
    (∀ r : ℝ, 0 < r →
      takagiBDHGGamma r < 1 / (r + 1) ∧
      1 / (r + 1) - takagiBDHGGamma r = 1 / (r + 1) ^ 2) ∧
    (takagiPrimePowerExpThresh 2 = (2 : ℝ) / 9 ∧
      takagiPrimePowerExpThresh 3 = (3 : ℝ) / 8 ∧
      takagiPrimePowerExpThresh 4 = (12 : ℝ) / 25 ∧
      takagiPrimePowerExpThresh 2 < takagiPrimePowerExpThresh 3 ∧
      takagiPrimePowerExpThresh 3 < takagiPrimePowerExpThresh 4) :=
  ⟨fun _ _ _ M hd hz => unit_upperTriangular_det_eq_one M hd hz,
    fun R _ K => vietaMatrix_det_eq_one R K,
    fun _ hm => vietaRank_gt_two_pow_120 hm,
    vietaRank_rsa2048_midpoint,
    fun _ hD => γ_copp_lt_quarter hD,
    fun _ _ hD hn => coppersmith_unresolved_bits_gt_quarter hD hn,
    fun _ hD => coppersmith_rsa2048_unresolved_gt_512 hD,
    fun _ hr => takagi_bdhg_lt_prime_share hr,
    takagi_prime_power_exp_thresholds⟩

/-- **Tier A Master Theorem 2 (`universal_rsa_shared_anchor_and_oversieving_master`):**
100% pure-Mathlib `M_2(ℤ)` anchor lattice pullback, Cauchy–Schwarz 1D shared-pool `FAST-KILL`,
Dedekind-`ψ` `Θ(√K)` vs. CRT `Θ(K)` law, and Pareto(1) Excess-Burn `SGE` + norm-feedback
cancellation sealing oversieving at `m* = 1` (Branches `116`, `117`, & `125`). -/
theorem universal_rsa_shared_anchor_and_oversieving_master :
    (∀ p g₁ g₀ α β γ δ Δk u v : ℤ,
      (p ∣ evalLinearAnchor g₁ g₀ (α * u + β * v) (γ * u + δ * v) →
        (α * u + β * v, γ * u + δ * v) ∈
          {xy : ℤ × ℤ | p ∣ evalLinearAnchor g₁ g₀ xy.1 xy.2}) ∧
      evalLinearAnchor g₁ (g₀ + Δk * g₁) (u + Δk * v) v = evalLinearAnchor g₁ g₀ u v ∧
      (p ∣ evalLinearAnchor g₁ (g₀ + Δk * g₁) (u + Δk * v) v ↔
        p ∣ evalLinearAnchor g₁ g₀ u v)) ∧
    (∀ (N : ℤ) (d : ℕ) (F : ℕ → ℤ) (g₀ g₁ g₀k g₁k α β γ δ ck' : ℤ),
      α * g₀ + β * g₁ = ck' * g₀k →
      γ * g₀ + δ * g₁ = ck' * g₁k →
      N ∣ evalHomogZ d F g₀k g₁k →
      N ∣ evalHomogZ d F (α * g₀ + β * g₁) (γ * g₀ + δ * g₁)) ∧
    (∀ (S : ℕ) (x : Fin S → ℝ) (K' L₀ : ℝ),
      0 < K' →
      ∑ i : Fin S, x i = K' * L₀ →
      ∑ i : Fin S, (x i) ^ 2 ≤ K' * L₀ + K' * (K' - 1) →
      K' * L₀ ^ 2 ≤ (S : ℝ) * (L₀ + K' - 1)) ∧
    (∀ (S : ℕ) (x : Fin S → ℝ) (K' L₀ : ℝ),
      (2 : ℝ) ^ (90.3 : ℝ) ≤ L₀ →
      (2 : ℝ) ^ (463 : ℝ) ≤ K' →
      ∑ i : Fin S, x i = K' * L₀ →
      ∑ i : Fin S, (x i) ^ 2 ≤ K' * L₀ + K' * (K' - 1) →
      (2 : ℝ) ^ (166.3 : ℝ) ≤ (S : ℝ) ∧ (2 : ℝ) ^ (120 : ℝ) < (S : ℝ)) ∧
    (∀ U : ℝ, 0 < U →
      U ^ 2 / 2 < dedekindTriangularAnchors U ∧
      U < Real.sqrt (2 * dedekindTriangularAnchors U)) ∧
    (∀ (K : ℕ) (B_idx : ℝ) (tableSize : Fin K → ℝ),
      (∀ k : Fin K, B_idx ≤ tableSize k) →
      (K : ℝ) * B_idx ≤ ∑ k : Fin K, tableSize k ∧
      (∑ _k : Fin K, B_idx) = (K : ℝ) * B_idx) ∧
    (2 * αSGEPareto = (83 : ℝ) / 100 ∧ 2 * αSGEPareto < 1) ∧
    (∀ α_fb α_SGE σ_LA σ_sieve0 : ℝ,
      0 ≤ α_fb → α_fb < 1 → 0 < σ_LA →
      (0 < normFeedbackNu α_fb ∧ 1 ≤ normFeedbackNu α_fb) ∧
      (0 < marginalOversieveSlope α_fb α_SGE σ_LA σ_sieve0 ↔
        2 * α_SGE * σ_sieve0 < σ_LA)) ∧
    ((∀ (α_fb σ_LA σ_sieve0 : ℝ),
        (7 : ℝ) / 32 ≤ α_fb → α_fb ≤ (21 : ℝ) / 71 →
        (195 : ℝ) / 100 ≤ σ_LA → 0 ≤ σ_sieve0 → σ_sieve0 ≤ (52 : ℝ) / 100 →
        (128 : ℝ) / 100 ≤ normFeedbackNu α_fb ∧
        normFeedbackNu α_fb ≤ (142 : ℝ) / 100 ∧
        (99 : ℝ) / 100 ≤ marginalOversieveSlope α_fb αSGEPareto σ_LA σ_sieve0) ∧
      (∀ (α_fb σ_LA σ_sieve0 : ℝ),
        (24 : ℝ) / 100 ≤ α_fb → α_fb ≤ (30 : ℝ) / 100 →
        (195 : ℝ) / 100 ≤ σ_LA → 0 ≤ σ_sieve0 → σ_sieve0 ≤ (32 : ℝ) / 100 →
        (113 : ℝ) / 100 ≤ marginalOversieveSlope α_fb αSGEPareto σ_LA σ_sieve0)) ∧
    (∀ T_sieve0 T_LA0 Λ m : ℝ,
      0 < T_sieve0 → 0 < Λ → 1 < m →
      oversieveTotalBitOps T_sieve0 T_LA0 Λ 1 < oversieveTotalBitOps T_sieve0 T_LA0 Λ m) :=
  ⟨m2z_anchor_side0_pullback,
    m2z_anchor_side1_congruence_pullback,
    fun _ x _ _ hK' hsum hsq => cauchy_schwarz_shared_pool_bound x hK' hsum hsq,
    fun _ x _ _ hL₀ hK' hsum hsq => shared_pool_rsa2048_exp_anchor_fast_kill x hL₀ hK' hsum hsq,
    fun _ hU => dedekind_triangular_sqrt_sieve_law hU,
    crt_disjoint_bucket_relinearization,
    (pareto_sge_surplus_and_subunit_wall 0 0 0).2,
    fun _ _ _ _ hα0 hα1 hσ => norm_feedback_cancellation_iff hα0 hα1 hσ,
    oversieve_slope_rsa_and_modp_floors,
    fun _ _ _ _ hT hΛ hm => oversieving_strictly_increases_bitops hT hΛ hm⟩

/-- **Tier A Master Theorem 3 (`universal_rsa_sub120_and_active_ram_master`):**
100% pure-Mathlib `1`-FA/stage FFT tree floor, simultaneous Double-Oracle sub-`2^120` `FAST-KILL`,
`Exp-Anchor` `cInfoGamma` law, growing-degree lock & `𝔽_65537` `BW` penalty, and Bilinear
Active-RAM Conservation sealing sub-exabyte live `Batch-M` (Branches `107`, `108`, `111`, `115`, `123`). -/
theorem universal_rsa_sub120_and_active_ram_master :
    (∀ d_leaf : ℝ, (2 : ℝ) ^ (13.9 : ℝ) ≤ d_leaf →
      (2 : ℝ) ^ (18.61 : ℝ) ≤ fftOracleSurvivorBitOps d_leaf) ∧
    (∀ L₀ pi_Bidx T_pre : ℝ,
      (2 : ℝ) ^ (90.30 : ℝ) ≤ L₀ →
      (2 : ℝ) ^ (30.60 : ℝ) ≤ pi_Bidx →
      phase1BucketWriteBitOps L₀ pi_Bidx ≤ T_pre →
      (2 : ℝ) ^ (126.1 : ℝ) ≤ T_pre ∧ (2 : ℝ) ^ (120.0 : ℝ) < T_pre) ∧
    (γCrit 10 = (1 : ℝ) / 10 ∧
      γCrit 5 = (1 : ℝ) / 5 ∧
      γCrit 5 < (1 : ℝ) / 4 ∧
      cInfoGamma 0 = cFactoryBucket ∧
      cInfoGamma ((1 : ℝ) / 2) = cInfoOracle ∧
      (∀ γ₁ γ₂ : ℝ, 0 ≤ γ₁ → γ₁ < γ₂ → γ₂ ≤ (1 : ℝ) / 2 →
        cInfoGamma γ₂ < cInfoGamma γ₁)) ∧
    ((∀ (α θ : ℝ), (1 : ℝ) / 3 < α → α < (2 : ℝ) / 3 → 1 - α ≤ θ → (1 : ℝ) / 3 < θ) ∧
      (∀ (α c_pre : ℝ), (1 : ℝ) / 3 < α → α ≤ (2 : ℝ) / 3 → 0 < c_pre →
        cOnGrowingDegree α c_pre = cFactoryBucket) ∧
      (2 : ℝ) ^ (4.5 : ℝ) < cLA_F65537 / cLA_F2 ∧
      (∀ N_filt : ℝ, 0 < N_filt →
        ((2 : ℝ) ^ (12.66 : ℝ) * N_filt ^ 2) / ((2 : ℝ) ^ (8.10 : ℝ) * N_filt ^ 2) =
          (2 : ℝ) ^ (4.56 : ℝ) ∧
        (2 : ℝ) ^ (4.5 : ℝ) < (2 : ℝ) ^ (4.56 : ℝ))) ∧
    ((10 : ℝ) ^ (18 : ℕ) < (2 : ℝ) ^ (60 : ℝ) ∧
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
        (2 : ℝ) ^ (61.4 : ℝ) ≤ S_RAM ∧ (2 : ℝ) ^ (60 : ℝ) < S_RAM)) :=
  ⟨fun _ hd => fft_oracle_survivor_floor hd,
    fun _ _ _ hL₀ hpi hT => double_oracle_sub120_fast_kill hL₀ hpi hT,
    exp_anchor_phase_and_cInfoGamma_law,
    growing_degree_lock_and_f65537_bw_penalty,
    active_ram_wall_rsa2048_and_rsa3072⟩

/-- **Tier D Master Theorem 4 (`universal_rsa_concrete_floors_heuristic`):**
Calibrated dedicated-ASIC concrete floors exercising 100% of `29_UniversalRSA_Heuristics` across
Branches `107`, `115`, `116`, and `123`. -/
theorem universal_rsa_concrete_floors_heuristic :
    (expAnchorGradBitOps2048 ≤ (2 : ℝ) ^ (89.5 : ℝ) ∧
      expAnchorEqBitOps2048 ≤ (2 : ℝ) ^ (89.8 : ℝ) ∧
      expAnchorBitOps3072 ≤ (2 : ℝ) ^ (108.9 : ℝ) ∧
      expAnchorBitOps4096 ≤ (2 : ℝ) ^ (124.4 : ℝ) ∧
      expAnchorBitOps6144 ≤ (2 : ℝ) ^ (149.7 : ℝ) ∧
      expAnchorBitOps8192 ≤ (2 : ℝ) ^ (170.3 : ℝ)) ∧
    (fermatCascadeBitOps ≤ (2 : ℝ) ^ (23.87 : ℝ) ∧
      hybridKneeTpre8192 ≤ (2 : ℝ) ^ (218.8 : ℝ) ∧
      (2 : ℝ) ^ (43.3 : ℝ) * hybridKneeTpre8192 ≤ fullBucketTpre8192) ∧
    ((∀ M : ℝ, (2 : ℝ) ^ (34.5 : ℝ) ≤ M → streamingCrossPerKey2048 M < (2 : ℝ) ^ (98.5 : ℝ)) ∧
      (∀ M : ℝ, (2 : ℝ) ^ (37.0 : ℝ) ≤ M → streamingKneePerKey2048 M ≤ (2 : ℝ) ^ (97.1 : ℝ)) ∧
      (∀ M : ℝ, (2 : ℝ) ^ (30.9 : ℝ) ≤ M → streamingCrossPerKey3072 M < (2 : ℝ) ^ (120.0 : ℝ)) ∧
      (∀ M : ℝ, (2 : ℝ) ^ (37.0 : ℝ) ≤ M →
        streamingKneePerKey3072 M ≤ (2 : ℝ) ^ (116.6 : ℝ) ∧
        streamingKneePerKey3072 M < (2 : ℝ) ^ (120.0 : ℝ))) ∧
    (gnfsBitOps2048 ≤ (2 : ℝ) ^ (98.5 : ℝ) ∧
      (2 : ℝ) ^ (102.07 : ℝ) ≤ eecm4PrimeBitOps2048 ∧
      gnfsBitOps2048 < eecm4PrimeBitOps2048 ∧
      eecm5PrimeBitOps2048 ≤ (2 : ℝ) ^ (90.85 : ℝ) ∧
      eecm5PrimeBitOps3072 ≤ (2 : ℝ) ^ (112.94 : ℝ) ∧
      eecm5PrimeBitOps3072 < (2 : ℝ) ^ (120.0 : ℝ) ∧
      eecm5PrimeBitOps3072 < gnfsBitOps3072 ∧
      eecm5PrimeBitOps4096 ≤ (2 : ℝ) ^ (131.68 : ℝ) ∧
      eecm5PrimeBitOps4096 < gnfsBitOps4096) :=
  ⟨universal_rsa_exp_anchor_floors,
    fermat_ntt_and_rsa8192_hybrid_knee_floors,
    streaming_batchM_rsa_floors,
    multiprime_rsa_eecm_vs_gnfs_floors⟩

end Classiquant.UniversalRSA
