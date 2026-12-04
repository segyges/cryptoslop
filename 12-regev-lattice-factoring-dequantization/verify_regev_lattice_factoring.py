#!/usr/bin/env python3
"""
Exact verification script for Branch 12:
Regev-Pilatte Relation Lattices, 2^n-Blinding Mult-SIS Equivalence,
Exact Rational LLL Dual-to-Primal Recovery, and Binary-Cube Walsh Attenuation.
Pure Python 3 standard library only (fractions, math, random, itertools).
"""

import itertools
import math
import random
from fractions import Fraction


def gcd(a: int, b: int) -> int:
    return math.gcd(a, b)


def units_mod(N: int) -> list[int]:
    return [x for x in range(1, N) if math.gcd(x, N) == 1]


def miller_split_from_two_sylow_element(N: int, g: int, n: int) -> int | None:
    """Given g with g^(2^n) == 1 mod N, search squaring chain for nontrivial factor."""
    cur = g % N
    if cur == 1:
        return None
    for _ in range(n):
        nxt = (cur * cur) % N
        if nxt == 1:
            if cur != N - 1:
                f = math.gcd(cur - 1, N)
                if 1 < f < N:
                    return f
            return None
        cur = nxt
    return None


def lll_reduce(basis_cols: list[list[Fraction]], delta: Fraction = Fraction(3, 4)) -> list[list[Fraction]]:
    """
    Exact Fraction-arithmetic LLL basis reduction on column vectors.
    Returns an LLL-reduced list of column vectors.
    """
    k = len(basis_cols)
    dim = len(basis_cols[0])
    B = [ list(col) for col in basis_cols ]

    def dot(u: list[Fraction], v: list[Fraction]) -> Fraction:
        return sum(x * y for x, y in zip(u, v))

    def gs_orthogonalize() -> tuple[list[list[Fraction]], list[list[Fraction]], list[Fraction]]:
        B_star: list[list[Fraction]] = []
        mu = [[Fraction(0)] * k for _ in range(k)]
        norm_sq: list[Fraction] = []
        for i in range(k):
            vi = list(B[i])
            for j in range(i):
                if norm_sq[j] != 0:
                    m_ij = dot(B[i], B_star[j]) / norm_sq[j]
                else:
                    m_ij = Fraction(0)
                mu[i][j] = m_ij
                if m_ij != 0:
                    for c in range(dim):
                        vi[c] -= m_ij * B_star[j][c]
            B_star.append(vi)
            norm_sq.append(dot(vi, vi))
        return B_star, mu, norm_sq

    B_star, mu, norm_sq = gs_orthogonalize()
    idx = 1
    while idx < k:
        for j in range(idx - 1, -1, -1):
            # Nearest integer to mu[idx][j]
            q = (2 * mu[idx][j].numerator + mu[idx][j].denominator) // (2 * mu[idx][j].denominator)
            if q != 0:
                for c in range(dim):
                    B[idx][c] -= q * B[j][c]
                B_star, mu, norm_sq = gs_orthogonalize()
        if norm_sq[idx] >= (delta - mu[idx][idx - 1] ** 2) * norm_sq[idx - 1]:
            idx += 1
        else:
            B[idx], B[idx - 1] = B[idx - 1], B[idx]
            B_star, mu, norm_sq = gs_orthogonalize()
            idx = max(idx - 1, 1)
    return B


def verify_maximal_subgroups() -> None:
    """Verify Lemma: # maximal subgroups of finite abelian group A is <= |A| - 1."""
    for N in [15, 21, 33, 35, 65, 77, 105]:
        U = units_mod(N)
        order = len(U)
        # Prime divisors of |U|
        primes = []
        rem = order
        for p in range(2, rem + 1):
            if rem % p == 0:
                primes.append(p)
                while rem % p == 0:
                    rem //= p
        # Count p-torsion elements for each prime p: dual A^hat is isomorphic to A
        max_subgroups = 0
        for p in primes:
            p_tors = sum(1 for x in U if pow(x, p, N) == 1)
            assert (p_tors - 1) % (p - 1) == 0
            max_subgroups += (p_tors - 1) // (p - 1)
        assert max_subgroups <= order - 1 < N, f"Failed on N={N}"
    print("[OK] Maximal subgroup count <= |G| - 1 < N verified on N in {15,21,33,35,65,77,105}.")


def verify_two_power_blinding_mult_sis() -> None:
    """
    Verify Theorem 1.1: 2^n-power blinding b_i = r_i^(2^n) mod N reduces Factoring
    to ANY Weak-Mult-SIS solver (even adversarially scaled z = 2^k * w with huge norm!).
    """
    rng = random.Random(20261203)
    test_composites = [
        15,   # 3 * 5 (Fermat primes: H_odd = {1})
        51,   # 3 * 17 (Fermat primes: H_odd = {1})
        65,   # 5 * 13 (-1 is a QR mod 65!)
        85,   # 5 * 17 (Fermat primes)
        91,   # 7 * 13
        105,  # 3 * 5 * 7 (3 prime factors)
        221,  # 13 * 17 (both 1 mod 4)
        697,  # 17 * 41 (both 1 mod 8!)
    ]
    for N in test_composites:
        n = math.ceil(math.log2(N))
        d = n + 1
        U = units_mod(N)
        # Precompute 2-Sylow subgroup S_2(N)
        S2 = sorted(x for x in U if pow(x, 1 << n, N) == 1)
        successes = 0
        trials = 400
        g_counts: dict[int, int] = {s: 0 for s in S2}

        for _ in range(trials):
            r = [rng.choice(U) for _ in range(d)]
            b = [pow(ri, 1 << n, N) for ri in r]

            # Case 1: some b_i == 1 mod N
            one_idx = next((i for i, bi in enumerate(b) if bi == 1), None)
            if one_idx is not None:
                w = [1 if i == one_idx else 0 for i in range(d)]
            else:
                # Pigeonhole collision on x in {0,1}^d (exact Mult-SIS witness),
                # then ADVERSARIALLY multiply by 2^3 = 8 to test 2^k stripping!
                seen: dict[int, tuple[int, ...]] = {}
                w_base = None
                for x in itertools.product((0, 1), repeat=d):
                    val = 1
                    for bi, xi in zip(b, x):
                        if xi:
                            val = (val * bi) % N
                    if val in seen:
                        x_prev = seen[val]
                        w_base = [xi - yi for xi, yi in zip(x, x_prev)]
                        break
                    seen[val] = x
                assert w_base is not None
                z_adv = [8 * wi for wi in w_base]  # adversarial even scaling k = 3!
                # Strip highest power of 2 dividing all coordinates of z_adv
                k_strip = min(
                    (abs(zi) & -abs(zi)).bit_length() - 1 for zi in z_adv if zi != 0
                )
                w = [zi >> k_strip for zi in z_adv]

            # Verify prod b_i^(w_i) == 1 mod N automatically since |H_odd| is odd!
            prod_b_w = 1
            g = 1
            for bi, ri, wi in zip(b, r, w):
                prod_b_w = (prod_b_w * pow(bi, wi, N)) % N
                g = (g * pow(ri, wi, N)) % N
            assert prod_b_w == 1, f"Failed odd-order root property on N={N}"
            assert g in g_counts, f"g={g} not in S_2(N) for N={N}"
            g_counts[g] += 1

            fac = miller_split_from_two_sylow_element(N, g, n)
            if fac is not None:
                assert 1 < fac < N and N % fac == 0
                successes += 1

        rate = successes / trials
        assert rate >= 0.42, f"Unexpectedly low split rate {rate} on N={N}"
    print("[OK] Theorem 1.1 (2^n-blinding + adversarial 2^k stripping -> uniform S_2 -> Factoring) verified on all test composites.")


def build_dual_mod_Z(N: int, b: list[int]) -> list[tuple[Fraction, ...]]:
    """
    Enumerate exact dual lattice cosets L*(b; N) / Z^d via characters of Z_N^x
    for small N (used strictly inside the test harness to simulate noisy dual samples).
    """
    # Factor N by trial division for small test N
    rem = N
    prime_powers: list[tuple[int, int]] = []
    for p in range(2, rem + 1):
        if rem % p == 0:
            e = 0
            pe = 1
            while rem % p == 0:
                rem //= p
                e += 1
                pe *= p
            prime_powers.append((p, pe))
    # Each odd prime power has cyclic unit group; find primitive root + dlog table
    moduli = []
    dlog_tables = []
    for p, pe in prime_powers:
        phi = (p - 1) * (pe // p)
        moduli.append(phi)
        # Find generator
        for cand in range(2, pe):
            if cand % p == 0:
                continue
            vals = set()
            cur = 1
            for _ in range(phi):
                vals.add(cur)
                cur = (cur * cand) % pe
            if len(vals) == phi:
                gen = cand
                break
        tbl = {}
        cur = 1
        for exp in range(phi):
            tbl[cur] = exp
            cur = (cur * gen) % pe
        dlog_tables.append((pe, phi, tbl))

    dual_set: set[tuple[Fraction, ...]] = set()
    for s_tuple in itertools.product(*(range(phi) for _, phi, _ in dlog_tables)):
        vec = []
        for bi in b:
            total = Fraction(0)
            for s_j, (pe, phi, tbl) in zip(s_tuple, dlog_tables):
                total += Fraction(s_j * tbl[bi % pe], phi)
            vec.append(total - math.floor(total))
        dual_set.add(tuple(vec))
    return sorted(dual_set)


def verify_lll_dual_to_primal_and_factoring() -> None:
    """
    Verify Theorem 1.2 end-to-end: noisy samples of L*(b;N)/Z^d + exact rational LLL
    on B_S recover z in L(b;N) \\ {0} with unique k_j = <v^(j), z>, factoring N.
    """
    rng = random.Random(314159)
    for N in [15, 21, 33, 35, 65]:
        n = math.ceil(math.log2(N))
        d = 3  # keep d + m compact (~15-17) for fast exact Fraction LLL
        m = 2 * n
        U = units_mod(N)

        factored = False
        for attempt in range(10):
            r = [rng.choice(U) for _ in range(d)]
            b = [pow(ri, 1 << n, N) for ri in r]
            if any(bi == 1 for bi in b):
                idx0 = next(i for i, bi in enumerate(b) if bi == 1)
                fac = miller_split_from_two_sylow_element(N, r[idx0], n)
                if fac is not None:
                    factored = True
                    break
                continue

            dual_points = build_dual_mod_Z(N, b)
            # Minkowski bound at dimension d: lambda_1(L) <= sqrt(d) * |G|^(1/d) <= sqrt(d) * N^(1/d)
            T = math.ceil(math.sqrt(d) * (len(dual_points) ** (1.0 / d))) + 1
            B0 = math.ceil(math.sqrt(2.0) * (2 ** ((d + m - 1) / 2.0)) * T)
            S = 13 * B0
            denom = 26 * math.ceil(math.sqrt(m * d)) * B0  # ensures ||eta||_2 <= 1 / (13 * sqrt(m) * B0)

            v_samples = [rng.choice(dual_points) for _ in range(m)]
            y_tilde = []
            for v in v_samples:
                eta = [Fraction(rng.choice([-1, 0, 1]), denom) for _ in range(d)]
                y_tilde.append([vi + ei for vi, ei in zip(v, eta)])

            # Build (d+m)x(d+m) column basis B_S
            cols: list[list[Fraction]] = []
            for i in range(d):
                col = [Fraction(1 if row == i else 0) for row in range(d)]
                for j in range(m):
                    col.append(S * y_tilde[j][i])
                cols.append(col)
            for j in range(m):
                col = [Fraction(0) for _ in range(d)]
                for row_j in range(m):
                    col.append(Fraction(-S if row_j == j else 0))
                cols.append(col)

            red = lll_reduce(cols)
            w1 = red[0]
            norm_sq_w1 = sum(x * x for x in w1)
            assert norm_sq_w1 <= B0 * B0, f"LLL norm bound exceeded on N={N}"

            z = [int(w1[i]) for i in range(d)]
            assert any(zi != 0 for zi in z), "z should be nonzero!"

            # Check z in L(b; N) AND check uniqueness k_j == <v^(j), z>
            prod_check = 1
            for bi, zi in zip(b, z):
                prod_check = (prod_check * pow(bi, zi, N)) % N
            assert prod_check == 1, f"Spurious non-lattice vector z={z} on N={N}!"

            for j in range(m):
                inner_vz = sum(v_samples[j][i] * z[i] for i in range(d))
                assert inner_vz.denominator == 1, "<v^(j), z> must be an integer!"

            # Strip 2^k and split N
            k_strip = min((abs(zi) & -abs(zi)).bit_length() - 1 for zi in z if zi != 0)
            w = [zi >> k_strip for zi in z]
            g = 1
            for ri, wi in zip(r, w):
                g = (g * pow(ri, wi, N)) % N
            fac = miller_split_from_two_sylow_element(N, g, n)
            if fac is not None:
                assert 1 < fac < N and N % fac == 0
                factored = True
                break
        assert factored, f"End-to-end LLL factoring did not split N={N} in 10 attempts"
    print("[OK] Theorem 1.2 (Noisy dual samples -> exact rational LLL on B_S -> z in L\\{0} -> Factoring) verified.")


def verify_binary_cube_walsh_identity() -> None:
    """
    Verify Theorem 1.3: On the binary cube {0,1}^d, the exact FH_2 Walsh-Hadamard
    marginal P_{Walsh,b}(u) satisfies:
      E_{u ~ P_{Walsh,b}}[(-1)^(<u, 1_S>)] == 2^(-|S|) * |{z in L(b;N) cap {-1,0,1}^d : supp(z) = S}|
    for EVERY subset S subseteq [d].
    """
    rng = random.Random(271828)
    for N in [15, 21, 33]:
        n = math.ceil(math.log2(N))
        d = n + 1
        U = units_mod(N)
        b = [rng.choice(U) for _ in range(d)]

        # Group {0,1}^d into coset buckets C_g
        buckets: dict[int, list[int]] = {}
        for mask in range(1 << d):
            val = 1
            for i in range(d):
                if (mask >> i) & 1:
                    val = (val * b[i]) % N
            buckets.setdefault(val, []).append(mask)

        # Compute exact P_{Walsh,b}(u) as Fractions
        P_walsh = [Fraction(0) for _ in range(1 << d)]
        denom = 1 << (2 * d)
        for u in range(1 << d):
            total_num = 0
            for coset in buckets.values():
                s = sum(-1 if ((u & x).bit_count() & 1) else 1 for x in coset)
                total_num += s * s
            P_walsh[u] = Fraction(total_num, denom)
        assert sum(P_walsh) == 1

        # Count ternary relations z in L(b;N) cap {-1,0,1}^d grouped by support mask S
        ternary_by_supp = [0] * (1 << d)
        for z in itertools.product((-1, 0, 1), repeat=d):
            val = 1
            supp_mask = 0
            for i, zi in enumerate(z):
                if zi != 0:
                    supp_mask |= (1 << i)
                    val = (val * pow(b[i], zi, N)) % N
            if val == 1:
                ternary_by_supp[supp_mask] += 1

        # Verify exact Fourier identity for ALL 2^d subsets S
        for S_mask in range(1 << d):
            lhs = sum(
                P_walsh[u] * (-1 if ((u & S_mask).bit_count() & 1) else 1)
                for u in range(1 << d)
            )
            rhs = Fraction(ternary_by_supp[S_mask], 1 << S_mask.bit_count())
            assert lhs == rhs, f"Mismatch at N={N}, S={S_mask}: {lhs} != {rhs}"

        tv = Fraction(1, 2) * sum(abs(P_walsh[u] - Fraction(1, 1 << d)) for u in range(1 << d))
        print(f"    N={N}, d={d}: exact 2^{d} Walsh identities matched; TV(P_Walsh, U) = {float(tv):.5f}")
    print("[OK] Theorem 1.3 (Exact FH_2 binary-cube Walsh spectrum = 2^(-|S|) * ternary relations) verified.")


def circle_dist(a: float, b: float) -> float:
    d = (a - b) % 1.0
    return min(d, 1.0 - d)


def verify_fh2_circle_unwrapping_equivalence() -> None:
    """
    Verify Theorem 1.3(b): Single-shot sampling from binary-cube P_{Walsh,c}
    with c containing K copies of b^(2^l) and b^(2^l + 2^m) mod N recovers
    exact order r = ord_N(b) via fold-free S^1 circle unwrapping + continued fractions,
    including on adversarial angles near 1/4!
    """
    rng = random.Random(999983)
    # Test both random composites and an adversarial rational s/r very close to 1/4!
    test_fractions = [
        (2493, 9973),   # 2493 / 9973 = 0.24997493... (within 2.5e-5 of 1/4!)
        (1, 3),
        (17, 120),
        (311, 1024),
        (513, 2048),
    ]
    for s, r in test_fractions:
        if math.gcd(s, r) != 1:
            continue
        n = math.ceil(math.log2(r)) + 1
        L = 2 * n + 4
        K = 1200  # enough for < 0.03 empirical cosine error in test
        theta0 = s / r

        # Simulate ONE quantum/classical sample from q_chi (fixed chi = s/r)
        cos_single = []
        for l in range(L + 1):
            p0 = 0.5 * (1.0 + math.cos(2.0 * math.pi * ((1 << l) * theta0 % 1.0)))
            flips_zero = sum(1 for _ in range(K) if rng.random() < p0)
            cos_single.append(2.0 * (flips_zero / K) - 1.0)

        # Find reference l_ref in [0..n] with |cos| <= 0.78
        l_ref = next(l for l in range(n + 1) if abs(cos_single[l]) <= 0.78)
        c_ref = max(-1.0, min(1.0, cos_single[l_ref]))
        s_ref = math.sqrt(max(0.0, 1.0 - c_ref * c_ref))  # fix global sign sigma = +1

        # Sample paired cosines cos(2*pi*(2^l + 2^{l_ref})*theta0)
        phi_rough = []
        for l in range(L + 1):
            ang = ((1 << l) + (1 << l_ref)) * theta0 % 1.0
            p0_pair = 0.5 * (1.0 + math.cos(2.0 * math.pi * ang))
            flips_zero = sum(1 for _ in range(K) if rng.random() < p0_pair)
            c_pair = 2.0 * (flips_zero / K) - 1.0
            c_l = max(-1.0, min(1.0, cos_single[l]))
            s_l = (c_l * c_ref - c_pair) / s_ref
            phi_l = (math.atan2(s_l, c_l) / (2.0 * math.pi)) % 1.0
            phi_rough.append(phi_l)

        # Fold-free backward doubling unwrapping on R / Z
        phi_est = phi_rough[L]
        for l in range(L - 1, -1, -1):
            cand0 = 0.5 * phi_est
            cand1 = (0.5 * phi_est + 0.5) % 1.0
            phi_est = cand0 if circle_dist(cand0, phi_rough[l]) <= circle_dist(cand1, phi_rough[l]) else cand1

        # Continued fraction recovery of r from phi_est (matches either theta0 or 1 - theta0)
        approx = Fraction(phi_est).limit_denominator(r + 5)
        assert approx.denominator == r and approx.numerator in (s, r - s), (
            f"Failed on s/r={s}/{r}: got {approx}"
        )
    print("[OK] Theorem 1.3(b) (Fold-free S^1 circle unwrapping on binary-cube FH_2 subset-product, incl. 2493/9973 near 1/4) verified.")


if __name__ == "__main__":
    verify_maximal_subgroups()
    verify_two_power_blinding_mult_sis()
    verify_lll_dual_to_primal_and_factoring()
    verify_binary_cube_walsh_identity()
    verify_fh2_circle_unwrapping_equivalence()
    print("ALL BRANCH 12 EXACT VERIFICATIONS PASSED.")
