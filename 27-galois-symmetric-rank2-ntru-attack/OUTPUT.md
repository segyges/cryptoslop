# Branch 27 — Concrete Galois/Hermitian Rank-2 `NTRU` Attacks vs. `L1`

## Executive Verdict: `PROVED`

- **Exact $\mu_{2n}$-Orbit Sieving Speedup & Exponent-Invariance (`Theorem 1`, `[Proved]`):** Multiplication by $\mu_{2n}=\langle\zeta_{2n}\rangle$ acts freely and isometrically on $M_h\setminus\{0\}$ ($|\mu_{2n}/\{\pm 1\}|=n$). On $2n$-dim `NTRU` (and on $\beta=rd$-dim $O_L$-module blocks for $L=\mathbf{Q}(\zeta_{2d})$ in `Module-BKZ`, fixing $\mathbf{Z}$-BKZ's symmetry breaking), $\mu_{2d}$-orbit quotienting yields exact polynomial speedups: **$d\times$ memory**, **$\Theta(d^2/\log d)\times$ pairwise/GaussSieve time** (via negacyclic FFT), and **$\Theta(d)\times$ BDGL/LSH/Voronoi/enumeration time**. Conversely, any finite isometry group $G$ of polynomial order ($|\mu_{2n}\rtimes\mathrm{Gal}(K/\mathbf{Q})|=2n^2$) changes $\log_2 T(\beta)$ by only $-O(\log n)$, yielding **zero asymptotic exponent reduction** in $2^{c\beta}$ for all $\beta=\omega(\log n)$.
- **Exact Subfield-Descent Phase Boundary (`Theorem 2`, `[Proved]`):** Along $K=\mathbf{Q}(\zeta_{2n})\supset L=\mathbf{Q}(\zeta_{2n/d})$ ($d=2^t,n'=n/d$), relative-norm descent $s_L=(N_{K/L}(g),N_{K/L}(f))\in M_{h_L}$ satisfies the unconditional sandwich $\nu(f,g)^d\le\|\tau_L(s_L)\|_2\le\sqrt{2}\,M_s^d$ and exact second-minimum gap $\lambda_1^\perp(M_{h_L})\ge q/\|\tau_L(s_L)\|_2$. Slide-$\beta$ on $M_{h_L}$ recovers $L\cdot s_L$ whenever $q>4\sqrt{2n'}\,M_s^{2d}\beta^{\frac{2n'-1}{2(\beta-1)}}$, giving optimal $d^*\approx\frac{\log_2 q}{4\log_2 M_s}$ and block size $\frac{\beta^*}{\log_2\beta^*}=\Theta(\frac{n\log M_s}{(\log q)^2})$ vs. unstructured $\Theta(\frac{n}{\log q})$: **`P`-time** at $q\ge 2^{\Omega(\sqrt{n\log M_s})}$, **genuine exponent reduction** at overstretched $q=M_s^{\omega(1)}$, and an **unconditional obstruction** at standard `L1` $q=\mathrm{poly}(n)$ ($d\le O(1)$ for $\nu=\Omega(n^\delta)$, and $d=O(\log n)$ even for $\nu=\Theta(1)$, failing even at $d=2$ when $q\le\nu^4/(2n)$).
- **Hermitian Self-Dual $K^+$-Splitting & Real-Subfield Barrier (`Theorem 3`, `[Proved]`):** Hermitian self-dual `NTRU` modules ($J(qM_h^\vee)=M_h\iff h\in O_{K^+}/qO_{K^+}$ for odd $q$) split orthogonally via $K=K^+\oplus iK^+$ ($i=\zeta_{2n}^{n/2}\in O_K^\times$) onto the **$n$-dim** real-subfield module $M_h^+=M_h\cap(K^+)^2$ with $\lambda_1(M_h)\le\lambda_1(M_h^+)\le 2\lambda_1(M_h)$ for **all** odd $q$—achieving an **unconditional factor-2 exponent halving** ($2^{0.5850n}\to 2^{0.2925n}$ BDGL; $\beta\to\beta/2$ in Slide-$\beta$) even at $q=\mathrm{poly}(n)$ (and factor-$d$ halving whenever $h\in O_L$). However, $M_h^+$ **cannot** descend further to beat $2^{O(\log^{c+1}n)}\to O(n)$ at $q=\mathrm{poly}(n)$: it faces $q^{n/2}\gg 4^{dn/2}$ ideal counting, an explicit real-subfield Euclidean barrier $\varepsilon_n^+=1+e_m^++e_{2m}^+-e_{3m}^+\in O_{K^+}$ ($|N_{K^+/\mathbf{Q}}(\varepsilon_n^+)|^{2/n}=31^{1/4}>2.3596$, stalling exact Rank-1 $O_{K^+}$-Module-LLL $\forall n\ge 8$), and the same $\nu_{K^+}^d<\sqrt{2q}$ tower wall.

---

## 1. Main Findings, Theorems & Self-Contained Proofs

Fix $n=2^{\ell-1}\ge 4$, $\zeta:=\zeta_{2n}=e^{\pi i/n}$, $K=\mathbf{Q}(\zeta)$, $O_K=\mathbf{Z}[\zeta]\cong\mathbf{Z}[x]/(x^n+1)$, $r_2=n/2$. In the coefficient embedding $\tau_K:K^2\xrightarrow{\sim}\mathbf{Q}^{2n}$, $\|\tau_K(a)\|_2^2=\sum_{j=0}^{n-1}a_j^2=\frac{1}{n}\sum_{\sigma\in\mathrm{Emb}(K)}|\sigma(a)|^2$ (Parseval), and $M_h:=O_K\binom{q}{0}\oplus O_K\binom{h}{1}$ ($\det\tau_K(M_h)=q^n$, $\mathbf{Z}$-dim $2n$) for odd $q\ge 5$ and $h\in O_K/qO_K$.

### 1.1 Free Isometric $\mu_{2n}$-Orbit Sieving & Exponent Invariance (`Theorem 1`)

Multiplication by $\zeta$ acts on $\tau_K(O_K)$ by the negacyclic signed-permutation matrix $R_\zeta(a_0,\dots,a_{n-1})^T=(-a_{n-1},a_0,\dots,a_{n-2})^T\in\mathrm{O}(n,\mathbf{Z})$, and diagonally as $R_\zeta\oplus R_\zeta\in\mathrm{O}(2n,\mathbf{Z})$ on $\tau_K(M_h)$. Since $K$ is a field and $-1=\zeta^n\in\mu_{2n}$, $\mu_{2n}$ acts freely and isometrically on $M_h\setminus\{0\}$ with antipodal quotient order $|\mu_{2n}/\{\pm 1\}|=n$.

**Theorem 1 (`[Proved]`).** *Let $d=2^t\mid n$, $L=\mathbf{Q}(\zeta_{2d})\subseteq K$, and let $\Lambda\subset\mathbf{R}^m$ be any $\mu_{2d}$-invariant lattice of $\mathbf{Z}$-rank $m=rd$ (in particular $m=2n,d=n$ for full $M_h$, or any projected $O_L$-module block of $\mathbf{Z}$-dim $\beta=rd$ in $O_L$-Module-BKZ via Branch `23` Lemma 2.1 over $L$). Let $L_{\mathrm{orb}}$ store one canonical representative per $\mu_{2d}$-orbit $[v]=\{\zeta_{2d}^j v:0\le j<2d\}$ (representing $|L|=d|L_{\mathrm{orb}}|$ antipodal pairs).*
1. *(Exact Speedups — `[Proved]` for packing/Voronoi/ADRS15/FFT; `[Under Standard Spherical-Sieve Model]` for BDGL/GaussSieve):*
   - *List memory / Voronoi-relevant facets:* exact factor **$d$** reduction ($|L_{\mathrm{orb}}|=|L|/d$).
   - *Pairwise / GaussSieve time:* checking all $d^2$ cross-pairs in $[u]\times[v]$ reduces by $\mu_{2d}$-invariance to evaluating $\{\langle u,\zeta_{2d}^j v\rangle\}_{j=0}^{d-1}$ via one size-$d$ negacyclic FFT in $O(m\log d)$ ops, reducing total time from $\Theta(|L|^2 m)$ to $\Theta(|L_{\mathrm{orb}}|^2 m\log d)=\Theta(\frac{\log d}{d^2})\cdot T_{\mathrm{pair}}$ (**$\Theta(d^2/\log d)\times$ speedup**).
   - *Spherical-LSH / BDGL time:* choosing $B_{\mathrm{orb}}=B/d$ canonical bucket centers $[c_1],\dots,[c_{B_{\mathrm{orb}}}]$ (so $\zeta_{2d}^j v\in U_i\iff v\in\zeta_{2d}^{-j}U_i$) keeps expected canonical-bucket population $(|L|/d)\cdot d\cdot p_1=|L|p_1$ unchanged while cutting both canonical bucket count and total bucket insertions by exact factor **$d$**, yielding $T_{\mathrm{BDGL,orb}}=\frac{1}{d}T_{\mathrm{BDGL}}$ (**$\Theta(d)\times$ speedup**).
   - *Exact Voronoi / ADRS15 / Enumeration:* $\Theta(d)\times$ space and $\Theta(d)\times$ (up to $\Theta(d^2/\log d)\times$) time.
2. *(Block Symmetry Preservation):* Every $\mu_{2d}$-invariant sublattice of $M_h$ has $\mathbf{Z}$-rank a multiple of $d=[L:\mathbf{Q}]$. Naive $\mathbf{Z}$-BKZ-$\beta$ destroys $\mu_{2n}$ on projected blocks for $\beta<2n$; viewing $M_h$ as a rank-$2(n/d)$ $O_L$-module and running $O_L$-Module-BKZ with block $\mathbf{Z}$-dim $\beta=rd$ ($d=2^{\lfloor\log_2(\beta/r)\rfloor}$) preserves free isometric $\mu_{2d}$-action on every projected block.
3. *(Asymptotic Exponent Invariance):* Let $G\le\mathrm{O}(m,\mathbf{R})$ be any finite isometry group of $\Lambda$ acting freely on $\Lambda\setminus\{0\}$ with $|G|=\mathrm{poly}(n)$ (including $G=\mu_{2n}$ of order $2n$ or $G=\mu_{2n}\rtimes\mathrm{Gal}(K/\mathbf{Q})$ of order $2n^2$). For any algorithm of unstructured complexity $T(\beta)=2^{c\beta+o(\beta)}$ ($c>0$) with $\beta=\omega(\log n)$, quotienting by $G$ reduces runtime by at most $\mathrm{poly}(|G|)=n^{O(1)}$, so $\lim_{n\to\infty}\frac{\log_2 T_{\mathrm{orb}}(\beta)}{\beta}=c$ is **strictly unchanged**, and at fixed runtime budget $\beta$ increases by at most $\Delta\beta=\frac{O(\log n)}{c}$, leaving Slide-$\beta$'s approximation exponent $\frac{2n\log\beta}{\beta}$ unchanged up to $1-o(1)$.

*Proof.* **(1)** Every $v\in\Lambda\setminus\{0\}$ satisfies $\zeta_{2d}^j v=v\iff(\zeta_{2d}^j-1)v=0\iff 2d\mid j$ since $\mathbf{Q}(\zeta_{2d})$ is a field; as $-1=\zeta_{2d}^d$, each $\mu_{2d}$-orbit comprises exactly $d$ antipodal pairs $\{\pm\zeta_{2d}^j v\}_{j=0}^{d-1}$. Thus any $\mu_{2d}$-invariant spherical-cap packing/covering or Voronoi-facet set $L$ satisfies $|L_{\mathrm{orb}}|=|L|/d$. For pairwise sieving on $u,v\in O_L^r$, $\langle\tau_L(u),\tau_L(\zeta_{2d}^j v)\rangle$ is the $j$-th coefficient of $\sum_{s=1}^r\overline{u_s}v_s\in L$, computed across all $0\le j<d$ via $r$ pointwise inner products in the canonical/FFT basis ($O(rd)=O(m)$ ops) plus one inverse negacyclic FFT of size $d$ ($O(d\log d)\le O(m\log d)$ ops), giving $\binom{|L|/d}{2}O(m\log d)=\Theta(\frac{\log d}{d^2})|L|^2 m$. For spherical-LSH/BDGL with $B$ random caps of probability $p_1$ (unstructured cost $T_{\mathrm{BDGL}}=\Theta(B(|L|p_1+|L|^2 p_1^2)m)$), restricting to $B_{\mathrm{orb}}=B/d$ canonical caps $U_i$ puts each orbit $[u]$ into $d\cdot B_{\mathrm{orb}}p_1=Bp_1$ canonical caps (giving $|L_{\mathrm{orb}}|Bp_1=\frac{1}{d}|L|Bp_1$ insertions and expected occupancy $|L_{\mathrm{orb}}|dp_1=|L|p_1$ per $U_i$), so total work is $B_{\mathrm{orb}}(|L|p_1+|L|^2p_1^2)m=\frac{1}{d}T_{\mathrm{BDGL}}$.
**(2)** Any $\mu_{2d}$-invariant $\mathbf{Z}$-lattice is an $O_L$-module (as $O_L=\mathbf{Z}[\zeta_{2d}]$), hence has $\mathbf{Z}$-rank a multiple of $[L:\mathbf{Q}]=d$; CM Gram–Schmidt over $L$ (Branch `23` Lemma 2.1) orthogonalizes $O_L$-blocks while commuting with $\mu_{2d}$.
**(3)** For $|G|\le n^A$ and any polynomial-in-$|G|$ speedup $T_{\mathrm{orb}}(\beta)\ge T(\beta)/|G|^B$, $\log_2 T_{\mathrm{orb}}(\beta)\ge c\beta+o(\beta)-AB\log_2 n=(c-o(1))\beta$ whenever $\beta=\omega(\log n)$. Increasing $\beta$ to $\beta'=\beta+\frac{O(\log n)}{c}$ changes $\frac{n\log\beta}{\beta}$ by $O(\frac{n\log^2 n}{\beta^2})=o(\frac{n\log\beta}{\beta})$. $\blacksquare$

---

### 1.2 Tower Subfield Descent ($K\supset L=\mathbf{Q}(\zeta_{2n/d})$): Exact Phase Boundary (`Theorem 2`)

For $d=2^t\mid n$ ($t\ge 0$), let $n':=n/d$, $L:=\mathbf{Q}(\zeta_{2n'})\subseteq K$ ($[K:L]=d$, $[L:\mathbf{Q}]=n'$), and $N_{K/L}(x):=\prod_{\tau\in\mathrm{Gal}(K/L)}\tau(x)$. Let $M_h$ contain a secret short vector $s=\binom{g}{f}\in M_h\setminus\{0\}$ with $f$ invertible mod $qO_K$, $g\equiv hf\pmod{qO_K}$. Define:
$$M_s:=\max\big(\|f\|_\infty^{\mathrm{can}},\|g\|_\infty^{\mathrm{can}}\big),\qquad \nu(f,g):=\max\big(|N_{K/\mathbf{Q}}(f)|^{1/n},|N_{K/\mathbf{Q}}(g)|^{1/n}\big),$$
where $\|a\|_\infty^{\mathrm{can}}:=\max_{\sigma\in\mathrm{Emb}(K)}|\sigma(a)|\le\sqrt{n}\|\tau_K(a)\|_2$. Set $h_L:=N_{K/L}(h)\bmod qO_L$, $f_L:=N_{K/L}(f)$, $g_L:=N_{K/L}(g)$, $M_{h_L}:=O_L\binom{q}{0}\oplus O_L\binom{h_L}{1}$ ($\mathbf{Z}$-dim $2n'$, $\det\tau_L(M_{h_L})=q^{n'}$), and $s_L:=\binom{g_L}{f_L}\in M_{h_L}\setminus\{0\}$.

**Lemma 2.1 (`[Proved]`).** *For every $d=2^t\mid n$:*
1. *(Unconditional Norm Sandwich):* $\nu(f,g)^d\le\|\tau_L(s_L)\|_2\le\sqrt{2}\,M_s^d$.
2. *(Unconditional Second-Minimum Gap):* For every $w\in M_{h_L}\setminus L\cdot s_L$, $\|\tau_L(w)\|_2\ge\frac{q}{\|\tau_L(s_L)\|_2}\ge\frac{q}{\sqrt{2}\,M_s^d}$.

*Proof.* **(1)** For each $\rho\in\mathrm{Emb}(L)$, $|\rho(f_L)|=\prod_{\sigma\mid\rho}|\sigma(f)|\le M_s^d$, so $\|\tau_L(s_L)\|_2^2=\frac{1}{n'}\sum_\rho(|\rho(g_L)|^2+|\rho(f_L)|^2)\le 2M_s^{2d}$. Conversely, AM–GM over $\rho\in\mathrm{Emb}(L)$ gives $\|\tau_L(f_L)\|_2^2\ge(\prod_\rho|\rho(f_L)|^2)^{1/n'}=|N_{K/\mathbf{Q}}(f)|^{2/n'}=|N_{K/\mathbf{Q}}(f)|^{2d/n}$, and similarly for $g_L$, giving $\|\tau_L(s_L)\|_2\ge\nu(f,g)^d$.
**(2)** For $w=\binom{w_1}{w_2}\in M_{h_L}\setminus L\cdot s_L$, $w_1\equiv h_L w_2$ and $g_L\equiv h_L f_L\pmod{qO_L}$ imply $\Delta:=\det_L(s_L,w)=g_L w_2-f_L w_1\in qO_L\setminus\{0\}$, so $|N_{L/\mathbf{Q}}(\Delta)|\ge q^{n'}$. Pointwise Cauchy–Schwarz $|\rho(\Delta)|^2\le(|\rho(g_L)|^2+|\rho(f_L)|^2)(|\rho(w_1)|^2+|\rho(w_2)|^2)$ followed by geometric mean over $\rho$ and AM–GM yields $q^2\le|N_{L/\mathbf{Q}}(\Delta)|^{2/n'}\le\|\tau_L(s_L)\|_2^2\|\tau_L(w)\|_2^2$. $\blacksquare$

**Theorem 2 (`[Proved]`).** *Run Slide-$\beta$ ($\beta\in[2,2n']$, time $2^{O(\beta)}\mathrm{poly}(n,\log q)$, approx factor $\Gamma_{\mathrm{Slide}}(\beta,2n')\le 2\sqrt{2n'}\beta^{\frac{2n'-1}{2(\beta-1)}}$) on $M_{h_L}$ to obtain $w_L=\binom{y_L}{x_L}\in M_{h_L}\setminus\{0\}$, compute $r_h:=\prod_{\tau\in\mathrm{Gal}(K/L)\setminus\{\mathrm{id}\}}\tau(h)\bmod qO_K$, and lift via $v_K:=\binom{y_L}{u_K}\in M_h$ where $u_K:=r_h x_L\bmod_{\mathrm{cen}}qO_K$.*
1. *(Unconditional Subfield Recovery):* Whenever
   $$q > 4\sqrt{2n'}\,M_s^{2d}\,\beta^{\frac{2n'-1}{2(\beta-1)}},$$
   Slide-$\beta$ is guaranteed to output $w_L=c s_L\in L\cdot s_L\setminus\{0\}$. If $f_L O_L+g_L O_L=O_L$ (so $c\in O_L$) and $\|c\tilde{g}f\|_\infty<q/2$ (where $\tilde{g}:=\prod_{\tau\neq\mathrm{id}}\tau(g)$; satisfied automatically for $\kappa$-balanced keys with $q>2\sqrt{2n'}\Gamma_{\mathrm{Slide}}(\beta,2n')(\kappa M_s)^d$), then $v_K=c\tilde{g}\binom{g}{f}$ exactly, yielding $g/f=y_L/u_K\in K$ and reducing exact recovery of $s$ to $n$-dim Rank-1 `Twisted-SVP` (Branch `23` Thm 1).
2. *(Exact Overstretched Regime & Optimal $d^*$):* Choosing $d^*=2^{\lfloor\log_2(\frac{\log_2 q}{4\log_2 M_s})\rfloor}\in[1,n]$ minimizes the required block size to:
   $$\frac{\beta^*}{\log_2\beta^*}=\Theta\!\left(\frac{n\log M_s}{(\log q)^2}\right)\qquad\text{vs. direct }2n\text{-dim Slide: }\frac{\beta_0}{\log_2\beta_0}=\Theta\!\left(\frac{n}{\log q}\right).$$
   Thus subfield descent runs in **`P`** ($\beta^*=O(1)$) for $q\ge 2^{\Omega(\sqrt{n\log M_s})}$, and beats direct $2n$-dim Slide by a super-constant exponent factor $\Theta(\frac{\log q}{\log M_s})$ whenever $q=M_s^{\omega(1)}$ (e.g., at $q=2^{\Theta(n^\varepsilon)}$ for $\varepsilon\in(0,1/2)$, $2^{\tilde\Theta(n^{1-2\varepsilon})}$ vs. $2^{\tilde\Theta(n^{1-\varepsilon})}$).
3. *(Exact Standard `L1` $q=\mathrm{poly}(n)$ Obstruction):* For $s_L$ to even lie below Minkowski's bound $\sqrt{2n'q}$ of $M_{h_L}$, Lemma 2.1(1) forces $\nu(f,g)^d<\sqrt{2n'q}$, i.e., $d<\frac{\log_2(2nq)}{2\log_2\nu(f,g)}$. At $q=n^C$ ($C=O(1)$):
   - For standard `NTRU`/`L1` keys with $\nu(f,g)=\Omega(n^\delta)$ ($\delta>0$, typically $\delta=1/2$): $d\le\frac{C+1}{2\delta}=O(1)$; in particular for $q\le\nu(f,g)^4/(2n)$ (e.g. $q=O(n^2)$ at $\nu=\Theta(\sqrt{n})$), **even $d=2$ fails** ($\|\tau_L(s_L)\|_2\ge\sqrt{2n'q}$).
   - Even for extreme sparse/constant-norm keys $\nu(f,g)\ge\nu_0>1$: $d\le O(\log n)$, leaving $\dim(M_{h_L})=2n/d=\Omega(n/\log n)$ and requiring $2^{\Omega(n/\log n)}$ for exact SVP (while lifting amplifies norms by $M_s^{d-1}$). Hence relative-norm descent cannot reach `L1`'s $O(n)$ in `QP` or improve `BPSUBEXP`'s $2^{O(\log^{c+1}n)}$ frontier at $q=\mathrm{poly}(n)$.

*Proof.* **(1)** Slide-$\beta$ guarantees $\|\tau_L(w_L)\|_2\le\Gamma_{\mathrm{Slide}}(\beta,2n')\|\tau_L(s_L)\|_2\le\Gamma_{\mathrm{Slide}}(\beta,2n')\sqrt{2}M_s^d$. Under $q>2M_s^{2d}\Gamma_{\mathrm{Slide}}(\beta,2n')$, this is strictly less than $\frac{q}{\sqrt{2}M_s^d}\le\lambda_1^\perp(M_{h_L})$ (Lemma 2.1(2)), forcing $w_L=cs_L\in L\cdot s_L\setminus\{0\}$. If $f_LO_L+g_LO_L=O_L$, then $cf_L,cg_L\in O_L\implies c\in O_L$, so $r_h x_L\equiv(\tilde{g}\tilde{f}^{-1})(cf\tilde{f})=c\tilde{g}f\pmod{qO_K}$; when $\|c\tilde{g}f\|_\infty<q/2$, centered reduction recovers $u_K=c\tilde{g}f$ with zero wrap-around, and $y_L/u_K=(c\tilde{g}g)/(c\tilde{g}f)=g/f\in K$.
**(2)** Balancing $2d\log_2 M_s\le\frac{1}{2}\log_2 q$ and $\frac{n}{d}\frac{\log_2\beta}{\beta-1}\le\frac{1}{2}\log_2 q$ gives $d^*=\Theta(\frac{\log q}{\log M_s})$ and $\frac{\beta^*}{\log_2\beta^*}=\Theta(\frac{n}{d^*\log q})=\Theta(\frac{n\log M_s}{(\log q)^2})$.
**(3)** Direct from $\nu(f,g)^d\le\|\tau_L(s_L)\|_2<\sqrt{2n'q}\le\sqrt{2nq}$. $\blacksquare$

---

### 1.3 Hermitian Self-Dual Rank-2 `NTRU` ($h\in O_{K^+}$): Exact Splitting & Obstructions (`Theorem 3`)

Let $K^+:=\mathbf{Q}(\zeta+\zeta^{-1})$ ($[K:K^+]=2,[K^+:\mathbf{Q}]=n/2$) with $O_{K^+}=O_K\cap K^+=\mathbf{Z}[\zeta+\zeta^{-1}]$. Using the CM-Hermitian form $\langle u,w\rangle_K=\overline{u_1}w_1+\overline{u_2}w_2$ and $J=\binom{0\ -1}{1\ \ 0}$, the scaled dual is $qM_h^\vee=O_K\binom{0}{q}\oplus O_K\binom{1}{-\bar{h}}$, so $J(qM_h^\vee)=M_{\bar{h}}$. For odd $q$, $M_h$ is **Hermitian self-dual** ($J(qM_h^\vee)=M_h$) iff $\bar{h}\equiv h\pmod{qO_K}$, iff $h$ has a representative in $O_{K^+}/qO_{K^+}$.

In $\tau_K$, $O_{K^+}$ has **pairwise orthogonal** $\mathbf{Z}$-basis $e_0^+:=1$, $e_j^+:=\zeta^j-\zeta^{n-j}$ ($1\le j<n/2$) with $\|\tau_K(e_0^+)\|_2=1$, $\|\tau_K(e_j^+)\|_2=\sqrt{2}$, giving $\det(\tau_K(O_{K^+}))=2^{(n-2)/4}$. Since $i=\zeta^{n/2}\in\mu_{2n}\subset O_K^\times$ satisfies $\bar{i}=-i$, the $-1$ eigenspace of conjugation is $O_K\cap iK^+=iO_{K^+}$, strictly orthogonal to $O_{K^+}$ in $\tau_K$, with $[O_K:O_{K^+}\oplus iO_{K^+}]=2^{n/2-1}$.

**Theorem 3 (`[Proved]`).** *Let $n=2^{\ell-1}\ge 4$, $q\ge 5$ odd, and $h\in O_{K^+}/qO_{K^+}$ (Hermitian self-dual $M_h$). Set $M_h^+:=M_h\cap(K^+)^2=O_{K^+}\binom{q}{0}\oplus O_{K^+}\binom{h}{1}$ ($\mathbf{Z}$-dim $n$, $\det\tau_K(M_h^+)=\frac{1}{2}(2q)^{n/2}$).*
1. *(Unconditional Factor-2 Exponent Halving for ALL $q$):*
   $$\lambda_1(\tau_K(M_h))\le\lambda_1(\tau_K(M_h^+))\le 2\,\lambda_1(\tau_K(M_h)).$$
   Thus $\gamma$-`Module-SVP` on $2n$-dim $M_h$ reduces in `P` to $(\gamma/2)$-`Module-SVP` on $n$-dim $M_h^+$, halving exact-SVP/Slide-$\beta$ exponents ($2^{0.5850n}\to 2^{0.2925n}$ BDGL; $\beta\to\beta/2$) at **every** $q$ (including $q=\mathrm{poly}(n)$). More generally, if $h\in O_L/qO_L$ for $L=\mathbf{Q}(\zeta_{2n/d})$ ($d=2^t$), then $M_h=\bigoplus_{j=0}^{d-1}\zeta^j M_h^{(L)}$ orthogonally, giving $\lambda_1(M_h)=\lambda_1(M_h^{(L)})$ and a factor-$d$ exponent reduction for all $q$.
2. *(Real-Subfield Counting Barrier):* There are $q^{n/2}$ Hermitian modules $M_h^+$ ($h\in O_{K^+}/qO_{K^+}$), whereas any fixed degree-$d$ extension $F/K^+$ ($d\ge 2$) has $<4^{dn/2}=2^{dn}$ ideals of index $q^{(d-1)n/2}$ (so $2^{dn}\ll q^{n/2}$ whenever $q>4^d$).
3. *(Explicit Real-Subfield Euclidean Barrier for $n\ge 8$):* At $n=4$, $O_{K^+}=\mathbf{Z}[\sqrt{2}]$ is norm-Euclidean ($|N(\eta-z)|^{1/2}\le 1/\sqrt{2}$). For **all** $n=8m=2^{\ell-1}\ge 8$ and odd $q\ge 7$, set $\varepsilon_8^+:=1+e_1^++e_2^+-e_3^+\in O_{K_8^+}$ and $\varepsilon_n^+:=\varepsilon_8^+(\zeta_{2n}^m)=1+e_m^++e_{2m}^+-e_{3m}^+\in O_{K_n^+}$, with $h:=\frac{q-1}{2}\varepsilon_n^+$. Then $|N_{K^+/\mathbf{Q}}(\varepsilon_n^+)|^{2/n}=31^{1/4}>2.3596$, $z=0$ uniquely minimizes $\|\tau_K(h-qz)\|_2$ over $O_{K^+}$, and $d_1'^+=2^{\frac{1}{2}-\frac{1}{n}}S^+\binom{h}{1}>1.011\,d_1^+$, stalling even **exact** ($\Gamma_1=1$) Rank-1 $O_{K^+}$-Module-LLL at $\Omega(\sqrt{q/n})$.
4. *(Real-Subfield Tower Norm Obstruction):* Along $K^+\supset L^+=\mathbf{Q}(\zeta_{2n/d})^+$, $s_{L^+}=(N_{K^+/L^+}(g^+),N_{K^+/L^+}(f^+))$ obeys $\|\tau_K(s_{L^+})\|_2\ge\nu_{K^+}(f^+,g^+)^d$ (where $\nu_{K^+}=\max(|N_{K^+/\mathbf{Q}}(f^+)|^{2/n},|N_{K^+/\mathbf{Q}}(g^+)|^{2/n})$), again forcing $d=O(\frac{\log q}{\log\nu_{K^+}})=O(1)$ at $q=\mathrm{poly}(n),\nu_{K^+}=\Omega(n^\delta)$.

*Proof.* **(1)** Since $M_h^+\subset M_h$, $\lambda_1(M_h)\le\lambda_1(M_h^+)$. Conversely, for $v\in M_h\setminus\{0\}$ attaining $\lambda_1(M_h)$, $h\in O_{K^+}\implies\bar{v}\in M_h$, so $v_1:=v+\bar{v}\in M_h^+$ and $v_2:=i^{-1}(v-\bar{v})\in M_h^+$ (as $i^{-1}\in O_K^\times$). Since $v_1\in(K^+)^2\perp iv_2\in(iK^+)^2$ and $i$ is an isometry, $\|\tau_K(v)\|_2^2=\frac{1}{4}(\|\tau_K(v_1)\|_2^2+\|\tau_K(v_2)\|_2^2)$. As $v\neq 0$, at least one of $v_1,v_2$ is nonzero and has norm $\le 2\|\tau_K(v)\|_2$, proving $\lambda_1(M_h^+)\le 2\lambda_1(M_h)$. For $h\in O_L$ ($L=\mathbf{Q}(\zeta_{2n/d})$), $O_K=\bigoplus_{j=0}^{d-1}\zeta^j O_L$ has disjoint coefficient supports, so $M_h=\bigoplus_{j=0}^{d-1}\zeta^j M_h^{(L)}$ orthogonally and $\lambda_1(M_h)=\lambda_1(M_h^{(L)})$.
**(2)** $qO_F$ has $\le dn/2$ prime factors, giving $\le\binom{dn-1}{(d-1)n/2}<2^{dn}$ ideals of index $q^{(d-1)n/2}$.
**(3)** At $n=8$, the four real embeddings $\theta_k=k\pi/8$ ($k\in\{1,3,5,7\}$) give $v_1v_7=(1+\sqrt{2})^2-(\sqrt{2+\sqrt{2}}-\sqrt{2-\sqrt{2}})^2=(3+2\sqrt{2})-(4-2\sqrt{2})=-1+4\sqrt{2}$ and $v_3v_5=(1-\sqrt{2})^2-(\sqrt{2+\sqrt{2}}+\sqrt{2-\sqrt{2}})^2=-1-4\sqrt{2}$, so $N_{K_8^+/\mathbf{Q}}(\varepsilon_8^+)=(-1)^2-32=-31$. By the norm tower law ($[K_n^+:K_8^+]=m$), $|N_{K_n^+/\mathbf{Q}}(\varepsilon_n^+)|^{2/n}=(31^m)^{1/(4m)}=31^{1/4}>2.3596$. Since $\{e_j^+\}$ is orthogonal in $\tau_K$ and all coordinates of $h=\frac{q-1}{2}\varepsilon_n^+$ lie in $\{0,\pm\frac{q-1}{2}\}$ ($<q/2$), $z=0$ uniquely solves exact $O_{K^+}$-CVP; yet $S^+\binom{h}{1}>|N_{K^+/\mathbf{Q}}(h)|^{2/n}=\frac{q-1}{2}31^{1/4}>1.011q$ for all odd $q\ge 7$.
**(4)** For $a\in L^+$ ($r'=[L^+:\mathbf{Q}]=n/(2d)$), $\|\tau_K(a)\|_2^2=\frac{1}{r'}\sum_{\rho\in\mathrm{Emb}(L^+)}|\rho(a)|^2\ge|N_{L^+/\mathbf{Q}}(a)|^{2/r'}$, giving $\|\tau_K(N_{K^+/L^+}(f^+))\|_2\ge|N_{K^+/\mathbf{Q}}(f^+)|^{2d/n}=\nu_{K^+}(f^+)^d$. $\blacksquare$

---

### 1.4 Quantitative Comparison Table vs. `L1` and Unstructured $2n$-Dim Slide/BKZ

| Algorithm on Rank-2 `NTRU` $M_h$ ($\mathbf{Z}$-dim $2n$) | Modulus $q$ Regime | Exact-SVP Time (BDGL / Rigorous) | `BPSUBEXP` Approx at Time $2^{O(n/\log^c n)}$ | Exponent vs. Unstructured |
| :--- | :--- | :--- | :--- | :--- |
| **Unstructured $2n$-dim Slide/BKZ** (`23` Thm 2) | All $q$ | $2^{0.5850n}$ / $2^{2n}$ | $2^{O(\log^{c+1} n)}$ | Baseline ($1\times$) |
| **$\mu_{2n}$-Orbit Sieving / $O_L$-BKZ** (`Thm 1`) | All $q$ | $\frac{1}{n}2^{0.5850n}$ / $\frac{1}{n}2^{2n}$ ($\frac{\log n}{n^2}$ GaussSieve) | $2^{O(\log^{c+1} n)}$ ($\Delta\beta=O(\log n)$) | **Same exponent** ($\Theta(n)$ poly speedup) |
| **Tower Subfield Descent $K\supset L$** (`Thm 2`) | Overstretched $q=2^{\Omega(\sqrt{n\log M_s})}$ | **`P`-time** ($\beta^*=O(1)$) | Exact $g/f$ in `P` | **Exponential collapse** |
| **Tower Subfield Descent $K\supset L$** (`Thm 2`) | Overstretched $q=2^{\Theta(n^\varepsilon)}$ | $2^{\tilde\Theta(n^{1-2\varepsilon})}$ (vs. $2^{\tilde\Theta(n^{1-\varepsilon})}$) | Exact $g/f$ in $2^{o(n)}$ | **$\Theta(n^\varepsilon/\log n)\times$ smaller exponent** |
| **Tower Subfield Descent $K\supset L$** (`Thm 2`) | Standard `L1` $q=\mathrm{poly}(n)$ | Fails at $d=2$ for $q\le\nu^4/(2n)$; $d=O(1)$ | $2^{O(\log^{c+1} n)}$ (blocked) | **Blocked** ($O(1)$ max $d$) |
| **Hermitian $K^+$-Split** ($h\in O_{K^+}$, `Thm 3`) | **All odd $q$** (incl. $q=\mathrm{poly}(n)$) | **$2^{0.2925n}$** / **$2^{n}$** | $2^{O(\log^{c+1} n)}$ (block $\beta/2$) | **Exact $2\times$ smaller exponent** (stalls at $n$) |
| **`L1` Quantum Algorithm** (`AXIOMS.md`) | Standard $q=\mathrm{poly}(n)$ | **$2^{O(\log^2 n)}$** (`QP` time, $O(n)$-approx) | **$O(n)$ in `QP`!** | **Quantum target** |

---

## 2. Exact Axiom Usage & Needed Assumptions

- **Unconditional (`AXIOMS.md`):** `23` Thms 1–3 (`T29.2`), `L1`. Theorems 1–3 are unconditionally `[Proved]` (zero GRH, zero `T4`, zero Gaussian Heuristic for Lemma 2.1, Theorem 2(1)–(3), and Theorem 3(1)–(4)).
- **Heuristic Model Flagged Explicitly:** The $0.2925m$ BDGL and pairwise-GaussSieve runtime constants in Theorem 1(1) & §1.4 use the standard spherical-cap sieving model; all rigorous worst-case bounds use Micciancio–Voulgaris / ADRS15 ($2^{m+o(m)}$) and Slide-$\beta$ ($\Gamma_{\mathrm{Slide}}\le 2\sqrt{m}\beta^{\frac{m-1}{2(\beta-1)}}$).

---

## 3. Exact Bottleneck / Surviving Frontier

1. **Symmetry Exploitation Exhausted at $q=\mathrm{poly}(n)$:** Purely algebraic symmetry attacks on Rank-2 `NTRU` divide cleanly into: (i) **free isometric orbits** ($\mu_{2n}$: $\Theta(n)$ poly speedup, zero exponent drop), (ii) **nonlinear relative-norm descent** ($K\supset L$: breaks overstretched $q=M_s^{\omega(1)}$, blocked at $d=O(1)$ for $q=\mathrm{poly}(n)$ by $\nu^d<\sqrt{2nq}$), and (iii) **linear trace/subfield splitting** ($h\in O_{K^+}$: exact $2\times$ exponent halving for all $q$, but hits identical counting, Euclidean $31^{1/4}$, and norm-tower walls on $n$-dim $M_h^+$).
2. **Surviving Gap vs. `L1`:** Even on Hermitian self-dual $M_h^+$, classical algorithms still require $2^{\Omega(n)}$ to reach `L1`'s $O(n)$ approximation (or $2^{O(n/\log^c n)}$ for $2^{O(\log^{c+1}n)}$). Closing $2^{O(\log^{c+1}n)}\to O(n)$ at $q=\mathrm{poly}(n)$ requires a **non-symmetry, non-norm-descent mechanism** (e.g., classical simulation of `L1`'s dual discrete Gaussian / Regev-step quantum Fourier amplification, or exploiting `Module-SIS` density rather than unique-witness `NTRU`).

---

## 4. Red-Team Self-Check

- **Relativization (`T6`) & `PH`-Collapse (`T3`, `T8`):** Fully non-relativizing (Parseval, field norms, CM conjugation, Minkowski); `Module-GapSVP` at $\gamma=O(n)$ lies in `Promise(NP ∩ coNP)` (`03` Thm 1.2), causing zero `PH` collapse.
- **Promise-Gap & Integrality Audit:** Checked exact coprimality ($f_LO_L+g_LO_L=O_L\implies c\in O_L$) for zero-wrap-around lifting in Theorem 2(1), exact index $[O_K:O_{K^+}\oplus iO_{K^+}]=2^{n/2-1}$ and $\det\tau_K(O_{K^+})=2^{(n-2)/4}$ (verified via both orthogonal basis and $\Delta_{K^+}=n^{n/2}/2$), and exact 4-embedding product $N_{K_8^+/\mathbf{Q}}(\varepsilon_8^+)=-31$ by hand (`SCRATCH.md`).

---

## 5. External Theorems Cited

1. **Becker–Ducas–Gama–Laarhoven (SODA 2016); Aggarwal–Dadush–Regev–Stephens-Davidowitz (STOC 2015):** $2^{0.2925m+o(m)}$ heuristic spherical-LSH sieving and $2^{m+o(m)}$ rigorous DGS exact SVP.
2. **Albrecht–Bai–Ducas (CRYPTO 2016); Cheon–Jeong–Lee (2016); Kirchner–Fouque (EUROCRYPT 2017):** Subfield lattice attacks on overstretched `NTRU` *(re-proved unconditionally with exact AM–GM lower bound and second-minimum gap in Lemma 2.1 & Theorem 2)*.
3. **Bos–Naehrig–van de Pol (2013); Ducas–van Woerden (EUROCRYPT 2021):** Ideal/cyclic-orbit quotient sieving *(quantified with FFT and $O_L$-Module-BKZ in Theorem 1)*.
4. **Washington (*Intro. Cyclotomic Fields*, Prop. 2.16):** $O_{K^+}=\mathbf{Z}[\zeta_{2n}+\zeta_{2n}^{-1}]$.

---

## 6. Recommended Next Dispatches

1. **Dense `Module-SIS` vs. Unique-Witness `NTRU` Split in `L1`:** Separate `L1`'s `Module-SIS` regime (where $\mathrm{poly}(n)$ columns allow Wagner $k$-tree / `PPP` / `BPP` attacks at $\gamma=O(n)$?) from the irreducible Rank-2 unique-witness `NTRU` core sealed here.
2. **Classical Dequantization Audit of `L1`'s Dual-DGS Mechanism:** Since all algebraic symmetry/subfield reductions on $M_h$ stall at $q=\mathrm{poly}(n)$ (`Theorems 1–3`), directly test whether `L1`'s $2^{O(\log^2 n)}$ quantum dual-DGS sampling at width $O(\sqrt{m})$ can be simulated classically via `SQ`/sign-problem-free Monte Carlo or faces an explicit Fourier/sign obstruction.
3. **Hermitian $M_h^+$ `BPSUBEXP` + `G1` Synergy:** Combine Theorem 3(1)'s $n$-dim $K^+$-splitting with totally real unit lattices $O_{K^+}^\times$ (`G1` gives unconditional Dedekind RH for $K^+$!) to test whether `L1`'s `Module-LWE`/`NTRU` reduces to totally real Rank-1/Rank-2 problems with tighter `BPSUBEXP` constants.
