# Branch 34 — Concrete Classical vs. `L1` Quantum Bit-Security Crossover for `Module-SVP` / `Module-SIS` / `Module-LWE` / `NTRU`

## Executive Verdict: `PROVED`

- **Closed-Form Concrete Classical Costs Across All Three Families (`Theorems 1–3`, `[Proved]` algebraically; heuristic GSA/Core-SVP constants flagged explicitly):** Combining `27` Thms 1–3, Micciancio–Regev BKZ saturation, Wagner's $2^a$-tree (`GBA`), and primal uSVP / dual-FFT (`MATZOV`), we derive closed-form classical bit-costs across `NTRU` (standard, overstretched, Hermitian), `Module-SIS`, and `Module-LWE` (`ML-KEM-512/768/1024` reproduced by hand to the exact Core-SVP block sizes $\beta = 406, 624, 874$, i.e., $118.7, 182.5, 255.6$ classical bits and $107.7, 165.5, 231.9$ Grover bits).
- **Exact `Module-SIS` BKZ-vs.-Wagner Boundary (`Theorem 2`, `[Proved]`):** BKZ-$\beta$ saturates at $\mathbb{Z}$-dimension $d_{\mathrm{SIS}}^* = \frac{2kn\log_2 q}{\log_2\beta_{\mathrm{SIS}}}$ (ignoring extra columns $mn > d_{\mathrm{SIS}}^*$), whereas Wagner's $2^a$-tree scales as $\log_2 T_{\mathrm{GBA}} = a + \frac{kn\log_2 q}{a+1}$. Wagner beats BKZ **if and only if** $a + 1 > \frac{(\log_2\beta_{\mathrm{SIS}})^2}{2c_{\mathrm{cl}}\log_2(\beta_{\mathrm{BKZ}}/(2\pi e))}$—which for $\ell_2$-`Module-SIS` is **impossible** whenever $\log_2\beta_{\mathrm{SIS}} \ge 4c_{\mathrm{cl}}\log_2(\beta_{\mathrm{BKZ}}/(2\pi e)) \approx 1.170\log_2(\beta_{\mathrm{BKZ}}/(2\pi e))$ (due to the support cap $2^a \le \beta_{\mathrm{SIS}}^2$), and otherwise occurs precisely above the explicit column-density threshold $m > m_{\mathrm{crit}}$.
- **`ML-KEM` Concrete Immunity to `L1` (`Theorem 4(1)`, `[Proved]`):** On `ML-KEM-512/768/1024` ($n=256, k=2,3,4$), `L1`'s exponent factor $(k^4 + k^2\log_2 n)^2$ evaluates to **$2{,}304$**, **$23{,}409$**, and **$147{,}456$** respectively. For `L1` ($2^{C_{\mathrm{L1}}(k^4+k^2\log_2 n)^2}$) to merely tie classical Core-SVP BKZ, its hidden leading constant must satisfy $C_{\mathrm{L1}} \le \mathbf{0.0515}$ (`ML-KEM-512`), $\mathbf{0.00780}$ (`ML-KEM-768`), and $\mathbf{0.00173}$ (`ML-KEM-1024`). Even at the wildly optimistic $C_{\mathrm{L1}} = 0.01$, `L1` loses to classical BKZ on `ML-KEM-768` ($234$ vs. $182.5$ bits) and `ML-KEM-1024` ($1{,}475$ vs. $255.6$ bits); at $C_{\mathrm{L1}} = 0.1$, `L1` loses on all three.
- **Exact Lambert-$W$ Crossover Curves $n^*(k, C_{\mathrm{L1}})$ (`Theorem 4(2)`, `[Proved]`):** Against classical Core-SVP BKZ on polynomial-$q$ `Module-LWE` ($q = n^2, \sigma = 1$), `L1` crosses below classical BKZ at a **unique** ring degree $n^*(k, C_{\mathrm{L1}}) = A(t^*)^2$ with $t^* = -\frac{2}{\ln 2}W_{-1}\!\left(-\frac{\ln 2}{2\sqrt{A\cdot 2^{k^2}}}\right)$ and $A = \frac{C_{\mathrm{L1}} k^3}{\kappa} = \Theta(C_{\mathrm{L1}} k^3)$, scaling as **$\Theta(C_{\mathrm{L1}} k^7)$**. At $C_{\mathrm{L1}} = 1.0$, `L1` does not beat classical BKZ until $n^* \approx \mathbf{14{,}500}$ ($k=2$), $\mathbf{96{,}700}$ ($k=3$), and $\mathbf{415{,}000}$ ($k=4$)—and on Hermitian Rank-2 `NTRU` not until $n^* \approx \mathbf{68{,}900}$ ($2^{17}$).

---

## 1. Main Findings, Theorems & Self-Contained Proofs

Throughout, let $n = 2^{\ell-1} \ge 4$, $K = \mathbb{Q}(\zeta_{2n})$, $O_K = \mathbb{Z}[x]/(x^n+1)$, $R_q = O_K/qO_K$, and module rank $k \ge 2$. Under the standard Geometric Series Assumption (GSA) and Chen's root Hermite factor for BKZ-$\beta$ ($\beta \ge 50$),
$$\log_2 \delta_\beta = \frac{\log_2\!\left(\frac{\beta}{2\pi e}\right) + \frac{1}{\beta}\log_2(\pi\beta)}{2(\beta-1)}, \qquad \log_2(2\pi e) \approx 4.0942, \qquad \log_2\pi \approx 1.6515.$$
In the `Core-SVP` model (single SVP-$\beta$ call), the classical BDGL spherical-LSH sieving exponent is $c_{\mathrm{cl}} = \frac{1}{2}\log_2(3/2) \approx 0.29248$, the Grover-sieving exponent is $c_{\mathrm{q}} = \frac{1}{2}\log_2(13/9) \approx 0.26529$, and the rigorous worst-case ADRS15 exponent is $c_{\mathrm{rig}} = 1.0$ (with Slide-$\beta$ worst-case factor $\Gamma_{\mathrm{Slide}}(\beta, d) \le 2\sqrt{d}\,\beta^{\frac{d-1}{2(\beta-1)}}$).

---

### 1.1 Rank-2 `NTRU` & Hermitian `NTRU`: Closed-Form Classical Bit-Cost (`Theorem 1`)

Let $M_h = O_K\binom{q}{0} \oplus O_K\binom{h}{1}$ ($\mathbb{Z}$-dim $2n$, $\det = q^n$) contain secret $s = \binom{g}{f}$ with coordinate std dev $\sigma$, canonical infinity norm $M_s = \max(\|f\|_\infty^{\mathrm{can}}, \|g\|_\infty^{\mathrm{can}})$, and algebraic norm $\nu = \max(|N(f)|^{1/n}, |N(g)|^{1/n})$.

**Theorem 1 (`[Proved]` algebraically; `[Under Standard GSA / Core-SVP Model]` for $c_{\mathrm{cl}}$ and $\delta_\beta$).** *Combining `27` Thms 1–3, the tightest concrete classical bit-cost $\log_2 T_{\mathrm{cl}}^{\mathrm{NTRU}}(n, q, \sigma)$ divides into three regimes:*
1. **Standard Rank-2 `NTRU` ($h \in R_q$, $q = \mathrm{poly}(n) = n^C$, $\sigma = \Theta(n^{\delta_\sigma})$):** *Using optimal projected lattice dimension $d^* = \min\!\left(2n, \lfloor\sqrt{n\log_2 q / \log_2\delta_\beta}\rceil\right)$ and $O_L$-Module-BKZ with $\mu_{2d}$-orbit BDGL sieving (`27` Thm 1, $d = 2^{\lfloor\log_2(\beta/r)\rfloor}$),*
   $$\log_2 T_{\mathrm{cl}}^{\mathrm{NTRU}}(n, q, \sigma) = c_{\mathrm{cl}}\,\beta_{\mathrm{NTRU}} - \log_2 d + o(\beta_{\mathrm{NTRU}}),$$
   *where $\beta_{\mathrm{NTRU}}$ is the smallest $\beta \in [2, 2n]$ satisfying $(d^* - 2\beta + 1)\log_2\delta_\beta \le \frac{d^*-n}{d^*}\log_2 q - \log_2(\sigma\sqrt{\beta})$. Setting $r_\beta := \frac{\log_2(\beta/(2\pi e))}{\log_2 n}$ and $s_\beta := \frac{\log_2(\sigma\sqrt{\beta})}{\log_2 n}$, whenever $d^* < 2n$ this satisfies the exact identity*
   $$\frac{\beta_{\mathrm{NTRU}}}{n} = \frac{2 C r_\beta}{(C + r_\beta - s_\beta)^2} + O\!\left(\frac{1}{\log n}\right) \xrightarrow{n\to\infty} \alpha(C, \delta_\sigma) := \frac{2C}{\left(C + \frac{1}{2} - \delta_\sigma\right)^2}.$$
2. **Overstretched `NTRU` ($q = M_s^{\omega(1)}$):** *Tower subfield descent to $L = \mathbb{Q}(\zeta_{2n/d^*})$ with $d^* = 2^{\lfloor\log_2(\frac{\log_2 q}{4\log_2 M_s})\rfloor}$ (`27` Thm 2) achieves $\frac{\beta_{\mathrm{sub}}^*}{\log_2\beta_{\mathrm{sub}}^*} = \Theta\!\left(\frac{n\log_2 M_s}{(\log_2 q)^2}\right)$, collapsing $\log_2 T_{\mathrm{cl}}^{\mathrm{NTRU}}$ to $O(\log n)$ (`P`-time) at $q \ge 2^{\Omega(\sqrt{n\log M_s})}$, while being unconditionally obstructed ($d^* = O(1)$) at `L1`'s $q = \mathrm{poly}(n)$ whenever $\nu = \Omega(n^\delta)$.*
3. **Hermitian Self-Dual `NTRU` ($h \in O_{K^+}/qO_{K^+}$, odd $q$):** *Orthogonal $K^+$-splitting (`27` Thm 3) maps $M_h$ ($\mathbb{Z}$-dim $2n$) in `P` to $M_h^+ \subset (K^+)^2$ ($\mathbb{Z}$-dim $n$, $\det = \frac{1}{2}(2q)^{n/2}$, $\lambda_1(M_h^+) \le 2\lambda_1(M_h)$), halving the block size $\beta_{\mathrm{Herm}} = \frac{1}{2}\beta_{\mathrm{NTRU}} + O(1)$ for **all** odd $q$ (including $q = \mathrm{poly}(n)$):*
   $$\log_2 T_{\mathrm{cl}}^{\mathrm{Herm\text{-}NTRU}}(n, q, \sigma) = \frac{1}{2} c_{\mathrm{cl}}\,\beta_{\mathrm{NTRU}} - \log_2(d/2) + o(\beta_{\mathrm{NTRU}}).$$

*Proof.* **(1)** Keeping $r = d' - n \in [1, n]$ equations of $g \equiv hf \pmod q$ yields a $d'$-dim lattice of volume $q^{d'-n}$. Under GSA, $\|b_{d'-\beta+1}^*\| = \delta_\beta^{2\beta - d' - 1} q^{(d'-n)/d'}$; recovery of the projected secret (norm $\sigma\sqrt{\beta}$) requires $(d'-2\beta+1)\log_2\delta_\beta \le (1 - n/d')\log_2 q - \log_2(\sigma\sqrt{\beta})$. Minimizing $d'\log_2\delta_\beta + \frac{n}{d'}\log_2 q$ over $d' \in [n+1, 2n]$ gives $d^* = \min(2n, \sqrt{n\log_2 q/\log_2\delta_\beta})$. When $d^* < 2n$, substituting $d^*$ turns the inequality into $2\sqrt{n\log_2 q \cdot \log_2\delta_\beta} - 2\beta\log_2\delta_\beta \le \log_2 q - \log_2(\sigma\sqrt{\beta})$. Writing $\beta = \alpha n$, $\log_2 q = C\log_2 n$, and $\log_2\delta_\beta = \frac{r_\beta \log_2 n}{2\alpha n}(1 + O(\frac{1}{\beta}))$, dividing by $\log_2 n$ gives $2\sqrt{\frac{Cr_\beta}{2\alpha}} - r_\beta = C - s_\beta \implies \alpha = \frac{2Cr_\beta}{(C+r_\beta-s_\beta)^2}$. Checking $d^*/n = \sqrt{2\alpha C/r_\beta} = \frac{2C}{C+r_\beta-s_\beta} < 2$ holds whenever $r_\beta > s_\beta$ (in particular as $n \to \infty$, where $r_\beta \to 1, s_\beta \to \frac{1}{2} + \delta_\sigma < 1$). `27` Thm 1 gives the $-\log_2 d$ orbit speedup. **(2)–(3)** Direct from `27` Thms 2–3 (replacing $n \to n/2$ in the GSA condition halves $\beta_{\mathrm{NTRU}}$). $\blacksquare$

---

### 1.2 Dense / Short `Module-SIS`: BKZ vs. Wagner $2^a$-Tree & Representation Technique (`Theorem 2`)

In $\mathrm{Module\text{-}SIS}_{k, m, q, \beta_{\mathrm{SIS}}}$, given $A \in R_q^{k\times m}$ ($m > k$), find $z \in O_K^m \setminus \{0\}$ with $Az \equiv 0 \pmod{qO_K^k}$ and $\|z\|_2 \le \beta_{\mathrm{SIS}}$ (or $\|z\|_\infty \le B$ for $\ell_\infty$-`Module-SIS`). Set $N_{\mathrm{syn}} := kn\log_2 q$ (syndrome bits).

**Theorem 2 (`[Proved]` algebraically; `[Under Standard GSA / GBA Heuristic Models]`).** *Let $mn \ge d_{\mathrm{SIS}}^* := \frac{2kn\log_2 q}{\log_2\beta_{\mathrm{SIS}}}$ (high-density regime, where solutions exist with $\log_2 S_{\mathrm{total}} \ge N_{\mathrm{syn}}$):*
1. **BKZ-$\beta$ / `23` Rank-2 Saturation:** *Zeroing $mn - d'$ coordinates and minimizing $\delta_\beta^{d'-1} q^{kn/d'}$ over $d' \in [kn+1, mn]$ saturates at $d' = d_{\mathrm{SIS}}^*$, yielding $\log_2\delta_\beta = \frac{(\log_2\beta_{\mathrm{SIS}})^2}{4kn\log_2 q}$, independent of $m$ for all $m \ge d_{\mathrm{SIS}}^*/n$. Thus*
   $$\log_2 T_{\mathrm{BKZ}}^{\mathrm{SIS}} = c_{\mathrm{cl}}\,\beta_{\mathrm{BKZ}} + o(\beta_{\mathrm{BKZ}}), \qquad \frac{\beta_{\mathrm{BKZ}}}{\log_2(\beta_{\mathrm{BKZ}}/(2\pi e))} = \frac{2kn\log_2 q}{(\log_2\beta_{\mathrm{SIS}})^2}.$$
   *(`23` Thm 2's Rank-2 reduction matches this $\frac{d^*\log\beta}{\beta}$ exponent while preserving $\mu_{2n}$-orbits for a $-\log_2 n$ offset.)*
2. **Wagner's $2^a$-Tree (`GBA`) & Representation Technique (`HGJ`/`BCJ`):** *Partitioning $mn$ coordinates into $2^a$ blocks and merging lists of size $2^{N_{\mathrm{syn}}/(a+1)}$ solves `Module-SIS` in time/space*
   $$\log_2 T_{\mathrm{GBA}}(a) = a + \frac{kn\log_2 q}{a+1} + O(\log(kn)),$$
   *subject to the exact leaf-entropy feasibility constraints:*
   - *$\ell_\infty$-`Module-SIS` ($z \in \{-B,\dots,B\}^{mn}$):* $\frac{2^a}{a+1} \le \frac{m\log_2(2B+1)}{k\log_2 q}$ and $2^a \le mn$, yielding $a_{\max} = \log_2\!\left(\frac{m\log_2(2B+1)}{k\log_2 q}\right) + O(\log\log m)$ and $\log_2 T_{\mathrm{GBA}}^{\ell_\infty} = \Theta\!\left(\frac{kn\log q}{1 + \log_2(m/k)}\right)$ (down to $2\sqrt{kn\log_2 q}$ at $m = 2^{\Theta(\sqrt{kn\log_2 q})}$).
   - *$\ell_2$-`Module-SIS` ($\|z\|_2 \le \beta_{\mathrm{SIS}}$):* Every integer vector with $\|z\|_2 \le \beta_{\mathrm{SIS}}$ has Hamming weight $w \le \beta_{\mathrm{SIS}}^2$, enforcing the **hard depth cap $a \le 2\log_2\beta_{\mathrm{SIS}}$** alongside $\frac{2^a}{a+1} \le \frac{w\log_2(2e\cdot mn/w)}{kn\log_2 q}$. For binary/ternary `SIS` near the existence threshold ($N_{\mathrm{syn}} \approx \log_2\binom{mn}{w}2^w$), `HGJ`/`BCJ` overlapping-representation trees ($R = \binom{w}{w/2} \approx 2^w$) lower the exponent from MitM's $0.5\,mn$ to $0.337\,mn$ (`HGJ`) / $0.291\,mn$ (`BCJ`).
3. **Exact BKZ-vs.-Wagner Crossover Boundary:** *Neglecting $+a = o(N_{\mathrm{syn}}/(a+1))$, Wagner's $2^a$-tree beats BKZ ($\log_2 T_{\mathrm{GBA}} < \log_2 T_{\mathrm{BKZ}}$) **if and only if***
   $$a + 1 > a_{\mathrm{crit}} + 1 := \frac{(\log_2\beta_{\mathrm{SIS}})^2}{2c_{\mathrm{cl}}\,\log_2(\beta_{\mathrm{BKZ}}/(2\pi e))} \approx \frac{1.7095\,(\log_2\beta_{\mathrm{SIS}})^2}{\log_2(\beta_{\mathrm{BKZ}}/(2\pi e))}.$$
   *Consequently:*
   - *For $\ell_2$-`Module-SIS`, Wagner is **strictly incapable of beating BKZ for any $m$** whenever $\log_2\beta_{\mathrm{SIS}} \ge 4c_{\mathrm{cl}}\log_2(\beta_{\mathrm{BKZ}}/(2\pi e)) \approx 1.170\log_2(\beta_{\mathrm{BKZ}}/(2\pi e))$ (since $a + 1 \le 2\log_2\beta_{\mathrm{SIS}} + 1$). In the short-norm regime below this threshold, Wagner beats BKZ iff $m$ exceeds the column threshold $m_{\mathrm{crit}} = \frac{k\log_2 q}{\log_2(2B+1)} \cdot \frac{2^{a_{\mathrm{crit}}}}{a_{\mathrm{crit}}+1}$ (for $\ell_\infty$) or $\frac{w}{2e\cdot n} 2^{\frac{kn\log_2 q}{w}\cdot \frac{2^{a_{\mathrm{crit}}}}{a_{\mathrm{crit}}+1}}$ (for $\ell_2$).*
   - *At `L1`'s poly-$m$, poly-$q$ regime ($m = \mathrm{poly}(n)$, $\beta_{\mathrm{SIS}} = O(kn)$), both BKZ and Wagner remain **exponential** $2^{\Theta(kn)}$; Wagner only reaches sub-exponential $2^{o(kn)}$ in the ultra-dense regime $m = 2^{\omega(\log n)}$ (where BKZ remains frozen at $2^{\Theta(kn)}$).*

*Proof.* **(1)** Minimizing $d'\log_2\delta_\beta + \frac{kn}{d'}\log_2 q$ sets $(d^*)^2 = \frac{kn\log_2 q}{\log_2\delta_\beta}$ with value $2\sqrt{kn\log_2 q \cdot \log_2\delta_\beta} = \log_2\beta_{\mathrm{SIS}}$, giving $\log_2\delta_\beta = \frac{(\log_2\beta_{\mathrm{SIS}})^2}{4kn\log_2 q}$ and $d_{\mathrm{SIS}}^* = \frac{2kn\log_2 q}{\log_2\beta_{\mathrm{SIS}}}$. Substituting $\log_2\delta_\beta \approx \frac{\log_2(\beta/(2\pi e))}{2\beta}$ yields $\beta_{\mathrm{BKZ}}$. **(2)** Zeroing $\frac{N_{\mathrm{syn}}}{a+1}$ syndrome bits per level across $a$ merges requires leaf size $2^{N_{\mathrm{syn}}/(a+1)} \le S_{\max}$ ($S_{\max} = (2B+1)^{mn/2^a}$ for $\ell_\infty$, $\binom{mn/2^a}{w/2^a}2^{w/2^a}$ for weight-$w$ $\ell_2$), and any nonzero integer coordinate adds $\ge 1$ to $\|z\|_2^2$, forcing $2^a \le w \le \beta_{\mathrm{SIS}}^2$. **(3)** Dividing $\frac{kn\log_2 q}{a+1} < c_{\mathrm{cl}}\cdot \frac{2kn\log_2 q}{(\log_2\beta_{\mathrm{SIS}})^2}\log_2(\beta_{\mathrm{BKZ}}/(2\pi e))$ by $kn\log_2 q$ directly gives $a + 1 > a_{\mathrm{crit}} + 1$; comparing $2\log_2\beta_{\mathrm{SIS}}$ against $a_{\mathrm{crit}}$ yields the $4c_{\mathrm{cl}} \approx 1.170$ wall. $\blacksquare$

---

### 1.3 `Module-LWE` (`ML-KEM` & Large-$n$): Concrete Primal uSVP + Dual-FFT (`Theorem 3`)

For $\mathrm{Module\text{-}LWE}_{k, m, q, \sigma}$ over $R_q$ ($N = kn$ secret coordinates, $m_{\mathrm{sam}} \le mn$ LWE samples, noise/secret std dev $\sigma$), the primal Kannan uSVP lattice has dimension $d = N + m_{\mathrm{sam}} + 1$ and volume $q^{m_{\mathrm{sam}}}$.

**Theorem 3 (`[Proved]` algebraically; `[Under Standard GSA / Core-SVP & MATZOV Models]`).**
1. **Closed-Form Primal uSVP & Exact `ML-KEM` Values:** *With optimal $d^* = \min\!\left(N+mn+1, \lfloor\sqrt{(N+1)\log_2 q / \log_2\delta_\beta}\rceil\right)$, $\beta_{\mathrm{LWE}}$ is the minimal $\beta$ satisfying $(d^*-2\beta+1)\log_2\delta_\beta \le \frac{d^*-N-1}{d^*}\log_2 q - \log_2(\sigma\sqrt{\beta})$, giving Core-SVP costs $c_{\mathrm{cl}}\beta_{\mathrm{LWE}}$ (classical) and $c_{\mathrm{q}}\beta_{\mathrm{LWE}}$ (Grover). On NIST `ML-KEM` ($n=256, q=3329, \log_2 q = 11.7009$, $m=k$):*
   - *`ML-KEM-512` ($k=2, \sigma=\sqrt{3/2}$):* $d^* = 1025$, **$\beta_{\mathrm{LWE}} = 406$**, $\log_2 T_{\mathrm{cl}} = \mathbf{118.7}$ bits ($\mathbf{107.7}$ Grover).
   - *`ML-KEM-768` ($k=3, \sigma=1$):* $d^* = 1467$, **$\beta_{\mathrm{LWE}} = 624$**, $\log_2 T_{\mathrm{cl}} = \mathbf{182.5}$ bits ($\mathbf{165.5}$ Grover).
   - *`ML-KEM-1024` ($k=4, \sigma=1$):* $d^* = 1918$, **$\beta_{\mathrm{LWE}} = 874$**, $\log_2 T_{\mathrm{cl}} = \mathbf{255.6}$ bits ($\mathbf{231.9}$ Grover).
2. **Dual-FFT (`MATZOV`) Comparison:** *Splitting $N = k_{\mathrm{enum}} + k_{\mathrm{fft}} + k_{\mathrm{lat}}$, generating $D_{\mathrm{dual}} \approx 2^{0.2075\beta_{\mathrm{dual}}}$ dual vectors of length $\ell = \delta_{\mathrm{dual}}^{d_{\mathrm{dual}}} q^{k_{\mathrm{lat}}/d_{\mathrm{dual}}}$ (advantage $\varepsilon = e^{-2\pi^2\ell^2\sigma^2/q^2}$), and balancing sieving $2^{c_{\mathrm{cl}}\beta_{\mathrm{dual}}}$ against FFT scoring $2^{H(\mathrm{CBD}_\eta)(k_{\mathrm{enum}}+k_{\mathrm{fft}})}$ shaves $\approx 5\text{–}10$ bits off Core-SVP ($\approx 112, 175, 246$ Core-SVP bits under the MATZOV independence heuristic, though Ducas–Pulles 2023 show independence is slightly optimistic), leaving the $\Theta(kn)$ asymptotic slope unchanged.*
3. **Asymptotic Large-$n$ Scaling ($q = n^C$, $\sigma = \Theta(n^{\delta_\sigma})$, $m \ge k$):** *With $r_\beta = \frac{\log_2(\beta/(2\pi e))}{\log_2 n}$ and $s_\beta = \frac{\log_2(\sigma\sqrt{\beta})}{\log_2 n}$,*
   $$\beta_{\mathrm{LWE}}(k, n, q, \sigma) = \left(\frac{2Cr_\beta}{(C + r_\beta - s_\beta)^2} + o(1)\right) kn \xrightarrow{n\to\infty} \frac{2C}{\left(C + \frac{1}{2} - \delta_\sigma\right)^2}\, kn.$$
   *In particular, for `ML-KEM`-scaled $C = 1.5$ ($\sigma=1$): $\alpha = 0.75$ ($\kappa = c_{\mathrm{cl}}\alpha = 0.2194$); for `L1`-BDD-scaled $C = 2.0$ ($q = n^2, \sigma=1$): $\alpha = 0.64$ ($\kappa = c_{\mathrm{cl}}\alpha = 0.1872$).*

*Proof.* Identical to Theorem 1(1) with $N = kn$ replacing $n$. Direct hand verification on `ML-KEM-512/768/1024`:
- $k=2, \beta=406$: $\log_2\delta_{406} = \frac{4.5711+0.0254}{810} = 0.005675$, $d^* = 1025$; LHS $= 214(0.005675) = 1.2145 \le 1.2195 = \frac{512}{1025}(11.7009) - 4.6252$ (at $\beta=405$: LHS $= 1.2280 > 1.221$).
- $k=3, \beta=624$: $\log_2\delta_{624} = 0.004180$, $d^* = 1467$; LHS $= 220(0.004180) = 0.9196 \le 0.9246 = \frac{698}{1467}(11.7009) - 4.6427$ (at $\beta=623$: $0.9249 > 0.9215$).
- $k=4, \beta=874$: $\log_2\delta_{874} = 0.003259$, $d^* = 1918$; LHS $= 171(0.003259) = 0.5573 \le 0.5620 = \frac{893}{1918}(11.7009) - 4.8858$ (at $\beta=873$: $0.5611 > 0.5597$). $\blacksquare$

---

### 1.4 Exact Concrete Crossover Curves vs. `L1`'s $2^{C_{\mathrm{L1}}(k^4 + k^2\log_2 n)^2}$ (`Theorem 4`)

Parameterize `L1`'s quantum complexity cleanly as $\log_2 T_{\mathrm{L1}}(k, n) = C_{\mathrm{L1}}(k^4 + k^2\log_2 n)^2$ with unknown leading constant $C_{\mathrm{L1}} > 0$ (making zero assumptions about `L1`'s internal proof).

**Theorem 4 (`[Proved]` exact crossover equation & monotonicity).** *For any rank $k \ge 2$, any $C_{\mathrm{L1}} > 0$, and any linear classical Core-SVP slope $\kappa \cdot kn$ (where $\kappa = c_{\mathrm{cl}}\alpha$ for `Module-LWE`, or $\frac{1}{2}\kappa$ for Rank-2 `NTRU` and $\frac{1}{4}\kappa$ for Hermitian Rank-2 `NTRU` at $k=2$):*
1. **Uniqueness & Exact Lambert-$W$ Closed Form:** *Set $A := \frac{C_{\mathrm{L1}} k^3}{\kappa}$ (with $A_{\mathrm{NTRU}} = 2A$, $A_{\mathrm{Herm}} = 4A$ at $k=2$). The ratio $f(n) := \frac{\kappa k n}{C_{\mathrm{L1}}(k^4+k^2\log_2 n)^2} = \frac{n}{A(k^2+\log_2 n)^2}$ is **strictly increasing** for all $k \ge 2, n \ge 2$. Whenever $A(k^2+1)^2 > 2$, `L1` beats classical BKZ ($\log_2 T_{\mathrm{L1}} \le \kappa kn$) iff $n \ge n^*(k, C_{\mathrm{L1}})$, where $n^*$ is the unique root of $n^* = A(k^2 + \log_2 n^*)^2$, given in exact closed form by*
   $$t^* = -\frac{2}{\ln 2}\, W_{-1}\!\left(-\frac{\ln 2}{2\sqrt{A \cdot 2^{k^2}}}\right), \qquad n^*(k, C_{\mathrm{L1}}) = A(t^*)^2 = 2^{t^* - k^2} = \Theta\!\left(\frac{C_{\mathrm{L1}}}{\kappa}\, k^7\right).$$
2. **Concrete `ML-KEM` Immunity Thresholds ($n = 256, \log_2 n = 8$):** *Even assuming `L1`'s $O(kn)$ BDD factor applies down to $q = 3329$ with zero overhead:*

| Scheme ($n=256, q=3329$) | Rank $k$ | $(k^4 + k^2\log_2 n)^2$ | Classical Core-SVP (Grover) | Dual-FFT (`MATZOV`) | Max $C_{\mathrm{L1}}$ to beat Cl. (Grover) | $\log_2 T_{\mathrm{L1}}$ at $C_{\mathrm{L1}}=0.01$ | $\log_2 T_{\mathrm{L1}}$ at $C_{\mathrm{L1}}=0.1$ | $\log_2 T_{\mathrm{L1}}$ at $C_{\mathrm{L1}}=1.0$ |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: |
| **`ML-KEM-512`** | $2$ | $48^2 = \mathbf{2{,}304}$ | **$118.7$** ($107.7$) | $\sim 112$ | **$0.0515$** ($0.0467$) | $23.0$ (`L1` wins) | $230.4$ (Cl. wins) | $2{,}304$ (Cl. wins) |
| **`ML-KEM-768`** | $3$ | $153^2 = \mathbf{23{,}409}$ | **$182.5$** ($165.5$) | $\sim 175$ | **$0.00780$** ($0.00707$) | $234.1$ (**Cl. wins!**) | $2{,}341$ (Cl. wins) | $23{,}409$ (Cl. wins) |
| **`ML-KEM-1024`** | $4$ | $384^2 = \mathbf{147{,}456}$ | **$255.6$** ($231.9$) | $\sim 246$ | **$0.00173$** ($0.00157$) | $1{,}475$ (**Cl. wins!**) | $14{,}746$ (Cl. wins) | $147{,}456$ (Cl. wins) |

*(Remark: On `ML-DSA-44/65/87` at $n=256, k=4,6,8$, $(k^4+k^2\log_2 n)^2$ explodes to $147{,}456$, $2{,}509{,}056$, and $21{,}233{,}664$, requiring $C_{\mathrm{L1}} < 10^{-5}$ for `ML-DSA-87`!)*

3. **Concrete Crossover Ring Dimension $n^*(k, C_{\mathrm{L1}})$ ($q = n^2, \sigma = 1$, Finite-$n$ Corrected Core-SVP BKZ, $\kappa_{\infty} = 0.1872$):**

| Problem Family & Rank | $C_{\mathrm{L1}} = 0.01$ ($n^*$ / next $2^\ell$) | $C_{\mathrm{L1}} = 0.1$ ($n^*$ / next $2^\ell$) | $C_{\mathrm{L1}} = 1.0$ ($n^*$ / next $2^\ell$) | Bit-Cost at $C_{\mathrm{L1}}=1.0, n=2^\ell$ (`L1` vs. Cl.) |
| :--- | :---: | :---: | :---: | :---: |
| **`Module-LWE` ($k=2$)** | $\approx 36$ / **$64$** ($2^6$) | $\approx 910$ / **$1{,}024$** ($2^{10}$) | $\approx 14{,}500$ / **$16{,}384$** ($2^{14}$) | $5{,}184$ vs. $5{,}672$ bits |
| **`Module-LWE` ($k=3$)** | $\approx 515$ / **$1{,}024$** ($2^{10}$) | $\approx 7{,}250$ / **$8{,}192$** ($2^{13}$) | $\approx 96{,}700$ / **$131{,}072$** ($2^{17}$) | $54{,}756$ vs. $71{,}539$ bits |
| **`Module-LWE` ($k=4$)** | $\approx 2{,}610$ / **$4{,}096$** ($2^{12}$) | $\approx 33{,}300$ / **$65{,}536$** ($2^{16}$) | $\approx 415{,}000$ / **$524{,}288$** ($2^{19}$) | $313{,}600$ vs. $388{,}900$ bits |
| **Rank-2 `NTRU` ($k=2$)** | $\approx 96$ / **$128$** ($2^7$) | $\approx 1{,}900$ / **$2{,}048$** ($2^{11}$) | $\approx 30{,}600$ / **$32{,}768$** ($2^{15}$) | $5{,}776$ vs. $\sim 6{,}130$ bits |
| **Hermitian `NTRU` ($k=2$)** | $\approx 244$ / **$256$** ($2^8$) | $\approx 4{,}440$ / **$8{,}192$** ($2^{13}$) | $\approx 68{,}900$ / **$131{,}072$** ($2^{17}$) | $7{,}056$ vs. $\sim 12{,}270$ bits |

*(Note: Against `23` Thm 2's `BPSUBEXP` $2^{c' n/\log_2 n}$ for quasi-polynomial approximation factors, $n^*$ increases by an additional factor of $\log_2 n^* \approx 15\text{–}25\times$; at `L1`'s exact $O(kn)$ approximation, classical BKZ stays $2^{\Theta(kn)}$ as tabulated above.)*

*Proof.* **(1)** $\frac{d}{dn}\ln f(n) = \frac{1}{n}\!\left(1 - \frac{2}{(k^2+\log_2 n)\ln 2}\right) > 0$ for all $k \ge 2, n \ge 2$ since $k^2 + \log_2 n \ge 5$ and $\frac{2}{5\ln 2} < 0.578 < 1$, with $\lim_{n\to\infty} f(n) = \infty$. Putting $t := k^2 + \log_2 n^*$ ($t \ge 5$) turns $2^{t-k^2} = At^2$ into $(-\frac{\ln 2}{2}t)e^{-\frac{\ln 2}{2}t} = -\frac{\ln 2}{2\sqrt{A\cdot 2^{k^2}}}$; since $-\frac{\ln 2}{2}t < -1$, $t^*$ lies uniquely on the $W_{-1}$ branch. **(2)–(3)** Direct substitution of $k \in \{2,3,4\}$, $\log_2 256 = 8$, and fixed-point verification of $n^* = A(k^2+\log_2 n^*)^2$ with finite-$n$ $\alpha_{\mathrm{fin}} = \frac{2Cr_\beta}{(C+r_\beta-s_\beta)^2}$ (`SCRATCH.md` §§1–3). $\blacksquare$

---

## 2. Exact Axiom Usage & Needed Assumptions

- **Unconditional (`AXIOMS.md`):** `L1` (used strictly as a black-box complexity bound $2^{O(k^4 + k^2\log n)^2}$ with parameterized constant $C_{\mathrm{L1}}$), `23` Thm 2 (`T29.2`), `27` Thms 1–3 (`T30.1`), and `03` Thms 1.1–1.4 (`T25.5`). Zero GRH, zero `T4`, zero internal assumptions about `L1`'s proof.
- **Standard Cryptanalytic Heuristics Explicitly Flagged:** Chen's GSA root Hermite factor $\delta_\beta$, Core-SVP sieving exponents $0.29248\beta$ (BDGL) / $0.26529\beta$ (Grover), MATZOV dual-FFT independence heuristic, and Wagner/HGJ average-case collision heuristics. Using worst-case rigorous Slide-$\beta$ + ADRS15 ($c_{\mathrm{rig}} = 1.0$) would scale classical bit-costs up by $\approx 3.42\times$, shifting $n^*$ down by $\approx 3.4\times$—still leaving `ML-KEM-768/1024` immune at $C_{\mathrm{L1}} \ge 0.03$ and $n^* \ge 10^5$ for $k=4, C_{\mathrm{L1}} = 1.0$.

---

## 3. Exact Bottleneck / Surviving Frontier

1. **Concrete-vs.-Asymptotic Chasm:** `L1` is a landmark **asymptotic** separation ($2^{O(\log^2 n)}$ vs. $2^{\Theta(n)}$ at fixed $k$), yet its $(k^4 + k^2\log_2 n)^2$ exponent induces a **$k^8$ cost wall** (and **$k^7$ crossover ring degree $n^*$**). Unless `L1`'s rank dependence is improved from $k^4$ to $O(k)$ or $O(k^{1/2})$, standardized `ML-KEM-768/1024` and `ML-DSA-44/65/87` ($n=256, k \ge 3$) sit orders of magnitude below the `L1` crossover.
2. **Surviving Classical-vs.-Quantum Frontier:** At $q = \mathrm{poly}(n)$ and $m = \mathrm{poly}(n)$, all three families (`NTRU`, `Module-SIS`, `Module-LWE`) exhibit a unified $2^{\Theta(kn)}$ classical wall (BKZ + Wagner + Galois/Hermitian symmetries), leaving `L1`'s dual-DGS mechanism as the sole known sub-exponential break for $O(kn)$-approx `Module-SVP` at huge $n \ge n^*$.

---

## 4. Red-Team Self-Check

- **Relativization (`T6`) & `PH`-Collapse (`T3`, `T8`):** Purely algebraic/concrete cryptanalytic analysis on structured cyclotomic modules; zero `PH` collapse (`T25.5` places `L1`'s `Module-SVP/LWE` in `Promise(NP ∩ coNP)`).
- **Optimistic Bias in Favor of `L1`:** Our `ML-KEM` table *conservatively favors `L1`* in three ways: (i) ignoring fault-tolerant QEC/T-gate overhead (which typically adds $10^3\text{–}10^6\times$, i.e., $+10\text{–}20$ bits, and pushes $C_{\mathrm{L1}}$ well above $0.1$), (ii) ignoring whether `ML-KEM`'s small $q = 3329$ even satisfies `L1`'s large-$n$ BDD approximation promise $q/\sigma \gg O(kn)$, and (iii) using Core-SVP rather than full gate counts (where BDGL adds $+15\text{–}25$ bits, shifting $C_{\mathrm{L1}}^{\mathrm{crit}}$ up by only $\sim 15\%$, leaving `ML-KEM-768/1024` immune even at $C_{\mathrm{L1}} = 0.01$).
- **Arithmetic Verification:** Every `ML-KEM` block size (`406, 624, 874`), exact integer square (`2304, 23409, 147456`), and Lambert-$W$ crossover root was verified by hand in `SCRATCH.md`.

---

## 5. External Theorems Cited

1. **Chen (PhD Thesis 2013); Albrecht–Göppfert–Virdia–Wunderer (ASIACRYPT 2017):** GSA root Hermite factor $\delta_\beta$ and primal uSVP projection condition for `LWE`/`NTRU`.
2. **Micciancio–Regev (2009):** Optimal sub-dimension $d_{\mathrm{SIS}}^* = \sqrt{kn\log_2 q / \log_2\delta_\beta}$ for BKZ on `SIS`.
3. **Wagner (CRYPTO 2002); Howgrave-Graham–Joux (EUROCRYPT 2010); Becker–Coron–Joux (EUROCRYPT 2011):** $2^a$-tree Generalized Birthday Algorithm (`GBA`) and representation techniques (`HGJ`/`BCJ`) for subset-sum / binary `SIS`.
4. **MATZOV (2022); Ducas–Pulles (EUROCRYPT 2023):** Dual-FFT `LWE` attack and critique of its independence heuristic.
5. **Laarhoven (2015); Chailloux–Loyer (ASIACRYPT 2021):** $2^{0.265\beta}$ quantum Grover-accelerated lattice sieving.
6. **NIST FIPS 203 (`ML-KEM`) & FIPS 204 (`ML-DSA`):** Standardized `Module-LWE`/`Module-SIS` parameters.

---

## 6. Recommended Next Dispatches

1. **Classical Dequantization Audit of `L1`'s Dual-DGS Core (`27` §6.2):** Now that concrete `L1` is shown to require $n \ge 10^4\text{–}10^5$ for $k \ge 2$ at $C_{\mathrm{L1}} = 1$, isolate whether `L1`'s $2^{O(\log^2 n)}$ asymptotic speedup at $n \gg n^*$ relies on an irreducible Fourier/sign obstruction or admits a classical $2^{o(n)}$ dequantization at $O(kn)$ approximation.
2. **Rank-Reduction vs. `L1`'s $k^8$ Wall:** Test whether `23` Thm 2's `P`-time reduction of rank-$k$ `Module-SVP` to Rank-2 `Module-SVP` can be composed with `L1` at $k = 2$ (replacing $(k^4 + k^2\log_2 n)^2$ by $O(k^2) \cdot (16 + 4\log_2 n)^2$!) at the cost of a $(2\Gamma_{\mathrm{rk2}})^{2(k-1)}$ approximation blowup—and compute the exact resulting crossover for `ML-KEM-768/1024`!
3. **Concrete Gate-Count & Memory Crossover for `Module-SIS` (`Dilithium`/`ML-DSA`):** Extend Theorem 2's Core-SVP BKZ-vs.-Wagner boundary to memory-constrained `RAM` / `2D-grid` models where Wagner's $2^{N_{\mathrm{syn}}/(a+1)}$ memory cost is penalized relative to BDGL's $2^{0.2075\beta}$ memory.
