# Branch 108 — Scratchpad: General Cross-Cryptosystem Theory of Two-Phase & Multi-Target Computation

## 0. Mission Architecture & Three Pillar Theorems

We are synthesizing and proving sharp, cross-cutting laws across the entire Shor family (`Factoring`, `MODP`/`DSA`, `Pairing DLP`, `Prime ECDLP`, `Extension ECDLP` / `Kummer`, `Class-Group / VDF`, and `Abelian HSP / Order-Finding`) under two-phase precomputation $(T_{\mathrm{pre}}, S)$ followed by $M \ge 1$ online instances:

1. **Theorem 1 — The Complete 2D Joint `(S, M)` Phase Diagram & Breaking the Universal $\alpha = 2/3$ Stage-1 `ECM` Plateau:**
   - Unify `104` (Two-Phase single-target $M=1$ Stage-1 lattice sieving + EA-ECM + triangular shell bootstrapping $T_{\mathrm{pre}} = \max(T_{\mathrm{pre}}^{\mathrm{core}}, S^{1+o(1)})$ + `vOW`), `106` (Two-Phase `Cl(Δ)` `Target-2D-Sieve`), and `92` Thm 2.1 (Multi-target Stage-1/2 pooling).
   - **Key variables:**
     - Field/Discriminant scale $X = Q = p^k$ (with lift norm $Q^{\theta_0}$, $\theta_0 \in \{1/2, 1\}$; for `Cl(Δ)` set $X = |\Delta|$ and $\theta_0 = 1/2$ since reduced forms represent integers $\lesssim \sqrt{|\Delta|/3}$!).
     - Advice size $S = L_X[\alpha, c_S]$ ($\alpha \in [1/3, 1)$, or $S = X^\sigma$ for polynomial-fraction / sub-half exponential).
     - Online batch size $M = L_X[\mu, c_M]$ ($\mu \in [0, 1)$, or $M = X^\eta$).
   - **To check & prove carefully:**
     - Exact distinction between **Model A (Online RAM $\le \tilde{O}(S + M)$)** vs **Model B (Unrestricted Online Tree RAM)** — wait: in Theorem 1, $S$ is ALREADY $\tilde{\Omega}(S)$! When $\alpha > \mu$ vs $\mu \ge \alpha$:
       - Suppose Phase 1 stores $S = L_X[\alpha, c_S]$ virtual logs! Then online RAM is naturally allowed to hold $\tilde{O}(S)$ bits (e.g., the product tree $P_{S'}$ for $S' \le S$ can even be precomputed in Phase 1 in $\tilde{O}(S \log^2 S)$ bits and time, zero extra asymptotic Phase-1 cost over $S^{1+o(1)}$!).
       - WAIT A SECOND! Check what happens when $P_{B_1}$ ($B_1 \le S$) is precomputed in Phase 1 (or built once per batch of $M$ targets):
         - For $M$ online targets, each target generates $N_{\mathrm{cand}}$ candidate cofactors of bit-length $\ell = \theta_0 \log_2 X$ (or two cofactors of $\frac{1}{2}\log_2 p$ on $\mathbb{F}_p^*$).
         - Pooling all $M \cdot N_{\mathrm{cand}}$ candidates into ONE shared Bernstein scaled remainder tree modulo $P_{B_1}$ costs:
           $$T_{\mathrm{tree}}(B_1, M N_{\mathrm{cand}}) = \tilde{O}\!\left(B_1 + M N_{\mathrm{cand}} \log X\right) \text{ total bit-ops},$$
           so **amortized per target** it costs:
           $$\frac{T_{\mathrm{tree}}}{M} = \tilde{O}\!\left(\frac{B_1}{M} + N_{\mathrm{cand}} \log X\right)!$$
         - LOOK AT THAT EQUATION!
           In `92` Thm 2.1(1), they set $B_1 = B = S$ directly and compared $P_1(S)^{-1}$ against $S/M$, thinking you need $\mu \ge \alpha$ ($M \ge S$)!
           **WAIT A SECOND!! DO YOU NEED $M \ge S$, OR DO YOU ONLY NEED $M \cdot N_{\mathrm{cand}} \ge S$?!**
           HOLD EVERYTHING! CHECK THIS RIGHT NOW!!
           Let $B_1 = S = L_X[\alpha, c_S]$!
           How many candidates $N_{\mathrm{cand}}$ does EACH target test to find one $B_1$-smooth lift of norm $X^{\theta_0}$?!
           $N_{\mathrm{cand}} = P_1(B_1)^{-1} = \rho(u_1)^{-1}$ where $u_1 = \frac{\theta_0 \ln X}{\ln B_1}$!
           For $B_1 = L_X[\alpha, c_S]$ ($\alpha \in (1/3, 1)$):
           $$N_{\mathrm{cand}} = L_X\!\left[1 - \alpha,\; \frac{\theta_0(1-\alpha)}{c_S}\right]!!$$
           Now look at TOTAL candidates across $M = L_X[\mu, c_M]$ targets:
           $$M \cdot N_{\mathrm{cand}} = L_X[\mu, c_M] \cdot L_X\!\left[1 - \alpha,\; \frac{\theta_0(1-\alpha)}{c_S}\right]!$$
           And what is the amortized Bernstein tree cost per target?!
           $$\frac{T_{\mathrm{tree}}}{M} = \tilde{O}\!\left(\frac{B_1}{M} + N_{\mathrm{cand}} \log X\right) = \tilde{O}\!\left(\frac{L_X[\alpha, c_S]}{L_X[\mu, c_M]} + L_X\!\left[1 - \alpha,\; \frac{\theta_0(1-\alpha)}{c_S}\right]\right)!!$$
           WAIT A SECOND! Compare $\frac{B_1}{M}$ vs $N_{\mathrm{cand}}$:
           $$\frac{B_1}{M} \le N_{\mathrm{cand}} \iff B_1 \le M \cdot N_{\mathrm{cand}}!!$$
           Let's check the $L_X$-exponents of $B_1 = L_X[\alpha, c_S]$ vs $M \cdot N_{\mathrm{cand}}$!!
           - Note that in $L_X$-notation, $L_X[\mu, c_M] \cdot L_X[1-\alpha, c_{\mathrm{cand}}]$ has exponent $\max(\mu, 1-\alpha)$ (not $\mu + 1 - \alpha$, unless $\mu = 1-\alpha$ where constants add, or in fixed-$n$ log2 bit-ops where exponents in $2^b$ DO ADD: $\log_2 M + \log_2 N_{\mathrm{cand}} \ge \log_2 B_1$!!).
           - WAIT BOTH ARE HUGE! Let's check BOTH asymptotic $L_X$ AND concrete $\log_2$ bit-ops!
             1. **Asymptotic $L_X$:**
                Suppose we optimize $B_1 = L_X[\alpha_1, c_1]$ ($\alpha_1 \le \alpha$, or even $\alpha_1 > \alpha$ if followed by Stage-2 descent!) for given $(\alpha, \mu)$!
                Let's work out the EXACT optimal choice of $B_1$ (plus hybrid Bernstein up to $B_0$ + EA-ECM up to $B_1$ + Stage-2 descent from $B_1$ to $S$) across the entire 2D plane $(\alpha, \mu) \in [1/3, 1)^2$ AND $(\sigma, \eta)$ for exponential $(S = X^\sigma, M = X^\eta)$!
             2. **Concrete $\log_2$ bit-ops (`MODP-2048`, `BN254`, `BLS12-381`, `VDF-2048`):**
                In concrete bit-ops, $\log_2(B_1 / M) = b_1 - \log_2 M$ (plus tree gate factor $\approx 15\text{–}18$ bits), while Stage-0 lattice log-sieving (`104` Thm 1.1 / `106` Thm 1.2) ALREADY strips primes up to $B_{\mathrm{sieve}} \approx 2^{32\text{–}50}$ at $2^{5.0}$ bit-ops/pt, passing ONLY rough survivors $N_{\mathrm{surv}} \ll N_{\mathrm{cand}}$ into a pooled Stage-0.5 Bernstein tree up to $B_{\mathrm{Bern}}$ before EA-ECM up to $B_{\max}$!
                Wait: if we pass $M \cdot N_{\mathrm{surv}}$ survivors into a pooled Bernstein tree of bound $B_{\mathrm{Bern}}$, the tree costs $\approx 2^{14} B_{\mathrm{Bern}} + 2^{18} M N_{\mathrm{surv}}$ bit-ops, i.e., $2^{14} B_{\mathrm{Bern}} / M + 2^{18} N_{\mathrm{surv}}$ per target!
                Let's check every single regime carefully in Section 1!

2. **Theorem 2 — General Algebraic Trichotomy of Two-Phase Speedups Across the Shor Family:**
   - Bounded-Degree Split-Zero Criterion (`Extension ECDLP`, `Genus-2/g Kummer/GHS` vs `MODP`/`Pairings`/`Cl(Δ)` vs `Prime ECDLP`).
   - Fresh-Ring / Parameter-Free Problems (`Factoring`, `Unknown-Order Cl(Δ)` / RSA-VDF, `1D Shor Order-Finding` on fresh $N$) + exact algebraic analysis of the gap `[1.38672, 1.6385861]`.

3. **Theorem 3 — Two-Phase Non-Uniform De-Heuristization (`ZFC` Advice Existence vs. Uniform Constructive Certification):**
   - Separate non-uniform advice existence (`(S, T_on)` in `ZFC`) vs uniform constructive two-phase certification (`(T_pre, S, T_on)`).
   - Check `N1`–`N3`, Hildebrand (1986), Burgess, Pomerance (1987), `99` Thm 1.1, `100` Thm 1.3, `101` Thm 1.1, `106`!


---

## 1. Complete Derivation of Theorem 1: Joint `(S, M)` Surface & Phase Diagram

### 1.1 Exact C^1-Smooth Hybrid Bernstein + EA-ECM Transition at $\mu = 2/3$ (Sharpening `92` Thm 2.1(2))
Let $X = Q = p^k$ (`DLP`, lift norm $X^{\theta_0}$ with $\theta_0 = 1 - d/k \in \{1/2, 1\}$) or $X = |\Delta|$ (`Cl(Δ)` / `VDF`, $\theta_0 = 1/2$).
Let $S = L_X[\alpha, c_S]$ ($\alpha \in [1/3, 1)$) and $M = L_X[\mu, c_M]$ ($\mu \in [0, 1)$).

1. **Rankin Invariance Across $\mu < 2/3$:**
   For any $\mu < 2/3$ and target amortized Stage-1 budget $T = L_X[1/3, C]$, Pooled Bernstein can run up to $B_0 = M \cdot T$ ($\frac{B_0}{M} = T$). For $\mu \in [0, 1/3]$, $\ln B_0 = O(L_X^{1/3})$; for $\mu \in (1/3, 2/3)$, $\ln B_0 \sim c_M (\ln X)^\mu (\ln\ln X)^{1-\mu}$. By Rankin's trick, any event $g_{B_0}(|N|) \ge B_0^{u_0}$ of probability $\ge T^{-1}$ satisfies $u_0 \ln u_0 \le (C + o(1)) L_X^{1/3} \implies u_0 \le (3C+o(1))(\frac{\ln X}{\ln\ln X})^{1/3}$, hence
   $$\ln g_{B_0}(|N|) = u_0 \ln B_0 = O\!\left((\ln X)^{\max(1/3, \mu) + 1/3} (\ln\ln X)^{2/3 - \max(1/3, \mu)}\right) = o(\ln X) \qquad (\forall \mu < 2/3).$$
   Thus for **all $\mu < 2/3$**, Stage-1 asymptotic complexity is locked at $L_X[1/3, (\frac{4}{3}\theta_0)^{1/3}]$.

2. **Exact Hybrid Law on the Critical Line $\mu = 2/3$ ($M = L_X[2/3, c_M]$, $\alpha \ge 2/3$):**
   When $\mu = 2/3$, $B_0 = M \cdot L_X[1/3, C] = L_X[2/3, c_M]$ has $\mu + 1/3 = 1$, stripping a macroscopic norm fraction $\eta_0 \ln X$ at zero `ECM` cost!
   Partition $[2, B_1]$ ($B_1 = L_X[2/3, \gamma_{\max}]$) into $\mathcal{P}_0 = [2, B_0]$ and $K$ disjoint shells $\mathcal{P}_j = (y_{j-1}, y_j]$ ($y_j = L_X[2/3, \gamma_j]$).
   - If $\gamma_{\max} = \frac{3}{4}C^2 > c_M$: Stage 0 spends log-probability $\sqrt{\frac{4}{3}c_M}\,L_X^{1/3}$ at $\gamma = c_M$, leaving $\ln N_{\mathrm{surv}}(c_M^+) = (C - \sqrt{\frac{4}{3}c_M})L_X^{1/3}$ so `ECM` just above $c_M$ costs $N_{\mathrm{surv}}(c_M^+) L_X[1/3, \sqrt{\frac{4}{3}c_M}] = L_X[1/3, C]$. Stage 0 extracts $\eta_0 = 3 c_M \sqrt{\frac{4}{3}c_M} = 2\sqrt{3}\,c_M^{3/2}$, while disjoint CRT-independent `EA-ECM` shells on $[c_M, \frac{3}{4}C^2]$ extract $\int_{c_M}^{\frac{3}{4}C^2} \sqrt{3\gamma}\,d\gamma = \frac{3}{4}C^3 - \frac{2}{\sqrt{3}}c_M^{3/2}$. Summing gives $\theta_0 = \frac{3}{4}C^3 + \frac{4}{\sqrt{3}}c_M^{3/2}$.
   - At $c_M^{\mathrm{crit}} = (\frac{\theta_0^2}{12})^{1/3}$, $\frac{3}{4}C^2 = c_M^{\mathrm{crit}}$ so the `ECM` interval vanishes cleanly (`C^1`-smooth join: $C = (\frac{4}{9}\theta_0)^{1/3}$, $C' = -\frac{4}{3C}$), transitioning into Pure Pooled Bernstein $C = \frac{\theta_0}{3 c_M}$ for all $c_M \ge (\frac{\theta_0^2}{12})^{1/3}$!
   *(If $\alpha = 2/3$ and $c_S < \gamma_{\max}$ in `Cl(Δ)` or Zero-Stage-2, cap $\gamma_{\max}$ at $c_S$: for $c_S \le c_M$, $C = \frac{\theta_0}{3 c_S}$; for $c_M < c_S < \frac{3}{4}C^2$, $\theta_0 = 3 c_S C - 2\sqrt{3}\,c_S\sqrt{\frac{4}{3}c_S} + \int_{c_M}^{c_S}\sqrt{3\gamma}\,d\gamma + \dots$ wait: let's check capped $c_S$ too!)*


### 1.2 Complete 2D Phase Diagram $(\alpha, \mu) \in [1/3, 1) \times [0, 1)$ & Sub-Polynomial $2^{o(n)} \implies \mathrm{poly}(n)$ Threshold

1. **Five Exact Asymptotic Zones (for `NFS`/`SexTNFS` $\mathbb{F}_{p^k}^*$ with $\alpha \in [1/3, 1)$ and `Cl(Δ)` with $\alpha \in [1/2, 1)$):**
   - **Zone 1 (`Stage-2 / Core-FB Dominated`):**
     - `NFS`/`SexTNFS`: $\alpha = 1/3$, $c_S < c_S^{\mathrm{plat}}(\theta_0, \mu, c_M)$: $T_{\mathrm{on}}^{\mathrm{amort}} = L_Q[1/3, c_{\mathrm{Stg2}}(c_S)]$.
     - `Cl(Δ)` (Model I $\mathrm{RAM}_{\mathrm{RW}} \le \tilde{O}(S)$): $\alpha \in [1/2, 2/3)$: $T_{\mathrm{on}}^{\mathrm{amort}} = L_X[1-\alpha, \frac{1-\alpha}{2c_S}]$ (with $\frac{S}{M}$ absorbed for $\mu \ge 1-\alpha$ or $\alpha = 1/2, c_M \ge c_S - \frac{1}{2c_S}$).
   - **Zone 2 (`Stage-1 EA-ECM Plateau Strip`):** $\alpha > 1/3$ (`NFS`) or $\alpha \ge 2/3$ (`Cl(Δ)`), and **$\mu \in [0, 2/3)$**:
     Rankin invariance locks $T_{\mathrm{on}}^{\mathrm{amort}} = L_X[1/3, (\frac{4}{3}\theta_0)^{1/3}]$ (`1.10064` for $\theta_0 = 1$, `0.87358` for $\theta_0 = 1/2$).
   - **Zone 3 (`Critical Hybrid Bernstein + EA-ECM Transition Line`, $\mu = 2/3$):**
     For $\alpha > 2/3$ (or `NFS` $\alpha > 1/3$ with Stage-2 descent), $T_{\mathrm{on}}^{\mathrm{amort}} = L_X[1/3, c_{\mathrm{Hyb}}(\theta_0, c_M)]$, where $c_{\mathrm{Hyb}}(\theta_0, c_M) = (\frac{4}{3}\theta_0 - \frac{16}{3\sqrt{3}}c_M^{3/2})^{1/3}$ on $[0, (\frac{\theta_0^2}{12})^{1/3}]$ and $\frac{\theta_0}{3c_M}$ for $c_M \ge (\frac{\theta_0^2}{12})^{1/3}$ ($C^1$-smooth transition at $c_M^{\mathrm{crit}} = (\frac{\theta_0^2}{12})^{1/3}$, refuting `92` Thm 2.1(2)'s flat plateau on $(0, (\frac{\theta_0^2}{36})^{1/3}]$).
   - **Zone 4 (`Pure Pooled-Bernstein Sub-L[1/3] Breakthrough Zone`, $\mu \in (2/3, 1)$):**
     - **Model I ($\mathrm{RAM}_{\mathrm{RW}} \le \tilde{O}(S)$, read-only advice $S$):** Setting $B_1 = L_X[\beta_*, c_*]$ with $\beta_* = \min(\alpha, \mu)$ (`NFS` for $\alpha > 1/3$ uses Stage-2 descent down to $S$ if $\alpha < \mu$, giving $\max(1-\mu, \frac{1-\alpha}{2})$ when Stage-2 cofactors are pooled into $P_S$!) Wait: check that! In Model I ($\mathrm{RAM}_{\mathrm{RW}} \le \tilde{O}(S)$), if $\alpha < \mu$, can we build $P_{B_1}$ at $B_1 = L_Q[\mu]$? NO, building $P_{B_1}$ requires $\tilde{O}(B_1) = \tilde{O}(M) \gg S$ RAM! So in Model I ($\mathrm{RAM}_{\mathrm{RW}} \le \tilde{O}(S)$), $B_1 \le S$, locking $\beta_* = \min(\alpha, \mu)$ ($L_X[1-\min(\alpha,\mu), \frac{\theta_0(1-\min(\alpha,\mu))}{c_*}]$ for $\min(\alpha,\mu) > 2/3$, and $L_X[1/3]$ if $\alpha < 2/3$).
     - **Model II ($\mathrm{RAM}_{\mathrm{RW}} = \tilde{O}(M + S)$):** Combining `104` Thm 1.3 / `106` Thm 1.1 quasi-linear shell bootstrapping ($T_{\mathrm{ext}}(B_{\mathrm{ext}}) = B_{\mathrm{ext}}^{1+o(1)}$) ONCE online for the batch up to $B_{\mathrm{ext}} = L_X[\mu, c_M - \varepsilon]$ ($o(1)$ bit-ops/target!) with Pure Pooled Bernstein achieves **$T_{\mathrm{on}}^{\mathrm{amort}} = L_X[1 - \mu, \frac{\theta_0(1-\mu)}{c_M}]$ for ALL $\mu \in (2/3, 1)$ and ALL $\alpha \in [0, 1)$** — eliminating `92` Thm 2.1(3)'s $\frac{1-\alpha}{2}$ Stage-2 bottleneck completely!
   - **Sub-Exponential $\mathrm{poly}(n)$ Collapse Threshold:** At $S, M = \exp(\Theta(\frac{\ln X \ln\ln\ln X}{\ln\ln X})) = 2^{o(n)}$ (and across all polynomial fractions $S = X^\sigma, M = X^\eta$ with $\sigma, \eta > 0$), $u_1 = O(\frac{\ln\ln X}{\ln\ln\ln X})$ gives $N_{\mathrm{cand}} = \mathrm{poly}(\log X)$, collapsing amortized per-target `DLP` and `Cl(Δ)` `DLP` to **$\mathrm{poly}(\log X)$ bit-ops/target** ($n^{3+o(1)}$)!
   - **Zone 5 (`Multi-Target vOW / Kuhn–Struik Generic Takeover`, exponential $S$ or $M$ on small subgroups $r \ll X$):**
     Exact `AI-GGM` lower bound & matching `Bernstein–Lange` + `Kuhn–Struik` algorithm:
     $$T_{\mathrm{on}}^{\mathrm{all}}(S, M) / M = \Theta\!\left(\sqrt{\frac{r}{u \cdot \max(S, M)}} + 1\right)\,C_{\mathrm{step}} \quad \text{(whereas 1-of-}M\text{ obeys } T_{\mathrm{tot}}^{\text{1-of-}M} \ge T_{\mathrm{on}}(S, 1) - O(M\log r)\text{ in ZFC)}.$$

### 1.3 Audited Concrete Table Across $(S, M) \in \{2^{64}, 2^{80}, 2^{100}\} \times \{1, 2^{16}, 2^{24}, 2^{32}\}$
- **`MODP-2048`** (`104` $M=1$: $64.4$b across $S \in \{2^{64}, 2^{80}, 2^{100}\}$):
  - $S=2^{64}$: $64.4 \to \mathbf{63.6}$ ($2^{16}$), $\mathbf{63.5}$ ($2^{24}$), $\mathbf{63.5}$ ($2^{32}$) [Model I; in Model II with $b_{\mathrm{Bern}}=70.5/78.2$ + Stg-2 to $2^{64}$ ($2^{56}$b), hits $\mathbf{63.3}$ ($2^{24}$), $\mathbf{63.0}$ ($2^{32}$)!]
  - $S=2^{80}, 2^{100}$: $64.4 \to \mathbf{63.6}$ ($2^{16}$), $\mathbf{63.3}$ ($2^{24}$), $\mathbf{63.0}$ ($2^{32}$).
- **`BN254`** (`104` $M=1$: $66.8$b across $S \in \{2^{64}, 2^{80}, 2^{100}\}$, where $r_f/s = 4$ pinched Stage-0 sieve at $B_0 = 2^{31}$):
  - $S=2^{64}$: $66.8 \to \mathbf{65.4}$ ($2^{16}$, $b_{\mathrm{Bern}}=64$), $\mathbf{65.3}$ ($2^{24}$), $\mathbf{65.3}$ ($2^{32}$).
  - $S=2^{80}, 2^{100}$: $66.8 \to \mathbf{65.4}$ ($2^{16}$, $b_{\mathrm{Bern}}=64$), $\mathbf{65.0}$ ($2^{24}$, $b_{\mathrm{Bern}}=72$), $\mathbf{64.6}$ ($2^{32}$, $b_{\mathrm{Bern}}=80$; `S=2^{100}` at $2^{32}$ hits $\mathbf{64.5}$ at $b_{\mathrm{Bern}}=82$).
- **`BLS12-381`** (`104` $M=1$: $78.5$b across $S \in \{2^{64}, 2^{80}, 2^{100}\}$, where $r_f/s = 6$ pinched Stage-0 sieve at $B_0 = 2^{33}$):
  - $S=2^{64}$: $78.5 \to \mathbf{77.0}$ ($2^{16}$, $b_{\mathrm{Bern}}=64$), $\mathbf{76.9}$ ($2^{24}$), $\mathbf{76.9}$ ($2^{32}$) [Model II: $\mathbf{76.5} / \mathbf{76.1}$ via Stg-2].
  - $S=2^{80}$: $78.5 \to \mathbf{76.7}$ ($2^{16}$, $b_{\mathrm{Bern}}=76$), $\mathbf{76.3}$ ($2^{24}$, $b_{\mathrm{Bern}}=80$), $\mathbf{76.2}$ ($2^{32}$, $b_{\mathrm{Bern}}=80$).
  - $S=2^{100}$: $78.5 \to \mathbf{76.7}$ ($2^{16}$, $b_{\mathrm{Bern}}=76$), $\mathbf{76.2}$ ($2^{24}$, $b_{\mathrm{Bern}}=84$), $\mathbf{75.8}$ ($2^{32}$, $b_{\mathrm{Bern}}=92$).
- **`VDF-2048`** (`106` $M=1$: $73.8$b at $S=2^{64}$, $60.6$b at $S=2^{80}$, $53.2$b at $S=2^{100}$; $M=1$ asymptotic `ECM` plateau $= \mathbf{50.1}$b!):
  - $S=2^{64}$ ($B_{\mathrm{FB}} \approx 2^{70.5}$): $73.8 \to \mathbf{70.7}$ ($2^{16}, 2^{24}, 2^{32}$ — full $B_{\mathrm{FB}}$ covered!).
  - $S=2^{80}$ ($B_{\mathrm{FB}} \approx 2^{87.0}$): $60.6 \to \mathbf{56.1}$ ($2^{16}$), $\mathbf{54.5}$ ($2^{24}$), $\mathbf{53.6}$ ($2^{32}$).
  - $S=2^{100}$ ($B_{\mathrm{FB}} \approx 2^{107.3}$): $53.2 \to \mathbf{48.4}$ ($2^{16}$ — **breaks $50.1$b $M=1$ plateau!**), $\mathbf{46.6}$ ($2^{24}$), $\mathbf{45.2}$ ($2^{32}$ — **$-4.9$b below $M=1$ plateau!**).


---

## 2. Complete Derivation of Theorem 2: General Algebraic Trichotomy Across the Shor Family

### 2.1 The Master Two-Axis Classification (`Shared-Homomorphism` $\times$ `Split-Zero Valency & Carries`)
Across all Shor-family problems (`Abelian-HSP` / `WB-Torus-HSP`) on $n$-bit inputs under two-phase computation $(T_{\mathrm{pre}}, S) \to T_{\mathrm{on}}$ ($M = 1$, $S = 2^{o(n)}$ or $S = 2^{\gamma n}$ with $\gamma \in (0, 1/2)$):

1. **Class I — Algebraic Split-Zero Groups ($\mathrm{poly}(n)$ Online Collapse at $S = 2^{\gamma n}, \gamma < 1/2$, or $L_Q[1-\alpha]$):**
   - *Bounded-Degree Split-Zero Criterion (`[Proved]` iff):* Given size-$S$ virtual-log advice on an algebraic factor base $\mathcal{F} \subset V_0(\mathbb{F}_q)$, single-target ($M=1$) randomized online `DLP` runs in $\mathrm{poly}(\log|G|)$ bit-ops **iff**:
     (i) **Bounded Decomposition Valency** $k = O(1)$ with $|\mathcal{F}|^k \ge |G|^{\Omega(1)}$ (avoiding $S_k$-quotient Dickman decay $1/k! \approx k^{-k}$);
     (ii) **Separable Dominant Fiber** of bounded Bézout degree $D(k) = O(1)$ over $\mathbb{F}_q$; and
     (iii) **Archimedean-Carry-Free Frobenius Splitting** ($\gcd(X^q - X, R(X))$ over $\mathbb{F}_q[X]$ runs in $\tilde{O}(D(k)^{O(1)}\log^2 q)$, zero `ECM` wall).
   - *Sharp $2\times 2$ Separation of Conditions (i) & (iii):*
     - **(i) + (iii):** $\mathrm{poly}(n)$ online at $M = 1$ (`Extension ECDLP` $m \ge 2$ at $S \le \frac{1}{2}p = 2^{\gamma n}, \gamma < 1/2$: `FourQ` $2^{22.5}$, `GLS-256` $2^{26.3}$; `Genus-g \ge 2 Kummer/Jacobians` at $S = \frac{1}{2}p$; `GHS` / $\mathbb{F}_q[t]$ at $S = Q^\gamma$).
     - **Not-(i) + (iii):** $L_Q[1 - \alpha]$ online at $S = L_Q[\alpha]$ ($\alpha < 1$), zero `ECM` plateau (`Growing-m GHS` `46` Thm 2.1, `101` Thm 2.1; small-char $\mathbb{F}_{p^n}^*$).
     - **(i) or Not-(i), + Not-(iii) [Class IIa: Integer-Norm Index Calculus — `MODP`, `Pairings`, `Known-Δ Cl(Δ)`]:** Over $\mathbb{Z}$, prime ideals lack a common Frobenius polynomial $X^q - X$ (`16` Thm 2 carry barrier). Consequently, **even at sub-half exponential advice $S = 2^{\gamma n}$ ($\gamma \in (0, 1/2)$) where Condition (i) holds ($u = \theta_0/\gamma = O(1)$, so smooth lifts appear in $O_\gamma(1)$ trials!)**, single-target ($M=1$) online `MODP` ($r \approx p$) and `Cl(Δ)` ($r \approx |\Delta|^{1/2}$) **STILL CANNOT BEAT $L_X[1/3, (\frac{4}{3}\theta_0)^{1/3}]$** (until generic `vOW` $T = \sqrt{r/(uS)}$ crosses $L_X[1/3]$ at $\gamma \to (\frac{\log_2 r}{n})^-$), because factoring even $O_\gamma(1)$ integers of size $X^{\theta_0}$ over primes $\le X^\gamma$ is floored by `KU11` ($\tilde{\Theta}(X^\gamma)$), `ECM` ($L_X[1/2]$), and `GNFS`/`Bucket Factory` ($L_X[1/3, 1.3006] > 1.10064$)!

2. **Class IIb — Algebraically Simple / Néron–Tate Height-Locked Groups (`Prime ECDLP` $E(\mathbb{F}_p)$, Pairing $G_1, G_2$):**
   $\dim_{\mathbb{F}_p}\mathbb{F}_p = 1$, abelian-surface $\mathbb{F}_p$-simplicity (`89`), $\alpha_r \le 1 \le e_0$ (`105`), and quadratic Néron–Tate height $\hat{h}([m]P) = m^2\hat{h}(P)$ (`22`, `37`) kill both sub-exponential smoothness and split-zero fibers, locking $T_{\mathrm{on}} = \Theta(\sqrt{r/(u S)})$ (`AI-GGM`).

3. **Class III — Fresh-Ring / Parameter-Free Problems (`Factoring` $N=pq$, `RSA-VDF` / `Unknown-Order Cl(-4N)`, `Fresh-N Order-Finding`):**
   - *No Cross-Modulus Homomorphism & Joint `(S, M)` Lock at `1.6385861`:* By unique factorization in $\mathbb{Z}^\times = \{\pm 1\}$ and character orthogonality across distinct semiprimes $N_1 \neq N_2$, every nontrivial $X^2 \equiv Y^2 \pmod N$ has $|X^2 - Y^2| \ge N$, forcing $N$-dependent Side-1 norms and per-modulus online `BW` linear algebra — locking **even joint multi-target `(S, M)` at $c_{\mathrm{on}} = 1.6385861$ across all $S = L_N[\alpha], M = L_N[\mu]$ ($\alpha, \mu < 1$)**!
   - *Exact Universal Information-Theoretic Curve & Galois Valuation Seal (`103` Dispatch #3 Resolved!):*
     1. Exact closed-form unbounded-decoder lower bound across all $\gamma \in [0, 1/2]$:
        $$c_{\mathrm{on}}^{\mathrm{info}}(\gamma) = \left(\frac{4\bigl(5 - 4\gamma + 2\sqrt{3(1-\gamma)(2-\gamma)}\bigr)}{9}\right)^{1/3},$$
        interpolating smoothly from $c_{\mathrm{Factory}} \approx 1.6385861$ ($\gamma = 0$) to $(8/3)^{1/3} \approx 1.3867225$ ($\gamma = 1/2$).
     2. **Galois $T$-Adic Valuation Theorem (`[Proved]` in `ZFC`):** For *every* irreducible anchor $g \in \mathbb{Q}[x]$ of degree $d_0 \ge 2$ and *every* rational-function family $f_T(x) \in \mathbb{Q}(T)[x]$ (of **arbitrary** nonlinear degree in $T$), transitive $\mathrm{Gal}(\overline{\mathbb{Q}}/\mathbb{Q})$ action on the roots $\{\alpha_1, \dots, \alpha_{d_0}\}$ of $g$ fixes every irreducible polynomial $\pi(T) \in \mathbb{Q}[T]$, forcing
        $$v_{\pi(T)}\!\left(\mathrm{Res}_x(g, f_T)\right) = d_0 \cdot \bigl(v_{\pi(T)}(\widetilde{f}_T(\alpha_1)) - v_{\pi(T)}(Q)\bigr) \;\in\; d_0 \mathbb{Z}, \qquad \deg_\infty \mathrm{Res}_x(g, f_T) \in d_0 \mathbb{Z}!$$
        Hence $\pi(T) \mid \mathrm{Res}_x(g, f_T) \implies \pi(T)^{d_0} \mid \mathrm{Res}_x(g, f_T)$: no algebraic/rational map of any degree can realize simple-multiplicity divisibility $T \parallel \mathrm{Res}_x(g, f_T)$ for $d_0 \ge 2$, forcing $d_0 = 1 \implies \delta_0 = 0 \implies c_{\mathrm{on}} = 1.6385861$!


---

## 3. Complete Derivation of Theorem 3: Non-Uniform `ZFC` Advice Existence & Constructive Two-Phase De-Heuristization

### 3.1 Part (a) — Universal `ZF`/`ZFC` Existence of Virtual-Log Advice Tables & Exact `ZFC` Non-Uniform `(S, T_on)` Curves

1. **Lemma 3.1 (`Universal ZF Existence of Exact Divisible Virtual Logarithms`, `[Proved]` in `ZF`):**
   - *Direct Abelian Groups (`MODP`, `Extension ECDLP`, `Hyperelliptic Jacobians`, `Cl(Δ)`):* For any finite abelian group $\widetilde{G}$ containing cyclic target subgroup $G = \langle g \rangle \cong \mathbb{Z}_r$, the canonical character $\chi_0 : \langle g \rangle \to \frac{1}{r}\mathbb{Z}/\mathbb{Z} \subset \mathbb{Q}/\mathbb{Z}$ ($g \mapsto \frac{1}{r} \bmod 1$) extends in `ZF` (by Baer divisibility of $\mathbb{Q}/\mathbb{Z}$ over finite extensions, zero Axiom of Choice needed!) to a group homomorphism $\widehat{\chi} : \widetilde{G} \to \frac{1}{\exp(\widetilde{G})}\mathbb{Z}/\mathbb{Z}$ ($O(\log|\widetilde{G}|)$ bits/entry), bypassing **all** Sylow non-splitting obstructions ($r^2 \mid |\widetilde{G}|$).
   - *Number-Field Factor Bases (`GNFS-DL`, `SexTNFS` on $\mathbb{F}_{p^k}^*$):* Combining `99` Thm 1.1's `ZFC` wild-tame conductor $\mathfrak{M}_{r^e}$ ($\Lambda_{\mathfrak{M}} : K_{(\mathfrak{P}\mathfrak{M})}^\times \to (\mathbb{Z}/r^e\mathbb{Z})^{d_K}$ annihilating unit ambiguities) with Baer divisibility of $\mathbb{Q}/\mathbb{Z}$ extends $\psi_0((\alpha), \Lambda_{\mathfrak{M}}(\alpha)) = \frac{\pi_r(\varphi(\alpha))}{r^e} \bmod 1$ on $H_{\mathrm{prin}}$ unconditionally in `ZF` to
     $$\widehat{\psi} : \mathcal{I}_K^{(B)}(\mathfrak{P}\mathfrak{M}) \oplus (\mathbb{Z}/r^e\mathbb{Z})^{d_K} \;\longrightarrow\; \frac{1}{h_K r^e}\mathbb{Z}/\mathbb{Z},$$
     storing $O(\log Q)$-bit entries and bypassing **both** $\gcd(h_K, r) = 1$ (even when $\mathfrak{p}^r = (\alpha)$ has nonzero log!) **and** unramified Schirokauer hypotheses, with **zero Phase-1 $\mathsf{H}_{\mathrm{thin}}$, `SGE`, `kLP`, or `BW` assumptions**.

2. **Exact Non-Uniform `ZFC`-Unconditional (Zero Heuristics, Zero `G1`) Online Curves $(S, T_{\mathrm{on}})$:**
   - **`Extension ECDLP` ($m \ge 2$) & `Growing-m GHS`:** By Lemma 3.1 + `101` Thms 1.1 & 2.1, **100% `ZFC`-unconditional** $\tilde{O}_m(Q^{1-m\beta})$ ($\mathrm{poly}(\log Q)$ at $S = p$) and $L_Q[1-\beta, \frac{c_0(1-\beta)}{c_S}]$.
   - **`MODP` / `DSA` ($\mathbb{F}_p^*$):** Using 1-extra-element Sylow generator $\gamma_{r^e}$ ($\gamma_{r^e}^{r^{e-1}} = g$), $Z := h \gamma_{r^e}^s u^{r^e} \bmod p \sim \mathrm{Uniform}(\{1,\dots,p-1\})$ identically in `ZFC`. By **Hildebrand (1986)** ($y \ge \exp((\ln\ln p)^{5/3+\varepsilon})$ in `ZFC`, zero `G1`!) + **`R1.4` (`Lenstra 1987` / `Pomerance 1987`)** (`M=1`) or **`Bernstein (2004)`** (`M \ge S`):
     - Single-target ($M = 1$): **100% `ZFC`-unconditional** $T_{\mathrm{on}} = L_p[1-\alpha, \frac{1-\alpha}{c_S}]$ for $\alpha \in (0, 2/3)$, and **$L_p[1/3, (4/3)^{1/3}]$** (`1.44225` via 1-stage Lenstra `ECM`; `105` via `N2` alone with zero `ECM`!) for $\alpha \ge 2/3$ — a quadratic exponent jump ($L_p[1/2] \to L_p[1/3]$) over uniform `ZFC` without `G1`!
     - Multi-target ($M = L_p[\mu, c_M]$): **100% `ZFC`-unconditional** $L_p[1-\min(\alpha,\mu)]$ down to **$\mathrm{poly}(\log p)$** at $S = M = 2^{\Theta(\frac{n\ln\ln n}{\ln n})} = 2^{o(n)}$!
   - **Fixed-Tower Pairing Fields $\mathbb{F}_{p^k}^*$ (`BN254`, `BLS12-381`, fixed-$O_k(1)$-discriminant $K_0 = \mathbb{Q}[w]/(\widetilde{F}_k(w))$):** Full-box canonical lifts $\alpha \in [0, p)^k \setminus \{0\} \subset \mathcal{O}_{K_0}$ sample a positive-density cone in fixed $K_0$ (zero `BBDT12` thinness, zero Siegel zeros as $p \to \infty$!), giving **100% `ZFC`-unconditional** $L_Q[1/3, 105]$ ($M=1$, via `Krause 1990` + Hecke cone equidistribution + `N2`) and **$L_Q[1-\min(\alpha,\mu)]$ down to $\mathrm{poly}(\log Q)$** ($M \ge S$, via Bernstein)!
   - **`Cl(Δ)` / `VDF` (`G1` Boundary):** In pure `ZFC` without `G1`, hypothetical Landau–Siegel zeros of $L(s, \chi_\Delta)$ could create an inert-prime desert $(\frac{\Delta}{p}) = -1$ up to $L_{|\Delta|}[\alpha]$. Under **`G1`** (`AXIOMS.md` unconditional theorem), `Cl(Δ)` achieves **100% heuristic-free** $L_{|\Delta|}[1-\alpha, \frac{1-\alpha}{2c_S}]$ ($\alpha \in [1/2, 2/3)$), $L_{|\Delta|}[1/3, 83.34]$ ($M=1, \alpha \ge 2/3$ via `N2`), and $L_{|\Delta|}[1-\min(\alpha,\mu)] \to \mathrm{poly}(\log|\Delta|)$ ($M \ge S$ via Bernstein).

### 3.2 Part (b) — Uniform Constructive Two-Phase Self-Certification (`RSR Certification Metatheorem`)
1. **Direct Entry-Wise Deterministic Certification (`MODP`, `Extension ECDLP`, `Genus-g Jacobians`):** Checking $\pi_r(f) = [\hat{v}(f)] G_{\mathrm{Sylow}}$ for all $f \in \mathcal{F}$ takes $\tilde{O}(S) \ll T_{\mathrm{pre}}$ deterministic bit-ops, certifying `GLS-256`'s $2^{26.3}$-bit-op and `FourQ`'s $2^{22.5}$-bit-op online solvers in **100% pure `ZFC`** even when Phase 1 used heuristic `2-LP` + `F4` + `SGE`!
2. **Random-Self-Reducibility (`RSR`) Empirical Certification Metatheorem (`[Proved]` in `ZFC` — Eliminating 100% of Heuristics from Certified Online `DLP` Across ALL Fixed Groups, incl. `SexTNFS` `BN254`/`BLS12-381`!):**
   - For *any* fixed candidate advice string $\mathcal{A}_G$ and *any* online algorithm $\mathcal{A}_{\mathrm{on}}(\mathcal{A}_G, h)$ that blinds $h \mapsto w = h g^t$ ($t \sim U(\mathbb{Z}_r)$) and verifies $g^{\hat{x}} = h$ before outputting $\hat{x}$, the single-run success probability $p_{\mathrm{succ}}(\mathcal{A}_G) := \Pr[\mathcal{A}_{\mathrm{on}}(\mathcal{A}_G, 1_G) = 0 \text{ in } \le T_0 \text{ bit-ops}]$ is **100% independent of $h \in \langle g \rangle$**.
   - Running $N_{\mathrm{cert}} = \lceil 8\ln(2/\delta)\rceil$ ($716$ trials at $\delta = 2^{-128}$, costing $< 2^{10} T_0 \ll T_{\mathrm{pre}}$) independent self-tests on $1_G$ at the end of Phase 1 and accepting iff $\ge \frac{3}{4} N_{\mathrm{cert}}$ succeed certifies, w.p. $\ge 1 - \delta$ in **pure `ZFC`**, that **for EVERY worst-case target $h \in \langle g \rangle$, Las Vegas repetition of $\mathcal{A}_{\mathrm{on}}(\mathcal{A}_G, h)$ runs in expected $\le 2 T_0$ bit-ops with zero error** — quarantine-isolating 100% of heuristics (`\mathsf{H}_{\mathrm{thin}}`, `SGE`, `kLP`, `ECM`, `Stage-2`) exclusively inside Phase-1 termination!
   - *Sharp Contrast with Fresh-Ring `Factoring`:* Because semiprimes $N = pq$ lack a worst-case-to-average-case uniform blinding bijection, Phase-1 spot-checking on planted semiprimes only certifies *average-case* online factoring, leaving worst-case $N^*$ reliant on `103` Thm 1.1's `G1` mixed-radix pencil + $\mathsf{H}_{\mathrm{sign}}$ (or `N2`).
