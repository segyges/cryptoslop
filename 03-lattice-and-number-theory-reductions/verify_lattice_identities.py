"""Exact algebraic and numerical verification for Branch 03:
1. Cyclotomic coefficient vs canonical embedding Parseval identity and module SIVP equality
   over Z[x]/(x^n + 1) (n = 2^l), plus explicit counterexample over reducible Z[x]/(x^2 - 1).
2. Exact q-ary lattice duality (Lambda_q^perp(A))* = (1/q) Lambda_q(A^T) for composite q and
   rank-deficient A via integer Hermite Normal Form.
3. Exact verification of Banaszczyk and Gaussian tail constants used in GapSIVP / Decision-LWE proofs.
"""

import cmath
import itertools
import math
from fractions import Fraction


def hnf_col_integer(mat):
    """Compute column-style Hermite Normal Form of an integer matrix (m x cols) of full row rank m."""
    m = len(mat)
    cols = len(mat[0])
    A = [[int(x) for x in row] for row in mat]
    piv_col = 0
    for r in range(m):
        # Make row r have at most one nonzero from piv_col..cols-1 via Euclidean column ops
        while True:
            nonzeros = [c for c in range(piv_col, cols) if A[r][c] != 0]
            if not nonzeros:
                raise ValueError("Matrix does not have full row rank")
            if len(nonzeros) == 1:
                c0 = nonzeros[0]
                if c0 != piv_col:
                    for i in range(m):
                        A[i][piv_col], A[i][c0] = A[i][c0], A[i][piv_col]
                if A[r][piv_col] < 0:
                    for i in range(m):
                        A[i][piv_col] = -A[i][piv_col]
                break
            # Find smallest |A[r][c]|
            c_min = min(nonzeros, key=lambda c: abs(A[r][c]))
            for c in nonzeros:
                if c == c_min:
                    continue
                q_div = A[r][c] // A[r][c_min]
                for i in range(m):
                    A[i][c] -= q_div * A[i][c_min]
        # Reduce previous columns 0..piv_col-1
        for c in range(piv_col):
            q_div = A[r][c] // A[r][piv_col]
            for i in range(m):
                A[i][c] -= q_div * A[i][piv_col]
        piv_col += 1
    return [[A[i][j] for j in range(m)] for i in range(m)]


def det_fraction(M):
    """Exact rational determinant of square matrix M."""
    n = len(M)
    A = [[Fraction(x) for x in row] for row in M]
    det = Fraction(1)
    for i in range(n):
        piv = next((r for r in range(i, n) if A[r][i] != 0), None)
        if piv is None:
            return Fraction(0)
        if piv != i:
            A[i], A[piv] = A[piv], A[i]
            det = -det
        det *= A[i][i]
        for r in range(i + 1, n):
            factor = A[r][i] / A[i][i]
            for c in range(i, n):
                A[r][c] -= factor * A[i][c]
    return det


def inv_transpose_fraction(M):
    """Compute (M^{-1})^T in exact Fraction arithmetic."""
    n = len(M)
    aug = [
        [Fraction(M[i][j]) for j in range(n)] + [Fraction(1 if i == j else 0) for j in range(n)]
        for i in range(n)
    ]
    for i in range(n):
        piv = next(r for r in range(i, n) if aug[r][i] != 0)
        aug[i], aug[piv] = aug[piv], aug[i]
        piv_val = aug[i][i]
        aug[i] = [x / piv_val for x in aug[i]]
        for r in range(n):
            if r != i and aug[r][i] != 0:
                f = aug[r][i]
                aug[r] = [aug[r][c] - f * aug[i][c] for c in range(2 * n)]
    inv = [row[n:] for row in aug]
    return [[inv[j][i] for j in range(n)] for i in range(n)]


def verify_cyclotomic_isometry_and_sivp():
    # 1. Check ||sigma(f)||_2^2 == n * ||tau(f)||_2^2 for n = 2, 4, 8
    for n in (2, 4, 8):
        roots = [cmath.exp(1j * math.pi * (2 * j + 1) / n) for j in range(n)]
        for coeffs in [(1, -2) + (0,) * (n - 2), tuple(range(1, n + 1)), ((3, -1, 4, -5) * 2)[:n]]:
            tau_sq = sum(c * c for c in coeffs)
            sigma_sq = sum(abs(sum(coeffs[t] * (z**t) for t in range(n))) ** 2 for z in roots)
            assert abs(sigma_sq - n * tau_sq) < 1e-9, (n, coeffs, sigma_sq, n * tau_sq)

    # 2. Check reducible ring R_red = Z[x]/(x^2 - 1), k = 1 (m = 2):
    # Take module M generated over R_red by (1 + x) and 5*(1 - x), i.e. Z-basis (1, 1) and (5, -5).
    # Over Z: u1 = (1, 1) has ||u1||_2 = sqrt(2), u2 = (5, -5) has ||u2||_2 = sqrt(50),
    # WAIT: take M = Z*(1, 1) + Z*(10, -10).
    # In Z^2: lambda_1 = sqrt(2), lambda_2 = sqrt(200) = 10*sqrt(2).
    # Wait: what is an R_red-free generator (single element v in M spanning K_red = Q[x]/(x^2-1) over K_red)?
    # u1 = 1 + x is a ZERO DIVISOR in Q[x]/(x^2-1), as is u2 = 10*(1 - x)!
    # Neither u1 nor u2 alone is K_red-free; the shortest K_red-free element is u1 + u2 = (11, -9),
    # which has norm sqrt(121 + 81) = sqrt(202) > sqrt(200) = lambda_2(M)!
    lam2_Z_sq = 200  # max(||(1,1)||^2, ||(10,-10)||^2)
    best_free_sq = min(
        (a * 1 + b * 10) ** 2 + (a * 1 - b * 10) ** 2
        for a in range(-5, 6)
        for b in range(-5, 6)
        if a != 0 and b != 0  # non-zero-divisor in Q[x]/(x^2-1) requires a != 0 and b != 0
    )
    assert best_free_sq == 202 > lam2_Z_sq
    print(f"[OK] Reducible Z[x]/(x^2-1) counterexample verified: lambda_1^(R_red)^2 = {best_free_sq} > lambda_2^(Z)^2 = {lam2_Z_sq}")

    # 3. Check irreducible R = Z[x]/(x^2 + 1), k = 2 (m = 4): lambda_2^R(M) == lambda_4^Z(M)
    # Generator matrix in R^2: v1 = (1 + 2x, x), v2 = (3, 1 - x)
    # Z-basis columns from v1, x*v1, v2, x*v2 in Z^4:
    B_cols = [
        [1, 2, 0, 1],    # v1
        [-2, 1, -1, 0],  # x*v1
        [3, 0, 1, -1],   # v2
        [0, 3, 1, 1],    # x*v2
    ]
    B = [[B_cols[j][i] for j in range(4)] for i in range(4)]
    assert det_fraction(B) != 0
    # Enumerate all lattice vectors in coeff box [-3, 3]^4
    vecs = []
    for z in itertools.product(range(-3, 4), repeat=4):
        if any(z):
            v = [sum(B[i][j] * z[j] for j in range(4)) for i in range(4)]
            vecs.append((sum(x * x for x in v), v))
    vecs.sort(key=lambda t: t[0])

    # Compute lambda_4^Z
    indep_Z = []
    for norm_sq, v in vecs:
        cand = indep_Z + [v]
        # Check Q-rank of cand
        k_len = len(cand)
        gram = [[sum(cand[a][t] * cand[b][t] for t in range(4)) for b in range(k_len)] for a in range(k_len)]
        if det_fraction(gram) != 0:
            indep_Z.append(v)
            if len(indep_Z) == 4:
                lam4_Z_sq = norm_sq
                break

    # Compute lambda_2^R (2 K-linearly independent vectors over Q[i] = Q[x]/(x^2+1))
    def k_indep_pair(u, w):
        # u = (u0 + i u1, u2 + i u3), w = (w0 + i w1, w2 + i w3); det in Q[i] != 0
        # det = (u0 + i u1)*(w2 + i w3) - (u2 + i u3)*(w0 + i w1)
        re = (u[0] * w[2] - u[1] * w[3]) - (u[2] * w[0] - u[3] * w[1])
        im = (u[0] * w[3] + u[1] * w[2]) - (u[2] * w[1] + u[3] * w[0])
        return (re != 0) or (im != 0)

    u_first = vecs[0][1]
    for norm_sq, w in vecs[1:]:
        if k_indep_pair(u_first, w):
            lam2_R_sq = norm_sq
            break
    assert lam2_R_sq == lam4_Z_sq, (lam2_R_sq, lam4_Z_sq)
    print(f"[OK] Irreducible Z[x]/(x^2+1) module rank-2 identity verified: lambda_2^R^2 == lambda_4^Z^2 == {lam4_Z_sq}")


def verify_qary_duality():
    # Composite q = 12, rank-deficient / non-surjective A in Z_12^(2 x 3)
    q = 12
    A = [
        [2, 4, 6],
        [4, 8, 0],
    ]  # mod 12 image has composite invariant factors!
    m = 3
    # Enumerate Lambda_q^perp(A) in [0, q)^3 + q Z^3 via generating columns
    cosets_perp = [
        x for x in itertools.product(range(q), repeat=m)
        if all(sum(A[r][c] * x[c] for c in range(m)) % q == 0 for r in range(len(A)))
    ]
    gen_perp = [[q if i == j else 0 for j in range(m)] + [x[i] for x in cosets_perp] for i in range(m)]
    B_perp = hnf_col_integer(gen_perp)
    B_perp_dual = inv_transpose_fraction(B_perp)

    # Enumerate (1/q) Lambda_q(A^T) via generating columns
    cosets_primal = set()
    for s in itertools.product(range(q), repeat=len(A)):
        y = tuple(sum(A[r][c] * s[r] for r in range(len(A))) % q for c in range(m))
        cosets_primal.add(y)
    gen_primal = [[q if i == j else 0 for j in range(m)] + [y[i] for y in cosets_primal] for i in range(m)]
    B_primal = hnf_col_integer(gen_primal)
    B_scaled_primal = [[Fraction(B_primal[i][j], q) for j in range(m)] for i in range(m)]

    # Check B_perp_dual and B_scaled_primal generate the exact same lattice:
    # (B_perp_dual)^{-1} * B_scaled_primal = B_perp^T * B_scaled_primal must be integer unimodular!
    U = [
        [sum(Fraction(B_perp[t][i]) * B_scaled_primal[t][j] for t in range(m)) for j in range(m)]
        for i in range(m)
    ]
    assert all(U[i][j].denominator == 1 for i in range(m) for j in range(m)), U
    assert abs(det_fraction(U)) == 1, det_fraction(U)
    print(f"[OK] Exact q-ary duality (Lambda_q^perp(A))* == (1/q) Lambda_q(A^T) verified for composite q={q}, |im(A)|={len(cosets_primal)}")


def verify_constants():
    banaszczyk_c1 = math.sqrt(2 * math.pi * math.e) * math.exp(-math.pi)
    assert banaszczyk_c1 < 0.2, banaszczyk_c1
    prob_narrow = math.erf(math.sqrt(math.pi))  # Pr[|N(0,1)| <= sqrt(2*pi)]
    prob_wide = math.erf(math.sqrt(math.pi) / 4.0)  # Pr[|N(0,1)| <= sqrt(2*pi)/4]
    sd_lower = (prob_narrow - 0.2) - (prob_wide + 0.2)  # even at m=1! For m>=2, 5^(-m) <= 0.04
    sd_m2 = (prob_narrow - 0.04) - (prob_wide + 0.04)
    assert banaszczyk_c1 < 0.18
    assert prob_narrow > 0.987
    assert prob_wide < 0.470
    assert sd_m2 > 0.43
    print(
        f"[OK] Constants verified: sqrt(2*pi*e)*e^(-pi) = {banaszczyk_c1:.6f} < 1/5, "
        f"erf(sqrt(pi)) = {prob_narrow:.6f}, erf(sqrt(pi)/4) = {prob_wide:.6f}, SD(m>=2) >= {sd_m2:.4f}"
    )


if __name__ == "__main__":
    verify_cyclotomic_isometry_and_sivp()
    verify_qary_duality()
    verify_constants()
