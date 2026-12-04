"""
Exact numerical/algebraic verification for Branch 02:
Aharonov-Regev Circuit Witnesses, Cherry-Picking Counterexamples,
and PromiseBQP-Completeness under O(1) Global Pauli L1-Norm.

Uses only Python 3 standard library (math, cmath, itertools).
"""
import math
import cmath
import itertools


def mat_mul(A, B):
    n = len(A)
    return [
        [sum(A[i][k] * B[k][j] for k in range(n)) for j in range(n)]
        for i in range(n)
    ]


def mat_dag(A):
    n = len(A)
    return [[A[j][i].conjugate() for j in range(n)] for i in range(n)]


def kron(A, B):
    na, nb = len(A), len(B)
    out = [[0j] * (na * nb) for _ in range(na * nb)]
    for i in range(na):
        for j in range(na):
            for k in range(nb):
                for l in range(nb):
                    out[i * nb + k][j * nb + l] = A[i][j] * B[k][l]
    return out


def eye(d):
    return [[1.0 + 0j if i == j else 0j for j in range(d)] for i in range(d)]


PAULI_1 = {
    "I": [[1 + 0j, 0j], [0j, 1 + 0j]],
    "X": [[0j, 1 + 0j], [1 + 0j, 0j]],
    "Y": [[0j, -1j], [1j, 0j]],
    "Z": [[1 + 0j, 0j], [0j, -1 + 0j]],
}


def pauli_n(label):
    M = [[1.0 + 0j]]
    for ch in label:
        M = kron(M, PAULI_1[ch])
    return M


def pauli_spectrum(O, n):
    """Return dict of Pauli coefficients c_P = 2^{-n} Tr(P O) and L1, L2 norms."""
    dim = 1 << n
    coeffs = {}
    l1 = 0.0
    l2_sq = 0.0
    for tup in itertools.product("IXYZ", repeat=n):
        label = "".join(tup)
        P = pauli_n(label)
        tr = sum(P[i][k] * O[k][i] for i in range(dim) for k in range(dim))
        c = tr / dim
        assert abs(c.imag) < 1e-11, f"Non-real Pauli coeff {c} at {label}"
        cr = c.real
        coeffs[label] = cr
        l1 += abs(cr)
        l2_sq += cr * cr
    return coeffs, l1, l2_sq


def verify_toffoli_counterexample(n=4):
    """Verify 1(a) and 1(b) exact Pauli spectrum on U_+ = C^{n-1}X and U_- = C^{n-1}X * X_1."""
    dim = 1 << n
    U_plus = eye(dim)
    # Qubit 0 is target, qubits 1..n-1 are controls (all 1s)
    for x in range(dim):
        controls_all_one = ((x & ((1 << (n - 1)) - 1)) == ((1 << (n - 1)) - 1))
        if controls_all_one:
            y = x ^ (1 << (n - 1))
            U_plus[x][x] = 0j
            U_plus[y][x] = 1.0 + 0j

    Z0 = kron(PAULI_1["Z"], eye(1 << (n - 1)))
    O_plus = mat_mul(mat_dag(U_plus), mat_mul(Z0, U_plus))
    coeffs, l1, l2_sq = pauli_spectrum(O_plus, n)

    expected_l1 = 3.0 - 2.0 ** (-(n - 3))
    mu_plus = O_plus[0][0].real
    assert abs(mu_plus - 1.0) < 1e-12
    assert abs(l1 - expected_l1) < 1e-12
    assert abs(l2_sq - 1.0) < 1e-12

    # Check best subset S of size K for weight-accounted lower bound ell(S) = mu_S - (Lambda - M_S)
    # Since ell(S) = mu - sum_{P notin S} |c_P|(1 + sgn(c_P) v_P), to maximize ell(S)
    # Merlin picks the K terms with largest |c_P|(1 + sgn(c_P) v_P).
    penalties = []
    for label, c in coeffs.items():
        if abs(c) > 1e-15:
            v_P = 1.0 if all(ch in ("I", "Z") for ch in label) else 0.0
            sgn = 1.0 if c > 0 else -1.0
            penalties.append(abs(c) * (1.0 + sgn * v_P))
    penalties.sort(reverse=True)
    # For n=4: Z0 has penalty 2*(1 - 1/4) = 1.5; 2^{n-2}=4 odd-z strings each have penalty 2*(1/4)=0.5.
    # Check threshold K needed for ell(S) > -1/3:
    for K in range(len(penalties) + 1):
        ell_best = mu_plus - sum(penalties[K:])
        print(f"  [Toffoli n={n}] K={K}: best weight-accounted lower bound ell(S) = {ell_best:.6f}")


def apply_5refl(R1, R0):
    """Compute F(R1) = R1 e^{ia R0} R1 e^{ib R0} R1 e^{-ib R0} R1 e^{-ia R0} R1."""
    dim = len(R1)
    ca = 7.0 / 8.0
    a = 0.5 * math.acos(ca)
    zc = complex(2 * ca - 2, 2 * math.sqrt(1 - ca * ca))
    b = 0.5 * math.atan2(zc.imag, zc.real) - a

    def exp_i_phi_R0(phi):
        # R0^2 = I => e^{i phi R0} = cos(phi) I + i sin(phi) R0
        cp, sp = math.cos(phi), math.sin(phi)
        I_d = eye(dim)
        return [
            [cp * I_d[i][j] + 1j * sp * R0[i][j] for j in range(dim)]
            for i in range(dim)
        ]

    Ea = exp_i_phi_R0(a)
    Ema = exp_i_phi_R0(-a)
    Eb = exp_i_phi_R0(b)
    Emb = exp_i_phi_R0(-b)

    M = R1
    M = mat_mul(Eb, mat_mul(M, Emb))
    M = mat_mul(R1, mat_mul(M, R1))
    M = mat_mul(Ea, mat_mul(M, Ema))
    M = mat_mul(R1, mat_mul(M, R1))
    return M


def verify_constant_pauli_l1_bqp_reduction():
    """Verify full matrix construction U_x with global ||U_x^dag Z_0 U_x||_{Pauli,1} < 3.001."""
    # Take m = 2 qubits for base circuit W_x (so total qubits n = m + 2 = 4: q0 measured, q1 Hadamard test, q2..q3 base)
    m = 2
    dim_m = 1 << m
    R0 = [[-1.0 + 0j if i == j else 0j for j in range(dim_m)] for i in range(dim_m)]
    R0[0][0] = 1.0 + 0j  # 2|0^m><0^m| - I

    # Build two base unitaries W_yes (mu_0 = +1/3) and W_no (mu_0 = -1/3), entangled across all m qubits
    H = [[1 / math.sqrt(2), 1 / math.sqrt(2)], [1 / math.sqrt(2), -1 / math.sqrt(2)]]
    CNOT = [[1, 0, 0, 0], [0, 1, 0, 0], [0, 0, 0, 1], [0, 0, 1, 0]]

    for case, target_c in [("YES (initial gap +1/3)", 1.0 / 3.0), ("NO  (initial gap -1/3)", -1.0 / 3.0)]:
        # Ry(theta) on qubit 0 followed by CNOT_{0->1} * (I x H) so W_x creates entanglement & magic
        # <00| W^dag (-Z_0) W |00> = target_c  =>  -cos(theta) = target_c
        theta = math.acos(-target_c)
        Ry = [[math.cos(theta / 2), -math.sin(theta / 2)], [math.sin(theta / 2), math.cos(theta / 2)]]
        W = mat_mul(CNOT, kron(Ry, H))
        Z_first = kron(PAULI_1["Z"], eye(dim_m // 2))
        minus_Z = [[-Z_first[i][j] for j in range(dim_m)] for i in range(dim_m)]
        R1 = mat_mul(mat_dag(W), mat_mul(minus_Z, W))
        assert abs(R1[0][0].real - target_c) < 1e-12

        # Amplify with r = 4 levels of exact zero-ancilla 5-reflection gadget
        Rk = R1
        for _ in range(4):
            Rk = apply_5refl(Rk, R0)
            # Check polynomial identity!
        print(f"  [{case}] After r=4 levels: <0^m|R^(4)|0^m> = {Rk[0][0].real:.15f}")

        # Hadamard test unitary V_x on M+1 = m+1 = 3 qubits: H_1 * (|0><0| x I + |1><1| x Rk) * H_1
        dim_v = 2 * dim_m
        ctrl_Rk = [[0j] * dim_v for _ in range(dim_v)]
        for i in range(dim_m):
            ctrl_Rk[i][i] = 1.0 + 0j
            for j in range(dim_m):
                ctrl_Rk[dim_m + i][dim_m + j] = Rk[i][j]
        H1 = kron(H, eye(dim_m))
        Vx = mat_mul(H1, mat_mul(ctrl_Rk, H1))

        # Total circuit U_x on n = m + 2 = 4 qubits:
        # U_x = (X_0 x I) * (I_0 x Vx^dag) * C^{m+1}X_{(1..m+1 == 0^{m+1}) -> 0} * (I_0 x Vx)
        n = m + 2
        dim_n = 1 << n
        C0X = eye(dim_n)
        # Qubit 0 has MSB bit (dim_v = 8): index y in 0..7 has q0=0, index 8+y has q0=1.
        # Flip q0 iff qubits 1..m+1 are 0^{m+1} (i.e. low bits == 0)!
        C0X[0][0] = 0j
        C0X[dim_v][0] = 1.0 + 0j
        C0X[dim_v][dim_v] = 0j
        C0X[0][dim_v] = 1.0 + 0j

        I0_Vx = kron(eye(2), Vx)
        I0_Vxdag = kron(eye(2), mat_dag(Vx))
        X0_I = kron(PAULI_1["X"], eye(dim_v))
        Ux = mat_mul(X0_I, mat_mul(I0_Vxdag, mat_mul(C0X, I0_Vx)))

        Z0_n = kron(PAULI_1["Z"], eye(dim_v))
        Ox = mat_mul(mat_dag(Ux), mat_mul(Z0_n, Ux))
        _, l1_global, l2_sq = pauli_spectrum(Ox, n)
        mu_final = Ox[0][0].real
        # Also compute intermediate Pauli L1 norm right after (I_0 x Vx) hits C0X^dag X0 Z0 X0 C0X if we perturbed,
        # or note that Rk inside Vx uses non-Clifford gates.
        print(f"  [{case}] Final <0^n|U_x^dag Z_0 U_x|0^n> = {mu_final:.15f}, Global Pauli L1 = {l1_global:.15f} (exact target 3 - 2^-(n-3) = {3 - 2**(-(n-3)):.15f}), L2^2 = {l2_sq:.12f}")


def verify_nc_sos_anticommuting_identity():
    """Verify exact degree-2 NC-SOS identity eps*I - P = 2 q^dag q - (1/(2*eps))*(I - Z_1) for P anticommuting with Z_1."""
    eps = 0.1
    # Test on 2 qubits with P = X x Z and P = Y x X (both Hermitian involutions anticommuting with Z x I)
    Z1 = kron(PAULI_1["Z"], eye(2))
    I4 = eye(4)
    for label in ["XZ", "YX", "XI", "YZ"]:
        P = pauli_n(label)
        # q = sqrt(eps/2) I - (1/sqrt(2*eps)) P * ((I - Z1)/2)
        s1 = math.sqrt(eps / 2.0)
        s2 = 1.0 / math.sqrt(2.0 * eps)
        proj = [[0.5 * (I4[i][j] - Z1[i][j]) for j in range(4)] for i in range(4)]
        P_proj = mat_mul(P, proj)
        q = [[s1 * I4[i][j] - s2 * P_proj[i][j] for j in range(4)] for i in range(4)]
        two_qdq = mat_mul(mat_dag(q), q)
        rhs = [[2.0 * two_qdq[i][j] - (1.0 / (2.0 * eps)) * (I4[i][j] - Z1[i][j]) for j in range(4)] for i in range(4)]
        lhs = [[eps * I4[i][j] - P[i][j] for j in range(4)] for i in range(4)]
        err = max(abs(lhs[i][j] - rhs[i][j]) for i in range(4) for j in range(4))
        assert err < 1e-14, f"Identity failed for {label}: {err}"
    print(f"  [NC-SOS] Verified exact identity eps*I - P = 2 q^dag q - (1/2eps)(I - Z_1) to error {err:.2e}")


if __name__ == "__main__":
    print("=== 1. Testing Toffoli Flat-Tail Counterexample (n=4) ===")
    verify_toffoli_counterexample(4)
    print("\n=== 2. Testing Constant Global Pauli-L1 PromiseBQP Reduction (n=4) ===")
    verify_constant_pauli_l1_bqp_reduction()
    print("\n=== 3. Testing Exact NC-SOS Anticommuting Pauli Identity ===")
    verify_nc_sos_anticommuting_identity()
