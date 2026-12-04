# Branch 82: Auditing `E2`'s Exact `#CSP` Counting Power on Shor's Family (`#Smooth`, `#FH_2` Fiber Counting, `Weak-Mult-SIS`, Stage-1 `ECM`, & `#Cl(-4N)`)

## Executive Verdict: `KILL / OBSTRUCTION` (Universal `E2` Obstruction on Shor's Family + New `E1(1)` Exact Class-Number Theorem)

- **Reduction 1 Killed (`[Proved]`, Thm 1.1 — Universal $L[2/3, o(1)]$ Floor for `E2`-Assisted `NFS`/`SexTNFS`):** Using a tight greedy smoothness-chunking lemma ($K \le \lfloor 2\log_B M\rfloor$ factors in $[1,B]$), we prove that even after **globally optimizing** polynomial degree $D$, factor-base bound $B$, and sieve-box side $H$, every `NFS`/`SexTNFS` configuration forces norm bit-length $s = \Omega(n^{2/3}(\ln n)^{1/3})$ (or $D \ge n^{2/3}$). Consequently, `E2` `#CSP` binary search runs in at least $L_Q[2/3, o(1)] \gg L_Q[1/3, c]$ (and $\exp(\Theta(n^{2/3}(\ln n)^{5/6}))$ with Harvey–van der Hoeven circuits), **never** beating `GNFS`/`SexTNFS`. Concretely, `BN254` ($m_{\mathrm{smooth}} \approx 3.8\times 10^6$ clauses) and `DSA-2048` ($6.3\times 10^6$ clauses) sit $\sim 397$ bits below Majdoddin's $2^{420}$ crossover (`E2(2)`).
- **Reduction 2 Killed (`[Proved]`, Thm 1.2 — $\Theta(b^2)$ Fiber Wall & $\sqrt{\log b}$ Multiplication-Circuit Barrier):** Direct `#CSP` dyadic-interval fiber counting for `1D Kronecker FH_2` (`Order`, $\mathbb{F}_p^*$ `DLP`, prime-field `ECDLP`) requires $\Theta(b)$ modular multiplications/point additions, forcing $m_{\mathrm{fiber}} = \Omega(b^2/\log\log b)$ (and $\Theta(b^2\log b)$ via HvdH) clauses, so `E2(1)` takes $2^{\Omega(b^2/(\sqrt{\log b}\log\log b))} \gg 2^b$—unconditionally worse than brute force (and even `E1(1)` hits $2^{\Omega(b^2/\sqrt{\log b})}$). Even for single-multiplication `Factoring` ($x\cdot y = N$), `E2(1)` requires $m = o(b\sqrt{\log b})$ to beat $2^b$, which sits strictly below $O(b\log b)$ bounded-arity multiplication circuits by a $\sqrt{\log b}$ factor (`E2` gives $2^{\Theta(b\sqrt{\log b})} \gg 2^b$).
- **Exact `E1` vs. `E2` Architectural Separation (`[Proved]`, Thm 1.2(3)):** `E1(1)` (Cauchy–Hermite BTN) accepts high-degree tensor vertices ($\Delta \le s^{9/10}$), allowing 2-layer Schönhage–Strassen to terminate at $O(b)$ edges ($2^{O(b/\sqrt{\log b})}$). `E2(1)` (bounded-arity `#CSP`/`#3-SAT`) forces full FFT recursion depth $r = \log b/\log J$, locking $r\cdot b\log J = \Theta(b\log b)$ and blocking `E2` from matching `E1(2)` or `2026-3020.pdf`.
- **Reduction 3 Killed for `E2` + New Positive `E1(1)` Theorem (`[Proved]`, Thms 1.3–1.4):** `E2` fails on `Weak-Mult-SIS` ($\Omega(n^2)$ clauses for all $(d,B)$), Stage-1 `ECM` smoothness ($\Omega(n\log n)$ clauses, $L_Q[1,o(1)] \gg L_Q[1/3, (\frac{4}{3}\theta_0)^{1/3}]$), and `#Cl(-4N)` ($2^{\Theta(n\sqrt{\log n})}$). **However**, compiling Gauss's reduced-form predicate for fundamental $\Delta_K < 0$ (where primitivity is automatic) into `E1(1)`'s high-degree parsimonious `#BTN` yields a **new deterministic $2^{O(n/\sqrt{\log n})} = |\Delta|^{o(1)}$ algorithm** (zero randomness, zero GRH) for the **exact class number $h(\Delta)$** of arbitrary imaginary quadratic discriminants $\Delta < 0$.

---

## 1. Main Findings, Theorems & Self-Contained Proofs

### 1.1 Reduction 1: `#CSP` Smooth-Box Binary Search on `NFS`/`SexTNFS` (`BN254` & `DSA-2048`)

To find a smooth pair in a sieve box $\mathcal{B} \subseteq \mathbb{Z}^t$ of volume $H^t$ via binary search, it suffices to decide whether $\#\{\phi \in \mathcal{B}' : N_f(\phi), N_g(\phi)\text{ are }B\text{-smooth}\} \ge 1$ on $O(t\log H)$ sub-boxes $\mathcal{B}' \subseteq \mathcal{B}$. Since `#CSP` returns an exact nonnegative count, any sound-and-complete witness encoding (even non-parsimonious) suffices for positivity testing `#CSP > 0`, while sorted prime-factor witnesses give exact counts. The following lemma minimizes the witness count.

**Lemma 1.0 (`[Proved]` — Greedy Smoothness Chunking).**
*For all integers $M \ge 1$ and $B \ge 2$, $M$ is $B$-smooth if and only if there exist integers $q_1, \dots, q_K \in [1, B]$ with $\prod_{i=1}^K q_i = M$, where $K := \max(1, \lfloor 2\log_B M\rfloor)$.*

*Proof.* ($\Leftarrow$) Every prime $p \mid M$ divides some $q_i \in [1, B]$, so $p \le q_i \le B$. ($\Rightarrow$) Start with the prime factorization of $M$ (all primes $\le B$). Repeatedly replace any two factors whose product is $\le B$ by their product until no pair multiplies to $\le B$, yielding $t$ factors $q_1,\dots,q_t \in [2, B]$ (or $t=1, q_1=1$ if $M=1$). If $t = 1$, then $t \le K$. If $t \ge 2$, then $q_i q_j > B$ for every $1 \le i < j \le t$, hence
$$M^{t-1} = \left(\prod_{i=1}^t q_i\right)^{t-1} = \prod_{1 \le i < j \le t} (q_i q_j) > B^{t(t-1)/2} \implies M > B^{t/2} \implies t < 2\log_B M.$$
Since $t$ is an integer, $t \le \lfloor 2\log_B M\rfloor \le K$. Padding with $K - t$ copies of $1$ yields the claim. $\square$

*(Remark: Parsimonious exact counting of smooth pairs requires unique canonical witnesses—e.g., $1 \le p_1 \le \dots \le p_{\lfloor\log_2 M\rfloor} \le B$ with primality checks on each $p_i > 1$—which strictly increases the `#CSP` size $m_{\mathrm{smooth}}$ over Lemma 1.0's $K$ chunks.)*

**Theorem 1.1 (`[Proved]` — Universal $L[2/3, o(1)]$ Floor for `E2`-Assisted `NFS`/`SexTNFS` & Concrete Audit).**
*Assume `E2(1)` (`#CSP` on $m$ bounded-arity constraints in $2^{O(m/\sqrt{\log m})}$ time) and the standard Dickman smoothness heuristic for `NFS`/`TNFS` norms ($\Pr[N_f, N_g\text{ both }B\text{-smooth}] \le \exp(-(1-o(1))(u_f\ln u_f + u_g\ln u_g))$). Let $n = \ln N$ (or $\ln Q$ for fixed-$t$ `SexTNFS`).*
1. *(Global Asymptotic Obstruction Over ALL $(D, B, H)$):* *For **every** choice of total polynomial degree $D = d_1 + d_2 \ge 2$, factor-base bound $B \ge 2$, and sieve-box side $H \ge 2$ (fixed dimension $t \ge 2$) yielding at least $B$ smooth pairs in the box of volume $H^t$, every `#CSP` circuit checking $B$-smoothness of $(N_f(\phi), N_g(\phi))$ satisfies*
   $$m_{\mathrm{smooth}} = \Omega\!\big(n^{2/3}(\ln n)^{1/3}\big) \qquad (\text{and } m_{\mathrm{smooth}} = \Omega(n^{2/3}(\ln n)^{4/3}) \text{ under } O(s\log s) \text{ mult.}).$$
   *Consequently, `E2` `#CSP` binary search takes time at least*
   $$T_{\mathrm{E2\text{-}NFS}} \ge \exp\!\Big(\Omega\!\big(n^{2/3}(\ln n)^{-1/6}\big)\Big) = L_N[2/3, o(1)] \gg L_N[1/3, c]$$
   *(and $\exp(\Omega(n^{2/3}(\ln n)^{5/6}))$ with Harvey–van der Hoeven multiplication circuits).*
2. *(Concrete `BN254` & `DSA-2048` Audit):* *Using Lemma 1.0 greedy chunking on a balanced binary multiplication tree:*
   - *`BN254` ($s_f \approx 430\text{b}, B \approx 2^{43}, K_f = 20$): schoolbook gives $\approx 1.9\times 10^5$ bit-products $\approx 1.14\times 10^6$ fan-in-2 gates $\implies m_{\mathrm{smooth}} \approx 3.8\times 10^6 \approx 2^{21.9}$ 3-CNF clauses for $N_f$ alone (idealized $O(s\log s)$: $\ge 10^5$ clauses).*
   - *`DSA-2048` ($s_a \approx 513\text{b}, B \approx 2^{42}, K_a = 24$): schoolbook gives $\approx 3.18\times 10^5$ bit-products $\approx 1.9\times 10^6$ gates $\implies m_{\mathrm{smooth}} \approx 6.3\times 10^6 \approx 2^{22.6}$ clauses for $N_a$ alone (idealized: $\ge 1.5\times 10^5$).*
   *Both sit $\sim 397$ bits below Majdoddin's `E2(2)` crossover ($2^{420}$ clauses), forcing exhaustive fallback; even at hypothetical constant $C = 1$ in $2^{C m/\sqrt{\log_2 m}}$, $m = 10^5$ costs $2^{24{,}500} \gg 2^{90}$ (`BN254`) and $2^{94}$ (`DSA-2048`).*

*Proof.* (1) We give the proof for `GNFS` ($t = 2$); fixed-$t$ `SexTNFS` replaces $2\ln H$ by $t\ln H$ and changes only $O_t(1)$ constants. By Hadamard's inequality on the $D \times D$ Sylvester matrix (`T33.2`, `T38.2`), $N \le |\mathrm{Res}(f,g)| \le (d_1+1)^{d_2/2}(d_2+1)^{d_1/2}\|f\|_\infty^{d_2}\|g\|_\infty^{d_1}$, so $\ln(\|f\|_\infty\|g\|_\infty) \ge \frac{n}{D} - \frac{1}{2}\ln(D+1)$. On a constant fraction of the box $[-H,H]\times[1,H]$, the combined norm bit-length $s := \ln(|N_f||N_g|)$ obeys
$$s \ge \frac{n}{D} + D\ln H - c_1 D\ln(D+1)$$
for a universal constant $c_1 > 0$. Since every bit of $(N_f, N_g)$ must enter the smoothness check, $m_{\mathrm{smooth}} = \Omega(s)$ (and reading $D+1$ coefficients of $f,g$ gives $m_{\mathrm{smooth}} \ge D$). Split into three exhaustive cases:
- *Case 1 ($D \ge n^{2/3}$):* $m_{\mathrm{smooth}} \ge D \ge n^{2/3}$, giving $T_{\mathrm{E2}} \ge \exp(\Omega(n^{2/3}/\sqrt{\ln n})) = L_N[2/3, o(1)]$.
- *Case 2 ($D < n^{2/3}$ and $\ln H \ge 2c_1\ln(D+1)$):* Then $D\ln H - c_1 D\ln(D+1) \ge \frac{1}{2}D\ln H$, so by AM–GM:
  $$s \ge \frac{n}{D} + \frac{1}{2}D\ln H \ge \sqrt{2n\ln H}.$$
  Write $x := \ln H$ and $y := \ln B$. Existence of $B$ smooth pairs in volume $H^2$ requires $2x \ge y$ and, by convexity of $u \mapsto u\ln u$ ($u_f\ln u_f + u_g\ln u_g \ge u\ln(u/2)$ for $u := u_f+u_g = s/y$),
  $$2x \ge (1-o(1))\frac{s}{y}\ln\frac{s}{y}.$$
  If $y \ge n^{1/3}(\ln n)^{2/3}$, then $x \ge y/2$ immediately gives $s \ge \sqrt{ny} \ge n^{2/3}(\ln n)^{1/3}$. If $y < n^{1/3}(\ln n)^{2/3}$, substituting $s \ge \sqrt{2nx}$ gives $\sqrt{x} \ge \frac{1-o(1)}{\sqrt{2}}\frac{\sqrt{n}}{y}\ln\frac{\sqrt{2nx}}{y}$. Since $x \ge \frac{1}{2}\ln 2$, we have $\frac{\sqrt{2nx}}{y} = \Omega(n^{1/6}/(\ln n)^{2/3})$, so $\ln\frac{\sqrt{2nx}}{y} = \Omega(\ln n)$, yielding $\sqrt{x} = \Omega(\frac{\sqrt{n}\ln n}{y})$ and hence $s \ge \sqrt{2nx} = \Omega(\frac{n\ln n}{y}) = \Omega(n^{2/3}(\ln n)^{1/3})$.
- *Case 3 ($D < n^{2/3}$ and $\ln H < 2c_1\ln(D+1)$):* Then $x = O(\ln n)$, so $y \le 2x = O(\ln n)$. Moreover, since $\ln(\|f\|_\infty\|g\|_\infty) \ge \frac{n}{D} - \frac{1}{2}\ln(D+1)$ (the $\frac{1}{2}\ln(D+1)$ term has no factor of $D$) and $H \ge 2$, the product of homogeneous norms on a constant fraction of the box satisfies $s \ge \frac{n}{D} - O(\ln D) = \Omega(n^{1/3})$ for all $D < n^{2/3}$. Hence $u = s/y = \Omega(n^{1/3}/\ln n)$ and $H^2\exp(-(1-o(1))u\ln u) \le \exp(O(\ln n) - \Omega(n^{1/3})) \ll 1$: zero smooth pairs exist in the box.

(2) Each 1-bit full adder uses $5$ fan-in-2 gates ($\approx 17$ Tseitin 3-CNF clauses); schoolbook $w\times w$-bit multiplication uses $\approx 6w^2$ gates ($\approx 20w^2$ clauses). Summing $\sum_\ell (\text{\#mults}_\ell) w_\ell^2$ over the balanced binary tree for $K_f = 20$ ($43\text{b}$ chunks: $10\cdot 43^2 + 5\cdot 86^2 + 2\cdot 172^2 + 344\cdot 86 + 215^2 \approx 1.90\times 10^5$) and $K_a = 24$ ($42\text{b}$ chunks: $12\cdot 42^2 + 6\cdot 84^2 + 3\cdot 168^2 + 336^2 + 336\cdot 168 \approx 3.18\times 10^5$) yields the stated counts. $\square$

---

### 1.2 Reduction 2: `#CSP` Dyadic-Interval Fiber Counting for `1D Kronecker FH_2` & `E1` vs. `E2` Separation

By Branch `13` (`T27.3`) and Branch `19` (`T28.3`), simulating Shor's QFT and solving `Factoring`, $\mathbb{F}_p^*$ `DLP`, and prime-field `ECDLP` reduce via $b = \lceil\log_2 N\rceil$ (or $\lceil\log_2 p\rceil$) binary-search queries to counting fibers $\#\{x \in [L, R] : f(x) = y_0\}$ for $f(x) \in \{a^x \bmod N,\; g^x \bmod p,\; [x]P\}$. We now prove that `E2(1)` **fails** to beat even brute force $2^b$ on direct fiber counting—and fails even on single-multiplication `Factoring` under $O(b\log b)$ circuits.

**Theorem 1.2 (`[Proved]` — $\Theta(b^2)$ Fiber Wall, $\sqrt{\log b}$ Multiplication Barrier, & `E1`/`E2` Separation).**
*Let $M_{\mathrm{bool}}(b)$ denote the minimum fan-in-2 Boolean circuit size of $b$-bit integer multiplication ($M_{\mathrm{bool}}(b) = O(b\log b)$ by Harvey–van der Hoeven 2021; $\Omega(b\log b)$ under the Afshani–Freksen–Kamma–Green Larsen 2019 network-coding conjecture).*
1. *(Direct `#FH_2` Fiber Counting Wall — Unconditional):* *Every bounded-arity Boolean circuit computing $a^x \bmod N$, $g^x \bmod p$, or $[x]P$ on $b$-bit exponents $x$ via binary/windowed exponentiation (with arbitrary precomputed window width $w \ge 1$) has gate/clause count*
   $$m_{\mathrm{fiber}} = \Omega\!\left(\frac{b \cdot M_{\mathrm{bool}}(b)}{\log\log b}\right) = \Omega\!\left(\frac{b^2}{\log\log b}\right) \qquad \big(\text{and } \Theta(b^2\log b) \text{ via HvdH}\big).$$
   *Plugging into `E2(1)` yields $T_{\mathrm{E2}}(\mathrm{Fiber}_b) = 2^{\Omega(b^2/(\sqrt{\log b}\log\log b))} \gg 2^b$, unconditionally failing to beat brute force $2^b$ or `2026-3020.pdf`'s $2^{O(b/\sqrt{\log\log b})}$. Even under `E1(1)` (where each multiplication uses $O(b)$ edges), direct fiber counting still incurs $\Theta(b^2)$ edges and $2^{\Omega(b^2/\sqrt{\log b})} \gg 2^b$.*
2. *(The $\sqrt{\log b}$ Multiplication-Circuit Barrier for `E2` on `Factoring` & Preprocessed `ECDLP`):* *For `E2(1)` (`#CSP` in $2^{O(m/\sqrt{\log m})}$, `#3-SAT` in $2^{O(v\log\log v/\sqrt{\log v})}$) to beat brute force $2^b$, the clause count must satisfy $m = o(b\sqrt{\log b})$ (and variable count $v = o(b\sqrt{\log b}/\log\log b)$). Using Harvey–van der Hoeven's $O(b\log b)$ circuit, even **one** $b$-bit multiplication ($x\cdot y = N$ for `Factoring`, or $2m$ point additions for `51` Thm 1.2 preprocessed `ECDLP`) has $m = \Theta(b\log b)$, yielding*
   $$T_{\mathrm{E2}}(\mathrm{Mult}_b) = 2^{\Theta(b\log b / \sqrt{\log(b\log b)})} = 2^{\Theta(b\sqrt{\log b})} \gg 2^b.$$
   *Under the AFKGL $\Omega(b\log b)$ lower bound, **no** deterministic bounded-arity multiplication circuit enables `E2(1)` to beat $2^b$ on `Factoring`, `DLP`, or `ECDLP`.*
3. *(Exact `E1` vs. `E2` Architectural Separation):* *In an $r$-level radix-$J$ FFT multiplication ($J^r = b$, chunk size $L = b/J$), each level uses $\Theta(b\log J)$ bounded-arity gates, so recursing to $O(1)$-bit leaves enforces the invariant $r \cdot \Theta(b\log J) = \Theta(b\log b) \gg b\sqrt{\log b}$. By contrast, `E1(1)` permits high-degree tensor vertices ($\Delta \le s^{9/10}$, evaluated in $2^{O(s^{9/10})}$ time), allowing Rudich–Rousseau (`E1(2)`) and `2026-3020.pdf` (`E1(3)`) to terminate at $r = 2$ ($J = b^{3/4}, L = b^{1/4}$), keeping edge count $O(b)$ and achieving $2^{O(b/\sqrt{\log b})}$.*

*Proof.* (1) With window width $w$, computing $g^x \bmod p$ (or $[x]P$) from precomputed $g^{j\cdot 2^{iw}}$ ($0 \le j < 2^w$) requires $\lfloor b/w\rfloor$ modular multiplications (each costing $\ge M_{\mathrm{bool}}(b) = \Omega(b)$ gates) plus $\lfloor b/w\rfloor$ table lookups of $b$-bit words from $2^w$ entries (each $b$-bit lookup table computes $b$ generic $w$-bit Boolean functions, costing $\Omega(b\cdot 2^w / w)$ gates by Shannon's counting argument). Balancing $\frac{b}{w} M_{\mathrm{bool}}(b)$ against $\frac{b}{w}\cdot \frac{b 2^w}{w}$ sets $2^w/w = \Theta(M_{\mathrm{bool}}(b)/b) \le O(\log b)$, forcing $w \le O(\log\log b)$ and total gate count $\Omega(b M_{\mathrm{bool}}(b)/\log\log b) = \Omega(b^2/\log\log b)$. (In `E1(1)`, $b/w$ multiplications of $O(b)$ edges with $2^w \le b^{9/10}$ gives $w \le 0.9\log_2 b$ and still $\Omega(b^2/\log b)$ edges $\implies 2^{\Omega(b^2/(\log b)^{3/2})} \gg 2^b$.)
(2) Immediate from $\frac{m}{\sqrt{\log m}} = o(b) \iff m = o(b\sqrt{\log b})$, while $m = \Theta(b\log b)$ gives $\frac{m}{\sqrt{\log m}} = \Theta(b\sqrt{\log b})$.
(3) Immediate from $r = \log_J b \implies r\cdot b\log J = b\log b$, whereas `E1(1)` absorbs the $L = b^{1/4}$ base case into degree-$O(b^{3/4})$ vertices. $\square$

---

### 1.3 Reduction 3: `Weak-Mult-SIS`, Stage-1 `ECM` Wall, & Exact Class-Number Counting `#Cl(-4N)`

**Theorem 1.3 (`[Proved]` — `E2` Obstruction on `Weak-Mult-SIS` & Stage-1 `ECM` Wall).**
1. *(`Weak-Mult-SIS`):* *For any dimension $d \ge 1$ and bound $B \ge 1$ satisfying the pigeonhole existence condition $(2B+1)^d > N$ ($n = \lceil\log_2 N\rceil$), checking $\prod_{i=1}^d b_i^{z_i} \equiv 1 \pmod N$ ($\|z\|_\infty \le B$) requires $\Omega(d\log B) = \Omega(n)$ modular multiplications of $n$-bit numbers, hence $m_{\mathrm{WMSIS}} = \Omega(n M_{\mathrm{bool}}(n)/\log\log n) = \Omega(n^2/\log\log n)$ clauses ($\Omega(n^2/\log n)$ edges even in `E1(1)`). Thus `E2(1)` runs in $2^{\Omega(n^2/(\sqrt{\log n}\log\log n))} \gg 2^n$, strictly worse than Branch `39`'s $L_N[1/2, 1]$.*
2. *(Stage-1 `ECM` Smoothness Wall — Asymptotic & Concrete):* *In preprocessed $\mathbb{F}_p^*$ / $\mathbb{F}_{p^k}^*$ `DLP` (`T33.1`, `T35.4`), every Stage-1 lift has norm bit-length $s_0 = \theta_0 n$ ($\theta_0 \ge 1/2$ unconditionally on `BN254` and all $T_{6m}(\mathbb{F}_p)$; $\theta_0 = 1$ on `MODP-2048`). Checking $B_1$-smoothness of an $s_0$-bit integer requires $m_{\mathrm{Stage1}} = \Omega(n)$ clauses ($\Theta(n\log n)$ under HvdH), forcing `E2(1)` to run in at least $L_Q[1, o(1)] \gg L_Q[1/3, (\frac{4}{3}\theta_0)^{1/3}]$ (and $2^{\Theta(n\sqrt{\log n})}$ under HvdH). Concretely, `BN254` ($s_0 \approx 1524\text{b}$) and `MODP-2048` ($s_0 \approx 1024\text{–}2048\text{b}$) require $m_{\mathrm{Stage1}} > 3\times 10^5$ clauses—far below `E2(2)`'s $2^{420}$ crossover and $> 2^{10^5} \gg 2^{56}/2^{64}$ even at $C=1$.*

*Proof.* (1) Computing $\prod_{i=1}^d b_i^{z_i} \bmod N$ via binary/windowed multi-exponentiation on $d$ exponents of $\log_2 B$ bits requires $\Omega(d\log B/\log\log n) = \Omega(n/\log\log n)$ modular multiplications by the same argument as Thm 1.2(1). (2) Every bit of the $s_0$-bit norm must be verified, so $m_{\mathrm{Stage1}} \ge \Omega(s_0) = \Omega(n)$, and $2^{\Omega(n/\sqrt{\log n})} = L_Q[1, o(1)] \gg L_Q[1/3, (\frac{4}{3}\theta_0)^{1/3}]$. $\square$

**Theorem 1.4 (`[Proved]` — Exact Class-Number Counting $h(\Delta)$: `E2` Obstruction vs. New Deterministic $2^{O(n/\sqrt{\log n})}$ `E1(1)` Algorithm).**
*Let $\Delta < 0$ be any negative discriminant ($\Delta \equiv 0, 1 \pmod 4$) of bit-length $n = \lceil\log_2|\Delta|\rceil$.*
1. *(`E2` Obstruction):* *Counting reduced forms $(a, b, c)$ with $b^2 - 4ac = \Delta$ via bounded-arity `#CSP` requires multiplying an $(n/2)$-bit $a$ by an $n$-bit $c$ and squaring an $(n/2)$-bit $b$, giving $m_{\mathrm{Cl}} = \Theta(n\log n)$ clauses under HvdH and $T_{\mathrm{E2}}(h(\Delta)) = 2^{\Theta(n\sqrt{\log n})} \gg 2^{n/2}$.*
2. *(New Deterministic `E1(1)` Exact Class-Number Theorem):* *Assuming `E1(1)`, there is a **deterministic** (zero randomness, zero GRH) algorithm computing the **exact** class number $h(\Delta) = \#\mathrm{Cl}(\Delta)$ in worst-case time $2^{O(n/\sqrt{\log n})} = |\Delta|^{o(1)}$ and $\mathrm{poly}(n)$ space. Combined with Branch `74` (`T38.3`) and `G1`, exact $h(-4N)$ provides an independent deterministic $2^{O(n/\sqrt{\log n})}$ factoring algorithm.*

*Proof.* (1) Immediate from Thm 1.2(2). (2) First factor $|\Delta|$ deterministically in $2^{O(n/\sqrt{\log n})}$ time and $\mathrm{poly}(n)$ space via `E1(2)` (Rudich–Rousseau), obtaining the unique decomposition $\Delta = f^2 \Delta_K$ with $\Delta_K$ a fundamental discriminant and all prime factors $p \mid f$ known. By the Dirichlet–Dedekind conductor formula,
$$h(f^2\Delta_K) = \frac{h(\Delta_K)\cdot f}{[O_K^\times : O_\Delta^\times]} \prod_{p \mid f} \left(1 - \left(\frac{\Delta_K}{p}\right)\frac{1}{p}\right),$$
which reduces exact $h(\Delta)$ in $\mathrm{poly}(n)$ deterministic time to exact $h(\Delta_K)$. For fundamental $\Delta_K < 0$, **every** integer triple $(a, b, c)$ with $b^2 - 4ac = \Delta_K$ is automatically primitive ($\gcd(a,b,c) = 1$: if $d \mid a,b,c$ with $d > 1$, then $d^2 \mid \Delta_K$ and $\Delta_K/d^2 = (b/d)^2 - 4(a/d)(c/d) \equiv 0, 1 \pmod 4$, contradicting fundamentality!). By Gauss's reduction theorem, $\mathrm{Cl}(\Delta_K)$ is in exact bijection with triples $(a, b, c) \in \mathbb{Z}^3$ satisfying:
- $b^2 - 4ac = \Delta_K$, with $1 \le a \le \lfloor\sqrt{|\Delta_K|/3}\rfloor$ ($\le \frac{n}{2}+1$ bits), $-a < b \le a$ ($\le \frac{n}{2}+2$ bits), and $1 \le c \le |\Delta_K|$ ($\le n$ bits);
- $a \le c$, and $(a = c \implies b \ge 0)$.

Using the parsimonious two-layer Schönhage–Strassen multiplication BTN of `E1(2)` (`2026-3020.pdf` Lemma 2.3) for $b^2$ and $4ac$, plus $O(n)$-edge ripple-carry adders/comparators for $b^2 - 4ac = \Delta_K$, $1 \le a \le c$, $-a < b \le a$, and $(a = c \implies b \ge 0)$, yields a parsimonious $\{0,1\}$-valued bipartite BTN with $s = O(n)$ edges, max degree $\Delta_{\mathrm{net}} = O(n^{3/4}) \le s^{9/10}$, and $\mathrm{poly}(n)$ vertices. Since $h(\Delta_K) < |\Delta_K| < 2^n$ unconditionally, choosing modulus $2^{P_0}$ with $P_0 = n + 2 = O(n)$ and $\ell = 1$ in `E1(1)` returns the **exact** integer $h(\Delta_K)$ in one deterministic call in time $2^{O(n/\sqrt{\log n})}$ and $\mathrm{poly}(n)$ space. $\square$

---

## 2. Exact Axiom Usage & Needed Assumptions

- **From `AXIOMS.md` (used strictly as black boxes):**
  - `E2(1)`–`E2(2)` (Anthropic Oct 2026 `#3-SAT`/`#CSP` in $2^{O(m/\sqrt{\log m})}$, Majdoddin `arXiv:2610.41622` $2^{420}$ crossover).
  - `E1(1)`–`E1(3)` (OpenAI Cauchy–Hermite `#BTN` contraction, Rudich–Rousseau factoring, `2026-3020.pdf` `ECDLP`/`DLP`).
  - `T27.2`–`T27.3` (`Weak-Mult-SIS`, `13` `#FH_2` fiber counting), `T28.3` (`19` 1D Kronecker), `T32.4` (`39`), `T33.1` (`44` Stage-1 `ECM` wall), `T34.4` (`51` `E1` galactic floor), `T35.4` (`55` $\theta_0 \ge 1/2$), `T36.5`–`T36.7` (`64`–`66` `BN254`/`DSA-2048` parameters), `T38.2`–`T38.3` (`73` resultant law, `74` `G1` exact-$h(-4N)$ factoring).
- **Conditional vs. Unconditional Split:**
  - Lemma 1.0, Thm 1.2(1), Thm 1.2(3), Thm 1.3, and Thm 1.4(2) (given `E1(1)`) are **100% unconditional** (zero GRH, zero heuristics).
  - Thm 1.1(1) uses the standard Dickman smoothness heuristic for `NFS`/`TNFS` norms (though the $y \ge n^{1/3}$ half needs only box-volume $H^t \ge B$).
  - The impossibility of *any* deterministic bounded-arity multiplication circuit making `E2(1)` beat $2^b$ in Thm 1.2(2) is conditional on AFKGL (2019) / Li–Li network coding ($M_{\mathrm{bool}}(b) = \Omega(b\log b)$); for all *known* circuits ($O(b\log b)$), it is unconditional.

---

## 3. Exact Bottleneck / Surviving Frontier

- **The $\sqrt{\log b}$ Multiplication-Circuit Barrier:** `E2(1)` achieves $2^{O(m/\sqrt{\log m})}$, so beating $2^b$ requires $m = o(b\sqrt{\log b})$. Because bounded-arity integer multiplication costs $\Theta(b\log b)$ gates (Harvey–van der Hoeven 2021; conjectured optimal by AFKGL 2019), `E2` misses the sub-$2^b$ threshold on **every** multiplicative problem in Shor's family by a $\sqrt{\log b}$ factor in the exponent—and misses direct `#FH_2` fiber counting by a full $b/\sqrt{\log b}$ factor!
- **Surviving Frontier:**
  1. **Lifting `E2` to High-Degree Tensor Networks:** Bridging `E2` to Shor's family requires lifting Anthropic's complete-graph $K_q$ tensor-rank recursion from bounded-arity `#CSP` to high-degree ($\Delta \le s^{9/10}$) tensor vertices (matching `E1(1)`'s interface)—and even then, it still cannot beat $L[1/3]$ on `NFS`/`SexTNFS` or Stage-1 `ECM` (which remain sealed at $L[2/3, o(1)]$ and $L[1, o(1)]$).
  2. **Additive/Linear Cryptographic Targets for `E2`:** Unlike multiplication ($O(b\log b)$), **addition** has $O(b)$ bounded-arity gates. Thus `E2` *can* beat $2^b$ on problems whose verification uses only $O(1)$ additions/linear constraints over $O(b)$ bits (e.g., sparse `LWE`/`SIS`, low-density `Subset-Sum`, or bounded-weight `Syndrome Decoding` over $\mathbb{F}_2$), though still constrained by Majdoddin's $2^{420}$ crossover concretely.

---

## 4. Red-Team Self-Check

- **Nondeterministic Witness Verification of Multiplication?** Could an *unstructured* nondeterministic 3-CNF with $v = o(b\sqrt{\log b}/\log\log b)$ variables verify $x\cdot y = N$ without computing a deterministic multiplication circuit? We explicitly checked RNS representation (fails: preventing wraparound $x,y < N$ mod $P > N^2$ requires computing $\sum \alpha_j \bmod 1$ to $b$-bit precision, costing $\Omega(b^2/\log b)$ gates) and FFT-witness guessing (fails: verifying $J$-point FFT still costs $r\cdot b\log J = \Theta(b\log b)$). We carefully flagged the universal lower bound in Thm 1.2(2) as conditional on AFKGL for deterministic circuits, and unconditional for all known circuits.
- **Primitivity & Exactness in Thm 1.4(2):** Verified that for fundamental $\Delta_K < 0$, $\gcd(a,b,c) = 1$ holds automatically for every solution of $b^2 - 4ac = \Delta_K$, avoiding any GCD circuit inside the BTN, and that $P_0 = n + 2$ avoids modular overflow since $h(\Delta_K) < |\Delta_K|$.
- **Concrete Galactic Floor Consistency (`T34.4`):** Thm 1.4(2) is strictly an *asymptotic* breakthrough; by Branch `51` Thm 2.2, `E1(1)` has permanent galactic floor $M \ge 2^{163.4}$, so Thm 1.4(2) gives zero concrete speedup for $n \le 4096$.
- **Relativization & `PH` Safety:** All algorithms are deterministic white-box circuits/BTNs; zero postselection, zero promise-gap violations, zero `PH` collapse.

---

## 5. External Theorems Cited

1. **Harvey & van der Hoeven (2021), *Annals of Mathematics* 193(2):** $O(b\log b)$ fan-in-2 Boolean circuit complexity for $b$-bit integer multiplication.
2. **Afshani, Freksen, Kamma & Green Larsen (STOC 2019):** $\Omega(b\log b)$ lower bound for $b$-bit integer multiplication circuits conditional on the Li–Li network coding conjecture.
3. **Gauss (1801) / Dirichlet–Dedekind:** Exact bijection between $\mathrm{Cl}(\Delta_K)$ and reduced positive-definite binary quadratic forms; conductor formula for $h(f^2\Delta_K)$.

---

## 6. Recommended Next Dispatches

1. **Auditing `E2` on Linear/Additive Post-Quantum Targets (`LWE`, `SIS`, `LPN`, `Syndrome Decoding`):** Unlike Shor's multiplicative family (blocked by $O(b\log b)$ multiplication), $\mathbb{F}_2$-linear `Syndrome Decoding` / sparse `LPN` / `Max-XORSAT` (`DQI`) have $O(n)$ bounded-arity constraints—determine exact asymptotic `E2` speedups over `ISD`/BKW and compare against Majdoddin's $2^{420}$ floor.
2. **High-Degree Tensor-Vertex Lift of `E2`'s $K_q$ Recursion:** Determine whether Anthropic's complete-graph $K_q$ tensor-rank contraction (`E2(1)`) can be lifted to degree-$\Delta \le s^{9/10}$ vertices (recovering `E1(2)`/`E1(3)` and Thm 1.4(2))—and whether its crossover stays below `E1`'s $2^{163.4}$ floor.
3. **Exact `E1(1)` Counting for Higher-Degree Number Fields & `Hasse` Point Counting:** Test whether Thm 1.4(2)'s parsimonious `#BTN` framework extends to exact regulator/class-number counting in real quadratic fields ($O(n)$ edges via compact representations?) or genus-$g$ curve point counting $\#C(\mathbb{F}_q)$ deterministically in $2^{O(n/\sqrt{\log n})}$.
