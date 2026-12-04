# Branch 94 Scratchpad — Sub-Linear Sieving Audit (Spectral/Sparse-FFT, Remainder-Tree Folding, Group Testing, & Sub-Bit-Op Hardware Floor)

## 0. Canonical Parameter Regimes Across Targets (`RSA-2048`, `DSA-2048`, `MODP-2048`, `BN254`)

Let us record the exact single-key ($K=1$, zero-setup) parameters at both $\gamma = 1$ (balanced `LA`) and $\beta = 0$ ($T_{\mathrm{LA}} = 0$ oracle floor from Branches `65`, `66`, `84`, `85`, `88`):

1. **2048-Bit Trinity (`RSA-2048`, `DSA-2048`, `MODP-2048`) — Kleinjung `(6,1)` 2D Sieve:**
   - At $\beta = 0$ (`84`, `88`): $\ell^* = 61.0$, $B \approx 2^{55\text{–}56}$ (or $B \approx 2^{50.7}, L \approx 2^{55.7}$ at $\gamma = 1$ `RSA-2048`), $\min_\ell \log_2 S_{\mathrm{tot}}(\ell) = \mathbf{91.81}$ ($\gamma = 1$ `RSA-2048`: $\log_2 S_{\mathrm{tot}} = 92.71$, $\log_2 U_{\mathrm{LP}} \approx 51.0$, $K_{\mathrm{rel}} \approx 2^{51}$ relations, sparsity $\rho_{\mathrm{rel}} = K_{\mathrm{rel}} / S_{\mathrm{tot}} \approx 2^{-41.7}$; at `DSA-2048` $\gamma = 1$: $\ell = 52.5$, $B \approx 2^{47.5}$, $\log_2 S_{\mathrm{tot}} = 94.31$, $K_{\mathrm{rel}} \approx 2^{48.3}$, sparsity $\rho_{\mathrm{rel}} \approx 2^{-46.0}$).
   - Norms (`66`, `88`): Rational cofactor $|N_r^{\mathrm{eff}}| \approx 2^{355}$ bits ($u_r \approx 6.5\text{–}6.8$), Algebraic cofactor $|N_a^{\mathrm{eff}}| \approx 2^{415}$ bits ($u_a \approx 7.4\text{–}7.9$), combined cofactor norm $\approx 770$ bits (or $\approx 843\text{–}856$ bits in un-special-$q$'d 2D skewed box $[-A, A] \times [1, B_{\mathrm{box}}]$).
   - Required smooth-part bit-thresholds (with `(3LP_r, 4LP_a)`, $L \approx 2^{53\text{–}56}$):
     - Rational smooth part $\ge 355 - 3\ell \approx 190\text{–}196$ bits;
     - Algebraic smooth part $\ge 415 - 4\ell \approx 195\text{–}205$ bits;
     - Combined two-sided log-smoothness threshold $T = T_r + T_a \approx 385\text{–}400$ bits (or $T \approx 300\text{–}400$ bits after wheel removal of $p \le P_0$).
2. **`BN254` 12D `SexTNFS` (`65`, `68`, `69`, `84`, `85`):**
   - At $\beta = 0$ (`84`): $\min_b \log_2 S_{\mathrm{tot}}(b) \approx \mathbf{94.2}$ ($\gamma = 1$: $b \approx 51.5$, $\delta_L = 6$, $\log_2 S_{\mathrm{tot}} \approx 95.5\text{–}96.5$, $K_{\mathrm{rel}} \approx 2^{49.5}$, sparsity $\rho_{\mathrm{rel}} \approx 2^{-46}$).
   - Combined cofactor norm $\approx 852\text{–}873$ bits; `(3LP_f, 3LP_g)` threshold $T \approx 860 - 6(57.5) \approx 515$ bits (or one-sided $T_g \approx 235$ bits, $T_f \approx 280$ bits).

Let us denote the generic parameters of the single-key sieving problem over an abelian group / grid / interval of size $S$:
- Grid size $S$ (either global box $S = S_{\mathrm{tot}} \approx 2^{92\text{–}95}$, or a single special-$\mathfrak{q}$ sub-grid $S = V_{\mathfrak{q}} \in [2^{43}, 2^{57}]$, or a 1D line $S = 2A \in [2^{22}, 2^{70}]$);
- Smoothness bound $B = 2^b$ ($b \in [47, 56]$), active prime set $\mathcal{P} = \{p \text{ prime} : P_0 < p \le B\}$ after removing small primes $p \le P_0$ via a primorial wheel $W = \prod_{p \le P_0} p$;
- Number of active primes (or prime-ideal classes) $N_{\mathcal{P}} = |\mathcal{P}|$ (with $N_{\mathcal{P}} \sim \pi(B) \approx \frac{B}{\ln B}$ per side, so $N_{\mathcal{P}} \approx 2^{42\text{–}50}$);
- Spike / relation count $K = \rho_{\mathrm{rel}} S \ll S$ ($\rho_{\mathrm{rel}} \in [2^{-47}, 2^{-40}]$ two-sided, or $\rho_1 \in [2^{-23}, 2^{-18}]$ one-sided).

---

## 1. Part 1 Derivation — Spectral / Sparse-FFT Heavy-Hitter Recovery (`HIKP` & Character Moments)

### 1.1 Exact Setup & Single-Mode Geometric Series Cost
Let $G = \mathbb{Z}_S$ (or $d$-dimensional torus $\prod_{r=1}^d \mathbb{Z}_{S_r}$ of size $S = \prod S_r \approx 2^{92\text{–}95}$).
For each prime-ideal class $j \in \mathcal{P}$ ($P_0 < p_j \le B$, after stripping $p \le P_0$ either via a primorial wheel $W = \prod_{p \le P_0} p$ or for free in Fourier space by omitting $p \le P_0$ from the sum), let $E_j = \{x \in [0, S) : x \equiv r_j \pmod{p_j}\}$ (density $\delta_j = 1/p_j$, or grouped per prime $p$ with $q_p$ roots as $\theta_p = q_p/p$), and $Z_p(x) = \mathbf{1}_{x \in E_p} - \theta_p$.
- **Single Fourier Mode Cost ($m=1$):** On 1D $[0, S)$, $\widehat{Z}_p(\omega) = \sum_{r \in R_p} e^{2\pi i \omega r / S} \frac{1 - e^{2\pi i \omega p M_{p,r}/S}}{1 - e^{2\pi i \omega p / S}}$ evaluates in $O(q_p) = O(1)$ arithmetic ops per prime $p$ (and in 2D $[-A, A] \times [1, B_{\mathrm{box}}]$ via Euclidean/Barvinok lattice-cone reciprocity on $a \equiv R_p b \pmod p$ in $O(\log p)$ ops per prime). Thus 1 Fourier mode $\widehat{Y}(\omega)$ of $Y(x) = \sum_{p \in \mathcal{P}} w_p Z_p(x)$ genuinely evaluates in $\tilde{\Theta}(\pi(B)) \approx 2^{45} \ll S \approx 2^{93}$ ops!

### 1.2 Exact Poisson Summation Identity for `HIKP` / Frequency Subsampling
For any stride $D = S / B_{\mathrm{bk}}$ ($B_{\mathrm{bk}}$ spatial buckets) and frequency shift $\omega_0$, subsampling $\widehat{P}(\omega)$ on $\Omega = \{\omega_0 + k D : 0 \le k < B_{\mathrm{bk}}\}$ and taking the $B_{\mathrm{bk}}$-point IDFT yields, by exact Poisson summation:
$$U_b = \frac{1}{S} \sum_{k=0}^{B_{\mathrm{bk}}-1} \widehat{P}(\omega_0 + k D) e^{-2\pi i (\omega_0 + k D) b / S} = \frac{1}{B_{\mathrm{bk}}} \sum_{j=0}^{D-1} P(b + j B_{\mathrm{bk}}) e^{2\pi i \omega_0 j B_{\mathrm{bk}} / S}$$
(and with a flat-top `HIKP` window $\widehat{G}$ of support $W_{\mathrm{freq}} = \Theta(B_{\mathrm{bk}} \log S)$, $U_b = \sum_{x} G(x - b D) P(x)$ sums $\Theta(S / B_{\mathrm{bk}})$ bulk coordinates per bucket).
- **Bucket SNR Requirement:** For a signal $P = P_{\mathrm{spikes}} + P_{\mathrm{bulk}}$ with single-coordinate contrast-to-noise ratio $\mathrm{CNR}(P) := \frac{(\mathbb{E}[P(x^*)\mid x^*\in\mathcal{R}])^2}{\mathbb{E}_{x\sim G}[P(x)^2]}$, the per-bucket noise variance is $\frac{S}{B_{\mathrm{bk}}} \operatorname{Var}(P)$ while a spike contributes $\mathrm{CNR}(P) \operatorname{Var}(P)$. Across $R_{\mathrm{rep}} \ge 1$ independent bucketings ($W_{\mathrm{tot}} = R_{\mathrm{rep}} W_{\mathrm{freq}} \ge R_{\mathrm{rep}} B_{\mathrm{bk}}$ total frequency evaluations), achieving post-averaging $\mathrm{SNR} \ge \tau_{\mathrm{det}}$ ($\tau_{\mathrm{det}} = \Omega(1)$ for 1 bucket, $\Omega(\ln(S/K)) \approx 30$ to suppress false positives across $S$ candidates) requires:
  $$W_{\mathrm{tot}} \;\ge\; R_{\mathrm{rep}} B_{\mathrm{bk}} \;\ge\; \frac{\tau_{\mathrm{det}}}{\mathrm{CNR}(P)} \cdot S.$$

### 1.3 Universal Orthogonal Walsh/CRT Decomposition & Single-Prime `CNR` Ceiling
Because $Z_p(x) \in \{1 - \theta_p, -\theta_p\}$ satisfies the exact quadratic relation $Z_p^2 = (1 - 2\theta_p)Z_p + \theta_p(1-\theta_p)$, **every** degree-$m$ polynomial $P(x)$ in $\{Z_p\}_{p \in \mathcal{P}}$ reduces to a linear combination of squarefree multilinear monomials $Z_I(x) = \prod_{p \in I} Z_p(x)$ ($I \subseteq \mathcal{P}, 1 \le |I| \le m$).
1. **Single-Prime Contrast Ceiling ($\forall p \in [2, B]$):** By Bayes' rule under Dickman smoothness ($\delta_p := \frac{\rho(u - \ln p / \ln B)}{\rho(u)} - 1 \le e^{\xi(u)\frac{\ln p}{\ln B}} - 1$, where $\xi(u) \le 3.1$ and $\ln B \ge 32.9$ across all 2048b/`BN254` targets),
   $$\mathrm{CNR}(Z_p) = \frac{\theta_p(1-\theta_p)}{(1+\theta_p \delta_p)^2} \delta_p^2 \;\le\; \min\!\left(\frac{1}{4},\, \frac{q_p}{p}\right)\!\left(e^{\frac{\xi(u)}{\ln B}\ln p} - 1\right)^{\!2}.$$
   Maximizing $\frac{q_p}{p}(\ln p)^2$ occurs at $\ln p = 2$ ($p = 7$); even with Murphy-$\alpha$ tuned $q_7 = 6$ ($\theta_7 = 6/7$), $\mathrm{CNR}(Z_7) = \frac{6}{49}\frac{(0.183)^2}{(1.157)^2} \approx 0.0031$, and across all $p \in [2, B]$ with $q_p \le 6$,
   $$\eta_{\max} := \max_{2 \le p \le B} \mathrm{CNR}(Z_p) \;\le\; \frac{6}{e^2} \cdot 4 \left(\frac{3.1}{32.9}\right)^2 \;\approx\; \mathbf{0.0289 \;<\; 2^{-5.1}}.$$
2. **Global $m=1$ `CNR` Bound (Arbitrary Weights & Arbitrary Small-Prime Wheel $P_0$):** By Cauchy–Schwarz over all $p \in (P_0, B]$,
   $$\mathrm{CNR}_1(\mathbf{w}) \;\le\; \sum_{P_0 < p \le B} \mathrm{CNR}(Z_p) \;\sim\; \sum_{\text{sides}} \int_{\frac{\ln P_0}{\ln B}}^1 \frac{(e^{\xi t} - 1)^2}{t}\, dt \;\le\; 200 \approx 2^{7.64}$$
   (and $\mathrm{CNR}_1 \approx 42.8 \approx 2^{5.42}$ for standard log weights $w_p = \log_2 p$: $T \approx 390, \sigma_Y^2 \approx \frac{b^2-p_0^2}{\ln 2} \approx 3{,}555$).
   Notice removing small primes $p \le P_0$ **reduces** $\mathrm{CNR}_1$ slightly (since all terms in $\sum \mathrm{CNR}(Z_p)$ are positive, though small primes contribute $< 1\%$ of $\mathrm{CNR}_1$ while contributing $\frac{p_0^2}{b^2}$ of log-weight variance!).
3. **All Moments $m \ge 1$ & Arbitrary Truncated Tuple Families $\mathcal{M}$:**
   Let $P(x) = \sum_{I \in \mathcal{M}} c_I Z_I(x)$ use $|\mathcal{M}|$ squarefree prime tuples of size $\le m$. Evaluating 1 Fourier mode $\widehat{P}(\omega)$ requires $\Omega(|\mathcal{M}|)$ geometric-series evaluations.
   - **Case A ($|\mathcal{M}| \ge S$):** Evaluating **even a single Fourier mode** ($W_{\mathrm{tot}} = 1$) already costs $\Omega(|\mathcal{M}|) \ge \Omega(S)$ ops (in particular, full $\binom{\pi(B)}{m} \ge 2^{84\text{–}99}$ at $m=2$ and $\ge 2^{125\text{–}148} \gg S$ for all $m \ge 3$).
   - **Case B ($|\mathcal{M}| < S$, e.g. truncated factor base $B_1 < B$ or sparse tuple selection with $Q_I \lesssim S$):** Whenever $Q_I = \prod_{p \in I} p \le S$, $\tau_I = \frac{\log_2 Q_I}{\log_2 B} \le \frac{95}{47.5} = 2.0 \ll u - 2$, so $u - \tau_I$ stays strictly in the smooth log-concave interior of $\rho$, giving $\mathrm{CNR}(Z_I) \le \prod_{p \in I} \mathrm{CNR}(Z_p) \le \eta_{\max}^{|I|}$. By Cauchy–Schwarz, $\mathrm{CNR}(P) \le \sum_{I \in \mathcal{M}} \mathrm{CNR}(Z_I) \le |\mathcal{M}| \cdot \max_{I \in \mathcal{M}} \eta_{\max}^{|I|}$. Multiplying $W_{\mathrm{tot}} \ge \tau_{\mathrm{det}} S / \mathrm{CNR}(P)$ by $|\mathcal{M}|$ cancels $|\mathcal{M}|$ identically:
     $$T_{\mathrm{spectral}}(\mathcal{M}) \;=\; W_{\mathrm{tot}} \cdot |\mathcal{M}| \;\ge\; \tau_{\mathrm{det}} S \cdot \frac{|\mathcal{M}|}{\sum_{I \in \mathcal{M}} \mathrm{CNR}(Z_I)} \;\ge\; \tau_{\mathrm{det}} S \cdot \eta_{\max}^{-\min_{I \in \mathcal{M}} |I|} \;\ge\; 34^m \tau_{\mathrm{det}} S \;=\; \Omega(34^m S)!$$
   - **Dimension Floor Even at Zero Noise ($m=1$):** Even ignoring bulk variance completely, recovering $K = U_{\mathrm{LP}} \ge \pi(B)$ relations requires $W_{\mathrm{tot}} \ge K$ frequency samples, costing $K \cdot \pi(B) \ge \pi(B)^2 \approx 2^{92\text{–}107}$ ops.

---

## 2. Part 2 & Part 3 Derivations — 1D Algebraic Folding & Pool-Product Group Testing

### 2.1 1D Algebraic Line $F_b(x) = F(x, b_0)$ ($|x| \le A$, $\deg F_b = d$)
Let $N_{\mathrm{line}} = 2A + 1$, $w = \max_{|a|\le A}\log_2|F_b(a)| \approx 355\text{–}430$, and $P_{\mathrm{FB}} = \prod_{p \le B} p$ ($\log_2 P_{\mathrm{FB}} = \frac{B}{\ln 2}(1+o(1)) \approx 2^{48\text{–}51}$ bits).
1. **Ideal-Theoretic Degree & Bit-Size Conservation Law:**
   - For any integer $a \in \mathbb{Z}$, $F_b(a) \mid P_{\mathrm{FB}}^e \iff P_{\mathrm{FB}}^e \in (F_b(x), x - a)\mathbb{Z}[x]$ (via the evaluation quotient $\mathbb{Z}[x]/(x-a) \cong \mathbb{Z}$).
   - In $\mathbb{Q}[x]$ without specializing $x$, $\deg(P_{\mathrm{FB}}^e) = 0 < d = \deg F_b(x)$, so Euclidean division $P_{\mathrm{FB}}^e \bmod F_b(x) = P_{\mathrm{FB}}^e$ is **identically vacuous**: $F_b(x)$ sits in the *divisor/modulus*, not the dividend.
   - Encoding smoothness purely in $\mathbb{Z}[x]$ without $G_A(x) = \prod_{|a|\le A}(x-a)$ requires the value-set polynomial $\Phi_{\mathrm{smooth}}(x) = \prod_{m \in \mathcal{S}_B(2^w)} (F_b(x) - m)$ of degree $2d \Psi(2^w, B) \approx 2^{337} \gg A$.
   - Encoding the interval $[-A, A]$ requires $G_A(x) = \prod_{|a|\le A}(x-a)$ of degree $2A + 1 = \Theta(A)$ and bit-size $\Theta(A\log A)$; reducing $P_{\mathrm{FB}}^e$ across $\mathbb{Z}[x]/(F_b(x), G_A(x)) \twoheadrightarrow \prod_{|a|\le A} \mathbb{Z}/F_b(a)\mathbb{Z}$ is algebraically isomorphic to Bernstein's remainder tree, enforcing $\Omega(A w \log K_{\mathrm{FB}} \log\log K_{\mathrm{FB}} \log(K_{\mathrm{FB}}/w)) \approx 2^{25} A$ bit-ops (or $\Omega(K_{\mathrm{FB}}) \approx 2^{51}$ bit-ops per line if $A w < K_{\mathrm{FB}}$).
   - Finite-difference evaluation $\Delta^d F_b(a) = d! c_d$ already costs $d w \cdot (2A+1) \ge 355 (2A+1)$ bit-ops/line.
2. **Frobenius / Subresultant $\gcd(F_b(x), \prod_{p \in \mathcal{I}}(x^p - x))$ Audit:**
   - Over $\mathbb{F}_p$, $\gcd_{\mathbb{F}_p}(F_b(x), x^p - x)$ only recovers the modular roots $r_{p,k}(b_0) \equiv b_0 R_{p,k} \pmod p$, which are *already known* in $O(1)$ multiplications from one-time roots $R_{p,k}$ of $f(X) \equiv 0 \pmod p$ (and touching all $\pi(B)$ primes on one short line costs $\Omega(\pi(B)) \gg A_q^{1/2}$).
   - Batching $x^E \equiv x \pmod{(F_b(x), P_{\mathcal{I}})}$ across $p \in \mathcal{I}$ requires $\operatorname{lcm}_{p \in \mathcal{I}}(p-1) \mid (E-1) \implies \log_2 E = \Theta(L_{\mathcal{I}})$, costing $\tilde{\Omega}(L_{\mathcal{I}}^2)$ bit-ops (quadratically worse than per-prime).
3. **Pollard–Strassen $\sqrt{A}$ Baby-Step/Giant-Step Folding $H(y) = \prod_{j=0}^{m-1} F_b(y+j) \bmod P_{\mathcal{I}}^e$:**
   - Costs $\tilde{\Theta}((m + A/m) L_{\mathcal{I}} e) \ge \tilde{\Theta}(\sqrt{A} \cdot B e)$ bit-ops per line; across $S/A$ lines this is $\tilde{\Omega}(S \cdot B e / \sqrt{A}) \gg S$ since $B e \ge 2^{55} \gg \sqrt{A} \le 2^{46.5}$.
   - Simultaneously triggers Pool-Product Percolation for all $m \ge 2$ (Part 3).

### 2.2 Non-Adaptive & Adaptive Group Testing / Pool-Product Percolation
Partition $[0, S)$ into $M = S/m$ pools $P_1, \dots, P_M$ of size $m \ge 2$.
1. **Linear Combinations Fail Smoothness Homomorphism:** $B$-smoothness is multiplicative, not additive: if $F(x^*)$ is $B$-smooth and $F(x')$ is non-smooth, $c_{x^*} F(x^*) + c_{x'} F(x')$ has $p$-divisibility density $1/p$, erasing $x^*$'s smoothness completely.
2. **Pool-Product Bit-Length Invariance:** $\Pi(P_j) = \prod_{x \in P_j} F(x)$ has bit-length $m w$, sitting at level $\log_2 m$ of the $S$-leaf Bernstein product tree! Forming $\Pi(P_j)$ across $S/m$ pools already costs $\Theta(S w \log(mw)\log\log(mw)) \gg S$ bit-ops, and remainder-tree reduction against $P_{\mathrm{FB}}^e$ saves only $\frac{\log_2 m}{\log_2(K_{\mathrm{FB}}/w)} \le 15\%$ of $2^{25}$ bit-ops/point.
3. **Exact Cross-Prime False-Positive Percolation Bound (Even Under a Free 1-Op Pool-GCD Oracle):**
   Let $G(P_j) = \gcd(\prod_{x \in P_j} F(x), P_{(P_0, B]}^e)$.
   - Requiring $\Pi(P_j) \mid P_{\mathrm{FB}}^e$ tests the **AND** of smoothness across $P_j$ (probability $\rho_{\mathrm{rel}}^m \approx 2^{-44 m}$), missing $1 - 2^{-44(m-1)}$ of relations.
   - Thresholding $\log_2 G(P_j) \ge \Theta_{\mathrm{pool}}$: for $e \ge w$, $\log_2 G(P_j) = \sum_{x \in P_j} W_0(x)$, where background $W_0(x)$ ($P_0 = 64, B = 2^{50}$) has $\mu_0 = 44$b, $\sigma_0^2 = 1{,}777\text{b}^2$ (1-sided) / $\mu_0 = 88$b, $\sigma_0^2 = 3{,}555\text{b}^2$ (2-sided), and positive third cumulant $\kappa_3 > 0$ (right-skewed). A single smooth spike shifts $\log_2 G(P_j)$ by $\Delta = T - \mu_0 \approx 145$b (1-sided, $\mathrm{CNR}_0 = 11.83$) or $285$b (2-sided, $\mathrm{CNR}_0 = 22.85$).
   - By Berry–Esseen + positive skewness ($e = 1$ exponent-clipping is strictly worse as small primes $p \le m$ saturate at $1 - (1 - q_p/p)^m \to 1$), catching $\ge 50\%$ of true spikes forces empty-pool false-positive probability $P_{\mathrm{FP}}(m) \ge \bar{\Phi}(\sqrt{\mathrm{CNR}_0 / m}) - O(m^{-1/2})$:
     - Dorfman 2-stage queries/point: $\frac{1}{m} + P_{\mathrm{FP}}(m) \ge \mathbf{0.165} = \Omega(1)$ ($\min$ at $m^* = 10$)!
     - Arbitrary $d$-ary adaptive splitting tree: $\ge \mathbf{0.08} = \Omega(1)$ queries/point!

---

## 3. Part 4 Derivation — Sub-Bit-Op / Minimal Boolean-Circuit Sieving Constant $c_{\mathrm{min}}$

Using the program-standard bit-op unit (`52`, `65`, `66`, `88`: 1 full-adder slice = 1 bit-op; 1 full adder = 5 two-input Boolean gates):
1. **Primorial Wheel Dichotomy:**
   - *Coprime Lattice Wheeling ($\gcd(i, j, W) = 1$):* Splitting 2D $j$-lines by $\gcd(j, 30)$ into $\varphi(\gcd(j, 30))$ constant-stride sub-lines skips $1 - \frac{2}{3}\cdot\frac{24}{25} = \mathbf{36.0\%}$ of raw lattice cells ($0.640\times = -0.64$b; asymptotic $\zeta(2)^{-1} = 6/\pi^2 = 0.6079\times = -0.72$b) with **zero** $E_{\mathrm{eff}}$ inflation! On 12D `BN254` ($O_{K_h}^2$), $\zeta_{K_h}(2)^{-1} \approx 0.90$ ($-0.15$b).
   - *Smooth-Residue Pre-Filtering ($W_{\le 64}(x) \ge \mu + t\sigma$):* Because $p \le 64$ has tiny Dickman boost ($+3.12\text{b} = +0.433\sigma$ on $\sigma = 7.2\text{b}$), filtering to $\bar{\Phi}(t)$ expands $S_{\mathrm{amb}}$ by $\bar{\Phi}(t - 0.433)^{-1.45}$, capping point savings at $\le 0.15$b while breaking constant-stride stepping (net hardware loss).
2. **1-Bit Stochastic Thinning vs. 2-Band 4-Bit Saturating Unary Counter:**
   - *1-Bit Stochastic Thinning ($p_{\mathrm{inc}} = \frac{\log_2 p}{50}$):* Injects $\sigma_{\mathrm{quant}} \approx 70$ bits of binomial shot noise on smooth spikes, collapsing survival or exploding false positives to $\sim 25\%$.
   - *2-Band 4-Bit Saturating Unary Counter ($w_1 = +1 \leftrightarrow 18\text{b}$ on $(64, 2^{27}]$, $w_2 = +2 \leftrightarrow 38\text{b}$ on $(2^{27}, B]$, saturating at bit `c3` = threshold):* Deterministic quantization error $\sigma_{\mathrm{quant}} \approx 6$b; `+1` incrementer uses `0 + 2 + 2 + 1 = 5` 2-input Boolean gates ($2.5$ adder bit-ops); `+2` incrementer skips `c0` and uses `0 + 2 + 1 = 3` 2-input gates ($1.5$ adder bit-ops); threshold scan is a **1-bit OR** on `c3` ($1.0$ bit-op/cell)! Cuts per-side counter+scan from `66`'s $26.2$ bit-ops down to **$5.6$ bit-ops/cell** ($11.2$ raw 2-input gates).
3. **One-Sided Sieving + $16\text{ KB}$ `Surv1` 1-Bit Replay + Base-2 PRP + Stage-2 PB-Bernstein:**
   - Sieve ONLY the sparser side ($g$-side on `BN254`; Algebraic side on `DSA`/`MODP`/`RSA`, $2.07$ hits/cell: $5.6$ counter/scan $+ 17.5$ tile/bucket pointer arithmetic $= \mathbf{23.1\text{ bit-ops/cell}}$).
   - Replay Side-1 primes against a $16\text{ KB}$ L1 `Surv1[0..2^17-1]` 1-bit mask (**$2.1$ bit-ops/cell**) to get exact $C_1$, then run 1 base-2 Fermat PRP test ($2.6\text{–}3.1$ bit-ops/cell), dropping survivors to **$2^{-23.0}$ (`BN254`)**, **$2^{-20.9}$ (`DSA`/`MODP`)**, **$2^{-20.6}$ (`RSA` $\ell=55.0$)**.
   - Test Side 2 via PB-Bernstein ($17.5\text{ TB}$ / $400\text{ GB}$ tree $< 0.5\%$ of `LA` RAM): **$3.5$ bit-ops (`BN254`)**, **$9.2$ bit-ops (`DSA`/`MODP`)**, **$11.5$ bit-ops (`RSA`)**, eliminating 100% of Side-2 sieving!
   - **Resulting Dedicated-ASIC Minimum $c_{\mathrm{min}}^{\mathrm{ASIC}}$:**
     - `DSA-2048` / `MODP-2048`: $0.640 \times 38.5 = \mathbf{24.6 \approx 2^{4.62}\text{ bit-ops/loc}}$ (**$-1.87\text{b}$** vs. `66`'s $90$; **$-0.87\text{b}$** vs. idealized $45$).
     - `RSA-2048`: $0.640 \times 41.0 = \mathbf{26.2 \approx 2^{4.71}\text{ bit-ops/loc}}$ (**$-1.78\text{b}$** vs. `88`'s $90$; **$-0.78\text{b}$** vs. idealized $45$).
     - `BN254` (12D): $0.90 \times 31.9 = \mathbf{28.7 \approx 2^{4.84}\text{ bit-ops/loc}}$ (**$-1.16\text{b}$** vs. `65`'s $64$).
   - **Unreachable Zero-Routing Counter-Only Floor:** $0.608 \times 11.7 = \mathbf{7.1 \approx 2^{2.83}}$ (2D) / $0.90 \times 11.7 = \mathbf{10.5 \approx 2^{3.39}}$ (12D) adder bit-ops/loc ($14.2$ / $21.0$ raw 2-input gates/loc).
   - **Single-Key Total $C_1$ Impact:** Shaves $-1.4\text{ to }-1.5$b on 2048b (`RSA-2048`: $2^{98.0}$ ideal-$c_{\mathrm{init}}$ / $2^{98.7}$ honest-$Q_{\max}$; `DSA-2048`: $2^{99.7}$; `MODP-2048`: $2^{100.5}$) and $-0.9$b on `BN254` ($2^{101.1}$)—strictly $< 2$ bits, sealing single-key ($K=1$, zero-setup) Shor-family targets against any $\ge 2^{10}$ drop!
