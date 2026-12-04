import Mathlib.Analysis.Real.Sqrt
import Mathlib.Analysis.SpecialFunctions.Pow.Real
import Mathlib.Tactic

/-!
# ClassiQuant Folder `16` — Fixed-Degree `SexTNFS` $\mathsf{H}_{\mathrm{thin}}$ & $\mathsf{H}_{\mathrm{sign}}$ Multi-Step / Blinding-Bridge Walls (`SexTNFSAndHSignWalls`)

**100% Pure Mathlib / Heuristic-Free Leaf Module (`ZERO axiom`, `ZERO sorry`, `ZERO HEURISTIC_*`):**
Formalizes the unconditional algebraic and analytic-barrier obstruction theorems from
Branch `102` (`102-proving-or-bypassing-sextnfs-hthin-and-hsign`):

1. **Fixed-Degree `SexTNFS` $\mathsf{H}_{\mathrm{thin}}$ Modulus-Ratio Wall under `G1` (`Theorem 1.1`):**
   - Whenever the sub-exponential sieve/pencil overhead satisfies `Δ_box < ℓ_g`, the
     modulus-to-smoothness-cutoff exponent ratio `ℓ_q / ℓ_X` strictly exceeds the `G1`
     Dirichlet-GRH `1/2`-barrier (`1/2 < ℓ_q / ℓ_X`) and approaches `1` as `Δ_box / ℓ_g → 0`.
   - Forcing `G1` legality (`H_g² ≤ X_max`) together with the fixed-degree Sylvester–Hadamard
     resultant lower bound (`C₀ · Q ≤ H_f^κ · H_g^D`) forces height-shifting collapse
     `(C₀ · Q)² ≤ X_max^{2κ + D}`, i.e. `X_max ≥ (C₀ · Q)^{2 / (2κ + D)}` (`L_Q[1/2]`).
   - Concrete audited `BN254` and `BLS12-381` `SexTNFS` ratios strictly exceed `1/2`.

2. **$\mathsf{H}_{\mathrm{sign}}$ Multi-Step $M_0$-Descent Obstruction & `G1` Blinding Bridge Floor (`Theorem 2.1`):**
   - Non-trivial mod-`N` wrap-around steps `q W² A - B' = k N` (`k ≠ 0`) preserve norm floor
     `N / 2 ≤ max |q W² A| |B'|`, and any `t`-step descent preserving norm-product `M`
     maintains `√M ≤ max |U i| |V i|` at every step (zero norm shrinkage across depth `t`).
   - Fresh-field `G1` mixed-radix seeding triggers the exact `G1` anti-descent pincer:
     `b q ≤ (b q K_max)^{1/2 - δ₀}` forces `K_max ≥ (b q)^{(1 + 2δ₀) / (1 - 2δ₀)} > b q`
     and strict cofactor expansion `R₁ > q`.
   - The `G1` blinding bridge cost `max(L_N[α, 2β], L_N[1 - α, (1 - α) / β])` is pinned at
     `α ≥ 1/2` and `c ≥ 1` (`L_N[1/2, 1]`), uniquely attained at `α* = 1/2, β* = 1/2`.
-/

namespace Classiquant.Walls.SexTNFSAndHSign

/-! ### 1. Fixed-Degree `SexTNFS` $\mathsf{H}_{\mathrm{thin}}$ Modulus-Ratio Wall under `G1` -/

/-- **Fixed-Degree `SexTNFS` Modulus-Ratio Barrier (`Theorem 1.1(3a)`):**
Whenever the modulus log-size satisfies `ℓ_g ≤ ℓ_q` (`0 < ℓ_g`) and the pencil/box
log-overhead satisfies `Δ_box < ℓ_g` with `0 < ℓ_X ≤ ℓ_g + Δ_box`, the modulus-to-height
exponent ratio strictly exceeds the `G1` Dirichlet-GRH `1/2`-barrier: `1/2 < ℓ_q / ℓ_X`. -/
theorem sextnfs_modulus_ratio_gt_half
    (ℓ_g ℓ_q Δ_box ℓ_X : ℝ)
    (hℓq : ℓ_g ≤ ℓ_q)
    (hΔ : Δ_box < ℓ_g)
    (hℓX_pos : 0 < ℓ_X)
    (hℓX_le : ℓ_X ≤ ℓ_g + Δ_box) :
    (1 : ℝ) / 2 < ℓ_q / ℓ_X := by
  rw [div_lt_div_iff₀ (by norm_num : (0 : ℝ) < 2) hℓX_pos]
  linarith

/-- **Asymptotic Convergence of the `SexTNFS` Modulus Ratio to `1` (`Theorem 1.1(3a)`):**
If the sub-exponential box/pencil log-overhead satisfies `Δ_box ≤ ε · ℓ_g` (`ε ≥ 0`), then
`1 / (1 + ε) ≤ ℓ_q / ℓ_X`, witnessing `ℓ_q / ℓ_X → 1 > 1/2` as `ε → 0⁺`. -/
theorem sextnfs_modulus_ratio_approaches_one
    (ℓ_g ℓ_q Δ_box ℓ_X ε : ℝ)
    (hℓq : ℓ_g ≤ ℓ_q)
    (hε : 0 ≤ ε)
    (hΔ : Δ_box ≤ ε * ℓ_g)
    (hℓX_pos : 0 < ℓ_X)
    (hℓX_le : ℓ_X ≤ ℓ_g + Δ_box) :
    (1 : ℝ) / (1 + ε) ≤ ℓ_q / ℓ_X := by
  rw [div_le_div_iff₀ (by linarith : (0 : ℝ) < 1 + ε) hℓX_pos]
  have h1 : ℓ_X ≤ (1 + ε) * ℓ_g := by linarith
  have h2 : (1 + ε) * ℓ_g ≤ (1 + ε) * ℓ_q :=
    mul_le_mul_of_nonneg_left hℓq (by linarith)
  linarith

/-- **Sub-Exponential Fixed-Degree `SexTNFS` Instantiation (`Theorem 1.1(1),(3a)`):**
For fixed degrees `κ, lam ≥ 1` where Hadamard's resultant bound forces
`ℓ_Q / (κ · lam) - c₀ ≤ ℓ_g`, any sub-exponential box/pencil with
`Δ_box < ℓ_Q / (κ · lam) - c₀` violates the `G1` `1/2`-barrier (`1/2 < ℓ_q / ℓ_X`). -/
theorem sextnfs_subexp_modulus_ratio_gt_half
    (κ lam : ℕ) (ℓ_Q c₀ ℓ_g ℓ_q Δ_box ℓ_X : ℝ)
    (hres : ℓ_Q / ((κ : ℝ) * (lam : ℝ)) - c₀ ≤ ℓ_g)
    (hℓq : ℓ_g ≤ ℓ_q)
    (hΔ : Δ_box < ℓ_Q / ((κ : ℝ) * (lam : ℝ)) - c₀)
    (hℓX_pos : 0 < ℓ_X)
    (hℓX_le : ℓ_X ≤ ℓ_g + Δ_box) :
    (1 : ℝ) / 2 < ℓ_q / ℓ_X :=
  sextnfs_modulus_ratio_gt_half ℓ_g ℓ_q Δ_box ℓ_X hℓq (lt_of_lt_of_le hΔ hres)
    hℓX_pos hℓX_le

/-- **Height-Shifting Collapse — Exact Integer-Power Form (`Theorem 1.1(3b)`):**
For any fixed-degree pair `(κ, D)` satisfying the Sylvester–Hadamard resultant lower bound
`C₀ · Q ≤ H_f^κ · H_g^D`, forcing `G1` legality `H_g² ≤ X_max` together with `H_f ≤ X_max`
forces `(C₀ · Q)² ≤ X_max^{2κ + D}`. -/
theorem sextnfs_height_shifting_collapse_pow
    (κ D : ℕ) (C₀ Q H_f H_g X_max : ℝ)
    (hC₀Q : 0 ≤ C₀ * Q)
    (hHf : 0 ≤ H_f)
    (_hHg : 0 ≤ H_g)
    (hX : 0 ≤ X_max)
    (hres : C₀ * Q ≤ H_f ^ κ * H_g ^ D)
    (hHf_le : H_f ≤ X_max)
    (hG1_legal : H_g ^ 2 ≤ X_max) :
    (C₀ * Q) ^ 2 ≤ X_max ^ (2 * κ + D) := by
  have hsq : (C₀ * Q) ^ 2 ≤ (H_f ^ κ * H_g ^ D) ^ 2 :=
    pow_le_pow_left₀ hC₀Q hres 2
  have hrew : (H_f ^ κ * H_g ^ D) ^ 2 = H_f ^ (2 * κ) * (H_g ^ 2) ^ D := by
    rw [mul_pow, ← pow_mul, ← pow_mul, ← pow_mul, mul_comm κ 2, mul_comm D 2]
  have h1 : H_f ^ (2 * κ) ≤ X_max ^ (2 * κ) := pow_le_pow_left₀ hHf hHf_le (2 * κ)
  have h2 : (H_g ^ 2) ^ D ≤ X_max ^ D := pow_le_pow_left₀ (sq_nonneg H_g) hG1_legal D
  have hprod : H_f ^ (2 * κ) * (H_g ^ 2) ^ D ≤ X_max ^ (2 * κ) * X_max ^ D :=
    mul_le_mul h1 h2 (pow_nonneg (sq_nonneg H_g) D) (pow_nonneg hX (2 * κ))
  calc
    (C₀ * Q) ^ 2 ≤ (H_f ^ κ * H_g ^ D) ^ 2 := hsq
    _ = H_f ^ (2 * κ) * (H_g ^ 2) ^ D := hrew
    _ ≤ X_max ^ (2 * κ) * X_max ^ D := hprod
    _ = X_max ^ (2 * κ + D) := (pow_add X_max (2 * κ) D).symm

/-- **Height-Shifting Collapse — Real-Power Form (`Theorem 1.1(3b)`):**
Under the hypotheses of `sextnfs_height_shifting_collapse_pow` with `0 < 2κ + D`,
`X_max ≥ (C₀ · Q)^{2 / (2κ + D)}`, inflating `ln X_max = Ω(ln Q)` and collapsing
fixed-degree `SexTNFS` from `L_Q[1/3]` to `L_Q[1/2]`. -/
theorem sextnfs_height_shifting_collapse_rpow
    (κ D : ℕ) (C₀ Q H_f H_g X_max : ℝ)
    (hκD : 0 < 2 * κ + D)
    (hC₀Q : 0 ≤ C₀ * Q)
    (hHf : 0 ≤ H_f)
    (hHg : 0 ≤ H_g)
    (hX : 0 ≤ X_max)
    (hres : C₀ * Q ≤ H_f ^ κ * H_g ^ D)
    (hHf_le : H_f ≤ X_max)
    (hG1_legal : H_g ^ 2 ≤ X_max) :
    (C₀ * Q) ^ ((2 : ℝ) / ((2 * κ + D : ℕ) : ℝ)) ≤ X_max := by
  have hpow := sextnfs_height_shifting_collapse_pow κ D C₀ Q H_f H_g X_max
    hC₀Q hHf hHg hX hres hHf_le hG1_legal
  have hpos : (0 : ℝ) < ((2 * κ + D : ℕ) : ℝ) := Nat.cast_pos.mpr hκD
  have hexp_pos : (0 : ℝ) ≤ (1 : ℝ) / ((2 * κ + D : ℕ) : ℝ) := by positivity
  have hrpow := Real.rpow_le_rpow (sq_nonneg (C₀ * Q)) hpow hexp_pos
  have hlhs : ((C₀ * Q) ^ 2) ^ ((1 : ℝ) / ((2 * κ + D : ℕ) : ℝ)) =
      (C₀ * Q) ^ ((2 : ℝ) / ((2 * κ + D : ℕ) : ℝ)) := by
    rw [← Real.rpow_natCast (C₀ * Q) 2, ← Real.rpow_mul hC₀Q]
    congr 1
    rw [Nat.cast_ofNat]
    ring
  have hrhs : (X_max ^ (2 * κ + D)) ^ ((1 : ℝ) / ((2 * κ + D : ℕ) : ℝ)) = X_max := by
    rw [← Real.rpow_natCast X_max (2 * κ + D), ← Real.rpow_mul hX]
    have hne : ((2 * κ + D : ℕ) : ℝ) ≠ 0 := ne_of_gt hpos
    have h1 : ((2 * κ + D : ℕ) : ℝ) * ((1 : ℝ) / ((2 * κ + D : ℕ) : ℝ)) = 1 := by
      field_simp [hne]
    rw [h1, Real.rpow_one]
  rw [hlhs, hrhs] at hrpow
  exact hrpow

/-- **Height-Shifting Collapse — Log-Space Form (`Theorem 1.1(3b)`):**
In log-coordinates, `ℓ_Q - c₀ ≤ κ · ℓ_f + D · ℓ_g` together with `ℓ_f ≤ ℓ_X` and
`G1` legality `ℓ_g ≤ ℓ_q ≤ ℓ_X / 2` forces `(2 / (2κ + D)) · (ℓ_Q - c₀) ≤ ℓ_X`. -/
theorem sextnfs_height_shifting_collapse_log
    (κ D ℓ_Q c₀ ℓ_f ℓ_g ℓ_q ℓ_X : ℝ)
    (hκ : 0 ≤ κ) (hD : 0 ≤ D) (hκD : 0 < 2 * κ + D)
    (hres : ℓ_Q - c₀ ≤ κ * ℓ_f + D * ℓ_g)
    (hℓf : ℓ_f ≤ ℓ_X)
    (hℓg : ℓ_g ≤ ℓ_q)
    (hG1_legal : ℓ_q ≤ ℓ_X / 2) :
    (2 / (2 * κ + D)) * (ℓ_Q - c₀) ≤ ℓ_X := by
  have h1 : κ * ℓ_f ≤ κ * ℓ_X := mul_le_mul_of_nonneg_left hℓf hκ
  have h2 : D * ℓ_g ≤ D * (ℓ_X / 2) :=
    mul_le_mul_of_nonneg_left (le_trans hℓg hG1_legal) hD
  have hring : 2 * (κ * ℓ_X + D * (ℓ_X / 2)) = (2 * κ + D) * ℓ_X := by ring
  have h4 : 2 * (ℓ_Q - c₀) ≤ (2 * κ + D) * ℓ_X := by linarith
  have h5 : (2 / (2 * κ + D)) * (ℓ_Q - c₀) = (2 * (ℓ_Q - c₀)) / (2 * κ + D) := by ring
  rw [h5, div_le_iff₀ hκD]
  linarith

/-- **Audited `BN254` `SexTNFS` Modulus Ratios (`Theorem 1.1(3c)`):**
At `(κ, η) = (2, 6)` (`log₂ |N_g| = 485.8`, `log₂ |N_{f₀}| = 387.8`, `log₂ |N(b)| = 56.6`,
monic-pencil `X_max = 825.4`), both `ln |N_g| / ln |N_{f₀}| ≈ 1.253` and
`ln |q₀| / ln X_max ≈ 0.657` strictly exceed `1/2`. -/
theorem sextnfs_bn254_ratios_gt_half :
    (1 : ℝ) / 2 < (4858 : ℝ) / 3878 ∧
    (1 : ℝ) / 2 < ((4858 : ℝ) + 566) / (4858 + 3 * (950 + 182)) := by
  constructor <;> norm_num

/-- **Audited `BLS12-381` `SexTNFS` Modulus Ratios (`Theorem 1.1(3c)`):**
At `(κ, η) = (2, 6)` (`log₂ |N_g| = 501.7`, `log₂ |N_{f₀}| = 666.0`, `log₂ |N(b)| = 70.0`,
monic-pencil `X_max = 1141.7`), both `ln |N_g| / ln |N_{f₀}| ≈ 0.753` and
`ln |q₀| / ln X_max ≈ 0.501` strictly exceed `1/2`. -/
theorem sextnfs_bls12_381_ratios_gt_half :
    (1 : ℝ) / 2 < (5017 : ℝ) / 6660 ∧
    (1 : ℝ) / 2 < ((5017 : ℝ) + 700) / (5017 + 5 * (1150 + 130)) := by
  constructor <;> norm_num

/-! ### 2. $\mathsf{H}_{\mathrm{sign}}$ $t$-Step $M_0$-Descent Obstruction & `G1` Blinding Bridge Floor -/

/-- **Wrap-Around Mod-`N` Norm Conservation (`Theorem 2.1(2a)`):**
Any non-trivial mod-`N` congruence `q W² A - B' = k N` (`k ≠ 0`, `N > 0`) forces
`N ≤ |q W² A| + |B'|`, hence `N / 2 ≤ max |q W² A| |B'|`. -/
theorem hsign_wrap_around_step_floor
    (q W A B' k N : ℤ)
    (hN : 0 < N)
    (hk : k ≠ 0)
    (hcong : q * W ^ 2 * A - B' = k * N) :
    (N : ℝ) / 2 ≤ max |(q * W ^ 2 * A : ℝ)| |(B' : ℝ)| := by
  have hk1 : (1 : ℤ) ≤ |k| := Int.one_le_abs hk
  have hN_le_abs : N ≤ |k * N| := by
    rw [abs_mul, abs_of_pos hN]
    have hmul : 1 * N ≤ |k| * N := mul_le_mul_of_nonneg_right hk1 (le_of_lt hN)
    simpa using hmul
  have htri : |q * W ^ 2 * A - B'| ≤ |q * W ^ 2 * A| + |B'| := abs_sub _ _
  have hsum_int : N ≤ |q * W ^ 2 * A| + |B'| := by
    rw [← hcong] at hN_le_abs
    exact le_trans hN_le_abs htri
  have hsum_real : (N : ℝ) ≤ |(q * W ^ 2 * A : ℝ)| + |(B' : ℝ)| := by
    exact_mod_cast hsum_int
  have h1 : |(q * W ^ 2 * A : ℝ)| ≤ max |(q * W ^ 2 * A : ℝ)| |(B' : ℝ)| := le_max_left _ _
  have h2 : |(B' : ℝ)| ≤ max |(q * W ^ 2 * A : ℝ)| |(B' : ℝ)| := le_max_right _ _
  linarith

/-- **Product-to-Max Norm Floor (`Theorem 2.1(2a)`):**
Any pair `(U, V)` whose norm product satisfies `M ≤ |U| · |V|` has `√M ≤ max |U| |V|`. -/
theorem hsign_product_max_norm_floor
    (U V M : ℝ)
    (hprod : M ≤ |U| * |V|) :
    Real.sqrt M ≤ max |U| |V| := by
  have h1 : |U| ≤ max |U| |V| := le_max_left _ _
  have h2 : |V| ≤ max |U| |V| := le_max_right _ _
  have hmax_nonneg : 0 ≤ max |U| |V| := le_trans (abs_nonneg U) h1
  have hsq : M ≤ (max |U| |V|) ^ 2 := by
    calc
      M ≤ |U| * |V| := hprod
      _ ≤ max |U| |V| * max |U| |V| := mul_le_mul h1 h2 (abs_nonneg V) hmax_nonneg
      _ = (max |U| |V|) ^ 2 := (sq _).symm
  exact Real.sqrt_le_iff.mpr ⟨hmax_nonneg, hsq⟩

/-- **$t$-Step $M_0$-Descent Norm-Shrinkage Obstruction (`Theorem 2.1(2a)`):**
In any `t`-step descent DAG/tree (`t ≥ 1`) where each step `i : Fin t` preserves the
determinant norm-product floor `M ≤ |U i| · |V i|`, every step satisfies
`√M ≤ max |U i| |V i|` — zero norm shrinkage below `√M` across arbitrary depth `t`. -/
theorem hsign_t_step_descent_norm_floor
    (t : ℕ) (U V : Fin t → ℝ) (M : ℝ)
    (hsteps : ∀ i : Fin t, M ≤ |U i| * |V i|) :
    ∀ i : Fin t, Real.sqrt M ≤ max |U i| |V i| :=
  fun i => hsign_product_max_norm_floor (U i) (V i) M (hsteps i)

/-- **Fresh-Field `G1` Mixed-Radix `K_max` Lower Bound (`Theorem 2.1(2b)`):**
`G1` legality `b q ≤ (b q K_max)^{1/2 - δ₀}` (`0 ≤ δ₀ < 1/2`, `b q > 0`, `K_max > 0`)
forces `K_max ≥ (b q)^{(1 + 2δ₀) / (1 - 2δ₀)}`. -/
theorem hsign_g1_antidescent_kmax_floor
    (b q K_max δ₀ : ℝ)
    (hbq : 0 < b * q)
    (hK : 0 < K_max)
    (hδ₀_lt : δ₀ < (1 : ℝ) / 2)
    (hG1_legal : b * q ≤ (b * q * K_max) ^ ((1 : ℝ) / 2 - δ₀)) :
    (b * q) ^ ((1 + 2 * δ₀) / (1 - 2 * δ₀)) ≤ K_max := by
  have hexp_pos : 0 < (1 : ℝ) / 2 - δ₀ := by linarith
  have hinv_pos : 0 ≤ ((1 : ℝ) / 2 - δ₀)⁻¹ := by positivity
  have h1 := Real.rpow_le_rpow (le_of_lt hbq) hG1_legal hinv_pos
  have hprod_pos : 0 < b * q * K_max := mul_pos hbq hK
  rw [← Real.rpow_mul (le_of_lt hprod_pos), mul_inv_cancel₀ (ne_of_gt hexp_pos),
    Real.rpow_one] at h1
  have hexp_eq : ((1 : ℝ) / 2 - δ₀)⁻¹ = (1 + 2 * δ₀) / (1 - 2 * δ₀) + 1 := by
    have hne1 : (1 : ℝ) / 2 - δ₀ ≠ 0 := ne_of_gt hexp_pos
    have hne2 : (1 : ℝ) - 2 * δ₀ ≠ 0 := by linarith
    field_simp [hne1, hne2]
    ring
  rw [hexp_eq, Real.rpow_add hbq, Real.rpow_one, mul_comm (b * q) K_max] at h1
  exact le_of_mul_le_mul_right h1 hbq

/-- **Exact `G1` Anti-Descent Pincer (`Theorem 2.1(2b)`):**
Seeding a fresh `G1` mixed-radix field modulo `q > 1` with `b, b₀ ≥ 1`, `δ₀ ∈ (0, 1/2)`,
and `G1` legality `b q ≤ (b q K_max)^{1/2 - δ₀}` forces the special cofactor
`R₁ ≥ b₀ K_max` to strictly expand (`q < b₀ · b · q < R₁`). -/
theorem hsign_g1_antidescent_pincer
    (b b₀ q K_max R₁ δ₀ : ℝ)
    (hb : 1 ≤ b)
    (hb₀ : 1 ≤ b₀)
    (hq : 1 < q)
    (hK : 0 < K_max)
    (hδ₀_pos : 0 < δ₀)
    (hδ₀_lt : δ₀ < (1 : ℝ) / 2)
    (hG1_legal : b * q ≤ (b * q * K_max) ^ ((1 : ℝ) / 2 - δ₀))
    (hR₁ : b₀ * K_max ≤ R₁) :
    q < R₁ := by
  have hq_pos : 0 < q := by linarith
  have hq_le_bq : q ≤ b * q := le_mul_of_one_le_left (le_of_lt hq_pos) hb
  have hbq_gt_one : 1 < b * q := lt_of_lt_of_le hq hq_le_bq
  have hbq_pos : 0 < b * q := by linarith
  have hK_ge := hsign_g1_antidescent_kmax_floor b q K_max δ₀ hbq_pos hK
    hδ₀_lt hG1_legal
  have hexp_gt_one : (1 : ℝ) < (1 + 2 * δ₀) / (1 - 2 * δ₀) := by
    rw [one_lt_div (by linarith : (0 : ℝ) < 1 - 2 * δ₀)]
    linarith
  have hbq_lt_K : b * q < K_max := by
    calc
      b * q = (b * q) ^ (1 : ℝ) := (Real.rpow_one (b * q)).symm
      _ < (b * q) ^ ((1 + 2 * δ₀) / (1 - 2 * δ₀)) :=
        Real.rpow_lt_rpow_of_exponent_lt hbq_gt_one hexp_gt_one
      _ ≤ K_max := hK_ge
  have hK_le_b0K : K_max ≤ b₀ * K_max := le_mul_of_one_le_left (le_of_lt hK) hb₀
  linarith

/-- **`G1` Blinding Bridge Subexponential Exponent Floor (`Theorem 2.1(3)`):**
Balancing `G1-MixedRadix-NFS` (`L_N[α, 2β]`) against unconditional 2D Lagrange blinding
(`L_N[1 - α, (1 - α) / β]`) forces `max α (1 - α) ≥ 1/2`. -/
theorem hsign_g1_blinding_bridge_alpha_floor (α : ℝ) :
    (1 : ℝ) / 2 ≤ max α (1 - α) := by
  have h1 : α ≤ max α (1 - α) := le_max_left _ _
  have h2 : 1 - α ≤ max α (1 - α) := le_max_right _ _
  linarith

/-- **Unique Exponent Optimum `α* = 1/2` (`Theorem 2.1(3)`):**
`max α (1 - α) = 1/2` if and only if `α = 1/2`. -/
theorem hsign_g1_blinding_bridge_alpha_eq_iff (α : ℝ) :
    max α (1 - α) = (1 : ℝ) / 2 ↔ α = (1 : ℝ) / 2 := by
  constructor
  · intro heq
    have h1 : α ≤ max α (1 - α) := le_max_left _ _
    have h2 : 1 - α ≤ max α (1 - α) := le_max_right _ _
    linarith
  · intro hα
    rw [hα]
    norm_num

/-- **`G1` Blinding Bridge Constant Floor at `α = 1/2` (`Theorem 2.1(3)`):**
At `α = 1/2`, balancing `2β` against `1 / (2β)` forces `max (2β) (1 / (2β)) ≥ 1`
for every `β > 0`. -/
theorem hsign_g1_blinding_bridge_const_floor
    (β : ℝ) (hβ : 0 < β) :
    (1 : ℝ) ≤ max (2 * β) (1 / (2 * β)) := by
  by_cases h : (1 : ℝ) ≤ 2 * β
  · exact le_trans h (le_max_left _ _)
  · push Not at h
    have h2β : 0 < 2 * β := by linarith
    have hinv : (1 : ℝ) ≤ 1 / (2 * β) := by
      rw [le_div_iff₀ h2β]
      linarith
    exact le_trans hinv (le_max_right _ _)

/-- **Unique Constant Optimum `β* = 1/2` (`Theorem 2.1(3)`):**
For `β > 0`, `max (2β) (1 / (2β)) = 1` if and only if `β = 1/2`. -/
theorem hsign_g1_blinding_bridge_const_eq_iff
    (β : ℝ) (hβ : 0 < β) :
    max (2 * β) (1 / (2 * β)) = 1 ↔ β = (1 : ℝ) / 2 := by
  constructor
  · intro heq
    have h1 : 2 * β ≤ 1 := by
      have := le_max_left (2 * β) (1 / (2 * β))
      linarith
    have h2 : 1 / (2 * β) ≤ 1 := by
      have := le_max_right (2 * β) (1 / (2 * β))
      linarith
    have h2β : 0 < 2 * β := by linarith
    rw [div_le_iff₀ h2β] at h2
    linarith
  · intro hβeq
    rw [hβeq]
    norm_num

/-- **Exact `L_N[1/2, 1]` `G1` Blinding Bridge Floor (`Theorem 2.1(3)`):**
For every `α ∈ ℝ` and `β > 0`, either the dominant subexponential exponent strictly
exceeds `1/2` (`1/2 < max α (1 - α)`), or `α = 1/2` and the dominant constant satisfies
`1 ≤ max (2β) ((1 - α) / β)` — sealing all `G1` blinding bridges at `L_N[1/2, 1]`. -/
theorem hsign_g1_blinding_bridge_L_half_one_floor
    (α β : ℝ) (hβ : 0 < β) :
    ((1 : ℝ) / 2 < max α (1 - α)) ∨
      (α = (1 : ℝ) / 2 ∧ (1 : ℝ) ≤ max (2 * β) ((1 - α) / β)) := by
  have hge := hsign_g1_blinding_bridge_alpha_floor α
  rcases lt_or_eq_of_le hge with hlt | heq
  · exact Or.inl hlt
  · right
    have hα : α = (1 : ℝ) / 2 :=
      (hsign_g1_blinding_bridge_alpha_eq_iff α).mp heq.symm
    refine ⟨hα, ?_⟩
    rw [hα]
    have hrew : (1 - (1 : ℝ) / 2) / β = 1 / (2 * β) := by
      have hne : β ≠ 0 := ne_of_gt hβ
      field_simp [hne]
      ring
    rw [hrew]
    exact hsign_g1_blinding_bridge_const_floor β hβ

end Classiquant.Walls.SexTNFSAndHSign
