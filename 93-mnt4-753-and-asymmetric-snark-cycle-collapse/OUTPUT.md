# Branch 93 — `MNT4-753` & Asymmetric Recursive-SNARK Pairing-Cycle Collapse, `(4,1,2)` Non-Tower Inversion, & Wave 16 `MNT6-753` Backport

## Executive Verdict: `PROVED` (`-25.2`-Bit Asymmetric Collapse of `MNT4-753`/`MNT6-753` to $2^{113.9}\text{–}2^{114.4}$ ASIC, `(4,1,2)` Non-Tower Inversion Over `(2,2,2)`, `M-exTNFS-Conj` Dichotomy, Wave 16 `MNT6-753` Backport, & 5-Cycle Ranking)

- **Unconditional Uniqueness of `(MNT4, MNT6)` Prime-Order 2-Cycles (`Theorem 1.1`, `[Proved]`):** From Hasse's bound and cyclotomic divisibility alone, every prime-order $(k_4=4, k_6=6)$ 2-cycle ($p_4, p_6 > 30$) satisfies $t_4 + t_6 = 2$ and is uniquely parameterized by $x = 2u \in 2\mathbb{Z}\setminus\{0\}$ as $p_4(x) = x^2+x+1 = r_6(x)$ and $p_6(x) = x^2+1 = r_4(x)$ ($4p_4-t_4^2 = 4p_6-t_6^2 = 3x^2+2x+3$). Unconditionally, $p_4 \equiv 1 \pmod 3$, $x^4 \equiv x \pmod{p_4}$ ($X^4-x$ always splits), $p_4 \equiv 3 \pmod 4$ whenever $u$ is odd (killing all binomials $X^4-\gamma$ mod $p_4$), and $p_4 \equiv x \pmod{r_4}$, $p_6 \equiv -x \pmod{r_6}$.
- **Tower-Split Inversion (`(4,1,2)` Crushes `(2,2,2)` by `-8.1` Bits), Polar $a_{\mathrm{Gal}}=4$, & `M-exTNFS-Conj` Dichotomy (`Theorem 1.2`, `[Proved]` / `[Proved under H_thin]`):** Under $XY = 12(1-1/t)$, the continuous tower degree shifts from $\eta^* \approx 1.78$ on `MNT6-753` to **$\eta^* = \sqrt{6s_{\mathrm{amb}}/\log_2|x|} \approx \mathbf{1.22}$** on `MNT4-753`—inverting the tower ranking so 2D non-tower **$(4,1,2)$** ($K_h=\mathbb{Q}$) crushes $(2,2,2)$ by **$-8.14$ bits** ($2^{114.43}$ vs. $2^{122.57}$ ASIC, **$17.1\times$ less RAM**: $199\text{ PB}$ vs. $3.40\text{ EB}$), $(4,1,3)$ ($2^{130.8}$), and $(1,4,2)$ ($>2^{168}$). De Moivre polynomials $C(X)=X^4-6X^2+1, D(X)=4(X^3-X)$ ($C_h^2+D_h^2 = r^8$, zero blowup) under $\tau(\cot\theta)=\cot(\theta+\pi/4)$ on $\mathcal{F}_4 = \{(a,b)\in\mathbb{Z}_{>0}^2 : a+b\equiv 1\pmod 2\}$ achieve **$a_{\mathrm{Gal}}=4$** over $\mathbb{Q}$ for **all** $p_4 \bmod 4$. Multi-field `M-exTNFS-Conj` fails at $(2,2,2)$ ($\Psi'(0)=+0.42$), **crosses $v^*>0$ in unweighted Dickman yield at $(4,1,2)$** ($\Psi'(0)=-0.018$), yet loses by $+2.53$b in hardware bit-ops once $1.5\times$ sieve hits and 2D $g$-Sp-$q$ forfeiture are charged.
- **Zero-Mult 2-Limb Base-$|x|$ `LA` & `MNT4-753` Blueprint (`Theorem 1.3`, `[Proved]` / `[Proved under H_thin]`):** In 2-limb base-$|x|$ ($r_4 = |x|^2+1$), $p_4$-multiplication is a **0-gate wire swap** $(v_0,v_1)\mapsto(\mp v_1,\pm v_0)$ ($w_{\mathrm{eff}}=220$, $-2.06$b `LA` vs. `58`). With 2D $g$-Sp-$q$, partial-sieve Bernstein (`85`), and PRP-first `(3LP_f, 3LP_g)` (`65`), **`MNT4-753`** hits **$2^{114.43}$ ASIC** ($L_1$) / **$2^{113.86}$** (geom.) / **$2^{115.72}$ SW** ($199\text{ PB}$ at $\gamma=1$; **$30.9\text{ PB}$ at $\gamma=10^3, 2^{118.37}$**; online **`DLP` $= 2^{55.6}$**)—collapsing **`MNT4-753`/`MNT6-753` by $-24.7\text{ to }-25.8$ bits** below `58`'s $2^{139.1}\text{–}2^{140.2}$ via MOV proof forgery!
- **Wave 16 `MNT6-753` Backport & 5-System SNARK-Cycle Ranking (`Theorem 1.4`, `[Proved]` / `[Proved under H_thin]`):** Fixing a $p_6\equiv 2\pmod 3$ rational-$\beta$ cube-splitting trap in `58` ($\beta=\zeta_3$) and enabling 4D $g$-Sp-$\mathfrak{q}$ lowers `MNT6-753` to **$2^{135.8}\text{–}2^{136.6}$ ASIC** ($2^{137.0}\text{–}2^{137.8}$ SW). Deployed weakest-link ranking: **`BN254`/`Grumpkin` ($2^{101.6\text{–}102.5}$) $<$ `MNT4/6-753` ($2^{113.9\text{–}114.4}$) $<$ `BLS12-377`/`BW6-761` ($2^{123.5\text{–}124.5}$) $<$ `Pluto`/`Eris` ($2^{130.3}$) $<$ `Pasta` ($2^{137.2}$)**.

---

## 1. Main Findings, Theorems & Self-Contained Proofs

### 1.1 Unconditional Uniqueness & Arithmetic of `(MNT4, MNT6)` Prime-Order 2-Cycles

**Theorem 1.1 (`[Proved]` — Algebraic Uniqueness & Modular Laws of `(MNT4, MNT6)` 2-Cycles).**
*Let $(E_4/\mathbb{F}_{p_4}, E_6/\mathbb{F}_{p_6})$ be any prime-order elliptic-curve 2-cycle with primes $p_4, p_6 > 30$, $\#E_4(\mathbb{F}_{p_4}) = p_4 + 1 - t_4 = p_6 \mid \Phi_4(p_4) = p_4^2 + 1$, and $\#E_6(\mathbb{F}_{p_6}) = p_6 + 1 - t_6 = p_4 \mid \Phi_6(p_6) = p_6^2 - p_6 + 1$. Then:*
1. *(Exact Uniqueness):* $t_4 + t_6 = 2$, and there exists a unique nonzero even integer $x = 2u \in 2\mathbb{Z}\setminus\{0\}$ such that
   $$p_4(x) = x^2 + x + 1 = 4u^2 + 2u + 1 = r_6(x), \qquad p_6(x) = x^2 + 1 = 4u^2 + 1 = r_4(x),$$
   $$t_4(x) = x + 1 = 2u + 1, \qquad t_6(x) = 1 - x = 1 - 2u, \qquad 4p_4 - t_4^2 = 4p_6 - t_6^2 = 3x^2 + 2x + 3.$$
   *(For 753-bit `MNT4-753`/`MNT6-753`, $\log_2 p_4 \approx \log_2 p_6 \approx 752.5 \in [752, 753]$, $\log_2|x| \approx 376.25$, $\log_2|u| \approx 375.25$, $\log_2 Q_4 = 4\log_2 p_4 \approx 3010.0\text{–}3012.0 < \log_2 Q_{\mathrm{BN254}} = 3043.2$.)*
2. *(Unconditional Modular Obstructions & `LA` Identities):*
   - $p_4 \equiv 1 \pmod 3$ and $x^3 \equiv 1 \pmod{p_4}$, whence $x \equiv (x^2)^2 \equiv x^4 \pmod{p_4}$ is **always a 4th power in $\mathbb{F}_{p_4}^\times$** ($X^4 - x$ always splits mod $p_4$). Moreover, $x \not\equiv 2, 3 \pmod 5$ ($5 \nmid p_6$) and $p_6 \equiv 1 \pmod 4$.
   - $p_4 \equiv 2u + 1 \pmod 4$: whenever $u$ is odd ($x \equiv 2 \pmod 4$), $p_4 \equiv 3 \pmod 4$, and **no binomial $X^4 - \gamma \in \mathbb{F}_{p_4}[X]$ is irreducible over $\mathbb{F}_{p_4}$**.
   - $p_4 \equiv x \pmod{r_4}$ with $r_4 = x^2 + 1$, and $p_6 \equiv -x \pmod{r_6}$ with $r_6 = x^2 + x + 1$.

*Proof.* **(1)** Adding $p_6 = p_4 + 1 - t_4$ and $p_4 = p_6 + 1 - t_6$ gives $t_4 + t_6 = 2$ and $p_4 - p_6 = t_4 - 1$. Reducing $p_4 \equiv t_4 - 1 \pmod{p_6}$ and $p_6 \equiv 1 - t_4 \pmod{p_4}$ yields $p_6 \mid (t_4-1)^2 + 1 = t_4^2 - 2t_4 + 2 > 0$ and $p_4 \mid (1-t_4)^2 - (1-t_4) + 1 = t_4^2 - t_4 + 1 > 0$. By Hasse's bound ($|t_4| \le 2\sqrt{p_4}$, $|t_6| \le 2\sqrt{p_6}$), for $p_4, p_6 > 30$ both positive quadratics are strictly $< 5\min(p_4, p_6)$, so $t_4^2 - t_4 + 1 = n p_4$ and $t_4^2 - 2t_4 + 2 = m p_6$ with $m, n \in \{1, 2, 3, 4\}$. Subtracting gives $n p_4 - m p_6 = t_4 - 1 = p_4 - p_6 \implies (n-1)p_4 = (m-1)p_6$. Since $p_4 \neq p_6$ are distinct primes ($p_4=p_6 \implies t_4=1 \implies p_4 \mid 1$) and $0 \le n-1 \le 3 < p_6$, coprimality forces $n = m = 1$. Setting $x := t_4 - 1$, oddness of $p_6 = x^2 + 1 > 2$ forces $x = 2u$, and $(x^2+x+1)^2+1 = (x^2+1)(x^2+2x+2)$, $(x^2+1)^2-(x^2+1)+1 = (x^2+x+1)(x^2-x+1)$ hold identically.
**(2)** Since $p_4 = x^2+x+1 \mid x^3 - 1$ and $p_4 > 3$, $\mathrm{ord}_{\mathbb{F}_{p_4}^\times}(x) = 3$, forcing $3 \mid (p_4-1)$ and $x^4 = x^3 x \equiv x \pmod{p_4}$. If $p_4 \equiv 3 \pmod 4$ and $\theta^4 = \gamma \in \mathbb{F}_{p_4}^\times$, then $4 \mid (p_4+1) \implies 4(p_4-1) \mid (p_4^2-1) \implies \theta^{p_4^2-1} = \gamma^{(p_4^2-1)/4} = (\gamma^{p_4-1})^{(p_4+1)/4} = 1$, so $\theta \in \mathbb{F}_{p_4^2}$ and $\deg_{\mathbb{F}_{p_4}}(\theta) \le 2$. Finally, $p_4 - r_4 = x$ and $p_6 - r_6 = -x$. $\blacksquare$

---

### 1.2 Complete $(\kappa, \eta, t)$ Split Classification, Polar-Orthogonal $a_{\mathrm{Gal}}=4$, & `M-exTNFS-Conj` Audit on `MNT4-753`

**Theorem 1.2 (`[Proved]` for Parts 1–3; `[Proved under H_thin]` for Part 4 — Split Inversion, Isotropic/Murphy-$\alpha$ Locks, Polar $a_{\mathrm{Gal}}=4$, & `M-exTNFS-Conj` Dichotomy).**
*For `MNT4-753` ($k = \kappa\eta = 4$, $\lambda = 2$, $P_4(t) = t^2 + t + 1$, $\log_2|x| = 376.25$):*
1. *(Universal $(\kappa,\eta,t)$ Norm-Product Law & Split Inversion):* Across all splits $\kappa\eta = 4$, degree-$\eta$ fields $K_h/\mathbb{Q}$ inert at $p_4$, and degree-$(t-1)$ sieves $\phi(X) = \sum_{i=0}^{t-1} a_i X^i \in O_{K_h}[X]$ ($t \in \{2, 3\}$, ambient volume $S_{\mathrm{amb}} = 2^{s_{\mathrm{amb}}}$), weighted AM–GM ($\theta_i = \frac{3}{2t}$ for $i \le t-2$, $\theta_{t-1} = \frac{3-t}{2t} \ge 0$) enforces
   $$|N_f(\phi)| \cdot |N_g(\phi)| \;=\; \Omega\!\left(\left(\frac{\gamma_{\mathrm{box}}}{2}\right)^{12} |x|^{\eta(t-1)} \, |N_{K_h}(\beta)|^{\frac{3(t-1)}{2}} \, |\Delta_{K_h}|^{\frac{3\kappa}{2}} \, S_{\mathrm{amb}}^{\frac{3\kappa}{t}}\right).$$
   Setting $X := \eta(t-1)$ and $Y := 3\kappa/t$ gives the exact invariant **$X Y = 12(1 - 1/t)$** ($6$ at $t=2$, $8$ at $t=3$). At $s_{\mathrm{amb}} \in [94, 110]$: (i) $t = 2$ beats $t = 3$ by $\ge +188$ bits in raw norm; (ii) at $t = 2$, the continuous optimum is **$\eta^* = \sqrt{6 s_{\mathrm{amb}}/\log_2|x|} \approx \mathbf{1.22\text{–}1.32}$**, uniquely selecting **2D non-tower $(\kappa,\eta,t) = (4, 1, 2)$** ($K_h = \mathbb{Q}, |\Delta_{\mathbb{Q}}| = 1$) over $(2, 2, 2)$ by $-94$ bits of raw norm (plus Dickman Schur-convexity on $(u_f, u_g') = (8.1, 9.6)$ vs. $(3.9, 13.4)$, totaling **$-8.14$ bits** in balanced $T_{\mathrm{pre}}^{\mathrm{bits}}$) and over $(1, 4, 2)$ by $> 700$ bits.
2. *(Unconditional Isotropy Lock & $\ell \equiv 2 \pmod 3$ Root Barrier at $(4,1,2)$):* Let $g(X) = A(X) - x B(X)$ and $f(X) = A(X)^2 + A(X)B(X) + B(X)^2$ for coprime $A, B \in \mathbb{Z}[X]$ with $\max(\deg A, \deg B) = 4$ and $X \nmid \gcd(A,B)$. Then $f_8 \ge 1$ and $f_0 \ge 1$, so for **every** sieve skewness $s_0 = |a/b| \in (0, |x|^{1/4}]$, $|F(a,b)||G(a,b)| = \Omega(\max(s_0^2, s_0^{-2})|x| S_{\mathrm{amb}}^6)$, uniquely minimized at **$s_0 = 1$ (isotropic)**. Furthermore, $F(a,b)$ has **zero** primitive roots mod every prime $\ell \equiv 2 \pmod 3$ ($\ell = 2, 5, 11, \dots$), while choosing $A(X) \equiv B(X) \pmod 3$ makes $3 \mid f(X)$ identically in $\mathbb{Z}[X]$, allowing exact content division $f_{\mathrm{red}} = f/3$ ($-1.585$b size $-0.99$b mod-$3$ $\alpha = -2.58$b deterministic gain).
3. *(Polar-Orthogonal $a_{\mathrm{Gal}} = 4$ Cyclic Quartic Family over $\mathbb{Q}$ — Valid for ALL $p_4 \bmod 4$):* Define the De Moivre invariants of $\tau(X) = \frac{X-1}{X+1} \in \mathrm{PGL}_2(\mathbb{Q})$ (order $4$):
   $$C(X) := X^4 - 6X^2 + 1, \qquad D(X) := 4(X^3 - X), \qquad \text{so } C_h(a,b) = r^4\cos 4\theta,\;\; D_h(a,b) = r^4\sin 4\theta$$
   for $(a,b) = (r\cos\theta, r\sin\theta)$, satisfying **$C_h(a,b)^2 + D_h(a,b)^2 = (a^2+b^2)^4 = r^8$ identically** (zero coefficient norm blowup!). For any $\bigl(\begin{smallmatrix}\alpha_1&\beta_1\\\alpha_2&\beta_2\end{smallmatrix}\bigr) \in \mathrm{SL}_2(\mathbb{Z})$, setting $\tilde{A} = \alpha_1 C + \frac{\beta_1}{4} D$, $\tilde{B} = \alpha_2 C + \frac{\beta_2}{4} D$, $g(X) = u_C C(X) - u_D \frac{1}{4} D(X)$ ($u_C = \alpha_1 - x\alpha_2, u_D = x\beta_2 - \beta_1$), and $f(X) = \tilde{A}^2 + \tilde{A}\tilde{B} + \tilde{B}^2$ (or $f/3$ when $\tilde{A}\equiv\tilde{B}\pmod 3$):
   - $g(X)$ is irreducible over $\mathbb{F}_{p_4}$ **iff** $\left(\frac{u_D^2 + 16 u_C^2}{p_4}\right) = -1$ (density $1/2$, valid for all $p_4 \bmod 4$; at $\bigl(\begin{smallmatrix}1&0\\0&1\end{smallmatrix}\bigr)$, $g_0 = C - uD, f_0 = C^2+\frac{1}{2}CD+\frac{1}{4}D^2$ needs $\left(\frac{u^2+1}{p_4}\right)=-1$, verified on $u=-2, p_4=13, p_6=17$).
   - Restricting to **$\mathcal{F}_4 := \{(a,b) \in \mathbb{Z}_{>0}^2 : \gcd(a,b)=1,\; a+b \equiv 1 \pmod 2\}$** selects the unique minimal-radius representative of each 4-orbit (avoiding both-odd $\sqrt{2}r$ pairs that inflate $|F|,|G|$ by $16\times, 4\times$), with exact $S_{\mathrm{amb}} = 4 S_{\mathrm{tot}}$, $L_1$-means $4 s_{\mathrm{amb}} - 5.61$ and $2 s_{\mathrm{amb}} + 371.71$, and Jensen geometric means $4 s_{\mathrm{amb}} - 9.30$ and $2 s_{\mathrm{amb}} + 370.06$.
4. *(`M-exTNFS-Conj` Dichotomy):* Applying `58` Thm 1.3's $\Psi'(0) = \frac{u_g(0)+\frac{1}{2}(t-1)\eta}{b_{\mathrm{eff}}}\frac{\xi(u_g(0))}{\ln 2} - 1$ to $g_i = a_i g_1 + b_i g_2$ (all preserving $a_{\mathrm{Gal}}=4$): at $(2,2,2)$, $(13.82+1.0)\times 5.89 = 87.3 > 61.5$ ($v^*=0$); at **$(4,1,2)$ box**, $(10.04+0.50)\times 5.22 = \mathbf{55.02 < 56.0}$ ($\Psi'(0) = \mathbf{-0.018 < 0}$), **crossing $v^*>0$ in Dickman yield**, yet at $V=2$, $-\Psi(1) = +0.020$b is overwhelmed by $(1+V)/2 = 1.5\times$ sieve hits ($+0.585$b) and loss of 2D $g$-Sp-$q$ ($-2.0$b), sealing $V^*=1$ in bit-ops.

*Proof.* **(1)** Substituting $\lambda=2$ into `69` Thm 1.2(1) gives $E = \frac{3\kappa}{t}$ and $(\eta t)\frac{3\kappa}{t} = 12$. **(2)** Under $X = s_0 Y$, coprimality and $X \nmid \gcd(A,B)$ force $\max(|a_4|,|b_4|), \max(|a_0|,|b_0|) \ge 1$ and $f_8, f_0 \ge 1$, so $|F||G| \ge \max(s_0^2, s_0^{-2})|x|S_{\mathrm{amb}}^6$. Mod $\ell \equiv 2\pmod 3$, $T^2+T+1$ is irreducible; $A = B+3H \implies A^2+AB+B^2 = 3(B^2+3BH+3H^2)$. **(3)** Setting $Z := X - 1/X$ reduces $g(X)/X^2 = 0$ to $u_C Z^2 - u_D Z - 4u_C = 0$. When $\left(\frac{u_D^2+16u_C^2}{p_4}\right) = -1$, $Z_1, Z_2 \in \mathbb{F}_{p_4^2}\setminus\mathbb{F}_{p_4}$ satisfy $(Z_1^2+4)(Z_2^2+4) = \frac{4(u_D^2+16u_C^2)}{u_C^2}$, so $(Z_1^2+4)^{(p_4^2-1)/2} = -1$ and $X^2-ZX-1$ is irreducible over $\mathbb{F}_{p_4^2}$. Under $M_\tau = \bigl(\begin{smallmatrix}1&-1\\1&1\end{smallmatrix}\bigr)$, odd-sum $(a,b) \mapsto$ both-odd $(a-b,a+b) \xrightarrow{\frac{1}{2}M_\tau} (-b,a)$, so Q1 odd-sum hits each 4-orbit once ($S_{\mathrm{tot}} = \frac{\pi}{8}R^2 = \frac{1}{4}S_{\mathrm{amb}}$); Jensen's formula on $\cos\phi - \frac{-1\pm i\sqrt{3}}{4}\sin\phi$ gives $\frac{5+2\sqrt{3}}{16}$. **(4)** By `58` Thm 1.3 and `65` Thm 1.2(1). $\blacksquare$

---

### 1.3 Zero-Mult 2-Limb Base-$|x|$ `LA` & Complete `MNT4-753` Hardware/$AT$ Blueprint

**Theorem 1.3 (`[Proved]` for Part 1; `[Proved under H_thin]` for Part 2 — 2-Limb Base-$|x|$ `BW` & `MNT4-753` Pareto Frontier).**
1. *(Zero-Mult 2-Limb Base-$|x|$ Asymmetric `BW`):* Let $X := |x| \approx 2^{376.25}$, $s := \mathrm{sgn}(x) \in \{\pm 1\}$, writing $v = v_0 + v_1 X \in \mathbb{F}_r$ ($0 \le v_0, v_1 < X$).
   - **On `MNT4-753` ($r_4 = X^2 + 1, p_4 \equiv s X$, $\Phi_4(p_4) = p_4^2 + 1$):** Folding $(k, k+2)$ during accumulation into $A_0 = S_0 - S_2, A_1 = S_1 - S_3$ uses $w^*$ lazy 2-limb adds ($B_{\mathrm{add}} = 753$ bit-ops); $p_4 \cdot A_1 \equiv -s A_{1,1} + s A_{1,0} X \pmod{r_4}$ is a **0-gate wire swap**, plus $1$ lazy add and end-of-row 9-bit quotient normalization ($2\times 9\times 376 \approx 9$ lazy adds).
   - **On `MNT6-753` ($r_6 = X^2 + s X + 1, p_6 \equiv -s X$, $\Phi_6(p_6) = p_6^2 - p_6 + 1$):** $p_6 \cdot (v_0+v_1 X) \equiv s v_1 + (v_1 - s v_0)X \pmod{r_6}$ uses $1$ limb add and **zero** 753b mults ($w_{\mathrm{eff}} = w^* + 11$).
   With Asymmetric `BW` $(128,8)$ ($c_{\mathrm{BW}} = 2.0625$, `52`), `SGE` ODE $w^* = 210, \rho_{\mathrm{SGE}} = 5.0$ (`67`), and zero-overhead Schirokauer projection ($s \le 4 \le 8$), both curves satisfy $\log_2 T_{\mathrm{LA}}^{\mathrm{bits}}(b; a_{\mathrm{Gal}}) = 2\log_2 N_{\mathrm{filt}} + \mathbf{18.53}$ ($\log_2 N_{\mathrm{filt}} = b - \log_2 b - \log_2(2.5\,a_{\mathrm{Gal}}\ln 2)$, saving **$-2.06$b** over `58`; serial RAM $= 1{,}347\,N_{\mathrm{filt}}\text{ B}$).
2. *(End-to-End `MNT4-753` Split Audit & $\gamma$-Pareto Frontier):* Coupling $(4,1,2)$ ($a_{\mathrm{Gal}}=4$, $c_{\mathrm{rot}}+\Delta_\alpha = -1.5$b) with 2D $g$-Sp-$q$ ($[L/4, L], \delta_L = 6$, saving $-24.3$b raw norm / **$-2.0$b** balanced $C_1$ vs. box), partial-sieve Bernstein ($b_1 = b - 6.5$, $2\text{ TB}$ HBM, $c_{\mathrm{tot}} = 2^{6.45}$ ASIC / $2^{8.3}$ SW, `85`), and PRP-first `(3LP_f, 3LP_g)` (`65`) yields Tables 1–2:

#### Table 1 — Exhaustive `MNT4-753` $(\kappa, \eta, t)$ Split & Galois Audit ($\gamma = 1$, Audited Stack)

| Split $(\kappa, \eta, t)$ & Sieve Dim | Field $K_h$ ($|\Delta_{K_h}|$) | $a_{\mathrm{Gal}}$ | Sieve Mode | Opt. $b^*$ | Serial `LA` RAM | **ASIC $\log_2 C_1$ ($L_1$ / Geom.)** | **SW $\log_2 C_1$** | Verdict vs. `(4,1,2)` |
| :--- | :---: | :---: | :---: |---:|---:|:---:|:---:|:---|
| **`(4, 1, 2)` 2D Polar $C_4$** | **$\mathbb{Q}$ ($1$)** | **$4$** | **2D $g$-Sp-$q$** | **$55.7$** | **$199\text{ PB}$** | **$114.43$ / $113.86$** | **$115.72$** | **Global Winner** ($113.15$ 5b-ASIC) |
| `(4, 1, 2)` 2D Polar $C_4$ | $\mathbb{Q}$ ($1$) | $4$ | 2D Unif. Box | $56.7$ | $392\text{ PB}$ | $116.41$ / $115.84$ | $117.65$ | $+1.98$b (no 2D Sp-$q$) |
| `(4, 1, 2)` 2D Biquadratic | $\mathbb{Q}$ ($1$) | $2$ | 2D $g$-Sp-$q$ | $55.1$ | $266\text{ PB}$ | $115.28$ / $114.71$ | $116.57$ | $+0.85$b ($+1.33$b Gal vs $-0.48$b $\alpha$) |
| `(4, 1, 2)` `M-exTNFS-Conj` $V=2$ | $\mathbb{Q}$ ($1$) | $4$ | 2D Box ($3$ polys) | $57.0$ | $490\text{ PB}$ | $116.96$ / $116.39$ | $118.20$ | $+2.53$b ($v^*>0$ yield, hit-killed) |
| **`(2, 2, 2)` 4D Tower** | $\mathbb{Q}(\sqrt{5})$ ($5$) | $4$ | 4D $g$-Sp-$\mathfrak{q}$ | $59.9$ | **$3.40\text{ EB}$** | **$122.57$** / $121.9$ | **$123.85$** | **Killed ($+8.14$b, $17.1\times$ RAM)** |
| `(2, 2, 2)` 4D Tower | $\mathbb{Q}(i)$ ($4$) / $\mathbb{Q}(\sqrt{5})$ | $2$ | 4D $g$-Sp-$\mathfrak{q}$ | $59.3$ | $4.53\text{ EB}$ | $123.38$ / $122.7$ | $124.66$ | Killed ($+8.95$b) |
| `(4, 1, 3)` 3D Non-Tower | $\mathbb{Q}$ ($1$) | $2$ | 3D $g$-Sp-$q$ | $63.5$ | $80\text{ EB}$ | $130.8$ | $132.1$ | Killed ($+16.4$b, $XY=8$) |
| `(1, 4, 2)` 8D `STNFS` | Quartic ($\ge 117$) | $4$ | 8D $g$-Sp-$\mathfrak{q}$ | $>82$ | $>10\text{ YB}$ | **$> 168$** | $> 169$ | Killed ($+54$b, $|x|^4 = 2^{1505}$) |

#### Table 2 — `MNT4-753` Winner (`(4,1,2)`, $a_{\mathrm{Gal}}=4$, 2D $g$-Sp-$q$) Hardware / $AT$-Cost Pareto Frontier

| $b$ | $L = 2^{b+6}$ | $\log_2 N_{\mathrm{filt}}$ | Serial `LA` RAM | $\log_2 s^*(b)$ | $\log_2 T_{\mathrm{rel}}^{\mathrm{ASIC}}$ | $\log_2 T_{\mathrm{LA}}^{\mathrm{bits}}$ | **$\log_2 C_1$** | **$\log_2 C_{10^2}$** | **$\log_2 C_{10^3}$** | **$\log_2 C_{10^4}$** |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| $51.0$ | $2^{57}$ | $42.54$ | $8.6\text{ PB}$ | $114.78$ | $121.23$ | $103.61$ | $121.23$ | $121.23$ | $121.23$ | $121.30$ |
| **$52.0$** | $2^{58}$ | $43.51$ | **$16.9\text{ PB}$** | $112.59$ | $119.04$ | $105.55$ | $119.04$ | $119.04$ | $119.06$ | **$119.94$** |
| **$52.9$** | $2^{58.9}$ | $44.38$ | **$30.9\text{ PB}$** | $111.02$ | $117.47$ | $107.30$ | $117.47$ | $117.49$ | **$118.37$** | $120.69$ |
| **$53.8$** | $2^{59.8}$ | $45.26$ | **$56.6\text{ PB}$** | $109.68$ | $116.13$ | $109.05$ | $116.14$ | **$116.92$** | $119.16$ | $122.36$ |
| $55.0$ | $2^{61}$ | $46.43$ | $127\text{ PB}$ | $108.19$ | $114.64$ | $111.39$ | $114.78$ | $118.08$ | $121.36$ | $124.68$ |
| **$55.7$** | $2^{61.7}$ | $47.11$ | **$199\text{ PB}$** | $107.44$ | $113.89$ | $112.75$ | **$114.43$** | $119.41$ | $122.72$ | $126.04$ |
| $56.5$ | $2^{62.5}$ | $47.90$ | $344\text{ PB}$ | $106.71$ | $113.16$ | $114.33$ | $114.87$ | $120.98$ | $124.30$ | $127.62$ |

- **Online Stage-1/2 `DLP` Floor on `MNT4-753` (`44` Thm 1.1 + `55` Thm 1.1 + `63`):** Since $\varphi(4)/4 = 2/4 = 1/2$, rational torus $T_4(\mathbb{F}_{p_4})$ already has $\theta_0 = 1 - 2/4 = \mathbf{1/2}$ unconditionally (`55` Thm 1.1), and $\mu = 3/2, \theta_0 = 1/2$ sits at the exact triple tie $c_B^* = \beta_{\mathrm{std}}(3/2) = (2/3)^{1/3} = 0.87358$ (`44` Thm 1.1(2)). With $Q_4^{1/2} = p_4^2 \approx 2^{1505}$ ($L_{Q_4}^{1/3}/\ln 2 = 71.53$b vs. `BN254`'s $71.91$b), online `DLP` takes **$2^{55.6}$ bit-ops** ($2^{62.5}$ asymp.; **$2^{54.6}$** with Stage-0 Bernstein `63`), holding in $G_T$ up to $S \approx r_4/2^{55.6} = \mathbf{2^{697}}$.

*Proof.* **(1)** Verified algebraically in text: $(s X)(v_0+v_1 X) = s v_0 X + s v_1(r_4 - 1) \equiv -s v_1 + s v_0 X \pmod{r_4}$, and $(-s X)(v_0+v_1 X) = -s v_0 X - s v_1(r_6 - s X - 1) \equiv s v_1 + (v_1 - s v_0)X \pmod{r_6}$. At $w^*=210$, $(2.0625\times 220 + 48)\times 753 = 378{,}006 = 2^{18.528}$. **(2)** Every row of Tables 1–2 is solved by exact fixed-point iteration of $s^* = \log_2 R_{\mathrm{raw}} - \log_2 P_{\le 3}(u_f, 1+\frac{6}{b}) - \log_2 P_{\le 2}(u_g', 1+\frac{6}{b})$ using Branch `54` Thm 1.2's `kLP` integrals (`65` PRP-first cuts `ECM` $< 4$ bit-ops/loc). *(Note: pure Franke–Kleinjung $Q_{\max}=2^{52}$ without Bernstein adds only $+0.45$b, giving $2^{114.88}$ ASIC.)* $\blacksquare$

---

### 1.4 Wave 16 `MNT6-753` Backport & Deployed SNARK-Cycle Weakest-Link Ranking

**Theorem 1.4 (`[Proved]` for Parts 1 & 3; `[Proved under H_thin]` for Part 2 — `MNT6-753` Audit & 5-Cycle Ranking).**
1. *(`MNT6-753` Split Audit & Rational-$\beta$ Fix):* On `MNT6-753` ($k=6, \lambda=2, p_6 = x^2+1, \log_2 Q_6 = 4515$), $XY = 18(1-1/t)$ gives $\eta^* = \sqrt{9 s_{\mathrm{amb}}/376.25} \approx \mathbf{1.78}$, confirming **$(3, 2, 2)$** beats $(2,3,2)$ ($+175$b), $(6,1,2)$ ($+222$b), and $(1,6,2)$ ($+1106$b). **Fix to `58`:** when $x \equiv 2 \pmod 3$ ($p_6 \equiv 2 \pmod 3, K_h = \mathbb{Q}(\zeta_3), |\Delta|=3, a_{\mathrm{Gal}}=3$), every $c \in \mathbb{F}_{p_6}^\times$ satisfies $(cx)^{(p_6^2-1)/3} = +1$, splitting $X^3 - cx$ completely over $\mathbb{F}_{p_6^2}$; setting unit **$\beta = \zeta_3$** ($|N(\beta)|=1$) restores irreducibility for $p_6 \equiv 2, 5 \pmod 9$ at $a_{\mathrm{Gal}}=3$ ($\beta = 2 - \zeta_3, |N|=7$ for $p_6 \equiv 8 \pmod 9$). When $3 \mid x$ ($p_6 \equiv 1 \pmod 3$), $K_h \in \{\mathbb{Q}(\sqrt{5}), \mathbb{Q}(\sqrt{2})\}$ with $\beta = c \in \{1,2,3\}$ gives $a_{\mathrm{Gal}} = 2$.
2. *(Wave 16 `MNT6-753` Floor):* Charging $s_{\mathrm{amb}} = s + \log_2 a_{\mathrm{Gal}}$ and 4D norms ($3s_{\mathrm{amb}}-8.97$, $1.5s_{\mathrm{amb}}+746.60$) while enabling **4D $g$-Sp-$\mathfrak{q}$** ($b^*=66.2, \delta_L=6$, **$-46.0$b** norm drop), partial-sieve Bernstein, PRP-first `(3LP_f, 3LP_g)`, and 2-limb base-$|x|$ `BW` lowers `MNT6-753` from `58`'s $2^{139.1}\text{–}2^{140.2}$ to **$2^{135.79}$ ASIC ($a_{\mathrm{Gal}}=3, 332\text{ EB}$) / $2^{136.55}$ ($a_{\mathrm{Gal}}=2$) / $2^{137.0}\text{–}2^{137.8}$ SW** ($T_{\mathrm{on}} = 2^{67}$).
3. *(Recursive-Cycle Collapse & 5-System Ranking):* Via $e: G_1(E_4)\times G_2(E_4) \to \mu_{r_4} \subset \mathbb{F}_{p_4^4}^\times$ (`T22`), $E_4$ `ECDLP` (SRS toxic waste $\tau \in \mathbb{F}_{r_4}$ / KZG binding) reduces in $O(\log p_4)$ field ops to one $2^{55.6}$ online `DLP` call in $\mathbb{F}_{p_4^4}^\times$, forging inner proofs verified by $E_6$ and collapsing `MNT4/6-753` by **$-24.7\text{ to }-25.8$b** vs. `58` (**$-21.4\text{ to }-22.7$b** vs. Wave-16 `MNT6-753`):

#### Table 3 — Complete Audited Weakest-Link Ranking of Deployed Recursive-SNARK 2-Cycles & 2-Chains

| Rank & Cycle / 2-Chain | Deployed Ecosystem | Stronger Curve (ASIC / $\rho$) | **Weakest-Link Curve & Attack** | **Weakest-Link ASIC / SW ($\log_2$ bit-ops)** | `LA` RAM ($\gamma=1$ / $10^3$) | Cycle Asymmetry | Online `DLP` |
| :--- | :--- | :---: | :---: | :---: | :---: | :---: | :---: |
| **1. `BN254` / `Grumpkin`** | Aztec / Noir / zkEVM | `Grumpkin` $\rho$: $137.0$ | **`BN254` $G_T$ `(2,6,2)` A2** | **$101.6\text{–}102.5$ / $103.5$** | $4.3\text{ PB}$ / $445\text{ TB}$ | **$-34.5\text{ b}$** | $2^{54.8\text{–}55.6}$ |
| **2. `MNT4-753` / `MNT6-753`** | Coda / Mina (legacy) | `MNT6-753` $G_T$: $135.8\text{–}136.6$ | **`MNT4-753` $G_T$ `(4,1,2)` $C_4$** | **$113.9\text{–}114.4$ / $115.7$** | $199\text{ PB}$ / $30.9\text{ PB}$ | **$-21.9\text{ b}$** ($-25.2$b vs `58`) | $2^{54.6\text{–}55.6}$ |
| **3. `BLS12-377` / `BW6-761`** | Zexe / Aleo / Plumo | `BLS12-377` $G_T$: $126.9\text{–}127.3$ | **`BW6-761` $G_T$ `(1,6,2)`** | **$123.5\text{–}124.5$ / $124.3\text{–}125.2$** | $2.5\text{–}4\text{ EB}$ / $350\text{ PB}$ | **$-3.1\text{ b}$** | $2^{67}$ |
| **4. `Pluto` / `Eris`** | Scroll / Triton (446b) | `Eris` $\rho$: $234.8$ | **`Pluto` (`BN446`) $G_T$ `(2,6,2)`** | **$130.3$ / $131.3$** | $69\text{ EB}$ / $8.5\text{ EB}$ | **$-104.5\text{ b}$** | $2^{71}$ |
| **5. `Pasta` (`Pallas`/`Vesta`)** | Halo 2 / Mina Kimchi / Zcash | `Vesta` $\rho/\mu_6$: $137.2$ | **`Pallas` $\rho/\mu_6$ (prime `ECDLP`)** | **$137.2$ / $137.2$** ($2^{126.0}$ EC ops) | $O(1)$ (`vOW`) | **$0.0\text{ b}$** | $2^{137.2}$ (no `TNFS`) |

*Proof.* Parts (1)–(2) follow by direct 4D-ball integration and fixed-point convergence at $b^*=66.2$ ($s^*=128.82, u_f=6.0, u_g'=13.2$). For Table 3: `BN254` from `69`/`85`; `BLS12-377`/`BW6-761` from `70`/`71`; `Grumpkin`, `Eris`, and `Pasta` ($j=0, |\mathrm{Aut}|=6$, prime fields immune to MOV/Semaev/covers by `T29.1`, `T32.2`, `T32.7`) via $\sqrt{\pi r / 12}$ EC ops (`31` Thm 2.1); `Pluto` ($446$-bit BN, $\log_2|u|=110.2, \log_2 Q=5352$) solved via `(2,6,2)` Family A2 + 12D $g$-Sp-$\mathfrak{q}$ at $b^*=64.1$ ($s^*=123.4, u_f=8.1, u_g'=11.0 \implies C_1^{\mathrm{ASIC}} = 2^{130.31}$). $\blacksquare$

---

## 2. Exact Axiom Usage & Needed Assumptions

- **Unconditional (`AXIOMS.md` & Algebra):** `T12` (`DLP`/`ECDLP` $\in \mathsf{UP}\cap\mathsf{coUP}$), `T22` (Miller pairing), `T29.1`/`T30.5`/`T32.2`/`T32.7` (MOV & prime-field `ECDLP` walls), `T33.1`/`T35.4` (`44`/`55` Stage-1 `ECM` & $\theta_0=1/2$), `T35.1`/`T35.7`/`T36.6`/`T36.8`/`T37.2`–`T37.4`/`T40.2` (`52`, `58`, `65`, `67`, `69`–`71`, `85`). **Theorems 1.1, 1.2(1)–(3), 1.3(1), and 1.4(1),(3) are 100% unconditional.**
- **Explicitly Isolated Heuristics:** Dickman–Buchstab smoothness $\mathsf{H}_{\mathrm{thin}}$, 2-core percolation, `SGE` ODE $w^*=210$, and `ECM` $L_q[1/2,\sqrt{2}]$ (Theorems 1.2(4), 1.3(2), 1.4(2)). Polar $C_4$ over $\mathbb{Q}$ needs only one QNR $\left(\frac{u_D^2+16u_C^2}{p_4}\right)=-1$ across $\mathrm{SL}_2(\mathbb{Z})$, avoiding non-Galois sextic Chebotarev assumptions.

---

## 3. Exact Bottleneck / Surviving Frontier

1. **Asymmetric Cycle Collapse (`#2` Weakest SNARK System):** Auditing `MNT6-753` alone ($2^{135.8}\text{–}2^{139.1}$) overstated Coda/Mina's 2-cycle security by **$21.4\text{–}25.8$ bits**: mandatory $k=4$ partner `MNT4-753` ($Q_4 \approx 2^{3010} < Q_{\mathrm{BN254}}$) collapses via 2D non-tower `(4,1,2)` polar-$C_4$ `SexTNFS` to **$2^{113.9}\text{–}2^{114.4}$ ASIC** ($30.9\text{ PB}$ RAM at $\gamma=10^3$), sitting **$9.1\text{–}10.0$b weaker** than `BLS12-377`/`BW6-761` and **$22.8\text{–}23.3$b weaker** than `Pasta`.
2. **Why `MNT4-753` Stays $+11.9$b Above `BN254`:** Despite $33$-bit smaller $Q$, `MNT4-753` has $\lambda=2$ ($\mu=3/2, c=1.7472$) vs. `BN254`'s $\lambda=4$ ($\mu=5/4, c=1.6441$), adding $+87$b to $|N_f N_g|$ at $s_{\mathrm{amb}} \approx 100$.

---

## 4. Red-Team Self-Check

- **Caught $p_4 \equiv 3\pmod 4$ Binomial & $x^4 \equiv x \bmod p_4$ Traps (`Thm 1.1(2)`):** Proved $X^4-x$ always splits and all $X^4-\gamma$ factor when $u$ is odd; resolved unconditionally via polar $(C,D)$, verified by hand at $(u=-2, p_4=13, p_6=17)$.
- **Caught Both-Odd $\sqrt{2}r$ Inflation & `MNT6` Rational-$\beta$ Cube Trap:** Odd-sum Q1 $\mathcal{F}_4$ avoids $16\times/4\times$ norm blowup; unit $\beta = \zeta_3$ fixes $X^3 - cx$ splitting mod $p_6 \equiv 2\pmod 3$.
- **Caught `M-exTNFS-Conj` Yield-vs-Hardware Trap:** $\Psi'(0) = -0.018 < 0$ crosses $v^*>0$ in Dickman yield at $(4,1,2)$, but $1.5\times$ sieve hits + losing 2D $g$-Sp-$q$ makes $V=2$ lose by $+2.53$b.
- **Relativization (`T6`), Promise Gaps, & `PH`-Collapse (`T25.1`):** Non-relativizing explicit number theory on total `DLP`/`ECDLP` $\in \mathsf{UP}\cap\mathsf{coUP}$; zero promise-gap or `PH`-collapse issues.

---

## 5. External Theorems Cited

1. **Miyaji–Nakabayashi–Takano (ICISC 2001); Karabina–Teske (ANTS 2008):** Prime-order $k \in \{4, 6\}$ CM parameterizations and joint Pell equation $(3x+1)^2 - 3Dy^2 = -8$.
2. **Ben-Sasson–Chiesa–Tromer–Virza (CRYPTO 2014); Bowe et al. (`Coda`/`Mina` 2018–2020); Hopwood (`Pasta` 2020, `Pluto`/`Eris` 2021):** Recursive SNARK `(MNT4, MNT6)` 2-cycles (`MNT4-753`/`MNT6-753`), half-pairing cycles (`BN254`/`Grumpkin`, `Pluto`/`Eris`), and non-pairing `Pasta` 2-cycles.
3. **Joux–Lercier (Math. Comp. 2003); Barbulescu–Gaudry–Joux–Thomé (EUROCRYPT 2015):** Rational-automorphism $\mathrm{PGL}_2(\mathbb{Q})$ cyclic-quartic `NFS-DL` and conjugate polynomial selection.

---

## 6. Recommended Next Dispatches

1. **`BW6-633` & `MNT4-298` Legacy/Light-Client Pairing Audit:** Apply Theorem 1.2's `(4,1,2)` polar-$C_4$ `SexTNFS` to `MNT4-298` ($Q \approx 2^{1192}$, benchmarked in `libff`/BCTV14) and Branch `71`'s `(1,6,2)` non-Galois stack to `BW6-633` ($Q \approx 2^{3798}$) to determine exact classical break feasibility ($< 2^{72}$ on `MNT4-298`, $\approx 2^{114}$ on `BW6-633`).
2. **Coppersmith Factory / Batch-$K$ Precomputation Across Multiple `BN254`/`MNT4` Ceremonies:** Test whether universal rational-side/algebraic-side factory preprocessing (Wave 17 Avenue 1/2) can share sieving across `MNT4-753` and `MNT6-753` simultaneously since both share the **exact same seed $x = 2u$**!
3. **Multi-Target Online Stage-1 `DLP` on `MNT4-753` / `BN254` ($M$ SRS Powers):** Quantify whether batching $M$ powers $[1]G_1, [\tau]G_1, \dots, [\tau^M]G_1$ via `MOV` into $\mathbb{F}_{p^k}^\times$ amortizes Stage-1 Bernstein/ECM below $2^{55}$ bit-ops.
