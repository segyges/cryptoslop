# Branch 12 — Regev–Pilatte Relation Lattices (`N1`), `Mult-SIS` Blinding, and Exact `BPP` Primitives for `Factoring`

## Executive Verdict: `SHARPENED REDUCTION`

- **Four-Way `FZPP` Equivalence (`Theorem 1.1`, `[Proved]`):** At $d = \lceil\log_2 N\rceil + 1 = n + 1$, Pigeonhole places $z \in \mathcal{L}(b;N)\cap(\{-1,0,1\}^d\setminus\{0\})$ in $\mathsf{PPP}$, while `Factoring` $\in \mathsf{FBPP}$ (equiv. $\mathsf{FZPP}$ via `T12`) is unconditionally equivalent (zero GRH) to: (i) **Average-Case `Weak-Mult-SIS`** ($\log_2\|z\|_\infty \le n^{O(1)}$) via $2^n$-power blinding $b_i = r_i^{2^n}\bmod N$ into $S_2(N)$; (ii) **$d$ linearly independent vectors** in $\mathcal{L}(b;N)$ for $b_1 \sim U(\mathbf{Z}_N^\times)$ and arbitrary $b_2,\dots,b_d$; and (iii) **self-randomized noisy dual sampling** on $\mathcal{L}^*(b_0^a;N)/\mathbf{Z}^d$. Independent $d \ge 2$ dual sampling equals `Factoring + DLP`, while `Short-Mult-SIS` ($\|z\|_2 \le n^{O(1)}$ at $d=n+1$) embeds $\mathrm{SIS}_{1,n+1,p-1,\beta}$ even for prime $p$ with free `DLP`.
- **Coset-Quotient LLL Recovery (`Theorem 1.2`, `[Proved]`):** Given $m = 2n$ noisy samples of $\mathcal{L}^*(b;N)/\mathbf{Z}^d$ ($\|\eta^{(j)}\|_2 \le 2^{-(1.5n+d/2+O(\log n))}$), LLL on $\Lambda_S \subset \mathbf{Q}^{d+m}$ recovers $z \in \mathcal{L}\setminus\{0\}$ w.p. $> 1 - 2^{-n}$ by union-bounding over $|(\mathbf{Z}^d/\mathcal{L})\setminus\{0\}| < 2^n$ cosets, using Minkowski's $\lambda_1(\mathcal{L}) < 2\sqrt{n+1}$ at $d=n+1$ without `N1`.
- **Binary-Cube `FH_2` Dichotomy (`Theorem 1.3`, `[Proved]`):** On $\{0,1\}^d$, $\widehat{P_b}(S) = 2^{-|S|}|\{z \in \mathcal{L}(b;N)\cap\{-1,0,1\}^d:\mathrm{supp}(z)=S\}|$. For $b \sim U((\mathbf{Z}_N^\times)^{n+1})$, $\mathbf{E}_b[\mathrm{TV}(P_b, U_{\mathbf{F}_2^{n+1}})] = O((\sqrt{3}/2)^n)$ **even quantumly**; on dyadic pairs $c = (b_0^{2^\ell}, b_0^{2^\ell+2^m})\bmod N$ ($D=\Theta(n^3)$), fold-free $S^1$ unwrapping makes 1-shot `SampBPP` of $P_c$ equivalent to `Factoring ∈ FZPP`.
- **Sieving, Log-Lift, & `L3` Walls (`Theorem 1.4`, `[Proved]`):** At $d = (\ln N)^C$ ($C>1$), $\Psi(N^\alpha,p_d)/N^\alpha \le N^{-\alpha/C+o(1)}$ (`N2` needs $d=L_N[1/3]$); real/$N$-adic/CRT logs hit $f(x)=\prod b_i^{x_i}-k(x)N$; and Leftover Hashing makes $\prod_{i=1}^{3n}b_i^{e_i}\bmod N$ $2^{-n}$-uniform on $\mathbf{Z}_N^\times$ (blocking `L3`) and identical to `QRP` on $QR_N \subsetneq J_N^+$.

---

## 1. Main Findings, Theorems & Self-Contained Proofs

Let $N = \prod_{j=1}^\omega p_j^{e_j} \ge 3$ ($\omega \ge 2$ odd primes, $n := \lceil\log_2 N\rceil$; even $N$ and $p^e$ factor in $\mathsf{P}$ via `T12`), $\mathbf{Z}_N^\times := (\mathbf{Z}/N\mathbf{Z})^\times$. For $b \in (\mathbf{Z}_N^\times)^d$, set $\Phi_b(z) := \prod_{i=1}^d b_i^{z_i}\bmod N$, $G_b := \langle b_1,\dots,b_d\rangle$, and $\mathcal{L}(b;N) := \ker\Phi_b \subseteq \mathbf{Z}^d$ ($\det\mathcal{L} = [\mathbf{Z}^d:\mathcal{L}] = |G_b| \le \varphi(N) < 2^n$). Set $S_2 := \{g \in \mathbf{Z}_N^\times : g^{2^n} \equiv 1\}$ and $H_{\mathrm{odd}} := \{r^{2^n}\bmod N : r \in \mathbf{Z}_N^\times\}$. Since $v_2(\varphi(p_j^{e_j})) < n$, $\mathbf{Z}_N^\times = S_2 \times H_{\mathrm{odd}}$ with $|H_{\mathrm{odd}}|$ **odd**, and $r = sh \sim U(\mathbf{Z}_N^\times)$ yields independent $(s,h) \sim U(S_2)\times U(H_{\mathrm{odd}})$ with $r^{2^n} = h^{2^n} \sim U(H_{\mathrm{odd}})$.

### 1.1 Four-Way Equivalence of `Factoring ∈ FBPP` and `Mult-SIS` Separation

**Lemma 1.1 (`[Proved]` — Maximal Subgroups & Adversarial Order-Multiple Splitting).**
*(1) Any finite abelian group $A$ has $\le |A|-1$ maximal subgroups; for $d \ge n+k$, $\Pr_{b \sim U((\mathbf{Z}_N^\times)^d)}[G_b \neq \mathbf{Z}_N^\times] < 2^{-k}$. (2) For $a \sim U(\mathbf{Z}_N^\times)$ and **any** $M(a) \in \mathbf{Z}\setminus\{0\}$ with $\mathrm{ord}_N(a)\mid M(a)$ ($\log_2|M(a)| \le n^{O(1)}$), writing $|M(a)| = 2^s u$ ($u$ odd) and squaring $a^u,\dots,a^{2^s u}\equiv 1$ yields $\gcd(a^{2^{t-1}u}-1,N)\in(1,N)$ in $\mathsf{P}$ w.p. $\ge 1-2^{-(\omega-1)} \ge 1/2$ over $a$ (and likewise for $g \sim U(S_2)$ with $M=2^n$).*

*Proof.* (1) Maximal $M \lneq A$ biject with prime-order subgroups $M^\perp \le \widehat{A}$, which intersect in $\{1\}$, giving $\le |\widehat{A}\setminus\{1\}| = |A|-1 < 2^n$ and union bound $< 2^{n-d} \le 2^{-k}$. (2) In $\mathbf{Z}_N^\times \cong \prod_{j=1}^\omega C_j$ ($|C_j|=2^{r_j}m_j$, $r_j\ge 1$, $m_j$ odd), write $\mathrm{ord}_{C_j}(a_j)=2^{t_j}w_j$ ($w_j$ odd). Since $\mathrm{ord}_N(a)\mid 2^s u$ and $u$ is odd, $w_j\mid u$ and $\gcd(u,2^{t_j})=1$, so $\mathrm{ord}_{C_j}(a_j^u)=2^{t_j}$ **independently of $M(a)$**. Whenever $t:=\max_j t_j \ge 1$ and not all $t_j$ agree, $y := a^{2^{t-1}u}\bmod N$ obeys $y^2\equiv 1$ and $y \not\equiv \pm 1 \pmod N$, giving $\gcd(y-1,N)\in(1,N)$. For $r_{\min}:=\min_j r_j\ge 1$, $\Pr[\text{fail}] = \prod_j 2^{-r_j} + \sum_{k=1}^{r_{\min}}\prod_j 2^{k-1-r_j} \le 2^{-(\omega-1)} \le 1/2$; on $S_2$, $w_j=1$. $\blacksquare$

**Theorem 1.1 (`[Proved]` — Four-Way `FZPP` Equivalence & `Short-Mult-SIS` Separation).**
*The following are unconditionally equivalent:*
1. **`Factoring ∈ FBPP` (equiv. `FZPP`):** *Every $N \ge 2$ factors completely in expected time $n^{O(1)}$.*
2. **`Weak-Mult-SIS` ($d = n+1$):** *For $|H_{\mathrm{odd}}| > 1$ and $b \sim U(H_{\mathrm{odd}}^{n+1})$, a $\mathsf{BPP}$ solver outputs $z \in \mathcal{L}(b;N)\setminus\{0\}$ ($\log_2\|z\|_\infty \le n^{O(1)}$) w.p. $\ge n^{-c}$.*
3. **Sublattice Determinant:** *For $d = n^{O(1)}$, arbitrary $b_2,\dots,b_d \in \mathbf{Z}_N^\times$, and $b_1 \sim U(\mathbf{Z}_N^\times)$, a $\mathsf{BPP}$ solver outputs $d$ linearly independent $z^{(1)},\dots,z^{(d)} \in \mathcal{L}(b;N)$ ($\log_2\|z^{(i)}\|_\infty \le n^{O(1)}$) w.p. $\ge n^{-c}$.*
4. **Self-Randomized Dual Sampling ($d = n^{O(1)}$):** *For $b_0 \sim U(H_{\mathrm{odd}})$, $Q := 2^{d(2n+d)}$, $a \sim U(\mathbf{Z}_Q^d)$, and $b_i := b_0^{a_i}\bmod N$, a $\mathsf{BPP}$ sampler outputs $m = 2n$ points $\tilde{y}^{(j)} \equiv v^{(j)} + \eta^{(j)} \pmod{\mathbf{Z}^d}$ w.p. $\ge n^{-c}$, with $v^{(j)} \sim U(\mathcal{L}^*(b;N)/\mathbf{Z}^d)$ i.i.d. and $\|\eta^{(j)}\|_2 \le 2^{-(1.5n+d/2+\log_2 n+8)}$.*

*Addenda: (a) Dual sampling for **independent** $b_i \sim U(\mathbf{Z}_N^\times)$ ($d \ge 2$) is $\mathsf{FZPP}$-equivalent to `Factoring` $\wedge$ $\mathbf{F}_p^\times$-`DLP` $\in \mathsf{FBPP}$; (b) `Short-Mult-SIS` ($\|z\|_2 \le \beta = n^{O(1)}$ at $d=n+1$), though in $\mathsf{PPP}$, embeds $\mathrm{SIS}_{1,n+1,p-1,\beta}$ for prime $p$ via $b_i = g^{a_i}\bmod p$.*

*Proof.* Splitting w.p. $\ge n^{-c}$ upgrades to $\mathsf{FZPP}$ via recursion + AKS (`T12`).
- **(1 $\implies$ 2,3,4):** Factoring $N$ gives $\varphi(N)$, yielding $(\varphi(N),0,\dots,0)$ for (2) and $\varphi(N)I_d$ for (3). Recursively factoring $\varphi(N)$ yields $r := \mathrm{ord}_N(b_0)$, sampling $\mathcal{L}^*(b;N)/\mathbf{Z}^d = \{\frac{s}{r}a\bmod\mathbf{Z}^d : s \in \mathbf{Z}_r\}$ exactly ($\eta=0$).
- **(2 $\implies$ 1):** Draw $r_i \sim U(\{1,\dots,N-1\})$ i.i.d. ($\gcd > 1 \implies$ split) and set $b_i := r_i^{2^n}\bmod N$. If $b_{i_0}=1$ (certain if $|H_{\mathrm{odd}}|=1$), $r_{i_0}\mid(b_{i_0}=1) \sim U(S_2)$ splits $N$ w.p. $\ge 1/2$ by Lemma 1.1(2). Else get $z \in \mathcal{L}(b;N)\setminus\{0\}$, write $z = 2^k w$ ($w_{i^*}$ **odd**), and set $g := \prod r_i^{w_i}\bmod N$. Since $|H_{\mathrm{odd}}|$ is odd, $(\prod b_i^{w_i})^{2^k}\equiv 1 \implies \prod b_i^{w_i}\equiv 1 \implies g \in S_2$. Under $r_i = s_i h_i$, conditioning on $b$ fixes $(h_i), w$ while $(s_i) \sim U(S_2^{n+1})$ stays independent; odd $w_{i^*}$ bijects $S_2$, so $g = \prod s_i^{w_i} \sim U(S_2)$ splits $N$ w.p. $\ge \frac{1}{2}n^{-c}$.
- **(3 $\implies$ 1):** $|\det Z| = |G_b|\cdot[\mathcal{L}:Z\mathbf{Z}^d] \neq 0$ (`∈ FP`) is a multiple of $\mathrm{ord}_N(b_1)$; apply Lemma 1.1(2).
- **(4 $\implies$ 1):** For $r := \mathrm{ord}_N(b_0) < 2^n$ ($r=1 \implies$ split), Theorem 1.2 ($\lambda_1 \le \min(r,2\sqrt{d})$) gives $z \in \mathcal{L}(b;N)\setminus\{0\}$, so $M := \sum a_i z_i \equiv 0 \pmod r$. Writing $a_i = u_i + r q_i$ ($u_i = a_i\bmod r$), $b$ and $z$ depend only on $(u_i)$, leaving $q_{i^*}$ ($z_{i^*}\neq 0$) uniform over $> 2^{2dn}$ values with $\le 1$ zeroing $M$ in $\mathbf{Z}$; thus $M \neq 0$ w.p. $> 1-2^{-n}$, giving $(M) \in \mathcal{L}(b_0;N)\setminus\{0\}$.
- **(a):** `Factoring + DLP` + $p_j$-adic logs + HNF give $\mathcal{L}^*/\mathbf{Z}^d$; conversely, at $d=2$ on prime $p$, re-randomizing $(g,g^x) \mapsto (g^{\alpha_1}h^{\beta_1}, g^{\alpha_2}h^{\beta_2}) \sim U((\mathbf{F}_p^\times)^2)$ + Theorem 1.2 recovers $x\bmod p-1$ in $O(\log n)$ runs. $\blacksquare$

---

### 1.2 Dual-to-Primal LLL Post-Processing (`N1` Mechanism)

**Theorem 1.2 (`[Proved]` — LLL Recovery via Coset-Quotient Union Bound).**
*For $\mathcal{L} \subseteq \mathbf{Z}^d$ ($[\mathbf{Z}^d:\mathcal{L}] = |G| < 2^n$), set $m := 2n$, $T \ge \lambda_1(\mathcal{L})$ (resp. $\lambda_d(\mathcal{L})$), $B_0 := \lceil\sqrt{2}\cdot 2^{(d+m-1)/2}T\rceil$, $S := 13B_0$, $\delta := (13\sqrt{m}\,B_0)^{-1}$. For $v^{(j)} \sim U(\mathcal{L}^*/\mathbf{Z}^d)$ i.i.d. and $\tilde{y}^{(j)} = v^{(j)} + \eta^{(j)} \in \mathbf{Q}^d$ ($\|\eta^{(j)}\|_2 \le \delta$), LLL ($\delta_{\mathrm{LLL}}=3/4$) on $B_S := \binom{I_d \;\; 0}{S Y^T \; -S I_m}$ outputs $w_1 = B_S\binom{z^{(1)}}{k^{(1)}}$ with $z^{(1)} \in \mathcal{L}\setminus\{0\}$, $\|z^{(1)}\|_2 \le B_0$ (resp. $d$ linearly independent $z^{(i)} \in \mathcal{L}$) w.p. $> 1 - 2^{-n}$. At $d = n+1$, Minkowski gives $T = 2\sqrt{n+1}$ without `N1`.*

*Proof.* By $\mathcal{L}^*/\mathbf{Z}^d \cong \widehat{\mathbf{Z}^d/\mathcal{L}}$, any $c \in (\mathbf{Z}^d/\mathcal{L})\setminus\{0\}$ of order $r_c \ge 2$ has $\langle v,c\rangle\bmod 1 \sim U(\frac{1}{r_c}\mathbf{Z}/\mathbf{Z})$, obeying $\Pr_v[\mathrm{dist}(\langle v,c\rangle,\mathbf{Z}) \ge 1/6] \ge 1/2$ ($\forall r_c \ge 2$). Since $\mathrm{dist}(\langle v^{(j)},z\rangle,\mathbf{Z})$ depends **only on $(z\bmod\mathcal{L})$**, union-bounding over $|G|-1 < 2^n$ cosets gives $\forall z \in \mathbf{Z}^d\setminus\mathcal{L},\,\exists j_z : \mathrm{dist}(\langle v^{(j_z)},z\rangle,\mathbf{Z}) \ge 1/6$ w.p. $> 1 - 2^{n-m} = 1 - 2^{-n}$.
On this event, $z \in \mathcal{L}$ lifts via $k_j := \langle v^{(j)},z\rangle \in \mathbf{Z}$ to $w(z) \in \Lambda_S$ of norm $\le \sqrt{2}\|z\|_2$, so LLL gives $\|w_i\|_2 \le B_0$. If $w = B_S\binom{z}{k} \in \Lambda_S\setminus\{0\}$ has $\|w\|_2 \le B_0$, then $\|z\|_2 \le B_0$ and $|\langle\tilde{y}^{(j)},z\rangle - k_j| \le \frac{1}{13}$: $z=0 \implies \|w\|_2 \ge 13B_0$, while $z \notin \mathcal{L} \implies |\langle\eta^{(j_z)},z\rangle| \le \frac{1}{13} \implies \mathrm{dist}(\langle\tilde{y}^{(j_z)},z\rangle,\mathbf{Z}) \ge \frac{7}{78} > \frac{1}{12} \implies \|w\|_2 > \frac{13}{12}B_0$, contradiction. Finally, $|\langle v^{(j)},z\rangle - k_j| \le \frac{2}{13} < 1 \implies k_j = \langle v^{(j)},z\rangle$, forcing $z^{(1)},\dots,z^{(d)}$ linearly independent. $\blacksquare$

---

### 1.3 Binary-Cube `FH_2` Walsh–Hadamard Dichotomy (`i.i.d.` Attenuation vs. $S^1$ Unwrapping)

On $\{0,1\}^D$ ($c \in G^D$, $G = \mathbf{Z}_N^\times$), `FH_2` coset measurement induces $P_c(u) := 4^{-D}\sum_{\Phi_c(x)=\Phi_c(x')}(-1)^{\langle u,x\oplus x'\rangle}$.

**Theorem 1.3 (`[Proved]` — Binary-Cube `FH_2` Spectrum, Attenuation, & Dyadic Equivalence).**
1. *$\forall c \in G^D, u \in \mathbf{F}_2^D, S \subseteq [D]$: $P_c(u) = \frac{1}{|G|}\sum_{\chi\in\widehat{G}}\prod_{j=1}^D \frac{1+(-1)^{u_j}\mathrm{Re}(\chi(c_j))}{2}$ and $\widehat{P_c}(S) = 2^{-|S|}|\{z \in \mathcal{L}(c;N)\cap\{-1,0,1\}^D : \mathrm{supp}(z)=S\}|$.*
2. *For $b \sim U(G^{n+1})$, $\mathbf{E}_b[\mathrm{TV}(P_b, U_{\mathbf{F}_2^{n+1}})] \le \frac{2^\omega}{\varphi(N)} + \sqrt{\frac{(3/2)^{n+1}-1}{2(\varphi(N)-2^\omega)}} = O((\frac{\sqrt{3}}{2})^n)$.*
3. *For $L := 2n+4$, $K := \lceil 10^4(n+\ln n)\rceil$, and $c(b_0) \in H_{\mathrm{odd}}^D$ ($D=\Theta(n^3)$) holding $K$ copies each of $b_0^{2^\ell}$ and $b_0^{2^\ell+2^m}\bmod N$ ($0 \le \ell,m \le L$), `Factoring` $\in \mathsf{FBPP}$ iff $P_{c(b_0)}$ ($b_0 \sim U(H_{\mathrm{odd}})$) is TV-$\le 1/4$ samplable in $\mathsf{SampBPP}$.*

*Proof.* (1) Expand $\mathbf{1}[\Phi_c(x)=\Phi_c(x')] = \frac{1}{|G|}\sum_\chi \prod_j \chi(c_j)^{x_j-x'_j}$ and $|1\pm\chi(c_j)|^2/4 = \frac{1\pm\mathrm{Re}(\chi(c_j))}{2}$; $\mathbf{E}_u[(-1)^{\sum_{j\in S}u_j}]$ applies character orthogonality to $\prod_{j\in S}\frac{\chi(c_j)+\chi(c_j)^{-1}}{2}$.
(2) Peel $|\widehat{G}[2]|=2^\omega$ in $\ell_1$. For $\chi_1,\chi_2 \notin \widehat{G}[2]$, $\chi_i^2 \neq 1 \implies \mathbf{E}_{b_j}[\mathrm{Re}(\chi_1(b_j))\mathrm{Re}(\chi_2(b_j))] = \frac{1}{2}\mathbf{1}[\chi_2 \in \{\chi_1,\chi_1^{-1}\}]$, giving $\mathbf{E}_b[\widehat{\tilde{P}_b}(S)^2] = \frac{2\cdot 2^{-|S|}}{|G|-2^\omega}$ ($\forall S\neq\emptyset$); apply Cauchy–Schwarz.
(3) ($\Rightarrow$): Compute $r = \mathrm{ord}_N(b_0)$ in $\mathsf{FZPP}$, draw $s \sim U(\mathbf{Z}_r)$, and flip $D$ biased coins. ($\Leftarrow$): Odd $r \ge 3$ and $0 < s < r$ (w.p. $\ge 2/3$) force $\mathrm{dist}(\theta_0, \{0,1/2\}) > 2^{-(n+1)}$ ($\theta_0 := s/r$), so some $\ell_{\mathrm{ref}} \le n+1$ has $|\cos(2\pi 2^{\ell_{\mathrm{ref}}}\theta_0)| \le \frac{1}{\sqrt{2}}$. By Hoeffding, empirical cosine errors are $\le 0.01$ w.p. $> 1-2^{-n}$, giving $|\hat{c}_{\ell_{\mathrm{ref}}}|\le 0.72 \implies |s_{\mathrm{ref}}| > 0.68$. Fixing $\sigma := \mathrm{sign}(\sin(2\pi 2^{\ell_{\mathrm{ref}}}\theta_0))$ via $\hat{s}_{\mathrm{ref}} := +\sqrt{1-\hat{c}_{\ell_{\mathrm{ref}}}^2}$, $\hat{s}_\ell := (\hat{c}_\ell\hat{c}_{\ell_{\mathrm{ref}}}-\hat{c}_{\ell,\ell_{\mathrm{ref}}})/\hat{s}_{\mathrm{ref}}$ has error $< 0.057$, so $\hat{\phi}_\ell := \frac{1}{2\pi}\mathrm{atan2}(\hat{s}_\ell,\hat{c}_\ell)\bmod 1$ is within $< \frac{0.06}{2\pi} < \frac{1}{8}$ of $\phi_\ell := \sigma 2^\ell\theta_0\bmod 1$. Backward on $\mathbf{R}/\mathbf{Z}$, antipodal preimages $\{\frac{\tilde{\phi}_{\ell+1}}{2}, \frac{\tilde{\phi}_{\ell+1}}{2}+\frac{1}{2}\}$ have gap $\frac{1}{2}$ (zero folds; $< \frac{3}{16}$ vs. $> \frac{5}{16}$), halving error to $< \frac{1}{8}2^{-L} < \frac{1}{2r^2}$; continued fractions + $\mathrm{lcm}$ yield $r \in \mathcal{L}(b_0;N)\setminus\{0\}$. $\blacksquare$

---

### 1.4 Classical `BPP` Obstructions: Sieving, Log-Lifts, & `L3` Coset Noise

**Theorem 1.4 (`[Proved]` — Smoothness, Hidden-Quotient, & Leftover-Hash Barriers).**
*(1) At $d = (\ln N)^C$ ($C>1$, $B=p_d$), $\Psi(N^\alpha,B)/N^\alpha \le N^{-\alpha/C+o(1)}$ ($\le N^{-\alpha+o(1)}$ for $C\le 1$), forcing $d = L_N[1/3]$ in `N2`. (2) For $A(z)=\prod b_i^{z_i^+}, B(z)=\prod b_i^{z_i^-}$ ($b_i\ge 2, z \in \mathcal{L}\setminus\{0\}$), either $A=B$ in $\mathbf{Z}$ (zero info on $N$) or $|A-B|\ge N \implies \max(\sum z_i^+\ln b_i, \sum z_i^-\ln b_i) \ge \ln(N+1)$. In $1 \to (1+N\mathbf{Z}/N^2\mathbf{Z}) \to \mathbf{Z}_{N^2}^\times \xrightarrow{\pi} \mathbf{Z}_N^\times \to 1$, projecting into $\ker\pi$ needs a multiple of $\mathrm{ord}_N(b_i)$; mod $q_s$, $\Phi_b(x) = \prod b_i^{x_i} - k(x)N$ injects nonlinear $k(x) = \lfloor\prod b_i^{x_i}/N\rfloor$. (3) For $G \le \mathbf{Z}_N^\times$, $d \ge n+2k$, $b \sim U(G^d)$, $e \sim U(\{0,1\}^d)$, $\mathbf{E}_b[\mathrm{TV}(\Phi_b(e), U_G)] < \frac{1}{2}2^{-k}$: at $d=3n$, $(b,\Phi_b(e))$ is $2^{-n}$-uniform on $\mathbf{Z}_N^\times$ (blocking `L3`) and $2^{-n}$-identical to `QRP` on $QR_N \subsetneq J_N^+$.*

*Proof.* (1) With $X=N^\alpha$, $u=\frac{\ln X}{\ln B}=\frac{\alpha\ln N}{(C+o(1))\ln\ln N}$, $\sigma=1-\frac{\ln u}{\ln B}$, Rankin + Mertens give $\Psi(X,B)/X \le X^{\sigma-1}\prod_{p\le B}(1-p^{-\sigma})^{-1} \le \exp(-u(\ln u - \ln\ln B - O(1))) = N^{-\alpha/C+o(1)}$. (2) $A \neq B \wedge A \equiv B\pmod N \implies \max(A,B) \ge N+1$; $\pi(\tilde{b}^m)=1 \iff \mathrm{ord}_N(b)\mid m$. (3) For $e \neq e' \in \{0,1\}^d$, $\Pr_b[\Phi_b(e)=\Phi_b(e')] = |G|^{-1}$, so $4\mathbf{E}_b[\mathrm{TV}^2] < |G|2^{-d} < 2^{-2k}$. $\blacksquare$

---

## 2. Exact Axiom Usage & Needed Assumptions

- **Unconditional (`AXIOMS.md`):** `T12` (AKS $\in \mathsf{P}$ for $\mathsf{FZPP}$); `L1`, `L3`, `N1`, `N2` as black boxes; `03` Thm 1.3(3) (`PPP` `SIS`). Zero GRH, zero `T4`, and zero unproved assumptions.

---

## 3. Exact Bottleneck / Surviving Frontier

Even under unbounded `CQ-Meta` (`BPP` $\implies$ `FZPP` via `T12`), `Factoring ∈ BPP` equals **two equivalent frontiers**: (1) **Primal (`Weak-Mult-SIS`):** finding any $n^{O(1)}$-bit $z \in \mathcal{L}(b;N)\setminus\{0\}$ on $H_{\mathrm{odd}}^{n+1}$ past smooth/log walls; or (2) **Dual/`FH_2`:** 1-shot sampling of $P_{c(b_0)}$, where quantum coset collapse shares one $\chi \sim U(\widehat{\langle b_0\rangle})$ across $D = \Theta(n^3)$ bits while classical queries reveal one point $(x,\Phi_c(x))$.

---

## 4. Red-Team Self-Check

- **Relativization (`T6`) & Verification (`verify_regev_lattice_factoring.py`):** Non-relativizing $\mathbf{Z}/N\mathbf{Z}$ zero-divisors, AKS, and $S_2\times H_{\mathrm{odd}}$; total (`T12`), zero `PH` collapse (`T25.1`). Exact `Fraction` checks passed on $N \in \{15,51,85,255\}$ ($H_{\mathrm{odd}}=\{1\}$), $N=697$ ($z=8w$), LLL on $B_S$, all $2^d$ Walsh identities, and $S^1$ unwrapping at $2493/9973$ near $1/4$.

---

## 5. External Theorems Cited

1. **Lenstra–Lenstra–Lovász (1982); Minkowski (1896):** $\|w_i\|_2 \le 2^{(D-1)/2}\lambda_i(\Lambda)$ (`∈ P`) and $\lambda_1(\Lambda) \le \sqrt{d}(\det\Lambda)^{1/d}$.
2. **Miller (1976); Rabin (1979); Impagliazzo–Levin–Luby (1989); Mertens (1874):** Re-proved in Lemma 1.1(2) and Theorem 1.4(3), plus $\sum_{p\le B}p^{-1} = \ln\ln B + O(1)$.

---

## 6. Recommended Next Dispatches

1. **Low-Degree Walsh Indistinguishability on $P_{c(b_0)}$ (Branch `13`):** Test via Theorem 1.3(1) if degree-$O(1)$ marginals match the $r=\infty$ Archimedean limit whenever $\prod_{\ell=1}^k c_{j_\ell} < N$.
2. **Quotient Degree of $k(x) = \lfloor\prod b_i^{x_i}/N\rfloor$ (Branch `16`):** Audit algebraic complexity of $k(x)$ over $\{0,1\}^{n+1}$ against `VP-PIT` (`P1`).
3. **Master `Abelian-HSP` Reduction (Branch `15`):** Pair Theorem 1.2 ($m = 2\log_2|G|$ dual samples) with `07` to reduce arbitrary-degree `PIP`/`UnitGroup` and `Ideal-SVP` to `Abelian-HSP ∈ FBPP`.
