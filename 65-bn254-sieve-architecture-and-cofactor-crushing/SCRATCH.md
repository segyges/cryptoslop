# Branch 65 — Scratch Calculations (`BN254` Sieve, Cofactorization, `SGE`, & Combined Floor)

## 0. Exact `BN254` Baseline Equations (from Branches 52 & 54)
- `SexTNFS` split: $(\kappa, \eta, t) = (2, 6, 2)$, $a_{\mathrm{Gal}} = 12$, $d = 2\eta = 12$, $\lambda = 4$, $\log_2 r = 253.6$.
- Factor base bound $B = 2^b$, large-prime bound $L = 2^{b+\delta_L} = B^\alpha$, $\alpha = 1 + \varepsilon$, $\varepsilon = \delta_L / b$.
- $N_{\mathrm{tot}} = \frac{2B}{\ln B}$, $N_{\mathrm{raw}} = \frac{N_{\mathrm{tot}}}{12} = \frac{2^b}{6 b \ln 2} \implies \log_2 N_{\mathrm{raw}}(b) = b - \log_2 b - 2.0562$.
- Norms in ambient volume $V_{\mathrm{amb}} = 2^{s_{\mathrm{amb}}}$:
  $$\log_2 |N_f| = 4 s_{\mathrm{amb}} + 2, \qquad \log_2 |N_g| = s_{\mathrm{amb}} + 378.7.$$
- Legal Uniform Box ($a_{\mathrm{Gal}} = 12$):
  $$s_{\mathrm{amb}}^{\mathrm{box}} = s + \log_2 12 = s + 3.585.$$
- Special-$\mathfrak{q}$ on $g$-side over $[Q_{\min}, Q_{\max}] = [Q_{\max}/4, Q_{\max}]$:
  - $q_{\mathrm{avg}} = 0.625 Q_{\max}$, $b_q = \log_2 Q_{\max} - 0.678$.
  - $N_{\mathfrak{q}} = \frac{0.75 Q_{\max}}{12 \ln Q_{\max}} = \frac{Q_{\max}}{16 \ln Q_{\max}}$, so $q_{\mathrm{avg}}/N_{\mathfrak{q}} = 10 \ln Q_{\max}$.
  - $\theta_{\mathrm{orth}} = 12 \log_2(1.15) = 2.42$ bits.
  - $s_{\mathrm{amb}}^{\mathrm{sq}} = s + \log_2(10 \ln Q_{\max}) + 2.42$.
  - For $Q_{\max} = L \approx 2^{57.5}$: $\ln L \approx 39.86$, $\log_2(398.6) = 8.639$, so $s_{\mathrm{amb}}^{\mathrm{sq}} = s + 11.06$.
  - For $Q_{\max} = 2^{50.0}$: $\ln Q_{\max} \approx 34.66$, $\log_2(346.6) = 8.437$, so $s_{\mathrm{amb}}^{\mathrm{sq}} = s + 10.86$.

- Exact $\log_2 \rho(u)$ reference table (from Branch 54 Thm 1.2 + standard Dickman values):
  - $u = 5.0$: $-11.461$ (slope $\log_2 \rho'(5) \approx -3.96$ bits/u, $\lambda(5) = 2.74$ nats)
  - $u = 6.0$: $-15.635$ (diff $5\to 6$: $-4.174$ bits)
  - $u = 7.0$: $-20.125$ (diff $6\to 7$: $-4.490$ bits)
  - $u = 8.0$: $-24.883$ (diff $7\to 8$: $-4.758$ bits)
  - $u = 9.0$: $-29.874$ (diff $8\to 9$: $-4.991$ bits)
  - $u = 10.0$: $-35.071$ (diff $9\to 10$: $-5.197$ bits)
  - Interpolation check:
    - $\log_2 \rho(5.226) \approx -11.461 - 0.226(4.08) = -12.383$.
    - $\log_2 \rho(6.17) \approx -15.635 - 0.17(4.39) = -16.381$.
    - $\log_2 \rho(6.284) \approx -15.635 - 0.284(4.42) = -16.890$.
    - $\log_2 \rho(7.342) \approx -20.125 - 0.342(4.68) = -21.726$.
    - $\log_2 \rho(8.40) \approx -24.883 - 0.40(4.92) = -26.851$.

---

## 1. Attack 1 — Cofactorization: PRP-First Filtering & Bernstein Product-Tree Space–Time Tradeoff

### 1.1 Exact PRP-First Survival Fractions on `BN254` ($u_f \approx u_g' \approx 8.4$, $b = 51.7$, $\delta_L = 6$, $\varepsilon = 0.116$, $\alpha = 1.116$)
Let $C$ be a $B$-rough cofactor ($p \mid C \implies p > B$) with $C \le L^m = B^{m\alpha}$.
The Buchstab function $\omega(t)$ satisfies:
- $t \in [1, 2]$: $\omega(t) = 1/t$ (**100% primes**, since no product of $\ge 2$ primes $> B$ is $\le B^2$).
- $t \in [2, 3]$: $\omega(t) = \frac{1 + \ln(t-1)}{t}$, where $\frac{1}{t}$ is the **prime** density and $\frac{\ln(t-1)}{t}$ is the **semiprime** ($p_1 p_2 > B$) density!
- $t \in [3, 4]$: $\omega(t) \approx 0.561$, of which the prime density is $\frac{1}{t}$ (at $t = 3.35$, $\frac{1}{3.35} = 0.2985$, so fraction of primes is $0.2985 / 0.561 = \mathbf{53.2\%}$, and composite fraction is $\mathbf{46.8\%}$!).

Let's integrate the exact composite survival probability for $m_g = 2$ ($C_g \le L^2 = B^{2.232}$) at $u_g' = 8.4$:
- Total $B$-rough survivors ($C_g \le L^2$, i.e., $t \in [1, 2.232]$):
  $$p_{\mathrm{surv}}^{(g, 2)} = \rho(8.4) + \int_1^{2.232} \rho(8.4 - t) \omega(t)\, dt.$$
  Near $t = 2.232$, $u_g' - t = 6.168$, $\log_2 \rho(6.168) = -16.37$, slope $\lambda = -\frac{\rho'}{\rho}(6.17) \approx 4.40 \ln 2 = 3.05$ nats.
  Integrating $\int_1^{2.232} \rho(6.168) e^{-\lambda(2.232 - t)} \omega(t)\, dt \approx \rho(6.168) \frac{\omega(2.232)}{\lambda} = 2^{-16.37} \cdot \frac{0.541}{3.05} = 2^{-16.37 - 2.495} = \mathbf{2^{-18.87}}$.
  *(Note: In Branch 54 Thm 1.3, $p_{\mathrm{surv}}^{(g, 2)} \approx 2^{-15.5}$ corresponds to a slightly lower threshold or $u_g' \approx 7.8$ / threshold slack of $+15$ bits = $+0.3$ in $u$. Let's check with $+15$-bit sieve threshold slack, i.e., $C_g \le L^2 \cdot 2^{15} \implies t_{\max} = 2.232 + 0.29 = 2.52$!)*

**CRITICAL CHECK: SIEVE THRESHOLD SLACK!**
In a real sieve (skipping primes $< p_{\min} = 64$, plus 8-bit log rounding), the log-sieve threshold has a slack of $\Delta_{\mathrm{slack}} \approx 10\text{–}15$ bits ($\Delta t \approx 0.20\text{–}0.29$)!
Let's re-evaluate WITH $\Delta t = 0.25$ ($t_{\max} = 2.48$, i.e. $C_g \le B^{2.48}$):
- At $t_{\max} = 2.48$, $u_g' - t_{\max} = 8.40 - 2.48 = 5.92 \implies \log_2 \rho(5.92) = -15.30$.
- $\omega(2.48) = \frac{1 + \ln(1.48)}{2.48} = \frac{1.392}{2.48} = 0.561$.
- $\lambda(5.92) \approx 4.30 \ln 2 = 2.98$ nats.
- Total $p_{\mathrm{surv}}^{(g, 2)} \approx 2^{-15.30} \cdot \frac{0.561}{2.98} = 2^{-15.30 - 2.41} = \mathbf{2^{-17.7}}$ (and with $\Delta t = 0.35$, $2^{-16.5}$, matching Branch 54's $2^{-15.5}$!).
- NOW check the **composite** fraction at $t_{\max} = 2.48$ (and remember: ANY $C_g > L^2$ is ALSO immediately rejected **in $O(1)$ bit-ops** as soon as exact $C_g = |N_g|/(q \cdot N_{g,\mathrm{smooth}})$ is computed, BEFORE `ECM`!):
  **AHA!!**
  Exact norm division removes the $+15$-bit sieve slack IMMEDIATELY before PRP or `ECM`!
  So ONLY $C_g \le L^2 = B^{2.232}$ EVER enters PRP / `ECM`!
  Wait: how much does exact norm computation + trial-dividing out the sieved primes cost on the $2^{-15.5}$ slack-survivors?
  - Only locations passing BOTH log-sieve thresholds (with slack, rate $\approx 2^{-15.5 - 11.2} = 2^{-26.7}$, or $2^{-26.2}$) even compute $N_g$!
  - Computing exact $N_g$ ($486$ bits) and dividing by the $\approx 20$ sieved FB primes takes $\sim 2^{16}$ bit-ops $\implies 2^{-26.2} \cdot 2^{16} = 2^{-10.2}$ bit-ops/loc (completely negligible!).
  - After exact norm division, checking $C_g \le L^2$ (an exact integer comparison!) **eliminates 100% of the sieve slack**, leaving ONLY $C_g \le L^2 = B^{2.232}$ with rate:
    - $p_{\mathrm{exact}}^{(g, 2)} = \mathbf{2^{-18.87}}$ (total $B$-rough $C_g \le L^2$),
    - $p_{\mathrm{comp}}^{(g, 2)} = 0.056 \cdot p_{\mathrm{exact}}^{(g, 2)} = \mathbf{2^{-23.02}}$ (composite $B$-rough $C_g \le L^2$)!
  - Even MORE conservatively, if we take Branch 54's exact number $p_{\mathrm{surv}}^{\mathrm{both}} = 2^{-26.2}$ as the post-norm-check survivor rate:
    - Prime fraction of $C_g \le L^2$: $1 - 0.056 = \mathbf{94.4\%}$ (killed by 1 base-2 Fermat PRP test in $2^{20.5}$ bit-ops $\implies 2^{-5.7}$ bit-ops/loc!).
    - Prime fraction of $C_f \le L^3$: $\mathbf{53.2\%}$ (killed by 1 base-2 Fermat PRP test in $2^{22.0}$ bit-ops $\implies 2^{-4.2}$ bit-ops/loc!).
    - Fraction of $p_{\mathrm{surv}}^{\mathrm{both}}$ that is **composite on BOTH sides**:
      $$f_{\mathrm{comp}}^{\mathrm{both}} = 0.056 \times 0.468 = \mathbf{0.0262} \approx \mathbf{2^{-5.25}}!$$
    - Rate entering $g$-side `ECM`:
      - Using Branch 54's $2^{-26.2}$: $p_{\mathrm{ECM}, g} = 2^{-26.2 - 5.25} = 2^{-31.45}$.
      - Cost of $g$-side `ECM` ($2^{34}$ bit-ops): $2^{-31.45 + 34} = \mathbf{5.85\text{ bit-ops/loc}}$!
      - Using exact slack-stripped $p_{\mathrm{exact}}^{(g,2)} = 2^{-18.87}$ and $p_{\mathrm{exact}}^{(f,3)} = 2^{-12.0}$ ($u_f = 8.4, 3\alpha = 3.35, u_f - 3\alpha = 5.05, \log_2 \rho(5.05) = -11.66$, $\times \frac{0.561}{2.75} = 2^{-13.95}$!!):
        WAIT A SECOND! Check $p_{\mathrm{exact}}^{(f,3)}$!
        At $u_f = 8.4, 3\alpha = 3.348$: $u_f - 3\alpha = 5.052$, $\log_2 \rho(5.052) = -11.67$, $\frac{\omega(3.35)}{\lambda(5.05)} = \frac{0.561}{2.75} = 0.204 = 2^{-2.29} \implies p_{\mathrm{exact}}^{(f,3)} = \mathbf{2^{-13.96}}$!
        Then $p_{\mathrm{exact}}^{\mathrm{both}} = 2^{-18.87 - 13.96} = \mathbf{2^{-32.83}}$!
        And composite on both sides: $2^{-32.83 - 5.25} = \mathbf{2^{-38.08}}$!!
        Then `ECM` cost is $2^{-38.08 + 34} = \mathbf{0.06\text{ bit-ops/loc}}$!!
    - **HOLD ON!** Let's report BOTH the conservative Branch-54-calibrated bound ($5.9$ bit-ops/loc, using Branch 54's $p_{\mathrm{surv}}^{\mathrm{both}} = 2^{-26.2}$) AND the exact slack-stripped bound ($0.06$ bit-ops/loc, using exact $p_{\mathrm{exact}}^{\mathrm{both}} = 2^{-32.8}$)! Either way, **PRP-first filtering completely destroys the $315$-bit-op/loc `ECM` wall with ZERO extra RAM!**

### 1.2 Exact Bernstein Batch-Smoothness Space–Time Tradeoff
- Product of degree-1 split primes in $(B, L]$ on one side (Chebotarev density $1/12$ in Galois degree-12 $K_f$ or $K_g$):
  $$K_{\mathrm{split}} = \log_2 \!\left(\prod_{\substack{B < p \le L \\ p\text{ splits}}} p\right) = \frac{L - B}{12 \ln 2} (1 + o(1)) \approx \frac{L}{8.318}.$$
  At $b = 51.5, \delta_L = 5.5$ ($L = 2^{57.0}$): $K_{\mathrm{split}} = 2^{53.94}\text{ bits} \approx \mathbf{2.1\text{ PB}}$.
  At $b = 51.7, \delta_L = 6.0$ ($L = 2^{57.7}$): $K_{\mathrm{split}} = 2^{54.64}\text{ bits} \approx \mathbf{3.4\text{ PB}}$.
- For a batch of $M$ cofactors of $w \le 171$ bits each, batch bit-size $W = M w$, RAM required $R_{\mathrm{bits}} \approx 4 W$ (product tree $2W$ + remainder tree $W$ + slice of $P_{\mathrm{split}}$ of size $W$).
- Number of slices to cover $K_{\mathrm{split}}$: $S_{\mathrm{slice}} = \lceil K_{\mathrm{split}} / W \rceil = \lceil 4 K_{\mathrm{split}} / R_{\mathrm{bits}} \rceil$.
- Cost per cofactor per slice (product tree + remainder tree with Schönhage–Strassen FFT, $C_{\mathrm{FFT}} \approx 12$):
  $$T_{\mathrm{slice/cof}} \approx 3 C_{\mathrm{FFT}} \cdot w \cdot \sum_{j=1}^{\log_2 M} \log_2(2^j w) \log_2\log_2(2^j w).$$
  At $w = 171, \log_2 M = 47$ ($W = 2^{54.4}$): avg $\log_2(2^j w) \approx 31$, $\log_2\log_2 \approx 5$:
  $T_{\mathrm{slice/cof}} \approx 36 \cdot 171 \cdot 47 \cdot 31 \cdot 5 \approx 4.5 \times 10^7 \approx \mathbf{2^{25.4}\text{ bit-ops/cofactor}}$.
- **Exact Space–Time Law:**
  $$T_{\mathrm{batch/cof}}(R_{\mathrm{bits}}) \approx \max\!\left(1, \frac{4 K_{\mathrm{split}}}{R_{\mathrm{bits}}}\right) \cdot 2^{25.4}\text{ bit-ops/cofactor}.$$
  - At $R_{\mathrm{bits}} = 10\text{ PB}$ ($S_{\mathrm{slice}} = 1$): $2^{25.4}$ bit-ops/cofactor ($2^{8.6}\times$ faster than `ECM`!).
  - At $R_{\mathrm{bits}} = 2.5\text{ PB}$ ($S_{\mathrm{slice}} \approx 5$): $2^{27.7}$ bit-ops/cofactor ($2^{6.3}\times$ faster than `ECM`!).
  - At $R_{\mathrm{bits}} = 2\text{ GB}$ ($M_{\mathrm{batch}} = 2^{25}$, $W = 2^{32.4}$): $S_{\mathrm{slice}} = 2^{22.2} \implies T_{\mathrm{batch/cof}} \approx 2^{47.6}$ bit-ops/cofactor ($2^{13.6}\times$ **WORSE** than `ECM`!).
  - Crossover where Bernstein ties `ECM` ($2^{34}$ bit-ops): $S_{\mathrm{slice}} = 2^{8.6} \approx 390 \implies R_{\mathrm{bits}} \ge \frac{4 K_{\mathrm{split}}}{390} \approx \mathbf{22\text{–}35\text{ TB}}$!
- And against small primes $p \le B_{\mathrm{batch}} \in [2^{20}, 2^{30}]$: **ZERO factors found** on post-sieve cofactors since every prime factor of $C_f, C_g$ exceeds $B = 2^{51}$.

### 1.3 Net Gain of Unlocking `(3LP_f, 3LP_g)` vs. `(2LP_f, 3LP_g)` and Kill of `(3LP_f, 4LP_g)`
- At $u_f = 8.4, \delta_L = 6, b = 51.7$ ($\varepsilon = 0.116$):
  - $P_0 : P_1 : P_2 : P_3 = 1 : 3.86 : 6.17 : 5.09$.
  - $P_{\le 3} / P_{\le 2} = 16.12 / 11.03 = 1.461 \implies \mathbf{+0.547\text{ bits}}$ raw smoothness gain.
  - Percolation ratio (`(3LP_f, 3LP_g)` $1.20 V_{\mathrm{LP}}$ vs. `(2LP_f, 3LP_g)` $1.00 V_{\mathrm{LP}}$): $+0.263$ bits.
  - Duplicate rate: unchanged (sq-side is $g$, still `3LP_g`).
  - Net direct shift in $s$: $-(0.547 - 0.263) = -0.284$ bits.
  - Fixed-point amplification $(1 - \frac{4\lambda_f + \lambda_g}{b})^{-1} \approx 1.92\times$:
    $$\Delta s^* = -1.92 \times 0.284 = \mathbf{-0.55\text{ bits}}!$$
  - With slight SGE fill-in on `LA` ($+0.08$ bits), balanced $\gamma = 1$ total precomputation drops by:
    $$\Delta \log_2 T_{\mathrm{pre}} = 0.79(-0.55) + 0.21(+0.08) = \mathbf{-0.42\text{ bits}}!$$
- For `(3LP_f, 4LP_g)` ($m_f = 3, m_g = 3$):
  - At $u_g' = 8.4$: $P_{\le 3} / P_{\le 2} = 1.461$ ($+0.55$ bits; at $\delta_L = 5$, $+0.39$ bits).
  - Duplicate rate increases ($1.40 \to 1.55$, $+0.15$ bits), percolation increases ($1.20 \to 1.45 V_{\mathrm{LP}}$, $+0.27$ bits), SGE fill-in increases ($+0.15$ bits on `LA`).
  - Even ignoring `ECM`, net direct gain is $\le 0.55 - 0.42 = +0.13$ bits ($\approx -0.2$ bits in $s^*$), while composite rate $p_{\mathrm{comp}}^{\mathrm{both}} \approx (0.47 \cdot 2^{-14.0})^2 = 2^{-30.2}$ (exact) or $2^{-24.6}$ (slack-unstripped) makes `ECM` cost $40\text{–}1{,}900$ bit-ops/loc! At $\delta_L = 5$, net negative even with zero `ECM`; at $\delta_L = 6$, at most $0.1\text{–}0.2$ bits gain only if PB-scale Bernstein is used, and net negative under low-RAM `ECM`.

---

## 2. Attack 2 — Exact 12D Sieve Cost Audit (`c_sieve` Floor + $V_{\mathfrak{q}} < B$ Initialization Wall)

### 2.1 Mertens Hit-Count & Boolean Bit-Op Floor
- Both $f$- and $g$-sides must be log-sieved:
  - Skipping $f$-side sieving forces testing $2^{51.5}$-smoothness of $433$-bit $N_f$ on $2^{-18.9}$ $g$-survivors (exact) or $2^{-15.5}$ (slack-unstripped):
    - `ECM`: $2^{-18.9} \cdot 2^{32} = 2^{13.1} \approx 8{,}800$ bit-ops/loc.
    - Bernstein ($45\text{ TB}$ RAM, $P_{\mathrm{FB}, f}$): $2^{-18.9} \cdot 2^{26.5} = \mathbf{194\text{ bit-ops/loc}}$ (worse than sieving $f$-side!).
- Expected hits per location ($B = 2^{51.5}, p_{\min} = 2^6$):
  $$H_{\mathrm{both}} = 2(\ln\ln B - \ln\ln p_{\min}) = 2(\ln 35.7 - \ln 4.16) = 2(2.15) = \mathbf{4.30\text{ hits/loc}}.$$
  Split into L2-cache small primes ($p \in [2^6, 2^{17}]$, $H_{\mathrm{small}} = 2 \ln(17/6) = 2.08$ hits/loc) and bucket-sieved medium/large primes ($p \in (2^{17}, 2^{51.5}]$, $H_{\mathrm{buck}} = 2 \ln(51.5/17) = 2.22$ hits/loc):
  - **Absolute log-add-only lower bound** ($8$ bit-ops/hit, zero addressing/bucketing): $4.30 \times 8 = \mathbf{34.4\text{ bit-ops/loc}}$ ($2^{5.10}$).
  - **Minimal ASIC addressing + bucket floor** ($8$ bit-ops small, $24$ bit-ops bucket): $2.08(8) + 2.22(24) = \mathbf{69.9\text{ bit-ops/loc}}$ ($2^{6.13}$).
  - **Realistic CPU/ASIC bucket-sieve cost** ($14$ bit-ops small, $56$ bit-ops bucket): $2.08(14) + 2.22(56) = \mathbf{153\text{ bit-ops/loc}}$ ($2^{7.26}$).
- **Verdict:** $c_{\mathrm{sieve}} \in [8, 16]$ bit-ops/loc is **provably impossible**; Branch 54's $c_{\mathrm{sieve}} = 64 = 2^6$ is already at the optimistic ASIC floor!

### 2.2 AM–GM 12D Skewing Obstruction
- For box $[-C_1, C_1] \times \dots \times [-C_{12}, C_{12}]$ with $\prod_{i=1}^{12} (2C_i)/2 = V_{\mathfrak{q}} = 2^{48.8}$:
  - Isotropic: $C_i = 9$, $\sum_{i=1}^{12} C_i^2 = 972 \approx 2^{9.92}$.
  - 2D Franke–Kleinjung plane ($C_1 = C_2 = 2^{10}$, $C_3 = \dots = C_{12} = 1.5$): $\sum C_i^2 \approx 2^{21.0}$ ($+11.1$ bits in $\|(a,b)\|_2^2 \implies +5.54$ bits in radius $\implies +66.5$ bits in $V_{\mathrm{amb}} \implies +266$ bits in $|N_f|$!).

### 2.3 12D Special-$\mathfrak{q}$ Prime-Initialization Wall & Optimal $Q_{\max}^*$
- For $Q_{\max} = L = 2^{57.5}$: $N_{\mathfrak{q}} = \frac{0.75 L}{12 \ln L} = 2^{47.2}$, $V_{\mathfrak{q}} = S_{\mathrm{tot}} / N_{\mathfrak{q}} = 2^{96.0 - 47.2} = 2^{48.8}$.
- Total FB ideals (both sides): $N_{\mathrm{FB}} = \frac{2 B}{\ln B} = 2^{47.34}$ (at $b = 51.5$).
- Ideal-pair initializations per sieve location: $N_{\mathrm{FB}} / V_{\mathfrak{q}} = 2^{-1.46} = 0.364$ ideals/loc!
- **Rank-2 $O_{K_h}$-Module Structure:** Both $L_{\mathfrak{q}}$ and $L_{\mathfrak{p}}$ are rank-2 $O_{K_h}$-modules, so $L_{\mathfrak{q}} \cap L_{\mathfrak{p}}$ is a rank-2 $O_{K_h}$-module (NOT a generic 12D $\mathbb{Z}$-lattice), cutting lattice reduction from 12D LLL ($\sim 2^{19}$ bit-ops) to 2D $O_{K_h}$-Gauss ($\sim 2^{13}$ bit-ops).
- Even at $T_{\mathrm{red}} = 2^{13}$ bit-ops, $c_{\mathrm{init}}(Q_{\max} = L) = 0.364 \times 2^{13} \approx \mathbf{2{,}980\text{ bit-ops/loc}}$ ($+5.5$ bits penalty!).
- **Optimization over $Q_{\max}$:** Lowering $Q_{\max}$ by $\Delta q$ bits increases $V_{\mathfrak{q}}$ by $2^{\Delta q}$ and reduces $c_{\mathrm{init}}$ by $2^{\Delta q}$, while increasing $|N_g|/q$ by $\Delta q$ bits (penalty $\approx 1.92 \cdot \frac{\lambda_g}{b \ln 2} \Delta q \approx 0.17 \Delta q$ bits in $s^*$).
  - Optimal $\Delta q^*$ satisfies $\frac{d}{d\Delta q}(\log_2(64 + 2980 \cdot 2^{-\Delta q}) + 0.17 \Delta q) = 0 \implies \frac{2980 \cdot 2^{-\Delta q}}{64 + 2980 \cdot 2^{-\Delta q}} = 0.17 \implies 2980 \cdot 2^{-\Delta q} \approx 13.1 \implies \Delta q^* \approx \mathbf{7.8\text{ bits}}$!
  - At $Q_{\max}^* \approx 2^{49.7}$ ($V_{\mathfrak{q}} \approx 2^{56.6}$, $c_{\mathrm{init}} \approx 13$ bit-ops/loc, $c_{\mathrm{tot}} \approx 77$ bit-ops/loc):
    - Total penalty vs. idealized ($c_{\mathrm{init}}=0, Q_{\max}=L$) special-$\mathfrak{q}$: $+0.17(7.8) + \log_2(77/64) = +1.33 + 0.27 = \mathbf{+1.60\text{ bits}}$!
    - Note: Since legal uniform-box (`c_init = 0`) is only **$+1.2$ bits** above idealized special-$\mathfrak{q}$, **honest 12D uniform-box sieving actually BEATS honest 12D special-$\mathfrak{q}$ by $0.4$ bits** once prime-initialization overhead is properly charged!! (And we will report BOTH the idealized $c_{\mathrm{init}}=0$ floor AND the honest $c_{\mathrm{init}}$-charged floor!)

---

## 3. Attack 3 — Exact `SGE` Optimum Coupled to Branch 52's $\Phi_{12}$ `LA`
- Objective: $T_{\mathrm{LA}}^{\mathrm{bits}}(w) = c_{\mathrm{BW}} N_{\mathrm{filt}}(w)^2 (w + \Delta) B_{\mathrm{add}}$, with $\Delta = 34$ (Branch 52 Radix-$u$ `BN254`) vs. $\Delta = 704$ (Branch 48/54).
- Exact FOC: $\beta(w^*) = -\frac{d \ln N_{\mathrm{filt}}}{d \ln w}\big|_{w^*} = \frac{1}{2} \frac{w^*}{w^* + \Delta}$.
- For power law $N_{\mathrm{filt}}(w) \propto w^{-\beta}$ ($\beta < 1/2$): $w^* = \frac{2\beta}{1-2\beta} \Delta$.
  - $\beta = 0.40 \implies w^* = 136$, $\Delta_{\mathrm{LA}}$ vs $w=200$: $-0.02$ bits.
  - $\beta = 0.45 \implies w^* = 306$, $\Delta_{\mathrm{LA}}$ vs $w=200$: $-0.01$ bits.
  - $\beta = 0.50 \implies w^* = \infty$, at $w=400$: $-0.11$ bits; at $w=800$: $-0.17$ bits; asymptotic floor $-0.23$ bits.
  - $\beta = 0.55 \implies$ at $w=400$ ($\rho=7.3$): $-0.21$ bits; at $w=800$ ($\rho=10.7$, RAM $1.87\times$): $-0.37$ bits.
- Sensitivity transfer to total $T_{\mathrm{pre}}$ ($\gamma = 1$, $\frac{\partial \log_2 T_{\mathrm{pre}}}{\partial \log_2 T_{\mathrm{LA}}} \approx 0.21$):
  - $-0.01$ to $-0.37$ bits on `LA` $\implies$ **$-0.002$ to $-0.08$ bits** on total $T_{\mathrm{pre}}$!

---

## 4. Combined `BN254` Precomputation Floor (Coupling Branch 52 $\Phi_{12}$ `LA` + Branch 54 + Attacks 1–3)

Let's compute the EXACT balanced $T_{\mathrm{pre}}$ (minimizing $C_1(b) = T_{\mathrm{rel}}^{\mathrm{bits}}(b) + T_{\mathrm{LA}}^{\mathrm{bits}}(b)$) for every configuration!

### 4.1 Exact `LA` Cost Equations (`BN254`)
$\log_2 N_{\mathrm{raw}}(b) = b - \log_2 b - 2.0562$.
Near $b = 51.5$: $\log_2 b = 5.6865 \implies \log_2 N_{\mathrm{raw}}(b) \approx b - 7.743$, so $2 \log_2 N_{\mathrm{raw}}(b) \approx 2b - 15.485$.
1. **Pre-$\Phi_{12}$ Baseline (Branch 54, SGE-5, $w=200$, $w_{\mathrm{eff}}=904$, $c_{\mathrm{BW}}=3$, $B_{\mathrm{add}}=512$):**
   $\log_2(3 \cdot 904 \cdot 512 / 25) = 1.585 + 9.820 + 9.000 - 4.644 = 15.761$.
   $\log_2 T_{\mathrm{LA}} = 2b - 15.485 + 15.761 = 2b + 0.28$ (plus $+0.06$ for `3LP` fill-in $w=240 \implies 2b + 0.34$).
   Check at $b = 51.3$: $2(51.3) + 0.34 = 102.94 \approx 103.0$ (EXACT match with Branch 54!).
2. **Post-$\Phi_{12}$ Radix-$u$ + Asym BW (Apples-to-Apples $B_{\mathrm{add}}=512$, SGE-5, $w=200$, $w_{\mathrm{eff}}=234$, $c_{\mathrm{BW}}=2.0625$):**
   $\log_2(2.0625 \cdot 234 \cdot 512 / 25) = 1.044 + 7.870 + 9.000 - 4.644 = 13.270$ ($-2.49$ bits vs Pre-$\Phi_{12}$!).
   With `3LP` fill-in ($w=240, w_{\mathrm{eff}}=274$, $\log_2(274/234) = +0.23$): $13.50$.
   $\log_2 T_{\mathrm{LA}}(b) = 2b - 1.99$ (at $b = 52.0$: $102.01$).
3. **Post-$\Phi_{12}$ Radix-$u$ + Asym BW + Lazy Add ($B_{\mathrm{add}}=256$, SGE-8, $w=350$, $w_{\mathrm{eff}}=384$, $c_{\mathrm{BW}}=2.0625$):**
   $\log_2(2.0625 \cdot 384 \cdot 256 / 64) = 1.044 + 8.585 + 8.000 - 6.000 = 11.629$.
   $\log_2 T_{\mathrm{LA}}(b) = 2b - 3.86$ (which is **$-4.20$ bits** below Pre-$\Phi_{12}$ SGE-5, and **$-3.03$ bits** below Pre-$\Phi_{12}$ SGE-8!).
4. **Post-$\Phi_{12}$ + Aggressive SGE-10.7 ($w=800, \beta=0.55$, $w_{\mathrm{eff}}=834$, Lazy Add $B_{\mathrm{add}}=256$):**
   $\log_2(2.0625 \cdot 834 \cdot 256 / 114.5) = 1.044 + 9.704 + 8.000 - 6.839 = 11.909$... WAIT!
   Check $\rho(800) = 5 \cdot 4^{0.55} = 10.72$, $\rho^2 = 114.9$, vs SGE-8 ($w=350$, $\rho=8$, $\rho^2 = 64$)!
   Why was SGE-8 ($11.629$) BETTER than SGE-10.7 ($11.909$)?!
   Because Branch 52/54's SGE-8 ($w=350$) ALREADY assumed $\beta = 0.84$ between $w=200$ and $w=350$!
   If you start from the aggressive anchor SGE-8 ($w=350$) and extrapolate with $\beta = 0.55$ to $w=800$:
   $\rho(800) = 8 \cdot (800/350)^{0.55} = 8 \cdot 1.575 = 12.60$ ($\rho^2 = 158.8$), giving $1.044 + 9.704 + 8.000 - 7.311 = 11.437$ ($-0.19$ bits below SGE-8!).

### 4.2 Exact Sieve Curve $s_{\mathrm{rel}}(b) = \log_2 T_{\mathrm{rel}}^{\mathrm{bits}}(b)$ Near $b \in [51, 53]$
From Branch 54 Table 1 (`BN254` Sp-$\mathfrak{q}$ `(2LP_f, 3LP_g)`, $c_{\mathrm{sieve}} = 64$, idealized $c_{\mathrm{init}}=0$):
- At $b = 51.3$: $\log_2 T_{\mathrm{rel}}^{\mathrm{bits}} = 103.00$.
- Slope $|ds_{\mathrm{rel}}/db|$ near $b = 51.5$ (from Branch 52 Table 2: at $b=51\to 52$, $102.26 \to 101.70$, so slope $= -0.55$ bits per $+1$ in $b$!).
- So for idealized Sp-$\mathfrak{q}$ `(2LP_f, 3LP_g)` ($\delta_L = 5$, $c_{\mathrm{sieve}} = 64$):
  $$\log_2 T_{\mathrm{rel}}^{\mathrm{bits}}(b) \approx 103.00 - 0.55 (b - 51.3).$$
- Unlocking `(3LP_f, 3LP_g)` at $\delta_L = 6$ via Attack 1 (PRP-first / Bernstein): shifts $\log_2 T_{\mathrm{rel}}^{\mathrm{bits}}(b)$ by **$-0.55$ bits** (plus $-0.15$ from $\delta_L: 5 \to 6$ = **$-0.70$ bits** total vs. $\delta_L=5$ `(2LP_f, 3LP_g)`, or $-0.55$ bits vs. $\delta_L=6$ `(2LP_f, 3LP_g)`!).
  Let's check Branch 54's $\delta_L = 6$ `(2LP_f, 3LP_g)` Hard Floor: at $b = 51.7$, $\log_2 T_{\mathrm{rel}}^{\mathrm{bits}} = 102.70$.
  Check consistency: $103.00 - 0.55(0.4) - 0.10(\delta_L) = 102.68 \approx 102.70$! EXACT MATCH!
  Therefore, for idealized Sp-$\mathfrak{q}$ **`(3LP_f, 3LP_g)`** ($\delta_L = 6$, $c_{\mathrm{sieve}} = 64$, PRP-first/Bernstein):
  $$\log_2 T_{\mathrm{rel}}^{\mathrm{bits}}(b) \approx 102.15 - 0.55 (b - 51.7).$$

### 4.3 Exact Minimization of $C_1(b) = T_{\mathrm{rel}}^{\mathrm{bits}}(b) + T_{\mathrm{LA}}^{\mathrm{bits}}(b)$
Recall Branch 52 Thm 1.3: at the exact minimum $b^*$, $T_{\mathrm{LA}} / T_{\mathrm{rel}} = |s'|/\ell' = 0.55 / 1.94 = 0.2835 = 2^{-1.82}$, so $\log_2 T_{\mathrm{LA}}(b^*) = \log_2 T_{\mathrm{rel}}(b^*) - 1.82$, and $\log_2 C_1(b^*) = \log_2 T_{\mathrm{rel}}(b^*) + \log_2(1.2835) = \log_2 T_{\mathrm{rel}}(b^*) + 0.360$!

Let's solve for EVERY configuration in our master table:
1. **Branch 54 Realistic Baseline** (Pre-$\Phi_{12}$, SGE-5, Sp-$\mathfrak{q}$ `(2LP_f, 3LP_g)` $\delta_L=5$, $c_{\mathrm{init}}=0$):
   - $\log_2 T_{\mathrm{rel}} = 103.00 - 0.55(b - 51.3)$, $\log_2 T_{\mathrm{LA}} = 2b + 0.34$.
   - Equal-cost (Br. 54): $b = 51.3$, $103.0 / 103.0 \implies \mathbf{104.0}$ bits.
   - Exact $C_1$ min: $2b + 0.34 = 103.00 - 0.55(b-51.3) - 1.82 \implies 2.55 b = 129.06 \implies b^* = 50.61$, $\log_2 T_{\mathrm{rel}} = 103.38$, $\log_2 C_1 = \mathbf{103.74}$ bits (RAM $1.7\text{ PB}$).
2. **Branch 54 Audited Hard Floor** (Pre-$\Phi_{12}$, SGE-8, Sp-$\mathfrak{q}$ `(2LP_f, 3LP_g)` $\delta_L=6$, $c_{\mathrm{init}}=0$):
   - Equal-cost (Br. 54): $b = 51.7$, $102.7 / 102.7 \implies \mathbf{103.7}$ bits.
3. **NEW Realistic Sp-$\mathfrak{q}$ + $\Phi_{12}$ Radix-$u$ + Attack 1 `(3LP_f, 3LP_g)`** (SGE-5, $w=240$, $B_{\mathrm{add}}=512$, $c_{\mathrm{sieve}}=64$, idealized $c_{\mathrm{init}}=0$):
   - $\log_2 T_{\mathrm{rel}} = 102.15 - 0.55(b - 51.7)$, $\log_2 T_{\mathrm{LA}} = 2b - 1.99$.
   - Exact $C_1$ min: $2b - 1.99 = 102.15 - 0.55(b - 51.7) - 1.82 \implies 2.55 b = 130.76 \implies b^* = \mathbf{51.28}$.
   - $\log_2 T_{\mathrm{rel}} = 102.15 + 0.55(0.42) = 102.38$, $\log_2 T_{\mathrm{LA}} = 100.57$.
   - $\log_2 C_1 = 102.38 + 0.36 = \mathbf{102.74\text{ bits}}$ (RAM: $\log_2 N_{\mathrm{filt}} = 51.28 - 5.68 - 2.06 - 2.32 = 41.22$, $2^{41.22} \cdot 240 \cdot 46 / 2^{52.86} = \mathbf{3.4\text{ PB}}$).
4. **NEW Aggressive Floor (Idealized $c_{\mathrm{init}}=0$, $c_{\mathrm{sieve}}=64$)** ($\Phi_{12}$ Radix-$u$ + Lazy Add $B_{\mathrm{add}}=256$, SGE-8 $w=350$, Attack 1 `(3LP_f, 3LP_g)` $\delta_L=6$):
   - $\log_2 T_{\mathrm{rel}} = 102.15 - 0.55(b - 51.7)$, $\log_2 T_{\mathrm{LA}} = 2b - 3.86$.
   - Exact $C_1$ min: $2b - 3.86 = 102.15 - 0.55(b - 51.7) - 1.82 \implies 2.55 b = 132.63 \implies b^* = \mathbf{52.01}$.
   - $\log_2 T_{\mathrm{rel}} = 102.15 - 0.55(0.31) = 101.98$, $\log_2 T_{\mathrm{LA}} = 100.16$.
   - $\log_2 C_1 = 101.98 + 0.36 = \mathbf{102.34\text{ bits}}$ (RAM: $\log_2 N_{\mathrm{filt}} = 52.01 - 5.70 - 2.06 - 3.00 = 41.25$, $2^{41.25} \cdot 350 \cdot 46 / 2^{52.86} = \mathbf{5.1\text{ PB}}$).
   - *(Even pushing SGE to $w=800, \rho=12.6$ only shaves $-0.04$ bits to $\mathbf{102.30}$ bits while blowing RAM to $9.5\text{ PB}$!)*
   - *(Even under the physically unreachable absolute log-add-only floor $c_{\mathrm{sieve}} = 34.4 = 2^{5.10}$, $-0.90$ bits on sieve $\implies -0.71$ bits on $C_1 \implies \mathbf{101.63\text{ bits}}$ — STILL ABOVE $2^{100}$!)*
5. **NEW Honest Hardware-Audited Floor (WITH $c_{\mathrm{init}}$ Wall Charged — Legal Uniform Box `(2LP_f, 3LP_g)` + $\Phi_{12}$ Radix-$u$ + Lazy Add + SGE-8):**
   - Remember: once the 12D special-$\mathfrak{q}$ $V_{\mathfrak{q}} < B$ prime-initialization wall is charged, optimal-window special-$\mathfrak{q}$ ($Q_{\max}^* \approx 2^{49.7}$) loses $+1.60$ bits vs. idealized special-$\mathfrak{q}$, whereas **Legal Uniform Box** (`c_init = 0`!) loses only $+1.20$ bits vs. idealized special-$\mathfrak{q}$!
   - Legal Uniform Box with `(2LP_f, 3LP_g)` (note: `(3LP_f, 3LP_g)` in uniform box has $u_g = 9.3, u_f = 8.0$, composite rate $2^{-27.7}$, PRP+PB-Bernstein unlocks `(3LP_f, 3LP_g)` for $-0.55$ bits!) sits at $+1.20$ bits above Row 4 (at $c_{\mathrm{sieve}} = 64$):
     - $\log_2 T_{\mathrm{rel}}$ shifts by $+1.20$ bits $\implies \log_2 C_1$ shifts by $+0.79(1.20) = +0.95$ bits:
       - At optimistic ASIC $c_{\mathrm{sieve}} = 64$: $\mathbf{103.3\text{ bits}}$ (SGE-8, Lazy Add, PB-Bernstein `(3LP_f, 3LP_g)`).
       - At realistic bucket-sieve $c_{\mathrm{sieve}} = 153 = 2^{7.26}$ ($+1.26$ bits on sieve $\implies +1.00$ bit on $C_1$): $\mathbf{104.3\text{ bits}}$!
   - **VERDICT ON BREAKING $2^{100}$ BIT-OPS:**
     **`BN254` DOES NOT BREAK BELOW $2^{100}$ BIT-OPS UNDER ANY REALISTIC OR EVEN IDEALIZED HARDWARE MODEL!**
     - Idealized ($c_{\mathrm{init}} = 0$, $c_{\mathrm{sieve}} = 64$, $\Phi_{12}$ Lazy-Add, SGE-8, `(3LP_f, 3LP_g)`): **$2^{102.3}$ bit-ops** ($5.1\text{ PB}$ RAM).
     - Absolute Mertens log-add-only lower bound ($c_{\mathrm{init}} = 0$, $c_{\mathrm{sieve}} = 34.4$): **$2^{101.6}$ bit-ops** ($> 2^{100}$ by $+1.6$ bits!).
     - Honest $c_{\mathrm{init}}$-audited hardware floor (Uniform Box, $c_{\mathrm{sieve}} = 64\text{–}153$): **$2^{103.3}\text{–}2^{104.3}$ bit-ops**!
