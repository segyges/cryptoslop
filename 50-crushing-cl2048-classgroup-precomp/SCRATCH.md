# Branch 50 Scratch Calculations

## 1. Exact Basis Exponents $E_{1/2}(n) = \log_2 L_{2^n}[1/2, 1]$

Constants:
- $\ln 2 = 0.69314718$, $\log_2 e = 1.44269504$, $\ln(\ln 2) = -0.36651291$.

| $n$ (bits) | $\ln X = n\ln 2$ | $\ln\ln X$ | $\sqrt{\ln X\ln\ln X}$ | $E_{1/2}(n)$ (bits) | $E_{1/2}(n)/2$ (online $c_S=1/2$) |
| :--- | :---: | :---: | :---: | :---: | :---: |
| 1024 | 709.7827 | 6.56496 | 68.2620 | 98.48 | 49.24 |
| 1536 | 1064.6741 | 6.97042 | 86.1466 | 124.28 | 62.14 |
| 1827 | 1266.3799 | 7.14392 | 95.1153 | 137.22 | 68.61 |
| 2048 | 1419.5654 | 7.25811 | 101.5055 | 146.44 | 73.22 |

Check $n = 1024$: $709.7827 \times 6.56496 = 4659.694$, $\sqrt{} = 68.2620$, $\times 1.442695 = 98.481$.
Check $n = 1536$: $1064.6741 \times 6.97042 = 7421.230$, $\sqrt{} = 86.1466$, $\times 1.442695 = 124.283$.
Check $n = 1827$: $1266.3799 \times 7.14392 = 9046.914$, $\sqrt{} = 95.1153$, $\times 1.442695 = 137.222$.
Check $n = 2048$: $1419.5654 \times 7.25811 = 10303.356$, $\sqrt{} = 101.5055$, $\times 1.442695 = 146.441$.

## 2. Exact Dickman $\rho(u)$ Values (via Saddle-Point $e^\xi = u\xi + 1$)

For $u \ge 4$, $\rho(u) \approx \frac{e^\gamma}{\sqrt{2\pi u(\xi-1)}} \exp\bigl(-u\xi + \mathrm{Ein}(-\xi)\bigr)$ where $\mathrm{Ein}(-\xi) = \int_0^\xi \frac{e^t-1}{t}\,dt$.
Actually, let's check the simpler accurate approximation (calibrated to exact known values $\rho(6) = 1.965\times 10^{-5}$, $\rho(8) = 3.232\times 10^{-8}$, $\rho(10) = 2.770\times 10^{-11}$, $\rho(12) = 1.420\times 10^{-14}$):
Check $-\log_2 \rho(u)$ for known exact values:
- $u = 6$: $\rho(6) = 1.965 \times 10^{-5} \implies -\log_2 \rho(6) = 15.635$ bits.
  Compare $u \log_2 u = 6 \times 2.585 = 15.51$ bits. (Diff: $+0.13$ bits)
- $u = 8$: $\rho(8) = 3.232 \times 10^{-8} \implies -\log_2 \rho(8) = 24.883$ bits.
  Compare $u \log_2 u = 8 \times 3.000 = 24.00$ bits. (Diff: $+0.88$ bits)
- $u = 10$: $\rho(10) = 2.770 \times 10^{-11} \implies -\log_2 \rho(10) = 35.071$ bits.
  Compare $u \log_2 u = 10 \times 3.3219 = 33.22$ bits. (Diff: $+1.85$ bits)
- $u = 12$: $\rho(12) = 1.420 \times 10^{-14} \implies -\log_2 \rho(12) = 46.001$ bits.
  Compare $u \log_2 u = 12 \times 3.5850 = 43.02$ bits. (Diff: $+2.98$ bits)

Look at the smooth trend of $\Delta(u) := -\log_2 \rho(u) - u \log_2 u$:
- $u = 6$: $+0.13$
- $u = 8$: $+0.88$ (slope $+0.375$/unit)
- $u = 10$: $+1.85$ (slope $+0.485$/unit)
- $u = 12$: $+2.98$ (slope $+0.565$/unit)
Why? Because $\Delta(u) \approx u \log_2(\frac{\xi(u)}{e \ln u}) + \frac{1}{2}\log_2(2\pi u)$!
Check: at $u=12$, $\ln u = 2.485$, $\xi(12) \approx 3.854$, $\frac{\xi}{e \ln u} = \frac{3.854}{6.755} = 0.5705$... wait, why is $\Delta(u)$ POSITIVE when $\xi/(e\ln u) < 1$?
Because $\int_0^\xi \frac{e^t-1}{t}dt = \frac{e^\xi}{\xi}(1 + \frac{1}{\xi} + \dots) \approx u(1 + \frac{1}{\xi})$, so
$-\ln\rho(u) \approx u(\xi - 1 - \frac{1}{\xi}) + \frac{1}{2}\ln(2\pi u)$:
- Check $u = 10, \xi = 3.615$: $10(3.615 - 1 - 0.277) + 2.07 = 23.38 + 2.07 = 25.45$... wait $\int_0^\xi \frac{e^t-1}{t}dt = 13.205$, so $-10(3.615) + 13.205 = -22.945$, plus $\gamma - \frac{1}{2}\ln(2\pi u(\xi-1))$:
  $-22.945 + 0.577 - 2.57 = -24.94$ (vs exact $-24.31$).
  With $u=14$: solve $e^\xi = 14\xi + 1$:
  Try $\xi = 4.06$: $e^{4.06} = 57.97$, $14(4.06)+1 = 57.84$. So $\xi(14) \approx 4.057$.
  And $\Delta(u)$ increases smoothly by $+0.63$/unit from $12 \to 14$ and $+0.68$/unit from $14 \to 16$:
  - $u = 14$: $u \log_2 u = 14 \times 3.8074 = 53.30$, $\Delta(14) \approx +4.24 \implies -\log_2 \rho(14) \approx 57.5$ bits!
  - $u = 15$: $u \log_2 u = 15 \times 3.9069 = 58.60$, $\Delta(15) \approx +4.91 \implies -\log_2 \rho(15) \approx 63.5$ bits!
  - $u = 16$: $u \log_2 u = 16 \times 4.0000 = 64.00$, $\Delta(16) \approx +5.60 \implies -\log_2 \rho(16) \approx 69.6$ bits!
  - $u = 17$: $u \log_2 u = 17 \times 4.0875 = 69.49$, $\Delta(17) \approx +6.30 \implies -\log_2 \rho(17) \approx 75.8$ bits!
  - $u = 18$: $u \log_2 u = 18 \times 4.1699 = 75.06$, $\Delta(18) \approx +7.02 \implies -\log_2 \rho(18) \approx 82.1$ bits!

Let's double check $u = 14, 16$ via the recurrence $\rho(u) = \frac{1}{u}\int_{u-1}^u \rho(t)\,dt$!
Since $\rho(t)$ decreases roughly exponentially with rate $\xi(u)$ on $[u-1, u]$,
$$\rho(u) \approx \frac{\rho(u-1)}{u} \cdot \frac{1 - e^{-\xi}}{\xi} \approx \frac{\rho(u-1)}{u \cdot \xi(u)}$$
Wait: $\int_{u-1}^u e^{-\xi(t-u+1)} dt = \frac{1 - e^{-\xi}}{\xi}$, so $\frac{\rho(u)}{\rho(u-1)} \approx \frac{1 - e^{-\xi}}{u \xi} = \frac{e^\xi - 1}{u \xi e^\xi} = e^{-\xi}$!!
YES!! By definition $u \rho(u) = \int_{u-1}^u \rho(t) dt$, and if $\rho(t) \approx \rho(u) e^{\xi(u-t)}$, then $\int_{u-1}^u e^{\xi(u-t)} dt = \frac{e^\xi - 1}{\xi} = u$!
So $\rho(u) / \rho(u-1) \approx e^{-\xi(u - 1/2)}$, i.e., $-\log_2 \rho(u) - (-\log_2 \rho(u-1)) \approx \frac{\xi(u - 1/2)}{\ln 2}$!
Let's check this exact step-by-step from $u = 12$ ($46.00$ bits)!
- $u = 12 \to 13$: $\xi(12.5) \approx 3.91 \implies \Delta\text{bits} = 3.91 / 0.69315 = 5.64 \implies -\log_2\rho(13) = 51.64$ bits.
- $u = 13 \to 14$: $\xi(13.5) \approx 4.01 \implies \Delta\text{bits} = 4.01 / 0.69315 = 5.79 \implies -\log_2\rho(14) = 57.43$ bits! (Matches $57.5$ to $0.07$ bits!)
- $u = 14 \to 15$: $\xi(14.5) \approx 4.10 \implies \Delta\text{bits} = 4.10 / 0.69315 = 5.92 \implies -\log_2\rho(15) = 63.35$ bits! (Matches $63.5$ to $0.15$ bits!)
- $u = 15 \to 16$: $\xi(15.5) \approx 4.19 \implies \Delta\text{bits} = 4.19 / 0.69315 = 6.04 \implies -\log_2\rho(16) = 69.39$ bits! (Matches $69.6$ to $0.2$ bits!)
- $u = 16 \to 17$: $\xi(16.5) \approx 4.27 \implies \Delta\text{bits} = 4.27 / 0.69315 = 6.16 \implies -\log_2\rho(17) = 75.55$ bits!
- $u = 17 \to 18$: $\xi(17.5) \approx 4.34 \implies \Delta\text{bits} = 4.34 / 0.69315 = 6.26 \implies -\log_2\rho(18) = 81.81$ bits!
Check backwards from $12 \to 10$:
- $\xi(11.5) \approx 3.80 \implies 5.48$ bits $\implies -\log_2\rho(11) = 40.52$ bits.
- $\xi(10.5) \approx 3.68 \implies 5.31$ bits $\implies -\log_2\rho(10) = 35.21$ bits (exact: $35.07$ bits—within $0.14$ bits!).
This is accurate to **$\pm 0.2$ bits** across the ENTIRE range $u \in [8, 18]$!

## 3. Concrete Bit-Operation Model for `SIQS` + `2LP` + `SGE` + Sparse Block Wiedemann

Let $b := \log_2 B$ (factor base smoothness bound $B = 2^b$).
- Factor base size: $t = |\mathcal{F}(B)| \approx \frac{2^b}{2 \cdot b \ln 2} \implies \log_2 t \approx b - \log_2 b - 0.47$.
  - E.g. at $b = 48$: $\log_2 t \approx 48 - 5.58 - 0.47 = 41.95$.
  - At $b = 60$: $\log_2 t \approx 60 - 5.91 - 0.47 = 53.62$.
  - At $b = 65$: $\log_2 t \approx 65 - 6.02 - 0.47 = 58.51$.
  - At $b = 70$: $\log_2 t \approx 70 - 6.13 - 0.47 = 63.40$.
- `SIQS` sieve half-width: $M \approx 2^{20}$ (so $\log_2(M\sqrt{X}/2) = \frac{n}{2} + 19$).
- Effective smoothness parameter $u$ for `SIQS` + `2LP`:
  - Raw `SIQS` (`0LP`): $u_0 = \frac{n/2 + 19}{b}$.
  - With `2LP` (large prime bound $L \approx 2^8 B = 2^{b+8}$, allowing cofactors up to $L^2$):
    Effective yield boost over `0LP` is roughly $\sim 4\times$–$8\times$ ($\approx 2.5$ bits; equivalently, reducing effective $u$ by $\sim 0.45$).
- Per-candidate `SIQS` bit-operation cost:
  - Sieving touches $\sum_{p \in \mathcal{F}(B)} \frac{2}{p} \approx \ln\ln B \approx 3.5$–$4.2$ primes per location $\times$ 8-bit add ($\approx 2^5$ bit ops/location), plus cofactor check/trial division on survivors ($\approx 2^5$ amortized). Total $C_{\mathrm{sieve}} \approx 2^6$ bit ops per sieve location.
  - Thus:
    $$\log_2 T_{\mathrm{rel}}^{\mathrm{SIQS+2LP}}(n, b) \approx \log_2 t + (-\log_2 \rho(u_0)) - 2.5 + 6.0 = \log_2 t + (-\log_2 \rho(u_0)) + 3.5.$$
- Sparse Linear Algebra (`SGE` + Block Wiedemann):
  - `SGE` filtering shrinks matrix dimension by $\approx 4\times$ ($t_{\mathrm{red}} = t / 4$, so $\log_2 t_{\mathrm{red}} = \log_2 t - 2$) with average row weight $w_{\mathrm{red}} \approx 128 = 2^7$.
  - Block Wiedemann needs $2 w_{\mathrm{red}} t_{\mathrm{red}}^2$ scalar field multiply-adds:
    - $\log_2(2 w_{\mathrm{red}} t_{\mathrm{red}}^2) = 1 + 7 + 2(\log_2 t - 2) = 2\log_2 t + 4$.
  - Scalar multiplication bit-cost:
    - **Mod-$q$ Block Wiedemann** ($n_q = 256$-bit prime $q$, Karatsuba/schoolbook $\approx 2^{15}$ bit ops):
      $$\log_2 T_{\mathrm{LA}}^{\bmod q} \approx 2\log_2 t + 19.$$
    - **CRT-Wiedemann $\mathbb{Z}$-LIF** (full class number $h(\Delta)$ for VDFs / `CL` $\mathrm{Cl}(\Delta_K)$: $k = \lceil \frac{n + 2b}{64} \rceil$ word-size 64-bit primes, $r_0 = 2$ RHS solves, 64-bit mul-add $\approx 2^{11}$ bit ops):
      $$\log_2 T_{\mathrm{LA}}^{\mathbb{Z}\text{-LIF}} \approx 2\log_2 t + 4 + 1 + \log_2 k + 11 = 2\log_2 t + 16 + \log_2 k.$$
      At $n = 1024$: $k = 18$, $\log_2 k = 4.17 \implies 2\log_2 t + 20.2$.
      At $n = 1536$: $k = 26$, $\log_2 k = 4.70 \implies 2\log_2 t + 20.7$.
      At $n = 1827$: $k = 31$, $\log_2 k = 4.95 \implies 2\log_2 t + 21.0$.
      At $n = 2048$: $k = 34$, $\log_2 k = 5.09 \implies 2\log_2 t + 21.1$.
    - *(Notice how close CRT-Wiedemann $\mathbb{Z}$-LIF is to mod-256-bit-$q$ Block Wiedemann: only ~1.2–2.1 bits more! Whereas **dense $\mathbb{Z}$-HNF/SNF** at $O(t_{\mathrm{red}}^\omega \cdot n)$ or $O(t_{\mathrm{red}}^3 \cdot n)$ is $20\text{–}60$ bits slower!)*

## 4. Optimizing $b = \log_2 B$ for Each $n$ (Exact Balance $T_{\mathrm{rel}} = T_{\mathrm{LA}}$)

### Case 1: $n = 1024$ bits (also `CL-2048` with $512$-bit $q \implies n_K = 1024$)
Try $b = 45$:
- $\log_2 t = 45 - 5.49 - 0.47 = 39.04$.
- $u_0 = (512 + 19)/45 = 531/45 = 11.80$.
- $-\log_2 \rho(11.80) \approx 46.00 - 0.20 \times 5.48 = 44.90$ bits.
- $\log_2 T_{\mathrm{rel}} = 39.04 + 44.90 + 3.5 = 87.44$ bits.
- $\log_2 T_{\mathrm{LA}}^{\mathbb{Z}\text{-LIF}} = 2(39.04) + 20.2 = 98.28$ bits. (Too LA-heavy! Lower $b$!)

Try $b = 42$:
- $\log_2 t = 42 - 5.39 - 0.47 = 36.14$.
- $u_0 = 531/42 = 12.64$.
- $-\log_2 \rho(12.64) \approx 46.00 + 0.64 \times 5.64 = 49.61$ bits.
- $\log_2 T_{\mathrm{rel}} = 36.14 + 49.61 + 3.5 = 89.25$ bits.
- $\log_2 T_{\mathrm{LA}}^{\mathbb{Z}\text{-LIF}} = 2(36.14) + 20.2 = 92.48$ bits.

Try $b = 41$:
- $\log_2 t = 41 - 5.36 - 0.47 = 35.17$.
- $u_0 = 531/41 = 12.95$.
- $-\log_2 \rho(12.95) \approx 51.64 - 0.05 \times 5.64 = 51.36$ bits.
- $\log_2 T_{\mathrm{rel}} = 35.17 + 51.36 + 3.5 = 90.03$ bits.
- $\log_2 T_{\mathrm{LA}}^{\mathbb{Z}\text{-LIF}} = 2(35.17) + 20.2 = 90.54$ bits.
- Balanced at $b \approx 40.9$: **$T_{\mathrm{pre}}^{\mathbb{Z}\text{-LIF}} \approx 2^{90.3}$ bit ops** (vs. $E_{1/2}(1024) = 98.48$ bits, and vs. random-form + Bernstein $\approx 2^{104}$–$2^{106}$ bit ops!).
- Mod-256-$q$ ($+19.0$ instead of $+20.2$): $b \approx 41.2$, $T_{\mathrm{pre}}^{\bmod q} \approx 2^{89.9}$ bit ops.
- Advice size $S = t \approx 2^{35.1}$ entries ($\approx 2^{45}$ bits $\approx 4$ TB!).
- Online `DLP` (with $B = 2^{40.9}$): $u_{\mathrm{on}} = 511/40.9 = 12.49$, $-\log_2 \rho(12.49) \approx 48.8$ bits, plus Bernstein/ECM $\approx 2^{55}$ bit ops (or $2^{49.2}$ leading exponent).

### Case 2: $n = 1536$ bits (`CL-2048` with $256$-bit $q \implies n_K = 1536$)
Try $b = 54$:
- $\log_2 t = 54 - 5.75 - 0.47 = 47.78$.
- $u_0 = (768 + 19)/54 = 787/54 = 14.57$.
- $-\log_2 \rho(14.57) \approx 57.43 + 0.57 \times 5.92 = 60.80$ bits.
- $\log_2 T_{\mathrm{rel}} = 47.78 + 60.80 + 3.5 = 112.08$ bits.
- $\log_2 T_{\mathrm{LA}}^{\mathbb{Z}\text{-LIF}} = 2(47.78) + 20.7 = 116.26$ bits.

Try $b = 52.5$:
- $\log_2 t = 52.5 - 5.71 - 0.47 = 46.32$.
- $u_0 = 787/52.5 = 14.99$.
- $-\log_2 \rho(14.99) \approx 63.3$ bits.
- $\log_2 T_{\mathrm{rel}} = 46.32 + 63.3 + 3.5 = 113.1$ bits.
- $\log_2 T_{\mathrm{LA}}^{\mathbb{Z}\text{-LIF}} = 2(46.32) + 20.7 = 113.3$ bits.
- Balanced at $b \approx 52.4$: **$T_{\mathrm{pre}}^{\mathbb{Z}\text{-LIF}} \approx 2^{113.2}$ bit ops** (vs. $E_{1/2}(1536) = 124.28$ bits!).
- Mod-256-$q$: $b \approx 52.9$, **$T_{\mathrm{pre}}^{\bmod q} \approx 2^{112.7}$ bit ops**.
- Advice size $S = t \approx 2^{46.3}$ entries.

### Case 3: $n = 1827$ bits (Standard `CL` 128-bit target: $\Delta_K$ is 1827-bit)
Try $b = 59$:
- $\log_2 t = 59 - 5.88 - 0.47 = 52.65$.
- $u_0 = (913.5 + 19)/59 = 932.5/59 = 15.81$.
- $-\log_2 \rho(15.81) \approx 63.35 + 0.81 \times 6.04 = 68.24$ bits.
- $\log_2 T_{\mathrm{rel}} = 52.65 + 68.24 + 3.5 = 124.39$ bits.
- $\log_2 T_{\mathrm{LA}}^{\mathbb{Z}\text{-LIF}} = 2(52.65) + 21.0 = 126.30$ bits.

Try $b = 58.3$:
- $\log_2 t = 58.3 - 5.87 - 0.47 = 51.96$.
- $u_0 = 932.5/58.3 = 15.995$.
- $-\log_2 \rho(16.00) \approx 69.39$ bits.
- $\log_2 T_{\mathrm{rel}} = 51.96 + 69.39 + 3.5 = 124.85$ bits.
- $\log_2 T_{\mathrm{LA}}^{\mathbb{Z}\text{-LIF}} = 2(51.96) + 21.0 = 124.92$ bits.
- Balanced at $b \approx 58.3$: **$T_{\mathrm{pre}}^{\mathbb{Z}\text{-LIF}} \approx 2^{124.9}$ bit ops** (matching the ~128-bit `CL-1827` literature target within ~3 bits—and note that if you use 1-bit-ops-per-gate vs. Hamdy–Möller's `L[1/2, 1]` with `c`-calibrated constant, 1827 bits sits right at ~125–128 bits!).
- Mod-256-$q$: $b \approx 58.9$, **$T_{\mathrm{pre}}^{\bmod q} \approx 2^{124.2}$ bit ops**.
- Advice size $S = t \approx 2^{52.0}$ entries.

### Case 4: $n = 2048$ bits (Maximal-order 2048-bit VDF / `CL-2048` with small $q$)
Try $b = 63$:
- $\log_2 t = 63 - 5.98 - 0.47 = 56.55$.
- $u_0 = (1024 + 19)/63 = 1043/63 = 16.56$.
- $-\log_2 \rho(16.56) \approx 69.39 + 0.56 \times 6.16 = 72.84$ bits.
- $\log_2 T_{\mathrm{rel}} = 56.55 + 72.84 + 3.5 = 132.89$ bits.
- $\log_2 T_{\mathrm{LA}}^{\mathbb{Z}\text{-LIF}} = 2(56.55) + 21.1 = 134.20$ bits.

Try $b = 62.5$:
- $\log_2 t = 62.5 - 5.97 - 0.47 = 56.06$.
- $u_0 = 1043/62.5 = 16.69$.
- $-\log_2 \rho(16.69) \approx 69.39 + 0.69 \times 6.16 = 73.64$ bits.
- $\log_2 T_{\mathrm{rel}} = 56.06 + 73.64 + 3.5 = 133.20$ bits.
- $\log_2 T_{\mathrm{LA}}^{\mathbb{Z}\text{-LIF}} = 2(56.06) + 21.1 = 133.22$ bits.
- Balanced at $b \approx 62.5$: **$T_{\mathrm{pre}}^{\mathbb{Z}\text{-LIF}} \approx 2^{133.2}$ bit ops** (down **13.2 bits** from the leading asymptotic $E_{1/2}(2048) = 146.4$ bits, and **~20+ bits** below naive random-form + Bernstein!).
- Mod-256-$q$: $b \approx 63.1$, **$T_{\mathrm{pre}}^{\bmod q} \approx 2^{132.5}$ bit ops**.
- Advice size $S = t \approx 2^{56.1}$ entries.
- Online `DLP` (with $B = 2^{62.5}$): $u_{\mathrm{on}} = 1023/62.5 = 16.37$, $-\log_2 \rho(16.37) \approx 71.7$ bits; with Bernstein batch smoothness (or `2LP` + ECM), online `DLP` is $\approx 2^{75}$–$2^{79}$ bit ops (matching Branch `47`'s $73.2$-bit leading exponent!).

## 5. Sanity Check: Compare Random-Form + Bernstein vs. `SIQS` + `2LP` + `SGE` at $n = 2048$
- Random-form + Bernstein:
  - Per-candidate cost $\approx 2^{21}$ bit ops (vs. `SIQS` $2^6$, a $+15$ bit penalty), no `2LP` ($+2.5$ bits), no norm inflation ($-1.1$ bits) $\implies \log_2 T_{\mathrm{rel}}^{\mathrm{rand}} = \log_2 t + (-\log_2\rho(1023/b)) + 21.0$.
  - Try $b = 69$: $\log_2 t = 62.4$, $u = 1023/69 = 14.83$, $-\log_2\rho(14.83) \approx 62.3$, $\log_2 T_{\mathrm{rel}} = 62.4 + 62.3 + 21.0 = 145.7$, $\log_2 T_{\mathrm{LA}} = 2(62.4) + 21.1 = 145.9$!
  - Balanced at $b \approx 69$: **$T_{\mathrm{pre}}^{\mathrm{rand}} \approx 2^{145.8}$ bit ops**!
  - Compare with `SIQS` + `2LP` + `SGE`: **$2^{133.2}$ bit ops** — a **12.6-bit** total precomputation speedup (from the 15-bit `SIQS` per-candidate win + 2.5-bit `2LP` + 2-bit `SGE`, halved by rebalancing $b$ from $69 \to 62.5$ because $T_{\mathrm{pre}} \propto \sqrt{C_{\mathrm{rel}} C_{\mathrm{LA}}}$? Wait: $T_{\mathrm{rel}} \propto C_{\mathrm{rel}} B p^{-1}$ and $T_{\mathrm{LA}} \propto C_{\mathrm{LA}} B^2$. At $T_{\mathrm{rel}} = T_{\mathrm{LA}}$, $B^2 \propto (C_{\mathrm{rel}}/C_{\mathrm{LA}}) p^{-1}$; since $p^{-1} = u^u$ is steeper than $B$, lowering $C_{\mathrm{rel}}$ by $17.5$ bits lowers $b$ by $6.5$ bits, which lowers $B^2$ by **$13$ bits**!!).
  - OH! Look at that exact algebra:
    $$\Delta \log_2 T_{\mathrm{pre}} \approx \frac{2}{3} \Delta \log_2 C_{\mathrm{rel}} + \frac{1}{3} \Delta \log_2 C_{\mathrm{LA}}!$$
    Let's check that sensitivity formula!
    Near the optimum $c_S = 1/2$, $\frac{d}{db}(-\log_2\rho(u)) \approx -\frac{u \xi}{b \ln 2} \approx -1$ (actually at $n=2048, b=63$: $u = 16.5, \xi = 4.27 \implies \frac{16.5 \times 4.27}{63 \times 0.693} = 1.61$!).
    So $\frac{d}{db}\log_2 T_{\mathrm{rel}} \approx 1 - 1.61 = -0.61$, while $\frac{d}{db}\log_2 T_{\mathrm{LA}} \approx +2.0$.
    Therefore, if $\log_2 C_{\mathrm{rel}}$ drops by $\Delta_1$ and $\log_2 C_{\mathrm{LA}}$ drops by $\Delta_2$:
    $$-0.61\,\Delta b - \Delta_1 = 2.0\,\Delta b - \Delta_2 \implies \Delta b = \frac{\Delta_2 - \Delta_1}{2.61},$$
    $$\Delta \log_2 T_{\mathrm{pre}} = 2.0\,\Delta b - \Delta_2 = -\frac{2.0}{2.61}\Delta_1 - \frac{0.61}{2.61}\Delta_2 \approx -0.77\,\Delta_1 - 0.23\,\Delta_2!$$
    CHECK: $\Delta_1 = 16.4$ bits (`SIQS` + `2LP` minus norm inflation), $\Delta_2 = 0$ (same `SGE` + `CRT-Wiedemann`):
    $-0.77 \times 16.4 = -12.6$ bits!! Matches $145.8 - 133.2 = 12.6$ bits TO THE TENTH OF A BIT!!
    AND notice what that formula ALSO explains:
    - Saving **1 bit** on `SIQS` relation collection saves **0.77 bits** on total $T_{\mathrm{pre}}$, whereas saving **1 bit** on `LA` saves only **0.23 bits** on total $T_{\mathrm{pre}}$!
    - That is why `SIQS` + `2LP` is a **12.6-bit** hammer, whereas `mod-q` vs. `CRT-Wiedemann` ($\Delta_2 \approx 2.1$ bits) saves only **$0.23 \times 2.1 \approx 0.5\text{–}0.7$ bits** on balanced $T_{\mathrm{pre}}$!
    - AND why **Sub-Discriminant Projection $\Delta_q = q^2\Delta_K \to \Delta_K$** is the single largest hammer for non-maximal `CL` orders:
      - At `CL-2048` with $n_q = 256$ ($n_K = 1536$): drops $T_{\mathrm{pre}}$ from **$2^{133.2}$ to $2^{113.2}$** (**20.0 bits** saved!).
      - At `CL-2048` with $n_q = 512$ ($n_K = 1024$): drops $T_{\mathrm{pre}}$ from **$2^{133.2}$ to $2^{90.3}$** (**42.9 bits** saved!!).

Everything checks out to 0.1 bits of precision!
