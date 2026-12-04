# ClassiQuant Lean 4 Formalization — Architecture & Verifier Guide

This directory contains a self-contained Lean 4 (`v4.29.0` / Mathlib `v4.33.1`) formalization of the ClassiQuant classical factoring, discrete-logarithm, elliptic-curve, two-phase preprocessing, physical-realism, and quantum-simulation results (Waves 0–23, Branches `00`–`126`), organized as a **strict topologically numbered DAG (`0`..`33`)** with **zero `sorry`**, **zero `admit`**, **zero `unsafe`**, **zero `native_decide`**, and **100% axiom utilization**.

---

## 1. Quick Verifier Reproduction

1. **Compile and kernel-verify all 34 targets (`0_Prelude`..`33_VerifyAll`):**
   ```bash
   lake build
   ```
2. **Inspect the exact minimal axiom list of any headline theorem:**
   Open `33_VerifyAll.lean` or run:
   ```bash
   lake env lean --stdin <<'EOF'
   import «33_VerifyAll»
   -- Tier A: 100% Pure Mathlib / ZFC (zero AXIOM_*, zero G1, zero HEURISTIC_*)
   #print axioms Classiquant.Verify.TierA_PureMathlib.ecc_prime_field_pure_seals
   #print axioms Classiquant.Verify.TierA_PureMathlib.universal_rsa_vieta_and_coppersmith_seals
   #print axioms Classiquant.Verify.TierA_PureMathlib.sub120_tightening_zfc_and_3nm_inversion
   -- Tier B: Unconditional ZFC + Verified Literature AXIOM_* (zero G1, zero HEURISTIC_*)
   #print axioms Classiquant.Verify.TierB_UnconditionalLiterature.ecc_algebraic_cover_and_wagner_seals
   #print axioms Classiquant.Verify.TierB_UnconditionalLiterature.bn254_g2_fp_simplicity
   -- Tier C: Conditional on G1 (Dirichlet GRH) + Verified Literature AXIOM_* (zero HEURISTIC_*)
   #print axioms Classiquant.Verify.TierC_G1DirichletGRH.g1_factory_master
   #print axioms Classiquant.Verify.TierC_G1DirichletGRH.g1_anchor_mrnfs
   -- Tier D: Calibrated Heuristic Floors (explicitly isolating HEURISTIC_*)
   #print axioms Classiquant.Verify.TierD_CalibratedHeuristics.sub120_and_3nm_physical_blueprint
   EOF
   ```
   - **Reading `#print axioms` output:**
     - On `TierA_PureMathlib` theorems, `#print axioms` prints only Lean's three standard classical foundations (`propext`, `Classical.choice`, `Quot.sound`) — zero project `AXIOM_*` or `HEURISTIC_*` assumptions.
     - On `TierB`–`TierD` theorems, `#print axioms` lists **both** the substantive mathematical theorems invoked (e.g., `AXIOM_gauss_digamma_L1_rep`) **and** the uninterpreted carrier types, operations, and cost functions used to state them (e.g., `AXIOM_ClassGroup`, `AXIOM_<alg>BitOps`). By contrast, plain numerical constants and parameter bundles (such as `N2_exponent := 105` in `1_RSA_Axioms.lean`) are ordinary `def`s/`structure`s carrying zero logical proof power.

---

## 2. Strict Numbered DAG & Epistemic Purity Rules

Every top-level module `k` (`0 ≤ k ≤ 33`) may import **only** `Mathlib` and modules `< k`. Every module belongs to **strictly one** of four disjoint roles:

1. **Shared Pure-Mathlib Prelude (`0_Prelude.lean`):**
   Shared definitions (`IsSmooth`, `L_func`) and reusable real-power / monotonicity lemmas. Contains **zero** `axiom` declarations.
2. **Verified Literature Axiom Layers (`*_Axioms.lean` — `1`, `4`, `9`, `11`, `14`, `17`, `19`, `23`, `26`):**
   - **Zero proofs** (`theorem`, `lemma`, `example`, or `by` blocks) and **zero `HEURISTIC_*`** declarations.
   - Every `axiom` is prefixed `AXIOM_<name>` and cites an explicit published source (authors, year, venue, theorem/section).
   - Conditional results under Dirichlet GRH (`G1`) are explicitly named `AXIOM_g1_<name>` so `#print axioms` immediately distinguishes unconditional `ZFC` theorems from `G1`-conditional theorems.
   - Complexity upper bounds constrain explicit uninterpreted cost functions (`AXIOM_<alg>BitOps`), never vacuous existential `∃ T ≥ 0, T ≤ ...` formulas.
   - **Zero dead axioms:** every `AXIOM_*` declaration in the repository is actively exercised by a downstream theorem.
3. **Explicitly Flagged Heuristic Layers (`*_Heuristics.lean` — `2`, `5`, `7`, `12`, `15`, `21`, `24`, `27`, `29`, `31`):**
   - **Zero proofs** and **zero `AXIOM_*` declarations** (heuristic files may *import* earlier `0_Prelude` or `*_Axioms` modules solely to reference shared mathematical types and definitions such as `L_func`, `N2_exponent`, or `AXIOM_EllipticCurveFq`).
   - Every unproven conjecture (`H_sign`, thin-set GNFS/TNFS Dickman–Buchstab smoothness `H_thin`, SGE fill-in, calibrated ASIC hardware parameters) is prefixed `HEURISTIC_<name>` so `#print axioms` is a 100% transparent ledger.
   - **Modeling scope of Tier D bounds:** Concrete ASIC bit-operation and 3nm wafer/Joule floors (`≤ 2^98.0`, `≤ 2^114.43`, `≤ 2^89`, `RSA-4096 > Ed25519` TWh/wy, etc.) machine-check the algebraic reductions, parameter admissibility, and numerical exponent derivations *relative to* their explicitly surfaced `HEURISTIC_*` parameter/cost models (rather than formalizing gate-level RTL hardware synthesis or bit-level Turing machines).
4. **Recursive Derivation Trees (`3`, `6`, `8`, `10`, `13`, `16`, `18`, `20`, `22`, `25`, `28`, `30`, `32`) & Verification Tip (`33_VerifyAll.lean`):**
   - **Zero `axiom`s**, **zero `sorry`**, **zero `admit`**.
   - Within each derivation folder `<k>_<Name>`, `<k>_<Name>.lean` is a concise root file importing its child premise leaves inside `<k>_<Name>/*.lean` (children never import parents or siblings).
   - **Selective cross-folder leaf imports (`imp < k`):** When an earlier derivation root `<m>_<Name>.lean` (`m < k`) aggregates both heuristic-free (`Tier A/B/C`) and heuristic (`Tier D`) leaves, downstream `Tier A/B/C` modules import the specific heuristic-free leaf (e.g., `«3_RSA».FactoringReduction`, `«6_G1_NFS_Relations».ExponentConstants`, `«16_BN254_DSA_MODP_Floors».OnlineDLPFloors`) rather than the mixed root `<m>_<Name>`, preserving **module-level import isolation** from `*_Heuristics` files while strictly obeying `m < k`.

---

## 3. Subagent Dispatch & Recursive Fan-Out Rules

Whenever dispatching subagents to add, refactor, or audit modules inside `formalization/`:

1. **Always Enable Subagent Fan-Out (`EnableSubagentTools: true` or `self`):**
   When defining custom subagent types (`define_subagent`) or invoking folder-level agents on recursive derivation trees (`<k>_<Name>`), **always set `EnableSubagentTools: true`** (or invoke `self`). Each folder-level subagent should fan out child subagents in parallel across its independent `<k>_<Name>/*.lean` premise leaves instead of drafting multi-leaf folders sequentially.
2. **Zero `run_command` Inside Subagents (Coordinator-Only `lake build`):**
   Every subagent at every depth must be strictly prohibited from calling `run_command` (never run `lake build`, `lean`, or shell scripts from a subagent — subagents in compile-fix loops hang and contend on `.lake` build locks). Subagents use `read_file`, `write_file`, and `edit_file` only; **only the top-level coordinator** runs `lake build` and `#print axioms` once files land.
3. **Pass Explicit File Paths:**
   Always give subagents exact file paths in their prompts (`list_dir` and `find_by_name` are not exposed to subagents while `run_command` is prohibited).

---

## 4. Complete Module & Headline-Theorem Map (`0`..`33`)

| # | Target | Role | Headline Theorems / Contents | Epistemic Tier |
| :-: | :--- | :--- | :--- | :--- |
| `0` | `0_Prelude` | Prelude | `IsSmooth`, `L_func`, `rpow`/cube/sixth-power/base-2 lemmas | Pure Mathlib |
| `1` | `1_RSA_Axioms` | Axioms | Montgomery (1994), Coppersmith–Kaltofen (1994/95), Thomé (2002), Bernstein (2004), Dickman/Alladi/Marsaglia–Zaman–Marsaglia (1989), Rosser–Schoenfeld (1962) | `AXIOM_*` |
| `2` | `2_RSA_Heuristics` | Heuristics | `RSA2048GNFSModel`, `HEURISTIC_rsa2048_gnfs_smoothness_and_sge` | `HEURISTIC_*` |
| `3` | `3_RSA` | Derivations | `rsa2048_unconditional_pipeline_foundations` (Tier B); `rsa2048_ideal_asic_floor` (`≤ 2^98.0`), `rsa2048_honestQ_asic_floor` (`≤ 2^98.7`), `rsa2048_end_to_end_asic_factoring` (Tier D) | Tier B & Tier D |
| `4` | `4_G1_NFS_Axioms` | Axioms | `G1` smooth-AP & short-interval AP, Hildebrand–Tenenbaum coprime smoothness, Stark (1974) + `G1` + Lagarias–Odlyzko (1977) + Dirichlet–Minkowski | `AXIOM_*` + `G1` |
| `5` | `5_G1_NFS_Heuristics` | Heuristics | `HEURISTIC_H_sign_nontrivial_congruence` (`H_sign`) | `HEURISTIC_*` |
| `6` | `6_G1_NFS_Relations` | Derivations | `g1_unconditional_nfs_and_mnfs_relations` (Tier C); `g1_full_factoring_under_H_sign` (Tier D) | Tier C & Tier D |
| `7` | `7_Factory_Heuristics` | Heuristics | Explicit Factory/Batch runtime functions & post-2048 `RSA-3072..8192` / non-monic `Batch-K` ASIC models | `HEURISTIC_*` |
| `8` | `8_Batch_Factory_Factoring` | Derivations | `factory_and_batch_duality_unconditional`, `zfc_unconditional_fp_dlp_master`, `two_phase_bucket_factory_unconditional_master` (Tier A); `g1_unconditional_factory_master` (Tier C); `factory_and_batch_heuristic_runtimes`, `post2048_and_nonmonic_batchk_master` (Tier D) | Tier A, C, & D |
| `9` | `9_Reductions_Axioms` | Axioms | Minkowski (1896), LLL (1982), Gauss/Schoof/`G1` genus primes, Gauss (1813) digamma & Dirichlet (1837) Parseval | `AXIOM_*` (+ `G1`) |
| `10` | `10_Factoring_Reductions` | Derivations | `unconditional_digamma_parseval_wall` (`MSE ≥ 1/(588 X)`, Tier B); `unconditional_factoring_reductions` (Tier C) | Tier B & Tier C |
| `11` | `11_MNT4_Axioms` | Axioms | `MNT4-753` 2-cycle existence, Kim–Barbulescu `exTNFS` norm bound, Galois orbit reduction, Pollard-`ρ` with automorphisms | `AXIOM_*` |
| `12` | `12_MNT4_Heuristics` | Heuristics | `MNT4-753` (`(4,1,2)` polar-`C₄`) & `MNT6-753` TNFS/SGE/ASIC models | `HEURISTIC_*` |
| `13` | `13_MNT4_753_Collapse` | Derivations | `mnt4_753_structural_algebra_unconditional` (`(4,6)` cycle uniqueness, `X·Y = 6`, De Moivre `C₄`, `16×` LA cut, `6×` Pollard-`ρ`, Tier B); `mnt4_753_asic_collapse_heuristic` (`≤ 2^114.43` / `≤ 2^113.86`, Tier D) | Tier B & Tier D |
| `14` | `14_DLP_Floors_Axioms` | Axioms | `BN254` sextic twist, Weil restriction, Tate isogeny, Poincaré reducibility, general-`λ` `exTNFS` norm bound | `AXIOM_*` |
| `15` | `15_DLP_Floors_Heuristics` | Heuristics | `DSA-2048`, `MODP-2048`, `BN254`, `BLS48-581`, `KSS18-638`, `KSS16-330`, `BW6-509` ASIC models | `HEURISTIC_*` |
| `16` | `16_BN254_DSA_MODP_Floors` | Derivations | `zfc_virtual_logs_and_subspace_span_master`, `online_dlp_ecm_floors_unconditional_master` (with Branch `104` `vOW` crossovers, Tier A); `bn254_g2_simplicity_master` (Tier B); `g1_anchor_mrnfs_unconditional_master` (Tier C); `dlp_concrete_asic_floors_master`, `higher_pairing_collapses_master` (Tier D) | Tier A, B, C, & D |
| `17` | `17_Walls_Axioms` | Axioms | Eckart–Young–Mirsky (1936/60), Bravyi et al. (2019), Dehaene–De Moor (2003), Sylvester (1840), Hadamard (1893) | `AXIOM_*` |
| `18` | `18_Factoring_Walls` | Derivations | `sextnfs_and_hsign_unconditional_walls` (Tier A); `unconditional_factoring_and_quantum_sim_walls` (`MPS χ ≥ 2^950`, `CCZ`/graph-state extent, `2-MNFS`, `SM-SNFS`, Tier B) | Tier A & Tier B |
| `19` | `19_ExtECDLP_Axioms` | Axioms | Diem–Gaudry (2009/11), Schwartz–Zippel, Canny GCP, `GHS`/Diem (2002/03), Kani–Recillas, Riemann–Roch, Enge–Gaudry (2002), `BBJLP08`, Hochster–Eagon / `FGHR14` `D_r` & `K_r` | `AXIOM_*` |
| `20` | `20_ExtECDLP_Unconditional` | Derivations | `zfc_unconditional_ext_ecdlp_master` (`AI-GGM` violation, Frozen-Anchor `1-LP` variational optimality `< 1/2`, `GHS` `< 1/2`, `m = 3` `g = 4` emptiness, Tier B) | Tier B |
| `21` | `21_ExtECDLP_Heuristics` | Heuristics | `GLS-256` (`m = 4`), smooth plane quartic (`m = 3, 6`), Twisted-Edwards `K₅` (`m = 5`) ASIC models | `HEURISTIC_*` |
| `22` | `22_ExtECDLP_Collapses` | Derivations | `two_phase_fourq_and_g2_hasse_seal_master` (Tier A); `ext_ecdlp_descent_algebra_unconditional` (Tier B); `ext_ecdlp_concrete_collapses_heuristic` (Tier D) | Tier A, B, & D |
| `23` | `23_ClassGroup_Axioms` | Axioms | Gauss reduced forms, Littlewood + `G1` class number, `G1` split-prime Chebyshev, Cox exact sequence, Castagnos–Laguillaumie, Dedekind–Minkowski tower | `AXIOM_*` (+ `G1`) |
| `24` | `24_ClassGroup_Heuristics` | Heuristics | `CL-2048` (`n_q = 512`) & `VDF-2048` (`n_K = 2048`) `SIQS-M16` + `3LP` + `Wiedemann-Dixon` `ℤ`-LIF models | `HEURISTIC_*` |
| `25` | `25_ClassGroup_DLP` | Derivations | `bqf_sub_half_sqrt_disc_unique`, `classGroup_la_saturation_curve`, `prp_top_shell_ecm_bypass` (Tier A); `classgroup_dlp_structural_and_conservation_unconditional` (Tier B); `g1_classgroup_analytic_bounds` (Tier C); `cl2048_and_vdf2048_floors_heuristic` (`≤ 2^89`, `≤ 2^132.5`, Tier D) | Tier A, B, C, & D |
| `26` | `26_ECC_Axioms` | Axioms | Tate/Milne/Silverman twist exclusion & Weil restriction, Clifford–Riemann–Roch & Shimura CM degree, Weil–Bombieri–Kohel–Shparlinski Artin–Schreier–Lang interval sum, `GHS`/Hess char-2 genus, Dickson/Beauville `N_{PGL₂}(V₄) ≅ S₄`, Cantor/Gaudry Kummer BFS, Donagi–Smith Fano `(7,1)` Genus-3 `(2,2,2)`-isogeny | `AXIOM_*` |
| `27` | `27_ECC_Heuristics` | Heuristics | `Ed25519`, `secp256k1`, `P-256`, `P-384`, `Curve448`, binary NIST `K/B-163..283`, `OAKLEY-3/4`, `X9.62 c2pnb272w1`, `Kum1271`, & 256-bit Genus-3 `HECC` ASIC models | `HEURISTIC_*` |
| `28` | `28_Standard_And_Binary_ECC` | Derivations | `ecc_prime_field_pure_seals_master`, `ecc_binary_and_composite_pure_master` (Tier A); `ecc_algebraic_cover_and_wagner_seals_unconditional` (Tier B); `ecc_and_hecc_concrete_floors_heuristic` (Tier D) | Tier A, B, & D |
| `29` | `29_UniversalRSA_Heuristics` | Heuristics | Universal `Exp-Anchor` `RSA-2048..8192`, Fermat-NTT cascade & `RSA-8192` Hybrid-Knee, live streaming `Batch-M`, & Multi-Prime `RSA` `EECM` vs. `GNFS` models | `HEURISTIC_*` |
| `30` | `30_Universal_TwoPhase_RSA` | Derivations | `universal_rsa_vieta_and_coppersmith_seals_master`, `universal_rsa_shared_anchor_and_oversieving_master`, `universal_rsa_sub120_and_active_ram_master` (Tier A); `universal_rsa_concrete_floors_heuristic` (Tier D) | Tier A & Tier D |
| `31` | `31_Physical_And_Sub120_Heuristics` | Heuristics | `125` 1-shot `DSA/MODP/BN-254/MNT4` backports, sub-`2^120` `Fresh BN-254`/`BW6-633`/`CL-2048`, & `126` 3nm wafer-year/Joule models (`RSA-2048/4096/8192`, `Ed25519`, `MNT4-753`, `CL-2048` vs. `Chia VDF-2048`) | `HEURISTIC_*` |
| `32` | `32_General_Sub120_And_Physical` | Derivations | `joint_sm_and_zfc_laws_master`, `sub120_tightening_zfc_and_3nm_inversion_master` (Tier A); `sub120_and_3nm_physical_blueprint_heuristic` (Tier D) | Tier A & Tier D |
| `33` | `33_VerifyAll` | Verification | Imports all derivation roots and type-checks all 45 headline theorems across Tiers A–D | All Tiers |
