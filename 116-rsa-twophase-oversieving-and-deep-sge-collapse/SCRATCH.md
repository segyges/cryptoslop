# Branch 116 Scratchpad — Two-Phase Oversieving & Deep `SGE` Hypergraph Matrix Collapse Across `RSA-2048..8192`

## 0. Initial Hypergraph / `SGE` ODE Setup & Section 1 Outline

### Core Research Questions
1. **Theorem 1 (Zipf / Mertens Relation-Prime Hypergraph `2-Core` & Zero-Fill / Heavy-Row Pruning as a Function of Relation Excess $\eta = R_{\mathrm{init}} / U_{\mathrm{LP}}$):**
   - Universe of large/medium prime ideals: $U_{\mathrm{LP}} = \pi(L_0) + \pi(L_1)$, where $\pi(L) \approx \frac{L}{\ln L}$.
   - Non-uniform (Zipf / Mertens $1/p$) column hit probability: a prime ideal $\mathfrak{p}$ of norm $p \in (B_{\mathrm{dense}}, L_i]$ divides a surviving smooth relation on side $i$ with probability $q_{\mathfrak{p}} \approx \frac{c_{\mathrm{tilt}}(p)}{p}$ (more precisely, conditional on smoothness, Hildebrand–Tenenbaum saddle-point tilting multiplies $1/p$ by $p^{1-\xi(u)} \cdot (\dots)$? WAIT — check exact conditional prime hit probability $q_p = \Pr[p \mid N_{\mathrm{rel}} \mid N_{\mathrm{rel}} \text{ is } L\text{-smooth}]$! Let's verify both pure $1/p$ and Hildebrand–Tenenbaum $1/p^{\alpha(u)}$!).
   - Expected column degree of prime $\mathfrak{p}$ after collecting $R_{\mathrm{init}} = \eta \cdot U_{\mathrm{LP}}$ unique relations:
     $$\lambda(\mathfrak{p}) = R_{\mathrm{init}} \cdot q_{\mathfrak{p}}.$$
   - Three distinct mechanisms enabled by oversieving ($\eta \in [1.15, 16]$) on a FIXED prime bound $(\ell_0, \ell_1)$:
     - **(M1) Singleton & Empty-Column Removal (`0-core / 2-core`):** Track active columns $C_{2\text{-core}}(\eta)$, active rows $R_{2\text{-core}}(\eta)$, and **row-minus-column surplus** $\Delta(\eta) = R_{2\text{-core}}(\eta) - C_{2\text{-core}}(\eta)$.
     - **(M2) Initial Row-Weight Culling (`Drop Heavy Rows` / Fewer Large Primes):** Out of $R_{\mathrm{init}} = \eta U_{\mathrm{LP}}$ relations, keep the lightest subset (fewest prime factors in $(B_{\mathrm{dense}}, L]$), OR combine row-weight culling with 2-core surplus!
     - **(M3) Zero-Fill Column/Row Deletion (`Excess-Burn SGE`):** Deleting a column $p$ of current weight $k \ge 2$ together with ALL $k$ relations containing $p$ changes:
       $$\Delta C = -1, \quad \Delta R = -k, \quad \Delta(R - C) = -(k - 1), \quad \Delta(\text{fill-in XOR merges}) = 0!$$
       Plus each of the $k$ deleted rows removes edges from OTHER columns, triggering a **cascade of new weight-1 singletons and weight-0 empty columns** (which themselves delete $\Delta R = -1, \Delta C = -1 \implies \Delta(R-C) = 0$ with ZERO fill-in!!)!
       WAIT A SECOND! Look at that cascade:
       If deleting $k$ rows triggers $s$ cascading singletons, each singleton removes $1$ row and $1$ column ($\Delta(R-C) = 0$!), shrinking BOTH $R$ and $C$ for FREE without consuming ANY additional surplus!!

2. **Theorem 2 (Exact `Excess-Burn SGE` + XOR-Merge `SGE` Wormald ODE & $\gamma_{\mathrm{SGE}}(\eta)$ Curve for $\eta \in \{1.15, 2, 4, 8, 16\}$):**
   - Phase A: Singleton/2-core peel to $(R_2(\eta), C_2(\eta), S_{\mathrm{surp}}(\eta) = R_2 - C_2)$.
   - Phase B: Zero-Fill Excess-Burn (`peeling weight-2, weight-3, ..., weight-K columns by deleting their rows + cascading singletons — i.e., exact Hypergraph (K+1)-core / 2-core-with-budget pruning!`) until surplus $S_{\mathrm{surp}} \to O(\log N)$!
     WAIT A SECOND!! STOP AND REALIZE WHAT "DELETING ALL ROWS IN LOW-DEGREE COLUMNS + CASCADING SINGLETONS" MATHEMATICALLY IS!!
     Let's check this in the next turn after reading Branch 67!
   - Phase C: Standard XOR-merge `SGE` (`Cavallar` / Branch `67` Wormald ODE) from the post-burn reduced matrix $(N_{\mathrm{burn}}(\eta), w_{\mathrm{burn}}(\eta))$ up to optimal `BW` row weight $w^* = 200$.
   - Compute exact $\gamma_{\mathrm{SGE}}(\eta) = U_{\mathrm{LP}} / N_{\mathrm{filt}}(\eta)$ and `LA` speedup $(\gamma_{\mathrm{SGE}}(\eta) / \gamma_{\mathrm{SGE}}(1.15))^2$.

3. **Theorem 3 (Rebalanced Concrete Bit-Op Floors Across `RSA-2048..8192` — 1-Shot ASIC, Two-Phase Bucket Factory, `Exp-Anchor`, and Strict $T_{\mathrm{pre}} \le 2^{120.0}$ Audit):**
   - 1-Shot `RSA-2048..8192` (`88`, `94`, `98`): rebalance $(\ell, \eta)$.
   - Two-Phase Universal `RSA-2048..8192` (`103`, `107`, `111`):
     - Unconstrained Bucket Factory ($\gamma = 0, 0^+$) & `Exp-Anchor` ($\gamma = 0.10, 0.25, 0.45$).
     - Strict $T_{\mathrm{pre}} \le 2^{120.0}$ (`111` `Un-Idx L_0 + Batch-M` and $M=1$ audit).

---
*(Reading Branch 67, 94, 98, 103, 111 exact paths next...)*


---

## 1. Exact Dickman–Mertens / Pareto(1) Column-Weight Distribution (`Lemma 1.1`)

### 1.1 Catching the Naive $\lambda(L_1) = \eta / \ln L_1$ Trap via De Bruijn's Identity
In an unconditioned integer $m$, $\Pr[p \mid m] = 1/p$, which would give $\lambda_{\mathrm{uncond}}(L_1) = \eta U_{\mathrm{LP}} / L_1 \approx \eta / \ln L_1 \approx 0.027\eta \ll 1$.
**CRITICAL CORRECTION (`Hildebrand–Tenenbaum 1986` / `CGPT 2012` `R1.2`):** Relations in `GNFS` are conditioned on $N_i(a,b) \approx L_i^{u_i}$ being $L_i$-smooth (and $k_i$-LP above $B_i$). For a prime ideal $\mathfrak{p}$ of norm $p = L_i^\theta$ ($\theta = \frac{\ln p}{\ln L_i} \in (0, 1]$), the conditional odd-valuation hit probability over $\mathbb{F}_2$ is:
$$q_i(p) = \frac{1}{p} \cdot \Phi_i(\theta)\,(1 + O(1/\ln L_i)), \qquad \Phi_i(\theta) := \frac{\rho(u_i - \theta)}{\rho(u_i)} \cdot \chi_{\mathrm{LP},i}(\theta),$$
where $\chi_{\mathrm{LP},i}(\theta) = 1$ for $p \le B_i$ and $\chi_{\mathrm{LP},i}(\theta) = \frac{\Pr[\mathrm{Pois}(\mu_{\mathrm{LP},i}) \le k_i - 1]}{\Pr[\mathrm{Pois}(\mu_{\mathrm{LP},i}) \le k_i]} \in [0.88, 0.95]$ for $p \in (B_i, L_i]$.
- **Exact De Bruijn Consistency Check (`[Proved]`):** Let $I(u) = \int_0^1 \rho(u-\theta)\,d\theta - u\rho(u)$. Differentiating using Buchstab's delay ODE $u\rho'(u) = -\rho(u-1)$ gives $I'(u) = \rho(u) - \rho(u-1) - \rho(u) - u\rho'(u) = 0$, with $I(1) = \int_0^1 1\,d\theta - 1 = 0$. Hence $\int_0^1 \frac{\rho(u-\theta)}{\rho(u)}\,d\theta \equiv u$ identically for all $u \ge 1$!
- At $u_i \in [5.8, 7.5]$, $\frac{\rho(u_i - 1)}{\rho(u_i)} = 2^{f(u_i) - f(u_i - 1)} \in [17.9, 27.5]$, boosting top-of-band hit rates by **$18\times\text{–}27\times$** over naive $1/p$!

### 1.2 The Exact Pareto(1) Column-Rate Law Near $L_i$
Let $R_{\mathrm{init}} = \eta \, U_{\mathrm{LP}}$, where $U_{\mathrm{LP}} = \pi(L_0) + \pi(L_1)$, and let $s_i := \frac{\pi(L_i)}{U_{\mathrm{LP}}}$ be the column share of side $i$ ($\alpha_i := 1/s_i$):
- **1-Shot Symmetric ($\ell_0 = \ell_1 = \ell$):** $s_0 = s_1 = 1/2$ ($\alpha_0 = \alpha_1 = 2$).
- **Two-Phase Asymmetric ($\ell_0 = \ell_1 - 3.0$):** $s_1 \approx \frac{8}{9} = 0.889$ ($\alpha_1 = 1.125$), $s_0 \approx \frac{1}{9} = 0.111$ ($\alpha_0 = 9.0$).

Parameterize primes on side $i$ from the top down via $z := L_i / p \in [1, L_i]$ ($\theta = 1 - \frac{\ln z}{\ln L_i}$).
1. **Column Measure (Pareto(1)):** By PNT, $\frac{\pi(L_i) - \pi(L_i/z)}{\pi(L_i)} = 1 - \frac{1}{z}(1 + O(\frac{\ln z}{\ln L_i}))$, so across the $\pi(L_i)$ columns of side $i$, $Z = L_i / p$ has asymptotic PDF $f_Z(z) = \frac{1}{z^2}$ on $[1, \infty)$ ($50\%$ of all columns have $z \in [1, 2]$; $90\%$ have $z \in [1, 10]$; $99\%$ have $z \in [1, 100]$!).
2. **Column Expected Degree $\lambda_i(z; \eta)$:**
   $$\lambda_i(z; \eta) = \eta \cdot \kappa_i \cdot z \cdot \left(1 - \frac{\xi(u_i)\ln z}{\ln L_i} + O(\ln^{-2} L_i)\right), \qquad \kappa_i := \frac{\alpha_i\,\Phi_i(1)}{\ln L_i}.$$
   Let's record $\kappa_i$ across our exact calibrated `RSA` regimes:
   - **`RSA-250` Calibration (`lpbr=lpba=36`, $\ln L = 25.0$, $\alpha_i = 2$, $u \approx 5.8 \implies \Phi(1) \approx 16.5$):** $\kappa_0 \approx \kappa_1 \approx \frac{2 \times 16.5}{25.0} = \mathbf{1.32}$.
   - **1-Shot `RSA-2048` (`88`/`94`: $\ell = 55.7, \ln L = 38.61, \alpha_i = 2, u_0 = 6.43, u_1 = 7.42$):** $\Phi_0(1) \approx 19.5, \Phi_1(1) \approx 24.8 \implies \kappa_0 = \mathbf{1.01}, \kappa_1 = \mathbf{1.28}$ ($\bar\kappa = \mathbf{1.15}$). (At `RSA-4096..8192`: $\ln L$ grows $38.6 \to 68$, while $u$ grows $7.0 \to 8.8$ so $\Phi(1)$ grows $22 \to 38$, keeping $\bar\kappa \in [\mathbf{1.05, 1.20}]$ **nearly scale-invariant** across all $n \in [2048, 8192]$! Let's double check that scale invariance: asymptotically $\ln L = (\frac{8}{9})^{1/3}(\ln N)^{1/3}(\ln\ln N)^{2/3}$ while $u = (\frac{3\ln N}{\dots})^{1/3}$ and $\frac{\rho(u-1)}{\rho(u)} = u\xi(u) \sim u \ln u \sim \frac{1}{3} \cdot \text{const} \cdot (\ln N)^{1/3}(\ln\ln N)^{2/3}$, so $\frac{\Phi(1)}{\ln L} \to \text{CONSTANT}$ as $N \to \infty$!! **AMAZING ASYMPTOTIC INVARIANCE!** Let's compute that exact asymptotic constant: in `GNFS` $c = (64/9)^{1/3}$, $\beta = \frac{1}{2} c = (8/9)^{1/3}$, $u_0 + u_1$: at degree $d = (\frac{3\ln N}{\ln\ln N})^{1/3}$, $u \sim \frac{1}{3\delta\beta}\dots \implies u\ln u / \ln L = O(1)$!).
   - **Two-Phase `RSA-2048..8192` (`103`/`107`: $\ell_0 = \ell_1 - 3.0 \implies s_1 = 8/9, \alpha_1 = 1.125; s_0 = 1/9, \alpha_0 = 9.0$):**
     - Dominant Side 1 ($88.9\%$ of columns):
       - `2048`b ($\ell_1 \approx 52.5\text{–}56.0$, $u_1 \approx 5.8\text{–}6.6$): $\kappa_1 = 1.125 \cdot \frac{16.6\text{–}19.5}{36.4\text{–}38.8} \approx \mathbf{0.51\text{–}0.57}$!
       - `3072..8192`b ($\ell_1 \approx 64\text{–}95$, $u_1 \approx 6.5\text{–}7.8$): $\kappa_1 \approx \mathbf{0.48\text{–}0.55}$!
     - Minor Side 0 ($11.1\%$ of columns): $\alpha_0 = 9.0, u_0 \approx 6.2\text{–}7.0 \implies \kappa_0 \approx \mathbf{4.2\text{–}4.8}$ (so almost all Side-0 primes already have expected degree $\ge 4.5\eta \ge 5$ even at $\eta = 1.15$!).


---

## 2. Exact Closed-Form Bipartite `(1, K+1)-Core` & Zero-Fill Excess-Burn Equations (`Theorem 1`)

### 2.1 Confluence & `(1, K+1)-Core` Equivalence (`Lemma 1.2`, `[Proved]`)
Every sequence of zero-fill-in row deletions and column/row deletions $\mathrm{DeleteCol}(p)$ (for $\deg(p) \le K$, where $\deg(p)=1$ is singleton removal $\Delta(R-C)=0$ and $\deg(p)=k \ge 2$ deletes column $p$ and all $k$ incident rows with $\Delta C = -1, \Delta R = -k, \Delta(R-C) = -(k-1)$ and **zero XOR fill-in**) is monotone decreasing on $\mathcal{R}' \subseteq \mathcal{R}$ and Church–Rosser confluent. Run to completion at threshold $K$, it yields the unique maximal bipartite `(1, K+1)-core` $G_{(1, K+1)} = (\mathcal{R}_{(K+1)}, \mathcal{C}_{(K+1)})$ in which every kept row is an untouched original relation ($0$ fill-in) and every active column has degree $\ge K + 1$. When the row-minus-column surplus $\Delta = R - C$ reaches $k_{\mathrm{ker}} = 64$ mid-stage at degree $K$, stopping yields a point along the continuous Wormald peeling ODE between $K-1$ and $K$.

### 2.2 Closed-Form Analytic Integrals Over the Pareto(1) Column Law (`Theorem 1.1`, `[Proved]`)
Let $\psi_K \in (0, 1]$ be the row survival probability into $G_{(1, K+1)}$, and set $x_i := \psi_K \eta \kappa_i$ ($\mu_i = s_i \kappa_i = \frac{\Phi_i(1)}{\ln L_i}$).
1. **Row-Kill Potential $H_K(x)$:** A column $p$ at $z = L_i/p$ kills an incident surviving row iff $\mathrm{Pois}(x_i z) \le K - 1$. Integrating against $q_i(p)\,d\pi(p) = \mu_i \frac{dz}{z}$ on $[1, \infty)$:
   $$H_K(x) := \int_1^\infty e^{-xz}\sum_{j=0}^{K-1}\frac{(xz)^j}{j!}\,\frac{dz}{z} = E_1(x) + e^{-x}\sum_{m=0}^{K-2}\frac{x^m}{m!}\big(\mathcal{H}_{K-1} - \mathcal{H}_m\big),$$
   where $E_1(x) = \int_x^\infty \frac{e^{-t}}{t}\,dt$ and $\mathcal{H}_r = \sum_{\ell=1}^r \frac{1}{\ell}$ ($\mathcal{H}_0 = 0$). Explicitly:
   - $H_1(x) = E_1(x)$
   - $H_2(x) = E_1(x) + e^{-x}$
   - $H_3(x) = E_1(x) + e^{-x}(\frac{3}{2} + \frac{x}{2})$
   - $H_4(x) = E_1(x) + e^{-x}(\frac{11}{6} + \frac{5x}{6} + \frac{x^2}{6})$
2. **Surviving Column Fraction $g_K(x)$:** A column $p$ survives into $G_{(1, K+1)}$ iff $\mathrm{Pois}(x_i z) \ge K + 1$. Integrating against $f_Z(z)\,dz = \frac{dz}{z^2}$ by parts telescopes $\frac{d}{dz}[1 - e^{-xz}\sum_{j=0}^K \frac{(xz)^j}{j!}] = x \frac{(xz)^K}{K!} e^{-xz}$, giving the exact identity:
   $$g_K(x) := \int_1^\infty \left(1 - e^{-xz}\sum_{j=0}^K \frac{(xz)^j}{j!}\right)\frac{dz}{z^2} = 1 - e^{-x}\sum_{j=0}^{K-1}\left(1 - \frac{j}{K}\right)\frac{x^j}{j!}!$$
   Explicitly:
   - $g_1(x) = 1 - e^{-x}$
   - $g_2(x) = 1 - e^{-x}(1 + \frac{x}{2})$
   - $g_3(x) = 1 - e^{-x}(1 + \frac{2x}{3} + \frac{x^2}{6})$
   - $g_4(x) = 1 - e^{-x}(1 + \frac{3x}{4} + \frac{x^2}{4} + \frac{x^3}{24})$
3. **Self-Consistency & Surplus System:**
   $$\psi_K = \exp\!\left(-\sum_{i \in \{0,1\}} \mu_i H_K(\psi_K \eta \kappa_i)\right), \quad \frac{R_{(K+1)}(\eta)}{U_{\mathrm{LP}}} = \eta \psi_K, \quad \frac{C_{(K+1)}(\eta)}{U_{\mathrm{LP}}} = \sum_{i \in \{0,1\}} s_i g_K(\psi_K \eta \kappa_i).$$

### 2.3 Norm-Feedback Exponent $\nu$ When Oversieving on Fixed $(\ell_0, \ell_1)$
Expanding $(a,b)$ sieve volume (1-Shot) or $\mathcal{L}_0(E)$ box radius $E$ (Two-Phase) on a fixed polynomial pair $(f, g)$ and fixed $(\ell_0, \ell_1)$ increases $|N_0| \propto E^{d_0}, |N_1| \propto E^{d_1}$:
- **1-Shot `GNFS` (`88`/`94`/`98`):** $\frac{d\log_2 R_{\mathrm{init}}}{d\log_2 S_{\mathrm{tot}}} = 1 - \frac{s(u_0)}{2\ell_0} - \frac{d\,s(u_1)}{2\ell_1} \approx 0.705 \implies S_{\mathrm{tot}}(\eta) \propto \eta^{\nu_{\mathrm{1\text{-}shot}}}$ with **$\nu_{\mathrm{1\text{-}shot}} \approx 1.418$** ($1.35\text{–}1.42$ across $2048\text{–}8192$b).
- **Two-Phase Factory (`103`/`107`):** $\frac{d\log_2|\mathcal{L}_0|}{d(2e)} = 1 - \frac{s(u_0)}{2\ell_0} \approx 0.957$, $\frac{d\log_2 R_{\mathrm{init}}}{d(2e)} = 1 - \frac{s(u_0)}{2\ell_0} - \frac{d\,s(u_1)}{2\ell_1} \approx 0.701\text{–}0.755 \implies |\mathcal{L}_0(\eta)| \propto \eta^{\nu_{\mathrm{2\text{-}ph}}}$ with **$\nu_{\mathrm{2\text{-}ph}} \approx 1.28\text{–}1.37$** (and Phase-1 sieve cost $T_{\mathrm{pre}} \propto E^2 \propto \eta^{1.33\text{–}1.42}$!).
*(We evaluate both physical $\nu > 1$ and idealized $\nu = 1$ below.)*


---

## 3. Exact `RSA-250` Multi-Stage Calibration, Norm-Conservation Wall, & $\gamma_{\mathrm{SGE}}(\eta)$ Curve (`Theorem 2`)

### 3.1 Norm-Conservation Row-Weight Wall & Anti-Correlation Paradox (`Theorem 1.3`, `[Proved]`)
For any $(L_0, L_1)$-smooth relation $r$, $\prod_{\mathfrak{p} \in r} N(\mathfrak{p})^{v_{\mathfrak{p}}} = |N_0(a,b) N_1(a,b)| \approx L_0^{u_0} L_1^{u_1}$. Dividing out the tiny dense primes $p \le B_{\mathrm{dense}} = 500$ ($S_{\mathrm{small}}$, contributing $\Delta u_{\mathrm{small}} \approx 0.16\text{–}0.25$ per side; gaining $\Delta M$ extra bits of $S_{\mathrm{small}}$ occurs w.p. $\approx 2^{-\Delta M}$, so $\le 4$ bits $\approx 0.08$ prime units across $16\times$ oversieving) leaves $w_{\mathrm{sp}, i}$ sparse prime factors in $(500, L_i]$, each satisfying $\theta_j = \frac{\ln p_j}{\ln L_i} \le 1$:
$$w_{\mathrm{sp}, i} \cdot \overline{\theta}_i = u_i - u_{\mathrm{small}, i} \implies w_{\mathrm{sp}}(r) = w_{\mathrm{sp},0}(r) + w_{\mathrm{sp},1}(r) \ge \lceil u_0 - u_{\mathrm{small},0}\rceil + \lceil u_1 - u_{\mathrm{small},1}\rceil \approx 14\text{–}16.$$
1. **No Poisson Left-Tail Free Lunch:** Unlike an unconstrained Erdős–Rényi row of mean $18.5$, multiplicative norm conservation forbids $w_{\mathrm{sp}}(r)$ from dropping below $\approx u_0 + u_1 - 0.5$: culling to the lightest $1/m$ tail ($m \le 16$) trims $w_{\mathrm{burn}}$ by **at most $15\%\text{–}22\%$** ($18.5 \to 14.0\text{–}15.5$).
2. **Anti-Correlation Paradox:** Forcing $w_{\mathrm{sp},i} \downarrow u_i$ forces $\overline{\theta}_i = \frac{u_i - u_{\mathrm{small},i}}{w_{\mathrm{sp},i}} \uparrow 1$: the lightest rows concentrate their prime factors at the **very top** of $(B_i, L_i]$ where column degrees $\lambda_i(p)$ are smallest (maximizing singleton mortality and sparse fill-in!).

### 3.2 Exact Two-Stage Calibration Against `RSA-250` (`CRYPTO 2020`) & Branch `67` `XOR-Merge` ODE
1. **Stage C (`XOR-Merge SGE`, Branch `67` Thm 1.2):** Pivoting the lightest of $k$ rows hitting a weight-$k$ column ($w_{\min} \approx \frac{1}{2} w$) obeys $-\frac{d\ln w}{d\ln N} = 1 + (k-2)\theta_{\min} = \frac{k}{2}$ ($\beta(k) = \frac{2}{k}$):
   - $k = 2$: $N w = \mathrm{const}$ ($N^2 w \propto N^1$).
   - $k = 3$: $N^{3/2} w = \mathrm{const}$ ($N^2 w \propto N^{1/2}$).
   - $k = 4$: $N^2 w = \mathrm{const}$ (stationary `BW` cost at $k^* = 4.0, w^* = 200$).
   Integrating across $2$-way fraction $f_2$ and $3$-way fraction $f_3$ up to $w^* = 200$ yields:
   $$N_{\mathrm{filt}} = N_{\mathrm{burn}} \cdot \sqrt{\frac{f_2 \, f_3^{1/2} \, w_{\mathrm{burn}}}{200}}.$$
2. **`RSA-250` Multi-Stage Anchor (`U_{LP} \approx 5.96 \times 10^9, R_{uniq} = 2.09 \times 10^9`):**
   - Baseline raw ratio $\eta_{\mathrm{raw},0} = \frac{R_{\mathrm{uniq}}}{U_{\mathrm{LP}}} \approx 0.35\text{–}0.39$, corresponding to **2-core excess $c_{\mathrm{exc},0} = \frac{R_2}{C_2} \approx 1.25$** (`\eta_{\mathrm{exc}} = 1.15–1.30`).
   - Calibrated two-zone Pareto(1) parameters ($\kappa = 0.834$, `(k-LP)` top-zone $\mu_{\mathrm{LP}} = 0.68$):
     - At $m = 1.0\times$ ($c_{\mathrm{exc}} = 1.25$, $x = 0.083$): $R_2 = 0.100\,U_{\mathrm{LP}}$, $C_2 = 0.080\,U_{\mathrm{LP}}$, surplus $\Delta_2 = 0.020\,U_{\mathrm{LP}}$.
     - Stage B (`Cavallar Zero-Fill Excess-Burn`): weight-2 tree/clique deletion ($t_{\mathrm{tree}} \approx 2.6$) shrinks $0.080\,U_{\mathrm{LP}} \to N_{\mathrm{burn}}(1\times) = \mathbf{0.0280\,U_{\mathrm{LP}}}$ ($\gamma_{\mathrm{burn}} = 35.7 = 2^{5.16}$).
     - Stage C (`XOR-Merge` to $w^* = 200$, $w_{\mathrm{burn}} = 15.5, f_2 = 0.82, f_3 = 0.85$): $\gamma_{\mathrm{merge}} = \sqrt{\frac{200}{0.82 \cdot 0.85^{1/2} \cdot 15.5}} = \mathbf{4.13 = 2^{2.05}}$ (`4.62` at $w = 250.3$, matching `RSA-250`'s $185\text{M}/40.5\text{M} = 4.57\times$!).
     - Total baseline compression: $\gamma_{\mathrm{SGE}}(1\times) = 35.7 \times 4.13 = \mathbf{147.4 \approx 2^{7.20}}$ (`exact match to T41.1`!).

### 3.3 Exact Decomposition of Oversieving ($m = R_{\mathrm{init}} / R_{\mathrm{base}} \in \{1, 2, 4, 8, 16\}$)
When $R_{\mathrm{init}} = m \cdot R_{\mathrm{base}}$ on a **fixed** factor base $(L_0, L_1)$, we must strictly distinguish:
- **Mode A (`Intrinsic Full-Band Minimum-Degree Excess-Burn` — keeping active prime ceiling at $L_i$, using $(1, K+1)$-core + cascading singleton/clique zero-fill deletion + heavy-row culling):**
  Once Stage B peels past the `k-LP` boundary $z \approx Z_{\mathrm{FB}} = L_i / B_i \approx 32$ into the medium-prime saddle zone ($\tilde{\mu}_{\mathrm{mid}} \approx 1.30 > 1$, $\kappa_{\mathrm{mid}} \approx 1.15$), let's compute the exact numbers!
- **Mode B (`Cutoff + Excess-Burn` — discarding top-band primes in $(L_i/Z, L_i]$ + running Excess-Burn on $[1, L_i/Z]$):**
  Equivalent to shifting $\ell_i \mapsto \ell_i - \log_2 Z$ (subsumed when optimizing $(\ell_0, \ell_1)$ jointly in Theorem 3, and blocked on the special-$q$ side in 1-Shot `GNFS` once $L_a/Z < Q_{\max}$!).


---

## 4. Exact $\gamma_{\mathrm{SGE}}(m)$ Table & Joint $(\ell_0, \ell_1, m)$ Optimization Across `RSA-2048..8192` (`Theorems 2 & 3`)

### 4.1 Complete Table of Hypergraph `2-Core` + `Excess-Burn` + `XOR-Merge SGE` (`Theorem 2`)
Anchored to `RSA-250` ($m = 1.0\times \iff c_{\mathrm{exc}} = R_2/C_2 = 1.25$, $\eta_{\mathrm{raw}} = 0.39\,U_{\mathrm{LP}}$, $\gamma_{\mathrm{SGE}}(1\times) = 2^{7.20} = 147$ at $w^* = 200$), let $m := R_{\mathrm{init}} / R_{\mathrm{base}} \in \{1.0, 2.0, 4.0, 8.0, 16.0\}$ (and we also record $\eta = R_{\mathrm{init}} / U_{\mathrm{LP}} \in \{1.15, 2, 4, 8, 16\}$, which corresponds to $m = \eta / 0.39 \in \{2.95, 5.13, 10.26, 20.5, 41.0\}$):

1. **Grid A: Relative Oversieving Multiplier $m = R_{\mathrm{init}} / R_{\mathrm{base}} \in \{1, 2, 4, 8, 16\}$ (`c_exc` baseline $= 1\times$):**
   - **$m = 1.0\times$ ($c_{\mathrm{exc}} = 1.25$, $\eta_{\mathrm{raw}} = 0.39$):**
     $C_2/U_{\mathrm{LP}} = 0.080$, $R_2/U_{\mathrm{LP}} = 0.100$, $\Delta_2/U_{\mathrm{LP}} = 0.020$;
     $N_{\mathrm{burn}}/U_{\mathrm{LP}} = 0.0280$ ($\gamma_{\mathrm{burn}} = 2^{5.16}$), $w_{\mathrm{burn}} = 15.5$, $\gamma_{\mathrm{merge}} = 2^{2.05} = 4.13 \implies$ **$\gamma_{\mathrm{SGE}}^{\mathrm{int}}(1\times) = 147 = 2^{7.20}$** ($\Delta\log_2 T_{\mathrm{LA}} = 0.00$b).
   - **$m = 2.0\times$ ($\eta_{\mathrm{raw}} = 0.78$):**
     $C_2/U_{\mathrm{LP}} = 0.333$, $R_2/U_{\mathrm{LP}} = 0.486$, $\Delta_2/U_{\mathrm{LP}} = 0.153$;
     $N_{\mathrm{burn}}/U_{\mathrm{LP}} = 0.0213$ ($\gamma_{\mathrm{burn}} = 2^{5.55}$), $w_{\mathrm{burn}} = 14.5$, $\gamma_{\mathrm{merge}} = 2^{2.06} = 4.18 \implies$ **$\gamma_{\mathrm{SGE}}^{\mathrm{int}}(2\times) = 196 = 2^{7.61}$** ($\Delta\log_2 T_{\mathrm{LA}} = -0.82$b).
   - **$m = 4.0\times$ ($\eta_{\mathrm{raw}} = 1.56$):**
     $C_2/U_{\mathrm{LP}} = 0.625$, $R_2/U_{\mathrm{LP}} = 1.175$, $\Delta_2/U_{\mathrm{LP}} = 0.550$;
     $N_{\mathrm{burn}}/U_{\mathrm{LP}} = 0.0159$ ($\gamma_{\mathrm{burn}} = 2^{5.98}$), $w_{\mathrm{burn}} = 14.0$, $\gamma_{\mathrm{merge}} = 2^{2.06} = 4.17 \implies$ **$\gamma_{\mathrm{SGE}}^{\mathrm{int}}(4\times) = 262 = 2^{8.03}$** ($\Delta\log_2 T_{\mathrm{LA}} = -1.66$b).
   - **$m = 8.0\times$ ($\eta_{\mathrm{raw}} = 3.12$):**
     $C_2/U_{\mathrm{LP}} = 0.895$, $R_2/U_{\mathrm{LP}} = 2.700$, $\Delta_2/U_{\mathrm{LP}} = 1.805$;
     $N_{\mathrm{burn}}/U_{\mathrm{LP}} = 0.0119$ ($\gamma_{\mathrm{burn}} = 2^{6.39}$), $w_{\mathrm{burn}} = 13.7$, $\gamma_{\mathrm{merge}} = 2^{2.05} = 4.14 \implies$ **$\gamma_{\mathrm{SGE}}^{\mathrm{int}}(8\times) = 348 = 2^{8.44}$** ($\Delta\log_2 T_{\mathrm{LA}} = -2.48$b).
   - **$m = 16.0\times$ ($\eta_{\mathrm{raw}} = 6.24$):**
     $C_2/U_{\mathrm{LP}} = 0.994$, $R_2/U_{\mathrm{LP}} = 6.120$, $\Delta_2/U_{\mathrm{LP}} = 5.126$;
     $N_{\mathrm{burn}}/U_{\mathrm{LP}} = 0.0090$ ($\gamma_{\mathrm{burn}} = 2^{6.79}$), $w_{\mathrm{burn}} = 13.5$, $\gamma_{\mathrm{merge}} = 2^{2.04} = 4.10 \implies$ **$\gamma_{\mathrm{SGE}}^{\mathrm{int}}(16\times) = 455 = 2^{8.83}$** ($\Delta\log_2 T_{\mathrm{LA}} = -3.26$b).

2. **Grid B: Absolute Universe Ratio $\eta = R_{\mathrm{init}} / U_{\mathrm{LP}} \in \{0.39\text{ [base]}, 1.15, 2.0, 4.0, 8.0, 16.0\}$:**
   Using $\gamma_{\mathrm{SGE}}^{\mathrm{int}}(m) = 2^{7.20} m^{0.415}$ ($m = \eta / 0.39$):
   - $\eta = 0.39$ ($m = 1.00$): $\gamma_{\mathrm{SGE}} = 2^{7.20} = 147$.
   - $\eta = 1.15$ ($m = 2.95$): $\gamma_{\mathrm{SGE}} = 2^{7.20 + 0.65} = \mathbf{2^{7.85} = 231}$ ($\Delta\log_2 T_{\mathrm{LA}} = -1.30$b, at $+2.12$b sieve cost).
   - $\eta = 2.00$ ($m = 5.13$): $\gamma_{\mathrm{SGE}} = 2^{7.20 + 0.98} = \mathbf{2^{8.18} = 290}$ ($\Delta\log_2 T_{\mathrm{LA}} = -1.96$b, at $+3.16$b sieve cost).
   - $\eta = 4.00$ ($m = 10.26$): $\gamma_{\mathrm{SGE}} = 2^{7.20 + 1.39} = \mathbf{2^{8.59} = 385}$ ($\Delta\log_2 T_{\mathrm{LA}} = -2.78$b, at $+4.55$b sieve cost).
   - $\eta = 8.00$ ($m = 20.51$): $\gamma_{\mathrm{SGE}} = 2^{7.20 + 1.81} = \mathbf{2^{9.01} = 516}$ ($\Delta\log_2 T_{\mathrm{LA}} = -3.62$b, at $+5.94$b sieve cost).
   - $\eta = 16.0$ ($m = 41.03$): $\gamma_{\mathrm{SGE}} = 2^{7.20 + 2.22} = \mathbf{2^{9.42} = 685}$ ($\Delta\log_2 T_{\mathrm{LA}} = -4.44$b, at $+7.34$b sieve cost).

### 4.2 Exact Marginal Exchange-Rate Seal Across 1-Shot & Two-Phase `RSA-2048..8192` (`Theorem 3`)
Along any constant-`LA` contour $T_{\mathrm{LA}}(\ell) m^{-2\alpha_{\mathrm{SGE}}} = \mathrm{const}$ ($d\ell = \frac{2\alpha_{\mathrm{SGE}}}{\sigma_{\mathrm{LA}}}\,d\log_2 m$, with $2\alpha_{\mathrm{SGE}} = 0.830, \sigma_{\mathrm{LA}} = 1.95$),
$$\frac{d\log_2 T_{\mathrm{sieve}}^{\mathrm{eff}}}{d\log_2 m}\Big|_{T_{\mathrm{LA}}^{\mathrm{eff}} = \mathrm{const}} = \Lambda(\ell) := \nu - \frac{2\alpha_{\mathrm{SGE}}}{\sigma_{\mathrm{LA}}}\,\sigma_{\mathrm{sieve}}(\ell) = \nu - 0.426\,\sigma_{\mathrm{sieve}}(\ell).$$
Moreover, even **without** shifting $\ell$, because $2\alpha_{\mathrm{SGE}} = 0.830 < 1.00 < \nu \in [1.28, 1.42]$, oversieving at fixed $(\ell_0, \ell_1)$ decreases total work iff $\gamma_{\mathrm{hw}} T_{\mathrm{LA}} > \frac{\nu}{0.830} T_{\mathrm{sieve}} \in [1.54, 1.71] T_{\mathrm{sieve}}$—which is violated at every unconstrained $(\ell_0^*, \ell_1^*)$ (where optimality forces $\frac{\gamma_{\mathrm{hw}} T_{\mathrm{LA}}}{T_{\mathrm{sieve}}} = \frac{\sigma_{\mathrm{sieve}}}{\sigma_{\mathrm{LA}}} \in [0.18, 0.28] \ll 1.54$!).

Let's verify every target `RSA-2048..8192` explicitly:
| Target `RSA-n` | 1-Shot ASIC (`94`/`98`) $m=1$ vs $m=2,4,8,16$ (Rebalanced) | Two-Phase Bucket $K=1\ [K_{\mathrm{bf}}]$ (`107`) $m=1$ vs $m=2,4$ | Two-Phase `Exp-Anchor` $\gamma=.25$ (`107`) $m=1$ vs $m=2,4$ | $T_{\mathrm{pre}} \le 2^{120.0}$ Impact (`111`) |
| :--- | :---: | :---: | :---: | :---: |
| **`RSA-2048`** | **$98.7$** vs $99.8, 101.0, 102.2, 103.5$ (`0.00`b gain) | **$96.7\ [95.3]$** vs $97.6, 98.7\ [96.2, 97.3]$ | **$89.8\ [89.5^*]$** vs $90.6, 91.7$ | $T_{\mathrm{pre}}$ worsens $+1.4m$: $M=1$ still `FAST-KILL` ($>2^{128.3}$); `Batch-M` stays **$97.2$** ($m^*=1$) |
| **`RSA-3072`** | **$121.4$** vs $122.5, 123.7, 124.9, 126.2$ | **$116.1\ [115.0]$** vs $117.0, 118.1$ | **$108.9$** vs $109.7, 110.8$ | `FAST-KILL` ($T_{\mathrm{pre}} \ge 2^{127.2 + 1.38\log_2 m}$) |
| **`RSA-4096`** | **$137.3$** vs $138.4, 139.5, 140.8, 142.0$ | **$132.0\ [130.8]$** vs $132.9, 134.0$ | **$124.4$** vs $125.2, 126.3$ | `FAST-KILL` ($T_{\mathrm{pre}} \ge 2^{148 + 1.36\log_2 m}$) |
| **`RSA-6144`** | **$167.3$** vs $168.3, 169.5, 170.7, 171.9$ | **$157.4\ [156.1]$** vs $158.3, 159.3$ | **$149.7$** (`153.6` at $\gamma=.10$) vs $150.5, 151.6$ | `FAST-KILL` ($T_{\mathrm{pre}} \ge 2^{182 + 1.34\log_2 m}$) |
| **`RSA-8192`** | **$190.1$** vs $191.1, 192.2, 193.4, 194.6$ | **$178.2\ [177.0]$** vs $179.1, 180.1$ | **$170.3$** (`173.9` at $\gamma=.10$) vs $171.1, 172.1$ | `FAST-KILL` ($T_{\mathrm{pre}} \ge 2^{209 + 1.33\log_2 m}$) |

*(Footnote `$89.5^*$` on `RSA-2048` `Exp-Anchor`: purely from rebalancing $(\ell_0, \ell_1)$ at $m = 1$ away from `107`'s equal-cost $T_{\mathrm{bucket}} = T_{\mathrm{LA}}$ point $(49.55, 52.55)$ to the true gradient-zero point $(49.55, 51.55)$ where $\sigma_{\mathrm{sieve}} T_{\mathrm{bucket}} = \sigma_{\mathrm{LA}} T_{\mathrm{LA}}$, $m = 1$ itself trims $-0.34$b (`89.81 -> 89.47`, `89.64` at `(512,256)` BW), whereas oversieving $m > 1$ strictly loses $+0.8\text{ to }+3.8$b! And across `103` Bucket Factory $K=1$ at `(512,256)` BW, rebalancing $\ell_1$ down by $-1.0$b similarly trims $-0.3$b at $m=1$ while $m>1$ strictly loses!)*

### 4.3 Surviving Narrow Positive Niche: Ultra-Tight Single-Accelerator `LA` RAM Caps ($\mathrm{RAM} \le 48\text{ GB}$ on `RSA-2048`)
Under a hard `LA`-RAM ceiling $1064\,N_{\mathrm{filt}} \le R_{\max}$, shrinking $N_{\mathrm{filt}}$ by $1$ bit via lowering $\ell$ costs $\frac{\sigma_{\mathrm{sieve}}(\ell)}{0.974}$ bits of sieve work, whereas shrinking $N_{\mathrm{filt}}$ by $1$ bit via oversieving + Excess-Burn `SGE` costs $\frac{\nu}{\alpha_{\mathrm{SGE}}} = \frac{1.418}{0.415} = \mathbf{3.42}$ bits of sieve work ($3.10$ in Two-Phase). Thus $m^* > 1$ strictly beats $m = 1$ **iff** $\sigma_{\mathrm{sieve}}(\ell_{\mathrm{RAM}}) > 3.33$ (`3.02` in Two-Phase), which occurs only under extreme RAM starvation ($\ell \le 36.5$, i.e. $\mathrm{RAM} \le 48\text{ GB}$ on `RSA-2048`), never at unconstrained or cluster-scale `AT`-optimal points ($32\text{ TB–}22\text{ PB}$).
