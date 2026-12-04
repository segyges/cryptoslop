# Branch 117 — Scratchpad: Shared-Integer Multi-Anchor Factories

## 0. Mission & Core Structural Question
In Branches `103`, `107`, and `111`, multi-anchor Two-Phase `RSA` schemes (`Family A` Brute-Force $K_{\mathrm{bf}} = 2^{77}$ giving $2^{95.3}$, or `Family B` `Exp-Anchor` $K = 2^{475}$ giving $2^{89.8}$) blew up in Phase 1 ($T_{\mathrm{pre}} = K \cdot T_{\mathrm{pre}}(1) \ge 2^{172\text{–}597} \gg 2^{120}$) under the assumption that $K$ anchors require $K$ separate Phase-1 Side-0 smooth lists $\mathcal{L}_0^{(1)}, \dots, \mathcal{L}_0^{(K)}$.

**Core Question:**
Every linear anchor $g^{(k)}(x) = g_1^{(k)} x - g_0^{(k)}$ evaluates at $(a,b)$ to a rational integer $z = G^{(k)}(a,b) = g_1^{(k)} a - g_0^{(k)} b \in [-Z_0, Z_0]$.
Can $K \gg 1$ distinct linear anchors share **one** Phase-1 Side-0 smooth list (or 1D smooth integer pool $\mathcal{S}(Z_0, L_0)$, or lattice/congruence pencil) with $T_{\mathrm{pre}} \le 2^{120}$ bit-ops across $n \in [2048, 8192]$?

## 1. Initial Section Outline for `OUTPUT.md`
1. **Theorem 1 (`GL_2(Z)` Anchor-Equivalence, Shear-Box Subgroup, & Polynomial Translation Collapse):**
   - Exact algebraic characterization of when two primitive linear forms $G^{(0)}(a,b) = g_1^{(0)} a - g_0^{(0)} b$ and $G^{(k)}(a',b') = g_1^{(k)} a' - g_0^{(k)} b'$ share values via $\Phi_k \in \mathrm{GL}_2(\mathbb{Z})$ while preserving the skewed sieve box $\mathcal{B}_{A,B} = [-A, A] \times [1, B]$.
   - Exact analysis of Formulation A: $g^{(k)}(x) = g_1 x - (g_0 + \Delta k g_1) = g^{(0)}(x - \Delta k)$, shift $a_k = a_0 + \Delta k b$, bucket shift $r_{a_k, b}(p) = (r_{a_0, b}(p) + \Delta k) \bmod p$.
   - Proof of 100% $\mathrm{GL}_2(\mathbb{Z})$ / resultant / Side-1 norm isomorphism: $\Lambda_{N, g^{(k)}, s_k} = \tau_{\Delta k}^*(\Lambda_{N, g^{(0)}, s_0})$! Check skewness mismatch $s_k$ vs $s_0$ and prove exact minimum-norm identity across the entire $\mathrm{GL}_2(\mathbb{Z})$ orbit!
2. **Theorem 2 (Non-Isomorphic Anchors — Exact `SL_2(Z)` Parallelogram Distortion & CRT Image-Sparsity Dichotomy):**
   - What happens when $g^{(k)}$ are NOT in the same $\mathrm{GL}_2(\mathbb{Z})$ box-preserving shear orbit (e.g. varying $g_1^{(k)}$, or $g_0^{(k)} = g_0 + k$ with $\gcd(k, g_1) = 1$, or monic $x - (M_0 + k)$ vs non-monic)?
   -Wait: WAIT A SECOND! Check monic $g^{(k)}(x) = x - (M_0 + k)$!! Is $x - (M_0 + k) = g^{(0)}(x - k)$ ALSO a variable translation $x \mapsto x - k$ of $g^{(0)}(x) = x - M_0$?! YES!! Let's check BOTH $g_1 = 1$ AND general $g_1 > 1$, AND $g_0^{(k)} = g_0 + k$ where $g_1 \nmid k$!
   - Exact image density $|\mathcal{I}_k| / (2 Z_0)$ and pairwise/multi-anchor CRT intersection $|\mathcal{I}_k \cap \mathcal{I}_{k'}|$ and smooth-pool size lower bound $|\mathcal{S}| \ge \frac{Z_0}{AB} |\mathcal{L}_0| / K_{\mathrm{hit}}$ vs online inversion cost!
3. **Theorem 3 (Exhaustive Audit of Partial-Sharing / High-Degree Dense-Box / Rational-Pencil / Lattice-Sublattice Escapes Across `n \in [2048, 8192]`):**
   - Regime C1: High-degree dense-image regime where $A B \approx Z_0$ (i.e. $g_1 A \approx A B \iff B \approx g_1$, or $M_0 B \approx A B \iff M_0 \approx A$, so $n/d \approx e_a \implies d \approx 18\text{–}38$!). Exact norm & Dickman evaluation!
   - Regime C2: Sublattice / common-divisor shifts $g_0^{(k)} = g_0 + k \cdot \delta$ or $g_1^{(k)}$ sharing factors, rational linear combinations, and Montgomery two-quadratic / lattice-pencil sharing.
   - Complete synthesis under $T_{\mathrm{pre}} \le 2^{120}$ across $n \in \{2048, 3072, 4096, 6144, 8192\}$.


---

## 2. Derivation Checkpoint 1: `Theorem 1` (`GL_2(Z)` / `M_2(Z)` Pullback Collapse) & `Theorem 2` (4D Minkowski Rank-2 Dichotomy)

### 2.1 Theorem 1: Universal `M_2(Z)` Pullback Collapse of Linearly-Shared Candidate Boxes
Let $G^{(0)}(X, Y) = g_1^{(0)} X - g_0^{(0)} Y$ and $G^{(k)}(X, Y) = g_1^{(k)} X - g_0^{(k)} Y$ be primitive linear forms ($\gcd(g_1, g_0) = 1$).
For any modulus $N$, define the Side-1 polynomial congruence lattice of degree $d$:
$$\mathcal{L}_{N, G, d} := \bigl\{F \in \mathbb{Z}[X, Y]_d : F(g_0, g_1) \equiv 0 \pmod N\bigr\} = \bigl\{F \in \mathbb{Z}[X, Y]_d : N \mid \mathrm{Res}(F, G)\bigr\}.$$

Suppose Anchor $k$ reuses a sublattice/subset of Anchor $0$'s candidate pairs via a rational linear map $\Psi_k = \frac{1}{u_k} \Phi_k \in \mathrm{GL}_2(\mathbb{Q})$, where $u_k \in \mathbb{Z}_{\ge 1}$ is minimal, $\Phi_k \in M_2(\mathbb{Z})$ has coprime entries, and
$$G^{(k)}\bigl(\Phi_k(X, Y)\bigr) = c_k \, G^{(0)}(X, Y) \qquad (c_k \in \mathbb{Z}\setminus\{0\}).$$
Completing $(g_1^{(0)}, -g_0^{(0)})$ to $M_0 \in \mathrm{SL}_2(\mathbb{Z})$ and $(g_1^{(k)}, -g_0^{(k)})$ to $M_k \in \mathrm{SL}_2(\mathbb{Z})$, the identity $(1, 0) M_k \Phi_k M_0^{-1} = (c_k, 0)$ forces:
$$M_k \Phi_k M_0^{-1} = \begin{pmatrix} c_k & 0 \\ t_k & c_k' \end{pmatrix} \qquad (t_k \in \mathbb{Z},\; c_k' \in \mathbb{Z}\setminus\{0\},\; \det \Phi_k = c_k c_k').$$
Evaluating on $\ker G^{(0)} = \mathbb{Z}(g_0^{(0)}, g_1^{(0)})$ ($M_0(g_0^{(0)}, g_1^{(0)})^T = (0, 1)^T$) gives:
$$\Phi_k \begin{pmatrix} g_0^{(0)} \\ g_1^{(0)} \end{pmatrix} = M_k^{-1} \begin{pmatrix} 0 \\ c_k' \end{pmatrix} = c_k' \begin{pmatrix} g_0^{(k)} \\ g_1^{(k)} \end{pmatrix}.$$
Therefore, for **every** $F^{(k)} \in \mathcal{L}_{N, G^{(k)}, d}$, the pullback binary form $\widetilde{F}_k(X, Y) := F^{(k)}(\Phi_k(X, Y)) \in \mathbb{Z}[X, Y]_d$ satisfies:
1. **Lattice Membership:** $\widetilde{F}_k(g_0^{(0)}, g_1^{(0)}) = (c_k')^d F^{(k)}(g_0^{(k)}, g_1^{(k)}) \equiv 0 \pmod N$, hence **$\widetilde{F}_k \in \mathcal{L}_{N, G^{(0)}, d}$ unconditionally**!
   Moreover, if $\gcd(c_k', N) > 1$ (only possible if $|c_k'| \ge \min_{p\mid N} p \approx 2^{1023}$), $\gcd(c_k', N)$ factors $N$ in $O(n^2)$ bit-ops; if $\gcd(c_k', N) = 1$, what is the index of $\Phi_k^*(\mathcal{L}_{N, G^{(k)}, d})$ inside $\mathcal{L}_{N, G^{(0)}, d}$?
   On $\mathbb{Z}[X, Y]_d \cong \mathbb{Z}^{d+1}$, the induced map $\mathrm{Sym}^d(\Phi_k)$ has $|\det \mathrm{Sym}^d(\Phi_k)| = |\det \Phi_k|^{d(d+1)/2} = |c_k c_k'|^{d(d+1)/2}$. Since both $\mathcal{L}_{N, G^{(0)}, d}$ and $\mathcal{L}_{N, G^{(k)}, d}$ have index $N$ in $\mathbb{Z}[X, Y]_d$ (when $\gcd(g_1, g_0, N)=1$, which holds since $\gcd(g_1, g_0)=1$), we have:
   $$\det \Phi_k^*(\mathcal{L}_{N, G^{(k)}, d}) = |c_k c_k'|^{d(d+1)/2} \det(\mathcal{L}_{N, G^{(0)}, d}) \implies \bigl[\mathcal{L}_{N, G^{(0)}, d} : \Phi_k^*(\mathcal{L}_{N, G^{(k)}, d})\bigr] = |c_k c_k'|^{d(d+1)/2}!$$
2. **Exact Pointwise Value & Bucket Identity ($\Phi_k \in \mathrm{GL}_2(\mathbb{Z})$, $|c_k|=|c_k'|=u_k=1$):**
   - In particular, for Formulation A: $g^{(k)}(x) = g_1 x - (g_0 + \Delta k g_1) = g^{(0)}(x - \Delta k)$, $\Phi_k = \begin{pmatrix} 1 & \Delta k \\ 0 & 1 \end{pmatrix} \in \mathrm{SL}_2(\mathbb{Z})$, $a_k = a_0 + \Delta k b_0, b_k = b_0$, and $r_{a_k, b_k}(p) = (r_{a_0, b_0}(p) + \Delta k) \bmod p$.
   - Although `Bucket[c][p][(r - \Delta k) mod p]` reuses Anchor $0$'s bucket table with zero extra Phase-1 cost, $\Phi_k^* : \mathcal{L}_{N, G^{(k)}, d} \xrightarrow{\sim} \mathcal{L}_{N, G^{(0)}, d}$ is a **bijection**, and at every $(a_0, b_0) \in \mathcal{B}_0$:
     $$F^{(k)}(a_k, b_k) = F^{(k)}(a_0 + \Delta k b_0, b_0) = \widetilde{F}_k(a_0, b_0)!$$
   - Thus **every** polynomial $(G^{(k)}, F^{(k)})$ evaluated on $\Phi_k(\mathcal{B}_0)$ is **100% identical** (same Side-0 smooth values, same Side-1 values, same Murphy-$\alpha$, same $\mathbb{F}_2$ relation matrix) to $(G^{(0)}, \widetilde{F}_k)$ evaluated on $\mathcal{B}_0$!
   - Even if Anchor $k$ picks $F^{(k)}$ by LLL-reducing $\Lambda_{N, G^{(k)}, s_0}$ at fixed skewness $s_0 = A_0 / B_0$:
     - For $|\Delta k| \le s_0$, $\Lambda_{N, G^{(0)}, s_0} = U_{\Delta k / s_0}(\Lambda_{N, G^{(k)}, s_0})$ where $\|U_\theta\|_{\infty\to\infty}, \|U_\theta^{-1}\|_{\infty\to\infty} \le (1 + |\theta|)^d \le 2^d$, so all $K$ lattices have identical $\lambda_1$ up to $2^{\pm d}$ (`0` independent random-lattice trials; `0.0` bits beyond $K=1$ SVP on dim $d+1 = 7$!).
     - For $|\Delta k| \gg s_0$, a short $F^{(k)} \in \Lambda_{N, G^{(k)}, s_0}$ (`small on [-A_0, A_0]\times[1, B_0]`) evaluated on the shifted strip $a_k = a_0 + \Delta k b_0 \approx \Delta k B_0 \gg A_0$ blows up to $|F^{(k)}(a_k, b_0)| \asymp (\Delta k / s_0)^d \|F^{(k)}\|_{s_0} E^d$! Conversely, if we instead re-skew Anchor $k$'s LLL reduction around $a_k / b_0 \approx \Delta k$, that re-skewed lattice IS literally $\Lambda_{N, G^{(0)}, s_0}$!

### 2.2 Checking Exact Constants in `Theorem 2` (4D Minkowski Rank-2 Dichotomy)
Let's make the Minkowski constant in $\ell_\infty$ vs $\ell_2$ 100% textbook-rigorous!
In $\mathbb{R}^4$, consider the 3D subspace $H = \mathbf{w}^\perp \subset \mathbb{R}^4$, where
$$\mathbf{w} = (g_1^{(j)} A_j,\; -g_0^{(j)} B_j,\; -g_1^{(k)} A_k,\; g_0^{(k)} B_k) \neq \mathbf{0}.$$
Let $\widetilde{\mathcal{M}} = D^{-1} \mathcal{M}_{j, k} \subset H$ be the 3D lattice in $H$ of 3D Euclidean covolume $\det_3(\widetilde{\mathcal{M}}) = \frac{\|\mathbf{w}\|_2}{A_j B_j A_k B_k}$.
Let $C := [-1, 1]^4 \cap H$, which is a 0-symmetric convex body in the 3-dimensional Euclidean space $H$!
What is the 3-dimensional Euclidean volume $\mathrm{vol}_3(C)$ of a central hyperplane slice $[-1, 1]^4 \cap \mathbf{w}^\perp$ of the 4D hypercube $[-1, 1]^4$?!
By **Ball's Cube-Slicing Theorem (Keith Ball, *Proc. AMS* 1986)** — or even simpler, elementary projection!!
Wait: we don't even need Keith Ball's $\le 2^3 \sqrt{2}$ theorem! We can use **elementary coordinate projection** in 2 lines:
Pick the coordinate $m \in \{1, 2, 3, 4\}$ that MAXIMIZES $|w_m|$, so $|w_m| = \|\mathbf{w}\|_\infty$!
Project $C = [-1, 1]^4 \cap \mathbf{w}^\perp$ orthogonally onto the 3D coordinate hyperplane $x_m = 0$!
- Every point in $C$ projects into $[-1, 1]^3$ (`volume = 2^3 = 8`!).
- For a hyperplane $H = \mathbf{w}^\perp$, the Jacobian of orthogonal projection onto $x_m = 0$ is $\cos\theta_m = \frac{|w_m|}{\|\mathbf{w}\|_2} = \frac{\|\mathbf{w}\|_\infty}{\|\mathbf{w}\|_2}$!
- Therefore, **EXACTLY AND ELEMENTARY**:
  $$\mathrm{vol}_3(C) \;\le\; \frac{8}{\cos\theta_m} \;=\; \frac{8 \|\mathbf{w}\|_2}{\|\mathbf{w}\|_\infty}!!$$
NOW APPLY **MINKOWSKI'S SECOND THEOREM** (`in ZFC`, for the 0-symmetric 3D convex body $C \subset H$ and 3D lattice $\widetilde{\mathcal{M}} \subset H$!):
Let $\lambda_1(C) \le \lambda_2(C) \le \lambda_3(C)$ be the successive minima of $\widetilde{\mathcal{M}}$ with respect to $C = [-1, 1]^4 \cap H$ (`which is LITERALLY the \ell_\infty norm \max(|a|/A_j, |b|/B_j, |a'|/A_k, |b'|/B_k)!!`)!
Minkowski's Second Theorem states:
$$\lambda_1(C)\, \lambda_2(C)\, \lambda_3(C) \, \mathrm{vol}_3(C) \;\ge\; \frac{2^3}{3!} \det_3(\widetilde{\mathcal{M}}) \;=\; \frac{4}{3} \frac{\|\mathbf{w}\|_2}{A_j B_j A_k B_k}!!$$
Substitute $\mathrm{vol}_3(C) \le \frac{8 \|\mathbf{w}\|_2}{\|\mathbf{w}\|_\infty}$ — NOTICE THAT $\|\mathbf{w}\|_2$ **CANCELS COMPLETELY**!!
$$\lambda_1(C)\, \lambda_2(C)\, \lambda_3(C) \;\ge\; \frac{4/3}{8} \frac{\|\mathbf{w}\|_\infty}{A_j B_j A_k B_k} \;=\; \frac{\|\mathbf{w}\|_\infty}{6 E_j^2 E_k^2}!!$$
AND we already proved $\lambda_1(C) \ge \frac{1}{L_1}$ and $\lambda_2(C) \ge \frac{1}{L_3}$ (since $g_1^{(j)}, g_0^{(j)}, g_1^{(k)}, g_0^{(k)}$ are all nonzero, no 2D subspace of $\mathcal{M}_{j, k}$ vanishes on both coordinates $3$ and $4$), with $L_2 L_4 \le E_j E_k$!
Therefore:
$$\lambda_3(C) \;\ge\; \frac{\|\mathbf{w}\|_\infty}{6 E_j^2 E_k^2 \cdot (L_1 L_3)^{-1}} \;=\; \frac{\|\mathbf{w}\|_\infty}{6 L_2 L_4} \;\ge\; \mathbf{\frac{\|\mathbf{w}\|_\infty}{6 E_j E_k}}!!$$
Note that $\|\mathbf{w}\|_\infty = \max\bigl(g_1^{(j)} A_j,\; |g_0^{(j)}| B_j,\; g_1^{(k)} A_k,\; |g_0^{(k)}| B_k\bigr) \ge \frac{1}{2}\max(Z_{0,j}, Z_{0,k})$ (where $Z_{0,j} := g_1^{(j)} A_j + |g_0^{(j)}| B_j$).
Thus, **WHENEVER $\max(Z_{0,j}, Z_{0,k}) > 12 E_j E_k$** (or $\|\mathbf{w}\|_\infty > 6 E_j E_k$), we have **$\lambda_3(C) > 1$** with **100% TEXTBOOK RIGOR** (zero heuristic constants, zero Keith Ball needed)!


---

## 3. Derivation Checkpoint 2: Cauchy–Schwarz Pool Floor, Dedekind-$\psi$ Sublattice Pincer, & Dense-Image / Bounded-$Z_0$ Seal (`Theorems 2–3`)

### 3.1 Exact Consequence of 4D Minkowski Rank-2 Dichotomy: Cauchy–Schwarz 1D Pool Floor
Suppose $Z_0 > 12 E^2$, and let $G^{(1)}, \dots, G^{(K')}$ be any $K'$ primitive linear anchors on boxes of area $2 E^2$ that are **pairwise non-Rank-2-linked** (`i.e., |\mathcal{I}_j \cap \mathcal{I}_k| \le 1` for all $1 \le j < k \le K'$).
Let $\mathcal{S} \subset \mathbb{Z}\setminus\{0\}$ be **any** Phase-1 integer pool (even adversarially chosen by an unbounded oracle!) such that $|\mathcal{S} \cap \mathcal{I}_k| \ge L$ for all $k = 1, \dots, K'$.
Setting $m(z) := |\{k \le K' : z \in \mathcal{I}_k\}|$, we have $\sum_{z \in \mathcal{S}} m(z) \ge K' L$ and $\sum_{z \in \mathcal{S}} \binom{m(z)}{2} \le \sum_{j < k} |\mathcal{I}_j \cap \mathcal{I}_k| \le \binom{K'}{2}$.
By Cauchy–Schwarz:
$$\frac{(K' L)^2}{|\mathcal{S}|} \;\le\; \frac{(\sum_{z\in\mathcal{S}} m(z))^2}{|\mathcal{S}|} \;\le\; \sum_{z \in \mathcal{S}} m(z)^2 \;=\; \sum_{z \in \mathcal{S}} m(z) + 2\sum_{z \in \mathcal{S}} \binom{m(z)}{2} \;\le\; \sum_{z \in \mathcal{S}} m(z) + K'(K' - 1),$$
and since $x \mapsto \frac{x^2}{x + K'(K'-1)}$ is strictly increasing for $x > 0$:
$$|\mathcal{S}| \;\ge\; \frac{(K' L)^2}{K' L + K'(K' - 1)} \;=\; \frac{K' L^2}{L + K' - 1}.$$
- **Regime $K' \le L = |\mathcal{L}_0|$ (`Family A`, e.g. $K_{\mathrm{bf}} = 2^{77} < 2^{90.75}$):** $|\mathcal{S}| \ge \frac{1}{2} K' |\mathcal{L}_0|$ (`within 1 bit of K' disjoint lists`!). Moreover, random smooth integers in $[-Z_0, Z_0]$ hit $\mathcal{I}_k$ with density $\frac{E}{2 H_0} \approx 2^{-238.9}$ (`RSA-2048`), so constructing $\mathcal{S}$ requires sieving $\bigcup_{k=1}^{K'} G^{(k)}(\mathcal{B}_k)$ of total 2D area $\ge K' E^2$.
- **Regime $K' > L = |\mathcal{L}_0|$ (`Family B Exp-Anchor`, e.g. $K = 2^{475} \gg 2^{83.7}$):** $|\mathcal{S}| \ge \frac{1}{2}|\mathcal{L}_0|^2 \ge 2^{166.3} \gg 2^{120.0}$ on `RSA-2048` (and $\ge 2^{219\text{–}343}$ on `RSA-3072..8192`), sealing **all** `Exp-Anchor` shared pools unconditionally in `ZFC` even at 1 bit-op per pool element!

### 3.2 Rank-2 Sublattice Quotienting: Exact Dedekind-$\psi$ Square-Root Sieve Law vs. CRT Bucket-Contiguity Pincer
What if anchors **do** intersect in Rank $r = 2$, i.e., $(a', b') = \frac{1}{u_k}\Phi_k(a, b)$ with $\Phi_k \in M_2(\mathbb{Z})$ primitive, $\det \Phi_k = u_k v_k$?
1. **$u_k = 1$ ($|v_k| \ge 1$):** By Theorem 1, $\Phi_k^*(\mathcal{L}_{N, G^{(k)}, d}) \subseteq \mathcal{L}_{N, G^{(0)}, d}$ has sublattice index $|v_k|^{d(d+1)/2}$, giving **zero** new polynomials outside Anchor $0$'s own lattice (`and +\frac{d}{2}\log_2|v_k| norm penalty for |v_k| \ge 2`).
2. **$u_k \ge 2$ (`Dedekind-\psi Sublattice Factory`):**
   - Left $\mathrm{GL}_2(\mathbb{Z})$-cosets $\Phi' = \Gamma \Phi$ ($\Gamma \in \mathrm{GL}_2(\mathbb{Z})$) satisfy $G^{(k')} \circ \Gamma = \pm G^{(k)}$, hence induce isomorphic Side-1 lattices $\Gamma^*(\mathcal{L}_{N, G^{(k')}, d}) = \mathcal{L}_{N, G^{(k)}, d}$.
   - For $v_k = 1$ and index $u \in [1, U]$ (choosing $G^{(0)}$ with $g_1 \asymp H_0^{\mathrm{std}}/U, g_0 \asymp H_0^{\mathrm{std}}$ on $\mathcal{B}_0 = [-U A, U A] \times [1, B]$), HNF representatives $\Phi = \begin{pmatrix} \alpha & r \\ 0 & \delta \end{pmatrix}$ ($\alpha \delta = u, 0 \le r < \delta$) yield **exact $u$ primitive non-$\mathrm{GL}_2(\mathbb{Z})$-equivalent balanced anchors per $u$**, totaling:
     $$K(U) = \sum_{u=1}^U u = \frac{U(U+1)}{2}$$
     anchors with **zero** Side-0 norm inflation ($|G^{[u,r]}(a',b')| = |G^{(0)}(a,b)| \le 2 H_0^{\mathrm{std}} E$) from a master sieve of area $U \cdot (2 A B)$!
   - **Genuine Structural Finding (`Square-Root Sieve Law`):** Phase-1 **un-indexed Side-0 sieving** for $K$ unstructured balanced anchors genuinely scales as **$T_{\mathrm{sieve},0}(K) = \Theta(\sqrt{K})\, T_{\mathrm{sieve},0}(1)$** (up to $U \le H_0^{\mathrm{std}}$, i.e., $K \le \frac{1}{2}(H_0^{\mathrm{std}})^2$), **refuting** the naive assumption that $K$ non-isomorphic Side-0 lists always require $K \times T_{\mathrm{sieve},0}(1)$ sieving!
   - **Why It Still Fails to Yield Any Two-Phase `RSA` Win (CRT Contiguity + $T_{\mathrm{pre}} \le 2^{120}$ Seal):**
     1. *CRT Bucket-Indexing Linearization:* For a **single** $u$ ($K = u$), partitioning $\mathcal{L}_0^{\mathrm{master}}$ (`size u |\mathcal{L}_0(1)|`) by $r = -ab^{-1}\bmod u$ costs $u \cdot T_{\mathrm{pre}}(1) = K \cdot T_{\mathrm{pre}}(1)$ (`zero gain`). Across **multiple** coprime $u_1 \neq u_2 \in [U/2, U]$, $(a,b)\bmod u_1$, $(a,b)\bmod u_2$, and $(a,b)\bmod p$ are CRT-independent: no single linear ordering of $\mathcal{L}_0^{\mathrm{master}}$ keeps $(u, r)$-slices contiguous across distinct $u$. Thus either Phase 1 builds separate per-$u$ bucket arrays — restoring **$T_{\mathrm{idx}}(K) = \sum_{u=U/2}^U u\, T_{\mathrm{idx}}(1) = \Theta(K)\, T_{\mathrm{idx}}(1)$** and $S_{\mathrm{pre}}(K) = \Theta(K)\, S_{\mathrm{pre}}(1)$ — or Phase 2 scans the un-partitioned `MasterBucket` of size $U |\mathcal{L}_0(1)|$, losing $+\log_2 U$ bits online against $-\frac{2 s(u_1)}{(d+1)\ell_1}\log_2 U \approx -0.027\log_2 U$ bits of norm gain (`net loss +0.973 \log_2 U` bits!).
     2. *`Exp-Anchor` Incompatibility:* `Exp-Anchor` (`Skewed Kleinjung`) requires $g_1 = \prod_{j=1}^{2t} p_j$ over the smallest splitting primes $p_j \equiv 1 \pmod d$ (`already tightly packed by 107's prime-density wall`); multiplying $g_1^{[u,r]} = u g_1$ by generic $u \in [U/2, U]$ introduces non-splitting factors $q \mid u$ (`0` roots mod $q$ w.p. $1 - 1/d$ for $q \equiv 1 \pmod d$, or 1 root for $q \not\equiv 1 \pmod d$, wasting $\log_2 U$ bits of $g_1$ budget without increasing $w$).
     3. *Strict $T_{\mathrm{pre}} \le 2^{120.0}$ Ceiling:* On `RSA-2048`, $U \cdot T_{\mathrm{sieve},0}^{\mathrm{sp}}(1) \le 2^{120.0}$ caps $U \le 2^{10.0}$ ($K \le 2^{19.0}$, $\Delta h_f = -2.71$b $\implies \le -0.26$b candidate shift), leaving $M = 1$ trapped at $\ge 2^{106.4} > 2^{98.5}$ and degrading `Batch-M` by splitting $M$ across $K$ anchors (`losing +\log_2 K` batching efficiency for $-0.014\log_2 K$b norm gain). On `RSA-3072+`, $T_{\mathrm{sieve},0}(1) \ge 2^{127.15} > 2^{120.0}$ (`FAST-KILL` at $U = 1$).

### 3.3 Exact Seal of the Dense-Image & Bounded-1D-Range Regime ($Z_0 \le 12 E^2$ or $T_{\mathrm{pre}} \propto Z_0 \le 2^{120}$)
1. **Universal Resultant–Density Conservation Law (`ZFC` via Bertrand + Coprime Lagrange Interpolation):**
   For any primitive $G^{(k)}(X,Y) = g_1^{(k)} X - g_0^{(k)} Y$, box $\mathcal{B} = [-A, A] \times [1, B]$ ($\max(2A, B) \ge 2d$, $E^2 = A B$), $Z_0 = g_1^{(k)} A + |g_0^{(k)}| B$, and irreducible $F_N \in \mathcal{L}_{N, G^{(k)}, d}$:
   $$\max_{\substack{(a,b)\in\mathcal{B}\\ \gcd(a,b)=1}} |F_N(a, b)| \;\ge\; N \cdot \left(\frac{A B}{8 e\, Z_0}\right)^d.$$
   Combined with `77` Thm 1.1 (`T38.6`: Sylvester $d h_g + h_f \ge n$ and $h_f \ge 0$), whenever $Z_0 \le 12 E^2$ ($h_g \le e_{\mathrm{box}} + 2.585$):
   $$\log_2 |F_N|_{\mathrm{eff}} \;=\; h_f + d\, e_{\mathrm{box}} \;\ge\; \max\bigl(n - 2.585\, d,\;\; d\, e_{\mathrm{box}}\bigr) \;\ge\; \frac{e_{\mathrm{box}}}{e_{\mathrm{box}} + 2.585}\, n \;\ge\; 0.895\, n \quad (\text{for } e_{\mathrm{box}} \ge 22),$$
   inflating Side-1 norms to $\ge 1{,}831$ bits on `RSA-2048` (`collapsing online runtime above L_N[1/2, \sqrt{2}]`).
2. **Full 1D Interval Sieving $[-Z_0, Z_0]$ Under $T_{\mathrm{pre}} \le 2^{120.0}$:**
   Sieving $[-Z_0, Z_0]$ in $2^{4.88} Z_0 \le 2^{120.0}$ bit-ops forces $\log_2 Z_0 \le 115.12 \implies h_g + e_{\mathrm{box}} \le 114.12$.
   By Sylvester ($d h_g + h_f \ge n$) and $h_f \ge 0$:
   $$\log_2 |F_N|_{\mathrm{eff}} \;\ge\; \max\bigl(n - d(114.12 - 2 e_{\mathrm{box}}),\;\; d\, e_{\mathrm{box}}\bigr) \;\ge\; \begin{cases} n & \text{if } e_{\mathrm{box}} \ge 57.06, \\ \dfrac{e_{\mathrm{box}}}{114.12 - e_{\mathrm{box}}}\, n & \text{if } e_{\mathrm{box}} < 57.06. \end{cases}$$
   - For $e_{\mathrm{box}} \ge 38.04$: $\log_2 |F_N|_{\mathrm{eff}} \ge \frac{n}{2}$ ($\ge 1{,}024$b on `RSA-2048` $\implies T_{\mathrm{on}} > 2^{132.5}$).
   - For $e_{\mathrm{box}} < 38.04$: $2 e_{\mathrm{box}} < 76.08$, and Dickman's bound $\min_{\ell_1}(\ell_1 + f(y_1/\ell_1)) \ge \sqrt{2 y_1 \log_2 y_1} > 2 e_{\mathrm{box}} + 6.6$ for all $e_{\mathrm{box}} \in [1, 38.04]$ at $n \ge 2048$ proves **zero relations survive** ($2 E^2 P_1 \ll U_{\mathrm{LP}}$, infeasible!).
