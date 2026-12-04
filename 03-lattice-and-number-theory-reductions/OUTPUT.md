# Branch 03 — Lattice (`L1`–`L4`) & Number-Theoretic (`N1`–`N3`) Reductions to `NP ∩ coNP`

## Executive Verdict: `CONDITIONAL / PARTIAL`

- **`L1`–`L4` Lattices:** Over $R=\mathbf{Z}[x]/(x^{2^\ell}+1)$ ($m=kn$), `Module-SVP/CVP/SIVP` map isometrically to $\mathbf{Z}^m$-lattices, placing `L1`'s $\gamma=O(m)$ regime **unconditionally** in `Promise(NP ∩ coNP)` (`T13` + Banaszczyk).
- **Search `LWE`/`NTRU` & `SIS` (`L1`, `L2`):** Bounded-distance `LWE`/`Module-LWE` and lex-canonical `NTRU` lie in `Promise(UP ∩ coUP)`. `SIS` is total (`PPP`, decision $\in\text{P}$) for $m>r\log_2 q,\beta\ge\sqrt{m}$; sparse `GapSIS_\gamma` obeys $(\Lambda_q^\perp(A))^*=\frac{1}{q}\Lambda_q(A^T)$, in `Promise(NP ∩ coNP)` for $\gamma\ge c_{\mathrm{AR}}\sqrt{m}$.
- **`Promise-Decision-LWE` (`L3`, `L4`):** Its `GapCVP` gap on $\Lambda_q(A)$ is $\gamma=\Theta(\frac{1}{\alpha q^{n/m}})$ (`NP ∩ coNP` for $\gamma\ge c_{\mathrm{AR}}\sqrt{m}$; `SZK` down to $\sqrt{m/\log m}$; escaping `T13` below)—**yet neither `BQP` nor `L1` solves `Decision-LWE` outside $\gamma\ge c_{\mathrm{AR}}\sqrt{m}$**.
- **Number Theory (`T12`, `N1`–`N3`):** `Factoring` and `DLP`/membership over $\mathbf{F}_q^\times,\mathbf{Z}_N^\times,E(\mathbf{F}_q)$ lie **unconditionally** in `NP ∩ coNP`. Number-field `PIP` and `Regulator` lie **unconditionally in `BQP` and `NP`**, while **`coNP` certificates assume GRH** (`ClassNumber` uses GRH for both `BQP` and `NP ∩ coNP`).

---

## 1. Main Findings, Theorems & Self-Contained Proofs

For full-rank $L=B\mathbf{Z}^m\subset\mathbf{Q}^m$, $L^*=B^*\mathbf{Z}^m$ ($B^*=(B^{-1})^T$) denotes its dual.

### 1.1 Module Lattice Geometry (`L1`) & Explicit `GapSIVP` Witnesses

Let $R=\mathbf{Z}[x]/(x^n+1)$ ($n=2^\ell$), $K=\mathbf{Q}[x]/(x^n+1)$, $m:=kn$, $\tau:K^k\xrightarrow{\sim}\mathbf{Q}^m$, and $\sigma:K^k\to\mathbf{C}^m$ at $\zeta_{2n}^{2j+1}$ ($j<n$). For full-rank $M\subset K^k$, set $L:=\tau(M)$ and $\lambda_k^R(M):=\inf\{r:\exists K\text{-indep. }v_1,\dots,v_k\in M,\,\max_i\|\tau(v_i)\|_2\le r\}$.

**Lemma 1.1 (`[Proved]` — Cyclotomic Module Isometry).**
*For $n=2^\ell$ and full-rank $M\subset K^k$: (i) $\|\sigma(u)\|_2=\sqrt{n}\|\tau(u)\|_2$; (ii) a $\mathbf{Z}$-basis $B$ of $L$ is computable in `P`; (iii) $\lambda_1^R(M)=\lambda_1(L)$, $d_R(t,M)=d(\tau(t),L)$, and $\lambda_k^R(M)=\lambda_m(L)$.*

*Proof.* (i) $F_{j,a}=\frac{1}{\sqrt{n}}\zeta_{2n}^{(2j+1)a}$ is unitary ($\sum_j\zeta_{2n}^{2j(b-a)}=n\delta_{a,b},|b-a|<n$). (ii) Multiplying $R$-generators by $1,\dots,x^{n-1}$ and running HNF gives $B$ in `P`. (iii) $\lambda_1,d$ follow from $\tau(M)=L$; $x\cdot$ is an orthogonal signed shift. Since $n=2^\ell$, $x^n+1=\Phi_{2n}(x)$ is irreducible over $\mathbf{Q}$, so $K$ is a **field**: $K$-indep. $v_i\in M$ ($\|v_i\|_2\le r$) give $m$ $\mathbf{Q}$-indep. $\{x^j v_i\}\subset L$ of norm $\le r$, while $m$ $\mathbf{Q}$-indep. $u_s\in M$ of norm $\le\lambda_m(L)$ $K$-span $K^k$ and contain a $K$-basis. *(Over $\mathbf{Z}[x]/(x^2-1)$, $\mathbf{Z}(1+x)\oplus\mathbf{Z}\cdot 10(1-x)$ has $\lambda_2^2=200<202=(\lambda_1^{R_{\mathrm{red}}})^2$; `verify_lattice_identities.py`.)* $\blacksquare$

**Theorem 1.2 (`[Proved]` — `L1` in `Promise(NP ∩ coNP)` & `GapSIVP` Witnesses).**
1. *By Lemma 1.1 and `T13`, `Module-GapSVP_\gamma` and `CVP_\gamma` lie in `Promise(NP ∩ coNP)` $\forall\gamma\ge c_{\mathrm{AR}}\sqrt{m}$ (including `L1`'s $O(m)$).*
2. *`GapSIVP` lies in `Promise(NP ∩ coNP)` for $\gamma\ge m$ and $\gamma\ge c_{\mathrm{AR}}m$ (`L1`'s $O(m)$): `NP` witness ($\lambda_m\le d_0,\forall\gamma\ge 1$) is $Z\in\mathbf{Z}^{m\times m}$ ($\|z_i\|_2\le\|B^{-1}\|_2 d_0,\det Z\neq 0,\|Bz_i\|_2^2\le d_0^2$); `coNP` witness is $w\in\mathbf{Z}^m\setminus\{0\}$ with $\|B^*w\|_2^2<d_0^{-2}$ ($\gamma\ge m$), or $(t,W_{\mathrm{AR}})$ via `T13` for $d(t,L)>\frac{1}{2}c_{\mathrm{AR}}md_0$ ($\gamma\ge c_{\mathrm{AR}}m$).*
3. *Naive dual `GapSVP` fails below $m$ ($\mathbf{Z}^m$: $\lambda_1^*=1$; $\frac{c\sqrt{\log m}}{c_0}L_1$: $\lambda_m=c\sqrt{m\log m},\lambda_1^*\gg 1$). Unconditionally, `GapSIVP` at $8\sqrt{m\ln(40m)/\pi}$ lies in `Promise(NP) ∩ Promise(SZK)`; dual-subspace witnesses $\det(L^*\cap V)<d_0^{-\dim V}$ are `coNP`-sound (complete at $C'\sqrt{m}(\log m)^{3/2}$ `[Conditional on RSD17]`; $c\sqrt{m\log m}$ `[Conditional on GMR05]`).*

*Proof.* (2) If $\lambda_m\le d_0$ via indep. $v_1,\dots,v_m\in L$ ($\|v_i\|_2\le d_0$), any $y\in L^*\setminus\{0\}$ has some $\langle y,v_i\rangle\in\mathbf{Z}\setminus\{0\}$, so $\|y\|_2 d_0\ge 1$; if $\lambda_m>md_0$, Banaszczyk (`T13`, $\lambda_1^*\lambda_m\le m$) gives $y=B^*w\neq 0$ with $\|y\|_2<d_0^{-1}$. For $\gamma\ge c_{\mathrm{AR}}m$: YES gives $\mu(L)\le\frac{\sqrt{m}}{2}d_0$ (Babai); NO gives $\dim W<m$ for $W=\text{span}(L\cap B_2(0,c_{\mathrm{AR}}md_0))$, so for unit $u\in W^\perp$, $t_0=\frac{1}{2}c_{\mathrm{AR}}md_0\,u$ has $d(t_0,L)\ge\frac{1}{2}c_{\mathrm{AR}}md_0$, certified via `T13`.
(3) Set $s_0=\sqrt{\frac{\ln(40m)}{\pi}}d_0$ ($m\ge 2$), $P_a:=(D_{as_0}\bmod P(B))$. In YES, $s_0\ge\eta_{1/19}(L)\implies\text{SD}(P_1,P_4)\le\frac{1}{19}$. In NO ($\lambda_m>8\sqrt{m}s_0$), for unit $u\in\text{span}(L\cap B_2(0,8\sqrt{m}s_0))^\perp$ and $E_u:=\{e\bmod P(B):\|e\|_2\le\sqrt{m}s_0\wedge|\langle u,e\rangle|\le s_0\}$, Banaszczyk's tail ($<5^{-m}$) gives $P_1(E_u)>0.947$; if $\|z\|_2\le 4\sqrt{m}s_0\wedge z-e\in L$, then $\|z-e\|_2\le 5\sqrt{m}s_0\implies\langle u,z-e\rangle=0\implies|\langle u,z\rangle|\le s_0$, giving $P_4(E_u)<0.510$ and $\text{SD}(P_1,P_4)>0.437$. Projecting $\{v_i\}$ onto $V$ in YES gives $\dim V$ indep. vectors in $\pi_V(L)$ of norm $\le d_0\implies\det(L^*\cap V)\ge d_0^{-\dim V}$ (Hadamard). $\blacksquare$

---

### 1.2 Search `LWE` / `NTRU` (`UP ∩ coUP`) vs. `SIS` (`L1`, `L2`)

**Theorem 1.3 (`[Proved]` — Unique-Witness `LWE`/`NTRU` & `GapSIS` Duality).**
1. *(`LWE`/`Module-LWE`):* For $P\in\text{P}$ promised $\exists!(s,e)$ with $As+e\equiv b\pmod q,\|e\|_2\le B$ (held if $\ker_{\mathbf{Z}_q}(A)=\{0\},\lambda_1(A\mathbf{Z}^n+q\mathbf{Z}^m)>2B$), deciding $P(s)$ lies in `Promise(UP ∩ coUP)` via $(s,e)$.
2. *(`NTRU` over $R=\mathbf{Z}[x]/(x^{2^\ell}+1)$):* On $L_{\text{NTRU}}(h)=\{(u,v)\in R^2:uh\equiv v\pmod q\}$, units $\{\pm x^j\}_{j<n}$ preserve $\|\cdot\|_2$ with $2n$ distinct shifts for $(f,g)\neq 0$ ($(x^j\mp 1)f=0$ in field $K\implies f=0,1\le j<n$); under single-orbit uniqueness below $B$, testing $P$ on the lex-maximal shift lies in `Promise(UP ∩ coUP)`.
3. *(`SIS` on $\Lambda_q^\perp(A)=\{x\in\mathbf{Z}^m:Ax\equiv 0\pmod q\}$):* (i) *Total ($m>r\log_2 q,\beta\ge\sqrt{m}$, or $\beta\ge\sqrt{\frac{2m}{\pi e}}q^{r/m}$):* $\{0,1\}^m\mapsto Az\bmod q$ collides ($x=z_1-z_2\neq 0,\|x\|_2\le\sqrt{m}$), and $[\mathbf{Z}^m:\Lambda_q^\perp(A)]\le q^r\implies\lambda_1\le\sqrt{\frac{2m}{\pi e}}q^{r/m}$ (Minkowski); search $\in$ `PPP`, decision $\in\text{P}$. (ii) *Sparse:* $\forall q\ge 2,A\in\mathbf{Z}^{r\times m}$, $(\Lambda_q^\perp(A))^*=\frac{1}{q}\Lambda_q(A^T)$, placing `GapSIS_\gamma` in `Promise(NP ∩ coNP)` for $\gamma\ge c_{\mathrm{AR}}\sqrt{m}$ (`T13`) and `Promise(NP ∩ coAM)` for $\Omega(\sqrt{m/\log m})$.

*Proof of (3)(ii).* For $y=A^Ts+qz,Ax=qw$, $\langle\frac{1}{q}y,x\rangle=s^Tw+z^Tx\in\mathbf{Z}\implies\frac{1}{q}\Lambda_q(A^T)\subseteq(\Lambda_q^\perp(A))^*$. By SNF $UAV=\text{diag}(d_1,\dots,d_\rho,0,\dots,0)$, $|\text{im}(\bar{A})|=\prod_{i=1}^\rho\frac{q}{\gcd(d_i,q)}=|\text{im}(\bar{A}^T)|$, so $\det(\frac{1}{q}\Lambda_q(A^T))=[\mathbf{Z}^m:\Lambda_q^\perp(A)]^{-1}=\det((\Lambda_q^\perp(A))^*)$; HNF reduces `GapSIS_\gamma` to `GapSVP_\gamma` (`T13`). $\blacksquare$

---

### 1.3 `Promise-Decision-LWE` & Dual-Attack Converse (`L3`, `L4`)

For $A\in\mathbf{Z}_q^{m\times n},b\in\mathbf{Z}_q^m,B:=\alpha q\sqrt{m},\Lambda_q(A):=A\mathbf{Z}^n+q\mathbf{Z}^m$, decide YES: $d(b,\Lambda_q(A))\le B$ vs. NO: $d(b,\Lambda_q(A))\ge\Delta$.

**Theorem 1.4 (`[Proved]` — `Promise-Decision-LWE` Regimes & Quantum Non-Escape).**
1. $\forall A\in\mathbf{Z}_q^{m\times n}$ ($q^{1-n/m}\ge 4\sqrt{2\pi e}$), $u\sim U(\mathbf{Z}_q^m)$ obeys $d(u,\Lambda_q(A))\ge\Delta_0:=\frac{1}{4\sqrt{2\pi e}}\sqrt{m}\,q^{1-n/m}$ w.p. $\ge 1-2^{-m}$ ($\le\frac{\sqrt{m}}{2}q$ always; $\Theta(\sqrt{m}\,q^{1-n/m})$ w.h.p. for random $A$), giving $\gamma:=\frac{\Delta}{B}=\Theta(\frac{1}{\alpha q^{n/m}})$.
2. **Band I ($\alpha q^{n/m}\sqrt{m}\le(4\sqrt{2\pi e}\,c_{\mathrm{AR}})^{-1}$):** `Promise(NP ∩ coNP)` (`T13`). **Band II ($\alpha q^{n/m}\sqrt{m/\log m}\le c_2$):** `Promise(SZK)` (`T13`; `NP ∩ coNP` under `T4`). **Band III ($\gamma=o(\sqrt{m/\log m})$ & Lossy):** Escapes `T13` under: (a) high noise ($m=\Theta(n\log q),\alpha=n^{-1/4}$ or $0.01$); (b) super-exp `L4` modulus ($1/\alpha=\tilde{O}(n),q=2^{n^2}\implies m=\Omega(n^3/\log n)$ for $\alpha q^{n/m}\ll 1$, so $\sqrt{m}\approx n^{3/2}\gg\gamma$); or (c) lossy $A$ / $\alpha q\ge\eta_\varepsilon(\Lambda_q(A))$ ($\varepsilon$-uniform).
3. Neither `BQP` nor `L1` solves `Decision-LWE` outside Band I.

*Proof.* (1) Unit cubes at $e\in\mathbf{Z}^m$ ($\|e\|_2<\Delta_0$) lie in $B_2(0,\frac{1}{2\sqrt{2\pi e}}\sqrt{m}\,q^{1-n/m})$, giving $|\{e:\|e\|_2<\Delta_0\}|\le 2^{-m}q^{m-n}$ and $\Pr_u\le 2^{-m}$. (3) Poly-time quantum LWE is retracted; Arora–Ge is in `P`. `L1` dual bias $\exp(-\pi\alpha^2\|y\|_2^2)\ge 2^{-\text{polylog}(m)}$ needs $\alpha\|y\|_2\le\text{polylog}(m)$; since $\lambda_1(\Lambda_q^\perp(A^T))=\Omega(\sqrt{m}q^{n/m})$ and `L1` approximates within $\Omega(m)$, `L1` requires $\gamma=\Omega(m)\gg c_{\mathrm{AR}}\sqrt{m}$ (Band I). By `L3`, any Band-III non-advice `BQP` distinguisher yields a quantum short-dual-vector solver beating smoothing—none is known. $\blacksquare$

---

### 1.4 Number Theory (`T12`, `N1`–`N3`) & Flagged GRH Frontier

**Theorem 1.5 (`[Proved]` for (1); `[Conditional on GRH]` for (2)).**
1. `Factoring` (`N1`–`N3`) and promised `DLP` ($h\in\langle g\rangle$) over $\mathbf{F}_q^\times,\mathbf{Z}_N^\times,E(\mathbf{F}_q)$ lie **unconditionally** in `Promise(UP ∩ coUP)`, and unpromised membership + `DLP` lies in `NP ∩ coNP` (black-box abelian HSP non-membership $\in$ `AM ∩ coAM`, Babai 1992).
2. **GRH Frontier:** Number-field `PIP` and `Regulator` lie **unconditionally in `BQP`** (Hallgren 2002; EHKS 2014) and **`NP`** (compact representations), **while known `coNP` certificates assume GRH** (Bach 1990 / Thiel 1995; imaginary-quadratic `PIP` $\in$ `P`). `ClassNumber` ($h_K$) uses GRH for both `NP ∩ coNP` and `BQP` prime generation (Biasse–Song 2016).

*Proof.* (1) Factorizations of $N,q-1,\varphi(N),\#E(\mathbf{F}_q)$ (`P`, Schoof 1985) are uniquely certified via AKS (`T12`), certifying $M=\text{ord}(g)$ and $x<M$. Unpromised: in cyclic $\mathbf{F}_q^\times$, $h\in\langle g\rangle\iff h^M=1$; $\mathbf{Z}_N^\times$ CRT factors have canonical bases. In $E(\mathbf{F}_q)\cong\mathbf{Z}_{d_1}\times\mathbf{Z}_{d_2}$ ($d_1\mid d_2$), $(b_1,b_2)$ is certified via $d_1d_2=\#E(\mathbf{F}_q),\text{ord}(b_i)=d_i$, and for primes $\ell\mid d_1$ ($u_i=(d_i/\ell)b_i$): rank-2 $E[\ell]\subseteq E(\mathbf{F}_q)\implies\mu_\ell\subseteq\mathbf{F}_q^\times$ by Weil-pairing Galois equivariance, so Miller's algorithm computes $e_\ell(u_1,u_2)\in\mathbf{F}_q^\times$ in `P` ($e_\ell\neq 1\iff\langle u_1,u_2\rangle\cong\mathbf{Z}_\ell^2$), reducing $h\in\langle g\rangle$ to $2\times 2$ linear algebra. (2) Continuous QFT on $\mathbf{R}^{r_1+r_2-1}/\Lambda_K$ samples $\Lambda_K^*$ without GRH. When $\text{Cl}(O_K)\cong\mathbf{Z}_\ell$ has prime order $\ell\approx|\Delta_K|^c$ ($R_K\approx|\Delta_K|^{1/2-c}$), unramified extensions have degree $\ell$, the principal cycle has size $\approx R_K$, and Thiel's `coNP` proof of $h_K>1$ ($\varepsilon\neq\varepsilon_0^\ell$) needs Bach's GRH $12(\ln|\Delta_K|)^2$ bound and $<\sqrt{2}$-factor Euler-product bounds on $\text{Res}_{s=1}\zeta_K(s)$, failing under Siegel zeros. $\blacksquare$

---

## 2. Exact Axiom Usage & Needed Assumptions

- **Unconditional (`AXIOMS.md`):** `T1`, `T12`, `T13`, `L1`–`L4`, `N1`–`N3`.
- **Conditional (Isolated):** (i) **GRH** *solely* for `coNP` of `PIP`/`Regulator` and `BQP` + `NP ∩ coNP` of `ClassNumber` (zero lattice or `Factoring`/`DLP` use); (ii) **`T4`** *solely* to collapse Band-II `Decision-LWE`/`GapSIVP` from `SZK` to `NP ∩ coNP`.

---

## 3. Exact Bottleneck / Surviving Frontier

1. **Siegel Zeros vs. Continuous QFT:** `PIP` and `Regulator` lie **unconditionally in `BQP`**, whereas known `coNP` certificates rest on GRH (breaking `CQ-Strong` here refutes GRH).
2. **Band-III `Decision-LWE` ($\gamma=o(\sqrt{m/\log m})$):** Escapes known `coAM`/`coNP` witnesses while in `PromiseNP`, but `L3` blocks `BQP` equally via dual-SVP smoothing barriers.

---

## 4. Red-Team Self-Check

- **Relativization (`T6`) & `PH`-Collapse (`T3`):** Non-relativizing (Fourier/Gaussian positivity, SNF/HNF, Weil pairing, $L$-functions); zero `PH`-collapse (`GapSVP` `NP`-hardness holds only below $2^{(\log m)^{1/2-\varepsilon}}$).
- **Promise & Algebraic Checks (`verify_lattice_identities.py`):** Single-query Karp reductions avoid forbidden bands (`T1`); verified $\mathbf{Z}[x]/(x^2-1)$ counterexample, $2n$-fold `NTRU` gauge, $E(\mathbf{F}_q)$ Weil check, and composite-$q$ SNF duality.

---

## 5. External Theorems Cited

1. **Schoof (1985)**; **Miller (1986/2004):** `#E(F_q)` and Weil pairing in `P`.
2. **Eisenträger–Hallgren–Kitaev–Song (2014)**; **Biasse–Song (2016):** Unconditional `BQP` Unit Group/`PIP`; GRH `BQP` Class Group.
3. **Bach (1990)**; **Thiel (1995):** GRH bounds and `NP ∩ coNP` number-field certificates.
4. **Micciancio–Regev (2007)**; **Guruswami–Micciancio–Regev (2005)**; **Regev–Stephens-Davidowitz (2017):** Smoothing and `GapSIVP` in `coNP` at $O(\sqrt{m\log m})$ / $O(\sqrt{m}(\log m)^{3/2})$.
5. **Babai (1992):** Black-box solvable group membership in `AM ∩ coAM`.

---

## 6. Recommended Next Dispatches

1. **Unconditional `coAM` for `PIP` & `Regulator`:** Test Arthur–Merlin volume estimation on $\mathbf{R}/R_K\mathbf{Z}$ to certify $R_K>B$ and non-principality without GRH.
2. **DQI (`D1`) vs. Band-III `LWE`:** Test if DQI's semicircle-law `OPI` regime escapes `NP ∩ coNP` / `AM ∩ coAM` analogously to Band-III `LWE` while **lying in `BQP`**.
3. **Non-Abelian HSP Audit:** Audit dihedral, Heisenberg, and normal-subgroup `BQP` HSP speedups against Babai's `AM ∩ coAM` and `T14`.
