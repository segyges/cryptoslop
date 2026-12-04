# Branch 11 — Sum-Check Overshoot, Algebrization Audit, and `CQ-Turing` + `TFNP` Unification

## Executive Verdict: `PROVED` (`KILL` on $k \in \{2,3\}$ Forrelation `AM^cc`; `SHARPENED REDUCTION` at $k=4$)

- **Sum-Check Overshoot (`Lemma 1.1, Thms 1.2–1.3`):** Statistically sound `Promise(AM ∩ coAM)` round-collapse on Feynman polynomials $P_U(z)$ ignoring $G_t^\dagger G_t=I$ amplifies `#3SAT` via $\tilde{J}=\begin{pmatrix}1&1\\1&1\end{pmatrix}$ at $\pm 1/3$ scale, collapsing $P^{\#P}\subseteq AM\cap coAM$ and $PH=\Sigma_2^p$. Unitarity still leaves `PostBQP = PP` (`T9`) at $2^{-\Theta(n)}$ scale; `KRR14` LWE arguments group `PromiseBQP`, `3SAT`, and `TQBF` together, requiring *statistical* soundness.
- **$k$-Fold Forrelation (`Prop 2.1, Thms 2.2–2.3`):** `AM^{\tilde{O}}` induces $k$-party **NIH** (never `NOF`). We **refute** `05` Thm 1.3's parenthetical `MA^cc(F_N^(2))` claim and tighten $k=3$: $BPP_{pub}^{cc}(F_N^{(2)})=\Theta(1)$ ($BPP_{priv}^{cc}=O(\log N)$) and $BPP_{3,priv}^{NIH}(F_N^{(3)})=\Theta(\log N)$. Unitarity-collapse breaks at **$k=4$** across $(f_1,f_3)\mid(f_2,f_4)$, embedding $XForr_M=\Phi_2(a\odot b,c\odot d)$ ($M=\sqrt{N}$).
- **Grand Unification (`Lemma 3.1, Thm 3.2`):** Wave 1–2 speedups land in **Tier 1** ($\mathcal{I}_{pr}$ + `TFNP`), **Tier 2** ($\mathcal{A}_{pr}$/`SZK`), or **Tier 3** (`CQ-Turing`: single $A\in(NP\cap BQP)\setminus NPC_T$ and smart $\Gamma\in(PrNP\cap PrBQP)\setminus PrNPC_{T,smart}$, capturing adaptive total `PIP`, `Promise-Regulator`, and `Promise-HSP_G` if $NP\not\subseteq BQP$ with **zero GRH or `T4`**; totalizing `Promise-Simon` is `NP`-complete).

---

## 1. Main Findings, Theorems & Self-Contained Proofs

*(Notation: $\mathcal{I}:=NP\cap coNP$, $\mathcal{I}_{pr}:=Promise(\mathcal{I})$, $\mathcal{A}:=AM\cap coAM$, $\mathcal{A}_{pr}:=Promise(\mathcal{A})$, $Pr\mathcal{C}:=Promise\mathcal{C}$. Verified in `verify_unification_and_forrelation.py`.)*

### 1.1 Sum-Check Overshoot & Statistical vs. Computational Soundness

An OTM $M^\Pi$ is **smart** on $\Omega=(\Omega_1,\Omega_0)$ if $\forall x\in\Omega_1\cup\Omega_0$, all queries of $M^\Pi(x)$ lie in $\Pi_1\cup\Pi_0$.

**Lemma 1.1 `[Proved]` (Smart Closure of `AM ∩ coAM`).**
*$P^{\mathcal{A}}=\mathcal{A}$ and $PrP_{smart}^{\mathcal{A}_{pr}}=\mathcal{A}_{pr}$; if $PH\neq\Sigma_2^p$, no $\Pi\in\mathcal{A}_{pr}$ is smart-Turing-hard for $NP$.*

*Proof.* For $\le m=|x|^c$ smart queries of $M^\Pi(x)$ to $\Pi\in\mathcal{A}_{pr}$, amplify 2-message $V_1,V_0$ to error $\le\frac{1}{3m}$ (`Babai–Moran 1988`). Arthur sends $(r_1,\dots,r_m)$; Merlin sends $b\in\{0,1\}^m,(w_1,\dots,w_m)$; Arthur runs $M^{(b)}(x)$ for $q_1,\dots,q_m$ and checks $M^{(b)}(x)=1\wedge\forall j,V_{b_j}(q_j,r_j,w_j)=1$. On $\Omega_1$, $b^*_j=\Pi(q^*_j)$ succeeds w.p. $\ge\frac{2}{3}$. On $\Omega_0$, any accepting $b$ first differs from $b^*$ at $j^*\in[m]$, fixing $q_{j^*}=q^*_{j^*}\in\Pi_1\cup\Pi_0$ from $x$ alone with $b_{j^*}=1-\Pi(q^*_{j^*})$; union bound over $j^*\in[m]$ gives $\le\frac{1}{3}$. Symmetrically $\overline{\Omega}\in PrAM$; `T3` bars smart `3SAT` reductions. $\blacksquare$

For $U=G_T\cdots G_1$ ($h$ gates scaled by $2^{-1/2}$, $\le 3$-wire integer tensors), $m\le 3T$ wire bits $z\in\{0,1\}^m$ give $\langle 0^n|U|0^n\rangle=2^{-h/2}\sum_z P_U(z)$ with $P_U(z)=\prod_{t=1}^T g_t(z|_{S_t})\in\mathbb{Z}[z]$, multilinear $g_t$, $\deg_{z_i}(P_U)\le 2$.

**Theorem 1.2 `[Proved]` (Sum-Check Overshoot Barrier).**
1. *(No Unitarity):* Deciding $2^{-h/2}\sum_{z\in\{0,1\}^m}P(z)\ge\frac{1}{3}$ vs. $\le -\frac{1}{3}$ in $\mathcal{A}_{pr}$ from multilinear $g_t:\{0,1\}^{\le 6}\to\{-1,0,1\}$ ($\deg_{z_i}\le 2$) without $G_t^\dagger G_t=I$ forces $PP\subseteq P^{\#P}\subseteq\mathcal{A}$, $PH=\Sigma_2^p$.
2. *(Unitarity, No $1/poly(n)$ Scale):* Any $n$-var, $M$-clause 3-CNF pair $(\varphi_1,\varphi_2)$ maps in $P$ to a **strictly unitary** $\{H,Z,CZ,CCZ\}$ circuit $U_{\varphi_1,\varphi_2}=H^{\otimes N'}D_Q H^{\otimes N'}$ ($N'=O(n+M),\deg_{\mathbb{F}_2}(Q)\le 3$) with $\langle 0^{N'}|U_{\varphi_1,\varphi_2}|0^{N'}\rangle=2^{-K}(\#SAT(\varphi_1)-\#SAT(\varphi_2))$ ($K=O(n+M)$). Resolving unitary Feynman sums at $2^{-\Theta(n)}$ gap or $(1\pm\frac{1}{3})$ `PostBQP` ratio in $\mathcal{A}_{pr}$ puts $PostBQP=PP\subseteq\mathcal{A}$, collapsing $P^{\#P}\subseteq\mathcal{A}$ and $PH=\Sigma_2^p$.

*Proof.* **(2)** For $\varphi=\bigwedge_{j=1}^M C_j$ ($C_j=0\iff\bar{\ell}_{j,1}=\bar{\ell}_{j,2}=\bar{\ell}_{j,3}=1$), $Q_\varphi(x,w,u,y):=\sum_{j=1}^M[u_j(w_j\oplus\bar{\ell}_{j,1}\bar{\ell}_{j,2})\oplus y_j w_j\bar{\ell}_{j,3}]$ on $N=n+3M$ bits ($\deg_{\mathbb{F}_2}\le 3$) sums over $u_j,y_j,w_j$ to $4\cdot\mathbf{1}[C_j(x)=1]$, giving $\langle 0^N|H^{\otimes N}D_{Q_\varphi}H^{\otimes N}|0^N\rangle=2^{-(n+M)}\#SAT(\varphi)$. Unique-extension 3-CNF $\Psi(b,x,s)$ ($M'$ clauses) for $(\neg b\Rightarrow\varphi_1)\wedge(b\Rightarrow\varphi_2)$ with $Q:=Q_\Psi\oplus b$ gives $2^{-(n+1+M')}(\#SAT(\varphi_1)-\#SAT(\varphi_2))$; `PostBQP` ratio tests $\langle 0^n|U^\dagger(\Pi_{11}-\frac{1}{2}\Pi_{*1})U|0^n\rangle\ge\frac{1}{6}p_{post}$ vs. $\le -\frac{1}{6}p_{post}$ (Lemma 1.1 + `T3, T9`). **(1)** Shift $\#SAT(\varphi_1)-\#SAT(\varphi_2)$ by $+\frac{1}{2}$ and apply $2k$ layers of $\tilde{J}=\begin{pmatrix}1&1\\1&1\end{pmatrix}$: $((\frac{1}{\sqrt{2}}\tilde{J})^{2k})_{0,0}=2^{k-1}$ boosts $2^{-K}$ above $\pm\frac{1}{3}$ at $\deg_{z_i}\le 2$ *(3-wire fanout also gives $\#SAT(\varphi)=\sum_z P_\varphi(z)$ at $\deg_{z_i}\le 2$)*. $\blacksquare$

**Theorem 1.3 `[Proved; (1) Conditional on Subexp-LWE]` (Arguments vs. Proofs).**
1. Under subexp-LWE (`KRR14`), $PrDSPACE(poly(n))\subseteq PrCS\text{-}AM[2]\cap coPrCS\text{-}AM[2]$ ($P/poly$-sound, $2^{poly(n)}$ prover; `Savitch`), containing `PromiseBQP` (`T5`), **`3SAT`, `#3SAT`, and `TQBF`**.
2. Unconditionally (`T3`), if $PH\neq\Sigma_2^p$, any 2-message $(V_+,V_-)$ for an `NP`-hard set has unbounded-prover cheating $>1/3$ infinitely often on `NO`, failing to separate non-`NP`-hard from `NP`/`PSPACE`-complete. $\blacksquare$

---

### 1.2 Algebrization Audit & $k$-Fold Forrelation Communication

For $k\ge 2, N=2^\ell$, $O_m(bin(j-1),x)=\frac{1-f_j(x)}{2}$ ($m=\ell+\lceil\log_2 k\rceil$), $F_N^{(k)}$ tests $\Phi_k(f_1,\dots,f_k):=\langle 0^\ell|H_\ell D_{f_k}H_\ell\cdots D_{f_1}H_\ell|0^\ell\rangle\ge\frac{1}{2}$ vs. $|\Phi_k|\le\frac{1}{100}$ ($H_\ell$ unitary).

**Proposition 2.1 `[Proved]` (Dual `AW09`, `NIH` vs. `NOF`, Equivalence).**
1. *Separation:* Some $(O,\tilde{O})$ obeys $BQP^{\tilde{O}}\supseteq BQP^O\not\subseteq PH^O/poly\supseteq AM^O$ (`T6, 04` Thm D.1).
2. *Inclusion (`NIH`, never `NOF`):* $\tilde{O}_m(u,z')=\sum_{j=1}^k\chi_j(u)\tilde{f}_j(z')$ has **zero cross-terms** $\tilde{f}_i\tilde{f}_j$, so $F_N^{(k)}\in PrAM^{\tilde{O}}$ in time $poly(m)$ **iff** $F_N^{(k)}$ has a $polylog(N)$-cost $k$-party **NIH** $AM_k^{NIH}$ protocol whose local predicates query $\le poly(m)$ points of $\tilde{f}_j$ *(Merlin sends $w,\{\tilde{f}_j(z'^{(t)})\}$; conversely Arthur queries $\tilde{O}_m$)*. Unrestricted $AM_k^{NIH}$ is one-way ($PARITY_N(f_1)$ has $D^{cc}=1$). $\blacksquare$

**Theorem 2.2 `[Proved]` (`KILL` of $k\in\{2,3\}$ Forrelation Bounds).**
1. *(2-Fold — Correcting `05` Thm 1.3):* $BPP_{pub}^{cc}(F_N^{(2)})=\Theta(1)$, $BPP_{priv}^{cc}(F_N^{(2)})=O(\log N)$, $MA^{cc}(F_N^{(2)})=AM^{cc}(F_N^{(2)})=O(1)$.
2. *(3-Fold):* $BPP_{3,pub}^{NIH}(F_N^{(3)})=BPP_{3,priv}^{NIH}(F_N^{(3)})=\Theta(\log N)=\Theta(m)$.

*Proof.* **(1)** Set $u=\frac{1}{\sqrt{N}}H_\ell f_1, v=\frac{1}{\sqrt{N}}f_2\in S^{N-1}$ ($\Phi_2=\langle u,v\rangle$). For 4-wise $r\in\{\pm 1\}^N$ (`AMS96`, seed $O(\log N)$), $X=\langle r,u\rangle,Y=\langle r,v\rangle$ obey $\mathbb{E}[XY]=\Phi_2$, $\mathbb{E}[X^4],\mathbb{E}[Y^4]\le 3$, $\mathbb{E}[X^2Y^2]=1+2\Phi_2^2-2\sum_i u_i^2 v_i^2\le 3$. Clipping $X$ to $[-20,20]$ at $0.01$-grid ($12$ bits) gives $|\mathbb{E}[\hat{X}\hat{Y}-XY]|<0.04$ ($Var\le 4$); $400$ trials cost $O(1)$ public bits ($O(\log N)$ private, Newman).
**(2)** *Upper:* In $\Phi_3=\sum_y u_y f_2(y)v_y$ ($u,v\in S^{N-1}$), w.p. $1/2$ each P1 samples $y^*\sim u^2$ or P3 samples $y^*\sim v^2$ ($p_y=\frac{1}{2}(u_y^2+v_y^2)$), sending $y^*,u_{y^*},f_2(y^*),v_{y^*}$ to $\pm N^{-2}$ ($O(\log N)$ bits); $\widehat{Z}=\frac{u_{y^*}f_2(y^*)v_{y^*}}{p_{y^*}}\in[-1,1]$ has $\mathbb{E}[\widehat{Z}]=\Phi_3$.
*Lower:* For $N=2^{4r},M=2^{2r}=\sqrt{N}$, $S=\{s_0,\dots,s_{2^r-1}\}\subseteq\{0,1\}^{2r},\sigma\in\{\pm 1\}^S,g\in\{\pm 1\}^M$, set $f_1(x_1,u,v)=(-1)^{\langle x_1,s_u\rangle},f_3=\sigma_u f_1,f_2(y_1,w_1,w_2)=g(y_1)$. Then $(u\odot v)(y_1,w_1,w_2)=2^{-2r}\sigma_{u(y_1)}\mathbf{1}[y_1\in S\wedge w_2=0^r]$, giving $\Phi_3=M^{-1/2}\sum_{y\in S}\sigma_y g(y)$. Merging P1,P3 as $(S,\sigma)$ vs. $g$, $\mu_0=Unif$ vs. $\mu_1$ ($\sigma=g|_S$) on $R=\mathcal{A}\times\mathcal{B}$ obeys $|\mu_1(R)-\alpha\beta|=|\mathbb{E}_S[\sum_{\emptyset\neq T\subseteq S}\widehat{A_S}(T)\hat{B}(T)]|\le\sqrt{\alpha}\sqrt{M^{-1/2}\beta}\le N^{-1/8}$ ($\Pr_S[T\subseteq S]\le M^{-|T|/2}$), so $PP^{cc}=\Omega(\log N)$. $\blacksquare$

**Theorem 2.3 `[Proved]` ($k=4$ Alternating-Cut Reduction to $XForr_M$).**
1. Every *contiguous* cut $(f_1,\dots,f_j)\mid(f_{j+1},\dots,f_k)$ collapses to $O(1)$ public bits ($\|\psi_L\|_2=\|\psi_R\|_2=1$).
2. For $k=4,N=2^{4r},M=2^{2r}=\sqrt{N}$, $p=(p_1,p_2)\in(\{0,1\}^{2r})^2$, $\beta(p_2)=(-1)^{\langle p_{2,L},p_{2,R}\rangle}$, and $a,b,c,d\in\{\pm 1\}^M$: $f_1(p)=(-1)^{\langle p_1,p_2\rangle}a(p_2)$, $f_2(p)=(-1)^{\langle p_1,p_2\rangle}\beta(p_2)b(p_1)$, $f_3(p)=(-1)^{\langle p_1,p_2\rangle}\beta(p_2)c(p_1)$, $f_4(p)=(-1)^{\langle p_1,p_2\rangle}d(p_2)$ satisfy **identically** $\Phi_4(f_1,f_2,f_3,f_4)=\Phi_2(a\odot b,c\odot d)=:XForr_M((a,c),(b,d))$.
3. Across $(f_1,f_3)\mid(f_2,f_4)$, $AM^{cc}(XForr_M)=\omega(polylog\, M)\implies\exists O,BQP^O\not\subseteq AM^{\tilde{O}}$ (and $MA^{cc}\implies BQP^O\not\subseteq MA^{\tilde{O}}$).

*Proof.* **(2)** $(f_2\odot M^{-1}H_{4r}f_1)(y_1,y_2)=M^{-1}\beta(y_2)(a\odot b)(y_1)$ and $(f_3\odot M^{-1}H_{4r}f_4)(z_1,z_2)=M^{-1}\beta(z_2)(c\odot d)(z_1)$; since $H_{2r}\beta=\beta$ ($\beta^\top H_{2r}\beta=M$), $\Phi_4=M^{-2}((a\odot b)^\top H_{2r}(c\odot d))M=\Phi_2(a\odot b,c\odot d)$. **(3)** Prop 2.1(2) + tower diagonalization. $\blacksquare$

---

### 1.3 Grand Unification Theorem (`CQ-Turing` + `TFNP` + `CQ-AM`)

**Lemma 3.1 `[Proved]` (`TFNP` Bridge, `T20`).**
*For witness-invariant `det-val` reductions, $P_{det\text{-}val}^{TFNP}=\mathcal{I}$ (witness: valid $((q_j,y_j))_{j\le t}$ outputting $b$); thus no $R\in TFNP\cap FBQP$ is `det-val` Turing-`NP`-hard iff $NP\neq coNP$ (`T1`).* $\blacksquare$

**Theorem 3.2 `[Proved]` (Three-Tier ClassiQuant Taxonomy).**
1. **Tier 1 — $\mathcal{I}_{pr}$ & `TFNP` *(non-`NP`-hard iff $NP\neq coNP$)*:** `Factoring`, `DLP`/membership, `Abelian HSP`, `Pell`, imag.-quad. `PIP`, prime-bit `HSP` (`T12, N1–N3, 01, 03`); `L1` cyclotomic `Module-GapSVP/CVP/SIVP` ($O(kn)$), unique `LWE`/`NTRU`, sparse `GapSIS`, dense `SIS` ($PPP$), **all `BQP`/`L1`-solvable `Decision-LWE` (`Band I`, `L3, 03`)**; semicircle `Dec-OPI` ($P$) & `DQI-Search` ($TFNP\cap FBQP$, `D1, 01`); Clifford, matchgates, $O(\log n)$-tw, poly-dim Lie, odd-$k$ `Forr_k(AC^0)` ($P$), deg-$O(1)$ Spacetime NC-SOS (`T11, 02, 06`).
2. **Tier 2 — $\mathcal{A}_{pr}$/`SZK`/`PrBPP` *(non-smart-Turing `NP`-hard unless $PH=\Sigma_2^p$; $\to$ Tier 1 under `T4`)*:** White-box `Promise-HSP_G` (`01`), `GI`/`LIP` (`T14`), Band-II `LWE`/`GapSVP`/`GapSIS`/`GapSIVP` (`T13, 03`), `SQ`-QML (`T11.5`), even-$k$ `Forr_k(AC^0)`, local Pauli-$L_1$, bounded-rank cubic `QDMC` (`02, 06`), plus *Wave-2 interfaces*: Branch `10` (stabilizer-extent & stoquastic `HHL`) and Branch `07` (GRH-free `PIP`/`Regulator` in `PrSZK`).
3. **Tier 3 — Unconditional `CQ-Turing` *(assuming $NP\not\subseteq BQP$; ZERO GRH or `T4`)*:**
   - *(a) Total:* $P^{NP\cap BQP}\subseteq BQP$; each $L\in P^{NP\cap BQP}$ lies in $P^A$ ($A\in(NP\cap BQP)\setminus NPC_T$), and any computable clocked $\{(V_i,Q_i,T_i)\}\subseteq NP\cap BQP$ embeds into **one** $A_{unif}=\{\langle 1^i,x,1^{T_i(|x|)}\rangle:x\in B_i\}\in(NP\cap BQP)\setminus NPC_T$. Arbitrary-degree **`PIP` lies unconditionally in total $NP\cap BQP$**.
   - *(b) Smart Promise:* Any $\Gamma^{(1)},\dots,\Gamma^{(k)}\in PrNP\cap PrBQP$—including **`Promise-Regulator`** ($R_K\le q-2^{-s}$ vs. $\ge q+2^{-s}$) and **all `BQP`-solvable `Promise-HSP_G`**—give $\Gamma:=\bigoplus_i\Gamma^{(i)}\in(PrNP\cap PrBQP)\setminus PrNPC_{T,smart}$, capturing $PrP_{smart}^\Gamma\subseteq PrBQP$.
   - *(c) Totalization Trap:* $L_{Simon\text{-}NP}=\{\langle C\rangle:\exists s\neq 0^n,C(0^n)=C(s)\}\in NP$ is **Karp-`NP`-complete**.

*Proof of (3).* *(a)* $A=\bigoplus_i B_i\in NP\cap BQP$ gives $P^A\subseteq BQP^A=BQP\not\supseteq NP$ (likewise $A_{unif}$). For **total `PIP`** on $\langle f(x),gens\rangle$: LLL checks irreducibility of $f$ in $P$; prime factors of $|disc(f)|$ are certified via AKS (`T12`) in $NP$ and found via Shor in $BQP$, feeding Chistov (1989) in $P$ to build $O_K$ identically; compact $\alpha\in K^\times$ certifies $\mathfrak{a}=\alpha O_K$ in $NP$ while EHKS/Biasse–Song (`T23`) decides `PIP` in $BQP$ without GRH. *(b)* Compact units have integer index $I\ge 1$ ($R(\eta)=IR_K\ge R_K$), so $\pm 2^{-s-2}$ interval arithmetic puts `Promise-Regulator` in $PrNP\cap PrBQP$ (`T23`); smart `SAT` reductions force $SAT\in BQP$. *(c)* Set $C_\varphi(0^{n+1})=0^{n+1}$, $C_\varphi(1,x)=0^{n+1}$ if $\varphi(x)=1$, else $(b,x)$: $\exists s\neq 0^{n+1},C_\varphi(s)=0^{n+1}\iff\varphi\in 3SAT$. $\blacksquare$

---

## 2. Exact Axiom Usage & Needed Assumptions

- **Unconditional (`[Proved]`):** Lemmas 1.1 & 3.1, Thms 1.2 & 1.3(2) (`T3, T9`), Prop 2.1 (`T6, T24, 04`), Thms 2.2–2.3 (`05`), Thm 3.2(1,2,3c) (`T11–T14, T19–T25, L1–L4, N1–N3, D1`).
- **Isolated Hypotheses:** Subexp-LWE only in Thm 1.3(1); $NP\neq coNP$, $PH\neq\Sigma_2^p$, $NP\not\subseteq BQP$ for non-`NP`-hardness in Tiers 1–3; `T4` only for Tier 2 $\to$ Tier 1 (**zero** GRH or `PGC+PACC`).

---

## 3. Exact Bottleneck / Surviving Frontier

1. **Archimedean Unitary Wall (`Thm 1.2`):** Universal `CQ-AM` must pair $G_t^\dagger G_t=I$ with $\pm 1/poly(n)$ coarse-graining to exclude $2^{-\Theta(n)}$ `PostBQP = PP` gaps.
2. **4-Fold $XForr_M$ Frontier (`Thms 2.2–2.3`):** Black-box `NIH` fails at $k\in\{2,3\}$; blocking $BQP^O\subseteq AM^{\tilde{O}}$ (and $MA^{\tilde{O}}$ via communication) hinges on $AM^{cc}(XForr_M)=\omega(polylog\, M)$.
3. **Polarity Wall (`Thm 3.2(3)`):** Generic `QCA` (`T10.1`) lacks one-sided `PrNP` witnesses (`05` Prop 1.5) to enter Tier 3.

---

## 4. Red-Team Self-Check

- **Relativization & Algebrization:** Checked both `AW09` directions (Prop 2.1); corrected `05` Thm 1.3's parenthetical `MA^cc(F_N^(2))` claim via Thm 2.2(1) ($BPP_{pub}^{cc}(F_N^{(2)})=O(1)$) and Thm 2.3 ($XForr_M$ at $k=4$).
- **Promise Legality & Totality:** Enforced smart queries in Lemma 1.1 & Thm 3.2(3b), proved syntactic totality of `PIP` via LLL + AKS/Shor + Chistov, and proved the Simon Totalization Trap in Thm 3.2(3c).
- **`PH`-Collapse:** Tiers 1–3 trigger zero `PH` collapse; `BHZ` (`T3`) fires only on `PP` overshoot (Thm 1.2) and statistical upgrade of `CS-AM[2]` (Thm 1.3).

---

## 5. External Theorems Cited

1. **Babai–Moran (1988); Savitch (1970):** Parallel `AM` amplification; $PSPACE=DSPACE(poly(n))$.
2. **Kalai–Raz–Rothblum (STOC 2014):** 2-message $DTIME(T)$ delegation under subexp-LWE.
3. **Alon–Matias–Szegedy (1996); Newman (1991):** 4-wise sketches; private-coin conversion.
4. **Lenstra–Lenstra–Lovász (1982); Chistov (1989):** $P$ polynomial factoring; $P$-equivalence of $O_K$ with squarefree discriminant factorization.

---

## 6. Recommended Next Dispatches

1. **$MA^{cc}/AM^{cc}$ on $XForr_M$:** Prove $MA^{cc}(XForr_M)=M^{\Omega(1)}$ on $\Phi_2(a\odot b,c\odot d)$ (Thm 2.3) and test $AM^{cc}(XForr_M)$.
2. **Archimedean Coarse-Grained `AM`:** Test norm-constrained real-sketch protocols losing soundness below $\pm 1/poly(n)$ scale.
3. **Unrestricted Tier-3 Queries:** Test if forbidden-band queries to `Promise-Regulator` or `Promise-Simon` boost $PrP_{unrestricted}^\Gamma$ to $\Delta_2^p$.
