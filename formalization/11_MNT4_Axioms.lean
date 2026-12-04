import Mathlib.Data.Nat.Prime.Basic
import Mathlib.Analysis.Real.Sqrt
import Mathlib.Analysis.SpecialFunctions.Trigonometric.Basic

/-!
# ClassiQuant Folder `11` — Verified Literature Axioms for `MNT4-753` / `MNT6-753` (`11_MNT4_Axioms`)

**Folder `11` Discipline (`*_Axioms` layer — see `formalization/ROADMAP.md`):**
- Zero proofs (`theorem`, `lemma`, `example`, or `by` blocks).
- Zero `HEURISTIC_*` declarations (all unproven smoothness, SGE, and hardware-cost heuristics are
  strictly segregated into `12_MNT4_Heuristics.lean`).
- Every `axiom` in this file is prefixed `AXIOM_`, cites a published theorem, and has **100%
  utilization** in `13_MNT4_753_Collapse`.

## What Is Proved Directly in `13_MNT4_753_Collapse` vs. Axiomatized Here
- **Proved directly from Mathlib in `13_MNT4_753_Collapse`:**
  1. Prime-order `(4, 6)` 2-cycle algebraic uniqueness (`t₄ + t₆ = 2`, `p₄(x) = x² + x + 1`,
     `p₆(x) = x² + 1`, `x ≠ 0` even, modular obstructions `p₄ ≡ 1 (mod 3)`, `x⁴ ≡ x (mod p₄)`,
     odd-`u` binomial non-vanishing).
  2. Universal `exTNFS` exponent product law `X(κ, η, t) · Y(κ, η, t, λ) = (λ + 1) k (1 - 1 / t)`.
  3. De Moivre polar-orthogonal `C₄` norm identity `C_h(a, b)² + D_h(a, b)² = (a² + b²)⁴` and
     zero-multiplication 2-limb base-`|x|` Block Wiedemann wire-swap recurrences.
- **Axiomatized here (`11_MNT4_Axioms`):**
  1. **Ben-Sasson–Chiesa–Tromer–Virza (2014) / Chiesa–Chua–Weidner (2019):** Existence of the
     concrete 753-bit prime-order `(MNT4-753, MNT6-753)` 2-cycle (`AXIOM_mnt4_753_cycle_exists`).
  2. **Kim–Barbulescu (2016) / Kim–Jeong (2017) / Guillevic–Singh (2021):** Universal `(κ, η, t)`
     `exTNFS` norm-product lower bound (`AXIOM_extnfs_norm_product_lower_bound`).
  3. **Joux–Lercier (2003) / Barbulescu–Gaudry–Joux–Thomé (2015):** Cyclic `PGL₂(ℚ)` Galois
     automorphism orbit reduction (`AXIOM_galois_automorphism_orbit_reduction`).
  4. **Pollard (1978) / van Oorschot–Wiener (1999) / Gallant–Lambert–Vanstone (2000):** Parallel
     Pollard's rho complexity with curve automorphisms (`AXIOM_pollard_rho_automorphism_complexity`).
-/

namespace Classiquant.MNT4.Axioms

/-! ### 1. MNT4 / MNT6 Parameterization & Concrete 753-Bit `(4, 6)` 2-Cycle -/

/-- Miyaji–Nakabayashi–Takano (2001) `k = 4` base-field prime polynomial `p₄(x) = x² + x + 1`. -/
def mnt4_p (x : ℤ) : ℤ := x ^ 2 + x + 1

/-- Miyaji–Nakabayashi–Takano (2001) `k = 4` group-order polynomial `r₄(x) = x² + 1`. -/
def mnt4_r (x : ℤ) : ℤ := x ^ 2 + 1

/-- Miyaji–Nakabayashi–Takano (2001) `k = 4` Frobenius trace polynomial `t₄(x) = x + 1`. -/
def mnt4_t (x : ℤ) : ℤ := x + 1

/-- Miyaji–Nakabayashi–Takano (2001) `k = 6` base-field prime polynomial `p₆(x) = x² + 1`. -/
def mnt6_p (x : ℤ) : ℤ := x ^ 2 + 1

/-- Miyaji–Nakabayashi–Takano (2001) `k = 6` group-order polynomial `r₆(x) = x² + x + 1`. -/
def mnt6_r (x : ℤ) : ℤ := x ^ 2 + x + 1

/-- Miyaji–Nakabayashi–Takano (2001) `k = 6` Frobenius trace polynomial `t₆(x) = 1 - x`. -/
def mnt6_t (x : ℤ) : ℤ := 1 - x

/-- Shared CM discriminant quadratic `4 p₄(x) - t₄(x)² = 4 p₆(x) - t₆(x)² = 3 x² + 2 x + 3`. -/
def mnt46_cm_disc_quad (x : ℤ) : ℤ := 3 * x ^ 2 + 2 * x + 3

/-- Specification of a prime-order `(k₄ = 4, k₆ = 6)` elliptic-curve 2-cycle `(E₄/𝔽_{p₄}, E₆/𝔽_{p₆})`
with primes `p₄, p₆ > 30`, group orders `#E₄(𝔽_{p₄}) = p₄ + 1 - t₄ = p₆ ∣ Φ₄(p₄) = p₄² + 1` and
`#E₆(𝔽_{p₆}) = p₆ + 1 - t₆ = p₄ ∣ Φ₆(p₆) = p₆² - p₆ + 1`, and Hasse bounds `tᵢ² ≤ 4 pᵢ`
(Ben-Sasson–Chiesa–Tromer–Virza 2014, §4; Chiesa–Chua–Weidner 2019, §3). -/
structure PrimeOrderMNT46Cycle where
  p4 : ℕ
  p6 : ℕ
  t4 : ℤ
  t6 : ℤ
  hp4_prime : Nat.Prime p4
  hp6_prime : Nat.Prime p6
  hp4_gt : 30 < p4
  hp6_gt : 30 < p6
  horder4 : (p4 : ℤ) + 1 - t4 = (p6 : ℤ)
  horder6 : (p6 : ℤ) + 1 - t6 = (p4 : ℤ)
  hphi4 : (p6 : ℤ) ∣ (p4 : ℤ) ^ 2 + 1
  hphi6 : (p4 : ℤ) ∣ (p6 : ℤ) ^ 2 - (p6 : ℤ) + 1
  hhasse4 : t4 ^ 2 ≤ 4 * (p4 : ℤ)
  hhasse6 : t6 ^ 2 ≤ 4 * (p6 : ℤ)

/-- **Ben-Sasson–Chiesa–Tromer–Virza (CRYPTO 2014), §4; Bowe–Gabizon–Green / Coda (2018);
Chiesa–Chua–Weidner (2019), §3 & Appendix A**
(*Scalable Zero Knowledge via Cycles of Elliptic Curves*, CRYPTO 2014, LNCS 8617, pp. 276–294;
*On Cycles of Pairing-Friendly Elliptic Curves*, SIAM J. Appl. Algebra Geom. 3 (2019), no. 2,
pp. 175–192).

There exists a concrete 753-bit prime-order `(MNT4-753, MNT6-753)` 2-cycle with both field primes
`p₄, p₆ ∈ [2^752, 2^753)`. -/
axiom AXIOM_mnt4_753_cycle_exists :
  ∃ c : PrimeOrderMNT46Cycle,
    2 ^ 752 ≤ c.p4 ∧ c.p4 < 2 ^ 753 ∧
    2 ^ 752 ≤ c.p6 ∧ c.p6 < 2 ^ 753

/-! ### 2. TNFS / exTNFS Norm-Product Law & Galois Automorphism Orbit Reduction -/

/-- Specification of a `(κ, η, t)` tower / extended tower NFS (`exTNFS` / `SexTNFS`) split on a
pairing-friendly family of embedding degree `k = κ * η` and base-field polynomial degree
`λ = deg P(x)`. -/
structure ExTNFSSplitSpec where
  kappa : ℕ
  eta : ℕ
  t : ℕ
  lam : ℕ
  log2_x : ℝ
  s_amb : ℝ
  log2_disc : ℝ
  log2_norm_beta : ℝ
  hkappa : 1 ≤ kappa
  heta : 1 ≤ eta
  ht_ge : 2 ≤ t
  ht_le : t ≤ 3
  hlam : 1 ≤ lam
  hlog2_x : 0 < log2_x
  hs_amb : 0 < s_amb
  hdisc : 0 ≤ log2_disc
  hbeta : 0 ≤ log2_norm_beta

/-- Seed-size exponent `X(κ, η, t) := η (t - 1)` in the exTNFS norm-product law. -/
def extnfs_X_exp (spec : ExTNFSSplitSpec) : ℝ :=
  (spec.eta : ℝ) * ((spec.t : ℝ) - 1)

/-- Sieve-volume exponent `Y(κ, η, t, λ) := (λ + 1) κ / t` in the exTNFS norm-product law. -/
noncomputable def extnfs_Y_exp (spec : ExTNFSSplitSpec) : ℝ :=
  ((spec.lam : ℝ) + 1) * (spec.kappa : ℝ) / (spec.t : ℝ)

/-- Average base-2 logarithm of the norm product `|N_f(φ)| · |N_g(φ)|` over the ambient sieve
region of volume `2^{s_amb}` for an exTNFS split `spec`. -/
axiom AXIOM_extnfs_avg_log2_norm_prod : ExTNFSSplitSpec → ℝ

/-- **Kim–Barbulescu (CRYPTO 2016), §§3–4; Kim–Jeong (PKC 2017), §3; Guillevic–Singh (2021), §3**
(*Extended Tower Number Field Sieve: A New Complexity for the Medium Prime Case*, CRYPTO 2016,
LNCS 9814, Springer, 2016, pp. 543–571; *Extended Tower Number Field Sieve with Application to
Finite Fields of Arbitrary Composite Extension Degree*, PKC 2017, LNCS 10174, Springer, 2017,
pp. 388–408; *On the Alpha Value of Polynomials in the Tower Number Field Sieve Algorithm*,
Math. Comp. 90 (2021), no. 330, pp. 1919–1956).

For any quadratic pairing-friendly family (`λ = 2`, e.g., MNT4 / MNT6) and split
`spec : ExTNFSSplitSpec` (`t ∈ {2, 3}`), weighted AM–GM on the degree-`(t - 1)` sieve polynomial
`φ ∈ O_{K_h}[X]` enforces the universal norm-product lower bound
`log₂(|N_f(φ)| · |N_g(φ)|) ≥ η (t - 1) log₂|x| + (3(t - 1)/2) log₂|N_{K_h}(β)|
  + (3 κ / 2) log₂|Δ_{K_h}| + (3 κ / t) s_amb - C_box`,
for an absolute box-aspect constant `C_box ≥ 0` independent of `log₂|x|` and `s_amb`. -/
axiom AXIOM_extnfs_norm_product_lower_bound :
  ∃ C_box : ℝ, 0 ≤ C_box ∧
    ∀ (spec : ExTNFSSplitSpec),
      spec.lam = 2 →
      extnfs_X_exp spec * spec.log2_x +
        (3 * ((spec.t : ℝ) - 1) / 2) * spec.log2_norm_beta +
        (3 * (spec.kappa : ℝ) / 2) * spec.log2_disc +
        extnfs_Y_exp spec * spec.s_amb - C_box ≤
        AXIOM_extnfs_avg_log2_norm_prod spec

/-- Specification of a cyclic rational Galois automorphism group `G` of order `a_Gal ≥ 1`
acting compatibly on an NFS / exTNFS polynomial pair `(f, g)` and sieve volume `S_tot` with
unquotiented filtered factor-base dimension `N_filt`. -/
structure GaloisOrbitReductionSpec where
  a_Gal : ℕ
  S_tot : ℝ
  N_filt : ℝ
  ha_Gal : 1 ≤ a_Gal
  hS_tot : 0 < S_tot
  hN_filt : 0 < N_filt

/-- Ambient sieve volume `S_amb` covered by sieving a fundamental domain of volume `S_tot` under
the cyclic Galois automorphism group of order `a_Gal`. -/
axiom AXIOM_galois_ambient_volume : GaloisOrbitReductionSpec → ℝ

/-- Quotiented filtered factor-base dimension `N_filt_quot` after folding conjugate ideals under
the cyclic Galois automorphism group of order `a_Gal`. -/
axiom AXIOM_galois_quotient_dim : GaloisOrbitReductionSpec → ℝ

/-- **Joux–Lercier (2003), §4; Barbulescu–Gaudry–Joux–Thomé (EUROCRYPT 2015), §4;
Guillevic–Singh (2021), §4**
(*Improvements to the general number field sieve for discrete logarithms in prime fields*,
Math. Comp. 72 (2003), no. 242, pp. 953–967; *NFS-DL with rational automorphisms*, EUROCRYPT 2015).

When an NFS / exTNFS polynomial pair `(f, g)` is invariant under a cyclic subgroup
`G ≤ Aut(K_f/K_h) ∩ Aut(K_g/K_h)` of order `a_Gal ≥ 1` acting via `PGL₂(ℚ)` on sieve pairs,
restricting sieving to a fundamental domain covers ambient volume `S_amb = a_Gal * S_tot` and
quotients the filtered factor-base dimension to `N_filt_quot = N_filt / a_Gal`. -/
axiom AXIOM_galois_automorphism_orbit_reduction :
  ∀ (spec : GaloisOrbitReductionSpec),
    AXIOM_galois_ambient_volume spec = (spec.a_Gal : ℝ) * spec.S_tot ∧
    AXIOM_galois_quotient_dim spec = spec.N_filt / (spec.a_Gal : ℝ)

/-! ### 3. Parallel Pollard's Rho with Automorphisms (`j = 0`, `|Aut| = 6`) -/

/-- Expected number of elliptic-curve group operations for parallel Pollard's rho /
van Oorschot–Wiener on a prime-order-`r` curve with an efficiently computable automorphism group
of order `a_Aut`. -/
axiom AXIOM_pollard_rho_expected_ops : ℕ → ℕ → ℝ

/-- **Pollard (1978); van Oorschot–Wiener (1999), §4; Gallant–Lambert–Vanstone (2000), §3**
(*Monte Carlo methods for index computation (mod p)*, Math. Comp. 32 (1978), no. 143,
pp. 918–924; *Parallel collision search with cryptanalytic applications*, J. Cryptology 12
(1999), no. 1, pp. 1–28; *Improving the parallelized Pollard lambda search on anomalous binary
curves*, Math. Comp. 69 (2000), no. 232, pp. 1699–1705).

For an elliptic curve `E / 𝔽_p` of prime order `r ≥ 3` with an efficiently computable automorphism
group of order `a_Aut ≥ 1` (e.g., `a_Aut = 6` for `j = 0` curves `y² = x³ + b` with
`p ≡ 1 (mod 3)`, as in `Grumpkin`, `Eris`, and `Pasta`), parallel Pollard's rho solves `ECDLP`
in expected `√(π * r / (2 * a_Aut))` group operations. -/
axiom AXIOM_pollard_rho_automorphism_complexity :
  ∀ (r a_Aut : ℕ),
    Nat.Prime r →
    3 ≤ r →
    1 ≤ a_Aut →
    AXIOM_pollard_rho_expected_ops r a_Aut =
      Real.sqrt (Real.pi * (r : ℝ) / (2 * (a_Aut : ℝ)))

end Classiquant.MNT4.Axioms
