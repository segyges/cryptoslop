"""
Exact algebraic & number-theoretic verification script for Branch 16:
`16-algebraic-product-formula-and-crt-attack-on-shor`
Uses ONLY Python 3 standard library (`fractions`, `math`, `itertools`).
"""

import math
import itertools
from fractions import Fraction


def poly_mod_mul(a, b, mod_poly, N):
    """Multiply polynomials a, b in (Z/NZ)[T] / (mod_poly(T)), monic mod_poly."""
    deg = len(mod_poly) - 1
    res = [0] * (len(a) + len(b) - 1)
    for i, ca in enumerate(a):
        if ca:
            for j, cb in enumerate(b):
                res[i + j] = (res[i + j] + ca * cb) % N
    for k in range(len(res) - 1, deg - 1, -1):
        coeff = res[k] % N
        if coeff:
            for j in range(deg + 1):
                res[k - deg + j] = (res[k - deg + j] - coeff * mod_poly[j]) % N
    return [c % N for c in res[:deg]]


def det_mod_p(mat, p):
    """Exact determinant of d x d matrix over F_p."""
    d = len(mat)
    A = [[x % p for x in row] for row in mat]
    det = 1
    for col in range(d):
        piv = None
        for r in range(col, d):
            if A[r][col] % p != 0:
                piv = r
                break
        if piv is None:
            return 0
        if piv != col:
            A[col], A[piv] = A[piv], A[col]
            det = (-det) % p
        det = (det * A[col][col]) % p
        inv = pow(A[col][col], p - 2, p)
        for r in range(col + 1, d):
            factor = (A[r][col] * inv) % p
            if factor:
                for c in range(col, d):
                    A[r][c] = (A[r][c] - factor * A[col][c]) % p
    return det % p


def det_over_Q(mat):
    """Exact determinant over Q using fractions.Fraction."""
    d = len(mat)
    A = [[Fraction(x) for x in row] for row in mat]
    det = Fraction(1)
    for col in range(d):
        piv = None
        for r in range(col, d):
            if A[r][col] != 0:
                piv = r
                break
        if piv is None:
            return Fraction(0)
        if piv != col:
            A[col], A[piv] = A[piv], A[col]
            det = -det
        det *= A[col][col]
        inv = Fraction(1, 1) / A[col][col]
        for r in range(col + 1, d):
            factor = A[r][col] * inv
            if factor != 0:
                for c in range(col, d):
                    A[r][c] -= factor * A[col][c]
    return det


def rank_over_Q(mat):
    """Exact matrix rank over Q (hence over C!) using fractions.Fraction."""
    rows = len(mat)
    cols = len(mat[0])
    A = [[Fraction(x) for x in row] for row in mat]
    r = 0
    for col in range(cols):
        piv = None
        for i in range(r, rows):
            if A[i][col] != 0:
                piv = i
                break
        if piv is None:
            continue
        A[r], A[piv] = A[piv], A[r]
        inv = Fraction(1, 1) / A[r][col]
        for c in range(col, cols):
            A[r][c] *= inv
        for i in range(rows):
            if i != r and A[i][col] != 0:
                factor = A[i][col]
                for c in range(col, cols):
                    A[i][c] -= factor * A[r][c]
        r += 1
        if r == rows:
            break
    return r


def rank_over_F2(mat):
    """Exact matrix rank over F_2 using bitmasks."""
    cols = len(mat[0])
    basis = {}
    for row in mat:
        mask = 0
        for j, v in enumerate(row):
            if v & 1:
                mask |= (1 << j)
        while mask:
            lsb = mask & -mask
            b = lsb.bit_length() - 1
            if b in basis:
                mask ^= basis[b]
            else:
                basis[b] = mask
                break
    return len(basis)


def mult_matrix_in_quotient(u, mod_poly, N):
    """Matrix of multiplication by u(T) in (Z/NZ)[T]/(mod_poly(T))."""
    d = len(mod_poly) - 1
    cols = []
    for j in range(d):
        ej = [0] * d
        ej[j] = 1
        cols.append(poly_mod_mul(u, ej, mod_poly, N))
    return [[cols[j][i] for j in range(d)] for i in range(d)]


def ring_qft_product(a, zeta, m, mod_poly, N):
    """Compute prod_{i=0}^{m-1} (1 + a^{2^i} zeta^{2^i}) in A."""
    d = len(mod_poly) - 1
    one = [1] + [0] * (d - 1)
    prod_val = list(one)
    cur_a = a % N
    cur_z = list(zeta)
    for _ in range(m):
        term = [(one[k] + cur_a * cur_z[k]) % N for k in range(d)]
        prod_val = poly_mod_mul(prod_val, term, mod_poly, N)
        cur_a = (cur_a * cur_a) % N
        cur_z = poly_mod_mul(cur_z, cur_z, mod_poly, N)
    return prod_val


def verify_theorem_1():
    print("=== THEOREM 1 VERIFICATION ===")
    # 1a. Verify exact Pi-Sigma multilinear formula and Ring-QFT contraction
    p, q = 23, 47  # safe primes: p = 2*11 + 1, q = 2*23 + 1
    N = p * q      # 1081
    a = 2          # ord_23(2) = 11, ord_47(2) = 23 => ord_1081(2) = 253
    m = 8
    # Check F_{N,a}(x) == a^x mod N for all x in {0,1}^m
    powers = [pow(a, 1 << i, N) for i in range(m)]
    for x in range(1 << m):
        bits = [(x >> i) & 1 for i in range(m)]
        val_formula = 1
        for i in range(m):
            val_formula = (val_formula * (1 + (powers[i] - 1) * bits[i])) % N
        assert val_formula == pow(a, x, N)

    # Check Ring-QFT sum == O(m) product in A = (Z/NZ)[T]/(T^3 - T + 1) (non-cyclotomic)
    mod_poly = [1, N - 1, 0, 1]  # 1 - T + T^3
    zeta = [2, 3, 5]
    direct_sum = [0, 0, 0]
    zeta_pow = [1, 0, 0]
    for x in range(1 << m):
        ax = pow(a, x, N)
        for k in range(3):
            direct_sum[k] = (direct_sum[k] + ax * zeta_pow[k]) % N
        zeta_pow = poly_mod_mul(zeta_pow, zeta, mod_poly, N)
    fast_prod = ring_qft_product(a, zeta, m, mod_poly, N)
    assert direct_sum == fast_prod, f"{direct_sum} != {fast_prod}"
    print(f"[OK] Exact Pi-Sigma formula & O(m) Ring-QFT contraction verified on N={N}, m={m}.")

    # 1b. Exhaustive Sylow-2 / Artinian characterization over F_p[T]/(g(T))
    # Test ramified/reducible g(T) = (T - 2)^2 * (T^2 + 1) over p = 7 (where T^2+1 is irred mod 7!)
    p_test = 7
    # (T^2 - 4T + 4)(T^2 + 1) = T^4 - 4T^3 + 5T^2 - 4T + 4
    g_test = [4, (-4) % p_test, 5, (-4) % p_test, 1]
    a_test = 3  # primitive root mod 7, order 6 (odd part 3)
    m_test = 6
    nonunit_count = 0
    for z0, z1, z2, z3 in itertools.product(range(p_test), repeat=4):
        z = [z0, z1, z2, z3]
        u = ring_qft_product(a_test, z, m_test, g_test, p_test)
        M_u = mult_matrix_in_quotient(u, g_test, p_test)
        is_nonunit = (det_mod_p(M_u, p_test) == 0)
        if is_nonunit:
            nonunit_count += 1
        # Maximal ideals of F_7[T]/((T-2)^2(T^2+1)):
        # m_1 = (T - 2) -> K_1 = F_7, z_bar_1 = z(2) mod 7
        # m_2 = (T^2 + 1) -> K_2 = F_7[i] (i^2 = -1), z_bar_2 = (z0 - z2) + (z1 - z3)*i
        zb1 = (z0 + 2 * z1 + 4 * z2 + 8 * z3) % p_test
        az1 = (a_test * zb1) % p_test
        cond1 = (az1 != 0 and az1 != 1 and pow(az1, 1 << m_test, p_test) == 1)

        re2 = (z0 - z2) % p_test
        im2 = (z1 - z3) % p_test
        # multiply by a_test in F_7[i]
        are, aim = (a_test * re2) % p_test, (a_test * im2) % p_test
        # square m_test times in F_7[i]
        cre, cim = are, aim
        for _ in range(m_test):
            cre, cim = (cre * cre - cim * cim) % p_test, (2 * cre * cim) % p_test
        cond2 = ((are, aim) != (0, 0) and (are, aim) != (1, 0) and (cre, cim) == (1, 0))

        assert is_nonunit == (cond1 or cond2)

    # Theoretical count: K_1 = F_7 has (7-1)_2 - 1 = 2 - 1 = 1 bad value;
    # K_2 = F_49 has (49-1)_2 - 1 = 16 - 1 = 15 bad values;
    # By CRT on F_7[T]/((T-2)^2) x F_49 (sizes 49 and 49):
    # prob(cond1) = 1/7, prob(cond2) = 15/49, independent!
    expected_nonunits = 7**4 - (7**2 - 7 * 1) * (49 - 15)
    assert nonunit_count == expected_nonunits
    print(f"[OK] Exhaustive Artinian/Sylow-2 theorem verified on ramified deg-4 F_7-algebra: "
          f"non-units = {nonunit_count}/{7**4} (exact match {expected_nonunits}).")

    # 1c. Verify Safe-Prime NTT collapse vs Pollard-(p-1)/Cyclotomic equivalence on N = 23*47 = 1081
    # Test dyadic cyclotomic rings Phi_{2^k}(T) = T^{2^{k-1}} + 1 for k = 1, 2, 3, 4
    for k in [1, 2, 3, 4]:
        deg = 1 << (k - 1) if k >= 1 else 1
        phi_2k = [1] + [0] * (deg - 1) + [1]
        zeta_T = [0, 1] + [0] * (deg - 2) if deg >= 2 else [N - 1]
        u = ring_qft_product(a, zeta_T, 12, phi_2k, N)
        M_u = mult_matrix_in_quotient(u, phi_2k, N)
        det_Z = int(det_over_Q(M_u)) % N
        assert math.gcd(det_Z, N) == 1
    # Test M = 11 (which explicitly divides p-1 = 22, i.e., Pollard p-1 / cyclotomic hit):
    # Phi_11(T) = 1 + T + ... + T^10, zeta = T^j for j=1..10: one of them cancels ord_23(2)=11!
    phi_11 = [1] * 11
    hits_p = []
    for j in range(1, 11):
        # T^j mod Phi_11
        zj = [0] * 10
        if j < 10:
            zj[j] = 1
        else:
            zj = [N - 1] * 10
        u = ring_qft_product(a, zj, 12, phi_11, N)
        M_u = mult_matrix_in_quotient(u, phi_11, N)
        det_Z = int(det_over_Q(M_u)) % N
        g_val = math.gcd(det_Z, N)
        if g_val == p:
            hits_p.append(j)
    # Wait: even at a*zeta = 1 mod p, Sigma_m = 2^m != 0 mod p! Let's check why hits_p works ONLY if
    # we ALSO match an element of order 2 mod p (i.e. -1 mod p), which needs zeta to have order 22, NOT 11!!
    # Let's check both M=11 (odd order!) and M=22 (even order -T^j)!
    hits_22 = []
    for j in range(1, 11):
        zj = [0] * 10
        if j < 10:
            zj[j] = N - 1  # -T^j has order 22!
        else:
            zj = [1] * 10
        u = ring_qft_product(a, zj, 12, phi_11, N)
        M_u = mult_matrix_in_quotient(u, phi_11, N)
        det_Z = int(det_over_Q(M_u)) % N
        if math.gcd(det_Z, N) == p:
            hits_22.append(j)
    assert len(hits_p) == 0 and len(hits_22) == 10
    print(f"[OK] Constructive-interference blindness & cyclotomic splitting verified on N=1081 (23*47): "
          f"M=11 (+T^j, az=+1) gives {len(hits_p)}/10 hits (since 2^m != 0 mod 23!), "
          f"while M=22 (-T^j, az=-1 of order 2 in one maximal ideal of F_23[T]/(Phi_11)) "
          f"gives {len(hits_22)}/10 hits -> p=23!")

    # 1d. Verify unconditional LTE Sylow-2 density bound ((p^f - 1)_2 - 1)/p^f <= (2p+1)/p^2 < 3/p for all f >= 2
    primes = [x for x in range(3, 200, 2) if all(x % d != 0 for d in range(3, int(x**0.5) + 1, 2))]
    for pr in primes:
        for f in range(2, 13):
            val = pr**f - 1
            two_part = val & -val
            lhs = Fraction(two_part - 1, pr**f)
            rhs = Fraction(2 * pr + 1, pr**2)
            assert lhs <= rhs < Fraction(3, pr)
    print(f"[OK] Unconditional LTE Sylow-2 bound ((p^f-1)_2 - 1)/p^f <= (2p+1)/p^2 < 3/p verified "
          f"for all odd primes p < 200 and f = 2..12.")


def verify_theorem_2():
    print("\n=== THEOREM 2 VERIFICATION ===")
    # 2a. Verify Exact CRT Single-Carry Formula and LSB F_2 Threshold Formula
    for (p, q, a) in [(7, 11, 4), (7, 23, 2), (11, 23, 4)]:
        N = p * q
        q_inv_p = pow(q, -1, p)
        p_inv_q = pow(p, -1, q)
        for x in range(N):
            lift = pow(a, x, N)
            alpha = (q_inv_p * pow(a, x, p)) % p
            beta = (p_inv_q * pow(a, x, q)) % q
            carry = 1 if (q * alpha + p * beta > N) else 0
            assert q * alpha + p * beta != N
            assert lift == q * alpha + p * beta - N * carry
            assert (lift & 1) == ((alpha + beta + carry) & 1)
    print("[OK] Exact CRT single-carry identity Lift_Z(a^x mod N) = q*alpha + p*beta - N*C "
          "and LSB = (alpha + beta + C) mod 2 verified.")

    # 2b. Verify Exact Rank Explosion on Safe-Prime Composite N = 7 * 11 = 77
    # p=7 (p'=3), q=11 (q'=5), a=4 has exact odd order r = p'*q' = 15!
    p, q, a = 7, 11, 4
    N = p * q  # 77, n = ceil(log2(77)) = 7
    r = 15
    assert pow(a, r, N) == 1 and pow(a, 3, N) != 1 and pow(a, 5, N) != 1
    n = 7
    m = 2 * n  # 14, K_L = K_H = 128 > N > r
    K = 1 << n  # 128

    M_ind = [[1 if pow(a, xL + K * xH, N) == 1 else 0 for xH in range(K)] for xL in range(K)]
    M_lift = [[pow(a, xL + K * xH, N) for xH in range(K)] for xL in range(K)]
    M_lsb = [[pow(a, xL + K * xH, N) & 1 for xH in range(K)] for xL in range(K)]

    # Over Z/NZ, M_lift mod N is a^{xL} * (a^K)^{xH} mod N -> rank 1 over Z/NZ!
    u_vec = [pow(a, xL, N) for xL in range(K)]
    v_vec = [pow(pow(a, K, N), xH, N) for xH in range(K)]
    for xL in range(K):
        for xH in range(K):
            assert M_lift[xL][xH] == (u_vec[xL] * v_vec[xH]) % N

    rk_ind_Q = rank_over_Q(M_ind)
    rk_ind_F2 = rank_over_F2(M_ind)
    rk_lift_Q = rank_over_Q(M_lift)
    rk_lsb_Q = rank_over_Q(M_lsb)
    rk_lsb_F2 = rank_over_F2(M_lsb)
    lower_bound = (3 - 1) * (5 - 1) + 1  # (p'-1)(q'-1) + 1 = 9
    assert rk_ind_Q == r and rk_ind_F2 == r
    assert rk_lift_Q >= lower_bound and rk_lsb_Q >= lower_bound
    print(f"[OK] Balanced-cut (128x128) exact ranks for N=77, a=4 (r=15, bound >= {lower_bound}):")
    print(f"     rank_{{Z/NZ}}(F_{{N,a}}) = 1")
    print(f"     rank_C(M_ind) = {rk_ind_Q}, rank_F2(M_ind) = {rk_ind_F2}")
    print(f"     rank_C(M_Lift) = {rk_lift_Q}/{r}, rank_C(M_lsb) = {rk_lsb_Q}/{r}, rank_F2(M_lsb) = {rk_lsb_F2}/{r}")

    # Also test Prime Order r = 23 on N = 7 * 47 = 329 (a = 4^3 mod 329 has prime order 23!)
    p2, q2 = 7, 47
    N2 = p2 * q2  # 329
    a2 = pow(4, 3, N2)  # 1 mod 7, order 23 mod 47 -> exact prime order r2 = 23
    r2 = 23
    assert pow(a2, r2, N2) == 1 and a2 != 1
    K2 = 32  # > 23 (corresponds to m=10, k=5)
    M2_lift = [[pow(a2, xL + K2 * xH, N2) for xH in range(K2)] for xL in range(K2)]
    M2_lsb = [[pow(a2, xL + K2 * xH, N2) & 1 for xH in range(K2)] for xL in range(K2)]
    rk2_lift = rank_over_Q(M2_lift)
    rk2_lsb_Q = rank_over_Q(M2_lsb)
    rk2_lsb_F2 = rank_over_F2(M2_lsb)
    assert rk2_lift == r2 and rk2_lsb_Q == r2
    print(f"[OK] Prime-order exact full rank verified on N=329, r=23: "
          f"rank_C(M_Lift) = {rk2_lift}/23, rank_C(M_lsb) = {rk2_lsb_Q}/23, rank_F2(M_lsb) = {rk2_lsb_F2}/23.")

    # Also test Regime B (r > 2^{m/2}): N = 11 * 23 = 253 (n=8, m=8, K=16, r = 5*11 = 55 > 16)
    N3, a3, r3 = 11 * 23, 4, 55
    K3 = 16  # m=8, k=4 -> 16 x 16 matrix
    M3_ind = [[1 if pow(a3, xL + K3 * xH, N3) == 1 else 0 for xH in range(K3)] for xL in range(K3)]
    M3_lift = [[pow(a3, xL + K3 * xH, N3) for xH in range(K3)] for xL in range(K3)]
    M3_lsb = [[pow(a3, xL + K3 * xH, N3) & 1 for xH in range(K3)] for xL in range(K3)]
    expected_ind_B = sum(1 for x in range(256) if x % r3 == 0)  # ceil(256/55) = 5
    assert rank_over_Q(M3_ind) == expected_ind_B
    print(f"[OK] Regime B (m=8, K=16 < r=55 on N=253): "
          f"rank_C(M_ind) = {rank_over_Q(M3_ind)} (exact match {expected_ind_B}), "
          f"rank_C(M_Lift) = {rank_over_Q(M3_lift)}/16, "
          f"rank_C(M_lsb) = {rank_over_Q(M3_lsb)}/16, rank_F2(M_lsb) = {rank_over_F2(M3_lsb)}/16.")

    # 2c. Exact multilinear polynomial degree via Mobius transform on {0,1}^m (m=10, N=77, a=4)
    m_deg = 10
    for name, fn in [("Lift_Z", lambda x: pow(4, x, 77)),
                     ("lsb", lambda x: pow(4, x, 77) & 1),
                     ("ind_1", lambda x: 1 if pow(4, x, 77) == 1 else 0)]:
        coeffs = [fn(x) for x in range(1 << m_deg)]
        # Fast Mobius transform over Z (exact!)
        for i in range(m_deg):
            step = 1 << i
            for mask in range(1 << m_deg):
                if mask & step:
                    coeffs[mask] = coeffs[mask] - coeffs[mask ^ step]
        max_deg = max( bin(mask).count("1") for mask, c in enumerate(coeffs) if c != 0 )
        # Also over F_2 for Boolean functions
        max_deg_f2 = max( bin(mask).count("1") for mask, c in enumerate(coeffs) if (c & 1) != 0 )
        print(f"[OK] Exact multilinear degree on {{0,1}}^{m_deg} (N=77, a=4) for {name}: "
              f"deg_C = {max_deg}/{m_deg}, deg_F2 = {max_deg_f2}/{m_deg}.")
        assert max_deg >= m_deg - 1


def verify_theorem_3():
    print("\n=== THEOREM 3 VERIFICATION ===")
    # Verify Weil bounds & Symplectic Invariant-Factor Bound on genus-2 hyperelliptic curves
    # C: y^2 = f(x) (monic degree 5) over safe primes p = 11, 23
    for p in [11, 23]:
        # Legendre symbol in F_p
        leg = [0] * p
        for z in range(1, p):
            leg[z] = 1 if pow(z, (p - 1) // 2, p) == 1 else -1
        # Norm F_{p^2} -> F_p: for F_{p^2} = F_p[i]/(i^2 - nr), z = u + v*i is square in F_{p^2}^*
        # iff N(z) = u^2 - nr*v^2 is square in F_p^*!
        nr = next(c for c in range(2, p) if leg[c] == -1)

        checked = 0
        for a1, a0 in itertools.product(range(1, p), repeat=2):
            # f(x) = x^5 + x^2 + a1*x + a0; check squarefree over F_p[x] via gcd(f, f')
            # Quick discriminant/gcd check in F_p[x]
            f = [a0, a1, 1, 0, 0, 1]
            df = [a1 % p, 2 % p, 0, 0, 5 % p]

            def poly_gcd_fp(u, v):
                u, v = list(u), list(v)
                while u and u[-1] == 0:
                    u.pop()
                while v and v[-1] == 0:
                    v.pop()
                while v:
                    # u mod v
                    inv_lead = pow(v[-1], p - 2, p)
                    while len(u) >= len(v):
                        c = (u[-1] * inv_lead) % p
                        shift = len(u) - len(v)
                        for idx, vc in enumerate(v):
                            u[shift + idx] = (u[shift + idx] - c * vc) % p
                        while u and u[-1] == 0:
                            u.pop()
                    u, v = v, u
                return u

            if len(poly_gcd_fp(f, df)) > 1:
                continue  # singular
            checked += 1
            # Count N1 = #C(F_p) (including 1 point at infinity since deg(f)=5 is odd!)
            N1 = 1
            for x in range(p):
                fx = (pow(x, 5, p) + x * x + a1 * x + a0) % p
                N1 += 1 + leg[fx]
            # Count N2 = #C(F_{p^2}) (including 1 point at infinity)
            N2 = 1
            for u_c in range(p):
                for v_c in range(p):
                    # evaluate f(u + v*i) in F_p[i]/(i^2 - nr)
                    def mul2(x1, x2):
                        return ((x1[0] * x2[0] + nr * x1[1] * x2[1]) % p,
                                (x1[0] * x2[1] + x1[1] * x2[0]) % p)
                    z1 = (u_c, v_c)
                    z2 = mul2(z1, z1)
                    z4 = mul2(z2, z2)
                    z5 = mul2(z4, z1)
                    re = (z5[0] + z2[0] + a1 * z1[0] + a0) % p
                    im = (z5[1] + z2[1] + a1 * z1[1]) % p
                    if re == 0 and im == 0:
                        N2 += 1
                    else:
                        norm_val = (re * re - nr * im * im) % p
                        N2 += 1 + leg[norm_val]
            J_size = (N1 * N1 + N2) // 2 - p
            weil_lo = int(math.ceil((math.sqrt(p) - 1) ** 4))
            weil_hi = int(math.floor((math.sqrt(p) + 1) ** 4))
            assert weil_lo <= J_size <= weil_hi
            if checked >= 15:
                break
        print(f"[OK] Genus-2 Weil bounds verified on {checked} smooth hyperelliptic Jacobians over F_{p} "
              f"(#J in [{weil_lo}, {weil_hi}], vs g=1 ECM ~ {p}).")


if __name__ == "__main__":
    verify_theorem_1()
    verify_theorem_2()
    verify_theorem_3()
    print("\nALL BRANCH 16 EXACT VERIFICATIONS PASSED.")
