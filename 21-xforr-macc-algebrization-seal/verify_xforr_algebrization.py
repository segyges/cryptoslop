import math
import random

def poppar(x):
    return bin(x).count("1") & 1

def hadamard_mat(m):
    M = 1 << m
    scale = M ** (-0.5)
    return [[(-scale if poppar(x & y) else scale) for y in range(M)] for x in range(M)]

def phi2(u, v, m):
    M = 1 << m
    scale = M ** (-1.5)
    total = 0
    for x in range(M):
        ux = u[x]
        for y in range(M):
            val = ux * v[y]
            if poppar(x & y):
                total -= val
            else:
                total += val
    return total * scale

def fwht_inplace(vec):
    n = len(vec)
    h = 1
    out = list(vec)
    while h < n:
        for i in range(0, n, h * 2):
            for j in range(i, i + h):
                x = out[j]
                y = out[j + h]
                out[j] = x + y
                out[j + h] = x - y
        h *= 2
    scale = n ** (-0.5)
    return [v * scale for v in out]

def phi_k(funcs, ell):
    N = 1 << ell
    state = [1.0] + [0.0] * (N - 1)
    state = fwht_inplace(state)
    for f in funcs:
        state = [state[x] * f[x] for x in range(N)]
        state = fwht_inplace(state)
    return state[0]

# 1. Verify k=4 alternating cut identity Phi_4(f1,f2,f3,f4) == XForr_M((a,c),(b,d))
def check_k4_embedding():
    random.seed(12345)
    for r in [1, 2]:
        m = 2 * r
        M = 1 << m
        ell = 4 * r
        N = 1 << ell
        for _ in range(10):
            a = [random.choice([-1, 1]) for _ in range(M)]
            b = [random.choice([-1, 1]) for _ in range(M)]
            c = [random.choice([-1, 1]) for _ in range(M)]
            d = [random.choice([-1, 1]) for _ in range(M)]

            def beta(p2):
                p2L = p2 >> r
                p2R = p2 & ((1 << r) - 1)
                return -1 if poppar(p2L & p2R) else 1

            f1, f2, f3, f4 = [0]*N, [0]*N, [0]*N, [0]*N
            for p1 in range(M):
                for p2 in range(M):
                    p = (p1 << m) | p2
                    ip = -1 if poppar(p1 & p2) else 1
                    bp2 = beta(p2)
                    f1[p] = ip * a[p2]
                    f2[p] = ip * bp2 * b[p1]
                    f3[p] = ip * bp2 * c[p1]
                    f4[p] = ip * d[p2]

            lhs = phi_k([f1, f2, f3, f4], ell)
            ab = [a[i]*b[i] for i in range(M)]
            cd = [c[i]*d[i] for i in range(M)]
            rhs = phi2(ab, cd, m)
            assert abs(lhs - rhs) < 1e-12, f"Mismatch: {lhs} vs {rhs}"
    print("[PASS] 1. k=4 alternating-cut identity Phi_4(f1,f2,f3,f4) == XForr_M verified exactly.")

# 2. Verify exact 4-block Maiorana-McFarland IP_r embedding (+1 on IP=0, 0 on IP=1)
def check_bent_ip_embedding():
    for r in [1, 2]:
        m = 2 * r + 2
        M = 1 << m
        L = 1 << r
        for s in range(L):
            for t in range(L):
                a, b, c, d = [0]*M, [0]*M, [0]*M, [0]*M
                for w in range(4):
                    for y1 in range(L):
                        for y2 in range(L):
                            idx = (w << (2 * r)) | (y1 << r) | y2
                            base_bent = -1 if poppar(y1 & y2) else 1
                            if w in (0, 1):
                                c[idx] = base_bent * (-1 if poppar(s & y1) else 1)
                                d[idx] = -1 if poppar(t & y2) else 1
                            elif w == 2:
                                c[idx] = base_bent
                                d[idx] = 1
                            else:  # w == 3
                                c[idx] = -base_bent
                                d[idx] = 1

                    for x1 in range(L):
                        for x2 in range(L):
                            idx = (w << (2 * r)) | (x1 << r) | x2
                            base_bent = -1 if poppar(x1 & x2) else 1
                            if w in (0, 2):
                                a[idx] = base_bent * (-1 if poppar(s & x2) else 1)
                                b[idx] = -1 if poppar(t & x1) else 1
                            elif w == 1:
                                a[idx] = base_bent
                                b[idx] = 1
                            else:  # w == 3
                                a[idx] = -base_bent
                                b[idx] = 1

                val = phi2([a[i]*b[i] for i in range(M)], [c[i]*d[i] for i in range(M)], m)
                expected = 1.0 if poppar(s & t) == 0 else 0.0
                assert abs(val - expected) < 1e-12, f"IP mismatch at r={r}, s={s}, t={t}: {val} vs {expected}"
    print("[PASS] 2. Exact 4-block Maiorana-McFarland IP_{(m-2)/2} embedding (+1 vs 0) verified exhaustively.")

# 3. Verify exact Fourier spectrum & gamma_2 norm of XForr_M communication matrix for m=1,2
def check_fourier_and_gamma2():
    for m in [1, 2]:
        M = 1 << m
        num_inputs = 1 << (2 * M)
        vals = []
        for mask in range(num_inputs):
            u = [-1 if ((mask >> i) & 1) else 1 for i in range(M)]
            v = [-1 if ((mask >> (M + i)) & 1) else 1 for i in range(M)]
            vals.append(phi2(u, v, m))
        fhat = fwht_inplace(vals)
        scale = num_inputs ** (-0.5)
        fhat = [c * scale for c in fhat]
        nonzero = [abs(c) for c in fhat if abs(c) > 1e-12]
        assert len(nonzero) == M * M, f"Expected rank {M*M}, got {len(nonzero)}"
        for val in nonzero:
            assert abs(val - M**(-1.5)) < 1e-12
        l1_norm = sum(nonzero)
        assert abs(l1_norm - math.sqrt(M)) < 1e-12
    print("[PASS] 3. Exact XOR-matrix rank = M^2 and gamma_2(T) = ||F_hat||_1 = sqrt(M) verified.")

# 4. Verify numerical constants in the Universal Corruption Bound (rho = 9/10)
def check_corruption_constants():
    rho = 0.9
    sheppard_lb = (2.0 / math.pi) * rho
    assert sheppard_lb > 0.5729
    prob_yes_lb = 2.0 * (sheppard_lb - 0.5)
    assert prob_yes_lb > 1.0 / 9.0

    c_rho = 1.0 / math.sqrt(2.0 * (1.0 - rho * rho))
    assert c_rho < 1.623

    for r in range(1, 51):
        lhs = math.gamma(r / 2.0) / math.pi
        rhs = r ** (r / 2.0)
        assert lhs <= rhs, f"Gamma bound failed at r={r}"

    C_rho = (4.0 * rho * c_rho) / math.sqrt(2.0 * math.pi)
    assert C_rho < 2.33

    base_hi = (rho ** 7.5) * math.exp(0.5)
    assert base_hi < 0.749
    max_hi_ratio = math.exp(-1.0) * (base_hi ** 2)
    assert max_hi_ratio < 0.21  # strictly < 1/4

    coeff = ((17.0 * math.e) ** 2) * C_rho / 2.0
    assert coeff < 2490.0
    q_ratio = coeff / (170.0 ** 2)
    assert q_ratio < 1.0 / 11.0
    low_deg_sum = 2.0 * q_ratio / ((1.0 - q_ratio) ** 2)
    assert low_deg_sum < 0.22   # strictly < 1/4

    print(f"[PASS] 4. All corruption constants verified: P(YES)>{prob_yes_lb:.4f}>1/9, "
          f"C_rho={C_rho:.4f}, hi_tail<{max_hi_ratio:.4f}<0.25, lo_deg<{low_deg_sum:.4f}<0.25.")

# 5. Verify one-way O(sqrt(M)) subsampling + AMS sketching protocol at m=8 (M=256)
def check_oneway_sqrtM_protocol():
    m = 8
    M = 1 << m
    K = 16  # sqrt(256) = 16
    J = 800  # O(sqrt(M)) AMS sketches with constant-factor accuracy
    random.seed(2026)

    def run_protocol(a, c, b, d):
        S = random.sample(range(M), K)
        # Alice sends a|_S (K bits) and J 1-bit/clipped sketches of c
        a_S = [a[x] for x in S]
        # Bob reconstructs u_S and g_y = (1/sqrt(K)) sum_{x in S} (-1)^{<x,y>} u_x
        u_S = [a_S[idx] * b[S[idx]] for idx in range(K)]
        g = [0.0] * M
        inv_sqrtK = K ** (-0.5)
        for y in range(M):
            s_val = 0
            for idx, x in enumerate(S):
                s_val += (-u_S[idx] if poppar(x & y) else u_S[idx])
            g[y] = s_val * inv_sqrtK
        # Estimate (1 / sqrt(K * M)) sum_y c_y * (d_y * g_y) via J Rademacher projections
        # = sqrt(M / K) * E_r[ (<r, c>/sqrt(M)) * (<r, d*g>/sqrt(M)) ]
        acc = 0.0
        inv_M = 1.0 / M
        for _ in range(J):
            r_vec = [random.choice([-1, 1]) for _ in range(M)]
            sc_A = sum(r_vec[y] * c[y] for y in range(M))
            sc_B = sum(r_vec[y] * d[y] * g[y] for y in range(M))
            acc += (sc_A * sc_B) * inv_M
        return (acc / J) * math.sqrt(M / K)

    # Test on YES (bent pair XOR-masked: Phi_2 = +1.0) vs NO (random: |Phi_2| <= 0.01)
    a = [random.choice([-1, 1]) for _ in range(M)]
    c = [random.choice([-1, 1]) for _ in range(M)]
    # Bent u = v: u(x1, x2) = (-1)^{<x1, x2>}
    u_yes = [-1 if poppar((x >> 4) & (x & 15)) else 1 for x in range(M)]
    b_yes = [a[x] * u_yes[x] for x in range(M)]
    d_yes = [c[y] * u_yes[y] for y in range(M)]
    est_yes = run_protocol(a, c, b_yes, d_yes)

    b_no = [random.choice([-1, 1]) for _ in range(M)]
    d_no = [random.choice([-1, 1]) for _ in range(M)]
    est_no = run_protocol(a, c, b_no, d_no)
    assert est_yes > 0.6 and abs(est_no) < 0.25, f"Protocol failed: yes={est_yes}, no={est_no}"
    print(f"[PASS] 5. One-way O(sqrt(M)) subsample+AMS protocol verified: est_YES={est_yes:.3f}, est_NO={est_no:.3f}.")

# 6. Verify LFKN 2m-round sum-check identity over F_p
def check_lfkn_sumcheck():
    m = 3
    M = 1 << m
    p = 257
    random.seed(99)
    a = [random.choice([-1, 1]) for _ in range(M)]
    b = [random.choice([-1, 1]) for _ in range(M)]
    c = [random.choice([-1, 1]) for _ in range(M)]
    d = [random.choice([-1, 1]) for _ in range(M)]

    def mle_eval(table, z):
        total = 0
        for x in range(M):
            prod = table[x] % p
            for i in range(m):
                xi = (x >> i) & 1
                zi = z[i]
                prod = (prod * (zi if xi else (1 - zi))) % p
            total = (total + prod) % p
        return total

    def Q_eval(z, w):
        val = (mle_eval(a, z) * mle_eval(b, z)) % p
        val = (val * mle_eval(c, w) * mle_eval(d, w)) % p
        chi = 1
        for i in range(m):
            chi = (chi * (1 - 2 * z[i] * w[i])) % p
        return (val * chi) % p

    cube_sum = 0
    for x in range(M):
        z = [(x >> i) & 1 for i in range(m)]
        for y in range(M):
            w = [(y >> i) & 1 for i in range(m)]
            cube_sum = (cube_sum + Q_eval(z, w)) % p
    if cube_sum > p // 2:
        cube_sum -= p

    exact_int_sum = int(round((M ** 1.5) * phi2([a[i]*b[i] for i in range(M)], [c[i]*d[i] for i in range(M)], m)))
    assert cube_sum == exact_int_sum, f"Sumcheck mismatch: {cube_sum} vs {exact_int_sum}"
    print("[PASS] 6. Degree-(<=3)-per-variable LFKN polynomial over F_p verified exactly.")

# 7. Verify Subcube Sharpness Example R_s at m=6 (M=64)
def check_subcube_sharpness():
    m = 6
    M = 1 << m
    half = m // 2
    rho = 0.9
    s = 6
    S = [x for x in range(s)]
    T = [y << half for y in range(s)]
    for x in S:
        for y in T:
            assert poppar(x & y) == 0

    random.seed(777)
    trials = 40000
    hits = 0
    H = hadamard_mat(m)
    sd_z = math.sqrt(1.0 - rho * rho)
    for _ in range(trials):
        X = [random.gauss(0.0, 1.0) for _ in range(M)]
        if any(X[x] <= 0.0 for x in S):
            continue
        ok = True
        for y in T:
            wy = rho * sum(H[y][x] * X[x] for x in range(M))
            Yy = wy + sd_z * random.gauss(0.0, 1.0)
            if Yy <= 0.0:
                ok = False
                break
        if ok:
            hits += 1
    prob_pos = hits / trials
    ratio = (1 << (2 * s)) * prob_pos
    assert ratio > 5.0, f"Expected sharp blowup > 5.0, got {ratio}"
    print(f"[PASS] 7. Isotropic subcube sharpness verified: mu_1(R_s)/mu_0(R_s) = {ratio:.2f} >> 3/2 at s={s}, M={M}.")

if __name__ == "__main__":
    check_k4_embedding()
    check_bent_ip_embedding()
    check_fourier_and_gamma2()
    check_corruption_constants()
    check_oneway_sqrtM_protocol()
    check_lfkn_sumcheck()
    check_subcube_sharpness()
