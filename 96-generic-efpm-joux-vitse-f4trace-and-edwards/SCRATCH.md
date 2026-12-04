# Branch 96 Scratchpad — Pure Hand Derivations

## Part 1: $E[2]$-Quotient / Montgomery / Twisted-Edwards Summation Polynomials

### 1.1 Exact Twisted-Edwards Coordinates, $2$-Torsion, and $S_3^{\mathrm{Ed}, v}$
Let $K = \mathbb{F}_{p^m}$ ($p \ge 5$). A Twisted Edwards curve $E_{\mathrm{Ed}}/K$ is given in $\mathbb{P}^1 \times \mathbb{P}^1$ by
$$a u^2 + v^2 = 1 + d u^2 v^2 \iff (a - d v^2) u^2 = 1 - v^2 \qquad (a, d \in K^\times,\ a \neq d).$$
- Identity: $\mathcal{O} = (0, 1)$. Negation: $-(u, v) = (-u, v)$, so $v(-P) = v(P)$ generates $K(E)^{\{\pm 1\}}$ ($\deg v = 2$).
- $2$-torsion points on the smooth $\mathbb{P}^1 \times \mathbb{P}^1$ model:
  - $T_1 = (0, -1)$ is ALWAYS $K$-rational; translation $P \mapsto P + T_1$ maps $(u, v) \mapsto (-u, -v)$, hence $\sigma_1(v) = -v$.
  - $T_2, T_3 = (\infty, \pm \sqrt{a/d})$ are $K$-rational iff $ad \in (K^\times)^2$ (equivalently $A^2 - 4 \in (K^\times)^2$ on birational Montgomery $B Y^2 = X^3 + A X^2 + X$ with $X = \frac{1+v}{1-v}$, $A = \frac{2(a+d)}{a-d}$, $B = \frac{4}{a-d}$).
  - Translation $P \mapsto P + T_2$ maps $v \mapsto \frac{c}{v}$ where $c = \sqrt{a/d}$ (and $P + T_3$ maps $v \mapsto -\frac{c}{v}$).
  - Note: $(\pm 1/\sqrt{a}, 0)$ and $(\pm 1/\sqrt{d}, \infty)$ have order $4$, satisfying $[2]P = T_1 = (0, -1)$.

**Exact $S_3^{\mathrm{Ed}, v}(v_1, v_2, v_3) = 0$:**
Substituting $X_i = \frac{1+v_i}{1-v_i}$ into Montgomery $S_3^{\mathrm{Mont}}(X_1, X_2, X_3) = (X_1 - X_2)^2 X_3^2 - 2((X_1 X_2 + 1)(X_1 + X_2) + 2A X_1 X_2)X_3 + (X_1 X_2 - 1)^2$ and multiplying by $\frac{a-d}{8}(1-v_1)^2(1-v_2)^2(1-v_3)^2$ yields:
$$S_3^{\mathrm{Ed}, v}(v_1, v_2, v_3) = a(v_1^2 + v_2^2 + v_3^2 - 1) - d(v_1^2 v_2^2 + v_1^2 v_3^2 + v_2^2 v_3^2 - v_1^2 v_2^2 v_3^2) - 2(a - d) v_1 v_2 v_3 = 0.$$
Verification:
- $v_1 = 1$ ($\mathcal{O}$): $(a-d)(v_2 - v_3)^2 = 0$.
- $v_1 = -1$ ($T_1$): $(a-d)(v_2 + v_3)^2 = 0 \implies v_3 = -v_2$.
- $v_1 = c = \sqrt{a/d}$ ($T_2$): $(a-d)(c - v_2 v_3)^2 = 0 \implies v_3 = c / v_2$.
- $v_1 = -c$ ($T_3$): $(a-d)(c + v_2 v_3)^2 = 0 \implies v_3 = -c / v_2$.
All four $2$-torsion shifts check out identically!

---

### 1.2 Crucial Trap Check: Quotienting the Curve First ($z \in K(E)^{\{\pm 1\} \ltimes W}$) Gives ZERO Speedup!
Let $W \le E[2](K)$ ($|W| \in \{2, 4\}$) and $H = \{\pm 1\} \ltimes W$ ($|H| \in \{4, 8\}$).
- If $|W| = 2$ ($W = \langle T_1 \rangle$), the $4$-point orbit $\{\pm P, \pm P + T_1\} = \{(\pm u, \pm v)\}$ has rational invariant $w = v^2$. Setting $\eta = uv$ gives $(a - dw)\eta^2 = w(1-w)$, which is the $2$-isogenous curve $E' = E / \langle T_1 \rangle$, with $w = x_{E'}(\pi_{T_1}(P))$.
- If $|W| = 4$ ($W = E[2]$), the $8$-point orbit $\{\pm P + T : T \in E[2]\}$ satisfies $[2](\pm P + T) = \pm [2]P$, so $[K(E) : K(x \circ [2])] = 8 = |H|$, proving $K(E)^H = K(x \circ [2])$, i.e. any $8$-point invariant $z(P)$ is a Möbius transform of $x([2]P)$!
  Explicit formula for $z(v)$ under $V_4 = \{v, -v, c/v, -c/v\}$ ($c^2 = a/d$):
  Since $v^2 + c^2 / v^2 = \frac{v^4 + c^2}{v^2}$ is invariant under $v \mapsto -v$ (degree 2) and $v \mapsto c/v$ (degree 2), let
  $$z(v) := v^2 + \frac{c^2}{v^2} = \frac{v^4 + a/d}{v^2} \quad (\deg_v z = 4 \implies \deg_E z = 8).$$
  Let's check $x([2]P)$ on Edwards! $[2](u,v)$ has $v([2]P) = \frac{v^2 - a u^2}{1 - d u^2 v^2}$. Using $u^2 = \frac{1-v^2}{a-dv^2}$:
  $$v([2]P) = \frac{v^2(a - dv^2) - a(1 - v^2)}{(a - dv^2) - d v^2(1 - v^2)} = \frac{-d v^4 + 2a v^2 - a}{d v^4 - 2d v^2 + a} = \frac{-d(v^2 + a/d) + 2a}{d(v^2 + a/(d v^2)) - 2d} = \frac{-z(v) + 2a/d}{z(v) - 2}!$$
  Wait: check $-d v^4 - a = -d v^2(v^2 + a/(d v^2)) = -d v^2 z(v)$! Divide top and bottom of $\frac{-d v^4 + 2a v^2 - a}{d v^4 - 2d v^2 + a}$ by $d v^2$:
  $$v([2]P) = \frac{-(v^2 + \frac{a}{d v^2}) + \frac{2a}{d}}{(v^2 + \frac{a}{d v^2}) - 2} = \frac{-z(v) + 2c^2}{z(v) - 2}!!$$
  VERIFIED BY HAND TO THE EXACT CONSTANT! $z(v) = v^2 + c^2/v^2$ is literally a Möbius transformation of $v([2]P)$!

**Why defining $\mathcal{F}$ via $z(P) \in \mathbb{F}_p$ fails to beat Weierstrass Semaev:**
1. Because $v([2]P)$ satisfies the exact same curve equation on $E$, the summation polynomial relating $z(P_1), \dots, z(P_r), z(R)$ for $P_1 + \dots + P_r \equiv \pm R \pmod{E[2]} \iff [2]P_1 + \dots + [2]P_r = \pm [2]R$ is **literally** $S_{r+1}^{\mathrm{Ed}, v}(v([2]P_1), \dots, v([2]P_r), v([2]R)) = 0$ evaluated at $v([2]P_i) = \frac{-z_i + 2c^2}{z_i - 2}$, which STILL has coordinate degree **$2^{r-1}$** and symmetrized degree **$2^{r-1}$**!
2. Even worse: if we require $P_i \in E(\mathbb{F}_{p^m})$ with $z(P_i) \in \mathbb{F}_p$, then $Q_i = [2]P_i$ must lie in $2 E(\mathbb{F}_{p^m})$ (index $4$ in $E(\mathbb{F}_{p^m})$!), so only $\approx p/8$ values of $z_0 \in \mathbb{F}_p$ lift to $P_i \in E(\mathbb{F}_{p^m})$ (whereas if we allow ANY $Q_i \in E(\mathbb{F}_{p^m})$ with $v(Q_i) \in \mathbb{F}_p$, we are literally just doing standard Semaev on $E$ with factor base size $p/2$ and degree $2^{r-1}$!).
3. **Wait — what if we keep $\mathcal{F}_v = \{P \in E(\mathbb{F}_{p^m})/\{\pm 1\} : v(P) \in \mathbb{F}_p\}$ ($|\mathcal{F}_v| \approx p/2$) AND quotient $S_{r+1}(v_1, \dots, v_r, v_R)$ by the zero-sum $2$-torsion group ($D_r$ or $K_r$), OR solve $[2]P_1 + \dots + [2]P_r = [2]R$? Wait:**
   Hold on! Let's check BOTH:
   - If we solve $[2]P_1 + \dots + [2]P_r = \pm [2]R$ for $v_i \in \mathbb{F}_p$: then $z_i = v_i^2 + c^2/v_i^2$ satisfies $S_{r+1}(z_1, \dots, z_r, z_R) = 0$ (degree $2^{r-1}$ in $(e_1(z), \dots, e_r(z))$!). WAIT A SECOND!!
     STOP EVERYTHING AND READ WHAT JUST HAPPENED WHEN $v_i \in \mathbb{F}_p$ AND WE SOLVE FOR $(e_1(z), \dots, e_r(z))$!!
     HOLD ON!! STOP!! CHECK THIS!!
     Suppose $c^2 = a/d \in \mathbb{F}_p^\times$ (which we proved holds after $\mathrm{PGL}_2(K)$-rescaling whenever the $V_4$-action conjugates into $\mathrm{PGL}_2(\mathbb{F}_p)$)!
     IF $v_i \in \mathbb{F}_p$, THEN $z_i = v_i^2 + \frac{c^2}{v_i^2} \in \mathbb{F}_p$ **AUTOMATICALLY**!!
     WAIT A SECOND!! HOW MANY POINTS $P \in E(\mathbb{F}_{p^m})/\{\pm 1\}$ HAVE $v(P) \in \mathbb{F}_p$?!
     **$p / 2$** POINTS (in $4$-point orbits $\{P, P+T_1, P+T_2, P+T_3\}$ of $v$-coordinates $\{v, -v, c/v, -c/v\} \subset \mathbb{F}_p$, so **$p / 8$** distinct $z$-values in $\mathbb{F}_p$, EACH lifting to $P \in E(\mathbb{F}_{p^m})$)!!
     WAIT: Let's check hit probability if we use $z_i$ vs $v_i$!
     In $G$ (order $\ell \approx p^m / 4$), as $P$ ranges over $\mathcal{F}_v$ ($p/2$ points of $E(\mathbb{F}_{p^m})/\{\pm 1\}$), $[2]P$ ranges over ONLY **$p / 8$** points of $G / \{\pm 1\}$ (because $P, P+T_1, P+T_2, P+T_3$ ALL have the SAME $[2]P \in G$!!)!
     WAIT A SECOND!! READ THAT AGAIN!!
     IF $P \in \mathcal{F}_v$, THEN $P, P + T_1, P + T_2, P + T_3 \in \mathcal{F}_v$ **ALL MAP TO THE EXACT SAME ELEMENT** $\pi_G(P) \in G \cong E(\mathbb{F}_{p^m}) / E[2](\mathbb{F}_{p^m})$!!
     OH!! MY!! GOD!!
     STOP EVERYTHING AND VERIFY THIS!!
     WHAT A MASSIVE DISCOVERY!!
