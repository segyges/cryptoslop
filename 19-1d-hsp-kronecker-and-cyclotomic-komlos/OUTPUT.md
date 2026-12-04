# Branch 19 — 1D Kronecker HSP Collapse, Strict-Period No-Go & $2^{O(\sqrt{n})}$ Cyclotomic Ideal-SVP

## Executive Verdict: `SHARPENED REDUCTION`

- **Strict 1D Period No-Go (`Theorem 1A`, `[Proved]`):** On safe-prime `DLP` ($p=2q+1$, $\mathrm{ord}_p(g)=2q$, $h=g^s\bmod p$), exact 1D ray periods $t\mapsto f_s(u+tv)$ lie in `P` ($\mathsf{FBPP}^{\mathcal{O}_{\mathrm{1D\text{-}ray}}}=\mathsf{FBPP}$; black-box `DLP` needs $\Omega(q)$ ray or $\Omega(\sqrt q)$ combined queries). For *arbitrary* schedules $a,b:\mathbf{Z}\to\mathbf{Z}$, any strict period $r(s)\le R$ of $g^{a(t)}h^{b(t)}\bmod p$ depends solely on $s\bmod 2$ across $\ge 2q-4\log_2 R$ secrets.
- **1D Kronecker Equivalence (`Theorem 1B`, `[Proved]`):** Folding $\{0,\dots,2^M-1\}^m\leftrightarrow\mathbf{Z}_{2^{mM}}$ via $\kappa(x)=\sum_{j=0}^{m-1}x_j 2^{jM}$ reduces **all** $m$-D `WB-Torus-HSP` (`Factoring`, `DLP`, `Cheung–Mosca`, `Hallgren`, unbounded-degree `EHKS`, `CDPR16`) in `FBPP` to **1D `FH_2` QFT sampling** on $\mathbf{Z}_{2^{mM}}$ (and discrete `Abelian-HSP` to $m$ calls of **1D minimal scale-windowed quasi-period finding**).
- **Deterministic `P`-Time $2^{O(\sqrt{n\log n})}$ Rounding (`Theorem 2A`, `[Proved]`):** Over $K=\mathbf{Q}(\zeta_{2^\ell})$ ($n=2^{\ell-1}\ge 4,r_2=n/2$), backward Babai $\cosh$-derandomization on the root-lattice Gram–Schmidt basis $\tilde v_k$ ($\|\tilde v_k\|_2^2=\frac{k+1}{k}\le 2$) of $A_{r_2-1}$ shaves $\sqrt{\log n}$ from `15` Thm 1(4) in $O(n^2)$ ops (`P`), giving $\|t-L(\varepsilon_Z)\|_\infty\le(\sqrt 2+o(1))\sqrt{n\ln n}$.
- **Optimal $2^{O(\sqrt{n})}$ Cyclotomic `Ideal-SVP` (`Theorems 2B–2C`, `[Proved]`):** Proving $\max_{|S|=N}\|(w_\ell)_S\|_2\le 4\sqrt N\ln\frac{4n}{N}$, an explicit zero-sum orthogonal Gaussian walk (`FBPP`; deterministic `P` via Levy–Ramadas–Rothvoss) achieves $\|t-L(\varepsilon_Z)\|_\infty=O(\sqrt n)$ and $\|g\|_2\le 2^{O(\sqrt n)}\lambda_1(\mathfrak{a})$, matching $\mu_\infty(\Lambda_{\mathrm{circ}})=\Theta(\sqrt n)$.

---

## 1. Main Findings, Theorems & Self-Contained Proofs

### 1.1 Strict Global 1D Period Barrier (`Theorem 1A`)

**Theorem 1A (`[Proved]`).** *Let $p=2q+1$ with $p,q$ odd primes, $\mathrm{ord}_p(g)=2q$, $h=g^s\bmod p$ ($s\in\mathbf{Z}_{2q}$), and $f_s(x_1,x_2):=g^{x_1}h^{-x_2}\bmod p$ on $\mathbf{Z}^2$.*
1. *For all $u,v\in\mathbf{Z}^2$, the minimal positive period $r_s(u,v)$ of $t\mapsto f_s(u+tv)$ is computable in deterministic $O(\log^3 p)$ time (`P`), so $\mathsf{FBPP}^{\mathcal{O}_{\mathrm{1D\text{-}ray}}}=\mathsf{FBPP}$ on safe-prime `DLP`; black-box $\pi(x_1-sx_2\bmod 2q)$ ($s\sim U(\mathbf{Z}_{2q})$) requires $\Omega(q)$ ray-period queries and $\Omega(\sqrt q)$ combined evaluation+ray queries.*
2. *For **arbitrary** $a,b:\mathbf{Z}\to\mathbf{Z}$, $h_s(t):=g^{a(t)}h^{b(t)}\bmod p$, and $R\ge 2$, let $S_{\le R}:=\{s\in\mathbf{Z}_{2q}:\exists r(s)\le R\text{ minimal period of }h_s\}$. Either $|S_{\le R}\bmod q|\le 1$, or some $R_0\le R^2$ independent of $s$ ensures $r(s)$ depends solely on $s\bmod 2$ (`P`-computable via $(\frac{h}{p})=(-1)^s$) for at least $2q-4\log_2 R$ secrets $s\in\mathbf{Z}_{2q}$.*

*Proof.* **(1)** As $f_s(u)\in\mathbf{Z}_p^\times$, $f_s(u+(\tau+t)v)=f_s(u+\tau v)\iff w^t\equiv 1\pmod p$ for $w:=g^{v_1}h^{-v_2}\bmod p$. Since $|\mathbf{Z}_p^\times|=2q$, $\mathrm{ord}_p(w)\in\{1,2,q,2q\}$ is found in $O(\log^3 p)$ time by testing $w^1,w^2,w^q\bmod p$. In the black-box group, $r_s(u,v)=\frac{2q}{\gcd(v_1-sv_2,2q)}$; for $(v_1,v_2)\not\equiv(0,0)\pmod q$, $q\mid(v_1-sv_2)$ holds for $\le 1$ residue $s\bmod q$, and otherwise $r_s(u,v)=q\cdot 2^{\mathbf{1}[v_1-sv_2\text{ odd}]}$ leaks only $s\bmod 2$. Hybrid replacement against the $(s\bmod 2)$-oracle distinguishes $s\bmod q$ on $\le T_{\mathrm{ray}}+\binom{T_{\mathrm{eval}}}{2}$ residues, forcing $\frac{T_{\mathrm{ray}}+T_{\mathrm{eval}}^2/2+1}{q}\ge\frac{1}{2}$ (`Check 1A`).

**(2)** If $|S_{\le R}\bmod q|\ge 2$, pick $s_1\not\equiv s_2\pmod q$ in $S_{\le R}$ and set $\phi_s(t):=(a(t)+sb(t))\bmod q$, $R_{12}:=\mathrm{lcm}(r(s_1),r(s_2))\le R^2$. Subtracting $\phi_{s_i}(t+R_{12})=\phi_{s_i}(t)$ gives $(s_1-s_2)\Delta_{R_{12}}b(t)\equiv 0\pmod q$, so $b\bmod q$ and $a\equiv\phi_{s_1}-s_1 b\pmod q$ have minimal periods $r_a,r_b\mid R_{12}$ and $R_0:=\mathrm{lcm}(r_a,r_b)\le R^2$. For every $s\in\mathbf{Z}_{2q}$, the minimal period $r_q(s)$ of $\phi_s$ divides $R_0$. If $r_q(s)<R_0$, choose a prime $\ell\mid\frac{R_0}{r_q(s)}$; then $\frac{R_0}{\ell}$ is a period of $\phi_s$ but not of both $(a,b)\bmod q$, so $(\Delta_{R_0/\ell}a(t_\ell),\Delta_{R_0/\ell}b(t_\ell))\not\equiv(0,0)\pmod q$ at some $t_\ell$, admitting $\le 1$ root $s\bmod q$. Since $\omega(R_0)\le\log_2 R_0\le 2\log_2 R$, at most $4\log_2 R$ secrets $s\in\mathbf{Z}_{2q}$ have $r_q(s)<R_0$; for the remaining $\ge 2q-4\log_2 R$ secrets, CRT gives $r(s)=\mathrm{lcm}(r_2(s\bmod 2),R_0)$. $\blacksquare$

---

### 1.2 1D Kronecker Folding Equivalence (`Theorem 1B`)

**Definition 1.1 (`1D-QFT-Samp` & `1D-Min-QP`).** Given $N\le n^{O(1)}$ and `P`-time $C_F(T;\rho)$ on $T\in\mathbf{Z}_{2^N}$:
1. **`1D-QFT-Samp`:** Sample $\Xi\in\mathbf{Z}_{2^N}$ within TVD $\le\frac{1}{10}$ of $P_{\mathrm{QFT},F}(\Xi):=\mathbf{E}_\rho\sum_y 2^{-2N}\bigl|\sum_{T:C_F(T;\rho)=y}e^{2\pi i\Xi T/2^N}\bigr|^2$.
2. **`1D-Min-QP`:** Given deterministic $C_F$ and $1\le A\le U\le 2^{N-1}$ promised $S_*\in[A,U]$ with $\Pr_{T\sim U(\mathbf{Z}_{2^N})}[C_F((T+S_*)\bmod 2^N)\neq C_F(T)]\le 2^{-3n}$, output $S\in[A,S_*]$ with disagreement $\le\frac{1}{8}$.

**Theorem 1B (`[Proved]`).** *Let $\kappa:\mathbf{Z}^m\to\mathbf{Z}$ be $\kappa(z):=\sum_{j=0}^{m-1}z_j B^j$ ($B=2^M$), inducing $\{0,\dots,B-1\}^m\leftrightarrow\mathbf{Z}_{B^m}$ with $\kappa^{-1}(T)_j=\lfloor T/B^j\rfloor\bmod B$.*
1. *`1D-QFT-Samp` $\in\mathsf{SampBPP}$ $\implies$ arbitrary-rank `WB-Torus-HSP` (`15` Def. 1.1; hence `Factoring`, `DLP`, `Cheung–Mosca`, `Hallgren`, unbounded-$d$ `EHKS`, and `CDPR16`) lies unconditionally in $\mathsf{FBPP}$.*
2. *For any $\Lambda\subseteq\mathbf{Z}^m$ with $[\mathbf{Z}^m:\Lambda]=D\le 2^n$, $m$ calls to `1D-Min-QP` on $F_{1\mathrm{D}}=f\circ\kappa^{-1}$ output an exact $\mathbf{Z}$-basis of $\Lambda$ in $\mathsf{FBPP}$.*

*Proof.* By $\mathbf{Z}$-linearity of $\kappa$ and base-$B$ uniqueness, $x,x+z\in\{0,\dots,B-1\}^m\implies\kappa(x+z)=\kappa(x)+\kappa(z)\in\{0,\dots,B^m-1\}$ identically in $\mathbf{Z}$ (even for $z_j<0$).

**(1)** Let $C_f(z,y;\rho)$ on $\mathbf{Z}^k\times\mathbf{R}^r$ ($m=k+r$) hide $\Lambda$ ($\lambda_1\ge B_{\min},\mu\le B_{\max},\det\le V_{\max}$) at precision $P$. Set $W:=2^{6n}$, define $\tilde f(x_1,x_2;\rho,u):=C_f(x_1,2^{-P}\lfloor\frac{x_2+u}{W}\rfloor;\rho)$ ($u\sim U(\{0,\dots,W-1\}^r)$) on $\{0,\dots,B-1\}^m$, and put $F_{1\mathrm{D}}(T;\rho,u):=\tilde f(\kappa^{-1}(T);\rho,u)$ on $\mathbf{Z}_{B^m}$ with $\widetilde\Lambda:=\{(\lambda_1,W2^P\lambda_2):(\lambda_1,\lambda_2)\in\Lambda\}$.
- *Invariance & Sheared 1D QFT:* Writing $2^P\lambda_2=q_2+\delta_2$ ($\delta_2\in[0,1)^r$), every $u\in\{0,\dots,W-1\}^r$ places $2^{-P}(\lfloor\frac{x_2+\lfloor W2^P\lambda_2\rceil+u}{W}\rfloor-\lfloor\frac{x_2+u}{W}\rfloor)$ in $\prod_j\{2^{-P}q_{2,j},2^{-P}(q_{2,j}+1)\}$, within $\ell_\infty$ distance $2^{-P}$ of $\lambda_2$, so `15` Def. 1.1(1) bounds shift TVD by $2^{-3n}$ on the $1-mR_{\max}/B$ interior. Defining $\theta_j(\Xi):=\{\Xi/B^{m-j}\}\in[0,1)$ gives $\frac{\Xi\cdot\kappa(x)}{B^m}\equiv\langle\theta(\Xi),x\rangle\pmod 1$. With $\Xi=\sum_{j=0}^{m-1}\xi_j B^{m-1-j}$, $\theta_j(\Xi)=\frac{\xi_j+\theta_{j+1}(\Xi)}{B}$; conditioning on $(\xi_{j+1},\dots,\xi_{m-1})$ fixes $\beta_j:=\frac{\theta_{j+1}(\Xi)}{B}-\alpha_j$, and $G_B(\gamma):=\sum_{x=0}^{B-1}e^{2\pi i\gamma x}$ obeys $\sum_{\xi_j=0}^{B-1}|G_B(\frac{\xi_j}{B}+\beta_j)|^2=B^2$ and $\sum_{|\frac{\xi_j}{B}+\beta_j|_{\mathbf{R}/\mathbf{Z}}>\frac{K}{B}}|G_B|^2\le\frac{B^2}{2(K-1)}$. Telescoping $j=0,\dots,m-1$ retains $\ge 1-\frac{m}{2(K-1)}$ of the Fejér mass inside $\|\theta(\Xi)-\alpha\|_{\mathbf{R}^m/\mathbf{Z}^m,\infty}\le\frac{K}{B}$.
- *Wraparound Suppression:* Constant $W$-blocks in $x_2$ multiply $P_{\mathrm{QFT},F_{1\mathrm{D}}}(\Xi)$ by $\prod_{j=1}^r|W^{-1}G_W(\theta_{k+j-1}(\Xi))|^2$, concentrating $>1-r2^{-3n}$ of mass on $|\theta_{k+j-1}(\Xi)|_{\mathrm{bal}}\le\frac{2^{3n}}{W}=2^{-3n}<\frac{1}{4}$ (zero $\bmod\text{-}1$ wraparound on $\mathbf{R}^r$), while $\mathbf{Z}^k\times\{0\}^r\subseteq\widetilde\Lambda^*$ preserves $\widetilde\Lambda^*$ on $\mathbf{Z}^k$. Thus $\hat y(\Xi):=(\theta_{\mathrm{bal},0\dots k-1}(\Xi),W2^P\theta_{\mathrm{bal},k\dots m-1}(\Xi))$ satisfies $d_\infty(\hat y(\Xi),\Lambda^*)\le\frac{KW2^P}{B}$ w.p. $\ge 1-\frac{m}{2(K-1)}-2^{-2n}$.
- *Sublattice Escape & Dual LLL:* For any prime-index $L^*\subsetneq\Lambda^*$ ($[\Lambda^*:L^*]=q\ge 2$), $L=(L^*)^*$ has cyclic generator $v_0\in L\setminus\Lambda$; pick $c_*\in\{1,\dots,q-1\}$ minimizing $\delta_*:=d_\infty(c_*v_0,\Lambda)>0$ and set $v'_0:=c_*v_0$. Since $qv'_0\in\Lambda\setminus\{0\}$, $q\delta_*\ge\frac{B_{\min}}{\sqrt m}$. With $U:=\lfloor\frac{B_{\min}}{2\sqrt m\delta_*}\rfloor\ge 1$ and $r_{\mathrm{sep}}:=2^{-2n}B_{\min}$, any $u_1<u_2$ in $\{0,\dots,U\}$ with $d_\infty(a+u_iv'_0,\Lambda)\le r_{\mathrm{sep}}$ obey $(u_2-u_1)\delta_*\le 2r_{\mathrm{sep}}$, so every $(U+1)$-interval in $\mathbf{Z}_q$ contains $\le\lfloor\frac{2r_{\mathrm{sep}}}{\delta_*}\rfloor+1\le\frac{U+1}{2}$ close shifts. Hence $\ge\frac{q}{2}$ cosets obey $d_\infty(cv_0,\Lambda)>r_{\mathrm{sep}}$, where `15` Def. 1.1(2) bounds fiber overlaps by $2\cdot 2^{-3n/2}$, giving $\Pr_{\mathrm{QFT}}[\lambda^*\in L^*]=\frac{1}{q}\sum_{c=0}^{q-1}\mathbf{E}[\langle\psi|\hat T_{cv_0}|\psi\rangle]\le\frac{1}{2}+2^{-n}$ and escape probability $\ge\frac{1}{3}$ under TVD $\le\frac{1}{10}$. Drawing $L_{\mathrm{samp}}=O(m\log(V_{\max}/B_{\min}^m)+n^2)$ samples halves $[\Lambda^*:\Lambda^*_t]$ to $1$ w.p. $\ge 1-2^{-2n}$ (`Check 1B`). Setting $K=8mL_{\mathrm{samp}}2^{2n}$ and $M=P+P_*+\mathrm{poly}(n)$, embedded LLL (`15` Thm. 3) on $\binom{2^{P_{\mathrm{dual}}}\hat Y}{2^{\lfloor P_{\mathrm{dual}}/2\rfloor}I_{L_{\mathrm{samp}}}}$ yields $\hat B^*\approx B^*$, and $(\hat B^*)^{-\top}$ (rounded on $\mathbf{Z}^k$) outputs an exact $\mathbf{Z}$-basis of $\Lambda$ within $2^{-P_*/3}$.

**(2)** Set $B=2^M\ge 2^{4n}mD$, and let $h^{(k)}=(h_{0,k},\dots,h_{k-1,k},d_k,0,\dots,0)\in\Lambda$ be the centered HNF basis ($1\le d_k\le D,|h_{j,k}|\le D/2$). Then $S_*^{(k)}:=\kappa(h^{(k)})\in[\frac{1}{2}B^k,2DB^k]$ has disagreement $\le\frac{mD}{B}\le 2^{-3n}$. Given $S_k\in[\frac{1}{2}B^k,S_*^{(k)}]$ from `1D-Min-QP` with balanced base-$B$ digits $d_j(S_k)\in[-B/2,B/2)$, put $s(T):=\kappa^{-1}((T+S_k)\bmod B^m)-\kappa^{-1}(T)$. Here $d_{>k}(S_k)=0$ and $1\le d_k(S_k)\le 2D+1$, so $s(T)_{>k}=0$ w.p. $\ge 1-2^{-3n}$. If $S_k<(d_k-\frac{1}{2})B^k$, then $d_k\ge 2$ and $1\le d_k(S_k)\le d_k-1$; carry $c_k\in\{-1,0,+1\}$ satisfies $\Pr[c_k=0]\ge\frac{1}{2}-\frac{1}{B}$ (with $c_k\le 0$ whenever $d_{k-1}(S_k)<0$), so $\Pr_T[1\le s(T)_k\le d_k-1]\ge\frac{1}{2}-\frac{1}{B}>\frac{1}{8}=\Pr_T[s(T)\notin\Lambda]$, contradicting HNF minimality of $d_k$. Thus $d_k(S_k)=d_k$, and w.p. $>\frac{1}{4}$ per random $T$, $s(T)\in\Lambda$ has $s(T)_k=d_k,s(T)_{>k}=0$, generating $\Lambda$. $\blacksquare$

---

### 1.3 Cyclotomic `Ideal-SVP`: `P`-Time $2^{O(\sqrt{n\log n})}$ & Optimal `FBPP` $2^{O(\sqrt{n})}$ (`Theorem 2`)

**Theorem 2 (`[Proved]`).** *For $K=\mathbf{Q}(\zeta_{2^\ell})$ ($n=2^{\ell-1}\ge 4,r_2=n/2$) and $t\in H$ with $c\in H$ solving $c*w_\ell=t$ (`15` Thm. 1(4)):*
1. **(`Theorem 2A` — `P`):** *Deterministic $O(n^2)$-time $A_{r_2-1}$ Gram–Schmidt rounding finds $Z\in A_{r_2-1}$ with $\|(Z-c)*w_\ell\|_\infty\le\|w_\ell\|_2\sqrt{\ln n}=(\sqrt 2+o(1))\sqrt{n\ln n}$, giving $\|g\|_2\le 2^{O(\sqrt{n\log n})}\lambda_1(\mathfrak{a})$.*
2. **(`Theorem 2B` — `FBPP`):** *A randomized poly-time zero-sum orthogonal walk finds $Z\in A_{r_2-1}$ with $\|(Z-c)*w_\ell\|_\infty=O(\sqrt n)$, giving $\|g\|_2\le 2^{O(\sqrt n)}\lambda_1(\mathfrak{a})$.*
3. **(`Theorem 2C` — Tightness):** *$\Lambda_{\mathrm{circ}}=\{Z*w_\ell:Z\in A_{r_2-1}\}\subset H$ satisfies $\mu_\infty(\Lambda_{\mathrm{circ}})=\Omega(\sqrt n/\log n)$ via Landau, and $\mu_\infty(\Lambda_{\mathrm{circ}})=\Theta(\sqrt n)$ via Stark's Siegel-free residue bound.*

*Proof.* **(1)** In $A_{r_2-1}=\bigoplus_{k=1}^{r_2-1}\mathbf{Z}v_k$ ($v_k:=e_{k-1}-e_k$, $c=\sum_{k=1}^{r_2-1}\alpha_k v_k$ with $\alpha_k=\sum_{i=0}^{k-1}c_i$), the Gram–Schmidt basis is $\tilde v_k:=(\frac{1}{k},\dots,\frac{1}{k},-1,0,\dots,0)\in H$ with $\|\tilde v_k\|_2^2=\frac{k+1}{k}\le 2$ and bidiagonal relation $v_k=\tilde v_k-\frac{k-1}{k}\tilde v_{k-1}$ ($k\ge 2$). Thus $Z-c=\sum_{k=1}^{r_2-1}\delta_k\tilde v_k$ where $\delta_k:=m_k-\beta_k$ and $\beta_k:=\alpha_k+\frac{k}{k+1}(m_{k+1}-\alpha_{k+1})$ ($m_{r_2}=\alpha_{r_2}:=0$). With $\tilde w^{(j)}_m:=w_\ell((j-m)\bmod r_2)\in H$ and $M_{j,k}:=\langle\tilde v_k,\tilde w^{(j)}\rangle$, orthonormality of $\{\tilde v_k/\|\tilde v_k\|_2\}$ in $H$ gives $\sum_{k=1}^{r_2-1}M_{j,k}^2\le 2\|w_\ell\|_2^2$. Stepping $k=r_2-1,\dots,1$ to deterministically minimize $\Phi_k:=\sum_{j=0}^{r_2-1}\cosh(\lambda\sum_{i=k}^{r_2-1}\delta_i M_{j,i})\exp(\frac{\lambda^2}{8}\sum_{i=1}^{k-1}M_{j,i}^2)$ over $m_k\in\{\lfloor\beta_k\rfloor,\lfloor\beta_k\rfloor+1\}$ preserves $\frac{1}{2}e^{\lambda\|e\|_\infty}\le\Phi_1\le\frac{n}{2}e^{\lambda^2\|w_\ell\|_2^2/4}$ via Hoeffding; setting $\lambda=\frac{2\sqrt{\ln n}}{\|w_\ell\|_2}$ yields $\|e\|_\infty\le\|w_\ell\|_2\sqrt{\ln n}$ (`Check 2`).

**(2)** Sorting $\min(5^m\bmod 2n,2n-(5^m\bmod 2n))=2s-1$ ($1\le s\le r_2$), $\frac{2}{\pi}\theta\le\sin\theta\le 1$ gives $|w_\ell(m_s)|\le 2\ln\frac{4n}{s}$, so $\max_{|S|=N}\|(w_\ell)_S\|_2^2\le 4\int_0^N(\ln\frac{4n}{x})^2dx=4N[(\ln\frac{4n}{N})^2+2\ln\frac{4n}{N}+2]\le 16N(\ln\frac{4n}{N})^2$. Initialize $b_m:=\lfloor c_m\rfloor$, $y^{(0)}_m:=c_m-b_m\in[0,1)$ ($\sum_m y^{(0)}_m\in\mathbf{Z}$). While $|S|=N>16$ fractional entries remain, run a phase from $x^{(0)}=y|_S$ with $u_j(m):=w_\ell((j-m)\bmod r_2)$ ($m\in S$), $\Lambda:=6\sqrt{\ln\frac{64r_2}{N}}$, $\gamma:=N^{-4}$, $\delta:=N^{-3}$, $R_{\mathrm{cap}}:=5\sqrt{N\ln n}$, $T:=\lceil 10/\gamma^2\rceil$:
- Set $\mathcal{C}_{\mathrm{var}}(\tau):=\{m\in S:y_\tau(m)\notin(\delta,1-\delta)\}$ and $\mathcal{C}_{\mathrm{disc}}(\tau):=\{j:|\langle u_j,y_\tau-x^{(0)}\rangle|\ge(\Lambda-N\delta)\|u_j\|_2\}$. Stop if $|\mathcal{C}_{\mathrm{var}}(\tau)|\ge N/2$ or $|\mathcal{C}_{\mathrm{disc}}(\tau)|>N/8$; else on $V_\tau:=\{v\in\mathbf{R}^S:v|_{\mathcal{C}_{\mathrm{var}}(\tau)}=0,\langle\mathbf{1}_S,v\rangle=0,\forall j\in\mathcal{C}_{\mathrm{disc}}(\tau),\langle u_j,v\rangle=0\}$, sample $g_\tau\sim N(0,I_S)$, put $\tilde v_\tau:=(P_{V_\tau}g_\tau)\mathbf{1}_{\|P_{V_\tau}g_\tau\|_2\le R_{\mathrm{cap}}}$, and set $y_{\tau+1}:=y_\tau+\gamma\tilde v_\tau$.
- Rotational symmetry and $\|\gamma\tilde v_\tau\|_2<\delta$ keep $y_\tau\in[0,1]^S$, $\sum_{m\in S}y_\tau(m)=\sum_{m\in S}x^{(0)}_m$, $|\langle u_j,y_\tau-x^{(0)}\rangle|\le\Lambda\|u_j\|_2$, and $\mathbf{E}[e^{s\langle w,\tilde v_\tau\rangle}\mid\mathcal{F}_\tau]=\mathbf{E}[\cosh(s|\langle w,\tilde v_\tau\rangle|)\mid\mathcal{F}_\tau]\le e^{s^2\|w\|_2^2/2}$.
- Azuma–Hoeffding gives $\Pr[\max_{\tau\le T}|\langle u_j,y_\tau-x^{(0)}\rangle|\ge(\Lambda-N\delta)\|u_j\|_2]\le 2e^{-(\Lambda-N\delta)^2/22}<\frac{N}{32r_2}$, so $\Pr[|\mathcal{C}_{\mathrm{disc}}(T)|>N/8]\le\frac{1}{4}$. While active, $\dim V_\tau\ge\frac{N}{4}\implies\mathbf{E}[\|\tilde v_\tau\|_2^2\mid\mathcal{F}_\tau]\ge\frac{N}{5}$, and $N\ge\mathbf{E}[\|y_T-x^{(0)}\|_2^2]\ge 2N\Pr[\text{never stopped}]$ gives $|\mathcal{C}_{\mathrm{var}}(\tau_*)|\ge N/2$ w.p. $\ge\frac{1}{4}$. Snapping $\mathcal{C}_{\mathrm{var}}(\tau_*)$ to $\{0,1\}$ and rebalancing $\le N\delta=N^{-2}$ across unfrozen entries adds $O(N^{-2}\log n)$ error; rounding the last $\le 16$ entries by top-sum order adds $O(\log n)$. Summing over $N_t\le r_2/2^t$ gives $\|(Z-c)*w_\ell\|_\infty\le\sum_{t\ge 0}O(\sqrt{t+1}\sqrt{n/2^t}(t+2))+O(\log n)=O(\sqrt n)$.

**(3)** Projection $\pi(y_0,\dots,y_{r_2-1})=(y_0,\dots,y_{r_2-2})$ has $\pi(A_{r_2-1})=\mathbf{Z}^{r_2-1}$ and $\det_H(A_{r_2-1})=\sqrt{r_2}$, so $\mathrm{Vol}_H([-R,R]^{r_2}\cap H)\le\sqrt{r_2}(2R)^{r_2-1}$. Covering $H$ forces $(2R)^{r_2-1}\ge\prod_{\chi=1}^{r_2-1}|\widehat{w_\ell}(\chi)|$. Using $|\tau(\psi_\chi)|=\sqrt{M_\chi}$ ($\prod_{\chi\neq 0}|\tau(\psi_\chi)|=\sqrt{D_{K^+}}=\Theta(\sqrt n)^{r_2-1}$) with Landau's $|L(1,\psi_\chi)|=\Omega(1/\log n)$ yields $R=\Omega(\sqrt n/\log n)$, and Stark's Siegel-free bound $\prod_{\chi=1}^{r_2-1}L(1,\psi_\chi)=\mathrm{Res}_{s=1}\zeta_{K^+}(s)\ge\frac{c}{r_2}$ ($\mathbf{Q}(\sqrt 2)$ is the unique quadratic subfield of $K^+$) yields $\mu_\infty(\Lambda_{\mathrm{circ}})=\Theta(\sqrt n)$. $\blacksquare$

---

## 2. Exact Axiom Usage & Needed Assumptions

- **Unconditional (`AXIOMS.md`):** `T12`, `T13`, `T27.1` (`15` Thms. 1 & 3), `03` Lemma 1.1. Theorems 1A, 1B, and 2A–2C are unconditionally `[Proved]`.
- **Isolated Conjecture:** **`1D-QFT-Samp` $\in\mathsf{SampBPP}$** on 1D circuits over $\mathbf{Z}_{2^N}$ (`[Open Conjecture]`, equivalent to 1D `FH_2` collision-finding via `T27.3`), which collapses the entire Shor/Hallgren/EHKS/`CDPR16` number-theory & cyclotomic-ideal suite into $\mathsf{FBPP}$.

---

## 3. Exact Bottleneck / Surviving Frontier

1. **1D Master Bottleneck:** Higher rank $m>1$ and irrationality (`Hallgren`/`EHKS`) add **zero** complexity beyond **1D `FH_2` QFT sampling on $\mathbf{Z}_{2^N}$**, whereas strict 1D global period oracles are provably blind to `DLP` (`Theorem 1A`).
2. **Circular-Unit Wall:** $\mu_\infty(\Lambda_{\mathrm{circ}})=\Theta(\sqrt n)$ proves $2^{\Theta(\sqrt n)}$ is the exact limit of circular-unit rounding; reaching `L1`'s $O(kn)$ requires `DGS^*_{O(\sqrt m)}` outside log-unit CVP.

---

## 4. Red-Team Self-Check

- **Relativization (`T6`):** `Theorem 1A` proves black-box ray queries fail; `Theorem 1B` passes white-box $C_f\circ\kappa^{-1}$ via $O(mM)$ bit-slicing.
- **Promise & Outliers:** Block-dithering $\lfloor\frac{x_2+u}{W}\rfloor$ keeps all shifts inside `15` Def. 1.1(1)'s $\pm 2^{-P}$ band, and $K=8mL_{\mathrm{samp}}2^{2n}$ suppresses $1/k^2$ Fejér outliers below $2^{-2n}$ (`verify_branch19.py`).
- **Walk Exactness & Zero `PH`-Collapse (`T8`, `T25.1`):** Spherical capping $\mathbf{1}_{\|P_{V_\tau}g_\tau\|_2\le R_{\mathrm{cap}}}$ preserves $y_\tau\in[0,1]^S$ and $\sum Z_m=0$ identically; coset-separating `1D-QFT-Samp` reduces to collision search in `NP ∩ coAM`, triggering zero `PH` collapse.

---

## 5. External Theorems Cited

1. **Lenstra–Lenstra–Lovász (1982); Kannan–Bachem (1979):** `P`-time LLL and HNF (`15` §5).
2. **Dirichlet / Landau:** $|L(1,\psi)|=\Omega(1/\log M)$ for complex $\psi^2\neq 1$ (`15` §5).
3. **Stark (1974, *Invent. Math.* 23, Lemma 4):** Siegel-free $\mathrm{Res}_{s=1}\zeta_F(s)\ge c/[F:\mathbf{Q}]$ (`Theorem 2C`).
4. **Lovett–Meka (2015, *SICOMP*); Levy–Ramadas–Rothvoss (2017, *IPCO*):** Partial-coloring discrepancy *(re-proved self-containedly with zero-sum constraint in `Theorem 2B`; LRR17 cited for `P` derandomization)*.
5. **Shoup (1997):** Generic group $\Omega(\sqrt q)$ DLP bound *(extended with ray-period queries in `Theorem 1A(1)`)*.

---

## 6. Recommended Next Dispatches

1. **Deterministic `P` $2^{O(\sqrt n)}$ Rounding:** Internalize multiplicative-weights derandomization (LRR17) on `Theorem 2B`'s zero-sum subspace walk to place $2^{O(\sqrt n)}$ Step B in deterministic `P`.
2. **Kronecker Carry-Rank Comparison:** Apply `16` Thm. 2's balanced-cut $\mathbf{C}$-rank analysis to $F_{1\mathrm{D}}(T)=g^{T\bmod B}h^{-\lfloor T/B\rfloor}\bmod p$ vs. 1D Shor $a^T\bmod N$.
3. **Composite Cyclotomic Conductors $\mathbf{Q}(\zeta_m)$:** Extend `Theorem 2B`'s subset-$\ell_2$ partial coloring to general conductors $m$ via Sinnott's circular-unit module generators.
