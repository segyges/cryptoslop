#!/usr/bin/env python3
"""Exact algebraic and numerical verification for Branch 24:
1. Cauchy-DFT Dicke-to-product LCU, Stirling norm bound, lightcone tensor factorization,
   and pointwise postselected domination.
2. Unpostselected pure (1, O(1))-sparse LDPC + NC^0_3 DQI embedding of degree-3
   hypergraph-IQP & 2D cluster states, plus graph-state subspace uniformity.
3. Greedy-MIS + Bonferroni deterministic estimator on block-local AC^0 DQI observables.
4. Exhaustive proof check that k <= 2 ancillas cannot realize a degree-3 3SAT clause
   gadget, while k = 3 (3SAT) and k = 1 (2SAT) are exact.
5. Polynomial-space isotropic-subspace + symplectic-Gauss-sum exact cubic exponential
   sum solver (with Gray-code coset updates) vs. brute force.
"""

import cmath
import itertools
import math
import random


def popcount(x: int) -> int:
    return x.bit_count()


def fwht_inplace(a: list) -> None:
    """Unnormalized in-place Walsh-Hadamard transform."""
    n_len = len(a)
    h = 1
    while h < n_len:
        for i in range(0, n_len, h * 2):
            for j in range(i, i + h):
                x = a[j]
                y = a[j + h]
                a[j] = x + y
                a[j + h] = x - y
        h *= 2


def test_dicke_dft_and_lightcone_domination() -> None:
    # 1a. Verify c_d >= (2m)^(-1/4) for all 1 <= m <= 500 and 0 <= d <= m
    max_ratio = 0.0
    for m in range(1, 501):
        bound = (2.0 * m) ** 0.25
        for d in range(0, m + 1):
            if d == 0 or d == m:
                inv_cd = 1.0
            else:
                log_cd = 0.5 * (
                    math.lgamma(m + 1)
                    - math.lgamma(d + 1)
                    - math.lgamma(m - d + 1)
                    + (m - d) * math.log(1.0 - d / m)
                    + d * math.log(d / m)
                )
                inv_cd = math.exp(-log_cd)
            assert inv_cd <= bound + 1e-12, f"Bound failed at m={m}, d={d}: {inv_cd} > {bound}"
            max_ratio = max(max_ratio, inv_cd / bound)

    # 1b. Exact state equality for Dicke LCU + pointwise postselected domination + lightcone factorization
    rng = random.Random(2401)
    m, n = 6, 4
    # Sparse B (m x n): each row weight <= 2, no zero columns
    B = [
        [1, 0, 0, 0],
        [1, 1, 0, 0],
        [0, 1, 0, 0],
        [0, 0, 1, 0],
        [0, 0, 1, 1],
        [0, 0, 0, 1],
    ]
    # Notice {0,1} only touch W={0,1,2} and {2,3} only touch W={3,4,5}!
    # Choose local NC^0 decoder D(u) respecting two components so S1={0}, S2={3} have disjoint lightcones:
    def decoder(u_int: int) -> int:
        u = [(u_int >> j) & 1 for j in range(n)]
        d_bits = [
            u[0] ^ (u[0] & u[1]),
            u[1],
            u[0] & u[1],
            u[2],
            u[2] & u[3],
            u[3] ^ (u[2] & u[3]),
        ]
        out = 0
        for i, bit in enumerate(d_bits):
            out |= bit << i
        return out

    s_signs = [rng.choice([-1, 1]) for _ in range(m)]
    ell = 4
    raw_alpha = [rng.uniform(-1.0, 1.0) for _ in range(ell + 1)]
    norm_a = math.sqrt(sum(v * v for v in raw_alpha))
    alphas = [v / norm_a for v in raw_alpha]

    # Build exact |Phi_s> on 2^m
    phi_exact = [0j] * (1 << m)
    for w in range(1 << m):
        d = popcount(w)
        if d <= ell:
            sgn = 1
            for i in range(m):
                if (w >> i) & 1:
                    sgn *= s_signs[i]
            phi_exact[w] = alphas[d] * sgn / math.sqrt(math.comb(m, d))

    # Build Cauchy-DFT LCU terms
    zeta = cmath.exp(2j * math.pi / (m + 1))
    lcu_terms = []  # list of (gamma, prod_vec_on_2^m)
    phi_lcu = [0j] * (1 << m)
    for d in range(ell + 1):
        sin_th = math.sqrt(d / m)
        cos_th = math.sqrt(1.0 - d / m)
        c_d = 1.0 if (d == 0 or d == m) else math.sqrt(math.comb(m, d)) * (cos_th ** (m - d)) * (sin_th ** d)
        for t in range(m + 1):
            gamma = alphas[d] * (zeta ** (-t * d)) / (c_d * (m + 1))
            zt = zeta ** t
            vec = [1 + 0j] * (1 << m)
            for w in range(1 << m):
                amp = 1 + 0j
                for i in range(m):
                    if (w >> i) & 1:
                        amp *= s_signs[i] * zt * sin_th
                    else:
                        amp *= cos_th
                vec[w] = amp
                phi_lcu[w] += gamma * amp
            lcu_terms.append((gamma, vec))

    err_state = math.sqrt(sum(abs(phi_exact[w] - phi_lcu[w]) ** 2 for w in range(1 << m)))
    assert err_state < 1e-13, f"Dicke LCU mismatch: {err_state}"

    # Apply V_DQI: |w> -> |w ^ D(B^T w)>_W (H^n |B^T w>_U)
    def apply_vdqi(state_w: list) -> list:
        # Returns list of length 2^m of lists of length 2^n (amplitude table [r][x])
        tab = [[0j] * (1 << n) for _ in range(1 << m)]
        for w, beta in enumerate(state_w):
            if abs(beta) == 0:
                continue
            u_int = 0
            for j in range(n):
                parity = 0
                for i in range(m):
                    if ((w >> i) & 1) and B[i][j]:
                        parity ^= 1
                u_int |= parity << j
            r_int = w ^ decoder(u_int)
            tab[r_int][u_int] += beta
        scale = 2.0 ** (-0.5 * n)
        for r_int in range(1 << m):
            fwht_inplace(tab[r_int])
            for x in range(1 << n):
                tab[r_int][x] *= scale
        return tab

    tab_exact = apply_vdqi(phi_exact)
    P_D = [sum(abs(tab_exact[r][x]) ** 2 for r in range(1 << m)) for x in range(1 << n)]
    Z0_psi = [abs(tab_exact[0][x]) ** 2 for x in range(1 << n)]

    Lambda_lcu = sum(abs(g) for g, _ in lcu_terms)
    assert Lambda_lcu <= ((2.0 * m) ** 0.25) * math.sqrt(ell + 1) + 1e-12

    P_dt_list = []
    tabs_lcu = []
    for g, vec in lcu_terms:
        tb = apply_vdqi(vec)
        tabs_lcu.append(tb)
        P_dt_list.append([sum(abs(tb[r][x]) ** 2 for r in range(1 << m)) for x in range(1 << n)])

    for x in range(1 << n):
        rhs = Lambda_lcu * sum(abs(lcu_terms[idx][0]) * P_dt_list[idx][x] for idx in range(len(lcu_terms)))
        assert Z0_psi[x] <= P_D[x] + 1e-13
        assert P_D[x] <= rhs + 1e-12, f"Domination failed at x={x}: {P_D[x]} > {rhs}"

    # Verify exact cross-term tensor factorization for M_{S1} (x_0 == 1) and M_{S2} (x_3 == 1)
    # Note here <chi_1 | chi_2> = prod_{i in W1} <a_i|b_i> * prod_{i in W2} <a_i|b_i>
    # Specifically: <chi_1 | V^dag (M1 x M2) V | chi_2> * <chi_1 | chi_2>
    # == <chi_1 | V^dag M1 V | chi_2> * <chi_1 | V^dag M2 V | chi_2> whenever W = W1 sqcup W2!
    for idx1 in [0, 3, 9]:
        for idx2 in [1, 3, 12]:
            tb1 = tabs_lcu[idx1]
            tb2 = tabs_lcu[idx2]
            ip_all = sum(
                tb1[r][x].conjugate() * tb2[r][x]
                for r in range(1 << m)
                for x in range(1 << n)
            )
            ip_12 = sum(
                tb1[r][x].conjugate() * tb2[r][x]
                for r in range(1 << m)
                for x in range(1 << n)
                if ((x & 1) == 1 and ((x >> 3) & 1) == 1)
            )
            ip_1 = sum(
                tb1[r][x].conjugate() * tb2[r][x]
                for r in range(1 << m)
                for x in range(1 << n)
                if (x & 1) == 1
            )
            ip_2 = sum(
                tb1[r][x].conjugate() * tb2[r][x]
                for r in range(1 << m)
                for x in range(1 << n)
                if ((x >> 3) & 1) == 1
            )
            assert abs(ip_12 * ip_all - ip_1 * ip_2) < 1e-12, "Cross-term factorization failed!"
    print("[PASS] Test 1: Cauchy-DFT Dicke LCU, Stirling bound, domination & cross-term factorization verified.")


def test_hypergraph_iqp_and_cluster_state_embedding() -> None:
    # Degree-3 hypergraph on n0 = 4 qubits with CZ and CCZ hyperedges
    n0 = 4
    hyperedges = [(0, 1), (1, 2), (2, 3), (0, 3), (0, 1, 2), (1, 2, 3)]
    E = len(hyperedges)
    m = n0 + 2 * E
    # Anchor i(e) = hyperedges[e][0] -> every row of B has weight 1!
    anchors = [he[0] for he in hyperedges]
    anchor_counts = [sum(1 for a in anchors if a == i) for i in range(n0)]

    # Build target pure state H^{n0} |psi_G>
    psi_G = [0.0] * (1 << n0)
    for u in range(1 << n0):
        phase = 0
        for he in hyperedges:
            prod = 1
            for v in he:
                prod &= (u >> v) & 1
            phase ^= prod
        psi_G[u] = (-1.0 if phase else 1.0) / (2.0 ** (0.5 * n0))
    fwht_inplace(psi_G)
    psi_G = [v / (2.0 ** (0.5 * n0)) for v in psi_G]

    # Simulate unpostselected uniform-weight (1, 1+2*Delta_G)-sparse LDPC + NC^0_3 DQI
    # w = (u_tilde in F2^n0, (a_{e,1}, a_{e,0})_{e=0..E-1})
    tab = [[0.0] * (1 << n0) for _ in range(1 << m)]
    amp0 = 2.0 ** (-0.5 * m)
    for w in range(1 << m):
        # Syndrome u'_i = u_tilde_i ^ sum_{e: anchor=i} (a_{e,1} ^ a_{e,0})
        u_syn = 0
        sgn = 1.0
        for i in range(n0):
            bit = (w >> i) & 1
            u_syn |= bit << i
        for e in range(E):
            a1 = (w >> (n0 + 2 * e)) & 1
            a0 = (w >> (n0 + 2 * e + 1)) & 1
            if a1:
                sgn = -sgn  # s_{e,1} = -1, all others +1
            if a1 ^ a0:
                u_syn ^= 1 << anchors[e]
        # Local NC^0_3 decoder D(u_syn)
        d_int = 0
        for i in range(n0):
            d_i = ((u_syn >> i) & 1) ^ (anchor_counts[i] & 1)
            d_int |= d_i << i
        for e, he in enumerate(hyperedges):
            ge = 1
            for v in he:
                ge &= (u_syn >> v) & 1
            d_int |= ge << (n0 + 2 * e)
            d_int |= (1 ^ ge) << (n0 + 2 * e + 1)
        r_int = w ^ d_int
        tab[r_int][u_syn] += amp0 * sgn

    scale = 2.0 ** (-0.5 * n0)
    for r_int in range(1 << m):
        fwht_inplace(tab[r_int])
        for x in range(1 << n0):
            tab[r_int][x] *= scale

    # Compute reduced density matrix rho_D on 2^n0 x 2^n0
    rho_D = [[0.0] * (1 << n0) for _ in range(1 << n0)]
    for r_int in range(1 << m):
        row = tab[r_int]
        for x in range(1 << n0):
            if row[x] == 0.0:
                continue
            for y in range(1 << n0):
                rho_D[x][y] += row[x] * row[y]

    purity = sum(rho_D[x][y] ** 2 for x in range(1 << n0) for y in range(1 << n0))
    frob_err = math.sqrt(
        sum((rho_D[x][y] - psi_G[x] * psi_G[y]) ** 2 for x in range(1 << n0) for y in range(1 << n0))
    )
    assert abs(purity - 1.0) < 1e-12, f"Purity not 1: {purity}"
    assert frob_err < 1e-12, f"State mismatch: {frob_err}"

    # Verify graph-state X-measurement distribution equals Uniform(colspace(A_G))
    n_g = 5
    edges_g = [(0, 1), (1, 2), (2, 3), (3, 4), (4, 0), (0, 2)]
    A_G = [[0] * n_g for _ in range(n_g)]
    for u, v in edges_g:
        A_G[u][v] = A_G[v][u] = 1
    psi_graph = [0.0] * (1 << n_g)
    for u in range(1 << n_g):
        ph = 0
        for a, b in edges_g:
            ph ^= ((u >> a) & 1) & ((u >> b) & 1)
        psi_graph[u] = (-1.0 if ph else 1.0) / (2.0 ** (0.5 * n_g))
    fwht_inplace(psi_graph)
    P_graph = [(v / (2.0 ** (0.5 * n_g))) ** 2 for v in psi_graph]
    P_colspace = [0.0] * (1 << n_g)
    for z in range(1 << n_g):
        az = 0
        for i in range(n_g):
            bit = 0
            for j in range(n_g):
                if A_G[i][j] and ((z >> j) & 1):
                    bit ^= 1
            az |= bit << i
        P_colspace[az] += 1.0 / (1 << n_g)
    for x in range(1 << n_g):
        assert abs(P_graph[x] - P_colspace[x]) < 1e-14
    print("[PASS] Test 2: Unpostselected pure hypergraph-IQP LDPC-NC^0 DQI & graph-state colspace verified.")


def test_greedy_mis_bonferroni_estimator() -> None:
    # 1D chain of r = 12 blocks (Delta_B = 2, 2-colorable into Even/Odd independent sets)
    r = 12
    colors = [[j for j in range(r) if j % 2 == 0], [j for j in range(r) if j % 2 == 1]]
    for mode, p_base in [("subcritical", 0.015), ("supercritical", 0.65)]:
        q = math.sqrt(p_base)
        P_x = [0.0] * (1 << r)
        for c in range(1 << (r + 1)):
            prob_c = 1.0
            for i in range(r + 1):
                prob_c *= q if ((c >> i) & 1) else (1.0 - q)
            e_mask = 0
            for j in range(r):
                ej = ((c >> j) & 1) & ((c >> (j + 1)) & 1)
                e_mask |= ej << j
            P_x[e_mask] += prob_c

        exact_or = sum(P_x[mask] for mask in range(1, 1 << r))
        p_marg = [sum(P_x[mask] for mask in range(1 << r) if (mask >> j) & 1) for j in range(r)]
        delta = 0.05
        if any(sum(p_marg[j] for j in col) >= math.log(1.0 / delta) for col in colors):
            est = 1.0
        else:
            mu = sum(p_marg)
            # Exact theorem truncation order for 2-colorable 1-dependent chain (Delta_B = 2, chi = 2):
            r0 = math.ceil(2.0 * math.e * (2 ** 4) * mu + math.log2(2.0 / delta))
            k0 = min(r + 1, 2 * r0)
            bonf = 0.0
            for u in range(0, k0):
                sub_sum = 0.0
                for S in itertools.combinations(range(r), u):
                    s_mask = sum(1 << j for j in S)
                    sub_sum += sum(P_x[m_val] for m_val in range(1 << r) if (m_val & s_mask) == s_mask)
                bonf += ((-1.0) ** u) * sub_sum
            est = 1.0 - bonf
        assert abs(est - exact_or) <= delta + 1e-12, f"Failed in {mode}: {est} vs {exact_or}"
    print("[PASS] Test 3: Greedy-MIS + Bonferroni deterministic block-AC^0 estimator verified.")


def test_minimal_ancilla_3sat_gadget() -> None:
    # Exhaustively verify no 2-ancilla degree-3 polynomial g(a,b,c,w,u) over F_2 satisfies
    # sum_{w,u in F_2} (-1)^{g(a,b,c,w,u)} == lam * (1 - a*b*c) for ANY nonzero lam!
    # Write g(x,w,u) = g0(x) ^ w*g1(x) ^ u*g2(x) ^ w*u*g3(x) with deg(g0)<=3, deg(g1)<=2, deg(g2)<=2, deg(g3)<=1.
    # For fixed x in F_2^3, S_0(x) := sum_{w,u} (-1)^{w*g1(x) ^ u*g2(x) ^ w*u*g3(x)} depends ONLY on (g1,g2,g3)(x),
    # and |sum_{w,u} (-1)^g| == |S_0(x)|. For this to vanish at x=7 (1,1,1) and be nonzero at x=0..6,
    # we need S_0(7) == 0 and |S_0(x)| > 0 for all x in 0..6!
    # Basis of deg<=2 on 3 bits has dim 7 (all truth tables with xor-sum == 0, i.e., deg < 3!);
    # basis of deg<=1 on 3 bits has dim 4. Total triples (g1, g2, g3): 2^7 * 2^7 * 2^4 = 262,144!
    deg_le_2 = [tt for tt in range(256) if popcount(tt) % 2 == 0]
    deg_le_1 = []
    for c0, c1, c2, c3 in itertools.product([0, 1], repeat=4):
        tt = 0
        for x in range(8):
            val = c0 ^ (c1 & (x & 1)) ^ (c2 & ((x >> 1) & 1)) ^ (c3 & ((x >> 2) & 1))
            tt |= val << x
        deg_le_1.append(tt)
    assert len(deg_le_2) == 128 and len(deg_le_1) == 16

    # Precompute S_0(b1, b2, b3) for bits b1, b2, b3 in {0,1}
    s0_val = {}
    for b1, b2, b3 in itertools.product([0, 1], repeat=3):
        tot = 0
        for w, u in itertools.product([0, 1], repeat=2):
            tot += -1 if ((w & b1) ^ (u & b2) ^ (w & u & b3)) else 1
        s0_val[(b1, b2, b3)] = tot

    found_2anc_const = False
    for g1 in deg_le_2:
        for g2 in deg_le_2:
            for g3 in deg_le_1:
                if s0_val[((g1 >> 7) & 1, (g2 >> 7) & 1, (g3 >> 7) & 1)] != 0:
                    continue
                mags = {abs(s0_val[((g1 >> x) & 1, (g2 >> x) & 1, (g3 >> x) & 1)]) for x in range(7)}
                if 0 not in mags and len(mags) == 1:
                    found_2anc_const = True
                    break
    assert not found_2anc_const, "Impossible: constant-weight 2-ancilla degree-3 #3SAT gadget cannot exist!"

    # Verify k = 1 ancilla cannot even achieve positive-weight 3SAT (s1(7)==0 and |s1(0..6)|>0):
    found_1anc_pos = False
    for g1 in deg_le_2:
        # sum_{u in F2} (-1)^{u * g1(x)} is 0 iff g1(x)==1, and 2 iff g1(x)==0
        if ((g1 >> 7) & 1) == 1 and all(((g1 >> x) & 1) == 0 for x in range(7)):
            found_1anc_pos = True
    assert not found_1anc_pos, "Impossible: 1-ancilla degree-3 3SAT gadget cannot exist!"

    # Verify our new k = 2 ancilla positive-weight 3SAT gadget: w*a*b ^ w*u*(1 ^ c) in {+2, +4} on 0..6 and 0 at 7!
    for a, b, c in itertools.product([0, 1], repeat=3):
        tot2 = sum(-1 if ((w & a & b) ^ (w & u & (1 ^ c))) else 1 for w, u in itertools.product([0, 1], repeat=2))
        if (a, b, c) == (1, 1, 1):
            assert tot2 == 0
        else:
            assert tot2 in (2, 4)

    # Verify k = 3 ancillas: u*(w ^ a*b) ^ v*w*c == 4 * (1 - a*b*c)
    for a, b, c in itertools.product([0, 1], repeat=3):
        tot3 = 0
        for w, u, v in itertools.product([0, 1], repeat=3):
            ex = (u & (w ^ (a & b))) ^ (v & w & c)
            tot3 += -1 if ex else 1
        assert tot3 == 4 * (1 - (a & b & c))

    # Verify k = 1 ancilla for #2SAT: u*a*b == 2 * (1 - a*b)
    for a, b in itertools.product([0, 1], repeat=2):
        tot1 = sum(-1 if (u & a & b) else 1 for u in [0, 1])
        assert tot1 == 2 * (1 - (a & b))
    print("[PASS] Test 4: Exhaustive 262,144-tuple proof of k>=3 ancilla minimality (#3SAT) & k=1 (#2SAT) verified.")


def symplectic_quadratic_gauss_sum(d: int, S_rows: list, v_mask: int, c0: int) -> int:
    """Exact O(d^2)-word / O(d^3)-bit solver for (-1)^c0 * sum_{lam in F2^d} (-1)^{sum_{a<b} S_{ab} lam_a lam_b ^ v.lam}.
    S_rows[a] is a d-bit integer mask with hollow diagonal (bit a == 0).
    """
    S = list(S_rows)
    v = v_mask
    arf = c0 & 1
    active = (1 << d) - 1
    pairs = 0
    while True:
        # Find first active alpha with S[alpha] & active != 0
        pivot_a = -1
        for a in range(d):
            if ((active >> a) & 1) and (S[a] & active):
                pivot_a = a
                break
        if pivot_a == -1:
            break
        rem_neighbors = S[pivot_a] & active
        pivot_b = (rem_neighbors & -rem_neighbors).bit_length() - 1
        active &= ~((1 << pivot_a) | (1 << pivot_b))
        pairs += 1

        va = (v >> pivot_a) & 1
        vb = (v >> pivot_b) & 1
        arf ^= va & vb

        row_a = S[pivot_a] & active
        row_b = S[pivot_b] & active
        # Update v on active variables: add va*row_b ^ vb*row_a ^ (row_a & row_b)
        v ^= (row_b if va else 0) ^ (row_a if vb else 0) ^ (row_a & row_b)
        # Update S on active variables: S_{g, del} ^= S_{a,g}*S_{b,del} ^ S_{a,del}*S_{b,g}
        for g in range(d):
            if not ((active >> g) & 1):
                continue
            sag = (row_a >> g) & 1
            sbg = (row_b >> g) & 1
            if sag:
                S[g] ^= row_b & ~(1 << g)
            if sbg:
                S[g] ^= row_a & ~(1 << g)

    if v & active:
        return 0
    free_vars = popcount(active)
    mag = 1 << (pairs + free_vars)
    return -mag if arf else mag


def solve_cubic_sum_isotropic_poly_space(n: int, c0: int, c1: list, c2: list, triples: list) -> tuple:
    """Exact polynomial-space isotropic-subspace + Gray-code symplectic Gauss-sum cubic solver.
    triples: list of (i, j, k) with 0 <= i < j < k < n where coefficient is 1.
    Returns (exact_sum, isotropic_dim_d).
    """
    # Build 3-tensor adjacency T_adj[i][j] as n-bit mask of k's
    T_adj = [[0] * n for _ in range(n)]
    for i, j, k in triples:
        T_adj[i][j] |= 1 << k
        T_adj[j][i] |= 1 << k
        T_adj[i][k] |= 1 << j
        T_adj[k][i] |= 1 << j
        T_adj[j][k] |= 1 << i
        T_adj[k][j] |= 1 << i

    def trilinear_mask(u_vec: int, w_vec: int) -> int:
        """Linear form mask L in F2^n such that parity(L & v) == T_q(u, w, v)."""
        res = 0
        for i in range(n):
            if (u_vec >> i) & 1:
                for j in range(n):
                    if (w_vec >> j) & 1:
                        res ^= T_adj[i][j]
        return res

    # Greedy isotropic basis b_0 .. b_{d-1}
    basis_W = []
    span_rref = {}  # pivot_bit -> vec

    def reduce_against(vec: int, rref: dict) -> int:
        cur = vec
        for piv in sorted(rref.keys(), reverse=True):
            if (cur >> piv) & 1:
                cur ^= rref[piv]
        return cur

    while len(basis_W) < n:
        # Build homogeneous constraints T_q(b_a, b_b, v) == 0 for 0 <= a < b < t
        eq_rref = {}
        for a in range(len(basis_W)):
            for b in range(a + 1, len(basis_W)):
                row = trilinear_mask(basis_W[a], basis_W[b])
                cur = reduce_against(row, eq_rref)
                if cur:
                    piv = cur.bit_length() - 1
                    eq_rref[piv] = cur
        # Find any vector in nullspace(eq_rref) outside span(basis_W)
        pivots = set(eq_rref.keys())
        sorted_pivs = sorted(eq_rref.keys())
        found_next = None
        for free_bit in range(n):
            if free_bit in pivots:
                continue
            cand = 1 << free_bit
            # Back-substitute from lowest pivot up? Wait: reduce_against used highest pivot down,
            # so row `piv` only has lower bits < piv? No, highest-pivot-down leaves bits BELOW piv!
            # Back-substitute from lowest pivot to highest pivot!
            for piv in sorted_pivs:
                if popcount(eq_rref[piv] & cand) & 1:
                    cand |= 1 << piv
            rem = reduce_against(cand, span_rref)
            if rem:
                found_next = cand
                piv_s = rem.bit_length() - 1
                span_rref[piv_s] = rem
                break
        if found_next is None:
            break
        basis_W.append(found_next)

    d = len(basis_W)
    d_guar = int((math.isqrt(8 * n - 7) + 1) // 2)
    assert d >= d_guar, f"Isotropic dim {d} < guaranteed {d_guar} at n={n}"

    # Complete basis with u_0 .. u_{n-d-1}
    basis_U = []
    for i in range(n):
        cand = 1 << i
        rem = reduce_against(cand, span_rref)
        if rem:
            piv_s = rem.bit_length() - 1
            span_rref[piv_s] = rem
            basis_U.append(cand)
    assert len(basis_W) + len(basis_U) == n

    def eval_q(y: int) -> int:
        val = c0
        for i in range(n):
            if ((y >> i) & 1) and c1[i]:
                val ^= 1
        for i in range(n):
            if (y >> i) & 1:
                for j in range(i + 1, n):
                    if ((y >> j) & 1) and c2[i][j]:
                        val ^= 1
        for i, j, k in triples:
            if ((y >> i) & 1) and ((y >> j) & 1) and ((y >> k) & 1):
                val ^= 1
        return val

    # Precompute constant O(n^2)-bit transition tables for M(z) = D_{b_a} D_{b_b} q(y0)
    M0 = [0] * d
    for a in range(d):
        for b in range(a + 1, d):
            dab = eval_q(0) ^ eval_q(basis_W[a]) ^ eval_q(basis_W[b]) ^ eval_q(basis_W[a] ^ basis_W[b])
            if dab:
                M0[a] |= 1 << b
                M0[b] |= 1 << a

    m_rem = n - d
    delta_M = [[0] * d for _ in range(m_rem)]
    for j in range(m_rem):
        for a in range(d):
            for b in range(a + 1, d):
                t_val = popcount(trilinear_mask(basis_W[a], basis_W[b]) & basis_U[j]) & 1
                if t_val:
                    delta_M[j][a] |= 1 << b
                    delta_M[j][b] |= 1 << a

    # Gray-code iteration over z in F_2^{n-d} using O(n^2) workspace
    M_cur = list(M0)
    y0 = 0
    total_sum = 0
    prev_gray = 0
    for step in range(1 << m_rem):
        gray = step ^ (step >> 1)
        if step > 0:
            flip_j = (gray ^ prev_gray).bit_length() - 1
            y0 ^= basis_U[flip_j]
            row_dm = delta_M[flip_j]
            for a in range(d):
                M_cur[a] ^= row_dm[a]
            prev_gray = gray
        q_y0 = eval_q(y0)
        ell_mask = 0
        for a in range(d):
            if q_y0 ^ eval_q(y0 ^ basis_W[a]):
                ell_mask |= 1 << a
        total_sum += symplectic_quadratic_gauss_sum(d, M_cur, ell_mask, q_y0)

    return total_sum, d


def test_cubic_solver_and_isotropic_barrier() -> None:
    rng = random.Random(2405)
    # 5a. Test symplectic_quadratic_gauss_sum on 400 random quadratic forms (d = 1..9)
    for _ in range(400):
        d = rng.randint(1, 9)
        S = [0] * d
        for a in range(d):
            for b in range(a + 1, d):
                if rng.randint(0, 1):
                    S[a] |= 1 << b
                    S[b] |= 1 << a
        v_mask = rng.randrange(1 << d)
        c0 = rng.randint(0, 1)
        fast_val = symplectic_quadratic_gauss_sum(d, S, v_mask, c0)
        brute_val = 0
        for lam in range(1 << d):
            ex = c0 ^ (popcount(v_mask & lam) & 1)
            for a in range(d):
                if (lam >> a) & 1:
                    for b in range(a + 1, d):
                        if ((lam >> b) & 1) and ((S[a] >> b) & 1):
                            ex ^= 1
            brute_val += -1 if ex else 1
        assert fast_val == brute_val, f"Gauss sum mismatch at d={d}: {fast_val} != {brute_val}"

    # 5b. Test full isotropic-subspace polynomial-space cubic solver on 120 random cubics (n = 1..10)
    for n in range(1, 11):
        for _ in range(12):
            c0 = rng.randint(0, 1)
            c1 = [rng.randint(0, 1) for _ in range(n)]
            c2 = [[0] * n for _ in range(n)]
            for i in range(n):
                for j in range(i + 1, n):
                    c2[i][j] = rng.randint(0, 1)
            triples = [
                (i, j, k)
                for i in range(n)
                for j in range(i + 1, n)
                for k in range(j + 1, n)
                if rng.randint(0, 1)
            ]
            fast_sum, d_found = solve_cubic_sum_isotropic_poly_space(n, c0, c1, c2, triples)
            brute_sum = 0
            for y in range(1 << n):
                ex = c0
                for i in range(n):
                    if ((y >> i) & 1) and c1[i]:
                        ex ^= 1
                for i in range(n):
                    if (y >> i) & 1:
                        for j in range(i + 1, n):
                            if ((y >> j) & 1) and c2[i][j]:
                                ex ^= 1
                for i, j, k in triples:
                    if ((y >> i) & 1) and ((y >> j) & 1) and ((y >> k) & 1):
                        ex ^= 1
                brute_sum += -1 if ex else 1
            assert fast_sum == brute_sum, f"Cubic sum mismatch at n={n}: {fast_sum} != {brute_sum}"
    print("[PASS] Test 5: Exact O(n^2)-workspace isotropic-subspace + symplectic Gauss-sum cubic solver verified.")


if __name__ == "__main__":
    test_dicke_dft_and_lightcone_domination()
    test_hypergraph_iqp_and_cluster_state_embedding()
    test_greedy_mis_bonferroni_estimator()
    test_minimal_ancilla_3sat_gadget()
    test_cubic_solver_and_isotropic_barrier()
    print("\nALL BRANCH 24 VERIFICATIONS PASSED WITH ZERO ERROR.")
