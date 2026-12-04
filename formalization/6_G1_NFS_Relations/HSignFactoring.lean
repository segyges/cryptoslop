import «3_RSA».FactoringReduction
import «5_G1_NFS_Heuristics»
import Mathlib.Data.ZMod.Basic
import Mathlib.Data.Int.ModEq
import Mathlib.Tactic

/-!
# Congruence-of-Squares Splitting & Kernel Density from `H_sign` (`«6_G1_NFS_Relations».HSignFactoring`)

Bridges the explicitly flagged `H_sign` heuristic in `«5_G1_NFS_Heuristics»`
(Branch `36`, Theorem 2.2(1)) to the unconditional congruence-of-squares factoring reduction
in `«3_RSA».FactoringReduction`:

1. `nontrivial_zmod_square_congruence_splits`: Lifts a non-trivial congruence of squares
   `x ^ 2 = y ^ 2` with `x ≠ y` and `x ≠ -y` in `ZMod N` (for `1 < N`) to `ℤ`, invoking
   `Classiquant.RSA.FactoringReduction.congruence_of_squares_factor` to obtain a non-trivial
   divisor `d` of `N` (`1 < d ∧ d < N ∧ d ∣ N`).
2. `h_sign_kernel_congruence_and_density`: Exercises all guarantees of `HSignKernelWitness`:
   every kernel vector `v ∈ 𝔽₂^k` satisfies `(X v)^2 = (Y v)^2`, at least half (`≥ 2^{k-1}`) of
   all `2^k` kernel vectors yield a non-trivial congruence of squares, and every such vector
   splits `N` into a non-trivial factor `1 < d < N`.
3. `h_sign_yields_nontrivial_factor`: Extracts a non-trivial divisor `1 < d < N` with `d ∣ N`.
-/

namespace Classiquant.G1NFS.HSignFactoring

open Classiquant.G1NFS.Heuristics

/-- A non-trivial congruence of squares `(x, y)` in `ZMod N` (`x ^ 2 = y ^ 2`, `x ≠ y`, `x ≠ -y`)
for `1 < N` yields a non-trivial divisor `d` of `N` (`1 < d ∧ d < N ∧ d ∣ N`). -/
theorem nontrivial_zmod_square_congruence_splits {N : ℕ}
    (hN : 1 < N)
    {x y : ZMod N}
    (hxy : IsNontrivialSquareCongruence N x y) :
    ∃ d : ℕ, 1 < d ∧ d < N ∧ d ∣ N := by
  have : NeZero N := ⟨by omega⟩
  let a : ℤ := (x.val : ℤ)
  let b : ℤ := (y.val : ℤ)
  have ha : (a : ZMod N) = x := by
    dsimp [a]
    rw [Int.cast_natCast, ZMod.natCast_zmod_val]
  have hb : (b : ZMod N) = y := by
    dsimp [b]
    rw [Int.cast_natCast, ZMod.natCast_zmod_val]
  have hsq : a ^ 2 ≡ b ^ 2 [ZMOD (N : ℤ)] := by
    apply (ZMod.intCast_eq_intCast_iff (a ^ 2) (b ^ 2) N).mp
    rw [Int.cast_pow, Int.cast_pow, ha, hb]
    exact hxy.1
  have hsub : ¬((N : ℤ) ∣ a - b) := by
    intro hdvd
    have h0 : ((a - b : ℤ) : ZMod N) = 0 :=
      (ZMod.intCast_zmod_eq_zero_iff_dvd (a - b) N).mpr hdvd
    rw [Int.cast_sub, ha, hb] at h0
    exact hxy.2.1 (sub_eq_zero.mp h0)
  have hadd : ¬((N : ℤ) ∣ a + b) := by
    intro hdvd
    have h0 : ((a + b : ℤ) : ZMod N) = 0 :=
      (ZMod.intCast_zmod_eq_zero_iff_dvd (a + b) N).mpr hdvd
    rw [Int.cast_add, ha, hb] at h0
    exact hxy.2.2 (eq_neg_of_add_eq_zero_left h0)
  exact ⟨Int.gcd (a - b) N,
    Classiquant.RSA.FactoringReduction.congruence_of_squares_factor hN hsq hsub hadd⟩

/-- Under `HEURISTIC_H_sign_nontrivial_congruence` (`H_sign`), the augmented kernel witness `w`
satisfies `(w.X v)^2 = (w.Y v)^2` across all `2^k` kernel vectors, achieves `≥ 1/2` splitting
density (`2^k ≤ 2 * |{v | X(v) ≢ ±Y(v)}|`), and yields a non-trivial factor for every splitting
vector `v`. -/
theorem h_sign_kernel_congruence_and_density
    (N k : ℕ)
    (hN : OddCompositeFactoringTarget N)
    (hk : 1 ≤ k) :
    let w := HEURISTIC_H_sign_nontrivial_congruence N k hN hk
    (∀ v : Fin k → ZMod 2, (w.X v) ^ 2 = (w.Y v) ^ 2) ∧
    2 ^ k ≤
      2 * ((Finset.univ : Finset (Fin k → ZMod 2)).filter
        (fun v => IsNontrivialSquareCongruence N (w.X v) (w.Y v))).card ∧
    (∀ v : Fin k → ZMod 2,
      IsNontrivialSquareCongruence N (w.X v) (w.Y v) →
      ∃ d : ℕ, 1 < d ∧ d < N ∧ d ∣ N) := by
  dsimp only
  let w := HEURISTIC_H_sign_nontrivial_congruence N k hN hk
  have hN1 : 1 < N := by
    have h15 := hN.ge_fifteen
    omega
  exact ⟨w.congruence, w.splitting_prob_ge_half,
    fun _ hv => nontrivial_zmod_square_congruence_splits hN1 hv⟩

/-- Under `HEURISTIC_H_sign_nontrivial_congruence` (`H_sign`), any odd composite factoring target
`N ≥ 15` with positive augmented-kernel dimension `k ≥ 1` has a non-trivial divisor
`1 < d < N` with `d ∣ N`. -/
theorem h_sign_yields_nontrivial_factor
    (N k : ℕ)
    (hN : OddCompositeFactoringTarget N)
    (hk : 1 ≤ k) :
    ∃ d : ℕ, 1 < d ∧ d < N ∧ d ∣ N := by
  let w := HEURISTIC_H_sign_nontrivial_congruence N k hN hk
  obtain ⟨v, hv⟩ := w.nontrivial_exists
  exact (h_sign_kernel_congruence_and_density N k hN hk).2.2 v hv

end Classiquant.G1NFS.HSignFactoring
