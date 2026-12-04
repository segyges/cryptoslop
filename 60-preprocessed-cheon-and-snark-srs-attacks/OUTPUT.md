# Branch 60 — Preprocessed Cheon, `GLV`-Automorphism Saturation, Multi-Target SRS Toxic-Waste Attacks, & `SexTNFS` Comparison on Deployed SNARK Curves

## Executive Verdict: `KILL / OBSTRUCTION` (Real Deployed SNARK SRS Attacks Never Beat `SexTNFS` or Cross Below $2^{122}$ Bit-Ops; Exact `GLV`-Saturation & Multi-Target Laws Proved)

- **Exact Smooth Divisors of $r \pm 1$ on All 4 Deployed SNARK Curves (`Theorem 1.1`, `[Proved]`):** By exact hand arithmetic, all four curves possess large $2$-adic smooth divisors of $r - 1$ (designed for SNARK FFTs), whereas $r + 1$ has $v_2(r+1) = 1$ and no large smooth part:
  - **`BLS12-381`** ($\log_2 r = 254.86$): $2^{32} \cdot 3 \cdot 11 \cdot 19 \approx 2^{41.29} \mid (r-1)$ ($v_2=32, v_3=1$).
  - **`BLS12-377`** ($\log_2 r = 252.22$): complete factorization $u - 1 = 2^{46} \cdot 3 \cdot 7 \cdot 13 \cdot 499$, plus $2 \cdot 5 \mid (u+1)$, giving $2^{47} \cdot 3 \cdot 5 \cdot 7 \cdot 13 \cdot 499 \approx 2^{66.38} \mid (r-1)$ ($v_2=47, v_3=1$).
  - **`BN254`** ($\log_2 r = 253.60$): $2^{28} \cdot 3^2 \cdot 13 \cdot 29 \approx 2^{39.73} \mid (r-1)$ and $2^{28} \cdot 3u \approx 2^{91.69} \mid (r-1)$ ($v_2=28, v_3=2$; correcting Branch `55`'s $v_2(r-1)=1$ slip on $6u^3+6u^2+3u+1$); $2 \cdot 7 \cdot 19 \mid (r+1)$.
  - **`BW6-761`** ($\log_2 r = 376.75$): $(u-1) \mid (r-1) \implies 2^{46} \cdot 3 \cdot 7 \cdot 13 \cdot 499 \approx 2^{63.06} \mid (r-1)$ ($v_2=46, v_3=1$).
- **`GLV`-Automorphism Saturation Law (`Theorem 1.2`, `[Proved]`):** On every $j = 0$ curve ($\mathrm{Aut}(E) = \mu_6 \le \mathbb{F}_r^*$), the Cheon Stage-1 search space shrinks by $g_{\mathrm{Aut}}(d) = |\mu_6 \cap \langle \zeta^d \rangle| = \gcd(6, (r-1)/d)$, giving effective divisor $d_{\mathrm{eff}}(d) = d \cdot \gcd(6, (r-1)/d)$. Saturating $v_2(r-1)$ (e.g., $d = 2^{28}$ on `BN254` or $d = 2^{32}$ on `BLS12-381`) kills $-1 \in \langle \zeta^d \rangle$ and **loses a factor of $2$**; instead, choosing $d^* = 29 \cdot 2^{23} < 2^{28}$ (`BN254`), $d^* = 29 \cdot 2^{27} < 2^{32}$ (`BN254`), and $d^* = 11 \cdot 19 \cdot 2^{24} < 2^{32}$ (`BLS12-381`) preserves $g_{\mathrm{Aut}} = 6$, strictly beating $2^{28}$/$2^{32}$ by $0.71\text{–}1.16$ bits in $d_{\mathrm{eff}}$.
- **Preprocessed & Multi-Target Cheon Exact Tradeoffs (`Theorem 1.3`, `[Proved]` in `AI-GGM`/`GGM`):**
  1. *(Random-Self-Reducible DP Tables Beat Naive Hellman):* Unlike an unstructured OWF (where Hellman preprocessing costs $T_{\mathrm{pre}} = \Theta(N) \approx 2^{221}$), multiplicative random self-reducibility of $x \mapsto [\zeta^{dx}]G_1$ yields distinguished-point tables achieving $S \cdot T_{\mathrm{on}}^2 = \Theta(N)$ with **$T_{\mathrm{pre}} = \Theta(\sqrt{N S}) = \Theta(N / T_{\mathrm{on}})$** (tight in `AI-GGM`), yet still enforcing $\max(T_{\mathrm{pre}}, T_{\mathrm{on}}) \ge \sqrt{N}$ for $M = 1$.
  2. *(First-Key vs. All-$M$ Dichotomy):* For $M \le \sqrt{N}$ independent ceremonies, **zero-precomputation first-key break** is strictly floored at $\Omega(\sqrt{N})$ (NO $\sqrt{M}$ speedup!); $\Theta(\sqrt{N/M})$ is achieved **only** as the amortized per-key cost of breaking **all $M$ keys** (total cost $2\sqrt{MN}$, optimal storage $S^* = M$) or online after $T_{\mathrm{pre}} = \Theta(\sqrt{MN})$.
  3. *(Zero Cheon–`SexTNFS` Synergy & Non-Multiplicative $r \pm 1$):* Because $\gcd(r, r-1) = 1$, knowing $[\tau^d]G_T$ **never** shrinks `SexTNFS`'s prime `LA` modulus $r$ or speeds up Stage-1 ECM; nor do $r-1$ and $r+1$ divisors multiply. Pairing-assisted $G_T$ doubling ($D \to 2D$, $\mu_{12}$) yields at most $0.4$ bits net over $G_1$.
- **Concrete Kill Below $2^{95}$ / `SexTNFS` (`Section 1.4`):** Including the unavoidable variable-base `GLV` scalar multiplication per Cheon step ($\approx 2^{7.3}$ $G_1$ ops on 254b curves, $2^{7.8}$ on `BW6-761`) and $1$ $G_1$ op $\approx 2^{15}$ bit-ops, **NO realistic SNARK SRS ($D \le 2^{32}$, even $M = 2^{20}$ ceremonies) beats `SexTNFS` or approaches $2^{95}$ bit-ops**: the weakest single-target case is `BLS12-377` at $D = 2^{32}$ (**$2^{131.4}$ bit-ops**, vs. `SexTNFS` $2^{122.5}$), and even $M = 2^{20}$ all-keys batching sits at **$2^{122.1}$ bit-ops/key** (after $T_{\mathrm{pre}} = 2^{142.1}$ bit-ops), while `BN254` Cheon ($2^{132.2}$ at $D=2^{32}, M=1$) loses to `SexTNFS` ($2^{101.1}\text{–}2^{103.5}$ bit-ops, $2^{56}$ online) by **$\ge 29$ bits**.

---

## 1. Main Findings, Theorems & Self-Contained Proofs

Throughout, a Groth16/PLONK/KZG ceremony publishes an SRS $\{[\tau^i]G_1\}_{i=0}^D$ (and $\{[\tau^i]G_2\}_{i=0}^{D_2}$, $D_2 \in \{1, D\}$) on a prime-order subgroup $G_1 = E(\mathbb{F}_p)[r]$ with $j(E) = 0$ ($y^2 = x^3 + b$, $\mathrm{Aut}_{\mathbb{F}_p}(E) = \mu_6 = \{\pm 1, \pm \lambda, \pm \lambda^2\} \le \mathbb{F}_r^*$, $6 \mid r - 1$).

### 1.1 Exact Smooth & Structured Divisors of $r \pm 1$ on Deployed SNARK Curves

**Theorem 1.1 (`[Proved]` — Exact $r \pm 1$ Smooth Divisors on `BLS12-381`, `BLS12-377`, `BN254`, `BW6-761`).**
*For the four deployed SNARK curves, $r - 1$ and $r + 1$ satisfy:*
1. **`BLS12-381`** ($u = -\mathrm{0xd201000000010000}$, $r = u^4 - u^2 + 1$, $\log_2 r = 254.86$):
   $$r - 1 = u^2(u - 1)(u + 1), \qquad v_2(r-1) = 32,\; v_3(r-1) = 1,\; v_{11}(r-1) = 1,$$
   *with $2^{32} \parallel u^2$, $3 \cdot 11 \mid (u-1)$, $19 \mid (u+1)$, giving verified smooth divisor $2^{32} \cdot 3 \cdot 11 \cdot 19 = 2^{32} \cdot 627 \approx 2^{41.292} \mid (r-1)$. For $r + 1 = u^4 - u^2 + 2$, $v_2(r+1) = 1$ and no prime $\ell \in [3, 47]$ divides $r + 1$.*
2. **`BLS12-377`** ($u = \mathrm{0x8508c00000000001}$, $r = u^4 - u^2 + 1$, $\log_2 r = 252.22$):
   $$u - 1 = 2^{46} \cdot 3 \cdot 7 \cdot 13 \cdot 499 \quad (\text{complete prime factorization}), \qquad 2 \cdot 5 \mid (u + 1),$$
   *yielding $v_2(r-1) = 47$, $v_3(r-1) = 1$, and $499$-smooth divisor $2^{47} \cdot 3 \cdot 5 \cdot 7 \cdot 13 \cdot 499 \approx 2^{66.378} \mid (r-1)$. For $r + 1$, $v_2(r+1) = 1$ and $3, 5, 7, 11, 13 \nmid (r+1)$.*
3. **`BN254`** ($u = 4965661367192848881$, $r = 36u^4 + 36u^3 + 18u^2 + 6u + 1$, $\log_2 r = 253.60$):
   $$r - 1 = 6u(6u^3 + 6u^2 + 3u + 1), \qquad v_2(r-1) = 28,\; v_3(r-1) = 2,$$
   *with $3 \cdot 13 \cdot 29 \mid u$ and $2^{27} \parallel (6u^3 + 6u^2 + 3u + 1)$, giving verified smooth divisor $2^{28} \cdot 3^2 \cdot 13 \cdot 29 \approx 2^{39.728} \mid (r-1)$ and algebraic divisor $2^{28} \cdot 3u \approx 2^{91.69} \mid (r-1)$. For $r + 1$, $v_2(r+1) = 1$ and $7 \cdot 19 \mid (r+1)$.*
4. **`BW6-761`** ($r = p_{\mathrm{BLS12\text{-}377}} = \frac{1}{3}(u-1)^2(u^4-u^2+1) + u$, $\log_2 r = 376.75$):
   $$r - 1 = (u - 1)\!\left[\tfrac{1}{3}(u-1)(u^4 - u^2 + 1) + 1\right], \qquad v_2(r-1) = 46,\; v_3(r-1) = 1,$$
   *giving $499$-smooth divisor $u - 1 = 2^{46} \cdot 3 \cdot 7 \cdot 13 \cdot 499 \approx 2^{63.056} \mid (r-1)$, while $v_2(r+1) = 1$ and $3, 5, 7, 13 \nmid (r+1)$.*

*Proof.* **(1)** Write $U = |u| = 2^{16}(53761 \cdot 2^{32} + 1)$ ($\mathrm{0xd201} = 53761$). Clearly $2^{16} \parallel U \implies 2^{32} \parallel u^2$, while $u \pm 1$ are odd, so $v_2(r-1) = 32$. Modulo $9$: $53761 \equiv 4$, $2^{32} \equiv 4$, $2^{16} \equiv 7$, giving $U \equiv 7(17) \equiv 2 \pmod 9$, so $u - 1 = -(U+1) \equiv -3 \pmod 9$ ($v_3 = 1$). Modulo $11$: $53761 \equiv 4$, $2^{32} \equiv 4$, $2^{16} \equiv -2$, so $U \equiv -2(17) \equiv -1 \pmod{11} \implies 11 \mid (u-1)$ (and $U \equiv -34 \pmod{121} \implies v_{11}=1$). Modulo $19$: $53761 \equiv 10$, $2^{16} \equiv 5$, $2^{32} \equiv 6$, so $U \equiv 5(61) \equiv 1 \pmod{19} \implies 19 \mid (u+1)$. Direct reduction mod $\ell \in [3, 47]$ confirms $U^4 - U^2 + 2 \not\equiv 0 \pmod\ell$.

**(2)** $u - 1 = \mathrm{0x8508c} \cdot 2^{44} = \mathrm{0x21423} \cdot 2^{46} = 136227 \cdot 2^{46}$. Factoring $136227 = 3 \cdot 45409 = 3 \cdot 7 \cdot 6487 = 3 \cdot 7 \cdot 13 \cdot 499$ (and $499$ has no prime divisor $\le 19 < \sqrt{499}$) yields the complete factorization of $u-1$. Since $u + 1 = (u-1) + 2$, $v_2(u+1) = 1$ so $v_2(r-1) = 47$; mod $5$, $2^{46} \equiv 4$ and $136227 \equiv 2 \implies u \equiv 1 + 8 \equiv -1 \pmod 5 \implies 5 \mid (u+1)$.

**(3)** Long division gives $u = 1156158132 \cdot 2^{32} + 1248397809$ with $u \equiv \mathrm{0x4a6909f1} \pmod{2^{32}}$. Let $f(t) = 6t^3 + 6t^2 + 3t + 1$; $f(1) = 16 \equiv 0 \pmod 2$ and $f'(1) = 33 \equiv 1 \pmod 2$, so $f(t) = 0$ has a unique $2$-adic root $t_0 \in \mathbb{Z}_2$. Hensel lifting: $f(-15) = -74 \cdot 256$ and $f'(-15) = 3873 \equiv 1 \pmod{16} \implies t_0 \equiv -15 + 10 \cdot 256 = 2545 = \mathrm{0x09f1} \pmod{2^{16}}$ (with $f(2545) = 151 \cdot 2^{16} \equiv 7 \cdot 2^{16} \pmod{2^{20}} \implies t_0 \equiv \mathrm{0x909f1} \pmod{2^{20}}$), matching $u \equiv \mathrm{0x4a6909f1}$ up to $2^{27}$ (specifically $r - 1 \equiv \mathrm{0xf0000000} \pmod{2^{32}}$, so $2^{27} \parallel f(u)$ and $v_2(r-1) = 28$). Digit sum of $u$ is $102 \equiv 3 \pmod 9$, so $3 \parallel u$, $3^2 \parallel 6u$, and $f(u) \equiv 1 \pmod 3 \implies v_3(r-1) = 2$. Alternating $10^3$-block sum $(881+192+661+4) - (848+367+965) = -442 = -13 \cdot 34$ gives $13 \mid u$ and $u \equiv -1 \pmod 7 \implies r + 1 \equiv 14 \equiv 0 \pmod 7$; direct reduction gives $29 \mid u$ and $u \equiv -3 \pmod{19} \implies r - 1 \equiv 6(-3)(-2) \equiv -2 \pmod{19} \implies 19 \mid (r+1)$.

**(4)** Writing $r - 1 = (u-1)[\frac{1}{3}(u-1)(u^4-u^2+1)+1]$, the bracket is $\equiv 1 \pmod{2^{46}}$ (since $2^{46} \mid \frac{1}{3}(u-1)$) and $\equiv 1 \cdot 1 + 1 = 2 \pmod 3$, giving $v_2(r-1)=46$ and $v_3(r-1)=1$. $\blacksquare$

---

### 1.2 Exact `GLV`-Automorphism Saturation Law for Cheon Stage 1

**Theorem 1.2 (`[Proved]` — `GLV` Automorphism $\times$ Cheon Subgroup Saturation Law).**
*Let $E/\mathbb{F}_p$ have $j(E) = 0$ ($\mathrm{Aut}_{\mathbb{F}_p}(E) = \mu_6 \le \mathbb{F}_r^*$, $6 \mid r-1$), let $d \mid (r-1)$ with $d \le D$, and let $H = \langle \zeta^d \rangle \le \mathbb{F}_r^*$ ($|H| = m = (r-1)/d$). Then:*
1. *The largest subgroup of $\mathrm{Aut}_{\mathbb{F}_p}(E)$ acting internally on the Cheon target coset $\tau^d H$ is $\mu_6 \cap H$, of exact order*
   $$g_{\mathrm{Aut}}(d) := |\mu_6 \cap H| = \gcd\!\left(6,\; \frac{r-1}{d}\right) \in \{1, 2, 3, 6\}.$$
   *Consequently, the reduced Cheon Stage-1 search space has exact size $N(d) = (r-1)/d_{\mathrm{eff}}(d)$, where*
   $$d_{\mathrm{eff}}(d) := d \cdot \gcd\!\left(6,\; \frac{r-1}{d}\right).$$
2. *(Saturation Penalty & Optimal Non-Power-of-2 Divisors):* *Choosing $d$ with $v_2(d) = v_2(r-1)$ (or $v_3(d) = v_3(r-1)$) forces $2 \nmid (r-1)/d$ (resp. $3 \nmid (r-1)/d$), dropping $g_{\mathrm{Aut}}$ by a factor of $2$ (resp. $3$) and yielding zero net reduction over $d/2$ (resp. $d/3$). Consequently, for `BN254` and `BLS12-381`, the optimal divisors $d^* \le D$ maximizing $d_{\mathrm{eff}}(d)$ are strictly **non-powers of $2$**:*
   - *`BN254` at $D = 2^{28}$:* $d^* = 29 \cdot 2^{23} < 2^{28}$ gives $d_{\mathrm{eff}} = 6 \cdot 29 \cdot 2^{23} = 2^{30.443}$ (vs. $3 \cdot 2^{28} = 2^{29.585}$ for $d=2^{28}$, saving **$0.86$ bits** in $N$).
   - *`BN254` at $D = 2^{32}$:* $d^* = 29 \cdot 2^{27} < 2^{32}$ gives $d_{\mathrm{eff}} = 6 \cdot 29 \cdot 2^{27} = 2^{34.443}$ (vs. $39 \cdot 2^{28} = 2^{33.285}$ for $13 \cdot 2^{28}$, saving **$1.16$ bits** in $N$).
   - *`BLS12-381` at $D = 2^{32}$:* $d^* = 11 \cdot 19 \cdot 2^{24} = 209 \cdot 2^{24} < 2^{32}$ gives $d_{\mathrm{eff}} = 6 \cdot 209 \cdot 2^{24} = 2^{34.292}$ (vs. $3 \cdot 2^{32} = 2^{33.585}$ for $d=2^{32}$, saving **$0.71$ bits** in $N$).

*Proof.* Since $\mathbb{F}_r^*$ is cyclic of order $r-1$, $H$ is its unique subgroup of order $m = (r-1)/d$, and $\mu_6$ is its unique subgroup of order $6$; hence $|\mu_6 \cap H| = \gcd(6, m)$. An automorphism $\omega \in \mu_6$ maps a point $[\tau^d h]G_1$ into the same coset $\tau^d H$ iff $\omega \in H$. If $\omega \notin H$, then $\omega H$ is disjoint from $H$, so quotienting $G_1$ by $\langle \omega \rangle$ maps $H$ injectively and does not reduce $|H|$. Thus the $\mu_6$-orbits intersecting $H$ partition $H$ into $m / \gcd(6, m) = (r-1)/d_{\mathrm{eff}}(d)$ classes of size $g_{\mathrm{Aut}}(d)$. Direct comparison of $d \cdot \gcd(6, (r-1)/d)$ over smooth divisors $\le D$ from Theorem 1.1 yields (2). $\blacksquare$

---

### 1.3 Preprocessed, Multi-Target, & `SexTNFS`-Synergy Laws for Cheon Attacks

**Theorem 1.3 (`[Proved]` — Preprocessed `AI-GGM`, Multi-Target First-Key vs. All-$M$ Dichotomy, & Zero `SexTNFS` Synergy).**
*Let $N = N(d^*) = (r-1)/d_{\mathrm{eff}}(d^*)$ be the reduced Cheon Stage-1 space size ($N \ge 2^{217.6}$ across all four curves at $D \le 2^{32}$), and let $M \le \sqrt{N}$ be the number of independent SRS ceremonies $P_{d,i} = [\tau_i^d]G_1$ ($1 \le i \le M$) on the same curve. Measuring time in Cheon Stage-1 steps (each costing one variable-base scalar multiplication in $G_1$) and storage $S$ in stored group elements / distinguished points:*
1. *(Random-Self-Reducible DP Preprocessing vs. Naive Hellman):* *Because $x \mapsto [\zeta^{dx}]G_1$ is multiplicatively random-self-reducible ($[\zeta^{da}] P_d = [\zeta^{d(k_1+a)}]G_1$), a single distinguished-point (DP) table of $S$ chains of length $L = \sqrt{N/S}$ achieves*
   $$S \cdot T_{\mathrm{on}}^2 = \Theta(N), \qquad T_{\mathrm{pre}} = \Theta(S \cdot L) = \Theta(\sqrt{N S}) = \Theta\!\left(\frac{N}{T_{\mathrm{on}}}\right),$$
   *strictly improving over naive OWF Hellman ($T_{\mathrm{pre}} = \Theta(N)$). Conversely, in the `AI-GGM` (Corrigan-Gibbs–Kogan 2018), $S \cdot T_{\mathrm{on}}^2 = \Omega(N)$ is tight, and populating $S$ disjoint chains of length $T_{\mathrm{on}}$ enforces $T_{\mathrm{pre}} \cdot T_{\mathrm{on}} = \Omega(N)$ and $\max(T_{\mathrm{pre}}, T_{\mathrm{on}}) = \Omega(\sqrt{N})$ for $M = 1$.*
2. *(Multi-Target First-Key vs. All-$M$ Dichotomy):*
   - **First-key break (zero preprocessing, $M \le \sqrt{N}$):** *In the GGM, recovering even one $\tau_i$ requires **$\Omega(\sqrt{N})$** steps (zero $\sqrt{M}$ speedup).*
   - **All-$M$-keys break (amortized / preprocessed):** *Building a single DP table with $S^* = M$ stored endpoints and chain length $L^* = \sqrt{N/M}$ minimizes total cost $T_{\mathrm{pre}} + M \cdot T_{\mathrm{on}} = \sqrt{NS} + M\sqrt{N/S}$ at*
     $$T_{\mathrm{pre}} = \Theta(\sqrt{M N}), \qquad T_{\mathrm{on}} = \Theta(\sqrt{N/M}) \text{ per key}, \qquad T_{\mathrm{total}}(M) = 2\sqrt{M N} \;\; \left(2\sqrt{N/M} \text{ amortized/key}\right).$$
3. *(Zero Cheon–`SexTNFS` Synergy & Non-Multiplicative $r \pm 1$):*
   - *Since $d \mid (r-1)$ and $\gcd(r, r-1) = 1$, $r/d$ is not an integer and $G_T$ remains of prime order $r$. Every `SexTNFS` relation is linear in $\mathbb{F}_r = (\mathbb{Z}/r\mathbb{Z}, +)$, not $\mathbb{F}_r^*$; hence an SRS of any degree $D$ yields **zero** reduction of the `LA` modulus $r$ and **zero** speedup to `SexTNFS` precomputation or Stage-1 online ECM (since a single target $g_T^\tau$ already admits free rerandomization $g_T^{\tau + a}$).*
   - *Combining $d_1 \mid (r-1)$ and $d_2 \mid (r+1)$ (Kim–Cheon / Sakemi et al.) does not multiply $d_1 d_2$ (cost remains $\min(\sqrt{(r-1)/d_1}, \sqrt{(r+1)/d_2})$), and $r+1$ has no large smooth divisor on any of the 4 curves. Pairing-assisted $G_T$ degree doubling ($e([\tau^D]G_1, [\tau^D]G_2) = g_T^{\tau^{2D}}$, valid only when $D_2 = D$, with Frobenius $\mu_{12}$) saves $0.5 + 0.5 = 1.0$ bit in steps while 4-dim `GLS` $G_T$ scalar mult costs $\approx 1.5\times$ ($+0.6$ bits) more than 2-dim `GLV` $G_1$ scalar mult, netting at most **$0.4$ bits**.*

*Proof.* **(1)** In a DP walk $Q \mapsto [\zeta^{d \cdot h(\bar{Q})}] Q$ on $\mu_{g_{\mathrm{Aut}}}$-orbits with DP density $1/L$, $S$ chains of length $L = \sqrt{N/S}$ have total length $S L = \sqrt{N S}$ and pairwise chain-merge probability $O(S L^2 / N) = O(1)$, covering $C = \Theta(\sqrt{NS})$ distinct points in $T_{\mathrm{pre}} = \Theta(\sqrt{NS})$ steps. Online, a walk of length $L = \sqrt{N/S}$ from $P_d$ (rerandomized if needed) hits the covered set with probability $\Theta(L \cdot C / N) = \Theta(1)$, giving $T_{\mathrm{on}} = \Theta(\sqrt{N/S})$.

**(2)** For first-key break in the GGM, given $G_1$ and $M$ target points $P_{d,1}, \dots, P_{d,M}$, any $T_0$ queries derived from $G_1$ and $T_1$ queries derived from the targets produce at most $T_0(M + T_1)$ cross-pairs (target–target collisions yield only ratios $\tau_i/\tau_j$, never a single $\tau_i$). For $M \le \sqrt{N}$, $T_0(M + T_1) \ge N/2$ implies $T_0 + T_1 \ge \sqrt{N}$ (matching Yun 2015). For all-$M$-keys, AM–GM on $\sqrt{NS} + M\sqrt{N/S}$ gives exact minimum $2\sqrt{MN}$ at $S^* = M$.

**(3)** Immediate from $\gcd(r, r-1) = 1$, `SexTNFS` additive linearity mod $r$, and `44`/`55` Theorem 1.1 Stage-1 ECM rerandomization. For $G_T$ vs. $G_1$, 2-dim `GLV` scalar mult on 254b $G_1$ takes $\approx 165$ EC ops ($\approx 1650$ $\mathbb{F}_p$-mults), while 4-dim `GLS` on $G_T \le \mathbb{F}_{p^{12}}^*$ takes $\approx 64$ cyclotomic squarings ($\approx 18$ $\mathbb{F}_p$-mults each) + $25$ $\mathbb{F}_{p^{12}}$-mults ($\approx 54$ $\mathbb{F}_p$-mults each) $\approx 2500$ $\mathbb{F}_p$-mults ($1.52\times$, $+0.6$ bits). $\blacksquare$

---

### 1.4 Complete Concrete Bit-Op & RAM Comparison Table

**Accounting Model:** Each Cheon Stage-1 step is a variable-base scalar multiplication in $G_1$: with 2-dim `GLV` + 4-bit wNAF, **$1$ Cheon step $\approx 160 \approx 2^{7.3}$ $G_1$ ops** on 254-bit `BN254`/`BLS12-381`/`BLS12-377`, and **$\approx 220 \approx 2^{7.8}$ $G_1$ ops** on 377-bit `BW6-761`. Using the uniform baseline **$1$ $G_1$ op $\approx 2^{15}$ bit-ops** (note: true $\mathbb{F}_p$-scaling adds $+1.2$ bits on 381b `BLS12` and $+3.2$ bits on 761b `BW6-761`), $1$ Cheon step $= 2^{22.3}$ bit-ops (`BN254`/`BLS12`) and $2^{22.8}$ bit-ops (`BW6-761`). Single-target Pollard-$\rho$ takes $\sqrt{\pi N / 2} = 2^{0.33}\sqrt{N}$ steps; all-$M$-keys DP batching ($S^* = M$) takes $T_{\mathrm{pre}} = 2^{1.0}\sqrt{MN}$ steps one-time and $T_{\mathrm{on}} = 2^{1.0}\sqrt{N/M}$ steps/key. `SexTNFS` baselines are from Branches `54`/`58` (`T35.3`, `T35.7`).

#### Table 1 — Concrete SRS Toxic-Waste Cheon vs. `SexTNFS` Bit-Ops & RAM (`BN254`, `BLS12-381`, `BLS12-377`, `BW6-761`)

| Curve & `SexTNFS` Floor (`54`/`58`) | SRS $D$ | Opt. $d^* \le D$ & $\log_2 d_{\mathrm{eff}}$ | $\log_2 N$ | $M=1$ Cheon: $G_1$ ops / **Bit-Ops** | $M=2^{10}$ Per-Key: $G_1$ ops / **Bit-Ops** ($T_{\mathrm{pre}}^{\mathrm{bits}}$) | $M=2^{20}$ Per-Key: $G_1$ ops / **Bit-Ops** ($T_{\mathrm{pre}}^{\mathrm{bits}}$) | Beats `SexTNFS` or $<2^{95}$? |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: |
| **`BN254`** ($\log_2 r = 253.6$) | $2^{20}$ | $2^{20}$ ($22.59$) | $231.02$ | $123.1$ / **$138.1$** | $118.8$ / **$133.8$** ($143.8$) | $113.8$ / **$128.8$** ($148.8$) | **NO** ($+37\text{ to }+48$b) |
| `SexTNFS`: **$101.1\text{–}103.5$b** | $2^{28}$ | $29 \cdot 2^{23}$ ($30.44$) | $223.16$ | $119.2$ / **$134.2$** | $114.9$ / **$129.9$** ($139.9$) | $109.9$ / **$124.9$** ($144.9$) | **NO** ($+33\text{ to }+44$b) |
| Online: $2^{56}$ ops; RAM $4.5$ PB | $2^{32}$ | $29 \cdot 2^{27}$ ($34.44$) | $219.16$ | $117.2$ / **$132.2$** | $112.9$ / **$127.9$** ($137.9$) | $107.9$ / **$122.9$** ($142.9$) | **NO** ($+31\text{ to }+42$b) |
| **`BLS12-381`** ($\log_2 r = 254.9$) | $2^{20}$ | $2^{20}$ ($22.59$) | $232.27$ | $123.8$ / **$138.8$** | $119.4$ / **$134.4$** ($144.4$) | $114.4$ / **$129.4$** ($149.4$) | **NO** ($+16\text{ to }+27$b) |
| `SexTNFS`: **$122.4\text{–}125.3$b** | $2^{28}$ | $2^{28}$ ($30.59$) | $224.27$ | $119.8$ / **$134.8$** | $115.4$ / **$130.4$** ($140.4$) | $110.4$ / **$125.4$** ($145.4$) | **NO** ($+12\text{ to }+23$b) |
| Online: $2^{67}$ ops; RAM $7.0$ EB | $2^{32}$ | $209 \cdot 2^{24}$ ($34.29$) | $220.57$ | $117.9$ / **$132.9$** | $113.6$ / **$128.6$** ($138.6$) | $108.6$ / **$123.6$** ($143.6$) | **NO** ($+10\text{ to }+21$b) |
| **`BLS12-377`** ($\log_2 r = 252.2$) | $2^{20}$ | $2^{20}$ ($22.59$) | $229.64$ | $122.4$ / **$137.4$** | $118.1$ / **$133.1$** ($143.1$) | $113.1$ / **$128.1$** ($148.1$) | **NO** ($+15\text{ to }+26$b) |
| `SexTNFS`: **$122.5\text{–}125.4$b** | $2^{28}$ | $2^{28}$ ($30.59$) | $221.64$ | $118.4$ / **$133.4$** | $114.1$ / **$129.1$** ($139.1$) | $109.1$ / **$124.1$** ($144.1$) | **NO** ($+11\text{ to }+22$b) |
| Online: $2^{67}$ ops; RAM $7.0$ EB | $2^{32}$ | $2^{32}$ ($34.59$) | $217.64$ | $116.4$ / **$131.4$** | $112.1$ / **$127.1$** ($137.1$) | $107.1$ / **$122.1$** ($142.1$) | **NO** ($+9\text{ to }+20$b) |
| **`BW6-761`** ($\log_2 r = 376.8$) | $2^{20}$ | $2^{20}$ ($22.59$) | $354.17$ | $185.2$ / **$200.2$** | $180.9$ / **$195.9$** ($205.9$) | $175.9$ / **$190.9$** ($210.9$) | **NO** ($+81\text{ to }+91$b) |
| `SexTNFS`: **$119.6\text{–}120.6$b** | $2^{28}$ | $2^{28}$ ($30.59$) | $346.17$ | $181.2$ / **$196.2$** | $176.9$ / **$191.9$** ($201.9$) | $171.9$ / **$186.9$** ($206.9$) | **NO** ($+77\text{ to }+87$b) |
| Online: $2^{67}$ ops; RAM $1.8$ EB | $2^{32}$ | $2^{32}$ ($34.59$) | $342.17$ | $179.2$ / **$194.2$** | $174.9$ / **$189.9$** ($199.9$) | $169.9$ / **$184.9$** ($204.9$) | **NO** ($+75\text{ to }+85$b) |

*(Note on RAM & Extreme Precomp: Optimal multi-target Cheon uses tiny RAM $S^* = M \le 2^{20}$ endpoints $\approx 64$ MB. Pushing storage to an impossible $S = 2^{60}$ endpoints ($\approx 64$ EB) on `BLS12-377` at $D = 2^{32}$ still requires $T_{\mathrm{pre}} = 2^{161.1}$ bit-ops and $T_{\mathrm{on}} = 2^{101.1}$ bit-ops—worse than `SexTNFS` on BOTH axes! Even at an unphysical $D = 2^{47}$ SRS on `BLS12-377` ($\approx 4.5$ PB SRS), $M=1$ Cheon sits at $2^{123.7}$ bit-ops, still above `SexTNFS` $2^{122.5}$ and $+28.7$ bits above $2^{95}$.)*

---

## 2. Exact Axiom Usage & Needed Assumptions

- **100% Unconditional (`AXIOMS.md` & Elementary Number Theory):** `T12` (`DLP` $\in \mathsf{UP}\cap\mathsf{coUP}$), `T30.5` (`GLV`/GGM lower bounds), `T32.2` (`AI-GGM` $S\cdot T^2 = \tilde{\Omega}(\ell/u)$), `T35.3`/`T35.4`/`T35.7` (`SexTNFS` baselines). **Theorems 1.1, 1.2, and 1.3(3)** are 100% unconditional (zero `G1`, zero `ERH`, zero heuristics).
- **Generic-Group Lower Bounds:** Theorem 1.3(1)–(2) lower bounds hold in the `GGM` / `AI-GGM` (Shoup 1997; Yun 2015; Corrigan-Gibbs–Kogan 2018); upper bounds are explicit and unconditional.

---

## 3. Exact Bottleneck / Surviving Frontier

1. **Double Lock Sealing Deployed SNARK SRS Ceremonies Against Cheon:**
   - *First wall (Variable-Base Scalar-Mult Penalty $+7.3$ bits):* Because Cheon's subgroup $\langle \zeta^d \rangle \le \mathbb{F}_r^*$ acts multiplicatively on exponents, random-walk steps cannot use small scalars ($c \notin \langle \zeta^d \rangle$ w.h.p.) and incur a full variable-base `GLV` scalar multiplication ($\approx 160$ $G_1$ ops), pushing `BLS12-377` at $D = 2^{32}$ from $2^{109.1}$ steps to $2^{116.4}$ $G_1$ ops $= 2^{131.4}$ bit-ops.
   - *Second wall (Precomputation Dominance of `SexTNFS`):* Because `SexTNFS` achieves $L_{p^k}[1/3]$ in $G_T$ completely independent of $D$, its one-time precomputation ($2^{101.1}$ on `BN254`, $2^{119.6}$ on `BW6-761`, $2^{122.4}\text{–}2^{122.5}$ on `BLS12`) **strictly dominates** Cheon for every realistic ceremony size $D \le 2^{32}$ and every batch size $M \le 2^{20}$—and breaks *every* subsequent ceremony in $2^{56}\text{–}2^{67}$ online ops!
2. **Exact Security Margin Above $2^{95}$ / $2^{85}$:** Even under the most favorable combination (`BLS12-377`, $D = 2^{32}$, $M = 2^{20}$ all-keys amortized, Groth16 $G_T$ $-0.4$b edge), Cheon remains at **$2^{121.7}$ bit-ops/key** ($+26.7$ bits above $2^{95}$, $+36.7$ bits above $2^{85}$, with $T_{\mathrm{pre}} = 2^{141.7}$ bit-ops).

---

## 4. Red-Team Self-Check

- **Relativization (`T6`), Promise Gaps, & `PH`-Collapse (`T25.1`):** Purely concrete algebraic number theory and generic-group analysis on total `DLP`/`q-SDH` instances; zero promise-gap or `PH`-collapse issues.
- **Branch `55` Arithmetic Slip Caught & Corrected (`Theorem 1.1(3)`):** Caught that Branch `55` misstated $v_2(r-1) = 1$ on `BN254` by overlooking $3u + 1 \equiv 0 \pmod 2$ in $6u^3+6u^2+3u+1$; proved $v_2(r-1) = 28$ directly via $2$-adic Hensel lifting.
- **Subtle `GLV`-Saturation & Multi-Target First-Key Traps Caught (`Theorems 1.2 & 1.3`):** Avoided both (i) double-counting $-1 \in \mu_6$ when $d$ saturates $v_2(r-1)$ (discovering the superior non-power-of-$2$ divisors $29 \cdot 2^{23}, 29 \cdot 2^{27}, 209 \cdot 2^{24}$), and (ii) claiming $\sqrt{N/M}$ for zero-precomputation first-key break (proving the $\Omega(\sqrt{N})$ GGM floor for $M \le \sqrt{N}$).
- **BSGS Fixed-Base Comb Check:** Even with an impossible $S = \sqrt{N} \approx 2^{109}$ RAM BSGS table cutting step cost from $2^{7.3}$ to $2^{4.0}$ $G_1$ ops ($w=16$ comb), `BLS12-377` ($D=2^{32}, M=1$) stays at $2^{128.1}$ bit-ops—still strictly worse than `SexTNFS`.

---

## 5. External Theorems Cited

1. **Cheon (EUROCRYPT 2006 / J. Cryptology 2010):** *Discrete Logarithm Problems with Auxiliary Inputs* ($r \pm 1$ attacks).
2. **Brown–Gallant (ePrint 2004/306):** *The Static Diffie–Hellman Problem*.
3. **Kim–Cheon (PKC 2012); Sakemi–Hanaoka–Izu–Takenaka–Yasuda (2012):** Multi-divisor & pairing-assisted auxiliary-input attacks.
4. **Corrigan-Gibbs–Kogan (EUROCRYPT 2018); Bernstein–Lange (2013):** `AI-GGM` $S \cdot T^2 = \Theta(N)$ lower/upper bounds via random-self-reducible DP tables.
5. **Kuhn–Struik (SAC 2001); Yun (EUROCRYPT 2015):** Multi-target `DLP` $\Omega(\sqrt{N})$ first-key floor and $O(\sqrt{MN})$ all-$M$-keys bound.

---

## 6. Recommended Next Dispatches

1. **`MNT4-753` ($k=4$, $Q = 2^{3010}$) Precomputation Floor:** Evaluate Coda/Mina's `MNT4-753` (whose $Q = 2^{3010}$ is *smaller* than `BN254`'s $Q = 2^{3043}$!) to determine whether `MNT4-753` breaks below `BN254`'s $2^{101.1}$ bit-op floor or stays above it due to $\lambda = 2$.
2. **Non-Pairing 2-Adic SNARK Curves (`Pasta`: `Pallas`/`Vesta`, `secp256k1`):** Since `Pallas`/`Vesta` have $2^{32} \mid (r-1)$ and NO pairing (so `SexTNFS` is unavailable!), Cheon's $2^{132}$ bit-op SRS attack *is* the best attack for $D=2^{32}$—audit whether any non-pairing SNARK curve with $D \ge 2^{32}$ or smaller $r$ (e.g., 192-bit / 224-bit curves) crosses below $2^{95}$ bit-ops.
3. **Multi-Target Online `SexTNFS` Stage-1 Amortization on `BN254`:** Determine whether breaking *any one* of $M$ targets in `SexTNFS` Stage-1 ECM beats the $2^{56}$ single-target online floor via shared ECM curves or batch smoothness trees.
