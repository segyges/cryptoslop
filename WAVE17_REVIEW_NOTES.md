# Wave 17 Strategic Review Notes — Escaping the 1-Gate-Per-Point Box for $> 2^{10}$ Reduction Gains

*Recorded: 2026-12-03 (Post-Wave 16, Branches `00`–`90` Complete)*

---

## 1. The "1-Gate-Per-Point" Diagnostic (`RSA-2048`, `DSA-2048`, `MODP-2048`, `BN254`)

Synthesizing Wave 12–16 (`65`, `66`, `69`, `71`, `84`, `85`, `88`) exposes why incremental sieve and linear-algebra optimizations on single-instance `GNFS`/`SexTNFS` saturate at $0.5\text{–}3.0$ bits:

1. **Zero-Cost `LA` Ceiling (`84`, `88`):**
   - At $T_{\mathrm{LA}} = 0$ ($\beta = 0$ oracle), minimizing relation collection $T_{\mathrm{rel}}(\ell) = c_{\mathrm{sieve}} \cdot S_{\mathrm{tot}}(\ell)$ alone already floors dedicated-ASIC `RSA-2048`, `DSA-2048`, and `MODP-2048` at **$2^{98.31}$ bit-ops** ($\min_\ell \log_2 S_{\mathrm{tot}}(\ell) = \mathbf{91.81}$ at $\ell^* = 61.0$, $c_{\mathrm{sieve}} = 2^{6.5}$), and `BN254` at **$2^{100.55}$ bit-ops** ($\min_b \log_2 S_{\mathrm{tot}}(b) \approx \mathbf{94.2}$ at $c_{\mathrm{tot}} \approx 2^{6.3}$).
   - Branch `88` pushed dedicated-ASIC `RSA-2048` to **$2^{99.48}$** ($c_{\mathrm{init}}=0$) / **$2^{100.01}$** (honest-$Q_{\max}$), leaving only $1.17\text{–}1.70$ bits of residual `LA` leverage.
2. **Per-Point Hardware Ceiling:**
   - Because $c_{\mathrm{sieve}} \approx 2^{6.3}\text{–}2^{6.5}$ bit-ops/point is only $6.3\text{–}6.5$ bits above $1$ bit-op/point, **even an impossible $1$-XOR-gate-per-point sieve combined with a $0$-cost `LA` oracle lowers single-instance `RSA-2048` / `DSA-2048` / `MODP-2048` / `BN254` by at most $7.4\text{–}9.3$ bits ($< 2^{10}$)**.

### Necessary Condition for Any Non-`E1`/`E2` $> 2^{10}$ ($> 10$-Bit) Shor-Family Improvement
To achieve $> 2^{10}$ reduction speedup within Shor's algorithm family without relying on `E1`/`E2`, a mechanism **must** do at least one of:
- **(A) Offload one side of the sieve into $n$-only / universal preprocessing**, shrinking online per-instance work far below $S_{\mathrm{tot}}$;
- **(B) Amortize the heavier sieve side (or Stage-1 smoothness tree) across a batch of $K$ targets** with zero prior stored advice (streaming);
- **(C) Attack an unaudited deployed curve / SNARK-cycle component** whose norm product has $> 100$ bits of structural slack; or
- **(D) Extract smooth relations in $o(S_{\mathrm{tot}})$ bit-ops** ($< 1$ gate per candidate point) via collective spectral / polynomial / group-testing operations.

---

## 2. Four Concrete Missing Avenues Dispatched in Wave 17 (`91`–`94`)

### Avenue 1 (`Branch 91`) — Refuting Branch `38` Thm 2.1(1)–(2): Coppersmith's Factoring/`DLP` Factory, Dual `GJL-Factory`, & `Factory-MNFS`
- **Blind spot in `38` (`T32.3`):** Branch `38` Theorem 2.1 claimed $n$-only advice $a_n$ of size $S < 2^{\gamma n}$ cannot beat $L_N[1/3, 1.9230]$ (single-poly) or $1.9019$ (`MNFS`) because it assumed $a_n$ must precompute the modulus-dependent polynomial $f_N(x)$.
- **Missing mechanism:**
  1. *Coppersmith Rational Factory (`RSA-2048`):* Fix $g_0(x) = x - m_0$ ($m_0 = \lfloor 2^{n/d}\rfloor$) independently of $N$, pre-sieve $(a,b)$ once for bit-length $n$, and store only the $B_r$-smooth rational pair list $\mathcal{L}_{\mathrm{rat}}$. Online $N$ expands $f_N(x)$ in base $m_0$, batch-tests $F_N(a,b)$ solely on $\mathcal{L}_{\mathrm{rat}}$, and runs $\mathbb{F}_2$ `BW`.
  2. *Dual `GJL-Factory` (`DSA-2048` / `MODP-2048`):* Fix a universal $O(1)$-coefficient Murphy-$\alpha$-optimized degree-$(d+1)$ polynomial $f_0(x)$ independently of prime $p$, pre-sieve $\mathcal{L}_{\mathrm{alg}}(f_0)$ once, and for any online $n$-bit prime $p$ use Cantor–Zassenhaus + LLL to form degree-$d$ $g_p(x)$ ($\|g_p\|_\infty \approx p^{1/(d+1)}$) tested only on $\mathcal{L}_{\mathrm{alg}}(f_0)$ (incurring zero unskewed base-$m$ penalty).
  3. *Asymptotic & `Factory-MNFS` Duality:* Both factories satisfy $c_{\mathrm{Factory}} = \left(\frac{4(5+2\sqrt{6})}{9}\right)^{1/3} \approx \mathbf{1.63859}$ ($-17.3$ bits asymptotically at $n=2048$). Testing $V$ online polynomials on a single precomputed $\mathcal{L}_{\mathrm{rat}}$ / $\mathcal{L}_{\mathrm{alg}}$ (`Factory-MNFS`) and multi-anchor skewed $(g_{1,k}, g_{0,k})$ tables targets sub-$1.60$ asymptotically and **$2^{85}\text{–}2^{89}$ bit-ops** online at $n = 2048$.

### Avenue 2 (`Branch 92`) — Refuting Branch `38` Thm 2.1(3) & Breaking Branch `44`'s Stage-1 Wall in Batch: Zero-Setup Streaming Batch-$K$ `GNFS` & Multi-Target Online `DLP`
- **Blind spot in `38` (`T32.3`) & `44` (`T33.1`):**
  1. *Zero-Setup Batch-$K$ `GNFS` / `GJL-NFS`:* Contrary to `38` Thm 2.1(3), $K$ arbitrary simultaneous 2048-bit `RSA`/`DSA`/`MODP` targets share a **single live sieve pass** on $g_0(x)$ or $f_0(x)$—streaming smooth survivors directly into Bernstein remainder trees across all $K$ targets with **zero prior preprocessing and zero multi-PB table storage**, amortizing the heavy sieve side by $1/K$ toward the $1.6386$ / `Factory-MNFS` floor.
  2. *Multi-Target Stage-1 Online `DLP` (`BN254`, `BLS12-381`, `DSA-2048`):* In `44`, single-target Stage-1 `ECM` locked online `DLP` at $L_Q[1/3]$ ($2^{56}$ `BN254`, $2^{64}$ `DSA-2048`) even when Stage 2 dropped to $2^{17\text{–}20}$, because reading a $B_1$-bit Bernstein product tree for $M=1$ target cost $\ge B_1$. Across $M$ online targets on the same group, one remainder tree of size $B_1$ amortizes as $B_1/M$ per target, reopening the path from $L_Q[1/3]$ toward Stage 2's $L_Q[1/4]$ floor.

### Avenue 3 (`Branch 93`) — `MNT4-753` & Asymmetric Recursive-SNARK Pairing-Cycle Collapse
- **Blind spot in `58` (`T35.7`):** Branch `58` ranked `MNT6-753` as the hardest deployed pairing curve at **$2^{139.1}\text{–}2^{140.2}$ bit-ops** ($k=6, \lambda=2, Q = p^6 \approx 2^{4515}$), overlooking its mandatory 2-cycle partner **`MNT4-753`** ($k=4, \lambda=2, Q = p^4 \approx \mathbf{2^{3012}}$ — 31 bits smaller than `BN254`'s $Q = 2^{3043}$!).
- **Missing audit:** Applying $(\kappa,\eta,t)=(2,2,2)$ over small-discriminant quadratic $K_h$ ($a_{\mathrm{Gal}}=4$), `M-exTNFS-Conj` crossover testing at $k=4$, PRP-first `(3LP_f, 3LP_g)`, partial-sieve Bernstein, and $\Phi_4(p)$ lazy-limb `BW` cuts $|N_f N_g|$ by $\sim 260$ bits vs. `MNT6-753` (projecting a **$-25\text{ to }-29$ bit** cycle collapse from $2^{139.1}$ to $\approx 2^{110}\text{–}2^{114}$), alongside backporting Wave 13–15b's non-Galois stack to `MNT6-753` and auditing other asymmetric SNARK cycles.

### Avenue 4 (`Branch 94`) — Strictly Single-Key ($K=1$, Zero Setup) Sub-Linear Sieving: Spectral / Sparse-FFT Heavy-Hitters, Remainder-Tree Folding, & Pool Testing
- **Blind spot in `65`/`66`/`85`/`88`:** Prior lower bounds assumed either cell-by-cell array updates ($\Omega(S_{\mathrm{tot}})$) or unstructured $V=1$ Bernstein trees ($2^{25}$ bit-ops/vec).
- **Missing audit:** Test whether the ultra-sparse relation indicator $\{x \in [0, S_{\mathrm{tot}}) : f_{\mathrm{hits}}(x) \ge T\}$ (sparsity $2^{49}/2^{93} \approx 2^{-44}$, where each Fourier mode $\widehat{f_{\mathrm{hits}}}(\omega)$ sums geometrically in $O(\pi(B)) \approx 2^{45} \ll 2^{93}$ ops) admits **$o(S_{\mathrm{tot}})$** extraction via:
  1. Sparse-FFT / compressed-sensing character projections on centered moments $(f_{\mathrm{hits}} - \bar{f})^m$ ($m \in \{1,2,3,4\}$) with small-prime band subtraction;
  2. Polynomial multipoint evaluation / scaled remainder-tree folding along 1D algebraic lines $F(a_0 + t, b_0)$; or
  3. Group-testing / disjunct-pool modular projections—either breaking $< 1$ gate/point or proving an unconditional **Spectral-SNR & Degree-Conservation Lower Bound** $\Omega(S_{\mathrm{tot}})$.


---

## 3. Wave 17 Execution Verdicts (`91`–`94`, Complete)

1. **`Branch 93` (`PROVED` — Massive $> 2^{24}\times$ Deployed SNARK-Cycle Collapse):**
   - `MNT4-753` ($Q \approx 2^{3012}$) undergoes a tower-split inversion ($\eta^* \approx 1.22$), making 2D non-tower $(\kappa,\eta,t)=(4,1,2)$ over $\mathbb{Q}$ (De Moivre polar $C_4$ symmetry $a_{\mathrm{Gal}}=4$ + 0-gate wire-swap 2-limb base-$|x|$ `BW`) beat $(2,2,2)$ by **$-8.14$ bits** ($17.1\times$ less RAM) and drop **`MNT4-753` to $2^{113.86\text{–}114.43}$ ASIC** ($199\text{ PB}$ at $\gamma=1$; $30.9\text{ PB}$ at $\gamma=10^3, 2^{118.37}$)—collapsing the **`MNT4-753`/`MNT6-753` recursive-SNARK 2-cycle by $-24.7\text{ to }-25.8$ bits** below Branch `58`'s $2^{139.1}$! (`MNT6-753` backported to $2^{135.8}$ ASIC; full 5-system cycle ranking established.)
2. **`Branch 91` (`PROVED` Asymptotically + Exact $n^* \approx 6{,}000$b Finite-Size Crossover):**
   - Overturns `38` Thm 2.1(1)–(2) (`T32.3`): involutive Lagrange-dual Rational & `GJL` Factories hit **$c_{\mathrm{on}} = c_{\mathrm{space}} = (\frac{4(5+2\sqrt{6})}{9})^{1/3} \approx 1.6385861$** ($c_{\mathrm{pre}} \approx 2.00685$), proved universal across `Factory-MNFS` ($y^*=0$) and all $L_N[\alpha]$ ($\alpha \in [1/3,1)$) via Two-Corner Hadamard–Wigert. Disjoint coset packing seals pre-$N$ skewness; at 2048b, losing skewness ($+96.8$b) and online special-$q_1$ ($+55.5$b) plus $2^{21.7}$/entry 2-stage L1 early-abort Bernstein puts Factories at $2^{110.5\text{–}112.0}$, crossing single-shot Kleinjung ASIC at **$n^* \approx 5{,}800\text{–}6{,}200$ bits**.
3. **`Branch 92` (`PROVED` Asymptotic Refutation of `38` Thm 2.1(3) & Breaking of `44`'s $L[1/3]$/$L[1/4]$ Walls):**
   - Zero-setup streaming Batch-$K$ `GNFS`/`GJL` ($\tilde{O}(B_0+B_1)$ RAM, zero stored table) obeys the exact 3-phase curve $c'(0)=-1 \to 1.638586$ at $\kappa^* \approx 0.3683$, crossing Kleinjung ASIC at **$n_{\mathrm{cross}}^* \approx 3{,}800$b** and achieving **$\ge 2^{10}$ per-key drop at $n_{10}^* \approx 8{,}000$b** (`RSA-8192`; 2048b immune). Pooling $M = L_Q[\beta]$ online `DLP` targets breaks `44`'s Stage-1 $L_Q[1/3]$ and Stage-2 $L_Q[1/4]$ walls ($L_Q[\max(1-\beta,\frac{1-\alpha}{2})]$); concretely for $M \le 2^{40}$, Hybrid Bernstein + EA `ECM` shaves $-1.07\text{ to }-1.72$b (`BN254` $2^{54.93}$, `DSA-2048` $2^{62.52}$, `BLS12-381` $2^{65.28}$).
4. **`Branch 94` (`KILL` on $o(S_{\mathrm{tot}})$ Sub-Linear Sieving + Constructive $2^{4.7}$ ASIC Floor):**
   - Seals $o(S_{\mathrm{tot}})$ single-key sieving across Sparse-FFT ($\Omega(34^m S_{\mathrm{tot}})$), 1D polynomial remainder-tree / Frobenius-GCD folding, and pool-product group testing ($\ge 0.08 S_{\mathrm{tot}}$ queries). Constructively, mod-30 splitting + 4-bit unary counters + **one-sided sieving + 16 KB `Surv1` replay + PRP + Stage-2 Bernstein** cuts dedicated-ASIC sieving to $c_{\mathrm{min}}^{\mathrm{ASIC}} = 24.6\text{–}28.7 \approx 2^{4.7}$ bit-ops/pt, lowering single-key $\gamma=1$ ASIC floors by $-1.4\text{ to }-1.5$b to **`RSA-2048`: $2^{98.0\text{–}98.7}$, `DSA-2048`: $2^{99.7}$ ($<2^{100}$!), `MODP-2048`: $2^{100.5}$, and `BN254`: $2^{101.1}$**.
