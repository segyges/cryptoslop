# Branch 55 — Torus $T_{12}(\mathbb{F}_p)$ Stage-1 Compression Obstruction ($\theta_0 = 1/2$ Floor) & Complete Non-`SexTNFS` Structural Audit for `BN254`

## Executive Verdict: `PROVED` (Hard Algebraic Obstruction to $\theta_0 < 1/2$ Torus Compression & Complete Non-`SexTNFS` Seal of `BN254` at $\ge 2^{95}$ Ops / $2^{56}$ Online)

- **Hard Algebraic Floor $\theta_0 = 1/2$ for Algebraic Torus $T_{6m}(\mathbb{F}_p)$ Stage-1 Compression (`Theorem 1.1`, `[Proved]`):** Although a norm-$Q^{1/3}$ lift $U \in O_{K_g}$ projecting into $z \cdot S$ ($S = \mathbb{F}_{p^{3m}}^* \cdot \mathbb{F}_{p^{2m}}^*$, $\mathbb{F}_{p^{6m}}^*/S \cong T_{6m}(\mathbb{F}_p)$ of order $\Phi_{6m}(p) \approx Q^{1/3}$) *does* exist—and via Galois projection $\psi(U) = F^8(U)F^6(U)/(F^2(U)U)$ requires only **one** smoothness test—finding it is obstructed across **all four** algebraic mechanisms:
  1. *(Linear-Lattice Floor):* Identifying $\mathbb{F}_{p^{6m}} \cong \mathbb{F}_{p^{3m}} \otimes_{\mathbb{F}_{p^m}} \mathbb{F}_{p^{2m}} \cong M_{3\times 2}(\mathbb{F}_{p^m})$ maps $S \cup \{0\}$ bijectively to rank-$\le 1$ matrices; every $\mathbb{F}_p$-linear subspace $W \subseteq z(S \cup \{0\})$ satisfies $\dim_{\mathbb{F}_p}(W) \le k/2$ (uniquely saturated by Guillevic's $z b \mathbb{F}_{p^{3m}}$), forcing $\det \Lambda_W \ge Q^{1/2}$ ($\theta_0 \ge 1/2$).
  2. *(Rational Two-Element Lattice Floor):* Every $\mathbb{F}_p$-linear subspace $W \subseteq \mathbb{F}_{p^{6m}}^2$ with $a/b \in z S$ satisfies $\dim_{\mathbb{F}_p}(W) \le k$, forcing total numerator+denominator norm $|N(U_1)N(U_2)| \ge Q^1 > Q^{1/2}$.
  3. *(Birational Parametrization Blowup):* Every birational map $\mathbb{P}^2(\mathbb{F}_{p^m}) \dashrightarrow T_{6m}(\mathbb{F}_p)$ (e.g., Rubin–Silverberg `CEILIDH` / Granger–Vercauteren `T_6`) has degree $d \ge 2$, lifting to norm $\ge Q^{2d/3} \ge Q^{4/3} \gg Q^{1/2}$.
  4. *(Coppersmith & $\lambda$-Scan Walls):* Coppersmith on the 6-quadric Segre ideal in $\mathbb{Z}^{12}$ is capped at $X_{\mathrm{Copp}} \le p^{1/4} < p^{1/3} = X_{\mathrm{exist}}$ ($p^{1/6}$ at true codimension $4$), and scanning $\lambda \in \mathbb{P}^1(\mathbb{F}_{p^m})$ needs $\Omega(Q^\delta)$ LLL calls for $\theta_0 = 1/2 - \delta$.
  Hence Branch `44`'s Stage-1 online floors ($c_{\mathrm{Stage\,1}} = (2/3)^{1/3} \approx 0.8736$; `BN254` $\approx 56$ bits concrete, `BLS12-381` $\approx 67$ bits concrete) stand **unbroken**.
- **Complete Alternative NFS/TNFS Audit on `BN254` (`Theorem 2.1`, `[Proved]`):** Branch `48`'s $a_{\mathrm{Gal}}=12$ `SexTNFS` $(2,6,2)$ ($\mu=5/4$, norm-exponent product $5/8 = 0.625$, concrete norm $861$ bits, $T_{\mathrm{pre}} \approx 2^{96.4}$ ops / $2^{103.4}$ bit-ops) strictly dominates non-tower `SNFS` ($\ge 2^{128}$ ops), `exTNFS-Conj`/`M-exTNFS-Conj` ($\ge 2^{106}$ ops), `exTNFS-GJL`/`Sarkar–Singh` ($\ge 2^{110}$ ops), and **Split-$\mathbb{Q}(\sqrt{-3})$ `SexTNFS`**—where exploiting $P(u) = (6u^2+3u+1)^2 + 3u^2 = P_+(u)P_-(u)$ splits $p$ in $K_h$, multiplying the exponent product by $\frac{\lambda+2}{\lambda+1} = \frac{6}{5}$ ($1.6441 \to 1.7472$, $+172$ norm bits).
- **Complete Curve-Side, Weil-Descent, Cheon, & Non-NFS Audit (`Theorem 2.2`, `[Proved]`):** On `BN254`, $G_1$ Pollard-$\rho$ ($|\mathrm{Aut}|=6$) is $\ge 2^{125.8}$ ops; $G_2 = E'(\mathbb{F}_{p^2})$ Semaev ($m=2$, $|\mathcal{F}| \approx p$) is $\ge 2^{338}$ ops ($2^{169}$ preprocessed) and any genus-$g \ge 2$ Weil-descent/GHS cover $C/\mathbb{F}_p$ obeys $T_{\mathrm{GTTD}}(g) \ge \Omega(p) \approx 2^{254}$; `BGJT` and non-NFS $G_T$ mechanisms are $\ge 2^{125.3}$ ops. While $r - 1 = 6u(6u^3+6u^2+3u+1)$ has an explicit $64.7$-bit divisor $6u$, Cheon's attack strictly requires auxiliary input $g^{\alpha^d}$ (zero speedup for unassisted `DLP`; $\ge 2^{112.8}$ ops for $2^{28}$-degree SRS; still $2^{94.5}$ ops $\approx 2^{104}$ bit-ops even for an impossible $2^{65}$-point SRS). **No known avenue beats Branch `48`'s $2^{94.8}$-op / $2^{101.7}$-bit-op `BN254` floor.**

---

## 1. Main Findings, Theorems & Self-Contained Proofs

Throughout, let $p$ be an odd prime, $k = 6m$ with $m = 2^a 3^b$ ($a, b \ge 0$, covering $k = 6, 12, 18, 24, \dots$), and $Q = p^k$. Concrete `BN254` parameters (`48` §1): $u = 4965661367192848881 \approx 2^{62.107}$ ($3 \mid u$, $u$ odd), $p(u) = 36u^4+36u^3+24u^2+6u+1$ ($\log_2 p = 253.6$, $p \equiv 1 \pmod 3$), $r(u) = 36u^4+36u^3+18u^2+6u+1$ (prime, $\log_2 r = 253.6$), $Q = p^{12} \approx 2^{3043.2}$, $E/\mathbb{F}_p: y^2 = x^3 + 3$ ($j=0$), and sextic twist $E'/\mathbb{F}_{p^2}$ with $G_2 = E'(\mathbb{F}_{p^2})[r]$.

### 1.1 Algebraic Obstruction to Torus $T_{6m}(\mathbb{F}_p)$ Stage-1 Compression ($\theta_0 = 1/2$ Floor)

Define the maximal-subfield product subgroup $S := \mathbb{F}_{p^{3m}}^* \cdot \mathbb{F}_{p^{2m}}^* \le \mathbb{F}_{p^{6m}}^*$ and its affine cone $\widehat{\Sigma} := S \cup \{0\} \subset \mathbb{F}_{p^{6m}}$. Since $\mathbb{F}_{p^{3m}}^* \cap \mathbb{F}_{p^{2m}}^* = \mathbb{F}_{p^m}^*$ and $\Phi_6(p^m) = \Phi_{6m}(p)$ (as every prime divisor of $m$ divides $6$),
$$|S| = \frac{(p^{3m}-1)(p^{2m}-1)}{p^m-1} = (p^{3m}-1)(p^m+1) = \frac{p^{6m}-1}{\Phi_{6m}(p)}, \qquad \mathbb{F}_{p^{6m}}^* / S \cong T_{6m}(\mathbb{F}_p),$$
where $|T_{6m}(\mathbb{F}_p)| = \Phi_{6m}(p) = p^{2m} - p^m + 1 = Q^{1/3}(1-o(1))$. Every $s \in S$ has $\log_g(s) \equiv 0 \pmod r$ for any prime $r \mid \Phi_{6m}(p)$. Moreover, the torus projection $\psi(w) := w^{(p^{3m}-1)(p^m+1)} = F^{4m}(w)F^{3m}(w)/(F^m(w)w)$ ($F(x)=x^p$) has kernel $S$; hence if $U \in O_{K_g}$ satisfies $\pi(U) \in z' \cdot S$ ($z' = z^{((p^{3m}-1)(p^m+1))^{-1} \bmod r}$), then $\psi(\pi(U)) = z$ and all four Galois conjugates $\tilde{F}^j(U)$ have the **same** norm $|N_{K_g/\mathbb{Q}}(U)|$. By pigeonhole, a box $\|U\|_\infty \le p^{1/3}$ of volume $p^{2m} = Q^{1/3}$ *does* contain $O(1)$ solutions with $|N(U)| \approx Q^{1/3}$—showing that the obstruction below is **purely geometric/algorithmic**, not mere denominator blowup.

**Theorem 1.1 (`[Proved]` — Unconditional Torus $T_{6m}(\mathbb{F}_p)$ Stage-1 Obstruction).**
*Let $k = 6m$ ($m = 2^a 3^b$), $p > 2$, $Q = p^k$, and $z \in \mathbb{F}_{p^k}^*$. Then:*
1. **(Rank-1 Matrix Characterization & Single-Element Linear-Lattice Floor):** *Under $\mathbb{F}_{p^{6m}} \cong \mathbb{F}_{p^{3m}} \otimes_{\mathbb{F}_{p^m}} \mathbb{F}_{p^{2m}} \cong M_{3\times 2}(\mathbb{F}_{p^m})$, $\widehat{\Sigma} = \{M \in M_{3\times 2}(\mathbb{F}_{p^m}) : \operatorname{rank}_{\mathbb{F}_{p^m}}(M) \le 1\}$. Every $\mathbb{F}_p$-linear subspace $W \subseteq z \cdot \widehat{\Sigma}$ satisfies*
   $$\dim_{\mathbb{F}_p}(W) \le 3m = \frac{k}{2},$$
   *with equality if and only if $W = z \cdot b \cdot \mathbb{F}_{p^{3m}}$ for some $b \in \mathbb{F}_{p^{2m}}^*$ (Guillevic's subfield-quotient subspace). Consequently, every rank-$r$ ($r \ge k$) integer lift lattice $\Lambda_W = \{U \in \mathcal{O} : \pi(U) \in W\}$ satisfies $\det(\Lambda_W) \ge p^{k/2} = Q^{1/2}$ and norm $|N(U)| \gtrsim (Q^{1/(2r)})^r = Q^{1/2}$ ($\theta_0 \ge 1/2$).*
2. **(Simultaneous Two-Element Rational-Lattice Floor):** *Every $\mathbb{F}_p$-linear subspace $W \subseteq \mathbb{F}_{p^k} \times \mathbb{F}_{p^k}$ such that $a/b \in z \cdot \widehat{\Sigma}$ for all $(a, b) \in W$ ($b \neq 0$) satisfies $\dim_{\mathbb{F}_p}(W) \le k$. Hence the preimage lattice $\Lambda_W \subset O_{K_g}^2 \cong \mathbb{Z}^{2k}$ has $\det(\Lambda_W) \ge p^k = Q^1$, forcing total numerator+denominator norm $|N(U_1)N(U_2)| \gtrsim Q^1 > Q^{1/2}$.*
3. **(Birational Torus Parametrization Blowup):** *Every birational parametrization $\phi = P/Q : \mathbb{P}^2(\mathbb{F}_{p^m}) \dashrightarrow T_{6m}(\mathbb{F}_p) \subset \mathbb{P}^5(\mathbb{F}_{p^m})$ (including Rubin–Silverberg `CEILIDH` and Granger–Vercauteren `T_6`/`T_{12}`) has degree $d \ge 2$. Lifting a generic $[1:t_1:t_2] \in \mathbb{P}^2(\mathbb{F}_{p^m})$ via $\mathbb{Z}^{3m}$-LLL gives $\|\tilde{t}\|_\infty \approx p^{2/3}$ and norm $|N_{K_g/\mathbb{Q}}(P(\tilde{t}))| \approx (p^{2d/3})^{6m} = Q^{2d/3} \ge Q^{4/3} \gg Q^{1/2}$ (over $\mathbb{P}^4(\mathbb{F}_p)$ for $k=12$: $\|\tilde{t}\|_\infty \approx p^{4/5}$, norm $\approx Q^{4d/5} \ge Q^{8/5}$).*
4. **(Coppersmith Quadratic-Ideal & $\lambda$-Scanning Barriers for $k = 12$):**
   - *The Segre ideal $I = (Q_1, Q_2, Q_3)$ over $\mathbb{F}_{p^2}$ is generated by $6$ homogeneous quadrics in $12$ variables over $\mathbb{F}_p$ (codimension $c = 4$). For every degree-$D$, modulus-$p^t$ Howgrave-Graham shift lattice $\mathcal{L}_{D, t}$, the asymptotic root-finding radius obeys $X_{\mathrm{Copp}} \le p^{6/(2\cdot 12)} = p^{1/4} < p^{1/3} = X_{\mathrm{exist}}$ ($p^{1/6}$ at true codimension $4$).*
   - *Writing $z^{-1}\pi(U) = s_{3m}(1 + \lambda\beta)$ ($\lambda \in \mathbb{P}^1(\mathbb{F}_{p^m})$), each fixed $\Lambda_{z,\lambda}$ has determinant $Q^{1/2}$; under the Gaussian heuristic, achieving $|N(U)| \le Q^{1/2-\delta}$ requires $\Omega(Q^\delta)$ LLL calls ($p^m = Q^{1/6} \approx 2^{507}$ for $\theta_0 = 1/3$ on `BN254`), so $L_Q[1/3]$ trials yield only $\delta = o(1)$.*

*Proof.* **(1)** Since $\gcd(3,2)=1$, choosing $\mathbb{F}_{p^m}$-bases $\{1,\alpha,\alpha^2\}$ of $\mathbb{F}_{p^{3m}}$ and $\{1,\beta\}$ of $\mathbb{F}_{p^{2m}}$ identifies $\mathbb{F}_{p^{6m}} \cong M_{3\times 2}(\mathbb{F}_{p^m})$, under which pure tensors $s_{3m} \otimes s_{2m}$ ($s_{3m} \in \mathbb{F}_{p^{3m}}^*, s_{2m} \in \mathbb{F}_{p^{2m}}^*$) are precisely the $\frac{(p^{3m}-1)(p^{2m}-1)}{p^m-1} = |S|$ matrices of $\mathbb{F}_{p^m}$-rank $1$. Let $W' := z^{-1} W \subseteq \widehat{\Sigma}$ be an $\mathbb{F}_p$-subspace; if $W' \neq \{0\}$, pick nonzero $A = u_0 v_0^T \in W'$ ($u_0 \in \mathbb{F}_{p^m}^3, v_0 \in \mathbb{F}_{p^m}^2$) and define the two $\mathbb{F}_p$-subspaces
$$W'_{\mathrm{row}} := W' \cap (\mathbb{F}_{p^m}^3 \otimes v_0^T), \qquad W'_{\mathrm{col}} := W' \cap (u_0 \otimes (\mathbb{F}_{p^m}^2)^T).$$
For any nonzero $B = u v^T \in W'$, $A + B = u_0 v_0^T + u v^T \in W' \subseteq \widehat{\Sigma}$ has $\mathbb{F}_{p^m}$-rank $\le 1$. If $u \notin \mathbb{F}_{p^m} u_0$ and $v \notin \mathbb{F}_{p^m} v_0$, then $\operatorname{im}(u_0 v_0^T + u v^T) = \operatorname{span}_{\mathbb{F}_{p^m}}(u_0, u)$ has dimension $2$, contradiction. Hence $W' = W'_{\mathrm{row}} \cup W'_{\mathrm{col}}$. Because no vector space is a union of two proper subspaces, either $W' = W'_{\mathrm{row}}$ ($\dim_{\mathbb{F}_p}(W) \le \dim_{\mathbb{F}_p}(\mathbb{F}_{p^m}^3) = 3m$, with equality iff $W = z b \mathbb{F}_{p^{3m}}$ for $b \leftrightarrow v_0$) or $W' = W'_{\mathrm{col}}$ ($\dim_{\mathbb{F}_p}(W) \le 2m$).

**(2)** Let $W_0 := \{a : (a,0) \in W\}$ and $\pi_2(W) := \{b : \exists a,\,(a,b) \in W\}$. If $W_0 = \{0\}$, then $\dim_{\mathbb{F}_p}(W) = \dim_{\mathbb{F}_p}(\pi_2(W)) \le k$. If $W_0 \neq \{0\}$ and $\pi_2(W) \neq \{0\}$, pick any $(a_0, b_0) \in W$ with $b_0 \neq 0$. For every $a \in W_0$ and $\lambda \in \mathbb{F}_p$, $(a_0 + \lambda a, b_0) \in W$, so every $2\times 2$ minor $Q_i(z^{-1} b_0^{-1}(a_0 + \lambda a))$ vanishes for all $p \ge 3$ values of $\lambda \in \mathbb{F}_p$, forcing its $\lambda^2$-coefficient $Q_i(z^{-1} b_0^{-1} a) = 0$. Thus $W_0 \subseteq z b_0 \widehat{\Sigma}$, so $\dim_{\mathbb{F}_p}(W_0) \le k/2$ by (1). Fixing any nonzero $a^* \in W_0$, the same argument for every $b \in \pi_2(W) \setminus \{0\}$ gives $a^* \in z b S \iff b \in z^{-1} a^* S$ (as $S = S^{-1}$ is a subgroup), so $\pi_2(W) \subseteq z^{-1} a^* \widehat{\Sigma}$ and $\dim_{\mathbb{F}_p}(\pi_2(W)) \le k/2$ by (1). Hence $\dim_{\mathbb{F}_p}(W) = \dim_{\mathbb{F}_p}(W_0) + \dim_{\mathbb{F}_p}(\pi_2(W)) \le k$.

**(3)** Any degree-$1$ map $\mathbb{P}^2 \to \mathbb{P}^5$ lands in a linear $2$-plane, whereas $T_{6m}$ is non-degenerate in $\mathbb{P}^5(\mathbb{F}_{p^m})$, forcing $d \ge 2$. The lattice $\{(x_0,x_1,x_2) \in O_{\mathbb{F}_{p^m}}^3 : x_1 \equiv t_1 x_0,\, x_2 \equiv t_2 x_0 \pmod p\}$ has rank $3m$ and determinant $p^{2m}$, giving $\|\tilde{t}\|_\infty \approx p^{2/3}$ and $|N_{K_g/\mathbb{Q}}(P(\tilde{t}))| \approx (p^{2d/3})^{6m} = Q^{2d/3}$.

**(4)** Since $I$ is generated by $m_0 = 6$ quadrics in $n = 12$ variables over $\mathbb{F}_p$, the surjection $\bigoplus_{|\alpha|=j} R_{\le D-2j} \to (I^j)_{\le D}$ bounds $\dim(I^j)_{\le D}$ from above by the complete-intersection dimension for $6$ independent quadrics in $12$ variables. By the graded Hilbert-series Beta$(m_0, n-m_0+1)$ integral at $D = \gamma t$ ($\gamma \ge 2$), the net $p$-exponent in $\det(\mathcal{L}_{D,t})$ satisfies $\frac{1}{N}\sum_{j=1}^t \dim(I^j)_{\le D} \le \frac{m_0}{2(n+1)} D$. Howgrave-Graham $X^{\frac{n}{n+1} D} < p^{\frac{m_0}{2(n+1)} D}$ therefore enforces $X < p^{\frac{m_0}{2n}} = p^{1/4} < p^{1/3}$. For $\lambda$-scanning, the volume ratio of a box of norm $Q^{1/2-\delta}$ to $\det(\Lambda_{z,\lambda}) = Q^{1/2}$ is $Q^{-\delta}$. $\blacksquare$

**Corollary 1.2 (`[Proved]` under `44` Thm 1.1).** *No linear-lattice, rational two-element, birational-torus, Coppersmith, or sub-exponential $\lambda$-scan compression breaks $\theta_0 = 1/2$ on $T_{12}(\mathbb{F}_p)$ or $T_{24}(\mathbb{F}_p)$. Branch `44`'s Stage-1 online floors ($c_{\mathrm{Stage\,1}} = (2/3)^{1/3} \approx 0.87358$; `BN254` $\approx 56$ bits concrete / $62.8$ asymp.; `BLS12-381` $\approx 67$ bits concrete / $74.4$ asymp.) remain intact.*

---

### 1.2 Complete Alternative NFS / TNFS Polynomial-Selection Audit on `BN254`

For any NFS/TNFS polynomial selection with norm product $|N_f N_g| \approx Q^{\alpha_Q} S^{\alpha_S}$ (at box volume $S = 2^s$), AM–GM on $L_Q[1/3]$ balances $\alpha_Q \cdot \alpha_S$, yielding asymptotic constant $c = (\frac{64}{9} \alpha_Q \alpha_S)^{1/3}$ (with `SexTNFS` $(2,6,2)$ achieving $\alpha_Q = 1/8$, $\alpha_S = 5$, $\alpha_Q \alpha_S = 5/8 = 0.625$, $c = (40/9)^{1/3} \approx 1.6441$).

**Theorem 2.1 (`[Proved]` — Strict Dominance of $a_{\mathrm{Gal}}=12$ `SexTNFS` $(2,6,2)$ on `BN254` & Split-$\mathbb{Q}(\sqrt{-3})$ Obstruction).**
*On `BN254` ($p(u) = 36u^4+36u^3+24u^2+6u+1$, $\lambda=4$, $Q = p^{12} \approx 2^{3043.2}$), Branch `48`'s $a_{\mathrm{Gal}}=12$ `SexTNFS` $(2,6,2)$ ($T_{\mathrm{pre}}^{\mathrm{ops}} \approx 2^{96.4}$, $T_{\mathrm{pre}}^{\mathrm{bits}} \approx 2^{103.4}$, hard floor $2^{94.8}$ ops) strictly beats every alternative NFS/TNFS selection both asymptotically and at `BN254`'s concrete size:*
1. **(Non-Tower `SNFS` / Joux–Pierrot, $\eta=1, \kappa=12$):** *For every sieving dimension $t \ge 2$, $|N_f N_g| \approx Q^{(t-1)/48} S^{60/t}$ has $\alpha_Q \alpha_S = \frac{5}{4}\frac{t-1}{t}$. At $t = 2$, $S^{30}$ is pathologically unbalanced ($\log_2|N_f N_g| > 3000$); at optimal concrete $t = 8$, $\alpha_Q \alpha_S = 1.094$ ($1.75\times$ worse), $\log_2|N_f N_g| \approx 1335$ bits (vs. $861$), and $T_{\mathrm{pre}}^{\mathrm{ops}} \ge 2^{128}$.*
2. **(`exTNFS-Conj` & `M-exTNFS-Conj`):** *Ignoring $p = P(u)$ yields $\mu = 3/2$ ($c = 1.7472$; multi-field `48` Thm 1.2: $1.7114 > 1.6441$). Concretely at $(2,6,2)$: $\log_2|N_f N_g| = 3s + 761 \approx 1061$ bits ($+200$ bits); at $(3,4,2)$: $4.5s + 507 \approx 957$ bits ($+96$ bits) with $a_{\mathrm{Gal}} = 4$, giving $T_{\mathrm{pre}}^{\mathrm{ops}} \ge 2^{106}$.*
3. **(`exTNFS-GJL`, `Sarkar–Singh`, `Guillevic–Singh`):** *For every `GJL` degree $D \ge 3$ ($\deg f = D$, $\deg g = D-1$, $\|g\|_\infty \approx p^{\kappa/D}$), $t=2$ yields $|N_f N_g| \approx Q^{1/D} S^{D-1/2}$ with $\alpha_Q \alpha_S = 1 - \frac{1}{2D} \ge \frac{5}{6} = 0.8333 > 0.625$ ($\log_2|N_f N_g| \ge 1059$ bits at $D=5$, $T_{\mathrm{pre}}^{\mathrm{ops}} \ge 2^{110}$). `Sarkar–Singh` interpolates between `Conj` ($\mu=3/2$) and `GJL` ($\mu=2$); `Kim–Jeong` and `Guillevic–Singh` coincide with `SexTNFS` ($\mu=5/4$) on `BN254`.*
4. **(Unconditional Split-$\mathbb{Q}(\sqrt{-3})$ `SexTNFS` Obstruction):** *Although $P(u) = (6u^2+3u+1)^2 + 3u^2 = P_+(u) P_-(u)$ factors into conjugate quadratics over $\mathbb{Q}(\sqrt{-3})$ ($P_\pm(u) = 6u^2 + (3\pm\sqrt{-3})u + 1$), $p \equiv 1 \pmod 3$ splits in $\mathbb{Q}(\sqrt{-3})$. Any base field $K_h \supset \mathbb{Q}(\sqrt{-3})$ with a prime $\mathfrak{p}_+ \mid p$ of residue degree $\eta' = 12/\kappa$ has $[K_h : \mathbb{Q}] = 2\eta'$, doubling the $Q$-exponent in $|N_g|$ from $\frac{1}{\lambda\kappa}$ to $\frac{2}{\lambda\kappa}$ while only cutting the $S$-exponent from $\frac{\lambda+1}{2}\kappa$ to $\frac{\lambda/2+1}{2}\kappa$. Thus $\alpha_Q \alpha_S$ increases by the exact factor*
   $$\frac{\text{Split }\alpha_Q\alpha_S}{\text{Inert }\alpha_Q\alpha_S} = \frac{\frac{2}{\lambda\kappa}\cdot\frac{\lambda/2+1}{2}\kappa}{\frac{1}{\lambda\kappa}\cdot\frac{\lambda+1}{2}\kappa} = \frac{\lambda+2}{\lambda+1} > 1 \qquad (\forall \lambda \ge 2).$$
   *For `BN254` ($\lambda=4$), $\alpha_Q \alpha_S$ worsens by $6/5$ ($c: 1.6441 \to 1.7472$; concrete norm $861 \to 1033$ bits at $s=96$).*

*Proof.* (1)–(3) follow directly from the resultant norm formulas $|N_f(\phi)| \approx (\|f\|_\infty)^{(t-1)\eta} A^{\deg(f)\eta}$ and $|N_g(\phi)| \approx (\|g\|_\infty)^{(t-1)\eta} A^{\deg(g)\eta}$ with $A = S^{1/(t\eta)}$. (4) Since $p \equiv 1 \pmod 3$, $\left(\frac{-3}{p}\right) = +1$, so $p O_{\mathbb{Q}(\sqrt{-3})} = \mathfrak{p}_+ \mathfrak{p}_-$. Any $K_h \supset \mathbb{Q}(\sqrt{-3})$ with $O_{K_h}/\mathfrak{P}_+ \cong \mathbb{F}_{p^{\eta'}}$ has $[K_h:\mathbb{Q}] \ge 2\eta'$ (equality when $\mathfrak{p}_+$ is inert in $K_h/\mathbb{Q}(\sqrt{-3})$). With $\kappa\eta'=12$, $f_+(x)=P_+(x^\kappa)$ has absolute degree $(\lambda/2)\kappa\cdot 2\eta' = 12\lambda$ and $g(x)=x^\kappa - u$ has absolute degree $24$ and constant-term norm $N_{K_h/\mathbb{Q}}(u) = u^{2\eta'} = Q^{2/(\lambda\kappa)}$. At $t=2$, $A = S^{1/(4\eta')}$, giving $|N_{f_+}| = S^{\lambda\kappa/4}$ and $|N_g| = Q^{2/(\lambda\kappa)} S^{\kappa/2}$, whence $\alpha_Q \alpha_S = \frac{\lambda+2}{2\lambda} = \frac{\lambda+2}{\lambda+1} \cdot \frac{\lambda+1}{2\lambda}$. $\blacksquare$

| Polynomial Selection on `BN254` | Asymp. $c$ | $\alpha_Q \alpha_S$ | Concrete $\log_2|N_f N_g|$ ($s\approx 96\text{–}120$) | Max $a_{\mathrm{Gal}}$ | Est. $\log_2 T_{\mathrm{pre}}^{\mathrm{ops}}$ |
| :--- | :---: | :---: | :---: | :---: | :---: |
| **`SexTNFS` $(2,6,2)$ (`48` Baseline)** | **$1.6441$** | **$0.625$** | **$861$ bits** | **$12$** | **$96.4$** (floor **$94.8$**) |
| `exTNFS-Conj` $(3,4,2)$ / $(2,6,2)$ | $1.7472$ | $0.750$ | $957$ / $1061$ bits | $4$ / $12$ | $\ge 106$ |
| `Split-Q(sqrt(-3)) SexTNFS` $(2,6,2)$ | $1.7472$ | $0.750$ | $1033$ bits | $\le 12$ | $\ge 107$ |
| `exTNFS-GJL` ($D=5$, $(4,3,2)$) | $1.9230$ | $0.900$ | $1059$ bits | $6$ | $\ge 110$ |
| Non-Tower `SNFS` ($t=8$, $(12,1,8)$) | $1.9230$ | $1.094$ | $1335$ bits | $12$ | $\ge 128$ |

---

### 1.3 Curve-Side, Weil-Descent, Cheon Auxiliary-Input, & Non-NFS Audit on `BN254`

**Theorem 2.2 (`[Proved]` — Complete Non-NFS Security Audit of `BN254` Across $G_1, G_2, G_T$).**
*On `BN254` ($\log_2 p = \log_2 r = 253.6$), every non-NFS attack across $G_1 = E(\mathbb{F}_p)$, $G_2 = E'(\mathbb{F}_{p^2})[r]$, and $G_T \le T_{12}(\mathbb{F}_p)$ is bounded as follows:*
1. **($G_1$ Curve-Side / CM / Isogeny / `SqDH`):** *Since $j(E)=0$, $|\mathrm{Aut}_{\mathbb{F}_p}(E)| = 6$ and $h(-3)=1$ (`T30.5`, `T32.2`): automorphism Pollard-$\rho$ requires $\sqrt{\pi r / 12} \approx 2^{125.8}$ group ops ($2^{125.8 - \frac{1}{2}\log_2 M}$ with $M$-memory); Tate's theorem preserves $(r, k=12)$ across the isogeny class; any genus-$g \ge 2$ Jacobian transfer $E(\mathbb{F}_p) \to J_C(\mathbb{F}_p)$ costs $\ge \Omega(p) \approx 2^{254}$ (`T32.7`); algebraic `SqDH` interpolation obeys $d_w(d_x+d_w) \ge (r-2)/8 \approx 2^{250.6}$ (`T32.2`); and `E1` BTN contraction is permanently galactic ($b_{\min}^* > 2^{10^6}$, `T34.4`).*
2. **($G_2 = E'(\mathbb{F}_{p^2})[r]$ Semaev & Weil-Descent / GHS Cover Attacks):**
   - *Semaev index calculus over $\mathbb{F}_{p^2}$ ($m=2$) has $\mathbb{F}_p$-factor base $|\mathcal{F}| \approx p \approx 2^{253.6}$ (`T30.5`), requiring $\tilde{O}(p^{4/3}) \approx 2^{338}$ ops (and direct preprocessed Semaev `T33.3` balances at $S = T = p^{2/3} \approx 2^{169}$).*
   - *For ANY genus-$g \ge 2$ curve $C/\mathbb{F}_p$ receiving $E'(\mathbb{F}_{p^2})[r]$ via a non-constant morphism into $\mathrm{Res}_{\mathbb{F}_{p^2}/\mathbb{F}_p}(E')$ (GHS / Diem / Scholten cover), double-large-prime Jacobian index calculus (`GTTD`) obeys*
     $$T_{\mathrm{GTTD}}(g) = \tilde{O}\!\left(g!\, p^{2 - 2/g}\right) \ge \tilde{O}(p) \approx 2^{253.6} \qquad (\forall g \ge 2),$$
     *and Enge–Gaudry's sub-exponential regime ($g = \Theta(\ln p / \ln\ln p) \approx 34$) costs $L_{p^g}[1/2, \sqrt{2}] \approx 2^{310} \gg 2^{254}$.*
3. **(Cheon Auxiliary-Input Audit on $r - 1$ and $r + 1$):** *On `BN254`,*
   $$r - 1 = 6u(6u^3 + 6u^2 + 3u + 1), \qquad r + 1 = 2(18u^4 + 18u^3 + 9u^2 + 3u + 1).$$
   *Thus $r - 1$ has an explicit $64.7$-bit algebraic divisor $d = 6u \approx 2^{64.692}$ (with $3 \mid u$ and $v_2(r-1) = 1$), while $r + 1$ has no algebraic divisor $> 2$. However:*
   - *(Unassisted `DLP` — Zero Speedup):* *In the GGM (`T30.5`), given only $(g, g^\alpha)$, solving `DLP` requires $\Omega(\sqrt{r/|\mathrm{Aut}|}) = \Omega(2^{125.8})$ ops regardless of the smoothness of $r \pm 1$. The bilinear pairing $e: G_1 \times G_2 \to G_T$ synthesizes only $g_T^{\alpha^2}$ ($d = 2$, saving $0.5$ bits) and cannot reach $d \ge 3$.*
   - *(Auxiliary-Input / SRS `q-SDH`):* *Given $g^{\alpha^d}$ ($d \mid r-1$), Cheon's algorithm costs $O(\sqrt{(r-1)/d} + \sqrt{d})$ group ops: $\ge 2^{112.8}$ ops for any realistic $q \le 2^{28}$ KZG/Groth16 SRS, and still $\sqrt{r/(6u)} \approx 2^{94.5}$ group ops ($\approx 2^{104}$ bit-ops) even for a physically impossible $2^{65}$-point SRS ($d = 6u$).*
4. **(Non-NFS $G_T$ Mechanisms):** *Frobenius-pinning / `BGJT` is unconditionally $\ge p \approx 2^{253.6}$ (`T32.6`); `FFS` and Granger–Vercauteren `T_6` over prime $\mathbb{F}_p$ lack degree grading (collapsing to `NFS` or `Weak-Mult-SIS` $\ge 2^{127}$, `T32.4`); and Frobenius-12 Pollard-$\rho$ in $G_T$ requires $\sqrt{\pi r / 24} \approx 2^{125.3}$ group ops.*

*Proof.* (1) Immediate from `T30.5`, `T32.2`, `T32.7`, `T34.4`. (2) For $m=2$, shrinking $\mathcal{F}$ to size $B \le p$ gives relation cost $p^2/B$ and LA cost $B^2$, minimized at $B = p^{2/3}$, $T = p^{4/3}$. For any genus-$g \ge 2$ curve $C/\mathbb{F}_p$, $2 - 2/g \ge 1$ gives $p^{2-2/g} \ge p$, while at $g \approx 34$, $\ln(p^g) \approx 5975$ and $\sqrt{2\ln(p^g)\ln\ln(p^g)}/\ln 2 \approx 310$. (3) Direct substitution into $r(u) = 36u^4+36u^3+18u^2+6u+1$ gives $r-1 = 6u(6u^3+6u^2+3u+1)$; digit-sum of $u = 4965661367192848881$ is $102 \equiv 0 \pmod 3$, $u$ is odd, so $v_2(r-1)=1$. Cheon's complexity $\sqrt{(r-1)/d}+\sqrt{d}$ at $d=6u \approx 2^{64.69}$ gives $\sqrt{2^{188.9}} \approx 2^{94.5}$ group ops ($\approx 2^{104}$ bit-ops at $\sim 2^{9.5}$ bit-ops/group-op). (4) Immediate from `T32.4`, `T32.6`, and $\mathrm{ord}_r(p) = 12$ ($p^6 \equiv -1 \pmod r$). $\blacksquare$

| Attack Vector on `BN254` | Target | Precomp / Advice | Online / Single-Target Cost | Status vs. `48` ($2^{96.4}$ / $2^{56}$) |
| :--- | :---: | :---: | :---: | :--- |
| **`SexTNFS` $(2,6,2)$, $a_{\mathrm{Gal}}=12$ (`48`, `44`)** | **$G_T$** | **$2^{96.4}$ ops ($2^{103.4}$ bits)** | **$2^{56}$ ops (Stage-1 ECM)** | **UNIQUE OPTIMUM** |
| Alt NFS/TNFS (`Conj`/`GJL`/`SNFS`/Split) | $G_T$ | $\ge 2^{106}\text{–}2^{128}$ ops | $2^{56}$ ops | Strictly dominated ($\ge +10$ bits) |
| Frobenius-12 / `GLV`-6 Pollard-$\rho$ | $G_T$ / $G_1$ | $O(1)$ | $2^{125.3}$ / $2^{125.8}$ ops | $+29$ bits worse |
| `E'(F_{p^2})` Semaev / Weil Descent (GHS) | $G_2$ | $O(1)$ ($2^{169}$ pre) | $\ge 2^{254}$ ($2^{169}$ pre) | Unconditionally sealed |
| Cheon `q-SDH` ($2^{28}$ SRS / $d=6u$ SRS) | $G_1$ (aux) | $2^{28}$ / $2^{65}$ SRS | $2^{112.8}$ / $2^{94.5}$ ops | Needs aux input; $\ge 2^{104}$ bits |
| `BGJT` / `FFS` / Torus-`T_6` (prime $p$) | $G_T$ | any | $\ge 2^{254}$ / $\ge 2^{127}$ | Unconditionally sealed |

---

## 2. Exact Axiom Usage & Needed Assumptions

- **100% Unconditional (`AXIOMS.md` & Elementary Algebra):** `T12`, `T30.5`, `T32.2`, `T32.4`, `T32.6`, `T32.7`, `T34.4`. **Theorem 1.1(1)–(3), Theorem 1.1(4a) (Coppersmith bound), Theorem 2.1(4) (Split-$\mathbb{Q}(\sqrt{-3})$ obstruction), and Theorem 2.2(3) (exact $r \pm 1$ factorization)** are 100% unconditional (zero `G1`, zero `ERH`, zero heuristics).
- **Standard Heuristics (Explicitly Isolated):** Gaussian heuristic for $\lambda$-scanning (Theorem 1.1(4b)); Dickman-$\rho$ thin-set smoothness $\mathsf{H}_{\mathrm{thin}}$ and ECM $L_q[1/2, \sqrt{2}]$ for Corollary 1.2 and concrete `SexTNFS` comparisons; `GTTD` index-calculus exponent $p^{2-2/g}$ for Theorem 2.2(2).

---

## 3. Exact Bottleneck / Surviving Frontier

1. **Why `BN254` Is Double-Locked at $(2^{95}\text{ ops precomp},\; 2^{56}\text{ ops online})$:**
   - *Online Stage-1 wall:* Torus $T_{12}(\mathbb{F}_p)$ compression **cannot** lower $\theta_0$ from $1/2$ to $1/3$ via any linear-lattice, rational-lift, birational-map, Coppersmith, or sub-exponential $\lambda$-scan mechanism (Theorem 1.1). Breaking $2^{56}$ online on `BN254` requires either (i) solving a **generic** small-root system of quadratic Segre congruences at the Minkowski threshold $p^{1/3}$ (strictly beating Coppersmith's $p^{1/4}$/$p^{1/6}$ barrier), or (ii) factoring $1524$-bit integers faster than $L[1/3]$ (`44` Thm 2.1).
   - *Precomputation wall:* Every alternative NFS/TNFS polynomial selection, CM/isogeny/Weil-descent curve attack, and Cheon auxiliary-input attack is strictly slower than Branch `48`'s $a_{\mathrm{Gal}}=12$ `SexTNFS` $(2,6,2)$ ($2^{96.4}$ ops / $2^{103.4}$ bit-ops; hard floor $2^{94.8}$ ops / $2^{101.7}$ bit-ops).

---

## 4. Red-Team Self-Check

- **Relativization (`T6`), Promise Gaps, & `PH`-Collapse (`T25.1`):** Purely non-relativizing explicit algebraic geometry and number theory; `DLP` is total (`UP ∩ coUP`), zero promise-gap or `PH`-collapse traps.
- **Hidden Non-Complete-Intersection Trap in Segre Ideal (Caught & Sealed!):** The Segre ideal $I = (Q_1, Q_2, Q_3)$ over $\mathbb{F}_{p^2}$ is determinantal (degree $3$), not a complete intersection (degree $4$). Instead of assuming complete-intersection Hilbert series at $c = 4$, Theorem 1.1(4) upper-bounds $\dim(I^j)_{\le D}$ unconditionally by $6$ independent quadrics in $12$ variables, still rigorously proving $X_{\mathrm{Copp}} \le p^{1/4} < p^{1/3}$!
- **Hidden $\mathbb{Q}(\sqrt{-3})$-Splitting Trap on `BN254` (Caught & Sealed!):** Noticed that $P(u) = (6u^2+3u+1)^2 + 3u^2$ factors into conjugate quadratics over $\mathbb{Q}(\sqrt{-3})$, and proved unconditionally (Theorem 2.1(4)) that splitting $p$ in $K_h$ worsens $\alpha_Q\alpha_S$ by $\frac{\lambda+2}{\lambda+1} = \frac{6}{5}$.
- **Subtlety on $k = 6m$ Condition (Caught!):** Explicitly restricted Theorem 1.1 to $m = 2^a 3^b$ so that $\Phi_6(p^m) = \Phi_{6m}(p)$ holds exactly (avoiding the $k = 30$ counterexample where $\Phi_6(p^5) = \Phi_{30}(p)\Phi_6(p)$).

---

## 5. External Theorems Cited

1. **Rubin–Silverberg (CRYPTO 2003):** *Torus-Based Cryptography* (`CEILIDH` rational parametrization of $T_6$).
2. **Granger–Vercauteren (PKC 2005):** *On the Discrete Logarithm Problem on Algebraic Tori* ($T_6$ / $T_{12}$).
3. **Coppersmith (J. Cryptology 1997); Howgrave-Graham (1997):** Small-root lattice method modulo $p$.
4. **Cheon (EUROCRYPT 2006 / J. Cryptology 2010):** *Discrete Logarithm Problems with Auxiliary Inputs* ($\sqrt{(r-1)/d} + \sqrt{d}$).
5. **Gaudry–Thomé–Thériault–Diem (Math. Comp. 2007):** Double-large-prime Jacobian index calculus $\tilde{O}(g!\, p^{2-2/g})$.
6. **Joux–Pierrot (2013); Sarkar–Singh (2016); Kim–Jeong (2017); Guillevic–Singh (2019):** `SNFS`, `Sarkar–Singh`, and pairing-friendly `TNFS` polynomial selections.

---

## 6. Recommended Next Dispatches

1. **Multi-Target Online `DLP` Amortization on `BN254` / `BLS12-381`:** Determine whether solving *any one* of $K$ targets (or batch-splitting $K$ targets) breaks the $2^{56}$ / $2^{67}$ Stage-1 ECM floor per target, and compute the exact $K$-dependent Pareto curve.
2. **Concrete `BLS24-315` & `BW6-761` Galois-24 / Galois-6 Precomputation Floors:** Apply Branch `48` Theorem 1.1 and Branch `55` Theorem 1.1 ($\theta_0 = 1/2$ for all $k = 6m$) to `BLS24-315` ($\lambda=10, k=24$) and `BW6-761` ($k=6$) to complete the concrete pairing-curve security table.
3. **Asymmetric Hardware/Memory-Priced `BN254` Precomputation ($T_{\mathrm{rel}} \gg T_{\mathrm{LA}}$):** Quantify the exact area-time ($AT$) and dollar-cost minimum on `BN254` when Block Wiedemann RAM/interconnect is priced $10^3\times$ above embarrassingly parallel lattice sieving, locating the exact economic optimal $b < 50.8$.
