# Branch 18: Non-Commutative Matrix Ring-QFT Over $M_k(\mathbb{Z}/N\mathbb{Z})$, Width-$k$ ABPs, and the $\mathrm{GL}_k$ Dichotomy

## Executive Verdict: `KILL / OBSTRUCTION` (Complete Non-Commutative Collapse & Mixing–Subgroup Dichotomy)

- **Jordan–Wedderburn, Borel $\det$-Invariance & Carry Rigidity (`Theorem 1`, `[Proved]`):** In any rank-$d$ associative $R_N$-algebra $\mathcal{B}$ ($M_k(R_N)$ or non-abelian $R_N[H]$), unit orders mod $p$ equal $p^e m_{\mathrm{ss}}$ ($m_{\mathrm{ss}} \mid \mathrm{lcm}_{j \le k_{\max}}(p^j-1)$, $e \le 2\lceil\log_p d\rceil$): $B$-smooth $L$ ($B<p$) forces $e=0$ ($Z=\binom{1\ 1}{0\ 1} \mapsto \gcd(L,N)$), Borel/Jordan blocks leave $\det(U_m - cI_k)$ invariant, Hasse derivatives obey $(\gamma-1)^{j+1}f_L^{[j]}(\gamma) = (-1)^{j+1} + \gamma^{L-j}B_{L,j}(\gamma)$, and $W(x+1)=W(1)W(x) \iff Z_i = Z_0^{2^i}$.
- **Multiplicative $\det$ Decoupling vs. Formal $a$-Degree (`Theorem 2`, `[Proved]`):** Unshifted $\det(U_m) = \prod_{i=0}^{m-1}\det(I_k + a^{2^i}Z_i)$ decouples non-commuting layers, forcing $r_{p,o} \mid |\lambda|_{\mathbb{F}_{p^f}^\times}$ ($f \le k$). Shifted $\det(U_m - C)$ reaches formal $a$-degree $k(2^m - 1 + mD)$, whereas $a^{2^i}$-free ABPs have degree $\le kmD$ (`Pollard–Strassen` $\le \frac{kmD}{p-1}$) and $\mathrm{SL}_2$ squaring (`Williams` $p+1$) stays inside $\Phi_j(p)$ ($j \le k$).
- **Mixing–Subgroup Dichotomy (`Theorem 3`, `[Proved]`):** **(I) Expanding / Ray-Invariant:** One $\mathbb{F}_p^\times$-ray-invariant layer amid $m-1$ adversarial layers bounds $\Pr[\det(U_m-C)\equiv 0\pmod p] \le \frac{k}{p-1}$ ($p\nmid\det C$) and $\Pr[\mathrm{tr}(WU_m)\equiv c_0\pmod p] \le \frac{1}{p-1}$ ($c_0\not\equiv 0$), while quasirandom $\mathrm{SL}_k(\mathbb{F}_p)$ walks mix to $O(k/p)$. **(II) Subgroup:** $|\mathrm{GL}_k(\mathbb{F}_p)| = p^{k(k-1)/2}\prod_{j=1}^k\Phi_j(p)^{\lfloor k/j\rfloor}$, Dickson ($k=2$), and Lie–Kolchin / Larsen–Pink lock proper subgroups to $p^e\prod\Phi_j(p)$ ($j \le k$) smoothness.
- **Verification:** Exact arithmetic checks pass in `verify_matrix_qft.py`.

---

## 1. Main Findings, Theorems & Self-Contained Proofs

Let $N = pq$ ($2 < p < q$ prime), $n = \lceil\log_2 N\rceil$, $R_N := \mathbb{Z}/N\mathbb{Z}$, $K_p := \overline{\mathbb{F}}_p$, $G_k := \mathrm{GL}_k(\mathbb{F}_p)$, $a \in R_N^\times$, and $r_p := |a|_{\mathbb{F}_p^\times} = r_{p,2}r_{p,o}$ ($2 \nmid r_{p,o}$). For $Z_0,\dots,Z_{m-1} \in M_k(R_N)$ ($k,m \ge 1$) and $F_{N,a}(x) = \prod_{i=0}^{m-1}(1+(a^{2^i}-1)x_i)$, set $W(x) := Z_{m-1}^{x_{m-1}}\cdots Z_0^{x_0}$ ($x = \sum_{i=0}^{m-1} x_i 2^i \in [0,2^m)$) and
$$U_m(a; Z_0,\dots,Z_{m-1}) := \sum_{x \in \{0,1\}^m} F_{N,a}(x)\, W(x) = \prod_{i=m-1}^0 \big(I_k + a^{2^i} Z_i\big) \in M_k(R_N) \quad (O(mk^3)\text{ ops}).$$

### Theorem 1 (Jordan–Wedderburn, Borel $\det$-Invariance, Hasse Audit & Carry Rigidity) `[Proved]`

1. **Carry Rigidity:** In any associative unital ring $\mathcal{B}$, $W(x+1) = W(1)W(x)$ on $0 \le x < 2^m-1$ (or $W(x)W(1)$) **iff** $Z_i = Z_0^{2^i}$ $\forall i < m$ (commuting in $\mathbb{Z}[Z_0]$).
2. **Wedderburn–Artin & Unipotent Collapse:** For any associative unital free $R_N$-algebra $\mathcal{B}$ of rank $d \ge 1$ and $\mathcal{B}_p := \mathcal{B}/p\mathcal{B}$, $J(\mathcal{B}_p)^d = 0$ and $\mathcal{B}_p/J(\mathcal{B}_p) \cong \prod_{s=1}^t M_{k_s}(\mathbb{F}_{p^{f_s}})$ ($\sum k_s^2 f_s \le d$). With $k_{\max} := \max_s k_s f_s \le d$ ($=k$ for $M_k(R_N)$), every $g \in \mathcal{B}_p^\times$ has $|g|_{\mathcal{B}_p^\times} = p^e m_{\mathrm{ss}}$ with $m_{\mathrm{ss}} \mid \mathrm{lcm}_{1 \le j \le k_{\max}}(p^j - 1)$ and $0 \le e \le 2\lceil\log_p d\rceil$ ($\le \lceil\log_p k\rceil$ in $G_k$). If $p \nmid L$, $g^L = 1 \iff e = 0$ and $m_{\mathrm{ss}} \mid L$. On $J_\lambda = \lambda I_r + N_r \in \mathrm{GL}_r(K_p)$ ($r \le k < p$), $(J_\lambda^L - I_r)_{1,1+j} = \binom{L}{j}\lambda^{L-j}$ ($1 \le j < r$) vanishes **iff** $p \mid \prod_{u=0}^{j-1}(L-u)$.
3. **Jordan–Hölder & Borel $\det$-Invariance:** *(a)* Commuting $\bar{Z}_i \in M_k(\mathbb{F}_p)$ generate $\mathcal{A}_p$ with composition factors $W_s \cong \mathbb{F}_{p^{f_s}}$ of $\mathbb{F}_p^k$ ($\sum_{s=1}^t f_s = k$) and $\det_{\mathbb{F}_p}(M) = \prod_{s=1}^t N_{\mathbb{F}_{p^{f_s}}/\mathbb{F}_p}(\bar{M}_s)$ ($\forall M \in \mathcal{A}_p$). *(b)* If $P^{-1}\bar{Z}_i P \in B_k(K_p)$ has diagonal $(\lambda_{i,1},\dots,\lambda_{i,k})$, $\det_{\mathbb{F}_p}(U_m - c I_k) = \prod_{j=1}^k(\prod_{i=0}^{m-1}(1+a^{2^i}\lambda_{i,j}) - c)$ ($\forall c \in \mathbb{F}_p$); at $Z_i = Z^{2^i}, c=0$, $\det(\Sigma_m(a,Z)) \equiv 0 \pmod p \iff \exists$ eigenvalue $\lambda \in \mathbb{F}_{p^f}^\times$ ($f \le k$) of $\bar{Z}$ with $|a\lambda|_{\mathbb{F}_{p^f}^\times} = 2^s$ ($1 \le s \le m$).
4. **Hasse Audit:** For $f_L(T) = \sum_{x=0}^{L-1} T^x$ ($L \ge k, r \le k < p$), $f_L(a J_\lambda) = \sum_{j=0}^{r-1} a^j f_L^{[j]}(a\lambda) N_r^j$, with $f_L^{[j]}(1) = \binom{L}{j+1}$ ($=0 \iff p \mid \prod_{u=0}^j(L-u)$) and, for $\gamma \in K_p \setminus \{1\}$, $(\gamma-1)^{j+1}f_L^{[j]}(\gamma) = (-1)^{j+1} + \gamma^{L-j} B_{L,j}(\gamma)$ where $B_{L,j}(T) := \sum_{u=0}^j (-1)^{j-u}\binom{L}{u}T^{j-u}(T-1)^u$ ($\deg_T B_{L,j} \le j$, $[T^j]B_{L,j} = \binom{L-1}{j}$). If $p \nmid \prod_{u=1}^j(L-u)$, $f_L^{[j]}(\gamma) = 0$ has $\le j\frac{p^f-1}{\gcd(L-j, p^f-1)}$ roots in $\mathbb{F}_{p^f}^\times \setminus \{1\}$ ($\le j$ at $L \equiv j \pmod{p^f-1}$).

**Proof:**
**(1)** $W(1)=Z_0$; inductively $W(2^i-1) = Z_0^{2^i-1}$, so $Z_i = W((2^i-1)+1) = W(1)W(2^i-1) = Z_0^{2^i}$ (likewise for $W(x)W(1)$).
**(2)** $\dim_{\mathbb{F}_p}\mathcal{B}_p = d \implies J(\mathcal{B}_p)^d = 0$, and Wedderburn–Artin + Wedderburn's Little Theorem yield $\mathcal{B}_p/J(\mathcal{B}_p) \cong \prod_s M_{k_s}(\mathbb{F}_{p^{f_s}})$. For $y \in J(\mathcal{B}_p)$, $(1+y)^{p^{\lceil\log_p d\rceil}} = 1+y^{p^{\lceil\log_p d\rceil}} = 1$. In $\mathrm{GL}_{k_s}(\mathbb{F}_{p^{f_s}})$, Jordan decomposition $g_s = g_{s,\mathrm{ss}}g_{s,\mathrm{u}}$ obeys $(g_{s,\mathrm{u}}-I)^{k_s}=0 \implies g_{s,\mathrm{u}}^{p^{\lceil\log_p k_s\rceil}}=I$, and roots of $\chi_{g_s} \in \mathbb{F}_{p^{f_s}}[T]$ ($\deg k_s$) lie in $\mathbb{F}_{p^{f_s r}}^\times$ ($1 \le r \le k_s, f_s r \le k_{\max}$); lifting across $1+J(\mathcal{B}_p)$ adds $\le \lceil\log_p d\rceil$ to $v_p(|g|)$. If $p \nmid L$, $g^L=1 \implies e=0$ and $m_{\mathrm{ss}} \mid L$. For $j < r \le k < p$, $j! \in \mathbb{F}_p^\times \implies (\binom{L}{j}\lambda^{L-j}=0 \iff p \mid \prod_{u=0}^{j-1}(L-u))$.
**(3)** *(a)* Simple $\mathcal{A}_p$-quotients $W_s$ of $\mathbb{F}_p^k$ satisfy $\mathcal{A}_p/\mathrm{Ann}(W_s) \cong \mathbb{F}_{p^{f_s}}$ ($f_s = \dim_{\mathbb{F}_p} W_s$, $\sum f_s = k$), giving $\det_{\mathbb{F}_p}(M) = \prod_s N_{\mathbb{F}_{p^{f_s}}/\mathbb{F}_p}(\bar{M}_s)$. *(b)* Diagonal projection on $B_k(K_p)$ is a ring homomorphism; at $Z_i = Z^{2^i}, c=0$, apply `16` Thm 1(2).
**(4)** Summing $(aJ_\lambda)^x = \sum_{j=0}^{r-1}\binom{x}{j}(a\lambda)^{x-j}a^j N_r^j$ gives $f_L^{[j]}(1) = \binom{L}{j+1}$. For $\gamma \neq 1$, Hasse's Leibniz rule on $(T^L-1)(T-1)^{-1}$ gives $(\gamma-1)^{j+1}f_L^{[j]}(\gamma) = (\gamma^L-1)(-1)^j + \sum_{u=1}^j \binom{L}{u}\gamma^{L-u}(-1)^{j-u}(\gamma-1)^u = (-1)^{j+1} + \gamma^{L-j}B_{L,j}(\gamma)$, with $[T^j]B_{L,j} = \sum_{u=0}^j(-1)^{j-u}\binom{L}{u} = [z^j](1+z)^{L-1} = \binom{L-1}{j}$. If $p \nmid \prod_{u=1}^j(L-u)$, $\binom{L-1}{j} \not\equiv 0 \pmod p$, leaving $\le j$ roots per value of $\gamma^{L-j}$. $\blacksquare$

---

### Theorem 2 (Multiplicative $\det$ Decoupling, Formal $a$-Degree & ABP/Lucas Bounds) `[Proved]`

Let $Z_i(a) \in M_k(R_N[a])$ ($\deg_a Z_i \le D$) and $U_m(a) := \prod_{i=m-1}^0 (I_k + a^{2^i} Z_i(a))$.
1. **Unshifted $\det$ Decoupling:** $\det_{R_N}(U_m(a)) = \prod_{i=0}^{m-1}\det_{R_N}(I_k + a^{2^i}Z_i(a))$. At $D=0$, $\det(U_m) \equiv 0 \pmod p$ **iff** $\exists i < m$ and an eigenvalue $\lambda \in \mathbb{F}_{p^f}^\times$ ($f \le k$) of $\bar{Z}_i$ with $a^{2^i}\lambda = -1$, forcing $\lambda_o = (a_o^{-1})^{2^i}$ in $H_o$ and **$r_{p,o} \mid |\lambda|_{\mathbb{F}_{p^f}^\times}$**.
2. **Degree & Lucas Bounds:** *(a)* $\deg_a(U_m) \le 2^m - 1 + mD$ and $\deg_a(\det(U_m - C(a))) \le k\max(2^m - 1 + mD, \deg_a C)$ (tight $2^m-1$ at $k=1, D=0, Z_i=1$). *(b)* For $a^{2^i}$-free $V_m(a) = \prod_{i=m-1}^0 M_i(a)$ ($\deg_a M_i \le D, \deg_a C \le mD$), $P(a) := \det(V_m(a)-C(a))$ has $\deg_a P \le kmD$; if $P \not\equiv 0 \pmod p$, $\Pr_{a \leftarrow R_N^\times}[P(a)\equiv 0\pmod p] \le \frac{kmD}{p-1}$. *(c)* For $X_0 = \binom{P\ -1}{1\ \ \,0} \in \mathrm{SL}_2(R_N)$, $\mathrm{tr}(X_0^{2^i}) = V_{2^i}(P,1) = 2T_{2^i}(P/2)$ has eigenvalues $\alpha, \alpha^{-1} \in \mathbb{F}_{p^2}^\times$ of order dividing $p - (\frac{P^2-4}{p}) \in \{\Phi_1(p), \Phi_2(p)\}$.

**Proof:** **(1)** $\det$ is multiplicative over $R_N[a]$. At $D=0$, $\chi_{\bar{Z}_i}(-a^{-2^i})=0$ gives $\lambda \in \mathbb{F}_{p^f}^\times$ ($f \le k$) with $a_o^{2^i}\lambda_o = (-1)_o = 1$; $\gcd(2^i,|H_o|)=1 \implies |\lambda_o|_{H_o} = |a_o|_{H_o} = r_{p,o}$. **(2)** *(a)* Degrees sum to $\sum_{i=0}^{m-1}(2^i+D) = 2^m-1+mD$. *(b)* $a \bmod p$ is uniform on $\mathbb{F}_p^\times$ by CRT. *(c)* $\chi_{X_0}(T) = T^2-PT+1$ gives $\alpha^{p-1}=1$ if $(\frac{P^2-4}{p})=1$ and $\alpha^p = \alpha^{-1} \implies \alpha^{p+1}=1$ if $-1$. $\blacksquare$

---

### Theorem 3 (Complete Mixing–Subgroup Dichotomy Over $M_k(R_N)$) `[Proved]`

Let $M_i := I_k + a^{2^i}Z_i \in M_k(R_N)$, $U_m := M_{m-1}\cdots M_0$, $S_2 := \mathrm{SL}_2(\mathbb{F}_p)$, and $\gamma_{k,p} := \frac{|G_k|}{p^{k^2}} = \prod_{j=1}^k(1-p^{-j}) > 1 - \frac{1}{p-1}$.
1. **Ray-Invariant & Quasirandom Mixing ($O(k/p)$ Ceiling):**
   - *(a) Ray-Slicing:* If for **one** $i_* < m$, $M_{i_*} \bmod p \mid (M_i \bmod p)_{i\neq i_*}$ is $\mathbb{F}_p^\times$-ray-invariant (e.g. $Z_{i_*} \leftarrow M_k(R_N)$ uniform), then for **arbitrary adversarial** $(Z_i)_{i\neq i_*}$, $p \nmid \det(C)$, $W \in M_k(R_N)$, and $c_0 \not\equiv 0 \pmod p$: $\Pr[\det(U_m - C) \equiv 0 \pmod p] \le \frac{k}{p-1}$ and $\Pr[\mathrm{tr}(W U_m) \equiv c_0 \pmod p] \le \frac{1}{p-1}$.
   - *(b) Haar Law:* For i.i.d. uniform $Z_i \leftarrow M_k(R_N)$, $\Pr[U_m \bmod p \in G_k] = \gamma_{k,p}^m > 1 - \frac{m}{p-1}$, $U_m \bmod p \mid \{G_k\}$ is **Haar-uniform**, and any degree-$D_0$ polynomial $Q \not\equiv 0 \pmod p$ obeys $\Pr[Q(U_m) \equiv 0 \pmod p] \le (1 - \gamma_{k,p}^m) + \gamma_{k,p}^{m-1}\frac{D_0}{p} < \frac{m}{p-1} + \frac{D_0}{p}$.
   - *(c) Quasirandom Mixing & $S_2$ Fibers:* On any finite $G$ with minimal nontrivial irrep degree $d_{\min}$ ($\frac{p-1}{2}$ for $S_2, p \ge 5$), independent $\nu_1,\dots,\nu_s$ obey $\|\nu_1*\dots*\nu_s - U_G\|_{\mathrm{TV}} \le \frac{1}{2}(\prod_{t=1}^{s-1}\sqrt{\frac{|G|\|\nu_t\|_2^2}{d_{\min}}})\sqrt{|G|\|\nu_s\|_2^2 - 1}$. On $U \leftarrow S_2$, $\Pr[\det(U-I_2)=0] = \frac{p}{p^2-1}$, $\Pr[U_{0,1}=0] = \frac{1}{p+1}$, and $\Pr[\mathrm{tr}(U)=t_0] \in \{\frac{1}{p+1}, \frac{p}{p^2-1}, \frac{1}{p-1}\}$.
2. **Affine Subgroup Barrier:** Every $\Gamma_p \le G_k$ satisfies $|\Gamma_p| \mid p^{k(k-1)/2}\prod_{j=1}^k \Phi_j(p)^{\lfloor k/j\rfloor}$. For $k=2$ and $\Gamma_p \not\supseteq S_2$, every $g \in \Gamma_p$ satisfies $|g| \mid p(p-1)$ (Borel), $2(p^2-1)$ (Cartan), or $60(p-1)$ ($A_4,S_4,A_5$). `[Proved via Larsen–Pink]` For general $k$, $\Gamma_p$ has $1 \trianglelefteq U \trianglelefteq TU \trianglelefteq STU \trianglelefteq \Gamma_p$ ($[\Gamma_p:STU] \le J(k)$, $p$-group $U$, $\exp(T) \mid \mathrm{lcm}_{f \le k}(p^f-1)$, Lie-type $S$): either $S=1$ ($\Phi_j(p)$-smoothness, $j \le k$) or $S \neq 1$ ($2^{-\Omega(n)}$ mixing).

**Proof:**
**(1a)** $a^{2^{i_*}} \in \mathbb{F}_p^\times$ makes $M_{i_*} \bmod p$ uniform on $M_k(\mathbb{F}_p)$, giving $U_m \bmod p \mid (M_i)_{i\neq i_*} \stackrel{d}{=} \lambda U_0$ ($\lambda \leftarrow \mathbb{F}_p^\times$ independent of $U_0$). Since $g(t) := \det(t U_0 - \bar{C})$ has $\deg g \le k$ and $g(0) = (-1)^k\det(\bar{C}) \neq 0$, it has $\le k$ roots in $\mathbb{F}_p^\times$ ($\le 1$ root for $t\,\mathrm{tr}(\bar{W}U_0) - \bar{c}_0$).
**(1b)** $\prod_{j=1}^k(1-p^{-j}) > 1 - \sum_{j\ge 1}p^{-j} = 1 - \frac{1}{p-1}$. Bi-invariance gives $\Pr[G_k] = \gamma_{k,p}^m$ and Haar uniformity; Schwartz–Zippel bounds $|\{U \in G_k : \bar{Q}(U)=0\}| \le D_0 p^{k^2-1}$, contributing $\gamma_{k,p}^{m-1}\frac{D_0}{p}$.
**(1c)** Plancherel on $\nu_t - U_G$ gives $d_{\min}\|\hat{\nu}_t(\rho)\|_{\mathrm{op}}^2 \le d_\rho\|\hat{\nu}_t(\rho)\|_{\mathrm{HS}}^2 \le |G|(\|\nu_t\|_2^2 - \frac{1}{|G|})$ ($\rho \neq 1_{\mathrm{triv}}$); submultiplicativity and $\|\mu - U_G\|_{\mathrm{TV}} \le \frac{\sqrt{|G|}}{2}\|\mu - U_G\|_2$ give the TV bound. In $S_2$ ($|S_2| = p(p^2-1)$), $U_{0,1}=0$ gives $p(p-1)$ matrices $\binom{x\ \ 0}{z\ x^{-1}}$; $\mathrm{tr}(U)=t_0 \iff yz = x(t_0-x)-1$ gives $2p-1$ pairs $(y,z)$ when $x(t_0-x)=1$ ($0,1,2$ roots) and $p-1$ otherwise, totaling $p(p-1), p^2,$ or $p(p+1)$ ($p^2$ at $t_0=2$ for $\det(U-I_2)=2-\mathrm{tr}(U)=0$).
**(2)** $|G_k| = \prod_{j=0}^{k-1}(p^k-p^j) = p^{k(k-1)/2}\prod_{j=1}^k\Phi_j(p)^{\lfloor k/j\rfloor}$. For $k=2$, $\bar{\Gamma}_p \le \mathrm{PGL}_2(\mathbb{F}_p)$ without $\mathrm{PSL}_2(\mathbb{F}_p)$ either fixes a unique Sylow-$p$ line (Borel, $|g| \mid p(p-1)$) or has $p \nmid |\bar{\Gamma}_p|$, giving Cartan normalizer ($g^2 \in T \implies |g| \mid 2(p^2-1)$) or $\{A_4,S_4,A_5\}$ ($g^{60} \in \mathbb{F}_p^\times I_2 \implies |g| \mid 60(p-1)$) by Dickson's theorem; general $k$ follows from Larsen–Pink (2011) and Theorem 1. $\blacksquare$

---

## 2. Exact Axiom Usage & Needed Assumptions

- **Unconditional `[Proved]`:** Zero unproved conjectures (`T4`, GRH, `PACC + PGC` unused); only Theorem 3(2) at general $k$ cites Larsen–Pink (2011). **`AXIOMS.md`:** `T12`, `T27.5` (`16` Thms 1–3), `N1`.

---

## 3. Exact Bottleneck / Surviving Frontier

- **Affine Contraction Route Sealed:** All commutative and non-commutative affine $R_N$-contractions ($A, M_k(R_N), R_N[H]$, width-$k$ ABPs) have rigid Chevalley–Wedderburn counts $p^C\prod_{j\le k}\Phi_j(p)^{e_j}$ (zero Frobenius trace shift), while breaking carry rigidity (`Thm 1(1)`) via non-commuting layers triggers ray/$\mathrm{SL}_k$ mixing to $O(k/p)$ (`Thm 3(1)`). Surviving `BPP` routes must exit $R_N$-contractions via **(A)** unreduced multi-base products $\prod_{j=1}^d b_j^{x_j} \in \mathbb{Z}$ (`N1`, `12`, `17`) or **(B)** threshold/rational decoding of sign-rank-$1$ $C(x) = \mathbf{1}[\alpha(x)/p + \beta(x)/q > 1]$ / `FH_2` fiber counting (`13`, `16`).

---

## 4. Red-Team Self-Check

- **Relativization (`T6`) & Totality (`T12`):** White-box $R_N$-algebra proofs on total `Factoring` (`TFNP ∩ FBQP`); zero illegal `PromiseBQP` queries.
- **Edge Cases (`verify_matrix_qft.py`):** Unshifted $\det(U_m)$ hits $0\bmod p$ w.p. $\approx m/p$ vs. $\le \frac{k}{p-1}$ for $\det(U_m-I_k)$; Hasse resonance $p=179, m=12, j=2$ ($2^{12}\equiv 2\pmod{178}, 158\pmod{179}$) keeps $\deg B_{L,2}=2$ ($1 \le 2$ roots); cyclotomic-rough $N=563\times 653$ defeats $47/47$ $\mathrm{SL}_2$ Lucas bases at $B=40$.

---

## 5. External Theorems Cited

1. **Wedderburn (1905) & Artin (1927):** Semisimple Artinian decomposition and commutativity of finite division rings.
2. **Dickson (1901):** Subgroup classification of $\mathrm{PSL}_2(\mathbb{F}_p)$ / $\mathrm{PGL}_2(\mathbb{F}_p)$.
3. **Frobenius (1896), Babai–Nikolov–Pyber (2008), Gowers (2008), Bourgain–Gamburd (2008):** $d_{\min}(S_2) = \frac{p-1}{2}$ ($p \ge 5$) and quasirandom/expander mixing.
4. **Lie–Kolchin (1948) & Larsen–Pink (*JAMS* 2011):** Solvable triangularizability and bounded-index series $1 \trianglelefteq U \trianglelefteq TU \trianglelefteq STU \trianglelefteq \Gamma \le \mathrm{GL}_k(K_p)$.

---

## 6. Recommended Next Dispatches

1. **Characteristic-$0$ Transfer Matrices (`13`, `16`):** Test positive real/Padé transfer operators over $\mathbb{R}$ for MSB-to-LSB carry transitions in `13`'s Shor fiber counting without $R_N$ mixing collapse.
2. **White-Box Metabelian `FH_2` (`01`, `13`):** Test whether solvable non-abelian HSPs of known order $p^3$ (Heisenberg $\mathbb{Z}_p^2 \rtimes \mathbb{Z}_p$) admit `BPP` Fourier heavy-subspace sampling without CRT carry blindness.
