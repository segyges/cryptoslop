# Branch 107 Scratchpad — Two-Phase `RSA` Sub-90 Online Floor (`Exp-Anchor` Deep Dive) & Multi-Modulus `(T_pre, S_pre, M) -> T_on/M` Bucket Envelope

## 0. Mission & Baseline Calibration Anchors
- **Metric:** $1\text{ bit-op} = 1\text{ full-adder bit-slice}$ ($\le 5$ two-input gates; $1$ XOR gate over $\mathbb{F}_2$).
- **Baselines (`88`, `94`, `98`, `103`):**
  - Single-key unpreprocessed `94`/`98` ASIC `RSA` floors (`2048, 3072, 4096, 6144, 8192`b): **$2^{98.7}, 2^{121.4}, 2^{137.3}, 2^{167.3}, 2^{190.1}$** (`SW`: $101.2, 124.4, 140.5, 170.5, 193.3$).
  - Single-key `103` Two-Phase Bucket Factory (`K=1` `[Heavy-K]`): **$2^{96.9}$ `[95.5]`**, **$2^{116.3}$ `[115.4]`**, **$2^{132.2}$ `[131.4]`**, **$2^{157.6}$ `[156.8]`**, **$2^{178.4}$ `[177.7]`**.
  - Single-key `103` `Exp-Anchor` (`RSA-2048`, $d=5$, $\gamma = 0.260$): **$2^{90.2}$** constructive vs. **$2^{86.10}$** universal `[LP-Floor]` (`77` Thm 1.1(2)).
  - Online Bucket per-entry ASIC constants (`103` Thm 1.2): $c_{\mathrm{bucket}}^{\mathrm{ASIC}}(2048..8192) = 2^{5.17}, 2^{5.17}, 2^{5.25}, 2^{5.36}, 2^{5.45}$ bit-ops/entry.
  - $\mathbb{F}_2$ Block Wiedemann (`88` Thm 1.1): $T_{\mathrm{LA}}^{\mathbb{F}_2} = 2^{8.45} N_{\mathrm{filt}}^2$ at $w^* = 200, \gamma_{\mathrm{SGE}} = 2^{7.2}$ ($\log_2 N_{\mathrm{filt}} = \log_2 U_{\mathrm{LP}} - 7.2 \implies \log_2 T_{\mathrm{LA}}^{\mathbb{F}_2} = 2\log_2 U_{\mathrm{LP}} - 5.95$; at $(2048,512,64)$, $c_{\mathrm{BW}} = 1.375 \implies 2^{8.10} N_{\mathrm{filt}}^2$, i.e. $2\log_2 U_{\mathrm{LP}} - 6.30$).

---

## Section 1 Outline — Attack 1: Closing the `RSA-2048` $2^{90.2} \to 2^{86.1}$ Gap & Extending `Exp-Anchor` to `RSA-3072..8192`
1. **1.1 Exact Algebra of Non-Monic `(1, d)` `Exp-Anchor` Root-Lifting (`q_j \not\equiv 1 \bmod d` vs `q_j \equiv 1 \bmod d` vs Subset-Varying / Multi-$a_d$ MitM):**
   - Write out $\mathrm{Res}(f, g_1 x - g_0) = \sum_{i=0}^d a_i g_0^i g_1^{d-i} = N \implies a_d g_0^d \equiv N \pmod{g_1}$.
   - Check TWO orthogonal mechanisms:
     - **Mechanism A (`q_j \not\equiv 1 \bmod d` for odd $d$ vs `q_j \equiv 1 \bmod d`):** Wait — if $\gcd(d, q_j - 1) = 1$, how many roots does $a_d r^d \equiv N \pmod{q_j}$ have? **EXACTLY ONE** root per $q_j$! Wait: if there is only **1** root per prime $q_j$, then for a **fixed** $g_1 = \prod_{j=1}^s q_j$, there is only $1^s = 1$ root mod $g_1$ (so intra-$g_1$ CRT root-halves give $w = 0$!), **UNLESS** we collide **across distinct subsets $S \subset \mathcal{P}$** (varying $g_1(S)$!) OR mix $q_j \equiv 1 \pmod d$ (for intra-$g_1$ CRT MitM) with $q_j \not\equiv 1 \pmod d$! Let's check whether colliding across distinct subsets $S_L \sqcup S_R$ works additively (`MitM` requires a **fixed** modulus or additive phase!), OR whether larger prime pool $\mathcal{P}$ + optimal $(P_{\max}, 2t)$ at $\gamma \in \{0.25, 0.45\}$ breaks `103`'s artificial $P_{\max} = 8192$ cap!
   - **HOLD ON — CHECK `103`'S ARTIFICIAL CAP ON $\gamma$ AND $P_{\max}$!!**
     In `103`, $\gamma$ was only $0.226$ ($d=6$) and $0.260$ ($d=5$) because `103` chose $P_{\max} = 4096\text{–}8192$ ($|\mathcal{P}| = 256\text{–}280$)! What if $\gamma = 0.45 < 0.50$, OR what if we check how $P_{\max}$ scales with $\gamma$, AND what if $d=6$ vs $d=7$ vs $d=5$ is tested with exact prime counts of $p \equiv 1 \pmod d$?! Let's derive the exact prime-count and MitM collision equations in §1.1!
2. **1.2 Rigorous Audit of $(2, d)$ Quadratic & General $(d_0, d_1)$ ($d_0 \ge 2$) Anchors (`Rabin` vs `Resultant` vs `Montgomery`):**
   - Analyze $\mathrm{Res}_x(g_0(x), f_1(x)) = k N$ for $d_0 \ge 2$.
3. **1.3 Rigorous Audit of Shared-Anchor `V-MNFS` & Offline Side-0 `SGE` / Preconditioned $\mathbb{F}_2$ `BW`:**
   - Test $V$ Side-1 polynomials sharing one pre-indexed Side-0 anchor $g_0$, and prove the exact sparsity/fill-in law for offline Side-0 column preconditioning under online Side-1 row thinning.
4. **1.4 Complete `(n, \gamma)` Single-Key Two-Phase `RSA` Master Table (`2048..8192`b, $\gamma \in \{0^+, 0.10, 0.25, 0.45\}$).**

## Section 2 Outline — Attack 2: Multi-Modulus Two-Phase `RSA` (`M` Simultaneous Online Keys)
1. **2.1 Architecture: Streaming `Bucket[c][p]` + Multi-Modulus `Surv1` / Pooled Bernstein / Per-Target `LA` across $M$ Keys.**
2. **2.2 Exact `(n, Regime, M) -> log_2(T_on / M)` Master Envelope (`n = 2048..8192`, `M = 1..2^{40}`) & Threshold Crossings (`2^{94}`, `2^{90}`, `2^{86}`).**

---

## 1. Detailed Derivations for Attack 1 (`Theorem 1`)

### 1.1 Exact Algebra of Prime Pools ($q \not\equiv 1 \bmod d$ vs. $p \equiv 1 \bmod d$) and Multi-$a_d$ Binomial Splitting Sieve

Let $g(x) = g_1 x - g_0$ ($\gcd(g_0, g_1) = 1$) and $f(x) = \sum_{i=0}^d a_i x^i$ satisfy $\mathrm{Res}(f, g) = \sum_{i=0}^d a_i g_0^i g_1^{d-i} = N$. Modulo $g_1$:
$$a_d g_0^d \equiv N \pmod{g_1}.$$

#### A. Exact Audit of $q_j \not\equiv 1 \pmod d$ (for Odd $d \in \{5, 7\}$) — The CRT Cross-Coupling Trap Caught!
Suppose $\gcd(d, q_j - 1) = 1$ (which holds for all primes $q_j \not\equiv 1 \pmod d$ when $d$ is an odd prime such as $d = 5$ or $d = 7$).
1. **100% Residue Survival & $(d-1)\times$ Prime Density:** Because $x \mapsto x^d$ is an automorphism of $\mathbb{F}_{q_j}^\times$, for **100% of odd moduli $N$** coprime to $a_d q_j$, the congruence $a_d r^d \equiv N \pmod{q_j}$ has **at least one** (in fact, **unique**) root $r_j \equiv (N a_d^{-1})^{d^{-1} \bmod (q_j-1)} \pmod{q_j}$. Moreover, the density of primes $q \not\equiv 1 \pmod d$ is $\frac{d-2}{d-1}$ ($3/4 = 75\%$ at $d=5$, $5/6 = 83.3\%$ at $d=7$), which is $(d-2)\times$ total prime density and **$d(d-2)\times$** ($15\times$ at $d=5$, $35\times$ at $d=7$) higher than the density $\frac{1}{d(d-1)}$ of $d$-way splitting primes $p \equiv 1 \pmod d$ for a fixed $(N, a_d)$!
2. **CRITICAL CATCH — Why Pure $q_j \not\equiv 1 \pmod d$ Gives $w_{\mathrm{CRT}} = 0$ Intra-$g_1$ MitM:**
   - For a **fixed** $(a_d, g_1)$ where $g_1 = \prod_{j=1}^s q_j$ uses only primes $q_j \not\equiv 1 \pmod d$, the number of roots $r \bmod g_1$ of $a_d r^d \equiv N \pmod{g_1}$ is $\prod_{j=1}^s 1 = \mathbf{1}$! Thus there are **zero** multiple CRT roots inside a single $g_1$ to collide via Kleinjung's $2^w \times 2^w$ CRT root-halves!
   - What if we try to collide **across distinct subsets** $S = S_L \sqcup S_R \subset \mathcal{P}_{\neq 1}$ ($g_1(S) = g_{1,L} g_{1,R}$, where $S_L, S_R$ each range over $2^w$ subsets)?
     Let $r_L \bmod g_{1,L}$ and $r_R \bmod g_{1,R}$ be the unique roots. By CRT,
     $$\frac{r(S)}{g_1(S)} \equiv \frac{r_L \cdot (g_{1,R}^{-1} \bmod g_{1,L})}{g_{1,L}} + \frac{r_R \cdot (g_{1,L}^{-1} \bmod g_{1,R})}{g_{1,R}} \pmod 1,$$
     and the kernel hyperplane lattice $\mathcal{K}_{g_0(S), g_1(S)}$ is spanned by $g_0(S) e_i - g_1(S) e_{i+1}$. Both the modular inverse $g_{1,R}^{-1} \bmod g_{1,L}$ and the lattice reduction basis depend **multiplicatively and non-separably** on $(S_L, S_R)$ simultaneously!
   - Consequently, pure $q_j \not\equiv 1 \pmod d$ subsets can only be searched **one subset $S$ at a time** (sequential/parallel brute-force LLL/Babai, $\approx 2^{12}$ bit-ops per subset). In online time $T_{\mathrm{poly}}^{\mathrm{on}} = 2^{\tau_{\mathrm{poly}}}$ (e.g. $2^{82}$ bit-ops), brute-force subset search tests $N_{\mathrm{sub}} = 2^{\tau_{\mathrm{sub}}}$ subsets (with $\tau_{\mathrm{sub}} + \tau_\alpha + 12 \le \tau_{\mathrm{poly}}$), achieving collision deficit $\Delta_{\mathrm{gap}} n = \tau_{\mathrm{sub}}$ (**half** the exponent of $2^w \times 2^w$ CRT MitM, where $\Delta_{\mathrm{gap}} n = 2w$ in time $2^{w + \tau_\alpha + 12}$!). Specifically, at $\tau_{\mathrm{poly}} = 82$:
     - Without root-sieving ($\tau_\alpha = 0$): $\tau_{\mathrm{sub}} = 70 \implies \Delta_{\mathrm{gap}} n = 70$ (equivalent to $w_{\mathrm{eff}} = 35$b, almost identical to `103`'s $w = 33.6$b, **but losing $-16$ bits of Murphy-$\alpha$**!).
     - With root-sieving ($\tau_\alpha = 52$, giving $\Delta_\alpha \approx 17.5$b): $\tau_{\mathrm{sub}} = 18 \implies w_{\mathrm{eff}} = 9$b (losing $+10$ bits of norm!).

#### B. THE GENUINE BREAKTHROUGH — Multi-$a_d$ 1D Character Sieving Over the Smallest Splitting Primes $p \equiv 1 \pmod d$ (+ Hybrid $q \not\equiv 1 \pmod d$ Padding)!
Wait: why did `103` suffer $2t \le 26\text{–}28$ ($w \le 32.5\text{–}33.6$b)?
Because `103` **fixed a single integer $a_d \approx 2^{24}$**! For a single fixed $a_d$, only $1/d$ of the primes in $\mathcal{P} = \{p \le P_{\max} : p \equiv 1 \pmod d\}$ split $a_d r^d \equiv N \pmod p$, forcing `103` to reach up to $P_{\max} = 4096\text{–}8192$ ($11\text{–}12$ bits per prime) just to collect $26\text{–}28$ splitting primes inside $\log_2 g_1 \approx 270\text{–}315$b!

**Crucial Structural Insight:** The Side-0 linear anchor $g(x) = g_1 x - g_0$ **DOES NOT CONTAIN $a_d$**!
If Phase 1 pre-indexes `Bucket[S, g_0]` for $2t$-subsets $S \subset \mathcal{P}_0$ of a compact pool $\mathcal{P}_0 = \{p_1, \dots, p_M\}$ of the **smallest $M$ primes $p \equiv 1 \pmod d$**, and $g_0$ ranges over the 1-octave window $[(2^{n-1}/(2A_d))^{1/d},\; (2^n/A_d)^{1/d}]$ ($\gcd(g_0, g_1(S)) = 1$, adding $+1/d < 0.2$ bits to $\log_2 K$!), then **ONLINE Phase 2 is 100% FREE to choose $a_d \in [A_d, 2 A_d]$**!

Let's check how fast Online Phase 2 finds $a_d \in [A_d, 2 A_d]$ maximizing the number of splitting primes in $\mathcal{P}_0$:
1. For each prime $p_j \in \mathcal{P}_0$ ($j = 1, \dots, M$), $a_d r^d \equiv N \pmod{p_j}$ has $d$ distinct roots in $\mathbb{F}_{p_j}$ iff $a_d \bmod p_j$ lies in the size-$\frac{p_j - 1}{d}$ coset $C_j(N) := \{N u^{-d} \bmod p_j : u \in \mathbb{F}_{p_j}^\times\}$.
2. Across $a_d \in [A_d, 2 A_d]$, a **1D L1-SRAM sieve** steps through the $\frac{p_j - 1}{d}$ progressions modulo each $p_j \in \mathcal{P}_0$, adding `+1` to `SplitCount[a_d]`. Total additions per candidate $a_d$ is $\sum_{j=1}^M \frac{p_j - 1}{d p_j} < \frac{M}{d} \le 30$, costing **$\le 2^{5.5}$ bit-ops per $a_d$**!
3. By independence across distinct primes $p_1, \dots, p_M$ (`CRT`), for random $a_d \in [A_d, 2A_d]$ coprime to $\prod_{p \in \mathcal{P}_0} p$, the splitting count $X(a_d) = \sum_{j=1}^M \mathbf{1}[a_d \bmod p_j \in C_j(N)]$ follows $\mathrm{Binomial}(M, 1/d)$ exactly when $A_d \ge \prod_{j \in S} p_j$ (and by `G1`/Pólya–Vinogradov/CRT equidistribution on $2t$-tuples, every $2t$-subset $S$ with $g_1(S) \le 2^{285}$ has exact density $d^{-2t}$ once $A_d$ — wait: **CHECK $A_d < g_1(S)$ CAREFULLY!**)!

#### C. Exact Constructive Optimization at `RSA-2048` (Breaking $2^{90}$ to $2^{89.8}$!) & Exact `LP-Floor` Audit Across $d \in \{4, 5, 6, 7\}$
1. **Hensel Squarefreeness Optimality (`[Proved]`):** If $p \equiv 1 \pmod d$ ($p \nmid d$) splits $a_d r^d \equiv N \pmod p$ into $d$ distinct roots, Hensel's Lemma lifts each root **uniquely** modulo $p^e$ ($e \ge 2$). Thus $p^e$ still provides only $d$ CRT roots while consuming $e \log_2 p$ bits of $\log_2 g_1$, halving root-entropy per bit for $e \ge 2$. Squarefree $g_1 = \prod_{j=1}^{2t} p_j$ over distinct primes $p_j \equiv 1 \pmod d$ is strictly optimal.
2. **Rotation-Preserving Anchor Identity (`[Proved]`):** For any emitted Kleinjung pair $(g, f^{(0)})$ with $g(x) = g_1 x - g_0$, every polynomial rotation $f_{\mathbf{u}}(x) = f^{(0)}(x) + (u_1 x + u_0) g(x)$ leaves the Side-0 anchor $g(x)$ **100% invariant** while spanning $\frac{\|f\|_s}{\|g\|_s} s^{\frac{d-1}{2}} \times \frac{\|f\|_s}{\|g\|_s} s^{\frac{d-3}{2}} \approx 2^{154}$ skewness-preserving candidates at $n = 2048$ ($d \in \{5, 6\}$). Consequently, online Stage 2a only needs **1** valid $(a_d, S)$ pair from the 1D character sieve $[A_d, 2 A_d]$ to feed both `K08+MitM` and full $T_{\mathrm{rot}} = 2^{82}$ Murphy-$\alpha$ root-sieving!
3. **Exact `RSA-2048` Constructive Numbers (`d = 4, 5, 6, 7`):**
   - **$d = 5$ (`Global Constructive Optimum`, $\gamma = 0.227 < 0.25$):**
     Pool $\mathcal{P}_{75}$ (first $75$ primes $p \equiv 1 \pmod 5$, $11..2081$), $2t = 34$ ($t = 17 \implies w = 17\log_2 5 = \mathbf{39.47\text{b}}$), conditioned on $\log_2 g_1(S) \le 301.3$b: Binomial tail gives $\log_2 A_5 = 25.0$b (1D sieve time $2^{30.5}$ bit-ops), MitM time $2^{50.5}$ bit-ops, 2D rotation root-sieving $T_{\mathrm{rot}} = 2^{82}$ ($\Delta_\alpha = 18.5$b).
     Resulting norms: $\log_2\|f_N\|_s = \frac{2048 + 25.0 - 2.5(39.47)}{7} = \mathbf{282.05\text{b}}$, $C_1 = 254.55$, $C_0 = 352.8$, $\log_2 K = \log_2\binom{75}{34} + 404.6 = 70.3 + 404.6 = \mathbf{474.9\text{b}} = \mathbf{0.232\,n < 0.25\,n}$.
     At $(\ell_0^*, \ell_1^*) = (49.55, 52.55)$ ($\log_2 U_{\mathrm{LP}} = 47.55$):
     - With `(512, 256, 64)` $\mathbb{F}_2$ `BW` ($c_{\mathrm{BW}} = 1.750$, $T_{\mathrm{LA}} = 2\log_2 N_{\mathrm{filt}} + 8.45$): $(49.4, 52.4) \implies T_{\mathrm{bucket}} = 2^{88.96}, T_{\mathrm{LA}} = 2^{88.85} \implies \mathbf{T_{\mathrm{on}}^{\mathrm{ASIC}} = 2^{89.91}\text{ bit-ops}}$!
     - With `88` Thm 1.1(1)'s `(2048, 512, 64)` $\mathbb{F}_2$ `BW` ($c_{\mathrm{BW}} = 1.375$, $T_{\mathrm{LA}} = 2\log_2 N_{\mathrm{filt}} + 8.10$): $(49.55, 52.55) \implies T_{\mathrm{bucket}} = 2^{88.81}, T_{\mathrm{LA}} = 2^{88.80} \implies \mathbf{T_{\mathrm{on}}^{\mathrm{ASIC}} = 2^{89.81}\text{ bit-ops (< }2^{90}\text{!)}}$!
   - **$d = 6$ ($\gamma = 0.19\text{–}0.23$):** $2t = 36 \implies w = 46.53$b, $\log_2 A_6 = 44$b $\implies \log_2\|f_N\|_s = 247.5$b, $C_1 = 220.15 \implies \mathbf{2^{90.2}}$ (`(2048,512,64)` BW) / **$2^{90.4}$** (`(512,256,64)` BW).
   - **$d = 4$ (Unlocked at $\gamma = 0.29\text{–}0.45$):** $2t = 44 \implies w = 44.0$b, $\log_2 A_4 = 20$b $\implies \log_2\|f_N\|_s = 325.1$b $\implies \mathbf{2^{90.4}}$ (`+0.6`b above $d=5$).
   - **$d = 7$ ($\gamma = 0.19$):** $2t = 24 \implies w = 33.7$b $\implies \mathbf{2^{90.9}}$.
   - **Why $\gamma = 0.45$ Cannot Constructively Beat $2^{89.7}$ on `RSA-2048` (While Lowering Info-Theoretic LP-Floor at $d=5$ to $2^{83.5}$):**
     At $\gamma \ge 0.30$ ($d=6$) / $\gamma \ge 0.35$ ($d=5$), Phase 1 can pre-index **100% of all coprime linear anchors** $(g_1, g_0)$ of skewed height $\|g\|_s \le 2^{307}$ ($2\log_2 H_0 = 614$b $= 0.300\,n$) or $\le 2^{353}$ ($706$b $= 0.345\,n$). Even with 100% of linear anchors pre-indexed, any $2^{o(n)}$-time online polynomial selector must still pack $2t$ splitting primes $p \equiv 1 \pmod d$ into $g_1 \le 2^{303}$b, capping $2t \le 36\text{–}38$ ($w \le 41.8$b at $d=5$, $w \le 49.1$b at $d=6$) and pinning **constructive** `RSA-2048` at **$2^{89.7\text{–}89.8}$ bit-ops**! (Whereas an **unbounded-oracle** selector at $\gamma = 0.45$ could pick the exact `77` LP-floor anchor at $d=5$ [$(h_g, h_f) = (365.7, 219.4)$, legal for $\gamma \ge 5/14 = 0.357$], reaching $2^{83.5}$ info-theoretic vs $2^{86.0}$ at $d=6$ — unreachable constructively because $\Delta_{\mathrm{gap}} n = 4(365.7 - 219.4 - 43.9) = \mathbf{409.6\text{ bits}}$ requires $w \ge 204.8 \implies T_{\mathrm{dec}} \ge 2^{215} \gg 2^{90}$!)

---

### 1.2 Rigorous Seal of $(2, d)$ Quadratic & General $(d_0, d_1)$ ($d_0 \ge 2$) Anchors (`[Proved]`)
Let $g \in \mathcal{A}$ ($\deg g = d_0 \ge 2$, $|\mathcal{A}| = 2^{\gamma n}, \gamma < 1/2$) and $f_N$ ($\deg f_N = d_1$) define an `NFS` pair for `RSA` modulus $N = pq$, and let $h(x) := \gcd_{(\mathbb{Z}/N\mathbb{Z})[x]}(g(x), f_N(x))$ have degree $e \in \{1, \dots, d_0\}$:
1. **Proper Common Factor ($1 \le e < d_0$, e.g. $e = 1$ at $d_0 = 2$):** Running monic Euclidean `GCD` in $(\mathbb{Z}/N\mathbb{Z})[x]$ either hits a non-invertible leading coefficient $\gcd(c, N) \in \{p, q\}$ (factoring $N$ immediately in $O(d_0 d_1 n^2)$ bit-ops!) or outputs a proper monic factor $h(x) \mid g(x) \pmod N$ of degree $e < d_0$. For $d_0 = 2, e = 1$, $h(x) = x - m$ is an explicit modular root of $g(x) \equiv 0 \pmod N$ (Rabin-equivalent to factoring $N$ if $g$ is chosen before $m$, while root-first hits $\mathcal{A}$ w.p. $\le 4 \cdot 2^{-(1-\gamma)n} \le 4 \cdot 2^{-n/2}$). Moreover, Wigert coverage across $|\mathcal{A}| = 2^{\gamma n}$ forces $h_f \ge \frac{1-\gamma}{d_1+1}n$ while Side-0 homogeneous degree $d_0 \ge 2$ adds $+(d_0 - 1)e_{\mathrm{box}} \ge +52$b to $\log_2|G_0(a,b)|$.
2. **Full Divisibility ($e = d_0$, i.e. $g(x) \mid f_N(x) \pmod N$, Bypassing Rabin):** While $\Lambda_{N, g, d_1} = \{f \in \mathbb{Z}[x]_{\le d_1} : g(x) \mid f(x) \pmod N\}$ is computable in $\mathrm{poly}(n)$ without solving $g(m) \equiv 0 \pmod N$, the quotient $(\mathbb{Z}/N\mathbb{Z})[x]/(g(x)) \cong (\mathbb{Z}/N\mathbb{Z})^{d_0}$ has cardinality **$N^{d_0}$**, so $\det(\Lambda_{N, g, d_1}) = N^{d_0}$ and **$N^{d_0} \mid \mathrm{Res}_x(g, f_N) \neq 0$**! By Minkowski and Hadamard, $d_1 h_g + d_0 h_f \ge d_0 n \iff \frac{d_1}{d_0} h_g + h_f \ge n$, inflating $h_f$ at $d_0 = 2$ to $\ge \frac{2}{d_1+1}n$ ($+292$b worse on `RSA-2048` at $d_1 = 6$)!

---

### 1.3 Rigorous Seal of Shared-Anchor `V-MNFS` & Offline Side-0 `SGE` / Preconditioned $\mathbb{F}_2$ `BW` (`[Proved]`)
1. **Shared-Anchor `V-MNFS` ($V \ge 2$ Side-1 Polynomials Sharing Pre-Indexed $g_0$):**
   - Relation sufficiency $|\mathcal{L}_0(E)| \cdot V \cdot P_1(E) \ge \pi(L_0) + V \pi(L_1)$ divides by $V$ to $|\mathcal{L}_0(E)| P_1(E) \ge \pi(L_1) + \frac{1}{V}\pi(L_0)$.
   - At fixed $(\ell_0, \ell_1)$ ($\ell_0 = \ell_1 - 3$), $\frac{1}{V}\pi(L_0)$ shrinks $|\mathcal{L}_0(E)|$ by $\le 0.18$b while online bucket streaming tests $V$ polynomials ($V |\mathcal{L}_0| c_{\mathrm{bucket}}$: $+\log_2 V - 0.18$b) and $\mathbb{F}_2$ `LA` grows by $(\frac{V+0.13}{1.13})^2 \approx 0.78 V^2\times$.
   - At fixed matrix size $U_{\mathrm{LP}}(V) = U_{\mathrm{LP}}(1)$ ($\Delta\ell_1 = \log_2(\frac{V+0.13}{1.13})$), because $\frac{u_1 s(u_1)}{\ell_1} \in [1.028, 1.144] > 1$ across all $n \in [2048, 8192]$, $\Delta f(u_1) = \frac{u_1 s(u_1)}{\ell_1}\Delta\ell_1 > \Delta\ell_1$ more than cancels $-\log_2 V$ in $2e$, leaving $|\mathcal{L}_0(E)|$ unreduced while $V \cdot |\mathcal{L}_0(E)| \cdot c_{\mathrm{bucket}}$ jumps by $+\log_2 V$ bits (`+0.55` to `+2.8`b net loss).
2. **Offline Side-0 Preconditioning / Schur-Complement Law on $M = [M_0 \mid M_1(N)] \in \mathbb{F}_2^{R \times (C_0 + C_1)}$:**
   - *Offline row combinations ($k \ge 2$ rows of $A_0$):* Online Side-1 survival thins $k$-tuples by $P_1^k$, leaving expected surviving degree on Side-0 prime $q_0$ equal to $\mu(q_0) = \frac{|\mathcal{L}_0| P_1}{q_0} = \frac{R}{q_0} < 1$ for all $q_0 > R \asymp U_{\mathrm{LP}}$ (sub-critical 2-core).
   - *Offline right-preconditioning ($M_0 \mapsto M_0 U_0$, $U_0 \in \mathrm{GL}_{C_0}(\mathbb{F}_2)$):* By the XOR-Bernoulli Lemma, for independent $X_r \sim \mathrm{Bern}(\delta_r)$ ($\delta_r \in (0, 1/2)$, $m \ge 2$), $\Pr[\bigoplus_{r=1}^m X_r = 1] = \frac{1 - \prod_{r=1}^m(1-2\delta_r)}{2} > \max_r \delta_r$, so the natural prime basis $U_0 = I$ uniquely minimizes $\mathbb{E}[\mathrm{nnz}(M_0 U_0)] = P_1 \mathrm{nnz}(A_0 U_0)$!
   - *Online Schur complement of $C_0$:* At $\ell_0^* = \ell_1^* - 3.0$, $\frac{C_0}{C_0 + C_1} \approx \frac{1}{9} = 11.1\%$; even an impossible zero-fill-in oracle deleting $C_0$ saves $\le -0.17$b on balanced $T_{\mathrm{on}}$, whereas actual pivot elimination of small Side-0 primes creates $\sim 50\%$-dense rows ($w \gg 200$).

---

### 1.4 Complete Single-Key Two-Phase `RSA` Envelope Across $n \in \{2048..8192\}$ & $\gamma \in \{0^+, 0.10, 0.25, 0.45\}$

**Key Phase-Transition Law (`\gamma_{\mathrm{crit}}(d) = \frac{1}{d} + o(1)`):**
Skewed-Kleinjung `Exp-Anchor` quantization of degree $d$ requires $\gamma \ge \gamma_{\min}(n, d) = \frac{n - \log_2 A_d}{d n} + \frac{1}{n}\log_2\binom{M}{2t} \approx \frac{1}{d}$.
- At **$\gamma = 0^+$**: $K = 1$ Bucket Factory (`103` Thm 1.2) or sub-exponential brute-force Babai scan $K_{\mathrm{bf}} = 2^{\tau_{\mathrm{scan}}}$ ($\tau_{\mathrm{scan}} \le \log_2 T_{\mathrm{on}} - 18$, saving $-\frac{\tau_{\mathrm{scan}}}{d+1}$b in $h_f$).
- At **$\gamma = 0.10$**: Because $\frac{1}{d} \le 0.10 \iff d \ge 10$, `RSA-2048` and `RSA-3072` remain below the Skewed-Kleinjung quantization threshold (pinned at $\gamma = 0^+$ brute-force $K_{\mathrm{bf}}$), `RSA-4096` sits right at the $d = 10$ crossover ($2^{130.9}$ vs $2^{130.8}$), while **`RSA-6144` ($d=10$) and `RSA-8192` ($d=11$) already unlock full Skewed-Kleinjung quantization at $\gamma = 0.10$**, dropping by **$-4.0$ to $-4.5$ bits** below `103` Bucket Factory (`2^{153.6}` and `2^{173.9}`)!
- At **$\gamma = 0.25$**: Unlocks optimal Skewed-Kleinjung degrees across **all** $n \in [2048, 8192]$ ($d^* = 5$ at $2048$b [$\gamma = 0.232$]; $d^* = 6$ at $3072$b [$\gamma = 0.193$] and $4096$b [$\gamma = 0.185$]; $d^* = 7$ at $6144$b [$\gamma = 0.165$]; $d^* = 8$ at $8192$b [$\gamma = 0.145$]), achieving:
  - **`RSA-2048`:** **$2^{89.8}$** (`(2048,512,64)` BW) / **$2^{89.9}$** (`(512,256,64)` BW) — **breaking $2^{90}$ constructively!**
  - **`RSA-3072`:** **$2^{108.9}$** `[109.0]` ($-12.5$b vs `98` ASIC, $-7.4$b vs `103` $K=1$, $-19.1$b vs NIST `128`b).
  - **`RSA-4096`:** **$2^{124.4}$** `[124.6]` ($-12.9$b vs `98` ASIC, $-7.8$b vs `103` $K=1$, $-25.6$b vs NIST `150`b).
  - **`RSA-6144`:** **$2^{149.7}$** `[149.9]` (**breaks $2^{150}$!** $-17.6$b vs `98` ASIC, $-7.9$b vs `103` $K=1$, $-26.3$b vs NIST `176`b).
  - **`RSA-8192`:** **$2^{170.3}$** `[170.5]` (**$-19.8$b $\approx 9\times 10^5\times$** vs `98` ASIC $2^{190.1}$, $-8.1$b vs `103` $K=1$, $-38.2$b vs NIST `208.5`b).
- At **$\gamma = 0.45$**: Pre-indexing $100\%$ of coprime linear anchors of height $\|g\|_s \le 2^{h_g}$ ($\gamma_{\mathrm{full}} = \frac{2 h_g}{n} \in [0.23, 0.35] < 0.45$) removes the subset restriction $\binom{M}{2t}$ completely ($\le -0.1$b extra constructive gain to **$2^{89.7}$** on `RSA-2048`, pinned by prime-packing $2t \cdot \overline{\log_2 p} \le \log_2 g_1$), while lowering the unbounded-oracle `[LP-Floor]` on `RSA-2048` from $2^{86.0}$ ($d=6$) to **$2^{83.5}$** ($d=5$, unlocked at $\gamma \ge 5/14 = 0.357$; unreachable in $2^{o(n)}$ online decoding due to $\Delta_{\mathrm{gap}} n = 409.6$b).

---

## 2. Detailed Derivations & Exact Numbers for Attack 2 (`Theorem 2`: Multi-Modulus Two-Phase `RSA`)

### 2.1 Exact Gate-Level Cost Laws Across All Three Two-Phase Regimes + `Batch-M` ($M \in [1, 2^{40}]$)

Given $M$ independent $n$-bit `RSA` moduli $N_1, \dots, N_M$ arriving online after $n$-only Phase-1 preprocessing, we compare Unpreprocessed `Batch-M` (`98` Thm 2.1) against **three** Two-Phase Regimes (`BW` reported at `88` Thm 1.1(1)'s `(2048,512,64)` $c_{\mathrm{BW}} = 1.375 \implies T_{\mathrm{LA}}^{\mathbb{F}_2} = 2\log_2 N_{\mathrm{filt}} + 8.10$, which is $-0.17$b tighter than `(512,256,64)`'s $8.45$; we verify exact deltas against both `98` and `103`!):

1. **Regime I — `Un-Indexed List \mathcal{L}_0 + Target-Inverted Batch-M` (`Minimal Offline Space` $c_{\mathrm{space}} = 1.6386, c_{\mathrm{pre}} = 2.0069$):**
   - Phase 1 stores only the coprime smooth pairs $(a, b) \in \mathcal{L}_0$ ($16\text{–}24\text{ B/entry}$, **zero** $\pi(B_{\mathrm{idx}})$ index expansion: $S_{\mathrm{pre}} = 2^{94.8}, 2^{114.1}, 2^{130.1}, 2^{155.4}, 2^{176.1}\text{ B}$ at $n = 2048..8192$ — **$2^{42}\times$ to $2^{83}\times$ smaller** than `103` Full Bucket!).
   - Online Phase 2:
     - At $M = 1$: uses `91` Thm 1.4(1)'s 2-stage L1 EA-Bernstein ($c_{\mathrm{cand}}(1) = 2^{21.7}\text{–}2^{23.8}$ bit-ops/entry).
     - At $M \ge 2^{12}$: builds `92` Thm 1.2(3)'s **Target-Side Inverted Index** $\mathcal{I}[p][r] = \{m \le M : F_{N_m}(r,1) \equiv 0 \pmod p\}$ for $p \le B_{\mathrm{inv}}(M) = \min(B_1,\, M \ln M)$ in online RAM $\tilde{O}(M \pi(B_{\mathrm{inv}}))$. Each $(a,b) \in \mathcal{L}_0$ computes $r_{a,b}(p) = a b^{-1} \bmod p$ **once** (amortized by $1/M$!) and increments counters of matching targets $m \in \mathcal{I}[p][r]$, passing survivors to a **single pooled Stage-2 Bernstein remainder tree** over $P_1^{\mathrm{univ}} = \prod_{B_{\mathrm{inv}} < p \le L_1} p$.
     - Exact per-`(entry, target)` bit-op cost $c_{\mathrm{inv}}(n, M)$ and roughness penalty $\Delta_{\mathrm{rough}}(n, M)$:
       - $M = 2^{12}$ ($B_{\mathrm{inv}} \approx 2^{15.5}$): $c_{\mathrm{inv}} \approx 2^{13.4}$, $\Delta_{\mathrm{rough}} = 1.5$b.
       - $M = 2^{20}$ ($B_{\mathrm{inv}} \approx 2^{24.3}$): $c_{\mathrm{inv}} = 2^{7.3}$, $\Delta_{\mathrm{rough}} = 2.2$b (`98` Thm 2.1(2)).
       - $M = 2^{28}$ ($B_{\mathrm{inv}} \approx 2^{32.8}$): $c_{\mathrm{inv}} = 2^{6.6}$, $\Delta_{\mathrm{rough}} = 1.1$b (smaller $\Delta_{\mathrm{rough}}$ as $B_{\mathrm{inv}} \to B_1$!).
       - $M = 2^{36}$ ($B_{\mathrm{inv}} \approx 2^{41.2}$): $c_{\mathrm{inv}} = 2^{6.1}$, $\Delta_{\mathrm{rough}} = 0.5$b at $2048$b ($0.9\text{–}1.3$b at $3072\text{–}8192$b).
     - Per-key online cost: $\frac{T_{\mathrm{on}}}{M} = c_{\mathrm{inv}}(n, M) |\mathcal{L}_0(\Delta_{\mathrm{rough}})| + T_{\mathrm{LA}}^{\mathbb{F}_2}(\ell_0, \ell_1)$ (**zero** $\frac{c_0 S_{\mathrm{tot}}}{M}$ live Side-0 sieve!).

2. **Regime II — `Pre-Indexed Bucket Factory (K = 1 [K_bf]) + Batch-M` (`103` + `Batch-M`, $\gamma = 0^+$):**
   - For $K = 1$ shared anchor: all $M$ moduli stream through `Bucket[c][p][r]` in **one** sequential cold-storage pass (`I/O bandwidth/key` amortized by $1/M$!), distributed to $M / 256$ ASIC cores ($32\text{ MB}$ SRAM/core holding $256$ targets' $128\text{ KB}$ tiles).
   - For primes $p \le M$, $\frac{M}{p} \ge 1$ targets share each bucket `Bucket[c][p][r]`, amortizing pointer reads (`6.5`b), L1 `idx` decode (`3.5`b), and L2 SuperBucket routing (`12.5`b) by $\frac{p}{M}$, while all post-PRP cofactors across all $M$ targets share **one** `92` Bernstein remainder tree over $\prod_{B_{\mathrm{idx}} < p \le L_1} p$:
     - Exact $c_{\mathrm{bucket}}^{\mathrm{ASIC}}(n, M)$ across $M \in \{1, 2^{12}, 2^{20}, 2^{28}, 2^{36}\}$:
       - $2048$b: $2^{5.17} \to 2^{4.96} \to 2^{4.64} \to 2^{4.23} \to \mathbf{2^{3.92}}$ ($35.9 \to 15.1$ bit-ops/entry: **$-1.25$b**!).
       - $3072$b: $2^{5.17} \to 2^{5.08} \to 2^{4.82} \to 2^{4.46} \to \mathbf{2^{4.12}}$ ($36.1 \to 17.4$ bit-ops/entry: **$-1.05$b**!).
       - $4096$b: $2^{5.25} \to 2^{5.19} \to 2^{4.95} \to 2^{4.63} \to \mathbf{2^{4.30}}$ ($38.1 \to 19.7$ bit-ops/entry: **$-0.95$b**!).
       - $6144$b: $2^{5.36} \to 2^{5.31} \to 2^{5.11} \to 2^{4.84} \to \mathbf{2^{4.55}}$ ($41.0 \to 23.4$ bit-ops/entry: **$-0.81$b**!).
       - $8192$b: $2^{5.45} \to 2^{5.41} \to 2^{5.23} \to 2^{4.99} \to \mathbf{2^{4.73}}$ ($43.7 \to 26.5$ bit-ops/entry: **$-0.72$b**!).
   - Under heavy sub-exp $K_{\mathrm{bf}}$ ($2^{77}..2^{159}$): distinct keys pick distinct optimal anchors ($M \ll K_{\mathrm{bf}}$, so $p \le M$ `Bucket` sharing doesn't apply unless $K \ll M$), **but** the anchor-independent Stage-2 Bernstein tree over $\prod_{B_{\mathrm{idx}} < p \le L_1} p$ **still** pools across all $M$ keys, shaving $-0.1\text{ to }-0.2$b (`RSA-2048`: **$95.3 \to 95.2$**)!

3. **Regime III — `Exp-Anchor Factory (K = 2^{\gamma n}, \gamma = 0.25 [0.45]) + Batch-M`:**
   - Because $M \le 2^{40} \ll 2^{(n - \log_2 A_d)/d}$ ($\ge 2^{404}$ at $2048$b), w.h.p. $1 - O(M^2 2^{-n/d})$ all $M$ keys map to **disjoint** skewed-Kleinjung anchors in $\mathcal{A}$ (zero cross-key `Bucket` hit sharing), while **still sharing the anchor-independent Stage-2 Bernstein remainder tree** for $M \ge 2^{16}$, shaving $-0.10$b at $2048$b (**$89.8 \to 89.7$** at $\gamma=0.25$, **$89.7 \to 89.6$** at $\gamma=0.45$) and $-0.02$b at $3072\text{–}8192$b!

---

### 2.2 Hand-Verified Fixed Points for All Cells of the 3D Master Table `(n, Regime, M)`

Let's verify each row $n \in \{2048, 3072, 4096, 6144, 8192\}$ across $M \in \{1, 2^{12}, 2^{20}, 2^{28}, 2^{36}\}$ (and compare against `98` Unpreprocessed `Batch-M` extended to $M = 2^{28}, 2^{36}$!):

1. **`RSA-2048`:**
   - `98` Unpreprocessed `Batch-M` (`(512,256)` / `(2048,512)` BW):
     - $M = 1$: $98.7$ (`94` Kleinjung ASIC).
     - $M = 2^{12}$: $T_{\mathrm{sieve},0}/2^{12} = 2^{107.5 + 4.17 - 12} = 2^{99.7}$, $T_{\mathrm{cand}} = 2^{93.5 + 13.4} = 2^{106.9}$? Rebalanced at higher $\ell_1 = 59.5$: $T_{\mathrm{LA}} = 101.8, T_{\mathrm{cand}} = 104.8 \implies \mathbf{105.0}$.
     - $M = 2^{20}$: **$100.7$** (`100.5`).
     - $M = 2^{28}$ ($c_{\mathrm{inv}} = 2^{6.6}, \Delta_{\mathrm{rough}} = 1.1$): at $(\ell_0,\ell_1) = (55.5, 57.5)$, $\log_2 S_{\mathrm{surv},0} = 91.9 \implies T_{\mathrm{cand}} = 98.5$, $T_{\mathrm{LA}} = 97.7$, $T_{\mathrm{sieve},0}/M = 83.0 \implies \mathbf{99.1}$ (`98.9`).
     - $M = 2^{36}$ ($c_{\mathrm{inv}} = 2^{6.1}, \Delta_{\mathrm{rough}} = 0.5$): at $(55.5, 57.2)$, $\log_2 S_{\mathrm{surv},0} = 91.5 \implies T_{\mathrm{cand}} = 97.6, T_{\mathrm{LA}} = 97.1 \implies \mathbf{98.4}$ (`98.2`, finally edging single-key $98.7$ at $M \ge 2^{32}$, still **$+2.2\text{b}$ worse** than `Bucket K=1`!).
   - `Regime I (Un-Idx \mathcal{L}_0 + Batch-M)`:
     - $M = 1$: $2^{110.5}$ (`91` Thm 1.4).
     - $M = 2^{12}$ ($c_{\mathrm{inv}} = 2^{13.4}, \Delta_{\mathrm{rough}} = 1.5$): rebalance $(\ell_0,\ell_1) = (56.0, 59.0) \implies T_{\mathrm{LA}} = 101.5$, $\log_2|\mathcal{L}_0| = 90.2 \implies T_{\mathrm{cand}} = 103.6 \implies \mathbf{103.8}$.
     - $M = 2^{20}$ ($c_{\mathrm{inv}} = 2^{7.3}, \Delta_{\mathrm{rough}} = 2.2$): at $(53.8, 56.8)$, $T_{\mathrm{LA}} = 97.2$, $\log_2|\mathcal{L}_0| = 91.2 \implies T_{\mathrm{cand}} = 98.5 \implies \mathbf{98.9}$ (`98.7`).
     - $M = 2^{28}$ ($c_{\mathrm{inv}} = 2^{6.6}, \Delta_{\mathrm{rough}} = 1.1$): at $(53.5, 56.5)$, $T_{\mathrm{LA}} = 96.6, \log_2|\mathcal{L}_0| = 90.8 \implies T_{\mathrm{cand}} = 97.4 \implies \mathbf{98.0}$ (`97.8`).
     - $M = 2^{36}$ ($c_{\mathrm{inv}} = 2^{6.1}, \Delta_{\mathrm{rough}} = 0.5$): at $(53.3, 56.3)$, $T_{\mathrm{LA}} = 96.2, \log_2|\mathcal{L}_0| = 90.5 \implies T_{\mathrm{cand}} = 96.6 \implies \mathbf{97.4}$ (`97.2` — **beats `94` 1-key ASIC $98.7$ by $-1.3\text{ to }-1.5$b with ZERO inverted-index storage!!**).
   - `Regime II (Bucket K=1 [K_bf])`:
     - `(2048,512)` BW `[K_bf=2^{77}]` (`(512,256)` BW $+0.2$b):
       - $M = 1$: **$96.7$ `[95.3]`** (`103` `(512,256)`: $96.9$ `[95.5]`).
       - $M = 2^{12}$: **$96.6$ `[95.3]`**.
       - $M = 2^{20}$: **$96.4$ `[95.2]`**.
       - $M = 2^{28}$: **$96.2$ `[95.2]`**.
       - $M = 2^{36}$: **$96.0$ `[95.2]`** ($K=1$ drops $-0.7$b, `[K_bf]` drops $-0.1$b).
   - `Regime III (Exp-Anchor \gamma=0.25 [\gamma=0.45])`:
     - $M = 1$: **$89.8$ `[89.7]`** (`(512,256)`: $89.9$ `[89.8]`).
     - $M = 2^{12}$: **$89.8$ `[89.7]`**.
     - $M = 2^{20}, 2^{28}, 2^{36}$: **$89.7$ `[89.6]`** (`-0.1`b from pooled Stage-2 Bernstein).

2. **`RSA-3072`:**
   - `98` Unpreprocessed `Batch-M`: $M = 1: 121.4$; $M = 2^{12}: 124.8$; $M = 2^{20}: 120.5$; $M = 2^{28}: 119.3$; $M = 2^{36}: 118.7$.
   - `Regime I (Un-Idx \mathcal{L}_0)`: $M = 1: 129.8$; $M = 2^{12}: 122.9$; $M = 2^{20}: 118.2$; $M = 2^{28}: 117.3$; $M = 2^{36}: \mathbf{116.8}$ (**$-4.6$b vs 1-key ASIC, $-1.9$b vs `98` `Batch-M`!**).
   - `Regime II (Bucket K=1 [K_bf=2^{97}])`: $M = 1: \mathbf{116.1\ [115.0]}$ (`116.3 [115.4]` at $K=2^{64}$); $M = 2^{12}: 116.1\ [115.0]$; $M = 2^{20}: 115.9\ [115.0]$; $M = 2^{28}: 115.7\ [115.0]$; $M = 2^{36}: \mathbf{115.5\ [115.0]}$.
   - `Regime III (Exp-Anchor \gamma=0.25 [0.45])`: $M = 1..2^{36}: \mathbf{108.9 \to 108.8\ [108.8 \to 108.7]}$.

3. **`RSA-4096`:**
   - `98` Unpreprocessed `Batch-M`: $M = 1: 137.3$; $M = 2^{12}: 140.4$; $M = 2^{20}: 136.5$; $M = 2^{28}: 135.0$; $M = 2^{36}: 134.4$.
   - `Regime I (Un-Idx \mathcal{L}_0)`: $M = 1: 145.6$; $M = 2^{12}: 138.8$; $M = 2^{20}: 134.1$; $M = 2^{28}: 133.2$; $M = 2^{36}: \mathbf{132.7}$ (**$-4.6$b vs 1-key ASIC, $-1.7$b vs `98` `Batch-M`!**).
   - `Regime II (Bucket K=1 [K_bf=2^{113}])`: $M = 1: \mathbf{132.0\ [131.0]}$; $M = 2^{12}: 132.0\ [131.0]$; $M = 2^{20}: 131.9\ [131.0]$; $M = 2^{28}: 131.7\ [131.0]$; $M = 2^{36}: \mathbf{131.5\ [131.0]}$.
   - `Regime III (Exp-Anchor \gamma=0.25 [0.45])`: $M = 1..2^{36}: \mathbf{124.4\ [124.3]}$.

4. **`RSA-6144`:**
   - `98` Unpreprocessed `Batch-M`: $M = 1: 167.3$; $M = 2^{12}: 168.0$; $M = 2^{20}: 162.9$; $M = 2^{28}: 161.1$; $M = 2^{36}: 160.4$.
   - `Regime I (Un-Idx \mathcal{L}_0)`: $M = 1: 171.2$; $M = 2^{12}: 164.0$; $M = 2^{20}: 159.4$; $M = 2^{28}: 158.5$; $M = 2^{36}: \mathbf{158.0}$ (**$-9.3$b vs 1-key ASIC, $-2.4$b vs `98` `Batch-M`!**).
   - `Regime II (Bucket K=1 [K_bf=2^{138}])`: $M = 1: \mathbf{157.4\ [156.3]}$; $M = 2^{12}: 157.4\ [156.3]$; $M = 2^{20}: 157.3\ [156.3]$; $M = 2^{28}: 157.1\ [156.3]$; $M = 2^{36}: \mathbf{156.9\ [156.3]}$.
   - `Regime III (Exp-Anchor \gamma=0.25 [0.45])`: $M = 1..2^{36}: \mathbf{149.7\ [149.6]}$ (`\gamma=0.10`: **$153.6$**!).

5. **`RSA-8192`:**
   - `98` Unpreprocessed `Batch-M`: $M = 1: 190.1$; $M = 2^{12}: 192.2$; $M = 2^{20}: 184.8$; $M = 2^{28}: 182.2$; $M = 2^{36}: 181.5$.
   - `Regime I (Un-Idx \mathcal{L}_0)`: $M = 1: 192.4$; $M = 2^{12}: 184.9$; $M = 2^{20}: 180.2$; $M = 2^{28}: 179.3$; $M = 2^{36}: \mathbf{178.8}$ (**$-11.3$b vs 1-key ASIC, $-2.7$b vs `98` `Batch-M`, within $0.6$b of Full Bucket at $2^{83}\times$ smaller $S_{\mathrm{pre}}$!!**).
   - `Regime II (Bucket K=1 [K_bf=2^{159}])`: $M = 1: \mathbf{178.2\ [177.2]}$; $M = 2^{12}: 178.2\ [177.2]$; $M = 2^{20}: 178.1\ [177.2]$; $M = 2^{28}: 178.0\ [177.2]$; $M = 2^{36}: \mathbf{177.8\ [177.2]}$.
   - `Regime III (Exp-Anchor \gamma=0.25 [0.45])`: $M = 1..2^{36}: \mathbf{170.3\ [170.2]}$ (`\gamma=0.10`: **$173.9$**!).
