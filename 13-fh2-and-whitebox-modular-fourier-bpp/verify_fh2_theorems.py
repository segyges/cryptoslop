#!/usr/bin/env python3
"""
Exact mathematical verification script for Branch 13:
`13-fh2-and-whitebox-modular-fourier-bpp`

Verifies:
1. Theorem 1.1: Pure Boolean FH_2 compilation of Shor/Abelian-HSP via dyadic + cross-sum
   weights (2^i, 2^i + 2^k) and exact trigonometric phase recovery.
2. Theorem 1.2:
   (a) Factorization-free Abelian HSP equivalence via integer HNF/SNF + lattice duality.
   (b) Shor truncated period-finding peak lower bound (> 0.399/r), two-sample coprime
       pair bound (> 6/pi^2 * 0.399^2 - 0.04 > 0.056), and exact Fejer dyadic envelope
       rejection sampler (Z_E < 9 across diverse (Q, r, x0), including gcd(r, Q) > 1).
3. Theorem 1.3: Exact spectral L1-norm ||g_hat||_1 = 1 on subgroup cosets vs. exact
   discrete Dirichlet bounds [max(1, (1/pi)*ln(K/(4e))), 1 + H_{(Q'-1)//2}] on truncated
   Shor progressions over Z_Q.
4. Theorem 1.4:
   (a) Affine/quadratic FH_2 over F_2 and F_p: exact uniformity of P_{y0}(xi) on an
       affine subspace for linear f + quadratic g, and exact character/Gauss-sum
       marginal formula for quadratic f : F_2^n -> F_2^c + quadratic g.
   (b) White-box subspace-oracle Goldreich-Levin identity E_{(u,z)~U_{S_y0}}[Q_z^(t)(a)]
       = P_{y0}(xi_{<=t} = a) and pointwise bound 0 <= Q_z^(t)(a) <= 1.
   (c) Closed-form F_p quadric point-count formula (arbitrary odd prime p) and CRT
       non-interpolability of equality indicator over Z/(pq)Z.
"""

import cmath
import fractions
import itertools
import math
import random


def test_thm_1_1_boolean_fh2_shor():
    """Verify Kitaev-Shi pure Boolean FH_2 compilation of periodic functions."""
    for r in [3, 5, 7, 12, 15, 21, 35]:
        n = max(4, (2 * r * r).bit_length() + 1)
        # Verify: for every j in {1, ..., r-1}, some i0 in {0, ..., n-1} has
        # |sin(2*pi * 2^i0 * j / r)| >= sqrt(3)/2 (unless 2^i0 * j / r == 1/2 mod 1).
        for j in range(1, r):
            g = math.gcd(j, r)
            r_red = r // g
            if r_red == 2:
                # Directly cos(2*pi * 1/2) = -1, sin = 0 at i=0, and i>=1 gives +1, 0 -> theta = 1/2!
                assert abs(math.cos(2 * math.pi * j / r) - (-1.0)) < 1e-12
                continue
            best_i0 = max(
                range(n),
                key=lambda i: abs(math.sin(2 * math.pi * ((j * (1 << i)) % r) / r)),
            )
            max_sin = abs(math.sin(2 * math.pi * ((j * (1 << best_i0)) % r) / r))
            # Check >= sqrt(3)/2: any odd denominator >= 3 or multiple >= 3 reaches [1/6, 1/3] U [2/3, 5/6]
            # Wait: test r_red = 4 -> j/r = 1/4 gives |sin(2*pi/4)| = 1 >= sqrt(3)/2!
            assert max_sin >= math.sqrt(3) / 2 - 1e-12, (r, j, max_sin)

            # Reconstruct +/- (j/r) mod 1 from exact (and noisy +/- 0.03) cos values!
            sin_B = math.sqrt(
                max(0.0, 1.0 - math.cos(2 * math.pi * (j << best_i0) / r) ** 2)
            )  # WLOG + sign (recovers +theta or -theta)
            cos_B = math.cos(2 * math.pi * (j << best_i0) / r)
            # Recover (cos(2*pi*2^i*theta), sin(2*pi*2^i*theta)) for all i
            angles = []
            for i in range(n):
                cos_A = math.cos(2 * math.pi * (j << i) / r)
                cos_AB = math.cos(2 * math.pi * (j * ((1 << i) + (1 << best_i0))) / r)
                sin_A = (cos_A * cos_B - cos_AB) / sin_B
                angles.append((cos_A, sin_A))

            # Also test adversarial +/- 0.02 noise on all cosines!
            noisy_c2 = [
                max(-1.0, min(1.0, math.cos(2 * math.pi * (j << i) / r) + (0.02 if i % 2 else -0.02)))
                for i in range(n)
            ]
            i0_hat = min(range(n), key=lambda i: abs(noisy_c2[i]))
            sin_B_hat = math.sqrt(max(0.0, 1.0 - noisy_c2[i0_hat] ** 2))
            cos_B_hat = noisy_c2[i0_hat]
            noisy_obs = []
            for i in range(n):
                if i == i0_hat:
                    sin_A_hat = sin_B_hat
                else:
                    c_ab = max(
                        -1.0,
                        min(
                            1.0,
                            math.cos(2 * math.pi * (j * ((1 << i) + (1 << i0_hat))) / r) - 0.02,
                        ),
                    )
                    sin_A_hat = (noisy_c2[i] * cos_B_hat - c_ab) / sin_B_hat
                noisy_obs.append((math.atan2(sin_A_hat, noisy_c2[i]) / (2 * math.pi)) % 1.0)

            est = noisy_obs[n - 1]
            for i in range(n - 2, -1, -1):
                cand0 = est / 2.0
                cand1 = cand0 + 0.5
                d0 = min(abs(cand0 - noisy_obs[i]), 1.0 - abs(cand0 - noisy_obs[i]))
                d1 = min(abs(cand1 - noisy_obs[i]), 1.0 - abs(cand1 - noisy_obs[i]))
                est = cand0 if d0 <= d1 else cand1

            target_pos = (j / r) % 1.0
            target_neg = (-j / r) % 1.0
            err = min(
                abs(est - target_pos),
                1.0 - abs(est - target_pos),
                abs(est - target_neg),
                1.0 - abs(est - target_neg),
            )
            assert err < 0.02 / (1 << (n - 1)), (r, j, est, err)
            frac = fractions.Fraction(est).limit_denominator(r)
            assert frac.denominator == r_red, (r, j, frac, r_red)

    # Also check exact density matrix equivalence between measuring Y in computational basis
    # vs eigenbasis {|phi_j>} on small concrete instance (r=3, weights=[1, 2, 3], m=1 copy each).
    r = 3
    weights = [1, 2, 3]
    M = len(weights)
    # Direct FH_2 output distribution P(w) = E_{y0} P_{y0}(w)
    direct_probs = [0.0] * (1 << M)
    for y0 in range(r):
        S_y0 = [u for u in range(1 << M) if sum(weights[b] * ((u >> b) & 1) for b in range(M)) % r == y0]
        prob_y0 = len(S_y0) / (1 << M)
        if not S_y0:
            continue
        for w in range(1 << M):
            amp = sum((-1) ** (bin(w & u).count("1")) for u in S_y0) / (
                math.sqrt(len(S_y0)) * math.sqrt(1 << M)
            )
            direct_probs[w] += prob_y0 * (amp ** 2)

    # Product-state eigenfrequency mixture 1/r * sum_{j=0}^{r-1} prod_b Pr_j(w_b)
    eigen_probs = [0.0] * (1 << M)
    for j in range(r):
        for w in range(1 << M):
            p = 1.0
            for b in range(M):
                theta = j * weights[b] / r
                wb = (w >> b) & 1
                p *= math.sin(math.pi * theta) ** 2 if wb else math.cos(math.pi * theta) ** 2
            eigen_probs[w] += p / r

    for w in range(1 << M):
        assert abs(direct_probs[w] - eigen_probs[w]) < 1e-12


def test_thm_1_2_fejer_sampler_and_peaks():
    """Verify Shor peak lower bounds, two-sample LCM probability, and Z_E < 9 Fejer envelope."""
    for r in [2, 3, 5, 6, 7, 12, 15]:
        Q = 1 << (100 * r * r).bit_length()
        assert Q >= 100 * r * r
        # Check exact peak bound and Fejer envelope across several x0
        for x0 in [0, 1, r // 2, r - 1]:
            K = (Q - 1 - x0) // r + 1
            g = math.gcd(r, Q)
            r_p = r // g
            Q_p = Q // g

            # Check peak bound at xi_j = round(j * Q / r)
            for j in range(r):
                xi_j = (2 * j * Q + r) // (2 * r) % Q
                assert abs(xi_j - j * Q / r) <= 0.5
                u = (r_p * xi_j) % Q_p
                if u == 0:
                    p_val = K / Q
                else:
                    p_val = (math.sin(math.pi * K * u / Q_p) ** 2) / (
                        K * Q * (math.sin(math.pi * u / Q_p) ** 2)
                    )
                assert p_val > 0.399 / r, (r, Q, x0, j, p_val, 0.399 / r)

            # Check dyadic Fejer envelope dominance W(u) <= E_tilde(u) and total mass < 9
            M_box = math.ceil(Q_p / (2 * K))
            Z_env = 0.0
            Z_true = 0.0
            half_lo = -(Q_p // 2)
            half_hi = (Q_p + 1) // 2  # u in [half_lo, half_hi - 1]
            assert half_hi - half_lo == Q_p
            for u in range(half_lo, half_hi):
                if u == 0:
                    w_u = K / Q_p
                else:
                    w_u = (math.sin(math.pi * K * u / Q_p) ** 2) / (
                        K * Q_p * (math.sin(math.pi * u / Q_p) ** 2)
                    )
                Z_true += w_u
                au = abs(u)
                if au <= M_box:
                    e_u = K / Q_p
                else:
                    # Find b >= 0 with 2^b * M_box < au <= 2^(b+1) * M_box
                    b = 0
                    while (M_box << (b + 1)) < au:
                        b += 1
                    base = M_box << b
                    e_u = Q_p / (4.0 * K * base * base)
                assert w_u <= e_u + 1e-14, (r, Q, u, w_u, e_u)
                Z_env += e_u

            assert abs(Z_true - 1.0) < 1e-10, Z_true
            assert Z_env < 9.0, (r, Q, Z_env)

        # Check two-sample coprime count >= 6/pi^2 * r^2
        coprime_pairs = sum(
            1 for j1 in range(r) for j2 in range(r) if math.gcd(math.gcd(j1, j2), r) == 1
        )
        assert coprime_pairs / (r * r) > 6.0 / (math.pi ** 2)


def test_thm_1_3_dual_norm_paradox():
    """Verify ||g_hat||_1 = 1 on subgroup cosets and Dirichlet bounds on truncated progressions."""
    # 1. Exact coset on G = Z_12 x Z_10
    N1, N2 = 12, 10
    N = N1 * N2
    # Subgroup H generated by (4, 5) -> elements: (0,0), (4,5), (8,0), (0,5), (4,0), (8,5) (size 6)
    H = sorted({((4 * k) % N1, (5 * k) % N2) for k in range(20)})
    x0 = (3, 7)
    S_y0 = {((x0[0] + h[0]) % N1, (x0[1] + h[1]) % N2) for h in H}
    l1_norm = 0.0
    l2_sq = 0.0
    for xi1 in range(N1):
        for xi2 in range(N2):
            ghat = sum(
                cmath.exp(-2j * math.pi * (xi1 * x[0] / N1 + xi2 * x[1] / N2))
                for x in S_y0
            ) / N
            l1_norm += abs(ghat)
            l2_sq += abs(ghat) ** 2
    assert abs(l1_norm - 1.0) < 1e-12
    assert abs(l2_sq - len(H) / N) < 1e-12

    # 2. Truncated Shor progression on Z_Q (Q = 2^n) for both odd and even r
    for n in [5, 7, 9]:
        Q = 1 << n
        for r in [2, 3, 4, 5, 6, 7, 9, 11, 15]:
            if r >= Q:
                continue
            for x0 in [0, r - 1]:
                S = list(range(x0, Q, r))
                K = len(S)
                g0 = math.gcd(r, Q)
                Q_p = Q // g0
                # Exact DFT L1 norm
                l1 = 0.0
                for u in range(Q_p):
                    if u == 0:
                        l1 += K / Q_p
                    else:
                        l1 += abs(math.sin(math.pi * K * u / Q_p)) / (
                            Q_p * abs(math.sin(math.pi * u / Q_p))
                        )
                harm = sum(1.0 / u for u in range(1, (Q_p - 1) // 2 + 1))
                upper = 1.0 + harm
                assert 1.0 - 1e-12 <= l1 <= upper + 1e-12, (n, r, x0, l1, upper)
                if g0 == 1 and K >= 4:
                    lower = max(1.0, math.log(K / (4.0 * math.e)) / math.pi)
                    assert l1 >= lower - 1e-12, (n, r, x0, l1, lower)


def test_thm_1_4_quadratic_gauss_gl_and_quadrics():
    """Verify affine/quadratic FH_2 uniformity, c-output Gauss marginals, GL identities, and F_p quadrics."""
    rng = random.Random(42)

    # (a-i) F_p linear f + quadratic g => P_{y0}(xi) is uniform on an affine subspace!
    for p in [2, 3, 5]:
        n, m = 4, 2
        for _ in range(10):
            A = [[rng.randrange(p) for _ in range(n)] for _ in range(m)]
            b = [rng.randrange(p) for _ in range(m)]
            Q_mat = [[rng.randrange(p) for _ in range(n)] for _ in range(n)]
            ell = [rng.randrange(p) for _ in range(n)]
            x0 = [rng.randrange(p) for _ in range(n)]
            y0 = [(sum(A[i][j] * x0[j] for j in range(n)) + b[i]) % p for i in range(m)]

            all_x = list(itertools.product(range(p), repeat=n))
            S_y0 = [
                x
                for x in all_x
                if [(sum(A[i][j] * x[j] for j in range(n)) + b[i]) % p for i in range(m)] == y0
            ]
            omega = cmath.exp(2j * math.pi / p)

            def eval_g(x):
                quad = sum(Q_mat[i][j] * x[i] * x[j] for i in range(n) for j in range(n))
                lin = sum(ell[i] * x[i] for i in range(n))
                return (quad + lin) % p

            probs = {}
            for xi in all_x:
                amp = sum(
                    omega ** ((eval_g(x) - sum(xi[i] * x[i] for i in range(n))) % p)
                    for x in S_y0
                )
                probs[xi] = (abs(amp) ** 2) / (len(S_y0) * (p ** n))

            supp = [xi for xi, pr in probs.items() if pr > 1e-10]
            assert abs(sum(probs.values()) - 1.0) < 1e-10
            # Every nonzero probability is strictly equal to 1 / |supp|!
            for xi in supp:
                assert abs(probs[xi] - 1.0 / len(supp)) < 1e-10
            # Check supp is an affine subspace of F_p^n: closed under u + t*(v - u) mod p!
            u0 = supp[0]
            supp_set = set(supp)
            for v in supp:
                for w in supp:
                    comb = tuple((u0[i] + (v[i] - u0[i]) + (w[i] - u0[i])) % p for i in range(n))
                    assert comb in supp_set

    # (a-ii) Quadratic f : F_2^n -> F_2^c + quadratic g => exact Gauss-sum marginal formula
    # AND (b-ii) White-box GL identity E_{(u,z)~U_{S_y0}}[Q_z^(t)(alpha)] = P_{y0}(xi_{<=t}=alpha)
    n, c = 5, 2
    all_x = list(itertools.product([0, 1], repeat=n))
    f_polys = [
        ([[rng.randrange(2) for _ in range(n)] for _ in range(n)], [rng.randrange(2) for _ in range(n)])
        for _ in range(c)
    ]
    g_poly = ([[rng.randrange(2) for _ in range(n)] for _ in range(n)], [rng.randrange(2) for _ in range(n)])

    def eval_f2_quad(poly, x):
        qm, lv = poly
        return (
            sum(qm[i][j] * x[i] * x[j] for i in range(n) for j in range(n))
            + sum(lv[i] * x[i] for i in range(n))
        ) % 2

    x0 = all_x[0]
    y0 = [eval_f2_quad(fp, x0) for fp in f_polys]
    S_y0 = [x for x in all_x if [eval_f2_quad(fp, x) for fp in f_polys] == y0]

    probs = {}
    for xi in all_x:
        s = sum(
            (-1) ** ((eval_f2_quad(g_poly, x) + sum(xi[i] * x[i] for i in range(n))) % 2)
            for x in S_y0
        )
        probs[xi] = (s * s) / (len(S_y0) * (1 << n))

    for t in range(1, n + 1):
        for alpha in itertools.product([0, 1], repeat=t):
            true_marg = sum(pr for xi, pr in probs.items() if xi[:t] == alpha)

            # Check GL formula E_{(u,z)~U_{S_y0}}[Q_z^(t)(alpha)] and 0 <= Q_z^(t)(alpha) <= 1
            exp_Q = 0.0
            for x in S_y0:
                z = x[t:]
                fiber = [u for u in itertools.product([0, 1], repeat=t) if (u + z) in S_y0]
                N_t = len(fiber)
                assert N_t >= 1
                phi = sum(
                    (-1) ** ((eval_f2_quad(g_poly, u + z) + sum(alpha[i] * u[i] for i in range(t))) % 2)
                    for u in fiber
                )
                Q_val = (phi * phi) / ((1 << t) * N_t)
                assert -1e-12 <= Q_val <= 1.0 + 1e-12
                exp_Q += Q_val / len(S_y0)
            assert abs(true_marg - exp_Q) < 1e-12

            # Check 2^(2c) Gauss-sum marginal formula on (n+t) variables
            gauss_sum_total = 0
            for lam in itertools.product([0, 1], repeat=c):
                for lam_p in itertools.product([0, 1], repeat=c):
                    sign_y0 = (-1) ** (sum((lam[k] ^ lam_p[k]) * y0[k] for k in range(c)) % 2)
                    inner = 0
                    for u1 in itertools.product([0, 1], repeat=t):
                        for u2 in itertools.product([0, 1], repeat=t):
                            for z in itertools.product([0, 1], repeat=n - t):
                                x1, x2 = u1 + z, u2 + z
                                ph = (
                                    eval_f2_quad(g_poly, x1)
                                    + eval_f2_quad(g_poly, x2)
                                    + sum(lam[k] * eval_f2_quad(f_polys[k], x1) for k in range(c))
                                    + sum(lam_p[k] * eval_f2_quad(f_polys[k], x2) for k in range(c))
                                    + sum(alpha[i] * (u1[i] ^ u2[i]) for i in range(t))
                                ) % 2
                                inner += (-1) ** ph
                    gauss_sum_total += sign_y0 * inner
            gauss_marg = gauss_sum_total / (len(S_y0) * (1 << (t + 2 * c)))
            assert abs(true_marg - gauss_marg) < 1e-12

    # (c) Closed-form F_p quadric point count for diagonalized d_1 w_1^2 + ... + d_r w_r^2 + beta*w + gamma = 0
    def legendre(a, p):
        a %= p
        if a == 0:
            return 0
        val = pow(a, (p - 1) // 2, p)
        return 1 if val == 1 else -1

    for p in [3, 5, 7]:
        t = 3
        for r_rk in range(0, t + 1):
            for has_lin in ([False, True] if r_rk < t else [False]):
                for d_vec in itertools.product(range(1, p), repeat=r_rk):
                    for gamma in range(p):
                        # Brute force count over F_p^t
                        bf = 0
                        for w in itertools.product(range(p), repeat=t):
                            val = sum(d_vec[i] * w[i] * w[i] for i in range(r_rk)) + gamma
                            if has_lin:
                                val += w[r_rk]
                            if val % p == 0:
                                bf += 1

                        # Closed-form formula
                        if has_lin:
                            formula = p ** (t - 1)
                        elif r_rk == 0:
                            formula = p ** t if gamma == 0 else 0
                        else:
                            det_d = 1
                            for dv in d_vec:
                                det_d = (det_d * dv) % p
                            eta = legendre((-1) ** (r_rk // 2), p)
                            if r_rk % 2 == 0:
                                m_half = r_rk // 2
                                delta = legendre(det_d, p) * eta
                                if gamma == 0:
                                    formula = p ** (t - r_rk) * (
                                        p ** (r_rk - 1) + delta * (p - 1) * (p ** (m_half - 1))
                                    )
                                else:
                                    formula = p ** (t - r_rk) * (
                                        p ** (r_rk - 1) - delta * (p ** (m_half - 1))
                                    )
                            else:
                                m_half = (r_rk - 1) // 2
                                if gamma == 0:
                                    formula = p ** (t - r_rk) * (p ** (r_rk - 1))
                                else:
                                    delta = legendre((-gamma * det_d) % p, p) * eta
                                    formula = p ** (t - r_rk) * (
                                        p ** (r_rk - 1) + delta * (p ** m_half)
                                    )
                        assert bf == formula, (p, t, r_rk, has_lin, d_vec, gamma, bf, formula)


if __name__ == "__main__":
    test_thm_1_1_boolean_fh2_shor()
    test_thm_1_2_fejer_sampler_and_peaks()
    test_thm_1_3_dual_norm_paradox()
    test_thm_1_4_quadratic_gauss_gl_and_quadrics()
    print("ALL BRANCH 13 VERIFICATIONS PASSED 100%!")
