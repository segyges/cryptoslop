# Branch 114 — SCRATCH.md
## Initial Framework & Three-Theorem Outline

### Mission Overview
1. **Theorem 1 (Sub-Critical Percolation & Global-Minimum Irreducibility Law + Tightening vs. `FAST-KILL` under $T_{\mathrm{pre}} \le 2^{120.0}$ Bit-Ops):**
   - Rigorous convexity / unimodality proof that in **both** number-field/class-group index calculus ($T_{\mathrm{pre}}(B) = T_{\mathrm{sieve}}(B) + T_{\mathrm{LA}}(B) = B/\rho(u(B)) + C_{\mathrm{LA}} B^2$) and algebraic-curve decomposition ($T_{\mathrm{pre}}(S) \ge \Omega(S (|\mathcal{V}|/S)^k)$ for `0-LP`/`1-LP` and Erdős–Rényi 2-core giant-component percolation threshold $\overline{d}(E) > 1$ for `2-LP` at $k \ge 2$), $T_{\mathrm{pre}}(S)$ possesses a **strict global minimum** $T_{\mathrm{pre}}^{\min} > 0$ over **all** factor-base sizes $S \ge 1$.
   - Crucially: shrinking $S < S^*$ does **NOT** make Phase 1 cheaper! In index calculus, shrinking $B < B_{\mathrm{core}}^*$ increases $u = \frac{\ln N_{\mathrm{norm}}}{\ln B}$ with $-\frac{d}{d\ln B}\ln(B/\rho(u)) = u\frac{\xi(u)}{\ln B} - 1 > 0$ ($\kappa(b^*) \approx 1.6\text{–}2.1 > 1$), so $T_{\mathrm{sieve}}(B)$ **explodes** as $B$ shrinks! In curve decomposition ($k \ge 2$), shrinking $S < |\mathcal{V}|$ causes interval-filtered split probability $(S/|\mathcal{V}|)^k$ to collapse faster than $S$, so $S(|\mathcal{V}|/S)^k = |\mathcal{V}|^k / S^{k-1}$ **strictly increases** as $S$ shrinks (`k=2` on `Kum1271`/`FourQ`: $p^2/S \ge 2p$), while unfiltered `2-LP` walks of length $E$ on $|\mathcal{V}|$ vertices have average degree $2E/|\mathcal{V}| < 1$ whenever $E < |\mathcal{V}|/2$, forming a sub-critical Erdős–Rényi forest with $O(\log|\mathcal{V}|)$-size components and **zero** giant 2-core!
   - Check every borderline scheme in `[2^{120}, 2^{135}]` (`RSA-3072` [$2^{121.4}$], `m=4` Edwards $K_4$ [$2^{122.0}$], `DSA-3072` [$2^{123.0}$], `VDF-1827` [$2^{123.4}$], `BW6-761` [$2^{123.5}$], `MODP-3072` [$2^{124.0}$], `BW12-372` [$2^{124.8}$], `BLS12-381` [$2^{125.5}$], `KSS16-330` [$2^{125.7}$], `VDF-2048` [$2^{131.9}$], plus Bucket Factories from `103`/`107`/`109`!) to determine which genuinely tighten to $\le 2^{120.0}$ bit-ops vs. which are locked $> 2^{120.0}$ (`FAST-KILL`).

2. **Theorem 2 (Definitive Audited Cross-Cryptosystem Two-Phase Master Table at $T_{\mathrm{pre}} \le 2^{120.0}$ Bit-Ops):**
   - Exact numbers for every surviving scheme: `(1-Shot Floor, Max S Achieved at T_pre <= 2^{120.0}, Online T_on at M=1, Online T_on/M at M=2^{20}, Net Gain vs 1-Shot)`.
   - Compute exact $S_{\max}(2^{120})$ via `104` Thm 1.3 (`NFS`/`SexTNFS`), `106` Thm 2.1 (`Cl(Δ)`), `103`/`107` (`RSA`/`MODP` Bucket Factory truncated to $T_{\mathrm{pre}} \le 2^{120}$!), `109` (`TNFS` Family Bucket Factory truncated to $T_{\mathrm{pre}} \le 2^{120}$!), and `105`/`110` (`ECDLP` / Quad-Base $g_0=2$).

3. **Theorem 3 (Crushing `108` Thm 3.1(2)'s `ZFC`-Unconditional Non-Uniform Pairing Constant from `105` to `O(1)`):**
   - Rigorous `ZFC` proof (zero `G1`, zero heuristics) for fixed-tower $\mathbb{F}_{p^k}^*$ (`BN254`, `BLS12-381`, full-box canonical lifts $\alpha \in [0, p)^k \setminus \{0\} \subset \mathcal{O}_{K_0}$).
   - Examine `Krause (1990)` / Tenenbaum–Selberg–Delange subset smoothness over completely-split `ECM`-friendly primes in fixed Galois closure $\widetilde{K}_0/\mathbb{Q}$, AND verify whether norm distribution + Deuring/Bombieri–Vinogradov (`Lenstra 1987` / `Pomerance 1987`) gives $3^{1/3} \approx 1.4422$ (1-stage `ECM`) and $(4/3)^{1/3} \approx 1.10064$ (continuous early-abort `ECM`) — or check exact $\theta_0$ of full-box $[0, p)^k$ (`|N_{K_0/\mathbb{Q}}(\alpha)| \lesssim p^k = Q \implies \theta_0 = 1` vs. rational reconstruction `|N| \lesssim Q^{1/2}`!). WAIT A SECOND — CHECK FULL-BOX vs. HALF-BOX RATIONAL RECONSTRUCTION IN `ZFC`!

---

## Section 1 Detailed Derivations: Theorem 1 (Irreducible Global Minimum & Sub-Critical Percolation `FAST-KILL` Law + Complete Waves 18–20 Audit)

### 1.1 Proof of Universal Global-Minimum Irreducibility $T_{\mathrm{pre}}(S) \ge T_{\mathrm{pre}}^{\min}$ Across All $S \ge 1$

#### Part A: Number-Field & Class-Group Index Calculus (`NFS`, `SexTNFS`, `Cl(Δ)`)
Let $\mathcal{F}(B)$ ($B = 2^b$) be the factor base of prime ideals of norm $\le B$, with cardinality $t(b) = \frac{2^b}{b\ln 2 \cdot c_{\mathrm{Gal}}}$ ($c_{\mathrm{Gal}} = a_{\mathrm{Gal}}$ in `NFS`/`SexTNFS`; $c_{\mathrm{Gal}} = 2$ in `Cl(Δ)`).
1. **Strict Monotonicity Below $b^*$ (`Shrinking S < S* Increases T_pre`):**
   For any $b > 0$, resolving a full-rank logarithm basis (or $\ge (1-\varepsilon)t(b)$-dimensional relation subspace required so an online smooth relation of $\approx u \ge 8$ primes lands in the span w.p. $\ge (1-\varepsilon)^u$) via sieving + sparse `LA` satisfies:
   $$T_{\mathrm{pre}}(b) \;\ge\; T_{\mathrm{sieve}}(b) + T_{\mathrm{LA}}(b),$$
   where $\log_2 T_{\mathrm{LA}}(b) = 2\log_2 t(b) + c_{\mathrm{LA}} = 2b - 2\log_2 b + \mathrm{const}$ has positive slope $\frac{d}{db}\log_2 T_{\mathrm{LA}}(b) = 2 - \frac{2}{b\ln 2} > 1.9$ for $b \ge 30$, and
   $$\log_2 T_{\mathrm{sieve}}(b) = \log_2 t(b) + \sum_{j} f(u_j(b)) + c_{\mathrm{sieve}}, \qquad f(u) := -\log_2 \rho(u), \quad u_j(b) = \frac{M_j(b)}{b}.$$
   By De Bruijn's saddle-point theorem ($e^{\xi(u)} - 1 = u\xi(u)$ for $u > 1$), $f'(u) = s(u) = \frac{\xi(u)}{\ln 2}(1 + O(1/(u\xi)))$ is positive and strictly increasing ($f''(u) = \frac{\xi'(u)}{\ln 2}(1 + o(1)) > 0$ since $\xi'(u) = \frac{\xi}{e^\xi - 1 - u} > 0$).
   Differentiating $\log_2 T_{\mathrm{sieve}}(b)$ with respect to $b$:
   $$\frac{d}{db}\log_2 T_{\mathrm{sieve}}(b) = 1 - \frac{1}{b\ln 2} - \kappa_{\mathrm{tot}}(b), \qquad \kappa_{\mathrm{tot}}(b) := -\frac{d}{db}\sum_j f(u_j(b)) = \sum_j s(u_j(b))\left(\frac{u_j(b)}{b} - \frac{M_j'(b)}{b}\right).$$
   In both `Cl(Δ)` ($M'(b) = 0 \implies \kappa(b) = \frac{u(b)s(u(b))}{b}$) and `NFS`/`SexTNFS` (where self-consistent box feedback $M_j'(b)$ obeys `70` Thm 1.2 / `71` Thm 1.2), $\kappa_{\mathrm{tot}}(b)$ is strictly decreasing in $b$.
   At the 1-shot global optimum $b^*$ minimizing $T_{\mathrm{sieve}}(b) + T_{\mathrm{LA}}(b)$:
   $$0 = \frac{d}{db}\bigl(T_{\mathrm{sieve}}(b) + T_{\mathrm{LA}}(b)\bigr)\Big|_{b^*} \implies \frac{d}{db}\log_2 T_{\mathrm{sieve}}(b^*) = -\frac{T_{\mathrm{LA}}(b^*)}{T_{\mathrm{sieve}}(b^*)}\left(2 - \frac{2}{b^*\ln 2}\right) < 0,$$
   so $\kappa_{\mathrm{tot}}(b^*) > 1 - \frac{1}{b^*\ln 2}$ (concretely $\kappa_{\mathrm{tot}}(b^*) \in [1.55, 2.85]$ across all `2048–8192`b `NFS`, `Pairings`, and `Cl(Δ)`).
   For **every** $b < b^*$, $\kappa_{\mathrm{tot}}(b) > \kappa_{\mathrm{tot}}(b^*) \implies \frac{d}{db}\log_2 T_{\mathrm{sieve}}(b) < \frac{d}{db}\log_2 T_{\mathrm{sieve}}(b^*) < 0$, so $T_{\mathrm{sieve}}(b)$ is **strictly decreasing on $(0, b^*]$** (blowing up to $\ge |\Delta|^{1/2}$ or $Q^{\theta_0}$ as $b \to 1$), while $T_{\mathrm{LA}}(b)$ is **strictly increasing on $[b^*, \infty)$**. By strict convexity of $2^{g_1(b)} + 2^{g_2(b)}$, $b^*$ is the **unique global minimizer** of $T_{\mathrm{sieve}}(b) + T_{\mathrm{LA}}(b)$ over all $b > 0$!
   And for heavy storage $S = t(b_S) > t(b^*)$, `104` Thm 1.3 and `106` Thm 2.1 replace `LA` above $b^*$ with triangular shell bootstrapping, giving the exact global Phase-1 envelope:
   $$T_{\mathrm{pre}}(S) = \begin{cases} T_{\mathrm{sieve}}(b_S) + T_{\mathrm{LA}}(b_S) > T_{\mathrm{pre}}^{\mathrm{core}} & \text{if } S < S_{\mathrm{core}}^* = t(b^*), \\ \max\!\bigl(T_{\mathrm{pre}}^{\mathrm{core}},\; T_{\mathrm{boot}}(S)\bigr) \ge T_{\mathrm{pre}}^{\mathrm{core}} & \text{if } S \ge S_{\mathrm{core}}^*. \end{cases}$$
   In particular, **$\min_{S \ge 1} T_{\mathrm{pre}}(S) = T_{\mathrm{pre}}^{\mathrm{core}}$ identically**!

2. **Sub-Critical Percolation Seal on Partial / Early-Stopped Phase 1 ($T_{\mathrm{pre}} < T_{\mathrm{pre}}^{\mathrm{core}}$):**
   Could Phase 1 fix $b^*$ (or any $b$) and simply stop early after $T_{\mathrm{pre}} < T_{\mathrm{pre}}^{\mathrm{core}}$ bit-ops with $R < t(b)$ relations, solving only a partial subspace $W \subset \mathbb{F}_r^{t(b)}$ of codimension $\delta \, t(b)$?
   - **No (`Subspace Annihilation Wall`):** Any online Stage-1/Stage-2 smooth target relation factors into $m \approx u \ge 7$ prime ideals $\mathfrak{p}_1, \dots, \mathfrak{p}_m \in \mathcal{F}(B)$. Knowing virtual logs only on a proper subspace $W \subset \mathbb{F}_r^{t(b)}$ generated by $R$ random smooth relations leaves any prime ideal $\mathfrak{p}_i$ outside the 2-core completely unconstrained! By `CGPT12` (`R1.2`), below the 2-core percolation threshold $R < c_{\mathrm{crit}} t(b)$, singleton pruning deletes $1 - o(1)$ of rows, leaving $\dim(W_{\mathrm{known}}) = o(t(b))$ (or at $R = \eta \, t(b)$ with $\eta < 1$ even with 0-LP, at least $(1-\eta)t(b)$ factor-base primes have unknown logs, so an online $m$-prime relation lands entirely inside the resolved subset w.p. $\le \eta^m$; if $T_{\mathrm{pre}} = 2^{120}$ vs $T_{\mathrm{pre}}^{\mathrm{core}} = 2^{125.5}$ on `BLS12-381`, $\eta \le 2^{-5.5}$ at $b^*$, so $\eta^8 \le 2^{-44}$ — requiring $2^{44}\times$ more online Stage-1 work, pushing $T_{\mathrm{on}} = 2^{78.3 + 44} = 2^{122.3} > 2^{120}$, AND in fact `LA` at $b^*=61.2$ ALREADY costs $T_{\mathrm{LA}}(61.2) = 2^{124.2} > 2^{120}$ even if 0-LP relations were FREE!!).
   - **CRITICAL CHECK ON THAT LAST POINT (`Partial Subset S_sub of F(b)`!!):**
     Wait — STOP AND CHECK THAT!! What if at $b = 58.0$ (so $T_{\mathrm{LA}}(58.0) < 2^{120}$!), Phase 1 only resolves the **SMALLEST** primes, NO that's just $b' = 58.0$, where $T_{\mathrm{sieve}}(58.0) > T_{\mathrm{sieve}}(61.2) = 2^{124.2} > 2^{120}$! What if Phase 1 picks a random density-$\eta$ subset of $\mathcal{F}(b)$? Every prime $\mathfrak{p} \notin \mathcal{S}$ dividing a relation makes that relation unusable (`0-LP` over $\mathcal{S}$ has split probability $\eta^u \rho(u)$, so collecting $\eta t(b)$ relations takes $\frac{\eta t(b)}{\eta^u \rho(u)} = \eta^{-(u-1)} \frac{t(b)}{\rho(u)} \gg \frac{t(b)}{\rho(u)}$ since $u > 1$ and $\eta < 1$!!)!
     **BINGO!!** Sub-sampling $\mathcal{S} \subset \mathcal{F}(b)$ of density $\eta \in (0, 1)$ multiplies Phase-1 relation collection by **$\eta^{-(u-1)} > 1$**!

#### Part B: Algebraic-Curve Decomposition (`k >= 2`: `FourQ`, `GLS254`, `Kum1271`, `Edwards`, `GHS`)
Let $|\mathcal{V}|$ be the full rational-orbit factor base, $k \ge 2$ the decomposition valency, $p_{\mathrm{split}} \le \frac{1}{k!}$ the full-$\mathcal{V}$ split probability, and $C_{\mathrm{dec}}$ the bit-ops per trial:
1. **Restricted Factor Base $\mathcal{B} \subseteq \mathcal{V}$ of ANY size $S = |\mathcal{B}| \in [1, |\mathcal{V}|]$ (`0-LP`):**
   A random split lands in $\mathcal{B}^k$ w.p. $(S/|\mathcal{V}|)^k$, so collecting $S$ relations on $\mathcal{B}$ requires:
   $$T_{\mathrm{pre}}^{\text{0-LP}}(S) \;\ge\; \frac{S}{p_{\mathrm{split}}(S/|\mathcal{V}|)^k}\,C_{\mathrm{dec}} \;=\; \frac{|\mathcal{V}|^k\, C_{\mathrm{dec}}}{p_{\mathrm{split}}\, S^{k-1}} \;\ge\; \frac{|\mathcal{V}|\, C_{\mathrm{dec}}}{p_{\mathrm{split}}} \qquad (\forall\, S \in [1, |\mathcal{V}|],\; \forall\, k \ge 2)!!$$
   Because $k - 1 \ge 1$, $T_{\mathrm{pre}}^{\text{0-LP}}(S) \propto S^{-(k-1)}$ is **monotonically decreasing in $S$**: shrinking $S$ strictly **increases** $T_{\mathrm{pre}}^{\text{0-LP}}(S)$!
2. **Unfiltered `2-LP` Random Graph / Hypergraph on $\mathcal{V}$:**
   - **For $k = 2$ (`Kum1271` $g=2$, `FourQ` $m=2$, `GLS254` $m=2$):** Every split produces a weight-2 edge on $\mathcal{V}$. After $K$ trials ($E = p_{\mathrm{split}} K$ edges), the random graph $G(|\mathcal{V}|, E)$ has average degree $\overline{d} = \frac{2E}{|\mathcal{V}|}$. Whenever $T_{\mathrm{pre}} \le \frac{1-\varepsilon}{2 p_{\mathrm{split}}}|\mathcal{V}|\,C_{\mathrm{dec}}$, we have $\overline{d} \le 1 - \varepsilon < 1$: by Erdős–Rényi percolation, the 2-core has size $O(\varepsilon^{-1}\log|\mathcal{V}|)$ ($o(|\mathcal{V}|)$ vertices resolved; at $T_{\mathrm{pre}} = 2^{120}$ on `Kum1271`, $E \le 2^{100.14}$ on $|\mathcal{V}| = 2^{126.0}$ gives $\overline{d} = 2^{-24.86}$ and expected total cycles $\le \frac{\overline{d}^2}{4} = 2^{-51.7} \ll 1$: **literally 0 cycles w.p. $1 - 2^{-51.7}$**!).
   - **For $k \ge 3$ (`m=3,4,5,6` Semaev / Edwards $D_r, K_r$):** `2-LP` with core $B = |\mathcal{B}|$ and large primes $L' = |\mathcal{V}| - B$ generates `2-LP` edges w.p. $p_2(B) \le \binom{k}{2} p_{\mathrm{split}} (B/|\mathcal{V}|)^{k-2}$. Reaching $\overline{d}_{\mathrm{LP}} = \frac{2 K p_2(B)}{L'} \ge 1$ plus core `BW` `LA` ($C_{\mathrm{LA}} B^2$) enforces the strictly convex lower bound:
     $$T_{\mathrm{pre}}^{\text{2-LP}}(B) \;\ge\; A\, B^{-(k-2)} + C_{\mathrm{LA}}\, B^2 \;\ge\; \frac{k}{k-2}\left(\frac{k-2}{2}\right)^{2/k} A^{2/k} C_{\mathrm{LA}}^{1 - 2/k} \qquad (k \ge 3),$$
     with unique global minimum at $B^* = \left(\frac{(k-2)A}{2 C_{\mathrm{LA}}}\right)^{1/k}$!
3. **Generic `vOW` / `AI-GGM` Distinguished-Point Walks (`104` Thm 1.2):**
   In any group of prime order $r$ with $u$ rational automorphisms and step cost $C_{\mathrm{step}}$, generating $S \ge 1$ DP collisions requires $T_{\mathrm{pre}}^{\mathrm{DP}}(S) = 2\sqrt{\frac{S r}{u}}\,C_{\mathrm{step}} \ge 2\sqrt{\frac{r}{u}}\,C_{\mathrm{step}}$ ($S \ge 1$). For every 253–256-bit group (`secp256k1`, `P-256`, `BN254`, `BLS12-381`, `BLS24-315`, `DSA-2048/3072`, `FourQ`, `Kum1271`), $2\sqrt{r/u}\,C_{\mathrm{step}} \in [2^{136.0}, 2^{142.3}] \gg 2^{120.0}$: in $2^{120.0}$ bit-ops, **$S = 0$ collisions** occur, and storing a collisionless $W$-step trail ($W = 2^{120}/C_{\mathrm{step}} \le 2^{108.6}$) leaves online walk cost $\frac{r/u}{W}C_{\mathrm{step}} \ge 2^{146}$ bit-ops (`slower` than 1-shot Pollard-$\rho$!).

---

### 1.2 Exact Tightening Breakthroughs Inside $T_{\mathrm{pre}} \le 2^{120.0}$ Bit-Ops!

1. **Tightening #1 — Partial-Bucket `TNFS` Family Factories (`109` Tightened from $2^{129\text{–}130} \to \mathbf{2^{120.0}}$!):**
   In `109` Table 1, Fresh-Curve Family Bucket Factories for **`BN-254`** ($T_{\mathrm{pre}}^{\mathrm{idx}} = 2^{129.5}$, $T_{\mathrm{on}} = 2^{91.4}$) and **`BW6-633`** ($T_{\mathrm{pre}}^{\mathrm{idx}} = 2^{129.0}$, $T_{\mathrm{on}} = 2^{88.6}$) exceeded $2^{120.0}$ **solely** because `109` used full pre-indexing $b_{\mathrm{idx}} = b^* - 6 \approx 38$ across an $R=16$ cover!
   - By `103` Thm 1.1's continuous partial-indexing curve (`107` Dispatch #2), Phase-1 Side-$f$ pre-sieving on `BN-254` ($b = 45.8$, $\log_2|\mathcal{L}_f| = 83.2$, $S_{\mathrm{box}} = 2^{101.2}$) costs only $T_{\mathrm{sieve},f}^{\mathrm{pre}} = 2^{106.0}$ ($R=1$ canonical Family A2 class; $2^{109.0}$ for $R=8$), leaving $2^{119.9}$ bit-ops to pre-index primes up to **$B_{\mathrm{idx}} = 2^{29.5}$** ($\pi(B_{\mathrm{idx}}) = 2^{24.7}$, $2^{12.0}$ bit-ops/pair)! Coupled with 1-stage L1 EA-Bernstein on $(2^{29.5}, 2^{39.8}]$ ($P_{\mathrm{surv}} \approx 2^{-9.5}$, $c_{\mathrm{eff}} \approx 2^{7.5}$ bit-ops/entry), fresh-curve `BN-254` online setup hits **$2^{94.1}$ bit-ops (`-7.0` bits vs 1-shot $2^{101.1}$!)** at $R=1$ (**$2^{95.3}$, `-5.8`b** at $R=8$) strictly inside **$T_{\mathrm{pre}} = 2^{120.0}$ bit-ops**!
   - Similarly on **`BW6-633`** ($b = 45.0, \log_2|\mathcal{L}_f| = 80.5, B_{\mathrm{idx}} = 2^{32.5}$), partial-bucket pre-indexing fits inside **$T_{\mathrm{pre}} = 2^{120.0}$ bit-ops** and crushes fresh-curve setup from $2^{102.4}$ to **$2^{91.8}$ bit-ops (`-10.6` bits)**! And **`BW6-509`** full-bucket ALREADY fits at **$T_{\mathrm{pre}} = 2^{112.5} \le 2^{120.0} \implies T_{\mathrm{on}} = 2^{77.5}$ (`-12.3` bits)**!
   - Conversely, on `RSA-2048`/`DSA-2048`/`MODP-2048`, $|\mathcal{L}_0| \ge 2^{90.75}$ restricts $T_{\mathrm{pre}} \le 2^{120.0}$ to $B_{\mathrm{idx}} \le 2^{20.5}$ (`Z = 0.90\sigma`, `107` Red-Team #3), blowing up Stage-2 Bernstein to $2^{15.0}$/entry ($T_{\mathrm{on}} = 2^{105.8} > 2^{98.7}$ at $M=1$, and `Un-Idx \mathcal{L}_0` at $T_{\mathrm{pre}} = 2^{114.0}$ gets $0.0$b at $M=2^{20}$ and only $-1.5$b $< 5$b at $M=2^{36}$), while all $n \ge 3072$ Factories have $T_{\mathrm{pre}} > T_{\mathrm{1\text{-}shot}} > 2^{121.4}$ (`FAST-KILL`!).

2. **Tightening #2 — Expanding Fixed-Group Advice $S \to S_{\max}(2^{120.0})$ Inside the $2^{120.0}$ Cap (`104` Thm 1.3 & `106` Thm 2.1):**
   Instead of stopping at $S_{\mathrm{core}}^* \in [2^{37}, 2^{56}]$, every surviving fixed-group scheme uses its slack between $T_{\mathrm{pre}}^{\mathrm{core}} \in [2^{88.4}, 2^{114.4}]$ and $2^{120.0}$ to run **Zero-`LA` Triangular Shell Bootstrapping** (`104` Thm 1.3; `106` Thm 2.1) all the way up to $S_{\max}(2^{120.0})$!
   Let's compute the **exact** $S_{\max}(2^{120.0})$ for every surviving scheme from `104` Table 2 and `106` Table 2:
   - In `104` Table 2 (`NFS` / `SexTNFS`):
     - At $S = 2^{100}$: `MODP-2048`, `DSA-2048`, `BN254` have $\log_2 T_{\mathrm{pre}}(2^{100}) = 114.5$; `MNT4-753` has $115.5$; `BW6-633` has $116.0$.
     - Slope $\frac{d\log_2 T_{\mathrm{pre}}}{d\log_2 S}$ on $[2^{100}, 2^{128}]$ from `104` Table 2:
       - `MODP-2048`, `DSA-2048`, `BN254`: $(140.5 - 114.5) / 28 = 26.0 / 28 = 0.9286$? Wait: $\log_2(S \cdot N_{\mathrm{step}}(S))$ grows slightly faster than $1.0$: $114.5 \to 140.5$ over $+28$ bits of $S$ is $+26.0$ bits (because $N_{\mathrm{step}}(S)$ *shrinks* slightly as $\gamma$ rises toward $1$!). Check: $114.5 + 0.929(\log_2 S - 100) = 120.0 \implies \log_2 S - 100 = \frac{5.5}{0.929} = 5.92 \implies \mathbf{S_{\max}(2^{120}) = 2^{105.9}}$ for `DSA-2048`, `MODP-2048`, `BN254`!
       - `MNT4-753`: $115.5 \to 140.8$ ($0.904$/bit): $100 + \frac{4.5}{0.904} = \mathbf{2^{105.0}}$!
       - `BW6-633`: $116.0 \to 141.5$ ($0.911$/bit): $100 + \frac{4.0}{0.911} = \mathbf{2^{104.4}}$!
       - `BW6-509` (`97`: core $2^{89.8}$, $\log_2 Q = 3054$): $\mathbf{S_{\max}(2^{120}) = 2^{106.2}}$!
       - `SNFS-2048` (`56`: core $2^{85.4}$): $\mathbf{S_{\max}(2^{120}) = 2^{107.5}}$!
   - In `106` Table 2 (`CL-2048` & `VDF` with $n_K \le 1742$):
     - **`CL-2048` ($n_q = 512 \implies n_K = 1024$):** At $S = 2^{80}$, $T_{\mathrm{pre}} = 2^{114.5}$; at $S = 2^{100}$, $T_{\mathrm{pre}} = 2^{131.6}$ (slope $17.1/20 = 0.855$/bit). Setting $114.5 + 0.855(\log_2 S - 80) = 120.0 \implies \log_2 S = 80 + 6.43 = \mathbf{86.4}$ ($S_{\max} = \mathbf{2^{86.4}}$, $b_S = 93.4$)!
       Compute $T_{\mathrm{on}}$ at $S = 2^{86.4}$ (`CL-2048` $n_q=512$):
       - $M = 1$ (`106` Table 2 interpolates $40.0$ at $2^{80}$ to $39.4$ at $2^{100}$): **$2^{39.8}$ bit-ops** (`-48.6`b vs 1-shot $2^{88.4}$)!
       - $M = 2^{20}$ (`110` Thm 3 Table interpolates $36.9$ at $2^{80}$ to $36.2$ at $2^{100}$): **$2^{36.7}$ bit-ops/target** (**`-51.7`b vs 1-shot, and `-1.8`b BELOW the infinite-$S$ $M=1$ plateau $2^{38.5}$**!!)!
     - **`CL-2048` ($n_q = 384 \implies n_K = 1280$):** At $S = 2^{80}$, $T_{\mathrm{pre}} = 2^{115.8}$; at $S = 2^{100}$, $T_{\mathrm{pre}} = 2^{135.2}$ (slope $0.970$/bit). Setting $115.8 + 0.97(\log_2 S - 80) = 120.0 \implies \mathbf{S_{\max} = 2^{84.3}}$ ($b_S = 91.3$)!
       - $M = 1$: **$2^{43.1}$ bit-ops** (`-57.4`b vs 1-shot $2^{100.5}$)!
       - $M = 2^{20}$ (`110` Thm 3): **$2^{40.0}$ bit-ops/target** (**`-60.5`b vs 1-shot, and `-1.0`b BELOW the $M=1$ plateau $2^{41.0}$**!!)!
     - **`CL-2048` ($n_q = 256 \implies n_K = 1536$):** At $S = 2^{80}$, $T_{\mathrm{pre}} = 2^{116.2}$; at $S = 2^{100}$, $T_{\mathrm{pre}} = 2^{136.5}$ (slope $1.015$/bit). Setting $116.2 + 1.015(\log_2 S - 80) = 120.0 \implies \mathbf{S_{\max} = 2^{83.7}}$ ($b_S = 90.7$)!
       - $M = 1$: **$2^{47.6}$ bit-ops** (`-64.1`b vs 1-shot $2^{111.7}$)!
       - $M = 2^{20}$ (`110` Thm 3: `43.3` at $2^{80}$, `41.6` at $2^{100}$): **$2^{42.9}$ bit-ops/target** (**`-68.8`b vs 1-shot, and `-0.5`b BELOW the $M=1$ plateau $2^{43.4}$**!!)!
   - In `105` & `110` (`Extension ECDLP` & `Quad-Base Genus-2 Pairing`):
     - **Quartic `GLS-256` ($m=4$, 100% of ordinary curves):** Full saturation $S_{\max} = 2^{64.0}$ (`2^{63.0}` w/ inv) ALREADY runs in $T_{\mathrm{pre}} = \mathbf{2^{102.0} \le 2^{120.0}}$ (`1-LP`: $2^{108.5} \le 2^{120.0}$)! $T_{\mathrm{on}}(M=1) = T_{\mathrm{on}}/M(M=2^{20}) = \mathbf{2^{26.3}}$ ASIC bit-ops ($0.013\text{ ms}$; **`-75.7`b** vs 1-shot $2^{102.0}$, **`-112.5`b** vs 1-shot $\rho$ $2^{138.8}$)!
     - **$E/\mathbb{F}_{p^3}$ & Sextic `GLS` $E/\mathbb{F}_{p^6}$ ($g=3$ smooth plane quartics):** Full saturation $S_{\max} = 2^{85.3}$ ALREADY runs in $T_{\mathrm{pre}} = \mathbf{2^{106.0} / 2^{105.2} \le 2^{120.0}}$! $T_{\mathrm{on}} = \mathbf{2^{25.1} / 2^{24.9}}$ ASIC bit-ops (**`-80.9 / -80.3`b** vs 1-shot)!
     - **Cofactor-4 Twisted-Edwards $K_5$ ($m=5$, non-subfield, $Q \approx 2^{256}$):** Full saturation $S_{\max} = \mathbf{2^{48.2}}$ ($11\text{ PB}$) ALREADY runs in $T_{\mathrm{pre}} = \mathbf{2^{116.2} \le 2^{120.0}}$! $T_{\mathrm{on}} = \mathbf{2^{68.1}}$ ASIC bit-ops (**`-48.1`b** vs 1-shot $2^{116.2}$, **`-70.7`b** vs 1-shot $\rho$)!
     - **Weak `GHS` $E/\mathbb{F}_{p^5}$ ($g=5$ Kummer):** Full saturation $S_{\max} = 2^{50.2}$ ALREADY runs in $T_{\mathrm{pre}} = \mathbf{2^{99.5} \le 2^{120.0}}$! $T_{\mathrm{on}} = \mathbf{2^{28.0}}$ ASIC bit-ops (**`-71.5`b** vs 1-shot)!
     - **Quadratic-Base Genus-2 Pairing $G_1 / G_2$ ($p \approx 2^{64}, e=2, \alpha_r = 4$, `110` Thm 1(3)):** Full saturation $S_{\max} = 2^{62.0}$ ALREADY runs in $T_{\mathrm{pre}} = \mathbf{2^{114.1} \le 2^{120.0}}$! $T_{\mathrm{on}} = \mathbf{2^{35.0}}$ ASIC bit-ops (**`-79.1`b** vs 1-shot)!
     - *(Bonus New Survivor from `110` Dispatch #1 Check!)* What about **Prime-Field Genus-3 Hyperelliptic / Plane Quartic `DLP` ($g = 3, p \approx 2^{85.3}, |J_C(\mathbb{F}_p)| \approx 2^{256}$)**?! By `95` Thm 1.4 & `105` Thm 1.3(1), 1-shot `2-LP` + `BW` + BFS fill-in on $C/\mathbb{F}_p$ ($p \approx 2^{85.3}$) is literally the **exact same $J_C(\mathbb{F}_p)$ computation** as $m=3$ quartic cover: **$T_{\mathrm{pre}} = 2^{106.0} \le 2^{120.0}$**, $S_{\max} = 2^{85.3}$, **$T_{\mathrm{on}} = 2^{25.1}$ ASIC bit-ops** (**`-80.9`b** vs 1-shot)!

---

## Section 2 Detailed Derivations: Theorem 2 (Master Cross-Cryptosystem Table at $T_{\mathrm{pre}} \le 2^{120.0}$ Bit-Ops)

### 2.1 Exact Verification of Every Row in the $T_{\mathrm{pre}} \le 2^{120.0}$ Master Table
1. **`SNFS-2048` ($p$ special, $q=256$b):**
   - 1-Shot ASIC Floor (`56`+`94`): $2^{85.4}$.
   - Max $S$ at $T_{\mathrm{pre}} \le 2^{120.0}$ (`104` Thm 1.3): $S_{\max} = 2^{107.5}$.
   - Online $T_{\mathrm{on}}$ ($M=1$): $2^{64.4}$ (`-21.0`b vs 1-shot); at $M=2^{20}$ (`108` Table 1): $2^{63.5}$ (`-21.9`b).
2. **`DSA-2048` ($256$b / $384$b $q$) & `MODP-2048` (full group):**
   - 1-Shot ASIC Floor (`94`): $2^{99.7}$ (`DSA-2048`), $2^{100.5}$ (`MODP-2048`).
   - Max $S$ at $T_{\mathrm{pre}} \le 2^{120.0}$ (`104` Table 2): $S_{\max} = 2^{105.9}$.
   - Online $T_{\mathrm{on}}$ ($M=1$): $2^{64.4}$ (`-35.3`b / `-36.1`b vs 1-shot); at $M=2^{20}$ (`108` Table 1): $2^{63.5}$ (`-36.2`b / `-37.0`b).
3. **`BW6-509` (outer pairing over `BN254`):**
   - 1-Shot ASIC Floor (`97`): $2^{89.8}$.
   - Fixed-Curve Two-Phase (`104` Thm 1.1+1.3, $r=s=6$, $\log_2 Q=3054$): $S_{\max} = 2^{106.2}$, $T_{\mathrm{on}}(M=1) = \mathbf{2^{64.1}}$ (`-25.7`b), $T_{\mathrm{on}}/M(2^{20}) = \mathbf{2^{63.2}}$ (`-26.6`b).
   - Fresh-Curve Family Bucket Factory (`109` Thm 2.1): $T_{\mathrm{pre}} = 2^{112.5} \le 2^{120.0}$, $T_{\mathrm{on}}^{\mathrm{curve}} = \mathbf{2^{77.5}}$ (`-12.3`b per fresh curve).
4. **`BN254` `(2,6,2)`:**
   - 1-Shot ASIC Floor (`94`): $2^{101.1}$.
   - Fixed-Curve Two-Phase (`104` Table 2): $S_{\max} = 2^{105.9}$, $T_{\mathrm{on}}(M=1) = \mathbf{2^{66.8}}$ (`-34.3`b; note `109`'s $K_{\mathrm{aux}}$ $2^{64.2}$ needs $T_{\mathrm{pre}} = 2^{136.5} > 2^{120.0}$, so it is `FAST-KILL`ed under the $2^{120}$ cap!), $T_{\mathrm{on}}/M(2^{20}) = \mathbf{2^{65.2}}$ (`-35.9`b).
   - Fresh-Curve Partial-Bucket Factory (`Tightening #1`, $B_{\mathrm{idx}} = 2^{29.5}$): $T_{\mathrm{pre}} = 2^{120.0}$, $T_{\mathrm{on}}^{\mathrm{curve}} = \mathbf{2^{94.1}}$ (`-7.0`b at $R=1$; $2^{95.3}$, `-5.8`b at $R=8$).
5. **`BW6-633` `(1,6,2)` & `BW6-672` `(1,6,2)`:**
   - `BW6-633`: 1-Shot $2^{102.4}$ (`97`), $S_{\max} = 2^{104.4}$, $T_{\mathrm{on}}(M=1) = \mathbf{2^{70.1}}$ (`-32.3`b), $T_{\mathrm{on}}/M(2^{20}) = \mathbf{2^{69.1}}$ (`-33.3`b); Fresh-Curve Partial-Bucket at $T_{\mathrm{pre}} = 2^{120.0}$: **$2^{91.8}$** (`-10.6`b).
   - `BW6-672`: 1-Shot $2^{104.9}$ (`97`), $S_{\max} = 2^{104.0}$, $T_{\mathrm{on}}(M=1) = \mathbf{2^{72.0}}$ (`-32.9`b), $T_{\mathrm{on}}/M(2^{20}) = \mathbf{2^{71.0}}$ (`-33.9`b).
6. **`MNT4-753` `(4,1,2)`:**
   - 1-Shot ASIC Floor (`93`): $2^{114.4}$.
   - Fixed-Curve Two-Phase (`104` Table 2): $S_{\max} = 2^{105.0}$, $T_{\mathrm{on}}(M=1) = \mathbf{2^{64.0}}$ (`-50.4`b!), $T_{\mathrm{on}}/M(2^{20}) = \mathbf{2^{63.1}}$ (`-51.3`b!).
7. **`CL-2048` ($n_q \in \{512, 384, 256\} \implies n_K \in \{1024, 1280, 1536\}$) & `VDF` ($n_K \le 1742$):**
   - `CL-2048` ($n_q=512$): 1-Shot $2^{88.4}$, $S_{\max}(2^{120}) = 2^{86.4}$, $T_{\mathrm{on}}(M=1) = \mathbf{2^{39.8}}$ (`-48.6`b), $T_{\mathrm{on}}/M(2^{20}) = \mathbf{2^{36.7}}$ (`-51.7`b; `-1.8`b below $M=1$ plateau $2^{38.5}$!).
   - `CL-2048` ($n_q=384$): 1-Shot $2^{100.5}$, $S_{\max}(2^{120}) = 2^{84.3}$, $T_{\mathrm{on}}(M=1) = \mathbf{2^{43.1}}$ (`-57.4`b), $T_{\mathrm{on}}/M(2^{20}) = \mathbf{2^{40.0}}$ (`-60.5`b; `-1.0`b below $M=1$ plateau $2^{41.0}$!).
   - `CL-2048` ($n_q=256$): 1-Shot $2^{111.7}$, $S_{\max}(2^{120}) = 2^{83.7}$, $T_{\mathrm{on}}(M=1) = \mathbf{2^{47.6}}$ (`-64.1`b), $T_{\mathrm{on}}/M(2^{20}) = \mathbf{2^{42.9}}$ (`-68.8`b; `-0.5`b below $M=1$ plateau $2^{43.4}$!).
   - Maximal `VDF-1742` (exact boundary $n_K^{\max} = 1742$): 1-Shot $2^{120.0}$, $S_{\max}(2^{120}) = 2^{52.5}$ (or free-ext $2^{68}$ at $2^{120.0}$ for $n_K = 1720$: $T_{\mathrm{on}}(M=1) = \mathbf{2^{58.2}}$, $T_{\mathrm{on}}/M(2^{20}) = \mathbf{2^{50.4}}$).
8. **Algebraic-Curve `ECDLP` & Genus-2/3 Jacobians (`105`, `110`):**
   - **Quartic `GLS-256` ($m=4$, 100% ordinary):** 1-Shot $2^{102.0}$ ($\rho$: $2^{138.8}$), $S_{\max} = 2^{64.0}$ ($T_{\mathrm{pre}} = 2^{102.0}$), $T_{\mathrm{on}}(M=1) = T_{\mathrm{on}}/M(2^{20}) = \mathbf{2^{26.3}}$ (`-75.7`b vs 1-shot, `-112.5`b vs $\rho$; light $S=2^{44.0}$ [560 TB] $\implies \mathbf{2^{81.1}}$).
   - **$E/\mathbb{F}_{p^3}$ & Sextic `GLS` $E/\mathbb{F}_{p^6}$ ($g=3$ quartics) + Prime-Field $g=3$ ($p \approx 2^{85.3}$):** 1-Shot $2^{106.0} / 2^{105.2}$, $S_{\max} = 2^{85.3}$, $T_{\mathrm{on}} = \mathbf{2^{25.1} / 2^{24.9}}$ (`-80.9 / -80.3`b).
   - **Weak `GHS` $E/\mathbb{F}_{p^5}$ ($g=5$ Kummer):** 1-Shot $2^{99.5}$, $S_{\max} = 2^{50.2}$, $T_{\mathrm{on}} = \mathbf{2^{28.0}}$ (`-71.5`b).
   - **Non-Subfield Cofactor-4 Twisted-Edwards $K_5$ ($m=5$, $Q \approx 2^{256}$):** 1-Shot $2^{116.2}$ ($\rho$: $2^{138.8}$), $S_{\max} = 2^{48.2}$ ($11\text{ PB}$), $T_{\mathrm{on}} = \mathbf{2^{68.1}}$ (`-48.1`b vs 1-shot, `-70.7`b vs $\rho$).
   - **Quad-Base Genus-2 Pairing $G_1/G_2$ ($p \approx 2^{64}, e=2, \alpha_r=4$):** 1-Shot $2^{114.1}$, $S_{\max} = 2^{62.0}$, $T_{\mathrm{on}} = \mathbf{2^{35.0}}$ (`-79.1`b vs 1-shot).

---

## Section 3 Detailed Derivations: Theorem 3 (Pure-`ZFC` Coprime Subfield-Coset Cone $\theta_0 = 1/2$, Split-Prime $\rho_\kappa(u)$ Invariance, & Exact Constant Hierarchy)

1. **Lemma 3.1 (Pure-`ZFC` Coprime Subfield-Coset Cone $\mathcal{B}_{1/2}^{\mathrm{cop}}$ & Pointwise Fiber Multiplicity $N_{\mathrm{fib}}(c) \le O_k(1)$):**
   - Let $K_0 = F_0(\theta)$ ($\theta^2 = \beta_0 \in \mathcal{O}_{F_0}$, $[F_0:\mathbb{Q}] = k/2$, $[K_0:\mathbb{Q}] = k = O(1)$ fixed) be inert at $p$ ($Q = p^k$), and $G = \langle g \rangle \le \mathbb{F}_{p^k}^\times$ of odd prime order $r \mid \Phi_k(p) \mid (p^{k/2}+1)$, $r^e \parallel (p^k-1)$, so $\gcd(r^e, p^{k/2}-1) = 1$.
   - Blinding $Z = h \gamma_{r^e}^s u^{r^e} \sim U(\mathbb{F}_{p^k}^\times)$ gives uniform $c = [Z] \in \mathcal{P} := (\mathbb{F}_{p^k}^\times \setminus \mathbb{F}_{p^{k/2}}^\times)/\mathbb{F}_{p^{k/2}}^\times$ ($|\mathcal{P}| = Q^{1/2}$) w.p. $1 - (Q^{1/2}+1)^{-1}$.
   - Define $\mathcal{B}_{1/2}^{\mathrm{cop}} = \{A + B\theta \in \mathcal{O}_{K_0} : A\mathcal{O}_{F_0} + B\mathcal{O}_{F_0} = \mathcal{O}_{F_0},\, \|\Phi(A)\|_\infty \le C'_1 p^{1/2},\, \varepsilon_0 p^{1/2} \le |\sigma_j(B)| \le C'_1 p^{1/2}\ \forall j\}$.
   - Any two $\alpha_1, \alpha_2 \in \mathcal{B}_{1/2}^{\mathrm{cop}}$ in the same fiber $c$ satisfy $A_1 B_2 - A_2 B_1 = p \delta$ with $\delta \in \mathcal{O}_{F_0}, \|\Phi(\delta)\|_\infty \le 2(C'_1)^2 = O_k(1)$ ($\le O_k(1)$ choices of $\delta$). For fixed $\delta$, the difference $(\Delta A, \Delta B)$ of two solutions satisfies $A_1 \Delta B = B_1 \Delta A$; coprimality $A_1\mathcal{O}_{F_0} + B_1\mathcal{O}_{F_0} = \mathcal{O}_{F_0}$ forces $\mu := \Delta B / B_1 \in \mathcal{O}_{F_0}$ with $|\sigma_j(\mu)| \le \frac{2 C'_1 p^{1/2}}{\varepsilon_0 p^{1/2}} = \frac{2 C'_1}{\varepsilon_0} = O_k(1)$ at every archimedean place of $F_0$ ($\le O_k(1)$ choices of $\mu$). Thus $N_{\mathrm{fib}}(c) \le M_k = O_k(1)$ pointwise!
   - Fixed-dimension ($k = O(1)$) Lenstra/Kannan lattice enumeration on $\Lambda_c$ finds $\Lambda_c \cap \mathcal{B}_{1/2}^{\mathrm{cop}}$ in deterministic $\mathrm{poly}(\log p)$ bit-ops, hitting any subset $\mathcal{S} \subseteq \mathcal{B}_{1/2}^{\mathrm{cop}}$ w.p. $\ge \frac{|\mathcal{S}|}{M_k Q^{1/2}}$ while bounding $|N_{K_0/\mathbb{Q}}(\alpha)| \le C_2 Q^{1/2}$ ($\theta_0 = 1/2$).

2. **Lemma 3.2 (Pure-`ZFC` Split-Prime Generalized Dickman Law $\rho_\kappa(u)$):**
   - Fix Galois closure $\widetilde{K}_0/\mathbb{Q}$ ($g_0 = [\widetilde{K}_0:\mathbb{Q}] \le k! = O_k(1)$, fixed $|\Delta_{\widetilde{K}_0}| = O_k(1)$: **zero Landau–Siegel zeros** as $Q \to \infty$!).
   - For any subset $\mathcal{P}' \subseteq \mathcal{P}_{\mathrm{split}}(\widetilde{K}_0)$ of relative rational-prime logarithmic density $\vartheta' > 0$, each $q \in \mathcal{P}'$ splits into $k$ degree-1 prime ideals of norm $q$ in $\mathcal{O}_{K_0}$ ($\sum_{\mathfrak{q} \mid q,\, q \in \mathcal{P}' \cap [2, x]} N(\mathfrak{q})^{-1} = \kappa \ln\ln x + O_{K_0}(1)$ with $\kappa = k\vartheta' > 0$).
   - By Selberg–Delange / Wheeler (1990) / Krause (1990) on the positive-measure semi-algebraic cone-box $p^{1/2}\Omega^*$ (and inclusion-exclusion over coprime ideals $\mathfrak{d} \subset \mathcal{O}_{F_0}$ up to $(\ln Q)^2$, tail $O((\ln Q)^{-2})$), the $\mathcal{P}'(B_1)$-smooth count in $\mathcal{B}_{1/2}^{\mathrm{cop}}$ is $\Theta_k(Q^{1/2} \rho_\kappa(u))$ where $\rho_\kappa(u) = \exp(-u(\ln u + \ln\ln u - 1 - \ln\kappa + o(1))) = u^{-(1+o(1))u}$ ($u = \frac{\theta_0\ln Q}{\ln B_1}$), leaving the $L_Q[1/3]$ constant **100% unchanged** for any fixed $\kappa = \Omega_k(1) > 0$!
   - Furthermore, for any $\alpha = \sum_{i=1}^k a_i \omega_i$ whose norm factors into completely-split primes $q \in \mathcal{P}'$, identifying which $\mathfrak{q}_j = (q, w - r_j) \mid (\alpha)$ divides $\alpha$ takes $O(k \operatorname{poly}(\log q))$ deterministic bit-ops via $\alpha \bmod \mathfrak{q}_j$.

3. **Exact Resulting Constants & Critical Red-Team Separation of `R1.4` vs. Strict First-Principles `ZFC`:**
   - **Under `ZFC` + `R1.4` Average-Prime `ECM` ($\vartheta(\mathcal{P}_{\mathrm{ECM}}) > 1 - \frac{1}{2g_0}$, matching `108` Thm 3.1(2)'s $\mathbb{F}_p^*$ hypothesis):** $\kappa \ge \frac{k}{2g_0} > 0$, collapsing `108`'s pairing constant from **$105$ to $(2/3)^{1/3} \approx \mathbf{0.87358}$** (continuous `EA-ECM`; $(3/2)^{1/3} \approx \mathbf{1.14471}$ 1-stage `ECM`; for odd $k$ / full $\mathbb{F}_{p^k}^*$ at $\theta_0 = 1$: **$(4/3)^{1/3} \approx 1.10064$** / **$3^{1/3} \approx 1.44225$**).
   - **Strict First-Principles `ZFC` Audit (Catching the `R1.4` $L[1/2]$-vs-$L[1/3]$ Gap):** In published `ZFC` (`Lenstra–Pomerance 1992, JAMS`, Prop. 3.7; `Crandall–Pomerance` §7.4.3), `ECM` without Lenstra's Conjecture 1.7 is proved via Vinogradov–Korobov only down to $B_E = \exp((\ln q)^{2/3+\varepsilon})$ (which suffices at $q \le L_p[1/2]$ where $B_E = L_p[1/3+\varepsilon] = L_p[1/2, o(1)]$, **but** at $q \approx L_Q[2/3]$ gives $B_E = L_Q[4/9+\varepsilon] \gg L_Q[1/3]$ due to Montgomery–Vaughan's $H = \sqrt{q}$ diagonal barrier!). Without Conjecture 1.7:
     - Single-target ($M = 1$, `ZFC` + `N2` on $\mathcal{B}_{1/2}^{\mathrm{cop}}$): drops `108`'s $105$ to **$105 \cdot 2^{-1/3} \approx \mathbf{83.3386}$** (`L_Q[2/5+\varepsilon]` in pre-2026 `ZFC` without `N2`);
     - Multi-target ($M = S = L_Q[2/3, (1/6)^{1/3}]$, deterministic Bernstein trees on $\mathcal{B}_{1/2}^{\mathrm{cop}}$ — **100% pure `ZFC`, zero `N2`, zero `ECM`, zero `G1`**): collapses $105$ to **$(1/6)^{1/3} \approx \mathbf{0.55032}$** (improving `108`'s full-box $(1/3)^{1/3} \approx 0.6934$), and to **$\mathrm{poly}(\log Q)$** at $S = M = 2^{\Theta(\frac{n\ln\ln n}{\ln n})} = 2^{o(n)}$!
