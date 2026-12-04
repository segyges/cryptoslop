# Branch 46 Hand Verification Scratchpad

## 1. Fixed $m \in \{2, 3, 4, 5, 6\}$ Arithmetic Verification

### 1.1 Exact Asymptotic Exponents
Storage $S = B = Q^\beta$ ($\beta \in [0, 1/m]$), $Q = p^m$, $N = \log_2 Q$.
- Direct Preprocessed Semaev ($r = m$, $V = \mathbb{F}_p$):
  - $p_{\mathrm{direct}} = \frac{(2B)^m}{m!\, Q} = \frac{2^m}{m!} Q^{m\beta - 1}$.
  - $T_{\mathrm{direct}}(\beta) = C_{\mathrm{solve}}(m) \cdot \frac{m!}{2^m} Q^{1 - m\beta}$, exponent $\tau_0(\beta) = 1 - m\beta$.
- Generic `AI-GGM` (Hellman tables): $\tau_{\mathrm{GGM}}(\beta) = \frac{1-\beta}{2}$.
  - Crossover $\tau_0(\beta) = \tau_{\mathrm{GGM}}(\beta)$: $1 - m\beta = \frac{1-\beta}{2} \implies 2 - 2m\beta = 1 - \beta \implies \beta_{\mathrm{GGM}}^*(m) = \frac{1}{2m - 1}$.
    - $m=2$: $1/3 = 0.3333$, $\tau = 1/3$.
    - $m=3$: $1/5 = 0.2000$, $\tau = 2/5 = 0.4000$.
    - $m=4$: $1/7 = 0.1429$, $\tau = 3/7 = 0.4286$.
    - $m=5$: $1/9 = 0.1111$, $\tau = 4/9 = 0.4444$.
    - $m=6$: $1/11 = 0.0909$, $\tau = 5/11 = 0.4545$.
- Equal-cost point $S = T_{\mathrm{online}}$: $\beta = 1 - m\beta \implies \beta_{\mathrm{eq}}(m) = \frac{1}{m+1}$.
  - $m=2$: $1/3$. $m=3$: $1/4$. $m=4$: $1/5$. $m=5$: $1/6$. $m=6$: $1/7$.
- Unpreprocessed Gaudry + DLP: $\tau_{\mathrm{DLP}}(m) = \frac{2(m-1)}{m^2}$.
  - $m=2$: $1/2 = 0.500$. $m=3$: $4/9 = 0.444$. $m=4$: $3/8 = 0.375$. $m=5$: $8/25 = 0.320$. $m=6$: $5/18 = 0.278$.
  - Crossover $\tau_0(\beta) = \tau_{\mathrm{DLP}}(m)$: $\beta_{\mathrm{DLP}}^*(m) = \frac{m^2 - 2m + 2}{m^3}$.
    - $m=2$: $2/8 = 1/4$.
    - $m=3$: $5/27 \approx 0.1852$.
    - $m=4$: $10/64 = 5/32 = 0.15625$.
    - $m=5$: $17/125 = 0.1360$.
    - $m=6$: $26/216 = 13/108 \approx 0.1204$.
- Online 1-LP and 2-LP:
  - 1-LP: $\tau_1(\beta) = 1 - \frac{1}{2m} - (m-1)\beta$. Crosses $\tau_0(\beta)$ at $\beta = \frac{1}{2m}$, where BOTH equal $1/2$. For $\beta < \frac{1}{2m}$, $\tau_1(\beta) > 1/2$.
  - 2-LP: $\tau_2(\beta) = 1 - \frac{1}{m} - (m-2)\beta$. Crosses $\tau_0(\beta)$ and $\tau_1(\beta)$ at $\beta = \frac{1}{2m}$, where ALL THREE equal $1/2$. For $\beta < \frac{1}{2m}$, $\tau_2(\beta) > 1/2$.
  - Hence for $\beta < \frac{1}{2m}$, $k$-LP ($k \in \{0, 1, 2\}$) NEVER beats $Q^{1/2}$!

### 1.2 Concrete Bit-Length Crossovers (in $\mathbb{F}_p$-multiplications)
From Branch `31`:
- Pollard-$\rho$: $T_\rho(N) = 5.3 \mu_m 2^{0.5 N}$ $\mathbb{F}_p$-mults.
  - $\log_2(5.3 \mu_m)$:
    - $m=2$ ($\mu_2 = 3$): $\log_2(15.9) = 3.99$.
    - $m=3$ ($\mu_3 = 6$): $\log_2(31.8) = 4.99$.
    - $m=4$ ($\mu_4 = 9$): $\log_2(47.7) = 5.58$.
    - $m=5$ ($\mu_5 = 15$): $\log_2(79.5) = 6.31$.
    - $m=6$ ($\mu_6 = 18$): $\log_2(95.4) = 6.58$.
- Generic `AI-GGM` at storage $S = Q^\beta$: $T_{\mathrm{GGM}}(N, \beta) \approx 5.3 \mu_m 2^{\frac{1-\beta}{2} N}$ $\mathbb{F}_p$-mults.
- Preprocessed Direct Semaev at $\beta = 1/m$ ($S = \frac{1}{2} Q^{1/m}$, $T_{\mathrm{online}} = \frac{m!}{2^m} C_{\mathrm{solve}}(m)$):
  - Trial factor $\log_2(m!/2^m)$:
    - $m=2$: $2/4 = 0.5 \implies -1.00$.
    - $m=3$: $6/8 = 0.75 \implies -0.42$.
    - $m=4$: $24/16 = 1.5 \implies +0.58$.
    - $m=5$: $120/32 = 3.75 \implies +1.91$.
    - $m=6$: $720/64 = 11.25 \implies +3.49$.
  - $C_{\mathrm{solve}}(m)$ bracket $[\log_2 M^{2.807}, \log_2 M^3]$:
    - $m=2$ ($M=10$, deg 4 univ): $\log_2 C \le 7.0$, so $\log_2 T_{\mathrm{on}} \le 6.0$.
      - vs. $\rho$ ($0.5 N + 3.99$): $0.5 N \ge 2.0 \implies N^* \approx 4$ bits (all cryptographic sizes!).
      - vs. `AI-GGM` at $\beta=1/2$ ($0.25 N + 3.99$): $0.25 N \ge 2.0 \implies N^* \approx 8$ bits!
    - $m=3$ ($M=286$, $\log_2 M = 8.160$): $\log_2 M^{2.807} = 22.90$, $\log_2 M^3 = 24.48$.
      - $\log_2 T_{\mathrm{on}} \in [22.48, 24.06]$.
      - vs. $\rho$ ($0.5 N + 4.99$): $0.5 N \ge [17.49, 19.07] \implies N^* \in [35, 38]$ bits.
      - vs. `AI-GGM` at $\beta=1/3$ ($\frac{1}{3} N + 4.99$): $\frac{1}{3} N \ge [17.49, 19.07] \implies N^* \in [53, 57]$ bits.
      - Equal-cost $\beta=1/4$ vs. `AI-GGM` ($\frac{3}{8} N + 4.99$ vs. $\frac{1}{4} N + [22.48, 24.06]$): $\frac{1}{8} N \ge [17.49, 19.07] \implies N^* \in [140, 153]$ bits.
    - $m=4$ ($M=40920$, $\log_2 M = 15.320$): $\log_2 M^{2.807} = 43.00$, $\log_2 M^3 = 45.96$.
      - $\log_2 T_{\mathrm{on}} \in [43.58, 46.54]$.
      - vs. $\rho$ ($0.5 N + 5.58$): $0.5 N \ge [38.00, 40.96] \implies N^* \in [76, 82]$ bits.
      - vs. `AI-GGM` at $\beta=1/4$ ($\frac{3}{8} N + 5.58$): $\frac{3}{8} N \ge [38.00, 40.96] \implies N^* \in [101, 109]$ bits.
      - Equal-cost $\beta=1/5$ vs. `AI-GGM` ($\frac{2}{5} N + 5.58$ vs. $\frac{1}{5} N + [43.58, 46.54]$): $\frac{1}{5} N \ge [38.00, 40.96] \implies N^* \in [190, 205]$ bits.
    - $m=5$ ($M=2.56 \times 10^7$, $\log_2 M = 24.61$): $\log_2 M^{2.807} = 69.08$, $\log_2 M^3 = 73.83$.
      - $\log_2 T_{\mathrm{on}} \in [70.99, 75.74]$.
      - vs. $\rho$ ($0.5 N + 6.31$): $0.5 N \ge [64.68, 69.43] \implies N^* \in [129, 139]$ bits.
      - vs. `AI-GGM` at $\beta=1/5$ ($\frac{2}{5} N + 6.31$): $\frac{2}{5} N \ge [64.68, 69.43] \implies N^* \in [162, 174]$ bits.
      - Equal-cost $\beta=1/6$ vs. `AI-GGM` ($\frac{5}{12} N + 6.31$ vs. $\frac{1}{6} N + [70.99, 75.74]$): $\frac{1}{4} N \ge [64.68, 69.43] \implies N^* \in [259, 278]$ bits.
    - $m=6$ ($S_7$, $M=6.65 \times 10^{10}$, $\log_2 M = 35.95$): $\log_2 M^{2.807} = 100.91$, $\log_2 M^3 = 107.86$.
      - $\log_2 T_{\mathrm{on}} \in [104.40, 111.35]$.
      - vs. $\rho$ ($0.5 N + 6.58$): $0.5 N \ge [97.82, 104.77] \implies N^* \in [196, 210]$ bits.
      - vs. `AI-GGM` at $\beta=1/6$ ($\frac{5}{12} N + 6.58$): $\frac{5}{12} N \ge [97.82, 104.77] \implies N^* \in [235, 251]$ bits.
    - $m=6$ (subfield $V=\mathbb{F}_{p^2}$, $r=3, S_4$, $\beta=1/3$, $S=\frac{1}{2}Q^{1/3}$):
      - $\mathbb{F}_{p^2}$-mult $= 3$ $\mathbb{F}_p$-mults ($\log_2 3 = 1.58$), so $\log_2 T_{\mathrm{on}} \in [24.06, 25.64]$.
      - vs. $\rho$ ($0.5 N + 6.58$): $0.5 N \ge [17.48, 19.06] \implies N^* \in [35, 38]$ bits.
      - vs. `AI-GGM` at $\beta=1/3$ ($\frac{1}{3} N + 6.58$): $\frac{1}{3} N \ge [17.48, 19.06] \implies N^* \in [52, 57]$ bits.
      - Equal-cost $\beta=1/4$ vs. `AI-GGM` ($\frac{3}{8} N + 6.58$ vs. $\frac{1}{4} N + [24.06, 25.64]$): $\frac{1}{8} N \ge [17.48, 19.06] \implies N^* \in [140, 152]$ bits.
    - $m=4$ (subfield $V=\mathbb{F}_{p^2}$, $r=2, S_3$, $\beta=1/2$, $S=\frac{1}{2}Q^{1/2}$):
      - $\log_2 T_{\mathrm{on}} \le 6.0 + 1.58 = 7.6$.
      - vs. $\rho$: $N^* \approx 4$ bits; vs. `AI-GGM`: $N^* \approx 8$ bits.

## 2. Growing $m = (\ln Q)^\alpha$ Verification
- GHS-Jacobian ($g = c_0 m$, $S = L_Q[\beta, c_S]$):
  - $d_F = \frac{\ln S}{\ln p} = \Theta((\ln Q)^{\beta + \alpha - 1} (\ln\ln Q)^{1-\beta}) \to \infty$ iff $\beta \ge 1 - \alpha$ (at $\beta = 1-\alpha$, $(\ln\ln Q)^{1-\beta} \to \infty$ already!).
  - $u = g / d_F = \frac{c_0 \ln Q}{\ln S} = \frac{c_0}{c_S} \left(\frac{\ln Q}{\ln\ln Q}\right)^{1-\beta}$.
  - $\ln u = (1 - \beta + o(1)) \ln\ln Q$.
  - $u \ln u = \left(\frac{c_0(1-\beta)}{c_S} + o(1)\right) (\ln Q)^{1-\beta} (\ln\ln Q)^\beta$.
  - Hence $T_{\mathrm{online}}^{\mathrm{GHS}} = L_Q[1 - \beta, \frac{c_0(1-\beta)}{c_S}]$.
  - At $\beta = 1/2, c_S = \sqrt{c_0/2}$: $T_{\mathrm{online}} = L_Q[1/2, \sqrt{c_0/2}]$ (exact $2\times$ exponent halving vs. unpreprocessed $L_Q[1/2, \sqrt{2 c_0}]$).
  - At $\beta > 1/2$: strictly breaks $L_Q[1/2]$!
  - At $\beta = 1$ ($S = Q^\delta$): $d_F = \delta m$, $u = c_0/\delta = O(1)$, $T_{\mathrm{online}} = \mathrm{poly}(\log Q)$, $T_{\mathrm{pre}} = \tilde{O}(Q^{2\delta})$!
- Semaev/Diem (100% of curves, $S = L_Q[\beta, c_S]$):
  - Prime $m$: valid for $\beta > \max(\alpha, 1-\alpha)$, $r^* = \lceil \frac{\ln Q}{\ln S} \rceil$, $\ln T_{\mathrm{online}} = \Theta(m r^*) = \Theta\!\left(\frac{(\ln Q)^{1+\alpha-\beta}}{(\ln\ln Q)^{1-\beta}}\right)$.
    - Breaks $L_Q[1/2]$ iff $\beta > \max(1-\alpha, \alpha + 1/2)$ (requires $\alpha < 1/2$).
  - Composite $m$ (with divisor $m_2^* = \lceil \frac{\ln Q}{\ln S} \rceil \le m$, requires $\beta \ge 1-\alpha$):
    - $\ln T_{\mathrm{online}} = \left(\frac{\omega \ln 2}{c_S^2} + o(1)\right) \left(\frac{\ln Q}{\ln\ln Q}\right)^{2(1-\beta)}$.
    - Strictly beats $L_Q[1/2, c]$ ($\forall c > 0$) ALREADY at $\beta = 3/4$ (where $\ln T_{\mathrm{online}} = \Theta(\sqrt{\ln Q / \ln\ln Q})$!), and for all $\beta \in [3/4, 1)$.
    - At $\beta = 1$ ($S = Q^\delta$): $m_2^* = \lceil 1/\delta \rceil = O(1)$, $T_{\mathrm{online}} = \mathrm{poly}(\log Q)$!
