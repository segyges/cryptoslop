import «11_MNT4_Axioms»
import Mathlib.Tactic

/-!
# ClassiQuant Folder `13` — Non-Tower `C₄` Symmetry, `exTNFS` Product Law, Galois `16×` LA Cut, & Pollard-`ρ` (`NonTowerSymmetryBW`)

Algebraic and complexity-structural theorems proved directly from `«11_MNT4_Axioms»` and Mathlib
with **ZERO** `HEURISTIC_*` assumptions (`«12_MNT4_Heuristics»` is not imported):
1. Universal `exTNFS` exponent product law `X(κ, η, t) · Y(κ, η, t, λ) = (λ + 1) k (1 - 1 / t)`
   (`= 6` on `MNT4` at `t = 2`) and quadratic-family norm-product lower bound.
2. `C₄` De Moivre polar symmetry (`C_h² + D_h² = (a² + b²)⁴`) and Galois `a_Gal = 4` orbit
   reduction (`S_amb = 4 S_tot`, `N_filt_quot² = N_filt² / 16` — a `16×` quadratic `LA` cut).
3. Zero-multiplication 2-limb base-`|x|` Block Wiedemann wire-swap reductions and `c_BW = 33/16`.
4. Parallel Pollard's rho `6×` squared group-operation speedup for `j = 0` (`a_Aut = 6`) curves.
-/

namespace Classiquant.MNT4.NonTowerSymmetryBW

open Classiquant.MNT4.Axioms

/-! ### 1. Universal `exTNFS` Exponent Product Law & Norm Lower Bound -/

/-- **Universal `exTNFS` Exponent Product Law (Branch `93`, Theorem 1.2(1)):**
For every split `spec : ExTNFSSplitSpec`, the product of the seed-size exponent `X = η (t - 1)`
and the sieve-volume exponent `Y = (λ + 1) κ / t` depends ONLY on `λ`, `k = κ η`, and `t`:
`X · Y = (λ + 1) · (κ · η) · (1 - 1 / t)`. -/
theorem extnfs_XY_product_law (spec : ExTNFSSplitSpec) :
    extnfs_X_exp spec * extnfs_Y_exp spec =
      ((spec.lam : ℝ) + 1) * ((spec.kappa : ℝ) * (spec.eta : ℝ)) *
        (1 - 1 / (spec.t : ℝ)) := by
  have ht_pos : (0 : ℝ) < (spec.t : ℝ) := by
    have ht2 := spec.ht_ge
    positivity
  unfold extnfs_X_exp extnfs_Y_exp
  field_simp [ne_of_gt ht_pos]

/-- On any `MNT4` (`λ = 2`, `κ · η = 4`) split at `t = 2` (whether `(4, 1, 2)` or `(2, 2, 2)`),
`X · Y = 6`. -/
theorem extnfs_XY_product_mnt4_t2 (spec : ExTNFSSplitSpec)
    (hlam : spec.lam = 2) (hk : spec.kappa * spec.eta = 4) (ht : spec.t = 2) :
    extnfs_X_exp spec * extnfs_Y_exp spec = 6 := by
  rw [extnfs_XY_product_law, hlam, ht]
  have hk_real : (spec.kappa : ℝ) * (spec.eta : ℝ) = 4 := by exact_mod_cast hk
  rw [hk_real]
  norm_num

/-- Instantiates the Kim–Barbulescu / Kim–Jeong / Guillevic–Singh norm-product lower bound for
quadratic (`λ = 2`) pairing-friendly families (`MNT4` / `MNT6`). -/
theorem extnfs_quadratic_family_norm_lower_bound :
    ∃ C_box : ℝ, 0 ≤ C_box ∧
      ∀ (spec : ExTNFSSplitSpec),
        spec.lam = 2 →
        extnfs_X_exp spec * spec.log2_x +
          (3 * ((spec.t : ℝ) - 1) / 2) * spec.log2_norm_beta +
          (3 * (spec.kappa : ℝ) / 2) * spec.log2_disc +
          extnfs_Y_exp spec * spec.s_amb - C_box ≤
          AXIOM_extnfs_avg_log2_norm_prod spec :=
  AXIOM_extnfs_norm_product_lower_bound

/-! ### 2. `C₄` De Moivre Polar Symmetry & Galois `16×` Linear-Algebra Reduction -/

/-- Quarter-turn `C₄` rotation on `ℤ × ℤ`, corresponding to multiplication by `i` on `ℤ[i]`. -/
def polarRot (p : ℤ × ℤ) : ℤ × ℤ := (-p.2, p.1)

/-- Real part `Re((a + i b)⁴) = a⁴ - 6 a² b² + b⁴` of the fourth De Moivre power. -/
def deMoivreC (a b : ℤ) : ℤ := a ^ 4 - 6 * a ^ 2 * b ^ 2 + b ^ 4

/-- Imaginary part `Im((a + i b)⁴) = 4 (a³ b - a b³)` of the fourth De Moivre power. -/
def deMoivreD (a b : ℤ) : ℤ := 4 * (a ^ 3 * b - a * b ^ 3)

/-- The quarter-turn `polarRot` has order dividing `4`. -/
theorem polarRot_order_four (p : ℤ × ℤ) :
    polarRot (polarRot (polarRot (polarRot p))) = p := by
  rcases p with ⟨a, b⟩
  refine Prod.ext ?_ ?_ <;> dsimp [polarRot] <;> ring

/-- `polarRot` preserves the Euclidean norm squared `a² + b²` and its square `(a² + b²)²`. -/
theorem polarRot_preserves_norm (p : ℤ × ℤ) :
    (polarRot p).1 ^ 2 + (polarRot p).2 ^ 2 = p.1 ^ 2 + p.2 ^ 2 ∧
    ((polarRot p).1 ^ 2 + (polarRot p).2 ^ 2) ^ 2 = (p.1 ^ 2 + p.2 ^ 2) ^ 2 := by
  rcases p with ⟨a, b⟩
  dsimp [polarRot]
  constructor <;> ring

/-- De Moivre norm identity `C² + D² = (a² + b²)⁴` and `C₄`-invariance of `deMoivreC` and
`deMoivreD` under `polarRot`. -/
theorem deMoivre_polar_identities (a b : ℤ) :
    deMoivreC a b ^ 2 + deMoivreD a b ^ 2 = (a ^ 2 + b ^ 2) ^ 4 ∧
    deMoivreC (polarRot (a, b)).1 (polarRot (a, b)).2 = deMoivreC a b ∧
    deMoivreD (polarRot (a, b)).1 (polarRot (a, b)).2 = deMoivreD a b := by
  dsimp [deMoivreC, deMoivreD, polarRot]
  refine ⟨by ring, by ring, by ring⟩

/-- **Cyclic `a_Gal = 4` Galois Orbit & `16×` Block Wiedemann Dimension Reduction:**
Under `AXIOM_galois_automorphism_orbit_reduction`, a cyclic `C₄` (`a_Gal = 4`) automorphism action
expands ambient sieve coverage `4×` (`S_amb = 4 * S_tot`) and cuts the squared filtered matrix
dimension `N_filt_quot²` by `16×` (`= N_filt² / 16`). -/
theorem galois_aGal4_orbit_and_la_reduction
    (spec : GaloisOrbitReductionSpec) (ha4 : spec.a_Gal = 4) :
    AXIOM_galois_ambient_volume spec = 4 * spec.S_tot ∧
    AXIOM_galois_quotient_dim spec = spec.N_filt / 4 ∧
    (AXIOM_galois_quotient_dim spec) ^ 2 = spec.N_filt ^ 2 / 16 := by
  obtain ⟨hamb, hdim⟩ := AXIOM_galois_automorphism_orbit_reduction spec
  rw [ha4] at hamb hdim
  norm_num at hamb hdim
  refine ⟨hamb, hdim, ?_⟩
  rw [hdim]
  ring

/-! ### 3. 2-Limb Base-`|x|` Wire-Swap Block Wiedemann & Parallel Pollard's Rho -/

/-- Zero-multiplication 2-limb base-`|x|` Block Wiedemann wire-swap reductions modulo
`mnt4_r x = x² + 1` and `mnt6_r x = x² + x + 1`, together with multiplication by `mnt4_p x`
and `mnt6_p x`. -/
theorem bw_wire_swap_reduction (v₀ v₁ x : ℤ) :
    (v₀ + v₁ * x) * x - (-v₁ + v₀ * x) = v₁ * mnt4_r x ∧
    (v₀ + v₁ * x) * mnt4_p x - (-v₁ + v₀ * x) = (v₀ + v₁ * (x + 1)) * mnt4_r x ∧
    (v₀ + v₁ * x) * (-x) - (v₁ + (v₁ - v₀) * x) = -v₁ * mnt6_r x ∧
    (v₀ + v₁ * x) * mnt6_p x - (v₁ + (v₁ - v₀) * x) = (v₀ + v₁ * (x - 1)) * mnt6_r x := by
  dsimp [mnt4_p, mnt4_r, mnt6_p, mnt6_r]
  refine ⟨by ring, by ring, by ring, by ring⟩

/-- Asymmetric Block Wiedemann Krylov constant `c_BW = 2 + n / m = 33 / 16` at `(m, n) = (128, 8)`. -/
theorem bw_asymmetric_const_eval :
    (2 : ℝ) + (8 : ℝ) / (128 : ℝ) = (33 : ℝ) / 16 := by
  norm_num

/-- **Parallel Pollard's Rho `6×` Automorphism Speedup (`j = 0`, `a_Aut = 6`):**
For any prime group order `r ≥ 3`, curve automorphisms of order `6` (`Grumpkin`, `Eris`, `Pasta`)
reduce squared expected Pollard-`ρ` operations by an exact factor of `6`:
`6 * (AXIOM_pollard_rho_expected_ops r 6)² = (AXIOM_pollard_rho_expected_ops r 1)²`. -/
theorem pollard_rho_j0_aut6_speedup (r : ℕ) (hr_prime : Nat.Prime r) (hr3 : 3 ≤ r) :
    6 * (AXIOM_pollard_rho_expected_ops r 6) ^ 2 =
      (AXIOM_pollard_rho_expected_ops r 1) ^ 2 := by
  have h6 := AXIOM_pollard_rho_automorphism_complexity r 6 hr_prime hr3 (by decide)
  have h1 := AXIOM_pollard_rho_automorphism_complexity r 1 hr_prime hr3 (by decide)
  rw [h6, h1]
  have hpi_nn : 0 ≤ Real.pi := Real.pi_pos.le
  have hr_nn : (0 : ℝ) ≤ (r : ℝ) := by positivity
  rw [Real.sq_sqrt (by positivity), Real.sq_sqrt (by positivity)]
  norm_num
  ring

end Classiquant.MNT4.NonTowerSymmetryBW
