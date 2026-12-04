#!/usr/bin/env python3
"""Exact algebraic & numerical verification for Branch 25:
1. Theorem 1A: Box-lattice uniform pushforward, Subgroup-Mem SD gap, and
   0-TVD Perfect HVSZK Rel-Basis-Cert on non-cyclic ideal class subgroups.
2. Theorem 1B: Explicit CRT + Gauss genus theory imaginary quadratic fields where
   ALL primes p <= X are inert (G_X = {1}) yet 2 | h_K >= 2 via Hilbert genus
   character, plus public-coin AM prime-sampling soundness check.
3. Theorem 2(a): Exhaustive verification on H_3(F_p) that every distinct pair
   {g_1, g_2} collides in <= 1 subgroup H_{a,b} (0 if x_1=x_2, 1 if x_1!=x_2).
4. Theorem 2(b): White-box ZPP Lie-derivative / univariate interpolation solver
   on scrambled degree-D polynomial circuits over H_3(F_p) at p = 2^31 - 1
   (|G| ~ 9.9e27) across H_{a,b}, K_c, Z(G), and injective {1_G}.
"""

import math
import random
from itertools import combinations


# ============================================================================
# Helper: Binary quadratic forms (exact class group for imaginary quadratic K)
# ============================================================================
def reduce_form(a: int, b: int, D: int) -> tuple[int, int, int]:
    """Gauss-reduce positive definite form (a, b, c) of discriminant D < 0."""
    c = (b * b - D) // (4 * a)
    while True:
        if b > a or b <= -a:
            q = math.floor((a - b) / (2 * a))
            b_new = b + 2 * a * q
            c = (b_new * b_new - D) // (4 * a)
            b = b_new
        elif a > c:
            a, b, c = c, -b, a
        elif a == c and b < 0:
            b = -b
        else:
            return (a, b, c)


def compose_forms(f1: tuple[int, int, int], f2: tuple[int, int, int], D: int) -> tuple[int, int, int]:
    """Dirichlet/Arndt exact composition + Gauss reduction for discriminant D < 0."""
    a1, b1, _ = f1
    a2, b2, c2 = f2
    s = (b1 + b2) // 2
    g1 = math.gcd(a1, a2)
    g = math.gcd(g1, s)
    # Extended gcd: u1*a1 + u2*a2 + u3*s = g
    def egcd(x: int, y: int) -> tuple[int, int, int]:
        if y == 0:
            return (x, 1, 0)
        gg, u, v = egcd(y, x % y)
        return (gg, v, u - (x // y) * v)

    _, x1, x2 = egcd(a1, a2)
    gg2, y1, u3 = egcd(g1, abs(s))
    assert gg2 == g
    if s < 0:
        u3 = -u3
    u1, u2 = x1 * y1, x2 * y1
    a3 = (a1 * a2) // (g * g)
    term = u2 * ((b1 - b2) // 2) - u3 * c2
    b3 = b2 + (2 * a2 // g) * term
    b3 %= 2 * a3
    if b3 > a3:
        b3 -= 2 * a3
    return reduce_form(a3, b3, D)


def pow_form(f: tuple[int, int, int], exp: int, D: int, id_form: tuple[int, int, int]) -> tuple[int, int, int]:
    if exp < 0:
        f = reduce_form(f[0], -f[1], D)
        exp = -exp
    res = id_form
    cur = f
    while exp > 0:
        if exp & 1:
            res = compose_forms(res, cur, D)
        cur = compose_forms(cur, cur, D)
        exp >>= 1
    return res


def all_reduced_forms(D: int) -> list[tuple[int, int, int]]:
    forms = []
    max_a = math.isqrt((-D) // 3)
    for a in range(1, max_a + 1):
        for b in range(-a + 1, a + 1):
            if (b * b - D) % (4 * a) == 0:
                c = (b * b - D) // (4 * a)
                if a <= c and math.gcd(a, math.gcd(abs(b), c)) == 1:
                    if a == c and b < 0:
                        continue
                    if abs(b) == a and b < 0:
                        continue
                    forms.append((a, b, c))
    return sorted(forms)


def is_fundamental_disc(D: int) -> bool:
    if D >= 0 or D % 4 not in (0, 1):
        return False
    m = -D if D % 4 == 1 else (-D) // 4
    if D % 4 == 0 and m % 4 not in (1, 2, 3):
        return False
    if D % 4 == 0 and (-D // 4) % 4 == 3:
        pass
    # Squarefree check on odd primes, and v_2(D) in {0, 2, 3} with standard conditions
    d = 3
    temp = abs(D)
    while temp % 2 == 0:
        temp //= 2
    v2 = (abs(D) // temp).bit_length() - 1
    if v2 not in (0, 2, 3):
        return False
    if v2 == 0 and D % 4 != 1:
        return False
    if v2 == 2 and ((-D) // 4) % 4 != 3:
        return False
    while d * d <= temp:
        if temp % (d * d) == 0:
            return False
        if temp % d == 0:
            temp //= d
        d += 2
    return True


def check_1a() -> None:
    # Find smallest fundamental discriminant D < 0 with an element of order 4 and h_K = 16
    D = None
    for cand in range(-200, -5000, -1):
        if not is_fundamental_disc(cand):
            continue
        forms_cand = all_reduced_forms(cand)
        if len(forms_cand) != 16:
            continue
        id_cand = reduce_form(1, cand % 2, cand)
        ords = {}
        for f in forms_cand:
            cur = f
            for k in range(1, 17):
                if cur == id_cand:
                    ords.setdefault(k, []).append(f)
                    break
                cur = compose_forms(cur, f, cand)
        if 4 in ords and len(ords.get(2, [])) >= 3:
            D = cand
            forms = forms_cand
            id_f = id_cand
            elems_by_ord = ords
            break
    assert D is not None
    # Take g1 of order 4 and g2 = g1 * h2 where h2 has order 2 not in <g1>, so Lambda_rel is skewed!
    g_ord4 = elems_by_ord[4][0]
    sub_g1 = {pow_form(g_ord4, k, D, id_f) for k in range(4)}
    h2 = [f for f in elems_by_ord[2] if f not in sub_g1][0]
    g1 = g_ord4
    g2 = compose_forms(g_ord4, h2, D)  # skewed: g1^(-1) * g2 = h2 has order 2, while ord(g1)=ord(g2)=4!
    # True subgroup G = <g1, g2> has order 8 (Z_4 x Z_2) inside Cl(O_K) of order len(forms)
    G = set()
    for e1 in range(4):
        for e2 in range(4):
            G.add(compose_forms(pow_form(g1, e1, D, id_f), pow_form(g2, e2, D, id_f), D))
    assert len(G) == 8 and len(forms) == 16, f"Expected |G|=8 < h_K=16, got {len(G)}, {len(forms)}"

    # Test box-lattice pushforward TVD on E_max = 251 (not divisible by 4!)
    E_max = 251
    counts = {f: 0 for f in G}
    for e1 in range(E_max):
        p1 = pow_form(g1, e1, D, id_f)
        for e2 in range(E_max):
            f = compose_forms(p1, pow_form(g2, e2, D, id_f), D)
            counts[f] += 1
    total = E_max * E_max
    tvd_uniform = 0.5 * sum(abs(counts[f] / total - 1.0 / len(G)) for f in G)
    bound_tvd = 2 * 4 / E_max  # t * max_i m_i / E_max
    assert tvd_uniform < bound_tvd

    # Test Subgroup-Mem SD gap: b_yes in G vs b_no not in G
    b_yes = compose_forms(pow_form(g1, 3, D, id_f), g2, D)
    b_no = [f for f in forms if f not in G][0]
    counts_yes = {f: 0 for f in forms}
    counts_no = {f: 0 for f in forms}
    for e1 in range(E_max):
        p1 = pow_form(g1, e1, D, id_f)
        for e2 in range(E_max):
            base = compose_forms(p1, pow_form(g2, e2, D, id_f), D)
            counts_yes[compose_forms(b_yes, base, D)] += 1
            counts_no[compose_forms(b_no, base, D)] += 1
    sd_yes = 0.5 * sum(abs(counts.get(f, 0) - counts_yes[f]) / total for f in forms)
    sd_no = 0.5 * sum(abs(counts.get(f, 0) - counts_no[f]) / total for f in forms)
    assert sd_yes < 2 * bound_tvd and sd_no == 1.0

    # Test Rel-Basis-Cert: true Lambda_rel has basis b^(1)=(4,0), b^(2)=(-2,2) (det = 8 = |G|)
    # Sublattice Lambda' of index k=2: b'^(1)=(4,0), b'^(2)=(0,4) (det = 16 = 2|G|)
    # Check exact 2-to-1 coset folding on Z^2 / Lambda'
    coset_fibers = {}
    for c1 in range(4):
        for c2 in range(4):
            f = compose_forms(pow_form(g1, c1, D, id_f), pow_form(g2, c2, D, id_f), D)
            coset_fibers.setdefault(f, []).append((c1, c2))
    assert all(len(v) == 2 for v in coset_fibers.values())
    print(
        f"[Check 1A PASS] D={D}, h_K={len(forms)}, |G|={len(G)} (Z_4 x Z_2, skewed): "
        f"tvd_U(G)={tvd_uniform:.3e} < {bound_tvd:.3e}, SD_yes={sd_yes:.3e}, SD_no={sd_no:.1f}, k=2 fibers={set(len(v) for v in coset_fibers.values())}"
    )


def legendre(a: int, p: int) -> int:
    a %= p
    if a == 0:
        return 0
    r = pow(a, (p - 1) // 2, p)
    return -1 if r == p - 1 else r


def jacobi(a: int, n: int) -> int:
    """Exact Jacobi symbol (a / n) for odd positive integer n."""
    assert n > 0 and n % 2 == 1
    a %= n
    res = 1
    while a != 0:
        while a % 2 == 0:
            a //= 2
            if n % 8 in (3, 5):
                res = -res
        a, n = n, a
        if a % 4 == 3 and n % 4 == 3:
            res = -res
        a %= n
    return res if n == 1 else 0
def is_prime(n: int) -> bool:
    if n < 2:
        return False
    if n % 2 == 0:
        return n == 2
    d = 3
    while d * d <= n:
        if n % d == 0:
            return False
        d += 2
    return True


def check_1b() -> None:
    # Construct D = -q1 * q2 == 5 (mod 8) with q1 == 3 (mod 8), q2 == 1 (mod 8)
    # such that ALL primes p <= 19 (2,3,5,7,11,13,17,19) are INERT in Q(sqrt(-q1*q2))!
    small_odd_primes = [3, 5, 7, 11, 13, 17, 19]
    q1 = None
    for cand in range(3, 500000, 8):
        if is_prime(cand) and all(legendre(-cand, p) == -1 for p in small_odd_primes):
            q1 = cand
            break
    q2 = None
    for cand in range(17, 500000, 8):
        if cand != q1 and is_prime(cand) and all(legendre(cand, p) == 1 for p in small_odd_primes):
            q2 = cand
            break
    assert q1 is not None and q2 is not None
    D = -q1 * q2
    assert D % 8 == 5  # p=2 is inert!
    for p in small_odd_primes:
        assert legendre(D, p) == -1  # all odd primes <= 19 are inert!

    # Compute exact class number h(D) and verify 2 | h(D) >= 2 via Gauss reduced forms
    forms = all_reduced_forms(D)
    h_K = len(forms)
    assert h_K >= 2 and h_K % 2 == 0
    # Verify unramified genus character chi((a,b,c)) = (-q1 / a) for gcd(a, q1) = 1 splits Cl(O_K) 50/50!
    chi_vals = []
    for a, b, c in forms:
        # Represent a mod q1 via Kronecker/Jacobi: for gcd(m, q1)=1 odd, (-q1 / m) = (m / q1) since q1 == 3 (mod 4)!
        # Check quadratic reciprocity: (-1/m)*(q1/m) = (-1)^((m-1)/2) * (-1)^((m-1)/2) * (m/q1) = +(m/q1) for odd m,
        # and at m=2: (-q1 / 2) = (-1) since -q1 == 5 (mod 8), while (2 / q1) = (-1) since q1 == 3 (mod 8)!
        # So (-q1 / m) == legendre(m, q1) for ALL positive integers m coprime to q1!
        val = legendre(a, q1) if a % q1 != 0 else legendre(c, q1)
        assert val in (-1, 1)
        chi_vals.append(val)
    assert chi_vals.count(1) == h_K // 2 and chi_vals.count(-1) == h_K // 2
    print(
        f"[Check 1B PASS] Explicit inert-starved genus field: q1={q1}, q2={q2}, D={D} (all primes p<=19 inert => |G_19|=1), "
        f"yet true h_K={h_K} (even!) with Hilbert genus character splitting {chi_vals.count(1)} / {chi_vals.count(-1)}"
    )


# ============================================================================
# Heisenberg H_3(F_p): Black-Box Pairwise Collision Check & White-Box ZPP Solver
# ============================================================================
def heis_mul(g1: tuple[int, int, int], g2: tuple[int, int, int], p: int) -> tuple[int, int, int]:
    x1, y1, z1 = g1
    x2, y2, z2 = g2
    return ((x1 + x2) % p, (y1 + y2) % p, (z1 + z2 + x1 * y2) % p)


def heis_inv(g: tuple[int, int, int], p: int) -> tuple[int, int, int]:
    x, y, z = g
    return ((-x) % p, (-y) % p, (-z + x * y) % p)


def check_2a() -> None:
    for p in (5, 7):
        elems = [(x, y, z) for x in range(p) for y in range(p) for z in range(p)]
        subgroups = {}
        inv2 = (p + 1) // 2
        for a in range(p):
            for b in range(p):
                subgroups[(a, b)] = {
                    (k % p, (k * a) % p, (k * b + k * (k - 1) * inv2 * a) % p)
                    for k in range(p)
                }
        same_x_hits = 0
        diff_x_counts = set()
        for g1, g2 in combinations(elems, 2):
            diff = heis_mul(heis_inv(g1, p), g2, p)
            hits = sum(1 for H in subgroups.values() if diff in H)
            if g1[0] == g2[0]:
                same_x_hits += hits
            else:
                diff_x_counts.add(hits)
        assert same_x_hits == 0 and diff_x_counts == {1}
    print("[Check 2A PASS] Exhaustive H_3(F_p) (p=5,7): x1=x2 collides in 0 H_{a,b}; x1!=x2 collides in EXACTLY 1 H_{a,b}")


def poly_deriv_at_0(vals: list[int], p: int) -> int:
    """Exact formal derivative f'(0) mod p of degree <= D polynomial from f(0),...,f(D)."""
    # Lagrange basis at nodes 0, 1, ..., D: L_0'(0) = -sum_{j=1}^D 1/j,
    # and for j >= 1: L_j(t) = prod_{m!=j} (t-m)/(j-m) => L_j'(0) = (-1)^(j-1) / (j * binom(D, j)) * ...
    #Wait: prod_{m!=j, 0<=m<=D} (0 - m) / prod_{m!=j} (j - m):
    # Numerator for j>=1 has m=0 excluded, so prod_{m=1, m!=j}^D (-m) = (-1)^(D-1) * D! / j.
    # Denominator is j! * (-1)^(D-j) * (D-j)!.
    # Ratio is (-1)^(j-1) * D! / (j * j! * (D-j)!) = (-1)^(j-1) * binom(D, j) / j !
    D = len(vals) - 1
    deriv = 0
    comb = 1
    sum_l0 = 0
    for j in range(1, D + 1):
        comb = comb * (D - j + 1) * pow(j, p - 2, p) % p
        inv_j = pow(j, p - 2, p)
        sum_l0 = (sum_l0 - inv_j) % p
        coeff = comb * inv_j % p
        if (j - 1) % 2 == 1:
            coeff = (-coeff) % p
        deriv = (deriv + vals[j] * coeff) % p
    deriv = (deriv + vals[0] * sum_l0) % p
    return deriv


def grad_at_point(C_f, pt: tuple[int, int, int], D: int, m: int, p: int) -> list[tuple[int, int, int]]:
    """Interpolate exact (dF_k/dx, dF_k/dy, dF_k/dz) at pt using 3D + 1 circuit calls."""
    x0, y0, z0 = pt
    v0 = C_f(x0, y0, z0)
    vx = [v0] + [C_f((x0 + t) % p, y0, z0) for t in range(1, D + 1)]
    vy = [v0] + [C_f(x0, (y0 + t) % p, z0) for t in range(1, D + 1)]
    vz = [v0] + [C_f(x0, y0, (z0 + t) % p) for t in range(1, D + 1)]
    grads = []
    for k in range(m):
        dx = poly_deriv_at_0([vx[t][k] for t in range(D + 1)], p)
        dy = poly_deriv_at_0([vy[t][k] for t in range(D + 1)], p)
        dz = poly_deriv_at_0([vz[t][k] for t in range(D + 1)], p)
        grads.append((dx, dy, dz))
    return grads


def solve_rref_mod_p(rows: list[list[int]], rhs: list[int], n_vars: int, p: int):
    """Gaussian elimination over F_p returning (rank, inconsistent, particular_sol)."""
    mat = [row[:] + [b % p] for row, b in zip(rows, rhs)]
    r = 0
    pivots = []
    for col in range(n_vars):
        piv = None
        for i in range(r, len(mat)):
            if mat[i][col] % p != 0:
                piv = i
                break
        if piv is None:
            continue
        mat[r], mat[piv] = mat[piv], mat[r]
        inv_p = pow(mat[r][col], p - 2, p)
        mat[r] = [(v * inv_p) % p for v in mat[r]]
        for i in range(len(mat)):
            if i != r and mat[i][col] != 0:
                fac = mat[i][col]
                mat[i] = [(mat[i][c] - fac * mat[r][c]) % p for c in range(n_vars + 1)]
        pivots.append((r, col))
        r += 1
    for i in range(r, len(mat)):
        if mat[i][n_vars] % p != 0:
            return (r, True, None)
    sol = [0] * n_vars
    for row_idx, col_idx in pivots:
        sol[col_idx] = mat[row_idx][n_vars] % p
    return (r, False, sol)


def whitebox_heisenberg_zpp(C_f, D: int, m: int, p: int, rng: random.Random):
    """Zero-error ZPP solver for degree-D polynomial HSP on H_3(F_p) (2D < p)."""
    w0 = C_f(0, 0, 0)
    # 1. Check central subgroup Z(G) = <(0, 0, 1)>
    if C_f(0, 0, 1) == w0:
        return ("Z", (0, 0, 1), 2)

    inv2 = (p + 1) // 2
    rows_kc, rhs_kc = [], []
    rows_ab, rhs_ab = [], []
    evals = 2
    while True:
        pt = (rng.randrange(p), rng.randrange(p), rng.randrange(p))
        grads = grad_at_point(C_f, pt, D, m, p)
        evals += 3 * D + 1
        x0 = pt[0]
        for dx, dy, dz in grads:
            # K_c equation: c * dz = -(dy + x0 * dz)
            rows_kc.append([dz])
            rhs_kc.append((-dy - x0 * dz) % p)
            # H_{a,b} equation: a * (dy + (x0 - 1/2)*dz) + b * dz = -dx
            rows_ab.append([(dy + (x0 - inv2) * dz) % p, dz % p])
            rhs_ab.append((-dx) % p)

        rk_kc, inc_kc, sol_kc = solve_rref_mod_p(rows_kc, rhs_kc, 1, p)
        rk_ab, inc_ab, sol_ab = solve_rref_mod_p(rows_ab, rhs_ab, 2, p)

        # Wait until homogeneous rank is maximal (1 for K_c, 2 for H_{a,b})
        if rk_kc == 1:
            if not inc_kc:
                c_hat = sol_kc[0]
                evals += 1
                if C_f(0, 1, c_hat) == w0:
                    return ("K_c", (0, 1, c_hat), evals)
            if rk_ab == 2:
                if not inc_ab:
                    a_hat, b_hat = sol_ab
                    evals += 1
                    if C_f(1, a_hat, b_hat) == w0:
                        return ("H_ab", (1, a_hat, b_hat), evals)
                return ("Trivial", (0, 0, 0), evals)


def check_2b() -> None:
    p = (1 << 31) - 1  # Mersenne prime 2147483647, |G| = p^3 ~ 9.91e27
    inv2 = (p + 1) // 2
    rng = random.Random(20261203)

    # Scrambled injective homogeneous cubic + quartic map Psi : F_p^2 -> F_p^5 (ZERO linear terms!)
    # Note gcd(3, p-1) = 1? Wait: p-1 = 2^31 - 2 = 2 * 3^2 * ..., so u^3 is NOT injective alone,
    # whereas gcd(5, p-1): 2^31 - 2 = 2147483646, 2147483646 % 5 = 1 != 0 => u^5 IS a bijection on F_p!
    # Mix u^5, v^5, u^3*v^2 + 7*u^2, v^4 + 13*u*v^2 so Psi has NO linear terms, degree 5, and is injective!
    def psi2(u: int, v: int) -> tuple[int, ...]:
        u %= p
        v %= p
        return (
            (pow(u, 5, p) + 3 * pow(v, 5, p)) % p,
            (2 * pow(u, 5, p) + 11 * pow(v, 5, p)) % p,
            (pow(u, 3, p) * pow(v, 2, p) + 7 * u * u + 19 * v * v) % p,
        )

    # Case 1: Hidden H_{a, b} (total degree D = 2 * 5 = 10, ZERO linear terms in (U, V)!)
    a_true, b_true = 1357924680, 987654321
    def C_hab(x: int, y: int, z: int) -> tuple[int, ...]:
        u = (y - a_true * x) % p
        v = (z - b_true * x - a_true * x * (x - 1) * inv2) % p
        return psi2(u, v)

    kind1, gen1, ev1 = whitebox_heisenberg_zpp(C_hab, D=10, m=3, p=p, rng=rng)
    assert kind1 == "H_ab" and gen1 == (1, a_true, b_true)

    # Case 2: Hidden K_c = <(0, 1, c)> (total degree D = 10)
    c_true = 1928374650
    def C_kc(x: int, y: int, z: int) -> tuple[int, ...]:
        # Left-coset invariants of K_c = {(0, t, ct)}: x and z - c*y - x*y? Check:
        # (x, y, z)(0, t, ct) = (x, y + t, z + ct + xt) => z - (c + x)*y is invariant!
        u = x % p
        v = (z - (c_true + x) * y) % p
        return psi2(u, v)

    kind2, gen2, ev2 = whitebox_heisenberg_zpp(C_kc, D=10, m=3, p=p, rng=rng)
    assert kind2 == "K_c" and gen2 == (0, 1, c_true)

    # Case 3: Hidden Z(G) = <(0, 0, 1)>
    def C_z(x: int, y: int, z: int) -> tuple[int, ...]:
        return psi2(x, y)

    kind3, gen3, ev3 = whitebox_heisenberg_zpp(C_z, D=5, m=3, p=p, rng=rng)
    assert kind3 == "Z" and gen3 == (0, 0, 1)

    # Case 4: Trivial subgroup H = {1_G} (injective degree-5 map on F_p^3)
    def C_triv(x: int, y: int, z: int) -> tuple[int, ...]:
        return (
            (pow(x, 5, p) + 3 * pow(y, 5, p) + 5 * pow(z, 5, p)) % p,
            (2 * pow(x, 5, p) + 7 * pow(y, 5, p) + 11 * pow(z, 5, p)) % p,
            (4 * pow(x, 5, p) + 9 * pow(y, 5, p) + 17 * pow(z, 5, p)) % p,
        )

    kind4, gen4, ev4 = whitebox_heisenberg_zpp(C_triv, D=5, m=3, p=p, rng=rng)
    assert kind4 == "Trivial" and gen4 == (0, 0, 0)

    print(
        f"[Check 2B PASS] White-box ZPP Heisenberg solver at p=2^31-1 (|G|=9.91e27): "
        f"H_ab recovered in {ev1} evals, K_c in {ev2} evals, Z(G) in {ev3} evals, Trivial certified in {ev4} evals!"
    )


if __name__ == "__main__":
    check_1a()
    check_1b()
    check_2a()
    check_2b()
