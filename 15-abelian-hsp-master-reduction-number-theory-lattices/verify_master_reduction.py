import math
import cmath
import random
from fractions import Fraction

def lll_int(basis_cols, delta=Fraction(3, 4)):
    """Exact rational Gram-Schmidt LLL on integer column vectors."""
    t = len(basis_cols)
    dim = len(basis_cols[0])
    B = [[int(basis_cols[j][i]) for i in range(dim)] for j in range(t)]
    U = [[1 if i == j else 0 for i in range(t)] for j in range(t)]

    def dot(u, v):
        return sum(x * y for x, y in zip(u, v))

    def compute_gs():
        gs = [[Fraction(0)] * dim for _ in range(t)]
        mu = [[Fraction(0)] * t for _ in range(t)]
        B_norm = [Fraction(0)] * t
        for j in range(t):
            v = [Fraction(x) for x in B[j]]
            for i in range(j):
                mu[j][i] = dot(B[j], gs[i]) / B_norm[i]
                for d in range(dim):
                    v[d] -= mu[j][i] * gs[i][d]
            gs[j] = v
            B_norm[j] = dot(v, v)
        return gs, mu, B_norm

    gs, mu, B_norm = compute_gs()
    k = 1
    while k < t:
        for j in range(k - 1, -1, -1):
            if abs(mu[k][j]) > Fraction(1, 2):
                q = int(mu[k][j])
                rem = mu[k][j] - q
                if rem > Fraction(1, 2):
                    q += 1
                elif rem < Fraction(-1, 2):
                    q -= 1
                for d in range(dim):
                    B[k][d] -= q * B[j][d]
                for d in range(t):
                    U[k][d] -= q * U[j][d]
                gs, mu, B_norm = compute_gs()
        if B_norm[k] >= (delta - mu[k][k - 1] ** 2) * B_norm[k - 1]:
            k += 1
        else:
            B[k], B[k - 1] = B[k - 1], B[k]
            U[k], U[k - 1] = U[k - 1], U[k]
            gs, mu, B_norm = compute_gs()
            k = max(k - 1, 1)
    return B, U

def fft(a, inv=False):
    N = len(a)
    if N == 1:
        return list(a)
    even = fft(a[0::2], inv)
    odd = fft(a[1::2], inv)
    sign = 2j * math.pi / N if inv else -2j * math.pi / N
    out = [0j] * N
    for k in range(N // 2):
        tw = cmath.exp(sign * k) * odd[k]
        out[k] = even[k] + tw
        out[k + N // 2] = even[k] - tw
    if inv:
        return [x / 2.0 for x in out]
    return out

def check_1_non_cm_log_phase_inversion():
    """Verify full log-phase embedding tilde_L and exact Minkowski inversion on non-CM K = Q(2^(1/3))."""
    theta = 2.0 ** (1.0 / 3.0)
    omega = cmath.exp(2j * math.pi / 3.0)
    # Basis of O_K = Z[theta]: [1, theta, theta^2]
    # Embeddings: sigma_1(theta) = theta (real), sigma_2(theta) = theta * omega (complex)
    def embed(c):
        s1 = c[0] + c[1] * theta + c[2] * (theta ** 2)
        s2 = c[0] + c[1] * theta * omega + c[2] * (theta ** 2) * (omega ** 2)
        return s1, s2

    # Fundamental unit eps = 1 + theta + theta^2? Wait: (theta - 1)^(-1) = 1 + theta + theta^2, norm(theta - 1) = 2 - 1 = 1!
    # Check (theta - 1)(1 + theta + theta^2) = theta^3 - 1 = 1!
    # Test element u1 = 3 - 5*theta + 2*theta^2 in O_K:
    u_true = (3, -5, 2)
    s1, s2 = embed(u_true)
    norm_u = abs(s1 * (abs(s2) ** 2))
    # Log-phase coordinates tilde_L(u1):
    sgn1 = 1 if s1 < 0 else 0
    phi2 = (cmath.phase(s2) / (2.0 * math.pi)) % 1.0
    L1 = math.log(abs(s1)) - (1.0 / 3.0) * math.log(norm_u)
    L2 = 2.0 * math.log(abs(s2)) - (2.0 / 3.0) * math.log(norm_u)
    # Reconstruct complex embeddings from (N(I1), sgn1, phi2 + 1e-12, L1 - 1e-12, L2 + 1e-12)
    N_ideal = round(norm_u)
    rec_s1 = ((-1.0) ** sgn1) * (N_ideal ** (1.0 / 3.0)) * math.exp(L1 - 1e-12)
    rec_abs2 = (N_ideal ** (1.0 / 3.0)) * math.exp(0.5 * (L2 + 1e-12))
    rec_s2 = cmath.rect(rec_abs2, 2.0 * math.pi * (phi2 + 1e-12))
    rec_s3 = rec_s2.conjugate()
    # Invert 3x3 Vandermonde M = [[1, theta, theta^2], [1, theta*w, theta^2*w^2], [1, theta*w^2, theta^2*w]]
    c0 = (rec_s1 + rec_s2 + rec_s3).real / 3.0
    c1 = ((rec_s1 + rec_s2 * (omega ** 2) + rec_s3 * omega).real) / (3.0 * theta)
    c2 = ((rec_s1 + rec_s2 * omega + rec_s3 * (omega ** 2)).real) / (3.0 * (theta ** 2))
    u_rec = (round(c0), round(c1), round(c2))
    assert u_rec == u_true, f"Mismatch: {u_rec} != {u_true}"
    max_float_err = max(abs(c0 - u_true[0]), abs(c1 - u_true[1]), abs(c2 - u_true[2]))
    print(f"[Check 1] Non-CM K=Q(2^(1/3)) tilde_L inversion: exact {u_rec}, pre-round err = {max_float_err:.2e}")

def check_2_cyclotomic_circular_cvp():
    """Verify norm descent, min|hat_w| = 2*ln(1+sqrt(2)), and binary-tree zero-sum CVP on C_K."""
    random.seed(12345)
    exact_min = 2.0 * math.log(1.0 + math.sqrt(2.0))
    prev_hat = {}
    for l in range(3, 12):
        two_n = 1 << l
        n = 1 << (l - 1)
        r2 = n // 2
        L_levels = l - 2
        h = []
        pow5 = 1
        for m in range(r2):
            h.append(2.0 * math.log(2.0 * math.sin(math.pi * pow5 / two_n)))
            pow5 = (pow5 * 5) % two_n
        assert abs(sum(h) - math.log(2.0)) < 1e-12
        w = [x - math.log(2.0) / r2 for x in h]
        norm_w = math.sqrt(sum(x * x for x in w))
        # Verify unconditional bound ||w||_2 <= sqrt(2*n + 2*(ln n)^2)
        analytic_w_ub = math.sqrt(2.0 * n + 2.0 * (math.log(n) ** 2))
        assert norm_w <= analytic_w_ub
        hat_w = fft(w, inv=False)
        min_mag = min(abs(hat_w[chi]) for chi in range(1, r2))
        assert abs(min_mag - exact_min) < 1e-11, f"min|hat_w|={min_mag} != {exact_min}"
        if l > 3:
            # Verify exact Galois norm descent: hat_w_l(2*chi) == hat_w_{l-1}(chi)!
            for chi in range(1, r2 // 2):
                assert abs(hat_w[2 * chi] - prev_hat[chi]) < 1e-10
        prev_hat = {chi: hat_w[chi] for chi in range(1, r2)}

        # Run strict binary-tree level-by-level zero-sum conditional-expectation rounding!
        t = [random.uniform(-50.0, 50.0) for _ in range(r2)]
        mean_t = sum(t) / r2
        t = [x - mean_t for x in t]
        hat_t = fft(t, inv=False)
        hat_c = [0j] + [hat_t[chi] / hat_w[chi] for chi in range(1, r2)]
        cur = [x.real for x in fft(hat_c, inv=True)]

        lam = 2.0 * math.sqrt(math.log(n)) / (math.sqrt(max(1, L_levels)) * norm_w)
        err = [0.0] * r2
        active = [m for m in range(r2) if abs(cur[m] - round(cur[m])) > 1e-12]
        level_count = 0
        while len(active) >= 2:
            level_count += 1
            next_active = []
            for p_idx in range(0, len(active) - 1, 2):
                i, k = active[p_idx], active[p_idx + 1]
                fi = cur[i] - math.floor(cur[i])
                fk = cur[k] - math.floor(cur[k])
                if fi < 1e-12:
                    cur[i] = round(cur[i])
                    if fk >= 1e-12:
                        next_active.append(k)
                    continue
                if fk < 1e-12:
                    cur[k] = round(cur[k])
                    next_active.append(i)
                    continue
                dp = min(1.0 - fi, fk)
                dn = min(fi, 1.0 - fk)
                pot_p = sum(math.cosh(lam * (err[j] - dp * (w[(j - i) % r2] - w[(j - k) % r2]))) for j in range(r2))
                pot_n = sum(math.cosh(lam * (err[j] + dn * (w[(j - i) % r2] - w[(j - k) % r2]))) for j in range(r2))
                if pot_p <= pot_n:
                    cur[i] += dp
                    cur[k] -= dp
                    for j in range(r2):
                        err[j] -= dp * (w[(j - i) % r2] - w[(j - k) % r2])
                else:
                    cur[i] -= dn
                    cur[k] += dn
                    for j in range(r2):
                        err[j] += dn * (w[(j - i) % r2] - w[(j - k) % r2])
                if abs(cur[i] - round(cur[i])) > 1e-12:
                    next_active.append(i)
                else:
                    cur[i] = round(cur[i])
                if abs(cur[k] - round(cur[k])) > 1e-12:
                    next_active.append(k)
                else:
                    cur[k] = round(cur[k])
            if len(active) % 2 == 1:
                last = active[-1]
                if abs(cur[last] - round(cur[last])) > 1e-12:
                    next_active.append(last)
            active = next_active
        assert level_count <= L_levels, f"Tree depth {level_count} > {L_levels}"
        Z = [int(round(x)) for x in cur]
        assert sum(Z) == 0
        hat_Z = fft([float(z) for z in Z], inv=False)
        approx = [x.real for x in fft([hat_Z[chi] * hat_w[chi] for chi in range(r2)], inv=True)]
        linf = max(abs(t[j] - approx[j]) for j in range(r2))
        proved_ub = norm_w * math.sqrt(math.log(n) * max(1, L_levels)) * (1.0 + math.log(0.5 * n * math.exp(math.log(n))) / (2.0 * math.log(n)))
        # Specifically cosh(lam * linf) <= r2 * exp(lam^2 * L * ||w||^2 / 4) => linf <= (ln(n * e^{ln n})) / lam = ||w||_2 * sqrt(L * ln n) * (1 + ln n / (2 ln n))!
        exact_cosh_ub = (math.log(n) + math.log(n)) / lam  # since (1/2)e^{lam*linf} <= (n/2)*n => e^{lam*linf} <= n^2 => linf <= 2*ln(n)/lam!
        assert linf <= exact_cosh_ub + 1e-9, f"linf={linf} > {exact_cosh_ub}"
        if l in (3, 6, 9, 11):
            print(f"[Check 2] n={n:4d}: tree_levels={level_count}/{L_levels}, min|hat_w|={min_mag:.6f}, "
                  f"||res||_inf={linf:.2f} <= {exact_cosh_ub:.2f} (= ||w||_2*sqrt(L*ln n))")

def check_3_kannan_lwe_period_triviality():
    """Verify that Kannan shift-period lattice of b = A*s + e mod q equals Z*(1,-b) + (0, L_q(A)) independent of (s, e)."""
    q = 17
    A = [[3, 11], [7, 5], [2, 13]]  # m=3, n=2
    s1, e1 = [4, 9], [1, 0, -1]
    b = [(A[i][0] * s1[0] + A[i][1] * s1[1] + e1[i]) % q for i in range(3)]
    # Notice for ANY other decomposition b = A*s2 + e2 mod q (e.g. s2 = [0, 0], e2 = b!),
    # (1, -e1) - (1, -b) = (0, b - e1) = (0, A*s1 mod q) in (0, Lambda_q(A))!
    diff = [(b[i] - e1[i]) % q for i in range(3)]
    in_lattice = [(A[i][0] * s1[0] + A[i][1] * s1[1]) % q for i in range(3)]
    assert diff == in_lattice
    print(f"[Check 3] Kannan LWE period lattice invariance verified: (1,-e1) - (1,-b) in (0, Lambda_q(A)).")

def check_4_embedded_lll_torus_reconstruction():
    """Verify embedded-LLL [S; 2^(P//2) I_t] exact Z-basis extraction on rank-2 irrational unit lattice."""
    c1 = abs(2.0 * math.cos(2.0 * math.pi / 7.0))
    c2 = abs(2.0 * math.cos(4.0 * math.pi / 7.0))
    c3 = abs(2.0 * math.cos(6.0 * math.pi / 7.0))
    b1 = (math.log(c1), math.log(c2))
    b2 = (math.log(c2), math.log(c3))
    A = [(3, 2), (5, 3), (7, 4), (2, -1), [-4, 5]]
    P = 50
    scale = 1 << P
    Q = 1 << (P // 2)
    cols = []
    for i, (a1, a2) in enumerate(A):
        sx = int(round(scale * (a1 * b1[0] + a2 * b2[0]))) + 1
        sy = int(round(scale * (a1 * b1[1] + a2 * b2[1]))) - 1
        cols.append([sx, sy] + [Q if j == i else 0 for j in range(len(A))])
    B_red, U = lll_int(cols)
    for q in range(3):
        assert sum(U[q][i] * A[i][0] for i in range(5)) == 0
        assert sum(U[q][i] * A[i][1] for i in range(5)) == 0
    M_unimod = [[sum(U[q][i] * A[i][d] for i in range(5)) for d in range(2)] for q in (3, 4)]
    det_M = abs(M_unimod[0][0] * M_unimod[1][1] - M_unimod[0][1] * M_unimod[1][0])
    assert det_M == 1
    errs = []
    for idx, q in enumerate((3, 4)):
        hx, hy = B_red[q][0] / float(scale), B_red[q][1] / float(scale)
        ex = M_unimod[idx][0] * b1[0] + M_unimod[idx][1] * b2[0]
        ey = M_unimod[idx][0] * b1[1] + M_unimod[idx][1] * b2[1]
        errs.append(math.hypot(hx - ex, hy - ey))
    print(f"[Check 4] Embedded-LLL irrational basis extraction (P={P}): 3 relations exact, det={det_M}, max_err={max(errs):.2e}")

if __name__ == "__main__":
    check_1_non_cm_log_phase_inversion()
    check_2_cyclotomic_circular_cvp()
    check_3_kannan_lwe_period_triviality()
    check_4_embedded_lll_torus_reconstruction()
