# Branch 32 — Attacking the Surviving Linear-$\ell$ `OPI` Search Gap: Classical Solvers, Structured Dichotomy, and Obstructions

## Executive Verdict: `PROVED`

- **Guruswami–Sudan / Koetter–Vardy Vacuity (`[Proved]`, Thm 1.1):** For *every* nonnegative Koetter–Vardy multiplicity matrix $S \in \mathbb{R}_{\ge 0}^{m \times p}$ supported on $\{S_i\}$ ($|S_i| = r = \mu p$), Cauchy–Schwarz bounds the average score of a $100\%$-satisfying polynomial by $(r R)^{-1/2}$ times the KV decoding threshold $\sqrt{n-1}\|S\|_F$. Whenever $\mu n \ge 1$ (all constant $(R, \mu) \in (0, 1)^2$ for $m \ge 1/(\mu R)$, including $(\mu=1/2, R=0.5)$), GS/KV is **unconditionally vacuous** ($\sqrt{r R} \ge 1$). Only in the sub-constant-$\mu$ planted regime $r R < 1$ ($\mu < 1/(Rp)$) does GS recover planted polynomials $F^* > \sqrt{r R}$ in `P`, beating both `Interp-Rand` ($R$) and DQI ($R/2$).
- **MDS $n$-Wise Independence Kills Degree-$n$ SOS, Sherali–Adams, Spectral SDP, & Local Search (`[Proved]`, Thm 1.2):** Because $C = \mathrm{RS}(m, n)$ is MDS ($d^\perp = n + 1$), the product distribution $\prod_{i=1}^m U(S_i)$ is an **exact** feasible pseudo-expectation of value $F = 1.0000$ for **$n$-round Sherali–Adams** and **degree-$n$ codeword-basis SOS** (and primal-basis / unit-circle Fourier SOS cannot represent a single constraint below degree $n$). Likewise, every 1-coordinate swap in $S_1 \times \dots \times S_n$ randomizes all $m - n$ dependent coordinates, capping polynomial-time local search at $F_{\mathrm{Interp}} + O(\sqrt{\ln m / m})$.
- **Structured `OPI` Dichotomy (`[Proved]`, Thm 1.3):** Unshifted uniform/biased Legendre `OPI` ($S_i = \mathrm{QR}_p$ on $\rho m$ coords) is solved to $\max(\rho, 1-\rho)$ in $O(\log^2 p)$ deterministic time (via `G1` QNR), hitting $1.0000$ at $\rho = 1$, whereas randomly shifted/signed Legendre has flat additive Fourier spectrum $|\widehat{\mathbf{1}_{S_i}}(a)| = \frac{1}{2\sqrt{p}}$. For **Interval `OPI`** ($S_i = [c_i - \Delta, c_i + \Delta] \pmod p$, $|\widehat{\mathbf{1}_{S_i}}(\pm 1)| = \frac{\sin(\pi\mu)}{\pi}$), exact reduction to $\mathrm{CVP}_\infty$ in the Construction-A lattice $\mathcal{L}_C = C + p\mathbb{Z}^m$ yields polynomial-time `LLL-Interval-OPI` hitting **$F = 1.0000$** whenever $p \ge C \mu^{-1/R} 2^{m/(2R)}$ (and sub-exponential $2^{\tilde{O}(m^{1-\alpha}/R)}$ BKZ at $p = 2^{m^\alpha}$), while hitting the $\beta = \Theta(m/R)$ ($2^{\Theta(m)}$) wall at canonical $p = m + 1$.
- **Sharp Single-Exponential Search (`[Proved]`, Thm 1.4):** Explicit $O(m)$-space `Interp-Sample` hits $F_{\mathrm{DQI}}(R, \mu)$ on random-subset `OPI` in time $\tilde{O}(2^{(1-R) D_{\mathrm{KL},2}(q\|\mu) m})$ ($q = \frac{F_{\mathrm{DQI}}-R}{1-R}$), giving **$2^{0.2159 m}$** at $(\mu=1/2, R=0.5)$—a **$3\times$ exponent reduction** over naive sampling ($2^{0.6454 m}$), a **$\Theta(\log m)\times$ exponent reduction** over brute force $p^n = 2^{0.5 m \log_2 m}$, and strictly faster than bucketed MITM/Wagner ($2^{0.3660 m}$).
- **Information-Theoretic Optimum & Exact OGP Phase Transition (`[Proved]`, Thm 2.1):** An exact binomial cancellation $(1-\frac{1}{p})(1-\frac{1-\mu}{\mu(p-1)}) = 1-\frac{1}{\mu p}$ proves **$F_{\max}(R, \mu) = 1.0000$ w.h.p.** with **NO overlap gap** on $[0, R)$ across all constant $(R, \mu) \in (0, 1)^2$ as $p = m+1 \to \infty$ (so DQI's $0.9330$ leaves a $0.0670$ gap below $F_{\max} = 1$, and OGP is *not* the barrier here!). Conversely, when $R \ln p < \ln(1/\mu)$ (e.g., $\mu = p^{-\alpha}$ with $\alpha \in (R, 1)$, where $F_{\max} = R/\alpha < 1$), near-optimal solutions exhibit a sharp **Overlap-Gap Property** on $(\frac{2\alpha\varepsilon}{1-\alpha}, R)$.

---

## 1. Main Findings, Theorems & Self-Contained Proofs

Let prime $p \ge 3$, evaluation points $\alpha_1, \dots, \alpha_m \in \mathbb{F}_p$ ($m \le p$, canonically $m = p - 1$), degree bound $n = R m \in [1, m-1]$ ($C = \mathrm{RS}(m, n) \subset \mathbb{F}_p^m$), and target subsets $S_1, \dots, S_m \subset \mathbb{F}_p$ of uniform size $r = \mu p \in [1, p-1]$. Maximize $f(P) := \sum_{i=1}^m \mathbf{1}_{S_i}(P(\alpha_i))$ over $P \in \mathbb{F}_p[X]_{<n}$. Recall (`29` Thm 1.2):
$$F_{\mathrm{Interp}}(R, \mu) = R + (1-R)\mu, \qquad F_{\mathrm{DQI}}(R, \mu) = \begin{cases} \left(\sqrt{\mu(1 - R/2)} + \sqrt{(1-\mu)R/2}\right)^2 & \text{if } R/2 \le 1-\mu, \\ 1 & \text{if } R/2 > 1-\mu. \end{cases}$$

### 1.1 Guruswami–Sudan / Koetter–Vardy Algebraic List Recovery

**Theorem 1.1 (`[Proved]` — Exact GS/KV Threshold & Vacuity in $\mathcal{G}_{\mathrm{OPI}}$).**
1. *(Uniform GS List Recovery):* On any `OPI` instance, Guruswami–Sudan list recovery runs in $\mathrm{poly}(m, r, s)$ time and outputs all $P \in \mathbb{F}_p[X]_{<n}$ satisfying $f(P)/m > F_{\mathrm{GS}}(R, \mu) := \sqrt{r R} = \sqrt{\mu p R}$ (as multiplicity $s \to \infty$).
2. *(Universal Koetter–Vardy Barrier):* Let $S = (S_{i,y}) \in \mathbb{R}_{\ge 0}^{m \times p}$ be **any** nonzero soft-decision multiplicity matrix supported on $\{(i, y) : y \in S_i\}$, with Frobenius norm $\|S\|_F = (\sum_{i,y} S_{i,y}^2)^{1/2}$ and KV score $\mathrm{Score}_S(P) := \sum_{i=1}^m S_{i, P(\alpha_i)}$. If $S_1, \dots, S_m \sim \binom{\mathbb{F}_p}{r}$ independently and $P$ is any uniformly random $100\%$-satisfying polynomial ($f(P) = m$), then:
   $$\frac{\mathbb{E}[\mathrm{Score}_S(P)]}{\sqrt{(n-1)}\|S\|_F} \le \sqrt{\frac{m}{r(n-1)}} \sim \frac{1}{\sqrt{r R}}.$$
   Consequently, whenever $\mu n \ge 1$ (which holds for **all** constant $(R, \mu) \in (0, 1)^2$ and $m \ge 1/(\mu R)$, including $(\mu=1/2, R=0.5)$), $\sqrt{r R} \ge \sqrt{\mu n} \ge 1$, so **both GS and KV are unconditionally vacuous** (cannot even recover a $100\%$-satisfying polynomial). Subsampling $S_i' \subseteq S_i$ of size $r' \le r$ strictly worsens the required fraction to $F > r\sqrt{R/r'}$.
3. *(Planted Small-List Window):* Conversely, when $r R < 1$ ($\mu < 1/(Rp)$) and a planted polynomial $P^*$ exists with $f(P^*)/m = F^* > \sqrt{r R}$, GS recovers $P^*$ in deterministic `P`, strictly beating both `Interp-Rand` ($R + o(1)$) and DQI ($R/2 + o(1)$); on random $S_i$ without a planted solution, $F_{\max} = R + O(\frac{\ln r}{\ln p}) < \sqrt{r R}$, so GS returns $\emptyset$.

*Proof.* **(1)** Interpolating $Q(X, Y) \not\equiv 0$ of $(1, n-1)$-weighted degree $\le D$ vanishing to order $s$ at all $m r$ points $\{(\alpha_i, y) : y \in S_i\}$ requires $\binom{D+2}{2}/(n-1) \approx \frac{D^2}{2(n-1)} > m r \binom{s+1}{2}$, i.e., $D > s\sqrt{m r (n-1)}(1+o(1))$. Any $P$ with $f(P) = t$ makes $Q(X, P(X))$ have $\ge s t$ roots; $s t > D$ forces $(Y - P(X)) \mid Q(X, Y)$, yielding $t/m > \sqrt{r R}$. **(2)** By symmetry of $S_i$, each $P(\alpha_i)$ is marginally uniform on $S_i$, so $\mathbb{E}[\mathrm{Score}_S(P)] = \frac{1}{r}\sum_{i=1}^m \sum_{y \in S_i} S_{i,y} = \frac{1}{r}\|S\|_1$. By Cauchy–Schwarz over the $m r$ nonzero entries, $\|S\|_1 \le \sqrt{m r}\|S\|_F$, giving $\mathbb{E}[\mathrm{Score}_S(P)] \le \sqrt{m/r}\|S\|_F$. Comparing against KV's decoding threshold $\sqrt{2(n-1)C(S)} \ge \sqrt{n-1}\|S\|_F$ gives the ratio $\le \sqrt{m/(r(n-1))}$. Subsampling $S_i'$ of size $r'$ yields expected agreement $F m (r'/r)$, requiring $F m (r'/r) > m\sqrt{r' R} \iff F > r\sqrt{R/r'}$, minimized at $r' = r$. **(3)** For $r = O(1), p = m+1$, $\binom{m}{Fm} r^{Fm} p^{n - Fm} = p^{(R - F)m + O(m/\log p)} \to 0$ for $F > R + \varepsilon$, so $F_{\max} = R + o(1) < \sqrt{r R}$ for $R < 1/r$. $\blacksquare$

---

### 1.2 MDS $n$-Wise Independence: SOS, Sherali–Adams, Spectral SDP, & Local Search Barriers

**Theorem 1.2 (`[Proved]` — Degree-$n$ Relaxation & Local-Search Walls).**
1. *(Exact $n$-Round Sherali–Adams & Degree-$n$ Codeword SOS Integrality Collapse):* Encode $v \in \mathbb{F}_p^m$ via one-hot indicators $X_{i,y} = \mathbf{1}[v_i = y]$ ($i \in [m], y \in \mathbb{F}_p$) or unit-circle Fourier variables $z_i = \omega_p^{v_i} \in \mathbb{T}$. Define $\tilde{\mathbb{E}}[g] := \mathbb{E}_{v \sim \prod_{i=1}^m U(S_i)}[g(v)]$. Then $\tilde{\mathbb{E}}$ is a **100% exact feasible pseudo-expectation** for $n$-round Sherali–Adams and degree-$n$ SOS achieving $\tilde{\mathbb{E}}[f(v)] = m$ ($F = 1.0000$) on **every** `OPI` instance (even unsatisfiable ones), while carrying zero cross-coordinate correlation. Moreover, in the primal coefficient basis $Z_{k,a} = \mathbf{1}[x_k = a]$ (or $\chi_k = \omega_p^{x_k}$), every single objective term $\mathbf{1}_{S_i}(P(\alpha_i))$ has exact degree $n$.
2. *(Local-Search Non-Locality):* Fix any information set $I \subset [m]$ ($|I| = n$) and assignment $y_I \in \prod_{i \in I} S_i$. Changing a single coordinate $y_i \mapsto y_i' \in S_i$ shifts $P(\alpha_j)$ by $L_i(\alpha_j)(y_i' - y_i) \neq 0$ for **every** $j \notin I$. On random-subset `OPI`, any algorithm evaluating at most $T = \mathrm{poly}(m)$ polynomials after fixing $n$ coordinates achieves at most $F \le F_{\mathrm{Interp}}(R, \mu) + \sqrt{\frac{2(1-R)\mu(1-\mu)\ln(T m)}{m}} = F_{\mathrm{Interp}} + O(\sqrt{\frac{\ln m}{m}})$ w.h.p.

*Proof.* **(1)** Since $C = \mathrm{RS}(m, n)$ is MDS, $d^\perp = n + 1$: every nonzero parity check $h \in C^\perp$ has support $|h| \ge n + 1$, and the projection of $C$ onto any subset $I \subset [m]$ of size $|I| \le n$ is all of $\mathbb{F}_p^I$. Hence no codeword constraint $\sum_i h_i v_i \equiv 0 \pmod p$ (equivalently $\prod_i z_i^{h_i} = 1$) has degree $\le n$, and for every $|I| \le n$ the marginal of $\prod_{i=1}^m U(S_i)$ on $I$ is realized by a genuine distribution on $C$ (interpolate from $v_I$). Being a genuine expectation, $\tilde{\mathbb{E}}[q^2] \ge 0$ for all $\deg(q) \le n/2$, all Boolean/one-hot axioms hold, and $\tilde{\mathbb{E}}[f] = m$. In primal variables, $P(\alpha_i) = \sum_{k=0}^{n-1} \alpha_i^k x_k$ has all coefficients $\alpha_i^k \neq 0$ (for $\alpha_i \neq 0$), forcing degree $n$. **(2)** For each evaluated $P$ with $P(\alpha_i) \in S_i$ ($i \in I$), $f(P) - n \sim \mathrm{Bin}((1-R)m, \mu)$ marginally; Hoeffding's inequality plus a union bound over $T$ candidates gives $\Pr[\max_{t \le T} (f(P_t) - n) \ge (1-R)\mu m + \delta m] \le T \exp(-2\delta^2 m / (1-R))$, which is $o(1)$ for $\delta = \sqrt{\frac{(1-R)\ln(Tm)}{2m}}$ (tightened by $\mu(1-\mu)$ via Chernoff). $\blacksquare$

---

### 1.3 Structured `OPI` Dichotomy: Legendre/QR vs. Interval Construction-A Lattice

**Theorem 1.3 (`[Proved]` — Structured `OPI` Classification & `LLL-Interval-OPI`).**
1. *(Legendre / Quadratic-Residue `OPI`):*
   - If $S_i = \mathrm{QR}_p$ on $\rho m$ coordinates and $\mathrm{QNR}_p$ on $(1-\rho)m$ coordinates (unshifted), then $P(X) \equiv 1$ (if $\rho \ge 1/2$) or $P(X) \equiv g$ (least quadratic nonresidue, found deterministically in $O(\log^2 p)$ time unconditionally by `G1`) achieves $F = \max(\rho, 1-\rho)$ (reaching $1.0000$ at $\rho = 1$, beating both `Interp-Rand` and DQI whenever $\max(\rho, 1-\rho) > F_{\mathrm{DQI}}$).
   - If $S_i = \{y \in \mathbb{F}_p : \chi_2(y - c_i) = \sigma_i\}$ with random shifts $c_i$ and/or balanced random signs $\sigma_i \in \{\pm 1\}$, then $|\widehat{\mathbf{1}_{S_i}}(a)| = \frac{1}{2\sqrt{p}}$ for **all** $a \in \mathbb{F}_p^\times$ (exact flat additive Fourier spectrum, $\|\widehat{\mathbf{1}_{S_i}}\|_1 = \Theta(\sqrt{p})$, matching random subsets), and constant polynomials achieve only $1/2 + O(m^{-1/2})$.
2. *(Interval `OPI` via Construction-A Lattice $\mathcal{L}_C$):* Let $S_i = [c_i - \Delta, c_i + \Delta] \pmod p$ with $\Delta = \frac{\mu p - 1}{2}$ ($|\widehat{\mathbf{1}_{S_i}}(\pm 1)| = \frac{\sin(\pi\mu)}{\pi}$). Define $\mathcal{L}_C := \{z \in \mathbb{Z}^m : z \bmod p \in C\}$ with systematic basis $M_C = \begin{psmallmatrix} I_n & A \\ 0 & p I_{m-n} \end{psmallmatrix}$ ($\det(\mathcal{L}_C) = p^{(1-R)m}$) and dual $\mathcal{L}_C^* = \frac{1}{p}\mathcal{L}_{C^\perp}$. Whenever $\lambda_1(\mathcal{L}_C^*) \ge \kappa \sqrt{m} p^{R-1}$ (which holds w.h.p. with $\kappa = \Omega(1)$ for random linear codes $C$ or generic evaluation points $\alpha_i$, while failing on $\alpha_i = i$ at $p \gg 2^n$ due to finite-difference dual vectors $\Delta^n$):
   - **Polynomial-time `LLL-Interval-OPI`** (`LLL` with $\delta = 3/4$ + Babai Nearest Plane) outputs $z \in \mathcal{L}_C$ with $\|z - c\|_2 \le \frac{2^{m/2}}{\sqrt{3}\kappa\sqrt{m}} p^{1-R}$, satisfying at least a fraction $F \ge 1 - \frac{4 \cdot 2^m}{3\kappa^2 m^2 \mu^2 p^{2R}}$ of all constraints. In particular, for **$p \ge \frac{2}{\kappa \mu} 2^{\frac{m}{2R}}$**, `LLL-Interval-OPI` achieves **$F = 1.0000$ in deterministic `P`** (strictly beating DQI!).
   - **Sub-exponential `BKZ-Interval-OPI`** with blocksize $\beta$ (time $2^{O(\beta)}\mathrm{poly}(m,\log p)$, root Hermite factor $\delta_\beta \le \beta^{1/(2(\beta-1))}$) achieves $F = 1.0000$ whenever $\delta_\beta^m \lesssim \kappa \mu p^R$, i.e., $\frac{\beta}{\ln \beta} \approx \frac{m}{2 R \ln p}$: **sub-exponential $2^{\tilde{O}(m^{1-\alpha}/R)}$** for $p = 2^{m^\alpha}$ ($\alpha \in (0, 1)$), hitting the **$\beta = \Theta(m/R)$ ($2^{\Theta(m)}$) wall** at canonical $p = m + 1$.

*Algorithm `LLL-Interval-OPI` (Pseudocode):*
```text
Input: Systematic generator [I_n | A] of C over F_p, interval centers c = (c_1..c_m) in Z^m.
1. Form m x m integer basis M_C = [[I_n, A], [0, p * I_{m-n}]] of L_C = C + p Z^m.
2. Run LLL(M_C, delta=3/4) (or BKZ(M_C, beta)) to obtain reduced basis B = (b_1..b_m).
3. Run Babai-Nearest-Plane(B, c) to obtain z in L_C; output P(X) interpolating (z_1..z_n mod p).
```

*Proof.* **(1)** The Gauss sum identity $\sum_{y \in \mathbb{F}_p} \chi_2(y) \omega_p^{-ay} = G_p \chi_2(-a)$ ($|G_p| = \sqrt{p}$) gives $|\widehat{\mathbf{1}_{S_i}}(a)| = \frac{1}{2\sqrt{p}}$ for all $a \neq 0$. **(2)** For a $\delta = 3/4$ LLL-reduced basis, $\|b_m^*\| = \|b_m^{\#}\|^{-1} \le \lambda_1(\mathcal{L}_C^*)^{-1}$ (since $b_m^{\#} \in \mathcal{L}_C^* \setminus \{0\}$), and $\|b_i^*\| \le 2^{(m-i)/2}\|b_m^*\|$. Babai's Nearest Plane satisfies $\|z - c\|_2^2 \le \frac{1}{4}\sum_{i=1}^m \|b_i^*\|^2 \le \frac{2^m}{3 \lambda_1(\mathcal{L}_C^*)^2}$. Substituting $\lambda_1(\mathcal{L}_C^*) \ge \kappa\sqrt{m} p^{R-1}$ gives $\|z - c\|_2^2 \le \frac{2^m}{3\kappa^2 m} p^{2(1-R)}$. By Markov's inequality, the number of coordinates with $|z_i - c_i| > \Delta \approx \mu p / 2$ is at most $\|z - c\|_2^2 / \Delta^2 \le \frac{4 \cdot 2^m}{3\kappa^2 m \mu^2 p^{2R}}$; when this is $< 1$, $F = 1.0000$. The BKZ bound replaces $2^{1/2}$ by $\delta_\beta$ via Hanrot–Pujol–Stehlé (2011). $\blacksquare$

---

### 1.4 Sharp Single-Exponential Search (`Interp-Sample`) & Bucketed MITM

*Algorithm `Interp-Sample` (Pseudocode):*
```text
Input: Distinct alpha_1..alpha_m in F_p, sets S_1..S_m (|S_i| = r = mu*p), degree n, target F, trials T.
1. Precompute Lagrange basis matrix L_{i,j} = L_i(alpha_j) for i in [1..n], j in [n+1..m].
2. Repeat T times:
     Sample y_i ~ U(S_i) independently for i = 1..n.
     Compute v_j = sum_{i=1}^n L_{i,j} y_i (mod p) for j = n+1..m (O(m log^2 m) via multipoint eval).
     If n + |{j > n : v_j in S_j}| >= F*m: output P interpolating (alpha_1,y_1)..(alpha_n,y_n).
3. Output best P seen.
```

**Theorem 1.4 (`[Proved]` — Single-Exponential `Interp-Sample` vs. Brute Force & MITM).**
*For any $(R, \mu) \in \mathcal{G}_{\mathrm{OPI}}$ and target $F \in (F_{\mathrm{Interp}}(R, \mu), 1]$ (in particular $F = F_{\mathrm{DQI}}(R, \mu)$), let $q := \frac{F - R}{1 - R} \in (\mu, 1]$ and $c_{\mathrm{IS}}(R, \mu, F) := (1 - R) D_{\mathrm{KL},2}(q \| \mu)$. On random-subset `OPI` ($S_i \sim \binom{\mathbb{F}_p}{r}$ independently, $m \le p$):*
1. *Each trial of `Interp-Sample` succeeds with probability $p_{\mathrm{tail}} = \Pr[\mathrm{Bin}((1-R)m, \mu) \ge q(1-R)m] = \Theta(m^{-1/2}) 2^{-c_{\mathrm{IS}} m}$.*
2. *With constant probability $\ge \frac{1}{4}\exp(-(1-R)(1/\mu - \mu))$ over $(S_1, \dots, S_m)$ (boostable to $1 - o(1)$ by trying $O(\log m)$ random information sets), $N_{\mathrm{fix}}(F) := |\{y \in \prod_{i=1}^n S_i : f(P_y) \ge F m\}| \ge \frac{1}{2} r^n p_{\mathrm{tail}}$, so `Interp-Sample` finds $P$ with $f(P) \ge F m$ in $O(m)$ space and time $\tilde{O}(2^{c_{\mathrm{IS}} m})$.*
3. *At the peak gap $(\mu = 1/2, R = 0.5, F_{\mathrm{DQI}} = \frac{1}{2}+\frac{\sqrt{3}}{4} \approx 0.9330)$, $q = \frac{\sqrt{3}}{2}$, giving **$c_{\mathrm{IS}} = \frac{1}{2}(1 - H_2(\sqrt{3}/2)) \approx 0.2159$** ($2^{0.2159 m}$ time)—strictly beating naive sampling ($2^{0.6454 m}$), brute force ($p^n = 2^{0.5 m \log_2 m}$), and bucketed $K$-tree MITM/Wagner on Interval `OPI` (which quantizes into $2K$ buckets per coordinate and requires $K \cdot (2K)^{t/(1+\log_2 K)} = K \cdot 2^t$ time for $t = (\sqrt{3}-1)m/2 \approx 0.3660 m$, i.e. $2^{0.3660 m}$).*

*Proof.* **(1)** Conditioned on $(y_1, \dots, y_n)$ (hence $P_y$), the indicators $\mathbf{1}_{S_j}(P_y(\alpha_j))$ for $j > n$ are exact i.i.d. $\mathrm{Bernoulli}(\mu)$, giving $p_{\mathrm{tail}}$ by Sanov/Stirling. **(2)** Let $m' = m - n$, $t = \lceil q m' \rceil$. Then $\mathbb{E}[N_{\mathrm{fix}}] = r^n p_{\mathrm{tail}}$. For any distinct $P \neq Q \in \mathbb{F}_p[X]_{<n}$ agreeing on $k_1$ coords in $[1..n]$ and $k_2$ coords in $[n+1..m]$ ($k_1 + k_2 \le n-1$), the events on $[1..n]$ and $[n+1..m]$ are independent. On $[1..n]$, $\Pr[P_{[1..n]}, Q_{[1..n]} \in S_{[1..n]}] = \mu^{2n-k_1}(1-\frac{1-\mu}{\mu(p-1)})^{n-k_1}$. On $[n+1..m]$, let $K$ be the $k_2$ agreed coords; on $K^c$, the pairs $(\mathbf{1}_{S_j}(P(\alpha_j)), \mathbf{1}_{S_j}(Q(\alpha_j)))$ are independent samples without replacement of size 2 from $\{0,1\}^p$, hence **negatively associated** (Joag-Dev & Proschan 1983). Conditioning on $s = \sum_{j \in K} \mathbf{1}_{S_j}(P(\alpha_j))$ gives $\Pr[f_{>n}(P) \ge t, f_{>n}(Q) \ge t \mid s] \le \Pr[\mathrm{Bin}(m'-k_2, \mu) \ge t - s]^2$. Since $p_{\mathrm{tail}} \ge \mu^s \Pr[\mathrm{Bin}(m'-s, \mu) \ge t - s] \ge \mu^s \Pr[\mathrm{Bin}(m'-k_2, \mu) \ge t - s]$, summing over $s$ yields $\Pr[f_{>n}(P)\ge t, f_{>n}(Q)\ge t] \le p_{\mathrm{tail}}^2 (1 - \mu + 1/\mu)^{k_2}$. Multiplying by the MDS pair count $p^{2n} \binom{n}{k_1}\binom{m'}{k_2} p^{-(k_1+k_2)}(1-1/p)^{m-k_1-k_2}(1+o(1))$ (valid for $k_1+k_2 \le n - 3\ln m$; the tail $k_1+k_2 > n - 3\ln m$ is $m^{-\Omega(m)}$) and applying the exact identity $(1-\frac{1}{p})(1-\frac{1-\mu}{\mu(p-1)}) = 1 - \frac{1}{\mu p}$ on $[1..n]$ collapses the $k_1$-sum to $1$, leaving:
$$\frac{\mathbb{E}[N_{\mathrm{fix}}^2]}{(\mathbb{E}[N_{\mathrm{fix}}])^2} \le \frac{1}{r^n p_{\mathrm{tail}}} + \sum_{k_2=0}^{m'} \binom{m'}{k_2}\!\left(\frac{1-\mu+1/\mu}{p}\right)^{k_2}\!\left(1-\frac{1}{p}\right)^{m'-k_2} + o(1) \le \exp\!\left(\frac{(1-R)(1/\mu-\mu)m}{p}\right) + o(1).$$
Paley–Zygmund yields $\Pr[N_{\mathrm{fix}} \ge \frac{1}{2}r^n p_{\mathrm{tail}}] \ge \frac{1}{4}\exp(-(1-R)(1/\mu-\mu))$. **(3)** Direct evaluation of $H_2(\sqrt{3}/2) \approx 0.568239$ gives $c_{\mathrm{IS}} = 0.5(1 - 0.568239) \approx 0.2159$. For bucketed $K$-tree ($K=2^d$) on intervals $[c_j - p/4, c_j + p/4)$, ensuring $K$ remainders sum inside $[0, p/2)$ requires $2K$ buckets per coordinate, so Wagner's $K$-tree costs $K \cdot (2K)^{t/(d+1)} = K \cdot 2^t$ independent of $K$; hitting $F_{\mathrm{DQI}}$ via $n + t + \frac{1}{2}(m - n - t) = F_{\mathrm{DQI}} m$ requires $t/m = \frac{\sqrt{3}-1}{2} \approx 0.3660$. $\blacksquare$

---

### 1.5 Random-Subset `OPI`: Information-Theoretic Optimum $F_{\max}$ & Exact OGP Transition

**Theorem 2.1 (`[Proved]` — Exact $F_{\max}$ & OGP Dichotomy for Random-Subset `OPI`).**
*Let $S_1, \dots, S_m \sim \binom{\mathbb{F}_p}{r}$ independently ($r = \mu p$, $m \le p$), and let $N_m := |\{P \in \mathbb{F}_p[X]_{<n} : f(P) = m\}|$.*
1. *(Over-Parameterized Constant-$(R,\mu)$ Regime — $F_{\max} = 1$, No OGP):* Whenever $R \ln p > \ln(1/\mu) + \omega(1/m)$ (in particular, for **all** constant $(R, \mu) \in (0, 1)^2$ as $p = m + 1 \to \infty$), $\mathbb{E}[N_m] = p^n \mu^m \to \infty$ and $\mathbb{E}[N_m^2]/(\mathbb{E}[N_m])^2 = 1 + o(1)$, so **$F_{\max}(R, \mu) = 1.0000$ with probability $1 - o(1)$**. Moreover, while MDS distance forbids overlap $\rho(P, Q) := \frac{1}{m}|\{i : P(\alpha_i) = Q(\alpha_i)\}| \in (R, 1)$ for all $P \neq Q$, the expected number of $100\%$-satisfying pairs at every $\rho \in [0, R)$ grows as $\exp(m[(2R-\rho)\ln p + H_e(\rho) - (2-\rho)\ln(1/\mu)]) = p^{\Omega(m)}$, so **there is NO Overlap-Gap Property inside $[0, R)$**.
2. *(Critical Sub-Constant Regime — $F_{\max} < 1$ & Sharp OGP):* When $R \ln p < \ln(1/\mu)$, the first-moment threshold $F_{\max} \in (\mu, 1)$ is the unique root of $D_{\mathrm{KL}}(F_{\max} \| \mu) = R \ln p$. Specifically, for $\mu = p^{-\alpha}$ with $\alpha \in (R, 1)$, **$F_{\max} = \frac{R}{\alpha} + o(1) < 1$**, and for every $\varepsilon > 0$, the expected number of distinct pairs $(P, Q)$ with $f(P), f(Q) \ge (F_{\max} - \varepsilon) m$ and overlap $\rho \in (\frac{2\alpha\varepsilon}{1-\alpha}, R)$ is $p^{-\Omega(m)} \to 0$: **a sharp OGP emerges on $(\frac{2\alpha\varepsilon}{1-\alpha}, R)$**.

*Proof.* **(1)** $\mathbb{E}[N_m] = p^n \mu^m$. For $P \neq Q$ with $k \in \{0, \dots, n-1\}$ agreements, $\Pr[f(P)=f(Q)=m] = \mu^{2m-k}(1 - \frac{1-\mu}{\mu(p-1)})^{m-k}$. By the exact MDS weight enumerator (MacWilliams–Sloane 1977), $A_{m-k} = \binom{m}{k}\sum_{j=0}^{n-1-k}(-1)^j\binom{m-k}{j}(p^{n-k-j}-1)$. For $k \le n - \lceil 3\ln m\rceil$, Bonferroni truncation yields $A_{m-k}/p^n = \binom{m}{k} p^{-k}(1-1/p)^{m-k} + O((e/(3\ln m))^{3\ln m})$. Using the **exact algebraic identity** $(1-\frac{1}{p})(1-\frac{1-\mu}{\mu(p-1)}) = 1 - \frac{1}{\mu p}$, the main sum collapses identically via the binomial theorem:
$$\sum_{k=0}^{m} \binom{m}{k}\left(\frac{1}{\mu p}\right)^k \left(1 - \frac{1}{\mu p}\right)^{m-k} = \left(\frac{1}{\mu p} + 1 - \frac{1}{\mu p}\right)^m = 1.$$
The tail $k > n - 3\ln m$ is bounded by $\sum \binom{m}{k}(\mu p)^{-k} \le m \cdot (\frac{2e}{\mu R m})^{n/2} = m^{-\Omega(m)}$. Thus $\frac{\mathbb{E}[N_m^2]}{(\mathbb{E}[N_m])^2} \le 1 + \frac{1}{p^n \mu^m} + o(1) = 1 + o(1)$, and Chebyshev gives $\Pr[N_m \ge 1] = 1 - o(1)$. **(2)** For $\mu = p^{-\alpha}$ ($\alpha \in (R, 1)$), $D_{\mathrm{KL}}(F \| p^{-\alpha}) = F\alpha\ln p + O(1)$, giving $F_{\max} = R/\alpha + o(1)$. For $P \neq Q$ with overlap $\rho \in (0, R)$, $\Pr[f(P), f(Q) \ge Fm] \le p^{-(2F-\rho)\alpha m + O(m)}$ (by negative association on disagreed coords, maximized when all $\rho m$ shared coords hit $S_i$), while $M(\rho) \le p^{(2R-\rho)m + O(m/\log p)}$. The pair exponent is $[2(R-\alpha F) - (1-\alpha)\rho]\ln p$; at $F = R/\alpha - \varepsilon$, this equals $[2\alpha\varepsilon - (1-\alpha)\rho]\ln p < 0$ for all $\rho > \frac{2\alpha\varepsilon}{1-\alpha}$. $\blacksquare$

---

### 1.6 Complete Quantitative Comparison Table Across $(R, \mu)$

| `OPI` Regime $(\mu, R)$ | `Rand` | `Interp-Rand` (`P`) | `GS/KV` (`P`) | `LLL-Int` (`P`, large $p$) | `DQI` (`D1`) | `Interp-Sample` Time (to hit `DQI`) | Naive Sample Time | $F_{\max}$ (at $p=m+1$) |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: |
| $(0.50,\; 0.50)$ *(Peak)* | $0.5000$ | $0.7500$ | Vacuous | $1.0000$ ($p \ge 2^{m+3}$) | **$0.9330$** | **$2^{0.2159 m}$** | $2^{0.6454 m}$ | $1.0000$ *(No OGP)* |
| $(0.50,\; 0.10)$ *(Low $R$)* | $0.5000$ | $0.5500$ | Vacuous | $1.0000$ ($p \ge 2^{5m+3}$) | **$0.7179$** | **$2^{0.0927 m}$** | $2^{0.1418 m}$ | $1.0000$ *(No OGP)* |
| $(0.50,\; 0.90)$ *(High $R$)* | $0.5000$ | $0.9500$ | Vacuous | $1.0000$ ($p \ge 2^{0.56m+3}$) | **$0.9975$** | **$2^{0.0831 m}$** | $2^{0.9747 m}$ | $1.0000$ *(No OGP)* |
| $(0.25,\; 0.50)$ | $0.2500$ | $0.6250$ | Vacuous | $1.0000$ ($p \ge 2^{m+5}$) | **$0.7500$** | **$2^{0.1038 m}$** | $2^{0.7925 m}$ | $1.0000$ *(No OGP)* |
| $(0.75,\; 0.50)$ *(Sat.)* | $0.7500$ | $0.8750$ | Vacuous | $1.0000$ ($p \ge 2^{m+2}$) | **$1.0000$** | **$2^{0.2075 m}$** | $2^{0.4150 m}$ | $1.0000$ *(No OGP)* |
| $(0.10,\; 0.60)$ *(Out $\mathcal{G}$)* | $0.1000$ | **$0.6400$** | Vacuous | $1.0000$ ($p \ge 2^{0.84m+6}$) | $0.6150$ | **`P`** ($c=0$) | — | $1.0000$ *(No OGP)* |
| $(p^{-0.75},\; 0.50)$ | $o(1)$ | **$0.5000$** | Vacuous | $1.0000$ (large $p$) | $0.2500$ | **`P`** ($c=0$) | — | $0.6667$ *(Sharp OGP)* |
| $(1/p,\; 0.25)$ *(Planted $0.6$)* | $o(1)$ | $0.2500$ | **$0.6000$** | — | $0.1250$ | **`P`** (via GS) | — | $0.2500$ (rand) / $0.60$ |

---

## 2. Exact Axiom Usage & Needed Assumptions

- **Unconditional (`[Proved]`):** Thms 1.1, 1.2, 1.3(2), 1.4, and 2.1 are **100% unconditional**, using only `D1`, `T25.4`, `T26.2`, `T30.3` (`29` Thm 1.2), and classic published theorems listed in §5.
- **`G1` (`Dirichlet GRH`) Usage:** Only Thm 1.3(1) invokes `G1` to derandomize finding a quadratic nonresidue $g \in \mathrm{QNR}_p$ in deterministic $O(\log^2 p)$ time (without `G1`, Las Vegas `ZPP` finds $g$ in $O(1)$ expected trials).
- **Zero unproved conjectures** (`T4`, Hecke `ERH`, `PGC`, `PACC` are not used).

---

## 3. Exact Bottleneck / Surviving Frontier

1. **The True Wall at Canonical $(\mu = 1/2, R = 0.5, p = m + 1)$:** We proved that **neither OGP nor solution scarcity** obstructs classical search ($F_{\max} = 1.0000$ with $(p^{1/2}/2)^m$ solutions and zero OGP on $[0, R)$). Instead, the exact bottleneck is **MDS $n$-wise independence ($d^\perp = n + 1$) coupled with small modulus $p = m + 1$**:
   - Every algebraic relaxation of degree $\le n$ (GS/KV, Sherali–Adams, codeword/primal/Fourier SOS) is completely blind to $C = \mathrm{RS}(m, n)$ (Thms 1.1–1.2).
   - For Interval `OPI`, Construction-A lattice reduction (`LLL`/`BKZ`) breaks through to $F = 1.0000$ at $p \ge 2^{\Omega(m/R)}$ (and sub-exponentially at $p = 2^{m^\alpha}$), but stalls at $\beta = \Theta(m/R)$ when $p = m + 1$ (Thm 1.3).
   - For random-subset (and shifted-Legendre) `OPI` at $p = m + 1$, the sharpest concrete classical algorithm matching DQI's $0.9330$ is **$2^{0.2159 m}$ `Interp-Sample`** (Thm 1.4), leaving a genuine **$2^{0.2159 m}$ vs. $\mathrm{poly}(m)$** search gap at linear $\ell = \Theta(m)$!

---

## 4. Red-Team Self-Check

- **Quenched vs. Annealed Trap in `Interp-Sample`:** Checked explicitly—rather than assuming i.i.d. trials across a fixed instance $(S_1, \dots, S_m)$, Thm 1.4(2) proves a rigorous quenched second-moment bound via negative association (`Joag-Dev & Proschan 1983`) and exact MDS weight cancellation.
- **Dual Short-Vector Trap in `LLL-Interval-OPI`:** Caught and flagged explicitly in Thm 1.3(2)—for structured evaluation points $\alpha_i = i$ at $p \gg 2^n$, finite-difference dual codewords $\Delta^n$ have norm $\approx 2^n \ll p$, reducing $\lambda_1(\mathcal{L}_C^*)$! Hence Thm 1.3(2) states the explicit hypothesis $\lambda_1(\mathcal{L}_C^*) \ge \kappa \sqrt{m} p^{R-1}$ (which holds w.h.p. for generic $\alpha_i$ or random linear codes $C$).
- **Relativization / `PH`-Collapse (`T6`, `T8`, `T25.1`):** All results concern explicit white-box search (`OPI`) and concrete classical upper/lower bounds, triggering zero `SampBQP` `PH` collapse and respecting all `PromiseBQP` boundaries.

---

## 5. External Theorems Cited

1. **Guruswami–Sudan (*IEEE Trans. IT* 1999) & Koetter–Vardy (*IEEE Trans. IT* 2003):** Algebraic list recovery ($\sqrt{r R}$) and soft-decision multiplicity decoding ($\mathrm{Score}_S > \sqrt{2(n-1)C(S)}$).
2. **Lenstra–Lenstra–Lovász (*Math. Ann.* 1982), Babai (*Combinatorica* 1986), & Hanrot–Pujol–Stehlé (*CRYPTO* 2011):** LLL reduction, Babai's Nearest Plane bound, and provable BKZ-$\beta$ root Hermite factor.
3. **Wagner (*CRYPTO* 2002):** Generalized birthday $K$-tree algorithm in time $\tilde{O}(K \cdot |G|^{1/(1+\log_2 K)})$.
4. **MacWilliams–Sloane (*The Theory of Error-Correcting Codes*, 1977):** Exact MDS weight enumerator $A_{m-k}$.
5. **Joag-Dev & Proschan (*Ann. Stat.* 1983):** Negative association of permutation / sampling-without-replacement distributions.

---

## 6. Recommended Next Dispatches

1. **Sub-Exponential ($2^{o(m)}$) Search on Canonical `OPI` ($p = m + 1$) via Algebraic-Geometric / Subfield Descent:** Test whether embedding $\mathbb{F}_p$-polynomials into extension towers or using $r$-list **Folded Reed–Solomon** / **multiplicity-code** analogues of `OPI` breaks the $2^{0.2159 m}$ `Interp-Sample` barrier, or whether `OPI` at $p = m + 1$ reduces to worst-case/average-case `ISIS`/`RS-Decoding` hardness.
2. **Low-Degree Polynomial / Statistical-Query Lower Bound for `OPI` at $F_{\mathrm{DQI}}$:** Since OGP is *absent* at $(\mu = 1/2, R = 0.5)$, test whether the **low-degree likelihood ratio** (or `SQ` dimension) for distinguishing planted-$F_{\mathrm{DQI}}$ `OPI` from random `OPI` proves a $2^{\Omega(m)}$ lower bound for all degree-$o(m)$ estimators.
3. **Structured `OPI` with Multiplicative Evaluation Points $\alpha_i = g^i$ (NTT/Cyclic-Code Lattice):** Check whether the cyclic symmetry of $\mathrm{RS}(m, n)$ on $\mathbb{F}_p^\times$ ($m = p - 1$) allows FFT-accelerated **ring/ideal lattice** sieving (analogous to `T30.1` $\mu_{2n}$-orbit sieving) on Interval `OPI` to shave the exponent below $2^{0.2159 m}$.
