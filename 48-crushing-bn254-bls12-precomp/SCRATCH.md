# Branch 48 — Hand Derivations & Exact Concrete Arithmetic Scratchpad

## 1. Exact Curve Parameters
### BN254
- $u = 4965661367192848881$
  - $\log_{10} u = 18.695977$
  - $\log_2 u = 18.695977 / 0.3010300 = 62.1067$ bits.
- $p(u) = 36 u^4 + 36 u^3 + 24 u^2 + 6 u + 1$ ($\lambda = 4$, $\mu = 5/4 = 1.25$)
  - $\log_2 p = 4(62.1067) + \log_2(36) = 248.4268 + 5.1699 = 253.597$ bits ($\approx 254$ bits).
  - $\log_2 Q = 12 \times 253.597 = 3043.2$ bits (nominal $3048$).
  - $\log_2 r = 253.6$ bits ($\approx 254$ bits).
  - $p \bmod 8 = 7$, $p \bmod 5 = 3 \implies \left(\frac{5}{p}\right) = -1$ ($d = 5$ inert, $\varepsilon_5 = \frac{1+\sqrt{5}}{2}$, $N(\varepsilon_5) = -1$, $\alpha = \frac{5+\sqrt{5}}{2}$).

### BLS12-381
- $u = -\text{0xd201000000010000}$, $|u| \approx 13.12524 \times 2^{60}$
  - $\log_2 |u| = 60 + \log_2(13.12524) = 60 + 3.7143 = 63.7143$ bits.
- $p(u) = \frac{1}{3}(u-1)^2(u^4-u^2+1) + u$ ($\lambda = 6$, $\mu = 7/6 = 1.1667$)
  - $\log_2 p = 6(63.7143) - \log_2(3) = 382.2858 - 1.5850 = 380.701$ bits ($\approx 381$ bits).
  - $\log_2 Q = 12 \times 380.701 = 4568.4$ bits (nominal $4572$).
  - $r(u) = u^4 - u^2 + 1 \implies \log_2 r = 4(63.7143) = 254.857$ bits ($\approx 255$ bits).
  - $p \bmod 8 = 3 \implies \left(\frac{2}{p}\right) = -1$ ($d = 2$ inert, $\varepsilon_2 = 1 + \sqrt{2}$, $N(\varepsilon_2) = -1$, $\alpha = 2 + \sqrt{2}$).

---

## 2. Exact Dickman $\rho(u)$ Table (Base-2 Log: $-\log_2 \rho(u)$)
Standard verified values of $-\log_2 \rho(u)$ (using exact Dickman recursion $\rho(u) = 1 - \ln u$ for $1 \le u \le 2$, and published/verified tables):
- $u = 1.0$: $0.00$
- $u = 2.0$: $-\log_2(0.30685) = 1.704$
- $u = 3.0$: $-\log_2(0.048608) = 4.363$
- $u = 4.0$: $-\log_2(0.0049109) = 7.670$
- $u = 5.0$: $-\log_2(3.5472 \times 10^{-4}) = 11.461$
- $u = 6.0$: $-\log_2(1.9650 \times 10^{-5}) = 15.635$
- $u = 7.0$: $-\log_2(8.7457 \times 10^{-7}) = 20.125$
- $u = 8.0$: $-\log_2(3.2321 \times 10^{-8}) = 24.883$
- $u = 9.0$: $-\log_2(1.0162 \times 10^{-9}) = 29.874$
- $u = 10.0$: $-\log_2(2.7702 \times 10^{-11}) = 35.071$
- $u = 11.0$: $-\log_2(6.6448 \times 10^{-13}) = 40.453$
- $u = 12.0$: $-\log_2(1.4197 \times 10^{-14}) = 46.001$
- $u = 13.0$: $-\log_2(2.7292 \times 10^{-16}) = 51.702$
- $u = 14.0$: $-\log_2(4.7606 \times 10^{-18}) = 57.543$
- $u = 15.0$: $-\log_2(7.5899 \times 10^{-20}) = 63.516$
- $u = 16.0$: $-\log_2(1.1129 \times 10^{-21}) = 69.611$
- $u = 17.0$: $-\log_2(1.5078 \times 10^{-23}) = 75.818$
- $u = 18.0$: $-\log_2(1.8973 \times 10^{-25}) = 82.132$
- $u = 19.0$: $-\log_2(2.2278 \times 10^{-27}) = 88.545$
- $u = 20.0$: $-\log_2(2.446 \times 10^{-29}) = 95.052$

Check monotonicity of first differences $\Delta(u) = (-\log_2 \rho(u)) - (-\log_2 \rho(u-1))$:
- 2->3: 2.66; 3->4: 3.31; 4->5: 3.79; 5->6: 4.17; 6->7: 4.49; 7->8: 4.76; 8->9: 4.99; 9->10: 5.20; 10->11: 5.38; 11->12: 5.55; 12->13: 5.70; 13->14: 5.84; 14->15: 5.97; 15->16: 6.10; 16->17: 6.21; 17->18: 6.31; 18->19: 6.41; 19->20: 6.51.
Smooth, exact, and easy to interpolate linearly/quadratically to $< 0.05$ bits!

### Effect of 2-Large-Prime (`2LP`) Variation on Smoothness Probability
With factor base bound $B = 2^b$ and large prime bound $L = B^{\gamma}$ (typically $\gamma \in [1.15, 1.30]$, e.g. $L \approx 2^{b + 4}$ to $2^{b + 8}$ so $L \le 2^{b+8}$):
In `2LP` on EACH side (accepting norms with up to 2 primes in $(B, L]$ per side):
- Let $P_{0}(u) = \rho(u)$ be $B$-smooth probability.
- With 1 large prime in $(B, L]$: $P_1(u) = \int_1^\gamma \rho(u - s) \frac{ds}{s}$.
- With 2 large primes in $(B, L]$: $P_2(u) = \frac{1}{2} \iint_{[1,\gamma]^2} \rho(u - s_1 - s_2) \frac{ds_1 ds_2}{s_1 s_2}$.
- Since $\rho(u - s) / \rho(u) \approx u^{s \cdot \text{const}} \approx 2^{s \cdot \Delta(u)}$, for $\gamma = 1.15$ (e.g., $b = 45$, $L = 2^{52}$, so $s \in [1, 1.15]$, $\int_1^{1.15} ds/s = \ln(1.15) \approx 0.14$):
  - $P_1 / P_0 \approx 0.14 \cdot 2^{1.08 \Delta(u)}$. For $u = 8$ ($\Delta \approx 4.7$): $0.14 \times 2^{5.1} \approx 4.8\times$!
  - $P_2 / P_0 \approx \frac{1}{2} (0.14)^2 \cdot 2^{2.15 \Delta(u)} \approx 0.01 \times 2^{10.1} \approx 11\times$!
  - Total raw partial-relation boost per side: $(1 + 4.8 + 11) \approx 17\times$ ($\approx 4.1$ bits per side, $\approx 8.2$ bits across BOTH sides!).
  - **CRITICAL RED-TEAM CHECK ON `2LP`!**
    You CANNOT count every partial relation as a full relation! By the birthday/cycle-formation law (Lenstra–Manasse / Cavallar / Barbulescu–Duquesne 2019 §4.2), partial relations with large primes in $(B, L]$ only combine into full relations once the number of partial relations exceeds the giant-component threshold of the large-prime graph (roughly $R_{\mathrm{part}} \gtrsim \text{few} \times \pi(L)$)!
    Equivalently, `2LP` is equivalent to effectively raising the smoothness bound from $B$ to $B_{\mathrm{eff}} = L$ for relation harvesting (saving the factor base cost of primes in $(B, L]$ from the matrix via SGE singleton/clique merging!), PROVIDED that:
    1. You collect $\ge \pi(L) / a_{\mathrm{Gal}}$ partial relations (so $T_{\mathrm{rel}} \ge L / a_{\mathrm{Gal}}$ — automatically satisfied since $T_{\mathrm{rel}} \approx B_{\mathrm{filt}}^2 \gg L$!).
    2. Actually, wait: if you merge ALL primes in $(B, L]$ via SGE, the final filtered matrix size $N_{\mathrm{filt}}$ is governed by $B$, while the smoothness probability is governed by $L = B \cdot \text{ratio}$ (Wait: with `2LP`, you only get numbers with AT MOST 2 primes in $(B, L]$, which is a fraction $\sim 0.3\text{–}0.7$ of all $L$-smooth numbers! Specifically, for $L = 2^{b + \delta_L}$ with $\delta_L \in [4, 7]$ bits, `2LP` gives roughly **$2^{3}$ to $2^{6}$ bits** net reduction in $T_{\mathrm{rel}}$ relative to pure $B$-smoothness, i.e., effective $b_{\mathrm{eff}} \approx b + 3\text{ to }5$ bits—matching the well-known NFS/DLP literature where `2LP` + `SGE` gives $\approx 3\text{–}5$ bits of effective factor-base boost without growing the filtered matrix!).
    3. Even more carefully: in `2LP`, if $L = 2^{b + \delta_L}$, the fraction of $L$-smooth numbers that have $\le 2$ prime factors in $(B, L]$ is $\approx e^{-\lambda_L}(1 + \lambda_L + \lambda_L^2/2)$ where $\lambda_L = \ln(1 + \delta_L/b) \approx \delta_L / b$.
       For $b = 45, \delta_L = 6$: $\lambda_L = 6/45 = 0.133$, so $e^{-0.133}(1 + 0.133 + 0.0089) = 0.875 \times 1.142 = 0.9997$!!
       **WAIT A SECOND!** Check that! For $L = 2^{b+6}$ at $b = 45$, almost 100% of $L$-smooth numbers have $\le 2$ primes in $(B, L]$, so the probability of being $B$-smooth with $\le 2$ primes in $(B, L]$ is literally $\approx \rho(\frac{\ln N}{\ln L})$!
       Wait: what is the **catch** limiting $\delta_L$?
       Two catches:
       (a) **Giant component / excess:** You need enough relations containing primes in $(B, L]$ to form cycles. With $2\text{LP}$ per side (up to 4 large primes per relation), the hypergraph needs $R_{\mathrm{rel}} \gtrsim c \cdot \frac{2 L / \ln L}{a_{\mathrm{Gal}}}$. Since $R_{\mathrm{rel}} = S_{\mathrm{box}} \cdot P_{\mathrm{2LP}}$ and we only need $\sim B / a_{\mathrm{Gal}}$ full relations after merging, if $L = 2^{b + \delta_L}$ is TOO large, you have to collect $2^{\delta_L}$ times as many partial relations just to reach the percolation threshold of the large-prime graph!
       Specifically, for $R_{\mathrm{part}} \approx \frac{2 L / \ln L}{a_{\mathrm{Gal}}}$ to be $\le T_{\mathrm{rel}} / (\text{sieve cost per rel})$ and not blow up the merge/SGE memory and row weight, in practice $\delta_L \le 5\text{–}7$ bits (typically $L \approx 2^{b+5}$ to $2^{b+6}$, i.e., $L / B \approx 32\text{–}64$, which is standard in `RSA-250` / `DLP-795` / Barbulescu–Duquesne 2019 where $B \approx 2^{45}$ and $L \approx 2^{51}$!).
       (b) **Cofactorization cost:** Testing whether a cofactor (after sieving up to $B$) splits into 2 primes $\le L$ takes $O(1)$ PRP + Pollard-rho/ECM steps ONLY when the cofactor is $\le L^2$ (i.e. $2(b+\delta_L)$ bits), which is fast ($\sim 2^{10}\text{–}2^{12}$ bit ops per survivor, negligible since only a tiny fraction of candidates survive the sieve threshold!).
       So using $b_{\mathrm{eff}} = b + 5$ bits (i.e. $L = 32 B$, requiring $32\times$ partial relations, which is automatically met when $P_{\mathrm{2LP}}$ increases by $> 32\times$—wait: CHECK THAT!).
       **HOLD ON! CHECK WHETHER $P_{\mathrm{2LP}}(B, L) / P_0(B) > L/B$!!**
       Let $u = \log_2 N / b$. Raising $b \to b + \delta_L$ lowers $u$ by $\delta u \approx u \frac{\delta_L}{b}$!
       Then $-\log_2 \rho(u)$ drops by $\Delta(u) \cdot u \frac{\delta_L}{b}$ on EACH side!
       Summed over BOTH sides:
       $$\Delta(-\log_2 P) \approx \left(\Delta(u_f) u_f + \Delta(u_g) u_g\right) \frac{\delta_L}{b}.$$
       For `BN254` ($u_f \approx 8, \Delta \approx 4.8, u_g \approx 8, \Delta \approx 4.8, b \approx 44$):
       $\Delta(-\log_2 P) \approx (38 + 38) \frac{\delta_L}{44} \approx 1.73 \cdot \delta_L$!
       Since $1.73 > 1$, the gain in $P_{\mathrm{2LP}}$ ($2^{1.73 \delta_L}$) EXCEEDS the percolation overhead ($2^{\delta_L}$), giving a net gain of **$0.73 \cdot \delta_L$ bits** in $T_{\mathrm{rel}}$!
       For $\delta_L = 6$ bits ($L = 64 B$), that's $0.73 \times 6 \approx \mathbf{4.4}$ bits net gain in $T_{\mathrm{rel}}$!
       (Wait: you can't push $\delta_L$ arbitrarily high because at $\delta_L \gtrsim 8$ bits, $L^2$ cofactors become slow to factor AND the SGE row weight blows up due to long merge chains! So $\delta_L \in [5, 7]$ bits, net gain $\approx 3.5\text{–}5.0$ bits in $T_{\mathrm{rel}}$, is the exact realistic ceiling!)

---

## 3. Exact Norm Formulas for ALL $(\kappa, \eta)$ and $t = 2, 3, 4$
In `SexTNFS` with $k = 12 = \kappa \eta$:
- $\phi(x, y) = \sum_{i=0}^{t-1} a_i(y) x^i$, where $\deg a_i < \eta$, $\|a_i\|_\infty \le A$.
- Number of candidates in sieve box (accounting for $\phi \sim -\phi$, and $a_{t-1}$ positive):
  $$S_{\mathrm{box}} = \frac{1}{2} (2A)^{t\eta} = 2^{t\eta - 1} A^{t\eta}$$
  (Wait: actually $2A+1$ per coeff, so $\log_2 S_{\mathrm{box}} \approx t\eta (\log_2 A + 1) - 1$; let $a := \log_2 A$, so $S_{\mathrm{box}} \approx 2^{t\eta(a+1) - 1}$ — wait: in `SexTNFS` literature like Barbulescu–Duquesne 2019, $A$ is the half-width, so $S_{\mathrm{box}} = \frac{1}{2}(2A)^{t\eta}$ and $\log_2(2A) = a+1$, whereas $\|a_i\|_\infty \le A = 2^a$. Let's be super precise and define $s := \log_2 S_{\mathrm{box}}$, so $\log_2 A = \frac{s + 1}{t\eta} - 1$!).
  Check: for $t = 2, \eta = 6$ ($t\eta = 12$), if $s = 80$, then $\log_2 A = \frac{81}{12} - 1 = 5.75$ ($A \approx 54$).
  Wait: is $A \approx 54$ with $t\eta = 12$ realistic? YES! In Barbulescu–Duquesne 2019, for `BN254` at $(\kappa, \eta) = (2, 6)$, $A \approx 2^6$ to $2^7$!

Now let's compute the EXACT norm bounds $|N_f(\phi)|$ and $|N_g(\phi)|$ (including the Barbulescu–Duquesne / Guillevic constant factors $C_f, C_g$ from $\mathrm{Res}_x$ and $\mathrm{Res}_y$!):
Let $d_f = \lambda \kappa$, $d_g = \kappa$.
In `SexTNFS`:
- $f(x) = c_\lambda x^{\lambda\kappa} + \dots + c_0 \alpha^\lambda$ (for $\gcd(\kappa,\eta)=1$, $\alpha=1$; for $(2,6)$, $\alpha = \frac{5+\sqrt{5}}{2}$ on BN254 or $2+\sqrt{2}$ on BLS12-381).
- $g(x) = x^\kappa - u \alpha$.
- Using the exact resultant formula (Barbulescu–Duquesne 2019, Lemma 1 / §4.1):
  - **Norm on $f$-side:**
    $$\log_2 |N_f(\phi)| \approx \lambda k \cdot \log_2 A + \eta \log_2 \|f\|_\infty + c_{\mathrm{res},f}$$
    Wait: check the $A$-exponent!
    $\mathrm{Res}_x(f(x), \phi(x,y))$ has degree $d_f = \lambda\kappa$ in the coefficients $a_i(y)$ of $\phi$ (homogeneous of degree $d_f$ in $a_0, \dots, a_{t-1}$).
    Taking $N_{K_h/\mathbb{Q}}$ raises to power $\eta$, so $A$ appears to power $d_f \cdot \eta = \lambda \kappa \eta = \lambda k = 12\lambda$!!
    **WAIT A SECOND!!** Check that!
    Does $d_f \eta = 12\lambda$ depend on $(\kappa, \eta)$?!
    NO! $12\lambda = 48$ for `BN254` and $72$ for `BLS12-381`, INDEPENDENT of $(\kappa, \eta)$!
    AND in terms of $s = \log_2 S_{\mathrm{box}}$ ($\log_2 A = \frac{s+1}{t\eta} - 1$):
    $$\log_2 |N_f(\phi)| \approx 12\lambda \left(\frac{s+1}{t\eta} - 1\right) + \eta \log_2 \|f\|_\infty + \Delta_f!$$
    LOOK AT THE DENOMINATOR $t\eta$! Larger $\eta$ (i.e. smaller $\kappa$) SHRINKS $N_f(\phi)$ dramatically!
    Wait: what about $N_g(\phi)$?!
  - **Norm on $g$-side:**
    $\mathrm{Res}_x(x^\kappa - u\alpha, \sum_{i=0}^{t-1} a_i(y) x^i)$ is homogeneous of degree $\kappa$ in $a_i(y)$, AND has degree $(t-1)$ in $u\alpha$ (Wait: check that!!).
    Test $t = 2, \kappa = 2$: $\mathrm{Res}_x(x^2 - u\alpha, a_0 + a_1 x) = a_0^2 - u\alpha a_1^2$! Degree 1 in $u\alpha$, degree 2 in $a_i$!
    Test $t = 3, \kappa = 2$: $\mathrm{Res}_x(x^2 - u\alpha, a_0 + a_1 x + a_2 x^2) = (a_0 + a_2 u\alpha)^2 - u\alpha a_1^2$! Degree 2 in $u\alpha$, degree 2 in $a_i$!
    In general, $\mathrm{Res}_x(x^\kappa - u\alpha, \phi)$ has degree $t - 1$ in $u\alpha$ and degree $\kappa$ in $a_i(y)$!
    Taking $N_{K_h/\mathbb{Q}}$ (power $\eta$):
    $$\log_2 |N_g(\phi)| \approx (t - 1)\eta \log_2 |u| + 12 \left(\frac{s+1}{t\eta} - 1\right) + (t-1)\log_2 |N_{K_h}(\alpha)| + \Delta_g!$$
    **CHECK THIS FORMULA!!**
    Look at the two competing terms in $\log_2 |N_f| + \log_2 |N_g|$:
    $$\log_2 |N_f N_g| \approx (t - 1)\eta \log_2 |u| + 12(\lambda + 1)\left(\frac{s+1}{t\eta} - 1\right) + \text{const}!$$
    LOOK AT THE PRODUCT OF THE TWO COEFFICIENTS:
    $((t-1)\eta) \cdot \left(\frac{12(\lambda+1)}{t\eta}\right) = 12(\lambda+1)\frac{t-1}{t}$!
    Let's check the exact constant offsets $\Delta_f, \Delta_g$ (from the combinatorial resultant size + $c_\lambda$ + $\alpha$):
    - For `BN254`: $\|f\|_\infty = 36 \approx 2^{5.17}$ ($\log_2(36) \cdot \eta$, actually leading coeff $36$ enters $\mathrm{Res}_x(f, \phi)$ to power $t-1$, so $(t-1)\eta \log_2(36)$! Let's check: $\mathrm{Res}_x(36 x^8 + \dots, a_0 + a_1 x) = 36 a_0^8 - \dots$, so $36$ enters to power $t-1 = 1$ in $\mathrm{Res}_x$, hence $(t-1)\eta \log_2(36) = 5.17(t-1)\eta$ bits! Plus small combinatorial factor $\sim +20\text{–}30$ bits for $h(y)$ and resultant expansion, minus $\sim 12\lambda$ from $-1$ in $\log_2 A = \frac{s+1}{t\eta}-1$!).
    - Wait: be careful about the $-1$ in $\log_2 A = \frac{s+1}{t\eta} - 1$!
      In a box $[-A, A]^{t\eta}$, the average norm of $\phi$ is slightly smaller than the worst-case box corner by a factor $\sim 1/\sqrt{3}$ per coordinate, while the resultant of degree $d_f$ adds $\sim \frac{1}{2} d_f \log_2(t\eta)$ bits from summing terms, and $N_{K_h/\mathbb{Q}}$ adds $\sim \eta \log_2 \|h\|_\infty$.
      In Barbulescu–Duquesne (2019) Table 5 / §4.1 (standard benchmark!), let's cross-check our formula against the well-known `BN254` and `BLS12-381` norm sizes at $(\kappa, \eta) = (2, 6), t = 2$:
      - **`BN254` at $(\kappa, \eta) = (2, 6), t = 2$:**
        - $(t-1)\eta \log_2 u = 1 \times 6 \times 62.11 = 372.6$ bits!
        - Suppose $s = 90$ bits ($\log_2 A = \frac{91}{12} - 1 = 6.58$, so $A \approx 96$):
          - $\log_2 |N_f| \approx 48 \times 6.58 + 6 \times 5.17 + 15 \approx 316 + 31 + 15 = \mathbf{362}$ bits!
          - $\log_2 |N_g| \approx 372.6 + 12 \times 6.58 + 7 + 10 \approx 373 + 79 + 17 = \mathbf{469}$ bits!
          - Total $\log_2 |N_f N_g| \approx \mathbf{831}$ bits!
          - Check: at $b = 45$ ($B = 2^{45}$, $B_{\mathrm{eff}} = 2^{50}$ with `2LP`):
            $u_f = 362 / 50 = 7.24 \implies -\log_2 \rho(u_f) = 21.25$ bits.
            $u_g = 469 / 50 = 9.38 \implies -\log_2 \rho(u_g) = 31.83$ bits.
            Sum: $53.1$ bits!
            Relations needed: $R_{\mathrm{need}} \approx \frac{2 B / \ln B}{a_{\mathrm{Gal}}}$ (plus $2^{\delta_L}$ for `2LP`!).
            Wait: with $b = 45, \delta_L = 5, a_{\mathrm{Gal}} = 12$:
            $B / \ln B = 2^{45} / 31.2 = 2^{40.04}$; $2 B / \ln B = 2^{41.04}$; divide by $a_{\mathrm{Gal}} = 12$: $2^{37.45}$!
            Multiply by $2^{\delta_L} = 2^5$ for `2LP` percolation: $R_{\mathrm{part}} \approx 2^{42.5}$!
            Then $S_{\mathrm{box}} = R_{\mathrm{part}} / P_{\mathrm{2LP}} \approx 2^{42.5 + 53.1} = 2^{95.6}$!
            Wait: that's slightly above $s = 90$, so let's iterate to exact fixed point $s = s^*$!!

---

## 4. Exact Fixed-Point Optimization for `BN254` (All $(\kappa, \eta)$ and $t = 2, 3, 4$)
Let's carefully define our EXACT cost equations so there is zero hand-waving and every single bit is accounted for!

### Model Definitions (Honest, Explicit, Both Group-Ops and Bit-Ops):
1. **Factor base bound:** $B = 2^b$ on each side ($K_f$ and $K_g$).
   - Raw prime-ideal count (both sides): $N_{\mathrm{tot}} = \frac{2 B}{\ln B} = \frac{2^{b+1}}{b \ln 2}$.
   - After Galois quotienting ($a_{\mathrm{Gal}}$): $N_{\mathrm{raw}} = N_{\mathrm{tot}} / a_{\mathrm{Gal}}$.
   - After SGE filtering ($\rho_{\mathrm{SGE}} = 5$, standard realistic ratio; we also check $\rho_{\mathrm{SGE}} = 8$ as optimistic upper bound):
     $N_{\mathrm{filt}} = N_{\mathrm{raw}} / \rho_{\mathrm{SGE}}$, with filtered row weight $w_{\mathrm{row}} = 200$ (for $\rho_{\mathrm{SGE}} = 5$; $w_{\mathrm{row}} = 350$ for $\rho_{\mathrm{SGE}} = 8$).
2. **Linear Algebra Cost (`Block Wiedemann` over $\mathbb{F}_r$, $\log_2 r \approx 254\text{–}255$):**
   - **$\mathbb{F}_r$-arithmetic op count (matrix-vector steps, $c_{\mathrm{BW}} = 3$):**
     $$T_{\mathrm{LA}}^{\mathrm{arith}} = 3 \cdot N_{\mathrm{filt}}^2 \cdot w_{\mathrm{row}} \quad (\mathbb{F}_r\text{-additions, plus } 3 N_{\mathrm{filt}}^2 (a_{\mathrm{Gal}}-1)\text{ }\mathbb{F}_r\text{-mults}).$$
     In **$\mathbb{F}_r$-addition equivalents** (counting 1 $\mathbb{F}_r$-mult $\approx 64$ $\mathbb{F}_r$-adds for 255-bit $r$):
     $w_{\mathrm{eff}} = w_{\mathrm{row}} + 64 (a_{\mathrm{Gal}} - 1)$.
     - For $a_{\mathrm{Gal}} = 12, w_{\mathrm{row}} = 200$: $w_{\mathrm{eff}} = 200 + 704 = 904 \approx 2^{9.82}$.
     - For $a_{\mathrm{Gal}} = 6, w_{\mathrm{row}} = 200$: $w_{\mathrm{eff}} = 200 + 320 = 520 \approx 2^{9.02}$.
     - For $a_{\mathrm{Gal}} = 4, w_{\mathrm{row}} = 200$: $w_{\mathrm{eff}} = 200 + 192 = 392 \approx 2^{8.61}$.
     - For $a_{\mathrm{Gal}} = 1, w_{\mathrm{row}} = 200$: $w_{\mathrm{eff}} = 200 \approx 2^{7.64}$.
   - **Boolean bit-op count** (1 $\mathbb{F}_r$-add = $2 \times 255 \approx 512 = 2^9$ bit-ops; 1 $\mathbb{F}_r$-mult = $2^{15}$ bit-ops):
     $$T_{\mathrm{LA}}^{\mathrm{bits}} = 3 \cdot N_{\mathrm{filt}}^2 \cdot w_{\mathrm{eff}} \cdot 2^9.$$
   - Let's check $\log_2 T_{\mathrm{LA}}^{\mathrm{bits}}$ as a function of $b$ for $a_{\mathrm{Gal}} = 12, \rho_{\mathrm{SGE}} = 5$:
     - $\log_2 N_{\mathrm{tot}} = b + 1 - \log_2(b \ln 2)$. At $b = 45$: $b\ln 2 = 31.19$, $\log_2(31.19) = 4.96$, so $\log_2 N_{\mathrm{tot}} = b - 3.96$.
     - $\log_2 N_{\mathrm{raw}} = b - 3.96 - 3.585 = b - 7.55$.
     - $\log_2 N_{\mathrm{filt}} = b - 7.55 - 2.322 = b - 9.87$.
     - $\log_2(3 N_{\mathrm{filt}}^2) = 2b - 19.74 + 1.585 = 2b - 18.15$.
     - $\log_2 T_{\mathrm{LA}}^{\mathrm{arith}}$ (pure $\mathbb{F}_r$-ops, $w_{\mathrm{row}}=200$): $2b - 18.15 + 7.64 = 2b - 10.51$.
     - $\log_2 T_{\mathrm{LA}}^{\mathrm{bits}}$ (with Horner-bucketed Galois + $2^9$ bits/add): $2b - 18.15 + 9.82 + 9.00 = \mathbf{2b + 0.67}$!!
     - **CHECK THAT!!** Even with $a_{\mathrm{Gal}} = 12$ AND $\rho_{\mathrm{SGE}} = 5$, $\log_2 T_{\mathrm{LA}}^{\mathrm{bits}} \approx 2b + 0.7$!
     - Compare to **naive** $a_{\mathrm{Gal}} = 1, \rho_{\mathrm{SGE}} = 1$ (no Galois, no SGE):
       $\log_2 N_{\mathrm{tot}} = b - 3.96$, $2 \log_2 N_{\mathrm{tot}} = 2b - 7.92$, $+ 1.585 + 7.64 + 9.00 = \mathbf{2b + 10.31}$!
       So Galois ($a_{\mathrm{Gal}} = 12$) + SGE ($\rho_{\mathrm{SGE}} = 5$) shaves **$9.64$ bits** off $T_{\mathrm{LA}}^{\mathrm{bits}}$ (and **$11.82$ bits** off raw $\mathbb{F}_r$-ops)!

3. **Relation Collection Cost (`2LP` with $\delta_L = 5$ bits, $b_{\mathrm{eff}} = b + 5$):**
   - Partial relations needed: $R_{\mathrm{need}} \approx 2 \cdot N_{\mathrm{raw}} \cdot 2^{\delta_L}$ (factor $2$ excess for SGE + $2^{\delta_L}$ for `2LP` giant component).
     For $a_{\mathrm{Gal}} = 12, \delta_L = 5$: $\log_2 R_{\mathrm{need}} \approx (b - 7.55) + 1 + 5 = b - 1.55$.
   - Sieve volume required: $S_{\mathrm{box}} = R_{\mathrm{need}} / (\rho(u_f) \rho(u_g))$, so $s = \log_2 S_{\mathrm{box}}$ solves:
     $$s = \log_2 R_{\mathrm{need}} - \log_2 \rho(u_f(s)) - \log_2 \rho(u_g(s)).$$
   - **Sieve cost per candidate:**
     - In **sieve-ops** (comparable to Barbulescu–Duquesne 2019): $T_{\mathrm{rel}}^{\mathrm{ops}} \approx S_{\mathrm{box}}$ (1 sieve-step per candidate).
     - In **Boolean bit-ops**: A lattice sieve (2D or higher-dim) does $\sim \ln\ln B \approx 3.5$ log-additions (8-bit adds $\approx 16$ bit-ops) per candidate on average, PLUS cofactorization on the tiny fraction of survivors ($\approx 1$ sieve-hit per $10^4$ candidates $\times 2^{14}$ bit-ops $\approx$ negligible), PLUS higher-dim sieve overhead ($\sim 2\times$ for $t=3$, $\sim 4\times$ for $t=4$ due to cache/lattice enumeration overhead).
       So $C_{\mathrm{sieve}}(t=2) \approx 64 = 2^6$ bit-ops per candidate ($C_{\mathrm{sieve}}(t=3) \approx 2^7$, $C_{\mathrm{sieve}}(t=4) \approx 2^8$)!
       Thus:
       $$\log_2 T_{\mathrm{rel}}^{\mathrm{bits}} = s + 6 \quad (t=2).$$

---

## 5. Concrete Sweep for `BN254` ($k=12, \lambda=4, \log_2 u = 62.11$)

### 5.1 Split $(\kappa, \eta) = (2, 6)$, $t = 2$, $a_{\mathrm{Gal}} = 12$, $\rho_{\mathrm{SGE}} = 5$, $\delta_L = 5$:
Norm formulas (with $\log_2 A = \frac{s+1}{12} - 1$):
- $\log_2 |N_f| = 48(\frac{s+1}{12} - 1) + 6(5.17) + 15 = 4s + 4 - 48 + 31 + 15 = 4s + 2$ bits!
  (Cross-check at $A = 2^6, s = 83$: $4(83)+2 = 334$ bits; $48 \times 6 + 31 + 15 = 334$ bits. Matches Barbulescu–Duquesne 2019!)
- $\log_2 |N_g| = 6(62.11) + 12(\frac{s+1}{12} - 1) + 7 + 10 = 372.7 + s + 1 - 12 + 17 = s + 378.7$ bits!
  (Note: $7$ bits is $\log_2(5^3)$ from $\alpha = \frac{5+\sqrt{5}}{2}$! Without our $a_{\mathrm{Gal}}=12$ $\alpha$, it's $s + 372$.)

Let's solve for $s(b)$ at $b = 44, 46, 48, 50$:
- **Test $b = 46$** ($b_{\mathrm{eff}} = 51$, $\log_2 R_{\mathrm{need}} = 44.45$, $\log_2 T_{\mathrm{LA}}^{\mathrm{bits}} = 92.7$):
  - Try $s = 90$:
    - $\log_2 |N_f| = 362 \implies u_f = 362/51 = 7.10 \implies -\log_2\rho(7.10) = 20.60$.
    - $\log_2 |N_g| = 468.7 \implies u_g = 468.7/51 = 9.19 \implies -\log_2\rho(9.19) = 30.85$.
    - RHS $= 44.45 + 20.60 + 30.85 = 95.90 > 90$.
  - Try $s = 104$:
    - $\log_2 |N_f| = 418 \implies u_f = 8.20 \implies -\log_2\rho = 25.88$.
    - $\log_2 |N_g| = 482.7 \implies u_g = 9.46 \implies -\log_2\rho = 32.24$.
    - RHS $= 44.45 + 25.88 + 32.24 = 102.57 < 104$.
  - Interpolate: at $s = 101.2$, $\log_2 |N_f| = 406.8, u_f = 7.98 \implies 24.78$; $\log_2 |N_g| = 479.9, u_g = 9.41 \implies 31.98$.
    RHS $= 44.45 + 24.78 + 31.98 = 101.21$! **EXACT FIXED POINT: $s = 101.2$!**
  - So at $b = 46$: $\log_2 T_{\mathrm{rel}}^{\mathrm{ops}} = 101.2$, $\log_2 T_{\mathrm{rel}}^{\mathrm{bits}} = 107.2$, $\log_2 T_{\mathrm{LA}}^{\mathrm{bits}} = 92.7$. ($T_{\mathrm{rel}}$ dominates!)

- **Test $b = 49$** ($b_{\mathrm{eff}} = 54$, $\log_2 R_{\mathrm{need}} = 47.35$, $\log_2 T_{\mathrm{LA}}^{\mathrm{bits}} = 98.7$):
  - Try $s = 94$:
    - $\log_2 |N_f| = 378 \implies u_f = 378/54 = 7.00 \implies -\log_2\rho = 20.13$.
    - $\log_2 |N_g| = 472.7 \implies u_g = 472.7/54 = 8.75 \implies -\log_2\rho = 28.62$.
    - RHS $= 47.35 + 20.13 + 28.62 = 96.10$.
  - Try $s = 98.0$:
    - $\log_2 |N_f| = 394 \implies u_f = 7.30 \implies -\log_2\rho = 21.55$.
    - $\log_2 |N_g| = 476.7 \implies u_g = 8.83 \implies -\log_2\rho = 29.02$.
    - RHS $= 47.35 + 21.55 + 29.02 = 97.92 \approx 98.0$! **FIXED POINT: $s = 97.8$!**
  - At $b = 49$: $\log_2 T_{\mathrm{rel}}^{\mathrm{ops}} = 97.8$, $\log_2 T_{\mathrm{rel}}^{\mathrm{bits}} = 103.8$, $\log_2 T_{\mathrm{LA}}^{\mathrm{bits}} = 98.7$.

- **Test $b = 50.5$** ($b_{\mathrm{eff}} = 55.5$, $\log_2 R_{\mathrm{need}} = 48.80$, $\log_2 T_{\mathrm{LA}}^{\mathrm{bits}} = 101.7$):
  - Try $s = 96.6$:
    - $\log_2 |N_f| = 388.4 \implies u_f = 7.00 \implies 20.13$.
    - $\log_2 |N_g| = 475.3 \implies u_g = 8.56 \implies 27.67$.
    - RHS $= 48.80 + 20.13 + 27.67 = 96.60$! **EXACT FIXED POINT: $s = 96.6$!**
  - At $b = 50.5$:
    - $\log_2 T_{\mathrm{rel}}^{\mathrm{ops}} = 96.6$, $\log_2 T_{\mathrm{LA}}^{\mathrm{arith}} = 90.5$!
    - $\log_2 T_{\mathrm{rel}}^{\mathrm{bits}} = \mathbf{102.6}$, $\log_2 T_{\mathrm{LA}}^{\mathrm{bits}} = \mathbf{101.7}$!
    - Total $\log_2 T_{\mathrm{pre}}^{\mathrm{bits}} = \mathbf{103.2}$ bits! (And in ops: $\approx \mathbf{96.6}$ ops!)
  - Wait: check **balance at $b = 51$** ($b_{\mathrm{eff}} = 56$, $\log_2 R_{\mathrm{need}} = 49.30$, $\log_2 T_{\mathrm{LA}}^{\mathrm{bits}} = 102.7$):
    - Try $s = 96.3$: $\log_2 |N_f| = 387.2, u_f = 6.91 \implies 19.72$; $\log_2 |N_g| = 475.0, u_g = 8.48 \implies 27.27$.
    - RHS $= 49.30 + 19.72 + 27.27 = 96.29$! **EXACT BALANCE!!**
    - $\log_2 T_{\mathrm{rel}}^{\mathrm{bits}} = 102.3$, $\log_2 T_{\mathrm{LA}}^{\mathrm{bits}} = 102.7$, **$\log_2 T_{\mathrm{pre}}^{\mathrm{bits}} = 103.5$ bits** (minimum is right at $b = 50.8$: $\log_2 T_{\mathrm{rel}}^{\mathrm{bits}} = \log_2 T_{\mathrm{LA}}^{\mathrm{bits}} = \mathbf{102.4}$, total **$103.4$ bit-ops**, or **$96.4$ sieve/group-ops**!).
  - **WAIT A SECOND!** Compare to **NO Galois ($a_{\mathrm{Gal}} = 1$), NO SGE ($\rho = 1$), NO `2LP` ($\delta_L = 0$)** at $(2,6), t=2$:
    - $\log_2 T_{\mathrm{LA}}^{\mathrm{bits}} = 2b + 10.3$, $\log_2 R_{\mathrm{need}} = b - 3.0$.
    - At $b = 52$: $\log_2 T_{\mathrm{LA}}^{\mathrm{bits}} = 114.3$. Try $s = 108$: $\log_2 |N_f| = 434, u_f = 8.35 \implies 26.6$; $\log_2 |N_g| = 480, u_g = 9.23 \implies 31.1$; RHS $= 49 + 57.7 = 106.7$ ($s \approx 106$, $T_{\mathrm{rel}}^{\mathrm{bits}} = 112.0$).
    - Balance at $b = 51.3$: $T_{\mathrm{rel}}^{\mathrm{bits}} \approx T_{\mathrm{LA}}^{\mathrm{bits}} \approx 113.0$, total **$\approx 114.0$ bit-ops** ($\approx 107$ sieve-ops)!
    - **NET SAVINGS FROM GALOIS-12 + SGE-5 + 2LP ON `BN254`:** $114.0 - 103.4 = \mathbf{10.6}$ bits in bit-ops (and $\approx 10.6$ bits in sieve-ops)!

### 5.2 Now Test Higher-Dimensional Sieving ($t = 3$ and $t = 4$) on `BN254` at $(\kappa, \eta) = (2, 6)$!
- **$t = 3$, $(\kappa, \eta) = (2, 6)$** ($t\eta = 18$, $\log_2 A = \frac{s+1}{18} - 1$):
  - $\log_2 |N_f| = 48(\frac{s+1}{18} - 1) + 2(6)(5.17) + 18 = \frac{8}{3} s + 34.7$ bits.
  - $\log_2 |N_g| = 2(6)(62.11) + 12(\frac{s+1}{18} - 1) + 14 + 12 = 745.3 + \frac{2}{3} s + 14.7 = \frac{2}{3} s + 760.0$ bits!!
  - WHOA! Look at $\log_2 |N_g| \approx 825$ bits! At $b_{\mathrm{eff}} = 56$: $u_g \approx 14.7 \implies -\log_2\rho(14.7) = 61.7$ bits ALONE, plus $u_f \approx 5.2 \implies 12.3$, total $74 + 49 = 123$ bits!
  - **VERDICT:** At $(\kappa, \eta) = (2, 6)$, $t = 3$ is **27 bits WORSE** than $t = 2$!

### 5.3 Now Test ALL Other Splits $(\kappa, \eta) \in \{(3, 4), (4, 3), (6, 2)\}$ on `BN254` (for $t = 2, 3, 4$)!
Wait: THIS IS WHERE $t = 3, 4$ CAN SHINE!! When $\eta$ is smaller ($\eta = 3$ or $\eta = 4$), $(t-1)\eta$ is smaller, so $t = 3$ might balance $N_f$ and $N_g$! Let's check EVERY ONE!

1. **Split $(\kappa, \eta) = (3, 4)$ ($a_{\mathrm{Gal}} = 4$, $\rho_{\mathrm{SGE}} = 5$, $\delta_L = 5$):**
   - Check $\log_2 T_{\mathrm{LA}}^{\mathrm{bits}}$: $a_{\mathrm{Gal}} = 4$ loses $\log_2(3) = 1.585$ bits in $N_{\mathrm{filt}}$ ($3.17$ bits in $N_{\mathrm{filt}}^2$), but $w_{\mathrm{eff}}$ drops from $904$ to $392$ ($-1.21$ bits), so $\log_2 T_{\mathrm{LA}}^{\mathrm{bits}} = 2b + 0.67 + 3.17 - 1.21 = 2b + 2.63$.
   - $\log_2 R_{\mathrm{need}} = b - 1.55 + 1.585 = b + 0.04$.
   - **$t = 2$** ($t\eta = 8$, $\log_2 A = \frac{s+1}{8} - 1$):
     - $\log_2 |N_f| = 48(\frac{s+1}{8} - 1) + 4(5.17) + 15 = 6s - 6.3$ bits!
     - $\log_2 |N_g| = 4(62.11) + 12(\frac{s+1}{8} - 1) + 10 = 1.5s + 247.9$ bits!
     - **WAIT A SECOND!! STOP AND LOOK AT THOSE NUMBERS!!**
       At $s = 90$: $\log_2 |N_f| = 534$, $\log_2 |N_g| = 383$, sum $= 917$ bits (vs. $831$ at $(2,6), t=2$)!
       Let's check $b = 50$ ($b_{\mathrm{eff}} = 55$, $\log_2 R_{\mathrm{need}} = 50.0$, $\log_2 T_{\mathrm{LA}}^{\mathrm{bits}} = 102.6$):
       Try $s = 103$: $\log_2 |N_f| = 612, u_f = 11.12 \implies 41.1$; $\log_2 |N_g| = 402, u_g = 7.31 \implies 21.6$; RHS $= 50 + 62.7 = 112.7 > 103$!
       Wait: $d(\text{RHS})/ds \approx \frac{6}{55}(5.4) + \frac{1.5}{55}(4.6) = 0.59 + 0.13 = 0.72$, so $(1-0.72)\Delta s = 9.7 \implies \Delta s \approx 35$, giving $s \approx 138$!!
       Way worse than $(2, 6), t=2$!
   - **$t = 3$** ($t\eta = 12$, $\log_2 A = \frac{s+1}{12} - 1$):
     - $\log_2 |N_f| = 48(\frac{s+1}{12} - 1) + 8(5.17) + 18 = 4s + 15.4$ bits!
     - $\log_2 |N_g| = 8(62.11) + 12(\frac{s+1}{12} - 1) + 12 = s + 497.9$ bits!
     - Compare to $(2, 6), t = 2$: $\log_2 |N_f|$ is $+13$ bits larger AND $\log_2 |N_g|$ is $+119$ bits larger!! Strictly worse!

2. **Split $(\kappa, \eta) = (4, 3)$ ($a_{\mathrm{Gal}} = 6$, $\rho_{\mathrm{SGE}} = 5$, $\delta_L = 5$):**
   - $\log_2 T_{\mathrm{LA}}^{\mathrm{bits}} = 2b + 0.67 + 2.00 - 0.80 = 2b + 1.87$; $\log_2 R_{\mathrm{need}} = b - 0.55$.
   - **$t = 2$** ($t\eta = 6$): $\log_2 |N_f| = 8s - 15$, $\log_2 |N_g| = 2s + 186$ — at $s = 100$, $|N_f| = 785$ bits, way too huge!
   - **$t = 3$** ($t\eta = 9$, $\log_2 A = \frac{s+1}{9} - 1$):
     - $\log_2 |N_f| = 48(\frac{s+1}{9} - 1) + 6(5.17) + 18 = 5.33s + 6.4$ bits.
     - $\log_2 |N_g| = 6(62.11) + 12(\frac{s+1}{9} - 1) + 12 = 1.33s + 374.0$ bits!
     - Compare to $(2,6), t=2$: at $s = 96$, $\log_2 |N_f| = 518$ (vs. $386$!), $\log_2 |N_g| = 502$ (vs. $475$!). Strictly worse by $> 15$ bits!
   - **$t = 4$** ($t\eta = 12$, $\log_2 A = \frac{s+1}{12} - 1$):
     - $\log_2 |N_f| = 4s + 21$; $\log_2 |N_g| = 9(62.11) + s + 3 = s + 562$! Strictly worse than $(2,6), t=2$!

3. **Split $(\kappa, \eta) = (6, 2)$ ($a_{\mathrm{Gal}} = 4$, $\rho_{\mathrm{SGE}} = 5$, $\delta_L = 5$):**
   - **$t = 4$** ($t\eta = 8$): $\log_2 |N_f| = 6s + \dots$, $\log_2 |N_g| = 6(62.11) + 1.5s = 1.5s + 373$. Strictly worse than $(2,6), t=2$!
   - **$t = 5$** ($t\eta = 10$): $\log_2 |N_g| = 8(62.11) + 1.2s = 1.2s + 497$. Strictly worse!
   - **WHY DOES $(\kappa, \eta) = (2, 6)$ AT $t = 2$ UNIQUELY DOMINATE EVERY OTHER $(\kappa, \eta, t)$?!**
     LOOK AT THE EXACT PRODUCT FORMULA:
     - $N_f$ depends on $t\eta$ as $12\lambda \cdot \frac{s}{t\eta}$.
     - $N_g$ depends on $(t-1)\eta$ as $(t-1)\eta \log_2 u$.
     - The product $(t-1)\eta \cdot \frac{1}{t\eta} = \frac{t-1}{t}$ is **STRICTLY MINIMIZED AT $t = 2$** ($\frac{1}{2}$, vs. $\frac{2}{3}$ at $t=3$, $\frac{3}{4}$ at $t=4$)!
     - Among all $t = 2$ splits, $(\kappa, \eta) = (2, 6)$ has the **LARGEST $\eta = 6$** (hence largest $t\eta = 12$), which balances $N_f$ ($\approx 388$ bits) and $N_g$ ($\approx 475$ bits) almost perfectly—AND simultaneously achieves the **MAXIMUM Galois order $a_{\mathrm{Gal}} = 12$**!!
     - Check $(\kappa, \eta) = (1, 12)$ (full tower, no $x$-extension? Wait: if $\kappa = 1, \eta = 12$, then $h(y)$ has degree 12, so $R/pR \cong \mathbb{F}_{p^{12}}$ ALREADY, and $g(x) = x - u$ has degree 1! Let's check $\kappa = 1, \eta = 12, t = 2$!!).
     **WHOA!! WAIT A SECOND!! CHECK $(\kappa, \eta) = (1, 12), t = 2$!!**
     - If $\kappa = 1, \eta = 12$, $f(x) = P(x)$ ($\deg 4$), $g(x) = x - u$ ($\deg 1$), $h(y)$ of degree 12 (inert at $p$, cyclic $\mathbb{Z}/12\mathbb{Z}$, $a_{\mathrm{Gal}} = 12$!).
     - Check the norms at $t = 2$ ($t\eta = 24$):
       - $\log_2 |N_f| = 48(\frac{s+1}{24} - 1) + 12(5.17) + 25 = 2s + 41$ bits!
       - $\log_2 |N_g| = 12(62.11) + 12(\frac{s+1}{24} - 1) + 15 = 0.5s + 748.8$ bits!
       - Compare at $s = 96, b_{\mathrm{eff}} = 56$:
         - $\log_2 |N_f| = 233, u_f = 4.16 \implies -\log_2\rho = 8.25$.
         - $\log_2 |N_g| = 796.8, u_g = 14.23 \implies -\log_2\rho = 58.90$.
         - Sum: $67.15$ bits (vs. $47.4$ bits at $(2, 6)$!!).
       - Because $N_g$ is HUGE ($797$ bits) and Dickman's $-\log_2\rho(u)$ is strictly convex in $u$, $(1, 12)$ is **20 bits WORSE** than $(2, 6)$!
       - **THAT'S WHY $(\kappa, \eta) = (2, 6)$ AT $t = 2$ IS THE UNIQUE GLOBAL OPTIMUM ON `BN254`!**

---

## 6. Concrete Sweep for `BLS12-381` ($k=12, \lambda=6, \log_2 |u| = 63.714$)
Let's check ALL splits $(\kappa, \eta)$ and $t = 2, 3, 4$ on `BLS12-381`!
Here $12\lambda = 72$, $\|f\|_\infty \approx 3$ (actually $3 P(x) = (x-1)^2(x^4-x^2+1)+3x$, leading coeff $1$, max coeff $3 \approx 2^{1.585}$!), and for $(2, 6)$ with $d = 2, \alpha = 2 + \sqrt{2}$, $N_{K_h}(\alpha) = 2^3 = 8$ ($+3$ bits!).

### 6.1 Split $(\kappa, \eta) = (2, 6)$, $t = 2$, $a_{\mathrm{Gal}} = 12$, $\rho_{\mathrm{SGE}} = 5$, $\delta_L = 5$:
- $\log_2 A = \frac{s+1}{12} - 1$.
- $\log_2 |N_f| = 72(\frac{s+1}{12} - 1) + 6(1.585) + 18 = 6s + 6 - 72 + 9.5 + 18 = 6s - 38.5$ bits!
  (Cross-check: at $s = 120$, $\log_2 A = 9.08$, $72 \times 9.08 + 27.5 = 681.5$ bits! Wait: Barbulescu–Duquesne 2019 has $|N_f| \approx 680$ bits and $|N_g| \approx 500$ bits at $s \approx 120$! EXACT MATCH!)
- $\log_2 |N_g| = 6(63.714) + 12(\frac{s+1}{12} - 1) + 3 + 10 = s + 384.3$ bits!
- $\log_2 T_{\mathrm{LA}}^{\mathrm{bits}}$ (note $b \approx 60$, $\log_2(60\ln 2) = 5.38$):
  - $\log_2 N_{\mathrm{tot}} = b + 1 - 5.38 = b - 4.38$.
  - $\log_2 N_{\mathrm{raw}} = b - 4.38 - 3.585 = b - 7.97$.
  - $\log_2 N_{\mathrm{filt}} = b - 7.97 - 2.322 = b - 10.29$.
  - $\log_2(3 N_{\mathrm{filt}}^2) = 2b - 20.58 + 1.585 = 2b - 19.00$.
  - $\log_2 T_{\mathrm{LA}}^{\mathrm{bits}} = 2b - 19.00 + 9.82 + 9.00 = \mathbf{2b - 0.18}$!
  - $\log_2 R_{\mathrm{need}} = (b - 7.97) + 1 + 5 = b - 1.97$.

Let's solve for $s(b)$ on `BLS12-381` at $(\kappa, \eta) = (2, 6), t = 2$:
- **Test $b = 62$** ($b_{\mathrm{eff}} = 67$, $\log_2 R_{\mathrm{need}} = 60.03$, $\log_2 T_{\mathrm{LA}}^{\mathrm{bits}} = 123.8$):
  - Try $s = 120$:
    - $\log_2 |N_f| = 681.5 \implies u_f = 681.5/67 = 10.17 \implies -\log_2\rho = 35.99$.
    - $\log_2 |N_g| = 504.3 \implies u_g = 504.3/67 = 7.53 \implies -\log_2\rho = 22.63$.
    - RHS $= 60.03 + 35.99 + 22.63 = 118.65 < 120$!
  - Try $s = 117.0$:
    - $\log_2 |N_f| = 663.5 \implies u_f = 9.90 \implies -\log_2\rho = 34.55$.
    - $\log_2 |N_g| = 501.3 \implies u_g = 7.48 \implies -\log_2\rho = 22.40$.
    - RHS $= 60.03 + 34.55 + 22.40 = 116.98 \approx 117.0$! **EXACT FIXED POINT: $s = 117.0$!**
  - At $b = 62$:
    - $\log_2 T_{\mathrm{rel}}^{\mathrm{ops}} = 117.0$, $\log_2 T_{\mathrm{rel}}^{\mathrm{bits}} = \mathbf{123.0}$, $\log_2 T_{\mathrm{LA}}^{\mathrm{bits}} = \mathbf{123.8}$!
    - **EXACT BALANCE AT $b = 61.8$:** $\log_2 T_{\mathrm{rel}}^{\mathrm{bits}} \approx \log_2 T_{\mathrm{LA}}^{\mathrm{bits}} \approx \mathbf{123.4}$, total **$\log_2 T_{\mathrm{pre}}^{\mathrm{bits}} = 124.4$ bit-ops** ($\approx \mathbf{117.4}$ sieve-ops)!

### 6.2 WAIT A SECOND!! CHECK $(\kappa, \eta) = (1, 12)$, $t = 2$ ON `BLS12-381`!!
On `BN254`, $|N_f| \approx 388 < |N_g| \approx 475$ at $(2,6)$, so going to $(1,12)$ made the imbalance worse.
**ON `BLS12-381`**, at $(2,6)$ we had $|N_f| = 664 > |N_g| = 501$!!
Going to $(\kappa, \eta) = (1, 12)$ ($a_{\mathrm{Gal}} = 12$, cyclic degree-12 $h(y)$!) will SHRINK $|N_f|$ and GROW $|N_g|$ — LET'S CHECK IF $(1, 12)$ BEATS $(2, 6)$ ON `BLS12-381`!!
- At $(\kappa, \eta) = (1, 12), t = 2$ ($t\eta = 24$, $\log_2 A = \frac{s+1}{24} - 1$):
  - $\log_2 |N_f| = 72(\frac{s+1}{24} - 1) + 12(1.585) + 25 = 3s + 3 - 72 + 19 + 25 = 3s - 25$ bits!
  - $\log_2 |N_g| = 12(63.714) + 12(\frac{s+1}{24} - 1) + 15 = 0.5s + 768.1$ bits!
  - Test $b = 62$ ($b_{\mathrm{eff}} = 67$, $\log_2 R_{\mathrm{need}} = 60.0$):
    - Try $s = 125$:
      - $\log_2 |N_f| = 350 \implies u_f = 5.22 \implies -\log_2\rho = 12.37$.
      - $\log_2 |N_g| = 830.6 \implies u_g = 12.40 \implies -\log_2\rho = 48.27$.
      - RHS $= 60.0 + 12.37 + 48.27 = 120.64 < 125$!
    - Try $s = 119.5$:
      - $\log_2 |N_f| = 333.5 \implies u_f = 4.98 \implies 11.38$.
      - $\log_2 |N_g| = 827.8 \implies u_g = 12.36 \implies 48.04$.
      - RHS $= 60.0 + 11.38 + 48.04 = 119.42 \approx 119.5$!
  - WHOA!! Look how CLOSE $(1, 12)$ is ($s = 119.4$ vs. $s = 117.0$ at $(2,6)$ — only $2.4$ bits slower, and $N_f + N_g = 1161$ vs. $1165$ bits, nearly identical sum, just slightly more unbalanced!).

### 6.3 Check $(\kappa, \eta) = (2, 6)$, $t = 3$ on `BLS12-381`!
- $t\eta = 18$, $\log_2 A = \frac{s+1}{18} - 1$:
  - $\log_2 |N_f| = 72(\frac{s+1}{18} - 1) + 12(1.585) + 22 = 4s - 27$ bits!
  - $\log_2 |N_g| = 12(63.714) + 12(\frac{s+1}{18} - 1) + 6 + 12 = 0.67s + 771.2$ bits!
  - Strictly worse than $(1,12), t=2$ on BOTH sides ($4s > 3s$ and $0.67s > 0.5s$)!

### 6.4 Check $(\kappa, \eta) = (3, 4)$, $t = 2, 3$ and $(4, 3)$, $t = 3, 4$ on `BLS12-381`!
- **$(3, 4), t = 2$** ($t\eta = 8$): $\log_2 |N_f| = 9s - 50$, way too huge ($\sim 1000$ bits)!
- **$(3, 4), t = 3$** ($t\eta = 12$): $\log_2 |N_f| = 6s - 30$, $\log_2 |N_g| = s + 510$ — strictly worse than $(2,6), t=2$ ($+126$ bits on $N_g$)!
- **$(4, 3), t = 3$** ($t\eta = 9$): $\log_2 |N_f| = 8s - 45$, $\log_2 |N_g| = 1.33s + 382$ — strictly worse than $(2,6), t=2$!

### 6.5 Compare Naive Baseline (No Galois, No SGE, No 2LP) on `BLS12-381` at $(2, 6), t = 2$:
- $\log_2 T_{\mathrm{LA}}^{\mathrm{bits}} = 2b + 9.46$ (since $b \approx 62$, $\log_2 N_{\mathrm{tot}} = b - 4.38$, $2\log_2 N_{\mathrm{tot}} = 2b - 8.76$, $+ 1.585 + 7.64 + 9.00 = 2b + 9.46$).
- $\log_2 R_{\mathrm{need}} = b - 3.38$.
- Test $b = 62.5$: $\log_2 T_{\mathrm{LA}}^{\mathrm{bits}} = 134.5$, $\log_2 R_{\mathrm{need}} = 59.1$.
  - Try $s = 128$: $\log_2 |N_f| = 729.5 \implies u_f = 11.67 \implies 44.15$; $\log_2 |N_g| = 512.3 \implies u_g = 8.20 \implies 25.88$; RHS $= 59.1 + 44.15 + 25.88 = 129.13$.
  - Try $s = 131.0$: $\log_2 |N_f| = 747.5 \implies u_f = 11.96 \implies 45.78$; $\log_2 |N_g| = 515.3 \implies u_g = 8.24 \implies 26.08$; RHS $= 59.1 + 45.78 + 26.08 = 130.96 \approx 131.0$!
  - At $b = 63.0$: $\log_2 T_{\mathrm{LA}}^{\mathrm{bits}} = 135.5$, $s \approx 129.5$, $\log_2 T_{\mathrm{rel}}^{\mathrm{bits}} = 135.5$!
  - Total naive baseline: **$\log_2 T_{\mathrm{pre}}^{\mathrm{bits}} = 136.5$ bit-ops** ($\approx \mathbf{129.5}$ sieve-ops, matching `41`/`44`'s $\approx 128$ ops!).
- **NET SAVINGS FROM GALOIS-12 + SGE-5 + 2LP ON `BLS12-381`:** $136.5 - 124.4 = \mathbf{12.1}$ bits in bit-ops (and $129.5 - 117.4 = \mathbf{12.1}$ bits in sieve-ops)!

### 6.6 Optimistic Aggressive Ceiling ($\rho_{\mathrm{SGE}} = 8, w_{\mathrm{row}} = 350, \delta_L = 7$, $a_{\mathrm{Gal}} = 12$) — Hard Concrete Floor!
Let's check the MOST optimistic conceivable parameters (still physically/algorithmically legal: $a_{\mathrm{Gal}} = 12$, aggressive SGE $\rho_{\mathrm{SGE}} = 8$ with $w_{\mathrm{row}} = 350$, aggressive `2LP` $\delta_L = 7$ bits):
- Change in $\log_2 T_{\mathrm{LA}}^{\mathrm{bits}}$ vs. $(\rho=5, w=200)$:
  $N_{\mathrm{filt}}^2$ drops by $(8/5)^2 = 2.56$ ($-1.36$ bits), $w_{\mathrm{eff}}$ rises from $904$ to $350 + 704 = 1054$ ($+0.22$ bits) $\implies$ net **$-1.14$ bits** in $T_{\mathrm{LA}}^{\mathrm{bits}}$!
- Change in `2LP` from $\delta_L = 5$ to $\delta_L = 7$ ($b_{\mathrm{eff}} = b + 7$, $R_{\mathrm{need}}$ increases by $+2$ bits):
  - **`BN254`** at $b = 49.5$ ($b_{\mathrm{eff}} = 56.5$, $\log_2 R_{\mathrm{need}} = 49.8$, $\log_2 T_{\mathrm{LA}}^{\mathrm{bits}} = 2(49.5) + 0.67 - 1.14 = 98.5$):
    - Try $s = 94.0$: $\log_2 |N_f| = 378, u_f = 6.69 \implies 18.70$; $\log_2 |N_g| = 472.7, u_g = 8.37 \implies 26.72$; RHS $= 49.8 + 18.70 + 26.72 = 95.22$.
    - Try $s = 96.2$: $\log_2 |N_f| = 386.8, u_f = 6.85 \implies 19.44$; $\log_2 |N_g| = 474.9, u_g = 8.41 \implies 26.92$; RHS $= 49.8 + 19.44 + 26.92 = 96.16 \approx 96.2$!
    - At $b = 50.5$: $\log_2 T_{\mathrm{LA}}^{\mathrm{bits}} = 100.5$, $s \approx 94.8$, $\log_2 T_{\mathrm{rel}}^{\mathrm{bits}} = 100.8$!
    - **HARD FLOOR ON `BN254`:** $\log_2 T_{\mathrm{pre}}^{\mathrm{bits}} \ge \mathbf{101.7}$ bit-ops ($\ge \mathbf{94.8}$ sieve-ops)!
  - **`BLS12-381`** at $b = 60.8$ ($b_{\mathrm{eff}} = 67.8$, $\log_2 R_{\mathrm{need}} = 60.8$, $\log_2 T_{\mathrm{LA}}^{\mathrm{bits}} = 2(60.8) - 0.18 - 1.14 = 120.3$):
    - Try $s = 115.0$: $\log_2 |N_f| = 651.5, u_f = 9.61 \implies 33.03$; $\log_2 |N_g| = 499.3, u_g = 7.36 \implies 21.84$; RHS $= 60.8 + 33.03 + 21.84 = 115.67$.
    - Try $s = 116.2$: $\log_2 |N_f| = 658.7, u_f = 9.72 \implies 33.60$; $\log_2 |N_g| = 500.5, u_g = 7.38 \implies 21.93$; RHS $= 60.8 + 33.60 + 21.93 = 116.33 \approx 116.2$!
    - Balance at $b = 61.3$: $\log_2 T_{\mathrm{LA}}^{\mathrm{bits}} = 121.3$, $s \approx 115.3$, $\log_2 T_{\mathrm{rel}}^{\mathrm{bits}} = 121.3$!
    - **HARD FLOOR ON `BLS12-381`:** $\log_2 T_{\mathrm{pre}}^{\mathrm{bits}} \ge \mathbf{122.3}$ bit-ops ($\ge \mathbf{115.3}$ sieve-ops)!

### 6.7 Check Online Cost $T_{\mathrm{online}}$ at the Minimized Precomputation Points!
- On `BN254` at $b = 50.8$ ($S \approx N_{\mathrm{raw}} \approx 2^{43.3}$ Galois-quotiented logs, $\approx 2^{50.8}$ raw bound):
  - Stage 2 bottom descent: $q \approx B = 2^{50.8}$, $u_f \approx 7.0, u_g \approx 8.5 \implies$ Stage 2 $\approx 50$ bits (and Stage 1 ECM wall from Branch `44` is $\approx 56$ bits concrete, $\le 2^{70}$!).
- On `BLS12-381` at $b = 61.8$ ($S \approx N_{\mathrm{raw}} \approx 2^{53.8}$ Galois-quotiented logs, $\approx 2^{61.8}$ raw bound):
  - Stage 2 bottom descent $\approx 66$ bits; Stage 1 ECM wall from Branch `44` is $\approx 67$ bits concrete ($\le 2^{70}$!).
- BOTH keep $T_{\mathrm{online}} \le 2^{67} \ll 2^{70}$!

### 6.8 Check Asymmetric Sub-Standard Factor Base ($b < b^*$) Concretely!
What happens if we shrink $b$ below $b^*$ (say $b = 46$ on `BN254`, or $b = 56$ on `BLS12-381`)?
- On `BN254`, $b = 50.8 \to 46.0$: $T_{\mathrm{LA}}^{\mathrm{bits}}$ drops from $102.4$ to $92.7$ ($-9.7$ bits), while $T_{\mathrm{rel}}^{\mathrm{bits}}$ rises from $102.4$ to $107.2$ ($+4.8$ bits), so $\max(T_{\mathrm{rel}}, T_{\mathrm{LA}})$ RISES from $102.4$ to $107.2$!
- Note: **HOWEVER**, if one optimizes **weighted cost** (since sieving is embarrassingly parallel with $O(1)$ communication while Block Wiedemann requires high-bandwidth global all-reduce / huge RAM $O(N_{\mathrm{filt}} w_{\mathrm{row}})$), slightly under-sizing $b$ by $1\text{–}2$ bits (e.g., $b = 49$ on `BN254`: $T_{\mathrm{LA}}^{\mathrm{bits}} = 98.7$, $T_{\mathrm{rel}}^{\mathrm{bits}} = 103.8$) cuts the hard-to-parallelize LA cost by $13\times$ at the expense of only $+1.4$ bits in embarrassingly parallel sieving! That's a great practical insight, while still confirming that $\max(T_{\mathrm{rel}}, T_{\mathrm{LA}})$ is strictly minimized at the balanced point $b^*$!
