import «4_G1_NFS_Axioms»
import Mathlib.Analysis.SpecialFunctions.Log.Basic
import Mathlib.Tactic

/-!
# `G1` + Stark + Lagarias–Odlyzko Algebraic Squareness (`4_G1_NFS_Relations.AlgebraicSquareness`)

Unconditional (under `G1` = Dirichlet GRH, with zero heuristics and zero non-abelian ERH)
certification of algebraic squareness in the Number Field Sieve via quadratic characters on
degree-1 prime ideals of `K*`.

## Main Results
1. `squareness_character_failure_bound`:
   Union bound `2^{D₂} * (2/3)^{2 D₂ + 20} < 1/1000` showing that `k = 2 D₂ + 20` independent
   quadratic character checks (each failing to detect a non-square with probability at most `2/3`)
   certify algebraic squareness across all `2^{D₂} - 1` non-square classes in `E_even / (K^{*×})²`
   with total failure probability `< 1/1000`.
2. `g1_stark_algebraic_squareness`:
   Combines Dirichlet–Minkowski (`AXIOM_dirichlet_minkowski_square_class_dim`),
   Stark (1974) + `G1` + Lagarias–Odlyzko (1977) (`AXIOM_g1_stark_lagarias_odlyzko_inert_density`),
   and `squareness_character_failure_bound`.
-/

namespace Classiquant.G1NFS.AlgebraicSquareness

/-- Union bound for `k = 2 * D₂ + 20` independent quadratic-character checks over the
`2^{D₂}` square-class cosets in `E_even / (K^{*×})²`:
`2^{D₂} * (2/3)^{2 D₂ + 20} = (8/9)^{D₂} * (2/3)^{20} < 1/1000`. -/
theorem squareness_character_failure_bound (D₂ : ℕ) :
    (2 : ℝ) ^ D₂ * ((2 : ℝ) / 3) ^ (2 * D₂ + 20) < (1 : ℝ) / 1000 := by
  have hbase : (2 : ℝ) * ((2 : ℝ) / 3) ^ 2 = (8 : ℝ) / 9 := by norm_num
  have hrew :
      (2 : ℝ) ^ D₂ * ((2 : ℝ) / 3) ^ (2 * D₂ + 20) =
        ((8 : ℝ) / 9) ^ D₂ * ((2 : ℝ) / 3) ^ 20 := by
    rw [pow_add, pow_mul, ← mul_assoc, ← mul_pow, hbase]
  have h1 : ((8 : ℝ) / 9) ^ D₂ ≤ 1 := pow_le_one₀ (by norm_num) (by norm_num)
  have h2 : ((2 : ℝ) / 3) ^ 20 < (1 : ℝ) / 1000 := by norm_num
  have h3 : (0 : ℝ) ≤ ((2 : ℝ) / 3) ^ 20 := by positivity
  rw [hrew]
  calc
    ((8 : ℝ) / 9) ^ D₂ * ((2 : ℝ) / 3) ^ 20
        ≤ 1 * ((2 : ℝ) / 3) ^ 20 := mul_le_mul_of_nonneg_right h1 h3
    _ = ((2 : ℝ) / 3) ^ 20 := one_mul _
    _ < (1 : ℝ) / 1000 := h2

/-- Under `G1` (Dirichlet GRH), Stark (1974), Lagarias–Odlyzko (1977), and Dirichlet–Minkowski,
there exist absolute constants `C₀, C₂ > 0` such that for every number field `K*` specified by
`spec` and every character-search cutoff `X_char ≥ 4` with
`ln X_char ≥ C₂ * max(d₀! * ln |Δ_{K*}|, d₀ * (ln |Δ_{K*}|)²)`:
1. `D₂ ≤ C₀ * (d₀ + ln |Δ_{K*}|)`,
2. the degree-1 prime ideal count in `[X_char / 2, X_char]` is at least `X_char / (4 ln X_char)`,
3. the minimum inert-prime fraction lies in `[1/3, 1]`, and
4. `2 D₂ + 20` independent quadratic-character checks certify algebraic squareness with total
   failure probability `< 1/1000`. -/
theorem g1_stark_algebraic_squareness :
    ∃ (C₀ C₂ : ℝ), 0 < C₀ ∧ 0 < C₂ ∧
      ∀ (spec : Classiquant.G1NFS.Axioms.NumberFieldCharSpec) (X_char : ℝ),
        4 ≤ X_char →
        C₂ * max ((spec.deg.factorial : ℝ) * spec.logDisc)
                 ((spec.deg : ℝ) * spec.logDisc ^ 2) ≤ Real.log X_char →
        (Classiquant.G1NFS.Axioms.AXIOM_squareClassDim spec : ℝ) ≤
          C₀ * ((spec.deg : ℝ) + spec.logDisc) ∧
        X_char / (4 * Real.log X_char) ≤
          Classiquant.G1NFS.Axioms.AXIOM_deg1PrimeIdealCount spec X_char ∧
        (1 : ℝ) / 3 ≤ Classiquant.G1NFS.Axioms.AXIOM_minInertPrimeFraction spec X_char ∧
        Classiquant.G1NFS.Axioms.AXIOM_minInertPrimeFraction spec X_char ≤ 1 ∧
        (2 : ℝ) ^ (Classiquant.G1NFS.Axioms.AXIOM_squareClassDim spec) *
          ((2 : ℝ) / 3) ^ (2 * Classiquant.G1NFS.Axioms.AXIOM_squareClassDim spec + 20) <
            (1 : ℝ) / 1000 := by
  obtain ⟨C₀, hC₀, hdim⟩ := Classiquant.G1NFS.Axioms.AXIOM_dirichlet_minkowski_square_class_dim
  obtain ⟨C₂, hC₂, hinert⟩ := Classiquant.G1NFS.Axioms.AXIOM_g1_stark_lagarias_odlyzko_inert_density
  refine ⟨C₀, C₂, hC₀, hC₂, fun spec X_char hX hlog => ?_⟩
  obtain ⟨hcount, hlow, hhigh⟩ := hinert spec X_char hX hlog
  exact ⟨hdim spec, hcount, hlow, hhigh,
    squareness_character_failure_bound (Classiquant.G1NFS.Axioms.AXIOM_squareClassDim spec)⟩

end Classiquant.G1NFS.AlgebraicSquareness
