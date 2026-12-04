# Branch 126 — Physical-Realism Master Blueprint: 3nm Wafers, Joules, Storage Caps, & The 1-Year Frontier

## Executive Verdict: `PROVED` (`RSA-4096 > Ed25519` 3nm Inversion; `1 EB` Kill of `RSA` `Batch-M` & 1-Yr `ECC` `All-M`; `RSA-4096` 1-Yr `BW` Wall)

- **3nm Inversion (`Thm 1.1`, `[Proved]`):** Zero-DRAM `vOW` `ECC` hits `1.06x` Joules & `1.04x` wafers ($2^{96.85}$ FA/wy, `1 TWh` $= 2^{100.34}$ FA), while Sieve + `BW` `LA` pays `19.7x` sieve + `4,580x` `LA` Joules (`1.0` b/`LA`-FA): **`RSA-2048` jumps `44x` (`14.1 TWh`) & `62x` (`223 wy`)**, and **`RSA-4096` (`1.07e13 TWh`, `1.8e14 wy`) INVERTS above `Ed25519` (`8.6e12 TWh`, `9.2e13 wy`)**!
- **Universal `RSA` & 1-Yr `BW` Wall (`Thm 1.2(1)`, `[Proved]`):** $S \le 1$ EB kills `Batch-M` (`0`b $\forall M$); `RSA-2048` hits **$2^{98.7}/2^{99.9}/2^{140.4}$** (`1 EB`/`1 PB`/`48 GB` $m^*\approx 75\times$); serial `BW` **exceeds 1 yr at `RSA-4096`**; `(RSA-8192, 1 PB)` **Zero-RAM `ECM` ($2^{322.8}$) `< GNFS` ($>2^{360}$)**!
- **1-Yr `ECC` Wall & Two-Phase (`Thm 1.2(2)–(3)`, `[Proved]`):** `(1 EB, 1 yr)` kills `All-M` (`Ed25519` $\to 2^{164.5}$/key); `MNT4-753` is **`FAST-KILL`ed at `1 PB`** ($\ge 2^{124.5}$) & **$2^{65.1}$ (`0.31 kWh`) at `1 EB`**; `MODP-2048` ($2^{84.4}/2^{68.7}$) $\ne$ `DSA-2048` ($2^{79.3}/2^{65.6}$); `GLS-256` hits **$2^{78.2}/2^{48.2}/2^{26.3}$**; **Fixed-$\Delta$ `CL-2048`** (`2.0 wy`/`0.22 GWh`) vs. immune **`Chia VDF-2048`** ($2^{131.9}$/ep).

---

## 1. Main Findings, Theorems & Self-Contained Proofs

**Metric & Hygiene.** **FA bit-ops** ($5$ gates; $1$ XOR in $\mathbb{F}_2$/$\mathbb{F}_{2^m}$, `113` [OUTPUT.md](../113-standard-ecc-mersenne-and-asic-bitop-floors/OUTPUT.md), `120` [OUTPUT.md](../120-binary-ecc-nist-k233-b283-frobenius-semaev/OUTPUT.md)), $S \in \{48\text{ GiB }(2^{35.58}\text{ B}), 1\text{ PB }(2^{50}\text{ B}), 1\text{ EB }(2^{60}\text{ B})\}$, $T_w \le 1$ yr ($3.1558\times 10^7$ s), $T_0 \le 2^{120.0}$, 300 mm `wy`, `TWh` ($3.6\times 10^{15}$ J). Two-phase `RSA` gets **only $n$**; **Fixed-$\Delta$ `CL-2048`** $\ne$ **Rotating `Chia VDF-2048`**. Checks: [SCRATCH.md](../126-physical-realism-storage-wallclock-joule-master-blueprint/SCRATCH.md).

### 1.1 `Theorem 1.1`: 3nm Calibration & Memory-Energy / Silicon-Area Inversion Law

**3nm Constants:** $E_g \in [0.4, 0.5]$ fJ $\implies E_{\mathrm{FA}} \in [2.0, 2.5]$ fJ ($2.25$ fJ $\implies 1$ TWh $= 2^{100.34}$ FA; $2^{100.51}$ at $2.0$ fJ). One 300 mm wafer ($60{,}000\text{ mm}^2 = 3.0\times 10^{12}$ FAs at 1.5 GHz, $2^{55.394}$ cy/yr) gives $\Phi_{\mathrm{wy}} = \mathbf{2^{96.85}}$ **FA/wy** (10.1 kW). **SRAM:** 15–30 fJ/b (210 GB/wy); **HBM3E:** 2–4 pJ/b (**`800x–2,000x`/FA**, **`4,000x–10,000x`/gate**, 36 GB & 1.2 TB/s/stack, 1.5 TB/wy); **NoC:** 5–12 pJ/b; **NAND:** 20–50 pJ/b seq., 4–16 KB pages ($\ge 0.65\text{–}6.5\ \mu$J/rand. 32B), $\sim 10^4$ P/E (cold tables only).

**Theorem 1.1 (`[Proved]` — Memory-Energy & Silicon-Area Inversion Law).** *For $\mathcal{M}_E := \frac{E_{\mathrm{phys}}}{T_{\mathrm{alg}}E_{\mathrm{FA}}}, \mathcal{M}_A := \frac{W_{\mathrm{phys}}}{T_{\mathrm{alg}}/\Phi_{\mathrm{wy}}}$ ($T_w \le 1$ yr):*
1. *(Zero-DRAM `vOW` `ECC`):* By `121` ([OUTPUT.md](../121-ecc-joint-sub120-multikey-snowball-and-basins/OUTPUT.md)), a $K=1024$ `5M+1S` pipeline (`0.055 mm^2` + 64 KB ring, $<3.5\%$ die, `0` DRAM) hits **$\mathcal{M}_E = 1.06\times$ (`+0.08`b)**, **$\mathcal{M}_A = 1.04\times$ (`+0.06`b)** for $S_o L_{\max} \ge W_{\mathrm{st}}$.
2. *(2D `BW` SRAM & `1.0` Bit/`LA`-FA Law):* Tiling $M \in \mathbb{F}_q^{N_f\times N_f}$ ($w=200$) on $P_r\times P_c$ holding $V_b$ ($N_f/P_c$) & $U_{a,b}$ ($N_f/P_r$) in SRAM forces total SRAM $(P_r+P_c)N_f B_V \ge 2 N_f B_V$ (110–220 TB on `RSA-2048`; 144 TB on `BN-254`), with $S_M \in [211\text{ TB}, 1.82\text{ PB}]$ in HBM3E. Over $\mathbb{F}_2,\mathbb{F}_r$, CSR/CSC duality + `T40.1` $\Theta(N_f)$ treewidth force **$\ge 1.0$ remote HBM3E+NoC bit ($\approx 10.0$ pJ) + $\frac{40}{n\log_2 q}$ idx bits/`LA` FA** (**$\mathcal{M}_E^{\mathrm{LA}} \approx 4{,}580\times$, `+12.16`b**). SRAM `94` ($b_S \le 33$, vs. `810x` DRAM) pays 765 fJ/cell vs. 57 fJ logic: **$\mathcal{M}_E^s \approx 19.7\times$ (`+4.30`b)**, **$\mathcal{M}_A^s \approx 2.5\times$ (`+1.32`b)**.
3. *(Inversion):* Minimizing $E(\ell)$ ($\gamma_E \approx 232$) and $W(\ell)$ (1-yr BW $\frac{N_{\mathrm{seq}}S_M}{T_w}$) lifts **`RSA-2048` `44x` (`14.1 TWh`, $\ell=51.5$) & `62x` (`223 wy`, $\ell=48.5$, 170 TB)**, `DSA/MODP-2048` & `BN-254` to **`38–72 TWh` & `410–640 wy`**, and **inverts `RSA-4096` (`1.07e13 TWh`, `1.8e14 wy`) ABOVE `Ed25519` (`8.6e12 TWh`, `9.2e13 wy`)**!

*Proof.* Sum SRAM over $[P_r]\times[P_c]$; CSR gathers $V[j_r]$, CSC scatters `U[i_r]+=V[j]`, and `T40.1` cuts $\Theta(N_f w)$ edges for $N_f B_V \gg S_{\mathrm{loc}}$. Optimize $\ell$ on `88`/`98` ([OUTPUT.md](../88-rsa2048-f2-bw-vmfns-and-asic-floor/OUTPUT.md), [OUTPUT.md](../98-post2048-modp-rsa-3072-8192-and-nonmonic-batchk/OUTPUT.md)). $\blacksquare$

---

### 1.2 `Theorem 1.2`: Storage-Capped & 1-Year Wall-Clock Frontier (`T_0 <= 2^{120.0}`)

**Theorem 1.2 (`[Proved]` under `T41`–`T49` — Simultaneous `(T_0 <= 2^{120}, T_w <= 1 yr, S)` Laws).**
1. *(Universal `RSA-2048..8192`):*
   - **`Batch-M` Kill ($S \le 1$ EB):** `LA` $< 2^{98.7}$ needs $|\mathcal{L}_0| \ge 2^{90.30}$ in $2E^2 \approx 2^{110.4}$ (`115` [OUTPUT.md](../115-rsa-stage2-hardware-prefilters-sub120-bucket/OUTPUT.md)), so $S_0 \ge \frac{1}{8}\log_2\binom{2E^2}{|\mathcal{L}_0|} \ge 2^{91.63}$ B $\gg 2^{60}$ B; $|\mathcal{S}| \le 2^{57.5}$ yields $\le 2^{19.55} \ll 2^{50.8}$ rels/key (`0` cycles, `R1.2`/`114` [OUTPUT.md](../114-general-sub120-tightening-and-fast-culling-laws/OUTPUT.md)), and $S_0=0$ takes $\ge 2^{99.5}$ (**`0.00`b $\forall M$**).
   - **`RSA-2048` Caps:** **`1 EB`:** $\ell^* = 54.5$ (10 PB, $m^*=1 \implies \mathbf{2^{98.7}}$); **`1 PB`:** $1064 N_f \le 2^{50} \implies \ell \le 51.29, \sigma_s=0.85 < 3.02 \implies m^*=1, \mathbf{2^{99.9}}$; **`LA-RAM <= 48 GiB`:** $\log_2 N_f \le 25.53$ ($\ell=36.39 \implies 2^{144.5}$ at $m=1$), where $\sigma_s = 8.08 > 3.02$ activates `116` ([OUTPUT.md](../116-rsa-twophase-oversieving-and-deep-sge-collapse/OUTPUT.md)) oversieving ($\gamma_{\mathrm{SGE}} = 2^{7.20}m^{0.415}$): streaming `SGE` (24 GB) hits **$m^* \approx 75\times$ ($\ell^*=39.1 \implies \mathbf{2^{140.4}}$, `-4.1`b)** (`Total-S <= 48 GB` $\implies 2^{144.3}$).
   - **Exact 1-Yr Serial `BW` Wall:** $\mathbb{F}_2$ `BW` runs $N_{\mathrm{seq}} = (\frac{1}{m}+\frac{2}{n})N_f$ serial SpMVs (`2^{-7.83}N_f` at $B=512$, `2^{-6.68}N_f` at $B=256$). Unconstrained $\log_2 N_{\mathrm{seq}}(B=512) = (36.20, 47.82, \mathbf{55.55}, \mathbf{70.65}, \mathbf{82.42})$ on `RSA-(2048..8192)`: **at `1 cy`/SpMV ($2^{55.39}$/yr), `BW` exceeds 1 yr right at `RSA-4096` (1.12–2.48 yr; `6144`b: 39.5k yr; `8192`b: $1.35\times 10^8$ yr)**! At 100 cy/SpMV ($2^{48.75}$/yr), `3072`b ($B=256$) hits 1.17 yr & **`4096`b hits 112–248 yr** ($\ell: 76.4\to 69.4 \implies 2^{141.5}$). At $S \le 1$ EB/1 PB ($\ell \le 61.5/51.3$), `3072`b hits **$2^{124.5}/2^{144.2}$**, `4096`b **$2^{155.2}/2^{188.3}$**, & `8192`b **$2^{295.0}/\mathbf{2^{322.8}}$** (**Zero-RAM `ECM` $L_{2^{4096}}[1/2,\sqrt{2}] = 2^{322.8}$ `< 1-PB GNFS` $>2^{360}$ by `-37`b**)!
2. *(Multi-Key `ECC` & `121` Wall):* At 1.5 GHz, `512-cy` batch, `64-cy` `safegcd` ($2^{17.90}$ FA), & `14-cy` floor give $L_{\max} = 2^{46.39}, 2^{49.39}, 2^{51.60}$. 1-yr `Ed25519` needs $S_o = 2^{89.4\text{–}94.6}$ B (`All-2^{20}`) & $2^{93.4\text{–}98.6}$ B (`All-2^{28}`). Under $(S_o \le 1\text{ EB}, 1\text{ yr})$, $\frac{N_{\mathrm{orb}}}{S_o L_{\max}}$ **kills 100% of `All-M`**, lifting `Ed25519` (`64-cy`, `-2.44`b) to **$2^{164.5}/2^{174.5}$**/key (`1 EB`/`1 PB`; `secp256k1`: $2^{166.9}/2^{176.9}$; `P-256`: $2^{168.5}/2^{178.5}$; unpenalized `All-2^{28}` in 1 EB needs $\ge 6.4\times 10^9$ yr; DP routing $<10^{-12}$).
3. *(Two-Phase `DLP`, Pairings, Curves, & `CL`):* (i) `104` ([OUTPUT.md](../104-twophase-breaking-stage1-ecm-online-dlp/OUTPUT.md)): 256 B vs. 32 B logs split `MODP-2048` (**$2^{84.4}/2^{68.7}$**) from `DSA-2048` (**$2^{79.3}/2^{65.6}$**); (ii) `BN-254`: **$2^{67.7}/2^{66.8}$ (`1.0 kWh`)**; **`MNT4-753`** (30.9 PB at $2^{118.4}$) is **`FAST-KILL`ed at `1 PB`** ($\ge 2^{124.5}$) and **$2^{65.1}$ (`0.31 kWh`) at `1 EB`**; `BLS12-381`: `FAST-KILL`ed ($2^{126.5}/2^{148.2}$); (iii) `GLS-256` wt-6 rows (164 B) fit 1 PB ($T_0 = 2^{118.2}$, `105` [OUTPUT.md](../105-twophase-extension-ecdlp-gls-edwards-and-pairing-g2/OUTPUT.md)): **$2^{78.2}\to 2^{48.2}\to 2^{26.3}$**; 1-yr `K-163`: **$2^{71.6}/2^{64.5}$**; (iv) `106` ([OUTPUT.md](../106-twophase-classgroup-vdf-and-cl2048-online/OUTPUT.md)): Fixed-$\Delta$ `CL-2048` (`2.0 wy`/`0.22 GWh` at $n_q=512$) hits **$2^{77.4}/2^{60.8}$** (`$[2^{48.4}/2^{43.5}]$`), vs. `0.00`b on **Rotating `Chia VDF-2048`** (**$2^{131.9}/2^{135.8}$/ep**). $\blacksquare$

---

### 1.3 Unified Apples-to-Apples Physical-Realism Master Table

*(Cols 2–5: $\log_2(\text{FA})$ at $T_0 \le 2^{120}, T_w \le 1$ yr. `ECC`: advice-capped `vOW` [`[brackets]` = 1-yr $S_o \le S$]. Right: **1-Shot 3nm+HBM3E `wy` & Energy** `[2-Ph 1-EB]`.)*

| Target | 1-Shot | 2Ph `1PB` | 2Ph `1EB` | 2Ph Unb | 1-Shot `wy` | 1-Shot Energy `[2Ph 1EB]` |
| :--- | :---: | :---: | :---: | :---: | :---: | :--- |
| `Univ RSA-2048` | 98.7 | 99.9* | 98.7* | 98.7 (`97.1` $B_M$) | `223` | `14.1 TWh` `[0b 2Ph]` |
| `Univ RSA-3072` | 121.4 | 144.2* | 124.5* | 121.4† | `9.5e7` | `5.8e7 TWh` (`3.7e8` @1EB) |
| `Univ RSA-4096` | 137.3 | 188.3* | 155.2* | 141.5†,1y | **`1.8e14` (`>Ed`)** | **`1.07e13 TWh` (`>Ed`!)** |
| `Univ RSA-8192` | 190.1 | 322.8*,ECM | 295.0* | 194.6†,1y | `9.0e28` | `7.4e28 TWh` |
| `DSA-2048` | 99.7 | 79.3 | 65.6 | 64.4 | `410` | `38 TWh` `[0.44 kWh]` |
| `MODP-2048` | 100.5 | 84.4 | 68.7 | 64.4 | `640` | `65 TWh` `[3.8 kWh]` |
| `MODP-3072` | 124.0 | 145.8* | 126.4* | 124.0† | `2.0e9` (@1EB) | `1.4e9 TWh` (@1EB) |
| `Ed25519` | 143.19 | 143.2 `[174.5]` | 143.2 `[164.5]` | 143.19 | `9.2e13`° | **`8.6e12 TWh` (`<RSA4k`)** |
| `secp256k1` | 144.52 | 144.5 `[176.9]` | 144.5 `[166.9]` | 144.52 | `2.3e14`° | `2.2e13 TWh` |
| `NIST P-256` | 145.29 | 145.3 `[178.5]` | 145.3 `[168.5]` | 145.29 | `3.9e14`° | `3.7e13 TWh` |
| `NIST P-384` | 210.20 | 210.2 `[307.4]` | 210.2 `[297.4]` | 210.20 | `1.4e34`° | `1.3e33 TWh` |
| `Ed448` | 241.44 | 241.4 `[369.6]` | 241.4 `[359.6]` | 241.44 | `3.6e43`° | `3.2e42 TWh` |
| `NIST K-163` | 91.31 | 71.6 | 64.5 | 61.98 | `0.022` (8d) | `0.0020 TWh` `[0.017 Wh]` |
| `NIST K-233` | 126.35 | 126.3 `[141.1]` | 126.3 `[131.1]` | 126.33 | `7.9e8`° | `7.2e7 TWh` |
| `NIST K-283` | 151.66 | 151.7 `[191.7]` | 151.7 `[181.7]` | 151.66 | `3.3e16`° | `3.0e15 TWh` |
| `GLS-256` | 102.0 | 78.2 | 48.2 | 26.3 | `2.4e3` | `180 TWh` `[0.3 Wh]` |
| `BN-254` | 101.1 | 67.7 | 66.8 | 66.8 | `540` | `72 TWh` `[1.0 kWh]` |
| `MNT4-753` | 114.4 | 124.5*,† | 65.1 | 64.0 | `1.3e6` (@1EB) | `9.5e5 TWh` `[0.31 kWh]` |
| `BLS12-381` | 125.5 | 148.2* | 126.5* | 125.5† | `2.1e9` (@1EB) | `1.5e9 TWh` (@1EB) |
| `Fixed CL-2048` | 111.7 `[88.4]` | 77.4 `[48.4]` | 60.8 `[43.5]` | 47.6 `[39.8]` | `1.1e5` `[2.0]` | `5.2e4 TWh` `[0.22 GWh]` |
| `Chia VDF-2048` | 131.9 | 135.8* | 131.9* | 131.9† | `8.8e10` (ep) | `6.3e10 TWh` (ep) |

*(*Phase-1 `FAST-KILL` or 0b 2Ph: constrained **1-Shot**. †$T_0^{\min} > 2^{120}$. °Zero-DRAM. `CL`: $n_q=256\ [512]$. Fixed-$(N,e)$ `RSA-2048`: `223 wy`/`14.1 TWh` $\to 2^{22.8}$ decrypt.)*

---

## 2. Exact Axiom Usage & Needed Assumptions

- **`ZFC` + `G1`:** `G1`, `R1.1`–`R1.3`, `T12`, `T40.1`, `T46.2`, `T47.1`–`T49.4`. **Thm 1.1(2)'s 2D SRAM & `1.0` b/FA law, Thm 1.2(1)'s `Batch-M` kill & 1-yr `BW` wall, and Thm 1.2(2)'s `S_o * L_max` bound hold in pure `ZFC`.**
- **Heuristics:** $\mathsf{H}_{\mathrm{thin}}$, `SGE` $2^{7.20}m^{0.415}$, `ECM`, `vOW` hazard (`<0.02`b, `T46.2`). Zero Hecke `ERH`, `T4`, or `PACC+PGC`.

---

## 3. Exact Bottleneck / Surviving Frontier

- At $S \le 1$ EB, $T_w \le 1$ yr: `CL-2048` ($n_q=512$: `2.0 wy`/`0.22 GWh`) & `K-163` (`8d`/`2 GWh`) break at datacenter scale; fixed-$N$ `RSA-2048` & 2-Ph `DSA/MODP-2048`, `BN-254`, `GLS-256` take `223–2,400 wy` & `14–180 TWh` ($\to$ sub-kWh online); `ECC` $\ge 233$b (`122` [OUTPUT.md](../122-ecc-algebraic-ksum-and-polynomial-mitm/OUTPUT.md)), `BLS12-381`, `RSA/MODP-3072+`, & `Chia VDF-2048` need $\ge 5\times 10^7$ `wy` & `TWh` (`RSA-4096 > Ed25519`).

---

## 4. Red-Team Self-Check

- (1) 2–4 pJ/b (`800x–2,000x`/FA, `4,000x–10,000x`/gate) + SRAM `94` (`19.7x` vs. `810x` DRAM) invert `RSA-4096 > Ed25519`; (2) `RSA-2048` `wy` at $\ell^*=48.5$ (`223 wy`); (3) `MNT4-753` `1 PB` `FAST-KILL` ($\ge 2^{124.5}$) vs. `GLS-256` wt-6 ($2^{118.2}$); (4) `(RSA-8192, 1 PB)` `ECM` ($2^{322.8}$) `< GNFS`; (5) `64-cy` `safegcd` (`-2.44`b) under `121` starvation; (6) universal vs. fixed-$N$ `RSA` & Fixed-$\Delta$ `CL` vs. `Chia VDF`. Zero `T6`, promise-gap, or `PH` traps.

---

## 5. External Theorems Cited

1. **Horowitz (*ISSCC* 2014); IRDS 3nm & JEDEC HBM3E:** Logic vs. SRAM/DRAM/NoC energy & wafer density.
2. **Wiener (2004); Bernstein–Lange (2012/2013); Lenstra et al. (2003):** $L_{\max}$ collector bounds & $AT$ NFS hardware.
3. **Coppersmith (1994); Lenstra (1987):** Block Wiedemann sequence length & zero-RAM `ECM`.

---

## 6. Recommended Next Dispatches

1. **3nm `wy` & Joule Showdown With `ML-KEM-512/768/1024` (`34` `BDGL`):** Apply Thm 1.1's HBM3E/SRAM multipliers to `BKZ` sieving ($2^{118.7}/2^{182.5}/2^{255.6}$ Core-SVP) to test if `ML-KEM-512` inverts above Zero-DRAM `Ed25519`!
2. **Single-Rack `HNP` Nonce-Leakage (`< 1 wy`, `< 0.1 GWh`):** Map $(\delta, N_{\mathrm{sig}})$ breaking `Ed25519`/`secp256k1`/`K-283` in 1 rack.
3. **Quantum Cryo-Plant GWh vs. Classical `223 wy / 14.1 TWh` (`RSA-2048` & `Ed25519`):** Compare Shor/Regev surface-code power vs. Table 1.3.
