# Branch 61 Scratchpad — Hand Verification of Arithmetic & Proofs

## 1. Exact Constants & Thresholds for `2-MNFS`
- $c_{\mathrm{GNFS}} = (64/9)^{1/3} \approx 1.9229994$ ($c_{\mathrm{GNFS}}^3 = 64/9 = 7.1111111$).
- $c_{\mathrm{MNFS}} = \frac{1}{3}(92 + 26\sqrt{13})^{1/3}$:
  * $\sqrt{13} \approx 3.6055512755$.
  * $26\sqrt{13} \approx 93.74433316$.
  * $92 + 26\sqrt{13} \approx 185.74433316$.
  * $c_{\mathrm{MNFS}}^3 = 185.74433316 / 27 \approx 6.87941975$.
  * $c_{\mathrm{MNFS}} \approx 1.9018836$.
- $c_{\mathrm{2\text{-}MNFS}} = \left(\frac{4(7 + 4\sqrt{3})}{9}\right)^{1/3}$:
  * $\sqrt{3} \approx 1.7320508076$.
  * $7 + 4\sqrt{3} \approx 13.928203230$.
  * $c_{\mathrm{2\text{-}MNFS}}^3 = \frac{4 \times 13.928203230}{9} = \frac{55.712812921}{9} \approx 6.190312547$.
  * $c_{\mathrm{2\text{-}MNFS}} \approx 1.836133$.
- Threshold $\eta$ (for balanced $\theta = 1/2, \eta_1 = \eta_2 = \eta$, where $c(\eta) = \eta^{1/3} c_{\mathrm{2\text{-}MNFS}}$):
  * Beat `GNFS`: $\eta < \frac{c_{\mathrm{GNFS}}^3}{c_{\mathrm{2\text{-}MNFS}}^3} = \frac{64}{4(7+4\sqrt{3})} = \frac{16}{7+4\sqrt{3}} = 16(7 - 4\sqrt{3}) = 112 - 64\sqrt{3}$.
    $64 \times 1.7320508076 = 110.85125168$.
    $112 - 110.85125168 = 1.1487483$.
    So $\eta_1 + \eta_2 = 2\eta < 2.2974966 \approx 2.2975$.
  * Beat `MNFS`: $\eta < \frac{c_{\mathrm{MNFS}}^3}{c_{\mathrm{2\text{-}MNFS}}^3} = \frac{92+26\sqrt{13}}{12(7+4\sqrt{3})} = \frac{(46+13\sqrt{13})(7-4\sqrt{3})}{6}$.
    $6.87941975 / 6.190312547 = 1.11132026$.
    So $\eta_1 + \eta_2 = 2\eta < 2.22264$.

## 2. Check Random-$m$ `Primal-LLL` Constant for $d = 2, 3, \infty$
- $\eta = \frac{2d}{d+1}$:
  * $d = 2$: $\eta = 4/3 = 1.33333$. $(4/3)^{1/3} \approx 1.1006424$.
    $c_{\mathrm{2\text{-}MNFS}} = 1.1006424 \times 1.836133 = 2.02092 > 1.9230$.
  * $d = 3$: $\eta = 3/2 = 1.50000$. $(3/2)^{1/3} \approx 1.1447142$.
    $c_{\mathrm{2\text{-}MNFS}} = 1.1447142 \times 1.836133 = 2.10185 > 1.9230$.
  * $d \to \infty$: $\eta \to 2$. $2^{1/3} \approx 1.2599210$.
    $c_{\mathrm{2\text{-}MNFS}} = 1.2599210 \times 1.836133 = 2.31338$.

## 3. Check `RSA-2048` & `MODP-2048` Concrete Norm & Bit-Op Calculations
Let $N \approx 2^{2048}$:
- $\ln N = 2048 \ln 2 \approx 2048 \times 0.69314718 = 1419.5654$.
- $\ln\ln N \approx \ln(1419.5654) \approx 7.258106$.
- $(\ln N)^{1/3} \approx 11.23876$.
- $(\ln\ln N)^{2/3} \approx (7.258106)^{2/3} = (52.6801)^{1/3} \approx 3.74871$.
- $L^{1/3} = (\ln N)^{1/3} (\ln\ln N)^{2/3} \approx 11.23876 \times 3.74871 \approx 42.1309$.
- $L_3(2048) \log_2 e = 42.1309 / 0.69314718 \approx 60.782$. (Branch 35 table has $116.9 / 1.9230 = 60.79$; exact match!)
- Leading bit-op exponents at $n = 2048$:
  * `GNFS` ($1.9230$): $1.9230 \times 60.782 = 116.88 \approx 116.9$ bits.
  * `MNFS` ($1.9019$): $1.9019 \times 60.782 = 115.60 \approx 115.6$ bits.
  * Hypothetical balanced `2-MNFS` ($1.8361$): $1.8361 \times 60.782 = 111.60 \approx 111.6$ bits (saves $5.3$ bits over `GNFS`, $4.0$ bits over `MNFS`).

Now compute **concrete finite-$D$ smoothness bit-cost** at $n = 2048$ (comparing `GNFS` $(1, 6)$, Montgomery $(2, 2)$, Primal-LLL $(2, 3)$, and `GJL` $(4, 3)$ for `MODP-2048`)!
In NFS with total norm product bit-length $S = \log_2(|F_1(a,b)| \cdot |F_2(a,b)|)$ and factor-base bound $B = 2^\beta$ (with sieve area $A^2 = 2^{2\beta}$, so $\log_2 A = \beta$, and runtime $2^{2\beta}$):
Relation balance under Dickman-$\rho$ on the two sides:
Let $S_1 = \log_2 |F_1|$, $S_2 = \log_2 |F_2|$, $u_1 = S_1 / \beta$, $u_2 = S_2 / \beta$.
Smoothness probability is $u_1^{-u_1} u_2^{-u_2} = 2^{-(u_1 \log_2 u_1 + u_2 \log_2 u_2)}$.
We need $A^2 \cdot P_{\mathrm{smooth}} \ge B \iff 2\beta - (u_1 \log_2 u_1 + u_2 \log_2 u_2) \ge \beta \iff u_1 \log_2 u_1 + u_2 \log_2 u_2 \le \beta$!
Check how well this concrete finite-$n$ formula reproduces `RSA-2048`!
Let's test **`GNFS` $(1, 6)$** (base-$m$, unskewed):
- $S_1 = \frac{2048}{6} + \beta = 341.33 + \beta$.
- $S_2 = \frac{2048}{6} + 6\beta = 341.33 + 6\beta$.
- Try $\beta = 60$:
  * $S_1 = 401.33 \implies u_1 = 6.689 \implies u_1 \log_2 u_1 = 6.689 \times 2.7418 = 18.34$.
  * $S_2 = 701.33 \implies u_2 = 11.689 \implies u_2 \log_2 u_2 = 11.689 \times 3.5471 = 41.46$.
  * Sum: $18.34 + 41.46 = 59.80 \approx 60 = \beta$!!
  * Runtime: $2\beta = \mathbf{120.0}$ bits! (Super close to $116.9$ — the difference is just the asymptotic $\ln u \approx \frac{1}{3}\ln\ln N$ vs actual $\ln u$!)
  Let's also test **`GNFS` $(1, 5)$**:
- $S_1 = 409.6 + \beta$, $S_2 = 409.6 + 5\beta$.
- Try $\beta = 61$:
  * $S_1 = 470.6 \implies u_1 = 7.715 \implies u_1 \log_2 u_1 = 7.715 \times 2.9477 = 22.74$.
  * $S_2 = 714.6 \implies u_2 = 11.715 \implies u_2 \log_2 u_2 = 11.715 \times 3.5503 = 41.59$.
  * Sum: $22.74 + 41.59 = 64.33 > 61$.
- Try $\beta = 62.5$:
  * $S_1 = 472.1 \implies u_1 = 7.554 \implies u_1 \log_2 u_1 = 7.554 \times 2.9172 = 22.04$.
  * $S_2 = 722.1 \implies u_2 = 11.554 \implies u_2 \log_2 u_2 = 11.554 \times 3.5303 = 40.79$.
  * Sum: $22.04 + 40.79 = 62.83 \approx 62.5$. Runtime: $2\beta \approx 125.2$ bits.
  So $(1, 6)$ beats $(1, 5)$ by ~$5$ bits at 2048b! (Matches practice: `RSA-2048` uses $d = 6$!)

Now test **Montgomery $(2, 2)$** at `RSA-2048`:
- $S_1 = S_2 = \frac{2048}{4} + 2\beta = 512 + 2\beta$.
- Try $\beta = 67$:
  * $S_1 = S_2 = 646 \implies u_1 = u_2 = 646 / 67 = 9.642 \implies u_1 \log_2 u_1 = 9.642 \times 3.2693 = 31.52$.
  * Sum: $2 \times 31.52 = 63.04 < 67$.
- Try $\beta = 65.5$:
  * $S_1 = S_2 = 643 \implies u = 643 / 65.5 = 9.817 \implies u \log_2 u = 9.817 \times 3.2953 = 32.35$.
  * Sum: $2 \times 32.35 = 64.70 \approx 65.5$.
- Try $\beta = 65.1$:
  * $S_1 = S_2 = 642.2 \implies u = 642.2 / 65.1 = 9.865 \implies u \log_2 u = 9.865 \times 3.3023 = 32.58$.
  * Sum: $2 \times 32.58 = 65.15 \approx 65.1$.
  * Runtime: $2\beta = \mathbf{130.2}$ bits! (10.2 bits WORSE than `GNFS` $(1, 6)$!)

Now test **Constructive Primal-LLL $(2, 3)$** ($\eta_1 = \eta_2 = 1.25$, $\|f_1\|_\infty = \|f_2\|_\infty = N^{1/4}$!) at `RSA-2048`:
- $S_1 = 512 + 2\beta$, $S_2 = 512 + 3\beta$ (strictly worse than Montgomery $(2,2)$ at 2048b because $S_2$ has $+3\beta$ instead of $+2\beta$ with the same $512$-bit height!).
- At $\beta = 67.5$: $S_1 = 647$ ($u_1 = 9.585 \implies 31.26$), $S_2 = 714.5$ ($u_2 = 10.585 \implies 36.03$), sum $= 67.29 \approx 67.5 \implies 2\beta = \mathbf{135.0}$ bits!

Now test **Hypothetical Balanced $(3, 3)$** ($\eta_1 = \eta_2 = 1$, $\|f_1\|_\infty = \|f_2\|_\infty = N^{1/6}$) at `RSA-2048` ($V = 1$):
- $S_1 = S_2 = \frac{2048}{6} + 3\beta = 341.33 + 3\beta$.
- Try $\beta = 57$:
  * $S_1 = S_2 = 512.33 \implies u = 512.33 / 57 = 8.988 \implies u \log_2 u = 8.988 \times 3.1680 = 28.47$.
  * Sum: $2 \times 28.47 = 56.95 \approx 57.0$!
  * Runtime ($V = 1$): $2\beta = \mathbf{114.0}$ bits! (Saves $6.0$ bits over unskewed `GNFS` $(1, 6)$ even at $V = 1$, because balanced $u_1 = u_2 = 8.99$ minimizes the convex function $u_1 \log_2 u_1 + u_2 \log_2 u_2$, AND $D = 6$ vs $D = 7$ saves $\beta$ bits!)

Now test **`GJL` $(4, 3)$** (**CONSTRUCTIVE for prime `MODP-2048` ONLY!** $\|f_1\|_\infty = O(1), \|f_2\|_\infty = p^{1/4}$, $V = 1$):
- $S_1 = 4\beta$ (degree $4$, $O(1)$ coeffs!), $S_2 = \frac{2048}{4} + 3\beta = 512 + 3\beta$ (degree $3$, height $p^{1/4}$).
- Try $\beta = 54$:
  * $S_1 = 216 \implies u_1 = 4.000 \implies u_1 \log_2 u_1 = 4 \times 2 = 8.00$.
  * $S_2 = 512 + 162 = 674 \implies u_2 = 674 / 54 = 12.481 \implies u_2 \log_2 u_2 = 12.481 \times 3.6417 = 45.45$.
  * Sum: $8.00 + 45.45 = 53.45 \approx 54$.
- Try $\beta = 53.7$:
  * $S_1 = 214.8 \implies u_1 = 4.000 \implies 8.00$.
  * $S_2 = 512 + 161.1 = 673.1 \implies u_2 = 12.534 \implies u_2 \log_2 u_2 = 12.534 \times 3.6478 = 45.72$.
  * Sum: $8.00 + 45.72 = 53.72 \approx 53.7$!!
  * Runtime ($V = 1$): $2\beta = \mathbf{107.4}$ bits!!
- WAIT A SECOND!! CHECK **`GJL` $(5, 4)$** at `MODP-2048` too!
  * $S_1 = 5\beta$, $S_2 = \frac{2048}{5} + 4\beta = 409.6 + 4\beta$.
  * Try $\beta = 53$:
    $S_1 = 265 \implies u_1 = 5.0 \implies 5 \log_2 5 = 5 \times 2.3219 = 11.61$.
    $S_2 = 409.6 + 212 = 621.6 \implies u_2 = 11.728 \implies 11.728 \times 3.5519 = 41.66$.
    Sum: $11.61 + 41.66 = 53.27 \approx 53.0$.
  * Try $\beta = 53.2$:
    $u_1 = 5.0 \implies 11.61$; $S_2 = 622.4 \implies u_2 = 11.699 \implies 41.51$; sum $= 53.12 \approx 53.2$!
  * Runtime ($V = 1$): $2\beta = \mathbf{106.4}$ bits!!
  * **13.6 bits faster than unskewed `GNFS` $(1, 6)$ ($120.0$ bits)** (and ~7–10 bits faster than Kleinjung-skewed `GNFS` $(1, 6)$ at `MODP-2048`) — purely from the finite-$D$ $\frac{2}{D+1}$ vs $\frac{2}{D-1}$ advantage of `GJL` on prime $p$!
  * Check **`GJL` $(3, 2)$** at `MODP-2048`:
    $S_1 = 3\beta$ ($u_1 = 3 \implies 3\log_2 3 = 4.755$), $S_2 = 682.67 + 2\beta$.
    At $\beta = 58.5$: $S_2 = 799.67 \implies u_2 = 13.67 \implies 13.67 \times 3.773 = 51.57$; sum $= 56.3 < 58.5$.
    At $\beta = 57.3$: $S_2 = 797.27 \implies u_2 = 13.914 \implies 13.914 \times 3.7985 = 52.85$; sum $= 57.61 \approx 57.3 \implies 2\beta = 114.6$ bits.
  So for `MODP-2048`, optimal `GJL` is $(5, 4)$ ($106.4$ bits) and $(4, 3)$ ($107.4$ bits), beating `GNFS` $(1, 6)$ ($120.0$ bits) by **$13.6$ bits** in the unskewed Dickman model!
  (Note: in practice, Kleinjung skewness shrinks `GNFS` $(1, 6)$ norms by ~$40\text{–}60$ bits, bringing `GNFS` to ~$114\text{–}116$ bits, so `GJL` $(4, 3)/(5, 4)$ still saves ~$8\text{–}10$ bits at `MODP-2048`, while asymptotically both converge to $c = 1.9230$ at $V=1$ and $c = 1.9019$ in `MNFS`!)

## 4. Check Red-Team Items
- Did we verify the Bézout matrix formula for $d = 3$? YES, tested on 3 explicit polynomial pairs ($x^3-1, x^3-2$; $x^3+x, x^2+1$; $x^3+1, x^2+1$), exact match up to overall sign $\det B = -\mathrm{Res}$.
- Did we verify the skewness-cancellation identity $\sum_{j=0}^{d_2-d_1} (j - \frac{d_2-d_1}{2}) = 0$? YES, the indices $0, 1, \dots, k$ are symmetric around $k/2$, so their sum minus $(k+1)(k/2)$ is identically $0$.
- Did we verify the $\theta > 1/2$ algebraic identity $P(\theta, y) - P(1/2, y) = \frac{4\delta^2 y(1-y)}{1-2\delta}$?
  Let's re-verify by hand!
  $\theta = \frac{1}{2} + \delta$, $1 - \theta = \frac{1-2\delta}{2}$, $2(1-\theta) = 1 - 2\delta$.
  $P(\theta, y) = \left(2(1-y) + \frac{y}{1-2\delta}\right)\left(\frac{2-y}{2} - \delta y\right)$.
  Note $2(1-y) + \frac{y}{1-2\delta} = (2-y) - y + \frac{y}{1-2\delta} = (2-y) + \frac{2\delta y}{1-2\delta}$.
  Multiply:
  $= \frac{(2-y)^2}{2} - \delta y(2-y) + \frac{\delta y(2-y)}{1-2\delta} - \frac{2\delta^2 y^2}{1-2\delta}$
  $= \frac{(2-y)^2}{2} + \delta y(2-y)\left(\frac{1}{1-2\delta} - 1\right) - \frac{2\delta^2 y^2}{1-2\delta}$
  $= \frac{(2-y)^2}{2} + \frac{2\delta^2 y(2-y) - 2\delta^2 y^2}{1-2\delta}$
  $= \frac{(2-y)^2}{2} + \frac{2\delta^2 y(2 - 2y)}{1-2\delta} = \frac{(2-y)^2}{2} + \frac{4\delta^2 y(1-y)}{1-2\delta}$.
  100% EXACT!
- Did we check the exact finite-$D$ floor $\eta_1 + \eta_2 \ge \frac{2D}{D+1}$?
  Hadamard: $\frac{d_2}{D}\eta_1 + \frac{d_1}{D}\eta_2 \ge 1 - o_N(1)$.
  Wigert: $\frac{d_1+1}{D}\eta_1 + \frac{d_2+1}{D}\eta_2 \ge 1 - o_N(1)$.
  Sum: $\frac{D+1}{D}(\eta_1 + \eta_2) \ge 2 - o_N(1) \implies \eta_1 + \eta_2 \ge \frac{2D}{D+1} - o_N(1)$.
  At $D = 5$ (`GJL` $(3, 2)$): $\frac{10}{6} = \frac{5}{3}$, achieved!
  At $D = 7$ (`GJL` $(4, 3)$): $\frac{14}{8} = \frac{7}{4}$, achieved!
  At $D = 9$ (`GJL` $(5, 4)$): $\frac{18}{10} = \frac{9}{5}$, achieved!
  100% EXACT!
