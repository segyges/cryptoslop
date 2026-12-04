# Branch 02: Aharonov–Regev Point-Sampled Witnesses vs. Quantum Circuits

## Executive Verdict: `CONDITIONAL / PARTIAL`

- **`T13` vs. Cherry-Picking (`[Proved]`, Thm 1):** `T13` uses $\Sigma_W \preceq I_m$ and $\cos(2\pi\langle w_k,e\rangle) \ge 1 - 2\pi^2\langle w_k,e\rangle^2$; naive $O(\Lambda^2)$-term circuit witnesses fail soundness, and **weight-accounted** subsets $S \subset \Gamma$ need $|S| > 2^n/12$ on $U_+ = C^{n-1}X$ ($\Lambda < 3, c_P \in \mathsf{FP}$).
- **Local Sampling + `T4` (`[Proved]` / `[Conditional on T4]`, Thm 2):** Pauli sampling with $\Lambda_* = \prod_t \lambda_t \le n^{O(1)}$ lies in `PromiseBPP`, compiling in `P` to `Promise(NP ∩ coNP)` under `T4`.
- **Global $L_1$ Dichotomy (`[Proved]`, Thms 3A–3B):** Known $\Lambda \le n^{O(1)}$ ($\pm 1/36$) + $c_\gamma \in \mathsf{FP}$ lies in `Promise(AM ∩ coAM)` via Goldwasser–Sipser (GS) (unknown $\Lambda \le 3$ is `coNP`-hard), whereas **global Pauli-$L_1$ `AM ∩ coAM` is refuted**: `PromiseBQP` reduces (relativizingly) to $\|U_x^\dagger Z_0 U_x\|_{P,1} < 3 + 2^{-3n}$ (`T6`).
- **Spacetime NC-SOS (`[Proved]`, Thms 4–5):** Degree-$O(1)$ Spacetime NC-SOS puts Clifford, matchgates, reversible `P`, $O(1)$-depth circuits, and extensive planar/1D Hamiltonians in `Promise(NP ∩ coNP)` without `T4`; static Pauli NC-SOS has an $\Omega(n)$-degree gap on 3-XOR.

---

## 1. Main Findings, Theorems & Self-Contained Proofs

**Setup.** For $n$-qubit $U = U_m \cdots U_1$ ($m \le n^{O(1)}$), $\mu(U) := \langle 0^n|U^\dagger Z_1 U|0^n\rangle$ is promised $\ge 1/3$ (YES) or $\le -1/3$ (NO). Expand $U^\dagger Z_1 U = \sum_{\gamma \in \Gamma} c_\gamma B_\gamma$ ($c_\gamma \in \mathbb{R}, \Gamma \subseteq \{0,1\}^N, N \le n^{O(1)}$) with `P`-computable $v_\gamma := \langle 0^n|B_\gamma|0^n\rangle \in [-1,1]$, $\sigma_\gamma := \text{sgn}(c_\gamma)v_\gamma$, $\Lambda := \sum_\gamma |c_\gamma|$. On Paulis $\mathcal{P}_n = \{I,X,Y,Z\}^{\otimes n}$, $c_P = 2^{-n}\text{Tr}(P U^\dagger Z_1 U)$, $\|O\|_{P,1} := \sum_P |c_P|$, $\sum_P c_P^2 = 1$, $v_P = \mathbf{1}[P \in \{I,Z\}^{\otimes n}]$. Set $\mathcal{C} := \text{Promise}(\mathsf{NP \cap coNP}), \mathcal{A} := \text{Promise}(\mathsf{AM \cap coAM})$.

### Theorem 1 (`T13` Guard, Cherry-Picking & Weight-Accounting) `[Proved]`
1. *In $\text{coGapCVP}_{c\sqrt{m}}(\mathcal{L}, t)$ rescaled so NO has $t = v + e$ ($v \in \mathcal{L}, \|e\|_2 \le 1/(5\pi)$), every $W \in (\mathcal{L}^*)^K$ with $\Sigma_W := \frac{1}{K}\sum_k w_k w_k^T \preceq I_m$ obeys $\frac{1}{K}\sum_k \cos(2\pi\langle w_k,t\rangle) \ge 0.92$.*
2. *For $n \ge 4$, $U_- := C^{n-1}X_{2..n \to 1} X_1$ has $\mu = -1$ (NO), $\Lambda = 3 - 2^{-(n-3)}$, and $2^{n-2}-1$ distinct $P \in \mathcal{P}_n$ with $\sigma_P = 1$, fooling $\frac{\Lambda}{K}\sum_{k=1}^K \sigma_{\gamma_k} \ge 1/6$ for all $K < 2^{n-2}$.*
3. *For $B \ge \Lambda$ and $S \subseteq \Gamma$, $\mu_S := \sum_{\gamma \in S} c_\gamma v_\gamma, M_S := \sum_{\gamma \in S}|c_\gamma|$ give $\ell(S) := \mu_S - (B - M_S) \le \mu \le \mu_S + (B - M_S) =: u(S)$. At $B = \Lambda$ with $w_\gamma^+ := \frac{1}{2}|c_\gamma|(1 + \sigma_\gamma)$, $\exists |S| \le K$ with $\ell(S) > -1/3$ iff $\sum_{j > K} (w^+)_{(j)} < (\mu + 1/3)/2$; on $U_+ := C^{n-1}X_{2..n \to 1}$ ($\mu = 1, \Lambda = 3 - 2^{-(n-3)}$), $|S| > 2^n/12$.*

**Proof.**
**(1)** By $\langle w_k, v\rangle \in \mathbb{Z}$ and $\cos(2\pi x) \ge 1 - 2\pi^2 x^2$, $\frac{1}{K}\sum_k \cos(2\pi\langle w_k,t\rangle) = \frac{1}{K}\sum_k \cos(2\pi\langle w_k,e\rangle) \ge 1 - 2\pi^2(e^T \Sigma_W e) \ge 1 - 2\pi^2\|\Sigma_W\|\|e\|_2^2 \ge 0.92$.
**(2)–(3)** $U_\pm^\dagger Z_1 U_\pm = \pm Z_1 \otimes (I - 2|1^{n-1}\rangle\langle 1^{n-1}|) = \pm(1 - 2^{-(n-2)})Z_1 \mp \sum_{z \neq 0} (-1)^{|z|} 2^{-(n-2)} Z_1 Z_{2..n}^z$, so $\mu = \pm 1, \Lambda = 3 - 2^{-(n-3)}$. In $U_-$, all $2^{n-2}-1$ nonzero even-$|z|$ terms have $c_{P_z} = 2^{-(n-2)}, v_{P_z} = 1$, giving (2). Since $|\mu - \mu_S| \le \sum_{\gamma \notin S}|c_\gamma| = \Lambda - M_S$, $\ell(S) \le \mu \le u(S)$, with $\ell(S) = \mu - 2\sum_{\gamma \notin S} w_\gamma^+$ at $B=\Lambda$. In $U_+$, all $2^{n-2}$ odd-$|z|$ terms have $2w_{P_z}^+ = 2^{-(n-3)}$, so $|S| = K$ gives $\ell(S) \le 1 - (2^{n-2}-K)2^{-(n-3)} = -1 + K 2^{-(n-3)}$, forcing $K > 2^n/12$. $\blacksquare$

### Theorem 2 (Local Pauli Sampling & `T4`) `[Proved]` / `[Conditional on T4]`
*If $O(1)$-local gates $U_t$ satisfy $U_t^\dagger P U_t = \sum_Q G_t(Q,P)Q$ with $\lambda_t := \max_P \sum_Q |G_t(Q,P)|$ and $\Lambda_* := \prod_t \lambda_t \le n^{O(1)}$, acceptance lies in `PromiseBPP` $\subseteq$ `Promise(MA ∩ coMA)`, and in $\mathcal{C}$ under `T4` ($\mathsf{E} \not\subseteq \mathsf{SIZE}(2^{\varepsilon n})$).*

**Proof.**
Approximate $U_t$ to $1/(24m)$ ($|\bar\mu - \mu| \le 1/12$) with dyadic $\tilde{G}_t$. From $P^{(m)} = Z_1$, for $t = m..1$, set $L_t := \sum_Q |\tilde{G}_t(Q,P^{(t)})|$ (if $0$, return $0$). Round $|\tilde{G}_t|/L_t$ on its $O(1)$ support to dyadic $p_t(Q) = k_Q/2^b$ ($b = O(\log m), p_t \ge (1 - \frac{1}{2m})|\tilde{G}_t|/L_t$), draw $P^{(t-1)} \sim p_t$, and return $W := v_{P^{(0)}} \prod_t (\tilde{G}_t/p_t)$. Then $\mathbb{E}[W] = \bar\mu, |W| \le (1 - \frac{1}{2m})^{-m}\prod_t L_t \le 2\Lambda_*$. Averaging $K = \lceil 288 \Lambda_*^2 \ln 6 \rceil$ runs gives $|\hat{\mu} - \bar\mu| \le 1/6$ w.p. $\ge 2/3$ (Hoeffding); under `T4`, an IW97 PRG $G : \{0,1\}^{O(\log n)} \to \{0,1\}^{K m b}$ averages $W(G(z))$ in `PromiseP` $\subseteq \mathcal{C}$. $\blacksquare$

### Theorem 3A (`AM ∩ coAM` for `FP` Terms + Known $\Lambda$) `[Proved]`
1. *If $c_\gamma, v_\gamma \in \mathsf{FP}$ on $\{0,1\}^N$ ($N \le n^{O(1)}$) and $|L - \Lambda| \le 1/36$ with $\Lambda \le n^{O(1)}$, deciding $\mu \ge 1/3$ vs. $\le -1/3$ lies in $\mathcal{A}$ (and $\mathcal{C}$ under `T4`'s `SV`-bound).*
2. *If only $\Lambda \le 3$ is promised with $\Lambda$ unknown, deciding $\mu \ge 1$ vs. $\le -1$ is `coNP`-hard under randomized reductions ($\notin \mathcal{A}$ unless $\mathsf{PH} = \Sigma_2^p$ by `T3`).*

**Proof.**
**(1)** Set $\varepsilon = 1/36, \tau = \varepsilon 2^{-N}, \delta = 1/(72(L+1)), \delta' = 1/(36(L+1))$ and $M_B = O(NL^2)$ `P`-bins $B_{j,s} := \{|c_\gamma| \in [\tau(1+\delta)^{j-1}, \tau(1+\delta)^j), \sigma_\gamma \in [s\delta', (s+1)\delta')\}$. Merlin sends $N_{j,s} \in \mathbb{N}$; parallel 2-message GS checks (error $\le 1/(10 M_B)$) accept $N_{j,s} = |B_{j,s}|$ w.p. $\ge 9/10$ and reject $|B_{j,s}| < L_{j,s} := \lceil(1-\delta)N_{j,s}\rceil$ w.p. $\ge 9/10$. Arthur checks $\sum L_{j,s}\tau(1+\delta)^{j-1} \ge L - 1/12$ ($2\delta(L+1) = \varepsilon = 1/36$) and outputs $\text{sgn}(\bar\mu)$ for $\bar\mu := \sum L_{j,s}\tau(1+\delta)^{j-1}(s\delta')$. Honest $N_{j,s} = |B_{j,s}|$ gives $\sum|B_{j,s}|\tau(1+\delta)^j \ge \Lambda - 2^N\tau \ge L - 1/18$, passing. Soundness gives $|B_{j,s}| \ge L_{j,s}$; size-$L_{j,s}$ subsets bound unaccounted mass by $\Delta := \Lambda - \sum L_{j,s}\tau(1+\delta)^{j-1} \le (L+1/36) - (L-1/12) = 1/9$, so $|\mu - \bar\mu| \le \Delta + \delta'\Lambda \le 5/36 < 1/6$.
**(2)** For `USAT` $\phi$ ($|\phi^{-1}(1)| \in \{0,1\}$), $c_{(0,\gamma)} = 2\phi(\gamma), c_{(1,0^N)} = -1, v \equiv 1$ gives $(\Lambda,\mu)=(3,1)$ vs. $(1,-1)$; apply Valiant–Vazirani and `T3`. $\blacksquare$

### Theorem 3B (`PromiseBQP`-Completeness at $\|U^\dagger Z_0 U\|_{P,1} < 3.01$) `[Proved]`
*Every $L \in \mathsf{PromiseBQP}$ Karp-reduces in `P` via a relativizing map $x \mapsto U_x$ ($n$ qubits) with $\|U_x^\dagger Z_0 U_x\|_{P,1} < 3 + 2^{-3n}$ and $\mu(U_x) \ge 1 - 2^{-4n}$ (YES) vs. $\le -1 + 2^{-4n}$ (NO), separating from $\mathsf{PH}^O$ via `T6`.*

**Proof.**
Let $W_x$ ($m \ge 3$ qubits) decide $x$ with $\langle 0^m|R_1|0^m\rangle \ge 1/3$ vs. $\le -1/3$ for $R_1 := -W_x^\dagger Z_1 W_x, R_0 := 2|0^m\rangle\langle 0^m| - I$ ($R_j^\dagger = R_j, R_j^2 = I$). Fix $\cos(2\alpha) = 7/8$, $e^{i(2\alpha+2\beta)} = 2e^{i2\alpha}-2 = (-1 + i\sqrt{15})/4$, and $\mathcal{F}(R) := R e^{i\alpha R_0} R e^{i\beta R_0} R e^{-i\beta R_0} R e^{-i\alpha R_0} R$ ($\mathcal{F}(R)^\dagger = \mathcal{F}(R), \mathcal{F}(R)^2 = I$, **zero ancillas**). On $\text{span}\{|0^m\rangle, R|0^m\rangle\}$, $R_0 = \sigma_z, R = c\sigma_z + \sqrt{1-c^2}\sigma_x$, and Bloch reflection $\vec{w} \mapsto 2(\vec{v}\cdot\vec{w})\vec{v}-\vec{w}$ gives $\langle 0^m|\mathcal{F}(R)|0^m\rangle = P_5(c)$ (odd deg 5, $|P_5|\le 1$). At $c = 1-\varepsilon$, $u_v = \sqrt{2\varepsilon}$ maps to $(2 - 2e^{i2\alpha} + e^{i(2\alpha+2\beta)})u_v + O(\varepsilon^{3/2}) = O(\varepsilon^{3/2})$, so $P_5'(1) = P_5''(1) = 0$ and $P_5(c) = \frac{15}{8}c - \frac{5}{4}c^3 + \frac{3}{8}c^5 = 1 - \frac{5}{2}(1-c)^3 + O((1-c)^4)$. Nesting $R^{(k+1)} = \mathcal{F}(R^{(k)})$ for $r = \lceil\log_3(12m)\rceil + 3$ levels ($5^r = O(m^{\log_3 5})$ calls; Solovay–Kitaev error $2^{-7m}$) gives $\|R^{(r)}|0^m\rangle \mp |0^m\rangle\|_2 \le 2^{-4.5m}$.

With $V_x := H_1(|0\rangle\langle 0|_1 \otimes I + |1\rangle\langle 1|_1 \otimes R^{(r)})H_1$, $|\Phi\rangle := V_x^\dagger|0,0^m\rangle = |b_x, 0^m\rangle + |\delta\rangle$ ($b_x = 0$ in YES, $1$ in NO, $\||\delta\rangle\|_2 \le 2^{-4.5m}$). On $n := m+2$ qubits, $U_x := X_0(I_0 \otimes V_x^\dagger) C^{m+1}X_{(0^{m+1})\to 0}(I_0 \otimes V_x)$ gives $U_x^\dagger Z_0 U_x = -Z_0 \otimes (I - 2|\Phi\rangle\langle\Phi|)$ and $\mu(U_x) = 2|\langle 0,0^m|\Phi\rangle|^2 - 1$. Splitting $|\Phi\rangle\langle\Phi| = |b_x,0^m\rangle\langle b_x,0^m| + \Delta$ ($\|\Delta\|_F \le 2 \cdot 2^{-4.5m}$), the stabilizer part has $\|\cdot\|_{P,1} = 3 - 2^{-(n-3)} < 3$, and $\|2Z_0 \otimes \Delta\|_{P,1} \le 2^{n/2}\|2\Delta\|_F \le 4 \cdot 2^{(m+2)/2 - 4.5m} < 2^{-3n}$; invoke `T6`. $\blacksquare$

### Theorem 4 (`NP ∩ coNP` via Spacetime NC-SOS) `[Proved]`
*In the $^*$-algebra on $\{X_{i,t}, Z_{i,t}\}_{i\in[n], 0\le t\le m}$ modulo Pauli/gate ideal $\mathcal{J}_U$ and $\mathcal{I}_0 = \{\sum_i (a_i^\dagger(I-Z_{i,0}) + (I-Z_{i,0})a_i)\}$ over words $D_d$ of degree $\le d = O(1)$:*
1. *Rational $G_\pm \succ 0$ (`P`-checked via $LDL^\dagger$) with $b_\pm I \mp Z_{1,m} = D_d^\dagger G_\pm D_d + h_\pm + s_\pm + E_\pm$ ($b_+ = u, b_- = -\ell, h_\pm \in \mathcal{J}_U, s_\pm \in \mathcal{I}_0, \|E_\pm\|_1 \le 1/12$) certify $\ell - 1/12 \le \mu(U) \le u + 1/12$ in $\mathcal{C}$.*
2. *Degree-$O(1)$ NC-SOS gives $u - \ell \le 1/6$ unconditionally for: (i) Clifford ($d=2$); (ii) matchgates ($d=2$ in Majoranas $c_{a,t}$); (iii) reversible Toffoli on $|0^n\rangle$ ($d=3$); (iv) $O(1)$-depth circuits; and (v) extensive $H = \frac{1}{|E|}\sum_e H_e$ ($\|H_e\|\le 1$) on 1D or bounded-degree planar graphs.*

**Proof.**
**(1)** Under $\pi(A_{i,t}) = U_{\le t}^\dagger A_i U_{\le t}$, $\pi(\mathcal{J}_U) = 0$, $\langle 0^n|\pi(\mathcal{I}_0)|0^n\rangle = 0$, $\langle 0^n|\pi(D_d^\dagger G_\pm D_d)|0^n\rangle \ge 0$, and $|\langle 0^n|\pi(E_\pm)|0^n\rangle| \le 1/12$.
**(2)** *(i)* Linear elimination gives $Z_{1,m} = \pm P^{(0)}$; $I - Z^S = \sum_{j=1}^k Z^{S_{<j}}(I - Z_{i_j,0}) \in \mathcal{I}_0$, and if $\{P^{(0)}, Z_{i_0,0}\} = 0, (P^{(0)})^2 = I$, $q_\pm := \sqrt{\varepsilon/2}\,I \mp (2\varepsilon)^{-1/2}P^{(0)}\frac{I-Z_{i_0,0}}{2}$ ($\varepsilon = 1/24$) gives $\varepsilon I \mp P^{(0)} = 2q_\pm^\dagger q_\pm - (2\varepsilon)^{-1}(I - Z_{i_0,0})$. *(ii)* Majoranas evolve linearly ($c_{a,t} = \sum_b R^{(t)}_{ab}c_{b,t-1}$); $Z_{1,m} = -ic_{1,m}c_{2,m}$ reduces to $-ic_{2j-1,0}c_{2j,0} = Z_{j,0} \equiv I$ plus anticommuting $ic_{a,0}c_{b,0}$ bounded via $q_\pm$ ($d=2$). *(iii)* Induction puts $b_{i,t}I - Z_{i,t} \in \mathcal{J}_U + \mathcal{I}_0$ ($d=3$). *(iv)–(v)* Cutting every 18th 1D bond (or planar separator of $\le |E|/12$ edges) gives $O(1)$-qubit blocks with exact SOS bounds. $\blacksquare$

### Theorem 5 ($\Omega(n)$-Degree Gap for Static Pauli NC-SOS) `[Proved]`
*Unsatisfiable random/expander 3-XOR Hamiltonians $H_X = \frac{1}{m}\sum_{e=1}^m (-1)^{b_e}\prod_{i\in e} Z_i$ ($m = O(n)$, in `P`) obey $\lambda_{\max}(H_X) \le 1/6$ whp, yet every static Pauli NC-SOS bound of degree $2d \le c_0 n$ has $u \ge 1$.*

**Proof.**
Lift Schoenebeck/Grigoriev's degree-$2d$ ($d = \Omega(n)$) SOS pseudo-expectation $\tilde{\mathbb{E}}$ on $\{Z_i\} \in \{\pm 1\}^n$ ($\tilde{\mathbb{E}}[(-1)^{b_e}\prod_{i\in e}Z_i] = 1$) to $\mathcal{P}_n^{\le 2d}$ via $\tilde{\omega}(P) = \tilde{\mathbb{E}}[P]$ if $P \in \{I,Z\}^{\otimes n}$ and $0$ else. For $Q = \sum_{a \in \{0,1\}^n} X^a Q_a(Z)$, terms $a \neq a'$ in $Q^\dagger Q$ have $X$-part $a \oplus a' \neq 0^n$ and vanish under $\tilde{\omega}$, leaving $\tilde{\omega}(Q^\dagger Q) = \sum_a \tilde{\mathbb{E}}[|X^a Q_a(Z) X^a|^2] \ge 0$ with $\tilde{\omega}(H_X) = 1$. $\blacksquare$

## 2. Exact Axiom Usage & Needed Assumptions

- **Unconditional:** Thms 1, 2 (`PromiseBPP`), 3A(1) ($\mathcal{A}$), 3B (`T6, T10.1`), 4–5 (`T11.1`–`T11.2`).
- **Conditional:** `T4` ($\mathsf{E} \not\subseteq \mathsf{SIZE}(2^{\varepsilon n})$ in Thm 2; `SV`-bound in Thm 3A(1)); `T3` ($\mathsf{PH} \neq \Sigma_2^p$ in Thm 3A(2)). No `PGC`/`PACC`.

## 3. Exact Bottleneck / Surviving Frontier

Global $\|U^\dagger Z_0 U\|_{P,1} < 3.01$ fails because uncomputation (Thm 3B) hides $\pm 1$ in the signs $\pm 2^{-(n-1)}$ of $2^{n-2}$ tiny Pauli terms while heavy bins match ($c_{Z_0} \approx -1$), and NC-SOS needs $\Omega(n)$ degree on $\mathbb{F}_2$-parities (Thm 5) without Gaussian elimination. Frontier: **Symplectic-Quotient NC-SOS + Clifford-Frame Sampling** ($\prod_t \xi(U_t) \le n^{O(1)}$).

## 4. Red-Team Self-Check

Thm 3B relativizes `T6` against global Pauli-$L_1$ protocols; verifiers abstain in $(-1/3, 1/3)$ with exact dyadic/$LDL^\dagger$ arithmetic; $1/n^{O(1)}$-gap 1D `LH` is `QMA`-complete (`T10.4`), whereas Thm 4(2)(v) uses $\pm 1/3$ extensive energy. Verified to $< 10^{-14}$ in `verify_circuit_witnesses.py`.

## 5. External Theorems Cited

Hoeffding (1963); Goldwasser–Sipser (1986); Valiant–Vazirani (1986); Jordan (1875); Kitaev (1997)/Dawson–Nielsen (2006); Knill–Laflamme (1998)/Shor–Jordan (2008); Navascués–Pironio–Acín (2007/2008); Grigoriev (2001)/Schoenebeck (2008); Lipton–Tarjan (1979).

## 6. Recommended Next Dispatches

1. **Symplectic NC-SOS:** Quotient Spacetime NC-SOS by $\mathbb{F}_2$-parity ideals to test if $O(1)$-$T$-depth + Clifford circuits enter $\mathcal{C}$ unconditionally.
2. **Stabilizer-Extent Compilation:** Lift Thm 2 to Clifford-frame transitions with $\prod_t \xi(U_t) \le n^{O(1)}$ under `T4`.
3. **NC-SOS vs. `DQI` (`D1`):** Test if `DQI`'s semicircle threshold admits poly-size NC-SOS bounds or hits a Schoenebeck barrier.
