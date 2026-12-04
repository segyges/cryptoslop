import «0_Prelude»
import «7_Factory_Heuristics»
import «6_G1_NFS_Relations».ExponentConstants
import «8_Batch_Factory_Factoring».FactoryConstants
import «8_Batch_Factory_Factoring».LagrangeDuality
import «8_Batch_Factory_Factoring».BatchStreaming
import «8_Batch_Factory_Factoring».G1FactoryUnconditional
import «8_Batch_Factory_Factoring».Post2048AndNonMonicBatchK
import «8_Batch_Factory_Factoring».TwoPhaseBucketFactory

/-!
# ClassiQuant Folder `8` — Coppersmith/GJL Factory, Streaming Batch-`K` GNFS, `G1`-Unconditional Factory & `ZFC` `𝔽_p*` DLP (`8_Batch_Factory_Factoring`)

Root module for Folder `8` (`«8_Batch_Factory_Factoring»`), assembling six independent premise
leaves under `8_Batch_Factory_Factoring/` into six cleanly separated top-level theorems across
three strictly separated epistemic tiers (`ZFC`-pure, `G1`-unconditional, and `HEURISTIC_*`):

- **`factory_and_batch_duality_unconditional`**, **`zfc_unconditional_fp_dlp_master`**, and
  **`two_phase_bucket_factory_unconditional_master`** use **ZERO** `G1`/`AXIOM_*` and **ZERO**
  `HEURISTIC_*` axioms (100% pure Mathlib / `ZFC`).
- **`g1_unconditional_factory_master`** uses **ZERO** `HEURISTIC_*` axioms (only
  `AXIOM_g1_dirichlet_grh_smooth_ap` from `«4_G1_NFS_Axioms»`).
- **`factory_and_batch_heuristic_runtimes`** instantiates `HEURISTIC_factory_gnfs_smoothness_runtime`
  and `HEURISTIC_batch_gnfs_streaming_runtime` on explicit cost functions from `«7_Factory_Heuristics»`.
- **`post2048_and_nonmonic_batchk_master`** instantiates `HEURISTIC_post2048_rsa_asic_floors` and
  `HEURISTIC_nonmonic_batchk_gains` from `«7_Factory_Heuristics»`.
-/

namespace Classiquant.Factory

open Classiquant.Prelude
open Classiquant.Factory.Heuristics
open Classiquant.Factory.Constants
open Classiquant.Factory.LagrangeDuality
open Classiquant.Factory.BatchStreaming

/-- **Theorem 1 (Unconditional Factory & Streaming Batch-`K` Exponents, Exact Lagrange Duality,
and Constructive Variational Feasibility — Branches `91` & `92`).**

100% pure Mathlib / `ZFC` — uses **ZERO** `AXIOM_*` and **ZERO** `HEURISTIC_*`. -/
theorem factory_and_batch_duality_unconditional :
    (cFactory ^ 3 = 4 * (5 + 2 * Real.sqrt 6) / 9 ∧
      cFactory < Classiquant.G1NFS.ExponentConstants.cMNFS ∧
      cFactory < Classiquant.G1NFS.ExponentConstants.cTheta 1 ∧
      cPreFactory ^ 3 = (12 + 5 * Real.sqrt 6) / 3 ∧
      γSat ^ 3 = (Real.sqrt 6 - 2) / 9 ∧
      γSat = cPreFactory - cFactory) ∧
    ((∀ p : ℝ × ℝ,
        swapNorms (swapNorms p) = p ∧
        (swapNorms p).1 * (swapNorms p).2 = p.1 * p.2 ∧
        (swapNorms p).1 + (swapNorms p).2 = p.1 + p.2) ∧
      (∀ α δ : ℝ, α ≠ 0 → δ ≠ 0 →
        gjlDualMap (gjlDualMap (α, δ)) = (α, δ) ∧
        gjlNorms (gjlDualMap (α, δ)) = ratNorms (α, δ))) ∧
    (optimalFactorySpec.c_on = cFactory ∧
      optimalFactorySpec.c_space = cFactory ∧
      optimalFactorySpec.c_pre = cPreFactory) ∧
    (optimalBatchSpec.γ = γSat ∧
      optimalBatchSpec.c_batch = cFactory ∧
      max optimalBatchSpec.b_0 optimalBatchSpec.b_1 = cFactory / 2 ∧
      (∀ (γ c : ℝ) (hγ : 0 ≤ γ) (hc_pos : 0 < c) (hphase : 6 * γ ≤ c)
          (heq : 9 * c ^ 2 * (c + 2 * γ) ^ 2 = 64 * (c + γ)),
        (phaseOneBatchSpec γ c hγ hc_pos hphase heq).γ = γ ∧
        (phaseOneBatchSpec γ c hγ hc_pos hphase heq).c_batch = c) ∧
      (9 * (Classiquant.G1NFS.ExponentConstants.cTheta 1) ^ 2 *
          (Classiquant.G1NFS.ExponentConstants.cTheta 1 + 2 * 0) ^ 2 =
        64 * (Classiquant.G1NFS.ExponentConstants.cTheta 1 + 0)) ∧
      (9 * (((14 : ℝ) / 3) ^ ((1 : ℝ) / 3)) ^ 2 *
          (((14 : ℝ) / 3) ^ ((1 : ℝ) / 3) + 2 * (((7 : ℝ) / 324) ^ ((1 : ℝ) / 3))) ^ 2 =
        64 * (((14 : ℝ) / 3) ^ ((1 : ℝ) / 3) + ((7 : ℝ) / 324) ^ ((1 : ℝ) / 3))) ∧
      (∀ (c : ℝ → ℝ) (c' : ℝ),
        c 0 = Classiquant.G1NFS.ExponentConstants.cTheta 1 →
        HasDerivAt c c' 0 →
        (∀ᶠ γ in nhds (0 : ℝ), 9 * (c γ) ^ 2 * (c γ + 2 * γ) ^ 2 = 64 * (c γ + γ)) →
        c' = -1)) := by
  refine ⟨?_, ?_, ?_, ?_⟩
  · exact ⟨cFactory_cube, cFactory_lt_cMNFS, cFactory_lt_cTheta_one,
      cPreFactory_cube, γSat_cube, γSat_eq_cPre_sub_cFactory⟩
  · exact ⟨fun p => ⟨swapNorms_involutive p, swapNorms_mul p, swapNorms_add p⟩,
      fun α δ hα hδ => ⟨gjlDualMap_involutive hα hδ, gjlNorms_gjlDualMap hα hδ⟩⟩
  · exact ⟨optimalFactorySpec_c_on, optimalFactorySpec_c_space, optimalFactorySpec_c_pre⟩
  · refine ⟨optimalBatchSpec_γ, optimalBatchSpec_c_batch, optimalBatchSpec_max_b, ?_,
      phaseOne_at_zero, phaseOne_at_transition, phaseOne_initial_slope_neg_one⟩
    intro γ c hγ hc_pos hphase heq
    exact ⟨phaseOneBatchSpec_γ γ c hγ hc_pos hphase heq,
      phaseOneBatchSpec_c_batch γ c hγ hc_pos hphase heq⟩

/-- **Theorem 2 (Asymptotic `L_N[1/3, cFactory + ε]` Factory & Streaming Batch-`K` Runtimes
Under Explicitly Isolated GNFS Smoothness Heuristics — Branches `91` & `92`).**

Bounds the explicit uninterpreted cost functions `HEURISTIC_factoryPrecompTime`,
`HEURISTIC_factoryAdviceSpace`, `HEURISTIC_factoryOnlineTime`, `HEURISTIC_batchAmortizedTime`,
and `HEURISTIC_batchWorkingRAM` at `optimalFactorySpec` and `optimalBatchSpec`. -/
theorem factory_and_batch_heuristic_runtimes (ε : ℝ) (hε : 0 < ε) :
    (∃ N₀ : ℕ, ∀ N : ℕ, N₀ ≤ N →
      0 ≤ HEURISTIC_factoryPrecompTime optimalFactorySpec N ∧
      0 ≤ HEURISTIC_factoryAdviceSpace optimalFactorySpec N ∧
      0 ≤ HEURISTIC_factoryOnlineTime optimalFactorySpec N ∧
      HEURISTIC_factoryPrecompTime optimalFactorySpec N ≤
        L_func (N : ℝ) ((1 : ℝ) / 3) (cPreFactory + ε) ∧
      HEURISTIC_factoryAdviceSpace optimalFactorySpec N ≤
        L_func (N : ℝ) ((1 : ℝ) / 3) (cFactory + ε) ∧
      HEURISTIC_factoryOnlineTime optimalFactorySpec N ≤
        L_func (N : ℝ) ((1 : ℝ) / 3) (cFactory + ε)) ∧
    (∃ N₀ : ℕ, ∀ N : ℕ, N₀ ≤ N →
      0 ≤ HEURISTIC_batchAmortizedTime optimalBatchSpec N ∧
      0 ≤ HEURISTIC_batchWorkingRAM optimalBatchSpec N ∧
      HEURISTIC_batchAmortizedTime optimalBatchSpec N ≤
        L_func (N : ℝ) ((1 : ℝ) / 3) (cFactory + ε) ∧
      HEURISTIC_batchWorkingRAM optimalBatchSpec N ≤
        L_func (N : ℝ) ((1 : ℝ) / 3) (cFactory / 2 + ε)) := by
  constructor
  · have h := HEURISTIC_factory_gnfs_smoothness_runtime optimalFactorySpec ε hε
    rw [optimalFactorySpec_c_pre, optimalFactorySpec_c_space, optimalFactorySpec_c_on] at h
    exact h
  · have h := HEURISTIC_batch_gnfs_streaming_runtime optimalBatchSpec ε hε
    rw [optimalBatchSpec_c_batch, optimalBatchSpec_max_b] at h
    exact h

/-- **Theorem 3 (`G1`-Unconditional Coppersmith Factory Master — Branch `100`, ZERO `HEURISTIC_*`).** -/
theorem g1_unconditional_factory_master :
    (1 / (1 + G1Unconditional.δStar ^ 2 * G1Unconditional.αStar) = Real.sqrt 6 - 2) ∧
    (Real.sqrt 6 - 2 < (1 : ℝ) / 2) ∧
    (2 * G1Unconditional.stage2OnlineExponent = G1Unconditional.cFactory) ∧
    (∃ (δ₀ C : ℝ) (X₀ : ℕ),
      0 < δ₀ ∧ δ₀ < (1 : ℝ) / 8 ∧ 0 < C ∧
      Real.sqrt 6 - 2 ≤ (1 : ℝ) / 2 - 3 * δ₀ ∧
      ∀ (X B q r : ℕ),
        max X₀ 1 ≤ X →
        Real.exp ((Real.log (X : ℝ)) ^ ((1 : ℝ) / 4)) ≤ (B : ℝ) →
        B ≤ X →
        1 ≤ q →
        (q : ℝ) ≤ (X : ℝ) ^ (Real.sqrt 6 - 2) →
        Nat.Coprime r q →
        (Classiquant.G1NFS.Axioms.smoothCountCoprime (X / 2) B q : ℝ) /
            (2 * (Nat.totient q : ℝ)) -
          C * (X : ℝ) ^ ((1 : ℝ) / 2 + δ₀) * (q : ℝ) ^ δ₀ ≤
          (Classiquant.G1NFS.Axioms.smoothCountAP X B q r : ℝ) ∧
        (Classiquant.G1NFS.Axioms.smoothCountAP X B q r : ℝ) ≤
          2 * (Classiquant.G1NFS.Axioms.smoothCountCoprime (2 * X) B q : ℝ) /
            (Nat.totient q : ℝ) +
          C * (X : ℝ) ^ ((1 : ℝ) / 2 + δ₀) * (q : ℝ) ^ δ₀) :=
  ⟨G1Unconditional.factory_modulus_ratio_eq,
   G1Unconditional.factory_modulus_ratio_lt_half,
   G1Unconditional.two_mul_stage2OnlineExponent_eq_cFactory,
   G1Unconditional.g1_factory_activates_dirichlet_grh_ap⟩

/-- **Theorem 4 (100% `ZFC`-Unconditional `𝔽_p*` DLP & Orthogonal Virtual-Log Master — Branch `100`).** -/
theorem zfc_unconditional_fp_dlp_master :
    (G1Unconditional.cPreDLP * G1Unconditional.cOnDLP = 1) ∧
    (G1Unconditional.cOnDLP < (1 : ℝ) ∧ (1 : ℝ) < G1Unconditional.cPreDLP) ∧
    (∀ cS : ℝ, 0 < cS → G1Unconditional.cPreDLP ≤ G1Unconditional.cPreDLP_curve cS) ∧
    (∀ (b M₀ : ℕ), 2 ≤ b → 1 ≤ M₀ →
      ((Finset.range (b * (2 * M₀ - 1))).filter
          (fun n => b * (M₀ - 1) < n ∧ Nat.Coprime n b)).card =
      M₀ * Nat.totient b) ∧
    (∀ (R m r : ℕ)
        (M : Matrix (Fin R) (Fin m) (ZMod r))
        (x_hat x_true : Fin m → ZMod r) (rhs : Fin R → ZMod r)
        (c : Fin R → ZMod r) (v_t : Fin m → ZMod r),
      M.mulVec x_hat = rhs →
      M.mulVec x_true = rhs →
      v_t = M.transpose.mulVec c →
      dotProduct v_t x_hat = dotProduct v_t x_true ∧
      dotProduct v_t x_hat = dotProduct c rhs) :=
  ⟨G1Unconditional.cPreDLP_mul_cOnDLP,
   G1Unconditional.cOnDLP_lt_one_lt_cPreDLP,
   fun _ hcS => G1Unconditional.cPreDLP_le_curve hcS,
   G1Unconditional.stage1_residue_class_card,
   fun _ _ _ M x_hat x_true rhs c v_t h_hat h_true hc =>
     G1Unconditional.orthogonal_virtual_log_identity M x_hat x_true rhs c v_t h_hat h_true hc⟩

/-- **Theorem 5 (Post-2048 `RSA-3072..8192` ASIC Floors & Non-Monic `(1, d)` `Batch-K` Master — Branch `98`).** -/
theorem post2048_and_nonmonic_batchk_master :
    HEURISTIC_post2048_rsa_asic_floors.rsa3072.totalCost ≤ (2 : ℝ) ^ ((1214 : ℝ) / 10) ∧
    HEURISTIC_post2048_rsa_asic_floors.rsa4096.totalCost ≤ (2 : ℝ) ^ ((1373 : ℝ) / 10) ∧
    HEURISTIC_post2048_rsa_asic_floors.rsa6144.totalCost ≤ (2 : ℝ) ^ ((1673 : ℝ) / 10) ∧
    HEURISTIC_post2048_rsa_asic_floors.rsa8192.totalCost ≤ (2 : ℝ) ^ ((1901 : ℝ) / 10) ∧
    HEURISTIC_nonmonic_batchk_gains.batch6144.amortizedCost * (2 : ℝ) ^ ((54 : ℝ) / 10) ≤
      (2 : ℝ) ^ ((1673 : ℝ) / 10) ∧
    HEURISTIC_nonmonic_batchk_gains.batch8192.amortizedCost * (2 : ℝ) ^ ((74 : ℝ) / 10) ≤
      (2 : ℝ) ^ ((1901 : ℝ) / 10) :=
  Post2048BatchK.post2048_and_nonmonic_batchk_heuristic

/-- **Theorem 6 (Two-Phase Pre-Indexed Residue-Bucket Factory Master — Branch `103`).** -/
theorem two_phase_bucket_factory_unconditional_master :
    (TwoPhaseBucket.cSpaceBucket 0 = TwoPhaseBucket.cFactoryBucket) ∧
    (∀ β_idx : ℝ, β_idx ≤ TwoPhaseBucket.βIdxCrit →
      TwoPhaseBucket.cPreBucket β_idx =
        (Real.sqrt 6 / 2) * TwoPhaseBucket.cFactoryBucket) ∧
    (∀ β_idx : ℝ, TwoPhaseBucket.βIdxCrit ≤ β_idx →
      TwoPhaseBucket.cPreBucket β_idx = TwoPhaseBucket.cSpaceBucket β_idx) ∧
    (TwoPhaseBucket.cPreBucket (TwoPhaseBucket.cFactoryBucket / 2) =
      (3 / 2) * TwoPhaseBucket.cFactoryBucket) ∧
    (∀ (d : ℕ) (c : ℕ → ℤ) (p a₁ b₁ u₁ a₂ b₂ u₂ : ℤ),
      p ∣ b₁ * u₁ - 1 →
      p ∣ b₂ * u₂ - 1 →
      p ∣ a₁ * u₁ - a₂ * u₂ →
      (p ∣ TwoPhaseBucket.evalHomog d c a₁ b₁ ↔
        p ∣ TwoPhaseBucket.evalHomog d c a₂ b₂)) ∧
    (TwoPhaseBucket.cInfoOracle < TwoPhaseBucket.cFactoryBucket) :=
  ⟨TwoPhaseBucket.cSpaceBucket_zero,
   TwoPhaseBucket.cPreBucket_eq_of_le_crit,
   TwoPhaseBucket.cPreBucket_eq_cSpaceBucket_of_ge_crit,
   TwoPhaseBucket.cPreBucket_full,
   TwoPhaseBucket.evalHomog_dvd_invariance,
   TwoPhaseBucket.cInfoOracle_lt_cFactoryBucket⟩

end Classiquant.Factory
