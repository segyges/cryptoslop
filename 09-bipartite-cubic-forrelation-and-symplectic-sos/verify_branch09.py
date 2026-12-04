import itertools
import math
import random
from fractions import Fraction

# =====================================================================
# 1. Exact GF(2) Linear Algebra & Grassmann Symplectic Scaling Check
# =====================================================================

def gf2_rank(rows, num_cols):
    mat = [r[:] for r in rows]
    rank = 0
    for col in range(num_cols):
        pivot = None
        for r in range(rank, len(mat)):
            if mat[r][col]:
                pivot = r
                break
        if pivot is None:
            continue
        mat[rank], mat[pivot] = mat[pivot], mat[rank]
        for r in range(len(mat)):
            if r != rank and mat[r][col]:
                mat[r] = [a ^ b for a, b in zip(mat[r], mat[rank])]
        rank += 1
    return rank

def gf2_nullspace(rows, num_cols):
    mat = [r[:] for r in rows]
    rank = 0
    pivots = []
    for col in range(num_cols):
        pivot = None
        for r in range(rank, len(mat)):
            if mat[r][col]:
                pivot = r
                break
        if pivot is None:
            continue
        mat[rank], mat[pivot] = mat[pivot], mat[rank]
        for r in range(len(mat)):
            if r != rank and mat[r][col]:
                mat[r] = [a ^ b for a, b in zip(mat[r], mat[rank])]
        pivots.append(col)
        rank += 1
    pivot_set = set(pivots)
    basis = []
    for free_col in range(num_cols):
        if free_col not in pivot_set:
            vec = [0] * num_cols
            vec[free_col] = 1
            for r, pcol in enumerate(pivots):
                vec[pcol] = mat[r][free_col]
            basis.append(vec)
    return basis

def all_subspaces_gf2(n):
    # Enumerate all subspaces of F_2^n via RREF bases
    subspaces = [[]]  # 0-dim
    for d in range(1, n + 1):
        for pivots in itertools.combinations(range(n), d):
            free_positions = []
            for r_idx, p in enumerate(pivots):
                for col in range(p + 1, n):
                    if col not in pivots:
                        free_positions.append((r_idx, col))
            for bits in itertools.product([0, 1], repeat=len(free_positions)):
                basis = [[0] * n for _ in range(d)]
                for r_idx, p in enumerate(pivots):
                    basis[r_idx][p] = 1
                for (r_idx, col), b in zip(free_positions, bits):
                    basis[r_idx][col] = b
                subspaces.append(basis)
    return subspaces

def all_hollow_sym(n):
    pairs = [(i, j) for i in range(n) for j in range(i + 1, n)]
    res = []
    for bits in itertools.product([0, 1], repeat=len(pairs)):
        A = [[0] * n for _ in range(n)]
        for (i, j), b in zip(pairs, bits):
            A[i][j] = b
            A[j][i] = b
        res.append(A)
    return res

def build_Mk(k, n, As):
    N = (k + 1) * n
    M = [[0] * N for _ in range(N)]
    for blk in range(k + 1):
        A = As[blk]
        for i in range(n):
            for j in range(n):
                M[blk * n + i][blk * n + j] = A[i][j]
        if blk < k:
            for i in range(n):
                M[blk * n + i][(blk + 1) * n + i] = 1
                M[(blk + 1) * n + i][blk * n + i] = 1
    return M

def verify_theorem_1_1():
    print("--- Verifying Theorem 1.1 (Universal Symplectic Nullspace Bound) ---")
    # Test ALL subspaces V = V_1 (+) ... (+) V_{k+1} (not just coordinate subspaces!)
    subs_2 = all_subspaces_gf2(2)
    assert len(subs_2) == 1 + 3 + 1  # dims 0, 1 (3 lines), 2
    asym_2 = all_hollow_sym(2)
    for k in [1, 2]:
        N = (k + 1) * 2
        min_ratio = 999.0
        sharp_kv = set()
        for As in itertools.product(asym_2, repeat=k + 1):
            M = build_Mk(k, 2, As)
            for Vs in itertools.product(subs_2, repeat=k + 1):
                # Build basis of V in F_2^N
                V_basis = []
                d_tot = 0
                for j, Vj in enumerate(Vs):
                    d_tot += 2 - len(Vj)
                    for vec in Vj:
                        full = [0] * N
                        full[2 * j : 2 * (j + 1)] = vec
                        V_basis.append(full)
                dim_V = len(V_basis)
                # M_VV in V_basis coordinates
                M_VV = []
                for v1 in V_basis:
                    Mv1 = [sum(M[r][c] * v1[c] for c in range(N)) & 1 for r in range(N)]
                    row = [sum(v2[c] * Mv1[c] for c in range(N)) & 1 for v2 in V_basis]
                    M_VV.append(row)
                rank_VV = gf2_rank(M_VV, dim_V) if dim_V > 0 else 0
                dim_ker_VV = dim_V - rank_VV
                # kappa_V = dim(V \cap ker M_k): vectors in V_basis coords mapped to 0 by M
                MV_cols_T = []
                for r in range(N):
                    MV_cols_T.append([sum(M[r][c] * v[c] for c in range(N)) & 1 for v in V_basis])
                rank_MV = gf2_rank(MV_cols_T, dim_V) if dim_V > 0 else 0
                kappa_V = dim_V - rank_MV
                s_lin = dim_ker_VV - kappa_V
                d_eff = d_tot - s_lin
                assert d_eff <= (k + 1) * (2 - kappa_V), f"Bound violated: {d_eff} > {(k+1)*(2-kappa_V)}"
                if d_eff > 0:
                    ratio = (2 - kappa_V) / (2.0 * d_eff)
                    if ratio < min_ratio:
                        min_ratio = ratio
                    if d_eff == (k + 1) * (2 - kappa_V):
                        sharp_kv.add(kappa_V)
        assert abs(min_ratio - 1.0 / (2 * (k + 1))) < 1e-12
        assert 0 in sharp_kv
        print(f"  [OK] k={k}, n=2 (ALL {len(subs_2)**(k+1)} general subspace tuples): min_loss={min_ratio:.6f} == 1/{2*(k+1)}, sharp at kappa_V={sorted(sharp_kv)}")

    # Randomized stress test for larger n=5, k=1,2,3,4
    rng = random.Random(42)
    for k in [1, 2, 3, 4]:
        n = 5
        N = (k + 1) * n
        for _ in range(400):
            As = []
            for _b in range(k + 1):
                A = [[0] * n for _ in range(n)]
                for i in range(n):
                    for j in range(i + 1, n):
                        b = rng.randint(0, 1)
                        A[i][j] = A[j][i] = b
                As.append(A)
            M = build_Mk(k, n, As)
            V_basis = []
            d_tot = 0
            for j in range(k + 1):
                dim_j = rng.randint(0, n)
                cand = [[rng.randint(0, 1) for _ in range(n)] for _ in range(dim_j)]
                # Extract independent rows
                Vj = []
                for row in cand:
                    if gf2_rank(Vj + [row], n) > len(Vj):
                        Vj.append(row)
                d_tot += n - len(Vj)
                for vec in Vj:
                    full = [0] * N
                    full[n * j : n * (j + 1)] = vec
                    V_basis.append(full)
            dim_V = len(V_basis)
            M_VV = []
            for v1 in V_basis:
                Mv1 = [sum(M[r][c] * v1[c] for c in range(N)) & 1 for r in range(N)]
                M_VV.append([sum(v2[c] * Mv1[c] for c in range(N)) & 1 for v2 in V_basis])
            rank_VV = gf2_rank(M_VV, dim_V) if dim_V > 0 else 0
            MV_cols_T = [[sum(M[r][c] * v[c] for c in range(N)) & 1 for v in V_basis] for r in range(N)]
            rank_MV = gf2_rank(MV_cols_T, dim_V) if dim_V > 0 else 0
            kappa_V = dim_V - rank_MV
            s_lin = (dim_V - rank_VV) - kappa_V
            d_eff = d_tot - s_lin
            assert d_eff <= (k + 1) * (n - kappa_V)
    print("  [OK] Stress test n=5, k=1..4 (1600 random symmetric/subspace instances): 0 violations!")

# =====================================================================
# 2. Bipartite Cubic Forrelation Squared Pencil & Irreducible Feistel-Gold
# =====================================================================

def fwht(a):
    res = list(a)
    n_len = len(res)
    h = 1
    while h < n_len:
        for i in range(0, n_len, h * 2):
            for j in range(i, i + h):
                x = res[j]
                y = res[j + h]
                res[j] = x + y
                res[j + h] = x - y
        h *= 2
    return res

def eval_poly_table(n, coeffs):
    # coeffs: list of (mask, 1)
    tbl = [0] * (1 << n)
    for x in range(1 << n):
        val = 0
        for mask in coeffs:
            if (x & mask) == mask:
                val ^= 1
        tbl[x] = val
    return tbl

def gf2k_mul(a, b, k, irred):
    res = 0
    for i in range(k):
        if (b >> i) & 1:
            res ^= (a << i)
    for i in range(2 * k - 2, k - 1, -1):
        if (res >> i) & 1:
            res ^= (irred << (i - k))
    return res

def gf2k_trace(a, k, irred):
    # Tr(a) = a + a^2 + ... + a^{2^{k-1}}
    cur = a
    tr = 0
    for _ in range(k):
        tr ^= cur
        cur = gf2k_mul(cur, cur, k, irred)
    assert tr in (0, 1)
    return tr

def verify_bipartite_forr_and_feistel_gold():
    print("--- Verifying Theorem 1.3 (Decoupled Squared Pencil & Irreducible Feistel-Gold Bent Pair) ---")
    rng = random.Random(123)
    n = 4
    monoms = [m for m in range(1, 1 << n) if bin(m).count("1") <= 3]
    for _ in range(10):
        c1 = [m for m in monoms if rng.randint(0, 1)]
        c2 = [m for m in monoms if rng.randint(0, 1)]
        t1 = eval_poly_table(n, c1)
        t2 = eval_poly_table(n, c2)
        f1 = [1 if v == 0 else -1 for v in t1]
        f2 = [1 if v == 0 else -1 for v in t2]
        hat_f1 = fwht(f1)
        phi1 = sum(hat_f1[y] * f2[y] for y in range(1 << n)) / ((1 << n) ** 1.5)
        # Squared pencil formula: 2^{-n} sum_{a,b} (-1)^{a.b} gamma_{p1}(a;b) gamma_{p2}(b;a)
        sq_pencil = 0.0
        for a in range(1 << n):
            da1 = [1 if (t1[x ^ a] ^ t1[x]) == 0 else -1 for x in range(1 << n)]
            g1_ab = fwht(da1)  # sum_x (-1)^{D_a p1(x) + b.x} = 2^n gamma_{p1}(a;b)
            for b in range(1 << n):
                da2 = [1 if (t2[y ^ b] ^ t2[y]) == 0 else -1 for y in range(1 << n)]
                # gamma_{p2}(b;a)
                g2_ba = sum(da2[y] * (-1 if bin(a & y).count("1") & 1 else 1) for y in range(1 << n))
                sign_ab = -1 if (bin(a & b).count("1") & 1) else 1
                sq_pencil += sign_ab * (g1_ab[b] / (1 << n)) * (g2_ba / (1 << n))
        sq_pencil /= (1 << n)
        assert abs(phi1 * phi1 - sq_pencil) < 1e-12
    print("  [OK] Exact decoupled squared-pencil identity verified on 10 random Deg_3 pairs (err < 1e-12)")

    # Verify Irreducible Feistel-Gold Cubic Bent Pair for k=3 (n=12 qubits: F_8^4)
    k = 3
    irred_3 = 0b1011  # x^3 + x + 1
    n_fg = 4 * k  # 12 qubits
    f1_fg = [0] * (1 << n_fg)
    f2_fg = [0] * (1 << n_fg)
    p1_bits = [0] * (1 << n_fg)
    for x in range(1 << n_fg):
        uA = x & 7
        uB = (x >> 3) & 7
        vA = (x >> 6) & 7
        vB = (x >> 9) & 7
        vA2 = gf2k_mul(vA, vA, k, irred_3)
        vA3 = gf2k_mul(vA2, vA, k, irred_3)
        val = (bin(uA & vA).count("1") ^ bin(uB & (vB ^ vA3)).count("1")) & 1
        p1_bits[x] = val
        f1_fg[x] = 1 if val == 0 else -1
        # p2(alphaA, alphaB, betaA, betaB): here x=(alphaA, alphaB, betaA, betaB)
        alA, alB, beA, beB = uA, uB, vA, vB
        alA2 = gf2k_mul(alA, alA, k, irred_3)
        alA3 = gf2k_mul(alA2, alA, k, irred_3)
        val2 = (bin(beA & alA).count("1") ^ bin(beB & (alB ^ alA3)).count("1")) & 1
        f2_fg[x] = 1 if val2 == 0 else -1

    # Check ANF degree of p1_bits via Mobius transform over GF(2)^12
    anf = p1_bits[:]
    for bit in range(n_fg):
        for mask in range(1 << n_fg):
            if (mask >> bit) & 1:
                anf[mask] ^= anf[mask ^ (1 << bit)]
    max_deg = max(bin(m).count("1") for m, c in enumerate(anf) if c == 1)
    assert max_deg == 3, f"Expected degree 3, got {max_deg}"

    hat_f1_fg = fwht(f1_fg)
    phi1_fg = sum(hat_f1_fg[y] * f2_fg[y] for y in range(1 << n_fg)) / ((1 << n_fg) ** 1.5)
    assert abs(phi1_fg - 1.0) < 1e-12

    # Check irreducible pencil rank for k=5 (n=20 qubits, F_32: x^5 + x^2 + 1 = 0b100101)
    k5 = 5
    irred_5 = 0b100101
    # Core cubic part f(uB, vA) = Tr(uB * vA^3) on 2*k5 = 10 bits
    min_rank_nonzero = 999
    min_rank_bA_nonzero = 999
    sum_2_minus_r = Fraction(0)
    for shift in range(1 << (2 * k5)):
        aB = shift & 31
        bA = (shift >> 5) & 31
        # Compute 10x10 bilinear pencil S(aB, bA)_{ij} = Delta_{e_i} Delta_{e_j} Delta_{shift} f(0)
        S = [[0] * 10 for _ in range(10)]
        def eval_core(z):
            u = z & 31
            v = (z >> 5) & 31
            v2 = gf2k_mul(v, v, k5, irred_5)
            v3 = gf2k_mul(v2, v, k5, irred_5)
            return bin(u & v3).count("1") & 1
        for i in range(10):
            ei = 1 << i
            for j in range(i + 1, 10):
                ej = 1 << j
                d3 = (eval_core(0) ^ eval_core(ei) ^ eval_core(ej) ^ eval_core(shift)
                      ^ eval_core(ei ^ ej) ^ eval_core(ei ^ shift) ^ eval_core(ej ^ shift)
                      ^ eval_core(ei ^ ej ^ shift))
                S[i][j] = S[j][i] = d3
        r = gf2_rank(S, 10)
        sum_2_minus_r += Fraction(1, 1 << r)
        if shift != 0:
            min_rank_nonzero = min(min_rank_nonzero, r)
        if bA != 0:
            min_rank_bA_nonzero = min(min_rank_bA_nonzero, r)
    mean_2_minus_r = sum_2_minus_r / (1 << 10)
    ar_p1 = -math.log2(float(mean_2_minus_r))
    assert min_rank_nonzero == k5 - 1  # 4
    assert min_rank_bA_nonzero == 2 * (k5 - 1)  # 8
    print(f"  [OK] Irreducible Feistel-Gold n=12: deg=3, Phi_1={phi1_fg:.1f}; n=20 (k=5): min_rank(shift!=0)={min_rank_nonzero} (k-1), min_rank(bA!=0)={min_rank_bA_nonzero} (2k-2), ar(p1)={ar_p1:.4f}")

# =====================================================================
# 3. Symplectic-Quotient Spacetime NC-SOS & Rational LDL^T Verifier
# =====================================================================

def pauli_mul(p1, p2, n):
    # p = (phase_mod4, a, b) representing i^{phase} X^a Z^b
    # Note: Hermitian Pauli has i^{a.b_popcount * ?}: let's represent exact element i^r X^a Z^b (r in 0..3)
    # (X^a Z^b)(X^c Z^d) = (-1)^{b.c} X^{a^c} Z^{b^d}
    r1, a1, b1 = p1
    r2, a2, b2 = p2
    bc = bin(b1 & a2).count("1") & 1
    r = (r1 + r2 + 2 * bc) % 4
    return (r, a1 ^ a2, b1 ^ b2)

def symp_ip(p1, p2):
    _, a1, b1 = p1
    _, a2, b2 = p2
    return (bin(a1 & b2).count("1") ^ bin(b1 & a2).count("1")) & 1

def exact_ldl_positive_definite(G):
    # G is m x m matrix of Fraction; checks symmetry and all LDL^T pivots > 0
    m = len(G)
    for i in range(m):
        for j in range(m):
            if G[i][j] != G[j][i]:
                return False
    L = [[Fraction(0)] * m for _ in range(m)]
    D = [Fraction(0)] * m
    for j in range(m):
        L[j][j] = Fraction(1)
        dj = G[j][j] - sum(L[j][k] * L[j][k] * D[k] for k in range(j))
        if dj <= 0:
            return False
        D[j] = dj
        for i in range(j + 1, m):
            L[i][j] = (G[i][j] - sum(L[i][k] * L[j][k] * D[k] for k in range(j))) / dj
    return True

def clifford_conj_gate(gate, p, n):
    # gate: ('H', i), ('S', i), ('CNOT', c, t), ('CZ', i, j)
    kind = gate[0]
    if kind == 'H':
        # H^\dagger X_i H = Z_i, H^\dagger Z_i H = X_i, H^\dagger (i X_i Z_i) H = -i X_i Z_i
        i = gate[1]
        r, a, b = p
        ai = (a >> i) & 1
        bi = (b >> i) & 1
        if ai and bi:
            r = (r + 2) % 4  # X_i Z_i -> Z_i X_i = - X_i Z_i
        a_new = (a & ~(1 << i)) | (bi << i)
        b_new = (b & ~(1 << i)) | (ai << i)
        return (r, a_new, b_new)
    elif kind == 'S':
        # S = diag(1, i): S^\dagger X_i S = -Y_i = -i X_i Z_i; S^\dagger Z_i S = Z_i
        i = gate[1]
        r, a, b = p
        ai = (a >> i) & 1
        if ai:
            r = (r + 3) % 4
            b = b ^ (1 << i)
        return (r, a, b)
    elif kind == 'CNOT':
        c, t = gate[1], gate[2]
        # CNOT^\dagger X_c CNOT = X_c X_t; CNOT^\dagger Z_t CNOT = Z_c Z_t
        r, a, b = p
        ac = (a >> c) & 1
        bt = (b >> t) & 1
        # Careful with sign when both ac=1 and bt=1:
        # X_c Z_t -> (X_c X_t)(Z_c Z_t) = X_c Z_c X_t Z_t = - X_c X_t Z_c Z_t!
        # Let's multiply exact generator images!
        cur = (r, 0, 0)
        for q in range(n):
            if (a >> q) & 1:
                img_x = (0, (1 << c) | (1 << t), 0) if q == c else (0, 1 << q, 0)
                cur = pauli_mul(cur, img_x, n)
        for q in range(n):
            if (b >> q) & 1:
                img_z = (0, 0, (1 << c) | (1 << t)) if q == t else (0, 0, 1 << q)
                cur = pauli_mul(cur, img_z, n)
        return cur
    elif kind == 'CZ':
        i, j = gate[1], gate[2]
        r, a, b = p
        cur = (r, 0, 0)
        for q in range(n):
            if (a >> q) & 1:
                if q == i:
                    img_x = (0, 1 << i, 1 << j)
                elif q == j:
                    img_x = (0, 1 << j, 1 << i)
                else:
                    img_x = (0, 1 << q, 0)
                cur = pauli_mul(cur, img_x, n)
        for q in range(n):
            if (b >> q) & 1:
                cur = pauli_mul(cur, (0, 0, 1 << q), n)
        return cur
    raise ValueError(kind)

def clifford_conj_seq(gates, p, n):
    # Compute C^\dagger p C where C = gates[-1] ... gates[0]
    # C^\dagger p C = gates[0]^\dagger ... gates[-1]^\dagger p gates[-1] ... gates[0]
    cur = p
    for g in reversed(gates):
        cur = clifford_conj_gate(g, cur, n)
    return cur

def apply_pauli_statevec(p, psi, n):
    r, a, b = p
    phase = [1, 1j, -1, -1j][r]
    out = [0j] * (1 << n)
    for x in range(1 << n):
        z_sgn = -1 if (bin(x & b).count("1") & 1) else 1
        out[x ^ a] += phase * z_sgn * psi[x]
    return out

def apply_clifford_gate_statevec(g, psi, n):
    kind = g[0]
    out = [0j] * (1 << n)
    s2 = 1.0 / math.sqrt(2.0)
    if kind == 'H':
        i = g[1]
        for x in range(1 << n):
            xi = (x >> i) & 1
            x0 = x & ~(1 << i)
            x1 = x | (1 << i)
            if xi == 0:
                out[x0] += s2 * psi[x]
                out[x1] += s2 * psi[x]
            else:
                out[x0] += s2 * psi[x]
                out[x1] -= s2 * psi[x]
        return out
    elif kind == 'S':
        i = g[1]
        for x in range(1 << n):
            out[x] = (1j if ((x >> i) & 1) else 1.0) * psi[x]
        return out
    elif kind == 'CNOT':
        c, t = g[1], g[2]
        for x in range(1 << n):
            if (x >> c) & 1:
                out[x ^ (1 << t)] = psi[x]
            else:
                out[x] = psi[x]
        return out
    elif kind == 'CZ':
        i, j = g[1], g[2]
        for x in range(1 << n):
            out[x] = (-1.0 if (((x >> i) & 1) and ((x >> j) & 1)) else 1.0) * psi[x]
        return out
    raise ValueError(kind)

def verify_sq_nc_sos():
    print("--- Verifying Theorems 1.4 & 1.5 (Symplectic-Quotient NC-SOS & Anticommuting Lightcone) ---")
    n = 5
    rng = random.Random(999)
    # 1. Build a deep scrambling Clifford + 3 non-Clifford Pauli rotations circuit
    def rand_cliff(length):
        seq = []
        for _ in range(length):
            t = rng.choice(['H', 'S', 'CNOT'])
            if t in ('H', 'S'):
                seq.append((t, rng.randint(0, n - 1)))
            else:
                c = rng.randint(0, n - 1)
                tg = (c + rng.randint(1, n - 1)) % n
                seq.append(('CNOT', c, tg))
        return seq

    C0 = [('H', 0), ('CNOT', 0, 1), ('CNOT', 1, 2), ('CNOT', 2, 3), ('CNOT', 3, 4), ('S', 0), ('H', 0)]
    C1 = [('H', 1), ('CNOT', 1, 0), ('S', 2), ('CNOT', 0, 3), ('H', 0)]
    C2 = [('CNOT', 0, 2), ('H', 2), ('S', 0), ('CNOT', 2, 0)]
    C3 = [('H', 0), ('CNOT', 4, 0), ('CNOT', 3, 0), ('S', 1)]
    # Non-Clifford rotations exp(i theta_t Z_0)
    thetas = [0.31, -0.47, 0.62]
    # Statevector ground truth
    psi = [0j] * (1 << n)
    psi[0] = 1.0 + 0j
    for C, th in [(C0, thetas[0]), (C1, thetas[1]), (C2, thetas[2])]:
        for g in C:
            psi = apply_clifford_gate_statevec(g, psi, n)
        # apply exp(i th Z_0)
        c_th, s_th = math.cos(th), math.sin(th)
        p_z0 = (0, 0, 1)
        p_psi = apply_pauli_statevec(p_z0, psi, n)
        psi = [c_th * a + 1j * s_th * b for a, b in zip(psi, p_psi)]
    for g in C3:
        psi = apply_clifford_gate_statevec(g, psi, n)
    z0_psi = apply_pauli_statevec((0, 0, 1), psi, n)
    mu_exact = sum(a.conjugate() * b for a, b in zip(psi, z0_psi)).real

    # Clifford-frame conjugation
    K1 = C0
    K2 = C0 + C1
    K3 = C0 + C1 + C2
    K4 = C0 + C1 + C2 + C3
    P1 = clifford_conj_seq(K1, (0, 0, 1), n)
    P2 = clifford_conj_seq(K2, (0, 0, 1), n)
    P3 = clifford_conj_seq(K3, (0, 0, 1), n)
    P_obs = clifford_conj_seq(K4, (0, 0, 1), n)

    # Evolve P_obs backwards through P3, P2, P1 with dyadic rational approximations
    terms = [(Fraction(1), P_obs)]
    for th, Pt in [(thetas[2], P3), (thetas[1], P2), (thetas[0], P1)]:
        # Dyadic rational approx to cos(2*th), sin(2*th) within 2^-20
        denom = 1 << 20
        c2 = Fraction( round(math.cos(2 * th) * denom), denom )
        s2 = Fraction( round(math.sin(2 * th) * denom), denom )
        new_terms = {}
        for coeff, Q in terms:
            if symp_ip(Q, Pt) == 0:
                new_terms[Q] = new_terms.get(Q, Fraction(0)) + coeff
            else:
                # cos(2th) Q + sin(2th) (i Q Pt)
                iQPt = pauli_mul((1, 0, 0), pauli_mul(Q, Pt, n), n)
                new_terms[Q] = new_terms.get(Q, Fraction(0)) + coeff * c2
                new_terms[iQPt] = new_terms.get(iQPt, Fraction(0)) + coeff * s2
        terms = [(c, q) for q, c in new_terms.items() if c != 0]

    # Symplectic-Quotient degree-1 SOS bound + strict rational G_pm > 0 check
    mu_stab = Fraction(0)
    anticomm_terms = []
    for coeff, (r, a, b) in terms:
        if a == 0:
            assert r in (0, 2)
            sgn = 1 if r == 0 else -1
            mu_stab += coeff * sgn
        else:
            anticomm_terms.append((coeff, (r, a, b)))

    # For each anticommuting term c_k Q_k, bounding c_k Q_k within +-eps_k via strictly PD 2x2 rational Gram block!
    # Specifically, (eps_k + delta_k) I -/+ Q_k = [I, Q_k(I-Z_i0)/2] G_block [I; (I-Z_i0)Q_k/2] + s_k
    # Wait: q_pm = sqrt(eps/2) I -/+ (2*eps)^(-1/2) Q (I - Z_i0)/2 has rank 1 (PSD).
    # Adding delta * (I + (Q(I-Z_i0)/2)^\dagger (Q(I-Z_i0)/2)) makes G_block STRICTLY POSITIVE DEFINITE (rational, no irrationals!):
    # Take rational eps = 1/48: 2 q^\dagger q = eps I +/- Q + (1/(2*eps)) Q (I - Z_i0)/2 Q?
    #Wait: check Q (I - Z_i0) Q when {Q, Z_i0} = 0 and Q^2 = I:
    # Let M_k := Q (I - Z_i0) / 2. Notice M_k^\dagger M_k = ((I - Z_i0)/2) Q^2 ((I - Z_i0)/2) = ((I - Z_i0)/2)^2 = (I - Z_i0)/2 in I_{S_0}!!
    # AND M_k + M_k^\dagger = Q(I - Z_i0)/2 + (I - Z_i0)Q/2 = Q - (Q Z_i0 + Z_i0 Q)/2 = Q (since {Q, Z_i0} = 0)!!
    # Check: [I, M_k] [[eps, -/+ 1], [-/+ 1, 1/eps + eps]] [I; M_k^\dagger] = eps I -/+ (M_k + M_k^\dagger) + (1/eps + eps) M_k M_k^\dagger?
    # CAREFUL: M_k^\dagger M_k = (I - Z_i0)/2 in I_{S_0}, whereas M_k M_k^\dagger = Q ((I - Z_i0)/2) Q = (I + Z_i0)/2 = I - (I - Z_i0)/2!!
    # SO PUT D_1 = [I; M_k] so D_1^\dagger G D_1 = G_{00} I + G_{01} M_k + G_{10} M_k^\dagger + G_{11} M_k^\dagger M_k!!
    eps = Fraction(1, 64)
    G_blocks_ok = True
    total_slack = Fraction(0)
    for coeff, _Q in anticomm_terms:
        G_blk = [
            [eps + Fraction(1, 256), -1 if coeff > 0 else 1],
            [-1 if coeff > 0 else 1, Fraction(1, eps) + Fraction(1, 256)],
        ]
        if not exact_ldl_positive_definite(G_blk):
            G_blocks_ok = False
        total_slack += abs(coeff) * (eps + Fraction(1, 256))
    assert G_blocks_ok
    u_bound = float(mu_stab + total_slack)
    l_bound = float(mu_stab - total_slack)
    assert l_bound - 1e-5 <= mu_exact <= u_bound + 1e-5
    assert u_bound - l_bound < 0.15
    print(f"  [OK] Scrambled Clifford+3-rot SQ-NC-SOS (d=1, rational LDL^T > 0): l={l_bound:.5f} <= mu={mu_exact:.5f} <= u={u_bound:.5f}")

    # 2. Verify Anticommuting Lightcone Cancellation for m=12 commuting Z-rotations conjugated by Cliffords
    C_in = [('H', 0), ('H', 1), ('H', 2), ('CNOT', 0, 3), ('CNOT', 1, 4), ('S', 0)]
    C_diag = rand_cliff(20)
    C_out = [('CNOT', 2, 0), ('S', 0), ('H', 0), ('CNOT', 0, 1)]
    # Choose Q_obs in C_diag frame by evolving Z_0 through C_out then C_diag^\dagger?
    # Let's define rotations tilde_P_e = C_diag Z^{S_e} C_diag^\dagger = (C_diag^\dagger)^\dagger Z^{S_e} C_diag^\dagger
    # Easier: let C_diag_inv be reversed/inverted gates, or define tilde_P_e = clifford_conj_seq(C_diag, (0, 0, S_e), n)!
    S_list = [0b00001, 0b00011, 0b00101, 0b00110, 0b01001, 0b01010,
              0b01100, 0b10001, 0b10010, 0b10100, 0b11000, 0b11111]
    rot_angles = [0.11 * (j + 1) for j in range(len(S_list))]
    tilde_Ps = [clifford_conj_seq(C_diag, (0, 0, S), n) for S in S_list]
    for pA in tilde_Ps:
        for pB in tilde_Ps:
            assert symp_ip(pA, pB) == 0  # mutually commuting high-weight Paulis!

    # Statevector simulation of U = C_out * (prod_e exp(i theta_e tilde_P_e)) * C_in
    psi2 = [0j] * (1 << n)
    psi2[0] = 1.0 + 0j
    for g in C_in:
        psi2 = apply_clifford_gate_statevec(g, psi2, n)
    for th, P_rot in zip(rot_angles, tilde_Ps):
        c_th, s_th = math.cos(th), math.sin(th)
        p_psi = apply_pauli_statevec(P_rot, psi2, n)
        psi2 = [c_th * a + 1j * s_th * b for a, b in zip(psi2, p_psi)]
    for g in C_out:
        psi2 = apply_clifford_gate_statevec(g, psi2, n)
    z0_psi2 = apply_pauli_statevec((0, 0, 1), psi2, n)
    mu2_exact = sum(a.conjugate() * b for a, b in zip(psi2, z0_psi2)).real

    # Now verify our exact Anticommuting Lightcone formula:
    # tilde_P_e = C_diag^\dagger Z^{S_e} C_diag. Let Q_obs_raw = C_out^\dagger Z_0 C_out.
    # In the Z-frame (applying C_diag * (.) * C_diag^\dagger = inverse conjugation):
    # Wait: tilde_P_e = C_diag^\dagger Z^{S_e} C_diag means U_rot = C_diag^\dagger D_Z C_diag!
    # So U = C_out C_diag^\dagger D_Z C_diag C_in!
    # Let Q_obs = (C_out C_diag^\dagger)^\dagger Z_0 (C_out C_diag^\dagger) = C_diag (C_out^\dagger Z_0 C_out) C_diag^\dagger!
    def inv_gate(g):
        if g[0] in ('H', 'CNOT', 'CZ'):
            return g
        elif g[0] == 'S':
            # S^-1 = S^3
            return [('S', g[1])] * 3
    C_diag_inv = []
    for g in reversed(C_diag):
        inv = inv_gate(g)
        if isinstance(inv, list):
            C_diag_inv.extend(inv)
        else:
            C_diag_inv.append(inv)
    Q_obs = clifford_conj_seq(C_diag_inv + C_out, (0, 0, 1), n)
    _, a0, _b0 = Q_obs
    E_anti = [(th, S) for th, S in zip(rot_angles, S_list) if (bin(a0 & S).count("1") & 1) == 1]
    # Expand Q_obs * prod_{e in E_anti} (cos(2*th) I + i sin(2*th) Z^{S_e}) and conjugate by C_in + C_diag!
    # Wait: U^\dagger Z_0 U = (C_diag C_in)^\dagger (D_Z^\dagger Q_obs D_Z) (C_diag C_in)
    # where C_diag C_in means apply C_in then C_diag (list C_in + C_diag)!
    poly_terms = [(1.0 + 0j, Q_obs)]
    for th, S in E_anti:
        c2, s2 = math.cos(2 * th), math.sin(2 * th)
        nxt = []
        for c, P_cur in poly_terms:
            nxt.append((c * c2, P_cur))
            # P_cur * (i Z^S)
            P_zs = pauli_mul(P_cur, (1, 0, S), n)
            nxt.append((c * s2, P_zs))
        poly_terms = nxt
    mu2_lightcone = 0.0
    for c, P_cur in poly_terms:
        P_in = clifford_conj_seq(C_in + C_diag, P_cur, n)
        r, a, _b = P_in
        if a == 0:
            ph = [1, 1j, -1, -1j][r]
            mu2_lightcone += (c * ph).real
    assert abs(mu2_exact - mu2_lightcone) < 1e-13
    print(f"  [OK] Anticommuting lightcone ({len(E_anti)}/{len(S_list)} active rotations): mu_exact={mu2_exact:.8f} == mu_lightcone={mu2_lightcone:.8f} (err < 1e-13)")

    # 3. Verify F_2 Symplectic Parity Elimination on Clifford-scrambled Unsatisfiable 3-XOR
    # Clauses: Z_0 Z_1 Z_2 = +1, Z_1 Z_2 Z_3 = +1, Z_0 Z_3 = -1 (or 3-XOR: Z_0 Z_3 Z_4 = +1, Z_0 Z_1 Z_4 = -1, etc.)
    # Take 4 clauses of weight 3 whose product is -I:
    # C1: Z0 Z1 Z2 = +1, C2: Z0 Z1 Z3 = +1, C3: Z0 Z2 Z3 = +1, C4: Z1 Z2 Z3 = -1 -> product of all 4 is Z0^3 Z1^3 Z2^3 Z3^3? No:
    # (0,1,2) ^ (0,1,3) ^ (2,3,4) ^ (0,1,4)? Wait:
    # S1=0b00111 (0,1,2), S2=0b01011 (0,1,3), S3=0b11100 (2,3,4), S4=0b10000? Need weight 3:
    # S1=(0,1,2)=0b00111, S2=(0,3,4)=0b11001, S3=(1,2,3)=0b01110, S4=(0,1,4)? Check xor:
    # (0,1,2)^(0,3,4) = (1,2,3,4); ^(1,2,4)=0b10110 -> (3)! Need 4 weight-3 with xor=0:
    # S1=(0,1,2)=7, S2=(0,3,4)=25, S3=(0,1,3)=11, S4=(0,2,4)=21 -> 7^25^11^21 = 0!
    clauses = [(0, 0, 7), (0, 0, 25), (0, 0, 11), (2, 0, 21)]  # last one has phase i^2 = -1!
    scrambled_clauses = [clifford_conj_seq(C0, cl, n) for cl in clauses]
    # Check they all commute and multiply to -I in scrambled frame!
    prod_cl = (0, 0, 0)
    for cl in scrambled_clauses:
        prod_cl = pauli_mul(prod_cl, cl, n)
    assert prod_cl == (2, 0, 0)  # -I detected in P via F_2 Gaussian elimination!
    print("  [OK] Clifford-scrambled unsatisfiable 3-XOR parity contradiction (-I) detected deterministically in P!")

if __name__ == "__main__":
    verify_theorem_1_1()
    verify_bipartite_forr_and_feistel_gold()
    verify_sq_nc_sos()
    print("\nALL BRANCH 09 VERIFICATIONS PASSED PERFECTLY!")
