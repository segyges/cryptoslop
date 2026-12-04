# Branch 25 — GRH-Free Ideal-Class Subgroup `SZK`, Siegel-Zero Obstructions, and Heisenberg HSP

## Executive Verdict: `PROVED`

- **GRH-Free Ideal-Class Subgroup Suite (`Theorem 1A`, `[Proved]`):** Across unbounded $d = [K:\mathbf{Q}] \ge 2$ with **zero GRH**, for $G := \langle[g_1],\dots,[g_t]\rangle \le \mathrm{Cl}(O_K)$: $[b] \in G \in$ **`Promise(NP ∩ SZK)`**, relation-basis certification $B\mathbf{Z}^t = \Lambda_{\text{rel}}$ (giving $|G|$ and $G \cong \bigoplus_{d_i>1}\mathbf{Z}_{d_i}$) $\in$ **`Promise(SZK ∩ coNP)`** with **0-TVD Perfect `HVSZK` simulation**, $|G| \le M_0 \in$ **`Promise(NP ∩ coAM)`**, and unguided $G \cong \bigoplus\mathbf{Z}_{d_i} \in$ **`Promise(AM ∩ coAM)`** ($\xrightarrow{\text{T4}}$ `Promise(NP ∩ coNP)`).
- **Full `ClassGroup` & Odd-Degree Galois `AM ∩ coAM` (`Theorem 1B(1)–(2)`, `[Proved]`):** $G = \mathrm{Cl}(O_K) \in$ **`Promise-coAM` unconditionally** ($\forall d, h_K$). Public-coin `AM` sampling of primes $p \le \exp(O(q^2(\ln D_K)^2 + q^3 d^3))$ (via AKS + Rabin irreducibility + `NP` subgroup witnesses) places $q$-smooth-index $G = \mathrm{Cl}(O_K)$ (all $h_K \le \text{poly}(N)$ `ClassGroup`) in **`Promise(AM ∩ coAM)` without GRH** whenever $\zeta_K(s)$ has no real Siegel zero (*even if* class $L(s,\chi)$ has one!)—**unconditional in ZFC for all odd-degree Galois fields $K/\mathbf{Q}$**.
- **Base-Field Siegel-Zero Obstruction (`Theorem 1B(3)`, `[Proved]`):** A real zero $\beta_0 = 1 - 2^{-\sqrt{N}}$ of $\zeta_K(s)$ in real quadratic $K$ ($h_K = 2, G = \{1\}$, consistent with Siegel's theorem) simultaneously blinds $\mathrm{Res}_{s=1}\zeta_K(s)$ upper bounds, `BQP` small primes, Arthur's $2^{N^c}$ prime/Kalai samplers ($O(N^{\max(c,2)}2^{-\sqrt{N}})$ hit rate), and $k$-generator ideals ($O(N_{\min}^{-(k-1)}(\ln N_{\min})^{d-1})$ mass); CRT + genus theory explicitly realizes $D = -8782603$ (all $p \le 19$ inert, $h_K = 252$).
- **Heisenberg $H_3(\mathbf{F}_p)$ Dichotomy (`Theorem 2`, `[Proved]`):** Black-box `BPP` needs **$\Theta(p) = \Theta(2^n)$** queries ($\text{TVD} \le \binom{T}{2}/p^2$), while white-box degree-$D$ polynomial maps ($D = \text{poly}(n)$) over $\mathbf{F}_p^3$ lie in **zero-error `ZPP ⊆ BPP`** ($O(D)$ calls via Lie derivatives $\mathcal{X}_{a,b}$ and $[\mathcal{X}_{a,b},\mathcal{X}_{a',b'}] = (a'-a)\partial_z$).

---

## 1. Main Findings, Theorems & Self-Contained Proofs

### 1.1 GRH-Free Ideal-Class Subgroup Structure (`Theorem 1A`)

Let $[K:\mathbf{Q}] = d = r_1 + 2r_2 \ge 2$, $r := r_1 + r_2 - 1 \ge 0$, $O_K = \bigoplus_{j=1}^d \mathbf{Z}\omega_j$ ($D_K := |\Delta_K|$), and $g_1,\dots,g_t$ be nonzero fractional/integral $O_K$-ideals in HNF of input bit-size $N := \lceil\log_2 D_K\rceil + d + \sum_{i=1}^t \mathrm{size}(g_i)$. Let $\Phi : \mathbf{Z}^t \twoheadrightarrow G := \langle[g_1],\dots,[g_t]\rangle \le \mathrm{Cl}(O_K)$ send $e \mapsto [J(e)] := [\prod_{i=1}^t g_i^{e_i}]$, with $\Lambda_{\text{rel}} := \ker\Phi \subseteq \mathbf{Z}^t$ ($[\mathbf{Z}^t:\Lambda_{\text{rel}}] = |G| \le h_K \le D_K^{(d+1)/2} \le 2^{N^2}$).

**Lemma 1.1 (`[Proved]`).** *(1) Every $e \in \Lambda_{\text{rel}}$ ($\|e\|_\infty \le 2^{\text{poly}(N)}$) has a $\text{poly}(N)$-bit HNF-chain witness $\mathcal{W}$ verified in deterministic `P` (exact integer/HNF arithmetic) iff $J(e) \in [O_K]$. (2) Each $C \in \mathrm{Cl}(O_K)$ has a law $\mathcal{D}_C$ on integral ideals in $C$ such that for any HNF $I_0 \in C$ ($\log_2 N(I_0) \le \text{poly}(N)$), `BPP` sampler $\mathsf{Samp}(I_0)$ obeys $\Pr[\mathsf{Samp}(I_0) \in C] = 1$ and $d_{\text{TV}}(\mathsf{Samp}(I_0),\mathcal{D}_C) < 2^{-4N}$.*

*Proof.* **(1)** Binary exponentiation along $e$ with LLL reduction in $\mathcal{L}(I^{-1},0)$ (`07` Lemma 1.4(3)) yields in `P` an HNF chain $J(e) = \gamma_0^{-1}I_{\text{red}}$ ($I_{\text{red}} \subseteq O_K$, $\log_2 N(I_{\text{red}}) \le \frac{d^2+\log_2 D_K}{2}$). If $I_{\text{red}} = \alpha_0 O_K$, `07` Lemma 1.4(2) ($\mu(\Lambda_K) \le 2^{C_0 N^2}$ for $r \ge 1$; $H = \{0\}$ for $r = 0$) gives $\varepsilon \in O_K^\times$ with $\|L(\alpha_0\varepsilon)\|_2 \le 2^{C_0 N^2}$. Running `07` Lemma 1.4(3) on $(O_K,\hat{y})$ ($\|\hat{y}-L(\alpha_0\varepsilon)\|_\infty \le 2^{-4N}$) builds $I_0 = O_K, I_j = \mu_j I_{j-1}^2 \implies I_\ell = \gamma O_K$ with $\|L(\beta)\|_\infty \le 3d^2 + (d+1)\ln D_K + 1$ ($\beta := \alpha_0\varepsilon\gamma^{-1}$), so $N(I_\ell)\beta \in O_K$ has $\text{poly}(N)$-bit $\omega$-coordinates. Deterministic `P` checks HNF equalities $I_j = \mu_j I_{j-1}^2$ and $(N(I_\ell)\beta)I_\ell = N(I_\ell)I_{\text{red}}$.
**(2)** Reduce $I_0$ at $y=0$ in `P` to $I_1 \subseteq O_K$. For $r=0$, $H=\{0\}$ and $\|\beta\xi\|_{\beta I,0} = \|\xi\|_{I,0}$ $\forall\beta \in K^\times$; for $r \ge 1$, pick $u \sim U(\mathcal{G}_{M,12N}^r \cap [-M,M]^r)$ ($M := 2^{(C_0+6)N^2}$). Draw $\mu$ via `07` Lemma 1.4(3) on $\mathcal{L}((I'_1)^{-1},-y')$ at $S = 2^{4d+4N}D_K$; output $Z := I_1$ if $\mu=0$ ($< 2^{-7N}$), else $Z := \text{HNF}(\mu I'_1)$. Then $\Pr[Z \in C] = 1$, and Haar invariance (`07` Thm 1.5(1)) gives $d_{\text{TV}}(\mathsf{Samp}(I_0),\mathsf{Samp}(\tilde{I}_0)) < 2^{-4N}$ $\forall I_0,\tilde{I}_0 \in C$. $\blacksquare$

**Theorem 1A (GRH-Free Ideal-Class Subgroup Suite — `[Proved]`).** *Given $(K,O_K)$ and invertible $g_1,\dots,g_t$ ($d \ge 2$), **without GRH**:*
1. *`Subgroup-Mem` ($[b] \in G$) $\in$ **`Promise(NP ∩ SZK) ⊆ Promise(NP ∩ coAM)`**.*
2. *`Rel-Basis-Cert` (given $B \in \mathbf{Z}^{t\times t}$, $\det B \neq 0$, and Lemma 1.1(1) column witnesses so $\Lambda' := B\mathbf{Z}^t \subseteq \Lambda_{\text{rel}}$, decide $k := [\Lambda_{\text{rel}}:\Lambda'] = 1$) $\in$ **`Promise(SZK ∩ coNP)`** with completeness $1$ and **0-TVD Perfect `HVSZK` simulation**; for $k=1$, `P`-time SNF $UBV = \mathrm{diag}(d_1,\dots,d_t)$ certifies $|G| = |\det B|$ and $G \cong \bigoplus_{d_i>1}\mathbf{Z}_{d_i}$.*
3. *Without $B$ given: $|G| \le M_0 \in$ **`Promise(NP ∩ coAM)`**, while $G \cong \bigoplus_{i=1}^s \mathbf{Z}_{d_i}$ and $|G| = M_0 \in$ **`Promise(AM ∩ coAM)`** ($\xrightarrow{\text{T4}}$ `Promise(NP ∩ coNP)`). Placing $|G| \ge 2$ at $t=1$ in `PromiseNP` is Karp-equivalent to `PIP ∈ Promise-coNP` without GRH.*

*Proof.* **(1)** `PromiseNP` witnesses $e \in \{0,\dots,2^{N^2}-1\}^t$ + Lemma 1.1(1) on $b\prod_i g_i^{-e_i}$. For `PromiseSZK`, $m_i := \mathrm{ord}([g_i]) \le 2^{N^2}$ gives $\Lambda_{\text{box}} := \bigoplus_{i=1}^t m_i\mathbf{Z}\mathbf{e}_i \subseteq \Lambda_{\text{rel}}$. For $E_{\max} := 2^{6N^2}$ and $e \sim U(\{0,\dots,E_{\max}-1\}^t)$, $d_{\text{TV}}(e\bmod\Lambda_{\text{box}}, U(\mathbf{Z}^t/\Lambda_{\text{box}})) \le \sum_i \frac{m_i}{E_{\max}} \le t 2^{-5N^2}$, pushed forward by the $[\Lambda_{\text{rel}}:\Lambda_{\text{box}}]$-to-$1$ homomorphism $\bar{\Phi} : \mathbf{Z}^t/\Lambda_{\text{box}} \twoheadrightarrow G$ to $d_{\text{TV}}([J(e)], U(G)) \le t 2^{-5N^2}$ (Check 1A). Setting $S_0(e) := \mathsf{Samp}(J(e))$, $S_1(e) := \mathsf{Samp}(b J(e))$: $[b]\in G$ permutes $G$ so Lemma 1.1(2) gives $d_{\text{TV}}(S_0,S_1) < 2^{-3N}$; $[b]\notin G \implies G \cap [b]G = \emptyset \implies d_{\text{TV}}(S_0,S_1) = 1$ (`T19`).

**(2)** If $k \ge 2$ (`Promise-coNP`), $e^* \in \Lambda_{\text{rel}}\setminus\Lambda'$ yields $e' := e^* - B\lfloor B^{-1}e^*\rfloor \in (\Lambda_{\text{rel}}\setminus\Lambda') \cap B[0,1)^t$ + $\mathcal{W}_{e'}$. For `Perfect HVSZK`: SNF $UBV = \mathrm{diag}(s_1,\dots,s_t)$ gives $\psi : \mathcal{C} := \bigoplus_{j=1}^t \mathbf{Z}_{s_j} \xrightarrow{\sim} \mathbf{Z}^t/\Lambda'$, $c \mapsto U^{-1}c \bmod \Lambda'$. Over $2N$ parallel rounds, Verifier picks $c \sim U(\mathcal{C})$ via coins $r_V$, sends $Z := \mathsf{Samp}(J(U^{-1}c))$, and checks $c' = c$. If $k=1$, $\bar{\Phi}\circ\psi : \mathcal{C} \xrightarrow{\sim} G$ is bijective and $Z \in [J(U^{-1}c)]$ w.p. $1$, giving completeness **$1$** and simulator $(r_V, Z(r_V), c(r_V))$ of **TVD $= 0$** (`T19`). If $k \ge 2$, $\ker(\bar{\Phi}\circ\psi)$ splits $\mathcal{C}$ into size-$k$ fibers $\{c^{(1)},\dots,c^{(k)}\}$ over $C \in G$; Lemma 1.1(2) bounds any $P^*$ by $\frac{1}{k}\sum_{j=1}^k(\Pr_{\mathcal{D}_C}[P^*(Z)=c^{(j)}] + 2^{-4N}) \le \frac{1}{k} + 2^{-4N} \le \frac{1}{2} + 2^{-4N}$, so soundness $< 2^{-N}$.

**(3)** HNF $B_{\text{HNF}}$ of $\Lambda_{\text{rel}}$ has $0 \le B_{i,j} < |G| \le 2^{N^2}$ and $\det B_{\text{HNF}} = |G|$, certifying $|G| \le M_0$ in `PromiseNP`, while $|G| > M_0$ and both sides of $G \cong \bigoplus\mathbf{Z}_{d_i}$ send $(B_{\text{HNF}}, (\mathcal{W}_j))$ + (2)'s `AM` test (`T19`) for $k=1$. At $t=1$, $|G|=1 \iff g_1 \in [O_K]$ (`PIP`). $\blacksquare$

---

### 1.2 Full `ClassGroup` Without GRH & Siegel-Zero Dichotomy (`Theorem 1B`)

Let $L_{\text{full}} := \{((K,O_K),g_1,\dots,g_t) : G = \mathrm{Cl}(O_K)\}$.

**Theorem 1B (`[Proved]`).**
1. *Across **all** $d \ge 2$ and **all** $h_K$ unconditionally, $L_{\text{full}} \in \mathsf{Promise\text{-}coAM}$.*
2. *If on NO instances ($m := [\mathrm{Cl}(O_K):G] \ge 2$), $m$ has a prime factor $q \le Q(N) = \text{poly}(N)$ (automatic if $h_K \le \text{poly}(N)$ or $2 \mid m$) and $\zeta_K(s)$ has no real zero in $[1 - \frac{c_0}{4(q\ln D_K + qd)}, 1)$, then $L_{\text{full}} \in \mathsf{Promise}(\mathsf{AM} \cap \mathsf{coAM})$ **without GRH** (even if class $L(s,\chi)$ has a Siegel zero!). For **every odd-degree Galois field $K/\mathbf{Q}$** ($2 \nmid [K:\mathbf{Q}]$, including all odd-degree abelian fields), $\zeta_K(s)$ is Siegel-free in ZFC, placing $Q(N)$-smooth-index $L_{\text{full}}$ (and $h_K \le \text{poly}(N)$ `ClassGroup`) **unconditionally in `Promise(AM ∩ coAM)`**.*
3. *(a) For any $X \ge 2$, CRT + Dirichlet + genus theory build infinitely many $K = \mathbf{Q}(\sqrt{-q_1 q_2})$ where **all** primes $p \le X$ are inert ($G_X = \{1\}$) yet $2 \mid h_K \ge 2$. (b) In real quadratic $K = \mathbf{Q}(\sqrt{\Delta_K})$ ($h_K = 2, G = \{1\}$), a real zero $\beta_0 = 1 - \delta_0$ of $\zeta_K(s)/\zeta(s)$ at $\delta_0 = 2^{-\sqrt{N}}$ (consistent with Siegel's $\delta_0 \gg_\varepsilon \Delta_K^{-\varepsilon}$) forces $\mathrm{Res}_{s=1}\zeta_K(s) = 2\rho_{\text{cand}} = O(N^2 2^{-\sqrt{N}})$ vs. unconditional $O(\ln\Delta_K)$ upper bounds, limits both uniform primes $p \le 2^{N^c}$ and Kalai factored $M \le 2^{N^c}$ to $O(N^{\max(c,2)}2^{-\sqrt{N}}) = N^{-\omega(1)}$ non-principal hit rate, and bounds $k$-generator ideals $\sum_{i=1}^k \alpha_i O_K$ ($k \ge 2$) on $\mathrm{Cl}(O_K)\setminus G$ by $\frac{1}{\zeta_K(k)}\sum_{\mathfrak{a}\notin G} N(\mathfrak{a})^{-k} \le O(N_{\min}^{-(k-1)}(\ln N_{\min})^{d-1})$.*

*Proof.* **(1)** When $G \subsetneq \mathrm{Cl}(O_K)$, Minkowski gives nonzero $b \subseteq O_K$ in $\mathrm{Cl}(O_K)\setminus G$ with $N(b) \le \sqrt{D_K}$; Arthur sends coins $r$ for Theorem 1A(1)'s `AM` test on $[b]\notin G$ (`T19`) and Merlin sends $(b, w_r)$ (nonzero $b \subseteq O_K$ is invertible in Dedekind $O_K$).

**(2)** Set $\ln X := C_2(Q(N)^2(\ln D_K)^2 + Q(N)^3 d^3) = \text{poly}(N)$. In $O(d\ln X)$ parallel public-coin `AM` rounds, Arthur draws $p \sim U(\{2,\dots,X\})$. Verifier checks primality via AKS (`T12`) and $p \nmid D_K$ in `P`, **accepting** if composite or $p \mid D_K$. Else Merlin sends HNF ideals $\mathfrak{p}_1,\dots,\mathfrak{p}_g \subseteq O_K$, $f_j \ge 1$, $\gamma_j \in O_K$, and Lemma 1.1(1) witnesses for $[\mathfrak{p}_j] \in G$. Deterministic `P` checks $\sum_j f_j = d$, $N(\mathfrak{p}_j) = p^{f_j}$, $\prod_{j=1}^g \mathfrak{p}_j = pO_K$, **Rabin irreducibility** of the degree-$f_j$ minimal polynomial $h_j \in \mathbf{F}_p[T]$ of $\bar{\gamma}_j \in O_K/\mathfrak{p}_j$ ($T^{p^{f_j}} \equiv T \pmod{h_j}$ and $\gcd(h_j, T^{p^{f_j/\ell}}-T) = 1$ $\forall$ prime $\ell \mid f_j \le d$), and $[\mathfrak{p}_j] \in G$. Cyclic $\mathbf{F}_{p^{f_j}}^\times$ gives completeness **$1$**.
For $q \mid m$ ($q \le Q(N)$), Takagi–Artin gives cyclic unramified $L/K$ ($\ker\chi \supseteq G$, $[L:\mathbf{Q}] = qd$, $|\Delta_L| = D_K^q$, $\zeta_L(s) = \zeta_K(s)\prod_{j=1}^{q-1}L(s,\chi^j)$). By Stark (1974) / LMO (1979), $\zeta_L(\sigma+it)$ has $\le 1$ simple real zero $\beta_0$ in $\sigma \ge 1 - \frac{c_0}{4(\ln|\Delta_L| + qd\ln(|t|+2))}$, and $\zeta_K(\beta_0) \neq 0$. For $q > 2$, $\overline{L(\beta_0,\chi^j)} = L(\beta_0,\chi^{q-j})$ forbids $\beta_0$; for $q = 2$, $L(\beta_0,\chi) = 0 \implies \sum_{N(\mathfrak{p})\le X}\chi(\mathfrak{p})\Lambda_K(\mathfrak{p}) = -\frac{X^{\beta_0}}{\beta_0} + O(Xe^{-10}) \le 0.05X$ while $\psi_K(X) \ge 0.95X$, so $\sum_{N(\mathfrak{p})\le X,\chi(\mathfrak{p})\neq 1}\Lambda_K(\mathfrak{p}) \ge \frac{1}{3}X$ in **both** cases. Removing $O(d\sqrt{X}\ln X)$ higher-degree primes leaves $\Omega(\frac{X}{d\ln X})$ unramified primes $p \le X$ with $\exists\mathfrak{p}\mid p : [\mathfrak{p}]\notin G$, forcing rejection w.p. $1$. By Stark (1974, Thm 3), any simple real exceptional zero of Galois $\zeta_K(s)$ arises from $\mathbf{Q}(\sqrt{\Delta_2}) \subseteq K$, impossible when $2 \nmid [K:\mathbf{Q}]$.

**(3)** *(a)* Primes $q_1 \equiv 3 \pmod 8, q_2 \equiv 1 \pmod 8$ with $(\frac{-q_1}{p}) = -1, (\frac{q_2}{p}) = +1$ ($\forall$ odd $p \le X$) make all $p \le X$ inert in $\Delta_K = -q_1 q_2 \equiv 5 \pmod 8$ ($G_X = \{1\}$) while $\mathbf{Q}(\sqrt{-q_1},\sqrt{q_2})/K$ gives $2 \mid h_K$ (Check 1B: $q_1=163, q_2=53881 \implies h_K = 252$). *(b)* $|L'(\sigma,\chi_{\Delta_K})| = O((\ln\Delta_K)^2) \implies \rho_K = O(\delta_0 N^2)$. With $a_K(M) := \#\{I \subseteq O_K : N(I)=M\} \in \mathbf{Z}_{\ge 0}$, Markov gives $\Pr_{M\le X}[a_K(M) \ge 1] \le \frac{1}{X}\sum_{M\le X} a_K(M) = O(N^2 2^{-\sqrt{N}})$ at $X = \Delta_K^{10}$, while $\psi_K(X) = X - \frac{X^{\beta_0}}{\beta_0} + O(\dots) = O(\delta_0 X\ln X)$ leaves $1 - O(N^c 2^{-\sqrt{N}})$ of $p \le 2^{N^c}$ inert ($pO_K \in [O_K]$). Möbius inversion gives $\Pr[\sum_{i=1}^k \alpha_i O_K = \mathfrak{a}] = \frac{1}{\zeta_K(k)N(\mathfrak{a})^k}$. $\blacksquare$

---

### 1.3 Heisenberg $H_3(\mathbf{F}_p)$ HSP: Black-Box $\Theta(p)$ vs. White-Box `ZPP` (`Theorem 2`)

For odd prime $p$ ($n := \lceil\log_2 p\rceil$), $H_3(\mathbf{F}_p)$ is $\mathbf{F}_p^3$ under $(x_1,y_1,z_1)(x_2,y_2,z_2) := (x_1+x_2, y_1+y_2, z_1+z_2+x_1 y_2) \bmod p$ ($|G|=p^3$), with order-$p$ subgroups $H_{a,b} := \langle(1,a,b)\rangle = \{(k,ka,kb+\binom{k}{2}a)\}$, $K_c := \langle(0,1,c)\rangle$, and $Z(G) := \langle(0,0,1)\rangle$.

**Theorem 2 (`[Proved]`).** *(1) `Promise-HSP` ($H = H_{a,b}$ vs. $\{1_G\}$) and `Bit-Heisenberg-HSP` ($\mathrm{lsb}(a)$) require **$\Theta(p) = \Theta(2^n)$** classical bounded-error queries. (2) Given white-box evaluation access to $C_f : \mathbf{F}_p^3 \to \mathbf{F}_p^m$ of degree $\le D = \text{poly}(n)$ hiding $H \le H_3(\mathbf{F}_p)$ ($|H| \in \{1,p\}$), a zero-error **`ZPP`** algorithm finds $H$ across **all** odd primes $p$ in expected $\text{poly}(n,D,m)$ time ($O(D)$ calls when $2D < p$).*

*Proof.* **(1)** Left cosets of $H_{a,b}$ are fibers of $\pi_{a,b}(x,y,z) := (y-ax, z-bx-a\binom{x}{2}) \bmod p$. For $g_1 \neq g_2$, $\pi_{a,b}(g_1) = \pi_{a,b}(g_2)$ has **$0$** solutions $(a,b)$ if $x_1 = x_2$ and **$1$** solution $a \equiv (y_2-y_1)(x_2-x_1)^{-1}$, $b \equiv (z_2-z_1 - a(\binom{x_2}{2}-\binom{x_1}{2}))(x_2-x_1)^{-1} \pmod p$ if $x_1 \neq x_2$ (Check 2A). Querying $p$ uniform points without replacement in $\{0\}\times\mathbf{F}_p^2$ and $p$ in $\{1\}\times\mathbf{F}_p^2$ collides w.p. $> 1 - 1/e$, giving $O(p)$. Under $\mu_{\text{NO}}$ (uniform bijection $G\to[p^3]$) vs. $\mu_{\text{YES}}$ ($(a,b)\sim U(\mathbf{F}_p^2)$, uniform distinct coset labels), a deterministic $T$-query tree driven by $v \in [p^3]^{\underline{T}}$ makes queries colliding on $\le \binom{T}{2}$ pairs $(a,b)$, so $d_{\text{TV}}(\mathcal{A}^{\mu_{\text{YES}}},\mathcal{A}^{\mu_{\text{NO}}}) \le \frac{\binom{T}{2}}{p^2} < \frac{T^2}{2p^2} \implies T = \Omega(p)$ (with $\ge \frac{p-1}{2}p - \binom{T}{2}$ uncollided pairs per bit $\mathrm{lsb}(a) \in \{0,1\}$).

**(2)** If $p \le 2D$, brute force on $p^3 \le 8D^3$ runs in `P`. Assume $2D < p$. Along $\Gamma_{a,b}(t) := g_0\cdot(1,a,b)^t = (x_0+t, y_0+at, z_0+bt+\frac{a}{2}t(t-1)+ax_0 t)$, $\deg F_k(\Gamma_{a,b}(t)) \le 2D < p$, so $H = H_{a,b} \iff \mathcal{X}_{a,b}C_f \equiv 0$ for $\mathcal{X}_{a,b} := \partial_x + a\partial_y + (b - 2^{-1}a + ax)\partial_z \iff C_f(1,a,b) = w_0 := C_f(0,0,0)$. Likewise $K_c \le H \iff \mathcal{Y}_c C_f := (\partial_y + (c+x)\partial_z)C_f \equiv 0 \iff C_f(0,1,c) = w_0$, and $Z(G) \le H \iff \partial_z C_f \equiv 0 \iff C_f(0,0,1) = w_0$. If $Z(G), K_c \not\le H$, $\mathcal{M}(\Delta a,\Delta b) := \Delta a(\partial_y + (x-2^{-1})\partial_z) + \Delta b\,\partial_z$ never annihilates $C_f$ for $(\Delta a,\Delta b) \neq (0,0)$ ($\Delta a = 0 \implies \partial_z C_f \equiv 0$; $\Delta a \neq 0 \implies \mathcal{Y}_c C_f \equiv 0$ at $c = \frac{\Delta b}{\Delta a} - 2^{-1}$; and $[\mathcal{X}_{a,b},\mathcal{X}_{a',b'}] = (a'-a)\partial_z$). Sampling $P_j \sim U(\mathbf{F}_p^3)$ and interpolating $\nabla C_f(P_j)$ ($3D+1$ calls) hits homogeneous rank $1$ ($\mathcal{Y}_c$) and $2$ ($\mathcal{X}_{a,b}$) in $\le 4$ expected points by Schwartz–Zippel ($\Pr[\text{fail}] \le D/p \le 1/2$), verified with **zero error** via $C_f(0,1,\hat{c}) = w_0$ and $C_f(1,\hat{a},\hat{b}) = w_0$ (Check 2B: 34 calls at $p = 2^{31}-1$). $\blacksquare$

---

## 2. Exact Axiom Usage & Needed Assumptions

- **Unconditional (`AXIOMS.md`):** `T1`, `T3`, `T12`, `T19`, `T23`, `T26.1` (`07` Lemma 1.4 & Thm 1.5). **Zero GRH** in Theorem 1A, Theorem 1B(1), odd-Galois Theorem 1B(2), Theorem 1B(3), and Theorem 2.
- **Conditional Isolations:** `T4` (`AM = NP`) collapses `SZK`/`AM ∩ coAM` to `Promise(NP ∩ coNP)`; non-odd-Galois Theorem 1B(2) isolates real Siegel zeros of $\zeta_K(s)$ and smooth prime $q \mid [\mathrm{Cl}(O_K):G]$.

---

## 3. Exact Bottleneck / Surviving Frontier

1. **Base-Field Real Siegel Zeros (`Track I`):** Full `ClassGroup` in `Promise(AM ∩ coAM)` reduces solely to excluding real zeros of $\zeta_K(s)$ near $s = 1$ (and prime $q = [\mathrm{Cl}(O_K):G] = N^{\omega(1)}$).
2. **Boolean Carry Degree Jump (`Track 0`):** Boolean/carry gates on $\pi_{a,b}(x,y,z)$ jump $\deg_{\mathbf{F}_p}(C_f)$ to $\Theta(p) = \Theta(2^n)$ (`16` Thm 2), restoring the $\Theta(p)$ barrier.

---

## 4. Red-Team Self-Check

- **Relativization (`T6`):** Theorem 2(1) proves a tight $\Theta(p)$ black-box bound; Theorem 2(2) uses white-box degree $D < p/2$.
- **Promise & Zero-Error Soundness:** Lemma 1.1(2) sets $Z := I_1 \in C$ when $\mu = 0$, giving $\Pr[Z \in C] = 1$, `SD = 1` on NO, and **0-TVD** Perfect `HVSZK` simulation on $k=1$. Theorem 1B(2) uses deterministic AKS + primitive-element Rabin irreducibility, bypassing common index divisors.
- **`PH`-Collapse (`T3`, `T8`):** All placements stay inside `PromiseSZK` / `Promise(AM ∩ coAM)`.

---

## 5. External Theorems Cited

1. **Kannan–Bachem (1979):** Deterministic `P` HNF and SNF over $\mathbf{Z}$.
2. **Minkowski (1891):** Integral ideal of norm $\le \frac{d!}{d^d}(\frac{4}{\pi})^{r_2}\sqrt{D_K}$ in every ideal class.
3. **Takagi (1920); Artin (1927); Gauss (1801):** Hilbert class field $\mathrm{Gal}(H_K/K) \cong \mathrm{Cl}(O_K)$ and genus characters.
4. **Stark (1974); Lagarias–Montgomery–Odlyzko (1979); Siegel (1935):** Simple real exceptional zero bound for $\zeta_L(s)$, Siegel-freeness of odd-degree Galois $\zeta_K(s)$ (`Stark Thm 3`), and $\delta_0 \gg_\varepsilon D_K^{-\varepsilon}$.
5. **Rabin (1980); Schwartz (1980); Zippel (1979):** Deterministic `P` irreducibility test ($f_j \le d$) and polynomial non-vanishing lemma.
6. **Bacon–Childs–van Dam (2005):** Quantum $O(\log p)$-query 2-copy PGM for Heisenberg HSP *(context only)*.

---

## 6. Recommended Next Dispatches

1. **Large-Prime-Index `ClassGroup` ($q \mid h_K, q = N^{\omega(1)}$):** Test Arakelov theta / Epstein zeta duality at $s = 1/2$ when $|\Delta_L| = D_K^q$ exceeds $\text{poly}(N)$ bits.
2. **Unitriangular $U_k(\mathbf{F}_p)$ White-Box HSP:** Lift Theorem 2(2)'s Lie-derivative `ZPP` solver to nilpotent matrix groups $U_k(\mathbf{F}_p)$ ($D < p/k^2$).
3. **Characteristic-2 Heisenberg $H_3(\mathbf{F}_{2^n})$:** Test Frobenius-derivative `ZPP` dequantization on low-degree $\mathbf{F}_2$-Boolean circuits over $H_3(\mathbf{F}_{2^n})$.
