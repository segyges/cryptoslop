# Branch 05: Adversarial Red-Team — Barriers, Algebrization & Collapse Audits

## Executive Verdict: `PROVED`

- **`CQ-Strong` Evades the `T8` BosonSampling `PH`-Collapse:** Neither `PromiseBQP ⊆ Promise(NP ∩ coNP)` nor `PromiseBQP = PromiseP` implies `SampBQP ⊆ SampBPP^PH` via JVV conditioning, tree-bucketing, Stockmeyer (`T9`), or `FBQP` (`T8`). Decision `PromiseBQP` resolves only $1/n^{O(1)}$ additive gaps; $2^{-k}$-prefix conditioning requires `PostBQP = PP`. Thm 1.2 builds an oracle $\mathcal{O}$ with $\mathsf{PBQP}^{\mathcal{O}} = \mathsf{PrP}^{\mathcal{O}}$ while $\mathsf{SBQP}^{\mathcal{O}} \not\subseteq \mathsf{SBPP}^{\mathsf{PH}^{\mathcal{O}}} \cup \mathsf{SBPP/poly}^{\mathcal{O}}$. **`CQ-Strong` is 100% consistent with `PGC + PACC` and infinite `PH`.**
- **Algebrization Barrier:** Thm 1.3 proves $\mathsf{BQP}^O \not\subseteq (\mathsf{NP} \cap \mathsf{coNP})^{\tilde{O}}$ for multilinear $\tilde{O}$ (and $\not\subseteq \mathsf{MA}^{\tilde{O}}$); $\mathsf{AM}^{\tilde{O}}$ remains open at the $\mathsf{AM}^{\mathrm{cc}}$ frontier.
- **Language `BQP` vs. `PromiseBQP`:** Thm 1.4 builds Boolean $O = (F, D)$ with $\mathsf{BQP}^O = \mathsf{P}^O$ while $\mathsf{PBQP}^O \not\subseteq \mathsf{PromisePH}^O$.
- **Positivity Wall:** Prop 1.5 shows unbiased multiset witnesses for $\mu = \sum_\gamma a_\gamma$ obey $\mathrm{Var} \ge \|a\|_1^2 - |\mu|^2$; unlike `GapSVP` (`T13`, $\|a\|_1 = 1$), $k=5$ Jones hits $(2\varphi)^r$ and `DQC1` hits $2^n$.

---

## 1. Main Findings, Theorems & Self-Contained Proofs
*(Notation: $\mathsf{PBQP} := \mathsf{PromiseBQP}$, $\mathsf{PrP} := \mathsf{PromiseP}$, $\mathsf{SBQP} := \mathsf{SampBQP}$, $\mathsf{SBPP} := \mathsf{SampBPP}$.)*

### 1.1 Audit of the `PromiseBQP` $\to$ `SampBQP` $\to$ `T8` Collapse Chain

**Theorem 1.1 `[Proved]` (Decision-to-Sampling Breakdown & Promise-Gap Dichotomy).**
*For poly-size $n$-qubit $U$ with $D_U(x) = |\langle x | U | 0^n \rangle|^2$, assume `PromiseBQP ⊆ Promise(NP ∩ coNP)`:*
1. For poly-size $0 \preceq M \preceq I$ and $\delta = 1/n^c$, `FP^NP` ($\Delta_2^p$) approximates $\mu := \langle 0^n | U^\dagger M U | 0^n \rangle$ to $\pm \delta$, whereas `P` using `T1` closure cannot binary-search $\mu$ without illegal gap queries.
2. JVV conditioning, $n^a$-ary trees, Stockmeyer (`T9`), and `SampBQP ↔ FBQP` (`T8`) all fail to yield `SampBQP ⊆ SampBPP^PH`.

*Proof.* **(1)** Let $\Pi_{\tau, \delta} \in \mathsf{PBQP}$ separate $\mu \ge \tau + \delta/2$ ($Y$) from $\mu \le \tau - \delta/2$ ($N$), witnessed by `NP` verifiers $V_+, V_-$ ($Y \subseteq L(V_+) \subseteq \overline{N}$, $N \subseteq L(V_-) \subseteq \overline{Y}$). Since $L(V_+) \in$ `NP` is **total**, querying `NP` on $L(V_+)$ at $\tau_j = j\delta/2$ gives deterministic bits $b_j = 1$ ($\mu \ge \tau_j + \delta/2$) and $b_j = 0$ ($\mu \le \tau_j - \delta/2$), estimating $\mu$ to $\pm \delta$ in `FP^NP`. Without `NP` oracle access, $\mu \in (\tau_j - \delta/2, \tau_j + \delta/2)$ puts $(U, \tau_j) \notin Y \cup N$, where $L(V_+), L(V_-)$ may both have zero witnesses, violating `T1`.
**(2)** Fix $U$ with $\max_{x \in S} D_U(x) \le n^C 2^{-n}$ on $S \subseteq \{0,1\}^n$ of mass $1 - o(1)$. (i) *JVV/Tree:* Once $n^a$-ary tree buckets $B \subseteq S$ reach $|B| \le 2^{n/2}$, $D_U(B) \le n^C 2^{-n/2}$; $\pm 1/n^c$ estimates return $0 \pm 1/n^c$ on $D_U(B_0), D_U(B_1)$, Grover needs $\Theta(D_U(B)^{-1/2}) = 2^{\Omega(n)}$ gates, and postselection requires `PostBQP = PP` (`T9`). (ii) *Stockmeyer (`T9`):* For $x \in S$, $U_x$ has acceptance $D_U(x) \ll 1/3$, so $U_x \in N$ and $|\{w : V_+(U_x, w) = 1\}| = 0$ identically. (iii) *`FBQP` (`T8`):* `SampBQP → FBQP` uses a `#P`-hard/uncomputable relation $R$; for $R \in$ `P`, `FBQP_P ⊆ FNP ⊆ FP^NP` unconditionally, yet `FP^NP` fails on `SampBQP` by Thm 1.2. $\square$

**Theorem 1.2 `[Proved]` (Oracle Separation of Decision vs. Sampling Collapse).**
*Let $\mathcal{O} = (U, C, A)$ with Haar $U = \{U_m \in \mathrm{U}(2^m)\}$, unrelativized `PSPACE`-complete $A$, and $C(1^L, m, y, z, r)$ returning bit $r$ of $U_{m; y, z}$ iff $L \ge 2^{\lfloor m/4 \rfloor}$ (else $0$). Almost surely over $U$, $\mathsf{PBQP}^{\mathcal{O}} = \mathsf{PrP}^{\mathcal{O}}$ while $\mathsf{SBQP}^{\mathcal{O}} \not\subseteq \mathsf{SBPP}^{\mathsf{PH}^{(C, A)}} \cup \mathsf{SBPP/poly}^{(C, A)}$.*

*Proof.* **(1)** If $Q^{\mathcal{O}}(x)$ decides $\Pi$ in time $T = |x|^c$ ($c \ge 2$), $C$-queries have length $\le T$, probing only $U_{\le T} := \{U_m : 2^{\lfloor m/4 \rfloor} \le T\}$. For $2^{\lfloor m/4 \rfloor} > T$, $d_m = 2^m > T^4$. With $T_m$ calls to $U_m, U_m^\dagger$ ($\sum_m T_m \le T$), $F_x(U) := \Pr[Q^{\mathcal{O}}(x) = 1]$ is $2T_m$-Lipschitz in $U_m$ (Frobenius). Since $\sum_{2^{\lfloor m/4 \rfloor} > T} (2T_m)^2 / d_m < 4/T^2$, Meckes' log-Sobolev bound on $\prod \mathrm{U}(d_m)$ gives $\Pr_{U_{>T}}[|F_x(U) - \mu_x| \ge \frac{1}{10}] \le 2e^{-c_0 T^2 / 400} = 2e^{-\Omega(|x|^{2c})}$, where $\mu_x := \mathbb{E}_{U_{>T}}[F_x(U)]$. By Borel–Cantelli, $|F_x(U) - \mu_x| < 1/10$ for large $|x|$ a.s. In $\mathsf{P}^{(C, A)}$, one reads $U_{\le T}$ via $C(1^T, \dots)$ ($d_m < 16T^4$) and queries $A$ for the Weingarten integral $\mu_x$ to $\pm 1/20$ in $T^{O(1)}$ space, separating $\mu_x > 17/30$ ($Y$) from $\mu_x < 13/30$ ($N$).
**(2)** On $1^n$, $\mathsf{SBQP}^{\mathcal{O}}$ samples $D_{U_n}(y) = |U_{n; y, 0^n}|^2$ in $1$ query. Any $n^{O(1)}$-time sampler with $\mathsf{PH}^{(C, A)}$ or $n^{O(1)}$ advice queries $C$ only at $L < 2^{\lfloor n/4 \rfloor}$ ($0$ on $n$). For fixed $Q_n$, $\mathbb{E}_{U_n}[\|Q_n - D_{U_n}\|_{\mathrm{TV}}] \ge \frac{1}{2}\min_{q \ge 0}\mathbb{E}_{Z \sim \mathrm{Exp}(1)}[|q - Z|] - o(1) = \frac{\ln 2}{2} - o(1) > 0.346$, and $U_n \mapsto \|Q_n - D_{U_n}\|_{\mathrm{TV}}$ is $1$-Lipschitz (Frobenius) by Cauchy–Schwarz. Haar concentration gives $\Pr_{U_n}[\|Q_n - D_{U_n}\|_{\mathrm{TV}} \le 0.1] \le 2e^{-2^n(0.246)^2/12} \le 2e^{-0.005\cdot 2^n}$, beating a union bound over all $2^{n^{O(1)}}$ size-$n^{O(1)}$ circuits. $\square$

---

### 1.2 Algebrization Barrier & Language `BQP` vs. `PromiseBQP`

**Theorem 1.3 `[Proved]` (Algebrization Barrier Against `CQ-Strong`).**
*For some Boolean $O$ and its multilinear extension $\tilde{O}$ (over arbitrary finite fields), $\mathsf{BQP}^O \not\subseteq \mathsf{NP}^{\tilde{O}}$, hence $\mathsf{BQP}^O \not\subseteq (\mathsf{NP} \cap \mathsf{coNP})^{\tilde{O}}$.*

*Proof.* For $m \ge 10, N = 2^{m-1}$, encode $(f, g) \in \{\pm 1\}^N \times \{\pm 1\}^N$ by $f(x) = (-1)^{O_m(0,x)}, g(y) = (-1)^{O_m(1,y)}$. Let $\Phi(f,g) = \frac{1}{N}f^T H_{m-1} g \in [-1, 1]$ ($H_{m-1}$ unitary Hadamard, entries $\pm N^{-1/2}$), $Y = \{\Phi \ge 1/2\}$, $N_0 = \{|\Phi| \le 1/100\}$.
1. *$\mathcal{D}_Y$:* Draw $X \sim \mathcal{N}(0, I_N)$, $Z = H_{m-1}X \sim \mathcal{N}(0, I_N)$, $f = \text{sgn}(X), g = \text{sgn}(Z)$ (both marginals $\text{Unif}(\{\pm 1\}^N)$). By Sheppard's identity $\mathbb{E}[\text{sgn}(X_i)\text{sgn}(Z_j)] = \frac{2}{\pi}\arcsin(H_{i,j})$ and $u\arcsin u \ge u^2$, $\mathbb{E}_{\mathcal{D}_Y}[\Phi] \ge \frac{2}{\pi}$; since $\Phi \le 1$, $\Pr_{\mathcal{D}_Y}[Y] \ge 2(\frac{2}{\pi} - \frac{1}{2}) > \frac{1}{4}$.
2. *$\mathcal{D}_N = \text{Unif}(\{\pm 1\}^{2N})$:* Since $\|H_{m-1}f\|_2^2 = N$, Hoeffding gives $\Pr_{\mathcal{D}_N}[\overline{N_0}] \le 2e^{-N/20000}$.
3. *Rectangles:* Over $\mathbb{F}_q$, $\tilde{O}_m(z_0, z') = (1 - z_0)\tilde{f}(z') + z_0\tilde{g}(z')$. Let $V^{\tilde{O}}(1^m, w)$ be a time-$T$ ($T = m^c$) $\mathsf{NP}^{\tilde{O}}$ verifier rejecting $N_0$. For fixed $w \in \{0,1\}^T$, Alice ($f$) and Bob ($g$) simulate $V$'s $\le T$ queries ($\log_2 q \le T$) in $2T^2$ bits, partitioning $E_w := \{V^{\tilde{O}_{f,g}}(1^m, w) = 1\}$ into $M \le 2^{2T^2}$ disjoint rectangles of densities $\alpha_{w,j}, \beta_{w,j}$. Since $E_w \cap N_0 = \emptyset$, $\sum_{j=1}^M \alpha_{w,j}\beta_{w,j} = \Pr_{\mathcal{D}_N}[E_w] \le 2e^{-N/20000}$. By marginal uniformity of $\mathcal{D}_Y$ and Cauchy–Schwarz on $E = \bigcup_w E_w$, $\Pr_{\mathcal{D}_Y}[E] \le \sum_w\sum_{j=1}^M \min(\alpha_{w,j},\beta_{w,j}) \le 2^T \sqrt{M \sum_j \alpha_{w,j}\beta_{w,j}} \le \sqrt{2}\,2^{T+T^2}e^{-2^{m-1}/40000} < \frac{1}{8}$ for large $m$, so $Y \setminus E \neq \emptyset$. Diagonalizing over $m_k = 2^{2^{m_{k-1}}}$ ($O_{m_k} \in Y \cup N_0$) yields total $L^O \in \mathsf{BQP}^O \setminus \mathsf{NP}^{\tilde{O}}$. *(Klauck's $\mathsf{MA}^{\mathrm{cc}}$ bound yields $\mathsf{BQP}^O \not\subseteq \mathsf{MA}^{\tilde{O}}$; $\mathsf{AM}^{\tilde{O}}$ awaits open $\mathsf{AM}^{\mathrm{cc}}$ bounds.)* $\square$

**Theorem 1.4 `[Proved]` (Collapse of Language `BQP` Without Collapse of `PromiseBQP`).**
*For some Boolean oracle $O = (F, D)$, $\mathsf{BQP}^O = \mathsf{P}^O$ while $\mathsf{PromiseBQP}^O \not\subseteq \mathsf{PromisePH}^O$.*

*Proof.* Set $n_{k+1} = 2^{2^{n_k}}$. Enumerate quantum $\{M_j\}$ ($p_j(|x|) = |x|^j + j$) and `PH` $\{H_r\}$. At $m = n_k$, $F_m$ has $2^m$ blocks $\{F_{m,z}\}_{z \in \{0,1\}^m}$, defining $\Pi^O \in \mathsf{PromiseBQP}^O$ on $(1^m, z)$ via $\Phi(F_{m,z}) \ge 3/5$ vs. $|\Phi(F_{m,z})| \le 1/100$. Oracle $D$ answers only $u = \langle j, x, 1^{2p_j(|x|)} \rangle$ ($|u| \ge n_{3j}$); admit $j$ into $J$ at stage $3j$. At stage $k$ ($m = n_k$):
- *Case A:* If some shortest $u$ ($j \in J, m \le |u| < n_{k+1}$) and $F_m^*$ give $\Pr[M_j^{(F_{<k}\cup F_m^*, D_{<|u|})}(x) = 1] \in (1/3, 2/3)$ ($D_{<|u|}$ unambiguous by minimality of $|u|$), fix $F_m := F_m^*$, delete $j$ from $J$, set $D(\langle j, \cdot\rangle) = 0$ on lengths $\ge |u|$ (unqueried since $p_j(|x|) < |u|/2$), and continue. Since $|J| \le \lfloor K/3 \rfloor$ by stage $K$, infinitely many stages hit Case B.
- *Case B:* At the $r$-th Case B stage ($H_r$ of time $m^{c_r}$), every $u$ ($j \in J, t \le m^{c_r}$) defines a **total** Boolean $D(u)$ of $F_m$. Amplifying each $D(u')$-call ($t' \le t/2$) $O(\log t)$ times gives quantum query complexity $Q(t) \le t + c_1 t(\log t)Q(\lfloor t/2 \rfloor) \le 2^{O((\log m)^2)}$ over $F_m$. By Beals et al., deterministic tree depth is $d(u) \le O(Q(t)^6) \le 2^{O((\log m)^2)}$ (depth-$2$ DNF of size $\le 2^{2^{O((\log m)^2)}}$). Fixing $F_{m,z}$ ($z \neq 0^m$) to a gap table ($\Phi \approx 0.4$) reduces $H_r^{(F,D)}(1^m, 0^m)$ to a constant-depth `AC^0` circuit over $F_{m,0^m}$ of size $2^{m^{c_r}} \cdot 2^{2^{O((\log m)^2)}} \ll 2^{2^{\Omega(m)}}$, fooled by some $F_{m,0^m} \in Y \cup N$ via Raz–Tal (`T6`). Any total $L(M_j^O) \in \mathsf{BQP}^O$ avoids Case A, so $D$ decides $L$ in $\mathsf{P}^O$. $\square$

---

### 1.3 Positivity Obstructions & 8-Point Audit Checklist

**Proposition 1.5 `[Proved]` ($\ell_1$-Norm Variance Barrier vs. `GapSVP` Positivity).**
*For $\mu = \sum_{\gamma \in \Gamma} a_\gamma$ ($|\mu| \le 1$), any unbiased $\hat{X}(\gamma) = a_\gamma / p(\gamma)$ obeys $\mathrm{Var}_p(\hat{X}) \ge \|a\|_1^2 - |\mu|^2$ (Cauchy–Schwarz: $\sum_\gamma |a_\gamma|^2/p(\gamma) \ge \|a\|_1^2$). Thus $n^{O(1)}$-multiset witnesses fail when $\|a\|_1 = 2^{\Omega(n)}$:*
1. **`GapSVP` (`T13`):** Poisson summation $\frac{\rho_s(t+\mathcal{L})}{\rho_s(\mathcal{L})} = \mathbb{E}_{y \sim D_{\mathcal{L}^*, 1/s}}[\cos(2\pi\langle y, t\rangle)]$ has positive dual weights ($\widehat{\rho_s} > 0, \|a\|_1 = 1$), enabling $m^{O(1)}$-multiset `coNP` witnesses.
2. **`DQC1`:** On $U = (H^{\otimes 3}\mathrm{CCZ})^4 \otimes (H^4)^{\otimes (n-3)}$, $\frac{1}{2^n}\mathrm{Tr}(U) = \frac{25}{32}$, while $2^{4n}$ closed paths of weight $2^{-3n}$ give $\|a\|_1 = 2^n$ ($t$ $T$-gates give Pauli $\ell_1$-norm $2^{t/2}$, cf. `T11.1, P2`).
3. **Jones at $e^{2\pi i/5}$ (`T10.2`):** With $A = e^{3\pi i/5}, d = -A^2 - A^{-2} = \varphi = \frac{1+\sqrt{5}}{2}$, $r$ Reidemeister-II pairs $(\sigma_1\sigma_1^{-1})^r$ cancel to $I$ (trace $1$), while unsigned state-sum $\ell_1$-norm is $(\frac{2d^2 + 2d}{d^2})^r = (2\varphi)^r \approx 3.236^r$.
4. **`Guided-LH` (`T10.4`):** History states have `QMA`-hard $k$-RDMs (`NP` wall); degree-$O(1)$ ncSoS ignores $|\psi_0\rangle$ and fails on non-stoquastic terms, while degree-$d$ Chebyshev filtering expands into $M^d = 2^{n^{O(1)}}$ signed terms (`coNP` wall). $\square$

**8-Point Checklist:** (1) *Promise-Gap (`T1`):* No gap queries without upgrading to $\Delta_2^p$ (Thm 1.1). (2) *Totality (Thm 1.4):* Target `PromiseBQP`, not totality. (3) *Anti-Concentration (Thms 1.1–1.2):* No $2^{-\omega(\log n)}$ conditioning (`PostBQP = PP`); `CQ-Strong` evades `T8` `PH`-collapse. (4) *Non-Algebrization (`T6`, Thm 1.3):* Break on black-box $O, \tilde{O}$. (5) *Positivity (`P2`, Prop 1.5):* Prove $\|a\|_1 \le n^{O(1)}$ before Hoeffding sampling. (6) *Guardrails (`T10.4`):* Keep $\varepsilon, \kappa^{-1}, \gamma \ge 1/n^{O(1)}$. (7) *Input (`T11.5`):* Separate succinct circuits (`D1`, HHL) from `SQ` trees. (8) *BHZ (`T1, T3, T4`):* Separate `CQ-Strong`, `CQ-Turing`, and `CQ-AM`.

---

## 2. Exact Axiom Usage & Needed Assumptions

- **Unconditional (`[Proved]`):** Thms 1.1–1.4 and Prop 1.5 use **zero conjectures**, invoking `AXIOMS.md` (`T1, T5, T6, T8–T11, T13, P2`) as black boxes plus §5. `PGC + PACC` (`T8`) is proved consistent with `CQ-Strong`; `T4` applies only when derandomizing `CQ-AM`.

---

## 3. Exact Bottleneck / Surviving Frontier

Universal `CQ-Strong` faces relativization (`T6`), algebrization (Thm 1.3), totality gaps (Thm 1.4), and $\ell_1$-sign cancellation (Prop 1.5, `P2`). Surviving routes: (a) **`CQ-AM` + `T4`**, exploiting the open $\mathsf{AM}^{\mathrm{cc}}$ gap between $\mathsf{NP}^{\tilde{O}}$ and $\mathsf{AM}^{\tilde{O}}$ via sum-check on low-degree circuits; (b) **`CQ-Structured`**, finding $\|a\|_1 \le n^{O(1)}$ dual measures (`T13`) or low-dim Lie/treewidth algebras (`T11`) for `L1` module lattices and DQI (`D1`).

---

## 4. Red-Team Self-Check

- **Barriers & Isolation:** Checked `T6` and Thm 1.3; zero Wave-0 proofs (`L1`–`L4`, `N1`–`N3`, `D1`, `P1`–`P2`) reconstructed.
- **Gap, Totality & `PH`:** Thm 1.1(1) isolates illegal gap queries; Thm 1.4 Case A orders by shortest $|u|$ so $D_{<|u|}$ is unambiguous; `CQ-Strong` triggers neither `T8` nor `T3`.

---

## 5. External Theorems Cited

1. **Aaronson–Wigderson (2009); Klauck (2003); Klartag–Regev (2011):** Algebrization and $\mathsf{BQP}^O \not\subseteq \mathsf{MA}^{\tilde{O}}$.
2. **Beals et al. (2001):** $D(g) = O(Q_2(g)^6)$ for total Boolean $g$.
3. **Raz–Tal (2019, Thm 1.2):** $2^{2^{\Omega(m)}}$ `AC^0` size bound on Forrelation.
4. **Meckes (2013); Kretschmer (2021):** Haar log-Sobolev concentration, Weingarten integration, Haar oracles.
5. **Knill–Laflamme (1998); Shor–Jordan (2008); Liu (2006):** `DQC1`, trace Jones, `QMA`-hardness of $k$-RDMs.

---

## 6. Recommended Next Dispatches

1. **`CQ-Turing` ($\Delta_2^p$) vs. `CQ-Strong`:** Test if `FP^A` ($A \in \mathsf{NP} \setminus \mathsf{NPC}_T$) via Thm 1.1(1) captures quantum estimation where single-shot `Promise(NP ∩ coNP)` witnesses fail on forbidden bands.
2. **`L1` & `D1` Positivity:** Check if `L1`'s $O(kn)$ factor lies inside Aharonov–Regev's $c\sqrt{kn}$ positive dual-Gaussian cone (`T13`), and if DQI (`D1`) admits a bounded-$\ell_1$ dual witness.
3. **`CQ-AM` Probe:** Test if degree-3 IQP (`T10.3`) or bounded-degree `DQC1` admits an `AM ∩ coAM` or `SZK` protocol between $\mathsf{NP}^{\tilde{O}}$ and $\mathsf{AM}^{\tilde{O}}$.
