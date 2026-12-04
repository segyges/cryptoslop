# Branch 09: Minimal-Fold Cubic Forrelation & Symplectic-Quotient NC-SOS

## Executive Verdict: `SHARPENED REDUCTION`

- **Minimal-Fold Threshold for $\text{Forr}_k(\mathcal{D}_3)$ (`[Proved]`, Thms 1.1–1.2):** Constant-fold $\text{Forr}_k(\mathcal{D}_3)$ ($k=O(1)$) **cannot** compile $m$-gate `PromiseBQP` via path sums, teleportation, Lagrange multipliers, or black-box uncomputation ($d_e \le (k+1)(n-\kappa_V)$, decay $2^{-\frac{m-kw}{2(k+1)}}$; $|K(s)| \le 2^{-\frac{k+2}{2(k+1)}d}$; $(k+1)$-degree fails on $2(k+2)$-Parity), whereas $\text{Forr}_{\lceil n^\varepsilon\rceil}(\mathcal{D}_3)$ is **`PromiseBQP`-complete** for all $\varepsilon>0$ ($k=\Theta(m/w)$).
- **Bipartite Cubic Forrelation & Feistel–Gold (`[Proved]`, Thm 1.3):** $\Phi_1^2 = 2^{-n}\sum_{a,b}(-1)^{a\cdot b}\gamma_{p_1}(a;b)\gamma_{p_2}(b;a)$, and $n=4r$-qubit Feistel–Gold pairs hit $\Phi_1=+1$ with zero $O(1)$-block split, shift rank $\ge r-2$ ($\ge 2r-2$ for $b_A\neq 0$), $U^3 \le 2^{-\Omega(n)}$, and $2^{n/2-2}$ Pauli blowup.
- **Symplectic-Quotient NC-SOS (`SQ-NC-SOS`) (`[Proved]`, Thms 1.4–1.5):** Clifford frames + $\mathcal{I}_0^*$ + $\mathbb{F}_2$-elimination kill `02` Thm 5's satisfiability barrier in `P` and place `Clifford + O(\log n)` non-Clifford gates, `Clifford + poly(n)` commuting rotations with $O(\log n)$ anticommuting lightcone, and $\text{tw}=O(\log n)$ stabilizer-frame rotations unconditionally in $\mathcal{C}:=\text{Promise}(\mathsf{NP\cap coNP})$ without `T4` ($d=1$ rational $LDL^\dagger$), stalling on gapped 3-XOR (`T22`/`T24`) and Feistel–Gold `Forr_1`.

---

## 1. Main Findings, Theorems & Self-Contained Proofs

### 1.1 Symplectic Nullspace & Unitarity Obstructions for Constant-Fold $\text{Forr}_k(\mathcal{D}_3)$

Set $F := \mathbb{F}_2$, $F_n := F^n$, $\mathcal{D}_3 := \text{Deg}_3(F_n)$, $Z := F_n^{k+1}$ ($N=(k+1)n$), $H_n := H^{\otimes n}$, $\mathcal{C} := \text{Promise}(\mathsf{NP\cap coNP})$, and $\Phi_k(p_1,\dots,p_{k+1}) := \langle 0^n|H_n D_{p_{k+1}}\cdots D_{p_1}H_n|0^n\rangle = 2^{-(k+2)n/2}\sum_{X\in Z}(-1)^{P(X)}$ ($p_j \in \mathcal{D}_3$), where $P(X) := \sum_{j=1}^{k+1}p_j(x^{(j)}) + \sum_{j=1}^k x^{(j)}\cdot x^{(j+1)}$. Let $M_k \in F^{N\times N}$ have hollow symmetric blocks $A_1,\dots,A_{k+1} \in F^{n\times n}$ and off-diagonals $I_n$.

**Theorem 1.1 (Symplectic Nullspace & Gauss-Sum Conservation) `[Proved]`.**
*Let $k \ge 1$, $F_n = U_j \oplus V_j$ ($d_j := \dim U_j, d := \sum_j d_j, U := \bigoplus_j U_j, V := \bigoplus_j V_j$), and $P(u,v) = P_0(u) + q_V(v) + (u^T M_{UV} + \ell_0^T)v$ with $u$-independent quadratic $q_V$ of polar matrix $M_{VV} = M_k|_{V\times V}$ (or unitriangular $u_{\text{piv}} = C(u_{\text{free}})$). Set $\kappa_V := \dim(V \cap \ker M_k)$, $K_V := \ker M_{VV}$, $s_1 := \dim K_V - \kappa_V$, $d_e := d - s_1$.*
1. *Summing $v \in V$ restricts $u$ to $\le 2^{d_e}$ solutions with prefactor $2^{-\frac{d_e}{2} - \frac{n-\kappa_V}{2}}$.*
2. *For all $A_j, V_j$, $d_e \le (k+1)(n - \kappa_V)$ (sharp), so $2^{-\frac{d_e}{2} - \frac{n-\kappa_V}{2}} \le 2^{-\frac{k+2}{2(k+1)}d_e}$.*
3. *Embedding $d_e = w+m$ path variables of an active $w$-qubit, $m$-internal-$H$ circuit $U$ gives $\Phi_k = 2^{-\Delta}\langle 0^w|U|0^w\rangle$ with $\Delta = \frac{n-\kappa_V-w}{2} \ge \frac{\lceil(w+m)/(k+1)\rceil - w}{2} \ge \frac{m - kw}{2(k+1)}$.*

*Proof.* **(1)** With $2r := \text{rk}(M_{VV})$, $\dim K_V = N - d - 2r = \kappa_V + s_1$. Summing $(-1)^{q_V(v) + L(u)\cdot v}$ over $V$ vanishes unless $L(u) + \text{diag}(q_V) \equiv 0$ on $K_V$ (modulus $2^{\dim K_V + r}$). As $\Psi: K_V \to U^*$, $w \mapsto u^T M_{UV}w$, has kernel $W_0 := V \cap \ker M_k$ ($\dim W_0 = \kappa_V$), $\text{rk}(\Psi) = s_1$, leaving $\le 2^{d_e}$ solutions and exponent $-\frac{(k+2)n}{2} + \kappa_V + s_1 + \frac{N - d - \kappa_V - s_1}{2} = -\frac{d_e}{2} - \frac{n - \kappa_V}{2}$.
**(2)** Any $w \in \ker M_k$ obeys $w^{(j)} = T_j w^{(1)}$ ($T_1 = I_n, T_2 = A_1, T_{j+1} = A_j T_j + T_{j-1}$); injectivity on $S_1 := \Pi_1 W_0 \subseteq V_1$ gives $d_1 \le n - \kappa_V$. For $2 \le j \le k+1$, set $\alpha_j := \dim T_j S_1$, $N_j := \ker(T_j|_{S_1})$ ($\dim N_j = \kappa_V - \alpha_j$). As $T_j S_1 \subseteq V_j$, $V_j^\perp \subseteq (T_j S_1)^\perp$. Since $T_j s = T_{j-1}s = 0 \implies s = 0$ via $T_{\ell-1}s = A_\ell T_\ell s + T_{\ell+1}s$ ($T_1 s = s$ at $j=2$), $H_j := T_{j-1}N_j$ has $\dim H_j = \kappa_V - \alpha_j$. For $s \in N_j$, $w_{<j}(s) := (T_1 s,\dots,T_{j-1}s,0,\dots,0) \in V$ has $(M_k w_{<j}(s))^{(j-1)} = -T_j s = 0$, $(M_k w_{<j}(s))^{(j)} = T_{j-1}s$, and $0$ elsewhere. For $s' \in S_1$, $M_k^T = M_k$ gives $(T_j s')\cdot(T_{j-1}s) = \langle w(s'), M_k w_{<j}(s)\rangle = \langle M_k w(s'), w_{<j}(s)\rangle = 0$, so $H_j \subseteq (T_j S_1)^\perp$ ($\dim = n - \alpha_j$). By Grassmann, $\dim(H_j \cap V_j^\perp) \ge (\kappa_V - \alpha_j) + d_j - (n - \alpha_j) = d_j - (n - \kappa_V)$. For $T_{j-1}s \in H_j \cap V_j^\perp$, $M_k w_{<j}(s) \in V_j^\perp$ (layer $j$) $\perp V$, so $w_{<j}(s) \in K_V$, $s_1 = \dim M_k K_V \ge \sum_{j=2}^{k+1}\max(0, d_j - (n-\kappa_V))$, and $d_e \le (k+1)(n-\kappa_V)$, giving (3). $\blacksquare$

**Theorem 1.2 (Ancilla Unitarity, Black-Box Separation & Completeness) `[Proved]`.**
1. *For $n = d_0 + a$, $s^{(j)} \in F^{d_j}$ ($d_j \le d_0, d = \sum_j d_j$), and **arbitrary** $g_j: F^{d_j}\times F^a \to F$, $|K(s)| \le 2^{-(k+2)d_0/2} \le 2^{-\frac{k+2}{2(k+1)}d}$ for all $s \in F^d$.*
2. *For $k \ge 0, r \ge 1$, no $U_{\Phi_k} = H_n D_{f_{k+1}}\cdots D_{f_1} H_n$ (any $n$) with $\deg_z(f_j) \le r$ in $z \in \{\pm 1\}^M$ approximates $\prod_{i=1}^M z_i$ to $< 1$ once $M > r(k+1)$.*
3. *For all $\varepsilon > 0$, $\text{Forr}_{\lceil n^\varepsilon \rceil}(\mathcal{D}_3)$ is `PromiseBQP`-complete under `P` Karp reductions (depth-$D$ $\{H, \text{Toff}\}$ embeds lossless at $k = 3D = \Theta(m/w)$).*

*Proof.* **(1)** $K(s) = 2^{-(k+2)d_0/2}(-1)^{\sum s^{(j)}\cdot s^{(j+1)}}\langle 0^a|H_a D_{g_{k+1}(s^{(k+1)},\cdot)}\cdots D_{g_1(s^{(1)},\cdot)}H_a|0^a\rangle$; unitarity on $\mathbb{C}^{2^a}$ bounds $|\langle\cdot\rangle|\le 1$. **(2)** $\deg_z(\Phi_k) \le r(k+1) < M \implies \mathbb{E}_z[\Phi_k\prod_i z_i] = 0 \implies \mathbb{E}_z[(\Phi_k - \prod_i z_i)^2] \ge 1$. **(3)** Compile `QCA` (`T10.1`) to $\Phi_{k_0}(\mathcal{D}_3)$ on $n_0 = 2w_0+1$ wires (`06` Thm 1.4(3)) and pad $2p$ wires to $n = n_0 + 2p = \lceil k_0^{1/\varepsilon}\rceil$ ($k = \lceil n^\varepsilon\rceil$). On dummy $(u,v)$, $p_j = 0$ gives $\langle 00|H_2^{k+2}|00\rangle = 1$ (even $k$); $CZ_{u,v}$ in layers $1,2$ gives $\langle 00|H_2^{k-1}(H_2 CZ_{u,v}H_2 CZ_{u,v}H_2)|00\rangle = \langle 00|CZ_{u,v}\text{SWAP}_{u,v}|00\rangle = 1$ (odd $k$). $\blacksquare$

---

### 1.2 Bipartite Cubic Forrelation ($k=1$) & Irreducible Feistel–Gold Pairs

For $p \in \mathcal{D}_3$, set $D_a p(x) := p(x\oplus a)\oplus p(x)$, $r_p(a) := \text{rk}\,S_p(a)$, and $\gamma_p(a;b) := \mathbb{E}_x[(-1)^{D_a p(x)\oplus b\cdot x}] \in \{0,\pm 2^{-r_p(a)/2}\}$.

**Theorem 1.3 (Pencil Identity & Irreducible Feistel–Gold Family) `[Proved]`.**
1. *For $p_1, p_2 \in \mathcal{D}_3$, $\Phi_1(p_1,p_2)^2 = 2^{-n}\sum_{a,b\in F_n}(-1)^{a\cdot b}\gamma_{p_1}(a;b)\gamma_{p_2}(b;a)$.*
2. *For $r \ge 3, n = 4r$, identify $F_n \cong (\mathbb{F}_{2^r})^4$ ($v^3 = v\cdot v^2 \in \mathbb{F}_{2^r}$). Set $p_1(u,v) := u_A\cdot v_A \oplus u_B\cdot(v_B \oplus v_A^3)$, $p_2(\alpha,\beta) := \beta_A\cdot\alpha_A \oplus \beta_B\cdot(\alpha_B \oplus \alpha_A^3)$. Then $\deg(p_j)=3$, $\Phi_1=+1$, every $(a_B,b_A)\neq 0$ on $f=u_B\cdot v_A^3$ has $r_f \ge 2r-2$ ($b_A\neq 0$) or $\ge r-2$ ($b_A=0$; $r-1$ for odd $r$), $\max_{\deg Q\le 2}|\mu_{2n}(P+Q)| \le 2^{-(r-3)/4}$, and $D_{p_1}X_i D_{p_1}$ ($i$ in $v_A$) spans $\ge 2^{n/2-2}$ Paulis.*

*Proof.* **(1)** `06` Thm 1.5(1) gives $\Phi_1^2 = 2^n\mathbb{E}_{a,b}\mathbb{E}_{x,y}[(-1)^{D_{(a,b)}P}]$, and $D_{(a,b)}P = a\cdot b \oplus (D_a p_1\oplus b\cdot x) \oplus (D_b p_2\oplus a\cdot y)$ factors $\mathbb{E}_{x,y}$. **(2)** Linearity of $v_A \mapsto v_A^2$ gives $\deg(p_j)=3$. Since $\pi(v_A,v_B)=(v_A,v_B\oplus v_A^3)$ obeys $\pi^{-1}=\pi$, summing $(-1)^{p_1(u,v)\oplus u\cdot\alpha\oplus v\cdot\beta}$ over $u$ pins $v=\pi(\alpha)$, giving $\widehat{(-1)^{p_1}}(\alpha,\beta) = 2^{-n/2}(-1)^{p_2(\alpha,\beta)}$ and $\Phi_1=1$. With $u\cdot w = \text{Tr}(\tilde{u}w)$ ($\tilde{u}=Tu, T\in\text{GL}_r(F)$), $D_{(a_B,b_A)}f$ has off-diagonal $L_{b_A}(x) = x^2 b_A + x b_A^2 = b_A^2 x(x/b_A + 1)$ ($\ker=\{0,b_A\}$, rk $r-1$ for $b_A\neq 0$, block rk $\ge 2r-2$). For $b_A=0, \tilde{a}_B\neq 0$, $\text{Tr}(\tilde{a}_B(x^2 y + xy^2)) = \text{Tr}(y(\tilde{a}_B x^2 + \tilde{a}_B^{1/2}x^{1/2}))$; squaring gives $\tilde{a}_B x(\tilde{a}_B x^3 + 1)=0$ ($\le 4$ roots, $2$ for odd $r$), so rk $\ge r-2$. Thus $\mathbb{E}[2^{-r_f}] < 2^{-(r-3)}$, $\text{ar}(P) \ge 2(r-3)$ (`06` Thm 1.6), and $|\text{supp}\,\widehat{(-1)^{D_{e_i}p_1}}| = 2^{r_{p_1}(e_i)} \ge 2^{2r-2}$. $\blacksquare$

---

### 1.3 Symplectic-Quotient NC-SOS (`SQ-NC-SOS`) & Beyond-Clifford Boundary

For $U = C_T G_T \cdots C_1 G_1 C_0$ on $|0^n\rangle$ ($C_\tau$ Clifford, $G_\tau$ non-Clifford), degree-$d$ **`SQ-NC-SOS`** uses:
1. **Clifford Frame (`P`):** $K_\tau := C_{\tau-1}\cdots C_0$, $P_0^* := K_{T+1}^\dagger Z_1 K_{T+1}$, $\tilde{G}_\tau := K_\tau^\dagger G_\tau K_\tau$ (`T11.1`).
2. **Stabilizer & Parity Quotient (`P`):** $\mathcal{I}_0^* := \{\sum_k(A_k(I-Z^{b_k}) + (I-Z^{b_k})A_k^\dagger) : b_k \in F_n\}$. On commuting Hermitian $\{P_e\}$, $O(mn^2)$ Symplectic Gram–Schmidt + $F$-elimination finds $\{g_1,\dots,g_r\}$ ($C_*^\dagger g_j C_* = Z_j$) and writes $P_e = \sigma_e\prod_{j\in S_e} g_j$ or detects $\prod_{e\in I} P_e = -I$.
3. **Rational $LDL^\dagger$:** Over degree-$\le d$ words $D_d$ in frame Paulis and $M_Q := \frac{1}{2}Q(I - Z_{i_0})$, rational $G_\pm \succ 0$ ($LDL^\dagger$ pivots $>0$) with $b_\pm I \mp O_e = D_d^\dagger G_\pm D_d + s_\pm + E_\pm$ ($s_\pm \in \mathcal{I}_0^*, \|E_\pm\|_{P,1}\le 1/12, b_+=u, b_-=-\ell$) certify $\ell - 1/12 \le \mu(U) \le u + 1/12$.

**Theorem 1.4 (`SQ-NC-SOS` Soundness & Beyond-Clifford Compilers) `[Proved]`.**
1. *`SQ-NC-SOS` is sound and `P`-checkable, placing certified families ($u-\ell\le 1/6$) in $\mathcal{C}$ without `T4`.*
2. *`SQ-NC-SOS` decides unconditionally in $\mathcal{C}$ (witnesses in `PromiseP`):*
   - *(i) Parity Frustration-Freeness:* $\lambda_*(\frac{1}{m}\sum_{e=1}^m P_e) = 1$ vs. $\le 1 - \frac{2}{m}$ for commuting $\{P_e\}$ in $O(mn^2)$ time.
   - *(ii) `Clifford + O(\log n)` Non-Clifford ($d=1$):* Poly-size Cliffords + $t = O(\log n)$ rotations $\exp(i\theta_\tau\tilde{P}_\tau)$ or $O(1)$-qubit gates ($T, CCZ, \text{Toff}$).
   - *(iii) `Clifford + poly(n)` Commuting Rotations:* $U = C_+(\prod_{e=1}^m \exp(i\theta_e\tilde{P}_e))C_-$ ($[\tilde{P}_e,\tilde{P}_{e'}]=0$) when, in $C_*\tilde{P}_e C_*^\dagger = \sigma_e Z^{S_e}$ with $Q_0 := C_* C_+^\dagger Z_1 C_+ C_*^\dagger = \pm i^{a_0\cdot b_0}X^{a_0}Z^{b_0}$, either $|E_*| = O(\log n)$ for $E_* := \{e : a_0\cdot S_e \equiv 1 \pmod 2\}$ ($d=1$) or the hypergraph on $C_* C_-|0^n\rangle$ has $\text{tw} = O(\log n)$.

*Proof.* **(1)** $(I-Z^b)|0^n\rangle = 0 \implies \langle 0^n|s_\pm|0^n\rangle = 0$, $\langle 0^n|D_d^\dagger G_\pm D_d|0^n\rangle \ge 0$, $|\langle 0^n|E_\pm|0^n\rangle| \le 1/12$. **(2)(i)** $\lambda_*=1 \iff \bigoplus_{j\in S_e} z_j = \frac{1-\sigma_e}{2}$ is solvable over $F$. **(2)(ii)** $G_\tau^\dagger Q G_\tau = Q$ ($\omega=0$) or $\cos(2\theta_\tau)Q + \sin(2\theta_\tau)(i Q P_\tau)$ ($\omega=1$) ($\le 16$ Paulis per $O(1)$-qubit gate, dyadic error $\le 1/(24 t K)$) gives $O_e = \sum_{k=1}^K c_k Q_k$ ($K \le 16^t = n^{O(1)}$, $Q_k = (-1)^{s_k}i^{a_k\cdot b_k}X^{a_k}Z^{b_k}$). If $a_k=0^n$, $(-1)^{s_k}I - Q_k \in \mathcal{I}_0^*$. If $(a_k)_{i_0}=1$, $\{Q_k,Z_{i_0}\}=0$, so $M_k := \frac{1}{2}Q_k(I-Z_{i_0})$ obeys $M_k + M_k^\dagger = Q_k$, $M_k^\dagger M_k = \frac{1}{2}(I-Z_{i_0}) \in \mathcal{I}_0^*$. Rational $\varepsilon = \delta = \frac{1}{48\sum_j|c_j|+1}$ gives $G_{k,\pm} := \begin{pmatrix}\varepsilon+\delta & \mp 1 \\ \mp 1 & \frac{1}{\varepsilon}+\delta\end{pmatrix} \succ 0$ ($\det = \delta(\varepsilon+\frac{1}{\varepsilon}+\delta) > 0$), $(\varepsilon+\delta)I \mp Q_k = [I, M_k^\dagger]G_{k,\pm}[I; M_k] - \frac{1}{2}(\frac{1}{\varepsilon}+\delta)(I-Z_{i_0})$, and $u-\ell < 1/12$. **(2)(iii)** $e \notin E_*$ cancel in $D_Z^\dagger Q_0 D_Z = Q_0\prod_{e\in E_*}\exp(2i\theta_e\sigma_e Z^{S_e})$ ($\le 2^{|E_*|} = n^{O(1)}$ Paulis for $|E_*|=O(\log n)$); for $\text{tw}=O(\log n)$, $C_* C_-|0^n\rangle = 2^{-d_1/2}\sum_{u\in F^{d_1}} i^{L(u)}(-1)^{Q(u)}|Au\oplus b\rangle$ (`T11.1`) contracts in $2^{O(\text{tw})}n^{O(1)} = n^{O(1)}$ time (`T11.3`). $\blacksquare$

**Theorem 1.5 (Walls Against Degree-$O(1)$ `SQ-NC-SOS`) `[Proved]`.**
1. *On scrambled 3-XOR $H = C(\frac{1}{m}\sum_{e=1}^m (-1)^{b_e}Z^{S_e})C^\dagger$ ($m=\Delta n, \lambda_*(H)\le 1/6$ whp), adding inconsistent clauses yields $I=0$ unsoundness ($\lambda_*\le 1-\frac{2}{m}$ only), while degree-$2d\le c_0 n$ SOS in $\{CX_j C^\dagger, CZ_j C^\dagger\}$ admits Schoenebeck's $\tilde{\omega}(H)=1$ (`T24`; gapped `Max-E3LIN_2` is $\mathsf{NP}$-hard, `T22`).*
2. *On Thm 1.3(2)'s $n=4r$-qubit Feistel–Gold $U_+ = H_n D_{p_2}H_n D_{p_1}H_n$ ($\mu=+1$) vs. $X_1 U_+$ ($\mu=-1$), Clifford-frame expansion across $D_{p_1}$ hits $\ge 2^{n/2-2}$ Paulis ($\|\cdot\|_{P,1} \ge 2^{n/4-1}$) with zero $O(1)$-block split.*

*Proof.* **(1)** $C^\dagger(\cdot)C$ maps degree-$2d$ SOS without clause zeroes to `02` Thm 5 (`T24`). **(2)** By Thm 1.3(2). $\blacksquare$

---

## 2. Exact Axiom Usage & Needed Assumptions

- **Unconditional (`[Proved]`):** Thms 1.1–1.5 use **zero** `T4`, GRH, or `PGC+PACC` (`T8`), invoking `T1`, `T10.1`/`T10.3`, `T11.1`/`T11.3`, `T22`, `T24`, `02` Thms 4–5, and `06` Thms 1.4–1.6.

---

## 3. Exact Bottleneck / Surviving Frontier

$\text{Forr}_{\lceil n^\varepsilon\rceil}(\mathcal{D}_3)$ is `PromiseBQP`-complete ($\varepsilon>0$), while constant-$k$ compilation decays by $2^{-\Omega(m/k)}$ (Thms 1.1–1.2), making $\text{Forr}_1(\mathcal{D}_3)$ a prime **`PromiseBQP`-intermediate** candidate defeating `QDMC`, $U^3$-witnesses, and `SQ-NC-SOS` (Thms 1.3, 1.5). `SQ-NC-SOS` stalls when $\omega(\log n)$ anticommuting gates create rank-$\Omega(n)$ pencils with global Arf cancellation.

---

## 4. Red-Team Self-Check

- **Relativization (`T6`) & Padding:** $\frac{n-\kappa_V}{2}$ is padding-invariant ($n\mapsto n+p \implies \kappa_V\mapsto\kappa_V+p$); Thm 1.2(3) pads $n$ only when $k(n)=\lceil n^\varepsilon\rceil$ scales with $n$. `SQ-NC-SOS` inspects white-box tableaux.
- **Promise & Rationality:** Rational $2\times 2$ blocks $G_{k,\pm}\succ 0$ use exact $LDL^\dagger$ pivots and abstain in $(-1/3,1/3)$. Separated $\lambda_*=1$ (`P`) from gapped `Max-E3LIN_2` ($\mathsf{NP}$-hard, `T22`).
- **Python (`verify_branch09.py`):** Verified Thm 1.1 over **all** subspace tuples ($k=1,2, n=2$) and $1600$ random instances ($n=5, k=1..4$); Thm 1.3's pencil formula, $n=12$ Feistel–Gold $\Phi_1=+1$, and $n=20$ rk $\ge 4$ ($\ge 8$ for $b_A\neq 0$); and Thm 1.4's $LDL^T$ bounds and lightcone identity to $< 10^{-13}$.

---

## 5. External Theorems Cited

1. **Aaronson–Gottesman (2004) / Dehaene–De Moor (2003):** Stabilizer quadratic-phase form (`T11.1`).
2. **Aaronson–Ambainis (STOC 2015):** $k$-fold Forrelation query hierarchy (context for Thm 1.2(2)).

---

## 6. Recommended Next Dispatches

1. **`Forr_1(Deg_3)` vs. `SZK / AM ∩ coAM`:** Test if $\Phi_1^2 = 2^{-n}\sum_{a,b}(-1)^{a\cdot b}\gamma_{p_1}(a;b)\gamma_{p_2}(b;a)$ admits an `AM ∩ coAM` or $2^{o(n)}$ algorithm.
2. **Polylog-Fold `Forr_{log^c n}(Deg_3)`:** Test quasi-polynomial simulation vs. `ETH`-padded `BQP` reductions at $k = \log^c n$.
3. **Cubic Ideals in `SQ-NC-SOS`:** Add symbolic rules $D_p X_i D_p = X_i D_{D_{e_i}p}$ to certify Feistel–Gold circuits without $2^{r_p(e_i)}$ Pauli expansion.
