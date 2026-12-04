import itertools
import math

def verify_sine_bound_and_opi():
    print("1. Verifying exact orthonormal sine test vector and finite-m semicircle lower bound:")
    for m, p, r, ell in [(50, 53, 10, 12), (200, 211, 105, 50), (1000, 1009, 504, 250)]:
        mu1 = r / p
        sigma = math.sqrt(mu1 * (1.0 - mu1))
        # Build exact (ell+1) x (ell+1) tridiagonal matrix M_sym
        D = [m * mu1 + a * (1.0 - 2.0 * mu1) for a in range(ell + 1)]
        B = [sigma * math.sqrt((a + 1) * (m - a)) for a in range(ell)]

        # Compute exact top eigenvalue by Sturm bisection using ONLY rational-like D and W = B^2
        W = [(r / p) * (1.0 - r / p) * (a + 1) * (m - a) for a in range(ell)]
        def count_ge(lam):
            # Sturm sequence / LDL^T inertia: count positive pivots of (lam*I - M) -> wait:
            # For M - lam*I, number of eigenvalues > lam equals number of positive pivots in d_k = (D_k - lam) - W_{k-1}/d_{k-1}?
            # Careful: Sylvester inertia on lam*I - M: pivots p_k = (lam - D_k) - W_{k-1}/p_{k-1};
            # number of negative pivots of (lam*I - M) equals number of eigenvalues of M strictly > lam!
            neg = 0
            piv = lam - D[0]
            if piv < 0:
                neg += 1
            for k in range(1, ell + 1):
                if abs(piv) < 1e-30:
                    piv = -1e-30
                piv = (lam - D[k]) - W[k - 1] / piv
                if piv < 0:
                    neg += 1
            return neg

        lo, hi = 0.0, float(m)
        for _ in range(80):
            mid = 0.5 * (lo + hi)
            if count_ge(mid) >= 1:
                lo = mid
            else:
                hi = mid
        lam_max = 0.5 * (lo + hi)

        # Test explicit sine vector bound for optimal L in 1..ell
        best_lb = -1e9
        best_L = 1
        for L in range(1, ell + 1):
            v = [math.sqrt(2.0 / (L + 2)) * math.sin(math.pi * (j + 1) / (L + 2)) for j in range(L + 1)]
            assert abs(sum(x * x for x in v) - 1.0) < 1e-12
            D_min = m * mu1 + ell * (1.0 - 2.0 * mu1) - L * abs(1.0 - 2.0 * mu1)
            B_min = sigma * min(math.sqrt((ell - L + 1) * (m - ell + L)), math.sqrt((ell + 1) * (m - ell)))
            lb = D_min + 2.0 * B_min * math.cos(math.pi / (L + 2))
            # Also check actual Rayleigh quotient v^T M_sub v
            rq = sum(D[ell - L + j] * v[j] * v[j] for j in range(L + 1)) + \
                 2.0 * sum(B[ell - L + j] * v[j] * v[j + 1] for j in range(L))
            assert rq >= lb - 1e-10, f"Bound failed: {rq} < {lb}"
            assert lam_max >= rq - 1e-9, f"Eigenvalue < Rayleigh: {lam_max} < {rq}"
            if lb > best_lb:
                best_lb = lb
                best_L = L

        rho = ell / m
        asymp = m * (math.sqrt(mu1 * (1.0 - rho)) + math.sqrt((1.0 - mu1) * rho)) ** 2
        print(f"  (m={m}, p={p}, r={r}, ell={ell}): asymp={asymp:.3f}, exact_lam_max={lam_max:.3f}, sine_LB(L={best_L})={best_lb:.3f}")

    print("\n2. Exhaustive totality & residue-fixing check on p=5, m=4 (Y={1,2,3,4}), n=4 (ell=1, 2*ell+1=3 <= n-1=3):")
    p = 5
    Y = [1, 2, 3, 4]
    m = 4
    n = 4  # deg Q < 4; fixing Q(0) = c0 leaves deg Q_tilde < 3, so 2*ell+1 = 3 <= 3 STILL HOLDS!
    ell = 1
    r = 2
    mu1 = r / p
    W0 = mu1 * (1 - mu1) * 1 * 4
    # Exact 2x2 eigenvalues of [[m*mu1, sqrt(W0)], [sqrt(W0), m*mu1 + (1 - 2*mu1)]]
    tr = 2 * m * mu1 + (1 - 2 * mu1)
    det = (m * mu1) * (m * mu1 + (1 - 2 * mu1)) - W0
    lam2 = 0.5 * (tr + math.sqrt(tr * tr - 4 * det))
    t_tot = math.ceil(lam2 - 1e-12)
    print(f"  2x2 lam_max = {lam2:.4f} => integer totality bound t_tot = {t_tot}")

    # Also for degree < 3 (after fixing Q(0) = c0), 2*ell+1 = 3 <= n-1 = 3 still gives exact same 2x2 matrix on m=4!
    polys = list(itertools.product(range(p), repeat=n))
    subsets = list(itertools.combinations(range(p), r))
    # Exhaustively check ALL 10^4 = 10,000 OPI instances on Y={1,2,3,4} with |S_i|=2!
    all_ok = True
    all_c0_ok = True
    min_seen = 999
    min_c0_seen = 999
    # Precompute evaluations grouped by c0 = Q(0) = coeffs[0]
    by_c0 = {c0: [] for c0 in range(p)}
    for coeffs in polys:
        ev = [sum(coeffs[d] * (y ** d) for d in range(n)) % p for y in Y]
        by_c0[coeffs[0]].append(ev)

    for cfg in itertools.product(subsets, repeat=m):
        sets = [set(s) for s in cfg]
        for c0 in range(p):
            best_c0 = max(sum(1 for i in range(m) if ev[i] in sets[i]) for ev in by_c0[c0])
            if best_c0 < min_c0_seen:
                min_c0_seen = best_c0
            if best_c0 < t_tot:
                all_c0_ok = False
        best_all = max(
            max(sum(1 for i in range(m) if ev[i] in sets[i]) for ev in by_c0[c0])
            for c0 in range(p)
        )
        if best_all < min_seen:
            min_seen = best_all
        if best_all < t_tot:
            all_ok = False

    print(f"  Checked ALL {len(subsets)**m} instances: all_OPT >= {t_tot}? {all_ok} (min OPT = {min_seen});")
    print(f"  For EVERY c0 in F_5, exists Q with Q(0)=c0 and val(Q) >= {t_tot}? {all_c0_ok} (min over all (cfg, c0) = {min_c0_seen})!")

    print("\n3. Verifying Heisenberg H_3(F_p) canonical generator formula for prime p=7:")
    p = 7
    def mult(g1, g2):
        x1, y1, z1 = g1
        x2, y2, z2 = g2
        return ((x1 + x2) % p, (y1 + y2) % p, (z1 + z2 + x1 * y2) % p)

    def power(g, k):
        res = (0, 0, 0)
        for _ in range(k):
            res = mult(res, g)
        return res

    def canonical_gen(h):
        x, y, z = h
        assert h != (0, 0, 0)
        if x != 0:
            inv = pow(x, p - 2, p)
            return ((1, (inv * y) % p, (inv * z + (inv * (inv - 1) // 2) * x * y) % p), power(h, inv))
        elif y != 0:
            inv = pow(y, p - 2, p)
            return ((0, 1, (inv * z) % p), power(h, inv))
        else:
            inv = pow(z, p - 2, p)
            return ((0, 0, 1), power(h, inv))

    # Check every cyclic subgroup of order p in H_3(F_7) has a unique canonical generator independent of chosen generator!
    seen_subgroups = set()
    for x in range(p):
        for y in range(p):
            for z in range(p):
                h = (x, y, z)
                if h == (0, 0, 0):
                    continue
                assert power(h, p) == (0, 0, 0)
                sub = frozenset(power(h, k) for k in range(p))
                seen_subgroups.add(sub)
                cans = set()
                for g in sub:
                    if g == (0, 0, 0):
                        continue
                    c_formula, c_pow = canonical_gen(g)
                    assert c_formula == c_pow, f"Mismatch: {c_formula} != {c_pow}"
                    cans.add(c_formula)
                assert len(cans) == 1, f"Non-unique canonical generator: {cans}"
    print(f"  Verified all {len(seen_subgroups)} order-7 subgroups of H_3(F_7) (expected p^2+p+1 = {p*p+p+1}): 100% unique canonical generator!")

if __name__ == "__main__":
    verify_sine_bound_and_opi()
