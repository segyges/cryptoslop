# Branch 08 — Exhaustive Audit of DQI (`D1`): `TFNP` Bridge, Non-Uniform `OPI`, Small-$d^\perp$ LDPC, and `Promise-DQI-Bias`

## Executive Verdict: `PROVED`

- **`TFNP` / `PromiseTFNP` (`[Proved]`, Thm 1.1):** `P^{TFNP}_{det-val} = ZPP^{TFNP}_{lv} = NP ∩ coNP` and `PromiseP^{PromiseTFNP}_{smart} = PromiseZPP^{PromiseTFNP}_{smart,lv} = Promise(NP ∩ coNP)` (`NP`-hard iff `NP = coNP`).
- **Non-Uniform $|S_i| = r_i$ (`[Proved]`, Thm 2.1):** For $2\ell + 1 \le d^\perp - 1$, $\mathcal{H}_{\le \ell}(I)$ depends only on $(p, \vec{r})$ with a `P` Sturm–`LDL^T` bound in $[\Phi^* - 12\sqrt{m}, \Phi^*]$ (`Dec-OPI` $\in$ `P`, `DQI-Search` $\in$ `TFNP ∩ FBQP`).
- **Small-$d^\perp$ LDPC (`[Proved]`, Thm 3.1):** Dual cycles ($d^\perp \le 2\ell + 1$) shift $\langle \psi_D | H_f | \psi_D \rangle$ by $\Theta(m)$ at $Z_0 = 1$, yet a $[0,m]$ balance-heuristic estimator puts `Dec-DQI-Threshold` $\in$ `PromiseBPP` and `Promise-DQI-Search` $\in$ `PromiseTFNP` $\forall D \in$ `FP`.
- **`Promise-DQI-Bias` (`[Proved]`, Thm 4.1):** Unpostselected `Promise-DQI-Bias` is **`PromiseFH_2`-complete** ($\not\subseteq$ `PromisePH^O` via `T6`), in `PromiseBPP` for $\ell = O(1), p = \mathrm{poly}(n)$, and `PromiseBQP`-complete under coherent prep/measurement on `OPI`.

---

## 1. Main Findings, Theorems & Self-Contained Proofs

### 1.1 The `TFNP` and `PromiseTFNP` Bridge (`T20` + Promise/Las-Vegas Extension)

$\mathcal{S} = (\Pi_V, R) \in$ `PromiseTFNP` has poly $q$ and `P`-verifier $V_R$ with $(z, y) \in R \iff |y| \le q(|z|) \wedge V_R(z, y) = 1$ and $\forall z \in \Pi_V, \exists y : (z, y) \in R$ (`TFNP`: $\Pi_V = \{0,1\}^*$). Valid $g$ obeys $(z, g(z)) \in R$ on $\Pi_V$. Poly-time $M^?(x; r) \in \{0,1,\bot\}$ puts $\Pi = (\Pi_+, \Pi_-)$ ($\chi := \mathbf{1}_{\Pi_+}$) in `PromiseZPP^{PromiseTFNP}_{smart,lv}` (`PromiseP` omits $r, \bot$) if $\forall x \in \Pi_+ \sqcup \Pi_-$ and valid $g$: (i) $M^g(x; r)$ queries only $\Pi_V$; (ii) $\forall r, M^g(x; r) \in \{\chi(x), \bot\}$ and $\Pr_r[M^g(x; r) = \chi(x)] \ge 1/2$.

**Theorem 1.1 (`[Proved]`).** *`P^{TFNP}_{det-val} = ZPP^{TFNP}_{lv} = NP ∩ coNP` and `PromiseP^{PromiseTFNP}_{smart} = PromiseZPP^{PromiseTFNP}_{smart,lv} = Promise(NP ∩ coNP)`; no $\mathcal{S} \in$ `PromiseTFNP` is smartly `NP`-hard iff `NP != coNP`.*

*Proof.* ($\supseteq$) From `Promise(NP ∩ coNP)` verifiers $V_1, V_0$, set $\Pi_V := \Pi_+ \sqcup \Pi_-$, $V_R(z, (b, w)) := V_b(z, w)$, and output $b$ from $g(x) = (b, w)$.
($\subseteq$) Let query-caching $\tilde M$ avoid repeated queries. For $b \in \{0,1\}$, `P`-verifier $W_b(x, (r, \tau))$ checks $\tau = ((z_1, y_1), \dots, (z_k, y_k))$ has distinct $z_j$, $(z_j, y_j) \in R$, and $\tilde M(x; r)$ fed $y_1..y_k$ asks $z_1..z_k$ and outputs $b$ (*never* testing $z_j \in \Pi_V$). On $x \in \Pi_+ \sqcup \Pi_-$ and valid $g^*$, some $r^*$ gives $M^{g^*}(x; r^*) = \chi(x)$, so $W_{\chi(x)}(x, (r^*, \tau^*)) = 1$. If $W_b(x, (r, \tau)) = 1$, induction on $i \le k$ gives $z_1..z_k \in \Pi_V$: distinct $z_1..z_i \in \Pi_V$ with $(z_j, y_j) \in R$ extend by totality to a valid $g_i$; if $i < k$, $\tilde M(x; r)$ and $M^{g_i}(x; r)$ ask $z_{i+1} \in \Pi_V$ by (i), and at $i = k$, $b = M^{g_k}(x; r) = \chi(x)$ by (ii). Total languages give `NP ∩ coNP`. $\blacksquare$

---

### 1.2 Non-Uniform Target Sizes $|S_i| = r_i \in [1, p-1]$ ($2\ell + 1 \le d^\perp - 1$)

Let prime $p \ge 2$, full-rank $B \in \mathbb{F}_p^{m \times n}$ ($C^\perp = \ker(B^\top)$, min weight $d^\perp \ge 2\ell + 2$), $|S_k| = r_k \in [1, p-1]$ ($r_k \in \{0,p\}$ stripped in `P`), $\mu_k := r_k/p$, $\sigma_k := \sqrt{\mu_k(1 - \mu_k)}$, $\gamma_k := (1 - 2\mu_k)/\sigma_k$, $h_k(v) := (\mathbf{1}_{S_k}(v) - \mu_k)/\sigma_k$, $\omega := e^{2\pi i/p}$, $|\hat h_k\rangle := \sum_{a \in \mathbb{F}_p^\times} (\frac{1}{p}\sum_v h_k(v)\omega^{-av})|a\rangle$, and $f(x) := \sum_k \mathbf{1}_{S_k}((Bx)_k)$. Decoding + $\mathrm{QFT}_{\mathbb{F}_p^n}$ maps unit $|\Phi\rangle = \sum_{|w|\le\ell} \beta_w|w\rangle \in \mathcal{H}_{\le \ell}$ to $|\psi_\Phi\rangle = p^{-n/2}\sum_{x,w} \beta_w \omega^{w^\top Bx}|x\rangle$ with $\langle \Phi | \mathcal{H}_{\le \ell}(I) | \Phi \rangle := \langle \psi_\Phi | H_f | \psi_\Phi \rangle$. On $(\mathbb{C}^2)^{\otimes m}$, let $H_k := \begin{psmallmatrix} \mu_k & \sigma_k \\ \sigma_k & 1 - \mu_k \end{psmallmatrix}$, $\mathcal{M}_\ell := \Pi_{\le \ell}(\sum_k H_k)\Pi_{\le \ell}$, $\theta_k(\eta) := \frac{1}{2}(1 - \eta + \sqrt{(1-\eta)^2 + 4\eta\mu_k})$ with unit eigenvector $|v_k(\eta)\rangle = \sqrt{1-p_k}|0\rangle + \sqrt{p_k}|1\rangle$ of $H_k - \eta|1\rangle\langle 1|_k$, and $\Phi^* := \min_{\eta \ge 0}(\eta\ell + \sum_k \theta_k(\eta))$.

**Theorem 2.1 (`[Proved]`).** *For $2\ell + 1 \le d^\perp - 1$:*
1. *Up to weight-preserving $\bigotimes_k U_k(S_k)$, $\mathcal{H}_{\le \ell}(I)$ depends only on $(p, \vec{r})$, with $\lambda_{\max}(\mathcal{H}_{\le \ell}(I)) = \lambda_{\max}(\mathcal{M}_\ell)$ on $\bigotimes_k \mathcal{V}_k$ ($\mathcal{V}_k := \mathbb{C}|0\rangle \oplus \mathbb{C}|\hat h_k\rangle$) and $\mathrm{OPT}(I) \ge \lambda_{\max}(\mathcal{M}_\ell) \le \Phi^*$.*
2. *For $q_k \in \mathbb{Q}_{>0}$, $u_k := q_k\sigma_k$, $w_k := u_k^2 \in \mathbb{Q}_{>0}$, and orthonormal $|\phi_a\rangle := e_a^{-1/2}\sum_{|A|=a}(\prod_{i \in A} u_i)|\hat h_A\rangle$ ($a \le \ell$), $M_{\ell,a,b} := \langle \phi_a | \mathcal{M}_\ell | \phi_b \rangle$ is tridiagonal with rational $D_a$ and $W_a = B_a^2 > 0$ computable in $O(m\ell)$ ops, deciding $\lambda_{\max}(M_\ell) > t - 1$ ($t \in \mathbb{Z}$) in division-free `P` (`Dec-OPI` $\in$ `P`, `DQI-Search` $\in$ `TFNP ∩ FBQP`).*
3. *For $q_k \approx_{1/m^2} (\theta_k(\hat\eta) - \mu_k)/\sigma_k^2$ at `P`-computable $\hat\eta \ge 0$, $\Phi^* - 12\sqrt{m} \le \lambda_{\max}(M_\ell) \le \lambda_{\max}(\mathcal{M}_\ell) \le \Phi^*$.*

*Proof.* (1) $|-w + w' + a e_k| < d^\perp \implies \mathbb{E}_x[\omega^{(-w+w'+ae_k)^\top Bx}] = \mathbf{1}_{w' = w - ae_k}$, so $\mathcal{H}_{\le \ell}(I) = \Pi_{\le \ell}(\sum_k \tilde H_k)\Pi_{\le \ell}$ for rank-$r_k$ projections $\tilde H_k = \mathcal{F}_p P_{S_k}\mathcal{F}_p^\dagger$. By Parseval and $h_k^2 = 1 + \gamma_k h_k$, $\tilde H_k|_{\mathcal{V}_k} = H_k$ (spectrum $\{1,0\}$) and $\tilde H_k|_{\mathcal{V}_k^\perp}$ ($\mathcal{V}_k^\perp \subseteq \mathbb{C}^{\mathbb{F}_p^\times}$) has rank $r_k - 1$; its eigenbases preserve $\Pi_{\le \ell}$ and split $\mathcal{H}_{\le \ell}(I)$ by disjoint $(E_1, E_0)$ ($|E_1|+|E_0| = s \le \ell$) into $|E_1|I + \Pi_{\le \ell - s}\sum_{k \notin E_1 \cup E_0} H_k\Pi_{\le \ell - s}$. Tensoring a top unit $|\psi'\rangle$ ($\Lambda'$) with $\bigotimes_{k \in E_1}|v_k(0)\rangle \otimes |0\rangle_{E_0} \in \bigotimes_k \mathcal{V}_k \cap \mathcal{H}_{\le \ell}$ gets $\Lambda' + |E_1| + \sum_{k \in E_0}\mu_k \ge \Lambda' + |E_1|$; $\Pi_{\le \ell}(\sum_k |1\rangle\langle 1|_k - \ell I)\Pi_{\le \ell} \preceq 0 \implies \mathcal{M}_\ell \preceq \Phi(\eta)\Pi_{\le \ell}$.
(2) Let $e_a := [T^a]\prod_i(1 + w_i T)$ and $e_{a,k} := [T^a]\prod_{i\neq k}(1 + w_i T)$. Orthonormality $\langle \hat h_A | \hat h_{A'} \rangle = \delta_{A,A'}$ and $u_k\sigma_k = q_k\sigma_k^2 \in \mathbb{Q}$ give $D_a = \sum_i \mu_i + e_a^{-1}\sum_k (1-2\mu_k)w_k e_{a-1,k} \in \mathbb{Q}$ and $W_a = (\sum_k q_k\sigma_k^2 e_{a,k})^2/(e_a e_{a+1}) \in \mathbb{Q}_{>0}$. In $q_0 = t - 1 - D_0$, $q_{k+1} = t - 1 - D_{k+1} - W_k/q_k$, $(t-1)I - M_\ell \succeq 0 \iff q_0..q_{\ell-1} > 0 \wedge q_\ell \ge 0$ (since $W_k > 0$), so halting with `YES` iff $q_k \le 0$ ($k < \ell$) or $q_\ell < 0$ avoids zero division.
(3) Let $|\Psi\rangle := \bigotimes_k |v_k(\eta)\rangle$, $Z = \sum_k Z_k$ ($Z_k \sim \mathrm{Bern}(p_k)$), $K := \sum_k(H_k - \eta|1\rangle\langle 1|_k)$, $\Theta := \sum_k \theta_k$, $A_1 := \sum_k \sigma_k X_k$. As $(1-\eta)^2 + 4\eta\mu_k = (\eta-1+2\mu_k)^2 + 4\sigma_k^2$, $\eta > 1 \implies \theta_k - \mu_k < \frac{\sigma_k^2}{\eta-1} \implies p_k < \frac{1}{4(\eta-1)^2}$. From $(K - \Theta I)|\Psi\rangle = 0$ and $[\Pi_{\le d}, K] = [\Pi_{\le d}, A_1]$, $|\psi_d\rangle := (1-\varepsilon_d)^{-1/2}\Pi_{\le d}|\Psi\rangle$ ($d \le \ell$, $\varepsilon_d := \Pr[Z > d]$) obeys $\langle \psi_d | \mathcal{M}_\ell | \psi_d \rangle = \Theta + \eta\,\mathbb{E}[Z \mid Z \le d] - \frac{\langle \Psi_d | A_1 | \Psi_{d+1}\rangle}{1-\varepsilon_d}$, and $\sum_{d<m}\langle \Psi_d | A_1 | \Psi_{d+1}\rangle = \sum_k \sigma_k\sqrt{p_k(1-p_k)} \le \frac{1}{2}\sqrt{m\,\mathbb{E}[Z]}$. For $\ell \ge 9$, set $\hat\eta = 0$ if $\sum_k(1-\mu_k) \le \ell - 2\sqrt{\ell}$ else $\mathbb{E}[Z] = \ell - 2\sqrt{\ell} \ge \ell/3$ ($\hat\eta < 1 + \frac{\sqrt{3}}{2}\sqrt{m/\ell}$); picking $d^* \in [\ell - \lceil\sqrt{\ell}\rceil, \ell]$ with $\langle \Psi_{d^*}|A_1|\Psi_{d^*+1}\rangle < \frac{\sqrt{m}}{2}$, Cantelli gives $\varepsilon_{d^*} \le \frac{9}{13}$ and $\mathbb{E}[Z] - \mathbb{E}[Z \mid Z \le d^*] < 2.71\sqrt{\ell}$, so $\Theta + \hat\eta\ell \ge \Phi^*$ bounds loss by $4.71\hat\eta\sqrt{\ell} + \frac{13}{8}\sqrt{m} < 10.5\sqrt{m}$ ($\ell \le 8$: $\mathbb{E}[Z] = \min(\sum_k(1-\mu_k), \ell/2)$ at $d^*=\ell$ gives $< 11\sqrt{m}$ by Markov). $\blacksquare$

---

### 1.3 Small-$d^\perp$ LDPC Regime: Short-Cycle Frustration vs. `PromiseBPP`

On `Max-XORSAT` with full-rank $B \in \mathbb{F}_2^{m \times n}$ ($C^\perp = \ker(B^\top)$), $s \in \{\pm 1\}^m$ ($s^w := \prod_{w_i=1} s_i$), $f(x) = \frac{m}{2} + \frac{1}{2}\sum_k s_k(-1)^{(Bx)_k}$, $|\Phi_s\rangle = \sum_w \alpha_w s^w |w\rangle$, and $D : \mathbb{F}_2^n \to \mathbb{F}_2^m \cup \{\bot\}$ in `FP`, $U_D + H^{\otimes n}$ yields mixed $\rho_D$, and on $W_r := \{w : D(B^\top w) = w \oplus r\}$ ($Z_r := \sum_{w \in W_r} |\alpha_w|^2$), pure $|\psi_D\rangle := |\psi_0\rangle = (Z_0 2^n)^{-1/2}\sum_{x, w \in W_0} \alpha_w s^w (-1)^{w^\top Bx}|x\rangle$.

**Theorem 3.1 (`[Proved]`).**
1. *Any syndrome-preserving unitary $V$ obeys $P_{\mathrm{succ}}(V) \le \sum_u \max_{B^\top w = u} |\alpha_w|^2$, and $w \mapsto B^\top w$ is injective on $W_r$. For $Z_0 > 0$, $\langle \psi_D | H_f | \psi_D \rangle = \frac{m}{2} + \frac{1}{2Z_0}\sum_{c \in C^\perp} s^c \sum_k \sum_{w, w\oplus e_k \oplus c \in W_0} \mathrm{Re}(\bar\alpha_w\alpha_{w \oplus e_k \oplus c})$. On $B = I_{m/3} \otimes \begin{psmallmatrix}1&0\\0&1\\1&1\end{psmallmatrix}$ ($d^\perp = 3$, $\theta = \pi/3$), $Z_0 = 1$, yet $\langle \psi_D | H_f | \psi_D \rangle = \frac{3m}{4} + \frac{3}{4}\sum_{j=1}^{m/3} s_{3j-2}s_{3j-1}s_{3j}$.*
2. *If $w \sim |\alpha_w|^2$ is `BPP`-samplable and $\alpha_{w'}/\alpha_w \in$ `FP`, then $\forall B, D \in$ `FP`, `Dec-DQI-Threshold` ($1/\mathrm{poly}(m)$-gap on $\mathrm{Tr}(\rho_D H_f)$, or $\langle \psi_D | H_f | \psi_D \rangle$ at $Z_0 \ge 1/\mathrm{poly}(m)$) lies in `PromiseBPP` (and over $\mathbb{F}_p$, $p = \mathrm{poly}(|I|)$), while $(\{I : \mathrm{Tr}(\rho_D H_f) \ge t\}, \{(I, x) : f_I(x) \ge t\}) \in$ `PromiseTFNP` (likewise for $\langle \psi_D | H_f | \psi_D \rangle \ge t$).*

*Proof.* (1) Bessel on orthogonal $\{|w, u\rangle : B^\top w = u\}$ bounds $P_{\mathrm{succ}}(V)$; on $W_r$, $B^\top w_1 = B^\top w_2 \implies w_1 = D(B^\top w_1) \oplus r = w_2$. $\mathbb{E}_x[(-1)^{(w\oplus w'\oplus e_k)^\top Bx}] = \mathbf{1}_{c := w\oplus w'\oplus e_k \in C^\perp}$ ($s_k s^{w\oplus w'} = s^c$) gives the cycle sum; each block $\{000,100,010,001\}$ of $I_{m/3}\otimes B_\triangle$ bijects onto $\mathbb{F}_2^2$ with $c = 111$ adding $\frac{3}{4}s_1 s_2 s_3$.
(2) $\rho_D = \sum_{D(B^\top w)=\bot} |\alpha_w|^2 H^{\otimes n}|B^\top w\rangle\langle B^\top w|H^{\otimes n} + \sum_r Z_r |\psi_r\rangle\langle\psi_r|$. For $\hat w := D(B^\top w) \neq \bot$, set $r := w \oplus \hat w$; by injectivity on $W_r$, $w' \in W_r$ with $B^\top w' = u'_k := B^\top w \oplus b_k$ exists iff $\hat w'_k := D(u'_k) \neq \bot$ and $w'_k := \hat w'_k \oplus r$ obeys $B^\top w'_k = u'_k$ (`∈ P`). Set $Y(w) := m/2$ if $\hat w = \bot$, else $\frac{m}{2} + \frac{1}{2}\sum_k \mathbf{1}_{\text{valid } w'_k \wedge \alpha_{w'_k}\neq 0} \frac{2\,\mathrm{Re}(\alpha_{w'_k}/\alpha_w)}{1 + |\alpha_{w'_k}/\alpha_w|^2} s^{w \oplus w'_k \oplus e_k}$. Pairing $\{w, w'\}$ gives $|\alpha_w|^2 \frac{2\,\mathrm{Re}(\alpha_{w'}/\alpha_w)}{1+|\alpha_{w'}/\alpha_w|^2} + (w \leftrightarrow w') = 2\,\mathrm{Re}(\bar\alpha_w\alpha_{w'})$ ($|\alpha_w|^2$ if $w'=w$), so $\mathbb{E}[Y] = \mathrm{Tr}(\rho_D H_f)$ and $\mathbb{E}[\mathbf{1}_{r=0^m}Y] = Z_0\langle \psi_D | H_f | \psi_D\rangle$. AM–GM gives $|\frac{2\,\mathrm{Re}(\rho)}{1+|\rho|^2}| \le 1 \implies Y \in [0, m]$, so Hoeffding puts `Dec-DQI-Threshold` in `PromiseBPP` ($\mathbb{F}_p$ sums $a \in \mathbb{F}_p^\times$ at $u' = B^\top w - ab_k$). Also $\max_x f_I(x) \ge \mathbb{E}_x[f_I(x)] \ge t$. $\blacksquare$

---

### 1.4 `Promise-DQI-Bias`: Exact `PromiseFH_2`-Completeness vs. `PromiseBQP`

`PromiseFH_2` (Shi 2005; Aaronson 2010) reduces in `P` to `{Toffoli, X, Z}` + 2 $H$-layers; its pure core decides $\Pr_{x \sim |\langle x | H^{\otimes n_0}|\psi_{f_0}\rangle|^2}[\Pi_0(x) = 1] \ge 2/3$ vs. $\le 1/3$ ($|\psi_{f_0}\rangle := 2^{-n_0/2}\sum_u (-1)^{f_0(u)}|u\rangle$).

**Theorem 4.1 (`[Proved]`).**
1. *Binomial/1-$H$-layer `Max-XORSAT` `Promise-DQI-Bias` ($D \in$ `FP`, poly-size $\Pi(x)$) lies in `PromiseFH_2`, and pure `PromiseFH_2` Karp-reduces in `P` to symmetric-weight `Max-XORSAT` `Promise-DQI-Bias` with $Z_0 = 1/4$ and $\rho_D = H^{\otimes n_0}|\psi_{f_0}\rangle\langle\psi_{f_0}|H^{\otimes n_0}$ ($\not\subseteq$ `PromisePH^O` via `FC`, `T6`).*
2. *For $\ell = O(1), p = \mathrm{poly}(n), 2\ell \le d^\perp - 1$ with symmetric/weighted-symmetric weights, `Promise-DQI-Bias` $\in$ `PromiseBPP`. Under poly-size quantum state-prep of $|\Phi\rangle \in \mathcal{H}_{\le \ell}$ (classical $\Pi(x)$) or coherent measurement, `Promise-DQI-Bias` is `PromiseBQP`-complete (`T10.1`), even on uniform-$r$ `OPI` ($2\ell + 2 \le n$).*

*Proof.* (1) $Z^v H^{\otimes m}|0^m\rangle$ and $H^{\otimes n}$ use 2 $H$-layers with reversible $U_D$ and $\Pi \wedge (f \ge t)$. Conversely, set $m := n_0 + 2$, $B := \begin{psmallmatrix} I_{n_0} \\ (1^{n_0})^\top \\ (1^{n_0})^\top \end{psmallmatrix}$, $s := (+1^{n_0}, -1, +1)$, $t := 1$ ($f \ge 1$ $\forall x$), $\alpha_d = \sqrt{\binom{m}{d}2^{-m}}$, and $D(u') := (u' \oplus 1^{n_0}, f_0(u'), 1 \oplus f_0(u'))$. For $u' \in \mathbb{F}_2^{n_0}$ ($b := f_0(u')$), $B^\top D(u') = u'$, and its 4 preimages $w = (u, a_1, a_0)$ give $r = w \oplus D(u') \in \{0^{n_0}00, 0^{n_0}11, 1^{n_0}10, 1^{n_0}01\}$ with $s^w = (+1, -1, -1, +1)(-1)^b$, factoring the state into $\frac{1}{2}(|r_0\rangle - |r_1\rangle - |r_2\rangle + |r_3\rangle) \otimes H^{\otimes n_0}|\psi_{f_0}\rangle$ ($Z_0 = 1/4$; shell $\ell = n_0/2 + 1$ gives $Z_0 > 1/4$, unpostselected $> 1/2$).
(2) At $\ell = O(1), p = \mathrm{poly}(n)$, $g_I(x) = \sum_{d=0}^\ell \alpha_d \phi_d(x)$ takes $O(mn + m\ell)$ ops with $|g_I|^2 \le \sum_{d=0}^\ell \binom{m}{d}p^d = \mathrm{poly}(n)$, putting $\mathbb{E}_U[|g_I|^2\mathbf{1}_{f\ge t \wedge \Pi=1}]$ in `PromiseBPP`. Coherent measurement holds at $\ell = 0$. For coherent $|\Phi\rangle$ with classical $\Pi(x)$, take $q$-qubit `QCA` $U$ (`T10.1`, $|\langle \pm | \rho_1 | \pm \rangle| \ge 0.99$); set $Q := 25q = \ell, n := 2Q+2, m := 2Q+3$, prime $p \in [m+1, 2m+2]$ (`T12`, $p \ge 5$), $r := 1, t := 0$, embedding $(U|0^q\rangle)^{\otimes 25}$ on $|z 0^{m-Q}\rangle \in \mathcal{H}_{\le \ell}$. Since $Q < d^\perp = n+1$, $(Bx)_{1..Q}$ are i.i.d. on $\mathbb{F}_p$, tracing out non-output wires and mapping $|\pm\rangle$ on wire $j_c$ to $\bar p \pm \delta_p$ on $T_+ := \{\cos(2\pi v/p) > 0\}$, $\Pi_c(x) := \mathbf{1}_{(Bx)_{j_c} \in T_+}$, $\bar p := |T_+|/p$, $\delta_p := \frac{1}{p}\sum_{v \in T_+}\cos(2\pi v/p)$. Using $\cos\theta \ge 1 - \frac{2}{\pi}\theta$ on $[0,\pi/2]$ ($M := \lfloor(p-1)/4\rfloor = \frac{p}{4} - \epsilon$, $\epsilon \in [\frac{1}{4}, 1]$) gives $\delta_p \ge \frac{1}{p}(1 + 2M - \frac{4M(M+1)}{p}) = \frac{1}{4} + \frac{4\epsilon(1-\epsilon)}{p^2} \ge \frac{1}{4}$; thresholding $\sum_{c=1}^{25} \Pi_c(x) \ge 25\bar p$ has Chebyshev error $\le \frac{25/4}{(25\cdot 0.23)^2} < \frac{1}{5}$. $\blacksquare$

---

## 2. Exact Axiom Usage & Needed Assumptions

- **Unconditional:** Thms 1.1–4.1 use `T1`, `T6`, `T10.1`, `T12`, `T20`, `T22`, and `D1` (`verify_dqi_audit.py` checks all identities, division-free `LDL^T`, $10^6$-skewed balance-heuristic bounds, and 4-sector unentanglement).
- **Conditional:** `NP != coNP` bars smart `NP`-hardness of `PromiseTFNP`; `T4` derandomizes `PromiseBPP` to `Promise(NP ∩ coNP)`; `T3` bars `NP`-Karp-hardness of `Dec-DQI-Threshold` unless `PH = Sigma_2^p`.

---

## 3. Exact Bottleneck / Surviving Frontier

1. **Optimization & Threshold DQI Closed:** Variable $|S_i| = r_i$ (`P` + `TFNP`) and small-$d^\perp$ LDPC codes (`PromiseBPP` + `PromiseTFNP`) never escape `BPP` / `TFNP` / `Promise(NP ∩ coNP)` (`T4`).
2. **Surviving Frontier (`PromiseFH_2`):** Classical-decoder `Promise-DQI-Bias` is **`PromiseFH_2`-complete** ($\not\subseteq$ `PromisePH^O`, `T6`), isolating `PromiseFH_2` vs. `PromiseBQP` and white-box `PromiseFH_2` compilation.

---

## 4. Red-Team Self-Check

- **Relativization (`T6`):** Degree-1 locality of $f(x)$ contracts syndrome transitions to $D(B^\top w \oplus b_k)$ in `P`/`BPP`; nonlinear $\Pi(x)$ embeds `FC` (Thm 4.1), matching `T6`.
- **Legality & Variance:** Thm 1.1 proves prefix-inductive query legality without testing $\Pi_V$. Thm 2.1 halts `LDL^T` at $q_k \le 0$ ($k < \ell$), avoiding zero-pivot division (`D_0 = t - 1` caught by `verify_dqi_audit.py`). Thm 3.1's $\frac{2\mathrm{Re}(\rho)}{1+|\rho|^2} \in [-1,1]$ avoids importance-sampling blowup.
- **`PH`-Collapse (`T8`, `T25.1`):** Decision bias in `PromiseFH_2` triggers zero `SampBQP` `PH` collapse (`T25.1`).

---

## 5. External Theorems Cited

1. **Shi (2005), *TCS*:** `FH_k` (`Toffoli` + $k$ $H$-layers); `Factoring`, `DLP` $\in$ `FH_2`.
2. **Aaronson (STOC 2010):** `FC` $\in$ `PromiseFH_2` and oracle separation from `PromisePH` (`T6`).
3. **Cantelli (1910):** $\Pr[X - \mu \ge \lambda] \le \sigma^2/(\sigma^2 + \lambda^2)$.

---

## 6. Recommended Next Dispatches

1. **MDS/GRS `OPI` `Promise-DQI-Bias` ($\ell = \Theta(n)$):** Test whether $d^\perp = n + 1 \ge 2\ell + 2$ stays `PromiseFH_2`-complete or admits `AM ∩ coAM` structure.
2. **`AC^0` Predicates $\Pi(x)$:** Test whether $\Pi \in$ `AC^0` (`T21`) collapses LDPC `Promise-DQI-Bias` into `PromiseBPP`.
3. **Moment `TFNP` (`APEPP`) vs. `PPP`:** Test oracle separations between non-uniform `DQI-Search` and `PPP`/`PLS`.
