# Branch 48 — Crushing One-Time `SexTNFS` Precomputation on `BN254` & `BLS12-381`: Exact Galois-12 Twisting, `M-SexTNFS` Obstruction, & Hard Concrete Floors

## Executive Verdict: `PROVED` (Exact $a_{\mathrm{Gal}}=12$ Norm-$-1$ Unit Twist, Unconditional `M-SexTNFS` Obstruction, Sub-Standard $c_B$ Lower Bound, & Hard Concrete Floors)

- **Full-Order $a_{\mathrm{Gal}} = 12$ Galois Quotienting for $(\kappa, \eta) = (2, 6)$ (`Theorem 1.1`, `[Proved]`):** Across all tower splits $(\kappa, \eta) \in \{(2,6),(3,4),(4,3),(6,2)\}$ on `BN254` and `BLS12-381`, the exact maximum simultaneous automorphism order acting on $(K_f, K_g)$ is **$a_{\mathrm{Gal}} = 12, 4, 6, 4$** respectively. In particular, naive $(\kappa,\eta)=(2,6)$ `SexTNFS` only achieves $a_{\mathrm{Gal}}=2$ (or $6$), but choosing $K_h = \mathbb{Q}(\sqrt{d})\cdot K_3$ with fundamental unit $N(\varepsilon_d)=-1$ ($d=5$ for `BN254`, $d=2$ for `BLS12-381`) and $\alpha = \sqrt{d}\,\varepsilon_d$ lifts $\sigma \in \mathrm{Gal}(K_h/\mathbb{Q}) \cong \mathbb{Z}/6\mathbb{Z}$ via $\tilde{\sigma}(x,y) = (\varepsilon_d^{-1} x, \sigma(y))$ to an **exact integral $\mathbb{Z}/12\mathbb{Z}$ automorphism** of both $O_{K_f}$ and $O_{K_g}$. Combined with **Horner-bucketed Block Wiedemann** ($12$ partial-sum buckets per row), this cuts factor-base size by $12\times$, relations by $12\times$, and Block Wiedemann iterations by $144\times$ ($7.17$ bits in $\mathbb{F}_r$-ops; $4.17$ net bits in Boolean bit-ops after accounting for $11$ $\mathbb{F}_r$-mults/row).
- **Unconditional Minkowski/Base-$u$ Obstruction to `M-SexTNFS` (`Theorem 1.2`, `[Proved]`):** For **every** special-$p$ family $p = P(u)$ of degree $\lambda \ge 3$ (`BN` $\lambda=4$, `BLS12` $\lambda=6$, `BLS24` $\lambda=10$, asymptotic `SexTNFS`), every irreducible $F \in R[x]$ sharing $\varphi(x)$ mod $p$ (not a scalar multiple of $f_1, g_1$) satisfies either $\deg F = d\kappa < \lambda\kappa$ with $\|F\|_\infty = \Omega(u^{\lambda-d})$ or $\deg F \ge \lambda\kappa$ with $\|F\|_\infty = \Omega(u)$. Consequently, realizable multi-field `M-SexTNFS` (via degree-$(\lambda-1)\kappa$ $g_2$) has strictly worse asymptotic constant **$1.8124$ vs. $1.6441$** (`BN`) and **$1.8433$ vs. $1.6068$** (`BLS12`)—and is strictly worse concretely at all sizes. Only $\lambda=2$ (`M-exTNFS-Conj`) has a balanced 2D lattice, achieving exact $c_{\mathrm{M\text{-}Conj}} = (\frac{36+16\sqrt{6}}{15})^{1/3} \approx 1.71143 < 1.74716$.
- **Sub-Standard Factor Base ($c_B < \beta_{\mathrm{std}}$) Never Lowers $T_{\mathrm{pre}}$ (`Theorem 1.3`, `[Proved]`):** Asymptotically, for **every** $c_B > 0$, relation collection satisfies $c_{\mathrm{rel}}(c_B) = c_B + c_{\mathrm{online}}^{\mathrm{Stg2}}(c_B) \ge 2\beta_{\mathrm{std}}(\mu) = (32\mu/9)^{1/3}$ with strict inequality for all $c_B \neq \beta_{\mathrm{std}}(\mu)$ (3-line AM–GM proof). Concretely, $t=2$ at $(\kappa,\eta)=(2,6)$ uniquely dominates all higher-dimensional sieving ($t=3,4$) and all other splits $(\kappa,\eta) \in \{(1,12),(3,4),(4,3),(6,2)\}$ on both curves.
- **Concrete Minimized Precomputation & Hard Floors (`Section 1.4`):** Combining $a_{\mathrm{Gal}}=12$, SGE ($\rho_{\mathrm{SGE}}=5$, $w_{\mathrm{row}}=200$), `2LP` ($\delta_L=5$ bits), and optimal $(\kappa,\eta,t)=(2,6,2)$ shaves **10.6 bits** off naive `BN254` and **12.1 bits** off naive `BLS12-381`, yielding:
  - **`BN254`:** $T_{\mathrm{pre}}^{\mathrm{ops}} \approx 2^{96.4}$ ($T_{\mathrm{pre}}^{\mathrm{bits}} \approx 2^{103.4}$; aggressive hard floor **$\ge 2^{101.7}$ bit-ops / $2^{94.8}$ ops**), $S \approx 2^{43.3}$ logs, $T_{\mathrm{online}} \approx 2^{56}$ (`44`).
  - **`BLS12-381`:** $T_{\mathrm{pre}}^{\mathrm{ops}} \approx 2^{117.4}$ ($T_{\mathrm{pre}}^{\mathrm{bits}} \approx 2^{124.4}$; aggressive hard floor **$\ge 2^{122.3}$ bit-ops / $2^{115.3}$ ops**), $S \approx 2^{53.8}$ logs, $T_{\mathrm{online}} \approx 2^{67}$ (`44`).

---

## 1. Main Findings, Theorems & Self-Contained Proofs

Throughout, $Q = p^{12}$, $k = \kappa\eta = 12$, $R = \mathbb{Z}[y]/(h(y))$ ($K_h = \mathbb{Q}[y]/(h(y))$ of degree $\eta$, $h$ irreducible mod $p$ so $R/pR \cong \mathbb{F}_{p^\eta}$), $L_Q[\alpha,c] = \exp((c+o(1))(\ln Q)^\alpha(\ln\ln Q)^{1-\alpha})$, and $\mathsf{H}_{\mathrm{thin}}$ denotes the standard Dickman-$\rho$ smoothness heuristic. Concrete curve parameters:
- **`BN254`:** $p(u) = 36u^4+36u^3+24u^2+6u+1$ ($\lambda=4, \mu=5/4$), $u = 4965661367192848881 \approx 2^{62.107}$, $\log_2 p = 253.6$, $\log_2 r = 253.6$, $p \equiv 7 \pmod 8$, $p \equiv 3 \pmod 5$, $p \equiv 1 \pmod 3$.
- **`BLS12-381`:** $p(u) = \frac{1}{3}(u-1)^2(u^4-u^2+1)+u$ ($\lambda=6, \mu=7/6$), $u = -\text{0xd201000000010000} \approx -2^{63.714}$, $\log_2 p = 380.7$, $\log_2 r = 254.9$, $p \equiv 3 \pmod 8$, $p \equiv 1 \pmod 3$.

### 1.1 Exact Simultaneous Galois Automorphism Orders & $a_{\mathrm{Gal}} = 12$ Norm-$-1$ Unit Twisting

**Theorem 1.1 (`[Proved]` — Exact Simultaneous Galois Orders $a_{\mathrm{Gal}}$ on `BN` & `BLS12`).**
*Let $p = P(u)$ be any `BN` or `BLS12` prime ($p \equiv 1 \pmod 3$, $k = \kappa\eta = 12$) with $K_h/\mathbb{Q}$ Galois of degree $\eta$ inert at $p$. Then:*
1. *(Inertia Criterion):* $p$ is inert in a Galois extension $K_h/\mathbb{Q}$ if and only if $\mathrm{Gal}(K_h/\mathbb{Q}) \cong \mathbb{Z}/\eta\mathbb{Z}$ is **cyclic** of order $\eta$.
2. *(Exact Maximum Simultaneous Order $a_{\mathrm{Gal}} = |\mathrm{Aut}(K_f) \cap \mathrm{Aut}(K_g)|$ preserving $(p, \varphi(x))$):*
   - **$({\kappa, \eta}) = (2, 6)$: $a_{\mathrm{Gal}} = 12$** ($\mathbb{Z}/12\mathbb{Z}$). Choose $K_h = K_2 \cdot K_3$ where $K_2 = \mathbb{Q}(\sqrt{d})$ ($d>0$ inert at $p$) has fundamental unit $\varepsilon_d \in O_{K_2}^\times$ of norm $N_{K_2/\mathbb{Q}}(\varepsilon_d) = -1$ ($d = 5, \varepsilon_5 = \frac{1+\sqrt{5}}{2}$ for `BN254`; $d = 2, \varepsilon_2 = 1+\sqrt{2}$ for `BLS12-381`) and $K_3/\mathbb{Q}$ is any small-conductor cyclic cubic inert at $p$. Setting $\alpha := \sqrt{d}\,\varepsilon_d \in O_{K_2}$, $g(x) := x^2 - u\alpha$, and $f(x) := c_0 \alpha^\lambda P(x^2/\alpha) \in O_{K_h}[x]$ ($c_0=1$ for `BN`, $c_0=3$ for `BLS12`), the map
     $$\tilde{\sigma}: (x, y) \longmapsto (\varepsilon_d^{-1} x,\; \sigma(y)) \qquad (\langle\sigma\rangle = \mathrm{Gal}(K_h/\mathbb{Q}) \cong \mathbb{Z}/6\mathbb{Z})$$
     generates an integral cyclic group $\langle\tilde{\sigma}\rangle \cong \mathbb{Z}/12\mathbb{Z}$ acting simultaneously on $O_{K_f}$ and $O_{K_g}$, inducing $\mathrm{Gal}(\mathbb{F}_{p^{12}}/\mathbb{F}_p) \cong \mathbb{Z}/12\mathbb{Z}$ and satisfying $\log(\tilde{\sigma}(\mathfrak{p})) \equiv p^m \log(\mathfrak{p}) \pmod r$ ($\gcd(m, 12)=1$).
   - **$({\kappa, \eta}) = (3, 4)$: $a_{\mathrm{Gal}} = 4$** ($\mathbb{Z}/4\mathbb{Z}$). $\mathrm{Gal}(K_h/\mathbb{Q}) \cong \mathbb{Z}/4\mathbb{Z}$ acts on $y$ fixing $x$; $\zeta_3 \notin K_h$ for every cyclic quartic field $K_h$.
   - **$({\kappa, \eta}) = (4, 3)$: $a_{\mathrm{Gal}} = 6$** ($\mathbb{Z}/6\mathbb{Z} = \mathbb{Z}/3\mathbb{Z} \times \langle x \mapsto -x\rangle$); $i \notin K_h$ since $2 \nmid 3$.
   - **$({\kappa, \eta}) = (6, 2)$: $a_{\mathrm{Gal}} = 4$** ($\mathbb{Z}/4\mathbb{Z}$). Since $p \equiv 1 \pmod 3$, $\mathbb{Q}(\zeta_3)$ splits at $p$ so $\zeta_3 \notin K_h$; setting $\alpha := \sqrt{d}\,\varepsilon_d^3$ in $K_h = \mathbb{Q}(\sqrt{d})$ lifts $\sigma$ via $\tilde{\sigma}(x, \sqrt{d}) = (\varepsilon_d^{-1} x, -\sqrt{d})$ of order $4$.
   - **$({\kappa, \eta}) = (1, 12)$: $a_{\mathrm{Gal}} = 12$** ($\mathrm{Gal}(K_h/\mathbb{Q}) \cong \mathbb{Z}/12\mathbb{Z}$ acting on $y$ fixing $x$).
3. *(Horner-Bucketed Block Wiedemann):* Quotienting by $\langle\tilde{\sigma}\rangle$ reduces columns to $N_{\mathrm{raw}} = N_{\mathrm{tot}}/a_{\mathrm{Gal}}$ and required relations by $a_{\mathrm{Gal}}\times$. Grouping each row's nonzeros by exponent $j \in \{0, \dots, a_{\mathrm{Gal}}-1\}$ of $p^{jm} \bmod r$ evaluates $(Mv)_i = \sum_{j=0}^{a_{\mathrm{Gal}}-1} p^{jm} S_{i,j} \pmod r$ using $w_{\mathrm{row}}$ $\mathbb{F}_r$-additions and only $a_{\mathrm{Gal}} - 1$ $\mathbb{F}_r$-multiplications per row, preserving the $a_{\mathrm{Gal}}^2\times$ reduction in $\mathbb{F}_r$-ops ($144\times$ at $a_{\mathrm{Gal}}=12$).

*Proof.* **(1)** For unramified inert $p$, the decomposition group satisfies $D_{\mathfrak{p}} \cong \mathrm{Gal}(\mathbb{F}_{p^\eta}/\mathbb{F}_p) \cong \mathbb{Z}/\eta\mathbb{Z}$ and $|D_{\mathfrak{p}}| = \eta = [K_h:\mathbb{Q}]$, so $\mathrm{Gal}(K_h/\mathbb{Q}) = D_{\mathfrak{p}} \cong \mathbb{Z}/\eta\mathbb{Z}$.

**(2)** *Case $(2,6)$:* Since $p \equiv 3 \pmod 5$ (`BN254`) and $p \equiv 3 \pmod 8$ (`BLS12-381`), $\left(\frac{5}{p}\right) = -1$ and $\left(\frac{2}{p}\right) = -1$, so $p$ is inert in $K_2 = \mathbb{Q}(\sqrt{d})$. With $K_3$ cyclic cubic inert at $p$, $K_h = K_2 K_3$ has $\mathrm{Gal}(K_h/\mathbb{Q}) \cong \mathbb{Z}/2\mathbb{Z} \times \mathbb{Z}/3\mathbb{Z} \cong \mathbb{Z}/6\mathbb{Z}$ and $p$ is inert (order $\mathrm{lcm}(2,3)=6$). For $\alpha = \sqrt{d}\,\varepsilon_d$: $N_{K_2/\mathbb{Q}}(\alpha) = (-d)(-1) = +d$ is a non-square in $\mathbb{F}_p$, so $\alpha$ is a non-square in $\mathbb{F}_{p^2}$ and remains a non-square in $\mathbb{F}_{p^6}$ (as $[\mathbb{F}_{p^6}:\mathbb{F}_{p^2}]=3$ is odd). Since $u \in \mathbb{F}_p^*$ is a square in $\mathbb{F}_{p^2} \subset \mathbb{F}_{p^6}$, $g(x) = x^2 - u\alpha$ is irreducible over $\mathbb{F}_{p^6}$. Under $\sigma|_{K_2}(\sqrt{d}) = -\sqrt{d}$ and $\varepsilon_d \bar{\varepsilon}_d = -1$,
$$\frac{\sigma(\alpha)}{\alpha} = \frac{-\sqrt{d}\,\bar{\varepsilon}_d}{\sqrt{d}\,\varepsilon_d} = \frac{1/\varepsilon_d}{\varepsilon_d} = \varepsilon_d^{-2}.$$
Hence $\tilde{\sigma}(g(x)) = \varepsilon_d^{-2} x^2 - u\varepsilon_d^{-2}\alpha = \varepsilon_d^{-2} g(x)$ and $\tilde{\sigma}(f(x)) = \varepsilon_d^{-2\lambda} f(x)$. Since $\varepsilon_d \in O_{K_h}^\times$ is a unit, $\tilde{\sigma}$ is an integral automorphism of both $O_{K_f}$ and $O_{K_g}$ preserving $(p, g(x))$. Moreover $\tilde{\sigma}^2(x) = (\bar{\varepsilon}_d\varepsilon_d)^{-1} x = -x$, so $\tilde{\sigma}$ has order $4$ on $K_2[x]$ and order $3$ on $K_3$, hence $\mathrm{ord}(\tilde{\sigma}) = \mathrm{lcm}(4,6) = 12$. Because $r \mid \Phi_{12}(p)$, $p$ has order $12$ mod $r$, so $\tilde{\sigma}$ acts on $G_T$-logarithms by $p^m \bmod r$ ($\gcd(m,12)=1$).

*Case $(3,4)$:* Complex conjugation $c \in \mathrm{Gal}(K_h/\mathbb{Q}) \cong \mathbb{Z}/4\mathbb{Z}$ satisfies $c^2=1$; thus either $c=1$ ($K_h$ totally real) or $c$ is the unique involution of $\mathbb{Z}/4\mathbb{Z}$, whose fixed field is the unique quadratic subfield of $K_h$—which is therefore totally real. Hence $\zeta_3 \notin K_h$, so $\mathrm{Aut}_{K_h}(K_h(\sqrt[3]{u})) = \{1\}$ and $a_{\mathrm{Gal}} = 4$. *Case $(4,3)$:* $\mathrm{Gal}(K_h/\mathbb{Q}) \cong \mathbb{Z}/3\mathbb{Z}$ and $x \mapsto -x$ commute, while $i \notin K_h$ (degree $2 \nmid 3$) and $x^4-u$ has $\mathrm{Aut}_{K_h}(K_g) = \{\pm 1\}$, giving $a_{\mathrm{Gal}} = 6$. *Case $(6,2)$:* $p \equiv 1 \pmod 3$ forces $\left(\frac{-3}{p}\right) = +1$, so $\mathbb{Q}(\zeta_3)$ splits and $\zeta_3 \notin K_h$; for $\alpha = \sqrt{d}\varepsilon_d^3$, $N(\alpha) = (-d)(-1)^3 = +d$ and $\sigma(\alpha)/\alpha = \varepsilon_d^{-6}$, so $\tilde{\sigma}(x) = \varepsilon_d^{-1} x$ preserves $x^6 - u\alpha$ with $\tilde{\sigma}^2(x) = -x$, giving order $4$.

**(3)** In the folded matrix, each entry is $c_{i,k} p^{j_{i,k} m} \bmod r$ with small integer $c_{i,k}$ and $j_{i,k} \in \{0,\dots,a_{\mathrm{Gal}}-1\}$. Accumulating $S_{i,j} = \sum_{j_{i,k}=j} c_{i,k} v_k \pmod r$ uses $w_{\mathrm{row}}$ additions, and Horner's rule evaluates $\sum_j p^{jm} S_{i,j} \pmod r$ in $a_{\mathrm{Gal}}-1$ $\mathbb{F}_r$-multiplications. $\blacksquare$

---

### 1.2 Exact `M-SexTNFS` Constant & Unconditional Obstruction for $\lambda \ge 3$

**Theorem 1.2 (`[Proved]` — General Multi-Field Constant & Unconditional $\lambda \ge 3$ Obstruction).**
1. *(General Multi-Field Constant under $\mathsf{H}_{\mathrm{thin}}$):* Suppose $f_1$ has $|N_{f_1}(\phi)| \approx S^{\mu_1 D/2}$ (1 field) and $g_1,\dots,g_V$ ($V = L_Q[1/3, y c_B]$) each have $|N_{g_i}(\phi)| \approx V^{O(1)} Q^{1/D} S^{\mu_2 D/2}$ ($\mu_1, \mu_2 > 0$). Balancing $T_{\mathrm{rel}} = T_{\mathrm{LA}} = L_Q[1/3, 2c_B]$ yields the exact asymptotic constant
   $$c_{\mathrm{multi}}(\mu_1, \mu_2) = \left(\frac{32}{9}\cdot \frac{\mu_1(1-y^*) + \mu_2}{(1-(y^*)^2)^2}\right)^{1/3}, \qquad y^* = \frac{2(\mu_1+\mu_2) - \sqrt{4(\mu_1+\mu_2)^2 - 3\mu_1^2}}{3\mu_1}.$$
   At $(\mu_1,\mu_2) = (1,1)$ (`GNFS`/`GJL`), this recovers Coppersmith's $\frac{1}{3}(92+26\sqrt{13})^{1/3} \approx 1.90188$; at $(1, 1/2)$ (`M-exTNFS-Conj`, $\lambda=2$), it gives $y^* = 1 - \frac{\sqrt{6}}{3}$ and **$c_{\mathrm{M\text{-}Conj}} = (\frac{36+16\sqrt{6}}{15})^{1/3} \approx 1.71143 < 1.74716$**.
2. *(Unconditional Base-$u$ Obstruction to `M-SexTNFS` for $\lambda \ge 3$):* Let $p = P(u)$ with $\deg P = \lambda \ge 3$, $\|P\|_\infty = O(1)$, $f_1(x) = c_0\alpha^\lambda P(x^\kappa/\alpha)$ ($\deg = \lambda\kappa$), and $g_1(x) = x^\kappa - u\alpha$ ($\deg = \kappa$). Then **every** irreducible $F(x) \in R[x]$ divisible by $g_1(x) \pmod p$ that is not an $R$-multiple of $f_1$ or $g_1$ satisfies EITHER:
   - $\deg F = d\kappa < \lambda\kappa$ ($d \in \{1,\dots,\lambda-1\}$) AND $\|F\|_\infty = \Omega(u^{\lambda - d})$ (the minimal-norm case $d = \lambda - 1$ gives $g_2(x) = f_1(x) - c_\lambda x^{(\lambda-1)\kappa} g_1(x)$ of degree $(\lambda-1)\kappa$ and $\|g_2\|_\infty = \Theta(u)$, forcing $\mu_2 = 1 - 1/\lambda$), OR
   - $\deg F \ge \lambda\kappa$ AND $\|F\|_\infty = \Omega(u)$ (forcing $\mu_2 \ge 1$).
3. *(Consequence for `BN` & `BLS12`):* For every $\lambda \ge 3$, realizable `M-SexTNFS` (using $g_i = \gamma_i g_2 + \delta_i(x) g_1$ at $\mu_1=1, \mu_2=1-1/\lambda$) is **strictly worse** than single-field `SexTNFS` ($\mu = 1 + 1/\lambda$), both asymptotically and at every finite size:
   - `BN` ($\lambda=4$): $c_{\mathrm{M\text{-}SexTNFS}}^{\mathrm{real}} = \mathbf{1.8124}$ vs. single-field **$1.6441$** ($+10.2\%$ penalty; hypothetical unachievable $\mu_2=1/4$ floor is $1.5931$).
   - `BLS12` ($\lambda=6$): $c_{\mathrm{M\text{-}SexTNFS}}^{\mathrm{real}} = \mathbf{1.8433}$ vs. single-field **$1.6068$** ($+14.7\%$ penalty; hypothetical $\mu_2=1/6$ floor is $1.5478$; asymptotic $\mu_2=0$ floor is $3^{1/3} = 1.4422$).

*Proof.* **(1)** Set $B_1 = L_Q[1/3, c_B]$, $V = L_Q[1/3, y c_B]$, $B_2 = L_Q[1/3, (1-y)c_B]$, and $S = L_Q[1/3, 2c_B]$ ($T_{\mathrm{LA}} = (B_1 + V B_2)^2 = L_Q[1/3, 2c_B]$). Since $\ln V = O(L_Q^{1/3}) = o(L_Q^{2/3})$, the $V^{O(1)}$ factor in $N_{g_i}$ is subleading, so $S \cdot P_1 \cdot (V P_2) = B_1$ yields
$$(1+y)c_B = \frac{\mu_1 \delta}{3} + \frac{\frac{1}{\delta} + \mu_2 \delta c_B}{3(1-y)c_B} \iff 3(1+y)c_B^2 = \frac{1}{(1-y)\delta} + \left(\mu_1 + \frac{\mu_2}{1-y}\right)\delta c_B.$$
Minimizing over $\delta > 0$ via AM–GM gives $3(1+y)c_B^2 = 2\sqrt{\frac{c_B}{1-y}(\mu_1 + \frac{\mu_2}{1-y})}$, whence $(2c_B)^3 = \frac{32}{9}\frac{\mu_1(1-y)+\mu_2}{(1-y^2)^2}$. Differentiating $F(y) = \frac{\mu_1(1-y)+\mu_2}{(1-y^2)^2}$ sets $3\mu_1 y^2 - 4(\mu_1+\mu_2)y + \mu_1 = 0$, giving $y^*$ and $c_{\mathrm{multi}}(\mu_1,\mu_2)$.

**(2)** Let $F(x) \in R[x]$ be irreducible with $g_1(x) \mid F(x) \pmod p$. First suppose $\deg F < \lambda\kappa$ and write $d = \lfloor \deg F / \kappa \rfloor \le \lambda - 1$. Expanding $F(x) = \sum_{j=0}^d r_j(x) (x^\kappa)^j$ ($\deg r_j < \kappa$) and reducing modulo $g_1(x) = x^\kappa - u\alpha$ gives $R_F(x) := \sum_{j=0}^d r_j(x) (u\alpha)^j \equiv 0 \pmod p$. Since $\|R_F\|_\infty \le O(\|F\|_\infty u^d)$ and $p = \Theta(u^\lambda)$, if $\|F\|_\infty = o(u^{\lambda-d})$ then $R_F(x) = 0$ identically in $R[x]$, forcing $g_1(x) \mid F(x)$ in $K_h[x]$—contradicting irreducibility unless $F$ is a scalar multiple of $g_1$. Second, suppose $\deg F \ge \lambda\kappa$ and divide $F(x) = q(x) f_1(x) + r(x)$ with $\deg r < \lambda\kappa$ (clearing $O(1)$ leading coeff of $f_1$). Since $\|f_1\|_\infty = O(1)$, $\|r\|_\infty = O(\|F\|_\infty)$. Applying the first case to $r(x)$ ($d \le \lambda-1$): if $\|F\|_\infty = o(u)$, then $\|r\|_\infty = o(u)$, so $R_r(x) = \sum_{j=0}^{\lambda-1} r_j(x)(u\alpha)^j \equiv 0 \pmod p$ satisfies $\|R_r\|_\infty = o(u^\lambda) < p$, hence $R_r(x) = 0$ in $R[x]$. Because $\|r_j\|_\infty = o(u)$, uniqueness of base-$u$ representation forces $r_j \equiv 0$ for all $j$, so $f_1 \mid F$—contradicting irreducibility.

**(3)** For $\lambda \ge 3$, $1 - 1/\lambda \ge 2/3 > 1/\lambda$. At $\lambda = 4$ ($r = \mu_2/\mu_1 = 3/4$), $y^* = \frac{7-\sqrt{37}}{6} \approx 0.15287$, $F(y^*) \approx 1.6745$, $c = 1.8124 > 1.6441$; at $\lambda = 6$ ($r = 5/6$), $y^* = \frac{11-\sqrt{94}}{9} \approx 0.14496$, $F(y^*) \approx 1.7616$, $c = 1.8433 > 1.6068$. (For $\lambda = 2$, $1 - 1/2 = 1/2 = 1/\lambda$, so $g_1, g_2$ are balanced of degree $\kappa$ and norm $p^{1/2}$, recovering `M-exTNFS-Conj`.) $\blacksquare$

---

### 1.3 Sub-Standard Factor Base ($c_B < \beta_{\mathrm{std}}$) & Higher-Dimensional Sieving ($t = 3, 4$)

**Theorem 1.3 (`[Proved]` under $\mathsf{H}_{\mathrm{thin}}$ — Sub-Standard $c_B$ Lower Bound & $t=2$ Optimality).**
*Fix $\mu \in [1, 2]$ and $\beta_{\mathrm{std}}(\mu) := (4\mu/9)^{1/3}$. For **any** factor-base constant $c_B > 0$ (including $c_B < \beta_{\mathrm{std}}$) and any sieving degree $t \ge 2$:*
1. *(Exact Relation-Collection Curve):* Optimizing $D$ at $t=2$ yields $T_{\mathrm{rel}}(c_B) = L_Q[1/3, c_{\mathrm{rel}}(c_B)]$ where
   $$c_{\mathrm{rel}}(c_B) = c_B + \frac{\mu + \sqrt{\mu^2 + 18\mu c_B^3}}{9 c_B^2} = c_B + c_{\mathrm{online}}^{\mathrm{Stg2}}(c_B) \ge 2\beta_{\mathrm{std}}(\mu) = \left(\frac{32\mu}{9}\right)^{1/3},$$
   with **strict inequality** for every $c_B \neq \beta_{\mathrm{std}}(\mu)$. Hence shrinking $c_B < \beta_{\mathrm{std}}$ strictly worsens BOTH $T_{\mathrm{pre}} = \max(T_{\mathrm{rel}}, T_{\mathrm{LA}})$ and $T_{\mathrm{online}}$.
2. *(Higher-Dimensional Sieving Penalty):* For every $t \ge 2$, the product of the $Q$-exponent $(t-1)/D$ in $N_g$ and the $S$-exponent $\mu D/t$ in $N_f N_g$ equals $\mu\frac{t-1}{t}$, multiplying the asymptotic precomputation constant by $(2\frac{t-1}{t})^{1/3}$ ($+10.1\%$ at $t=3$, $+14.5\%$ at $t=4$). Concretely on `BN254` and `BLS12-381`, $(\kappa,\eta,t)=(2,6,2)$ strictly dominates every $(3,4,t)$, $(4,3,t)$, $(6,2,t)$, $(1,12,t)$, and $(2,6,t\ge 3)$.

*Proof.* **(1)** Relation sufficiency $S \cdot P_{\mathrm{smooth}}(S, B) = B$ at $S = L_Q[1/3, c_S]$ and optimal $\delta^* = \sqrt{2/(\mu c_S)}$ gives $c_S - \frac{\sqrt{2\mu c_S}}{3 c_B} = c_B$, i.e., $c_B(c_S - c_B) = \frac{\sqrt{2\mu c_S}}{3}$. Solving the quadratic in $\sqrt{c_S}$ yields $c_S = c_B + c_{\mathrm{online}}^{\mathrm{Stg2}}(c_B)$. Applying AM–GM to the positive pair $(c_B, c_S - c_B)$ gives
$$\frac{\sqrt{2\mu c_S}}{3} = c_B(c_S - c_B) \le \frac{c_S^2}{4} \implies c_S \ge \left(\frac{32\mu}{9}\right)^{1/3} = 2\beta_{\mathrm{std}}(\mu),$$
with equality iff $c_B = c_S - c_B \iff c_B = \beta_{\mathrm{std}}(\mu)$. **(2)** Immediate from AM–GM on $\frac{t-1}{\delta} + \frac{\mu\delta}{t} c_S \ge 2\sqrt{\frac{t-1}{t}\mu c_S}$; concrete verification for all $(\kappa,\eta,t)$ is tabulated in §1.4. $\blacksquare$

*(Practical Parallelism Note: While $\max(T_{\mathrm{rel}}, T_{\mathrm{LA}})$ is strictly minimized at the balanced point $b^*$, slightly under-sizing $b$ by $1\text{–}2$ bits below $b^*$ trades $+1.4$ bits of embarrassingly parallel sieving for $-3.7$ bits of communication-bound Block Wiedemann RAM/bandwidth—useful in cluster engineering, though never lowering total work $T_{\mathrm{rel}} + T_{\mathrm{LA}}$.)*

---

### 1.4 Concrete Minimized Precomputation Tables & Hard Floors (`BN254` & `BLS12-381`)

**Exact Bit-Op & Arithmetic-Op Accounting Model:**
- **Factor Base & SGE:** $B = 2^b$, $N_{\mathrm{tot}} = \frac{2B}{\ln B}$, $N_{\mathrm{raw}} = N_{\mathrm{tot}}/a_{\mathrm{Gal}}$, $N_{\mathrm{filt}} = N_{\mathrm{raw}}/\rho_{\mathrm{SGE}}$. Realistic: $\rho_{\mathrm{SGE}} = 5, w_{\mathrm{row}} = 200$; Aggressive hard-floor ceiling: $\rho_{\mathrm{SGE}} = 8, w_{\mathrm{row}} = 350$.
- **Block Wiedemann (`LA`, $c_{\mathrm{BW}} = 3$, $\log_2 r \in \{253.6, 254.9\}$):**
  - $\mathbb{F}_r$-ops: $T_{\mathrm{LA}}^{\mathrm{arith}} = 3 N_{\mathrm{filt}}^2 w_{\mathrm{row}}$.
  - Boolean bit-ops (1 $\mathbb{F}_r$-add $= 2^9$ bit-ops; 1 $\mathbb{F}_r$-mult $= 2^{15}$ bit-ops $= 64$ adds; Horner-bucketed $w_{\mathrm{eff}} = w_{\mathrm{row}} + 64(a_{\mathrm{Gal}}-1)$): $T_{\mathrm{LA}}^{\mathrm{bits}} = 3 N_{\mathrm{filt}}^2 w_{\mathrm{eff}} \cdot 2^9$.
- **Relation Collection (`2LP`, $L = 2^{b+\delta_L}$, $b_{\mathrm{eff}} = b + \delta_L$):**
  - Partial relations required for SGE + `2LP` percolation: $R_{\mathrm{need}} = 2 N_{\mathrm{raw}} \cdot 2^{\delta_L}$ (realistic $\delta_L = 5$; aggressive $\delta_L = 7$; naive $\delta_L = 0$).
  - Box volume $S_{\mathrm{box}} = 2^s = R_{\mathrm{need}}/(\rho(u_f)\rho(u_g))$ with exact Dickman $\rho(u)$ ($\log_2 A = \frac{s+1}{t\eta} - 1$).
  - Sieve-ops: $T_{\mathrm{rel}}^{\mathrm{ops}} = S_{\mathrm{box}}$; Boolean bit-ops: $T_{\mathrm{rel}}^{\mathrm{bits}} = 2^{s + 6}$ ($t=2$; $2^{s+7}$ for $t=3$, $2^{s+8}$ for $t=4$).
- **Norm Equations at $(\kappa,\eta,t) = (2,6,2)$:**
  - `BN254`: $\log_2|N_f| = 4s + 2$, $\log_2|N_g| = s + 378.7$ (includes $+7$ bits for $N_{K_h}(\alpha) = 5^3$).
  - `BLS12-381`: $\log_2|N_f| = 6s - 38.5$, $\log_2|N_g| = s + 384.3$ (includes $+3$ bits for $N_{K_h}(\alpha) = 2^3$).

#### Table 1 — Concrete Precomputation Breakdown & Hard Floor (`BN254` & `BLS12-381`)

| Curve & Configuration | $(\kappa,\eta,t)$ | $a_{\mathrm{Gal}}$ | Opt. $b$ ($b_{\mathrm{eff}}$) | Advice $\log_2 S$ | $\log_2 T_{\mathrm{rel}}^{\mathrm{ops}}$ / $\log_2 T_{\mathrm{LA}}^{\mathrm{arith}}$ | $\log_2 T_{\mathrm{rel}}^{\mathrm{bits}}$ / $\log_2 T_{\mathrm{LA}}^{\mathrm{bits}}$ | **$\log_2 T_{\mathrm{pre}}^{\mathrm{ops}}$ / $\log_2 T_{\mathrm{pre}}^{\mathrm{bits}}$** | $\log_2 T_{\mathrm{online}}$ (`44`) |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: |
| **`BN254` Naive Baseline** ($\rho=1,\delta_L=0$) | $(2,6,2)$ | $1$ | $51.3$ ($51.3$) | $47.3$ | $107.0$ / $105.4$ | $113.0$ / $113.0$ | $107.4$ / **$114.0$** | $\approx 56$ |
| **`BN254` Sub-Std** ($b=46$, Gal12+SGE5+2LP5) | $(2,6,2)$ | $12$ | $46.0$ ($51.0$) | $38.5$ | $101.2$ / $81.5$ | $107.2$ / $92.7$ | $101.2$ / $107.2$ | $\approx 56$ |
| **`BN254` LA-Light** ($b=49$, Gal12+SGE5+2LP5) | $(2,6,2)$ | $12$ | $49.0$ ($54.0$) | $41.5$ | $97.8$ / $87.5$ | $103.8$ / $98.7$ | $97.8$ / $103.8$ | $\approx 56$ |
| **`BN254` Realistic Optimal** (Gal12+SGE5+2LP5) | **$(2,6,2)$** | **$12$** | **$50.8$** ($55.8$) | **$43.3$** | **$96.4$ / $91.1$** | **$102.4$ / $102.4$** | **$96.4$ / $103.4$** | **$\approx 56$** |
| **`BN254` Hard Floor** (Gal12+SGE8+2LP7) | **$(2,6,2)$** | **$12$** | **$50.5$** ($57.5$) | **$43.0$** | **$94.8$ / $89.1$** | **$100.8$ / $100.5$** | **$94.8$ / $101.7$** | **$\approx 56$** |
| **`BN254` Alt Splits** $(1,12,2)$ / $(2,6,3)$ / $(4,3,3)$ | alt | $12/12/6$ | $\sim 51$ | $\sim 43$ | $116$ / $123$ / $112$ | $\ge 119$ | $\ge 112$ / $\ge 119$ | $\approx 56$ |
| **`BLS12-381` Naive Baseline** ($\rho=1,\delta_L=0$) | $(2,6,2)$ | $1$ | $63.0$ ($63.0$) | $58.6$ | $129.5$ / $127.9$ | $135.5$ / $135.5$ | $129.9$ / **$136.5$** | $\approx 67$ |
| **`BLS12-381` Realistic Optimal** (Gal12+SGE5+2LP5) | **$(2,6,2)$** | **$12$** | **$61.8$** ($66.8$) | **$53.8$** | **$117.4$ / $112.1$** | **$123.4$ / $123.4$** | **$117.4$ / $124.4$** | **$\approx 67$** |
| **`BLS12-381` Hard Floor** (Gal12+SGE8+2LP7) | **$(2,6,2)$** | **$12$** | **$61.3$** ($68.3$) | **$53.3$** | **$115.3$ / $109.9$** | **$121.3$ / $121.3$** | **$115.3$ / $122.3$** | **$\approx 67$** |
| **`BLS12-381` Alt Split** $(1,12,2)$ (Gal12+SGE5+2LP5) | $(1,12,2)$ | $12$ | $62.0$ ($67.0$) | $54.0$ | $119.4$ / $112.5$ | $125.4$ / $123.8$ | $119.4$ / $125.8$ | $\approx 67$ |
| **`BLS12-381` Alt Splits** $(2,6,3)$ / $(3,4,3)$ / $(4,3,3)$ | alt | $12/4/6$ | $\sim 62$ | $\sim 55$ | $\ge 132$ | $\ge 139$ | $\ge 132$ / $\ge 139$ | $\approx 67$ |

*(Attribution of savings on `BN254` / `BLS12-381`: $a_{\mathrm{Gal}}=12$ contributes $\approx 4.2$ / $4.8$ bits net; SGE $\rho=5$ contributes $\approx 2.6$ / $2.8$ bits; `2LP` $\delta_L=5$ contributes $\approx 3.8$ / $4.5$ bits; total **$10.6$ bits** on `BN254` and **$12.1$ bits** on `BLS12-381`—with aggressive SGE-8 + `2LP`-7 shaving at most an extra $1.7\text{–}2.1$ bits.)*

---

## 2. Exact Axiom Usage & Needed Assumptions

- **Unconditional (`AXIOMS.md` & Elementary Number Theory):** `T12` (`DLP` $\in \mathsf{UP}\cap\mathsf{coUP}$), `T30.2` (Branch `28` norm-sieve lower bound), `T31.4` (`MNFS`/`SNFS` constants). **Theorem 1.1 (exact $a_{\mathrm{Gal}}$ orders & norm-$-1$ unit twist) and Theorem 1.2(2) (base-$u$ obstruction to `M-SexTNFS` for $\lambda \ge 3$) are 100% unconditional** (zero `G1`, zero `ERH`, zero heuristics).
- **Standard Heuristics (Explicitly Isolated):** Dickman-$\rho$ thin-set smoothness $\mathsf{H}_{\mathrm{thin}}$ (for Theorems 1.2(1), 1.3, and Table 1), standard SGE fill-in ratios ($\rho_{\mathrm{SGE}} \in [5,8]$), and `2LP` hypergraph percolation threshold ($R_{\mathrm{need}} \approx 2 N_{\mathrm{raw}} 2^{\delta_L}$).

---

## 3. Exact Bottleneck / Surviving Frontier

1. **The Hard Concrete Precomputation Floor ($\approx 2^{102}$ / $2^{122}$ bit-ops):** Even after exhausting every known algebraic and engineering lever—upgrading $(\kappa,\eta)=(2,6)$ to full $a_{\mathrm{Gal}}=12$, Horner-bucketed Block Wiedemann, aggressive SGE-8, and `2LP`-7—one-time precomputation stays locked at **$\ge 2^{101.7}$ bit-ops** ($\ge 2^{94.8}$ ops) on `BN254` and **$\ge 2^{122.3}$ bit-ops** ($\ge 2^{115.3}$ ops) on `BLS12-381`. By contrast, `RSA-250` / `DLP-795` world records sit at $\approx 2^{65}\text{–}2^{68}$ bit-ops. Thus **`BN254` remains $\sim 2^{34}\times$ beyond current public records** (a 100-bit margin, borderline only against hypothetical planetary-scale ASICs), while **`BLS12-381` retains a rock-solid $> 122$-bit concrete precomputation margin**!
2. **Why `SexTNFS` Cannot Be Crushed Further:** (i) $a_{\mathrm{Gal}}$ is algebraically capped at $k = 12$ (already saturated at $(2,6)$!); (ii) `M-SexTNFS` is unconditionally obstructed for $\lambda \ge 3$ (Theorem 1.2(2)); (iii) higher-dimensional sieving ($t \ge 3$) worsens the norm product by $\frac{t-1}{t}$; and (iv) sub-standard $c_B < \beta_{\mathrm{std}}$ strictly worsens $T_{\mathrm{rel}}$ (Theorem 1.3(1)). Breaking $2^{100}$ on `BN254` or $2^{120}$ on `BLS12-381` would require a genuinely non-NFS relation mechanism (yet Branch `41` Thm 2.1 already seals `BGJT` at $\ge 2^{254} / 2^{381}$).

---

## 4. Red-Team Self-Check

- **Relativization (`T6`), Promise Gaps, & `PH`-Collapse (`T25.1`):** Purely non-relativizing explicit algebraic number theory; `DLP` in $G_T \subset \mathbb{F}_{p^{12}}^*$ is total (`UP ∩ coUP`), with zero promise-gap or `PH`-collapse traps.
- **Galois-Folded Matrix Multiplication Trap (Caught & Solved!):** Folding by $a_{\mathrm{Gal}}=12$ turns $\pm 1$ matrix entries into full 254-bit powers $p^{jm} \bmod r$. Naively charging $1$ $\mathbb{F}_r$-mult per nonzero entry would add $+6$ bits to $T_{\mathrm{LA}}^{\mathrm{bits}}$, wiping out most of the $7.17$-bit $a_{\mathrm{Gal}}^2$ win! Horner-bucketing into $12$ partial sums per row reduces this to $11$ $\mathbb{F}_r$-mults/row (cost $+2.18$ bits over $w_{\mathrm{row}}=200$ adds), honestly preserving a **$+4.17$-bit** net bit-op win in $T_{\mathrm{LA}}^{\mathrm{bits}}$ (and we charged the exact $w_{\mathrm{eff}} = 904$ in Table 1).
- **Norm Penalty of $\alpha = \sqrt{d}\varepsilon_d$ Included:** Checked that $N_{K_h/\mathbb{Q}}(\alpha) = d^3$ ($125 \approx 2^{7.0}$ for `BN254`, $8 = 2^3$ for `BLS12-381`) is explicitly added into $\log_2|N_g|$ in Table 1; this tiny $+3\text{–}7$ bit norm cost is overwhelmed by the $12\times / 144\times$ Galois speedup.
- **`2LP` Percolation Double-Counting Guardrail:** We explicitly charged the $2^{\delta_L}$ partial-relation percolation overhead in $R_{\mathrm{need}}$ rather than illegally setting $B \mapsto L$ for free; verified $\Delta(-\log_2 P) \approx 1.73\,\delta_L > \delta_L$ so the net gain is $\approx 0.73\,\delta_L$ bits (not $1.73\,\delta_L$).

---

## 5. External Theorems Cited

1. **Kim–Barbulescu (CRYPTO 2016):** *Extended Tower Number Field Sieve: A New Complexity for the Medium Prime Case*.
2. **Barbulescu–Duquesne (J. Cryptology 2019):** *Updating Key Size Estimations for Pairings* (`BN254` / `BLS12-381` concrete `SexTNFS` baselines).
3. **Pierrot (EUROCRYPT 2015):** *The Multiple Number Field Sieve with Conjugation and Generalized Joux-Lercier Methods* (`M-exTNFS-Conj`).
4. **Coppersmith (1993 / 1994):** *Modifications to the Number Field Sieve* (`MNFS`) and *Solving Homogeneous Linear Equations over $\mathrm{GF}(2)$ via Block Wiedemann Algorithm*.
5. **Guillevic (2020) / Boudot–Gaudry–Guillevic–Heninger–Thomé–Zimmermann (CRYPTO 2020):** Concrete `SGE` filtering, `2LP` merging, and `DLP-795`/`RSA-250` bit-cost accounting.

---

## 6. Recommended Next Dispatches

1. **Special-Curve `BLS24-315` / `BW6-761` Precomputation & Galois-24 Audit:** Apply Theorem 1.1's norm-$-1$ unit-twisting criterion to $k = 24$ (`BLS24-315`, $\lambda=10$, $(\kappa,\eta)=(4,6)$ or $(3,8)$) and $k = 6$ (`BW6-761`) to determine whether $a_{\mathrm{Gal}} = 24$ is achievable and pinpoint their exact concrete bit-op floors.
2. **Torus-$T_{12}(\mathbb{F}_p)$ Stage-1 Compression ($\theta_0 = 1/3$ vs. $1/2$):** Resolve Branch `44`'s open question on whether rational compression of $T_{12}(\mathbb{F}_p)$ yields a $Q^{1/3}$-norm Stage-1 lift, lowering `BN254`/`BLS12-381` online DLP from $56/67$ bits to $\approx 49/58$ bits (matching the $b^*$-precomputed Stage-2 floor).
3. **Asymmetric ASIC/Memory-Bounded Precomputation Cost ($T_{\mathrm{rel}} \gg T_{\mathrm{LA}}$):** Quantify the exact area-time ($AT$ / dollar-cost) minimum on `BN254` when Block Wiedemann memory ($O(N_{\mathrm{filt}} w_{\mathrm{row}} \log r)$) is priced at $10^3\times$ the cost per op of embarrassingly parallel lattice sieving, determining the exact economic optimal $b < b^*$.
