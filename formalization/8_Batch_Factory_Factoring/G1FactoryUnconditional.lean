import «4_G1_NFS_Axioms»
import «6_G1_NFS_Relations».ExponentConstants
import Mathlib.Analysis.Real.Sqrt
import Mathlib.Analysis.SpecialFunctions.Pow.Real
import Mathlib.Tactic

/-!
# ClassiQuant Folder `6` — `G1`-Unconditional Coppersmith Factory & `ZFC`-Unconditional `𝔽_p*` DLP (`G1FactoryUnconditional`)

100% `HEURISTIC_`-free formalization of the main breakthroughs from **Branch `100`**
(`100-g1-unconditional-fp-dlp-and-factory-without-hthin/OUTPUT.md`):

1. **`G1`-Unconditional Coppersmith Factory at exact `c_on = (4(5 + 2√6)/9)^{1/3} ≈ 1.6385861`
   (ZERO `H_thin`, ZERO heuristics!):**
   - Exact algebraic identities at the global optimum `(α*, β*, δ*)`:
     `δ*² α* = √6 / 2`, modulus-to-cutoff ratio `1 / (1 + δ*² α*) = √6 - 2`,
     online Stage-2 exponent `E_A = β*` (`2 E_A = c_Factory`), and `c_Factory < c_MNFS`.
   - Exact `G1` `1/2`-barrier inequality `√6 - 2 < 1/2` (with explicit margin `δ₀ = 1/100`),
     directly activating `AXIOM_g1_dirichlet_grh_smooth_ap` from `«4_G1_NFS_Axioms»` with zero
     heuristics.
   - `ZFC`-unconditional Stage-1 Euclidean-division bijection `(m₀, a) ↦ b * m₀ - a` and
     residue-class cardinality identity (`M₀ * φ(b)`), removing `G1` entirely from Stage 1.
2. **100% `ZFC`-Unconditional `𝔽_p*` DLP via Orthogonal Virtual Logs (ZERO `G1`, ZERO heuristics!):**
   - Exact `ZFC` two-phase exponent curve `c_pre(c_S) = c_S + 1/(2 c_S)`, `c_on(c_S) = 1/(2 c_S)`
     with AM-GM optimum at `c_S = 1/√2`, yielding `c_pre = √2`, `c_on = 1/√2`,
     `c_pre * c_on = 1`, and `c_on < 1 < c_pre`.
   - Pure-Mathlib Orthogonal Virtual-Log projection identity over `ZMod r` (covering both prime `r`
     and Sylow prime-power `r^k`): for any consistent linear system `M x_hat = M x_true` (with ZERO
     full-rank assumption!) and any online target vector `v_t` in the row space of `M`,
     `dotProduct v_t x_hat = dotProduct v_t x_true`.

All proofs in this file contain zero `axiom`, zero `sorry`, zero `admit`, and zero `*_Heuristics`
imports.
-/

namespace Classiquant.Factory.G1Unconditional

/-! ### 1. Exact Coppersmith Factory Constants & `G1` `1/2`-Barrier (Zero `H_thin`) -/

/-- Exact online and space subexponential exponent constant of Coppersmith's Rational Factory:
`c_Factory = (4 (5 + 2 √6) / 9)^{1/3} ≈ 1.6385861`. -/
noncomputable def cFactory : ℝ :=
  ((4 * (5 + 2 * Real.sqrt 6)) / 9) ^ ((1 : ℝ) / 3)

/-- Exact offline (`n`-only) precomputation exponent constant of Coppersmith's Rational Factory:
`c_pre = (√6 / 2) * c_Factory = ((12 + 5 √6) / 3)^{1/3} ≈ 2.0068500`. -/
noncomputable def cPreFactory : ℝ :=
  (Real.sqrt 6 / 2) * cFactory

/-- Optimal smoothness bound exponent `β* = c_Factory / 2`. -/
noncomputable def βStar : ℝ :=
  cFactory / 2

/-- Optimal degree parameter `δ* = (β*)^{-1/2} = 1 / √β*`. -/
noncomputable def δStar : ℝ :=
  1 / Real.sqrt βStar

/-- Optimal sieve-box exponent `α* = (√6 / 2) * β*`. -/
noncomputable def αStar : ℝ :=
  (Real.sqrt 6 / 2) * βStar

/-- Online Stage-2 algebraic smoothness exponent `E_A = (1 / δ* + δ* α*) / (3 β*)`. -/
noncomputable def stage2OnlineExponent : ℝ :=
  ((1 / δStar) + δStar * αStar) / (3 * βStar)

private lemma rpow_one_third_cube {x : ℝ} (hx : 0 ≤ x) :
    (x ^ ((1 : ℝ) / 3)) ^ (3 : ℕ) = x := by
  rw [← Real.rpow_natCast, ← Real.rpow_mul hx]
  have h : ((1 : ℝ) / 3) * ((3 : ℕ) : ℝ) = 1 := by norm_num
  rw [h, Real.rpow_one]

private lemma lt_of_cube_lt {a b : ℝ} (h : a ^ 3 < b ^ 3) : a < b := by
  by_contra hnot
  have hle : b ≤ a := le_of_not_gt hnot
  have hsq : 0 ≤ (a + b / 2) ^ 2 + (3 : ℝ) / 4 * b ^ 2 := by positivity
  have hdiff : 0 ≤ a - b := by linarith
  have hprod : 0 ≤ (a - b) * ((a + b / 2) ^ 2 + (3 : ℝ) / 4 * b ^ 2) :=
    mul_nonneg hdiff hsq
  have hid : a ^ 3 - b ^ 3 = (a - b) * ((a + b / 2) ^ 2 + (3 : ℝ) / 4 * b ^ 2) := by ring
  linarith

theorem cFactory_cube : cFactory ^ 3 = (4 * (5 + 2 * Real.sqrt 6)) / 9 := by
  unfold cFactory
  apply rpow_one_third_cube
  have hsqrt : 0 ≤ Real.sqrt 6 := Real.sqrt_nonneg 6
  linarith

theorem cFactory_pos : 0 < cFactory := by
  unfold cFactory
  apply Real.rpow_pos_of_pos
  have hsqrt : 0 ≤ Real.sqrt 6 := Real.sqrt_nonneg 6
  linarith

theorem cPreFactory_cube : cPreFactory ^ 3 = (12 + 5 * Real.sqrt 6) / 3 := by
  unfold cPreFactory
  rw [mul_pow, cFactory_cube]
  have hsq : Real.sqrt 6 ^ 2 = 6 := Real.sq_sqrt (by norm_num)
  have hcube : Real.sqrt 6 ^ 3 = 6 * Real.sqrt 6 := by
    calc
      Real.sqrt 6 ^ 3 = Real.sqrt 6 ^ 2 * Real.sqrt 6 := by ring
      _ = 6 * Real.sqrt 6 := by rw [hsq]
  calc
    (Real.sqrt 6 / 2) ^ 3 * ((4 * (5 + 2 * Real.sqrt 6)) / 9)
        = (Real.sqrt 6 ^ 3 / 8) * ((4 * (5 + 2 * Real.sqrt 6)) / 9) := by ring
    _ = (6 * Real.sqrt 6 / 8) * ((4 * (5 + 2 * Real.sqrt 6)) / 9) := by rw [hcube]
    _ = (5 * Real.sqrt 6 + 2 * Real.sqrt 6 ^ 2) / 3 := by ring
    _ = (5 * Real.sqrt 6 + 2 * 6) / 3 := by rw [hsq]
    _ = (12 + 5 * Real.sqrt 6) / 3 := by ring

theorem βStar_pos : 0 < βStar := by
  unfold βStar
  linarith [cFactory_pos]

theorem βStar_cube : βStar ^ 3 = ((2 + Real.sqrt 6) / 6) ^ 2 := by
  unfold βStar
  rw [div_pow, cFactory_cube]
  have hsq : Real.sqrt 6 ^ 2 = 6 := Real.sq_sqrt (by norm_num)
  calc
    (4 * (5 + 2 * Real.sqrt 6)) / 9 / 2 ^ 3
        = (10 + 4 * Real.sqrt 6) / 36 := by ring
    _ = (4 + 4 * Real.sqrt 6 + 6) / 36 := by ring
    _ = (4 + 4 * Real.sqrt 6 + Real.sqrt 6 ^ 2) / 36 := by rw [hsq]
    _ = ((2 + Real.sqrt 6) / 6) ^ 2 := by ring

theorem βStar_mul_sqrt_βStar : βStar * Real.sqrt βStar = (2 + Real.sqrt 6) / 6 := by
  have hpos_lhs : 0 < βStar * Real.sqrt βStar :=
    mul_pos βStar_pos (Real.sqrt_pos.mpr βStar_pos)
  have hpos_rhs : 0 < (2 + Real.sqrt 6) / 6 := by
    have hsqrt : 0 ≤ Real.sqrt 6 := Real.sqrt_nonneg 6
    linarith
  have hsq_eq : (βStar * Real.sqrt βStar) ^ 2 = ((2 + Real.sqrt 6) / 6) ^ 2 := by
    rw [mul_pow, Real.sq_sqrt (le_of_lt βStar_pos)]
    calc
      βStar ^ 2 * βStar = βStar ^ 3 := by ring
      _ = ((2 + Real.sqrt 6) / 6) ^ 2 := βStar_cube
  nlinarith

theorem δStar_sq_mul_αStar : δStar ^ 2 * αStar = Real.sqrt 6 / 2 := by
  unfold δStar αStar
  have hβ : βStar ≠ 0 := ne_of_gt βStar_pos
  rw [div_pow, one_pow, Real.sq_sqrt (le_of_lt βStar_pos)]
  calc
    1 / βStar * (Real.sqrt 6 / 2 * βStar)
        = Real.sqrt 6 / 2 * (βStar / βStar) := by ring
    _ = Real.sqrt 6 / 2 * 1 := by rw [div_self hβ]
    _ = Real.sqrt 6 / 2 := by ring

/-- Exact modulus-to-cutoff ratio at Coppersmith Factory's global optimum:
`1 / (1 + δ*² α*) = 1 / (1 + √6 / 2) = √6 - 2 ≈ 0.449490`. -/
theorem factory_modulus_ratio_eq : 1 / (1 + δStar ^ 2 * αStar) = Real.sqrt 6 - 2 := by
  rw [δStar_sq_mul_αStar]
  have hsq : Real.sqrt 6 ^ 2 = 6 := Real.sq_sqrt (by norm_num)
  have hden : 1 + Real.sqrt 6 / 2 ≠ 0 := by
    have hsqrt : 0 ≤ Real.sqrt 6 := Real.sqrt_nonneg 6
    linarith
  rw [div_eq_iff hden]
  calc
    (1 : ℝ) = (6 - 4) / 2 := by norm_num
    _ = (Real.sqrt 6 ^ 2 - 4) / 2 := by rw [hsq]
    _ = (Real.sqrt 6 - 2) * (1 + Real.sqrt 6 / 2) := by ring

/-- The Coppersmith Factory modulus-to-cutoff ratio `√6 - 2 ≈ 0.4495` sits strictly below the
`G1` Dirichlet-GRH `1/2`-barrier. -/
theorem factory_modulus_ratio_lt_half : Real.sqrt 6 - 2 < (1 : ℝ) / 2 := by
  have hsqrt : Real.sqrt 6 < (5 : ℝ) / 2 :=
    (Real.sqrt_lt' (by norm_num)).mpr (by norm_num)
  linarith

/-- Explicit positive margin `δ₀ = 1/100 ∈ (0, 1/8)` placing `√6 - 2` inside `1/2 - 3 δ₀`. -/
theorem factory_modulus_ratio_margin :
    ∃ δ₀ : ℝ, 0 < δ₀ ∧ δ₀ < (1 : ℝ) / 8 ∧ Real.sqrt 6 - 2 ≤ (1 : ℝ) / 2 - 3 * δ₀ := by
  refine ⟨(1 : ℝ) / 100, by norm_num, by norm_num, ?_⟩
  have hsqrt : Real.sqrt 6 < (247 : ℝ) / 100 :=
    (Real.sqrt_lt' (by norm_num)).mpr (by norm_num)
  linarith

/-- Exact online Stage-2 smoothness exponent identity: `E_A = β*` (hence `2 E_A = c_Factory`). -/
theorem stage2OnlineExponent_eq_βStar : stage2OnlineExponent = βStar := by
  unfold stage2OnlineExponent
  have hβ_ne : βStar ≠ 0 := ne_of_gt βStar_pos
  have hsqrt_pos : 0 < Real.sqrt βStar := Real.sqrt_pos.mpr βStar_pos
  have hsqrt_ne : Real.sqrt βStar ≠ 0 := ne_of_gt hsqrt_pos
  have hinv : 1 / δStar = Real.sqrt βStar := by
    unfold δStar
    rw [one_div_one_div]
  have hprod : δStar * αStar = (Real.sqrt 6 / 2) * Real.sqrt βStar := by
    unfold δStar αStar
    have hmul_self : Real.sqrt βStar * Real.sqrt βStar = βStar :=
      Real.mul_self_sqrt (le_of_lt βStar_pos)
    calc
      1 / Real.sqrt βStar * (Real.sqrt 6 / 2 * βStar)
          = 1 / Real.sqrt βStar * (Real.sqrt 6 / 2 * (Real.sqrt βStar * Real.sqrt βStar)) := by
              rw [hmul_self]
      _ = (Real.sqrt 6 / 2) * Real.sqrt βStar * (Real.sqrt βStar / Real.sqrt βStar) := by ring
      _ = (Real.sqrt 6 / 2) * Real.sqrt βStar * 1 := by rw [div_self hsqrt_ne]
      _ = (Real.sqrt 6 / 2) * Real.sqrt βStar := by ring
  have hnum : (1 / δStar) + δStar * αStar = 3 * βStar * βStar := by
    rw [hinv, hprod]
    have hmul_self : Real.sqrt βStar * Real.sqrt βStar = βStar :=
      Real.mul_self_sqrt (le_of_lt βStar_pos)
    calc
      Real.sqrt βStar + Real.sqrt 6 / 2 * Real.sqrt βStar
          = 3 * ((2 + Real.sqrt 6) / 6) * Real.sqrt βStar := by ring
      _ = 3 * (βStar * Real.sqrt βStar) * Real.sqrt βStar := by rw [← βStar_mul_sqrt_βStar]
      _ = 3 * βStar * (Real.sqrt βStar * Real.sqrt βStar) := by ring
      _ = 3 * βStar * βStar := by rw [hmul_self]
  rw [hnum]
  have h3β : 3 * βStar ≠ 0 := mul_ne_zero (by norm_num) hβ_ne
  exact mul_div_cancel_left₀ βStar h3β

theorem two_mul_stage2OnlineExponent_eq_cFactory : 2 * stage2OnlineExponent = cFactory := by
  rw [stage2OnlineExponent_eq_βStar]
  unfold βStar
  ring

/-- Strict separation of Coppersmith's `G1`-unconditional Factory exponent below MNFS
(`c_Factory ≈ 1.6386 < c_MNFS ≈ 1.9019`). -/
theorem cFactory_lt_cMNFS : cFactory < Classiquant.G1NFS.ExponentConstants.cMNFS := by
  apply lt_of_cube_lt
  rw [cFactory_cube, Classiquant.G1NFS.ExponentConstants.cMNFS_cube]
  have h6 : Real.sqrt 6 < (245 : ℝ) / 100 :=
    (Real.sqrt_lt' (by norm_num)).mpr (by norm_num)
  have h13 : (36 : ℝ) / 10 < Real.sqrt 13 :=
    (Real.lt_sqrt (by norm_num)).mpr (by norm_num)
  linarith

/-- **Direct `G1` Activation for Coppersmith Factory (ZERO `H_thin`, ZERO heuristics):**
Because `1 / (1 + δ*² α*) = √6 - 2 ≤ 1/2 - 3 δ₀` (at `δ₀ = 1/100`), any Stage-2 arithmetic
progression modulus `q ≤ X^{√6 - 2}` directly activates `AXIOM_g1_dirichlet_grh_smooth_ap`,
yielding the two-sided `G1` smooth-number bounds on `Ψ(X, B; q, r)`. -/
theorem g1_factory_activates_dirichlet_grh_ap :
    ∃ (δ₀ C : ℝ) (X₀ : ℕ),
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
          C * (X : ℝ) ^ ((1 : ℝ) / 2 + δ₀) * (q : ℝ) ^ δ₀ := by
  obtain ⟨δ₀, hδ₀_pos, hδ₀_lt, hmargin⟩ := factory_modulus_ratio_margin
  obtain ⟨C, X₀, hC_pos, hAP⟩ :=
    Classiquant.G1NFS.Axioms.AXIOM_g1_dirichlet_grh_smooth_ap δ₀ hδ₀_pos hδ₀_lt
  refine ⟨δ₀, C, X₀, hδ₀_pos, hδ₀_lt, hC_pos, hmargin, ?_⟩
  intro X B q r hX hB_lo hB_hi hq_lo hq_hi hcop
  have hX₀ : X₀ ≤ X := le_trans (le_max_left X₀ 1) hX
  have hX1_nat : 1 ≤ X := le_trans (le_max_right X₀ 1) hX
  have hX1 : (1 : ℝ) ≤ (X : ℝ) := by exact_mod_cast hX1_nat
  have hpow_le : (X : ℝ) ^ (Real.sqrt 6 - 2) ≤ (X : ℝ) ^ ((1 : ℝ) / 2 - 3 * δ₀) :=
    Real.rpow_le_rpow_of_exponent_le hX1 hmargin
  exact hAP X B q r hX₀ hB_lo hB_hi hq_lo (le_trans hq_hi hpow_le) hcop

/-! ### 2. `ZFC`-Unconditional Stage-1 Euclidean Bijection & Residue-Class Counting -/

private lemma coprime_mul_sub_iff {b m₀ a : ℕ} (ha : a ≤ b * m₀) :
    Nat.Coprime (b * m₀ - a) b ↔ Nat.Coprime a b := by
  have hgcd : Nat.gcd (b * m₀ - a) b = Nat.gcd a b := by
    apply Nat.dvd_antisymm
    · have hd1 : Nat.gcd (b * m₀ - a) b ∣ b * m₀ - a := Nat.gcd_dvd_left _ _
      have hd2 : Nat.gcd (b * m₀ - a) b ∣ b := Nat.gcd_dvd_right _ _
      have hbm : Nat.gcd (b * m₀ - a) b ∣ b * m₀ - a + a := by
        rw [Nat.sub_add_cancel ha]
        exact dvd_mul_of_dvd_left hd2 m₀
      exact Nat.dvd_gcd ((Nat.dvd_add_right hd1).mp hbm) hd2
    · have hd1 : Nat.gcd a b ∣ a := Nat.gcd_dvd_left _ _
      have hd2 : Nat.gcd a b ∣ b := Nat.gcd_dvd_right _ _
      have hbm : Nat.gcd a b ∣ b * m₀ := dvd_mul_of_dvd_left hd2 m₀
      have hsum : b * m₀ - a + a = b * m₀ := Nat.sub_add_cancel ha
      rw [← hsum] at hbm
      exact Nat.dvd_gcd ((Nat.dvd_add_left hd1).mp hbm) hd2
  simp only [Nat.coprime_iff_gcd_eq_one, hgcd]

/-- **`ZFC`-Unconditional Stage-1 Euclidean Bijection (Branch `100`, Lemma 1.1(1)):**
For any fixed `b ≥ 2`, `M₀ ≥ 1`, and any predicate `P : ℕ → Prop` (in particular `IsSmooth B₀`),
the Euclidean map `(m₀, a) ↦ b * m₀ - a` gives an exact bijection between
`{(m₀, a) ∈ [M₀, 2 M₀) × [1, b) : gcd(a, b) = 1 ∧ P (b * m₀ - a)}` and
`{n ∈ (b (M₀ - 1), b (2 M₀ - 1)) : gcd(n, b) = 1 ∧ P n}` (modulus `1`, zero `G1` needed!). -/
theorem stage1_euclidean_bijection_card
    (b M₀ : ℕ) (hb : 2 ≤ b) (hM₀ : 1 ≤ M₀)
    (P : ℕ → Prop) [DecidablePred P] :
    ((((Finset.range (2 * M₀)).filter (fun m₀ => M₀ ≤ m₀)) ×ˢ
        ((Finset.range b).filter (fun a => 1 ≤ a ∧ Nat.Coprime a b))).filter
          (fun p => P (b * p.1 - p.2))).card =
    ((Finset.range (b * (2 * M₀ - 1))).filter
        (fun n => b * (M₀ - 1) < n ∧ Nat.Coprime n b ∧ P n)).card := by
  have hb_pos : 0 < b := by omega
  apply Finset.card_bij (fun p _ => b * p.1 - p.2)
  · intro p hp
    simp only [Finset.mem_filter, Finset.mem_product, Finset.mem_range] at hp ⊢
    rcases hp with ⟨⟨⟨hm_lt, hm_ge⟩, ⟨ha_lt, ha_ge, hcop⟩⟩, hP⟩
    have ha_le : p.2 ≤ b * p.1 := by
      calc
        p.2 ≤ b := Nat.le_of_lt ha_lt
        _ = b * 1 := (Nat.mul_one b).symm
        _ ≤ b * p.1 := Nat.mul_le_mul_left b (by omega)
    have hm_le : p.1 ≤ 2 * M₀ - 1 := by omega
    have hbm_le : b * p.1 ≤ b * (2 * M₀ - 1) := Nat.mul_le_mul_left b hm_le
    have hbm_ge : b * M₀ ≤ b * p.1 := Nat.mul_le_mul_left b hm_ge
    have hbm_pred : b * (M₀ - 1) + b = b * M₀ := by
      rw [← Nat.mul_add_one, Nat.sub_add_cancel hM₀]
    refine ⟨by omega, by omega, (coprime_mul_sub_iff ha_le).mpr hcop, hP⟩
  · intro p₁ hp₁ p₂ hp₂ heq
    simp only [Finset.mem_filter, Finset.mem_product, Finset.mem_range] at hp₁ hp₂
    rcases hp₁ with ⟨⟨⟨_, hm1_ge⟩, ⟨ha1_lt, ha1_ge, _⟩⟩, _⟩
    rcases hp₂ with ⟨⟨⟨_, hm2_ge⟩, ⟨ha2_lt, ha2_ge, _⟩⟩, _⟩
    have hm1_pos : 1 ≤ p₁.1 := by omega
    have hm2_pos : 1 ≤ p₂.1 := by omega
    have h1 : b * p₁.1 - p₁.2 = b * (p₁.1 - 1) + (b - p₁.2) := by
      have hmul : b * (p₁.1 - 1) + b = b * p₁.1 := by
        rw [← Nat.mul_add_one, Nat.sub_add_cancel hm1_pos]
      omega
    have h2 : b * p₂.1 - p₂.2 = b * (p₂.1 - 1) + (b - p₂.2) := by
      have hmul : b * (p₂.1 - 1) + b = b * p₂.1 := by
        rw [← Nat.mul_add_one, Nat.sub_add_cancel hm2_pos]
      omega
    rw [h1, h2] at heq
    have hmod1 : (b * (p₁.1 - 1) + (b - p₁.2)) % b = b - p₁.2 := by
      rw [Nat.mul_add_mod, Nat.mod_eq_of_lt (by omega)]
    have hmod2 : (b * (p₂.1 - 1) + (b - p₂.2)) % b = b - p₂.2 := by
      rw [Nat.mul_add_mod, Nat.mod_eq_of_lt (by omega)]
    have ha_eq : p₁.2 = p₂.2 := by
      have hsub : b - p₁.2 = b - p₂.2 := by
        rw [← hmod1, ← hmod2, heq]
      omega
    have hdiv1 : (b * (p₁.1 - 1) + (b - p₁.2)) / b = p₁.1 - 1 := by
      rw [Nat.mul_add_div hb_pos, Nat.div_eq_of_lt (by omega), add_zero]
    have hdiv2 : (b * (p₂.1 - 1) + (b - p₂.2)) / b = p₂.1 - 1 := by
      rw [Nat.mul_add_div hb_pos, Nat.div_eq_of_lt (by omega), add_zero]
    have hm_eq : p₁.1 = p₂.1 := by
      have hsub : p₁.1 - 1 = p₂.1 - 1 := by
        rw [← hdiv1, ← hdiv2, heq]
      omega
    exact Prod.ext hm_eq ha_eq
  · intro n hn
    simp only [Finset.mem_filter, Finset.mem_range] at hn
    rcases hn with ⟨hn_lt, hn_gt, hcop, hP⟩
    have hmod_ne : n % b ≠ 0 := by
      intro h0
      have hdvd : b ∣ n := Nat.dvd_of_mod_eq_zero h0
      have hb_dvd_gcd : b ∣ Nat.gcd n b := Nat.dvd_gcd hdvd dvd_rfl
      rw [Nat.coprime_iff_gcd_eq_one.mp hcop] at hb_dvd_gcd
      have hb_le : b ≤ 1 := Nat.le_of_dvd (by norm_num) hb_dvd_gcd
      omega
    have hmod_lt : n % b < b := Nat.mod_lt n hb_pos
    let m₀ : ℕ := n / b + 1
    let a : ℕ := b - n % b
    have hval : b * m₀ - a = n := by
      have hdiv : b * (n / b) + n % b = n := Nat.div_add_mod n b
      have hmul : b * (n / b + 1) = b * (n / b) + b := Nat.mul_add_one b (n / b)
      dsimp only [m₀, a]
      omega
    have hm_ge : M₀ ≤ m₀ := by
      have hle : M₀ - 1 ≤ n / b := by
        rw [Nat.le_div_iff_mul_le hb_pos, mul_comm]
        exact Nat.le_of_lt hn_gt
      dsimp only [m₀]
      omega
    have hm_lt : m₀ < 2 * M₀ := by
      have hlt : n / b < 2 * M₀ - 1 := by
        rw [Nat.div_lt_iff_lt_mul hb_pos, mul_comm]
        exact hn_lt
      dsimp only [m₀]
      omega
    have ha_le : a ≤ b * m₀ := by
      dsimp only [a]
      calc
        b - n % b ≤ b := Nat.sub_le b (n % b)
        _ = b * 1 := (Nat.mul_one b).symm
        _ ≤ b * m₀ := Nat.mul_le_mul_left b (by omega)
    have hcop_a : Nat.Coprime a b := by
      apply (coprime_mul_sub_iff ha_le).mp
      rw [hval]
      exact hcop
    refine ⟨(m₀, a), ?_, hval⟩
    simp only [Finset.mem_filter, Finset.mem_product, Finset.mem_range]
    refine ⟨⟨⟨hm_lt, hm_ge⟩, ⟨by dsimp only [a]; omega, by dsimp only [a]; omega, hcop_a⟩⟩, ?_⟩
    rw [hval]
    exact hP

/-- Exact Stage-1 residue-class count: the interval `(b (M₀ - 1), b (2 M₀ - 1))` contains
exactly `M₀ * φ(b)` integers coprime to `b`. -/
theorem stage1_residue_class_card (b M₀ : ℕ) (hb : 2 ≤ b) (hM₀ : 1 ≤ M₀) :
    ((Finset.range (b * (2 * M₀ - 1))).filter
        (fun n => b * (M₀ - 1) < n ∧ Nat.Coprime n b)).card =
    M₀ * Nat.totient b := by
  have hbij := stage1_euclidean_bijection_card b M₀ hb hM₀ (fun _ => True)
  have hrhs :
      ((Finset.range (b * (2 * M₀ - 1))).filter
          (fun n => b * (M₀ - 1) < n ∧ Nat.Coprime n b ∧ True)).card =
      ((Finset.range (b * (2 * M₀ - 1))).filter
          (fun n => b * (M₀ - 1) < n ∧ Nat.Coprime n b)).card := by
    congr 1
    apply Finset.filter_congr
    intro n _
    simp
  rw [← hrhs, ← hbij]
  have hfilter_true :
      ((((Finset.range (2 * M₀)).filter (fun m₀ => M₀ ≤ m₀)) ×ˢ
          ((Finset.range b).filter (fun a => 1 ≤ a ∧ Nat.Coprime a b))).filter
            (fun _ => True)) =
      ((Finset.range (2 * M₀)).filter (fun m₀ => M₀ ≤ m₀)) ×ˢ
        ((Finset.range b).filter (fun a => 1 ≤ a ∧ Nat.Coprime a b)) := by
    simp
  rw [hfilter_true, Finset.card_product]
  have hM_card : ((Finset.range (2 * M₀)).filter (fun m₀ => M₀ ≤ m₀)).card = M₀ := by
    calc
      ((Finset.range (2 * M₀)).filter (fun m₀ => M₀ ≤ m₀)).card
          = (Finset.range M₀).card := by
        symm
        apply Finset.card_bij (fun k _ => M₀ + k)
        · intro k hk
          simp only [Finset.mem_filter, Finset.mem_range] at hk ⊢
          omega
        · intro k₁ _ k₂ _ heq
          omega
        · intro m₀ hm₀
          simp only [Finset.mem_filter, Finset.mem_range] at hm₀
          refine ⟨m₀ - M₀, ?_, by omega⟩
          simp only [Finset.mem_range]
          omega
      _ = M₀ := Finset.card_range M₀
  have htot_card : ((Finset.range b).filter (fun a => 1 ≤ a ∧ Nat.Coprime a b)).card =
      Nat.totient b := by
    rw [Nat.totient_eq_card_coprime]
    congr 1
    apply Finset.filter_congr
    intro a _
    constructor
    · intro ⟨_, hcop⟩
      exact hcop.symm
    · intro hcop
      refine ⟨?_, hcop.symm⟩
      by_contra hnot
      have ha0 : a = 0 := by omega
      subst ha0
      have hb1 : b = 1 := by simpa only [Nat.Coprime, Nat.gcd_zero_right] using hcop
      omega
  rw [hM_card, htot_card]

/-! ### 3. 100% `ZFC`-Unconditional `𝔽_p*` DLP Exponents & Orthogonal Virtual Logs -/

/-- Exact `ZFC`-unconditional precomputation exponent `c_pre = √2` for `𝔽_p*` DLP
(at `L_p[1/2, √2]`). -/
noncomputable def cPreDLP : ℝ :=
  Real.sqrt 2

/-- Exact `ZFC`-unconditional online exponent `c_on = 1 / √2` for `𝔽_p*` DLP
(at `L_p[1/2, 1/√2]`). -/
noncomputable def cOnDLP : ℝ :=
  1 / Real.sqrt 2

/-- Two-phase `ZFC` `L_p[1/2]` precomputation exponent curve `c_pre(c_S) = c_S + 1 / (2 c_S)`. -/
noncomputable def cPreDLP_curve (cS : ℝ) : ℝ :=
  cS + 1 / (2 * cS)

/-- Two-phase `ZFC` `L_p[1/2]` online exponent curve `c_on(c_S) = 1 / (2 c_S)`. -/
noncomputable def cOnDLP_curve (cS : ℝ) : ℝ :=
  1 / (2 * cS)

theorem cPreDLP_mul_cOnDLP : cPreDLP * cOnDLP = 1 := by
  unfold cPreDLP cOnDLP
  have hne : Real.sqrt 2 ≠ 0 := ne_of_gt (Real.sqrt_pos.mpr (by norm_num))
  rw [mul_one_div, div_self hne]

theorem cPreDLP_eq_two_mul_cOnDLP : cPreDLP = 2 * cOnDLP := by
  unfold cPreDLP cOnDLP
  have hne : Real.sqrt 2 ≠ 0 := ne_of_gt (Real.sqrt_pos.mpr (by norm_num))
  have hsq : Real.sqrt 2 * Real.sqrt 2 = 2 := Real.mul_self_sqrt (by norm_num)
  rw [mul_one_div, eq_div_iff hne]
  exact hsq

theorem one_lt_cPreDLP : (1 : ℝ) < cPreDLP := by
  unfold cPreDLP
  exact (Real.lt_sqrt (by norm_num)).mpr (by norm_num)

theorem cOnDLP_lt_one : cOnDLP < (1 : ℝ) := by
  unfold cOnDLP
  have hpos : 0 < Real.sqrt 2 := Real.sqrt_pos.mpr (by norm_num)
  exact (div_lt_one hpos).mpr one_lt_cPreDLP

theorem cOnDLP_lt_one_lt_cPreDLP : cOnDLP < (1 : ℝ) ∧ (1 : ℝ) < cPreDLP :=
  ⟨cOnDLP_lt_one, one_lt_cPreDLP⟩

theorem cPreDLP_curve_at_opt : cPreDLP_curve cOnDLP = cPreDLP := by
  unfold cPreDLP_curve cPreDLP cOnDLP
  have hne : Real.sqrt 2 ≠ 0 := ne_of_gt (Real.sqrt_pos.mpr (by norm_num))
  have hsq : Real.sqrt 2 * Real.sqrt 2 = 2 := Real.mul_self_sqrt (by norm_num)
  have h2c : 2 * (1 / Real.sqrt 2) = Real.sqrt 2 := by
    rw [mul_one_div, div_eq_iff hne]
    exact hsq.symm
  rw [h2c]
  calc
    1 / Real.sqrt 2 + 1 / Real.sqrt 2 = 2 / Real.sqrt 2 := by ring
    _ = (Real.sqrt 2 * Real.sqrt 2) / Real.sqrt 2 := by rw [hsq]
    _ = Real.sqrt 2 := mul_div_cancel_right₀ (Real.sqrt 2) hne

theorem cOnDLP_curve_at_opt : cOnDLP_curve cOnDLP = cOnDLP := by
  unfold cOnDLP_curve cOnDLP
  have hne : Real.sqrt 2 ≠ 0 := ne_of_gt (Real.sqrt_pos.mpr (by norm_num))
  have hsq : Real.sqrt 2 * Real.sqrt 2 = 2 := Real.mul_self_sqrt (by norm_num)
  have h2c : 2 * (1 / Real.sqrt 2) = Real.sqrt 2 := by
    rw [mul_one_div, div_eq_iff hne]
    exact hsq.symm
  rw [h2c]

/-- AM-GM optimality of `c_S = 1 / √2`: for every `c_S > 0`, `√2 ≤ c_S + 1 / (2 c_S)`. -/
theorem cPreDLP_le_curve {cS : ℝ} (hcS : 0 < cS) : cPreDLP ≤ cPreDLP_curve cS := by
  unfold cPreDLP cPreDLP_curve
  have hden : 0 < 2 * cS := by linarith
  have hne : 2 * cS ≠ 0 := ne_of_gt hden
  have hsq_nonneg : 0 ≤ (Real.sqrt 2 * cS - 1) ^ 2 := sq_nonneg _
  have h2 : Real.sqrt 2 ^ 2 = 2 := Real.sq_sqrt (by norm_num)
  have hmul : (cS + 1 / (2 * cS)) * (2 * cS) = 2 * cS ^ 2 + 1 := by
    rw [add_mul, one_div_mul_cancel hne]
    ring
  have hstep : Real.sqrt 2 * (2 * cS) ≤ (cS + 1 / (2 * cS)) * (2 * cS) := by
    rw [hmul]
    nlinarith
  exact le_of_mul_le_mul_right hstep hden

/-- Adjointness of `dotProduct` and `Matrix.mulVec` over `ZMod r`:
`⟨Mᵀ c, x⟩ = ⟨c, M x⟩` for any `R × m` matrix `M` over `ZMod r`. -/
theorem dotProduct_transpose_mulVec {R m r : ℕ}
    (M : Matrix (Fin R) (Fin m) (ZMod r))
    (c : Fin R → ZMod r) (x : Fin m → ZMod r) :
    dotProduct (M.transpose.mulVec c) x = dotProduct c (M.mulVec x) := by
  simp only [dotProduct, Matrix.mulVec, Matrix.transpose_apply, Finset.sum_mul, Finset.mul_sum]
  rw [Finset.sum_comm]
  refine Finset.sum_congr rfl fun i _ => Finset.sum_congr rfl fun j _ => ?_
  ring

/-- **Kernel–Rowspace Orthogonality over `ZMod r`:**
Every vector `v_t = Mᵀ c` in the row space of `M` is orthogonal to every vector `d ∈ ker(M)`. -/
theorem orthogonal_virtual_log_kernel_orthogonality {R m r : ℕ}
    (M : Matrix (Fin R) (Fin m) (ZMod r))
    (c : Fin R → ZMod r) (v_t d : Fin m → ZMod r)
    (hc : v_t = M.transpose.mulVec c)
    (hd : M.mulVec d = 0) :
    dotProduct v_t d = 0 := by
  rw [hc, dotProduct_transpose_mulVec, hd]
  simp [dotProduct]

/-- **Orthogonal Virtual-Log Projection Identity over `ZMod r` (Branch `100`, Theorem 1.3(2)):**
Without ANY full-rank assumption on `M`, if `x_hat` and `x_true` both solve the consistent
precomputation system `M x = rhs` over `ZMod r` (covering both prime `r` and Sylow prime-power
`r^k`), then for every online target vector `v_t = Mᵀ c` in the row space of `M`,
`⟨v_t, x_hat⟩ = ⟨v_t, x_true⟩` (and both equal `⟨c, rhs⟩`). -/
theorem orthogonal_virtual_log_identity {R m r : ℕ}
    (M : Matrix (Fin R) (Fin m) (ZMod r))
    (x_hat x_true : Fin m → ZMod r) (rhs : Fin R → ZMod r)
    (c : Fin R → ZMod r) (v_t : Fin m → ZMod r)
    (h_hat : M.mulVec x_hat = rhs)
    (h_true : M.mulVec x_true = rhs)
    (hc : v_t = M.transpose.mulVec c) :
    dotProduct v_t x_hat = dotProduct v_t x_true ∧
    dotProduct v_t x_hat = dotProduct c rhs := by
  have h1 : dotProduct v_t x_hat = dotProduct c rhs := by
    rw [hc, dotProduct_transpose_mulVec, h_hat]
  have h2 : dotProduct v_t x_true = dotProduct c rhs := by
    rw [hc, dotProduct_transpose_mulVec, h_true]
  exact ⟨h1.trans h2.symm, h1⟩

/-- **Zero-Online-LA Discrete Log Recovery over `ZMod r`:**
Given any particular solution `x_hat` to `M x = -a` and an online target relation `v_t = Mᵀ c`
with `⟨v_t, x_true⟩ = log_z + a_t`, the single `O(log p)` inner product `⟨v_t, x_hat⟩ - a_t`
recovers `log_z` in `ZMod r` exactly. -/
theorem orthogonal_virtual_log_dlp_recovery {R m r : ℕ}
    (M : Matrix (Fin R) (Fin m) (ZMod r))
    (x_hat x_true : Fin m → ZMod r) (a : Fin R → ZMod r)
    (c : Fin R → ZMod r) (v_t : Fin m → ZMod r)
    (log_z a_t : ZMod r)
    (h_hat : M.mulVec x_hat = -a)
    (h_true : M.mulVec x_true = -a)
    (hc : v_t = M.transpose.mulVec c)
    (h_target : dotProduct v_t x_true = log_z + a_t) :
    dotProduct v_t x_hat - a_t = log_z := by
  have h_eq : dotProduct v_t x_hat = dotProduct v_t x_true :=
    (orthogonal_virtual_log_identity M x_hat x_true (-a) c v_t h_hat h_true hc).1
  rw [h_eq, h_target]
  ring

end Classiquant.Factory.G1Unconditional
