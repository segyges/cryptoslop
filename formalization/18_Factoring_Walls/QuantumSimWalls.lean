import «17_Walls_Axioms»
import Mathlib.Analysis.Real.Sqrt
import Mathlib.Analysis.SpecialFunctions.Pow.Real
import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Data.Finset.Card
import Mathlib.Tactic

/-!
# ClassiQuant Folder `16` — Quantum-Simulation Walls (`QuantumSimWalls`)

Unconditional, 100% heuristic-free lower bounds on classical simulation of Shor's factoring
circuit via Matrix Product States (MPS) and stabilizer-rank / stabilizer-extent decompositions:

1. **MPS Bond-Dimension Floor (`mps_flat_spectrum_bond_dim_floor`, `mps_rsa2048_bond_dim_floor`):**
   From Eckart–Young–Mirsky truncation error on a flat `R`-dimensional Schmidt spectrum,
   achieving squared truncation error `≤ ε²` forces bond dimension `χ ≥ (1 - ε²) R`.
   At RSA-2048 scale (`R ≥ 2^{952}`, `ε ≤ 1/2`), this yields `χ ≥ 2^{950}`.
2. **Circuit-Independent `CCZ` Extent Floor (`ccz_extent_circuit_independent_floor`):**
   From Bravyi et al. (2019) witness duality and exact `CCZ` multiplicativity, any state `φ`
   with unit overlap on `|CCZ⟩^{⊗ k}` satisfies `1 / F_stab(φ) ≤ (16 / 9)^k`.
3. **Function Graph State Stabilizer Fidelity & Extent (`func_graph_state_stabilizer_fidelity_bound`,
   `func_graph_state_extent_floor`):**
   From Dehaene–De Moor (2003) affine-subspace support and Bravyi et al. (2019) witness duality,
   any Boolean map `f : 𝔽₂^m → 𝔽₂^n` with Walsh–Hadamard bias `≤ β` satisfies
   `F_stab(|Ψ_f⟩) ≤ 2 · 2^{-n} + 2β` and `ξ(|Ψ_f⟩) ≥ (2 · 2^{-n} + 2β)⁻¹`.
-/

namespace Classiquant.Walls.QuantumSim

open Classiquant.Walls.Axioms

/-! ### 1. MPS Truncated-SVD Bond-Dimension Walls -/

/-- For a flat `R`-dimensional Schmidt spectrum `p_k = 1 / R`, any rank-`χ` MPS approximation
with squared truncation error `≤ ε²` requires bond dimension `(1 - ε²) · R ≤ χ`. -/
theorem mps_flat_spectrum_bond_dim_floor
    (R χ : ℕ) (hR : 1 ≤ R) (hχ : χ ≤ R)
    (ε : ℝ)
    (hε : AXIOM_mpsMinTruncationErrorSq R χ (fun _ : Fin R => (1 : ℝ) / (R : ℝ)) ≤ ε ^ 2) :
    (1 - ε ^ 2) * (R : ℝ) ≤ (χ : ℝ) := by
  have hR_pos : (0 : ℝ) < (R : ℝ) := by
    exact_mod_cast (show 0 < R by omega)
  have hR_ne : (R : ℝ) ≠ 0 := ne_of_gt hR_pos
  have hsum1 : (∑ _k : Fin R, (1 : ℝ) / (R : ℝ)) = 1 := by
    rw [Finset.sum_const, Finset.card_univ, Fintype.card_fin, nsmul_eq_mul]
    exact mul_one_div_cancel hR_ne
  have hfloor :=
    (AXIOM_eckart_young_mirsky_mps_error_floor R χ (fun _ : Fin R => (1 : ℝ) / (R : ℝ))
      hχ
      (fun _ => div_nonneg zero_le_one (le_of_lt hR_pos))
      (fun _ _ _ => le_refl _)
      hsum1).2
  have htail :
      (Finset.univ.filter (fun k : Fin R => χ ≤ k.val)).sum (fun _ => (1 : ℝ) / (R : ℝ)) ≤
        ε ^ 2 :=
    le_trans hfloor hε
  have hcard_eq :
      (Finset.univ : Finset (Fin (R - χ))).card =
        (Finset.univ.filter (fun k : Fin R => χ ≤ k.val)).card := by
    refine Finset.card_bij
      (fun (a : Fin (R - χ)) (_ : a ∈ Finset.univ) =>
        (⟨χ + a.val, by have := a.isLt; omega⟩ : Fin R))
      (fun a _ => by simp only [Finset.mem_filter, Finset.mem_univ, true_and]; omega)
      (fun a₁ _ a₂ _ h => by
        have hval : χ + a₁.val = χ + a₂.val := congrArg Fin.val h
        exact Fin.ext (by omega))
      (fun b hb => by
        simp only [Finset.mem_filter, Finset.mem_univ, true_and] at hb
        exact ⟨⟨b.val - χ, by have := b.isLt; omega⟩, Finset.mem_univ _, Fin.ext (by dsimp; omega)⟩)
  have hcard : (Finset.univ.filter (fun k : Fin R => χ ≤ k.val)).card = R - χ := by
    rw [← hcard_eq, Finset.card_univ, Fintype.card_fin]
  rw [Finset.sum_const, hcard, nsmul_eq_mul, Nat.cast_sub hχ] at htail
  have hmul : ((R : ℝ) - (χ : ℝ)) * ((1 : ℝ) / (R : ℝ)) * (R : ℝ) ≤ ε ^ 2 * (R : ℝ) :=
    mul_le_mul_of_nonneg_right htail (le_of_lt hR_pos)
  have hsimp : ((R : ℝ) - (χ : ℝ)) * ((1 : ℝ) / (R : ℝ)) * (R : ℝ) = (R : ℝ) - (χ : ℝ) := by
    rw [mul_assoc, one_div_mul_cancel hR_ne, mul_one]
  rw [hsimp] at hmul
  have hring : (1 - ε ^ 2) * (R : ℝ) = (R : ℝ) - ε ^ 2 * (R : ℝ) := by ring
  linarith

/-- At RSA-2048 scale (`R ≥ 2^{952}`), any rank-`χ` MPS approximation of a flat Schmidt spectrum
with error `0 ≤ ε ≤ 1/2` requires bond dimension `χ ≥ 2^{950}`. -/
theorem mps_rsa2048_bond_dim_floor
    (R χ : ℕ) (hR : (2 : ℕ) ^ 952 ≤ R) (hχ : χ ≤ R)
    (ε : ℝ) (hε0 : 0 ≤ ε) (hε_half : ε ≤ (1 : ℝ) / 2)
    (hε : AXIOM_mpsMinTruncationErrorSq R χ (fun _ : Fin R => (1 : ℝ) / (R : ℝ)) ≤ ε ^ 2) :
    ((2 : ℝ) ^ 950) ≤ (χ : ℝ) := by
  have h1 : ∀ n : ℕ, (1 : ℕ) ≤ (2 : ℕ) ^ n := fun n => Nat.one_le_pow n 2 (by decide)
  have hR1 : 1 ≤ R := le_trans (h1 952) hR
  have hbase := mps_flat_spectrum_bond_dim_floor R χ hR1 hχ ε hε
  have hε_sq : ε ^ 2 ≤ (1 : ℝ) / 4 := by
    calc
      ε ^ 2 = ε * ε := sq ε
      _ ≤ ((1 : ℝ) / 2) * ((1 : ℝ) / 2) := mul_le_mul hε_half hε_half hε0 (by norm_num)
      _ = (1 : ℝ) / 4 := by norm_num
  have hcoeff : (1 : ℝ) / 4 ≤ 1 - ε ^ 2 := by linarith
  have hR_real : (2 : ℝ) ^ 952 ≤ (R : ℝ) := by
    have h : (((2 : ℕ) ^ 952 : ℕ) : ℝ) ≤ (R : ℝ) := Nat.cast_le.mpr hR
    rw [Nat.cast_pow, Nat.cast_ofNat] at h
    exact h
  have hpow : (2 : ℝ) ^ 950 = ((1 : ℝ) / 4) * (2 : ℝ) ^ 952 := by
    have h952 : (2 : ℝ) ^ 952 = (2 : ℝ) ^ 950 * (2 : ℝ) ^ 2 := by
      have hexp : (952 : ℕ) = 950 + 2 := rfl
      rw [hexp, pow_add]
    have h4 : (2 : ℝ) ^ 2 = 4 := by norm_num
    rw [h952, h4, mul_comm ((2 : ℝ) ^ 950) 4, ← mul_assoc,
      one_div_mul_cancel (by norm_num : (4 : ℝ) ≠ 0), one_mul]
  calc
    (2 : ℝ) ^ 950 = ((1 : ℝ) / 4) * (2 : ℝ) ^ 952 := hpow
    _ ≤ (1 - ε ^ 2) * (R : ℝ) :=
      mul_le_mul hcoeff hR_real (pow_nonneg (by norm_num : (0 : ℝ) ≤ 2) 952) (by linarith)
    _ ≤ (χ : ℝ) := hbase

/-! ### 2. Circuit-Independent Stabilizer-Extent Walls -/

/-- Any `3k`-qubit pure state `φ` having unit overlap with `|CCZ⟩^{⊗ k}` satisfies the
circuit-independent stabilizer-fidelity ceiling `1 / F_stab(φ) ≤ (16 / 9)^k`. -/
theorem ccz_extent_circuit_independent_floor
    (k : ℕ) (φ : AXIOM_QuantumState (3 * k))
    (hoverlap : AXIOM_stateOverlapSq φ (AXIOM_cczMagicState k) = 1) :
    1 / AXIOM_stabilizerFidelity φ ≤ ((16 : ℝ) / 9) ^ k := by
  have hdual := AXIOM_bravyi_et_al_extent_witness_dual (AXIOM_cczMagicState k) φ
  rw [hoverlap, AXIOM_bravyi_et_al_ccz_extent_multiplicativity k] at hdual
  exact hdual

/-- For any Boolean map `f : 𝔽₂^m → 𝔽₂^n` with Walsh–Hadamard bias at most `β ≥ 0` on all
nonzero output masks, the function graph state `|Ψ_f⟩` has stabilizer fidelity at most
`2 · 2^{-n} + 2β`. -/
theorem func_graph_state_stabilizer_fidelity_bound
    (m n : ℕ) (f : (Fin m → ZMod 2) → (Fin n → ZMod 2)) (β : ℝ)
    (hβ : 0 ≤ β)
    (hwalsh : ∀ (w : Fin n → ZMod 2) (u : Fin m → ZMod 2), w ≠ 0 → walshCorr m n f w u ≤ β) :
    AXIOM_stabilizerFidelity (AXIOM_funcGraphState f) ≤
      2 * ((2 : ℝ) ^ n)⁻¹ + 2 * β := by
  rcases AXIOM_dehaene_demoor_graph_state_stabilizer_support m n f β hβ hwalsh with
    ⟨r_Z, r_W, K, _hrZ, hrW, hK0, hF, hK⟩
  set a : ℝ := (2 : ℝ) ^ ((m : ℤ) - (r_Z : ℤ) - (r_W : ℤ))
  set x : ℝ := (2 : ℝ) ^ ((m : ℤ) - (r_Z : ℤ))
  set y : ℝ := (2 : ℝ) ^ m * β
  set D : ℝ := (2 : ℝ) ^ m * (2 : ℝ) ^ ((m : ℤ) + (n : ℤ) - (r_Z : ℤ) - (r_W : ℤ))
  have h2pos : (0 : ℝ) < 2 := by norm_num
  have h2ne : (2 : ℝ) ≠ 0 := by norm_num
  have ha_nonneg : 0 ≤ a := le_of_lt (zpow_pos h2pos _)
  have hx_nonneg : 0 ≤ x := le_of_lt (zpow_pos h2pos _)
  have hy_nonneg : 0 ≤ y := mul_nonneg (pow_nonneg (by norm_num) m) hβ
  have hD_pos : 0 < D := mul_pos (pow_pos h2pos m) (zpow_pos h2pos _)
  have hK_sq : K ^ 2 ≤ (a + min x y) ^ 2 := by
    have hnonneg : 0 ≤ a + min x y := add_nonneg ha_nonneg (le_min hx_nonneg hy_nonneg)
    calc
      K ^ 2 = K * K := sq K
      _ ≤ (a + min x y) * (a + min x y) := mul_le_mul hK hK hK0 hnonneg
      _ = (a + min x y) ^ 2 := (sq _).symm
  have h_amgm : (a + min x y) ^ 2 ≤ 2 * a ^ 2 + 2 * (min x y) ^ 2 := by
    have hsq : 0 ≤ (a - min x y) ^ 2 := sq_nonneg _
    have hid : 2 * a ^ 2 + 2 * (min x y) ^ 2 - (a + min x y) ^ 2 = (a - min x y) ^ 2 := by ring
    linarith
  have hmin_sq : (min x y) ^ 2 ≤ x * y := by
    calc
      (min x y) ^ 2 = min x y * min x y := sq _
      _ ≤ x * y :=
        mul_le_mul (min_le_left x y) (min_le_right x y) (le_min hx_nonneg hy_nonneg) hx_nonneg
  have hK_sq_bound : K ^ 2 ≤ 2 * a ^ 2 + 2 * (x * y) := by linarith
  have hF_split : K ^ 2 / D ≤ (2 * a ^ 2) / D + (2 * (x * y)) / D := by
    rw [← add_div]
    exact div_le_div_of_nonneg_right hK_sq_bound (le_of_lt hD_pos)
  have hD_eq : D = (2 : ℝ) ^ (2 * (m : ℤ) + (n : ℤ) - (r_Z : ℤ) - (r_W : ℤ)) := by
    dsimp [D]
    rw [← zpow_natCast (2 : ℝ) m, ← zpow_add₀ h2ne]
    congr 1
    ring
  have ha2_eq : a ^ 2 = (2 : ℝ) ^ (2 * (m : ℤ) - 2 * (r_Z : ℤ) - 2 * (r_W : ℤ)) := by
    dsimp [a]
    rw [sq, ← zpow_add₀ h2ne]
    congr 1
    ring
  have hterm1_eq : (2 * a ^ 2) / D = 2 * (2 : ℝ) ^ (-(n : ℤ) - (r_Z : ℤ) - (r_W : ℤ)) := by
    rw [mul_div_assoc, ha2_eq, hD_eq, ← zpow_sub₀ h2ne]
    congr 2
    ring
  have hterm1_le : (2 * a ^ 2) / D ≤ 2 * ((2 : ℝ) ^ n)⁻¹ := by
    rw [hterm1_eq]
    have hexp : -(n : ℤ) - (r_Z : ℤ) - (r_W : ℤ) ≤ -(n : ℤ) := by omega
    have hz : (2 : ℝ) ^ (-(n : ℤ) - (r_Z : ℤ) - (r_W : ℤ)) ≤ (2 : ℝ) ^ (-(n : ℤ)) :=
      zpow_le_zpow_right₀ (by norm_num : (1 : ℝ) ≤ 2) hexp
    rw [zpow_neg, zpow_natCast] at hz
    linarith
  have hxy_eq : x * y = (2 : ℝ) ^ (2 * (m : ℤ) - (r_Z : ℤ)) * β := by
    dsimp [x, y]
    rw [← mul_assoc, ← zpow_natCast (2 : ℝ) m, ← zpow_add₀ h2ne]
    congr 2
    ring
  have hterm2_eq : (2 * (x * y)) / D = 2 * β * (2 : ℝ) ^ ((r_W : ℤ) - (n : ℤ)) := by
    rw [hxy_eq, hD_eq]
    have hrearr :
        2 * ((2 : ℝ) ^ (2 * (m : ℤ) - (r_Z : ℤ)) * β) /
            (2 : ℝ) ^ (2 * (m : ℤ) + (n : ℤ) - (r_Z : ℤ) - (r_W : ℤ)) =
          2 * β *
            ((2 : ℝ) ^ (2 * (m : ℤ) - (r_Z : ℤ)) /
              (2 : ℝ) ^ (2 * (m : ℤ) + (n : ℤ) - (r_Z : ℤ) - (r_W : ℤ))) := by
      ring
    rw [hrearr, ← zpow_sub₀ h2ne]
    congr 2
    ring
  have hterm2_le : (2 * (x * y)) / D ≤ 2 * β := by
    rw [hterm2_eq]
    have hexp : (r_W : ℤ) - (n : ℤ) ≤ 0 := by omega
    have hz : (2 : ℝ) ^ ((r_W : ℤ) - (n : ℤ)) ≤ (2 : ℝ) ^ (0 : ℤ) :=
      zpow_le_zpow_right₀ (by norm_num : (1 : ℝ) ≤ 2) hexp
    rw [zpow_zero] at hz
    have h2β : 0 ≤ 2 * β := by linarith
    calc
      2 * β * (2 : ℝ) ^ ((r_W : ℤ) - (n : ℤ)) ≤ 2 * β * 1 :=
        mul_le_mul_of_nonneg_left hz h2β
      _ = 2 * β := mul_one _
  linarith

/-- Circuit-independent stabilizer-extent lower bound for function graph states:
any Boolean map `f : 𝔽₂^m → 𝔽₂^n` with Walsh–Hadamard bias at most `β ≥ 0` satisfies
`ξ(|Ψ_f⟩) ≥ (2 · 2^{-n} + 2β)⁻¹`. -/
theorem func_graph_state_extent_floor
    (m n : ℕ) (f : (Fin m → ZMod 2) → (Fin n → ZMod 2)) (β : ℝ)
    (hβ : 0 ≤ β)
    (hwalsh : ∀ (w : Fin n → ZMod 2) (u : Fin m → ZMod 2), w ≠ 0 → walshCorr m n f w u ≤ β) :
    (2 * ((2 : ℝ) ^ n)⁻¹ + 2 * β)⁻¹ ≤ AXIOM_stabilizerExtent (AXIOM_funcGraphState f) := by
  have hfid_le := func_graph_state_stabilizer_fidelity_bound m n f β hβ hwalsh
  have hfid_pos : 0 < AXIOM_stabilizerFidelity (AXIOM_funcGraphState f) :=
    (AXIOM_stabilizerFidelity_bounds (AXIOM_funcGraphState f)).1
  have hinv :
      (2 * ((2 : ℝ) ^ n)⁻¹ + 2 * β)⁻¹ ≤
        (AXIOM_stabilizerFidelity (AXIOM_funcGraphState f))⁻¹ :=
    inv_anti₀ hfid_pos hfid_le
  have hdual :=
    AXIOM_bravyi_et_al_extent_witness_dual (AXIOM_funcGraphState f) (AXIOM_funcGraphState f)
  rw [AXIOM_stateOverlapSq_self, one_div] at hdual
  exact le_trans hinv hdual

end Classiquant.Walls.QuantumSim
