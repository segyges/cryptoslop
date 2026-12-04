# Branch 04 — Compiler Degree Structure, Ladner Splitting, and Advice Barriers

## Executive Verdict: `PROVED` (Models A–D Classified; `SHARPENED REDUCTION`)

- **Model A (`NP ∩ coNP`):** Composing `FP^X` ($X \in \mathcal{I} := NP \cap coNP$) with $Y \in \mathcal{I}$ yields **identically $\mathcal{I}$** ($\mathcal{I}_{pr}$ on legal queries), with zero $\le_T^p$-`NP`-hard sets iff `NP != coNP`.
- **Model B (Two-Oracle `NPI` Trap):** If `P != NP`, an $O(n^2)$-time $H \in P$ splits `SAT` into $A_1, A_2 \in NPI_T$ where `FP^{A_1} -> A_2` decides `SAT` and $P^{A_2} \circ FP^{A_1}$ computes **all of $\Delta_2^p = P^{NP}$**.
- **Model C (`CQ-Turing`):** One shared $A \in NP \setminus NPC_T$ gives $P^A$, avoids $NPC_T$, and escapes $\mathcal{I}$ iff $A \notin coNP$ (`NP != coNP`). `CQ-Turing` implies $BQP \subseteq \Delta_2^p \wedge NP \not\subseteq BQP$; each $L \in BQP$ sits below a non-`NP`-hard $D \in \Delta_2^p$, while $D \in NP$ hits a $\Delta_2^p \setminus NP$ polarity wall.
- **Model D (Offline Advice):** Preprocessing $1^n$ into (`NP`, `coNP`) verifiers gives `NP/poly ∩ coNP/poly` $= \mathcal{I}_{pr}/poly$; Raz–Tal bars $BQP^O \subseteq PH^O/poly$, while `NP ⊆ BQP/poly` yields $PH = \Sigma_3^p$ and `SampBQP` yields $PH = \Sigma_4^p$ (`PGC + PACC`).

---

## 1. Main Findings, Theorems & Self-Contained Proofs

Notation: $\mathcal{I} := NP \cap coNP$, $\mathcal{I}_{pr} := \text{Promise}(NP \cap coNP)$, $NPC_T := \{B \in NP : SAT \le_T^p B\}$, $NPI_T := NP \setminus (P \cup NPC_T)$, $\mathsf{K}(X, Y) := \{(C^X)^{-1}(Y) : C \in FP^X\}$, $\mathsf{T}(X, Y) := \{L(S^Y \circ C^X) : C \in FP^X, S \in P^Y\}$.

### 1.1 Model A: The `NP ∩ coNP` Pipeline

**Theorem A.1 `[Proved]`.**
(1) $\bigcup_{X,Y \in \mathcal{I}} \mathsf{K}(X, Y) = \bigcup_{X,Y \in \mathcal{I}} (P^Y)^X = \mathcal{I}$; any $\mathcal{C} = co\mathcal{C}$ Karp-reducing into $NP$ obeys $\mathcal{C} \subseteq \mathcal{I}$.
(2) For promise $\Pi = (\Pi_1, \Pi_0)$, if $C^\Gamma(x)$ queries only $\Gamma_1 \cup \Gamma_0$ ($\Gamma \in \mathcal{I}_{pr}$) on $\Pi_1 \cup \Pi_0$ and emits $y \in \Lambda_1 \cup \Lambda_0$ ($\Lambda \in \mathcal{I}_{pr}$, $x \in \Pi_1 \iff y \in \Lambda_1$), the composed class is $\mathcal{I}_{pr}$.
(3) $\mathcal{I}$ (and smart $\mathcal{I}_{pr}$) has zero $\le_T^p$-`NP`-hard sets **iff** `NP != coNP`.

*Proof.*
(1) $X=\emptyset, C=id, Y=L$ gives $\supseteq$; $Z := X \oplus Y \in \mathcal{I}$ puts $(P^Y)^X \subseteq P^Z \subseteq P^{\mathcal{I}} = \mathcal{I}$ (`T1`). If $\mathcal{C} = co\mathcal{C}$, $L, \overline{L}$ Karp-reduce into $NP$, so $L \in \mathcal{I}$.
(2) On $\Pi_1 \cup \Pi_0$, querying $0q$ then $1C^\Gamma(x)$ to $\Omega := (0\Gamma_1 \cup 1\Lambda_1, 0\Gamma_0 \cup 1\Lambda_0) \in \mathcal{I}_{pr}$ stays legal, giving $\Pi \in \mathcal{I}_{pr}$ (`T1`).
(3) $(\Leftarrow)$ $NP \subseteq P^L$ ($L \in \mathcal{I}$ or smart $\Pi \in \mathcal{I}_{pr}$) yields $NP \subseteq \mathcal{I} \subseteq coNP$ (`T1`). $(\Rightarrow)$ `NP = coNP` puts $SAT \in \mathcal{I}$. $\blacksquare$

### 1.2 Model B: Two-Oracle `NPI` Join Trap (Explicit Ladner Split)

**Theorem B.1 `[Conditional on P != NP, Proved]`.**
If `P != NP`, an explicit $H \in DTIME(O(n^2))$ gives $A_1 := SAT \cap H, A_2 := SAT \setminus H \in NPI_T$ with $SAT \le_{1\text{-tt}}^p A_1 \oplus A_2$.

*Proof.*
Enumerate OTMs $\{M_e\}_{e \ge 0}$ clocked by $|z|^e + e$ (universal cost $O(2^e(|z|^e+e)^2)$). Set $F[0]=F[1]=0$; for $m \ge 2$, let $r = F[m-1] = 2e + b$ ($b \in \{0,1\}$) and $K(m) := \lfloor \frac{1}{4}\log_2 m \rfloor$. Set $F[m] := r$ if $e > K(m)$; else scan $z$ ($|z|^e + e \le K(m)$), brute-forcing $SAT(z)$ and running $M_e^{\mathcal{O}_b}(z)$ with $\mathcal{O}_b(q) := SAT(q) \wedge [F[|q|] \bmod 2 = 1-b]$ ($|q| \le K(m) < m$) via $F[0..m-1]$ and brute-force $SAT(q)$. Set $F[m] := r+1$ if $\exists z, SAT(z) \neq M_e^{\mathcal{O}_b}(z)$, else $r$; let $H := \{x : F[|x|] \text{ odd}\}$.
- *Time:* $< 2m^{1/4}$ strings $z$ cost $\tilde{O}(2^{K(m)} + 2^e K(m)^2) = \tilde{O}(m^{1/4})$ over $\le K(m)$ queries ($O(m)$ total), giving $F[0..n]$ in $O(n^2)$ time and $A_1, A_2 \in NP$.
- *Sealing & Unboundedness:* $\mathcal{O}_0 = A_1, \mathcal{O}_1 = A_2$ on $\{0,1\}^{<m}$ regardless of $F[\ge m]$. If $F[m] = 2e+b$ ($\forall m \ge m_0$), $A_{b+1} \subseteq \{0,1\}^{<m_0}$ is finite, so $L(M_e^{A_{b+1}}) \in P \neq \{SAT\}$ and some $z$ forces $F[m]=2e+b+1$ once $\max(e,|z|,|z|^e+e) \le K(m)$.
- *Degrees:* Exiting all $2e, 2e+1$ gives $A_1, A_2 \notin NPC_T$; $SAT \le_{1\text{-tt}}^p A_1 \oplus A_2$ via $H \in P$ bars $A_i \in P$. $\blacksquare$

**Theorem B.2 `[Conditional on P != NP, Proved]`.**
For $(A_1, A_2)$ from B.1 (with linear-time exact-length padding $pad(\varphi, 1^T)$, $T \ge |\varphi|+c_0$) and any $A_1', A_2' \in NP$:
(1) $NP \subseteq \mathsf{K}(A_1, A_2) \subseteq \Delta_2^p \cap NP^{A_1}$, and $\overline{SAT} \in \mathsf{K}(A_1', A_2') \implies NP^{A_1'} = \Sigma_2^p$.
(2) $\mathsf{T}(A_1, A_2) = P^{A_1 \oplus A_2} = \Delta_2^p$, and $\mathsf{T}(A_1', A_2') \subseteq \Delta_2^p$.

*Proof.*
(1) Fix $y_1 \in A_2, y_0 \notin A_2$. For $L \le_m^p SAT$ via $g$, $C^{A_1}(x)$ emits $g(x)$ if $g(x) \notin H$, else $y_1/y_0$ via $A_1(g(x))$. Evaluating $y = C^{A_1'}(x)$ and querying/guessing $y \in A_2'$ gives $\mathsf{K}(A_1',A_2') \subseteq \Delta_2^p \cap NP^{A_1'}$; $\overline{SAT} \in NP^{A_1'}$ simulates $\Sigma_2^p = NP^{\overline{SAT}}$ in $NP^{A_1'}$ via yes/no witnesses.
(2) $|C^{A_1'}(x)| \le poly(|x|) \implies \mathsf{T}(A_1', A_2') \subseteq \Delta_2^p$. Conversely, if $D^{SAT}$ decides $L \in \Delta_2^p$ in time $p(n)$, set $T(n) := p(n)+c_0$: if $F[T(n)]$ is odd ($\{0,1\}^{T(n)} \subseteq H$), $C^{A_1}$ runs $D^{SAT}(x)$ via $A_1(pad(\varphi, 1^{T(n)}))$ and emits $0b$; if even ($\{0,1\}^{T(n)} \subseteq \overline{H}$), $C^{A_1}$ emits $1x$ and $S^{A_2}$ runs $D^{SAT}(x)$ via $A_2(pad(\varphi, 1^{T(n)}))$. $\blacksquare$

### 1.3 Model C: Single Shared `NPI` Oracle (`CQ-Turing`)

**Theorem C.1 `[Proved]`.**
For $A \in NP \setminus NPC_T$: (1) if $A \notin P$, $\mathsf{K}(A,A) = \mathsf{T}(A,A) = P^A$, with zero $\le_T^p$-`NP`-hard sets; (2) $P^A \subseteq \mathcal{I} \iff A \in \mathcal{I}$, and if `NP != coNP`, some $A \in NPI_T \setminus coNP$ has $P^A \not\subseteq \mathcal{I}$.

*Proof.*
(1) With $y_1 \in A, y_0 \notin A$, $C^A$ decides $L \in P^A$ and emits $y_1/y_0$; $SAT \le_T^p L \in P^A \implies A \in NPC_T$. (2) `T1` gives $(\Leftarrow)$, $\overline{A} \in P^A$ gives $(\Rightarrow)$; if `NP != coNP`, $SAT = A_1 \cup A_2$ (B.1) gives $A \in \{A_1, A_2\} \setminus coNP$ with $\overline{A} \in P^A \setminus \mathcal{I}$. $\blacksquare$

**Theorem C.2 (`CQ-Turing` Characterization & Barriers) `[Proved]`.**
(1) $(\exists A \in NP \setminus NPC_T, BQP \subseteq P^A) \implies (BQP \subseteq \Delta_2^p \wedge NP \not\subseteq BQP)$.
(2) If $NP \not\subseteq BQP$, $BQP \cap P^{NP \cap BQP} \subseteq \bigcup_{A \in NP \setminus NPC_T} P^A$.
(3) If $BQP \subseteq \Delta_2^p \wedge NP \not\subseteq BQP$, each $L \in BQP$ has $H \in P$ giving $D := L \oplus (SAT \cap H) \in \Delta_2^p$ with $L <_T^p D <_T^p SAT$; yet $D \in NP \iff L \in \mathcal{I}$, and any $A = (B_0 \cap \overline{H}) \cup (SAT \cap H) \notin NPC_T$ ($B_0 \in NP$) forces $B_0 \notin NPC_T$ and collapses $P^A$ to $P^{B_0}$ on wide intervals if $H$ stalls.

*Proof.*
(1) $A \in NP \implies P^A \subseteq \Delta_2^p$; $NP \subseteq BQP \subseteq P^A \implies A \in NPC_T$.
(2) For $B_i \in NP \cap BQP$, $A := \bigoplus_{i=1}^k B_i \in NP$ has $P^A \subseteq BQP^A = BQP \not\supseteq NP$.
(3) $P^L \subseteq BQP^L = BQP \implies SAT \notin P^L$. With $L \in DTIME(2^{n^c})$, run B.1's DP using $K(m) := \lfloor (\frac{1}{4}\log_2 m)^{1/c} \rfloor$: test $SAT(z) \neq M_e^D(z)$ at $2e$ and $D(1z) \neq M_e^L(1z)$ ($|1z|^e+e \le K(m)$) at $2e+1$. Stalling at $2e$ makes $H$ finite ($L(M_e^D) \in P^L \not\ni SAT$); stalling at $2e+1$ makes $\overline{H}$ finite ($D(1z)$ cofinitely equals $SAT(z) \notin P^L$), giving $L <_T^p D <_T^p SAT$ in $O(n^2)$ time. By `T1`, $D \in NP \iff L \in \mathcal{I}$; if $SAT \in P^{B_0}$, $H = \emptyset$ past $m_0$ gives $A \equiv_{fin} B_0 \in NPC_T$. $\blacksquare$

**Theorem C.3 (Separation from Model A & Monotone Camouflage) `[Proved]`.**
(1) Some $O$ has $NP^O \not\subseteq BQP^O$ and $L_\oplus^O \in BQP^O \setminus (NP^O \cup coNP^O)$ with $L_\oplus^O \in P^{O,A}$, $A \in NP^O \setminus (coNP^O \cup NPC_T^O)$.
(2) On $\{0,1\} \times \{0,\dots,M\}^2$ ($M=2^{4n}$), $f(s,0,0)=0$, $f(s,V_0,0)=2V_0-1+s$ ($V_0 \ge 1$), $f(s,0,V_1)=2V_1+s$ ($V_1 \ge 1$), $f(s,V_0,V_1)=2M+1$ ($V_0,V_1 \ge 1$) is monotone with $f \bmod 2 = (\neg s \wedge [V_0 \ge 1]) \vee (s \wedge [V_1 \ge 1])$, and i.i.d. $[V_c \ge 1] \sim Ber(1/2)$, $V_c \mid [V_c \ge 1] \sim Unif\{1,\dots,M\}$ gives $TVD(f(0,V_0,V_1), f(1,V_0,V_1)) = \frac{1}{4M}$.

*Proof.*
(1) Let $O = (G_1, G_2, R)$ with Simon functions $G_i(x,\cdot)$ and generic $R(x,\cdot) : \{0,1\}^{2n} \to \{0,1\}$ (`T7`: $\bigvee_w R(x,w) \in NP^O \setminus BQP^O$). Set $L_i^O := \{x : G_i(x,\cdot) \text{ } 2\text{-to-}1\} \in NP^O \cap BQP^O$ and $A := L_1^O \oplus L_2^O \notin NPC_T^O$; then $L_\oplus^O := L_1^O \triangle L_2^O \in BQP^O \cap P^A$, while $m = poly(n)$ queries to $1$-to-$1$ $G_1(x,\cdot)$ leave $s \notin \{u \oplus v : u,v \text{ queried}\}$ free ($2^n > \binom{m}{2}$), so $L_\oplus^O \notin NP^O \cup coNP^O$.
(2) Monotonicity and parity hold on all cases (`verify_structural_identities.py`); mass for $s=0$ vs $1$ differs only at $1$ ($\frac{1}{4M}$ vs $0$) and $2M+1$ ($\frac{1}{4}$ vs $\frac{1}{4}+\frac{1}{4M}$), giving $TVD = \frac{1}{4M}$. $\blacksquare$

### 1.4 Model D: Offline Compilation (`NP/poly ∩ coNP/poly`)

Preprocessing $1^n$ into valid (`NP`, `coNP`) verifiers on $\{0,1\}^n$ gives `NP/poly ∩ coNP/poly` $= \mathcal{I}_{pr}/poly$ ($\supseteq$ syntactic $\mathcal{I}/poly$).

**Theorem D.1 (Non-Uniform Raz–Tal Barrier) `[Proved]`.**
Some oracle $O$ satisfies $BQP^O \not\subseteq PH^O/poly$ (even for $O$-dependent advice).

*Proof.*
At length $n$, $O_n = (F_x)_{x \in \{0,1\}^n}$ draws i.i.d. $b_x \sim Ber(1/2)$ and $F_x$ ($r = \Theta(n^2)$ $N = 2^{n^2}$-variable Forrelation blocks truncated to `T6` promise bounds, TVD shift $\le 2^n r 2^{-\Omega(N)}$) from $\mathcal{U}$ ($b_x=0$) or $\mathcal{D}$ ($b_x=1$), putting $L^O = \{x : b_x=1\} \in BQP^O$. For $M^O(x,a) \in PH^O$ ($|a| \le p(n)$, $2^n \ge K := p(n)+2$), pick distinct $x_1,\dots,x_K \in \{0,1\}^n$. By Furst–Saxe–Sipser, $E_{a,z}(O) := \bigwedge_{i=1}^K [M^O(x_i,a)=z_i]$ is a depth-$(d+1)$, size-$2^{poly(n)}$ $AC^0$ circuit; a $K$-step hybrid between $\mathcal{P}_z$ and $\mathcal{U}^{\otimes K}$ via Raz–Tal's $\varepsilon_{RT} = 2^{-\Omega(n^2)}$ (`T6`) gives $|\Pr_{\mathcal{P}_z}[E_{a,z}=1] - \Pr_{\mathcal{U}^{\otimes K}}[E_{a,z}=1]| \le K \varepsilon_{RT}$. Averaging over $z \sim Unif(\{0,1\}^K)$ yields $\Pr_{(b,O)}[\forall i, M^O(x_i,a)=b_{x_i}] \le 2^{-K} + K \varepsilon_{RT}$ ($\sum_z E_{a,z}(O) = 1$); union-bounding over $2^{p(n)}$ advices $a$ gives $< 2^{p(n)}(2^{-p(n)-2} + K 2^{-\Omega(n^2)}) < 1/2$, diagonalizing at tower-spaced lengths. $\blacksquare$

**Theorem D.2 (Collapse Profile of Model D) `[Proved]`.**
(1) $BQP \subseteq NP/poly \cap coNP/poly$ is consistent with $BQP = BPP \subseteq P/poly$ and infinite `PH`.
(2) With $NP \subseteq BQP/poly$, it collapses $PH = \Sigma_3^p = \Pi_3^p$.
(3) If $SampBQP \subseteq SampBPP^{\mathcal{I}}/poly$, `PGC + PACC` (`T8`) gives $P^{\#P} \subseteq BPP^{NP}/poly$ and $PH = \Sigma_4^p = \Pi_4^p$.

*Proof.*
(1) Combine Adleman ($BPP \subseteq P/poly$) with Yao/Håstad ($P^O = BQP^O$, infinite $PH^O$).
(2) $\overline{SAT} \in NP/poly$ via $V(\varphi, a_{|\varphi|}, w)$. Checking $a = (a_0,\dots,a_m)$ on $|\varphi| \le m$ is $\Pi_2^p$: soundness $\forall \varphi, \sigma, w\, [\varphi(\sigma)=1 \implies V(\varphi,a,w)=0]$ ($\Pi_1^p$), false-base completeness, and $\forall \varphi, w_0, w_1 \exists w\, [(V(\varphi|_{x_1=0},a,w_0)=1 \wedge V(\varphi|_{x_1=1},a,w_1)=1) \implies V(\varphi,a,w)=1]$ ($\Pi_2^p$), turning $\Pi_3^p = \forall y_1 \exists y_2 (\overline{SAT})$ into $\exists a\, [Valid_{\Pi_2^p}(a) \wedge \forall y_1 \exists y_2 \exists w\, V(g(x,y_1,y_2),a,w)=1] \in \Sigma_3^p$.
(3) $NP^{\mathcal{I}_{pr}/poly} = NP/poly$ with `T8` + `T9` + Sipser–Lautemann gives $\Sigma_3^p \subseteq P^{\#P} \subseteq BPP^{NP}/poly \subseteq \Sigma_2^p/poly \cap \Pi_2^p/poly$ (`PGC + PACC`). Dual $\Sigma_2^p$-verifiers for $\Sigma_3^p$-$SAT$ ($|\Phi| \le m$) check in $\Pi_3^p$ (disjointness $\Pi_2^p$, totality $\Pi_3^p$, $\exists$-self-reduction $\Pi_2^p$, $\Pi_2^p$-base $\Pi_3^p$), putting $\Pi_4^p = \forall y (\Sigma_3^p)$ in $\exists a\, (\Pi_3^p \wedge \Pi_3^p) = \Sigma_4^p$. $\blacksquare$

---

## 2. Exact Axiom Usage & Needed Assumptions

- **Unconditional (`[Proved]`):** A.1 (`T1`), C.1.1, C.2.1, C.3 (`T7`), D.1 (`T6`), D.2.1–D.2.2.
- **Standard Separations:** `P != NP` in B.1–B.2 (`T2`); `NP != coNP` in A.1.3 ($\Leftarrow$), C.1.2; $NP \not\subseteq BQP$ ($+ BQP \subseteq \Delta_2^p$ in C.2.3) in C.2.2–C.2.3.
- **Counting Conjectures (`PGC + PACC`):** Solely in D.2.3 (`T8`, `T9`).

---

## 3. Exact Bottleneck / Surviving Frontier

1. **Closed Loophole (Model B):** Distinct $A_1 \neq A_2 \in NPI_T$ smuggle `NP` (Karp) or $\Delta_2^p$ (Turing); ClassiQuant must stay in $\mathcal{I}$ (**Model A**) or share one $A \in NP \setminus NPC_T$ (**Model C**).
2. **Frontier 1 (`CQ-Structured`):** Non-relativizing methods are required even with advice (D.1), focusing compilation on structured subclasses (`T11`–`T14`, `L1`–`L4`, `D1`).
3. **Frontier 2 (`CQ-Turing` Polarity Wall):** Model C captures $BQP \cap P^{NP \cap BQP} \not\subseteq \mathcal{I}$, but general $\Delta_2^p \setminus NP$ sets lack `NP` witnesses to drop $D \in \Delta_2^p$ into $NP \setminus NPC_T$, while semantic `BQP` lacks `QCA`'s syntactic completeness (`T10`).

---

## 4. Red-Team Self-Check

- **Relativization (`Raz–Tal`):** Checked uniformly (`T6`) and non-uniformly (D.1); our $K$-instance conjunction hybrid against $\mathcal{U}^{\otimes K}$ avoids invalid independence assumptions across $PH^O$ queries.
- **Promise Legality & `PostBQP`:** Enforced legal queries in A.1.2; verified `PromiseBQP` advice cannot sample $2^{-\Omega(n)}$-marginal prefixes without illegal `PostBQP = PP` post-selection.
- **Syntactic vs. Semantic:** Separated semantic `BQP` from `QCA`-complete `PromiseBQP`, and $\mathcal{I}/poly$ from `NP/poly ∩ coNP/poly` $= \mathcal{I}_{pr}/poly$.
- **Monotone Camouflage:** Python Dedekind-downset DP (`verify_structural_identities.py`) uncovered C.3.2, preventing a false decision-tree lower bound in Model C.

---

## 5. External Theorems Cited

1. **Adleman (FOCS 1978):** $BPP \subseteq P/poly$.
2. **Yap (TCS 1983):** $NP \subseteq coNP/poly \implies PH = \Sigma_3^p = \Pi_3^p$ (proved in D.2.2; extends Karp–Lipton 1980).
3. **Sipser (STOC 1983) & Lautemann (IPL 1983):** $BPP \subseteq \Sigma_2^p \cap \Pi_2^p$.
4. **Furst–Saxe–Sipser (1984); Yao (1985); Håstad (1986):** $PH^O/poly \to 2^{poly(n)}$-size $AC^0$ and infinite-$PH^O$ oracles (with Raz–Tal STOC 2019 Forrelation bound).
5. **Simon (FOCS 1994) & BBBV (SICOMP 1997):** Simon's algorithm and $BQP^{BQP} = BQP$.

---

## 6. Recommended Next Dispatches

1. **Natural `CQ-Turing` Candidates:** Test if `D1` (DQI) or solvable-group HSP lies in $P^A$ for a structured $A \in (NP \cap BQP) \setminus coNP$.
2. **Subexponential Advice vs. $T$-Count:** D.1 breaks at $K \approx \sqrt{N}$; test if $t(n)$ $T$-gates (`T11.1`) admit $2^{O(t)}$-advice $\mathcal{I}_{pr}$ compilation with matching Forrelation lower bounds.
3. **Unrestricted vs. Smart Promise Queries:** Test if forbidden-band queries to $\Pi \in \mathcal{I}_{pr}$ make $P_{unrestricted}^{\mathcal{I}_{pr}} = \Delta_2^p$.
