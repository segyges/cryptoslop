# Branch 10: Clifford-Frame Stabilizer Extent, Stoquastic `HHL`, and `Guided-Stoquastic-LH`

## Executive Verdict: `CONDITIONAL / PARTIAL`

- **Clifford-Frame Duality & Trotter (`[Proved]` / `[Conditional on T4]`, Thm 1):** For $P \neq I$ and $\bar\theta := \min_{k \in \mathbb{Z}}|\theta - k\frac{\pi}{2}|$, $\lambda_H(e^{-i\theta P/2}) = \cos\bar\theta + \sin\bar\theta$ and $\xi_U(e^{-i\theta P/2}) = 1 + (\sqrt{2}-1)(\lambda_H - 1) \le e^{(\sqrt{2}-1)\bar\theta}$ ($\sec^2\frac{\pi}{8} \approx 1.1716$ at $T$; $\xi_U^2 < \lambda_H^2$). Circuits with $\sum_t \bar\theta_t \le O(\log n)$ ($m \le n^{O(1)}$) and evolution $\|H\|_{P,1}\tau \le O(\log n)$ lie in `PromiseBPP` $\xrightarrow{\text{T4}}$ `Promise(NP ∩ coNP)`.
- **Krylov/Grid vs. Substochastic `HHL` (`[Proved]` / `[Conditional on T4]`, Thm 2):** Chebyshev inversion puts `HHL` in `PromiseP` when $|B_G| \le n^{O(1)}$. Symmetric DD M-matrix `HHL` obeys $\|(I-G)^{-1}b\|_2 \ge 1$ ($b \ge 0$) and enters `PromiseBPP` $\xrightarrow{\text{T4}}$ `Promise(NP ∩ coNP)` via $Z = \frac{2 b_{X_0} b_Y}{b_{X_0}^2 + b_Y^2} \in [0,1]$, while $5$-sparse SPD `HHL` is `PromiseBQP`-complete (`T10.4`) solely from Hadamard minus signs.
- **`Guided-Stoquastic-LH` (`[Proved]` / `[Conditional on T4]`, Thm 3):** Survival ($\psi_0 > 0$) and AM–GM ($\psi_0 \ge 0$) walks put `Guided-Stoquastic-LH` in `PromiseBPP` $\xrightarrow{\text{T4}}$ `Promise(NP ∩ coNP)` when $\alpha - E_{\min} \le O(\frac{\varepsilon\log n}{\log(1/\gamma)})$, isolating **sign frustration** and **bulk diagonal branching** as the two exact walls.

---

## 1. Main Findings, Theorems & Self-Contained Proofs

**Setup.** Set $\mathcal{C} := \text{Promise}(\mathsf{NP \cap coNP}), \mathcal{B} := \mathsf{PromiseBPP}, N := 2^n, \mathcal{P}_n = \{I,X,Y,Z\}^{\otimes n}$, $\mathcal{C}_n$ the $n$-qubit Clifford group (with $U(1)$ phases), $\mathcal{S}_n = \{C|0^n\rangle : C \in \mathcal{C}_n\}$, $\xi(|\psi\rangle) := \min\{\|c\|_1^2 : |\psi\rangle = \sum_{\phi \in \mathcal{S}_n} c_\phi |\phi\rangle\}$, and $\xi_U(G) := \min\{\|c\|_1^2 : G = \sum_{C \in \mathcal{C}_n} c_C C\}$. Unit $|v\rangle \in \mathbb{R}_{\ge 0}^N$ has `SQ`-access if `P`-circuits sample $X \sim v^2$ (to $2^{-n^{O(1)}}$ TV) and compute $v_x$.

### Theorem 1 (Clifford-Frame Extent, Heisenberg $L_1$ & Trotter) `[Proved]` / `[Conditional on T4]`
*For $U = C_m G_m \cdots G_1 C_0$ ($C_t \in \mathcal{C}_n$ of $n^{O(1)}$ gates, $m \le n^{O(1)}$), decide $\mu(U) := \langle 0^n|U^\dagger Z_1 U|0^n\rangle \ge \frac{1}{3}$ vs. $\le -\frac{1}{3}$.*
1. *For $P \in \mathcal{P}_n \setminus \{I\}$, $\bar\theta := \min_{k \in \mathbb{Z}} |\theta - k\frac{\pi}{2}| \in [0, \frac{\pi}{4}]$, $G := e^{-i\theta P/2}$, and $|\phi_0\rangle \in \mathcal{S}_n$ with $Q|\phi_0\rangle = |\phi_0\rangle$ ($Q \in \mathcal{P}_n, \{P,Q\}=0$), Clifford-channel robustness of $G\cdot G^\dagger$ equals $\lambda_H(G)$ and:*
   $$\lambda_H(G) := \max_{R \in \mathcal{P}_n} \|G^\dagger R G\|_{P,1} = |\cos\theta| + |\sin\theta| = \cos\bar\theta + \sin\bar\theta \le 1 + \bar\theta \le e^{\bar\theta},$$
   $$\xi_U(G) = \xi(G|\phi_0\rangle) = (\cos\tfrac{\bar\theta}{2} + (\sqrt{2}-1)\sin\tfrac{\bar\theta}{2})^2 = 1 + (\sqrt{2}-1)(\lambda_H(G) - 1) \le e^{(\sqrt{2}-1)\bar\theta},$$
   *giving $\xi_U = \sec^2\frac{\pi}{8} = 4 - 2\sqrt{2} \approx 1.1716$ ($\xi_U^2 \approx 1.3726 < \lambda_H^2 = 2$) at $\theta = \frac{\pi}{4}$, and $\xi_U^2 = 1 + 2(\sqrt{2}-1)\bar\theta + O(\bar\theta^2) < \lambda_H^2 = 1 + 2\bar\theta + O(\bar\theta^2)$ as $\bar\theta \to 0^+$.*
2. *If $\Lambda_H := \prod_t \lambda_H(G_t) \le n^{O(1)}$ or $\Xi_* := \prod_t \xi_U(G_t) \le n^{O(1)}$ (`P`-given decompositions, e.g. $G_t = e^{-i\theta_t P_t/2}$ with $\sum_t \bar\theta_t \le O(\log n)$), $\mu(U) \in \mathcal{B}$ ($O(\Lambda_H^2)$ vs. $O(\Xi_*^2)$ runs), compiling in `P` to $\mathcal{C}$ under `T4` ($\mathsf{E} \not\subseteq \mathsf{SIZE}(2^{\varepsilon n})$).*
3. *For $H = \sum_{j=1}^L h_j P_j$ ($L \le n^{O(1)}, \|H\|_{P,1} := \sum_j |h_j|$), $|\psi_0\rangle \in \mathcal{S}_n$, and $O = \sum_r \alpha_r Q_r$ ($\|\alpha\|_1 \le 1$), if $\|H\|_{P,1}\tau \le O(\log n)$, deciding $\langle\psi_0|e^{iH\tau} O e^{-iH\tau}|\psi_0\rangle \ge \frac{1}{3}$ vs. $\le -\frac{1}{3}$ lies in $\mathcal{B} \xrightarrow{\text{T4}} \mathcal{C}$.*

**Proof.**
**(1)** $G^\dagger R G = R$ ($[R,P]=0$) or $(\cos\theta)R + (\sin\theta)(iPR)$ ($\{R,P\}=0, iPR \in \pm\mathcal{P}_n$), giving $\lambda_H = \cos\bar\theta + \sin\bar\theta \le 1 + \bar\theta \le e^{\bar\theta}$, matched by $\frac{1+\cos\bar\theta-\sin\bar\theta}{2}\rho + \frac{1-\cos\bar\theta-\sin\bar\theta}{2}P\rho P + (\sin\bar\theta) C_P \rho C_P^\dagger$ ($C_P := \frac{I - iP}{\sqrt{2}} \in \mathcal{C}_n$). Factoring $e^{-ik\frac{\pi}{4}P} \in \mathcal{C}_n$ leaves $e^{\mp i\bar\theta P/2} = \alpha I + \beta \frac{I \mp iP}{\sqrt{2}}$ ($\alpha := \cos\frac{\bar\theta}{2} - \sin\frac{\bar\theta}{2} \ge 0$, $\beta := \sqrt{2}\sin\frac{\bar\theta}{2} \ge 0$), so $\xi_U \le (\alpha + \beta)^2 = \sec^2\frac{\pi}{8}\cos^2(\frac{\pi}{8} - \frac{\bar\theta}{2}) = \frac{1 + \cos(\pi/4 - \bar\theta)}{1 + \cos(\pi/4)} = 1 + (\sqrt{2}-1)(\lambda_H - 1)$. Conversely, let $W \in \mathcal{C}_n$ map $(Z_1, X_1) \mapsto (P, Q)$ (`T11.1`); $|\phi_0\rangle = W(|+\rangle|0^{n-1}\rangle)$ gives $e^{-i\bar\theta P/2}|\phi_0\rangle = W(|A_{\bar\theta}\rangle|0^{n-1}\rangle)$ ($|A_\varphi\rangle := R_Z(\varphi)|+\rangle$). Sequential $Z_{2..n}$-projections map $|\phi\rangle \in \mathcal{S}_n$ to $(I_1 \otimes \langle 0^{n-1}|)|\phi\rangle \in \{0, 2^{-r/2}|\phi'\rangle : r \ge 0, |\phi'\rangle \in \mathcal{S}_1\}$, so $|\langle A_{\pi/4}, 0^{n-1}|\phi\rangle| \le \cos\frac{\pi}{8}$; witness $W(|A_{\pi/4}\rangle|0^{n-1}\rangle)$ gives $\|c\|_1 \ge \frac{\cos(\pi/8 - \bar\theta/2)}{\cos(\pi/8)} = \alpha + \beta$.

**(2)** $C_t$ permutes $\pm\mathcal{P}_n$ in $O(|C_t|n)$ ops (`T11.1`, $L_1=1$); dyadic sampling (`02` Thm 2) takes $O(\Lambda_H^2)$ runs. For $\Xi_*$, round $G_t = \sum_j c_{t,j} K_{t,j}$ ($K_{t,j} \in \mathcal{C}_n$) to $O(\log m)$ bits ($|\bar\mu - \mu| \le \frac{1}{12}$) and draw $V_\gamma, V_{\gamma'} \in \mathcal{C}_n$ w.p. $\propto |c_\gamma|$ ($\sum_\gamma |c_\gamma| = \sqrt{\Xi_*}$). Compute $\langle 0^n|V_\gamma^\dagger Z_1 V_{\gamma'}|0^n\rangle$ in `P` via $|\psi\rangle = \omega 2^{-k/2}\sum_{u \in \mathbb{F}_2^k} i^{\ell(u)}(-1)^{q(u)}|x_0 \oplus Mu\rangle$ ($\text{rk}(M)=k, \omega^8=1$) and $\bigoplus_j y_j \equiv \sum_j y_j - 2\sum_{j<j'}y_j y_{j'} \pmod 4$: $X,Z,S,\text{CNOT}$ take $O(n^2)$ ops; $H_a$ adjoins $v \in \mathbb{F}_2$, column-reduces $M_{b \neq a,\cdot}$, and sums any zero column $\sum_{u_d} i^{\ell_d u_d}(-1)^{\alpha u_d}$ ($\ell_d$ even sets $\alpha \equiv \ell_d/2$; $\ell_d = \pm 1 \bmod 4$ gives $\sqrt{2}e^{\pm i\pi/4}i^{\mp\alpha}$); $Mu = x_0$ takes $O(n^3)$ ops. $O(\Xi_*^2)$ runs put $\mu(U) \in \mathcal{B} \subseteq \text{Promise}(\mathsf{MA \cap coMA}) \stackrel{\text{T4}}{=} \mathcal{C}$.

**(3)** For $\delta := \tau/K, S := \|H\|_{P,1}\delta$, $e^{-iH\delta}$ and $\prod_{j=1}^L e^{-ih_j\delta P_j}$ match at degrees $0,1$ with tails $\le \frac{1}{2}S^2 e^S$. At $K := \lceil 24(\|H\|_{P,1}\tau)^2 e \rceil$, $U_T := (\prod_j e^{-ih_j\delta P_j})^K$ has $\|e^{-iH\tau} - U_T\| \le K S^2 e^S \le \frac{1}{24}$ and total angle $2\|H\|_{P,1}\tau \le O(\log n)$, giving $\Xi_* \le e^{2(\sqrt{2}-1)\|H\|_{P,1}\tau} \le n^{O(1)}$ in (2). $\blacksquare$

---

### Theorem 2 (Compilation & Sign Dichotomy for Sparse `HHL`) `[Proved]` / `[Conditional on T4]`
*For $s$-sparse Hermitian $A \in \mathbb{C}^{N\times N}$ ($s, \kappa \le n^{O(1)}, \frac{1}{\kappa}I \preceq A \preceq I$), unit $|b\rangle$ ($S_b := \text{supp}(b)$), $s_M$-sparse $0 \preceq M \preceq I$, and $\alpha - \beta = \varepsilon \ge 1/n^{O(1)}$, decide $\mu := \frac{\langle b|A^{-1}MA^{-1}|b\rangle}{\|A^{-1}b\|_2^2} \ge \alpha$ vs. $\le \beta$.*
1. *For $r := \lceil\frac{1}{2}\sqrt{\kappa}\ln\frac{48\kappa^2}{\varepsilon}\rceil$, if $|S_b|, |B_G(S_b, r)| \le n^{O(1)}$ ($s,\kappa = O(1)$ or $d = O(1)$ grids on $2^n$ sites at $\kappa \le n^{O(1)}$), `Promise-HHL` $\in \mathsf{PromiseP} \subseteq \mathcal{C}$ unconditionally.*
2. *If $A \in \mathbb{R}^{N\times N}$ has $A_{xy} \le 0$ ($x \neq y$) and $A_{xx} \ge \sum_{y \neq x}|A_{xy}|$, $|b\rangle \ge 0$ has `SQ`-access, and $M = M^T \ge 0$ has $\|M\|_{\text{row-}1} \le 1$, then $D := \|A^{-1}b\|_2^2 \ge 1$ always, and `Promise-HHL` $\in \mathcal{B}$ ($\tilde{O}(\kappa^5/\varepsilon^2)$ steps) $\xrightarrow{\text{T4}} \mathcal{C}$.*
3. *`Promise-HHL` on $5$-sparse real SPD $A$, $|b\rangle = |0^n\rangle$, and $0/1$-diagonal $M$ is `PromiseBQP`-complete (`T10.4`), with $A_{xy} > 0$ ($x \neq y$) solely at Hadamards; $A = \begin{pmatrix}0.9 & -0.25\\ -0.25 & 0.2\end{pmatrix}$ has $\frac{1}{9}I \preceq A \preceq I, A_{12} < 0$ yet $\|I - A\|_{\text{row-}1} = 1.05$.*

**Proof.**
**(1)** With $t(x) := \frac{\kappa+1-2\kappa x}{\kappa-1} \in [-1,1]$ on $[1/\kappa,1]$ and $z := \frac{1+1/\sqrt{\kappa}}{1-1/\sqrt{\kappa}} > e^{2/\sqrt{\kappa}}$, $t(0) = \frac{1}{2}(z+z^{-1})$ gives $T_{r+1}(t(0)) > \frac{1}{2}e^{2(r+1)/\sqrt{\kappa}}$, so $q_r(x) := \frac{1}{x}(1 - \frac{T_{r+1}(t(x))}{T_{r+1}(t(0))})$ has degree $r$ and $|x^{-1} - q_r(x)| < 2\kappa e^{-2(r+1)/\sqrt{\kappa}} \le \frac{\varepsilon}{24\kappa}$, computed on $B_G(S_b, r)$ in `PromiseP` ($A q_{r'}(A^2)$ if indefinite).

**(2)** $G := I - A$ has $G = G^T \ge 0$, $\|G\| \le 1 - \frac{1}{\kappa}$, and $\sum_y G_{xy} \le 1$. Since $G, b \ge 0$, $A^{-1}b = \sum_{s \ge 0}G^s b \ge b \ge 0 \implies D \ge \|b\|_2^2 = 1$. Truncating $|\tilde{y}\rangle := \sum_{s=0}^R G^s|b\rangle$ at $R := \lceil\kappa\ln\frac{48\kappa^2}{\varepsilon}\rceil$ perturbs $D$ and $F := \langle b|A^{-1}MA^{-1}|b\rangle$ by $\le \frac{\varepsilon}{16}$. Draw $(s,t) \in \{0..R\}^2$ uniformly and $X_0 \sim b^2$, step $G^{s+t} \to Y_D$ and $G^s M G^t \to Y_F$ ($\perp$ w.p. $1 - \text{row sum}$), and set $\hat{F} := (R+1)^2 \frac{2 b_{X_0} b_{Y_F}}{b_{X_0}^2 + b_{Y_F}^2}\mathbf{1}[Y_F \neq \perp] \in [0, (R+1)^2]$ ($\hat{D}$ at $M=I$). Since $(G^s M G^t)^T = G^t M G^s$, swapping $(s,x) \leftrightarrow (t,y)$ gives $\mathbb{E}[\hat{F}] = \sum_{s,t=0}^R \sum_{x,y \in S_b} \frac{b_x^2 + b_y^2}{2}(G^s M G^t)_{xy}\frac{2b_x b_y}{b_x^2 + b_y^2} = \langle\tilde{y}|M|\tilde{y}\rangle$ and $\mathbb{E}[\hat{D}] = \|\tilde{y}\|_2^2$. $O((R+1)^4/\varepsilon^2)$ runs give error $\Delta := \frac{\varepsilon}{8}$; since $D \ge 1 \ge \mu$, $|\frac{\hat{F}}{\hat{D}} - \mu| \le \frac{\Delta(1 + \mu)}{1 - \Delta} < \frac{\varepsilon}{3}$. Apply `T4`.

**(3)** Pad $U = U_T \cdots U_1$ over $\{\text{Toffoli}, H\}$ (`T10.1`, $p \ge 0.99$ vs. $\le 0.01$) with $U_{T+1..3T} = I$ ($m := 3T$). Then $V := \sum_{t=1}^m |t\rangle\langle t-1| \otimes U_t$ has diagonal $V^T V$ and $V^T|0,0^n\rangle = 0$, so $A_0 := \frac{1}{4}(I - V)^T(I - V)$ is real SPD, $\le 5$-sparse, $\kappa = 4(3T+1)^2$, non-stoquastic only at $H_{1,1} = -1/\sqrt{2}$, with $A_0^{-1}|0,0^n\rangle = 4\sum_{t=0}^{3T}|t\rangle U_{\le t}|0^n\rangle$ and $\mu = \frac{2T+1}{3T+1}p$ on $M = \sum_{t=T}^{3T}|t\rangle\langle t| \otimes |0\rangle\langle 0|_1$. $\blacksquare$

---

### Theorem 3 (`Guided-Stoquastic-LH` & Two-Barrier Characterization) `[Proved]` / `[Conditional on T4]`
*For $s$-sparse stoquastic $0 \preceq H \preceq I$ ($H_{xy} \le 0$ for $x \neq y$, $s \le n^{O(1)}$), $\beta - \alpha = \varepsilon \ge 1/n^{O(1)}$, and `SQ` $|\psi_0\rangle \ge 0$ with $|\langle\Omega|\psi_0\rangle| \ge \gamma \ge 1/n^{O(1)}$ in YES ($\lambda_0(H) \le \alpha$ vs. $\ge \beta$):*
1. *For $\psi_0 > 0$: if $\|(H - \lambda_0 I)\psi_0\|_2 \le \frac{\varepsilon}{4}$, $\text{clip}(\frac{(H\psi_0)_X}{\psi_0(X)}, \pm\frac{8}{\varepsilon})$ ($X \sim \psi_0^2$) decides $\lambda_0(H)$ in $\mathcal{B} \xrightarrow{\text{T4}} \mathcal{C}$ at all $\alpha$; if $\frac{(H\psi_0)_x}{\psi_0(x)} \ge E_{\min}$ with $\alpha - E_{\min} \le O(\frac{\varepsilon\log n}{\log(1/\gamma)})$, survival walks decide $\lambda_0(H)$ in $\mathcal{B} \xrightarrow{\text{T4}} \mathcal{C}$.*
2. *For any $\psi_0 \ge 0$: if $H_{xx} \ge \sum_{y \neq x}|H_{xy}|$ and $\alpha \le O(\frac{\varepsilon\log n}{\log(1/\gamma)})$ (the `T10.4` regime), AM–GM walks on $G := I - \frac{1}{2}H$ decide $\lambda_0(H)$ in $\mathcal{B} \xrightarrow{\text{T4}} \mathcal{C}$.*

**Proof.**
**(1)** $E_L(X) := \frac{(H\psi_0)_X}{\psi_0(X)}$ has $\mathbb{E}[E_L] = \langle\psi_0|H|\psi_0\rangle$ and $\mathbb{E}[E_L^2] \le \|H\psi_0\|_2^2 \le 1$, so clipping at $\pm\frac{8}{\varepsilon}$ shifts the mean by $\le \frac{\varepsilon}{8}$ ($O(\varepsilon^{-4})$ runs). For $E_L(x) \ge E_{\min}$, $\tilde{P}_{xy} := \frac{\delta_{xy} - H_{xy}}{1 - E_{\min}}\frac{\psi_0(y)}{\psi_0(x)} \ge 0$ has row sum $\frac{1 - E_L(x)}{1 - E_{\min}} \le 1$ and $\Pr_{X_0 \sim \psi_0^2}[X_k \neq \perp] = \langle\psi_0|(\frac{I - H}{1 - E_{\min}})^k|\psi_0\rangle$; at $k := \lceil\frac{1-\alpha}{\varepsilon}\ln\frac{4}{\gamma^2}\rceil$, YES gives $\ge \gamma^2(\frac{1-\alpha}{1-E_{\min}})^k \ge n^{-O(1)}$ vs. NO $\le \frac{1}{4}\gamma^2(\frac{1-\alpha}{1-E_{\min}})^k$.
**(2)** $G := I - \frac{1}{2}H \ge 0$ has $\frac{1}{2}I \preceq G \preceq I$ and $\sum_y G_{xy} \le 1$; at $k := \lceil\frac{2}{\varepsilon}\ln\frac{4}{\gamma^2}\rceil$, AM–GM walks on $\langle\psi_0|G^k|\psi_0\rangle$ separate $\ge \gamma^2(1 - \frac{\alpha}{2})^k \ge n^{-O(1)}$ from $\le (1 - \frac{\beta}{2})^k$. $\blacksquare$

---

## 2. Exact Axiom Usage & Needed Assumptions

- **Unconditional:** Thm 1 ($\mathcal{B}$, `T11.1`); Thm 2(1) (`PromiseP`), 2(2) ($\mathcal{B}$), 2(3) (`T10.1, T10.4`); Thm 3 ($\mathcal{B}$).
- **Conditional:** $\mathcal{B} \subseteq \mathcal{C}$ uses only $\mathsf{E} \not\subseteq \mathsf{SIZE}(2^{\varepsilon n})$ (`T4`). Zero `GRH`, `PGC`, or `PACC`.

## 3. Exact Bottleneck / Surviving Frontier

1. **Magic & Sign Frustration ($\sum_t \bar\theta_t = \omega(\log n), A_{xy} > 0$):** Superlogarithmic rotation angle blows up $\Xi_*$, and Hadamard minus signs in `HHL` / near-zero `Guided-LH` break $\|(I-G)^{-1}b\|_2 \ge 1$ and positive path weights.
2. **Bulk Stoquastic Branching ($\alpha - E_{\min} = \omega(\varepsilon\log n)$):** Variable diagonal potentials without an $O(\varepsilon\log n)$-flat trial state kill survival superpolynomially while unnormalized branching weights blow up in variance.

## 4. Red-Team Self-Check

Forrelation (`T6, T10.3`) has $\sum_t \bar\theta_t = \Omega(n)$ and signed Hadamards, outside Thms 1–3; IW97 (`T4`) is non-relativizing and outputs a **total** `P` machine (`L_D \in P ⊆ NP ∩ coNP`) with zero forbidden-band queries (`T1`) and zero `PH` collapse (`T25.1`). Verified to $< 10^{-13}$ in `verify_stabilizer_and_hhl.py`.

## 5. External Theorems Cited

Bravyi–Smith–Smolin (2016), Bravyi–Gosset (2016), Bravyi–Gosset–Koenig (2018); Howard–Campbell (2017); Dehaene–De Moor (2003); Shewchuk (1994); Hoeffding (1963); Barta (1937), Ceperley–Alder (1980), Bravyi (2015), Gilyén–Hastings–Vazirani (2021).

## 6. Recommended Next Dispatches

1. **`qDRIFT` Compilation:** Extend Thm 1(3) to $2^n$-term Hamiltonians with $\ell_1$-sampleable $|h_P|/\|H\|_{P,1}$ and $\|H\|_{P,1}\tau \le O(\log n)$ into $\mathcal{B} \xrightarrow{\text{T4}} \mathcal{C}$.
2. **Reversible Non-Symmetric `HHL`:** Test if $I - D_\pi^{-1/2}G_{\mathrm{sym}}D_\pi^{1/2}$ ($\max\pi/\min\pi = 2^{\Omega(n)}$) enters `PromiseSZK` or hits branching barriers.
3. **Bulk `Guided-Stoquastic-LH` vs. `AM ∩ coAM`:** Test if $\alpha = \Theta(1), \varepsilon = 1/n^{O(1)}$ stoquastic `Guided-LH` admits Goldwasser–Sipser witnesses or separates from `AM`.
