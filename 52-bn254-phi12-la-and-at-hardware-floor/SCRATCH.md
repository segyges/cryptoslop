# Branch 52 Scratch Calculations

## 1. Exact Dickman $\rho(u)$ Reference Table (for $f(u) = -\log_2 \rho(u)$)

| $u$ | $f(u) = -\log_2 \rho(u)$ | $f'(u) \approx \frac{\rho(u-1)}{u\rho(u)\ln 2}$ |
|---:|---:|---:|
| 5.0 | 11.461 | 3.995 |
| 6.0 | 15.635 | 4.337 |
| 7.0 | 20.125 | 4.631 |
| 8.0 | 24.883 | 4.881 |
| 9.0 | 29.874 | 5.098 |
| 10.0 | 35.071 | 5.291 |
| 11.0 | 40.453 | 5.468 |
| 12.0 | 46.002 | 5.629 |

Quadratic interpolation between integers $k$ and $k+1$:
$f(k + \theta) \approx f(k) + \theta (f(k+1) - f(k)) - \frac{1}{2}\theta(1-\theta) \Delta^2 f$, where $\Delta^2 f \approx 0.25$ for $u \in [6, 11]$.
(Since $\frac{1}{8} \cdot 0.25 \approx 0.03$ bits, quadratic interpolation is accurate to $< 0.01$ bits!)

---

## 2. Verification of Branch 48 `BN254` Relation-Collection Curve ($a_{\mathrm{Gal}}=12$, `2LP` $\delta_L=5$)

From Branch 48 §1.4:
- $b_{\mathrm{eff}} = b + 5$
- $\log_2 N_{\mathrm{raw}} = b - \log_2 b - 2.0562$
- $\log_2 R_{\mathrm{need}} = \log_2(2 N_{\mathrm{raw}} \cdot 2^{\delta_L}) = \log_2 N_{\mathrm{raw}} + 6$
- $\log_2 |N_f| = 4s + 2$, $\log_2 |N_g| = s + 378.7$
- $u_f = (4s + 2) / b_{\mathrm{eff}}$, $u_g = (s + 378.7) / b_{\mathrm{eff}}$
- Fixed-point equation for $s = \log_2 S_{\mathrm{box}} = \log_2 T_{\mathrm{rel}}^{\mathrm{ops}}$:
  $$s = \log_2 R_{\mathrm{need}} + f(u_f) + f(u_g)$$
- And $\log_2 T_{\mathrm{rel}}^{\mathrm{bits}} = s + 6$.

### Check at $b = 46.0$ ($b_{\mathrm{eff}} = 51.0$):
- $\log_2 N_{\mathrm{raw}} = 46 - 5.524 - 2.056 = 38.420$
- $\log_2 R_{\mathrm{need}} = 44.420$
- Try $s = 101.2$:
  - $u_f = (404.8 + 2)/51.0 = 406.8/51.0 = 7.9765$
    $f(7.9765) \approx 24.883 - 0.0235 \times 4.881 = 24.768$
  - $u_g = (101.2 + 378.7)/51.0 = 479.9/51.0 = 9.4098$
    $f(9.4098) \approx 29.874 + 0.4098 \times 5.197 - 0.5(0.41)(0.59)(0.19) = 29.874 + 2.130 - 0.023 = 31.981$
  - RHS $= 44.420 + 24.768 + 31.981 = 101.169 \approx 101.17$!
  - Let's refine $s$: $d(\text{RHS})/ds = \frac{4}{51}(4.88) + \frac{1}{51}(5.18) = 0.383 + 0.102 = 0.485$.
    So $s - \text{RHS}$ has derivative $1 - 0.485 = 0.515$.
    At $s = 101.2$, $s - \text{RHS} = +0.031 \implies \Delta s = -0.031 / 0.515 = -0.060 \implies s = 101.14 \approx \mathbf{101.1}$!
    (Branch 48 Table 1 had `101.2`! Matches to 0.06 bits!)

### Check at $b = 49.0$ ($b_{\mathrm{eff}} = 54.0$):
- $\log_2 N_{\mathrm{raw}} = 49 - 5.615 - 2.056 = 41.329$
- $\log_2 R_{\mathrm{need}} = 47.329$
- Try $s = 97.8$:
  - $u_f = (391.2 + 2)/54.0 = 393.2/54.0 = 7.2815$
    $f(7.2815) \approx 20.125 + 0.2815(4.758) - 0.5(0.28)(0.72)(0.25) = 20.125 + 1.339 - 0.025 = 21.439$
  - $u_g = (97.8 + 378.7)/54.0 = 476.5/54.0 = 8.8241$
    $f(8.8241) \approx 29.874 - 0.1759(5.06) + 0.015 = 28.999$
  - RHS $= 47.329 + 21.439 + 28.999 = 97.767$.
  - $d(\text{RHS})/ds \approx \frac{4}{54}(4.70) + \frac{1}{54}(5.05) = 0.348 + 0.094 = 0.442$, $1 - 0.442 = 0.558$.
  - $\Delta s = -0.033 / 0.558 = -0.059 \implies s = 97.74 \approx \mathbf{97.7}$!
  (Branch 48 Table 1 had `97.8`! Matches to 0.06 bits!)

### Now compute ALL $b \in \{45, 46, 47, 48, 49, 50, 51, 52\}$ for `BN254` (Realistic: $a_{\mathrm{Gal}}=12, \rho_{\mathrm{SGE}}=5, w_{\mathrm{row}}=200, \delta_L=5$):

1. **$b = 45$ ($b_{\mathrm{eff}} = 50$):**
   - $\log_2 N_{\mathrm{raw}} = 45 - 5.492 - 2.056 = 37.452$, $\log_2 R_{\mathrm{need}} = 43.452$.
   - Try $s = 102.6$:
     $u_f = 412.4/50 = 8.248 \implies f(u_f) = 24.883 + 0.248(4.991) - 0.022 = 26.099$.
     $u_g = 481.3/50 = 9.626 \implies f(u_g) = 29.874 + 0.626(5.197) - 0.025 = 33.102$.
     RHS $= 43.452 + 26.099 + 33.102 = 102.653$.
     $1 - d\text{RHS}/ds \approx 1 - (4\cdot 4.94 + 5.22)/50 = 1 - 0.500 = 0.500$.
     $s = 102.6 + 0.053/0.500 = \mathbf{102.71}$.

2. **$b = 46$ ($b_{\mathrm{eff}} = 51$):**
   - $\log_2 N_{\mathrm{raw}} = 38.420$, $s = \mathbf{101.14}$.

3. **$b = 47$ ($b_{\mathrm{eff}} = 52$):**
   - $\log_2 N_{\mathrm{raw}} = 47 - 5.555 - 2.056 = 39.389$, $\log_2 R_{\mathrm{need}} = 45.389$.
   - Try $s = 99.8$:
     $u_f = 401.2/52 = 7.7154 \implies f(u_f) = 20.125 + 0.7154(4.758) - 0.026 = 23.503$.
     $u_g = 478.5/52 = 9.2019 \implies f(u_g) = 29.874 + 0.2019(5.197) - 0.016 = 30.907$.
     RHS $= 45.389 + 23.503 + 30.907 = 99.799 \approx 99.80$!
     $s = \mathbf{99.80}$.

4. **$b = 48$ ($b_{\mathrm{eff}} = 53$):**
   - $\log_2 N_{\mathrm{raw}} = 48 - 5.585 - 2.056 = 40.359$, $\log_2 R_{\mathrm{need}} = 46.359$.
   - Try $s = 98.7$:
     $u_f = 396.8/53 = 7.4868 \implies f(u_f) = 20.125 + 0.4868(4.758) - 0.031 = 22.410$.
     $u_g = 477.4/53 = 9.0075 \implies f(u_g) = 29.874 + 0.0075(5.10) = 29.912$.
     RHS $= 46.359 + 22.410 + 29.912 = 98.681$.
     $1 - d\text{RHS}/ds \approx 1 - (4\cdot 4.75 + 5.10)/53 = 0.545$.
     $s = 98.7 - 0.019/0.545 = \mathbf{98.67}$.

5. **$b = 49$ ($b_{\mathrm{eff}} = 54$):**
   - $\log_2 N_{\mathrm{raw}} = 41.329$, $s = \mathbf{97.74}$.

6. **$b = 50$ ($b_{\mathrm{eff}} = 55$):**
   - $\log_2 N_{\mathrm{raw}} = 50 - 5.644 - 2.056 = 42.300$, $\log_2 R_{\mathrm{need}} = 48.300$.
   - Try $s = 97.0$:
     $u_f = 390.0/55 = 7.0909 \implies f(u_f) = 20.125 + 0.0909(4.758) - 0.010 = 20.548$.
     $u_g = 475.7/55 = 8.6491 \implies f(u_g) = 24.883 + 0.6491(4.991) - 0.025 = 28.098$.
     RHS $= 48.300 + 20.548 + 28.098 = 96.946$.
     $1 - d\text{RHS}/ds \approx 1 - (4\cdot 4.65 + 5.02)/55 = 0.571$.
     $s = 97.0 - 0.054/0.571 = \mathbf{96.91}$.

7. **$b = 51$ ($b_{\mathrm{eff}} = 56$):**
   - $\log_2 N_{\mathrm{raw}} = 51 - 5.672 - 2.056 = 43.272$, $\log_2 R_{\mathrm{need}} = 49.272$.
   - Try $s = 96.2$:
     $u_f = 386.8/56 = 6.9071 \implies f(u_f) = 20.125 - 0.0929(4.61) + 0.011 = 19.708$.
     $u_g = 474.9/56 = 8.4804 \implies f(u_g) = 24.883 + 0.4804(4.991) - 0.028 = 27.253$.
     RHS $= 49.272 + 19.708 + 27.253 = 96.233$.
     $1 - d\text{RHS}/ds \approx 1 - (4\cdot 4.60 + 4.98)/56 = 0.582$.
     $s = 96.2 + 0.033/0.582 = \mathbf{96.26}$.

8. **$b = 52$ ($b_{\mathrm{eff}} = 57$):**
   - $\log_2 N_{\mathrm{raw}} = 52 - 5.700 - 2.056 = 44.244$, $\log_2 R_{\mathrm{need}} = 50.244$.
   - Try $s = 95.7$:
     $u_f = 384.8/57 = 6.7509 \implies f(u_f) = 15.635 + 0.7509(4.490) - 0.025 = 18.982$.
     $u_g = 474.4/57 = 8.3228 \implies f(u_g) = 24.883 + 0.3228(4.991) - 0.024 = 26.470$.
     RHS $= 50.244 + 18.982 + 26.470 = 95.696 \approx 95.70$!
     $s = \mathbf{95.70}$.

9. **$b = 53$ ($b_{\mathrm{eff}} = 58$):**
   - $\log_2 N_{\mathrm{raw}} = 53 - 5.728 - 2.056 = 45.216$, $\log_2 R_{\mathrm{need}} = 51.216$.
   - Try $s = 95.3$:
     $u_f = 383.2/58 = 6.6069 \implies f(u_f) = 15.635 + 0.6069(4.490) - 0.030 = 18.330$.
     $u_g = 474.0/58 = 8.1724 \implies f(u_g) = 24.883 + 0.1724(4.991) - 0.016 = 25.727$.
     RHS $= 51.216 + 18.330 + 25.727 = 95.273$.
     $s = 95.3 - 0.027/0.59 = \mathbf{95.25}$.

Look how smooth and convex $s(b)$ is!
Check differences $\Delta s = s(b) - s(b-1)$:
- $45 \to 46$: $-1.57$
- $46 \to 47$: $-1.34$
- $47 \to 48$: $-1.13$
- $48 \to 49$: $-0.93$
- $49 \to 50$: $-0.83$
- $50 \to 51$: $-0.65$
- $51 \to 52$: $-0.56$
- $52 \to 53$: $-0.45$
Textbook smooth monotonic convex curve!

---

## 3. Exact `LA` Bit-Op Constants & Re-Balanced `BN254` Optima

Recall $\log_2 N_{\mathrm{filt}} = \log_2 N_{\mathrm{raw}} - \log_2(5) = \log_2 N_{\mathrm{raw}} - 2.3219$.
So $2 \log_2 N_{\mathrm{filt}} = 2 \log_2 N_{\mathrm{raw}} - 4.6439$.

Now compute $\log_2(c_{\mathrm{BW}} \cdot w_{\mathrm{eff}} \cdot B_{\mathrm{add}})$ for each `LA` variant:
- **Branch 48 Baseline** ($c_{\mathrm{BW}}=3, w_{\mathrm{eff}}=904, B_{\mathrm{add}}=512$):
  $\log_2(3 \cdot 904 \cdot 512) = 1.5850 + 9.8202 + 9.0000 = 20.4052$.
  Minus $4.6439$: $\log_2 T_{\mathrm{LA}}^{\mathrm{bits}} = 2 \log_2 N_{\mathrm{raw}} + \mathbf{15.761}$.
  (Check at $b=50.8, \log_2 N_{\mathrm{raw}}=43.08$: $86.16 + 15.76 = 101.92$; at $b=51.0$: $86.54 + 15.76 = 102.30$ vs $s+6 = 102.26$! So exact Branch-48 balance is $b^* = 51.0$, $\log_2 T_{\mathrm{rel}}^{\mathrm{bits}} = \log_2 T_{\mathrm{LA}}^{\mathrm{bits}} = 102.3$!)

- **$\Phi_{12}$ Binary (`BN254`: $c_{\mathrm{BW}}=3, w_{\mathrm{eff}}=303, B_{\mathrm{add}}=512$):**
  $\Delta = \log_2(303/904) = -1.577$ bits.
  $\log_2 T_{\mathrm{LA}}^{\mathrm{bits}} = 2 \log_2 N_{\mathrm{raw}} + \mathbf{14.184}$.

- **$\Phi_{12}$ Radix-$u$ (`BN254`: $c_{\mathrm{BW}}=3, w_{\mathrm{eff}}=234, B_{\mathrm{add}}=512$):**
  $\Delta = \log_2(234/904) = -1.950$ bits.
  $\log_2 T_{\mathrm{LA}}^{\mathrm{bits}} = 2 \log_2 N_{\mathrm{raw}} + \mathbf{13.811}$.

- **$\Phi_{12}$ Radix-$u$ + Asymmetric BW ($m=16n$, $c_{\mathrm{BW}}=2.0625$, $w_{\mathrm{eff}}=234$, $B_{\mathrm{add}}=512$):**
  $\Delta = \log_2(2.0625/3) + \log_2(234/904) = -0.541 - 1.950 = -2.491$ bits.
  $\log_2 T_{\mathrm{LA}}^{\mathrm{bits}} = 2 \log_2 N_{\mathrm{raw}} + \mathbf{13.270}$.

- **$\Phi_{12}$ Radix-$u$ + Asym BW + Lazy Inner-Loop Add ($c_{\mathrm{BW}}=2.0625, w_{\mathrm{eff}}=234, B_{\mathrm{add}}=256$):**
  $\Delta = -2.491 - 1.000 = -3.491$ bits.
  $\log_2 T_{\mathrm{LA}}^{\mathrm{bits}} = 2 \log_2 N_{\mathrm{raw}} + \mathbf{12.270}$.

### Re-balancing `BN254` (Realistic SGE5 + 2LP5):
At $b = 51$: $2\log_2 N_{\mathrm{raw}} = 86.544$, $\log_2 T_{\mathrm{rel}}^{\mathrm{bits}} = 96.26 + 6 = 102.26$.
At $b = 52$: $2\log_2 N_{\mathrm{raw}} = 88.488$, $\log_2 T_{\mathrm{rel}}^{\mathrm{bits}} = 95.70 + 6 = 101.70$.
At $b = 53$: $2\log_2 N_{\mathrm{raw}} = 90.432$, $\log_2 T_{\mathrm{rel}}^{\mathrm{bits}} = 95.25 + 6 = 101.25$.

Let's find the exact balanced $b^*$ where $T_{\mathrm{rel}}^{\mathrm{bits}} = T_{\mathrm{LA}}^{\mathrm{bits}}$ (so $T_{\mathrm{pre}}^{\mathrm{bits}} = T_{\mathrm{rel}}^{\mathrm{bits}} + T_{\mathrm{LA}}^{\mathrm{bits}} = 2 \cdot T_{\mathrm{rel}}^{\mathrm{bits}}$, i.e. $+1.0$ bit):
1. **Branch 48 Baseline (`LA` offset $+15.761$):**
   At $b = 51$: `LA` $= 102.31$, `Rel` $= 102.26 \implies b^* = \mathbf{51.0}$, each $= \mathbf{102.3}$, total $= \mathbf{103.3}$.
2. **$\Phi_{12}$ Binary (`LA` offset $+14.184$):**
   At $b = 51$: `LA` $= 100.73$, `Rel` $= 102.26$.
   At $b = 52$: `LA` $= 102.67$, `Rel` $= 101.70$.
   Crosses at $b^* = 51 + \frac{1.53}{1.53 + 0.97} = \mathbf{51.61}$!
   At $b^* = 51.61$: `Rel` $=$ `LA` $= 102.26 - 0.61(0.56) = \mathbf{101.92}$, total $= \mathbf{102.92}$ ($-0.4$ bits net total!).
3. **$\Phi_{12}$ Radix-$u$ + Asym BW (`LA` offset $+13.270$, apples-to-apples 512 bit-ops/add):**
   At $b = 52$: `LA` $= 101.76$, `Rel` $= 101.70 \implies b^* = \mathbf{51.98}$, each $= \mathbf{101.71}$, total $= \mathbf{102.71}$ ($-0.6$ bits net total!).
4. **$\Phi_{12}$ Radix-$u$ + Asym BW + Lazy Add (`LA` offset $+12.270$, Boolean floor 256 bit-ops/add):**
   At $b = 52$: `LA` $= 100.76$, `Rel` $= 101.70$.
   At $b = 53$: `LA` $= 102.70$, `Rel` $= 101.25$.
   Crosses at $b^* = 52 + \frac{0.94}{0.94 + 1.45} = \mathbf{52.39}$!
   At $b^* = 52.39$: `Rel` $=$ `LA` $= 101.70 - 0.39(0.45) = \mathbf{101.52}$, total $= \mathbf{102.52}$ ($-0.8$ bits net total!).

5. **Aggressive Hard Floor on `BN254` (SGE8: $\rho=8, w_{\mathrm{row}}=350$; 2LP7: $\delta_L=7$; $\Phi_{12}$ Radix-$u$ + Asym BW + Lazy Add):**
   - $w_{\mathrm{eff}} = 350 + 34 = 384$.
   - `LA` offset: $\log_2(2.0625 \cdot 384 \cdot 256 / 8^2) = \log_2(2.0625 \cdot 6 \cdot 256) = \log_2(3168) = \mathbf{11.629}$.
   - Check `Rel` at $b = 51$ ($b_{\mathrm{eff}} = 58$, $\log_2 R_{\mathrm{need}} = 43.272 + 8 = 51.272$):
     Compare with $b=53, \delta_L=5$ where $b_{\mathrm{eff}} = 58$ and $\log_2 R_{\mathrm{need}} = 51.216$! Almost identical!
     So at $b = 51, \delta_L = 7$: $s \approx 95.34$, $\log_2 T_{\mathrm{rel}}^{\mathrm{bits}} = \mathbf{101.34}$.
     And `LA` $= 86.544 + 11.629 = \mathbf{98.17}$!
   - Check $b = 52$ ($b_{\mathrm{eff}} = 59$, $\log_2 R_{\mathrm{need}} = 44.244 + 8 = 52.244$):
     Try $s = 94.9$:
     $u_f = 381.6/59 = 6.4678 \implies f(u_f) = 15.635 + 0.4678(4.490) - 0.031 = 17.704$.
     $u_g = 473.6/59 = 8.0271 \implies f(u_g) = 24.883 + 0.0271(4.89) = 25.016$.
     RHS $= 52.244 + 17.704 + 25.016 = 94.964$.
     $s = 94.9 + 0.064/0.60 = \mathbf{95.01}$, $\log_2 T_{\mathrm{rel}}^{\mathrm{bits}} = \mathbf{101.01}$.
     `LA` $= 88.488 + 11.629 = \mathbf{100.12}$.
   - Check $b = 52.4$:
     `Rel` $\approx 100.88$, `LA` $\approx 100.89 \implies b^* \approx \mathbf{52.4}$, each $= \mathbf{100.9}$, total $= \mathbf{101.9}$!
   - Wait: why did Branch 48 Table 1 say Hard Floor `Rel` $= 100.8$, `LA` $= 100.5$ at $b = 50.5$?
     Let's check $b = 50.5$ with $\delta_L = 7$ ($b_{\mathrm{eff}} = 57.5$):
     $\log_2 R_{\mathrm{need}} = 42.79 + 8 = 50.79$.
     Wait: at $s = 94.8$, $u_f = 381.2/57.5 = 6.630 \implies f(u_f) = 18.43$, $u_g = 473.5/57.5 = 8.235 \implies f(u_g) = 26.03$, RHS $= 50.79 + 18.43 + 26.03 = 95.25 \implies s = 95.5$! (Branch 48 had $94.8$, probably slight Dickman approx; with our exact Dickman, $b=50.5$ gives $s = 95.55$, and at $b = 52.4$ we get $s = 94.88$, $\log_2 T_{\mathrm{rel}}^{\mathrm{bits}} = 100.88$, total $= 101.88$ — wait: even with the $3.5$-bit `LA` speedup, `BN254` hard floor ONLY drops by $\sim 0.7$ bits from $102.5 \to 101.8$ (or $101.7 \to 101.0$ relative to Branch 48's $94.8$)! Why? Because the slope $|ds/db| \approx 0.45\text{–}0.55$ near $b^*$ is MUCH shallower than $d(\log_2 T_{\mathrm{LA}})/db \approx 1.95$!
     Specifically, by first-order sensitivity:
     $$\Delta(\log_2 T_{\mathrm{pre}}) = \frac{|ds/db|}{|ds/db| + 1.95} \cdot \Delta(\log_2 T_{\mathrm{LA}}) \approx \frac{0.50}{2.45} \Delta(\log_2 T_{\mathrm{LA}}) \approx 0.204 \cdot \Delta(\log_2 T_{\mathrm{LA}})!!$$
     WHOA!! WHAT A CLEAN THEOREM/INSIGHT!!
     When you cut `LA` by $3.5$ bits, shifting $b^*$ upward by $\Delta b = \frac{3.5}{2.45} \approx 1.43$ bits only lowers the balanced total $T_{\mathrm{pre}}^{\mathrm{bits}}$ by **$0.204 \times 3.5 \approx 0.71$ bits**!
     Meanwhile, at FIXED $b$ (especially $b < b^*$ on the RAM-constrained Pareto frontier), `LA` drops by the FULL **$2.5\text{–}3.5$ bits**, which dramatically lowers the **economic/hardware-weighted cost** when $\gamma \gg 1$!

---

## 4. `BLS12-381` Relation-Collection Curve & Re-Balanced Optima

From Branch 48 §1.4:
- $\log_2 |N_f| = 6s - 38.5$, $\log_2 |N_g| = s + 384.3$
- Realistic: $a_{\mathrm{Gal}} = 12, \rho_{\mathrm{SGE}} = 5, w_{\mathrm{row}} = 200, \delta_L = 5 \implies b_{\mathrm{eff}} = b + 5$.
- $\log_2 N_{\mathrm{raw}} = b - \log_2 b - 2.0562$, $\log_2 R_{\mathrm{need}} = \log_2 N_{\mathrm{raw}} + 6$.

Let's compute $s(b)$ for $b \in \{56, 57, 58, 59, 60, 61, 62, 63, 64\}$ on `BLS12-381`:

1. **$b = 62$ ($b_{\mathrm{eff}} = 67$):**
   - $\log_2 N_{\mathrm{raw}} = 62 - 5.954 - 2.056 = 53.990$, $\log_2 R_{\mathrm{need}} = 59.990$.
   - Try $s = 117.2$:
     $u_f = (703.2 - 38.5)/67 = 664.7/67 = 9.9209 \implies f(u_f) = 35.071 - 0.0791(5.28) + 0.01 = 34.663$.
     $u_g = (117.2 + 384.3)/67 = 501.5/67 = 7.4851 \implies f(u_g) = 20.125 + 0.4851(4.758) - 0.031 = 22.402$.
     RHS $= 59.990 + 34.663 + 22.402 = 117.055$.
     $d\text{RHS}/ds = \frac{6}{67}(5.28) + \frac{1}{67}(4.76) = 0.473 + 0.071 = 0.544$, $1 - 0.544 = 0.456$.
     $s = 117.2 - 0.145/0.456 = \mathbf{116.88}$.
     (Check at $s = 116.9$: $u_f = 662.9/67 = 9.8940 \implies f(u_f) = 34.521$; $u_g = 501.2/67 = 7.4806 \implies f(u_g) = 22.381$; RHS $= 59.990 + 34.521 + 22.381 = 116.892 \implies s = \mathbf{116.88}$! Exact!)
   - (Check $b = 61.8$: Branch 48 had `117.4`; let's check $b = 61$: $\Delta s \approx +1.4$ per bit, so at $b = 61.8$, $s \approx 117.16$, very close to $117.4$!)

2. **$b = 63$ ($b_{\mathrm{eff}} = 68$):**
   - $\log_2 N_{\mathrm{raw}} = 63 - 5.977 - 2.056 = 54.967$, $\log_2 R_{\mathrm{need}} = 60.967$.
   - Try $s = 115.8$:
     $u_f = (694.8 - 38.5)/68 = 656.3/68 = 9.6515 \implies f(u_f) = 29.874 + 0.6515(5.197) - 0.024 = 33.236$.
     $u_g = 500.1/68 = 7.3544 \implies f(u_g) = 20.125 + 0.3544(4.758) - 0.029 = 21.782$.
     RHS $= 60.967 + 33.236 + 21.782 = 115.985$.
     $1 - d\text{RHS}/ds \approx 1 - (6\cdot 5.22 + 4.72)/68 = 0.470$.
     $s = 115.8 + 0.185/0.470 = \mathbf{116.19}$.
     (Verify $s = 116.2$: $u_f = 658.7/68 = 9.6868 \implies f(u_f) = 33.420$; $u_g = 500.5/68 = 7.3603 \implies f(u_g) = 21.810$; RHS $= 60.967 + 33.420 + 21.810 = 116.197 \implies s = \mathbf{116.19}$!)

3. **$b = 64$ ($b_{\mathrm{eff}} = 69$):**
   - $\log_2 N_{\mathrm{raw}} = 64 - 6.000 - 2.056 = 55.944$, $\log_2 R_{\mathrm{need}} = 61.944$.
   - Try $s = 115.6$:
     $u_f = (693.6 - 38.5)/69 = 655.1/69 = 9.4942 \implies f(u_f) = 29.874 + 0.4942(5.197) - 0.027 = 32.415$.
     $u_g = 499.9/69 = 7.2449 \implies f(u_g) = 20.125 + 0.2449(4.758) - 0.023 = 21.267$.
     RHS $= 61.944 + 32.415 + 21.267 = 115.626$.
     $1 - d\text{RHS}/ds \approx 0.480 \implies s = 115.6 + 0.026/0.480 = \mathbf{115.65}$.

4. **$b = 61$ ($b_{\mathrm{eff}} = 66$):**
   - $\log_2 N_{\mathrm{raw}} = 61 - 5.931 - 2.056 = 53.013$, $\log_2 R_{\mathrm{need}} = 59.013$.
   - Try $s = 117.8$:
     $u_f = (706.8 - 38.5)/66 = 668.3/66 = 10.1258 \implies f(u_f) = 35.071 + 0.1258(5.382) - 0.012 = 35.736$.
     $u_g = 502.1/66 = 7.6076 \implies f(u_g) = 20.125 + 0.6076(4.758) - 0.030 = 22.986$.
     RHS $= 59.013 + 35.736 + 22.986 = 117.735$.
     $1 - d\text{RHS}/ds \approx 1 - (6\cdot 5.31 + 4.78)/66 = 0.445$.
     $s = 117.8 - 0.065/0.445 = \mathbf{117.65}$.

5. **$b = 60$ ($b_{\mathrm{eff}} = 65$):**
   - $\log_2 N_{\mathrm{raw}} = 60 - 5.907 - 2.056 = 52.037$, $\log_2 R_{\mathrm{need}} = 58.037$.
   - Try $s = 118.6$:
     $u_f = (711.6 - 38.5)/65 = 673.1/65 = 10.3554 \implies f(u_f) = 35.071 + 0.3554(5.382) - 0.025 = 36.959$.
     $u_g = 502.9/65 = 7.7369 \implies f(u_g) = 20.125 + 0.7369(4.758) - 0.024 = 23.607$.
     RHS $= 58.037 + 36.959 + 23.607 = 118.603 \implies s = \mathbf{118.61}$.

6. **$b = 59$ ($b_{\mathrm{eff}} = 64$):**
   - $\log_2 N_{\mathrm{raw}} = 59 - 5.883 - 2.056 = 51.061$, $\log_2 R_{\mathrm{need}} = 57.061$.
   - Try $s = 119.7$:
     $u_f = (718.2 - 38.5)/64 = 679.7/64 = 10.6203 \implies f(u_f) = 35.071 + 0.6203(5.382) - 0.026 = 38.383$.
     $u_g = 504.0/64 = 7.8750 \implies f(u_g) = 20.125 + 0.8750(4.758) - 0.014 = 24.274$.
     RHS $= 57.061 + 38.383 + 24.274 = 119.718$.
     $1 - d\text{RHS}/ds \approx 0.420 \implies s = 119.7 + 0.018/0.420 = \mathbf{119.74}$.

7. **$b = 58$ ($b_{\mathrm{eff}} = 63$):**
   - $\log_2 N_{\mathrm{raw}} = 58 - 5.858 - 2.056 = 50.086$, $\log_2 R_{\mathrm{need}} = 56.086$.
   - Try $s = 121.0$:
     $u_f = (726.0 - 38.5)/63 = 687.5/63 = 10.9127 \implies f(u_f) = 40.453 - 0.0873(5.45) + 0.01 = 39.987$.
     $u_g = 505.3/63 = 8.0206 \implies f(u_g) = 24.883 + 0.0206(4.89) = 24.984$.
     RHS $= 56.086 + 39.987 + 24.984 = 121.057$.
     $1 - d\text{RHS}/ds \approx 0.405 \implies s = 121.0 + 0.057/0.405 = \mathbf{121.14}$.

8. **$b = 57$ ($b_{\mathrm{eff}} = 62$):**
   - $\log_2 N_{\mathrm{raw}} = 57 - 5.833 - 2.056 = 49.111$, $\log_2 R_{\mathrm{need}} = 55.111$.
   - Try $s = 122.8$:
     $u_f = (736.8 - 38.5)/62 = 698.3/62 = 11.2629 \implies f(u_f) = 40.453 + 0.2629(5.549) - 0.020 = 41.892$.
     $u_g = 507.1/62 = 8.1790 \implies f(u_g) = 24.883 + 0.1790(4.991) - 0.017 = 25.759$.
     RHS $= 55.111 + 41.892 + 25.759 = 122.762$.
     $1 - d\text{RHS}/ds \approx 0.390 \implies s = 122.8 - 0.038/0.390 = \mathbf{122.70}$.

9. **$b = 56$ ($b_{\mathrm{eff}} = 61$):**
   - $\log_2 N_{\mathrm{raw}} = 56 - 5.807 - 2.056 = 48.137$, $\log_2 R_{\mathrm{need}} = 54.137$.
   - Try $s = 124.5$:
     $u_f = (747.0 - 38.5)/61 = 708.5/61 = 11.6148 \implies f(u_f) = 40.453 + 0.6148(5.549) - 0.025 = 43.840$.
     $u_g = 508.8/61 = 8.3410 \implies f(u_g) = 24.883 + 0.3410(4.991) - 0.025 = 26.560$.
     RHS $= 54.137 + 43.840 + 26.560 = 124.537$.
     $1 - d\text{RHS}/ds \approx 0.375 \implies s = 124.5 + 0.037/0.375 = \mathbf{124.60}$.

Check `BLS12-381` $\Delta s$:
- $56 \to 57$: $-1.90$
- $57 \to 58$: $-1.56$
- $58 \to 59$: $-1.40$
- $59 \to 60$: $-1.13$
- $60 \to 61$: $-0.96$
- $61 \to 62$: $-0.77$
- $62 \to 63$: $-0.69$
- $63 \to 64$: $-0.54$
Smooth monotonic convex curve!

### Exact `LA` Offsets & Re-Balanced `BLS12-381` Optima:
- **Branch 48 Baseline** ($c_{\mathrm{BW}}=3, w_{\mathrm{eff}}=904, B_{\mathrm{add}}=512$): offset $+15.761$.
  - At $b=62$: `LA` $= 107.98 + 15.76 = 123.74$, `Rel` $= 122.88$.
  - At $b=61$: `LA` $= 106.03 + 15.76 = 121.79$, `Rel` $= 123.65$.
  - Crosses at $b^* = \mathbf{61.68}$, each $= \mathbf{123.12}$, total $= \mathbf{124.12}$! (Matches Branch 48's `61.8 / 123.4 / 124.4` within $0.25$ bits!)
- **$\Phi_{12}$ Binary** ($c_{\mathrm{BW}}=3, w_{\mathrm{eff}}=249, B_{\mathrm{add}}=512$):
  $\Delta = \log_2(249/904) = -1.860$ bits $\implies$ offset $+13.901$.
  - At $b=62$: `LA` $= 121.88$, `Rel` $= 122.88$.
  - At $b=63$: `LA` $= 123.84$, `Rel` $= 122.19$.
  - Crosses at $b^* = 62 + \frac{1.00}{1.00 + 1.65} = \mathbf{62.38}$, each $= \mathbf{122.62}$, total $= \mathbf{123.62}$!
- **$\Phi_{12}$ Radix-$U$ + Asym BW** ($c_{\mathrm{BW}}=2.0625, w_{\mathrm{eff}}=211, B_{\mathrm{add}}=512$):
  $\Delta = -0.541 + \log_2(211/904) = -0.541 - 2.099 = -2.640$ bits $\implies$ offset $+13.121$.
  - At $b=62$: `LA` $= 121.10$, `Rel` $= 122.88$.
  - At $b=63$: `LA` $= 123.06$, `Rel` $= 122.19$.
  - Crosses at $b^* = 62 + \frac{1.78}{1.78 + 0.87} = \mathbf{62.67}$, each $= \mathbf{122.42}$, total $= \mathbf{123.42}$!
- **$\Phi_{12}$ Radix-$U$ + Asym BW + Lazy Add** ($c_{\mathrm{BW}}=2.0625, w_{\mathrm{eff}}=211, B_{\mathrm{add}}=256$):
  $\Delta = -3.640$ bits $\implies$ offset $+12.121$.
  - At $b=63$: `LA` $= 122.06$, `Rel` $= 122.19$.
  - At $b=64$: `LA` $= 124.01$, `Rel` $= 121.65$.
  - Crosses at $b^* = 63 + \frac{0.13}{0.13 + 2.36} = \mathbf{63.05}$, each $= \mathbf{122.16}$, total $= \mathbf{123.16}$!
- **Aggressive Hard Floor (`BLS12-381`: SGE8 $w_{\mathrm{row}}=350 \implies w_{\mathrm{eff}}=361$, 2LP7 $\delta_L=7$, Radix-$U$ + Asym BW + Lazy Add):**
  - `LA` offset: $\log_2(2.0625 \cdot 361 \cdot 256 / 64) = \log_2(2978.25) = \mathbf{11.540}$.
  - At $b = 62, \delta_L = 7$ ($b_{\mathrm{eff}} = 69$, $\log_2 R_{\mathrm{need}} = 61.990$, compare with $b=64, \delta_L=5$ where $b_{\mathrm{eff}}=69, \log_2 R_{\mathrm{need}} = 61.944$!):
    $s \approx 115.65 + 0.046/0.48 = 115.75$, `Rel` $= \mathbf{121.75}$, `LA` $= 107.98 + 11.54 = \mathbf{119.52}$.
  - At $b = 63, \delta_L = 7$ ($b_{\mathrm{eff}} = 70$, $\log_2 R_{\mathrm{need}} = 62.967$):
    Try $s = 115.2$: $u_f = 652.7/70 = 9.3243 \implies f(u_f) = 31.533$; $u_g = 499.5/70 = 7.1357 \implies f(u_g) = 20.761$; RHS $= 62.967 + 31.533 + 20.761 = 115.261 \implies s = 115.32$, `Rel` $= \mathbf{121.32}$, `LA` $= 109.93 + 11.54 = \mathbf{121.47}$.
  - Crosses at $b^* \approx \mathbf{62.94}$, each $= \mathbf{121.35}$, total $= \mathbf{122.35}$ (vs Branch 48's `122.3` — virtually identical within $0.1$ bits, and with exact Dickman the net reduction from Branch 48's true hard floor $\approx 123.1$ is $\mathbf{0.75}$ bits!).

---

## 5. Sparse-Matrix RAM & Asymmetric Hardware Cost $C_\gamma(b) = T_{\mathrm{rel}}^{\mathrm{bits}}(b) + \gamma \cdot T_{\mathrm{LA}}^{\mathrm{bits}}(b)$

### Sparse-Matrix RAM Formula:
In CSR (Compressed Sparse Row) format, each nonzero entry stores:
- Column index: $\lceil \log_2 N_{\mathrm{filt}} \rceil$ bits
- Galois exponent $j \in \{0,\dots,11\}$ (or signed $k \in \{0,\dots,5\}$ + sign = 4 bits)
- Small coefficient $c_{i,k}$ (usually $\pm 1$ for 95%+ of entries, so 1–4 bits packed; average ~4 bits for exponent+coeff)
Total bits per nonzero entry: $b_{\mathrm{nz}} = \lceil \log_2 N_{\mathrm{filt}} \rceil + 4$ bits (or $\log_2 N_{\mathrm{filt}}$ bytes if byte-aligned; let's use exact information-theoretic CSR $M_{\mathrm{RAM}} = N_{\mathrm{filt}} \cdot w_{\mathrm{row}} \cdot (\log_2 N_{\mathrm{filt}} + 4)$ bits, and convert to TB $= 8 \times 10^{12}$ bits $\approx 2^{42.863}$ bits and PB $= 8 \times 10^{15}$ bits $\approx 2^{52.863}$ bits!).
Wait: let's check $8 \times 10^{12}$ bits = $1$ TB (decimal TB; binary TiB $= 2^{43}$ bits). Using binary TiB ($2^{43}$ bits) and PiB ($2^{53}$ bits) is super clean and exact in powers of 2! Let's check: $1\text{ TB} = 10^{12}\text{ B} = 8 \times 10^{12}\text{ bits} = 2^{42.863}$ bits, and $1\text{ TiB} = 2^{40}\text{ B} = 2^{43}$ bits (difference is only 10%!). Let's report in TB ($10^{12}$ bytes $= 2^{42.863}$ bits) or TiB ($2^{43}$ bits) and state the exact definition! Let's use **TB ($10^{12}$ B $= 2^{42.863}$ bits)** and **PB ($10^{15}$ B $= 2^{52.863}$ bits)**.

Let's compute $M_{\mathrm{RAM}}$ for `BN254` ($w_{\mathrm{row}} = 200$, $\log_2(200) = 7.644$):
$\log_2 M_{\mathrm{RAM}}^{\mathrm{bits}} = \log_2 N_{\mathrm{filt}} + 7.644 + \log_2(\log_2 N_{\mathrm{filt}} + 4)$.
- $b = 45$: $\log_2 N_{\mathrm{filt}} = 35.13$, $\log_2(39.13) = 5.29$, $\log_2 M = 48.06$ bits $\implies 2^{5.20} = \mathbf{36.8\text{ TB}}$
- $b = 46$: $\log_2 N_{\mathrm{filt}} = 36.10$, $\log_2(40.10) = 5.33$, $\log_2 M = 49.07$ bits $\implies 2^{6.21} = \mathbf{74.0\text{ TB}}$
- $b = 47$: $\log_2 N_{\mathrm{filt}} = 37.07$, $\log_2(41.07) = 5.36$, $\log_2 M = 50.07$ bits $\implies 2^{7.21} = \mathbf{148\text{ TB}}$
- $b = 48$: $\log_2 N_{\mathrm{filt}} = 38.04$, $\log_2(42.04) = 5.39$, $\log_2 M = 51.07$ bits $\implies 2^{8.21} = \mathbf{296\text{ TB}}$
- $b = 49$: $\log_2 N_{\mathrm{filt}} = 39.01$, $\log_2(43.01) = 5.43$, $\log_2 M = 52.08$ bits $\implies 2^{9.22} = \mathbf{596\text{ TB}}$
- $b = 50$: $\log_2 N_{\mathrm{filt}} = 39.98$, $\log_2(43.98) = 5.46$, $\log_2 M = 53.08$ bits $\implies 2^{0.22} = \mathbf{1.16\text{ PB}}$
- $b = 51$: $\log_2 N_{\mathrm{filt}} = 40.95$, $\log_2(44.95) = 5.49$, $\log_2 M = 54.08$ bits $\implies 2^{1.22} = \mathbf{2.33\text{ PB}}$
- $b = 52$: $\log_2 N_{\mathrm{filt}} = 41.92$, $\log_2(45.92) = 5.52$, $\log_2 M = 55.08$ bits $\implies 2^{2.22} = \mathbf{4.66\text{ PB}}$

WHOA!! Look at those RAM numbers on `BN254`!!
At $b = 45$: only **36.8 TB** (fits in a single medium-sized HPC rack of 100 servers with 512 GB RAM each!).
At $b = 48$: **296 TB** (fits in a standard 500-node cluster!).
At $b = 52$ (the bit-op balanced optimum!): **4.66 PB** of high-bandwidth RAM (streamed $2^{43}$ times!!)!

Now let's compute the **exact Pareto optimal $b_{\mathrm{econ}}^*(\gamma)$** minimizing $C_\gamma(b) = T_{\mathrm{rel}}^{\mathrm{bits}}(b) + \gamma \cdot T_{\mathrm{LA}}^{\mathrm{bits}}(b)$ for $\gamma \in \{1, 10^2, 10^3, 10^4\}$ ($\log_2 \gamma \in \{0, 6.644, 9.966, 13.288\}$)!
We use our **$\Phi_{12}$ Radix-$u$ + Asym BW (apples-to-apples 512 bit-ops/add)** `LA` model: $\log_2 T_{\mathrm{LA}}^{\mathrm{bits}}(b) = 2 \log_2 N_{\mathrm{raw}}(b) + 13.270$.

Let's tabulate $\log_2 T_{\mathrm{rel}}^{\mathrm{bits}}$ and $\log_2 T_{\mathrm{LA}}^{\mathrm{bits}}$ on `BN254`:
| $b$ | $\log_2 N_{\mathrm{raw}}$ | $\log_2 N_{\mathrm{filt}}$ | RAM | $\log_2 T_{\mathrm{rel}}^{\mathrm{bits}}$ | $\log_2 T_{\mathrm{LA}}^{\mathrm{bits}}$ (Radix-$u$, AsymBW) | $\log_2 C_1$ | $\log_2 C_{10^2}$ | $\log_2 C_{10^3}$ | $\log_2 C_{10^4}$ |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 45 | 37.45 | 35.13 | 36.8 TB | 108.71 | 88.17 | 108.71 | 108.71 | 108.71 | 108.72 |
| 46 | 38.42 | 36.10 | 74.0 TB | 107.14 | 90.11 | 107.14 | 107.14 | 107.15 | 107.24 |
| 47 | 39.39 | 37.07 | 148 TB | 105.80 | 92.05 | 105.80 | 105.80 | 105.89 | 106.58 |
| 48 | 40.36 | 38.04 | 296 TB | 104.67 | 93.99 | 104.67 | 104.69 | 105.23 | 107.49 |
| 49 | 41.33 | 39.01 | 596 TB | 103.74 | 95.93 | 103.75 | 103.93 | 106.26 | 109.25 |
| 50 | 42.30 | 39.98 | 1.16 PB | 102.91 | 97.87 | 102.95 | 104.93 | 107.88 | 111.16 |
| 51 | 43.27 | 40.95 | 2.33 PB | 102.26 | 99.81 | 102.50 | 106.53 | 109.78 | 113.10 |
| 52 | 44.24 | 41.92 | 4.66 PB | 101.70 | 101.75 | 102.73 | 108.41 | 111.72 | 115.04 |

CHECK THOSE $\log_2 C_\gamma$ VALUES CAREFULLY!
Recall $\log_2(2^x + 2^y) = \max(x, y) + \log_2(1 + 2^{-|x-y|})$.
- $\gamma = 1$ ($\log_2 \gamma = 0$):
  - $b = 50$: $\max(102.91, 97.87) + \log_2(1 + 2^{-5.04}) = 102.91 + 0.043 = 102.95$
  - $b = 51$: $\max(102.26, 99.81) + \log_2(1 + 2^{-2.45}) = 102.26 + 0.242 = \mathbf{102.50}$
  - $b = 52$: $\max(101.70, 101.75) + \log_2(1 + 2^{-0.05}) = 101.75 + 0.975 = 102.73$
  - Wait: check $b = 51.3$! At $b = 51.3$: `Rel` $= 102.09$, `LA` $= 100.39$, diff $= 1.70$, $\log_2(1 + 2^{-1.70}) = 0.387 \implies \log_2 C_1 = 102.48$!
  - Notice why the minimum of $C_1 = T_{\mathrm{rel}} + T_{\mathrm{LA}}$ is at $b_{\mathrm{econ}}^*(1) \approx \mathbf{51.2}$ (SLIGHTLY BELOW the equal-cost point $b_{\mathrm{eq}} = 51.98$)!
    Because at the minimum of $T_{\mathrm{rel}} + T_{\mathrm{LA}}$, $T_{\mathrm{rel}}' + T_{\mathrm{LA}}' = 0 \implies \frac{T_{\mathrm{LA}}}{T_{\mathrm{rel}}} = \frac{|d(\log_2 T_{\mathrm{rel}})/db|}{d(\log_2 T_{\mathrm{LA}})/db} \approx \frac{0.56}{1.94} = 0.289 \approx 2^{-1.79}$!!
    WHAT A GREAT EXACT OPTIMALITY CONDITION!
    At the exact minimum of $C_\gamma(b) = T_{\mathrm{rel}}(b) + \gamma T_{\mathrm{LA}}(b)$, we do NOT have $T_{\mathrm{rel}} = \gamma T_{\mathrm{LA}}$; we have:
    $$\gamma \cdot T_{\mathrm{LA}}(b^*) = \frac{|s'(b^*)|}{2 - \frac{1}{b^* \ln 2}} \cdot T_{\mathrm{rel}}(b^*) \approx \frac{|s'(b^*)|}{1.94} T_{\mathrm{rel}}(b^*)!$$
    That's why $C_1(51.2) = 2^{102.48} < C_1(51.98) = 2^{102.71}$!

- $\gamma = 10^2$ ($\log_2 \gamma = 6.644$):
  - $b = 48$: `Rel` $= 104.67$, $\gamma$`LA` $= 100.63$, diff $= 4.04 \implies 104.67 + 0.085 = 104.76$ (Wait: earlier I wrote 104.69, let's fix! $2^{-4.04} = 0.0608$, $\log_2(1.0608) = 0.085 \implies 104.76$!)
  - $b = 49$: `Rel` $= 103.74$, $\gamma$`LA` $= 102.57$, diff $= 1.17$, $2^{-1.17} = 0.444$, $\log_2(1.444) = 0.530 \implies \mathbf{104.27}$!
  - $b = 50$: `Rel` $= 102.91$, $\gamma$`LA` $= 104.51$, diff $= 1.60$, $2^{-1.60} = 0.330$, $\log_2(1.330) = 0.411 \implies 104.92$.
  - Optimum: **$b_{\mathrm{econ}}^*(10^2) \approx 49.0$**, $\log_2 C_{10^2} = \mathbf{104.27}$ (RAM $\approx 596$ TB)!

- $\gamma = 10^3$ ($\log_2 \gamma = 9.966$):
  - $b = 47$: `Rel` $= 105.80$, $\gamma$`LA` $= 102.02$, diff $= 3.78$, $2^{-3.78} = 0.0728$, $\log_2(1.0728) = 0.101 \implies 105.90$.
  - $b = 48$: `Rel` $= 104.67$, $\gamma$`LA` $= 103.96$, diff $= 0.71$, $2^{-0.71} = 0.611$, $\log_2(1.611) = 0.688 \implies \mathbf{105.36}$!
  - $b = 49$: `Rel` $= 103.74$, $\gamma$`LA` $= 105.90$, diff $= 2.16$, $2^{-2.16} = 0.224$, $\log_2(1.224) = 0.291 \implies 106.19$.
  - Check $b = 47.9$: `Rel` $= 104.78$, $\gamma$`LA` $= 103.77$, diff $= 1.01$, $\log_2(1+2^{-1.01}) = 0.582 \implies \mathbf{105.36}$!
  - Optimum: **$b_{\mathrm{econ}}^*(10^3) \approx 47.9$**, $\log_2 C_{10^3} = \mathbf{105.36}$ (RAM $\approx 275$ TB)!

- $\gamma = 10^4$ ($\log_2 \gamma = 13.288$):
  - $b = 46$: `Rel` $= 107.14$, $\gamma$`LA` $= 103.40$, diff $= 3.74$, $2^{-3.74} = 0.0748$, $\log_2(1.0748) = 0.104 \implies 107.24$.
  - $b = 47$: `Rel` $= 105.80$, $\gamma$`LA` $= 105.34$, diff $= 0.46$, $2^{-0.46} = 0.727$, $\log_2(1.727) = 0.788 \implies \mathbf{106.59}$!
  - $b = 48$: `Rel` $= 104.67$, $\gamma$`LA` $= 107.28$, diff $= 2.61$, $2^{-2.61} = 0.164$, $\log_2(1.164) = 0.219 \implies 107.50$.
  - Check $b = 46.9$: `Rel` $= 105.93$, $\gamma$`LA` $= 105.15$, diff $= 0.78$, $\log_2(1+2^{-0.78}) = 0.662 \implies \mathbf{106.59}$!
  - Optimum: **$b_{\mathrm{econ}}^*(10^4) \approx 46.9$**, $\log_2 C_{10^4} = \mathbf{106.59}$ (RAM $\approx 138$ TB)!

---

## 6. `BLS12-381` Sparse-Matrix RAM & Asymmetric Hardware Cost Pareto Frontier

Using $\Phi_{12}$ Radix-$U$ + Asym BW (apples-to-apples 512 bit-ops/add): $\log_2 T_{\mathrm{LA}}^{\mathrm{bits}}(b) = 2 \log_2 N_{\mathrm{raw}}(b) + 13.121$.
RAM: $\log_2 M_{\mathrm{RAM}}^{\mathrm{bits}} = \log_2 N_{\mathrm{filt}} + 7.644 + \log_2(\log_2 N_{\mathrm{filt}} + 4)$ ($1\text{ PB} = 2^{52.863}$ bits, $1\text{ EB} = 2^{62.863}$ bits):

- $b = 56$: $\log_2 N_{\mathrm{raw}} = 48.14$, $\log_2 N_{\mathrm{filt}} = 45.82$, $\log_2 M = 45.82 + 7.64 + 5.64 = 59.10$ bits $\implies \mathbf{75.4\text{ PB}}$
  - `Rel` $= 130.60$, `LA` $= 109.40$.
- $b = 57$: $\log_2 N_{\mathrm{raw}} = 49.11$, $\log_2 N_{\mathrm{filt}} = 46.79$, $\log_2 M = 60.10$ bits $\implies \mathbf{151\text{ PB}}$
  - `Rel` $= 128.70$, `LA` $= 111.34$.
- $b = 58$: $\log_2 N_{\mathrm{raw}} = 50.09$, $\log_2 N_{\mathrm{filt}} = 47.76$, $\log_2 M = 61.09$ bits $\implies \mathbf{300\text{ PB}}$
  - `Rel` $= 127.14$, `LA` $= 113.30$.
- $b = 59$: $\log_2 N_{\mathrm{raw}} = 51.06$, $\log_2 N_{\mathrm{filt}} = 48.74$, $\log_2 M = 62.10$ bits $\implies \mathbf{604\text{ PB}}$
  - `Rel` $= 125.74$, `LA` $= 115.24$.
- $b = 60$: $\log_2 N_{\mathrm{raw}} = 52.04$, $\log_2 N_{\mathrm{filt}} = 49.72$, $\log_2 M = 63.10$ bits $\implies \mathbf{1.18\text{ EB}}$
  - `Rel` $= 124.61$, `LA` $= 117.20$.
- $b = 61$: $\log_2 N_{\mathrm{raw}} = 53.01$, $\log_2 N_{\mathrm{filt}} = 50.69$, $\log_2 M = 64.10$ bits $\implies \mathbf{2.36\text{ EB}}$
  - `Rel` $= 123.65$, `LA` $= 119.14$.
- $b = 62$: $\log_2 N_{\mathrm{raw}} = 53.99$, $\log_2 N_{\mathrm{filt}} = 51.67$, $\log_2 M = 65.11$ bits $\implies \mathbf{4.75\text{ EB}}$
  - `Rel` $= 122.88$, `LA` $= 121.10$.
- $b = 63$: $\log_2 N_{\mathrm{raw}} = 54.97$, $\log_2 N_{\mathrm{filt}} = 52.65$, $\log_2 M = 66.11$ bits $\implies \mathbf{9.50\text{ EB}}$
  - `Rel` $= 122.19$, `LA` $= 123.06$.

Now compute $\log_2 C_\gamma(b)$ for `BLS12-381`:
- **$\gamma = 1$ ($\log_2 \gamma = 0$):**
  - $b = 61$: $\max(123.65, 119.14) + \log_2(1+2^{-4.51}) = 123.71$.
  - $b = 62$: $\max(122.88, 121.10) + \log_2(1+2^{-1.78}) = 122.88 + 0.369 = \mathbf{123.25}$!
  - $b = 63$: $\max(122.19, 123.06) + \log_2(1+2^{-0.87}) = 123.06 + 0.630 = 123.69$.
  - Optimum: **$b_{\mathrm{econ}}^*(1) \approx 62.1$**, $\log_2 C_1 = \mathbf{123.24}$ (RAM $\approx 5.1$ EB)!
- **$\gamma = 10^2$ ($\log_2 \gamma = 6.644$):**
  - $b = 59$: `Rel` $= 125.74$, $\gamma$`LA` $= 121.88$, diff $= 3.86 \implies 125.84$.
  - $b = 60$: `Rel` $= 124.61$, $\gamma$`LA` $= 123.84$, diff $= 0.77 \implies 124.61 + 0.666 = \mathbf{125.28}$!
  - $b = 61$: `Rel` $= 123.65$, $\gamma$`LA` $= 125.78$, diff $= 2.13 \implies 125.78 + 0.297 = 126.08$.
  - Optimum: **$b_{\mathrm{econ}}^*(10^2) \approx 59.9$**, $\log_2 C_{10^2} = \mathbf{125.27}$ (RAM $\approx 1.1$ EB)!
- **$\gamma = 10^3$ ($\log_2 \gamma = 9.966$):**
  - $b = 58$: `Rel` $= 127.14$, $\gamma$`LA` $= 123.27$, diff $= 3.87 \implies 127.24$.
  - $b = 59$: `Rel` $= 125.74$, $\gamma$`LA` $= 125.21$, diff $= 0.53 \implies 125.74 + 0.759 = \mathbf{126.50}$!
  - $b = 60$: `Rel` $= 124.61$, $\gamma$`LA` $= 127.17$, diff $= 2.56 \implies 127.17 + 0.226 = 127.40$.
  - Optimum: **$b_{\mathrm{econ}}^*(10^3) \approx 58.9$**, $\log_2 C_{10^3} = \mathbf{126.49}$ (RAM $\approx 560$ PB)!
- **$\gamma = 10^4$ ($\log_2 \gamma = 13.288$):**
  - $b = 57$: `Rel` $= 128.70$, $\gamma$`LA` $= 124.63$, diff $= 4.07 \implies 128.78$.
  - $b = 58$: `Rel` $= 127.14$, $\gamma$`LA` $= 126.59$, diff $= 0.55 \implies 127.14 + 0.751 = \mathbf{127.89}$!
  - $b = 59$: `Rel` $= 125.74$, $\gamma$`LA` $= 128.53$, diff $= 2.79 \implies 128.53 + 0.195 = 128.73$.
  - Optimum: **$b_{\mathrm{econ}}^*(10^4) \approx 57.9$**, $\log_2 C_{10^4} = \mathbf{127.89}$ (RAM $\approx 280$ PB)!
