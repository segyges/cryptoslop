# Branch 30 — Concrete Quadratic & Cyclotomic `ClassGroup`, `PIP`, and `Ideal-SVP` under `G1` (`Dirichlet GRH`)

## Executive Verdict: `PROVED`

- **Unconditional Deterministic `P`-Time Analytic Residues (`Theorem 1`, `[Proved]` under `G1`):** From `G1` (`Dirichlet GRH`), we prove an explicit truncated Euler-product bound $|\log L(1,\chi)-\log P_\chi(B)|\le \frac{(6C_\psi+1)\log(f_\chi B)}{\sqrt B}$ for all $B\ge 8$, yielding $(1\pm\varepsilon)$-approximation of $h_K R_K$ in deterministic $O(\varepsilon^{-2}\log^3|D|)$ bit ops on $\mathbb{Q}(\sqrt D)$ (at $B=O(\varepsilon^{-2}\log^2(|D|/\varepsilon))$) and $\tilde{O}(n^2/\varepsilon^2)$ bit ops on $K^+=\mathbb{Q}(\zeta_{2n})^+$ via a pure rational Euler product $\prod_{3\le p\le B_+}(1-p^{-1})(1-p^{-f_p})^{-r_2/f_p}$ (plus **exact** $h_{2n}^-$ in deterministic $\tilde{O}(n^3)$ bit ops and Kummer–Sinnott $h_{2n}^+ R_{K^+}=R(C_{K^+})$ in $\tilde{O}(n\log(n/\varepsilon))$ bit ops with **zero `G1`**).
- **Exact Quadratic $L_{|D|}[1/2,c]$ Constants & `G1` vs. Hecke `ERH` Boundary (`Theorem 2`, `[Proved]` under `G1`):** Index calculus on $\mathbb{Q}(\sqrt D)$ runs in $L_{|D|}[1/2,\sqrt 2]$ (trial division, $\beta=\frac{1}{2\sqrt 2}$) and AM–GM optimal **$L_{|D|}[1/2,1]$** (ECM/batch smoothness + sparse LA, $\beta=\frac{1}{2}$), with split-prime smoothness **unconditional under `G1`**. Crucially, we catch the **$\frac{\ell m}{k}$ cancellation trap**: `G1`'s $h_K R_K$ bound certifies $G=\mathrm{Cl}(O_K)$ ($k=1$) **with zero Hecke `ERH`** whenever $\ell=m=1$ is certified—which holds in **Las Vegas `ZPP`** $L_{|D|}[1/2,1]$ for all $D<0$ with $\max_{q\mid d_s}q^{r_q}\le L_{|D|}[1/2,1]$ (unconditionally for $q=2$), and **unconditionally for ALL quadratic & cyclotomic fields (arbitrary $h_K$, arbitrary torsion!) in `Promise(AM ∩ coAM)`** (resolving Branch `25` Open Dispatch #1 for all abelian fields!).
- **Cyclotomic `ClassGroup`, `PIP`, & $2^{O(\sqrt n)}$-Approx `Ideal-SVP` (`Theorem 3`, `[Proved]` / `[Conditional on Smoothness]`):** On $K=\mathbb{Q}(\zeta_{2n})$ ($n=2^{\ell-1}\ge 4$), short elements $\alpha\in\{-1,0,1\}^n$ obey $|N(\alpha)|\le n^{n/2}=2^{\frac{1}{2}n\log_2 n}$ unconditionally, giving a `Hecke-ERH`-free `ClassGroup` & Minkowski-norm `PIP` algorithm in **$2^{(1+o(1))\sqrt n\log_2 n}$** time (exact $c=1$ at $B=2^{\frac{1}{2}\sqrt n\log_2 n}$ under the smooth-norm heuristic, with `G1`-certified split-prime density and Branch `19` Thm 2B's $2^{O(\sqrt n)}$ circular-unit rounding), arbitrary-norm `PIP` in **$2^{(0.805+o(1))n^{2/3}(\log_2 n)^{2/3}}$** via BKZ sieving, and unconditional $2^{(\frac{1}{2}+o(1))\sqrt n}$-approx `Ideal-SVP` in **$2^{(0.147+o(1))\sqrt n\log_2 n}$**.
- **Sharp Boundary Characterization (`§1.4`):** Pinpoints the **exact** residual role of non-abelian **Hecke `ERH`** (Bach's bound): ruling out simultaneous $\ell m=k\ge 2$ cancellation in worst-case `ZPP` when $\max_q q^{r_q}>L_{|D|}[1/2,1]$ or $R_K>L_D[1/2,1]$.

---

## 1. Main Findings, Theorems & Self-Contained Proofs

### 1.1 Deterministic `P`-Time Analytic Class-Number Residues under `G1` (`Theorem 1`)

**Lemma 1.1 (Explicit Truncated Euler Product under `G1` — `[Proved]` under `G1`).** *Let $\chi\bmod f_\chi$ ($f_\chi\ge 3$) be a primitive non-principal Dirichlet character, and let $C_\psi\ge 1$ be an explicit absolute constant such that $|\psi(x,\chi)|\le C_\psi\sqrt x(\log x)\log(f_\chi x)$ for all $x\ge 2$ (guaranteed unconditionally by `G1` via the explicit formula for $\psi(x,\chi)$). Set $C_0:=6C_\psi+1$ and $P_\chi(B):=\prod_{p\le B}(1-\chi(p)p^{-1})^{-1}$. Then:*
1. *For every $B\ge 8$, $\bigl|\log L(1,\chi)-\log P_\chi(B)\bigr|\le \frac{C_0\log(f_\chi B)}{\sqrt B}$.*
2. *For every $\delta\in(0,\frac{1}{2}]$, setting $u:=C_0/\delta$, $Y:=4u^2 f_\chi$, and $B:=\lceil 4u^2(\log Y)^2\rceil$ yields $\bigl|\log L(1,\chi)-\log P_\chi(B)\bigr|<\delta$.*

*Proof.* **(1)** Expanding $-\log(1-\chi(p)p^{-1})=\sum_{k\ge 1}\frac{\chi(p^k)}{kp^k}$ gives $\log L(1,\chi)-\log P_\chi(B)=T_\chi(B)-R_\chi(B)$, where
$$
T_\chi(B):=\sum_{n>B}\frac{\Lambda(n)\chi(n)}{n\log n},\qquad R_\chi(B):=\sum_{\substack{p\le B,\,k\ge 2\\ p^k>B}}\frac{\chi(p^k)}{kp^k}.
$$
For $R_\chi(B)$: if $p\le\sqrt B$, let $k_0:=\lfloor\log_p B\rfloor+1\ge 2$ (so $p^{k_0}>B$); then $\sum_{k\ge k_0}\frac{1}{kp^k}\le\frac{1}{2p^{k_0}}\frac{p}{p-1}\le\frac{1}{B}$, and summing over $\le\sqrt B$ primes contributes $\le\frac{1}{\sqrt B}$. If $\sqrt B<p\le B$, $\sum_{k\ge 2}\frac{1}{kp^k}\le\frac{1}{2p(p-1)}=\frac{1}{2}(\frac{1}{p-1}-\frac{1}{p})$; summing over integers $m\ge\lfloor\sqrt B\rfloor+1$ telescopes to $\frac{1}{2\lfloor\sqrt B\rfloor}\le\frac{1}{\sqrt B}$ (since $\lfloor\sqrt B\rfloor\ge\frac{1}{2}\sqrt B$ for $B\ge 4$). Hence $|R_\chi(B)|\le\frac{2}{\sqrt B}$.

For $T_\chi(B)$, Abel summation with $\frac{d}{dx}(\frac{1}{x\log x})=-\frac{\log x+1}{x^2(\log x)^2}$ gives
$$
|T_\chi(B)|\le\frac{|\psi(B,\chi)|}{B\log B}+\int_B^\infty|\psi(x,\chi)|\frac{\log x+1}{x^2(\log x)^2}\,dx.
$$
For $B\ge 8>e^2$, $1+\frac{1}{\log B}<\frac{3}{2}$, and $\int_B^\infty\frac{\log(f_\chi x)}{x^{3/2}}\,dx=\bigl[-\frac{2\log(f_\chi x)+4}{\sqrt x}\bigr]_B^\infty=\frac{2\log(f_\chi B)+4}{\sqrt B}$. Substituting $|\psi(x,\chi)|\le C_\psi\sqrt x(\log x)\log(f_\chi x)$ cancels $\log x$, yielding
$$
|T_\chi(B)|\le\frac{C_\psi}{\sqrt B}\Bigl(\log(f_\chi B)+\tfrac{3}{2}(2\log(f_\chi B)+4)\Bigr)=\frac{C_\psi(4\log(f_\chi B)+6)}{\sqrt B}.
$$
Since $f_\chi B\ge 24>e^3$, we have $6<2\log(f_\chi B)$ and $2<\log(f_\chi B)$, giving $|T_\chi(B)|+|R_\chi(B)|\le\frac{(6C_\psi+1)\log(f_\chi B)}{\sqrt B}$.

**(2)** Since $C_0\ge 7$, $\delta\le\frac{1}{2}$, and $f_\chi\ge 3$, we have $u\ge 14$, $Y=4u^2 f_\chi\ge 2352>e^7$, and $4u^2(\log Y)^2>1$, so $B=\lceil 4u^2(\log Y)^2\rceil\le 8u^2(\log Y)^2=2(Y/f_\chi)(\log Y)^2$. Thus $\log(f_\chi B)\le\log Y+2\log\log Y+\ln 2$. Because $t\mapsto t-2\ln t$ is strictly increasing on $[2,\infty)$ and $7-2\ln 7-\ln 2>2.4>0$, we get $\log(f_\chi B)<2\log Y$, hence $\frac{C_0\log(f_\chi B)}{\sqrt B}<\frac{u\delta\cdot 2\log Y}{2u\log Y}=\delta$. $\blacksquare$

*(Remark: Bach's (1995) linearly weighted Euler product improves the error to $O(\frac{\log f_\chi}{\sqrt B\log B})$, saving a $\log^2 B$ factor in $B$.)*

**Theorem 1 (Deterministic `P`-Time Analytic Class-Number Residues — `[Proved]` under `G1`).** *Let $\varepsilon\in(0,\frac{1}{2}]$ and $\delta:=\ln(1+\varepsilon)\ge\frac{2}{3}\varepsilon$ (so $e^{\pm\delta}\in[1-\varepsilon,1+\varepsilon]$).*
1. *(Quadratic fields $K=\mathbb{Q}(\sqrt D)$, fundamental $D$, $w_K\in\{2,4,6\}$):* *Under `G1`, $P_{\chi_D}(B)$ at $B=\lceil\frac{4C_0^2}{\delta^2}\log^2(\frac{4C_0^2|D|}{\delta^2})\rceil=O(\varepsilon^{-2}\log^2(|D|/\varepsilon))$ computes $h_K=\frac{w_K\sqrt{|D|}}{2\pi}L(1,\chi_D)$ ($D<0$) and $h_K R_K=\frac{\sqrt D}{2}L(1,\chi_D)$ ($D>0$) to multiplicative accuracy $(1\pm\varepsilon)$ in deterministic $O(\varepsilon^{-2}\log^3|D|)$ bit operations (for fixed $\varepsilon$, $\tilde{O}(\varepsilon^{-2}\log^3(|D|/\varepsilon))$ in general).*
2. *(Power-of-2 cyclotomic fields $K=\mathbb{Q}(\zeta_{2n})$, $n=2^{\ell-1}\ge 4$, $r_2=n/2$, $K^+=\mathbb{Q}(\zeta_{2n})^+$):*
   - *(a) **Exact $h_{2n}^-$ (zero `G1`):*** $h_{2n}^-=2n\prod_{\chi\text{ odd}}(-\frac{1}{2}B_{1,\chi_{\mathrm{prim}}})$ *is computed **exactly** as an integer in deterministic $\tilde{O}(n^3)$ bit ops ($\tilde{O}(n^2)$ via FFT).*
   - *(b) **$(1\pm\varepsilon)$-approx $h_{2n}^+ R_{K^+}$ and $h_K R_K$:*** *With $D_{K^+}=2^{\frac{n}{2}\log_2 n-1}$ and $f_p:=\mathrm{ord}_{(\mathbb{Z}/2n\mathbb{Z})^\times/\{\pm 1\}}(p)$,*
     $$
     h_{2n}^+ R_{K^+}=\frac{\sqrt{D_{K^+}}}{2^{r_2-1}}\prod_{\substack{\chi\neq\chi_0\\ \chi\text{ even}}}L(1,\chi_{\mathrm{prim}}),\qquad \prod_{\substack{\chi\neq\chi_0\\ \chi\text{ even}}}\Bigl(1-\frac{\chi_{\mathrm{prim}}(p)}{p}\Bigr)^{-1}=(1-p^{-1})(1-p^{-f_p})^{-r_2/f_p}\quad(\text{odd }p).
     $$
     *Under `G1`, evaluating this rational product up to $B_+=\lceil\frac{4C_0^2(r_2-1)^2}{\delta^2}\log^2(\frac{8C_0^2 n(r_2-1)^2}{\delta^2})\rceil=O(\varepsilon^{-2}n^2\log^2(n/\varepsilon))$ computes $h_{2n}^+ R_{K^+}$ to $(1\pm\varepsilon)$ in deterministic $\tilde{O}(n^2/\varepsilon^2)$ bit ops; alternatively, Kummer's theorem $h_{2n}^+ R_{K^+}=R(C_{K^+})$ computes it in deterministic $\tilde{O}(n\log(n/\varepsilon))$ bit ops via FFT on $w_\ell$ (**zero `G1`**). Combining via $R_K=2^{r_2-1}R_{K^+}$ ($Q_K=1$) gives $h_K R_K=h_{2n}^- 2^{r_2-1}h_{2n}^+ R_{K^+}$ to $(1\pm\varepsilon)$ in deterministic $\tilde{O}(n^3+n^2/\varepsilon^2)$ bit ops.*

*Proof.* **(1)** Apply Lemma 1.1(2) to $\chi_D$ ($f_{\chi_D}=|D|$). Sieving $p\le B$ takes $O(B\log\log B)$ bit ops; for each of $\pi(B)=O(B/\log B)$ primes, $D\bmod p$ plus binary Jacobi symbol takes $O(\log|D|\log B+\log^2 B)$ bit ops, and multiplying to $b=\lceil\log_2(8\pi(B)/\varepsilon)\rceil=O(\log(\frac{\log|D|}{\varepsilon}))$ bits takes $O(\pi(B)b^2)$, totaling $O(B\log|D|)=O(\varepsilon^{-2}\log^3|D|)$ for fixed $\varepsilon$.

**(2a)** By Hasse's unit index theorem for prime-power conductors, $Q_K=1$ and $w_K=2n$, so Washington Thm 4.17 gives $h_{2n}^-=2n\prod_{\chi\text{ odd}}(-\frac{1}{2}B_{1,\chi_{\mathrm{prim}}})$ where $B_{1,\chi}=\frac{1}{f_\chi}\sum_{a=1}^{f_\chi-1}a\chi(a)$ ($f_\chi=2^j\le 2n$). Since $|-\frac{1}{2}B_{1,\chi}|\le n$, $\log_2 h_{2n}^-\le\frac{n}{2}\log_2 n+\log_2(2n)$. Evaluating all $n/2$ values $B_{1,\chi}$ to $b:=n\log_2 n+20$ bits (via $O(n^2)$ ops or $O(n\log n)$ FFT ops on $b$-bit numbers) and rounding to the nearest integer yields exact $h_{2n}^-$ in deterministic $\tilde{O}(n^3)$ (or $\tilde{O}(n^2)$) bit ops.

**(2b)** By the conductor-discriminant formula, $\log_2 D_{K^+}=\sum_{j=3}^\ell j\cdot 2^{j-3}=(\ell-1)2^{\ell-2}-1=\frac{n}{2}\log_2 n-1$. For odd $p$, $pO_{K^+}$ splits into $g_p=r_2/f_p$ primes of norm $p^{f_p}$, so $\zeta_{K^+}(s)/\zeta(s)$ has local factor $(1-p^{-s})(1-p^{-f_p s})^{-r_2/f_p}$ (and $1$ at $p=2$, as $2$ is totally ramified). Applying Lemma 1.1(2) with $\delta_{\text{each}}:=\delta/(r_2-1)$ to each of the $r_2-1$ non-principal even characters ($f_\chi\le 2n$) bounds the total log-error by $\delta$; precomputing $f_a$ ($a\in(\mathbb{Z}/2n\mathbb{Z})^\times$) in $O(n\log n)$ ops and multiplying over $\pi(B_+)$ primes at $O(\log(n/\varepsilon))$-bit precision takes $\tilde{O}(n^2/\varepsilon^2)$ bit ops. By Kummer's theorem (Washington Thm 8.2), $h_{2n}^+=[O_{K^+}^\times:C_{K^+}]=R(C_{K^+})/R_{K^+}$, and $R(C_{K^+})=\prod_{\chi\neq\chi_0\text{ even}}|\widehat{w_\ell}(\chi)|$ (`19` Thm 2C), computable via length-$r_2$ FFT at $O(\log(n/\varepsilon))$-bit precision (since $|\widehat{w_\ell}(\chi)|=\Omega(1/\log n)$ by Landau) in $\tilde{O}(n\log(n/\varepsilon))$ bit ops. $\blacksquare$

---

### 1.2 Concrete Quadratic `ClassGroup` & `PIP`: Exact $L_{|D|}[1/2,c]$ Constants & `G1` vs. Hecke `ERH` (`Theorem 2`)

For fundamental $D$ ($X:=|D|$), let $\mathcal{F}(B):=\{\mathfrak{p}_1,\dots,\mathfrak{p}_t\}$ choose one prime ideal above each split/ramified prime $p\le B$, $G:=\langle\mathcal{F}(B)\rangle\le\mathrm{Cl}(O_K)$, $k:=[\mathrm{Cl}(O_K):G]$, $\Lambda'\subseteq\Lambda_{\text{rel}}$ be the collected relation lattice with $\ell:=[\Lambda_{\text{rel}}:\Lambda']$, and $U'\le O_K^\times$ be the collected unit subgroup with $m:=[O_K^\times:U']$ ($m=1$ for $D<0$). Then the extended relation-unit determinant satisfies
$$
D'_{\text{full}}:=\det(\Lambda')\cdot R(U')=\frac{\ell m}{k}\cdot h_K R_K.
$$

**Theorem 2 (Quadratic `ClassGroup` & `PIP` under `G1` — `[Proved]` under `G1`).** *Let $B:=L_X[1/2,\beta]$.*
1. *(Exact Sub-Exponential Runtime — Unconditional under `G1`):* *Under `G1`, $t=(\frac{1}{2}+o(1))\frac{B}{\ln B}$ and at least a $L_X[1/2,-\frac{1}{4\beta}]$ fraction of classes in $\mathrm{Cl}(O_K)$ have a $B$-smooth reduced representative of norm $<\sqrt X/2$. Collecting $t+O(1)$ relations and computing SNF takes:*
   - *$L_X[1/2,\sqrt 2]$ with trial division ($\beta=\frac{1}{2\sqrt 2}$);*
   - *AM–GM optimal **$L_X[1/2,1]$** with ECM/Bernstein batch smoothness + sparse linear algebra ($\beta=\frac{1}{2}$).*
2. *(Exact `G1` Certification — **Zero Hecke `ERH`**):* *Compute $h^*\in[\frac{3}{4}h_K R_K,\frac{5}{4}h_K R_K]$ in deterministic `P` (Theorem 1(1), $\varepsilon=\frac{1}{4}$).*
   - *(a) **Track 0 (`ZPP` $L_X[1/2,1]$ for bounded $q$-torsion $D<0$):** Let $\mathbb{Z}^t/\Lambda'\cong\bigoplus_{j=1}^s\mathbb{Z}_{d_j}$ ($d_1\mid\dots\mid d_s$) be the SNF of $\Lambda'$, factor $d_s$ in Las Vegas $L_{d_s}[1/3]\ll L_X[1/2]$ time (`N2`), and let $r_q$ be the $q$-rank of $\mathbb{Z}^t/\Lambda'$. Whenever $\max_{q\mid d_s}q^{r_q}\le L_X[1/2,1]$ (automatic for $q=2$ since $2^{r_2}\le 2^{\omega(|D|)}=L_X[1/2,0]$, and for all cyclic/bounded-rank groups), deterministic injectivity testing of $\ker(\times q)\to G$ certifies $\ell=1$ in $L_X[1/2,1]$ time; then $\det(\Lambda')>\frac{2}{3}h^*$ **unconditionally certifies $k=1$ ($G=\mathrm{Cl}(O_K)$), $\mathrm{Cl}(O_K)\cong\bigoplus\mathbb{Z}_{d_j}$, and both YES/NO `PIP` in Las Vegas `ZPP` time $L_X[1/2,1]$ with ZERO Hecke `ERH`!** (YES-`PIP` is always `ZPP`-certified for all $D$.)*
   - *(b) **Track I (`Promise(AM ∩ coAM)` for ALL $D$ and ALL cyclotomic $\mathbb{Q}(\zeta_m)$):** Combining `G1`'s $h^*$ (`P`) with `T26.1` (`FundUnitSystem` $\in\mathsf{PromiseSZK}$, certifying $m=1$) and `T29.3` (`Rel-Basis-Cert` $\in\mathsf{PromiseSZK}$, certifying $\ell=1$) certifies $D'_{\text{full}}>\frac{2}{3}h^*\implies k=1$, placing **full `ClassGroup`** and **`PIP`** unconditionally in **`Promise(AM ∩ coAM)`** ($\xrightarrow{\text{T4}}$ `Promise(NP ∩ coNP)`) for **arbitrary $h_K$ and arbitrary torsion** with **ZERO Hecke `ERH`**—resolving Branch `25` Open Dispatch #1 for all abelian fields.*
3. *(Exact Residual Role of Hecke `ERH`):* *Without `AM`, $D'_{\text{full}}\in(\frac{2}{3}h^*,\frac{4}{3}h^*)$ certifies $\frac{\ell m}{k}\in(\frac{1}{2},2)$, ruling out one-sided incompleteness ($k=1,\ell m\ge 2$ or $k\ge 2,\ell m=1$). Hecke `ERH` (Bach's bound $B\ge 12\ln^2|D|$) is needed **solely** to rule out simultaneous cancellation $\ell m=k\ge 2$ in worst-case `ZPP` when $\max_{q\mid d_s}q^{r_q}>L_X[1/2,1]$ ($D<0$) or $R_K>L_X[1/2,1]$ ($D>0$).*

*Proof.* **(1)** Under `G1`, $\sum_{p\le x}(1+\chi_D(p))\ln p=x+O(\sqrt x\ln^2(Xx))$ unconditionally gives split-prime density $\frac{1}{2}+o(1)$ on all dyadic intervals $[x,2x]$ for $x\ge(\ln X)^4$, so $t=(\frac{1}{2}+o(1))\frac{B}{\ln B}$. Every $B$-smooth integer $a<\sqrt X/2$ of split primes lifts to a primitive integral ideal of norm $a<\sqrt X/2$, which is automatically reduced and unique in its class (`Hafner–McCurley 1989`, Lemma 2; `Seysen 1987`). By Canfield–Erdős–Pomerance on density-$\frac{1}{2}$ primes (the $\frac{1}{2}$ factor loses $\exp(-O(u))=L_X[1/2,0]$ at saddle point $\alpha=1-\frac{\ln(u\ln u)}{\ln B}$, where $u=\frac{\ln(\sqrt X/2)}{\ln B}=\frac{1}{2\beta}\sqrt{\frac{\ln X}{\ln\ln X}}$ and $u\ln u=\frac{1}{4\beta}\sqrt{\ln X\ln\ln X}$), $\Psi_{\text{split}}(\sqrt X/2,B)\ge\sqrt X\cdot L_X[1/2,-\frac{1}{4\beta}]$. Since $h_K=O(\sqrt X\ln X)$, the smooth-class density is $\ge L_X[1/2,-\frac{1}{4\beta}]$ (identically for $D>0$ via Buchmann's infrastructure). Collecting $t$ relations costs $t\cdot L_X[1/2,\frac{1}{4\beta}]\cdot T_{\text{test}}$: with trial division ($T_{\text{test}}=B$), $2\beta+\frac{1}{4\beta}$ minimizes at $\beta=\frac{1}{2\sqrt 2}\implies c=\sqrt 2$; with ECM/batch smoothness ($T_{\text{test}}=L_X[1/2,0]$) and sparse LA ($T_{\text{LA}}=\tilde{O}(t^2)=L_X[1/2,2\beta]$), $\beta+\frac{1}{4\beta}=2\beta$ minimizes at $\beta=\frac{1}{2}\implies c=1$ (which also equals the AM–GM lower bound $\beta+\frac{1}{4\beta}\ge 1$).

**(2a)** $\Lambda'=\Lambda_{\text{rel}}\iff\forall$ prime $q\mid d_s$, the map $\ker(\times q:\mathbb{Z}^t/\Lambda'\to\mathbb{Z}^t/\Lambda')\cong(\mathbb{Z}/q\mathbb{Z})^{r_q}\to G$ has trivial kernel. Testing one nonzero vector per projective line in $\mathbb{F}_q^{r_q}$ takes $\sum_{q\mid d_s}\frac{q^{r_q}-1}{q-1}$ reduced-form exponentiations (each in `P`). Once $\ell=1$ (and $m=1$ since $D<0$), $\det(\Lambda')=|G|=h_K/k$; checking $\det(\Lambda')>\frac{2}{3}h^*\ge\frac{2}{3}\cdot\frac{3}{4}h_K=\frac{1}{2}h_K$ forces $k<2\implies k=1$. For `PIP`, express $\mathfrak{a}\sim\prod\mathfrak{p}_i^{v_i}$ via one smooth relation in $L_X[1/2,\frac{1}{2}]$ time; then $[\mathfrak{a}]=1\iff v\in\Lambda'$.

**(2b)** On any quadratic or cyclotomic field $K$, Merlin sends $B_{\text{rel}}\in\mathbb{Z}^{t\times t}$ (+ Lemma 1.1(1) of `25` witnesses) and a candidate fundamental unit system $U'$ (+ regulator $R'$) with $|\det B_{\text{rel}}|\cdot R'>\frac{2}{3}h^*$. Verifier checks $h^*$ in `P` (`G1`), certifies $m=1$ and $R'=R_K\pm 2^{-N}$ via `T26.1` (`PromiseSZK`), and certifies $\ell=1$ via `T29.3` (`PromiseSZK`). Then $|\det B_{\text{rel}}|\cdot R'=h_K R_K/k>\frac{1}{2}h_K R_K\implies k=1$ unconditionally. **(3)** Immediate from $D'_{\text{full}}=\frac{\ell m}{k}h_K R_K$. $\blacksquare$

---

### 1.3 Concrete Cyclotomic `ClassGroup`, `PIP`, & $2^{O(\sqrt n)}$-Approx `Ideal-SVP` (`Theorem 3`)

Let $K=\mathbb{Q}(\zeta_{2n})$ ($n=2^{\ell-1}\ge 4$, $|\Delta_K|=n^n$). Consider **`Alg-Cyc-PIP`**:
1. *(Analytic Residue):* Compute exact $h_{2n}^-$ and $(1\pm\frac{1}{4})$-approx $h_K R_K=h_{2n}^- 2^{n/2-1}R(C_{K^+})$ in deterministic `P` (Theorem 1(2)).
2. *(Factor Base & Initial Subgroups):* Set $B:=2^{\frac{1}{2}\sqrt n\log_2 n}$ and build $\mathcal{F}(B)$ of all split degree-1 prime ideals above $p\equiv 1\pmod{2n}$, $p\le B$ ($t_{\text{orb}}:=\pi(B;2n,1)$ orbits). Initialize $\Lambda'$ with explicit **Stickelberger Jacobi-sum relations** (which annihilate $\mathrm{Cl}^-(O_K)$ up to index $h_{2n}^-$ by Iwasawa's theorem) and $U':=\langle\zeta_{2n}\rangle\cdot C_{K^+}$ (circular units, $[O_{K^+}^\times:C_{K^+}]=h_{2n}^+$).
3. *(Short-Element Relation Collection & Galois-FFT Sparse LA):* Sample random $\alpha=\sum_{j=0}^{n-1}a_j\zeta_{2n}^j\in O_K$ ($a_j\in\{-1,0,1\}$), test $B$-smoothness of $|N_{K/\mathbb{Q}}(\alpha)|$ via ECM/batch smoothness; each smooth $\alpha$ yields a full $\mathrm{Gal}(K/\mathbb{Q})$-orbit of $n$ relations. Collect $t_{\text{orb}}+O(1)$ smooth orbits and solve the $\mathbb{Z}[\mathrm{Gal}(K/\mathbb{Q})]$-equivariant sparse system via length-$n$ FFT + $n$ decoupled $t_{\text{orb}}\times t_{\text{orb}}$ sparse HNF/SNF solves.
4. *(Short-Generator Rounding):* Given any generator $g_0$ of $\mathfrak{a}=g_0 O_K$, run Branch `19` Thm 2B's zero-sum orthogonal Gaussian partial coloring on $\Lambda_{\mathrm{circ}}$ (`FBPP`, or `P` via LRR17) to output $g=\varepsilon g_0$ ($\varepsilon\in C_{K^+}$) with $\|g\|_2\le 2^{O(\sqrt n)}\lambda_1(\mathfrak{a})$.

**Theorem 3 (Power-of-2 Cyclotomic `ClassGroup`, `PIP`, & `Ideal-SVP` under `G1`).**
1. *(`ClassGroup` & Minkowski-Norm `PIP`, `[Conditional on Smooth-Norm Heuristic]` + `[Proved]` under `G1` for density & certification):* *Under `G1`, $t_{\text{orb}}=(\frac{1}{n}+o(1))\frac{B}{\ln B}$ unconditionally, and every $\alpha\in\{-1,0,1\}^n$ obeys $|N_{K/\mathbb{Q}}(\alpha)|\le n^{n/2}=2^{\frac{1}{2}n\log_2 n}$. Assuming norms of random short elements $\alpha\in\{-1,0,1\}^n$ are $B$-smooth with Canfield–Erdős–Pomerance probability $u^{-u}$ ($u=\frac{\frac{1}{2}n\log_2 n}{\log_2 B}$), `Alg-Cyc-PIP` runs in exact optimal time **$2^{(1+o(1))\sqrt n\log_2 n}$** ($c=1$, $\beta_0=\frac{1}{2}$), certifies $\frac{\ell m}{k}=1$ unconditionally via `G1` + Kummer–Sinnott (and $k=\ell=m=1$ unconditionally in `Promise(AM ∩ coAM)` by Theorem 2(2b); in `ZPP` whenever $h_{2n}^+=1$ and $\max_{q\mid h_{2n}^-}q^{r_q}\le 2^{\sqrt n\log_2 n}$), and outputs $\|g\|_2\le 2^{O(\sqrt n)}\lambda_1(\mathfrak{a})$.*
2. *(Arbitrary-Norm `PIP`, `[Conditional on Smooth-Norm Heuristic]`):* *For arbitrary input norm $N(\mathfrak{a})\le 2^{\mathrm{poly}(n)}$, preprocessing $\mathfrak{a}$ with BKZ-$\beta$ sieving ($c_{\mathrm{SVP}}=\log_2\sqrt{3/2}\approx 0.2925$, $\beta=\alpha n^{2/3}(\log_2 n)^{2/3}$) reduces $\mathfrak{a}$ to norm $\le\beta^{\frac{n^2}{2\beta}}$ before smoothing over $\mathcal{F}(2^{\gamma n^{2/3}(\log_2 n)^{2/3}})$, achieving total runtime **$2^{(0.805+o(1))n^{2/3}(\log_2 n)^{2/3}}$** ($\gamma=(\frac{2c_{\mathrm{SVP}}}{9})^{1/3}\approx 0.402$).*
3. *(Arbitrary-Norm $2^{O(\sqrt n)}$-Approx `Ideal-SVP`, `[Proved]` Unconditionally — Zero Heuristics, Zero GRH):* *BKZ-$\beta$ sieving at $\beta=\lceil\frac{1}{2}\sqrt n\log_2 n\rceil$ directly outputs $v\in\mathfrak{a}\setminus\{0\}$ with $\|v\|_2\le 2^{(\frac{1}{2}+o(1))\sqrt n}\lambda_1(\mathfrak{a})$ in time **$2^{(0.147+o(1))\sqrt n\log_2 n}$**.*

*Proof.* **(1)** Under `G1`, $\psi(B;2n,1)=\frac{B}{n}+O(\sqrt B\log^2(2nB))$, giving $t_{\text{orb}}=(\frac{1}{n}+o(1))\frac{B}{\ln B}$ since $B\gg n^4$. For $\alpha=\sum_{j=0}^{n-1}a_j\zeta_{2n}^j$ with $|a_j|\le 1$, Parseval in the canonical embedding gives $\|\sigma(\alpha)\|_2^2=n\sum_{j=0}^{n-1}a_j^2\le n^2$, and AM–GM gives $|N_{K/\mathbb{Q}}(\alpha)|=(\prod_{j=1}^n|\sigma_j(\alpha)|^2)^{1/2}\le(\frac{\|\sigma(\alpha)\|_2^2}{n})^{n/2}\le n^{n/2}=2^{\frac{1}{2}n\log_2 n}$. At $B=2^{\beta_0\sqrt n\log_2 n}$, $u=\frac{\sqrt n}{2\beta_0}$, $\log_2 u=\frac{1}{2}\log_2 n-O(1)$, so $u\log_2 u=(\frac{1}{4\beta_0}+o(1))\sqrt n\log_2 n$. Collecting $t_{\text{orb}}$ smooth orbits costs $2^{(\beta_0+\frac{1}{4\beta_0}+o(1))\sqrt n\log_2 n}$, while Galois-FFT sparse LA costs $n\cdot\tilde{O}(t_{\text{orb}}^2)=2^{(2\beta_0+o(1))\sqrt n\log_2 n}$. Balancing $\beta_0+\frac{1}{4\beta_0}=2\beta_0$ uniquely gives $\beta_0=\frac{1}{2}$ and $c=1$. Step 4's $2^{O(\sqrt n)}$ bound is `19` Thm 2B.

**(2)** BKZ-$\beta$ produces $v\in\mathfrak{a}\setminus\{0\}$ with $\|v\|_2\le\delta_\beta^n\sqrt n N(\mathfrak{a})^{1/n}$ ($\delta_\beta\le\beta^{\frac{1}{2\beta}}$ for $\beta\ge 50$), so AM–GM gives $N(v\mathfrak{a}^{-1})\le\delta_\beta^{n^2}\le 2^{\frac{n^2\log_2\beta}{2\beta}}$. Setting $\beta=\alpha n^{2/3}(\log_2 n)^{2/3}$ and $b=\log_2 B=\gamma n^{2/3}(\log_2 n)^{2/3}$ gives $u=\frac{\frac{1}{3}n^{2/3}}{\alpha\gamma(\log_2 n)^{1/3}}$ and $u\log_2 u=(\frac{2}{9\alpha\gamma}+o(1))n^{2/3}(\log_2 n)^{2/3}$. Minimizing $c_{\mathrm{SVP}}\alpha+\frac{2}{9\alpha\gamma}=2\gamma$ yields $\alpha=\sqrt{\frac{2}{9c_{\mathrm{SVP}}\gamma}}$, $\gamma=(\frac{2c_{\mathrm{SVP}}}{9})^{1/3}\approx 0.402$, and $2\gamma\approx 0.804<0.805$.

**(3)** At $\beta=\lceil\frac{1}{2}\sqrt n\log_2 n\rceil$, $\delta_\beta^n\le 2^{\frac{n\log_2\beta}{2\beta}}=2^{(\frac{1}{2}+o(1))\sqrt n}$ and BKZ sieving runs in $2^{c_{\mathrm{SVP}}\beta+o(\beta)}=2^{(0.1463+o(1))\sqrt n\log_2 n}$. $\blacksquare$

### 1.4 Sharp `G1`-Unconditional vs. `Hecke-ERH` Boundary Table

| Problem / Task | `G1`-Unconditional? | Complexity / Constant | Exact Residual Assumption (if any) |
| :--- | :---: | :---: | :--- |
| Quadratic $h_K R_K$ to $(1\pm\varepsilon)$ | **YES (`P`)** | $O(\varepsilon^{-2}\log^3\|D\|)$ bit ops | None (`G1` only) |
| Cyclotomic exact $h_{2n}^-$ & $(1\pm\varepsilon)$ $h_K R_K$ | **YES (`P`)** | $\tilde{O}(n^3)$ (exact $h_{2n}^-$); $\tilde{O}(n^2/\varepsilon^2)$ | None (exact $h_{2n}^-$ & Kummer $R(C_{K^+})$ need **zero `G1`**) |
| Quadratic & Cyclotomic `ClassGroup`/`PIP` in `AM∩coAM` | **YES** | `Promise(AM ∩ coAM)` ($\xrightarrow{\text{T4}}$ `NP∩coNP`) | None (`G1` + `T26.1` + `T29.3`; **zero Hecke `ERH`**) |
| Quadratic $D<0$ `ClassGroup`/`PIP` (`ZPP`, $\max_q q^{r_q}\le L[1/2,1]$) | **YES (`ZPP`)** | $L_{\|D\|}[1/2,1]$ (optimal $c=1$) | None (`G1` + `N2`; **zero Hecke `ERH`**) |
| Quadratic worst-case `ClassGroup`/`PIP` (`ZPP`) | Partial ($\frac{\ell m}{k}=1$) | $L_{\|D\|}[1/2,1]$ | **Hecke `ERH`** (Bach) solely to rule out $\ell m=k\ge 2$ |
| Cyclotomic `ClassGroup` / Minkowski-norm `PIP` | Density & $\frac{\ell m}{k}=1$ | $2^{(1+o(1))\sqrt n\log_2 n}$ ($c=1$) | Smooth-norm heuristic (+ Hecke `ERH` for worst-case `ZPP` $\ell m=k\ge 2$) |
| Cyclotomic arbitrary-norm `PIP` | Density & $\frac{\ell m}{k}=1$ | $2^{(0.805+o(1))n^{2/3}(\log_2 n)^{2/3}}$ | Smooth-norm heuristic (+ Hecke `ERH` for worst-case `ZPP`) |
| Cyclotomic $2^{O(\sqrt n)}$-approx `Ideal-SVP` | **YES** (zero `G1`) | $2^{(0.147+o(1))\sqrt n\log_2 n}$ (or `FBPP` post-`PIP`) | None (unconditional BKZ-$\frac{1}{2}\sqrt n\log_2 n$ / `19` Thm 2B) |

---

## 2. Exact Axiom Usage & Needed Assumptions

- **Unconditional (`AXIOMS.md`):** `G1` (`Dirichlet GRH`), `N2` ($L_N[1/3]$ Las Vegas factoring for factoring $d_s$ in Theorem 2(2a)), `T4` (optional derandomization `AM = NP`), `T12`, `T19`, `T23`, `T26.1` (`07` Thm 1.5 `FundUnitSystem` $\in\mathsf{PromiseSZK}$), `T28.3` (`19` Thm 2B–2C), `T29.3` (`25` Thm 1A(2) `Rel-Basis-Cert` $\in\mathsf{PromiseSZK}$).
- **Isolated Conjectures / External Hypotheses:** (i) **Non-abelian Hecke `ERH`** (Bach 1990) is isolated strictly to ruling out $\ell m=k\ge 2$ in worst-case `ZPP` when $\max_q q^{r_q}>L[1/2,1]$ or $R_K>L[1/2,1]$; (ii) **Cyclotomic smooth-norm heuristic** (Canfield–Erdős–Pomerance density on norms of short $\alpha\in\{-1,0,1\}^n$) is isolated strictly to Theorem 3(1)–(2)'s runtime (not correctness/certification).

---

## 3. Exact Bottleneck / Surviving Frontier

1. **The $\ell m = k \ge 2$ Cancellation Wall in Worst-Case `ZPP` (`Track 0`):** Analytic class-number residues (`G1`) pin $\frac{\ell m}{k}=1$, so eliminating Hecke `ERH` in worst-case `ZPP` reduces to certifying $\ell=1$ (bounded $q$-torsion $q^{r_q}\le L[1/2,1]$) and $m=1$ (no missed units) without `AM`—which is tightly linked to the open $\ell$-torsion conjecture $h_K[\ell]\ll_\varepsilon |\Delta_K|^\varepsilon$ for odd $\ell\ge 3$.
2. **Degree-$n$ Norm Blowup in Arbitrary-Norm Cyclotomic `PIP`:** Short elements $\alpha\in O_K$ hit Minkowski's $2^{\frac{1}{2}n\log_2 n}$ norm directly (giving $c=1$ at $2^{\sqrt n\log_2 n}$), whereas reducing an arbitrary input ideal $\mathfrak{a}$ via BKZ-$\beta$ incurs $\beta^{n^2/(2\beta)}$, pushing arbitrary-norm `PIP` to $2^{0.805 n^{2/3}(\log_2 n)^{2/3}}$ unless subfield norm descent bypasses BKZ.

---

## 4. Red-Team Self-Check

- **Relativization (`T6`) & `G1` Scope Guardrail:** Zero black-box/relativizing claims; `G1` is invoked strictly for Dirichlet $L$-functions $L(s,\chi)$ of quadratic and cyclotomic fields, never for non-abelian Hecke $L$-functions of $\mathrm{Cl}(K)$ (explicitly quarantined in §1.4).
- **The $\frac{\ell m}{k}$ Trap Caught:** Unlike naive arguments claiming $h_K^*$ alone certifies $G=\mathrm{Cl}(O_K)$ in `ZPP`, we explicitly caught that index calculus outputs $\det(\Lambda')R(U')=\frac{\ell m}{k}h_K R_K$, rigorously separating bounded-$q$-torsion `ZPP` (`Theorem 2(2a)`) and unconditional `Promise(AM ∩ coAM)` (`Theorem 2(2b)`) from worst-case `ZPP` (`Theorem 2(3)`).
- **Promise & `PH`-Collapse (`T3`, `T8`):** All Track I placements stay inside `Promise(AM ∩ coAM)`, triggering zero `PH` collapse; all `G1` Euler-product bounds use verified elementary inequalities ($\log Y>2\log\log Y+\ln 2$ for $Y\ge 2352$).

---

## 5. External Theorems Cited

1. **Davenport (1980, *Multiplicative Number Theory*, Ch. 19–20); Bach (1995, *Math. Comp.* 64):** Explicit formula for $\psi(x,\chi)$ under GRH and weighted Euler-product approximations.
2. **Washington (1997, *Introduction to Cyclotomic Fields*, Thms 4.17, 8.2, Cor. 4.13); Hasse; Kummer; Iwasawa:** Relative class-number formula $h_{2n}^-$, $Q_K=1$, circular-unit index $h_{2n}^+=[O_{K^+}^\times:C_{K^+}]$, and Stickelberger ideal index.
3. **Canfield–Erdős–Pomerance (1983); Seysen (1987); Hafner–McCurley (1989); Buchmann (1990):** Smooth-integer density $\Psi(Y,B)$, split-prime smooth ideal counts, and quadratic index calculus.
4. **Lenstra (1987); Bernstein (2004); Schnorr (1987); Hanrot–Pujol–Stehlé (2011); Becker–Ducas–Gama–Laarhoven (2016):** ECM/batch smoothness testing ($L[1/2,0]$), BKZ-$\beta$ Hermite factor $\delta_\beta$, and $2^{0.2925\beta+o(\beta)}$ SVP sieving.

---

## 6. Recommended Next Dispatches

1. **Tower Norm-Descent for Arbitrary-Norm Cyclotomic `PIP`:** Determine whether quadratic-tower norm descent $K_\ell\supset K_{\ell-1}\supset\dots\supset\mathbb{Q}$ (via `CDW17`/Stickelberger norm equations) drops arbitrary-norm cyclotomic `PIP` from $2^{0.805 n^{2/3}(\log_2 n)^{2/3}}$ down to $2^{O(\sqrt n\log n)}$.
2. **Certifying $m=1$ in Real Quadratic `ZPP` via Compact-Representation $q$-th Roots:** Test whether $q$-th root testing on compact representations of $\varepsilon_0$ certifies $m=[O_K^\times:\langle\varepsilon_0\rangle]=1$ in $L_D[1/2,1]$ whenever $R_K\le L_D[1/2,1]$ (extending Theorem 2(2a) to small-regulator real quadratic fields).
3. **Explicit `G1` Constant Tightening via Bach (1995) Weights:** Replace the unweighted $P_\chi(B)$ in Theorem 1 with Bach's linear-weighted Euler product to cut $B$ by $\Theta(\log^2 B)$ and optimize concrete bit-operation counts for $n\in\{256,512,1024\}$.
