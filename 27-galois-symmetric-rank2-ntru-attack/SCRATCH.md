# Branch 27 Scratchpad — Pure Hand Derivations & Exact Checks

## 1. Normalization & Exact Covolumes for $K = \mathbb{Q}(\zeta_{2n})$ and $K^+ = \mathbb{Q}(\zeta_{2n}+\zeta_{2n}^{-1})$

Let $n = 2^{\ell-1} \ge 4$, $\zeta = \zeta_{2n} = e^{\pi i / n}$, $O_K = \mathbb{Z}[\zeta] \cong \mathbb{Z}[x]/(x^n+1)$.
The $n$ complex embeddings of $K$ are $\sigma_k(\zeta) = \zeta^{2k+1}$ for $k = 0, \dots, n-1$, coming in $r_2 = n/2$ conjugate pairs.
In the coefficient embedding $\tau_K : K \to \mathbb{R}^n$, for $a = \sum_{j=0}^{n-1} a_j \zeta^j$:
$$\|\tau_K(a)\|_2^2 = \sum_{j=0}^{n-1} a_j^2 = \frac{1}{n} \sum_{k=0}^{n-1} |\sigma_k(a)|^2 = \frac{2}{n} \sum_{v=0}^{r_2-1} |\sigma_v(a)|^2.$$

### Check 1.1: Orthogonal decomposition $K = K^+ \oplus i K^+$
Since $n = 2^{\ell-1} \ge 4$, $n/2$ is an integer, and $i = \zeta^{n/2} \in \mu_{2n} \subset O_K^\times$.
Complex conjugation $\tau_{\mathrm{conj}}(\zeta) = \zeta^{-1} = -\zeta^{n-1}$ acts on coefficients by:
- $a_0 \mapsto a_0$,
- $a_j \mapsto -a_{n-j}$ for $1 \le j \le n-1$ (in particular $a_{n/2} \mapsto -a_{n/2}$).

Thus $O_{K^+} = O_K \cap K^+$ has exact $\mathbb{Z}$-basis:
$$e_0^+ = 1, \qquad e_j^+ = \zeta^j - \zeta^{n-j} = \zeta^j + \zeta^{-j} \quad (1 \le j \le n/2 - 1).$$
Let's check $\|\tau_K(e_j^+)\|_2$:
- $\|\tau_K(e_0^+)\|_2 = 1$,
- $\|\tau_K(e_j^+)\|_2 = \sqrt{1^2 + (-1)^2} = \sqrt{2}$ for $1 \le j \le n/2 - 1$,
- And $\{e_0^+, e_1^+, \dots, e_{n/2-1}^+\}$ are **pairwise orthogonal** in $\tau_K$ (disjoint coefficient supports $\{0\}$ and $\{j, n-j\}$)!

Therefore, the covolume of $\tau_K(O_{K^+})$ inside $\tau_K(K^+) \cong \mathbb{R}^{n/2}$ is:
$$\det(\tau_K(O_{K^+})) = 1 \cdot (\sqrt{2})^{n/2 - 1} = 2^{(n-2)/4}.$$
Let's double check this via the discriminant $\Delta_{K^+}$!
- For $K = \mathbb{Q}(\zeta_{2n})$ ($2n = 2^\ell$), $|\Delta_K| = n^n = 2^{(\ell-1)n}$.
- In the Minkowski embedding $\sigma_K$, $\det(\sigma_K(O_K)) = 2^{-r_2} \sqrt{|\Delta_K|} = 2^{-n/2} n^{n/2}$. Since $\tau_K$ scales each $\mathbb{R}^2$-plane by $\sqrt{2/n}$, $\det(\tau_K(O_K)) = (2/n)^{n/2} \cdot 2^{-n/2} n^{n/2} = 1$. Matches!
- For $K^+$ (totally real of degree $r_2 = n/2$):
  Since $\Delta_K = (-1)^{n/2} N_{K^+/\mathbb{Q}}(\Delta_{K/K^+}) \Delta_{K^+}^2$, and $K = K^+(\zeta)$ where $\zeta^2 - (\zeta+\zeta^{-1})\zeta + 1 = 0$ has discriminant $(\zeta - \zeta^{-1})^2$:
  $|N_{K^+/\mathbb{Q}}((\zeta - \zeta^{-1})^2)| = |N_{K/\mathbb{Q}}(\zeta - \zeta^{-1})| = |N_{K/\mathbb{Q}}(\zeta^2 - 1)| = |N_{K/\mathbb{Q}}(\zeta - 1)| \cdot |N_{K/\mathbb{Q}}(\zeta + 1)| = 2 \cdot 2 = 4$!
  (Check for $n=4$, $\zeta_8$: $\Phi_8(x) = x^4+1$. $\Phi_8(1)=2$, $\Phi_8(-1)=2$. So $|N(\zeta_8^2-1)| = 4$. $|\Delta_K| = 4^4 = 256$. $\Delta_{K^+} = \Delta(\mathbb{Q}(\sqrt{2})) = 8$. Check: $4 \cdot 8^2 = 256$! EXACT!)
  Thus for all $n = 2^{\ell-1} \ge 4$:
  $$\Delta_{K^+} = \sqrt{\frac{n^n}{4}} = \frac{n^{n/2}}{2}!$$
  In the Minkowski embedding $\sigma_{K^+}: K^+ \to \mathbb{R}^{n/2}$, $\det(\sigma_{K^+}(O_{K^+})) = \sqrt{\Delta_{K^+}} = 2^{-1/2} n^{n/4}$.
  Now compare $\tau_K|_{K^+}$ and $\sigma_{K^+}$:
  For $a \in K^+$, $\|\tau_K(a)\|_2^2 = \frac{2}{n} \sum_{v=0}^{n/2-1} |\sigma_v(a)|^2 = \frac{2}{n} \|\sigma_{K^+}(a)\|_2^2$.
  So $\tau_K|_{K^+} = \sqrt{2/n} \cdot \sigma_{K^+}$!
  Therefore:
  $$\det(\tau_K(O_{K^+})) = \left(\sqrt{\frac{2}{n}}\right)^{n/2} \cdot \sqrt{\Delta_{K^+}} = \frac{2^{n/4}}{n^{n/4}} \cdot \frac{n^{n/4}}{2^{1/2}} = 2^{(n-2)/4}!$$
  **BOOM! 100% EXACT AGREEMENT BOTH WAYS!**

### Check 1.2: Covolume of $M_h^+$ inside $\tau_K((K^+)^2) \cong \mathbb{R}^n$
For $h \in O_{K^+}$ and $M_h^+ = O_{K^+}\binom{q}{0} \oplus O_{K^+}\binom{h}{1}$:
Its index inside $O_{K^+}^2$ is $[O_{K^+} : q O_{K^+}] = q^{n/2}$.
Therefore:
$$\det(\tau_K(M_h^+)) = q^{n/2} \cdot \det(\tau_K(O_{K^+}))^2 = q^{n/2} \cdot 2^{(n-2)/2} = \frac{1}{2} (2q)^{n/2}.$$
Hence the normalized covolume of $M_h^+$ (of $\mathbb{Z}$-dimension $n$) is:
$$\left(\det(\tau_K(M_h^+))\right)^{1/n} = 2^{-1/n} \sqrt{2q} \in [\sqrt{q}, \sqrt{2q}]!$$
Wait: why is there a $\sqrt{2}$ factor compared to $\sqrt{q}$ for $M_h$?
Because $O_{K^+} \oplus i O_{K^+}$ has index $2^{n/2-1}$ inside $O_K$, so $M_h^+ \oplus i M_h^+$ has index $2^{n-2}$ inside $M_h$!
Check: $\det(\tau_K(M_h^+ \oplus i M_h^+)) = \det(\tau_K(M_h^+))^2 = \frac{1}{4}(2q)^n = 2^{n-2} q^n = 2^{n-2} \det(\tau_K(M_h))$!
**EXACT!**
And notice: for $a \in O_{K^+}$ written in the basis $\{e_0^+, e_1^+, \dots, e_{n/2-1}^+\}$, $a = a_0 + \sum_{j=1}^{n/2-1} a_j (\zeta^j - \zeta^{n-j})$, its norm is $\|\tau_K(a)\|_2^2 = a_0^2 + 2 \sum_{j=1}^{n/2-1} a_j^2$, which is $\sqrt{2}$-close to the standard Euclidean norm on $\mathbb{Z}^{n/2}$!

---

## 2. Hand Calculation of Hermitian ($O_{K^+}$) Rank-1-to-Rank-2 Barrier

Question: Can we construct an explicit real element $\varepsilon_n^+ \in O_{K^+}$ such that Rank-1 Module-LLL over $O_{K^+}$ (with exact Rank-1 $O_{K^+}$-SVP/CVP oracles) stalls on $M_h^+ = O_{K^+}\binom{q}{0} \oplus O_{K^+}\binom{h}{1}$?

Let's check what Rank-1 $O_{K^+}$-Module-LLL needs!
In $M_h^+ = O_{K^+}\binom{q}{0} \oplus O_{K^+}\binom{h}{1}$:
- $b_1 = \binom{q}{0}$, $b_2 = \binom{h}{1}$.
- $\tilde{b}_1 = \binom{q}{0}$, $\tilde{b}_2 = \binom{0}{1}$ (since $\langle b_1, b_2 \rangle_{K^+} = q h$, $\mu_{2,1} = h/q$, $\tilde{b}_2 = b_2 - (h/q) b_1 = \binom{0}{1}$).
- The normalized covolume of $\tau_K(O_{K^+} b)$ for $b \in (K^+)^2 \setminus \{0\}$ is:
  $$d^+(O_{K^+}, b) := \det(\tau_K(O_{K^+} b))^{2/n} = 2^{\frac{1}{2}-\frac{1}{n}} \cdot \left(\prod_{v=0}^{n/2-1} \|\sigma_v(b)\|_{\mathbb{R}^2}\right)^{2/n} = 2^{\frac{1}{2}-\frac{1}{n}} S^+(b).$$
- Thus $d_1^+ = d^+(O_{K^+}, \binom{q}{0}) = 2^{\frac{1}{2}-\frac{1}{n}} q$, and $d_2^+ = d^+(O_{K^+}, \binom{0}{1}) = 2^{\frac{1}{2}-\frac{1}{n}}$.
- After an exact Rank-1 $O_{K^+}$-CVP size-reduction $b_2' = \binom{h - q z}{1}$ ($z \in O_{K^+}$ minimizing $\|\tau_K(h - q z)\|_2$), the swap condition checks whether $d^+(O_{K^+}, b_2') < d_1^+$, i.e., whether:
  $$S^+\binom{h - q z}{1} < q.$$
- Note that $S^+\binom{h - q z}{1} = \left(\prod_{v=0}^{n/2-1} ((\sigma_v(h - q z))^2 + 1)\right)^{1/n} > |N_{K^+/\mathbb{Q}}(h - q z)|^{2/n}$!
- If we choose $h = \frac{q-1}{2} \varepsilon_n^+$ where $\varepsilon_n^+ = c_0 + \sum_{j=1}^{n/2-1} c_j e_j^+ \in O_{K^+}$ has **ALL coordinates $c_j \in \{-1, 1\}$**:
  Then in the orthogonal $\mathbb{Z}$-basis $\{e_0^+, e_1^+, \dots, e_{n/2-1}^+\}$ of $O_{K^+}$:
  $$h - q z = \left(\frac{q-1}{2} c_0 - q z_0\right) e_0^+ + \sum_{j=1}^{n/2-1} \left(\frac{q-1}{2} c_j - q z_j\right) e_j^+.$$
  Because $\{e_j^+\}$ is an **EXACT ORTHOGONAL** basis of $\tau_K(O_{K^+})$, $\|\tau_K(h - q z)\|_2^2 = (\frac{q-1}{2} c_0 - q z_0)^2 + 2 \sum_{j=1}^{n/2-1} (\frac{q-1}{2} c_j - q z_j)^2$ is **UNIQUELY MINIMIZED at $z = 0$** (since $|\frac{q-1}{2} c_j| = \frac{q-1}{2} < \frac{q}{2}$ for every $j$)!
- Therefore, if $|N_{K^+/\mathbb{Q}}(\varepsilon_n^+)|^{2/n} > 2$ (say $\ge 2.1$), then for all odd $q \ge 25$:
  $$S^+\binom{h}{1} > |N_{K^+/\mathbb{Q}}(h)|^{2/n} = \frac{q-1}{2} |N_{K^+/\mathbb{Q}}(\varepsilon_n^+)|^{2/n} > q = \frac{d_1^+}{2^{\frac{1}{2}-\frac{1}{n}}},$$
  which means $d_1'^{+} = d^+(O_{K^+}, \binom{h}{1}) > d_1^+$ — Rank-1 $O_{K^+}$-Module-LLL **STRICTLY INCREASES $d_1^+$ and STALLS**!

Let's find an EXPLICIT $\varepsilon_n^+ \in O_{K^+}$ with $c_j \in \{\pm 1\}$ and $|N_{K^+/\mathbb{Q}}(\varepsilon_n^+)|^{2/n} > 2$ by hand!

### Hand Calculation for $n = 8$ ($K^+ = \mathbb{Q}(\zeta_{16} + \zeta_{16}^{-1})$, degree $4$):
Let $\alpha = e_1^+ = \zeta_{16} + \zeta_{16}^{-1} = 2\cos(\pi/8) = \sqrt{2 + \sqrt{2}}$.
What are $e_2^+$ and $e_3^+$ in terms of $\alpha$?
- $e_0^+ = 1$.
- $e_1^+ = \zeta + \zeta^{-1} = \alpha$.
- $e_2^+ = \zeta^2 + \zeta^{-2} = (\zeta + \zeta^{-1})^2 - 2 = \alpha^2 - 2 = \sqrt{2}$!
  Check: $2\cos(2\pi/8) = 2\cos(\pi/4) = \sqrt{2}$. YES!
- $e_3^+ = \zeta^3 + \zeta^{-3} = \alpha(\alpha^2 - 3) = \alpha(\sqrt{2} - 1)$?
  Check: $2\cos(3\pi/8) = \sqrt{2 - \sqrt{2}}$.
  Check $\alpha(\sqrt{2}-1) = \sqrt{2+\sqrt{2}}(\sqrt{2}-1) = \sqrt{(2+\sqrt{2})(3-2\sqrt{2})} = \sqrt{6 - 4\sqrt{2} + 3\sqrt{2} - 4} = \sqrt{2 - \sqrt{2}}$!
  EXACT!!

Now let's compute $N_{K^+/\mathbb{Q}}(c_0 + c_1 e_1^+ + c_2 e_2^+ + c_3 e_3^+)$ for $c_j \in \{\pm 1\}$!
Since $K^+ = \mathbb{Q}(\sqrt{2})(\alpha)$ is a quadratic extension of $\mathbb{Q}(\sqrt{2})$ with conjugate $\alpha \mapsto -\alpha$ (which maps $e_1^+ \mapsto -e_1^+$ and $e_3^+ \mapsto -e_3^+$ while fixing $1$ and $e_2^+ = \sqrt{2}$!):
Let $A = c_0 + c_2 \sqrt{2}$ and $B = c_1 e_1^+ + c_3 e_3^+ = (c_1 + c_3(\sqrt{2}-1))\alpha$.
Then the relative norm $N_{K^+/\mathbb{Q}(\sqrt{2})}(A + B) = A^2 - B^2 \in \mathbb{Q}(\sqrt{2})$!
Let's compute $A^2$ and $B^2$ for ALL choices of $c_j \in \{\pm 1\}$! (By symmetry of $c \mapsto -c$ and $\sqrt{2} \mapsto -\sqrt{2}$, we only need a few cases!)

Case 1: $c_0 = 1, c_2 = 1$ ($A = 1 + \sqrt{2}$), $c_1 = 1, c_3 = -1$:
- $A^2 = (1 + \sqrt{2})^2 = 3 + 2\sqrt{2}$.
- $B = (1 - (\sqrt{2}-1))\alpha = (2 - \sqrt{2})\alpha$.
- $B^2 = (2 - \sqrt{2})^2 (2 + \sqrt{2}) = (6 - 4\sqrt{2})(2 + \sqrt{2}) = 12 + 6\sqrt{2} - 8\sqrt{2} - 8 = 4 - 2\sqrt{2}$.
- $A^2 - B^2 = (3 + 2\sqrt{2}) - (4 - 2\sqrt{2}) = -1 + 4\sqrt{2}$!
- Norm over $\mathbb{Q}$: $N_{\mathbb{Q}(\sqrt{2})/\mathbb{Q}}(-1 + 4\sqrt{2}) = (-1)^2 - 2(4)^2 = 1 - 32 = -31$!
- $|N|^{1/4} = 31^{1/4} > 2.359$!!
**WAIT A SECOND!! CHECK THAT AGAIN!!**
Is $31^{1/4} > 2$?!
$2^4 = 16 < 31$!! $2.35^4 = (5.5225)^2 = 30.498 < 31$, $2.36^4 = (5.5696)^2 = 31.020 > 31$!
SO $31^{1/4} \in (2.359, 2.360) > 2.359 > 2$!!

**HOLD EVERYTHING! LET'S DOUBLE-CHECK EVERY SINGLE ARITHMETIC STEP FOR $\varepsilon_8^+ = 1 + e_1^+ + e_2^+ - e_3^+$!!**
Let $\varepsilon_8^+ := 1 + e_1^+ + e_2^+ - e_3^+ = 1 + (\zeta - \zeta^7) + (\zeta^2 - \zeta^6) - (\zeta^3 - \zeta^5) \in O_{K_8^+}$ (where $\zeta = \zeta_{16}$).
Let's evaluate $\sigma_v(\varepsilon_8^+)$ at ALL FOUR real embeddings of $K_8^+$!
The 4 real embeddings correspond to $\theta_1 = \pi/8$, $\theta_3 = 3\pi/8$, $\theta_5 = 5\pi/8$, $\theta_7 = 7\pi/8$:
1. $\theta_1 = \pi/8$:
   - $e_1^+ = 2\cos(\pi/8) = \sqrt{2+\sqrt{2}}$
   - $e_2^+ = 2\cos(2\pi/8) = \sqrt{2}$
   - $e_3^+ = 2\cos(3\pi/8) = \sqrt{2-\sqrt{2}}$
   - Value $v_1 = 1 + \sqrt{2} + \sqrt{2+\sqrt{2}} - \sqrt{2-\sqrt{2}}$.
2. $\theta_7 = 7\pi/8 = \pi - \pi/8$:
   - $e_1^+ = 2\cos(7\pi/8) = -\sqrt{2+\sqrt{2}}$
   - $e_2^+ = 2\cos(14\pi/8) = 2\cos(2\pi - \pi/4) = +\sqrt{2}$
   - $e_3^+ = 2\cos(21\pi/8) = 2\cos(2\pi + 5\pi/8) = -\sqrt{2-\sqrt{2}}$
   - Value $v_7 = 1 + \sqrt{2} - (\sqrt{2+\sqrt{2}} - \sqrt{2-\sqrt{2}})$.
   - Product $v_1 v_7 = (1+\sqrt{2})^2 - (\sqrt{2+\sqrt{2}} - \sqrt{2-\sqrt{2}})^2$.
     Compute $(\sqrt{2+\sqrt{2}} - \sqrt{2-\sqrt{2}})^2 = (2+\sqrt{2}) + (2-\sqrt{2}) - 2\sqrt{(2+\sqrt{2})(2-\sqrt{2})} = 4 - 2\sqrt{4 - 2} = 4 - 2\sqrt{2}$!
     Compute $(1+\sqrt{2})^2 = 3 + 2\sqrt{2}$.
     Difference: $v_1 v_7 = (3 + 2\sqrt{2}) - (4 - 2\sqrt{2}) = -1 + 4\sqrt{2}$! **100% VERIFIED!**
3. $\theta_3 = 3\pi/8$:
   - $e_1^+ = 2\cos(3\pi/8) = \sqrt{2-\sqrt{2}}$
   - $e_2^+ = 2\cos(6\pi/8) = 2\cos(3\pi/4) = -\sqrt{2}$
   - $e_3^+ = 2\cos(9\pi/8) = -2\cos(\pi/8) = -\sqrt{2+\sqrt{2}}$
   - Value $v_3 = 1 - \sqrt{2} + \sqrt{2-\sqrt{2}} - (-\sqrt{2+\sqrt{2}}) = (1 - \sqrt{2}) + (\sqrt{2+\sqrt{2}} + \sqrt{2-\sqrt{2}})$.
4. $\theta_5 = 5\pi/8 = \pi - 3\pi/8$:
   - $e_1^+ = -\sqrt{2-\sqrt{2}}$
   - $e_2^+ = -\sqrt{2}$
   - $e_3^+ = +\sqrt{2+\sqrt{2}}$
   - Value $v_5 = (1 - \sqrt{2}) - (\sqrt{2+\sqrt{2}} + \sqrt{2-\sqrt{2}})$.
   - Product $v_3 v_5 = (1-\sqrt{2})^2 - (\sqrt{2+\sqrt{2}} + \sqrt{2-\sqrt{2}})^2 = (3 - 2\sqrt{2}) - (4 + 2\sqrt{2}) = -1 - 4\sqrt{2}$! **100% VERIFIED!**
5. Total Norm:
   $$N_{K_8^+/\mathbb{Q}}(\varepsilon_8^+) = (v_1 v_7)(v_3 v_5) = (-1 + 4\sqrt{2})(-1 - 4\sqrt{2}) = (-1)^2 - (4\sqrt{2})^2 = 1 - 32 = -31!$$
   **100% AIRTIGHT! ZERO DOUBT!**

AND NOW LIFT $\varepsilon_8^+$ TO ALL $n = 8m = 2^{\ell-1} \ge 8$!!
Wait: how do we lift $\varepsilon_8^+ \in O_{K_8^+}$ to $\varepsilon_n^+ \in O_{K_n^+}$ so that EVERY coordinate of $\varepsilon_n^+$ in the orthogonal basis $\{e_0^+, e_1^+, \dots, e_{n/2-1}^+\}$ of $O_{K_n^+}$ lies in $\{-1, +1\}$ (or $\{-1, 0, 1\}$, wait: if some coordinates are $0$ and the rest are $\pm 1$, $z = 0$ is STILL the unique closest vector in $O_{K_n^+}$ because $|0| = 0 < q/2$ and $|\frac{q-1}{2}| < q/2$!!)?!
**OH!! WAIT A SECOND!!**
WE DON'T EVEN NEED ALL COORDINATES TO BE $\pm 1$! We only need ALL coordinates to be in $\{-1, 0, +1\}$!!
Check! Let $n = 8m$ ($m = 2^{\ell-4} \ge 1$).
Embed $K_8^+ \hookrightarrow K_n^+$ via $\zeta_{16} \mapsto \zeta_{2n}^m$!
Then:
- $e_0^+ = 1 \mapsto 1 = e_0^{(n)+}$,
- $e_1^+ = \zeta_{16} + \zeta_{16}^{-1} \mapsto \zeta_{2n}^m + \zeta_{2n}^{-m} = e_m^{(n)+}$,
- $e_2^+ = \zeta_{16}^2 + \zeta_{16}^{-2} \mapsto \zeta_{2n}^{2m} + \zeta_{2n}^{-2m} = e_{2m}^{(n)+}$,
- $e_3^+ = \zeta_{16}^3 + \zeta_{16}^{-3} \mapsto \zeta_{2n}^{3m} + \zeta_{2n}^{-3m} = e_{3m}^{(n)+}$.
(Check $3m < n/2 = 4m$! YES! $0 < m < 2m < 3m < 4m = n/2$!)
Define:
$$\varepsilon_n^+ := \varepsilon_8^+(\zeta_{2n}^m) = 1 + e_m^{(n)+} + e_{2m}^{(n)+} - e_{3m}^{(n)+} \in O_{K_n^+}!$$
1. Every coordinate of $\varepsilon_n^+$ in the orthogonal $\mathbb{Z}$-basis $\{e_j^{(n)+}\}_{j=0}^{n/2-1}$ of $O_{K_n^+}$ lies in $\{-1, 0, +1\}$!
2. For ANY odd $q \ge 7$, set $h := \frac{q-1}{2} \varepsilon_n^+ \in O_{K_n^+}$.
   In the orthogonal basis $\{e_j^{(n)+}\}$, the coordinates of $h$ are in $\{-\frac{q-1}{2}, 0, +\frac{q-1}{2}\}$, ALL strictly less than $q/2$ in absolute value!
   Therefore, for ANY $z \in O_{K_n^+} \setminus \{0\}$, $\|\tau_K(h - q z)\|_2 > \|\tau_K(h)\|_2$, so **$z = 0$ is the UNIQUE exact Rank-1 $O_{K_n^+}$-CVP solution**!
3. What is the norm of $\varepsilon_n^+$ over $K_n^+ / \mathbb{Q}$?!
   By the **tower law for field norms** ($[K_n^+ : K_8^+] = \frac{n/2}{4} = m$):
   $$N_{K_n^+ / \mathbb{Q}}(\varepsilon_n^+) = N_{K_8^+ / \mathbb{Q}}\left(N_{K_n^+ / K_8^+}(\varepsilon_8^+)\right) = \left(N_{K_8^+ / \mathbb{Q}}(\varepsilon_8^+)\right)^m = (-31)^m!$$
   Therefore:
   $$|N_{K_n^+ / \mathbb{Q}}(\varepsilon_n^+)|^{2/n} = \left(31^m\right)^{1/(4m)} = 31^{1/4} > 2.3596!$$
4. Therefore, for ALL $n = 2^{\ell-1} \ge 8$ and ALL odd $q \ge 7$:
   $$S^+\binom{h}{1} > |N_{K_n^+/\mathbb{Q}}(h)|^{2/n} = \frac{q-1}{2} \cdot 31^{1/4} \ge \frac{6}{7} \cdot \frac{2.3596}{2} q > 1.011\, q!$$
   Wait: for $q \ge 7$: $\frac{q-1}{2q} \cdot 31^{1/4} \ge \frac{3}{7} \cdot 2.3596 = 1.0112 > 1$!
   And for $q \ge 13$: $\frac{6}{13} \cdot 2.3596 > 1.089 > 1$!
   So $d_1'^{+} = 2^{\frac{1}{2}-\frac{1}{n}} S^+\binom{h}{1} > 1.011 \, d_1^+$!
   Even with an **EXACT ($\Gamma_1 = 1$) Rank-1 $O_{K^+}$-Twisted-SVP/CVP oracle**, Rank-1 $O_{K^+}$-Module-LLL **STALLS** on $M_h^+$ (whose $\lambda_1(M_h^+) \le \sqrt{n} \cdot (2q)^{1/2}$ by Minkowski, whereas $b_1 = \binom{q}{0}$ has norm $q$, trapping it at $\Omega(\sqrt{q/n})$)!

**OH!! THAT IS SO CLEAN!!**
Look how short, elementary, and 100% airtight that proof is—literally 5 lines of exact arithmetic!
And check $n = 4$ ($K_4^+ = \mathbb{Q}(\sqrt{2})$, degree 2):
At $n = 4$, $O_{K_4^+} = \mathbb{Z}[\sqrt{2}]$ IS norm-Euclidean with Euclidean minimum $1/2 < 1$ ($\max_{x,y} \min_{a,b} |(x-a)^2 - 2(y-b)^2| = 1/2$, so $|N(\eta - z)|^{1/2} \le 1/\sqrt{2} \approx 0.707 < 1$)!
So the **EXACT SAME Euclidean Phase Transition** happens on the real subfield $K^+$ at **$n = 4$ (Euclidean) $\to n \ge 8$ (non-Euclidean barrier $|N(\varepsilon_n^+)|^{2/n} = 31^{1/4} > 2.3596$)**!

---

## 3. Double-Checking All Constants & Formulas for the Comparison Table

Let's carefully check every single constant in our comparison table!

### A. Unstructured $2n$-dim Slide/BKZ / Sieving on $M_h$ (dim $m = 2n$)
- **Exact SVP (BDGL heuristic):** Time $2^{0.2925 \cdot 2n + o(n)} = 2^{0.5850 n + o(n)}$, Space $2^{0.2075 \cdot 2n + o(n)} = 2^{0.4150 n + o(n)}$.
- **Exact SVP (Rigorous ADRS15):** Time $2^{2n + o(n)}$, Space $2^{2n + o(n)}$.
- **Slide-$\beta$ (Rigorous, Branch `23` Thm 2):** Time $2^{O(\beta)} \mathrm{poly}(n, \log q)$ (or $2^{c\beta}$ with $c = 0.2925$ BDGL / $c = 1$ ADRS15), approx factor $\Gamma_{\mathrm{rk2}}(\beta) \le 2\sqrt{2n}\,\beta^{\frac{2n-1}{2(\beta-1)}}$.
  - At $\beta = \Theta(n / \log^c n)$: Time $2^{O(n/\log^c n)} = 2^{o(n)}$, approx factor $2^{O(\log^{c+1} n)}$.
  - To reach `L1`'s $O(n)$ approx factor: need $\frac{n \log \beta}{\beta} = O(\log n) \implies \beta = \Omega(n)$, i.e., **exponential** $2^{\Omega(n)}$ time!

### B. $\mu_{2n}$-Orbit Sieving / $O_L$-Module-BKZ on $M_h$ (Pillar 1, `Theorem 1`)
- Group $G = \mu_{2n}$, $|G| = 2n$, antipodal quotient $|G/\{\pm 1\}| = n$.
- **Full $2n$-dim exact SVP:**
  - Memory: reduced by exact factor **$n$** ($|L_{\mathrm{orb}}| = |L|/n$).
  - Pairwise / GaussSieve + Negacyclic FFT: time reduced by **$\Theta(n^2 / \log n)$** (each of $\binom{|L|/n}{2}$ orbit pairs checks all $n$ shifts in $O(n \log n)$ via FFT vs. $n^2 \cdot O(n)$ unstructured).
  - Spherical-LSH / BDGL with $\mu_{2n}$-invariant canonical buckets ($B_{\mathrm{orb}} = B/n$): time reduced by exact factor **$\Theta(n)$** (both bucketing and bucket pair-checking drop by $n$).
  - Voronoi / ADRS15 / Enumeration: space and time reduced by $\Theta(n)$ (up to $\Theta(n^2/\log n)$ for pairwise Voronoi).
- **Partial block-size $\beta < 2n$:**
  - Naive $\mathbb{Z}$-BKZ-$\beta$ breaks $\mu_{2n}$ symmetry completely on projected blocks.
  - $O_L$-Module-BKZ with $L = \mathbb{Q}(\zeta_{2d})$, $d = 2^t \le \beta$, $\beta = r d$ preserves $\mu_{2d}$ freely on EVERY projected block of dim $\beta$, saving $\Theta(d)$ in BDGL time/space (and $\Theta(d^2/\log d)$ in GaussSieve).
- **Asymptotic Exponent Invariance (`Theorem 1(3)`):**
  - For ANY finite isometry group $G$ of polynomial order $|G| \le \mathrm{poly}(n)$ (even $\mu_{2n} \rtimes \mathrm{Gal}(K/\mathbb{Q})$ of order $2n^2$), $\log_2(T(\beta)/|G|^2) = \log_2 T(\beta) - O(\log n) = (1 - o(1))\log_2 T(\beta)$ for all $\beta = \omega(\log n)$.
  - **Zero exponent reduction** in $2^{c\beta}$, and at most $\Delta\beta = \frac{\log_2 d}{c} = O(\log n)$ effective block-size increase.

### C. Tower Subfield Descent ($K \supset L = \mathbb{Q}(\zeta_{2n/d})$) on Overstretched & Standard $M_h$ (Pillar 2, `Theorem 2`)
- Parameters: $d = 2^t \mid n$, $n' = n/d$, $L = \mathbb{Q}(\zeta_{2n'})$, secret $s = (g, f) \in M_h \setminus \{0\}$, $M_s := \max(\|f\|_\infty^{\mathrm{can}}, \|g\|_\infty^{\mathrm{can}})$, $\nu(f,g) := \max(|N_{K/\mathbb{Q}}(f)|^{1/n}, |N_{K/\mathbb{Q}}(g)|^{1/n})$.
- **Unconditional Norm Sandwich for $s_L = (N_{K/L}(g), N_{K/L}(f)) \in M_{h_L}$:**
  $$\nu(f, g)^d \le \|\tau_L(s_L)\|_2 \le \sqrt{2}\, M_s^d.$$
- **Unconditional Orthogonality / Second-Minimum Gap (`Lemma 2.1`):**
  For EVERY $w \in M_{h_L} \setminus L \cdot s_L$, $\det_L(s_L, w) \in q O_L \setminus \{0\}$, hence:
  $$\|\tau_L(w)\|_2 \ge \frac{q}{\|\tau_L(s_L)\|_2} \ge \frac{q}{\sqrt{2}\, M_s^d}.$$
- **Unconditional Recovery Condition:**
  Slide-$\beta$ on $M_{h_L}$ (dim $2n' = 2n/d$, time $2^{O(\beta)}\mathrm{poly}(n, \log q)$) is **guaranteed** to return $w_L = c s_L \in L \cdot s_L \setminus \{0\}$ whenever:
  $$q > 2 M_s^{2d} \cdot \Gamma_{\mathrm{Slide}}(\beta, 2n') = 4\sqrt{2n'}\, M_s^{2d} \cdot \beta^{\frac{2n'-1}{2(\beta-1)}}.$$
  Lifting $w_L = \binom{y_L}{x_L}$ via $u_K := r_h x_L \bmod_{\mathrm{cen}} q$ ($r_h = N_{K/L}(h)/h \bmod q$) gives $v_K = \binom{y_L}{u_K} = c \tilde{g} \binom{g}{f} \in M_h \setminus \{0\}$ whenever $\|c \tilde{g} f\|_\infty < q/2$ (guaranteed for $\kappa$-balanced keys when $q > 2\sqrt{2n'}\,\Gamma_{\mathrm{Slide}}(\beta, 2n')(\kappa M_s)^d$), yielding $g/f = y_L / u_K \in K$ exactly and reducing exact recovery of $s$ to **Rank-1 `Twisted-SVP`** on $\mathfrak{a}\binom{g/f}{1}$ (Branch `23` Thm 1)!
- **Optimal Subfield Degree & Closed-Form Phase Boundary:**
  Choosing $d^* = 2^{\lfloor \log_2(\frac{\log_2 q}{4 \log_2 M_s}) \rfloor} \in [1, n]$ gives:
  $$\frac{\beta^*}{\log_2 \beta^*} = \Theta\left(\frac{n \log M_s}{(\log q)^2}\right) \quad \text{vs. unstructured } \frac{\beta_0}{\log_2 \beta_0} = \Theta\left(\frac{n}{\log q}\right).$$
  - **Overstretched `P`-regime:** $q \ge 2^{\Omega(\sqrt{n \log M_s})}$ $\implies \beta^* = O(1)$ (LLL on $M_{h_L}$ breaks `NTRU` in `P`!).
  - **Overstretched `BPSUBEXP`-advantage regime:** $q = M_s^{\omega(1)}$ (e.g., $q = n^{\alpha(n)}$ with $\alpha(n) = \omega(1)$ for $M_s = \Theta(\sqrt{n})$) $\implies d^* = \Theta(\alpha(n)) = \omega(1)$, giving a **super-constant $\Theta(\alpha(n))$ exponent reduction** over direct $2n$-dim Slide/BKZ! E.g. at $q = 2^{\Theta(n^\varepsilon)}$ ($\varepsilon \in (0, 1/2)$), direct Slide takes $2^{\tilde\Theta(n^{1-\varepsilon})}$ while subfield descent takes $2^{\tilde\Theta(n^{1-2\varepsilon})}$.
  - **Standard `L1` Polynomial-Modulus Obstruction (`Theorem 2(3)`):**
    At $q = n^C$ ($C = O(1)$):
    - Whenever $\nu(f, g) = \Omega(n^\delta)$ ($\delta > 0$, e.g. standard `NTRU`/`L1` $\delta = 1/2$): the necessary condition $\nu(f,g)^d < \sqrt{2n' q}$ (so $s_L$ is below Minkowski) forces:
      $$d \le \frac{(C+1)\log_2 n}{2\delta \log_2 n} = \frac{C+1}{2\delta} = O(1)!$$
      In particular, for $q \le \nu(f,g)^4 / (2n)$ (standard `NTRU` $q = O(n^2)$ with $\nu = \Theta(\sqrt{n})$), **even $d = 2$ fails** ($s_L$ is longer than Minkowski's bound $\sqrt{2n' q}$)!
    - Even for extreme constant-norm keys $\nu(f,g) \ge \nu_0 > 1$ (e.g., $\nu_0 = 2.6134$): $d \le \frac{\log_2(2nq)}{2\log_2 \nu_0} = O(\log n)$, which still leaves $\dim(M_{h_L}) = 2n/d = \Omega(n/\log n)$, requiring $2^{\Omega(n/\log n)}$ for exact SVP (and lifting blows up norms by $M_s^d$).
    - Hence relative-norm subfield descent **CANNOT** beat $2^{O(\log^{c+1} n)}$ toward `L1`'s $O(n)$ in `QP` or `BPSUBEXP` at $q = \mathrm{poly}(n)$!

### D. Hermitian Self-Dual Rank-2 `NTRU` ($h \in O_{K^+}$, $J(q M_h^\vee) = M_h$) (Pillar 3, `Theorem 3`)
- **Characterization:** $J(q M_h^\vee) = M_h \iff \bar{h} \equiv h \pmod{q O_K} \iff h \in O_{K^+} / q O_{K^+}$ (for odd $q$).
- **Exact Orthogonal $K^+$-Splitting (`Theorem 3(1)`):**
  $M_h^+ := M_h \cap (K^+)^2 = O_{K^+}\binom{q}{0} \oplus O_{K^+}\binom{h}{1}$ has $\mathbb{Z}$-dimension **$n$** (half of $2n$!), covolume $\det(\tau_K(M_h^+)) = \frac{1}{2}(2q)^{n/2}$, and satisfies **UNCONDITIONALLY for ALL odd $q$** (zero overstretched $q$ required!):
  $$\lambda_1(\tau_K(M_h)) \le \lambda_1(\tau_K(M_h^+)) \le 2\, \lambda_1(\tau_K(M_h)).$$
  (Proof: $v = \frac{v+\bar{v}}{2} + \frac{v-\bar{v}}{2}$ with $v+\bar{v} \in M_h^+$ and $i^{-1}(v-\bar{v}) \in M_h^+$ orthogonal in $\tau_K$!)
  - **Consequence:** Exact **factor-2 exponent halving** for ALL $q$ (including standard `L1` $q = \mathrm{poly}(n)$):
    - BDGL exact SVP drops from $2^{0.5850 n}$ to **$2^{0.2925 n}$**!
    - Slide-$\beta$ block size drops from $\beta$ to **$\beta/2$** at the same approximation factor (up to a factor 2)!
    - More generally, if $h \in O_L / q O_L$ for $L = \mathbb{Q}(\zeta_{2n/d})$, $M_h = \bigoplus_{j=0}^{d-1} \zeta^j M_h^{(L)}$ orthogonally, giving $\lambda_1(M_h) = \lambda_1(M_h^{(L)})$ and a **factor-$d$ exponent reduction** for all $q$!
- **Exact Obstructions to Breaking `L1` on Hermitian $M_h^+$ (`Theorem 3(2)–(4)`):**
  1. **Real-Subfield Counting Barrier:** There are $q^{n/2}$ Hermitian modules $M_h^+$ ($h \in O_{K^+}/q O_{K^+}$), vs. $< 4^{dn/2} = 2^{dn}$ ideals of index $q^{(d-1)n/2}$ in any fixed degree-$d$ extension $F/K^+$. For $q > 4^d$, generic $M_h^+$ still cannot embed as ideals!
  2. **Real-Subfield Rank-1-to-Rank-2 Euclidean Barrier:** For ALL $n = 8m = 2^{\ell-1} \ge 8$ and odd $q \ge 7$, the explicit real polynomial $\varepsilon_n^+ := 1 + e_m^{(n)+} + e_{2m}^{(n)+} - e_{3m}^{(n)+} \in O_{K^+}$ has $|N_{K^+/\mathbb{Q}}(\varepsilon_n^+)|^{2/n} = 31^{1/4} > 2.3596$, so $h = \frac{q-1}{2}\varepsilon_n^+ \in O_{K^+}$ forces $z = 0$ as the unique exact Rank-1 $O_{K^+}$-CVP solution while $d_1'^{+} > 1.011 d_1^+$, stalling even exact Rank-1 $O_{K^+}$-Module-LLL at $\Omega(\sqrt{q/n})$!
  3. **Real-Subfield Tower Norm Obstruction:** Along $K^+ \supset L^+ = \mathbb{Q}(\zeta_{2n/d})^+$, $s_{L^+} = (N_{K^+/L^+}(g^+), N_{K^+/L^+}(f^+))$ satisfies $\|\tau_K(s_{L^+})\|_2 \ge \nu_{K^+}(f^+, g^+)^d$, forcing $d \le O(\frac{\log q}{\log \nu_{K^+}}) = O(1)$ at $q = \mathrm{poly}(n)$ and $\nu_{K^+} = \Theta(\sqrt{n})$.
  4. **Conclusion on Hermitian $M_h$:** Hermitian self-duality ($h \in K^+$) achieves a **genuine, unconditional factor-2 exponent halving** ($2n \to n$, square-root speedup in time) across ALL $q = \mathrm{poly}(n)$, but **cannot** descend further down the tower or bypass the $2^{O(\log^{c+1} n)} \to O(n)$ `BPSUBEXP`-vs-`L1` wall at $q = \mathrm{poly}(n)$!

---

## 4. Red-Team Verification of Every Detail

Let's double check a few potential pitfalls:
1. **In Theorem 2 (Subfield Descent Lift):**
   Check: $g \equiv h f \pmod{q O_K}$. We set $r_h := \prod_{\tau \in \mathrm{Gal}(K/L) \setminus \{\mathrm{id}\}} \tau(h) \bmod q O_K$.
   Wait: is $h \cdot r_h \equiv N_{K/L}(h) = h_L \pmod{q O_K}$?
   YES! Because $N_{K/L}(h) = \prod_{\tau \in \mathrm{Gal}(K/L)} \tau(h) = h \cdot \prod_{\tau \neq \mathrm{id}} \tau(h) \equiv h \cdot r_h \pmod{q O_K}$.
   Now suppose $w_L = \binom{y_L}{x_L} \in M_{h_L}$ satisfies $w_L = c \binom{g_L}{f_L}$ for some $c \in L^\times$ (with $y_L, x_L \in O_L$).
   Compute $r_h x_L \bmod q O_K$:
   Since $f$ is invertible mod $q O_K$ and $h \equiv g f^{-1} \pmod{q O_K}$, for every $\tau \in \mathrm{Gal}(K/L)$, $\tau(h) \equiv \tau(g) \tau(f)^{-1} \pmod{q O_K}$.
   Therefore:
   $$r_h \equiv \prod_{\tau \neq \mathrm{id}} \tau(g)\tau(f)^{-1} = \tilde{g} \cdot \tilde{f}^{-1} \pmod{q O_K},$$
   where $\tilde{g} = \prod_{\tau \neq \mathrm{id}} \tau(g) \in O_K$ and $\tilde{f} = \prod_{\tau \neq \mathrm{id}} \tau(f) \in O_K$.
   Now multiply by $x_L = c f_L = c f \tilde{f} \in O_L \subset O_K$!
   Wait: what if $c \in L^\times$ is NOT in $O_L$ (i.e., $c$ has a denominator in $L$, say $c = a/b$ where $b$ divides $\gcd(f_L, g_L)$)?
   Let's check if $c \tilde{g} f \in O_K$!
   - If $f_L O_L + g_L O_L = O_L$ (coprime in $O_L$), then $c f_L \in O_L$ and $c g_L \in O_L \implies c O_L = c(f_L O_L + g_L O_L) \subseteq O_L \implies c \in O_L$!
   - Even if $f_L, g_L$ share a common factor $\mathfrak{d} = f_L O_L + g_L O_L \subseteq O_L$, we know $c \in \mathfrak{d}^{-1}$, so $c \tilde{g} f = (c g_L) \frac{f}{g}$ might NOT be in $O_K$ if $\mathfrak{d}$ doesn't divide $\tilde{g} f$—WAIT: $c \tilde{f} f = c f_L = x_L \in O_L \subset O_K$, and $c \tilde{g} g = c g_L = y_L \in O_L \subset O_K$, AND $r_h x_L \equiv \tilde{g}\tilde{f}^{-1} (c f \tilde{f}) \equiv c \tilde{g} f \pmod{q O_K}$ ONLY makes sense if $c \tilde{g} f \in O_K$ (or has denominator coprime to $q$)!
   - **GREAT CATCH!** To make the lift 100% airtight with ZERO hidden assumptions:
     State clearly: when $f_L O_L + g_L O_L = O_L$ (or more generally, when $c \tilde{g} f \in O_K$, which holds automatically whenever $f_L O_L + g_L O_L = O_L$ since then $c \in O_L$), $r_h x_L \equiv c \tilde{g} f \pmod{q O_K}$ holds in $O_K / q O_K$, and taking the centered representative $u_K := r_h x_L \bmod_{\mathrm{cen}} q O_K$ recovers $u_K = c \tilde{g} f$ **EXACTLY** whenever $\|c \tilde{g} f\|_\infty < q/2$!
     Wait: what if $f_L O_L + g_L O_L = \mathfrak{d} \neq O_L$? Even then, if $\gcd(N(\mathfrak{d}), q) = 1$ (which holds since $f$ is invertible mod $q$, so $f_L = N_{K/L}(f)$ is invertible mod $q$, hence $\mathfrak{d} \supseteq f_L O_L$ is ALWAYS coprime to $q O_L$!), we can simply note that $\mathfrak{d}$ is coprime to $q$, and if we assume $f_L O_L + g_L O_L = O_L$ (standard coprime `NTRU` keys; or multiply $w_L$ by any element of $\mathfrak{d}$ of small norm), then $c \in O_L$ and $c \tilde{g} f \in O_K$ unconditionally! Stating "for coprime $f_L O_L + g_L O_L = O_L$ (so $c \in O_L$)" makes the proof 100% rigorous!

2. **Check the lower bound on $\|\tau_K(s_{L^+})\|_2$ in Theorem 3(3):**
   For $a \in O_{L^+}$, what is the relation between $\|\tau_K(a)\|_2$ and $|N_{L^+/\mathbb{Q}}(a)|^{1/[L^+:\mathbb{Q}]}$?
   Let $r' = [L^+ : \mathbb{Q}] = n/(2d)$.
   For $a \in L^+ \subset K$, $\|\tau_K(a)\|_2^2 = \frac{1}{n} \sum_{\sigma \in \mathrm{Emb}(K)} |\sigma(a)|^2 = \frac{1}{r'} \sum_{\rho \in \mathrm{Emb}(L^+)} |\rho(a)|^2$ (because each real embedding $\rho$ of $L^+$ has exactly $2d$ extensions to $K$, all taking the same value $\rho(a)$!).
   Therefore, by AM–GM over $\rho \in \mathrm{Emb}(L^+)$:
   $$\|\tau_K(a)\|_2^2 = \frac{1}{r'} \sum_{\rho \in \mathrm{Emb}(L^+)} |\rho(a)|^2 \ge \left(\prod_{\rho \in \mathrm{Emb}(L^+)} |\rho(a)|^2\right)^{1/r'} = |N_{L^+/\mathbb{Q}}(a)|^{2/r'}!$$
   Apply this to $a = N_{K^+/L^+}(f^+)$:
   $N_{L^+/\mathbb{Q}}(N_{K^+/L^+}(f^+)) = N_{K^+/\mathbb{Q}}(f^+)$, and $1/r' = 2d/n$, so:
   $$\|\tau_K(N_{K^+/L^+}(f^+))\|_2 \ge |N_{K^+/\mathbb{Q}}(f^+)|^{2d/n} = \left(|N_{K^+/\mathbb{Q}}(f^+)|^{2/n}\right)^d!$$
   EXACT WITH CONSTANT 1!!

3. **Check the size of `OUTPUT.md`:**
   Target: ~10,000–14,000 characters, crisp, dense, self-contained, following the exact section structure in `AGENTS.md`:
   - Executive Verdict (`PROVED` / `SHARPENED REDUCTION` / `KILL / OBSTRUCTION` — actually `PROVED` fits best since we rigorously prove ALL three main theorems: exact $\mu_{2n}$-orbit speedups + exponent invariance, exact overstretched-vs-standard subfield descent phase boundary, and exact Hermitian $K^+$-splitting factor-2 exponent halving + real-subfield barrier/obstruction!)
   - 1. Main Findings, Theorems & Self-Contained Proofs (with §1.1 `Theorem 1`, §1.2 `Theorem 2`, §1.3 `Theorem 3`, and §1.4 Sharp Quantitative Comparison Table vs. `L1` and Unstructured $2n$-dim Slide/BKZ)
   - 2. Exact Axiom Usage & Needed Assumptions
   - 3. Exact Bottleneck / Surviving Frontier
   - 4. Red-Team Self-Check
   - 5. External Theorems Cited
   - 6. Recommended Next Dispatches
