# Branch 59 Scratchpad — Exact Concrete Preprocessed Index-Calculus Calculations for $E(\mathbb{F}_{p^m})$, $m \in \{2, 3, 4, 5, 6\}$

## 1. Exact Decomposition Costs $T_{\mathrm{dec}}(m, p)$ (in $\mathbb{F}_p$-mults and Bit-Ops)

### 1.1 Field Multiplication Cost Model
For $b = \lceil \log_2 p \rceil$ (or $b = N = \log_2 r$ for $\mathbb{F}_r$-ops):
$$M_{\mathrm{bit}}(b) = \begin{cases} 2 b^2 & (b \le 64), \\ 2 \cdot 64^2 \cdot (b/64)^{\log_2 3} & (b > 64). \end{cases}$$
Values of $\log_2 M_{\mathrm{bit}}(b)$:
- $b = 22$: $2 \cdot 484 = 968 \implies 9.92$ bits.
- $b = 26$: $2 \cdot 676 = 1352 \implies 10.40$ bits.
- $b = 32$: $2 \cdot 1024 = 2048 \implies 11.00$ bits.
- $b = 43$: $2 \cdot 1849 = 3698 \implies 11.85$ bits.
- $b = 51$: $2 \cdot 2601 = 5202 \implies 12.34$ bits.
- $b = 64$: $2 \cdot 4096 = 8192 \implies 13.00$ bits.
- $b = 85$: $8192 \cdot (85/64)^{1.58496} = 8192 \cdot 1.568 \approx 12845 \implies 13.65$ bits.
- $b = 127$: $8192 \cdot (127/64)^{1.58496} = 8192 \cdot 2.963 \approx 24273 \implies 14.57$ bits.
- $b = 128$: $8192 \cdot 3 = 24576 \implies 14.59$ bits.
- $b = 256$: $8192 \cdot 9 = 73728 \implies 16.17$ bits.

### 1.2 Exact $T_{\mathrm{dec}}(m, p)$ for $m = 2, 3, 4, 5, 6$

For $m$ equations $F_0, \dots, F_{m-1}$ of degree $d = 2^{m-1}$ in $m$ variables $(e_1, \dots, e_m) \in \mathbb{F}_p^m$:
- Macaulay degree of regularity: $D_{\mathrm{Mac}}(m) = m(2^{m-1} - 1) + 1$.
- Number of monomials of degree $\le D_{\mathrm{Mac}}(m)$: $M_{\mathrm{Mac}}(m) = \binom{D_{\mathrm{Mac}}(m) + m}{m}$.
- Number of monomials per equation (row sparsity of $\widetilde{S}_{m+1}$): $w_{\mathrm{eq}}(m) = \binom{2^{m-1} + m}{m}$.
- Number of $\overline{\mathbb{F}}_p$-solutions (ideal degree / Bézout bound): $D_{\mathrm{sol}}(m) \le (2^{m-1})^m = 2^{m(m-1)}$.
  (More tightly: for $m=2$, $D_{\mathrm{sol}}(2) = 4$; for $m=3$, $D_{\mathrm{sol}}(3) \le 64$, generic $48$ or $32$ due to $e_3^4$ missing in $F_1, F_2$.)

Let's compute the exact table of $(d, D_{\mathrm{Mac}}, M_{\mathrm{Mac}}, w_{\mathrm{eq}})$:

1. **$m = 2$ (Direct Quartic Elimination — Gaudry 2009):**
   - $S_3(X_1, X_2, x_R) \implies \widetilde{S}_3(e_1, e_2; x_R) = e_2^2 + (-4x_R^2 - 2a)e_2 - 2x_R e_1 e_2 + x_R^2 e_1^2 + (-2ax_R - 4b)e_1 + (a^2 - 4bx_R) = 0$.
   - Writing $\mathbb{F}_{p^2} = \mathbb{F}_p[\theta]/(\theta^2 - \delta)$: the $\theta$-component $F_1(e_1, e_2) = 0$ has **zero $e_2^2$ term**, so it is linear in $e_2$:
     $$e_2 = -\frac{u_1 e_1^2 + c_1 e_1 + c_0}{2 v_1 e_1 + (4 u_1 + 2 a_1)}.$$
   - Substituting into $F_0(e_1, e_2) = 0$ and clearing denominator yields a univariate quartic $P(e_1) = 0$ in $\approx 25$ $\mathbb{F}_p$-mults.
   - Finding all $\mathbb{F}_p$-roots of $P(e_1)$ via $\gcd(P(t), t^p - t)$ + quadratic/quartic splitting takes $\approx 12 \log_2 p$ $\mathbb{F}_p$-mults, plus $\approx 2 \log_2 p$ for square-root checks on $e_1^2 - 4e_2$ and $y_1^2 = x_1^3 + ax_1 + b$.
   - **Exact $T_{\mathrm{dec}}(2, p) \approx 14 \log_2 p$ $\mathbb{F}_p$-mults.**
     - At $b_p = 64$ ($N=128$): $14 \cdot 64 = 896 \approx 2^{9.81}$ $\mathbb{F}_p$-mults $\implies 2^{9.81 + 13.00} = 2^{22.8}$ bit-ops.
     - At $b_p = 127$ (`FourQ`, $N=254$): $14 \cdot 127 = 1778 \approx 2^{10.80}$ $\mathbb{F}_p$-mults $\implies 2^{10.80 + 14.57} = 2^{25.4}$ bit-ops.

2. **$m = 3$ (`F4`/Macaulay on $\widetilde{S}_4$):**
   - $d = 4$, $D_{\mathrm{Mac}}(3) = 3(3)+1 = 10$, $M_{\mathrm{Mac}}(3) = \binom{13}{3} = 286 \approx 2^{8.16}$.
   - $w_{\mathrm{eq}}(3) = \binom{7}{3} = 35 \approx 2^{5.13}$.
   - Dense Macaulay ($\frac{1}{3} M^3$): $\frac{1}{3} (286)^3 = 7.80 \times 10^6 \approx 2^{22.89}$ $\mathbb{F}_p$-mults.
   - Strassen Macaulay ($M^{2.807}$): $(286)^{2.807} \approx 2^{22.90}$ $\mathbb{F}_p$-mults.
   - Sparse Block Wiedemann on Macaulay ($3 w_{\mathrm{eq}} M^2$): $3 \cdot 35 \cdot 286^2 = 8.59 \times 10^6 \approx 2^{23.03}$ (not smaller than $\frac{1}{3} M^3$ at $m=3$!).
   - Actual `F4` (Gaudry 2009; Joux–Vitse 2013; PKM 2016): because $e_3^4$ cancels in $F_1, F_2$, `F4` terminates at degree $D = 8$ ($\binom{11}{3} = 165$ monomials; largest step matrix $\sim 120 \times 165$), costing $\approx \frac{1}{3} (165)^3 \approx 1.50 \times 10^6 \approx 2^{20.5}$ $\mathbb{F}_p$-mults (plus `FGLM` $\approx 3 \cdot 48^3 \approx 2^{18.3}$ and CZ root-finding $\approx 2^{14}$).
   - **Bracket for $T_{\mathrm{dec}}(3, p)$:** **$2^{20.5}$ (optimistic `F4`) to $2^{22.9}$ (generic Macaulay) $\mathbb{F}_p$-mults** (use $2^{20.5}$ for optimistic lower-bound / attack cost, $2^{22.9}$ for conservative).
     - At $b_p = 43$ ($N=128$): $2^{20.5 + 11.85} = 2^{32.4}$ to $2^{34.8}$ bit-ops.
     - At $b_p = 85$ ($N=256$): $2^{20.5 + 13.65} = 2^{34.2}$ to $2^{36.6}$ bit-ops.

3. **$m = 4$ (`F4` / Sparse Wiedemann / HPST on $\widetilde{S}_5$):**
   - $d = 8$, $D_{\mathrm{Mac}}(4) = 4(7)+1 = 29$, $M_{\mathrm{Mac}}(4) = \binom{33}{4} = 40{,}920 \approx 2^{15.32}$.
   - $w_{\mathrm{eq}}(4) = \binom{12}{4} = 495 \approx 2^{8.95}$.
   - Dense Macaulay ($\frac{1}{3} M^3$): $\frac{1}{3} (40920)^3 \approx 2.28 \times 10^{13} \approx 2^{44.38}$ $\mathbb{F}_p$-mults.
   - Strassen Macaulay ($M^{2.807}$): $2^{15.32 \times 2.807} = 2^{43.00}$ $\mathbb{F}_p$-mults.
   - Sparse Wiedemann on Macaulay ($3 w_{\mathrm{eq}} M^2$): $3 \cdot 495 \cdot (40920)^2 \approx 2.49 \times 10^{12} \approx 2^{41.18}$ $\mathbb{F}_p$-mults!
   - Wait: what about **HPST (2015) / PKM (2016) first-fall degree** for $m = 4$?
     In PKM (2016), because $e_4^8$ vanishes in $F_1, F_2, F_3$, the effective degree of regularity drops by $\sim 2\text{–}3$ (say $D = 26$: $\binom{30}{4} = 27{,}405 \approx 2^{14.74}$):
     Sparse Wiedemann at $D=26$: $3 \cdot 495 \cdot (27405)^2 \approx 1.12 \times 10^{12} \approx 2^{40.0}$ $\mathbb{F}_p$-mults!
     (And `FGLM` for $D_{\mathrm{sol}} \le 8^4 = 4096$ costs $4 \cdot 4096^3 \approx 2^{38}$ $\mathbb{F}_p$-mults, or sparse FGLM $O(m D_{\mathrm{sol}}^2) \approx 2^{26}$.)
   - **Bracket for $T_{\mathrm{dec}}(4, p)$:** **$2^{40.0}$ (optimistic sparse Wiedemann / PKM) to $2^{44.4}$ (dense Macaulay) $\mathbb{F}_p$-mults.**
     - At $b_p = 32$ ($N=128$): $2^{40.0 + 11.0} = 2^{51.0}$ to $2^{55.4}$ bit-ops.
     - At $b_p = 64$ ($N=256$): $2^{40.0 + 13.0} = 2^{53.0}$ to $2^{57.4}$ bit-ops.

4. **$m = 5$ (`F4` / Sparse Wiedemann on $\widetilde{S}_6$):**
   - $d = 16$, $D_{\mathrm{Mac}}(5) = 5(15)+1 = 76$, $M_{\mathrm{Mac}}(5) = \binom{81}{5} = 25{,}621{,}596 \approx 2^{24.61}$.
   - $w_{\mathrm{eq}}(5) = \binom{21}{5} = 20{,}349 \approx 2^{14.31}$.
   - Dense Macaulay ($\frac{1}{3} M^3$): $2^{73.83 - 1.58} = 2^{72.25}$ $\mathbb{F}_p$-mults.
   - Strassen Macaulay ($M^{2.807}$): $2^{24.61 \times 2.807} = 2^{69.08}$ $\mathbb{F}_p$-mults.
   - Sparse Wiedemann on Macaulay ($3 w_{\mathrm{eq}} M^2$): $2^{1.58 + 14.31 + 49.22} = 2^{65.11}$ $\mathbb{F}_p$-mults!
   - Optimistic PKM ($D \approx 72$, $\binom{77}{5} = 19{,}741{,}301 \approx 2^{24.23}$): $3 w_{\mathrm{eq}} M^2 \approx 2^{64.35}$ $\mathbb{F}_p$-mults.
   - **Bracket for $T_{\mathrm{dec}}(5, p)$:** **$2^{64.4}$ (optimistic sparse Wiedemann) to $2^{72.3}$ (dense Macaulay) $\mathbb{F}_p$-mults.**
     - At $b_p = 26$ ($N=128$): $2^{64.4 + 10.4} = 2^{74.8}$ to $2^{82.7}$ bit-ops.
     - At $b_p = 51$ ($N=256$): $2^{64.4 + 12.34} = 2^{76.7}$ to $2^{84.6}$ bit-ops.

5. **$m = 6$ — TWO DISTINCT METHODS!**
   - **Method 6A: Direct $\widetilde{S}_7$ over $\mathbb{F}_p$ ($r = 6$, $V = \mathbb{F}_p$):**
     * $d = 32$, $D_{\mathrm{Mac}}(6) = 6(31)+1 = 187$, $M_{\mathrm{Mac}}(6) = \binom{193}{6} \approx 6.65 \times 10^{10} \approx 2^{35.95}$.
     * $w_{\mathrm{eq}}(6) = \binom{38}{6} = 2{,}760{,}681 \approx 2^{21.40}$.
     * Dense Macaulay ($\frac{1}{3} M^3$): $2^{107.85 - 1.58} = 2^{106.27}$ $\mathbb{F}_p$-mults.
     * Strassen Macaulay ($M^{2.807}$): $2^{35.95 \times 2.807} = 2^{100.91}$ $\mathbb{F}_p$-mults.
     * Sparse Wiedemann on Macaulay ($3 w_{\mathrm{eq}} M^2$): $2^{1.58 + 21.40 + 71.90} = 2^{94.88}$ $\mathbb{F}_p$-mults!
     * **Bracket for $T_{\mathrm{dec}}(6, p)$:** **$2^{94.9}$ (sparse Wiedemann) to $2^{106.3}$ (dense Macaulay) $\mathbb{F}_p$-mults.**
       - At $b_p = 43$ ($N=256$): $2^{94.9 + 11.85} = 2^{106.8}$ to $2^{118.1}$ bit-ops!
   - **Method 6B: Subfield $\widetilde{S}_4$ over $\mathbb{F}_{p^2}$ ($r = 3$, $V = \mathbb{F}_{p^2} \subset \mathbb{F}_{p^6}$):**
     * Exactly $r = 3$ over $\mathbb{F}_{p^2}$ ($\mu_2 = 3$ $\mathbb{F}_p$-mults per $\mathbb{F}_{p^2}$-mult)!
     * **Bracket:** $3 \cdot T_{\mathrm{dec}}(3) = \mathbf{2^{22.1}}$ (optimistic `F4`) to $\mathbf{2^{24.5}}$ (generic Macaulay) $\mathbb{F}_p$-mults!
       - At $b_p = 22$ ($N=128$): $2^{22.1 + 9.92} = 2^{32.0}$ to $2^{34.4}$ bit-ops!
       - At $b_p = 43$ ($N=256$): $2^{22.1 + 11.85} = 2^{34.0}$ to $2^{36.4}$ bit-ops!
   - **WAIT A SECOND!** Look at $m = 6$ Method 6B vs. Method 6A:
     Method 6B (`r = 3` over $\mathbb{F}_{p^2}$) is **$2^{73}\times$ FASTER** per decomposition than Method 6A (`r = 6` over $\mathbb{F}_p$), while still having $|\mathcal{F}_V| = \frac{1}{2} Q^{1/3}$!

---

## 2. Exact Concrete Precomputation Cost $T_{\mathrm{pre}}(m, Q)$ (Including Exact Constants!)

Let's carefully derive $T_{\mathrm{pre}}(m, Q)$ for BOTH:
- **Regime I (Optimal-Precomputation Index Calculus — Unbalanced/Balanced `0-LP` vs. `DLP`):**
  What is the MINIMUM total one-time precomputation $T_{\mathrm{pre}}(m, Q)$ to compute a factor base $\mathcal{F}_0$ of size $B \le |\mathcal{F}_V| = \frac{1}{2} Q^{1/r}$?
  Let's compute BOTH:
  1. **`0-LP` (Direct Relation Collection on $\mathcal{F}_0$ of size $B$, no large primes):**
     - Relation hit probability: $p_0(B) = \frac{(2B)^r}{r!\, Q} = \frac{2^r}{r!} \frac{B^r}{Q}$.
     - Need $\approx 1.05 B$ relations (for a $B \times B$ matrix of rank $B$), so:
       $$T_{\mathrm{rel}}^{\text{0-LP}}(B) = \frac{r!}{2^r} \frac{Q}{B^{r-1}} \cdot T_{\mathrm{dec}}^{\mathrm{bit}}(r, p).$$
     - `LA` cost (`Block Wiedemann` on $\pm 1$ matrix with `SGE`):
       $$T_{\mathrm{LA}}^{\text{0-LP}}(B) \approx 1.5 r B^2 \cdot N \text{ bit-ops}.$$
     - Balancing $T_{\mathrm{rel}}^{\text{0-LP}}(B) = T_{\mathrm{LA}}^{\text{0-LP}}(B)$:
       $$B^{r+1} = \frac{r!}{2^r \cdot 1.5 r N} Q \cdot T_{\mathrm{dec}}^{\mathrm{bit}}(r, p) \implies B_{\text{0-LP}}^* = \left(\frac{(r-1)!}{1.5 \cdot 2^r N} Q \cdot T_{\mathrm{dec}}^{\mathrm{bit}}\right)^{\frac{1}{r+1}},$$
       provided $B_{\text{0-LP}}^* \le \frac{1}{2} Q^{1/r}$!
       And at $B = B_{\text{0-LP}}^*$, the total precomputation is:
       $$T_{\mathrm{pre}}^{\text{0-LP}} \approx 2 T_{\mathrm{LA}}(B_{\text{0-LP}}^*) = 3 r N \cdot (B_{\text{0-LP}}^*)^2 = O\!\left(Q^{\frac{2}{r+1}} \cdot (T_{\mathrm{dec}}^{\mathrm{bit}})^{\frac{2}{r+1}}\right)!$$
     - **WAIT A SECOND!! CHECK THAT EXPONENT!**
       - For $r = 3$: $\frac{2}{r+1} = \frac{2}{4} = \frac{1}{2}$! So `0-LP` gives $Q^{1/2} (T_{\mathrm{dec}})^{1/2}$ (slower than Pollard-$\rho$!).
       - For $r = 4$: $\frac{2}{r+1} = \frac{2}{5} = 0.40$!
       - For $r = 5$: $\frac{2}{r+1} = \frac{2}{6} = 0.333$!
       - For $r = 6$: $\frac{2}{r+1} = \frac{2}{7} = 0.286$!

  2. **`DLP` (Double Large Prime — Gaudry–Thomé–Thériault–Diem 2007):**
     - Factor base $\mathcal{F}_0$ of size $B \ll p$, large prime pool $\mathcal{L} = \mathcal{F}_V \setminus \mathcal{F}_0$ of size $L = \frac{1}{2} Q^{1/r} - B \approx \frac{1}{2} Q^{1/r}$.
     - Wait: in `DLP`, we keep:
       * Full relations (`0-LP`): $r$ points in $\mathcal{F}_0$, prob $p_0 = \frac{2^r B^r}{r! Q}$.
       * `1-LP` relations: $r-1$ points in $\mathcal{F}_0$, $1$ in $\mathcal{L}$, prob $p_1 = \frac{2^r B^{r-1} L}{(r-1)! Q} \approx \frac{2^{r-1} B^{r-1}}{(r-1)! Q^{1 - 1/r}}$.
       * `2-LP` relations: $r-2$ points in $\mathcal{F}_0$, $2$ in $\mathcal{L}$, prob $p_2 = \frac{2^r B^{r-2} L^2}{(r-2)! 2! Q} \approx \frac{2^{r-3} B^{r-2}}{(r-2)! Q^{1 - 2/r}}$.
     - How many trials $K$ are needed to generate $B$ independent cycles in the 2-LP graph on $L$ vertices?
       By Gaudry–Thomé–Thériault–Diem (2007, Thm 1 / Nagao 2010):
       We need the number of 2-LP edges $E_2 = K p_2$ to exceed the giant-component threshold $E_2 \approx c_2 L$ (with $c_2 \approx 2$ to get $\Theta(L)$ cycles, or specifically to get $B$ cycles we need $E_2 \approx L + B$? No: once $E_2 > \frac{1}{2} L$, the number of cycles grows as $E_2 - L$ once $E_2 > L$, or in the sparse regime $E_2 = \sqrt{B L}$ gives $\Theta(B)$ cycles? NO! A random graph with $M$ edges on $L$ vertices has $M - L + c(G)$ independent cycles! Since $c(G) \ge L - M$, you can have at most $M - (L - c(G))$ cycles. Actually, when $M \ll L$, the number of cycles is $O((M/L)^3) \ll 1$; you MUST reach the giant component threshold $M \ge L/2$ to get $\Theta(L)$ cycles, OR restrict the large-prime pool to a subset $\mathcal{L}' \subseteq \mathcal{L}$ of size $L' \le L$!).
     - **AHA!! SHRINKING $\mathcal{L}'$ TO SIZE $L' \le \frac{1}{2} Q^{1/r}$!!**
       Let's optimize $L'$!
       If we restrict large primes to $\mathcal{L}'$ of size $L' \in [B, \frac{1}{2} Q^{1/r}]$, we need $E_2 \approx 2 L'$ edges (giving $\approx L'$ independent cycles, so we choose $L' \ge B$ — specifically $L' = \max(B, L_{\mathrm{opt}})$!).
       Then the number of trials is:
       $$K = \frac{2 L'}{p_2(B, L')} = \frac{2 L' \cdot (r-2)! 2! Q}{2^r B^{r-2} (L')^2} = \frac{4 (r-2)! Q}{2^r B^{r-2} L'}.$$
       Notice that $K$ is **STRICTLY DECREASING** in $L'$! So to minimize $K$, we ALWAYS take the FULL large-prime pool $L' = L = \frac{1}{2} Q^{1/r}$!!
       Let's plug in $L' = \frac{1}{2} Q^{1/r}$:
       $$K = \frac{4 (r-2)! Q}{2^r B^{r-2} \cdot \frac{1}{2} Q^{1/r}} = \frac{8 (r-2)!}{2^r} \frac{Q^{1 - 1/r}}{B^{r-2}}!$$
       WAIT A SECOND! Check the exponent of $K$!
       - $K = \Theta\big(Q^{1 - 1/r} / B^{r-2}\big)$!
       - And `LA` on the $B \times B$ merged matrix (row weight $w_{\mathrm{DLP}} \approx 40$) costs:
         $$T_{\mathrm{LA}}^{\mathrm{DLP}}(B) \approx 3 w_{\mathrm{DLP}} B^2 N \approx 120 B^2 N \text{ bit-ops}.$$
       - Balancing $T_{\mathrm{rel}}^{\mathrm{DLP}}(B) = K \cdot T_{\mathrm{dec}}^{\mathrm{bit}}$ against $T_{\mathrm{LA}}^{\mathrm{DLP}}(B) = 120 B^2 N$:
         $$B^r = \frac{8 (r-2)!}{120 \cdot 2^r N} Q^{1 - 1/r} T_{\mathrm{dec}}^{\mathrm{bit}} \implies B_{\mathrm{DLP}}^* = \left(\frac{(r-2)!}{15 \cdot 2^r N} Q^{1 - 1/r} T_{\mathrm{dec}}^{\mathrm{bit}}\right)^{1/r}!$$
       - Check the exponent of $B_{\mathrm{DLP}}^*$ and $T_{\mathrm{pre}}^{\mathrm{DLP}} \approx 240 N (B_{\mathrm{DLP}}^*)^2$:
         $$B_{\mathrm{DLP}}^* \propto Q^{\frac{r-1}{r^2}}, \qquad T_{\mathrm{pre}}^{\mathrm{DLP}} \propto Q^{\frac{2(r-1)}{r^2}} \cdot \left(T_{\mathrm{dec}}^{\mathrm{bit}}\right)^{\frac{2}{r}}!!$$
       - **CHECK THAT EXPONENT AGAINST BRANCH 31 / GAUDRY–THOMÉ–THÉRIAULT–DIEM (2007)!!**
         * $r = 2$: $\frac{2(1)}{4} = \frac{1}{2}$! (And $B_{\mathrm{DLP}}^* = O(1)$? Wait: at $r=2$, $B^{r-2} = B^0 = 1$, so $K = 2 Q^{1/2}$ independent of $B$! That's literally our **zero-LA signed-graph spanning tree** discovery!! $K = 4 \cdot \frac{1}{2} Q^{1/2} = 2 Q^{1/2}$ trials!)
         * $r = 3$: $\frac{2(2)}{9} = \frac{4}{9} \approx 0.4444$! (Matches Branch `31` $\tilde{O}(Q^{4/9})$!!)
         * $r = 4$: $\frac{2(3)}{16} = \frac{3}{8} = 0.375$! (Matches Branch `31` $\tilde{O}(Q^{3/8})$!!)
         * $r = 5$: $\frac{2(4)}{25} = \frac{8}{25} = 0.32$!
         * $r = 6$: $\frac{2(5)}{36} = \frac{5}{18} \approx 0.2778$!
       - **AND WAIT: WHAT ABOUT RECOVERING THE DISCRETE LOGS OF ALL $\frac{1}{2} Q^{1/r}$ POINTS IN $\mathcal{F}_V$ AFTER `DLP`?!**
         LOOK AT THE 2-LP GRAPH!
         In `DLP`, once `LA` solves $\log_G(P)$ for all $P \in \mathcal{F}_0$ (size $B$), EVERY edge in the 2-LP giant component has the form:
         $$s_1 L_1 + s_2 L_2 = a G - \sum_{j=3}^r s_j P_j \quad (P_j \in \mathcal{F}_0 \text{ KNOWN!}).$$
         Just like at $r = 2$, propagating along a spanning tree of the 2-LP giant component (size $\Theta(L) = \Theta(Q^{1/r})$) computes $\log_G(L_i)$ for **ALL $\Theta(Q^{1/r})$ points of $\mathcal{F}_V$** in $O(L) = O(Q^{1/r})$ $\mathbb{F}_r$-additions — which is **COMPLETELY NEGLIGIBLE** compared to $T_{\mathrm{pre}}^{\mathrm{DLP}} = \tilde{\Omega}(Q^{2(r-1)/r^2})$ for every $r \ge 3$ (since $\frac{1}{r} < \frac{2(r-1)}{r^2} \iff r > 2$)!
         - **HOWEVER**, storing all $\frac{1}{2} Q^{1/r}$ points requires **preprocessing RAM $\ge L = \frac{1}{2} Q^{1/r}$** (which is ALREADY needed to store the 2-LP graph during `DLP`!).
         - Notice: for $r = 3$, $L = \frac{1}{2} Q^{1/3} \approx 2^{84.3}$ at $N = 256$ (huge RAM, $2^{84.3}$ words $\approx 2^{89}$ bytes!).
         - For $r = 4$, $L = \frac{1}{2} Q^{1/4} \approx 2^{63.0}$ at $N = 256$ (still large, $\sim 10^{20}$ bytes).
         - For $r = 5$, $L = \frac{1}{2} Q^{1/5} \approx 2^{50.2}$ at $N = 256$.
         - For $r = 6$ (direct $V = \mathbb{F}_p$), $L = \frac{1}{2} Q^{1/6} \approx 2^{41.7}$ at $N = 256$.
         - For $r = 6$ (subfield $V = \mathbb{F}_{p^2}$, $r_{\mathrm{eff}} = 3$), $L = \frac{1}{2} Q^{1/3} \approx 2^{84.3}$ at $N = 256$.
       - **Check `B_DLP^*` validity condition ($B_{\mathrm{DLP}}^* \le \frac{1}{2} Q^{1/r}$):**
         If $T_{\mathrm{dec}}^{\mathrm{bit}}$ is SO large that $B_{\mathrm{DLP}}^* > \frac{1}{2} Q^{1/r}$, then you CANNOT take $B > \frac{1}{2} Q^{1/r}$; instead you are **capped at $B = \frac{1}{2} Q^{1/r}$** (full factor base $\mathcal{F}_V$, pure `0-LP`), where relation collection takes:
         $$T_{\mathrm{rel}}^{\mathrm{cap}} = \frac{1}{2} Q^{1/r} \cdot \frac{r!}{2^r} \cdot 2^r \cdot T_{\mathrm{dec}}^{\mathrm{bit}} = \frac{r!}{2} Q^{1/r} T_{\mathrm{dec}}^{\mathrm{bit}}!$$
         (Wait: check the hit prob at $B = \frac{1}{2} Q^{1/r}$: $p_0 = \frac{(2B)^r}{r! Q} = \frac{1}{r!}$! So each relation takes $r!$ trials, and collecting $B = \frac{1}{2} Q^{1/r}$ relations takes $\frac{r!}{2} Q^{1/r} T_{\mathrm{dec}}^{\mathrm{bit}}$!! Wait: why did Branch 46 write $\frac{r!}{2^r}$? Let's check!!
         OH!! CATCH!!
         In $\mathcal{F}_V = \{P \in E(\mathbb{F}_{p^m}) : x(P) \in \mathbb{F}_p\} / \{\pm 1\}$:
         How many $x \in \mathbb{F}_p$ have a point on $E(\mathbb{F}_{p^m})$? About $p/2$!
         So $|\mathcal{F}_V| = p/2$ (up to $\pm 1$), and the number of SIGNED points is $2 |\mathcal{F}_V| = p$!
         Wait: for a random $R \in E(\mathbb{F}_{p^m})$, how many unordered $m$-tuples $\{P_1, \dots, P_m\}$ of SIGNED points with $x(P_i) \in \mathbb{F}_p$ satisfy $P_1 + \dots + P_m = R$?
         There are $\frac{p^m}{m!} = \frac{Q}{m!}$ unordered $m$-tuples of signed points!
         Wait: each tuple sums to SOME point in $E(\mathbb{F}_{p^m})$ (size $Q$), so the expected number of representations of $R$ is $\frac{Q/m!}{Q} = \frac{1}{m!}$!
         Wait: in Branch 46 line 30:
         "Since unordered $m$-tuples of signed points in $\mathcal{F}_0$ cover $\approx \frac{(2B)^m}{m!}$ points of $E(\mathbb{F}_{p^m})$, each trial succeeds w.p. $p_{\mathrm{direct}} \approx \frac{(2B)^m}{m! Q}$."
         YES! When $B = \frac{1}{2} Q^{1/m}$, $2B = Q^{1/m}$, so $(2B)^m = Q$, and $p_{\mathrm{direct}} = \frac{1}{m!}$!!
         Branch 46 had a typo in Theorem 1.1(1) writing $\frac{m!}{2^m}$ instead of $m!$ at $\beta = 1/m$ (because they substituted $Q^{m\beta} = Q$ into $\frac{m!}{2^m} Q^{1-m\beta}$, forgetting that $B = \frac{1}{2} Q^{1/m}$ has the $\frac{1}{2}$ factor, so $(2B)^m = Q$ cancels $2^m$!).
         WHAT A GREAT CATCH!! Let's double check that:
         - For $B = Q^\beta \le \frac{1}{2} Q^{1/m}$, $(2B)^m = 2^m Q^{m\beta}$, so $p_{\mathrm{direct}} = \frac{2^m}{m!} Q^{m\beta - 1}$, and expected trials is $\frac{m!}{2^m} Q^{1 - m\beta}$.
         - At the maximum $B = \frac{1}{2} Q^{1/m}$ (so $\beta = \frac{1}{m} - \frac{1}{N}$), $2B = Q^{1/m}$, so $p_{\mathrm{direct}} = \frac{1}{m!}$, and expected trials is **$m!$** (NOT $\frac{m!}{2^m}$)!
         - Check $m = 2$: $2! = 2$ trials (probability $1/2$, since $p^2/2$ unordered pairs of signed points cover $p^2/2$ points of $E(\mathbb{F}_{p^2})$!). Indeed, $p_{\mathrm{direct}} = 1/2$, expected trials $= 2$!
         - Check $m = 3$: $3! = 6$ trials!
         - Check $m = 4$: $4! = 24$ trials!
         - Check $m = 5$: $5! = 120$ trials!
         - Check $m = 6$: $6! = 720$ trials!
         We should note this exact $2^m$ correction cleanly in our Red-Team / Theorem 1.1!)

---

## 3. Exact Numerical Calculations for $N = 256$ Bits and $N = 128$ Bits ($m = 2, 3, 4, 5, 6$)

Let's compute EVERY single number carefully by hand!

### A. Group Order $N = 256$ Bits ($Q = 2^{256}$; Pollard-$\rho$ $\approx 2^{146.5}$ bit-ops)

#### Case $m = 2$ (Generic 256-bit $E(\mathbb{F}_{p^2})$, $b_p = 128$; and `FourQ`, $b_p = 127$, $r \approx 2^{246}$)
- $|\mathcal{F}_V| = p/2 = 2^{127}$ (for `FourQ`: $2^{126}$).
- $T_{\mathrm{dec}}(2, 2^{128}) = 14 \cdot 128 = 1792 \approx 2^{10.81}$ $\mathbb{F}_p$-mults $\implies T_{\mathrm{dec}}^{\mathrm{bit}} = 2^{10.81 + 14.59} = 2^{25.4}$ bit-ops.
- **Full-$\mathcal{F}_V$ Preprocessing (Signed-Graph Spanning Tree, Zero LA):**
  - Need $K \approx 4 \cdot |\mathcal{F}_V| = 2p = 2^{129}$ trials (giving $\approx p = 2^{128}$ edges on $2^{127}$ vertices, average degree $4$, giant component $> 98\%$ of $\mathcal{F}_V$ and $\Theta(p)$ unbalanced cycles; or $K = 2^{130}$ for $> 99.97\%$).
  - $T_{\mathrm{pre}}^{\mathrm{bit}}(m=2) = 2^{129} \cdot 2^{25.4} = \mathbf{2^{154.4}}$ bit-ops (for `FourQ`: $2^{128} \cdot 2^{25.4} = \mathbf{2^{153.4}}$ bit-ops).
  - Preprocessing RAM: $O(p) \approx 2^{127}$ words ($\approx 2^{126}$ for `FourQ`).
  - Note: $T_{\mathrm{pre}}$ is **$\approx 2^{7.9}\times$ MORE expensive than Pollard-$\rho$** ($2^{146.5}$ bit-ops; $2^{13.3}\times$ more than `FourQ` $\rho$ at $2^{140.1}$)!
- **Online Cost at Advice $S = Q^\beta$ ($\beta \in (1/3, 1/2]$):**
  - At full $S = \frac{1}{2} Q^{1/2} = 2^{127}$ (`FourQ`: $2^{126}$):
    $T_{\mathrm{on}}^{\mathrm{bit}} = 2 \cdot T_{\mathrm{dec}}^{\mathrm{bit}} = \mathbf{2^{26.4}}$ bit-ops! (vs. `AI-GGM` $\sqrt{Q/S} \approx 2^{64.5}$ ops $\approx 2^{83.1}$ bit-ops; `FourQ` `AI-GGM` $\sqrt{r/S} \approx 2^{60}$ ops $\approx 2^{78.6}$ bit-ops.)
  - At shrunken $S = Q^{1/3} = 2^{85.3}$ (`FourQ`: $S = 2^{84.7}$):
    $T_{\mathrm{on}}^{\mathrm{bit}} = \frac{1}{2} Q^{1/3} \cdot T_{\mathrm{dec}}^{\mathrm{bit}} = 2^{84.3 + 25.4} = \mathbf{2^{109.7}}$ bit-ops (vs. `AI-GGM` $2^{85.3 + 18.6} = 2^{103.9}$ bit-ops — `AI-GGM` wins by $5.8$ bits at $\beta = 1/3$ because of $T_{\mathrm{dec}}$ vs. group-op constant!).
  - At $\beta = 0.40$ ($S = 2^{102.4}$):
    $T_{\mathrm{on}}^{\mathrm{bit}} = \frac{1}{2} Q^{0.20} \cdot 2^{25.4} = 2^{50.2 + 25.4} = \mathbf{2^{75.6}}$ bit-ops (vs. `AI-GGM` $2^{76.8 + 18.6} = 2^{95.4}$ bit-ops — **beats `AI-GGM` by $19.8$ bits**!).
  - Wait: what if you try to preprocess ONLY $S = Q^\beta$ ($\beta < 1/2$) using `0-LP` (space $S$)?
    $T_{\mathrm{pre}}^{\text{0-LP}} = \max(Q^{1-\beta} T_{\mathrm{dec}}, 3 B^2 N) \ge 2^{170.7 + \dots}$ (much worse than $2^{154.4}$!).

#### Case $m = 3$ (Generic 256-bit $E(\mathbb{F}_{p^3})$, $b_p = 85.33$)
- $|\mathcal{F}_V| = \frac{1}{2} Q^{1/3} = 2^{84.33}$.
- $T_{\mathrm{dec}}^{\mathrm{bit}}(3, 2^{85.3}) = 2^{34.2}$ (optimistic `F4`) to $2^{36.6}$ (generic Macaulay) bit-ops.
- **Optimal `DLP` Preprocessing:**
  Formula: $B_{\mathrm{DLP}}^* = \left(\frac{(r-2)!}{15 \cdot 2^r N} Q^{1 - 1/r} T_{\mathrm{dec}}^{\mathrm{bit}}\right)^{1/r}$.
  For $r = 3$, $N = 256 = 2^8$:
  - $\frac{1!}{15 \cdot 8 \cdot 256} = \frac{1}{30720} \approx 2^{-14.91}$.
  - $Q^{2/3} = 2^{170.67}$.
  - Optimistic ($T_{\mathrm{dec}}^{\mathrm{bit}} = 2^{34.2}$):
    $\log_2(B^3) = -14.91 + 170.67 + 34.2 = 189.96 \implies \log_2 B_{\mathrm{DLP}}^* = \mathbf{63.32}$ (valid since $63.32 < 84.33$!).
    Check `LA` cost: $120 B^2 N = 2^{6.91 + 126.64 + 8} = 2^{141.55}$ bit-ops.
    Check `Rel` cost: $K = \frac{8 \cdot 1!}{8} \frac{Q^{2/3}}{B} = 2^{170.67 - 63.32} = 2^{107.35}$ trials $\implies K \cdot T_{\mathrm{dec}}^{\mathrm{bit}} = 2^{107.35 + 34.2} = 2^{141.55}$ bit-ops! (EXACT BALANCE!)
    Total $T_{\mathrm{pre}}^{\mathrm{bit}}(m=3, \text{opt}) = 2 \cdot 2^{141.55} = \mathbf{2^{142.6}}$ bit-ops!
  - Conservative ($T_{\mathrm{dec}}^{\mathrm{bit}} = 2^{36.6}$):
    $\log_2(B^3) = 192.36 \implies \log_2 B_{\mathrm{DLP}}^* = 64.12$.
    Total $T_{\mathrm{pre}}^{\mathrm{bit}}(m=3, \text{cons}) = 2^{142.6 + \frac{2}{3}(2.4)} = \mathbf{2^{144.2}}$ bit-ops!
  - **COMPARE WITH POLLARD-$\rho$ ($2^{146.6}$ bit-ops):**
    At $N = 256$, $m = 3$ `DLP` preprocessing is **$2^{142.6\text{–}144.2}$ bit-ops**, already **$2.4\text{–}4.0$ bits FASTER than Pollard-$\rho$**!
  - **Online Cost:**
    - At full $S = \frac{1}{2} Q^{1/3} = 2^{84.3}$ (recovered for free from the 2-LP giant component spanning tree!):
      $T_{\mathrm{on}}^{\mathrm{bit}} = 3! \cdot T_{\mathrm{dec}}^{\mathrm{bit}} = 6 \cdot 2^{34.2\text{–}36.6} = \mathbf{2^{36.8\text{–}39.2}}$ bit-ops! (Instantaneous on a single CPU/GPU! vs. `AI-GGM` $\sqrt{2^{256 - 84.3}} \cdot 2^{18.6} = 2^{104.5}$ bit-ops — beats `AI-GGM` by **$65\text{–}68$ bits**!)
    - At $S = B_{\mathrm{DLP}}^* = 2^{63.3}$ (storing ONLY the core factor base $\mathcal{F}_0$):
      $T_{\mathrm{on}}^{\mathrm{bit}} = \frac{6}{8} Q^{1 - 3\beta} T_{\mathrm{dec}}^{\mathrm{bit}} = 2^{-0.42 + (256 - 189.96) + 34.2} = \mathbf{2^{99.8}}$ bit-ops (vs. `AI-GGM` $2^{(256-63.3)/2 + 18.6} = 2^{115.0}$ bit-ops — beats `AI-GGM` by **$15.2$ bits**!).

#### Case $m = 4$ (Generic 256-bit $E(\mathbb{F}_{p^4})$, $b_p = 64$)
- $|\mathcal{F}_V| = \frac{1}{2} Q^{1/4} = 2^{63.0}$.
- $T_{\mathrm{dec}}^{\mathrm{bit}}(4, 2^{64}) = 2^{53.0}$ (optimistic sparse Wiedemann / PKM) to $2^{57.4}$ (dense Macaulay) bit-ops.
- **Optimal `DLP` Preprocessing:**
  For $r = 4$, $N = 256 = 2^8$:
  - $\frac{2!}{15 \cdot 16 \cdot 256} = \frac{2}{61440} \approx 2^{-14.91}$.
  - $Q^{3/4} = 2^{192.0}$.
  - Optimistic ($T_{\mathrm{dec}}^{\mathrm{bit}} = 2^{53.0}$):
    $\log_2(B^4) = -14.91 + 192.0 + 53.0 = 230.09 \implies \log_2 B_{\mathrm{DLP}}^* = \mathbf{57.52}$ (valid since $57.52 < 63.0$!).
    Check `LA` cost: $120 B^2 N = 2^{6.91 + 115.05 + 8} = 2^{129.96}$ bit-ops.
    Check `Rel` cost: $K = \frac{8 \cdot 2!}{16} \frac{Q^{3/4}}{B^2} = 2^{192.0 - 115.05} = 2^{76.95}$ trials $\implies K \cdot T_{\mathrm{dec}}^{\mathrm{bit}} = 2^{76.95 + 53.0} = 2^{129.95}$ bit-ops! (EXACT BALANCE!)
    Total $T_{\mathrm{pre}}^{\mathrm{bit}}(m=4, \text{opt}) = 2 \cdot 2^{129.96} = \mathbf{2^{131.0}}$ bit-ops!
  - Conservative ($T_{\mathrm{dec}}^{\mathrm{bit}} = 2^{57.4}$):
    $\log_2(B^4) = 234.49 \implies \log_2 B_{\mathrm{DLP}}^* = 58.62$ ($< 63.0$).
    Total $T_{\mathrm{pre}}^{\mathrm{bit}}(m=4, \text{cons}) = 2^{131.0 + \frac{2}{4}(4.4)} = \mathbf{2^{133.2}}$ bit-ops!
  - **COMPARE WITH POLLARD-$\rho$ ($2^{146.6}$ bit-ops):**
    At $N = 256$, $m = 4$ `DLP` preprocessing is **$2^{131.0\text{–}133.2}$ bit-ops** — **$13.4\text{–}15.6$ bits FASTER than Pollard-$\rho$**!
  - **Online Cost:**
    - At full $S = \frac{1}{2} Q^{1/4} = 2^{63.0}$:
      $T_{\mathrm{on}}^{\mathrm{bit}} = 4! \cdot T_{\mathrm{dec}}^{\mathrm{bit}} = 24 \cdot 2^{53.0\text{–}57.4} = \mathbf{2^{57.6\text{–}62.0}}$ bit-ops! (vs. `AI-GGM` $2^{(256-63)/2 + 18.6} = 2^{115.1}$ bit-ops — beats `AI-GGM` by **$53\text{–}57.5$ bits**!)
    - At $S = B_{\mathrm{DLP}}^* = 2^{57.5}$:
      $T_{\mathrm{on}}^{\mathrm{bit}} = \frac{24}{16} Q^{1 - 4\beta} T_{\mathrm{dec}}^{\mathrm{bit}} = 2^{0.58 + (256 - 230.09) + 53.0} = \mathbf{2^{79.5}}$ bit-ops (vs. `AI-GGM` $2^{99.2 + 18.6} = 2^{117.8}$ — beats `AI-GGM` by **$38.3$ bits**!).

#### Case $m = 5$ (Generic 256-bit $E(\mathbb{F}_{p^5})$, $b_p = 51.2$)
- $|\mathcal{F}_V| = \frac{1}{2} Q^{1/5} = 2^{50.2}$.
- $T_{\mathrm{dec}}^{\mathrm{bit}}(5, 2^{51.2}) = 2^{76.7}$ (optimistic sparse Wiedemann) to $2^{84.6}$ (dense Macaulay) bit-ops.
- **Check `B_DLP^*`:**
  For $r = 5$, $N = 256 = 2^8$:
  - $\frac{3!}{15 \cdot 32 \cdot 256} = \frac{6}{122880} \approx 2^{-14.32}$.
  - $Q^{4/5} = 2^{204.8}$.
  - Optimistic ($T_{\mathrm{dec}}^{\mathrm{bit}} = 2^{76.7}$):
    $\log_2(B^5) = -14.32 + 204.8 + 76.7 = 267.18 \implies \log_2 B_{\mathrm{DLP}}^* = \mathbf{53.44} > 50.2$!!
  - **WHOA!! `B_DLP^*` EXCEEDS $|\mathcal{F}_V| = 2^{50.2}$!!**
    That means at $N = 256$, $m = 5$ is **RELATION-COLLECTION DOMINATED** even at the FULL factor base $B = |\mathcal{F}_V| = 2^{50.2}$!
    Let's compute the exact cost at the cap $B = |\mathcal{F}_V| = 2^{50.2}$ (pure `0-LP`!):
    - `LA` cost (raw $\pm 1$ with SGE): $1.5 \cdot 5 \cdot (2^{50.2})^2 \cdot 2^8 = 2^{2.91 + 100.4 + 8} = 2^{111.3}$ bit-ops (negligible!).
    - `Rel` cost: $B \cdot 5! \cdot T_{\mathrm{dec}}^{\mathrm{bit}} = 2^{50.2} \cdot 120 \cdot 2^{76.7\text{–}84.6} = 2^{50.2 + 6.91 + (76.7\text{–}84.6)} = \mathbf{2^{133.8\text{–}141.7}}$ bit-ops!
    - **HOLD ON!!** Even capped at $B = |\mathcal{F}_V| = 2^{50.2}$, **$m = 5$ at 256 bits STILL beats Pollard-$\rho$ ($2^{146.7}$ bit-ops) by $5\text{–}13$ bits**, with **ONLY $2^{50.2}$ storage** (vs. $2^{63}$ for $m=4$ and $2^{84.3}$ for $m=3$)!
    - Wait: can `DLP` ever beat capped `0-LP` when $B_{\mathrm{DLP}}^* > |\mathcal{F}_V|$?
      No! Because when $B = |\mathcal{F}_V|$, EVERY $\mathbb{F}_p$-point is ALREADY in $\mathcal{F}_0$ (there are no large primes left, and $p_0 = 1/r!$ is the maximum possible hit probability!).
  - **Online Cost at $S = 2^{50.2}$:**
    $T_{\mathrm{on}}^{\mathrm{bit}} = 5! \cdot T_{\mathrm{dec}}^{\mathrm{bit}} = 120 \cdot 2^{76.7\text{–}84.6} = \mathbf{2^{83.6\text{–}91.5}}$ bit-ops! (vs. `AI-GGM` $2^{(256-50.2)/2 + 18.6} = 2^{121.5}$ bit-ops — beats `AI-GGM` by **$30\text{–}38$ bits**!)

#### Case $m = 6$ (Generic 256-bit $E(\mathbb{F}_{p^6})$, $b_p = 42.67$) — Compare Method 6A ($V = \mathbb{F}_p$) vs. Method 6B ($V = \mathbb{F}_{p^2}$)!
- **Method 6A ($r = 6$, $V = \mathbb{F}_p$, $|\mathcal{F}_V| = 2^{41.7}$):**
  - $T_{\mathrm{dec}}^{\mathrm{bit}}(6, 2^{42.7}) = 2^{106.8}$ (sparse Wiedemann) to $2^{118.1}$ (dense Macaulay) bit-ops.
  - Heavily capped at $B = |\mathcal{F}_V| = 2^{41.7}$ (`LA` is $2^{94.6}$ bit-ops, tiny).
  - `Rel` cost: $B \cdot 6! \cdot T_{\mathrm{dec}}^{\mathrm{bit}} = 2^{41.7} \cdot 720 \cdot 2^{106.8\text{–}118.1} = 2^{41.7 + 9.49 + (106.8\text{–}118.1)} = \mathbf{2^{158.0\text{–}169.3}}$ bit-ops!
  - **WORSE than Pollard-$\rho$ ($2^{146.4}$ bit-ops) by $11.6\text{–}22.9$ bits!**
  - Online cost at $S = 2^{41.7}$: $720 \cdot T_{\mathrm{dec}}^{\mathrm{bit}} = \mathbf{2^{116.3\text{–}127.6}}$ bit-ops (vs. `AI-GGM` $2^{(256-41.7)/2 + 18.4} = 2^{125.6}$ bit-ops — barely beats `AI-GGM` only under optimistic sparse Wiedemann!).
- **Method 6B ($r = 3$, $V = \mathbb{F}_{p^2} \subset \mathbb{F}_{p^6}$, $|\mathcal{F}_V| = \frac{1}{2} Q^{1/3} = 2^{84.3}$):**
  - $T_{\mathrm{dec}}^{\mathrm{bit}}(r=3, \mathbb{F}_{p^2}) = 2^{34.0}$ (optimistic `F4`) to $2^{36.4}$ (generic Macaulay) bit-ops — **0.2 bits faster** than $m = 3$ because $3 \cdot M_{\mathrm{bit}}(43) = 2^{13.43}$ vs. $M_{\mathrm{bit}}(85) = 2^{13.65}$!
  - Optimal `DLP` preprocessing:
    $\log_2 B_{\mathrm{DLP}}^* = 63.25$ (opt) to $64.05$ (cons).
    Total $T_{\mathrm{pre}}^{\mathrm{bit}}(\text{6B}) = \mathbf{2^{142.4\text{–}144.0}}$ bit-ops! (Beats Pollard-$\rho$ by **$2.4\text{–}4.0$ bits**!)
  - Online cost at $S = 2^{84.3}$: $6 \cdot 2^{34.0\text{–}36.4} = \mathbf{2^{36.6\text{–}39.0}}$ bit-ops! (Beats `AI-GGM` by **$65\text{–}68$ bits**!)

---

### B. Group Order $N = 128$ Bits ($Q = 2^{128}$; Pollard-$\rho$ $\approx 2^{80.5}$ bit-ops!)
Let's check $N = 128$ bits ($64$-bit classical security) for $m = 2, 3, 4, 5, 6$!
First, check exact Pollard-$\rho$ bit-ops at $N = 128$:
- $m = 2$ ($b_p = 64$, $\mu_2 = 3$): $5.3 \cdot 3 \cdot 2^{13.0} \cdot 2^{64} = 2^{81.0}$ bit-ops.
- $m = 3$ ($b_p = 43$, $\mu_3 = 6$): $5.3 \cdot 6 \cdot 2^{11.85} \cdot 2^{64} = 2^{80.8}$ bit-ops.
- $m = 4$ ($b_p = 32$, $\mu_4 = 9$): $5.3 \cdot 9 \cdot 2^{11.00} \cdot 2^{64} = 2^{80.6}$ bit-ops.
- $m = 5$ ($b_p = 26$, $\mu_5 = 15$): $5.3 \cdot 15 \cdot 2^{10.40} \cdot 2^{64} = 2^{80.7}$ bit-ops.
- $m = 6$ ($b_p = 22$, $\mu_6 = 18$): $5.3 \cdot 18 \cdot 2^{9.92} \cdot 2^{64} = 2^{80.5}$ bit-ops.
So Pollard-$\rho$ at $N = 128$ is **$\approx 2^{80.7}$ bit-ops** across all $m \in \{2,\dots,6\}$.

Now compute $T_{\mathrm{pre}}^{\mathrm{bit}}$ and $T_{\mathrm{on}}^{\mathrm{bit}}$ at $N = 128$ ($N = 2^7$):
1. **$m = 2$ ($b_p = 64$, $|\mathcal{F}_V| = 2^{63}$, $T_{\mathrm{dec}}^{\mathrm{bit}} = 2^{22.8}$):**
   - $T_{\mathrm{pre}}^{\mathrm{bit}} = 4 \cdot 2^{63} \cdot 2^{22.8} = \mathbf{2^{87.8}}$ bit-ops ($7$ bits worse than $\rho$).
   - $T_{\mathrm{on}}^{\mathrm{bit}}$ at $S = 2^{63}$: $2 \cdot 2^{22.8} = \mathbf{2^{23.8}}$ bit-ops (vs. `AI-GGM` $2^{32.5 + 17.0} = 2^{49.5}$ bit-ops — beats `AI-GGM` by $25.7$ bits!).
2. **$m = 3$ ($b_p = 43$, $|\mathcal{F}_V| = 2^{41.7}$, $T_{\mathrm{dec}}^{\mathrm{bit}} = 2^{32.4\text{–}34.8}$):**
   - Check $B_{\mathrm{DLP}}^*$: $\log_2(B^3) = -\log_2(15 \cdot 8 \cdot 128) + 85.33 + (32.4\text{–}34.8) = -13.91 + 85.33 + (32.4\text{–}34.8) = 103.82\text{–}106.22 \implies \log_2 B_{\mathrm{DLP}}^* = \mathbf{34.61\text{–}35.41}$ ($< 41.7$, valid!).
   - `LA` cost: $120 B^2 \cdot 128 = 2^{6.91 + 69.22 + 7} = 2^{83.13}$ (opt) to $2^{84.73}$ (cons).
   - Total $T_{\mathrm{pre}}^{\mathrm{bit}}(m=3) = \mathbf{2^{84.1\text{–}85.7}}$ bit-ops ($3.3\text{–}4.9$ bits worse than $\rho$, STILL $< 2^{95}$!).
   - Online at $S = 2^{41.7}$: $6 \cdot 2^{32.4\text{–}34.8} = \mathbf{2^{35.0\text{–}37.4}}$ bit-ops (vs. `AI-GGM` $2^{43.2 + 16.8} = 2^{60.0}$ — beats `AI-GGM` by $23\text{–}25$ bits!).
3. **$m = 4$ ($b_p = 32$, $|\mathcal{F}_V| = 2^{31.0}$, $T_{\mathrm{dec}}^{\mathrm{bit}} = 2^{51.0\text{–}55.4}$):**
   - Check $B_{\mathrm{DLP}}^*$: $\log_2(B^4) = -13.91 + 96.0 + 51.0 = 133.09 \implies \log_2 B_{\mathrm{DLP}}^* = 33.27 > 31.0$ (CAPPED at $B = 2^{31.0}$!).
   - Capped `0-LP` `Rel` cost: $2^{31.0} \cdot 24 \cdot 2^{51.0\text{–}55.4} = \mathbf{2^{86.6\text{–}91.0}}$ bit-ops (`LA` is $2^{71.6}$, tiny).
   - Online at $S = 2^{31.0}$: $24 \cdot 2^{51.0\text{–}55.4} = \mathbf{2^{55.6\text{–}60.0}}$ bit-ops (vs. `AI-GGM` $2^{48.5 + 16.6} = 2^{65.1}$ — beats `AI-GGM` by $5.1\text{–}9.5$ bits!).
4. **$m = 5$ ($b_p = 26$, $|\mathcal{F}_V| = 2^{24.6}$, $T_{\mathrm{dec}}^{\mathrm{bit}} = 2^{74.8\text{–}82.7}$):**
   - Heavily capped at $B = 2^{24.6}$:
   - `Rel` cost: $2^{24.6} \cdot 120 \cdot 2^{74.8\text{–}82.7} = \mathbf{2^{106.3\text{–}114.2}}$ bit-ops (much worse than $\rho$ and $> 2^{95}$).
   - Online at $S = 2^{24.6}$: $120 \cdot 2^{74.8\text{–}82.7} = \mathbf{2^{81.7\text{–}89.6}}$ bit-ops (worse than `AI-GGM` $2^{68.4}$ and even worse than $\rho$!).
5. **$m = 6$ (Method 6B, $r = 3, V = \mathbb{F}_{p^2}$, $b_p = 22$, $|\mathcal{F}_V| = 2^{41.7}$, $T_{\mathrm{dec}}^{\mathrm{bit}} = 2^{32.0\text{–}34.4}$):**
   - $T_{\mathrm{pre}}^{\mathrm{bit}}(\text{6B}) = \mathbf{2^{83.9\text{–}85.5}}$ bit-ops ($< 2^{95}$!).
   - Online at $S = 2^{41.7}$: $\mathbf{2^{34.6\text{–}37.0}}$ bit-ops (beats `AI-GGM` by $23\text{–}25$ bits!).
   - (Method 6A $V = \mathbb{F}_p$ has $T_{\mathrm{dec}}^{\mathrm{bit}} = 2^{104.8}$, completely infeasible.)

---

## 4. Exact Break Thresholds $(m, N)$ for All Three Conditions (a), (b), (c)!

Let's find the exact $(m, N = \log_2 Q)$ thresholds for:
- **(a) Precomputation strictly beats Pollard-$\rho$ ($T_{\mathrm{pre}}^{\mathrm{bit}} < T_\rho^{\mathrm{bit}}$):**
  Note: $T_\rho^{\mathrm{bit}}(N) \approx 2^{0.5 N + 18.6}$ (for $N \approx 160\text{–}300$; more precisely $0.5 N + \log_2(5.3 \mu_m M_{\mathrm{bit}}(N/m))$).
  Let's compute $N_\rho^*(m)$ (the minimum $N$ where $T_{\mathrm{pre}}^{\mathrm{bit}} < T_\rho^{\mathrm{bit}}$) for each $m$:
  * **$m = 2$:** $T_{\mathrm{pre}}^{\mathrm{bit}} \approx 4 \cdot \frac{1}{2} Q^{1/2} \cdot 14 (N/2) M_{\mathrm{bit}}(N/2) = 14 N \cdot Q^{1/2} M_{\mathrm{bit}}(N/2)$ vs. $T_\rho^{\mathrm{bit}} \approx 15.9 Q^{1/2} M_{\mathrm{bit}}(N/2)$.
    Ratio $T_{\mathrm{pre}} / T_\rho \approx 0.88 N \gg 1$ for all $N \ge 2$!
    So **$N_\rho^*(2) = \infty$** (precomputation NEVER beats Pollard-$\rho$ for $m = 2$!).
  * **$m = 3$** (and $m = 6$ via $V = \mathbb{F}_{p^2}$):
    $T_{\mathrm{pre}}^{\mathrm{bit}}(N) \approx 240 N \cdot \left(\frac{1}{120 N} Q^{2/3} T_{\mathrm{dec}}^{\mathrm{bit}}\right)^{2/3} = 240 N (120 N)^{-2/3} Q^{4/9} (T_{\mathrm{dec}}^{\mathrm{bit}})^{2/3}$.
    In $\log_2$: $\log_2 T_{\mathrm{pre}}^{\mathrm{bit}} \approx 3.31 + \frac{1}{3}\log_2 N + \frac{4}{9} N + \frac{2}{3} \log_2 T_{\mathrm{dec}}^{\mathrm{bit}}$.
    Compare with $\log_2 T_\rho^{\mathrm{bit}} \approx 0.5 N + 4.99 + \log_2 M_{\mathrm{bit}}(N/3)$.
    Notice $\log_2 T_{\mathrm{dec}}^{\mathrm{bit}} = c_3 + \log_2 M_{\mathrm{bit}}(N/3)$ with $c_3 \in [20.5, 22.9]$.
    Difference $\log_2 T_{\mathrm{pre}} - \log_2 T_\rho = -\frac{1}{18} N + \frac{2}{3} c_3 - \frac{1}{3} \log_2 M_{\mathrm{bit}}(N/3) + \frac{1}{3}\log_2 N - 1.68$.
    At $N \approx 200$ ($b_p \approx 67$, $\log_2 M_{\mathrm{bit}} \approx 13.1$, $\log_2 N \approx 7.64$):
    - Optimistic ($c_3 = 20.5$): $\frac{2}{3}(20.5) - 4.37 + 2.55 - 1.68 = 13.67 - 3.50 = 10.17 \implies N_\rho^*(3) = 18 \times 10.17 \approx \mathbf{183}$ bits!
      Verify at $N = 183$ ($b_p = 61$, $M_{\mathrm{bit}} = 2^{12.86}$, $T_{\mathrm{dec}}^{\mathrm{bit}} = 2^{33.36}$):
      $\log_2 T_{\mathrm{pre}} = 3.31 + 2.51 + 81.33 + 22.24 = 109.4$;
      $\log_2 T_\rho = 91.5 + 4.99 + 12.86 = 109.35$! **EXACT MATCH: $N_\rho^*(3) \approx 183$ bits (opt)!**
    - Conservative ($c_3 = 22.9$): adds $18 \times \frac{2}{3}(2.4) = +28.8$ bits $\implies N_\rho^*(3) \approx \mathbf{212}$ bits (cons)!
    - For $m = 6$ via $V = \mathbb{F}_{p^2}$ ($r = 3$): essentially identical, **$N_\rho^*(6\text{B}) \approx 179\text{–}208$ bits**!
  * **$m = 4$:**
    In $\log_2$: $\log_2 T_{\mathrm{pre}}^{\mathrm{bit}} = \log_2(240 N) + \frac{1}{2}\big(\log_2\frac{2}{15 \cdot 16 N} + \frac{3}{4} N + c_4 + \log_2 M_{\mathrm{bit}}(N/4)\big) = 4.46 + \frac{1}{2}\log_2 N + \frac{3}{8} N + \frac{1}{2} c_4 + \frac{1}{2}\log_2 M_{\mathrm{bit}}(N/4)$ (valid when $B_{\mathrm{DLP}}^* \le \frac{1}{2} Q^{1/4}$).
    Compare with $\log_2 T_\rho^{\mathrm{bit}} = 0.5 N + 5.58 + \log_2 M_{\mathrm{bit}}(N/4)$.
    Difference: $-\frac{1}{8} N + \frac{1}{2} c_4 - \frac{1}{2}\log_2 M_{\mathrm{bit}}(N/4) + \frac{1}{2}\log_2 N - 1.12 = 0$.
    At $N \approx 160$ ($b_p = 40$, $M_{\mathrm{bit}} = 2^{11.64}$, $\log_2 N = 7.32$):
    - Optimistic ($c_4 = 40.0$): $20.0 - 5.82 + 3.66 - 1.12 = 16.72 \implies N = 8 \times 16.72 \approx \mathbf{134}$ bits!
      WAIT: check if $B_{\mathrm{DLP}}^* \le \frac{1}{2} Q^{1/4}$ at $N = 134$!
      At $N = 134$, $\frac{1}{2} Q^{1/4} = 2^{32.5}$, while $\log_2 B_{\mathrm{DLP}}^* = \frac{1}{4}(-13.97 + 100.5 + 51.2) = 34.4 > 32.5$ — CAPPED!
      So we must use the **capped `0-LP` formula** $\log_2 T_{\mathrm{pre}} = (\frac{1}{4} N - 1) + 4.58 + c_4 + \log_2 M_{\mathrm{bit}}(N/4)$ vs. $0.5 N + 5.58 + \log_2 M_{\mathrm{bit}}(N/4)$!
      Look how clean that cancellation is ($\log_2 M_{\mathrm{bit}}$ cancels COMPLETELY!):
      $$\frac{1}{4} N - 1 + 4.58 + c_4 = \frac{1}{2} N + 5.58 \iff \frac{1}{4} N = c_4 - 2.00 \iff N_\rho^*(4) = 4(c_4 - 2)!$$
      - Optimistic ($c_4 = 40.0$): $N_\rho^*(4) = 4(38.0) = \mathbf{152}$ bits!
        Check if capped at $N = 152$: $|\mathcal{F}_V| = 2^{37.0}$, $\log_2 B_{\mathrm{DLP}}^* = \frac{1}{4}(-14.16 + 114 + 51.5) = 37.8 > 37.0$ — YES, STILL CAPPED!
        Verify at $N = 152$ ($b_p = 38$, $M_{\mathrm{bit}} = 2^{11.50}$):
        $T_{\mathrm{pre}} = 2^{37.0 + 4.58 + 40.0 + 11.50} = 2^{93.1}$ bit-ops!
        $T_\rho = 2^{76.0 + 5.58 + 11.50} = 2^{93.1}$ bit-ops! **EXACT MATCH: $N_\rho^*(4) = 152$ bits (opt), $T_{\mathrm{pre}} = 2^{93.1} < 2^{95}$!!**
      - Conservative ($c_4 = 44.4$): $N_\rho^*(4) = 4(42.4) = \mathbf{170}$ bits!
        Check if capped at $N = 170$: $|\mathcal{F}_V| = 2^{41.5}$, $\log_2 B_{\mathrm{DLP}}^* = \frac{1}{4}(-14.32 + 127.5 + 56.2) = 42.3 > 41.5$ — YES, CAPPED!
        At $N = 170$, $T_{\mathrm{pre}} = 2^{102.4}$ bit-ops ($> 2^{95}$).
  * **$m = 5$:**
    Capped `0-LP` vs. $\rho$:
    $\frac{1}{5} N - 1 + \log_2(120) + c_5 = \frac{1}{2} N + \log_2(5.3 \cdot 15) \iff 0.3 N = c_5 - 0.40 \iff N_\rho^*(5) = \frac{10}{3}(c_5 - 0.40)$!
    - Optimistic ($c_5 = 64.4$): $N_\rho^*(5) = \frac{10}{3}(64.0) = \mathbf{213}$ bits! ($T_{\mathrm{pre}} \approx 2^{124.7}$ bit-ops.)
    - Conservative ($c_5 = 72.3$): $N_\rho^*(5) = \frac{10}{3}(71.9) = \mathbf{240}$ bits! ($T_{\mathrm{pre}} \approx 2^{138.6}$ bit-ops.)
  * **$m = 6$ (Direct Method 6A, $V = \mathbb{F}_p$):**
    Capped `0-LP` vs. $\rho$:
    $\frac{1}{6} N - 1 + \log_2(720) + c_6 = \frac{1}{2} N + \log_2(5.3 \cdot 18) \iff \frac{1}{3} N = c_6 + 1.91 \iff N_\rho^*(6\text{A}) = 3(c_6 + 1.91)$!
    - Optimistic ($c_6 = 94.9$): $N_\rho^*(6\text{A}) = 3(96.81) = \mathbf{290}$ bits!
    - Conservative ($c_6 = 106.3$): $N_\rho^*(6\text{A}) = 3(108.21) = \mathbf{325}$ bits!

- **(b) Online strictly beats `AI-GGM` ($T_{\mathrm{on}}^{\mathrm{bit}} < T_{\mathrm{GGM}}^{\mathrm{bit}}$ at $S = \frac{1}{2} Q^{1/r}$):**
  At $S = \frac{1}{2} Q^{1/r}$, `AI-GGM` takes $\sqrt{Q/S} = \sqrt{2} Q^{\frac{r-1}{2r}}$ group ops, i.e., $5.3 \mu_m \sqrt{2} Q^{\frac{r-1}{2r}} M_{\mathrm{bit}}(N/m)$ bit-ops, while online Semaev takes $r! \cdot 2^{c_r} M_{\mathrm{bit}}(N/m)$ (note: for $m=6\text{B}$, $3 M_{\mathrm{bit}}$ vs $18 M_{\mathrm{bit}}$).
  Notice $M_{\mathrm{bit}}$ cancels!
  $$\frac{r-1}{2r} N_{\mathrm{GGM}}^* = c_r + \log_2(r!) - \log_2(5.3 \mu_m \sqrt{2}) \implies N_{\mathrm{GGM}}^*(r) = \frac{2r}{r-1}\big(c_r + \log_2(r!) - \log_2(7.5 \mu_m)\big).$$
  Let's compute $N_{\mathrm{GGM}}^*$ (with the exact $r!$ correction vs. Branch 46's $r!/2^r$):
  * **$m = 2$:** $T_{\mathrm{on}} = 2 \cdot 14(N/2) = 14 N$ vs. $7.5 \cdot 3 \cdot 2^{N/4} = 22.5 \cdot 2^{N/4} \implies N_{\mathrm{GGM}}^*(2) \approx \mathbf{17}$ bits!
  * **$m = 3$:** $\frac{6}{2}(c_3 + 2.58 - 5.49) = 3(c_3 - 2.91) = \mathbf{53}$ bits (opt $c_3=20.5$) to $\mathbf{60}$ bits (cons $c_3=22.9$).
  * **$m = 4$:** $\frac{8}{3}(c_4 + 4.58 - 6.08) = \frac{8}{3}(c_4 - 1.50) = \mathbf{103}$ bits (opt $c_4=40.0$) to $\mathbf{114}$ bits (cons $c_4=44.4$).
  * **$m = 5$:** $\frac{10}{4}(c_5 + 6.91 - 6.81) = 2.5(c_5 + 0.10) = \mathbf{161}$ bits (opt $c_5=64.4$) to $\mathbf{181}$ bits (cons $c_5=72.3$).
  * **$m = 6\text{B}$ ($r=3, V=\mathbb{F}_{p^2}$):** $3(c_3 + \log_2 3 + 2.58 - \log_2(7.5 \cdot 18)) = 3(c_3 - 2.91) = \mathbf{53\text{–}60}$ bits!
  * **$m = 6\text{A}$ ($r=6, V=\mathbb{F}_p$):** $\frac{12}{5}(c_6 + 9.49 - 7.08) = 2.4(c_6 + 2.41) = \mathbf{234}$ bits (opt) to $\mathbf{261}$ bits (cons).

- **(c) Total One-Time Precomputation $< 2^{95}$ Bit-Ops ($N_{95}^{\max}(m)$):**
  What is the MAXIMUM group-order bit-length $N_{95}^{\max}(m)$ such that $T_{\mathrm{pre}}^{\mathrm{bit}}(m, N) \le 2^{95}$?
  Let's solve $T_{\mathrm{pre}}^{\mathrm{bit}}(m, N) = 2^{95}$ for each $m$!
  * **$m = 2$:**
    $T_{\mathrm{pre}}^{\mathrm{bit}} = 2 \cdot 2^{N/2} \cdot 14(N/2) M_{\mathrm{bit}}(N/2) = 14 N \cdot 2^{N/2} M_{\mathrm{bit}}(N/2) = 2^{95}$.
    Try $N = 140$ ($b_p = 70$, $M_{\mathrm{bit}} = 2^{13.20}$, $\log_2(14 \cdot 140) = 10.94$):
    $70 + 10.94 + 13.20 = 94.14 \le 95$!
    Try $N = 141.6$: $70.8 + 10.95 + 13.25 = 95.0$!
    So **$N_{95}^{\max}(2) \approx 141$ bits**! (Beats `AI-GGM` on $N \in [17, 141]$, NEVER beats Pollard-$\rho$!)
  * **$m = 3$** (and **$m = 6\text{B}$** via $V = \mathbb{F}_{p^2}$):
    Try $N = 152$ ($b_p = 51$, $M_{\mathrm{bit}} = 2^{12.34}$, $\log_2 N = 7.25$):
    $\log_2 T_{\mathrm{pre}}^{\mathrm{bit}} = 3.31 + 2.42 + \frac{4}{9}(152) + \frac{2}{3}(20.5 + 12.34) = 5.73 + 67.56 + 21.89 = 95.18$ (opt)!
    Try $N = 151.6$: $\log_2 T_{\mathrm{pre}} = 95.0$!
    Conservative ($c_3 = 22.9$): $\frac{4}{9} \Delta N = -\frac{2}{3}(2.4) = -1.6 \implies \Delta N \approx -3.6 \implies N \approx 148$ bits!
    So **$N_{95}^{\max}(3) \approx 148\text{–}151$ bits** (and $m = 6\text{B}$: **$149\text{–}152$ bits**)!
    **WAIT A SECOND!! LOOK AT $m = 3$:**
    $N_\rho^*(3) = 183\text{–}212$ bits $> N_{95}^{\max}(3) = 148\text{–}151$ bits!
    That means for **$m = 3$** (and $m = 6\text{B}$), there is **NO** group order $N$ satisfying ALL THREE of (a), (b), (c) simultaneously!!
    (At $N = 151$, $T_{\mathrm{pre}} = 2^{95.0}$ while $T_\rho = 2^{92.8}$ — $T_{\mathrm{pre}}$ is only $2.2$ bits behind $\rho$, so it satisfies (b) and (c) on $N \in [53, 151]$ bits, and beats $\rho$ starting at $N = 183$ bits where $T_{\mathrm{pre}} = 2^{109.4}$!)
  * **$m = 4$:**
    CHECK $m = 4$!! Earlier we found at $N = 152$ bits (opt $c_4 = 40.0$):
    $T_{\mathrm{pre}}^{\mathrm{bit}}(4, 152) = \mathbf{2^{93.1}}$ bit-ops $\le 2^{95}$, AND $T_\rho^{\mathrm{bit}}(4, 152) = \mathbf{2^{93.1}}$ bit-ops!!
    Let's find $N_{95}^{\max}(4)$!
    At $N = 159$ ($b_p = 40$, $M_{\mathrm{bit}} = 2^{11.64}$):
    - Check if capped: $|\mathcal{F}_V| = 2^{38.75}$, $\log_2 B_{\mathrm{DLP}}^* = \frac{1}{4}(-14.22 + 119.25 + 51.64) = 39.17 > 38.75$ (still capped!).
    - Capped $T_{\mathrm{pre}}^{\mathrm{bit}} = 2^{38.75 + 4.58 + 40.0 + 11.64} = \mathbf{2^{94.97} < 2^{95}}$!
    - Meanwhile $T_\rho^{\mathrm{bit}}(4, 159) = 2^{79.5 + 5.58 + 11.64} = \mathbf{2^{96.72}}$ bit-ops ($1.75$ bits SLOWER than $T_{\mathrm{pre}}$)!
    - Online cost at $S = 2^{38.75}$: $T_{\mathrm{on}}^{\mathrm{bit}} = 2^{4.58 + 40.0 + 11.64} = \mathbf{2^{56.2}}$ bit-ops (vs. `AI-GGM` $2^{(159-38.75)/2 + 17.2} = \mathbf{2^{77.3}}$ bit-ops — beats `AI-GGM` by **$21.1$ bits**)!
    **OH!! BINGO!!**
    **$m = 4$ IS THE UNIQUE EXTENSION DEGREE AMONG ALL $m \in \{2, 3, 4, 5, 6\}$ THAT SATISFIES ALL THREE CONDITIONS (a), (b), AND (c) SIMULTANEOUSLY!!**
    Specifically, under optimistic sparse-Wiedemann/PKM decomposition ($c_4 = 40.0$), for **$N \in [152, 159]$ bits**:
    - (a) $T_{\mathrm{pre}}^{\mathrm{bit}} \le T_\rho^{\mathrm{bit}}$ (beats Pollard-$\rho$ by up to $1.75$ bits),
    - (b) $T_{\mathrm{on}}^{\mathrm{bit}} \approx 2^{56.2} \ll T_{\mathrm{GGM}}^{\mathrm{bit}} \approx 2^{77.3}$ (beats `AI-GGM` by $21$ bits), AND
    - (c) $T_{\mathrm{pre}}^{\mathrm{bit}} \in [2^{93.1}, 2^{95.0}] \le 2^{95}$ bit-ops (with storage $S = 2^{37.0\text{–}38.8}$ logs)!
    (Under conservative dense Macaulay $c_4 = 44.4$, $N_{95}^{\max}(4) = 143$ bits $< N_\rho^*(4) = 170$ bits, so the simultaneous (a)+(b)+(c) window closes under dense Macaulay!)
  * **$m = 5$:**
    At $N = 128$, we already got $T_{\mathrm{pre}}^{\mathrm{bit}} = 2^{106.3} > 2^{95}$!
    To get $T_{\mathrm{pre}}^{\mathrm{bit}} \le 2^{95}$: $\frac{1}{5} N - 1 + 6.91 + 64.4 + \log_2 M_{\mathrm{bit}}(N/5) \le 95 \implies \frac{1}{5} N + \log_2 M_{\mathrm{bit}}(N/5) \le 24.7 \implies N_{95}^{\max}(5) \approx \mathbf{76}$ bits (where online $2^{79}$ doesn't even beat $\rho$ or `AI-GGM`!).
  * **$m = 6\text{A}$ ($V = \mathbb{F}_p$):**
    $T_{\mathrm{dec}}^{\mathrm{bit}} \ge 2^{94.9 + \dots} > 2^{95}$ for EVERY $N \ge 6$! So $N_{95}^{\max}(6\text{A}) = 0$ (NEVER below $2^{95}$)!

---

## 5. Pairing-Friendly Twists $E'(\mathbb{F}_{p^2})$ (`BN254`, `BLS12-381`) — Exact Obstruction Proof

Let $E'(\mathbb{F}_{p^2})$ have prime-order subgroup $G_2$ of order $r$ with $p = r^\theta$ ($\theta \ge 1$: `BN254` has $\log_2 p = 254, \log_2 r = 254 \implies \theta = 1.00$; `BLS12-381` has $\log_2 p = 381, \log_2 r = 255 \implies \theta = 1.494$), and cofactor $h_2 = \#E'(\mathbb{F}_{p^2})/r \approx p^2/r = r^{2\theta - 1}$.
- Since $G_2$ has order $r$, generic `AI-GGM` on $G_2$ with advice $S = r^\gamma$ ($\gamma \in [0, 1]$) achieves:
  $$T_{\mathrm{GGM}}(G_2; S) = \Theta\!\left(\sqrt{r / S}\right) = \Theta\!\left(r^{\frac{1-\gamma}{2}}\right).$$
- In $m = 2$ Weil-restriction Semaev on $E'(\mathbb{F}_{p^2})$:
  We can lift any target $R \in G_2$ to a uniform point $R' = R + [a]G_2 + T \in E'(\mathbb{F}_{p^2})$ (where $T \in E'(\mathbb{F}_{p^2})[h_2]$ is a random known torsion point), decompose $R' = P_1 + P_2$ with $P_1, P_2 \in \mathcal{F}_0 \subseteq \mathcal{F}_{\mathbb{F}_p}$ ($|\mathcal{F}_0| = S = r^\gamma \le p/2$), and multiply by $h_2$ to project back to $G_2$:
  $$[h_2]R + [a h_2]G_2 = [h_2]P_1 + [h_2]P_2 \in G_2.$$
  (Since $\gcd(h_2, r) = 1$, storing $\log_{G_2}([h_2]P)$ for $P \in \mathcal{F}_0$ recovers $\log_{G_2}(R)$!)
- **HOWEVER**, the hit probability of $R' = P_1 + P_2$ in $E'(\mathbb{F}_{p^2})$ (of size $Q = p^2 = r^{2\theta}$) is:
  $$p_{\mathrm{hit}} \approx \frac{2 S^2}{p^2} = 2 r^{2\gamma - 2\theta} \implies T_{\mathrm{on}}^{\mathrm{Semaev}} = \Omega\!\left(r^{2\theta - 2\gamma}\right).$$
- Compare exponents against `AI-GGM` on $G_2$:
  $$2\theta - 2\gamma < \frac{1 - \gamma}{2} \iff 4\theta - 4\gamma < 1 - \gamma \iff \gamma > \frac{4\theta - 1}{3}.$$
- **Whenever $\theta \ge 1$ (i.e., $p \ge r$, which holds for ALL pairing-friendly twists `BN`, `BLS12`, `BLS24`, `KSS16`, etc.!), we have $\frac{4\theta - 1}{3} \ge 1$!**
- Therefore, for **EVERY** advice size $S \le r$ ($\gamma \le 1$), $m = 2$ Weil-restriction Semaev on $E'(\mathbb{F}_{p^2})$ is **asymptotically and concretely strictly WORSE than `AI-GGM` on $G_2$** (and at $S = r$, a plain hash table of $G_2$ already solves `DLP` in $O(1)$ time)!
- Even more: on `BN254` ($p \approx 2^{254}, r \approx 2^{254}$) and `BLS12-381` ($p \approx 2^{381}, r \approx 2^{255}$), the **pairing transfer** $e: G_1 \times G_2 \to G_T \subset \mathbb{F}_{p^{12}}^*$ via `SexTNFS` (`T34.1`) ALREADY achieves $T_{\mathrm{pre}} \approx 2^{103.4}$ / $2^{124.4}$ bit-ops and $T_{\mathrm{on}} \approx 2^{56}$ / $2^{67}$ at $S \approx 2^{43.3}$ / $2^{53.8}$ — crushing $m = 2$ Semaev on $E'(\mathbb{F}_{p^2})$ (which would need $S \approx 2^{253}$ / $2^{380}$!) by $> 200$ orders of magnitude!
- Conversely, what if $\theta < 1$ (like **`FourQ`**, where $p = 2^{127}-1$, $r \approx 2^{246}$, so $\theta = 127/246 \approx 0.5163 < 1$)?
  Then $\frac{4\theta - 1}{3} = \frac{4(0.5163) - 1}{3} = \mathbf{0.3550} < 0.5163$!
  So on `FourQ`, for $\gamma \in (0.3550, 0.5163]$ (i.e. $S \in (2^{87.3}, 2^{126}]$), $m = 2$ preprocessed Semaev DOES strictly break `AI-GGM` on $G$, reaching $T_{\mathrm{on}}^{\mathrm{bit}} \approx 2^{26.4}$ bit-ops at $S = 2^{126}$ — **HOWEVER**, its one-time precomputation is $T_{\mathrm{pre}}^{\mathrm{bit}} \approx \mathbf{2^{153.4}}$ bit-ops (with $2^{126}$ RAM), which is **$13.3$ bits MORE expensive than unpreprocessed Pollard-$\rho$** ($2^{140.1}$ bit-ops)!
