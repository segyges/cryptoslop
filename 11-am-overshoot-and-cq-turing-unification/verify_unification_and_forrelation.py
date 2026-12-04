#!/usr/bin/env python3
"""Exact rational/algebraic verification for Branch 11 theorems:
1. Unitary Degree-3 IQP #3SAT / GapP Feynman polynomial identity + individual-degree-2 fanout #3SAT polynomial.
2. Non-unitary {+1,-1} gate J^(2k) exponential amplification.
3. 2-fold Forrelation 4-wise independent AMS moment identity & unit-norm invariance.
4. 3-fold Forrelation exact Maiorana-McFarland subset-sum identity & AM-GM importance sampler.
5. 4-fold Forrelation exact XOR-Lifted Forrelation identity Phi_4(f1,f2,f3,f4) == Phi_2(a*b, c*d).
6. Theorem 3.2(c) Simon Totalization Trap (exact equivalence with SAT).
"""

from fractions import Fraction
import itertools
import random


def hadamard_vec(vec):
    """Unnormalized Sylvester-Hadamard transform H_k * vec (len = 2^k, entries +-1)."""
    out = list(vec)
    n = len(out)
    step = 1
    while step < n:
        for i in range(0, n, step * 2):
            for j in range(step):
                u, v = out[i + j], out[i + j + step]
                out[i + j] = u + v
                out[i + j + step] = u - v
        step *= 2
    return out


def popcount_and(a, b):
    return bin(a & b).count("1") & 1


def sat_count(clauses, n):
    cnt = 0
    for mask in range(1 << n):
        x = [(mask >> i) & 1 for i in range(n)]
        if all(not all(x[idx] == fval for idx, fval in c) for c in clauses):
            cnt += 1
    return cnt


def verify_part1_overshoot():
    clauses_1 = [[(0, 0), (1, 1), (2, 0)], [(0, 1), (1, 1), (2, 1)]]
    clauses_2 = [[(0, 0), (1, 0), (2, 0)], [(0, 0), (1, 0), (2, 1)], [(0, 1), (1, 1), (2, 1)]]

    # 1A: Exact unitary Degree-3 IQP phase polynomial Q_phi
    for clauses in (clauses_1, clauses_2):
        n = 3
        m_cl = len(clauses)
        total_vars = n + 3 * m_cl
        feynman_sum = 0
        q_table = [0] * (1 << total_vars)
        for z in range(1 << total_vars):
            x = [(z >> i) & 1 for i in range(n)]
            w = [(z >> (n + j)) & 1 for j in range(m_cl)]
            u = [(z >> (n + m_cl + j)) & 1 for j in range(m_cl)]
            y = [(z >> (n + 2 * m_cl + j)) & 1 for j in range(m_cl)]
            phase = 0
            for j, c in enumerate(clauses):
                lb0 = 1 - x[c[0][0]] if c[0][1] == 0 else x[c[0][0]]
                lb1 = 1 - x[c[1][0]] if c[1][1] == 0 else x[c[1][0]]
                lb2 = 1 - x[c[2][0]] if c[2][1] == 0 else x[c[2][0]]
                phase ^= (u[j] & (w[j] ^ (lb0 & lb1))) ^ (y[j] & w[j] & lb2)
            q_table[z] = phase
            feynman_sum += -1 if phase else 1

        anf = list(q_table)
        for i in range(total_vars):
            for mask in range(1 << total_vars):
                if mask & (1 << i):
                    anf[mask] ^= anf[mask ^ (1 << i)]
        max_deg = max(bin(mask).count("1") for mask, coeff in enumerate(anf) if coeff != 0)
        assert max_deg <= 3, f"Expected deg <= 3, got {max_deg}"
        expected_sat = sat_count(clauses, n)
        assert feynman_sum == (4 ** m_cl) * expected_sat
        assert Fraction(feynman_sum, 1 << total_vars) == Fraction(expected_sat, 1 << (n + m_cl))

    # 1B: Individual-degree <= 2 fanout + clause factorization P_phi(z) for clauses_1
    # Each variable i in {0,1,2} appears in 2 clauses -> one 3-wire fanout gate g_fan(x_i, w_{i,0}, w_{i,1})
    # Check each wire appears in <= 2 multilinear factors -> individual degree <= 2, and sum_z P_phi(z) == #SAT!
    occ = [0] * 9  # x0,x1,x2 (0..2), copies w_{0,0},w_{0,1},w_{1,0},w_{1,1},w_{2,0},w_{2,1} (3..8)
    factors = [
        ("fan", (0, 3, 4)),
        ("fan", (1, 5, 6)),
        ("fan", (2, 7, 8)),
        ("cl0", (3, 5, 7)),  # uses first copy of x0, x1, x2
        ("cl1", (4, 6, 8)),  # uses second copy of x0, x1, x2
    ]
    for _, wires in factors:
        for w_id in wires:
            occ[w_id] += 1
    assert max(occ) <= 2, f"Wire degree exceeded 2: {occ}"

    total_p = 0
    for mask in range(1 << 9):
        z = [(mask >> i) & 1 for i in range(9)]
        f_fan0 = (1 - z[0]) * (1 - z[3]) * (1 - z[4]) + z[0] * z[3] * z[4]
        f_fan1 = (1 - z[1]) * (1 - z[5]) * (1 - z[6]) + z[1] * z[5] * z[6]
        f_fan2 = (1 - z[2]) * (1 - z[7]) * (1 - z[8]) + z[2] * z[7] * z[8]
        f_cl0 = 1 - (1 - z[3]) * z[5] * (1 - z[7])
        f_cl1 = 1 - z[4] * z[6] * z[8]
        total_p += f_fan0 * f_fan1 * f_fan2 * f_cl0 * f_cl1
    assert total_p == sat_count(clauses_1, 3)

    # 1C: Non-unitary +-1 gate J = [[1,1],[1,1]]: ((J/sqrt(2))^(2k))_{0,0} = 2^{k-1}
    for k in range(1, 7):
        cur = [[1, 0], [0, 1]]
        for _ in range(2 * k):
            cur = [[cur[0][0] + cur[0][1], cur[0][0] + cur[0][1]], [cur[1][0] + cur[1][1], cur[1][0] + cur[1][1]]]
        assert Fraction(cur[0][0], 2 ** k) == 2 ** (k - 1)


def verify_part2_forrelation():
    rng = random.Random(42)

    # 2A: 2-fold Forrelation unit-norm & 4-wise independent AMS exact moment identity (N = 4, sqrt(N) = 2)
    N2 = 4
    for f_tup in itertools.product([-1, 1], repeat=N2):
        u = [Fraction(x, N2) for x in hadamard_vec(f_tup)]
        assert sum(x * x for x in u) == 1
    for _ in range(25):
        f = [rng.choice([-1, 1]) for _ in range(N2)]
        g = [rng.choice([-1, 1]) for _ in range(N2)]
        u = [Fraction(x, N2) for x in hadamard_vec(f)]
        v = [Fraction(y, 2) for y in g]
        phi2 = sum(u[i] * v[i] for i in range(N2))
        exy = Fraction(0)
        ex2y2 = Fraction(0)
        for r_vec in itertools.product([-1, 1], repeat=N2):
            xv = sum(r_vec[i] * u[i] for i in range(N2))
            yv = sum(r_vec[i] * v[i] for i in range(N2))
            exy += xv * yv
            ex2y2 += (xv * xv) * (yv * yv)
        exy /= 1 << N2
        ex2y2 /= 1 << N2
        formula = Fraction(1) + 2 * phi2 * phi2 - 2 * sum(u[i] ** 2 * v[i] ** 2 for i in range(N2))
        assert exy == phi2 and ex2y2 == formula <= 3

    # 2B: 3-fold Forrelation exact Maiorana-McFarland subset-sum identity & AM-GM sampler (r=1 -> N=16, M=4, |S|=2)
    r = 1
    ell = 4 * r
    N = 1 << ell      # 16
    M = 1 << (2 * r)  # 4
    S_size = 1 << r   # 2

    def u3_amp(f1, f2, f3):
        hf1 = hadamard_vec(f1)
        hf3 = hadamard_vec(f3)
        return Fraction(sum(hf1[y] * f2[y] * hf3[y] for y in range(N)), N * N)

    for S in itertools.combinations(range(M), S_size):
        s_list = list(S)
        for sigma in itertools.product([-1, 1], repeat=S_size):
            f1 = [0] * N
            f3 = [0] * N
            for x1 in range(M):
                for u_idx in range(S_size):
                    for v_idx in range(S_size):
                        idx = (x1 << (2 * r)) | (u_idx << r) | v_idx
                        val = -1 if popcount_and(x1, s_list[u_idx]) else 1
                        f1[idx] = val
                        f3[idx] = sigma[u_idx] * val
            for g in itertools.product([-1, 1], repeat=M):
                f2 = [g[y >> (2 * r)] for y in range(N)]
                assert u3_amp(f1, f2, f3) == Fraction(sum(sigma[i] * g[s_list[i]] for i in range(S_size)), S_size)

    for _ in range(50):
        f1 = [rng.choice([-1, 1]) for _ in range(N)]
        f2 = [rng.choice([-1, 1]) for _ in range(N)]
        f3 = [rng.choice([-1, 1]) for _ in range(N)]
        u = [Fraction(x, N) for x in hadamard_vec(f1)]
        v = [Fraction(z, N) for z in hadamard_vec(f3)]
        p = [Fraction(1, 2) * (u[y] * u[y] + v[y] * v[y]) for y in range(N)]
        assert sum(p) == 1
        for y in range(N):
            if p[y] > 0:
                assert abs((u[y] * f2[y] * v[y]) / p[y]) <= 1
        exp_z = sum(p[y] * ((u[y] * f2[y] * v[y]) / p[y]) for y in range(N) if p[y] > 0)
        assert exp_z == u3_amp(f1, f2, f3)

    # 2C: 4-fold Forrelation exact XOR-Lifted Forrelation identity Phi_4(f1,f2,f3,f4) == Phi_2(a*b, c*d)
    def u4_amp(f1, f2, f3, f4):
        hf1 = hadamard_vec(f1)
        hf4 = hadamard_vec(f4)
        hwl = hadamard_vec([f2[y] * hf1[y] for y in range(N)])
        wr = [f3[z] * hf4[z] for z in range(N)]
        return Fraction(sum(hwl[z] * wr[z] for z in range(N)), N * N * M)

    def u2_amp_M(u_vec, v_vec):
        hu = hadamard_vec(u_vec)
        return Fraction(sum(hu[z] * v_vec[z] for z in range(M)), M * S_size)

    for _ in range(500):
        a, b, c, d = ([rng.choice([-1, 1]) for _ in range(M)] for _ in range(4))
        f1, f2, f3, f4 = ([0] * N for _ in range(4))
        for p1 in range(M):
            for p2 in range(M):
                idx = (p1 << (2 * r)) | p2
                sign = -1 if popcount_and(p1, p2) else 1
                bent_p2 = -1 if popcount_and(p2 >> r, p2 & ((1 << r) - 1)) else 1
                f1[idx] = sign * a[p2]
                f2[idx] = sign * bent_p2 * b[p1]
                f3[idx] = sign * bent_p2 * c[p1]
                f4[idx] = sign * d[p2]
        assert u4_amp(f1, f2, f3, f4) == u2_amp_M([a[i] * b[i] for i in range(M)], [c[i] * d[i] for i in range(M)])


def verify_part3_simon_trap():
    n = 3
    dim = 1 << (n + 1)
    for tt in range(1 << (1 << n)):
        phi = [(tt >> x) & 1 for x in range(1 << n)]
        has_sat = any(v == 1 for v in phi)

        def c_phi(bx):
            if bx == 0:
                return 0
            b = (bx >> n) & 1
            x = bx & ((1 << n) - 1)
            return 0 if (b == 1 and phi[x] == 1) else bx

        assert any(c_phi(s) == c_phi(0) for s in range(1, dim)) == has_sat


if __name__ == "__main__":
    verify_part1_overshoot()
    verify_part2_forrelation()
    verify_part3_simon_trap()
    print("ALL EXACT ALGEBRAIC VERIFICATIONS PASSED SUCCESSFULLY.")
