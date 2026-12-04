import Mathlib.Data.Nat.Prime.Basic
import Mathlib.Tactic
import «19_ExtECDLP_Axioms»

/-!
# ClassiQuant Folder `20` — Quartic `GLS` Genus-`4` Descent & Klein `K_r` Algebra

Unconditional (zero-heuristic, literature-axiom-only) formalizations of:
1. Kani–Recillas genus-`4` canonical `(2,3)` descent for ordinary quartic `GLS` curves over `𝔽_{p^4}`.
2. Twisted-Edwards even group order (`2 ∣ #E(𝔽_{p^m})`) via rational `2`-torsion.
3. Exact Bézout degree reductions comparing the Weyl `D_r` and Klein `K_r` `2`-torsion invariant
   Macaulay rings against the unreduced Semaev degree `2^{r(r-1)}`, together with concrete
   Bézout degree and Koszul regularity evaluations for `r = 3, 4, 5`.
-/

namespace Classiquant.ExtECDLP.Collapses.DescentAndKleinAlgebra

open Classiquant.ExtECDLP.Axioms

/-- Every ordinary quartic `GLS` elliptic curve `E' / 𝔽_{p^4}` (`p ≥ 5` prime) unconditionally
descends to a smooth genus-`4` curve `C / 𝔽_p` whose Jacobian is `𝔽_p`-isogenous to
`Res_{𝔽_{p^4}/𝔽_p}(E')`. -/
theorem kani_recillas_quartic_gls_genus4
    (p : ℕ) (hp : Nat.Prime p) (hp5 : 5 ≤ p)
    (E' : AXIOM_QuarticGLSCurve p) :
    ∃ C : AXIOM_SmoothCurve p 4, AXIOM_IsogenousToQuarticGLSWeilRes E' C :=
  AXIOM_kani_recillas_quartic_gls_genus4_descent p hp hp5 E'

/-- Every Twisted-Edwards elliptic curve over `𝔽_{p^m}` (`p ≥ 5` prime, `m ≥ 1`) has even group
order due to its rational `2`-torsion point `T_1 = (0, -1)`. -/
theorem twisted_edwards_even_order
    (p m : ℕ) (hp : Nat.Prime p) (hp5 : 5 ≤ p) (hm : 1 ≤ m)
    (E : AXIOM_TwistedEdwardsCurve p m) :
    2 ∣ AXIOM_twistedEdwardsGroupOrder E :=
  AXIOM_bbjlp_twisted_edwards_two_torsion p m hp hp5 hm E

/-- Exact Bézout degree comparison between the Klein `K_r` (`V_4`-invariant) and Weyl `D_r`
(`ℤ/2ℤ`-invariant) Semaev summation rings in coprime characteristic (`p > r ≥ 3`, `p ≥ 5` prime):
- `deg(K_r) = 2^{(r-1)(r-2)}`
- `deg(D_r) = 2^{(r-1)^2}`
- `deg(K_r) * 2^{r-1} = deg(D_r)`
- `deg(K_r) * 4^{r-1} = 2^{r(r-1)}` -/
theorem klein_vs_weyl_bezout_reduction
    (p r : ℕ) (hp : Nat.Prime p) (hp5 : 5 ≤ p) (hr : 3 ≤ r) (hpr : r < p)
    (R_D : AXIOM_DrInvariantRing p r)
    (R_K : AXIOM_KrInvariantRing p r) :
    AXIOM_krBezoutDegree R_K = 2 ^ ((r - 1) * (r - 2)) ∧
    AXIOM_drBezoutDegree R_D = 2 ^ ((r - 1) ^ 2) ∧
    AXIOM_drWeightedReg R_D = 2 * (r * 2 ^ (r - 2) - r + 1) ∧
    AXIOM_krBezoutDegree R_K * 2 ^ (r - 1) = AXIOM_drBezoutDegree R_D ∧
    AXIOM_krBezoutDegree R_K * 4 ^ (r - 1) = 2 ^ (r * (r - 1)) := by
  have hK := (AXIOM_hochster_eagon_fghr_Kr p r hp hp5 hr hpr R_K).1
  obtain ⟨hD, hDreg⟩ := AXIOM_hochster_eagon_fghr_Dr p r hp hp5 (by omega) hpr R_D
  refine ⟨hK, hD, hDreg, ?_, ?_⟩
  · rw [hK, hD, ← pow_add]
    congr 1
    obtain ⟨k, hk⟩ := Nat.exists_eq_add_of_le hr
    have h1 : r - 1 = k + 2 := by omega
    have h2 : r - 2 = k + 1 := by omega
    rw [h1, h2]
    ring
  · rw [hK]
    have h4 : (4 : ℕ) ^ (r - 1) = 2 ^ (2 * (r - 1)) := by
      rw [show (4 : ℕ) = 2 ^ 2 by norm_num, ← pow_mul]
    rw [h4, ← pow_add]
    congr 1
    obtain ⟨k, hk⟩ := Nat.exists_eq_add_of_le hr
    have h1 : r - 1 = k + 2 := by omega
    have h2 : r - 2 = k + 1 := by omega
    rw [h1, h2, hk]
    ring

/-- Concrete Klein `K_3` Bézout degree (`4`) and Koszul regularity (`3`) for prime `p ≥ 5`. -/
theorem klein_concrete_bezout_r3
    (p : ℕ) (hp : Nat.Prime p) (hp5 : 5 ≤ p)
    (R_K : AXIOM_KrInvariantRing p 3) :
    AXIOM_krBezoutDegree R_K = 4 ∧ AXIOM_krReg R_K = 3 := by
  have h := AXIOM_hochster_eagon_fghr_Kr p 3 hp hp5 (by omega) (by omega) R_K
  norm_num at h
  exact h

/-- Concrete Klein `K_4` Bézout degree (`64`) and Koszul regularity (`11`) for prime `p ≥ 5`. -/
theorem klein_concrete_bezout_r4
    (p : ℕ) (hp : Nat.Prime p) (hp5 : 5 ≤ p)
    (R_K : AXIOM_KrInvariantRing p 4) :
    AXIOM_krBezoutDegree R_K = 64 ∧ AXIOM_krReg R_K = 11 := by
  have h := AXIOM_hochster_eagon_fghr_Kr p 4 hp hp5 (by omega) (by omega) R_K
  norm_num at h
  exact h

/-- Concrete Klein `K_5` Bézout degree (`4096`) and Koszul regularity (`33`) for prime `p > 5`. -/
theorem klein_concrete_bezout_r5
    (p : ℕ) (hp : Nat.Prime p) (hp5 : 5 < p)
    (R_K : AXIOM_KrInvariantRing p 5) :
    AXIOM_krBezoutDegree R_K = 4096 ∧ AXIOM_krReg R_K = 33 := by
  have h := AXIOM_hochster_eagon_fghr_Kr p 5 hp (by omega) (by omega) hp5 R_K
  norm_num at h
  exact h

end Classiquant.ExtECDLP.Collapses.DescentAndKleinAlgebra
