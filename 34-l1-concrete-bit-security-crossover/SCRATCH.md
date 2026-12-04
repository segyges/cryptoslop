# Scratch Calculations — Branch 34: Concrete Classical vs. `L1` Crossover

## 1. Constants & ML-KEM Verification
- $2\pi e = 2 \times 3.14159265 \times 2.71828183 = 17.079468$
- $\log_2(2\pi e) = 4.09419$
- $\log_2(\pi) = 1.65150$
- $c_{\mathrm{cl}} = \frac{1}{2}\log_2(3/2) = 0.292481$ (BDGL Core-SVP)
- $c_{\mathrm{q}} = \frac{1}{2}\log_2(13/9) = 0.26529$ (Grover Core-SVP)
- $q = 3329 \implies \log_2(3329) = 11.70087$ (check: $2^{11} = 2048$, $3329/2048 = 1.62549$, $\ln(1.62549) = 0.48581$, $/0.693147 = 0.70087$. Exact!)

### ML-KEM Primal uSVP Block Sizes (Exact GSA)
Formula: $(d^* - 2\beta + 1)\log_2\delta_\beta \le \frac{d^* - N - 1}{d^*}\log_2 q - \log_2(\sigma\sqrt{\beta})$,
where $d^* = \min(2N+1, \sqrt{(N+1)\log_2 q / \log_2\delta_\beta})$.
- ML-KEM-512 ($n=256, k=2, N=512, \sigma=\sqrt{3/2}, \log_2\sigma=0.2925$):
  $\beta = 406$, $d^* = 1025$, $0.29248 \times 406 = 118.75$ bits (classical), $0.26529 \times 406 = 107.71$ bits (Grover).
- ML-KEM-768 ($n=256, k=3, N=768, \sigma=1$):
  $\beta = 624$, $d^* = 1467$, $0.29248 \times 624 = 182.51$ bits (classical), $0.26529 \times 624 = 165.54$ bits (Grover).
- ML-KEM-1024 ($n=256, k=4, N=1024, \sigma=1$):
  $\beta = 874$, $d^* = 1918$, $0.29248 \times 874 = 255.63$ bits (classical), $0.26529 \times 874 = 231.86$ bits (Grover).

### `L1` Exponent $(k^4 + k^2\log_2 n)^2$ at $n = 256$ ($\log_2 n = 8$)
- $k=2$: $(16 + 32)^2 = 48^2 = 2{,}304$.
  $C_{\mathrm{L1}}^{\mathrm{crit}}(\text{cl}) = 118.75 / 2304 = 0.05154$.
  $C_{\mathrm{L1}}^{\mathrm{crit}}(\text{Grover}) = 107.71 / 2304 = 0.04675$.
- $k=3$: $(81 + 72)^2 = 153^2 = 23{,}409$.
  $C_{\mathrm{L1}}^{\mathrm{crit}}(\text{cl}) = 182.51 / 23409 = 0.007797$.
  $C_{\mathrm{L1}}^{\mathrm{crit}}(\text{Grover}) = 165.54 / 23409 = 0.007072$.
- $k=4$: $(256 + 128)^2 = 384^2 = 147{,}456$.
  $C_{\mathrm{L1}}^{\mathrm{crit}}(\text{cl}) = 255.63 / 147456 = 0.001734$.
  $C_{\mathrm{L1}}^{\mathrm{crit}}(\text{Grover}) = 231.86 / 147456 = 0.001572$.

---

## 2. Solving $n^* = A (k^2 + \log_2 n^*)^2$ for Module-LWE ($q = n^2$, $C=2$, $\sigma=1$)
Asymptotic slope: $\alpha_{\mathrm{LWE}}(2, 0) = \frac{4}{(2.5)^2} = 0.64$.
$\kappa = c_{\mathrm{cl}} \cdot 0.64 = 0.292481 \times 0.64 = 0.18719$.
(Also check $C = 1.5$ ML-KEM scaling: $\alpha = 0.75$, $\kappa_{1.5} = 0.292481 \times 0.75 = 0.21936$. Ratio $0.21936 / 0.18719 = 1.1719$.)

Let's solve $n^* = A (k^2 + \log_2 n^*)^2$ where $A = \frac{C_{\mathrm{L1}} k^3}{\kappa}$ with $\kappa = 0.1872$:

### Case $k = 2$ ($k^2 = 4$, $k^3 = 8$, $k^3/\kappa = 8 / 0.1872 = 42.74$)
1. **$C_{\mathrm{L1}} = 0.01$:** $A = 0.4274$.
   Try $\log_2 n = 6$ ($n=64$): $0.4274 \times (4 + 6)^2 = 42.74 < 64$.
   Try $\log_2 n = 5.5$ ($n=45.25$): $0.4274 \times (9.5)^2 = 0.4274 \times 90.25 = 38.57 < 45.25$.
   Try $\log_2 n = 5.1$ ($n=34.3$): $0.4274 \times (9.1)^2 = 0.4274 \times 82.81 = 35.39 > 34.3$.
   Try $\log_2 n = 5.18$ ($n=36.25$): $0.4274 \times (9.18)^2 = 0.4274 \times 84.27 = 36.02 \approx 36.25$.
   So $n^* \approx 36$ (next power of 2: $n^* = 64$; note at $n=256$ `L1` already wins at $C_{\mathrm{L1}} = 0.01$!).

2. **$C_{\mathrm{L1}} = 0.1$:** $A = 4.274$.
   Try $\log_2 n = 10$ ($n = 1024$): $4.274 \times (4 + 10)^2 = 4.274 \times 196 = 837.7 < 1024$.
   Try $\log_2 n = 9.5$ ($n = 724.1$): $4.274 \times (13.5)^2 = 4.274 \times 182.25 = 778.9 > 724.1$.
   Try $\log_2 n = 9.66$ ($n = 809$): $4.274 \times (13.66)^2 = 4.274 \times 186.6 = 797.5$.
   Try $\log_2 n = 9.63$ ($n = 792.3$): $4.274 \times (13.63)^2 = 4.274 \times 185.8 = 794.0 \approx 792.3$.
   So $n^* \approx \mathbf{795}$ (next power of 2: **$n^* = 1{,}024$**)!
   Check finite-$n$ $\alpha$ at $n = 1024$ ($\log_2 n = 10, \log_2 q = 20, N = 2048$):
   $\beta \approx 0.64 \times 2048 = 1311$; $\log_2\beta = 10.36$; $r = (10.36 - 4.09)/10 = 0.627$, $s = 5.18/10 = 0.518$.
   $\alpha_{\mathrm{fin}} = \frac{2 \times 2 \times 0.627}{(2 + 0.627 - 0.518)^2} = \frac{2.508}{(2.109)^2} = \frac{2.508}{4.448} = 0.564$!
   WAIT A SECOND! That finite-$n$ correction is super important! Because $r = 0.627 < 1$, finite-$n$ $\alpha$ at $n=1024$ is $0.564$ (smaller than $0.64$ by ~12%), so $\beta_{\mathrm{fin}} \approx 1155$, $0.2925 \times 1155 = 338$ bits, while `L1` at $n=1024$ has $0.1 \times (16 + 40)^2 = 0.1 \times 3136 = 313.6$ bits!
   So `L1` crosses at $n^* \approx 910$ (still next power of 2: $n^* = 1024$)!

3. **$C_{\mathrm{L1}} = 1.0$:** $A = 42.74$.
   Try $\log_2 n = 14$ ($n = 16{,}384$): $42.74 \times (4 + 14)^2 = 42.74 \times 324 = 13{,}848 < 16{,}384$.
   Try $\log_2 n = 13.7$ ($n = 13{,}308$): $42.74 \times (17.7)^2 = 42.74 \times 313.3 = 13{,}390 \approx 13{,}308$.
   So asymptotic $n^* \approx \mathbf{13{,}400}$ (next power of 2: **$n^* = 16{,}384 = 2^{14}$**)!
   Check finite-$n$ $\alpha$ at $n = 16{,}384$ ($\log_2 n = 14, N = 32{,}768$):
   $\beta \approx 20{,}000$, $\log_2\beta \approx 14.29$, $r = (14.29 - 4.09)/14 = 0.728$, $s = 7.14/14 = 0.510$.
   $\alpha_{\mathrm{fin}} = \frac{4 \times 0.728}{(2 + 0.728 - 0.510)^2} = \frac{2.912}{(2.218)^2} = \frac{2.912}{4.920} = 0.592$.
   Then $\kappa_{\mathrm{fin}} = 0.2925 \times 0.592 = 0.1731$, so $n^*_{\mathrm{fin}} \approx 13400 \times \frac{0.1872}{0.1731} \approx \mathbf{14{,}500}$ (still $n^* = 2^{14} = 16{,}384$)!
   Check at $n = 16384$: `L1` $= (16 + 56)^2 = 72^2 = 5{,}184$ bits; classical Core-SVP $= 0.1731 \times 32768 = 5{,}672$ bits! `L1` wins at $n = 2^{14}$, loses at $n = 2^{13} = 8192$ (`L1` $= 68^2 = 4624$ vs cl $\approx 2750$)!

---

### Case $k = 3$ ($k^2 = 9$, $k^3 = 27$, $k^3/\kappa = 27 / 0.1872 = 144.23$)
1. **$C_{\mathrm{L1}} = 0.01$:** $A = 1.4423$.
   Try $\log_2 n = 9$ ($n = 512$): $1.4423 \times (9 + 9)^2 = 1.4423 \times 324 = 467.3 < 512$.
   Try $\log_2 n = 8.8$ ($n = 445.7$): $1.4423 \times (17.8)^2 = 1.4423 \times 316.84 = 457.0 > 445.7$.
   Try $\log_2 n = 8.85$ ($n = 461.4$): $1.4423 \times (17.85)^2 = 1.4423 \times 318.6 = 459.5 \approx 461.4$.
   Asymptotic $n^* \approx 460$.
   Check finite-$n$ at $n = 512$ ($\log_2 n = 9, N = 1536$):
   $\beta \approx 900$, $\log_2\beta \approx 9.81$, $r = (9.81-4.09)/9 = 0.636$, $s = 4.91/9 = 0.545$.
   $\alpha_{\mathrm{fin}} = \frac{4 \times 0.636}{(2 + 0.636 - 0.545)^2} = \frac{2.544}{(2.091)^2} = \frac{2.544}{4.372} = 0.582$.
   Classical Core-SVP at $n=512$: $0.2925 \times 0.582 \times 1536 = 261.5$ bits.
   `L1` at $n=512$: $0.01 \times (81 + 81)^2 = 0.01 \times 162^2 = 262.4$ bits!
   WHOA! Right at $n = 512$, `L1` ($262.4$) and classical ($261.5$) are virtually TIED! So $n^*_{\mathrm{fin}} \approx \mathbf{515}$ (next power of 2: **$n^* = 1{,}024 = 2^{10}$**)!

2. **$C_{\mathrm{L1}} = 0.1$:** $A = 14.423$.
   Try $\log_2 n = 13$ ($n = 8{,}192$): $14.423 \times (9 + 13)^2 = 14.423 \times 484 = 6{,}981 < 8{,}192$.
   Try $\log_2 n = 12.7$ ($n = 6{,}654$): $14.423 \times (21.7)^2 = 14.423 \times 470.9 = 6{,}792 > 6{,}654$.
   Try $\log_2 n = 12.74$ ($n = 6{,}841$): $14.423 \times (21.74)^2 = 14.423 \times 472.6 = 6{,}817 \approx 6{,}841$.
   Asymptotic $n^* \approx 6{,}830$.
   Check finite-$n$ at $n = 8192$ ($\log_2 n = 13, N = 24{,}576$):
   $\beta \approx 14{,}500$, $\log_2\beta \approx 13.82$, $r = (13.82 - 4.09)/13 = 0.748$, $s = 6.91/13 = 0.532$.
   $\alpha_{\mathrm{fin}} = \frac{4 \times 0.748}{(2.216)^2} = \frac{2.992}{4.911} = 0.609$.
   Classical at $n=8192$: $0.2925 \times 0.609 \times 24576 = 4{,}378$ bits.
   `L1` at $n=8192$: $0.1 \times (81 + 117)^2 = 0.1 \times 198^2 = 3{,}920$ bits (`L1` wins at $2^{13} = 8192$!).
   Finite-$n$ $n^* \approx \mathbf{7{,}250}$ (next power of 2: **$n^* = 8{,}192 = 2^{13}$**)!

3. **$C_{\mathrm{L1}} = 1.0$:** $A = 144.23$.
   Try $\log_2 n = 17$ ($n = 131{,}072$): $144.23 \times (9 + 17)^2 = 144.23 \times 676 = 97{,}500 < 131{,}072$.
   Try $\log_2 n = 16.5$ ($n = 92{,}682$): $144.23 \times (25.5)^2 = 144.23 \times 650.25 = 93{,}786 > 92{,}682$.
   Try $\log_2 n = 16.53$ ($n = 94{,}630$): $144.23 \times (25.53)^2 = 144.23 \times 651.8 = 94{,}006$.
   Asymptotic $n^* \approx 94{,}000$.
   Check finite-$n$ at $n = 2^{17} = 131{,}072$ ($\log_2 n = 17, N = 393{,}216$):
   $\log_2\beta \approx 17.9$, $r = (17.9 - 4.09)/17 = 0.812$, $s = 8.95/17 = 0.526$.
   $\alpha_{\mathrm{fin}} = \frac{4 \times 0.812}{(2.286)^2} = \frac{3.248}{5.226} = 0.622$.
   Finite-$n$ $n^* \approx 94000 \times \frac{0.64}{0.622} \approx \mathbf{96{,}700}$ (next power of 2: **$n^* = 131{,}072 = 2^{17}$**)!
   Check at $n = 2^{17}$: `L1` $= (81 + 153)^2 = 234^2 = 54{,}756$ bits; classical $= 0.2925 \times 0.622 \times 393216 = 71{,}539$ bits!

---

### Case $k = 4$ ($k^2 = 16$, $k^3 = 64$, $k^3/\kappa = 64 / 0.1872 = 341.88$)
1. **$C_{\mathrm{L1}} = 0.01$:** $A = 3.4188$.
   Try $\log_2 n = 12$ ($n = 4{,}096$): $3.4188 \times (16 + 12)^2 = 3.4188 \times 784 = 2{,}680 < 4{,}096$.
   Try $\log_2 n = 11.3$ ($n = 2{,}521$): $3.4188 \times (27.3)^2 = 3.4188 \times 745.3 = 2{,}548 \approx 2{,}521$.
   Try $\log_2 n = 11.32$ ($n = 2{,}557$): $3.4188 \times (27.32)^2 = 3.4188 \times 746.4 = 2{,}552 \approx 2{,}557$.
   Asymptotic $n^* \approx 2{,}555$.
   Check finite-$n$ at $n = 2^{12} = 4{,}096$ ($\log_2 n = 12, N = 16{,}384$):
   $\log_2\beta \approx 13.3$, $r = (13.3 - 4.09)/12 = 0.768$, $s = 6.65/12 = 0.554$.
   $\alpha_{\mathrm{fin}} = \frac{4 \times 0.768}{(2.214)^2} = \frac{3.072}{4.902} = 0.627$.
   Finite-$n$ $n^* \approx 2555 \times \frac{0.64}{0.627} \approx \mathbf{2{,}610}$ (next power of 2: **$n^* = 4{,}096 = 2^{12}$**)!
   Check at $n = 2^{11} = 2048$: `L1` $= 0.01 \times (256 + 176)^2 = 0.01 \times 432^2 = 1{,}866$ bits; classical $\approx 0.2925 \times 0.62 \times 8192 = 1{,}485$ bits (`L1` loses!).
   Check at $n = 2^{12} = 4096$: `L1` $= 0.01 \times (256 + 192)^2 = 0.01 \times 448^2 = 2{,}007$ bits; classical $= 0.2925 \times 0.627 \times 16384 = 3{,}005$ bits (`L1` wins!).

2. **$C_{\mathrm{L1}} = 0.1$:** $A = 34.188$.
   Try $\log_2 n = 15$ ($n = 32{,}768$): $34.188 \times (16 + 15)^2 = 34.188 \times 961 = 32{,}855 \approx 32{,}768$!!
   WHOA! Right at $n = 2^{15} = 32{,}768$!
   Check finite-$n$ at $n = 2^{15}$ ($\log_2 n = 15, N = 131{,}072$):
   $\log_2\beta \approx 16.3$, $r = (16.3 - 4.09)/15 = 0.814$, $s = 8.15/15 = 0.543$.
   $\alpha_{\mathrm{fin}} = \frac{4 \times 0.814}{(2.271)^2} = \frac{3.256}{5.157} = 0.631$.
   Finite-$n$ $n^* \approx 32855 \times \frac{0.64}{0.631} \approx \mathbf{33{,}300}$ (next power of 2: **$n^* = 65{,}536 = 2^{16}$**)!
   Check at $n = 2^{15}$: `L1` $= 0.1 \times (256 + 240)^2 = 0.1 \times 496^2 = 24{,}602$ bits; classical $= 0.2925 \times 0.631 \times 131072 = 24{,}192$ bits (`L1` barely loses by 410 bits!).
   Check at $n = 2^{16}$: `L1` $= 0.1 \times (256 + 256)^2 = 0.1 \times 512^2 = 26{,}214$ bits; classical $\approx 48{,}500$ bits (`L1` wins!).

3. **$C_{\mathrm{L1}} = 1.0$:** $A = 341.88$.
   Try $\log_2 n = 19$ ($n = 524{,}288$): $341.88 \times (16 + 19)^2 = 341.88 \times 1225 = 418{,}803 < 524{,}288$.
   Try $\log_2 n = 18.65$ ($n = 411{,}360$): $341.88 \times (34.65)^2 = 341.88 \times 1200.6 = 410{,}470 \approx 411{,}360$.
   Asymptotic $n^* \approx 411{,}000$.
   Check finite-$n$ at $n = 2^{19}$ ($\log_2 n = 19, N = 2{,}097{,}152$):
   $\log_2\beta \approx 20.3$, $r = (20.3 - 4.09)/19 = 0.853$, $s = 10.15/19 = 0.534$.
   $\alpha_{\mathrm{fin}} = \frac{4 \times 0.853}{(2.319)^2} = \frac{3.412}{5.378} = 0.634$.
   Finite-$n$ $n^* \approx 411000 \times \frac{0.64}{0.634} \approx \mathbf{415{,}000}$ (next power of 2: **$n^* = 524{,}288 = 2^{19}$**)!
   Check at $n = 2^{19}$: `L1` $= (256 + 304)^2 = 560^2 = 313{,}600$ bits; classical $= 0.2925 \times 0.634 \times 2{,}097{,}152 = 388{,}900$ bits!

---

## 3. Rank-2 `NTRU` & Hermitian `NTRU` Crossover ($k=2, q = n^2$)
- Standard Rank-2 `NTRU` ($k=2$, secret dim $n$, $\beta \approx 0.64 n$, $\kappa = 0.1872$):
  Equation: $16 C_{\mathrm{L1}} (4 + \log_2 n)^2 = 0.1872\, n \implies n^* = A_{\mathrm{NTRU}} (4 + \log_2 n^*)^2$ with $A_{\mathrm{NTRU}} = 85.47\, C_{\mathrm{L1}}$.
  - $C_{\mathrm{L1}} = 0.01$: $A = 0.8547$. $\log_2 n = 6.5$ ($n=90.5$): $0.8547 \times 110.25 = 94.2$. $\log_2 n = 6.57$ ($n=95.0$): $0.8547 \times 111.7 = 95.5$. So $n^* \approx 96$ (next power of 2: $128$).
  - $C_{\mathrm{L1}} = 0.1$: $A = 8.547$. $\log_2 n = 11$ ($n=2048$): $8.547 \times 225 = 1923$. $\log_2 n = 10.9$ ($n=1911$): $8.547 \times 222 = 1897$. So $n^* \approx 1{,}900$ (next power of 2: $2{,}048 = 2^{11}$).
  - $C_{\mathrm{L1}} = 1.0$: $A = 85.47$. $\log_2 n = 15$ ($n=32768$): $85.47 \times 361 = 30{,}855$. $\log_2 n = 14.9$ ($n=30574$): $85.47 \times 357.2 = 30{,}531$. So $n^* \approx 30{,}600$ (next power of 2: $32{,}768 = 2^{15}$).
- Hermitian Rank-2 `NTRU` ($h \in O_{K^+}$, $\beta \approx 0.32 n$, $A_{\mathrm{Herm}} = 170.94\, C_{\mathrm{L1}}$):
  - $C_{\mathrm{L1}} = 0.01$: $A = 1.709$. $\log_2 n = 7.85$ ($n=231$): $1.709 \times (11.85)^2 = 1.709 \times 140.4 = 240$. $\log_2 n = 7.93$ ($n=244$): $1.709 \times 142.3 = 243$. So $n^* \approx 244$ (next power of 2: $256 = 2^8$).
  - $C_{\mathrm{L1}} = 0.1$: $A = 17.09$. $\log_2 n = 12.1$ ($n=4400$): $17.09 \times (16.1)^2 = 17.09 \times 259.2 = 4430$. So $n^* \approx 4{,}440$ (next power of 2: $8{,}192 = 2^{13}$).
  - $C_{\mathrm{L1}} = 1.0$: $A = 170.9$. $\log_2 n = 16.1$ ($n=70200$): $170.9 \times (20.1)^2 = 170.9 \times 404 = 69{,}044$. $\log_2 n = 16.07$ ($n=68800$): $170.9 \times 402.8 = 68{,}840$. So $n^* \approx 68{,}900$ (next power of 2: $131{,}072 = 2^{17}$).

## 4. Check vs. `BPSUBEXP` (`23` Thm 2)
At `L1`'s $O(kn)$ approximation, `23` Thm 2 gives `BPSUBEXP` ($2^{O(n/\log^c n)}$) only for quasi-poly approx $2^{O(k\log^{c+1} n)}$, NOT $O(kn)$. At `L1`'s exact $O(kn)$ approx factor, classical BKZ/Slide-$\beta$ requires $\beta = \Theta(kn)$ (exponential $2^{\Theta(kn)}$). If we compare `L1` against `BPSUBEXP` at $2^{c' n / \log_2 n}$ (for quasi-poly approx): $C_{\mathrm{L1}} k^4 (k^2 + \log_2 n)^2 = c' n / \log_2 n \implies n^* \approx \frac{C_{\mathrm{L1}} k^4}{c'} (k^2 + \log_2 n^*)^2 \log_2 n^*$, which pushes $n^*$ up by ANOTHER factor of $\log_2 n^* \approx 15\text{–}25\times$!
