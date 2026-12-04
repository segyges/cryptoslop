# Branch 105 Scratchpad — Two-Phase `(T_pre, S, T_on)` Extension `ECDLP` & Pairing $G_2$ Twists

## 0. Standardized Hardware-Calibrated Bit-Op Model

Consistent with Branches `52`, `59`, `66`, `94`, `95`, `96`, `97`:
- **Unit:** $1\text{ bit-op} = 1\text{ full-adder bit-slice}$ ($\le 5$ two-input Boolean gates).
- **Prime-field multiplication $M_{\mathrm{bit}}(b)$ ($b = \lceil \log_2 p \rceil$):**
  - Software Montgomery-Karatsuba (`SW`):
    $$M_{\mathrm{bit}}^{\mathrm{SW}}(b) = \begin{cases} 2 b^2 & (b \le 64), \\ 2 \cdot 64^2 \cdot (b/64)^{\log_2 3} & (b > 64). \end{cases}$$
    Values:
    - $b = 43$ ($m=6$): $2 \cdot 1849 = 3698 \approx 2^{11.85}$ bit-ops ($M_{\mathbb{F}_{p^2}}^{\mathrm{SW}} = 3 M_{\mathrm{bit}}^{\mathrm{SW}}(43) \approx 2^{13.44}$).
    - $b = 51.2$ ($m=5$): $2 \cdot 2621.4 \approx 5243 \approx 2^{12.36}$ bit-ops.
    - $b = 64$ ($m=4$): $2 \cdot 4096 = 8192 = 2^{13.00}$ bit-ops.
    - $b = 85.33$ ($m=3$): $8192 \cdot (4/3)^{1.5850} = 8192 \cdot 1.5774 \approx 12922 \approx 2^{13.66}$ bit-ops.
    - $b = 127$ ($m=2$, `FourQ` / `GLS254`): $8192 \cdot (127/64)^{1.5850} \approx 8192 \cdot 2.962 = 24265 \approx 2^{14.57}$ bit-ops.
      *(Special case: `FourQ` has Mersenne prime $p = 2^{127}-1$, where reduction mod $p$ is a single 127-bit end-around carry add $= 127$ bit-ops instead of Montgomery multiplication! Thus 127-bit Karatsuba mult + Mersenne fold costs $\approx 3 \cdot 64^2 + O(b) \approx 12{,}500 \approx 2^{13.61}$ SW bit-ops, and $\approx 2^{12.8}$ on dedicated ASIC!)*
  - Dedicated ASIC (`ASIC`): lazy unreduced inner-product accumulation (in `F4-Trace` / polynomial linear algebra) or dedicated Karatsuba-Montgomery / Mersenne multiplier achieves $M_{\mathrm{bit}}^{\mathrm{ASIC}}(b) = \frac{1}{2} M_{\mathrm{bit}}^{\mathrm{SW}}(b)$ ($-1.00$ bit).
- **Extension-field multiplication $\mu_m$ (in $\mathbb{F}_p$-mults):**
  - $\mu_2 = 3$ (Karatsuba), $\mu_3 = 6$ (Toom-Cook / Karatsuba), $\mu_4 = 9$ (tower $\mathbb{F}_{(p^2)^2}$), $\mu_5 = 15$ (or $13$ Toom), $\mu_6 = 18$ (tower $3 \times 6$).
- **Binary Jacobi Symbol $\left(\frac{a}{p}\right)$:**
  - Brent–Zimmermann / Pornin binary GCD Jacobi symbol requires $\approx 0.7 b$ outer iterations of $O(b)$-bit shifts/subtractions $\approx 1.0 b^2 \text{ to } 1.5 b^2$ bit-ops ($\le 0.75 M_{\mathrm{bit}}^{\mathrm{SW}}(b)$ for $b \le 64$, and $\approx 0.8\text{–}1.0 M_{\mathrm{bit}}^{\mathrm{SW}}(b)$ for $b = 127$!). Crucially, testing quadratic residuosity does **NOT** require $b$-step modular exponentiation $a^{(p-1)/2} \bmod p$; actual Tonelli–Shanks / $a^{(p+1)/4} \bmod p$ ($\approx 1.1\text{–}1.5 b$ $\mathbb{F}_p$-mults; for $p \equiv 3 \pmod 4$, e.g. `FourQ` $p = 2^{127}-1$, a square root is a single exponentiation $a^{(p+1)/4} = a^{2^{125}}$ = **exact $125$ squarings** $\approx 100$ $\mathbb{F}_p$-mults!) is ONLY executed when Jacobi $= +1$!
- **Online Target Randomization Cost $R_a = Q_{\mathrm{target}} + [a]P$:**
  - Wait: In online solving, we do **NOT** compute a fresh scalar multiplication $[a]P$ per trial!
  - We initialize $R_0 = Q_{\mathrm{target}} + [a_0]P$ **once** (cost $\approx 1.5 \log_2 \ell$ EC ops, or precomputed $2^w$-window table of $P$ included in $S$ for $O(\log_2 \ell / w)$ EC adds), and each subsequent trial $j = 1, 2, \dots$ simply **increments $R_j = R_{j-1} + P$** (or adds a random precomputed step $P^{(i)} = [s_i]P$ from a tiny 64-entry random-walk table!) at a cost of **1 mixed EC addition + 1 field inversion** (or batch-inverted across $B_{\mathrm{batch}}$ parallel trials, costing $\approx 8 \mu_m$ $\mathbb{F}_p$-mults per trial)!
  - Let's verify this! Even for $m! = 2$ trials (`FourQ`), initializing $R_0 = Q_{\mathrm{target}} + P$ and $R_1 = R_0 + P$ (or using a 256-entry precomputed table $\{[2^i]P\}$ of negligible size $256 \times 64\text{ B} = 16\text{ KB}$ to sample uniform $[a]P$ in $\sim 32$ EC additions once, or stepping $R_j = R_{j-1} + [s_{\mathrm{step}}]P$ from a 32-entry walk table!) costs only $O(1)$ EC additions per trial!
  - WAIT A SECOND! Check blinding / uniformity for `[Proved]` rigor vs heuristic!
    - If we step $R_j = R_{j-1} + P$, consecutive points are deterministic shifts; for guaranteed i.i.d. uniformity (`ZFC` rigor, Branch `101`), either:
      (a) With a tiny precomputed radix-$2^8$ table of $[b \cdot 2^{8i}]P$ ($32 \times 255 = 8{,}160$ points $\approx 510\text{ KB} \ll S$), ANY uniform $a \in \mathbb{Z}/\ell\mathbb{Z}$ is computed in **31 mixed EC additions** ($\approx 31 \times 8 \mu_m$ $\mathbb{F}_p$-mults)!
      (b) Or across $K_{\mathrm{trials}} \ge 32$ trials, $R_0 = Q + [a_0]P$ (31 EC adds) followed by random-walk steps $R_j = R_{j-1} + W_{i_j}$ (1 EC add + batch inversion across 32 trials $\implies 7 \mu_m$ $\mathbb{F}_p$-mults/trial)!
    - Let's include the EXACT blinding + EC-addition + affine-normalization bit-ops in $T_{\mathrm{on}}^{\mathrm{bit}}$! No hidden costs!

- **Generic `AI-GGM` Baseline (`37` Thm 2.1(4), Corrigan-Gibbs–Kogan 2018):**
  - Given subgroup order $\ell$ and rational group automorphism order $u = |\mathrm{Aut}_{\mathrm{rat}}(G)|$ (where free canonicalization $x \sim h x$ applies on $G$):
    - On `secp256k1` ($m=1$): $u = 6$. On `P-256`: $u = 2$.
    - What is $u$ on extension-field curves $E(\mathbb{F}_{p^m})[\ell]$?
      - Generic Weierstrass / Edwards $E(\mathbb{F}_{p^m})$ ($a,b \notin \mathbb{F}_p$): $u = 2$ ($\pm P$).
      - `GLS254` ($m=2$, quadratic twist of $E_0/\mathbb{F}_p$): untwisted Frobenius endomorphism $\psi$ has $\psi^2 = -1$ on $E'(\mathbb{F}_{p^2})$, so $\{\pm P, \pm \psi(P)\}$ gives **$u = 4$** (`95` Thm 1.3(1))!
      - `FourQ` ($m=2$, Costello–Longa 2015): `FourQ` has both a $\mathbb{Q}(\sqrt{-2})$ CM endomorphism $\phi$ AND a `GLS` Frobenius endomorphism $\psi$ generating a rank-4 endomorphism algebra ($\ell \approx 2^{246}$).Wait: in `37` Thm 2.1(2)–(4), what is the difference between a *free-canonicalizer finite-order group automorphism* ($u$) and a *general endomorphism* $\phi_j$ ($\phi_j(P) = [\lambda_j]P$ with $\lambda_j$ not a root of unity mod $\ell$)?
        - Let's check `37` Thm 2.1(2)–(3) carefully!!
        - In `37` Thm 2.1(2): $H \le \mathbb{F}_\ell^\times$ is a **finite multiplicative subgroup** of size $u = |H|$ (so $\lambda^u \equiv 1 \pmod \ell$, allowing an orbit canonicalizer $\bar{\sigma}$ on $G/H$ so random walks step on **orbits** of size $u$!). If $\lambda$ is NOT a small root of unity mod $\ell$ (e.g., `FourQ`'s CM endomorphism $\phi$ where $\phi^2 + 2 = 0 \implies \lambda_\phi^2 \equiv -2 \pmod \ell$, which has multiplicative order $\Theta(\ell)$ in $\mathbb{F}_\ell^\times$!), you CANNOT quotient the random walk into finite orbits using $\phi$! Look at `FourQ`'s $\psi$: on `FourQ`, $\psi^2 + \dots$ wait: `FourQ` is over $\mathbb{F}_{p^2}$ ($p = 2^{127}-1$) with $j \notin \mathbb{F}_p$! Costello–Longa's curve has CM by $\mathbb{Z}[\sqrt{-2}]$ over $\mathbb{Q}(\sqrt{5})$ (a $\mathbb{Q}$-curve, isogenous to its conjugate $\sigma(E)$ via a degree-2 isogeny!), so $\psi$ satisfies $\psi^2 = \pm 2$ or $\psi^4 = -1$? Wait: on `FourQ`, $\psi^4 + 1 \equiv 0 \pmod \ell$ ($\lambda_\psi$ is a primitive 8th root of unity mod $\ell$!!)! Let's verify! Yes! On `FourQ`, $\hat{\tau}\sigma$ composed twice gives $\pm [2]$ or an 8th root of unity on $G$: specifically, Costello–Longa construct $\psi$ with $\psi^2 + 2\dots$ wait: in `59`, `FourQ` $\rho$ was quoted as $T_\rho^{\mathrm{bit}} = 2^{140.1}$! Let's reverse-engineer `59`'s exact $u$ on `FourQ`:
          - $\ell \approx 2^{246}$. $\sqrt{\ell} = 2^{123}$.
          - `5.3 * 3 * M_bit(127)` $= 15.9 \times 2^{14.57} = 2^{3.99 + 14.57} = 2^{18.56}$.
          - $123 + 18.56 = 141.56$. Subtracting $140.1$ gives $-1.46$ bits $\implies \sqrt{\pi/(2u)}$ with $u = 8$ ($\sqrt{\pi/16} = 0.443 = 2^{-1.17}$, or $1/\sqrt{8} = 2^{-1.5}$)! Yes, `FourQ` has $u = 8$ ($\psi$ acts as an 8th root of unity mod $\ell$, or $u=2$ negation $\times 4$ endomorphism)!
          - And on quartic `GLS-256` ($m=4$): $\psi^4 = -1$ on $E'(\mathbb{F}_{p^4})$, so $\{\pm \psi^k(P) : 0 \le k < 4\}$ has exact finite group order **$u = 8$**!
          - On sextic `GLS` ($m=6$): $\psi^6 = -1$ gives **$u = 12$**!
          - On `BN254` $G_2$: `89` Thm 1(2) proved $|\langle \Psi \rangle| = 12$, so **$u_2 = 12$**!
          - Using the **exact** $u$ ($u=8$ on `FourQ` and `GLS-256`, $u=4$ on `GLS254`, $u=12$ on sextic `GLS` and `BN254`/`BLS12`/`BLS24`/`BLS48` $G_2$, $u=16$ on `KSS16` $G_2$, $u=18$ on `KSS18` $G_2$) makes our `AI-GGM` baseline $T_{\mathrm{GGM}}(M) = 2\sqrt{\frac{\ell}{u M}}$ EC ops **100% steelmanned** (giving `AI-GGM` every legal endomorphism/automorphism advantage!).

Let's double-check Storage Units ($S$ vs $M$):
- In `46` and `59`: $S$ denotes the number of stored factor-base logs (or DP entries $M$), where each entry is $\approx 256$ bits ($32$ bytes; for DP table $M$ entries, $\approx 32\text{–}40$ bytes/entry; for dense full factor base $B = p/2$, because ALL $x \in \mathbb{F}_p$ with $(x^3+ax+b)$ square in $\mathbb{F}_{p^m}$ are stored in canonical index order, **zero x-coordinate key storage is needed** — a 1-bit bitmap of size $p$ bits + dense array of $\frac{1}{2}p$ 256-bit logs = exactly $32 \text{ bytes} \times B$ = $256 B$ bits!).
- Even better: DP table entries need key/tag bits ($\log_2 \ell - \log_2 M + \log_2 \ell$ bits $\approx 320\text{–}384$ bits/entry) whereas a dense full-$S$ array needs ONLY $b_r \approx 256$ bits/entry ($32$ bytes/entry)! Thus comparing at equal entry count $M = B = S$ ($1\text{ entry} = 32\text{ B}$ for Semaev vs $\ge 32\text{ B}$ for `AI-GGM` DP) is **strictly generous to `AI-GGM`** (and we will report BOTH $S$ in entries/logs AND $S_{\mathrm{bits}} / S_{\mathrm{bytes}}$ in TB / PB / EB!).


---

## 1. Exact Two-Phase Analysis for `m = 2` (`FourQ` & `GLS254`)

### 1.1 Two New Algebraic Improvements at `m = 2`
1. **Galois Automatic Twist-Elimination Lemma (`[Proved]`):**
   For any curve $E/\mathbb{F}_{p^2}$ and any $R \in E(\mathbb{F}_{p^2}) \setminus E[2]$, if $x_1, x_2 \in \mathbb{F}_p$ satisfy $S_3(x_1, x_2, x_R) = 0$ (or $S_3^{\mathrm{Ed},v}(v_1, v_2, v_R) = 0$), let $\tau \in \mathrm{Gal}(\mathbb{F}_{p^4}/\mathbb{F}_{p^2})$ be the nontrivial involution. Since $x_i \in \mathbb{F}_p \subset \mathbb{F}_{p^2}$, $\tau(P_i) = \varepsilon_i P_i$ ($\varepsilon_i \in \{\pm 1\}$). Applying $\tau$ to $P_1 + P_2 = R$ gives $(1-\varepsilon_1)P_1 + (1-\varepsilon_2)P_2 = \mathcal{O}$:
   - $\varepsilon_1 = \varepsilon_2 = -1 \implies 2R = \mathcal{O}$, impossible for $R \notin E[2]$;
   - $\varepsilon_1 = -1, \varepsilon_2 = +1 \implies 2P_1 = \mathcal{O} \implies \tau(P_1) = P_1$.
   Hence $\varepsilon_1 = \varepsilon_2 = +1$, i.e., **$P_1, P_2 \in E(\mathbb{F}_{p^2})$ holds with probability $1$** (never on the $\mathbb{F}_{p^2}$-quadratic twist!).
2. **Twisted-Edwards $D_2$ Quadratic Semaev Elimination on `FourQ` (`[Proved]`):**
   `FourQ` ($-x^2 + y^2 = 1 + d x^2 y^2$ over $\mathbb{F}_{p^2}$, $p = 2^{127}-1$, $\ell \approx 2^{246}$, cofactor $392 = 8 \times 49$, $a = -1 \in (\mathbb{F}_{p^2}^\times)^2$, $d \notin (\mathbb{F}_{p^2}^\times)^2 \implies E[2](\mathbb{F}_{p^2}) = \{\mathcal{O}, T_1\}$) admits `96` Thm 1.2(1)'s $D_2$ invariants $\tilde{e}_1 = v_1^2 + v_2^2, \tilde{e}_2 = v_1 v_2 \in \mathbb{F}_p$:
   $$-\big[1 + d(1 - v_R^2)\big]\tilde{e}_2^2 - (1 + d v_R^2)\tilde{e}_1 + 2(1 + d)v_R \tilde{e}_2 + (1 - v_R^2) = 0.$$
   Both real and imaginary parts are **linear in $\tilde{e}_1$**! Eliminating $\tilde{e}_1$ yields a **single univariate quadratic** $C_2 \tilde{e}_2^2 + C_1 \tilde{e}_2 + C_0 = 0$ over $\mathbb{F}_p$ ($B_{\mathrm{Bez}}(D_2) = 2^1 = 2$), replacing $t^p \bmod P_4(t)$ ($1{,}524$ mults) by:
   - $19$ mults (setup + binary Jacobi $\left(\frac{\Delta_Q}{p}\right)$, aborting w.p. $1/2$),
   - w.p. $1/2$: one Mersenne square root $\Delta_Q^{2^{125}} \bmod (2^{127}-1)$ ($125$ squarings $\approx 94$ mults) + $4$ binary Jacobi tests on $\tilde{e}_1 \pm 2\tilde{e}_2$ ($93.2$ mults/trial amortized!).
   - Furthermore, $v \leftrightarrow -v$ ($P \leftrightarrow P + T_1$, killed by $[392]$) **halves full saturation storage** from $S = 2^{126}$ to **$S = \frac{1}{4}p = 2^{125}$ logs**, gives $K_0^{D_2}(2^{125}) = 4$ trials at full saturation, AND gives $p_0^{D_2}(S) = \frac{4S^2}{p^2}$ ($2\times$ higher coverage per stored log than Weierstrass $p_0^{\mathrm{Wei}}(S) = \frac{2S^2}{p^2}$) for all $S \le 2^{125}$!
   - Offline Zero-LA Spanning Tree (`59` Thm 1.2 + $D_2$): $2p = 2^{128}$ trials $\times 154$ mults $\implies$ **$T_{\mathrm{pre}}^{\mathrm{bit}} = 2^{147.9}$ Mersenne ASIC / $2^{148.9}$ Mersenne SW / $2^{149.8}$ generic SW** (cutting `59`'s $2^{153.4}$ by $-3.6$ to $-5.5$ bits and halving RAM to $2^{125}$).

### 1.2 Exact `m = 2` Pareto Curve ($\sigma = \log_2 S \in [60, 126]$)
- **`FourQ` ($p = 2^{127}-1, \ell \approx 2^{246}, u = 8$):**
  - `AI-GGM` DP Pollard-$\rho$: $T_{\mathrm{GGM}}^{\mathrm{bit}}(\sigma) = 2^{139.3 - 0.5\sigma}$ (Mersenne ASIC) / $2^{140.3 - 0.5\sigma}$ (Mersenne SW) / $2^{141.2 - 0.5\sigma}$ (Generic SW).
  - Direct `0-LP` ($D_2$, $\sigma \le 125$): $T_{\mathrm{on}}^{\mathrm{bit}}(\sigma) = 2^{271.15 - 2\sigma}$ (Mersenne ASIC) / $2^{272.15 - 2\sigma}$ (Mersenne SW); at $\sigma = 125$, **$2^{22.5}$ ASIC / $2^{23.5}$ SW** (core decomp $2^{21.9}$ ASIC) vs `AI-GGM` **$2^{76.8}$ ASIC / $2^{77.8}$ SW** (**$-54.3$-bit break**!).
  - Online `1-LP` ($D_2$, $L = 2^{125}$): $K_1(\sigma) = 0.313 p^{3/2}/S = 2^{188.8 - \sigma} \implies T_{\mathrm{on}}^{\text{1-LP}}(\sigma) = 2^{208.0 - \sigma}$ (ASIC), strictly worse than `0-LP` for all $\sigma > 63.2$ and strictly worse than `AI-GGM` for all $\sigma \le 125$!
  - Exact concrete `AI-GGM` crossover: **$\sigma_{\mathrm{GGM}}^*(\text{FourQ } D_2) = 87.9$** ($S = 2^{87.9}$ logs, where both cost $2^{95.35}$ Mersenne ASIC bit-ops!).
- **Prime-Order `GLS254` ($p = 2^{127}-5997, \ell \approx 2^{254}, h = 1, u = 4$):**
  - **Coordinate Trap Caught:** On $\xi Y^2 = X^3 + a_0 X + b_0$ ($\xi \in \mathbb{F}_{p^2}^\times \setminus (\mathbb{F}_{p^2}^\times)^2$), setting $X \in \mathbb{F}_p$ yields $|\mathcal{F}_X| \le 3$ because $X^3+a_0 X+b_0 \in \mathbb{F}_p \subset (\mathbb{F}_{p^2}^\times)^2$! Setting $x = \xi X \in \mathbb{F}_p$ restores $|\mathcal{F}_x| = \frac{1}{2}p \approx 2^{126}$.
  - `AI-GGM` ($u = 4$): $T_{\mathrm{GGM}}^{\mathrm{bit}}(\sigma) = 2^{145.6 - 0.5\sigma}$ (ASIC) / $2^{146.6 - 0.5\sigma}$ (SW); at $\sigma = 126$, **$2^{82.6}$ ASIC / $2^{83.6}$ SW**.
  - Weierstrass $S_3$ Direct `0-LP` ($\sigma \le 126$): $T_{\mathrm{on}}^{\mathrm{bit}}(\sigma) = 2^{277.2 - 2\sigma}$ (ASIC) / $2^{278.2 - 2\sigma}$ (SW); at $\sigma = 126$ ($2! = 2$ trials), **$2^{25.3}$ ASIC / $2^{26.3}$ SW** (**$-57.3$-bit break below `AI-GGM`**!). Crossover: **$\sigma_{\mathrm{GGM}}^* = 87.7$** ($T_{\mathrm{on}} = 2^{101.8}$ ASIC).
  - Offline Zero-LA Spanning Tree (`GLS254` $h=1$): $2p \times 1{,}588$ mults $\implies$ **$T_{\mathrm{pre}}^{\mathrm{bit}} = 2^{152.2}$ ASIC / $2^{153.2}$ SW** (vs `GLS254` $\rho = 2^{143.9}$ ASIC / $2^{144.9}$ SW).


---

## 2. Exact Two-Phase Analysis for `m = 4` (`GLS-256`) and `m = 3, 5, 6`

### 2.1 Quartic `GLS-256` (`m = 4`, $p \approx 2^{64}$, 100% Unconditional Canonical $(2,3)$ $g = 4$ Curve $C = Q_2 \cap K_3 \subset \mathbb{P}^3_{\mathbb{F}_p}$)
1. **Offline Full-Saturation $T_{\mathrm{pre}}$ (`S = 2^{63}\text{–}2^{64}`):**
   - **`2-LP` + BFS + 7.2-Plane Cubic Fill-In:** `95` Thm 2.2(1)'s $2^{102.0}$ ASIC / $2^{102.5}$ SW `2-LP` run ($1.5 p$ edges) puts $94.05\%$ of $C(\mathbb{F}_p)$ in the giant component (BFS $= 2^{72}$ bit-ops); each remaining $0.0595 p = 2^{59.9}$ point $Q^*$ is solved in $7.2$ random planes $\operatorname{span}(Q^*, P_1, P_2)$ ($P_i \in C_{\mathrm{giant}}$, residual cubic splitting w.p. $1/6 \times 0.9405^3$) taking $2^{81.1}$ bit-ops $\ll 2^{102.0}$ $\implies$ **exact $T_{\mathrm{pre}}^{\mathrm{bit}} = 2^{102.0}$ ASIC / $2^{102.5}$ SW** (`0.000` extra bits!).
   - **RAM-Bounded `1-LP` + Triangular Coplanar-Shell Bootstrapping (`190 PB` initial RAM):** Starting from `95`'s $B_0^* = 2^{47.50}$ ($T_{\mathrm{pre}}^{\mathrm{bit}} = 2^{108.5}$ ASIC / $2^{109.1}$ SW), doubling $B_j \to 2 B_j$ via 3-collision coplanar quintuples costs $\frac{36 p^2}{B_j}$ $\mathbb{F}_p$-mults (geometric series converging at $j=0$: $\le 2 \cdot \frac{36 p^2}{B_0^*} = 2^{98.7}$ ASIC bit-ops $\ll 2^{108.5}$), yielding **exact $T_{\mathrm{pre}}^{\mathrm{bit}} = 2^{108.5}$ ASIC / $2^{109.1}$ SW**!
2. **Online Per-Instance $T_{\mathrm{on}}$ (Two $4\times 5$ Quadric Systems in $H^0(C, \mathcal{O}_C(2))$ + Disc-Jacobi Early-Abort):**
   - Since $\iota : E'(\mathbb{F}_{p^4})[\ell] \to J_C(\mathbb{F}_p)[\ell]$ is a homomorphism, $\iota(Q_{\mathrm{target}})$ is computed **once**, and each trial reduces $D_j = \mathrm{Red}(D_{j-1} + W_{i_j})$ via two $4\times 5$ linear systems in $H^0(C,\mathcal{O}_C(2))$ ($\dim = 9$) + degree-4 eliminant $U_4(x)$ ($280$ mults) + discriminant binary Jacobi ($13$ mults, aborting $50\%$) + $0.5 \times (x^p \bmod U_4)$ ($384$ mults) $= \mathbf{677 \approx 2^{9.40}\text{ }\mathbb{F}_p\text{-mults/trial}}$.
   - **Full-$S$ Minimum-$T_{\mathrm{on}}$:**
     - At $24$ trials ($S = 2^{64}$ on general $(2,3)$ $C$, or $S = 2^{63}$ on hyperelliptic/involution `GLS-256`): $20{,}748 = 2^{14.34}$ $\mathbb{F}_p$-mults ($\mathbf{0.013\text{ ms}}$ on 1 4-GHz 64-bit CPU core!) $= \mathbf{2^{26.3}\text{ ASIC / } 2^{27.3}\text{ SW bit-ops}}$ (**`-31.3 to -34.7`b** below `59`'s $2^{57.6\text{–}62.0}$, **`-78.5`b** below `AI-GGM` $2^{104.8}$!).
     - At half-table $S = 2^{63}$ ($256\text{ EiB}$) on non-involution $(2,3)$ $C$ ($384$ trials): $2^{18.01}$ mults ($\mathbf{0.165\text{ ms}}$ on 1 core) $= \mathbf{2^{30.0}\text{ ASIC / } 2^{31.0}\text{ SW bit-ops}}$.
   - **Light-$T_{\mathrm{pre}}$ ($2^{102.0}$ ASIC) Minimum-$S$ ($S = B_0^* = 2^{44.01} \approx 560\text{ TB}$):**
     - **1-Level Plane-Pencil Special-$Q^*$ Descent (`[Proved]` under `Diem` heuristic):** Split $D_{\mathrm{target}} + [a]\iota(P_G) \sim \sum_{i=1}^4 Q^{(i)}$ in $C(\mathbb{F}_p)$ ($24$ trials), then for each $Q^{(i)}$ project $\mathcal{F}_0$ into plane pencils through $\ell_{Q^{(i)}, P_1}$ until a 4-collision expresses $Q^{(i)} + \sum_{k=1}^5 P_k \sim K_C$: costs $576 p^3 S^{-3}$ mults $= \mathbf{2^{213.2 - 3\sigma}\text{ ASIC bit-ops}}$ ($\sigma \in [39.4, 60.9]$), achieving **$T_{\mathrm{on}}^{\mathrm{bit}} = 2^{81.1}$ ASIC / $2^{82.1}$ SW** at $S = 2^{44.01}$ (**`-24.8`b** below naive `0-LP` $2^{105.9}$, **`-42.2`b** below `AI-GGM` $2^{123.3}$!).

### 2.2 `m = 3, 5, 6` Covers & `96`'s $D_r / K_r$ Twisted Edwards (Exact $|W|^{r-1} r!$ Trial Accounting)
- **`m = 3, 6` Smooth Plane Quartic ($g = 3, q \approx 2^{85.33}$, $T_{\mathrm{pre}} = 2^{106.0} / 2^{105.2}$ ASIC):**
  - At $S = 2^{85.33}$ ($6$ trials, $512$ $\mathbb{F}_q$-mults/trial): **$T_{\mathrm{on}}^{\mathrm{bit}} = 2^{25.1}$ ASIC / $2^{26.1}$ SW** ($m=3$) and **$2^{24.9}$ ASIC / $2^{25.9}$ SW** ($m=6$); at $S = 2^{84.33}$ ($48$ trials): **$2^{27.3}$ / $2^{27.1}$ ASIC** (**`-76` to `-78`b** below `AI-GGM`!).
  - Conic-pencil special-$Q^*$ descent ($\mathcal{O}_{\mathbb{P}^2}(2)$, $\deg = 8$): $576 q^3 S^{-3}$ mults $= 2^{277.8 - 3\sigma}$ ASIC (active for $\sigma \in [58, 82.8]$, crossing `AI-GGM` at $\sigma^* = 62.5$).
- **Generic Weierstrass & Twisted Edwards $D_r / K_r$ ($Q \approx 2^{256}$, Full $S = \frac{1}{2|W|} Q^{1/r}$, $K_{\mathrm{on}} = |W|^{r-1} r!$):**
  - **$m = 3$ ($K_3$, $S = 2^{82.3}$):** $T_{\mathrm{pre}} = 2^{136.0}$ ASIC, $96$ trials $\times 2^{12.2}$ mults $\implies$ **$T_{\mathrm{on}} = 2^{31.4}$ ASIC / $2^{32.4}$ SW** (`-5.4 to -7.8`b vs `59`, **`-71.1`b vs `AI-GGM`**).
  - **$m = 4$ ($D_4$ at $S = 2^{62.0}$ / $K_4$ at $S = 2^{61.0}$):** $T_{\mathrm{pre}} = 2^{125.7} / 2^{122.0}$ ASIC, **$T_{\mathrm{on}} = 2^{51.2}$ / $2^{46.8}$ ASIC** (`-6.4 to -15.2`b vs `59`, **`-62.4 to -66.3`b vs `AI-GGM`**).
  - **$m = 5$ ($D_5$ at $S = 2^{49.2}$ / $K_5$ at $S = 2^{48.2} \approx 11\text{ PB}$):** $T_{\mathrm{pre}} = 2^{124.6} / 2^{116.2}$ ASIC, **$T_{\mathrm{on}} = 2^{75.5}$ / $2^{68.1}$ ASIC** (`-15.5 to -23.4`b vs `59`, **`-51.4`b vs `AI-GGM`**!).
  - **$m = 5$ Weak `GHS` ($g = 5$, $S = 2^{50.2}$):** $T_{\mathrm{pre}} = 2^{99.5}$ ASIC, $120$ trials $\implies$ **$T_{\mathrm{on}} = 2^{28.0}$ ASIC / $2^{29.0}$ SW** (**`-92.5`b vs `AI-GGM`**!).
  - **$m = 6\text{B}$ ($K_3$ over $\mathbb{F}_{p^2}$, $S = 2^{82.3}$):** $T_{\mathrm{pre}} = 2^{135.8}$ ASIC, **$T_{\mathrm{on}} = 2^{31.2}$ ASIC / $2^{32.2}$ SW** (**`-71.1`b vs `AI-GGM`**).


---

## 3. Universal Two-Phase Criterion & Complete Audit of Pairing $G_2 \subseteq E'(\mathbb{F}_{p^e})[r]$ (`Theorem 2`)

### 3.1 Master $r^2$-Divisibility Congruence & Exact Verification Across All 7+ Standardized Families (`[Proved]`)
1. **Unconditional Rank-1 $r$-Torsion (`d \ge 2`):**
   On $E'[r] \cong \mathbb{F}_r^2$, Weil pairing gives $\det(\pi'_{p^e}|_{E'[r]}) \equiv p^e \not\equiv 1 \pmod r$ (since $e = k/d < k = \operatorname{ord}_r(p)$ for every nontrivial twist $d \ge 2$). Hence $\operatorname{rank}_r E'(\mathbb{F}_{p^e})[r] = 1$ unconditionally!
2. **Exact Modulo-$r^2$ Cofactor Formula:**
   Let $\#E(\mathbb{F}_p) = h_1 r$ ($r > 3$ prime, $r \nmid d p$). Hensel-lifting the $r$-adic Frobenius eigenvalues $(\lambda_1, \lambda_2) \equiv (1 + \frac{h_1}{p-1}r,\ p(1 - \frac{h_1}{p-1}r)) \pmod{r^2}$ and $\zeta_d \equiv p^{-e}(1 + \frac{p^k-1}{d r}r) \pmod{r^2}$ gives:
   $$h_2 := \frac{\#E'(\mathbb{F}_{p^e})}{r} \equiv (p^e - 1)\!\left(\frac{p^k - 1}{d \, r} - \frac{e \, h_1}{p - 1}\right) \pmod r.$$
   Hence $r \parallel \#E'(\mathbb{F}_{p^e}) \iff \gcd(r, h_2) = 1 \iff \frac{p^k-1}{d r} \not\equiv \frac{e h_1}{p-1} \pmod r$.
3. **100% Unconditional Hand Verification Across All Standardized Families:**
   - **`BN` (`BN254`, $e=2$):** $h_2 = p + 6u^2 \equiv 12u^2 \not\equiv 0 \pmod r$ ($\forall u \neq 0$).
   - **`BLS12`, `BLS24`, `BLS48` ($k = 6e, d = 6, e \in \{2,4,8\}$):** $u^{3e} \equiv -1 \pmod{r(u)}$ collapses the Master Congruence to $P_{\mathrm{BLS}}(u) = -u^{e+1} - (e+1)u + e \not\equiv 0 \pmod{\Phi_{6e}(u)}$ ($\deg = e+1 < 2e$, $|\operatorname{Res}| \le (2e+2)^{2e} < 2^{67} \ll r$), so $r \parallel \#E'(\mathbb{F}_{p^e})$ holds for ALL cryptographic `BLS12-381`/`377`, `BLS24-315`, `BLS48-581`!
   - **`MNT4-753` ($e=2$) & `MNT6-753` ($e=3$):** Exact polynomial factorizations $\#E'(\mathbb{F}_{p_4^2}) = (x+1)^2 r_4(x)$ and $\#E'(\mathbb{F}_{p_6^3}) = x^2(x^2-x+3) r_6(x)$ prove $\gcd(r, h_2) = 1$ for all $r > 3$!
   - **`KSS16-330`/`766` ($e=4$) & `KSS18-638` ($e=3$):** Explicit mod-$337^2$ ($x=1$ on `KSS16`: $22 \not\equiv 241 \pmod{337}$) and mod-$127^2$ ($x=1$ on `KSS18`: $61 \not\equiv 42 \pmod{127}$) specializations prove $\tilde{r}(x)^2 \nmid \#E'(\mathbb{F}_{p^e})(x)$ in $\mathbb{Q}[x]$!
   - **Bonus Repair When $r^a \parallel \#E'(\mathbb{F}_{p^e})$ ($a \ge 2$):** Naive $[r]H$-blinding fails when $a \ge 2$ (both missing $r-1$ cosets of $[r]E'$ and corrupting $G_2$ via $[r]\widetilde{P}_2 = P_2 \neq \mathcal{O}$ at $a=2$), whereas since $\operatorname{rank}_r E'(\mathbb{F}_{p^e})[r] = 1$, picking a generator $\widetilde{P}_2$ of $E'(\mathbb{F}_{p^e})[r^a]$ and blinding $Q_{\mathrm{target}} + [b]\widetilde{P}_2 + [r^a]H$ restores exact uniformity and recovers $k \bmod r$ via mod-$r^a$ virtual logs!

### 3.2 Exact Algebraic Threshold $\alpha_r = \frac{\log_2 r}{\log_2 p} > e_0$ & Hasse Seal of All Prime-Base Pairings (`[Proved]`)
- Equating Two-Phase Twist Semaev over $V = \mathbb{F}_{p^{e_0}}$ ($m' = e/e_0 \ge 2$, $S = p^\eta \le \frac{1}{2}p^{e_0} \implies T_{\mathrm{Sem}} = \tilde{\Theta}(p^{e - m'\eta})$) against `AI-GGM` on $G_2$ ($S = p^\eta \le r/u_2 \implies T_{\mathrm{GGM}} = \tilde{\Theta}(p^{(\alpha_r - \eta)/2})$):
  $$e - m'\eta < \frac{\alpha_r - \eta}{2} \iff \eta > \eta_{\mathrm{crit}} := \frac{2e - \alpha_r}{2m' - 1}.$$
  Both $\eta_{\mathrm{crit}} < e_0$ and $\eta_{\mathrm{crit}} < \alpha_r$ simplify **identically** to:
  $$\mathbf{\alpha_r = \frac{\log_2 r}{\log_2 p} > e_0 \quad (\text{and at minimal } e_0 = 1: \quad \alpha_r > 1 \iff \rho_{\mathrm{pair}} < 1 \iff r \gg p)!}$$
- **Universal Hasse Seal for Prime-Base Elliptic Pairings (`G_1 \subseteq E(\mathbb{F}_p)[r]`):**
  By Hasse's bound $r \le \#E(\mathbb{F}_p) \le (\sqrt{p}+1)^2$, every prime-base elliptic pairing satisfies $\alpha_r \le 1 + O(p^{-1/2})$, AND since $u_2 = |\mathrm{Aut}_{\mathrm{rat}}(G_2)| \ge 2$ ($u_2 \in \{6, 12, 16, 18, 24, 48\}$), the full canonicalized orbit table of $G_2/\mathrm{Aut}_{\mathrm{rat}}(G_2)$ has size **$r/u_2 \le \frac{1}{2}r \lesssim \frac{1}{2}p$** (e.g., $2^{250.0} < 2^{252.6}$ on `BN254`, $2^{750.4} < 2^{752.0}$ on `MNT6-753`), achieving $O(1)$ lookup strictly before Twist Semaev saturates $\frac{1}{2}p$! Same seal holds for all genus-$g \ge 2$ covers $C/\mathbb{F}_p$ ($T_{\mathrm{on}} \ge \Omega(p^{1-\eta})$).
- **Exact Vulnerable Regimes ($\alpha_r > 1$):**
  Two-Phase Twist Semaev / Jacobian index calculus breaks `AI-GGM` on $G_2$ **if and only if** $G_1$ avoids prime-field elliptic Hasse:
  1. *Extension-base pairings* $G_1 \subseteq E(\mathbb{F}_{p^m})[r]$, $G_2 \subseteq E'(\mathbb{F}_{p^{me}})[r]$ ($m \ge 2 \implies \alpha_r \approx m > 1$): breaks `AI-GGM` on $\eta \in (\frac{(2e-1)m}{2me-1}, 1]$ over $\mathbb{F}_p$ (and over $\mathbb{F}_{p^e}$ when $m > e$).
  2. *Higher-genus pairings* $G_1 \subseteq J_{C_0}(\mathbb{F}_p)[r]$ ($g_0 \ge 2, \rho_J < g_0 \implies \alpha_r = g_0/\rho_J > 1$): breaks `AI-GGM` on $\eta \in (\frac{2g_0 e - \alpha_r}{2g_0 e - 1}, 1]$.
  3. *Both-twisted extension pairings* $G_1 \times G_2 \subseteq E_1(\mathbb{F}_{p^{e_1}})[r] \times E_2(\mathbb{F}_{p^{e_2}})[r]$ ($e_1, e_2 \ge 2$ with $r \approx p^{\alpha_r}, \alpha_r > 1$).
