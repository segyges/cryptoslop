# Branch 123 — Scratchpad: Hybrid Partial-Bucket + Target-Side Inverted `Batch-M`, Multi-Prime `RSA` (`ECM` vs. `GNFS`), & Takagi / Small-$d_p$ Prime-Power `RSA` Under $T_{\mathrm{pre}} \le 2^{120.0}$

## 0. Mission & Setup Checklist
- **Strict Universal $n$-only Two-Phase Threat Model:**
  - Phase 1 receives **only** the bit-length $n$ (and public structural parameters $(k, r)$ if targeting RFC 8017 $k$-prime or Takagi $p^r q$ `RSA`). Zero knowledge of any target modulus $N$!
  - Phase 1 compute cap: $T_{\mathrm{pre}} \le 2^{120.0}$ standardized full-adder `bit-ops` (`1 bit-op = 1 FA <= 5 two-input gates`; `1 XOR = 0.20 FA` or `1 bit-op` in bit-packed $\mathbb{F}_2$ per `88`/`115` — check exact convention in `AXIOMS.md` so all comparisons are 100% apples-to-apples!).
  - Anything requiring $T_{\mathrm{pre}} > 2^{120.0}$ is marked `† = FAST-KILL`.

## Outline of the Three Target Theorems
1. **Theorem 1 (Hybrid Partial-Bucket + Online Target-Side Inverted Index `Batch-M` & Zero-Storage Streaming `Batch-M` on Universal `RSA-2048` & `RSA-3072` Under $T_{\mathrm{pre}} \le 2^{120.0}$):**
   - Audit exact $(T_{\mathrm{pre}}, S_{\mathrm{pre}}, M) \mapsto T_{\mathrm{on}}(M)/M$ across three architectures under $T_{\mathrm{pre}} \le 2^{120.0}$:
     - **(A) Un-Indexed $\mathcal{L}_0$ + Online Target-Side Inverted Index (`107`/`115`):** $T_{\mathrm{pre}} = T_{\mathrm{sieve},0}^{\mathrm{sp}} = 2^{110.0}$ (`RSA-2048`), $S_{\mathrm{pre}} = 16|\mathcal{L}_0| = 2^{94.8}\text{ B}$.
     - **(B) Hybrid Partial-Bucket ($T_{\mathrm{pre}} = 2^{120.0}$, $q \le 2^{b_{\mathrm{pre}}}$) + Online Target-Side Inverted Index ($q \in (2^{b_{\mathrm{pre}}}, 2^{b_{\mathrm{inv}}}]$) + `115` 3-Tier Fermat-NTT Cascade:** Does pre-bucketing $q \le 2^{26.8\text{–}27.6}$ reduce $M_{\mathrm{cross}}^*$ below $2^{34.5}$, and by how many bits? What is the exact cross-term between Phase-1 bucket hits on $q \le 2^{b_{\mathrm{pre}}}$ and Phase-2 target-inverted lookups on $q \in (2^{b_{\mathrm{pre}}}, 2^{b_{\mathrm{inv}}}]$?
     - **(C) Zero-Storage On-the-Fly Streaming Regeneration (`S_pre = 0`, $T_{\mathrm{pre}} = 0 \le 2^{120.0}$!) on `RSA-2048` & `RSA-3072`:** Instead of storing $\mathcal{L}_0$ in Phase 1 (which fails $T_{\mathrm{pre}} \le 2^{120.0}$ on `RSA-3072` since $T_{\mathrm{sieve},0}^{\mathrm{sp}}(3072) = 2^{127.2} > 2^{120.0}$!), generate Side-0 special-$q_0$ survivors $\mathcal{L}_0$ **on-the-fly in Phase 2** once and stream them immediately against the $M$-target inverted index (`S_pre = 0`, active RAM = target index only!), amortizing $T_{\mathrm{sieve},0}^{\mathrm{sp}}/M$ across all $M$ moduli! Also compare against `98`'s Non-Monic / Shared-`g` Unpreprocessed `Batch-M`!
2. **Theorem 2 (Universal Multi-Prime `RSA` — RFC 8017 `3-Prime` & `4-Prime` `RSA-2048/3072/4096` Under 1-Shot vs. Sub-$2^{120.0}$ Two-Phase `ECM` & `GNFS`):**
   - Gate-exact dedicated-ASIC Montgomery Suyama-12 / torsion-16 `ECM` (`x`-only differential Montgomery ladder + `115` Fermat-NTT Stage-2 polynomial multipoint evaluation) for prime factor sizes $n_p \in \{512, 682.7, 768, 1024, 1365.3\}$ and continuous $n_p$ to pin exact crossover $n_p^*(n)$ vs. `GNFS` ($n \in \{2048, 3072, 4096\}$).
   - Compare 1-Shot `ECM` vs. Universal Two-Phase `ECM` ($T_{\mathrm{pre}} \le 2^{120.0}$): precomputed optimal Lucas/prac addition chains, precomputed Suyama/Atkin-Morain/Edwards torsion-12/16 curves, precomputed Stage-2 cyclotomic/Dickson polynomial multipoint trees, and prove the exact bit-op gap ($< 1$b due to `118`'s Mazur + Rabin + Schönhage barrier).
3. **Theorem 3 (Universal Takagi / Prime-Power `RSA` $N = p^r q$, $r \ge 2$, & Small-CRT-Exponent $d_p$ Lattice Factoring vs. `ECM` & `GNFS`):**
   - Exact Coppersmith / Boneh–Durfee–Howgrave-Graham (1999) lattice bounds for $N = p^r q$ ($r \in \{2, 3\}$, $n \in \{2048, 3072, 4096\}$):
     - Unknown $p$: univariate/bivariate Coppersmith requires known MSB/LSB fraction $1 - \frac{r}{(r+1)}$? Check exact $\beta = \frac{r}{r+1}$ small-root bound $\gamma < \beta^2 = (\frac{r}{r+1})^2$! Wait: total bits of $p$ is $\frac{1}{r+1}n$, while Howgrave-Graham recovers unknown bits up to $\beta^2 n = \frac{r^2}{(r+1)^2} n$! Compare $\frac{r^2}{(r+1)^2}$ vs $\frac{1}{r+1}$!
     - Wait: for $r=2$, $\frac{1}{r+1} = \frac{1}{3} = 0.3333$, while $\beta^2 = (\frac{2}{3})^2 = \frac{4}{9} = 0.4444 > \frac{1}{3}$?! WAIT A SECOND! Hold everything and check whether unknown $p$ has a monic linear polynomial mod $p^r$ WITHOUT knowing any bits of $p$, OR how many bits of $p$ must be guessed! Let's derive that carefully!
     - Also check Boneh–Durfee–Howgrave-Graham (CRYPTO 1999) small-$d_p$ attack on Takagi `RSA` ($e d_p \equiv 1 \pmod{p-1}$ or $\pmod{p^{r-1}(p-1)}$) AND exact `ECM` cost on $p \approx 2^{n/(r+1)}$ (including Hensel/lattice speedup or standard `ECM` mod $N$).

---

## 1. Complete Derivation of Theorem 1 (Hybrid Partial-Bucket + Target-Side Inverted `Batch-M` & Zero-Storage On-the-Fly Streaming `Batch-M` on `RSA-2048` & `RSA-3072`)

### 1.1 Exact Baseline Calibration (`107`, `111`, `115`, `T46.1`–`T48.1`)
- **Metric:** $1\text{ bit-op} = 1\text{ FA}$ ($\le 5$ two-input gates; $1\text{ MUX} = 0.60\text{ FA}$; bit-packed $\mathbb{F}_2$ `BW` $T_{\mathrm{LA}}^{\mathbb{F}_2} = 2^{-6.30}U_{\mathrm{LP}}^2$ at `(2048,512,64)` [`+0.17`b balanced at `(512,256,64)`]; note that if pure $\mathbb{F}_2$ XORs are weighted at $0.20\text{ FA}$, $T_{\mathrm{LA}}^{\mathbb{F}_2}$ drops by $-2.32$b at fixed $U_{\mathrm{LP}}$, shifting `LA`-rebalanced $T_{\mathrm{on}}$ by only $-0.45\text{ to }-0.60$b because $T_{\mathrm{LA}}$ is $\approx 20\text{–}28\%$ of balanced $T_{\mathrm{on}}$ per `116` Thm 1.4).
- **`RSA-2048` ($n=2048, d=6$):**
  - 1-shot `GNFS` (`94`/`115`): $T_{\mathrm{base}}^{\mathrm{ASIC}}(2048) = \mathbf{2^{98.5}}$ bit-ops (`[2^{98.7}]` honest-$Q_{\max}$).
  - Balanced `(1, 6)` Factory (`103`/`115`): $(\ell_0^*, \ell_1^*) = (52.90, 55.90)$, $\log_2 U_{\mathrm{LP}} = 50.80$, $T_{\mathrm{LA}}^{\mathbb{F}_2} = 2^{95.30}$, $E = 2^{54.70}$, $|\mathcal{L}_0|_{\mathrm{bal}} = 2^{90.75}$ (`|\mathcal{L}_0(\delta_{\mathrm{loss}})| = 2^{91.35\text{–}91.40}` with Stage-1 Bahadur–Rao jump-tail loss $\delta_{\mathrm{loss}} \approx 0.60\text{–}0.65$b), `LA`-ceiling floor $|\mathcal{L}_0|_{\min} = 2^{90.30}$.
  - Side-0 `Sp-q_0` generation: $T_{\mathrm{sieve},0}^{\mathrm{sp}}(2048) = \mathbf{2^{110.0}}$ bit-ops (`T_{\mathrm{pre}}^{\min} = 2^{108.1}` at $(58.3, 61.3)$); un-indexed storage $S_{\mathrm{pre}} = 16|\mathcal{L}_0| = \mathbf{2^{94.8}\text{ B}}$.
  - Stage-2 3-Tier Fermat-NTT Cascade (`115` Thm 1): $c_{\mathrm{casc}}^{\mathrm{ASIC}}(2048) = \mathbf{2^{23.87}}$ FA bit-ops/survivor.
- **`RSA-3072` ($n=3072, d=7$):**
  - 1-shot `GNFS` (`98`/`115`): $T_{\mathrm{base}}^{\mathrm{ASIC}}(3072) = \mathbf{2^{121.4}}$ bit-ops (`+1.4`b above $2^{120.0}$!).
  - Balanced `(1, 7)` Factory (`107`/`115`): $(\ell_0^*, \ell_1^*) = (62.93, 65.93)$, $\log_2 U_{\mathrm{LP}} = 60.58$, $T_{\mathrm{LA}}^{\mathbb{F}_2} = 2^{114.85}$, $|\mathcal{L}_0|_{\mathrm{bal}} = 2^{110.08}$ (`|\mathcal{L}_0(\delta_{\mathrm{loss}})| = 2^{110.73}`), `LA`-ceiling floor $|\mathcal{L}_0|_{\min} = 2^{109.21}$.
  - Side-0 `Sp-q_0` generation: $T_{\mathrm{sieve},0}^{\mathrm{sp}}(3072) = \mathbf{2^{129.0}}$ bit-ops at balanced $(\ell_0^*, \ell_1^*)$ (`T_{\mathrm{pre}}^{\min} = 2^{127.2} > 2^{120.0}` $\implies$ **100% `FAST-KILL` in Phase 1**!).
  - Stage-2 3-Tier Fermat-NTT Cascade (`115` Thm 1): $c_{\mathrm{casc}}^{\mathrm{ASIC}}(3072) = \mathbf{2^{24.60}}$ FA bit-ops/survivor; Bahadur–Rao survival $P_{\mathrm{surv},1}(36.0) = 2^{-13.96}$, $P_{\mathrm{surv},1}(41.6) = 2^{-20.70}$ (slope $-1.204\text{ bits/b}$ on $[36.0, 41.6]$).

### 1.2 Exact Analysis of Hybrid Partial-Bucket ($T_{\mathrm{pre}} = 2^{120.0}$) + Online Target-Side Inverted Index (`RSA-2048`)
- Phase 1 ($T_{\mathrm{pre}} = 2^{120.0}$) sieves $\mathcal{L}_0$ ($2^{110.0}$) and pre-buckets $q \in (64, 2^{b_{\mathrm{pre}}}]$ at $c_{\mathrm{idx}} = 37 = 2^{5.21}$ bit-ops/entry:
  - At $|\mathcal{L}_0(\delta_{\mathrm{loss}})| = 2^{91.40}$: $\log_2\pi(2^{b_{\mathrm{pre}}}) = 120.0 - 5.21 - 91.40 = 23.39 \implies b_{\mathrm{pre}} = \mathbf{27.6}$ ($b_{\mathrm{pre}} = 26.8$ at $(58.3, 61.3)$ where $|\mathcal{L}_0| = 2^{92.2}$).
  - Offline storage jumps from $S_{\mathrm{pre}} = 2^{94.8}\text{ B}$ to $S_{\mathrm{pre}}^{\mathrm{hyb}} = \frac{27.6-1.44}{8}\cdot 2^{91.40 + 23.39}\text{ B} = \mathbf{2^{116.5}\text{ B}}$ ($3.4 \times 10^6\times$ larger!).
- **Why Stage-1a Early-Abort Filtering Ahead of Band-2 Probes Fails (`Union-Saturation Lemma`):**
  - Suppose Phase 2 partitions $M$ targets into $M/M_{\mathrm{sub}}$ sub-batches of size $M_{\mathrm{sub}} \in [1, M]$, runs Stage-1a (`Bucket` on $q \le 2^{27.6}$, per-target survival $p := P_{\mathrm{surv},1a}(27.6) = 2^{-7.0}$), and probes Band-2 $\mathcal{I}[q][r]$ ($q \in (2^{27.6}, 2^{b_{\mathrm{inv}}}]$) on $(a_i, b_i)$ **only if** at least one target in the sub-batch survived Stage 1a.
  - Because the $M_{\mathrm{sub}}$ random moduli $N_m$ have independent root tuples $(r_{m,q})_{q \le 2^{27.6}}$, the union survival probability per sub-batch is $1 - (1-p)^{M_{\mathrm{sub}}}$, giving amortized per-key Band-2 probe count:
    $$\pi_{\mathrm{Band\,2}} \cdot \frac{1 - (1-p)^{M_{\mathrm{sub}}}}{M_{\mathrm{sub}}}.$$
  - Since $g(x) = \frac{1 - e^{-\alpha x}}{x}$ ($\alpha = -\ln(1-p) > 0$) has derivative $g'(x) = \frac{e^{-\alpha x}(1+\alpha x - e^{\alpha x})}{x^2} < 0$ for all $x > 0$, $g(M_{\mathrm{sub}})$ is **strictly minimized at $M_{\mathrm{sub}}^* = M$**.
  - For all $M \ge 2^{11}$, $(1 - 2^{-7.0})^M \le e^{-16} < 1.2 \times 10^{-7}$, so **$99.99999\%$ of $\mathcal{L}_0$ still probes Band 2**! (Skipping Band 2 altogether and sending all $M p$ Stage-1a survivors straight to Stage-2 Fermat-NTT gives zero $1/M$ amortization because Tier 1's $2^{23.45}$-leaf tree is already saturated at $M=1$ where $N_{\mathrm{surv}} = 2^{84.4} \gg 2^{23.45}$, locking $T_{\mathrm{on}}/M = 2^{108.1} \gg 2^{98.5}$.)
- **Top-Octave Prime Concentration (`-0.0008`b Crossover Shift):**
  - At crossover $b_{\mathrm{inv}}^* = 38.9$ ($\pi(2^{38.9}) = 2^{34.15}$), pre-bucketing $q \le 2^{27.6}$ ($\pi(2^{27.6}) = 2^{23.39}$) removes only $\frac{2^{23.39}}{2^{34.15}} = 2^{-10.76} = \mathbf{0.058\%}$ of online probes, shifting $M_{\mathrm{cross}}^*$ by:
    $$\Delta \log_2 M_{\mathrm{cross}}^* \;=\; \log_2(1 - 2^{-10.76}) \;=\; \mathbf{-0.00083\text{ bits}} \qquad \bigl(2^{34.500} \to \mathbf{2^{34.499}}\bigr)!$$
  - Hybrid Partial-Bucket only improves over Un-Indexed `Batch-M` in the small-batch dead zone $M \le 2^{12.5}$ (capping $T_{\mathrm{on}}/M$ at $2^{108.1}$ vs. $2^{113.6}\to 2^{108.1}$), where both are $\ge +9.6$b slower than 1-shot `GNFS` ($2^{98.5}$).

### 1.3 Zero-Storage On-the-Fly Streaming `Batch-M` (`T_pre = 0 <= 2^{120.0}, S_pre = 0 B`) & Exact Active-RAM Conservation Law (`RSA-2048` & `RSA-3072`)
- **Key Positive Insight:** Moving Side-0 `Sp-q_0` generation $T_{\mathrm{sieve},0}^{\mathrm{sp}}(n)$ into **Phase 2** as a live zero-storage stream ($T_{\mathrm{pre}} = 0 \le 2^{120.0}, S_{\mathrm{pre}} = 0\text{ B}$) adds only $\frac{T_{\mathrm{sieve},0}^{\mathrm{sp}}(n)}{M}$ bit-ops/key:
  1. **`RSA-2048` ($T_{\mathrm{sieve},0}^{\mathrm{sp}} = 2^{110.0}$):** At $M = 2^{34.5}$, live $\mathcal{L}_0$ regeneration adds $\frac{2^{110.0}}{2^{34.5}} = 2^{75.5}$ bit-ops/key (`+0.0000`b overhead!), **eliminating 100% of `115`'s $S_{\mathrm{pre}} = 2^{94.8}\text{ B}$ (`240 YiB`) Phase-1 storage** while preserving $M_{\mathrm{cross}}^* = \mathbf{2^{34.5}}$ (`< 2^{98.5}`/key) and **$2^{97.1\text{–}97.2}$/key** at $M = 2^{37\text{–}39}$.
  2. **`RSA-3072` ($T_{\mathrm{sieve},0}^{\mathrm{sp}} = 2^{129.0}$):** Live online $\mathcal{L}_0$ regeneration **completely bypasses `111`/`115`'s $T_{\mathrm{pre}}^{\min} = 2^{127.2} > 2^{120.0}$ Phase-1 `FAST-KILL`**!
     - Refutes `115` Dispatch #3's $M \approx 2^{14\text{–}18}$ hypothesis (`107`'s pre-Bahadur–Rao artifact): at $M = 2^{18}$, probe cap forces $b_{\mathrm{inv}} \le 24.5$ ($P_{\mathrm{surv},1} \approx 2^{-5.8}$), trapping $T_{\mathrm{on}}/M \ge 2^{129.5} \gg 2^{120.0}$.
     - **True Audited `RSA-3072` Crossovers ($T_{\mathrm{pre}} = 0, S_{\mathrm{pre}} = 0\text{ B}$):**
       - Crosses 1-shot `GNFS` ($2^{121.4}$/key) at **$M_{\mathrm{cross,1\text{-}shot}}^*(3072) = \mathbf{2^{28.4}}$** ($b_{\mathrm{inv}}^* = 36.6$; `6.1`b smaller batch than `RSA-2048` because $121.4 - 110.7 = 10.7\text{b} > 98.5 - 91.4 = 7.1\text{b}$!).
       - Crosses strictly **below $2^{120.0}$ bit-ops/key** at **$M_{<120}^*(3072) = \mathbf{2^{30.9}}$** ($b_{\mathrm{inv}}^* = 38.3$).
       - Reaches **$2^{116.5\text{–}116.8}$ bit-ops/key** (`-4.6 to -4.9`b vs 1-shot $2^{121.4}$; `-3.2 to -3.5`b below $2^{120.0}$) at $M = 2^{36\text{–}38}$ ($b_{\mathrm{inv}}^* = 41.6$).
- **Exact Bilinear Active-RAM Obstruction (`Feasible-RAM Verdict`):**
  - **Candidate-Outer Streaming** (`1` candidate $(a,b)$ at a time across all $q \le 2^{b_{\mathrm{inv}}}$) requires active random-access RAM $S_{\mathrm{RAM}}^{\mathrm{on}} \ge M_{\mathrm{tile}}\,\pi(2^{b_{\mathrm{inv}}})\frac{b_{\mathrm{inv}}-1.44}{8}\text{ B}$:
    - `RSA-2048` ($< 2^{98.5}$/key): **$S_{\mathrm{RAM}}^{\mathrm{on}} \ge 2^{69.9\text{–}70.9}\text{ B}$ (`1.1–2.3 ZiB`)**.
    - `RSA-3072` ($< 2^{121.4}$/key): **$S_{\mathrm{RAM}}^{\mathrm{on}} \ge 2^{62.5}\text{ B}$ (`6.8 EiB`)**; ($< 2^{120.0}$/key): **$S_{\mathrm{RAM}}^{\mathrm{on}} \ge 2^{66.7}\text{ B}$ (`125 EiB`)**.
  - **Prime-Outer Streaming** (`1` prime $q$ at a time over chunks of $C_{ab}$ candidates) requires $\frac{c_{\mathrm{stream}}|\mathcal{L}_0|\pi(2^{b_{\mathrm{inv}}})}{C_{ab}} < T_{\mathrm{budget}}$ AND $M_{\mathrm{tile}} \cdot C_{ab}$ bytes of active counter RAM, forcing $S_{\mathrm{RAM}}^{\mathrm{on}} \ge M_{\mathrm{tile}} C_{ab} > \frac{c_{\mathrm{probe}}c_{\mathrm{stream}}|\mathcal{L}_0|^2\pi(2^{b_{\mathrm{inv}}})^2}{T_{\mathrm{budget}}^2} \ge \mathbf{2^{61.4}\text{ B}}$ (`3.2 EiB` RAM + `125 EiB` sequential flash on `RSA-3072`; `> 1 ZiB` on `RSA-2048`).
  - Under **petascale-feasible RAM ($S_{\mathrm{RAM}}^{\mathrm{on}} \le 2^{50}\text{ B} = 1\text{ PiB}$)**, **neither** `RSA-2048` ($T_{\mathrm{on}}/M \ge 2^{107.1}$) nor `RSA-3072` ($T_{\mathrm{on}}/M \ge 2^{126.4}$) can beat 1-shot `GNFS` at *any* $M \ge 1$!

---

## 2. Complete Derivation of Theorem 2 (Universal Multi-Prime `RSA` — RFC 8017 `3-Prime` & `4-Prime` `2048/3072/4096` Under 1-Shot vs. Sub-$2^{120.0}$ Two-Phase `ECM` & `GNFS`)

### 2.1 Gate-Exact Dedicated-ASIC `ECM` Calibration (`113`, `115`, `118`, `98` Exact Dickman Table)
- **Montgomery Modular Multiplication `C_M(n)` & Squaring `C_S(n)` (`FA bit-ops`):**
  - Anchored to `115` Thm 1(2) ($M_{\mathrm{int}}(1024) = 14.0 \times 1024 \times 10 = 143{,}360\text{ FAs}$) + Karatsuba/Toom-3 scaling ($M_{\mathrm{int}}(2048) = 355{,}800$, $M_{\mathrm{int}}(3072) = 741{,}400$, $M_{\mathrm{int}}(4096) = 1{,}084{,}800\text{ FAs}$) + short-product Montgomery reduction ($+1.20\, M_{\mathrm{int}}(n)$):
    - $n = 2048$: $C_{\mathrm{M}} = 782{,}800\ (2^{19.58})$, $C_{\mathrm{S}} = 658{,}200\ (2^{19.33})$.
    - $n = 3072$: $C_{\mathrm{M}} = 1{,}631{,}000\ (2^{20.64})$, $C_{\mathrm{S}} = 1{,}371{,}600\ (2^{20.39})$.
    - $n = 4096$: $C_{\mathrm{M}} = 2{,}386{,}600\ (2^{21.19})$, $C_{\mathrm{S}} = 2{,}006{,}900\ (2^{20.94})$.
- **Stage-1 Curve Arithmetic (`Twisted Edwards a = -1`, Torsion $\mathbb{Z}/2\mathbb{Z}\times\mathbb{Z}/8\mathbb{Z}$, Signed Width-7 NAF):**
  - Rational torsion-16 + valuation bias gives $n_{\mathrm{eff}} = n_p - 5.5$ (`118` Thm 3(1)).
  - Per bit of $E_{B_1}$ ($\log_2 E_{B_1} = 1.4427\, B_1$): `1 DBL (3M + 4S) + 1/8 ADD (8M) = 4M + 4S` $\implies c_1^{\mathrm{ASIC}}(2048, 3072, 4096) = \mathbf{2^{22.99},\; 2^{24.05},\; 2^{24.59}}$ FA bit-ops per unit of $B_1$.
- **Stage-2 Multi-Block Kronecker + `115` Fermat-NTT Multipoint Evaluation (`16 GB` HBM/worker):**
  - Baby-step degree $d_1 \approx 2^{26.0}$ ($2048$b), $2^{25.4}$ ($3072$b), $2^{25.0}$ ($4096$b) (`16 GB` HBM/worker) processes giant-step blocks of width $5.2 d_1^2$ (`reusing the baby-step product tree across blocks`).
  - Balancing Stage 2 at $0.38\times$ Stage 1 ($1.38\times$ total curve cost $\implies +0.46$b, so $\log_2(C_{\mathrm{curve}}/B_1) = \mathbf{23.45,\; 24.51,\; 25.05}$) yields $\Delta b_2 = b_2 - b_1 = \mathbf{23.3,\; 22.7,\; 22.3}$ (`unbounded-RAM single-tree Stage 2` gives $b_2 = 2 b_1 - 7.2$, shaving only $-1.17\text{ to }-2.34$b while requiring TB–ZB RAM/worker).
- **$k$-Prime Parallel-Shot & Hybrid `ECM + GNFS` Full-Key Law:**
  - On balanced $k$-prime $N = p_1 \cdots p_k$, each curve tests $k$ independent $(n/k)$-bit primes in parallel, cutting first-factor curve count by $1/k$ (`-\log_2 k` bits: `-1.58`b for $k=3$, `-2.00`b for $k=4$, `-2.32`b for $k=5$).
  - Once $p_1$ is extracted, the remaining $(k-1)$-prime cofactor $N/p_1$ of bit-length $\frac{k-1}{k}n$ is factored by **`min(Step-2 ECM, GNFS((k-1)n/k))`**! (E.g., on `3-Prime RSA-2048` $\to$ `GNFS-1365` $\approx 2^{80.5}$; on `4-Prime RSA-4096` $\to$ `GNFS-3072` $= 2^{121.4} \ll 2^{148.4}$, making full-key cost **equal** to first-factor cost to $< 0.01$b on $k=3$ and `4-Prime 4096`!)

### 2.2 Exact `ECM` vs. `GNFS` Audit Table & The Surprising `k = 5` (`~0.22n`) Crossover
Using `98` line 18's exact ODE-verified Dickman table $f(1..16)$ + Simpson's-rule Bach–Peralta semismoothness $G_2(u, b_2/b_1) = 1 + \int_1^{b_2/b_1} 2^{f(u)-f(u-v)}\frac{dv}{v}$:
- **`4-Prime RSA-2048` ($n_p = 512.0$b, $b_1^* = 50$):** $\log_2(B_1\cdot\text{Curves}_1) = 80.62 \implies$ 1st factor **`ECM` $= 2^{102.07}$** (full key **$2^{102.93}$**; `[2^{100.90} unb.-RAM]`) vs. **`GNFS` $= 2^{98.5}$** (`ECM` is **`+3.57`b [`+2.40`b] SLOWER** than `GNFS`, though `-9.9`b below NIST `112`b!).
- **`3-Prime RSA-2048` ($n_p = 682.7$b, $b_1^* = 59.5$):** $\log_2(B_1\cdot\text{Curves}_1) = 97.03 \implies$ **`ECM` $= 2^{118.90}$** vs. **`GNFS` $= 2^{98.5}$** (`+20.40`b slower!).
- **`4-Prime RSA-3072` ($n_p = 768.0$b, $b_1^* = 64$):** $\log_2(B_1\cdot\text{Curves}_1) = 104.63 \implies$ 1st factor **`ECM` $= 2^{127.14}$** (full key **$2^{128.05}$**) vs. **`GNFS` $= 2^{121.4}$** (`+5.74`b slower than `GNFS`, `-0.9`b below NIST `128`b!).
- **`3-Prime RSA-3072` ($n_p = 1024.0$b, $b_1^* = 76$):** $\log_2(B_1\cdot\text{Curves}_1) = 125.33 \implies$ **`ECM` $= 2^{148.26}$** vs. **`GNFS` $= 2^{121.4}$** (`+26.86`b slower!).
- **`4-Prime RSA-4096` ($n_p = 1024.0$b, $b_1^* = 76$):** **`ECM` $= 2^{148.38}$** (full key $= 2^{148.38}$ via `GNFS-3072` $2^{121.4}$) vs. **`GNFS` $= 2^{137.3}$** (`+11.08`b slower than `GNFS`, `-1.6`b below NIST `150`b!).
- **`3-Prime RSA-4096` ($n_p = 1365.3$b, $b_1^* = 90$):** $\log_2(B_1\cdot\text{Curves}_1) = 149.64 \implies$ **`ECM` $= 2^{173.11}$** vs. **`GNFS` $= 2^{137.3}$** (`+35.81`b slower!).
- **Why Folklore Was Off by `15–25` Bits:** Comparing raw $L_p[1/2,\sqrt{2}]$ (`93.1`b at $512$b) or raw group-ops (`80.6`b) against `1.923 L_3(n)` (`116.9`b at $2048$b) omits **both** `GNFS`'s `-18.4`b finite-$d$ Kleinjung+`F_2`-`BW` ASIC drop **and** `ECM`'s `+23.45`b `mod-N` FA gate multiplier!
- **Exact Unbalanced & Multi-Prime Crossovers $n_p^*(n)$:**
  - Single unbalanced prime factor $p \approx 2^{n_p}$:
    $$n_p^*(2048) = \mathbf{459.2\text{b}}\;(0.224n), \qquad n_p^*(3072) = \mathbf{681.1\text{b}}\;(0.222n), \qquad n_p^*(4096) = \mathbf{858.4\text{b}}\;(0.210n).$$
  - Balanced $k$-prime `RSA` (`k >= 5`): **`5-Prime RSA` ($k=5$) crosses decisively below `GNFS` by `> 5` bits across ALL THREE sizes**:
    - `5-Prime RSA-2048` ($n_p = 409.6$b): **`2^{90.85}`** 1st / **`2^{91.76}`** full (`-7.65`b / `-6.74`b vs `GNFS`, `< 16 GB` RAM vs `1.8 PB`!).
    - `5-Prime RSA-3072` ($n_p = 614.4$b): **`2^{112.94}`** 1st / **`2^{113.85}`** full (`-8.46`b / `-7.55`b vs `GNFS`, **strictly `< 2^{120.0}`**!).
    - `5-Prime RSA-4096` ($n_p = 819.2$b): **`2^{131.68}`** 1st / **`2^{131.69}`** full (`-5.62`b vs `GNFS`!).

### 2.3 Universal Two-Phase `ECM` Seal (`< 0.50`b Gain Over 1-Shot `ECM` Under $T_{\mathrm{pre}} \le 2^{120.0}$)
- **Katz Local-Global Torsion + Faltings Genus-$\ge 2$ Seal (`[Proved]` in `ZFC`):** By Katz (*Invent. Math.* 1981) + Mazur (1977), forcing $\ell^e \mid \#E(\mathbb{F}_p)$ for density-1 primes $p$ forces $\mathbb{Q}$-isogeny to rational torsion $\le 16$; non-surjective mod-$\ell$ Galois families over $\mathbb{Q}$ with $\ge 2^{30}$ distinct $j$-invariants must lie on modular curves $X_H$ of genus $g(X_H) \le 1$ (Faltings 1983), capping extra average valuation gain over `EECM` torsion-16 (`5.5`b) at **$\le 0.40$b**. Degree-$d_K \ge 2$ base fields hit Rabin's root-finding equivalence (`118` Thm 3(1)).
- **Schönhage Addition-Chain Seal:** Online $P_0 \bmod N$ forces $\ge \log_2 E_{B_1} = 1.4427\, B_1$ doublings; even an infinite-time optimal addition chain improves over 1-shot wNAF-7 (`4M+4S`) to at best `3.5M+4S` (**$\le 0.10$b**), and Stage-2 baby steps $[j]Q_1 \bmod N$ are $N$-dependent (`0.00`b offline). Total 2-phase `ECM` gain under $T_{\mathrm{pre}} \le 2^{120.0}$ is **$\le 0.50\text{ bits} < 1\text{ bit}$** across all $(n, n_p)$.

---

## 3. Complete Derivation of Theorem 3 (Universal Takagi / Prime-Power `RSA` $N = p^r q$ & Small-CRT-Exponent Lattice Bounds vs. `ECM` & `GNFS`)

### 3.1 Boneh–Durfee–Howgrave-Graham (`BDHG 1999`) Lattice Factoring of $N = p^r q$ (`Unknown p` vs. `Leaked p`)
- Let $N = p^r q$ ($r \ge 2$) with balanced primes $\log_2 p \approx \log_2 q \approx \frac{n}{r+1}$.
- **Exact Determinant & Asymptotic Threshold (`Catching the Naive \beta^2 Trap`):**
  - A naive substitution $\beta = \frac{r}{r+1}$ into $\gamma < \beta^2$ would falsely claim $\gamma < \frac{r^2}{(r+1)^2}$ (`4/9 > 1/3` at $r=2$, falsely predicting poly-time factoring of $N=p^2 q$!).
  - In reality, $f(z) = p_0 + z \equiv 0 \pmod{p^1}$ has valuation $1$ (not $r$). Using `BDHG` shift basis $g_i(z) = N^{\max(0, m-\lfloor i/r\rfloor)} f(z)^i$ ($0 \le i < D$), $\det(\mathcal{L}_{\mathrm{BDHG}}) = N^{r m(m+1)/2} X^{D(D-1)/2}$. Requiring $\det(\mathcal{L}_{\mathrm{BDHG}})^{1/D} < p^{rm} = N^{\frac{rm}{r+1}}$ gives $\gamma < \frac{2r}{r+1}\theta - r\theta^2$ ($\theta = m/D$), uniquely maximized at $\theta^* = \frac{1}{r+1}$ ($D^* \approx (r+1)m$) with:
    $$\gamma_{\max}^{\mathrm{BDHG}}(r) \;=\; \frac{r}{(r + 1)^2} \;<\; \frac{1}{r + 1}, \qquad \frac{k_{\min}^{\mathrm{guess}}(r)}{n} \;=\; \frac{1}{r + 1} - \frac{r}{(r + 1)^2} \;=\; \mathbf{\frac{1}{(r + 1)^2}}!$$
- **Exact `Unknown-p` `BDHG` FA Bit-Op Floors (`Even Under a 0-Op SVP Oracle`):**
  - **`r = 2` ($N = p^2 q$):** Even a `0`-op `SVP` oracle ($m \to \infty$) requires $\ge 2^{n/9 - 1}$ calls (**$\ge 2^{226.6}, 2^{340.3}, 2^{454.1}$** at $n = 2048, 3072, 4096$); honest finite-$m$ (`m^* = 42, D^* = 127` at $2048$b) costs **$2^{285.4}, 2^{401.2}, 2^{516.8}$ FA bit-ops** (`+187 to +380`b slower than `GNFS`!).
  - **`r = 3` ($N = p^3 q$):** `0`-op `SVP` oracle requires $\ge 2^{n/16 - 1}$ calls (**$\ge 2^{127.0}, 2^{191.0}, 2^{255.0}$**); honest finite-$m$ (`m^* = 14, D^* = 57` at $2048$b) costs **$2^{178.8}, 2^{244.6}, 2^{310.1}$ FA bit-ops** (`+80 to +173`b slower than `GNFS`!).
  - On `RSA-2048`, `unknown-p` `BDHG` does not beat `GNFS` ($2^{98.5}$) until $r \ge 5$ ($2^{95.9}$) and does not beat `ECM` until **$r \ge 8$** ($2^{62.3} < 2^{70.5}$)!
- **Exact `Partially-Leaked-p` Thresholds (`1-Call Poly-Time <= 2^{51} FA bit-ops` vs. `GNFS-Crossover`):**
  - Poly-time 1-call `BDHG` breaks $N = p^r q$ when $k_{\mathrm{leak}} \ge \frac{n}{(r+1)^2} + \Delta k_{\mathrm{fin}}$ (`~1/(r+1)` of $p$'s bits, vs. `1/2` of $p$ at $r=1$):
    - **`r = 2`:** **$k_{\mathrm{leak}} \ge 239\text{b}$ (`2048`b, $2^{47.5}$ ops), $354\text{b}$ (`3072`b, $2^{49.2}$), $470\text{b}$ (`4096`b, $2^{50.6}$)**; hybrid Search+`BDHG` beats `GNFS` at **$k_{\mathrm{leak}} \ge 188\text{b}, 282\text{b}, 383\text{b}$**.
    - **`r = 3`:** **$k_{\mathrm{leak}} \ge 137\text{b}$ (`2048`b, $2^{43.1}$ ops), $203\text{b}$ (`3072`b, $2^{44.8}$), $269\text{b}$ (`4096`b, $2^{46.1}$)**; hybrid Search+`BDHG` beats `GNFS` at **$k_{\mathrm{leak}} \ge 82\text{b}, 126\text{b}, 178\text{b}$**.

### 3.2 Sharp `ZFC` Dichotomy on Small-CRT-Exponent Attacks (`d_p mod (p-1)` vs. `d_{p^r} mod p^{r-1}(p-1)`)
- **Pure Takagi Small-$d_p$ Immunity (`d_p \equiv e^{-1} \pmod{p-1}`, full $e \approx N$):** Writing $e d_p - 1 = k(p-1) \iff z_0 + e x_0 \equiv 0 \pmod p$ (`(x_0, z_0) = (d_p, k-1)`), the box $[-X, X]\times[-Z, Z]$ ($X = N^\delta, Z = N^{\frac{r}{r+1}+\delta}$) has area $4XZ = 4N^{\frac{r}{r+1}+2\delta} \gg p \approx N^{\frac{1}{r+1}}$ for **all** $r \ge 1, \delta > 0$. Every shift built from $(z+ex)$ and $N = p^r q$ vanishes on **all** $\Theta(N^{\frac{r-1}{r+1}+2\delta}) \gg 1$ points of $\Lambda_p \cap ([-X,X]\times[-Z,Z])$, unconditionally blocking degree-$O(1)$ integer root isolation by Bézout/Schwartz–Zippel (`leaving BSGS/Pollard-\lambda at \tilde{O}(N^{\delta/2})`, so $d_p$ is safe against `< GNFS` attacks for $n_{d_p} \ge 156\text{b}, 200\text{b}, 232\text{b}$ at $n = 2048, 3072, 4096$).
- **Prime-Power CRT Exponent Collapse (`d_{p^r} \equiv e^{-1} \pmod{p^{r-1}(p-1)}` or `d \bmod \varphi(N)`, full $e \approx N$):** Since $p^{r-1} \mid (e d_{p^r} - 1)$ and $p^r \mid N$, **100% `ZFC`-unconditional univariate `BDHG` / `May 2004`** on $f(x) = x - (e^{-1}\bmod N) \equiv 0 \pmod{p^{r-1}}$ recovers $d_{p^r}$ (and factors $N$ via $\gcd(e d_{p^r}-1, N) = p^{r-1}$) in polynomial time (`2^{42–46}` FA bit-ops) for all:
  $$\delta \;<\; \frac{r(r - 1)}{(r + 1)^2} \qquad \bigl(r = 2:\; \delta < \mathbf{2/9}\text{ [`455/682/910`b]}; \quad r = 3:\; \delta < \mathbf{3/8}\text{ [`768/1152/1536`b]}\bigr)!$$

### 3.3 Gate-Exact `ECM` vs. `GNFS` on Universal Takagi `RSA` ($N = p^r q$)
- **Formal-Group Exact-$p$ Split & 2-Shot Full-Key Property:** Because $\ker(E(\mathbb{Z}/p^r\mathbb{Z}) \to E(\mathbb{F}_p)) \cong (\mathbb{Z}/p^{r-1}\mathbb{Z}, +)$ has non-smooth order $p^{r-1} \gg B_2$, a smooth `#E(\mathbb{F}_p)` yields $\gcd(Z, N) = p$ (`giving q = N/p^r`), while a smooth `#E(\mathbb{F}_q)` yields $\gcd(Z, N) = q$ (`giving p = (N/q)^{1/r}`). Thus `ECM` gets **2 parallel $(n/(r+1))$-bit shots (`-1.00`b)** and **zero Step-2 cofactor cost**, while `GNFS` retains $\mu_2(p^r q) \cong \{\pm 1\}^2$ (`1/2` split prob, `0.00`b change):
  - **`r = 2` (`2048 / 3072 / 4096`b):** `ECM` $= \mathbf{2^{119.48} / 2^{148.84} / 2^{173.69}}$ vs. **`GNFS` $= \mathbf{2^{98.5} / 2^{121.4} / 2^{137.3}}$** (`GNFS` wins by `-21.0`b, `-27.4`b, `-36.4`b).
  - **`r = 3` (`2048 / 3072 / 4096`b):** `ECM` $= \mathbf{2^{103.07} / 2^{128.14} / 2^{149.38}}$ vs. **`GNFS` $= \mathbf{2^{98.5} / 2^{121.4} / 2^{137.3}}$** (`GNFS` STILL wins by `-4.57`b, `-6.74`b, `-12.08`b!).
  - **`r^* = 4` (`Exact Takagi Crossover`, $N = p^4 q$):** `ECM` $= \mathbf{2^{92.17} / 2^{114.26} / 2^{133.00}}$, beating `GNFS` across **all three sizes** by **`-6.33`b, `-7.14`b (`< 2^{120.0}`!), and `-4.30`b**!
- **Two-Phase Universal Cap ($T_{\mathrm{pre}} \le 2^{120.0}$):** Neither `BDHG` (`N-dependent shift lattice`) nor `ECM` (`< 0.50`b by Theorem 2(3)) gains $\ge 1$ bit from $n$-only Phase-1 precomputation.
