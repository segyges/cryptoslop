import «3_RSA»
import «6_G1_NFS_Relations»
import «8_Batch_Factory_Factoring»
import «10_Factoring_Reductions»
import «13_MNT4_753_Collapse»
import «16_BN254_DSA_MODP_Floors»
import «18_Factoring_Walls»
import «20_ExtECDLP_Unconditional»
import «22_ExtECDLP_Collapses»
import «25_ClassGroup_DLP»
import «28_Standard_And_Binary_ECC»
import «30_Universal_TwoPhase_RSA»
import «32_General_Sub120_And_Physical»

/-!
# ClassiQuant Folder `33` — Unified Verifier Entry Point & Epistemic Ledger (`33_VerifyAll`)

Single top-level verification target importing **every** derivation root (`3`, `6`, `8`, `10`,
`13`, `16`, `18`, `20`, `22`, `25`, `28`, `30`, `32`) across the entire `0..33` DAG (Waves 0–23,
Branches `00`–`126`) and binding all 45 headline theorems into four strictly separated epistemic
namespaces:

1. **`Classiquant.Verify.TierA_PureMathlib` (17 master theorems):**
   100% pure Mathlib / `ZFC` theorems (**ZERO** `AXIOM_*`, **ZERO** `G1`, **ZERO** `HEURISTIC_*` —
   `#print axioms` shows only standard Lean foundational axioms `propext`, `Classical.choice`,
   `Quot.sound`).
2. **`Classiquant.Verify.TierB_UnconditionalLiterature` (9 master theorems):**
   Unconditional `ZFC` theorems built on Mathlib + published mathematical literature `AXIOM_*`
   declarations (**ZERO** `G1`, **ZERO** `HEURISTIC_*`).
3. **`Classiquant.Verify.TierC_G1DirichletGRH` (5 master theorems):**
   Theorems conditional on `G1` (`Dirichlet GRH`, tracked via `AXIOM_g1_*` declarations) +
   published literature `AXIOM_*` (**ZERO** `HEURISTIC_*`).
4. **`Classiquant.Verify.TierD_CalibratedHeuristics` (14 master theorems):**
   Concrete dedicated-ASIC bit-operation floors, 3nm wafer/Joule physical models, and asymptotic
   `NFS`/`TNFS` runtimes that transparently isolate their unproven `HEURISTIC_*` model dependencies
   in `#print axioms`.

## Quick Verifier Reproduction
1. Build and kernel-check the entire repository:
   ```bash
   lake build
   ```
2. Print the exact minimal axiom footprint of any theorem (or all 45 headline theorems at once):
   ```bash
   lake env lean --stdin <<'EOF'
   import «33_VerifyAll»
   #print axioms Classiquant.Verify.TierA_PureMathlib.ecc_prime_field_pure_seals
   #print axioms Classiquant.Verify.TierA_PureMathlib.universal_rsa_vieta_and_coppersmith_seals
   #print axioms Classiquant.Verify.TierA_PureMathlib.sub120_tightening_zfc_and_3nm_inversion
   #print axioms Classiquant.Verify.TierB_UnconditionalLiterature.ecc_algebraic_cover_and_wagner_seals
   #print axioms Classiquant.Verify.TierC_G1DirichletGRH.g1_factory_master
   #print axioms Classiquant.Verify.TierD_CalibratedHeuristics.sub120_and_3nm_physical_blueprint
   EOF
   ```
-/

namespace Classiquant.Verify

/-! ### Tier A — 100% Pure Mathlib / `ZFC` (Zero `AXIOM_*`, Zero `G1`, Zero `HEURISTIC_*`) -/
namespace TierA_PureMathlib

abbrev factory_and_batch_duality :=
  @Classiquant.Factory.factory_and_batch_duality_unconditional

abbrev zfc_fp_dlp_and_virtual_logs :=
  @Classiquant.Factory.zfc_unconditional_fp_dlp_master

abbrev two_phase_bucket_factory :=
  @Classiquant.Factory.two_phase_bucket_factory_unconditional_master

abbrev zfc_virtual_logs_and_subspace_span :=
  @Classiquant.DLPFloors.zfc_virtual_logs_and_subspace_span_master

abbrev online_dlp_ecm_and_vow_floors :=
  @Classiquant.DLPFloors.online_dlp_ecm_floors_unconditional_master

abbrev sextnfs_and_hsign_walls :=
  @Classiquant.Walls.sextnfs_and_hsign_unconditional_walls

abbrev fourq_and_pairing_g2_hasse_seal :=
  @Classiquant.ExtECDLP.Collapses.two_phase_fourq_and_g2_hasse_seal_master

abbrev bqf_sub_half_sqrt_disc_unique :=
  @Classiquant.ClassGroup.G1ClassGroupOnline.bqf_sub_half_sqrt_disc_unique

abbrev classgroup_la_saturation_curve :=
  @Classiquant.ClassGroup.G1ClassGroupOnline.classGroup_la_saturation_variational

abbrev prp_top_shell_ecm_bypass :=
  @Classiquant.ClassGroup.G1ClassGroupOnline.prp_top_shell_ecm_bypass

abbrev ecc_prime_field_pure_seals :=
  @Classiquant.ECC.ecc_prime_field_pure_seals_master

abbrev ecc_binary_and_composite_pure :=
  @Classiquant.ECC.ecc_binary_and_composite_pure_master

abbrev universal_rsa_vieta_and_coppersmith_seals :=
  @Classiquant.UniversalRSA.universal_rsa_vieta_and_coppersmith_seals_master

abbrev universal_rsa_shared_anchor_and_oversieving :=
  @Classiquant.UniversalRSA.universal_rsa_shared_anchor_and_oversieving_master

abbrev universal_rsa_sub120_and_active_ram :=
  @Classiquant.UniversalRSA.universal_rsa_sub120_and_active_ram_master

abbrev joint_sm_and_zfc_laws :=
  @Classiquant.PhysicalSub120.joint_sm_and_zfc_laws_master

abbrev sub120_tightening_zfc_and_3nm_inversion :=
  @Classiquant.PhysicalSub120.sub120_tightening_zfc_and_3nm_inversion_master

end TierA_PureMathlib

/-! ### Tier B — Unconditional `ZFC` + Published Literature `AXIOM_*` (Zero `G1`, Zero `HEURISTIC_*`) -/
namespace TierB_UnconditionalLiterature

abbrev rsa2048_pipeline_foundations :=
  @Classiquant.RSA.rsa2048_unconditional_pipeline_foundations

abbrev digamma_parseval_wall :=
  @Classiquant.Reductions.unconditional_digamma_parseval_wall

abbrev mnt4_753_structural_algebra :=
  @Classiquant.MNT4.mnt4_753_structural_algebra_unconditional

abbrev bn254_g2_fp_simplicity :=
  @Classiquant.DLPFloors.bn254_g2_simplicity_master

abbrev factoring_and_quantum_sim_walls :=
  @Classiquant.Walls.unconditional_factoring_and_quantum_sim_walls

abbrev ext_ecdlp_ai_ggm_and_ghs :=
  @Classiquant.ExtECDLP.Unconditional.zfc_unconditional_ext_ecdlp_master

abbrev ext_ecdlp_descent_and_klein_algebra :=
  @Classiquant.ExtECDLP.Collapses.ext_ecdlp_descent_algebra_unconditional

abbrev classgroup_structural_and_cl_splitting :=
  @Classiquant.ClassGroup.classgroup_dlp_structural_and_conservation_unconditional

abbrev ecc_algebraic_cover_and_wagner_seals :=
  @Classiquant.ECC.ecc_algebraic_cover_and_wagner_seals_unconditional

end TierB_UnconditionalLiterature

/-! ### Tier C — `G1`-Conditional (`Dirichlet GRH`) + Published `AXIOM_*` (Zero `HEURISTIC_*`) -/
namespace TierC_G1DirichletGRH

abbrev g1_nfs_and_mnfs_relations :=
  @Classiquant.G1NFS.g1_unconditional_nfs_and_mnfs_relations

abbrev g1_factory_master :=
  @Classiquant.Factory.g1_unconditional_factory_master

abbrev g1_class_number_and_sis_reductions :=
  @Classiquant.Reductions.unconditional_factoring_reductions

abbrev g1_anchor_mrnfs :=
  @Classiquant.DLPFloors.g1_anchor_mrnfs_unconditional_master

abbrev g1_classgroup_analytic_bounds :=
  @Classiquant.ClassGroup.g1_classgroup_analytic_bounds

end TierC_G1DirichletGRH

/-! ### Tier D — Calibrated Heuristic Floors & Runtimes (Explicitly Isolating `HEURISTIC_*`) -/
namespace TierD_CalibratedHeuristics

abbrev rsa2048_ideal_asic_floor :=
  @Classiquant.RSA.RSA2048Floor.rsa2048_ideal_asic_floor

abbrev rsa2048_honestQ_asic_floor :=
  @Classiquant.RSA.RSA2048Floor.rsa2048_honestQ_asic_floor

abbrev rsa2048_end_to_end_asic_factoring :=
  @Classiquant.RSA.rsa2048_end_to_end_asic_factoring

abbrev g1_full_factoring_under_H_sign :=
  @Classiquant.G1NFS.g1_full_factoring_under_H_sign

abbrev factory_and_batch_runtimes :=
  @Classiquant.Factory.factory_and_batch_heuristic_runtimes

abbrev post2048_and_nonmonic_batchk :=
  @Classiquant.Factory.post2048_and_nonmonic_batchk_master

abbrev mnt4_753_asic_collapse :=
  @Classiquant.MNT4.mnt4_753_asic_collapse_heuristic

abbrev dsa_modp_bn254_asic_floors :=
  @Classiquant.DLPFloors.dlp_concrete_asic_floors_master

abbrev higher_pairing_collapses :=
  @Classiquant.DLPFloors.higher_pairing_collapses_master

abbrev ext_ecdlp_concrete_collapses :=
  @Classiquant.ExtECDLP.Collapses.ext_ecdlp_concrete_collapses_heuristic

abbrev cl2048_and_vdf2048_floors :=
  @Classiquant.ClassGroup.cl2048_and_vdf2048_floors_heuristic

abbrev ecc_and_hecc_concrete_floors :=
  @Classiquant.ECC.ecc_and_hecc_concrete_floors_heuristic

abbrev universal_rsa_concrete_floors :=
  @Classiquant.UniversalRSA.universal_rsa_concrete_floors_heuristic

abbrev sub120_and_3nm_physical_blueprint :=
  @Classiquant.PhysicalSub120.sub120_and_3nm_physical_blueprint_heuristic

end TierD_CalibratedHeuristics

end Classiquant.Verify
