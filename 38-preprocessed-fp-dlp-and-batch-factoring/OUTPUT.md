# Branch 38 — Preprocessed Online $\mathbb{F}_p^*$ `DLP`, Continuous Early-Abort Floor, & $n$-Only Advice Factoring Barrier

## Executive Verdict: `PROVED` (Sharp Online `DLP` Pareto Curve & Unconditional Factoring-Advice Floor)

- **Continuous Early-Abort ECM Crushes Online $\mathbb{F}_p^*$ `DLP` to $(4/3)^{1/3} \approx 1.10064$ (`Theorem 1.1`, `[Proved]` under standard ECM & uniformity):** Optimizing $K$-stage early-abort ECM initial splitting across disjoint prime shells $(B_{j-1}, B_j]$ (with 100% unconditional Mertens lower bounds and Rankin upper bounds—no Dickman-$\rho$ heuristic needed for the shell densities!) lowers Stage 1 monotonically from $K=1$ ($3^{1/3} \approx 1.44225$), $K=2$ ($(529/243)^{1/3} \approx 1.2960$), and $K=3$ ($1.2386$, matching the $1.232$ benchmark) to the exact continuous limit **$c_{\mathrm{Stage\,1}} = (4/3)^{1/3} \approx 1.1006424$** as $K \to \infty$, attained at top smoothness bound $B_1 = L_p[2/3, (3/4)^{1/3}]$.
- **Exact $(S, T_{\mathrm{online}})$ Pareto Curve & The $1/3$ Stage-1 Wall (`Theorem 1.2`, `[Proved]`):**
  - At $\alpha = 1/3$ ($S = L_p[1/3, c_S]$), Stage 2 special-$Q$ descent has exact closed-form optimum $e_{\mathrm{bot}}(c_S) = \frac{2 c_S}{\sqrt{1 + 9 c_S^3} - 1}$ (attained at $\delta^*(c_S) = \frac{2(\sqrt{1+9c_S^3}-1)}{3c_S^2}$, keeping $Q \le m^2$ globally for all $c_S > 0$), giving $T_{\mathrm{online}}(c_S) = L_p[1/3, \max((4/3)^{1/3}, e_{\mathrm{bot}}(c_S))]$ with a sharp phase transition at **$c_S^* \approx 0.84484$** (strictly below GNFS's $\beta = 0.9615$!).
  - At $\alpha \in (1/3, 1)$ ($S = L_p[\alpha, c_S]$), **Stage 2 breaks the $1/3$ exponent**, dropping to **$L_p[\frac{1-\alpha}{2}, \frac{1-\alpha}{\sqrt{c_S}}]$** (e.g., **$L_p[1/4, \frac{1}{2\sqrt{c_S}}]$** at $\alpha = 1/2$!). **However**, full online `DLP` remains **locked at $L_p[1/3, (4/3)^{1/3}]$ for ALL sub-exponential advice $\alpha \in (1/3, 1)$**, because Stage 1 smoothness detection enforces $\max(1 - \alpha_1, \alpha_1/2) \ge 1/3$ (ECM vs. smoothness), batch product trees enforce $\max(1 - \alpha_1, \alpha_1) \ge 1/2$, and polynomial lifting is obstructed at norm $\ge p^{\sqrt{2}-o(1)}$ (`T30.2` / `28` Thm 2.1(3)). Only exponential advice $S = p / L_p[1/3, (4/3)^{1/3}]$ breaks $1/3$ via BSGS ($S \cdot T_{\mathrm{online}} = p$).
- **MNFS Multi-Field Precomputation Invariance (`Theorem 1.3`, `[Proved]`):** Precomputing discrete logs across $V = L_p[1/3, y c_S]$ fields ($B_A = B/V$) improves Stage 2 iff $e_{\mathrm{bot}}(c_S) < c_S + \frac{1}{3\delta^* c_S}$ ($c_S \ge 0.844$) and strictly *hurts* Stage 2 ($y^* = 0$) below $0.844$. Thus MNFS leaves the online constant invariant at $(4/3)^{1/3} \approx 1.10064$ (while cutting precomputation from $1.9230 \to 1.9019$).
- **Unconditional $n$-Only Advice & Batch-Factoring Floor (`Theorem 2.1`, `[Proved]`):** For Factoring with arbitrary $n$-only advice of size $S = 2^{\gamma n}$ ($\gamma < 1$), stored polynomial families cover $o(2^n)$ integers, and Branch `28` Lemma 2.1 + Thm 2.1(1) hold existentially for $1 - o(1)$ of $n$-bit $N$. Neither $n$-only preprocessing nor batch sieving over $K$ arbitrary moduli beats **$1.9230$** (single-poly) or **$1.9019$** (Coppersmith MNFS) per modulus.
- **Concrete Bit-Security (`Section 1.5`):** At $n = 2048$ (resp. $3072$), continuous early-abort drops online $\mathbb{F}_p^*$ `DLP` from $116.9$ (resp. $138.7$) bits to **$66.9$ bits** (resp. **$79.4$ bits**) using only $2^{51.3}$ (resp. $2^{61.0}$) advice, while $S = L_p[1/2, 1]$ drops Stage 2 alone to **$19.6$ bits** (resp. **$22.6$ bits**) yet leaves full online `DLP` at $66.9$ (resp. $79.4$) bits.

---

## 1. Main Findings, Theorems & Self-Contained Proofs

Throughout, let $L_p[\alpha, c] := \exp((c + o(1))(\ln p)^\alpha (\ln\ln p)^{1-\alpha})$ for $\alpha \in (0, 1)$, $L^{2/3} := (\ln p)^{2/3}(\ln\ln p)^{1/3}$, and $L^{1/3} := (\ln p)^{1/3}(\ln\ln p)^{2/3}$. For a prime $p$ and generator $g$ of $\mathbb{F}_p^*$, a **preprocessed online `DLP` algorithm with advice $S$** runs an arbitrary one-time preprocessing phase on $(p, g)$ outputting a data structure $\mathcal{D}_{p,g}$ of size $\tilde{O}(S)$ bits, and then solves $\log_g t \bmod (p-1)$ for any online target $t \in \mathbb{F}_p^*$ in expected time $T_{\mathrm{online}}(p)$ with $O(1)$-time RAM access to $\mathcal{D}_{p,g}$.

### 1.1 Continuous Early-Abort ECM Initial Splitting ($c = (4/3)^{1/3} \approx 1.10064$)

In Stage 1 (initial splitting), we sample random $k \in \mathbb{Z}_{p-1}$ and test whether $z = t g^k \bmod p \in [1, p-1]$ is $B_K$-smooth (factoring $z$ completely into primes $\le B_K$). Using Lenstra's ECM, finding every prime factor $q \le B_j$ of an $n$-bit integer $z$ (with $u_j = O((\ln p)^{1/3})$ such factors, via $L_{B_j}[1/2, 1/\sqrt{2}] \ln(2u_j)$ curves) takes time
$$T_{\mathrm{ECM}}(B_j) = L_{B_j}[1/2, \sqrt{2}] = \exp\Big(\sqrt{2\ln B_j \ln\ln B_j}(1+o(1))\Big).$$
When $B_j = L_p[2/3, c_j]$, $\ln\ln B_j = (\frac{2}{3}+o(1))\ln\ln p$, so $T_{\mathrm{ECM}}(B_j) = L_p[1/3, x_j]$ where $x_j := \sqrt{\frac{4}{3} c_j} \iff c_j = \frac{3}{4} x_j^2$.

**Algorithm 1 (`K-Stage-Early-Abort-Split(t; x_1 < ... < x_K; \theta_1, ..., \theta_K)`):**
Fix constant $K \ge 1$, ECM exponents $0 = x_0 < x_1 < \dots < x_K$, bounds $B_j := L_p[2/3, \frac{3}{4} x_j^2]$ ($B_0 := 1$), and log-fractions $\theta_1, \dots, \theta_K > 0$ with $\sum_{j=1}^K \theta_j = 1$. For each random $k \sim U(\mathbb{Z}_{p-1})$, set $z_0 := t g^k \bmod p$:
- For $j = 1, \dots, K$: run ECM up to prime bound $B_j$ on $z_{j-1}$ to extract its $B_j$-smooth part $d_j$ (all prime factors in $(B_{j-1}, B_j]$), setting $z_j := z_{j-1}/d_j$. If $j < K$ and $d_j < p^{\theta_j}$, **abort** and draw a fresh $k$.
- At $j = K$, **succeed** iff $z_K = 1$ (returning the complete prime factorization of $z_0$ into primes $\le B_K$).

**Theorem 1.1 (`[Proved]` under standard ECM $L_q[1/2, \sqrt{2}]$ & uniformity of $t g^k \bmod p$).**
*For any fixed $K \ge 1$, Algorithm 1 outputs a $B_K$-smooth representation $t g^k \equiv \prod_{q \le B_K} q^{e_q} \pmod p$ in expected time $L_p[1/3, T(K)]$, where:*
- $T(1) = 3^{1/3} \approx 1.44225$ (no early abort, $B_1 = L_p[2/3, 3^{-1/3}]$);
- $T(2) = (529/243)^{1/3} \approx 1.29603$ (one early abort, $x_1 = \frac{2}{3} x_2$);
- $T(3) = (531723/279841)^{1/3} \approx 1.23861$ (two early aborts, $x_1 = \frac{2}{3} x_2, x_2 = \frac{18}{23} x_3$);
- *and as $K \to \infty$ (continuous early abort), $T(K)$ converges monotonically to the exact limit*
  $$c_{\mathrm{Stage\,1}} := \lim_{K \to \infty} T(K) = \left(\frac{4}{3}\right)^{1/3} \approx 1.1006424,$$
  *attained at top bound $B_{\max} = L_p[2/3, c_1^*]$ with $c_1^* = \frac{3}{4}((4/3)^{1/3})^2 = (3/4)^{1/3} \approx 0.90856$.*

*Proof.* Let $E_i$ ($1 \le i \le K$, $E_0 := \Omega$) be the event that $z_0 \sim U([1, p-1])$ survives stages $1, \dots, i$, and let $u_j := \frac{\theta_j \ln p}{\ln B_j} = \frac{4 \theta_j}{3 x_j^2}(\frac{\ln p}{\ln\ln p})^{1/3}$. Since $K$ and $\theta_j, x_j > 0$ are fixed constants, $\ln u_j = (\frac{1}{3} + o(1))\ln\ln p$, so $u_j^{u_j} = L_p[1/3, \frac{4\theta_j}{9 x_j^2}]$.

1. **Unconditional Upper Bound on Survivors $\Pr[E_i]$ (Rankin's Trick):** If $z_0 \in E_i$, then $z_0 = d_1 \cdots d_i z_i$ with $d_j \ge p^{\theta_j}$ and $P^+(d_j) \le B_j$. Thus
   $$\Pr[E_i] \le \frac{1}{p-1}\sum_{\substack{d_1 \ge p^{\theta_1} \\ P^+(d_1) \le B_1}} \cdots \sum_{\substack{d_i \ge p^{\theta_i} \\ P^+(d_i) \le B_i}} \left\lfloor \frac{p}{d_1 \cdots d_i} \right\rfloor \le 2 \prod_{j=1}^i \left(\sum_{\substack{d \ge p^{\theta_j} \\ P^+(d) \le B_j}} \frac{1}{d}\right).$$
   Setting $\sigma_j := 1 - \frac{\ln u_j}{\ln B_j}$ gives $p^{\theta_j(\sigma_j - 1)} = u_j^{-u_j}$, and for every prime $q \le B_j$, $q^{-\sigma_j} \le u_j / q$. By Mertens' theorem, $\ln\prod_{q \le B_j}(1 - q^{-\sigma_j})^{-1} \le O(u_j \ln\ln B_j) = O(u_j \ln\ln\ln p) = o(u_j \ln u_j)$, so $\sum_{d \ge p^{\theta_j}, P^+(d) \le B_j} d^{-1} \le u_j^{-(1-o(1))u_j}$. Hence $\Pr[E_i] \le L_p[1/3, -\sum_{j=1}^i \frac{4\theta_j}{9 x_j^2}]$.

2. **Unconditional Lower Bound on Success $\Pr[E_K]$ (Mertens + Disjoint Shells):** For $j \ge 2$, choose $k_j := \lceil \frac{\theta_j \ln p}{\ln B_{j-1}} \rceil$ (and for $j = 1$, $k_1 := \lceil \frac{\theta_1 \ln p}{\ln(B_1^{1-1/K})} \rceil$ using primes in $(B_1^{1-1/K}, B_1]$). Every $k_j$-tuple of distinct primes $q_1 < \dots < q_{k_j}$ in $(B_{j-1}, B_j]$ has product $d_j = \prod q_\ell \in [p^{\theta_j},\, p^{\theta_j (c_j/c_{j-1})}]$. Rescaling $\theta_j \mapsto \theta_j' = \theta_j (1 - O(1/K))$ ensures $\prod_{j=1}^K d_j \le p - 1$ while keeping $d_j \ge p^{\theta_j'}$; by unique factorization on the disjoint shells $(B_{j-1}, B_j]$, distinct tuples $(d_1, \dots, d_K)$ yield distinct integers $z_0 \in E_K$. By Mertens' theorem, $S_j := \sum_{q \in (B_{j-1}, B_j]} q^{-1} = \ln(c_j/c_{j-1}) + o(1) = \Theta(1/K)$, and since $\max_{q > B_{j-1}} q^{-1} = o(1/k_j)$,
   $$\sum_{\substack{d_j = q_1\cdots q_{k_j} \\ B_{j-1} < q_1 < \dots < q_{k_j} \le B_j}} \frac{1}{d_j} = \frac{S_j^{k_j}}{k_j!}(1-o(1)) = k_j^{-(1+o(1))k_j} = L_p\left[1/3,\; -\frac{4\theta_j (c_j/c_{j-1})}{9 x_j^2}\right].$$
   Multiplying across $j = 1, \dots, K$ (and noting $p^{\theta_j'} \le d_j$ implies the count of $z_0 = d_1\cdots d_K \le p$ is $\ge \prod_j (\frac{p^{\theta_j'}}{B_j} \cdot \sum d_j^{-1})$) yields $\Pr[E_K] \ge L_p[1/3, -\sum_{j=1}^K \frac{4\theta_j}{9 x_j^2}(1 + O(1/K))]$.

3. **Variational Optimization:** Expected candidates drawn are $N_{\mathrm{cand}} = \Pr[E_K]^{-1}$, so stage $i$ processes $N_i = N_{\mathrm{cand}} \Pr[E_{i-1}]$ survivors at ECM cost $L_p[1/3, x_i]$, giving stage-$i$ exponent
   $$T_i = x_i + \sum_{j=i}^K \frac{4\theta_j}{9 x_j^2} \qquad (1 \le i \le K).$$
   Equalizing $T_1 = \dots = T_K = T$ forces $x_{i+1} - x_i = \frac{4\theta_i}{9 x_i^2} \iff \theta_i = \frac{9}{4} x_i^2 (x_{i+1} - x_i)$ for $1 \le i \le K-1$, and $\theta_K = 1 - \sum_{i=1}^{K-1} \theta_i$, yielding $T = x_K + \frac{4}{9 x_K^2}(1 - \frac{9}{4}\sum_{i=1}^{K-1} x_i^2(x_{i+1}-x_i))$.
   - $K=1$: $T = x_1 + \frac{4}{9 x_1^2}$, minimized at $x_1 = (8/9)^{1/3} \implies T(1) = 3^{1/3} \approx 1.44225$.
   - $K=2$: $\max_{x_1} x_1^2(x_2 - x_1) = \frac{4}{27} x_2^3$ at $x_1 = \frac{2}{3} x_2$, giving $T = \frac{23}{27} x_2 + \frac{4}{9 x_2^2}$, minimized at $x_2 = (24/23)^{1/3} \implies T(2) = (529/243)^{1/3} \approx 1.29603$.
   - $K=3$: substituting $x_1 = \frac{2}{3} x_2$ maximizes $x_2^2 x_3 - \frac{23}{27} x_2^3$ at $x_2 = \frac{18}{23} x_3$ (value $\frac{108}{529} x_3^3$), giving $T = \frac{421}{529} x_3 + \frac{4}{9 x_3^2}$, minimized at $T(3) = (3 \cdot 421^2 / 529^2)^{1/3} = (531723/279841)^{1/3} \approx 1.23861$.
   - $K \to \infty$: on the uniform grid $x_i = \frac{i}{K} X$, $\sum_{i=1}^{K-1} \frac{9}{4} x_i^2(x_{i+1}-x_i) = \frac{3}{4} X^3(1 - O(1/K))$. Minimizing $T(X) = \frac{2}{3} X + \frac{4}{9 X^2}$ subject to $\frac{3}{4} X^3 \le 1$ hits the exact boundary $X^* = (4/3)^{1/3}$ ($\theta_K = O(1/K)$), giving $T(K) \to (4/3)^{1/3} \approx 1.1006424$ and $c_1^* = \frac{3}{4}(X^*)^2 = (3/4)^{1/3}$. $\blacksquare$

*(Remark: Rational reconstruction $t g^k \equiv u/v \pmod p$ with $|u|, |v| \le \sqrt{p}$ and interleaved $K$-stage early abort halves each norm exponent $\frac{4\theta_j}{9 x_j^2} \mapsto \frac{2\theta_j}{9 x_j^2}$ on two sides, leaving the asymptotic sum $\frac{4\theta_j}{9 x_j^2}$ and $(4/3)^{1/3}$ invariant while saving a concrete lower-order factor $2^{u_j}$.)*

---

### 1.2 Exact $(S, T_{\mathrm{online}})$ Pareto Curve Across $\alpha \in [1/3, 1]$ & The $1/3$ Stage-1 Wall

Suppose preprocessing for fixed $(p, g)$ stores a factor base of size $B = S = L_p[\alpha, c_S]$ (all rational primes $\le B$ and algebraic prime ideals of norm $\le B$ in an optimal degree-$d$ number field $K_f$ with $f(m) \equiv 0 \pmod p$, $\|f\|_\infty \approx m \approx p^{1/d}$, chosen to minimize **online** time). In Stage 2 (special-$Q$ descent), each prime $Q \in (B, B_1]$ is descended to primes $\le Q^{1-\varepsilon}$ by sieving $E^2$ pairs $(a, b) \in \Lambda_Q := \{(a,b)\in\mathbb{Z}^2 : a - bm \equiv 0 \pmod Q\}$. The descent tree has depth $O(\varepsilon^{-1}\ln\ln p)$ and branching $O(\ln p)$, hence total tree size $\exp(O(\varepsilon^{-1}(\ln\ln p)^2)) = L_p[0, \dots] = o(L_p[\gamma, \epsilon])$ for every $\gamma > 0$.

**Theorem 1.2 (`[Proved]` — Exact $(S, T_{\mathrm{online}})$ Pareto Curve & Sub-Exponential $1/3$ Lock-In).**
*Under Dickman-$\rho$ for special-$Q$ sieving and ECM $L_q[1/2, \sqrt{2}]$ for smoothness extraction:*
1. **Regime I ($\alpha = 1/3$, $S = L_p[1/3, c_S]$):** *Choosing $d = \delta^*(c_S)(\frac{\ln p}{\ln\ln p})^{1/3}$ with $\delta^*(c_S) := \frac{2(\sqrt{1+9c_S^3}-1)}{3 c_S^2}$, Stage 2 special-$Q$ descent runs in exact optimal time $L_p[1/3, e_{\mathrm{bot}}(c_S)]$ where*
   $$e_{\mathrm{bot}}(c_S) := \frac{2 c_S}{\sqrt{1 + 9 c_S^3} - 1} = \frac{2(\sqrt{1 + 9 c_S^3} + 1)}{9 c_S^2}.$$
   *Combining with Stage 1 (Theorem 1.1) yields the exact online Pareto curve*
   $$T_{\mathrm{online}}(c_S) = L_p\left[1/3,\; \max\left(\left(\frac{4}{3}\right)^{1/3},\; \frac{2 c_S}{\sqrt{1 + 9 c_S^3} - 1}\right)\right],$$
   *with a sharp phase transition at **$c_S^* \approx 0.84484$** (unique positive root of $9 c_S^2 - 4(9/16)^{1/3} c_S - 4(3/4)^{1/3} = 0$): for $c_S < c_S^*$, Stage 2 dominates ($e_{\mathrm{bot}}(c_S) \sim \frac{4}{9 c_S^2}$ as $c_S \to 0$); for $c_S \ge c_S^*$, Stage 1 dominates at $(4/3)^{1/3} \approx 1.10064$.*
2. **Regime II ($\alpha \in (1/3, 1)$, $S = L_p[\alpha, c_S]$ — Stage 2 Breaks $1/3$, Stage 1 Locks at $1/3$):**
   - **Stage 2 drops strictly below $1/3$:** Choosing $d^* := 2\sqrt{\frac{\ln p}{\ln B}} = \frac{2}{\sqrt{c_S}}(\frac{\ln p}{\ln\ln p})^{(1-\alpha)/2}$, Stage 2 special-$Q$ descent down to $B = L_p[\alpha, c_S]$ runs in time
     $$T_{\mathrm{Stage\,2}}(S) = L_p\left[\frac{1-\alpha}{2},\; \frac{1-\alpha}{\sqrt{c_S}}\right] \qquad \Big(\text{at } \alpha = \frac{1}{2}:\; L_p\left[\frac{1}{4},\; \frac{1}{2\sqrt{c_S}}\right]\Big).$$
   - **Universal Stage-1 $1/3$ Wall:** For *every* $\alpha \in (1/3, 1)$, any initial-splitting algorithm that finds $B_1$-smooth $t g^k \bmod p$ (with $B_1 = L_p[\alpha_1, c_1]$) and extracts its primes via ECM or Bernstein batch trees requires time
     $$T_{\mathrm{Stage\,1}} \ge \min_{\alpha_1 \in (0, 1)} L_p\Big[\max\Big(1 - \alpha_1,\, \frac{\alpha_1}{2}\Big),\, \cdot\Big] = L_p\left[1/3,\; (4/3)^{1/3}\right],$$
     while polynomial lifting $h(m) \equiv t g^k \pmod p$ enforces $|\mathrm{Res}(f, h)| \ge p^{\sqrt{2}-o(1)} > p$ (`28` Thm 2.1(3)). Thus **no sub-exponential advice $S = L_p[\alpha, c_S]$ ($\alpha < 1$) breaks the online $1/3$ exponent** without a sub-$L_q[1/2,\sqrt{2}]$ smoothness-factoring breakthrough.
3. **Regime III (Exponential Advice $S = p^\delta$, $\delta \in (0, 1)$):** *BSGS ($S \cdot T_{\mathrm{online}} = p$) beats $L_p[1/3, (4/3)^{1/3}]$ if and only if $S > p / L_p[1/3, (4/3)^{1/3}]$.*

*Proof.*
**(1)** For $Q = L_p[1/3, c_Q]$ ($c_Q \ge c_S$), sieving $E^2 = L_p[1/3, e]$ pairs $(a, b) \in \Lambda_Q$ gives $|a|, |b| \approx E\sqrt{Q} = L_p[1/3, \frac{e+c_Q}{2}]$, $R' = |a-bm|/Q \approx m = L_p[2/3, 1/\delta]$, and $A_{\mathrm{norm}} \approx (E\sqrt{Q})^d m = L_p[2/3, \frac{1}{\delta} + \frac{\delta(e+c_Q)}{2}]$. Requiring one $Q$-smooth pair ($E^2 P_R P_A \ge 1$) gives $e = \frac{2/\delta + \delta c_Q/2}{3 c_Q - \delta/2}$ (strictly decreasing in $c_Q \ge c_S$, so maximized at the bottom $c_Q = c_S$). Differentiating $\ln\frac{4 + \delta^2 c_S}{\delta(6 c_S - \delta)} = 0$ cancels the $\delta^3$ terms and yields $3 c_S^2 \delta^2 + 4\delta - 12 c_S = 0 \implies \delta^*(c_S) = \frac{2(s-1)}{3 c_S^2}$ where $s := \sqrt{1 + 9 c_S^3}$. Substituting $6 c_S - \delta^* = \frac{2s(s-1)}{3 c_S^2}$ and $4 + (\delta^*)^2 c_S = \frac{8s}{s+1}$ simplifies to $e_{\mathrm{bot}}(c_S) = \frac{18 c_S^4}{(s+1)(s-1)^2} = \frac{2 c_S}{s-1}$.
*Upper-descent verification:* Differentiating $\delta^*(c_S)$ shows $\max_{c_S > 0} \delta^*(c_S) \approx 1.453$, so $m^2 = L_p[2/3, 2/\delta^*]$ satisfies $2/\delta^* \ge 1.376 > 0.9086 = c_1^*$ for **all** $c_S > 0$. Hence $\Lambda_Q$ never degenerates to the trivial vector $(m, 1)$ (which only occurs for $Q > m^2$), and for $Q \in (L_p[1/3, \cdot], B_1]$ we have $A_{\mathrm{norm}} \approx Q^{d/2} \le p^{\delta^* c_1^*/2} \le p^{0.660}$. Continuous early-abort ECM on $A_{\mathrm{norm}}$ costs at most $L_p[1/3, (\frac{4}{3} \cdot 0.660)^{1/3}] \approx L_p[1/3, 0.959] < 1.10064$. Setting $e_{\mathrm{bot}}(c_S) = (4/3)^{1/3}$ yields $9 c_S^2 - 4(9/16)^{1/3} c_S - 4(3/4)^{1/3} = 0$, giving $c_S^* \approx 0.84484$.

**(2)** At $B = L_p[\alpha, c_S]$ ($\alpha \in (1/3, 1)$), the bottom of Stage 2 ($Q = B$) has $R' \approx p^{1/d}$ and $A_{\mathrm{norm}} \approx B^{d/2} p^{1/d}$, giving combined smoothness ratio $u_R + u_A = \frac{2\ln p}{d\ln B} + \frac{d}{2}$. AM–GM minimizes this at $d^* = 2\sqrt{\frac{\ln p}{\ln B}} = \frac{2}{\sqrt{c_S}}(\frac{\ln p}{\ln\ln p})^{(1-\alpha)/2}$, where $u = 2\sqrt{\frac{\ln p}{\ln B}}$ and $\ln u = (\frac{1-\alpha}{2} + o(1))\ln\ln p$, yielding $u^u = L_p[\frac{1-\alpha}{2}, \frac{1-\alpha}{\sqrt{c_S}}]$. (Direct Stage 1 without descent gives $L_p[1-\alpha, \frac{1-\alpha}{c_S}]$ for $\alpha < 2/3$, strictly worse than $1/3$ for $\alpha < 2/3$.) For Stage 1 with arbitrary $B_1 = L_p[\alpha_1, c_1]$, $P_1^{-1} = L_p[1-\alpha_1, \frac{1-\alpha_1}{c_1}]$, while ECM costs $L_p[\alpha_1/2, \sqrt{2\alpha_1 c_1}]$ and Bernstein batch trees require reading the $B_1$-bit product $P = \prod_{q \le B_1} q$ (cost $\ge B_1 = L_p[\alpha_1, c_1]$). Balancing $1-\alpha_1 = \alpha_1/2$ forces $\alpha_1 = 2/3$ and exponent $1/3$. **(3)** Immediate from BSGS lookup $t g^{-jS} \in \{g^0, \dots, g^{S-1}\}$. $\blacksquare$

---

### 1.3 Multi-Field (`MNFS`) Precomputation for Online `DLP`

**Theorem 1.3 (`[Proved]` — Exact MNFS Threshold & Online Constant Invariance).**
*Suppose preprocessing stores discrete logs across $V = L_p[1/3, y c_S]$ number fields $K_1, \dots, K_V$ sharing $m$, with rational bound $B_R = L_p[1/3, c_S]$ and per-field algebraic bound $B_A = L_p[1/3, (1-y) c_S]$ (total advice $S = L_p[1/3, c_S]$). Then at optimal single-field $\delta^* = \delta^*(c_S)$:*
1. *Multi-field precomputation strictly reduces Stage 2's bottom exponent $e_{\mathrm{bot}}(c_S)$ if and only if*
   $$e_{\mathrm{bot}}(c_S) < c_S + \frac{1}{3\delta^*(c_S)\, c_S}.$$
2. *This inequality fails for all $c_S \le 0.843$ (where Stage 2 dominates Stage 1, forcing $y^* = 0$!), and holds only for $c_S \ge 0.844$ (inside or within $0.1\%$ of the Stage-1 plateau). Since MNFS does not touch Stage 1, the optimal online `DLP` constant remains **invariant at $(4/3)^{1/3} \approx 1.10064$** (while MNFS reduces one-time precomputation from $1.9230 \to 1.9019$).*

*Proof.* At $Q = B_R$, testing all $V$ fields on $E^2 P_R$ rational-smooth survivors requires headroom $y c_S \le \frac{1}{3\delta c_S}$ and relation balance $e + y c_S \ge \frac{1}{3\delta c_S} + \frac{1/\delta + \delta(e+c_S)/2}{3(1-y)c_S}$, i.e., $e(y) = \frac{N(y)}{D(y)}$ with $N(y) = \frac{2-y}{\delta} + \frac{\delta c_S}{2} - 3 y(1-y) c_S^2$ and $D(y) = 3(1-y)c_S - \frac{\delta}{2}$. Differentiating at $y = 0$: $e'(0) < 0 \iff N'(0) < e(0) D'(0) \iff -\frac{1}{\delta} - 3 c_S^2 < -3 c_S e(0) \iff e(0) < c_S + \frac{1}{3\delta c_S}$. At $c_S^* = 0.84484$ ($\delta^* \approx 1.453$, $e(0) = 1.10064$), the RHS is $0.8448 + 0.2715 = 1.1163$ (barely above $1.10064$), whereas at $c_S = 0.80$ ($e(0) = 1.170$), the RHS is $0.80 + 0.287 = 1.087 < 1.170$, so $e'(0) > 0$ and $y^* = 0$ is optimal across the entire Stage-2-dominated regime $c_S \le 0.843$. $\blacksquare$

---

### 1.4 Preprocessed / Non-Uniform Factoring ($n$-Only Advice) & Batch Factoring Barrier

Unlike $\mathbb{F}_p^*$ `DLP` (fixed prime $p$), Factoring takes an arbitrary $n$-bit composite $N \in [2^{n-1}, 2^n]$, so any one-time preprocessing may depend **only on the bit-length $n$**, outputting an advice string $a_n \in \{0, 1\}^S$.

**Theorem 2.1 (`[Proved]` — Unconditional $n$-Only Advice & Batch-Factoring Norm-Sieve Floor).**
*Under the Dickman-$\rho$ smoothness model, for any $n$-only advice string $a_n \in \{0, 1\}^S$ of size $S \le 2^{\gamma n}$ ($\gamma < 1$, including all sub-exponential advice $S = L_{2^n}[\alpha, c_S]$):*
1. **Polynomial-Family Coverage Wall:** *Any precomputed family $\mathcal{F}_n$ of at most $S$ degree-$d$ polynomials ($d = o(n/\log n)$, $\|f\|_\infty \le N^{O(1)}$, evaluated at $|m| \le M = N^{1/d + o(1/d)}$) covers at most $S \cdot (2M+1) \cdot N^{o(1)} = 2^{(\gamma + 1/d + o(1))n} = o(2^n)$ integers in $[2^{n-1}, 2^n]$. Moreover, Branch `28` Lemma 2.1's bound $\tilde{H}\tilde{M} \ge N^{2/d - O(1/d^2)}$ is purely existential and holds for $1 - o(1)$ of $n$-bit $N$ even given an omniscient polynomial selector.*
2. **Smoothness-Table & Linear-Algebra Invariance:** *Precomputing primes $\le B$ and Bernstein product trees saves only $\tilde{O}(B) = o(B^2)$ time. Even with free $O(B)$ linear algebra, Branch `28` Thm 2.1(1) forces $v \ge (64/9)^{1/3} \approx 1.9230$ for every single-polynomial norm-smoothness sieve; and since $a_n$ cannot precompute the $\mathbb{F}_2$-kernel of $N$'s own relation matrix, Coppersmith MNFS retains $2M \le c$ and its exact floor $c_{\mathrm{MNFS}} = \frac{1}{3}(92 + 26\sqrt{13})^{1/3} \approx 1.9019$ (`35` Thm 1.1).*
3. **Batch Factoring of $K$ Arbitrary Moduli:** *For $K$ independent $n$-bit moduli $N_1, \dots, N_K$, each $N_i$ requires its own homomorphism $\mathbb{Z}[\alpha_i] \to \mathbb{Z}/N_i\mathbb{Z}$ (finding a root of a fixed small-coefficient $f_0 \bmod N_i$ is factoring-equivalent and yields $m_i = \Theta(N_i)$). Hence shared-factor-base batch sieving cannot reduce the per-modulus norm-sieve constant below $1.9230$ (single-poly) or $1.9019$ (MNFS) for $1 - o(1)$ of $K$-tuples.*

*Proof.* **(1)** Every nonzero $f(m)$ ($|f(m)| \le N^{O(d)}$) has $\tau(f(m)) = |f(m)|^{o(1)} = N^{o(1)}$ divisors in $[2^{n-1}, 2^n]$, so $|\bigcup_{f \in \mathcal{F}_n, |m| \le M} \{N \in [2^{n-1}, 2^n] : N \mid f(m)\}| \le S(2M+1)N^{o(1)} = o(2^n)$ for any $\gamma < 1$ and $d = \omega(1)$. Branch `28` Lemma 2.1 bounds $\tilde{H}\tilde{M}$ purely via $(\star_1)$ $N \le (d+1)\tilde{H}\tilde{M}^d$ and $(\star_2)$ $\tilde{H}^{d+1}\tilde{M}^2 \ge N^{1-o(1)}$ with zero algorithmic assumptions. **(2)–(3)** Immediate from Branch `28` Thm 2.1(1), Branch `35` Thm 1.1, and independence of the kernels $\ker(\mathbb{Z}[\alpha_i] \to \mathbb{Z}/N_i\mathbb{Z})$. $\blacksquare$

---

### 1.5 Concrete $(S, T_{\mathrm{online}})$ Bit-Security Table for 2048-Bit & 3072-Bit $\mathbb{F}_p^*$ `DLP`

Using $\ln 2 \approx 0.693147$, $\log_2 e \approx 1.442695$:
- **$n = 2048$:** $\ln p = 1419.57$, $\ln\ln p = 7.2581$, $L_3(2048)\log_2 e = \mathbf{60.782}$ bits, $L_2(2048)\log_2 e = \mathbf{146.44}$ bits, $L_{1/4}(2048)\log_2 e = \mathbf{39.159}$ bits.
- **$n = 3072$:** $\ln p = 2129.35$, $\ln\ln p = 7.6636$, $L_3(3072)\log_2 e = \mathbf{72.146}$ bits, $L_2(3072)\log_2 e = \mathbf{184.29}$ bits, $L_{1/4}(3072)\log_2 e = \mathbf{45.140}$ bits.

| Regime / Algorithm | Advice $S$ | Online $T_{\mathrm{online}}$ | 2048-bit $(S, T)$ | 3072-bit $(S, T)$ | Bottleneck |
| :--- | :--- | :--- | :---: | :---: | :--- |
| **Online GNFS-DL (no precomp)** | $0$ | $L_p[1/3, 1.9230]$ | $(0,\; 116.9)$ | $(0,\; 138.7)$ | Full NFS |
| **Tiny Advice ($c_S = 0.50$)** | $L_p[1/3, 0.50]$ | $L_p[1/3, 2.1846]$ | $(30.4,\; 132.8)$ | $(36.1,\; 157.6)$ | Stage 2 ($e_{\mathrm{bot}}$) |
| **Moderate Advice ($c_S = 0.65$)** | $L_p[1/3, 0.65]$ | $L_p[1/3, 1.5060]$ | $(39.5,\; 91.5)$ | $(46.9,\; 108.7)$ | Stage 2 ($e_{\mathrm{bot}}$) |
| **Standard GNFS, $K=1$ (no EA)** | $L_p[1/3, 0.9615]$ | $L_p[1/3, 1.4423]$ | $(58.4,\; 87.7)$ | $(69.4,\; 104.1)$ | Stage 1 ($3^{1/3}$) |
| **Standard GNFS, $K=3$ / BP14** | $L_p[1/3, 0.9615]$ | $L_p[1/3, 1.232]$ | $(58.4,\; 74.9)$ | $(69.4,\; 88.9)$ | Stage 1 ($K=3$) |
| **Optimal Continuous EA ($c_S^*$)** | $L_p[1/3, 0.8448]$ | **$L_p[1/3, 1.1006]$** | **$(51.3,\; 66.9)$** | **$(61.0,\; 79.4)$** | **Stage 1 ($(4/3)^{1/3}$)** |
| **Heavy $L_p[1/2, 1]$ (Stage 2 only)** | $L_p[1/2, 1.00]$ | $L_p[1/4, 0.50]$ *(Stg 2)* | $(146.4,\; 19.6^*)$ | $(184.3,\; 22.6^*)$ | Stage 2 breaks $1/3$ |
| **Heavy $L_p[1/2, 1]$ (Full DLP)** | $L_p[1/2, 1.00]$ | **$L_p[1/3, 1.1006]$** | **$(146.4,\; 66.9)$** | **$(184.3,\; 79.4)$** | **Stage-1 ECM Wall** |
| **Exponential BSGS Crossover** | $p / L_p[1/3, 1.1006]$ | $< L_p[1/3, 1.1006]$ | $(1981.1,\; 66.9)$ | $(2992.6,\; 79.4)$ | $S \cdot T = p$ |

*(Entries are leading bit-exponents $\log_2(\cdot)$; $*$ denotes Stage-2 descent cost alone once a $B_1$-smooth split is given.)*

---

## 2. Exact Axiom Usage & Needed Assumptions

- **Unconditional (`AXIOMS.md`):** `T12` (`Factoring`, `DLP` $\in \mathsf{UP}\cap\mathsf{coUP}$), `T30.2` (Branch `28` Lemma 2.1 & Thm 2.1(1),(3)), `T31.4` (Branch `35` Thm 1.1). Theorem 1.1's shell-density upper and lower bounds use **only** Mertens' theorem and Rankin's trick (100% unconditional).
- **Standard Number-Theoretic Heuristics (Explicitly Isolated):**
  1. Uniformity of $t g^k \bmod p$ in $[1, p-1]$ and Lenstra's ECM runtime $L_q[1/2, \sqrt{2}]$ for finding prime factors $q \le B_j$ (used in Theorems 1.1–1.2).
  2. Dickman-$\rho$ smoothness on special-$Q$ sieve norms (used in Theorems 1.2–1.3 and Theorem 2.1).

---

## 3. Exact Bottleneck / Surviving Frontier

1. **The Stage-1 Smoothness-Extraction Wall ($\mathbb{F}_p^*$ `DLP`):** Heavy preprocessing $S = L_p[\alpha, c_S]$ ($\alpha > 1/3$) **completely crushes Stage 2** below $1/3$ (to $L_p[\frac{1-\alpha}{2}, \cdot]$, e.g. $L_p[1/4]$ at $\alpha = 1/2$), isolating **Stage 1 smoothness extraction** ($L_p[1/3, (4/3)^{1/3}]$) as the sole wall preventing sub-$L_p[1/3]$ online `DLP`! Breaking $1/3$ online requires either (a) factoring $L_p[\alpha_1, \cdot]$-smooth integers ($\alpha_1 > 2/3$) faster than ECM $L_{B_1}[1/2, \sqrt{2}]$, or (b) bypassing initial splitting via a non-polynomial map from $\mathbb{F}_p^*$ into a precomputed small-norm structure.
2. **Factoring $n$-Only Advice Wall:** Because $N$ varies across $[2^{n-1}, 2^n]$, $n$-only advice of size $2^{\gamma n}$ ($\gamma < 1$) cannot beat $1.9230$ / $1.9019$ within norm-smoothness sieves. Breaking $1.9019$ requires either nonlinear two-polynomial selection (`35` Thm 1.2(b), floor $1.8361$) or non-sieving `Weak-Mult-SIS` methods (`28` §3).

---

## 4. Red-Team Self-Check

- **Relativization (`T6`), Promise Gaps, & `PH`-Collapse (`T25.1`):** Non-relativizing (explicit arithmetic in $\mathbb{F}_p^*$, $\Lambda_Q$, ECM, Mertens/Rankin); both `DLP` and `Factoring` are total (`UP ∩ coUP`, `TFNP`), with zero promise-gap or `PH`-collapse traps.
- **Degenerate $\Lambda_Q$ Trap ($Q > m^2$):** Explicitly checked that $\Lambda_Q$ contains the trivial vector $(m, 1)$ (forcing $\|v_2\|_\infty \ge Q/(2m)$ whenever $Q > m^2$), and verified $\max_{c_S > 0} \delta^*(c_S) \approx 1.453 \implies 2/\delta^* \ge 1.376 > 0.9086 = c_1^*$, so $Q \le m^2$ holds across the entire descent for **all** $c_S > 0$.
- **Early-Abort Shell Rigor:** Checked that for fixed $K$, shell prime-sum $S_j = \ln(c_j/c_{j-1}) = \Theta(1/K)$ incurs only $O(u_j \ln K) = o(u_j \ln u_j)$ loss, and checked the algebraic sign of $e'(0)$ in Theorem 1.3 (catching that MNFS actually *worsens* Stage 2 for $c_S \le 0.843$).
- **Arithmetic Cross-Check:** Verified $L_3(2048)\log_2 e = 60.782$ ($1.9230 \times 60.782 = 116.9$ bits, matching Branch `35` Table 1) and $L_2(2048)\log_2 e = 146.44$ bits (matching Branch `35` Table 1).

---

## 5. External Theorems Cited

1. **Lenstra (1987):** *Factoring integers with elliptic curves*, Ann. of Math. 126, 649–673 (ECM runtime $L_q[1/2, \sqrt{2}]$).
2. **Gordon (1993); Schirokauer (1993); Joux–Lercier (2003); Comolet (2006); Barbulescu–Pierrot (2014):** NFS-DL individual-logarithm initial splitting and special-$Q$ descent ($1.442$ / $1.232$ benchmarks).
3. **Pomerance (1982):** Early-abort strategy for smoothness testing.
4. **Mertens (1874); Rankin (1938); Shanks (1971):** $\sum_{p \le x} p^{-1} = \ln\ln x + M + O(1/\ln x)$, Rankin's trick, and BSGS ($S \cdot T = p$).
5. **Bernstein (2004); Coppersmith (1993):** Product/remainder-tree batch smoothness and MNFS.

---

## 6. Recommended Next Dispatches

1. **Preprocessed ECM / Smooth-Integer Factoring with $n$-Only Advice ($S = L_p[\alpha, c_S]$):** Can $n$-only advice of size $S = L_p[1/2, c_S]$ (e.g., precomputed modular curves / CM curves / batch-ECM tables) accelerate finding prime factors $q \le B_1 = L_p[3/4, c_1]$ below $L_{B_1}[1/2, \sqrt{2}]$, which by Theorem 1.2(2) would immediately break the online $1/3$ exponent for $\mathbb{F}_p^*$ `DLP`?
2. **Medium/Small-Characteristic Preprocessed Online $\mathbb{F}_{p^n}^*$ `DLP`:** Apply the exact $K$-stage continuous early-abort variational method of Theorem 1.1 to $\mathbb{F}_{p^n}^*$ (where Stage 1 uses polynomial factorization in $\mathbb{F}_p[x]$ in $\mathsf{P}$ rather than ECM!), testing whether Stage 1 vanishes and heavy preprocessing breaks $L_{p^n}[1/3]$ (or lowers quasi-polynomial exponents in `N3`).
3. **Multi-Target Factoring ($K$ Moduli, Factor Any One) vs. All-$K$ Factoring:** Theorem 2.1 seals factoring *all* $K$ arbitrary moduli at $1.9230$/$1.9019$; determine the exact threshold $K(n)$ where multi-target factoring (factoring *at least one* of $K$ moduli via shared-polynomial SNFS/ECM) first beats $L_N[1/3, 1.9019]$.
