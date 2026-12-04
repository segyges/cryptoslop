# Branch 33 — Crushing `Forr_1(Deg_3)` & Sparse Cubic Exponential Sums Below $2^{n-\sqrt{2n}}$

## Executive Verdict: `PROVED`

- **Constant-Exponent Crushing of Bounded-Occurrence & Sparse `Forr_1(Deg_3)` (`[Proved]`, Thms 1.1–1.3):** Combining Forrelation duality ($\Phi_1(p_1, p_2) = \Phi_1(p_2, p_1)$), a self-contained **8-term real quadratic `CCZ` decomposition** ($\xi(|CCZ\rangle) = 16/9, \beta := \log_2(16/9) \approx 0.8301$), and a new **Hybrid Hitting-Set + Stabilizer-Extent** estimator that depends **only on the sparser polynomial $p_1$** (leaving $p_2$ completely dense or arbitrary `P`-computable!), we crush `29` Thm 2.2's bounded-fan-out `NC^0_4` LDPC `DQI` instances ($d_{\mathrm{in}} \le 1 + 3\Delta$) far below $2^n$: **$O^*(2^{0.2767 n})$** at $\Delta = 1$, **$O^*(2^{0.3773 n})$** at $\Delta = 2$ (via an exact 6-line Berge–Tutte dual-multigraph proof), **$O^*(2^{0.4717 n})$** at $\Delta = 3$, **$O^*(2^{0.5597 n})$** at $\Delta = 4$, and **$O^*(2^{(1 - \frac{\sqrt{\pi}}{2\sqrt{\Delta}} + O(\Delta^{-3/2}))n})$** for all $\Delta \ge 5$ (via a 3-line FKG Caro–Wei hypergraph bound)—beating $2^{n-\sqrt{2n}}$ for **every** cubic polynomial with $m = o(n^2)$ monomials.
- **Exact Deterministic Sparse Cubic Sums $S(q) = \sum_x (-1)^{q(x)}$ (`[Proved]`, Thm 1.2):** Via Dickson normal form on hitting sets, $S(q)$ is computed **exactly** in deterministic time $O(n^3 2^{0.3333 n})$ ($\Delta=1$), **$O(n^3 2^{0.4000 n})$** ($\Delta=2$, tight), **$O(n^3 2^{0.5000 n})$** ($\Delta=3$, self-contained poly-time proof of $\tau(H) \le \frac{n+m}{4}$), $O(n^3 2^{0.5833 n})$ ($\Delta=4$), and $O(n \cdot 2^{\mathrm{tw}(q)+1})$ for treewidth $\mathrm{tw}(q)$ (yielding `PromiseBPP` at $\mathrm{tw}(p_1) = O(\log n)$ even for dense $p_2$).
- **Dense `Forr_1(Deg_3)` Space/Factor Improvement (`[Proved]`, Thm 1.4(1)):** A greedy isotropic-subspace Dickson solver computes **exact** $S(q)$ for arbitrary dense $q \in \mathcal{D}_3(\mathbb{F}_2^n)$ in deterministic time **$O(n^{3/2} 2^{n - \sqrt{2n}})$** and **$O(n^2)$ space**—improving `20` Thm 1.3(2) by $\sim 4\sqrt{n}\times$ in time and exponentially in space ($O(2^{\sqrt{2n}}) \to O(n^2)$).
- **Exact Barriers Against Dense $2^{(1-\delta)n}$ via Slice Rank & `LPTWY17`/Lucas-Bit Methods (`[Proved]`, Thm 1.4(2)–(3)):** We prove that (i) cubic linear-slice rank equals $R_{\mathrm{slice}}(q) = n - \alpha_{\mathrm{lin}}(q) \ge n - \sqrt{6n} - 1$ for $1 - 2^{-\Omega(n)}$ of all $q \in \mathcal{D}_3(\mathbb{F}_2^n)$, trapping all linear-subspace quadraticization methods at $2^{n-\Theta(\sqrt{n})}$; and (ii) `LPTWY17`/`BKW19`/`Dinur21` (which compute decision/parity `MQ` in $O^*(2^{(1-1/(cd))n})$) fail to yield $O^*(2^{(1-\delta)n})$ for exact integer $S(q)$ or $\pm\varepsilon$ `Forr_1(Deg_3)` because Lucas-bit polynomials $b_r(y)$ have $\mathbb{F}_2$-degree up to $3\cdot 2^r$ (capping $k \le \log_2 n$ even with Ax's theorem), while Stockmeyer multiplicative counting requires $\eta = O(\varepsilon 2^{-n/2})$.

---

## 1. Main Findings, Theorems & Self-Contained Proofs

Let $\mathcal{D}_3(\mathbb{F}_2^n)$ be the set of degree-$\le 3$ polynomials $p : \mathbb{F}_2^n \to \mathbb{F}_2$ given by their ANF. For $p_1, p_2 \in \mathcal{D}_3(\mathbb{F}_2^n)$, let
$$\Phi_1(p_1, p_2) := \langle 0^n | H^{\otimes n} D_{p_2} H^{\otimes n} D_{p_1} H^{\otimes n} | 0^n \rangle = 2^{-3n/2} \sum_{x, y \in \mathbb{F}_2^n} (-1)^{p_1(x) + x\cdot y + p_2(y)},$$
and for $q \in \mathcal{D}_3(\mathbb{F}_2^n)$, let $S(q) := \sum_{x \in \mathbb{F}_2^n} (-1)^{q(x)}$. Write $q(x) = \sum_{e \in E} x^e + Q(x)$ ($\deg Q \le 2$), where $H_q = ([n], E)$ is the 3-uniform hypergraph of cubic monomials ($m := |E|$, max vertex degree $\Delta := \max_v \deg_{H_q}(v)$, average degree $\bar{d} := 3m/n \le \Delta$). Set $\beta := \log_2(16/9) \approx 0.830075$.

**Preliminaries (Exact Quadratic Gauss Sums via Dickson Normal Form).** For any quadratic $Q(x) = \sum_{i<j} A_{ij} x_i x_j + \ell^\top x + c$ on $\mathbb{F}_2^n$, symplectic Gaussian elimination on $A + A^\top$ computes in deterministic $O(n^3)$ time an invertible $M \in \mathrm{GL}_n(\mathbb{F}_2)$ and $r := \frac{1}{2}\mathrm{rank}_{\mathbb{F}_2}(A + A^\top)$ such that $Q(Mz) = \sum_{t=1}^r z_{2t-1}z_{2t} + \tilde{\ell}^\top z + c$. Consequently, for every $y \in \mathbb{F}_2^n$ (setting $\tilde{y} := M^\top y$):
$$\langle y | H^{\otimes n} D_Q | +^n \rangle = 2^{-n} \sum_{z \in \mathbb{F}_2^n} (-1)^{Q(Mz) + \tilde{y}^\top z} = \begin{cases} 2^{-r} (-1)^{c + \sum_{t=1}^r (\tilde{y}_{2t-1} + \tilde{\ell}_{2t-1})(\tilde{y}_{2t} + \tilde{\ell}_{2t})} & \text{if } \tilde{y}_i = \tilde{\ell}_i \;\forall i > 2r, \\ 0 & \text{otherwise.} \end{cases}$$
Thus: (a) $S(Q) = 2^n \langle 0^n | H^{\otimes n} D_Q | +^n \rangle$ evaluates **exactly** in deterministic $O(n^3)$ time and $O(n^2)$ space; and (b) $|\psi_Q\rangle := H^{\otimes n} D_Q |+^n\rangle = 2^{-d/2} \sum_{y \in A_Q} (-1)^{r_Q(y)} |y\rangle$ is supported uniformly (up to quadratic signs $r_Q$) on an explicit affine subspace $A_Q \subseteq \mathbb{F}_2^n$ of dimension $d = 2r \le n$, samplable in $O(n^2)$ time after $O(n^3)$ preprocessing.

---

### 1.1 One-Sided `CCZ` Stabilizer-Extent & Hybrid Hitting-Set Monte Carlo

**Theorem 1.1 (`[Proved]` — Self-Contained 8-Term `CCZ` Identity & Hybrid `Forr_1` Estimator).**
1. *(Exact 8-Term Quadratic `CCZ` Identity):* For all $x = (x_1, x_2, x_3) \in \mathbb{F}_2^3$,
   $$(-1)^{x_1 x_2 x_3} = \frac{1}{6} \sum_{j=0}^7 (-1)^{Q_j(x_1, x_2, x_3)},$$
   where $Q_0 = 0$, $Q_1 = x_1 x_2$, $Q_2 = x_1 x_3$, $Q_3 = x_2 x_3$, $Q_4 = x_1 x_2 + x_1 x_3 + x_1$, $Q_5 = x_1 x_2 + x_2 x_3 + x_2$, $Q_6 = x_1 x_3 + x_2 x_3 + x_3$, and $Q_7 = x_1 x_2 + x_1 x_3 + x_2 x_3 + x_1 + x_2 + x_3 + 1$. In particular, $|CCZ\rangle = \frac{1}{6}\sum_{j=0}^7 |\psi_{Q_j}\rangle$ achieves the exact stabilizer extent $\xi(|CCZ\rangle) = (8/6)^2 = 16/9$.
2. *(One-Sided Hybrid Estimator):* Let $p_1 \in \mathcal{D}_3(\mathbb{F}_2^n)$ have cubic hypergraph $H_1 = ([n], E_1)$, and let $p_2 : \mathbb{F}_2^n \to \mathbb{F}_2$ be **any** Boolean function evaluable in time $T_{p_2}$ (e.g., arbitrary dense $p_2 \in \mathcal{D}_3(\mathbb{F}_2^n)$ with $T_{p_2} = O(n^3)$). Given **any** partial hitting set $S \subseteq [n]$ of size $k := |S|$ leaving $m' := |\{e \in E_1 : e \cap S = \emptyset\}|$ uncovered cubic monomials, Algorithm `Hybrid-Forr1-MC` approximates $\Phi_1(p_1, p_2)$ to additive error $\pm \varepsilon$ with probability $\ge 1 - \delta$ in randomized time and space:
   $$\mathrm{Time} = O\!\left((n^3 + T_{p_2})\,\varepsilon^{-2}\log(1/\delta) \cdot 2^{k + \beta m'}\right), \qquad \mathrm{Space} = O(n^2 + m), \qquad \beta = \log_2(16/9) \approx 0.8301.$$
   Setting $S = \emptyset$ and exploiting symmetry $\Phi_1(p_1, p_2) = \Phi_1(p_2, p_1)$ halves the naive circuit stabilizer-extent exponent from $m_1 + m_2$ to $\min(m_1, m_2)$: $O(n^3 \varepsilon^{-2}\log(1/\delta)\cdot 2^{0.8301 \min(m_1, m_2)})$.

*Proof.*
**(1)** Direct inspection on all $8$ points of $\mathbb{F}_2^3$ shows that $Q_0, \dots, Q_7$ differ from $x_1 x_2 x_3$ at the $8$ distinct points $111, 110, 101, 011, 100, 010, 001, 000$ respectively (e.g., at $x=100$, only $Q_4(100) = 1 \neq 0$ while $Q_7(100) = 1+1=0$; at $x=111$, only $Q_0(111) = 0 \neq 1$). Hence for every $x \in \mathbb{F}_2^3$, seven terms equal $(-1)^{x_1 x_2 x_3}$ and one term equals $-(-1)^{x_1 x_2 x_3}$, summing to $6(-1)^{x_1 x_2 x_3}$. The dual lower bound $\xi(|CCZ\rangle) \ge (\max_{\sigma \in \mathrm{Stab}_3}|\langle \sigma | CCZ\rangle|)^{-2} = (3/4)^{-2} = 16/9$ certifies optimality.

**(2)** Partition $x = (x_S, x_{\bar{S}}) \in \mathbb{F}_2^k \times \mathbb{F}_2^{n-k}$. For each fixed $x_S \in \mathbb{F}_2^k$, every cubic monomial intersecting $S$ drops to degree $\le 2$ in $x_{\bar{S}}$, leaving the same $m'$ uncovered cubic monomials $e_1, \dots, e_{m'} \subseteq \bar{S}$. Applying (1) independently to each $e_r$ yields
$$D_{p_1}|+^n\rangle = 2^{-k/2} \sum_{x_S \in \mathbb{F}_2^k} |x_S\rangle \otimes D_{p_1(x_S, \cdot)}|+^{n-k}\rangle = 2^{k/2}\left(\frac{4}{3}\right)^{m'} \mathbb{E}_{x_S, j}\!\left[|x_S\rangle \otimes D_{Q_{x_S, j}}|+^{n-k}\rangle\right],$$
where $x_S \sim U(\mathbb{F}_2^k)$, $j \sim U(\{0, \dots, 7\}^{m'})$, and $Q_{x_S, j}(x_{\bar{S}})$ is **purely quadratic** in $x_{\bar{S}}$. Applying $H^{\otimes n}$ gives the unit stabilizer state $|\psi_{x_S, j}\rangle := (H^{\otimes k}|x_S\rangle) \otimes (H^{\otimes(n-k)} D_{Q_{x_S, j}}|+^{n-k}\rangle)$. By the Dickson normal form formula above, $H^{\otimes(n-k)} D_{Q_{x_S, j}}|+^{n-k}\rangle = 2^{-d/2} \sum_{y_{\bar{S}} \in A} (-1)^{r(y_{\bar{S}})} |y_{\bar{S}}\rangle$ for an explicit affine subspace $A \subseteq \mathbb{F}_2^{n-k}$ of dimension $d = 2r \le n - k$. Therefore,
$$\langle +^n | D_{p_2} | \psi_{x_S, j} \rangle = 2^{-n/2} \cdot 2^{-k/2} \cdot 2^{-d/2} \sum_{y_S \in \mathbb{F}_2^k,\; y_{\bar{S}} \in A} (-1)^{p_2(y_S, y_{\bar{S}}) + x_S \cdot y_S + r(y_{\bar{S}})} = 2^{(k+d-n)/2} \mathbb{E}_{y_S, y_{\bar{S}}}\!\left[(-1)^{p_2(y) + x_S \cdot y_S + r(y_{\bar{S}})}\right].$$

*Algorithm `Hybrid-Forr1-MC` (Pseudocode):*
```text
Input: p1, p2; partial hitting set S of H1 (|S| = k, m' uncovered triples); eps, delta > 0.
Set N := ceil(2 * eps^(-2) * 2^k * (16/9)^m' * ln(2/delta)).
For t = 1 to N:
  1. Sample x_S ~ U(F_2^k) and j ~ U({0..7}^m').
  2. Form quadratic Q_{x_S, j}(x_{\bar{S}}) by substituting x_S into p1 and replacing each
     uncovered triple e_r by Q_{j_r}.
  3. Compute Dickson normal form of Q_{x_S, j} in O((n-k)^3) time -> affine support A (dim d <= n-k)
     and quadratic phase r(y_{\bar{S}}).
  4. Sample y_S ~ U(F_2^k), y_{\bar{S}} ~ U(A); set Z_t := 2^(k/2) * (4/3)^m' * 2^((k+d-n)/2)
     * (-1)^(p2(y_S, y_{\bar{S}}) + x_S . y_S + r(y_{\bar{S}})).
Output (1/N) * sum_{t=1}^N Z_t.
```
Unbiasedness $\mathbb{E}[Z_t] = \Phi_1(p_1, p_2)$ holds by linearity. Since $d \le n - k$, we have $2^{(k+d-n)/2} \le 1$, so **pointwise** $|Z_t| \le 2^{k/2}(4/3)^{m'}$. Hoeffding's inequality guarantees $|\hat{\Phi} - \Phi_1(p_1, p_2)| \le \varepsilon$ w.p. $\ge 1 - \delta$ using $N = O(\varepsilon^{-2}\log(1/\delta)\cdot 2^{k + \beta m'})$ samples. $\blacksquare$

---

### 1.2 Exact Hitting-Set & Hybrid Bounds for Sparse and Bounded-Occurrence `Forr_1(Deg_3)`

**Theorem 1.2 (`[Proved]` — Exact Hitting-Set & Berge–Tutte / Chvátal–McDiarmid / Hybrid Bounds).**
*Let $H = ([n], E)$ be any 3-uniform hypergraph with $m = |E|$ hyperedges and max vertex degree $\Delta$. Define the deterministic polynomial-time algorithm `Greedy-Match-HS(H)`: repeatedly add any vertex of residual degree $\ge 3$ to $S_1$ (deleting its incident edges) and delete degree-$0$ vertices until the residual hypergraph $H'$ has $\Delta(H') \le 2$; form the dual multigraph $G^*$ whose vertices are $E(H')$ and whose edges are the degree-$2$ vertices of $H'$; compute a maximum matching $M^*$ of $G^*$ via Edmonds's blossom algorithm; set $S_{\mathrm{hyb}} := S_1 \cup M^*$ (leaving $m' := |E(H')| - 2|M^*|$ uncovered edges) and $S_{\mathrm{full}} := S_{\mathrm{hyb}} \cup \{1\text{ vertex per uncovered edge}\}$. Then:*
1. *($\Delta \le 2$ Exact & Hybrid Tight Bounds):* If $\Delta \le 2$ ($S_1 = \emptyset$), then:
   $$|S_{\mathrm{full}}| \le \frac{2}{5} n = 0.4000\, n, \qquad |S_{\mathrm{hyb}}| + \beta m' \le \frac{4 + 2\beta}{15} n \approx 0.37734\, n.$$
   Both bounds are **exact-tight** (attained by the 15-vertex 3-regular dual of three triangles attached to one center).
2. *(General $n, m$ Exact & Hybrid Bounds):* For **every** 3-uniform hypergraph $H$ (arbitrary $\Delta$):
   $$|S_{\mathrm{full}}| \le \frac{n + m}{4}, \qquad |S_{\mathrm{hyb}}| + \beta m' \le \frac{\beta}{4} n + \frac{4 - \beta}{12} m \approx 0.20752\, n + 0.26416\, m.$$
3. *(Algorithmic Consequences):* For $q \in \mathcal{D}_3(\mathbb{F}_2^n)$, $S(q)$ is computed **exactly** in deterministic time $O(n^3 2^{|S_{\mathrm{full}}|})$ and $O(n^2)$ space (hence $O(n^3 2^{0.4000 n})$ at $\Delta = 2$, $O(n^3 2^{0.5000 n})$ at $\Delta = 3$, $O(n^3 2^{0.5833 n})$ at $\Delta = 4$). For one-sided sparse `Forr_1(Deg_3)` (arbitrary dense $p_2$), `Hybrid-Forr1-MC` runs in $O(n^3 \varepsilon^{-2}\log(1/\delta)\cdot 2^{|S_{\mathrm{hyb}}| + \beta m'})$, giving **$O^*(2^{0.3773 n})$** at $\Delta = 2$, **$O^*(2^{0.4717 n})$** at $\Delta = 3$, and **$O^*(2^{0.5597 n})$** at $\Delta = 4$.

*Proof.*
Let $H'$ be any 3-uniform hypergraph with $\Delta(H') \le 2$, $n'$ vertices, $m'$ edges, $n_0$ isolated vertices, $e_2$ degree-$2$ vertices, and $e_1$ degree-$1$ vertices. Since $3m' = 2e_2 + e_1$, we have $n' = n_0 + e_1 + e_2 \ge 3m' - e_2$. Its dual multigraph $G^* = (V, E_2)$ has $|V| = m'$, $|E_2| = e_2$, **no self-loops** (each hyperedge has 3 distinct vertices), and max degree $\le 3$. By the Berge–Tutte formula, $\exists U \subseteq V$ such that $2\nu(G^*) = m' - \mathrm{odd}(G^* - U) + |U|$. Let $C_1, \dots, C_q$ be the connected components of $G^* - U$ ($c_i := |C_i|$), with $b_i$ edges between $C_i$ and $U$, so $m' = |U| + \sum_i c_i$, $e_2 = e(U) + \sum_i b_i + \sum_i e(C_i)$, and $2e(U) + \sum_i b_i \le 3|U|$, $2e(C_i) + b_i \le 3c_i$.

**(1a) $|S_{\mathrm{full}}| \le \frac{2}{5} n'$:** Since $2|S_{\mathrm{full}}| = 2(m' - \nu) = m' + \mathrm{odd}(G^* - U) - |U|$, $10|S_{\mathrm{full}}| \le 4n'$ follows from $5(m' + \mathrm{odd} - |U|) \le 4(3m' - e_2)$, i.e., $4e_2 + 5\,\mathrm{odd} \le 7m' + 5|U| = 12|U| + 7\sum_i c_i$. Now $4e(U) + 4\sum_i b_i \le 4(2e(U) + \sum_i b_i) \le 12|U|$. On each $C_i$: if $c_i$ is even, $4e(C_i) \le 6c_i < 7c_i$; if $c_i = 1$, $e(C_i) = 0$ (no self-loops) gives $5 < 7$; if $c_i = 3$, $2e(C_i) \le 9$ is even so $e(C_i) \le 4$ gives $5 + 4e(C_i) \le 21 = 7c_i$; if $c_i \ge 5$ is odd, $5 + 4e(C_i) \le 5 + 6c_i \le 7c_i$. Summing proves $|S_{\mathrm{full}}| \le \frac{2}{5}n'$.

**(1b) Hybrid $\Delta \le 2$ bound:** Set $C_2 := \frac{4 + 2\beta}{15} \approx 0.37734$ and $r := \frac{2 - 2\beta}{3} \approx 0.11328 < C_2$. Since $2(\nu + \beta(m' - 2\nu)) = m' + (2\beta - 1)(\mathrm{odd} - |U|)$, showing this is $\le 2C_2(3m' - e_2)$ is equivalent to
$$2C_2 e_2 + (2\beta - 1)\,\mathrm{odd} \le (6C_2 + 2\beta - 2)|U| + (6C_2 - 1)\sum_i c_i.$$
On $U$: since $r < C_2$, $2C_2 e(U) + (2C_2 - r)\sum_i b_i \le (2C_2 - r)(2e(U) + \sum_i b_i) \le 3(2C_2 - r)|U| = (6C_2 + 2\beta - 2)|U|$. Leaving residual $r b_i$ on each $C_i$:
- $c_i$ even: $2C_2 e(C_i) + r b_i \le C_2(3c_i - b_i) + r b_i \le 3C_2 c_i \le (6C_2 - 1)c_i$ (as $C_2 \ge 1/3$).
- $c_i = 1$: $e(C_i) = 0, b_i \le 3 \implies (2\beta - 1) + 3r = 1 < 6C_2 - 1 \approx 1.264$.
- $c_i = 3$: $2e(C_i) + b_i \le 9$. For $b_i = 0$ or $1$, $e(C_i) \le 4$ gives $\le 8C_2 + r + 2\beta - 1 = 3(6C_2 - 1)$ (exact equality at $b_i = 1, e = 4$). For $b_i \ge 2$, $2e(C_i) \le 9 - b_i$ gives $2C_2 e(C_i) + r b_i + 2\beta - 1 \le C_2(9 - b_i) + r b_i + 2\beta - 1$ which decreases in $b_i$ (as $r < C_2$), peaking at $b_i = 2$ ($e \le 3$): $6C_2 + 2r + 2\beta - 1 \approx 3.151 < 3.792 = 3(6C_2 - 1)$.
- $c_i \ge 5$ odd: $2C_2 e(C_i) + r b_i + 2\beta - 1 \le 3C_2 c_i + 2\beta - 1 \le (6C_2 - 1)c_i$ since $5(3C_2 - 1) = 2\beta - 1$ (exact equality at $c_i = 5$).

**(2) General $n, m$ bounds:** Deleting a vertex of degree $d \ge 3$ and adding it to $S_1$ costs $+1$ while reducing both $\frac{n+m}{4}$ and $a n + b m$ (with $a := \frac{\beta}{4}, b := \frac{4-\beta}{12}$, satisfying $a + 3b = 1$) by $\ge 1$. Deleting degree-$0$ vertices costs $0$ and strictly reduces both. It remains to check the residual $\Delta \le 2$ hypergraph $H'$ ($n' \ge 3m' - e_2$):
- For $|S_{\mathrm{full}}| \le \frac{n'+m'}{4}$: we need $e_2 + 2\,\mathrm{odd} \le 4|U| + 2\sum_i c_i$. Indeed $e(U) + \sum b_i \le 3|U| \le 4|U|$; for even $c_i$, $e(C_i) \le \frac{3}{2}c_i \le 2c_i$; for $c_i = 1$, $0 + 2 = 2$; for $c_i = 3$, $4 + 2 = 6$; for odd $c_i \ge 5$, $\frac{3}{2}c_i + 2 \le 2c_i$.
- For $|S_{\mathrm{hyb}}| + \beta m_{\mathrm{uncov}} \le \frac{\beta}{4}n' + \frac{4-\beta}{12}m'$: substituting $n' \ge 3m' - e_2$ and multiplying by $12$, we need $3\beta e_2 + 6(2\beta - 1)\,\mathrm{odd} \le (20\beta - 8)|U| + (8\beta - 2)\sum_i c_i$. Since $\beta \in [8/11, 1]$: on $U$, $3\beta(e(U) + \sum b_i) \le 9\beta|U| \le (20\beta - 8)|U|$; for even $c_i$, $\frac{9}{2}\beta c_i \le (8\beta - 2)c_i$; for $c_i = 1$, $12\beta - 6 \le 8\beta - 2$; for $c_i = 3$, $3\beta(4) + 12\beta - 6 = 3(8\beta - 2)$ (exact); for odd $c_i \ge 5$, $\frac{9}{2}\beta c_i + 12\beta - 6 \le (8\beta - 2)c_i$ (holds at $c_i = 5$ iff $11\beta \ge 8$).

**(3)** Exact $S(q)$ iterates over $x_{S_{\mathrm{full}}} \in \mathbb{F}_2^{|S_{\mathrm{full}}|}$ and evaluates each residual quadratic sum in $O(n^3)$ time via Dickson normal form; `Forr_1(Deg_3)` invokes Thm 1.1(2) on $S_{\mathrm{hyb}}$. $\blacksquare$

**Theorem 1.3 (`[Proved]` — FKG Caro–Wei Hypergraph Bound for General $\Delta \ge 5$ & Treewidth Contraction).**
1. *(FKG Caro–Wei Bound):* For every 3-uniform hypergraph $H = ([n], E)$ with vertex degrees $d_1, \dots, d_n \le \Delta$, a uniform random permutation $\pi$ of $[n]$ (defining $I := \{v : v \text{ is not last under }\pi\text{ in any }e \ni v\}$ and $S := [n] \setminus I$) satisfies
   $$\mathbb{E}[|I|] \ge \sum_{v=1}^n I_{d_v} \ge n \cdot I_\Delta, \qquad I_d := \int_0^1 (1 - t^2)^d\,dt = \frac{4^d (d!)^2}{(2d+1)!} = \frac{\sqrt{\pi}}{2\sqrt{d}} + O(d^{-3/2}).$$
   Repeating $O(n\log(1/\delta))$ times finds an explicit hitting set $|S| \le \lfloor n(1 - I_\Delta)\rfloor$ in Las Vegas time $O(n(n+m)\log(1/\delta))$. Thus for **all** $\Delta \ge 1$, exact $S(q)$ and $\pm\varepsilon$-additive one-sided `Forr_1(Deg_3)` run in **$O^*(2^{(1 - I_\Delta)n})$** time and $O(n^2)$ space—strictly beating $2^{n-\sqrt{2n}}$ whenever $m < \frac{3\pi}{32} n^2$ (every $m = o(n^2)$).
2. *(Treewidth Contraction):* If the full primal graph of $p_1$ (quadratic + cubic edges) has treewidth $\mathrm{tw}(p_1)$, then $S(p_1 + y\cdot x)$ is computed **exactly** in deterministic time $O(n \cdot 2^{\mathrm{tw}(p_1)+1})$, placing one-sided `Forr_1(Deg_3)` (arbitrary dense $p_2$) in $O(\varepsilon^{-2} n \cdot 2^{\mathrm{tw}(p_1)+1})$ randomized time (**`PromiseBPP`** for $\mathrm{tw}(p_1) = O(\log n)$, $2^{O(\sqrt{n})}$ on planar/2D-grid $p_1$).

*Proof.* **(1)** Assign i.i.d. $X_w \sim U[0, 1]$ to $w \in [n]$ to induce $\pi$. Conditioned on $X_v = t$, for each $e = \{v, a, b\} \ni v$, the event $A_e := \{\max(X_a, X_b) > t\}$ is an **increasing** event in the independent variables $(X_w)_{w \neq v}$ with $\Pr[A_e \mid X_v = t] = 1 - t^2$. By the Harris–FKG inequality, $\Pr[\bigcap_{e \ni v} A_e \mid X_v = t] \ge (1 - t^2)^{d_v}$ regardless of hyperedge overlaps. Integrating over $t \in [0, 1]$ yields $\Pr[v \in I] \ge I_{d_v}$ (with $I_d = \frac{2d}{2d+1} I_{d-1}$ by parts, giving $\frac{4^d (d!)^2}{(2d+1)!}$). Reverse Markov gives $\Pr[|I| \ge \lceil \sum_v I_{d_v} \rceil] \ge 1/n$. **(2)** Standard dynamic programming over a nice tree decomposition of width $\mathrm{tw}(p_1)$ eliminates each variable once all its incident monomials are accounted for (adding $y\cdot x$ creates no edges), combined with Parseval Monte Carlo (`20` Thm 1.3(1)). $\blacksquare$

#### Concrete Exponent Comparison Table (Attacking `29` Thm 2.2's `NC^0_4` LDPC `DQI` Instances)

| Regime of sparser $p_1$ (`29` Thm 2.2 fan-out $d_{\mathrm{in}} \le 1+3\Delta$) | One-Sided `CCZ-MC` ($\frac{\beta\Delta}{3}$) | Exact Hitting-Set $S(p_1)$ (Thm 1.2 / 1.3) | **Best `Forr_1(Deg_3)` Exponent** (dense $p_2$!) | Method |
| :--- | :---: | :---: | :---: | :--- |
| $\Delta = 1$ ($m \le n/3,\; d_{\mathrm{in}} \le 4$) | **`0.2767 n`** | `0.3333 n` | **`0.2767 n`** | One-Sided `CCZ-MC` (Thm 1.1) |
| $\Delta = 2$ ($m \le 2n/3,\; d_{\mathrm{in}} \le 7$) | `0.5534 n` | **`0.4000 n`** | **`0.3773 n`** | Berge–Tutte Hybrid (Thm 1.2(1)) |
| $\Delta = 3$ ($m \le n,\; d_{\mathrm{in}} \le 10$) | `0.8301 n` | **`0.5000 n`** | **`0.4717 n`** | Greedy-Match Hybrid (Thm 1.2(2)) |
| $\Delta = 4$ ($m \le 4n/3,\; d_{\mathrm{in}} \le 13$) | `1.1068 n` | **`0.5833 n`** | **`0.5597 n`** | Greedy-Match Hybrid (Thm 1.2(2)) |
| $\Delta = 5$ ($m \le 5n/3,\; d_{\mathrm{in}} \le 16$) | `1.3835 n` | **`0.6306 n`** | **`0.6306 n`** | FKG Caro–Wei ($1 - \frac{256}{693}$, Thm 1.3) |
| $\Delta = 6$ ($m \le 2n,\; d_{\mathrm{in}} \le 19$) | `1.6602 n` | **`0.6590 n`** | **`0.6590 n`** | FKG Caro–Wei ($1 - \frac{1024}{3003}$, Thm 1.3) |
| $\Delta = 10$ ($m \le 10n/3,\; d_{\mathrm{in}} \le 31$) | `2.7669 n` | **`0.7297 n`** | **`0.7297 n`** | FKG Caro–Wei ($1 - I_{10}$, Thm 1.3) |
| General $\Delta = o(n)$ ($m = o(n^2)$) | $\omega(n)$ | $1 - \frac{0.8862}{\sqrt{\Delta}}$ | $n - \Omega(n/\sqrt{\Delta})$ | FKG Caro–Wei (beats $n - \sqrt{2n}$) |
| Arbitrary Dense ($m = \Theta(n^3)$) | $\Theta(n^3)$ | $n - \sqrt{2n}$ | $n - \sqrt{2n}$ ($O(n^2)$ space) | `IsoSubspace-Dickson` (Thm 1.4(1)) |

---

### 1.3 Dense `Forr_1(Deg_3)`: Poly-Space Improvement & Exact Barriers Against $2^{(1-\delta)n}$

**Theorem 1.4 (`[Proved]` — Dense `IsoSubspace-Dickson` & Exact Slice-Rank / `LPTWY17` Barriers).**
1. *(Poly-Space Dense Solver):* For **every** $q \in \mathcal{D}_3(\mathbb{F}_2^n)$, greedy isotropic-subspace construction (`IsoSubspace-Dickson`) finds a linear subspace $V \le \mathbb{F}_2^n$ of dimension $k \ge \left\lfloor \frac{\sqrt{8n-7}+1}{2} \right\rfloor = \sqrt{2n} + O(1)$ with $\deg(q|_V) \le 2$ in $O(n^3)$ time, and evaluates $S(q)$ **exactly** in deterministic time **$O(n^{3/2} 2^{n - k})$** and **$O(n^2)$ space**—improving `20` Thm 1.3(2) by $\sim 4\sqrt{n}\times$ in time ($k$ increases by $+2$) and exponentially in space ($O(2^{\sqrt{2n}}) \to O(n^2)$). Via Parseval Monte Carlo, dense `Forr_1(Deg_3)` runs in $O(\varepsilon^{-2} n^{3/2} 2^{n - \sqrt{2n}})$ time and $O(n^2)$ space.
2. *(Exact Linear-Slice-Rank Barrier):* Define the cubic slice rank $R_{\mathrm{slice}}(q) := \min\{R : q = \sum_{r=1}^R \ell_r Q_r + Q_0,\; \deg \ell_r \le 1, \deg Q_r \le 2\}$ and maximal quadratic subspace dimension $\alpha_{\mathrm{lin}}(q) := \max\{\dim V : V \le \mathbb{F}_2^n, \deg(q|_V) \le 2\}$. Then for **every** $q \in \mathcal{D}_3(\mathbb{F}_2^n)$, $R_{\mathrm{slice}}(q) = n - \alpha_{\mathrm{lin}}(q)$. Moreover, for a uniformly random $q \in \mathcal{D}_3(\mathbb{F}_2^n)$,
   $$\Pr_q\!\left[\alpha_{\mathrm{lin}}(q) \le \sqrt{6n} + 1\right] \ge 1 - 2^{-\Omega(n)} \implies R_{\mathrm{slice}}(q) \ge n - \sqrt{6n} - 1 \quad \text{w.h.p.}$$
   Thus **no** linear-slice / subspace-quadraticization algorithm can beat $2^{n - \Theta(\sqrt{n})}$ on dense `Deg_3`.
3. *(`LPTWY17` / Lucas-Bit & Bipartite Obstruction):* (i) Splitting $x = (y, z) \in \mathbb{F}_2^{n-k} \times \mathbb{F}_2^k$, the $r$-th binary bit $b_r(y) := \binom{N(y)}{2^r} \bmod 2$ of $N(y) := \sum_{z \in \mathbb{F}_2^k} q(y, z)$ has $\mathbb{F}_2$-degree up to $3 \cdot 2^r$; even with Ax's divisibility $2^{\lceil k/3 \rceil - 1} \mid N(y)$, recovering the top bit $b_{k-1}(y)$ via $\mathbb{F}_2$-polynomial interpolation requires $3 \cdot 2^{k-1} \le n - k$, capping $k \le \log_2 n + O(1)$. (ii) Reducing $S(q) = 2^n - 2N(q)$ to `LPTWY17` decision `MQ` via Stockmeyer (`T9`) requires relative error $\eta = O(\varepsilon 2^{-n/2})$ to resolve $|S(q)| = \Theta(2^{n/2})$, forcing $\Omega(2^n)$ queries. (iii) Applying any hypothetical $2n$-variable $O^*(2^{(1-\delta')\cdot 2n})$ sum algorithm directly to $p_1(x) + x\cdot y + p_2(y)$ takes $O^*(2^{(2 - 2\delta')n})$, which is **worse than $2^n$** unless $\delta' > 1/2$—whereas Parseval Monte Carlo (`20` Thm 1.3(1)) requires only an $n$-variable $O^*(2^{(1-\delta)n})$ solver for **any** $\delta > 0$.

*Proof.*
**(1)** Let $T_q(x, y, z) := D_x D_y D_z q(0)$ be the symmetric alternating trilinear form of $q$ (independent of basepoint since $\deg q \le 3$). Start with $v_1 := e_1$. Given linearly independent $v_1, \dots, v_r$, the subspace $W_r := \{w \in \mathbb{F}_2^n : T_q(v_a, v_b, w) = 0 \;\forall 1 \le a < b \le r\}$ has $\dim W_r \ge n - \binom{r}{2}$. Whenever $n - \binom{r}{2} > r \iff r(r+1) \le 2n - 2$, there exists $v_{r+1} \in W_r \setminus \mathrm{span}(v_1, \dots, v_r)$, guaranteeing $k \ge \lfloor \frac{\sqrt{8n-7}+1}{2} \rfloor$. On $V = \mathrm{span}(v_1, \dots, v_k)$, for every $u$ in a complement $U$ ($\dim U = n - k$), the degree-3 coefficient of $c_a c_b c_c$ in $q(u + \sum_i c_i v_i)$ is $D_{v_a} D_{v_b} D_{v_c} q(u) = T_q(v_a, v_b, v_c) = 0$, so $q|_{u+V}$ is quadratic and evaluates in $O(k^3) = O(n^{3/2})$ time and $O(n^2)$ space via Dickson normal form.

**(2)** If $q = \sum_{r=1}^R \ell_r Q_r + Q_0$, then $V := \bigcap_{r=1}^R \ker \ell_r$ has $\dim V \ge n - R$ and $\deg(q|_V) \le 2$, so $R \ge n - \alpha_{\mathrm{lin}}(q)$. Conversely, if $\dim V = k$ with $\deg(q|_V) \le 2$, pick linear forms $\ell_1, \dots, \ell_{n-k}$ with $V = \bigcap \ker \ell_r$; in coordinates $(u, v)$ with $u_r = \ell_r(x)$, every cubic monomial contains some $u_r$, giving $q = \sum_{r=1}^{n-k} \ell_r Q_r + Q_0$, so $R_{\mathrm{slice}}(q) \le n - k$. For a random $q$, the union bound over all $\le 2^{k(n-k)}$ subspaces $V$ of dimension $k := \lceil \sqrt{6n} + 1 \rceil$ gives $\Pr[\exists V : \deg(q|_V) \le 2] \le 2^{k(n-k) - \binom{k}{3}} = 2^{-\Omega(n)}$ since $\binom{k}{3} - k(n-k) = \frac{k}{6}(k^2 + 3k - 6n + 2) > \frac{k^2}{2} > 3n$.

**(3)** By Lucas's theorem, $b_r(y) = \sum_{|S|=2^r} \prod_{z \in S} q(y, z) \pmod 2$, a sum of products of $2^r$ degree-3 polynomials in $y$, so $\deg_{\mathbb{F}_2}(b_r) \le 3\cdot 2^r$. Even though Ax's theorem kills bits $r < \lceil k/3 \rceil - 1$, $N(y)$ ranges over $[0, 2^k]$, so $b_{k-1}(y)$ is nontrivial and has degree up to $3\cdot 2^{k-1}$. Points (ii)–(iii) follow immediately from $N(q) = 2^{n-1} - \frac{1}{2}S(q)$ and $2(1-\delta') < 1 \iff \delta' > 1/2$. $\blacksquare$

---

## 2. Exact Axiom Usage & Needed Assumptions

- **100% Unconditional (`[Proved]`):** All results (Thms 1.1–1.4) are completely unconditional, using only `T9` (Stockmeyer, for barrier Thm 1.4(3)), `T10.3`, `T28.4` (`20` Thm 1.3), and `T30.3` (`29` Thm 2.2).
- **Zero unproved conjectures** (`T4`, GRH, `PGC`, `PACC` are not needed). Under `T4` (`E` $\not\subseteq$ `SIZE`$(2^{\varepsilon n})$), the $\mathrm{tw}(p_1) = O(\log n)$ `PromiseBPP` regime of Thm 1.3(2) collapses into `Promise(NP ∩ coNP)`.

---

## 3. Exact Bottleneck / Surviving Frontier

1. **Sparse & Bounded-Occurrence `Forr_1(Deg_3)` (`29` Thm 2.2 LDPC `DQI`):** Decisively crushed below $2^n$ by a strict constant factor for **every** $\Delta = O(1)$ (down to $2^{0.2767 n}$ at $\Delta=1$, $2^{0.3773 n}$ at $\Delta=2$, $2^{0.4717 n}$ at $\Delta=3$) and below $2^{n-\sqrt{2n}}$ for **every** $m = o(n^2)$—even when $p_2$ is completely dense.
2. **Dense `Forr_1(Deg_3)` (`m = \Theta(n^3)`):** Now in $O(\varepsilon^{-2} n^{3/2} 2^{n-\sqrt{2n}})$ time and $O(n^2)$ space, with exact barriers ruling out linear-slice quadraticization ($n - \sqrt{6n}$) and `LPTWY17`/Lucas-bit methods ($\log_2 n$). Breaking $2^{n - O(\sqrt{n})}$ to $O^*(2^{(1-\delta)n})$ for **arbitrary dense** cubic exponential sums $S(q) = \sum_{x \in \mathbb{F}_2^n} (-1)^{q(x)}$ remains a sharp, clean open problem (requiring genuinely non-linear/non-slice algebraic or Fourier techniques).

---

## 4. Red-Team Self-Check

- **Relativization (`T6`, Raz–Tal):** All speedups are strictly white-box on explicit ANF polynomials $p_1, p_2$, fully consistent with `T6`.
- **Promise-Gap Legality & Pointwise Bounds:** `Hybrid-Forr1-MC` obeys the **pointwise** bound $|Z_t| \le 2^{k/2}(4/3)^{m'}$ unconditionally (because $d = 2r \le n - k \implies 2^{(k+d-n)/2} \le 1$ for every quadratic form, even delta-spikes and bent functions), with zero anti-concentration assumption and zero forbidden-band queries.
- **`PH`-Collapse (`T8`, `T25.1`):** Only scalar additive amplitudes $\Phi_1$ or exact sums $S(q)$ are computed; zero `SampBQP` `PH` collapse.
- **Boundary Checks:** In Thm 1.2(1b), the $c_i = 3$ case was verified for all $b_i \in [0, 5]$ (not just $b_i = 1$) and $c_i = 5$ hits exact equality $5(3C_2 - 1) = 2\beta - 1$. In Thm 1.1(1), all 8 truth-table rows of $Q_0, \dots, Q_7$ were checked by hand.

---

## 5. External Theorems Cited

1. **Dickson (1901) / Lidl–Niederreiter (*Finite Fields*):** Symplectic normal form of quadratic forms over $\mathbb{F}_2$ in $O(n^3)$ time.
2. **Tutte (1947) / Berge (1958) & Edmonds (*Canad. J. Math.* 1965):** Berge–Tutte matching formula and polynomial-time blossom algorithm.
3. **Harris (1960) / Fortuin–Kasteleyn–Ginibre (*Comm. Math. Phys.* 1971):** FKG inequality for monotone events on product spaces.
4. **Bravyi–Gosset (*PRL* 2016) / Bravyi–Browne–Calpin–Campbell–Gosset–Howard (*Quantum* 2019):** Stabilizer-extent simulation framework ($\xi(|CCZ\rangle) = 16/9$, re-proved self-contained in Thm 1.1(1)).
5. **Chvátal–McDiarmid (*Combinatorica* 1992):** $\tau(H) \le \frac{n+m}{4}$ for 3-uniform hypergraphs (re-proved constructively in Thm 1.2(2) and generalized to the hybrid bound).
6. **Ax (*Amer. J. Math.* 1964); Lokshtanov–Paturi–Tamaki–Williams–Yu (*SODA* 2017); Björklund–Kaski–Williams (*ICALP* 2019); Dinur (*SODA* 2021):** Divisibility and $O^*(2^{(1-1/(cd))n})$ decision/parity `MQ` algorithms (cited in barrier Thm 1.4(3)).

---

## 6. Recommended Next Dispatches

1. **Multi-`CCZ` Block Stabilizer Extent (`Qassim–Pashayan–Gosset`):** Two `CCZ` gates sharing 1 or 2 qubits (e.g., $x_1 x_2 (x_3 + x_4)$ has **1** effective `CCZ` after a CNOT!) have strictly lower joint extent than $(16/9)^2$. Test whether CNOT-basis compression + 2-`CCZ` block extent pushes $\Delta = 2$ below $2^{0.35 n}$ and $\Delta = 3$ below $2^{0.44 n}$.
2. **Exact Treewidth/Pathwidth of Sparse Random 3-Hypergraphs vs. Hybrid Hitting Sets:** Compare exact treewidth DP (Thm 1.3(2)) against `Hybrid-Forr1-MC` on sparse random `Max-3-XORSAT` / `29` Thm 2.2 LDPC instances at $\Delta \in \{2, 3, 4\}$ (where pathwidth of random 3-regular hypergraphs can beat $0.3773 n$!).
3. **Sub-$2^{n - O(\sqrt{n})}$ Dense `Deg_3` via Non-Linear / Polynomial-System Decomposition:** Test whether decomposing a dense cubic polynomial into a **small number of low-rank cubic forms** modulo a **non-linear** (quadratic-variety) slice—or fast rectangular matrix multiplication on partial derivatives $D_a q$—can break the $n - \sqrt{6n}$ linear-slice barrier of Thm 1.4(2).
