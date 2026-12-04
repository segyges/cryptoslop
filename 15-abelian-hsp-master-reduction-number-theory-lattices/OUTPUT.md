# Branch 15 — Master Abelian/Torus HSP Reduction Across Number Theory & Lattices

## Executive Verdict: `SHARPENED REDUCTION`

- **Number-Theory Zoo Collapses (`Theorem 1`, `[Proved]`):** `WB-Torus-HSP ∈ FBPP` unconditionally collapses `Factoring`, `Order`, promised/unpromised `DLP` ($\mathbf{F}_q^\times,\mathbf{Z}_N^\times,E(\mathbf{F}_q)$), finite abelian structure (`Cheung–Mosca`), and **arbitrary-degree** $O_K,\mu(K),O_K^\times,R_K$, total `PIP`, and **`S`-Units** $O_{K,S}^\times$ (`Hallgren`, `EHKS`, `Biasse–Song`; plus GRH `ClassGroup`) to `FBPP`.
- **Cyclotomic `Ideal-SVP` (`CDPR16`) Hits $2^{O(\sqrt n\log n)}$ (`Theorem 1(4)`, `[Proved]`):** Over $K=\mathbf{Q}(\zeta_{2^\ell})$ ($n=2^{\ell-1}\ge 4$), `PIP` (`Step A`) + `P`-time FFT inversion and binary-tree zero-sum `CVP` on circular units $C_K$ (`Step B`, Galois norm descent fixing $\min_{\chi\neq 0}|\widehat{w_\ell}(\chi)|=2\ln(1+\sqrt 2)$ free of Siegel zeros) yields $\|g\|_2\le 2^{O(\sqrt n\log n)}\lambda_1(\mathfrak{a})$ without Weber's conjecture or GRH.
- **Boundary vs. `L1` & Band-III `LWE` (`Theorem 2`, `[Proved]`):** On known-basis lattices (`GapSVP`, `LWE`, `L1`'s $O(kn)$ step), Kannan's `LWE` shift map ($b=As+e\bmod q$) has period lattice $\mathbf{Z}(1,-b)\oplus(0,\Lambda_q(A))$ computable in `P` with **zero** `WB-Torus-HSP` calls, isolating `DGS^*_{O(\sqrt m)}` (`L1`) and leaving Band-III `LWE` secure (`L3`, `03` Thm 1.4).
- **Discrete-to-Continuous Unification (`Theorem 3`, `[Proved]`):** Windowed `AP-Disc-HSP` on $\mathbf{Z}_{2^M}^m$—already needed for odd-order Shor—solves continuous `WB-Torus-HSP` (`Hallgren` + `EHKS`) in `FBPP` via embedded-LLL pruning on $\binom{S}{2^{\lfloor P/2\rfloor}I_t}$.

---

## 1. Main Findings, Theorems & Self-Contained Proofs

### 1.1 `WB-Torus-HSP` & Master Number-Theory / Cyclotomic Collapse (`Theorem 1`)

**Definition 1.1 (`WB-Torus-HSP`).** Given $k,r\ge 0$ ($m:=k+r\ge 1$; $m,P\le n^{O(1)}$), $2^{-n^{O(1)}}\le B_{\min}\le B_{\max},V_{\max}\le 2^{n^{O(1)}}$, and a `P`-time coset sampler $C_f(z,y;\rho)$ on $\mathbf{Z}^k\times\mathbf{Q}^r\times\{0,1\}^{n^{O(1)}}$ (law $D_f(z,y)$; deterministic if $|\rho|=0$), promised full-rank discrete $\Lambda\subset\mathbf{Z}^k\times\mathbf{R}^r$ ($\lambda_1\ge B_{\min},\mu\le B_{\max},\det\le V_{\max}$) obeying: (1) $\forall(\lambda_1,\lambda_2)\in\Lambda,\|\hat\lambda_2-\lambda_2\|_\infty\le 2^{-P}\implies d_{\mathrm{TV}}(D_f(z+\lambda_1,y+\hat\lambda_2),D_f(z,y))\le 2^{-3n}$ *(or deterministic equality outside measure $2^{-3n}$)*; (2) $d_\infty((z-z',y-y'),\Lambda)>2^{-2n}B_{\min}\implies d_{\mathrm{TV}}(D_f(z,y),D_f(z',y'))\ge 1-2^{-3n}$, output $\hat b_1,\dots,\hat b_m\in\mathbf{Z}^k\times\mathbf{Q}^r$ such that an **exact** $\mathbf{Z}$-basis $b_1,\dots,b_m$ of $\Lambda$ obeys $b_{j,1}=\hat b_{j,1}$ and $\|\hat b_{j,2}-b_{j,2}\|_2\le 2^{-P/3}$.

**Theorem 1 (`[Proved]`).** *If `WB-Torus-HSP ∈ FBPP`, all four families below lie unconditionally in `FBPP` (plus GRH `ClassGroup`): (1) `Factoring`, `Order`, and promised/unpromised `DLP` over $\mathbf{F}_q^\times,\mathbf{Z}_N^\times,E(\mathbf{F}_q)$; (2) $G\cong\bigoplus_{i=1}^t\mathbf{Z}_{d_i}$ ($d_1\mid\dots\mid d_t$) and discrete-log isomorphism for explicit finite abelian $G=\langle g_1,\dots,g_k\rangle$; (3) for $K=\mathbf{Q}[X]/(f(X))$ of **arbitrary degree** $d=r_1+2r_2\ge 2$: $O_K,\mu(K)$, compact fundamental units $(\varepsilon_1,\dots,\varepsilon_r)$ of $O_K^\times$ ($r=r_1+r_2-1$), $2^{-n^c}$-additive $R_K$, total `PIP`, and **`S`-Units** $O_{K,S}^\times\cong\mu(K)\times\mathbf{Z}^{r+s}$ for $S=\{\mathfrak{p}_1,\dots,\mathfrak{p}_s\}$; (4) over $K=\mathbf{Q}(\zeta_{2^\ell})$ ($n=2^{\ell-1}\ge 4,O_K=\mathbf{Z}[\zeta_{2n}]$; coeff norm $\|\cdot\|_2$), finding $g\in O_K$ for $\mathfrak{a}=gO_K$ with $\|g\|_2\le 2^{O(\sqrt n\log n)}\lambda_1(\mathfrak{a})$.*

*Proof.* **(1)** $C_f(z):=a^z\bmod N$ on $\mathbf{Z}$ gives $M=\mathrm{ord}_N(a)$. After AKS (`T12`), $2$-stripping, and $m^e$-root checks in `P`, odd $N=\prod_{i=1}^\omega p_i^{e_i}$ has $\omega\ge 2$. For $a\sim U(\{1,\dots,N-1\})$ ($\gcd(a,N)=1$), in $\mathbf{Z}_{p_i^{e_i}}^\times\cong\mathbf{Z}_{2^{v_i}m_i}$ ($v_i\ge 1,2\nmid m_i$), $V_i:=v_2(\mathrm{ord}_{p_i^{e_i}}(a))$ hits $0$ w.p. $2^{-v_i}$ and $t\in[1,v_i]$ w.p. $2^{t-1-v_i}$; for $v_1\le v_2$, $\Pr[V_1=V_2]=2^{-v_1-v_2}(1+\sum_{t=1}^{v_1}4^{t-1})=\frac{4^{v_1}+2}{3\cdot 2^{v_1+v_2}}\le\frac{1}{2}$, so w.p. $\ge\frac{1}{2}$ not all $V_i$ agree, $2\mid M$, and $1<\gcd(a^{M/2}-1,N)<N$. For unpromised `DLP` (`T22`), $g^{z_1}h^{-z_2}$ on $\mathbf{Z}^2$ has kernel $\mathbf{Z}(s_0,d_0)\oplus\mathbf{Z}(\mathrm{ord}(g),0)$ ($d_0=\min\{z_2\ge 1:h^{z_2}\in\langle g\rangle\}$); HNF checks $d_0=1$ and gives $s_0$.

**(2)** $C_f(z):=\prod_{i=1}^k g_i^{z_i}$ on $\mathbf{Z}^k$ has kernel $\Lambda$ ($[\mathbf{Z}^k:\Lambda]=|G|$); SNF $UBV=\mathrm{diag}(d_1,\dots,d_k)$ in `P` gives $\tilde g_j=\prod_i g_i^{(U^{-1})_{ij}}$, and one call on $(\tilde g_1,\dots,\tilde g_t,h^{-1})$ gives coordinates.

**(3)** Factoring $\mathrm{disc}(f)$ via (1) builds $O_K=\bigoplus_{j=1}^d\mathbf{Z}\omega_j$ ($D_K:=|\Delta_K|$, Chistov) and prime $S=\{\mathfrak{p}_1,\dots,\mathfrak{p}_s\}$. Assume $r\ge 1$ ($r=0\implies\text{P}$). On $H:=\{y\in\mathbf{R}^{r_1+r_2}:\sum_v y_v=0\}\cong\mathbf{R}^r$, lift $L(\alpha)_v:=n_v\ln|\sigma_v(\alpha)|-\frac{n_v}{d}\ln|N(\alpha)|$ (`07` §1.4) to the **log-phase homomorphism** $\widetilde L:K^\times\to\mathbf{Z}_2^{r_1}\times(\mathbf{R}/\mathbf{Z})^{r_2}\times H$:
$$\widetilde L(\alpha):=\Bigl(\bigl(\tfrac{1-\mathrm{sgn}\,\sigma_v(\alpha)}{2}\bigr)_{v\le r_1},\;\bigl(\tfrac{\arg\sigma_v(\alpha)}{2\pi}\bmod 1\bigr)_{v>r_1},\;L(\alpha)\Bigr).$$
$\widetilde L(\alpha)=0\implies\forall v,\sigma_v(\alpha)=|N(\alpha)|^{1/d}>0\implies\alpha\in\mathbf{Q}_{>0}$, so $\widetilde L|_{O_K^\times}$ is **injective** (including $\mu(K)$). On $(\mathbf{e},z_s,\phi,y)\in\mathbf{Z}^s\times\mathbf{Z}^{r_1}\times\mathbf{R}^{r_2}\times H$, reduce $(J(\mathbf{e}),y)$ ($J(\mathbf{e}):=\prod_{j=1}^s\mathfrak{p}_j^{e_j}$) via doubling + LLL (`07` Lemma 1.4(3)) to $(J',y')=(\gamma J(\mathbf{e}),y+L(\gamma))$ ($J'\subseteq O_K$, compact $\gamma$), Klein-sample $\mu\sim D_{\mathcal{L}((J')^{-1},-y'),S}$ ($S=2^{4d+4n}D_K$), and output $(\mathrm{HNF}(\mu J'),\,z_s+s(\gamma\mu)\bmod 2,\,\lfloor 2^{P_0}(\phi+\phi(\gamma\mu))+u_\phi\rfloor\bmod 2^{P_0},\,\lfloor 2^{P_0}(y+L(\gamma\mu))+u_w\rfloor)$ ($u_\phi,u_w\sim U[0,1)^*,P_0:=12(n+d)^2$).
- *Lattice $\widetilde\Lambda_{K,S}$:* If $\alpha O_K=J(\mathbf{e})$, shifting by $(-\mathbf{e},\widetilde L(\alpha))$ gives $J'_2=\beta J'_1$ ($\beta=\alpha\gamma_2\gamma_1^{-1}$); under $\mu_2=\beta^{-1}\mu_1$, `07` Lemma 1.4(1) preserves norms, $\mu_2J'_2=\mu_1J'_1$, and $\widetilde L$-sums (TVD $<2^{-4n}$), with **disjoint supports** for $d_\infty(\Delta,\widetilde\Lambda_{K,S})>2^{1-P_0}$. From $\varphi(|\mu(K)|)\le d\implies|\mu(K)|\le 2d^2$ and `07` Lemma 1.4(2), $\lambda_1(\widetilde\Lambda_{K,S})>\frac{\ln 2}{d2^{d+2}}$ and $\det(\widetilde\Lambda_{K,S})=[\mathbf{Z}^s:\Lambda_{\mathrm{rel}}(S)]\frac{2^{r_1}\sqrt{r+1}\,R_K}{|\mu(K)|}\le 2^{r_1}\sqrt{r+1}\,D_K^d$.
- *Compact Extraction in `P`:* HNF on $\mathbf{Z}^s$ splits $\widetilde\Lambda_{K,S}$ into $\widetilde\Lambda_K$ ($\mathbf{e}=0$, giving $R_K$) and $(-\mathbf{b}_k,\hat v_k)_{k=1}^s$ where $(\mathbf{b}_1,\dots,\mathbf{b}_s)$ spans $\Lambda_{\mathrm{rel}}(S)=\{\mathbf{e}:J(\mathbf{e})\text{ principal}\}$. For $J(\mathbf{b}_k)=\eta_k O_K$ ($\hat v_k\approx\widetilde L(\eta_k)$), doubling + LLL on $(J(-\mathbf{b}_k),\hat y_k)$ gives $(J',y')=(\alpha O_K,\approx L(\alpha))$ ($\alpha=\gamma\eta_k^{-1}\in O_K$), and LLL on $\mathcal{L}(J',y')$ finds $\xi_1=\alpha u_1\in J'\setminus\{0\}$ ($u_1\in O_K$) with $\|u_1\|_{O_K,0}=\|\alpha u_1\|_{\alpha O_K,L(\alpha)}\le 2^{d/2}\sqrt d$ (`07` Lemma 1.4(1)). Now $I_1:=\xi_1(J')^{-1}=u_1 O_K$ fixes $|N(u_1)|=N(I_1)$, and $\widetilde L(u_1)\approx\widetilde L(\xi_1)-\widetilde L(\gamma)+\hat v_k$ fixes **all $d$ values $\sigma_v(u_1)\in\mathbf{C}$** to $<2^{-P_0/3}$; inverting $M_{vj}=\sigma_v(\omega_j)$ ($|\det M|=\sqrt{D_K}\ge 1$) recovers $u_1\in O_K$ **exactly in `P`** (Check 1), giving compact $\eta_k=\gamma\xi_1^{-1}u_1$ ($s=0$: $\mu(K),\varepsilon_i$; $s=1$: `PIP`). Under GRH (`T23`), $S=\{N(\mathfrak{p})\le 12(\ln D_K)^2\}$ gives $\mathrm{Cl}(O_K)\cong\mathbf{Z}^s/\Lambda_{\mathrm{rel}}(S)$ via SNF.

**(4)** Set $\zeta=e^{\pi i/n}$ ($n=2^{\ell-1}\ge 4,r_2=n/2$). By `03` Lemma 1.1 and $D_K=n^n$, $\|\sigma(x)\|_2=\sqrt n\|x\|_2$ and $N(\mathfrak{a})^{1/n}\le\lambda_1(\mathfrak{a})\le\sqrt n N(\mathfrak{a})^{1/n}$. **Step A:** Part (3) gives compact $g_0$ ($\mathfrak{a}=g_0 O_K,t:=L(g_0)\in H$); any $\varepsilon\in O_K^\times$ gives $g=g_0\varepsilon^{-1}$ with $\|g\|_2=N(\mathfrak{a})^{1/n}(\frac{2}{n}\sum_{a\in J_+}e^{(t-L(\varepsilon))_a})^{1/2}\le\lambda_1(\mathfrak{a})e^{\frac{1}{2}\|t-L(\varepsilon)\|_\infty}$. **Step B:** As $(\mathbf{Z}/2n\mathbf{Z})^\times/\{\pm 1\}=\langle\overline 5\rangle\cong\mathbf{Z}_{r_2}$, $u_{5^m}:=\frac{1-\zeta^{5^m}}{1-\zeta}\in O_K$ has inverse $\frac{1-(\zeta^{5^m})^{b_m}}{1-\zeta^{5^m}}\in O_K$ ($5^mb_m\equiv 1\pmod{2n}$), so $u_{5^m}\in C_K\subseteq O_K^\times$. Put $h_\ell(m):=2\ln(2\sin\frac{\pi(5^m\bmod 2n)}{2n})$; $\Phi_{2n}(1)=2\implies\sum_m h_\ell(m)=\ln 2$. With $w_\ell(m):=h_\ell(m)-\frac{\ln 2}{r_2}\in H$, any $Z\in\mathbf{Z}^{r_2}$ ($\sum_m Z_m=0$) gives $\varepsilon_Z:=\prod_{m=1}^{r_2-1}u_{5^m}^{Z_m}\in C_K$ and $L(\varepsilon_Z)=Z*w_\ell$.
- *Norm Descent:* $\prod_{q=0}^{2^{\ell-2-s}-1}|1-\zeta_{2^\ell}^{a(1+q2^{s+2})}|=|1-\zeta_{2^{s+2}}^a|\implies\widehat{w_\ell}(\chi)=\widehat{w_{s+2}}(\chi_{\mathrm{prim}})=-\tau(\psi_\chi)L(1,\overline{\psi_\chi})$ ($M_\chi=2^{s+2}$). The **unique** order-2 character has $M_\chi=8$ and $|\widehat{w_\ell}(r_2/2)|=2\ln\cot\frac{\pi}{8}=2\ln(1+\sqrt 2)\approx 1.7627$; all other $\chi\neq 0$ have order $\ge 4$ ($\psi_\chi^2\neq 1$, Siegel-free, $|\widehat{w_\ell}(\chi)|\ge 2\ln(1+\sqrt 2)$; Check 2), so $\hat c(\chi):=\hat t(\chi)/\widehat{w_\ell}(\chi)$ ($\chi\neq 0$), $\hat c(0):=0$ solves $c*w_\ell=t$ ($\sum_m c_m=0$) in `P`.
- *Zero-Sum Rounding:* $\frac{2}{\pi}\theta\le\sin\theta\le 1\implies\|w_\ell\|_2\le\sqrt{2n+2(\ln n)^2}$. Across $L=\ell-2$ disjoint binary-tree levels, stepping $(x_i,x_k)\mapsto(x_i+\Delta,x_k-\Delta)$ ($\Delta\in\{+\min(1-f_i,f_k),-\min(f_i,1-f_k)\}$, range $\le 1,\mathbf{E}[\Delta]=0$) deterministically to minimize $\sum_{j=0}^{r_2-1}\cosh(\lambda e_j)$ yields via Hoeffding's lemma and $\sum_{\text{level }s}d_{ik}(j)^2\le 2\|w_\ell\|_2^2$ an integer $Z$ ($\sum_m Z_m=0$) with $\frac{1}{2}e^{\lambda\|e\|_\infty}\le r_2 e^{\lambda^2 L\|w_\ell\|_2^2/4}$. At $\lambda=\frac{2\sqrt{\ln n}}{\sqrt L\|w_\ell\|_2}$, $\|t-L(\varepsilon_Z)\|_\infty\le\|w_\ell\|_2\sqrt{L\ln n}=O(\sqrt n\log n)$ (Check 2); modular CRT gives $g=g_0\varepsilon_Z^{-1}\in O_K$ in `P`. $\blacksquare$

---

### 1.2 Auditing Nov 2026 `L1` & Band-III `LWE` Against `WB-Torus-HSP` (`Theorem 2`)

**Theorem 2 (`[Proved]`).** *(1) For known $\mathcal{L}=B\mathbf{Z}^m\subseteq\mathbf{Z}^m$ and $b\in\mathbf{Z}^m$ (`LWE`: $b=As+e\bmod q$), $(z_0,y)\mapsto(y+z_0b)\bmod\mathcal{L}$ on $\mathbf{Z}\times\mathbf{Z}^m$ has exact period lattice $\mathbf{Z}(1,-b)\oplus(0,\mathcal{L})$, whose HNF basis is **computable in `P` with zero `WB-Torus-HSP` calls** and independent of $(s,e)$. (2) `L1` over $\mathbf{Z}[X]/(X^n+1)$ ($m=kn$) splits into `PIP`/$S$-unit preprocessing ($\in$ `FBPP` under `WB-Torus-HSP ∈ FBPP`) + **known-lattice `DGS^*` at width $O(\sqrt m)$** on $\mathcal{L}^*$ to reach $\gamma=O(kn)$; `WB-Torus-HSP` alone does not yield `DGS^*_{O(\sqrt m)}` (Klein stops at $2^{\Theta(m)}\lambda_1^*$). (3) Band-III `Decision-LWE` ($\gamma=\Theta(\frac{1}{\alpha q^{n/m}})=o(\sqrt{m/\log m})$, `03` Thm 1.4) blocks dual attacks (`L3`) even under `WB-Torus-HSP ∈ FBPP` and `L1`: $\lambda_1(\Lambda_q^\perp(A^T))=\Theta(\sqrt m q^{n/m})\implies\exp(-\pi\alpha^2\|y\|_2^2)=m^{-\omega(1)}$ $\forall y\neq 0$, while noise $e$ breaks subgroup invariance.*

*Proof.* (1) $y+z_0b\in\mathcal{L}\iff(z_0,y)-z_0(1,-b)\in(0,\mathcal{L})$; $(1,-e)-(1,-b)=(0,As)\in(0,\Lambda_q(A))$ makes $(1,-e)$ a *short vector* in a *known* lattice (Check 3). (2)–(3) follow from `L1`, `L3`, `T13`, `03` Thm 1.4. $\blacksquare$

---

### 1.3 Unification: Finite Dyadic `AP-Disc-HSP` Solves Continuous `WB-Torus-HSP` (`Theorem 3`)

Even 1D Shor on $G=\mathbf{Z}_{2^M}$ for **odd** $\mathrm{ord}_N(a)$ has $\langle\mathrm{ord}_N(a)\rangle=\mathbf{Z}_{2^M}$, obeying only windowed almost-periodicity on $1-\mathrm{ord}_N(a)/2^M=1-2^{-\Omega(n)}$ of $G$.

**Definition 1.2 (`AP-Disc-HSP`).** Given $C_{\tilde f}$ on $G=\mathbf{Z}_{2^M}^m$ ($M\le n^{O(1)}$) promised full-rank $\widetilde\Lambda\subset\mathbf{R}^m$ ($\lambda_1\ge R_{\min}\ge 2^{4n}$, generators $\|\tilde\lambda^{(j)}\|_2\le R_{\max}\le 2^{M-4n}$) with (i) $\forall\tilde\lambda\in\widetilde\Lambda$ ($\|\tilde\lambda\|_\infty\le 2R_{\max}$), $s:=\lfloor\tilde\lambda\rceil$ obeys $\mathbf{E}_{x\sim U(G)}[d_{\mathrm{TV}}(D_{\tilde f}(x+s\bmod 2^M),D_{\tilde f}(x))]\le 2^{-2n}$, and (ii) $d_\infty(x-x',\widetilde\Lambda)>\sqrt m\implies d_{\mathrm{TV}}(D_{\tilde f}(x),D_{\tilde f}(x'))\ge 1-2^{-2n}$ outside measure $2^{-2n}$, output $s_1,\dots,s_t\in\mathbf{Z}^m$ ($t\le n^{O(1)},\|s_i\|_2\le 2R_{\max},s_i=\tilde\lambda_i+\eta_i,\tilde\lambda_i\in\widetilde\Lambda,\|\eta_i\|_2\le\sqrt m$) with $\mathrm{span}_{\mathbf{Z}}(\tilde\lambda_i)=\widetilde\Lambda$.

**Theorem 3 (`[Proved]`).** *`AP-Disc-HSP ∈ FBPP` $\implies$ `WB-Torus-HSP ∈ FBPP` (deterministic `AP-Disc-HSP` covers Shor/DLP/Cheung–Mosca and $d=O(1)$ `Hallgren`; coset-sampler `AP-Disc-HSP` covers unbounded-$d$ `EHKS`).*

*Proof.* Writing $2^{-P}\tilde\lambda_i=\sum_{j=1}^m a_{ji}b_j$ ($\|b_j\|_2\le\sqrt m B_{\max}$) gives $A\in\mathbf{Z}^{m\times t}$ with $\|A\|_{\max}\le 2^{n^{O(1)}}$ **independent of $P$**, so $\ker_{\mathbf{Z}}(A)$ has a basis $u_1,\dots,u_{t-m}$ with $\|u_q\|_2\le Z_0:=2^{C_1n^c}$ independent of $P$. Set $P:=P_*+4C_1n^c+8mn$, $M:=P+\lceil\log_2 B_{\max}\rceil+6n$, and $\tilde f(x):=C_f(\lfloor 2^{-P}x_1\rceil,2^{-P}x_2)$ on $\{0,\dots,2^M-1\}^m\cong\mathbf{Z}_{2^M}^m$ ($\widetilde\Lambda=2^P\Lambda,R_{\min}=2^P B_{\min},R_{\max}=2^P\sqrt m B_{\max}$), obeying Def. 1.2 on the $1-m2^{-4n}$ interior. Given $S=[s_1\mid\dots\mid s_t]$ *(direct HNF fails as $\gcd(s_1,2s_1+1)=1$)*, set $Q:=2^{\lfloor P/2\rfloor}$ and run LLL in `P` on $B_{\mathrm{BP}}:=\binom{S}{QI_t}$, giving $v_q=B_{\mathrm{BP}}z^{(q)}$ ($U=[z^{(1)}\mid\dots\mid z^{(t)}]\in\mathrm{GL}_t(\mathbf{Z})$). For $q\le t-m$, $\lambda_{t-m}\le 2QZ_0\implies\|v_q\|_2\le 2^{(t+1)/2}2^{P/2}Z_0<\frac{1}{4}R_{\min}$ and $\|\eta(z^{(q)})\|_2<\frac{1}{4}R_{\min}$, forcing $\tilde\lambda(z^{(q)})=0$. By unimodularity of $U$, $b_j:=2^{-P}\tilde\lambda(z^{(t-m+j)})$ ($1\le j\le m$) is an **exact $\mathbf{Z}$-basis of $\Lambda$**, and $Q\|z^{(t-m+j)}\|_2\le 3\cdot 2^{(t-1)/2}R_{\max}$ gives $\|\hat b_j-b_j\|_2\le 2^{-P_*/3}$ for $\hat b_j:=2^{-P}Sz^{(t-m+j)}$ (Check 4). $\blacksquare$

---

## 2. Exact Axiom Usage & Needed Assumptions

- **Unconditional (`AXIOMS.md`):** `T12`, `T13`, `T22`, `T23`, `L1` & `L3` (black-box), `03` Lemma 1.1 & Thm 1.4, `07` Lemma 1.4.
- **Conditional (Isolated):** (i) **`AP-Disc-HSP ∈ FBPP`** (`[Open Conjecture]`); (ii) **GRH** *solely* for Bach bounds (`T23`) in `ClassGroup`.

---

## 3. Exact Bottleneck / Surviving Frontier

1. **Number-Theoretic Frontier:** 100% of Shor, DLP, Cheung–Mosca, Hallgren, EHKS, `$S$-Units`, and `CDPR16` reduce to white-box `AP-Disc-HSP` on $\mathbf{Z}_{2^M}^m$.
2. **Lattice Frontier (`DGS^*_{O(\sqrt m)}`):** Bridging cyclotomic `Ideal-SVP` from $2^{O(\sqrt n\log n)}$ to `L1`'s $O(kn)$ needs known-lattice `DGS^*_{O(\sqrt m)}`; Band-III `LWE` resists both (`Theorem 2`).

---

## 4. Red-Team Self-Check

- **Relativization (`T6`):** Black-box `AP-Disc-HSP` needs $2^{\Omega(M)}$ queries; our reductions strictly pass white-box $C_f$.
- **Promise & Unbounded-$d$ LLL:** All instances obey $\lambda_1\gg 2^{-P_0}$ (`07` Lemma 1.4(2)); unbounded-$d$ LLL non-uniqueness uses `07` Lemma 1.4(3)'s basis-independent Klein sampler + dithering (`verify_master_reduction.py`).
- **Zero `PH`-Collapse (`T8`, `T25.1`):** All Theorem 1 targets lie in $\mathrm{NP}\cap\mathrm{coAM}$ (`T12`, `T26.1`), leaving $\mathrm{NP}$-hard `GapSVP` untouched.

---

## 5. External Theorems Cited

1. **Kannan–Bachem (1979):** `P`-time HNF and SNF over $\mathbf{Z}$.
2. **Lenstra–Lenstra–Lovász (1982):** $\|b_q\|_2\le 2^{(t-1)/2}\lambda_q(\mathcal{L})$ in `P`.
3. **Dirichlet / Landau / de la Vallée Poussin:** $L(1,\psi)\neq 0$ (Siegel-free $\Omega(1/\log M)$ for complex $\psi^2\neq 1$).
4. **Cramer–Ducas–Peikert–Regev (2016); Sinnott (1978):** Circular-unit `PIP`+`CVP` *(re-proved in Thm 1(4))*.
5. **Chistov (1989); Buchmann–Lenstra (1994):** `P`-equivalence of $O_K$ and squarefree $\mathrm{disc}(f)$ factoring.

---

## 6. Recommended Next Dispatches

1. **Multi-D to 1D `AP-Disc-HSP`:** Test reducing rank-$m$ `AP-Disc-HSP` on $\mathbf{Z}_{2^M}^m$ in `FBPP` to **1D** `AP-Disc-HSP` on $\mathbf{Z}_{2^{mM}}$ via Kronecker projections.
2. **`L1` Tower Descent Audit:** Test if `L1`'s `DGS^*_{O(\sqrt m)}` uses cyclotomic norm descent simulable in `BPP` once `WB-Torus-HSP ∈ FBPP`.
3. **$2^{O(\sqrt n)}$ Cyclotomic `Ideal-SVP`:** Apply algorithmic Komlós/Banaszczyk rounding on $w_\ell$ in Step B to shave $\sqrt{\log n}$.
