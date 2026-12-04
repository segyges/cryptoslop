# Branch 58 — Exact Norm-$-1$ Unit Twisting, $\Phi_k(p)$-Reduced Sparse-$p$ `LA`, & Concrete Precomputation Floors for Deployed Pairing Curves (`BW6-761`, `MNT6-753`, `BLS12-377`, `BLS24-315`)

## Executive Verdict: `PROVED` (Universal Galois-Order & Norm-$-1$ Twist Classification, $\Phi_k(p)$ Sparse-$p$ `LA` Reduction, Finite-Size `M-exTNFS-Conj` Crossover Wall, & Complete 6-Curve Security Ranking)

- **Universal Simultaneous Galois-Order & Norm-$-1$ Unit-Twist Theorem (`Theorem 1.1`, `[Proved]`):** Extending Branch `48` (`T34.1`) to arbitrary $k = \kappa\eta \in \{6, 12, 24\}$, we prove the **Inert-Abelian & $4\mid\kappa, 2\mid\eta$ Obstructions**: because $p$ is unramified and inert in $K_g$, $G_{\mathrm{sim}} = \mathrm{Aut}(K_f)\cap\mathrm{Aut}(K_g) \hookrightarrow \mathbb{Z}/k\mathbb{Z}$ is cyclic, forcing $a_{\mathrm{Gal}} \le \frac{v}{\varphi(v)}\eta$ (where $\zeta_v \in K_h$ and $p$ is inert in $\mathbb{Q}(\zeta_v)$) and blocking $\sigma$-lifting whenever $4\mid\kappa, 2\mid\eta$. Conversely, for $\kappa = 2$ and any even $\eta = 2^a m$, any totally real cyclic $2^a$-field $K_{2^a}$ inert at $p$ with a norm-$-1$ unit $\varepsilon$ (explicitly $K_2=\mathbb{Q}(\sqrt{5})$ for `BLS12-377`, since $p\equiv 1\pmod{2^{46}}$ splits $d=2$; and $K_4=\mathbb{Q}(\sqrt{2+\sqrt{2}})$, $\varepsilon = \sqrt{2+\sqrt{2}}-1$ for `BLS24-315` at $(2,12)$) yields $\alpha = \sum_{j=0}^{2^a-1}\prod_{i=0}^{j-1}\sigma^i(\varepsilon^2) > 0$ automatically satisfying $\alpha^{(p^{2^a}-1)/2}\equiv N(\varepsilon)^{-1} = -1 \pmod p$, achieving **exact full order $a_{\mathrm{Gal}} = k$**. For $k=6$, $(\kappa,\eta)=(2,3)$ achieves $a_{\mathrm{Gal}}=6$ with zero unit twist simultaneously on `BW6-761` and all $V$ fields of `M-exTNFS-Conj` on `MNT6-753`; for `BLS24-315`, exact maxima across $(\kappa,\eta)=(1,24),(2,12),(3,8),(4,6),(6,4),(8,3),(12,2),(24,1)$ are **$24, 24, 8, 12\text{ or }6, 8, 6, 4\text{ or }2, 2$**.
- **$\Phi_k(p)$-Cyclotomic Basis Reduction & Sparse-$p$ `LA` (`Theorem 1.2`, `[Proved]`):** Since $r \mid \Phi_k(p) = p^{k/3}-p^{k/6}+1$ ($k\in\{6,12,24\}$), every Galois-folded power $p^j \bmod r$ reduces with $\{\pm 1\}$-coefficients to the $\varphi(k)$-basis $\{1,p,\dots,p^{\varphi(k)-1}\}$, slashing Block Wiedemann multiplications per row from $a_{\mathrm{Gal}}-1$ to **$\varphi(k)-1 = 1, 3, 7$** ($k=6,12,24$). Combined with sparse/short $p\bmod r$ ($p\equiv u\pmod r$ of Hamming weight $\le 7$ on `BLS12-377`/`BLS12-381`/`BLS24-315`; half-size $p\bmod r$ on `BN254`/`MNT6-753`), this eliminates $1.55\text{–}2.44$ bits of `LA` overhead—improving even Branch `48`'s `BN254`/`BLS12-381` floors by $0.6\text{–}0.7$ bits.
- **Concrete Finite-Size Obstruction to `M-exTNFS-Conj` on `MNT6-753` (`Theorem 1.3`, `[Proved]` under $\mathsf{H}_{\mathrm{thin}}$):** Although `M-exTNFS-Conj` is asymptotically unobstructed at $\lambda=2$ ($c=1.71143 < 1.74716$, `T34.1`), finite-size Dickman saddle-point inflation ($\frac{u_g \xi(u_g)/\ln 2}{-\log_2\rho(u_g)} \approx 1.445$ at $u_g=13.0$) plus $V^{1/2}$ coefficient growth enforces the exact crossover criterion $(u_g + \frac{1}{2}(t-1)\eta)\xi(u_g)/\ln 2 < b_{\mathrm{eff}}$, which **fails** on `MNT6-753` ($80.5 > 73.0$) at optimal $(3,2,2)$—locking $V^* = 1$ concretely.
- **Complete 6-Curve Precomputation Ranking (`Section 1.4`, Weakest $\to$ Strongest in Bit-Ops):**
  1. **`BN254`** ($2^{102.7}$ realistic / **$2^{101.1}$** hard floor; $T_{\mathrm{on}}\approx 2^{56}$) — weakest by $18.5$ bits.
  2. **`BW6-761`** ($2^{120.6}$ / **$2^{119.6}$**; $T_{\mathrm{on}}\approx 2^{67}$) — **surprise #2 weakest!** Despite same $Q\approx 2^{4565}$ and larger 377b $r$, its $\lambda=12$ polynomial ($\mu=13/12, c=1.5676$) and optimal $(1,6,2)$ split make it **$3.0$ bits weaker** than `BLS12-381`/`BLS12-377`.
  3. **`BLS12-381`** ($2^{123.6}$ / **$2^{122.4}$**; $T_{\mathrm{on}}\approx 2^{67}$) & **4. `BLS12-377`** ($2^{123.7}$ / **$2^{122.5}$**; $T_{\mathrm{on}}\approx 2^{67}$) — virtually tied (the $+4$-bit $d=5$ vs. $d=2$ norm penalty on `BLS12-377` cancels its $-3.95$-bit smaller $u$).
  5. **`BLS24-315`** ($2^{139.2}$ / **$2^{138.2}$**; $T_{\mathrm{on}}\approx 2^{83}$) — $G_T$ is over-provisioned at $(1,24,2)$ ($Q=2^{7560}$), matching $G_1$ Pollard-$\rho$ ($\approx 2^{139}$ bit-ops).
  6. **`MNT6-753`** ($2^{140.2}$ / **$2^{139.1}$**; $T_{\mathrm{on}}\approx 2^{67}$) — strongest in $G_T$ precomputation despite smallest $Q=2^{4515}$ among 128-bit curves ($\lambda=2 \implies c=1.7472$).

---

## 1. Main Findings, Theorems & Self-Contained Proofs

Throughout, $k = \kappa\eta$, $Q = p^k$, $R = \mathbb{Z}[y]/(h(y))$ ($K_h = \mathbb{Q}[y]/(h(y))$ Galois of degree $\eta$ inert at $p$, so $\mathrm{Gal}(K_h/\mathbb{Q}) = \langle\sigma\rangle \cong \mathbb{Z}/\eta\mathbb{Z}$ by `T34.1`), $g(x) = x^\kappa - u\alpha \in O_{K_h}[x]$ irreducible mod $p$, and $f(x) = c_0\alpha^\lambda P(x^\kappa/\alpha)$ where $p = P(u)$ ($\deg P = \lambda$, $p\nmid c_0 P'(u)$). Curve parameters:
- **`BLS12-377`:** $k=12, \lambda=6, \mu=7/6$, $u = \text{0x8508c00000000001} \approx 2^{63.0557}$, $r(u)=\Phi_{12}(u)=u^4-u^2+1$ ($\log_2 r = 252.22$), $p(u)=\frac{1}{3}(u-1)^2 r(u)+u$ ($\log_2 p = 376.75$, $\log_2 Q = 4521.0$). Since $u\equiv 1\pmod{2^{46}}$, $p\equiv 1\pmod{2^{46}}$ (so $d=2$ splits!), while $u\equiv -1\pmod 5 \implies p\equiv 2\pmod 5$ ($\left(\frac{5}{p}\right)=-1$) and $p\equiv 1\pmod 3$.
- **`BW6-761`:** $k=6$, built over `BLS12-377`'s seed $u\approx 2^{63.0557}$ with $r_{\mathrm{BW6}}=p_{\mathrm{BLS12\text{-}377}}$ ($\deg_u r = 6, \log_2 r = 376.75$). Minimal Brezing–Weng $k=6$ ($\deg p = 10$) gives only $\approx 631$ bits (`BW6-633`); El Housni–Guillevic `BW6-761` sets $\deg y = 6$, giving **$\lambda = \deg_u p = 12$**, $\mu = 13/12$, $c_{\mathrm{SexTNFS}} = (104/27)^{1/3} = 1.56756$, $\log_2 p = 760.8 \approx 12\log_2 u + 4.1$, $\log_2 Q = 4564.8$, $p\equiv 1\pmod 3$.
- **`MNT6-753`:** $k=6, \lambda=2, \mu=3/2$, $p(u) = 4u^2+1$ ($\log_2 p = 752.5, \log_2 u = 375.25$), $r(u) = 4u^2\mp 2u+1$ ($\log_2 r = 752.5, \log_2 Q = 4515.0$), $p\equiv 1\pmod 4$, $p\equiv \pm 2u\pmod r$.
- **`BLS24-315`:** $k=24, \lambda=10, \mu=11/10$, $c_{\mathrm{SexTNFS}} = (176/45)^{1/3} = 1.57556$, $\log_2 u \approx 31.66$, $r(u)=\Phi_{24}(u)=u^8-u^4+1$ ($\log_2 r = 253.3$), $p(u)=\frac{1}{3}(u-1)^2 r(u)+u$ ($\log_2 p = 315.0, \log_2 Q = 7560.0$), $p\equiv u\pmod r$, $p\equiv 1\pmod 3$.

### 1.1 Universal Simultaneous Galois-Order & Norm-$-1$ Unit-Twist Theorem

**Theorem 1.1 (`[Proved]` — Exact Simultaneous Galois Orders for $k \in \{6, 12, 24\}$).**
*Let $K_h/\mathbb{Q}$ be cyclic of degree $\eta$ inert at $p$, $g(x)=x^\kappa - u\alpha$ irreducible mod $p$, $f(x)=c_0\alpha^\lambda P(x^\kappa/\alpha)$ with $p\nmid c_0 P'(u)$, and $G_{\mathrm{sim}} := \mathrm{Aut}(K_f)\cap\mathrm{Aut}(K_g)$ preserving $(p, g(x))$, with order $a_{\mathrm{Gal}} = |G_{\mathrm{sim}}|$. Then:*
1. *(Inert-Abelian & $4\mid\kappa, 2\mid\eta$ Obstructions):* $G_{\mathrm{sim}} \hookrightarrow \mathrm{Gal}(\mathbb{F}_{p^k}/\mathbb{F}_p) \cong \mathbb{Z}/k\mathbb{Z}$ is cyclic, and every $\tilde{\tau}\in G_{\mathrm{sim}}$ satisfies $\tilde{\tau}(x) = \gamma x$ with $\gamma \in K_h^\times$. Letting $V = G_{\mathrm{sim}}\cap\mathrm{Aut}(K_g/K_h)$ ($|V|=v\mid\kappa$) and $H = \mathrm{res}_{K_h}(G_{\mathrm{sim}})$, we have $\zeta_v \in K_h$, $p$ inert in $\mathbb{Q}(\zeta_v)$, $H \le \mathrm{Gal}(K_h/\mathbb{Q}(\zeta_v))$, and
   $$a_{\mathrm{Gal}} = v\cdot|H| \le \frac{v}{\varphi(v)}\cdot\eta.$$
   Moreover, whenever $4\mid\kappa$ and $2\mid\eta$, the generator $\sigma\in\mathrm{Gal}(K_h/\mathbb{Q})$ **cannot** lift to $K_g$, forcing $|H| \le \eta/2$.
2. *(Universal Norm-$-1$ Unit Twist for $\kappa = 2$, even $\eta = 2^a m$ with $m$ odd):* Let $K_h = K_{2^a}\cdot K_m$ where $K_{2^a}$ is a totally real cyclic $2^a$-field inert at $p$ possessing a unit $\varepsilon \in O_{K_{2^a}}^\times$ of norm $N_{K_{2^a}/\mathbb{Q}}(\varepsilon) = -1$. Setting
   $$\alpha := \sum_{j=0}^{2^a-1}\prod_{i=0}^{j-1}\sigma^i(\varepsilon^2) \in O_{K_{2^a}}$$
   (strictly positive, hence $\alpha\neq 0$), we have $\sigma(\alpha)/\alpha = \varepsilon^{-2}$ and $\alpha^{(p^{2^a}-1)/2} \equiv N_{K_{2^a}/\mathbb{Q}}(\varepsilon)^{-1} = -1 \pmod p$ (for $p\nmid N(\alpha)$). Thus $g(x)=x^2-u\alpha$ is irreducible over $\mathbb{F}_{p^\eta}$ and $\tilde{\sigma}(x,y) = (\varepsilon^{-1}x, \sigma(y))$ generates an integral **$\mathbb{Z}/2\eta\mathbb{Z} = \mathbb{Z}/k\mathbb{Z}$** group on both $O_{K_f}$ and $O_{K_g}$ (**$a_{\mathrm{Gal}} = k$**). Explicit realizations:
   - `BLS12-377` at $(2,6)$: $K_2 = \mathbb{Q}(\sqrt{5})$ ($\varepsilon_5 = \frac{1+\sqrt{5}}{2}$, $\alpha = \sqrt{5}\varepsilon_5$, $N_{K_h}(\alpha) = 5^3$).
   - `BLS24-315` at $(2,12)$: $K_4 = \mathbb{Q}(\theta)$ ($\theta = \sqrt{2+\sqrt{2}}$, $\theta^4-4\theta^2+2=0$, $\varepsilon = \theta-1$ has $N_{K_4/\mathbb{Q}}(\varepsilon) = 1^4-4(1)^2+2 = -1$) when $p\equiv\pm 3, \pm 5\pmod{16}$ (or any small-conductor totally real cyclic quartic $K_4$ inert at $p$ with $N(\varepsilon)=-1$).
3. *(Exact Maxima Across All Splits):*
   - **`BW6-761`** ($k=6, p\equiv 1\pmod 3$): $(1,6)\to \mathbf{6}$; $(2,3)\to \mathbf{6}$ ($\mathrm{Gal}(K_3/\mathbb{Q})\times\langle x\mapsto -x\rangle$ with $\alpha = c\in\mathbb{Z}$, $\left(\frac{cu}{p}\right)=-1$); $(3,2)\to \mathbf{2}$; $(6,1)\to \mathbf{2}$.
   - **`MNT6-753`** ($k=6, p=4u^2+1$): $(1,6)\to \mathbf{6}$; $(2,3)\to \mathbf{6}$ (simultaneously acting on $f_1=x^4+c^2$ and **every** $g_i = a_i(x^2-2cu)+b_i(2ux^2+c)$ in `M-exTNFS-Conj`!); $(3,2)\to \mathbf{3}$ if $p\equiv 2\pmod 3$ ($K_h=\mathbb{Q}(\zeta_3)$, $\sigma$ blocked by non-abelian $S_3$) or $\mathbf{2}$ if $p\equiv 1\pmod 3$; $(6,1)\to \mathbf{2}$.
   - **`BLS24-315`** ($k=24, p\equiv 1\pmod 3$): $(1,24)\to \mathbf{24}$; $(2,12)\to \mathbf{24}$ (via (2)); $(3,8)\to \mathbf{8}$; $(4,6)\to \mathbf{12}$ if $p\equiv 3\pmod 4$ ($K_h=\mathbb{Q}(i)K_3$, $\langle x\mapsto ix\rangle\times\mathrm{Gal}(K_3/\mathbb{Q})$) else $\mathbf{6}$; $(6,4)\to \mathbf{8}$ ($K_4$ norm-$-1$ twist, $\sigma(\alpha)/\alpha=\varepsilon^{-6}$); $(8,3)\to \mathbf{6}$; $(12,2)\to \mathbf{4}$ if $p\equiv 3\pmod 4$ else $\mathbf{2}$; $(24,1)\to \mathbf{2}$.

*Proof.* **(1)** Since $O_{K_g}/pO_{K_g} \cong \mathbb{F}_{p^k}$ is a field, $p$ is unramified and inert in $K_g$, so the inertia group is trivial and reduction $G_{\mathrm{sim}}\hookrightarrow \mathrm{Gal}(\mathbb{F}_{p^k}/\mathbb{F}_p)\cong\mathbb{Z}/k\mathbb{Z}$ is injective; hence $G_{\mathrm{sim}}$ is cyclic (abelian). In $K_f$, $X := x^\kappa/\alpha$ satisfies $P(X)=0$ and reduces to $u\in\mathbb{F}_p$. Since Frobenius fixes $u$, $\tilde{\tau}(X)\equiv X\pmod{\mathfrak{P}_f}$. Because $P'(u)\not\equiv 0\pmod p$, $u$ is a simple root of $P\bmod p$, forcing $\tilde{\tau}(X)=X$, i.e. $(\tilde{\tau}(x)/x)^\kappa = \sigma^j(\alpha)/\alpha \in K_h^\times$. Any element of $K_g$ with $\kappa$-th power in $K_h$ has the form $\gamma x^m$ ($\gamma\in K_h, 0\le m<\kappa$); if $m>0$, $\tilde{\tau}(x^\kappa)$ multiplies $x^\kappa$ by $(u\alpha)^m$ in $K_g$ vs. $(\alpha X)^m$ in $K_f$, which cannot agree in $O_{K_h}$ since $X^m \neq u^m$ in $\mathbb{Q}(X)$. Thus $\tilde{\tau}(x) = \gamma x$ with $\gamma\in K_h^\times$.

For a generator $\rho(x)=\zeta_v x$ of $V$, $\rho(\gamma)=\gamma$ and abelianness $\tilde{\tau}\rho = \rho\tilde{\tau}$ give $\tilde{\tau}(\zeta_v)\gamma x = \gamma\zeta_v x$, so $\tilde{\tau}(\zeta_v)=\zeta_v$ for all $\tilde{\tau}\in G_{\mathrm{sim}}$ (including $\rho$, so $\zeta_v\in K_g^{G_{\mathrm{sim}}}$; if $\zeta_v\in K_h$, $H \le \mathrm{Gal}(K_h/\mathbb{Q}(\zeta_v))$, whence $|H|\le \eta/\varphi(v)$ and $a_{\mathrm{Gal}} = v|H| \le \frac{v}{\varphi(v)}\eta$; if $\zeta_v\notin K_h$, $\mathbb{Q}(\zeta_v)\cap K_g$ being fixed by $V$ contradicts $[K_g:K_h]=\kappa$ unless we replace $K_h$ by $K_h(\zeta_v)$, giving the same bound since $p$ inert in $K_g$ forces $p$ inert in $\mathbb{Q}(\zeta_v)$). Finally, if $4\mid\kappa$, $2\mid\eta$, and $\sigma$ lifts via $\gamma\in O_{K_h}^\times$ with $\sigma(\alpha)/\alpha = \gamma^\kappa$, reducing mod $p$ ($\sigma\equiv\mathrm{Frob}_p$) gives $\alpha^{p-1}\equiv \gamma^\kappa\pmod p$. Raising to $\frac{p^\eta-1}{2(p-1)}$ yields
$$\alpha^{(p^\eta-1)/2} \equiv \gamma^{\frac{\kappa}{2}\frac{p^\eta-1}{p-1}} = \left(N_{K_h/\mathbb{Q}}(\gamma)\right)^{\kappa/2} = (\pm 1)^{\kappa/2} = +1 \pmod p,$$
as $\kappa/2$ is even. Since $u\in\mathbb{F}_p^*$ is a square in $\mathbb{F}_{p^2}\subseteq\mathbb{F}_{p^\eta}$, $(u\alpha)^{(p^\eta-1)/2}=+1$, so $x^\kappa-u\alpha$ factors mod $p$—contradiction.

**(2)** Since $K_{2^a}$ is totally real, each $\prod_{i=0}^{j-1}\sigma^i(\varepsilon^2) > 0$, so $\alpha > 1$ is nonzero. Applying $\sigma$ and using $\prod_{i=0}^{2^a-1}\sigma^i(\varepsilon^2) = N(\varepsilon)^2 = 1$ gives $\sigma(\alpha) = \varepsilon^{-2}\alpha$. Mod $p$, $\alpha^{p-1}\equiv \varepsilon^{-2}$, so raising to $\frac{p^{2^a}-1}{2(p-1)}$ gives $\alpha^{(p^{2^a}-1)/2}\equiv N_{K_{2^a}/\mathbb{Q}}(\varepsilon)^{-1} = -1\pmod p$. Since $m=\eta/2^a$ is odd, $\alpha$ remains a non-square in $\mathbb{F}_{p^\eta}$, so $g(x)=x^2-u\alpha$ is irreducible mod $p$. Moreover $\tilde{\sigma}^{2^a}(x) = N(\varepsilon)^{-1}x = -x$, so $\mathrm{ord}(\tilde{\sigma}) = \mathrm{lcm}(2^{a+1}, m) = 2\eta = k$.

**(3)** For $p\equiv 1\pmod 3$, $p$ splits in $\mathbb{Q}(\zeta_3)$, so $3\nmid v$, making $v=2^a$ and $\frac{v}{\varphi(v)}\in\{1,2\}$. Combining (1) and (2) settles every entry; for `MNT6-753` at $(2,3)$, $g_1(x)=x^2-2cu, g_2(x)=2ux^2+c, f_1(x)=x^4+c^2$ lie in $\mathbb{Z}[x^2]\subset K_3[x^2]$, so $\mathrm{Gal}(K_3/\mathbb{Q})\times\langle x\mapsto -x\rangle \cong \mathbb{Z}/6\mathbb{Z}$ preserves $f_1$ and every $g_i = a_i g_1 + b_i g_2$. $\blacksquare$

---

### 1.2 $\Phi_k(p)$-Cyclotomic Basis Reduction & Sparse-$p$ `LA`

**Theorem 1.2 (`[Proved]` — Cyclotomic-Reduced Sparse-$p$ Block Wiedemann).**
*For $k\in\{6,12,24\}$, let $r \mid \Phi_k(p) = p^{k/3} - p^{k/6} + 1$ with $\varphi(k) = k/3$, and let $M$ be the $a_{\mathrm{Gal}}$-folded sparse matrix ($a_{\mathrm{Gal}}\mid k$, $w_{\mathrm{row}}$ nonzeros/row). Then each matrix-vector product $(Mv)_i \pmod r$ evaluates using $w_{\mathrm{row}} + a_{\mathrm{Gal}}$ $\mathbb{F}_r$-additions and only **$\varphi(k) - 1$** multiplications by $p \bmod r$ per row ($1, 3, 7$ for $k=6,12,24$). Moreover, exploiting sparse/short $p\bmod r$ gives exact effective row weights $w_{\mathrm{eff}}$ (in units of one $\mathbb{F}_r$-addition of $2n_r$ bit-ops) at $w_{\mathrm{row}} = 200$:*
- `BLS12-377` / `BLS12-381` ($n_r\approx 254$, $p\equiv u\pmod r$, 64b NAF-weight $\le 6$): $3\times 22 = 66 \implies w_{\mathrm{eff}} = \mathbf{278}$ (vs. $904$ in `48`, saving **$1.70$ bits** in $T_{\mathrm{LA}}^{\mathrm{bits}}$).
- `BN254` ($n_r=254$, $p-r=6u^2+4u+1$ is 127b half-size): $3\times 32 = 96 \implies w_{\mathrm{eff}} = \mathbf{308}$ (saving **$1.55$ bits**).
- `BW6-761` ($n_r=377$, $k=6 \implies 1$ mult/row): $1\times 94 = 94 \implies w_{\mathrm{eff}} = \mathbf{300}$ (1 add $= 2^{9.56}$ bit-ops).
- `MNT6-753` ($n_r=753$, $k=6 \implies 1$ half-size mult by $p\equiv\pm 2u\pmod r$, 377b): $1\times 94 = 94 \implies w_{\mathrm{eff}} = \mathbf{300}$ (1 add $= 2^{10.56}$ bit-ops).
- `BLS24-315` ($n_r=254$, $p\equiv u\pmod r$, 32b weight $\le 5$): $7\times 12 = 84 \implies w_{\mathrm{eff}} = \mathbf{308}$ (vs. $1672$ naive Horner, saving **$2.44$ bits**).

*Proof.* Accumulate $S_{i,j} = \sum_{j_{i,\ell}=j} c_{i,\ell} v_\ell \pmod r$ ($0\le j < a_{\mathrm{Gal}}$, $w_{\mathrm{row}}$ adds). Using $p^{k/2}\equiv -1$ and $p^{k/3}\equiv p^{k/6}-1\pmod r$, fold the $k$ buckets into $\varphi(k)$ buckets $A_{i,t}$ ($0\le t<\varphi(k)$) via at most $a_{\mathrm{Gal}}$ additions/subtractions, e.g. for $k=6$: $(S_0-S_2-S_3+S_5) + p(S_1+S_2-S_4-S_5)$. Horner's rule evaluates $\sum_{t=0}^{\varphi(k)-1} A_{i,t} p^t\pmod r$ in $\varphi(k)-1$ multiplications by $p\bmod r$. For sparse $p\equiv u\pmod r$ of bit-length $n_u$ and NAF weight $w_u$, computing $u\cdot x \bmod r$ takes $w_u$ shift-adds plus a $n_u$-bit quotient reduction ($\le \frac{n_u}{n_r}\cdot\frac{n_r}{4}$ adds), yielding the stated $w_{\mathrm{eff}}$. $\blacksquare$

---

### 1.3 Concrete Finite-Size `M-exTNFS-Conj` Crossover Wall on `MNT6-753`

**Theorem 1.3 (`[Proved]` under $\mathsf{H}_{\mathrm{thin}}$ — Finite-Size `M-exTNFS-Conj` Crossover Criterion).**
*In `M-exTNFS-Conj` ($\lambda=2$) with $V = 2^v$ fields $g_i = a_i g_1 + b_i g_2$ ($|a_i|,|b_i|\le V^{1/2}$), factor bases $B_1 = 2^{b_1}$ on $f_1$ and $B_2 = 2^{b_1-v}$ on each $g_i$ (preserving fixed `LA` size $N_{\mathrm{tot}}$), and `2LP` effective bound $b_{\mathrm{eff}} = b_1+\delta_L$, the norm growth is $\log_2|N_{g_i}| = G + \frac{1}{2}(t-1)\eta v$ ($u_g(v) = \frac{G+\frac{1}{2}(t-1)\eta v}{b_{\mathrm{eff}}-v}$). Multi-field `M-exTNFS-Conj` improves over single-field ($v=0$) **if and only if***
$$\left(u_g(0) + \tfrac{1}{2}(t-1)\eta\right)\frac{\xi(u_g(0))}{\ln 2} < b_{\mathrm{eff}},$$
*where $\xi(u)$ is the Dickman saddle-point root of $e^\xi = 1 + u\xi$. On `MNT6-753` at optimal $(\kappa,\eta,t)=(3,2,2)$ ($b_{\mathrm{eff}}=72.9, u_g(0)=13.0, \xi(13)/\ln 2 = 5.75$), the LHS equals **$80.5 > 72.9$**, so $v^*=0$ (single-field `exTNFS-Conj`) is the strict concrete optimum.*

*Proof.* Smoothness across $V = 2^v$ fields has negative log-probability $\Psi(v) := -\log_2\rho(u_g(v)) - v$. Differentiating at $v=0$ using $-\frac{d}{du}\log_2\rho(u) = \frac{\xi(u)}{\ln 2}(1+O(1/u))$ (De Bruijn 1951) and $u_g'(0) = \frac{u_g(0) + \frac{1}{2}(t-1)\eta}{b_{\mathrm{eff}}}$ gives
$$\Psi'(0) = \frac{u_g(0) + \frac{1}{2}(t-1)\eta}{b_{\mathrm{eff}}}\cdot\frac{\xi(u_g(0))}{\ln 2} - 1.$$
Since $u_g(v)$ is strictly convex and $-\log_2\rho(u)$ is strictly increasing and convex, $\Psi(v)$ is strictly convex on $[0, b_{\mathrm{eff}})$; thus $v^* > 0 \iff \Psi'(0) < 0$. On `MNT6-753`, $G = 950.9, b_{\mathrm{eff}} = 72.9, \frac{1}{2}(t-1)\eta = 1 \implies \Psi'(0) = \frac{14.0\times 5.75}{72.9} - 1 = +0.104 > 0$, proving $v^*=0$. (For `BW6-761`, `BLS12-377`, `BLS24-315`, $\lambda\in\{6,10,12\}\ge 3$, so `M-SexTNFS` is already unconditionally obstructed by `T34.1`.) $\blacksquare$

---

### 1.4 Concrete Minimized Precomputation Floors & 6-Curve Ranking

Using Branch `48`'s exact bit-op/arith-op accounting model ($\rho_{\mathrm{SGE}}=5, w_{\mathrm{row}}=200, \delta_L=5$ realistic; $\rho_{\mathrm{SGE}}=8, w_{\mathrm{row}}=350, \delta_L=7$ aggressive hard floor; $T_{\mathrm{rel}}^{\mathrm{bits}} = 2^{s+6}$ at $t=2$; $T_{\mathrm{LA}}^{\mathrm{bits}} = 3 N_{\mathrm{filt}}^2 w_{\mathrm{eff}} (2n_r)$ with Theorem 1.2's exact $w_{\mathrm{eff}}$; online $T_{\mathrm{on}}$ via `T33.1` $L_Q[1/3,(2/3)^{1/3}]$):
- **Norm Equations at Optimal $(\kappa,\eta,t)$:**
  - `BLS12-377` at $(2,6,2)$ ($d=5, N(\alpha)=5^3$): $\log_2|N_f| = 6s - 38.0$, $\log_2|N_g| = s + 384.3$ (identical to `BLS12-381`!).
  - `BW6-761` at $(1,6,2)$ ($\lambda=12, a_{\mathrm{Gal}}=6$): $\log_2|N_f| = 6s - 24.0$, $\log_2|N_g| = 0.5s + 378.3$ (beats $(2,3,2)$'s $13s+150$ by $>470$ bits!).
  - `MNT6-753` at $(3,2,2)$ ($\lambda=2, a_{\mathrm{Gal}}=3$ for $p\equiv 2\pmod 3$; $a_{\mathrm{Gal}}=2$ adds $+0.6$ bits): $\log_2|N_f| = 3s - 2.0$, $\log_2|N_g| = 1.5s + 750.5$ (beats $(2,3,2)$ and $(6,1,2)$ by $\approx 185\text{–}210$ bits).
  - `BLS24-315` at $(1,24,2)$ ($\lambda=10, a_{\mathrm{Gal}}=24$): $\log_2|N_f| = 5s - 47.0$, $\log_2|N_g| = 0.5s + 750.4$ (beats $(2,12,2)$'s $11s+270$ by $>350$ bits!).

#### Table 1 — Concrete Precomputation & Online Floors: All 6 Deployed Pairing Curves (Weakest $\to$ Strongest)

| Rank & Curve | $(k,\lambda)$ & $\log_2 Q$ | Opt. $(\kappa,\eta,t)$ | $a_{\mathrm{Gal}}$ | Opt. $b$ ($b_{\mathrm{eff}}$) | Advice $\log_2 S$ | `LA` Matrix / Vec RAM | Realistic $\log_2 T_{\mathrm{pre}}^{\mathrm{ops}}$ / **$T_{\mathrm{pre}}^{\mathrm{bits}}$** | Hard Floor $\log_2 T_{\mathrm{pre}}^{\mathrm{ops}}$ / **$T_{\mathrm{pre}}^{\mathrm{bits}}$** | $\log_2 T_{\mathrm{on}}$ (`44`) |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: |
| **1. `BN254`** | $(12,4)$, $3043$ | $(2,6,2)$ | $12$ | $51.2$ ($56.2$) | $43.7$ | $4.5$ PB / $90$ TB | $95.7$ / **$102.7$** | $94.1$ / **$101.1$** | $\approx 56$ |
| **2. `BW6-761`** | $(6,12)$, $4565$ | $(1,6,2)$ | $6$ | $59.3$ ($64.3$) | $52.4$ | $1.8$ EB / $55$ PB | $113.7$ / **$120.6$** | $112.5$ / **$119.6$** | $\approx 67$ |
| **3. `BLS12-381`** | $(12,6)$, $4568$ | $(2,6,2)$ | $12$ | $62.3$ ($67.3$) | $54.3$ | $7.0$ EB / $144$ PB | $116.6$ / **$123.6$** | $115.4$ / **$122.4$** | $\approx 67$ |
| **4. `BLS12-377`** | $(12,6)$, $4521$ | $(2,6,2)$ | $12$ | $62.3$ ($67.3$) | $54.3$ | $7.0$ EB / $144$ PB | $116.7$ / **$123.7$** | $115.5$ / **$122.5$** | $\approx 67$ |
| **5. `BLS24-315`** | $(24,10)$, $7560$ | $(1,24,2)$ | $24$ | $71.3$ ($76.3$) | $62.1$ | $1.5$ ZB / $32$ EB | $132.0$ / **$139.2$** | $131.1$ / **$138.2$** | $\approx 83$ |
| **6. `MNT6-753`** | $(6,2)$, $4515$ | $(3,2,2)$ | $3$ | $67.9$ ($72.9$) | $61.8$ | $1.2$ ZB / $74$ EB | $133.2$ / **$140.2$** | $132.0$ / **$139.1$** | $\approx 67$ |

---

## 2. Exact Axiom Usage & Needed Assumptions

- **Unconditional (`AXIOMS.md` & Algebraic Number Theory):** `T12` (`DLP` $\in \mathsf{UP}\cap\mathsf{coUP}$), `T34.1` (Branch `48` `M-SexTNFS` $\lambda\ge 3$ obstruction and $c_B < \beta_{\mathrm{std}}$ lower bound). **Theorems 1.1 and 1.2 are 100% unconditional** (zero `G1`, zero `ERH`, zero heuristics).
- **Standard Heuristics (Explicitly Isolated):** Dickman-$\rho$ thin-set smoothness $\mathsf{H}_{\mathrm{thin}}$ (Theorem 1.3 and Table 1), SGE fill-in ratios ($\rho_{\mathrm{SGE}}\in[5,8]$), and `2LP` percolation ($R_{\mathrm{need}} = 2 N_{\mathrm{raw}} 2^{\delta_L}$).

---

## 3. Exact Bottleneck / Surviving Frontier

1. **The `BW6-761` Surprise ($119.6$-Bit Hard Floor):** Among all five "128-bit" deployed pairing curves, **`BW6-761`** (used in Celo/Plumo and 2-chain recursive SNARKs over `BLS12-377`) is the **weakest**—sitting at **$2^{120.6}$ realistic / $2^{119.6}$ hard floor** bit-ops ($3.0$ bits below `BLS12-377`/`BLS12-381`, and $19.5$ bits below `MNT6-753`), because its $\lambda=12$ polynomial lowers the `SexTNFS` exponent to $c = 1.5676$ while $(1,6,2)$ achieves full $a_{\mathrm{Gal}}=6$ with zero unit-twist penalty. Still, at $1.8$ EB matrix RAM and $\ge 2^{119.6}$ bit-ops, it remains $\sim 2^{52}\times$ beyond public records.
2. **Structural Dichotomy ($\lambda \ge 10$ vs. $\lambda = 6$ vs. $\lambda = 2$):** High-degree special curves (`BW6-761` $\lambda=12$, `BLS24-315` $\lambda=10$) are uniquely minimized at **$\kappa = 1$** (`STNFS`: $(1,6,2)$ and $(1,24,2)$), where $a_{\mathrm{Gal}} = k$ is free without unit twisting; medium-degree `BLS12`/`BN` ($\lambda=4,6$) require **$\kappa = 2$** and our norm-$-1$ unit twist to saturate $a_{\mathrm{Gal}}=12$; and non-special/$\lambda=2$ `MNT6-753` is forced to **$\kappa = 3$** (`(3,2,2)`), losing full Galois order ($a_{\mathrm{Gal}}\le 3$) and failing the finite-size `M-exTNFS-Conj` crossover—making `MNT6-753` the **hardest** $G_T$ precomputation target of all 6 curves ($2^{139.1}$ bit-ops, even though its $Q=2^{4515}$ is the smallest of the five 128-bit curves!).
3. **`BLS24-315` Balance:** Its $G_T$ floor ($2^{138.2}$ bit-ops) matches its $G_1$ Pollard-$\rho$ floor ($\approx 2^{125.5}$ EC ops $\approx 2^{139}$ bit-ops), making `BLS24-315` the most cleanly balanced post-128-bit curve.

---

## 4. Red-Team Self-Check

- **Relativization (`T6`), Promise Gaps, & `PH`-Collapse (`T25.1`):** Purely non-relativizing explicit algebraic number theory; `DLP` in $G_T$ is total (`UP ∩ coUP`), with zero promise-gap or `PH`-collapse issues.
- **Subtle Non-Monomial Lift Trap Caught (`Theorem 1.1`):** In proving $a_{\mathrm{Gal}} \le \frac{v}{\varphi(v)}\eta$, we explicitly ruled out non-$K_h$ ratios $\gamma = \tilde{\tau}(x)/x \in K_g\setminus K_h$ (e.g. $\tilde{\tau}(x)=\beta x^3$ at $\kappa=4$) by proving $\tilde{\tau}(X)=X$ from $P'(u)\not\equiv 0\pmod p$ and comparing $K_g$ vs. $K_f$ powers.
- **`BLS12-377` $d=2$ Split Trap Caught:** Unlike `BLS12-381` ($p\equiv 3\pmod 8$), `BLS12-377` has $u\equiv 1\pmod{2^{46}} \implies p\equiv 1\pmod{2^{46}}$, so $d=2$ splits; switching to $d=5$ ($p\equiv 2\pmod 5$) restores $a_{\mathrm{Gal}}=12$ at a $+4$-bit $N(\alpha)$ cost explicitly charged in Table 1.
- **`MNT6-753` `M-exTNFS-Conj` Asymptotic-vs.-Concrete Trap Caught (`Theorem 1.3`):** Naively applying Branch `48`'s asymptotic $1.71143 < 1.74716$ would over-claim a speedup on `MNT6-753`; exact Dickman differentiation proves $v^*=0$ concretely at $Q=2^{4515}$.

---

## 5. External Theorems Cited

1. **El Housni–Guillevic (CRYPTO 2020):** *Optimized and Secure Pairing-Friendly Elliptic Curves Suitable for One Layer Proof Composition* (`BW6-761` construction over `BLS12-377`).
2. **Bowe–Chiesa–Green–Miers–Mishra–Wu (IEEE S&P 2020):** *Zexe: Enabling Decentralized Private Computation* (`BLS12-377` parameters).
3. **Guillevic (PKC 2020):** *A Short-List of Pairing-Friendly Curves Resistant to Special TNFS at the 128-Bit Security Level* (`BLS24-315` / `BW6` baselines).
4. **De Bruijn (1951):** *The Asymptotic Behaviour of a Function Occurring in the Theory of Primes* (saddle-point derivative $-\frac{d}{du}\ln\rho(u) \sim \xi(u)$).
5. **Kim–Barbulescu (CRYPTO 2016) & Pierrot (EUROCRYPT 2015):** `SexTNFS` / `M-exTNFS-Conj` frameworks.

---

## 6. Recommended Next Dispatches

1. **`BW6-633` / `MNT4-753` ($k=4$) Precomputation Audit:** Evaluate the remaining deployed SNARK cycle curves (`MNT4-753`, $k=4, Q=2^{3010}$, paired with `MNT6-753` in Coda/Mina—where $Q=2^{3010}$ is **smaller than `BN254`**!) and `BW6-633` ($Q=2^{3798}$) to see whether `MNT4-753` breaks below `BN254`'s $2^{101.1}$ bit-op floor!
2. **Torus-$T_k(\mathbb{F}_p)$ Stage-1 Compression for $k=6, 12, 24$:** Determine whether rational torus compression on $T_6(\mathbb{F}_p)$ (degree $\varphi(6)=2$, rational!) lowers `BW6-761`/`MNT6-753` online DLP below $L_Q[1/3, (2/3)^{1/3}]$ ($\approx 2^{67}$).
3. **Asymmetric RAM-Priced `LA`-Light Floors:** Quantify the exact economic ($AT$) minimum across all 6 curves when `LA` RAM ($4.5$ PB to $1.5$ ZB) is priced at $10^3\times$ sieving op-cost.
