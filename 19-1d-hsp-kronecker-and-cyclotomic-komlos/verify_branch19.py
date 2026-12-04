import math
import cmath
import random
from fractions import Fraction

# ==============================================================================
# CHECK 1A: Safe-Prime DLP Strict 1D Period Obstruction (Ray & Nonlinear Maps)
# ==============================================================================
def modexp(base, exp, mod):
    return pow(base, exp, mod)

def exact_period_on_range(seq):
    L = len(seq)
    for r in range(1, L // 2 + 1):
        if all(seq[t + r] == seq[t] for t in range(L - r)):
            return r
    return L

def verify_1a_safe_prime_dlp():
    # Safe prime p = 47 = 2*23 + 1, q = 23, generator g = 5 of Z_47^* (order 46)
    p, q, g = 47, 23, 5
    assert pow(g, 2, p) != 1 and pow(g, q, p) != 1 and pow(g, 2 * q, p) == 1

    # (i) White-box P-simulability of 1D ray periods: for EVERY (u, v) and secret s,
    # exact minimal period of t -> g^(u1 + t*v1) * h^(-(u2 + t*v2)) mod p
    # equals ord_p(g^v1 * h^(-v2)), tested via {1, 2, q, 2q} in 3 modexps!
    for s in [7, 18, 33]:
        h = pow(g, s, p)
        for v1 in range(6):
            for v2 in range(1, 6):
                w = (pow(g, v1, p) * pow(h, -v2, p)) % p
                for cand in (1, 2, q, 2 * q):
                    if pow(w, cand, p) == 1:
                        p_sim_period = cand
                        break
                seq = [(pow(g, 3 + t * v1, p) * pow(h, -(2 + t * v2), p)) % p for t in range(4 * q)]
                emp_period = exact_period_on_range(seq)
                assert p_sim_period == emp_period

    # (ii) Universal nonlinear schedule test: take periodic nonlinear a(t), b(t) with R_0 = 30 (primes 2, 3, 5)
    R0 = 30
    a_sched = [(t * t + 3 * t + 1) % (2 * q) for t in range(R0)]
    b_sched = [(2 * (t ** 3) + 5) % (2 * q) for t in range(R0)]
    periods_by_parity = {0: {}, 1: {}}
    for s in range(2 * q):
        h = pow(g, s, p)
        seq = [(pow(g, a_sched[t % R0], p) * pow(h, b_sched[t % R0], p)) % p for t in range(3 * R0)]
        r_s = exact_period_on_range(seq)
        periods_by_parity[s % 2][r_s] = periods_by_parity[s % 2].get(r_s, 0) + 1
    # Count how many secrets s mod q deviate from the generic period R0 (at most omega(R0)=3 per parity!)
    exceptional_even = sum(cnt for r_val, cnt in periods_by_parity[0].items() if r_val != R0)
    exceptional_odd = sum(cnt for r_val, cnt in periods_by_parity[1].items() if r_val != R0)
    assert exceptional_even <= 3 and exceptional_odd <= 3
    print(f"[Check 1A PASS] Safe-prime p={p} (q={q}): P-simulable ray periods verified; "
          f"nonlinear R0={R0} exceptions=({exceptional_even}, {exceptional_odd}) <= omega(R0)=3.")

# ==============================================================================
# CHECK 1B(i): 1D Kronecker QFT on Safe-Prime DLP (2D -> 1D size B^2)
# ==============================================================================
def fft_pow2(a, invert=False):
    n = len(a)
    if n == 1:
        return list(a)
    even = fft_pow2(a[0::2], invert)
    odd = fft_pow2(a[1::2], invert)
    ang = (2 * math.pi / n) * (1 if invert else -1)
    wlen = complex(math.cos(ang), math.sin(ang))
    w = 1 + 0j
    y = [0j] * n
    for i in range(n // 2):
        u = even[i]
        v = w * odd[i]
        y[i] = u + v
        y[i + n // 2] = u - v
        w *= wlen
    if invert:
        return [x / 2 for x in y]
    return y

def bal_frac(x):
    f = x - math.floor(x)
    return f - 1.0 if f >= 0.5 else f

def verify_1b_dlp_kronecker():
    p, q, g, s_secret = 23, 11, 5, 17  # ord_23(5) = 22 = 2*11, h = 5^17 mod 23
    h = pow(g, s_secret, p)
    B = 128  # 2^7
    N1D = B * B  # 16384 = 2^14 single 1D domain!

    # Fold F_1D(T) = g^(T mod B) * h^(-floor(T / B)) mod p on T in [0, B^2)
    fibers = {}
    for T in range(N1D):
        x0 = T & (B - 1)
        x1 = T >> 7
        val = (pow(g, x0, p) * pow(h, -x1, p)) % p
        fibers.setdefault(val, []).append(T)

    # Pick a typical fiber y0 and run a SINGLE 1D QFT of size B^2 = 16384!
    y0 = fibers[1]
    vec = [0j] * N1D
    amp = 1.0 / math.sqrt(len(y0))
    for T in y0:
        vec[T] = amp
    # QFT_{N1D} (unnormalized fft gives sum_T vec[T] e^{-2pi i Xi T / N1D}; divide by sqrt(N1D))
    F_out = fft_pow2(vec, invert=False)
    probs = [(abs(z) ** 2) / N1D for z in F_out]
    assert abs(sum(probs) - 1.0) < 1e-9

    # Check total probability mass that 1-shot 1D QFT sample Xi recovers s_secret directly!
    good_mass = 0.0
    coprime_recover_mass = 0.0
    order_grp = 2 * q
    for Xi, pr in enumerate(probs):
        # Unfold 1D frequency Xi via (\{Xi / B^2\}, \{Xi / B\})
        th0 = (Xi / (B * B)) % 1.0
        th1 = ((Xi * B) % (B * B)) / (B * B)
        k_hat = round(order_grp * th0) % order_grp
        ks_hat = round(-order_grp * th1) % order_grp
        # Check proximity to dual coset (k / 2q, -k*s / 2q) mod 1
        err0 = abs(bal_frac(th0 - k_hat / order_grp))
        err1 = abs(bal_frac(th1 + (k_hat * s_secret) / order_grp))
        if err0 <= 3.0 / B and err1 <= 3.0 / B:
            good_mass += pr
            if math.gcd(k_hat, order_grp) == 1:
                s_rec = (ks_hat * pow(k_hat, -1, order_grp)) % order_grp
                if s_rec == s_secret:
                    coprime_recover_mass += pr
    assert good_mass > 0.90 and coprime_recover_mass > 0.40

    # Also verify 1D Multi-Scale Quasi-Period unfolding: S_1 = 2q, S_2 = s_secret + B
    S1, S2 = 2 * q, s_secret + B
    agree1 = sum(1 for T in range(N1D) if ((pow(g, (T + S1) & (B - 1), p) * pow(h, -(((T + S1) % N1D) >> 7), p)) % p)
                 == ((pow(g, T & (B - 1), p) * pow(h, -(T >> 7), p)) % p)) / N1D
    agree2 = sum(1 for T in range(N1D) if ((pow(g, (T + S2) & (B - 1), p) * pow(h, -(((T + S2) % N1D) >> 7), p)) % p)
                 == ((pow(g, T & (B - 1), p) * pow(h, -(T >> 7), p)) % p)) / N1D
    assert agree1 >= 1.0 - (2 * q) / B and agree2 >= 1.0 - (s_secret + 1) / B
    print(f"[Check 1B(i) PASS] 1D QFT_{N1D} on folded DLP (p={p}, s={s_secret}): "
          f"dual-peak mass={good_mass:.4f}, 1-shot s={coprime_recover_mass:.4f}, "
          f"1D quasi-period agreement=({agree1:.4f}, {agree2:.4f}).")

# ==============================================================================
# CHECK 1B(ii): 1D Kronecker QFT on Rank-2 Irrational Cubic Unit Lattice Q(2cos(2pi/7))
# ==============================================================================
def lll_reduce(basis_rows, delta=0.75):
    """Simple self-contained floating-point LLL on row vectors for rank <= 6."""
    B = [list(map(float, row)) for row in basis_rows]
    m = len(B)
    def dot(u, v): return sum(x * y for x, y in zip(u, v))
    def gs():
        Bstar = []
        mu = [[0.0] * m for _ in range(m)]
        for i in range(m):
            v = list(B[i])
            for j in range(i):
                denom = dot(Bstar[j], Bstar[j])
                mu[i][j] = dot(B[i], Bstar[j]) / denom if denom > 1e-30 else 0.0
                for c in range(len(v)):
                    v[c] -= mu[i][j] * Bstar[j][c]
            Bstar.append(v)
        return Bstar, mu

    Bstar, mu = gs()
    k = 1
    while k < m:
        for j in range(k - 1, -1, -1):
            if abs(mu[k][j]) > 0.5:
                q = round(mu[k][j])
                for c in range(len(B[k])):
                    B[k][c] -= q * B[j][c]
                Bstar, mu = gs()
        if dot(Bstar[k], Bstar[k]) >= (delta - mu[k][k - 1] ** 2) * dot(Bstar[k - 1], Bstar[k - 1]):
            k += 1
        else:
            B[k], B[k - 1] = B[k - 1], B[k]
            Bstar, mu = gs()
            k = max(k - 1, 1)
    return B

def fft_iter(a):
    n = len(a)
    j = 0
    res = list(a)
    for i in range(1, n):
        bit = n >> 1
        while j & bit:
            j ^= bit
            bit >>= 1
        j ^= bit
        if i < j:
            res[i], res[j] = res[j], res[i]
    length = 2
    while length <= n:
        ang = -2.0 * math.pi / length
        wlen = complex(math.cos(ang), math.sin(ang))
        half = length >> 1
        for i in range(0, n, length):
            w = 1.0 + 0.0j
            for k in range(i, i + half):
                u = res[k]
                v = res[k + half] * w
                res[k] = u + v
                res[k + half] = u - v
                w *= wlen
        length <<= 1
    return res

def verify_1b_cubic_irrational_units():
    # K = Q(2*cos(2*pi/7)), root of x^3 + x^2 - 2x - 1 = 0 (totally real cubic, r = 2)
    r_roots = [2.0 * math.cos(2.0 * math.pi * j / 7.0) for j in (1, 2, 3)]
    b1 = (math.log(abs(r_roots[0])), math.log(abs(r_roots[1])))
    b2 = (math.log(abs(r_roots[1])), math.log(abs(r_roots[2])))
    true_reg = abs(b1[0] * b2[1] - b1[1] * b2[0])
    det_b = b1[0] * b2[1] - b1[1] * b2[0]

    # Scale = 4, B = 512 -> N1D = 262144 (single 1D cyclic QFT of size 2^18!), smooth Klein/Gaussian bump
    scale = 4
    B = 512
    N1D = B * B
    vec = [0j] * N1D
    norm2 = 0.0
    for T in range(N1D):
        x0 = T & (B - 1)
        x1 = T >> 9
        y0, y1 = (x0 - 0.3) / scale, (x1 - 0.7) / scale
        u1 = (y0 * b2[1] - y1 * b2[0]) / det_b
        u2 = (-y0 * b1[1] + y1 * b1[0]) / det_b
        du1, du2 = u1 - round(u1), u2 - round(u2)
        dy0 = (du1 * b1[0] + du2 * b2[0]) * scale
        dy1 = (du1 * b1[1] + du2 * b2[1]) * scale
        w_amp = math.exp(-2.5 * (dy0 * dy0 + dy1 * dy1))
        if w_amp > 1e-5:
            vec[T] = w_amp
            norm2 += w_amp * w_amp
    inv_norm = 1.0 / math.sqrt(norm2)
    for T in range(N1D):
        vec[T] *= inv_norm

    F_out = fft_iter(vec)
    probs = [(abs(z) ** 2) / N1D for z in F_out]

    # Verify >90% of 1D QFT mass sits within 3*scale/B of exact irrational dual lattice Lambda^*
    good_mass = 0.0
    for Xi, pr in enumerate(probs):
        if pr < 1e-9:
            continue
        th0 = bal_frac(Xi / (B * B)) * scale
        th1 = bal_frac(((Xi * B) % (B * B)) / (B * B)) * scale
        c1 = th0 * b1[0] + th1 * b1[1]
        c2 = th0 * b2[0] + th1 * b2[1]
        if abs(c1 - round(c1)) <= 3.0 * scale / B and abs(c2 - round(c2)) <= 3.0 * scale / B:
            good_mass += pr
    assert good_mass > 0.90

    # Sample 8 draws from the 1D QFT distribution and recover R_K via embedded LLL!
    rng = random.Random(77)
    cdf = []
    acc = 0.0
    for pr in probs:
        acc += pr
        cdf.append(acc)
    import bisect
    samples_dual = []
    while len(samples_dual) < 8:
        Xi = bisect.bisect_left(cdf, rng.random())
        th0 = bal_frac(Xi / (B * B)) * scale
        th1 = bal_frac(((Xi * B) % (B * B)) / (B * B)) * scale
        if (abs(th0) > 0.2 or abs(th1) > 0.2) and abs(th0) < 3.5 and abs(th1) < 3.5:
            samples_dual.append((th0, th1))

    L_cnt = len(samples_dual)
    Q_wt = 0.08
    emb_rows = [[samples_dual[i][0], samples_dual[i][1]] + [Q_wt if j == i else 0.0 for j in range(L_cnt)]
                for i in range(L_cnt)]
    red = lll_reduce(emb_rows)
    d_b1, d_b2 = red[L_cnt - 2][:2], red[L_cnt - 1][:2]
    det_dual = abs(d_b1[0] * d_b2[1] - d_b1[1] * d_b2[0])
    rec_reg = 1.0 / det_dual
    rel_err = abs(rec_reg - true_reg) / true_reg
    assert rel_err < 0.015, f"true={true_reg}, rec={rec_reg}, red_tail={[r[:2] for r in red[-3:]]}"
    print(f"[Check 1B(ii) PASS] 1D QFT_{N1D} on rank-2 irrational cubic units Q(2cos(2pi/7)): "
          f"dual-peak mass={good_mass:.4f}, true R_K={true_reg:.6f}, recovered R_K={rec_reg:.6f} (err={rel_err:.3%}).")

# ==============================================================================
# CHECK 2: Cyclotomic Ideal-SVP Rounding: Thm 2A (A_{r2-1} Cosh in P) & Thm 2B (Zero-Sum Lovett-Meka)
# ==============================================================================
def build_w_ell(ell):
    two_n = 1 << ell
    n = 1 << (ell - 1)
    r2 = 1 << (ell - 2)
    h = []
    cur = 1
    for m in range(r2):
        a = cur % two_n
        h.append(2.0 * math.log(2.0 * math.sin(math.pi * a / two_n)))
        cur = (cur * 5) % two_n
    mean_h = sum(h) / r2
    return [x - mean_h for x in h], n, r2

def conv_cyclic(x, w):
    X = fft_pow2(x, False)
    W = fft_pow2(w, False)
    return [z.real for z in fft_pow2([X[i] * W[i] for i in range(len(x))], True)]

def solve_c(t, w):
    T = fft_pow2(t, False)
    W = fft_pow2(w, False)
    C = [0j] + [T[k] / W[k] for k in range(1, len(t))]
    return [z.real for z in fft_pow2(C, True)]

def round_tree_branch15(c, w):
    """Branch 15 binary-tree Hoeffding rounding for baseline comparison."""
    r2 = len(c)
    n = 2 * r2
    L = int(math.log2(r2))
    w_norm = math.sqrt(sum(x * x for x in w))
    lam = 2.0 * math.sqrt(math.log(n)) / (math.sqrt(L) * w_norm)
    x = list(c)
    cur_err = [0.0] * r2
    alive = list(range(r2))
    for _ in range(L):
        next_alive = []
        for p_idx in range(0, len(alive), 2):
            i, k = alive[p_idx], alive[p_idx + 1]
            fi = x[i] - round(x[i]) if abs(x[i] - round(x[i])) < 1e-12 else x[i] - math.floor(x[i])
            fk = x[k] - round(x[k]) if abs(x[k] - round(x[k])) < 1e-12 else x[k] - math.floor(x[k])
            if abs(fi) < 1e-12 and abs(fk) < 1e-12:
                next_alive.append(i)
                continue
            if abs(fi) < 1e-12:
                next_alive.append(k)
                continue
            if abs(fk) < 1e-12:
                next_alive.append(i)
                continue
            d_pos = min(1.0 - fi, fk)
            d_neg = -min(fi, 1.0 - fk)
            best_d, best_pot = d_pos, float("inf")
            for d in (d_pos, d_neg):
                pot = sum(math.cosh(lam * (cur_err[j] + d * (w[(j - i) % r2] - w[(j - k) % r2]))) for j in range(r2))
                if pot < best_pot:
                    best_pot, best_d = pot, d
            x[i] += best_d
            x[k] -= best_d
            for j in range(r2):
                cur_err[j] += best_d * (w[(j - i) % r2] - w[(j - k) % r2])
            if abs(x[i] - round(x[i])) > 1e-9:
                next_alive.append(i)
            else:
                next_alive.append(k)
        alive = next_alive
    Z = [round(v) for v in x]
    assert sum(Z) == 0
    return Z, max(abs(v) for v in conv_cyclic([Z[i] - c[i] for i in range(r2)], w))

def round_A_root_cosh(c, w):
    """Theorem 2A: Deterministic P-time A_{r2-1} Gram-Schmidt cosh rounding."""
    r2 = len(c)
    n = 2 * r2
    alpha = [0.0] * r2
    s = 0.0
    for k in range(1, r2):
        s += c[k - 1]
        alpha[k] = s
    M = [[0.0] * r2 for _ in range(r2)]
    for j in range(r2):
        acc = 0.0
        for k in range(1, r2):
            acc += w[(j - (k - 1)) % r2]
            M[j][k] = acc / k - w[(j - k) % r2]
    rem_var = [[0.0] * r2 for _ in range(r2)]
    for j in range(r2):
        acc = 0.0
        for k in range(1, r2):
            rem_var[j][k] = acc
            acc += M[j][k] ** 2
    w_norm = math.sqrt(sum(x * x for x in w))
    lam = 2.0 * math.sqrt(math.log(n)) / w_norm
    m_int = [0] * r2
    cur_err = [0.0] * r2
    for k in range(r2 - 1, 0, -1):
        m_next = m_int[k + 1] if k + 1 < r2 else 0
        a_next = alpha[k + 1] if k + 1 < r2 else 0.0
        beta_k = alpha[k] + (k / (k + 1)) * (m_next - a_next)
        lo = math.floor(beta_k)
        best_m, best_pot = lo, float("inf")
        for cand in (lo, lo + 1):
            delta = cand - beta_k
            pot = sum(math.cosh(lam * (cur_err[j] + delta * M[j][k])) * math.exp(0.125 * lam * lam * rem_var[j][k])
                      for j in range(r2))
            if pot < best_pot:
                best_pot, best_m = pot, cand
        m_int[k] = best_m
        delta = best_m - beta_k
        for j in range(r2):
            cur_err[j] += delta * M[j][k]
    Z = [m_int[1]] + [m_int[i + 1] - m_int[i] for i in range(1, r2 - 1)] + [-m_int[r2 - 1]]
    assert sum(Z) == 0
    return Z, max(abs(v) for v in conv_cyclic([Z[i] - c[i] for i in range(r2)], w))

def ortho_project(v, basis_orth):
    out = list(v)
    for b, b_norm2 in basis_orth:
        if b_norm2 > 1e-24:
            coef = sum(x * y for x, y in zip(out, b)) / b_norm2
            for i in range(len(out)):
                out[i] -= coef * b[i]
    return out

def round_zero_sum_lovett_meka(c, w, rng):
    """Theorem 2B: Zero-sum orthogonal Gaussian partial-coloring walk achieving O(sqrt(n))."""
    r2 = len(c)
    base = [math.floor(v) for v in c]
    y = [c[i] - base[i] for i in range(r2)]  # sum(y) = -sum(base) is an exact integer!
    active = [i for i in range(r2) if 1e-9 < y[i] < 1.0 - 1e-9]

    while len(active) > 8:
        N = len(active)
        x0 = [y[i] for i in active]
        # Build active rows u_j in R^N
        U = [[w[(j - idx) % r2] for idx in active] for j in range(r2)]
        U_norms = [math.sqrt(sum(val * val for val in row)) + 1e-12 for row in U]
        t_phase = math.log2(r2 / N)
        Lam = 2.8 * math.sqrt(max(1.0, (t_phase + 2.0) * math.log(2.0)))
        gamma = 0.08
        delta = 0.02

        # Retry partial coloring phase until >= N/2 variables freeze
        while True:
            cur = list(x0)
            frozen = set()
            for step in range(int(12.0 / (gamma * gamma))):
                for idx_loc in range(N):
                    if cur[idx_loc] <= delta or cur[idx_loc] >= 1.0 - delta:
                        frozen.add(idx_loc)
                if len(frozen) >= N // 2:
                    break
                # Tight discrepancy rows
                tight = []
                for j in range(r2):
                    disc_j = sum(U[j][q] * (cur[q] - x0[q]) for q in range(N))
                    if abs(disc_j) >= Lam * U_norms[j]:
                        tight.append(j)
                if len(tight) > N // 3:
                    break  # restart phase
                # Build orthogonal basis of constraints on UN-FROZEN coordinates!
                unfrozen = [q for q in range(N) if q not in frozen]
                m_unf = len(unfrozen)
                if m_unf <= 1:
                    break
                basis_orth = []
                # 1. Zero-sum constraint on unfrozen coordinates: [1, 1, ..., 1]
                ones = [1.0] * m_unf
                basis_orth.append((ones, float(m_unf)))
                # 2. Tight discrepancy constraints restricted to unfrozen coordinates
                for j in tight:
                    row_unf = [U[j][q] for q in unfrozen]
                    p_row = ortho_project(row_unf, basis_orth)
                    n2 = sum(v * v for v in p_row)
                    if n2 > 1e-18:
                        basis_orth.append((p_row, n2))
                g_raw = [rng.gauss(0.0, 1.0) for _ in range(m_unf)]
                v_step = ortho_project(g_raw, basis_orth)
                # Clamp step size to stay inside [0, 1]
                scale_step = gamma
                for pos, q in enumerate(unfrozen):
                    if v_step[pos] > 1e-12:
                        scale_step = min(scale_step, (1.0 - cur[q]) / v_step[pos])
                    elif v_step[pos] < -1e-12:
                        scale_step = min(scale_step, cur[q] / (-v_step[pos]))
                for pos, q in enumerate(unfrozen):
                    cur[q] += scale_step * v_step[pos]
            if len(frozen) >= N // 2:
                # Snap frozen variables to {0, 1} and rebalance sum on unfrozen variables
                target_sum = round(sum(x0))
                for q in frozen:
                    cur[q] = 1.0 if cur[q] >= 0.5 else 0.0
                rem_unfrozen = [q for q in range(N) if q not in frozen]
                if rem_unfrozen:
                    diff = (target_sum - sum(cur)) / len(rem_unfrozen)
                    for q in rem_unfrozen:
                        cur[q] = min(1.0, max(0.0, cur[q] + diff))
                for q, glob_idx in enumerate(active):
                    y[glob_idx] = cur[q]
                active = [glob_idx for q, glob_idx in enumerate(active) if q not in frozen and 1e-9 < y[glob_idx] < 1.0 - 1e-9]
                break

    # Final <= 8 variables: round largest k_sum entries to 1, rest to 0 (preserves exact integer sum!)
    if active:
        k_sum = round(sum(y[i] for i in active))
        ranked = sorted(active, key=lambda i: y[i], reverse=True)
        for pos, i in enumerate(ranked):
            y[i] = 1.0 if pos < k_sum else 0.0

    Z = [base[i] + round(y[i]) for i in range(r2)]
    assert sum(Z) == 0
    return Z, max(abs(v) for v in conv_cyclic([Z[i] - c[i] for i in range(r2)], w))

def verify_2_cyclotomic_rounding():
    rng = random.Random(2026)
    print("\nCyclotomic Ideal-SVP Circular-Unit Rounding Comparison:")
    for ell in [5, 6, 7, 8, 9]:
        w, n, r2 = build_w_ell(ell)
        # Subset L2 decay check: max_{|S|=k} ||w_S||_2 <= 3 * sqrt(k) * ln(4n/k)
        w_sq_sorted = sorted((val * val for val in w), reverse=True)
        for k in [1, max(1, r2 // 4), r2 // 2, r2]:
            top_l2 = math.sqrt(sum(w_sq_sorted[:k]))
            rhs = 2.5 * math.sqrt(k) * math.log(4.0 * n / k)
            assert top_l2 <= rhs, f"Subset L2 failed at ell={ell}, k={k}: {top_l2} > {rhs}"

        raw_t = [rng.uniform(-40.0, 40.0) for _ in range(r2)]
        mean_t = sum(raw_t) / r2
        t = [v - mean_t for v in raw_t]
        c = solve_c(t, w)
        _, err_tree = round_tree_branch15(c, w)
        _, err_gs = round_A_root_cosh(c, w)
        _, err_lm = round_zero_sum_lovett_meka(c, w, rng)
        print(f"  ell={ell} (n={n:3d}, r2={r2:3d}): Tree={err_tree:6.3f} | "
              f"A_root_GS={err_gs:6.3f} ({err_gs/math.sqrt(n):.3f}*sqrt(n)) | "
              f"LovettMeka={err_lm:6.3f} ({err_lm/math.sqrt(n):.3f}*sqrt(n))")
        assert err_gs <= math.sqrt(sum(v * v for v in w) * math.log(n))
        assert err_lm <= 2.5 * math.sqrt(n)

if __name__ == "__main__":
    verify_1a_safe_prime_dlp()
    verify_1b_dlp_kronecker()
    verify_1b_cubic_irrational_units()
    verify_2_cyclotomic_rounding()
