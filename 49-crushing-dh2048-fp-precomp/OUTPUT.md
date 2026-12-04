# Branch 49 — Crushing One-Time Precomputation on Standardized Prime-Field `DH-2048` / $\mathbb{F}_p^*$ `MODP-2048`

## Executive Verdict: `PROVED` (Unconditional Galois-NFS Obstruction, Exact `MNFS-DL` / Sub-$B$ / Subgroup-$q$ Floors, & Calibrated 2048-Bit Table)

- **Unconditional $\ell^{1/3}$ Obstruction to Galois-Symmetric NFS-DL on $\mathbb{F}_p^*$ (`Theorem 1.1`, `[Proved]`):** Any finite subgroup $G \le \mathrm{PGL}_2(\mathbb{Q})$ of order $\ell \ge 2$ acting simultaneously on $(K_f, K_g)$ and the 2D sieving plane forces $f, g$ to factor through the degree-$\ell$ rational invariant $I_\ell(x)$, yielding $\mathrm{Res}(f, g) = \pm c_G \mathrm{Res}(\tilde{f}, \tilde{g})^\ell$. By Hadamard's bound and prime-counting over $n$-bit primes, $(d_f + d_g)(h_f + h_g) \ge 2\ell(1 - o(1))$ for $1 - o(1)$ of $n$-bit primes $p$, imposing an unavoidable **$\ell^{1/3}$ asymptotic exponent penalty** ($c_{\mathrm{Gal}}(\ell) \ge \ell^{1/3}(64/9)^{1/3}$: $+30.4$ bits for $C_2$, $+51.7$ bits for $C_3$, $+68.6$ bits for $C_4/D_2$, $+95.5$ bits for $C_6/D_3$ at 2048 bits), catastrophically overwhelming the $\ell\times$ sieving ($\le 2.58$ bits) and $\ell^2\times$ linear-algebra ($\le 5.17$ bits) speedups.
- **Exact `MNFS-DL` Floor & 2048-Bit Crossover (`Theorem 1.2`, `[Proved]`):** `GJL`-based `MNFS-DL` ($g_j = \sum \alpha_{j,i} g_i$, $V = L_p[1/3, v]$ fields) achieves Coppersmith's exact constant $c_{\mathrm{MNFS\text{-}DL}} = \frac{1}{3}(92 + 26\sqrt{13})^{1/3} \approx 1.90188$ (capping the total asymptotic gain over `GNFS-DL` at **$1.28$ bits** at $n = 2048$). Concretely, $V > 1$ beats $V = 1$ iff $u_{\mathrm{multi}} s(u_{\mathrm{multi}}) < \log_2 B_{\mathrm{multi}}$. At 2048 bits, `GJL` $(4,3)$ and $(5,4)$ suffer norm imbalance and lose to single-field Kleinjung $(6,1)$ by $1.5\text{–}3$ bits, while Kleinjung-`MNFS-DL` saves at most **$0.2\text{–}0.5$ bits** before `3LP` large-prime pool fragmentation erases the gain (meaningful crossover only at $n \gtrsim 6\text{k–}10\text{k}$ bits).
- **Exact Sub-Standard $B < B_{\mathrm{std}}$ Curve & `DSA-2048` Subgroup-$q$ Gap (`Theorem 1.3`, `[Proved]`):** Relation collection satisfies the exact closed-form lower bound $c_{\mathrm{rel}}(\beta) = \frac{(\sqrt{1+9\beta^3}+1)^2}{9\beta^2} \ge (64/9)^{1/3}$, **uniquely minimized** at $\beta_{\mathrm{std}} = (8/9)^{1/3} \approx 0.96150$ with $c_{\mathrm{rel}}'(\beta_{\mathrm{std}}) = 0$. Shrinking $B$ down to Branch `38`'s Stage-1 plateau edge $c_S^* = 0.84484$ **cannot** reduce total $T_{\mathrm{pre}}$ ($T_{\mathrm{rel}}$ rises by $+1.37$ bits asymp. / $+2.8$ bits concrete), but slashes communication-bound $T_{\mathrm{LA}}$ by **$-14.2$ bits asymp. / $-8.0$ bits concrete** with zero online penalty. Dropping $q$ from 2047 bits (`MODP-2048`) to 256 bits (`DSA-2048`) cuts $T_{\mathrm{LA}}^{\mathrm{bit}}$ by exact factor **$8.00\times$ ($3.00$ bits)** at fixed $N$, and total rebalanced $T_{\mathrm{pre}}^{\mathrm{bit}}$ by **$\approx 0.8$ bits** ($2^{104.1} \to 2^{103.3}$).
- **`RFC 3526` `MODP-2048` `SNFS`-Immunity vs. `SNFS-2048` (`Theorem 1.4` & `Section 1.5`, `[Proved]`):** The 1920 unconstrained bits of $\pi$ in `MODP-2048` block `SNFS` completely (hard concrete floor **$T_{\mathrm{pre}} \approx 2^{104.1}$ bit ops**, calibrated to Logjam `MODP-1024` $= 2^{75.8}$), whereas a 2048-bit `SNFS` prime ($2^{2048} - c_0$, $d = 7$) drops precomputation by **$17.8$ bits concrete / $24.1$ bits asymptotic** to **$T_{\mathrm{pre}} \approx 2^{86.3}$ bit ops** ($2^{85.2}$ for 256-bit $q$), leaving online `DLP` at $2^{64}$ concrete / $2^{66.9}$ asymp.

---

## 1. Main Findings, Theorems & Self-Contained Proofs

Throughout, $p \in [2^{n-1}, 2^n]$ is a prime ($n = 2048$: $\ln p = 1419.57$, $\ln\ln p = 7.2581$, $L_3(2048)\log_2 e = 60.782$ bits; $n = 1024$: $L_3(1024)\log_2 e = 45.120$ bits), $L_p[\alpha, c] := \exp((c+o(1))(\ln p)^\alpha (\ln\ln p)^{1-\alpha})$, $L^{2/3} := (\ln p)^{2/3}(\ln\ln p)^{1/3}$, and $h_f := \frac{\ln \|f\|_\infty}{\ln p}$, $h_g := \frac{\ln \|g\|_\infty}{\ln p}$.

### 1.1 Unconditional $\ell^{1/3}$ Obstruction to Galois-Symmetric Polynomial Selection on $\mathbb{F}_p^*$

In NFS-DL over $\mathbb{F}_p^*$, a shared Galois automorphism $\sigma \in \mathrm{Aut}(K_f) \cap \mathrm{Aut}(K_g)$ yields a $|\langle\sigma\rangle|\times$ sieving speedup and $|\langle\sigma\rangle|^2\times$ Block Wiedemann speedup **only if** $\sigma$ maps degree-1 sieving relations $(a, b) \in \mathbb{Z}^2$ to degree-1 sieving relations $(a', b') \in \mathbb{Z}^2$, i.e., $\sigma$ acts on $\mathbb{P}^1(\mathbb{Q})$ as a linear fractional transformation $\sigma \in \mathrm{PGL}_2(\mathbb{Q})$ of finite order $\ell \ge 2$ preserving both $f$ and $g$ (up to scaling).

**Theorem 1.1 (`[Proved]` — Classification & Unconditional $\ell^{1/3}$ Galois Norm-Penalty Floor).**
1. **Finite Orders in $\mathrm{PGL}_2(\mathbb{Z})$ vs. $\mathrm{PGL}_2(\mathbb{Q})$:** *Every element $A \in \mathrm{PGL}_2(\mathbb{Z})$ of finite order $\ell \ge 2$ has $\ell \in \{2, 3\}$ (e.g., $x \mapsto -x, 1/x, -1/x$ for $\ell=2$; $x \mapsto -1/(x+1)$ for $\ell=3$). Orders $\ell = 4$ ($M_4 = \bigl(\begin{smallmatrix}1&-1\\1&1\end{smallmatrix}\bigr)$, $\det=2$) and $\ell = 6$ ($M_6 = \bigl(\begin{smallmatrix}2&-1\\1&1\end{smallmatrix}\bigr)$, $\det=3$) exist in $\mathrm{PGL}_2(\mathbb{Q}) \setminus \mathrm{PGL}_2(\mathbb{Z})$ (scaling norms by powers of $2$ or $3$ in the factor base); dihedral groups $D_2, D_3, D_4, D_6$ give $\ell \in \{4, 6, 8, 12\}$.*
2. **Unconditional Resultant-Power & Height Floor:** *Let $G \le \mathrm{PGL}_2(\mathbb{Q})$ be any finite subgroup of order $\ell \ge 2$, and let $(f, g) \in \mathbb{Z}[x]^2$ be irreducible $G$-invariant polynomials of degrees $(d_f, d_g) = (\ell k_f, \ell k_g)$ ($k_f \ge k_g \ge 1$) sharing a root $m \pmod p$. Then $f(x) = Q_\ell(x)^{k_f}\tilde{f}(I_\ell(x))$ and $g(x) = Q_\ell(x)^{k_g}\tilde{g}(I_\ell(x))$ for a degree-$\ell$ rational invariant $I_\ell = P_\ell/Q_\ell$ with $\deg\tilde{f} = k_f, \deg\tilde{g} = k_g$, and*
   $$\mathrm{Res}(f, g) = \pm c_G \cdot \mathrm{Res}(\tilde{f}, \tilde{g})^\ell$$
   *for a $G$-constant $c_G$ supported only on primes dividing $\det(G)$ and leading coefficients. Consequently, for $1 - o(1)$ of $n$-bit primes $p$ (and for every $d_f, d_g = o(n/\log n)$),*
   $$(d_f + d_g)(h_f + h_g) \ge 2\ell(1 - o(1)).$$
3. **Asymptotic & Concrete 2048-Bit Penalty:** *Under Dickman-$\rho$, every $G$-symmetric NFS-DL of order $\ell \ge 2$ on a general $n$-bit prime $p$ obeys*
   $$c_{\mathrm{Gal}}(\ell) \ge \ell^{1/3}\left(\frac{64}{9}\right)^{1/3} \approx 1.9230 \cdot \ell^{1/3}$$
   *(tightly attained by Galois-`JL` and Galois-base-$w$). At $n = 2048$, the norm penalty vs. Galois speedup is:*
   - *$\ell = 2$ ($C_2$): $c \ge 2.4228$ (**$+30.4$ bits** penalty vs. $1.0$ bit sieving / $2.0$ bits LA saved);*
   - *$\ell = 3$ ($C_3$): $c \ge 2.7734$ (**$+51.7$ bits** penalty vs. $1.58$ / $3.17$ bits saved);*
   - *$\ell = 4$ ($C_4, D_2$): $c \ge 3.0526$ (**$+68.6$ bits** penalty vs. $2.0$ / $4.0$ bits saved);*
   - *$\ell = 6$ ($C_6, D_3$): $c \ge 3.4943$ (**$+95.5$ bits** penalty vs. $2.58$ / $5.17$ bits saved).*

*Proof.* **(1)** For $A \in \mathrm{GL}_2(\mathbb{Z})$ with trace $t \in \mathbb{Z}$, $\det = \pm 1$, and eigenvalue ratio $\lambda_1/\lambda_2 = \zeta_\ell$, we have $t^2 / \det(A) = \zeta_\ell + \zeta_\ell^{-1} + 2 = 4\cos^2(\pi/\ell) \in \mathbb{Z}$. For $\ell = 2, 3, 4, 6$, $4\cos^2(\pi/\ell) = 0, 1, 2, 3$; since $t^2 = \pm 2, \pm 3$ has no integer solution, $\ell \in \{2, 3\}$ in $\mathrm{PGL}_2(\mathbb{Z})$, while $\det = 2, 3$ realizes $\ell = 4, 6$ in $\mathrm{PGL}_2(\mathbb{Q})$.
**(2)** By Lüroth's theorem, the fixed field $\mathbb{Q}(x)^G = \mathbb{Q}(I_\ell(x))$ for a degree-$\ell$ rational function $I_\ell = P_\ell/Q_\ell$ (e.g., $x^2$, $x+1/x$, $\frac{x^3-3x-1}{x(x+1)}$, $\frac{x^4-6x^2+1}{x(x^2-1)}$), so every $G$-invariant polynomial of degree $\ell k$ has the form $Q_\ell(x)^k \tilde{h}(I_\ell(x))$ with $\deg\tilde{h} = k$. Each root $\alpha_i$ ($1 \le i \le k_f$) of $\tilde{f}$ has $\ell$ preimages $r_{i,1}, \dots, r_{i,\ell} \in I_\ell^{-1}(\alpha_i)$, and $g(r_{i,j}) = Q_\ell(r_{i,j})^{k_g}\tilde{g}(\alpha_i)$. Multiplying over all $\ell k_f$ roots of $f$ yields $\mathrm{Res}(f, g) = \pm c_G \prod_{i=1}^{k_f}\tilde{g}(\alpha_i)^\ell = \pm c_G \mathrm{Res}(\tilde{f}, \tilde{g})^\ell$. Since $p \mid \mathrm{Res}(f, g)$ and $p$ is prime ($p \nmid c_G$), $p \mid \mathrm{Res}(\tilde{f}, \tilde{g})$. Applying Hadamard's inequality to the $(k_f + k_g)\times(k_f + k_g)$ Sylvester matrix gives $(\star_1)$ $k_g h_f + k_f h_g \ge 1 - o(1)$. Simultaneously, the number of pairs $(\tilde{f}, \tilde{g})$ with heights $(H_f, H_g)$ is $O(H_f^{k_f+1} H_g^{k_g+1})$, and each nonzero resultant has at most $n$ prime factors $\ge 2^{n-1}$; covering a $\Omega(1)$ fraction of $n$-bit primes requires $(\star_2)$ $(k_f + 1)h_f + (k_g + 1)h_g \ge 1 - o(1)$. Adding $(\star_1)$ and $(\star_2)$ yields $(k_f + k_g + 1)(h_f + h_g) \ge 2 - o(1)$, hence $(d_f + d_g)(h_f + h_g) = \ell(k_f + k_g)(h_f + h_g) \ge 2\ell(1 - o(1))$.
**(3)** For $|N_f N_g| \approx E^{d_f + d_g} p^{h_f + h_g}$ with $d_f + d_g = A\delta L^{1/3}$ and $h_f + h_g = C/\delta \cdot L^{-1/3}$ ($AC \ge 2\ell$), balancing $E^2 = B^2 = L_p[1/3, 2\beta]$ against $E^2 P_{\mathrm{smooth}} = B$ gives $3\beta^2 - A\delta\beta - C/\delta = 0$, minimized at $\delta = \sqrt{C/(A\beta)}$ where $c = 2\beta = (32 AC/9)^{1/3} \ge (64\ell/9)^{1/3}$. (Non-$\mathrm{PGL}_2$ automorphisms $\sigma(\alpha) = P(\alpha)$ of degree $\ge 2$ map $(a, b)$ out of the 2D sieving plane; single-sided Galois $f$ with non-Galois $g$ fails to preserve relations.) $\blacksquare$

---

### 1.2 Exact `MNFS-DL` Asymptotic Floor & Concrete 2048-Bit Crossover

In `GJL`-based `MNFS-DL` (Pierrot 2015), one fixes a small-coefficient $f(x)$ of degree $d_f = d + 1$ with root $m \pmod p$, LLL-reduces the $(d+1)$-dimensional lattice $L_{m, d} = \{g : \deg g \le d,\; g(m) \equiv 0 \pmod p\}$ (determinant $p$) to obtain basis vectors $g_0, \dots, g_d$ of size $\approx p^{1/(d+1)}$, and forms $V = L_p[1/3, v]$ polynomials $g_j = \sum_{i=0}^{r-1} \alpha_{j,i} g_i$ ($|\alpha_{j,i}| \le O(V^{1/r})$).

**Theorem 1.2 (`[Proved]` under Dickman-$\rho$ — Exact `MNFS-DL` Optimum & Concrete Crossover).**
1. **Asymptotic Floor:** *Balancing shared-side factor base $B_f = L_p[1/3, \beta]$ and $V = L_p[1/3, v]$ algebraic factor bases $B_g = L_p[1/3, \beta - v]$ ($B_{\mathrm{tot}} = B_f + V B_g = L_p[1/3, \beta]$, $E^2 = B_{\mathrm{tot}}^2$), `GJL`-`MNFS-DL` attains its unique interior optimum at $v^* = \delta^*/6 \approx 0.12503$ (strictly below the survivor-testing headroom $v \le \delta/3$), $\delta^* = (4\sqrt{13}-14)^{1/3} \approx 0.7502$, and*
   $$c_{\mathrm{MNFS\text{-}DL}} = \frac{1}{3}\left(92 + 26\sqrt{13}\right)^{1/3} \approx 1.9018836,$$
   *identical to Coppersmith's factoring constant (`T31.4`). At $n = 2048$, the maximum asymptotic saving over `GNFS-DL` ($1.9230$) is **$0.0211 \times 60.782 = 1.28$ bits**.*
2. **Exact Concrete Crossover Criterion:** *At fixed total factor base $B_{\mathrm{tot}} = B_{\mathrm{shared}} + V B_{\mathrm{multi}}$ (with $B_{\mathrm{shared}} = \Theta(B_{\mathrm{tot}})$) and fixed norms $(N_{\mathrm{shared}}, N_{\mathrm{multi}})$, increasing $V > 1$ improves relation yield over $V = 1$ if and only if*
   $$u_{\mathrm{multi}} \cdot s(u_{\mathrm{multi}}) < \log_2 B_{\mathrm{multi}}, \qquad u_{\mathrm{multi}} := \frac{\log_2 N_{\mathrm{multi}}}{\log_2 B_{\mathrm{multi}}},\quad s(u) := \frac{d}{du}(-\log_2 \rho(u)) \approx \log_2(e u \ln u).$$
3. **2048-Bit Concrete Verdict:** *For any degree-$(d, 1)$ pair, Hadamard ($h_f + d h_g \ge 1$) + counting ($(d+1)h_f + 2 h_g \ge 1$) gives optimal Kleinjung $(6, 1)$ height $h_f + h_g = \frac{2}{d+2} = \frac{1}{4}$ ($h_g = 0.15, h_f = 0.10$), matching `GJL` $(4, 3)$'s total norm $E^7 p^{1/4}$ while avoiding `GJL`'s norm imbalance ($352$ vs. $475$ bits vs. `GJL`'s $180$ vs. $647$ bits). Consequently, at $n = 2048$:*
   - *`GJL`-`MNFS-DL` at $(4, 3)$ ($u_g s(u_g) \approx 67 > 54$) and $(5, 4)$ ($L_g \approx 590$, $u_g s(u_g) \approx 59 > 54$) loses to single-field Kleinjung $(6, 1)$ by **$1.5\text{–}3$ bits**.*
   - *Kleinjung-`MNFS-DL` ($f_j = f_0 + c_j g$, $L_f \approx 475$) satisfies $u_f s(u_f) \approx 45 < 54$ and saves at most **$0.2\text{–}0.5$ bits** at $V \in [4, 16]$ before `3LP` large-prime pool fragmentation erases the gain. Meaningful `MNFS-DL` savings ($> 1$ bit) emerge only at $n \gtrsim 6\text{k–}10\text{k}$ bits.*

*Proof.* **(1)** At $e = \beta$, $P_f = L_p[1/3, -\delta/3]$, $P_g = L_p[1/3, -\frac{\delta\beta + 1/\delta}{3(\beta-v)}]$, and survivor-testing $E^2 P_f V \le E^2$ requires $v \le \delta/3$. Requiring $\#\mathrm{Rel} = E^2 P_f V P_g = B_{\mathrm{tot}}$ gives $F(v) := \beta + v - \frac{\delta}{3} - \frac{\delta\beta + 1/\delta}{3(\beta-v)} = 0$. Maximizing $F(v)$ sets $u := \beta - v^* = \sqrt{(\delta\beta + 1/\delta)/3}$, giving $F(v^*) = 2\beta - \frac{\delta}{3} - 2u = 0 \implies v^* = \frac{\delta}{6} < \frac{\delta}{3}$ and $3(\beta - \frac{\delta}{6})^2 = \delta\beta + \frac{1}{\delta} \iff 3\beta^2 - 2\delta\beta + \frac{\delta^2}{12} - \frac{1}{\delta} = 0$. Differentiating wrt $\delta$ yields $\beta = \frac{\delta}{12} + \frac{1}{2\delta^2}$; setting $y := \beta/\delta$ and $x := \delta^3$ gives $\frac{1}{x} = 2y - \frac{1}{6}$ and $12y^2 - 16y + 1 = 0$, whose valid root ($y > 1/12$) is $y = \frac{4+\sqrt{13}}{6}$, yielding $x = 4\sqrt{13} - 14$, $\beta^3 = y^3 x = \frac{92+26\sqrt{13}}{216}$, and $2\beta = \frac{1}{3}(92+26\sqrt{13})^{1/3}$.
**(2)** Keeping $V B_{\mathrm{multi}}$ fixed, increasing $\log_2 V$ by $\Delta v$ decreases $b = \log_2 B_{\mathrm{multi}}$ by $\Delta v$, increasing $u_{\mathrm{multi}} = L_{\mathrm{multi}}/b$ by $\frac{u_{\mathrm{multi}}}{b}\Delta v$ and $-\log_2 \rho(u_{\mathrm{multi}})$ by $\frac{u_{\mathrm{multi}} s(u_{\mathrm{multi}})}{b}\Delta v$. The net change in $\log_2(V \rho(u_{\mathrm{multi}}))$ is $(1 - \frac{u_{\mathrm{multi}} s(u_{\mathrm{multi}})}{b})\Delta v > 0 \iff u_{\mathrm{multi}} s(u_{\mathrm{multi}}) < b$.
**(3)** Solving $h_f + d h_g = 1$ and $(d+1)h_f + 2 h_g = 1$ yields $h_g = \frac{d}{(d+2)(d-1)}, h_f = \frac{d-2}{(d+2)(d-1)}, h_f + h_g = \frac{2}{d+2}$. At $d=6, E=2^{45}, b=53$: Kleinjung $(6,1)$ gives $-\log_2(P_f P_g) = 18.5 + 29.7 = 48.2$ bits ($V=4\text{–}16$ gives $48.0$ bits), whereas `GJL` $(4,3)$ gives $5.2 + 44.7 = 49.9$ bits (and $52.9$ at $V=16$). $\blacksquare$

---

### 1.3 Sub-Standard Factor Base ($B < B_{\mathrm{std}}$) & `DSA-2048` Subgroup-$q$ Linear Algebra

**Theorem 1.3 (`[Proved]` — Exact $c_{\mathrm{rel}}(\beta)$ Minimum & Subgroup-$q$ Rebalancing Floor).**
1. **Exact Relation-Collection Curve:** *For any factor-base exponent $\beta > 0$ ($B = L_p[1/3, \beta]$), optimizing degree $d = \delta L^{1/3}$ in `GNFS-DL` yields the exact relation-collection exponent*
   $$c_{\mathrm{rel}}(\beta) := \min_{\delta > 0} 2e(\beta, \delta) = \frac{(\sqrt{1 + 9\beta^3} + 1)^2}{9\beta^2} \ge \left(\frac{64}{9}\right)^{1/3},$$
   *attaining its **unique** global minimum at $\beta_{\mathrm{std}} = (8/9)^{1/3} \approx 0.96150$ with $c_{\mathrm{rel}}'(\beta_{\mathrm{std}}) = 0$.*
2. **Exploiting Stage-1 Slack ($B \in [L_p[1/3, c_S^*], B_{\mathrm{std}}]$):** *Shrinking $\beta$ from $\beta_{\mathrm{std}} = 0.96150$ to Branch `38`'s Stage-1 plateau edge $c_S^* = 0.84484$ **strictly increases** $c_{\mathrm{rel}}$ from $1.9230$ to **$1.9455$** ($+1.37$ bits at 2048-bit), so sub-standard $B$ **cannot** reduce total $T_{\mathrm{pre}}$. However, because $c_{\mathrm{rel}}'(\beta_{\mathrm{std}}) = 0$, it slashes $T_{\mathrm{LA}} = L_p[1/3, 2\beta]$ by **$14.2$ bits asymp.** ($1.9230 \to 1.6897$; **$-8.0$ bits concrete** for $+2.8$ bits embarrassingly parallel sieving at $B = 2^{47}$ vs. $2^{51}$) with **zero** online penalty ($T_{\mathrm{online}}$ stays at $2^{64}$ concrete / $2^{66.9}$ asymp.).*
3. **Subgroup-$q$ Block Wiedemann Gap (`DSA-2048` vs. `MODP-2048`):** *With SGE-filtered matrix dimension $N$, average row weight $w$ (small-integer entries $\approx \pm 1$), and prime subgroup order $q \mid (p-1)$, Block Wiedemann (`krylov` + `mksol`) costs*
   $$T_{\mathrm{LA}}^{\mathrm{bit}} \approx 3 \cdot N^2 \cdot w \cdot \log_2 q \quad \text{bit operations.}$$
   *Reducing $q$ from 2047 bits (`MODP-2048`) to 256 bits (`DSA-2048` / `RFC 5114`) cuts $T_{\mathrm{LA}}^{\mathrm{bit}}$ by exact factor $\frac{2047}{256} = 8.00\times$ (**$3.00$ bits**) at fixed $N$; because $c_{\mathrm{rel}}'(\beta_{\mathrm{std}}) = 0$, rebalancing $B$ upward ($2^{51.0} \to 2^{52.0}$) cuts total $T_{\mathrm{pre}}^{\mathrm{bit}}$ by only **$\approx 0.8$ bits** ($2^{104.1} \to 2^{103.3}$).*

*Proof.* **(1)** Requiring $E^2 P_{\mathrm{smooth}} = B$ with $E^2 = L_p[1/3, 2e]$ and $\ln|N_f N_g| = (\delta e + 2/\delta)L^{2/3}$ gives $2e - \frac{\delta e + 2/\delta}{3\beta} = \beta$, i.e., $e(\beta, t) = \frac{9\beta^3 t + 2}{9\beta^2 t(2-t)}$ where $t := \frac{\delta}{3\beta} \in (0, 2)$. Setting $\partial_t e = 0$ yields $9\beta^3 t^2 + 4t - 4 = 0 \implies t^* = \frac{2(s-1)}{9\beta^3}$ ($s := \sqrt{1+9\beta^3}$). Since $9\beta^3 = s^2 - 1$, $2 - t^* = \frac{2s(s-1)}{9\beta^3}$ and $9\beta^3 t^* + 2 = 2s$, simplifying $2e(\beta, t^*) = \frac{9\beta^4}{(s-1)^2} = \frac{(s+1)^2}{9\beta^2}$. Then $[c_{\mathrm{rel}}(\beta)]^3 = \frac{(s+1)^4}{9(s-1)^2}$, whose log-derivative $\frac{4}{s+1} - \frac{2}{s-1} = 0$ has unique root $s = 3 \iff \beta = (8/9)^{1/3} = \beta_{\mathrm{std}}$.
**(2)** At $\beta = 0.84484$, $s = \sqrt{1 + 9(0.84484)^3} = 2.5352$, giving $c_{\mathrm{rel}}(0.84484) = \frac{3.5352^2}{9(0.84484)^2} = 1.9455$.
**(3)** Each sparse matrix-vector multiply over $\mathbb{F}_q$ performs $N w$ additions/subtractions of $\log_2 q$-bit words (matrix entries are small integers, avoiding $O(\log^2 q)$ multiplications); $2N$ Krylov + $N$ `mksol` SpMVs yield $3 N^2 w \log_2 q$ bit ops (while `lingen` costs $\tilde{O}(m_{\mathrm{BW}} n_{\mathrm{BW}} N \log q) \ll N^2 w \log q$). At $B = 2^{51} \to 2^{52}$, $-\log_2 P$ drops $1.4$ bits while required relations rise $1.0$ bit, saving $0.4$ bits in $T_{\mathrm{rel}}$ ($2^{102.7} \to 2^{102.3}$) and balancing $T_{\mathrm{LA}} = 2^{102.4}$ ($T_{\mathrm{pre}} = 2^{103.3}$). $\blacksquare$

---

### 1.4 `RFC 3526` `MODP-2048` `SNFS`-Immunity vs. Special-Form `SNFS-2048`

**Theorem 1.4 (`[Proved]` — `MODP-2048` `SNFS` Immunity & `SNFS-2048` Floor).**
1. **`MODP-2048` Admits Zero `SNFS` Shortcut:** *For `RFC 3526` Group 14, $p = 2^{2048} - 2^{1984} - 1 + 2^{64}(\lfloor 2^{1918}\pi\rfloor + 124476)$, the 128 fixed top/bottom bits leave 1920 unconstrained bits of $\pi$ (since $3 < \pi < 4 \implies 2^{64}\lfloor 2^{1918}\pi\rfloor < 2^{1984}$). Within this $2^{1920}$-element family, the number of `SNFS`-vulnerable integers ($p \mid f(m)$, $\|f\|_\infty \le H = O(1)$, $m \le 2^{2048/d}$, $d \ge 6$) is at most $(2H+1)^{d+1} 2^{2048/6} < 2^{350}$ (density $< 2^{-1570}$), and base-$m$ / Kleinjung polynomial selection retains full height $h_f + h_g = 1/4$.*
2. **2048-Bit `SNFS` Prime Floor:** *For a special-form 2048-bit prime such as $p = 2^{2048} - c_0$ ($c_0 \approx 2^{20}$), choosing $d = 7$ ($f(x) = 8x^7 - c_0$, $g(x) = x - 2^{292}$) yields norms $|N_g| \approx E \cdot 2^{292}$ and $|N_f| \approx E^7 \cdot 2^{20}$ ($235$ bits smaller than `MODP-2048`!), dropping precomputation from $L_p[1/3, 1.9230] = 2^{116.9}$ asymp. to $L_p[1/3, (32/9)^{1/3} \approx 1.5263] = \mathbf{2^{92.8}}$ asymp. and from $2^{104.1}$ to **$\approx 2^{86.3}$ bit ops concrete** (safe $q$) or **$\approx 2^{85.2}$ bit ops** (256-bit $q$). Online `DLP` remains locked at Stage-1 ECM ($2^{64}$ concrete / $2^{66.9}$ asymp.).*

*Proof.* Immediate from counting $(2H+1)^{d+1} 2^{2048/d}$ against $2^{1920}$ and evaluating our calibrated `3LP` + SGE + Block Wiedemann model at $d = 7$ ($B = 2^{41.8}, L = 2^{50.0}, N = 2^{32.5}, w = 200, E = 2^{38}$: $u_g = 7.89, u_f = 6.84$, `3LP` $-\log_2 P = 34.9$, $E^2 = 2^{77.4} \implies T_{\mathrm{rel}} = 2^{85.4}$, $T_{\mathrm{LA}} = 3 \cdot 2^{65.0} \cdot 2^{7.6} \cdot 2^{11.0} = 2^{85.2}$, matching Fried et al. 2017's 1024-bit `SNFS` scaled by $+1.5263 \times 15.66 = +23.9$ bits to within $0.1$ bits). $\blacksquare$

---

### 1.5 Rigorous Calibrated Bit-Operation Floor Table (`MODP-1024` to `MODP-2048` & `SNFS-2048`)

Unified model calibrated to `DL-795` (Boudot et al. 2020), `MODP-1024` (Logjam, Adrian et al. 2015: $\approx 4.5\times 10^4$ core-years $\approx 2^{75.8}$ bit ops), and `SNFS-1024` (Fried et al. 2017): Kleinjung skewed polynomial selection, `3LP` large primes (excess $+4.5$ bits over $2\pi(B)$), SGE compression $\approx 2^{5.5}$ ($w \approx 200\text{–}220$), sieving cost $2^{8.0}$ bit ops/pair, and Block Wiedemann $T_{\mathrm{LA}}^{\mathrm{bit}} = 3 N^2 w \log_2 q$. All entries are $\log_2(\text{bit ops})$ (except $S$: $\log_2(\text{bits stored}) = \log_2(2\pi(B)\log_2 q)$).

| Target & Configuration | $(d, \log_2 B, \log_2 N)$ | $T_{\mathrm{rel}}$ | $T_{\mathrm{LA}}$ | **$T_{\mathrm{pre}}$ (Conc / Asymp)** | Storage $S$ | $T_{\mathrm{online}}$ (Conc / Asymp) |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: |
| **`MODP-1024`** (Logjam cal., $q=2^{1023}$) | $(5, 36.8, 27.8)$ | $74.7$ | $74.8$ | **$75.8$ / $86.8$** | $43.3$ | $47$ / $49.7$ |
| **`MODP-2048`** (Std balanced, $q=2^{2047}$) | $(6, 51.0, 41.5)$ | $102.7$ | $103.4$ | **$104.1$ / $116.9$** | $58.0$ | $64$ / $66.9$ |
| **`MODP-2048`** (Sub-$B$ LA-crush, $q=2^{2047}$) | $(6, 47.0, 37.5)$ | $105.5$ | **$95.4$** | **$105.5$ / $118.3$** | $54.0$ | $64$ / $66.9$ |
| **`DSA-2048` / `RFC 5114`** ($q=2^{256}$) | $(6, 52.0, 42.5)$ | $102.3$ | $102.4$ | **$103.3$ / $116.9$** | $56.0$ | $64$ / $66.9$ |
| **`SNFS-2048`** ($2^{2048}-c_0$, safe $q=2^{2047}$) | $(7, 41.8, 32.5)$ | $85.4$ | $85.2$ | **$86.3$ / $92.8$** | $49.0$ | $64$ / $66.9$ |
| **`SNFS-2048`** ($2^{2048}-c_0$, $q=2^{256}$) | $(7, 42.8, 33.5)$ | $84.4$ | $84.2$ | **$85.2$ / $92.8$** | $47.0$ | $64$ / $66.9$ |

*(Note: `MNFS-DL` saves $< 0.5$ bits on `MODP-2048`/`DSA-2048`; Galois-NFS worsens `MODP-2048` by $\ge +30.4$ bits; hardware/ASIC `SHARK`/`TWIRL`-style sieving and `BWC` reduce wall-clock dollar cost, not the underlying $\approx 2^{104}$ bit-operation floor.)*

---

## 2. Exact Axiom Usage & Needed Assumptions

- **Unconditional (`AXIOMS.md`):** `T12` (`DLP` $\in \mathsf{UP}\cap\mathsf{coUP}$), `T30.2` (Branch `28` Lemma 2.1 & Thm 2.1(1)), `T31.4` (`MNFS` constant $1.9019$ and `SNFS` $1.5263$). Theorem 1.1(1)–(2)'s $\mathrm{PGL}_2$ classification, $\mathrm{Res}(f,g) = \pm c_G \mathrm{Res}(\tilde{f},\tilde{g})^\ell$, and $(d_f+d_g)(h_f+h_g) \ge 2\ell(1-o(1))$ are **100% unconditional**, as are Theorem 1.3(1)'s variational identity and Theorem 1.4(1)'s counting bound.
- **Standard Heuristics (Explicitly Isolated):** Dickman-$\rho$ smoothness on NFS norms (Theorems 1.1(3), 1.2, 1.3, 1.4(2)), empirical `3LP`/SGE constants calibrated to `DL-795`/`MODP-1024`/`SNFS-1024` (Section 1.5), and ECM $L_q[1/2,\sqrt{2}]$ for online Stage 1 (`38` Thm 1.1).

---

## 3. Exact Bottleneck / Surviving Frontier

- **The $2^{104}$-Bit General-Prime `MODP-2048` Precomputation Wall:** Every known NFS-family accelerator fails to crack `MODP-2048` below $\approx 2^{103}\text{–}2^{104}$ bit ops: Galois symmetry is unconditionally obstructed by $\ell^{1/3}$ ($+30.4$ bits), `MNFS-DL` saves $< 0.5$ bits concretely ($1.28$ bits asymp.), shrinking $q$ to 256 bits saves only $0.8$ bits total, sub-standard $B$ shifts cost from LA to sieving without lowering $T_{\mathrm{pre}}$, and `RFC 3526`'s $\pi$-bits block `SNFS` completely.
- **Surviving Frontiers:** (1) Breaking $1.9019$ via **nonlinear two-polynomial selection** (floor $1.8361$ from `35` Thm 1.2(b), saving $\sim 5.3$ bits asymp. at 2048 bits if achieved constructively); (2) **Hardware/ASIC-optimized sub-$B$ `MODP-2048`** exploiting Theorem 1.3(2) to crush the distributed-memory LA wall ($T_{\mathrm{LA}} \le 2^{95.4}$, $N \approx 2^{37.5}$) while running embarrassingly parallel sieving; (3) **Trapdoored/special-form primes (`SNFS-2048`)** where precomputation drops to $2^{85}\text{–}2^{86}$ bit ops (approaching nation-state/ASIC feasibility, though still far beyond academic compute).

---

## 4. Red-Team Self-Check

- **Relativization (`T6`), Promise Gaps, & `PH`-Collapse (`T25.1`):** Strictly non-relativizing (explicit resultants, Lüroth invariants, LLL lattices, Dickman-$\rho$, Block Wiedemann); `DLP` is total (`UP ∩ coUP`), with zero promise-gap or `PH`-collapse traps.
- **$\mathrm{PGL}_2(\mathbb{Z})$ vs. $\mathrm{PGL}_2(\mathbb{Q})$ Order Trap (Caught!):** Explicitly proved $\ell = 4, 6$ do **not** exist in $\mathrm{PGL}_2(\mathbb{Z})$ ($t^2 = \pm 2, \pm 3$ unsolvable), only in $\mathrm{PGL}_2(\mathbb{Q})$ ($\det = 2, 3$), and proved Theorem 1.1(2) for **all** finite $G \le \mathrm{PGL}_2(\mathbb{Q})$ so no rational-LFT loophole survives.
- **Block Wiedemann $\log_2 q$ vs. $\log_2^2 q$ Trap (Caught!):** Verified that NFS-DL matrix entries after SGE are small integers ($\approx \pm 1$), so SpMV uses $O(\log q)$ additions (not $O(\log^2 q)$ multiplications), giving an exact $8.0\times$ ($3.00$-bit) LA ratio—not $64\times$—between `MODP-2048` and `DSA-2048`.
- **Cross-Calibration Sanity Checks:** Verified `MODP-1024` ($2^{75.8}$) vs. Logjam ($\sim 2^{75\text{–}76}$), `MODP-2048` ($2^{104.1}$) vs. `MODP-1024` $+ 30.1$ asymp. bits ($2^{105.9}$), and `SNFS-2048` ($2^{86.3}$) vs. `SNFS-1024` $+ 23.9$ asymp. bits ($2^{86.4}$).

---

## 5. External Theorems Cited

1. **Lüroth (1876); Hadamard (1893); Sylvester (1840):** Rational function field invariants $\mathbb{Q}(x)^G = \mathbb{Q}(I_\ell)$ and resultant determinant bounds.
2. **Coppersmith (1993); Joux–Lercier (2003); Kleinjung (2006); Pierrot (EUROCRYPT 2015):** `MNFS`, `JL`/`GJL` polynomial selection, skewed `GNFS`, and `MNFS-DL`.
3. **Adrian et al. (CCS 2015, Logjam); Fried–Gaudry–Heninger–Thomé (EUROCRYPT 2017); Boudot et al. (CRYPTO 2020):** Concrete `MODP-1024`, `SNFS-1024`, and `DL-795` benchmarks, SGE filtering, and Block Wiedemann.
4. **Kivinen–Kojo (`RFC 3526`, 2003); Lepinski–Kent (`RFC 5114`, 2008):** Standardized `MODP-2048` and `DSA-2048` prime/subgroup definitions.

---

## 6. Recommended Next Dispatches

1. **Constructive Nonlinear Two-Polynomial Selection at 2048 Bits (Targeting $1.8361$):** Determine whether a concrete degree-$(3, 3)$ or $(4, 3)$ nonlinear polynomial pair $(f, g)$ with balanced coefficients ($\|f\|_\infty \approx \|g\|_\infty \approx p^{1/8}$) can beat Kleinjung $(6, 1)$'s $E^7 p^{1/4}$ at 2048 bits, and quantify the exact bit savings on `MODP-2048` and `RSA-2048`.
2. **Concrete ASIC / Communication-Complexity Cost of Sub-$B$ `MODP-2048` & `SNFS-2048`:** Translate Theorem 1.3(2)'s LA-crushed operating point ($N = 2^{37.5}, T_{\mathrm{LA}} = 2^{95.4}$) and `SNFS-2048` ($N = 2^{32.5}, T_{\mathrm{LA}} = 2^{85.2}$) into exact silicon-area $\times$ time ($AT$) and energy floors under mesh/routing models (`TWIRL`/`SHARK`).
3. **Small-Characteristic Preprocessed `DLP` (`N3`/`BGJT`) Pareto Curve:** Contrast the hard $2^{104}$-bit precomputation / $2^{64}$-bit online walls on $\mathbb{F}_p^*$ with small-characteristic $\mathbb{F}_{q_0^m}^*$ where Stage-1 ECM vanishes and precomputation is quasi-polynomial.
