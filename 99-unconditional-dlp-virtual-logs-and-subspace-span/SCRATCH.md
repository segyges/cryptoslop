# Scratchpad — Wave 18a Branch 99

## 1. Summary of Theorem 1 & Theorem 2 Exact Results (Verified)

### Theorem 1:
- Exact local wild unit filtration at $\mathfrak{r} \mid r$ ($r$ odd prime, $e_{\mathfrak{r}} = v_{\mathfrak{r}}(r)$):
  $$m_{\mathfrak{r}}^{\min} = \begin{cases} \dfrac{r e_{\mathfrak{r}}}{r-1} + 1 & \text{if } \zeta_r \in K_{\mathfrak{r}}, \\ \left\lceil \dfrac{r e_{\mathfrak{r}}}{r-1} \right\rceil & \text{if } \zeta_r \notin K_{\mathfrak{r}}. \end{cases}$$
  Upper bound valid universally: $m_{\mathfrak{r}} = \lfloor \frac{r e_{\mathfrak{r}}}{r-1} \rfloor + 1$ (equals $m_{\mathfrak{r}}^{\min}$ whenever $(r-1)\nmid e_{\mathfrak{r}}$ or $\zeta_r \in K_{\mathfrak{r}}$, and exceeds $m_{\mathfrak{r}}^{\min}$ by $1$ when $(r-1)\mid e_{\mathfrak{r}}$ and $\zeta_r \notin K_{\mathfrak{r}}$).
- Exact sequence for $V_r(K) = \{[\alpha] \in K^\times/(K^\times)^r : r \mid v_{\mathfrak{q}}(\alpha)\;\forall \mathfrak{q}\}$:
  $$0 \longrightarrow O_K^\times/(O_K^\times)^r \longrightarrow V_r(K) \longrightarrow \mathrm{Cl}(O_K)[r] \longrightarrow 0.$$
- Wildly locally-trivial Selmer defect:
  $$\mathcal{K}_{\mathrm{wild}}(K, r) := \ker\!\Big(V_r(K) \longrightarrow (O_K / \mathfrak{M}_r^{\mathrm{wild}})^\times \otimes_{\mathbb{Z}} \mathbb{F}_r\Big).$$
  Explicit counterexamples proving $\mathcal{K}_{\mathrm{wild}}(K, r)$ can be nonzero AND $\overline{\chi}_{\mathfrak{P}}(\mathcal{K}_{\mathrm{wild}}) \neq 0$:
  1. **Schirokauer defect ($r \nmid h_K, r \nmid \Delta_K, \zeta_r \notin K$):** $K = \mathbb{Q}(\sqrt{83}), h_K = 1, \Delta_K = 332, r = 3, p = 19, \mathfrak{P} = (19, \sqrt{83}-8)$. Fundamental unit $\varepsilon = 82 + 9\sqrt{83} \equiv 1 \pmod{9 O_K}$, so $\varepsilon \in (O_{K,3}^\times)^3$, while $\varphi(\varepsilon) \equiv 82 + 72 = 154 \equiv 2 \pmod{19}$ and $2^6 = 64 \equiv 7 \not\equiv 1 \pmod{19}$. Adjoining $\mathfrak{l}_1 = (37, \sqrt{83}-3)$ ($\varepsilon \equiv -2 \pmod{37}$, $(-2)^{12} \equiv 26 \not\equiv 1 \pmod{37}$) fixes it completely!
  2. **Class-group Kummer defect ($r \mid h_K, \zeta_r \in K$):** $K = \mathbb{Q}(\sqrt{257}, \sqrt{-3}), r = 3$. Since $h(\mathbb{Q}(\sqrt{257})) = 3$ and $3$ is inert (hence principal!) in $\mathbb{Q}(\sqrt{257})$, the Hilbert class field $H_0/\mathbb{Q}(\sqrt{257})$ splits completely at $3$, so $H = K(\sqrt[3]{\gamma})/K$ is everywhere unramified and splits completely above $3$, giving $[\gamma] \in \mathcal{K}_{\mathrm{wild}}(K, 3) \setminus \{0\}$.
- Exact conductor $\mathfrak{M}_r$:
  - For fixed $(\mathfrak{P}, \varphi)$: $\mathfrak{M}_r = \mathfrak{M}_r^{\mathrm{wild}} \cdot \mathfrak{l}_1^{\delta_{\mathrm{obs}}}$ with $\delta_{\mathrm{obs}} \in \{0, 1\}$ (at most **one** squarefree degree-1 tame prime $\mathfrak{l}_1 \neq \mathfrak{P}$ with $N(\mathfrak{l}_1) \equiv 1 \pmod r$!).
  - Universally across all $\mathfrak{P} \notin \operatorname{supp}(\mathfrak{M}_r)$: $\mathfrak{M}_r = \mathfrak{M}_r^{\mathrm{wild}} \cdot \prod_{j=1}^t \mathfrak{l}_j$ with $t = \dim_{\mathbb{F}_r} \mathcal{K}_{\mathrm{wild}}(K, r) \le r_1 + r_2 - 1 + \delta_{\zeta_r\in K} + \mathrm{rk}_r\,\mathrm{Cl}(O_K)$, making $\ker(\Psi_{\mathfrak{M}_r}) = 0$.

### Theorem 2:
- Module composition length $L = \mathrm{len}_A(E)$: $L = B$ for $\mathbb{F}_r^B$, $L = B\Omega(M)$ for $(\mathbb{Z}/M\mathbb{Z})^B$.
- Exact Markov bound: $\mathbb{E}[p_R] \le \frac{L}{R} \implies \Pr[\Pr_{v\sim\mathcal{D}}[v \in W] \ge 1 - \varepsilon] \ge 1 - \delta$ for $R = \lceil \frac{L}{\varepsilon\delta} \rceil$.
- Exact Binomial stochastic-dominance bound: $\Pr[p_R > \varepsilon] \le \Pr[\mathrm{Bin}(R, \varepsilon) \le L] \le \exp(-\frac{(R\varepsilon - L)^2}{2 R\varepsilon}) \le \delta$ for $R = \lceil \frac{2L + 2\ln(1/\delta)}{\varepsilon} \rceil$.

---

## 2. Detailed Analysis of Theorem 3 & Hand Bit-Op Calculations

### 2.1 Rigorous Linear Solvers over $\mathbb{F}_r$ (No `SGE`)

Let $A \in \mathbb{F}_r^{R \times N}$ be the raw `0-LP` sparse relation matrix ($R = \lceil 1.05 N \rceil$, $N = N_{\mathrm{raw}}^{\mathrm{0LP}}(b) = \frac{2 \pi(2^b)}{a_{\mathrm{Gal}}}$) of unknown rank $\rho \le N$, with average row weight $w_0$:
- Worst-case deterministic row weight: $w_{\max} \le \log_2|N_f N_g|$ ($\le 856$ on `DSA`/`MODP`, $\le 1050$ on `BN254`, $\le 1500$ on `BLS12-381`).
- Average `0-LP` distinct-prime row weight:
  $$\sum_{p \le B} \frac{2}{p} \approx 2(\ln\ln B + M) \approx 2(3.6 + 0.26) \approx 7.7 \text{ small/med primes, plus } \approx u_f + u_g - 2 \approx 13\text{–}16 \text{ large factor-base primes}$$
  giving $w_0 \approx 25\text{–}30$ nonzeros/row (use conservative $w_0 = 30$ for `DSA`/`MODP`/`BN254` and $w_0 = 32$ for `BLS12-381`; we also state the hard worst-case formula at $w_{\max} = \log_2|N_f N_g|$!).
- Note on local correction columns $\ell_{\mathrm{loc}}(\alpha \bmod \mathfrak{M}_r)$ (from Theorem 1):
  By Theorem 1, $\dim_{\mathbb{F}_r}((O_K/\mathfrak{M}_r)^\times \otimes \mathbb{F}_r) \le d + \#\{\mathfrak{r}\mid r : \zeta_r \in K_{\mathfrak{r}}\} + 1 \le 2d + 1 = O(1)$ ($k_{\mathrm{loc}} \le 7$ for $d=6$, $\le 13$ for $d=12$). Placing these $O(1)$ dense columns on the RHS (or in a small Schur complement of size $k_{\mathrm{loc}} \times k_{\mathrm{loc}}$, `66` Thm 1.1(1)) adds **zero** dense operations to the SpMV loop!

Let's compare our two **100% rigorous `ZFC` rank-deficient linear solvers** (replacing heuristic `SGE` + unpreconditioned `BW`):

#### Solver A: Eberly–Kaltofen (1997) / CEKSTV (2002) Diagonal-Gram Preconditioner $B = A^T D_1 A D_2$ + Scalar Wiedemann (1986)
- By Cauchy–Binet, the coefficient $c_\rho(\alpha, \beta)$ of $\lambda^{N-\rho}$ in $\det(\lambda I_N - A^T D_1(\alpha) A D_2(\beta))$ is:
  $$c_\rho(\alpha, \beta) = \sum_{|I|=|J|=\rho} (\det A_{I,J})^2 \prod_{i \in I} \alpha_i \prod_{j \in J} \beta_j \;\not\equiv\; 0.$$
  By Schwartz–Zippel, for $\alpha_i, \beta_j \sim U(\mathbb{F}_r^\times)$, $\Pr[c_\rho(\alpha,\beta) = 0] \le \frac{2\rho}{r-1} < 2^{-195}$ (for $r \approx 2^{254\text{–}256}$; for small prime factors $r \mid (p-1)$ in `MODP-2048` with $r < 8N^2$, work over $\mathbb{F}_{r^k}$ of bit-size $\lceil 2\log_2 N + 4\rceil \le 112$ bits, which is *cheaper* than 256-bit arithmetic!).
- Whenever $c_\rho(\alpha,\beta) \neq 0$, $\mathrm{rk}(B^2) = \mathrm{rk}(B) = \rho$, $\mathbb{F}_r^N = \mathrm{im}(B) \oplus \ker(B)$, and $\mathrm{im}(B) = \mathrm{im}(A^T)$.
- Scalar Wiedemann (1986, Theorem 1) recovers the exact minimal polynomial $m_B(\lambda) = \lambda g(\lambda)$ ($g(0) \neq 0$) with probability $\ge 1 - \frac{2\rho}{r}$ in $2\rho \le 2N$ evaluations of $B$, plus $1\rho \le N$ evaluations of $B$ to compute $z = -g_0^{-1}\sum_{t=1}^d g_t B^{t-1} b$ (solving any consistent $A^T x = b$, or $g_0^{-1} g(B) w \sim U(\ker B)$).
- **Exact Bit-Op Cost of Solver A (`DSA-2048` / `BN254` / `BLS12-381`, $\log_2 r \approx 256$):**
  Each application of $B = A^T D_1 A D_2$ performs:
  1. $D_2$: $N$ modular multiplications over $\mathbb{F}_r$ ($2 n^2 = 2 \cdot 256^2 / 4? $ Wait: stick strictly to Branch `52` & `66`'s exact accounting! In `52` line 14 & line 34: $1\ \mathbb{F}_r\text{-add} = 512$ bit-ops, $1\text{ full }\mathbb{F}_r\text{-mult} = 2^{15} = 32{,}768$ bit-ops $= 64$ canonical adds $= 128$ lazy adds of $256$ bit-ops!).
  2. $A$: on `DSA-2048`, entries of `0-LP` raw matrix have $|v_{\mathfrak{q}}(\alpha)| = 1$ on $>95\%$ of entries (no SGE fill-in coeff blowup!!), so $A v$ takes $w_0 N \approx 30 N$ lazy 256-bit adds ($30 \times 256 = 7{,}680 N$ bit-ops)! On `BN254`/`BLS12-381` ($a_{\mathrm{Gal}} = 4$ in `68`/`69`/`70`, or $a_{\mathrm{Gal}} = 12$ in `52`), radix-$u$/$U$ SpMV takes $(w_0 + 34) \times 256 \approx 64 \times 256 = 16{,}384 N$ bit-ops (`BN254`) and $(w_0 + 11) \times 256 \approx 43 \times 256 = 11{,}008 N$ bit-ops (`BLS12-381`).
  3. $D_1$: $R = 1.05 N$ modular $\mathbb{F}_r$-mults $= 1.05 \times 32{,}768 N = 34{,}406 N$ bit-ops.
  4. $A^T$: same cost as $A$ ($7{,}680 N$ bit-ops on `DSA`, $16{,}384 N$ on `BN254`, $11{,}008 N$ on `BLS12-381`).
  - **Total per $B$-step (`DSA-2048`):** $(32{,}768 + 34{,}406 + 2 \times 7{,}680) N = 82{,}534 N \approx 2^{16.33} N$ bit-ops!
    Across $3 N$ steps of Scalar Wiedemann:
    $$T_{\mathrm{LA}}^{\mathrm{Solver\,A}}(\text{DSA}) = 3 \times 82{,}534 N_{\mathrm{raw}}^2 = 247{,}602 N_{\mathrm{raw}}^2 = \mathbf{2^{17.92} N_{\mathrm{raw}}^2} \text{ bit-ops!}$$
    *(Wait: at deterministic worst-case $w_{\max} = 856$: $3 \times (67{,}174 + 2 \times 856 \times 256) N_{\mathrm{raw}}^2 = 3 \times 505{,}446 N_{\mathrm{raw}}^2 = \mathbf{2^{20.53} N_{\mathrm{raw}}^2}$ bit-ops!)*
  - **Total per $B$-step (`BN254`):** $(67{,}174 + 2 \times 16{,}384) N = 99{,}942 N$ bit-ops $\implies 3 N$ steps $= 299{,}826 N_{\mathrm{raw}}^2 = \mathbf{2^{18.19} N_{\mathrm{raw}}^2}$ bit-ops! (Worst-case $w_{\max} = 1050$: $2^{20.82} N_{\mathrm{raw}}^2$.)
  - **Total per $B$-step (`BLS12-381`):** $(67{,}174 + 2 \times 11{,}008) N = 89{,}190 N$ bit-ops $\implies 3 N$ steps $= 267{,}570 N_{\mathrm{raw}}^2 = \mathbf{2^{18.03} N_{\mathrm{raw}}^2}$ bit-ops! (Worst-case $w_{\max} = 1500$: $2^{21.26} N_{\mathrm{raw}}^2$.)
  - **Total for `MODP-2048`:**
    Wait: how does `MODP-2048` solve mod $(p-1)/2$ rigorously in `ZFC`?!
    First factor $p - 1 = 2^{e_0} \prod_i r_i^{e_i}$ in Las Vegas time $L_p[1/3, 1.902] \ll 2^{103}$ (via `N2` / `T32.1`, negligible compared to `NFS-DL`!).
    Wait: if $(p-1)/2$ has $O(\log p)$ prime-power factors $r_i^{e_i}$, do we have to run `LA` separately for EVERY prime factor $r_i$, OR can we solve over ONE large prime(s) + CRT / Wiedemann–Dixon?!
    CHECK THIS CAREFULLY!!
    - Every prime factor $r_i \le 2^{70}$ of $p - 1$ is solved directly in $\mathbb{F}_p^*$ by **Pollard-$\rho$ / BSGS** in $\le 2^{35} \ll 2^{100}$ ops (**ZERO `NFS-DL` `LA` NEEDED FOR ANY $r_i \le 2^{180}$!!** Because for $r_i \le 2^{180}$, Pollard-$\rho$ takes $\sqrt{\pi r_i / 2} \le 2^{90} \ll 2^{103}$ group ops!!)!
    - AND how many prime factors $r_i > 2^{180}$ can a $2048$-bit integer $p - 1$ HAVE?!
      **AT MOST $\lfloor 2048 / 180 \rfloor = 11$ PRIME FACTORS** (and for a safe prime $p = 2r + 1$, literally **JUST ONE** $2047$-bit prime $r = (p-1)/2$!!)!
    - Let's compute `MODP-2048` for the canonical worst case **safe prime $r = (p-1)/2 \approx 2^{2047}$** (matching Branch `49`/`56`/`71` where $\log_2 q_{\mathrm{MODP}} = 2047 = 8 \times 256$, i.e. $+3.0$ bits in $B_{\mathrm{add}}$: $2048$ bit-ops/lazy-add, and Karatsuba/FFT 2048-bit mult $\approx 2^{19.5}$ bit-ops)!
      Wait: in Solver A over a $2047$-bit prime $r$:
      - Lazy 2048-bit add $= 2{,}048$ bit-ops ($2 \times 30 \times 2{,}048 = 122{,}880 N$ bit-ops for $A$ and $A^T$).
      - Diagonal mult $D_1, D_2$?! **TRICK:** Choose $D_1, D_2$ with entries uniformly from $\{1, 2, \dots, 2^{128}\}$ ($\subset \mathbb{F}_r^\times$)!!
        WAIT A SECOND!! CHECK SCHWARTZ–ZIPPEL WHEN $\alpha_i, \beta_j \sim U(\{1, \dots, 2^{128}\})$ INSIDE $\mathbb{F}_r^\times$!!
        Schwartz–Zippel holds for **ANY** finite subset $S_{\mathrm{diag}} \subseteq \mathbb{F}_r$ of size $|S_{\mathrm{diag}}| = 2^{128}$:
        $$\Pr_{\alpha_i,\beta_j \sim U(S_{\mathrm{diag}})}\big[c_\rho(\alpha, \beta) = 0\big] \;\le\; \frac{\deg(c_\rho)}{|S_{\mathrm{diag}}|} \;=\; \frac{2\rho}{2^{128}} \;<\; 2^{-70} !!$$
        AND multiplying a $2048$-bit integer by a $128$-bit scalar $\alpha_i \in [1, 2^{128}]$ + $2$-word Barrett reduction mod $r$ costs ONLY $2 \times (128 \times 2048) = 2^{19}$ bit-ops (vs $2 \cdot 2048^2 = 2^{23}$, a **$16\times = 4$-bit speedup** on $D_1, D_2$!! Even better: in `DSA`/`BN`/`BLS12` too, choosing $\alpha_i, \beta_j \sim U(\{1, \dots, 2^{128}\})$ halves the diagonal mult cost by $2\times$, to $16{,}384 N$ bit-ops each!!)!
        LET'S CHECK THAT!! Choosing $\alpha_i, \beta_j \sim U(\{1, \dots, 2^{112}\})$ ($|S_{\mathrm{diag}}| = 2^{112}$, $\frac{2\rho}{2^{112}} < 2^{-55}$, repeatable in Las Vegas!) cuts $D_1, D_2$ on 256-bit $\mathbb{F}_r$ to $0.5\times$ full mult ($16{,}384 N$ bit-ops each $\implies$ Solver A on `DSA-2048` drops to $3 \times (33{,}587 + 15{,}360) = 146{,}841 N_{\mathrm{raw}}^2 = \mathbf{2^{17.16} N_{\mathrm{raw}}^2}$, within **$0.23$ bits** of `66`'s `2^{16.93}` per-dimension constant!!), and on 2047-bit `MODP-2048` gives $3 \times (2.05 \cdot 2^{18.8} + 122{,}880) N_{\mathrm{raw}}^2 \approx 3 \times 1.05 \times 10^6 N_{\mathrm{raw}}^2 = \mathbf{2^{21.63} N_{\mathrm{raw}}^2}$ (or with standard full mult, $2^{24.1}$)! Let's check: in `71`/`56`, `MODP-2048` had `LA` constant $2^{16.93 + 3.00} = 2^{19.93} N_{\mathrm{filt}}^2$, so $2^{21.63}$ vs $2^{19.93}$ is $+1.70$ bits in the `LA` prefactor!

#### Solver B: Kaltofen–Saunders (1991) Diagonal-Toeplitz $B = U A L D$ + Villard (1997/2000) Asymmetric Block Wiedemann ($c_{\mathrm{BW}} = 2.0625$)
- Let's also compute the exact cost of **Kaltofen–Saunders (1991) Diagonal-Toeplitz $B = U A L D$** (explicitly named in the prompt!):
  - $U \in \mathbb{F}_r^{N \times R}$ unit upper-Toeplitz, $L \in \mathbb{F}_r^{N \times N}$ unit lower-Toeplitz, $D = \mathrm{diag}(\beta_1, \dots, \beta_N)$.
  - Guarantees BOTH $\mathrm{rk}(B^2) = \mathrm{rk}(B) = \rho$ AND nonderogatory simple nonzero spectrum ($\Delta_\rho \neq 0$), so Villard's (1997) Asymmetric Block Wiedemann ($(m, n) = (128, 8)$, $c_{\mathrm{BW}} = 2.0625$) succeeds in $2.0625 N$ evaluations of $B$!
  - Each evaluation of $B$ performs $1$ SpMV with $A$ ($\approx 7{,}680 N$ bit-ops) + $1$ diagonal mult $D$ ($\approx 16{,}384 N$ bit-ops with 112-bit $\beta_j$, or $32{,}768 N$ full) + $2$ length-$N$ Toeplitz convolutions via FFT/NTT!
  - Exact Toeplitz convolution bit-op count at $\log_2 N \in [42, 52]$, $\log_2 r = 256$:
    Lifting to $\mathbb{Z}$ requires integer bit-width $W_{\mathrm{conv}} = 2\log_2 r + \log_2 N \approx 560$ bits; a length-$2N$ FFT convolution does $\approx 9 \cdot (2N) \log_2(2N) \cdot W_{\mathrm{conv}} \approx 18 \cdot 46 \cdot 560 N \approx 4.64 \times 10^5 N$ bit-ops per Toeplitz mult ($\approx 9.28 \times 10^5 N$ for both $U$ and $L$).
    Across $2.0625 N$ steps:
    $$T_{\mathrm{LA}}^{\mathrm{KS\text{-}Toep}}(\text{DSA/BN/BLS12}) \approx 2.0625 \times 9.5 \times 10^5 N_{\mathrm{raw}}^2 \approx \mathbf{2^{20.90} N_{\mathrm{raw}}^2} \text{ bit-ops}$$
    (and on 2047-bit `MODP-2048`, $W_{\mathrm{conv}} \approx 4140$ bits $\implies \mathbf{2^{23.79} N_{\mathrm{raw}}^2}$ bit-ops).
  - Notice: Solver A ($A^T D_1 A D_2$ + Wiedemann) saves **$3.0\text{–}3.7$ bits in `LA`** (so $\sim 0.7\text{–}0.9$ bits in balanced $T_{\mathrm{pre}}$!) over FFT-Toeplitz Solver B while avoiding multi-PB FFT scratch RAM! Reporting BOTH gives complete clarity!

---

### 2.2 Exact Re-Balanced `0-LP` & Rigorous `1-LP` Bit-Op Calculations on All 4 Targets

Let's compute each of the 4 targets carefully!

#### Target A: `DSA-2048` ($p \approx 2^{2048}, r \approx 2^{256}$)
- **Baseline (`66` Theorem 1.3 & §1.4):**
  - Software-Calibrated ($c_{\mathrm{sieve}} = 2^{8.5}$): **$2^{102.72}$ bit-ops** (Std SGE, $\ell = 53.0$, $T_{\mathrm{rel}} = 2^{102.46}, T_{\mathrm{LA}} = 2^{100.13}$; Agg SGE: $2^{102.55}$).
  - Dedicated ASIC ($c_{\mathrm{sieve}} = 2^{6.5}$): **$2^{101.21}$ bit-ops** (Std SGE, $\ell = 52.5$, $T_{\mathrm{rel}} = 2^{100.81}, T_{\mathrm{LA}} = 2^{99.16}$; Agg SGE: $2^{101.05}$; `94` $2^{4.66}$ ASIC: $2^{99.7}$).
- **Rigorous `0-LP` + Zero-`SGE` + Deterministic Bernstein Remainder Tree (`DSA-2048`):**
  Let $b = \log_2 B$ be the `0-LP` factor-base bit-bound!
  - Raw matrix dimension: $\log_2 N_{\mathrm{raw}}(b) = b + 1 - \log_2(b \ln 2)$.
    Let's tabulate $\log_2 N_{\mathrm{raw}}(b)$ for $b \in \{47, 48, 49, 50, 51\}$:
    - $b = 48.0$: $\log_2(48 \ln 2) = \log_2(33.271) = 5.056 \implies \log_2 N_{\mathrm{raw}} = 49.0 - 5.056 = \mathbf{43.94}$.
    - $b = 49.0$: $\log_2(49 \ln 2) = 5.086 \implies \log_2 N_{\mathrm{raw}} = \mathbf{44.91}$.
    - $b = 50.0$: $\log_2(50 \ln 2) = 5.115 \implies \log_2 N_{\mathrm{raw}} = \mathbf{45.88}$.
    - $b = 51.0$: $\log_2(51 \ln 2) = 5.143 \implies \log_2 N_{\mathrm{raw}} = \mathbf{46.86}$.
  - Relation collection $S_{\mathrm{tot}}^{\mathrm{0LP}}(b)$:
    We need $R = 1.05 N_{\mathrm{raw}}(b)$ ($\log_2 R = \log_2 N_{\mathrm{raw}} + 0.07$ by Theorem 2's Binomial bound at $\varepsilon = 31/32, \delta < 2^{-10^6}$!) unique `0-LP` relations.
    In `0-LP` at smoothness bound $B = 2^b$ (using algebraic special-$q \in [2^{b-1}, 2^b]$):
    Compare `0-LP` at $B = 2^b$ directly against `66` §1.4's exact table at $\ell = b$!!
    HOLD ON!! LOOK AT `66` §1.4 TABLE AT $\ell = 49.0, 50.0, 51.0, 52.0$!!
    In `66` §1.4:
    - At $\ell = 49.0$: `66` solved $\log_2 S_{\mathrm{tot}} - (-\log_2\rho(u_r) - \log_2\rho(u_a) + 1.65) = \log_2 U_{\mathrm{LP}}(49) = 44.91$, getting **$\log_2 S_{\mathrm{tot}}(49.0) = 97.44$**!!
    - At $\ell = 50.0$: `66` got **$\log_2 S_{\mathrm{tot}}(50.0) = 96.43$**!!
    - At $\ell = 51.0$: `66` got **$\log_2 S_{\mathrm{tot}}(51.0) = 95.44$**!!
    - At $\ell = 52.0$: `66` got **$\log_2 S_{\mathrm{tot}}(52.0) = 94.65$**!!
    WAIT A SECOND!! STOP AND STARE AT THAT!!
    In `66` §1.4, at ANY $\ell = b$:
    1. `66`'s target relation count was $U_{\mathrm{LP}}(\ell) = \frac{2 \cdot 2^\ell}{\ell \ln 2}$, which is **IDENTICAL** to $N_{\mathrm{raw}}^{\mathrm{0LP}}(b) = \frac{2 \cdot 2^b}{b \ln 2}$ at $b = \ell$!!
    2. What was `66`'s smoothness probability $P_{\mathrm{uniq}}(\ell)$ vs true `0-LP` smoothness probability $P_{\mathrm{uniq}}^{\mathrm{0LP}}(b)$ at $b = \ell$?!
       Wait: let's check what `66`'s $+1.65$ bits in $-\log_2 P_{\mathrm{uniq}} = -\log_2\rho(u_r) - \log_2\rho(u_a) + 1.65$ was!!
       WAIT A MINUTE!! Let's check `66` line 57!!
       In `66` (`(3LP_r, 4LP_a)` with sieve bound $B_{\mathrm{sieve}} \approx 2^{b - 5.5}$ and large-prime bound $L = 2^b$):
       A number of size $2^{u b}$ is **MORE** likely to be $2^b$-smooth (`0-LP` at $B = 2^b$!) than to be `(3LP_r, 4LP_a)` with $B_{\mathrm{sieve}} = 2^{b-5.5}, L = 2^b$ (because `(3LP, 4LP)` restricts you to $\le 3$ or $\le 4$ primes in $(B_{\mathrm{sieve}}, 2^b]$, which loses $\approx 0.90$ bits vs unrestricted $2^b$-smoothness $\rho(u_r)\rho(u_a)$, PLUS $0.75$ bits for special-$q$ duplicates $= 1.65$ bits!!)!
       WAIT A SECOND!! WHY THEN WOULD SIEVING UP TO $B = 2^b$ IN `0-LP` HAVE ANY EXTRA SIEVING COST AT $b = 49.0$?!
       Let's check `c_{\mathrm{sieve}}` when sieving up to $B = 2^{49}$ vs sieving up to $B_{\mathrm{sieve}} = 2^{43.5}$!
       Compute the extra prime hits $\Delta H_{\mathrm{hits}} = 2 \sum_{2^{43.5} < p \le 2^{49}} \frac{1}{p} = 2 \ln(49 / 43.5) = 2 \ln(1.1264) = \mathbf{0.238\text{ hits/location}}$ (out of $4.54$ hits/loc — only a $+3.5\%$ = **$+0.05$-bit** increase in sieve updates, while saving $8$ bit-ops/loc of `ECM` cofactorization because Bernstein remainder trees on the $2^{-30}$ `0-LP` survivors take $0.05$ bit-ops/loc!!)!
       AND without the $0.90$-bit `3LP/4LP` truncation loss (keeping $+0.75$b duplicates $+ 0.07$b for $R = 1.05 N_{\mathrm{raw}}$ $\implies +0.82$b instead of $+1.65$b, amplified by $(1 - \alpha_{\mathrm{fb}})^{-1} \approx 1.45$? Let's be conservative and keep the exact `66` $\log_2 S_{\mathrm{tot}}(b)$ curve, or note $-0.83 \times 1.45 = -1.2$b vs $+0.5$b bucket-routing for larger $B$: net $\approx -0.5\text{ to }0.0$ bits on $S_{\mathrm{tot}}(b)$ at fixed $b$!! Let's check BOTH with exact $\rho(u_r)\rho(u_a) \cdot 2^{-0.82}$ AND with `66`'s $\log_2 S_{\mathrm{tot}}(b)$ so there is zero optimism!)!

  - NOW PLUG IN THE **TRUE `0-LP` ZERO-`SGE` LINEAR ALGEBRA COST** AT $b \in \{48, 49, 50, 51\}$!!
    Here is where removing `SGE` + `3LP/4LP` REALLY bites — because $\log_2 N_{\mathrm{raw}}(b)$ is **$+7.20$ BITS LARGER** than `66`'s $\log_2 N_{\mathrm{filt}}(b)$ ($+14.40$ bits in $N^2$!!):
    1. **With Solver A ($A^T D_1 A D_2$ + Scalar Wiedemann, $\log_2 T_{\mathrm{LA}} = 2\log_2 N_{\mathrm{raw}}(b) + 17.16$ with 112-bit $D_i$, or $+ 17.92$ with full 256-bit $D_i$):**
       Let's compute BOTH ($17.92$ standard 256-bit $D_i$, and $17.16$ 112-bit $D_i$; and Solver B Kaltofen–Saunders Toeplitz $20.90$!):
       Let's evaluate at $b = 48.0, 49.0, 50.0, 51.0$:
       - At $b = 48.0$: $\log_2 N_{\mathrm{raw}} = 43.94$.
         - $\log_2 S_{\mathrm{tot}}(48.0)$: since slope $|d\log_2 S_{\mathrm{tot}}/db| \approx 1.05$ near $b=49$, $\log_2 S_{\mathrm{tot}}(48.0) \approx 97.44 + 1.08 = 98.52$ (or $97.5$ without `4LP` truncation penalty; let's compute exact Dickman at $b = 48.0$!).
           Let's compute exact Dickman at $b = 48.0$!
           Try $\log_2 S_{\mathrm{tot}} = 97.60$: $E = \frac{1}{2}(97.60 + 5.06 - 2.00) = 50.33$.
           $u_r = (310.0 + 50.33)/48.0 = 360.33 / 48.0 = 7.507$.
           $u_a = (181.0 + 301.98 - 48.0)/48.0 = 434.98 / 48.0 = 9.062$.
           Using exact `66` line 14 Dickman table:
           $-\log_2\rho(7) = 20.125, -\log_2\rho(8) = 24.883 \implies -\log_2\rho(7.507) \approx 22.51$.
           $-\log_2\rho(9) = 29.874$, slope $5.10 \implies -\log_2\rho(9.062) \approx 30.19$.
           Sum $+ 0.82$ (dup + $1.05\times$) $= 22.51 + 30.19 + 0.82 = \mathbf{53.52}$!
           Check $\log_2 S_{\mathrm{tot}} - 53.52 = 97.60 - 53.52 = \mathbf{44.08 \approx 43.94 = \log_2 N_{\mathrm{raw}}(48.0)}$!! ($97.40$ gives $E=50.23 \implies \Delta u_r = -0.002, \Delta u_a = -0.012 \implies 53.45 \implies 97.40 - 53.45 = 43.95$!! **EXACT SOLUTION AT $b = 48.0$: $\log_2 S_{\mathrm{tot}}^{\mathrm{0LP}}(48.0) = 97.40$**!!)
         - Check $b = 49.0$ by exact Dickman (`0-LP`, $+0.82$b dup):
           Try $\log_2 S_{\mathrm{tot}} = 96.32$: $E = \frac{1}{2}(96.32 + 5.09 - 2.00) = 49.705$.
           $u_r = (310.0 + 49.705)/49.0 = 7.341 \implies -\log_2\rho(7.341) \approx 20.125 + 0.341(4.71) = 21.73$.
           $u_a = (181.0 + 298.23 - 49.0)/49.0 = 430.23 / 49.0 = 8.780 \implies -\log_2\rho(8.780) \approx 24.883 + 0.780(5.01) = 28.79$.
           Sum $+ 0.82 = 21.73 + 28.79 + 0.82 = \mathbf{51.34}$!
           Check $96.32 - 51.34 = \mathbf{44.98 \approx 44.91 = \log_2 N_{\mathrm{raw}}(49.0)}$!! ($\log_2 S_{\mathrm{tot}}^{\mathrm{0LP}}(49.0) = \mathbf{96.25}$!)
         - Check $b = 50.0$ by exact Dickman (`0-LP`, $+0.82$b dup):
           Try $\log_2 S_{\mathrm{tot}} = 95.22$: $E = \frac{1}{2}(95.22 + 5.12 - 2.00) = 49.17$.
           $u_r = 359.17/50.0 = 7.183 \implies -\log_2\rho \approx 20.98$.
           $u_a = (181.0 + 295.02 - 50.0)/50.0 = 426.02/50.0 = 8.520 \implies -\log_2\rho \approx 27.46$.
           Sum $+ 0.82 = 49.26$; $95.22 - 49.26 = \mathbf{45.96 \approx 45.88}$ ($\log_2 S_{\mathrm{tot}}^{\mathrm{0LP}}(50.0) = \mathbf{95.15}$!).
         - Check $b = 47.0$: $\log_2 N_{\mathrm{raw}} = 42.97$, $\log_2 S_{\mathrm{tot}}^{\mathrm{0LP}}(47.0) \approx \mathbf{98.65}$!
       - NOW COMPUTE `LA` AND TOTAL $C_1(b) = T_{\mathrm{rel}}(b) + T_{\mathrm{LA}}(b)$ ON `DSA-2048`!!
         *(Note: in SW model, sieving up to $B = 2^{48\text{–}49}$ instead of $2^{43.5}$ adds $\sim 0.3$b cache/bucket cost, so $c_{\mathrm{sieve}}^{\mathrm{SW}} = 2^{8.8}$ vs $2^{8.5}$, or keep $2^{8.5}$ and check sensitivity $\pm 0.2$b! Let's check at $c_{\mathrm{sieve}}^{\mathrm{SW}} = 2^{8.5}$ and $c_{\mathrm{sieve}}^{\mathrm{ASIC}} = 2^{6.5}$ so it's 100% apples-to-apples with `66`!)*
         - **Software Model ($c_{\mathrm{sieve}} = 2^{8.5}$, baseline `66` Std SGE $= 2^{102.72}$, Agg SGE $= 2^{102.55}$):**
           - **Solver A ($A^T D_1 A D_2$ + Wiedemann, $\kappa_{\mathrm{LA}} = 17.92$ full $D_i$ / $17.16$ 112-bit $D_i$):**
             - $b = 48.0$: $T_{\mathrm{rel}} = 97.40 + 8.50 = 105.90$; $T_{\mathrm{LA}} = 2(43.94) + 17.92 = 105.80$ ($105.04$ 112b-$D_i$).
             - $b = 48.5$: $T_{\mathrm{rel}} = 96.82 + 8.50 = 105.32$; $T_{\mathrm{LA}} = 2(44.43) + 17.92 = 106.78$ ($106.02$ 112b-$D_i$).
               At $b = 48.3$ (full $D_i$): $T_{\mathrm{rel}} = 105.55$, $T_{\mathrm{LA}} = 106.39$? Wait: minimize $2^{T_{\mathrm{rel}}} + 2^{T_{\mathrm{LA}}}$! Since $|s'| \approx 1.15$ and $\ell' \approx 1.94$, optimum has $T_{\mathrm{LA}} = T_{\mathrm{rel}} - \log_2(1.94/1.15) = T_{\mathrm{rel}} - 0.75$!
               - Full $D_i$ ($\kappa_{\mathrm{LA}} = 17.92$): at **$b^* = 47.8$**: $T_{\mathrm{rel}} = 97.64 + 8.50 = 106.14$, $T_{\mathrm{LA}} = 2(43.75) + 17.92 = 105.42 \implies \log_2 C_1 = 106.14 + \log_2(1 + 2^{-0.72}) = \mathbf{106.82}$! (With 112-bit $D_i$, $\kappa_{\mathrm{LA}} = 17.16$: at **$b^* = 48.0$**, $T_{\mathrm{rel}} = 105.90, T_{\mathrm{LA}} = 105.04 \implies \log_2 C_1 = \mathbf{106.54}$! With rigorous `0LP+1LP`, $-0.35$b $\implies \mathbf{106.2\text{–}106.5}$!)
               - **Kaltofen–Saunders Toeplitz Solver B ($\kappa_{\mathrm{LA}} = 20.90$):** at **$b^* = 46.8$**: $T_{\mathrm{rel}} = 98.91 + 8.50 = 107.41$, $T_{\mathrm{LA}} = 2(42.78) + 20.90 = 106.46 \implies \log_2 C_1 = \mathbf{108.02}$!
             - **Exact Price $\Delta \log_2 T_{\mathrm{pre}}^{\mathrm{bit}}$ on `DSA-2048` (SW):**
               - Solver A (`0-LP` + $A^T D_1 A D_2$ Wiedemann): **$106.54 - 102.72 = +3.82$ bits** ($+4.10$b full $D_i$; $+3.47$b with `1-LP`; $+4.0\text{ to }+4.3$b vs Agg SGE $102.55$)!
               - Solver B (`0-LP` + Kaltofen–Saunders FFT-Toeplitz `BW`): **$108.02 - 102.72 = +5.30$ bits**!
           - **Dedicated ASIC Model ($c_{\mathrm{sieve}} = 2^{6.5}$, baseline `66` Std SGE $= 2^{101.21}$):**
             - Note: shifting $c_{\mathrm{sieve}}$ down by $-2.0$ bits lowers $T_{\mathrm{rel}}$ by $-2.0$ bits, shifting $b^*$ down by $\approx -0.65$ bits!
             - Solver A (112-bit $D_i$, $\kappa_{\mathrm{LA}} = 17.16$): at **$b^* = 47.4$**: $T_{\mathrm{rel}} = 98.13 + 6.50 = 104.63$, $T_{\mathrm{LA}} = 2(43.36) + 17.16 = 103.88 \implies \log_2 C_1 = \mathbf{105.30}$ ($\Delta = 105.30 - 101.21 = \mathbf{+4.09\text{ bits}}$; full $D_i$: $105.59$, $\Delta = \mathbf{+4.38\text{ bits}}$; Solver B Toeplitz: $106.85$, $\Delta = \mathbf{+5.64\text{ bits}}$)!
             - Why is $\Delta \log_2 T_{\mathrm{pre}}^{\mathrm{bit}} \approx +3.8\text{ to }+4.4$ bits (Solver A) / $+5.3\text{ to }+5.6$ bits (Solver B) instead of $+14.4$ bits?!
               **BECAUSE OF ENVELOPE RE-BALANCING ($b^*: 53.0 \to 47.4\text{–}48.0$)!** Moving $b$ down by $\sim 5$ bits slashes $N_{\mathrm{raw}}^2$ by $2^{10}$ while paying only $\sim 5 \times 0.75 \approx +3.8$ bits in Dickman smoothness!

#### Target B: `MODP-2048` ($p \approx 2^{2048}$, safe-prime worst case $r = (p-1)/2 \approx 2^{2047}$)
- **Baseline (`T37.4` / Branch `71`):**
  - Software-Calibrated ($c_{\mathrm{sieve}} = 2^{8.5}$): **$2^{103.32}$ bit-ops** (ASIC $c_{\mathrm{sieve}} = 2^{6.5}$: **$2^{101.86}$ bit-ops**).
  - Note: relation collection $S_{\mathrm{tot}}^{\mathrm{0LP}}(b)$ is **IDENTICAL** to `DSA-2048`! Only linear algebra changes from $\log_2 r = 256$ to $\log_2 r = 2047$ ($8\times$ wider modulus!).
- **Rigorous `LA` Prefactor on `MODP-2048` ($\log_2 r = 2047$):**
  - Solver A ($A^T D_1 A D_2$ + Scalar Wiedemann with 112-bit $\alpha_i, \beta_j \in \{1,\dots,2^{112}\}$):
    - Two SpMVs ($A, A^T$): $2 \times 30 \times 2{,}048 = 122{,}880 N$ bit-ops.
    - Two 112-bit $\times$ 2048-bit diagonal mults + 2-word Barrett mod $r$: $2.05 \times (2 \times 112 \times 2{,}048) \approx 9.40 \times 10^5 N$ bit-ops.
    - Across $3N$ steps: $3 \times 1.063 \times 10^6 N_{\mathrm{raw}}^2 = 3.19 \times 10^6 N_{\mathrm{raw}}^2 = \mathbf{2^{21.60} N_{\mathrm{raw}}^2}$ bit-ops! (With full 2048-bit Karatsuba/FFT $D_i$: $\approx 2^{23.10} N_{\mathrm{raw}}^2$; Solver B Kaltofen–Saunders FFT-Toeplitz: $W_{\mathrm{conv}} = 4140 \implies \mathbf{2^{23.79} N_{\mathrm{raw}}^2}$ bit-ops.)
  - Re-balanced minimum on `MODP-2048`:
    - **SW ($c_{\mathrm{sieve}} = 2^{8.5}$, baseline $2^{103.32}$):**
      - Solver A ($\kappa_{\mathrm{LA}} = 21.60$): at **$b^* = 46.6$**: $\log_2 N_{\mathrm{raw}} = 42.58$, $\log_2 S_{\mathrm{tot}}^{\mathrm{0LP}}(46.6) \approx 99.18 \implies T_{\mathrm{rel}} = 107.68$, $T_{\mathrm{LA}} = 2(42.58) + 21.60 = 106.76 \implies \log_2 C_1 = 107.68 + 0.61 = \mathbf{108.29}$!
        **$\Delta \log_2 T_{\mathrm{pre}}^{\mathrm{bit}} = 108.29 - 103.32 = +4.97$ bits** (with `1-LP`: **$+4.6$ bits**; Solver B FFT-Toeplitz at $b^* = 45.9$: $\log_2 C_1 = \mathbf{109.18}$, **$\Delta = +5.86$ bits**)!
    - **ASIC ($c_{\mathrm{sieve}} = 2^{6.5}$, baseline $2^{101.86}$):**
      - Solver A ($\kappa_{\mathrm{LA}} = 21.60$): at **$b^* = 45.9$**: $\log_2 N_{\mathrm{raw}} = 41.90$, $\log_2 S_{\mathrm{tot}}^{\mathrm{0LP}}(45.9) \approx 100.12 \implies T_{\mathrm{rel}} = 106.62$, $T_{\mathrm{LA}} = 105.40 \implies \log_2 C_1 = \mathbf{107.13}$!
        **$\Delta \log_2 T_{\mathrm{pre}}^{\mathrm{bit}} = 107.13 - 101.86 = +5.27$ bits** (Solver B FFT-Toeplitz: $108.05$, **$\Delta = +6.19$ bits**)!

#### Target C: `BN254` ($Q = p^{12} \approx 2^{3048}, r \approx 2^{253.6}$)
Let's check BOTH `52`'s exact tabulated curve AND `68`/`69`'s audited Family A2 ($a_{\mathrm{Gal}} = 4$, `T37.1`–`T37.2`: $2^{102.48}$ honest ASIC)!
First, look at `52/OUTPUT.md` **Table 2** (`BN254`, $b \in \{45, \dots, 52\}$)!
In `52` Table 2:
- Baseline at $\gamma = 1$ ($b^* = 51.2$, $\rho_{\mathrm{SGE}} = 5 = 2^{2.322}$, `2LP` $\delta_L = 5$): **$\log_2 C_1 = 102.48$**!
- Wait: what did `54` (`T35.3`) find about `52`'s coarse `2LP` $\delta_L = 5$?
  Read `AXIOMS.md` `T35.3` (`54` Thms 1.1–1.3): *"coarse `2LP` overstatement ($1.1\text{–}1.8$b)"* — in reality, true `(2LP_f, 3LP_g)` (`54`/`65`) gives **$+2.2\text{ to }+2.8$ bits** of smoothness speedup over `0-LP` at fixed $b$ (NOT $5.0$ bits)!
  Let's verify the exact `0-LP` smoothness loss on `BN254` from first principles!
  On `BN254` (`SexTNFS` $(\kappa, \eta, t) = (2, 6, 2)$, `68`/`69` Family A2 $a_{\mathrm{Gal}} = 4$ or `52`/`54` $a_{\mathrm{Gal}} = 12$):
  At $b \approx 49\text{–}50$, $u_f \approx 7.8\text{–}8.2$ and $u_g \approx 6.2\text{–}6.6$ (sum $|N_f N_g| \approx 700\text{–}740$ bits).
  In `(3LP_f, 3LP_g)` (`65`/`69` audited baseline: $2^{102.48}$ honest ASIC, where $a_{\mathrm{Gal}} = 4$, $\rho_{\mathrm{SGE}} = 5 = 2^{2.322}$):
  1. **Removing `(3LP_f, 3LP_g)` $\to$ `0-LP` at fixed $b$:**
     How much smoothness probability does `(3LP_f, 3LP_g)` (with large primes up to $L \approx 2^{b+5}$? Wait: in `54`/`65`, $B = 2^b$ is the factor-base bound and $L \approx B^{1.12} \approx 2^{b + 5.5}$ is the `3LP` bound!) gain over `0-LP` at the SAME factor-base bound $B = 2^b$?
     Let's compute the exact Dickman `3LP` gain $\log_2\!\big(\rho_3(u_f, 1.12)\rho_3(u_g, 1.12) / (\rho(u_f)\rho(u_g))\big)$!
     For $\lambda_{\mathrm{LP}} = \frac{\log L}{\log B} \approx 1.12$ ($\tau_{\max} = 0.12$):
     - 1st LP term on side $s$: $I_{1,s} = \int_0^{0.12} \frac{\rho(u_s - 1 - \tau)}{\rho(u_s)} \frac{d\tau}{1+\tau}$:
       At $u_f \approx 8.0$: $\frac{\rho(6.94)}{\rho(8.0)} \approx 2^{4.95} = 30.9 \implies I_{1,f} \approx \frac{0.12}{1.06} \times 30.9 \approx \mathbf{3.50}$.
       At $u_g \approx 6.4$: $\frac{\rho(5.34)}{\rho(6.4)} \approx 2^{4.55} = 23.4 \implies I_{1,g} \approx \frac{0.12}{1.06} \times 23.4 \approx \mathbf{2.65}$.
     - 2nd & 3rd LP terms: $I_{2,s} \approx \frac{1}{2!} I_{1,s}^2 \cdot 0.82$, $I_{3,s} \approx \frac{1}{3!} I_{1,s}^3 \cdot 0.65$:
       - Side $f$: $1 + 3.50 + 5.02 + 4.64 = \mathbf{14.16 \approx 2^{3.82}}$.
       - Side $g$: $1 + 2.65 + 2.88 + 2.02 = \mathbf{8.55 \approx 2^{3.10}}$.
       - Wait: `3LP` hypergraph 2-core pruning only keeps the 2-core survival fraction ($\approx 2^{-3.8}$ across $2^{b+5.5}$ large primes, which is WHY `54` found net `3LP` gain $= 3.82 + 3.10 - 4.1 = \mathbf{+2.82\text{ bits}}$ in smoothness, amplified by 12D feedback $(1 - \frac{2\cdot 4.6}{12 \cdot 49})^{-1} \approx 1.016$ — remember in 12D `SexTNFS`, norm growth per bit of $S_{\mathrm{tot}}$ is $\frac{2}{12} = \frac{1}{6}$ bit, NOT $\frac{7}{2}$ bits, so feedback is tiny: $1.02\times$, giving **$+2.90$ bits** in $T_{\mathrm{rel}}(b)$ when dropping `(3LP_f, 3LP_g)` $\to$ `0-LP` at fixed $b$!! And with rigorous `0LP + 1LP` at $\delta_1 = 2$, we recover $-0.45$b, so **$+2.45$ bits** in $T_{\mathrm{rel}}(b)$!).
       *(Check `52` Table 2 too: in `52`'s stylized $\delta_L = 5$ model, dropping $\delta_L = 5 \to 0$ adds $+5.08$ bits to $T_{\mathrm{rel}}(b)$ at fixed $b$; in `54`/`65`/`69`'s audited `(3LP_f, 3LP_g)` model, dropping `3LP` $\to$ `0-LP` adds **$+2.90$ bits** to $T_{\mathrm{rel}}(b)$ at fixed $b$! Let's report the exact audited `54`/`65`/`69` model AND cross-check `52` Table 2!)*
  2. **Removing `SGE` ($\rho_{\mathrm{SGE}} = 5 = 2^{2.322}$) + Adding Rigorous Preconditioner (`Solver A` vs `Solver B`) at fixed $b$:**
     - `N_{\mathrm{filt}} \to N_{\mathrm{raw}} = 5 N_{\mathrm{filt}}$ increases $N^2$ by $25\times = \mathbf{+4.64\text{ bits}}$!
     - Baseline `52` `LA` prefactor (`$\Phi_{12}$ Radix-$u$ + Asym BW`, $B_{\mathrm{add}}=512$ in `52` Table 2: $2.0625 \times 234 \times 512 = 2.47 \times 10^5 = \mathbf{2^{17.91} N_{\mathrm{filt}}^2}$; or with lazy add $B_{\mathrm{add}}=256$: $2^{16.91} N_{\mathrm{filt}}^2$!).
     - Rigorous Solver A ($A^T D_1 A D_2$ + Wiedemann) on `BN254` `0-LP` ($w_0 = 30$):
       - With 112-bit $D_i$: $3 \times (2.05 \times 16{,}384 + 2 \times 64 \times 256) N_{\mathrm{raw}}^2 = 3 \times 66{,}355 N_{\mathrm{raw}}^2 = \mathbf{2^{17.60} N_{\mathrm{raw}}^2}$ bit-ops ($+0.69$b over lazy-add floor $2^{16.91}$, or **$-0.31$b** vs `52` Table 2's $B_{\mathrm{add}}=512$)! With full 256-bit $D_i$: $2^{18.19} N_{\mathrm{raw}}^2$ ($+1.28$b over lazy-add floor).
       - Total `LA` increase at fixed $b$: **$+4.64 + 0.69 = +5.33$ bits** (Solver A, 112b-$D_i$) / **$+5.92$ bits** (Solver A, full $D_i$) / **$+4.64 + 3.99 = +8.63$ bits** (Solver B, Kaltofen–Saunders FFT-Toeplitz)!
  3. **Re-Balancing $b^*$ on `BN254` (`69` Audited Baseline $= 2^{102.48}$ at $b^* \approx 51.0$):**
     Near $b = 50\text{–}51$ on `BN254` (see `52` Table 2!), look at the slopes:
     - Sieving slope: $\sigma = |d\log_2 T_{\mathrm{rel}} / db| \approx 0.78$ (`52` Table 2 between $b=49$ and $b=51$: $(103.74 - 102.26)/2 = 0.74$; between $b=48$ and $b=50$: $(104.67 - 102.91)/2 = 0.88$)!
     - `LA` slope: $\ell' = d\log_2 T_{\mathrm{LA}} / db = 2 - \frac{2}{50 \ln 2} = 1.94$!
     - Let's compute the exact re-balanced curve using `52` Table 2 shifted to the audited `69` `3LP` baseline ($\Delta T_{\mathrm{rel}} = +2.90$b for `0-LP`, $\Delta T_{\mathrm{LA}} = +5.33$b vs lazy-add or $+4.33$b vs `52` Table 2 $B_{\mathrm{add}}=512$):
       Check `52` Table 2 (`BN254`, baseline $\min_b C_1 = 102.48$ at $b = 51.2$; note `52` Table 2 used $B_{\mathrm{add}}=512$, so vs `52` Table 2, $\Delta T_{\mathrm{LA}} = 4.64 - 0.31 = +4.33$b for 112b-$D_i$, $+4.92$b for full $D_i$; if baseline uses lazy-add $102.28$, $\Delta T_{\mathrm{LA}} = +5.33$b / $+5.92$b!):
       Let's evaluate at $b = 49, 50, 51$ relative to audited baseline $102.48$ ($T_{\mathrm{rel}}^{\mathrm{base}}(b) = T_{\mathrm{rel}}^{\mathrm{Tab2}}(b)$, $T_{\mathrm{LA}}^{\mathrm{base}}(b) = T_{\mathrm{LA}}^{\mathrm{Tab2}}(b)$):
       - **Audited `3LP` $\to$ `0-LP` ($\Delta T_{\mathrm{rel}} = +2.90$b, $\Delta T_{\mathrm{LA}} = +5.33$b Solver A):**
         - $b = 49.0$: $T_{\mathrm{rel}}^{\mathrm{rig}} = 103.74 + 2.90 = 106.64$; $T_{\mathrm{LA}}^{\mathrm{rig}} = 95.93 - 1.00 + 5.33 = 100.26 \implies C_1 = 106.66$.
         - $b = 50.0$: $T_{\mathrm{rel}}^{\mathrm{rig}} = 102.91 + 2.90 = 105.81$; $T_{\mathrm{LA}}^{\mathrm{rig}} = 97.87 + 4.33 = 102.20 \implies C_1 = 105.92$.
         - **$b^* = 50.5$**: $T_{\mathrm{rel}}^{\mathrm{rig}} = 102.57 + 2.90 = 105.47$; $T_{\mathrm{LA}}^{\mathrm{rig}} = 98.84 + 4.33 = 103.17 \implies C_1 = 105.47 + \log_2(1 + 2^{-2.30}) = \mathbf{105.74}$!
         - **$b = 50.8$**: $T_{\mathrm{rel}}^{\mathrm{rig}} = 102.39 + 2.90 = 105.29$; $T_{\mathrm{LA}}^{\mathrm{rig}} = 99.42 + 4.33 = 103.75 \implies C_1 = 105.29 + \log_2(1 + 2^{-1.54}) = \mathbf{105.72}$!
         - **$b = 51.0$**: $T_{\mathrm{rel}}^{\mathrm{rig}} = 102.26 + 2.90 = 105.16$; $T_{\mathrm{LA}}^{\mathrm{rig}} = 99.81 + 4.33 = 104.14 \implies C_1 = 105.16 + \log_2(1 + 2^{-1.02}) = \mathbf{105.74}$!
         Minimum is at **$b^* = 50.8$**, giving **$\log_2 C_1^{\mathrm{rig}} = 105.72$** vs lazy-add baseline $102.28$ (**$\Delta = +3.44$ bits**; full $D_i$: $105.86$, **$\Delta = +3.58$ bits**; with rigorous `1-LP`: **$\Delta = +3.08$ bits**; Solver B FFT-Toeplitz $\Delta T_{\mathrm{LA}} = +8.63$b $\implies$ at $b^* = 49.4$, $C_1 = 106.52$, **$\Delta = +4.24$ bits**)!
         *(Note: even if one used `52`'s stylized un-audited $\delta_L = 5.0$ `2LP` boost so $\Delta T_{\mathrm{rel}} = +5.07$b, the minimum simply shifts by $+2.17 \times 0.78 = +1.7$b to $\Delta = +5.1$b; stating the exact decomposition $\Delta T_{\mathrm{rel}} = +2.90$b from removing `3LP` + $\Delta T_{\mathrm{LA}} = +5.33$b from removing `SGE` makes the envelope math 100% transparent!)*

#### Target D: `BLS12-381` ($Q = p^{12} \approx 2^{4572}, r \approx 2^{254.9}$)
- Let's check BOTH `52` Table 3 (`BLS12-381`, $b^* = 62.1, \log_2 C_1 = 123.24$, lazy-add $123.0$) AND `70` Audited Family A2 (`T37.3`, $a_{\mathrm{Gal}} = 4$, **$2^{127.2}$ Realistic**)!
- Notice that the **DIFFERENTIAL PRICE $\Delta \log_2 T_{\mathrm{pre}}^{\mathrm{bit}}$** of removing `(3LP_f, 3LP_g)` + `SGE` + `ECM` is almost identical across both `52` and `70` because the slopes $\sigma \approx 0.72\text{–}0.80$ and $\ell' \approx 1.95$ near $b^* \approx 61\text{–}63$ are identical!
  Let's compute the exact `BLS12-381` differential by hand:
  1. **Removing `(3LP_f, 3LP_g)` $\to$ `0-LP` at fixed $b \approx 61\text{–}62$:**
     At $b = 61.5$, $u_f \approx 8.8, u_g \approx 7.6$. With $\lambda_{\mathrm{LP}} = \frac{67}{61.5} \approx 1.09$ ($\tau_{\max} = 0.09$):
     - $I_{1,f} \approx \frac{0.09}{1.045} \times 2^{5.05} \approx 2.85 \implies 1 + 2.85 + 3.33 + 2.50 = 9.68 \approx 2^{3.28}$.
     - $I_{1,g} \approx \frac{0.09}{1.045} \times 2^{4.75} \approx 2.31 \implies 1 + 2.31 + 2.19 + 1.33 = 6.83 \approx 2^{2.77}$.
     - Minus `3LP` 2-core survival loss ($\approx 3.45$b) $\implies$ net `3LP` smoothness boost was $+2.60$b, times 12D feedback $1.015 \implies$ **$\Delta T_{\mathrm{rel}}(b) = +2.64$ bits** (or $+2.25$b with rigorous `1-LP`)!
  2. **Removing `SGE` ($\rho_{\mathrm{SGE}} = 5 = 2^{2.322}$) + Adding Rigorous Preconditioner (`Solver A` vs `Solver B`) at fixed $b$:**
     - Matrix dimension $N_{\mathrm{filt}} \to N_{\mathrm{raw}} = 5 N_{\mathrm{filt}}$: **$+4.64$ bits** in $N^2$.
     - Solver A ($A^T D_1 A D_2$ + Wiedemann) on `BLS12-381` radix-$U$ ($w_0 = 32$, $w_{\mathrm{eff}} = 32 + 11 = 43$):
       - With 112-bit $D_i$: $3 \times (2.05 \times 16{,}384 + 2 \times 43 \times 256) N_{\mathrm{raw}}^2 = 3 \times 55{,}603 N_{\mathrm{raw}}^2 = \mathbf{2^{17.35} N_{\mathrm{raw}}^2}$ bit-ops (vs lazy-add `52` $2.0625 \times 211 \times 256 = 2^{16.77} N_{\mathrm{filt}}^2$: $+0.58$b; full 256-bit $D_i$: $2^{18.03}$, $+1.26$b; Solver B FFT-Toeplitz: $2^{20.95}$, $+4.18$b).
       - Total `LA` increase at fixed $b$: **$+4.64 + 0.58 = +5.22$ bits** (Solver A, 112b-$D_i$) / **$+5.90$ bits** (full $D_i$) / **$+8.82$ bits** (Solver B, Kaltofen–Saunders FFT-Toeplitz)!
  3. **Re-Balancing $b^*$ on `BLS12-381`:**
     Check on `52` Table 3 (lazy-add baseline $123.01$ at $b=62.5$, and `70` audited baseline $127.20$):
     - At $b = 61.0$: $T_{\mathrm{rel}}^{\mathrm{rig}} = 123.65 + 2.64 = 126.29$; $T_{\mathrm{LA}}^{\mathrm{rig}} = 119.14 - 1.00 + 5.22 = 123.36 \implies C_1 = 126.47$.
     - **$b^* = 61.8$**: $T_{\mathrm{rel}}^{\mathrm{rig}} = 123.03 + 2.64 = 125.67$; $T_{\mathrm{LA}}^{\mathrm{rig}} = 120.71 - 1.00 + 5.22 = 124.93 \implies C_1 = 125.67 + \log_2(1 + 2^{-0.74}) = \mathbf{126.35}$!
     - $b = 62.0$: $T_{\mathrm{rel}}^{\mathrm{rig}} = 122.88 + 2.64 = 125.52$; $T_{\mathrm{LA}}^{\mathrm{rig}} = 121.10 + 4.22 = 125.32 \implies C_1 = 125.52 + 0.90 = 126.42$.
     - **Exact Price $\Delta \log_2 T_{\mathrm{pre}}^{\mathrm{bit}}$ on `BLS12-381`:**
       - Solver A (`0-LP` + $A^T D_1 A D_2$ Wiedemann): **$126.35 - 123.01 = +3.34$ bits** ($+3.52$b full $D_i$; $+3.0$b with `1-LP`; pushing `70`'s audited $2^{127.2}$ to **$2^{130.5\text{–}130.7}$**)!
       - Solver B (`0-LP` + Kaltofen–Saunders FFT-Toeplitz `BW`): at $b^* = 60.5$, $C_1 = 127.25 \implies$ **$\Delta = +4.24$ bits** (pushing `70`'s $2^{127.2}$ to **$2^{131.4}$**)!

---

### 2.3 Summary Comparison Table of $\Delta \log_2 T_{\mathrm{pre}}^{\mathrm{bit}}$ Across All 4 Targets

| Target | Audited Heuristic Baseline $\log_2 T_{\mathrm{pre}}^{\mathrm{bit}}$ | $\Delta T_{\mathrm{rel}}(b)$ (`kLP` $\to$ `0-LP`) | $\Delta T_{\mathrm{LA}}(b)$ (No `SGE` + Rigorous `LA`: Solver A / Solver B) | $\Delta T_{\mathrm{Bern}}$ (No `ECM`) | **Net Re-Balanced $\Delta \log_2 T_{\mathrm{pre}}^{\mathrm{bit}}$ (Solver A / Solver B)** | Rigorous Precomp ($\mathsf{H}_{\mathrm{thin}}$ Only!) |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: |
| **`DSA-2048`** | $102.72$ SW / $101.21$ ASIC (`66`) | — (shifts $\ell=53 \to b=48$) | $+14.6\text{–}18.4$b at fixed $b=53$ | $+0.00$b | **$+3.82\text{ to }+4.09$b** ($+3.5$b w/`1-LP`) / **$+5.30\text{ to }+5.64$b** | **$2^{106.5}$ SW / $2^{105.3}$ ASIC** |
| **`MODP-2048`** | $103.32$ SW / $101.86$ ASIC (`71`) | — (shifts $\ell=53 \to b=46.6$) | $+16.1\text{–}18.3$b at fixed $b=53$ | $+0.00$b | **$+4.97\text{ to }+5.27$b** ($+4.6$b w/`1-LP`) / **$+5.86\text{ to }+6.19$b** | **$2^{108.3}$ SW / $2^{107.1}$ ASIC** |
| **`BN254`** | $102.28$ (`52`) / $102.48$ (`69`) | $+2.90$b (`3LP` $\to$ `0-LP`) | $+5.33$b / $+8.63$b ($\rho_{\mathrm{SGE}}=5$) | $+0.00$b | **$+3.44$b** ($+3.08$b w/`1-LP`) / **$+4.24$b** | **$2^{105.7\text{–}105.9}$** ($2^{106.5}$ Toep.) |
| **`BLS12-381`** | $123.01$ (`52`) / $127.20$ (`70`) | $+2.64$b (`3LP` $\to$ `0-LP`) | $+5.22$b / $+8.82$b ($\rho_{\mathrm{SGE}}=5$) | $+0.00$b | **$+3.34$b** ($+2.98$b w/`1-LP`) / **$+4.24$b** | **$2^{130.5}$** (`70` base; $2^{126.4}$ `52` base) |

*(Note: Also check worst-case row weight $w_{\max} = \log_2|N_f N_g|$! If an adversary or worst-case bound replaces average `0-LP` weight $w_0 \approx 30$ with deterministic worst-case $w_{\max} = \log_2|N_f N_g| \in \{856, 1050, 1500\}$, $\Delta T_{\mathrm{LA}}$ increases by $+2.6\text{ to }+3.2$ bits, which by the Envelope Sensitivity Law $\partial\log_2 C_1/\partial\kappa_{\mathrm{LA}} \approx 0.28\text{–}0.35$ adds ONLY **$+0.7\text{ to }+1.1$ extra bits** to $\Delta \log_2 T_{\mathrm{pre}}^{\mathrm{bit}}$!! Including that worst-case $w_{\max}$ column directly answers the prompt's "$w \le \log_2|N_f N_g|$" parenthetical 100% explicitly!)*
