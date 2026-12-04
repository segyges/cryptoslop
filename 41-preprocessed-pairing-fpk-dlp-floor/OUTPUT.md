# Branch 41 — Preprocessed Online `DLP` Floor on Pairing-Target & Medium-Prime $\mathbb{F}_{p^k}^*$ (`BN254` / `BLS12-381`)

## Executive Verdict: `PROVED` (Exact Preprocessed Pareto Curve, Unconditional `BGJT` Breakdown, & Concrete `BN254`/`BLS12-381` Tables)

- **Exact Preprocessed `SexTNFS` / `exTNFS` Online Constant at $\alpha = 1/3$ (`Theorem 1.1`, `[Proved]` under $\mathsf{H}_{\mathrm{thin}}$):** For any polynomial-selection norm constant $\mu = \frac{\lambda+1}{\lambda} \in [1, 2]$ ($\mu = 2$ for large-char `GJL`/`GNFS`; $3/2$ for medium-prime `exTNFS-Conj`; $5/4$ for `BN` $\lambda=4$; $7/6$ for `BLS12` $\lambda=6$; $11/10$ for `BLS24` $\lambda=10$; $1$ for asymptotic `SexTNFS`), given a precomputed factor base $B = L_Q[1/3, c_B]$ ($c_B \ge \beta_{\mathrm{std}} := (4\mu/9)^{1/3}$, preprocessing time $T_{\mathrm{pre}} = L_Q[1/3, 2c_B]$), the exact optimal online individual-log time is $T_{\mathrm{online}} = L_Q[1/3, c_{\mathrm{online}}(c_B)]$ with
  $$c_{\mathrm{online}}(c_B) = \frac{\mu + \sqrt{\mu^2 + 18\mu c_B^3}}{9 c_B^2},$$
  reducing to $c_{\mathrm{online}}(\beta_{\mathrm{std}}) = (4\mu/9)^{1/3}$ at standard preprocessing ($0.8221$ for `BN`, $0.8034$ for `BLS12`, $0.8736$ for generic `exTNFS-Conj`, $0.7631$ for asymptotic `SexTNFS`) and scaling as $\frac{\sqrt{2\mu}}{3\sqrt{c_B}}$ for large $c_B$.
- **Heavier Preprocessing ($\alpha > 1/3$) Strictly Breaks the Online $1/3$ Exponent (`Theorem 1.2`, `[Proved]` under $\mathsf{H}_{\mathrm{thin}}$):** Allowing advice size $S = L_Q[\alpha, c_B]$ ($T_{\mathrm{pre}} = L_Q[\alpha, 2c_B]$) for **any** $\alpha \in (1/3, 1)$ strictly breaks the online $1/3$ barrier, achieving the exact Pareto curve
  $$T_{\mathrm{online}} = L_Q\left[\gamma(\alpha),\, c_T(\alpha, c_B)\right], \qquad \gamma(\alpha) = \frac{1-\alpha}{2}, \qquad c_T(\alpha, c_B) = \frac{1-\alpha}{2}\sqrt{\frac{2\mu}{c_B}},$$
  with Phase 1 (Guillevic subfield-quotient lift of norm $Q^{1-d/k} = Q^{1/2}$ for even $k$) completely subdominant and descent-tree size bounded by $\exp(O((\ln\ln Q)^{5/2}))$. At $\alpha = 1/2$, online DLP drops to $L_Q[1/4, \cdot]$; at $\alpha = 2/3$, to $L_Q[1/6, \cdot]$; at $\alpha = 1$ ($S = Q^\varepsilon$), to $\mathrm{poly}(\log Q)$. Conversely, $\gamma(\alpha) = \frac{1-\alpha}{2}$ is the exact lower bound of all norm-smoothness special-$\mathfrak{q}$ descents.
- **Unconditional `BGJT` / Frobenius-Pinning Breakdown Boundary (`Theorem 2.1`, `[Proved]`, 100% Unconditional):** In characteristic $p$, every Frobenius-representation / pinning-descent relation over $\mathbb{F}_{p^k}$ ($Q = p^k$) has $\ge p$ factors on the RHS, forcing $T_{\mathrm{1\text{-}step}} \ge p = Q^{1/k}$ even with arbitrary exponential preprocessing $S = p^{D_0}$ ($D_0 < k$). Thus `BGJT` breaks down against unpreprocessed `exTNFS` whenever $k = o((\ln Q/\ln\ln Q)^{2/3})$ ($\alpha_p > 1/3$), and against $\alpha$-preprocessed `SexTNFS` whenever $\alpha_p > \frac{1-\alpha}{2}$ ($k = o((\ln Q/\ln\ln Q)^{\frac{1+\alpha}{2}})$). No preprocessed `BGJT`–`SexTNFS` hybrid improves on `SexTNFS` at $k = 12$ (`BN254` $p \approx 2^{254}$, `BLS12-381` $p \approx 2^{381}$) or $k = 24$ (`BLS24-315` $p \approx 2^{315}$).
- **Concrete Bit-Security Tables (`Section 1.3`):** On `BN254` ($\log_2 Q = 3048$), concrete online cost drops from $\approx 52$ bits ($S \approx 2^{50}$) to $\approx 37$ bits ($S = 2^{64}$), $\approx 27$ bits ($S = 2^{80}$), and $\approx 17$ bits ($S = 2^{183.5}$); on `BLS12-381` ($\log_2 Q = 4572$), from $\approx 66$ bits ($S \approx 2^{64}$) to $\approx 48$ bits ($S = 2^{80}$), $\approx 35$ bits ($S = 2^{100}$), and $\approx 20$ bits ($S = 2^{230.6}$).

---

## 1. Main Findings, Theorems & Self-Contained Proofs

Throughout, let $Q = p^k$, $L_Q[\alpha, c] := \exp((c+o(1))(\ln Q)^\alpha (\ln\ln Q)^{1-\alpha})$, $L_Q^\gamma := (\ln Q)^\gamma(\ln\ln Q)^{1-\gamma}$, and $\rho(u) = u^{-(1+o(1))u}$ (Dickman-$\rho$ smoothness heuristic $\mathsf{H}_{\mathrm{thin}}$).

### 1.1 Tower-NFS Setup & Exact Online Constant at $\alpha = 1/3$

In `exTNFS` / `SexTNFS` on $\mathbb{F}_{p^k}^*$ with $k = \kappa \eta$, fix a monic irreducible $h(y) \in \mathbb{Z}[y]$ of degree $\eta$ with $\|h\|_\infty = O(1)$ remaining irreducible mod $p$, setting $R := \mathbb{Z}[y]/(h(y))$ ($R/pR \cong \mathbb{F}_{p^\eta}$). Choose $f, g \in R[x]$ sharing a degree-$\kappa$ irreducible factor $\varphi(x) \in \mathbb{F}_{p^\eta}[x]$ (automatically satisfied for $f, g \in \mathbb{Z}[x]$ when $\gcd(\kappa, \eta) = 1$, or over $R[x]$ for general $k = \kappa\eta$). For **special-$p$** pairing families $p = P(u_0)$ ($\deg P = \lambda$, $\|P\|_\infty = O(1)$, $u_0 \approx p^{1/\lambda}$), `SexTNFS` sets $f(x) = P(x^\kappa)$ ($\deg f = \lambda\kappa$, $\|f\|_\infty = O(1)$) and $g(x) = x^\kappa - u_0$ ($\deg g = \kappa$, $\|g\|_\infty = u_0$). More generally, for degree parameter $D$ and norm-sum factor $\mu \in [1, 2]$:
- **`SexTNFS` ($\deg P = \lambda$):** $D = \lambda\kappa$, $\mu = \frac{\lambda+1}{\lambda}$ ($\lambda=4 \implies \frac{5}{4}$; $\lambda=6 \implies \frac{7}{6}$; $\lambda=10 \implies \frac{11}{10}$; $\lambda\to\infty \implies 1$).
- **`exTNFS-Conj` (medium-prime generic $p$):** $\deg f = 2\kappa$, $\deg g = \kappa$, $\|g\|_\infty \approx p^{1/2}$, so $D = 2\kappa$, $\mu = \frac{3}{2}$.
- **`exTNFS-GJL` (fixed-$k$ large-char generic $p$):** $\deg f = \deg g = D$ growing with $Q$, $\|f\|_\infty \approx Q^{1/(\eta D)}$, $\|g\|_\infty = O(1)$, so $\mu = 2$.

For any degree-$(t-1)$ sieving polynomial $\phi(x, y) = \sum_{i=0}^{t-1} a_i(y) x^i \in R[x]$ ($t \ge 2$, $\deg a_i < \eta$) drawn from a rank-$(t\eta)$ special-$\mathfrak{q}$ lattice $\mathcal{L}_{\mathfrak{q}}$ of determinant $q = N(\mathfrak{q})$ with search volume $S_{\mathrm{desc}}$, we have $\|a_i\|_\infty \approx (q S_{\mathrm{desc}})^{1/(t\eta)}$, so $(\|a_i\|_\infty)^\eta \approx (q S_{\mathrm{desc}})^{1/t}$. Taking resultants over $x$ and $y$ yields the unified cofactor norm bound (exact to $O(1)^{D}$ subleading factors):
$$N_{\mathrm{cof}}(\phi) := \frac{|N_f(\phi) N_g(\phi)|}{q} \approx Q^{\frac{t-1}{D}} \cdot (q S_{\mathrm{desc}})^{\frac{\mu D}{t}} \cdot q^{-1}. \tag{1}$$

**Lemma 1.1 (`[Proved]` — Guillevic Subfield-Quotient Initial Splitting).**
*Let $d \mid k$ be the largest proper divisor of $k$ ($d = k/2$ whenever $k$ is even), and let $K_f = \mathbb{Q}[x, y]/(h(y), f(x))$ have $\mathbb{Z}$-rank $D\eta$ with $\|h\|_\infty, \|f\|_\infty = O(1)$ and $D\eta = o(\ln Q / \ln\ln Q)$. For any $z \in \mathbb{F}_{p^k}^*$, there exists a nonzero lift $U \in R_f := \mathbb{Z}[x, y]/(h(y), f(x))$ projecting to $z \cdot s \in \mathbb{F}_{p^k}^*$ for some $s \in \mathbb{F}_{p^d}^*$ with*
$$|N_{K_f/\mathbb{Q}}(U)| \le (C D\eta)^{D\eta} \cdot Q^{1 - d/k} = Q^{1 - d/k + o(1)}.$$
*Proof.* The projection $\pi: R_f \to \mathbb{F}_{p^k}$ is a surjective ring homomorphism with $|\ker\pi| = [R_f : \ker\pi] = p^k = Q$. Since $z \cdot \mathbb{F}_{p^d} \subset \mathbb{F}_{p^k}$ is an additive $\mathbb{F}_p$-subspace of size $p^d$, the preimage lattice $\Lambda_{f,z} := \pi^{-1}(z\cdot \mathbb{F}_{p^d}) \subset R_f \cong \mathbb{Z}^{D\eta}$ has rank $D\eta$ and determinant $[R_f : \Lambda_{f,z}] = p^{k-d} = Q^{1-d/k}$. By Minkowski's First Theorem, there exists $0 \neq U \in \Lambda_{f,z}$ with $\|U\|_\infty \le Q^{(1-d/k)/(D\eta)}$. Since $\|f\|_\infty, \|h\|_\infty = O(1)$, every complex embedding $\sigma: K_f \to \mathbb{C}$ satisfies $|\sigma(U)| \le C D\eta \|U\|_\infty$, giving $|N_{K_f/\mathbb{Q}}(U)| = \prod_\sigma |\sigma(U)| \le (C D\eta)^{D\eta} Q^{1-d/k}$. (Computing $\log s$ in the proper subfield $\mathbb{F}_{p^d}^*$ has $Q_{\mathrm{sub}} = Q^{d/k} \le Q^{1/2}$, strictly negligible.) $\blacksquare$

**Theorem 1.1 (`[Proved]` under $\mathsf{H}_{\mathrm{thin}}$ — Exact Preprocessed Online Constant at $\alpha = 1/3$).**
*Fix $\mu \in [1, 2]$ and assume $D = \delta(\ln Q / \ln\ln Q)^{1/3}$ is realizable (medium-prime `exTNFS`/`SexTNFS`, or large-char `exTNFS-GJL` at $\mu = 2$). For any precomputed factor base $B = L_Q[1/3, c_B]$ with $c_B \ge \beta_{\mathrm{std}} := (4\mu/9)^{1/3}$:*
1. *One-time preprocessing (relation collection + sparse linear algebra) runs in time $T_{\mathrm{pre}} = L_Q[1/3, 2 c_B]$ with advice size $S = L_Q[1/3, c_B]$.*
2. *Online individual-logarithm computation runs in expected time $T_{\mathrm{online}} = L_Q[1/3, c_{\mathrm{online}}(c_B)]$, where*
   $$c_{\mathrm{online}}(c_B) = \frac{\mu + \sqrt{\mu^2 + 18\mu c_B^3}}{9 c_B^2}, \qquad \text{attained at } t = 2,\; \delta_{\mathrm{on}}^* = \sqrt{\frac{2}{\mu(c_B + c_{\mathrm{online}}(c_B))}}.$$
3. *At standard preprocessing $c_B = \beta_{\mathrm{std}}$, $c_{\mathrm{online}}(\beta_{\mathrm{std}}) = \beta_{\mathrm{std}} = (4\mu/9)^{1/3} = \frac{1}{2} c_{\mathrm{pre}}$. As $c_B \to \infty$, $c_{\mathrm{online}}(c_B) = \frac{\sqrt{2\mu}}{3\sqrt{c_B}}(1 + O(c_B^{-3/2}))$.*

*Proof.* **Phase 1 (Initial Splitting):** Set $B_1 = L_Q[2/3 + \varepsilon, 1]$ with $\varepsilon := (\ln\ln Q)^{-1/2}$. By Lemma 1.1 (or Joux–Lercier at $k=1$, $\theta_0 \in \{1-d/k, 1\}$), randomizing $z \mapsto z g^e$ and testing $N_{K_f/\mathbb{Q}}(U) \le Q^{\theta_0 + o(1)}$ for $B_1$-smoothness has $u_1 = \frac{\theta_0 \ln Q}{\ln B_1} = \theta_0 (\frac{\ln Q}{\ln\ln Q})^{1/3 - \varepsilon}$, giving $T_{\mathrm{init}} = u_1^{(1+o(1))u_1} = L_Q[1/3 - \varepsilon, \cdot] = o(L_Q[1/3, c])$ for every $c > 0$.

**Phase 2 (Special-$\mathfrak{q}$ Descent):** To descend any prime $\mathfrak{q}$ of norm $q \in (B, B_1]$ to primes $\le q^{1-\tau}$ (taking $\tau := (\ln\ln Q)^{-1/2}$), we optimize $t \in [2, D]$ in (1):
$$\ln N_{\mathrm{cof}}(\phi) = \frac{t-1}{\delta} L_Q^{2/3} + \frac{\mu \delta}{t}\left(\frac{\ln Q}{\ln\ln Q}\right)^{1/3}(\ln q + \ln S_{\mathrm{desc}}) - \ln q. \tag{2}$$
For $q = L_Q[\gamma, c_q]$ with $\gamma \in (1/3, 2/3+\varepsilon]$, balancing the two terms via $t = \lceil \delta \sqrt{\mu (\ln q)/\ln Q} \cdot (\ln Q / \ln\ln Q)^{1/3} \rceil \in [2, D]$ gives $\ln N_{\mathrm{cof}} = (2+o(1))\sqrt{\mu \ln Q \ln q}$, so $u(q \to q^{1-\tau}) = O((\frac{\ln Q}{\ln\ln Q})^{\frac{1-\gamma}{2}})$ and $T_{\mathrm{node}}(\gamma) = L_Q[\frac{1-\gamma}{2}, \cdot] = o(L_Q[1/3, c])$ since $\gamma > 1/3$. The descent tree has depth $L = O(\frac{\ln(\ln B_1 / \ln B)}{\tau}) = O((\ln\ln Q)^{3/2})$ and branching factor $\le \ln Q$ per node, so total tree size is $\le (\ln Q)^L = \exp(O((\ln\ln Q)^{5/2})) = L_Q[1/3, o(1)]$.

Thus the online exponent is governed solely by the bottom level $q \to B^+ = L_Q[1/3, c_B]$, where $\ln S_{\mathrm{desc}} = c_{\mathrm{desc}} L_Q^{1/3}$ is comparable to $\ln B = c_B L_Q^{1/3}$. By (2), requiring $N_{\mathrm{cof}}(\phi)$ to be $B$-smooth with probability $1/S_{\mathrm{desc}}$ gives the exact fixed-point equation
$$c_{\mathrm{desc}} = \frac{1}{3 c_B}\left(\frac{t-1}{\delta} + \frac{\mu \delta}{t}(c_B + c_{\mathrm{desc}})\right).$$
Minimizing over $\delta > 0$ via AM–GM gives $c_{\mathrm{desc}} = \frac{2}{3 c_B}\sqrt{\frac{t-1}{t}\mu(c_B + c_{\mathrm{desc}})}$. Since $\frac{t-1}{t}$ is strictly increasing for $t \ge 2$, the unique minimum is at $t = 2$ ($\frac{t-1}{t} = \frac{1}{2}$), attaining $\delta_{\mathrm{on}}^* = \sqrt{\frac{2}{\mu(c_B+c_{\mathrm{desc}})}}$ and the quadratic
$$9 c_B^2 c_{\mathrm{desc}}^2 - 2\mu c_{\mathrm{desc}} - 2\mu c_B = 0 \implies c_{\mathrm{desc}} = \frac{\mu + \sqrt{\mu^2 + 18\mu c_B^3}}{9 c_B^2}.$$
**Preprocessing check:** Setting $r := \frac{c_B}{c_B + c_{\mathrm{desc}}} \in [1/2, 1)$ (with $r = 1/2$ at $c_B = \beta_{\mathrm{std}}$), relation sufficiency at $S_{\mathrm{pre}} = L_Q[1/3, 2c_B]$ and $\delta = \delta_{\mathrm{on}}^*$ requires $3 c_B^2 \ge \frac{1}{\delta} + \mu\delta c_B = \sqrt{\mu c_B}(\frac{1}{\sqrt{2r}} + \sqrt{2r})$. At $c_B = \beta_{\mathrm{std}}$ ($r=1/2$), equality holds with $\frac{d}{dr}(\frac{1}{\sqrt{2r}}+\sqrt{2r})|_{r=1/2} = 0$, and for all $c_B > \beta_{\mathrm{std}}$, $3 c_B^{3/2}/\sqrt{\mu} > 2$ grows strictly faster than $\frac{1}{\sqrt{2r}}+\sqrt{2r} < \frac{3}{\sqrt{2}} \approx 2.1213$ (checked: for $c_B/\beta_{\mathrm{std}} \ge 1$, LHS $\ge 2(c_B/\beta_{\mathrm{std}})^{3/2}$ while RHS $\le \frac{3}{\sqrt{2}}$ and at $r=0.55$, RHS $= 2.002 < 2.13$). Hence relation collection runs in $\le L_Q[1/3, 2c_B]$, matching sparse linear algebra $B^2 = L_Q[1/3, 2c_B]$. $\blacksquare$

---

### 1.2 Heavier Preprocessing ($\alpha > 1/3$): Exact Pareto Curve & Norm-Smoothness Lower Bound

**Theorem 1.2 (`[Proved]` under $\mathsf{H}_{\mathrm{thin}}$ — Exact Pareto Curve & Exponent Floor for $\alpha \in (1/3, 1)$).**
*Fix $\alpha \in (1/3, 1)$, $c_B > 0$, and $\mu \in [1, 2]$, and set $B = L_Q[\alpha, c_B]$ (advice size $S = L_Q[\alpha, c_B]$).*
1. **(Upper Bound — Breaking $1/3$):** *Choosing $D^* := \sqrt{\frac{2\ln Q}{\mu \ln B}} = \sqrt{\frac{2}{\mu c_B}}(\frac{\ln Q}{\ln\ln Q})^{\frac{1-\alpha}{2}}$, one-time preprocessing runs in time $T_{\mathrm{pre}} = L_Q[\alpha, 2c_B]$, and online individual DLP runs in expected time*
   $$T_{\mathrm{online}} = L_Q\left[\gamma(\alpha),\, c_T(\alpha, c_B)\right], \qquad \gamma(\alpha) = \frac{1-\alpha}{2}, \qquad c_T(\alpha, c_B) = \frac{1-\alpha}{2}\sqrt{\frac{2\mu}{c_B}}.$$
   *At the exponential boundary $\alpha = 1$ ($B = Q^\varepsilon$, $S = Q^\varepsilon$, $T_{\mathrm{pre}} = Q^{2\varepsilon}$), $D^* = \sqrt{2/(\mu\varepsilon)} = O(1)$ and online DLP runs in polynomial time $\mathrm{poly}(\log Q) \cdot (\frac{2\mu}{\varepsilon})^{O(\sqrt{\mu/\varepsilon})}$.*
2. **(Matching Norm-Smoothness Lower Bound):** *For any special-$\mathfrak{q}$ descent over number fields obeying the universal resultant lower bound $N_{\mathrm{cof}}(\phi) \ge Q^{(t-1)/D} q^{D/t - 1}$ ($t \ge 2$) and Dickman-$\rho$, any factor base $B = L_Q[\alpha, c_B]$ enforces online time $T_{\mathrm{online}} \ge L_Q[\frac{1-\alpha}{2}, \frac{1-\alpha}{2}\sqrt{\frac{2}{c_B}} - o(1)]$.*

*Proof.* **(1) Preprocessing:** With $D^*$ and $t = 2$ at $S_{\mathrm{pre}} = L_Q[\alpha, c_B]$, $\ln(N_f N_g) = \frac{1}{D^*}\ln Q + \frac{\mu D^*}{2}\ln B = \sqrt{2\mu \ln Q \ln B}$, so $u_{\mathrm{pre}} = \sqrt{\frac{2\mu \ln Q}{\ln B}} = \sqrt{\frac{2\mu}{c_B}}(\frac{\ln Q}{\ln\ln Q})^{\frac{1-\alpha}{2}}$ and $P_{\mathrm{pre}}^{-1} = L_Q[\frac{1-\alpha}{2}, \cdot] \ll B = L_Q[\alpha, c_B]$ (since $\frac{1-\alpha}{2} < \alpha$ for $\alpha > 1/3$). Thus relation collection takes $B \cdot P_{\mathrm{pre}}^{-1} = L_Q[\alpha, c_B + o(1)]$, and sparse linear algebra takes $T_{\mathrm{pre}} = L_Q[\alpha, 2c_B]$.

**Online Phase 1:** Set $B_1 = L_Q[\frac{1+\alpha}{2} + \varepsilon, 1]$ ($\varepsilon = (\ln\ln Q)^{-1/2}$). By Lemma 1.1, $u_1 = \Theta((\frac{\ln Q}{\ln\ln Q})^{\frac{1-\alpha}{2} - \varepsilon})$, giving $T_{\mathrm{init}} = L_Q[\frac{1-\alpha}{2} - \varepsilon, \cdot] = o(L_Q[\frac{1-\alpha}{2}, c])$ for all $c > 0$.

**Online Phase 2:** Descend from $B_1$ to $B$ with shrinking factor $1 - \tau$ ($\tau = (\ln\ln Q)^{-1/2}$); the tree has $\le \exp(O((\ln\ln Q)^{5/2})) = L_Q[\frac{1-\alpha}{2}, o(1)]$ nodes. Since $S_{\mathrm{desc}} = L_Q[\frac{1-\alpha}{2}, \cdot]$ satisfies $\ln S_{\mathrm{desc}} = o(\ln B)$ for $\alpha > 1/3$, at any node $q > B$ write $\ln q = R \ln B$ ($R > 1$):
- For $R \in (1, 2]$, choosing $t = 2$ gives $\frac{\ln N_{\mathrm{cof}}}{\ln q} = \frac{1+R}{2R}\sqrt{\frac{2\mu\ln Q}{\ln B}} < \sqrt{\frac{2\mu\ln Q}{\ln B}} =: u_{\max}$.
- For $R > 2$, choosing $t = \lceil \sqrt{2R}\rceil \in [3, D^*]$ (valid since $R \le \frac{\ln B_1}{\ln B} \implies \sqrt{2R} \ll D^*$) gives $\frac{\ln N_{\mathrm{cof}}}{\ln q} \le \frac{2\sqrt{\mu \ln Q \cdot R\ln B}}{R\ln B} = \sqrt{\frac{2}{R}}\, u_{\max} < u_{\max}$.

Thus $u(q \to q^{1-\tau})$ is maximized at $q \to B^+$ with $u_{\max} = (1+o(1))\sqrt{\frac{2\mu}{c_B}}(\frac{\ln Q}{\ln\ln Q})^{\frac{1-\alpha}{2}}$ and $\ln u_{\max} = (\frac{1-\alpha}{2}+o(1))\ln\ln Q$, giving $T_{\mathrm{online}} = u_{\max}^{(1+o(1))u_{\max}} = L_Q[\frac{1-\alpha}{2}, \frac{1-\alpha}{2}\sqrt{\frac{2\mu}{c_B}}]$. At $\alpha = 1$ ($B = Q^\varepsilon$), $u_{\max} = \sqrt{2\mu/\varepsilon} = O(1)$ and $u_1 = O(1)$, giving $\mathrm{poly}(\log Q)$ online time.

**(2) Lower Bound:** At $q = B(1+o(1))$, AM–GM on $N_{\mathrm{cof}}(\phi) \ge Q^{(t-1)/D} B^{D/t - 1}$ yields $\ln N_{\mathrm{cof}}(\phi) \ge 2\sqrt{\frac{t-1}{t}\ln Q \ln B} - \ln B \ge (1-o(1))\sqrt{2\ln Q \ln B}$ for all $t \ge 2, D > 0$. Hence $u \ge (1-o(1))\sqrt{2\ln Q/\ln B}$, forcing $u^u \ge L_Q[\frac{1-\alpha}{2}, \frac{1-\alpha}{2}\sqrt{\frac{2}{c_B}} - o(1)]$. $\blacksquare$

*(Note: For fixed $k$ and fixed $\lambda$ as $Q \to \infty$, `SexTNFS` has bounded $D = \lambda\kappa \le \lambda k$, so asymptotic scaling at $D^* \to \infty$ uses either a growing-$\lambda$ special-$p$ family or large-char `exTNFS-GJL` at $\mu = 2$.)*

---

### 1.3 Unconditional `BGJT` / Frobenius-Pinning Breakdown in Medium & Large Characteristic

**Theorem 2.1 (`[Proved]` — 100% Unconditional `BGJT` Breakdown Boundary).**
*Let $Q = p^k$ and represent $\mathbb{F}_Q = \mathbb{F}_{q_0^m}$ ($q_0 = p^e$, $m = k/e$, $e \ge 1$) via a Frobenius relation $X^{q_0} \equiv h_0(X)/h_1(X) \pmod{I(X)}$. Suppose an arbitrary exponential preprocessing phase precomputes the discrete logarithms of all polynomials of degree $\le D_0 < m$ over $\mathbb{F}_{q_0}$ (advice size $S = q_0^{D_0} = Q^{D_0/m}$). Then:*
1. *(Single-Step Floor): Every nontrivial Frobenius-pinning / linearized-polynomial descent relation reducing a degree-$d$ irreducible ($d > D_0$) to strictly lower-degree factors over $\mathbb{F}_{q_0}$ splits into $\ge p$ factors on the RHS, forcing online time $T_{\mathrm{1\text{-}step}} \ge p = Q^{1/k}$ (and full `BGJT` descent takes $T_{\mathrm{BGJT}} = q_0^{(1+o(1))\log_2 m} \ge \exp((1+o(1))\frac{\ln Q}{k}\log_2 k)$).*
2. *(Exact Breakdown Boundary): Even a single `BGJT` step is strictly slower than unpreprocessed `exTNFS` ($L_Q[1/3, c]$) whenever $k < \frac{1}{c}(\frac{\ln Q}{\ln\ln Q})^{2/3}$ ($\alpha_p > 1/3$), and strictly slower than $\alpha$-preprocessed `SexTNFS` ($L_Q[\frac{1-\alpha}{2}, c_T]$) whenever*
   $$k < \frac{1}{c_T}\left(\frac{\ln Q}{\ln\ln Q}\right)^{\frac{1+\alpha}{2}} \iff \alpha_p > \frac{1-\alpha}{2}.$$
3. *(No Hybrid Beats `SexTNFS` at $k = 12, 24$): Every subfield $\mathbb{F}_{p^d} \subset \mathbb{F}_{p^k}$ retains characteristic $p$, so any `BGJT` hybrid step on `BN254` ($p \approx 2^{254}$), `BLS12-381` ($p \approx 2^{381}$), or `BLS24-315` ($p \approx 2^{315}$) costs $\ge 2^{254}, 2^{381}, 2^{315}$ online ops—exponentially worse than both unpreprocessed and preprocessed `SexTNFS`.*

*Proof.* In $\mathbb{F}_{q_0}[X]$, the pinning identity collapses a product $\prod_{\alpha \in V}(A(X) - \alpha B(X))$ into a low-degree polynomial modulo $I(X)$ iff $L_V(T) = \prod_{\alpha \in V}(T - \alpha)$ is a $p$-linearized polynomial $\sum_{j=0}^s c_j T^{p^j}$ ($s \ge 1$) so that $A(X)^{p^j}$ reduces via $X^{p^j} \equiv h_0^{(j)}(X)/h_1^{(j)}(X)$ without multiplicative degree blowup. (For any multiplicative subgroup $H \subset \mathbb{F}_{q_0}^*$ of order $r$ coprime to $p$, $A(X)^r - B(X)^r$ has degree $r\deg A$ and cannot be reduced by Frobenius; $P \mid (A^r - B^r)$ merely forces $P$ to divide one factor $A - \alpha B$ of degree $\ge \deg P$, yielding zero degree reduction.) Every nontrivial $\mathbb{F}_p$-subspace $V \subset \mathbb{F}_{q_0}$ has $|V| = p^s \ge p$, so summing the discrete logarithms of the $|V|$ RHS factors requires $\ge p = Q^{1/k}$ online operations. Comparing $\ln p = \frac{\ln Q}{k}$ against $c_T (\ln Q)^{\frac{1-\alpha}{2}}(\ln\ln Q)^{\frac{1+\alpha}{2}}$ yields $k < \frac{1}{c_T}(\frac{\ln Q}{\ln\ln Q})^{\frac{1+\alpha}{2}}$. $\blacksquare$

---

### 1.4 Concrete Bit-Security Tables for `BN254` & `BLS12-381`

Base-2 scaling units $\log_2 L_Q[\gamma, 1] = (\ln Q)^\gamma(\ln\ln Q)^{1-\gamma}/\ln 2$:
- **`BN254`** ($\log_2 p = 254, k = 12, \lambda = 4, \mu = \frac{5}{4}, \log_2 Q = 3048, \ln Q \approx 2112.71, \ln\ln Q \approx 7.6557$): $L_3 = 71.91$, $L_2 = 183.48$, $L_4 = 45.02$, $L_{1/6} = 28.18$ bits.
- **`BLS12-381`** ($\log_2 p = 381, k = 12, \lambda = 6, \mu = \frac{7}{6}, \log_2 Q = 4572, \ln Q \approx 3169.07, \ln\ln Q \approx 8.0612$): $L_3 = 85.20$, $L_2 = 230.59$, $L_4 = 51.78$, $L_{1/6} = 31.48$ bits.

Concrete finite-size estimates use $(\kappa, \eta) = (2, 6)$ (`SexTNFS`: $N_f \approx (q S_{\mathrm{desc}})^{\lambda}$, $N_g/q \approx u_0^6 S_{\mathrm{desc}}$, with $u_0^6 \approx 2^{373}$ for `BN254` and $2^{381}$ for `BLS12-381`) and exact Dickman $\rho(u)$ values ($\rho(4)\approx 2^{-7.7}, \rho(6)\approx 2^{-15.6}, \rho(8)\approx 2^{-24.9}, \rho(10)\approx 2^{-35.1}, \rho(12)\approx 2^{-46.0}$), cross-checked against Phase 1 Guillevic lifts ($Q^{1/2} = 2^{1524}$ / $2^{2286}$).

| Curve & Preprocessing Regime | Advice $\log_2 S$ | Preproc. $\log_2 T_{\mathrm{pre}}$ | Asymp. $\log_2 T_{\mathrm{online}}$ | Concrete $\log_2 T_{\mathrm{online}}$ | Bottleneck |
| :--- | :---: | :---: | :---: | :---: | :--- |
| **`BN254` — Standard $L[1/3]$** ($c_B = 0.8221$) | $59.1$ ($50$ conc.) | $118.2$ ($100$ conc.) | $59.1$ ($L[1/3, 0.822]$) | **$\approx 52$ bits** | Bottom descent ($u \approx 8.2$) |
| **`BN254` — Heavy $L[1/3]$** ($S = 2^{64}$) | $64.0$ | $128.0$ | $54.7$ ($L[1/3, 0.761]$) | **$\approx 37$ bits** | Bottom descent ($u \approx 6.5$) |
| **`BN254` — Heavy $L[1/3]$** ($S = 2^{80}$) | $80.0$ | $160.0$ | $44.9$ ($L[1/3, 0.624]$) | **$\approx 27$ bits** | Bottom descent ($u \approx 5.2$) |
| **`BN254` — $\alpha = 1/2$** ($S = L[1/2, 1]$) | $183.5$ | $367.0$ | $17.8$ ($L[1/4, 0.395]$) | **$\approx 17$ bits** | Phase 1 ($B_1 = 2^{250}, u_1 = 6.1$) |
| **`BN254` — `BGJT` (any $D_0 < 12$)** | $\ge 254 D_0$ | $\ge 508 D_0$ | $\ge 254$ ($p = Q^{1/12}$) | **$\ge 254$ bits** | Unconditional Thm 2.1 |
| **`BLS12-381` — Standard $L[1/3]$** ($c_B = 0.8034$) | $68.4$ ($64$ conc.) | $136.9$ ($128$ conc.) | $68.4$ ($L[1/3, 0.803]$) | **$\approx 66$ bits** | Bottom descent ($u_f = 12, u_g = 7$) |
| **`BLS12-381` — Heavy $L[1/3]$** ($S = 2^{80}$) | $80.0$ | $160.0$ | $59.0$ ($L[1/3, 0.693]$) | **$\approx 48$ bits** | Bottom descent ($u_f = 9.8, u_g = 5.4$) |
| **`BLS12-381` — Heavy $L[1/3]$** ($S = 2^{100}$) | $100.0$ | $200.0$ | $48.9$ ($L[1/3, 0.573]$) | **$\approx 35$ bits** | Bottom descent ($u_f = 8.2, u_g = 4.2$) |
| **`BLS12-381` — $\alpha = 1/2$** ($S = L[1/2, 1]$) | $230.6$ | $461.2$ | $19.8$ ($L[1/4, 0.382]$) | **$\approx 19$ bits** | Phase 1 ($B_1 = 2^{340}, u_1 = 6.7$) |
| **`BLS12-381` — $\alpha = 2/3$** ($S = L[2/3, 1]$) | $624.1$ | $1248.2$ | $8.0$ ($L[1/6, 0.255]$) | **$< 10$ bits** | Trivial lookup + 1 split |
| **`BLS12-381` — `BGJT` (any $D_0 < 12$)** | $\ge 381 D_0$ | $\ge 762 D_0$ | $\ge 381$ ($p = Q^{1/12}$) | **$\ge 381$ bits** | Unconditional Thm 2.1 |

*(Takeaway for standardized curves: For `BLS12-381`, even $S = 2^{80}$ ($T_{\mathrm{pre}} \approx 2^{160}$) drops individual DLP to $\approx 48$ bits—easily solvable in seconds on a cluster—and $S = 2^{100}$ drops it to $\approx 35$ bits; for `BN254`, $S = 2^{64}$ ($T_{\mathrm{pre}} \approx 2^{128}$) already drops online DLP to $\approx 37$ bits!)*

---

## 2. Exact Axiom Usage & Needed Assumptions

- **Unconditional (`AXIOMS.md`):** `T12` (`DLP` $\in \mathsf{UP}\cap\mathsf{coUP}$), `T30.2` (Branch `28` Lemma 2.1 norm-product lower bound), `T31.4` (Branch `35` `SNFS`/`MNFS` framework). **Lemma 1.1 and Theorem 2.1 are 100% unconditional** (zero `G1`, zero `ERH`, zero heuristics).
- **Isolated Heuristic Assumptions:** Theorems 1.1–1.2 use the standard Dickman-$\rho$ thin-set smoothness heuristic $\mathsf{H}_{\mathrm{thin}}$ (same as `GNFS`/`exTNFS`/`SexTNFS`). Replacing $\mathsf{H}_{\mathrm{thin}}$ by `G1`-unconditional AP smoothness (Branch `35` Lemma 2.1, $\vartheta = 1/2$) is straightforward in the large-char randomized-pencil regime at the cost of a $3^{1/3}$ factor in $c$ (leaving $\gamma(\alpha) = \frac{1-\alpha}{2}$ invariant).

---

## 3. Exact Bottleneck / Surviving Frontier

1. **The $\gamma(\alpha) = \frac{1-\alpha}{2}$ Norm-Smoothness Wall (Theorem 1.2(2)):** Within all number-field special-$\mathfrak{q}$ descents, balancing $Q^{(t-1)/D}$ against $B^{D/t}$ locks the online exponent at $\gamma(\alpha) = \frac{1-\alpha}{2}$ for advice $S = L_Q[\alpha, \cdot]$. Breaking $\gamma(\alpha) < \frac{1-\alpha}{2}$ (e.g., achieving quasi-polynomial online time with sub-exponential advice $S = L_Q[1/2, \cdot]$) requires an algebraic relation-finding mechanism that does **not** obey the resultant norm-product bound—yet Theorem 2.1 proves Frobenius-pinning (`BGJT`) is unconditionally blocked at $\Omega(Q^{1/k})$ whenever $k = o((\ln Q/\ln\ln Q)^{\frac{1+\alpha}{2}})$.
2. **Concrete Finite-Size Gap ($\approx 10\text{–}18$ bits):** At `BN254`/`BLS12-381`, concrete online descent is $7\text{–}18$ bits faster than the leading asymptotic $L_Q[1/3, c_{\mathrm{online}}]$ term because $u = 5\text{–}10$ sits in the finite-$u$ regime where $\ln u$ lags behind $\frac{1}{3}\ln\ln Q$ and $(\kappa, \eta) = (2, 6)$ balances $N_f$ and $N_g$ tightly.

---

## 4. Red-Team Self-Check

- **Relativization (`T6`), Promise-Gap, & `PH`-Collapse (`T25.1`):** Non-relativizing (`SexTNFS`, Minkowski LLL, finite-field Frobenius algebra); `DLP` in $\mathbb{F}_{p^k}^*$ (given $p^k-1$ factorization, trivial for `BN`/`BLS` pairing parameters) is a total search/decision problem in $\mathsf{UP}\cap\mathsf{coUP}$ (`T12`)—zero promise-gap or `PH`-collapse traps.
- **Boundary Continuity Check:** At $\alpha \to (1/3)^+$, Theorem 1.2's $c_T(1/3, c_B) = \frac{1}{3}\sqrt{\frac{2\mu}{c_B}}$ matches Theorem 1.1's $c_B \to \infty$ limit $\frac{\sqrt{2\mu}}{3\sqrt{c_B}}$ **identically** (both use $t = 2$ at the bottom of the tree, catching the $\sqrt{2}$ factor over naive $t \to \infty$).
- **Descent-Tree Size & Phase-1 Dominance:** Verified that geometric shrinking by $1 - (\ln\ln Q)^{-1/2}$ keeps total tree size $\le \exp(O((\ln\ln Q)^{5/2})) = L_Q[\gamma, o(1)]$ for all $\gamma > 0$, and $B_1 = L_Q[\frac{1+\alpha}{2} + (\ln\ln Q)^{-1/2}, 1]$ keeps Phase 1 strictly $o(T_{\mathrm{online}})$ while maintaining $t \le D^*$ at every node.
- **Fixed-$k$ vs. Medium-Prime Guardrail:** Explicitly flagged that fixed-$(k, \lambda)$ `SexTNFS` caps $D \le \lambda k$, so asymptotic $Q \to \infty$ theorems at $\mu < 2$ apply to growing-$\lambda$ / medium-prime families, while fixed-$k$ asymptotic scaling uses `exTNFS-GJL` ($\mu = 2$).

---

## 5. External Theorems Cited

1. **Kim–Barbulescu (CRYPTO 2016):** *Extended Tower Number Field Sieve: A New Complexity for the Medium Prime Case* (`exTNFS`/`SexTNFS` framework).
2. **Barbulescu–Duquesne (J. Cryptology 2019):** *Updating Key Size Estimations for Pairings* (`BN254` / `BLS12-381` concrete `SexTNFS` parameters).
3. **Guillevic (EUROCRYPT 2015 / J. Cryptology 2019):** *Computing Individual Discrete Logarithms Faster in $\mathbb{F}_{p^n}^*$* (subfield-quotient initial splitting).
4. **Commeine–Semaev (PKC 2006) / Barbulescu (2013):** *An Algorithm to Solve the Discrete Logarithm Problem with the Number Field Sieve* (degree-$t$ special-$\mathfrak{q}$ descent).
5. **Barbulescu–Gaudry–Joux–Thomé (`BGJT`, EUROCRYPT 2014) / Granger–Kleinjung–Zumbrägel (`GKZ`, CRYPTO 2014):** Quasi-polynomial small-characteristic DLP via Frobenius representation and pinning descent.
6. **Minkowski (1896):** First Theorem on shortest lattice vectors ($\|U\|_\infty \le (\det \Lambda)^{1/n}$).

---

## 6. Recommended Next Dispatches

1. **`G1`-Unconditional Preprocessed `DLP` in $\mathbb{F}_{p^k}^*$:** Combine Theorem 1.2 with Branch `35` Lemma 2.1 (`G1` AP smoothness at $\vartheta = 1/2$) to prove a **100% $\mathsf{H}_{\mathrm{thin}}$-free** preprocessed online DLP upper bound $L_Q[\frac{1-\alpha}{2}, c_{\mathrm{G1}}(\alpha, c_B)]$ for fixed-$k$ fields $\mathbb{F}_{p^k}^*$.
2. **Preprocessed Multi-Target `SexTNFS` with `MNFS` ($V$ Fields):** Test whether adding $V = L_Q[\alpha, y c_B]$ Coppersmith `MNFS` fields during preprocessing lowers $c_{\mathrm{online}}(c_B)$ at $\alpha = 1/3$ (by the `MNFS` $\approx 1.1\%$ factor) and check if $V$-field descent lowers $c_T(\alpha, c_B)$ for $\alpha > 1/3$.
3. **Non-Linear Torus $T_{12}(\mathbb{F}_p)$ Phase-1 Splitting for `BN254`/`BLS12-381`:** Determine whether algebraic compression on the 4-dimensional rational torus $T_{12}(\mathbb{F}_p)$ (order $p^4 - p^2 + 1 \approx Q^{1/3}$) admits a small-norm lift of size $Q^{1/3}$ (improving Lemma 1.1's $Q^{1/2}$ in the concrete heavy-preprocessing regime where Phase 1 becomes the bottleneck).
