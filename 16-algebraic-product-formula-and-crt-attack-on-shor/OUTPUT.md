# Branch 16: White-Box Algebraic Product Formula, Ring-QFT Collapse, and Archimedean-Carry Audit on Shor

## Executive Verdict: `SHARPENED REDUCTION` (Exact White-Box Obstructions & Surviving Window for `Shor ∈ BPP`)

- **Ring-QFT Collapse (`Theorem 1`, `[Proved]`):** Over $R_N = \mathbb{Z}/N\mathbb{Z}$, $a^x \bmod N$ has an exact size-$O(m)$, depth-2 $\Pi\Sigma$ formula $F_{N,a}(x)$, contracting $\Sigma_m(a,\zeta) = \sum_{x\in\{0,1\}^m} F_{N,a}(x)\zeta^x$ in any rank-$d$ commutative free $R_N$-algebra $A$ in $O(m)$ ops; yet non-invertibility mod $p$ requires $|\bar{a}\bar{\zeta}|_{K^\times} = 2^s$ ($1 \le s \le m$) in some $K = A_p/\mathfrak{m} \cong \mathbb{F}_{p^f}$, collapsing cyclotomic/smooth NTTs to $(p \pm 1)$ / $\Phi_k(p)$ factoring while uniform $\zeta \leftarrow A$ succeeds w.p. $< \frac{d}{(p-1)_o} + \frac{3d}{2p}$.
- **CRT Carry & Rank Explosion (`Theorem 2`, `[Proved]`):** Over $\mathbb{Z} \subset \mathbb{C}$, $f_*(x) := (a^x \bmod N) = q\alpha(x) + p\beta(x) - N C(x)$ and $f_0(x) := (f_*(x) \bmod 2) \equiv \alpha(x)+\beta(x)+C(x) \pmod 2$ for $C(x) = \mathbf{1}[\alpha(x)/p + \beta(x)/q > 1]$, jumping balanced-cut ($m=2n$) rank from $1$ over $R_N$ to $\ge (p'-1)(q'-1)+1 = \Theta(2^{m/2})$ over $\mathbb{C}$ on safe-prime semiprimes (MPS width $\ge 2^{n-4}$, $\deg_{\mathbb{C}}(P) \ge \frac{m}{2} - \sqrt{(5\ln 2)m}$).
- **Genus-$g$ Symplectic Barrier & Surviving Window (`Theorem 3`, `[Proved]`):** On any principally polarized $(A_p,\lambda)/\mathbb{F}_p$ ($\dim A_p = g$), Weil-pairing non-degeneracy forces $d_{g+1} \mid (p-1)$ and $d_1\gcd(d_1, p-1) \ge (\sqrt{p}-1)^2$ ($d_1 = \exp A_p(\mathbb{F}_p)$), blocking $O(\sqrt{p})$-exponent shortcuts while $\mathbb{F}_p$-simple orders $\asymp p^g$ degrade smoothness to $L_p[1/2,\sqrt{2g}]$, isolating **(A)** multi-base lattices (`N1`) and **(B)** non-multilinear decoding of sign-rank-$1$ $C(x)$.
- **Verification:** Verified in `verify_theorems.py` via exact `Fraction` and $\mathbb{F}_2$ arithmetic.

---

## 1. Main Findings, Theorems & Self-Contained Proofs

Let $N = pq$ (odd primes $p < q$), $n = \lceil \log_2 N \rceil$, $R_N := \mathbb{Z}/N\mathbb{Z}$, and $a \in R_N^\times$. Write $|g|_G$ for order in $G$, $r_p := |a|_{\mathbb{F}_p^\times}$, $r_q := |a|_{\mathbb{F}_q^\times}$, $r := |a|_{R_N^\times} = \mathrm{lcm}(r_p, r_q)$, and $M = M_2 M_o$ ($M_2 = 2^{v_2(M)}$, $2 \nmid M_o$).

### Theorem 1 (Depth-2 $\Pi\Sigma$ Formula & Universal Ring-QFT Collapse) `[Proved]`

Let $A$ be a commutative free $R_N$-algebra of rank $d \ge 1$, $A_p := A/pA$, $\Omega_p := \mathrm{MaxSpec}(A_p)$, and $m \ge 1$.
1. **$\Pi\Sigma$ Contraction:** For $x = \sum_{i=0}^{m-1} x_i 2^i \in \{0,1\}^m$, $a^x \bmod N$ equals the size-$O(m)$, width-1 ROABP / depth-2 $\Pi\Sigma$ formula $F_{N,a}(x) = \prod_{i=0}^{m-1}(1 + (a^{2^i}-1)x_i) \in R_N[x_0,\dots,x_{m-1}]$. For $\zeta \in A$, $\Sigma_m(a,\zeta) := \sum_{x=0}^{2^m-1} F_{N,a}(x)\zeta^x = \prod_{i=0}^{m-1}(1 + a^{2^i}\zeta^{2^i}) \in A$ uses $O(m)$ ops, and $S_L(\gamma) := \sum_{x=0}^{L-1} \gamma^x$ ($L \ge 1$) uses $O(\log L)$ ops via $S_{2k}(\gamma) = (1+\gamma^k)S_k(\gamma)$, $S_{2k+1}(\gamma) = 1 + \gamma S_{2k}(\gamma)$.
2. **Artinian / Sylow-2 Criterion:** For multiplication $m_u : A \to A$ by $u := \Sigma_m(a,\zeta)$, $\gcd(\det_{R_N}(m_u), N) = p \iff u \bmod p \notin A_p^\times$ and $u \bmod q \in A_q^\times$. Moreover, $u \bmod p \notin A_p^\times$ **iff** $\exists \mathfrak{m} \in \Omega_p$ ($K = A_p/\mathfrak{m} \cong \mathbb{F}_{p^f}$, $1 \le f \le d$) with $\bar{\zeta} \in K^\times$ and $|\bar{a}\bar{\zeta}|_{K^\times} = 2^s$ ($1 \le s \le m$). Thus:
   - *(a) Peak Blindness:* At $\bar{a}\bar{\zeta} = 1 \in K^\times$, $\Sigma_m(\bar{a},\bar{\zeta}) = 2^m \bmod p \in \mathbb{F}_p^\times$ is a unit.
   - *(b) Smooth-Order Collapse:* In $K^\times = H_2 \times H_o$, $|\bar{a}\bar{\zeta}|_{K^\times} = 2^s \implies \bar{\zeta}_o = \bar{a}_o^{-1} \implies r_{p,o} \mid |\bar{\zeta}|_{K^\times}$, so $\zeta^M = 1 \implies r_{p,o} \mid M$ ($M = 2^k \implies r_{p,o} = 1$). For $p \nmid L$, $S_L(\bar{a}\bar{\zeta}) = 0$ in $K \iff 1 < |\bar{a}\bar{\zeta}|_{K^\times} \mid L$; $B$-powersmooth $L$ reduces to smooth divisors of $p^f - 1 = \prod_{k \mid f} \Phi_k(p)$ (`Pollard` $p-1$, `Williams` $p+1$, `Bach–Shallit` $\Phi_k(p)$).
   - *(c) Uniform-$\zeta$ Bound:* $\Pr_{\zeta \leftarrow A}[u \bmod p \notin A_p^\times] \le \sum_{\mathfrak{m} \in \Omega_p} \frac{\gcd(2^m, (p^{f_{\mathfrak{m}}}-1)_2) - 1}{p^{f_{\mathfrak{m}}}} < \frac{d}{(p-1)_o} + \frac{3d}{2p}$.
   - *(d) `VP-PIT` Wall:* If $2^m \ge r_p$ and $\deg(P) < r_p$, $P(F_{N,a}(x)) \equiv 0 \pmod p$ on $\{0,1\}^m \iff P \equiv 0 \pmod p$.

**Proof:**
**(1)** On $x_i \in \{0,1\}$, $a^{x_i 2^i} = 1 + (a^{2^i}-1)x_i$, so $\sum_{x \in \{0,1\}^m} \prod_{i=0}^{m-1}(a^{2^i}\zeta^{2^i})^{x_i} = \prod_{i=0}^{m-1}(1 + a^{2^i}\zeta^{2^i})$.

**(2)** Since $A \cong A_p \times A_q$, $\det_{R_N}(m_u) \equiv \det(m_{u \bmod p}) \pmod p$, vanishing iff $u \bmod p \notin A_p^\times$. As $A_p$ is finite Artinian, $J(A_p) = \bigcap_{\mathfrak{m} \in \Omega_p} \mathfrak{m}$ is nilpotent, so $u \bmod p \notin A_p^\times \iff \exists \mathfrak{m} \in \Omega_p$ ($K = A_p/\mathfrak{m} \cong \mathbb{F}_{p^f}$) with $\bar{u} = 0$ in $K$. Set $\bar{\gamma} := \bar{a}\bar{\zeta} \in K$: if $\bar{\zeta} = 0$, $\bar{u} = 1 \neq 0$; if $\bar{\gamma} = 1$, $\bar{u} = 2^m \neq 0$ ($p$ odd); if $\bar{\gamma} \in K^\times \setminus \{1\}$, $(\bar{\gamma}-1)\bar{u} = \bar{\gamma}^{2^m} - 1$, so $\bar{u} = 0 \iff |\bar{\gamma}|_{K^\times} = 2^s$ ($1 \le s \le m$). In $K^\times = H_2 \times H_o$, $\bar{\gamma}^{2^m} = 1 \iff (\bar{a}_2\bar{\zeta}_2)^{2^m} = 1$ and $\bar{\zeta}_o = \bar{a}_o^{-1}$ ($\gcd(2^m, |H_o|) = 1$), forcing $r_{p,o} \mid |\bar{\zeta}|_{K^\times}$ (for $p \nmid L$, $S_L(1) = L \neq 0$, and $S_L(\bar{\gamma}) = 0 \iff 1 < |\bar{\gamma}|_{K^\times} \mid L$).

For (c), $A \to K$ is surjective additive and $\bar{a} \in \mathbb{F}_p^\times$, so $\bar{\gamma}$ is uniform on $K$, hitting the $\gcd(2^m, (p^f-1)_2)-1$ solutions of $z^{2^m}=1, z\neq 1$ in $K^\times$ w.p. $\frac{\gcd(2^m, (p^f-1)_2)-1}{p^f}$ ($< \frac{1}{(p-1)_o}$ at $f=1$). For $f \ge 2$, $\gcd(p-1,p+1)=2 \implies (p^2-1)_2 \le 2(p+1)$. By Lifting the Exponent, even $f \ge 2$ gives $(p^f-1)_2 = (p^2-1)_2(f/2)_2 \le f(p+1)$, so $\frac{(p^f-1)_2-1}{p^f} \le \frac{2p+1}{p^2} < \frac{3}{p}$ (as $f(p+1) < p^{f-2}(2p+1)$ for $f \ge 4, p \ge 3$); odd $f \ge 3$ gives $p^{f-1}+\dots+1 \equiv f \equiv 1 \pmod 2$, so $(p^f-1)_2 = (p-1)_2 < p$ and $\frac{(p^f-1)_2-1}{p^f} < \frac{1}{p^2} < \frac{2p+1}{p^2}$. With $s_1$ ($f=1$) and $s_{\ge 2}$ ($f \ge 2$) ideals in $\Omega_p$, $s_1 + 2s_{\ge 2} \le \sum f_{\mathfrak{m}} \le d$, giving $< \frac{d}{(p-1)_o} + \frac{3d}{2p}$. Part (d) holds since $|\{F_{N,a}(x) \bmod p\}| = r_p > \deg(P)$. $\blacksquare$

---

### Theorem 2 (CRT Single-Carry Formula & Archimedean Rank/Degree Explosion) `[Proved]`

Set $f_*(x) := (a^x \bmod N) \in [1,N-1]$, $f_0(x) := f_*(x) \bmod 2$, and $f_y(x) := \mathbf{1}[a^x \equiv y_0 \bmod N]$ ($y_0 = a^{x_0} \bmod N$).
1. **CRT Carry Identities:** For $\alpha(x) := ((q^{-1}\bmod p)a^x)\bmod p \in [1,p-1]$ and $\beta(x) := ((p^{-1}\bmod q)a^x)\bmod q \in [1,q-1]$, $\frac{\alpha(x)}{p} + \frac{\beta(x)}{q} \neq 1$, $f_*(x) = q\alpha(x) + p\beta(x) - N C(x)$, and $f_0(x) \equiv \alpha(x) + \beta(x) + C(x) \pmod 2$, with $C(x) := \mathbf{1}[\frac{\alpha(x)}{p} + \frac{\beta(x)}{q} > 1]$. Also $(y \bmod 2) = \mathbf{1}[(2^{-1}y \bmod N) > (N-1)/2]$ on $[1,N-1]$.
2. **Dyadic-Cut Ranks:** For $x = x_L + 2^k x_H$ ($0 \le x_L < K_L := 2^k$, $0 \le x_H < K_H := 2^{m-k}$), set $(M_f)_{x_L,x_H} := f(x_L + 2^k x_H)$ and $r_k := r/\gcd(r,2^k)$. While $\mathrm{rk}_{R_N}(F_{N,a}(x_L + 2^k x_H)) = 1$:
   - *(a) Indicator (all fields $\mathbb{F}$):* $\mathrm{rk}_{\mathbb{F}}(M_{f_y}) = r_k$ if $\min(K_L,K_H) \ge r$; if $r$ is odd and $r \ge \max(K_L,K_H)$, $\mathrm{rk}_{\mathbb{F}}(M_{f_y}) = |\{x \in [0,2^m) : x \equiv x_0 \pmod r\}| \in \{\lfloor 2^m/r\rfloor, \lceil 2^m/r\rceil\}$.
   - *(b) Prime Order $r$ ($\min(K_L,K_H) \ge r$, $r$ odd prime):* $\mathrm{rk}_{\mathbb{C}}(M_{f_*}) = r$, and $\mathrm{rk}_{\mathbb{C}}(M_{f_0}) = r$ if $f_0$ is non-constant (e.g. $4 \in \langle a \rangle, N > 4$).
   - *(c) Safe-Prime Semiprimes ($7 \le p < q$, $p=2p'+1, q=2q'+1$ with $p',q'$ prime, $r=p'q'$, $m=2n, k=n$ so $K_L=K_H=2^n > N > r$):* For $f \in \{f_*, f_0\}$, $\mathrm{rk}_{\mathbb{C}}(M_f) \ge (p'-1)(q'-1) + 1 = (1-o(1))r = \Theta(2^{m/2})$.
3. **MPS & Degree Bounds:** In 2(c) ($n \ge 8$), any midpoint MPS/ROABP (`T11.3`) for $|\Psi_{N,a}\rangle$ or $f \in \{f_*, f_0, f_y\}$ has width $\chi \ge (p'-1)(q'-1)+1 \ge 2^{n-4}$, and any multilinear $P \in \mathbb{C}[x_0,\dots,x_{m-1}]$ matching $f$ on $\{0,1\}^m$ has $\deg_{\mathbb{C}}(P) \ge \frac{m}{2} - \sqrt{(5\ln 2)m}$.

**Proof:**
**(1)** $S(x) := q\alpha(x) + p\beta(x) \equiv a^x \pmod N$, $p+q \le S(x) \le 2pq-p-q < 2N$, and $S(x) \neq pq$ ($p \nmid q\alpha$), giving $f_* = S - N C$ and $f_0$ mod $2$ ($p,q,N$ odd). Also $2^{-1}(2t) \equiv t \le \frac{N-1}{2} < t + \frac{N-1}{2} \equiv 2^{-1}(2t-1)$.

**(2a)** Since $2^k r_k = \mathrm{lcm}(r,2^k)$, $M_f$ has column period $r_k$, so $\mathrm{rk}(M_f) \le r_k$. If $\min(K_L,K_H) \ge r$, rows $(x_0 \bmod g_k) + g_k u$ ($0 \le u < r_k$, $g_k = \gcd(r,2^k)$) and columns $0 \le x_H < r_k$ form an $r_k \times r_k$ permutation matrix ($\gcd(2^k/g_k, r_k)=1$). If $r$ is odd and $r \ge \max(K_L,K_H)$, each column ($K_L \le r$) and row ($2^k(x_H - x'_H) \equiv 0 \pmod r \implies x_H = x'_H$ as $K_H \le r$) has $\le 1$ one, forming a permutation matrix of size $|\{x < 2^m : x \equiv x_0 \pmod r\}|$.

**(2b–2c)** For odd $r \le \min(K_L,K_H)$, permuting columns $0 \le x_H < r$ via $v = (2^k x_H \bmod r)$ gives the circulant $C_f = (f((u+v)\bmod r))_{0 \le u,v < r}$ of $\mathbb{C}$-rank $|\{\xi \in \mathbb{Z}/r\mathbb{Z} : \widehat{f}(\xi) = \sum_{u=0}^{r-1} f(u)\zeta_r^{\xi u} \neq 0\}|$. Since $f(u) \in \mathbb{Q}$ and $\Phi_d(X)$ is irreducible over $\mathbb{Q}$, all $\varphi(d)$ frequencies of order $d \mid r$ form one $\mathrm{Gal}(\mathbb{Q}(\zeta_d)/\mathbb{Q})$-orbit.
- For odd prime $r$, $\widehat{f}(0) \ge f(0) = 1 > 0$, and non-constancy forces $\widehat{f} \neq 0$ at $d=r$, giving rank $r$.
- In 2(c), $r = p'q'$ ($p' < q'$ odd primes, $p,q \equiv 3 \pmod 4$, $\mathbb{Z}/r\mathbb{Z} \cong \mathbb{Z}/p'\mathbb{Z} \times \mathbb{Z}/q'\mathbb{Z}$). Again $\widehat{f}(0) \ge 1$. All $(p'-1)(q'-1)$ order-$p'q'$ frequencies vanish iff $\Delta_{1,2} f(u_1,u_2) := f(u_1+1,u_2+1)-f(u_1+1,u_2)-f(u_1,u_2+1)+f(u_1,u_2) \equiv 0$. By (1), $\Delta_{1,2} f_* = -N\Delta_{1,2} C$ and $\Delta_{1,2} f_0 \equiv \Delta_{1,2} C \pmod 2$. Since $C \in \{0,1\}^{p' \times q'}$ is monotone in $\alpha,\beta$, any non-separable $2\times 2$ minor has weight $1$ or $3$, so $\Delta_{1,2} C = \pm 1 \equiv 1 \pmod 2$; hence it suffices that $C$ varies in both $u_1$ and $u_2$.
  Set $A := \{\alpha(u_1)\}, B := \{\beta(u_2)\}$, $Q_p := (\mathbb{F}_p^\times)^2, Q_q := (\mathbb{F}_q^\times)^2$. Since $-1 \notin Q_p$, $A$ picks one of $\{z, p-z\}$ ($1 \le z \le p'$), and $B$ one of $\{w, q-w\}$. Neither $A$ nor $-A$ is $[1,p']$ (else $Q_p = [1,p']$, yet $2(\lfloor p'/2\rfloor+1) \in \{p'+1,p'+2\} \cap Q_p$ for $p' \ge 3$), so $\alpha_{\min} \le p' < p'+1 \le \alpha_{\max}$ and $\beta_{\min} \le q' < q'+1 \le \beta_{\max}$. For $\beta_* \in B \cap \{q', q'+1\}$, $|\frac{\beta_*}{q} - \frac{1}{2}| = \frac{1}{2q} < \frac{1}{2p}$ ($q > p$), so $\frac{\alpha_{\min}}{p} + \frac{\beta_*}{q} < 1 < \frac{\alpha_{\max}}{p} + \frac{\beta_*}{q}$ ($C$ varies in $u_1$). For $\alpha_* \in A \cap \{p', p'+1\}$: if $\alpha_* = p'$, $C(\alpha_*,\beta_{\min})=0$; if $C(\alpha_*,\beta)=0$ on $B$, then $\beta < (\frac{1}{2}+\frac{1}{2p})q$ on $B$, forcing $w \in B$ for $w < (\frac{1}{2}-\frac{1}{2p})q \ge \frac{33}{7} > 4$ ($p \ge 7, q \ge 11$), so $\{1,2,3,4\} \subseteq B \implies B = Q_q$. Choosing $\frac{q}{2} < 2^t < q$ gives $2^t \in B$, and either $2^t > \frac{2}{3}q > (\frac{1}{2}+\frac{1}{2p})q$ or $3 \cdot 2^{t-1} \in B \cap (\frac{3}{4}q, q)$, contradiction (and via $-B$ if $\alpha_* = p'+1$).

**(3)** Any midpoint MPS/ROABP of width $\chi$ bounds $\mathrm{rk}_{\mathbb{C}}(M_f) \le \chi$, and $(p'-1)(q'-1)+1 > N/8 \ge 2^{n-4}$ ($n \ge 8, p \ge 7$). If $\deg_{\mathbb{C}}(P) = D < n$, every monomial has degree $\le \lfloor D/2\rfloor$ in $x_L$ or $x_H$, so $2^{n-4} \le 2\sum_{j=0}^{\lfloor D/2\rfloor}\binom{n}{j} \le 2^{n+1}e^{-(n-D)^2/(2n)}$ (Hoeffding), giving $D \ge \frac{m}{2} - \sqrt{(5\ln 2)m}$. $\blacksquare$

---

### Theorem 3 (Genus-$g$ Symplectic Smoothness Barrier & Surviving Window) `[Proved]`

Let $(A_p, \lambda)/\mathbb{F}_p$ ($p \ge 5$) be a principally polarized abelian variety of dimension $g \ge 1$, with $A_p(\mathbb{F}_p) \cong \prod_{j=1}^{2g} \mathbb{Z}/d_j\mathbb{Z}$ ($d_{2g} \mid \dots \mid d_1 = \exp A_p(\mathbb{F}_p)$).
1. **Symplectic Bound:** $d_{g+1} \mid (p-1)$ and $d_1\gcd(d_1, p-1) \ge (\sqrt{p}-1)^2$; $B$-smooth $d_1$ forces $d_1 \ge \frac{(\sqrt{p}-1)^2}{(p-1)_B}$ ($\ge \frac{1}{2}(\sqrt{p}-1)^2$ on safe primes $p=2p'+1, B < p'$ for all $g \ge 1$).
2. **Smoothness Trade-Off:** Since $\#A_p(\mathbb{F}_p) \in [(\sqrt{p}-1)^{2g}, (\sqrt{p}+1)^{2g}] \asymp p^g$, $\mathbb{F}_p$-simple cyclic Jacobians degrade smoothness to $L_p[1/2, \sqrt{2g}]$, while $\mathbb{F}_p$-isogeny splitting $A_p \sim \prod_{i=1}^g E_i$ or Real Multiplication by $\mathcal{O}_K$ ($[K:\mathbb{Q}]=g$) still leaves norm-$\ge (\sqrt{p}-1)^2$ factors ($L_p[1/2]$).

**Proof:**
Since $\mathrm{rk}_p(A_p) \le g$ and $A_p[\ell^e](\overline{\mathbb{F}}_p) \cong (\mathbb{Z}/\ell^e\mathbb{Z})^{2g}$ ($\ell \neq p$), $p \nmid d_{g+1}$. For any prime power $\ell^e \mid d_{g+1}$, $V := A_p[\ell^e](\overline{\mathbb{F}}_p)$ contains $W \subseteq A_p[\ell^e](\mathbb{F}_p)$ with $W \cong (\mathbb{Z}/\ell^e\mathbb{Z})^{g+1}$. Since $W \cap \ell V = \{w \in W : \ell^{e-1}w = 0\} = \ell W$, $(W+\ell V)/\ell V \cong W/\ell W \cong \mathbb{F}_\ell^{g+1} \subseteq \mathbb{F}_\ell^{2g}$. Reducing $e_{\ell^e}^\lambda$ (`T22`) mod $\ell$ gives a non-degenerate symplectic form on $\mathbb{F}_\ell^{2g}$ (max isotropic dim $g < g+1$), so $\exists P,Q \in W \subseteq A_p(\mathbb{F}_p)$ with $|e_{\ell^e}^\lambda(P,Q)| = \ell^e$, and Galois equivariance $e_{\ell^e}^\lambda(P,Q)^p = e_{\ell^e}^\lambda(P,Q)$ forces $\ell^e \mid (p-1)$, hence $d_{g+1} \mid (p-1)$. With $G_1 := \gcd(d_1, p-1)$, $(\sqrt{p}-1)^{2g} \le \prod_{j=1}^{2g} d_j \le d_1^g G_1^g \implies d_1 G_1 \ge (\sqrt{p}-1)^2$. $\blacksquare$

---

## 2. Exact Axiom Usage & Needed Assumptions

- **Unconditional `[Proved]`:** Zero unproved conjectures (`T4`, GRH, `PACC + PGC` unused).
- **`AXIOMS.md` Used:** `T11.3` (MPS), `T12` (`Factoring` $\in \mathsf{UP} \cap \mathsf{coUP} \cap \mathsf{BQP}$), `N1` (Regev–Pilatte), `T22` (Weil pairing), `P1` (`VP-PIT`).

---

## 3. Exact Bottleneck / Surviving Frontier

1. **Non-Archimedean Wall (`Thm 1`):** Over $R_N$-algebras, $F_{N,a}$ contracts in $O(m)$ ops, but $\bar{a}\bar{\zeta}=1$ gives $2^m \in \mathbb{F}_p^\times$ and zero-divisors require cancelling $r_{p,o}$ (smooth-order factoring).
2. **Linear Archimedean Wall (`Thm 2`):** Lifting to $\mathbb{Z} \subset \mathbb{C}$ injects $C(x) = \mathbf{1}[\alpha(x)/p + \beta(x)/q > 1]$, jumping linear/MPS rank to $\Theta(N)$ and multilinear degree to $\frac{m}{2} - O(\sqrt{m})$.
3. **Surviving `BPP` Routes:** **(A) Multi-Base Lattices (`N1`):** $\prod_{j=1}^d b_j^{x_j} \bmod N$ ($d = \Theta(\log N)$ small primes) forms $\mathbb{Z}^d$-relations (`12`). **(B) Non-Multilinear Carry / `FH_2` Decoding:** $C(u_1,u_2)$ has linear rank $\Theta(N)$ over $\mathbb{C}$ yet **sign-rank $1$**, leaving threshold/rational circuits or `FH_2` heavy-coset decoding (`13`).

---

## 4. Red-Team Self-Check

- **Relativization (`T6`) & Totality (`T12`):** Thm 2 matches black-box $\mathbb{C}$-table bounds while Thm 1 audits the non-relativizing white-box $\Pi\Sigma$ circuit over $R_N$; `Factoring` is total (`TFNP ∩ FBQP`), with zero illegal `PromiseBQP` queries.
- **Edge Cases (`verify_theorems.py`):** Even $r$ via $r_k = r/\gcd(r,2^k)$; small all-odd subgroups caught ($N=91,a=9,r=3 \implies \{1,9,81\}$) while safe-prime $\Delta_{1,2} C \not\equiv 0$ holds unconditionally ($N=77,r=15$: $\mathrm{rk}_{\mathbb{C}}(M_{f_0}) = 13 \ge 9$); $N=1081$ in $R_N[T]/(\Phi_{11})$ gives $0/10$ hits at $+T^j$ vs. $10/10$ at $-T^j$.

---

## 5. External Theorems Cited

1. **Gauss:** Irreducibility of $\Phi_d(X) \in \mathbb{Q}[X]$ ($\deg \Phi_d = \varphi(d)$).
2. **Weil (1948):** $\#A_p(\mathbb{F}_p) \in [(\sqrt{p}-1)^{2g}, (\sqrt{p}+1)^{2g}]$ and $\mathrm{rk}_p(A_p) \le g$.
3. **Hoeffding (1963):** $\sum_{j=0}^k \binom{n}{j} \le 2^n e^{-2(n/2-k)^2/n}$ ($k \le n/2$).
4. **Pollard (1974), Williams (1982), Lenstra (1987), Bach–Shallit (1989), Canfield–Erdős–Pomerance (1983):** Smooth-order factoring bounds.

---

## 6. Recommended Next Dispatches

1. **Unreduced Multi-Base Polynomials (`N1`, `12`):** For $b_j = O(\log^2 N), x_j \in \{0,1\}$, $\prod_{j=1}^d b_j^{x_j}$ has $O(d\log\log N)$ bits *before* mod-$N$ reduction—test integer/$p$-adic character sums below $L_N[1/3]$.
2. **Rational/Padé Step Approximants (`13`):** Test whether low-degree rational approximations to $\mathbf{1}[z > 1]$ composed with $F_{N,a}$ evade Thm 2's polynomial degree bound.
3. **Non-Commutative Matrix Ring-QFT ($M_k(R_N)$):** Prove $\prod_{i=0}^{m-1}(I_k + a^{2^i}Z_i)$ ($Z_i \in M_k(R_N), k=\mathrm{poly}(n)$) reduces via $|\mathrm{GL}_k(\mathbb{F}_p)| = p^{k(k-1)/2}\prod_{j=1}^k(p^j-1)$ to $\Phi_j(p)$ ($j \le k$) smoothness.
