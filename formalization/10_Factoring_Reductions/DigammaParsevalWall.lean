import «9_Reductions_Axioms»
import Mathlib.Order.Interval.Finset.Nat
import Mathlib.Tactic

/-!
# Unconditional Linear Dirichlet `L(1, χ)` Estimator MSE Wall (`«10_Factoring_Reductions».DigammaParsevalWall`)

Formalizes **Branch `74`, Theorem 1.1(1)**: for any semiprime `N = p * q` with primes
`p, q ≥ 5`, any truncation cutoff `20 ≤ X` with `100 * X ≤ N`, and **any** complex linear
estimator `L̂_a(χ) = ∑_{1 ≤ r ≤ X, gcd(r, N) = 1} a_r χ(r)` (`a : ℕ → ℂ`), the mean-square
error over all non-principal Dirichlet characters `χ ≠ χ₀ (mod N)` satisfies

`linearL1MSE N X a ≥ 1 / (588 * X)`.

Consequently, achieving root-mean-square error `O(1 / √N)` (as needed to pin the exact integer
class number `h(-N) = (√N / π) L(1, χ_{-N})`) requires cutoff `X = Ω(N)`, unconditionally ruling
out sub-`O(N)` linear character-sum shortcuts — with **ZERO** `G1` and **ZERO** `HEURISTIC_*`
assumptions (using only Gauss's digamma formula `AXIOM_gauss_digamma_L1_rep` and discrete
Parseval `AXIOM_dirichlet_char_parseval`).
-/

namespace Classiquant.Reductions.DigammaParsevalWall

open Classiquant.Reductions.Axioms

/-- The reduced residue system `U_N := {1 ≤ r < N | gcd(r, N) = 1}` as a `Finset ℕ`. -/
def coprimeResidues (N : ℕ) : Finset ℕ :=
  (Finset.range N).filter (fun r => 1 ≤ r ∧ Nat.Coprime r N)

/-- Arbitrary `X`-truncated linear character-sum estimator
`L̂_a(χ) := ∑_{r ∈ U_N, r ≤ X} χ(r) · a_r`. -/
noncomputable def linearL1Estimator (N X : ℕ) (a : ℕ → ℂ)
    (χ : AXIOM_NonPrincipalDirichletChar N) : ℂ :=
  ∑ r ∈ (coprimeResidues N).filter (fun r => r ≤ X), AXIOM_charEval χ r * a r

/-- Mean-square error `(1 / φ(N)) ∑_{χ ≠ χ₀} |L(1, χ) - L̂_a(χ)|²` over all non-principal
Dirichlet characters modulo `N`. -/
noncomputable def linearL1MSE (N X : ℕ) (a : ℕ → ℂ) : ℝ :=
  (∑ χ : AXIOM_NonPrincipalDirichletChar N,
      Complex.normSq (AXIOM_L1Value χ - linearL1Estimator N X a χ)) /
    (Nat.totient N : ℝ)

/-! ### 1. Counting Multiples of `p ≥ 5` and Coprime Integers in `(A, A + X)` -/

private lemma card_multiples_in_Ioo_le {A X p : ℕ} (hp5 : 5 ≤ p) (hX1 : 1 ≤ X) :
    ((Finset.Ioo A (A + X)).filter (fun r => p ∣ r)).card ≤ X / 5 + 1 := by
  have hp_pos : 0 < p := by omega
  let f : ℕ → ℕ := fun r => r / p
  let T : Finset ℕ := Finset.Icc (A / p + 1) ((A + X - 1) / p)
  have hmaps : Set.MapsTo f ↑((Finset.Ioo A (A + X)).filter (fun r => p ∣ r)) ↑T := by
    intro r hr
    rw [Finset.mem_coe, Finset.mem_filter, Finset.mem_Ioo] at hr
    rw [Finset.mem_coe, Finset.mem_Icc]
    obtain ⟨⟨hr_lo, hr_hi⟩, k, rfl⟩ := hr
    have hdiv_eq : (p * k) / p = k := Nat.mul_div_right k hp_pos
    dsimp [f]
    rw [hdiv_eq]
    constructor
    · by_contra hlt
      have hkle : k ≤ A / p := by omega
      have hmul_le : p * k ≤ A :=
        (Nat.mul_le_mul_left p hkle).trans (Nat.mul_div_le A p)
      omega
    · have hr_le : p * k ≤ A + X - 1 := by omega
      have := Nat.div_le_div_right (c := p) hr_le
      rwa [hdiv_eq] at this
  have hinj : Set.InjOn f ↑((Finset.Ioo A (A + X)).filter (fun r => p ∣ r)) := by
    intro r₁ hr₁ r₂ hr₂ heq
    rw [Finset.mem_coe, Finset.mem_filter] at hr₁ hr₂
    obtain ⟨m₁, rfl⟩ := hr₁.2
    obtain ⟨m₂, rfl⟩ := hr₂.2
    dsimp [f] at heq
    rw [Nat.mul_div_right m₁ hp_pos, Nat.mul_div_right m₂ hp_pos] at heq
    rw [heq]
  have hcard_le : ((Finset.Ioo A (A + X)).filter (fun r => p ∣ r)).card ≤ T.card :=
    Finset.card_le_card_of_injOn f hmaps hinj
  have hT_card : T.card ≤ X / 5 + 1 := by
    dsimp [T]
    rw [Nat.card_Icc]
    have hdiv5 : X / p ≤ X / 5 := Nat.div_le_div_left hp5 (by decide)
    let m := (A + X - 1) / p
    let k := A / p
    have hm_mul : p * m ≤ A + X - 1 := Nat.mul_div_le (A + X - 1) p
    have hA_eq : p * k + A % p = A := Nat.div_add_mod A p
    have hA_mod : A % p < p := Nat.mod_lt A hp_pos
    have hX_eq : p * (X / p) + X % p = X := Nat.div_add_mod X p
    have hX_mod : X % p < p := Nat.mod_lt X hp_pos
    have hpm_lt : p * m < p * (k + X / p + 2) := by
      have hsum : p * k + p * (X / p) + p + p = p * (k + X / p + 2) := by ring
      omega
    have hm_lt : m < k + X / p + 2 := Nat.lt_of_mul_lt_mul_left hpm_lt
    change m + 1 - (k + 1) ≤ X / 5 + 1
    omega
  exact hcard_le.trans hT_card

private lemma prime_dvd_iff_not_coprime {r p : ℕ} (hp : Nat.Prime p) :
    ¬ Nat.Coprime r p ↔ p ∣ r := by
  constructor
  · intro hnc
    rcases hp.eq_one_or_self_of_dvd (Nat.gcd r p) (Nat.gcd_dvd_right r p) with h1 | hp_eq
    · exact False.elim (hnc h1)
    · have hd := Nat.gcd_dvd_left r p
      rwa [hp_eq] at hd
  · intro hd hcop
    have hg : Nat.gcd r p = p := Nat.gcd_eq_right hd
    have hp1 : p = 1 := hg.symm.trans hcop
    exact hp.ne_one hp1

private lemma coprime_interval_card_bound {N p q A X : ℕ}
    (hp : Nat.Prime p) (hq : Nat.Prime q) (hp5 : 5 ≤ p) (hq5 : 5 ≤ q)
    (hN : N = p * q) (hX20 : 20 ≤ X) (hAX_lo : X ≤ A) (hAX_hi : A + X ≤ N) :
    (X : ℝ) / 3 ≤
      (((coprimeResidues N).filter (fun r => A < r ∧ r < A + X)).card : ℝ) := by
  let J := Finset.Ioo A (A + X)
  let C := J.filter (fun r => Nat.Coprime r N)
  have hC_eq : (coprimeResidues N).filter (fun r => A < r ∧ r < A + X) = C := by
    ext r
    simp only [coprimeResidues, Finset.mem_filter, Finset.mem_range, C, J, Finset.mem_Ioo]
    constructor
    · rintro ⟨⟨_, _, hcop⟩, hlo, hhi⟩
      exact ⟨⟨hlo, hhi⟩, hcop⟩
    · rintro ⟨⟨hlo, hhi⟩, hcop⟩
      exact ⟨⟨by omega, ⟨by omega, hcop⟩⟩, hlo, hhi⟩
  rw [hC_eq]
  have hJ_split : J.card = C.card + (J.filter (fun r => ¬ Nat.Coprime r N)).card :=
    (Finset.card_filter_add_card_filter_not (fun r => Nat.Coprime r N)).symm
  have hbad_sub :
      J.filter (fun r => ¬ Nat.Coprime r N) ⊆
        (J.filter (fun r => p ∣ r)) ∪ (J.filter (fun r => q ∣ r)) := by
    intro r hr
    simp only [Finset.mem_filter, Finset.mem_union] at hr ⊢
    obtain ⟨hrJ, hncop⟩ := hr
    rw [hN, Nat.coprime_mul_iff_right, not_and_or,
      prime_dvd_iff_not_coprime hp, prime_dvd_iff_not_coprime hq] at hncop
    rcases hncop with hdp | hdq
    · exact Or.inl ⟨hrJ, hdp⟩
    · exact Or.inr ⟨hrJ, hdq⟩
  have hbad_card :
      (J.filter (fun r => ¬ Nat.Coprime r N)).card ≤ 2 * (X / 5 + 1) := by
    calc
      (J.filter (fun r => ¬ Nat.Coprime r N)).card
          ≤ ((J.filter (fun r => p ∣ r)) ∪ (J.filter (fun r => q ∣ r))).card :=
            Finset.card_le_card hbad_sub
      _ ≤ (J.filter (fun r => p ∣ r)).card + (J.filter (fun r => q ∣ r)).card :=
            Finset.card_union_le _ _
      _ ≤ (X / 5 + 1) + (X / 5 + 1) :=
            Nat.add_le_add (card_multiples_in_Ioo_le hp5 (by omega))
              (card_multiples_in_Ioo_le hq5 (by omega))
      _ = 2 * (X / 5 + 1) := by ring
  have hJ_card : J.card = X - 1 := by
    dsimp [J]
    rw [Nat.card_Ioo]
    omega
  have hnat_3C : X ≤ 3 * C.card := by
    have hq5_eq : 5 * (X / 5) + X % 5 = X := Nat.div_add_mod X 5
    have hr5_lt : X % 5 < 5 := Nat.mod_lt X (by decide)
    omega
  have hreal_3C : (X : ℝ) ≤ 3 * (C.card : ℝ) := by exact_mod_cast hnat_3C
  linarith

/-! ### 2. Main Digamma–Parseval Linear Estimator Wall Theorem -/

/-- **Unconditional Linear Dirichlet Estimator MSE Wall (Branch `74`, Theorem 1.1(1)).**

For every semiprime `N = p * q` with primes `p, q ≥ 5`, every cutoff `20 ≤ X` with
`100 * X ≤ N`, and every complex weight vector `a : ℕ → ℂ`,
`1 / (588 * (X : ℝ)) ≤ linearL1MSE N X a`. -/
theorem digamma_parseval_linear_estimator_wall
    {N p q X : ℕ}
    (hp : Nat.Prime p) (hq : Nat.Prime q)
    (hp5 : 5 ≤ p) (hq5 : 5 ≤ q)
    (hN : N = p * q)
    (hX20 : 20 ≤ X)
    (hXN : 100 * X ≤ N)
    (a : ℕ → ℂ) :
    (1 : ℝ) / (588 * (X : ℝ)) ≤ linearL1MSE N X a := by
  have hN25 : 25 ≤ N := by nlinarith
  have hN3 : 3 ≤ N := by omega
  have hX_pos : (0 : ℝ) < (X : ℝ) := by positivity
  have hN_pos : (0 : ℝ) < (N : ℝ) := by positivity
  have hphi_pos : 0 < Nat.totient N := Nat.totient_pos.mpr (by omega)
  have hphi_ne_c : (Nat.totient N : ℂ) ≠ 0 := Nat.cast_ne_zero.mpr (by omega)
  obtain ⟨γ_N, f_N, hf_bounds, hf_rep⟩ := AXIOM_gauss_digamma_L1_rep N hN3
  let g : ℕ → ℂ := fun r => if r ≤ X then a r else 0
  let h : ℕ → ℂ := fun r => (f_N r : ℂ) - g r
  let c_star : ℂ := (∑ r ∈ coprimeResidues N, h r) / (Nat.totient N : ℂ)
  have hc_star : (Nat.totient N : ℂ) * c_star = ∑ r ∈ coprimeResidues N, h r :=
    mul_div_cancel₀ _ hphi_ne_c
  have hdiff_eq : ∀ χ : AXIOM_NonPrincipalDirichletChar N,
      AXIOM_L1Value χ - linearL1Estimator N X a χ =
        ∑ r ∈ coprimeResidues N, AXIOM_charEval χ r * h r := by
    intro χ
    have hL1 : AXIOM_L1Value χ =
        ∑ x ∈ coprimeResidues N, AXIOM_charEval χ x * (f_N x : ℂ) := hf_rep χ
    have hlin : linearL1Estimator N X a χ =
        ∑ x ∈ coprimeResidues N, AXIOM_charEval χ x * g x := by
      unfold linearL1Estimator
      rw [Finset.sum_filter]
      refine Finset.sum_congr rfl (fun x _ => ?_)
      dsimp [g]
      split_ifs <;> ring
    rw [hL1, hlin, ← Finset.sum_sub_distrib]
    refine Finset.sum_congr rfl (fun x _ => ?_)
    dsimp [h]
    ring
  have hparseval :
      linearL1MSE N X a =
        ∑ r ∈ coprimeResidues N, Complex.normSq (h r - c_star) := by
    unfold linearL1MSE
    simp_rw [hdiff_eq]
    exact AXIOM_dirichlet_char_parseval N h c_star hN3 hc_star
  rw [hparseval]
  let L₁ : ℝ := (1 : ℝ) / (2 * (X : ℝ)) + γ_N - 4 * (X : ℝ) / ((N : ℝ) ^ 2)
  let U₂ : ℝ := (1 : ℝ) / (3 * (X : ℝ)) + γ_N
  have hgap : (1 : ℝ) / (7 * (X : ℝ)) ≤ L₁ - U₂ := by
    have hN_ge_100X : 100 * (X : ℝ) ≤ (N : ℝ) := by exact_mod_cast hXN
    have hN_sq : 10000 * (X : ℝ) ^ 2 ≤ (N : ℝ) ^ 2 := by nlinarith
    have herr : 4 * (X : ℝ) / ((N : ℝ) ^ 2) ≤ (1 : ℝ) / (2500 * (X : ℝ)) := by
      rw [div_le_div_iff₀ (by positivity) (by positivity)]
      nlinarith
    have hsub_eq : L₁ - U₂ = (1 : ℝ) / (6 * (X : ℝ)) - 4 * (X : ℝ) / ((N : ℝ) ^ 2) := by
      dsimp [L₁, U₂]; field_simp; ring
    have hfrac : (1 : ℝ) / (7 * (X : ℝ)) ≤ (1 : ℝ) / (6 * (X : ℝ)) - (1 : ℝ) / (2500 * (X : ℝ)) := by
      rw [show (1 : ℝ) / (6 * (X : ℝ)) - (1 : ℝ) / (2500 * (X : ℝ)) =
            (1247 : ℝ) / (7500 * (X : ℝ)) by field_simp; ring]
      rw [div_le_div_iff₀ (by positivity) (by positivity)]
      linarith
    linarith
  have hre_sq_le : ∀ z : ℂ, z.re ^ 2 ≤ Complex.normSq z := by
    intro z
    rw [Complex.normSq_apply]
    nlinarith [sq_nonneg z.im]
  have hhalf : (1 : ℝ) / (14 * (X : ℝ)) = ((1 : ℝ) / (7 * (X : ℝ))) / 2 := by ring
  by_cases hmid : c_star.re ≤ (L₁ + U₂) / 2
  · let I₁ := (coprimeResidues N).filter (fun r => X < r ∧ r < X + X)
    have hcard₁ : (X : ℝ) / 3 ≤ (I₁.card : ℝ) :=
      coprime_interval_card_bound hp hq hp5 hq5 hN hX20 (le_refl X) (by omega)
    have hterm₁ : ∀ r ∈ I₁,
        ((1 : ℝ) / (14 * (X : ℝ))) ^ 2 ≤ Complex.normSq (h r - c_star) := by
      intro r hr
      simp only [I₁, coprimeResidues, Finset.mem_filter, Finset.mem_range] at hr
      obtain ⟨⟨hrN, hr1, hcop⟩, hr_gt, hr_lt⟩ := hr
      have hg0 : g r = 0 := if_neg (by omega)
      have hhr : h r = (f_N r : ℂ) := by dsimp [h]; rw [hg0, sub_zero]
      have hf_lo : L₁ < f_N r := by
        have hfb := (hf_bounds r hr1 hrN hcop).1
        have hr_pos : (0 : ℝ) < (r : ℝ) := by positivity
        have hr_lt_2X : (r : ℝ) < 2 * (X : ℝ) := by
          have : r < 2 * X := by omega
          exact_mod_cast this
        have hinv : (1 : ℝ) / (2 * (X : ℝ)) < (1 : ℝ) / (r : ℝ) :=
          one_div_lt_one_div_of_lt hr_pos hr_lt_2X
        have htail : 2 * (r : ℝ) / ((N : ℝ) ^ 2) < 4 * (X : ℝ) / ((N : ℝ) ^ 2) :=
          div_lt_div_of_pos_right (by linarith) (by positivity)
        dsimp [L₁]
        linarith
      have hdiff_ge : (1 : ℝ) / (14 * (X : ℝ)) ≤ f_N r - c_star.re := by linarith
      have hsq : ((1 : ℝ) / (14 * (X : ℝ))) ^ 2 ≤ (f_N r - c_star.re) ^ 2 :=
        pow_le_pow_left₀ (by positivity) hdiff_ge 2
      have hre_eq : (h r - c_star).re = f_N r - c_star.re := by
        rw [hhr]; simp
      exact hsq.trans (hre_eq ▸ hre_sq_le (h r - c_star))
    calc
      (1 : ℝ) / (588 * (X : ℝ))
          = ((X : ℝ) / 3) * ((1 : ℝ) / (14 * (X : ℝ))) ^ 2 := by field_simp; ring
      _ ≤ (I₁.card : ℝ) * ((1 : ℝ) / (14 * (X : ℝ))) ^ 2 :=
          mul_le_mul_of_nonneg_right hcard₁ (by positivity)
      _ = ∑ _r ∈ I₁, ((1 : ℝ) / (14 * (X : ℝ))) ^ 2 := by simp
      _ ≤ ∑ r ∈ I₁, Complex.normSq (h r - c_star) := Finset.sum_le_sum hterm₁
      _ ≤ ∑ r ∈ coprimeResidues N, Complex.normSq (h r - c_star) :=
          Finset.sum_le_sum_of_subset_of_nonneg (Finset.filter_subset _ _)
            (fun _ _ _ => Complex.normSq_nonneg _)
  · push Not at hmid
    let I₂ := (coprimeResidues N).filter (fun r => 3 * X < r ∧ r < 3 * X + X)
    have hcard₂ : (X : ℝ) / 3 ≤ (I₂.card : ℝ) :=
      coprime_interval_card_bound hp hq hp5 hq5 hN hX20 (by omega) (by omega)
    have hterm₂ : ∀ r ∈ I₂,
        ((1 : ℝ) / (14 * (X : ℝ))) ^ 2 ≤ Complex.normSq (h r - c_star) := by
      intro r hr
      simp only [I₂, coprimeResidues, Finset.mem_filter, Finset.mem_range] at hr
      obtain ⟨⟨hrN, hr1, hcop⟩, hr_gt, hr_lt⟩ := hr
      have hg0 : g r = 0 := if_neg (by omega)
      have hhr : h r = (f_N r : ℂ) := by dsimp [h]; rw [hg0, sub_zero]
      have hf_hi : f_N r < U₂ := by
        have hfb := (hf_bounds r hr1 hrN hcop).2
        have hr_gt_3X : 3 * (X : ℝ) < (r : ℝ) := by exact_mod_cast hr_gt
        have hinv : (1 : ℝ) / (r : ℝ) < (1 : ℝ) / (3 * (X : ℝ)) :=
          one_div_lt_one_div_of_lt (by positivity) hr_gt_3X
        dsimp [U₂]
        linarith
      have hdiff_ge : (1 : ℝ) / (14 * (X : ℝ)) ≤ c_star.re - f_N r := by linarith
      have hsq : ((1 : ℝ) / (14 * (X : ℝ))) ^ 2 ≤ (f_N r - c_star.re) ^ 2 := by
        have hsq' : ((1 : ℝ) / (14 * (X : ℝ))) ^ 2 ≤ (c_star.re - f_N r) ^ 2 :=
          pow_le_pow_left₀ (by positivity) hdiff_ge 2
        linarith [show (c_star.re - f_N r) ^ 2 = (f_N r - c_star.re) ^ 2 by ring]
      have hre_eq : (h r - c_star).re = f_N r - c_star.re := by
        rw [hhr]; simp
      exact hsq.trans (hre_eq ▸ hre_sq_le (h r - c_star))
    calc
      (1 : ℝ) / (588 * (X : ℝ))
          = ((X : ℝ) / 3) * ((1 : ℝ) / (14 * (X : ℝ))) ^ 2 := by field_simp; ring
      _ ≤ (I₂.card : ℝ) * ((1 : ℝ) / (14 * (X : ℝ))) ^ 2 :=
          mul_le_mul_of_nonneg_right hcard₂ (by positivity)
      _ = ∑ _r ∈ I₂, ((1 : ℝ) / (14 * (X : ℝ))) ^ 2 := by simp
      _ ≤ ∑ r ∈ I₂, Complex.normSq (h r - c_star) := Finset.sum_le_sum hterm₂
      _ ≤ ∑ r ∈ coprimeResidues N, Complex.normSq (h r - c_star) :=
          Finset.sum_le_sum_of_subset_of_nonneg (Finset.filter_subset _ _)
            (fun _ _ _ => Complex.normSq_nonneg _)

end Classiquant.Reductions.DigammaParsevalWall
