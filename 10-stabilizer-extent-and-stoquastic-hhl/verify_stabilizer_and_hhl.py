#!/usr/bin/env python3
"""
Exact algebraic and numerical verification for Branch 10:
10-stabilizer-extent-and-stoquastic-hhl

Uses ONLY Python 3 standard library (math, cmath, random, fractions, itertools).
"""

import cmath
import itertools
import math
import random


# ============================================================================
# 1. Exact Stabilizer Extent & Heisenberg Pauli-L1 Identities for R_Z(theta)
# ============================================================================

def verify_extent_and_heisenberg():
    sqrt2 = math.sqrt(2.0)
    # 6 pure 1-qubit stabilizer states
    inv_s2 = 1.0 / sqrt2
    stab_states = [
        (1.0 + 0j, 0.0 + 0j),              # |0>
        (0.0 + 0j, 1.0 + 0j),              # |1>
        (inv_s2 + 0j, inv_s2 + 0j),        # |+>
        (inv_s2 + 0j, -inv_s2 + 0j),       # |->
        (inv_s2 + 0j, 1j * inv_s2),        # |+i>
        (inv_s2 + 0j, -1j * inv_s2),       # |-i>
    ]

    def a_state(theta):
        return (inv_s2 * cmath.exp(-0.5j * theta), inv_s2 * cmath.exp(0.5j * theta))

    def inner(u, v):
        return u[0].conjugate() * v[0] + u[1].conjugate() * v[1]

    # Dual witness |omega> = |A_{pi/4}>
    omega = a_state(math.pi / 4.0)
    max_stab_overlap = max(abs(inner(omega, phi)) for phi in stab_states)
    assert abs(max_stab_overlap - math.cos(math.pi / 8.0)) < 1e-15

    for k in range(101):
        theta = (k / 100.0) * 2.0 * math.pi - math.pi
        # Distance to nearest multiple of pi/2
        bar_theta = min(abs(theta - m * (math.pi / 2.0)) for m in range(-4, 5))
        assert 0.0 <= bar_theta <= math.pi / 4.0 + 1e-15

        # Closed-form unitary Clifford extent and Heisenberg L1
        alpha = math.cos(bar_theta / 2.0) - math.sin(bar_theta / 2.0)
        beta = sqrt2 * math.sin(bar_theta / 2.0)
        assert alpha >= -1e-15 and beta >= -1e-15
        xi_formula_1 = (alpha + beta) ** 2
        heis_l1 = abs(math.cos(theta)) + abs(math.sin(theta))
        xi_formula_2 = 1.0 + (sqrt2 - 1.0) * (heis_l1 - 1.0)
        assert abs(xi_formula_1 - xi_formula_2) < 1e-14

        # Check explicit 2-Clifford unitary decomposition R_Z(bar_theta) = alpha I + beta R_Z(pi/2)
        rz_bar = (
            (cmath.exp(-0.5j * bar_theta), 0j),
            (0j, cmath.exp(0.5j * bar_theta)),
        )
        rz_pi2 = (
            (cmath.exp(-1j * math.pi / 4.0), 0j),
            (0j, cmath.exp(1j * math.pi / 4.0)),
        )
        err_u = max(
            abs(rz_bar[0][0] - (alpha * 1.0 + beta * rz_pi2[0][0])),
            abs(rz_bar[1][1] - (alpha * 1.0 + beta * rz_pi2[1][1])),
        )
        assert err_u < 1e-15

        # Check matching dual lower bound on [0, pi/4]
        psi_bar = a_state(bar_theta)
        dual_lb = (abs(inner(omega, psi_bar)) / max_stab_overlap) ** 2
        assert abs(dual_lb - xi_formula_1) < 1e-14

        # Check inequalities
        assert heis_l1 <= 1.0 + bar_theta + 1e-15 <= math.exp(bar_theta) + 1e-15
        assert xi_formula_1 <= 1.0 + (sqrt2 - 1.0) * bar_theta + 1e-15

    # Exact T-gate constants (theta = pi/4)
    xi_T = 4.0 - 2.0 * sqrt2
    assert abs(xi_T - 1.0 / (math.cos(math.pi / 8.0) ** 2)) < 1e-15
    assert abs(xi_T - 1.17157287525381) < 1e-12
    assert xi_T ** 2 < 1.3726 < 2.0  # beats Heisenberg L1^2 = 2.0

    # Check channel quasi-probability robustness of R_Z(bar_theta)
    for k in range(1, 50):
        bt = (k / 50.0) * (math.pi / 4.0)
        c_I = 0.5 * (1.0 + math.cos(bt) - math.sin(bt))
        c_Z = 0.5 * (1.0 - math.cos(bt) - math.sin(bt))
        c_S = math.sin(bt)
        assert c_I > 0 and c_Z < 0 and c_S > 0
        assert abs((abs(c_I) + abs(c_Z) + abs(c_S)) - (math.cos(bt) + math.sin(bt))) < 1e-15


# ============================================================================
# 2. Phase-Sensitive Affine Quadratic-Form Gottesman-Knill Amplitude <0^n|V|0^n>
# ============================================================================

class AffineStabilizerState:
    """
    Represents |psi> = omega * 2^(-k/2) * sum_{u in F_2^k} i^(sum l_r u_r + 2 sum_{r<s} q_{rs} u_r u_s) |x0 + M u>
    where M in F_2^{n x k} has full column rank k, omega = exp(i * pi * phase8 / 4) or 0.
    """
    def __init__(self, n):
        self.n = n
        self.k = 0
        self.phase8 = 0  # represents exp(i * pi * phase8 / 4)
        self.x0 = [0] * n
        self.M = [[] for _ in range(n)]  # n rows, each of length k
        self.l = []  # length k, entries mod 4
        self.q = []  # k x k strictly upper triangular, entries mod 2

    def add_mod4_xor(self, bit0, row_bits, mult=1):
        """
        Multiplies state by i^(mult * (bit0 xor sum_r row_bits[r] u_r))
        using b1 xor ... xor bm == sum bj - 2 sum_{j<j'} bj bj' (mod 4).
        """
        mult %= 4
        if mult == 0:
            return
        terms = []
        if bit0:
            terms.append(-1)  # constant 1
        for r in range(self.k):
            if row_bits[r]:
                terms.append(r)
        for idx_a, a in enumerate(terms):
            if a == -1:
                self.phase8 = (self.phase8 + 2 * mult) % 8
            else:
                self.l[a] = (self.l[a] + mult) % 4
            for b in terms[idx_a + 1:]:
                # -2 * mult * y_a * y_b mod 4 == +2 * mult * y_a * y_b mod 4
                if (mult % 2) == 1:
                    if a == -1:
                        self.l[b] = (self.l[b] + 2) % 4
                    else:
                        u, v = (a, b) if a < b else (b, a)
                        self.q[u][v] ^= 1

    def apply_X(self, a):
        self.x0[a] ^= 1

    def apply_Z(self, a):
        self.add_mod4_xor(self.x0[a], self.M[a], mult=2)

    def apply_S(self, a):
        self.add_mod4_xor(self.x0[a], self.M[a], mult=1)

    def apply_CNOT(self, a, b):
        self.x0[b] ^= self.x0[a]
        for r in range(self.k):
            self.M[b][r] ^= self.M[a][r]

    def _swap_u_cols(self, c1, c2):
        if c1 == c2:
            return
        if c1 > c2:
            c1, c2 = c2, c1
        for row in self.M:
            row[c1], row[c2] = row[c2], row[c1]
        self.l[c1], self.l[c2] = self.l[c2], self.l[c1]
        # Rebuild symmetric Q to swap cleanly
        Qfull = [[0] * self.k for _ in range(self.k)]
        for r in range(self.k):
            for s in range(r + 1, self.k):
                Qfull[r][s] = Qfull[s][r] = self.q[r][s]
        Qfull[c1], Qfull[c2] = Qfull[c2], Qfull[c1]
        for r in range(self.k):
            Qfull[r][c1], Qfull[r][c2] = Qfull[r][c2], Qfull[r][c1]
        for r in range(self.k):
            for s in range(r + 1, self.k):
                self.q[r][s] = Qfull[r][s]

    def _col_add(self, src, dst):
        """Substitutes u_src <- u_src xor u_dst (so column src gets added into column dst in M?
        Wait: M u = sum_r M_r u_r. If we set u_dst = u'_dst xor u'_src, then u'_src has coeff M_src xor M_dst!
        So to eliminate M[:, dst] using M[:, src], we substitute u_src = u'_src xor u'_dst,
        which sets M'[:, dst] = M[:, dst] xor M[:, src]!)"""
        for row in self.M:
            row[dst] ^= row[src]
        # Phase update under u_src <- u_src + u_dst - 2 u_src u_dst (in l_src * u_src)
        # and u_src <- u_src xor u_dst in 2 * sum_{r!=src} q_{src,r} u_src u_r
        ls = self.l[src]
        old_q_src = [
            0 if r == src else self.q[min(src, r)][max(src, r)]
            for r in range(self.k)
        ]
        self.l[dst] = (self.l[dst] + ls) % 4
        if ls % 2 == 1:
            u, v = (src, dst) if src < dst else (dst, src)
            self.q[u][v] ^= 1
        for r in range(self.k):
            if r == src or not old_q_src[r]:
                continue
            if r == dst:
                self.l[dst] = (self.l[dst] + 2) % 4
            else:
                u2, v2 = (dst, r) if dst < r else (r, dst)
                self.q[u2][v2] ^= 1

    def apply_H(self, a):
        # First adjoin new variable v as column k:
        # |x> -> 2^(-1/2) sum_v (-1)^((x0_a xor M_a u) v) |x_{b!=a}, v>
        old_x0a = self.x0[a]
        old_Ma = list(self.M[a])
        v_col = self.k
        self.k += 1
        for b in range(self.n):
            self.M[b].append(1 if b == a else 0)
        self.x0[a] = 0
        self.M[a] = [1 if r == v_col else 0 for r in range(self.k)]
        self.l.append((2 * old_x0a) % 4)
        for r in range(v_col):
            self.q[r].append(old_Ma[r])
        self.q.append([0] * self.k)

        # Check if columns 0..v_col-1 still have full rank on rows b != a!
        # Perform column reduction on cols 0..v_col-1 using rows b != a:
        piv_col = 0
        for b in range(self.n):
            if b == a:
                continue
            found = -1
            for c in range(piv_col, v_col):
                if self.M[b][c]:
                    found = c
                    break
            if found == -1:
                continue
            self._swap_u_cols(piv_col, found)
            for c in range(v_col):
                if c != piv_col and self.M[b][c]:
                    self._col_add(piv_col, c)
            piv_col += 1

        if piv_col == v_col:
            # M ALREADY has full column rank v_col + 1! Done!
            return

        # Otherwise piv_col == v_col - 1, and column d = v_col - 1 is ALL ZEROS on rows b != a
        # AND row a is ALSO 0 on column d! So u_d does not appear in M at all!
        # Sum over u_d in {0, 1}:
        d = v_col - 1
        assert all(self.M[b][d] == 0 for b in range(self.n))
        ld = self.l[d]
        qd = [self.q[r][d] if r < d else self.q[d][r] for r in range(self.k)]

        if ld % 2 == 0:
            # Sum_{u_d} (-1)^((ld//2 xor sum_{r!=d} qd[r] u_r) u_d)
            #Note qd[v_col] = old_Ma_transformed[d]; since old M had full rank, qd[v_col] MUST be 1!
            assert qd[v_col] == 1
            # Constraint: u_{v_col} == (ld//2) xor sum_{r < d} qd[r] u_r
            # Substitute u_{v_col} and drop both d and v_col (net k decreases by 2 from k_after, i.e., old_k - 1)
            c0 = (ld // 2) % 2
            # Substitute u_{v_col} = c0 xor sum_{r<d} qd[r] u_r into M[a] and phase:
            self.x0[a] ^= c0
            for r in range(d):
                self.M[a][r] ^= qd[r]
            # Phase contribution from l[v_col] * u_{v_col} + 2 * sum_{r<d} q[r][v_col] u_r u_{v_col}
            lv = self.l[v_col]
            q_rv = [self.q[r][v_col] for r in range(d)]
            # First remove cols d and v_col from state structures, adjusting k <- d (and mult by 2^(+1) against 2^(-(d+2)/2) -> k = d!)
            # Wait: before H, norm was 2^(-old_k/2); H multiplied by 2^(-1/2), giving 2^(-(old_k+1)/2).
            # Summing u_d gave factor 2, so 2 * 2^(-(old_k+1)/2) = 2^(-(old_k-1)/2) = 2^(-d/2)! Exact!
            self.k = d
            for b in range(self.n):
                self.M[b] = self.M[b][:d]
            self.l = self.l[:d]
            self.q = [row[:d] for row in self.q[:d]]
            self.add_mod4_xor(c0, qd[:d], mult=lv)
            for r in range(d):
                if q_rv[r]:
                    # 2 * u_r * (c0 xor sum_s qd[s] u_s) mod 4
                    if c0:
                        self.l[r] = (self.l[r] + 2) % 4
                    for s in range(d):
                        if qd[s]:
                            if r == s:
                                self.l[r] = (self.l[r] + 2) % 4
                            else:
                                u1, v1 = (r, s) if r < s else (s, r)
                                self.q[u1][v1] ^= 1
        else:
            # ld in {1, 3}. Sum_{u_d in {0,1}} (i^ld * (-1)^alpha)^u_d
            # Let sgn = +1 if ld == 1 else -1.
            # 1 + i * sgn * (-1)^alpha = sqrt(2) * exp(i * sgn * pi/4) * i^(-sgn * alpha)
            sgn = 1 if ld == 1 else -1
            self.phase8 = (self.phase8 + sgn) % 8
            # Norm: sqrt(2) * 2^(-(old_k+1)/2) = 2^(-old_k/2)! And we drop col d (keeping v_col -> moved to d), so k = old_k!
            alpha_row = [qd[r] for r in range(self.k) if r != d]
            # Remove col d:
            for b in range(self.n):
                del self.M[b][d]
            del self.l[d]
            del self.q[d]
            for r in range(len(self.q)):
                del self.q[r][d]
            self.k -= 1
            self.add_mod4_xor(0, alpha_row, mult=(-sgn) % 4)

    def amplitude_zero(self):
        """Computes <0^n | psi> in O(n^3) F_2 linear algebra."""
        # Solve M u = x0 over F_2 (n equations, k unknowns, M has full column rank k)
        aug = [self.M[b][:] + [self.x0[b]] for b in range(self.n)]
        piv_row = 0
        piv_cols = []
        for c in range(self.k):
            found = -1
            for r in range(piv_row, self.n):
                if aug[r][c]:
                    found = r
                    break
            assert found != -1, "M lost full column rank!"
            aug[piv_row], aug[found] = aug[found], aug[piv_row]
            for r in range(self.n):
                if r != piv_row and aug[r][c]:
                    for j in range(c, self.k + 1):
                        aug[r][j] ^= aug[piv_row][j]
            piv_cols.append(c)
            piv_row += 1
        for r in range(piv_row, self.n):
            if aug[r][self.k]:
                return 0j
        u_sol = [aug[c][self.k] for c in range(self.k)]
        ph4 = sum(self.l[r] * u_sol[r] for r in range(self.k))
        for r in range(self.k):
            for s in range(r + 1, self.k):
                ph4 += 2 * self.q[r][s] * u_sol[r] * u_sol[s]
        ph4 %= 4
        omega = cmath.exp(1j * math.pi * self.phase8 / 4.0)
        return omega * (2.0 ** (-0.5 * self.k)) * ((1j) ** ph4)


def verify_gottesman_knill_and_compilers():
    rng = random.Random(42)
    n = 4
    dim = 1 << n

    def apply_sv_gate(sv, gtype, a, b=0, theta=0.0):
        out = [0j] * dim
        inv_s2 = 1.0 / math.sqrt(2.0)
        for x in range(dim):
            amp = sv[x]
            if amp == 0j:
                continue
            ba = (x >> a) & 1
            if gtype == "X":
                out[x ^ (1 << a)] += amp
            elif gtype == "Z":
                out[x] += -amp if ba else amp
            elif gtype == "S":
                out[x] += (1j * amp) if ba else amp
            elif gtype == "CNOT":
                out[x ^ (1 << b) if ba else x] += amp
            elif gtype == "H":
                x0 = x & ~(1 << a)
                out[x0] += amp * inv_s2
                out[x0 | (1 << a)] += (-amp if ba else amp) * inv_s2
            elif gtype == "RZ":
                out[x] += amp * cmath.exp((0.5j if ba else -0.5j) * theta)
        return out

    # Test 50 random 30-gate Clifford circuits for exact <0^n|V|0^n>
    for _ in range(50):
        st = AffineStabilizerState(n)
        sv = [1.0 + 0j] + [0j] * (dim - 1)
        for _ in range(30):
            g = rng.choice(["X", "Z", "S", "CNOT", "H"])
            a = rng.randrange(n)
            b = rng.choice([q for q in range(n) if q != a])
            if g == "X":
                st.apply_X(a)
            elif g == "Z":
                st.apply_Z(a)
            elif g == "S":
                st.apply_S(a)
            elif g == "CNOT":
                st.apply_CNOT(a, b)
            elif g == "H":
                st.apply_H(a)
            sv = apply_sv_gate(sv, g, a, b)
        amp_gk = st.amplitude_zero()
        assert abs(amp_gk - sv[0]) < 1e-13, f"Mismatch: {amp_gk} vs {sv[0]}"

    # Test exact Clifford-decomposition expectation <0^n| U^dag Z_0 U |0^n> on Clifford + small-angle RZ circuit
    circuit = [
        ("H", 0, 0, 0.0), ("CNOT", 0, 1, 0.0), ("H", 2, 0, 0.0), ("CNOT", 2, 3, 0.0),
        ("RZ", 0, 0, 0.35), ("CNOT", 1, 2, 0.0), ("H", 1, 0, 0.0),
        ("RZ", 1, 0, 0.25), ("CNOT", 3, 0, 0.0), ("S", 2, 0, 0.0), ("H", 0, 0, 0.0),
        ("RZ", 2, 0, 0.40), ("H", 2, 0, 0.0), ("CNOT", 2, 0, 0.0),
    ]
    sv = [1.0 + 0j] + [0j] * (dim - 1)
    for g, a, b, th in circuit:
        sv = apply_sv_gate(sv, g, a, b, th)
    mu_exact = sum((abs(sv[x]) ** 2) * (-1.0 if (x & 1) else 1.0) for x in range(dim))

    # Expand all 2^3 = 8 Clifford branches in Schrödinger unitary-extent decomposition
    # R_Z(th) = alpha(th) I + beta(th) * exp(-i pi/4) S  for th in [0, pi/4]
    rz_indices = [idx for idx, item in enumerate(circuit) if item[0] == "RZ"]
    branches = []
    for bits in itertools.product([0, 1], repeat=len(rz_indices)):
        coeff = 1.0 + 0j
        ops = []
        bit_map = dict(zip(rz_indices, bits))
        for idx, (g, a, b, th) in enumerate(circuit):
            if g != "RZ":
                ops.append((g, a, b))
            else:
                al = math.cos(th / 2.0) - math.sin(th / 2.0)
                be = math.sqrt(2.0) * math.sin(th / 2.0)
                if bit_map[idx] == 0:
                    coeff *= al
                else:
                    coeff *= be * cmath.exp(-1j * math.pi / 4.0)
                    ops.append(("S", a, 0))
        branches.append((coeff, ops))

    def inv_ops(ops):
        out = []
        for g, a, b in reversed(ops):
            if g == "S":
                # S^dag = S^3 = Z S
                out.append(("Z", a, 0))
                out.append(("S", a, 0))
            else:
                out.append((g, a, b))
        return out

    mu_sch = 0j
    for c1, ops1 in branches:
        for c2, ops2 in branches:
            # <0^n| V_1^dag Z_0 V_2 |0^n>
            st = AffineStabilizerState(n)
            for g, a, b in ops2 + [("Z", 0, 0)] + inv_ops(ops1):
                if g == "X":
                    st.apply_X(a)
                elif g == "Z":
                    st.apply_Z(a)
                elif g == "S":
                    st.apply_S(a)
                elif g == "CNOT":
                    st.apply_CNOT(a, b)
                elif g == "H":
                    st.apply_H(a)
            mu_sch += c1.conjugate() * c2 * st.amplitude_zero()
    assert abs(mu_sch.real - mu_exact) < 1e-13 and abs(mu_sch.imag) < 1e-13


# ============================================================================
# 3. Feynman-Kitaev 5-Sparse SPD HHL & Stoquastic / M-Matrix HHL + Guided-LH
# ============================================================================

def mat_vec(A, v):
    return [sum(A[i][j] * v[j] for j in range(len(v))) for i in range(len(A))]


def vec_dot(u, v):
    return sum(a * b for a, b in zip(u, v))


def invert_spd_neumann(A, iters=600):
    # A has eigenvalues in (0, 1]; A^-1 = sum_{k=0}^{iters} (I - A)^k
    n = len(A)
    G = [[(1.0 if i == j else 0.0) - A[i][j] for j in range(n)] for i in range(n)]
    invA = [[0.0] * n for _ in range(n)]
    cur = [[1.0 if i == j else 0.0 for j in range(n)] for i in range(n)]
    for _ in range(iters):
        for i in range(n):
            for j in range(n):
                invA[i][j] += cur[i][j]
        nxt = [[0.0] * n for _ in range(n)]
        for i in range(n):
            for k in range(n):
                if cur[i][k] != 0.0:
                    for j in range(n):
                        nxt[i][j] += cur[i][k] * G[k][j]
        cur = nxt
    return invA


def verify_hhl_and_guided_lh():
    # (A) Verify 5-sparse SPD Feynman-Kitaev HHL identity A_FK^-1 |0,0> = 4 sum_t |t> U_<=t |0>
    # 1-qubit circuit of T=2 gates: U1 = H, U2 = X; padded with m - T = 4 identities (m = 6)
    inv_s2 = 1.0 / math.sqrt(2.0)
    H1 = [[inv_s2, inv_s2], [inv_s2, -inv_s2]]
    X1 = [[0.0, 1.0], [1.0, 0.0]]
    I1 = [[1.0, 0.0], [0.0, 1.0]]
    gates = [H1, X1, I1, I1, I1, I1]
    m = len(gates)
    N = (m + 1) * 2
    V = [[0.0] * N for _ in range(N)]
    for t in range(1, m + 1):
        U = gates[t - 1]
        for x in range(2):
            for y in range(2):
                V[2 * t + x][2 * (t - 1) + y] = U[x][y]
    # A_FK = 1/4 (I - V)^T (I - V)
    ImV = [[(1.0 if i == j else 0.0) - V[i][j] for j in range(N)] for i in range(N)]
    A_FK = [
        [0.25 * sum(ImV[k][i] * ImV[k][j] for k in range(N)) for j in range(N)]
        for i in range(N)
    ]
    # Check max row sparsity <= 5 and check positive off-diagonal ONLY from H1's -1/sqrt(2)
    max_nnz = max(sum(1 for val in row if abs(val) > 1e-14) for row in A_FK)
    assert max_nnz <= 5
    pos_off_diag = [
        (i, j, A_FK[i][j])
        for i in range(N) for j in range(N)
        if i != j and A_FK[i][j] > 1e-14
    ]
    assert len(pos_off_diag) == 2  # solely the (t=0,x=1)<->(t=1,x=1) entry from H_{1,1} = -1/sqrt(2)!

    # Check A_FK * (4 * sum_{t=0}^m |t> U_<=t |0>) == |0, 0>
    hist = [0.0] * N
    state = [1.0, 0.0]
    for t in range(m + 1):
        hist[2 * t + 0] = 4.0 * state[0]
        hist[2 * t + 1] = 4.0 * state[1]
        if t < m:
            U = gates[t]
            state = [U[0][0] * state[0] + U[0][1] * state[1], U[1][0] * state[0] + U[1][1] * state[1]]
    rhs = mat_vec(A_FK, hist)
    expected_b = [1.0] + [0.0] * (N - 1)
    assert max(abs(a - b) for a, b in zip(rhs, expected_b)) < 1e-14

    # (B) Verify AM-GM Symmetrized Walk Unbiasedness & Denominator >= 1 on Hypercube M-Matrix
    n_hc = 4
    N_hc = 1 << n_hc
    kappa = 5.0
    # G = (1 - 1/kappa) * lazy hypercube walk: G_{xx} = (1-1/kappa)/2, G_{xy} = (1-1/kappa)/(2*n_hc)
    alpha_w = 1.0 - 1.0 / kappa
    G = [[0.0] * N_hc for _ in range(N_hc)]
    for x in range(N_hc):
        G[x][x] = 0.5 * alpha_w
        for bit in range(n_hc):
            G[x][x ^ (1 << bit)] = 0.5 * alpha_w / n_hc
        assert sum(G[x]) <= 1.0 + 1e-15

    # Multiscale non-negative unit vector b (includes 0s, tiny entries, large entry!)
    raw_b = [1.0 if x == 0 else (1e-3 * (x + 1) if x % 3 == 1 else 0.0) for x in range(N_hc)]
    norm_b = math.sqrt(sum(v * v for v in raw_b))
    b = [v / norm_b for v in raw_b]

    # Non-diagonal symmetric substochastic M
    M = [[0.0] * N_hc for _ in range(N_hc)]
    for x in range(N_hc):
        M[x][x] = 0.3 if (x & 1 == 0) else 0.1
        M[x][x ^ 1] += 0.2

    # Compute truncated y_tilde = sum_{s=0}^R G^s b
    R = 8
    Gs_b = [b[:]]
    for _ in range(R):
        Gs_b.append(mat_vec(G, Gs_b[-1]))
    y_tilde = [sum(Gs_b[s][x] for s in range(R + 1)) for x in range(N_hc)]
    D_trunc = vec_dot(y_tilde, y_tilde)
    N_trunc = vec_dot(y_tilde, mat_vec(M, y_tilde))
    assert D_trunc >= 1.0  # Denominator miracle: ||(I-G)^-1 b||_2^2 >= ||b||_2^2 = 1!

    # Compute exact expectation of AM-GM symmetrized walk estimator by matrix powers!
    def mat_mul(X, Y):
        sz = len(X)
        return [[sum(X[i][k] * Y[k][j] for k in range(sz)) for j in range(sz)] for i in range(sz)]

    G_pows = [[[1.0 if i == j else 0.0 for j in range(N_hc)] for i in range(N_hc)]]
    for _ in range(2 * R):
        G_pows.append(mat_mul(G_pows[-1], G))

    exp_D = 0.0
    exp_N = 0.0
    for s in range(R + 1):
        for t in range(R + 1):
            W_D = G_pows[s + t]
            W_N = mat_mul(mat_mul(G_pows[s], M), G_pows[t])
            for x in range(N_hc):
                if b[x] == 0.0:
                    continue
                for y in range(N_hc):
                    amgm = (2.0 * b[x] * b[y] / (b[x] ** 2 + b[y] ** 2)) if (b[x] ** 2 + b[y] ** 2 > 0) else 0.0
                    assert 0.0 <= amgm <= 1.0 + 1e-15
                    exp_D += (b[x] ** 2) * W_D[x][y] * amgm
                    exp_N += (b[x] ** 2) * W_N[x][y] * amgm

    assert abs(exp_D - D_trunc) < 1e-13, f"D mismatch: {exp_D} vs {D_trunc}"
    assert abs(exp_N - N_trunc) < 1e-13, f"N mismatch: {exp_N} vs {N_trunc}"

    # (C) Verify Guided-Stoquastic-LH similarity-transformed survival probability
    H_stoq = [
        [0.65, -0.12, -0.08, 0.0],
        [-0.12, 0.45, 0.0, -0.10],
        [-0.08, 0.0, 0.55, -0.15],
        [0.0, -0.10, -0.15, 0.40],
    ]
    psi0 = [0.4, 0.5, 0.45, 0.6224949798994366]  # unit vector > 0
    assert abs(vec_dot(psi0, psi0) - 1.0) < 1e-14
    H_psi0 = mat_vec(H_stoq, psi0)
    E_loc = [H_psi0[x] / psi0[x] for x in range(4)]
    E_min = min(E_loc) - 0.02
    P_tilde = [
        [((1.0 if x == y else 0.0) - H_stoq[x][y]) * psi0[y] / ((1.0 - E_min) * psi0[x]) for y in range(4)]
        for x in range(4)
    ]
    for x in range(4):
        assert all(P_tilde[x][y] >= -1e-15 for y in range(4))
        assert sum(P_tilde[x]) <= 1.0 + 1e-15

    ImH = [[(1.0 if x == y else 0.0) - H_stoq[x][y] for y in range(4)] for x in range(4)]
    P_pow = [[1.0 if x == y else 0.0 for y in range(4)] for x in range(4)]
    ImH_pow = [[1.0 if x == y else 0.0 for y in range(4)] for x in range(4)]
    for k_step in range(1, 7):
        P_pow = mat_mul(P_pow, P_tilde)
        ImH_pow = mat_mul(ImH_pow, ImH)
        surv_prob = sum((psi0[x] ** 2) * sum(P_pow[x]) for x in range(4))
        rayleigh_k = vec_dot(psi0, mat_vec(ImH_pow, psi0)) / ((1.0 - E_min) ** k_step)
        assert abs(surv_prob - rayleigh_k) < 1e-14

    # (D) Verify 2x2 non-diagonally-dominant stoquastic SPD matrix counterexample
    A_ndd = [[0.9, -0.25], [-0.25, 0.2]]
    tr = A_ndd[0][0] + A_ndd[1][1]
    det = A_ndd[0][0] * A_ndd[1][1] - A_ndd[0][1] * A_ndd[1][0]
    disc = math.sqrt(tr * tr - 4.0 * det)
    lam_min, lam_max = 0.5 * (tr - disc), 0.5 * (tr + disc)
    assert 0.11 < lam_min < lam_max < 1.0
    G_ndd = [[1.0 - A_ndd[0][0], -A_ndd[0][1]], [-A_ndd[1][0], 1.0 - A_ndd[1][1]]]
    assert sum(G_ndd[1]) == 1.05 > 1.0  # row sum > 1 despite 1/9 I <= A <= I!


if __name__ == "__main__":
    verify_extent_and_heisenberg()
    verify_gottesman_knill_and_compilers()
    verify_hhl_and_guided_lh()
    print("ALL VERIFICATIONS PASSED TO < 1e-13 PRECISION!")
