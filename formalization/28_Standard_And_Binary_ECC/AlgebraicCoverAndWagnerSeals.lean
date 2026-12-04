import Mathlib.Analysis.Real.Sqrt
import Mathlib.Analysis.SpecialFunctions.Pow.Real
import Mathlib.Analysis.SpecialFunctions.Log.Basic
import Mathlib.Data.Nat.Prime.Basic
import Mathlib.Tactic
import «0_Prelude»
import «26_ECC_Axioms»

/-!
# Slice A (`Tier B` — `UnconditionalLiterature`) — Algebraic Cover, CM, Wagner, & Genus-2/3 Seals (`AlgebraicCoverAndWagnerSeals`)

Zero-heuristic (`Tier B`) derivations exercising **100%** of the published-literature declarations
in `«26_ECC_Axioms»` (**zero** `27_ECC_Heuristics` import, **zero** `sorry`):

1. **Non-Base-Change Frobenius/Milne Isolation & `> 2^120` Base-Field Seal (`112` Thm 1):**
   Every extension curve `E'' / 𝔽_{p^m}` receiving `E(𝔽_p)[ℓ]` is `𝔽_{p^m}`-isogenous to
   `E ×_{𝔽_p} 𝔽_{p^m}`, isolates `E(𝔽_p)[ℓ]` in a single rank-`1` `𝔽_p`-factor under Weil
   restriction, and keeps any subfield descent base field at `≥ p > 2^120`.
2. **Clifford–Riemann–Roch `> 2^267` Cover `FAST-KILL` & Shimura CM Degree `≥ 2^253` (`112` Thms 2–3):**
   Every projective cover `C ⊂ ℙ^r_{𝔽_p}` (`g, r ≥ 2`) leaves `D - r ≥ 2` residual points and
   exceeds `2^267 > 2^120` bit-ops on 256-bit `ECC`, while global CM `𝔏₁`-torsion lifts generate
   ray class fields of degree `≥ 2^253`.
3. **Weil–Bombieri–Artin–Schreier–Lang Wagner `k = 4` Obstruction (`122` Lem 1.1 & Thm 1):**
   On 256-bit `E(𝔽_p)` (`2^254 ≤ p ≤ 2^256`, `ℓ ≥ 2^252`), `L = 2^84` interval-filtered rectangle
   joins recover `< 2^(-30) < 1` expected valid pairs per join step.
4. **`PGL_2` Normalizer `K_5` Exclusion & `Kum1271` Weight-2 BFS `O(S)` Collapse (`110` Thms 1–2):**
   `gcd(5, |N_{PGL_2}(V_4)|) = 1` and `gcd(5, exp C_{PGL_2}(V_4)) = 1` (while `3 ∣ |N_{PGL_2}(V_4)|`),
   and weight-`2` Mumford splitting solves `S` Kummer vertices in `≤ 4 S < S²` modular operations.
5. **Composite Binary `GHS` (`OAKLEY-3/4` `g = 15`, `X9.62` `g = 6`), Prime-Degree `GHS` Seal, &
   Fano `(7,1)` Genus-3 `HECC` `75%` Plane-Quartic Transfer (`120` Thm 1.2 & `124` Thms 1.1, 2.3).**
-/

namespace Classiquant.ECC.AlgebraicCoverSeals

open Classiquant.ECC.Axioms

/-! ## Section 1: Non-Base-Change Twist Exclusion & Milne Weil-Restriction Seal (`112` Thm 1) -/

/-- On any 256-bit ordinary prime-field curve `E / 𝔽_p` (`p ≥ 2^255 - 19`, `ℓ > max(7, 2 √p)`),
any `E'' / 𝔽_{p^m}` (`2 ≤ m < ℓ`) receiving `E(𝔽_p)[ℓ]` is `𝔽_{p^m}`-isogenous to `E ×_{𝔽_p} 𝔽_{p^m}`,
has `ℓ`-torsion Weil-restriction `𝔽_p`-factor rank `1`, and forces any subfield descent base field
to exceed `2^120`. -/
theorem ecc256_milne_twist_exclusion_and_base_seal
    (E : OrdPrimeECCParams) (m : ℕ)
    (hp255 : 2 ^ 255 - 19 ≤ E.p)
    (hell7 : 7 < E.ell)
    (hellHasse : 2 * Real.sqrt (E.p : ℝ) < (E.ell : ℝ))
    (hm2 : 2 ≤ m) (hmell : m < E.ell)
    (E'' : AXIOM_ExtEllipticCurve E.p m)
    (hrec : AXIOM_ReceivesPrimeSubgroupHom E E'') :
    AXIOM_IsogenousToBaseChange E E'' ∧
    AXIOM_weilResEllTorsionBaseRank E E'' = 1 ∧
    2 ^ 120 < AXIOM_weilResMinBaseFieldSize E E'' := by
  obtain ⟨hiso, hrank, hq0⟩ :=
    AXIOM_tate_milne_twist_exclusion_and_weil_isolation E m hell7 hellHasse hm2 hmell E'' hrec
  refine ⟨hiso, hrank, ?_⟩
  have h20 : 20 ≤ 2 ^ 120 := by
    have hpow : 32 ≤ 2 ^ 120 := by
      calc
        32 = 2 ^ 5 := by norm_num
        _ ≤ 2 ^ 120 := Nat.pow_le_pow_right (by norm_num) (by norm_num)
    omega
  have h121 : 2 ^ 120 + 2 ^ 120 = 2 ^ 121 := by ring
  have h255 : 2 ^ 121 ≤ 2 ^ 255 := Nat.pow_le_pow_right (by norm_num) (by norm_num)
  omega

/-! ## Section 2: Clifford–Riemann–Roch `> 2^267` Cover `FAST-KILL` & Shimura CM Seal (`112` Thms 2–3) -/

/-- Every smooth projective curve cover `C ⊂ ℙ^r_{𝔽_p}` (`g ≥ 2`, `r ≥ 2`) over a 256-bit prime
`p ≥ 2^255 - 19` leaves `D - r ≥ 2` residual hyperplane intersection points and exceeds `2^267 > 2^120`
index-calculus bit-ops across all factor-base sizes `B0 ≥ 1`. -/
theorem ecc256_clifford_riemann_roch_fast_kill
    (p g r B0 : ℕ) (hp : Nat.Prime p) (hp255 : 2 ^ 255 - 19 ≤ p)
    (hg : 2 ≤ g) (hr : 2 ≤ r) (hB0 : 1 ≤ B0)
    (C : AXIOM_PrimeFieldCurveCover p g r) :
    2 ≤ AXIOM_hyperplaneDegree C - r ∧
    (2 : ℝ) ^ (267 : ℝ) < AXIOM_coverIndexCalculusBitOps C B0 ∧
    (2 : ℝ) ^ (120 : ℝ) < AXIOM_coverIndexCalculusBitOps C B0 := by
  have hp5 : 5 ≤ p := by
    have hpow : 32 ≤ 2 ^ 255 := by
      calc
        32 = 2 ^ 5 := by norm_num
        _ ≤ 2 ^ 255 := Nat.pow_le_pow_right (by norm_num) (by norm_num)
    omega
  obtain ⟨hdeg, hcost⟩ :=
    AXIOM_clifford_riemann_roch_projective_cover_bound p g r B0 hp hp5 hg hr hB0 C
  have h267 : (2 : ℝ) ^ (267 : ℝ) < AXIOM_coverIndexCalculusBitOps C B0 := hcost hp255
  have h120_le_267 : (2 : ℝ) ^ (120 : ℝ) ≤ (2 : ℝ) ^ (267 : ℝ) :=
    Real.rpow_le_rpow_of_exponent_le (by norm_num : (1 : ℝ) ≤ 2) (by norm_num)
  exact ⟨by omega, h267, lt_of_le_of_lt h120_le_267 h267⟩

/-- On any 256-bit ordinary prime-field curve `E / 𝔽_p` with `ℓ ≥ 6 * 2^253 + 1` (e.g. `secp256k1`
and `NIST P-256` where `ℓ > 2^255`), Shimura's CM ray-class theorem forces
`[K(𝔏₁) : K] ≥ 2^253`. -/
theorem ecc256_shimura_cm_ray_class_seal
    (E : OrdPrimeECCParams)
    (hell253 : 6 * 2 ^ 253 + 1 ≤ E.ell)
    (hellHasse : 2 * Real.sqrt (E.p : ℝ) < (E.ell : ℝ)) :
    2 ^ 253 ≤ AXIOM_cmRayClassExtensionDegree E := by
  have h1 : 1 ≤ 2 ^ 253 := Nat.one_le_pow 253 2 (by norm_num)
  have hell7 : 7 < E.ell := by omega
  have hdeg := AXIOM_shimura_cm_ray_class_torsion_degree E hell7 hellHasse
  omega

/-! ## Section 3: Weil–Bombieri–Artin–Schreier–Lang Wagner `k = 4` Seal (`122` Lem 1.1 & Thm 1) -/

/-- **Overcomplete `k = 4` Wagner Tree Survival Seal (`122` Lem 1.1 & Thm 1(2)):**
on any 256-bit prime-field curve `E / 𝔽_p` (`2^254 ≤ p ≤ 2^256`, `ℓ ≥ 2^252`) with list size
`L = 2^84` and `x`-interval filter width `1 ≤ M ≤ 2^171`, the expected number of surviving pairs
per unit of online rectangle-join work (`T_join = 1`) is strictly `< 2^(-30) < 1`. -/
theorem ecc256_wagner_4tree_survival_lt_2neg30
    (E : OrdPrimeECCParams) (M : ℕ)
    (hp_lo : 2 ^ 254 ≤ E.p) (hp_hi : E.p ≤ 2 ^ 256)
    (hell_lo : 2 ^ 252 ≤ E.ell)
    (hM1 : 1 ≤ M) (hM_hi : M ≤ 2 ^ 171)
    (S : AXIOM_EllipticXIntervalFilter E M) :
    AXIOM_wagnerLevel2ExpectedSurvivors S (2 ^ 84) 1 < (2 : ℝ) ^ (-30 : ℝ) ∧
    (2 : ℝ) ^ (-30 : ℝ) < 1 := by
  have hMp : M ≤ E.p := le_trans hM_hi (le_trans (Nat.pow_le_pow_right (by norm_num) (by norm_num)) hp_lo)
  have hL1 : 1 ≤ 2 ^ 84 := Nat.one_le_pow 84 2 (by norm_num)
  obtain ⟨_hPhi0, hPhi, _hSurv0, hSurv⟩ :=
    AXIOM_weil_bombieri_artin_schreier_lang_interval_bound E M (2 ^ 84) 1 hM1 hMp hL1
      (by norm_num) S
  have hp_pos : (0 : ℝ) < (E.p : ℝ) := by
    have : 0 < E.p := by linarith [E.hp5]
    exact_mod_cast this
  have hell_pos : (0 : ℝ) < (E.ell : ℝ) := by
    have h1 : 1 ≤ 2 ^ 252 := Nat.one_le_pow 252 2 (by norm_num)
    have : 0 < E.ell := by omega
    exact_mod_cast this
  have hp_hi_r : (E.p : ℝ) ≤ (2 : ℝ) ^ (256 : ℕ) := by exact_mod_cast hp_hi
  have hp_lo_r : (2 : ℝ) ^ (254 : ℕ) ≤ (E.p : ℝ) := by exact_mod_cast hp_lo
  have hell_lo_r : (2 : ℝ) ^ (252 : ℕ) ≤ (E.ell : ℝ) := by exact_mod_cast hell_lo
  have hM_hi_r : (M : ℝ) ≤ (2 : ℝ) ^ (171 : ℕ) := by exact_mod_cast hM_hi
  have hexp1 : (2 : ℝ) ≤ Real.exp 1 := by linarith [Real.add_one_le_exp (1 : ℝ)]
  have hlog2 : Real.log 2 ≤ 1 := by
    have h := Real.log_le_log (by norm_num : (0 : ℝ) < 2) hexp1
    rwa [Real.log_exp] at h
  have hlogp : Real.log (E.p : ℝ) ≤ 256 := by
    have h := Real.log_le_log hp_pos hp_hi_r
    rw [Real.log_pow] at h
    norm_num at h
    linarith
  have hsqrtp : Real.sqrt (E.p : ℝ) ≤ (2 : ℝ) ^ (128 : ℕ) := by
    apply Real.sqrt_le_iff.mpr
    refine ⟨by positivity, ?_⟩
    rw [← pow_mul]
    exact hp_hi_r
  have hlog_nonneg : 0 ≤ Real.log (E.p : ℝ) + 2 := by
    have hp1 : (1 : ℝ) ≤ (E.p : ℝ) := by
      have : 1 ≤ E.p := by linarith [E.hp5]
      exact_mod_cast this
    have := Real.log_nonneg hp1
    linarith
  have hPhi_bound : AXIOM_maxNontrivialFourierMag S ≤ 775 * (2 : ℝ) ^ (128 : ℕ) := by
    have hmul : 3 * Real.sqrt (E.p : ℝ) * (Real.log (E.p : ℝ) + 2) ≤
        3 * (2 : ℝ) ^ (128 : ℕ) * (256 + 2) := by
      have h1 : 3 * Real.sqrt (E.p : ℝ) ≤ 3 * (2 : ℝ) ^ (128 : ℕ) := by linarith
      exact mul_le_mul h1 (by linarith) hlog_nonneg (by positivity)
    have h774 : 3 * (2 : ℝ) ^ (128 : ℕ) * (256 + 2) = 774 * (2 : ℝ) ^ (128 : ℕ) := by ring
    have h1_le : (1 : ℝ) ≤ (2 : ℝ) ^ (128 : ℕ) := one_le_pow₀ (by norm_num : (1 : ℝ) ≤ 2)
    linarith
  have hterm1 : (M : ℝ) / (E.p : ℝ) ≤ 1 / (2 : ℝ) ^ (40 : ℕ) := by
    rw [div_le_iff₀ hp_pos]
    have h171_214 : (2 : ℝ) ^ (171 : ℕ) ≤ (2 : ℝ) ^ (214 : ℕ) :=
      pow_le_pow_right₀ (by norm_num : (1 : ℝ) ≤ 2) (by norm_num)
    have hsplit : (1 / (2 : ℝ) ^ (40 : ℕ)) * (2 : ℝ) ^ (254 : ℕ) = (2 : ℝ) ^ (214 : ℕ) := by
      rw [show (254 : ℕ) = 40 + 214 by norm_num, pow_add]
      field_simp
    calc
      (M : ℝ) ≤ (2 : ℝ) ^ (171 : ℕ) := hM_hi_r
      _ ≤ (2 : ℝ) ^ (214 : ℕ) := h171_214
      _ = (1 / (2 : ℝ) ^ (40 : ℕ)) * (2 : ℝ) ^ (254 : ℕ) := hsplit.symm
      _ ≤ (1 / (2 : ℝ) ^ (40 : ℕ)) * (E.p : ℝ) :=
            mul_le_mul_of_nonneg_left hp_lo_r (by positivity)
  have hterm2 : ((2 ^ 84 : ℕ) : ℝ) * AXIOM_maxNontrivialFourierMag S / (E.ell : ℝ) ≤
      775 / (2 : ℝ) ^ (40 : ℕ) := by
    rw [div_le_iff₀ hell_pos]
    have hLcast : ((2 ^ 84 : ℕ) : ℝ) = (2 : ℝ) ^ (84 : ℕ) := by norm_num
    have hsplit : (775 / (2 : ℝ) ^ (40 : ℕ)) * (2 : ℝ) ^ (252 : ℕ) =
        775 * (2 : ℝ) ^ (212 : ℕ) := by
      rw [show (252 : ℕ) = 40 + 212 by norm_num, pow_add]
      field_simp
    calc
      ((2 ^ 84 : ℕ) : ℝ) * AXIOM_maxNontrivialFourierMag S
          = (2 : ℝ) ^ (84 : ℕ) * AXIOM_maxNontrivialFourierMag S := by rw [hLcast]
      _ ≤ (2 : ℝ) ^ (84 : ℕ) * (775 * (2 : ℝ) ^ (128 : ℕ)) :=
            mul_le_mul_of_nonneg_left hPhi_bound (by positivity)
      _ = 775 * ((2 : ℝ) ^ (84 : ℕ) * (2 : ℝ) ^ (128 : ℕ)) := by ring
      _ = 775 * (2 : ℝ) ^ (212 : ℕ) := by rw [← pow_add]
      _ = (775 / (2 : ℝ) ^ (40 : ℕ)) * (2 : ℝ) ^ (252 : ℕ) := hsplit.symm
      _ ≤ (775 / (2 : ℝ) ^ (40 : ℕ)) * (E.ell : ℝ) :=
            mul_le_mul_of_nonneg_left hell_lo_r (by positivity)
  have h2_30_id : (1024 : ℝ) / (2 : ℝ) ^ (40 : ℕ) = (2 : ℝ) ^ (-30 : ℝ) := by
    have h40_pos : (0 : ℝ) < (2 : ℝ) ^ (40 : ℕ) := by positivity
    rw [div_eq_iff (ne_of_gt h40_pos)]
    rw [← Real.rpow_natCast (2 : ℝ) 40, ← Real.rpow_add (by norm_num : (0 : ℝ) < 2)]
    rw [show (-30 : ℝ) + ((40 : ℕ) : ℝ) = ((10 : ℕ) : ℝ) by norm_num, Real.rpow_natCast]
    norm_num
  have hlt30 : AXIOM_wagnerLevel2ExpectedSurvivors S (2 ^ 84) 1 < (2 : ℝ) ^ (-30 : ℝ) := by
    have hsum776 : AXIOM_wagnerLevel2ExpectedSurvivors S (2 ^ 84) 1 ≤
        776 / (2 : ℝ) ^ (40 : ℕ) := by
      calc
        AXIOM_wagnerLevel2ExpectedSurvivors S (2 ^ 84) 1
            ≤ 1 * ((M : ℝ) / (E.p : ℝ) +
                ((2 ^ 84 : ℕ) : ℝ) * AXIOM_maxNontrivialFourierMag S / (E.ell : ℝ)) := hSurv
        _ = (M : ℝ) / (E.p : ℝ) +
              ((2 ^ 84 : ℕ) : ℝ) * AXIOM_maxNontrivialFourierMag S / (E.ell : ℝ) := one_mul _
        _ ≤ 1 / (2 : ℝ) ^ (40 : ℕ) + 775 / (2 : ℝ) ^ (40 : ℕ) := add_le_add hterm1 hterm2
        _ = 776 / (2 : ℝ) ^ (40 : ℕ) := by ring
    have h776_lt : (776 : ℝ) / (2 : ℝ) ^ (40 : ℕ) < (1024 : ℝ) / (2 : ℝ) ^ (40 : ℕ) :=
      div_lt_div_of_pos_right (by norm_num) (by positivity)
    rw [← h2_30_id]
    exact lt_of_le_of_lt hsum776 h776_lt
  refine ⟨hlt30, ?_⟩
  rw [← h2_30_id]
  have h40 : (1024 : ℝ) < (2 : ℝ) ^ (40 : ℕ) := by norm_num
  exact (div_lt_one (by positivity)).mpr h40

/-! ## Section 4: `PGL_2` `K_5` Exclusion & `Kum1271` Weight-2 BFS Collapse (`110` Thms 1–2) -/

/-- For any subfield Twisted-Edwards Klein `V_4` configuration (`p ≥ 5` prime), `5` is coprime to
both `|N_{PGL_2}(V_4)| = 24` and `exp(C_{PGL_2}(V_4)) = 2` (blocking subfield `K_5 + C_5`), while
`3 ∣ |N_{PGL_2}(V_4)|` (unlocking `K_3 + C_3`); meanwhile on any genus-`2` Kummer curve (`ℓ > 3`
prime) with `S ≥ 5` (`2 S ≤ p + 1`), weight-`2` Mumford splitting solves linear algebra via BFS in
`≤ 4 S < S²` modular operations. -/
theorem pgl2_v4_normalizer_and_kummer_weight2_bfs
    (p m ell S : ℕ) (hp : Nat.Prime p) (hp5 : 5 ≤ p) (hm : 1 ≤ m)
    (hell : Nat.Prime ell) (hell3 : 3 < ell)
    (hS5 : 5 ≤ S) (hSp : 2 * S ≤ p + 1)
    (cfg : AXIOM_PGL2KleinV4Config p m)
    (C : AXIOM_Genus2KummerCurve p ell) :
    Nat.gcd 5 (AXIOM_pgl2NormalizerOrder cfg) = 1 ∧
    Nat.gcd 5 (AXIOM_pgl2CentralizerExponent cfg) = 1 ∧
    3 ∣ AXIOM_pgl2NormalizerOrder cfg ∧
    AXIOM_splittingMumfordRowWeight C = 2 ∧
    AXIOM_splittingGraphLinearSolveOps C S ≤ 4 * (S : ℝ) ∧
    AXIOM_splittingGraphLinearSolveOps C S < (S : ℝ) ^ (2 : ℕ) := by
  obtain ⟨hnorm, hcent⟩ := AXIOM_dickson_pgl2_klein_v4_normalizer p m hp hp5 hm cfg
  obtain ⟨hw2, _hbfs0, hbfs⟩ :=
    AXIOM_cantor_gaudry_genus2_kummer_weight2_bfs p ell S hp hp5 hell hell3 (by omega) hSp C
  rw [hnorm, hcent]
  refine ⟨by norm_num, by norm_num, ⟨8, by norm_num⟩, hw2, hbfs, ?_⟩
  have hS_r : (5 : ℝ) ≤ (S : ℝ) := by exact_mod_cast hS5
  have h4S_lt : 4 * (S : ℝ) < (S : ℝ) ^ (2 : ℕ) := by nlinarith
  exact lt_of_le_of_lt hbfs h4S_lt

/-! ## Section 5: Characteristic-2 `GHS` Covers & Fano `(7,1)` Genus-3 Isogeny (`120` & `124`) -/

/-- Unified structural cover theorem for characteristic-2 `GHS` (`OAKLEY-3/4` `g = 15`, `ANSI X9.62`
`g = 6`, and prime-degree NIST `f_m ≥ 29 ⟹ g > 2^28 - 1`) and prime-order Genus-3 hyperelliptic
Fano `(7,1)` `(2,2,2)`-isogenies (`75%` untwisted smooth plane quartic transfer). -/
theorem char2_ghs_and_fano71_genus3_structural_covers
    (q_oak q_x9 d_nist f_m p ell : ℕ)
    (hq_oak : 2 ≤ q_oak) (hq_x9 : 2 ≤ q_x9)
    (hf29 : 29 ≤ f_m) (hd_nist : f_m ≤ d_nist)
    (hp : Nat.Prime p) (hp5 : 5 ≤ p)
    (hell : Nat.Prime ell) (hell2 : 2 < ell)
    (C_oak : AXIOM_Char2GHSCover q_oak 5 4 4 4)
    (C_x9 : AXIOM_Char2GHSCover q_x9 4 3 2 3)
    (C_nist : AXIOM_Char2GHSCover 2 d_nist f_m 1 f_m)
    (C_fano : AXIOM_Genus3Fano71HypCurve p ell) :
    AXIOM_char2GHSCoverGenus C_oak = 15 ∧
    AXIOM_char2GHSCoverGenus C_x9 = 6 ∧
    2 ^ 28 - 1 < AXIOM_char2GHSCoverGenus C_nist ∧
    AXIOM_fano71InvariantLagrangianCount C_fano = 2 ∧
    (∃ Q : AXIOM_SmoothPlaneQuartic p, AXIOM_Admits222IsogenyOverFp2 C_fano Q) ∧
    AXIOM_fano71UntwistedQuarticTransferProb C_fano = (3 : ℝ) / 4 := by
  have hoak := AXIOM_ghs_hess_char2_artin_schreier_genus_formula q_oak 5 4 4 4
    hq_oak (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num) C_oak
  have hx9 := AXIOM_ghs_hess_char2_artin_schreier_genus_formula q_x9 4 3 2 3
    hq_x9 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num) C_x9
  have hnist := AXIOM_ghs_hess_char2_artin_schreier_genus_formula 2 d_nist f_m 1 f_m
    (by norm_num) (by omega) (by omega) hd_nist (by omega) (le_rfl) (by omega) C_nist
  obtain ⟨hf_cnt, hf_isog, hf_prob⟩ :=
    AXIOM_donagi_smith_fano71_genus3_isogeny p ell hp hp5 hell hell2 C_fano
  refine ⟨by norm_num at hoak; exact hoak, by norm_num at hx9; exact hx9, ?_, hf_cnt, hf_isog, ?_⟩
  · rw [hnist]
    have hsplit : 2 ^ f_m = 2 ^ (f_m - 1) + 2 ^ (f_m - 1) := by
      have hf1 : f_m = (f_m - 1) + 1 := by omega
      nth_rw 1 [hf1]
      rw [pow_add]
      ring
    have h28 : 2 ^ 28 ≤ 2 ^ (f_m - 1) :=
      Nat.pow_le_pow_right (by norm_num : 0 < 2) (by omega)
    have hpos28 : 1 ≤ 2 ^ 28 := Nat.one_le_pow 28 2 (by norm_num)
    have hsub0 : f_m - f_m = 0 := Nat.sub_self f_m
    rw [hsub0, pow_zero, hsplit]
    omega
  · rw [hf_prob, hf_cnt]
    norm_num

end Classiquant.ECC.AlgebraicCoverSeals
