import itertools
import math
from fractions import Fraction

def test_opi_moments():
    # Test small prime p, evaluation points Y = [0, 1, ..., m-1], degree < n
    # Compare OPT = max_{deg Q < n} sum_{i=1}^m 1_{Q(y_i) in S_i}
    # with classical k-wise independent Rayleigh quotient bound.
    for p in [5, 7]:
        m = p
        Y = list(range(m))
        for n in range(2, m):
            # All polynomials of degree < n over F_p: p^n of them
            polys = list(itertools.product(range(p), repeat=n))
            evals = []
            for coeffs in polys:
                row = []
                for y in Y:
                    val = 0
                    ypow = 1
                    for c in coeffs:
                        val = (val + c * ypow) % p
                        ypow = (ypow * y) % p
                    row.append(val)
                evals.append(row)

            # Check k-wise independence of evals
            # Since Vandermonde on any n points is invertible, any n coordinates are uniform on F_p^n!
            # What is d_perp? Dual code C^perp has dim m - n and min distance d_perp = n + 1.
            print(f"=== p={p}, m={m}, n={n}, d_C={m-n+1}, d_perp={n+1} ===")

            # Test worst-case OPT over random or exhaustive subsets S_i of size r
            for r in [1, 2]:
                # Sample several configurations of S_1, ..., S_m of size r (plus adversarial ones like collinear / constant / quadratic)
                subsets_choices = list(itertools.combinations(range(p), r))
                configs = []
                # Constant subset
                configs.append([subsets_choices[0]] * m)
                # Degree-n polynomial graph (avoiding deg < n?)
                # E.g. y^n mod p NOT in S_i, or S_i = {y^n mod p}
                configs.append([tuple(((y**n + j) % p) for j in range(r)) for y in Y])
                # Quadratic / cubic shifts
                import random
                rng = random.Random(42 + p * 100 + n * 10 + r)
                for _ in range(200):
                    configs.append([rng.choice(subsets_choices) for _ in range(m)])

                min_opt = m + 1
                min_cfg = None
                for cfg in configs:
                    sets = [set(s) for s in cfg]
                    opt = max(sum(1 for i in range(m) if row[i] in sets[i]) for row in evals)
                    if opt < min_opt:
                        min_opt = opt
                        min_cfg = cfg

                mu = m * (r / p)
                sigma = math.sqrt((r / p) * (1 - r / p))
                # Let's also compute the exact maximum eigenvalue of Z restricted to multilinear polynomials
                # of degree <= ell in h_i(Q(y_i)) for ell = 0, 1, 2
                print(f"  r={r}: mean={mu:.4f}, min_OPT_found={min_opt}")
                for ell in range(0, (n // 2) + 1):
                    # Check Rayleigh quotient on worst config min_cfg
                    sets = [set(s) for s in min_cfg]
                    mu_1 = r / p
                    # h_i(v) = (1_{v in S_i} - mu_1) / sigma
                    H_vals = [[(1.0 - mu_1)/sigma if row[i] in sets[i] else (-mu_1)/sigma for i in range(m)] for row in evals]
                    Z_vals = [mu + sigma * sum(hrow) for hrow in H_vals]

                    # Build basis of elementary multilinear symmetric / all multilinear monomials of deg <= ell
                    basis_vecs = []
                    for d in range(ell + 1):
                        for comb in itertools.combinations(range(m), d):
                            vec = []
                            for hrow in H_vals:
                                prod = 1.0
                                for idx in comb:
                                    prod *= hrow[idx]
                                vec.append(prod)
                            basis_vecs.append(vec)
                    # Check Gram matrix G_{ab} = E_x[basis_a(x) basis_b(x)]
                    N = len(evals)
                    B = len(basis_vecs)
                    G = [[sum(basis_vecs[a][x] * basis_vecs[b][x] for x in range(N)) / N for b in range(B)] for a in range(B)]
                    # Check if G == I!
                    max_gram_err = max(abs(G[a][b] - (1.0 if a == b else 0.0)) for a in range(B) for b in range(B))
                    # Compute matrix M_{ab} = E_x[basis_a(x) * Z(x) * basis_b(x)]
                    # And compare to symmetric 1D subspace (k_d = 1/sqrt(comb(m, d)) sum_{|S|=d} prod_{i in S} h_i)
                    sym_vecs = []
                    for d in range(ell + 1):
                        norm = math.sqrt(math.comb(m, d))
                        vec = []
                        for hrow in H_vals:
                            # elementary symmetric poly of degree d in hrow
                            # compute via DP
                            dp = [1.0] + [0.0] * d
                            for val in hrow:
                                for k in range(d, 0, -1):
                                    dp[k] += dp[k - 1] * val
                            vec.append(dp[d] / norm)
                        sym_vecs.append(vec)
                    Sdim = ell + 1
                    G_sym = [[sum(sym_vecs[a][x] * sym_vecs[b][x] for x in range(N)) / N for b in range(Sdim)] for a in range(Sdim)]
                    M_sym = [[sum(sym_vecs[a][x] * Z_vals[x] * sym_vecs[b][x] for x in range(N)) / N for b in range(Sdim)] for a in range(Sdim)]
                    print(f"    ell={ell} (2*ell={2*ell}, n={n}): max|G - I|={max_gram_err:.2e}, M_sym={[ [round(v, 4) for v in r_] for r_ in M_sym ]}")

if __name__ == "__main__":
    test_opi_moments()
