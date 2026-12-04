# Branch 26: Sub-Exponential `CQ-Meta` (`Track 0` + `Track II`), Tight $BPP^{1,cc}(XForr_M) = \Theta(\sqrt{M})$, Exact $SBP^{cc}$ Dichotomy, and $OMA^{cc}$ / Local $AM$ Bounds

## Executive Verdict: `PROVED`

- **Sub-Exponential Levin `FZPP` & Exact `Track 0` Composition Law (`Thms 1.1–1.3`):** Across all of $PrTFNP$, $PrFBPTIME(T(n)) = PrFZPTIME(O(T(n)+T_V(n)))$ for every time-constructible $T(n) \ge n$, and `14`'s **fixed 9-line parameter-free $\mathcal{U}_{Levin}^{V_R}(x)$** (needing neither compile time nor $T(n)$) halts with zero error in expected RAM steps $O(2^{|p^*|}(|p^*|+T^*(n)+T_V(n)))$ across `BPP`, `BPQP`, $L_n[\alpha]$, and `BPSUBEXP`. For `Track 0` compilers, `BPQP` is closed under unrestricted smart Turing reductions (`QP ∘ QP = QP`), whereas `SUBEXP` requires **bounded output instance size** ($|y| = O(n)$ for $2^{o(m)}$; $|y| \le n^d$ with $d\beta < 1$ for $2^{m^\beta}$ and $L_N[\beta] = 2^{\tilde{\Theta}(m^\beta)}$): `QP`-output $\circ\, 2^{m^\beta}$ blows up to $2^{2^{\beta(\log n)^a}} \gg 2^n$, and `SUBEXP`-output $\circ$ `SUBEXP` ($2^{\sqrt{n}}, 2^{\sqrt{m}}$) unconditionally escapes $PSPACE$ in 1 stage and $BPTIME(2^{O(n)})$ in 2 stages via the Space Hierarchy Theorem.
- **Sharp Moment Bound & Tight $BPP^{1,cc}(XForr_M) = \Theta(\sqrt{M})$ (`Lemma 2.1, Thms 2.2–2.3`):** Via exponential generating functions on `21` Lemma 1.3(3), we shave $\sqrt{\ell}^k$ to prove $|K_{S,T}| \le (C'_\rho\sqrt{k\ell/M})^k$ ($k \ge \ell \ge 1, C'_\rho < 10.5$), matching isotropic Wick asymptotics $k!(\frac{2\rho}{\pi\sqrt{M}})^k$ at $\ell=k$. Asymmetric hypercontractivity + Parseval then give $|\mu_1(A\times B)-\mu_0(A\times B)| \le \frac{1}{4}\alpha\sqrt{\beta}$ whenever $\ln(e/\alpha) \le c_0\sqrt{M}$ (**uniformly over all $\beta \in (0,1]$**), sealing **$BPP_{pub}^{1,cc}(XForr_M) = BPP_{priv}^{1,cc}(XForr_M) = \Theta(\sqrt{M})$**.
- **Exact $SBP^{cc}$ $M^{1/4}$ Dichotomy & `Gap-Hamming` Barrier (`Thm 2.4`):** We refute `21` Dispatch #1's $\max_{k\ge 1}(CL^2/\sqrt{kM})^k \le \exp(O(L^4/M))$ claim at $k=1$ (where degree-$(1,1)$ equals $\Theta(L^2/\sqrt{M})\alpha\beta$) and prove distributional **$D_{SBP}^{\mu_1,\mu_0}(XForr_M) = \Theta(M^{1/4})$**. Although $\Phi_2(u,v)$ is invariant under $\mathrm{GL}_m(\mathbb{F}_2) \ltimes \mathbb{F}_2^{2m}$, both bent `MM NO` ($\Phi_2 = 0$) and dual-subspace juntas $(U, U^\perp)$ ($|\Phi_2| = M^{-1/2} \;\forall \dim U \in [0,m]$) satisfy $\Pr_{NO}[R_s] \ge 2^{-O(\log^2 M)} \gg 2^{-\Theta(s)} = \Pr_{\mu_1}[R_s]$, defeating all isotropic-subcube $SBP^{cc}$ protocols and isolating a two-way `Gap-Hamming` ($N=\frac{1}{2}\sqrt{M}$) barrier inside $(\mu_1,\mu_0)$.
- **Unconditional $OMA^{cc}$ & Bounded-Query $AM$ Bounds (`Thms 3.1–3.2`):** We prove **$OMA^{cc}(XForr_M) = \Omega(M^{1/4})$** (quadratically beating $MA^{cc}$'s $\Omega(M^{1/8})$ and sealing $BQP^O \not\subseteq OMA^{\tilde{O}} \cup coOMA^{\tilde{O}}$), $q = M^{\Omega(1)}$ for adaptive Boolean $AM^O$ ($c = M^{o(1)}$; $q = \Omega(M^{1/4})$ at $c=\infty$), $q = \tilde{\Omega}(\sqrt{M})$ for query-nonadaptive $AM^{\tilde{O}}$ ($c=\infty$), and $\ell_{idx} \ge \frac{1}{2}\log_2 M - O(\log(qn\log|\mathcal{R}|))$ query-steering witness bits for adaptive $AM^{\tilde{O}}$.

---

## 1. Main Findings, Theorems & Self-Contained Proofs

*(Notation: $\Sigma := \{0,1\}$, prefix $Pr$ denotes promise classes, $M = 2^m$, $(H_m)_{x,y} = M^{-1/2}(-1)^{x\cdot y}$ on $\mathbb{F}_2^m$, and $XForr_M((a,c),(b,d)) := \Phi_2(a\odot b, c\odot d) = \frac{1}{M}(a\odot b)^\top H_m(c\odot d)$ with $YES = \{\Phi_2 \ge \frac{1}{2}\}$, $NO = \{|\Phi_2| \le \frac{1}{100}\}$. Verified in `verify_subexp_and_xforr.py`.)*

### 1.1 Universal Sub-Exponential Levin `FZPP` & Exact `Track 0` Composition Law

Let $\mathcal{S} = (\Pi_V, R) \in PrTFNP$ have deterministic verifier $V_R(x,y)$ clocked in $T_V(n) = O(n^{c_V})$ ($n := |x|$, rejecting $|y| > n^{c_w}$ in $O(n^{c_w})$ steps) with $\forall x \in \Pi_V\,\exists y \in \Sigma^{\le n^{c_w}}, V_R(x,y)=1$, and $V_R(x,y)=1 \implies (x,y)\in R$. Recall `14` §1.1's Elias-$\delta$ prefix-free dovetailer $\mathcal{U}_{Levin}^{V_R}(x)$, preempting `U(p, x; fresh_r)` and `V_R(x, y)` together under step budget `2 * 2^{k - |p|}`.

**Theorem 1.1 `[Proved]` (Parameter-Free Zero-Error Equivalence Across All `Track 0` Runtimes).**
1. *For every $\mathcal{S} = (\Pi_V, R) \in PrTFNP$ and time-constructible $T(n) \ge n$, $\mathcal{S} \in PrFBPTIME(T(n)) \iff \mathcal{S} \in PrFZPTIME(O(T(n)+T_V(n)))$ (for $(\Rightarrow)$, $T(n)$ need not be time-constructible or clocked).*
2. *The **single fixed 9-line algorithm $\mathcal{U}_{Levin}^{V_R}(x)$** (`14` §1.1, independent of $T$) halts w.p. $1$ with **zero error** on $\Pi_V$ and achieves, for **every** $M^*$ ($p^* := p(M^*)$) outputting valid $y$ in $\le T_{sim}^*(n)$ $U$-steps w.p. $\ge \frac{1}{2}$ (even unclocked or with uncomputable $T^*$): $\mathbb{E}[\mathrm{Steps}(\mathcal{U}_{Levin}^{V_R}(x))] \le O(2^{|p^*|}(|p^*| + T_{sim}^*(n) + T_V(n)))$, giving $O(2^{|M^*|}|M^*|^2(T^*(n)+T_V(n)))$ on RAM and $O(2^{|M^*|}|M^*|^3(T^*(n)\log T^*(n)+T_V(n)))$ on TMs—preserving $FZPP$, $FZPQP$, $L_n[\alpha]$, and $FZPSUBEXP$.*

*Proof.* **(1)** ($\Leftarrow$) Halt at $3\,\mathbb{E}[\mathrm{Steps}]$. ($\Rightarrow$) Repeat clocked $M^*(x;r_j)$ until $V_R(x,y)=1$ ($\le \frac{3}{2}(T+T_V)$ expected steps); if unclocked, apply (2). **(2)** Preempting $U$ and $V_R$ under `min(cap, budget - used)` caps junk outputs $|y| \le 2^{k-\ell}$ so phase-$k$ work obeys $W_k \le C 2^k$ by Kraft ($\sum_{p\in\mathcal{P}_{pf}} 2^{-|p|} \le 1$). Valid outputs satisfy $|y| \le n^{c_w}$, so $M^* + V_R$ finishes in $S^*(n) := T_{sim}^*(n) + T_V(n)$ steps w.p. $\ge \frac{1}{2}$. Minimal $k^*$ with $2^{k^*-|p^*|} \ge \max(|p^*|, S^*(n))$ gives $2^{k^*} < 2\cdot 2^{|p^*|}(|p^*|+S^*(n))$, $\ge 2$ trials at $k = k^*+m$ (fail $\le 4^{-1}$), and $\mathbb{E}[\mathrm{Steps}] < C\sum_{k<k^*} 2^k + C 2^{k^*}\sum_{m\ge 0} 4^{-m} 2^{m+1} \le 5C 2^{k^*}$; Hennie–Stearns adds $\log T^*(n)$ (`(\log n)^c` on `QP`, $n^\alpha$ on $2^{n^\alpha}$). $\blacksquare$

**Corollary 1.2 `[Proved]`.** *For non-decreasing time-constructible $T(n) \ge n$, if `Decision` for `Factoring`, `Order`, or `DLP` over $\mathbb{F}_q^\times, \mathbb{Z}_N^\times, E(\mathbb{F}_q)$ (`T12, T22`) lies in $BPTIME(T(n))$, then `Search` lies in $FZPTIME(O(n^2\log n\cdot T(2n+4) + n^{O(1)}))$ (`Decision` in $ZPTIME$), preserving `QP`, $L_N[\alpha]$, and $2^{o(n)}$.*

*Proof.* Binary-search $\le n$ prime factors via $\le n$ calls to $O(\log n)$-amplified $L_{Fac}(m,k)$ (`|(m,k)| \le 2n+4`) plus AKS/Schoof/Weil-pairing (`14` Thm 1.1(2)) and apply Theorem 1.1(1). $\blacksquare$

**Theorem 1.3 `[Proved]` (Exact `Track 0` Compiler Composition Law & Super-Exponential Trap).**
*Let $\mathcal{C}$ be a smart $T_1(n)$-time randomized Turing reduction on $|x|=n$ (error $\le \frac{1}{6}$) making $q(n) \le T_1(n)$ queries of bit-length $\le S_1(n)$ ($\le T_1(n)$) to $\Lambda \in PrBPTIME(T_2(m))$ ($T_2$ non-decreasing), yielding runtime $O(T_1(n) + q(n)(\log q(n)+1)T_2(S_1(n)))$ via majority amplification:*
1. **`QP ∘ QP = QP`:** *If $T_1(n) \le 2^{(\log n)^a}$ and $T_2(m) \le 2^{(\log m)^b}$, even for $S_1(n) \le T_1(n)$, runtime is $2^{O((\log n)^{ab})} \in PrBPQP$.*
2. **Bounded-Output `SUBEXP` Law:** *If $T_1(n) = 2^{o(n)}$: (i) $S_1(n) = O(n)$ and $T_2(m) = 2^{o(m)}$ stay in $2^{o(n)}$; (ii) $S_1(n) \le c n^d$ with $T_2(m) = 2^{m^{o(1)}}$ stays in $2^{n^{o(1)}}$, whereas $T_2(m) = 2^{m^\beta}$ or $L_N[\beta] = 2^{\tilde{\Theta}(m^\beta)}$ ($m = \lceil\log_2 N\rceil, \beta \in (0,1)$) stays in $2^{o(n)}$ **iff $d\beta < 1$** (failing at $d=2,\beta=\frac{1}{2}$).*
3. **Unrestricted-Output Blowup & Space-Hierarchy Escape:** *(i) If $S_1(n) = 2^{(\log n)^a}$ ($a > 1$) and $T_2(m) = 2^{m^\beta}$ ($\beta \in (0,1)$), $T_2(S_1(n)) = 2^{2^{\beta(\log n)^a}} \gg 2^n$. (ii) For every $\alpha,\beta \in (0,1)$, explicit deterministic $O(2^{n^\alpha})$-time $C_1$ ($|C_1(x)| = \Theta(2^{n^\alpha})$) and $\Lambda \in DTIME(O(2^{m^\beta}))$ satisfy $C_1^{-1}(\Lambda) \notin DSPACE(O(2^{n^\gamma})) \supseteq BPTIME(2^{n^\gamma})$ ($\forall \gamma < \alpha$, escaping $PSPACE$); composing **two** $O(2^{\sqrt{\cdot}})$ Karp reductions escapes $DSPACE(O(2^n)) \supseteq BPTIME(2^n)$!*

*Proof.* **(1)–(2)** Direct substitution ($\ln N = \Theta(m) \implies L_N[\beta] = 2^{\tilde{\Theta}(m^\beta)}$). **(3)** For $a>1$, $\beta(\log n)^a > \log_2 n$. Since $BPTIME(s(n)) \subseteq DSPACE(O(s(n)))$ (looping over $r \in \Sigma^{s(n)}$ with an $s(n)$-bit counter), the Space Hierarchy Theorem gives $L_* \in DSPACE(2^{\frac{\beta}{2}n^\alpha}) \setminus DSPACE(O(2^{n^\gamma}))$, decidable in $DTIME(2^{c\cdot 2^{\frac{\beta}{2}n^\alpha}}) \subseteq DTIME(2^{2^{\beta n^\alpha}})$. Setting $C_1(x) := \langle x, 1^{\lceil 2^{n^\alpha}\rceil}\rangle$ and $\Lambda := \{\langle x, 1^k\rangle : k \ge 2^{|x|^\alpha} \wedge x \in L_*\} \in DTIME(O(2^{m^\beta}))$ yields $C_1^{-1}(\Lambda) = L_* \notin BPTIME(2^{n^\gamma})$. Padding $L_{**} \in DSPACE(2^{\frac{1}{4}2^{\frac{1}{2}\sqrt{n}}}) \setminus DSPACE(O(2^n))$ twice via $x \mapsto 1^{2^{\sqrt{n}}} \mapsto 1^{2^{2^{\frac{1}{2}\sqrt{n}}}}$ escapes $BPTIME(2^n)$. $\blacksquare$

---

### 1.2 Sharp Moment Bound, Tight $BPP^{1,cc}(XForr_M) = \Theta(\sqrt{M})$, & Exact $SBP^{cc}$ Dichotomy

Fix $\rho := \frac{9}{10}$, $\mu_0 := \mathrm{Unif}$, and $\mu_1$ from `21` §1.2 ($X,Z \sim \mathcal{N}(0,I_M)$, $Y = \rho H_m X + \sqrt{1-\rho^2}Z$, $u=\mathrm{sgn}(X), v=\mathrm{sgn}(Y)$, $\mu_1(YES) > \frac{1}{9}$, $\mu_0(\overline{NO}) \le 2e^{-M/20000}$).

**Lemma 2.1 `[Proved]` (Sharp Moment Bound).** *For $K_{S,T} := \mathbb{E}_{\mu_1}[u^S v^T]$ with $k = \max(|S|,|T|) \ge \ell = \min(|S|,|T|) \ge 1$:*
$$|K_{S,T}| < \rho^k \qquad\text{and}\qquad |K_{S,T}| \le \left(C'_\rho \sqrt{\frac{k\ell}{M}}\right)^{\!k}, \qquad C'_\rho := \frac{2 e^{3/2} \rho}{\sqrt{\pi(1-\rho^2)}} < 10.5.$$
*On isotropic $S\times T$ ($|S|=|T|=k$), $K_{S,T} = (1+o(1))k!(\frac{2\rho}{\pi\sqrt{M}})^k$, proving tightness at both $\ell = k$ and $\ell = 1$ (shaving $\sqrt{\ell}^k$ from `21` Lemma 1.3(3)).*

*Proof.* Assume $k = |S| \ge \ell = |T| \ge 1$. By `21` Lemma 1.3(3)'s integral formula with $|\psi^{(r)}|_\infty \le \frac{(2c_\rho)^r\Gamma(r/2)}{\pi}$ ($c_\rho = (2(1-\rho^2))^{-1/2}, C_\rho = \frac{2\rho}{\sqrt{\pi(1-\rho^2)}}$):
$$|K_{S,T}| \le \left(\frac{C_\rho}{\sqrt{M}}\right)^{\!k} \sum_{\alpha_1+\dots+\alpha_\ell=k} \frac{k!}{\alpha_1!\cdots\alpha_\ell!}\prod_{\alpha_j\ge 1}\frac{\Gamma(\alpha_j/2)}{\pi} = \left(\frac{C_\rho}{\sqrt{M}}\right)^{\!k} k!\,[z^k]\left(1 + \sum_{r=1}^\infty a_r z^r\right)^{\!\ell}, \quad a_r := \frac{\Gamma(r/2)}{\pi r!}.$$
For $r = 2s \ge 2$, $(2s)! \ge 2^s s!\,s! \implies a_{2s} = \frac{(s-1)!}{\pi(2s)!} < \frac{(1/2)^s}{s!} \le [z^{2s}]e^{z+z^2/2}$; for $r = 2s+1 \ge 1$, $a_{2s+1} = \frac{1}{\sqrt{\pi}(2s+1)4^s s!} < \frac{(1/2)^s}{s!} \le [z^{2s+1}]e^{z+z^2/2}$. Setting $z := \sqrt{k/\ell} \ge 1$ in $k!\,z^{-k}e^{\ell(z+z^2/2)}$ gives $\ell(z+z^2/2) = \sqrt{k\ell}+\frac{k}{2} \le \frac{3}{2}k$ and $k!\,z^{-k}e^{3k/2} \le (e^{3/2}\sqrt{k\ell})^k$. On isotropic $S\times T$ ($k \ll M^{1/3}$), $\mathbb{E}[\prod_{y\in T}\mathrm{sgn}(Y_y)\mid X_S] = (1+o(1))(\sqrt{\frac{2}{\pi}}\frac{\rho}{\sqrt{M}}\sum_{x\in S}X_x)^k$, leaving $k!\prod_{x\in S}\mathbb{E}|X_x| = k!(\frac{2\rho}{\pi\sqrt{M}})^k$. $\blacksquare$

**Theorem 2.2 `[Proved]` (One-Sided Asymmetric Rectangle Bound).** *Set $c_0 := 5\times 10^{-7}$. For $M = 2^m \ge 2^{36}$ and $R = A\times B \subseteq \{\pm 1\}^{2M}\times\{\pm 1\}^{2M}$ ($\alpha = \mathbb{E}[A] > 0, \beta = \mathbb{E}[B] \ge 0$) with $L_A := \ln(e/\alpha) \le c_0\sqrt{M}$ (and **arbitrary** $\beta \in [0,1]$): $|\mu_1(A\times B) - \mu_0(A\times B)| \le \frac{1}{4}\alpha\sqrt{\beta}$.*

*Proof.* Set $D := \max(20L_A, 120)$. *Tail ($|S|+|T| > D$):* Lemma 2.1 + Parseval give $\le \rho^{D/2}\sqrt{\alpha\beta} < 0.022\,\alpha\sqrt{\beta}$ both for $L_A \ge 6$ ($\alpha\sqrt{\beta}e^{-1/2}(\rho^{10}e^{1/2})^{L_A}$) and $L_A < 6$ ($e^{5/2}\rho^{60}\alpha\sqrt{\beta}$). *Body ($2 \le d = k+\ell \le D, k \ge \ell \ge 1$):* Always $\|B^{=d}\|_2 \le \sqrt{\beta}$. If $L_A \ge 6$, `21` Lemma 1.3(2) gives $\|A^{=d}\|_2 \le \alpha(\frac{22eL_A}{d})^{d/2} \le \alpha(\frac{22ec_0\sqrt{M}}{k+\ell})^{(k+\ell)/2}$; multiplying by $(C'_\rho\sqrt{k\ell/M})^k$ and noting $\ell \le \frac{d}{2} \le 10c_0\sqrt{M} < \sqrt{M}$ yields $Q(k,\ell,M) := \frac{(k\ell)^{k/2}}{(k+\ell)^{(k+\ell)/2}M^{(k-\ell)/4}} = (\frac{k}{k+\ell})^{k/2}(\frac{\ell}{\sqrt{M}})^{(k-\ell)/2}(\frac{\ell}{k+\ell})^{\ell/2} < 1$, so summing both orderings gives $\le \alpha\sqrt{\beta}\sum_{k\ge 1}2k(\sqrt{22ec_0}C'_\rho)^k < 0.13\,\alpha\sqrt{\beta}$. If $L_A < 6$ ($M \ge 2^{36}$), $\|A^{=d}\|_2 < e^{5/2}\alpha$ gives body $\le e^{5/2}\alpha\sqrt{\beta}\sum_{k=1}^{120}2k(60 C'_\rho 2^{-18})^k < 0.06\,\alpha\sqrt{\beta}$. $\blacksquare$

**Theorem 2.3 `[Proved]` (Tight One-Way Complexity).** *$BPP_{pub}^{1,cc}(XForr_M) = BPP_{priv}^{1,cc}(XForr_M) = \Theta(\sqrt{M})$.*

*Proof.* Upper bounds hold by `21` Thm 1.2(2). For $M \ge 2^{36}$, amplify a cost-$C$ one-way protocol $90$-fold (`MAJ`, cost $C' = 90C$, error $< 0.007$) and fix coins to get $F(x,y) = \sum_{m\in\Sigma^{C'}} A_m(x)B_m(y)$ ($\sum_m \alpha_m = 1$) with $\mu_1(F=1) > 0.99\cdot\frac{1}{9} = 0.11$ and $\mu_0(F=1) < 0.01$. Set $\delta := 2^{-C'-6}$: $\sum_{\alpha_m<\delta}\mu_1(A_m\times B_m) \le 2^{C'}\delta < 0.016$. If $C' + 6 \le c_0\sqrt{M}$, Theorem 2.2 + Cauchy–Schwarz give $0.11 < \mu_1(F=1) < 0.016 + 0.01 + \frac{1}{4}\sqrt{\mu_0(F=1)} < 0.051$, contradiction. $\blacksquare$

**Theorem 2.4 `[Proved]` (Distributional $SBP^{cc}$ $\Theta(M^{1/4})$ vs. Worst-Case Subcube Defeat).**
1. *(Distributional Tightness & Dispatch #1 Refutation):* At $s = \lceil 4M^{1/4}\rceil$, $R_s$ (`21` Prop 1.5) has $D_{1,1}(R_s) = \frac{2\rho s^2}{\pi\sqrt{M}}\mu_0(R_s) \ge \frac{28.8}{\pi}\mu_0(R_s)$ (refuting $\max_{k\ge 1}(CL^2/\sqrt{kM})^k \le \exp(O(L^4/M))$ at $k=1$), giving $D_{SBP}^{\mu_1,\mu_0}(XForr_M) = \Theta(M^{1/4})$.
2. *($\mathrm{GL}_m(\mathbb{F}_2)\ltimes\mathbb{F}_2^{2m}$ Invariance vs. Worst-Case Defeat):* For any $A \in \mathrm{GL}_m(\mathbb{F}_2)$ and $\xi,\eta \in \mathbb{F}_2^m$, $\tilde{u}_x = (-1)^{(Ax)\cdot\eta}u_{Ax\oplus\xi}$, $\tilde{v}_y = (-1)^{\xi\cdot(A^{-\top}y)\oplus\xi\cdot\eta}v_{A^{-\top}y\oplus\eta}$ preserves $\Phi_2(\tilde{u},\tilde{v}) = \Phi_2(u,v)$. Yet for **every** isotropic $S \perp T$ ($(\log M)^3 \le s \le \frac{1}{2}\sqrt{M}$): (i) for **every** $d$-subspace $U \le \mathbb{F}_2^m$ ($d \in [0,m]$), $U$-invariant $u$, and $U^\perp$-invariant $v$, Poisson summation gives $|\Phi_2(u,v)| = M^{-1/2}$ (`NO`), while random $(d,U,g,h)$ gives $\Pr_{NO}[R_s] \ge 2^{-\frac{1}{4}(\log_2 M)^2 - O(\log\log M)} \gg 2^{-2s}\exp(O(s^2/\sqrt{M})) = \Pr_{\mu_1}[R_s]$ (`21` Prop 1.1(3)'s bent `MM NO` likewise achieves $\Pr_{A,\xi,\eta}[R_s] \ge 2^{-O(\log^2 M)}$); (ii) on $S_0 \perp T_0$ ($N = \frac{1}{2}\sqrt{M}$), $\mathrm{Cov}_{\mu_1}(\frac{\langle a|_{S_0},b|_{S_0}\rangle}{\sqrt{N}}, \frac{\langle c|_{T_0},d|_{T_0}\rangle}{\sqrt{N}}) = \frac{\rho}{\pi}$, embedding two-way `Gap-Hamming` on $N$ bits.

*Proof.* **(1)** `21` Thm 1.6 + sending $(a|_S,c|_T)$ ($2s$ bits) and testing $u|_S = v|_T = \mathbf{1}_s$. **(2)** Substitute $x' = Ax\oplus\xi, y' = A^{-\top}y\oplus\eta$. Since $\mathrm{supp}(H_m v) \subseteq U$ and $u|_U \equiv u(0)$, $\Phi_2(u,v) = \frac{u(0)|U|}{M^{3/2}}\sum_{y\in U^\perp}v(y) = \frac{u(0)v(0)2^d 2^{m-d}}{M^{3/2}} = \pm M^{-1/2}$; $S \perp T \implies \exists U$ with $\mathrm{span}(S) \subseteq U \subseteq \mathrm{span}(T)^\perp$ w.p. $\ge \frac{1}{m+1}\binom{m}{\dim\mathrm{span}(S)}_2^{-1}$. $\blacksquare$

---

### 1.3 Unconditional Lower Bounds for Online $OMA^{cc}$ & Bounded-Query $AM$

**Theorem 3.1 `[Proved]` ($OMA^{cc}$ Bound & Algebrization Seal).** *$OMA^{cc}(XForr_M) = \Omega(M^{1/4})$, and some Boolean $O$ gives total $L^O \in BQP^O \setminus (OMA^{\tilde{O}} \cup coOMA^{\tilde{O}})$ over $\mathbb{Z}$ and all $\mathbb{F}_q$.*

*Proof.* Repeat a cost-$C$ $OMA^{cc}$ check ($m_0+m_1 \le C$) $R := 12(C+4)$ times (`MAJ`) for fixed $w \in \Sigma^{m_0}$ (Alice sends $M_1 = Rm_1 \le 12C(C+4)$ bits; per-$w$ soundness $\le 2^{-2C-8}$). Drawing $w \sim \mathrm{Unif}(\Sigma^{m_0})$ gives $\mathbb{E}_{w,r}[\mu_1(F_{w,r}=1)] > 0.11\cdot 2^{-m_0}$ and $\mathbb{E}_{w,r}[\mu_0(F_{w,r}=1)] \le 2^{-2C-8} + 2e^{-M/20000}$. If $M_1 + C + 8 \le c_0\sqrt{M}$ ($M \ge 2^{36}$), applying Theorem 2.2 ($\delta = 2^{-M_1-C-8}$) per $(w,r)$ and averaging via Cauchy–Schwarz + Jensen yields $0.11\cdot 2^{-m_0} < 2^{-C-7} + \frac{1}{4}(2^{-C-4} + \sqrt{2}e^{-M/40000}) < 0.08\cdot 2^{-C}$, contradicting $m_0 \le C$. Diagonalize as in `21` Thm 1.7. $\blacksquare$

**Theorem 3.2 `[Proved]` (Local $AM^O$ & Bounded-Query $AM^{\tilde{O}}$ Bounds on $F_N^{(4)}$, $N=M^2, n=2\log_2 M+2$).**
1. *(Adaptive Boolean $AM^O$):* Witness length $c$ and $q$ adaptive Boolean queries obey $2^{c+q} = 2^{M^{\Omega(1)}}$ ($q = M^{\Omega(1)}$ whenever $c = M^{o(1)}$; $q = \Omega(M^{1/4})$ at $c=\infty$).
2. *(Query-Nonadaptive $AM^{\tilde{O}}$, $c=\infty$):* If $z^{(1)}(r),\dots,z^{(q)}(r)$ depend only on $r$, then $q B_{ans} = \Omega(\sqrt{M})$ ($B_{ans} = O(nB)$ over $\mathbb{Z}$ or $\lceil\log_2|\mathbb{F}_{p'}|\rceil$ over $\mathbb{F}_{p'}$), forcing $q = \tilde{\Omega}(\sqrt{M})$.
3. *(Adaptive $AM^{\tilde{O}}$ Steering Entropy):* If $z^{(t)}(r,w)$ depends on $\le \ell_{idx}$ bits of $w$ ($|w|=c$ arbitrary), then $2^{\ell_{idx}} q B_{ans} = \Omega(\sqrt{M})$, forcing $\ell_{idx} \ge \frac{1}{2}\log_2 M - O(\log(q B_{ans}))$.

*Proof.* **(1)** Substituting $(b,d) = (u\odot a, v\odot c)$ for fixed $(r,a,c)$ turns $\bigvee_{w\in\Sigma^c} V^O(r,w)$ into a $q$-DNF of size $\le 2^{c+q}$ on $(u,v)$, which by Raz–Tal (`T6`) requires $2^{c+q} = 2^{M^{\Omega(1)}}$ (`T24` polynomial degree gives $q = \Omega(M^{1/4})$ at $c=\infty$). **(2)–(3)** For fixed $r$, Alice sends $A_{u,z}(f_1,f_3)$ (`21` Thm 1.7) on all $\le 2^{\ell_{idx}}q$ candidate points ($2^{\ell_{idx}}q B_{ans}$ bits one-way), and Bob searches all $w \in \Sigma^c$ locally; Theorem 2.3 forces $2^{\ell_{idx}}q B_{ans} = \Omega(\sqrt{M})$. $\blacksquare$

---

## 2. Exact Axiom Usage & Needed Assumptions

- **100% Unconditional (`[Proved]`):** Uses **zero** unproved conjectures (`T4`, GRH, `PGC+PACC`, or LWE), invoking only `T6, T12, T22, T24, T25.2, T26.5, T27.4, T28.5` from `AXIOMS.md`.

---

## 3. Exact Bottleneck / Surviving Frontier

1. **Two-Way $BPP^{cc}(XForr_M) \in [\Omega(M^{1/4}), O(M^{1/2})]$:** Closing two-way $BPP^{cc}$ past Theorem 2.4's $M^{1/4}$ single-rectangle corruption wall requires lifting `Chakrabarti–Regev`/`Vidick` Gaussian geometric correlation from $I_N$ to $H_m$.
2. **Adaptive $AM^{\tilde{O}}$:** Theorem 3.2(3) forces $\ge \frac{1}{2}\log_2 M - O(\log\log M)$ query-steering witness bits; ruling out $\mathrm{polylog}(M)$ adaptive steering hinges on $AM^{cc}(XForr_M) = \omega(\mathrm{polylog}\,M)$ (`Lokam`).
3. **`Track 0` Instance-Size Discipline:** Sub-exponential ($2^{o(n)}$) `Track 0` reductions must emit $n^d$-bit target instances with $d\beta < 1$ (`Thm 1.3`).

---

## 4. Red-Team Self-Check

- **Caught `21` Dispatch #1 $k=1$ Trap:** Verified (`verify_subexp_and_xforr.py`) that $\max_{k\ge 1}(CL^2/\sqrt{kM})^k$ peaks at $k=1$ for $CL^2 < \sqrt{M}$, matching `21` Prop 1.5's $M^{1/4}$ threshold.
- **Promise, Bit-Length & Coin Audits:** Amplified one-way error to $< 0.007$ in Thm 2.3 to beat $\mu_1$'s $\frac{8}{9}$ middle-band mass; applied Thm 2.2 per coin $(w,r)$ before Jensen in Thm 3.1; distinguished $N$ vs. bit-length $m = \lceil\log_2 N\rceil$ in $L_N[\beta]$. Zero `PH` collapse.

---

## 5. External Theorems Cited

1. **Hartmanis–Stearns (1965); Stearns–Hartmanis–Lewis (1965); Hennie–Stearns (1966):** Hierarchy Theorems; UTM overhead.
2. **Levin (1973); Elias (1975); Yao (1977); Chakrabarti–Regev (2011); Vidick (2012):** Universal search; $\delta$-code; minimax; `GHD` barrier comparison.

---

## 6. Recommended Next Dispatches

1. **Gaussian Geometric Correlation (`Two-Way BPP^cc = \Theta(\sqrt{M})`):** Lift Vidick (2012) to $X = \sqrt{1-\rho}G_1 + \sqrt{\rho}W, Y = \sqrt{1-\rho}G_2 + \sqrt{\rho}H_m W$ to bypass the $M^{1/4}$ corruption barrier.
2. **Mixture `NO` Lower Bound for Worst-Case $SBP^{cc}$:** Mix $\mu_0$ with Theorem 2.4(2)'s dual-subspace juntas $\nu_{junta}$ to test $SBP^{cc}(XForr_M) = \omega(M^{1/4})$.
3. **Bounded-Expansion `Track 0` Compilers:** Enforce $d\beta < 1$ (`Thm 1.3`) across `ECDLP` (`22`) and `Module-SVP` (`23`) reductions.
