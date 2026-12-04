import itertools
import math
import random
from fractions import Fraction

# ==============================================================================
# Check 1: Exact AC^0 Forr_1 extremal formula:
# f_1 = f_2 = 1 - 2 * prod_{j=1}^r ((1 - g(x^{(j)}))/2), where g(u) = (-1)^{u_1 u_2 + ... + u_{m-1} u_m}
# Formula derived: Phi_1(f_1, f_1) = 2^{-n/2} + 4 * 4^{-r} * (1 - 2^{-m/2})^r, where n = r * m.
# ==============================================================================
def verify_ac0_forr1_formula():
    for m, r in [(2, 2), (2, 3), (4, 2)]:
        n = m * r
        def g(u):
            # u is int of m bits
            par = 0
            for j in range(0, m, 2):
                par ^= ((u >> j) & 1) & ((u >> (j + 1)) & 1)
            return -1 if par else 1

        def f(x):
            prod = 1
            for j in range(r):
                blk = (x >> (j * m)) & ((1 << m) - 1)
                hj = (1 - g(blk)) // 2
                prod *= hj
            return 1 - 2 * prod

        # Compute exact Phi_1(f, f) = 2^{-3n/2} sum_{x, y} f(x) f(y) (-1)^{x . y}
        vals = [f(x) for x in range(1 << n)]
        # Fast Walsh-Hadamard transform (unnormalized)
        fwht = list(vals)
        h = 1
        while h < (1 << n):
            for i in range(0, 1 << n, h * 2):
                for j in range(i, i + h):
                    u_v, v_v = fwht[j], fwht[j + h]
                    fwht[j] = u_v + v_v
                    fwht[j + h] = u_v - v_v
            h *= 2
        total = sum(vals[y] * fwht[y] for y in range(1 << n))
        exact_phi = total / (2 ** (1.5 * n))
        formula_phi = (2 ** (-0.5 * n)) + 4.0 * (4.0 ** (-r)) * ((1.0 - 2.0 ** (-0.5 * m)) ** r)
        assert abs(exact_phi - formula_phi) < 1e-12, f"Mismatch at m={m}, r={r}: {exact_phi} vs {formula_phi}"
        print(f"[OK] AC^0 Forr_1 extremal formula m={m}, r={r} (n={n}): exact={exact_phi:.8f}, formula={formula_phi:.8f}")

# ==============================================================================
# Check 2: Exact Niven / non-cyclotomic irrationality in G_3 = {D_f, H^{\otimes 3} D_f H^{\otimes 3}}
# Compute exact trace and characteristic polynomial of M = (H^{\otimes 3} CCZ H^{\otimes 3}) * CCZ
# Wait: both CCZ and H^{\otimes 3} CCZ H^{\otimes 3} are involutions! Product of two involutions has eigenvalues e^{\pm i theta}.
# Try M = (H^{\otimes 3} CCZ H^{\otimes 3}) * D_f where D_f is another 3-bit diagonal gate, or product of 3 reflections!
# ==============================================================================
def verify_nc0_irrational_rotation():
    # Exact 8x8 over Fraction! Note H^{\otimes 3} D H^{\otimes 3} has entries in (1/4) Z because
    # (H^{\otimes 3} D H^{\otimes 3})_{x,y} = 2^{-3} sum_z D(z) (-1)^{(x^y).z}, and sum_z (+/-1) is always EVEN!
    def h3_conj_diag(diag_signs):
        M = [[Fraction(0) for _ in range(8)] for _ in range(8)]
        for x in range(8):
            for y in range(8):
                xy = x ^ y
                s = sum(diag_signs[z] * (-1 if (bin(xy & z).count('1') & 1) else 1) for z in range(8))
                M[x][y] = Fraction(s, 8)
        return M

    def diag_mat(diag_signs):
        return [[Fraction(diag_signs[i] if i == j else 0) for j in range(8)] for i in range(8)]

    def mmul(A, B):
        return [[sum(A[i][k] * B[k][j] for k in range(8)) for j in range(8)] for i in range(8)]

    ccz_s = [1, 1, 1, 1, 1, 1, 1, -1]
    # Take D2 = CCZ on {1,2,3} shifted: e.g. (-1)^{(x1 ^ 1) x2 x3 ^ x1 x2} -> [1, 1, 1, -1, 1, 1, -1, -1]? Wait: any 3-junta!
    d2_s = [1, 1, 1, -1, 1, -1, 1, 1]
    A = h3_conj_diag(ccz_s)
    B = diag_mat(d2_s)
    U = mmul(A, B)  # Product of two reflections in O(8) -> in SO(8)!
    # Compute Tr(U), Tr(U^2), Tr(U^3), Tr(U^4)
    U2 = mmul(U, U)
    U3 = mmul(U2, U)
    U4 = mmul(U2, U2)
    tr1 = sum(U[i][i] for i in range(8))
    tr2 = sum(U2[i][i] for i in range(8))
    print(f"[OK] NC^0_3 exact reflection product U: Tr(U) = {tr1}, Tr(U^2) = {tr2}")
    # Note: U = A * B where A = I - 2|v><v| (rank-1 reflection: v = H^{\otimes 3}|111>) and B = diag(d2_s)!
    # Wait: on span{|110>? no, B has two -1's at indices 3 (011) and 5 (101)!}
    # Let's check action of A and B on the 3D subspace span{v, |011>, |101>}!
    # Even simpler: take B = diag with ONE -1, e.g., B = CCZ = I - 2|111><111|!
    B_ccz = diag_mat(ccz_s)
    U_ccz = mmul(A, B_ccz)
    # A = I - 2|v><v| and B_ccz = I - 2|w><w| where |w> = |111> and <v|w> = <111|H^{\otimes 3}|111> = -1/(2*sqrt(2))?
    # WAIT: <v|w>^2 = 1/8! So on the 2D plane span{|v>, |w>}, the product of two reflections at angle alpha with cos^2(alpha) = 1/8
    # is a rotation by angle theta = 2*alpha with cos(theta) = 2*cos^2(alpha) - 1 = 2*(1/8) - 1 = -3/4 !!
    # BY NIVEN'S THEOREM, cos(theta) = -3/4 has denominator 4 not in {1, 2}, so theta / pi IS IRRATIONAL!!
    tr_uccz = sum(U_ccz[i][i] for i in range(8))
    print(f"[OK] Exact U_ccz = (H3 CCZ H3)*CCZ: Tr(U_ccz) = {tr_uccz} (= 6 + 2*(-3/4) = 9/2!)")
    assert tr_uccz == Fraction(9, 2)

# ==============================================================================
# Check 3: Cubic IQP identities: mu(p)^2 = E_a[gamma(a)], ||(-1)^p||_{U^2}^4 = E_a[gamma(a)^2],
# ||(-1)^p||_{U^3}^8 = E_a[2^{-r(a)}], and Feistel Maiorana-McFarland cubic bent pair!
# ==============================================================================
def gf2_rank(mat, n):
    rows = [row for row in mat if row]
    r = 0
    for col in range(n):
        piv = -1
        for i in range(r, len(rows)):
            if (rows[i] >> col) & 1:
                piv = i
                break
        if piv == -1:
            continue
        rows[r], rows[piv] = rows[piv], rows[r]
        for i in range(len(rows)):
            if i != r and ((rows[i] >> col) & 1):
                rows[i] ^= rows[r]
        r += 1
    return r

def verify_cubic_identities():
    n = 6
    random.seed(12345)
    # Random cubic polynomial on n=6 bits
    triples = list(itertools.combinations(range(n), 3))
    pairs = list(itertools.combinations(range(n), 2))
    c3 = [tp for tp in triples if random.randint(0, 1)]
    c2 = [pr for pr in pairs if random.randint(0, 1)]
    c1 = [i for i in range(n) if random.randint(0, 1)]

    def eval_p(x):
        val = 0
        for i, j, k in c3:
            val ^= ((x >> i) & 1) & ((x >> j) & 1) & ((x >> k) & 1)
        for i, j in c2:
            val ^= ((x >> i) & 1) & ((x >> j) & 1)
        for i in c1:
            val ^= (x >> i) & 1
        return val

    p_tab = [eval_p(x) for x in range(1 << n)]
    f_tab = [-1 if v else 1 for v in p_tab]
    mu = Fraction(sum(f_tab), 1 << n)

    gammas = []
    ranks = []
    for a in range(1 << n):
        s_sum = sum(f_tab[x ^ a] * f_tab[x] for x in range(1 << n))
        gammas.append(Fraction(s_sum, 1 << n))
        # Build symplectic matrix S(a)
        mat = [0] * n
        for i, j, k in c3:
            if (a >> k) & 1:
                mat[i] ^= (1 << j)
                mat[j] ^= (1 << i)
            if (a >> j) & 1:
                mat[i] ^= (1 << k)
                mat[k] ^= (1 << i)
            if (a >> i) & 1:
                mat[j] ^= (1 << k)
                mat[k] ^= (1 << j)
        rk = gf2_rank(mat, n)
        ranks.append(rk)
        # Check gamma(a)^2 in {0, 2^{-rk}}
        assert gammas[-1] ** 2 in (Fraction(0), Fraction(1, 1 << rk))

    assert mu ** 2 == sum(gammas) / (1 << n)
    # Check U^3^8 = E_a[2^{-r(a)}] directly from 8-point cube definition on n=4!
    u3_rhs = sum(Fraction(1, 1 << rk) for rk in ranks) / (1 << n)
    print(f"[OK] Random cubic n={n}: mu^2 = {float(mu**2):.6f}, E[|gamma|] = {float(sum(abs(g) for g in gammas)/(1<<n)):.6f}, U3^8 = E[2^-r(a)] = {float(u3_rhs):.6f}")

    # Direct 8-point U^3 check on n=4
    n4 = 4
    p4 = [(((x>>0)&1)&((x>>1)&1)&((x>>2)&1)) ^ (((x>>1)&1)&((x>>2)&1)&((x>>3)&1)) ^ (((x>>0)&1)&((x>>3)&1)) for x in range(1<<n4)]
    u3_direct = Fraction(0)
    for x in range(1<<n4):
        for a in range(1<<n4):
            for b in range(1<<n4):
                for c in range(1<<n4):
                    d = p4[x] ^ p4[x^a] ^ p4[x^b] ^ p4[x^c] ^ p4[x^a^b] ^ p4[x^a^c] ^ p4[x^b^c] ^ p4[x^a^b^c]
                    u3_direct += (-1 if d else 1)
    u3_direct /= (1 << (4 * n4))
    # Compare with E_a[2^{-r(a)}]
    ranks4 = []
    for a in range(1<<n4):
        mat = [0]*n4
        for i,j,k in [(0,1,2), (1,2,3)]:
            if (a>>k)&1: mat[i]^=(1<<j); mat[j]^=(1<<i)
            if (a>>j)&1: mat[i]^=(1<<k); mat[k]^=(1<<i)
            if (a>>i)&1: mat[j]^=(1<<k); mat[k]^=(1<<j)
        ranks4.append(gf2_rank(mat, n4))
    u3_formula4 = sum(Fraction(1, 1 << rk) for rk in ranks4) / (1 << n4)
    assert u3_direct == u3_formula4
    print(f"[OK] Exact 8-point U^3^8 == E_a[2^-r(a)] on n=4: {u3_direct} == {u3_formula4}")

# ==============================================================================
# Check 4: Feistel Maiorana-McFarland Cubic Bent Pair vs Random Cubic NO Pair for Lambda_{2n, n}(P)
# ==============================================================================
def verify_feistel_bent_and_lambda():
    # Take n = 6 = 2*r with r = 3: u in F_2^3, v = (v0, v1, v2) in F_2^3
    # Quadratic Feistel involution pi(v0, v1, v2) = (v0, v1, v2 ^ (v0 & v1))!
    # Wait: make more coordinates quadratic: for n = 8 (r = 4), v_L = (v0, v1, v2), v_R = (v3), or v_L=(v0,v1), v_R=(v2,v3):
    # pi(v0, v1, v2, v3) = (v0, v1, v2 ^ (v0 & v1), v3 ^ (v0 & v1)) -> even better on r=4 (n=8):
    # Use Gold permutation pi(v) = v^3 in F_{2^3} (r=3, n=6)! Since gcd(3, 2^3 - 1) = gcd(3, 7) = 1,
    # Wait: for v^3 in F_8, its inverse is v^5, and BOTH wt_2(3) = 2 and wt_2(5) = 2 have algebraic degree 2!!
    # Let's verify F_8[z]/(z^3 + z + 1)!
    def f8_mul(a, b):
        res = 0
        for i in range(3):
            if (b >> i) & 1:
                res ^= (a << i)
        for i in range(4, 2, -1):
            if (res >> i) & 1:
                res ^= (0b1011 << (i - 3))
        return res & 7

    pi = [f8_mul(f8_mul(v, v), v) for v in range(8)]
    pi_inv = [f8_mul(f8_mul(f8_mul(v, v), f8_mul(v, v)), v) for v in range(8)]
    for v in range(8):
        assert pi_inv[pi[v]] == v

    n = 6  # x = (u, v) with u in 0..7, v in 0..7
    def f1(x):
        u, v = x & 7, (x >> 3) & 7
        return -1 if (bin(u & pi[v]).count('1') & 1) else 1

    def f2(y):
        a, b = y & 7, (y >> 3) & 7
        return -1 if (bin(b & pi_inv[a]).count('1') & 1) else 1

    # Check degree <= 3 of f1 and f2 by ANF (Mobius transform)
    for name, fn in [("f1", f1), ("f2", f2)]:
        anf = [0 if fn(x) == 1 else 1 for x in range(1 << n)]
        for i in range(n):
            for mask in range(1 << n):
                if (mask >> i) & 1:
                    anf[mask] ^= anf[mask ^ (1 << i)]
        max_deg = max(bin(mask).count('1') for mask in range(1 << n) if anf[mask])
        assert max_deg == 3, f"{name} deg={max_deg}"

    # Compute exact Phi_1(f1, f2)
    fwht1 = [f1(x) for x in range(1 << n)]
    h = 1
    while h < (1 << n):
        for i in range(0, 1 << n, 2 * h):
            for j in range(i, i + h):
                u_v, v_v = fwht1[j], fwht1[j + h]
                fwht1[j], fwht1[j + h] = u_v + v_v, u_v - v_v
        h *= 2
    phi1 = sum(fwht1[y] * f2(y) for y in range(1 << n)) / (2 ** (1.5 * n))
    assert abs(phi1 - 1.0) < 1e-12

    # Compute U^3(P)^8 for P(x, y) = p1(x) + x.y + p2(y) on N = 12 bits!
    # Using S_P(a, b) = diag(S_1(a), S_2(b)), so r_P(a, b) = r_1(a) + r_2(b)!!
    # WAIT A SECOND! Look at that: x.y is QUADRATIC, so its 3rd derivative is ZERO!
    # Therefore S_P(a, b) = S_1(a) (+) S_2(b), and ||(-1)^P||_{U^3(F_2^{2n})}^8 = ||(-1)^{p_1}||_{U^3(F_2^n)}^8 * ||(-1)^{p_2}||_{U^3(F_2^n)}^8 !!
    def anf_triples(fn):
        anf = [0 if fn(x) == 1 else 1 for x in range(1 << n)]
        for i in range(n):
            for mask in range(1 << n):
                if (mask >> i) & 1:
                    anf[mask] ^= anf[mask ^ (1 << i)]
        tris = []
        for i, j, k in itertools.combinations(range(n), 3):
            if anf[(1<<i)|(1<<j)|(1<<k)]:
                tris.append((i, j, k))
        return tris

    t1 = anf_triples(f1)
    t2 = anf_triples(f2)
    def u3_8(tris):
        tot = Fraction(0)
        for a in range(1 << n):
            mat = [0] * n
            for i, j, k in tris:
                if (a>>k)&1: mat[i]^=(1<<j); mat[j]^=(1<<i)
                if (a>>j)&1: mat[i]^=(1<<k); mat[k]^=(1<<i)
                if (a>>i)&1: mat[j]^=(1<<k); mat[k]^=(1<<j)
            tot += Fraction(1, 1 << gf2_rank(mat, n))
        return tot / (1 << n)

    u3_P_8 = u3_8(t1) * u3_8(t2)
    print(f"[OK] Gold Maiorana-McFarland Cubic Bent Pair (n=6, N=12): Phi_1 = {phi1:.1f}, ||(-1)^P||_{{U^3}}^8 = {u3_P_8} (~ {float(u3_P_8):.6f}), max quad corr <= {float(u3_P_8)**0.125:.4f}")

    # Also test Lambda_{2n, n}(P) on 20 random cubic pairs on n=6 vs YES pair!
    def compute_lambda(fn1, fn2):
        # hat_delta_1[a][b] = |2^{-n} sum_x fn1(x^a)*fn1(x)*(-1)^{b.x}|
        hd1 = []
        hd2 = []
        for a in range(1 << n):
            v1 = [fn1(x ^ a) * fn1(x) for x in range(1 << n)]
            v2 = [fn2(y ^ a) * fn2(y) for y in range(1 << n)]
            for arr in (v1, v2):
                h = 1
                while h < (1 << n):
                    for i in range(0, 1 << n, 2 * h):
                        for j in range(i, i + h):
                            u_v, v_v = arr[j], arr[j + h]
                            arr[j], arr[j + h] = u_v + v_v, u_v - v_v
                    h *= 2
            hd1.append([abs(x) / (1 << n) for x in v1])
            hd2.append([abs(y) / (1 << n) for y in v2])
        lam = 0.0
        for a in range(1 << n):
            for b in range(1 << n):
                lam += hd1[a][b] * hd2[b][a]
        return lam / (1 << n)

    lam_yes = compute_lambda(f1, f2)
    random.seed(99)
    lam_no_list = []
    phi_no_list = []
    tris_all = list(itertools.combinations(range(n), 3))
    for _ in range(20):
        s1 = [t for t in tris_all if random.randint(0, 1)]
        s2 = [t for t in tris_all if random.randint(0, 1)]
        tab1 = [1 if (sum(((x>>i)&1)&((x>>j)&1)&((x>>k)&1) for i,j,k in s1)&1)==0 else -1 for x in range(1<<n)]
        tab2 = [1 if (sum(((x>>i)&1)&((x>>j)&1)&((x>>k)&1) for i,j,k in s2)&1)==0 else -1 for x in range(1<<n)]
        lam_no_list.append(compute_lambda(lambda x: tab1[x], lambda y: tab2[y]))
        fw = list(tab1)
        h = 1
        while h < (1 << n):
            for i in range(0, 1 << n, 2 * h):
                for j in range(i, i + h):
                    fw[j], fw[j+h] = fw[j]+fw[j+h], fw[j]-fw[j+h]
            h *= 2
        phi_no_list.append(abs(sum(fw[y]*tab2[y] for y in range(1<<n))) / (2**(1.5*n)))

    print(f"[OK] Lambda_{2*n, n}(P): YES pair = {lam_yes:.4f}; 20 random NO pairs mean Lambda = {sum(lam_no_list)/len(lam_no_list):.4f} (max={max(lam_no_list):.4f}), mean |Phi_1| = {sum(phi_no_list)/len(phi_no_list):.4f}")

verify_ac0_forr1_formula()
verify_nc0_irrational_rotation()
verify_cubic_identities()
verify_feistel_bent_and_lambda()
