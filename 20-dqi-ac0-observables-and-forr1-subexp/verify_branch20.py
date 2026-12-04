import cmath
import itertools
import math
import random
from fractions import Fraction


def test_theorem_1_1_spectral_dqi():
    rng = random.Random(20261203)

    # Part A: F_2 DQI with non-injective B^T (m=6, n=4), imperfect decoder D with bot,
    # 10^3-skewed complex amplitudes, and a depth-4 Decision Tree observable on clauses z = B x!
    m, n = 6, 4
    B = [
        [1, 0, 0, 1],
        [0, 1, 0, 1],
        [0, 0, 1, 1],
        [1, 1, 0, 0],
        [0, 1, 1, 0],
        [1, 1, 1, 0],
    ]
    s = [1, -1, 1, -1, -1, 1]

    # Skewed complex weights alpha_w on F_2^6
    raw = []
    for w in range(1 << m):
        hw = bin(w).count("1")
        if hw == 0:
            amp = 1000.0 + 0j
        elif hw <= 2:
            amp = rng.uniform(0.1, 2.0) * cmath.exp(1j * rng.uniform(-math.pi, math.pi))
        elif hw == 3 and (w & 1):
            amp = 0.0 + 0j  # test exact zeros!
        else:
            amp = rng.uniform(0.01, 0.5) * cmath.exp(1j * rng.uniform(-math.pi, math.pi))
        raw.append(amp)
    norm = math.sqrt(sum(abs(a) ** 2 for a in raw))
    alpha = [a / norm for a in raw]

    def syn_f2(w):
        u = 0
        for j in range(n):
            bit = 0
            for k in range(m):
                if ((w >> k) & 1) and B[k][j]:
                    bit ^= 1
            u |= bit << j
        return u

    # Imperfect deterministic decoder D: u -> w_hat or None (bot)
    D = {}
    for u in range(1 << n):
        if u in (3, 11):
            D[u] = None
        else:
            # pick smallest-weight preimage if available, else arbitrary vector (testing residual r != 0)
            cands = [w for w in range(1 << m) if syn_f2(w) == u]
            cands.sort(key=lambda w: (bin(w).count("1"), w))
            D[u] = cands[0] if (u % 5 != 0) else (cands[0] ^ 0b110000)

    # Build exact quantum state rho_D and postselected state psi_0 (r = 0)
    rho_diag = [0.0 for _ in range(1 << n)]  # diagonal <x|rho_D|x>
    psi0_diag = [0.0 for _ in range(1 << n)]  # Z_0 * |<x|psi_D>|^2
    sectors = {}
    bot_weights = []
    for w in range(1 << m):
        u = syn_f2(w)
        wh = D[u]
        if wh is None:
            bot_weights.append(w)
        else:
            r = w ^ wh
            sectors.setdefault(r, []).append(w)

    for w in bot_weights:
        for x in range(1 << n):
            rho_diag[x] += (abs(alpha[w]) ** 2) / (1 << n)

    for r, ws in sectors.items():
        for x in range(1 << n):
            amp = 0j
            for w in ws:
                sw = 1
                for k in range(m):
                    if ((w >> k) & 1) and s[k] < 0:
                        sw = -sw
                bx_dot_w = bin(syn_f2(w) & x).count("1") & 1
                phase = -1 if bx_dot_w else 1
                amp += alpha[w] * sw * phase / math.sqrt(1 << n)
            prob = abs(amp) ** 2
            rho_diag[x] += prob
            if r == 0:
                psi0_diag[x] += prob

    assert abs(sum(rho_diag) - 1.0) < 1e-12

    # Decision tree T(z) on z = B x in F_2^6 with 5 leaves:
    # if z0=0: if z3=0 -> +0.8 else -0.4
    # if z0=1: if z1=0 -> +0.2 else (if z5=0 -> -0.9 else +0.7)
    leaves = [
        ([(0, 0), (3, 0)], 0.8),
        ([(0, 0), (3, 1)], -0.4),
        ([(0, 1), (1, 0)], 0.2),
        ([(0, 1), (1, 1), (5, 0)], -0.9),
        ([(0, 1), (1, 1), (5, 1)], 0.7),
    ]
    L_bound = len(leaves)  # L = 5

    def eval_tree_on_x(x):
        z = [0] * m
        for k in range(m):
            bit = 0
            for j in range(n):
                if B[k][j] and ((x >> j) & 1):
                    bit ^= 1
            z[k] = bit
        for path, val in leaves:
            if all(z[idx] == b for idx, b in path):
                return val
        raise AssertionError("Unreachable")

    exact_tr = sum(rho_diag[x] * eval_tree_on_x(x) for x in range(1 << n))
    exact_z0_psi = sum(psi0_diag[x] * eval_tree_on_x(x) for x in range(1 << n))

    # Exact expectation of our spectral balance-heuristic estimator over (leaf, subset A, w)
    est_tr = 0.0
    est_z0_psi = 0.0
    max_abs_Y = 0.0
    for path, val in leaves:
        p_leaf = 1.0 / len(leaves)
        d_l = len(path)
        for mask in range(1 << d_l):
            p_sub = 1.0 / (1 << d_l)
            gamma = 0
            sign_b = 1
            for bit_pos, (idx, b_val) in enumerate(path):
                if (mask >> bit_pos) & 1:
                    gamma ^= 1 << idx
                    if b_val == 1:
                        sign_b = -sign_b
            u = syn_f2(gamma)
            c_omega = L_bound * val * sign_b
            for w in range(1 << m):
                pw = abs(alpha[w]) ** 2
                if pw == 0.0:
                    continue
                wh = D[syn_f2(w)]
                r_is_0 = (wh is not None) and ((w ^ wh) == 0)
                if u == 0:
                    Y = c_omega
                else:
                    if wh is None:
                        Y = 0.0
                    else:
                        r = w ^ wh
                        u_prime = syn_f2(w) ^ u
                        wh_prime = D[u_prime]
                        if wh_prime is None:
                            Y = 0.0
                        else:
                            w_prime = wh_prime ^ r
                            if syn_f2(w_prime) != u_prime or abs(alpha[w_prime]) == 0.0:
                                Y = 0.0
                            else:
                                sw_diff = 1
                                diff = w ^ w_prime
                                for k in range(m):
                                    if ((diff >> k) & 1) and s[k] < 0:
                                        sw_diff = -sw_diff
                                ratio = (alpha[w_prime] / alpha[w]) * sw_diff
                                Y = c_omega * (2.0 * ratio.real) / (1.0 + abs(ratio) ** 2)
                max_abs_Y = max(max_abs_Y, abs(Y))
                wt = p_leaf * p_sub * pw
                est_tr += wt * Y
                if r_is_0:
                    est_z0_psi += wt * Y

    assert max_abs_Y <= L_bound + 1e-12
    assert abs(est_tr - exact_tr) < 1e-12, (est_tr, exact_tr)
    assert abs(est_z0_psi - exact_z0_psi) < 1e-12, (est_z0_psi, exact_z0_psi)

    # Part B: Prime field F_p (p = 5) with complex Fourier characters and coin sigma in {+1, -1}
    p = 5
    m_p, n_p = 3, 2
    B_p = [[1, 0], [0, 1], [2, 3]]
    omega_p = cmath.exp(2j * math.pi / p)

    all_w_p = list(itertools.product(range(p), repeat=m_p))
    raw_p = [rng.uniform(0.05, 3.0) * cmath.exp(1j * rng.uniform(-math.pi, math.pi)) for _ in all_w_p]
    raw_p[0] = 50.0 + 0j
    norm_p = math.sqrt(sum(abs(a) ** 2 for a in raw_p))
    beta_p = {w: raw_p[i] / norm_p for i, w in enumerate(all_w_p)}

    def syn_fp(w):
        return tuple(sum(w[k] * B_p[k][j] for k in range(m_p)) % p for j in range(n_p))

    D_p = {}
    for u in itertools.product(range(p), repeat=n_p):
        if u == (1, 1):
            D_p[u] = None
        else:
            cands = [w for w in all_w_p if syn_fp(w) == u]
            D_p[u] = cands[0]

    # Real observable Pi(x) = indicator((Bx)_0 in {1, 2}) * cos(2pi x_1 / p)
    def pi_fp(x):
        bx0 = (B_p[0][0] * x[0] + B_p[0][1] * x[1]) % p
        ind = 1.0 if bx0 in (1, 2) else 0.0
        return ind * math.cos(2 * math.pi * x[1] / p)

    # Exact Fourier expansion of Pi(x) on F_5^2
    all_x_p = list(itertools.product(range(p), repeat=n_p))
    pi_hat = {}
    for u in all_x_p:
        s_val = 0j
        for x in all_x_p:
            dot = (u[0] * x[0] + u[1] * x[1]) % p
            s_val += pi_fp(x) * (omega_p ** (-dot))
        pi_hat[u] = s_val / (p ** n_p)
    L1_fp = sum(abs(v) for v in pi_hat.values())

    # Exact quantum expectation on rho_D (with QFT |psi> = p^{-n/2} sum_{x,w} beta_w omega_p^{w^T B x} |x>)
    rho_fp_diag = {x: 0.0 for x in all_x_p}
    sec_p = {}
    for w in all_w_p:
        u = syn_fp(w)
        wh = D_p[u]
        if wh is None:
            for x in all_x_p:
                rho_fp_diag[x] += (abs(beta_p[w]) ** 2) / (p ** n_p)
        else:
            r = tuple((w[k] - wh[k]) % p for k in range(m_p))
            sec_p.setdefault(r, []).append(w)
    for r, ws in sec_p.items():
        for x in all_x_p:
            amp = 0j
            for w in ws:
                u = syn_fp(w)
                dot = (u[0] * x[0] + u[1] * x[1]) % p
                amp += beta_p[w] * (omega_p ** dot) / math.sqrt(p ** n_p)
            rho_fp_diag[x] += abs(amp) ** 2

    exact_fp = sum(rho_fp_diag[x] * pi_fp(x) for x in all_x_p)

    # Spectral estimator expectation with coin sigma in {+1, -1}
    est_fp = 0.0
    max_fp_Y = 0.0
    for u, hu in pi_hat.items():
        if abs(hu) < 1e-15:
            continue
        pu = abs(hu) / L1_fp
        c_u = L1_fp * (hu / abs(hu))
        for w in all_w_p:
            pw = abs(beta_p[w]) ** 2
            uw = syn_fp(w)
            wh = D_p[uw]
            for sigma in (+1, -1):
                if u == (0, 0):
                    Y = c_u.real
                elif wh is None:
                    Y = 0.0
                else:
                    r = tuple((w[k] - wh[k]) % p for k in range(m_p))
                    # sigma=+1: B^T w' = B^T w - u; sigma=-1: B^T w' = B^T w + u
                    u_target = tuple((uw[j] - sigma * u[j]) % p for j in range(n_p))
                    wh_t = D_p[u_target]
                    if wh_t is None:
                        Y = 0.0
                    else:
                        w_t = tuple((wh_t[k] + r[k]) % p for k in range(m_p))
                        if syn_fp(w_t) != u_target or abs(beta_p[w_t]) == 0.0:
                            Y = 0.0
                        else:
                            ratio = beta_p[w_t] / beta_p[w]
                            coeff = c_u if sigma == 1 else c_u.conjugate()
                            Y = 2.0 * (coeff * ratio).real / (1.0 + abs(ratio) ** 2)
                max_fp_Y = max(max_fp_Y, abs(Y))
                est_fp += pu * pw * 0.5 * Y

    assert max_fp_Y <= L1_fp + 1e-12
    assert abs(est_fp - exact_fp) < 1e-12, (est_fp, exact_fp)
    print(f"[PASS] Thm 1.1: F_2 tree est={est_tr:.8f} (|Y|<={max_abs_Y:.4f}<=5), F_5 est={est_fp:.8f} (|Y|<={max_fp_Y:.4f}<={L1_fp:.4f})")


def test_theorem_1_2_ac0_truncation_and_dual():
    # 1. Exact AND_n LMN truncation failure on |psi_D> = |1^n> (n = 12, t = 3)
    n = 12
    t = 3
    trunc_at_all_ones = sum(math.comb(n, k) for k in range(t + 1)) / (1 << n)
    assert Fraction(sum(math.comb(n, k) for k in range(t + 1)), 1 << n) == Fraction(299, 4096)
    assert trunc_at_all_ones < math.exp(-n / 8.0)

    # 2. Construct exact Chebyshev/LP dual distributions nu_1, nu_2 on OR_r (r=6, t=1)
    # Matching all degree <= 1 moments on {0,1}^r:
    # Let w(k) be symmetric weights on Hamming weight k in {0..r} with sum_k w(k)=0, sum_k k w(k)=0, sum_k |w(k)|=2,
    # maximizing w(0) (since <mu, OR_r> = sum_{k>=1} mu_k = -mu_0 for zero-mean mu, so gap = w(0) when w(0)>0? Wait:
    # sum_{k=0}^r w(k) = 0 => sum_{k>=1} w(k) = -w(0)! Take nu_1 = negative part on k>=1, nu_2 = positive part!
    # Maximize sum_{k=1}^r w(k) = -w(0): take w(0) = -1, w(1) = +r/(r-1)? Check sum k w(k) = 0 -> need 2 nonzero weights k=1, k=r:
    # For degree t=1 on ANY r >= 2: set nu_2(0)=1-1/r, nu_2(r)=1/r (mean k = 1!), and nu_1(1)=1 (mean k = 1!!)!
    # WAIT A SECOND: At t=1, nu_1 supported on |z|=1 (OR=1!) and nu_2 = (1-1/r)*delta_0 + (1/r)*Uniform_{|z|=r} (OR=1/r!)
    # match ALL degree <= 1 moments with exact gap 1 - 1/r!!
    # Let's also check t=2 on r=9! Need sum_{k} w(k) = 0, sum_k k w(k) = 0, sum_k k^2 w(k) = 0!
    # Solve Vandermonde on k in {0, 1, 2, 9}:
    # w(0) + w(1) + w(2) + w(9) = 0
    # 1*w(1) + 2*w(2) + 9*w(9) = 0
    # 1*w(1) + 4*w(2) + 81*w(9) = 0
    # From eq2,3: 2*w(2) + 72*w(9) = 0 => w(2) = -36*w(9), w(1) = 63*w(9), w(0) = -28*w(9)!
    # Normalize sum |w(k)| = 2: |w| sum = (28 + 63 + 36 + 1)|w(9)| = 128 |w(9)| => w(9) = 1/64:
    # nu_1: weight 63/64 on |z|=1, weight 1/64 on |z|=9 -> E_{nu_1}[OR_9] = 1!
    # nu_2: weight 28/64 on |z|=0, weight 36/64 on |z|=2 -> E_{nu_2}[OR_9] = 36/64 = 9/16!
    # Gap = 1 - 9/16 = 7/16 = 0.4375 (matching our Markov bound >= 7/16!!)!
    r = 9
    nu1_shell = {1: Fraction(63, 64), 9: Fraction(1, 64)}
    nu2_shell = {0: Fraction(28, 64), 2: Fraction(36, 64)}

    def get_dist_r(shell_weights):
        dist = [Fraction(0) for _ in range(1 << r)]
        for z in range(1 << r):
            hw = bin(z).count("1")
            if hw in shell_weights:
                dist[z] = shell_weights[hw] / math.comb(r, hw)
        return dist

    nu1 = get_dist_r(nu1_shell)
    nu2 = get_dist_r(nu2_shell)
    assert sum(nu1) == 1 and sum(nu2) == 1
    gap_or = sum((nu1[z] - nu2[z]) for z in range(1, 1 << r))
    assert gap_or == Fraction(7, 16)

    # Verify exact matching of ALL parity characters chi_S(z) for |S| <= 2
    for S in range(1 << r):
        if bin(S).count("1") <= 2:
            m1 = sum(nu1[z] * (-1 if (bin(S & z).count("1") & 1) else 1) for z in range(1 << r))
            m2 = sum(nu2[z] * (-1 if (bin(S & z).count("1") & 1) else 1) for z in range(1 << r))
            assert m1 == m2, (S, m1, m2)

    # Verify balanced bent lift h(w, y) = w ^ IP_{2k}(y) for k = 2 (block size 2k+1 = 5 bits)
    k = 2
    blk_bits = 2 * k + 1
    fibers = {0: [], 1: []}
    for v in range(1 << blk_bits):
        w_bit = v & 1
        y1 = (v >> 1) & 3
        y2 = (v >> 3) & 3
        ip = bin(y1 & y2).count("1") & 1
        fibers[w_bit ^ ip].append(v)
    assert len(fibers[0]) == (1 << (2 * k)) and len(fibers[1]) == (1 << (2 * k))

    for delta in range(1 << blk_bits):
        dw = delta & 1
        dy1 = (delta >> 1) & 3
        dy2 = (delta >> 3) & 3
        ip_d = bin(dy1 & dy2).count("1") & 1
        for zj in (0, 1):
            mean = Fraction(sum(-1 if (bin(delta & v).count("1") & 1) else 1 for v in fibers[zj]), 1 << (2 * k))
            if delta == 0:
                assert mean == 1
            elif dw == 0:
                assert mean == 0
            else:
                expected = Fraction((-1) ** (zj ^ ip_d), 1 << k)
                assert mean == expected

    print(f"[PASS] Thm 1.2: AND_12 LMN_3={float(Fraction(299,4096)):.4f} vs 1; OR_9 t=2 dual gap={gap_or} ({float(gap_or):.4f}), bent fibers exact")


def coset_fwht_cubic_sum(n, coeffs):
    """
    Deterministic O*(2^{n - sqrt(2n)}) exact solver for sum_{y in F_2^n} (-1)^{q(y)},
    where coeffs is a dict mapping bitmask m (weight <= 3) -> 1.
    """
    # Choose k = floor((sqrt(8n + 9) - 3) / 2)
    k = max(1, min(n - 1, int((math.sqrt(8 * n + 9) - 3) // 2)))
    u_bits = n - k  # u in F_2^{n-k} corresponds to bits k..n-1; v in F_2^k corresponds to bits 0..k-1
    v_mask_all = (1 << k) - 1

    # Decompose monomials m into (m_v, m_u)
    q3_masks = []  # inside v only
    L_forms = {}  # pair (i, j) with i<j in v -> bitmask in u (linear form)
    Q_quad = [[] for _ in range(k)]  # for each i in v, list of degree <= 2 masks in u
    q0_masks = []  # inside u only

    for m_mask, val in coeffs.items():
        if (val & 1) == 0:
            continue
        mv = m_mask & v_mask_all
        mu = m_mask >> k
        wv = bin(mv).count("1")
        if wv == 3:
            q3_masks.append(mv)
        elif wv == 2:
            if mu == 0:
                q3_masks.append(mv)
            else:
                # mu has weight 1
                bits_v = [i for i in range(k) if (mv >> i) & 1]
                pair = (bits_v[0], bits_v[1])
                L_forms[pair] = L_forms.get(pair, 0) ^ mu
        elif wv == 1:
            i_v = (mv & -mv).bit_length() - 1
            if mu == 0:
                q3_masks.append(mv)
            else:
                Q_quad[i_v].append(mu)
        else:
            q0_masks.append(mu)

    # Gaussian elimination over F_2^{u_bits} on the rows {L_forms[pair]} to decompose F_2^{u_bits} = U_coset (+) W_ker
    rows = [mask for mask in L_forms.values() if mask != 0]
    basis = []
    pivots = []
    for row in rows:
        cur = row
        for b, p_bit in zip(basis, pivots):
            if (cur >> p_bit) & 1:
                cur ^= b
        if cur != 0:
            p_bit = (cur & -cur).bit_length() - 1
            # reduce existing basis vectors too for RREF
            basis = [b ^ cur if ((b >> p_bit) & 1) else b for b in basis]
            basis.append(cur)
            pivots.append(p_bit)

    r_L = len(pivots)
    assert r_L <= k * (k - 1) // 2

    # W_ker = {w in F_2^{u_bits} : forall b in basis, popcount(b & w) == 0 mod 2}
    # Free coordinates are non-pivot bits; each free vector determines pivot bits uniquely!
    pivot_set = set(pivots)
    free_coords = [j for j in range(u_bits) if j not in pivot_set]
    w_basis = []
    for fc in free_coords:
        vec = 1 << fc
        for b, p_bit in zip(basis, pivots):
            if (b >> fc) & 1:
                vec |= 1 << p_bit
        w_basis.append(vec)

    # Coset representatives u0: vary ONLY pivot coordinates!
    coset_coords = pivots

    def eval_poly(masks, x):
        res = 0
        for m_mask in masks:
            if (x & m_mask) == m_mask:
                res ^= 1
        return res

    # Precompute q3(v) on v in F_2^k
    q3_val = [eval_poly(q3_masks, v) for v in range(1 << k)]
    pairs_list = list(L_forms.items())

    total_sum = 0
    dim_w = len(w_basis)

    for c_idx in range(1 << r_L):
        u0 = 0
        for bit_i, p_coord in enumerate(coset_coords):
            if (c_idx >> bit_i) & 1:
                u0 |= 1 << p_coord

        # Build histogram H[z] over w in W_ker
        H = [0] * (1 << k)
        Qi_u0 = [eval_poly(Q_quad[i], u0) for i in range(k)]

        for w_idx in range(1 << dim_w):
            w = 0
            for bit_i, wb in enumerate(w_basis):
                if (w_idx >> bit_i) & 1:
                    w ^= wb
            u = u0 ^ w
            sign_q0 = -1 if eval_poly(q0_masks, u) else 1
            z_mask = 0
            for i in range(k):
                if eval_poly(Q_quad[i], u) ^ Qi_u0[i]:
                    z_mask |= 1 << i
            H[z_mask] += sign_q0

        # In-place k-bit FWHT on H
        h = 1
        while h < (1 << k):
            for i in range(0, 1 << k, h * 2):
                for j in range(i, i + h):
                    a_v, b_v = H[j], H[j + h]
                    H[j], H[j + h] = a_v + b_v, a_v - b_v
            h *= 2

        # Evaluate L_{ij}(u0)
        active_pairs = [pair for pair, l_mask in pairs_list if (bin(l_mask & u0).count("1") & 1)]
        Qi_u0_mask = sum((1 << i) for i in range(k) if Qi_u0[i])

        for v in range(1 << k):
            bit = q3_val[v] ^ (bin(v & Qi_u0_mask).count("1") & 1)
            for i_p, j_p in active_pairs:
                if ((v >> i_p) & 1) and ((v >> j_p) & 1):
                    bit ^= 1
            total_sum += (-H[v] if bit else H[v])

    return total_sum


def test_theorem_1_3_forr1_algorithms_and_barriers():
    rng = random.Random(999111)

    # 1. Verify exact bit-for-bit agreement of Coset-FWHT with brute force on 30 random cubics (n = 10, 12, 13)
    for n in (10, 12, 13):
        all_mons = [0]
        for i in range(n):
            all_mons.append(1 << i)
            for j in range(i + 1, n):
                all_mons.append((1 << i) | (1 << j))
                for l in range(j + 1, n):
                    all_mons.append((1 << i) | (1 << j) | (1 << l))
        for _ in range(10):
            coeffs = {m: rng.randint(0, 1) for m in all_mons}
            fast_ans = coset_fwht_cubic_sum(n, coeffs)
            # Brute force
            active = [m for m, v in coeffs.items() if v]
            bf_ans = 0
            for y in range(1 << n):
                bit = 0
                for m in active:
                    if (y & m) == m:
                        bit ^= 1
                bf_ans += -1 if bit else 1
            assert fast_ans == bf_ans, (n, fast_ans, bf_ans)

    # 2. Verify Parseval Monte Carlo exact mean = Phi_1 and exact 2nd moment E_x[Z(x)^2] = 1
    for n in (6, 8):
        mons = [m for m in range(1 << n) if bin(m).count("1") <= 3]
        for trial in range(5):
            if trial == 0:
                c1 = {0: 0}
                c2 = {0: 0}  # delta spike test!
            else:
                c1 = {m: rng.randint(0, 1) for m in mons if rng.random() < 0.5}
                c2 = {m: rng.randint(0, 1) for m in mons if rng.random() < 0.5}

            def eval_c(c, x):
                b = 0
                for m, v in c.items():
                    if v and (x & m) == m:
                        b ^= 1
                return b

            f1 = [1 - 2 * eval_c(c1, x) for x in range(1 << n)]
            f2 = [1 - 2 * eval_c(c2, y) for y in range(1 << n)]
            Z_vals = []
            for x in range(1 << n):
                wx = sum(f2[y] * (-1 if (bin(x & y).count("1") & 1) else 1) for y in range(1 << n)) / (2 ** (n / 2.0))
                Z_vals.append(f1[x] * wx)
            mean_Z = sum(Z_vals) / (1 << n)
            sec_mom_Z = sum(z * z for z in Z_vals) / (1 << n)
            exact_phi1 = sum(
                f1[x] * f2[y] * (-1 if (bin(x & y).count("1") & 1) else 1)
                for x in range(1 << n)
                for y in range(1 << n)
            ) / (2 ** (1.5 * n))
            assert abs(mean_Z - exact_phi1) < 1e-12
            assert abs(sec_mom_Z - 1.0) < 1e-12

    # 3. Verify Gold (n=6, with coordinate-matched bilinear pairing) & Feistel-Gold (n=8, r=2; and n=12, r=3):
    # Lambda_1 = 1 on BOTH YES (Phi_1 = +1) and NO (Phi_1 = 0 via + y_0), and QDMC 2nd moment >> 1!
    # Feistel-Gold on n = 4r (r = 2 -> n = 8, F_4 = F_2[t]/(t^2+t+1); r = 3 -> n = 12, F_8 = F_2[t]/(t^3+t+1)):
    # Note: in F_4, v^3 in {0, 1} has degree 2, whereas in F_8 (r=3, n=12), v^3 has genuine degree 3!
    # Let's check r=3 (n=12) Feistel-Gold for Phi_1 = +1 vs 0, and r=2 (n=8) + Gold (n=6) for exact gamma table!
    # First: Gold on n=6 with coordinate dot product: define u.alpha via T so Tr(u v^3):
    # Map v in F_8 -> v^3 in F_8 (3 bits), then coordinate dot product u . (v^3) IS degree 3 in (u, v)!
    # Wait: u . (v^3) (ordinary bit dot product!) has sum_u (-1)^{u.(v^3) + u.alpha} = 8 * 1_{v^3 = alpha} = 8 * 1_{v = alpha^5}!
    # YES!! Ordinary dot product u . (v^3) + beta . (alpha^5) NEEDS NO TRACE AT ALL AND GIVES EXACT Phi_1 = +1!!
    def gf8_mul(a, b):
        res = 0
        for i in range(3):
            if (b >> i) & 1:
                res ^= a << i
        for i in range(4, 2, -1):
            if (res >> i) & 1:
                res ^= 0b1011 << (i - 3)
        return res & 7

    def gf8_pow(a, e):
        r_v = 1
        for _ in range(e):
            r_v = gf8_mul(r_v, a)
        return r_v

    def p1_gold6(x):
        u, v = x & 7, (x >> 3) & 7
        return bin(u & gf8_pow(v, 3)).count("1") & 1

    def p2_gold6_yes(y):
        al, be = y & 7, (y >> 3) & 7
        return bin(be & gf8_pow(al, 5)).count("1") & 1

    def p2_gold6_no(y):
        return p2_gold6_yes(y) ^ (y & 1)

    def gamma_exact(n, p_fn):
        vals = [p_fn(x) for x in range(1 << n)]
        out = []
        for a in range(1 << n):
            arr = [Fraction(1 - 2 * (vals[x ^ a] ^ vals[x]), 1) for x in range(1 << n)]
            h = 1
            while h < (1 << n):
                for i in range(0, 1 << n, h * 2):
                    for j in range(i, i + h):
                        u_v, v_v = arr[j], arr[j + h]
                        arr[j], arr[j + h] = u_v + v_v, u_v - v_v
                h *= 2
            out.append([c / (1 << n) for c in arr])
        return out

    g1 = gamma_exact(6, p1_gold6)
    g2y = gamma_exact(6, p2_gold6_yes)
    g2n = gamma_exact(6, p2_gold6_no)

    phi_yes_sq = sum((-1 if (bin(a & b).count("1") & 1) else 1) * g1[a][b] * g2y[b][a] for a in range(64) for b in range(64)) / 64
    phi_no_sq = sum((-1 if (bin(a & b).count("1") & 1) else 1) * g1[a][b] * g2n[b][a] for a in range(64) for b in range(64)) / 64
    lam_yes = sum(abs(g1[a][b] * g2y[b][a]) for a in range(64) for b in range(64)) / 64
    lam_no = sum(abs(g1[a][b] * g2n[b][a]) for a in range(64) for b in range(64)) / 64
    qdmc_var_block = sum((g1[a][b] ** 2) * (g2y[b][a] ** 2) for a in range(64) for b in range(64))

    assert phi_yes_sq == 1 and phi_no_sq == 0
    assert lam_yes == 1 and lam_no == 1
    assert qdmc_var_block > 1  # tensoring B = n/6 blocks gives (qdmc_var_block)^{n/6} = 2^{Omega(n)}!

    # Also verify Feistel-Gold on n=12 (r=3) achieves exact Phi_1 = +1 on YES and 0 on NO!
    def p1_fg12(x):
        uA, uB, vA, vB = x & 7, (x >> 3) & 7, (x >> 6) & 7, (x >> 9) & 7
        return (bin(uA & vA).count("1") ^ bin(uB & (vB ^ gf8_pow(vA, 3))).count("1")) & 1

    def p2_fg12_yes(y):
        alA, alB, beA, beB = y & 7, (y >> 3) & 7, (y >> 6) & 7, (y >> 9) & 7
        return (bin(beA & alA).count("1") ^ bin(beB & (alB ^ gf8_pow(alA, 3))).count("1")) & 1

    # Compute FWHT of (-1)^{p1_fg12} in O(12 * 2^12)
    arr12 = [1 - 2 * p1_fg12(x) for x in range(1 << 12)]
    h = 1
    while h < (1 << 12):
        for i in range(0, 1 << 12, h * 2):
            for j in range(i, i + h):
                u_v, v_v = arr12[j], arr12[j + h]
                arr12[j], arr12[j + h] = u_v + v_v, u_v - v_v
        h *= 2
    phi12_yes = sum(arr12[y] * (1 - 2 * p2_fg12_yes(y)) for y in range(1 << 12)) / (1 << 18)
    phi12_no = sum(arr12[y] * (1 - 2 * (p2_fg12_yes(y) ^ (y & 1))) for y in range(1 << 12)) / (1 << 18)
    assert phi12_yes == 1.0 and phi12_no == 0.0

    print(
        f"[PASS] Thm 1.3: Coset-FWHT exact on 30 random cubics (n=10,12,13); Parseval E[Z^2]=1 exact; "
        f"Gold6 YES/NO Phi_1^2=(1,0) while Lambda_1=(1,1), QDMC_2nd_mom={qdmc_var_block} ({float(qdmc_var_block):.4f}); FG12 Phi_1=(1,0)"
    )


if __name__ == "__main__":
    test_theorem_1_1_spectral_dqi()
    test_theorem_1_2_ac0_truncation_and_dual()
    test_theorem_1_3_forr1_algorithms_and_barriers()
    print("ALL BRANCH 20 VERIFICATIONS PASSED.")
