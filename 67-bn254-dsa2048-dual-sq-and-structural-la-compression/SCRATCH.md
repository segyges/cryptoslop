# Branch 67 Scratchpad — Pure Hand Arithmetic & Sanity Checks

## 1. Attack 1: Dual-Side Special-q Quantitative Audit

### 1.1 BN254 Parameters (from Branch 54)
- b = 51.3, delta_L = 5, ell = 56.3, lambda = 4 (lambda + 1 = 5).
- Single-side g-side special-q on [L/4, L] (w_g = 2, w_f = 0):
  - u_f = 8.46, u_g' = 8.40.
  - Dickman slope xi(8.43) ~= ln(8.43) + ln(ln(8.43)) = 2.132 + 0.757 = 2.889?
    WAIT A SECOND! Check exact -d(log_2 rho(u))/du!
    From Branch 54:
    log_2 rho(7) = -20.125
    log_2 rho(8) = -24.883  (diff = -4.758)
    log_2 rho(9) = -29.874  (diff = -4.991)
    log_2 rho(10) = -35.071 (diff = -5.197)
    So at u = 8.43: -d(log_2 rho)/du ~= 4.98!
    In natural log: -d(ln rho)/du = 4.98 * ln 2 = 3.452!
    (Yes! Because xi(u) ~= ln(u ln u) + 1 = 2.132 + 0.757 + 0.56 = 3.45! My earlier 3.45 was RIGHT!)
  - Let's check beta_norm = (-d log_2 rho / du) / b = 4.98 / 51.3 = 0.09708 bits per norm-bit.
  - Ambient-volume marginal gain coefficient:
    Sigma_amb = (lambda_f * xi(u_f) + lambda_g * xi(u_g')) / (b ln 2)
              = (4 * 3.45 + 1 * 3.45) / (51.3 * 0.69315)
              = 17.25 / 35.558 = 0.4851.
    (Note: in log_2, 5 * 0.09708 = 0.4854 bits of smoothness per bit of s_amb — identical!)
  - Duplicate factor D_1(w_g, w_f) = 1 + gamma_box * c_eta * (m_g * w_g + k_f * w_f) / delta_L.
    - Check calibration at w_g = 2, w_f = 0, delta_L = 5, m_g = 1.2, k_f = 1.3, gamma_box = 0.7, c_eta = 1.15:
      gamma_box * c_eta / delta_L = 0.805 / 5 = 0.161.
      D_g(2, 0) = 1 + 0.161 * (2.4) = 1.386 (Branch 54: 1.40; 1% match!).
    - Optimal single-side w_g^*:
      Maximize 0.4854 * log_2(w_g) - 0.0971 * (w_g / 2) - log_2(1 + 0.1932 * w_g).
      Derivative wrt w_g (times ln 2):
      0.4854 / w_g - 0.03365 - 0.1932 / (1 + 0.1932 * w_g) = 0.
      Check at w_g = 3.0:
      0.4854/3 - 0.03365 - 0.1932/1.5796 = 0.1618 - 0.03365 - 0.1223 = +0.00585 (~0!).
      Check at w_g = 3.2:
      0.4854/3.2 - 0.03365 - 0.1932/1.6182 = 0.1517 - 0.03365 - 0.1194 = -0.00135 (~0!).
      So w_g^* ~= 3.15!
      Gain of w_g = 3.15 vs w_g = 2.0:
      0.4854 * log_2(3.15/2) - 0.0971 * (1.15/2) - log_2(1.6086/1.3864)
      = 0.4854 * 0.6554 - 0.0558 - log_2(1.1603)
      = 0.3181 - 0.0558 - 0.2145 = +0.0478 bits (0.05 bits!).
  - Now check dual-side marginal derivative at w_g^* = 3.15, w_f = 0^+ (with theta_f = eps, w_f = eps * w_g^*):
    - Ambient gain: +0.4851 * eps.
    - Cross-side duplicate penalty on g-side:
      - (0.161 * 1.3 * 3.15 / 1.6086) * eps = -(0.6593 / 1.6086) * eps = -0.4099 * eps.
    - Yield-ratio penalty -(1 - Y_f / Y_g) * eps:
      At w_f -> 0^+, q_f = L (which is +w_g^*/2 = +1.575 bits larger than q_g,avg -> +0.153 bits).
      Convexity penalty of f-side (u_f' = 7.38, u_g = 9.49 vs 8.46, 8.40):
      -log_2 rho(7.38) - log_2 rho(9.49) = 21.90 + 32.40 = 54.30 vs 54.00 -> -0.30 bits.
      Net Y_f / Y_g ~= 2^{-0.15} = 0.901 -> -(1 - 0.901) = -0.099 * eps.
    - Sum of marginal slope: +0.4851 - 0.4099 - 0.099 = -0.0238 < 0!
    - Thus dual-side on BN254 is STRICTLY SUBOPTIMAL (0.00 bits gain; at theta = 0.5, w_g = w_f = 3, net LOSS of +0.10 bits in sieve yield, plus 2-core Poisson excess loss!).
  - Even in the best-case lower bound on box overlap (gamma_box = 0.5 -> cross-dup = -0.293):
    slope = +0.485 - 0.293 - 0.099 = +0.093, which at optimal theta_f^* ~= 0.15 yields <= 0.01 bits!

### 1.2 DSA-2048 Parameters (from Branch 56)
- d = 6, ell = 54.5, b = 49.5, delta_L = 5.
- Algebraic special-q: u_r = 6.66, u_a' = 7.88.
  - xi(u_r) = 3.08, xi(u_a') = 3.35. (Check: -d log_2 rho / du at 6.66 is ~4.45 -> *ln2 = 3.08; at 7.88 is ~4.83 -> *ln2 = 3.35.)
  - Ambient volume exponents: E_eff = 0.5 * sqrt(V_amb), so log_2|N_r| has +0.5 s_amb, log_2|N_a| has +3.0 s_amb.
  - Sigma_amb = (3.0 * 3.35 + 0.5 * 3.08) / (54.5 * 0.69315) = (10.05 + 1.54) / 37.777 = 11.59 / 37.777 = 0.3068!
- Rational special-q: u_r' = 5.67, u_a = 8.88.
  - -log_2 rho(5.67) ~= 11.461 + 0.67*(15.635-11.461) - 0.11*0.32 = 11.461 + 2.797 - 0.035 = 14.22.
  - -log_2 rho(8.88) ~= 24.883 + 0.88*(29.874-24.883) - 0.05*0.23 = 24.883 + 4.392 - 0.012 = 29.26.
  - Sum = 43.48 vs algebraic sq: -log_2 rho(6.66) - log_2 rho(7.88) = 18.57 + 24.30 = 42.87.
  - Convexity penalty = +0.61 bits! (Even with +1.5 bits from q_r = L at w_r -> 0^+, 1.5 * 4.45/54.5 = +0.12 bits, so net yield gap is >= 0.49 bits -> Y_r/Y_a <= 2^{-0.49} = 0.712, so -(1 - Y_r/Y_a) <= -0.288!)
- Cross-side duplicate penalty on algebraic sq (k_r ~= 1.1, w_a^* ~= 2.5, D_a ~= 1.48):
  - (0.161 * 1.1 * 2.5 / 1.48) = -0.299.
- Sum of marginal slope on DSA-2048:
  +0.307 - 0.299 - 0.288 = -0.280 << 0!
  STRICT KILL on DSA-2048!

### 1.3 Poisson 2-Core Excess Convexity Check
- For a prime with Poisson(mu) incidences, net 2-core excess is g(mu) = mu - 1 + e^{-mu}.
- g'(mu) = 1 - e^{-mu} > 0, g''(mu) = e^{-mu} > 0 (strictly convex!).
- For fixed sum mu_1 + mu_2 = 5:
  - Single-side (4, 1): (3 + e^{-4}) + (0 + e^{-1}) = 3 + 0.0183 + 0.3679 = 3.3862.
  - Dual-side (2.5, 2.5): 2*(1.5 + e^{-2.5}) = 2*(1.5 + 0.0821) = 3.1642.
  - Loss of 6.6% in net 2-core excess!

---
## 2. Attack 2: SGE ODE & Oversieving Checks

### 2.1 SGE Merge Table (from k=2 to k=10)
- Initial 2-core: N_1, w_1 = 22.
- Markowitz order-statistic alpha_k (for Gamma(3) row-weight dist):
  alpha_2 = 0.72, alpha_3 = 0.60, alpha_4 = 0.52, alpha_5 = 0.48, alpha_6 = 0.45, alpha_8 = 0.41, alpha_10 = 0.38.
- Exact local exponent: beta(k) = 1 / (1 + (k - 2) * alpha_k - (k - 1)/w).
  - k = 2: beta = 1 / (1 - 1/40) ~= 1.025 (free!). N: 1.00 -> 0.40, w: 22 -> 55.
  - k = 3: 1 + 0.60 - 2/80 = 1.575 -> beta = 0.635. N: 0.40 -> 0.267 (x 2/3), w: 55 * (1.5)^1.575 = 55 * 1.894 = 104.
    N^2 w ratio vs k=2: (2/3)^2 * 1.894 = 0.4444 * 1.894 = 0.842 (-0.25 bits).
  - k = 4: 1 + 2(0.52) - 3/150 = 2.02 -> beta = 0.495. N: 0.267 -> 0.200 (x 3/4), w: 104 * (4/3)^2.02 = 104 * 1.788 = 186.
    N^2 w ratio vs k=3: (3/4)^2 * 1.788 = 0.5625 * 1.788 = 1.006 (+0.01 bits — GLOBAL MIN!).
  - k = 5: 1 + 3(0.48) - 4/250 = 2.424 -> beta = 0.413. N: 0.200 -> 0.160 (x 4/5), w: 186 * (5/4)^2.424 = 186 * 1.718 = 320.
    N^2 w ratio vs k=4: (4/5)^2 * 1.718 = 0.64 * 1.718 = 1.099 (+0.14 bits!).
  - k = 6: 1 + 4(0.45) - 5/420 = 2.788 -> beta = 0.359. N: 0.160 -> 0.133 (x 5/6), w: 320 * (6/5)^2.788 = 320 * 1.662 = 532.
    N^2 w ratio vs k=5: (5/6)^2 * 1.662 = 0.6944 * 1.662 = 1.154 (+0.21 bits; cum +0.35 bits!).
  - k = 8: avg 1 + (k-2)alpha_k ~= 3.32 -> beta = 0.301. N: 0.133 -> 0.100 (x 3/4), w: 532 * (4/3)^3.32 = 532 * 2.599 = 1383.
    N^2 w ratio vs k=6: (3/4)^2 * 2.599 = 1.462 (+0.55 bits; cum +0.90 bits!).

### 2.2 BN254 Shift (Delta_w = 34)
- At k=4 (w=186): N^2 (w+34) = 0.0400 * 220 = 8.800.
- At k=4.5 (N=0.178, w=244): N^2 (w+34) = 0.03168 * 278 = 8.808 (virtually identical! Minimum at w ~= 220-250, saving <= 0.02 bits vs w = 200!).
- At k=5 (N=0.160, w=320): N^2 (w+34) = 0.0256 * 354 = 9.062 (+0.04 bits worse).
- Check SGE-8 fallacy: going from rho=5 (w=200) to rho=8 (w=350) requires avg beta = ln(1.6)/ln(1.75) = 0.840, impossible since beta(w) <= 0.495 for w >= 186! At fixed excess, w=350 only reaches rho = 5 * (350/200)^0.42 = 6.32, NOT 8.0!

### 2.3 Oversieving Criterion
- C_gamma(b; Phi) = Phi * T_rel(b) + gamma * Phi^{-2 gamma_over} * T_LA(b).
- At b = b_econ^*(gamma), gamma * T_LA / T_rel = |s'(b^*)| / ell'(b^*).
- dC_gamma / dPhi |_{Phi=1} < 0  <==>  2 * gamma_over > ell'(b^*) / |s'(b^*)| ~= 2 / |s'(b^*)|  <==>  gamma_over > 1 / |s'(b^*)|.
- Empirical/analytical gamma_over ~= 0.35 - 0.42.
- BN254:
  - gamma = 1 (b=51.2): |s'| ~= 0.55 -> 1/|s'| = 1.82 >> 0.42 (FAILS!).
  - gamma = 10^3 (b=47.9): |s'| ~= 1.25 -> 1/|s'| = 0.80 > 0.42 (FAILS!).
  - gamma = 10^4 (b=46.9): |s'| ~= 1.50 -> 1/|s'| = 0.67 > 0.42 (FAILS!).
- DSA-2048:
  - gamma = 1 (ell=54.5): |s'| ~= 1.40 -> 1/|s'| = 0.71 > 0.42 (FAILS!).
  - gamma = 10^2 (ell=50.0): |s'| ~= 2.10 -> 1/|s'| = 0.48 > 0.42 (MARGINAL / FAILS!).
  - gamma = 10^3 (ell=48.0): |s'| ~= 2.60 -> 1/|s'| = 0.385 < 0.42 (tiny <= 0.05-0.1 bit gain at Phi ~= 1.3!).

---
## 3. Attack 3: BW vs BL vs Hybrid & Schirokauer Audit

### 3.1 Block Wiedemann vs Block Lanczos over 256-bit F_q
- Asymmetric BW (m=128, n=8 or m=256, n=16):
  - c_BW = 2 + n/m = 2.0625.
  - SpMV cost per row: w_eff = 234 (BN254 radix-u) or 200 (DSA-2048).
  - Step 3 linear-combination cost: n*N mults per iter * (N/n) iters = N^2 full mults = 64 N^2 adds.
    Effective per-SpMV cost: (2.0625 * w_eff + 64) adds/row-iter!
    - BN254: 2.0625 * 234 + 64 = 482.6 + 64 = 546.6 adds/N^2.
    - DSA-2048: 2.0625 * 200 + 64 = 412.5 + 64 = 476.5 adds/N^2.
- Plain/Block Lanczos (b_BL >= 1) over 256-bit F_q:
  - 2 SpMVs per iter (M and M^T) -> c_BL = 2.000.
  - Inner products & 3-term recurrence: >= 4 b_BL N^2 full mults = 256 b_BL N^2 adds!
  - Even at b_BL = 1:
    - BN254: 2.0 * 234 + 256 = 724 adds/N^2 (+0.41 bits WORSE than BW!).
    - DSA-2048: 2.0 * 200 + 256 = 656 adds/N^2 (+0.46 bits WORSE than BW!).
  - At b_BL = 4: 2.0 * 200 + 1024 = 1424 adds/N^2 (+1.58 bits WORSE!).
  - Plus: ZERO inter-cluster parallelism (1 stream vs n=8-16 independent streams), 2N global all-reduces, and M + M^T memory/bandwidth overhead!

### 3.2 Hybrid Sparse-Dense / Strassen-Wiedemann
- Threshold: omega / (1 + beta_bar) < 2  <==>  beta_bar > (omega - 2)/2.
  - Strassen (omega = 2.8074): requires beta_bar > 0.4037 all the way to w = N_dense.
  - Impossible since beta(k) <= 0.359 for k >= 6 (w >= 532) and beta_bar <= 0.25 over [200, N_dense]!
  - At realistic beta_bar = 0.25:
    - BN254 (N_0 = 2^41): N_dense = (2^41)^0.8 * 200^0.2 = 2^{32.8 + 1.53} = 2^{34.33}.
      Dense RAM = 256 * 2^{68.66} = 2^{76.66} bits = 1.46 * 10^{10} PB (vs 2.3 PB!).
      Strassen ops = 6 * (2^{34.33})^{2.8074} * 2^{15} = 2^{2.58 + 96.38 + 15} = 2^{114.0} bit-ops (+14 bits WORSE!).
    - DSA-2048 (N_0 = 2^43.06): N_dense = 2^{36.0}.
      Strassen ops = 2^{118.6} bit-ops (+15.2 bits WORSE!).

### 3.3 Unified Synthesis Table — Exact Maximum Bits Saved
- BN254 (reconciling Branch 52 radix-u LA + Branch 54 audited 12D special-q + exact SGE/BW/SM):
  - Branch 54 realistic baseline (12-bucket Horner LA, w_eff=904, c_BW=3.0, Sp-q g-side (2LP_f, 3LP_g)): 2^{104.0} bit-ops (b=51.3).
  - Adding Branch 52's Phi_12 radix-u + Asym BW (-2.49 bits in LA, sensitivity 0.22 -> -0.55 bits in T_pre): 2^{103.45} bit-ops (b=51.8).
  - Attack 1 (Dual-side special-q): 0.00 bits (strictly suboptimal; single-side w_g^*=3.15 saves <= 0.05 bits).
  - Attack 2 (SGE w^*=240 vs 200 + oversieving): <= 0.02 bits (oversieving strictly suboptimal; SGE-8 at w=350 exposed as +0.10 bits WORSE at fixed excess!).
  - Attack 3 (BW vs BL/Hybrid + Zero-Overhead SM): saves 0.00 bits vs ideal BW (prevents +0.41 to +2.42 bits of BL/naive-SM regression!).
  - Net combined BN254 audited balanced floor: 2^{103.4} bit-ops (realistic, SGE w=200-240, B_add=512); 2^{103.2} (lazy-add B_add=256).
  - Note: Revising Branch 54's SGE-8 hard floor upward by +0.25 bits (since rho=8 at w=350 is unattainable without oversieving!) while applying Branch 52's radix-u + Asym BW (-0.55 bits) pins the true BN254 balanced floor at **2^{103.2} bit-ops** (and 2^{106.1}-2^{107.3} at gamma=10^3-10^4)!
- DSA-2048 (from Branch 56):
  - Branch 56 baseline (c_BW = 3.0, w = 200, alg special-q, 3LP, ell = 54.5): 2^{104.5} bit-ops (T_rel = 2^{103.6}, T_LA = 2^{103.4}, 13.2 PB RAM).
  - Adding Asym BW (c_BW: 3.0 -> 2.0625, -0.54 bits in LA, sensitivity sigma/(2+sigma) = 1.4/3.4 = 0.41 -> -0.22 bits in T_pre): **2^{104.3} bit-ops** (ell = 54.7, 15.0 PB RAM).
  - Attack 1 (Dual-side special-q): 0.00 bits (strict kill: -0.28 slope!).
  - Attack 2 (SGE w^*=190 vs 200 + oversieving): 0.00 bits at gamma=1 (<= 0.1 bits at gamma >= 10^3).
  - Attack 3 (BW vs BL/Hybrid + Zero-Overhead SM): 0.00 bits vs ideal Asym BW (prevents +0.46 to +0.96 bits of BL/naive-SM regression!).
  - Net combined DSA-2048 balanced floor: **2^{104.3} bit-ops** (and 2^{107.0} at gamma=10^2, ell=50.0, 630 TB RAM).
