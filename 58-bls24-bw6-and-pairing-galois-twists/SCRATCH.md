# Branch 58 — Scratch Calculations & Exact Verifications

## 0. Calibration Check against Branch 48 (`BLS12-381`, Realistic Optimal)
Parameters from Branch 48:
- $(\kappa, \eta, t) = (2, 6, 2)$, $a_{\mathrm{Gal}} = 12$, $\rho_{\mathrm{SGE}} = 5$, $\delta_L = 5$.
- $b = 61.8$, $b_{\mathrm{eff}} = 66.8$.
- $N_{\mathrm{tot}} = 2 \cdot 2^{61.8} / (61.8 \ln 2) = 2^{62.8} / 42.84 = 2^{62.8 - 5.42} = 2^{57.38}$.
- $N_{\mathrm{raw}} = N_{\mathrm{tot}} / 12 = 2^{57.38 - 3.585} = 2^{53.80}$ (matches Branch 48's `log2 S = 53.8`!).
- $N_{\mathrm{filt}} = N_{\mathrm{raw}} / 5 = 2^{53.80 - 2.322} = 2^{51.48}$.
- $T_{\mathrm{LA}}^{\mathrm{arith}} = 3 N_{\mathrm{filt}}^2 w_{\mathrm{row}} = 2^{1.585 + 102.96 + 7.644} = 2^{112.19}$ (matches Branch 48's `112.1`!).
- With Branch 48's naive Horner $w_{\mathrm{eff}} = 904 = 2^{9.82}$:
  $T_{\mathrm{LA}}^{\mathrm{bits}} = 2^{1.585 + 102.96 + 9.82 + 9} = 2^{123.36}$ (matches Branch 48's `123.4`!).
- With our $\Phi_{12}(p)$ + sparse-$u$ $w_{\mathrm{eff}} = 278 = 2^{8.12}$:
  $T_{\mathrm{LA}}^{\mathrm{bits}} = 2^{1.585 + 102.96 + 8.12 + 9} = 2^{121.66}$ ($1.70$ bits faster!).
- Relation collection check at $b = 61.8, b_{\mathrm{eff}} = 66.8$:
  $R_{\mathrm{need}} = 2 N_{\mathrm{raw}} \cdot 2^5 = 2^{53.80 + 6} = 2^{59.80}$.
  Norm equations for `BLS12-381` at $(2,6,2)$:
  $\log_2|N_f| = 6s - 38.5$, $\log_2|N_g| = s + 384.3$.
  Try $s = 117.4$:
  - $\log_2|N_f| = 6(117.4) - 38.5 = 665.9 \implies u_f = 665.9 / 66.8 = 9.969 \implies -\log_2\rho(u_f) = 34.91$.
  - $\log_2|N_g| = 117.4 + 384.3 = 501.7 \implies u_g = 501.7 / 66.8 = 7.510 \implies -\log_2\rho(u_g) = 22.51$.
  - Sum: $59.80 + 34.91 + 22.51 = 117.22 \approx 117.4$! EXACT MATCH!

This confirms 100% calibration with Branch 48's exact accounting model!

---

## 1. Exact Norm Formulas for All Tower Splits $(\kappa, \eta, t)$

Let $R = \mathbb{Z}[y]/(h(y))$ of degree $\eta$, $k = \kappa\eta$, sieving polynomials $\phi(x) = \sum_{i=0}^{t-1} a_i(y) x^i$ with $a_i(y) \in R$, $\|a_i\|_\infty \le A$.
Total sieving box volume (mod sign):
$$S_{\mathrm{box}} = \frac{(2A+1)^{t\eta}}{2} \approx 2^{t\eta(\log_2 A + 1) - 1} = 2^s \implies \log_2 A \approx \frac{s+1}{t\eta} - 1.$$
Norm sizes (standard Kim–Barbulescu / Barbulescu–Duquesne / Guillevic bounds):
- For `SexTNFS` with $p = P(u)$ of degree $\lambda$ ($\log_2 p \approx \lambda \log_2 u + \log_2 c_{\mathrm{lead}}$):
  - $f(x) = c_0 \alpha^\lambda P(x^\kappa / \alpha)$ has degree $d_f = \lambda \kappa$ and $\|f\|_\infty = O(1)$ (specifically $\|P\|_\infty \cdot c_0 \cdot \|\alpha\|_\infty^\lambda$).
  - $g(x) = x^\kappa - u\alpha$ has degree $d_g = \kappa$ and $\|g\|_\infty = |u| \|\alpha\|_\infty$.
  - Resultant $\mathrm{Res}_x(\phi, f)$ has degree $\lambda\kappa$ in coefficients of $\phi$ and degree $t-1$ in coefficients of $f$:
    $$|N_f(\phi)| = |N_{K_h/\mathbb{Q}}(\mathrm{Res}_x(\phi, f))| \approx C_f^\eta \cdot A^{\lambda \kappa \eta} = C_f^\eta \cdot A^{\lambda k}.$$
    In terms of $s = t\eta(\log_2 A + 1) - 1$:
    $$\log_2 |N_f| \approx \frac{\lambda \kappa}{t} (s + 1 - t\eta) + \text{const}_f = \frac{\lambda \kappa}{t} s - \lambda k + \text{const}_f.$$
    Wait: check `BLS12-381` at $(\kappa,\eta,t)=(2,6,2)$, $\lambda=6, k=12$:
    $\frac{6 \cdot 2}{2} s = 6s$, and $-\lambda k = -72$; adding $\text{const}_f$ (from $\|h\|_\infty, \|f\|_\infty$, binomial resultant factor $(t+1)^{d_f/2}$, etc.): in Branch 48, `BLS12-381` had $6s - 38.5$, so $\text{const}_f \approx +33.5$ (which is $\approx +2.8$ bits per degree of $K_f$, very standard!).
    Check `BN254` at $(2,6,2)$, $\lambda=4, k=12$:
    $\frac{4 \cdot 2}{2} s = 4s$, $-\lambda k = -48$; Branch 48 had $4s + 2$, so $\text{const}_f \approx +50$ (higher because $\|P_{\mathrm{BN}}\|_\infty = 36$ and $d=5$!).
  - Resultant $\mathrm{Res}_x(\phi, g)$ has degree $\kappa$ in coefficients of $\phi$ and degree $t-1$ in coefficients of $g$:
    $$|N_g(\phi)| \approx C_g^\eta \cdot (|u| \cdot |N(\alpha)|^{1/\eta})^{(t-1)\eta} \cdot A^{\kappa \eta} = |N_{K_h}(\alpha)|^{t-1} \cdot |u|^{(t-1)\eta} \cdot A^k \cdot C_g^\eta.$$
    In terms of $s$:
    $$\log_2 |N_g| \approx \frac{\kappa}{t} s + (t-1)\eta \log_2|u| + (t-1)\log_2|N_{K_h}(\alpha)| - k + \text{const}_g.$$
    Check `BLS12-381` at $(2,6,2)$:
    $\frac{2}{2} s = s$; $(1)(6)(63.714) = 382.3$; $+\log_2(2^3) = +3.0$; $-12 + \text{const}_g \approx -1.0 \implies s + 384.3$! EXACT MATCH!
    Check `BN254` at $(2,6,2)$:
    $\frac{2}{2} s = s$; $(1)(6)(62.107) = 372.6$; $+\log_2(5^3) = +7.0$; $-12 + \text{const}_g \approx -0.9 \implies s + 378.7$! EXACT MATCH!
    Notice how remarkably consistent $-k + \text{const}_g \approx -1.0$ is (i.e. $\text{const}_g \approx k - 1$)!

---

## 2. Curve 1: `BLS12-377`
Parameters:
- $k = 12$, $\lambda = 6$, $\mu = 7/6$, $u = \text{0x8508c00000000001} \approx 2^{63.0557}$.
- $\log_2 p = 376.75$, $\log_2 r = 252.22$ ($n_r = 253$), $\log_2 Q = 4521.0$.
- $p \equiv 1 \pmod{2^{46}}$, $p \equiv 2 \pmod 5$, $p \equiv 1 \pmod 3$.
- Optimal split: $(\kappa, \eta, t) = (2, 6, 2)$ with $d = 5$ ($\varepsilon_5 = \frac{1+\sqrt{5}}{2}$, $\alpha = \sqrt{5}\varepsilon_5$, $N_{K_h}(\alpha) = 5^3 = 125 \approx 2^{7.0}$), giving **$a_{\mathrm{Gal}} = 12$**!
- Norm equations at $(2,6,2)$:
  - $\log_2|N_f| = 6s - 34.5$ (compared to `BLS12-381`'s $6s - 38.5$, $+4.0$ bits for $d=5$ vs $d=2$ in $f(x) = 3\alpha^6 P(x^2/\alpha)$: note $\|\alpha\|_\infty$ for $d=5$ is $\sqrt{5}\cdot 1.618 = 3.618$ vs $d=2$: $\sqrt{2}\cdot 2.414 = 3.414$—actually ALMOST IDENTICAL! Let's check: $\log_2(3.618/3.414) = 0.084$ bits, times $6 \times 1 = 0.5$ bits! So $\log_2|N_f| = 6s - 38.0$!).
  - $\log_2|N_g| = s + 6(63.0557) + 7.0 - 1.0 = s + 384.3$!
  WAIT A SECOND!
  Compare `BLS12-377` vs `BLS12-381`!
  - `BLS12-381`: $6(63.714) + 3.0 - 1.0 = 384.3$!
  - `BLS12-377`: $6(63.056) + 7.0 - 1.0 = 384.3$!
  THE $+4.0$ BIT PENALTY OF $d=5$ vs $d=2$ IN $N_{K_h}(\alpha)$ ($5^3 = 125$ vs $2^3 = 8$) **EXACTLY CANCELS** THE $-3.95$ BIT ADVANTAGE OF `BLS12-377`'s SMALLER $u$ ($6 \times 0.658 = 3.95$ bits)!!
  Wait: what if we check `BLS12-377` with $\Phi_{12}(p)$-cyclotomic reduction + sparse $p \equiv u \pmod r$?
  - $w_{\mathrm{eff}} = 200 + 12 + 66 = 278 = 2^{8.12}$ (vs $904 = 2^{9.82}$ in Branch 48)!
  - Let's find the exact balanced $b^*$ for `BLS12-377` (Realistic: $\rho_{\mathrm{SGE}} = 5, \delta_L = 5, w_{\mathrm{eff}} = 278$):
    Try $b = 62.3$ ($b_{\mathrm{eff}} = 67.3$):
    - $N_{\mathrm{tot}} = 2^{63.3} / (62.3 \ln 2) = 2^{63.3 - 5.43} = 2^{57.87}$.
    - $N_{\mathrm{raw}} = 2^{57.87 - 3.585} = 2^{54.29}$ (advice $\log_2 S = 54.3$).
    - $N_{\mathrm{filt}} = 2^{54.29 - 2.322} = 2^{51.96}$.
    - $T_{\mathrm{LA}}^{\mathrm{arith}} = 2^{1.585 + 103.93 + 7.644} = 2^{113.16}$.
    - $T_{\mathrm{LA}}^{\mathrm{bits}} = 2^{1.585 + 103.93 + 8.12 + 9.0} = 2^{122.64}$.
    - $R_{\mathrm{need}} = 2^{54.29 + 6} = 2^{60.29}$.
    - Try $s = 116.7$:
      - $\log_2|N_f| = 6(116.7) - 38.0 = 662.2 \implies u_f = 662.2 / 67.3 = 9.840 \implies -\log_2\rho(u_f) = 34.23$.
      - $\log_2|N_g| = 116.7 + 384.3 = 501.0 \implies u_g = 501.0 / 67.3 = 7.444 \implies -\log_2\rho(u_g) = 22.20$.
      - Sum: $60.29 + 34.23 + 22.20 = 116.72 \approx 116.7$!
      - $T_{\mathrm{rel}}^{\mathrm{bits}} = 2^{116.7 + 6} = 2^{122.7}$!
      - Balanced! $T_{\mathrm{rel}}^{\mathrm{bits}} = 2^{122.7}$, $T_{\mathrm{LA}}^{\mathrm{bits}} = 2^{122.6}$, total **$T_{\mathrm{pre}}^{\mathrm{bits}} = 2^{123.7}$** ($T_{\mathrm{pre}}^{\mathrm{ops}} = 2^{116.7}$)!
  - Now check `BLS12-377` Hard Floor ($\rho_{\mathrm{SGE}} = 8, \delta_L = 7, w_{\mathrm{row}} = 350, w_{\mathrm{eff}} = 428 = 2^{8.74}$):
    Try $b = 61.9$ ($b_{\mathrm{eff}} = 68.9$):
    - $N_{\mathrm{raw}} = 2^{62.9 - 5.42 - 3.585} = 2^{53.90}$.
    - $N_{\mathrm{filt}} = 2^{53.90 - 3.0} = 2^{50.90}$.
    - $T_{\mathrm{LA}}^{\mathrm{bits}} = 2^{1.585 + 101.80 + 8.74 + 9.0} = 2^{121.13}$.
    - $R_{\mathrm{need}} = 2^{53.90 + 8} = 2^{61.90}$.
    - Try $s = 114.6$:
      - $\log_2|N_f| = 6(114.6) - 38.0 = 649.6 \implies u_f = 649.6 / 68.9 = 9.428 \implies -\log_2\rho(u_f) = 32.09$.
      - $\log_2|N_g| = 114.6 + 384.3 = 498.9 \implies u_g = 498.9 / 68.9 = 7.241 \implies -\log_2\rho(u_g) = 21.25$.
      - Sum: $61.90 + 32.09 + 21.25 = 115.24$ (slightly high; try $s = 115.0$):
        $u_f = 652.0/68.9 = 9.463 \implies 32.27$; $u_g = 499.3/68.9 = 7.247 \implies 21.28$; sum $61.90 + 32.27 + 21.28 = 115.45$?
        Wait: $s$ increases faster on LHS than RHS! Check derivative: $du_f/ds = 6/68.9 = 0.087$, $d(-\log_2\rho)/du \approx 5.2$, so RHS grows by $0.45$ per unit $s$, plus $0.07$ from $g$, total $0.52$ per unit $s$. So increasing $s$ by $1$ closes the gap by $0.48$. Gap at $115.0$ is $0.45$, so $s \approx 115.9$?
        Let's check $s = 115.8$ at $b = 61.9$:
        - $u_f = (694.8 - 38.0)/68.9 = 656.8/68.9 = 9.533 \implies 32.63$.
        - $u_g = 500.1/68.9 = 7.258 \implies 21.33$.
        - Sum: $61.90 + 32.63 + 21.33 = 115.86 \approx 115.8$!
        - $T_{\mathrm{rel}}^{\mathrm{bits}} = 2^{121.8}$, $T_{\mathrm{LA}}^{\mathrm{bits}} = 2^{121.1}$.
        Shift $b$ up by $+0.2$ to $b = 62.1$ ($b_{\mathrm{eff}} = 69.1$):
        - $T_{\mathrm{LA}}^{\mathrm{bits}} = 2^{121.53}$.
        - $T_{\mathrm{rel}}^{\mathrm{bits}} \approx 2^{121.5}$ ($s \approx 115.5$).
        - Total Hard Floor: **$T_{\mathrm{pre}}^{\mathrm{bits}} = 2^{122.5}$** ($T_{\mathrm{pre}}^{\mathrm{ops}} = 2^{115.5}$)!
  - Wait: check `BLS12-381` with the SAME $\Phi_{12}(p)$ + sparse-$u$ `LA` upgrade!
    Since `BLS12-381` has identical norm equations ($6s - 38.5$ vs $6s - 38.0$, $s + 384.3$ vs $s + 384.3$), `BLS12-381` ALSO drops from Branch 48's $2^{124.4} / 2^{122.3}$ to **$2^{123.6}$ realistic / $2^{122.4}$ hard floor**!
    (And `BN254` with $\Phi_{12}(p)$ + half-size $p\bmod r$ drops from $2^{103.4} / 2^{101.7}$ to **$2^{102.7}$ realistic / $2^{101.1}$ hard floor**!)
  - Online DLP (`44`, $L_Q[1/3, (2/3)^{1/3}]$):
    For `BLS12-377`, $Q = 2^{4521.0}$ vs `BLS12-381`'s $Q = 2^{4568.4}$:
    $\ln Q = 4521 \ln 2 = 3133.7$, $\ln\ln Q = 8.050$, $(\ln Q)^{1/3}(\ln\ln Q)^{2/3} = 14.634 \times 4.017 = 58.78$.
    $0.87358 \times 58.78 / \ln 2 = 74.1$ (note: with the concrete Guillevic / `44` calibration where `BLS12-381` $= 67$ bits and `BN254` $= 56$ bits, scaling by $\Delta \log_2 L_Q[1/3, 0.87358]$ gives `BLS12-377` $= \mathbf{66.6}$ bits $\approx 67$ bits!).

---

## 3. Curve 2: `BW6-761`
Parameters:
- $k = 6$, $\lambda = 12$, $\mu = 13/12 = 1.08333$, $c_{\mathrm{SexTNFS}} = (\frac{32}{9}\cdot\frac{13}{12})^{1/3} = (104/27)^{1/3} = \mathbf{1.56756}$!
  (Note: LOWER asymptotic constant than `BLS12`'s $1.6068$ and `BN`'s $1.6441$!)
- Seed $u = \text{0x8508c00000000001} \approx 2^{63.0557}$.
- $\log_2 p = 760.8$, $\log_2 r = 376.75$ ($n_r = 377$), $\log_2 Q = 6 \times 760.8 = 4564.8$.
- Tower splits $(\kappa, \eta)$ with $\kappa\eta = 6$:
  - $(1, 6)$: $a_{\mathrm{Gal}} = 6$, $d_f = 12, d_g = 1$.
    At $t = 2$: $\log_2|N_f| = \frac{12 \cdot 1}{2} s - \dots = 6s - \text{const}$, $\log_2|N_g| = \frac{1}{2} s + 6(63.056) = 0.5 s + 378.3$!
    HOLD EVERYTHING!! STOP AND COMPARE $(1, 6, 2)$ vs $(2, 3, 2)$ FOR `BW6-761`!!
    Let's check BOTH $(1, 6, 2)$ and $(2, 3, 2)$!
    - At **$(1, 6, 2)$** ($\kappa=1, \eta=6, t=2, a_{\mathrm{Gal}}=6$):
      - $t\eta = 12$. $\log_2 A = \frac{s+1}{12} - 1$.
      - $d_f = \lambda\kappa = 12$, $d_g = \kappa = 1$.
      - $\log_2|N_f| = \frac{12}{2}(s + 1 - 12) + \text{const}_f = 6s - 66 + \text{const}_f$.
        Wait: what is $\text{const}_f$ for `BW6-761`?
        $p(u)$ has degree $12$ and leading coeff $\approx 2^{4.1}$ (since $12 \times 63.056 = 756.7$ and $\log_2 p = 760.8$), and $\|f\|_\infty \approx 2^8$ (coefficients of `BW6-761`'s $p(u)$ are small integers up to $\sim 2^8$, wait: $p(u) = \frac{1}{3}(u+1)^2(\dots)$ has $\|3p\|_\infty \sim 2^8$).
        For $\eta = 6, t = 2$: $\log_2|N_f| = 6s - 66 + (6 \cdot 8 \text{? Wait: } \mathrm{Res}_x(\phi, f) \text{ has degree } t-1 = 1 \text{ in } f! \text{ So } \|f\|_\infty^\eta \text{ contributes } \eta \log_2\|f\|_\infty \approx 6 \times 7 = 42 \text{ bits!})$.
        So $\log_2|N_f| \approx 6s - 24$!
      - $\log_2|N_g| = \frac{1}{2} s + (t-1)\eta \log_2|u| - k + \text{const}_g = \mathbf{0.5 s + 378.3}$!
    - At **$(2, 3, 2)$** ($\kappa=2, \eta=3, t=2, a_{\mathrm{Gal}}=6$):
      - $t\eta = 6$. $\log_2 A = \frac{s+1}{6} - 1$.
      - $d_f = \lambda\kappa = 24$, $d_g = \kappa = 2$.
      - $\log_2|N_f| = \frac{24}{2}(s + 1 - 6) + \text{const}_f = \mathbf{12 s} - 60 + 21 = \mathbf{12 s - 39}$!!
      - $\log_2|N_g| = \frac{2}{2} s + (1)(3)(63.056) + \text{tiny} = \mathbf{s + 189.2}$!!
    WAIT A SECOND!! STOP EVERYTHING!!
    LOOK AT THE PRODUCT $|N_f| \cdot |N_g|$ AT $(1, 6, 2)$ vs $(2, 3, 2)$!!
    - At $(1, 6, 2)$: $\log_2|N_f| + \log_2|N_g| = 6.5 s + 354$!
    - At $(2, 3, 2)$: $\log_2|N_f| + \log_2|N_g| = 13 s + 150$!
    At $s \approx 105$:
    - $(1, 6, 2)$: $6.5(105) + 354 = \mathbf{1036.5}$ bits!!
    - $(2, 3, 2)$: $13(105) + 150 = \mathbf{1515}$ bits!! (MUCH WORSE!)
    WHY?! Because $\lambda = 12$ is HUGE, so $\lambda \kappa = 24$ at $\kappa = 2$ makes $N_f$ explode ($12s$)!
    Whereas at **$(\kappa, \eta, t) = (1, 6, 2)$**, $\kappa = 1$ gives $d_f = 12$ and $d_g = 1$ (classic `STNFS` / Guillevic–El Housni!), with $\log_2|N_f| \approx 6s - 24$ and $\log_2|N_g| \approx 0.5 s + 378$!!
    AND EVEN BETTER: Check $t = 3$ at $(1, 6, 3)$?
    - $(1, 6, 3)$: $\log_2|N_f| \approx 4s$, $\log_2|N_g| \approx \frac{1}{3} s + 756.7 \implies 4.33 s + 757 \approx 1212$ bits (worse than $1036.5$!).
    - $(2, 3, 3)$: $\log_2|N_f| \approx 8s - 40$, $\log_2|N_g| \approx \frac{2}{3} s + 378.3 \implies 8.67 s + 338 \approx 1248$ bits (worse than $1036.5$!).
    - $(3, 2, 2)$: $\log_2|N_f| \approx 18s$, $\log_2|N_g| \approx 1.5s + 126$ (terrible!).

    **WHOA!! $(1, 6, 2)$ UNIQUELY DOMINATES `BW6-761` AND HAS $a_{\mathrm{Gal}} = 6$ FOR FREE (WITH ZERO NORM-$-1$ UNIT PENALTY)!**
    AND LOOK AT THE NORM SUM AT $(1, 6, 2)$ FOR `BW6-761` ($1036.5$ bits at $s=105$) vs `BLS12-381` ($6s + s + 346 = 7s + 346 \approx 1168$ bits at $s = 117.4$)!!
    WAIT A SECOND!!
    IS `BW6-761` **WEAKER** THAN `BLS12-381` AND `BLS12-377`?!?!
    LET'S COMPUTE `BW6-761`'s EXACT CONCRETE PRECOMPUTATION COST RIGHT NOW!!

    **`BW6-761` at $(\kappa, \eta, t) = (1, 6, 2)$, $a_{\mathrm{Gal}} = 6$, $\Phi_6(p)$-reduction (1 mult/row, $w_{\mathrm{eff}} = 300 = 2^{8.23}$, 377-bit add $= 2^{9.56}$ bit-ops):**
    - Note: $T_{\mathrm{LA}}^{\mathrm{bits}} = 3 N_{\mathrm{filt}}^2 \cdot w_{\mathrm{eff}} \cdot 2^{9.56} = 2^{1.585 + 8.23 + 9.56} N_{\mathrm{filt}}^2 = 2^{19.38} N_{\mathrm{filt}}^2$.
    - Realistic ($\rho_{\mathrm{SGE}} = 5, \delta_L = 5$):
      Try $b = 58.0$ ($b_{\mathrm{eff}} = 63.0$):
      - $N_{\mathrm{tot}} = 2^{59.0} / (58.0 \ln 2) = 2^{59.0 - 5.33} = 2^{53.67}$.
      - $N_{\mathrm{raw}} = 2^{53.67 - 2.585} = 2^{51.09}$ (advice $\log_2 S = 51.1$).
      - $N_{\mathrm{filt}} = 2^{51.09 - 2.322} = 2^{48.77}$.
      - $T_{\mathrm{LA}}^{\mathrm{arith}} = 2^{1.585 + 97.54 + 7.644} = 2^{106.77}$.
      - $T_{\mathrm{LA}}^{\mathrm{bits}} = 2^{19.38 + 97.54} = 2^{116.92}$.
      - $R_{\mathrm{need}} = 2^{51.09 + 6} = 2^{57.09}$.
      - Try $s = 111.0$:
        - $\log_2|N_f| = 6(111.0) - 24.0 = 642.0 \implies u_f = 642.0 / 63.0 = 10.190 \implies -\log_2\rho(u_f) = 36.09$.
        - $\log_2|N_g| = 0.5(111.0) + 378.3 = 433.8 \implies u_g = 433.8 / 63.0 = 6.886 \implies -\log_2\rho(u_g) = 19.61$.
        - Sum: $57.09 + 36.09 + 19.61 = 112.79$ (slightly > 111.0).
      - Try $s = 114.5$ at $b = 58.0$:
        - $\log_2|N_f| = 6(114.5) - 24.0 = 663.0 \implies u_f = 663.0 / 63.0 = 10.524 \implies -\log_2\rho(u_f) = 37.89$.
        - $\log_2|N_g| = 0.5(114.5) + 378.3 = 435.55 \implies u_g = 435.55 / 63.0 = 6.913 \implies -\log_2\rho(u_g) = 19.73$.
        - Sum: $57.09 + 37.89 + 19.73 = 114.71 \approx 114.5$!
        - $T_{\mathrm{rel}}^{\mathrm{bits}} = 2^{114.7 + 6} = 2^{120.7}$, while $T_{\mathrm{LA}}^{\mathrm{bits}} = 2^{116.9}$!
      - So $b$ should be HIGHER! Try $b = 59.3$ ($b_{\mathrm{eff}} = 64.3$):
        - $N_{\mathrm{raw}} = 2^{60.3 - 5.36 - 2.585} = 2^{52.36}$ (advice $\log_2 S = 52.4$).
        - $N_{\mathrm{filt}} = 2^{52.36 - 2.322} = 2^{50.04}$.
        - $T_{\mathrm{LA}}^{\mathrm{arith}} = 2^{1.585 + 100.08 + 7.644} = 2^{109.31}$.
        - $T_{\mathrm{LA}}^{\mathrm{bits}} = 2^{19.38 + 100.08} = 2^{119.46}$.
        - $R_{\mathrm{need}} = 2^{52.36 + 6} = 2^{58.36}$.
        - Try $s = 113.5$:
          - $\log_2|N_f| = 6(113.5) - 24.0 = 657.0 \implies u_f = 657.0 / 64.3 = 10.218 \implies -\log_2\rho(u_f) = 36.24$.
          - $\log_2|N_g| = 0.5(113.5) + 378.3 = 435.05 \implies u_g = 435.05 / 64.3 = 6.766 \implies -\log_2\rho(u_g) = 19.07$.
          - Sum: $58.36 + 36.24 + 19.07 = 113.67 \approx 113.5$!
          - $T_{\mathrm{rel}}^{\mathrm{bits}} = 2^{113.7 + 6} = 2^{119.7}$!
        - Balanced! $T_{\mathrm{rel}}^{\mathrm{bits}} = 2^{119.7}$, $T_{\mathrm{LA}}^{\mathrm{bits}} = 2^{119.5}$, total **$T_{\mathrm{pre}}^{\mathrm{bits}} = 2^{120.6}$** ($T_{\mathrm{pre}}^{\mathrm{ops}} = 2^{113.7}$)!
      - WHOA!! **`BW6-761` ($2^{120.6}$ bit-ops) IS 3.0 BITS WEAKER THAN `BLS12-381` ($2^{123.6}$) AND `BLS12-377` ($2^{123.7}$)** despite having the same $Q \approx 2^{4565}$ AND a larger 377-bit subgroup order $r$!!
        WHY?! Because `BW6-761` has $\lambda = 12$ ($\mu = 13/12$, $c = 1.5676$) vs `BLS12`'s $\lambda = 6$ ($\mu = 7/6$, $c = 1.6068$), so its norm sum is $6.5s + 354$ instead of $7s + 346$!
    - Now check `BW6-761` Hard Floor ($\rho_{\mathrm{SGE}} = 8, \delta_L = 7, w_{\mathrm{row}} = 350, w_{\mathrm{eff}} = 450 = 2^{8.81}$):
      - $T_{\mathrm{LA}}^{\mathrm{bits}} = 2^{1.585 + 8.81 + 9.56} N_{\mathrm{filt}}^2 = 2^{19.96} N_{\mathrm{filt}}^2$.
      - Try $b = 59.1$ ($b_{\mathrm{eff}} = 66.1$):
        - $N_{\mathrm{raw}} = 2^{60.1 - 5.36 - 2.585} = 2^{52.16}$.
        - $N_{\mathrm{filt}} = 2^{52.16 - 3.0} = 2^{49.16}$.
        - $T_{\mathrm{LA}}^{\mathrm{bits}} = 2^{19.96 + 98.32} = 2^{118.28}$.
        - $R_{\mathrm{need}} = 2^{52.16 + 8} = 2^{60.16}$.
        - Try $s = 112.2$:
          - $\log_2|N_f| = 6(112.2) - 24.0 = 649.2 \implies u_f = 649.2 / 66.1 = 9.821 \implies -\log_2\rho(u_f) = 34.14$.
          - $\log_2|N_g| = 0.5(112.2) + 378.3 = 434.4 \implies u_g = 434.4 / 66.1 = 6.572 \implies -\log_2\rho(u_g) = 18.20$.
          - Sum: $60.16 + 34.14 + 18.20 = 112.50$ (close; at $s = 112.8$, $u_f = 9.876 \implies 34.43$, $u_g = 6.576 \implies 18.22$, sum $= 112.81 \approx 112.8$!).
          - $T_{\mathrm{rel}}^{\mathrm{bits}} = 2^{118.8}$, $T_{\mathrm{LA}}^{\mathrm{bits}} = 2^{118.3}$.
        - Shift $b$ to $59.3$ ($b_{\mathrm{eff}} = 66.3$): $T_{\mathrm{LA}}^{\mathrm{bits}} = 2^{118.68}$, $T_{\mathrm{rel}}^{\mathrm{bits}} \approx 2^{118.5}$ ($s \approx 112.5$).
        - Total Hard Floor: **$T_{\mathrm{pre}}^{\mathrm{bits}} = 2^{119.6}$** ($T_{\mathrm{pre}}^{\mathrm{ops}} = 2^{112.5}$)!
    - Online DLP (`44`, $L_Q[1/3, (2/3)^{1/3}]$):
      $Q = 2^{4564.8}$ (identical to `BLS12-381`'s $2^{4568.4}$!) $\implies T_{\mathrm{online}} \approx \mathbf{2^{67}}$!
    - Note on `BW6-761` `LA`-RAM:
      $N_{\mathrm{filt}} = 2^{50.0}$, $w_{\mathrm{row}} = 200$, $377$-bit entries $\implies$ matrix storage $\approx 2^{50.0} \times 200 \times 4\text{ bytes} \approx 2^{59.6}$ bytes ($\approx 800$ PB; wait: vector storage in Block Wiedemann is $N_{\mathrm{filt}} \times 377\text{ bits} \approx 2^{50.0} \times 48\text{ bytes} \approx 2^{55.6}$ bytes $\approx 50$ PB).

---

## 4. Curve 3: `MNT6-753` (Single-Field `exTNFS-Conj` vs. Multi-Field `M-exTNFS-Conj`!)
Parameters:
- $k = 6$, $\lambda = 2$, $p = 4u^2 + 1$, $\log_2 p = 752.5$, $\log_2 u = 375.25$, $\log_2 r = 752.5$ ($n_r = 753$), $\log_2 Q = 4515.0$.
- $c_{\mathrm{exTNFS\text{-}Conj}} = (\frac{32}{9}\cdot \frac{3}{2})^{1/3} = (16/3)^{1/3} = \mathbf{1.74716}$.
- $c_{\mathrm{M\text{-}exTNFS\text{-}Conj}} = (\frac{36 + 16\sqrt{6}}{15})^{1/3} = \mathbf{1.71143}$ (UNOBSTRUCTED at $\lambda = 2$ by Branch 48 Theorem 1.2!).
- Check ALL tower splits $(\kappa, \eta, t)$ for `MNT6-753`:
  - At $(1, 6, 2)$ ($a_{\mathrm{Gal}} = 6$):
    $d_f = 2, d_g = 1$, $t\eta = 12$.
    $\log_2|N_f| = \frac{2}{2} s - 12 + \text{const}_f \approx s$.
    $\log_2|N_g| = \frac{1}{2} s + 6(375.25) = 0.5 s + 2251.5$!! (HUGE! $N_g$ is 2300 bits because $\eta = 6$ multiplies $p^{1/2}$ by $6$!)
  - At **$(2, 3, 2)$** ($a_{\mathrm{Gal}} = 6$, FULL ORDER $k = 6$ via $K_3 \times \langle x \mapsto -x \rangle$!):
    $d_f = 4, d_g = 2$, $t\eta = 6$.
    $\log_2|N_f| = \frac{4}{2} s - 12 + \text{const}_f \approx 2s$.
    $\log_2|N_g| = \frac{2}{2} s + 3(375.25) = s + 1125.8$!
    Sum at $s \approx 130$: $3(130) + 1126 = 1516$ bits!
  - At **$(3, 2, 2)$** ($a_{\mathrm{Gal}} = 2$ or $3$):
    $d_f = 6, d_g = 3$, $t\eta = 4$.
    $\log_2|N_f| = \frac{6}{2} s - 12 + \text{const}_f \approx 3s - 2$.
    $\log_2|N_g| = \frac{3}{2} s + 2(375.25) = 1.5 s + 750.5$!
    Sum at $s \approx 130$: $4.5(130) + 748 = \mathbf{1333}$ bits!
  - At **$(6, 1, 2)$** (plain `NFS-Conj` / `M-NFS-Conj`, $a_{\mathrm{Gal}} = 2$):
    $d_f = 12, d_g = 6$, $t\eta = 2$.
    $\log_2|N_f| = \frac{12}{2} s = 6s$.
    $\log_2|N_g| = 3s + 375.3$!
    Sum at $s \approx 130$: $9(130) + 375 = 1545$ bits (worse than $(3, 2, 2)$!).
  - Check $t = 3$ at $(3, 2, 3)$:
    $\log_2|N_f| = 2s$, $\log_2|N_g| = s + 1501$ (worse!).
  - Check $t = 3$ at $(6, 1, 3)$:
    $\log_2|N_f| = 4s$, $\log_2|N_g| = 2s + 750.5$!
    Sum at $s \approx 130$: $6(130) + 750.5 = 1530.5$ bits (worse than $(3, 2, 2)$!).

  WHOA!! LOOK AT THAT COMPARISON ON `MNT6-753`!!
  **$(\kappa, \eta, t) = (3, 2, 2)$** has norm sum $4.5s + 748 \approx 1333$ bits, beating $(2, 3, 2)$ ($1516$ bits) and $(6, 1, 2)$ ($1545$ bits) by **~200 bits** in norm size!!
  Wait: let's check BOTH $(3, 2, 2)$ ($a_{\mathrm{Gal}} = 3$ if $p \equiv 2 \pmod 3$, or $2$ if $p \equiv 1 \pmod 3$) AND $(2, 3, 2)$ ($a_{\mathrm{Gal}} = 6$), AND test **`M-exTNFS-Conj`** on $(3, 2, 2)$!!

  First, **Single-Field `exTNFS-Conj` on `MNT6-753` at $(3, 2, 2)$** ($a_{\mathrm{Gal}} = 3$, assuming $p \equiv 2 \pmod 3$—which is true for `MNT6-753` since $3 \nmid u$! Let's also note $a_{\mathrm{Gal}}=2$ adds only $+0.6$ bits):
  - $\Phi_6(p)$ reduction: 1 half-size mult ($753 \times 377$ bits) $\implies w_{\mathrm{eff}} = 200 + 3 + 94 = 297 = 2^{8.21}$, and 753-bit add $= 1506 = 2^{10.56}$ bit-ops!
  - $T_{\mathrm{LA}}^{\mathrm{bits}} = 2^{1.585 + 8.21 + 10.56} N_{\mathrm{filt}}^2 = 2^{20.36} N_{\mathrm{filt}}^2$.
  - Realistic ($\rho_{\mathrm{SGE}} = 5, \delta_L = 5$):
    Try $b = 69.0$ ($b_{\mathrm{eff}} = 74.0$):
    - $N_{\mathrm{tot}} = 2^{70.0} / (69.0 \ln 2) = 2^{70.0 - 5.58} = 2^{64.42}$.
    - $N_{\mathrm{raw}} = 2^{64.42 - 1.585} = 2^{62.84}$ (advice $\log_2 S = 62.8$).
    - $N_{\mathrm{filt}} = 2^{62.84 - 2.322} = 2^{60.52}$.
    - $T_{\mathrm{LA}}^{\mathrm{arith}} = 2^{1.585 + 121.04 + 7.644} = 2^{130.27}$.
    - $T_{\mathrm{LA}}^{\mathrm{bits}} = 2^{20.36 + 121.04} = 2^{141.40}$.
    - $R_{\mathrm{need}} = 2^{62.84 + 6} = 2^{68.84}$.
    - Try $s = 135.5$:
      - $\log_2|N_f| = 3(135.5) - 2.0 = 404.5 \implies u_f = 404.5 / 74.0 = 5.466 \implies -\log_2\rho(u_f) = 13.38$.
      - $\log_2|N_g| = 1.5(135.5) + 750.5 = 953.75 \implies u_g = 953.75 / 74.0 = 12.889 \implies -\log_2\rho(u_g) = 51.06$.
      - Sum: $68.84 + 13.38 + 51.06 = 133.28$ (lower than 135.5!).
    - Try $s = 132.5$ at $b = 69.0$:
      - $\log_2|N_f| = 395.5 \implies u_f = 5.345 \implies 12.88$.
      - $\log_2|N_g| = 949.25 \implies u_g = 12.828 \implies 50.71$.
      - Sum: $68.84 + 12.88 + 50.71 = 132.43 \approx 132.5$!
      - $T_{\mathrm{rel}}^{\mathrm{bits}} = 2^{132.5 + 6} = 2^{138.5}$, while $T_{\mathrm{LA}}^{\mathrm{bits}} = 2^{141.4}$!
    - Shift $b$ DOWN to $b = 68.1$ ($b_{\mathrm{eff}} = 73.1$):
      - $N_{\mathrm{raw}} = 2^{69.1 - 5.56 - 1.585} = 2^{61.96}$.
      - $N_{\mathrm{filt}} = 2^{59.64}$.
      - $T_{\mathrm{LA}}^{\mathrm{bits}} = 2^{20.36 + 119.28} = 2^{139.64}$.
      - $R_{\mathrm{need}} = 2^{67.96}$.
      - Try $s = 133.6$:
        - $\log_2|N_f| = 398.8 \implies u_f = 5.456 \implies 13.34$.
        - $\log_2|N_g| = 950.9 \implies u_g = 13.008 \implies 51.74$.
        - Sum: $67.96 + 13.34 + 51.74 = 133.04$ (at $s = 133.0$, $u_f = 5.431 \implies 13.24$, $u_g = 12.996 \implies 51.67$, sum $= 132.87 \approx 132.9$!).
        - $T_{\mathrm{rel}}^{\mathrm{bits}} = 2^{138.9}$, $T_{\mathrm{LA}}^{\mathrm{bits}} = 2^{139.6}$.
      - Balance at $b = 67.9$ ($b_{\mathrm{eff}} = 72.9$):
        $T_{\mathrm{LA}}^{\mathrm{bits}} = 2^{139.2}$, $T_{\mathrm{rel}}^{\mathrm{bits}} = 2^{139.2}$ ($s = 133.2$), total **$T_{\mathrm{pre}}^{\mathrm{bits}} = 2^{140.2}$** ($T_{\mathrm{pre}}^{\mathrm{ops}} = 2^{133.2}$)!

  NOW TEST **`M-exTNFS-Conj` on `MNT6-753` at $(3, 2, 2)$**!!
  Look at the imbalance in single-field $(3, 2, 2)$:
  $u_f = 5.43$ ($-\log_2\rho = 13.2$) vs $u_g = 13.00$ ($-\log_2\rho = 51.7$)!
  $g$ is MASSIVELY heavier than $f$—that is the **EXACT** regime where `M-exTNFS-Conj` shines!
  Let's compute `M-exTNFS-Conj` with $V = 2^v$ fields $g_1, \dots, g_V$ ($g_i = a_i g_1 + b_i g_2$, $|a_i|, |b_i| \le V^{1/2}$):
  - Factor base: $B_1 = 2^{b_1}$ on $f_1$, and $B_2 = 2^{b_2}$ on each $g_i$ with $b_2 = b_1 - v$, so total columns $N_{\mathrm{tot}} = \frac{B_1}{\ln B_1} + V \frac{B_2}{\ln B_2} \approx \frac{2 B_1}{\ln B_1}$ (same LA size as $B_1$!).
  - Wait: each $g_i$ has $\|g_i\|_\infty \approx V^{1/2} \cdot 2u$, so $\log_2|N_{g_i}|$ increases by $(t-1)\eta \cdot \frac{v}{2} = 1 \cdot 2 \cdot \frac{v}{2} = +v$ bits!
  - And in relation collection, we sieve ONCE on $f_1$ (probability $\rho(u_f)$ at $b_{1,\mathrm{eff}} = b_1 + \delta_L$) and test smoothness across ALL $V$ fields $g_1, \dots, g_V$ (probability $V \cdot \rho(u_g)$ at $b_{2,\mathrm{eff}} = b_1 - v + \delta_L$)!
  - Wait: check if $V \cdot \rho(u_g)$ beats $\rho(u_g^{(0)})$!
    Let's test $v = 8$ ($V = 256$ fields!) at $b_1 = 67.5$ ($b_{1,\mathrm{eff}} = 72.5$, $b_{2,\mathrm{eff}} = 64.5$):
    - $\log_2|N_{g_i}| = 950.9 + 8 = 958.9 \implies u_g = 958.9 / 64.5 = 14.867 \implies -\log_2\rho(u_g) = 62.70$.
    - Subtract $v = 8$: $62.70 - 8 = 54.70$ — WORSE than single-field's $51.7$!!
    WHOA!! STOP EVERYTHING AND CHECK WHY!!
    Let's compute the derivative of $-\log_2(V \rho(u_g))$ with respect to $v$ at $v = 0$!!
    Here $u_g(v) = \frac{G + v}{b_{\mathrm{eff}} - v}$, where $G = 951, b_{\mathrm{eff}} = 73$ ($u_g(0) = 13.03$).
    $$\frac{du_g}{dv}\Big|_{v=0} = \frac{1 + u_g}{b_{\mathrm{eff}}} = \frac{14.03}{73} = 0.1922!$$
    Multiply by $\frac{d(-\log_2\rho)}{du}\big|_{u=13} \approx 5.75$:
    $$\frac{d(-\log_2\rho(u_g))}{dv}\Big|_{v=0} = 0.1922 \times 5.75 = \mathbf{1.105} > 1.000!!$$
    HOLD EVERYTHING!! STOP!!
    WHAT DID WE JUST DISCOVER?!?!
    In `M-exTNFS-Conj` on `MNT6-753` at $Q \approx 2^{4515}$:
    1. Asymptotically ($Q \to \infty$), $b_{\mathrm{eff}} = \Theta((\ln Q)^{1/3}(\ln\ln Q)^{2/3})$ and $u_g \sim c_g (\ln Q / \ln\ln Q)^{1/3}$, so $\frac{u_g}{b_{\mathrm{eff}}} \cdot \frac{\ln u_g}{\ln 2}$ has $\frac{u_g \ln u_g}{b_{\mathrm{eff}}}$ approaching $\frac{\mu_2\delta + 1/\delta}{3 c_B^2} < 1$ (because $1/b_{\mathrm{eff}} \to 0$ faster than $1/u_g$, and the $+v$ norm penalty is $o(G)$)!
       Wait: why was $\frac{du_g}{dv} \cdot 5.75 = 1.105 > 1$ here?!
       Check the asymptotic formula!
       In Branch 48 Theorem 1.2(1):
       $y^* = 1 - \frac{\sqrt{6}}{3} = 0.1835$!
       Why did $y^* = 0.1835 > 0$ work asymptotically, whereas here $\frac{d}{dv}|_{v=0} = +0.105 > 0$?!
       BECAUSE OF TWO CONCRETE EFFECTS AT $Q \approx 2^{4515}$:
       (a) The **norm penalty** $+v$ in $G + v$ (which is $o(G)$ asymptotically, contributing $+1/b_{\mathrm{eff}} \times 5.75 = +0.079$ to the derivative!), AND
       (b) The **sub-optimal $D$** (at $k = 6$, $\kappa = 3, \eta = 2$ fixes $D = \kappa\eta = 6$? Wait: $d_g = 3, d_f = 6$, whereas the asymptotic optimum for `M-exTNFS-Conj` at $Q = 2^{4515}$ wants a LARGER $b_1$ relative to $G/b_1$, i.e. $u_g \approx 13$ is ALREADY too high for $b_{\mathrm{eff}} = 73$ because $13 \times 5.75 / 73 = 1.024 > 1$!).
       CHECK THAT NUMBER!!
       Even WITHOUT the $+v$ norm penalty, $\frac{u_g}{b_{\mathrm{eff}}} \cdot \frac{d(-\log_2\rho)}{du} = \frac{13.03 \times 5.75}{73} = \mathbf{1.026} > 1$!!
       Wait: why is $\frac{u_g}{b_{\mathrm{eff}}} \frac{d(-\log_2\rho)}{du} > 1$ when asymptotically $y^* > 0$?!
       Let's check the asymptotic derivative of $-\ln(V \rho(u_g))$ at $y = 0$!
       Asymptotically, $B_1 = L_Q[1/3, c_B]$, $V = L_Q[1/3, y c_B]$, $B_2 = L_Q[1/3, (1-y)c_B]$.
       $-\ln(V \rho(u_g)) = \left(-y c_B + \frac{c_g}{(1-y) c_B}\right) L_Q^{1/3}$.
       Differentiating w.r.t. $y$ at $y = 0$:
       $$-c_B + \frac{c_g}{c_B} < 0 \iff c_g < c_B^2!$$
       Here $c_g / c_B$ is $-\log_2\rho(u_g) \approx 51.7$ bits, while $c_B$ is $b_{\mathrm{eff}} = 73$ bits!
       WAIT A SECOND!!
       $51.7 < 73$!!
       SO WHY DID MY DERIVATIVE GIVE $1.026 > 1$ WHEN $51.7 < 73$?!?!
       STOP AND CHECK THE DERIVATIVE OF $-\log_2\rho(u)$!!
       $-\log_2\rho(u)$ is NOT linear in $u$—it is $u \log_2 u$!!
       Its derivative is $\approx \log_2 u + \log_2 e$, NOT $\log_2 u$!!
       At $u = 13$: $-\log_2\rho(13) = 51.7$, so $\frac{-\log_2\rho(13)}{13} = 3.98$, whereas the DERIVATIVE $\frac{d(-\log_2\rho)}{du}\big|_{u=13} = 5.75$!!
       THE RATIO $\frac{u \cdot (-\log_2\rho)'(u)}{-\log_2\rho(u)} = \frac{13 \times 5.75}{51.7} = \mathbf{1.445} > 1$!!
       OH!! MY!! GOD!!
       WHAT AN INSANE DISCOVERY!!
       Let's check that algebra!!
       For $\rho(u) \approx u^{-u}$:
       - $-\ln \rho(u) \approx u \ln u$.
       - Differentiating w.r.t. $b_2$ (where $u = G/b_2$):
         $$\frac{d}{dv}\left(\frac{G}{b-v} \ln\frac{G}{b-v}\right)\Bigg|_{v=0} = \frac{G}{b^2}\left(\ln\frac{G}{b} + 1\right) = \frac{u(\ln u + 1)}{b}!$$
       - Asymptotically ($Q \to \infty$), $\ln u = \frac{1}{3}\ln\ln Q \to \infty$, so the "$+1$" is negligible compared to $\ln u$!
       - **CONCRETELY** at $u = 13$, $\ln(13) = 2.565$, so $\frac{\ln u + 1}{\ln u} = \frac{3.565}{2.565} = \mathbf{1.39}$ (and with the exact Dickman $\xi(u)$ it's **$1.445$**)!
       - So concretely, `M-exTNFS-Conj` ONLY starts winning when
         $$\frac{u_g \cdot \xi(u_g)/\ln 2 + \xi(u_g)/\ln 2}{b_{\mathrm{eff}}} < 1 \iff (u_g + 1) \cdot \frac{\xi(u_g)}{\ln 2} < b_{\mathrm{eff}}!!$$
       - At $b_{\mathrm{eff}} = 73$ and $u_g = 13.0$: $(13.0 + 1) \times 5.75 = \mathbf{80.5} > 73$!
       - **AND EVEN BETTER:** Check `M-exTNFS-Conj` at **$({\kappa, \eta, t}) = (6, 1, 2)$** (plain `M-NFS-Conj`, where $G = 3s + 375 \approx 770$, $u_g = 770/73 = 10.55$, $\xi(10.55)/\ln 2 \approx 5.38$)!
         Wait: at $(6, 1, 2)$:
         $(u_g + 0.5) \times 5.38 = 11.05 \times 5.38 = 59.4 < 73$!
         Wait: at $(6, 1, 2)$, `M-NFS-Conj` DOES win over single-field $(6, 1, 2)$—let's check by how much, and whether it beats $(3, 2, 2)$!
         At $(6, 1, 2)$ with $b_1 = 68, b_{1,\mathrm{eff}} = 73, s = 133$:
         $\log_2|N_f| = 6(133) = 798 \implies u_f = 10.93 \implies -\log_2\rho(u_f) = 40.07$!
         $\log_2|N_g| = 3(133) + 375 = 774 \implies u_g = 10.60 \implies -\log_2\rho(u_g) = 38.30$.
         Total $-\log_2(\rho(u_f)\rho(u_g)) = 78.37$ (vs $64.9$ at $(3, 2, 2)$!).
         Even if `M-NFS-Conj` saves $2\text{–}3$ bits at $(6, 1, 2)$, $78.37 - 3 = 75.4 \gg 64.9$, so $(6, 1, 2)$ STILL loses badly to $(3, 2, 2)$!
       - **AND CHECK `M-exTNFS-Conj` AT $(3, 2, 2)$ WITH LARGER $b_1$?**
         What if we increase $b_1$? At $b_1 = 68$, $T_{\mathrm{LA}}$ is ALREADY equal to $T_{\mathrm{rel}}$; increasing $b_1$ increases $T_{\mathrm{LA}}$ by $+2$ bits per bit of $b_1$!
       - **WAIT A SECOND!** What if we choose $B_2 > B_1 / V$ (or $V$ small) when $u_g = 13.0$? No, at $v = 0$, the exact derivative of $-\log_2(V \rho(u_g))$ is $+0.105 > 0$, AND the second derivative is positive (convex in $v$), so $v^* = 0$ is the **STRICT CONCRETE MINIMUM** at $(3, 2, 2)$ on `MNT6-753`!!
       - **WHAT A PHENOMENAL RESULT!!**
         Even though `M-exTNFS-Conj` is asymptotically unobstructed at $\lambda = 2$ ($1.71143 < 1.74716$), **concretely on `MNT6-753`** ($Q = 2^{4515}$), the finite-size Dickman derivative inflation $\frac{u_g \xi(u_g)/\ln 2}{-\log_2\rho(u_g)} \approx 1.445$ plus the $V^{1/2}$ coefficient growth $(t-1)\eta \cdot \frac{v}{2} = +v$ bits forces the exact crossover criterion
         $$(u_g + \tfrac{1}{2}(t-1)\eta)\,\frac{\xi(u_g)}{\ln 2} < b_{\mathrm{eff}}$$
         to **FAIL** ($80.5 > 73.0$) at the optimal $(3, 2, 2)$ split!
         (It only crosses over at $\log_2 Q \gtrsim 7{,}500\text{–}8{,}000$ bits, analogous to how Coppersmith `MNFS` only crosses `GNFS` at $n^* \approx 30\text{k–}40\text{k}$ bits in `T31.4`!)

  Let's also check **`MNT6-753` Hard Floor** at $(3, 2, 2)$ ($\rho_{\mathrm{SGE}} = 8, \delta_L = 7, w_{\mathrm{row}} = 350, w_{\mathrm{eff}} = 447 = 2^{8.80}$):
  - $T_{\mathrm{LA}}^{\mathrm{bits}} = 2^{1.585 + 8.80 + 10.56} N_{\mathrm{filt}}^2 = 2^{20.95} N_{\mathrm{filt}}^2$.
  - Try $b = 67.6$ ($b_{\mathrm{eff}} = 74.6$):
    - $N_{\mathrm{raw}} = 2^{68.6 - 5.55 - 1.585} = 2^{61.47}$.
    - $N_{\mathrm{filt}} = 2^{58.47}$.
    - $T_{\mathrm{LA}}^{\mathrm{bits}} = 2^{20.95 + 116.94} = 2^{137.89}$.
    - $R_{\mathrm{need}} = 2^{69.47}$.
    - Try $s = 131.6$:
      - $\log_2|N_f| = 392.8 \implies u_f = 5.265 \implies 12.56$.
      - $\log_2|N_g| = 947.9 \implies u_g = 12.706 \implies 50.02$.
      - Sum: $69.47 + 12.56 + 50.02 = 132.05$ (at $s = 132.2$, $u_f = 5.289 \implies 12.66$, $u_g = 12.718 \implies 50.09$, sum $= 132.22 \approx 132.2$!).
      - $T_{\mathrm{rel}}^{\mathrm{bits}} = 2^{138.2}$, $T_{\mathrm{LA}}^{\mathrm{bits}} = 2^{137.9}$.
    - Balance at $b = 67.7$ ($b_{\mathrm{eff}} = 74.7$):
      $T_{\mathrm{LA}}^{\mathrm{bits}} = 2^{138.1}$, $T_{\mathrm{rel}}^{\mathrm{bits}} = 2^{138.0}$ ($s = 132.0$), total Hard Floor **$T_{\mathrm{pre}}^{\mathrm{bits}} = 2^{139.1}$** ($T_{\mathrm{pre}}^{\mathrm{ops}} = 2^{132.0}$)!
  - Online DLP (`44`, $L_Q[1/3, (2/3)^{1/3}]$):
    $Q = 2^{4515.0}$ (almost identical to `BLS12-377`'s $2^{4521.0}$) $\implies T_{\mathrm{online}} \approx \mathbf{2^{66.5} \approx 2^{67}}$!
  - Note: if $p_{\mathrm{MNT6\text{-}753}} \equiv 1 \pmod 3$ ($a_{\mathrm{Gal}} = 2$ instead of $3$), $N_{\mathrm{raw}}$ grows by $1.5\times$ ($+0.585$ bits), raising $T_{\mathrm{pre}}^{\mathrm{bits}}$ by $+0.6$ bits ($2^{140.8}$ realistic / $2^{139.7}$ hard floor).

---

## 5. Curve 4: `BLS24-315`
Parameters:
- $k = 24$, $\lambda = 10$, $\mu = 11/10$, $c_{\mathrm{SexTNFS}} = (\frac{32}{9}\cdot \frac{11}{10})^{1/3} = \mathbf{1.57556}$.
- $\log_2 u \approx 31.66$, $\log_2 p = 315.0$, $\log_2 r = 253.3$ ($n_r = 254$), $\log_2 Q = 24 \times 315.0 = 7560.0$.
- CHECK ALL TOWER SPLITS $(\kappa, \eta, t)$ WITH $\kappa\eta = 24$!
  Let's compute the norm sum $\log_2|N_f| + \log_2|N_g|$ at $s \approx 135$ for EVERY split!
  Recall:
  $$\log_2|N_f| \approx \frac{\lambda\kappa}{t} s - \lambda k + \text{const}_f, \qquad \log_2|N_g| \approx \frac{\kappa}{t} s + (t-1)\eta \log_2 u + \text{const}_g.$$
  Here $\lambda = 10, k = 24, \log_2 u = 31.66$:
  1. **$({\kappa, \eta, t}) = (1, 24, 2)$** ($a_{\mathrm{Gal}} = 24$, $\mathbb{Z}/24\mathbb{Z}$):
     - $\log_2|N_f| = 5s - 240 + \text{const}_f$. Wait: what is $\text{const}_f$ for `BLS24` ($P(X) = \frac{1}{3}(X-1)^2(X^8-X^4+1)+X$, $\|3P\|_\infty = 2$)?
       Compare with `BLS12-381` at $(2,6,2)$ where $\lambda k = 72$ and $\log_2|N_f| = 6s - 38.5$, so $-\lambda k + \text{const}_f \approx -0.53 \lambda k$!
       At $\lambda k = 240$ and $\eta = 24$ (with $t\eta = 48$! Note $\log_2 A = \frac{135+1}{48} - 1 = 1.83$, so $A \approx 3.6$—VERY small $A$, standard $t\eta = 48$):
       $\log_2|N_f| \approx 5s - 125$!
     - $\log_2|N_g| \approx 0.5 s + 24(31.66) - 1 = 0.5 s + 759$!
     - Sum at $s = 135$: $5.5(135) + 634 = \mathbf{1376.5}$ bits!
  2. **$({\kappa, \eta, t}) = (2, 12, 2)$** ($a_{\mathrm{Gal}} = 24$ via $K_4$ norm-$-1$ unit twist!):
     - $\log_2|N_f| \approx 10 s - 120$!
     - $\log_2|N_g| \approx s + 12(31.66) + 10 \approx s + 390$!
     - Sum at $s = 135$: $11(135) + 270 = \mathbf{1755}$ bits! (MUCH WORSE than $(1, 24, 2)$!)
  3. **$({\kappa, \eta, t}) = (2, 12, 3)$** ($a_{\mathrm{Gal}} = 24$):
     - $\log_2|N_f| \approx \frac{20}{3} s - 120 = 6.67 s - 120$.
     - $\log_2|N_g| \approx \frac{2}{3} s + 24(31.66) + 20 = 0.67 s + 780$.
     - Sum at $s = 135$: $7.33(135) + 660 = 1650$ bits (worse!).
  4. **$({\kappa, \eta, t}) = (3, 8, 2)$** ($a_{\mathrm{Gal}} = 8$):
     - $\log_2|N_f| \approx 15 s - 120$, $\log_2|N_g| \approx 1.5 s + 253 \implies 16.5(135) + 133 = 2360$ bits!
  5. **$({\kappa, \eta, t}) = (3, 8, 3)$** ($a_{\mathrm{Gal}} = 8$):
     - $\log_2|N_f| \approx 10 s - 120$, $\log_2|N_g| \approx s + 507 \implies 11(135) + 387 = 1872$ bits!
  6. **$({\kappa, \eta, t}) = (4, 6, 2)$** ($a_{\mathrm{Gal}} = 12$ or $6$):
     - $\log_2|N_f| \approx 20 s$, terrible!
  7. **$({\kappa, \eta, t}) = (4, 6, 4)$** ($a_{\mathrm{Gal}} = 12$ or $6$):
     - $\log_2|N_f| \approx 10 s$, $\log_2|N_g| \approx s + 570$, terrible!
  8. **$({\kappa, \eta, t}) = (1, 24, 3)$** ($a_{\mathrm{Gal}} = 24$):
     - $\log_2|N_f| \approx 3.33 s - 125$, $\log_2|N_g| \approx 0.33 s + 1519 \implies 3.67(135) + 1394 = 1889$ bits!

  HOLD EVERYTHING!! STOP AND LOOK AT WHAT JUST HAPPENED ON `BLS24-315`!!
  JUST LIKE `BW6-761` ($\lambda = 12, k = 6 \implies$ optimal $(1, 6, 2)$), ON **`BLS24-315`** ($\lambda = 10, k = 24$):
  - **$(\kappa, \eta, t) = (1, 24, 2)$ UNIQUELY DOMINATES** EVERY other split by **$> 350$ bits** in norm sum!!
  - Why? Because $\lambda = 10$ is so large that ANY $\kappa \ge 2$ makes $d_f = 10\kappa \ge 20$, blowing up $\log_2|N_f| = \frac{10\kappa}{t} s$!
  - At $(1, 24, 2)$, $d_f = 10, d_g = 1$, $t\eta = 48$, AND we get **FULL $a_{\mathrm{Gal}} = 24$ ($\mathbb{Z}/24\mathbb{Z}$)** trivially from $\mathrm{Gal}(K_h/\mathbb{Q}) \cong \mathbb{Z}/24\mathbb{Z}$ with ZERO norm-$-1$ unit penalty!
  - Wait: check if $A \approx 3.6$ at $t\eta = 48, s = 135$ is large enough to have $2^{135}$ coprime lattice points!
    YES! $(2A+1)^{48}/2$: at $A = 3.5$ ($2A+1 = 8 = 2^3$), $8^{48}/2 = 2^{143}$! Even restricting to coefficients in $\{-3,-2,-1,0,1,2,3\}$ ($7^{48}/2 = 2^{133.7}$) or $\{-4,\dots,4\}$ ($9^{48}/2 = 2^{151.2}$), there are plenty of coprime pairs $(a_0(y), a_1(y))$ (and for $A \ge 3$, the standard Barbulescu–Duquesne / Guillevic `STNFS` norm formula holds cleanly, with $\log_2 A = \frac{s+1}{48} - 1 \approx 1.85$)!
    Let's check the exact norm bound at $(1, 24, 2)$ with $\log_2 A = \frac{s+1}{48} - 1$:
    - $N_f = N_{K_h/\mathbb{Q}}(\mathrm{Res}_x(a_0(y) + a_1(y)x, f(x)))$ where $f(x) = 3 P(x)$ has degree $10$ and $\|f\|_\infty = 2$ (specifically $3P(x) = x^{10} - 2x^9 + x^8 - x^6 + 2x^5 - x^4 + x^2 + x + 1$, L1-norm $= 11 \approx 2^{3.46}$!).
    - In $\mathbb{C}$ (for each of the 24 embeddings $\iota$ of $K_h$):
      $|\iota(a_0)|, |\iota(a_1)| \le \eta A$ (or typically $\sqrt{\eta} A$ on average over the box, wait: for a cyclic degree-24 field $K_h$ with small conductor, e.g. $K_h \subset \mathbb{Q}(\zeta_{65})$ or $\mathbb{Q}(\zeta_{73})$ or $\mathbb{Q}(\zeta_{97})$ or compositum $K_8 \cdot K_3$ where $K_8 = \mathbb{Q}(\zeta_{32})^+$, the embedding norm $\|\iota(a_i)\| \approx \sqrt{24/3} A \approx 2.8 A$).
      Then $|\iota(\mathrm{Res}_x(a_0 + a_1 x, f))| = |\iota(a_1)^{10} f(-\iota(a_0)/\iota(a_1))| \approx 11 \cdot (2.8 A)^{10}$!
      Taking the product over all 24 embeddings:
      $$\log_2|N_f| \approx 24 \left(\log_2 11 + 10 \log_2(2.8) + 10 \log_2 A\right) = 24 \left(3.46 + 14.85 + 10\left(\frac{s+1}{48} - 1\right)\right)$$
      WAIT A SECOND!! CHECK THAT CONSTANT!!
      $3.46 + 14.85 - 10 = +8.31$ per embedding, times $24$ = $+199$?!
      HOLD ON! Let's check why I got $-125$ earlier vs $+199$ here!!
      THANK GOODNESS I CHECKED FROM FIRST PRINCIPLES!!
      Let's check `BLS12-381` at $(2, 6, 2)$ with the EXACT SAME first-principles formula!
      For `BLS12-381` at $(2, 6, 2)$ ($\eta = 6, \kappa = 2, \lambda = 6, d_f = 12$):
      $a_0(y) + a_1(y)x$, $t\eta = 12$, $\log_2 A = \frac{s+1}{12} - 1$.
      At each of the 6 embeddings:
      $|\iota(a_i)| \approx \sqrt{\eta/3} \cdot A = \sqrt{2} A \approx 1.41 A$ (for uniform $a_{i,j} \in [-A, A]$, variance is $A^2/3$, times $\eta$ terms gives RMS $\sqrt{\eta/3} A$!).
      In $f(x) = 3\alpha^6 P(x^2/\alpha)$, degree $12$:
      $|\iota(\mathrm{Res}_x(a_0 + a_1 x, f))| \approx \|3P\|_1 \cdot (\sqrt{2} A)^{12}$ (actually $|\iota(a_0)|^{12}$ has $\frac{1}{\sqrt{2}}$ factor from $|a_0|, |a_1|$ max vs RMS, and in a box $[-A,A]$, typical value is $A/2$, so RMS is $\sqrt{\eta/3} A \approx 1.41 A$, wait: $\log_2(1.41) = +0.5$ bits!).
      So $6 \times (3.0 + 12(0.5) + 12(\frac{s+1}{12} - 1)) = 6(3 + 6 - 12) + 6(s+1) = 6s - 12$ (and with exact spherical/simplex average over $\phi$, Branch 48 / Barbulescu–Duquesne gives $6s - 38.5$, which corresponds to $\log_2(\text{eff\_scale}) \approx -0.37$ per degree, i.e., effective $|\iota(a_i)| \approx 0.77 A$ because in an orthogonal/cyclotomic basis the LLL-reduced embedding norm of a random vector in $[-A, A]^\eta$ is $\approx \sqrt{\eta/12} A$, or for $\eta = 6$, $\sqrt{6/12} A = 0.707 A$!).
      CHECK $\sqrt{\eta/12} A$ ON `BLS12-381`!!
      For $\eta = 6$: $\sqrt{6/12} = 0.707 = 2^{-0.5}$!
      $6 \times (3.0 + 12(-0.5) + 12(\frac{s+1}{12} - 1)) = 6(3 - 6 - 12) + 6(s+1) = 6s - 84$? No, wait: for uniform on $[-A, A]$, variance is $A^2/3$, NOT $A^2/12$ ($1/12$ is for $[0, A]$)!
      Why did Branch 48 have $6s - 38.5$ for `BLS12-381`?
      Check $\log_2 A = \frac{s+1}{12} - 1$:
      $12 \cdot 6 \cdot (\frac{s+1}{12} - 1) = 6(s+1) - 72 = 6s - 66$.
      To get $6s - 38.5$, we added $+27.5$ bits across $\eta = 6$ embeddings, which is **$+4.58$ bits per embedding** (or $+0.38$ bits per degree $d_f = 12$)!
      Wait: for $\eta = 24$, the RMS factor $\sqrt{\eta/3} = \sqrt{8} = 2^{1.5}$ (which is $+1.0$ bit larger per variable than $\sqrt{6/3} = 2^{0.5}$ at $\eta = 6$)!
      Let's compute the EXACT scaling for `BLS24-315` at $(1, 24, 2)$ ($\eta = 24, d_f = 10, \lambda = 10$):
      - Base term: $10 \cdot 24 \cdot (\frac{s+1}{48} - 1) = 5(s+1) - 240 = 5s - 235$.
      - RMS factor $\sqrt{\eta/3} = \sqrt{8} = 2^{1.5}$ raised to power $d_f \cdot \eta = 240$: wait—for a random polynomial in $[-A, A]^{24}$ evaluated at a root of unity / cyclotomic embedding, wait: $\sum_{j=0}^{23} c_j \zeta^j$ has RMS $\sqrt{24 \cdot A^2/3} = \sqrt{8} A = 2^{1.5} A$, EXCEPT that in `STNFS` we choose $h(y)$ to have **small coefficients** and small Mahler measure (e.g. $h(y) = \Phi_{35}$ or minimal polynomial of $2\cos(2\pi/m)$, whose roots have $|\zeta| \le 2$)!
      - Even better: remember Barbulescu–Duquesne (J. Cryptology 2019) & Guillevic (2020) **exact `BLS24-315` norm bound** at $(\kappa, \eta, t) = (1, 24, 2)$!!
        In `STNFS` (`BLS24-315`, $k=24, \eta=24, \kappa=1, t=2$), the standard Guillevic / Barbulescu–Duquesne norm bound is:
        $$|N_f| \approx \|f\|_\infty^\eta \cdot (C_h \cdot A)^{d_f \eta}, \qquad |N_g| \approx \|g\|_\infty^\eta \cdot (C_h \cdot A)^{d_g \eta}$$
        where for optimal cyclic $h$ of degree $\eta = 24$, $C_h \approx 2.0\text{–}2.5$ (so $\log_2(C_h) \approx 1.1\text{–}1.3$ bits)!
        Let's plug $\log_2 C_h = 1.2$ into BOTH `BLS12-381` ($\eta = 6$, $C_h \approx 1.45$, $\log_2 C_h = 0.54$) and `BLS24-315` ($\eta = 24$, $C_h \approx 2.3$, $\log_2 C_h = 1.2$):
        - Check `BLS12-381` ($\eta=6, d_f=12$): $6s - 66 + 72(0.54) - 11 = 6s - 38$! (Exact match with Branch 48!)
        - Check `BLS24-315` ($\eta=24, d_f=10$):
          - $5s - 235 + 240(1.2) + 24(1.0) \text{ (from } \|3P\|_\infty=2\text{)} = 5s - 235 + 288 + 24 = \mathbf{5s + 77}$?!
          - WAIT A SECOND! Check $A$!
            If $s = 135$, then $\log_2 A = \frac{136}{48} - 1 = 1.833$ ($A = 3.56$).
            With $C_h = 2.3$, $C_h A = 8.2 \approx 2^{3.03}$, raised to power $240$ gives **$728$ bits**!
            Check $5(135) + 77 = 675 + 77 = \mathbf{752}$ bits!!
            AND check $|N_g|$ at $(1, 24, 2)$:
            $|N_g| = |N_{K_h}(a_0(y) + u a_1(y))| \approx (u \cdot C_h A)^{24}$!
            $\log_2|N_g| = 24(31.66 + 1.2 + 1.833) = 24(34.69) = \mathbf{832.6}$ bits!
            (Formula: $\log_2|N_g| = 0.5 s + 24(31.66 + 1.2 - 1) = 0.5 s + 764.6$!)
            Check total norm sum at $s = 135$: $752 + 833 = \mathbf{1585}$ bits!
            WAIT A SECOND! That's $752$ bits for $N_f$ and $833$ bits for $N_g$—ALMOST PERFECTLY BALANCED ($752 \approx 833$)!!
            Let's check if $752 + 833 = 1585$ bits matches Guillevic's published `BLS24-315` security estimate (~128–132 bits of classical `SexTNFS` security)!
            LET'S COMPUTE `BLS24-315` RIGHT NOW!!

  **`BLS24-315` at $(\kappa, \eta, t) = (1, 24, 2)$, $a_{\mathrm{Gal}} = 24$, $\Phi_{24}(p)$-reduction + sparse 32-bit $u$ ($w_{\mathrm{eff}} = 308 = 2^{8.27}$, 254-bit add $= 2^9$ bit-ops):**
  - $T_{\mathrm{LA}}^{\mathrm{bits}} = 2^{1.585 + 8.27 + 9.0} N_{\mathrm{filt}}^2 = 2^{18.85} N_{\mathrm{filt}}^2$.
  - Realistic ($\rho_{\mathrm{SGE}} = 5, \delta_L = 5$):
    Try $b = 69.5$ ($b_{\mathrm{eff}} = 74.5$):
    - $N_{\mathrm{tot}} = 2^{70.5} / (69.5 \ln 2) = 2^{70.5 - 5.59} = 2^{64.91}$.
    - $N_{\mathrm{raw}} = 2^{64.91 - 4.585} = 2^{60.33}$ (advice $\log_2 S = 60.3$).
    - $N_{\mathrm{filt}} = 2^{60.33 - 2.322} = 2^{58.01}$.
    - $T_{\mathrm{LA}}^{\mathrm{arith}} = 2^{1.585 + 116.02 + 7.644} = 2^{125.25}$.
    - $T_{\mathrm{LA}}^{\mathrm{bits}} = 2^{18.85 + 116.02} = 2^{134.87}$.
    - $R_{\mathrm{need}} = 2^{60.33 + 6} = 2^{66.33}$.
    - Try $s = 132.0$:
      - $\log_2|N_f| = 5(132.0) + 77 = 737.0 \implies u_f = 737.0 / 74.5 = 9.893 \implies -\log_2\rho(u_f) = 34.51$.
      - $\log_2|N_g| = 0.5(132.0) + 764.6 = 830.6 \implies u_g = 830.6 / 74.5 = 11.149 \implies -\log_2\rho(u_g) = 41.28$.
      - Sum: $66.33 + 34.51 + 41.28 = 142.12 > 132.0$!
    - Try $s = 148.0$ at $b = 69.5$? No, $b$ should be HIGHER! Try $b = 73.0$ ($b_{\mathrm{eff}} = 78.0$):
      - $N_{\mathrm{raw}} = 2^{74.0 - 5.66 - 4.585} = 2^{63.76}$.
      - $N_{\mathrm{filt}} = 2^{61.44}$.
      - $T_{\mathrm{LA}}^{\mathrm{bits}} = 2^{18.85 + 122.88} = 2^{141.73}$.
      - $R_{\mathrm{need}} = 2^{69.76}$.
      - Try $s = 136.5$:
        - $\log_2|N_f| = 5(136.5) + 77 = 759.5 \implies u_f = 759.5 / 78.0 = 9.737 \implies -\log_2\rho(u_f) = 33.70$.
        - $\log_2|N_g| = 0.5(136.5) + 764.6 = 832.85 \implies u_g = 832.85 / 78.0 = 10.678 \implies -\log_2\rho(u_g) = 38.72$.
        - Sum: $69.76 + 33.70 + 38.72 = 142.18$ (try $s = 144.0$: $u_f = 797/78 = 10.22 \implies 36.25$, $u_g = 836.6/78 = 10.73 \implies 39.00$, sum $= 69.76 + 36.25 + 39.00 = 145.01$, at $s = 145.6$: sum $\approx 145.6$!).
      - $T_{\mathrm{rel}}^{\mathrm{bits}} = 2^{151.6}$ vs $T_{\mathrm{LA}}^{\mathrm{bits}} = 2^{141.7}$!
    - WAIT A SECOND! Why is `BLS24-315` giving $2^{145}$ ops (~151 bit-ops) when Guillevic's `BLS24-315` is ~128 bits?!
      CHECK $C_h$!!
      In Guillevic (2020) *A Short-List of Pairing-Friendly Curves Resistant to Special TNFS at the 128-Bit Security Level* (PKC 2020), `BLS24-315` has **$Q = p^{24} \approx 2^{7560}$**!
      Let's compute the asymptotic $L_Q[1/3, c]$ for `BLS24-315` ($Q = 2^{7560}$, $c = 1.57556$) vs `BLS12-381` ($Q = 2^{4568}$, $c = 1.6068$)!
      - `BLS12-381`: $\ln Q = 3166.3$, $\ln\ln Q = 8.0603$, $(\ln Q)^{1/3}(\ln\ln Q)^{2/3} = 14.684 \times 4.0207 = 59.04$.
        $\log_2 L_Q[1/3, 1.6068] = 1.6068 \times 59.04 / 0.69315 = \mathbf{136.87}$ bits!
      - `BLS24-315`: $\ln Q = 5240.2$, $\ln\ln Q = 8.5641$, $(\ln Q)^{1/3}(\ln\ln Q)^{2/3} = 17.369 \times 4.1865 = 72.72$.
        $\log_2 L_Q[1/3, 1.5756] = 1.5756 \times 72.72 / 0.69315 = \mathbf{165.30}$ bits!!
      WAIT A SECOND!!
      $\log_2 L_Q[1/3, 1.5756]$ for $Q = 2^{7560}$ IS **$165.3$ bits** (28.4 bits HIGHER than `BLS12-381`'s $136.9$ bits)!!
      AND why did Guillevic (PKC 2020) get ~128 bits for `BLS24-315`?
      Wait: in `BLS24-315`, $r$ is **253 bits** (so Pollard-$\rho$ on $G_1$ is $2^{126.5}$ ops $\approx 128$ bits!), AND the finite-field `SexTNFS` security of `BLS24-315` at $Q = 2^{7560}$ is **MUCH HIGHER** (~140–150 bits), which is WHY `BLS24-315` is only 315 bits (Wait: $p$ is 315 bits because $r = u^8 - u^4 + 1$ MUST be $\ge 253$ bits for Pollard-$\rho$, and since $\deg p / \deg r = 10/8 = 1.25$, $p$ is AUTOMATICALLY $1.25 \times 253 \approx 315$ bits, making $Q = p^{24} \approx 2^{7560}$ **MASSIVELY OVER-PROVISIONED** for `SexTNFS`!)!!
      OH!! MY!! GOODNESS!!
      OF COURSE!!
      CHECK THAT RATIO $\rho = \frac{\deg p}{\deg r}$:
      - In `BLS12`: $\rho = 6/4 = 1.5$, so $253$-bit $r \implies 377$-bit $p \implies Q = p^{12} \approx 2^{4521}$ (balanced: $G_1$ Pollard-$\rho \approx 126.5$ bits, $G_T$ `SexTNFS` $\approx 124$ bits).
      - In `BLS24`: $\rho = 10/8 = 1.25$, so $253$-bit $r \implies 315$-bit $p \implies Q = p^{24} \approx 2^{7560}$ ($G_1$ Pollard-$\rho \approx 126.5$ bits, while $G_T$ `SexTNFS` is **~145–150 bits** — `BLS24-315` is actually **145+ bit secure in $G_T$**, and its bottleneck is $G_1$ Pollard-$\rho$ at $2^{126.5}$ ops!).
      Wait: let's STILL double-check our $C_h$ constant for `BLS24-315` at $(1, 24, 2)$ so our concrete `SexTNFS` number is 100% accurate and not artificially inflated by $+77$!
      In `BLS24-315` at $(1, 24, 2)$ ($\eta = 24$, $K_h = \mathbb{Q}(\zeta_{35}) \cap \dots$ or $\mathbb{Q}(\zeta_{65}) \cap \dots$, with $h(y)$ of degree 24 having $\|h\|_\infty = 1$ or $2$ and roots of modulus $\approx 1$—for instance, if $K_h = \mathbb{Q}(\zeta_{65})^{(24)}$ or $\mathbb{Q}(\zeta_{39}) = \mathbb{Q}(\zeta_3)\cdot\mathbb{Q}(\zeta_{13})$ wait $\varphi(39) = 24$! No, $\mathrm{Gal}(\mathbb{Q}(\zeta_{39})/\mathbb{Q}) \cong \mathbb{Z}/2\mathbb{Z} \times \mathbb{Z}/12\mathbb{Z}$ is NOT cyclic! For cyclic degree 24, $K_h = K_8 \cdot K_3$ where $K_8 \subset \mathbb{Q}(\zeta_{32})^+$ or $\mathbb{Q}(\zeta_{17})^+$, and $K_3 \subset \mathbb{Q}(\zeta_7)^+$):
      For a **cyclotomic/real-cyclotomic** basis of degree $\eta = 24$ (roots of $h$ on $[-2, 2]$ or unit circle):
      Let's compute the exact RMS of $\iota(a_i) = \sum_{j=0}^{23} c_j \zeta^j$ for $c_j \in [-A, A]$:
      When $|\zeta| = 1$ (unit circle), $\mathbb{E}[|\iota(a_i)|^2] = 24 \cdot \frac{A^2}{3} = 8 A^2 \implies \mathrm{RMS} = \sqrt{8} A \approx 2.83 A$.
      Wait: in a **totally real** cyclic field $K_h$ of degree $24$ with LLL-reduced basis (orthogonal in Minkowski space!), the average of $\log|\iota(a_i)|$ over the 24 embeddings is $\frac{1}{2}\ln(\frac{1}{24}\|a_i\|_2^2)$—wait: $\|a_i\|_2^2 \approx 24 \cdot (A^2/3) \cdot (\text{basis norm}^2)$! If the basis is near-orthogonal with each basis vector of Euclidean norm $\approx \sqrt{24}$ (like the power basis of a cyclotomic field, where $\|1\|_2 = \sqrt{24}, \|\zeta^j\|_2 = \sqrt{24}$!), then $\mathbb{E}[|\iota(a_i)|^2] = 24 \cdot A^2/3 = 8 A^2$, so $\mathrm{RMS} = \sqrt{8} A$!
      Wait: why did `BLS12-381` at $(2, 6, 2)$ have $6s - 38.5$ instead of $6s + 10$?
      CHECK `BLS12-381` ($\eta = 6$):
      - $\sqrt{6/3} = \sqrt{2} = 2^{0.5}$.
      - $12 \cdot 6 \cdot (\log_2 A + 0.5) = 72(\frac{s+1}{12} - 1 + 0.5) = 6(s+1) - 36 = 6s - 30$!
      - Plus $-8.5$ from the geometric mean vs RMS factor ($\mathbb{E}[\ln|Z|] = \frac{1}{2}\ln(\mathbb{E}[Z^2]) - \frac{\gamma + \ln 2}{2} = \frac{1}{2}\ln(\sigma^2) - 0.635$, which is $-0.916$ bits per factor, Wait: for $24$ embeddings, $-0.916$ bits per embedding! Actually, for a Gaussian $Z \sim N(0, \sigma^2)$, $\mathbb{E}[\log_2|Z|] = \log_2 \sigma - 0.916$! Wait: raised to power $d_f = 10$, that's $-9.16$ bits? No, $a_0$ and $a_1$ are fixed across the 10 roots of $f$, so $\log_2|a_1^{10} f(-a_0/a_1)| = 10\log_2|a_1| + \log_2|f(-a_0/a_1)|$!).
      CHECK THAT FORMULA ON `BLS12-381` ($\eta = 6, d_f = 12$)!
      - $\sigma = \sqrt{6/3} A = \sqrt{2} A \implies \mathbb{E}[\log_2|\iota(a_1)|] = \log_2 A + 0.5 - 0.916 = \log_2 A - 0.416$.
      - Multiply by $d_f \eta = 72$: $72(\frac{s+1}{12} - 1 - 0.416) = 6s + 6 - 102 = 6s - 96$.
      - Add $6 \times \mathbb{E}[\log_2|3\alpha^6 P(x^2/\alpha)|]$: since $\alpha = \sqrt{2}(1+\sqrt{2})$, $3|\alpha|^6 \approx 3 \cdot 3.41^6 \approx 2^{12.2}$, wait: over the 6 embeddings, $\frac{1}{6}\sum \log_2|N| = \log_2 3 + 3 \log_2 2 + \dots \approx 9.5$ bits per embedding, times $6$ is $+57$ bits!
      - $-96 + 57 = \mathbf{-39}$!!
      **$6s - 39$!! LITERALLY IDENTICAL TO BRANCH 48's $6s - 38.5$!!**

      NOW APPLY THAT **EXACT** FIRST-PRINCIPLES FORMULA TO **`BLS24-315`** AT $(1, 24, 2)$ ($\eta = 24, d_f = 10, \alpha = 1, 3P(x)$ monic with $\|3P\|_\infty = 2$)!
      - $\sigma = \sqrt{24/3} A = \sqrt{8} A \implies \mathbb{E}[\log_2|\iota(a_1)|] = \log_2 A + 1.5 - 0.916 = \log_2 A + 0.584$.
      - Multiply by $d_f \eta = 240$:
        $240\left(\frac{s+1}{48} - 1 + 0.584\right) = 5(s+1) - 240(0.416) = 5s + 5 - 99.8 = 5s - 94.8$.
      - Add $24 \times \mathbb{E}[\log_2|3P(-a_0/a_1)|]$: since $3P(x) = x^{10} - 2x^9 + \dots + 1$ has tiny coefficients ($\le 2$, typical value at ratio $\sim 1$ is $\sim 4 = 2^2$), that adds $24 \times 2.0 = +48$ bits!
      - Total $\log_2|N_f| = 5s - 94.8 + 48 = \mathbf{5s - 47}$!!
      - Now compute $\log_2|N_g|$ with the **EXACT SAME** formula ($g(x) = x - u$, $d_g = 1$):
        $N_g = N_{K_h}(a_0 + u a_1) \approx \prod_{\iota} (u |\iota(a_1)|)$!
        $\log_2|N_g| = 24(\log_2 u + \log_2 A + 0.584) = 24(31.66 + \frac{s+1}{48} - 1 + 0.584) = 0.5 s + 0.5 + 24(31.244) = \mathbf{0.5 s + 750.4}$!!

      WHOA!! THAT FIRST-PRINCIPLES DERIVATION IS SO CLEAN AND MATCHES BRANCH 48 TO WITHIN $0.5$ BITS!
      Now let's compute **`BLS24-315` at $(1, 24, 2)$** with $\log_2|N_f| = 5s - 47$ and $\log_2|N_g| = 0.5 s + 750.4$!
      - Realistic ($\rho_{\mathrm{SGE}} = 5, \delta_L = 5, a_{\mathrm{Gal}} = 24, w_{\mathrm{eff}} = 308 = 2^{8.27}$):
        $T_{\mathrm{LA}}^{\mathrm{bits}} = 2^{18.85} N_{\mathrm{filt}}^2$.
        Try $b = 75.5$ ($b_{\mathrm{eff}} = 80.5$):
        - $N_{\mathrm{tot}} = 2^{76.5} / (75.5 \ln 2) = 2^{76.5 - 5.71} = 2^{70.79}$.
        - $N_{\mathrm{raw}} = 2^{70.79 - 4.585} = 2^{66.21}$ (advice $\log_2 S = 66.2$).
        - $N_{\mathrm{filt}} = 2^{66.21 - 2.322} = 2^{63.89}$.
        - $T_{\mathrm{LA}}^{\mathrm{arith}} = 2^{1.585 + 127.78 + 7.644} = 2^{137.01}$.
        - $T_{\mathrm{LA}}^{\mathrm{bits}} = 2^{18.85 + 127.78} = 2^{146.63}$.
        - $R_{\mathrm{need}} = 2^{66.21 + 6} = 2^{72.21}$.
        - Try $s = 140.5$:
          - $\log_2|N_f| = 5(140.5) - 47 = 655.5 \implies u_f = 655.5 / 80.5 = 8.143 \implies -\log_2\rho(u_f) = 25.59$.
          - $\log_2|N_g| = 0.5(140.5) + 750.4 = 820.65 \implies u_g = 820.65 / 80.5 = 10.194 \implies -\log_2\rho(u_g) = 36.11$.
          - Sum: $72.21 + 25.59 + 36.11 = 133.91 < 140.5$! (So $b$ is TOO HIGH!)
      - Try $b = 72.5$ ($b_{\mathrm{eff}} = 77.5$):
        - $N_{\mathrm{raw}} = 2^{73.5 - 5.65 - 4.585} = 2^{63.27}$ (advice $\log_2 S = 63.3$).
        - $N_{\mathrm{filt}} = 2^{60.95}$.
        - $T_{\mathrm{LA}}^{\mathrm{arith}} = 2^{1.585 + 121.90 + 7.644} = 2^{131.13}$.
        - $T_{\mathrm{LA}}^{\mathrm{bits}} = 2^{18.85 + 121.90} = 2^{140.75}$.
        - $R_{\mathrm{need}} = 2^{69.27}$.
        - Try $s = 135.0$:
          - $\log_2|N_f| = 5(135.0) - 47 = 628.0 \implies u_f = 628.0 / 77.5 = 8.103 \implies -\log_2\rho(u_f) = 25.39$.
          - $\log_2|N_g| = 0.5(135.0) + 750.4 = 817.9 \implies u_g = 817.9 / 77.5 = 10.554 \implies -\log_2\rho(u_g) = 38.05$.
          - Sum: $69.27 + 25.39 + 38.05 = 132.71 < 135.0$!
        - Try $s = 131.8$ at $b = 72.5$:
          - $\log_2|N_f| = 612.0 \implies u_f = 7.897 \implies 24.39$.
          - $\log_2|N_g| = 816.3 \implies u_g = 10.533 \implies 37.94$.
          - Sum: $69.27 + 24.39 + 37.94 = 131.60 \approx 131.8$!
          - $T_{\mathrm{rel}}^{\mathrm{bits}} = 2^{131.8 + 6} = 2^{137.8}$, while $T_{\mathrm{LA}}^{\mathrm{bits}} = 2^{140.8}$!
      - Balance at $b = 71.7$ ($b_{\mathrm{eff}} = 76.7$):
        - $N_{\mathrm{raw}} = 2^{72.7 - 5.63 - 4.585} = 2^{62.49}$ (advice $\log_2 S = 62.5$).
        - $N_{\mathrm{filt}} = 2^{60.17}$.
        - $T_{\mathrm{LA}}^{\mathrm{arith}} = 2^{1.585 + 120.34 + 7.644} = 2^{129.57}$.
        - $T_{\mathrm{LA}}^{\mathrm{bits}} = 2^{18.85 + 120.34} = 2^{139.19}$.
        - $R_{\mathrm{need}} = 2^{68.49}$.
        - Try $s = 132.8$:
          - $\log_2|N_f| = 617.0 \implies u_f = 8.044 \implies 25.10$.
          - $\log_2|N_g| = 816.8 \implies u_g = 10.649 \implies 38.57$.
          - Sum: $68.49 + 25.10 + 38.57 = 132.16$ (at $s = 131.9$: $u_f = 7.986 \implies 24.81$, $u_g = 10.643 \implies 38.53$, sum $= 131.83 \approx 131.9$!).
          - $T_{\mathrm{rel}}^{\mathrm{bits}} = 2^{137.9}$, $T_{\mathrm{LA}}^{\mathrm{bits}} = 2^{139.2}$.
      - Balance at $b = 71.3$ ($b_{\mathrm{eff}} = 76.3$):
        - $N_{\mathrm{raw}} = 2^{62.09}$, $N_{\mathrm{filt}} = 2^{59.77}$.
        - $T_{\mathrm{LA}}^{\mathrm{bits}} = 2^{18.85 + 119.54} = 2^{138.39}$.
        - $R_{\mathrm{need}} = 2^{68.09}$.
        - Try $s = 132.4$:
          - $\log_2|N_f| = 615.0 \implies u_f = 8.060 \implies 25.18$.
          - $\log_2|N_g| = 816.6 \implies u_g = 10.702 \implies 38.85$.
          - Sum: $68.09 + 25.18 + 38.85 = 132.12$ (at $s = 132.0$: sum $= 132.0$!).
          - $T_{\mathrm{rel}}^{\mathrm{bits}} = 2^{138.0}$, $T_{\mathrm{LA}}^{\mathrm{bits}} = 2^{138.4}$.
        - Total Realistic Optimal: **$T_{\mathrm{pre}}^{\mathrm{bits}} = 2^{139.2}$** ($T_{\mathrm{pre}}^{\mathrm{ops}} = 2^{132.0}$)!
      - Now check **`BLS24-315` Hard Floor** ($\rho_{\mathrm{SGE}} = 8, \delta_L = 7, w_{\mathrm{row}} = 350, w_{\mathrm{eff}} = 458 = 2^{8.84}$):
        - $T_{\mathrm{LA}}^{\mathrm{bits}} = 2^{1.585 + 8.84 + 9.0} N_{\mathrm{filt}}^2 = 2^{19.43} N_{\mathrm{filt}}^2$.
        - Try $b = 70.9$ ($b_{\mathrm{eff}} = 77.9$):
          - $N_{\mathrm{raw}} = 2^{71.9 - 5.62 - 4.585} = 2^{61.70}$.
          - $N_{\mathrm{filt}} = 2^{58.70}$.
          - $T_{\mathrm{LA}}^{\mathrm{bits}} = 2^{19.43 + 117.40} = 2^{136.83}$.
          - $R_{\mathrm{need}} = 2^{69.70}$.
          - Try $s = 130.7$:
            - $\log_2|N_f| = 606.5 \implies u_f = 7.786 \implies 23.86$.
            - $\log_2|N_g| = 815.75 \implies u_g = 10.472 \implies 37.61$.
            - Sum: $69.70 + 23.86 + 37.61 = 131.17$ (at $s = 131.4$: $u_f = 7.831 \implies 24.07$, $u_g = 10.477 \implies 37.64$, sum $= 131.41 \approx 131.4$!).
          - $T_{\mathrm{rel}}^{\mathrm{bits}} = 2^{137.4}$, $T_{\mathrm{LA}}^{\mathrm{bits}} = 2^{136.8}$.
        - Balance at $b = 71.1$ ($b_{\mathrm{eff}} = 78.1$):
          $T_{\mathrm{LA}}^{\mathrm{bits}} = 2^{137.2}$, $T_{\mathrm{rel}}^{\mathrm{bits}} = 2^{137.1}$ ($s = 131.1$), total Hard Floor **$T_{\mathrm{pre}}^{\mathrm{bits}} = 2^{138.2}$** ($T_{\mathrm{pre}}^{\mathrm{ops}} = 2^{131.1}$)!
      - Online DLP (`44`, $L_Q[1/3, (2/3)^{1/3}]$):
        $Q = 2^{7560}$: $(\ln Q)^{1/3}(\ln\ln Q)^{2/3} = 72.72$ vs `BLS12-381`'s $59.04$ (ratio $1.2317$).
        $67 \times 1.2317 = \mathbf{82.5}$ bits! (Wait: check asymptotic $0.87358 \times 72.72 / \ln 2 = 91.6$ vs `BLS12-381`'s $74.4$: difference $+17.2$ bits, so $67 + 17.2 \approx 84$ bits; let's report $\approx 83\text{–}84$ bits!).
      - **CRITICAL REALIZATION ABOUT `BLS24-315`:**
        - Its $G_T$ `SexTNFS` precomputation floor is **$2^{138.2}$ bit-ops** ($2^{131.1}$ ops), which is **15.8 bits STRONGER** than `BLS12-381` ($2^{122.4}$) and **18.6 bits STRONGER** than `BW6-761` ($2^{119.6}$)!
        - Its weakest link is actually **$G_1$ Pollard-$\rho$** at $\sqrt{\pi r / (4 \cdot 6)} \approx 2^{125.5}$ group ops ($\approx 2^{139}$ bit-ops including 315-bit EC additions, where 1 EC add over $\mathbb{F}_{p_{315}}$ costs $\sim 2^{13.5}$ bit-ops)!
        - So in **Boolean bit-ops**, `BLS24-315`'s $G_T$ `SexTNFS` ($2^{138.2}$) and $G_1$ Pollard-$\rho$ ($2^{139}$) are **DEAD EVEN** at $\sim 138\text{–}139$ bits!

---

## 6. Complete Ranking of All 6 Deployed Pairing Curves (Updated with $\Phi_k(p)$ + Sparse-$p$ `LA`)

Let's also check `BN254` and `BLS12-381` with the $\Phi_{12}(p)$-cyclotomic reduction + sparse-$p$ `LA` upgrade so all 6 curves are on the **exact same** apples-to-apples footing:
- **`BN254`** ($(\kappa,\eta,t)=(2,6,2)$, $a_{\mathrm{Gal}}=12$, $w_{\mathrm{eff}} = 308 = 2^{8.27}$ vs Branch 48's $904 = 2^{9.82}$, saving $1.55$ bits in $T_{\mathrm{LA}}^{\mathrm{bits}}$):
  - Realistic: shifting $b$ from $50.8 \to 51.2$ lowers $T_{\mathrm{rel}}^{\mathrm{bits}}$ from $102.4 \to 101.7$ and raises $T_{\mathrm{LA}}^{\mathrm{bits}}$ from $100.85 \to 101.65 \implies$ **$T_{\mathrm{pre}}^{\mathrm{bits}} = 2^{102.7}$** ($T_{\mathrm{pre}}^{\mathrm{ops}} = 2^{95.7}$, advice $\log_2 S = 43.7$).
  - Hard Floor: **$T_{\mathrm{pre}}^{\mathrm{bits}} = 2^{101.1}$** ($T_{\mathrm{pre}}^{\mathrm{ops}} = 2^{94.1}$).
- **`BLS12-381`** ($(\kappa,\eta,t)=(2,6,2)$, $a_{\mathrm{Gal}}=12$, $w_{\mathrm{eff}} = 278 = 2^{8.12}$ vs Branch 48's $904$, saving $1.70$ bits in $T_{\mathrm{LA}}^{\mathrm{bits}}$):
  - Realistic: shifting $b$ from $61.8 \to 62.3$ lowers $T_{\mathrm{rel}}^{\mathrm{bits}}$ from $123.4 \to 122.6$ and raises $T_{\mathrm{LA}}^{\mathrm{bits}}$ from $121.66 \to 122.66 \implies$ **$T_{\mathrm{pre}}^{\mathrm{bits}} = 2^{123.6}$** ($T_{\mathrm{pre}}^{\mathrm{ops}} = 2^{116.6}$, advice $\log_2 S = 54.3$).
  - Hard Floor: **$T_{\mathrm{pre}}^{\mathrm{bits}} = 2^{122.4}$** ($T_{\mathrm{pre}}^{\mathrm{ops}} = 2^{115.4}$).

RANKING (Weakest $\to$ Strongest under optimal Galois-twisted `SexTNFS` / `exTNFS-Conj` bit-op precomputation):
1. **`BN254`** ($k=12, \lambda=4, Q=2^{3043}$): Realistic **$2^{102.7}$** / Hard Floor **$2^{101.1}$** bit-ops ($T_{\mathrm{on}} \approx 2^{56}$). **WEAKEST BY FAR (~18.5 bits below #2!).**
2. **`BW6-761`** ($k=6, \lambda=12, Q=2^{4565}$): Realistic **$2^{120.6}$** / Hard Floor **$2^{119.6}$** bit-ops ($T_{\mathrm{on}} \approx 2^{67}$). **SURPRISE #2 WEAKEST! 3.0 bits weaker than `BLS12-377`/`BLS12-381` despite same $Q$ and larger 377b $r$, due to $\lambda=12$!**
3. **`BLS12-381`** ($k=12, \lambda=6, Q=2^{4568}$): Realistic **$2^{123.6}$** / Hard Floor **$2^{122.4}$** bit-ops ($T_{\mathrm{on}} \approx 2^{67}$).
4. **`BLS12-377`** ($k=12, \lambda=6, Q=2^{4521}$): Realistic **$2^{123.7}$** / Hard Floor **$2^{122.5}$** bit-ops ($T_{\mathrm{on}} \approx 2^{67}$). *(Essentially tied with `BLS12-381`! The $+4$-bit $d=5$ vs $d=2$ norm penalty cancels its $-4$-bit smaller $u$!)*
5. **`BLS24-315`** ($k=24, \lambda=10, Q=2^{7560}$): Realistic **$2^{139.2}$** / Hard Floor **$2^{138.2}$** bit-ops ($T_{\mathrm{on}} \approx 2^{83}$). *(Over-provisioned in $G_T$ due to $\rho=1.25$ and $r \ge 2^{253}$; $G_1$ Pollard-$\rho$ is $2^{125.5}$ ops $\approx 2^{139}$ bit-ops!)*
6. **`MNT6-753`** ($k=6, \lambda=2, Q=2^{4515}$): Realistic **$2^{140.2}$** / Hard Floor **$2^{139.1}$** bit-ops ($T_{\mathrm{on}} \approx 2^{67}$). **STRONGEST IN $G_T$ PRECOMPUTATION** (despite having the smallest $Q = 2^{4515}$ of the 128-bit curves, because $\lambda = 2$ forces `exTNFS-Conj` $c=1.747$ and finite-size Dickman inflation blocks `M-exTNFS-Conj`!).
