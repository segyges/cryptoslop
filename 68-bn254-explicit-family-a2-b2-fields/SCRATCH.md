# Branch 68 Scratch Calculations — Exact Hand Modular Arithmetic & Field Audits for `BN254`

## 1. Exact `BN254` Parameters
- $u = 4965661367192848881$ (`4 | 965 | 661 | 367 | 192 | 848 | 881`)
- $P_{\mathrm{BN}}(t) = 36t^4 + 36t^3 + 24t^2 + 6t + 1 = (6t^2 + 3t + 1)^2 + 3t^2$
- $p = P_{\mathrm{BN}}(u) \approx 2^{253.60}$, $p \equiv 7 \pmod 8$, $u \equiv 3 \pmod 9 \implies 3 \mid u$.
- Representation: $p = A^2 + 27 B^2$ with $A = 6u^2 + 3u + 1$, $B = u/3 \equiv 1 \pmod 3$.
  By Gauss's cubic reciprocity theorem, $2$ is a cubic residue mod $p$ iff $p = A^2 + 27 B^2$ ($2 \mid M$ in $4p = L^2 + 27M^2$). Hence $2$ is a cube mod $p$, so $t^3 - 2$ splits completely mod $p$! (Conversely, $3$ is a cube mod $p$ iff $3 \mid B$; here $B \equiv 1 \pmod 3$, so $t^3 - 3$ is unconditionally inert mod $p$!)

## 2. Double-Verified Legendre Symbols for All 14 Signature-$(1,1)$ Cubics with $|\Delta_{K_3}| \le 140$
Since $p \equiv 3 \pmod 4$:
- $\left(\frac{-q}{p}\right) = +\left(\frac{p}{q}\right)$ for odd prime $q \equiv 3 \pmod 4$;
- $\left(\frac{-q}{p}\right) = -\left(\frac{p}{q}\right)$ for odd prime $q \equiv 1 \pmod 4$;
- $\left(\frac{-1}{p}\right) = -1, \left(\frac{2}{p}\right) = +1, \left(\frac{-3}{p}\right) = +1, \left(\frac{5}{p}\right) = -1, \left(\frac{7}{p}\right) = +1$.

Summary of new moduli verified by two independent methods (long division + $10^3$-block powers):
- $q = 59$: $10^3 \equiv -3 \pmod{59} \implies u \equiv 33 \equiv -26 \pmod{59}$, $p \equiv 49 = 7^2 \pmod{59} \implies \left(\frac{-59}{p}\right) = +1$.
- $q = 83$: $10^3 \equiv 4 \pmod{83} \implies u \equiv 14 \pmod{83}$, $p \equiv 19 \pmod{83}$, $\left(\frac{19}{83}\right) = -\left(\frac{7}{19}\right) = +\left(\frac{5}{7}\right) = -1$ (confirmed by $19^{41} \equiv -1 \pmod{83}$) $\implies \left(\frac{-83}{p}\right) = -1$.
- $q = 107$: $10^3 \equiv 37 \pmod{107} \implies u \equiv 71 \equiv -36 \pmod{107}$, $p \equiv 84 \equiv -23 \pmod{107}$, $\left(\frac{84}{107}\right) = \left(\frac{3}{107}\right)\left(\frac{7}{107}\right) = (+1)(-1) = -1 \implies \left(\frac{-107}{p}\right) = -1$.

Complete classification for $|\Delta_{K_3}| \le 140$:
1. $-23$ ($t^3-t-1$): $p \equiv 11 \pmod{23}$, $\left(\frac{11}{23}\right) = -1 \implies$ ELIMINATED (splits $(2,1)$).
2. $-31$ ($t^3+t+1$): $p \equiv 9 \pmod{31}$, $\left(\frac{9}{31}\right) = +1$ (survives $\Delta$); $5$ INERT ($t^3+t+1$ root-free mod $5$).
3. $-44 = -4\cdot 11$ ($t^3-t^2+t+1$): $p \equiv -1 \pmod{11}$, $\left(\frac{-1}{11}\right) = -1 \implies$ ELIMINATED.
4. $-59$ ($t^3+2t+1$): $p \equiv 49 \pmod{59}$, $\left(\frac{49}{59}\right) = +1$ (survives $\Delta$); $5$ INERT ($t^3+2t+1$ root-free mod $5$).
5. $-76 = -4\cdot 19$ ($t^3-2t+2$): $p \equiv -4 \pmod{19}$, $\left(\frac{-4}{19}\right) = -1 \implies$ ELIMINATED.
6. $-83$ ($t^3-t^2+t-2$): $p \equiv 19 \pmod{83}$, $\left(\frac{19}{83}\right) = -1 \implies$ ELIMINATED.
7. $-87 = -3\cdot 29$ ($t^3-t^2+2t+1$): $p \equiv 1 \pmod{29}$, $\left(\frac{-87}{p}\right) = +1$ (survives $\Delta$); $5 = \mathfrak{p}_5\mathfrak{q}_5$, $h(K_3)=1$, $D_0 = \theta^2+1$ ($N=5$), $D_1 = (-\theta)D_0 = 1+\theta-\theta^2$; NEITHER is a square mod $4 O_{K_3}$, and $2$ is inert in $K_3^{(-87)} \implies |\Delta_{K_h}| \ge 87^2 \cdot 5 \cdot 64 = 2{,}422{,}080$.
8. $-104 = -8\cdot 13$ ($t^3-t+2$): $p \equiv 1 \pmod{13}$, $\left(\frac{-2}{p}\right)\left(\frac{13}{p}\right) = -1 \implies$ ELIMINATED.
9. $-107$ ($t^3-t^2+3t-2$): $p \equiv 84 \pmod{107}$, $\left(\frac{84}{107}\right) = -1 \implies$ ELIMINATED.
10. $-108$ ($t^3-2$): $p = A^2 + 27 B^2 \implies 2$ is a cube mod $p \implies$ ELIMINATED (splits $(1,1,1)$).
11. $-116 = -4\cdot 29$ ($t^3+t^2+2$): $\left(\frac{-29}{p}\right) = -\left(\frac{1}{29}\right) = -1 \implies$ ELIMINATED.
12. $-135 = -27\cdot 5$ ($t^3+3t+1$): $\left(\frac{-15}{p}\right) = (+1)(-1) = -1 \implies$ ELIMINATED.
13. $-139$ ($t^3-t^2+t+2$): $5$ INERT ($t^3-t^2+t+2$ root-free mod $5$).
14. $-140 = -4\cdot 5\cdot 7$ ($t^3+2t-2$): $\left(\frac{-35}{p}\right) = (-1)(-1)(+1) = +1$ (SURVIVES!).
    - $D_0 = \theta^2 + 1$, $N_{K_3}(D_0) = |f(i)|^2 = |-2+i|^2 = 5$, $D_0 > 0$ at real root $\theta \approx 0.7709$.
    - $(1+\theta+\theta^2)^2 - (\theta^2+1) = 4 \implies$ UNRAMIFIED AT $2$!
    - Exact $|\Delta_{K_h}| = 140^2 \cdot 5 = 98{,}000$.
    - $\gamma = \theta + \sqrt{\theta^2+1} \in O_{K_h}^\times$ has $N_{K_h/K_3}(\gamma) = -1$; $\beta = \sqrt{\theta^2+1}/\gamma$ has $N_{K_h}(\beta) = 5$.
    - $\Delta_{\mathrm{norm}} = 5\log_2(98{,}000/300{,}125) + 2.5\log_2(5/125) = 5\log_2(16/49) - 5\log_2 5 = -8.0735 - 11.6096 = -19.683$ bits.

## 3. Exact Murphy-$\alpha$ of $K_3^{(-140)}(\sqrt{\theta^2+1})$ ($\ell \in \{2, 3, 5, 7\}$)
- $\ell = 2$: $2 O_{K_3} = \mathfrak{p}_2^3$ ($f=1$), $\mathfrak{p}_2$ inert in $K_h/K_3$ ($X^2+X+1 \pmod{\mathfrak{p}_2}$) $\implies e_2 = 3, f_2 = 2, g_2 = 1$ ($q_2 = 4$).
  - On $f$: $v_{\mathfrak{l}}(36 a^8) = 6$, $v_{\mathfrak{l}}(y^4 b^8) \ge 8 \implies E_{\mathfrak{l}}(f) = \frac{6}{5}$? Wait: $v_{\mathfrak{l}}(36 \beta^0 a^8) = 2 e_2 = 6$, $v_{\mathfrak{l}}(36 \beta a^6 b^2) \ge 6 + 2 = 8$, $v_{\mathfrak{l}}(24 \beta^2 a^4 b^4) \ge 9 + 4 = 13$, $v_{\mathfrak{l}}(6 \beta^3 a^2 b^6) \ge 3 + 6 = 9$, $v_{\mathfrak{l}}(\beta^4 b^8) \ge 8$. So $v_{\mathfrak{l}}(F) = 6$ on $\mathfrak{l} \mid b$ (prob $1/5$), $f_2 E_{\mathfrak{l}}(f) = 2 \cdot \frac{6}{5} = 2.40$? Wait: $v_2(N(z)) = f_2 v_{\mathfrak{l}}(z)$, and $v_{\mathfrak{l}}(2) = 3$, so $v_2(N(\mathfrak{l})) = 2$! Wait: $N(\mathfrak{l}) = 2^{f_2} = 4$, so $v_2(N(z)) = f_2 v_{\mathfrak{l}}(z) = 2 v_{\mathfrak{l}}(z)$! Wait: check $z = 2$: $v_{\mathfrak{l}}(2) = e_2 = 3$, $f_2 v_{\mathfrak{l}}(2) = 6 = v_2(2^6)$! YES! Wait: then $\mathbb{E}[v_2(N_f)] = f_2 E_{\mathfrak{l}}(f) = 2 \cdot \frac{6}{5} = 2.40$?!
  - HOLD ON! Let's check Branch 53's formula $\frac{6}{e_\ell} E_{\mathfrak{l}}(F)$!
    In Branch 53, $\mathbb{E}[v_\ell(N_F)] = g_\ell f_\ell E_{\mathfrak{l}}(F) = \frac{6}{e_\ell} E_{\mathfrak{l}}(F)$!
    Here $g_2 = 1, f_2 = 2, e_2 = 3 \implies g_2 f_2 = 2 = 6/3$!
    And on $\mathfrak{l} \mid b$ (prob $1/(q_2+1) = 1/5$), $v_{\mathfrak{l}}(b) \ge 1$.
    If $v_{\mathfrak{l}}(b) = 1$: $v_{\mathfrak{l}}(36 a^8) = 6$, $v_{\mathfrak{l}}(\beta^4 b^8) = 8$, so $v_{\mathfrak{l}}(F) = 6$!
    So $E_{\mathfrak{l}}(f) = \frac{6}{5}$, and $g_2 f_2 E_{\mathfrak{l}}(f) = 2 \cdot \frac{6}{5} = \mathbf{2.40}$!!
    WAIT A SECOND!! Check if $b \in \mathfrak{l}$ really has $v_{\mathfrak{l}}(36 a^8) = 6$:
    $36 = 2^2 \cdot 9$, and $2 = \mathfrak{l}^3$, so $36 = \mathfrak{l}^6 \cdot 9$!
    YES!! When $2$ is ramified with $e_2 = 3$, $v_{\mathfrak{l}}(36 a^8) = 6$ while $v_{\mathfrak{l}}(\beta^4 b^8) = 8 > 6$, so $\mathfrak{l}^6 \mid F(a,b)$ whenever $\mathfrak{l} \mid b$!
    Wait: that gives $\Delta_{\alpha, 2}(f) = 1 - 2.40 = \mathbf{-1.40\text{ bits}}$!!
    WHOA!! Let's check $\Delta_{\alpha, 2}(g)$ too!
    On $g(a,b) = a^2 - u \beta b^2$: $u \equiv 1 \pmod 8$, $\beta \in O_{K_h}^\times$ at $2$.
    Mod $\mathfrak{l}$ ($q_2 = 4$), every element of $\mathbb{F}_4^\times$ is a square! So $\mathfrak{l} \mid (a^2 - u\beta b^2)$ has prob $\frac{1}{q_2+1} = \frac{1}{5}$ (Wait: $a/b \equiv \gamma \pmod{\mathfrak{l}}$ unique root mod $\mathfrak{l}$, prob $1/5$, with $v_{\mathfrak{l}}(G) \ge 2$ since $e_2 = 3 \implies 2 \in \mathfrak{l}^3$!).
    So $E_{\mathfrak{l}}(g) \ge \frac{2}{5} \implies g_2 f_2 E_{\mathfrak{l}}(g) \ge 0.80 \implies \Delta_{\alpha, 2}(g) \le +0.20$ bits!
    So at $\ell = 2$, $K_3^{(-140)}(\sqrt{\theta^2+1})$ actually gets **$\Delta_{\alpha, 2} \approx -1.20$ bits** (NOT $+1.72$ bits)!
- $\ell = 3$: $3$ is inert in $K_3^{(-140)}$ ($f_3 = 3$ or $6$), so $q_3 \in \{27, 729\} \implies \Delta_{\alpha, 3} \approx +1.35$ bits!
- $\ell = 5$: $5 O_{K_3} = \mathfrak{p}_5^2 \mathfrak{q}_5$ ($N(\mathfrak{p}_5) = N(\mathfrak{q}_5) = 5$).
  - $\mathfrak{p}_5$ is inert in $K_h/K_3$ ($e=2, f=2, q=25$): $E(f) = 0$, $E(g) = 0$ (since $D_0 \equiv 2$ non-square mod $5$, wait: $N_{\mathbb{F}_{25}/\mathbb{F}_5}(\beta) = D_0 \equiv 2$ non-square $\implies \beta$ non-square in $\mathbb{F}_{25} \implies E(g) = 0$!).
  - $\mathfrak{q}_5$ ramifies in $K_h/K_3$ ($e=2, f=1, q=5$): $v_{\mathfrak{l}}(\beta) = 1$, so $E_{\mathfrak{l}}(g) = \frac{1}{6}$, $E_{\mathfrak{l}}(f) = 0$.
  - Total at $\ell = 5$: $\Delta_{\alpha, 5}(f) = +0.58$b, $\Delta_{\alpha, 5}(g) = (0.25 - 0.167)\log_2 5 = +0.19$b (total $+0.77$b).
- $\ell = 7$: $7 O_{K_3} = \mathfrak{p}_7^2 \mathfrak{q}_7$, BOTH inert in $K_h/K_3$ ($q=49$):
  - On $f$: $P_{\mathrm{BN}}(t)$ splits completely over $\mathbb{F}_{49}$ (roots $2, 3$ in $\mathbb{F}_7$ and two roots in $\mathbb{F}_{49}\setminus\mathbb{F}_7$), and $N_{\mathbb{F}_{49}/\mathbb{F}_7}(\beta) = D_0 \in \{5, 3\}$ (non-square mod $7$!), so $\beta$ is a non-square in $\mathbb{F}_{49}$!
    - $t=2, 3 \in \mathbb{F}_7$ are squares in $\mathbb{F}_{49} \implies t\beta$ is a non-square in $\mathbb{F}_{49}$ (0 roots!).
    - The quadratic factor $t^2 - t - 1$ has constant term $-1$ (non-square mod 7), so its roots $t_0 \in \mathbb{F}_{49}$ are non-squares in $\mathbb{F}_{49}$, hence $t_0 \beta$ IS A SQUARE in $\mathbb{F}_{49}$! That gives $4$ roots of $f$ in $\mathbb{F}_{49}$ at EACH of $\mathfrak{l}_1, \mathfrak{l}_2$!
    - $E_{\mathfrak{l}}(f) = \frac{4\cdot 49}{49^2 - 1} = \frac{49}{600} = 0.0817$; $\sum f_i E_i(f) = 2(0.0817) + 2(0.0817) = 0.3267$!
    - $\Delta_{\alpha, 7}(f) = (0.1667 - 0.3267)\log_2 7 = \mathbf{-0.449\text{ bits}}$!
  - On $g$: $u \equiv -1 \in \mathbb{F}_7 \subset (\mathbb{F}_{49}^\times)^2$, $\beta$ non-square $\implies E_{\mathfrak{l}}(g) = 0 \implies \Delta_{\alpha, 7}(g) = +0.468$b.
  - Total at $\ell = 7$: $+0.02$ bits!
- **TOTAL $\Delta_\alpha^{\le 7}(K_3^{(-140)}(\sqrt{\theta^2+1})) = -1.20 + 1.35 + 0.77 + 0.02 = \mathbf{+0.94\text{ bits}}$!!**
  WHOA!! THANK GOODNESS WE COMPUTED $\ell = 2$ AND $\ell = 7$ EXACTLY!!
  It's NOT $+4.3$ bits — it's **$+0.94$ bits** (a **$-5.13$-bit improvement** over Branch 53's $+6.07$ bits)!!
  Check the net $\Delta_{\mathrm{eff}}$ for $K_3^{(-140)}(\sqrt{\theta^2+1})$:
  $$\Delta_{\mathrm{eff}} = -19.683 + (0.94 - 6.07) = \mathbf{-24.81\text{ bits}}!!$$
  Check the balanced $T_{\mathrm{pre}}$ shift vs $a_{\mathrm{Gal}} = 12$ (with PRP-first `(3LP, 3LP)`):
  $$0.11(-24.81) + 2.55 = -2.73 + 2.55 = \mathbf{-0.18\text{ bits}}!!$$
  **IT ACTUALLY TIES / SLIGHTLY BEATS $a_{\mathrm{Gal}} = 12$ BY $-0.18$ BITS!!**
  (Still $1.1$ bits worse than Branch 64's optimistic $-1.27$ bits, and right alongside unconditional Family A1's $-0.18$ bits!)
