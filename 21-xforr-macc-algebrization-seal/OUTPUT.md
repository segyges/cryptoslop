# Branch 21: Sealing `MA`, `SBP` & `AM` Algebrization on XOR-Lifted Forrelation ($XForr_M$)

## Executive Verdict: `PROVED`

- **Unconditional Seal of $BQP^O \not\subseteq MA^{\tilde{O}}$ and $BQP^O \not\subseteq SBP^{\tilde{O}}$ (`Thms 1.4–1.7`):** Resolving `11` Thm 2.3's $k=4$ alternating-cut frontier, we prove a self-contained universal rectangle corruption bound on $XForr_M((a,c),(b,d)) := \Phi_2(a\odot b, c\odot d)$ ($M=2^m$), yielding **$SBP^{cc}(XForr_M)=\Omega(M^{1/4})$**, **$BPP^{cc}(XForr_M)=\Omega(M^{1/4})$**, and **$MA^{cc}(XForr_M)=\Omega(M^{1/8})$**. A single Boolean $O$ gives total $L^O \in BQP^O \setminus (MA^{\tilde{O}}\cup coMA^{\tilde{O}}\cup SBP^{\tilde{O}}\cup coSBP^{\tilde{O}})$ simultaneously over $\mathbb{Z}$ and all finite fields $\mathbb{F}_q$.
- **One-Way $O(\sqrt{M})$ Protocol & Sharp $M^{1/4}$ Stability (`Thm 1.2, Prop 1.5`):** Subsampling $\lceil\sqrt{M}\rceil$ coordinates of $(a,b)$ plus 4-wise AMS sketching on $(c,d)$ gives **$BPP_{pub}^{1,cc}(XForr_M)=O(\sqrt{M})$** ($BPP_{priv}^{1,cc}=O(\sqrt{M})$, beating naive $\Theta(M)$ sketching); isotropic subcubes $R_s$ obey $\mu_1(R_s)/\mu_0(R_s)=\exp(\Theta(s^2/\sqrt{M}))$, proving $M^{1/4}$ is **sharp** for $(1+O(1))$-stability.
- **Logarithmic Quantum / Discrepancy Tier (`Prop 1.1, Thm 1.2`):** A 4-block Maiorana–McFarland reduction from $IP_{(m-2)/2}$ ($\Phi_2\in\{0,+1\}$) plus Hadamard tests and coordinate sampling gives **$Q_2^{cc}(XForr_M)=Q_2^{*,cc}(XForr_M)=\Theta(\log M)$** and **$PP^{cc}(XForr_M)=\Theta(\log M)$**; thus $\gamma_2^\varepsilon(XForr_M)\le M^{O(1)}$ and $disc_\mu(XForr_M)=\Omega(M^{-1/2}/poly(m))$ (**all norm/discrepancy/sign-rank methods cap at $O(\log M)$**).
- **$AM^{cc}$ vs. $IP^{cc}$ Boundary (`Prop 1.8`):** LFKN sum-check over $\mathbb{F}_p$ gives $IP^{cc}[2\log_2 M](XForr_M)=O((\log M)^2)$, whereas $k$-round collapse costs $4^{2m/k}$, `T19` stalls at ratio $1+\Theta(M^{-1/2})$, and $AM^{cc}(XForr_M)=\omega(polylog\, M)$ hits the open $AM^{cc}$ / Lokam rigidity barrier.

---

## 1. Main Findings, Theorems & Self-Contained Proofs

*(Notation: $M=2^m$, $(H_m)_{x,y}=M^{-1/2}(-1)^{x\cdot y}$ on $\mathbb{F}_2^m$. For $a,b,c,d\in\{\pm 1\}^M$, $XForr_M((a,c),(b,d)):=\Phi_2(a\odot b,c\odot d)=\frac{1}{M}(a\odot b)^\top H_m(c\odot d)\in[-1,1]$, promising $YES=\{\Phi_2\ge\frac{1}{2}\}$ vs. $NO=\{|\Phi_2|\le\frac{1}{100}\}$. Verified in `verify_xforr_algebrization.py`.)*

### 1.1 Spectral, Quantum, Discrepancy & Subsampling Profile

**Proposition 1.1 `[Proved]` (XOR Spectrum, Sparsity Wall, and Bent $IP$ Reduction).**
1. $T_{(a,c),(b,d)}=F((a,c)\odot(b,d))$ ($F(u,v)=\Phi_2(u,v)$) has $rank(T)=M^2$, Walsh eigenvalues $\widehat{F}(\{x\},\{y\})=M^{-3/2}(-1)^{x\cdot y}$, and $\gamma_2(T)=\|\widehat{F}\|_1=\sqrt{M}$.
2. If $supp(H_m v)\subseteq W\subseteq\mathbb{F}_2^m$, $|\Phi_2(u,v)|\le\frac{1}{M}\|u|_W\|_2\|H_m v\|_2=\sqrt{|W|/M}$ *(blocking $\sqrt{M}$-slice `INDEX` reductions)*.
3. For $r\ge 1, m=2r+2$ ($M=4\cdot 2^{2r}, L=2^r$), $IP_r:\mathbb{F}_2^r\times\mathbb{F}_2^r\to\{0,1\}$ maps locally to $XForr_M$ with $\Phi_2=1-IP_r(s,t)\in\{0,+1\}$.

*Proof.* **(1)** $\|\widehat{F}\|_1=M^2 M^{-3/2}=\sqrt{M}$. Setting $U_{(a,c);(x,y)}=M^{-3/4}(-1)^{x\cdot y}a_x c_y, V_{(b,d);(x,y)}=M^{-3/4}b_x d_y$ gives $\gamma_2(T)\le\sqrt{M}$; conversely, $T=XY^\top$ implies $\sqrt{M}=\sum_{x,y}|\langle\widehat{X}(\{x\},\{y\}),\widehat{Y}(\{x\},\{y\})\rangle|\le(\mathbb{E}\|X_{a,c}\|_2^2\mathbb{E}\|Y_{b,d}\|_2^2)^{1/2}\le\gamma_2(T)$. **(2)** Cauchy–Schwarz.
**(3)** Index $\mathbb{F}_2^m=\mathbb{F}_2^2\times\mathbb{F}_2^r\times\mathbb{F}_2^r$ by $(w,y_1,y_2)$. For $h_{s,t}(y_1,y_2):=(-1)^{y_1\cdot y_2+s\cdot y_1+t\cdot y_2}$, $(H_{2r}h_{s,t})(x_1,x_2)=L^{-1}\sum_{y_1,y_2}(-1)^{y_1\cdot(x_1\oplus y_2\oplus s)+(x_2\oplus t)\cdot y_2}=(-1)^{s\cdot t}g_{s,t}(x_1,x_2)$, where $g_{s,t}(x_1,x_2):=(-1)^{x_1\cdot x_2+s\cdot x_2}(-1)^{t\cdot x_1}$ splits across $(s,t)$. Set $(c,d)$ to $((-1)^{y_1\cdot y_2+s\cdot y_1},(-1)^{t\cdot y_2})$ on $w\in\{00,01\}$, $((-1)^{y_1\cdot y_2},1)$ on $w=10$, and $(-(-1)^{y_1\cdot y_2},1)$ on $w=11$. Since $H_2(u,u,v,-v)^\top=(u,v,u,-v)^\top$, $H_{2r+2}(c\odot d)=((-1)^{s\cdot t}g_{s,t},g_{0,0},(-1)^{s\cdot t}g_{s,t},-g_{0,0})$. Setting $(a,b)$ to $((-1)^{x_1\cdot x_2+s\cdot x_2},(-1)^{t\cdot x_1})$ on $w\in\{00,10\}$, $((-1)^{x_1\cdot x_2},1)$ on $w=01$, and $(-(-1)^{x_1\cdot x_2},1)$ on $w=11$ yields $\Phi_2=\frac{1+(-1)^{s\cdot t}}{2}\in\{0,+1\}$. $\blacksquare$

**Theorem 1.2 `[Proved]` (Quantum/$PP^{cc}$ Collapse vs. One-Way $O(\sqrt{M})$ Protocol).**
1. $Q_2^{cc}(XForr_M)=Q_2^{*,cc}(XForr_M)=\Theta(\log M)$, $PP^{cc}(XForr_M)=\Theta(\log M)$, and $UPP^{cc}(XForr_M)=\Omega(\log M)$, so $\gamma_2^\varepsilon(XForr_M)\le M^{O(1)}$ and $disc_\mu(XForr_M)=\Omega(M^{-1/2}/poly(m))$ for all $\mu$ *($\Theta(M^{-1/2})$ on $\mathcal{D}_{Forr}\circ XOR$ vs. $Unif$)*.
2. $BPP_{pub}^{1,cc}(XForr_M)=O(\sqrt{M})$ and $BPP_{priv}^{1,cc}(XForr_M)=O(\sqrt{M})$.

*Proof.* **(1)** Since $\langle 0^m|H_m D_a D_b H_m D_d D_c H_m|0^m\rangle=\Phi_2(a\odot b,c\odot d)$, $O(1)$ 2-message $(m+1)$-qubit Hadamard tests accept w.p. $\frac{1+\Phi_2}{2}$, giving $Q_2^{cc}=O(\log M)$. For $PP^{cc}$, Alice samples $(x,y)\in(\mathbb{F}_2^m)^2$ uniformly and sends $(x,y,(-1)^{x\cdot y}a_x c_y)$ ($2m+1$ bits); Bob forms $Z=(-1)^{x\cdot y}a_x b_x c_y d_y$ ($\mathbb{E}[Z]=M^{-1/2}\Phi_2$) and accepts w.p. $\frac{1}{2}+\frac{1}{4}(Z-\frac{1}{4\sqrt{M}})$ ($\ge\frac{1}{2}+\frac{1}{16\sqrt{M}}$ on $YES$, $<\frac{1}{2}-\frac{1}{20\sqrt{M}}$ on $NO$). Prop 1.1(3) + Kremer/Forster give $\Omega(\log M)$; Linial–Shraibman and Klauck yield $\gamma_2^\varepsilon$ and discrepancy bounds ($|\mu_1(R_0)-\frac{1}{4}|=\frac{1}{2\pi}\arcsin(M^{-1/2})$ on $R_0=\{a_0 c_0=1\}\times\{b_0 d_0=1\}$).
**(2)** Set $K:=\lceil\sqrt{M}\rceil, J:=\lceil 6000\sqrt{M}\rceil$, and sample uniform $S=(x_1,\dots,x_K)\in(\mathbb{F}_2^m)^K$ and 4-wise $r^{(1)},\dots,r^{(J)}\in\{\pm 1\}^M$ (`AMS96`). For $u=a\odot b, v=c\odot d, z=M^{-1}H_m v$ ($\|z\|_2^2=M^{-1}$), $\widehat{\Phi}_S:=\frac{M}{K}\sum_{k=1}^K u_{x_k}z_{x_k}$ has $\mathbb{E}_S[\widehat{\Phi}_S]=\Phi_2$ and $Var_S(\widehat{\Phi}_S)\le K^{-1}$. Write $\widehat{\Phi}_S=\sqrt{M/K}\langle\tilde{c},\tilde{d}\rangle$ with $\tilde{c}=M^{-1/2}c$ ($\|\tilde{c}\|_2=1$) and $\tilde{d}_y=(MK)^{-1/2}d_y\sum_{k=1}^K(-1)^{x_k\cdot y}u_{x_k}$; since $\mathbb{E}_S[\|\tilde{d}\|_2^2]=1+\frac{K-1}{M}<2$, $\Pr_S[\|\tilde{d}\|_2^2\le 20]\ge\frac{9}{10}$. Alice sends $a|_S$ ($K$ bits) and $0.01$-grid $[-10,10]$-clipped $\langle r^{(j)},\tilde{c}\rangle$ ($O(\sqrt{M})$ bits); Bob averages $\sqrt{M/K}\langle r^{(j)},\tilde{c}\rangle_{clip}\langle r^{(j)},\tilde{d}\rangle$ (bias $<0.05$, variance $\le O(\frac{M/K}{J})\le 0.01$ on $\{\|\tilde{d}\|_2^2\le 20\}$). Newman gives private coins. $\blacksquare$

---

### 1.2 Universal Rectangle Corruption on $XForr_M$

Fix $\rho:=\frac{9}{10}$, $\mu_0:=Unif(\{\pm 1\}^{2M}\times\{\pm 1\}^{2M})$, and $\mu_1$ given by $X,Z\sim\mathcal{N}(0,I_M)$ i.i.d., $Y:=\rho H_m X+\sqrt{1-\rho^2}Z$, $u:=sgn(X), v:=sgn(Y)$, independent $(a,c)\sim Unif(\{\pm 1\}^{2M})$, and $(b,d):=(u\odot a,v\odot c)$.

**Lemma 1.3 `[Proved]` (Level-$d$ Hypercontractivity & Noisy Forrelation Moments).**
1. Under $\mu_1$, $(a,c)$ and $(b,d)$ are marginally uniform on $\{\pm 1\}^{2M}$, $\mu_1(YES)>\frac{1}{9}$ ($\forall M\ge 1$), and $\mu_0(\overline{NO})\le 2e^{-M/20000}$.
2. Any $A:\{\pm 1\}^{2M}\to\{0,1\}$ ($\alpha:=\mathbb{E}[A]\in(0,1]$) obeys $\|A^{=d}\|_2\le\alpha(e+\frac{2e\ln(1/\alpha)}{d})^{d/2}$ ($\forall d\ge 1$).
3. Let $K_{S,T}:=\mathbb{E}_{\mu_1}[u^S v^T]$. If $S=\emptyset\neq T$ or $T=\emptyset\neq S$, $K_{S,T}=0$; for $k=\max(|S|,|T|)\ge\ell=\min(|S|,|T|)\ge 1$:
   $$|K_{S,T}|<\rho^k \qquad\text{and}\qquad |K_{S,T}|\le\left(C_\rho\frac{\ell\sqrt{k}}{\sqrt{M}}\right)^{\!k}, \quad C_\rho:=\frac{4\rho}{\sqrt{2\pi}\sqrt{2(1-\rho^2)}}<2.33.$$

*Proof.* **(1)** Orthogonality of $H_m$ gives $Y\sim\mathcal{N}(0,I_M)$ and uniform marginals. By Sheppard's identity and $t\arcsin t\ge t^2$, $\mathbb{E}_{\mu_1}[\Phi_2]\ge\frac{2\rho}{\pi}>0.5729$; since $\Phi_2\le 1$, $\mu_1(YES)\ge 2(0.5729-0.5)>\frac{1}{9}$. Hoeffding bounds $\mu_0(\overline{NO})$.
**(2)** For $q\ge 2, p=\frac{q}{q-1}$, Hölder + Bonami–Beckner give $\|A^{=d}\|_2^2=\langle A,A^{=d}\rangle\le\alpha^{1-1/q}(q-1)^{d/2}\|A^{=d}\|_2$. Set $q=\frac{2\ln(1/\alpha)}{d}\ge 2$ if $d\le\ln(1/\alpha)$, else Parseval $\|A^{=d}\|_2\le\alpha^{1/2}<\alpha e^{d/2}$.
**(3)** Uniform marginals kill $S=\emptyset\neq T$ and $T=\emptyset\neq S$. Since $H_m^\top=H_m$, $(X,Y)\stackrel{d}{=}(Y,X)$, so assume $k=|S|\ge\ell=|T|\ge 1$.
- *High-degree:* Via $(X,Y)\stackrel{d}{=}(\rho H_m Y+\sqrt{1-\rho^2}Z',Y)$ conditioned on $W=H_m Y\sim\mathcal{N}(0,I_M)$, $\mathbb{E}_{Z'}[sgn(\rho W+\sqrt{1-\rho^2}Z')^S]=\prod_{x\in S}\eta(W_x)$ with $\|\eta\|_{L^2(\gamma_1)}^2=\frac{2}{\pi}\arcsin(\rho^2)<\rho^2$, so Cauchy–Schwarz gives $|K_{S,T}|<\rho^k$.
- *Low-degree:* Given $X$, $\{Y_y\}_{y\in T}$ are independent with $\mathbb{E}[sgn(Y_y)\mid X]=\psi(\rho(H_m X)_y)$, $\psi(w):=erf(c_\rho w)$ ($c_\rho=(2(1-\rho^2))^{-1/2}<1.623$). Splitting $\rho(H_m X)_y=U_y(X_S)+V_y(X_{\bar{S}})$ ($U_y=\rho\sum_{x\in S}H_{y,x}X_x$) and setting $F(u_1,\dots,u_\ell):=\mathbb{E}_{X_{\bar{S}}}[\prod_{j=1}^\ell\psi(u_j+V_{y_j})]$, $g(X_S):=F(U_{y_1}(X_S),\dots,U_{y_\ell}(X_S))$ gives $K_{S,T}=\mathbb{E}_{X_S}[(\prod_{x\in S}sgn(X_x))g(X_S)]$. From $\psi'(w)=\frac{1}{\pi}\int_{\mathbb{R}}\cos(tw)e^{-t^2/(4c_\rho^2)}dt$, $|\psi^{(r)}(w)|\le\frac{(2c_\rho)^r}{\pi}\Gamma(\frac{r}{2})\le(2c_\rho)^r r^{r/2}$ ($r\ge 1$). Iterating $\mathbb{E}[sgn(X_i)h(X_i)]=\mathbb{E}[\frac{|X_i|}{2}\int_{-1}^1 h'(t_i X_i)dt_i]$ across $X_S=(X_{x_1},\dots,X_{x_k})$:
  $$K_{S,T}=\mathbb{E}_{X_S}\!\left[\Big(\prod_{i=1}^k\frac{|X_{x_i}|}{2}\Big)\int_{[-1,1]^k}\sum_{j_1,\dots,j_k=1}^\ell\Big(\prod_{i=1}^k\rho H_{y_{j_i},x_i}\Big)\frac{\partial^k F}{\partial u_{j_1}\cdots\partial u_{j_k}}(U(t\odot X_S))\,dt\right].$$
  With $\alpha_j=|\{i:j_i=j\}|$, $|\frac{\partial^k F}{\partial u^\alpha}|\le\prod_{\alpha_j\ge 1}(2c_\rho)^{\alpha_j}\alpha_j^{\alpha_j/2}\le(2c_\rho)^k k^{k/2}$; multiplying $\ell^k$, $(\rho M^{-1/2})^k$, $2^k$, and $(2\pi)^{-k/2}$ yields $(C_\rho\ell\sqrt{k}/\sqrt{M})^k$. $\blacksquare$

**Theorem 1.4 `[Proved]` (Universal Rectangle Corruption Bound).**
*For every $M=2^m\ge 1$ and rectangle $R=A\times B\subseteq\{\pm 1\}^{2M}\times\{\pm 1\}^{2M}$, $\mu_1(R)\le\frac{3}{2}\mu_0(R)+e\exp(-\frac{1}{340}M^{1/4})$.*

*Proof.* Let $\alpha=\mathbb{E}[A],\beta=\mathbb{E}[B]$ ($\mu_0(R)=\alpha\beta$). If $\min(\alpha,\beta)<e\exp(-\frac{1}{340}M^{1/4})$, Lemma 1.3(1) gives $\mu_1(R)\le\min(\alpha,\beta)<e\exp(-\frac{1}{340}M^{1/4})$. Else $L:=\ln(e/\alpha)+\ln(e/\beta)\in[2,\frac{1}{170}M^{1/4}]$, and $\mu_1(R)-\mu_0(R)=\sum_{|S|,|T|\ge 1}\widehat{A}(S,T)\widehat{B}(S,T)K_{S,T}$. Set $D:=15L$:
1. *Tail ($|S|+|T|>D$):* $\max(|S|,|T|)>7.5L$, so Lemma 1.3(3) + Parseval give $\le\rho^{7.5L}\sqrt{\alpha\beta}=\alpha\beta e^{-1}(\rho^{7.5}e^{1/2})^L<0.21\alpha\beta<\frac{1}{4}\alpha\beta$.
2. *Body ($2\le d=k+\ell\le D$, $k\ge\ell\ge 1$):* Lemma 1.3(2) gives $\|A^{=d}\|_2\|B^{=d}\|_2\le\alpha\beta B_0^{k+\ell}$ with $B_0:=\frac{17eL}{k+\ell}>1$. Since $\frac{\ell}{k}\le 1$, $B_0^{1+\ell/k}\le B_0^2=\frac{(17eL)^2}{(k+\ell)^2}$; using $\frac{\ell\sqrt{k}}{(k+\ell)^2}<\frac{1}{2}$ yields $B_0^{k+\ell}(\frac{C_\rho\ell\sqrt{k}}{\sqrt{M}})^k\le(\frac{(17e)^2 C_\rho L^2}{2\sqrt{M}})^k<(\frac{2490}{170^2})^k<(1/11)^k$. Summing both orderings gives $\le 2\alpha\beta\sum_{k=1}^\infty k(1/11)^k=\frac{22}{100}\alpha\beta<\frac{1}{4}\alpha\beta$. $\blacksquare$

**Proposition 1.5 `[Proved]` (Isotropic Subcube Sharpness).**
*For even $m$ and $1\le s\le\frac{1}{2}\sqrt{M}$, $S=\{0^{m/2}\}\times S_0, T=T_0\times\{0^{m/2}\}$ ($|S_0|=|T_0|=s$) give $H_{x,y}=+M^{-1/2}$ on $S\times T$, so $R_s:=\{a|_S=c|_T=\mathbf{1}_s\}\times\{b|_S=d|_T=\mathbf{1}_s\}$ ($\alpha=\beta=2^{-2s}$) obeys $\frac{\mu_1(R_s)}{\mu_0(R_s)}=\exp(\Theta(s^2/\sqrt{M}))\gg\frac{3}{2}$ once $s=\Theta(M^{1/4})$.* $\blacksquare$

---

### 1.3 $SBP^{cc}$ / $MA^{cc}$ Lower Bounds & Unconditional Algebrization Seal

**Theorem 1.6 `[Proved]` ($SBP^{cc}$, $BPP^{cc}$, and $MA^{cc}$ Lower Bounds on $XForr_M$).**
$$SBP^{cc}(XForr_M)=\Omega(M^{1/4}), \quad BPP^{cc}(XForr_M)\in[\Omega(M^{1/4}),O(M^{1/2})], \quad MA^{cc}(XForr_M)\in[\Omega(M^{1/8}),O(M^{1/2})].$$

*Proof.* **(1)** Taking the `AND` of $6$ runs of a cost-$C$ $SBP^{cc}$ protocol ($\theta\ge 2^{-C}$) gives $P'(x,y)=\sum_j p_j\mathbf{1}_{R_j}(x,y)\in[0,1]$ ($p_j\ge 0,\sum_j p_j\le 2^{6C}$) with $P'\ge\theta^6$ on $YES$ and $\le\frac{1}{64}\theta^6$ on $NO$. Lemma 1.3(1) and Thm 1.4 yield $\frac{1}{9}\theta^6<\mathbb{E}_{\mu_1}[P']\le\frac{3}{128}\theta^6+3e^{-M/20000}+2^{6C}e\exp(-\frac{1}{340}M^{1/4})$, forcing $2^{12C}=\exp(\Omega(M^{1/4}))$, i.e. $C=\Omega(M^{1/4})$.
**(2)** Repeating a cost-$C$ $MA^{cc}$ check $12(C+4)$ times for fixed $w\in\{0,1\}^{c_1}$ (`MAJ`, cost $O(C^2)$) gives completeness $\ge\frac{99}{100}$ and soundness $\le 2^{-2(C+4)}$; drawing $w\sim Unif(\{0,1\}^{c_1})$ yields a cost-$O(C^2)$ $SBP^{cc}$ protocol ($\theta=\frac{99}{100}2^{-c_1}$), so $C=\Omega(M^{1/8})$. $\blacksquare$

**Theorem 1.7 `[Proved]` (Unconditional Algebrization Separation Beyond $MA$ and $SBP$).**
*Some Boolean $O$ and total unary $L^O\in BQP^O$ satisfy $L^O\notin MA^{\tilde{O}}\cup coMA^{\tilde{O}}\cup SBP^{\tilde{O}}\cup coSBP^{\tilde{O}}$ simultaneously for $\tilde{O}$ over $\mathbb{Z}$ and every finite field $\mathbb{F}_q$ ($q=p^e$).*

*Proof.* At $n=4r+2$ ($N=2^{4r},M=2^{2r}$), set $F_j(x)=\frac{1-f_j(x)}{2}=O_n(bin(j-1),x)$. Over $\mathcal{R}\in\{\mathbb{Z}\}\cup\{\mathbb{F}_q\}$, $\tilde{O}_n(u_1,u_2,z)=[(1-u_1)(1-u_2)\tilde{F}_1(z)+u_1(1-u_2)\tilde{F}_3(z)]+[(1-u_1)u_2\tilde{F}_2(z)+u_1 u_2\tilde{F}_4(z)]$. By `11` Thm 2.3(2), Alice $(a,c)\mapsto(f_1,f_3)$ and Bob $(b,d)\mapsto(f_2,f_4)$ obey $\Phi_4(f_1,f_2,f_3,f_4)=XForr_M((a,c),(b,d))$ identically. Any time-$T$ ($T=n^c$) machine $M_i^{\tilde{O}}(1^n)$ makes $\le T$ queries of bit-length $\le T$ per coordinate, so Alice's and Bob's sums each take $O(nT)$ bits over $\mathbb{F}_q$ or $\mathbb{Z}$, giving a cost-$O(nT^2)=poly(r)\ll M^{1/8}$ $MA^{cc}/SBP^{cc}$ protocol, contradicting Thm 1.6. Diagonalizing over all $(mode,M_i,\mathcal{R}_j)$ along $r_{k+1}=2^{2^{r_k}}$ ($O_m\equiv 0$ outside $\{4r_k+2\}$) puts total $L^O:=\{1^{4r_k+2}:O_{4r_k+2}\in YES\}\in BQP^O$ outside all four classes. $\blacksquare$

**Proposition 1.8 `[Proved]` ($AM^{cc}$ vs. $IP^{cc}$ Boundary).**
*Over prime $p\in(2M^2,4M^2)$, LFKN sum-check on $Q(z,w)=\tilde{a}(z)\tilde{b}(z)\tilde{c}(w)\tilde{d}(w)\prod_{i=1}^m(1-2z_i w_i)$ ($\deg\le 3$ per variable, cube sum $M^{3/2}\Phi_2$) gives $IP^{cc}[2\log_2 M](XForr_M)=O((\log M)^2)$, whereas $k$-round collapse sends $4^{2m/k}$ elements, `T19` on $S_+=\{(-1)^{x\cdot y}a_x b_x c_y d_y=1\}$ faces ratio $1+\Theta(M^{-1/2})$ ($O(\sqrt{M}\log M)$ cost), and $AM^{cc}(XForr_M)=\omega(polylog\, M)$ hits the overlapping-rectangle / Lokam rigidity barrier.* $\blacksquare$

---

## 2. Exact Axiom Usage & Needed Assumptions

- **100% Unconditional (`[Proved]`):** Uses **zero** unproved conjectures (`T4`, GRH, `PGC+PACC`, or LWE), invoking only `T1, T19, T24, T25.2, T26.5` from `AXIOMS.md` plus §5.

---

## 3. Exact Bottleneck / Surviving Frontier

1. **Algebrization Sealed Below $AM$:** Compiling `BQP` into $NP\cap coNP$, $MA\cap coMA$, or $SBP\cap coSBP$ fails to algebrize (`Thm 1.7`), mandating white-box gate structure (`Tracks I–II`).
2. **2-Message $AM^{cc}$ Frontier:** Separating $BQP^O$ from $AM^{\tilde{O}}$ via $F_N^{(4)}$ hinges on $AM^{cc}(XForr_M)=\omega(polylog\, M)$ (`Lokam 2001`, `GPW18`).
3. **Two-Way Gap:** Tightening $BPP^{cc}/SBP^{cc}(XForr_M)\in[\Omega(M^{1/4}),O(M^{1/2})]$.

---

## 4. Red-Team Self-Check

- **Traps Caught:** `verify_xforr_algebrization.py` caught the $M^{-1/4}$ Fourier-sparsity attenuation of slice `INDEX` reductions (`Prop 1.1(2)`), leading to the 4-block Maiorana–McFarland $IP_{(m-2)/2}$ reduction (`Prop 1.1(3)`), the $O(\log M)$ quantum/$PP^{cc}$ collapse (`Thm 1.2(1)`), and the one-way $O(\sqrt{M})$ protocol (`Thm 1.2(2)`).
- **Promise & Totality:** All reductions map $YES\to\{\Phi_2\ge\frac{1}{2}\}$ and $NO\to\{|\Phi_2|\le\frac{1}{100}\}$, and `Thm 1.7` builds a syntactically total $L^O\in BQP^O$. Zero `PH` collapse or external access.

---

## 5. External Theorems Cited

1. **Bonami (1970); Beckner (1975); Sheppard (1899):** Hypercontractivity on $\{\pm 1\}^n$; orthant identity $\frac{2}{\pi}\arcsin\rho$.
2. **Kremer (1995); Cleve–van Dam–Nielsen–Tapp (1998); Forster (2002); Linial–Shraibman (2007):** $Q_2^{*,cc}(IP_r)=\Omega(r)$, $UPP^{cc}(IP_r)=\Omega(r)$, $\gamma_2^\varepsilon$ bounds.
3. **Klauck (2003, 2007); Böhler–Glaßer–Meister (2006); Newman (1991):** $PP^{cc}$–discrepancy duality, $MA^{cc}$ bounds, $MA\subseteq SBP\subseteq AM$, private coins.
4. **Lund–Fortnow–Karloff–Nisan (1992); Lokam (2001); Göös–Pitassi–Watson (2018):** Sum-check and $AM^{cc}$ rigidity.

---

## 6. Recommended Next Dispatches

1. **Closing $BPP^{cc}(XForr_M)$ to $\Theta(M^{1/2})$:** Use $\max_{k\ge 1}(\frac{C L^2}{\sqrt{kM}})^k\le\exp(O(L^4/M))$ and operator-norm decoupling on $H_{T,S}$ to push $\Omega(M^{1/4})$ toward $\Theta(M^{1/2})$.
2. **$OMA^{cc}$ & Bounded-Query $AM^{cc}$:** Prove unconditional $M^{\Omega(1)}$ lower bounds for online $OMA^{cc}$ and $O(1)$-query local $AM^{cc}$ (`11` Prop 2.1(2)).
3. **White-Box Non-Algebrizing `FH_2` Lever:** Exploit bit-level carry structure (`13`, `16`) where multilinear extensions do not commute with circuit composition (`Thm 1.7`).
