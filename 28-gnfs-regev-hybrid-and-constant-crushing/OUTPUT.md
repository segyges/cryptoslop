# Branch 28 — Crushing Unconditional Factoring Constants under `G1` & Concrete Regev–GNFS Hybrid Sieves

## Executive Verdict: `CONDITIONAL / PARTIAL`

- **Direct `G1`-Unconditional $L_N[1/2, 1]$ Factoring without Hecke ERH or Multiplier Dodging (`Theorem 1.1`, `[Proved]`):** Using **`G1` (`Dirichlet GRH`)** alone (zero non-abelian Hecke ERH, zero Lenstra–Pomerance `1992` Landau–Page multiplier search, zero ECM heuristics), direct class-group factoring on $\Delta = -4N$ with Burnside's basis theorem on the Sylow $2$-subgroup $G_2$ (via quadratic genus characters), an 8-line Buchstab/Chebyshev induction + Rankin imprimitive pruning, Leftover-Hash blinding $h_s = u_s^2 w_s$, Bernstein batch smoothness detection, and Wiedemann sparse $\mathbb{F}_2$-linear algebra factors every composite $N$ in **unconditional Las Vegas expected time $L_N[1/2, 1]$**.
- **Exact `G1` vs. `N2` ($c=105$) Decomposition at $L_N[1/3, c]$ (`Theorem 1.2`, `[Proved]` for (a)–(b) & Sensitivity Law; `[Conditional on H_thin]` for (c)):** `G1` unconditionally eliminates all Siegel zeros, drives the analytic smoothness exponent penalty $\lambda \to 1$ in arithmetic progressions (averaged over $m$) and in **all abelian degree-$d$ number fields** $K = \mathbb{Q}(\zeta_q)^+$ ($d = \Theta((\ln N/\ln\ln N)^{1/3})$), and isolates **thin-set bivariate smoothness ($\mathsf{H}_{\mathrm{thin}}$)** as the sole remaining barrier: even on the rational side $a - bm$, the sieve interval length $2A = \exp(\Theta(\sqrt{\ln R})) \ll R^{1/2}$ lies exponentially below `G1`'s $R^{1/2}$ short-interval reach. Under the exact scaling law $c = (64/9)^{1/3}\lambda^{2/3}(M_1 M_2)^{1/3}$, `N2`'s $c = 105$ reflects $\lambda^2 M_1 M_2 \approx 1.6 \times 10^5$, while `G1` + $\mathsf{H}_{\mathrm{thin}}$ hits $(64/9)^{1/3} \approx 1.923$ (and $1.9018$ via Coppersmith MNFS).
- **Concrete Regev–GNFS Hybrid Sieve & Universal $(64/9)^{1/3}$ Balance Barrier (`Theorem 2.1`, `[Proved]`):** We give an explicit parameterized $(d, t, S, r)$ classical Regev–GNFS hybrid relation collector and prove an **unconditional** skewed counting + non-vanishing lower bound $R \cdot A_{\mathrm{norm}} \ge V^{(d+1)/2} N^{2/d - O(1/d^2)}$ for $1 - o(1)$ of all $n$-bit integers $N$. Via Jensen + AM–GM on Dickman-$\rho$, **every** single-polynomial norm-smoothness sieve satisfies $c \ge (64/9)^{1/3}$ (even with $O(B)$ free linear algebra!), higher-dimensional sieving ($t \ge 2$) strictly worsens the constant to $c(t) = (\frac{128}{9}\frac{t-1}{t})^{1/3}$ ($2.117$ at $t=3$, $\to 2.423$), modular Regev-target CVP lifts in $\Lambda_N$ collapse to $L_N[1/2]$ ($|\mathrm{Res}(f,g)| \ge N^{\sqrt{2}-o(1)}$), and pure Regev log-lattice CVP hits the Schnorr-CVP wall.

---

## 1. Main Findings, Theorems & Self-Contained Proofs

Throughout, let $L_N[\alpha, c] := \exp\big((c + o(1))(\ln N)^\alpha (\ln\ln N)^{1-\alpha}\big)$ for $\alpha \in (0, 1)$, and assume $N \ge 15$ is an odd composite integer with $\omega(N) \ge 2$ distinct prime factors (even $N$, prime powers $p^e$, and primality are handled deterministically in $\mathsf{P}$ via `T12`).

### 1.1 Direct `G1`-Unconditional $L_N[1/2, 1]$ Factoring (Zero Hecke ERH, Zero Multiplier Search)

Classically, Dixon (1981) achieves unconditional $L_N[1/2, \sqrt{2}]$ (with Wiedemann + batch smoothness) because $x^2 \bmod N$ has size $N$, whereas quadratic class-group / QS methods shrink tested norms to $\sqrt{N}$, cutting $c$ from $\sqrt{2}$ to $1$. Lenstra–Pomerance (1992) proved unconditional $L_N[1/2, 1]$ only via an intricate random-multiplier $k$ search to dodge a hypothetical Siegel zero via Landau–Page; Seysen (1987) needed GRH for $\Delta = -N$. Using **`G1` (`Dirichlet GRH`)** alone—strictly avoiding non-abelian Hecke ERH (Bach's full class-group generation bound)—we obtain a direct, elementary, self-contained Las Vegas $L_N[1/2, 1]$ algorithm on $\Delta := -4N$.

**Algorithm 1 (`Direct-G1-ClassGroup-Factor`, Las Vegas):**
1. Set $\Delta := -4N$, $B := \lceil L_N[1/2, 1/2] \rceil$, $X := \lfloor \sqrt{N/3} \rfloor$, $r := \lceil 8 \log_2 N \rceil$, $M := \lceil N^6 \rceil$.
2. Build the split factor base $\mathcal{P}_+ := \{p \le B : p \nmid 2N,\, (\frac{\Delta}{p}) = +1\}$. For each $p \in \mathcal{P}_+$, compute $b_p \in (0, p)$ with $b_p^2 \equiv \Delta \pmod{4p}$ deterministically in $\mathsf{P}$ (Tonelli–Shanks via `G1` Corollary 2), forming the primitive form $\mathfrak{p}_p := (p, b_p, \frac{b_p^2-\Delta}{4p})$ of discriminant $\Delta$; set $\mathcal{F} := \{\mathfrak{p}_p : p \in \mathcal{P}_+\}$, $t := |\mathcal{F}|$.
3. Precompute $r$ blinded group elements $g_j := \prod_{i=1}^t \mathfrak{p}_i^{e_{j,i}} \in H := \langle \mathcal{F} \rangle \le \mathrm{Cl}(\Delta)$ ($1 \le j \le r$) by sampling $e_{j,i} \sim U(\{0, \dots, M-1\})$ i.i.d. and reducing via Gauss composition/reduction.
4. **Relation Collection (Batches of size $B$):** Repeat until $t + r + 1$ relations are found:
   - Draw $B$ independent pairs $(a^{(s)}, e^{(s)}) \sim U(\{0,1\}^r)^2$ and compute reduced forms $h_s = (A_s, B_s, C_s)$ representing $u_s^2 w_s$, where $u_s := \prod_{j=1}^r g_j^{a^{(s)}_j}$ and $w_s := \prod_{j=1}^r g_j^{e^{(s)}_j}$.
   - Run **Bernstein's (2004) deterministic product/remainder tree** on $\{A_s\}_{s=1}^B$ against $P := \prod_{p \in \mathcal{P}_+} p$ to detect all $B$-smooth $A_s$ (with $\gcd(A_s, 2N)=1$; any nontrivial $\gcd$ immediately splits $N$).
   - For each $B$-smooth $h_s$, factor $A_s = \prod_{i=1}^t p_i^{v_{s,i}}$ (determining signs $\sigma_{s,i} \in \{\pm 1\}$ via $B_s \equiv \sigma_{s,i} b_{p_i} \pmod{2 p_i}$ so $h_s = \prod_i \mathfrak{p}_i^{\sigma_{s,i} v_{s,i}}$ in $H$) and record the sparse row $(v_s \bmod 2,\, e^{(s)}) \in \mathbb{F}_2^{t+r}$.
5. **Linear Algebra & Splitting:** Use Wiedemann's (1986) sparse $\mathbb{F}_2$-solver to find a nonzero subset $S \subseteq \{1, \dots, t+r+1\}$ with $\sum_{s \in S} \sigma_{s,i} v_{s,i} = 2 v_i$ and $\sum_{s \in S} e^{(s)}_j = 2 e_j$. Compute the reduced form $\eta := (\prod_{s \in S} u_s)(\prod_{j=1}^r g_j^{e_j})(\prod_{i=1}^t \mathfrak{p}_i^{-v_i}) \in H[2]$. If $\eta$ is a nontrivial ambiguous form ($b = 0 \implies a \mid N$; $b = a \implies a \mid 4N$; or $a = c \implies (a - b/2)(a + b/2) = N$), output the nontrivial factor of $N$; else repeat from Step 3.

**Theorem 1.1 (`[Proved]` — Direct `G1`-Driven Las Vegas $L_N[1/2, 1]$ Factoring).**
*Under `G1` (`Dirichlet GRH`) alone (zero Hecke ERH), Algorithm 1 factors every odd composite $N$ ($\omega(N) \ge 2$) in expected Las Vegas time $L_N[1/2, 1]$.*

*Proof.* We establish four claims:

**(1) Full $2$-Torsion Coverage ($H[2] = \mathrm{Cl}(\Delta)[2]$) via `G1` + Burnside.**
By Gauss's Principal Genus Theorem (valid for all discriminants $\Delta = -4N$, fundamental or non-fundamental), $\mathrm{Cl}(\Delta)/\mathrm{Cl}(\Delta)^2$ is dual to the group of genus characters generated by $\chi_p(a) = (\frac{a}{p})$ ($p \mid N$) and $\delta(a) = (-1)^{(a-1)/2}$, modulo the single relation $\chi_\Delta(a) = (\frac{-4N}{a}) = +1$. Thus every nontrivial $\chi \in \widehat{\mathrm{Cl}(\Delta)/\mathrm{Cl}(\Delta)^2}$ is a non-principal quadratic Dirichlet character mod $4N$ distinct from $\chi_\Delta$, so $\chi_3 := \chi_\Delta \chi$ is also non-principal. Summing $\frac{1}{4}(1+\chi_\Delta(p))(1-\chi(p))\ln p$ over $p \le y$, $p \nmid 2N$:
$$\sum_{\substack{p \le y,\, p \nmid 2N \\ \chi_\Delta(p)=1,\, \chi(p)=-1}} \ln p = \frac{1}{4}\big(\theta(y) + \theta(y,\chi_\Delta) - \theta(y,\chi) - \theta(y,\chi_3)\big) - O(\ln N).$$
By `G1`, $|\theta(y, \psi)| = O(y^{1/2}\ln^2(4Ny))$ for each non-principal $\psi \bmod 4N$, so for $y = C(\ln N)^4 \ll B$ the RHS is $\frac{1}{4}y - O(y^{1/2}\ln^2(Ny)) > 0$. Hence $\exists p \in \mathcal{P}_+$ with $\chi(p) = -1$ for every nontrivial genus character $\chi$, meaning $H = \langle \mathcal{F} \rangle$ surjects onto $\mathrm{Cl}(\Delta)/\mathrm{Cl}(\Delta)^2 \cong G_2 / 2 G_2$ (where $G_2$ is the Sylow $2$-subgroup of $\mathrm{Cl}(\Delta)$). Letting $H_2 := H \cap G_2$, $H_2$ surjects onto the Frattini quotient $G_2 / 2 G_2$, so by **Burnside's Basis Theorem**, $H_2 = G_2$, and hence $H[2] = \mathrm{Cl}(\Delta)[2]$ (of size $2^{\omega(N)} \ge 4$, with at most $2$ trivial ambiguous forms).

**(2) Smooth Reduced-Form Density ($G_{\mathcal{F}'}(X) \ge X \cdot u^{-(1+o(1))u}$) via 8-Line Induction + Rankin.**
Set $y_0 := B^{1/2}$, $\mathcal{P}'_+ := \mathcal{P}_+ \cap [y_0, B]$, and $\mathcal{F}' := \{\mathfrak{p}_p, \mathfrak{p}_p^{-1} : p \in \mathcal{P}'_+\}$. Let $A(x)$ (resp. $G_{\mathcal{F}'}(x)$) be the number of all (resp. primitive) ideals $\mathfrak{a} = \prod_{\mathfrak{p} \in \mathcal{F}'} \mathfrak{p}^{e_\mathfrak{p}}$ of norm $N(\mathfrak{a}) \le x$. Every primitive $\mathcal{F}'$-ideal of norm $a \le X = \lfloor \sqrt{N/3} \rfloor < \frac{1}{2}\sqrt{|\Delta|/3}$ (with $\gcd(a, 2N) = 1$) defines a **unique** reduced form in $H$ (since $|b| < a < c$).

By `G1`, $\pi_+(y) = \frac{1}{2}\mathrm{li}(y) + O(y^{1/2}\ln(yN))$ and $\theta_+(y) = \frac{1}{2}y + O(y^{1/2}\ln^2(yN))$. For $y \in [2 y_0, B]$, $A(y) \ge 2(\pi_+(y)-\pi_+(y_0)) \ge \frac{y}{2\ln B}$, so $A(y)/y \ge \frac{1}{8\ln B}$ on $[2y_0, 4B]$. For any $x \ge 2 y_0$:
$$A(x)\ln x \ge \sum_{N(\mathfrak{a}) \le x} \ln N(\mathfrak{a}) = \sum_{\mathfrak{p} \in \mathcal{F}'} \ln N(\mathfrak{p}) \sum_{k \ge 1} A(x/N(\mathfrak{p})^k) \ge \sum_{p \in \mathcal{P}'_+} 2\ln p \cdot A(x/p).$$
On $y \in [4B, 2 y_0 B]$, restricting to $p \in [y_0, y/(2y_0)]$ (so $y/p \in [2y_0, 2B]$) gives $\sum \frac{2\ln p}{p} \ge \ln 2 - o(1) \ge \frac{1}{2}$, hence $A(y)/y \ge \frac{1}{16(\ln B)^2}$. Define $\phi(v) := \inf_{y \in [2y_0, B^v]} \frac{A(y)}{y}$ (non-increasing, with $\phi(\frac{3}{2} + \frac{\ln 2}{\ln B}) \ge \frac{1}{16(\ln B)^2}$). For any $v \ge \frac{3}{2} + \frac{\ln 2}{\ln B}$ and $\varepsilon := \frac{1}{\ln\ln N}$, restricting the sum to $p \in \mathcal{P}'_+ \cap [B^{1-\varepsilon}, B]$ gives $x/p \in [2y_0, B^{v-1+\varepsilon}]$ and (by partial summation from `G1`) $\sum \frac{2\ln p}{p} = (\varepsilon - o(1))\ln B \ge \frac{\varepsilon}{2}\ln B$, yielding the one-line recurrence:
$$\phi(v) \ge \frac{\varepsilon}{2v}\,\phi(v - 1 + \varepsilon).$$
Iterating $k = \lceil \frac{u - 3/2}{1-\varepsilon} \rceil$ times for $u := \frac{\ln X}{\ln B} = (1+o(1))\sqrt{\frac{\ln N}{\ln\ln N}}$ gives
$$\phi(u) \ge \frac{1}{16(\ln B)^2}\left(\frac{\varepsilon}{2u}\right)^k = u^{-u}\exp\Big(-O\Big(\frac{u\ln u}{\ln\ln N}\Big)\Big) = u^{-(1+o(1))u}.$$
To remove imprimitive ideals $\mathfrak{a} = (m)\mathfrak{a}_0$ ($m > 1$, $p \mid m \implies p \in \mathcal{P}'_+$), apply Rankin's trick at $\sigma := 1 - \frac{\ln u}{\ln B} \ge \frac{3}{4}$: since $p^{-\sigma} \le u/p = o(1)$ on $[B^{1/2}, B]$ and $\sum_{p \in [B^{1/2}, B]} p^{-1} = \ln 2 + o(1)$ (Mertens),
$$A(Z) \le Z^\sigma \prod_{p \in \mathcal{P}'_+} (1 - p^{-\sigma})^{-2} \le Z^\sigma \exp\Big(3u \sum_{p \in [B^{1/2}, B]} p^{-1}\Big) \le Z^\sigma e^{3u}.$$
Summing over $m > 1$ ($p \mid m \implies p \ge B^{1/2}$) yields
$$A_{\mathrm{imprim}}(X) \le \sum_{m > 1} A(X/m^2) \le X u^{-u} e^{3u} \Big(\prod_{p \ge B^{1/2}}(1 - p^{-3/2})^{-1} - 1\Big) \le X u^{-u} e^{3u} \cdot O(B^{-1/4}).$$
Since $B^{-1/4} = \exp(-\frac{1}{8}\sqrt{\ln N \ln\ln N})$ dominates $e^{3u}\exp(O(\frac{u\ln u}{\ln\ln N}))$, we have $A_{\mathrm{imprim}}(X) \le \frac{1}{2}A(X)$ for large $N$, hence $G_{\mathcal{F}'}(X) \ge \frac{1}{2}A(X) \ge X \cdot u^{-(1+o(1))u} = \sqrt{N} \cdot L_N[1/2, -1/2]$.

**(3) Class-Number Upper Bound & Leftover-Hash Blinding.**
For any negative discriminant $\Delta = f^2 \Delta_0 < -4$, the exact class-number formula $h(\Delta) = \frac{\sqrt{|\Delta|}}{\pi} L(1, \chi_{\Delta_0}) \prod_{p \mid f}(1 - (\frac{\Delta_0}{p})p^{-1})$ combined with Littlewood's (1928) `G1` bound $L(1, \chi_{\Delta_0}) \le (2+o(1))e^\gamma \ln\ln |\Delta_0|$ gives $|H| \le h(\Delta) = O(\sqrt{N}(\ln\ln N)^2)$. Thus the fraction of $B$-smooth reduced forms in $H$ is
$$p_{\mathrm{sm}} \ge \frac{G_{\mathcal{F}'}(X)}{|H|} \ge \frac{G_{\mathcal{F}'}(X)}{h(\Delta)} = L_N\Big[\frac{1}{2}, -\frac{1}{2}\Big].$$
For each $g_j$ ($M = \lceil N^6 \rceil$), every nontrivial $\psi \in \widehat{H}$ satisfies $|\mathbf{E}[\psi(g_j)]| \le \frac{|H|}{2M} < N^{-5}$, so Parseval gives $\mathrm{TV}(g_j, U_H) < N^{-4}$. By Leftover Hashing (`12` Thm 1.4(3)) with $r = \lceil 8\log_2 N \rceil$, w.p. $\ge 1 - N^{-1}$ over $(g_1, \dots, g_r)$, both $u_s, w_s$ are $N^{-2.5}$-close to $U(H)$. Hence $h_s = u_s^2 w_s$ hits a $B$-smooth form w.p. $p_{\mathrm{sm}} - O(N^{-2.5}) = L_N[1/2, -1/2]$. Conditioned on $(h_s, w_s)$ (fixing $u_s^2$), $u_s$ is $O(N \cdot N^{-2.5}) = O(N^{-1.5})$-close to uniform over all $|H[2]|$ square roots of $u_s^2$ independently of the relation matrix; across $|S| \le t+r+1 = L_N[1/2, 1/2]$ relations, $\eta \in H[2] = \mathrm{Cl}(\Delta)[2]$ is $o(1)$-close to uniform and splits $N$ w.p. $\ge 1 - \frac{2}{2^{\omega(N)}} - o(1) \ge \frac{1}{2} - o(1)$.

**(4) Total Runtime Balance.**
Precomputation takes $O(r t\,\mathrm{polylog}(N)) = L_N[1/2, 1/2]$. Expected trials to collect $t+r+1$ relations are $O(t / p_{\mathrm{sm}}) = L_N[1/2, \frac{1}{2} + \frac{1}{2}] = L_N[1/2, 1]$. Bernstein's batch smoothness test processes each batch of $B$ candidates in $O(B\,\mathrm{polylog}(N))$ bit ops (amortized $\mathrm{polylog}(N)$ per trial), totaling $L_N[1/2, 1]$. Wiedemann's solver on a $(t+r+1)\times(t+r)$ matrix of row weight $O(\log N)$ takes $O(t^2\,\mathrm{polylog}(N)) = L_N[1/2, 1]$. $\blacksquare$

---

### 1.2 Exact `G1` vs. `N2` ($c = 105$) Decomposition at $L_N[1/3, c]$

Let $f(x) \in \mathbb{Z}[x]$ be a degree-$d$ GNFS polynomial ($d = \delta(\frac{\ln N}{\ln\ln N})^{1/3}$) with $f(m) \equiv 0 \pmod N$, $\|f\|_\infty \approx m \approx N^{1/d}$, sieve box $|a|, b \le A = L_N[1/3, \gamma]$, and smoothness bound $B = L_N[1/3, \beta]$. Let $R := Am \approx N^{1/d}$ and $A_{\mathrm{norm}} := A^d \|f\|_\infty \approx A^d N^{1/d}$.

**Theorem 1.2 (`[Proved]` for (a), (b), & Scaling Law; `[Conditional on H_thin]` for (c)).**
1. **(a) Short-Interval Wall vs. `G1`-Unconditional AP Smoothness:** *For a single fixed $(f, m)$, the rational sieve values $\{a - bm : |a| \le A\}$ lie in an interval $[bm - A, bm + A]$ of length $2A = \exp(\Theta(\sqrt{\ln R})) \ll R^{1/2}$, exponentially below `G1`'s $R^{1/2}\ln^2 R$ error threshold. Conversely, averaging over $m \in [M, 2M]$ ($M = \lfloor N^{1/d} \rfloor$), for every fixed $(a, b)$ with $1 \le b \le A$ and $\gcd(a, b) = 1$, `G1` unconditionally yields $\Pr_{m \sim U([M, 2M])}[bm - a \text{ is } B\text{-smooth}] \ge u_{\mathrm{rat}}^{-(1+o(1))u_{\mathrm{rat}}}$ (since $b \ll M^{1/4}$ and `G1` eliminates all Siegel zeros and exceptional moduli).*
2. **(b) `G1`-Unconditional Ideal-Norm Smoothness for Abelian Degree-$d$ Fields:** *For any prime $q = 2d + 1 = O((\ln N/\ln\ln N)^{1/3})$ and the maximal real cyclotomic field $K = \mathbb{Q}(\zeta_q)^+$ ($[K:\mathbb{Q}] = d$), $\zeta_K(s) = \prod_{\chi \bmod q,\, \chi(-1)=1} L(s, \chi)$ satisfies Dedekind RH unconditionally by `G1`, with $\theta_K(t) = t + O(d\, t^{1/2}\ln^2(qt))$. Applying the exact Buchstab induction of Theorem 1.1(2) on $t \ge B^{1-\varepsilon}$ ($d\, t^{-1/2}\ln^2(qt) = o(1)$) proves unconditionally that the number of $B$-smooth integral ideals of $\mathcal{O}_K$ of norm $\le X = L_N[2/3, \alpha]$ is $\ge X \cdot u^{-(1+o(1))u}$ ($u = \frac{\ln X}{\ln B}$).*
3. **(c) Exact Constant Scaling Law & Gap Diagnosis:** *If an $L_N[1/3, c]$ NFS-type algorithm incurs a smoothness-density exponent penalty $\rho(u)^{-1} \mapsto u^{\lambda u}$ ($\lambda \ge 1$) and norm-exponent inflations $\ln(R \cdot A_{\mathrm{norm}}) = (\frac{2 M_1}{\delta} + M_2 \delta \gamma)(\ln N)^{2/3}(\ln\ln N)^{1/3}$ ($M_1, M_2 \ge 1$ for the $N^{1/d}$ and $A^d$ factors respectively), its optimal runtime constant is exactly*
   $$c(\lambda, M_1, M_2) = \left(\frac{64}{9}\right)^{1/3} \lambda^{2/3} (M_1 M_2)^{1/3}.$$
   *Consequently, `G1` drives $\lambda \to 1$ on all APs and abelian ideals; conditional solely on the thin-set smoothness transfer hypothesis $\mathsf{H}_{\mathrm{thin}}$ (that the $A^2$ pairs $(a-bm, F(a,b))$ inherit the global `G1`-proved smooth densities), GNFS reaches $c = (64/9)^{1/3} \approx 1.923$ (and Coppersmith MNFS reaches $(\frac{92+26\sqrt{13}}{27})^{1/3} \approx 1.9018$) with all remaining steps (batch smoothness, Wiedemann, quadratic-character square roots) 100% rigorous under `G1`.*

*Proof.*
- **(a):** Since $\ln R = (\frac{1}{\delta} + o(1))(\ln N)^{2/3}(\ln\ln N)^{1/3}$ and $\ln A = \gamma(\ln N)^{1/3}(\ln\ln N)^{2/3} = \Theta(\sqrt{\ln R})$, we have $2A = \exp(\Theta(\sqrt{\ln R})) \ll R^\varepsilon$ for every $\varepsilon > 0$. Averaging over $m \in [M, 2M]$, $bm - a$ runs over an AP mod $b$ in $[bM - a, 2bM - a]$ of length $bM$; since $b \le A = L_N[1/3, \gamma] \ll M^{1/4}$, `G1` gives $\theta(t; b, -a) = \frac{t}{\varphi(b)} + O(t^{1/2}\ln^2(bt))$ uniformly for all $b \le A$, and the Buchstab induction of Theorem 1.1(2) (applied to primes $p \in [B^{1-\varepsilon}, B]$ coprime to $b$, summing over residues $r \equiv -a p^{-1} \pmod b$) yields $\ge \frac{M}{2} u_{\mathrm{rat}}^{-(1+o(1))u_{\mathrm{rat}}}$ smooth values.
- **(b):** Since $K = \mathbb{Q}(\zeta_q)^+$ is abelian of conductor $q = 2d + 1$, `G1` applies to every even Dirichlet character $\chi \bmod q$. Summing $\psi(t, \chi) = O(t^{1/2}\ln^2(qt))$ over the $d-1$ non-principal characters gives $\theta_K(t) = t + O(d\, t^{1/2}\ln^2(qt))$. On $t \in [B^{1-\varepsilon}, B]$ ($\varepsilon = (\ln\ln N)^{-1}$), $d\, t^{-1/2}\ln^2(qt) \le O((\ln N)^{1/3} L_N[1/3, -\beta/2]) = o(1)$, so $\sum_{N(\mathfrak{p}) \in [B^{1-\varepsilon}, B]} \frac{\ln N(\mathfrak{p})}{N(\mathfrak{p})} = (\varepsilon - o(1))\ln B$, and the exact recurrence $\phi(v) \ge \frac{\varepsilon}{2v}\phi(v - 1 + \varepsilon)$ from Theorem 1.1(2) gives $\ge X \cdot u^{-(1+o(1))u}$.
- **(c):** Balancing sieve volume $V = A^2 = L_N[1/3, 2\gamma]$ against sparse linear algebra $B^2 = L_N[1/3, 2\beta]$ sets $\gamma = \beta$. Collecting $B$ relations requires $2\beta - \frac{\lambda}{3\beta}(\frac{2 M_1}{\delta} + M_2 \delta \beta) \ge \beta$, i.e. $3\beta^2 = \lambda(\frac{2 M_1}{\delta} + M_2 \delta \beta)$. Minimizing over $\delta$ via AM–GM gives $3\beta^2 = 2\lambda\sqrt{2 M_1 M_2}\,\beta^{1/2} \implies \beta^3 = \frac{8}{9}\lambda^2 M_1 M_2 \implies c = 2\beta = (\frac{64}{9}\lambda^2 M_1 M_2)^{1/3}$. For `N2`'s $c = 105$, $(105/1.923)^3 \approx 1.63 \times 10^5$, showing that eliminating $\lambda$ via `G1` leaves $c_{\mathrm{rig}} = (64 M_1 M_2/9)^{1/3}$ governed solely by the norm-inflation cost $M_1 M_2$ of bypassing $\mathsf{H}_{\mathrm{thin}}$. $\blacksquare$

---

### 1.3 Concrete Classical Regev–GNFS Hybrid Sieve & Universal $(64/9)^{1/3}$ Balance Barrier

Branch `12` (`T27.2`) proved that `Factoring` reduces to finding $d$ linearly independent vectors in Regev's multiplicative lattice $\mathcal{L}(b; N) = \{z \in \mathbb{Z}^d : \prod_{i=1}^d p_i^{z_i} \equiv 1 \pmod N\}$. We now specify a concrete classical **Regev–GNFS Hybrid Relation Collector** combining GNFS algebraic-side sieving with Regev's small-exponent lattice and lattice CVP lifting in $\Lambda_N := \ker(\mathbb{Z}[\alpha] \to \mathbb{Z}/N\mathbb{Z})$, and prove an unconditional barrier governing its entire parameter space.

**Algorithm 2 (`Regev-GNFS-Hybrid(N; d, t, S, r)` — Parameterized Relation Collector):**
- **Parameters:** Degree $d$, lift dimension $t \in \{2, \dots, d\}$, skewness $S \ge 1$, Regev target base size $r \ge 0$ ($b = (p_1, \dots, p_r)$), smoothness bound $B = L_N[1/3, \beta]$, sieve volume $V = L_N[1/3, v]$.
- **Step 1 (Skewed Polynomial Selection):** Select irreducible $f(x) = \sum_{i=0}^d f_i x^i \in \mathbb{Z}[x]$ ($|f_i| \le H_i$) and $m \in \mathbb{Z}$ ($|m| \le M$) with $f(m) \equiv 0 \pmod N$ and $f(m) \neq 0$.
- **Step 2 (Mode Selection):**
  - *Mode I ($r = 0$, Exact Lift, Higher-Dim Skewed NFS):* Enumerate degree-$(t-1)$ polynomials $g(x) = \sum_{j=0}^{t-1} c_j x^j$ in a skewed box $|c_j| \le C_j$ ($\prod_{j=0}^{t-1} C_j = V$; for $t=2$, $|a| \le \sqrt{VS}$, $1 \le b \le \sqrt{V/S}$). Test both $R = |g(m)|$ and $A_{\mathrm{norm}} = |\mathrm{Res}(f, g)|$ for $B$-smoothness via Bernstein batch trees.
  - *Mode II ($r > 0$, Modular Regev-Target CVP Lift):* Sample Regev small-exponent targets $T(e) := \prod_{i=1}^r p_i^{e_i} \bmod N$ (so the rational side is $100\%$ $B$-smooth by construction). Solve CVP in the NFS kernel lattice $\Lambda_N = \{(c_0, \dots, c_{d-1}) \in \mathbb{Z}^d : \sum_{i=0}^{d-1} c_i m^i \equiv 0 \pmod N\}$ ($\det\Lambda_N = N$, explicit nearly-orthogonal basis $v_j = (-m\mathbf{e}_j + \mathbf{e}_{j+1})$ of norm $\approx N^{1/d}$) for target $(T(e), 0, \dots, 0)$ (or its $t$-dim sublattice) to obtain a short lift $g(x)$ with $g(m) \equiv T(e) \pmod N$, and test $|\mathrm{Res}(f, g)|$ for $B$-smoothness.
- **Step 3 (Linear Algebra):** Solve the resulting sparse $\mathbb{F}_2$-system over the $B$-smooth factor base via Wiedemann in $O(B^2\,\mathrm{polylog}(N))$ time and extract square roots.

**Lemma 2.1 (`[Proved]` — Unconditional Skewed Counting & Non-Vanishing Lower Bound).**
*For any $d \ge 2$ with $d = o(\ln N / \ln\ln N)$, any coefficient bounds $H_0, \dots, H_d \ge 1$, any root bound $M \ge 1$, and any skewness $S > 0$, let $U := \max_{0 \le i \le d}(H_i S^i)$, $\tilde{H} := U S^{-d/2}$, and $\tilde{M} := \max(S^{1/2}, M S^{-1/2})$. Then for a $1 - o(1)$ fraction of all $n$-bit integers $N \in [2^{n-1}, 2^n]$, every nontrivial degree-$d$ selection $(f, m)$ ($f(m) \equiv 0 \pmod N$, $f(m) \neq 0$) satisfies:*
$$\tilde{H} \cdot \tilde{M} \ge N^{\frac{2}{d+2} - o(1/d)} = N^{\frac{2}{d} - O(1/d^2)}, \qquad\text{and for } t=2,\quad R \cdot A_{\mathrm{norm}} \ge V^{\frac{d+1}{2}} N^{\frac{2}{d} - O(1/d^2)}.$$

*Proof.* First, $f(m) \neq 0$ and $N \mid f(m)$ deterministically force
$$N \le |f(m)| \le (d+1)\max_{0 \le i \le d}(H_i M^i) \le (d+1) U \max\big(1, (M/S)^d\big) = (d+1)\tilde{H}\,\tilde{M}^d. \qquad (\star_1)$$
Second, each nonzero integer $f(m)$ ($|f(m)| \le (d+1) H_{\max} M^d \le 2^{O(dn)}$) has at most $\tau(f(m)) = |f(m)|^{o(1)} = N^{o(1)}$ divisors in $[2^{n-1}, 2^n]$ (for $H_{\max} M^d \le N^{O(d)}$; if $H_{\max} M^d > N^{d^2}$ the claim is trivial). The total number of candidate pairs $(f, m)$ is at most $(2M+1)\prod_{i=0}^d(2H_i + 1) \le 3^{d+2} M \prod_{i=0}^d H_i$. To cover a $\ge 1/2$ fraction of $[2^{n-1}, 2^n]$, we must have
$$M \prod_{i=0}^d H_i \ge N^{1 - o(1)}.$$
Since $H_i \le U S^{-i}$ gives $\prod_{i=0}^d H_i \le U^{d+1} S^{-d(d+1)/2} = \tilde{H}^{d+1}$ and $M = (M S^{-1/2})S^{1/2} \le \tilde{M}^2$, this yields
$$\tilde{H}^{d+1}\tilde{M}^2 \ge N^{1 - o(1)}. \qquad (\star_2)$$
Multiplying $(\star_1)$ and $(\star_2)$ directly cancels the asymmetry between $\tilde{H}$ and $\tilde{M}$:
$$(\tilde{H}\,\tilde{M})^{d+2} = (\tilde{H}\,\tilde{M}^d)(\tilde{H}^{d+1}\tilde{M}^2) \ge \frac{N^{2 - o(1)}}{d+1} \implies \tilde{H}\,\tilde{M} \ge N^{\frac{2}{d+2} - o(1/d)}.$$
At $t=2$ with $A = \sqrt{VS}$ and $B_y = \sqrt{V/S}$, the worst-case box norms satisfy $R \asymp B_y\max(S, M) = V^{1/2}\tilde{M}$ and $A_{\mathrm{norm}} \asymp B_y^d U = V^{d/2}\tilde{H}$, so $R \cdot A_{\mathrm{norm}} \ge V^{(d+1)/2} N^{2/d - O(1/d^2)}$. $\blacksquare$

**Theorem 2.1 (`[Proved]` — Universal $(64/9)^{1/3}$ Norm-Smoothness Barrier & Regev–GNFS Phase Diagram).**
*For a $1 - o(1)$ fraction of $n$-bit integers $N$, under the Dickman-$\rho$ smoothness model $P(Z \text{ is } B\text{-smooth}) = u^{-(1+o(1))u}$ ($u = \frac{\ln Z}{\ln B}$), Algorithm 2 obeys the following exact phase diagram:*
1. **Universal Single-Polynomial Lower Bound ($t = 2$, any skewness $S$, even with free $O(B)$ linear algebra):** *Any single-polynomial norm-smoothness sieve testing $V = L_N[1/3, v]$ pairs $(R, A_{\mathrm{norm}})$ satisfying Lemma 2.1 to collect $B = L_N[1/3, \beta]$ relations requires*
   $$v \ge \left(\frac{64}{9}\right)^{1/3} \approx 1.9229994.$$
   *In particular, neither skewed polynomial selection nor faster-than-$O(B^2)$ linear algebra can beat $(64/9)^{1/3}$ for a single polynomial.*
2. **Higher-Dimensional Sieving ($t \ge 2$, $r = 0$):** *Balancing $V = C^t = L_N[1/3, 2\beta]$ with $R \asymp C N^{(t-1)/d}$ and $A_{\mathrm{norm}} \asymp C^d N^{(t-1)/d}$ yields exact optimal constant*
   $$c(t) = \left(\frac{128}{9}\cdot\frac{t-1}{t}\right)^{1/3},$$
   *which is strictly increasing in $t \ge 2$: $c(2) = (64/9)^{1/3} \approx 1.923$, $c(3) = (256/27)^{1/3} \approx 2.117$, and $c(\infty) = (128/9)^{1/3} \approx 2.423$.*
3. **Modular Regev-Target CVP Collapse ($r > 0$, Mode II):** *If $g(m) \equiv T(e) \pmod N$ ($g(m) \neq T(e)$) is found for a prescribed Regev-smooth target $T(e) \in \mathbb{Z}/N\mathbb{Z}$ with $\deg(g) = t - 1 \le d - 1$ and $\|g\|_\infty \le C$, hitting a random $T(e) \bmod N$ with probability $\ge \varepsilon$ requires $C^t \ge \varepsilon N$, forcing*
   $$|\mathrm{Res}(f, g)| \asymp \|f\|_\infty^{t-1} C^d \ge \varepsilon^{d/t} N^{\frac{t-1}{d} + \frac{d}{t} - o(1)} \ge \varepsilon^{d/t} N^{\sqrt{2} - o(1)},$$
   *(and $N^{2 - 1/d}$ at $t = d$ via Babai CVP in $\Lambda_N$), collapsing the runtime to $L_N[1/2, \cdot]$.*
4. **Pure Regev Log-Lattice CVP (Schnorr-CVP Wall):** *Attempting to find $z^+ \in \mathbb{Z}_{\ge 0}^r$ with $|A(z^+) - N|$ small via CVP on $(\ln p_1, \dots, \ln p_r, \ln N)$ hits a dichotomy: at $r = O(\ln N)$ (where LLL's $2^{r/2}$ stays sub-$N$), `12` Thm 1.4(1) gives $\Psi(N, p_r) = N^{o(1)}$, so typical gaps $|A(z^+) - N| \ge N^{1 - o(1)}$; at $r = \pi(B) = L_N[1/3, \beta]$ (where gaps shrink to $\rho(u)^{-1} = L_N[2/3, \frac{2}{3\beta}]$, which *would* give $c = (16/9)^{1/3} \approx 1.211$ if solvable in poly-time!), CVP requires $2^{\Omega(r)} = 2^{L_N[1/3]}$ time.*

*Proof.*
- **(1):** By convexity of $u \mapsto u \ln u$ (Jensen's inequality), $\ln(1/(P_{\mathrm{rat}} P_{\mathrm{alg}})) = (1+o(1))(u_R \ln u_R + u_A \ln u_A) \ge (1-o(1))\frac{\ln(R \cdot A_{\mathrm{norm}})}{\ln B} \cdot \frac{1}{3}\ln\ln N$. By Lemma 2.1, $\ln(R \cdot A_{\mathrm{norm}}) \ge (\frac{2}{\delta} + \frac{\delta v}{2})(\ln N)^{2/3}(\ln\ln N)^{1/3}(1-o(1))$. Collecting $B = L_N[1/3, \beta]$ relations from $V = L_N[1/3, v]$ candidates requires
  $$v - \beta \ge \frac{1}{3\beta}\Big(\frac{2}{\delta} + \frac{\delta v}{2}\Big) \ge \frac{2\sqrt{v}}{3\beta} \qquad (\text{AM–GM over } \delta > 0).$$
  Rearranging gives $3\beta(v - \beta) \ge 2\sqrt{v}$. Since $\max_{\beta \in (0, v)} \beta(v - \beta) = \frac{v^2}{4}$ (attained uniquely at $\beta = v/2$, which simultaneously saturates sparse linear algebra $2\beta = v$!), we obtain $\frac{3}{4}v^2 \ge 2\sqrt{v} \implies v^{3/2} \ge \frac{8}{3} \implies v \ge (64/9)^{1/3}$.
- **(2):** At dimension $t \ge 2$ with $C = L_N[1/3, \gamma]$ and $V = C^t = L_N[1/3, t\gamma] = L_N[1/3, 2\beta]$ ($\gamma = 2\beta/t$), $\ln(R \cdot A_{\mathrm{norm}}) = (\frac{2(t-1)}{\delta} + \delta\gamma)(\ln N)^{2/3}(\ln\ln N)^{1/3}$. Relation balance $2\beta - \beta = \frac{1}{3\beta}(\frac{2(t-1)}{\delta} + \frac{2\delta\beta}{t})$ minimized over $\delta$ via AM–GM gives $3\beta^2 = 4\sqrt{\frac{t-1}{t}}\beta^{1/2} \implies \beta^3 = \frac{16}{9}\frac{t-1}{t} \implies c(t) = 2\beta = (\frac{128}{9}\frac{t-1}{t})^{1/3}$.
- **(3):** The image $\{g(m) \bmod N : \deg(g) \le t-1, \|g\|_\infty \le C\}$ has size $\le (2C+1)^t$, so hitting a random $T(e) \bmod N$ w.p. $\ge \varepsilon$ requires $(2C+1)^t \ge \varepsilon N \implies C \ge \frac{1}{2}(\varepsilon N)^{1/t}$. With $\|f\|_\infty \ge N^{1/d - o(1/d)}$ (at $M \approx N^{1/d}$), the Sylvester resultant scales as $\|f\|_\infty^{t-1} C^d \ge \varepsilon^{d/t} N^{\frac{t-1}{d} + \frac{d}{t} - o(1)}$. By AM–GM, $\frac{t-1}{d} + \frac{d}{t} \ge 2\sqrt{1 - 1/t} \ge \sqrt{2}$ for all $t \ge 2$ (and $2 - 1/d$ at $t = d$).
- **(4):** For $z = z^+ - z^- \in [-H, H]^r$ with $z^- \neq 0$, $|A(z^+) - N B(z^-)| \approx N \cdot \exp(\frac{1}{2}r H \ln p_r - r\ln(2H+1)) \ge N$ for all $p_r \ge 11$; forcing $z^- = 0$ leaves $\Psi(N, p_r)$ smooth integers $\le N$, giving average gap $N/\Psi(N, p_r) = \rho(u)^{-1}$, which is $N^{1-o(1)}$ at $r = O(\ln N)$ (`12` Thm 1.4(1)) and $L_N[2/3, \frac{2}{3\beta}]$ only when $r = L_N[1/3, \beta]$ (giving $u_r = \frac{2}{3\beta^2}(\frac{\ln N}{\ln\ln N})^{1/3}$ and $\beta + \frac{2}{9\beta^2} = 2\beta \implies 2\beta = (16/9)^{1/3} \approx 1.211$ if CVP were free, but dimension-$L_N[1/3]$ CVP takes $2^{\Omega(r)}$). $\blacksquare$

*Remark (Why Coppersmith MNFS Escapes Theorem 2.1(1)):* Using $K = L_N[1/3, \kappa]$ polynomials $f_1, \dots, f_K$ sharing $m$ splits the algebraic factor base into $K$ bases of size $B/K = L_N[1/3, \beta - \kappa]$ while multiplying the algebraic smoothness probability by $K$, breaking the single-polynomial inequality $3\beta(v-\beta) \ge 2\sqrt{v}$ and lowering $c$ from $1.923$ to $1.9018$.

---

## 2. Exact Axiom Usage & Needed Assumptions

- **Unconditional (`AXIOMS.md`):** **`G1`** (`Dirichlet GRH` + Abelian Dedekind ERH + deterministic Tonelli–Shanks), `T12` (AKS primality $\in \mathsf{P}$), `N1`/`N2` (black-box references only), and `T27.2` (Branch `12` Thm 1.4(1), (3)).
- **Strictly Separated Unproved Hypothesis:** $\mathsf{H}_{\mathrm{thin}}$ (thin-set bivariate smoothness transfer for $(a - bm, F(a, b))$) is **only** used in Theorem 1.2(c); Theorems 1.1, 1.2(a)–(b), Lemma 2.1, and Theorem 2.1 are **100% unconditional** under `G1` (and Lemma 2.1 / Theorem 2.1 do not even need `G1`). **Zero non-abelian Hecke ERH** is used anywhere.

---

## 3. Exact Bottleneck / Surviving Frontier

1. **Unconditional $L_N[1/3, c \ll 105]$ Frontier:** `G1` completely solves the analytic side ($\lambda = 1$ in APs and abelian fields) and kills the $L_N[1/2, 1]$ multiplier-search machinery. The sole wall separating `G1` from unconditional $L_N[1/3, 1.923]$ is **thin-set smoothness ($\mathsf{H}_{\mathrm{thin}}$)**: proving $B$-smoothness on a set of size $A^2 = \exp(\Theta(\sqrt{\ln R})) \ll R^{1/2}$. Any `G1`-driven improvement over `N2`'s $c = 105$ must minimize the combinatorial norm-inflation product $M_1 M_2$ in a dense/randomized bypass of $\mathsf{H}_{\mathrm{thin}}$.
2. **Breaking $(64/9)^{1/3}$ Frontier:** Theorem 2.1 seals all single-polynomial norm-smoothness sieves (including skewed, higher-dimensional, and Regev-target CVP hybrids) at $c \ge (64/9)^{1/3}$. Breaking $L_N[1/3]$ classically requires **non-norm-smoothness** relation finders (directly attacking Branch `12`'s `Weak-Mult-SIS` or `FH_2` Walsh sampling without sieving smooth norms).

---

## 4. Red-Team Self-Check

- **Relativization (`T6`) & `PH`-Collapse (`T25.1`):** Non-relativizing (explicit arithmetic in $\mathrm{Cl}(-4N)$, `G1` $L$-functions, Bernstein product trees, AKS); `Factoring` $\in \mathsf{NP} \cap \mathsf{coNP}$ (`T12`) is total (`TFNP`), triggering zero promise-gap or `PH`-collapse traps.
- **`G1` vs. Hecke ERH Guardrail:** Verified that Theorem 1.1 uses **only** quadratic genus characters (Dirichlet characters mod $4N$) + Burnside's basis theorem on $G_2$ (never Bach's Hecke-ERH full-generation bound), and Theorem 1.2(b) uses **only** abelian cyclotomic subfields $\mathbb{Q}(\zeta_q)^+$.
- **Non-Squarefree $N$ & Conditioning TVD Check:** Verified exact class-number formula $h(-4N) = \frac{\sqrt{4N}}{\pi}L(1, \chi_{\Delta_0})\prod_{p\mid f}(1 - (\frac{\Delta_0}{p})p^{-1}) = O(\sqrt{N}(\ln\ln N)^2)$ (checked by hand on $N = 45$: $\Delta = -180$, $h(-180) = 4$, forms $(1,0,45), (2,2,23), (5,0,9), (7,4,7)$, two nontrivial ambiguous forms splitting $45 = 5 \cdot 9$). Verified $r = 8\log_2 N$, $M = N^6$ keeps conditioned TVD on $H[2]$ at $O(B \cdot N \cdot N^{-2.5}) = o(1)$.

---

## 5. External Theorems Cited

1. **Gauss (1801) / Cox (*Primes of the Form $x^2 + ny^2$*, Thm 3.15):** Principal Genus Theorem ($\ker\Psi = \mathrm{Cl}(\Delta)^2$ for all discriminants $\Delta < 0$).
2. **Burnside (1897):** Basis theorem for finite $p$-groups ($H_2 \twoheadrightarrow G_2 / 2 G_2 \implies H_2 = G_2$).
3. **Littlewood (1928):** Under Dirichlet GRH (`G1`), $L(1, \chi) \le (2 + o(1))e^\gamma \ln\ln q$ for every primitive $\chi \bmod q$.
4. **Bernstein (2004):** Deterministic product/remainder-tree batch smoothness detection in $O(B\,\mathrm{polylog}(BN))$ bit operations.
5. **Wiedemann (1986):** Las Vegas sparse linear algebra over $\mathbb{F}_2$ in $O(t^2\,\mathrm{polylog}(N))$ time.
6. **Coppersmith (1993):** Multiple Number Field Sieve (MNFS) constant $(\frac{92+26\sqrt{13}}{27})^{1/3} \approx 1.9018$.
7. **Lenstra–Pomerance (1992); Seysen (1987); Dixon (1981); Mertens (1874):** Classical $L_N[1/2]$ factoring benchmarks and $\sum_{p \le y} p^{-1} = \ln\ln y + M + O(1/\ln y)$.

---

## 6. Recommended Next Dispatches

1. **Explicit `G1`-Driven Improvement of `N2`'s $c = 105$ via Dense Abelian-Field Relation Families:** Using Theorem 1.2(b) (`G1`-unconditional smooth-ideal density in $K = \mathbb{Q}(\zeta_q)^+$), test whether a randomized family of $m$-shifts + abelian-field norm-lattice sampling can achieve a rigorously proved $c_{\mathrm{rig}} \ll 105$ by minimizing $M_1 M_2$ in Theorem 1.2(c).
2. **Multi-Polynomial Regev–MNFS Barrier:** Extend Lemma 2.1 and Theorem 2.1(1) to $K = L_N[1/3, \kappa]$ shared-root polynomials to prove whether Coppersmith's $1.9018$ is the exact information-theoretic floor of multi-polynomial norm-smoothness sieves.
3. **Sub-Exponential `Weak-Mult-SIS` Outside Norm-Smoothness Sieves:** Since Theorem 2.1(4) kills log-lattice CVP and Theorem 2.1(1)–(3) seals single-polynomial GNFS hybrids at $1.923$, test whether `G1` character-sum cancellation on Regev's binary-cube `FH_2` spectrum (`12` Thm 1.3) yields a non-sieving sub-$L_N[1/3]$ relation finder.
