# Branch 23 — Sub-Exponential Dequantization of Rank-$k$ Cyclotomic `Module-SVP` vs. Nov 2026 `L1`

## Executive Verdict: `PROVED`

- **Arakelov-Twisted Rank-1 `Ideal-SVP`/`SIVP`/`CVP` (`Theorem 1`, `[Proved]`):** Over $K=\mathbf{Q}(\zeta_{2n})$ ($n=2^{\ell-1}\ge 4,O_K=\mathbf{Z}[\zeta_{2n}]$), field irreducibility forces $W_v(b)=\|\sigma_v(b)\|_{\mathbf{C}^k}>0$ at all $r_2=n/2$ places $\forall b\in K^k\setminus\{0\}$, giving $(\det\tau(\mathfrak{a}b))^{1/n}=N(\mathfrak{a})^{1/n}S(b)$ and $\lambda_1=\dots=\lambda_n\in[1,\sqrt{2n/\pi}]N(\mathfrak{a})^{1/n}S(b)$. Circular-unit untwisting (`19` Thm 2B) solves Twisted `SVP`/`SIVP` and 1-division `CVP` within $2^{O(\sqrt n)}N(\mathfrak{c})^{1/n}$ in `FBPP` (`FBPP^{\mathrm{PIP}}` at $N(\mathfrak{c})=1$), while `PIP`-free Slide-$\beta$ reaches $n^{O(1)}\beta^{\frac{n-1}{2(\beta-1)}}$ in $2^{O(\beta)}\mathrm{poly}(k,n)$ time.
- **CM Dedekind–Steinitz Module-LLL & `BPSUBEXP` Spectrum (`Theorem 2`, `[Proved]`):** Since $\bar\zeta_{2n}=-\zeta_{2n}^{n-1}$ commutes with all $\sigma_v$, $(K,\bar\cdot)$-Gram–Schmidt is $\mathbf{C}^k$-orthogonal everywhere. Non-recursive `P`-time Dedekind–Steinitz HNF + coprime splitting ($I_1+I_2=O_K$, $\forall h_K\ge 1$) reduces rank-$k$ `Module-SVP` ($k\ge 2$) in `P` to rank-2 `Module-SVP` ($\mathbf{Z}$-dim $2n$), giving unconditional `BPSUBEXP` ($2^{o(n)}$) algorithms: $2^{O(k\sqrt n)}$ in $2^{O(\sqrt n\log n)}\mathrm{poly}(k,n)$, $2^{O(kn^\varepsilon)}$ in $2^{O(n^{1-\varepsilon}\log n)}\mathrm{poly}(k,n)$, and **quasi-polynomial $2^{O(k\log^{c+1}n)}$-approx in $2^{O(n/\log^c n)}\mathrm{poly}(k,n)=2^{o(n)}$ time**—isolating $2^{O(k\log^{c+1}n)}\to O(kn)$ as `L1`'s exact quantum advantage.
- **Exact Rank-1-to-Rank-2 (`NTRU`) Barrier (`Theorem 3`, `[Proved]`):** Unlike norm-Euclidean $n=4$, $\forall n=2^{\ell-1}\ge 8$ an explicit tower polynomial $\varepsilon_n\in\{\pm 1\}^n$ ($|N(\varepsilon_n)|^{1/n}\ge 2176^{1/8}>2.613$) gives `NTRU` modules $M_h$ where **even exact ($\Gamma_1=1$) Rank-1 `Ideal-SVP`/`CVP` oracles** strictly increase $d_1$ ($d'_1>1.045\,d_1$), trapping Rank-1 Module-LLL at $\Omega(\sqrt{q/n})$ ($h_{2n}\ge 17$ for $n\ge 32$ blocks *all* $z\in O_K$ shifts; degree-$d$ extensions have $<4^{dn}\ll q^n$ ideals).

---

## 1. Main Findings, Theorems & Self-Contained Proofs

Let $n=2^{\ell-1}\ge 4$, $O_K=\mathbf{Z}[x]/(x^n+1)\cong\mathbf{Z}[\zeta]$ ($\zeta=e^{\pi i/n}$), $K=\mathbf{Q}(\zeta)$ ($[K:\mathbf{Q}]=n=2r_2,|\Delta_K|=n^n$), $k\ge 1,m:=kn$, $\tau:K^k\xrightarrow{\sim}\mathbf{Q}^m$, and $\sigma_v(\zeta):=\zeta^{5^v\bmod 2n}$ ($0\le v<r_2$).

### 1.1 Arakelov-Twisted Rank-1 `Ideal-SVP`, `Ideal-SIVP` & `Ideal-CVP` (`Theorem 1`)

For $b\in K^k\setminus\{0\}$ and fractional ideal $\mathfrak{a}\subset K$, set $W_v(b):=\|\sigma_v(b)\|_{\mathbf{C}^k}$, $S(b):=(\prod_{v<r_2}W_v(b)^2)^{1/n}$, $d(\mathfrak{a},b):=N(\mathfrak{a})^{1/n}S(b)$, and $y_v(b):=-2\ln W_v(b)+2\ln S(b)\in H:=\{y\in\mathbf{R}^{r_2}:\sum_v y_v=0\}$.

**Theorem 1 (`[Proved]`).** *On $L_{\mathfrak{a},b}:=\tau(\mathfrak{a}b)\subset\mathbf{Q}^{kn}$:*
1. *$W_v(b)>0$ $\forall v$, $\mathrm{rk}_{\mathbf{Z}}L_{\mathfrak{a},b}=n$, $\det L_{\mathfrak{a},b}=d(\mathfrak{a},b)^n$, and $d(\mathfrak{a},b)\le\lambda_1(L_{\mathfrak{a},b})=\dots=\lambda_n(L_{\mathfrak{a},b})\le\sqrt{2n/\pi}\,d(\mathfrak{a},b)$.*
2. *Given $g_0\in\mathfrak{a}\setminus\{0\}$ ($\mathfrak{a}\mathfrak{c}=g_0 O_K,\mathfrak{c}\subseteq O_K$), `19` Thm 2B (`FBPP`; `19` Thm 2A in `P` at $2^{O(\sqrt{n\log n})}$) finds $\varepsilon\in C_K,\alpha_0:=g_0\varepsilon^{-1}\in\mathfrak{a}\setminus\{0\}$ giving $n$ $\mathbf{Q}$-indep. $\{\tau(\zeta^j\alpha_0 b)\}_{j<n}$ of norm $\le 2^{O(\sqrt n)}N(\mathfrak{c})^{1/n}d(\mathfrak{a},b)$, and $\forall t\in K$, $x:=\alpha_0\lfloor t\alpha_0^{-1}\rceil_{\mathbf{Z}[\zeta]}\in\mathfrak{a}$ obeys $\|\tau((x-t)b)\|_2\le 2^{O(\sqrt n)}N(\mathfrak{c})^{1/n}d(\mathfrak{a},b)$.*
3. *For $\beta\in[2,n]$, Slide-$\beta$ + $n$-step projection on $L_{\mathfrak{a},b}$ runs in $2^{O(\beta)}\mathrm{poly}(k,n,\text{bits})$ time (`P` at $\beta=2$), solving Twisted `SVP`/`SIVP`/`CVP` within $\Gamma_1(\beta)=2\sqrt n\,\beta^{\frac{n-1}{2(\beta-1)}}$ and $\Gamma_2(\beta)=n^{3/2}\beta^{\frac{n-1}{2(\beta-1)}}$ of $d(\mathfrak{a},b)$.*

*Proof.* **(1)** Irreducibility of $x^n+1=\Phi_{2n}(x)$ makes $K$ a field (`03` Lemma 1.1), so $\sigma_v(b)\neq 0,W_v(b)>0$, and $\|\tau(\alpha b)\|_2^2=\frac{2}{n}\sum_v|\sigma_v(\alpha)|^2 W_v(b)^2$. Scaling $(\mathrm{Re}\,\sigma_v,\mathrm{Im}\,\sigma_v)(\mathfrak{a})$ (covolume $2^{-n/2}n^{n/2}N(\mathfrak{a})$) by $\sqrt{2/n}W_v(b)$ on each $\mathbf{R}^2$ scales volume by $(2/n)^{n/2}S(b)^n$, canceling $2^{-n/2}n^{n/2}(2/n)^{n/2}=1$ (`Check 1`). For $\alpha\in\mathfrak{a}\setminus\{0\}$, $|N(\alpha)|\ge N(\mathfrak{a})$ and AM–GM give $\|\tau(\alpha b)\|_2^2\ge(\prod_v|\sigma_v(\alpha)|^2 W_v(b)^2)^{1/r_2}\ge d(\mathfrak{a},b)^2$; $|\sigma_v(\zeta^j)|=1$ gives $n$ equal-norm shifts $\{\zeta^j\alpha b\}$ ($\lambda_1=\dots=\lambda_n$). Minkowski on $\{|z_v|\le\frac{2}{\sqrt\pi}d(\mathfrak{a},b)\}\subset\mathbf{C}^{r_2}$ (vol $2^n d(\mathfrak{a},b)^n$) gives $\alpha\in\mathfrak{a}\setminus\{0\}$ with $\|\tau(\alpha b)\|_2\le\sqrt{2n/\pi}\,d(\mathfrak{a},b)$.

**(2)** Since $2\ln|\sigma_v(u_{5^m})|=w_\ell((v+m)\bmod r_2)-w_\ell(v)$ (`15` Thm 1(4)), $Z\in A_{r_2-1}$ with $\tilde Z_m:=Z_{(-m)\bmod r_2}$ and $\varepsilon:=\prod_{m=1}^{r_2-1}u_{5^m}^{\tilde Z_m}\in C_K$ obeys $L(\varepsilon)_v=(Z*w_\ell)(v)$ (`Check 1`). `19` Thm 2B on $t_0:=L(g_0)-y(b)\in H$ finds $Z$ in `FBPP` with $\|t_0-L(\varepsilon)\|_\infty\le C_0\sqrt n$, so $\alpha_0:=g_0\varepsilon^{-1}\in\mathfrak{a}\mathfrak{c}\subseteq\mathfrak{a}$ obeys $|\sigma_v(\alpha_0)|W_v(b)\le e^{C_0\sqrt n/2}N(\mathfrak{c})^{1/n}d(\mathfrak{a},b)$ $\forall v$. For $t\in K$, $\eta:=t\alpha_0^{-1},z:=\lfloor\eta\rceil_{\mathbf{Z}[\zeta]},x:=\alpha_0 z\in\mathfrak{a}$ obey $\frac{2}{n}\sum_v|\sigma_v(z-\eta)|^2=\|\tau(z-\eta)\|_2^2\le\frac{n}{4}$, giving $\|\tau((x-t)b)\|_2\le\frac{\sqrt n}{2}e^{C_0\sqrt n/2}N(\mathfrak{c})^{1/n}d(\mathfrak{a},b)$.

**(3)** Projecting onto $\mathrm{span}(u_1,\dots,u_{j-1})^\perp$ keeps $\lambda_{n-j+1}\le\lambda_n(L_{\mathfrak{a},b})\le\sqrt{2n/\pi}\,d(\mathfrak{a},b)$; Slide-$\beta$ gives $\|\tilde u_j\|_2\le 2\sqrt n\,\beta^{\frac{n-1}{2(\beta-1)}}d(\mathfrak{a},b)$ ($\gamma_\beta\le\beta$), and Babai gives $\Gamma_2=\frac{\sqrt n}{2}\Gamma_1$. $\blacksquare$

---

### 1.2 CM Gram–Schmidt, Dedekind–Steinitz HNF & Rank-$k$ Module-LLL (`Theorem 2`)

Put $\overline{\sum_{a<n}c_a x^a}:=c_0-\sum_{a=1}^{n-1}c_{n-a}x^a$ ($\bar\zeta=\zeta^{-1}$) and $\langle u,w\rangle_K:=\sum_{s=1}^k\overline{u_s}\,w_s\in K$.

**Lemma 2.1 (`[Proved]`).** *$\sigma_v(\langle u,w\rangle_K)=\langle\sigma_v(u),\sigma_v(w)\rangle_{\mathbf{C}^k}$ and $u\neq 0\implies\langle u,u\rangle_K\in K^\times$ ($|\sigma_v(\zeta)|=1,W_0(u)>0$). Thus $\tilde b_1:=b_1,\mu_{j,i}:=\langle\tilde b_i,b_j\rangle_K\langle\tilde b_i,\tilde b_i\rangle_K^{-1},\tilde b_j:=b_j-\sum_{i<j}\mu_{j,i}\tilde b_i$ (`P`-time) orthogonalizes $(\sigma_v(\tilde b_i))_{i=1}^k$ $\forall v$ and gives $\|\tau(\sum_{j=1}^k\alpha_j b_j)\|_2^2=\sum_{i=1}^k\|\tau((\alpha_i+\sum_{j>i}\alpha_j\mu_{j,i})\tilde b_i)\|_2^2$ (`Check 2`). $\blacksquare$*

**Lemma 2.2 (`[Proved]`).** *(1) From $O_K$-generators $g_1,\dots,g_t\in K^k$ of full-rank $M$, `P` computes $M=\bigoplus_{i=1}^k\mathfrak{a}_i b_i$ of poly bit-size ($\forall h_K\ge 1$). (2) Given $N=\mathfrak{a}_1 u_1\oplus\mathfrak{a}_2 u_2$ and $w=\alpha_1 u_1+\alpha_2 u_2\in N\setminus\{0\}$, `P` computes $\mathfrak{a}'_1,\mathfrak{a}'_2,u'_2$ with $N=\mathfrak{a}'_1 w\oplus\mathfrak{a}'_2 u'_2$, $N(\mathfrak{a}'_1)\le 1$, $\mathfrak{a}'_1\mathfrak{a}'_2=\mathfrak{a}_1\mathfrak{a}_2$, and $d(\mathfrak{a}'_1,\pi_V(w))d(\mathfrak{a}'_2,\tilde u'_2)=d(\mathfrak{a}_1,\pi_V(u_1))d(\mathfrak{a}_2,\tilde u_2)$.*

*Proof.* **(1)** Ordering blocks $k\to 1$, $\mathbf{Z}$-HNF of $\{\tau(\zeta^a g_s)\}$ yields $\mathbf{Z}$-bases $H_i$ of $M_i=M\cap(K^i\times\{0\}^{k-i})$. With $\mathfrak{a}_i:=\sum_{h\in H_i}h_i O_K$, $\sum_{h_i\neq 0}h_i\mathfrak{a}_i^{-1}=O_K$; $\mathbf{Z}^n$-HNF finds $\beta_h\in h_i\mathfrak{a}_i^{-1}$ ($\sum\beta_h=1$), and $b_i:=\sum_{h_i\neq 0}\beta_h h_i^{-1}h$ splits $M_i=M_{i-1}\oplus\mathfrak{a}_i b_i$ (`Check 2`). **(2)** If $\alpha_1\alpha_2=0$, rescale directly. Else $\varphi(x_1 u_1+x_2 u_2):=x_1\alpha_2-x_2\alpha_1$ has image $\mathfrak{a}'_2:=\alpha_2\mathfrak{a}_1+\alpha_1\mathfrak{a}_2$ and kernel $\mathfrak{a}'_1 w$ ($\mathfrak{a}'_1=\mathfrak{a}_1\mathfrak{a}_2(\mathfrak{a}'_2)^{-1}\supseteq O_K\implies N(\mathfrak{a}'_1)\le 1$). Solving $\beta_1+\beta_2=1$ ($\beta_1\in\alpha_2\mathfrak{a}_1(\mathfrak{a}'_2)^{-1},\beta_2\in\alpha_1\mathfrak{a}_2(\mathfrak{a}'_2)^{-1}$) in `P` and putting $u'_2:=\beta_1\alpha_2^{-1}u_1-\beta_2\alpha_1^{-1}u_2$ gives $\varphi(\eta u'_2)=\eta$ $\forall\eta\in\mathfrak{a}'_2$ and $2\times 2$ det $-1$. $\blacksquare$

**Theorem 2 (`[Proved]`).** *(1) Given $\mathcal{O}_{\mathrm{rk2}}$ finding $w\in N\setminus\{0\}$ with $\|\tau(w)\|_2\le\Gamma_{\mathrm{rk2}}(\det\tau(N))^{1/(2n)}$ on rank-2 modules $N\subset K^k$ ($\mathbf{Z}$-rank $2n$), $O(k^2\cdot\text{bits})$ calls to $\mathcal{O}_{\mathrm{rk2}}$ + `P` size-reduction find $v\in M\setminus\{0\}$ with $\|\tau(v)\|_2\le\Gamma_1(\beta)(2\Gamma_{\mathrm{rk2}})^{2(k-1)}\lambda_1(\tau(M))$. (2) Slide-$\beta$ ($\beta\in[2,2n]$) in $\mathbf{Z}$-dim $2n$ runs in $2^{O(\beta)}\mathrm{poly}(k,n,\text{bits})$ time with $\|\tau(v)\|_2\le(8n)^k\beta^{\frac{2(k-1)n+n/2}{\beta-1}}\lambda_1(\tau(M))$, giving unconditional `BPSUBEXP` ($2^{o(n)}$) algorithms ($\forall k\ge 2$): $\beta=\Theta(\sqrt n\log n)$ ($2^{O(\sqrt n\log n)}\mathrm{poly}(k,n)$ time, $2^{O(k\sqrt n)}$); $\beta=\Theta(n^{1-\varepsilon}\log n)$ ($2^{O(n^{1-\varepsilon}\log n)}\mathrm{poly}(k,n)=2^{o(n)}$ time, $2^{O(kn^\varepsilon+k\log n)}$); and $\beta=\Theta(n/\log^c n)$ ($2^{O(n/\log^c n)}\mathrm{poly}(k,n)=2^{o(n)}$ time, **quasi-polynomial factor $2^{O(k\log^{c+1}n)}$** for $k=\mathrm{polylog}(n)$).*

*Proof.* **(1)** Set $d_i:=d(\mathfrak{a}_i,\tilde b_i),\Phi:=\prod_{i=1}^k d_i^{k-i+1}$. While $\exists i<k$ with $d_{i+1}<\frac{1}{4\Gamma_{\mathrm{rk2}}^2}d_i$, call $\mathcal{O}_{\mathrm{rk2}}$ on $N_i:=\pi_i(\mathfrak{a}_i b_i\oplus\mathfrak{a}_{i+1}b_{i+1})$ ($(\det\tau(N_i))^{1/(2n)}=\sqrt{d_i d_{i+1}}$) and apply Lemma 2.2(2): $N(\mathfrak{a}'_i)\le 1$ and $S(\pi_i(w))\le\|\tau(\pi_i(w))\|_2<\frac{1}{2}d_i$ give $d'_i<\frac{1}{2}d_i,d'_i d'_{i+1}=d_i d_{i+1},\Phi'\le\frac{1}{2}\Phi$. After each swap, `Theorem 1(3)` at $\beta=2$ (`P`) keeps poly bit-sizes without changing $d_\ell$: pick $\gamma_j\in\mathfrak{a}_j\setminus\{0\}$ ($\|\tau(\gamma_j\tilde b_j)\|_2\le 2\sqrt n 2^{n/2}d_j$), set $(b_j,\mathfrak{a}_j)\mapsto(\gamma_j b_j,\gamma_j^{-1}\mathfrak{a}_j)$ ($N(\mathfrak{a}_j)^{-1/n}\le 2\sqrt n 2^{n/2}$), and size-reduce $\mu_{j,\ell}$ backward on $(\mathfrak{a}_\ell\mathfrak{a}_j^{-1},\tilde b_\ell)$. From $\prod_\ell d_\ell=(\det\tau(M))^{1/n}$ and $d_\ell\ge(\sqrt n\lambda_1(\tau(M)^*))^{-1}$, $\le O(k^2\cdot\text{bits})$ swaps occur. At termination, $v^*=\sum_{j=1}^s\alpha_j^* b_j$ ($\alpha_s^*\neq 0,\|\tau(v^*)\|_2=\lambda_1$) obeys $\lambda_1\ge\|\tau(\alpha_s^*\tilde b_s)\|_2\ge d_s\ge(2\Gamma_{\mathrm{rk2}})^{-2(k-1)}d_1$; `Theorem 1(3)` on $(\mathfrak{a}_1,b_1)$ outputs $v$. **(2)** Slide-$\beta$ gives $\Gamma_{\mathrm{rk2}}\le 2\sqrt{2n}\beta^{\frac{2n-1}{2(\beta-1)}}$ *(matching unstructured $\mathbf{Z}^{kn}$-Slide's $\frac{kn\log\beta}{\beta}$ exponent while isolating `Rank-2 NTRU` over $k$-vector $K$-bases)*. $\blacksquare$

---

### 1.3 Exact Rank-1-to-Rank-2 (`NTRU`) Barrier & Euclidean Phase Transition (`Theorem 3`)

**Theorem 3 (`[Proved]`).** *(1) At $n=4$, $\max_{\eta\in K}\min_{z\in O_K}|N(\eta-z)|^{1/4}\le 8^{1/4}/2<0.841$. $\forall n=8m=2^{\ell-1}\ge 8$ and odd $q\ge 5$, put $\varepsilon_8:=1-x-x^2-x^3-x^4-x^5+x^6-x^7$, $\varepsilon_n:=(\sum_{r<m}x^r)\varepsilon_8(x^m)\in\{\pm 1\}^n$, $h:=\frac{q-1}{2}\varepsilon_n$, and $M_h:=O_K\binom{q}{0}\oplus O_K\binom{h}{1}$ ($d_1=q,d_2=1,\lambda_1\le\sqrt{4nq/\pi}$). Even with **exact** Rank-1 `Twisted-SVP`/`CVP` oracles, $x_1=0$ uniquely minimizes $\|h+qx_1\|_2$, yet $d'_1=S\binom{h}{1}>\frac{q-1}{2}2^{\frac{1}{8}-\frac{1}{n}}2176^{1/8}>1.045\,d_1$, trapping Rank-1 Module-LLL at $\Omega(\sqrt{q/n})$. (2) For $n=2^{\ell-1}\ge 32$ ($h_{2n}\ge h_{64}^-=17$), minimal-$|N(\beta)|$ $\beta\in\mathfrak{c}\setminus\{0\}$ in non-principal $\mathfrak{c}\subset O_K$ and $\alpha\in\mathfrak{c}\setminus\beta O_K$ give $M_Q=O_K\binom{Q\beta}{0}\oplus O_K\binom{Q\alpha}{1}$ where $\forall z\in O_K$, $S\binom{Q(\alpha-z\beta)}{1}>Q|N(\beta)|^{1/n}=d_1$. (3) Any fixed $O_L\supseteq O_K$ ($[L:K]=d\ge 2$) has $<4^{dn}$ ideals of index $q^{(d-1)n}$ for split $q\equiv 1\pmod{4n}$, vs. $q^n$ `NTRU` modules $M_h$ of index $q^n$.*

*Proof.* **(1)** At $n=4$, corner norms $\le 8$ give $|N(\eta-\lfloor\eta\rceil)|^{1/4}\le 8^{1/4}/2$ (`Check 3`). For $n=8m\ge 8$, $|N_{\mathbf{Q}(\zeta_{16})/\mathbf{Q}}(\varepsilon_8)|=2176$, $|N(\frac{\zeta_{16}-1}{\zeta_{2n}-1})|=2^{m-1}$, and tower norm $|N(\varepsilon_8(\zeta_{2n}^m))|=2176^m$ give $|N(\varepsilon_n)|^{1/n}=2^{\frac{1}{8}-\frac{1}{n}}2176^{1/8}\ge 2.6134$; $\|h\|_\infty<\frac{q}{2}$ fixes $x_1=0$ and $S\binom{h}{1}>|N(h)|^{1/n}>1.045\,q$. **(2)** Total ramification at $2$ gives $\mathrm{Cl}(\mathbf{Q}(\zeta_{2n}))\twoheadrightarrow\mathrm{Cl}(\mathbf{Q}(\zeta_{64}))$; $\alpha-z\beta\in\mathfrak{c}\setminus\{0\}\implies|N(\alpha-z\beta)|\ge|N(\beta)|$. **(3)** $qO_L$ has $\le dn$ prime factors, giving $\le\binom{2dn-1}{(d-1)n}<4^{dn}$ ideals vs. $q^n$ modules $M_h$. $\blacksquare$

---

## 2. Exact Axiom Usage & Needed Assumptions

- **Unconditional (`AXIOMS.md`):** `03` Lemma 1.1 (`T25.5`), `15` Thm 1(4) (`T27.1`), `19` Thms 2A–2C (`T28.3`), `L1`. Theorems 1–3 are unconditionally `[Proved]` (zero GRH).
- **Isolated Track 0 Comparison:** `1D-QFT-Samp ∈ SampBPP` (`T28.3`) gives $2^{O(\sqrt n)}$ Twisted Rank-1 `SVP`/`SIVP`/`CVP` in `FBPP` (`Theorem 1(2)`), while `Theorem 3` isolates Rank-2 `NTRU`.

---

## 3. Exact Bottleneck / Surviving Frontier

1. **Approximation Gap vs. `L1`:** For $k=\mathrm{polylog}(n)$, `BPSUBEXP` ($2^{O(n/\log^c n)}=2^{o(n)}$) reaches **quasi-polynomial factor $2^{O(k\log^{c+1}n)}$** (`Theorem 2(2)`), isolating $2^{O(k\log^{c+1}n)}\to O(kn)$ as `L1`'s quantum advantage.
2. **Irreducible Rank-2 `NTRU` Core:** `Theorem 2(1)` + `Theorem 3` compress all rank-$k\ge 2$ `Module-SVP` to **Rank-2 `NTRU` ($\mathbf{Z}$-dim $2n$)**.

---

## 4. Red-Team Self-Check

- **Relativization (`T6`) & `PH`-Collapse (`T3`, `T8`):** Non-relativizing (norms, CM involution, Minkowski); `Module-GapSVP` at $\gamma\ge c\sqrt{kn}\in\mathrm{Promise}(\mathsf{NP}\cap\mathsf{coNP})$ (`03` Thm 1.2) causes zero `PH` collapse.
- **Checks (`verify_branch23.py`):** Verified covolume, $\tilde Z_m=Z_{(-m)\bmod r_2}$ circular untwisting + 1-div CVP (`Check 1`), Dedekind–Steinitz HNF + swaps (`Check 2`), and $n=4$ vs. $n\ge 8$ `NTRU` barrier (`Check 3`).

---

## 5. External Theorems Cited

1. **Gama–Nguyen (STOC 2008); Micciancio–Voulgaris (STOC 2010):** Slide $\gamma_{\mathrm{SVP}}\le(1+\varepsilon)\gamma_\beta^{\frac{m-1}{2(\beta-1)}}$ in $2^{O(\beta)}\mathrm{poly}(m)$.
2. **Bosma–Pohst (1991); Fieker–Stehlé (ANTS 2010); Mukherjee–Stephens-Davidowitz (CRYPTO 2020):** Pseudo-bases and rank-$\ge 2$ module reduction *(re-proved in Lemmas 2.1–2.2 & Theorem 2)*.
3. **Weber (1886) / Hasse (1952) / Washington (*Intro. Cyclotomic Fields*, Thm 10.4):** $h_{64}^-=17\mid h_{2n}^-$ (`Theorem 3(2)`).
4. **Biasse–Fieker (ANTS 2014):** $2^{\tilde{O}(\sqrt n)}$ cyclotomic `PIP` *(comparison only)*.

---

## 6. Recommended Next Dispatches

1. **$\mu_{2n}$-Orbit & Galois Symmetries on Rank-2 `NTRU`:** Exploit free isometric $\mu_{2n}$-action and $\mathrm{Gal}(K/\mathbf{Q})$ on self-dual $h\in K^+$ `NTRU` modules to beat $2n$-dim Slide.
2. **Dense `Module-SIS` vs. Sparse `NTRU` Split in `L1`:** Separate `PPP`/Wagner-tree regimes (`03` Thm 1.3(3)) from unique-witness `NTRU`.
3. **Index-$2$ Tower Descent ($K\to K^+$) on Hermitian Rank-2 Modules:** Test norm descent bypassing `Theorem 3(3)`'s generic-$h$ counting barrier when $M=M^\vee$.
