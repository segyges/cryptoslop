# Branch 13 — White-Box `FH_2`, Collision Equivalence, the Spectral-$L_1$ Paradox, and Subspace-Oracle `BPP`

## Executive Verdict: `SHARPENED REDUCTION`

- **Sign-Free Boolean `FH_2` (`[Proved]`, Thm 1.1):** Any $r$-periodic / `Abelian-HSP` circuit (`Factoring`, `DLP`) compiles in `P` to sign-free ($g \equiv 0$) Boolean `FH_2` ($H^{\otimes M} \to U_F \to H^{\otimes M}$) via weights $\{2^i, 2^i+2^k\}$, recovering $\pm j/r \bmod 1$ within $< 0.02\cdot 2^{-(n-1)}$ in **one shot**.
- **Collision Equivalence (`[Proved]`, Thm 1.2):** Off-diagonal pairs $x \neq x' \in S_{y_0}$ carry 100% of `FH_2` QFT bias. `BPP` simulation of $P_{y_0}(\xi)$ is **`BPP`-equivalent** to finding a collision $x \neq x'$ ($f(x)=f(x')$)—on $G = \prod_{j=1}^d \mathbb{Z}_{N_j}$ (**without factoring $N_j$**, via SNF lattice duality) and on Shor's $a^x \bmod N$ even at **TVD $\varepsilon \le 1/50$** ($6/\pi^2$ 2-sample LCM + a $Z_{\tilde{E}} < 9$ Fejér sampler).
- **Dual-Norm Paradox (`[Proved]`, Thm 1.3):** Coset indicators $g = \mathbf{1}_{x_0+H}$ satisfy $\|\hat{g}\|_1 = \mathbf{1}$, and Shor's progression on $\mathbb{Z}_{2^n}$ satisfies $1 \le \|\hat{g}\|_1 \le 1 + H_{2^{n-1}-1} = O(n)$, yet $\|g\|_2^2 = |S_{y_0}|/N = 2^{-\Theta(n)}$ forces $\Omega(N/|H|)$ black-box queries to $g$ ($\Omega(\sqrt{N/|H|})$ to $f$).
- **Subspace-Oracle `BPP` & Dichotomy (`[Proved]`, Thm 1.4):** `Samp-FH2` $\in \mathsf{BPP}$ for affine $f, \deg(g)\le 2$ ($\forall p$) and $\deg(f),\deg(g)\le 2$ ($p^c = \mathrm{poly}(n)$). Coordinate-subspace oracles renormalize GL onto $U_{S_{y_0}}$ via $Q_z^{(t)}(\alpha) \in [0,1]$, yielding a `P` vs. `NP ∩ coNP` (Shor dyadic intervals, CRT-blocked over $\mathbb{Z}/N\mathbb{Z}$) vs. `NP`-complete (`MQ` and random-$x_0$ 1-bit $\mathsf{AC}^0$) dichotomy.

---

## 1. Main Findings, Theorems & Self-Contained Proofs

### 1.1 Anatomy of `FH_2` and Pure Boolean Compilation of Shor / `Abelian-HSP`

Every `FH_2` circuit (`{Toffoli, X, H}` with two $H$-layers) prepares $2^{-m_1/2}\sum_{s \in \{0,1\}^{m_1}}(-1)^{g_0(s)}|z(s), y(s)\rangle$ ($s \mapsto (z,y)$ injective) and applies $H^{\otimes m_2}$ to $z$. Sampling $s_0 \sim U_{\{0,1\}^{m_1}}$ sets $y_0 = y(s_0)$ (`∈ BPP`), collapsing $Z$ onto $|\psi_{y_0}\rangle = |S_{y_0}|^{-1/2}\sum_{x \in T_{y_0}}(-1)^{g(x)}|x\rangle$. In **Abelian `QFT-FH_2`** on $G = \prod_{j=1}^d \mathbb{Z}_{N_j}$ ($|G| = N \le 2^n$, $\chi_\xi(x) = \prod_j e^{2\pi i\xi_j x_j/N_j}$), measuring $y_0 = f(x_0)$ ($x_0 \sim U_G, S_{y_0} := f^{-1}(y_0)$) and applying $F_G$ samples $\xi \in G$ from
$$P_{y_0}(\xi) = \frac{1}{|S_{y_0}|N}\left|\sum_{x \in S_{y_0}} \omega^{g(x)}\bar{\chi}_\xi(x)\right|^2 \stackrel{g\equiv 0}{=} \frac{1}{N} + \frac{1}{|S_{y_0}|N}\sum_{x \neq x' \in S_{y_0}} \bar{\chi}_\xi(x - x'). \tag{1}$$

**Theorem 1.1 (`[Proved]`).** *If $f : \mathbb{Z} \to \{0,1\}^\ell$ obeys $f(t)=f(t') \iff r \mid (t-t')$ ($2 \le r < 2^{n-1}$), set $W := \{2^i\}_{0\le i<n} \cup \{2^i+2^k\}_{0\le i<k<n}$, $m := \lceil 5000\ln\frac{n(n+1)}{\delta}\rceil$, and $F(\{u_{w,c}\}) := f(\sum_{w \in W} w\sum_{c=1}^m u_{w,c})$ on $\mathbb{F}_2^{m|W|}$. Applying $H^{\otimes m|W|}$ to $2^{-m|W|/2}\sum_u |u, F(u)\rangle$ and measuring $v$ draws $j \sim U_{\mathbb{Z}_r}$ and w.p. $\ge 1-\delta$ recovers $\pm j/r \bmod 1$ in `P` to $< 0.02\cdot 2^{-(n-1)}$ ($r/\gcd(j,r)$ for $2^{n-1} \ge r^2$). Repeating $W$ per generator compiles `Abelian-HSP` (`Factoring`, `DLP`).*

*Proof.* Shift eigenstates $|\phi_j\rangle = r^{-1/2}\sum_{t=0}^{r-1} e^{-2\pi ijt/r}|f(t)\rangle$ give $|F(u)\rangle = r^{-1/2}\sum_{j=0}^{r-1} e^{2\pi i(j/r)\sum_{w,c} w u_{w,c}}|\phi_j\rangle$. Tracing out $F$ yields $j \sim U_{\mathbb{Z}_r}$ with $\bigotimes_{w \in W}(H\frac{|0\rangle+e^{2\pi iw\theta}|1\rangle}{\sqrt{2}})^{\otimes m}$ ($\theta := j/r$, $\Pr[v_{w,c}=1] = \frac{1-\cos(2\pi w\theta)}{2}$). By Hoeffding, $\hat{c}_w := 1 - \frac{2}{m}\sum_{c=1}^m v_{w,c}$ obeys $\max_w|\hat{c}_w - \cos(2\pi w\theta)| \le 0.02$ w.p. $\ge 1-\delta$. Thresholding $0.9$ handles $\theta \in \{0,1/2\}$. For $r' := r/\gcd(j,r) \ge 3$, $d_i := \min(\{2^i\theta\}, 1-\{2^i\theta\}) \in (0,1/2)$ hits $[1/6,1/3]$ at $i^* < n$ ($i^*=0$ on $[1/6,1/3]$; $i^*=1$ on $(1/3,5/12]$ via $d_1=1-2d_0$; else doubling $d_0 < 1/6$ or $d_1 = 1-2d_0 \in [1/r',1/6)$ takes $\le \lceil\log_2(r'/6)\rceil$ steps). Thus $i_0 := \arg\min_i|\hat{c}_{2^i}|$ has $|\hat{c}_{2^{i_0}}| \le 0.52 \implies |\cos B| \le 0.54, |\sin B| > 0.841$ ($B := 2\pi 2^{i_0}\theta$). With $\theta \leftrightarrow -\theta$ so $\sin B > 0$, $\widehat{\sin B} := \sqrt{1-\hat{c}_{2^{i_0}}^2}$ ($|\widehat{\sin B}-\sin B| < 0.013$) and $\widehat{\sin A}_i := (\hat{c}_{2^i}\hat{c}_{2^{i_0}} - \hat{c}_{2^i+2^{i_0}})/\widehat{\sin B}$ ($i \neq i_0$) obey $|\widehat{\sin A}_i - \sin(2\pi 2^i\theta)| < 0.087$, giving angles $\tilde{\phi}_i$ within $< 0.016$ of $2^i\theta \bmod 1$. Unwrapping $\hat{\phi}_{n-1} := \tilde{\phi}_{n-1}$, $\hat{\phi}_i := \arg\min_{\phi \in \{\hat{\phi}_{i+1}/2, (\hat{\phi}_{i+1}+1)/2\}}\|\phi - \tilde{\phi}_i\|_{\mathbb{R}/\mathbb{Z}}$ has margin $> 0.47$ and halves error per step to $< 0.016\cdot 2^{-(n-1)}$. $\blacksquare$

---

### 1.2 Exact `BPP` Equivalence of `FH_2` Sampling and Preimage Collisions

In Eq. (1), $x = x'$ gives $\sum_\xi \frac{1}{N} = \mathbf{1}$; all Fourier bias requires $x \neq x' \in S_{y_0}$.

**Theorem 1.2 (`[Proved]`).**
1. *(`Abelian-HSP`):* On $G = \prod_{j=1}^d \mathbb{Z}_{N_j}$ ($N \le 2^n$), for white-box coset circuits $C_f$ closed under $f \circ L$, sampling $\bar{P}_f := \mathbb{E}_{y_0}[P_{y_0}]$ within TVD $\varepsilon \le \frac{1}{32n+128}$ in `BPP` is **`BPP`-Turing-equivalent** to finding $x \neq x' \in G$ ($f(x)=f(x')$) whenever $|\ker_{\mathrm{diff}}(f)| \ge 2$.
2. *(Shor):* On $f_{N,a}(x) = a^x \bmod N$ ($x \in \mathbb{Z}_Q, Q = 2^n \ge 100N^2, \gcd(a,N)=1$), sampling $\bar{P}_{N,a}$ within **TVD $\varepsilon \le 1/50$** in `BPP` is **`BPP`-equivalent** (`ZPP` for search) to: (i) $x \neq x' \in [0, Q)$ with $a^x \equiv a^{x'} \pmod N$, (ii) exact $r = \mathrm{ord}_N(a)$, and (iii) `Factoring` $N$.

*Proof.* **(1) ($\Rightarrow$):** Set $G = \mathbb{Z}^d/\Lambda_G$ ($\Lambda_G = \bigoplus_j N_j\mathbb{Z}$), $H = \Lambda_H/\Lambda_G$, $P_{y_0} = U_{H^\perp}$ ($H^\perp = \Lambda_H^*/\mathbb{Z}^d$), and draw $k = 4n+16$ samples $\alpha_i \sim \mathcal{S}(C_f)$. Under $U_{H^\perp}$, while $\Gamma_t := \langle\alpha_1,\dots,\alpha_t\rangle \neq H^\perp$, $\Pr[\alpha_{t+1} \notin \Gamma_t] \ge 1/2$ ($\le n$ doublings), so $\Pr[\Gamma_k \neq H^\perp] \le e^{-2(n+8)^2/(4n+16)} < 1/8$. Since $k\varepsilon \le 1/8$, w.p. $\ge 3/4$, $\Lambda_H^* = \mathbb{Z}^d + \sum_{i=1}^k \mathbb{Z}\alpha_i$; `P` HNF/SNF dualization $\Lambda_H = (\Lambda_H^*)^*$ yields $h \in H \setminus \{0\}$.
**($\Leftarrow$):** Set $\Lambda_0 := \Lambda_G$. SNF $U_t A_t V_t = \mathrm{diag}(M_1,\dots,M_d)$ (`∈ P`) of basis $A_t$ of $\Lambda_t$ gives $U_t : \mathbb{Z}^d/\Lambda_t \xrightarrow{\sim} \prod_j \mathbb{Z}_{M_j}$; querying the collision oracle (error $\le \frac{1}{4(n+1)}$) on $f_t(y) := f(U_t^{-1}y \bmod \vec{N})$ gives $v_{t+1} := U_t^{-1}(y-y') \in \Lambda_H \setminus \Lambda_t$, halving $\det\Lambda_{t+1} \le \frac{1}{2}\det\Lambda_t$ until $\Lambda_t = \Lambda_H$ in $\le n$ steps. SNF of $A_H^\top$ (`∈ P`) samples $H^\perp \cong \mathbb{Z}^d/A_H^\top\mathbb{Z}^d$ in `BPP` without factoring $N_j$.

**(2) ($\Rightarrow$):** Every $y_0$ has $K := |S_{y_0}| \in [\frac{199}{200}\frac{Q}{r}, \frac{201}{200}\frac{Q}{r}]$. At $\xi_j := \lfloor jQ/r\rceil \bmod Q$, $|\delta_j| := |r\xi_j/Q-j| \le \frac{r}{2Q}$ and $u := \pi K|\delta_j| \le \frac{201}{400}\pi$, so $\frac{|\sin(\pi K\delta_j)|}{K|\sin(\pi\delta_j)|} \ge \frac{\sin u}{u} > 0.6334$ and $\bar{P}_{N,a}(\xi_j) > \frac{0.399}{r}$. On $A := \{(\xi_{j_1},\xi_{j_2}) : \gcd(j_1,j_2,r)=1\}$, $|A| = r^2\prod_{p\mid r}(1-p^{-2}) > \frac{6}{\pi^2}r^2$, giving $(\mathcal{S}\times\mathcal{S})(A) > \frac{6}{\pi^2}(0.399)^2 - 2\varepsilon > \frac{1}{18}$. On $A$, $|\frac{\xi_{j_s}}{Q} - \frac{j_s}{r}| < \frac{1}{2r^2}$ puts $r_s := r/\gcd(j_s,r)$ in the CF denominators $\le N$ of $\xi_{j_s}/Q$ with $\mathrm{lcm}(r_1,r_2) = r$; the minimum $d = \mathrm{lcm}(q_1,q_2) \in [1,N]$ with $a^d \equiv 1 \pmod N$ over $O(\log(1/\delta))$ pairs is $r$.
**($\Leftarrow$):** $|x-x'| = kr$ factors $N$ and $\varphi(N)$ recursively in `ZPP` (`T12`, Miller), giving $r$. With $g := \gcd(r,Q), r' := r/g, Q' := Q/g$, $u := r'\xi \bmod Q' \in [-\lfloor Q'/2\rfloor, \lceil Q'/2\rceil-1]$ obeys $P_{y_0}(\xi) = \frac{1}{g}W(u)$, $W(u) := \frac{\sin^2(\pi Ku/Q')}{KQ'\sin^2(\pi u/Q')}$. Since $\sin(\pi|u|/Q') \ge 2|u|/Q'$, $W(u) \le \tilde{E}(u)$ for $\tilde{E}(u) := \frac{K}{Q'}$ on $|u| \le M := \lceil Q'/(2K)\rceil$ and $\frac{Q'}{4K(2^b M)^2}$ on $2^b M < |u| \le \min(\lfloor Q'/2\rfloor, 2^{b+1}M)$, with ($K/Q' \le \frac{g}{r}+\frac{g}{Q} \le 2$) $Z_{\tilde{E}} \le \frac{K}{Q'}(2M+1) + \sum_{b\ge 0} \frac{Q'}{2^{b+1}KM} \le 1 + \frac{3K}{Q'} + 2 < \mathbf{9}$. Rejection sampling $u \sim \tilde{E}/Z_{\tilde{E}}$ ($> 1/9$ acceptance) and $\xi = (r')^{-1}u + tQ' \bmod Q$ ($t \sim U_{\mathbb{Z}_g}$) samples $P_{y_0}$ to $2^{-\mathrm{poly}(n)}$ TVD in `BPP`. $\blacksquare$

---

### 1.3 The Dual-Norm ($L_1$ vs. $L_2$) Paradox of Preimage Indicators

**Theorem 1.3 (`[Proved]`).** *Let $g := \mathbf{1}_{S_{y_0}}$ and $\hat{g}(\xi) := \frac{1}{N}\sum_{x \in G} g(x)\bar{\chi}_\xi(x)$.*
1. *For $S_{y_0} = x_0 + H \le G$, $\hat{g}(\xi) = \frac{|H|}{N}\bar{\chi}_\xi(x_0)\mathbf{1}_{\xi \in H^\perp}$, so $\|\hat{g}\|_1 = |H^\perp|\frac{|H|}{N} = \mathbf{1}$ while $\|g\|_2^2 = \frac{|H|}{N}$.*
2. *On $\mathbb{Z}_Q$ ($Q = 2^n$) with $S_{y_0} = (x_0 + r\mathbb{Z}) \cap [0, Q)$ ($K = |S_{y_0}|, Q' = Q/\gcd(r,Q)$), $\|g\|_2^2 = K/Q = \Theta(1/r)$, while $\max(1, \mathbf{1}_{\gcd(r,Q)=1 \wedge K\ge 4}\frac{1}{\pi}\ln\frac{K}{4e}) \le \|\hat{g}\|_1 \le 1 + H_{\lfloor(Q'-1)/2\rfloor} < 0.7n + 1.31 = O(n)$.*
3. *Measuring $y_0$ rescales $\hat{g}$ by $\|g\|_2^{-1}$ ($P_{y_0}(\xi) = |\hat{g}(\xi)|^2/\|g\|_2^2$). Classically, even given $x_0 \in S_{y_0}$ and $\|\hat{g}\|_1 = 1$, distinguishing $|H| = k \ge 2$ from $H = \{0\}$ (advantage $\ge 1/3$) needs $\Omega(N/k)$ queries to $g$ and $\Omega(\sqrt{N/k})$ to coset-injective $f$.*

*Proof.* **(1)** $|H^\perp| = N/|H|$. **(2)** $1 = g(x_0) \le \|\hat{g}\|_1 = \frac{1}{Q'}\sum_{u=0}^{Q'-1}\frac{|\sin(\pi Ku/Q')|}{|\sin(\pi u/Q')|}$. For $K < Q'$, $u \in \{0, Q'/2\}$ add $\le \frac{K+1}{Q'} \le 1$, and $\sin(\pi u/Q') \ge 2u/Q'$ bounds $1 \le u \le \lfloor(Q'-1)/2\rfloor$ (with $Q'-u$) by $H_{\lfloor(Q'-1)/2\rfloor}$. If $\gcd(r,Q)=1$ ($Q'=Q, K < Q/2$), $|\sin\phi| \ge \frac{1-\cos 2\phi}{2}$ and $\sin(\pi u/Q) \le \pi u/Q$ give $\|\hat{g}\|_1 \ge \frac{1}{\pi}\sum_{u=M}^{Q/2-1}\frac{1-\cos(2\pi Ku/Q)}{u}$; at $M := \lceil Q/K\rceil$, Abel summation with $|\sum_{u=M}^B \cos(2\pi Ku/Q)| \le \frac{1}{\sin(\pi K/Q)} \le \frac{Q}{2K}$ bounds the cosine tail by $\frac{Q}{MK} \le 1$, leaving $\ge \frac{1}{\pi}\ln\frac{K}{4e}$. **(3)** For random $H$ ($|H|=k$), $\Pr[x \in x_0+H] \le \frac{2k}{N}$ ($\forall x \neq x_0$), so $q$ queries to $g$ see $0^q$ w.p. $\ge 1 - \frac{2qk}{N}$; on $f$, $\binom{q}{2}$ pairs collide w.p. $\le \binom{q}{2}\frac{2k}{N}$ (Yao). $\blacksquare$

---

### 1.4 White-Box `BPP` Dequantization & Subspace-Intersection Dichotomy

On $\mathbb{F}_2^n$, let $N_t(z) := |\{u \in \mathbb{F}_2^t : f(u,z)=y_0\}|$ and $\Phi_t(\alpha; z) := \sum_{u \in \mathbb{F}_2^t : f(u,z)=y_0}(-1)^{g(u,z)+\alpha\cdot u}$.

**Theorem 1.4 (`[Proved]`).**
1. *(`BPP` Dequantization):* (i) For any prime $p$, affine $f : \mathbb{F}_p^n \to \mathbb{F}_p^m$, and $\deg(g) \le 2$, $P_{y_0}$ is uniform on a `P`-computable affine subspace $\mathcal{A}_{y_0} \subseteq \mathbb{F}_p^n$ (`Samp-FH2` $\in \mathsf{BPP}$). (ii) For $\deg(f),\deg(g) \le 2$ with $f : \mathbb{F}_p^n \to \mathbb{F}_p^c$ and $p^c = \mathrm{poly}(n)$, exact marginals $P_{y_0}(\xi_{\le t}=\alpha) \in \mathsf{FP}$ put `Samp-FH2` $\in \mathsf{BPP}$.
2. *(Subspace-Oracle GL):* (i) On coset/period `FH_2` ($g \equiv 0$), a decision coordinate-subspace oracle (`∃ x ∈ (v+W) ∩ S_{y_0}?`) finds $H \le \mathbb{F}_2^n$ in $\le n^2$ queries and Shor's $r$ in $n$ interval queries (`∈ BPP`). (ii) On any $(C_f, C_g)$, $Q_z^{(t)}(\alpha) := \frac{|\Phi_t(\alpha;z)|^2}{2^t N_t(z)}$ ($N_t(z) \ge 1$) obeys $0 \le Q_z^{(t)}(\alpha) \le \sum_{\alpha'} Q_z^{(t)}(\alpha') = \mathbf{1}$ and $P_{y_0}(\xi_{\le t}=\alpha) = \mathbb{E}_{(u,z)\sim U_{S_{y_0}}}[Q_z^{(t)}(\alpha)]$; $(1\pm\frac{1}{8n})$-multiplicative $N_t(z)$ + $\pm\frac{\tau}{8}$ $Q_z^{(t)}(\alpha)$ estimates find all $\{\xi : P_{y_0}(\xi) \ge \tau\}$ ($\tau = 1/\mathrm{poly}(n)$) in `BPP` regardless of $|S_{y_0}|/2^n$.
3. *(Dichotomy):* **`P`:** affine $f$ ($\forall p$), $\deg(f) \le 2$ ($p^c = \mathrm{poly}(n)$), and single quadrics $f : \mathbb{F}_p^n \to \mathbb{F}_p$ ($\forall$ odd $p$, Legendre symbol). **`NP ∩ coNP` (`BPP`-equiv. to `Factoring`):** MSB-to-LSB dyadic intervals $I_\alpha = [\alpha 2^{n-t}, (\alpha+1)2^{n-t}-1]$ on $a^x \bmod N$; for $N = pq$, **no** $P \in (\mathbb{Z}/N\mathbb{Z})[Z]$ computes $\mathbf{1}[Z \equiv y_0 \pmod N]$. **`NP`-Complete:** $\{x_1=1\} \cap S_{y_0} \neq \emptyset$ on homogeneous $\deg$-2 $f : \mathbb{F}_2^N \to \mathbb{F}_2^m$ ($x_0 = 0^N$), and under **random $x_0 \sim U_{\{0,1\}^N}$** on 1-bit $\mathsf{AC}^0$ $f(x_1,z) = x_1(1\oplus\varphi(z))$.

*Proof.* **(1)** On $S_{y_0} = \{x_0+Bu : u \in \mathbb{F}_p^k\}$, Arf ($p=2$) or orthogonal ($p>2$) diagonalization of $g(x_0+Bu) - \xi^\top(x_0+Bu)$ splits $\mathbb{F}_p^k = V_{\mathrm{nondeg}} \oplus V_{\mathrm{rad}}$ with constant modulus on $V_{\mathrm{nondeg}}$ and $\ell_{\mathrm{rad}}(\xi)=0$ on $V_{\mathrm{rad}}$. In (ii), $\mathbf{1}_{f(x)=y_0} = p^{-c}\sum_{\lambda \in \mathbb{F}_p^c}\omega_p^{\lambda^\top(f(x)-y_0)}$ and Parseval reduce $P_{y_0}(\xi_{\le t}=\alpha)$ to $p^{2c}$ Gauss sums on $\mathbb{F}_p^{n+t}$ (`∈ FP`) for JVV. **(2)** Queries $A_j = \{x_{<j}=x_{0,<j}, x_j=x_{0,j}\oplus 1\}$ + bit-fixing find RREF($H$); binary search on $[x_0+1, M]$ finds $x_0+r$. In (ii), $\Pr_{U_{S_{y_0}}}[z=z_0] = N_t(z_0)/|S_{y_0}|$ gives $\mathbb{E}[Q_z^{(t)}(\alpha)] = P_{y_0}(\xi_{\le t}=\alpha)$ and Parseval gives $\sum_\alpha Q_z^{(t)}(\alpha)=1$; JVV on $N_t(z)$ samples $U_{S_{y_0}}$ (TVD $\le 1/8$) and Hoeffding on $O(\tau^{-2}\log(n/\tau))$ $[0,1]$-samples prunes prefixes $\ge \frac{3}{4}\tau$. **(3)** Diagonalizing $\sum_{i=1}^r d_i w_i^2 + \beta^\top w_{>r} + \gamma = 0$ over odd $\mathbb{F}_p$ counts $|(v+W)\cap S_{y_0}| \in \mathsf{FP}$ via Euler's criterion. On $f_{N,a}$, $|I_\alpha \cap S_{y_0}| = \lfloor\frac{R_\alpha-x_0}{r}\rfloor - \lceil\frac{L_\alpha-x_0}{r}\rceil + 1 \in \mathsf{FP}^{\mathsf{NP}\cap\mathsf{coNP}}$ (`T12`); at $z \equiv y_0 \pmod p, z \equiv y_0+1 \pmod q$, $P(z) \equiv P(y_0) \equiv 1 \not\equiv 0 \pmod p$ ($\forall P \in (\mathbb{Z}/N\mathbb{Z})[Z]$). For 3-CNF $\varphi = \bigwedge_{j=1}^s(\ell_{j,1}\vee\ell_{j,2}\vee\ell_{j,3})$ ($\bar\ell \in \{z_i, x_1\oplus z_i\}$), $q_{j,1} = x_1 u_j \oplus \bar\ell_{j,1}\bar\ell_{j,2} = 0, q_{j,2} = u_j\bar\ell_{j,3} = 0$ gives $f(0)=0$ and $\{x_1=1\}\cap S_0 \neq \emptyset \iff \varphi \in \mathsf{SAT}$; on $f(x_1,z) = x_1(1\oplus\varphi(z))$, random $(x_{0,1},z_0)$ hits $x_{0,1}=y_0=0$ w.p. $1/2$. $\blacksquare$

---

## 2. Exact Axiom Usage & Needed Assumptions

- **Unconditional (`[Proved]`):** `T1`, `T6`, `T7`, `T11.1`, `T12` (`verify_fh2_theorems.py` checks all bounds, noisy unwrapping, $Z_{\tilde{E}} < 9$, Gauss marginals, and $\mathbb{F}_p$-quadrics).
- **Conditional:** `NP != coNP` separates Shor dyadic intervals (`NP ∩ coNP`) from $\mathbb{F}_2^n$-hyperplanes (`NP`-complete); `T4` puts Thm 1.4's `BPP` classes in `Promise(NP ∩ coNP)`.

---

## 3. Exact Bottleneck / Surviving Frontier

- **No Shortcut:** Any `BPP` (or `CQ-Meta`) dequantization of `FH_2` on Shor/DLP/`Abelian-HSP` must find explicit collisions (Thm 1.2), and $\|\hat{g}\|_1 = O(n)$ fails against $\|g\|_2^2 = 2^{-\Theta(n)}$ without white-box subspace contraction (Thm 1.3).
- **Exact `Shor ∈ BPP` Target:** `BPP` estimation of MSB-to-LSB dyadic-interval counts $|I_\alpha \cap \{a^x \equiv y_0 \pmod N\}| \in \mathsf{FP}^{\mathsf{NP}\cap\mathsf{coNP}}$, blocked over $(\mathbb{Z}/N\mathbb{Z})[Z]$ by CRT non-interpolability.

---

## 4. Red-Team Self-Check

- **Relativization (`T6`, `T7`):** Thm 1.3(3) matches black-box bounds; Thm 1.4 uses $\deg \le 2$ algebra or subspace oracles. Hyperplane intersection on $x_1(1\oplus\varphi(z))$ overshoots `FH_2` (`1 - \Theta(2^{-k})` overlap, `T7`), and `FC` ($P_{y_0}(\xi) \approx 2^{-n}$) evades $\tau = 1/\mathrm{poly}(n)$ GL (`T6`).
- **Promise & `PH` Safety (`T8`, `T25.1`):** Exact Gauss marginals and $Z_{\tilde{E}} < 9$ rejection sampling use zero postselection or `PH`-collapsing counting (`T25.1`).

---

## 5. External Theorems Cited

1. **Shi (2005), *TCS* 344:** `FH_k` and `Factoring`/`DLP` $\in \mathsf{FH}_2$ (proved in Thm 1.1).
2. **Kannan–Bachem (1979), *SIAM J. Comput.*:** `P` HNF/SNF over $\mathbb{Z}$.
3. **Goldreich–Levin (1989); Kushilevitz–Mansour (1993):** Heavy Fourier pruning.
4. **Miller (1976); Legendre (1798); Jerrum–Valiant–Vazirani (1986):** Order-to-factoring, CF criterion, and self-reducible sampling.

---

## 6. Recommended Next Dispatches

1. **RNS / Archimedean Bias on Dyadic Intervals:** Test carry/RNS representations of $a^x \bmod N$ for $|I_\alpha \cap S_{y_0}|$ bias (`Branch 16`).
2. **Bounded-Analytic-Rank Cubic `FH_2` ($c = O(1)$):** Extend Thm 1.4(1)(ii) to bounded-analytic-rank cubic $f : \mathbb{F}_2^n \to \mathbb{F}_2^c$ (`06` Thm 1.7).
3. **`Promise-DQI-Bias` on `AC^0` Predicates:** Combine `08` Thm 4.1, Thm 1.4(2)(ii), and `T21` (`LMN`) when $\Pi \in \mathsf{AC}^0$.
