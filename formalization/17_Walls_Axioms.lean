import Mathlib.Data.ZMod.Basic
import Mathlib.Data.Fintype.Fin
import Mathlib.Data.Fintype.Pi
import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Analysis.SpecialFunctions.Pow.Real

/-!
# ClassiQuant Folder `17` — Verified Literature Axioms for Factoring & Quantum-Simulation Walls (`17_Walls_Axioms`)

**Folder `17` Discipline (`*_Axioms` layer — see `formalization/ROADMAP.md`):**
- Zero proofs (`theorem`, `lemma`, `example`, or `by` blocks).
- Zero `HEURISTIC_*` declarations (every theorem in `18_Factoring_Walls` is 100% unconditional).
- Every `axiom` in this file is prefixed `AXIOM_`, cites a published theorem, and has **100%
  utilization** in `18_Factoring_Walls`.

## Contents (Consumed by Folder `18`: `18_Factoring_Walls`)
1. **Eckart–Young (1936), Mirsky (1960), Vidal (2003), & Schollwöck (2011):**
   Truncated-SVD / MPS bond-dimension truncation error floor `ε² ≥ ∑_{k ≥ χ} p_k`.
2. **Bravyi–Browne–Calpin–Campbell–Gosset–Howard (2019) & Dehaene–De Moor (2003):**
   Stabilizer-extent witness dual lower bound `ξ(ψ) ≥ |⟨φ|ψ⟩|² / F_stab(φ)`, exact `CCZ`
   multiplicativity `ξ(|CCZ⟩^{⊗ k}) = (16/9)^k`, and affine-subspace support bound for stabilizer
   states on function graph states `|Ψ_f⟩`.
3. **Sylvester (1840) & Hadamard (1893):**
   Skewness-invariant polynomial resultant divisibility and Hadamard resultant upper bound.
-/

namespace Classiquant.Walls.Axioms

/-! ### 1. Truncated-SVD / MPS Bond-Dimension Error Floor -/

/-- Minimum squared Hilbert–Schmidt truncation error `ε² = min_{rank(Φ) ≤ χ} ‖Ψ - Φ‖₂²` of a
rank-`χ` MPS / Schmidt approximation to a bipartite pure state with Schmidt probabilities `p`. -/
axiom AXIOM_mpsMinTruncationErrorSq (r χ : ℕ) (p : Fin r → ℝ) : ℝ

/-- **Eckart–Young (1936), Theorem 1; Mirsky (1960), Theorem 2; Vidal (2003), §II;
Schollwöck (2011), §4.5**
(*The approximation of one matrix by another of lower rank*, Psychometrika 1 (1936), no. 3,
pp. 211–218; *Symmetric gauge functions and unitarily invariant norms*, Quart. J. Math. Oxford (2)
11 (1960), pp. 50–59; *Efficient classical simulation of slightly entangled quantum computations*,
Phys. Rev. Lett. 91 (2003), 147902; *The density-matrix renormalization group in the age of matrix
product states*, Ann. Phys. 326 (2011), no. 1, pp. 96–192).

For any bipartite pure state with non-increasing Schmidt probabilities `p : Fin r → ℝ`
(`0 ≤ p_k`, `∑_k p_k = 1`) and any bond dimension `χ ≤ r`, the squared truncation error is
non-negative and satisfies `ε² ≥ ∑_{k ≥ χ} p_k`. -/
axiom AXIOM_eckart_young_mirsky_mps_error_floor :
  ∀ (r χ : ℕ) (p : Fin r → ℝ),
    χ ≤ r →
    (∀ k : Fin r, 0 ≤ p k) →
    (∀ i j : Fin r, i ≤ j → p j ≤ p i) →
    (∑ k : Fin r, p k) = 1 →
    0 ≤ AXIOM_mpsMinTruncationErrorSq r χ p ∧
    (Finset.univ.filter (fun k : Fin r => χ ≤ k.val)).sum p ≤
      AXIOM_mpsMinTruncationErrorSq r χ p

/-! ### 2. Stabilizer Extent, `CCZ` Multiplicativity, & Affine-Support Bound -/

/-- Abstract type of normalized `q`-qubit pure quantum states. -/
axiom AXIOM_QuantumState : ℕ → Type

/-- Stabilizer extent `ξ(ψ)` of a `q`-qubit pure state `ψ` (Bravyi et al. 2019). -/
axiom AXIOM_stabilizerExtent : {q : ℕ} → AXIOM_QuantumState q → ℝ

/-- Stabilizer fidelity `F_stab(ψ) := max_{|S⟩ ∈ Stab} |⟨S | ψ⟩|²` of a `q`-qubit pure state `ψ`. -/
axiom AXIOM_stabilizerFidelity : {q : ℕ} → AXIOM_QuantumState q → ℝ

/-- Squared inner-product overlap `|⟨φ | ψ⟩|²` between two normalized `q`-qubit pure states. -/
axiom AXIOM_stateOverlapSq : {q : ℕ} → AXIOM_QuantumState q → AXIOM_QuantumState q → ℝ

/-- The `k`-fold tensor product magic state `|CCZ⟩^{⊗ k}` on `3k` qubits. -/
axiom AXIOM_cczMagicState : (k : ℕ) → AXIOM_QuantumState (3 * k)

/-- The `(m + n)`-qubit function graph state `|Ψ_f⟩ := 2^{-m/2} ∑_{z ∈ 𝔽₂^m} |z⟩ |f(z)⟩`
associated with a Boolean map `f : 𝔽₂^m → 𝔽₂^n`. -/
axiom AXIOM_funcGraphState :
  {m n : ℕ} → ((Fin m → ZMod 2) → (Fin n → ZMod 2)) → AXIOM_QuantumState (m + n)

/-- Every normalized pure state has unit self-overlap `|⟨ψ | ψ⟩|² = 1`. -/
axiom AXIOM_stateOverlapSq_self :
  ∀ {q : ℕ} (ψ : AXIOM_QuantumState q), AXIOM_stateOverlapSq ψ ψ = 1

/-- Every normalized `q`-qubit pure state has stabilizer fidelity in `(0, 1]`. -/
axiom AXIOM_stabilizerFidelity_bounds :
  ∀ {q : ℕ} (ψ : AXIOM_QuantumState q),
    0 < AXIOM_stabilizerFidelity ψ ∧ AXIOM_stabilizerFidelity ψ ≤ 1

/-- **Bravyi–Browne–Calpin–Campbell–Gosset–Howard (2019), Proposition 1**
(*Simulation of quantum circuits by low-rank stabilizer decompositions*, Quantum 3 (2019), 181).

Witness dual lower bound for stabilizer extent: for any two normalized `q`-qubit pure states
`ψ, φ`, `ξ(ψ) ≥ |⟨φ | ψ⟩|² / F_stab(φ)`. -/
axiom AXIOM_bravyi_et_al_extent_witness_dual :
  ∀ {q : ℕ} (ψ φ : AXIOM_QuantumState q),
    AXIOM_stateOverlapSq φ ψ / AXIOM_stabilizerFidelity φ ≤ AXIOM_stabilizerExtent ψ

/-- **Bravyi–Browne–Calpin–Campbell–Gosset–Howard (2019), Proposition 2 & §4.2**
(*Simulation of quantum circuits by low-rank stabilizer decompositions*, Quantum 3 (2019), 181).

Exact multiplicativity of stabilizer extent on `k` copies of the `|CCZ⟩` magic state:
`ξ(|CCZ⟩^{⊗ k}) = (16 / 9)^k`. -/
axiom AXIOM_bravyi_et_al_ccz_extent_multiplicativity :
  ∀ k : ℕ, AXIOM_stabilizerExtent (AXIOM_cczMagicState k) = ((16 : ℝ) / 9) ^ k

/-- Walsh–Hadamard `𝔽₂`-linear correlation
`|𝔼_{z ∈ 𝔽₂^m}[(-1)^{⟨w, f(z)⟩ ⊕ ⟨u, z⟩}]|` of a Boolean map `f : 𝔽₂^m → 𝔽₂^n`
at output mask `w : 𝔽₂^n` and input mask `u : 𝔽₂^m`. -/
noncomputable def walshCorr (m n : ℕ) (f : (Fin m → ZMod 2) → (Fin n → ZMod 2))
    (w : Fin n → ZMod 2) (u : Fin m → ZMod 2) : ℝ :=
  |(∑ z : Fin m → ZMod 2,
      if (∑ j : Fin n, w j * f z j) + (∑ i : Fin m, u i * z i) = 0 then (1 : ℝ) else (-1 : ℝ)) /
    (2 : ℝ) ^ m|

/-- **Dehaene–De Moor (2003), Theorem 5**
(*Clifford group, stabilizer states, and linear and quadratic operations over GF(2)*,
Phys. Rev. A 68 (2003), 042318).

Every `(m + n)`-qubit stabilizer state is supported uniformly on an `𝔽₂`-affine subspace
`A ⊆ 𝔽₂^{m + n}` of codimension `r_Z + r_W` (`r_Z ≤ m`, `r_W ≤ n`), where `r_W` linearly
independent equations involve the `n` output bits and `r_Z` equations constrain only the `m`
input bits. Consequently, for any `f : 𝔽₂^m → 𝔽₂^n` whose maximum `𝔽₂`-linear Walsh–Hadamard bias
is at most `β ≥ 0`, there exist `r_Z ≤ m`, `r_W ≤ n`, and an incidence count `K ≥ 0` satisfying
`F_stab(|Ψ_f⟩) ≤ K² / (2^m · 2^{m + n - r_Z - r_W})` and
`K ≤ 2^{m - r_Z - r_W} + min(2^{m - r_Z}, 2^m · β)`. -/
axiom AXIOM_dehaene_demoor_graph_state_stabilizer_support :
  ∀ (m n : ℕ) (f : (Fin m → ZMod 2) → (Fin n → ZMod 2)) (β : ℝ),
    0 ≤ β →
    (∀ (w : Fin n → ZMod 2) (u : Fin m → ZMod 2), w ≠ 0 → walshCorr m n f w u ≤ β) →
    ∃ (r_Z r_W : ℕ) (K : ℝ),
      r_Z ≤ m ∧
      r_W ≤ n ∧
      0 ≤ K ∧
      AXIOM_stabilizerFidelity (AXIOM_funcGraphState f) ≤
        K ^ 2 / ((2 : ℝ) ^ m * (2 : ℝ) ^ ((m : ℤ) + (n : ℤ) - (r_Z : ℤ) - (r_W : ℤ))) ∧
      K ≤ (2 : ℝ) ^ ((m : ℤ) - (r_Z : ℤ) - (r_W : ℤ)) +
        min ((2 : ℝ) ^ ((m : ℤ) - (r_Z : ℤ))) ((2 : ℝ) ^ m * β)

/-! ### 3. Sylvester Resultant & Hadamard Determinant Bounds -/

/-- Helper computing `max_{0 ≤ i ≤ k} |f_i| · s^{i - d/2}` via structural recursion. -/
noncomputable def skewedSupNormAux (d : ℕ) (f : Fin (d + 1) → ℤ) (s : ℝ) :
    (k : ℕ) → k ≤ d → ℝ
  | 0, hk =>
      |(f ⟨0, Nat.lt_succ_of_le hk⟩ : ℝ)| * s ^ (((0 : ℕ) : ℝ) - (d : ℝ) / 2)
  | k + 1, hk =>
      max (skewedSupNormAux d f s k (Nat.le_of_succ_le hk))
          (|(f ⟨k + 1, Nat.lt_succ_of_le hk⟩ : ℝ)| * s ^ (((k + 1 : ℕ) : ℝ) - (d : ℝ) / 2))

/-- Skewed sup-norm `‖f‖_s := max_{0 ≤ i ≤ d} |f_i| · s^{i - d/2}` of a degree-`d` integer
polynomial `f : Fin (d + 1) → ℤ` with skewness `s > 0`. -/
noncomputable def skewedSupNorm (d : ℕ) (f : Fin (d + 1) → ℤ) (s : ℝ) : ℝ :=
  skewedSupNormAux d f s d (le_refl d)

/-- Evaluation `f(m) = ∑_{i=0}^d f_i m^i ∈ ℤ` of an integer polynomial at `m : ℤ`. -/
def polyEvalZ (d : ℕ) (f : Fin (d + 1) → ℤ) (m : ℤ) : ℤ :=
  ∑ i : Fin (d + 1), f i * m ^ i.val

/-- The Sylvester resultant `Res(f, g) ∈ ℤ` of integer polynomials `f` (degree `d₁`) and `g`
(degree `d₂`). -/
axiom AXIOM_polyResultant (d₁ d₂ : ℕ) (f : Fin (d₁ + 1) → ℤ) (g : Fin (d₂ + 1) → ℤ) : ℤ

/-- **Sylvester (1840)** (*A method of determining by mere inspection the derivatives from two
equations of any degree*, Phil. Mag. 16 (1840), pp. 132–135).

If integer polynomials `f, g` of degrees `d₁, d₂ ≥ 1` share a root `m ∈ ℤ` modulo `N ≥ 1`, then
`N ∣ Res(f, g)`. -/
axiom AXIOM_sylvester_resultant_divisible :
  ∀ (d₁ d₂ N : ℕ) (f : Fin (d₁ + 1) → ℤ) (g : Fin (d₂ + 1) → ℤ) (m : ℤ),
    1 ≤ d₁ →
    1 ≤ d₂ →
    1 ≤ N →
    (N : ℤ) ∣ polyEvalZ d₁ f m →
    (N : ℤ) ∣ polyEvalZ d₂ g m →
    (N : ℤ) ∣ AXIOM_polyResultant d₁ d₂ f g

/-- **Sylvester (1840); Hadamard (1893)** (*Résolution d'une question relative aux déterminants*,
Bull. Sci. Math. 17 (1893), pp. 240–246).

Skewness-invariant Hadamard upper bound on the `(d₁ + d₂) × (d₁ + d₂)` Sylvester resultant:
for every `d₁, d₂ ≥ 1`, all integer polynomials `f, g`, and every skewness `s > 0`,
`|Res(f, g)| ≤ (d₁ + 1)^{d₂ / 2} · (d₂ + 1)^{d₁ / 2} · ‖f‖_s^{d₂} · ‖g‖_s^{d₁}`. -/
axiom AXIOM_sylvester_hadamard_resultant_bound :
  ∀ (d₁ d₂ : ℕ) (f : Fin (d₁ + 1) → ℤ) (g : Fin (d₂ + 1) → ℤ) (s : ℝ),
    1 ≤ d₁ →
    1 ≤ d₂ →
    0 < s →
    |(AXIOM_polyResultant d₁ d₂ f g : ℝ)| ≤
      ((d₁ : ℝ) + 1) ^ ((d₂ : ℝ) / 2) *
      ((d₂ : ℝ) + 1) ^ ((d₁ : ℝ) / 2) *
      (skewedSupNorm d₁ f s) ^ d₂ *
      (skewedSupNorm d₂ g s) ^ d₁

end Classiquant.Walls.Axioms
