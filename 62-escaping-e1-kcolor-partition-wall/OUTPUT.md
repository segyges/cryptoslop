# Branch 62: Escaping the $K$-Color Partition Wall in `E1` — Non-Cauchy–Hermite Subexponential Contraction & Universal Algebraic Crossover Floor

**Executive Verdict:** `KILL / OBSTRUCTION` (Universal Algebraic Crossover Seal for Cryptographic Sizes $b \le 4096$)

- **Route A Sealed (All Three Non-Cauchy–Hermite Substitutions Fail to Beat `GNFS` / Pollard-$\rho$):**
  1. *Reed–Muller / Multivariate $\mathbb{F}_q$-Interpolation (`Theorem 1.1`):* Replacing `E1`'s 2-adic Cauchy–Hermite ring with unweighted degree-$D$ polynomials in $K$ variables over $\mathbb{F}_q$ enforces $\binom{K+D}{K} \ge 2^{M_{\mathrm{cross}}}$ for faithful cut-separation, collapsing $2^{O(s/\sqrt{\log s})}$ back to $2^{\Omega(s)}$.
  2. *Direct Toom–$k$ / Schönhage–Strassen Bilinear Contraction (`Theorem 1.2`):* Unlocking Toom-$k$ ($k \ge 2$) bilinear inversion on $x \cdot y = N$ requires resolving $2k-2$ carries of $\approx \frac{n}{2k}$ bits each, blowing up the carry-tuple space to $\Theta(2^{(1-1/k)n}) \ge 2^{n/2}$ (strictly worse than Pollard–Strassen $2^{n/4}$ and `GNFS`).
  3. *Williams' `ACC^0`/FMM Polynomial Method (`Theorem 1.3`):* Because the nonlinear outer gate $f_{\mathrm{SYM}}$ forces materializing all $N^2 = 2^{n-k}$ entries of $A \cdot B$ while constructing the $2^k$-batched circuit costs $\Omega(2^k)$, Williams' 2-way FMM method obeys the unconditional floor $T \ge 2^k + 2^{n-k} \ge 2 \cdot 2^{n/2}$—**never** beating Pollard-$\rho$ ($2^{b/2}$) on `ECDLP` or Pollard–Strassen ($2^{n/4}$) on `Factoring` at *any* bit-length, even at $\omega = 2$ and rank $R = 1$.
- **Route B Resolved (`Theorem 2.1` — Exact $\Theta(n)$ Bit-Level Treewidth of Every Multiplier & `ECDLP` Circuit):** Using a self-contained Robertson–Seymour shift-separator proof, **every** $n$-bit integer multiplication circuit $M_n(x, y)$ (schoolbook, Karatsuba, Toom–Cook, or Schönhage–Strassen/FFT—arbitrary fan-in!) satisfies $\mathrm{tw}(M_n) \ge \lceil \lfloor n/2 \rfloor / 64 \rceil - 1 = \Omega(n)$ (and schoolbook achieves $\mathrm{pw}(M_n) \le 2n + O(1)$), dispelling the word-level $O(n/\log n)$ FFT misconception. Consequently, every $\mathbb{F}_p$-arithmetic `ECDLP` circuit has $\mathrm{tw} = \Theta(b)$ ($\le 5b + O(1)$ via projective double-and-add), locking all standard treewidth tensor contractions at $2^{\Theta(b)}$ while isolating the exact $s / \sqrt{\log s} \ll \mathrm{tw}$ regime where `E1` separates from $2^{\mathrm{tw}}$.
- **Route C Universal Crossover Seal (`Theorem 3.1`):** For *any* black-box BTN contraction algorithm running in time $T(s) = 2^{c C_{\mathrm{alg}} s / f(s)}$ on an $s = c_{\mathrm{EC}} b$-edge `ECDLP` BTN (or $s = c_{\mathrm{fac}} n$-edge `Factoring` BTN), beating Pollard-$\rho$ requires $f(c_{\mathrm{EC}} b) > 2 c C_{\mathrm{alg}} c_{\mathrm{EC}}$ (and beating `GNFS` requires $f(c_{\mathrm{fac}} n) > c C_{\mathrm{alg}} c_{\mathrm{fac}} / \gamma_{\mathrm{GNFS}}(n)$). For **every** logarithmic-family savings $f(s) = (\log_2 s)^\theta$ with $\theta \le 1$ (even an unproved $2^{s/\log_2 s}$ algorithm with unit constant), $b_{\min}^* > \frac{1}{c_{\mathrm{EC}}} 2^{(2 c C_{\mathrm{alg}} c_{\mathrm{EC}})^{1/\theta}} \ge 2^{94.4}$ (realistic $c_{\mathrm{EC}} = 500$: $b_{\min}^* > 2^{991}$). Crossing below Pollard-$\rho$ at $b = 256$ (`secp256k1`) or `GNFS` at $n = 2048\text{–}4096$ requires **root-subexponential general BTN contraction $T(s) = 2^{O(s^{0.41})}$** (or $(\log_2 s)^{2.44\text{–}2.80}$ savings at $c C_{\mathrm{alg}} = 1$).
- **Bottom Line:** The cryptographic-range galactic floor ($b \le 4096$) is **not** specific to Cauchy–Hermite $K$-color partitioning; it is enforced universally by the gadget-overhead multiplier $c_{\mathrm{EC}}$ (and $c_{\mathrm{fac}}/\gamma_{\mathrm{GNFS}}$) against every `ETH`-refutation-scale ($2^{s/\mathrm{polylog}(s)}$) contraction mechanism.

---

## 1. Main Findings, Theorems & Self-Contained Proofs

### 1.1 Route A: Algebraic Substitutions for Cauchy–Hermite (`Theorems 1.1–1.3`)

**Theorem 1.1 (`[Proved]` — Unweighted Reed–Muller $\mathrm{RM}_q(D, K)$ Cut-Separation Obstruction).**
*Let $G = (U, V, E)$ be a bipartite BTN whose vertices are partitioned into $g \ge 2$ groups, leaving $M_{\mathrm{cross}}$ cross-group edges $E_{\mathrm{cross}} \subseteq E$. Suppose an algebraic contraction scheme encodes each cross-group edge $e \in E_{\mathrm{cross}}$ by a monomial $\mathbf{y}^{\mathbf{a}_e}$ ($\mathbf{a}_e \in \mathbb{Z}_{\ge 0}^K$) in $K$ variables over $\mathbb{F}_q$ (with total degree $\le D$ over all assignments $x \in \{0,1\}^{M_{\mathrm{cross}}}$) such that the encoding faithfully separates all Boolean states across the cut (i.e., the map $x \mapsto \sum_{e \in E_{\mathrm{cross}}} x_e \mathbf{a}_e$ is injective on $\{0,1\}^{M_{\mathrm{cross}}}$). Then the dimension $N_{\mathrm{RM}} = \binom{K+D}{K}$ of the ambient degree-$D$ Reed–Muller space satisfies:*
$$N_{\mathrm{RM}} = \binom{K + D}{K} \ge 2^{M_{\mathrm{cross}}}.$$
*In particular, on any $s$-edge BTN whose balanced $g$-partition has $M_{\mathrm{cross}} = \Omega(s)$ (including all expanders and the Schönhage–Strassen BTNs of `E1(2)`–`E1(3)`), unweighted Reed–Muller interpolation incurs time $\Omega(2^{M_{\mathrm{cross}}}) = 2^{\Omega(s)}$, strictly losing `E1`'s $2^{O(s/\sqrt{\log s})}$ speedup.*

*Proof.* For each assignment $x \in \{0,1\}^{M_{\mathrm{cross}}}$, the product $\prod_{e \in E_{\mathrm{cross}}} \mathbf{y}^{x_e \mathbf{a}_e} = \mathbf{y}^{\mathbf{v}(x)}$ has exponent vector $\mathbf{v}(x) = \sum_{e \in E_{\mathrm{cross}}} x_e \mathbf{a}_e \in \mathbb{Z}_{\ge 0}^K$ with $\|\mathbf{v}(x)\|_1 \le D$. By injectivity on $\{0,1\}^{M_{\mathrm{cross}}}$, the $2^{M_{\mathrm{cross}}}$ exponent vectors $\{\mathbf{v}(x)\}$ are pairwise distinct elements of $\{\mathbf{v} \in \mathbb{Z}_{\ge 0}^K : \sum_{i=1}^K v_i \le D\}$. The cardinality of this simplex is exactly $\binom{K+D}{K}$, giving $\binom{K+D}{K} \ge 2^{M_{\mathrm{cross}}}$. *(Remark: This explains why `E1(1)` cannot simply replace $\mathcal{B}_{P_0,\ell}$ with $\mathrm{RM}_q(D, K)$: `E1(1)` avoids $2^{M_{\mathrm{cross}}}$ precisely because it does NOT injectively separate cross-group edges in one monomial space—it compresses intra-bucket-pair edges into weight-graded $K$-color modes separated across $u_0$ distinct 2-adic valuation layers, which is the exact source of the $g_0^{2u_0}$ packing wall.)* $\square$

---

**Theorem 1.2 (`[Proved]` — Direct Toom–$k$ / Schönhage–Strassen Bilinear Carry-Space Blowup).**
*Let $N$ be an $n$-bit integer ($n$ even) and consider inverting $x \cdot y = N$ ($x, y \in [0, 2^{n/2})$) via Toom–$k$ bilinear polynomial multiplication ($k \ge 2$) in base $B = 2^m$ ($m = \lceil n/(2k) \rceil$): $X(t) = \sum_{i=0}^{k-1} x_i t^i$, $Y(t) = \sum_{j=0}^{k-1} y_j t^j$, $X(t)Y(t) = \sum_{\ell=0}^{2k-2} z_\ell t^\ell$. To recover the uncarried polynomial coefficients $(z_0, \dots, z_{2k-2})$ from the base-$B$ expansion $N = \sum_{\ell=0}^{2k-1} N_\ell B^\ell$ so as to apply the $2k-1$ pointwise bilinear evaluations $p_r = X(t_r)Y(t_r)$, the carries $(c_0, \dots, c_{2k-3})$ satisfy $z_\ell + c_{\ell-1} = N_\ell + B c_\ell$ ($c_{-1} = 0$, $c_{2k-2} = N_{2k-1}$), and the number of valid carry tuples $(c_0, \dots, c_{2k-3})$ is:*
$$|\mathcal{C}_k(N)| = \prod_{\ell=0}^{2k-3} \Theta(\min(\ell+1, 2k-1-\ell) \cdot B) = \Theta_k\!\left(B^{2k-2}\right) = \Theta_k\!\left(2^{\left(1 - \frac{1}{k}\right) n}\right).$$
*Thus for every $k \ge 2$, direct carry-enumeration bilinear inversion costs $\Omega(2^{(1-1/k)n}) \ge \Omega(2^{n/2})$ (Karatsuba $k=2$: $2^{n/2}$; Toom-3: $2^{2n/3}$; FFT $k \to \infty$: $2^n$), never beating Pollard–Strassen $\tilde{O}(2^{n/4})$ or `GNFS` $L_N[1/3, 1.923]$.*

*Proof.* Since $0 \le x_i, y_j < B$, each $z_\ell = \sum_{i+j=\ell} x_i y_j$ lies in $[0, \mu_\ell (B-1)^2]$ where $\mu_\ell = \min(\ell+1, 2k-1-\ell)$. From $B c_\ell = z_\ell + c_{\ell-1} - N_\ell$ (for $0 \le \ell \le 2k-3$), each carry $c_\ell$ ranges over an interval of length $\Theta(\mu_\ell B)$ (with $c_{2k-2} = N_{2k-1}$ fixed by the top limb of $N$). Fixing $(c_0, \dots, c_{2k-3})$ uniquely determines all $2k-1$ coefficients $z_\ell = N_\ell + B c_\ell - c_{\ell-1}$ (and hence all $2k-1$ pointwise products $p_r = X(t_r)Y(t_r)$), while distinct carry tuples produce distinct polynomial coefficient vectors $(z_0,\dots,z_{2k-2})$. There are $2k-2$ independent carry variables, each of range $\Theta(\mu_\ell B)$, yielding $|\mathcal{C}_k(N)| = \Theta_k(B^{2k-2}) = \Theta_k(2^{(2k-2)n/(2k)}) = \Theta_k(2^{(1-1/k)n})$. (Keeping the carries *inside* a tensor network without enumerating them reduces directly to Route B, Theorem 2.1, where treewidth $\Omega(n)$ enforces $2^{\Omega(n)}$ standard contraction time.) $\square$

---

**Theorem 1.3 (`[Proved]` — Williams' Polynomial Method Unconditional $2^{n/2}$ Floor & Linear Unique-Witness Barrier).**
*Let $C : \{0,1\}^n \to \{0,1\}$ be a Boolean verification circuit (with $n = b$ for `ECDLP` $[k]G = P$, or $n = \lfloor (\log_2 N)/2 \rfloor$ for `Factoring` $x \mid N$).*
1. *(2-way FMM `SYM`-of-`AND` / Williams Polynomial Method):* *Suppose an algorithm batches $k \in \{0, \dots, n\}$ variables into $C'(x^{(1)}, x^{(2)}) = \bigvee_{x^{(3)} \in \{0,1\}^k} C(x^{(1)}, x^{(2)}, x^{(3)})$ (constructing $C'$ of size $\ge 2^k$), represents $C'(x^{(1)}, x^{(2)}) = f_{\mathrm{SYM}}\big((A \cdot B)_{x^{(1)}, x^{(2)}}\big)$ for matrices $A \in \mathbb{Z}^{N_1 \times R}, B \in \mathbb{Z}^{R \times N_2}$ with $N_1 N_2 = 2^{n-k}$, computes $A \cdot B$, and evaluates the nonlinear outer function $f_{\mathrm{SYM}}$ entrywise on all $N_1 N_2$ entries. Then its runtime satisfies unconditionally (even for rank $R = 1$ and matrix multiplication exponent $\omega = 2$):*
   $$T_{\mathrm{Williams}} \ge 2^k + 2^{n-k} \ge 2 \cdot 2^{n/2}.$$
   *Hence Williams' 2-way FMM polynomial method NEVER beats Pollard-$\rho$ ($2^{b/2}$) on `ECDLP` or Pollard–Strassen ($\tilde{O}(2^{(\log_2 N)/4})$) on `Factoring` at any bit-length.*
2. *(Linear / Non-`SYM` Exact & Summable-Error Polynomials):* *If instead $C$ has a unique witness $w^* \in \{0,1\}^n$ (as in prime-order `ECDLP` or semiprime `Factoring` with $x < \sqrt{N}$) and is represented directly without $f_{\mathrm{SYM}}$ by a multilinear polynomial $P \in \mathbb{F}[x_1,\dots,x_n]$ (over any field $\mathbb{F}$) so that $\sum_x P(x)$ can be evaluated linearly, then:*
   - *Exact equality $P(x) = C(x)$ on $\{0,1\}^n$ forces $\deg(P) = n$ uniquely.*
   - *Any randomized polynomial family $\mathcal{P}$ over $\mathbb{F}_p$ preserving the sum $\sum_{x \in \{0,1\}^n} \mathcal{P}(x) \equiv 1 \pmod p$ with probability $\ge 2/3$ via pointwise error $\varepsilon$ requires $\varepsilon < 2^{-n}$ (otherwise expected sum error $\varepsilon \cdot 2^n \ge 1$ swamps the unique witness), which by Razborov–Smolensky requires $\deg(\mathcal{P}) = \Omega(n)$ even for $\mathrm{AND}_n$, forcing monomial count $R = \binom{n}{\le \deg} = 2^{\Omega(n)}$.*

*Proof.* (1) Constructing the $2^k$-way OR circuit $C'$ requires $\ge 2^k$ operations, and evaluating $f_{\mathrm{SYM}}((A\cdot B)_{i,j})$ over all $N_1 N_2 = 2^{n-k}$ pairs requires $\ge 2^{n-k}$ operations. By AM–GM, $2^k + 2^{n-k} \ge 2\sqrt{2^k \cdot 2^{n-k}} = 2 \cdot 2^{n/2}$ for all $k$.
(2) On $\{0,1\}^n$, multilinear polynomials are in bijection with functions $\{0,1\}^n \to \mathbb{F}$. The unique multilinear polynomial equal to $1$ at $w^*$ and $0$ elsewhere is $P(x) = \prod_{i: w^*_i=1} x_i \prod_{i: w^*_i=0} (1 - x_i)$, whose leading monomial $\pm \prod_{i=1}^n x_i$ has degree $n$. For pointwise-error probabilistic polynomials over $\mathbb{F}_p$, if each point $x \neq w^*$ has error $\varepsilon$, linearity of expectation gives $\mathbb{E}[\#\{x : \mathcal{P}(x) \neq C(x)\}] = \varepsilon \cdot 2^n$; keeping the count of errors strictly below $1$ requires $\varepsilon < 2^{-n}$, and Razborov–Smolensky's standard degree lower bound for $\varepsilon$-error approximation of $\mathrm{AND}_n$ over $\mathbb{F}_p$ is $\Omega(\log(1/\varepsilon)) = \Omega(n)$. $\square$

---

### 1.2 Route B: Exact Treewidth of `Factoring` & `ECDLP` Circuits (`Theorem 2.1`)

**Theorem 2.1 (`[Proved]` — Exact $\Theta(n)$ Bit-Level Treewidth of All Multipliers & `ECDLP` Circuits).**
1. *(Universal Lower Bound for Every $n$-Bit Multiplier):* *Let $M_n$ be **any** Boolean circuit (arbitrary fan-in, arbitrary 1-bit gates, including schoolbook, Karatsuba, Toom–Cook, Schönhage–Strassen, and Harvey–van der Hoeven) computing the $2n$-bit product $z = x \cdot y$ of $n$-bit integers $x, y \in \{0,1\}^n$ ($n \ge 4$). Then its underlying undirected graph satisfies:*
   $$\mathrm{tw}(M_n) \ge \left\lceil \frac{\lfloor n/2 \rfloor}{64} \right\rceil - 1 = \Omega(n).$$
   *Moreover, attaching constant-bit equality checks $z_j = N_j$ to form a `Factoring` BTN alters $\mathrm{tw}$ by at most $+1$.*
2. *(Matching Upper Bounds & `ECDLP` Treewidth):* *Schoolbook multiplication achieves pathwidth $\mathrm{pw}(M_n^{\mathrm{school}}) \le 2n + O(1)$, so the exact bit-level treewidth of $n$-bit multiplication is $\Theta(n)$ (resolving the misconception that FFT has treewidth $O(n/\log n)$: a butterfly network on $N = n/\log n$ word-nodes has word-level treewidth $\Theta(n/\log n)$, which expands to $\Theta(n/\log n) \cdot \Theta(\log n) = \Theta(n)$ bits!). Every $b$-bit `ECDLP` verification circuit $C_{\mathrm{EC}}$ containing at least one $b$-bit $\mathbb{F}_p$-multiplier satisfies $\mathrm{tw}(C_{\mathrm{EC}}) \ge \lceil \lfloor b/2 \rfloor / 64 \rceil - 1 = \Omega(b)$, while projective double-and-add achieves $\mathrm{pw}(C_{\mathrm{EC}}) \le 5b + O(1)$ (hence $\mathrm{tw}(C_{\mathrm{EC}}) = \Theta(b)$).*
3. *(Exact Separation of Treewidth Contraction vs. `E1` Algebraic Contraction):* *Standard dynamic-programming tensor contraction (`T11.3`) takes $2^{\Theta(\mathrm{tw})} = 2^{\Theta(n)}$ (resp. $2^{\Theta(b)}$) on both `Factoring` and `ECDLP` circuits. An `E1`-style contraction taking $2^{O(s/\sqrt{\log s})}$ beats $2^{\Theta(\mathrm{tw})}$ asymptotically iff the circuit edge count satisfies $s = o(\mathrm{tw} \sqrt{\log \mathrm{tw}})$—which explains why `E1(2)` requires $s = O(n)$ Schönhage–Strassen (failing on $s = \Theta(n^2)$ schoolbook) and `E1(3)` requires $s = O(mb)$ factor-base sums (failing on $s = \Theta(b^2)$ double-and-add).*

*Proof.*
(1) Set $m = \lfloor n/2 \rfloor$, $X_{\mathrm{low}} = \{x_0, \dots, x_{m-1}\}$, and $Z_{\mathrm{mid}} = \{z_m, \dots, z_{2m-1}\}$. Since setting $y = 0$ forces $z_j = 0$ independently of $x$, no output vertex $z_j$ can coincide with an input vertex $x_i$, so $X_{\mathrm{low}} \cap Z_{\mathrm{mid}} = \emptyset$. Assign weight $1$ to each vertex in $W = X_{\mathrm{low}} \cup Z_{\mathrm{mid}}$ ($w(V) = 2m$) and $0$ elsewhere. By Robertson–Seymour's balanced treewidth separator lemma, there exists $S \subseteq V$ of size $|S| \le \mathrm{tw}(M_n) + 1$ partitioning $V \setminus S = A \sqcup B$ with no edges between $A$ and $B$ and $w(A), w(B) \le \frac{4}{3} m$.

If $|S| \ge m/6$, then $\mathrm{tw}(M_n) + 1 \ge m/6 > m/64$, done. Otherwise $|S| < m/6$, so $w(A) = 2m - w(S) - w(B) \ge \frac{1}{2}m$ and $w(B) \ge \frac{1}{2}m$. Let $a_X = |A \cap X_{\mathrm{low}}|$, $a_Z = |A \cap Z_{\mathrm{mid}}|$, $b_X = |B \cap X_{\mathrm{low}}|$, $b_Z = |B \cap Z_{\mathrm{mid}}|$. Since $a_X + a_Z \ge m/2$, either $a_X \ge m/4$ or $a_Z \ge m/4$:
- If $a_X \ge m/4$: either $b_Z \ge m/8$ (giving $a_X b_Z \ge m^2/32$), or $b_Z < m/8$, whence $b_X > \frac{3}{8}m$ and $a_Z = m - b_Z - |S \cap Z_{\mathrm{mid}}| > (1 - \frac{1}{8} - \frac{1}{6})m = \frac{17}{24}m$, giving $b_X a_Z > \frac{51}{192}m^2 > m^2/32$.
- Symmetrically, if $a_Z \ge m/4$, then $\max(b_X a_Z, a_X b_Z) \ge m^2/32$.

WLOG $a_X b_Z \ge m^2/32$ (swapping $A, B$ if needed). Every pair $(i, j) \in (A \cap X_{\mathrm{low}}) \times (B \cap Z_{\mathrm{mid}})$ has difference $j - i \in \{1, \dots, 2m-1\} \subseteq \{0, \dots, n-1\}$. By the Pigeonhole Principle, there exists a shift $s^* \in \{1, \dots, 2m-1\}$ such that $I^* := \{i \in A \cap X_{\mathrm{low}} : i + s^* \in B \cap Z_{\mathrm{mid}}\}$ satisfies
$$|I^*| \ge \frac{m^2/32}{2m - 1} > \frac{m}{64}.$$
Fix $y = 2^{s^*}$ (a valid $n$-bit integer) and $x_i = 0$ for all $i \notin I^*$, letting $(x_i)_{i \in I^*} \in \{0,1\}^{|I^*|}$ vary freely. Then all circuit inputs in $B$ are fixed constants, while $(z_{i+s^*})_{i \in I^*} = (x_i)_{i \in I^*}$ assumes all $2^{|I^*|}$ distinct values in $\{0,1\}^{|I^*|}$. Because no edges cross between $A$ and $B$, induction in topological order shows that all gate values in $B$ are uniquely determined by the fixed inputs in $B$ and the $|S|$-bit vector of gate values on $S$. Hence $2^{|S|} \ge 2^{|I^*|} \implies \mathrm{tw}(M_n) + 1 \ge |S| \ge \lceil m/64 \rceil$.

(2) For schoolbook multiplication, holding all $n$ bits of $x$ and the $n$-bit running partial sum in each bag while sweeping $y_0,\dots,y_{n-1}$ gives $\mathrm{pw}(M_n^{\mathrm{school}}) \le 2n + O(1)$. For `ECDLP`, treewidth is monotone under subgraphs (yielding $\mathrm{tw}(C_{\mathrm{EC}}) \ge \mathrm{tw}(M_b) = \Omega(b)$ for any circuit containing a $b$-bit multiplier), while projective double-and-add passes only a $3b$-bit point $(X_i : Y_i : Z_i)$ between steps and executes each $\mathbb{F}_p$-multiplication in pathwidth $\le 2b + O(1)$, giving $\mathrm{pw}(C_{\mathrm{EC}}) \le 5b + O(1)$. (3) Follows immediately from comparing $2^{\Theta(\mathrm{tw})}$ against $2^{O(s/\sqrt{\log s})}$. $\square$

---

### 1.3 Route C: Universal Polynomial-Method / Interpolation Crossover Floor (`Theorem 3.1`)

**Theorem 3.1 (`[Proved]` — Universal Subexponential Contraction Crossover Inequality).**
*Consider **any** contraction algorithm for an $s$-edge bipartite BTN that achieves runtime $T(s) = 2^{c C_{\mathrm{alg}} s / f(s)}$ (where $c \ge 1$ is the algebraic interpolation/matrix-multiplication exponent: $c = 1$ for linear FFT, $c = \omega/2 \approx 1.186$ for rectangular FMM, $c = \omega \approx 2.37155$ for square FMM, $c = \log_2 7 \approx 2.80735$ for Strassen; $C_{\mathrm{alg}} > 0$ is the encoding constant; and $f(s)$ is the compression factor).*
1. *(Generalized 1-Level Optimality):* *In any recursive contraction with shrinkage $\eta \in (0, 1)$, level-$j$ parameter $u_j$, compression $f(u_j) = u_j^\theta$ ($\theta > 0$), and cumulative packing constraint $s \ge \Phi(\sum_{j=0}^{d-1} u_j)$, the minimum cumulative parameter $a_{d-1} = \sum_{j=0}^{d-1} u_j$ required to beat $2^s$ is **strictly minimized at depth $d = 1$**:*
   $$a_{d-1} > \left(\frac{c C_{\mathrm{alg}}}{1 - \eta^d}\right)^{1/\theta} \left(\sum_{j=0}^{d-1} \eta^{\frac{j}{1+\theta}}\right)^{\frac{1+\theta}{\theta}} > \left(\frac{c C_{\mathrm{alg}}}{1 - \eta}\right)^{1/\theta} \qquad (\forall d \ge 2,\; \forall \theta > 0).$$
2. *(Universal Crossover Inequality):* *To beat a target exponential complexity $2^{\gamma(n) \cdot n}$ on a problem whose BTN has $s = c_{\mathrm{gad}} n$ edges (for `ECDLP` vs. Pollard-$\rho$: $n = b$, $\gamma = 1/2$, $c_{\mathrm{gad}} = c_{\mathrm{EC}}$; for `Factoring` vs. `GNFS`: $\gamma_{\mathrm{GNFS}}(n) = \frac{1.923 (\ln 2)^{-2/3} (\ln(n\ln 2))^{2/3}}{n^{2/3}}$, $c_{\mathrm{gad}} = c_{\mathrm{fac}}$), the compression factor MUST satisfy:*
   $$f(c_{\mathrm{gad}} n) > \frac{c C_{\mathrm{alg}} c_{\mathrm{gad}}}{\gamma(n)}.$$
3. *(Exact Quantitative Floors Across All Compression Families):*
   - *Logarithmic-family compression $f(s) = (\log_2 s)^\theta$ (covering `E1` $\theta = 1/2$, `Akshima` $\theta = 1/4$, and all $2^{O(s/\mathrm{polylog}(s))}$ algorithms):*
     $$n_{\min}^* > \frac{1}{c_{\mathrm{gad}}} \cdot 2^{\left(\frac{c C_{\mathrm{alg}} c_{\mathrm{gad}}}{\gamma}\right)^{1/\theta}}.$$
     *For `ECDLP` ($\gamma = 1/2$), even at idealized $\theta = 1$ ($2^{s/\log_2 s}$), $c C_{\mathrm{alg}} = 1$, and optimistic $c_{\mathrm{EC}} = 50$ (vs. actual $c_{\mathrm{EC}} > 500$): **$b_{\min}^* > \frac{1}{50} 2^{100} \approx 2^{94.4}$** (at $c_{\mathrm{EC}} = 500$: **$b_{\min}^* > 2^{991}$**).*
   - *Polynomial-in-$u$ packing $s \ge A u^\beta$ with $f(u) = u^\theta$ (giving root-subexponential compression $f(s) = (s/A)^\delta$, $\delta = \theta/\beta \in (0, 1)$):*
     $$b_{\min}^* = A \cdot (2 c C_{\mathrm{alg}})^{1/\delta} \cdot c_{\mathrm{EC}}^{\frac{1}{\delta} - 1} \qquad (\text{for } \mathsf{ECDLP}).$$
   - *Minimum compression exponents $(\theta_{\min}, \delta_{\min})$ required to cross at cryptographic bit-lengths (with $C_{\mathrm{alg}} = 1$, Schönhage–Strassen $c_{\mathrm{fac}} = 68.25$, `ECDLP` $c_{\mathrm{EC}} = 500$):*

| Target Problem & Bit-Length | Target $\log_2 T$ | BTN Edges $s$ | $c = 1$ (FFT): $\theta_{\min}$ / $\delta_{\min}$ | $c = \omega = 2.372$: $\theta_{\min}$ / $\delta_{\min}$ | $c = 2.807$ (Strassen): $\theta_{\min}$ / $\delta_{\min}$ |
| :--- | :---: | :---: | :---: | :---: | :---: |
| `ECDLP` $b = 256$ (`secp256k1`) | $128.0$ | $128{,}000$ | $\theta > 2.44$ / $\delta > 0.587$ | $\theta > 2.75$ / $\delta > 0.661$ | $\theta > 2.80$ / $\delta > 0.675$ |
| `ECDLP` $b = 4096$ | $2048.0$ | $2{,}048{,}000$ | $\theta > 2.27$ / $\delta > 0.475$ | $\theta > 2.55$ / $\delta > 0.535$ | $\theta > 2.61$ / $\delta > 0.546$ |
| `Factoring` $n = 2048$ vs. `GNFS` | $116.9$ | $139{,}776$ | $\theta > 2.50$ / $\delta > 0.598$ | $\theta > 2.80$ / $\delta > 0.671$ | $\theta > 2.86$ / $\delta > 0.685$ |
| `Factoring` $n = 4096$ vs. `GNFS` | $156.5$ | $279{,}552$ | $\theta > 2.59$ / $\delta > 0.597$ | $\theta > 2.88$ / $\delta > 0.666$ | $\theta > 2.94$ / $\delta > 0.679$ |
| `Factoring` $n = 2048$ (gate floor $c_{\mathrm{fac}} = 6$) | $116.9$ | $12{,}288$ | $\theta > 1.78$ / $\delta > 0.494$ | $\theta > 2.11$ / $\delta > 0.586$ | $\theta > 2.18$ / $\delta > 0.604$ |

*Proof.* (1) Beating $2^s$ at depth $d$ requires $\sum_{j=0}^{d-1} c C_{\mathrm{alg}} \eta^j / u_j^\theta < 1 - \eta^d$. Applying Hölder's inequality with conjugate exponents $(1+\theta, \frac{1+\theta}{\theta})$ yields
$$\left(\sum_{j=0}^{d-1} \frac{\eta^j}{u_j^\theta}\right)^{\frac{1}{1+\theta}} \left(\sum_{j=0}^{d-1} u_j\right)^{\frac{\theta}{1+\theta}} \ge \sum_{j=0}^{d-1} \eta^{\frac{j}{1+\theta}},$$
which rearranges to the first inequality. For $d \ge 2$ and $\theta > 0$, $\eta^{\frac{j}{1+\theta}} > \eta^j$ for $j \ge 1$, so $S_d := \sum_{j=0}^{d-1} \eta^{\frac{j}{1+\theta}} > \frac{1-\eta^d}{1-\eta} \ge 1$. Hence $S_d^{1+\theta} > S_d > \frac{1-\eta^d}{1-\eta}$, proving $S_d^{1+\theta}/(1-\eta^d) > 1/(1-\eta)$ and strict $d=1$ optimality.
(2) Setting $\log_2 T(c_{\mathrm{gad}} n) = c C_{\mathrm{alg}} c_{\mathrm{gad}} n / f(c_{\mathrm{gad}} n) < \gamma(n) n$ immediately yields $f(c_{\mathrm{gad}} n) > c C_{\mathrm{alg}} c_{\mathrm{gad}} / \gamma(n)$.
(3) Inverting $f(s) = (\log_2 s)^\theta$ gives $\log_2(c_{\mathrm{gad}} n) > (c C_{\mathrm{alg}} c_{\mathrm{gad}} / \gamma)^{1/\theta}$; inverting $f(s) = (s/A)^\delta$ gives $c_{\mathrm{gad}} n > A (c C_{\mathrm{alg}} c_{\mathrm{gad}} / \gamma)^{1/\delta}$, which at $\gamma = 1/2$ simplifies to $b_{\min}^* = A (2 c C_{\mathrm{alg}})^{1/\delta} c_{\mathrm{EC}}^{1/\delta - 1}$. Direct substitution of $\gamma_{\mathrm{GNFS}}(2048) = 116.88/2048 \approx 0.05707$ and $\gamma_{\mathrm{GNFS}}(4096) = 156.50/4096 \approx 0.03821$ yields all table entries. $\square$

---

## 2. Exact Axiom Usage & Needed Assumptions

- **From `AXIOMS.md` (used strictly as black boxes):**
  - `T11.3` (Markov–Shi 2008: $2^{O(\mathrm{tw})}$ tensor network contraction).
  - `E1(1)`–`E1(3)` (OpenAI Oct 2026 Cauchy–Hermite BTN contraction, Rudich–Rousseau deterministic factoring, `Akshima et al.` / `Liu–Zhang–Ren` `ECDLP`).
  - `T34.4` (Branch `51` Theorem 2.2: exact $68.25 d$ Schönhage–Strassen BTN edge count at $d = 256$ and Cauchy–Hermite $M \ge 2^{163.4}$ floor) and `T35.5` (`MODP-2048` concrete `GNFS` benchmark $2^{105.3}$).
- **Unproved Conjectures Required:** **None.** Every theorem (`Theorems 1.1–1.3, 2.1, 3.1`) is **100% unconditional**.

---

## 3. Exact Bottleneck / Surviving Frontier

- **The True Wall Is Gadget Overhead vs. Compression Scale, Not Just Cauchy–Hermite:** Branch 51 isolated the $g_0^{2u_0}$ label-pair explosion inside Cauchy–Hermite contraction. Branch 62 proves a much deeper universal barrier: **even if $g_0^{2u_0}$ is completely eliminated**, any general BTN contraction algorithm incurs a linear gadget blowup $s = c_{\mathrm{EC}} b$ ($c_{\mathrm{EC}} \ge 500$ for `ECDLP`; $c_{\mathrm{fac}} \ge 68.25$ for `Factoring`). Overcoming a $2 c_{\mathrm{EC}} \ge 1000\times$ (or $c_{\mathrm{fac}}/\gamma_{\mathrm{GNFS}} \ge 1196\times$) overhead at $b \le 4096$ is **impossible** for *any* $2^{O(s/\log s)}$ algorithm and requires **root-subexponential general BTN contraction $T(s) = 2^{O(s^{0.41})}$** (which would shatter `ETH` by a polynomial power in the exponent on general `#SAT`/`3-SAT`!).
- **Surviving Frontier:** Any classical algorithm breaking `ECDLP` at $b \le 4096$ or `Factoring` at $n \le 4096$ **cannot** operate by compiling the problem into a general $c_{\mathrm{gad}} n$-edge Boolean tensor network and applying a black-box $2^{s/\mathrm{polylog}(s)}$ contraction; it must exploit **native algebraic/group structure directly on the $b$-bit representation** (where $c_{\mathrm{gad}} = 1$, bypassing Boolean multiplication circuits entirely—just as `GNFS` operates natively in $\mathcal{O}_K$ rather than on a multiplier BTN).

---

## 4. Red-Team Self-Check

- **Fixed-$N$ vs. Uniform Multiplier Circuit Subtlety:** Caught and resolved in Theorem 2.1! As a fixed-instance Boolean function $C_N(x, y) = \mathbf{1}[x \cdot y = N]$, communication complexity is $O(1)$ (rank $\le 2$). Our proof applies to **every uniform $n$-bit multiplier circuit $M_n(x, y)$** (before wiring outputs to $N$), and notes that attaching degree-1 constant checks $z_j = N_j$ preserves $\mathrm{tw}(M_n) \pm 1$. Likewise, for `ECDLP`, our $\Omega(b)$ treewidth bound is stated strictly for circuits containing a $b$-bit $\mathbb{F}_p$-multiplier (avoiding any unproved claim about arbitrary non-uniform circuits for $k \mapsto x([k]G)$).
- **Word-Level vs. Bit-Level FFT Treewidth:** Explicitly audited and reconciled: an $N$-point FFT butterfly has word-level treewidth $\Theta(N) = \Theta(n/\log n)$, which expands to $\Theta(n)$ bits, consistent with Theorem 2.1's universal $\mathrm{tw}(M_n) = \Omega(n)$.
- **Williams' Polynomial Method — Linear vs. `SYM` Check:** Audited both `SYM`-of-`AND` (which hits the unconditional $2^k + 2^{n-k} \ge 2 \cdot 2^{n/2}$ floor) and direct linear evaluation (which avoids materializing $A \cdot B$ but hits the exact-degree $n$ / Razborov–Smolensky $\varepsilon < 2^{-n}$ barrier on unique-witness functions).
- **Relativization & Promise Legality:** All proofs are unconditional combinatorial/algebraic lower bounds on explicit classical circuit/tensor algorithms; no promise-gap queries or relativizing traps arise.

---

## 5. External Theorems Cited

- **Robertson & Seymour (1986, Graph Minors II, Lemma 2.6):** Balanced vertex separator of size $\le \mathrm{tw}(G) + 1$ for any vertex weight function.
- **Razborov (1987) / Smolensky (1987):** $\Omega(\log(1/\varepsilon))$ degree lower bound for $\varepsilon$-error probabilistic polynomials over $\mathbb{F}_p$ approximating $\mathrm{AND}_n$.
- **Williams (STOC 2014):** Polynomial method for `ACC^0`/circuit evaluation via fast rectangular matrix multiplication ($O(N^{2+\varepsilon})$ for inner dimension $R \le N^{\alpha_{\mathrm{MM}}}$).
- **Pollard (1974) / Strassen (1977):** Deterministic $\tilde{O}(N^{1/4})$ integer factoring via fast multipoint polynomial evaluation.
- **Williams, Xu, Xu, & Zhou (SODA 2024):** Current matrix multiplication exponent $\omega \approx 2.371552$ (and Strassen 1969, $\omega = \log_2 7 \approx 2.80735$).

---

## 6. Recommended Next Dispatches

1. **Native-Group (Zero-Gadget) Algebraic Compression for `ECDLP`:** Since Theorem 3.1 proves that Boolean gadget blowup $c_{\mathrm{EC}} \ge 500$ kills all $2^{s/\mathrm{polylog}(s)}$ BTN contractions at $b \le 4096$, test whether an `E1`-style 2-adic/Hermite contraction can be formulated **directly over $\mathbb{F}_p$-arithmetic registers** (working on $2m$ group elements with $c_{\mathrm{EC}}^{\mathrm{eff}} = O(1)$ instead of $O(b)$ Boolean wires), or prove that $\mathbb{F}_p$-modular reduction re-injects $\Omega(b)$ carry/rank complexity.
2. **Audit of Anthropic's Oct 2026 $2^{o(n)}$ 3-SAT Algorithm (`[3]`) & Kaarelson's `ECDLP` (`[8]`):** Plug the exact compression function $f(s)$ and constant $C_{\mathrm{alg}}$ of Anthropic's 3-SAT / Kaarelson's `ECDLP` into Theorem 3.1 to determine whether either achieves $\theta > 2.44$ / $\delta > 0.587$ or falls inside our universal galactic seal.
3. **Bit-Level Treewidth of Non-Multiplier `ECDLP` Circuits:** Investigate whether exponential-sum equidistribution (Hasse–Weil / Weil bounds on $E(\mathbb{F}_p)$) can unconditionally rule out $o(b)$-treewidth Boolean circuits computing $k \mapsto x([k]G)$ *even without* assuming an embedded $\mathbb{F}_p$-multiplier subcircuit.
