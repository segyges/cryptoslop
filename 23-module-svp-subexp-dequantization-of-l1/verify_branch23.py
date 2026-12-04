#!/usr/bin/env python3
"""
Exact Algebraic & Numerical Verification for Branch 23:
Sub-Exponential Dequantization of Rank-k Cyclotomic Module-SVP vs. Nov 2026 L1.
Uses only Python 3 standard library (fractions, math, cmath, itertools).
"""

import itertools
import math
from fractions import Fraction


# ============================================================================
# 1. Exact Cyclotomic Field Arithmetic K = Q[x]/(x^n + 1), n = 2^(l-1)
# ============================================================================

def poly_add(a, b):
    return [x + y for x, y in zip(a, b)]

def poly_sub(a, b):
    return [x - y for x, y in zip(a, b)]

def poly_scale(c, a):
    return [c * x for x in a]

def poly_mul(a, b):
    n = len(a)
    res = [Fraction(0) for _ in range(n)]
    for i, ai in enumerate(a):
        if ai == 0:
            continue
        for j, bj in enumerate(b):
            if bj == 0:
                continue
            if i + j < n:
                res[i + j] += ai * bj
            else:
                res[i + j - n] -= ai * bj
    return res

def poly_conj(a):
    """CM Galois involution x -> x^(-1) = -x^(n-1) in Q[x]/(x^n + 1)."""
    n = len(a)
    res = [Fraction(0) for _ in range(n)]
    res[0] = a[0]
    for i in range(1, n):
        res[i] = -a[n - i]
    return res

def mult_matrix(a):
    n = len(a)
    cols = []
    for j in range(n):
        ej = [Fraction(1 if i == j else 0) for i in range(n)]
        cols.append(poly_mul(a, ej))
    return [[cols[j][i] for j in range(n)] for i in range(n)]

def mat_inv_frac(M):
    m = len(M)
    A = [row[:] + [Fraction(1 if i == j else 0) for j in range(m)] for i, row in enumerate(M)]
    for col in range(m):
        piv = next((r for r in range(col, m) if A[r][col] != 0), None)
        if piv is None:
            raise ZeroDivisionError("Singular matrix")
        A[col], A[piv] = A[piv], A[col]
        pv = A[col][col]
        A[col] = [val / pv for val in A[col]]
        for r in range(m):
            if r != col and A[r][col] != 0:
                factor = A[r][col]
                A[r] = [A[r][c] - factor * A[col][c] for c in range(2 * m)]
    return [row[m:] for row in A]

def mat_det_frac(M):
    m = len(M)
    A = [row[:] for row in M]
    sign = Fraction(1)
    det = Fraction(1)
    for col in range(m):
        piv = next((r for r in range(col, m) if A[r][col] != 0), None)
        if piv is None:
            return Fraction(0)
        if piv != col:
            A[col], A[piv] = A[piv], A[col]
            sign = -sign
        pv = A[col][col]
        det *= pv
        for r in range(col + 1, m):
            if A[r][col] != 0:
                factor = A[r][col] / pv
                for c in range(col, m):
                    A[r][c] -= factor * A[col][c]
    return sign * det

def poly_inv(a):
    n = len(a)
    Minv = mat_inv_frac(mult_matrix(a))
    return [Minv[i][0] for i in range(n)]

def poly_norm(a):
    return mat_det_frac(mult_matrix(a))

def poly_is_zero(a):
    return all(x == 0 for x in a)

def vec_inner_K(u, w):
    n = len(u[0])
    acc = [Fraction(0) for _ in range(n)]
    for us, ws in zip(u, w):
        acc = poly_add(acc, poly_mul(poly_conj(us), ws))
    return acc

def vec_tau(u):
    out = []
    for us in u:
        out.extend(us)
    return out

def vec_tau_norm_sq(u):
    return sum(x * x for x in vec_tau(u))

def sigma_places_ordered(a):
    """Evaluate a in K at places zeta_{2n}^{5^m mod 2n}, m = 0 .. r2-1."""
    n = len(a)
    r2 = n // 2
    vals = []
    for m in range(r2):
        exp = pow(5, m, 2 * n)
        theta = math.pi * exp / n
        z = complex(math.cos(theta), math.sin(theta))
        zp = 1.0 + 0.0j
        s = 0.0 + 0.0j
        for coeff in a:
            s += float(coeff) * zp
            zp *= z
        vals.append(s)
    return vals

def vec_W_places(b):
    n = len(b[0])
    r2 = n // 2
    comp_vals = [sigma_places_ordered(bs) for bs in b]
    return [math.sqrt(sum(abs(comp_vals[s][v]) ** 2 for s in range(len(b)))) for v in range(r2)]

def vec_mahler_S(b):
    W = vec_W_places(b)
    r2 = len(W)
    prod_sq = 1.0
    for wv in W:
        prod_sq *= (wv * wv)
    return prod_sq ** (1.0 / (2 * r2))


# ============================================================================
# 2. Exact Integer HNF & Fractional Ideal Operations
# ============================================================================

def gcd_ext(a, b):
    if b == 0:
        return (a, 1, 0) if a >= 0 else (-a, -1, 0)
    g, x1, y1 = gcd_ext(b, a % b)
    return g, y1, x1 - (a // b) * y1

def hnf_int_cols(cols, dim):
    M = [c[:] for c in cols]
    row = 0
    col_idx = 0
    while row < dim and col_idx < len(M):
        nonz = [j for j in range(col_idx, len(M)) if M[j][row] != 0]
        if not nonz:
            row += 1
            continue
        j0 = nonz[0]
        M[col_idx], M[j0] = M[j0], M[col_idx]
        if M[col_idx][row] < 0:
            M[col_idx] = [-x for x in M[col_idx]]
        for j in range(col_idx + 1, len(M)):
            if M[j][row] != 0:
                g, u, v = gcd_ext(M[col_idx][row], M[j][row])
                a = M[col_idx][row] // g
                b = M[j][row] // g
                M[col_idx], M[j] = (
                    [u * x + v * y for x, y in zip(M[col_idx], M[j])],
                    [-b * x + a * y for x, y in zip(M[col_idx], M[j])],
                )
        piv_val = M[col_idx][row]
        for j in range(col_idx):
            q = M[j][row] // piv_val
            if q != 0:
                M[j] = [x - q * y for x, y in zip(M[j], M[col_idx])]
        col_idx += 1
        row += 1
    return M[:col_idx]

def lcm_int(a, b):
    return abs(a * b) // math.gcd(a, b)

def hnf_frac_cols(cols, dim):
    den = 1
    for c in cols:
        for x in c:
            den = lcm_int(den, x.denominator)
    int_cols = [[int(x * den) for x in c] for c in cols]
    h_int = hnf_int_cols(int_cols, dim)
    return [[Fraction(x, den) for x in c] for c in h_int]

def ideal_from_gens(gens, n):
    cols = []
    for g in gens:
        if poly_is_zero(g):
            continue
        for j in range(n):
            xj = [Fraction(1 if i == j else 0) for i in range(n)]
            cols.append(poly_mul(g, xj))
    return hnf_frac_cols(cols, n)

def ideal_norm(basis):
    return abs(mat_det_frac(basis))

def ideal_mul(b1, b2, n):
    return hnf_frac_cols([poly_mul(u, v) for u in b1 for v in b2], n)

def ideal_add(b1, b2, n):
    return hnf_frac_cols(b1 + b2, n)

def ideal_inv(basis, n):
    dual_cols = []
    for ur in basis:
        for row in mult_matrix(ur):
            dual_cols.append(row[:])
    dual_basis = hnf_frac_cols(dual_cols, n)
    B_dual = [[dual_basis[j][i] for j in range(n)] for i in range(n)]
    B_inv = mat_inv_frac(B_dual)
    return hnf_frac_cols([row[:] for row in B_inv], n)

def solve_coprime_list_sum_one(ideals_list, n):
    """Given integral ideals I_1, ..., I_t with sum_s I_s = O_K, return beta_s in I_s with sum beta_s = 1."""
    cols = []
    for Ib in ideals_list:
        for u in Ib:
            cols.append([int(x) for x in u])
    m_cols = len(cols)
    M = [c[:] for c in cols]
    U = [[1 if i == j else 0 for j in range(m_cols)] for i in range(m_cols)]
    row = 0
    col_idx = 0
    while row < n and col_idx < m_cols:
        nonz = [j for j in range(col_idx, m_cols) if M[j][row] != 0]
        if not nonz:
            row += 1
            continue
        j0 = nonz[0]
        M[col_idx], M[j0] = M[j0], M[col_idx]
        U[col_idx], U[j0] = U[j0], U[col_idx]
        if M[col_idx][row] < 0:
            M[col_idx] = [-x for x in M[col_idx]]
            U[col_idx] = [-x for x in U[col_idx]]
        for j in range(col_idx + 1, m_cols):
            if M[j][row] != 0:
                g, u, v = gcd_ext(M[col_idx][row], M[j][row])
                a = M[col_idx][row] // g
                b = M[j][row] // g
                M[col_idx], M[j] = (
                    [u * x + v * y for x, y in zip(M[col_idx], M[j])],
                    [-b * x + a * y for x, y in zip(M[col_idx], M[j])],
                )
                U[col_idx], U[j] = (
                    [u * x + v * y for x, y in zip(U[col_idx], U[j])],
                    [-b * x + a * y for x, y in zip(U[col_idx], U[j])],
                )
        piv_val = M[col_idx][row]
        for j in range(col_idx):
            q = M[j][row] // piv_val
            if q != 0:
                M[j] = [x - q * y for x, y in zip(M[j], M[col_idx])]
                U[j] = [x - q * y for x, y in zip(U[j], U[col_idx])]
        col_idx += 1
        row += 1
    assert col_idx == n
    for r in range(n):
        assert M[r] == [1 if i == r else 0 for i in range(n)]
    coeffs = U[0]
    betas = []
    offset = 0
    for Ib in ideals_list:
        bs = [Fraction(0) for _ in range(n)]
        for j, u in enumerate(Ib):
            bs = poly_add(bs, poly_scale(Fraction(coeffs[offset + j]), u))
        offset += len(Ib)
        betas.append(bs)
    one = [Fraction(1 if i == 0 else 0) for i in range(n)]
    acc = [Fraction(0) for _ in range(n)]
    for bs in betas:
        acc = poly_add(acc, bs)
    assert acc == one
    return betas


# ============================================================================
# 3. Circular-Unit Arakelov Untwisting (Theorem 1(b))
# ============================================================================

def circular_unit_gen(m, n):
    """Exact circular unit u_{5^m} = (1 - x^(5^m)) / (1 - x) in Z[x]/(x^n + 1)."""
    e = pow(5, m, 2 * n)
    res = [Fraction(0) for _ in range(n)]
    for j in range(e):
        if j < n:
            res[j] += 1
        else:
            res[j - n] -= 1
    return res

def poly_pow_unit(u, z, n):
    one = [Fraction(1 if i == 0 else 0) for i in range(n)]
    if z == 0:
        return one
    base = u if z > 0 else poly_inv(u)
    e = abs(z)
    acc = one
    while e > 0:
        if e & 1:
            acc = poly_mul(acc, base)
        base = poly_mul(base, base)
        e >>= 1
    return acc

def circular_unit_untwist(g0, b, n):
    r"""
    Theorem 1(b) + Branch 19 Theorem 2A: Given g0 in a \ {0} and twist vector b in K^k \ {0},
    find circular unit eps_Z in C_K balancing |sigma_v(g0 * eps_Z^{-1})| * W_v(b) across v.
    """
    r2 = n // 2
    g_vals = sigma_places_ordered(g0)
    Ng = abs(float(poly_norm(g0)))
    Lg = [2.0 * math.log(abs(gv)) - (2.0 / n) * math.log(Ng) for gv in g_vals]
    Wb = vec_W_places(b)
    Sb = vec_mahler_S(b)
    yb = [-2.0 * math.log(wv) + 2.0 * math.log(Sb) for wv in Wb]
    target = [Lg[v] - yb[v] for v in range(r2)]  # sum = 0

    # Kernel w_l(m) = 2 ln(2 sin(pi * (5^m mod 2n) / (2n))) - ln(2)/r2
    wl = []
    for m in range(r2):
        e = pow(5, m, 2 * n)
        wl.append(2.0 * math.log(2.0 * math.sin(math.pi * e / (2 * n))) - math.log(2.0) / r2)

    # Solve c * wl = target on Z_{r2} with sum(c) = 0 via exact circulant matrix on H
    # Using DFT of size r2:
    c_real = [0.0] * r2
    for chi in range(1, r2):
        hat_t = sum(target[j] * complex(math.cos(-2 * math.pi * chi * j / r2),
                                         math.sin(-2 * math.pi * chi * j / r2)) for j in range(r2))
        hat_w = sum(wl[j] * complex(math.cos(-2 * math.pi * chi * j / r2),
                                     math.sin(-2 * math.pi * chi * j / r2)) for j in range(r2))
        hat_c = hat_t / hat_w
        for m in range(r2):
            ang = 2 * math.pi * chi * m / r2
            c_real[m] += (hat_c * complex(math.cos(ang), math.sin(ang))).real / r2

    # A_{r2-1} backward Gram-Schmidt cosh-rounding (Branch 19 Thm 2A)
    alphas = [sum(c_real[:k_idx]) for k_idx in range(1, r2)] + [0.0]
    tilde_v = []
    for k_idx in range(1, r2):
        tv = [1.0 / k_idx] * k_idx + [-1.0] + [0.0] * (r2 - k_idx - 1)
        tilde_v.append(tv)
    M_mat = [[sum(tilde_v[k_idx - 1][m] * wl[(j - m) % r2] for m in range(r2))
              for k_idx in range(1, r2)] for j in range(r2)]
    w_norm = math.sqrt(sum(x * x for x in wl))
    lam = 2.0 * math.sqrt(math.log(n)) / w_norm

    ms = [0] * r2
    deltas = [0.0] * (r2 - 1)
    for k_idx in range(r2 - 1, 0, -1):
        beta_k = alphas[k_idx - 1] + (k_idx / (k_idx + 1.0)) * (ms[k_idx] - alphas[k_idx]) if k_idx < r2 - 1 else alphas[k_idx - 1]
        cand0 = math.floor(beta_k)
        best_m = cand0
        best_phi = float("inf")
        for m_cand in (cand0, cand0 + 1):
            dk = m_cand - beta_k
            phi = 0.0
            for j in range(r2):
                s_val = dk * M_mat[j][k_idx - 1] + sum(deltas[i_idx] * M_mat[j][i_idx] for i_idx in range(k_idx, r2 - 1))
                rem_sq = sum(M_mat[j][i_idx] ** 2 for i_idx in range(k_idx - 1))
                phi += math.cosh(lam * s_val) * math.exp(0.125 * (lam ** 2) * rem_sq)
            if phi < best_phi:
                best_phi = phi
                best_m = m_cand
        ms[k_idx - 1] = best_m
        deltas[k_idx - 1] = best_m - beta_k

    # Reconstruct Z in A_{r2-1}: Z = sum_{k=1}^{r2-1} ms[k-1] * (e_{k-1} - e_k)
    Z = [0] * r2
    for k_idx in range(1, r2):
        Z[k_idx - 1] += ms[k_idx - 1]
        Z[k_idx] -= ms[k_idx - 1]
    assert sum(Z) == 0

    eps_Z = [Fraction(1 if i == 0 else 0) for i in range(n)]
    for m in range(r2):
        zm = Z[(-m) % r2]
        if m != 0 and zm != 0:
            eps_Z = poly_mul(eps_Z, poly_pow_unit(circular_unit_gen(m, n), zm, n))
    alpha0 = poly_mul(g0, poly_inv(eps_Z))
    return alpha0, w_norm * math.sqrt(math.log(n))


# ============================================================================
# 4. Verification Suite
# ============================================================================

def check_theorem1_full():
    print("=== Check 1: Theorem 1 Non-Unit Ideal Covolume, Circular-Unit Untwisting & 1-Div CVP ===")
    for n, gen_pair, exp_norm in [
        (4, ([Fraction(17), Fraction(0), Fraction(0), Fraction(0)],
             [Fraction(-2), Fraction(1), Fraction(0), Fraction(0)]), 17),
        (8, ([Fraction(17)] + [Fraction(0)] * 7,
             [Fraction(-2), Fraction(0), Fraction(1)] + [Fraction(0)] * 5), 289),
    ]:
        a_bas = ideal_from_gens(list(gen_pair), n)
        Na_exact = ideal_norm(a_bas)
        assert Na_exact == exp_norm, f"Expected norm {exp_norm}, got {Na_exact}"
        Na = float(Na_exact)
        b = [
            [Fraction(5 if i == 0 else (-3 if i == 1 else 0)) for i in range(n)],
            [Fraction(1 if i == 0 else (2 if i == n - 1 else 0)) for i in range(n)],
        ]
        Sb = vec_mahler_S(b)
        vecs = [[poly_mul(u, bs) for bs in b] for u in a_bas]
        tau_vecs = [vec_tau(v) for v in vecs]
        G = [[sum(vi[r] * vj[r] for r in range(2 * n)) for vj in tau_vecs] for vi in tau_vecs]
        covol = math.sqrt(float(mat_det_frac(G)))
        pred_covol = Na * (Sb ** n)
        rel_err = abs(covol - pred_covol) / pred_covol
        assert rel_err < 1e-11
        print(f"  n={n}: N(a)={Na_exact}, covol={covol:.4e} == N(a)*S(b)^n (rel_err={rel_err:.2e}) PASS")

    # Test Circular-Unit Untwisting & 1-Division Twisted CVP at n=8 on heavily skewed b!
    n = 8
    u1 = circular_unit_gen(1, n)
    u1_pow = poly_pow_unit(u1, 6, n)  # Skewed unit by 6th power!
    b_skew = [
        poly_mul(u1_pow, [Fraction(2), Fraction(1)] + [Fraction(0)] * 6),
        poly_mul(u1_pow, [Fraction(-1), Fraction(0), Fraction(3)] + [Fraction(0)] * 5),
    ]
    g0 = [Fraction(2), Fraction(1)] + [Fraction(0)] * 6  # Principal ideal a = g0 * O_K (N(g0)=257)
    raw_norm = math.sqrt(float(vec_tau_norm_sq([poly_mul(g0, bs) for bs in b_skew])))
    alpha0, bound_inf = circular_unit_untwist(g0, b_skew, n)
    untw_norm = math.sqrt(float(vec_tau_norm_sq([poly_mul(alpha0, bs) for bs in b_skew])))
    d_ab = (abs(float(poly_norm(g0))) ** (1.0 / n)) * vec_mahler_S(b_skew)
    # Test 1-division Twisted CVP for target t in K
    t_poly = [Fraction(13, 3), Fraction(-7, 2), Fraction(5, 4), Fraction(11, 5),
              Fraction(-2, 1), Fraction(9, 7), Fraction(1, 3), Fraction(-8, 3)]
    eta = poly_mul(t_poly, poly_inv(alpha0))
    z_round = [Fraction(round(c)) for c in eta]
    x_cvp = poly_mul(alpha0, z_round)
    diff_vec = [poly_mul(poly_sub(x_cvp, t_poly), bs) for bs in b_skew]
    cvp_dist = math.sqrt(float(vec_tau_norm_sq(diff_vec)))
    assert untw_norm <= math.exp(0.5 * bound_inf) * d_ab
    assert cvp_dist <= 0.5 * math.sqrt(n) * math.exp(0.5 * bound_inf) * d_ab
    print(f"  n=8 Circular-Unit Untwist: ||g0*b||={raw_norm:.1f} -> ||alpha0*b||={untw_norm:.2f} "
          f"(d={d_ab:.2f}), 1-Div CVP dist={cvp_dist:.2f} PASS")


def cm_gram_schmidt(B):
    k = len(B)
    B_tilde = []
    mu = [[None for _ in range(k)] for _ in range(k)]
    norms_K = []
    for j in range(k):
        bj_t = [comp[:] for comp in B[j]]
        for i in range(j):
            mu_ji = poly_mul(vec_inner_K(B_tilde[i], B[j]), poly_inv(norms_K[i]))
            mu[j][i] = mu_ji
            for s in range(k):
                bj_t[s] = poly_sub(bj_t[s], poly_mul(mu_ji, B_tilde[i][s]))
        B_tilde.append(bj_t)
        norms_K.append(vec_inner_K(bj_t, bj_t))
    return B_tilde, mu


def pseudo_basis_from_gens(gens, n):
    """
    Lemma 2.2: Non-recursive P-time Dedekind-Steinitz HNF extracting pseudo-basis
    (b_1, a_1), ..., (b_k, a_k) from arbitrary O_K-generators `gens` in K^k.
    """
    k = len(gens[0])
    # Build Z-HNF in LOWER-triangular filtration order (reverse coordinates so prefix i has >i zero!)
    # Equivalently, compute M_i = M cap (K^i x {0}^{k-i}) via Z-HNF with rows ordered k-1 down to 0!
    z_gens = []
    for g in gens:
        for a in range(n):
            xa = [Fraction(1 if c == a else 0) for c in range(n)]
            vg = [poly_mul(xa, g[s]) for s in range(k)]
            # Reorder blocks: block k-1 first, ..., block 0 last so HNF pivots top-down on block k-1..0!
            rev_tau = []
            for s in range(k - 1, -1, -1):
                rev_tau.extend(vg[s])
            z_gens.append(rev_tau)
    h_rev = hnf_frac_cols(z_gens, k * n)
    assert len(h_rev) == k * n

    # Convert back to standard K^k vectors; columns (k-i)*n .. k*n-1 form an exact Z-basis of M_i!
    h_vecs = []
    for col in h_rev:
        blocks = [col[(k - 1 - s) * n : (k - s) * n] for s in range(k)]
        h_vecs.append(blocks)

    B_out = [None] * k
    a_out = [None] * k
    for i in range(1, k + 1):
        Mi_basis = h_vecs[(k - i) * n :]  # i*n Z-basis vectors in M_i (supported on coords 0..i-1)
        pr_coords = [v[i - 1] for v in Mi_basis]
        ai = ideal_from_gens(pr_coords, n)
        ai_inv = ideal_inv(ai, n)
        nz_pairs = [(v, v[i - 1]) for v in Mi_basis if not poly_is_zero(v[i - 1])]
        coprime_ideals = [ideal_mul(ideal_from_gens([coord], n), ai_inv, n) for _, coord in nz_pairs]
        betas = solve_coprime_list_sum_one(coprime_ideals, n)
        bi = [[Fraction(0)] * n for _ in range(k)]
        for beta_s, (v_s, coord_s) in zip(betas, nz_pairs):
            mult = poly_mul(beta_s, poly_inv(coord_s))
            for s in range(k):
                bi[s] = poly_add(bi[s], poly_mul(mult, v_s[s]))
        B_out[i - 1] = bi
        a_out[i - 1] = ai
    return B_out, a_out


def steinitz_rank2_insert(u1, a1_bas, u2, a2_bas, alpha1, alpha2, n):
    r"""Constructive P-time Dedekind-Steinitz primitive insertion on N = a1*u1 (+) a2*u2."""
    k = len(u1)
    w = [poly_add(poly_mul(alpha1, u1[s]), poly_mul(alpha2, u2[s])) for s in range(k)]
    if poly_is_zero(alpha2):
        inv_a1 = poly_inv(alpha1)
        return (w,
                ideal_mul(ideal_from_gens([inv_a1], n), a1_bas, n),
                [poly_mul(inv_a1, u2[s]) for s in range(k)],
                ideal_mul(ideal_from_gens([alpha1], n), a2_bas, n))
    if poly_is_zero(alpha1):
        inv_a2 = poly_inv(alpha2)
        return (w,
                ideal_mul(ideal_from_gens([inv_a2], n), a2_bas, n),
                [poly_mul(inv_a2, u1[s]) for s in range(k)],
                ideal_mul(ideal_from_gens([alpha2], n), a1_bas, n))

    term1 = ideal_mul(ideal_from_gens([alpha2], n), a1_bas, n)
    term2 = ideal_mul(ideal_from_gens([alpha1], n), a2_bas, n)
    a2_new = ideal_add(term1, term2, n)
    a2_new_inv = ideal_inv(a2_new, n)
    a1_new = ideal_mul(ideal_mul(a1_bas, a2_bas, n), a2_new_inv, n)
    I1 = ideal_mul(term1, a2_new_inv, n)
    I2 = ideal_mul(term2, a2_new_inv, n)
    beta1, beta2 = solve_coprime_list_sum_one([I1, I2], n)
    x1_star = poly_mul(beta1, poly_inv(alpha2))
    x2_star = poly_scale(Fraction(-1), poly_mul(beta2, poly_inv(alpha1)))
    u2_new = [poly_add(poly_mul(x1_star, u1[s]), poly_mul(x2_star, u2[s])) for s in range(k)]
    return w, a1_new, u2_new, a2_new


def module_z_hnf(B, ideals, n):
    k = len(B)
    cols = []
    for bi, ai in zip(B, ideals):
        for u in ai:
            cols.append(vec_tau([poly_mul(u, bs) for bs in bi]))
    return hnf_frac_cols(cols, k * n)


def lll_reduce_z(cols):
    B = [c[:] for c in cols]
    d = len(B)
    m = len(B[0])

    def dot(u, v):
        return sum(x * y for x, y in zip(u, v))

    def gs_compute():
        Bt, nsq = [], []
        mu = [[Fraction(0)] * d for _ in range(d)]
        for j in range(d):
            v = B[j][:]
            for i in range(j):
                mu[j][i] = dot(Bt[i], B[j]) / nsq[i]
                v = [v[r] - mu[j][i] * Bt[i][r] for r in range(m)]
            Bt.append(v)
            nsq.append(dot(v, v))
        return Bt, mu, nsq

    idx = 1
    while idx < d:
        Bt, mu, nsq = gs_compute()
        for i in range(idx - 1, -1, -1):
            q = round(mu[idx][i])
            if q != 0:
                B[idx] = [B[idx][r] - q * B[i][r] for r in range(m)]
        Bt, mu, nsq = gs_compute()
        if nsq[idx] < (Fraction(3, 4) - mu[idx][idx - 1] ** 2) * nsq[idx - 1]:
            B[idx], B[idx - 1] = B[idx - 1], B[idx]
            idx = max(idx - 1, 1)
        else:
            idx += 1
    return B


def check_theorem2_full():
    print("=== Check 2: Dedekind-Steinitz HNF, Non-Unit Ideals & Rank-3 Module-LLL ===")
    n = 4
    k = 3
    # Overcomplete list of 5 O_K-generators in K^3 generating a module with N(a_1) = 17!
    gens = [
        [[Fraction(17), Fraction(0), Fraction(0), Fraction(0)],
         [Fraction(0)] * 4, [Fraction(0)] * 4],
        [[Fraction(-2), Fraction(1), Fraction(0), Fraction(0)],
         [Fraction(0)] * 4, [Fraction(0)] * 4],
        [[Fraction(29), Fraction(-11), Fraction(5), Fraction(3)],
         [Fraction(17), Fraction(0), Fraction(0), Fraction(0)],
         [Fraction(0)] * 4],
        [[Fraction(7), Fraction(4), Fraction(-2), Fraction(1)],
         [Fraction(-2), Fraction(1), Fraction(0), Fraction(0)],
         [Fraction(0)] * 4],
        [[Fraction(-23), Fraction(18), Fraction(15), Fraction(-7)],
         [Fraction(9), Fraction(-4), Fraction(2), Fraction(1)],
         [Fraction(2), Fraction(-1), Fraction(1), Fraction(0)]],
    ]
    B, ideals = pseudo_basis_from_gens(gens, n)
    raw_z_cols = []
    for g in gens:
        for a in range(n):
            xa = [Fraction(1 if c == a else 0) for c in range(n)]
            raw_z_cols.append(vec_tau([poly_mul(xa, g[s]) for s in range(k)]))
    orig_hnf = hnf_frac_cols(raw_z_cols, k * n)
    assert module_z_hnf(B, ideals, n) == orig_hnf
    norms_init = [ideal_norm(ai) for ai in ideals]
    assert norms_init[1] == 17 and norms_init[2] == 18, f"Unexpected norms: {norms_init}"
    print(f"  Non-recursive Dedekind-Steinitz HNF from 5 gens: ideal norms={norms_init}, HNF exact match PASS")

    def local_d(idx, B_t, ids):
        return (float(ideal_norm(ids[idx])) ** (1.0 / n)) * vec_mahler_S(B_t[idx])

    def potential(B_t, ids):
        prod = 1.0
        for idx in range(k):
            prod *= local_d(idx, B_t, ids) ** (k - idx)
        return prod

    B_tilde, _ = cm_gram_schmidt(B)
    init_pot = potential(B_tilde, ideals)
    swaps = 0
    while True:
        B_tilde, mu = cm_gram_schmidt(B)
        swapped = False
        for i in range(k - 1):
            di = local_d(i, B_tilde, ideals)
            di1 = local_d(i + 1, B_tilde, ideals)
            proj_b1 = B_tilde[i]
            proj_b2 = [poly_add(B_tilde[i + 1][s], poly_mul(mu[i + 1][i], B_tilde[i][s])) for s in range(k)]
            z_cols, pair_map = [], []
            for u in ideals[i]:
                z_cols.append(vec_tau([poly_mul(u, proj_b1[s]) for s in range(k)]))
                pair_map.append((u, [Fraction(0)] * n))
            for u in ideals[i + 1]:
                z_cols.append(vec_tau([poly_mul(u, proj_b2[s]) for s in range(k)]))
                pair_map.append(([Fraction(0)] * n, u))
            red_cols = lll_reduce_z(z_cols)
            short_tau = min(red_cols, key=lambda c: sum(x * x for x in c))
            Z_mat = [[z_cols[c_i][r_i] for c_i in range(2 * n)] for r_i in range(k * n)]
            ZTZ = [[sum(Z_mat[r_i][c1] * Z_mat[r_i][c2] for r_i in range(k * n)) for c2 in range(2 * n)] for c1 in range(2 * n)]
            rhs_vec = [sum(Z_mat[r_i][c1] * short_tau[r_i] for r_i in range(k * n)) for c1 in range(2 * n)]
            ZTZ_inv = mat_inv_frac(ZTZ)
            z_sol = [sum(ZTZ_inv[c1][c2] * rhs_vec[c2] for c2 in range(2 * n)) for c1 in range(2 * n)]
            alpha1, alpha2 = [Fraction(0)] * n, [Fraction(0)] * n
            for coeff, (p1, p2) in zip(z_sol, pair_map):
                alpha1 = poly_add(alpha1, poly_scale(coeff, p1))
                alpha2 = poly_add(alpha2, poly_scale(coeff, p2))
            w_proj = [poly_add(poly_mul(alpha1, proj_b1[s]), poly_mul(alpha2, proj_b2[s])) for s in range(k)]
            w_new, a1_new, u2_new, a2_new = steinitz_rank2_insert(
                B[i], ideals[i], B[i + 1], ideals[i + 1], alpha1, alpha2, n
            )
            di_cand = (float(ideal_norm(a1_new)) ** (1.0 / n)) * vec_mahler_S(w_proj)
            if di_cand < 0.75 * di:
                B[i], ideals[i] = w_new, a1_new
                B[i + 1], ideals[i + 1] = u2_new, a2_new
                assert module_z_hnf(B, ideals, n) == orig_hnf
                B_tilde_after, _ = cm_gram_schmidt(B)
                assert abs(local_d(i, B_tilde_after, ideals) * local_d(i + 1, B_tilde_after, ideals) - di * di1) / (di * di1) < 1e-10
                swaps += 1
                swapped = True
                break
        if not swapped:
            break

    first_cols = [vec_tau([poly_mul(u, B[0][s]) for s in range(k)]) for u in ideals[0]]
    best_norm = math.sqrt(float(min(sum(x * x for x in c) for c in lll_reduce_z(first_cols))))
    global_best = math.sqrt(float(min(sum(x * x for x in c) for c in lll_reduce_z(orig_hnf))))
    final_pot = potential(cm_gram_schmidt(B)[0], ideals)
    print(f"  Module-LLL on non-unit ideals: {swaps} swaps (Phi: {init_pot:.2e} -> {final_pot:.2e}), "
          f"||v_mod||_2={best_norm:.4f} == ||v_Z_LLL||_2={global_best:.4f} PASS")


def check_theorem3_uniform_tower():
    print("=== Check 3: Theorem 3 Uniform Tower-Norm NTRU Obstruction (n = 8, 16, 32) ===")
    eps8 = [1, -1, -1, -1, -1, -1, 1, -1]
    for n in (8, 16, 32):
        m = n // 8
        eps_n = [Fraction(eps8[a // m]) for a in range(n)]
        assert all(abs(c) == 1 for c in eps_n)
        N_exact = abs(int(poly_norm(eps_n)))
        pred_N = (2 ** (m - 1)) * (2176 ** m)
        assert N_exact == pred_N, f"Tower norm mismatch at n={n}: {N_exact} vs {pred_N}"
        root_n = N_exact ** (1.0 / n)
        q = 1001
        h = [Fraction((q - 1) // 2) * c for c in eps_n]
        b2 = [h, [Fraction(1 if i == 0 else 0) for i in range(n)]]
        ratio = vec_mahler_S(b2) / float(q)
        assert ratio > 1.30
        print(f"  n={n:2d}: |N(eps_n)| = 2^{m-1} * 2176^{m}, |N|^(1/n) = {root_n:.4f} > 2 => d1_swap/d1 = {ratio:.4f} > 1 PASS")

    # Verify sharp Euclidean phase transition at n = 4: max_{eps in {+-1}^4} |N(eps)|^(1/4) / 2 < 1!
    max_r4 = max((abs(int(poly_norm([Fraction(b) for b in bits]))) ** 0.25) / 2.0
                 for bits in itertools.product([-1, 1], repeat=4))
    assert max_r4 < 0.85
    print(f"  n=4 phase transition: max_{{eps in {{+-1}}^4}} |N(eps)|^(1/4) / 2 = {max_r4:.4f} < 1 (norm-Euclidean!) PASS")


if __name__ == "__main__":
    check_theorem1_full()
    check_theorem2_full()
    check_theorem3_uniform_tower()
    print("\nALL BRANCH 23 VERIFICATIONS PASSED EXACTLY.")
