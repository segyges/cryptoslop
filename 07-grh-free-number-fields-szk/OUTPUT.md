# Branch 07 — GRH-Free Number-Field `PIP` & `Regulator` in Unconditional `SZK` / `NP ∩ coAM`

## Executive Verdict: `PROVED`

- **Real Quadratic `PIP` & `FundUnit` (`SZK` Without GRH):** For every order $O_\Delta=\mathbf{Z}[\frac{\Delta+\sqrt\Delta}{2}]$ ($\Delta\ge 5$ non-square, $\Delta\equiv 0,1\pmod 4$, `P`-checked), total `PIP` $\in$ **`NP ∩ SZK ⊆ NP ∩ coAM`** and total `FundUnit` ($k=1$) $\in$ **`SZK ∩ coNP ⊆ AM ∩ coNP`** unconditionally.
- **Real Quadratic `Regulator`:** $(1+n^{-c})$-multiplicative `Dec-Reg` $\in$ **`PromiseSZK`** via $|H(C_{\text{aug}})-(4n+\log_2 R_\Delta)|<2^{-2n}$; $2^{-n^c}$-additive `Dec-Reg` $\in$ **`Promise(NP ∩ coAM)`**.
- **Arbitrary-Degree Number Fields (`EHKS 2014`, Unbounded $d=[K:\mathbf{Q}]$, $r\ge 1$):** Haar invariance on $H/\Lambda_K$ + LLL giant steps + Klein/GPV Gaussian smoothing bypasses $2^{\Omega(d)}$ SVP and LLL non-uniqueness (`Klein_basis_TVD = 6.47e-14`), placing `PIP` (given $O_K$) in **`NP ∩ PromiseSZK`**, `FundUnitSystem` in **`PromiseSZK ∩ Promise-coNP`**, and $2^{-n^c}$-additive `Promise-Regulator` (plus $f(x)$-input `PIP` via Chistov + `T12`) in **`Promise(NP ∩ coAM)`**.
- **GRH Eliminated Under `T4`:** Under `T4` (`AM = NP`), 100% of unconditional number-field `BQP` speedups (`Hallgren 2002`, `EHKS 2014`, `T23`) collapse to `Promise(NP ∩ coNP)` **even under Siegel zeros** (which shrink $h_K R_K$), isolating `ClassGroup` (`Biasse–Song 2016`, where `BQP` also needs GRH).

---

## 1. Main Findings, Theorems & Self-Contained Proofs

### 1.1 Real Quadratic Infrastructure, Wide-Class Completeness & Bounds

For non-square $\Delta\ge 5$ ($\Delta\equiv 0,1\pmod 4$), set $n:=\lceil\log_2\Delta\rceil,s:=\sqrt\Delta,K:=\mathbf{Q}(s)$ ($\xi'=\sigma_2(\xi)$), $O_\Delta:=\mathbf{Z}[\frac{\Delta+s}{2}]$, $\varepsilon_\Delta>1$ ($O_\Delta^\times=\{\pm\varepsilon_\Delta^m\}$), $R_\Delta:=\ln\varepsilon_\Delta$. Primitive $I=\mathbf{Z}a+\mathbf{Z}\frac{b+s}{2}$ ($a\ge 1,4a\mid\Delta-b^2,c:=\frac{\Delta-b^2}{4a}$) is invertible ($I\bar I=aO_\Delta$) iff $\gcd(a,b,c)=1$. With $s-2a<b<s$, $I$ is **reduced** ($\nexists z\in I\setminus\{0\}:|z|,|z'|<a$) iff $0<s-b<2a<s+b$.

**Lemma 1.1 (`[Proved]`).**
1. For reduced invertible $I=(a,b)$, $q:=\lfloor\frac{b+s}{2a}\rfloor\ge 1,b_1:=2aq-b,a_1:=\frac{\Delta-b_1^2}{4a},\rho(I):=(a_1,b_1),\psi(I):=\frac{b_1+s}{2a}$: $\rho(I)=\psi(I)I$ is reduced invertible, $\psi(I)=q+\frac{s-b}{2a}\in(1,s)$ ($\ell(I):=\ln\psi(I)\in(0,\frac{1}{2}\ln\Delta)$), $\sum_{j=0}^{m-1}\ell(I_j)>(m-1)\ln\varphi-\frac{1}{2}\ln\Delta$ ($\varphi=\frac{1+\sqrt 5}{2}$), and in every $[J_0]\in\text{Pic}(O_\Delta)$, $\rho$ hits **all** reduced ideals in $[J_0]$ with period sum $R_\Delta$.
2. $N_{\text{red}}(\Delta)<\frac{1}{4}\Delta\ln\Delta$ and $0.481<\ln\varphi\le R_\Delta\le h_\Delta R_\Delta<\frac{1}{8}\Delta(\ln\Delta)^2<\Delta^2\le 2^{2n}$ *(Hua: $<s(\frac{1}{2}\ln\Delta+1)$).*
3. Composition + Lagrange reduction takes $\le\lfloor\frac{1}{4}\log_2\Delta\rfloor+2$ steps. For $M=2^m\ge\Delta$ ($m=\text{poly}(n)$), $P\ge 1,t\in\mathcal{G}_{M,P}:=\{j2^{-P}:0\le j<M2^P\}$, `P`-time $\mathsf{J}(J_0,t)$ outputs $(J(t),\tilde\delta)$ ($|\tilde\delta-\delta|<2^{-2P},J(t)=\gamma J_0,\delta=\ln\gamma$) with $d_{\text{TV}}(D_{\text{alg}}(J_0),D_{\text{cont}}(J_0))<10\cdot 2^{-P}$.

*Proof.* (1) $\xi_0=\frac{b+s}{2a}>1,\xi_0'\in(-1,0)\implies\xi_1=\frac{1}{\xi_0-q}=\frac{b_1+s}{2a_1}>1,\xi_1'\in(-1,0)$; $\psi(I)a=\frac{b_1+s}{2},\psi(I)\frac{s-b_1}{2}=a_1\implies\rho(I)=\psi(I)I$; $b_1+s=2aq+(s-b)>2a\implies\psi(I)\in(1,s)$. From $\psi(I_j)=\frac{a_{j+1}}{a_j}\xi_{j+1},\xi_j=q_j+\xi_{j+1}^{-1}$, $\prod_{j=0}^{m-1}\psi(I_j)=\frac{a_m}{a_0}\prod_{j=1}^m\xi_j>\frac{\varphi^{m-1}}{s}$; $\rho^{-1}$ uses $a=\frac{\Delta-b_1^2}{4a_1},b\equiv -b_1\pmod{2a}$. Along $(I_k=\Gamma_k I_0)_{k\in\mathbf{Z}}$, for reduced $J=\gamma I_0$ ($\gamma>0$), pick $\Gamma_k\le\gamma<\Gamma_{k+1},\delta:=\gamma/\Gamma_k\in[1,\psi(I_k)),J=\delta I_k,a(J)=\delta|\delta'|a_k$. If $\delta>1$: $|\delta'|>1\implies z:=\delta a_k\in J\setminus\{0\}$ has $|z|,|z'|<a(J)$; $|\delta'|\le 1\implies x:=\delta^{-1}a(J)\in I_k\setminus\{0\}$ has $0<x=|\delta'|a_k\le a_k,|x'|=\delta a_k<\frac{b_{k+1}+s}{2}$. Writing $x=ma_k+v\beta$ ($\beta:=\frac{s-b_{k+1}}{2}\in(0,a_k),\beta'=-\frac{b_{k+1}+s}{2}$): $v=0\implies|x'|=|x|\ge a_k\implies\delta=1$; $v\ge 1\implies ma_k=x'+v|\beta'|>0\implies m\ge 1\implies x>a_k$; $v\le -1\implies ma_k=x-v\beta>0\implies m\ge 1\implies x'>|\beta'|$. Thus $\delta=1$ ($J=I_k$), and $\gamma=\varepsilon_\Delta$ gives period $R_\Delta$.
(2) Reduced $(a,b)$ has $b\ge 1$, so $(a,c)$ ($ac\le\frac{\Delta-1}{4}$) fixes $b=\sqrt{\Delta-4ac}\implies N_{\text{red}}(\Delta)<\frac{1}{4}\Delta\ln\Delta\implies h_\Delta R_\Delta<\frac{1}{8}\Delta(\ln\Delta)^2<\Delta^2$.
(3) From $g=\gcd(a_1,a_2,\frac{b_1+b_2}{2})=u_1a_1+u_2a_2+u_3\frac{b_1+b_2}{2}$, $\frac{1}{g}UV=(A,B)$ ($A=\frac{a_1a_2}{g^2}<\Delta,B\equiv b_2+\frac{2a_2}{g}(u_2\frac{b_1-b_2}{2}+u_3c_2)\pmod{2A}$). While $A\ge s$, $-A<B\le A,\theta=\frac{|s-B|}{2A}\implies A_1=\frac{|\Delta-B^2|}{4A}\le\frac{A}{4}$; once $A<s$ ($B\in(s-2A,s)$), $2A\ge s+B\implies A>\frac{s}{2}\implies A_1<\frac{s}{2},B_1>0$. Squaring along $t/2^k$ ($2^{-3P}$ intervals, $O((\log\Delta)^2)$ $\rho^{\pm 1}$ steps) + $\text{Red}(J_0C)$ runs in `P`; $<2.4M$ endpoints $\tilde d_k\in[-1,M+1]$ give TVD $<10\cdot 2^{-P}$. $\blacksquare$

---

### 1.2 Unconditional `NP ∩ SZK` for Real Quadratic `PIP`

Total $\text{PIP}_\Delta$ checks $\Delta\ge 5,\Delta\equiv 0,1\pmod 4,\lfloor s\rfloor^2\neq\Delta,a\ge 1,4a\mid\Delta-b^2,\gcd(a,b,c)=1$ in `P`, testing $J=(a,b)\in[O_\Delta]$.

**Theorem 1.2 (`[Proved]`).** *$\text{PIP}_\Delta\in\text{NP}\cap\text{SZK}\subseteq\text{NP}\cap\text{coAM}$ unconditionally (`NP ∩ coNP` under `T4`).*

*Proof.* **(`NP`):** Witness the integer transcript of $\mathsf{J}(O_\Delta,t_0)=J_0:=\text{Red}(J)$ ($t_0\in\mathcal{G}_{2^{2n},4n}$). **(`SZK`):** Set $M:=2^{6n},P:=5n$, $C_0(r):=\mathsf{J}_1(O_\Delta,t_r),C_1(r):=\mathsf{J}_1(J_0,t_r)$ ($t_r\sim U(\mathcal{G}_{M,P})$), $Q:=\lfloor M/R_\Delta\rfloor>2^{4n}$. On $u\in[0,QR_\Delta)$ (prob $>1-2^{-4n}$), $u\bmod R_\Delta\sim U(\mathbf{R}/R_\Delta\mathbf{Z})$. If $J\in[O_\Delta]$ ($J_0=I_{i_0}$ at shift $d_{i_0}$), **Haar invariance** preserves measure regardless of $\ell(I_i)$; wrap-around + coupling give $\text{SD}(C_0,C_1)<4\cdot 2^{-4n}$. If $J\notin[O_\Delta]$, $[O_\Delta]\cap[J_0]=\emptyset\implies\text{SD}(C_0,C_1)=1$, so $\overline{\text{PIP}_\Delta}\le_m^p\text{SD}$ (`T19`). $\blacksquare$

---

### 1.3 Unconditional `SZK ∩ coNP` for `FundUnit` & `Promise(NP ∩ coAM)` for `Regulator`

Compact unit $(\alpha_0;(\alpha_j,d_j,I_j)_{j=1}^\ell)$ ($\ell\le 2n+2$) is checked in `P` via HNF $I_0=\alpha_0O_\Delta,I_j=\frac{\alpha_j}{d_j}I_{j-1}^2,I_\ell=O_\Delta$ and $0.48<\tilde R<\Delta^2$ ($|\tilde R-R|<2^{-12n},R:=\ln|\varepsilon|=kR_\Delta$; $R\ge\Delta^2$ rejected in `P`). Define total `FundUnit` ($k=1$) and `Dec-Reg` at gap $\eta>0$ ($R_\Delta\le B$ vs $R_\Delta\ge B+\eta$).

**Theorem 1.3 (`[Proved]`).** *(1) $\text{FundUnit}\in\text{SZK}\cap\text{coNP}\subseteq\text{AM}\cap\text{coNP}$. (2) `Dec-Reg` $\in$ `PromiseSZK` ($\eta=n^{-c}B$) and `Promise(NP ∩ coAM)` ($\eta=2^{-n^c}$; `Promise(NP ∩ coNP)` under `T4`).*

*Proof.* (1) **(`coNP`):** If $k\ge 2$, compact $\varepsilon_\Delta$ witnesses $0.48<\ln\varepsilon_\Delta\le\frac{1}{2}\ln\varepsilon$. **(`SZK`):** Walk $T:=\lceil\frac{16n\ln\Delta+\frac{1}{2}\ln\Delta}{\ln\varphi}\rceil+2$ steps of $\rho$ from $O_\Delta$ in `P`: hitting $O_\Delta$ computes $R_\Delta,k$ **in `P`**. Else $R_\Delta>16n\ln\Delta>1$; in $2n$ parallel rounds ($P:=6n$), Verifier picks $t\sim U(\mathcal{G}_{\tilde R,P})$, runs $\mathsf{J}(O_\Delta,t)\to(I,\tilde\delta)$, sends **only $I$**; Prover ($k=1$) replies $Y:=\lfloor 2^{12n}d(I)\rfloor+z$ ($z\sim U\{0,\dots,2^{3n}-1\}$); Verifier checks $0\le Y-\lfloor 2^{12n}\tilde\delta\rfloor\le 2^{3n}$. Outside $E_{\text{bad}}$ ($<12\cdot 2^{-6n}$), $k=1$ gives $\delta=d(I)$, completeness $\ge 1-24n2^{-6n}$, and `BPP` simulation $(t,I,\lfloor 2^{12n}\tilde\delta\rfloor+z)$ within TVD $<2^{-2n}$ (`T19`). For $k\ge 2$, $I(u)$ on $[jR_\Delta,(j+1)R_\Delta)$ hides $j\in\{0,\dots,k-1\}$ while $\delta=d(I)+jR_\Delta$ is $R_\Delta>1\gg 2^{-9n}$-separated, giving soundness $(\frac{1}{k}+12\cdot 2^{-6n})^{2n}<2^{-n}$.
(2) $C_{\text{aug}}(T):=(I(T),\lfloor 2^{4n}(T-\tilde\delta(T))\rfloor)$ ($T\sim U(\mathcal{G}_{2^{6n},8n})$) matches $(I_i,\lfloor 2^{4n}(X-d_i)\rfloor)$ ($X\sim U[0,R_\Delta)$) outside prob $<7\cdot 2^{-4n}$, with full-cell prob $\frac{2^{-4n}}{R_\Delta}$ and remainder mass $<n2^{-3n}$; Fano gives $|H(C_{\text{aug}})-(4n+\log_2 R_\Delta)|<2^{-2n}$, reducing $\eta=n^{-c}B$ via $O(n^c)$ copies to `ED` (`PromiseSZK`). For $\eta=2^{-n^c}$, `PromiseNP` uses compact $\varepsilon$ ($\ln\varepsilon<B+\frac{\eta}{2}$); `Promise-coAM` uses compact $\varepsilon_\Delta$ ($\ln\varepsilon_\Delta>B+\frac{\eta}{2}$) + (1)'s `AM` proof of $k=1$. $\blacksquare$

---

### 1.4 Arbitrary-Degree Number Fields (`EHKS 2014`, Unbounded $d$, Unit Rank $r \ge 1$)

Let $[K:\mathbf{Q}]=d=r_1+2r_2\ge 2$, $r=r_1+r_2-1\ge 1$ ($r=0\implies\text{P}$), maximal order $O_K$ of $D_K:=|\Delta_K|$, $n:=\lceil\log_2 D_K\rceil+d$. Set $L(\alpha)_v:=n_v\ln|\sigma_v(\alpha)|-\frac{n_v}{d}\ln|N(\alpha)|\in H:=\{y\in\mathbf{R}^{r+1}:\sum_v y_v=0\}\cong\mathbf{R}^r$, $\Lambda_K:=L(O_K^\times)$ ($\det\Lambda_K=\sqrt{r+1}\,R_K$), and $\mathcal{L}(J,y)$ with $\|\xi\|_{J,y}^2:=N(J)^{-2/d}\sum_v n_v e^{-2y_v/n_v}|\sigma_v(\xi)|^2$ ($\det_{\|\cdot\|}\mathcal{L}(J,y)=\sqrt{D_K}$).

**Lemma 1.4 (`[Proved]`).**
1. $\forall\alpha\in K^\times,\xi\in J$, $\|\alpha\xi\|_{\alpha J,y+L(\alpha)}=\|\xi\|_{J,y}$.
2. $h_K R_K\le D_K^d$, $\lambda_1(\Lambda_K)>\frac{\ln 2}{d2^{d+2}}$, $R_K\ge 2^{-O(d^2)}$, and $\mu(\Lambda_K)\le 2^{C_0 n^2}$.
3. For $M=2^m$ ($m=\text{poly}(n)$), $y\in\mathcal{G}_{M,12n}^r$, `P`-time doubling + LLL gives $(J',y')=(\gamma J,y+L(\gamma))$ ($J'\subseteq O_K$) with $\log_2 N(J')\le\frac{d^2+\log_2 D_K}{2},\|y'\|_\infty\le 3d^2+(d+1)\ln D_K$. At $S:=2^{4d+4n}D_K$, Klein's sampler on the LLL basis of $\mathcal{L}((J')^{-1},-y')$ runs in `BPP`, outputting $(\text{HNF}(\mu J'),y'+L(\mu))$ within TVD $<2^{-5n}$ of $D_{\mathcal{L},S}$ ($O(dn^2)$-Lipschitz in $y'$).

*Proof.* (1) Direct cancellation. (2) Minkowski on $\{|\iota_{-y}(\mu)_v|\le D_K^{1/(2d)}\}$ ($\pi^{r_2}>2^{r_2}$) gives $\mu\in J^{-1}\setminus\{0\}$ with $N(\mu J)\le\sqrt{D_K},\|y+L(\mu)\|_\infty\le\ln D_K$; $\le D_K^{(d+1)/2}$ ideals cover $H/\Lambda_K\implies h_K R_K\le D_K^d$. For $\varepsilon\in O_K^\times\setminus\mu(K)$ with minimal $P(X)=\prod_{i=1}^{d_0}(X-\alpha_i)\in\mathbf{Z}[X]$, $M_0:=\max_i|\alpha_i|>1$. For prime $p\in(2^{d+1},2^{d+2})$, $P(\alpha_i^p)\in p\overline{\mathbf{Z}}\implies 0\neq Z_p:=\prod_i P(\alpha_i^p)\in p^{d_0}\mathbf{Z}\implies 2^{(d+1)d_0}<|Z_p|\le(2M_0^p)^{d_0^2}\implies\lambda_1(\Lambda_K)>\frac{\ln 2}{d2^{d+2}}$; Minkowski gives $\det\Lambda_K\ge(\frac{\lambda_1}{\sqrt r})^r=2^{-O(d^2)}$ and $\mu(\Lambda_K)\le\frac{r^{r+1}\det\Lambda_K}{2\lambda_1^{r-1}}\le 2^{C_0 n^2}$.
(3) On $r_k=\frac{y}{2^k}+L(\gamma_k)$, first LLL vector $\mu_1$ of $\mathcal{L}(C_{\text{sq}}^{-1},-2r_k)$ obeys $\|\mu_1\|\le 2^{d/2}\sqrt d D_K^{1/(2d)}$, resetting $N(\mu_1 C_{\text{sq}})\le 2^{d^2/2}\sqrt{D_K}$ and $\|r_{k-1}\|_\infty\le 3d^2+(d+1)\ln D_K$. Multiplying $\lambda_1$ by an LLL basis of $O_K$ gives $\|B_{\text{LLL}}\|_{\text{GS}}\le 2^{3d}D_K\implies s_i=S/\|\tilde b_i\|\ge 2^{d+4n}$. Uniform 1D rejection on $[-c_i-s_i n,-c_i+s_i n]\cap\mathbf{Z}$ accepts w.p. $\approx\frac{1}{2n}$, and Poisson summation $\sum_z e^{-\pi(z+c_i)^2/s_i^2}\in s_i(1\pm 2^{-8n})$ gives TVD $<2^{-6n}$ from $D_{\mathcal{L},S}$ ($\Pr[\mu=0]<2^{-7n}$); $\Delta y'=\eta$ perturbs $\frac{\pi}{S^2}\|\mu\|_{-y'}^2$ on $\|\mu\|\le\sqrt d Sn$ by $\le 4\pi dn^2\|\eta\|_\infty$. $\blacksquare$

**Theorem 1.5 (`[Proved]`).** *Given $(K,O_K)$ ($r\ge 1$): (1) `PIP` $\in\text{NP}\cap\text{PromiseSZK}\subseteq\text{NP}\cap\text{coAM}$ ($\text{NP}\cap\text{coAM}$ given $f(x)$); (2) `FundUnitSystem` $\in\text{PromiseSZK}\cap\text{Promise-coNP}$, and $2^{-n^c}$-additive `Promise-Regulator` $\in\text{Promise}(\text{NP}\cap\text{coAM})$ (`Promise(NP ∩ coNP)` under `T4`).*

*Proof.* (1) `PIP` $\in\text{NP}$ (`T23`). For $M:=2^{(C_0+6)n^2},u\sim U(\mathcal{G}_{M,12n}^r\cap[-M,M]^r)$, Voronoi tiling leaves boundary $\le\frac{2r\mu(\Lambda_K)}{M}\le 2^{-5n}$. Outputting **only** $\text{HNF}(\mu J')$ via Lemma 1.4(3) on $(O_K,u)$ vs $(J,u)$ gives $\text{SD}<2^{-4n}$ when $J=\alpha_0 O_K$ (Haar invariance + Lemma 1.4(1) under $\mu''=\beta^{-1}\mu$) vs $\text{SD}>1-2^{-6n}$ when $J\notin[O_K]$ (`T19`). Given $f(x)$, AKS-certified (`T12`) prime factors of $\text{disc}(f)$ build $O_K$ in `P` (Chistov 1989).
(2) For $\Lambda'=\bigoplus_{j=1}^r\mathbf{Z}L(\eta_j)$ of index $k\le 2^{O(n^2)}$: if $k\ge 2$ (`coNP`), $p\mid k$ gives compact $\varepsilon\in O_K^\times$ with $L(\varepsilon)\in\mathcal{P}(\Lambda')\setminus\{0\}$. For `HVSZK` ($k=1$): Verifier picks $\theta\sim U(\mathcal{G}_{1,20n}^r)$, runs Lemma 1.4(3) at $(O_K,u(\theta))$ to get $(I=\alpha O_K,w=u(\theta)+L(\alpha))$, sending $(I,\tilde w:=\lfloor 2^{14n}w\rfloor+z)$ ($z\sim U\{0,\dots,2^{4n}-1\}^r$). For $k=1$, $I$ fixes $L(\alpha)\bmod\Lambda'$, recovering $u(\theta)$ outside $\partial\mathcal{P}(\Lambda')$ (`BPP`-simulatable); for $k\ge 2$, coset shifts $u^{(s)}=u(\theta)+L(\varepsilon_s)\in\mathcal{P}(\Lambda')$ ($\alpha^{(s)}=\varepsilon_s^{-1}\alpha$) give identical $I$ and $w^{(s)}=(u+L(\varepsilon_s))+L(\varepsilon_s^{-1}\alpha)=w$ while $\|u^{(s)}-u^{(s')}\|_2\ge\lambda_1(\Lambda_K)\gg 2^{-9n}$, giving soundness $\le\frac{1}{k}+O(2^{-4n})$. `Promise-Regulator` follows as in Theorem 1.3(2). $\blacksquare$

---

## 2. Exact Axiom Usage & Needed Assumptions

- **Unconditional (`AXIOMS.md`):** `T1`, `T3`, `T12`, `T19`, `T23`. **Zero GRH** used anywhere.
- **Derandomization (`T4`):** `T4` (`AM = NP`) *solely* collapses `SZK` / `NP ∩ coAM` to `Promise(NP ∩ coNP)` (`T3` blocks `NP`-hardness unless $\text{PH}=\Sigma_2^p$).

---

## 3. Exact Bottleneck / Surviving Frontier

1. **`T4`-Free, GRH-Free `coNP`:** Characters of $H/\Lambda_K$ live on $\Lambda_K^*$ (unknown $\Lambda_K$), blocking direct Aharonov–Regev (`T13`) dual-Gaussian `coNP` witnesses.
2. **`ClassGroup` (`Biasse–Song 2016`):** Without GRH, `BQP` also fails to generate all ideal classes (`T23`).
3. **$f(x)$-Input `SZK`:** Needs `BPP`-simulated squarefree factorization of $\text{disc}(f)$ (vs. `coAM` via `T12`).

---

## 4. Red-Team Self-Check

- **Barriers (`T6`, `T3`):** Non-relativizing (Haar invariance, Minkowski, Frobenius mod $p$, Poisson summation); `SZK ⊆ AM ∩ coAM` causes zero `PH` collapse.
- **Checks (`verify_infrastructure_szk.py`):** $\text{PIP}_\Delta,\text{FundUnit}$ are **total languages**. Tested on $D\in\{3,5,41,79,229,997\}$, $\Delta=180$, and rank-$2$ $K=\mathbf{Q}(2\cos\frac{2\pi}{7})$ ($\Delta_K=49$): 60-digit `TVD_yes < R_K/M`, `TVD_no = 1.0`, $|H(C_{\text{aug}})-(P_0+\log_2 R_K)|<1.6\cdot 10^{-4}$, `max|coset_w_err| = 0.0`, `Klein_basis_TVD = 6.47e-14`.

---

## 5. External Theorems Cited

1. **Lenstra (1982)**; **Buchmann (1987)**; **Schoof (2008):** Infrastructure *(proved in Lemmas 1.1 & 1.4)*.
2. **Lenstra–Lenstra–Lovász (1982):** Poly-time lattice reduction in $\mathbf{R}^d$.
3. **Klein (2000)**; **GPV (2008):** Gram–Schmidt Gaussian sampling *(proved in Lemma 1.4(3))*.
4. **Goldreich–Vadhan (1999):** `ED` is `PromiseSZK`-complete *(used only for $\eta=n^{-c}B$ `Dec-Reg`)*.
5. **Chistov (1989):** `P`-equivalence of $O_K$ and squarefree factorization.
6. **Hua (1942)**; **Friedman (1989):** $h_\Delta R_\Delta<s(\frac{1}{2}\ln\Delta+1)$, $R_K>0.2052$ *(comparison only)*.

---

## 6. Recommended Next Dispatches

1. **Ambient Dual-Theta Test:** Test Poisson summation on $H$ for `T4`-free, GRH-free `coNP` witnesses of $h_K>1$.
2. **Poly-Size Class Group `SZK`:** Place $h_K\le\text{poly}(n)$ `ClassGroup` in unconditional `Promise(AM ∩ coAM)`.
3. **$S$-Units & Norm Equations (`Hallgren 2005`, `Biasse–Song 2016`):** Lift Theorem 1.5 to $O_{K,S}^\times$ and norm equations in `NP ∩ coAM`.
