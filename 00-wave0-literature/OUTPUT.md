# Wave 0 Literature Scan — Black-Box Theorem Statements (2024–Late 2026)

> **Process Rule:** Wave 0 is strictly closed. All results below are recorded **solely at the theorem-statement / status level** as black boxes. Neither the coordinator nor any subagent may search for, load, or work through external proofs of these papers, nor run any further web searches.

---

## 1. Lattice Cryptography & Quantum Lattice Algorithms (2024–Late 2026)

### 1.1 Retracted Claim (Important Negative Guardrail)
- **Yilei Wang / Chen (April 2024 — RETRACTED):** Preprint *"Quantum Algorithms for Lattice Problems"* claimed a polynomial-time quantum algorithm for $\mathrm{LWE}$ with polynomial modulus-noise ratios (and hence poly-factor $\mathrm{GapSVP}$ and $\mathrm{SIVP}$). **Retracted** within days after Hongxun Wu and Thomas Vidick independently identified a fatal flaw in Step 9. **Status: FALSE / RETRACTED — never cite or rely on poly-time quantum LWE.**

### 1.2 Structured / Module Lattice Quantum Algorithms & Reductions (November 30, 2026 Suite)
Four papers released with Lean 4 formalizations (`P01`–`P04`), treated strictly at the statement level:
- **L1 (`P01` — *"Galactic quasi-polynomial quantum algorithms for integral and module lattices"*):**
  - *Dual Gaussian Sampler:* Quantum algorithm achieving discrete Gaussian sampling down to widths $O(\sqrt{m})$ on the dual of integral/structured lattices in the stated parameter regime ($m \approx k n$).
  - *Module Lattice Approximation:* Over power-of-two cyclotomic rings $R = \mathbb{Z}[x]/(x^n + 1)$ of degree $n$ and module rank $k$, there is a quantum algorithm running in asymptotic time roughly $2^{O(k^4 + k^2 \log n)^2}$ (quasi-polynomial in $n$ for fixed or polylogarithmic module rank $k \le \log^{O(1)} n$, exponential in $k$ with large "galactic" constants; proven for asymptotic families such as $n \ge 2^{29}$ and restricted polynomial moduli $q$) that approximates $\mathrm{SVP}$, $\mathrm{SIVP}$, and $\mathrm{CVP}$ on rank-$k$ module lattices within a factor linear in the $\mathbb{Z}$-dimension $O(kn)$, and attacks asymptotic random search $\mathrm{Module\text{-}LWE}$, $\mathrm{Module\text{-}SIS}$, and $\mathrm{NTRU}$ submodules in those regimes.
  - *Non-applicability to fixed-$n$ high-$k$ regimes:* Does *not* give polynomial or subexponential attacks as $k$ grows at fixed $n$ (e.g., $n = 256$).
- **L2 (`P02` — *"Approximate search SVP reduces to SIS and SIVP and, quantumly, to LWE and GapSVP"*):**
  - Establishes classical worst-case/problem-to-problem reductions from approximate **Search $\mathrm{SVP}$** to $\mathrm{SIS}$ and $\mathrm{SIVP}$, and quantum reductions extending from approximate Search $\mathrm{SVP}$ to $\mathrm{LWE}$ and $\mathrm{GapSVP}$.
- **L3 (`P03` — *"A converse of the dual attack, and a quantum equivalence of SIVP and LWE at small noise rates"*):**
  - *Converse of the Dual Attack:* If a (non-quantum-advice) circuit distinguishes Gaussian noise modulo a fixed lattice from the uniform distribution, a quantum algorithm can find a short nonzero vector in the dual lattice.
  - Establishes a quantum equivalence between $\mathrm{SIVP}$ and $\mathrm{LWE}$ at small noise rates.
- **L4 (`P04` — *"Public-key encryption from GapSVP within $\tilde{O}(n)$, classically: an adaptive reduction to decision LWE in dimension $kn$ with exponential modulus"*):**
  - Constructs a purely **classical** adaptive reduction from $\mathrm{GapSVP}_{\tilde{O}(n)}$ to decision $\mathrm{LWE}$ in dimension $kn$ with exponential modulus, yielding classical public-key encryption from $\mathrm{GapSVP}_{\tilde{O}(n)}$.

---

## 2. Algorithmic Number Theory Breakthroughs (2024–Late 2026)

- **N1 (Regev 2023 + Pilatte 2024 — Unconditional Multi-Dimensional Quantum Factoring):**
  - Pilatte (2024) removed heuristic number-theoretic assumptions (via zero-density estimates) from Regev's multi-dimensional quantum factoring/DLP framework, establishing unconditional correctness of low-gate-count amortized/multi-dimensional quantum factoring.
- **N2 (November 25, 2026 — *"Unconditional Integer Factorization in Time $L_N[1/3, O(1)]$"*):**
  - An unconditional, zero-error Las Vegas classical algorithm on a uniform multitape Turing machine computes the complete prime factorization of every integer $N \ge 2$ in worst-case expected time $L_N[1/3, 105]$ and deterministic space $L_N[1/3, 40]$, where $L_x[\alpha, c] = \exp(c (\ln x)^\alpha (\ln \ln x)^{1-\alpha})$ (matching the heuristic GNFS $1/3$ exponent unconditionally without GRH).
- **N3 (November 25, 2026 — Companion Classical Number Theory Statements):**
  - Deterministic integer factorization in $O(\exp(3 (\ln N)^{3/4}))$ bit operations + unconditional deterministic quadratic-nonresidue construction without GRH; and sub-quasi-polynomial classical discrete logarithm bounds in finite fields of fixed small characteristic.

---

## 3. Decoded Quantum Interferometry & Recent Dequantization Frontier (2024–2026)

- **D1 (Jordan et al. 2024–2025 — Decoded Quantum Interferometry / Optimal Polynomial Intersection):**
  - *Optimal Polynomial Intersection ($\mathrm{OPI}$):* Given $n < p$ ($p$ prime) and subsets $S_1, \dots, S_{p-1} \subseteq \mathbb{F}_p$, find $\deg(Q) \le n-1$ maximizing $|\{y \in \{1,\dots,p-1\} : Q(y) \in S_y\}|$.
  - *DQI Theorem Statement:* Using the QFT over $\mathbb{F}_p$ to reduce coherent amplitude amplification of high-intersection polynomials to bounded-distance syndrome decoding of the dual Reed–Solomon code (up to decoding radius $\ell$), DQI achieves polynomial-time quantum approximation ratios on structured $\mathrm{OPI}$ / sparse Max-LINSAT instances strictly exceeding known polynomial-time classical algorithms (governed by the semicircle law relating achievable objective fraction to dual decoding radius $\ell$).
  - *Dequantization status (through late 2026):* Generic polynomial-time classical dequantization of core $\mathrm{OPI}$-based DQI remains open (though special average-case / $\mathrm{SIS}_\infty$ / MDS-code sub-regimes have seen partial classical progress).
