# Branch 113 Scratchpad — Standard Prime-Field ECC (`secp256k1`, `Curve25519`/`Ed25519`, `NIST P-256`, `NIST P-384`)

## 0. Curve Specifications & Hardware Bit-Op Unit Setup

### Standardized Hardware Metric
- $1\text{ bit-op} = 1\text{ full-adder (FA) bit-slice}$ ($\le 5$ two-input Boolean gates: 2 XOR, 2 AND, 1 OR; half-adder $\approx 0.4\text{–}0.5$ FA, partial-product AND gate $\approx 0.2$ FA, 2:1 mux bit $\approx 0.6$ FA).
- Any Phase-1 precomputation cost $T_{\mathrm{pre}} > 2^{120}$ bit-ops is flagged **`FAST-KILL`** if it cannot tighten toward $\le 2^{120}$.

### The Four Canonical Prime-Field Curves
1. **`Ed25519` / `Curve25519`:**
   - Prime: $p_{25519} = 2^{255} - 19$ ($\log_2 p \approx 255.000$).
   - Cofactor: $h = 8$ on `Curve25519` / `Ed25519` (twist cofactor $h' = 4$ on X25519, but standard `Ed25519` / `X25519` basepoint subgroup has prime order $r = 2^{252} + 27742317777372353535851937790883648493 \approx 2^{252.00000}$!).
   - Automorphism group: $|W_{\mathrm{Aut}}| = u = 2$ (point negation $-P$, $j \neq 0, 1728$).
   - Orbit space size: $N_{\mathrm{orb}} = r / 2 \approx 2^{251.00000}$.
2. **`secp256k1`:**
   - Prime: $p_{k1} = 2^{256} - 2^{32} - 977$ ($\log_2 p \approx 256.000$).
   - Curve: $y^2 = x^3 + 7$ ($j = 0$, CM by $\mathbb{Z}[\zeta_3]$, discriminant $D = -3$).
   - Cofactor: $h = 1$, prime order $r = 2^{256} - \text{432420386565659656852420866394968145599} \approx 2^{256.00000}$ ($2^{256} - 1.455\times 2^{128}$).
   - Automorphism group: $|W_{\mathrm{Aut}}| = u = 6$ ($\langle -1, \phi_{\mathrm{GLV}} \rangle$, where $\phi_{\mathrm{GLV}}(x, y) = (\beta x \bmod p, y)$ with $\beta^3 \equiv 1 \pmod p$, eigenvalue $\lambda^2 + \lambda + 1 \equiv 0 \pmod r$).
   - Orbit space size: $N_{\mathrm{orb}} = r / 6 \approx 2^{256 - \log_2 6} = 2^{256 - 2.58496} = 2^{253.41504}$!
   - *Key preliminary observation:* Compare $N_{\mathrm{orb}}$ (`Ed25519` $= 2^{251.000}$ vs `secp256k1` $= 2^{253.415}$ vs `P-256` $= 2^{255.000}$)! `Ed25519`'s $h=8$ cofactor ($-3.00$ bits in $r$, hence $-1.50$ bits in $\sqrt{r/u}$) PLUS $255$-bit Mersenne prime $2^{255}-19$ beats `secp256k1`'s $u=6$ GLV ($-\frac{1}{2}\log_2 3 = -0.792$ bits in $\sqrt{r/u}$)! Let's check exact arithmetic step costs $C_{\mathrm{step}}$ for Twisted Edwards vs short Weierstrass $a=0$ batch-affine!
3. **`NIST P-256` (`secp256r1`):**
   - Prime: $p_{256} = 2^{256} - 2^{224} + 2^{192} + 2^{96} - 1$ (Generalized Mersenne / Solinas prime on 32-bit limbs: $t^8 - t^7 + t^6 + t^3 - 1$ at $t = 2^{32}$).
   - Curve: $y^2 = x^3 - 3x + b$, $h = 1$, prime order $r \approx 2^{256.00000}$, $u = 2$.
   - Orbit space size: $N_{\mathrm{orb}} = r / 2 \approx 2^{255.00000}$.
4. **`NIST P-384` (`secp384r1`):**
   - Prime: $p_{384} = 2^{384} - 2^{128} - 2^{96} + 2^{32} - 1$ ($t^{12} - t^4 - t^3 + t - 1$ at $t = 2^{32}$).
   - Curve: $y^2 = x^3 - 3x + b$, $h = 1$, prime order $r \approx 2^{384.00000}$, $u = 2$.
   - Orbit space size: $N_{\mathrm{orb}} = r / 2 \approx 2^{383.00000}$.

## Section 1 Outline — Theorem 1, Theorem 2, Theorem 3
1. **Theorem 1 (Pseudo-Mersenne / Solinas Prime Lifting Seal on $E(\mathbb{F}_p)$):**
   - Ring homomorphism $\varphi: \mathcal{O}_K = \mathbb{Z}[x]/(f(x)) \twoheadrightarrow \mathbb{F}_p$ via $x \mapsto 2^s$, where $p = f(2^s)$ (e.g., $f(x) = x^d - c$ or Solinas $f(x) = \sum c_i x^i$ with $c_i \in \{0, \pm 1\}$ or $|c_i| = O(1)$).
   - Contrast $\mathbb{G}_m(\mathbb{F}_p) = \mathbb{F}_p^*$ (SNFS works because $(a - b x) \bmod (x - 2^s)$ is degree $1$, homogeneous linear, norm $|N_{K/\mathbb{Q}}(a-bx)| = |a^d f(b/a)| \approx p^{1/d} E^d \ll p$) vs. $E(\mathbb{F}_p)$:
     - Route 1(a-i) Global Mordell–Weil $E(K)$: Néron–Tate canonical height $\hat{h}_K([m]P) = m^2 \hat{h}_K(P)$ (`T29.1`) + Silverman/Masser height lower bound forces $[m]P$ to have coordinates of bit-length $\Theta(m^2)$, and Mordell–Weil rank $r_{\mathrm{MW}}(E/K) = O(d \log p)$ cannot span smooth factor base without `Xedni` interpolation blowup.
     - Route 1(a-ii) Local-to-Global Digit/Radix-$2^s$ Polynomial Lifting (`SNFS` analogue): Lift $x_Q, y_Q \in [0, p)$ via base-$2^s$ expansion $X(t) = \sum_{i=0}^{d-1} x_i t^i$, $Y(t) = \sum_{i=0}^{d-1} y_i t^i$ with $|x_i|, |y_i| \le 2^{s-1}$. Why doesn't $(X(t), Y(t))$ lie on $E(\mathcal{O}_K)$? Because $Y(2^s)^2 - X(2^s)^3 - A X(2^s) - B = k \cdot p = k \cdot f(2^s)$ in $\mathbb{Z}$ (`|k| \approx p^2`), NOT $Y(t)^2 - X(t)^3 - A X(t) - B \equiv 0 \pmod{f(t)}$ in $\mathbb{Z}[t]$! Carry propagation $t \mapsto 2^s$ introduces quotient polynomial $q(t)(t - 2^s)$ where $q(t)$ has coefficients of size $O(2^{2s})$ and $\deg(X^3) = 3(d-1)$, so modulo $f(t)$ the curve defect $\Delta_E(t) := Y(t)^2 - X(t)^3 - A X(t) - B \bmod f(t)$ is NONZERO of norm $\Theta(p^{3d \cdot \dots})$, destroying group law!
     - Route 1(b) Elliptic Divisibility Sequences (`EDS`) / Division Polynomials $\psi_m(x)$ / Semaev Summation Polynomials $S_k(X_1,\dots,X_k)$ over $\mathbb{Z}[t]/(f(t), t - 2^s)$: verify quadratic degree $\deg_x \psi_m^2 = m^2 - 1$ and exponential Semaev degree $2^{k-2}$, sealing any special-prime algebraic index calculus.
2. **Theorem 2 ($T_{\mathrm{pre}} \le 2^{120}$ Two-Phase Cliff Law):**
   - Exact joint Markov chain / Poisson-hazard collision formula combining precomputed DP coverage $W_{\mathrm{cov}} \le T_{\mathrm{pre}} / C_{\mathrm{step}}$ AND online self/herd birthday collision $\binom{T_{\mathrm{steps}}}{2} / N_{\mathrm{orb}}$.
   - Exact closed-form Rayleigh-with-drift expectation & concrete numbers on `Ed25519`, `secp256k1`, `P-256`, `P-384`, vs legacy `P-192` and `P-224`.
3. **Theorem 3 (Hardware-Exact ASIC Bit-Op Calibration & Master Table):**
   - Check prior `classiquant` ASIC bit-op calibrations from `AXIOMS.md` first so our FA counts match 100%!


---

## 1. Detailed Proof Draft — Theorem 1 (Special Pseudo-Mersenne / Solinas Prime Seal on $E(\mathbb{F}_p)$)

### Explicit Special-Prime Polynomials for the Four Standard Curves
All four standard primes satisfy $p \mid f(2^s)$ for an explicit sparse polynomial $f(t) \in \mathbb{Z}[t]$ of degree $d \in [5, 12]$ and $O(1)$ coefficients:
- **`Ed25519` / `Curve25519`:** $p_{25519} = 2^{255} - 19 \implies f(t) = 2 t^5 - 19$ at $t = 2^{51}$ ($f(2^{51}) = p$), or $f(t) = t^8 - 38$ at $t = 2^{32}$ ($f(2^{32}) = 2 p$).
- **`secp256k1`:** $p_{k1} = 2^{256} - 2^{32} - 977 \implies f(t) = t^8 - t - 977$ at $t = 2^{32}$ ($f(2^{32}) = p$).
- **`NIST P-256`:** $p_{256} = 2^{256} - 2^{224} + 2^{192} + 2^{96} - 1 \implies f(t) = t^8 - t^7 + t^6 + t^3 - 1$ at $t = 2^{32}$ ($f(2^{32}) = p$).
- **`NIST P-384`:** $p_{384} = 2^{384} - 2^{128} - 2^{96} + 2^{32} - 1 \implies f(t) = t^{12} - t^4 - t^3 + t - 1$ at $t = 2^{32}$ ($f(2^{32}) = p$).

Let $M_0 = 2^s$, $K = \mathbb{Q}[t]/(f(t))$ (for irreducible $f$), $\mathcal{O}_K \supseteq \mathbb{Z}[\alpha]$, and $\varphi : \mathbb{Z}[\alpha] \twoheadrightarrow \mathbb{F}_p$, $\alpha \mapsto M_0 \bmod p$, with kernel prime ideal $\mathfrak{p} = (p, \alpha - M_0)$ of norm $p$.

### Why `SNFS` Works in $\mathbb{G}_m(\mathbb{F}_p) = \mathbb{F}_p^*$ vs. Fails Across All 4 Routes on $E(\mathbb{F}_p)$
In $\mathbb{G}_m$, $\mathbb{Z}[\alpha] \setminus \mathfrak{p} \subset K^\times$ requires **zero defining equation**: linear polynomials $a - b\alpha$ ($|a|, |b| \le E$) lie in $K^\times$ automatically with $|N_{K/\mathbb{Q}}(a - b\alpha)| = |b^d f(a/b)| = O(\|f\|_\infty E^d)$ (independent of $p$!) and rational image $|a - b M_0| \le E(M_0 + 1) \approx E p^{1/d}$.

On $E/\mathbb{F}_p : y^2 = x^3 + a_E x + b_E$, every algebraic mechanism attempting to exploit $p \mid f(M_0)$ hits an unconditional exponential wall:

1. **Route (a-i) — Global Mordell–Weil Lifting $\widetilde{E}(K) \to E(\mathbb{F}_p)$ (`Néron–Tate Quadratic Height + Rank Wall`):**
   Let $\widetilde{E}/K : Y^2 = X^3 + A X + B$ reduce mod $\mathfrak{p}$ to $E/\mathbb{F}_p$ (even with $O(1)$ coefficients, e.g. `secp256k1` $Y^2 = X^3 + 7$).
   - By Mordell–Weil, $\widetilde{E}(K) \cong \widetilde{E}(K)_{\mathrm{tors}} \oplus \mathbb{Z}^{R_K}$ has fixed finite rank $R_K$ independent of any prime-ideal factor base $\mathcal{F}$ (whereas $\mathcal{O}_{K,\mathcal{F}}^\times$ has rank $|\mathcal{F}| + r_1 + r_2 - 1$).
   - For any $t$ independent generators $\widetilde{P}_1, \dots, \widetilde{P}_t \in \widetilde{E}(K)$ and $\widetilde{Q} = \sum_{j=1}^t m_j \widetilde{P}_j$ with $\|m\|_2 = M$, **`T29.1`** ($\hat{h}_K([m]P) = m^2 \hat{h}_K(P)$) forces denominator-ideal norm $\log_2 |N_{K/\mathbb{Q}}(\mathfrak{d}(X(\widetilde{Q})))| = d \cdot h_K(X(\widetilde{Q})) = \Theta(\lambda_{\min}(\hat{H}) M^2)$ bits (quadratic in $M$, vs. $O(d \log M)$ in `SNFS`!). Even if $\widetilde{E}$ is interpolated through $t$ chosen lifts (`Xedni`), `T29.1` Cauchy–Binet forces $\max_j \hat{h}_K(\widetilde{P}_j) = \Omega_t(p^{2/(t(t-1))} \hat{h}_{\min})$, sealing smoothness probability below $2^{-\Omega(\log p)}$.

2. **Route (a-ii) — Local Radix-$2^s$ Digit Lifting $(X(\alpha), Y(\alpha)) \in \mathbb{Z}[\alpha]^2$ (`Archimedean Carry-Curve Defect`):**
   Given an online point $Q = (x_Q, y_Q) \in E(\mathbb{F}_p)$, let $X(t) = \sum_{i=0}^{d-1} x_i t^i$, $Y(t) = \sum_{i=0}^{d-1} y_i t^i \in \mathbb{Z}[t]$ be balanced base-$M_0$ lifts ($|x_i|, |y_i| \le M_0/2$, $X(M_0) \equiv x_Q$, $Y(M_0) \equiv y_Q \pmod p$).
   - In $\mathbb{Z}$, $D(M_0) := Y(M_0)^2 - X(M_0)^3 - A(M_0)X(M_0) - B(M_0) = k_0 p = k_0 f(M_0)$ with $|k_0| \asymp M_0^{3d}/p \asymp p^2$.
   - In $\mathbb{Z}[t]$, $\deg_t D(t) = \deg_t(X(t)^3) = 3(d-1) > d$ ($d \ge 2$). Dividing $D(t) - k_0 f(t)$ by $(t - M_0)$ in $\mathbb{Z}[t]$ yields the exact identity:
     $$Y(t)^2 - X(t)^3 - A(t) X(t) - B(t) = k_0 f(t) + (t - M_0)\,C_{\mathrm{carry}}(t),$$
     where $\deg_t C_{\mathrm{carry}} = 3d - 4$ and $\|C_{\mathrm{carry}}\|_\infty = \Theta(M_0^2)$.
   - Under $t \mapsto \alpha \in \mathcal{O}_K = \mathbb{Z}[t]/(f(t))$, $k_0 f(\alpha) = 0$, **but $(\alpha - M_0) \neq 0$** ($N_{K/\mathbb{Q}}(\alpha - M_0) = (-1)^d f(M_0) = \pm p$). Thus the curve defect $D(\alpha) = (\alpha - M_0) C_{\mathrm{carry}}(\alpha) \in \mathfrak{p}$ has coefficient size $\Theta(\|f\|_\infty^2 M_0^3) = \Theta(p^{3/d})$ in the power basis $\{1,\alpha,\dots,\alpha^{d-1}\}$ and generic norm $|N_{K/\mathbb{Q}}(D(\alpha))| \asymp (p^{3/d})^d = \Theta(p^3) \gg p$ (cofactor $\Theta(p^2)$ outside $\mathfrak{p}$)!
   - Hence $(X(\alpha), Y(\alpha)) \notin \widetilde{E}(\mathcal{O}_K)$ unless $C_{\mathrm{carry}}(\alpha) = 0 \iff (X(\alpha), Y(\alpha)) \in \widetilde{E}(K)$ globally, which covers at most $O((\log p)^{R_K/2}) / p = p^{-1+o(1)}$ of $E(\mathbb{F}_p)$. And working modulo $\mathfrak{p}^k$ ($p$-adic formal group) gives zero $r$-torsion information because $a_p \neq 1 \implies \gcd(r, p) = 1$ on all four curves (`74` Thm 2).

3. **Route (a-iii) — Bounded-Limb Semaev Summation & Coppersmith Small-Root Wall:**
   Unlike $E(\mathbb{F}_{p^d})$ where $S_{k+1}(x_1,\dots,x_k, x_R) = 0$ splits carry-free into $d$ equations over $\mathbb{F}_p$ (`108` Thm 2.1(1)), setting $\mathcal{F} = \{P \in E(\mathbb{F}_p) : 0 \le x(P) < X\}$ ($X = p^{1/k}$ so $|\mathcal{F}|^k \asymp p$) gives a **single** integer congruence $S_{k+1}(x_1,\dots,x_k, x_R) = K_{\mathrm{carry}} \cdot p$ with $|K_{\mathrm{carry}}| \asymp p^{2^k - 1}$ carries. Because $\deg_{x_i} S_{k+1} = 2^{k-1}$ (total degree $k \cdot 2^{k-1}$ for $k \ge 3$, $4$ for $k=2$), Coppersmith's modular small-root determinant requires $\prod_{i=1}^k X_i \le p^{1/2^{k-1}} \le p^{1/2} \ll p$ for all $k \ge 2$ (`55` Thm 1.1(4)), independent of $p$'s pseudo-Mersenne shape.

4. **Route (b) — Elliptic Divisibility Sequences (`EDS`, Shipsey / Stange Elliptic Nets) & Division Polynomials $\psi_m$:**
   - **Quadratic Degree Growth:** $[m](x,y) = (\phi_m(x)/\psi_m^2(x), \omega_m(x,y)/\psi_m^3(x,y))$ has $\deg_x \phi_m = m^2$ and $\deg_x \psi_m^2 = m^2 - 1$ ($\deg_x \psi_m = (m^2-1)/2$ for odd $m$). Evaluating the bilinear `EDS` recurrence $\psi_{2n+1} = \psi_{n+2}\psi_n^3 - \psi_{n-1}\psi_{n+1}^3$ in $\mathcal{O}_K = \mathbb{Z}[t]/(f(t))$ without reducing mod $(t - M_0)$ blows up coefficient bit-length as $\Theta(m^2 s)$ bits ($> 2^{130}$ bits already at $m = 2^{65}$).
   - **Quotient Collapse & Trivial $\mathbb{F}_p^*$ Monodromy:** Quotienting $\mathbb{Z}[t]$ by both $f(t)$ and $(t - M_0)$ collapses $\mathbb{Z}[t]/(f(t), t - M_0) \cong \mathbb{F}_p$. Over $\mathbb{F}_p$, Shipsey–Stange elliptic-net coboundaries map into $\mu_r(\mathbb{F}_p) \subset \mathbb{F}_p^\times / (\mathbb{F}_p^\times)^r$ (`Tate pairing`, Stange 2007). By Hasse's bound $|a_p| \le 2\sqrt{p}$ and $a_p \neq 2$ on all four curves (`Ed25519` $a_p < -2.2\times 10^{38}$, `secp256k1` $p-r \approx 1.455\times 2^{128} \neq 1$, `P-256` & `P-384` $r \neq p-1$), we have $p - 1 = h r + (a_p - 2)$ with $0 < |a_p - 2| \le 2\sqrt{p} + 2 < r$, proving **$\gcd(r, p - 1) = 1$**! Thus $\mu_r(\mathbb{F}_p) = \{1\}$: `EDS` monodromy over $\mathbb{F}_p$ is 100% trivial until lifted to $\mathbb{F}_{p^{k_{\mathrm{emb}}}}^\times$ of embedding degree $k_{\mathrm{emb}} = \mathrm{ord}_r(p) = 2^{\Omega(n)}$ (`T29.1`).
   - **Conclusion:** Special-prime structure $p = f(2^s)$ leaves the `ECDLP` step count locked at $\Theta(\sqrt{r/u})$ and reduces **only** the per-multiplication circuit cost $C_{\mathrm{mult}}(p)$ (by $\approx 1.0\text{–}2.1$ bits; Theorem 3).


---

## 2. Detailed Proof Draft — Theorem 2 ($T_{\mathrm{pre}} \le 2^{120}$ Two-Phase Cliff Law) & Theorem 3 (Exact ASIC `Bit-Op` Calibration + `Batch-M`)

### 2.1 Unconditional `ZFC` Bounded-Precomputation `AI-GGM` Lower Bound (Even at $S = \infty$)
Let $G$ have prime order $r$ and free automorphism group $W_{\mathrm{Aut}}$ of order $u \in \{1, 2, 4, 6\}$, with orbit count $N_{\mathrm{orb}} = r/u$.
- In Phase 1 (target-independent), $\mathcal{A}_1$ makes $Q_{\mathrm{pre}}$ group queries, visiting $q_1 \le Q_{\mathrm{pre}} + 1$ non-identity constant orbits $\{W_{\mathrm{Aut}}\cdot c_i\}_{i=1}^{q_1}$.
- In Phase 2 (given $\sigma(x)$ for $x \sim U(\mathbb{Z}_r)$ and arbitrary advice $\alpha_\sigma$, even the full Phase-1 transcript $S = \infty$), $\mathcal{A}_2$ makes $Q_{\mathrm{on}}$ group queries, visiting $A$ non-constant formal orbits $W_{\mathrm{Aut}}\cdot(a_j + b_j X)$ ($b_j \not\equiv 0$) and $B$ new constant orbits, with $A + B \le Q_{\mathrm{on}} + 1$.
- Counting $x \in \mathbb{Z}_r$ triggering any orbit collision or winning guess:
  - Identity hit $a_j + b_j x \equiv 0$: $\le A$ values.
  - Offline–Online collision $a_j + b_j x \equiv \omega c_i$: $\le u q_1 A$ values.
  - Online–Online collision (var–var + new-const–var): $\le u\bigl(\binom{A}{2} + A B\bigr) \le u\binom{A+B}{2} \le u\binom{Q_{\mathrm{on}}+1}{2}$ values.
  - Uncollided guess $\hat{x} = x$: $\le 1$ value.
- Dividing by $r = u N_{\mathrm{orb}}$ ($u \ge 2$):
  $$\Pr_{x,\sigma}[\mathcal{A}\text{ finds }x] \;\le\; \frac{(Q_{\mathrm{pre}}+1)(Q_{\mathrm{on}}+1) + \frac{1}{2}(Q_{\mathrm{on}}+1)(Q_{\mathrm{on}}+2)}{N_{\mathrm{orb}}}.$$
- Integrating $1 - F_{\mathrm{coll}}(q)$ for Las Vegas stopping time $\tau$ proves unconditionally in `ZFC`:
  $$\mathbb{E}[Q_{\mathrm{on}}] \;\ge\; u_{\max}\,\frac{W u_{\max} + \frac{2}{3}u_{\max}^2}{2 W u_{\max} + u_{\max}^2} - 1, \qquad u_{\max} = \sqrt{W^2 + 2 N_{\mathrm{orb}}} - W, \quad W = Q_{\mathrm{pre}} + 1.$$

### 2.2 Exact Constructive Hybrid DP Law (`Mills' Ratio`) & Three-Regime Phase Diagram
Using target-free step map $F(\bar{P}) = \mathrm{canon}(\bar{P} + A_{\psi(\bar{P})})$ ($A_j = [\alpha_j]G$) and wild chain seeds $P_0^{(k)} = [b_k]Q + [\beta_k]G$ ($b_k = 2k-1$ for $u=2$ so $b_{k_1} \pm b_{k_2} \not\equiv 0 \pmod r$ deterministically for all $k_1 < k_2 < r/4$, and random 64-bit $b_k$ for $u=6$), 100% of offline–online AND online–online collisions solve for $x$.
For Phase-1 coverage $W_{\mathrm{cov}} \le \min(Q_{\mathrm{pre}}, S L)$ and $\eta := W_{\mathrm{cov}} / \sqrt{N_{\mathrm{orb}}}$:
$$\mathbb{E}[T_{\mathrm{steps}}(W_{\mathrm{cov}}, L)] \;=\; \kappa_{\mathrm{cyc}}\sqrt{N_{\mathrm{orb}}}\;\mathcal{M}(\eta) + L, \qquad \mathcal{M}(\eta) = \sqrt{\frac{\pi}{2}}\,e^{\eta^2/2}\operatorname{erfc}\!\left(\frac{\eta}{\sqrt{2}}\right).$$
- **Regime I (Sub-Birthday Cliff, $\eta \ll 1$):** $\mathcal{M}(\eta) = \sqrt{\frac{\pi}{2}}\bigl(1 - \sqrt{\frac{2}{\pi}}\eta + \frac{\eta^2}{2} - \dots\bigr)$, saving $\Delta b(\eta) = \frac{1}{\ln 2}\sqrt{\frac{2}{\pi}}\eta + O(\eta^2) \approx 1.15110\,\eta$ bits!
  - `-1.0`b speedup ($\mathcal{M}(\eta) = \frac{1}{2}\sqrt{\pi/2}$): **$\eta_{-1\mathrm{b}} = 1.088 = 2^{0.122}$**.
  - `-5.0`b speedup ($\mathcal{M}(\eta) = \frac{1}{32}\sqrt{\pi/2}$): **$\eta_{-5\mathrm{b}} = 25.493 = 2^{4.672}$** (for $S \ge 2^{20}$; min storage $S_{\min}(-5\mathrm{b}) = \frac{8192}{\pi} \approx 2^{11.35}$).
- **Regime II ($T_{\mathrm{pre}}$-Bottlenecked Hyperbolic Regime, $\sqrt{N_{\mathrm{orb}}} \ll Q_{\mathrm{pre}} < \sqrt{S N_{\mathrm{orb}}}$):** Optimal $L = Q_{\mathrm{pre}}/S$ gives $T_{\mathrm{steps}} \approx N_{\mathrm{orb}}/Q_{\mathrm{pre}} \implies T_{\mathrm{pre}}\cdot T_{\mathrm{on}} \approx N_{\mathrm{orb}} C_{\mathrm{step}}^2$ (independent of $S$!).
- **Regime III ($S$-Bottlenecked `AI-GGM` Regime, $Q_{\mathrm{pre}} \ge \sqrt{S N_{\mathrm{orb}}}$):** Optimal $L = \sqrt{N_{\mathrm{orb}}/S}$ gives $T_{\mathrm{steps}} = 2\sqrt{N_{\mathrm{orb}}/S}$.

### 2.3 Exact Gate-Level Full-Adder ASIC Calibration (`Theorem 3` + Reconciliation of `104` $c_{\mathrm{step}}$ Placeholder)
- **Exact $w \times w$ Dadda Identity:** $w^2$ ANDs ($0.2 w^2$ FA) + $w(w-2)$ FAs + $w$ HAs ($0.4 w$ FA) $= 1.2 w^2 - 1.6 w$ FAs ($64$ FAs at $w = 8$).
- **Refined Subtractive Karatsuba / Toom-3 ($1\text{ FA} \le 5$ gates):**
  - $w = 255 / 256$: $M_{\mathrm{int}}(255) = 27{,}600$ FAs, $M_{\mathrm{int}}(256) = 27{,}800$ FAs (`Toom-3` $27{,}750$ FAs, 5-level Karatsuba $29{,}900$ FAs); squaring $S_{\mathrm{int}}(255/256) = 17{,}450 / 17{,}580$ FAs.
  - $w = 384$: `Toom-3` on $3 \times 128$b limbs: $M_{\mathrm{int}}(384) = 53{,}970$ FAs, $S_{\mathrm{int}}(384) = 31{,}950$ FAs.
- **Special-Prime Reduction FAs & Total $\mathbb{F}_p$-Mult / Step FAs (`5M + 1S + 6 Add + Canon`):**
  1. `Ed25519` / `Curve25519` ($p = 2^{255}-19$): $+1{,}060$ red FAs $\implies C_{\mathrm{M}} = 28{,}660$ ($2^{14.807}$), $C_{\mathrm{S}} = 18{,}510$ ($2^{14.176}$); $C_{\mathrm{step}} = \mathbf{166{,}390\text{ FAs}} = \mathbf{2^{17.344}}$! (Birationally isomorphic to short Weierstrass via $X = u + 486662/3$; x-only `X25519` lifts in $1$ sqrt mod $p$, with $\pm Q$ absorbed into $u=2$ for **0.00 bits** penalty; beats native Twisted Edwards mixed $7\mathrm{M}$+inv or affine $9\mathrm{M}+1\mathrm{S}$.)
  2. `secp256k1` ($p = 2^{256}-2^{32}-977$): $+1{,}900$ red FAs $\implies C_{\mathrm{M}} = 29{,}700$ ($2^{14.858}$), $C_{\mathrm{S}} = 19{,}480$; GLV $u=6$ canonicalization uses 1 window-4 constant mult $x' = \beta x \bmod p$ ($15{,}680$ FAs $= 0.53\,C_{\mathrm{M}}$) + $\beta^2 x \equiv -(x + x') \bmod p$ ($512$ FAs, 0 mults!); $C_{\mathrm{step}} = \mathbf{189{,}540\text{ FAs}} = \mathbf{2^{17.532}}$!
  3. `NIST P-256`: $+2{,}700$ Solinas 9-vector CSA FAs $\implies C_{\mathrm{M}} = 30{,}500$ ($2^{14.897}$), $C_{\mathrm{S}} = 20{,}280$; $C_{\mathrm{step}} = \mathbf{177{,}400\text{ FAs}} = \mathbf{2^{17.437}}$! (Compare generic 256b Montgomery $C_{\mathrm{M}} \approx 72{,}800$ FAs $\implies C_{\mathrm{step}} \approx 415{,}000 = 2^{18.66}$: special primes save **$-1.22\text{ to }-1.32$ bits** vs Karatsuba-Montgomery and **$-2.2\text{ to }-2.3$ bits** vs schoolbook CIOS Montgomery!)
  4. `NIST P-384`: $+4{,}400$ Solinas 10-vector CSA FAs $\implies C_{\mathrm{M}} = 58{,}370$ ($2^{15.833}$), $C_{\mathrm{S}} = 36{,}350$; $C_{\mathrm{step}} = \mathbf{335{,}100\text{ FAs}} = \mathbf{2^{18.354}}$!
  5. Legacy `NIST P-192` / `P-224`: $C_{\mathrm{step}} = 108{,}000$ ($2^{16.721}$) / $140{,}700$ ($2^{17.102}$).
  *(Unit Reconciliation Note: `104` Table 1 used an uncalibrated $1.0\cdot w\log_2 w$ + $2.8\mathrm{M}$ placeholder $c_{\mathrm{step}}(G_1) \approx 11.2$ on `BN254`; true full-adder `bit-ops` add $+6.2$b to $G_1$ `vOW`, delaying `104`'s $G_1$ `vOW` crossovers $S^*$ by $+12.4$ bits in favor of Two-Phase `SexTNFS`!)*

### 2.4 Master Numerical Verification Summary ($\log_2$ Dedicated-ASIC `bit-ops`)
- **Single-Phase ($M = 1, T_{\mathrm{pre}} = 0$):**
  - `P-192`: $2^{112.57}$ | `P-224`: $2^{128.95}$ | **`Ed25519`/`Curve25519`: $2^{143.19}$** | **`secp256k1`: $2^{144.62}$** | **`NIST P-256`: $2^{145.29}$** | **`NIST P-384`: $2^{210.20}$**
- **Constrained Two-Phase ($T_{\mathrm{pre}} = 2^{120}$, any $S$ up to $\infty$):**
  - `P-192`: **$2^{104.44}$** (`-8.13`b speedup, saturated already at $S = 2^{32} = 128\text{ GB}$!)
  - `P-224`: **$2^{128.95}$** (`-0.0030`b)
  - `Ed25519`: **$2^{143.19}$** (`-0.00000015`b, $\eta = 2^{-22.84}$) | `-1b` needs $2^{142.97}$ (`FAST-KILL`), `-5b` needs $2^{147.52}$ (`FAST-KILL`)
  - `secp256k1`: **$2^{144.62}$** (`-0.00000006`b, $\eta = 2^{-24.24}$) | `-1b` needs $2^{144.36}$ (`FAST-KILL`), `-5b` needs $2^{148.91}$ (`FAST-KILL`)
  - `P-256`: **$2^{145.29}$** (`-0.00000004`b, $\eta = 2^{-24.94}$) | `-1b` needs $2^{145.06}$ (`FAST-KILL`), `-5b` needs $2^{149.61}$ (`FAST-KILL`)
  - `P-384`: **$2^{210.20}$** (`0.00`b, $\eta = 2^{-89.85}$) | `-1b` needs $2^{209.98}$ (`FAST-KILL`), `-5b` needs $2^{214.53}$ (`FAST-KILL`)
- **Multi-Target `Batch-M` (`1-of-M` = $0.00$b gain; `All-M` amortized $T_{\mathrm{tot}}/M = T_{\mathrm{1\text{-}phase}} \cdot 2^{0.174 - \frac{1}{2}\log_2 M}$):**
  - `Ed25519`: $M = 2^{12} \to \mathbf{2^{137.37}}/M$ ($2^{149.37}$ tot); $M = 2^{20} \to \mathbf{2^{133.37}}/M$ ($2^{153.37}$ tot); $M = 2^{28} \to \mathbf{2^{129.37}}/M$ ($2^{157.37}$ tot)
  - `secp256k1`: $M = 2^{12} \to \mathbf{2^{138.79}}/M$ ($2^{150.79}$ tot); $M = 2^{20} \to \mathbf{2^{134.79}}/M$ ($2^{154.79}$ tot); $M = 2^{28} \to \mathbf{2^{130.79}}/M$ ($2^{158.79}$ tot)
  - `P-256`: $M = 2^{12} \to \mathbf{2^{139.46}}/M$ ($2^{151.46}$ tot); $M = 2^{20} \to \mathbf{2^{135.46}}/M$ ($2^{155.46}$ tot); $M = 2^{28} \to \mathbf{2^{131.46}}/M$ ($2^{159.46}$ tot)
  - `P-384`: $M = 2^{12} \to \mathbf{2^{204.38}}/M$ ($2^{216.38}$ tot); $M = 2^{20} \to \mathbf{2^{200.38}}/M$ ($2^{220.38}$ tot); $M = 2^{28} \to \mathbf{2^{196.38}}/M$ ($2^{224.38}$ tot)
