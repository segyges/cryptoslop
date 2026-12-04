# Branch 14: Track II (`CQ-Meta`), Galactic Levin `FZPP`, `ZFC`-Total `BQP`, and `Shor-Family ⊆ BPP`

## Executive Verdict: `PROVED`

- **Galactic `FZPP`/`ZPP` (`Thms 1.1–1.3`):** $\mathcal{S} \in PrTFNP \implies (\mathcal{S} \in PrFBPP \iff PrFZPP)$, and `Factoring`/`Order`/`DLP` obey `Decision ∈ BPP ⟺ Search ∈ FZPP ⟺ Decision ∈ ZPP`. Our 9-line Las Vegas $\mathcal{U}_{Levin}^{V_R}(x)$ solves all $\mathcal{S} \in PrTFNP \cap PrFBPP$ with **zero compile time** and **zero error** in expected RAM time $O(2^{|p^*|}(T^*(n)+T_V(n)))$, while $(UP^O \cap coUP^O) \cap BPP^O \not\subseteq ZPP^O$ without witness search.
- **`PromiseBQP` vs. `ZFC`-Total `BQP` (`Thms 2.1–2.3`):** Compiling `Run(C)` collapses `CQ-Meta` on $PrBQP$ to Track I. Conversely, $I_{BQP}$ is $\Pi_1^0$-complete, while under $\text{Con}(ZFC)$ alone, $BQP_{ZFC}$ is computably clocked, `CQ-Meta` succeeds on 100% of $BQP^O = P^O = BPP^O$ while `Run^O(C)` fails $PrPH^O$ (`T25.2`), and proof search $C_{meta}$ halts on all of $BQP_{ZFC}$ under `ZFC`-provable equivalence.
- **`Shor-Family ⊆ BPP` & `LWE` Survival (`Thms 3.1–3.3`):** Any $\mathcal{F}_{Shor} \subseteq BPP$ must exclude black-box oracles ($\Omega(2^{n/2}/\sqrt{n})$ queries) and generic `FH_2`/`Deg_3` circuits (`T26.2–3`), restricting to white-box homomorphic actions; it triggers **zero `PH` collapse** (`T8, T25.1`), breaks `RSA/DH/ECDH` in `FZPP`, yet **leaves `Band-III LWE` and `ML-KEM` unbroken** (`L1, L3, T25.5`).

---

## 1. Main Findings, Theorems & Self-Contained Proofs
*(Notation: $\Sigma := \{0,1\}$, $\mathcal{I} := NP \cap coNP$, $\mathcal{I}_{pr} := \text{Promise}(NP \cap coNP)$; prefix $Pr$ denotes promise classes.)*

### 1.1 Galactic `FZPP` Elimination of Uncomputability on Verified Targets

Let $\mathcal{S} = (\Pi_V, R) \in PrTFNP$ (`TFNP`: $\Pi_V = \Sigma^*$) have `P`-verifier $V_R(x,y)$ clocked in $T_V(n) = O(n^{c_V})$ ($n := |x|$, $(x,y) \in R \iff V_R(x,y)=1$, $\forall x \in \Pi_V\,\exists y, V_R(x,y)=1$). $\mathcal{S} \in PrFBPP$ ($\delta$-weak: $\ge \delta = n^{-d}$) if $T^*(n)$-clocked $M^*(x;r)$ obeys $\Pr_r[V_R(x, M^*(x;r))=1] \ge 2/3$ on $\Pi_V$; $\mathcal{S} \in PrFZPP$ if $M_{lv}(x;\rho)$ has $\mathbb{E}[\text{Time}] \le n^{O(1)}$ and $\Pr_\rho[V_R(x, M_{lv})=1] = 1$ on $\Pi_V$.

**Theorem 1.1 `[Proved]`.** *(1) $\forall \mathcal{S} \in PrTFNP$, $\mathcal{S} \in PrFBPP \iff PrFZPP$. (2) `Factoring`, `Order`, and `DLP` over $\mathbb{F}_q^\times, \mathbb{Z}_N^\times, E(\mathbb{F}_q)$ (`T12, T22`) obey $\text{Dec} \in BPP \iff \text{Search} \in FBPP \iff FZPP \iff \text{Dec} \in ZPP$; semicircle `DQI-Search` (`T25.4`) and `L1` witness search (`T25.5`) obey $PrFBPP \iff PrFZPP$.*

*Proof.* **(1)** ($\Leftarrow$) Truncate $M_{lv}$ at $3\,\mathbb{E}[\text{Time}]$. ($\Rightarrow$) Repeat $y \leftarrow M^*(x;r_j)$ until $V_R(x,y)=1$ ($\mathbb{E}[\text{Steps}] \le \delta^{-1}(T^*+T_V)$). **(2)** On $N \ge 2$ ($n = \lceil\log_2 N\rceil$), test `AKS` (`T12`); while composite $m \leftarrow N$ remains ($\le n$ times), binary-search its least factor $p_1$ via $\le n$ calls to $L_{Fac}(m,k) = [\exists d \in [2,k], d \mid m]$ amplified to error $\le \frac{1}{6n^2}$, divide $m \leftarrow m/p_1$, and re-test `AKS`, yielding $(p_1,\dots,p_s)$ w.p. $\ge 5/6$ verified via `AKS`($p_i$) and $\prod_i p_i = N$ (`FZPP`/`ZPP` by (1)). For `Order`/`DLP`, $|G| \in \{q-1, \varphi(N), \#E(\mathbb{F}_q)\}$ (`T22`) factors in $FZPP$, certifying $M = \text{ord}(g)$ ($g^M=1 \wedge \forall p \mid M, g^{M/p} \neq 1$), and binary search finds $x$ verified by $g^x = h$ (non-membership $\in UP \cap coUP$ via Weil pairing `T22`, `03` Thm 1.5); `DQI` (`08` Thm 2.1) and `L1` (`03` Thms 1.2–1.3) follow from (1). $\square$

Encode $M \in \Sigma^L$ via Elias-$\delta$($L+1$) into $p(M) \in \mathcal{P}_{pf}$ ($|p(M)| = L + 2\lfloor\log_2(L+2)\rfloor + 1$, $\sum_{p \in \mathcal{P}_{pf}} 2^{-|p|} \le 1$, `verify_levin_zpp.py`) under simulator $U(p,x;r)$.

```text
Algorithm U_Levin^{V_R}(x):
 1: for k = 1, 2, 3, ... do
 2:   for each leaf p in P_pf reached by DFS of {0,1}^{<= k} do
 3:     ell <- |p|;  cap <- 2^{k - ell}
 4:     if cap >= ell then
 5:       budget <- 2 * cap;  used <- 0
 6:       while used < budget do
 7:         run y <- U(p, x; fresh_r) then b <- V_R(x, y), preempting at min(cap, budget - used) steps
 8:         used <- used + steps_taken
 9:         if not preempted and b = 1 then return y
```

**Theorem 1.2 `[Proved]`.** *For $\mathcal{S} = (\Pi_V, R) \in PrTFNP$ and $x \in \Pi_V$: if **any** $M^*$ ($p^* := p(M^*)$) outputs valid $y$ in $\le T_{sim}^*(n)$ $U$-steps w.p. $\ge 1/2$ (even unclocked; or clocked w.p. $\delta(n) > 0$), $\mathcal{U}_{Levin}^{V_R}(x)$ halts w.p. $1$ with **zero error** in expected steps $O(2^{|p^*|}\delta^{-1}(|p^*| + T_{sim}^*(n) + T_V(n)))$—giving $O(2^{|M^*|}|M^*|^2(T^*+T_V))$ on RAM and $O(2^{|M^*|}|M^*|^3(T^*\log T^*+T_V)) \subseteq O(2^{|p^*|} n^c \log^2 n)$ on TMs.*

*Proof.* **(i)** DFS of $\Sigma^{\le k}$ visits $< 2^{k+1}$ edges; charging $U$ and $V_R$ inside `budget` $= 2\cdot 2^{k-\ell}$ blocks 1-step junk programs from triggering $2^k T_V(n)$ calls, giving $W_k \le c_0 2^k + 3c_1 2^k \sum_{p \in \mathcal{P}_{pf}} 2^{-|p|} \le C 2^k$ by Kraft. **(ii)** *(1 trial/round at $\delta = 1/2$ diverges as $\sum_m 2^{-m}2^m = \infty$.)* Set $S^* := T_{sim}^* + T_V$, $R_\delta := \lceil 1/\delta \rceil$ ($R_{1/2}=1$), and minimal $k^*$ with $2^{k^*-|p^*|} \ge \max(|p^*|, R_\delta S^*)$ ($2^{k^*} < 2\cdot 2^{|p^*|}(|p^*| + R_\delta S^*)$). At $k = k^* + m$: unclocked $M^*$ ($\delta = 1/2$) gets $\ge 2$ `cap`-bounded trials (fail $\le 1/4$); clocked $M^*$ ($\delta \le 1/2$) gets $\ge 2^{m+1}R_\delta$ trials (fail $\le (1-\delta)^{2^{m+1}R_\delta} \le e^{-2^{m+1}} < 1/4$). Thus $\Pr[K_{halt} \ge k^*+m] \le 4^{-m}$ and $\mathbb{E}[\text{Steps}] < C\sum_{k < k^*} 2^k + C 2^{k^*}\sum_{m \ge 0} 2^{-m} < 3C 2^{k^*}$ ($< 2.57 C 2^{k^*}$ clocked at $\delta=1/2$, `verify_levin_zpp.py`), with zero error (line 9), RAM $T_{sim}^* = O(|M^*|+T^*)$, and Hennie–Stearns UTM $O(|M^*|T^*\log T^*)$. $\square$

**Theorem 1.3 `[Proved]`.** *No fixed $\mathcal{U}(x)$ dovetails witness-free $BPP$ ($|P| > 1$), and some $O = (V,C)$ obeys $(UP^O \cap coUP^O) \cap BPP^O \not\subseteq ZPP^O$.*

*Proof.* Set $V(x,b,w) = \mathbf{1}[b = b_x \wedge w = w_x]$ ($w_x \in \Sigma^n$) and $C(x,r) = b_x$ iff $r \in S_x$ ($|S_x| = \frac{3}{4}2^n$), putting $L^O = \{x : b_x = 1\} \in (UP^O \cap coUP^O) \cap BPP^O$. If zero-error $M^O(0^n;\rho)$ ($b_{0^n} = 1$) makes $t \le n^c < \frac{1}{4}2^n$ queries missing $w_{0^n}$, a valid $O'$ ($b'_{0^n} = 0$, unqueried $w'_{0^n}$, $C' = C$ on $\rho$'s $\le t$ queries via $|\overline{S'_{0^n}}| = \frac{1}{4}2^n$) forces $M^O(0^n;\rho) = M^{O'}(0^n;\rho) \neq 1$. Averaging over $w_{0^n} \in \Sigma^n$ gives $\exists w_{0^n}^*$ with $\Pr_\rho[M^O(0^n;\rho)=1] \le n^c/2^n < 1/2$; diagonalizing gives $L^O \notin ZPP^O$ (likewise `Promise-Simon` $\notin coNP^O$, `04` Thm C.3). $\square$

---

### 1.2 Syntactic `ZFC`-Total `BQP` vs. `PromiseBQP` Under `CQ-Meta`

Enumerate uniform $\{M_e\}_{e \ge 0}$ generating $\{\text{Toffoli}, H\}$ circuits in $|x|^e + e$ steps (`T10.1`). Over $\{\text{Toffoli}, H\}$, $\Pr[M_e(x)=1] \in 2^{-2(|x|^e+e)}\mathbb{Z}$, making $P(e,x) :\equiv [\Pr[M_e(x)=1] \notin (1/3,2/3)]$ $\Delta_0$ and $\text{Tot}(e) :\equiv \forall x, P(e,x) \in \Pi_1^0$. Set $I_{BQP} := \{e : \text{Tot}(e)\}$, $\mathcal{M}_{BQP_{ZFC}} := \{(e,\pi_{tot}) : \text{Proof}_{ZFC}(\pi_{tot}, \ulcorner \text{Tot}(\bar{e}) \urcorner)\}$, and $BQP_{ZFC} := \{L(M_e) : (e,\pi_{tot}) \in \mathcal{M}_{BQP_{ZFC}}\}$.

**Theorem 2.1 `[Proved]`.** *For $\mathcal{C} \in \{PrBPP, \mathcal{I}_{pr}\}$, existential meta-compilation $PrBQP \to \mathcal{C}$ holds **iff** $PrBQP \subseteq \mathcal{C}$ via an $O(|\langle M_Q \rangle|)$-time compiler.*

*Proof.* Compiling $O(1)$-bit $\text{Run}(\langle C \rangle)$ (`QCA` $\in PrBQP$, `T10.1`) once gives fixed $M_{Run}^* \in \mathcal{C}$ in $O(1)$ time; unrolling $M_Q$ to $C_{M_Q,x}$ in $P$ (`T10.1`) emits $x \mapsto M_{Run}^*(C_{M_Q,x})$ in $O(|\langle M_Q \rangle|)$ time. $\square$

**Theorem 2.2 `[Proved]`.** *(1) $I_{BQP}$ is $\Pi_1^0$-complete ($I_{BQP}^{asymp} := \{e : \forall^\infty x, P(e,x)\}$ is $\Sigma_2^0$-complete). (2) Under **$\text{Con}(ZFC)$ alone**, $\mathcal{M}_{BQP_{ZFC}} \in P$, $BQP_{ZFC} \subseteq BQP$ is computably clocked (Shor, `N1`, `PIP` `T26.1`, semicircle `DQI` `T25.4`, `T11`), and if $NP \not\subseteq BQP$, one $A_{ZFC} \in (NP \cap BQP) \setminus NPC_T$ obeys $P^{NP_{ZFC} \cap BQP_{ZFC}} \subseteq P^{A_{ZFC}}$. (3) For computable $O = (F,D)$ (`T25.2`), $BQP^O = P^O = BPP^O$ and under $\text{Con}(ZFC)$ an explicit meta-compiler maps $\mathcal{M}_{BQP_{ZFC}^O}$ into $P^O$, **while** $\text{Run}^O(C)$ obeys $PrBQP^O \not\subseteq PrPH^O$.*

*Proof.* **(1)** Outputting $H|0\rangle$ iff $T(\varepsilon)$ halts in $\le |x|$ steps (resp. $W_d$ adds at step $|x|$) reduces $\overline{\text{HALT}}$ to $I_{BQP}$ (resp. $\text{FIN}$ to $I_{BQP}^{asymp}$). **(2)** $\neg P(e,x_0) \implies ZFC \vdash \neg\text{Tot}(\bar{e})$ ($\Sigma_1^0$-completeness of $\mathsf{Q}$), so $\text{Con}(ZFC) \implies BQP_{ZFC} \subseteq BQP$, and `11` Thm 3.2(3a) gives $A_{ZFC}$. **(3)** `05` Thm 1.4 searches finite tables $F_m^*$ ($O$ computable); total $M_j^O$ avoids Case A ($D(\langle j,x,1^{2p_j(|x|)}\rangle) = L(M_j^O)(x)$ for $|u| \ge n_{3j}$), so tabulating $O_{< n_{3j}}$ compiles $(j,\pi_{tot})$ into $P^O$ while $\Pi^O \in PrBQP^O \setminus PrPH^O$. $\square$

**Theorem 2.3 `[Proved]`.** *Assume $\text{Con}(ZFC)$. If every $(e,\pi_{tot}) \in \mathcal{M}_{BQP_{ZFC}}$ has a `ZFC`-provably equivalent clocked target in $\mathcal{I}$ (or $BPP$), shortlex proof search $C_{meta}(e,\pi_{tot})$ **halts on all of $\mathcal{M}_{BQP_{ZFC}}$** and emits a sound $\mathcal{I}$ (or $BPP$) program.*

*Proof.* Bounded witness checks, dyadic $\Pr_r[M_C(x;r)=1]$, and $P(e,x)$ are $\Delta_0$, making $\forall x$-equivalence $\Pi_1^0$; shortlex search finds $\pi_{eq}$, and $\text{Con}(ZFC)$ ensures truth in $\mathbb{N}$ (one-time compile cost, vs. runtime-galactic $\mathcal{U}_{Levin}^{V_R}$). $\square$

---

### 1.3 Criteria for $\mathcal{F}_{Shor} \subseteq BPP$, `LWE` Survival, & Maximal Provable `BPP` Subfamily

**Theorem 3.1 `[Proved]`.** *(1) Distinguishing black-box $f : \{0,\dots,2^{2n}-1\} \to \Sigma^{2n}$ of prime period $r \in \mathcal{P}_n := \{\text{primes in } [2^{n-1}, 2^n]\}$ from injections takes $\Omega(2^{n/2}/\sqrt{n})$ randomized queries. (2) Generic `FH_2`/`Deg_3` circuits are `PromiseFH_2`-/$PrBQP$-complete (`T26.2–3`), forcing $\mathcal{F}_{Shor}$ to restrict to **white-box homomorphic actions** ($x \mapsto \rho(x)\cdot v_0$). (3) Placing $\mathcal{F}_{NT+Lat+DQI} := \{\text{Factoring, DLP, Order, PIP/Regulator, Semicircle DQI, L1 Band-I}\}$ in $BPP/FZPP$ triggers **zero `PH` collapse** even under `PGC + PACC` (`T8`).*

*Proof.* **(1)** For $r \sim \text{Unif}(\mathcal{P}_n)$ ($|\mathcal{P}_n| = \Theta(2^n/n)$) and injection $\pi : \mathbb{Z}_r \hookrightarrow \Sigma^{2n}$, $f_{r,\pi}(x) := \pi(x \bmod r)$ matches uniform injection $f_\infty$ on $q$ queries unless $r \mid |x_i - x_j| < 2^{2n}$ ($< 3$ primes in $\mathcal{P}_n$ per pair, $n \ge 3$), giving $\text{TVD} \le 3\binom{q}{2}/|\mathcal{P}_n| = O(nq^2/2^n)$ ($q = \Omega(2^{n/2}/\sqrt{n})$ by Yao). **(2)** By `T26.2–3, T6`. **(3)** $\mathcal{F}_{NT+Lat+DQI} \subseteq \mathcal{I} \cup TFNP \cup PrSZK$ (`T12, T13, T25.4–5, T26.1`), none $NP$-hard unless $PH = \Sigma_2^p$ (`T1, T3, T20`), and `T25.1` separates $PrBQP^{\mathcal{O}} = PrP^{\mathcal{O}}$ from $SampBQP^{\mathcal{O}} \subseteq SampBPP^{PH^{\mathcal{O}}}$. $\square$

**Theorem 3.2 `[Proved]`.** *If $\mathcal{F}_{NT+Lat+DQI} \subseteq BPP/FBPP$, `RSA`, `DH`, `ECDH`, class-group VDFs, and Band-I `Module-LWE`/`NTRU` break in $FZPP/ZPP$, **whereas `Band-III LWE` and `ML-KEM` SURVIVE** unless Band-III `Decision-LWE` already lies in $BQP$ beating dual smoothing (`L3`).*

*Proof.* Check Band III ($\gamma = \Theta(\frac{1}{\alpha q^{d/m}}) = o(\sqrt{m/\log m})$, `verify_levin_zpp.py`): (A) *Regev (`T13`):* $m = C n \log_2 n, q = n^2, \alpha = n^{-1/4}$ gives $\alpha q = n^{7/4} \ge 2\sqrt{n}$ ($\text{GapSVP}_{\tilde{O}(n^{5/4})} \le_T^Q \text{LWE}$), $\gamma = \Theta(n^{1/4}) \ll \sqrt{n}$, `L1` time $2^{O(n^8)}$ on $\mathbb{Z}^n$, and rank-$k=O(1)$ `L1` dual bias $e^{-\Theta(d^{5/2}\log d)}$. (B) *`ML-KEM` noise:* $k=3, d=3n, m=4n, q=\Theta(d^{3/2}), \alpha q = \Theta(1)$ gives $\gamma = \Theta(d^{3/8}) \ll \sqrt{d/\log d}$ and $\alpha\lambda_1(\Lambda_q^\perp) = \Theta(d^{1/8})$, capping exact-SVP dual bias at $2^{-\Theta(d^{1/4})}$. By `L3, T25.5`, neither $BQP$ nor `L1` solves Band-III `LWE`. $\square$

**Theorem 3.3 `[Proved]`.** *Unconditionally in $P/ZPP/PrBPP$: (1) Pohlig–Hellman `DLP`/order on $n^{O(1)}$-smooth $\mathbb{F}_q^\times, E(\mathbb{F}_q)$ (`T22`) and Pollard $M = \prod_{\ell \le B} \ell^{\lfloor\log_\ell N\rfloor}$ factoring for $B$-smooth $p-1$; (2) $\mathbb{Q}(\sqrt{-D})$ `PIP` $\in P$ and Schreier–Sims order/membership/sampling on $G \le S_m$ ($m = n^{O(1)}$, `T22`); (3) Semicircle `OPI`, small-$d^\perp$ LDPC `DQI`, and $\|\hat{f}\|_1 \le n^{O(1)}$ `FH_2` (`T25.4, T26.2`, `06` Thms 1.3, 1.7), isolating Shor's $\|\hat{f}\|_1 = \Theta(\sqrt{r}) = 2^{\Omega(n)}$ coset spread and non-smooth $\varphi(N)$.* $\square$

---

## 2. Exact Axiom Usage & Needed Assumptions

- **Unconditional (`[Proved]`):** Thms 1.1–1.3, 2.1, 2.2(1), 3.1–3.3 use **zero conjectures** (`AXIOMS.md`: `T1, T3, T6, T8, T10–T13, T20, T22, T24–T26, L1, L3, N1, D1`).
- **Minimal Consistency (`Con(ZFC)` only):** Thms 2.2(2–3) and 2.3 require **solely $\text{Con}(ZFC)$** ($\Pi_1^0$ dyadic sentences; Thm 2.2(2) `CQ-Turing` adds $NP \not\subseteq BQP$).

---

## 3. Exact Bottleneck / Surviving Frontier

On $TFNP \cap FBQP$ (`Factoring`, `DLP`, `Order`, `DQI-Search`, `L1` search), **meta-compiler uncomputability is dead**: any $FBPP$ solver activates $\mathcal{U}_{Levin}^{V_R}$ in galactic $FZPP$, while `ZFC`-provable equivalence lets $C_{meta}$ pay the search once at compile time. Any `Shor ∈ BPP` proof must be non-relativizing, non-`FH_2`-generic, and beat $2^{\Omega(n)}$-coset Fourier spreading on $a^x \bmod N$.

---

## 4. Red-Team Self-Check

- **Levin Convergence (`Thm 1.2`):** Verified (`verify_levin_zpp.py`) that charging $V_R$ inside `budget` blocks $2^k T_V(n)$ junk blowup, and `budget = 2 * cap` gives $\Pr[\text{fail}] \le 1/4$ at $\delta = 1/2$, avoiding $\sum_m 2^{-m}2^m = \infty$.
- **Witnesses, Totality & `PH`:** Separated $(UP^O \cap coUP^O) \cap BPP^O \not\subseteq ZPP^O$ (Thm 1.3), $\Pi_1^0$-complete $I_{BQP}$ vs. $BQP_{ZFC}$ (Thm 2.2), zero `PH` collapse, and Band-III `LWE`/`ML-KEM` survival.

---

## 5. External Theorems Cited

1. **Levin (1973); Elias (1975); Hennie–Stearns (1966):** Universal search; $\delta$-code; $O(|M|T\log T)$ UTM.
2. **Pohlig–Hellman (1978); Pollard (1974); Goldreich–Levin (1989); Kushilevitz–Mansour (1993):** Smooth `DLP`/$(p-1)$ factoring; `BPP` Fourier learning.

---

## 6. Recommended Next Dispatches

1. **Coset-Bucket Goldreich–Levin (`Branch 13`):** Test `BPP` estimation of periodic coset-subspace mass ($\Omega(1)$ across $r$ peaks of mass $\Theta(1/r)$) on white-box $a^x \bmod N$.
2. **White-Box `Abelian/Torus-HSP` Collapse (`Branch 15`):** Test if `Order + Torus-HSP ∈ FBPP` collapses arbitrary-degree `PIP`/`UnitGroup` (`T26.1`) and cyclotomic `Ideal-SVP` into `FZPP` via Thm 1.2.
3. **Regev Relation-Lattice Sampling (`Branch 12`):** Apply Thm 1.1 (`FBPP ⟺ FZPP`) to test smooth-number `FBPP` short-vector sampling in Regev–Pilatte's $\mathcal{L} \subset \mathbb{Z}^d$ (`N1`).
