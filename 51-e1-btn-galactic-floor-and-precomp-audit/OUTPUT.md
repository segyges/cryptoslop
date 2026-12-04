# Branch 51: Auditing `E1` Cauchy–Hermite BTN Contraction for `DLP` Precomputation & Computing Its True Galactic Floor

**Executive Verdict:** `PROVED` (Dual Result: Positive Asymptotic `ECDLP` Precomputation Speedup + Unconditional Structural Galactic-Floor Obstruction)

- **Zero Asymptotic Speedup on Fixed-Group $L[\alpha]$ `DLP` (`DH-2048`, `BN254`, `BLS12-381`, `CL-2048`):** Because `E1` runs in $2^{O(s/\sqrt{\log s})} = L_{2^s}[1, o(1)]$, replacing *any* relation-finding, polynomial-selection, linear-algebra, or online Stage-1/Stage-2 smoothness subroutine incurs $2^{\Omega(s/\sqrt{\log s})} \gg L_Q[\alpha, c]$ for every $\alpha < 1$ (e.g., $L_Q[2/3, o(1)] \gg L_Q[1/3]$ on NFS algebraic norms). `E1` improves classical algorithms only where classical methods sit at $2^{\Omega(s)}$ (prime-field `ECDLP`, or zero-randomness deterministic factoring/DLP).
- **New Deterministic Preprocessed `ECDLP` Pareto Curve (`Theorem 1.2`):** Combining one-time curve preprocessing (storing $\log_P(A)$ for all $N_0 = O(m^2 + m p^{1/m})$ elements of `2026-3020`'s Stage-I $7/8$-covering base $F_1,\dots,F_m$) with **one** online `E1(1)` $2m$-term decomposition completely bypasses Stage-II polynomial filtering and Lemma 5.3 partial contraction. This yields deterministic online time $T_{\mathrm{online}} = 2^{O(mb/\sqrt{\log(mb)})}$ at advice $S = \tilde{O}(p^{1/m})$: at constant $m \ge 2$, **$T_{\mathrm{online}} = 2^{O(b/\sqrt{\log b})}$** (strictly beating both `2026-3020`'s $2^{O(b/\sqrt{\log\log b})}$ and `Akshima`'s Las Vegas $2^{O(b/(\log b)^{1/4})}$, and breaking `AI-GGM` $S T^2 = \tilde{\Omega}(p)$); at $m = \Theta((\log b)^{1/4})$, **$S = T_{\mathrm{online}} = 2^{O(b/(\log b)^{1/4})}$** deterministically.
- **Origin of Szeider's $2^{131071}$ & Exact Parameter Surgery (`Theorem 2.1`):** Szeider's threshold comes directly from $\varepsilon = \frac{1}{128\cdot 1024} = 2^{-17}$ forcing $u_0 = \lfloor \varepsilon \lceil \log_2 s\rceil \rfloor \ge 1 \iff s > 2^{131071}$ (and $s \ge 2^{1310720}$ in Lemma 5.2 where $\rho \le \frac{1}{10}\log_2 s$). Removing $\varepsilon$-slack, replacing $g_0 = 64$ with the optimal group count **$g_0^* = 12$**, tightening $h_{\mathrm{mult}} \to M/u$ and $\alpha_{\mathrm{pad}} \to 1^+$, and proving that **1-level recursion ($d=1$) minimizes the crossover** over all $d \ge 1$ drops the crossover $38\times$ in the exponent to $M/\Delta \ge 2^{3{,}399}$ ($M \ge 2^{13{,}596}$ at $\Delta = M^{3/4}$).
- **Inherent Structural Galactic Floor (`Theorem 2.2`):** Even under an idealized Tier-2 lower bound (zero labeling variance $M \ge L D_{\mathrm{arr}}$, $6\times$ better 2-adic Hermite loss $c_{\mathrm{prec}}=1$, half the mode variables, $a_0 = u_0$, and zero gadget overhead $c_{\mathrm{EC}}=1$), the Hardy–Ramanujan $K$-color partition mode count $\log_2(\#\text{modes}) \ge \frac{\pi}{\ln 2}\sqrt{\frac{2}{3} K W} (1-o(1))$ enforces **$M \ge 2^{163.4} > 10^{49}$** (and $M \ge 2^{94.7}$ via a 2-line non-asymptotic binomial bound; $M \ge 2^{10^6}$ for beating $2^{b/2}$ Pollard-$\rho$ on `ECDLP`). Replacing `1100(d+1)` Schönhage–Strassen at $b=256$ with tight $68.25 d$ or Karatsuba/schoolbook cannot bridge a $10^{45}\times$ gap: Cauchy–Hermite BTN contraction is **permanently galactic** for all cryptographic bit-lengths ($b \le 4096$).

---

## 1. Main Findings, Theorems & Self-Contained Proofs

### 1.1 Universal $L[\alpha]$-Dominance Obstruction for Fixed-Group `DLP` Precomputation

**Theorem 1.1 (`[Proved]` — No `E1` Speedup on $L[\alpha]$ Fixed-Group `DLP`).**
*Assume `E1(1)`–`E1(2)`. Let $G$ be any fixed-group `DLP` family admitting a classical $L_Q[\alpha, c]$ algorithm with $0 < \alpha < 1$ and $n = \log_2 Q$: specifically $\mathbb{F}_p^*$ (`DH-2048`, $\alpha=1/3$), pairing $\mathbb{F}_{p^k}^*$ (`BN254`, `BLS12-381`, $\alpha=1/3$), or $\mathrm{Cl}(\Delta)$ (`CL-2048`, $\alpha=1/2$ offline, $\alpha=1/3$ online per `T33.4`). Then replacing any relation-finding, polynomial-selection, sparse linear-algebra, or online Stage-1/Stage-2 smoothness subroutine by `E1(1)` or `E1(2)` yields zero asymptotic speedup in the randomized/heuristic setting.*

*Proof.* For any integer $M$ of bit-length $s = \lceil \log_2 M \rceil$, `E1(1)`/`E1(2)` takes $T_{\mathrm{E1}}(s) = 2^{\Theta(s/\sqrt{\log_2 s})}$, whereas classical `GNFS` / `N2` (`T31.4`, `T32.1`) runs in $L_M[1/3, c'] = 2^{\Theta(s^{1/3}(\log s)^{2/3})}$ and `G1`-rigorous class-group factoring (`T30.2`) runs in $L_M[1/2, 1] = 2^{\Theta(s^{1/2}(\log s)^{1/2})}$. Since $s / \sqrt{\log s} = \omega(s^\gamma (\log s)^{1-\gamma})$ for every $\gamma \in (0, 1)$, `E1` is asymptotically slower than sub-exponential factoring on every integer scale $s \to \infty$. Checking each fixed-group phase:
1. *Smooth relation finding (offline):* In `GNFS`/`SexTNFS`, algebraic norms have bit-length $s = \Theta(n^{2/3}(\log n)^{1/3})$, so `E1(2)` factoring (or any `E1(1)` BTN testing/finding a smooth norm of $s$ bits) costs
   $$2^{\Omega(s/\sqrt{\log s})} = \exp\!\big(\Omega(n^{2/3}(\log n)^{-1/6})\big) = L_Q[2/3, o(1)] \gg L_Q[1/3, c].$$
   In $\mathrm{Cl}(\Delta)$, reduced binary forms have norms of bit-length $s = \Theta(n)$, giving $2^{\Omega(n/\sqrt{\log n})} \gg L_{|\Delta|}[1/2, 1]$.
2. *Polynomial selection:* Searching for coefficients of bit-length $s = \Theta(n/d) = \Theta(n^{2/3}(\log n)^{-1/3})$ via `E1(1)` costs $2^{\Omega(n^{2/3}(\log n)^{-5/6})} \gg L_Q[1/3, c]$, whereas classical polynomial selection runs in $o(L_Q[1/3, c])$.
3. *Sparse linear algebra over $\mathbb{F}_r$:* Block Wiedemann / Lanczos already runs in $\tilde{O}(B^2)$ bit operations (polynomial in factor-base size $B$); `E1` provides no speedup over polynomial-time linear algebra.
4. *Online Stage-1 / Stage-2 smoothness extraction (`T32.3`, `T33.1`, `T33.4`):* Stage-1 lifts have norm $Q^{\theta_0}$ ($\theta_0 \in \{1/2, 1\}$), i.e., bit-length $s = \theta_0 n$, where `E1(2)` costs $2^{\Omega(n/\sqrt{\log n})} \gg L_Q[1/3, (\frac{4}{3}\theta_0)^{1/3}]$ (continuous early-abort ECM). On any Stage-2 bottom cofactor of bit-length $s = \omega(1)$, `E1(2)` costs $2^{\Omega(s/\sqrt{\log s})}$, strictly worse than ECM/NFS $L_{2^s}[1/3]$. $\square$

---

### 1.2 Preprocessed Prime-Field `ECDLP` via `E1`: Breaking $2^{O(b/(\log b)^{1/4})}$ Down to $2^{O(b/\sqrt{\log b})}$

**Theorem 1.2 (`[Proved]` — Deterministic Preprocessed `E1` `ECDLP` Pareto Curve).**
*Assume `E1(1)` (Theorem 2.2 of `2026-3020.pdf`). Let $E/\mathbb{F}_p$ ($p > 3$, $b = \lceil \log_2 p\rceil$) be a fixed prime-order elliptic curve of order $r = |E(\mathbb{F}_p)|$ with generator $P$, and let $m = m(b)$ be any integer satisfying $2 \le m \le (r-1)/4096$. There exists a uniform deterministic two-phase algorithm solving `ECDLP` on $(E, P)$ with:*
- *Advice table size:* $S_{\mathrm{adv}}(b, m) = O\big((m^2 + m r^{1/m}) b\big) = 2^{b/m + O(\log(mb))}$ bits.
- *One-time offline preprocessing time:*
  $$T_{\mathrm{pre}}^{\mathrm{det}} = 2^{O(b/\sqrt{\log\log b})} + O(m^2 + m r^{1/m})\cdot 2^{O(b/(\log b)^{1/4})}$$
  *(or $T_{\mathrm{pre}}^{\mathrm{LV}} = O(m^2 + m r^{1/m}) \cdot 2^{O(b/(\log b)^{1/4})}$ Las Vegas using `Akshima et al.`).*
- *Online worst-case deterministic time (for arbitrary $Q \in E(\mathbb{F}_p)$) and online workspace:*
  $$T_{\mathrm{online}}(b, m) = \mathrm{poly}(mb) \cdot 2^{O(mb / \sqrt{\log(mb)})}, \qquad \mathrm{Space}_{\mathrm{online}} = \mathrm{poly}(mb).$$

*In particular:*
1. *(Constant $m \ge 2$):* With advice $S = \tilde{O}(p^{1/m})$, deterministic online time is **$2^{O(b/\sqrt{\log b})}$**, strictly beating both `2026-3020` ($2^{O(b/\sqrt{\log\log b})}$) and `Akshima` ($2^{O(b/(\log b)^{1/4})}$), and exponentially breaking the `AI-GGM` bound $S \cdot T^2 = \tilde{\Omega}(p)$ (`T32.2`) since $S T^2 = p^{1/m + o(1)} \ll p$.
2. *(Sub-exponential Pareto curve, $m = \Theta((\log b)^\gamma)$, $\gamma \in (0, 1/2)$):* $S = 2^{\Theta(b/(\log b)^\gamma)}$ and $T_{\mathrm{online}} = 2^{O(b/(\log b)^{1/2-\gamma})}$. At $\gamma = 1/4$, **$S = T_{\mathrm{online}} = 2^{O(b/(\log b)^{1/4})}$** deterministically (matching `2026-3020`'s space while improving online time from $\sqrt{\log\log b}$ to $(\log b)^{1/4}$).

*Proof.*
1. **Offline Phase:** Invoke Stage I (`2026-3020`, Theorem 3.1) at block count $m$. Because Section 3.1–3.2 requires only $r \ge 64$ and $n = r - 1 \ge 4096 m$ (which holds by hypothesis), Lemma 3.2 and Theorem 3.1 hold verbatim for any such $m$, deterministically producing a $4mb$-bit affine-interval hash seed $S_{\mathrm{hash}}$ defining $F_1,\dots,F_m \subseteq E(\mathbb{F}_p) \setminus \{O\}$ with $N_0 = \sum_{i=1}^m |F_i| = O(m^2 + m r^{1/m})$, $|F_i| \le 2T$, injective lookup maps $\mathrm{idx}_i : F_i \to [0, 2T)$, and $|F_1 + \dots + F_m| \ge \frac{7}{8} r$. To compute $\lambda_{i,A} = \log_P(A)$ for all $A \in F_i$ deterministically without running Stage II $N_0$ times: run `2026-3020` Theorem 1.1 **once** at $m_0 = \lceil (\log_2 b)^{1/4}\rceil$ to obtain an auxiliary $7/8$-covering base $F'_1,\dots,F'_{m_0}$ together with its verified discrete-log table $\lambda'$ in deterministic time $2^{O(b/\sqrt{\log\log b})}$. Then enumerate each $A \in F_i$ (Theorem 3.1 streaming enumeration, $O(N_0 b) 2^{O(b/\sqrt{\log b})}$) and decompose $A$ into $2m_0$ elements of $F'_1,\dots,F'_{m_0}$ via Theorem 3.1 in $2^{O(b/(\log b)^{1/4})}$ each, immediately reading off $\lambda_{i,A} = \sum_{j=1}^{m_0}(\lambda'_{j,A'_j} + \lambda'_{j,B'_j}) \bmod r$. Store $S_{\mathrm{hash}}$ and the array $\mathrm{Table}[i][\mathrm{idx}_i(A)] = \lambda_{i,A}$ (size $O(N_0 b)$ bits).
2. **Online Phase:** Given $Q \in E(\mathbb{F}_p)$, since $D = F_1 + \dots + F_m$ has $|D| \ge \frac{7}{8}r > r/2$, we have $D \cap (Q - D) \neq \emptyset$, so $Q$ admits at least one $2m$-term decomposition $Q = \sum_{i=1}^m (A_i + B_i)$ with $A_i, B_i \in F_i$. Assemble the parsimonious $\{0,1\}$-valued BTN of Theorem 3.1 (`2026-3020`, Lemmas 2.3–2.5) verifying $(A_1,B_1,\dots,A_m,B_m) \in \prod_{i=1}^m F_i^2$ and $\sum_{i=1}^m (A_i + B_i) = Q$. By (2.1)–(2.2), this compiled bipartite network has $e_{\mathrm{net}} = O(mb)$ edges, max degree $\Delta_{\mathrm{net}} = O(b^{3/4})$, and $s_{\mathrm{BTN}} = \max(e_{\mathrm{net}}+1, \lceil \Delta_{\mathrm{net}}^{10/9}\rceil) = O(mb)$ (no lookup vertices exist, completely bypassing the lookup-arity barrier and Lemma 5.3!). Pinning the $O(mb)$ coordinate bits sequentially via $O(mb)$ calls to `E1(1)` (Theorem 2.2) deterministically extracts $(A_1,B_1,\dots,A_m,B_m)$ in time $\mathrm{poly}(mb) 2^{O(mb/\sqrt{\log(mb)})}$ and $\mathrm{poly}(mb)$ workspace. Computing $\mathrm{idx}_i(A_i), \mathrm{idx}_i(B_i)$ in $\mathrm{poly}(mb)$ time and performing $2m$ lookups into $\mathrm{Table}$ returns $x = \sum_{i=1}^m (\lambda_{i,A_i} + \lambda_{i,B_i}) \bmod r$. *(Remark: With one random shift $Q' = Q + [u]P$, $\Pr[Q' \in D] \ge 7/8$, so Las Vegas online decomposition needs only $m$ terms instead of $2m$, halving the exponent constant.)* $\square$

---

### 1.3 Exact Parameter Surgery & Inherent Galactic Floor of Cauchy–Hermite BTN Contraction

Let $G_c = (U, V, E)$ be a bipartite BTN with $M$ internal edges and max degree $\Delta$ ($\beta_c = 0$, scalar contraction). Generalize Lemma 5.1 (`2026-3020`, pp. 18–20) by replacing `64` with an arbitrary group count $g_0 \ge 3$ and padding factor $\alpha_{\mathrm{pad}} > 1$.

**Lemma 2.0 (`[Proved]` — Elementary Mode-Count Lower Bound & 1-Level Optimality).**
1. *(Mode-count lower bound):* Suppose $\mathcal{Z}$ contains $K$ mode variables of each integer weight $w \ge 1$ and we enumerate all $\boldsymbol{\beta} \in \mathbb{Z}_{\ge 0}^{\mathcal{Z}}$ with $\sum_{Z \in \mathcal{Z}} w_Z \beta_Z < W$ ($W \gg K$). Then the number of mode vectors $N_{\mathrm{mode}}(K, W) = \sum_{n < W} p_K(n)$ satisfies:
   $$\log_2 N_{\mathrm{mode}}(K, W) \ge \frac{\pi}{\ln 2}\sqrt{\frac{2}{3} K W} \cdot (1 - o(1)) \approx 3.7007 \sqrt{K W} \cdot (1 - o(1)),$$
   and unconditionally (with zero $o(1)$ for all $W \ge 2K$), $\log_2 N_{\mathrm{mode}}(K, W) \ge 2\sqrt{2 KW} - O(\sqrt{W/K}\log K)$.
2. *(1-level crossover optimality):* Suppose each recursion level $j \ge 0$ shrinks $M_j \le \eta^j M$ ($\eta \in (0, 1)$), uses parameter $u_j \ge 1$ with cumulative coordinate count $a_d = \sum_{j=0}^d u_j$, and incurs mode log-cost $\ge C_{\mathrm{mode}} M_j / \sqrt{u_j}$. To achieve total log-cost $< M$ at recursion depth $d \ge 1$, the required cumulative parameter $a_{d-1} = \sum_{j=0}^{d-1} u_j$ is **strictly minimized at $d = 1$**:
   $$a_{d-1} > \frac{C_{\mathrm{mode}}^2 \left(\sum_{j=0}^{d-1} \eta^{2j/3}\right)^3}{(1 - \eta^d)^2} > \frac{C_{\mathrm{mode}}^2}{(1 - \eta)^2} \qquad (\forall d \ge 2,\; \forall \eta \in (0, 1)).$$

*Proof.*
(1) For the saddle-point lower bound, fix $\theta = \sqrt{\frac{\pi^2 K}{6W}} \ll 1$ and set $m_w = \lfloor K / (e^{\theta w} - 1) \rfloor$ for $w \ge 1$. Then $\sum_{w \ge 1} w m_w \le K \sum_{w \ge 1} \frac{w}{e^{\theta w}-1} \le \frac{\pi^2 K}{6\theta^2} = W$, so every choice of $\sum_{j=1}^K \beta_{w,j} = m_w$ ($w \ge 1$) is a valid tuple. By Stirling's bound $\ln \binom{m_w + K - 1}{K - 1} = K \ln(1 + m_w/K) + m_w \ln(1 + K/m_w) - O(\ln(m_w+K))$, summing over $w \ge 1$ gives
$$\ln N_{\mathrm{mode}}(K, W) \ge \sum_{w \ge 1} \left(K \ln\frac{1}{1 - e^{-\theta w}} + \frac{K\theta w}{e^{\theta w}-1}\right) - o(\sqrt{KW}) = \frac{\pi^2 K}{3\theta} - o(\sqrt{KW}) = \pi \sqrt{\frac{2}{3} K W}(1 - o(1)).$$
For the non-asymptotic bound, set $m_w = K$ for $1 \le w \le R := \lfloor \sqrt{2W/K} - 1\rfloor$; total weight is $K R(R+1)/2 < W$, and $\prod_{w=1}^R \binom{2K-1}{K} \ge \prod_{w=1}^R \frac{4^K}{4\sqrt{K}} = 2^{2KR - R\log_2(4\sqrt{K})}$.

(2) Total log-cost $< M$ requires $\sum_{j=0}^{d-1} \frac{C_{\mathrm{mode}}\eta^j}{\sqrt{u_j}} < 1 - \eta^d$. By Hölder's inequality with exponents $(3/2, 3)$,
$$\left(\sum_{j=0}^{d-1} \frac{\eta^j}{\sqrt{u_j}}\right)^{2/3} \left(\sum_{j=0}^{d-1} u_j\right)^{1/3} \ge \sum_{j=0}^{d-1} \eta^{2j/3} \implies a_{d-1} > \frac{C_{\mathrm{mode}}^2 (\sum_{j=0}^{d-1} \eta^{2j/3})^3}{(1 - \eta^d)^2}.$$
Since $\eta \in (0, 1)$, $\eta^{2j/3} \ge \eta^j$ (strict for $j \ge 1$), so $\sum_{j=0}^{d-1} \eta^{2j/3} > \sum_{j=0}^{d-1} \eta^j = \frac{1-\eta^d}{1-\eta} \ge 1$. Cubing the left-hand side and squaring the right-hand side gives $(\sum_{j=0}^{d-1} \eta^{2j/3})^3 > (\frac{1-\eta^d}{1-\eta})^2$, proving the strict inequality for all $d \ge 2$. $\square$

**Theorem 2.1 (`[Proved]` — Origin of Szeider's $2^{131071}$ & Exact Parameter Surgery on Lemma 5.1/5.2).**
1. *(Szeider's $2^{131071}$):* In `2026-3020` Lemma 5.2/5.3 (and OpenAI `[12]`), $\varepsilon = \frac{1}{128\cdot 1024} = 2^{-17}$ is chosen so $96\varepsilon = \frac{3}{4096} < 10^{-3}$. Starting the recursion ($d = 0$) requires $u_0 = \lfloor \varepsilon \lambda \rfloor \ge 1$, where $\lambda = \lceil \log_2 s \rceil$. This holds iff $\lceil \log_2 s \rceil \ge 2^{17} \iff s > 2^{131071}$ (and in Lemma 5.2 with $\rho = \lfloor \log_2(\beta/\bar{\Delta})\rfloor \le \frac{1}{10}\log_2 \beta$, $\beta \ge 2^{1{,}310{,}720}$). Below this threshold, $u_0 = 0$ forces immediate exhaustive search over $2^s$.
2. *(Exact `g_0` & `alpha_pad` surgery on Lemma 5.1):* With $g_0 \ge 3$ groups per coordinate, $D_{\mathrm{arr}} = g_0^{2a}$, and padding bound $X_\gamma^{\mathrm{pad}} \le \alpha_{\mathrm{pad}} M / D_{\mathrm{arr}}$ ($\alpha_{\mathrm{pad}} > 1$), the packing inequality is $\sqrt{2M\Delta} + L \le (\alpha_{\mathrm{pad}}-1)M/D_{\mathrm{arr}}$, forcing $M/\Delta \ge \frac{2 g_0^{4a}}{(\alpha_{\mathrm{pad}}-1)^2}$, and each child has $M_{\mathrm{child}}(g) \le \eta M$ with $\eta = \frac{2\alpha_{\mathrm{pad}}}{g_0} < 1$ (valid for all $g_0 > 2\alpha_{\mathrm{pad}}$, minimum $g_0 = 3$). Crucially, both $h_{\mathrm{mult}} \ge \lceil M/u \rceil$ (required for $\sum_{i=0}^{u-1} D_t q_t > M(2L-1)$) and the mode variable count $K_w = 2\alpha_{\mathrm{pad}} M / D_t$ are independent of $g_0$.
3. *(Tier-0 vs. Tier-1 crossover floors):*
   - *Unmodified Lemma 5.1 constants without $\varepsilon$-slack* ($g_0 = 64, \alpha_{\mathrm{pad}} = 3, h_{\mathrm{mult}} = 3M/u, c_{\mathrm{prec}} = 8, K_w = 6M/D_t$): $K_w W = 144 M^2/u \implies C_{\mathrm{mode}} = \frac{4\pi\sqrt{6}}{\ln 2} \approx 44.41$. By Lemma 2.0(2) ($\eta = 3/32$), $u_0 > (44.41 / (29/32))^2 \approx 2401$, giving $M/\Delta \ge 64^{4\cdot 2401} = 2^{57{,}624}$ (at $a_0 = u_0$) and $2^{115{,}248}$ (at $a_0 = 2u_0$).
   - *Optimal Tier-1 surgery* ($h_{\mathrm{mult}} = M/u$, exact tapered Hermite loss $c_{\mathrm{prec}} = 6$, $K_w = 2\alpha_{\mathrm{pad}} M/D_t$, $a_0 = u_0$): $K_w W = 12\alpha_{\mathrm{pad}} M^2/u \implies C_{\mathrm{mode}} = \frac{2\pi\sqrt{2}}{\ln 2}\sqrt{\alpha_{\mathrm{pad}}} \approx 12.819\sqrt{\alpha_{\mathrm{pad}}}$. Minimizing $4 \log_2(g_0) \cdot C_{\mathrm{mode}}^2 / (1 - 2\alpha_{\mathrm{pad}}/g_0)^2$ selects $\alpha_{\mathrm{pad}} \to 1^+$ and **$g_0^* = 12$** (where $\frac{\log_2 g_0}{(1-2/g_0)^2} = 5.162$, vs. $6.393$ at $g_0=64$ and $8.000$ at $g_0=4$), giving $u_0 \ge 237$ and
     $$\frac{M}{\Delta} \ge 12^{4 \cdot 237} \approx 2^{3{,}399} \qquad \big(M \ge 2^{13{,}596} \text{ for } \Delta = M^{3/4}\big),$$
     a **$38.5\times$ exponent reduction** from $2^{131071}$, yet still astronomically galactic.

**Theorem 2.2 (`[Proved]` — Absolute Structural Floor & `ECDLP` Cryptographic-Range Impossibility).**
*Consider ANY Cauchy–Hermite BTN contraction satisfying the structural invariants of Lemma 5.1: (i) $a_0 \ge u_0$ (necessary for $u_0$ distinct 2-adic valuations $v_2(t) < u_0$ inside $S_{a_0} = \{-2^{a_0},\dots,2^{a_0}-1\}$), (ii) combinatorial packet-packing $M \ge L D_{\mathrm{arr}} = 2^{a_0} g_0^{2a_0}$ (even assuming zero labeling variance and $\Delta = O(1)$), (iii) bare-minimum precision loss $c_{\mathrm{prec}} \ge 1$ ($W \ge M D_t / u_0$) and one-sided mode count $K_w \ge \alpha_{\mathrm{pad}} M / D_t$. Then:*
1. *(General BTN crossover against $2^M$):* $C_{\mathrm{mode}}^{\mathrm{abs}} = \frac{\pi}{\ln 2}\sqrt{\frac{2}{3}\alpha_{\mathrm{pad}}} \approx 3.7007\sqrt{\alpha_{\mathrm{pad}}}$. Minimizing $(1 + 2\log_2 g_0)\lceil (C_{\mathrm{mode}}^{\mathrm{abs}})^2 / (1-2/g_0)^2\rceil$ over $g_0 \ge 3$ achieves its global integer minimum at $g_0 = 12, u_0 = 20$ (with $g_0 = 14, u_0 = 19$ at $2^{163.7}$), enforcing:
   $$M \ge 2^{20} \cdot 12^{40} \approx 2^{163.4} > 1.3 \times 10^{49}$$
   *(and $M \ge 2^{94.7} > 3 \times 10^{28}$ via the zero-$o(1)$ binomial bound of Lemma 2.0(1)).*
2. *(Prime-field `ECDLP` crossover against $2^{b/2}$ Pollard-$\rho$):* For an `ECDLP` BTN with $M = c_{\mathrm{EC}} b$ edges, beating $2^{b/2}$ requires $C_{\mathrm{mode}} M / \sqrt{u_0} < b/2 \implies u_0 > 4 c_{\mathrm{EC}}^2 C_{\mathrm{mode}}^2$. At $b = 256$: Lemma 2.3's exact Schönhage–Strassen edge count ($J=256, L=8$) is $4d + 8L(J+1) = 17{,}472 \approx 68.25 d$ (max degree $2{,}056$, already $16\times$ tighter than the $1100(d+1)$ bound), beating 3-level Karatsuba ($\approx 103{,}000$ edges, $\Delta = O(1)$) and schoolbook ($\approx 196{,}608$ edges, $\Delta = O(1)$). Even at a wildly optimistic $c_{\mathrm{EC}} = 50$ (vs. actual $c_{\mathrm{EC}} > 10^3$), Tier 2 forces $u_0 > 136{,}950$ and $b_{\min}^* > 2^{10^6}$ (Tier 1: $b_{\min}^* > 2^{2 \cdot 10^7}$). Thus Cauchy–Hermite BTN contraction cannot beat Pollard-$\rho$ at any cryptographic bit-length ($b \le 4096$).

*Proof.* Every claim follows directly by substituting $K_w W \ge \alpha_{\mathrm{pad}} M^2 / u_0$ into Lemma 2.0(1)–(2): for $g_0 = 12$, $u_0 > 13.6949 / (5/6)^2 = 19.72 \implies u_0 \ge 20$, so $\log_2(2^{u_0} g_0^{2u_0}) = 20(1 + 2\log_2 12) = 163.40$; checking all $g_0 \in \{3,\dots,64\}$ confirms $163.40$ is the global integer minimum (at $g_0=14$: $u_0 \ge 19$, $19(1+2\log_2 14)=163.68$; at $g_0=11$: $u_0 \ge 21$, $166.30$; at $g_0=15$: $u_0 \ge 19$, $167.46$). For `ECDLP`, substituting $M = c_{\mathrm{EC}} b$ into $\frac{C_{\mathrm{mode}} M}{\sqrt{u_0}} < \frac{b}{2}$ yields $u_0 > 4 c_{\mathrm{EC}}^2 C_{\mathrm{mode}}^2$, and $b = M/c_{\mathrm{EC}} \ge (2 g_0^2)^{u_0}/c_{\mathrm{EC}}$ gives the stated exponents. $\square$

---

## 2. Exact Axiom Usage & Needed Assumptions

- **From `AXIOMS.md` (used strictly as black boxes):**
  - `E1(1)`–`E1(3)` (OpenAI Oct 2026 Cauchy–Hermite BTN contraction `Theorem 2.2`, Rudich–Rousseau deterministic factoring, `Akshima et al.` Las Vegas `ECDLP`, `Liu–Zhang–Ren` `2026-3020.pdf` Stages I–II and Section 5).
  - `T30.2`, `T31.4`, `T32.1`–`T32.3`, `T33.1`, `T33.4` (benchmark $L[1/3]$ / $L[1/2]$ complexities for `DH-2048`, `BN254`, `BLS12-381`, `CL-2048`, and `AI-GGM` $S T^2 = \tilde{\Omega}(p)$).
- **Unproved Conjectures Required:**
  - Theorem 1.1 and Theorems 2.1–2.2 are **100% unconditional** relative to the stated Cauchy–Hermite algorithm structure (and `E1` for the upper-bound comparison).
  - Theorem 1.2 is **conditional solely on `E1(1)`** (zero randomness, zero GRH, zero smoothness heuristics).

---

## 3. Exact Bottleneck / Surviving Frontier

- **Exact Mathematical Wall Behind the Galactic Floor:** The galactic floor of Cauchy–Hermite BTN contraction is **not** an artifact of loose constants ($\varepsilon = 2^{-17}$ or $g_0 = 64$). It is driven by an **exponential feedback loop** between two structural mechanisms:
  1. The $K$-color partition mode count $\exp\!\big(\pi\sqrt{\frac{2}{3} K W}\big)$ puts $\sqrt{u_0}$ in the denominator, forcing $u_0 \ge \Omega(C_{\mathrm{mode}}^2) \ge 20$ just to beat $2^M$ (and $u_0 \ge \Omega(c_{\mathrm{EC}}^2 C_{\mathrm{mode}}^2)$ to beat $2^{b/2}$).
  2. Supporting $u_0$ distinct 2-adic valuation layers inside $S_{a_0} = \{-2^{a_0},\dots,2^{a_0}-1\}$ forces $a_0 \ge u_0$, which enters **exponentially** into the label-pair arrangement count $D_{\mathrm{arr}} = g_0^{2 a_0} \ge 12^{2 u_0}$, forcing $M \ge 2^{a_0} g_0^{2a_0} \ge 2^{163.4}$.
- **Surviving Frontier:** Breaking the galactic floor into cryptographic range ($b \le 4096$) cannot come from tuning parameters inside Cauchy–Hermite packet-packing; it would require a **structurally different** contraction/counting mechanism that avoids the $g_0^{2 u_0}$ label-pair explosion (e.g., auditing Anthropic's Oct 2026 $2^{o(n)}$ 3-SAT algorithm `[3]` / Kaarelson `[8]`, or finding a polynomial-in-$u_0$ separator instead of $g_0^{2 u_0}$). Conversely, **asymptotically**, Theorem 1.2 shows that combining `E1` with $S = \tilde{O}(p^{1/m})$ preprocessing already achieves deterministic $2^{O(b/\sqrt{\log b})}$ online `ECDLP`—matching Rudich–Rousseau factoring.

---

## 4. Red-Team Self-Check

- **Relativization / `AI-GGM` Consistency:** Theorem 1.2 breaks the `AI-GGM` bound $S \cdot T^2 = \tilde{\Omega}(p)$ (`T32.2`) legitimately because `E1(1)` is a **non-generic, white-box** algorithm exploiting the explicit $\mathbb{F}_p$-arithmetic BTN of $E(\mathbb{F}_p)$ (non-relativizing with respect to a generic group oracle).
- **Promise-Gap / Parsimony Legality:** In Theorem 1.2, every online BTN call is a parsimonious $\{0,1\}$-valued exact counting query ($\ell = 1, P_0 = e_{\mathrm{net}}+1$) with $\Delta_{\mathrm{net}} = O(b^{3/4}) \le s_{\mathrm{BTN}}^{9/10}$—zero promise-gap violations and zero lookup-arity violations.
- **Simple-Graph Variance & Non-Asymptotic Mode-Count Check:** We explicitly audited the best-case simple-graph variance ($\mathbb{E}[\Psi] \le M + 2M\Delta/g_0^a$, which still hits the $M \ge L D_{\mathrm{arr}}$ combinatorial floor) AND verified that our Hardy–Ramanujan lower bound ($M \ge 2^{163.4}$) is backed by an elementary, zero-$o(1)$ binomial lower bound ($M \ge 2^{94.7}$).
- **Double-Check on `2026-3020` Stage I for Arbitrary $m \ge 2$:** Verified against `2026-3020.pdf` pp. 11–14: $q_* = \max\{4096m, \lceil(16 g_{\mathrm{ord}})^{1/m}\rceil\}$ requires only $g_{\mathrm{ord}} \ge 64$ and $n \ge 4096m$, so Theorem 3.1 holds verbatim for all constant $m \ge 2$ and all $m = \Theta((\log b)^\gamma)$.

---

## 5. External Theorems Cited

- **Hardy–Ramanujan / Meinardus Asymptotics for $K$-Color Partitions:** Bypassed via our self-contained 5-line Stirling/binomial lower bound in Lemma 2.0(1).
- **Karatsuba (1962):** 3-level recursive integer multiplication for the $b = 256$ gadget comparison in Theorem 2.2(2).
- **Szeider (Oct 27, 2026, Zenodo `10.5281/zenodo.23688832`):** Cited in `2026-3020.pdf` `[22]` for the unoptimized $2^{131071}$ exhaustive-search threshold.

---

## 6. Recommended Next Dispatches

1. **Galactic-Floor Audit of Anthropic's Oct 2026 3-SAT Algorithm (`[3]`) & Kaarelson's `ECDLP` (`[8]`):** Determine whether Anthropic's $2^{o(n)}$ 3-SAT/counting mechanism avoids the $g_0^{2 u_0}$ label-pair explosion of Cauchy–Hermite contraction, or whether it hits an analogous structural galactic floor.
2. **Eliminating $g_0^{2a}$ via Sparse/Adaptive Packet Partitioning:** Test whether replacing uniform $[g_0]^a$-labeling with a non-uniform or treewidth-guided partition can reduce $D_{\mathrm{arr}}$ from $g_0^{2u_0}$ to $\mathrm{poly}(u_0)$—or prove a matching lower bound showing that 2-adic cross-group decoupling inherently requires $2^{\Omega(u_0)}$ label classes.
3. **Extending Preprocessed `E1` (`Theorem 1.2`) to `L1` Module Lattices / `Rank-2 NTRU`:** Check whether `E1(1)` on a bounded-norm $2m$-sum lattice BTN (with $S = 2^{O(n/m)}$ precomputed short vectors) beats $2^{0.2925 n}$ BDGL asymptotically on `Module-SVP` / `NTRU`, and compute its exact crossover dimension $n^*$.
