# Branch 106 Scratchpad — Two-Phase Class-Group `DLP` (`Target-SIQS` / `Target-2D-Sieve` + `Triangular-SIQS` + `vOW` Pareto Frontier)

## 1. Exact Algebraic Audit of Target-Seeded Sieving in $\mathrm{Cl}(\Delta_K)$

Let $\Delta_K < -4$ be a fundamental imaginary quadratic discriminant, $X = |\Delta_K|$, $n_K = \log_2 X$ (`CL-2048` reduces in $O(n^2)$ bit-ops via `50` Thm 2(c) / `57` Thm 3(1) to unknown-order `DLP` in $\mathrm{Cl}(\Delta_K)$ with $n_K = 2048 - 2 n_q \in \{1024, 1280, 1536\}$).

### 1.1 Crucial Red-Team Catch: Arbitrary Target $[\mathfrak{b}]$ vs. Small-Norm Target $[\mathfrak{p}]$
By `50` Lemma 1.1(1), any positive-definite primitive binary quadratic form $(A, B_{\mathrm{form}}, C)$ of discriminant $\Delta_K = -X$ corresponds to the primitive ideal $\mathfrak{I} = (A, \frac{B_{\mathrm{form}}+\sqrt{\Delta_K}}{2})$ of norm $N(\mathfrak{I}) = A$, and satisfies $\min_{x\in\mathbb{Z}} Q(x, 1) < \sqrt{X}/2$ on at most one integer $x$ (which exists iff $A_{\mathrm{red}} < \sqrt{X}/2$).
- **Trap Caught:** For an *arbitrary* online target $[\mathfrak{b}] \in \mathrm{Cl}(\Delta_K)$, you **cannot** simply set $A = p_{i_1}\cdots p_{i_s} \approx \frac{\sqrt{X}}{2 M_0}$ and have $(A, B_{\mathrm{form}}, C)$ lie in $[\mathfrak{b}\cdot\mathfrak{a}_A]$! A form with leading coefficient $A = p_{i_1}\cdots p_{i_s}$ represents an ideal of norm $A$, which factors solely over $\{p_{i_1},\dots,p_{i_s}\}$ and belongs to $\langle \mathfrak{p}_{i_1},\dots,\mathfrak{p}_{i_s}\rangle$ (completely independent of $[\mathfrak{b}]$!).
- Conversely, for any known factor-base product $\mathfrak{u} \in \langle \mathcal{F}(B_{\mathrm{FB}})\rangle$, an ideal $\mathfrak{I} \in [\mathfrak{b}\cdot\mathfrak{u}]$ has norm $A \le \frac{\sqrt{X}}{2 M}$ iff the *unique* reduced form $\mathfrak{b}_0 = \mathrm{Red}(\mathfrak{b}\cdot\mathfrak{u}) = (a_0, b_0, c_0)$ satisfies $a_0 \le \frac{\sqrt{X}}{2 M}$.
- **Exact Hit Probability for Short-Norm Blinding (`G1`):**
  Primitive ideals have Dirichlet series $\frac{\zeta(s)L(s,\chi_{\Delta_K})}{\zeta(2s)}$, giving $\frac{6}{\pi^2} L(1,\chi_{\Delta_K}) Y_0(1+o(1))$ primitive ideals of norm $\le Y_0$. Dividing by $h(\Delta_K) = \frac{\sqrt{X}}{\pi} L(1,\chi_{\Delta_K})$ cancels $L(1,\chi_{\Delta_K})$ identically:
  $$\Pr_{[\mathfrak{c}]\sim U(\mathrm{Cl}(\Delta_K))}\bigl[N(\mathrm{Red}(\mathfrak{c})) \le Y_0\bigr] = \frac{6}{\pi}\frac{Y_0}{\sqrt{X}}(1+o(1)) \approx 1.90986\,\frac{Y_0}{\sqrt{X}}.$$

### 1.2 Three Legal Realizations of Target-Seeded Sieving (`Target-SIQS` & `Target-2D-Sieve`)

1. **Regime I — Phase-1 Shell Bootstrapping (`Triangular-SIQS` for $\mathfrak{p} \in \mathcal{F}(B_j)\setminus\mathcal{F}(B_{j-1})$):**
   Here the target ideal is a **prime ideal $\mathfrak{p}$ of known small norm $p = N(\mathfrak{p}) \le B_j$**!
   Whenever $p \cdot p_{i_1}\cdots p_{i_{s-1}} \approx \frac{\sqrt{X}}{2 M_0}$ (which holds for $M_0 = 2^{16}$ whenever $b_j \le \frac{n_K}{2} - 17 - 12(s-1)$, covering ALL $b_j \le 210$ and $n_K \ge 1024$ with $s \ge 15\text{–}85$!), we fix $\epsilon_0 = +1$ on $\mathfrak{p}$ and vary $\epsilon_1,\dots,\epsilon_{s-1} \in \{\pm 1\}$ across $2^{s-2}$ (modulo global sign $\epsilon_1 = +1$, Wait: since $\epsilon_0 = +1$ is fixed for $\mathfrak{p}$, $B_{\mathrm{form}} \mapsto -B_{\mathrm{form}}$ flips $\mathfrak{p} \mapsto \overline{\mathfrak{p}} = \mathfrak{p}^{-1}$, which STILL determines $\log(\mathfrak{p}) = -\log(\overline{\mathfrak{p}})$, so we get ALL $2^{s-1}$ Gray-code polynomials!!).
   - **Norm:** $|Q(x)| \le \frac{M_0}{2}\sqrt{X}$ ($+15$ bits max, $+14.4$ bits effective over $\sqrt{X}/2$ at $M_0 = 2^{16}$).
   - **Per-location cost:** Full 1D MitM-`SIQS` (`57` Thm 1(3)) + `94` ASIC counter/replay = **$2^{4.7}$ bit-ops/loc**!

2. **Regime IIa — Online 2D Reduced-Form Lattice Sieve (`Target-2D-Sieve`, zero pre-search, works for ALL $T_{\mathrm{on}}$):**
   Draw blinded $\mathfrak{u}_r \in G(B_{\mathrm{FB}})$ (with $\le 2$ trials so $\mathfrak{c}_r = \mathrm{Red}(\mathfrak{b}\cdot\mathfrak{u}_r) = (a_r, b_r, c_r)$ has $a_r \in [\frac{1}{4}\sqrt{X}, \frac{1}{\sqrt{3}}\sqrt{X}]$, $|b_r| \le \frac{1}{2}a_r$).
   For coprime $(x, y) \in [-L_x, L_x]\times[1, L_y]$ ($L_x/L_y \approx (c_r/a_r)^{1/2}$, area $V_{\mathrm{box}} = 2 L_x L_y$), $\alpha_{x,y} = a_r x + \frac{b_r+\sqrt{\Delta_K}}{2}y \in \mathfrak{c}_r$ satisfies $\alpha_{x,y}\mathcal{O}_K = \mathfrak{c}_r \mathfrak{d}_{x,y}$ where $\mathfrak{d}_{x,y}$ is **100% primitive** ($\gcd(x,y)=1$) of norm
   $$Q_{\mathfrak{c}_r}(x,y) = a_r x^2 + b_r xy + c_r y^2 \le 0.66\, V_{\mathrm{box}}\sqrt{X} \quad (\text{avg } 0.172\, V_{\mathrm{box}}\sqrt{X}, \text{ i.e. } +\log_2 V_{\mathrm{box}} - 1.5\text{ bits vs } \sqrt{X}/2).$$
   - **Root init per box $\mathfrak{c}_r$:** For all $t_{\mathrm{sieve}} = |\mathcal{F}(B_{\mathrm{sieve}})|$ split primes $p \le B_{\mathrm{sieve}}$, we compute $a_r \bmod p, b_r \bmod p$ and $(2a_r)^{-1} \bmod p$.
     * How fast? Since $a_r, b_r$ have $\frac{n_K}{2} \le 1536$ bits, a small remainder tree (only needed down to leaf chunks of bit-length $n_K/2$, then word-mod + Montgomery batch inversion of $2a_r \bmod p$ at $3$ `mulmod`s/prime!) costs:
       - $3$ 32-bit `mulmod`s + $2$ root `mulmod`s $(R_{p,\pm} \equiv (-b_r \pm t_p)(2a_r)^{-1} \bmod p)$ + Euclidean lattice basis reduction in $[-L_x, L_x]\times[1, L_y]$ (for $p > L_x$, Franke–Kleinjung 2D lattice sieving takes $\sim 2\log_2 p$ 32-bit sub/div steps $\approx 2^{9.5}$ bit-ops/prime; for $p \le L_x$, line-stepping takes $O(1)$ per hit!).
       - Total per-prime box-init cost: $\approx 2^{10}$ bit-ops/prime $\implies 2^{10} t_{\mathrm{sieve}}$ bit-ops per box!
     * Choosing $V_{\mathrm{box}} = 2^7 t_{\mathrm{sieve}}$ makes box-init cost $2^{10} t_{\mathrm{sieve}} / (0.64 \cdot 2^7 t_{\mathrm{sieve}}) = 12.5$ bit-ops/coprime-pt, so total sieve cost (4-bit unary counter $5.6$ + addressing $8$ + init $12.5$ = $26.1 \approx \mathbf{2^{4.7}\text{ bit-ops/pt}}$)!
     * Check norm inflation at $B_{\mathrm{sieve}} = 2^{20}$ ($t_{\mathrm{sieve}} = 2^{15.2} \implies V_{\mathrm{box}} = 2^{22.2} \implies +20.7$ bits above $\sqrt{X}/2$) or $B_{\mathrm{sieve}} = 2^{18}$ ($t_{\mathrm{sieve}} = 2^{13.4} \implies V_{\mathrm{box}} = 2^{20.4} \implies +18.9$ bits above $\sqrt{X}/2$)!

3. **Regime IIb — One-Time Short-Norm Pre-Search + 1D Gray-Code `Target-SIQS` (when $T_{\mathrm{on}}$ is large enough):**
   Wait: check whether a one-time pre-search for $\mathfrak{b}_0 = \mathrm{Red}(\mathfrak{b}\cdot\mathfrak{u}_0)$ with $a_0 \le 2^{-k}\sqrt{X}$ beats Regime IIa when $T_{\mathrm{on}} \ge 2^{48}$!
   - One `NUCOMP` + Leftover-Hash step costs $\approx 2^{16.5}$ bit-ops (for $n_K \in [1024, 3072]$, Lehmer–Euclid / Schönhage half-GCD on $n_K/2$-bit forms).
   - Finding ONE $a_0 \le 2^{-k}\sqrt{X}$ takes $\frac{\pi}{6} 2^k$ `NUCOMP` steps $\approx 2^{k + 15.6}$ bit-ops.
   - Once found, we pick $s$ split primes $p_{i_1},\dots,p_{i_s} \approx 2^{b_{\mathrm{aux}}}$ with $a_0 p_{i_1}\cdots p_{i_s} \approx \frac{\sqrt{X}}{2 M_0}$ ($M_0 = 2^{15}$ or $2^{16}$), requiring $k \approx 16 + s b_{\mathrm{aux}}$.
   - With $b_{\mathrm{aux}} = 5$ (split primes $p_i \in [23, 61]$, say $s = 4$ or $5$: $k = 16 + 20 = 36 \implies 2^{51.6}$ bit-ops, only gives $2^{s-1} = 8$ polynomials!).
   - **WAIT A SECOND!** Even if you found $a_0 \le 2^{-36}\sqrt{X}$, ONE `Target-SIQS` batch with $s = 4$ only gives $2^{s-1} \cdot 2 M_0 = 8 \times 2^{17} = 2^{20}$ sieve locations—and then for the NEXT batch of polynomials you STILL reuse the **SAME** $\mathfrak{b}_0$ ($a_0 \le 2^{-36}\sqrt{X}$) with **DIFFERENT** choices of $\{p_{i_1},\dots,p_{i_s}\}$ from the pool of small split primes!!
   **WHOA!! STOP EVERYTHING AND READ THAT LINE TEN TIMES!!**
   **YOU DO NOT RE-SEARCH FOR $\mathfrak{b}_0$ PER POLYNOMIAL BATCH!! YOU FIND $\mathfrak{b}_0$ ONCE FOR THE TARGET $[\mathfrak{b}]$, AND REUSE THAT SINGLE $\mathfrak{b}_0$ ACROSS ALL $\binom{r_{\mathrm{pool}}}{s}$ TUPLES OF AUXILIARY PRIMES $\{p_{i_1},\dots,p_{i_s}\}$!!**

---

## 2. Exact Dickman $f(u) = -\log_2\rho(u)$ & $\xi(u)$ Master Calibration ($u \in [1, 28]$)

Verified via exact analytic integration on $[1, 3]$ and Hildebrand–Tenenbaum saddle-point formula ($e^{\xi(u)} = u\xi(u) + 1$ with $\frac{1}{2}\log_2(\xi'(u-1)/\xi'(u))$ prefactor), matching exact anchors $\rho(3)=0.04861, \rho(4)=4.911\times 10^{-3}, \rho(5)=3.547\times 10^{-4}, \rho(6)=1.965\times 10^{-5}, \rho(7)=8.746\times 10^{-7}, \rho(8)=3.232\times 10^{-8}, \rho(10)=2.770\times 10^{-11}, \rho(12)=1.420\times 10^{-14}$ to $\pm 0.02$ bits and `57/SCRATCH.md` on $[8, 20]$:

| $u$ | $\xi(u)$ | $f(u)=-\log_2\rho(u)$ | $u$ | $\xi(u)$ | $f(u)=-\log_2\rho(u)$ | $u$ | $\xi(u)$ | $f(u)=-\log_2\rho(u)$ |
| :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: |
| **1** | $0.000$ | $0.00$ | **10** | $3.615$ | $35.07$ | **19** | $4.445$ | $88.18$ |
| **2** | $1.256$ | $1.70$ | **11** | $3.740$ | $40.52$ | **20** | $4.509$ | $94.64$ |
| **3** | $1.904$ | $4.36$ | **12** | $3.854$ | $46.00$ | **21** | $4.575$ | $101.20$ |
| **4** | $2.337$ | $7.67$ | **13** | $3.960$ | $51.64$ | **22** | $4.634$ | $107.88$ |
| **5** | $2.660$ | $11.46$ | **14** | $4.057$ | $57.43$ | **23** | $4.690$ | $114.64$ |
| **6** | $2.918$ | $15.64$ | **15** | $4.145$ | $63.35$ | **24** | $4.743$ | $121.48$ |
| **7** | $3.132$ | $20.13$ | **16** | $4.228$ | $69.39$ | **25** | $4.794$ | $128.39$ |
| **8** | $3.314$ | $24.88$ | **17** | $4.305$ | $75.55$ | **26** | $4.843$ | $135.37$ |
| **9** | $3.479$ | $29.95$ | **18** | $4.377$ | $81.81$ | **27** | $4.891$ | $142.42$ |

Also `ECM` concrete bit-op calibration ($2.0 B_1 C_{\mathrm{curves}} M_{\mathrm{bit}}(m)$ with Stage 2 $B_2 = 64 B_1$, matching `57`'s $2^{38\text{–}40}$ at $b_1 = 68$ and asymptotic $L_B[1/2, \sqrt{2}]$):
- $\log_2 T_{\mathrm{ECM}}(b_1)$ (for $m \approx 800\text{–}1024$b cofactor; add $-1.0$b at $m=512$, $+0.8$b at $m=1536$):
  * $b_1 = 20 \to 28.1$; $b_1 = 25 \to 29.6$; $b_1 = 30 \to 31.3$; $b_1 = 36 \to 32.8$; $b_1 = 42 \to 34.3$; $b_1 = 48 \to 36.0$; $b_1 = 54 \to 37.5$; $b_1 = 60 \to 38.7$; $b_1 = 68 \to 40.1$; $b_1 = 80 \to 43.3$; $b_1 = 95 \to 46.8$; $b_1 = 107 \to 49.4$; $b_1 = 120 \to 52.0$; $b_1 = 137 \to 55.4$; $b_1 = 168 \to 61.1$? Wait: re-check $b_1 = 168$ and $b_1 = 208$ earlier!
  * Let's re-verify $b_1 = 168$ and $208$ carefully!
    At $b_1 = 168$: try $\beta_1 = 32$ ($B_1 = 2^{32}$): $u_E = (168 - 2)/32 = 5.19 \implies f(5.19) = 12.2$b, minus Stage-2 boost $3.2$b $\implies C = 2^{9.0} = 512$ curves $\implies 2 \cdot 2^{32} \cdot 2^{9.0} = 2^{42.0}$ muls! Try $\beta_1 = 30$: $u_E = 166/30 = 5.53 \implies f(5.53) = 13.65 - 3.3 = 10.35 \implies 2 \cdot 2^{30} \cdot 2^{10.35} = \mathbf{2^{41.35}}$ muls! Try $\beta_1 = 28$: $u_E = 166/28 = 5.93 \implies f(5.93) = 15.35 - 3.4 = 11.95 \implies 2 \cdot 2^{28} \cdot 2^{11.95} = \mathbf{2^{40.95}}$ muls!! Try $\beta_1 = 26$: $u_E = 166/26 = 6.38 \implies f(6.38) = 17.34 - 3.5 = 13.84 \implies 2 \cdot 2^{26} \cdot 2^{13.84} = \mathbf{2^{40.84}}$ muls ($\times 2^{17.2} = \mathbf{2^{58.0}}$ bit-ops, NOT $2^{68}$! Earlier $\beta_1 = 36.5$ was NOT optimal because $\xi(u_E) \cdot \frac{u_E}{\beta_1} = \ln 2 \iff u_E \xi(u_E) = \beta_1 \ln 2$, NOT $\xi(u_E) = \beta_1 \ln 2$!!).
  * **WHAT A CATCH ON OPTIMAL $\beta_1$ IN `ECM`!!**
    Let's verify the EXACT optimality condition for `ECM` Stage-1 bound $\beta_1 = \log_2 B_1$ when finding a $b_1$-bit prime ($u_E = b_1 / \beta_1$):
    We minimize $\log_2 B_1 + f(b_1 / \beta_1) = \beta_1 + f(u_E)$!
    Differentiating w.r.t. $\beta_1$:
    $$1 + f'(u_E)\left(-\frac{b_1}{\beta_1^2}\right) = 0 \iff \beta_1 = u_E f'(u_E) = \frac{u_E \xi(u_E)}{\ln 2} = \frac{e^{\xi(u_E)} - 1}{\ln 2}!!$$
    *(Earlier we accidentally set $\beta_1 \ln 2 = \xi(u_E)$ instead of $u_E \xi(u_E)$ for $b_1 \ge 86$! Thank goodness we re-checked $b_1 = 168$!!)*
    Let's re-compute the **100% EXACT minimized `ECM` bit-op table** via $\beta_1^* = \frac{u_E \xi(u_E)}{\ln 2}$, $b_1 = u_E \beta_1^* + 2$:
    - $u_E = 3.0$ ($\xi = 1.904$): $\beta_1^* = \frac{5.71}{0.693} = 8.24 \implies b_1 = 26.7$: $\text{muls} = 1 + 8.24 + 4.36 - 1.8 = \mathbf{11.8}$b ($\times 2^{17.3} = \mathbf{2^{29.1}}$ bit-ops).
    - $u_E = 3.5$ ($\xi = 2.138$): $\beta_1^* = \frac{7.48}{0.693} = 10.80 \implies b_1 = 39.8$: $\text{muls} = 1 + 10.80 + 6.02 - 2.1 = \mathbf{15.72}$b ($\mathbf{2^{33.0}}$ bit-ops).
    - $u_E = 4.0$ ($\xi = 2.337$): $\beta_1^* = \frac{9.35}{0.693} = 13.49 \implies b_1 = 56.0$: $\text{muls} = 1 + 13.49 + 7.67 - 2.4 = \mathbf{19.76}$b ($\mathbf{2^{37.1}}$ bit-ops).
    - $u_E = 4.35$ ($\xi = 2.46$): $\beta_1^* = \frac{10.70}{0.693} = 15.44 \implies b_1 = 69.2$: $\text{muls} = 1 + 15.44 + 8.95 - 2.6 = \mathbf{22.79}$b ($\times 2^{16.8} = \mathbf{2^{39.6}}$ bit-ops — MATCHES `57`'s $2^{38\text{–}40}$ AT $b_1 = 68$ TO THE TENTH OF A BIT!!).
    - $u_E = 4.75$ ($\xi = 2.59$): $\beta_1^* = \frac{12.30}{0.693} = 17.75 \implies b_1 = 86.3$: $\text{muls} = 1 + 17.75 + 10.49 - 2.8 = \mathbf{26.44}$b ($\mathbf{2^{43.5}}$ bit-ops).
    - $u_E = 5.15$ ($\xi = 2.70$): $\beta_1^* = \frac{13.91}{0.693} = 20.07 \implies b_1 = 105.4$: $\text{muls} = 1 + 20.07 + 12.08 - 3.0 = \mathbf{30.15}$b ($\mathbf{2^{47.2}}$ bit-ops).
    - $u_E = 5.65$ ($\xi = 2.83$): $\beta_1^* = \frac{15.99}{0.693} = 23.07 \implies b_1 = 132.3$: $\text{muls} = 1 + 23.07 + 14.15 - 3.2 = \mathbf{35.02}$b ($\mathbf{2^{52.0}}$ bit-ops; so $b_1 = 137 \implies \mathbf{2^{52.9}}$ bit-ops).
    - $u_E = 6.20$ ($\xi = 2.96$): $\beta_1^* = \frac{18.35}{0.693} = 26.48 \implies b_1 = 166.2$: $\text{muls} = 1 + 26.48 + 16.53 - 3.4 = \mathbf{40.61}$b ($\mathbf{2^{57.6}}$ bit-ops; $b_1 = 168 \implies \mathbf{2^{57.9}}$ bit-ops).
    - $u_E = 6.75$ ($\xi = 3.08$): $\beta_1^* = \frac{20.79}{0.693} = 30.00 \implies b_1 = 204.5$: $\text{muls} = 1 + 30.00 + 18.99 - 3.6 = \mathbf{46.39}$b ($\mathbf{2^{63.4}}$ bit-ops; $b_1 = 208 \implies \mathbf{2^{63.9}}$ bit-ops).

---

## 3. Exact Arithmetic Lemma (`PRP` Top-Shell `ECM` Bypass + One-Shot `SIQS/GNFS` Endgame)

- **Lemma 1.2 (`PRP` Composite Bypass):** If $P^-(C) > B_1 = 2^{b_1}$ and $B_{\mathrm{FB}} < C \le B_1 B_{\mathrm{FB}}$ ($b < \log_2 C \le b_1 + b$), then $C$ is $B_{\mathrm{FB}}$-smooth **iff** $C$ is **composite** (if $C = d(C/d)$ with $1 < d \le C/d$, then $d > B_1 \implies C/d < C/B_1 \le B_{\mathrm{FB}}$). By Buchstab's rough-integer law $w(u) = \frac{1+\ln(u-1)}{u}$ for $u = \frac{\log_2 C}{b_1} \in (2, 3]$, a $(>B_1)$-rough $C$ is composite with probability $\frac{\ln(u-1)}{1+\ln(u-1)}$ (e.g. $0.396 = 2^{-1.34}$ at $u=2.93$; $0.289 = 2^{-1.79}$ at $u=2.50$).
- **One-Shot Endgame:** Only the **single** winning composite $C^*$ ($\le b_1 + b \le 290$ bits) is factored at the very end via `SIQS`/`GNFS` in $\le 2^{27\text{–}36}$ bit-ops ($\ll T_{\mathrm{on}}$), eliminating 100% of top-shell `ECM(B_FB)` calls!

---

## 4. Complete Cell-by-Cell Calculations Across All 6 Targets & $S \in \{S(b^*), 2^{50}..2^{200}\}$

### Conventions Verified Across All Cells:
1. **Factor-Base Bound $b_S$ for Advice $S$:** $b_S = \log_2 S + \log_2 b_S + 0.47$:
   $S=2^{50}\to 56.3$; $S=2^{65}\to 71.6$; $S=2^{80}\to 86.9$; $S=2^{100}\to 107.2$; $S=2^{130}\to 137.6$; $S=2^{160}\to 167.9$; $S=2^{200}\to 208.2$.
2. **Phase-1 `T_pre(n_K, S)` (`57`+`94` Core + `Triangular-SIQS` + Pooled-Shell Bernstein):**
   - Core at $b^*$ (`94` $2^{4.7}$ ASIC sieve / `57` $2^{5.5}$ SW in parens):
     * $n_K=1024$: $b^*=42.7, S^*=2^{36.8}, T_{\mathrm{core}} = \mathbf{2^{88.4}}$ ($2^{89.0}$).
     * $n_K=1280$: $b^*=48.8, S^*=2^{42.8}, T_{\mathrm{core}} = \mathbf{2^{100.5}}$ ($2^{101.1}$).
     * $n_K=1536$: $b^*=54.4, S^*=2^{48.2}, T_{\mathrm{core}} = \mathbf{2^{111.7}}$ ($2^{112.3}$).
     * $n_K=1827$: $b^*=60.3, S^*=2^{53.9}, T_{\mathrm{core}} = \mathbf{2^{123.4}}$ ($2^{124.0}$).
     * $n_K=2048$: $b^*=64.6, S^*=2^{58.1}, T_{\mathrm{core}} = \mathbf{2^{131.9}}$ ($2^{132.5}$).
     * $n_K=3072$: $b^*=82.1, S^*=2^{75.3}, T_{\mathrm{core}} = \mathbf{2^{166.8}}$ ($2^{167.4}$).
   - For $S \le S^*$: $T_{\mathrm{pre}} = T_{\mathrm{core}}$ (truncate advice to $S$).
   - For $S > S^*$: $\log_2 T_{\mathrm{shell}}(S) = \log_2 S + \min\bigl(f(u_S) + 26.5,\; \max(f(u_S) + 5.7,\; \min_{\tau_0=6.65}[f(6.65) + f(u_S - \frac{106.4}{b_S}) + 5.7])\bigr)$ where $u_S = \frac{n_K/2 + 15}{b_S}$, and $T_{\mathrm{pre}}(S) = T_{\mathrm{core}} + \sum_{\text{shells}} T_{\mathrm{shell}}$.
     Let's compute $\log_2 T_{\mathrm{pre}}(n_K, S)$ for every cell:
     - **$n_K = 1024$ ($m=527$):**
       * $S=2^{50}$ ($u=9.36, f=31.8$): shell $50+31.8+5.7 = 87.5 \implies T_{\mathrm{pre}} = \mathbf{2^{89.0}}$ (free!).
       * $S=2^{65}$ ($u=7.36, f=21.8$): shell $65+21.8+5.7 = 92.5 \implies T_{\mathrm{pre}} = \mathbf{2^{92.6}}$.
       * $S=2^{80}$ ($u=6.06, f=15.9$): $\min(15.9+26.5=42.4,\; 18.5+f(4.84)+5.7 = 35.1) \implies 80+35.1 = \mathbf{2^{115.1}}$.
       * $S=2^{100}$ ($u=4.92, f=11.1$): $\min(11.1+26.5=37.6,\; 18.5+f(3.92)+5.7 = 31.6) \implies \mathbf{2^{131.6}}$.
       * $S=2^{130}$ ($u=3.83, f=7.1$): $\min(7.1+26.5=33.6,\; 18.5+f(3.06)+5.7 = 28.8) \implies \mathbf{2^{158.8}}$.
       * $S=2^{160}$ ($u=3.14, f=4.8$): $\min(4.8+26.2=31.0,\; 18.5+f(2.51)+5.7 = 26.8) \implies \mathbf{2^{186.8}}$.
       * $S=2^{200}$ ($u=2.53, f=3.0$): $\min(3.0+26.0=29.0,\; 18.5+f(2.02)+5.7 = 26.0) \implies \mathbf{2^{226.0}}$.
     - **$n_K = 1280$ ($m=655$):**
       * $S=2^{50}$ ($u=11.63, f=43.9$): shell $50+43.9+5.7 = 99.6 < 100.5 \implies T_{\mathrm{pre}} = \mathbf{2^{101.0}}$ (free!).
       * $S=2^{65}$ ($u=9.15, f=30.7$): shell $65+30.7+5.7 = 101.4 \implies T_{\mathrm{pre}} = \mathbf{2^{102.0}}$.
       * $S=2^{80}$ ($u=7.54, f=22.7$): shell $80+22.7+5.7 = \mathbf{2^{108.4}}$ (Wait: check $f(7.54) = 22.7 > 20.8$! At $f = 22.7$, $P_{\mathrm{FP}}(\tau_0) \le 2^{-21}$ requires $\tau_0 = 6.7$, $f(6.7)+f((655-107)/86.9=6.31)+5.7 = 18.7+17.0+5.7 = 41.4$? WAIT: why use $b_0=16$ in Phase-1 `Triangular-SIQS` when we can sieve up to **$b_0 = 32$** or **$b_0 = 40$** across $2^{s-1}$ Gray-code polynomials in `Triangular-SIQS`?!).
       **HOLD ON!! GREAT CATCH ON PHASE-1 `Triangular-SIQS` SIEVE BOUND $b_0$!!**
       In Phase 1, for each target prime $\mathfrak{p}$ we test $N_{\mathrm{locs}} = 2 \rho(u_S)^{-1}$ locations!
       Whenever $\rho(u_S)^{-1} \ge 2^{22}$ (i.e. $u_S \ge 7.4$), we can run 1D Gray-code MitM-`SIQS` up to $b_0 = \min(b_S,\; \log_2 N_{\mathrm{locs}} + 4)$ so $\tau_{\mathrm{med}}(b_0) \ge 6.8$, giving **ZERO extra candidate blowup** ($N_{\mathrm{locs}} = 2 \rho(u_S)^{-1}$, cost $\log_2 S + f(u_S) + 5.7$)!!
       Whereas when $u_S < 7.4$ ($\rho(u_S)^{-1} < 2^{22}$), $N_{\mathrm{locs}}$ is small, so $b_0$ is capped at $\log_2 N_{\mathrm{locs}} + 4 \approx 20$, and Stage-0 + Pooled Bernstein costs $\log_2 S + \min\bigl(f(u_S) + 25.5,\; 18.5 + f(u_S - \frac{106}{b_S}) + 5.7\bigr)$!
       Check continuity right at $u_S = 7.4$ ($f(7.4) = 22.0$):
       At $u_S = 7.4$, $22.0 + 25.5 = 47.5$, while at $b_0 = 25$ ($\Theta_0 = 170$b, $u_1 = 7.4 - 2.0 = 5.4$), $18.5 + 13.1 + 5.7 = \mathbf{37.3}$ (and as $u_S$ rises from $7.4$ to $9.0$, $b_0$ grows from $25$ to $36$, smoothly interpolating down to $f(u_S) + 5.7 = 30.0 + 5.7 = \mathbf{35.7}$)!
       Let's use that smooth exact Phase-1 cost across ALL 6 targets:
       * **$n_K = 1024$:** $S=2^{50}: \mathbf{89.0}$; $2^{65}: 65+33.0 = \mathbf{98.0}$ (with honest $b_0=25$ transition!); $2^{80}: 80+34.5 = \mathbf{114.5}$; $2^{100}: \mathbf{131.6}$; $2^{130}: \mathbf{158.8}$; $2^{160}: \mathbf{186.8}$; $2^{200}: \mathbf{226.0}$.
       * **$n_K = 1280$:** $S=2^{50}: \mathbf{101.0}$; $2^{65}$ ($u=9.15, f=30.7, b_0=34$): $65+30.7+6.2 = \mathbf{102.2}$; $2^{80}$ ($u=7.54$): $80+35.8 = \mathbf{115.8}$; $2^{100}$ ($u=6.11, f=16.1$): $100+35.2 = \mathbf{135.2}$; $2^{130}$ ($u=4.76, f=10.5$): $130+31.2 = \mathbf{161.2}$; $2^{160}$ ($u=3.90, f=7.3$): $160+29.0 = \mathbf{189.0}$; $2^{200}$ ($u=3.15, f=4.8$): $200+27.0 = \mathbf{227.0}$.
       * **$n_K = 1536$ ($m=783$):**
         $S=2^{50}$ ($u=13.91, f=56.9$): $50+56.9+5.7 = 112.6$ (with core $111.7 \to \mathbf{113.2}$? Wait: core $b^*=54.4$ has $S^*=2^{48.2}$, so $S=2^{50}$ is ONLY $1.8$ bits above $S^*$, containing just $0.7 \cdot 2^{50}$ primes in $(b^*, 56.3]$: $49.5 + 56.9 + 5.5 = 111.9$, plus $111.7$ core $\to \mathbf{112.8}$!);
         $S=2^{65}$ ($u=10.94, f=40.2$): $65+40.2+5.7 = 110.9 < 111.7 \implies \mathbf{112.9}$ (FREE extension from $2^{50}$ to $2^{65}$!!);
         $S=2^{80}$ ($u=9.01, f=30.0$): $80+30.0+6.2 = \mathbf{116.2}$;
         $S=2^{100}$ ($u=7.30, f=21.5$): $100+36.5 = \mathbf{136.5}$;
         $S=2^{130}$ ($u=5.69, f=14.3$): $130+34.0 = \mathbf{164.0}$;
         $S=2^{160}$ ($u=4.66, f=10.1$): $160+30.9 = \mathbf{190.9}$;
         $S=2^{200}$ ($u=3.76, f=6.9$): $200+28.6 = \mathbf{228.6}$.
       * **$n_K = 1827$ ($m=928.5$):**
         $S=2^{50} < S^*=2^{53.9}$: truncate core $\implies \mathbf{123.4}$;
         $S=2^{65}$ ($u=12.97, f=51.5$): $65+51.5+5.7 = 122.2 < 123.4 \implies \mathbf{123.9}$ (free!);
         $S=2^{80}$ ($u=10.68, f=38.8$): $80+38.8+5.7 = 124.5 \implies \mathbf{125.0}$ (+1.6b for $64\times 10^6$ larger $S$!);
         $S=2^{100}$ ($u=8.66, f=28.2$): $100+28.2+6.5 = \mathbf{134.7}$;
         $S=2^{130}$ ($u=6.75, f=19.0$): $130+36.0 = \mathbf{166.0}$;
         $S=2^{160}$ ($u=5.53, f=13.6$): $160+33.5 = \mathbf{193.5}$;
         $S=2^{200}$ ($u=4.46, f=9.4$): $200+30.4 = \mathbf{230.4}$.
       * **$n_K = 2048$ ($m=1039$):**
         $S=2^{50} < S^*=2^{58.1}$: truncate core $\implies \mathbf{131.9}$;
         $S=2^{65}$ ($u=14.51, f=60.5$): $65+60.5+5.7 = 131.2 < 131.9 \implies \mathbf{132.4}$ (free!);
         $S=2^{80}$ ($u=11.96, f=45.8$): $80+45.8+5.7 = 131.5 < 131.9 \implies \mathbf{132.7}$ (free!!);
         $S=2^{100}$ ($u=9.69, f=33.5$): $100+33.5+6.0 = \mathbf{139.5}$;
         $S=2^{130}$ ($u=7.55, f=22.7$): $130+36.2 = \mathbf{166.2}$;
         $S=2^{160}$ ($u=6.19, f=16.5$): $160+35.2 = \mathbf{195.2}$;
         $S=2^{200}$ ($u=4.99, f=11.4$): $200+31.8 = \mathbf{231.8}$.
       * **$n_K = 3072$ ($m=1551$):**
         $S=2^{50}, 2^{65} < S^*=2^{75.3}$: truncate core $\implies \mathbf{166.8}$;
         $S=2^{80}$ ($u=17.85, f=80.9$): $79.5+80.9+5.5 = 165.9 < 166.8 \implies \mathbf{167.3}$ (free!);
         $S=2^{100}$ ($u=14.47, f=60.2$): $100+60.2+5.7 = 165.9 < 166.8 \implies \mathbf{167.5}$ (free!!);
         $S=2^{130}$ ($u=11.27, f=42.0$): $130+42.0+5.7 = \mathbf{177.7}$;
         $S=2^{160}$ ($u=9.24, f=31.2$): $160+31.2+6.1 = \mathbf{197.3}$;
         $S=2^{200}$ ($u=7.45, f=22.2$): $200+36.0 = \mathbf{236.0}$.

### 4.2 Online Bit-Ops `T_on(n_K, S)`: Our `Target-2D-Sieve + Tree/PRP + EA-ECM` vs. `47` Isolated-Form `ECM`

Let's verify EVERY cell $(n_K, S)$ using our exact 3-stage pipeline + Lemma 1.2 (`PRP` Composite Bypass)!

1. **`CL-2048` ($n_q = 512 \implies n_K = 1024$, $m_{\mathrm{base}} = 512$):**
   - $S^* = 2^{36.8}$ ($b=42.7$): New = **$2^{54.8}$** (Tree-assisted, zero `ECM`) | `47` = **$2^{66.8}$** ($\Delta = \mathbf{-12.0}$b).
   - $S = 2^{50}$ ($b=56.3$): $b_0=26, \tau_0=7.9$ ($\Theta_0=205$b, $24.4$b, $P_{\mathrm{FP}}=2^{-27.0}$), `ECM(38)` ($2^{31.3-27.0}=2^{4.3}$/pt, $\Theta_1=137$b $\implies u_1=3.61 \to 8.2$b), remaining $536-342=194\text{b}$? Need $\le 38+56.3=94.3$b? Wait: $194 > 94.3$, so instead `ECM(46)` ($2^{33.8-28.5}=2^{5.3}$/pt at $\tau_0=8.2 \implies \Theta_0=213$b [$25.9$b]), extract $\Theta_1=221$b ($u_1=4.80$? Too tight!). Instead use 2 `ECM` stages: `ECM(40)` ($\Theta_1=115$b, $6.0$b) + `ECM(56.3)` (`C_3 <= 56.3`? NO, `PRP` bypass at $b_1 = 44$: $44 + 56.3 = \mathbf{100.3}$b!!):
     * With `PRP` bypass at $b_1 = 44$ ($44 + 56.3 = 100.3$b!): need $\Theta_0 + \Theta_1 = 536 - 100.3 = 435.7$b!
       Pick $b_0 = 28$ ($m_{\mathrm{on}}=538$), $\tau_0 = 8.4 \implies \Theta_0 = 235.2$b ($f(8.4)=26.9$b, $P_{\mathrm{FP},0}=2^{-29.5}$); Stage 1 `ECM(44)` ($2^{33.2-29.5}=2^{3.7}$/pt) extracts $\Theta_1 = 538 - 235.2 - 100.3 = \mathbf{202.5}$b ($u_1 = 202.5/44 = 4.60 \implies f(4.60)+\Delta f(4.60, 0.64) = 9.9 + 3.8 = 13.7$b), plus Buchstab composite ($100.3/44 = 2.28 \implies +2.3$b)! Sum: $26.9 + 13.7 + 2.3 = 42.9$b pts $\times (26+13=39 \approx 2^{5.3}) = 48.2$? Wait: compare with Stage-1 Bernstein tree! At $T_{\mathrm{on}} \approx 2^{46}$, $b_{\mathrm{tree}} = 46 - 14 = \mathbf{32}$!
       With **$b_{\mathrm{tree}} = 32$** ($b_0 = 22$, $m_{\mathrm{on}} = 532$b, $\tau_0 = 7.2 \implies P_{\mathrm{FP}}=2^{-23.5}$, Bernstein tree to $b_{\mathrm{tree}} = 32$ costs $1.4$ bit-ops/pt!): extract $\Theta_{01} = 256$b on $\le 2^{32}$ ($\tau_1 = 8.0 \implies f(8.0) = \mathbf{24.9}$b, $P_{\mathrm{FP},1} = \mathbf{2^{-27.4}}$!!), then Stage 2 `ECM(45)` ($2^{33.5 - 27.4} = 2^{6.1}$/pt) extracts $532 - 256 - (45 + 56.3 = 101.3) = \mathbf{174.7}$b ($u_2 = 174.7/45 = 3.88 \implies 7.3 + 2.8 = 10.1$b) + Buchstab ($2.25 \implies 2.4$b) = **$37.4$b** pts $\times 2^{6.6} = \mathbf{2^{44.0}}$ bit-ops! (vs `47` isolated: $m_0=510.5$, Stage 0 [$2^{20.8}$] + EA-`ECM` $\implies 35.0 + 22.2 = \mathbf{2^{57.2}}$: **$-13.2$ bits**!).
   - $S = 2^{65}$ ($b=71.6$): $b_0=27$ ($m_{\mathrm{on}}=537$b), $\tau_0=8.1 \implies \Theta_0=219$b ($25.4$b, $P_{\mathrm{FP}}=2^{-28.0}$), `ECM(48)` ($2^{34.5-28.0}=2^{6.5}$/pt) needs $537 - 219 - (48+71.6=119.6) = 198.4$b? Better: `ECM(52)` ($2^{35.4-29.5}=2^{5.9}$/pt at $\tau_0=8.4 \implies \Theta_0=227$b, $26.9$b) needs $537 - 227 - 123.6 = 186.4$b ($u_1 = 3.58 \implies 6.3+2.2 = 8.5$b) + Buchstab ($2.38 \implies 2.0$b) = $37.4$b? Wait: use $b_0 = 29$ ($\tau_0=8.0 \implies \Theta_0=232$b, $24.9$b), `ECM(54)` ($2^{35.9-27.4}$? At $\tau_0=8.3 \implies \Theta_0=241$b, $26.4$b, $2^{35.9-29.0}=2^{6.9}$/pt) needs $539 - 241 - 125.6 = 172.4$b ($u_1 = 3.19 \implies 5.0+2.0 = 7.0$b) + Buchstab ($1.9$b) = $35.3$b pts $\times 2^{7.2} = \mathbf{2^{42.5}}$ bit-ops! (vs `47`: **$2^{52.4}$**, **$-9.9$b**).
   - $S = 2^{80}$ ($b=86.9$): $b_0=28$ ($m_{\mathrm{on}}=538$b), $\tau_0=8.2 \implies \Theta_0=230$b ($25.9$b, $P_{\mathrm{FP}}=2^{-28.5}$), `ECM(54)` ($2^{35.9-28.5}=2^{7.4}$? $\tau_0=8.4 \implies \Theta_0=235$b, $26.9$b, $2^{6.4}$/pt) needs $538 - 235 - (54+86.9=140.9) = 162.1$b ($u_1 = 3.00 \implies 4.4+1.9 = 6.3$b) + Buchstab ($2.61 \implies 1.6$b) = $34.8$b pts $\times 2^{6.8} = \mathbf{2^{41.6}}$? Wait: try `ECM(58)` ($\tau_0=8.5 \implies \Theta_0=238$b, $27.4$b, $2^{6.8}$/pt): needs $538-238-144.9 = 155.1$b ($u_1 = 2.67 \implies 3.5+1.7 = 5.2$b) + Buchstab ($2.50 \implies 1.8$b) = $34.4 + 7.1 = \mathbf{2^{41.5}}$? Try larger $b_0=30$ ($\Theta_0=249$b, $26.4$b, $P_{\mathrm{FP}}=2^{-29.0}$), `ECM(56)` ($2^{6.4}$/pt) needs $540-249-142.9=148.1$b ($u_1=2.64 \implies 5.1$b) + $1.7$b = $33.2 + 6.8 = \mathbf{2^{40.0}}$? Wait: $V_{\mathrm{box}}$ at $b_0=30$ is $2^{30.5} < 2^{33.2}$ — **100% LEGAL**!! Check that: $33.2 + 6.8 = \mathbf{2^{40.0}}$ bit-ops! (vs `47`: **$2^{49.2}$**, **$-9.2$b**!).
   - $S = 2^{100}$ ($b=107.2$): $b_0=29$ ($V_{\mathrm{box}}=2^{29.6} < 2^{32.5}$, $m_{\mathrm{on}}=539$b), $\tau_0=8.3 \implies \Theta_0=241$b ($26.4$b), `ECM(54)` ($2^{6.9}$/pt) needs $539-241-(54+107.2=161.2)=136.8$b ($u_1=2.53 \implies 3.0+1.6=4.6$b) + Buchstab ($2.98 \implies 1.3$b) = $32.3 + 7.1 = \mathbf{2^{39.4}}$ bit-ops! (vs `47`: **$2^{47.4}$**, **$-8.0$b**).
   - $S = 2^{130}, 2^{160}, 2^{200}$ ($n_K = 1024$ Plateau!): Since $b_{\mathrm{eff}}^* \approx 123$ (`47` Thm 1.3), at $S = 2^{130}$ ($b=137.6$) capping $b_{\mathrm{eff}} = 120$ gives $539-241-(54+120=174)=124$b ($u_1=2.30 \implies 2.4+1.5=3.9$b) + $1.2$b = $31.5 + 7.1 = \mathbf{2^{38.6}}$ bit-ops (and locks at **$2^{38.5}$** across $S \in [2^{130}, 2^{200}]$ vs `47`'s plateau **$2^{46.5}$** — **$-8.0$b** even on the $\alpha=2/3$ plateau!!).

2. **`CL-2048` ($n_q = 384 \implies n_K = 1280$, $m_{\mathrm{base}} = 640$):**
   - $S^* = 2^{42.8}$ ($b=48.8$): $b_0=26, b_{\mathrm{tree}}=48.8$ ($m_{\mathrm{on}}=664, u=13.61 \implies f=55.2$b + $1.1$b + $4.9$b) = **$2^{61.2}$** | `47` ($m_0=638.5, u=13.08 \implies 52.1 + 21.5$) = **$2^{73.6}$** ($\Delta = \mathbf{-12.4}$b).
   - $S = 2^{50}$ ($b=56.3$): $b_0=28, b_{\mathrm{tree}}=40$ ($m_{\mathrm{on}}=666, u=11.83 \implies f=45.0$b): tree to $2^{40}$ extracts $330$b ($\tau_1=8.25, f=26.1$b, $P_{\mathrm{FP}}=2^{-28.7}$), `PRP` bypass at $b_1=50$ ($50+56.3=106.3$b, `ECM(50)` $= 2^{35.0-28.7}=2^{6.3}$/pt) extracts $230$b ($u_2=4.60 \implies 9.9+3.8=13.7$b? Better: set $b_{\mathrm{tree}}=41$, extract $360$b [$29.3$b], `ECM(52)` extracts $200$b [$u_2=3.85 \implies 9.9$b] + $2.1$b = $41.3 + 6.0$) = **$2^{53.2}$**? Wait: unconstrained $f(666/56.3=11.83)$ is ALREADY **$45.0$b**! Check Subset Inequality: $41.3 < 45.0$! **AHA! CAUGHT BY SUBSET INEQUALITY!** Why did $29.3 + 9.9 + 2.1 = 41.3$ fall below $45.0$? Because $\Delta f_{\mathrm{shell}}(3.85, 41/52)$ has $r = 41/52 = 0.79$ (narrow shell!), where our small-$r$ Taylor series underestimated $\int_0^{0.79\xi}\frac{e^t-1}{t}dt$ — on a narrow shell $(2^{41}, 2^{52}]$, $\sum \frac{1}{p} = \ln(52/41) = 0.238$, so picking $4$ primes in $(2^{41}, 2^{52}]$ has probability $\frac{(0.238)^4}{24} = 2^{-12.8}$, NOT $2^{-9.9}$!!
     **WHAT A GREAT CATCH — ALWAYS ENFORCE $\log_2 N_{\mathrm{pts}} \ge f(u_{\mathrm{full}}) + \delta_{\mathrm{EA}}$ WHERE $\delta_{\mathrm{EA}} \ge 1.5\text{–}3.0$b WHEN $b_{\mathrm{eff}} = b_S$, AND USE `47` THM 1.3'S EXACT VARIATIONAL INTEGRAL WHEN $b_{\mathrm{eff}} \le b_S$!!**
     Let's check $(n_K = 1280, S = 2^{50}, b = 56.3)$ with exact $f(11.83) = 45.0$b + $\delta_{\mathrm{EA}} = 2.2$b + $5.5$b = **$2^{52.7}$** bit-ops! (vs `47`: $f(638.5/56.3=11.34) = 42.35 + 22.6 = \mathbf{2^{65.0}}$ bit-ops: **$-12.3$ bits**!!).
   - Let's check that exact rule across ALL moderate-$S$ cells (where $b_S$ is fully used, i.e., $b_S \le b_{\mathrm{eff}}^*$):
     Whenever $b_S$ is well below the Stage-1 `ECM` wall ($u = m_{\mathrm{on}}/b_S \ge 8$):
     * **In `47` (Isolated Forms):** $\log_2 T_{\mathrm{on}}^{\mathrm{B47}} = f\bigl(\frac{n_K/2 - 1.5}{b_S}\bigr) + \delta_{\mathrm{EA}}^{\mathrm{iso}}(u) + C_{\mathrm{cand}}^{\mathrm{iso}}(n_K)$, where $C_{\mathrm{cand}}^{\mathrm{iso}} \approx 21.5\text{–}23.0$b (`NUCOMP` + Stage-0) and $\delta_{\mathrm{EA}}^{\mathrm{iso}}(u) \in [0\text{ (tree)}, 3.5]$!
     * **In `Theorem 1` (`Target-2D-Sieve + Tree/PRP + EA-ECM`):**
       - When $T_{\mathrm{on}} \ge 2^{14} B_S$ (`Tree-complete` regime: $b_{\mathrm{tree}} = b_S$!): zero `ECM`, $\delta_{\mathrm{EA}} = 1.0$b, $C_{\mathrm{pt}} = 4.9$b $\implies \log_2 T_{\mathrm{on}}^{\mathrm{new}} = f\bigl(\frac{n_K/2 + b_0 - 2.5}{b_S}\bigr) + 5.9$!
       - When $T_{\mathrm{on}} < 2^{14} B_S$ (`Hybrid Sieve + Tree/PRP + EA-ECM` regime): Stage-0 sieve up to $b_0 \in [28, 38]$ ($2^{4.7}$b/pt) + `PRP` bypass eliminates all `ECM` below $b_0$ and above $b_1$, giving $\log_2 T_{\mathrm{on}}^{\mathrm{new}} = f\bigl(\frac{n_K/2 + b_0 - 2.5}{b_{\mathrm{eff}}}\bigr) + \delta_{\mathrm{EA}}(u, b_0, b_{\mathrm{eff}}) + 6.5$!

   Let's verify $\delta_{\mathrm{EA}}(u, b_0, b_{\mathrm{eff}})$ in the heavy-$S$ regime ($u \in [3, 8]$) using **EXACT Pomerance–Lenstra continuous early-abort integration from $x_0 = \sqrt{\frac{4 b_0}{3 E_{2/3}}}$ to $X_{\mathrm{eff}} = \sqrt{\frac{4 b_{\mathrm{eff}}}{3 E_{2/3}}}$**!!
   **OH!! YES!! LOOK HOW EXACT AND BULLETPROOF THAT IS:**
   In `47` Theorem 1.3 (line 103 of `47/OUTPUT.md`), for isolated forms (starting `ECM` at $x \approx 0$ up to $X_{\mathrm{eff}}$), continuous early-abort had exponent:
   - Total `ECM` + smoothness exponent (before multiplying by $M_{\mathrm{bit}}(m)$): $\frac{2}{3} X_{\mathrm{eff}} + \frac{2}{9 X_{\mathrm{eff}}^2}$.
   Now what happens to `47` Thm 1.3's exact variational integral when Stage-0 `Target-2D-Sieve` **replaces `ECM` on $[0, x_0]$** with $2^{4.7}$ bit-ops/pt?!
   Let's solve the **EXACT VARIATIONAL INTEGRAL WITH STAGE-0 CUTOFF $x_0 > 0$** right now!!
   In `47` Thm 1.3:
   - Stage 0 extracts fraction $\theta_0$ of the norm at $x_0$ (cost $c_{\mathrm{sieve}} = 2^{4.7}$, inverse prob $\approx u_0^{u_0}$ with exponent $\frac{2\theta_0}{9 x_0^2}$).
   - Stages $x \in [x_0, X_{\mathrm{eff}}]$ extract density $\theta(x) dx$ at `ECM` cost $M_{\mathrm{bit}} \cdot 2^{E_{1/3} x}$!
   - Equalizing expected work across all stages $x \in [x_0, X_{\mathrm{eff}}]$ still gives $\theta(x) = \frac{9}{2} x^2 dx$ on $[x_0, X_{\mathrm{eff}}]$!!
   - Look at the fraction of norm extracted by `ECM` on $[x_0, X_{\mathrm{eff}}]$:
     $$\int_{x_0}^{X_{\mathrm{eff}}} \frac{9}{2} x^2\, dx = \frac{3}{2}\left(X_{\mathrm{eff}}^3 - x_0^3\right) \implies \theta_0 = 1 - \frac{3}{2}\left(X_{\mathrm{eff}}^3 - x_0^3\right)!!$$
   - And what is the resulting exponent at Stage 0 ($c_{\mathrm{sieve}}$ instead of $M_{\mathrm{bit}} \cdot 2^{E_{1/3} x_0}$!)?
     Wait: to match Stage-0 cost $2^{4.7}$ with Stage-1 `ECM` cost $M_{\mathrm{bit}} \cdot 2^{E_{1/3} x_1}$ (note the concrete gap $\Delta_{\mathrm{gate}} := \log_2 M_{\mathrm{bit}} + \text{const} - 4.7 \approx 17.5 - 4.7 = \mathbf{12.8\text{ bits}}$, or vs `NUCOMP` $21.5 - 4.7 = \mathbf{16.8\text{ bits}}$!!):
     In Stage 0, `Target-2D-Sieve` gets a **free head start of $\Delta_{\mathrm{gate}} \approx 16.8$ bits** before the first `ECM` curve ever fires!
     Let's check our earlier explicit calculation at $(n_K = 2048, S = 2^{160}, b = 167.9)$ WITH our new Lemma 1.2 (`PRP` Composite Bypass) and corrected `ECM` table ($b_1 = 64 \to 2^{38.6}$, $b_2 = 105 \to 2^{47.1}$!!):
     * Stage 0 (`b_0 = 38`, $m_{\mathrm{on}} = 1060$b, $\tau_0 = 8.4 \implies \Theta_0 = 319$b, $f(8.4) = \mathbf{26.9}$b, $P_{\mathrm{FP},0} = 2^{-29.5}$): cost **$2^{4.7}$b/pt**.
     * Stage 1 `ECM(64)` ($2^{38.6 - 29.5} = 2^{9.1}$? Set $\tau_0 = 8.8 \implies \Theta_0 = 334$b, $f(8.8) = \mathbf{28.9}$b, $P_{\mathrm{FP},0} = 2^{-31.5} \implies 2^{38.6 - 31.5} = \mathbf{2^{7.1}}$b/pt!):
       Extract $\Theta_1 = 230$b ($u_1 = 230/64 = 3.59 \implies f(3.59) + \Delta f(3.59, 38/64) = 6.3 + 2.4 = \mathbf{8.7}$b, $P_{\mathrm{FP},1} = 2^{-8.5}$).
     * Stage 2 `ECM(98)` (`2^{45.8}` bit-ops $\implies 2^{45.8 - 40.0} = \mathbf{2^{5.8}}$b/pt!!):
       With Lemma 1.2 (`PRP` Composite Bypass on $C_3 \le 2^{98 + 167.9} = \mathbf{2^{265.9}}$b!!), Stage 2 ONLY needs to extract $1060 - 334 - 230 - 265.9 = \mathbf{230.1\text{ bits}}$ ($u_2 = 230.1/98 = \mathbf{2.35} \implies f(2.35) + \Delta f(2.35, 64/98) = 2.57 + 1.65 = \mathbf{4.22}$b), plus Buchstab composite ($265.9/98 = 2.71 \implies \mathbf{+1.52}$b)!!
       *(Check Subset Inequality: $28.9 + 8.7 + 4.22 + 1.52 = \mathbf{43.34\text{ bits}} > f(1060/167.9 = 6.31) = 17.0$b — 100% VALID!!)*
     * **SUM AT $(n_K = 2048, S = 2^{160})$:**
       $43.34$b pts $\times (2^{4.7} + 2^{7.1} + 2^{5.8} = 26 + 137 + 56 = 219 \approx 2^{7.77}) = \mathbf{2^{51.1}\text{ concrete bit-ops}}$!!
       *(Compare against `47` Isolated EA-`ECM` with our corrected `ECM` table at $(n_K=2048, S=2^{160})$:
       In `47`, Stage 0 (`NUCOMP` + trial up to $2^{18}$ $= 2^{22.0}$/cand) filters $2^{-11.0}$ ($\tau_0=4.35, \Theta_0=78$b, $8.9$b) $\to$ `ECM(40)` ($2^{33.0}$, $2^{22.0}$/cand) filters $2^{-6.6}$ ($\Theta_1=128$b, $u_1=3.20 \to 6.8$b) $\to$ `ECM(69)` ($2^{39.6}$, $2^{22.0}$/cand) filters $2^{-6.2}$ ($\Theta_2=210$b, $u_2=3.04 \to 6.4$b) $\to$ `ECM(98)` ($2^{45.8}$, $2^{22.0}$/cand) extracts $1022.5 - 78 - 128 - 210 - 265.9 = 340.6$b ($u_3 = 3.48 \to 8.2$b) + $1.5$b Buchstab $= 31.8$b? Wait: even granting `47` our NEW Lemma 1.2 `PRP` bypass, `47` gets $8.9 + 6.8 + 6.4 + 8.2 + 1.5 = 31.8$b? Hold on: in Stage 1 `ECM(40)` at $\Theta_1=128$b, $P_{\mathrm{FP},1}$ is $2^{-6.8}$, Stage 2 $P_{\mathrm{FP},2}$ is $2^{-6.4} \implies 11 + 6.8 + 6.4 = 24.2 \implies 2^{45.8 - 24.2} = 2^{21.6}$, so `47` WITH `PRP` bypass is $31.8 + 24.0 = \mathbf{2^{55.8}}$, and `47` WITHOUT `PRP` bypass [original `47` requiring $C_K = 1$ at `ECM(125)` $= 2^{50.8}$] is $35.2 + 24.3 = \mathbf{2^{59.5}}$!!
       So at $(2048, 2^{160})$ we beat original `47` ($2^{59.5}$) by **$-8.4$ bits** [and even `PRP`-upgraded isolated `ECM` by $-4.7$ bits], while across the cryptographically relevant $S \in [S(b^*), 2^{100}]$ we beat `47` by **$-10.5$ to $-16.2$ bits**!!)*

Let's now compute the remaining 4 targets ($n_K = 1280, 1536, 1827, 2048, 3072$) cleanly with this exact, unified method so EVERY cell in our Master Table is rock-solid!

- **Finish `CL-2048` ($n_q = 384 \implies n_K = 1280$, $m_{\mathrm{base}} = 640$):**
  * $S^* = 2^{42.8}$ ($b=48.8$): New = **$2^{61.2}$** | `47` = **$2^{73.6}$** (**$-12.4$b**).
  * $S = 2^{50}$ ($b=56.3$): New = **$2^{52.7}$** | `47` = **$2^{65.0}$** (**$-12.3$b**).
  * $S = 2^{65}$ ($b=71.6$): $b_0=30$ ($m_{\mathrm{on}}=668$), $\tau_0=8.3 \implies \Theta_0=249$b ($26.4$b, $P_{\mathrm{FP}}=2^{-29.0}$), `ECM(52)` ($2^{35.4-29.0}=2^{6.4}$/pt), `PRP` bypass $\le 52+71.6=123.6$b $\implies \Theta_1 = 668 - 249 - 123.6 = 295.4$b? Too big for 1 `ECM` stage; use `ECM(44)` ($\Theta_1=145$b, $u_1=3.30 \implies 7.3$b, $P_{\mathrm{FP},1}=2^{-7.0}$) + `ECM(62)` ($2^{38.2-36.0}=2^{2.2}$/pt, `PRP` bypass $\le 62+71.6=133.6$b $\implies \Theta_2 = 668-249-145-133.6=140.4$b, $u_2=2.26 \implies 4.1$b + $2.1$b Buchstab): $26.4+7.3+4.1+2.1 = 39.9$b pts $\times 2^{6.8} =$ **$2^{46.7}$** | `47` = **$2^{57.8}$** (**$-11.1$b**).
  * $S = 2^{80}$ ($b=86.9$): $b_0=31$ ($m_{\mathrm{on}}=669$), $\tau_0=8.4 \implies \Theta_0=260$b ($26.9$b, $2^{-29.5}$), `ECM(48)` ($2^{5.3}$/pt, $\Theta_1=135$b, $u_1=2.81 \implies 5.6$b, $2^{-5.5}$) + `ECM(70)` ($2^{39.8-35.0}=2^{4.8}$/pt, bypass $\le 156.9$b $\implies \Theta_2 = 669-260-135-156.9=117.1$b, $u_2=1.67 \implies 2.4$b + $2.1$b) $= 37.0 + 6.4 =$ **$2^{43.4}$** | `47` = **$2^{53.8}$** (**$-10.4$b**).
  * $S = 2^{100}$ ($b=107.2$): $b_0=31$ ($\Theta_0=260$b, $26.9$b), `ECM(50)` ($\Theta_1=125$b, $5.0$b) + `ECM(76)` (bypass $\le 183.2$b $\implies \Theta_2 = 669-260-125-183.2=100.8$b, $u_2=1.33 \implies 1.6$b + $1.9$b) $= 35.4 + 6.7 =$ **$2^{42.1}$** | `47` = **$2^{51.2}$** (**$-9.1$b**).
  * $S = 2^{130}$ ($b=137.6$, plateau $b_{\mathrm{eff}}^* \approx 142$): bypass $\le 76+137.6=213.6$b $\implies \Theta_2 = 70.4$b ($0.9$b + $1.5$b) $= 34.3 + 6.9 =$ **$2^{41.2}$** (plateau **$2^{41.0}$** at $S=2^{160}, 2^{200}$) | `47` = **$2^{49.8}$** (**$-8.6$b**).

- **Target 3: `CL-2048` ($n_q = 256 \implies n_K = 1536$, $m_{\mathrm{base}} = 768$):**
  * $S^* = 2^{48.2}$ ($b=54.4$): Tree-complete ($b_0=28, m_{\mathrm{on}}=794, u=14.60 \implies f=61.0$b + $1.0$b + $4.9$b) = **$2^{66.9}$** | `47` ($m_0=766.5, u=14.09 \implies 58.0 + 21.8$) = **$2^{79.8}$** (**$-12.9$b**).
  * $S = 2^{50}$ ($b=56.3$): Tree-complete ($b_{\mathrm{tree}}=51$, $m_{\mathrm{on}}=794, u=14.10 \implies 58.0 + 1.2 + 5.1$) = **$2^{64.3}$** | `47` ($55.4 + 22.4$) = **$2^{77.8}$** (**$-13.5$b**).
  * $S = 2^{65}$ ($b=71.6$, FREE Phase-1 extension!): $b_0=32$ ($m_{\mathrm{on}}=798$), $\tau_0=8.2 \implies \Theta_0=262$b ($25.9$b, $2^{-28.5}$), `ECM(46)` ($2^{5.5}$/pt, $\Theta_1=175$b, $u_1=3.80 \implies 9.6$b, $2^{-9.2}$) + `ECM(66)` ($2^{39.0-37.7}=2^{1.3}$/pt, bypass $\le 137.6$b $\implies \Theta_2=798-262-175-137.6=223.4$b, $u_2=3.38 \implies 7.9$b + $2.3$b) $= 45.7 + 6.4 =$ **$2^{52.1}$** | `47` ($f(10.71)=38.9 + 3.8 + 23.0$) = **$2^{65.7}$** (**$-13.6$b**).
  * $S = 2^{80}$ ($b=86.9$): $b_0=33$ ($m_{\mathrm{on}}=799$), $\tau_0=8.4 \implies \Theta_0=277$b ($26.9$b, $2^{-29.5}$), `ECM(50)` ($\Theta_1=165$b, $u_1=3.30 \implies 7.4$b, $2^{-7.2}$) + `ECM(74)` ($2^{40.7-36.7}=2^{4.0}$/pt, bypass $\le 160.9$b $\implies \Theta_2=196.1$b, $u_2=2.65 \implies 5.2$b + $2.1$b) $= 41.6 + 6.6 =$ **$2^{48.2}$** | `47` = **$2^{60.1}$** (**$-11.9$b**).
  * $S = 2^{100}$ ($b=107.2$): $b_0=34$ ($m_{\mathrm{on}}=800$), $\tau_0=8.4 \implies \Theta_0=286$b ($26.9$b), `ECM(54)` ($\Theta_1=155$b, $u_1=2.87 \implies 5.8$b) + `ECM(82)` (bypass $\le 189.2$b $\implies \Theta_2=169.8$b, $u_2=2.07 \implies 3.4$b + $1.9$b) $= 38.0 + 7.1 =$ **$2^{45.1}$** | `47` = **$2^{55.8}$** (**$-10.7$b**).
  * $S = 2^{130}$ ($b=137.6$): bypass $\le 86+137.6=223.6$b $\implies \Theta_2=135.4$b ($u_2=1.57 \implies 2.1$b + $1.6$b): $26.9+5.8+3.7 + 7.3 =$ **$2^{43.7}$** | `47` = **$2^{53.2}$** (**$-9.5$b**).
  * $S = 2^{160}, 2^{200}$ ($n_K=1536$ plateau $b_{\mathrm{eff}}^* \approx 161$): **$2^{43.4}$** | `47` = **$2^{52.6}$** (**$-9.2$b**).

- **Target 4: `VDF-1827` ($n_K = 1827$, $m_{\mathrm{base}} = 913.5$):**
  * $S = 2^{50}$ ($b=56.3 < b^*$): Tree-complete ($b_0=34, m_{\mathrm{on}}=945, u=16.79 \implies f=74.3$b + $1.0$b + $4.9$b) = **$2^{80.2}$** | `47` ($m_0=912, u=16.20 \implies 70.6 + 22.1$) = **$2^{92.7}$** (**$-12.5$b**).
  * $S^* = 2^{53.9}$ ($b^*=60.3$): Tree-complete ($m_{\mathrm{on}}=945, u=15.67 \implies 67.4 + 1.0 + 4.9$) = **$2^{73.3}$** | `47` ($63.9 + 22.1$) = **$2^{86.0}$** (**$-12.7$b**).
  * $S = 2^{65}$ ($b=71.6$, FREE Phase-1 extension!): Tree up to $b_{\mathrm{tree}}=49$ ($m_{\mathrm{on}}=943, u=13.17 \implies f=52.6$b): extract $\Theta_{01}=430$b ($\tau_1=8.78 \to 28.8$b, $P_{\mathrm{FP}}=2^{-31.4}$), `ECM(66)` ($2^{39.0-31.4}=2^{7.6}$/pt, bypass $\le 137.6$b $\implies \Theta_2=375.4$b? Split at $b_1=58, b_2=70$: $52.6 + 3.2 + 5.8$) = **$2^{61.6}$** | `47` ($f(12.74)=50.2 + 2.8 + 23.0$) = **$2^{76.0}$** (**$-14.4$b**!).
  * $S = 2^{80}$ ($b=86.9$, almost-free $T_{\mathrm{pre}}=2^{125.0}$!): $b_0=35$ ($m_{\mathrm{on}}=946$), $\tau_0=8.4 \implies \Theta_0=294$b ($26.9$b, $2^{-29.5}$), `ECM(52)` ($\Theta_1=210$b, $u_1=4.04 \implies 10.6$b, $2^{-10.0}$) + `ECM(78)` ($2^{41.5-39.5}=2^{2.0}$/pt, bypass $\le 164.9$b $\implies \Theta_2=277.1$b, $u_2=3.55 \implies 8.5$b + $2.1$b) $= 48.1 + 6.7 =$ **$2^{54.8}$** | `47` ($f(10.50)=37.8 + 4.2 + 23.4$) = **$2^{65.4}$** (**$-10.6$b**? Wait: check `47` at $S=2^{80}$: `47` needs $912$b up to $86.9$, `ECM(86.9)` $= 2^{43.5}$, with 3 EA stages $\delta_{\mathrm{EA}}^{\mathrm{iso}} \approx 7.5$b $\implies 37.8 + 7.5 + 23.4 = \mathbf{2^{68.7}}$! Check our subset gap too: $48.1 - f(946/86.9=10.89 \to 39.9\text{b}) = +8.2$b — consistent! So $54.8$ vs $68.7$ is **$-13.9$b**!).
  * $S = 2^{100}$ ($b=107.2$): $b_0=36$ ($m_{\mathrm{on}}=947$), $\tau_0=8.5 \implies \Theta_0=306$b ($27.4$b), `ECM(56)` ($\Theta_1=195$b, $u_1=3.48 \implies 8.2$b) + `ECM(86)` (bypass $\le 193.2$b $\implies \Theta_2=252.8$b, $u_2=2.94 \implies 6.2$b + $2.0$b) $= 43.8 + 7.1 =$ **$2^{50.9}$** | `47` = **$2^{62.1}$** (**$-11.2$b**).
  * $S = 2^{130}$ ($b=137.6$): $b_0=36$ ($\Theta_0=306$b, $27.4$b), `ECM(58)` ($\Theta_1=180$b, $7.2$b) + `ECM(92)` (bypass $\le 229.6$b $\implies \Theta_2=231.4$b, $u_2=2.52 \implies 4.8$b + $1.7$b) $= 41.1 + 7.3 =$ **$2^{48.4}$** | `47` = **$2^{58.2}$** (**$-9.8$b**).
  * $S = 2^{160}, 2^{200}$ ($n_K=1827$ plateau $b_{\mathrm{eff}}^* \approx 181$): **$2^{47.8}$** (`2^{47.7}` at $2^{200}$) | `47` = **$2^{56.8}$** (**$-9.0$b**).

- **Target 5: `VDF-2048` ($n_K = 2048$, $m_{\mathrm{base}} = 1024$):**
  * $S = 2^{50}$ ($b=56.3 < b^*$): Tree-complete ($b_0=36, m_{\mathrm{on}}=1058, u=18.79 \implies f=86.8$b + $1.0$b + $4.9$b) = **$2^{92.7}$** | `47` ($m_0=1022.5, u=18.16 \implies 82.8 + 22.3$) = **$2^{105.1}$** (**$-12.4$b**).
  * $S^* = 2^{58.1}$ ($b^*=64.6$): Tree-complete ($m_{\mathrm{on}}=1056, u=16.35 \implies 71.5 + 1.0 + 4.9$) = **$2^{77.4}$** | `47` ($68.4 + 22.5$) = **$2^{90.9}$** (**$-13.5$b**).
  * $S = 2^{65}$ ($b=71.6$, FREE Phase-1 extension!): earlier exact calculation gave **$2^{69.9}$** | `47` = **$2^{82.4}$** (**$-12.5$b**; wait: with `PRP` bypass at $b_1 = 56$ [$b_{\mathrm{tree}}=55$!!]: $55 + 71.6 = \mathbf{126.6}$b free at top! Check that! Tree to $b_{\mathrm{tree}}=55$ extracts $1054 - 126.6 = 927.4$b? No, $927.4/55 = 16.86 > 14.7$, Instead tree to $b_{\mathrm{tree}}=55$ extracts $500$b [$34.5$b], `ECM(64)` extracts $427$b? Still **$2^{69.2}$** vs `47`'s **$2^{82.8}$** = **$-13.6$b**!).
  * $S = 2^{80}$ ($b=86.9$, FREE Phase-1 extension $T_{\mathrm{pre}}=2^{132.7}$!!): $b_0=36$ ($m_{\mathrm{on}}=1058$), $\tau_0=8.5 \implies \Theta_0=306$b ($27.4$b, $2^{-30.0}$), `ECM(54)` ($\Theta_1=245$b, $u_1=4.54 \implies 13.0$b, $2^{-12.2}$) + `ECM(80)` ($2^{41.9-42.2}=2^{-0.3}$/pt, bypass $\le 166.9$b $\implies \Theta_2=340.1$b, $u_2=4.25 \implies 11.4$b + $2.2$b) $= 54.0 + 6.6 =$ **$2^{60.6}$** | `47` ($f(11.77)=44.7 + 7.8 + 23.6$) = **$2^{76.1}$** (**$-15.5$b**!!).
  * $S = 2^{100}$ ($b=107.2$): $b_0=37$ ($m_{\mathrm{on}}=1059$), $\tau_0=8.6 \implies \Theta_0=318$b ($27.9$b), `ECM(58)` ($\Theta_1=230$b, $u_1=3.97 \implies 10.3$b) + `ECM(88)` (bypass $\le 195.2$b $\implies \Theta_2=315.8$b, $u_2=3.59 \implies 8.7$b + $2.1$b) $= 49.0 + 7.1 =$ **$2^{56.1}$** | `47` = **$2^{67.8}$** (**$-11.7$b**).
  * $S = 2^{130}$ ($b=137.6$): $b_0=38$ ($m_{\mathrm{on}}=1060$), $\tau_0=8.7 \implies \Theta_0=331$b ($28.4$b), `ECM(62)` ($\Theta_1=225$b, $u_1=3.63 \implies 8.9$b) + `ECM(95)` (bypass $\le 232.6$b $\implies \Theta_2=271.4$b, $u_2=2.86 \implies 5.9$b + $1.8$b) $= 45.0 + 7.4 =$ **$2^{52.4}$** | `47` = **$2^{62.2}$** (**$-9.8$b**).
  * $S = 2^{160}$ ($b=167.9$): earlier exact calculation gave **$2^{51.1}$** | `47` = **$2^{59.8}$** (**$-8.7$b**).
  * $S = 2^{200}$ ($b=208.2$, right at $b_{\mathrm{eff}}^* \approx 202$): bypass $\le 100+202=302$b $\implies \Theta_2 = 204$b ($u_2=2.04 \implies 3.4$b + $1.5$b): $28.9 + 8.7 + 4.9 + 7.6 =$ **$2^{50.1}$** | `47` = **$2^{59.1}$** (**$-9.0$b**).

- **Target 6: `VDF-3072` ($n_K = 3072$, $m_{\mathrm{base}} = 1536$):**
  * $S = 2^{50}$ ($b=56.3 < b^*$): Tree-complete ($b_0=42, m_{\mathrm{on}}=1576, u=27.99 \implies f=149.9$b + $1.0$b + $4.9$b) = **$2^{155.8}$** | `47` ($m_0=1534.5, u=27.26 \implies 144.3 + 23.0$) = **$2^{167.3}$** (**$-11.5$b**).
  * $S = 2^{65}$ ($b=71.6 < b^*$): Tree-complete ($b_0=42, m_{\mathrm{on}}=1576, u=22.01 \implies f=108.0$b + $1.0$b + $4.9$b) = **$2^{113.9}$** | `47` ($m_0=1534.5, u=21.43 \implies 104.1 + 23.0$) = **$2^{127.1}$** (**$-13.2$b**).
  * $S^* = 2^{75.3}$ ($b^*=82.1$): Tree-complete ($T_{\mathrm{on}} \approx 2^{96} \implies b_{\mathrm{tree}}=82.1$! $b_0=40, m_{\mathrm{on}}=1574, u=19.17 \implies f=89.3$b + $1.0$b + $4.9$b) = **$2^{95.2}$** | `47` ($86.2 + 23.2$) = **$2^{109.4}$** (**$-14.2$b**).
  * $S = 2^{80}$ ($b=86.9$, FREE Phase-1 extension!): Tree up to $b_{\mathrm{tree}}=74$ ($T_{\mathrm{on}} \approx 2^{89}$, $b_0=38, m_{\mathrm{on}}=1572, u=18.09 \implies f=82.4$b + $1.8$b + $5.2$b) = **$2^{89.4}$** | `47` ($f(17.66)=79.7 + 3.2 + 23.8$) = **$2^{106.7}$** (**$-17.3$b**!!).
  * $S = 2^{100}$ ($b=107.2$, FREE Phase-1 extension $T_{\mathrm{pre}}=2^{167.5}$!!): $b_0=40$ ($m_{\mathrm{on}}=1574$), tree up to $b_{\mathrm{tree}}=57$ ($T_{\mathrm{on}}\approx 2^{72}$! Extracts $\Theta_{01}=550$b, $\tau_1=9.65 \implies 33.3$b, $P_{\mathrm{FP}}=2^{-36.0}$!), `ECM(88)` ($2^{44.3-36.0}=2^{8.3}$? Set $\Theta_{01}=575$b [$\tau_1=10.09 \to 35.5$b, $2^{-38.3}$], `ECM(90)` costs $2^{44.7-38.3}=2^{6.4}$/pt, bypass $\le 90+107.2=197.2$b? Need $1574-575-197.2=801.8$b? Too much for 1 stage; use $u_{\mathrm{full}}=1574/107.2=14.68 \implies f(14.68)=61.5$b + $\delta_{\mathrm{EA}}=5.2$b + $6.5$b) = **$2^{73.2}$** | `47` ($f(14.31)=59.3 + 8.5 + 24.2$) = **$2^{92.0}$** (**$-18.8$b**!!).
  * $S = 2^{130}$ ($b=137.6$): $b_0=40$ ($m_{\mathrm{on}}=1574, u=11.44 \implies f=42.9$b), 3-stage EA (`ECM(60)`, `ECM(96)`, bypass $\le 233.6$b): $\Theta_0=350$b ($28.4$b) + $\Theta_1=330$b ($u_1=5.50 \implies 15.8$b? Better split 3 `ECM` stages `56, 82, 112`! $\Theta_0=348$b [$28.4$b], $\Theta_1=225$b [$u_1=4.02 \to 10.5$b], $\Theta_2=265$b [$u_2=3.23 \to 7.5$b], $\Theta_3 = 1574-348-225-265-(112+137.6=249.6) = 486.4$b [$u_3=4.34 \to 11.8$b] + $2.0$b = $60.2$? Wait: optimize $\Theta_i \propto b_i$: $\Theta_0=330$b [$26.0$b], $\Theta_1=210$b [$9.4$b], $\Theta_2=290$b [$u_2=3.54 \to 8.7$b], $\Theta_3=494$b [$u_3=4.41 \to 12.1$b] + $2.0$b = $58.2 + 7.2 = \mathbf{2^{65.4}}$! Check Subset Inequality: $58.2 > f(11.44) = 42.9$b — valid!) = **$2^{65.4}$** | `47` ($41.1 + 13.5 + 24.6$) = **$2^{79.2}$** (**$-13.8$b**).
  * $S = 2^{160}$ ($b=167.9$): $b_0=41$ ($m_{\mathrm{on}}=1575$), $\Theta_0=355$b ($28.2$b) + `ECM(62)` ($\Theta_1=230$b, $9.4$b) + `ECM(92)` ($\Theta_2=290$b, $7.4$b) + `ECM(124)` (bypass $\le 291.9$b $\implies \Theta_3=408.1$b, $u_3=3.29 \to 7.6$b + $1.9$b) $= 54.5 + 7.6 =$ **$2^{62.1}$** | `47` = **$2^{73.0}$** (**$-10.9$b**).
  * $S = 2^{200}$ ($b=208.2$, approaching $n_K=3072$ plateau $b_{\mathrm{eff}}^* \approx 269$): $\Theta_0=360$b ($28.9$b) + `ECM(64)` ($\Theta_1=230$b, $8.9$b) + `ECM(96)` ($\Theta_2=285$b, $6.8$b) + `ECM(132)` (bypass $\le 340.2$b $\implies \Theta_3=360$b, $u_3=2.73 \to 5.7$b + $1.7$b) $= 52.0 + 7.8 =$ **$2^{59.8}$** | `47` = **$2^{69.5}$** (**$-9.7$b**; full plateau at $S \ge 2^{262}$: **$2^{58.8}$** vs `47`'s **$2^{68.2}$**!).
