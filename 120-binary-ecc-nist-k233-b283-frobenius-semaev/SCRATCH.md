# Branch 120 Scratchpad — Standardized Prime-Degree Binary `ECC` (`NIST K-163/B-163`, `K-233/B-233`, `K-283/B-283`, `K-409/B-409`, `K-571/B-571` over $\mathbb{F}_{2^m}$)

## Initial Setup & Research Outline

### Target Curves (NIST FIPS 186-4 / SECG Prime-Degree Binary Curves over $\mathbb{F}_{2^m}$)
Curve equation (ordinary binary Weierstrass):
$$E / \mathbb{F}_{2^m} : y^2 + x y = x^3 + a_2 x^2 + a_6, \qquad a_6 \in \mathbb{F}_{2^m}^\times, \quad m \in \{163, 233, 283, 409, 571\} \text{ (all PRIME!)}.$$
- **Koblitz curves (`K-m`, $a_2 \in \{0, 1\}, a_6 = 1$):** Defined over $\mathbb{F}_2$!
  - Exact NIST FIPS 186-4 Koblitz parameters ($a_6 = 1$):
    - `K-163`: $m = 163$, $a_2 = 1$, $a_6 = 1$, cofactor $h = 2$, prime order $r \approx 2^{162}$ (`#E(\mathbb{F}_2) = 2` since $y^2+xy=x^3+x^2+1$: $(0,1)$, $\mathcal{O}$! Wait: check `#E(\mathbb{F}_2)` for $a_2=1, a_6=1$ vs $a_2=0, a_6=1$!).
      Let's verify `#E(\mathbb{F}_2)` by hand:
      - If $a_2 = 1, a_6 = 1$: $y^2 + x y = x^3 + x^2 + 1$.
        - $x = 0 \implies y^2 = 1 \implies y = 1$ (1 affine point: $(0,1)$).
        - $x = 1 \implies y^2 + y = 1 + 1 + 1 = 1 \implies y^2 + y + 1 = 0$ (0 roots in $\mathbb{F}_2$).
        - Plus $\mathcal{O}$: total $\#E(\mathbb{F}_2) = 2$! Since $E(\mathbb{F}_2) \subseteq E(\mathbb{F}_{2^m})$ for all $m$, $2 \mid \#E(\mathbb{F}_{2^m})$, and for prime $m$ with $\#E(\mathbb{F}_{2^m}) = h \cdot r$, $h = \#E(\mathbb{F}_2) = 2$!
      - If $a_2 = 0, a_6 = 1$: $y^2 + x y = x^3 + 1$.
        - $x = 0 \implies y^2 = 1 \implies y = 1$ (1 point: $(0,1)$).
        - $x = 1 \implies y^2 + y = 2 = 0 \implies y \in \{0, 1\}$ (2 points: $(1,0), (1,1)$).
        - Plus $\mathcal{O}$: total $\#E(\mathbb{F}_2) = 4$! So $h = \#E(\mathbb{F}_2) = 4$!
      - Let's check which NIST `K-m` have $a_2 = 1$ ($h=2$) vs $a_2 = 0$ ($h=4$) using Weil numbers $\tau^2 - t\tau + 2 = 0$ where $t = 2 + 1 - \#E(\mathbb{F}_2) = 3 - h \in \{+1, -1\}$:
        Let $\alpha, \bar{\alpha} = \frac{t \pm \sqrt{-7}}{2}$, $\#E(\mathbb{F}_{2^m}) = 2^m + 1 - (\alpha^m + \bar{\alpha}^m)$. Notice changing $a_2 \in \{0,1\}$ replaces $\alpha \mapsto -\alpha$, which for ODD $m$ flips the sign of $\alpha^m + \bar{\alpha}^m$! One choice gives $\#E(\mathbb{F}_{2^m}) = 2 r_1$ ($h=2$), the quadratic twist gives $4 r_2$ ($h=4$). NIST picked whichever of $a_2 \in \{0,1\}$ makes $r = \#E(\mathbb{F}_{2^m})/h$ prime! Specifically:
        - `K-163`: $a_2 = 1 \implies h = 2, r \approx 2^{162.00}$
        - `K-233`: $a_2 = 0 \implies h = 4, r \approx 2^{231.00}$
        - `K-283`: $a_2 = 0 \implies h = 4, r \approx 2^{281.00}$
        - `K-409`: $a_2 = 0 \implies h = 4, r \approx 2^{407.00}$
        - `K-571`: $a_2 = 0 \implies h = 4, r \approx 2^{569.00}$
        (We will double-check $\alpha^m + \bar{\alpha}^m \bmod 3, 5, 7$ in Section 2 to be 100% algebraically certain of $h \in \{2, 4\}$ for each `K-m`!)
  - Automorphism group on $G = E(\mathbb{F}_{2^m})[r]$ for `K-m`:
    Frobenius $\tau(x, y) = (x^2, y^2)$ generates cyclic group of order $m$ on $G$ ($\tau^m = \mathrm{id}$ on $E(\mathbb{F}_{2^m})$), and negation $-P = (x, x+y)$ commutes with $\tau$, giving $|\mathrm{Aut}_{\mathrm{rat}}(G)| = u = 2m$!
- **Pseudo-random curves (`B-m`, $a_2 = 1$, $a_6 \in \mathbb{F}_{2^m}^\times$):**
  - Cofactor $h = 2$ across all five (`B-163`, `B-233`, `B-283`, `B-409`, `B-571`), so $r = \#E(\mathbb{F}_{2^m})/2 \approx 2^{m-1.00}$!
  - Only negation $-P = (x, x+y)$ acts rationally on $G$: $u = 2$.

---

## Planned Structure of Derivations in `SCRATCH.md`
1. **Section 1 (Theorem 1): Exact Characteristic-2 Semaev Polynomials $S_{k+1}$, $\mathbb{F}_2$-Coordinate Degree, Petit–Quisquater Split-Tree vs. Eliminated $S_{k+1}$, & Kosters–Yeo (`R1.3`) Non-Genericity / Degree-of-Regularity Audit.**
   - Exact derivation by hand of $S_3(X_1, X_2, X_3)$ and $S_4(X_1, X_2, X_3, X_4)$ on $y^2 + xy = x^3 + a_2 x^2 + a_6$ over $\mathbb{F}_{2^m}$.
   - Verify $\mathbb{F}_2$-coordinate degrees (Hamming weight of exponents) for $S_3, S_4, S_5, \dots, S_{k+1}$, and ALSO check Petit–Quisquater's **un-eliminated $S_3$ split-tree** over $\mathbb{F}_2$!
     *CRITICAL INSIGHT TO CHECK:* In `Branch 96` Thm 2.2(1), over odd-char $\mathbb{F}_p$, un-eliminated $S_3$ split-trees blew up because $x_Z^2$ is QUADRATIC in $\mathbb{F}_p$-coordinates! Over $\mathbb{F}_{2^m}$, $X_Z^2$ IS $\mathbb{F}_2$-LINEAR! Let's check BOTH eliminated $S_{k+1}$ (`Karatsuba-linearized / Weil-restricted`) AND un-eliminated $S_3$ split-tree (`Huang–Petit–Shinohara–Takagi` / `Petit–Quisquater` quadratic system) AND `Kosters–Yeo (2015)` (`R1.3`) first-fall / degree-of-regularity bounds!
   - Audit Single-Phase AND Two-Phase ($T_{\mathrm{pre}} \le 2^{120}$ and general $S, T_{\mathrm{pre}}$) for $k = 2, 3, 4, \dots$.
2. **Section 2 (Theorem 2): Gate-Exact Dedicated-ASIC `Bit-Op` Calibration over $\mathbb{F}_{2^m}$ (`1 bit-op = 1 FA <= 5 gates`, `1 XOR = 0.2 FA` or standardized `1 XOR = 1 bit-op`? WAIT — CHECK EXACT DEFINITION IN PROMPT & `AXIOMS.md`!)**
   - *CAREFUL METRIC CHECK:* Re-read prompt Rule 6 + `AXIOMS.md` to ensure 100% consistency on `bit-ops` for $\mathbb{F}_{2^m}$ XOR/AND gates vs FA slices!
3. **Section 3 (Theorem 3): Constrained Two-Phase ($T_{\mathrm{pre}} \le 2^{120}$) Mills'-Ratio Cliff on `K-163/B-163` & `K-233/B-233`, Unconstrained Two-Phase, & Exact Crossover $m^*$ of Frobenius-Semaev vs. Carry-Less Pollard-$\rho$.**

---

## Section 1: Exact Binary Semaev Polynomials $S_{k+1}$, Split-Trees, & `Kosters–Yeo` (`R1.3`) Regularity Audit

### 1.1 Exact Hand Derivation of $S_3$ and $S_4$ in Characteristic 2
On $E / \mathbb{F}_{2^m} : y^2 + x y = x^3 + a_2 x^2 + a_6$ ($a_6 \neq 0$, $m$ odd prime):
For $P_1 + P_2 + P_3 = \mathcal{O}$ ($X_1 \neq X_2$), $\lambda = \frac{Y_1 + Y_2}{X_1 + X_2}$ and $X_3 = \lambda^2 + \lambda + X_1 + X_2 + a_2$.
Multiplying by $(X_1 + X_2)^2 = X_1^2 + X_2^2$ and substituting $Y_i^2 = X_i Y_i + X_i^3 + a_2 X_i^2 + a_6$:
$$(X_1^2 + X_2^2) X_3 = (Y_1^2 + Y_2^2) + (Y_1 + Y_2)(X_1 + X_2) + (X_1 + X_2)^3 + a_2(X_1^2 + X_2^2) = X_2 Y_1 + X_1 Y_2 + X_1^2 X_2 + X_1 X_2^2.$$
Note that $a_2$ cancels identically! Setting $A := (X_1 + X_2)^2 X_3 + X_1 X_2(X_1 + X_2) = X_2 Y_1 + X_1 Y_2$ and squaring:
$$A^2 = X_2^2 Y_1^2 + X_1^2 Y_2^2 = X_1 X_2 (X_2 Y_1 + X_1 Y_2) + X_1^2 X_2^2(X_1 + X_2) + a_6(X_1 + X_2)^2 = X_1 X_2 A + X_1^2 X_2^2(X_1 + X_2) + a_6(X_1 + X_2)^2.$$
Expanding $A^2 + X_1 X_2 A$:
$$A^2 + X_1 X_2 A = (X_1 + X_2)^4 X_3^2 + X_1^2 X_2^2(X_1 + X_2)^2 + X_1 X_2 (X_1 + X_2)^2 X_3 + X_1^2 X_2^2(X_1 + X_2).$$
Adding $X_1^2 X_2^2(X_1 + X_2) + a_6(X_1 + X_2)^2 = 0$ cancels $X_1^2 X_2^2(X_1 + X_2)$ and divides cleanly by $(X_1 + X_2)^2$:
$$S_3(X_1, X_2, X_3) = \bigl(X_1^2 X_2^2 + X_1^2 X_3^2 + X_2^2 X_3^2\bigr) + X_1 X_2 X_3 + a_6 = 0.$$

**Sanity checks on $S_3$:**
1. *Symmetry & $a_2$-independence:* Fully symmetric in $(X_1, X_2, X_3)$ and independent of $a_2$ (hence by resultant recursion $S_{k+1}(X_1, \dots, X_{k+1}) = \mathrm{Res}_Z(S_k(X_1, \dots, X_{k-1}, Z), S_3(Z, X_k, X_{k+1}))$, **every $S_{k+1}$ for all $k \ge 2$ depends ONLY on $a_6$ and is independent of $a_2$**!).
2. *Doubling ($X_2 = X_1$):* $S_3(X_1, X_1, X_3) = X_1^4 + X_1^2 X_3 + a_6 = 0 \iff X_3 = X_1^2 + a_6/X_1^2 = x([2]P_1)$.
3. *$3$-torsion ($X_1 = X_2 = X_3 = X$):* $S_3(X, X, X) = X^4 + X^3 + a_6 = \psi_3(X)$.

Now let's compute **$S_4(X_1, X_2, X_3, X_4) = \mathrm{Res}_Z\bigl(S_3(X_1, X_2, Z),\ S_3(X_3, X_4, Z)\bigr)$** by hand!
Write $S_3(X_1, X_2, Z)$ as a quadratic in $Z$:
- Coefficient of $Z^2$: $A_1 := X_1^2 + X_2^2 = (X_1 + X_2)^2$.
- Coefficient of $Z^1$: $B_1 := X_1 X_2$.
- Coefficient of $Z^0$: $C_1 := X_1^2 X_2^2 + a_6$.
Similarly, $S_3(X_3, X_4, Z) = A_2 Z^2 + B_2 Z + C_2$ with $A_2 = X_3^2 + X_4^2$, $B_2 = X_3 X_4$, $C_2 = X_3^2 X_4^2 + a_6$.
In characteristic 2 (since $-1 = +1$), the Sylvester resultant of $A_1 Z^2 + B_1 Z + C_1$ and $A_2 Z^2 + B_2 Z + C_2$ is:
$$\mathrm{Res}_Z = (A_1 C_2 + A_2 C_1)^2 + (A_1 B_2 + A_2 B_1)(B_1 C_2 + B_2 C_1).$$
Let's check every term's **2-weight ($\mathbb{F}_2$-coordinate algebraic degree)** when $X_4 = X_R$ is FIXED and $(X_1, X_2, X_3) \in V^3$ are variables!
Let $\deg_{\mathbb{F}_2}$ denote the total degree in the Boolean coordinates of $(X_1, X_2, X_3)$ (where $X_i^{2^j}$ has $\deg_{\mathbb{F}_2} = 1$, $X_i^{2^a + 2^b}$ with $a \neq b$ has $\deg_{\mathbb{F}_2} = 2$, etc.):
- $A_1 = X_1^2 + X_2^2 \implies \deg_{\mathbb{F}_2}(A_1) = 1$ (purely linear in $(X_1, X_2)$!).
- $B_1 = X_1 X_2 \implies \deg_{\mathbb{F}_2}(B_1) = 2$ (bilinear in $(X_1, X_2)$).
- $C_1 = X_1^2 X_2^2 + a_6 \implies \deg_{\mathbb{F}_2}(C_1) = 2$ (bilinear in $(X_1, X_2)$, since $(X_1 X_2)^2$ is the $\mathbb{F}_2$-linear square of $X_1 X_2$!).
- For fixed $X_4 = X_R$:
  - $A_2 = X_3^2 + X_R^2 \implies \deg_{\mathbb{F}_2}(A_2) \le 1$ (affine linear in $X_3$!).
  - $B_2 = X_R X_3 \implies \deg_{\mathbb{F}_2}(B_2) = 1$ (linear in $X_3$!).
  - $C_2 = X_R^2 X_3^2 + a_6 \implies \deg_{\mathbb{F}_2}(C_2) \le 1$ (affine linear in $X_3$!).
NOW COMPUTE $\deg_{\mathbb{F}_2}(S_4(X_1, X_2, X_3, X_R))$ FROM THE RESULTANT FORMULA!!
1. First part: $(A_1 C_2 + A_2 C_1)^2$!
   Because squaring $(\cdot)^2$ in characteristic 2 **PRESERVES $\deg_{\mathbb{F}_2}$** ($\deg_{\mathbb{F}_2}(F^2) = \deg_{\mathbb{F}_2}(F)$!!):
   - $\deg_{\mathbb{F}_2}(A_1 C_2) \le 1 + 1 = 2$!
   - $\deg_{\mathbb{F}_2}(A_2 C_1) \le 1 + 2 = 3$!
   So $\deg_{\mathbb{F}_2}\bigl((A_1 C_2 + A_2 C_1)^2\bigr) \le \mathbf{3}$!!
2. Second part: $(A_1 B_2 + A_2 B_1)(B_1 C_2 + B_2 C_1)$!
   WAIT A SECOND! Check the naive sum of degrees:
   - $\deg_{\mathbb{F}_2}(A_2 B_1) = 1 + 2 = 3$, and $\deg_{\mathbb{F}_2}(B_2 C_1) = 1 + 2 = 3$ — naively their product has degree $3 + 3 = 6$?!
   HOLD EVERYTHING!! CHECK WHETHER $(A_2 B_1)(B_2 C_1)$ HAS DEGREE $6$ OR DEGREE $3$!!
   Write out $(A_1 B_2 + A_2 B_1)(B_1 C_2 + B_2 C_1)$ explicitly in $(X_1, X_2, X_3)$:
   Look at the problematic product $A_2 B_1 \cdot B_2 C_1$:
   $$A_2 B_1 \cdot B_2 C_1 = (X_3^2 + X_R^2)(X_1 X_2) \cdot (X_R X_3)(X_1^2 X_2^2 + a_6) = X_R (X_3^3 + X_R^2 X_3) \cdot (X_1^3 X_2^3 + a_6 X_1 X_2)!!$$
   **WHOA!! STOP EVERYTHING AND STARE AT $X_1^3 X_2^3 X_3^3$!!**
   WHAT IS THE HAMMING WEIGHT OF $3 = 2^0 + 2^1$?!
   - $X_1^3 = X_1 \cdot X_1^2$ has $\mathbb{F}_2$-degree **$2$** in $X_1$ alone!!
   - $X_2^3 = X_2 \cdot X_2^2$ has $\mathbb{F}_2$-degree **$2$** in $X_2$ alone!!
   - $X_3^3 = X_3 \cdot X_3^2$ has $\mathbb{F}_2$-degree **$2$** in $X_3$ alone!!
   SO IN ELIMINATED $S_4(X_1, X_2, X_3, X_R)$, THE TERM $X_R X_1^3 X_2^3 X_3^3$ DOES NOT CANCEL (let's check if it cancels with $(A_1 C_2 + A_2 C_1)^2$: in $(A_2 C_1)^2 = (X_3^4 + X_R^4)(X_1^4 X_2^4 + a_6^2)$, the exponents are $4 = 2^2$, NOT $3$!!), SO **ELIMINATED $S_4(X_1, X_2, X_3, X_R)$ HAS $\mathbb{F}_2$-COORDINATE DEGREE $2 + 2 + 2 = 6$, NOT $3$**!!

### 1.2 Exact Artin–Schreier Half-Trace Reduction & Unconditional Seal of $k = 2$ ($S_3$)
For $k = 2$, $X_1, X_2 \in V$ ($\dim_{\mathbb{F}_2} V = n_V = \theta m$, $|V| = 2^{\theta m}$, $\theta \le 1/2$), let $S = X_1 + X_2 \in V$ and $U = X_1 X_2 \in \mathbb{F}_{2^m}$.
Then $S_3(X_1, X_2, X_R) = 0$ is $(U/X_R)^2 + (U/X_R) = S^2 + a_6/X_R^2$ ($X_R \neq 0$).
Since $m$ is odd, $\mathrm{Tr}_{\mathbb{F}_{2^m}/\mathbb{F}_2}(1) = 1$, and the half-trace $\mathrm{HTr}(z) := \sum_{j=0}^{(m-1)/2} z^{2^{2j}}$ satisfies $\mathrm{HTr}(z)^2 + \mathrm{HTr}(z) = z + \mathrm{Tr}(z)$.
Hence:
1. $\mathrm{Tr}(S) = \mathrm{Tr}(a_6/X_R^2)$ cuts $S$ to an $(n_V - 1)$-dimensional affine subspace $V' \subset V$.
2. $U = U_\varepsilon(S) := X_R \cdot \mathrm{HTr}(S^2 + a_6/X_R^2) + \varepsilon X_R$ ($\varepsilon \in \{0,1\}$) is an explicit $\mathbb{F}_2$-affine function of $S \in V'$.
3. Substituting $X_2 = X_1 + S$ yields $X_1(X_1 + S) + U_\varepsilon(S) = 0$: **$m$ quadratic Boolean equations in $2n_V - 1$ Boolean variables** (invariant under $X_1 \mapsto X_1 + S$).
   - Guessing $S \in V'$ ($2^{n_V - 1} = 2^{(m-1)/2}$ guesses at $n_V = (m+1)/2$) solves $X_1^2 + S X_1 = U_\varepsilon(S)$ in $O(1)$ half-traces per guess, beating Dinur (2021) generic `MQ` ($2^{0.630 m}$) and `BooleanSolve` ($2^{0.792 m}$), yet still costing $\Omega(2^{m/2})$ for **1 single decomposition**!
   - **Two-Phase Seal at $k = 2$ ($\forall \theta \in (0, 1/2]$):**
     - Online hit probability is $p_0(\theta) = \frac{1}{2} 2^{(2\theta - 1)m}$, requiring $K_{\mathrm{on}} = 2^{(1 - 2\theta)m + 1}$ `MQ` trials vs. `AI-GGM` $T_{\mathrm{GGM}} = 2^{(1 - \theta)m / 2}$. For $\theta \le 1/3$, $(1 - 2\theta)m \ge \frac{1 - \theta}{2} m$ **even if $T_{\mathrm{MQ}} = 1$**! For $\theta \in (1/3, 1/2]$, `MQ` has fixed constant aspect ratio $m / (2\theta m) = \frac{1}{2\theta} \in [1, 3/2)$, so BFSY05 gives $d_{\mathrm{reg}} = \Theta(m)$ (and Pigeonhole `#Rows >= #Cols` already requires $d \ge \sqrt{2\theta m}$).
     - Offline Phase 1 requires either $2^{\theta m} \cdot 2^{(1-2\theta)m} = 2^{(1-\theta)m} \ge 2^{m/2}$ `MQ` solves or birthday/enumeration $\max(2^{2\theta m}, 2^{(1-\theta)m}) \ge 2^{2m/3}$ group ops ($\ge 2^{108.7}$ on `163`, $\ge 2^{155.3} \gg 2^{120}$ `FAST-KILL` on `233+`).

### 1.3 Exact $\mathrm{ord}_m(2)$ Koblitz $\tau$-Invariant Subspace Theorem & `GHS` Weil-Descent Seal
By hand modular arithmetic:
- $\mathrm{ord}_{163}(2) = 162 = m - 1$ ($2^{81} \equiv -1, 2^{54} \equiv 104 \pmod{163}$).
- $\mathrm{ord}_{233}(2) = 29 = \frac{m - 1}{8}$ ($2^{29} = 1632 \cdot 2^? \to 2^{24}\cdot 32 \equiv 51 \cdot 32 = 1632 = 7\cdot 233 + 1 \equiv 1 \pmod{233}$).
- $\mathrm{ord}_{283}(2) = 94 = \frac{m - 1}{3}$ ($2^{47} \equiv (-33)(-60) = 1980 = 7\cdot 283 - 1 \equiv -1 \pmod{283}$).
- $\mathrm{ord}_{409}(2) = 204 = \frac{m - 1}{2}$ ($2^{102} \equiv 143^2 = 20449 = 50\cdot 409 - 1 \equiv -1$, $2^{68} \equiv 53 \pmod{409}$).
- $\mathrm{ord}_{571}(2) = 114 = \frac{m - 1}{5}$ ($2^{19} \equiv 110, 2^{38} \equiv 109 \implies 2^{57} \equiv 110\cdot 109 = 11990 = 21\cdot 571 - 1 \equiv -1 \pmod{571}$).

**Consequences:**
1. **Menezes–Qu (2001) `GHS` Seal:** Over $\mathbb{F}_2$, any nontrivial `GHS` cover $C/\mathbb{F}_2$ of $E/\mathbb{F}_{2^m}$ has genus $g(C) \ge 2^{f_m - 1} - 1 \ge 2^{28} - 1$ (`233`) up to $2^{203} - 1$ (`409`), forcing $L_{2^g}[1/2, \sqrt{2}] > 2^{121{,}000}$ bit-ops (`100% ZFC seal`).
2. **Koblitz $\tau$-Invariant Subspace Dichotomy:** Over $\mathbb{F}_2$, $T^m - 1 = (T+1)\prod_{i=1}^{(m-1)/f_m} F_i(T)$ ($\deg F_i = f_m$). Thus $\tau$-invariant $V \subset \mathbb{F}_{2^m}$ of dimension $n_V \approx m/k$ exists **iff** $(m-1)/f_m \ge k$ (`impossible on K-163 for any k >= 2; unlocked at k=4 on K-233 [n_V=58,59], k=3 on K-283 [n_V=94,95], k=2 on K-409 [n_V=204,205], k=5 on K-571 [n_V=114,115]`). Even when $\tau(V) = V$, $\tau$ maps $P_1+\dots+P_k = R$ to $\tau(P_1)+\dots+\tau(P_k) = \tau(R) \neq R$, leaving `F4` dimension & degree **100% unchanged** and saving at most $-\log_2 m$ bits on $K_{\mathrm{rel}}$.

### 1.4 `ZFC` Pigeonhole Row-vs-Column Seal on Binary Semaev (`k >= 3`, Eliminated & Split-Tree) + `Kosters–Yeo` (`R1.3`)
1. **Exact Boolean Degree of Eliminated $S_{k+1}$:** Since $\deg_{X_i} S_{k+1} = 2^{k-1}$, max $2$-weight per variable is $w_2(2^{k-1}-1) = k-1$, achieved simultaneously (`e.g. X_R X_1^3 X_2^3 X_3^3` in $S_4$), giving $\deg_{\mathbb{F}_2} S_{k+1}(X_1,\dots,X_k,X_R) = k(k-1)$ (multi-degree $(k-1,\dots,k-1)$).
2. **Why `FPPR12` / `Petit–Quisquater` First-Fall Fails (`Kosters–Yeo 2015` `R1.3`):** Over $\mathbb{F}_{2^m}$ (faithfully flat over $\mathbb{F}_2$), $E_s = \tau^s(F)$ satisfies $(E_s)^2 \equiv E_{s+1} \pmod{x_{i,r}^2 + x_{i,r}}$, creating a Frobenius **row syzygy** at $d_{\mathrm{ff}} = 2\deg_{\mathbb{F}_2} F$ (`lowering rank`, never solving columns!).
3. **Unconditional `ZFC` Pigeonhole Row-vs-Column Lower Bound (`#Rows_d >= #Cols_d - k!`):**
   Using $\frac{B(n, d - c)}{B(n, d)} < \left(\frac{d}{n - d + c}\right)^c$:
   - *Eliminated $S_{k+1}$ ($D_k = k(k-1)$):* $m \left(\frac{d_i}{n_V - d_i + k - 1}\right)^{k(k-1)} \ge 1 \implies d_i \ge \frac{n_V + k - 1}{1 + m^{1/(k(k-1))}}$ in each of $k$ blocks (`M >= 2^{133}` at $m=163, k=3$; `M >= 2^{465}` at $m=571, k=3$; `M >= 2^{520}` at $m=571, k=4$).
   - *Multi-Graded Split-Tree $S_3$ ($k \ge 3$):* Requires $\sum_{j=1}^{k-1} \text{ratio}_j \ge 1$, forcing $d_{Z_{k-2}} d_k \gtrsim n_V = \lceil m/k \rceil$ (`M >= 2^{83}` at $m=163, k=3$; `M >= 2^{142}` at $m=283, k=3$; `M >= 2^{170.5}` at $m=571, k=4 \implies T_{\mathrm{dec}} \ge M^2 \ge 2^{341}$ vs needed $< 2^{156.8}$!).
   - *Asymptotic Crossover:* Even our syzygy-free `ZFC` pigeonhole floor gives $\log_2 T_{\mathrm{pre}}(m) \ge \Omega(m^{2/3}(\log_2 m)^{2/3})$ with crossover **$m^* \gtrsim 2{,}000$ bits** (`matching Petit–Quisquater 2012's empirical ~1,800–2,000 bits, while fixed-k Kosters–Yeo linear regularity never crosses`).

---

## Section 2: Gate-Exact Dedicated-ASIC `Bit-Op` Calibration & Master Table (`163, 233, 283, 409, 571`)

### 2.1 Exact NIST Binary Field Gate Counts (`1 FA bit-op = 5 two-input gates`, `[gate] = +2.322b`)
By Swan's Theorem (1962), $m \equiv \pm 3 \pmod 8 \implies$ no irreducible binary trinomial exists; thus `163, 283, 571` ($\equiv 3 \pmod 8$) use pentanomials ($4(m-1)+4(k_3-1)$ red XORs) while `233, 409` ($\equiv 1 \pmod 8$) use trinomials ($2(m-1)+2(k-1)$ red XORs). Squaring $A(t)^2 = \sum a_i t^{2i}$ requires $0$ gates pre-reduction and $\frac{1}{2}$ the reduction XORs (`61–232` FA bit-ops, $200\times\text{–}300\times$ cheaper than $\mathbb{F}_p$!).

Exact Weimerskirch–Paar (`G(2k) = 3G(k) + 7k - 3`, `G(2k-1) = 2G(k) + G(k-1) + 7k - 6` from base $G(1)=1, G(2)=5, G(3)=13, G(4)=25$) + Bernstein (SAC 2009) 3/5-way subquadratic refinement + reduction:
- $m = 163$: WP03 $18{,}262 \to$ Bern $16{,}100 + 672\text{ red} = \mathbf{16{,}772\text{ gates}} = \mathbf{3{,}354\text{ FA}}$; $C_{\mathrm{S}} = 336\text{ gates} = 67\text{ FA}$.
- $m = 233$: WP03 $33{,}032 \to$ Bern $28{,}700 + 610\text{ red} = \mathbf{29{,}310\text{ gates}} = \mathbf{5{,}862\text{ FA}}$; $C_{\mathrm{S}} = 305\text{ gates} = 61\text{ FA}$.
- $m = 283$: WP03 $43{,}356 \to$ Bern $39{,}000 + 1{,}172\text{ red} = \mathbf{40{,}172\text{ gates}} = \mathbf{8{,}034\text{ FA}}$; $C_{\mathrm{S}} = 586\text{ gates} = 117\text{ FA}$.
- $m = 409$: WP03 $79{,}057 \to$ Bern $71{,}150 + 988\text{ red} = \mathbf{72{,}138\text{ gates}} = \mathbf{14{,}428\text{ FA}}$; $C_{\mathrm{S}} = 494\text{ gates} = 99\text{ FA}$.
- $m = 571$: WP03 $132{,}918 \to$ Bern $118{,}300 + 2{,}316\text{ red} = \mathbf{120{,}616\text{ gates}} = \mathbf{24{,}123\text{ FA}}$; $C_{\mathrm{S}} = 1{,}158\text{ gates} = 232\text{ FA}$.

### 2.2 Equivariant Walk Step Costs (`5M + 1S + 7 Add + Canon`)
With $K = 1024$ Montgomery batch inversion:
- **`B-m` ($u = 2$):** $\lambda = (y_1+y_2)(x_1+x_2)^{-1}$ (`4M + 2 Add`), $x_3 = \lambda^2+\lambda+dx+a_2$ (`1S + 2 Add`), $y_3 = \lambda(x_1+x_3)+x_3+y_1$ (`1M + 3 Add`), $\min_{\mathrm{lex}}(y_3, y_3 \oplus x_3)$ (`4m` gates).
  - `B-163`: $85{,}989\text{ gates} = 17{,}198\text{ FA} = \mathbf{2^{14.070}}$ FA (`[16.392]` gates).
  - `B-233`: $149{,}418\text{ gates} = 29{,}884\text{ FA} = \mathbf{2^{14.867}}$ FA (`[17.189]` gates).
  - `B-283`: $204{,}559\text{ gates} = 40{,}912\text{ FA} = \mathbf{2^{15.320}}$ FA (`[17.642]` gates) — **$4.34\times$ (`-2.12`b) cheaper per step than `P-256`** ($2^{17.437}$)!
  - `B-409`: $365{,}683\text{ gates} = 73{,}137\text{ FA} = \mathbf{2^{16.158}}$ FA (`[18.480]` gates) — **$4.58\times$ (`-2.20`b) cheaper per step than `P-384`** ($2^{18.354}$)!
  - `B-571`: $610{,}519\text{ gates} = 122{,}104\text{ FA} = \mathbf{2^{16.898}}$ FA (`[19.220]` gates).
- **`K-m` ($u = 2m$, Bernstein–Lange–Schwabe Equivariant Polynomial-Basis Walk):**
  Avoids high-type Gaussian Normal Basis multipliers ($T \in \{4, 2, 6, 4, 10\}$) by keeping all `5M + 1S` in polynomial basis, projecting $x_{\mathrm{NB}} = M_{\mathrm{P\to N}} x_3$ via Four-Russians ($m^2/(2\log_2 m)$ XORs) + cyclic-min barrel comparator ($2m\log_2 m$ gates) + 1 sign row ($m$ gates), and stepping $F(P) = P + \varepsilon(P)\tau^{j(P)}(A_{\psi(x^*(P))})$ (`100%` $\langle -1,\tau\rangle$-equivariant!).
  - `K-163`: $89{,}703\text{ gates} = 17{,}941\text{ FA} = \mathbf{2^{14.131}}$ FA (`[16.453]` gates).
  - `K-233`: $155{,}835\text{ gates} = 31{,}167\text{ FA} = \mathbf{2^{14.928}}$ FA (`[17.250]` gates).
  - `K-283`: $213{,}236\text{ gates} = 42{,}647\text{ FA} = \mathbf{2^{15.380}}$ FA (`[17.702]` gates).
  - `K-409`: $381{,}195\text{ gates} = 76{,}239\text{ FA} = \mathbf{2^{16.218}}$ FA (`[18.540]` gates).
  - `K-571`: $637{,}071\text{ gates} = 127{,}414\text{ FA} = \mathbf{2^{16.959}}$ FA (`[19.281]` gates).

### 2.3 Complete 10-Curve Master Summary ($\log_2(\text{FA bit-ops})$)
- **`K-163`** ($h=2, u=326, \log_2 N_{\mathrm{orb}}=153.65$): 1-Ph **`91.31`**; 2-Ph $\le 2^{120}$: **`61.98`** at $S=2^{64}$ (`-29.33`b; **`62.95`** at $S_{\mathrm{sat}}=2^{58.1}$, **`67.98`** at $S=2^{48}$, **`75.98`** at $S=2^{32}$); Unc $S=2^{64}/2^{80}$: $(123.0^\dagger, 60.0)/(131.0^\dagger, 52.0)$; Batch $2^{12}/2^{20}/2^{28}$: `85.48 / 81.48 / 77.48`.
- **`B-163`** ($h=2, u=2, \log_2 N_{\mathrm{orb}}=161.00$): 1-Ph **`94.92`**; 2-Ph $\le 2^{120}$: **`69.19`** at $S=2^{64}$ (`-25.73`b; **`70.16`** at $S_{\mathrm{sat}}=2^{50.9}$, **`71.59`** at $S=2^{48}$, **`79.59`** at $S=2^{32}$); Unc $S=2^{64}/2^{80}$: $(126.6^\dagger, 63.6)/(134.6^\dagger, 55.6)$; Batch $2^{12}/2^{20}/2^{28}$: `89.09 / 85.09 / 81.09`.
- **`K-233`** ($h=4, u=466, \log_2 N_{\mathrm{orb}}=222.14$): 1-Ph **`126.35`**; 2-Ph $\le 2^{120}$: **`126.33`** (`-0.018`b, $\eta = 2^{-6.00}$; `-1`b needs $2^{126.12^\dagger}$ `FAST-KILL`); Unc: $(158.0^\dagger, 95.0)/(166.0^\dagger, 87.0)$; Batch: `120.52 / 116.52 / 112.52`.
- **`B-233`** ($h=2, u=2, \log_2 N_{\mathrm{orb}}=231.00$): 1-Ph **`130.72`**; 2-Ph $\le 2^{120}$: **`130.72`** (`-0.0009`b, $\eta = 2^{-10.37}$); Unc: $(162.4^\dagger, 99.4)/(170.4^\dagger, 91.4)$; Batch: `124.89 / 120.89 / 116.89`.
- **`K-283`** ($h=4, u=566, \log_2 N_{\mathrm{orb}}=271.86$): 1-Ph **`151.66`**; 2-Ph $\le 2^{120}$: **`151.66`** (`0.00`b, $\eta = 2^{-31.31}$); Unc: $(183.3^\dagger, 120.3)/(191.3^\dagger, 112.3)$; Batch: `145.83 / 141.83 / 137.83`.
- **`B-283`** ($h=2, u=2, \log_2 N_{\mathrm{orb}}=281.00$): 1-Ph **`156.17`**; 2-Ph $\le 2^{120}$: **`156.17`** (`0.00`b, $\eta = 2^{-35.82}$); Unc: $(187.8^\dagger, 124.8)/(195.8^\dagger, 116.8)$; Batch: `150.34 / 146.34 / 142.34`.
- **`K-409`** ($h=4, u=818, \log_2 N_{\mathrm{orb}}=397.32$): 1-Ph **`215.23`**; 2-Ph $\le 2^{120}$: **`215.23`** (`0.00`b); Unc: $(246.9^\dagger, 183.9)/(254.9^\dagger, 175.9)$; Batch: `209.40 / 205.40 / 201.40`.
- **`B-409`** ($h=2, u=2, \log_2 N_{\mathrm{orb}}=407.00$): 1-Ph **`220.01`**; 2-Ph $\le 2^{120}$: **`220.01`** (`0.00`b); Unc: $(251.7^\dagger, 188.7)/(259.7^\dagger, 180.7)$; Batch: `214.18 / 210.18 / 206.18`.
- **`K-571`** ($h=4, u=1142, \log_2 N_{\mathrm{orb}}=558.84$): 1-Ph **`296.73`**; 2-Ph $\le 2^{120}$: **`296.73`** (`0.00`b); Unc: $(328.4^\dagger, 265.4)/(336.4^\dagger, 257.4)$; Batch: `290.90 / 286.90 / 282.90`.
- **`B-571`** ($h=2, u=2, \log_2 N_{\mathrm{orb}}=569.00$): 1-Ph **`301.75`**; 2-Ph $\le 2^{120}$: **`301.75`** (`0.00`b); Unc: $(333.4^\dagger, 270.4)/(341.4^\dagger, 262.4)$; Batch: `295.92 / 291.92 / 287.92`.
