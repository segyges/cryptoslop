import Mathlib.Data.ZMod.Basic
import Mathlib.Data.Matrix.Mul
import Mathlib.LinearAlgebra.Matrix.ToLin
import Mathlib.LinearAlgebra.Matrix.NonsingularInverse
import Mathlib.LinearAlgebra.Dimension.Finrank
import Mathlib.LinearAlgebra.Dimension.Constructions
import Mathlib.LinearAlgebra.Basis.VectorSpace
import Mathlib.LinearAlgebra.Projection
import Mathlib.Tactic

/-!
# ClassiQuant Folder `14` — Unconditional `ZFC` Virtual Logarithms, Universal Subspace Span, & Eberly–Kaltofen Preconditioning (`14_BN254_DSA_MODP_Floors.ZFCVirtualLogs`)

**100% `ZFC`-Unconditional (Pure Mathlib):**
- Zero `axiom`s, zero `sorry`, zero `admit`, zero `unsafe`, zero `G1`, zero `HEURISTIC_*` imports.
- Formalizes the core algebraic and linear-algebraic theorems of **Branch `99`**:
  1. **Abstract `ZFC` Virtual-Log Factoring & Splitting (Branch `99`, Theorem 1, Step 2):**
     Over any field `K` (and specialized to `ZMod r`, `r` prime), a linear functional `χ : V →ₗ[K] U`
     factors through `Ψ : V →ₗ[K] W` (`∃ L, L.comp Ψ = χ`) if and only if
     `LinearMap.ker Ψ ≤ LinearMap.ker χ`. Applied to `Ψ = (divMap, redMap)`, this yields exact
     virtual logarithms and local conductor homomorphisms `χ v = vlog (divMap v) + ell_loc (redMap v)`
     unconditionally in `ZFC` whenever `ker divMap ⊓ ker redMap ≤ ker χ`.
  2. **Universal Subspace Span & Kernel-Orthogonality over `ZMod r` (Branch `99`, Theorems 1–2):**
     - *Kernel-Orthogonality / Fredholm Criterion:* For any matrix `A : Matrix (Fin m) (Fin n) (ZMod r)`
       (`r` prime) and target `v : Fin n → ZMod r`, `v ∈ rowSpan A` iff
       `∀ x : Fin n → ZMod r, A.mulVec x = 0 → dotProduct v x = 0`.
     - *Deterministic Subspace-Growth Bound:* For any sequence of `R` vectors in a finite-dimensional
       vector space `E` (in particular `Fin B → ZMod r` of dimension `B`), at most `Module.finrank K E`
       (resp. `B`) steps can strictly enlarge the prefix span.
     - *Finite-Distribution Expected Miss & Markov Sample-Complexity Bounds:* Under any probability
       weights on a finite sample space, antitone miss probabilities bounded in sum by `L` satisfy
       `E[p_final] ≤ L / R` and `Pr[p_final > ε] ≤ L / (ε * R)` (hence `≤ δ` for `R ≥ L / (ε * δ)`).
  3. **Wild-Tame Virtual-Log Consistency, Homomorphism Law, & Local Conductor Arithmetic (Branch `99`, Theorem 1):**
     - Exact consistency and uniqueness of virtual logs on `rowSpan A` (both homogeneous `A.mulVec ℓ = 0`
       and inhomogeneous `A.mulVec ℓ = rhs`), additivity and `ZMod r`-linearity on `rowSpan A`.
     - Exact local wild conductor exponent `wildConductorExp` and verified hand counterexample
       arithmetic for `K = ℚ(√83), r = 3, p = 19, l₁ = 37`.
  4. **Eberly–Kaltofen (`Aᵀ * D₁ * A * D₂`) & Kaltofen–Saunders (`P * A * Q`) Preconditioning (Branch `99`, Theorem 3(1)):**
     - Exact kernel pullback and equivalence (`(Aᵀ * D₁ * A * D₂).mulVec y = 0 ↔ A.mulVec (D₂.mulVec y) = 0`)
       when `Aᵀ * D₁ * A` is nondegenerate on `im A`.
     - Exact row-span / column-space preservation (`range (Aᵀ * D₁ * A * D₂) = rowSpan A`) for
       symmetric `D₁` (in particular diagonal `D₁ = Matrix.diagonal d₁`) and invertible `D₂`.
     - Invertible left-right preconditioning kernel and row-span invariance.
-/

open scoped Matrix

namespace Classiquant.DLPFloors.ZFCVirtualLogs

/-! ### 0. Elementary Matrix & Basis Helpers -/

/-- Row span of a matrix `A : Matrix (Fin m) (Fin n) K`, defined as the range of
`c ↦ Aᵀ.mulVec c` (equivalently `c ↦ A.vecMul c`). -/
def rowSpan {m n : ℕ} {K : Type*} [CommSemiring K] (A : Matrix (Fin m) (Fin n) K) :
    Submodule K (Fin n → K) :=
  LinearMap.range (Matrix.mulVecLin Aᵀ)

lemma vecMul_eq_transpose_mulVec {m n : ℕ} {K : Type*} [CommSemiring K]
    (A : Matrix (Fin m) (Fin n) K) (c : Fin m → K) :
    A.vecMul c = Aᵀ.mulVec c := by
  funext j
  simp only [Matrix.vecMul, Matrix.mulVec, dotProduct, Matrix.transpose_apply]
  refine Finset.sum_congr rfl fun i _ => ?_
  ring

lemma mem_rowSpan_iff_exists_vecMul {m n : ℕ} {K : Type*} [CommSemiring K]
    (A : Matrix (Fin m) (Fin n) K) (v : Fin n → K) :
    v ∈ rowSpan A ↔ ∃ c : Fin m → K, A.vecMul c = v := by
  simp only [rowSpan, LinearMap.mem_range, Matrix.mulVecLin_apply, vecMul_eq_transpose_mulVec]

lemma dotProduct_transpose_mulVec {m n : ℕ} {K : Type*} [CommSemiring K]
    (A : Matrix (Fin m) (Fin n) K) (c : Fin m → K) (x : Fin n → K) :
    dotProduct (Aᵀ.mulVec c) x = dotProduct c (A.mulVec x) := by
  simp only [dotProduct, Matrix.mulVec, Matrix.transpose_apply, Finset.sum_mul, Finset.mul_sum]
  rw [Finset.sum_comm]
  refine Finset.sum_congr rfl fun i _ => Finset.sum_congr rfl fun j _ => ?_
  ring

lemma dotProduct_vecMul {m n : ℕ} {K : Type*} [CommSemiring K]
    (A : Matrix (Fin m) (Fin n) K) (c : Fin m → K) (x : Fin n → K) :
    dotProduct (A.vecMul c) x = dotProduct c (A.mulVec x) := by
  rw [vecMul_eq_transpose_mulVec, dotProduct_transpose_mulVec]

private lemma pi_eq_sum_single {m : ℕ} {K : Type*} [Semiring K] (y : Fin m → K) :
    y = ∑ i : Fin m, y i • Pi.single i (1 : K) := by
  funext j
  simp [Finset.sum_apply, Pi.single_apply]

private lemma dotProduct_single_one {n : ℕ} {K : Type*} [Semiring K]
    (v : Fin n → K) (j : Fin n) :
    dotProduct v (Pi.single j (1 : K)) = v j := by
  simp [dotProduct, Pi.single_apply]

/-! ### 1. Abstract `ZFC` Virtual-Log Factoring & Splitting (Branch `99`, Theorem 1 Step 2) -/

/-- **Branch `99`, Theorem 1 (Step 2) — Abstract `ZFC` Factoring Lemma.**
Over any division ring `K` (in particular `𝔽_r = ZMod r` for prime `r`), a linear map
`χ : V →ₗ[K] U` factors through `Ψ : V →ₗ[K] W` (`∃ L : W →ₗ[K] U, L.comp Ψ = χ`)
if and only if `LinearMap.ker Ψ ≤ LinearMap.ker χ`. -/
theorem exists_linearMap_comp_eq_iff_ker_le
    {K : Type*} [DivisionRing K]
    {V W U : Type*} [AddCommGroup V] [Module K V]
    [AddCommGroup W] [Module K W]
    [AddCommGroup U] [Module K U]
    (Ψ : V →ₗ[K] W) (χ : V →ₗ[K] U) :
    (∃ L : W →ₗ[K] U, L.comp Ψ = χ) ↔ LinearMap.ker Ψ ≤ LinearMap.ker χ := by
  constructor
  · rintro ⟨L, hL⟩ v hv
    rw [LinearMap.mem_ker] at hv ⊢
    calc
      χ v = (L.comp Ψ) v := by rw [hL]
      _ = L (Ψ v) := rfl
      _ = L 0 := by rw [hv]
      _ = 0 := map_zero L
  · intro hker
    let χ_quot : (V ⧸ LinearMap.ker Ψ) →ₗ[K] U :=
      Submodule.liftQ (LinearMap.ker Ψ) χ hker
    let e : (V ⧸ LinearMap.ker Ψ) ≃ₗ[K] LinearMap.range Ψ := Ψ.quotKerEquivRange
    obtain ⟨T, hT⟩ := exists_isCompl (LinearMap.range Ψ)
    let proj : W →ₗ[K] LinearMap.range Ψ :=
      (LinearMap.range Ψ).projectionOnto T hT
    refine ⟨(χ_quot.comp e.symm.toLinearMap).comp proj, ?_⟩
    ext v
    have hproj : proj (Ψ v) = ⟨Ψ v, LinearMap.mem_range_self Ψ v⟩ :=
      Submodule.projectionOnto_apply_left hT ⟨Ψ v, LinearMap.mem_range_self Ψ v⟩
    have he : e.symm ⟨Ψ v, LinearMap.mem_range_self Ψ v⟩ = Submodule.Quotient.mk v :=
      e.symm_apply_eq.mpr (Subtype.ext (LinearMap.quotKerEquivRange_apply_mk Ψ v).symm)
    change χ_quot (e.symm (proj (Ψ v))) = χ v
    rw [hproj, he]
    simp [χ_quot]

/-- **Branch `99`, Theorem 1 (Step 2) — Unconditional `ZFC` Virtual-Log & Local Conductor Splitting.**
For any prime `r`, any `ZMod r`-linear divisor map `divMap : V →ₗ[ZMod r] W_div`, local conductor
reduction map `redMap : V →ₗ[ZMod r] W_loc`, and discrete-log character `χ : V →ₗ[ZMod r] ZMod r`,
there exist `ZMod r`-linear virtual logarithms `vlog` and local homomorphism `ell_loc` satisfying
`χ v = vlog (divMap v) + ell_loc (redMap v)` for all `v : V` if and only if
`LinearMap.ker divMap ⊓ LinearMap.ker redMap ≤ LinearMap.ker χ`. -/
theorem zfc_virtual_log_factoring_mod_prime
    {r : ℕ} [Fact (Nat.Prime r)]
    {V W_div W_loc : Type*}
    [AddCommGroup V] [Module (ZMod r) V]
    [AddCommGroup W_div] [Module (ZMod r) W_div]
    [AddCommGroup W_loc] [Module (ZMod r) W_loc]
    (divMap : V →ₗ[ZMod r] W_div)
    (redMap : V →ₗ[ZMod r] W_loc)
    (χ : V →ₗ[ZMod r] ZMod r) :
    (∃ (vlog : W_div →ₗ[ZMod r] ZMod r) (ell_loc : W_loc →ₗ[ZMod r] ZMod r),
      ∀ v : V, χ v = vlog (divMap v) + ell_loc (redMap v)) ↔
      LinearMap.ker divMap ⊓ LinearMap.ker redMap ≤ LinearMap.ker χ := by
  constructor
  · rintro ⟨vlog, ell_loc, hfac⟩ v hv
    rw [Submodule.mem_inf, LinearMap.mem_ker, LinearMap.mem_ker] at hv
    rw [LinearMap.mem_ker, hfac v, hv.1, hv.2, map_zero, map_zero, add_zero]
  · intro hker
    have hker_prod : LinearMap.ker (divMap.prod redMap) ≤ LinearMap.ker χ := by
      intro v hv
      apply hker
      rw [LinearMap.mem_ker] at hv
      rw [Submodule.mem_inf, LinearMap.mem_ker, LinearMap.mem_ker]
      exact ⟨congrArg Prod.fst hv, congrArg Prod.snd hv⟩
    obtain ⟨L, hL⟩ := (exists_linearMap_comp_eq_iff_ker_le (divMap.prod redMap) χ).mpr hker_prod
    refine ⟨L.comp (LinearMap.inl (ZMod r) W_div W_loc),
            L.comp (LinearMap.inr (ZMod r) W_div W_loc), ?_⟩
    intro v
    have hsplit : (divMap v, redMap v) = (divMap v, (0 : W_loc)) + ((0 : W_div), redMap v) := by
      ext <;> simp
    calc
      χ v = (L.comp (divMap.prod redMap)) v := by rw [hL]
      _ = L (divMap v, redMap v) := rfl
      _ = L ((divMap v, 0) + (0, redMap v)) := by rw [hsplit]
      _ = L (divMap v, 0) + L (0, redMap v) := map_add L _ _
      _ = (L.comp (LinearMap.inl (ZMod r) W_div W_loc)) (divMap v) +
          (L.comp (LinearMap.inr (ZMod r) W_div W_loc)) (redMap v) := rfl

/-! ### 2. Universal Subspace Span & Kernel-Orthogonality over `ZMod r` (Branch `99`, Theorems 1–2) -/

/-- **Kernel-Orthogonality / Fredholm Criterion over any Field `K`:**
A target vector `v : Fin n → K` lies in `rowSpan A` if and only if `v` is orthogonal to every
vector in the right kernel of `A` (`∀ x, A.mulVec x = 0 → dotProduct v x = 0`). -/
theorem mem_rowSpan_iff_orthogonal_ker
    {m n : ℕ} {K : Type*} [Field K]
    (A : Matrix (Fin m) (Fin n) K) (v : Fin n → K) :
    v ∈ rowSpan A ↔ ∀ x : Fin n → K, A.mulVec x = 0 → dotProduct v x = 0 := by
  constructor
  · rintro ⟨c, hc⟩ x hx
    rw [Matrix.mulVecLin_apply] at hc
    rw [← hc, dotProduct_transpose_mulVec, hx, dotProduct_zero]
  · intro horth
    let φ : (Fin n → K) →ₗ[K] K :=
      { toFun := fun x => dotProduct v x
        map_add' := fun x y => dotProduct_add v x y
        map_smul' := fun a x => by simp [dotProduct_smul] }
    have hker : LinearMap.ker (Matrix.mulVecLin A) ≤ LinearMap.ker φ := by
      intro x hx
      rw [LinearMap.mem_ker, Matrix.mulVecLin_apply] at hx
      exact horth x hx
    obtain ⟨L, hL⟩ := (exists_linearMap_comp_eq_iff_ker_le (Matrix.mulVecLin A) φ).mpr hker
    let c : Fin m → K := fun i => L (Pi.single i (1 : K))
    refine ⟨c, ?_⟩
    rw [Matrix.mulVecLin_apply]
    funext j
    have hstep : ∀ x : Fin n → K, dotProduct v x = dotProduct (Aᵀ.mulVec c) x := by
      intro x
      have hLx : dotProduct v x = L (A.mulVec x) := by
        calc
          dotProduct v x = φ x := rfl
          _ = (L.comp (Matrix.mulVecLin A)) x := by rw [hL]
          _ = L (A.mulVec x) := rfl
      rw [hLx, dotProduct_transpose_mulVec]
      conv_lhs => rw [pi_eq_sum_single (A.mulVec x)]
      rw [map_sum]
      simp only [LinearMap.map_smul, smul_eq_mul, dotProduct, c]
      refine Finset.sum_congr rfl fun i _ => ?_
      ring
    have hj := hstep (Pi.single j (1 : K))
    rw [dotProduct_single_one, dotProduct_single_one] at hj
    exact hj.symm

/-- **Kernel-Orthogonality Criterion specialized to `ZMod r` (`r` prime):**
For any matrix `A : Matrix (Fin m) (Fin n) (ZMod r)` and target vector `v : Fin n → ZMod r`,
`v ∈ rowSpan A` iff `∀ x : Fin n → ZMod r, A.mulVec x = 0 → dotProduct v x = 0`. -/
theorem mem_rowSpan_zmod_iff_orthogonal_ker
    {m n r : ℕ} [Fact (Nat.Prime r)]
    (A : Matrix (Fin m) (Fin n) (ZMod r)) (v : Fin n → ZMod r) :
    v ∈ rowSpan A ↔ ∀ x : Fin n → ZMod r, A.mulVec x = 0 → dotProduct v x = 0 :=
  mem_rowSpan_iff_orthogonal_ker A v

/-- Prefix subspace spanned by the first `k` vectors of a sequence `v : Fin R → E`. -/
def prefixSpan {R : ℕ} {K : Type*} [DivisionRing K]
    {E : Type*} [AddCommGroup E] [Module K E]
    (v : Fin R → E) (k : ℕ) : Submodule K E :=
  Submodule.span K { x : E | ∃ i : Fin R, i.1 < k ∧ v i = x }

private lemma prefixSpan_mono {R : ℕ} {K : Type*} [DivisionRing K]
    {E : Type*} [AddCommGroup E] [Module K E]
    (v : Fin R → E) {k₁ k₂ : ℕ} (hk : k₁ ≤ k₂) :
    prefixSpan (K := K) v k₁ ≤ prefixSpan (K := K) v k₂ := by
  apply Submodule.span_mono
  rintro x ⟨i, hi, rfl⟩
  exact ⟨i, lt_of_lt_of_le hi hk, rfl⟩

private lemma mem_prefixSpan_succ {R : ℕ} {K : Type*} [DivisionRing K]
    {E : Type*} [AddCommGroup E] [Module K E]
    (v : Fin R → E) (k : ℕ) (hk : k < R) :
    v ⟨k, hk⟩ ∈ prefixSpan (K := K) v (k + 1) := by
  apply Submodule.subset_span
  exact ⟨⟨k, hk⟩, Nat.lt_succ_self k, rfl⟩

open Classical in
/-- **Branch `99`, Theorem 2(1) (Deterministic Chain-Length Bound):**
For any finite-dimensional vector space `E` over a division ring `K` and any sequence
`v : Fin R → E`, the number of indices `t : Fin R` at which `v t ∉ prefixSpan v t.1`
is at most `Module.finrank K E`. -/
theorem card_innovations_le_finrank
    {R : ℕ} {K : Type*} [DivisionRing K]
    {E : Type*} [AddCommGroup E] [Module K E] [FiniteDimensional K E]
    (v : Fin R → E) :
    (Finset.univ.filter (fun t : Fin R => v t ∉ prefixSpan (K := K) v t.1)).card ≤
      Module.finrank K E := by
  have haux : ∀ k : ℕ, k ≤ R →
      (Finset.univ.filter (fun t : Fin R => t.1 < k ∧ v t ∉ prefixSpan (K := K) v t.1)).card ≤
        Module.finrank K (prefixSpan (K := K) v k) := by
    intro k
    induction k with
    | zero =>
      intro _
      have hempty :
          Finset.univ.filter (fun t : Fin R => t.1 < 0 ∧ v t ∉ prefixSpan (K := K) v t.1) = ∅ := by
        ext t
        simp
      rw [hempty]
      simp
    | succ k ih =>
      intro hkR
      have hk_lt : k < R := Nat.lt_of_succ_le hkR
      have hih := ih (Nat.le_of_lt hk_lt)
      let t₀ : Fin R := ⟨k, hk_lt⟩
      let S_prev :=
        Finset.univ.filter (fun t : Fin R => t.1 < k ∧ v t ∉ prefixSpan (K := K) v t.1)
      let S_curr :=
        Finset.univ.filter (fun t : Fin R => t.1 < k + 1 ∧ v t ∉ prefixSpan (K := K) v t.1)
      by_cases hmem : v t₀ ∈ prefixSpan (K := K) v k
      · have hEq : S_curr = S_prev := by
          ext t
          simp only [S_curr, S_prev, Finset.mem_filter, Finset.mem_univ, true_and]
          constructor
          · rintro ⟨hlt, hnot⟩
            refine ⟨?_, hnot⟩
            rcases Nat.lt_succ_iff_lt_or_eq.mp hlt with h1 | h2
            · exact h1
            · exfalso
              have ht : t = t₀ := Fin.ext h2
              rw [ht] at hnot
              exact hnot hmem
          · rintro ⟨hlt, hnot⟩
            exact ⟨Nat.lt_succ_of_lt hlt, hnot⟩
        rw [show Finset.univ.filter
            (fun t : Fin R => t.1 < k + 1 ∧ v t ∉ prefixSpan (K := K) v t.1) = S_curr from rfl,
          hEq]
        exact le_trans hih (Submodule.finrank_mono (prefixSpan_mono (K := K) v (Nat.le_succ k)))
      · have hSub : S_curr ⊆ insert t₀ S_prev := by
          intro t ht
          simp only [S_curr, Finset.mem_filter, Finset.mem_univ, true_and] at ht
          rw [Finset.mem_insert]
          rcases Nat.lt_succ_iff_lt_or_eq.mp ht.1 with h1 | h2
          · right
            simp only [S_prev, Finset.mem_filter, Finset.mem_univ, true_and]
            exact ⟨h1, ht.2⟩
          · left
            exact Fin.ext h2
        have hcard : S_curr.card ≤ S_prev.card + 1 :=
          le_trans (Finset.card_le_card hSub) (Finset.card_insert_le t₀ S_prev)
        have hlt_sub : prefixSpan (K := K) v k < prefixSpan (K := K) v (k + 1) :=
          lt_of_le_of_ne (prefixSpan_mono (K := K) v (Nat.le_succ k)) fun hEq =>
            hmem (hEq ▸ mem_prefixSpan_succ (K := K) v k hk_lt)
        have hlt_rk :
            Module.finrank K (prefixSpan (K := K) v k) <
              Module.finrank K (prefixSpan (K := K) v (k + 1)) :=
          Submodule.finrank_lt_finrank_of_lt hlt_sub
        exact le_trans hcard (Nat.succ_le_of_lt (lt_of_le_of_lt hih hlt_rk))
  have hR := haux R le_rfl
  have hfilt :
      Finset.univ.filter (fun t : Fin R => v t ∉ prefixSpan (K := K) v t.1) =
        Finset.univ.filter (fun t : Fin R => t.1 < R ∧ v t ∉ prefixSpan (K := K) v t.1) := by
    ext t
    simp
  rw [hfilt]
  exact le_trans hR (Submodule.finrank_le (prefixSpan (K := K) v R))

open Classical in
/-- **Branch `99`, Theorem 2(1) specialized to `(ZMod r)^B` (`r` prime):**
At most `B` steps of any sequence `v : Fin R → (Fin B → ZMod r)` can lie outside the prefix span. -/
theorem card_innovations_zmod_le
    {R B r : ℕ} [Fact (Nat.Prime r)]
    (v : Fin R → (Fin B → ZMod r)) :
    (Finset.univ.filter (fun t : Fin R => v t ∉ prefixSpan (K := ZMod r) v t.1)).card ≤ B := by
  have h := card_innovations_le_finrank (K := ZMod r) v
  simpa [Module.finrank_fin_fun] using h

open Classical in
/-- **Branch `99`, Theorem 2(1) — Finite-Space Expected Miss & Markov Sample-Complexity Bound.**
On any finite probability space `(Ω, w)` (`w ω ≥ 0`), if `p_final ω ≤ p t ω` for all `t : Fin R`
(monotonicity of prefix-span miss probability) and the sum of expected miss probabilities is at
most `L` (from `∑ t, I t ω ≤ L` deterministically), then:
1. `(R : ℝ) * E[p_final] ≤ L`, and
2. For every `ε > 0`, `Pr[p_final > ε] ≤ L / (ε * R)`. -/
theorem universal_subspace_span_markov_bound
    {Ω : Type*} [Fintype Ω] [DecidableEq Ω]
    {R L : ℕ}
    (w : Ω → ℝ) (hw : ∀ ω, 0 ≤ w ω)
    (p : Fin R → Ω → ℝ) (p_final : Ω → ℝ)
    (hp_nonneg : ∀ ω, 0 ≤ p_final ω)
    (hp_mono : ∀ ω (t : Fin R), p_final ω ≤ p t ω)
    (hsum_le : ∑ t : Fin R, (∑ ω : Ω, w ω * p t ω) ≤ (L : ℝ)) :
    (R : ℝ) * (∑ ω : Ω, w ω * p_final ω) ≤ (L : ℝ) ∧
      ∀ (ε : ℝ), 0 < ε → 0 < R →
        ∑ ω ∈ Finset.univ.filter (fun ω : Ω => ε < p_final ω), w ω ≤
          (L : ℝ) / (ε * (R : ℝ)) := by
  have hexp : (R : ℝ) * (∑ ω : Ω, w ω * p_final ω) ≤ (L : ℝ) := by
    have hterm : ∀ t : Fin R, ∑ ω : Ω, w ω * p_final ω ≤ ∑ ω : Ω, w ω * p t ω := by
      intro t
      refine Finset.sum_le_sum fun ω _ => ?_
      exact mul_le_mul_of_nonneg_left (hp_mono ω t) (hw ω)
    have hsum :
        ∑ _t : Fin R, (∑ ω : Ω, w ω * p_final ω) ≤ ∑ t : Fin R, (∑ ω : Ω, w ω * p t ω) :=
      Finset.sum_le_sum fun t _ => hterm t
    simp only [Finset.sum_const, Finset.card_univ, Fintype.card_fin, nsmul_eq_mul] at hsum
    exact le_trans hsum hsum_le
  refine ⟨hexp, ?_⟩
  intro ε hε hR
  have hR_pos : (0 : ℝ) < (R : ℝ) := Nat.cast_pos.mpr hR
  have hεR_pos : (0 : ℝ) < ε * (R : ℝ) := mul_pos hε hR_pos
  have hmarkov :
      ε * (∑ ω ∈ Finset.univ.filter (fun ω : Ω => ε < p_final ω), w ω) ≤
        ∑ ω : Ω, w ω * p_final ω := by
    rw [Finset.mul_sum]
    have h1 :
        ∑ ω ∈ Finset.univ.filter (fun ω : Ω => ε < p_final ω), ε * w ω ≤
          ∑ ω ∈ Finset.univ.filter (fun ω : Ω => ε < p_final ω), w ω * p_final ω := by
      refine Finset.sum_le_sum fun ω hω => ?_
      rw [Finset.mem_filter] at hω
      calc
        ε * w ω = w ω * ε := mul_comm ε (w ω)
        _ ≤ w ω * p_final ω := mul_le_mul_of_nonneg_left (le_of_lt hω.2) (hw ω)
    have h2 :
        ∑ ω ∈ Finset.univ.filter (fun ω : Ω => ε < p_final ω), w ω * p_final ω ≤
          ∑ ω : Ω, w ω * p_final ω := by
      refine Finset.sum_le_univ_sum_of_nonneg fun ω => ?_
      exact mul_nonneg (hw ω) (hp_nonneg ω)
    exact le_trans h1 h2
  rw [le_div_iff₀ hεR_pos]
  calc
    (∑ ω ∈ Finset.univ.filter (fun ω : Ω => ε < p_final ω), w ω) * (ε * (R : ℝ)) =
        (R : ℝ) * (ε * ∑ ω ∈ Finset.univ.filter (fun ω : Ω => ε < p_final ω), w ω) := by ring
    _ ≤ (R : ℝ) * (∑ ω : Ω, w ω * p_final ω) :=
        mul_le_mul_of_nonneg_left hmarkov (le_of_lt hR_pos)
    _ ≤ (L : ℝ) := hexp

open Classical in
/-- **Sample-Complexity Corollary (`R ≥ L / (ε * δ)`):**
Whenever `0 < ε`, `0 < δ`, and `L / (ε * δ) ≤ R`, the Markov failure probability is at most `δ`. -/
theorem universal_subspace_span_sample_complexity
    {Ω : Type*} [Fintype Ω] [DecidableEq Ω]
    {R L : ℕ}
    (w : Ω → ℝ) (hw : ∀ ω, 0 ≤ w ω)
    (p : Fin R → Ω → ℝ) (p_final : Ω → ℝ)
    (hp_nonneg : ∀ ω, 0 ≤ p_final ω)
    (hp_mono : ∀ ω (t : Fin R), p_final ω ≤ p t ω)
    (hsum_le : ∑ t : Fin R, (∑ ω : Ω, w ω * p t ω) ≤ (L : ℝ))
    {ε δ : ℝ} (hε : 0 < ε) (hδ : 0 < δ) (hR : 0 < R)
    (hsample : (L : ℝ) / (ε * δ) ≤ (R : ℝ)) :
    ∑ ω ∈ Finset.univ.filter (fun ω : Ω => ε < p_final ω), w ω ≤ δ := by
  have hbound :=
    (universal_subspace_span_markov_bound w hw p p_final hp_nonneg hp_mono hsum_le).2 ε hε hR
  have hR_pos : (0 : ℝ) < (R : ℝ) := Nat.cast_pos.mpr hR
  have hεR_pos : (0 : ℝ) < ε * (R : ℝ) := mul_pos hε hR_pos
  have hεδ_pos : (0 : ℝ) < ε * δ := mul_pos hε hδ
  have hL_le : (L : ℝ) ≤ δ * (ε * (R : ℝ)) := by
    have h1 : (L : ℝ) ≤ (R : ℝ) * (ε * δ) := (div_le_iff₀ hεδ_pos).mp hsample
    linarith
  exact le_trans hbound ((div_le_iff₀ hεR_pos).mpr hL_le)

/-! ### 3. `ZFC` Wild-Tame Virtual-Log Consistency, Homomorphism Law, & Local Conductor Arithmetic -/

/-- **Homogeneous Virtual-Log Consistency:**
If a virtual-log vector `ℓ : Fin n → ZMod r` satisfies every homogeneous relation `A.mulVec ℓ = 0`,
then `dotProduct v ℓ = 0` for every target vector `v ∈ rowSpan A`. -/
theorem virtual_log_homogeneous_vanishes_on_rowSpan
    {m n r : ℕ}
    (A : Matrix (Fin m) (Fin n) (ZMod r))
    (ℓ : Fin n → ZMod r)
    (hrel : A.mulVec ℓ = 0)
    (v : Fin n → ZMod r)
    (hv : v ∈ rowSpan A) :
    dotProduct v ℓ = 0 := by
  rcases (mem_rowSpan_iff_exists_vecMul A v).mp hv with ⟨c, rfl⟩
  rw [dotProduct_vecMul, hrel, dotProduct_zero]

/-- **Inhomogeneous Virtual-Log Consistency & Representation Independence:**
If `A.mulVec ℓ = rhs` (e.g., blinded group relations `∑ j, A i j * ℓ j = s_i (mod r)`) and a target
vector `v` admits two representations `A.vecMul c₁ = v` and `A.vecMul c₂ = v` in `rowSpan A`,
then `dotProduct c₁ rhs = dotProduct v ℓ`, `dotProduct c₂ rhs = dotProduct v ℓ`, and
`dotProduct c₁ rhs = dotProduct c₂ rhs` (completely independent of the choice of representation `c`). -/
theorem virtual_log_unique_on_rowSpan
    {m n r : ℕ}
    (A : Matrix (Fin m) (Fin n) (ZMod r))
    (ℓ : Fin n → ZMod r)
    (rhs : Fin m → ZMod r)
    (hrel : A.mulVec ℓ = rhs)
    (v : Fin n → ZMod r)
    (c₁ c₂ : Fin m → ZMod r)
    (hc₁ : A.vecMul c₁ = v)
    (hc₂ : A.vecMul c₂ = v) :
    dotProduct c₁ rhs = dotProduct v ℓ ∧
      dotProduct c₂ rhs = dotProduct v ℓ ∧
      dotProduct c₁ rhs = dotProduct c₂ rhs := by
  have h1 : dotProduct c₁ rhs = dotProduct v ℓ := by
    rw [← hrel, ← dotProduct_vecMul, hc₁]
  have h2 : dotProduct c₂ rhs = dotProduct v ℓ := by
    rw [← hrel, ← dotProduct_vecMul, hc₂]
  exact ⟨h1, h2, h1.trans h2.symm⟩

/-- **Virtual-Log Homomorphism Law (Additivity on `rowSpan A`):**
If `A.mulVec ℓ = rhs`, `A.vecMul c₁ = v₁`, and `A.vecMul c₂ = v₂`, then `c₁ + c₂` represents
`v₁ + v₂` in `rowSpan A` and `dotProduct (c₁ + c₂) rhs = dotProduct c₁ rhs + dotProduct c₂ rhs`. -/
theorem virtual_log_homomorphism_add
    {m n r : ℕ}
    (A : Matrix (Fin m) (Fin n) (ZMod r))
    (ℓ : Fin n → ZMod r)
    (rhs : Fin m → ZMod r)
    (hrel : A.mulVec ℓ = rhs)
    (v₁ v₂ : Fin n → ZMod r)
    (c₁ c₂ : Fin m → ZMod r)
    (hc₁ : A.vecMul c₁ = v₁)
    (hc₂ : A.vecMul c₂ = v₂) :
    A.vecMul (c₁ + c₂) = v₁ + v₂ ∧
      dotProduct (c₁ + c₂) rhs = dotProduct c₁ rhs + dotProduct c₂ rhs ∧
      dotProduct (c₁ + c₂) rhs = dotProduct (v₁ + v₂) ℓ := by
  have hvec : A.vecMul (c₁ + c₂) = v₁ + v₂ := by
    rw [vecMul_eq_transpose_mulVec, Matrix.mulVec_add,
        ← vecMul_eq_transpose_mulVec, ← vecMul_eq_transpose_mulVec, hc₁, hc₂]
  refine ⟨hvec, add_dotProduct c₁ c₂ rhs, ?_⟩
  rw [← hrel, ← dotProduct_vecMul, hvec]

/-- **Virtual-Log Homomorphism Law (`ZMod r`-Scaling on `rowSpan A`):**
If `A.mulVec ℓ = rhs` and `A.vecMul c = v`, then `a • c` represents `a • v` in `rowSpan A`
and `dotProduct (a • c) rhs = a * dotProduct c rhs = dotProduct (a • v) ℓ`. -/
theorem virtual_log_homomorphism_smul
    {m n r : ℕ}
    (A : Matrix (Fin m) (Fin n) (ZMod r))
    (ℓ : Fin n → ZMod r)
    (rhs : Fin m → ZMod r)
    (hrel : A.mulVec ℓ = rhs)
    (a : ZMod r)
    (v : Fin n → ZMod r)
    (c : Fin m → ZMod r)
    (hc : A.vecMul c = v) :
    A.vecMul (a • c) = a • v ∧
      dotProduct (a • c) rhs = a * dotProduct c rhs ∧
      dotProduct (a • c) rhs = dotProduct (a • v) ℓ := by
  have hvec : A.vecMul (a • c) = a • v := by
    rw [vecMul_eq_transpose_mulVec, Matrix.mulVec_smul,
        ← vecMul_eq_transpose_mulVec, hc]
  refine ⟨hvec, by simp [smul_dotProduct], ?_⟩
  rw [← hrel, ← dotProduct_vecMul, hvec]

/-- **Branch `99`, Theorem 1(1) — Sharp Local Wild Conductor Exponent `m_r^min`:**
For an odd prime `r ≥ 3` and ramification index `e ≥ 1`:
- If `ζ_r ∈ K_r` (`hasZeta = true`), `m_r^min = r * e / (r - 1) + 1`,
- If `ζ_r ∉ K_r` (`hasZeta = false`), `m_r^min = ⌈r * e / (r - 1)⌉ = (r * e + (r - 2)) / (r - 1)`. -/
def wildConductorExp (r e : ℕ) (hasZeta : Bool) : ℕ :=
  if hasZeta then r * e / (r - 1) + 1 else (r * e + (r - 2)) / (r - 1)

/-- Verified concrete values of `wildConductorExp` from Branch `99`, Theorem 1 (Step 1):
unramified `e = 1` gives `2`; `r = 3, e = 3` gives `5`; `ℚ(√3), r = 3, e = 2` gives `3`;
`ℚ(ζ_3), r = 3, e = 2` gives `4`. -/
theorem wildConductorExp_benchmarks :
    wildConductorExp 3 1 false = 2 ∧
      wildConductorExp 3 3 false = 5 ∧
      wildConductorExp 3 2 false = 3 ∧
      wildConductorExp 3 2 true = 4 := by
  decide

/-- **Branch `99`, Theorem 1 (Step 4) — Verified `ℚ(√83), r = 3, p = 19` Schirokauer Unit Defect:**
For `ε = 82 + 9√83 ∈ O_{ℚ(√83)}^\times`:
1. `N(ε) = 82² - 83 · 9² = 1` (fundamental unit),
2. `ε ≡ 1 (mod 9 O_K)` (`82 % 9 = 1` and `9 % 9 = 0`, so `ε ∈ (O_{K,3}^\times)^3` at `m_3^min = 2`),
3. At `p = 19` (`8² ≡ 83 (mod 19)`), `φ(ε) ≡ 82 + 9 · 8 ≡ 2 (mod 19)` and `2⁶ ≡ 7 ≠ 1 (mod 19)`,
4. Adjoining tame prime `l₁ = 37` (`3² ≡ 83 (mod 37)`), `φ_{37}(ε) ≡ 82 + 9 · 3 ≡ 35 (mod 37)` and
   `35¹² ≡ 26 ≠ 1 (mod 37)`, separating `ε` from `ker(Ψ_{M_3})`. -/
theorem schirokauer_defect_sqrt83_cert :
    (82 : ℤ) ^ 2 - 83 * 9 ^ 2 = 1 ∧
      82 % 9 = 1 ∧
      9 % 9 = 0 ∧
      (8 ^ 2) % 19 = 83 % 19 ∧
      (82 + 9 * 8) % 19 = 2 ∧
      (2 ^ 6) % 19 = 7 ∧
      (3 ^ 2) % 37 = 83 % 37 ∧
      (82 + 9 * 3) % 37 = 35 ∧
      (35 ^ 12) % 37 = 26 := by
  norm_num

/-! ### 4. Eberly–Kaltofen & Kaltofen–Saunders Preconditioning (Branch `99`, Theorem 3(1)) -/

/-- **Branch `99`, Theorem 3(1) (`Solver A`) — Eberly–Kaltofen / CEKSTV Diagonal-Gram Matrix:**
`B = Aᵀ * D₁ * A * D₂`. -/
def eberlyKaltofenMatrix {m n : ℕ} {K : Type*} [CommSemiring K]
    (A : Matrix (Fin m) (Fin n) K)
    (D₁ : Matrix (Fin m) (Fin m) K)
    (D₂ : Matrix (Fin n) (Fin n) K) : Matrix (Fin n) (Fin n) K :=
  Aᵀ * D₁ * A * D₂

/-- **Unconditional Kernel Pullback:**
If `D₂.mulVec y ∈ ker A` (`A.mulVec (D₂.mulVec y) = 0`), then `y ∈ ker (Aᵀ * D₁ * A * D₂)`. -/
theorem eberlyKaltofen_ker_of_mulVec_eq_zero
    {m n : ℕ} {K : Type*} [CommSemiring K]
    (A : Matrix (Fin m) (Fin n) K)
    (D₁ : Matrix (Fin m) (Fin m) K)
    (D₂ : Matrix (Fin n) (Fin n) K)
    (y : Fin n → K)
    (hy : A.mulVec (D₂.mulVec y) = 0) :
    (eberlyKaltofenMatrix A D₁ D₂).mulVec y = 0 := by
  simp only [eberlyKaltofenMatrix, Matrix.mul_assoc]
  rw [← Matrix.mulVec_mulVec, ← Matrix.mulVec_mulVec, ← Matrix.mulVec_mulVec, hy,
      Matrix.mulVec_zero, Matrix.mulVec_zero]

/-- **Exact Kernel Preservation under Gram Nondegeneracy:**
Whenever `Aᵀ * D₁ * A` is nondegenerate on `im A` (`∀ z, (Aᵀ * D₁ * A).mulVec z = 0 → A.mulVec z = 0`),
`(Aᵀ * D₁ * A * D₂).mulVec y = 0 ↔ A.mulVec (D₂.mulVec y) = 0`. -/
theorem eberlyKaltofen_ker_iff
    {m n : ℕ} {K : Type*} [CommSemiring K]
    (A : Matrix (Fin m) (Fin n) K)
    (D₁ : Matrix (Fin m) (Fin m) K)
    (D₂ : Matrix (Fin n) (Fin n) K)
    (hnd : ∀ z : Fin n → K, (Aᵀ * D₁ * A).mulVec z = 0 → A.mulVec z = 0)
    (y : Fin n → K) :
    (eberlyKaltofenMatrix A D₁ D₂).mulVec y = 0 ↔ A.mulVec (D₂.mulVec y) = 0 := by
  constructor
  · intro hy
    apply hnd (D₂.mulVec y)
    rwa [Matrix.mulVec_mulVec]
  · exact eberlyKaltofen_ker_of_mulVec_eq_zero A D₁ D₂ y

/-- **Bijective Kernel Correspondence via `D₂⁻¹`:**
Under Gram nondegeneracy and `IsUnit D₂.det`, `x ∈ ker A ↔ D₂⁻¹.mulVec x ∈ ker (Aᵀ * D₁ * A * D₂)`. -/
theorem eberlyKaltofen_ker_iff_inv
    {m n : ℕ} {K : Type*} [CommRing K]
    (A : Matrix (Fin m) (Fin n) K)
    (D₁ : Matrix (Fin m) (Fin m) K)
    (D₂ : Matrix (Fin n) (Fin n) K)
    (hnd : ∀ z : Fin n → K, (Aᵀ * D₁ * A).mulVec z = 0 → A.mulVec z = 0)
    (hD₂ : IsUnit D₂.det)
    (x : Fin n → K) :
    A.mulVec x = 0 ↔ (eberlyKaltofenMatrix A D₁ D₂).mulVec (D₂⁻¹.mulVec x) = 0 := by
  rw [eberlyKaltofen_ker_iff A D₁ D₂ hnd, Matrix.mulVec_mulVec, Matrix.mulVec_mulVec,
      Matrix.mul_assoc, Matrix.mul_nonsing_inv D₂ hD₂, Matrix.mul_one]

/-- **Unconditional Image Inclusion (`im (Aᵀ * D₁ * A * D₂) ≤ rowSpan A`):** -/
theorem eberlyKaltofen_range_le_rowSpan
    {m n : ℕ} {K : Type*} [CommSemiring K]
    (A : Matrix (Fin m) (Fin n) K)
    (D₁ : Matrix (Fin m) (Fin m) K)
    (D₂ : Matrix (Fin n) (Fin n) K) :
    LinearMap.range (Matrix.mulVecLin (eberlyKaltofenMatrix A D₁ D₂)) ≤ rowSpan A := by
  rintro v ⟨y, rfl⟩
  refine ⟨(D₁ * A * D₂).mulVec y, ?_⟩
  simp only [eberlyKaltofenMatrix, Matrix.mulVecLin_apply, Matrix.mul_assoc,
             Matrix.mulVec_mulVec]

/-- **Exact Row-Span / Image Preservation (`im (Aᵀ * D₁ * A * D₂) = rowSpan A`):**
Over any field `K` (in particular `ZMod r`, `r` prime), if `D₁` is symmetric (`D₁ᵀ = D₁`),
`D₂` is invertible (`IsUnit D₂.det`), and `Aᵀ * D₁ * A` is nondegenerate on `im A`, then
`im (Aᵀ * D₁ * A * D₂) = rowSpan A` — every consistent system `Aᵀ x = b` has a preconditioned
solution `B y = b` with `x = D₁ (A (D₂ y))`. -/
theorem eberlyKaltofen_range_eq_rowSpan
    {m n : ℕ} {K : Type*} [Field K]
    (A : Matrix (Fin m) (Fin n) K)
    (D₁ : Matrix (Fin m) (Fin m) K)
    (D₂ : Matrix (Fin n) (Fin n) K)
    (hD₁_symm : D₁ᵀ = D₁)
    (hD₂ : IsUnit D₂.det)
    (hnd : ∀ z : Fin n → K, (Aᵀ * D₁ * A).mulVec z = 0 → A.mulVec z = 0) :
    LinearMap.range (Matrix.mulVecLin (eberlyKaltofenMatrix A D₁ D₂)) = rowSpan A := by
  set B := eberlyKaltofenMatrix A D₁ D₂
  have hBT : Bᵀ = D₂ᵀ * (Aᵀ * D₁ * A) := by
    simp only [B, eberlyKaltofenMatrix, Matrix.transpose_mul, Matrix.transpose_transpose,
               hD₁_symm, Matrix.mul_assoc]
  have hD₂T : IsUnit D₂ᵀ.det := by
    rwa [Matrix.det_transpose]
  have hker_eq : ∀ x : Fin n → K, Bᵀ.mulVec x = 0 ↔ A.mulVec x = 0 := by
    intro x
    rw [hBT, ← Matrix.mulVec_mulVec]
    constructor
    · intro hx
      have hmid : (Aᵀ * D₁ * A).mulVec x = 0 := by
        have hinv := congrArg (D₂ᵀ⁻¹.mulVec) hx
        rw [Matrix.mulVec_mulVec, Matrix.nonsing_inv_mul D₂ᵀ hD₂T,
            Matrix.one_mulVec, Matrix.mulVec_zero] at hinv
        exact hinv
      exact hnd x hmid
    · intro hx
      have hmid : (Aᵀ * D₁ * A).mulVec x = 0 := by
        rw [Matrix.mul_assoc, ← Matrix.mulVec_mulVec, ← Matrix.mulVec_mulVec, hx,
            Matrix.mulVec_zero, Matrix.mulVec_zero]
      rw [hmid, Matrix.mulVec_zero]
  ext v
  have hrange_eq : v ∈ LinearMap.range (Matrix.mulVecLin B) ↔ v ∈ rowSpan Bᵀ := by
    simp [rowSpan, Matrix.transpose_transpose]
  rw [hrange_eq, mem_rowSpan_iff_orthogonal_ker Bᵀ v, mem_rowSpan_iff_orthogonal_ker A v]
  constructor
  · intro h x hx
    exact h x ((hker_eq x).mpr hx)
  · intro h x hx
    exact h x ((hker_eq x).mp hx)

/-- **Diagonal Preconditioner Specialization over `ZMod r` (`r` prime):**
For diagonal preconditioners `D₁ = Matrix.diagonal d₁`, `D₂ = Matrix.diagonal d₂` with
`∀ j, d₂ j ≠ 0`, Gram nondegeneracy implies exact kernel equivalence AND exact row-span
preservation `im (Aᵀ * D₁ * A * D₂) = rowSpan A`. -/
theorem eberlyKaltofen_diagonal_zmod_preserves_ker_and_rowSpan
    {m n r : ℕ} [Fact (Nat.Prime r)]
    (A : Matrix (Fin m) (Fin n) (ZMod r))
    (d₁ : Fin m → ZMod r)
    (d₂ : Fin n → ZMod r)
    (hd₂ : ∀ j : Fin n, d₂ j ≠ 0)
    (hnd : ∀ z : Fin n → ZMod r,
      (Aᵀ * Matrix.diagonal d₁ * A).mulVec z = 0 → A.mulVec z = 0) :
    (∀ y : Fin n → ZMod r,
      (eberlyKaltofenMatrix A (Matrix.diagonal d₁) (Matrix.diagonal d₂)).mulVec y = 0 ↔
        A.mulVec ((Matrix.diagonal d₂).mulVec y) = 0) ∧
      LinearMap.range
        (Matrix.mulVecLin (eberlyKaltofenMatrix A (Matrix.diagonal d₁) (Matrix.diagonal d₂))) =
          rowSpan A := by
  have hD₂ : IsUnit (Matrix.diagonal d₂).det := by
    rw [Matrix.det_diagonal]
    exact Ne.isUnit (Finset.prod_ne_zero_iff.mpr fun j _ => hd₂ j)
  exact ⟨eberlyKaltofen_ker_iff A (Matrix.diagonal d₁) (Matrix.diagonal d₂) hnd,
         eberlyKaltofen_range_eq_rowSpan A (Matrix.diagonal d₁) (Matrix.diagonal d₂)
           (Matrix.diagonal_transpose d₁) hD₂ hnd⟩

/-- **Kaltofen–Saunders Invertible Left-Right Preconditioning (`Solver B`):**
For invertible `P : Matrix (Fin m) (Fin m) K` (`IsUnit P.det`) and any `Q : Matrix (Fin n) (Fin n) K`,
`(P * A * Q).mulVec y = 0 ↔ A.mulVec (Q.mulVec y) = 0`, and `rowSpan (P * A) = rowSpan A`. -/
theorem leftRight_precond_preserves_ker_and_rowSpan
    {m n : ℕ} {K : Type*} [CommRing K]
    (A : Matrix (Fin m) (Fin n) K)
    (P : Matrix (Fin m) (Fin m) K)
    (Q : Matrix (Fin n) (Fin n) K)
    (hP : IsUnit P.det) :
    (∀ y : Fin n → K, (P * A * Q).mulVec y = 0 ↔ A.mulVec (Q.mulVec y) = 0) ∧
      rowSpan (P * A) = rowSpan A := by
  constructor
  · intro y
    constructor
    · intro hy
      have h1 : P.mulVec (A.mulVec (Q.mulVec y)) = 0 := by
        simpa [Matrix.mul_assoc, Matrix.mulVec_mulVec] using hy
      have hinv := congrArg (P⁻¹.mulVec) h1
      rw [Matrix.mulVec_mulVec, Matrix.nonsing_inv_mul P hP,
          Matrix.one_mulVec, Matrix.mulVec_zero] at hinv
      exact hinv
    · intro hy
      rw [Matrix.mul_assoc, ← Matrix.mulVec_mulVec, ← Matrix.mulVec_mulVec, hy,
          Matrix.mulVec_zero]
  · ext v
    rw [mem_rowSpan_iff_exists_vecMul, mem_rowSpan_iff_exists_vecMul]
    constructor
    · rintro ⟨c, rfl⟩
      refine ⟨Pᵀ.mulVec c, ?_⟩
      rw [vecMul_eq_transpose_mulVec, vecMul_eq_transpose_mulVec,
          Matrix.transpose_mul, Matrix.mulVec_mulVec]
    · rintro ⟨c, rfl⟩
      have hPT : IsUnit Pᵀ.det := by rwa [Matrix.det_transpose]
      refine ⟨Pᵀ⁻¹.mulVec c, ?_⟩
      rw [vecMul_eq_transpose_mulVec, vecMul_eq_transpose_mulVec,
          Matrix.transpose_mul, Matrix.mulVec_mulVec,
          Matrix.mul_assoc Aᵀ Pᵀ Pᵀ⁻¹, Matrix.mul_nonsing_inv Pᵀ hPT, Matrix.mul_one]

/-! ### 5. `1-LP` Jensen / Cauchy–Schwarz Collision Variance Floor (Branch `99`, Theorem 2(2)) -/

/-- **Branch `99`, Theorem 2(2) — Non-Uniform `1-LP` Collision Probability Floor:**
For any finite large-prime shell `ι` and arbitrary (possibly heavily skewed / non-uniform)
per-prime hitting weights `p : ι → ℝ`, `(∑ i, p i)² ≤ |ι| · ∑ i, p i²`.
Consequently, non-uniform large-prime hitting probabilities can only *increase* the birthday
collision rate `∑ i, p i² ≥ (∑ i, p i)² / |ι|`, ruling out `c < 1` `1-LP` variance barriers. -/
theorem one_lp_collision_jensen_floor
    {ι : Type*} [Fintype ι] (p : ι → ℝ) :
    (∑ i : ι, p i) ^ 2 ≤ (Fintype.card ι : ℝ) * (∑ i : ι, (p i) ^ 2) := by
  have hnonneg : 0 ≤ ∑ i : ι, ∑ j : ι, (p i - p j) ^ 2 :=
    Finset.sum_nonneg (fun _ _ => Finset.sum_nonneg (fun _ _ => sq_nonneg _))
  have hexp :
      (∑ i : ι, ∑ j : ι, (p i - p j) ^ 2) =
        2 * (Fintype.card ι : ℝ) * (∑ i : ι, (p i) ^ 2) - 2 * (∑ i : ι, p i) ^ 2 := by
    have hinner : ∀ i : ι,
        (∑ j : ι, (p i - p j) ^ 2) =
          (Fintype.card ι : ℝ) * (p i) ^ 2 - 2 * (p i * (∑ j : ι, p j)) + ∑ j : ι, (p j) ^ 2 := by
      intro i
      have hterm : ∀ j : ι, (p i - p j) ^ 2 = (p i) ^ 2 - 2 * (p i * p j) + (p j) ^ 2 :=
        fun _ => by ring
      simp_rw [hterm, Finset.sum_add_distrib, Finset.sum_sub_distrib, ← Finset.mul_sum]
      simp [nsmul_eq_mul]
    simp_rw [hinner, Finset.sum_add_distrib, Finset.sum_sub_distrib, ← Finset.mul_sum,
      ← Finset.sum_mul]
    simp only [Finset.sum_const, Finset.card_univ, nsmul_eq_mul]
    ring
  linarith

end Classiquant.DLPFloors.ZFCVirtualLogs
