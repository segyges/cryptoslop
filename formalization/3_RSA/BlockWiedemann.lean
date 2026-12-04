import «1_RSA_Axioms»
import Mathlib.Analysis.Real.Sqrt
import Mathlib.Tactic

/-!
# ClassiQuant Folder `3_RSA` — Asymmetric Block Wiedemann (`BlockWiedemann`)

Formalizes the exact XOR-cost constant `cBW m n k = 1 + n / m + k / n` for Asymmetric
Block Wiedemann over `𝔽₂`, its AM–GM lower bound and attainment at `n = √(m k)`,
concrete parameter evaluations (`(256, 64, 1)`, `(512, 256, 64)`, `(2048, 512, 64)` with
row weight `w = 200`), and the combined Coppersmith–Kaltofen–Thomé generator existence
and `lingen` bit-complexity theorem on `AXIOM_thomeLingenBitOps` (zero heuristics).
-/

namespace Classiquant.RSA.BlockWiedemann

open Classiquant.RSA.Axioms

/-- The Asymmetric Block Wiedemann Krylov/evaluation multiplier `c_BW(m, n, k) = 1 + n/m + k/n`. -/
noncomputable def cBW (m n k : ℝ) : ℝ := 1 + n / m + k / n

/-- Total bit-operation (XOR) cost `c_BW(m, n, k) * N_filt^2 * w` for Block Wiedemann
on a filtered `N_filt × N_filt` matrix of average row weight `w`. -/
noncomputable def bwXorCost (m n k Nfilt w : ℝ) : ℝ := cBW m n k * Nfilt ^ 2 * w

/-- **AM–GM Lower Bound:** For `m > 0`, `n > 0`, `k ≥ 0`,
`1 + 2 √(k / m) ≤ cBW m n k`. -/
theorem cBW_am_gm_lower_bound {m n k : ℝ} (hm : 0 < m) (hn : 0 < n) (hk : 0 ≤ k) :
    1 + 2 * Real.sqrt (k / m) ≤ cBW m n k := by
  have hnm_nonneg : 0 ≤ n / m := div_nonneg hn.le hm.le
  have hkn_nonneg : 0 ≤ k / n := div_nonneg hk hn.le
  have hsq : 0 ≤ (Real.sqrt (n / m) - Real.sqrt (k / n)) ^ 2 := sq_nonneg _
  have h1 : (Real.sqrt (n / m)) ^ 2 = n / m := Real.sq_sqrt hnm_nonneg
  have h2 : (Real.sqrt (k / n)) ^ 2 = k / n := Real.sq_sqrt hkn_nonneg
  have hmul : (n / m) * (k / n) = k / m := by
    rw [eq_div_iff hm.ne']
    calc
      n / m * (k / n) * m = (n / m * m) * (k / n) := by ring
      _ = n * (k / n) := by rw [div_mul_cancel₀ _ hm.ne']
      _ = k / n * n := by ring
      _ = k := by rw [div_mul_cancel₀ _ hn.ne']
  have hprod : Real.sqrt (n / m) * Real.sqrt (k / n) = Real.sqrt (k / m) := by
    rw [← Real.sqrt_mul hnm_nonneg, hmul]
  have hexpand :
      (Real.sqrt (n / m) - Real.sqrt (k / n)) ^ 2 =
        n / m + k / n - 2 * Real.sqrt (k / m) := by
    calc
      (Real.sqrt (n / m) - Real.sqrt (k / n)) ^ 2
          = (Real.sqrt (n / m)) ^ 2 + (Real.sqrt (k / n)) ^ 2 -
              2 * (Real.sqrt (n / m) * Real.sqrt (k / n)) := by ring
      _ = n / m + k / n - 2 * Real.sqrt (k / m) := by rw [h1, h2, hprod]
  unfold cBW
  linarith

/-- **AM–GM Attainment:** For `m > 0`, `k > 0`, the lower bound is attained at `n = √(m * k)`. -/
theorem cBW_am_gm_attained {m k : ℝ} (hm : 0 < m) (hk : 0 < k) :
    cBW m (Real.sqrt (m * k)) k = 1 + 2 * Real.sqrt (k / m) := by
  have hsm : Real.sqrt m ≠ 0 := (Real.sqrt_pos.mpr hm).ne'
  have hsmk : Real.sqrt (m * k) ≠ 0 := (Real.sqrt_pos.mpr (mul_pos hm hk)).ne'
  have hterm1 : Real.sqrt (m * k) / m = Real.sqrt (k / m) := by
    rw [div_eq_iff hm.ne', Real.sqrt_mul hm.le, Real.sqrt_div hk.le]
    calc
      Real.sqrt m * Real.sqrt k
          = Real.sqrt k / Real.sqrt m * (Real.sqrt m * Real.sqrt m) := by
              rw [← mul_assoc, div_mul_cancel₀ _ hsm, mul_comm]
      _ = Real.sqrt k / Real.sqrt m * m := by
              rw [Real.mul_self_sqrt hm.le]
  have hterm2 : k / Real.sqrt (m * k) = Real.sqrt (k / m) := by
    rw [div_eq_iff hsmk, Real.sqrt_mul hm.le, Real.sqrt_div hk.le]
    calc
      k = Real.sqrt k * Real.sqrt k := (Real.mul_self_sqrt hk.le).symm
      _ = Real.sqrt k / Real.sqrt m * Real.sqrt m * Real.sqrt k := by
            rw [div_mul_cancel₀ _ hsm]
      _ = Real.sqrt k / Real.sqrt m * (Real.sqrt m * Real.sqrt k) := by
            rw [mul_assoc]
  unfold cBW
  rw [hterm1, hterm2]
  ring

theorem cBW_256_64_1 : cBW 256 64 1 = 81 / 64 := by
  unfold cBW
  norm_num

theorem cBW_512_256_64 : cBW 512 256 64 = 7 / 4 := by
  unfold cBW
  norm_num

theorem cBW_2048_512_64 : cBW 2048 512 64 = 11 / 8 := by
  unfold cBW
  norm_num

theorem bwXorCost_2048_512_64_w200 (Nfilt : ℝ) :
    bwXorCost 2048 512 64 Nfilt 200 = 275 * Nfilt ^ 2 := by
  unfold bwXorCost
  rw [cBW_2048_512_64]
  ring

/-- Combined Coppersmith–Kaltofen minimal generator existence and Thomé `lingen` bit-complexity
on `AXIOM_thomeLingenBitOps p` for Asymmetric Block Wiedemann over `𝔽₂`. -/
theorem bw_generator_and_lingen
    (p : BlockWiedemannParams)
    (M : Matrix (Fin p.N) (Fin p.N) (ZMod 2))
    (X : Matrix (Fin p.N) (Fin p.m) (ZMod 2))
    (Y : Matrix (Fin p.N) (Fin p.n) (ZMod 2)) :
    (∃ (D : ℕ) (f : Fin (D + 1) → (Fin p.n → ZMod 2)),
      D ≤ (p.N + p.n - 1) / p.n ∧
      (∃ j : Fin (D + 1), f j ≠ 0) ∧
      (∀ i : ℕ,
        (∑ j : Fin (D + 1), (X.transpose * (M ^ (i + j.val)) * Y).mulVec (f j)) = 0)) ∧
    (∃ C : ℝ, 0 < C ∧
      0 ≤ AXIOM_thomeLingenBitOps p ∧
      AXIOM_thomeLingenBitOps p ≤
        C * (p.m : ℝ) * ((p.m : ℝ) + (p.n : ℝ)) * (p.N : ℝ) *
          (Real.logb 2 ((p.N : ℝ) + 2)) ^ 2) := by
  constructor
  · exact AXIOM_coppersmith_kaltofen_block_wiedemann_generator p M X Y
  · obtain ⟨C, hC, hT⟩ := AXIOM_thome_lingen_bit_complexity
    exact ⟨C, hC, hT p⟩

end Classiquant.RSA.BlockWiedemann
