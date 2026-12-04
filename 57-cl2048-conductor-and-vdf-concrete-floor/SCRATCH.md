# Branch 57 Scratch Calculations — Exact Concrete Floors for `CL-2048` & `VDF-1827/2048`

## 1. Exact Calibration Baseline (Matching Branch 50's Exact Dickman $\rho(u)$ Table)

From `50/SCRATCH.md` (verified to $\pm 0.2$ bits via $\rho(u)/\rho(u-1) \approx e^{-\xi(u-1/2)}$ anchored at exact $\rho(10) = 2.770\times 10^{-11}$ [$35.07$b], $\rho(12) = 1.420\times 10^{-14}$ [$46.00$b]):

| $u$ | $\xi(u)$ | $-\log_2\rho(u)$ | Step $\Delta_u = \frac{\xi(u-1/2)}{\ln 2}$ |
| :---: | :---: | :---: | :---: |
| 10 | 3.615 | 35.07 | — |
| 11 | 3.74 | 40.52 | 5.31 (from 10.5) |
| 12 | 3.854 | 46.00 | 5.48 |
| 13 | 3.96 | 51.64 | 5.64 |
| 14 | 4.057 | 57.43 | 5.79 |
| 15 | 4.145 | 63.35 | 5.92 |
| 16 | 4.228 | 69.39 | 6.04 |
| 17 | 4.305 | 75.55 | 6.16 |
| 18 | 4.377 | 81.81 | 6.26 |
| 19 | 4.445 | 88.18 | 6.37 |
| 20 | 4.509 | 94.64 | 6.46 |

Check $u = 18 \to 19$: $\xi(18.5) \approx 4.412 \implies 4.412/0.69315 = 6.365 \implies 81.81 + 6.37 = 88.18$.
Check $u = 19 \to 20$: $\xi(19.5) \approx 4.478 \implies 4.478/0.69315 = 6.460 \implies 88.18 + 6.46 = 94.64$.
Check $u = 9$: $\xi(9.5) \approx 3.55 \implies 3.55/0.69315 = 5.12 \implies 35.07 - 5.12 = 29.95$.
Check $u = 8$: exact $\rho(8) = 3.232\times 10^{-8} \implies 24.88$ (step $5.07$).

Also:
- Factor base size (already folding $\mathfrak{p}_p \leftrightarrow \overline{\mathfrak{p}}_p$ into 1 column per split rational prime $p \le B$):
  $$\log_2 t(b) = b - \log_2 b - 0.47.$$
- Exact `CL-2048` effective discriminant sizes $n_K = n_{\mathrm{full}} - 2 n_q$:
  - `CL-2048` ($n_q = 512$): $n_K = 2048 - 1024 = \mathbf{1024}$ bits.
  - `CL-2048` ($n_q = 384$): $n_K = 2048 - 768 = \mathbf{1280}$ bits.
  - `CL-2048` ($n_q = 256$): $n_K = 2048 - 512 = \mathbf{1536}$ bits.
  - `CL-1536` (maximal / small $q$): $n_K = \mathbf{1536}$ bits (and `CL-1536` with $n_q=256$ gives $n_K = \mathbf{1024}$ bits!).
  - `CL-1024` (maximal / small $q$): $n_K = \mathbf{1024}$ bits.
  - `VDF-1827`: $n_K = \mathbf{1827}$ bits.
  - `VDF-2048`: $n_K = \mathbf{2048}$ bits.

Let's compute $E_{1/2}(1280)$ too!
- $n = 1280$: $\ln X = 1280 \times 0.693147 = 887.228$, $\ln\ln X = \ln(887.228) = 6.78810$.
- Product $= 887.228 \times 6.78810 = 6022.59$, $\sqrt{} = 77.6054$, $\times 1.442695 = \mathbf{111.96}$ bits!

---

## 2. Exact `kLP` ($k = 0, 1, 2, 3$) Yield & Percolation Calculations

Formula (proved in Theorem 2):
For factor base $B = 2^b$, large-prime bound $L = 2^\lambda B$ ($\delta = \lambda/b$), and sieve norm $N_{\mathrm{sieve}} = 2^{m_{\mathrm{sieve}}}$ ($u_0 = m_{\mathrm{sieve}}/b$):
- $P_j(\lambda)/P_0 = \frac{1}{j!} \idotsint_{[1, 1+\delta]^j} \frac{\rho(u_0 - \sum_{i=1}^j t_i)}{\rho(u_0)} \prod_{i=1}^j \frac{dt_i}{t_i} \approx \frac{1}{j!} I(\delta, \xi_j)^j$,
  where $I(\delta, \xi) = \frac{e^{\xi(1+\delta)} - e^{\xi}}{\xi(1 + \delta/2)}$ and $\xi_j = \xi\bigl(u_0 - \frac{j}{2}(1+\delta/2)\bigr)$.
- Exact net relation-collection speedup over `0LP` (by rank-nullity $E \ge t(B) + V_{\mathrm{LP}} = t(L)$):
  $$\eta_k(\lambda) = \frac{1 + \lambda/b}{2^\lambda} \sum_{j=0}^k \frac{P_j(\lambda)}{P_0}.$$

Let's evaluate $\eta_2^* = \max_\lambda \eta_2(\lambda)$ and $\eta_3^* = \max_\lambda \eta_3(\lambda)$ at every target $n_K$!

### (a) $n_K = 1024$ ($b \approx 43$, $m_{\mathrm{sieve}} = 512 + 19 = 531$, $u_0 = 12.35$)
- $\xi_1 = \xi(11.8) = 3.83 \implies e^{\xi_1} = 46.1$.
- $\xi_2 = \xi(11.3) = 3.77 \implies e^{\xi_2} = 43.4$.
- $\xi_3 = \xi(10.8) = 3.71 \implies e^{\xi_3} = 40.9$.
- Check $\lambda = 2$ ($\delta = 0.0465$):
  * $I_1 = \frac{46.1(e^{0.178}-1)}{3.83 \times 1.023} = \frac{46.1 \times 0.195}{3.92} = 2.29$.
  * $I_2 = \frac{43.4(e^{0.175}-1)}{3.77 \times 1.023} = 2.15$.
  * $I_3 = \frac{40.9(e^{0.173}-1)}{3.71 \times 1.023} = 2.02$.
  * `2LP`: $1 + 2.29 + \frac{1}{2}(2.15)^2 = 5.60 \implies \eta_2(2) = \frac{1.0465}{4}(5.60) = 1.47\times$ ($0.55$ bits).
  * `3LP`: $5.60 + \frac{1}{6}(2.02)^3 = 6.97 \implies \eta_3(2) = \frac{1.0465}{4}(6.97) = 1.82\times$ ($0.87$ bits).
- Check $\lambda = 3$ ($\delta = 0.0698$):
  * $I_1 = \frac{46.1(e^{0.267}-1)}{3.83 \times 1.035} = \frac{46.1 \times 0.306}{3.96} = 3.56$.
  * $I_2 = \frac{43.4(e^{0.263}-1)}{3.77 \times 1.035} = 3.34$.
  * $I_3 = \frac{40.9(e^{0.259}-1)}{3.71 \times 1.035} = 3.14$.
  * `2LP`: $1 + 3.56 + 5.58 = 10.14 \implies \eta_2(3) = \frac{1.070}{8}(10.14) = 1.36\times$ ($0.44$ bits).
  * `3LP`: $10.14 + 5.16 = 15.30 \implies \eta_3(3) = \frac{1.070}{8}(15.30) = \mathbf{2.05\times}$ ($\mathbf{1.03}$ bits).
- Check $\lambda = 4$ ($\delta = 0.0930$):
  * $I_1 = 4.95$, $I_2 = 4.64$, $I_3 = 4.35$.
  * `3LP`: $1 + 4.95 + 10.76 + 13.72 = 30.43 \implies \eta_3(4) = \frac{1.093}{16}(30.43) = \mathbf{2.08\times}$ ($\mathbf{1.06}$ bits).
- Note: if $b = 41$ ($u_0 = 12.95$, $\xi_1 = 3.91, e^{\xi_1} = 49.9$):
  * $\eta_2^* \approx 1.65\times$ ($0.72$ bits), $\eta_3^* \approx 2.48\times$ ($1.31$ bits).

### (b) $n_K = 2048$ ($b \approx 65$, $m_{\mathrm{sieve}} = 1024 + 19 = 1043$, $u_0 = 16.05$)
- $\xi_1 = \xi(15.5) = 4.19 \implies e^{\xi_1} = 66.0$.
- $\xi_2 = \xi(15.0) = 4.145 \implies e^{\xi_2} = 63.1$.
- $\xi_3 = \xi(14.5) = 4.10 \implies e^{\xi_3} = 60.3$.
- Check $\lambda = 2$ ($\delta = 0.0308$):
  * $I_1 = \frac{66.0 \times 0.138}{4.19 \times 1.015} = 2.14$, $I_2 = 2.04$, $I_3 = 1.94$.
  * `2LP`: $1 + 2.14 + 2.08 = 5.22 \implies \eta_2(2) = \frac{1.031}{4}(5.22) = \mathbf{1.35\times}$ ($\mathbf{0.43}$ bits).
  * `3LP`: $5.22 + 1.22 = 6.44 \implies \eta_3(2) = \frac{1.031}{4}(6.44) = 1.66\times$ ($0.73$ bits).
- Check $\lambda = 3$ ($\delta = 0.0462$):
  * $I_1 = 3.31$, $I_2 = 3.15$, $I_3 = 2.99$.
  * `3LP`: $1 + 3.31 + 4.96 + 4.45 = 13.72 \implies \eta_3(3) = \frac{1.046}{8}(13.72) = \mathbf{1.79\times}$ ($\mathbf{0.84}$ bits).
- Check $\lambda = 4$ ($\delta = 0.0615$):
  * $I_1 = 4.55$, $I_2 = 4.33$, $I_3 = 4.10$.
  * `3LP`: $1 + 4.55 + 9.37 + 11.49 = 26.41 \implies \eta_3(4) = \frac{1.062}{16}(26.41) = 1.75\times$ ($0.81$ bits).

WAIT A SECOND! Look at the consistency across all $n_K \in [1024, 2048]$:
- At the **new** higher $b^*$ (shifted up by $\sim +2$ bits because of our faster `LA`!), $e^{\xi}/b$ is slightly smaller ($\sim 1.02\text{–}1.08$), so:
  - Honest **`2LP`**: $\log_2 \eta_2^* \approx \mathbf{0.4\text{–}0.7}$ bits (peaking at $\lambda = 2$).
  - Honest **`3LP`**: $\log_2 \eta_3^* \approx \mathbf{0.8\text{–}1.2}$ bits (peaking at $\lambda = 3\text{–}4$), gaining **$+0.4\text{–}0.5$ bits** over honest `2LP`!
- **WAIT A SECOND!** What about optimizing the **`SIQS` sieve half-width $M$** (using MitM-SIQS / 2D lattice sieving)?
  Let's check!
  - Branch 50 used $M = 2^{20}$ (norm $\frac{n}{2} + 19$ bits, per-location cost $2^6$ bit ops).
  - If we use **2D Gauss-reduced / `SIQS` elliptic sieving** with $M_{\mathrm{eff}} = 2^{16}$ (norm $\frac{n}{2} + 15$ bits, saving **4 bits** in the sieve norm, while still giving $2M = 2^{17}$ points per polynomial—still amortizing small-prime initialization completely, and using bucket/MitM-SIQS for large primes):
    * At $n = 2048, b = 65$: $\Delta u = -4/65 = -0.0615 \implies \Delta(-\log_2\rho) = -0.0615 \times 6.04 = \mathbf{-0.37}$ bits!
    * At $n = 1024, b = 43$: $\Delta u = -4/43 = -0.0930 \implies \Delta(-\log_2\rho) = -0.0930 \times 5.55 = \mathbf{-0.52}$ bits!
  - PLUS the 2D primitive ellipse factor ($\frac{\pi}{6} \approx 0.524$ vs. 1D average $\frac{2}{3} \approx 0.667$, another $0.35$ bits in norm $\implies \sim 0.05$ bits in $-\log_2\rho$)!
  - Let's be conservative and keep $M = 2^{16}$ ($m_{\mathrm{sieve}} = \frac{n}{2} + 15$, saving $4$ bits in norm = $0.37\text{–}0.52$ bits in $T_{\mathrm{rel}}$) AND check per-location sieve cost:
    At $M = 2^{16}$, $\sum_{p \le B} \frac{2}{p} \approx \ln\ln B \approx 3.8\text{–}4.2$ hits/location $\times$ 8-bit add $= 2^5$ bit ops/location; with `3LP` threshold passing only $\rho(u_0 - 3.2) \ll 2^{-34}$ locations, cofactorization is $< 1\%$ of sieve cost, so $C_{\mathrm{sieve}} \approx 2^{5.5}$ bit ops/location (vs. Branch 50's $2^6$, a conservative $0.5$-bit refinement).

---

## 3. Exact `LA` Cost Model: Sparse-Accumulate `Wiedemann-Dixon` $\mathbb{Z}$-LIF vs. `Mod-q`

Let's double-check EVERY number in our new `LA` model vs. Branch 50!
- `SGE` dimension cut: $t_{\mathrm{red}} = t/4$ ($\log_2 t_{\mathrm{red}} = \log_2 t - 2$), average row weight $w_{\mathrm{red}} = 128 = 2^7$ (for `2LP`), or $w_{\mathrm{red}} = 160 \approx 2^{7.32}$ (for `3LP`, accounting honestly for the $\sim 1.25\times$ merge-weight inflation from `3LP` cycles!).
- Scalar matrix-vector multiply $M \mathbf{v} \bmod p$ ($64$-bit prime $p$) with **small-entry sparse accumulation** ($|M_{ij}| \le 4$ on $>95\%$ of entries):
  - Inner loop: $\approx 2 \times 64 = 128$ bit ops per nonzero entry (add/sub/shift of 64-bit accumulators).
  - End-of-row modular reduction mod 64-bit $p$: $2^{11}$ bit ops divided by $w_{\mathrm{red}} \ge 128$ entries $= 16$ bit ops/entry.
  - Total per nonzero entry: $144 \approx \mathbf{2^{7.17}}$ bit ops! (vs. Branch 50's $2^{11}$, saving **$3.83$ bits**!)
- **Sparse-Accumulate `Wiedemann-Dixon` $\mathbb{Z}$-LIF** ($r_0 = 1$ primary lift + `G1` $h^*$ certification; $k = \lceil(n_K + b)/64\rceil$ 64-bit digits; $f_{\min}(z) \bmod p$ computed ONCE in $2$ passes + $k$ lifting passes $= k + 2$ passes):
  $$\log_2 T_{\mathrm{LA}}^{\mathrm{WD\text{-}\mathbb{Z}}} = \log_2(k + 2) + \log_2 w_{\mathrm{red}} + 2\log_2 t_{\mathrm{red}} + 7.17 = 2\log_2 t + \log_2(k+2) + 10.49 \quad (\text{with } w_{\mathrm{red}} = 160).$$
  Let's compute the constant $C_{\mathrm{LA}}^{\mathrm{WD\text{-}\mathbb{Z}}} = \log_2(k+2) + 10.49$ for each $n_K$:
  - $n_K = 1024$ ($b \approx 43 \implies k = \lceil 1067/64 \rceil = 17$, $k+2 = 19$, $\log_2 19 = 4.25$): **$2\log_2 t + 14.74$** (vs. Branch 50's $2\log_2 t + 20.2$, saving **$5.46$ bits**!).
  - $n_K = 1280$ ($b \approx 49 \implies k = \lceil 1329/64 \rceil = 21$, $k+2 = 23$, $\log_2 23 = 4.52$): **$2\log_2 t + 15.01$**.
  - $n_K = 1536$ ($b \approx 55 \implies k = \lceil 1591/64 \rceil = 25$, $k+2 = 27$, $\log_2 27 = 4.75$): **$2\log_2 t + 15.24$** (vs. Branch 50's $2\log_2 t + 20.7$, saving **$5.46$ bits**!).
  - $n_K = 1827$ ($b \approx 61 \implies k = \lceil 1888/64 \rceil = 30$, $k+2 = 32$, $\log_2 32 = 5.00$): **$2\log_2 t + 15.49$** (vs. Branch 50's $2\log_2 t + 21.0$, saving **$5.51$ bits**!).
  - $n_K = 2048$ ($b \approx 65 \implies k = \lceil 2113/64 \rceil = 34$, $k+2 = 36$, $\log_2 36 = 5.17$): **$2\log_2 t + 15.66$** (vs. Branch 50's $2\log_2 t + 21.1$, saving **$5.44$ bits**!).
- **Sparse-Accumulate `Mod-q` Block Wiedemann** ($n_q = 256$-bit known prime $q \mid h(\Delta_K)$; 2 passes; $2 \times 256 + 2^{15}/160 \approx 717 \approx 2^{9.49}$ bit ops/nonzero):
  $$\log_2 T_{\mathrm{LA}}^{\bmod q} = 1 + 7.32 + 2(\log_2 t - 2) + 9.49 = \mathbf{2\log_2 t + 13.81}$$
  (vs. Branch 50's $2\log_2 t + 19.0$, saving **$5.19$ bits**; and only $0.9\text{–}1.8$ bits below `Wiedemann-Dixon` $\mathbb{Z}$-LIF!).

---

## 4. Exact Balanced Optimization ($T_{\mathrm{rel}} = T_{\mathrm{LA}}$) for EVERY Target

Relation-collection formula (`SIQS-M16` + `3LP` + honest `ECM`):
$$\log_2 T_{\mathrm{rel}}^{\mathrm{3LP}}(n_K, b) = \log_2 t(b) + \bigl(-\log_2\rho(u_0)\bigr) - \log_2 \eta_3^* + 5.5, \qquad u_0 = \frac{n_K/2 + 15}{b}.$$
Also compute **Honest Branch 50 (`SIQS-M20` + Honest `2LP` + Branch 50 `LA`)** so we can isolate:
1. Correction of Branch 50's optimistic `2LP` ($+1.2$ to $+1.5$ bits),
2. Gain from `3LP` + `M=2^{16}` + `C_sieve=2^{5.5}` ($-1.1$ to $-1.3$ bits in $T_{\mathrm{rel}}$),
3. Gain from Sparse-Accumulate `Wiedemann-Dixon` $\mathbb{Z}$-LIF ($-5.5$ bits in $T_{\mathrm{LA}} \implies -1.3$ to $-1.6$ bits in $T_{\mathrm{pre}}$)!

### Target 1: $n_K = 1024$ (`CL-1024`, `CL-1536` w/ $256$b $q$, `CL-2048` w/ $512$b $q$)
Here $m_{\mathrm{sieve}} = 512 + 15 = 527$, $\log_2 \eta_3^* = 1.05$, so $\log_2 C_{\mathrm{rel}} = 5.5 - 1.05 = 4.45$.
- Try $b = 43.0$:
  * $\log_2 t = 43.0 - 5.43 - 0.47 = 37.10$.
  * $u_0 = 527 / 43.0 = 12.256 \implies -\log_2\rho(12.256) = 46.00 + 0.256 \times 5.64 = 47.44$.
  * $\log_2 T_{\mathrm{rel}} = 37.10 + 47.44 + 4.45 = 88.99$.
  * $\log_2 T_{\mathrm{LA}}^{\mathrm{WD\text{-}\mathbb{Z}}} = 2(37.10) + 14.74 = 88.94$.
  * **EXACT BALANCE at $b^* = 43.0$: $\log_2 T_{\mathrm{pre}} = \mathbf{89.0}$ bits!** (vs. Branch 50's $90.3$: **$-1.3$ bits** net, or **$-2.7$ bits** vs. honest-`2LP` Branch 50!)
  * `LA`-RAM: $M_{\mathrm{RAM}} = 8 w_{\mathrm{red}} t_{\mathrm{red}} = 320 t \approx 2^{8.32} \cdot 2^{37.10} = \mathbf{2^{45.4}}$ bytes ($\approx 46$ TB).
- Mod-$256$-$q$ (`+13.81`): $b^* = 43.4$, $\log_2 t = 37.49$, $u_0 = 12.14$, $-\log_2\rho = 46.80$, $\log_2 T_{\mathrm{rel}} = 88.74$, $\log_2 T_{\mathrm{LA}} = 88.79 \implies \mathbf{88.8}$ bits.
- Asymmetric $AT$-optimal ($\kappa(b_{AT}^*) = 2$; at $b = 43$, $\kappa = \frac{12.26 \times 3.88}{43 \times 0.693} = 1.60$, so $b_{AT}^* \approx 38.5$):
  * $b = 38.5$: $\log_2 t = 32.76$, $u_0 = 527/38.5 = 13.69$, $-\log_2\rho = 55.63$, $\log_2 T_{\mathrm{rel}} = 92.84$ ($+3.8$b), `LA`-RAM $= 2^{41.1}$ bytes ($-4.3$b, **2.2 TB**!), $\log_2(AT) = 133.9$ vs. $134.4$.
  * Even better, $b = 40.0$ (mild RAM-cap): $\log_2 t = 34.21$, $u_0 = 13.175$, $-\log_2\rho = 52.65$, $\log_2 T_{\mathrm{rel}} = 91.31$ ($+2.3$b), `LA`-RAM $= 2^{42.5}$ bytes ($-2.9$b, **6.2 TB**!), $T_{\mathrm{LA}} = 83.2$ (negligible!).

### Target 2: $n_K = 1280$ (`CL-2048` w/ $384$b $q$)
Here $m_{\mathrm{sieve}} = 640 + 15 = 655$, $\log_2 \eta_3^* = 1.00$, so $\log_2 C_{\mathrm{rel}} = 4.50$.
- Try $b = 49.0$:
  * $\log_2 t = 49.0 - 5.61 - 0.47 = 42.92$.
  * $u_0 = 655 / 49.0 = 13.367 \implies -\log_2\rho(13.367) = 51.64 + 0.367 \times 5.79 = 53.76$.
  * $\log_2 T_{\mathrm{rel}} = 42.92 + 53.76 + 4.50 = 101.18$.
  * $\log_2 T_{\mathrm{LA}}^{\mathrm{WD\text{-}\mathbb{Z}}} = 2(42.92) + 15.01 = 100.85$.
- Try $b = 49.15$:
  * $\log_2 t = 43.07$, $u_0 = 13.327$, $-\log_2\rho = 53.53$, $\log_2 T_{\mathrm{rel}} = 101.10$, $\log_2 T_{\mathrm{LA}} = 101.15$.
  * **EXACT BALANCE at $b^* = 49.1$: $\log_2 T_{\mathrm{pre}} = \mathbf{101.1}$ bits!**
  * `LA`-RAM: $2^{8.32 + 43.07} = \mathbf{2^{51.4}}$ bytes ($\approx 3.0$ PB).
  * (Branch 50 equivalent for $n_K = 1280$: $b = 46.8$, $\log_2 t = 40.78$, $u_0 = 659/46.8 = 14.08$, $-\log_2\rho = 57.90$, $\log_2 T_{\mathrm{rel}} = 102.2$, $\log_2 T_{\mathrm{LA}} = 102.0 \implies 102.1$ bits; our gain is **$-1.0$ bits** over Branch 50, **$-2.4$ bits** over honest-`2LP`!)

### Target 3: $n_K = 1536$ (`CL-2048` w/ $256$b $q$, or `CL-1536` maximal)
Here $m_{\mathrm{sieve}} = 768 + 15 = 783$, $\log_2 \eta_3^* = 0.95$, so $\log_2 C_{\mathrm{rel}} = 4.55$.
- Try $b = 54.8$:
  * $\log_2 t = 54.8 - 5.78 - 0.47 = 48.55$.
  * $u_0 = 783 / 54.8 = 14.288 \implies -\log_2\rho(14.288) = 57.43 + 0.288 \times 5.92 = 59.13$.
  * $\log_2 T_{\mathrm{rel}} = 48.55 + 59.13 + 4.55 = 112.23$.
  * $\log_2 T_{\mathrm{LA}}^{\mathrm{WD\text{-}\mathbb{Z}}} = 2(48.55) + 15.24 = 112.34$.
  * **EXACT BALANCE at $b^* = 54.75$: $\log_2 T_{\mathrm{pre}} = \mathbf{112.3}$ bits!** (vs. Branch 50's $113.2$: **$-0.9$ bits** net, **$-2.3$ bits** vs. honest-`2LP` Branch 50!)
  * `LA`-RAM: $2^{8.32 + 48.50} = \mathbf{2^{56.8}}$ bytes ($\approx 128$ PB).
- Mod-$256$-$q$: $b^* = 55.3$, $\log_2 t = 49.04$, $\log_2 T_{\mathrm{pre}} = \mathbf{111.9}$ bits.

### Target 4: $n_K = 1827$ (`VDF-1827` / `CL-1827` maximal)
Here $m_{\mathrm{sieve}} = 913.5 + 15 = 928.5$, $\log_2 \eta_3^* = 0.90$, so $\log_2 C_{\mathrm{rel}} = 4.60$.
- Try $b = 60.8$:
  * $\log_2 t = 60.8 - 5.93 - 0.47 = 54.40$.
  * $u_0 = 928.5 / 60.8 = 15.271 \implies -\log_2\rho(15.271) = 63.35 + 0.271 \times 6.04 = 64.99$.
  * $\log_2 T_{\mathrm{rel}} = 54.40 + 64.99 + 4.60 = 123.99$.
  * $\log_2 T_{\mathrm{LA}}^{\mathrm{WD\text{-}\mathbb{Z}}} = 2(54.40) + 15.49 = 124.29$.
- Try $b = 60.65$:
  * $\log_2 t = 54.25$, $u_0 = 15.309$, $-\log_2\rho = 65.22$, $\log_2 T_{\mathrm{rel}} = 124.07$, $\log_2 T_{\mathrm{LA}} = 123.99$.
  * **EXACT BALANCE at $b^* = 60.7$: $\log_2 T_{\mathrm{pre}} = \mathbf{124.0}$ bits!** (vs. Branch 50's $124.9$: **$-0.9$ bits** net, **$-2.3$ bits** vs. honest-`2LP` Branch 50!)
  * `LA`-RAM: $2^{8.32 + 54.30} = \mathbf{2^{62.6}}$ bytes ($\approx 7.1$ EB).
- Mod-$256$-$q$: $b^* = 61.3$, $\log_2 T_{\mathrm{pre}} = \mathbf{123.6}$ bits.

### Target 5: $n_K = 2048$ (`VDF-2048` maximal)
Here $m_{\mathrm{sieve}} = 1024 + 15 = 1039$, $\log_2 \eta_3^* = 0.85$, so $\log_2 C_{\mathrm{rel}} = 4.65$.
- Try $b = 65.0$:
  * $\log_2 t = 65.0 - 6.02 - 0.47 = 58.51$.
  * $u_0 = 1039 / 65.0 = 15.985 \implies -\log_2\rho(15.985) = 69.39 - 0.015 \times 6.04 = 69.30$.
  * $\log_2 T_{\mathrm{rel}} = 58.51 + 69.30 + 4.65 = 132.46$.
  * $\log_2 T_{\mathrm{LA}}^{\mathrm{WD\text{-}\mathbb{Z}}} = 2(58.51) + 15.66 = 132.68$.
- Try $b = 64.9$:
  * $\log_2 t = 58.41$, $u_0 = 16.009$, $-\log_2\rho = 69.45$, $\log_2 T_{\mathrm{rel}} = 132.51$, $\log_2 T_{\mathrm{LA}} = 132.48$.
  * **EXACT BALANCE at $b^* = 64.9$: $\log_2 T_{\mathrm{pre}} = \mathbf{132.5}$ bits!** (vs. Branch 50's $133.2$: **$-0.7$ bits** net, **$-2.1$ bits** vs. honest-`2LP` Branch 50!)
  * `LA`-RAM: $2^{8.32 + 58.41} = \mathbf{2^{66.7}}$ bytes ($\approx 123$ EB).
- Mod-$256$-$q$: $b^* = 65.6$, $\log_2 t = 59.10$, $u_0 = 15.838$, $-\log_2\rho = 68.41$, $\log_2 T_{\mathrm{rel}} = 132.16$, $\log_2 T_{\mathrm{LA}} = 132.01 \implies \mathbf{132.1}$ bits.
- **Check Honest-`2LP` Branch 50 at $n_K = 2048$** (to isolate every bit!):
  * Branch 50 had $\log_2 C_{\mathrm{rel}} = 6.0 - 2.5 = 3.5$, $m_{\mathrm{sieve}} = 1043$, $\log_2 C_{\mathrm{LA}} = 21.1 \implies b^* = 62.5, \log_2 T_{\mathrm{pre}} = 133.2$.
  * Replace Branch 50's optimistic `2LP` ($2.5$b) with honest `2LP` ($0.6$b, a $+1.9$b penalty in $C_{\mathrm{rel}}$):
    $\Delta \log_2 T_{\mathrm{pre}} = +0.77 \times 1.9 = +1.46 \implies \mathbf{134.6}$ bits!
  * Now apply our **3 improvements** on top of Honest-`2LP` Branch 50 ($134.6$ bits):
    1. `3LP` vs. honest `2LP` ($-0.4$b in $C_{\mathrm{rel}}$, $+0.32$b in $w_{\mathrm{red}}$): $-0.77(0.4) + 0.23(0.32) = \mathbf{-0.24}$ bits.
    2. `SIQS` $M = 2^{16}$ + $C_{\mathrm{sieve}} = 2^{5.5}$ ($-0.87$b in $C_{\mathrm{rel}}$): $-0.77(0.87) = \mathbf{-0.67}$ bits.
    3. Sparse-Accumulate `Wiedemann-Dixon` $\mathbb{Z}$-LIF ($-5.75$b in $C_{\mathrm{LA}}$): $-0.23(5.75) = \mathbf{-1.32}$ bits.
    * Total gain over Honest-`2LP` Branch 50: $-0.24 - 0.67 - 1.32 = \mathbf{-2.23}$ bits ($134.6 - 2.2 = \mathbf{132.4\text{–}132.5}$ bits — EXACT MATCH!!).
- **Check Asymmetric $AT$-optimal at $n_K = 2048$:**
  * At $b^* = 64.9$, $\kappa = \frac{16.01 \times 4.23}{64.9 \times 0.693} = 1.50$.
  * Setting $\kappa(b_{AT}^*) = 2.0$ gives $b_{AT}^* \approx 64.9 \sqrt{1.50/2.0} = 56.2$!
  * Check $b = 56.2$:
    - $\log_2 t = 56.2 - 5.81 - 0.47 = 49.92$.
    - $u_0 = 1039 / 56.2 = 18.488 \implies -\log_2\rho(18.488) = 81.81 + 0.488 \times 6.37 = 84.92$.
    - $\log_2 \eta_3^*$ at $b=56.2, u_0=18.5$ ($e^\xi = 82, e^\xi/b = 1.46$): $\log_2\eta_3^* \approx 1.7$ bits! So $\log_2 C_{\mathrm{rel}} = 3.8$.
    - $\log_2 T_{\mathrm{rel}} = 49.92 + 84.92 + 3.8 = \mathbf{138.6}$ bits ($+6.1$ bits in time),
    - `LA`-RAM $= 2^{8.32 + 49.92} = \mathbf{2^{58.2}}$ bytes (**$-8.5$ bits / $360\times$ smaller RAM!**),
    - $\log_2 T_{\mathrm{LA}} = 2(49.92) + 15.66 = 115.5$ bits (17 bits below $T_{\mathrm{rel}}$!).
    - Net $\log_2(AT)$: $138.6 + 58.2 = \mathbf{196.8}$ vs. time-optimal $132.5 + 66.7 = \mathbf{199.2}$ (**$-2.4$ bits in $AT$-cost!**).
  * Also check a **moderate RAM-cap** ($b = 60.0$):
    - $\log_2 t = 53.62$, $u_0 = 17.317$, $-\log_2\rho = 77.53$, $\log_2 \eta_3^* \approx 1.2$, $\log_2 C_{\mathrm{rel}} = 4.3$,
    - $\log_2 T_{\mathrm{rel}} = 53.62 + 77.53 + 4.3 = \mathbf{135.5}$ bits ($+3.0$b), `LA`-RAM $= \mathbf{2^{61.9}}$ bytes (**$-4.8$b / $28\times$ smaller RAM!**), $\log_2(AT) = \mathbf{197.4}$.
