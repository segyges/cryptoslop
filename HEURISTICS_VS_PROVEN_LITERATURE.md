# Heuristics vs. Proven Literature in Shor-Family Dequantization & Index Calculus

*Recorded: 2026-12-03 (Pre-Wave 18a Literature Audit)*

This document permanently records which algorithmic and number-theoretic heuristics in our Shor-family (`Factoring`, `DLP`, `ECDLP`, `ClassGroup`) reductions **already have rigorous proofs in published mathematics** vs. which **remain genuinely unproven in the literature** (and must either be proved via `G1` mixed-radix pencils or bypassed via unconditional reductions).

---

## 1. Proven Theorems in Published Literature (Zero Unproven Heuristics)

### 1.1 Sparse & Block Linear Algebra Over Arbitrary Finite Fields (`BW` / `LA`)
- **Wiedemann (1986, *IEEE Trans. Inform. Theory*):** Scalar Krylov minimal-polynomial / kernel solver on sparse $N \times N$ matrices over any finite field $\mathbb{F}_q$ with rigorous randomized bounds via diagonal preconditioning.
- **Kaltofen (1995, *Math. Comp.*); Villard (1997 / 2000); Kaltofen & Villard (2001/2004); Chen, Eberly, Kaltofen, Saunders, Turner, & Villard (`CEKSTV02`, 2002, *Linear Algebra Appl.*, *"Efficient matrix preconditioners for black box linear algebra"*):**
  - **Proven Result:** Coppersmith's **Block Wiedemann** algorithm is **100% rigorously proven (Las Vegas)** over *every* finite field—including small fields such as **$\mathbb{F}_2$** (`RSA` `LA`) and prime fields **$\mathbb{F}_r$** (`DLP` `LA`)—when paired with lightweight sparse/Toeplitz/diagonal algebraic preconditioners that enforce nonderogacy / controlled invariant factors.
  - **What Remains Heuristic in Practical `LA`:** Only **Structured Gaussian Elimination (`SGE` / Cavallar filtering)** fill-in constants ($\gamma_{\mathrm{SGE}} \approx 2^{7.2}$ at row weight $w = 200$). Skipping `SGE` and running preconditioned Wiedemann/Block Wiedemann directly on the raw relation matrix is 100% rigorous and costs only $\sim +2$ bits in balanced $T_{\mathrm{pre}}$.

### 1.2 Hypergraph `2-Core` Emergence & Large-Prime Variations (`kLP`)
- **Croot, Granville, Pemantle, & Tetali (`CGPT12`, 2012, *Annals of Mathematics*, *"Sharp Transitions in Making Squares"*):**
  - **Proven Result:** Rigorously proves the **sharp phase transition for hypergraph 2-core emergence** and linear-dependency (`square`) formation in random smooth-number / index-calculus relation collection, governed by exact differential equations and self-correcting martingales.
  - **Scope Caveat:** `CGPT12` proves 2-core cycle emergence on **uniform random smooth integers** (directly applicable to Dixon/Pomerance random-squares, `Cl(Δ)` random reduced ideals, and `G1` mixed-radix AP ensembles). Inside single-polynomial `NFS`/`SexTNFS`, large-prime edge independence still inherits polynomial thin-set correlation ($\mathsf{H}_{\mathrm{thin}}$).

### 1.3 Extension-Field `ECDLP` ($E(\mathbb{F}_{q^n})$) Including `2-LP`, & `GHS` Curve Jacobians
- **Claus Diem (2011, *Compositio Mathematica*, *"On the discrete logarithm problem in elliptic curves"*; and 2013, *Algebra & Number Theory*, *"On the discrete logarithm problem in elliptic curves II"*):**
  - **Proven Result:** Constructs and **100% rigorously proves (zero heuristics, in `ZFC`)** index-calculus algorithms for `ECDLP` over finite extension fields $\mathbb{F}_{q^n}$—**explicitly including a rigorous Double-Large-Prime (`2-LP`) variation** and subexponential $\tilde{O}(L_{q^n}[\alpha])$ bounds across growing-$n$ regimes—by saturating improper sub-sum components of Semaev's summation polynomials and bounding fiber sizes via Weil/Deligne algebraic geometry.
- **Kosters & Yeo (2015, *"Notes on summation polynomials"*); Huang, Kosters, & Yeo:**
  - **Proven Negative Warning on `F4` Heuristics:** Proves structural anomalies (e.g., hidden trace/group morphisms creating unexpected linear/low-degree components and breaking generic behavior) that **refute naive universal low first-fall / degree-of-regularity `F4` heuristics** across arbitrary extension parameters. Thus `ZFC`-rigorous Semaev solvers must bound elimination via **Bézout / Lazard (1983) $u$-resultants** rather than heuristic `F4` regularity.
- **Enge & Gaudry (2002, *Acta Arithmetica*, *"A general framework for subexponential discrete logarithm algorithms"*):**
  - **Proven Result:** Establishes a **100% rigorous (heuristic-free) $L[1/2]$ index-calculus framework** for abelian groups with proven smoothness densities and random group blinding—directly covering **high-genus curve Jacobians $J_C(\mathbb{F}_p)$ (`GHS` Weil-descent covers)** in `ZFC` ($L_{p^g}[1/2, \sqrt{2}]$) via Weil's Riemann Hypothesis for curves.

### 1.4 Smoothness Extraction (`ECM` & Remainder Trees) and Rigorous Finite-Field `DLP` Regimes
- **Lenstra (1987, *Annals of Mathematics*, *"Factoring integers with elliptic curves"*):**
  - **Proven Result:** `ECM`'s $L_q[1/2, \sqrt{2}]$ runtime is **rigorously proven on average for uniform random integers** in $[1, X]$ (relying on Deuring's theorem for elliptic curves over $\mathbb{F}_p$; only *worst-case fixed* integers $N$ require heuristic smooth-order distribution in Hasse intervals). Because online `DLP` Stage 1 tests uniform random residues $h g^t \bmod p$, average-case `ECM` applies directly; alternatively, **Bernstein (2004)** scaled remainder trees test batch smoothness **deterministically** with zero heuristics.
- **Pomerance (1987, *EUROCRYPT / Math. Comp.*):** Rigorous $L_p[1/2, \sqrt{2}]$ discrete logarithm in prime fields $\mathbb{F}_p^*$ (`ZFC`).
- **Kleinjung & Wesolowski (2019 / 2021, *Journal of the American Mathematical Society*, *"Discrete logarithms in quasi-polynomial time in finite fields of fixed characteristic"*):**
  - **Proven Result:** Replaces heuristic descent assumptions in small/fixed characteristic (`BGJT` / Granger–Joux–Kleinjung–Vitse) with a **100% rigorous quasi-polynomial proof** ($(p^n)^{2\log_2 n + O(1)}$ expected time).

---

## 2. Genuinely Unproven Heuristics in Published Literature (Open Walls)

### 2.1 Thin-Set Smoothness of Fixed Binary Forms ($\mathsf{H}_{\mathrm{thin}}$) — The `BBDT12` Barrier
- **Balog, Blomer, Dartyge, & Tenenbaum (`BBDT12`, 2012, *Commentarii Mathematici Helvetici*, *"Friable values of binary forms"*):**
  - **Best Proven Threshold:** For a general irreducible integral binary form $F(a,b) \in \mathbb{Z}[a,b]$ of degree $g$, positive-density smoothness $\Psi_F(x, y) \asymp x^2$ is proven unconditionally **only down to $y = x^{g - 2 + \varepsilon}$** (e.g., **$y = x^{2 + \varepsilon}$** for degree $g = 4$).
  - **Why Fixed-Degree `NFS` / `SexTNFS` Remains Unproven in Literature:** Standard single-polynomial `GNFS` ($g \to \infty$) and fixed-degree `SexTNFS` (`BN254` $\deg = 8$, `BLS12-381` $\deg = 12$) require sub-exponential smoothness bounds **$y = L_Q[1/3] = x^{o(1)} \ll x^{g-2}$**, exponentially below `BBDT12` (a cousin of the open Bunyakovsky / Schinzel problems).
  - **Our Program's Bypass (`Branch 36`, `Branch 100`, `Branch 102`):** Replacing a single fixed polynomial with a **growing-degree $(d-1)$-parameter mixed-radix pencil** $f_{\mathbf{u}}(x) = f_0(x) + (x-m)\sum_{i=1}^{d-1} u_i x^{i-1}$ collapses the arithmetic-progression modulus to $|q_0| = |a-bm|b \ll X_{\max}^{1/2}$, allowing **`G1` (`Dirichlet GRH`)** to prove exact Dickman $\rho(u)$ counts unconditionally (`1.9230` `GNFS`, `1.9019` `MNFS`, `1.6386` `Coppersmith Factory`) with **zero $\mathsf{H}_{\mathrm{thin}}$**.

### 2.2 Rigorous $L_p[1/3, c]$ Discrete Logarithm in Prime & Large-Characteristic Fields
- **Literature Status:** Despite `N2` (`Nov 2026`, unconditional $L_N[1/3, 105]$ integer factoring), **standard `GNFS-DL` / `SexTNFS` in $\mathbb{F}_p^*$ and large-characteristic $\mathbb{F}_{p^k}^*$ remains heuristic at $L[1/3]$ in published literature**, due to:
  1. Thin-set smoothness ($\mathsf{H}_{\mathrm{thin}}$), especially during fixed-field special-$q$ descent; and
  2. **Schirokauer Map Obstructions (`Schirokauer 1993 / 2005`):** Constructive $\ell$-adic logarithm linearizations require $\gcd(h_K, r) = 1$ (class-number coprimality) and controlled wild ramification at primes $\mathfrak{r} \mid r$ dividing $\Delta_K$. *(Note: for pure **existence** of virtual logarithms $A_G$ over the prime field $\mathbb{F}_r$, $\mathbb{F}_r$-vector-space splitting bypasses $\gcd(h_K, r)=1$; for constructive `G1`-unconditional $L_p[1/3]$ `DLP`, see Wave 18a `Branches 99, 100, 102`.)*

### 2.3 Sign-Homomorphism Non-Degeneracy ($\mathsf{H}_{\mathrm{sign}}$) at Optimal `GNFS` Constants
- In `Factoring` (`Branch 36` `T32.1`, `Branch 45` `T33.2`), `G1` + Stark (1974) + mixed-radix pencils prove relation collection and algebraic squareness at $c = 1.9019$ with zero heuristics, leaving only $\mathsf{H}_{\mathrm{sign}}$ ($\exists v \in \ker_{\mathbb{F}_2}(M_{\mathrm{aug}})$ with $X(v) \not\equiv \pm Y(v) \pmod N$) between `G1`-proved $L_N[1/2, 1]$ (`28`) / `N2` $L_N[1/3, 105]$ and `G1`-proved $L_N[1/3, 1.9019]$.
