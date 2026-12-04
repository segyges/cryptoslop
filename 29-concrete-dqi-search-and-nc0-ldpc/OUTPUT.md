# Branch 29 — Concrete Classical `OPI` / `Max-LINSAT` Search at DQI Semicircle & Clean Closure of White-Box `NC^0` LDPC `DQI`

## Executive Verdict: `PROVED`

- **Exact Moment `MoCE-DQI` & MDS Reduction (`[Proved]`, Thm 1.1):** Upgrading `TFNP` existence (`T25.4`, `T26.2`) to concrete runnable deterministic search, we give an explicit Method of Conditional Expectations algorithm (`MoCE-DQI`) outputting $x^* \in \mathbb{F}_p^n$ with $f(x^*) \ge \langle \psi_{\mathrm{DQI}} | H_f | \psi_{\mathrm{DQI}} \rangle$ in deterministic time $O(n^2 \ell^2 \binom{m+2\ell+1}{2\ell+1})$ on `Max-XORSAT` ($p=2$, arbitrary $B$: **`P`** for $\ell = O(1)$, **`DTIME`$(2^{O(\log^2 m)})$** for $\ell = O(\log m)$) and $O(m \cdot p^{2\ell+1})$ on `OPI` via exact MDS degree reduction (**`P`** for $\ell = O(1), p = \mathrm{poly}(m)$).
- **Exact `OPI` Classical-vs-DQI Search Threshold (`[Proved]`, Thm 1.2):** On `OPI` with rate $R = n/m \in (0, 1)$ and target density $\mu = r/p \in (0, 1)$, explicit $\tilde{O}(m)$-time MDS interpolation (`Interp-Rand`) achieves $F_{\mathrm{Interp}}(R, \mu) = R + (1-R)\mu$ and **strictly matches or beats** DQI's semicircle law $F_{\mathrm{DQI}}(R, \mu)$ if and only if $\mu \le 1/2$ and $R \ge R_{\mathrm{crit}}(\mu) := \frac{8\mu(1-\mu)}{1 + 4\mu(1-\mu)}$. Conversely, for $\ell = \Theta(m)$ inside $\mathcal{G}_{\mathrm{OPI}} := \{\mu > 1/2 \text{ or } R < R_{\mathrm{crit}}(\mu)\}$, we pinpoint the exact dual-distance barrier defeating both `MoCE-DQI` and Monte Carlo conditioning (`20` Thm 1.1).
- **White-Box `NC^0` LDPC `DQI` Exact `P` / `QP` Dequantization (`[Proved]`, Thm 2.1 — Branch `24` Cleanup):** *(Note: `24-nc0-ldpc-dqi-and-cubic-eth/verify_branch24.py` was absent upon inspection, so all `NC^0` LDPC `DQI` results are proved cleanly from first principles.)* For bounded-degree LDPC $B$ ($\Delta_R, \Delta_C = O(1)$), bounded-fan-out `NC^0_c` decoder $D$, and **both** product and full Dicke states $|\Phi\rangle$ (via an exact $O(m^4)$ saddle-point product decomposition), unpostselected `Promise-DQI-Bias` on any $w$-DNF/CNF observable whose term-lightcone graph has treewidth $\mathrm{tw}$ is computed **exactly** in deterministic time $O(m^4 s \cdot 2^{O((\mathrm{tw}+1)w)})$—collapsing the block-disjoint $\mathsf{AC}^0$ observables of `20` Thm 1.2(3) from $2^{\Omega(\sqrt{n\log n})}$ black-box queries to **deterministic `P`**.
- **Sharp `NC^0_4` LDPC `Forr_1(Deg_3)` Hardness Twin (`[Proved]`, Thm 2.2):** Conversely, there is an explicit full-rank distinct-row LDPC matrix $B \in \mathbb{F}_2^{(n+3m)\times(n+2m)}$ with $\Delta_R = \Delta_C = 2$ and an explicit `NC^0_4` decoder $D$ whose unpostselected state is **pure** $\rho_D = (H^{\otimes n}|\psi_{p_1}\rangle\langle\psi_{p_1}|H^{\otimes n}) \otimes |1^m 0^m\rangle\langle 1^m 0^m|$, embedding all of `Forr_1(Deg_3)` (and bounded-occurrence `Forr_1(Deg_3)` at bounded fan-out).

---

## 1. Main Findings, Theorems & Self-Contained Proofs

### 1.1 Concrete Deterministic Search: `MoCE-DQI` and Exact MDS Degree Reduction

Let prime $p \ge 2$, full-rank $B \in \mathbb{F}_p^{m \times n}$, $C^\perp := \ker(B^\top)$ with minimum Hamming distance $d^\perp$, target subsets $S_1, \dots, S_m \subseteq \mathbb{F}_p$ with $|S_i| = r_i \in [1, p-1]$, $\mu_i := r_i/p$, and $f(x) := \sum_{i=1}^m \mathbf{1}_{S_i}((Bx)_i)$. For uniform $|S_i| = r$ ($\mu = r/p, \sigma = \sqrt{\mu(1-\mu)}$) and $2\ell + 1 \le d^\perp - 1$, let $a_+ := (1-\mu)/\sigma$, $a_- := -\mu/\sigma$, $K_d(s) := [T^d](1+a_+ T)^s(1+a_- T)^{m-s}$ (degree-$d$ Krawtchouk polynomial), and for unit $\alpha = (\alpha_0, \dots, \alpha_\ell) \in \mathbb{R}^{\ell+1}$ let $Q_\ell(s) := \sum_{d=0}^\ell \alpha_d \binom{m}{d}^{-1/2} K_d(s)$.

**Theorem 1.1 (`[Proved]`).**
1. *(Exact Polynomial Reweighting):* For uniform $|S_i| = r$ and $2\ell \le d^\perp - 1$, the DQI output distribution on symmetric state $|\Phi\rangle = \sum_{d=0}^\ell \alpha_d |\phi_d\rangle$ satisfies $P_{\mathrm{DQI}}(x) = p^{-n} Q_\ell(f(x))^2$ for all $x \in \mathbb{F}_p^n$.
2. *(Deterministic `MoCE-DQI`):* For **any** $B \in \mathbb{F}_p^{m \times n}$, $\{S_i\}$, and degree-$\ell$ polynomial $Q(s) \in \mathbb{Q}[s]$ with $\mathbb{E}_x[Q(f(x))^2] > 0$, Algorithm `MoCE-DQI` deterministically outputs $x^* \in \mathbb{F}_p^n$ with $f(x^*) \ge \mathbb{E}_x[f(x) Q(f(x))^2] / \mathbb{E}_x[Q(f(x))^2]$ in time:
   - $O\!\left(n^2 \ell^2 \binom{m+2\ell+1}{2\ell+1}\right)$ for `Max-XORSAT` ($p=2$, $|S_i|=1$: **`P`** for $\ell = O(1)$, **`DTIME`$(2^{O(\log^2 m)})$** for $\ell = O(\log m)$);
   - $O\!\left(n^2 \ell^2 p^{\ell + 3/2} \binom{m+2\ell+1}{2\ell+1}\right)$ for general `Max-LINSAT` over $\mathbb{F}_p$ (**`P`** for $\ell = O(1), p = \mathrm{poly}(m)$).
   In particular, for $2\ell + 1 \le d^\perp - 1$ and rationalized top eigenvector $\tilde{\alpha}$ of $M_\ell$ (`08` Thm 2.1(2)) to precision $1/(4m^2)$, `MoCE-DQI` outputs $x^*$ with $f(x^*) \ge \lfloor \langle \psi_{\mathrm{DQI}} | H_f | \psi_{\mathrm{DQI}} \rangle \rfloor$ (and $\ge \langle \psi_{\mathrm{DQI}} | H_f | \psi_{\mathrm{DQI}} \rangle$ whenever $\langle f \rangle_{\mathrm{DQI}} \notin \mathbb{Z}$ with precision $< \frac{1}{2}\{\langle f \rangle_{\mathrm{DQI}}\}$).
3. *(Exact MDS Degree Reduction for `OPI`):* On `OPI` ($B$ Vandermonde of rank $n$, $d^\perp = n+1$, $2\ell + 1 \le n$), for every $j \le n - 2\ell - 1$ and every prefix $a = (a_{n-j}, \dots, a_{n-1}) \in \mathbb{F}_p^j$ of highest-degree coefficients, $P_{\mathrm{DQI}}(x_{[n-j..n-1]} = a) = p^{-j}$ and $\mathbb{E}_{P_{\mathrm{DQI}}}[f(x) \mid x_{[n-j..n-1]} = a] \equiv \langle \psi_{\mathrm{DQI}} | H_f | \psi_{\mathrm{DQI}} \rangle$ are **identically constant**. Consequently, setting the top $n - 2\ell - 1$ coefficients to $0$ preserves $\langle f \rangle_{\mathrm{DQI}}$ exactly, and exhaustive evaluation over $\mathbb{F}_p^{2\ell+1}$ deterministically finds $x^* \in \mathbb{F}_p^n$ with $f(x^*) \ge \langle \psi_{\mathrm{DQI}} | H_f | \psi_{\mathrm{DQI}} \rangle$ in time **$O(m \cdot p^{2\ell+1})$** (**`P`** for $\ell = O(1), p = \mathrm{poly}(m)$).

*Proof.*
**(1)** By `08` Thm 2.1, $|\hat{h}_k\rangle = \sum_{a \in \mathbb{F}_p^\times} \hat{h}_k(a)|a\rangle$ satisfies $\sum_{a \in \mathbb{F}_p^\times} \hat{h}_k(a)\omega_p^{av} = h_k(v)$ since $\hat{h}_k(0) = 0$. Since $2\ell < d^\perp$, $w \mapsto B^\top w$ is injective on $\{|w| \le \ell\}$, so $F_p^{\otimes n}$ maps $|\Phi\rangle = \sum_{d=0}^\ell \alpha_d \binom{m}{d}^{-1/2} \sum_{|A|=d}|\hat{h}_A\rangle$ to $|\psi_\Phi\rangle = p^{-n/2}\sum_x g(x)|x\rangle$ with $g(x) = \sum_{d=0}^\ell \alpha_d \binom{m}{d}^{-1/2} e_d(h_1((Bx)_1), \dots, h_m((Bx)_m))$. Because $f(x)$ entries of $h_k((Bx)_k)$ equal $a_+$ and $m - f(x)$ equal $a_-$, $e_d(h((Bx))) = [T^d](1+a_+ T)^{f(x)}(1+a_- T)^{m-f(x)} = K_d(f(x))$, giving $P_{\mathrm{DQI}}(x) = p^{-n}Q_\ell(f(x))^2$.

**(2)** Define the valid probability distribution $\mu_Q(x) := Q(f(x))^2 / \sum_{x'} Q(f(x'))^2$. For $j = 0, \dots, n$ and $a = (a_1, \dots, a_j) \in \mathbb{F}_p^j$, set $D_j(a) := \mathbb{E}_{z \sim U(\mathbb{F}_p^{n-j})}[Q(f(a, z))^2]$ and $N_j(a) := \mathbb{E}_{z \sim U(\mathbb{F}_p^{n-j})}[f(a, z)Q(f(a, z))^2]$. Expanding $Q(s)^2$ and $s Q(s)^2$ into powers $s^t$ ($0 \le t \le 2\ell+1$) reduces $D_j(a), N_j(a)$ to the moments $M_t(a) := \mathbb{E}_z[f(a, z)^t] = \sum_{i_1,\dots,i_t \in [m]} \Pr_z[\forall u \le t, c_{i_u} + b_{i_u}^\top z \in S_{i_u}]$, where $c_i := \sum_{q=1}^j B_{i,q} a_q$ and $b_i^\top := B_{i, [j+1..n]}$. Grouping into unordered multisets gives $\binom{m+t-1}{t}$ terms. For each multiset, let $M \in \mathbb{F}_p^{t \times (n-j)}$ have rows $b_{i_u}^\top$ and rank $r_M \le t$ (computed in $O(t^2 n)$ ops):
- For $p = 2, |S_i| = 1$: the probability is $2^{-r_M}$ if $M z = y \oplus c$ is consistent, else $0$ ($O(t^2 n)$ time).
- For general $p$: either enumerate the $r_M$ independent rows $v_u \in S_{j_u}$ (cost $O(t \cdot p^{r_M})$) or evaluate the dual Fourier sum $\sum_{\gamma \in \ker(M^\top)} \prod_{u=1}^t \widehat{\mathbf{1}_{S_{i_u}}}(\gamma_u) \omega_p^{\gamma_u c_{i_u}}$ (cost $O(t \cdot p^{t - r_M})$); taking the smaller gives $O(t^2 n + t \cdot p^{t/2})$.

*Algorithm `MoCE-DQI` (Pseudocode):*
```text
Input: B in F_p^{m x n}, sets S_1..S_m, degree-l polynomial Q(s) = sum_{d=0}^l c_d s^d.
1. Initialize prefix a = ().
2. For j = 1 to n:
     For each v in F_p:
       Compute M_t(a, v) = E_z[f(a, v, z)^t] for t = 0..2l+1 via rank/Fourier multiset sum.
       Evaluate D_j(a, v) = sum_t [s^t]Q(s)^2 * M_t(a, v) and N_j(a, v) = sum_t [s^t](s Q(s)^2) * M_t(a, v).
     Pick a_j in argmax_{v in F_p : D_j(a, v) > 0} (N_j(a, v) / D_j(a, v)); append a_j to a.
3. Output x* = (a_1, ..., a_n).
```
Since $D_{j-1}(a) = p^{-1}\sum_v D_j(a, v) > 0$ and $N_{j-1}(a) = p^{-1}\sum_v N_j(a, v)$, the mediant inequality guarantees $D_j(a, a_j) > 0$ and $N_j(a, a_j)/D_j(a, a_j) \ge N_{j-1}(a)/D_{j-1}(a)$. By induction, $f(x^*) = N_n(x^*)/D_n(x^*) \ge N_0/D_0 = \mathbb{E}_{\mu_Q}[f]$.

**(3)** Partition $B = [B_2 \mid B_1]$ where $B_2 \in \mathbb{F}_p^{m \times (n-j)}$ holds the first $n-j$ Vandermonde columns $1, \alpha_i, \dots, \alpha_i^{n-j-1}$ and $B_1 \in \mathbb{F}_p^{m \times j}$ holds the top $j$ columns. Then $\ker(B_2^\top)$ is a GRS code of minimum distance $d_j^\perp = n - j + 1$. Summing $P_{\mathrm{DQI}}(x)$ over $x_2 \in \mathbb{F}_p^{n-j}$ gives:
$$P_j(a) = \frac{1}{p^j} \sum_{\substack{|w|,|w'|\le \ell \\ B_2^\top(w'-w) = 0}} \overline{\beta_w}\beta_{w'} \omega_p^{(w'-w)^\top B_1 a}.$$
Whenever $j \le n - 2\ell - 1$, we have $|w' - w| \le 2\ell < d_j^\perp$, forcing $w' = w$ and hence $P_j(a) = p^{-j}\sum_{|w|\le\ell}|\beta_w|^2 = p^{-j}$. Likewise, in $\langle \psi_{\mathrm{DQI}} | H_f \Pi_{x_1 = a} | \psi_{\mathrm{DQI}} \rangle$, every term has $|w' - w + c e_k| \le 2\ell + 1 < d_j^\perp$, forcing $w' - w + c e_k = 0$ and eliminating $a$ identically. Setting $a = 0^j$ restricts $P(X)$ to degree $< 2\ell + 1$ with identical expectation $\langle f \rangle_{\mathrm{DQI}}$, so brute-forcing $\mathbb{F}_p^{2\ell+1}$ in $O(m \cdot p^{2\ell+1})$ time finds $x^*$ with $f(x^*) \ge \langle f \rangle_{\mathrm{DQI}}$. $\blacksquare$

---

### 1.2 Exact Classical-vs-DQI Search Threshold on `OPI`

For `OPI` with rate $R := n/m \in (0, 1)$, uniform density $\mu := r/p \in (0, 1)$, and maximum Berlekamp–Welch radius $\ell = \lfloor (n-1)/2 \rfloor$ ($\lambda := \ell/m \to R/2$), minimizing $\Phi(\eta)/m = \eta\lambda + \frac{1}{2}(1 - \eta + \sqrt{(1-\eta)^2 + 4\eta\mu})$ (`08` Thm 2.1) at $\eta^* = 1 - 2\mu + (1-2\lambda)\sigma/\sqrt{\lambda(1-\lambda)}$ (for $\lambda \le 1-\mu$, else $\eta^* = 0$) yields the exact asymptotic DQI semicircle fraction:
$$F_{\mathrm{DQI}}(R, \mu) := \begin{cases} \left(\sqrt{\mu(1 - R/2)} + \sqrt{(1-\mu)R/2}\right)^2 & \text{if } R/2 \le 1 - \mu, \\ 1 & \text{if } R/2 > 1 - \mu. \end{cases}$$

*Algorithm `Interp-Rand` (Pseudocode):*
```text
Input: Distinct alpha_1..alpha_m in F_p, sets S_1..S_m (|S_i| = r_i = mu_i * p), degree bound n <= m.
1. Sort indices so mu_1 <= mu_2 <= ... <= mu_m.
2. For i = 1..n-1, pick y_i in S_i arbitrarily.
3. If p = poly(m): for all y_n in F_p, interpolate unique deg < n polynomial P_{y_n} with
   P_{y_n}(alpha_i) = y_i (i=1..n), compute f(P_{y_n}), and output argmax f(P_{y_n}).
   Else (large p): sample y_n ~ U(F_p), interpolate P_{y_n}, and output P_{y_n} (expected score >= threshold).
```

**Theorem 1.2 (`[Proved]`).**
1. *(`Interp-Rand` Guarantee):* On any `OPI` instance (even non-uniform $|S_i| = r_i$), `Interp-Rand` runs in $\tilde{O}(m)$ randomized time (or deterministic $O(m p)$ for $p = \mathrm{poly}(m)$) and achieves objective $\ge (n-1) + \sum_{j=n}^m \mu_j$; for uniform $\mu$, $F_{\mathrm{Interp}}(R, \mu) := R + (1-R)\mu$.
2. *(Exact Crossover Threshold):* For all $(R, \mu) \in (0, 1)^2$,
   $$F_{\mathrm{Interp}}(R, \mu) \ge F_{\mathrm{DQI}}(R, \mu) \iff \mu \le \frac{1}{2} \;\text{ and }\; R \ge R_{\mathrm{crit}}(\mu) := \frac{8\mu(1-\mu)}{1 + 4\mu(1-\mu)}.$$
   In particular, as $\mu \to 0$ (small-list `OPI`), $R_{\mathrm{crit}}(\mu) \sim 8\mu \to 0$, and `Interp-Rand` achieves $R$ vs. DQI's $R/2$ (2$\times$ DQI), whereas Guruswami–Sudan list recovery ($\sqrt{r R}$) is vacuous whenever $r R \ge 1$.
3. *(Surviving Gap & Conditioning Barrier):* Inside $\mathcal{G}_{\mathrm{OPI}} := \{(R, \mu) : \mu > 1/2 \text{ or } R < R_{\mathrm{crit}}(\mu)\}$ at linear radius $\ell = \Theta(m)$, $F_{\mathrm{DQI}} > F_{\mathrm{Interp}}$ (at $\mu = 1/2$, $F_{\mathrm{DQI}} - F_{\mathrm{Interp}} = \frac{1}{2}\sqrt{R(2-R)} - \frac{R}{2} = \Theta(\sqrt{R})$ as $R \to 0$). Moreover, although the prefix projector $\Pi_{x_{[1..j]} = a}$ has exact Fourier $L_1$-norm $\|\widehat{\Pi}\|_1 = 1$, its DQI probability $P_j(a) \approx p^{-j}$ forces `20` Thm 1.1's Monte Carlo estimator to use $\Omega(p^{2j})$ samples to resolve $\mathbb{E}_{P_{\mathrm{DQI}}}[f \mid x_{[1..j]}=a]$, while exact `MoCE-DQI` sees zero signal for $j \le n - 2\ell - 1$ (Thm 1.1(3)) and encounters nontrivial dual codewords of $\ker(B_2^\top)$ for $j > n - 2\ell - 1$.

*Proof.*
**(1)** Because $B$ is Vandermonde of rank $n$, any $n$ coordinates $(P(\alpha_1), \dots, P(\alpha_n))$ bijectively determine $P$. Fixing $P(\alpha_i) = y_i \in S_i$ ($i \le n-1$) and drawing $P(\alpha_n) \sim U(\mathbb{F}_p)$ makes every $P(\alpha_j)$ ($j \ge n$) marginally uniform on $\mathbb{F}_p$ (since the Lagrange coefficient $L_n(\alpha_j) \neq 0$), so $\mathbb{E}[f(P)] = (n-1) + \sum_{j=n}^m \mu_j$.
**(2)** If $R/2 \ge 1 - \mu$, then $F_{\mathrm{DQI}} = 1 > R + (1-R)\mu = F_{\mathrm{Interp}}$. If $R/2 < 1 - \mu$, subtracting gives:
$$F_{\mathrm{DQI}}(R, \mu) - F_{\mathrm{Interp}}(R, \mu) = \sqrt{R(2-R)\mu(1-\mu)} - \frac{R}{2}.$$
This is $\le 0$ iff $R^2/4 \ge R(2-R)\mu(1-\mu) \iff R \ge R_{\mathrm{crit}}(\mu) = \frac{8\mu(1-\mu)}{1 + 4\mu(1-\mu)}$. Finally, $R_{\mathrm{crit}}(\mu) \le 2(1-\mu) \iff 4\mu \le 1 + 4\mu(1-\mu) \iff 4\mu^2 \le 1 \iff \mu \le 1/2$. Thus for $\mu > 1/2$, $R < 2(1-\mu) < R_{\mathrm{crit}}(\mu)$ implies $F_{\mathrm{DQI}} > F_{\mathrm{Interp}}$ everywhere, while for $\mu \le 1/2$, $R_{\mathrm{crit}}(\mu) \le 1 \le 2(1-\mu)$ gives the exact threshold.
**(3)** $\Pi_{x_{[1..j]}=a}(x) = p^{-j}\sum_{u \in \mathbb{F}_p^j \times \{0\}^{n-j}} \omega_p^{u^\top x - u_{[1..j]}^\top a}$ has $\sum_u |\widehat{\Pi}(u)| = p^j \cdot p^{-j} = 1$, yet additive $\pm \varepsilon$ estimation of $\langle \psi_{\mathrm{DQI}} | H_f \Pi | \psi_{\mathrm{DQI}} \rangle / P_j(a)$ requires $\varepsilon \le O(P_j(a)) \approx p^{-j}$. $\blacksquare$

| `OPI` Regime $(\mu, R)$ | $R_{\mathrm{crit}}(\mu)$ | `Rand` ($\mu$) | `Interp-Rand` (`P`) | DQI (`D1`) | Gap ($F_{\mathrm{DQI}} - F_{\mathrm{Interp}}$) | Winner |
| :--- | :---: | :---: | :---: | :---: | :---: | :--- |
| $(0.50,\; 0.10)$ | $1.0000$ | $0.5000$ | $0.5500$ | $0.7179$ | $+0.1679$ | **DQI** |
| $(0.50,\; 0.50)$ | $1.0000$ | $0.5000$ | $0.7500$ | $0.9330$ | $+0.1830$ | **DQI** |
| $(0.50,\; 0.90)$ | $1.0000$ | $0.5000$ | $0.9500$ | $0.9975$ | $+0.0475$ | **DQI** |
| $(0.25,\; 0.50)$ | $0.8571$ | $0.2500$ | $0.6250$ | $0.7500$ | $+0.1250$ | **DQI** |
| $(0.25,\; 0.90)$ | $0.8571$ | $0.2500$ | **$0.9250$** | $0.9058$ | $-0.0192$ | **`Interp-Rand` (`P`)** |
| $(0.10,\; 0.60)$ | $0.5294$ | $0.1000$ | **$0.6400$** | $0.6150$ | $-0.0250$ | **`Interp-Rand` (`P`)** |
| $(0.01,\; 0.50)$ | $0.0762$ | $0.0100$ | **$0.5050$** | $0.3412$ | $-0.1638$ | **`Interp-Rand` (`P`)** |
| $(0.75,\; 0.50)$ | — | $0.7500$ | $0.8750$ | $1.0000$ | $+0.1250$ | **DQI** |

---

### 1.3 Clean Closure of White-Box `NC^0` LDPC `DQI` (`Branch 24` Cleanup)

Consider `Max-XORSAT` DQI ($p = 2$) with $B \in \mathbb{F}_2^{m \times n}$ having row weights $\le \Delta_R$ and column weights $\le \Delta_C$, classical decoder $D : \mathbb{F}_2^n \to \mathbb{F}_2^m$ in $\mathsf{NC}^0_c$ (each $D_i(u)$ depends on $\le c$ bits of $u$), and unpostselected output state $\rho_D$ on register 2. Call $D$ **bounded-fan-out** ($d_{\mathrm{in}}$) if each syndrome bit $u_j$ is read by at most $d_{\mathrm{in}}$ output bits $D_i(u)$.

**Theorem 2.1 (`[Proved]` — Exact `P` / `QP` Dequantization of Bounded-Degree, Bounded-Fan-Out `NC^0` LDPC `DQI`).**
*Let $\Delta_R, \Delta_C, c, d_{\mathrm{in}} = O(1)$, and let $|\Phi\rangle$ be either (a) any product state $\bigotimes_{i=1}^m |\phi_i\rangle$, or (b) any symmetric Dicke superposition $\sum_{d=0}^\ell \alpha_d |D^m_d(s)\rangle$ ($s \in \{\pm 1\}^m$). Then:*
1. *(`QNC^0` Lightcone):* For product $|\Phi\rangle$, the unpostselected DQI circuit $V_{\mathrm{DQI}} = (I_m \otimes H^{\otimes n}) U_D U_{B^\top} (\bigotimes_i U_i \otimes I_n)$ compiles to constant depth $d_Q = O(\Delta_R + \Delta_C + c \cdot d_{\mathrm{in}})$, so every output qubit $x_j$ has backward lightcone $L(j)$ of size $\le L_{\max} := 2^{d_Q} = O(1)$, and the lightcone intersection graph $\mathcal{G}_D$ on $[n]$ has max degree $\le L_{\max}^2 = O(1)$.
2. *(Exact `P` / `QP` Contraction for Bounded-Treewidth `DNF`/`CNF` & Dicke States):* Let $\Pi(x) = \bigvee_{t=1}^s T_t(x)$ (or $\bigwedge_{t=1}^s T_t(x)$) be a $w$-DNF/$w$-CNF whose term-lightcone interaction graph $\mathcal{H}_\Pi$ (edge $(t, t')$ iff $L(T_t) \cap L(T_{t'}) \neq \emptyset$) has treewidth $\mathrm{tw}$. Then $\mathrm{Tr}(\rho_D M_\Pi)$ is computed **exactly** in deterministic time:
   - $O\!\left(s \cdot 2^{O((\mathrm{tw}+1) w L_{\max})}\right)$ for product $|\Phi\rangle$;
   - $O\!\left(m^4 s \cdot 2^{O((\mathrm{tw}+1) w L_{\max})}\right)$ for arbitrary Dicke superpositions $|\Phi\rangle = \sum_{d=0}^\ell \alpha_d |D^m_d(s)\rangle$.
   In particular, for **block-disjoint $\mathsf{AC}^0_2/\mathsf{AC}^0_3$ observables** ($\mathrm{tw} = 0$, $w = O(\log n)$, matching `20` Thm 1.2(3)), white-box bounded-degree `NC^0` LDPC `DQI` collapses from $2^{\Omega(\sqrt{n\log n})}$ black-box queries to **deterministic `P`** (and to **`DTIME`$(2^{\mathrm{polylog}\,n})$** whenever $(\mathrm{tw}+1)w = O(\mathrm{polylog}\,n)$).

*Proof.*
**(1)** By König's edge-coloring theorem on the $(\Delta_R, \Delta_C)$-bounded bipartite Tanner graph of $B$, $U_{B^\top}$ decomposes into $\max(\Delta_R, \Delta_C)$ layers of disjoint CNOT gates. Similarly, the bipartite dependency graph between $u \in \mathbb{F}_2^n$ and $D(u) \in \mathbb{F}_2^m$ has max degree $\le \max(c, d_{\mathrm{in}})$; coloring its conflict graph (degree $\le c d_{\mathrm{in}}$) with $c d_{\mathrm{in}} + 1$ colors executes $U_D$ in $c d_{\mathrm{in}} + 1$ disjoint layers of $(c+1)$-qubit gates (each compiling to $O(2^c)$ 2-qubit gates). Hence $V_{\mathrm{DQI}}$ has constant depth $d_Q = O(1)$, giving $|L(j)| \le L_{\max} = 2^{d_Q}$ and $\deg(\mathcal{G}_D) \le L_{\max}^2$.

**(2)** For product $|\Phi\rangle$, write $\Pi = 1 - \prod_{t=1}^s \neg T_t$. Since register 1 is traced out ($I_m$), $\mathrm{Tr}(\rho_D M_{\neg \Pi}) = \langle \Phi, 0^n | \prod_{t=1}^s A_t | \Phi, 0^n \rangle$, where each operator $A_t := V_{\mathrm{DQI}}^\dagger (I_m \otimes M_{\neg T_t}) V_{\mathrm{DQI}}$ acts nontrivially strictly on the qubit set $L(T_t) := \bigcup_{j \in \mathrm{var}(T_t)} L(j)$ of size $\le w L_{\max}$. The hypergraph with hyperedges $\{L(T_t)\}$ inherits treewidth $\le (\mathrm{tw}+1) w L_{\max}$ from $\mathcal{H}_\Pi$ (replacing each vertex $t$ in a tree decomposition of $\mathcal{H}_\Pi$ by all qubits in $L(T_t)$), so Markov–Shi tensor contraction (`T11.3`) computes $\mathrm{Tr}(\rho_D M_\Pi)$ exactly in deterministic time $O(s \cdot 2^{O((\mathrm{tw}+1)w L_{\max})})$.

For Dicke states $|D^m_d(s)\rangle$ ($0 \le d \le m$), set $r_d := \sqrt{d/(m-d)}$ ($r_0 := 0, r_m := \infty$), $\theta_k := 2\pi k/(m+1)$, and product state $|\phi(r_d, \theta_k)\rangle := \bigotimes_{i=1}^m (1 + r_d^2)^{-1/2}(|0\rangle + s_i r_d e^{i\theta_k}|1\rangle)$. Discrete Fourier orthogonality gives the **exact** identity:
$$|D^m_d(s)\rangle = \frac{c_d}{m+1} \sum_{k=0}^m e^{-id\theta_k} |\phi(r_d, \theta_k)\rangle, \qquad c_d := \frac{(1+r_d^2)^{m/2}}{r_d^d \sqrt{\binom{m}{d}}} = \frac{1}{\sqrt{\Pr[\mathrm{Bin}(m, d/m) = d]}} \le \sqrt{m+1},$$
where the bound holds because $d$ is the mode of $\mathrm{Bin}(m, d/m)$ over $m+1$ outcomes. Expanding $\mathrm{Tr}(\rho_D(\Phi) M_{\neg\Pi})$ gives $(\ell+1)^2 (m+1)^2 \le (m+1)^4$ cross-terms $\langle \phi(r_d, \theta_k), 0^n | \prod_{t=1}^s A_t | \phi(r_{d'}, \theta_{k'}), 0^n \rangle$. Each cross-term has product bra and ket, so qubits outside $\bigcup_t L(T_t)$ factor out as 1-qubit inner products and the remaining network contracts via `T11.3` in $O(s \cdot 2^{O((\mathrm{tw}+1)w L_{\max})})$ time (with $O(m \log m)$ bits of precision since $c_d c_{d'} \le m+1$). $\blacksquare$

**Theorem 2.2 (`[Proved]` — Sharp `NC^0_4` LDPC `DQI` Embedding of `Forr_1(Deg_3)`).**
*For every pair $p_1, p_2 \in \mathcal{D}_3(\mathbb{F}_2^n)$ where $p_1(u) = \bigoplus_{i=1}^m M_i(u)$ is a sum of $m$ cubic monomials (max variable occurrence $\Delta$), there exists an explicit full-rank, distinct-row LDPC matrix $B \in \mathbb{F}_2^{(n+3m)\times(n+2m)}$ with $\Delta_R = \Delta_C = 2$ and an explicit `NC^0_4` decoder $D : \mathbb{F}_2^{n+2m} \to \mathbb{F}_2^{n+3m}$ (fan-in $\le 4$, fan-out $\le 1 + 3\Delta$) such that on uniform product $|\Phi\rangle = 2^{-(n+3m)/2}\sum_w s^w |w\rangle$, the unpostselected DQI state is **exact and pure**:*
$$\rho_D = \big(H^{\otimes n}|\psi_{p_1}\rangle\langle\psi_{p_1}|H^{\otimes n}\big) \otimes |1^m 0^m\rangle\langle 1^m 0^m|,$$
*so $\mathrm{Tr}(\rho_D M_\Pi) = \frac{1}{2}(1 - \Phi_1(p_1, p_2))$ for $\Pi(x, z, z') := \frac{1 - (-1)^{p_2(x)}}{2}$. Thus unbounded-fan-out `NC^0_4` LDPC `DQI` embeds all of `Forr_1(Deg_3)`, and bounded-fan-out ($\Delta = O(1)$) `NC^0_4` LDPC `DQI` embeds bounded-occurrence `Forr_1(Deg_3)`.*

*Proof.* Set $B := I_n \oplus \bigoplus_{i=1}^m B_\triangle$ where $B_\triangle := \begin{psmallmatrix} 1 & 0 \\ 0 & 1 \\ 1 & 1 \end{psmallmatrix}$. Then $B$ has $n + 3m$ pairwise distinct rows, full column rank $n + 2m$, $\Delta_R = \Delta_C = 2$, and $\ker(B^\top) = \{0^n\} \times \{000, 111\}^m$ (size $2^m$). Set signs $s^{(0)} := +1^n$ on $I_n$ and $s^{(i)} := (-1, +1, +1)$ on each $B_\triangle$ block. On syndrome $(u, v, v') \in \mathbb{F}_2^n \times \mathbb{F}_2^m \times \mathbb{F}_2^m$, define $D^{(0)}(u,v,v') := u$ and $D^{(i)}(u,v,v') := (v_i \oplus M_i(u),\; v'_i \oplus M_i(u),\; M_i(u))$ (fan-in $\le 4$, fan-out $\le 1 + 3\Delta$). Then $B_\triangle^\top D^{(i)} = (v_i, v'_i)^\top$, so $B^\top D(u,v,v') = (u,v,v')$ identically. Hence for every $w \in \mathbb{F}_2^{n+3m}$, $r := w \oplus D(B^\top w)$ lies in $\ker(B^\top)$ (100% support across $2^m$ sectors $W_r$), and for each $r \in \ker(B^\top)$ the map $(u,v,v') \mapsto w = D(u,v,v') \oplus r$ bijects onto $W_r$ with sign $s^w = \prod_{i=1}^m (-1)^{r_{i,1} \oplus v_i \oplus M_i(u)} = (-1)^{\sum r_{i,1}} (-1)^{\sum v_i} (-1)^{p_1(u)}$. Applying $H^{\otimes (n+2m)}$ gives $|\psi_r\rangle = (-1)^{\sum r_{i,1}} (H^{\otimes n}|\psi_{p_1}\rangle) \otimes |1^m\rangle \otimes |0^m\rangle$ for **every** $r \in \ker(B^\top)$, so tracing out $r$ leaves the pure state $\rho_D = (H^{\otimes n}|\psi_{p_1}\rangle\langle\psi_{p_1}|H^{\otimes n}) \otimes |1^m 0^m\rangle\langle 1^m 0^m|$. $\blacksquare$

---

## 2. Exact Axiom Usage & Needed Assumptions

- **Unconditional (`[Proved]`):** Thms 1.1, 1.2, 2.1, and 2.2 are **100% unconditional**, using only `D1`, `T11.3` (Markov–Shi tensor contraction), `T22` (Berlekamp–Welch), `T25.4`, `T26.2` (`08` Thm 2.1), and `T28.4` (`20` Thms 1.1–1.2).
- **Zero unproved assumptions** (`T4`, GRH, `PGC`, `PACC` are not needed; all algorithms in Thms 1.1, 1.2(1), and 2.1 are deterministic or elementary `BPP`).

---

## 3. Exact Bottleneck / Surviving Frontier

1. **`OPI` Concrete Search Frontier ($\mathcal{G}_{\mathrm{OPI}}$ at $\ell = \Theta(m)$):** While `MoCE-DQI` and MDS reduction close $\ell = O(1)$ in deterministic `P` (and $\ell = O(\log m)$ on `Max-XORSAT` in `QP`), and `Interp-Rand` beats DQI whenever $\mu \le 1/2, R \ge R_{\mathrm{crit}}(\mu)$, **no** concrete `BPP`/`BPQP` search algorithm is yet known to match $F_{\mathrm{DQI}}(R, \mu)$ at linear radius $\ell = \Theta(m)$ inside $\mathcal{G}_{\mathrm{OPI}}$ (sharpest benchmark: $\mu = 1/2, R \in (0, 1)$, e.g. $R = 0.5$: $0.9330$ vs. $0.7500$).
2. **White-Box `NC^0` LDPC `DQI` Frontier:** Thm 2.1 seals bounded-treewidth `AC^0` observables in deterministic `P`/`QP` (even for Dicke states), while Thm 2.2 shows degree-3 observables on $(\Delta_R = \Delta_C = 2)$ `NC^0_4` LDPC `DQI` already reach `Forr_1(Deg_3)`. The sole remaining middle ground is **high-treewidth (e.g., 2D-grid or expander-coupled) $\mathsf{AC}^0_2$ observables** on bounded-fan-out `NC^0` LDPC `DQI`.

---

## 4. Red-Team Self-Check

- **Relativization (`T6`, `20` Thm 1.2(3)):** Thm 2.1 bypasses `20` Thm 1.2(3)'s $2^{\Omega(\sqrt{n\log n})}$ black-box lower bound specifically via white-box `NC^0` lightcone locality + treewidth, while Thm 2.2 confirms that dropping observable locality immediately recovers `Forr_1(Deg_3)`.
- **Boundary & Precision Checks:** In Thm 1.2(2), the $\mu > 1/2$ saturation regime ($R/2 > 1 - \mu \implies F_{\mathrm{DQI}} = 1$) was checked explicitly so $R_{\mathrm{crit}}(\mu)$ is restricted strictly to $\mu \le 1/2$. In Thm 2.1(2), the Dicke-to-product normalization $c_d \le \sqrt{m+1}$ holds unconditionally without asymptotic Stirling error, avoiding exponential cancellation.
- **`PH`-Collapse (`T8`, `T25.1`):** All dequantizations target search (`OPI`) or additive expectation values (`Promise-DQI-Bias`), triggering zero `SampBQP` `PH` collapse.

---

## 5. External Theorems Cited

1. **König (1916):** Every bipartite graph of maximum degree $\Delta$ is $\Delta$-edge-colorable.
2. **Guruswami–Sudan (*IEEE Trans. IT* 1999):** Reed–Solomon list recovery for list size $r$ succeeds above $\sqrt{r m (n-1)}$ agreements.

---

## 6. Recommended Next Dispatches

1. **Higher-Order Algebraic / SDP Rounding in $\mathcal{G}_{\mathrm{OPI}}$ ($\mu = 1/2, R = 0.5$):** Test whether degree-4 SOS or structured GRS interpolation + belief propagation beats `Interp-Rand`'s $0.7500$ toward DQI's $0.9330$ on `OPI`.
2. **Expander-Coupled `AC^0_2` Observables on `QNC^0` / `NC^0` LDPC `DQI`:** Determine whether Karp–Luby–Madras / Lovász Local Lemma cluster expansion puts arbitrary $w$-DNF observables on `QNC^0` circuits into `PromiseBPP` or hits a `Forr_1` / `PromiseBQP` barrier.
3. **Bounded-Occurrence `Forr_1(Deg_3)` (`QNC^0` Dual):** Test whether Thm 2.2's bounded-degree ($\Delta = O(1)$) `Forr_1(Deg_3)` admits a sub-$2^{cn}$ ($c < 1$) classical algorithm via treewidth/separator decomposition on the cubic hypergraph.
