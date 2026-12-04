# Branch 06: White-Box Explicit Forrelation, Cubic IQP, and Gowers/$U^3$ Witnesses

## Executive Verdict: `SHARPENED REDUCTION`

- **Phase Diagram of `Forr_k(C)` (`[Proved]`):** Explicit circuits break `Raz–Tal` (`T6`) via an **even–odd Hadamard dichotomy** and **`NC^0_2` vs. `NC^0_3` jump**: on `AC^0`, constant *odd* $k$ gives $|\Phi_k|=o(1)$ ($\in\mathsf{P}$; tight $2^{-\Theta(n/\log^{d-1}n)}$ at $k=1$), while constant *even* $k\ge 2$ is `AC^0-CAPP`-hard yet in `DTIME`$(2^{\log^{O(1)}n})$. At $k=n^{O(1)}$, `NC^0_2` $\subseteq$ `Deg_2` $\in\mathsf{P}$, whereas `NC^0_3` and `Deg_3` are **`PromiseBQP`-complete**.
- **1-Layer IQP Trap Resolved (`[Proved]`):** Unrescaled $\mu(p)=\langle 0^n|H_n D_p H_n|0^n\rangle$ to $\pm n^{-O(1)}$ lies in `PromiseBPP` (`Promise(NP ∩ coNP)` under `T4`); completeness needs **$2^{m/2}$-rescaled sums** $\tilde{\mu}_{N,m}(P)=2^{m/2}\mu_N(P)$.
- **Pencil & $U^3$ Obstruction (`[Proved]`):** For $\deg(p)\le 3$, $\mu(p)^2=\mathbb{E}_a[\gamma(a)]$ ($\gamma(a)\in\{0,\pm 2^{-r(a)/2}\}$ in `P`) and $\|(-1)^p\|_{U^3}^8=2^{-\text{ar}(p)}$. Gold bent pairs give `Forr_1(Deg_3)` `YES` instances ($\Phi_1=1$) with $\max_{\deg(Q)\le 2}|\mu_{2n}(P+Q)|\le(5/16)^{n/12}$, **refuting** quadratic witnesses.
- **Compilers (`[Proved]` / `[Conditional on T4]`):** `QDMC` places rescaled cubic sums with $\|(-1)^P\|_{U^2}^4\le N^{O(1)}2^{-2m}$ in `PromiseBPP`; Goldwasser–Sipser certifies $\Lambda_{N,m}(P)\le\tau/2$ (`NO`) in `Promise-coAM`.

---

## 1. Main Findings, Theorems & Self-Contained Proofs

### 1.1 Definitions & 1-Layer IQP Normalization

Set $V_n:=\mathbb{F}_2^n$ and $H_n:=H^{\otimes n}$. For $n$-bit $C\in\mathcal{C}$ with $f_C(x):=(-1)^{C(x)}$, $D_f|x\rangle:=f(x)|x\rangle$, $\hat{f}(S):=2^{-n}\sum_{x\in V_n}f(x)(-1)^{S\cdot x}$, and $\mathbf{W}^{>t}[f]:=\sum_{|S|>t}\hat{f}(S)^2$, set $\Phi_k(f_1,\dots,f_{k+1}):=\langle 0^n|H_n D_{f_{k+1}}\cdots D_{f_1}H_n|0^n\rangle$ ($k\ge 0$). `Forr`$_k(\mathcal{C})$ promises $|\Phi_k|\ge 2/3$ vs. $\le 1/3$ for $n^{O(1)}$-size $C_j\in\mathcal{C}$. Let `Deg`$_d$ be explicit degree-$\le d$ $\mathbb{F}_2$-polynomials (`Deg`$_d\subseteq$ `AC^0[2]`, `Deg_2` $\not\subseteq$ `AC^0`).

**Proposition 1.1 (Unrescaled IQP vs. Rescaled Cubic Sums) `[Proved]`.**
*(1) For $\mathcal{C}\subseteq$ `P/poly`, approximating $\Phi_0(f)=\mathbb{E}_x[f(x)]$ to $\pm\varepsilon$ ($\varepsilon=n^{-O(1)}$) lies in `PromiseBPP` $\subseteq$ `Promise(MA ∩ coMA)` $\subseteq$ `Promise(AM ∩ coAM)`, and in `Promise(NP ∩ coNP)` under `E` $\not\subseteq$ `SIZE`$(2^{\varepsilon' n})$ (`T4`). (2) For a $w$-qubit `{H, Z, CZ, CCZ}` circuit $U$ bookended by $H_w$ with $m$ internal $H$ gates, $\langle 0^w|U|0^w\rangle=\tilde{\mu}_{N,m}(P):=2^{m/2}\mu_N(P)$ ($N=w+m$, explicit $P\in$ `Deg_3`$(V_N)$); approximating $p_{\text{acc}}(U)=\tilde{\mu}_{N,m}(P)^2$ to $\pm 1/3$ under $|\tilde{\mu}_{N,m}|\le 1$ is `PromiseBQP`-complete.*

*Proof.* (1) As $f(x)\in\{\pm 1\}$, $\lceil 8\varepsilon^{-2}\ln 6\rceil$ uniform samples give error $\le\varepsilon/2$ w.p. $\ge 2/3$ by Hoeffding (`PromiseBPP`), embedding in `Promise(MA ∩ coMA)` via empty witnesses and derandomizing via `T4`. (2) Outer $H_w$ layers give $2^{-w}$, each internal $H$ adds $z_{\text{new}}$ with $(-1)^{z_{\text{old}}z_{\text{new}}}$ ($2^{-1/2}$), and `{Z, CZ, CCZ}` add degree-$\le 3$ terms, giving $2^{-(w+m/2)}\sum_{z\in V_N}(-1)^{P(z)}=2^{m/2}\mu_N(P)$; `T10.1` gives completeness via $\text{Toffoli}_{a,b\to c}=H_c CCZ_{a,b,c}H_c$. $\square$

### 1.2 Phase Diagram of $k$-Fold Explicit Forrelation

**Theorem 1.2 (Tight Collapse of `Forr_1(AC^0)`) `[Proved]`.**
*For size-$s$, depth-$d$ `AC^0` circuit $C_1$ and **any** $f_2:V_n\to\{\pm 1\}$, $|\Phi_1(f_1,f_2)|\le e^{-n/16}+\sqrt{2}\cdot 2^{-\Omega(n/\log^{d-1}s)}$ (`Forr_1(AC^0)` $\in\mathsf{P}$ for $s=n^{O(1)}, d=O(1)$). For fixed $d\ge 2$, explicit $f_1=f_2\in$ `AC`$^0_d$ satisfy $\Phi_1(f_1,f_1)=2^{-\Theta(n/\log^{d-1}n)}$.*

*Proof.* Splitting $\Phi_1=2^{-n/2}\sum_y\hat{f}_1(y)f_2(y)$ at $\lfloor n/4\rfloor$, Cauchy–Schwarz, $\sum_y\hat{f}_1(y)^2=1$, $f_2^2=1$, $2^{-n}\binom{n}{\le n/4}\le e^{-n/8}$, and Tal's $\mathbf{W}^{>t}[f_1]\le 2\cdot 2^{-\Omega(t/\log^{d-1}s)}$ give $|\Phi_1|\le e^{-n/16}+\sqrt{\mathbf{W}^{>n/4}[f_1]}$. Conversely, for $n=rm$ with even $m=\Theta(\log^{d-1}n)$ ($2\lfloor\log_2 n\rfloor$ at $d=2$), $g(u)=(-1)^{u_1u_2+\dots+u_{m-1}u_m}$ ($g(0^m)=1, H_m|g\rangle=|g\rangle$, depth $d-1$, size $n^{O(1)}$), and $f_1(x)=1-2\prod_{j=1}^r\frac{1-g(x^{(j)})}{2}\in$ `AC`$^0_d$, blockwise summation gives $\Phi_1(f_1,f_1)=2^{-n/2}+4\cdot 4^{-r}(1-2^{-m/2})^r=2^{-\Theta(n/\log^{d-1}n)}$. $\square$

**Theorem 1.3 (Even–Odd Dichotomy for `Forr`_k`(AC^0)`) `[Proved]`.**
*For $s=n^{O(1)}, d=O(1)$ circuits $C_j\in$ `AC^0` and $K_f:=H_n D_f H_n$: (1) Constant odd $k=2r-1$ obeys $|\Phi_k|\le 2^{-n/O(\log^{d-1}s\,\log n)^r}=o(1)$ ($\in\mathsf{P}$). (2) Constant even $k=2r\ge 2$ is `AC^0-CAPP`-hard and embeds $\log^{\Omega(d)}n$-qubit `Forr_2(Deg_3)`, yet lies in `PromiseDTIME`$(2^{\log^{O(1)}n})$.*

*Proof.* Splitting $K_f|S\rangle=\sum_\Delta\hat{f}(\Delta)|S\oplus\Delta\rangle$ at $|\Delta|\le\theta$ gives $\Pi_{>\tau+\theta}K_f^{(\le\theta)}\Pi_{\le\tau}=0$ and $\Pi_{>\tau}D_g\Pi_{\le\tau}=0$. For $|\phi\rangle=\Pi_{\le\tau}|\phi\rangle$, $\max_x|\langle x|H_n|\phi\rangle|^2\le 2^{-n}\binom{n}{\le\tau}\|\phi\|_2^2$, so Parseval gives $\|K_f^{(>\theta)}|\phi\rangle\|_2^2\le\binom{n}{\le\tau}\mathbf{W}^{>\theta}[f]\|\phi\|_2^2$.
(1) Since $H_n^2=I$, $\Phi_{2r-1}=\langle\psi_L|H_n|\psi_R\rangle$ where $|\psi_L\rangle, |\psi_R\rangle$ apply $\le\lceil r/2\rceil$ maps $K_{f_j}, D_{f_{j'}}$ to $|0^n\rangle$. With $L=\frac{4}{c}\log^{d-1}s\log_2(3n)$ and $\tau_t=0.1n/L^{\lceil r/2\rceil-t}$, each tail is $\le 2\cdot 2^{-\tau_{t-1}\log_2(3n)}$ and $\|\Pi_{\le 0.1n}H_n\Pi_{\le 0.1n}\|_F\le 2^{-0.03n}$.
(2) $H_n^{2r+2}=I$ gives $\Phi_{2r}(f_1,1,\dots,1)=\mathbb{E}_x[f_1(x)]$, and $m=\Theta(\log^{(d-1)/3}n)$ active bits embed `Deg_3`$(V_m)\subseteq$ `AC`$^0_d$ unattenuated. Truncating $U_{2r}=K_{f_{2r+1}}D_{f_{2r}}\cdots K_{f_1}$ at $\tau_1=\frac{4}{c}\log^{d-1}s\log(8rn), \tau_t=L\tau_{t-1}$ ($\tau_{r+1}=\log^E n, E=O(dr)$) leaves error $\le 1/12$ over $2^{\log^{O(1)}n}$ paths; each $f_j(x)(-1)^{\Delta\cdot x}$ ($|\Delta|\le\tau_{r+1}$) lies in `AC`$^0_{O(d+E)}$, so Nisan's PRG approximates $\hat{f}_j(\Delta)$ in $2^{\log^{O(1)}n}$ time. $\square$

**Theorem 1.4 (`PromiseBQP`-Completeness Across `NC^0` & `Deg`_d) `[Proved]`.**
*(1) For $c=O(1), k=O(\log n)$, `Forr`$_k$(`NC`$^0_c$) $\in\mathsf{P}$. (2) For $k\le n^{O(1)}$, `Forr`$_k$(`NC^0_2`) $\subseteq$ `Forr`$_k$(`Deg_2`) $\in\mathsf{P}\subseteq\mathsf{NP}\cap\mathsf{coNP}$ ($\Phi_1$ hits $\pm 1$). (3) At $k=n^{O(1)}$, `Forr`$_k$(`Deg_3`) and `Forr`$_k$(`NC^0_3`) are `PromiseBQP`-complete.*

*Proof.* (1) Active wires $|J|\le(k+1)c=O(\log n)$ contract in $2^{O(|J|)}=n^{O(1)}$ time times $\langle 0^{n-|J|}|H^{(k+2)}|0^{n-|J|}\rangle\in\{1, 2^{-(n-|J|)/2}\}$. (2) `NC^0_2` $\subseteq$ `Deg_2`, and $\Phi_k=2^{kn/2}\mu_N(Q_{\text{tot}})$ for $Q_{\text{tot}}\in$ `Deg_2`$(V_N)$ ($N=(k+1)n$). With $S_{ij}=\text{coeff}_{x_ix_j}(q)$, if $q(y)+q(0)=1$ on $\ker S$ then $\mu_N(q)=0$; else completing $(x_i+L_j)(x_j+L_i)$ for $S_{ij}=1$ factors $\text{rank}(S)/2$ planes of mean $\pm 1/2$ in $O(N^3)$ time. (3) *`Deg_3`:* On $n=2w+1$ wires, $H_n I H_n CCZ=CCZ$, and pairing non-$q$ wires under $D=\prod_{j=1}^w CZ_{u_j,v_j}$ gives $CZ(H_2 CZ H_2 CZ H_2)=\text{SWAP}$ while $q$ gets $H_q^3=H_q$ (`T10.1`). *`NC^0_3`:* Since $H_n^2=I$ on idle wires, 2-layer blocks realize $\mathcal{G}_3=\{D_f, H_3 D_f H_3\}\subset O(8)$ on 3 wires. With $A=H_3 CCZ H_3=I-2|v\rangle\langle v|$ and $B=CCZ=I-2|111\rangle\langle 111|$, $\langle v|111\rangle^2=1/8$, so $AB\in SO(8)$ rotates by $\cos\theta=-3/4$ ($\theta/\pi\notin\mathbb{Q}$ by Niven) and generates dense $SO(8)$ ($\dim\mathfrak{so}(8)=28$); Solovay–Kitaev compiles $T$ gates ($\det=+1$ via ancilla $Z$) in $T\log^{O(1)}T$ layers. $\square$

| $k$ \ $\mathcal{C}$ | `NC^0_2` | `NC^0_3` | `AC^0` | `Deg_2` | `Deg_3` $\subseteq$ `AC^0[2]` |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **$0$** | `P` | `P` | `AC^0-CAPP` | `P` | `PromiseBPP` $\subseteq$ `MA ∩ coMA` |
| **Odd** | `P` | `P` | `P` ($2^{-\Theta(n/\log^{d-1}n)}$ at $k=1$) | `P` ($\pm 1$) | Rescaled cubic |
| **Even** | `P` | `P` | `AC^0-CAPP`-hard, $\in$ `QP` | `P` | Rescaled cubic |
| **$n^{O(1)}$** | **`P`** | **`PromiseBQP`-c.** | **`PromiseBQP`-c.** | **`P`** | **`PromiseBQP`-c.** |

### 1.3 Cubic Polynomials: Pencils, $U^3$ Obstruction & Compilers

For $p(x) = \sum_{|I|\le 3} c_I x^I \in$ `Deg_3`$(V_n)$, $D_a p(x) := p(x\oplus a)+p(x) \in$ `Deg_2` has pencil $S_p(a)_{ij} = \sum_{k\notin\{i,j\}} c_{\{i,j,k\}}a_k \pmod 2$, even rank $r(a) := \text{rank}(S_p(a))$, $\gamma_p(a) := \mathbb{E}_x[(-1)^{D_a p(x)}]$, and analytic rank $\text{ar}(p) := -\log_2\mathbb{E}_a[2^{-r(a)}]$.

**Theorem 1.5 (Pencil & $U^1/U^2/U^3$ Identities) `[Proved]`.**
*For $p\in$ `Deg_3`$(V_n)$: (1) $\mu(p)^2=\mathbb{E}_a[\gamma_p(a)]$ with $\gamma_p(a)\in\{0,\pm 2^{-r(a)/2}\}$ in $O(n^3)$ time and both signs ($x_1x_2x_3+x_1+x_2+x_3$ has $\gamma(001)=-\frac{1}{2}, \gamma(011)=+\frac{1}{2}$); (2) $\|(-1)^p\|_{U^2}^4=\mathbb{E}_a[\gamma_p(a)^2]=\mathbb{E}_a[\mathbf{1}_{\text{solv}(a)}2^{-r(a)}]$; (3) $\|(-1)^p\|_{U^3}^8=\mathbb{E}_a[2^{-r(a)}]=2^{-\text{ar}(p)}$.*

*Proof.* Set $y=x\oplus a$ in $\mu(p)^2$ for (1) and $y=x\oplus b$ in $\mathbb{E}_a[\gamma_p(a)^2]$ for (2). For (3), $\Delta_a\Delta_b\Delta_c p(x)=b^T S_p(a)c\pmod 2$; averaging over $b,c$ gives $\Pr_b[S_p(a)^T b=0]=2^{-r(a)}$. $\square$

**Theorem 1.6 ($U^3$ Obstruction to Quadratic Witnesses) `[Proved]`.**
*For $P\in$ `Deg_3`$(V_N)$, $\max_{\deg(Q)\le 2}|\mu_N(P+Q)|\le\|(-1)^P\|_{U^3}=2^{-\text{ar}(P)/8}$. For $n=6B$, explicit $p_1,p_2\in$ `Deg_3`$(V_n)$ give $\Phi_1=1$, yet $P(x,y)=p_1(x)+x\cdot y+p_2(y)$ obeys $\max_{\deg(Q)\le 2}|\mu_{2n}(P+Q)|\le(5/16)^{n/12}=2^{-0.1399n}$.*

*Proof.* As $\Delta_a\Delta_b\Delta_c Q\equiv 0$, $|\mu_N(P+Q)|\le\|(-1)^{P+Q}\|_{U^3}=\|(-1)^P\|_{U^3}$. On $\mathbb{F}_8^2$, $g_1(u,v)=\text{Tr}(uv^3)$ and $g_2(\alpha,\beta)=\text{Tr}(\beta\alpha^5)$ have degree $3$ and $(v^3)^5=v$, giving $\widehat{(-1)^{g_1}}(\alpha,\beta)=2^{-3}(-1)^{g_2(\alpha,\beta)}$ and $\Phi_1=1$. Since $S_P(a,b)=S_{p_1}(a)\oplus S_{p_2}(b)$ and $r_{g_1}$ has counts $(1,7,56)$ at $(0,2,4)$, $\mathbb{E}[2^{-r_{g_1}}]=\frac{25}{256}$ and $\|(-1)^{P_6}\|_{U^3}^8=\frac{625}{65536}$; tensoring $B=n/6$ blocks gives $(5/16)^{n/12}$. $\square$

**Theorem 1.7 (`QDMC` & Goldwasser–Sipser Compilers) `[Proved]`.**
*For $p_{\text{acc}}(U)=\tilde{\mu}_{N,m}(P)^2=\mathbb{E}_a[2^m\gamma_P(a)]$ ($|\tilde{\mu}_{N,m}|\le 1$) and $\Lambda_{N,m}(P):=\mathbb{E}_a[2^m|\gamma_P(a)|]$: (1) If $\text{ar}(P)\ge 2m+2\log_2(1/\varepsilon)$, $p_{\text{acc}}\le\varepsilon$. (2) Under $\|(-1)^P\|_{U^2}^4\le N^c 2^{-2m}$ (implied by $\text{ar}(P)\ge 2m-c\log_2 N$), sampling $Y(a)=2^m\gamma_P(a)$ estimates $p_{\text{acc}}$ to $\pm N^{-O(1)}$ in `PromiseBPP` $\subseteq$ `Promise(MA ∩ coMA)` (`Promise(NP ∩ coNP)` under `T4`). (3) For $A_r:=\{a:\text{solv}_P(a)=1, r_P(a)=r\}\in\mathsf{P}$, testing $\Lambda_{N,m}(P)\le\tau/2$ (`NO`) vs. $\ge\tau$ lies in `Promise-coAM` (and sign-coherent pencils in `PromiseAM`).*

*Proof.* $\mathbb{E}[Y]=p_{\text{acc}}$ and $\mathbb{E}[Y^2]=2^{2m}\|(-1)^P\|_{U^2}^4\le 2^{2m-\text{ar}(P)}$ give (1) via Cauchy–Schwarz and (2) via Chebyshev + median-of-means over $O(N^c/\varepsilon^2)$ $O(N^3)$-time Gauss sums. For (3), Merlin sends $\tilde{K}_r$ with $\sum_{r\text{ even}}\tilde{K}_r 2^{-(N-m+r/2)}\ge\tau$ and runs parallel Goldwasser–Sipser `AM` tests ($|A_r|\ge\tilde{K}_r$ vs. $\le\frac{2}{3}\tilde{K}_r$, error $\frac{1}{6N}$); complementing gives `Promise-coAM`. $\square$

---

## 2. Exact Axiom Usage & Needed Assumptions

- **Unconditional (`[Proved]`):** Prop. 1.1 (`T10.1`), Thms. 1.2–1.6, Thm. 1.7(1),(2-`PromiseBPP`),(3); zero `PGC`/`PACC` (`T8`).
- **Derandomization (`T4`):** Prop. 1.1(1) & Thm. 1.7(2) $\to$ `Promise(NP ∩ coNP)` under `E` $\not\subseteq$ `SIZE`$(2^{\varepsilon n})$; Thm. 1.7(3) under `SV`-circuit bounds.

---

## 3. Exact Bottleneck / Surviving Frontier

White-box `PromiseBQP` escapes `QDMC` **only** when $a\in A_r$ concentrates on $r<2m-\omega(\log N)$ ($|Y(a)|^2=N^{\omega(1)}$) while **Arf-sign cancellation** $\text{Arf}(D_a P)\in\{0,1\}$ keeps $|\mathbb{E}[Y]|\le 1$. Upper-bounding $|A_r|$ in `AM` hits `T3` (`BHZ`, $|A_0|=0$ encodes `UNSAT`). Progress requires **sparse `{H, CCZ}` DAG causality** to cancel Arf signs across low-rank shifts before sampling.

---

## 4. Red-Team Self-Check

- **Relativization (`T6`):** Thms. 1.2–1.3 need $s=n^{O(1)}$ (oracle tables have $\log s=n$, making $2^{-\Omega(n/\log^{d-1}s)}$ vacuous); `QDMC` inspects explicit coefficients of $P$.
- **Promise & `PH` (`T3`):** Separated $\mu_N(P)\in$ `PromiseBPP` from $2^{m/2}\mu_N(P)$ (`PromiseBQP`-complete); no illegal queries; $\Lambda\le\tau/2$ in `Promise-coAM`.
- **Python Checks:** Verified Thm. 1.2 ($\Phi_1$), Thm. 1.4 ($\text{Tr}(AB)=9/2$, $\dim\mathfrak{so}(8)=28$), Thm. 1.5 ($U^3$), and Thm. 1.6 ($\Phi_1=1$, $\|(-1)^P\|_{U^3}^8=625/65536$) in `verify_all.py` & `check_nc0_univ.py`.

---

## 5. External Theorems Cited

1. **Linial–Mansour–Nisan (1993); Tal (2017):** `AC^0` tail $\mathbf{W}^{>t}[f]\le 2\cdot 2^{-\Omega(t/\log^{d-1}s)}$.
2. **Nisan (1991); Braverman (2010):** $\log^{O(1)}s$-seed PRGs $\varepsilon$-fooling `AC^0`.
3. **Goldwasser–Sipser (1986):** Public-coin `AM` set-lower-bound protocol.
4. **Solovay–Kitaev (1997; Dawson–Nielsen 2006); Niven (1956):** $SO(d)$ compilation; $\arccos(-3/4)/\pi\notin\mathbb{Q}$.

---

## 6. Recommended Next Dispatches

1. **Causal Low-Rank Locus:** Test if `{H, CCZ}` DAG causality confines $r_P(a)<2m-O(\log N)$ to local lightcones whose Arf signs re-sum in `P`.
2. **Constant-Fold `Forr_1(Deg_3)`:** Determine if 2-function Cubic Forrelation (depth-$2M$ compression decays by $2^{-(M-1)w/2}$) lies in `AM ∩ coAM` / `SZK` or is `PromiseBQP`-complete.
3. **Degree-4 `QDMC`:** Apply $\Delta_a\Delta_b P$ to `Clifford+T` degree-4 path sums to compare $U^4$ variance vs. `T11.1` stabilizer rank.
