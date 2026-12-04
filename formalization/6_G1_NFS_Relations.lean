import «4_G1_NFS_Axioms»
import «5_G1_NFS_Heuristics»
import «6_G1_NFS_Relations».ExponentConstants
import «6_G1_NFS_Relations».MixedRadixSmoothAP
import «6_G1_NFS_Relations».AlgebraicSquareness
import «6_G1_NFS_Relations».HSignFactoring

/-!
# ClassiQuant Folder `6` — `G1`-Unconditional NFS/MNFS Relations & `H_sign`-Isolated Factoring (`6_G1_NFS_Relations`)

Root module for Folder `6` (`«6_G1_NFS_Relations»`), assembling four independent premise leaves
under `6_G1_NFS_Relations/` into two cleanly separated top-level theorems from Branches `35` and `36`:

1. `«6_G1_NFS_Relations».ExponentConstants`:
   Exact AP-distribution exponent law `cTheta (θ) = ((32 * (θ + 1)) / (9 * θ^2))^(1/3)`,
   evaluations `cTheta (1/2)^3 = 64/3` (`2.7734...`), `cTheta 1^3 = 64/9` (`1.9230...`),
   Coppersmith `MNFS` constant `cMNFS^3 = (92 + 26√13)/27` (`1.9019...`),
   strict ordering `cMNFS < cTheta 1 < cTheta (1/2)`, and `54 * cTheta 1 < 105`, `55 * cMNFS < 105`.
2. `«6_G1_NFS_Relations».MixedRadixSmoothAP`:
   Exact mixed-radix homogenization identity and injectivity of `Φ_{a,b}(u)` (Branch `36`,
   Lemma 1.2), plus `G1` Dirichlet-GRH smooth numbers in arithmetic progressions, short-interval
   smooth APs, and Hildebrand–Tenenbaum coprime smoothness bounds.
3. `«6_G1_NFS_Relations».AlgebraicSquareness`:
   `G1` + Stark (1974) + Lagarias–Odlyzko (1977) + Dirichlet–Minkowski algebraic squareness
   character-space dimension and inert-prime density (`≥ 1/3`, failure probability `< 1/1000`,
   using zero non-abelian Hecke/Dedekind ERH).
4. `«6_G1_NFS_Relations».HSignFactoring`:
   Sole module touching `«5_G1_NFS_Heuristics»`, bridging `HEURISTIC_H_sign_nontrivial_congruence`
   (`congruence`, `≥ 1/2` splitting density, and factor extraction) to `congruence_of_squares_factor`.

## Clean Separation of `#print axioms`
- **`g1_unconditional_nfs_and_mnfs_relations`** uses **ZERO** `HEURISTIC_*` axioms (depends only
  on `AXIOM_*` declarations from `«4_G1_NFS_Axioms»`).
- **`g1_full_factoring_under_H_sign`** explicitly combines `g1_unconditional_nfs_and_mnfs_relations`
  with `HEURISTIC_H_sign_nontrivial_congruence`, isolating `H_sign` as the sole unproven heuristic.
-/

namespace Classiquant.G1NFS

open Classiquant.G1NFS.Axioms
open Classiquant.G1NFS.ExponentConstants
open Classiquant.G1NFS.MixedRadixSmoothAP
open Classiquant.G1NFS.AlgebraicSquareness

/-- **Theorem 1 (`G1`-Unconditional NFS/MNFS Relation Collection & Algebraic Squareness —
Branches `35` & `36`).**

Uses **ZERO** `HEURISTIC_*` axioms:
1. Exact exponent constants (`cTheta (1/2)`, `cTheta 1`, `cMNFS`) and strict inequalities.
2. Mixed-radix modulus-collapse injectivity & homogenization + `G1` smooth-AP and short-interval
   bounds + Hildebrand–Tenenbaum coprime smoothness bounds.
3. `G1` + Stark (1974) + Lagarias–Odlyzko (1977) + Dirichlet–Minkowski algebraic squareness
   (zero non-abelian Hecke/Dedekind ERH). -/
theorem g1_unconditional_nfs_and_mnfs_relations
    (δ₀ : ℝ) (hδ₀_pos : 0 < δ₀) (hδ₀_lt : δ₀ < (1 : ℝ) / 8) :
    (cTheta ((1 : ℝ) / 2) ^ 3 = 64 / 3 ∧
      cTheta 1 ^ 3 = 64 / 9 ∧
      cMNFS ^ 3 = (92 + 26 * Real.sqrt 13) / 27 ∧
      cMNFS < cTheta 1 ∧
      cTheta 1 < cTheta ((1 : ℝ) / 2) ∧
      54 * cTheta 1 < N2_exponent ∧
      55 * cMNFS < N2_exponent) ∧
    ((∀ (k a b : ℕ), 0 < a → Nat.Coprime a b →
        ∀ (u v : Fin (k + 1) → ℕ),
          (∀ i : Fin (k + 1), (i : ℕ) < k → u i < a) →
          (∀ i : Fin (k + 1), (i : ℕ) < k → v i < a) →
          mixedRadixPhi k a b u = mixedRadixPhi k a b v → u = v) ∧
      (∀ (k : ℕ) (a b m : ℤ) (u : Fin (k + 1) → ℤ),
        (a - b * m) * (∑ i : Fin (k + 1), u i * a ^ (i : ℕ) * b ^ (k + 1 - (i : ℕ))) =
          ((a - b * m) * b) * (∑ i : Fin (k + 1), u i * a ^ (i : ℕ) * b ^ (k - (i : ℕ)))) ∧
      (∃ (C : ℝ) (X₀ : ℕ), 0 < C ∧
        ∀ (X B q r : ℕ),
          X₀ ≤ X →
          Real.exp ((Real.log (X : ℝ)) ^ ((1 : ℝ) / 4)) ≤ (B : ℝ) →
          B ≤ X →
          1 ≤ q →
          (q : ℝ) ≤ (X : ℝ) ^ ((1 : ℝ) / 2 - 3 * δ₀) →
          Nat.Coprime r q →
          (smoothCountCoprime (X / 2) B q : ℝ) / (2 * (Nat.totient q : ℝ)) -
              C * (X : ℝ) ^ ((1 : ℝ) / 2 + δ₀) * (q : ℝ) ^ δ₀ ≤
            (smoothCountAP X B q r : ℝ) ∧
          (smoothCountAP X B q r : ℝ) ≤
            2 * (smoothCountCoprime (2 * X) B q : ℝ) / (Nat.totient q : ℝ) +
              C * (X : ℝ) ^ ((1 : ℝ) / 2 + δ₀) * (q : ℝ) ^ δ₀) ∧
      (∃ (C : ℝ) (X₀ : ℕ), 0 < C ∧
        ∀ (X₁ X₂ B q r : ℕ),
          X₀ ≤ X₁ →
          X₁ < X₂ →
          Real.exp ((Real.log (X₂ : ℝ)) ^ ((1 : ℝ) / 4)) ≤ (B : ℝ) →
          B ≤ X₂ →
          (X₂ : ℝ) / (B : ℝ) ^ ((1 : ℝ) / 2) ≤ (X₂ : ℝ) - (X₁ : ℝ) →
          1 ≤ q →
          (q : ℝ) ≤ (X₂ : ℝ) ^ ((1 : ℝ) / 2 - 3 * δ₀) →
          Nat.Coprime r q →
          (((X₂ : ℝ) - (X₁ : ℝ)) / (4 * (X₂ : ℝ))) *
              ((smoothCountCoprime X₂ B q : ℝ) / (Nat.totient q : ℝ)) -
            C * ((X₂ : ℝ) / ((X₂ : ℝ) - (X₁ : ℝ))) *
              (X₂ : ℝ) ^ ((1 : ℝ) / 2 + δ₀) * (q : ℝ) ^ δ₀ ≤
            (smoothCountAP X₂ B q r : ℝ) - (smoothCountAP X₁ B q r : ℝ)) ∧
      (∃ (C : ℝ) (X₀ : ℕ), 0 < C ∧
        ∀ (X B q : ℕ),
          X₀ ≤ X →
          Real.exp ((Real.log (X : ℝ)) ^ ((1 : ℝ) / 4)) ≤ (B : ℝ) →
          B ≤ X →
          1 ≤ q →
          (numDistinctPrimeFactors q : ℝ) ≤ Real.log (X : ℝ) →
          let u : ℝ := Real.log (X : ℝ) / Real.log (B : ℝ)
          ((Nat.totient q : ℝ) / (q : ℝ)) * Real.exp (-C * u ^ ((1 : ℝ) / 2)) *
              (smoothCount X B : ℝ) ≤
            (smoothCountCoprime X B q : ℝ) ∧
          (smoothCountCoprime X B q : ℝ) ≤
            2 * ((Nat.totient q : ℝ) / (q : ℝ)) * (smoothCount X B : ℝ))) ∧
    (∃ (C₀ C₂ : ℝ), 0 < C₀ ∧ 0 < C₂ ∧
      ∀ (spec : NumberFieldCharSpec) (X_char : ℝ),
        4 ≤ X_char →
        C₂ * max ((spec.deg.factorial : ℝ) * spec.logDisc)
                 ((spec.deg : ℝ) * spec.logDisc ^ 2) ≤ Real.log X_char →
        (AXIOM_squareClassDim spec : ℝ) ≤ C₀ * ((spec.deg : ℝ) + spec.logDisc) ∧
        X_char / (4 * Real.log X_char) ≤ AXIOM_deg1PrimeIdealCount spec X_char ∧
        (1 : ℝ) / 3 ≤ AXIOM_minInertPrimeFraction spec X_char ∧
        AXIOM_minInertPrimeFraction spec X_char ≤ 1 ∧
        (2 : ℝ) ^ (AXIOM_squareClassDim spec) *
          ((2 : ℝ) / 3) ^ (2 * AXIOM_squareClassDim spec + 20) < (1 : ℝ) / 1000) := by
  refine ⟨?_, ?_, ?_⟩
  · exact ⟨cTheta_half_cube, cTheta_one_cube, cMNFS_cube, cMNFS_lt_cTheta_one,
      cTheta_one_lt_cTheta_half, gnfs_crushes_N2, mnfs_crushes_N2⟩
  · obtain ⟨h_ap, h_short, h_ht⟩ := g1_smooth_ap_and_short_interval δ₀ hδ₀_pos hδ₀_lt
    exact ⟨fun _ _ _ ha hcop _ _ hu hv heq => mixedRadixPhi_injective ha hcop hu hv heq,
      mixedRadix_homogenization, h_ap, h_short, h_ht⟩
  · exact g1_stark_algebraic_squareness

/-- **Theorem 2 (`G1`-NFS/MNFS Full Factoring Under Isolated `H_sign` — Branch `36`, Thm 2.2).**

Combines `g1_unconditional_nfs_and_mnfs_relations` with `HEURISTIC_H_sign_nontrivial_congruence`
(congruence across all `2^k` kernel vectors, `≥ 1/2` splitting density, and factor extraction). -/
theorem g1_full_factoring_under_H_sign
    (δ₀ : ℝ) (hδ₀_pos : 0 < δ₀) (hδ₀_lt : δ₀ < (1 : ℝ) / 8)
    (N k : ℕ)
    (hN : Classiquant.G1NFS.Heuristics.OddCompositeFactoringTarget N)
    (hk : 1 ≤ k) :
    let w := Classiquant.G1NFS.Heuristics.HEURISTIC_H_sign_nontrivial_congruence N k hN hk
    (cTheta ((1 : ℝ) / 2) ^ 3 = 64 / 3 ∧
      cTheta 1 ^ 3 = 64 / 9 ∧
      cMNFS ^ 3 = (92 + 26 * Real.sqrt 13) / 27 ∧
      cMNFS < cTheta 1 ∧
      54 * cTheta 1 < N2_exponent ∧
      55 * cMNFS < N2_exponent) ∧
    (∀ v : Fin k → ZMod 2, (w.X v) ^ 2 = (w.Y v) ^ 2) ∧
    2 ^ k ≤
      2 * ((Finset.univ : Finset (Fin k → ZMod 2)).filter
        (fun v =>
          Classiquant.G1NFS.Heuristics.IsNontrivialSquareCongruence N (w.X v) (w.Y v))).card ∧
    (∃ d : ℕ, 1 < d ∧ d < N ∧ d ∣ N) := by
  dsimp only
  have huncond := g1_unconditional_nfs_and_mnfs_relations δ₀ hδ₀_pos hδ₀_lt
  obtain ⟨h1, h2, h3, h4, _, h6, h7⟩ := huncond.1
  have hker := Classiquant.G1NFS.HSignFactoring.h_sign_kernel_congruence_and_density N k hN hk
  exact ⟨⟨h1, h2, h3, h4, h6, h7⟩, hker.1, hker.2.1,
    Classiquant.G1NFS.HSignFactoring.h_sign_yields_nontrivial_factor N k hN hk⟩

end Classiquant.G1NFS
