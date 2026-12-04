# Branch 01 — Decoded Quantum Interferometry (`D1`), Non-Abelian HSP, and Dual Witnesses

## Executive Verdict: `SHARPENED REDUCTION`

- **Semicircle Totality (`[Proved]`):** For any code $C = \{Bx : x \in \mathbb{F}_p^n\} \subseteq \mathbb{F}_p^m$ of dual distance $d^\perp$ (`OPI`: $d^\perp = n+1$), $|S_i| = r$, and $2\ell+1 \le d^\perp - 1$, $(d^\perp-1)$-wise independence forces $\mathrm{OPT}/m \ge (\sqrt{\mu(1-\rho)} + \sqrt{(1-\mu)\rho})^2 - O(\ell^{-1/3})$ always.
- **Decision in `P`; Search in `TFNP` (`[Proved]`):** Below this bound, `Dec-OPI` $\in$ `P` and `DQI-Search` $\in$ `TFNP ∩ FBQP` with $> \frac{\delta\ell!}{2m}\frac{p^{n-\ell}}{m^\ell}$ solutions across all fibers ($2\ell+2 \le n$), isolating **nonlinear predicate bias** (`Promise-DQI-Bias`) as the sole `PromiseBQP` breakout candidate.
- **HSP & Trichotomy (`[Proved]`):** White-box `Promise-HSP_G` $\in$ `Promise(NP ∩ coAM) ∩ PromiseSZK` ($\xrightarrow{\text{T4}}$ `Promise(NP ∩ coNP)`), prime-order `Bit-HSP_G` $\in$ `Promise(UP ∩ coUP)`, and black-box `coNP` needs $\Omega(\sqrt{|G|})$ queries—completing the Fourier–coset trichotomy.

---

## 1. Main Findings, Theorems & Self-Contained Proofs

### 1.1 Exact Complexity of `OPI` and `Max-LINSAT` in the `D1` Regime

**Definition 1.1 (`Max-LINSAT` & `OPI`).** Given prime $p \ge 2$, $1 \le n < m$, full-rank $B \in \mathbb{F}_p^{m \times n}$, $C = \{Bx : x \in \mathbb{F}_p^n\}$, dual $C^\perp = \ker(B^\top)$ of min weight $d^\perp$, and $S_i \subsetneq \mathbb{F}_p$ ($|S_i| = r \in [1,p-1]$), let $f(x) := \sum_{i=1}^m \mathbf{1}_{S_i}((Bx)_i)$ and $\mathrm{OPT} := \max_x f(x)$. **`OPI`** sets $m \le p$ and $B_{i,j} = y_i^{j-1}$ on distinct $Y \subseteq \mathbb{F}_p$ ($Q_x(X) = \sum_{j=0}^{n-1} x_{j+1}X^j$); $C^\perp$ is $[m,m-n,n+1]_p$ GRS with **$d^\perp = n + 1$** and `P` (Berlekamp–Welch) radius $\lfloor(d^\perp - 1)/2\rfloor = \lfloor n/2 \rfloor$.

**Theorem 1.1 (Semicircle Totality — `[Proved]`).** *For $I = (p,B,S_1,\dots,S_m)$ ($|S_i| = r$, $\mu := r/p$, $\sigma := \sqrt{\mu(1-\mu)}$) and $2\ell + 1 \le d^\perp - 1$ (`OPI`: $2\ell + 1 \le n$), define symmetric tridiagonal $M_\ell \in \mathbb{R}^{(\ell+1)\times(\ell+1)}$ by $D_a := m\mu + a(1-2\mu)$ ($0 \le a \le \ell$) and $B_a := \sigma\sqrt{(a+1)(m-a)}$ ($0 \le a < \ell$). Then $\mathrm{OPT} \ge \lambda_{\max}(M_\ell)$, and for $1 \le L \le \ell < m$,*
$$\lambda_{\max}(M_\ell) \ge m\mu + \ell(1-2\mu) + 2\sigma\sqrt{\ell(m-\ell)} - L|1-2\mu| - 2\sigma\sqrt{\ell(m-\ell)}\big(\tfrac{L-1}{\ell} + \tfrac{\pi^2}{2(L+2)^2}\big).$$
*With $\rho := \ell/m$ and $L = \max(1,\lfloor\ell^{1/3}\rfloor)$, $\mathrm{OPT}/m \ge (\sqrt{\mu(1-\rho)} + \sqrt{(1-\mu)\rho})^2 - O(\ell^{-1/3})$ ($1 - O(m^{-1/3})$ if $\mu+\rho > 1$ via $\lfloor(1-\mu)m\rfloor$; at $d^\perp = 2\ell+1$, $\ell-1$ shifts $\rho$ by $1/m$).*

*Proof.* For $K \subseteq [m]$ ($|K| = k \le d^\perp - 1$), $\mathrm{rank}(B_K) = k$ (else $0 \neq u \in \ker(B_K^\top)$ pads to $0 \neq \tilde{u} \in C^\perp$ of weight $< d^\perp$), so $x \mapsto B_K x$ is onto $\mathbb{F}_p^k$ and $(Bx)_{[m]}$ is **$(d^\perp-1)$-wise independent** under $x \sim U_{\mathbb{F}_p^n}$. Let $h_i(v) := (\mathbf{1}_{S_i}(v) - \mu)/\sigma$ ($\mathbb{E}[h_i] = 0$, $\mathbb{E}[h_i^2] = 1$, $h_i^2 = 1 + \frac{1-2\mu}{\sigma}h_i$), $f(x) = m\mu + \sigma\sum_{k=1}^m h_k((Bx)_k)$, and $\phi_d(x) := \binom{m}{d}^{-1/2}\sum_{|A|=d} h_A(x)$ ($0 \le d \le \ell$), $h_A := \prod_{i\in A} h_i((Bx)_i)$.
- $|A \cup A'| \le 2\ell \le d^\perp - 2 \implies \mathbb{E}_x[h_A h_{A'}] = \delta_{A,A'}$ and $\mathbb{E}_x[\phi_a\phi_b] = \delta_{a,b}$.
- $|A \cup A' \cup \{k\}| \le 2\ell + 1 \le d^\perp - 1 \implies \mathbb{E}_x[h_A h_{A'} h_k]$ matches i.i.d.: $0$ if $|a-b| \ge 2$ ($|A \triangle A'| \ge 2$); for $b = a+1$, $\binom{m}{a}(m-a)$ pairs $A \subset A' = A \cup \{k\}$ give $1$, yielding $B_a$; for $b = a$, $a\binom{m}{a}$ pairs $A = A' \ni k$ give $\frac{1-2\mu}{\sigma}$, yielding $D_a$.
- For top unit eigenvector $\alpha^*$ of $M_\ell$, $P := (\sum_{d=0}^\ell \alpha_d^*\phi_d)^2 \ge 0$ has $\mathbb{E}_x[P] = 1$, so $\pi(x) = p^{-n}P(x)$ gives $\mathrm{OPT} \ge \mathbb{E}_\pi[f] = \lambda_{\max}(M_\ell)$.
- On $a_j = \ell - L + j$ ($0 \le j \le L$) with unit $v_j = \sqrt{\frac{2}{L+2}}\sin(\frac{\pi(j+1)}{L+2}) > 0$, $D_{a_j} \ge D_0' := m\mu + \ell(1-2\mu) - L|1-2\mu|$, and concavity of $(u+1)(m-u)$ gives $(a_j+1)(m-a_j) \ge (\ell-L+1)(m-\ell)$, so $B_{a_j} \ge B_0' := \sigma\sqrt{\ell(m-\ell)}(1 - \frac{L-1}{\ell})$ and $\lambda_{\max} \ge D_0' + 2B_0'\cos(\frac{\pi}{L+2}) \ge D_0' + 2B_0'(1 - \frac{\pi^2}{2(L+2)^2})$. $\blacksquare$

**Theorem 1.2 (Decision Collapse, `TFNP`, Multiplicity, and Bias — `[Proved]`).** *For `OPI` inputs $I = (p,n,Y,S_1,\dots,S_m,\ell,t)$ ($2\ell + 1 \le n$, $|S_i| = r$, $t \in \mathbb{Z}$):*
1. *$\lambda_{\max}(M_\ell) > t - 1$ is in exact `P`; when true, `Dec-OPI` $\in$ `P` $\subseteq$ `NP ∩ coNP` (empty NO-set).*
2. *Let $R(I,Q)$ accept $\bot$ on invalid syntax ($p$ prime via AKS, $|Y|=m$ distinct, $1 \le n < m \le p$, $|S_i|=r \in [1,p-1]$, $2\ell+1 \le n$, $\lambda_{\max}(M_\ell) > t-1$) and else require $\deg Q < n \wedge f(Q) \ge t$. Then $R \in$ `TFNP ∩ FBQP` (`D1`), outside $\mathrm{poly}(|I|)$-valued `PLS` unless $R \in$ `FP`.*
3. *If $\lambda_{\max}(M_\ell) = t - 1 + \delta$ ($\delta > 0$), $|S_{\ge t}| := |\{Q : f(Q) \ge t\}| > \frac{\delta\ell!}{2m}\frac{p^{n-\ell}}{m^\ell}$. For $2\ell + 2 \le n$ and $y_0 \in \mathbb{F}_p \setminus Y$, every fiber $Q(y_0) = c_0$ meets $S_{\ge t}$; `Promise-Unique-OPI` ($|S_{\ge t}| = 1$, decide $\Pi(Q^*)$) lies in `Promise(UP ∩ coUP)`.*
4. *Above dual decoding, `Gap-Max-E3LIN_p` is `NP`-hard (Håstad) and RS MLD is `NP`-complete (Guruswami–Vardy), outside `coNP`/`coAM` (`T3`) and `D1`. For $2\ell+2 \le n$, `Promise-DQI-Bias` ($\Pr_{Q \sim \mathcal{D}_I}[\Pi(Q)=1 \wedge f(Q) \ge t] \ge 2/3$ vs. $\le 1/3$) lies in `PromiseBQP`, while linear $\Pi(Q) = \mathbf{1}_{Q(y_0)\in T}$ ($\emptyset \neq T \subsetneq \mathbb{F}_p$) hits $S_{\ge t}$ on both $\Pi \in \{0,1\}$, defeating $\exists Q \in S_{\ge t} : \Pi(Q)=b$.*

*Proof.* (1) $D_a, W_a := B_a^2 \in \mathbb{Q}$; by Sylvester inertia on $(t-1)I - M_\ell$, $\lambda_{\max} > t - 1$ iff some `LDL^T` pivot $q_0 = t - 1 - D_0$, $q_k = t - 1 - D_k - W_{k-1}/q_{k-1}$ is negative (`∈ P`), forcing $\mathrm{OPT} \ge t$ via Theorem 1.1 and $f \in \mathbb{Z}$. (2) From (1), AKS, `D1`, and `FP` ascent on $\mathrm{poly}(|I|)$-valued `PLS`. (3) $t - 1 + \delta = \mathbb{E}_\pi[f] \le (t-1)(1 - \pi(S_{\ge t})) + m\pi(S_{\ge t}) \implies \pi(S_{\ge t}) \ge \frac{\delta}{m}$. As $|h_i| < \sqrt{p}$, $|\phi_d| \le \binom{m}{d}^{1/2}p^{d/2}$; by Cauchy–Schwarz and $mp \ge 2(\ell+1)$, $P \le \sum_{d=0}^\ell \binom{m}{d}p^d < 2\binom{m}{\ell}p^\ell \le \frac{2(mp)^\ell}{\ell!}$, so $|S_{\ge t}| \ge \frac{p^n\pi(S_{\ge t})}{\max P} > \frac{\delta\ell!}{2m}\frac{p^{n-\ell}}{m^\ell}$. Setting $Q(X) = c_0 + (X-y_0)\tilde{Q}(X)$ ($\deg\tilde{Q} < n-1$) maps $S_i \mapsto (y_i - y_0)^{-1}(S_i - c_0)$ ($2\ell+1 \le n-1$), giving fiber hits via Theorem 1.1; if $|S_{\ge t}| = 1$, $Q^*$ certifies $\Pi(Q^*)\in\{0,1\}$ in `PromiseUP`. (4) From Håstad, Guruswami–Vardy, `T3`, `D1`, and (3). $\blacksquare$

---

### 1.2 Non-Abelian Hidden Subgroup Problem Witness Taxonomy

Let $G := G_\kappa$ have $\mathrm{poly}(|\kappa|)$-bit canonical encodings and `P` membership, ops, and $|G|$. Circuit $C_f : G \to \{0,1\}^m$ *hides* $H \le G$ if $C_f(g_1) = C_f(g_2) \iff g_1^{-1}g_2 \in H$. **`Promise-HSP_G`** separates $H \neq \{1_G\}$ (YES) from $H = \{1_G\}$ (NO); **`Promise-DHSP`** uses $D_N = \{0,1\} \ltimes \mathbb{Z}_N$ ($(b_1,x_1)(b_2,x_2) = (b_1\oplus b_2, x_1 + (-1)^{b_1}x_2 \bmod N$) and $H_s = \{(0,0),(1,s)\}$. **`Bit-HSP_G`** promises $|H| = p$ prime with `P`-canonical generator $h_*(H)$ and decides $\chi(h_*(H))$.

**Theorem 2.1 (Non-Abelian HSP & Black-Box Barrier — `[Proved]`).**
1. *`Promise-HSP_G` $\in$ `Promise(NP ∩ coAM)` (`Promise-DHSP` $\in$ `Promise(UP ∩ coAM) ∩ PromiseSZK`). If $G$ is `BPP`-samplable within $2^{-\mathrm{poly}(n)}$ of $U_G$ ($D_N$, $\mathbb{Z}_q \ltimes \mathbb{Z}_p$, Heisenberg/Nilpotent polycyclic, $G \le S_n$ via Schreier–Sims), `Promise-HSP_G` $\in$ `PromiseSZK` ($\xrightarrow{\text{T4}}$ `Promise(NP ∩ coNP)`; not `NP`-Karp-hard unless `PH = Sigma_2^p`, `T3`).*
2. *`Bit-DHSP`, `Bit-Metacyclic-HSP`, and `Bit-Heisenberg-HSP` on $H_3(\mathbb{F}_p)$ ($p > 2$) lie in `Promise(UP ∩ coUP)`.*
3. *Black-box `coNP` certification of NO ($H = \{1_G\}$) for Simon ($\mathbb{F}_2^n$) or `Promise-DHSP` ($D_N$) needs $\Omega(\sqrt{|G|})$ queries.*

*Proof.* (1) **`PromiseNP`:** Witness $h \neq 1_G$ with $C_f(h) = C_f(1_G)$ (unique $(1,s)$ in $D_N$). **`coPromiseAM`:** Lagrange gives $|S| := |C_f(G)| = |G|/|H|$, so $|S^4| = |G|^4$ on NO vs. $\le |G|^4/16$ on YES. Set $K = \lceil\log_2(|G|^4/4)\rceil$. Arthur sends random $\mathbb{F}_2$-affine pairwise-independent $h : (\{0,1\}^m)^4 \to \{0,1\}^K$; Merlin sends $\vec{g} \in G^4$ with $h(C_f^{\otimes 4}(\vec{g})) = 0^K$. Union bound gives soundness $\le \frac{1}{4}$ on YES; on NO, $T \subseteq S^4$ ($|T| = \lceil|G|^4/2\rceil \ge 2^K$) has $\mu = \mathbb{E}|T \cap h^{-1}(0^K)| \in [1,2]$ and $\mathrm{Var} \le \mu$, giving completeness $\ge \frac{\mu^2}{\mu^2+\mu} \ge \frac{1}{2}$ (Paley–Zygmund). **`PromiseSZK`:** In $D_N$, $D_b(r) := C_f(b, \mathrm{int}(r) \bmod N)$ ($|r| = \lceil\log_2 N\rceil + n$) has $\Delta_{\mathrm{TV}}(D_0,D_1) \le 2^{-(n-1)}$ on YES vs. $1$ on NO (`SD`, Sahai–Vadhan). Generally, sending $C_f(g)$ ($g \approx_{2^{-2n}} U_G$) and checking $g' = g$ has completeness $1$ (simulator $(C_f(g),g)$) and soundness $\le \frac{1}{2} + 2^{-2n}$ (`HVSZK = SZK`).
(2) For $|H| = p$ prime, $h \neq 1_G$ with $C_f(h) = C_f(1_G)$ forces $\langle h \rangle = H$, so $h = h_*(\langle h \rangle)$ uniquely certifies $\chi \in \{0,1\}$. In $H_3(\mathbb{F}_p)$, $(x,y,z)^k = (kx, ky, kz + \binom{k}{2}xy) \pmod p$; raising $h \neq 1_G$ to the mod-$p$ inverse of its first nonzero entry gives $(1,*,*)$, $(0,1,*)$, or $(0,0,1)$ in `P`.
(3) If $V^f(w) = 1$ on injective $f$ after $T$ queries $Q$, each pair in $Q$ forbids $\le 1$ shift $s = g_i \oplus g_j \neq 0^n$ (or $s \equiv x_j - x_i \pmod N$ for $b_i \neq b_j$). If $\binom{T}{2} < 2^n - 1$ (resp. $T^2/4 < N$), extending $f|_Q$ constantly on cosets of an unforbidden $H_{s^*}$ gives $f'$ in YES with $V^{f'}(w) = 1$, so $T = \Omega(\sqrt{|G|})$. $\blacksquare$

---

### 1.3 General Algebraic Dual-Witness Principle

**Theorem 3.1 (Fourier–Coset Trichotomy — `[Proved]`).** *Quantum Fourier/coset algorithms over explicit groups $G$ fall into three regimes:*
- **(I) Homomorphic-Socle / Prime-Order Coset $\implies$ `Promise(NP ∩ coNP)`:** *If $f_I : G \to K$ is a homomorphism and $H \le G$ has an `NP`-factored $[G:H]$ with $|\Omega_1(G/H)| \le \mathrm{poly}(n)$ minimal prime-order subgroups (`T12`), checking $f_I = 1_K$ on generators of $H$ and $f_I \neq 1_K$ on $\Omega_1(G/H)$ certifies $\ker f_I = H$ in `NP ∩ coNP` (`Bit-HSP_G`: Theorem 2.1(2); lattices: `T13`).*
- **(II) Coset-Measure Gap $\implies$ `Promise(NP ∩ coAM) ∩ PromiseSZK` $\xrightarrow{\text{T4}}$ `Promise(NP ∩ coNP)`:** *White-box coset circuits with $2^{\Omega(n)}$ minimal subgroups defeat black-box `coNP` (`Theorem 2.1(3)`) yet compile via Lagrange contraction (`Theorem 2.1(1)`).*
- **(III) Dual Decoding (`D1`) $\implies$ `TFNP` Search + `P` Decision:** *$d^\perp \ge 2\ell + 2$ forces totality (`Theorem 1.1`), putting `Dec-OPI` $\in$ `P`, $R \in$ `TFNP ∩ FBQP`, and `Promise-DQI-Bias` $\in$ `PromiseBQP` (`Theorem 1.2`).*

*Proof.* (II)–(III) are Theorems 1.1–2.1. In (I), $H \le \ker f_I$ checks generators of $H$; on $\bar{f}_I : G/H \to K$, Cauchy's theorem (with primes dividing $[G:H]$ verified via AKS) gives $\ker\bar{f}_I \neq \{1\}$ iff $\bar{f}_I(u) = 1_K$ for some $u \in \Omega_1(G/H)$ of prime order $p \mid [G:H]$. $\blacksquare$

---

## 2. Exact Axiom Usage & Needed Assumptions

- **Unconditional:** Theorems 1.1–3.1 use `T1`, `T12`, `T13`, and black-box `D1` (`FBQP`/`PromiseBQP` bounds).
- **Conditional:** `T4` ($2^{\Omega(n)}$ `SV`-circuit bounds on `E`) derandomizes `Promise-HSP_G` to `Promise(NP ∩ coNP)`; `T3` and `NP != coNP` give hardness corollaries.

---

## 3. Exact Bottleneck / Surviving Frontier

1. **Threshold `OPI` Closed:** $d^\perp = n+1 \ge 2\ell+2$ forces totality (`Dec-OPI` $\in$ `P`, $R \in$ `TFNP`).
2. **Surviving `D1` Frontier (`Promise-DQI-Bias`):** Exponential multiplicity across all fibers defeats existential witnesses and Lagrange gaps on **nonlinear** $\Pi(Q)$.
3. **White-Box HSP Wall:** Removing `T4` needs deterministic range-size certification, barred to black-box `coNP` (`Theorem 2.1(3)`).

---

## 4. Red-Team Self-Check

- **Relativization (`T6`):** Theorem 2.1(3) gives an $\Omega(\sqrt{|G|})$ black-box `coNP` barrier; Theorem 2.1(1) escapes via Merlin's white-box inversion plus `T4` PRGs.
- **Legality & Syntax:** `SD`, hashing, and `LDL^T` pivots make zero illegal queries; $R$ checks syntax in `P` (AKS + `LDL^T`), mapping bad inputs to $\bot$.
- **`PH`-Collapse:** `Promise-HSP_G` $\in$ `Promise(NP ∩ coAM)` avoids `NP`-hardness (`T3`); `Gap-Max-E3LIN_p` lies outside `D1`.

---

## 5. External Theorems Cited

1. **Agrawal–Kayal–Saxena (2004):** Primality in `P` (`T12`).
2. **Berlekamp–Welch (1986):** `P` GRS decoding up to $\lfloor(d-1)/2\rfloor$.
3. **Håstad (2001):** `NP`-hardness of `Gap-Max-E3LIN_p`.
4. **Guruswami–Vardy (2005):** `NP`-completeness of RS MLD.
5. **Sahai–Vadhan (2003):** `SD` completeness; `PromiseHVSZK = PromiseSZK` $\subseteq$ `Promise(AM ∩ coAM)`.
6. **Sims (1970):** Schreier–Sims `P` order/sampling for $G \le S_n$.
7. **Megiddo–Papadimitriou (1991):** Syntactic `TFNP` and `PLS`.

---

## 6. Recommended Next Dispatches

1. **`Promise-DQI-Bias`:** Test `PromiseBQP`-completeness on LDPC codes (`P` decoders) vs. `Promise(AM ∩ coAM)` / subexponential algorithms on `OPI`.
2. **`DQI-Search` vs. `PPP`:** Test oracle separations between degree-$2\ell$ moment `TFNP` (`APEPP`) and `PPP`.
3. **Quantum `DCP`:** Test if `PromiseBQP` problems reducing to `DCP` compile into `PromiseSZK`.
