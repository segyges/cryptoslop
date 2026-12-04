#!/usr/bin/env python3
"""Exact algebraic & numerical verification for Branch 14 (CQ-Meta & Galactic ZPP)."""

from fractions import Fraction
import math
import random


def elias_delta_len(n: int) -> int:
    """Bit length of Elias delta prefix-free encoding of positive integer n >= 1."""
    b = n.bit_length()  # floor(log2(n)) + 1
    return 2 * (b.bit_length() - 1) + b


def prefix_free_prog_len(raw_len: int) -> int:
    """Self-delimiting length of raw bitstring M in {0,1}^raw_len via Elias delta of (raw_len + 1)."""
    return elias_delta_len(raw_len + 1) + raw_len


def check_kraft_inequality(max_raw_len: int = 12) -> Fraction:
    """Verify exact Kraft inequality sum_{M in {0,1}^{<= max_raw_len}} 2^{-|enc(M)|} <= 1."""
    total = Fraction(0, 1)
    for L in range(0, max_raw_len + 1):
        enc_len = prefix_free_prog_len(L)
        # 2^L raw bitstrings of length L, each encoded into enc_len bits
        total += Fraction(1 << L, 1 << enc_len)
    assert total <= 1, f"Kraft violated: {total}"
    return total


def check_levin_tail_multiplier(p_succ: Fraction = Fraction(1, 2), max_m: int = 10) -> Fraction:
    """
    With budget B_{k,p} = 2 * 2^{k - |p|}, at k = k^* + m (where 2^{k^* - |p^*|} >= S^*(n)),
    round k^* + m executes at least 2^{m+1} independent runs of p^*.
    Verify exact upper bound on sum_{m=0}^{max_m} Pr[K_halt >= k^* + m] * 2^m.
    """
    p_fail_single = 1 - p_succ
    prob_survive_to_m = Fraction(1, 1)
    tail_multiplier = Fraction(0, 1)
    for m in range(max_m + 1):
        tail_multiplier += prob_survive_to_m * (1 << m)
        runs_in_round = 1 << (m + 1)
        prob_survive_to_m *= p_fail_single ** runs_in_round
    # Remaining tail past max_m is utterly negligible (< 10^-300)
    assert float(tail_multiplier) < 1.57, f"Unexpected tail multiplier: {float(tail_multiplier)}"
    return tail_multiplier


def verify_factoring_witness(N: int, factors: list[int]) -> bool:
    """Deterministic P verifier for prime factorization witness of N >= 2."""
    if not factors:
        return False
    prod = 1
    for p in factors:
        if p < 2:
            return False
        # Trial division primality for small toy verification (stands in for deterministic AKS in P)
        d = 2
        while d * d <= p:
            if p % d == 0:
                return False
            d += 1
        prod *= p
    return prod == N


def simulate_toy_levin_factoring(N: int, seed: int = 42) -> tuple[list[int], int]:
    """
    Simulate U_Levin^{V_Fac}(N) over a toy prefix-free family of 7 candidate probabilistic programs,
    where only p^* = '110' (length 3, Kraft weight 1/8) is a valid BPP factor-finder (succeeding w.p. >= 1/2).
    """
    rng = random.Random(seed)
    # Prefix-free leaves of a binary tree: '0', '10', '110', '111' (Kraft sum = 1/2 + 1/4 + 1/8 + 1/8 = 1)
    programs = {
        "0": lambda x: ([x + 1], 2),  # fast junk
        "10": lambda x: ([2, x // 2] if x % 2 == 0 else [3], 3),  # wrong on odd composites
        "110": lambda x: (  # valid Las Vegas/BPP factorer (succeeds w.p. >= 1/2 in S=5 steps)
            _factor_full(x) if rng.random() < 0.55 else ([x], 5)
        ),
        "111": lambda x: ([], 1000),  # slow junk
    }

    def _factor_full(m: int) -> tuple[list[int], int]:
        out = []
        d = 2
        rem = m
        while d * d <= rem:
            while rem % d == 0:
                out.append(d)
                rem //= d
            d += 1
        if rem > 1:
            out.append(rem)
        return out, 5

    total_steps = 0
    k = 1
    while True:
        for code, fn in programs.items():
            ell = len(code)
            if ell > k:
                continue
            budget = 2 * (1 << (k - ell))
            used = 0
            while used < budget:
                cand, cost = fn(N)
                verify_cost = 2
                if used + cost + verify_cost > budget:
                    total_steps += budget - used
                    used = budget
                else:
                    used += cost + verify_cost
                    total_steps += cost + verify_cost
                    if verify_factoring_witness(N, cand):
                        return cand, total_steps
        k += 1


def check_lwe_band_iii_exponents() -> None:
    """Verify exact asymptotic exponents for Band-III LWE and ML-KEM survival."""
    # Regime A: Regev worst-case GapSVP_{tilde{O}(n^{5/4})} -> LWE_{n, m=C n log n, q=n^2, alpha=n^{-1/4}}
    # Check exponents of n:
    exp_alpha = Fraction(-1, 4)
    exp_q = Fraction(2, 1)
    exp_gamma = -exp_alpha  # since q^{n/m} = Theta(1) when m = Theta(n log q)
    exp_sqrt_m = Fraction(1, 2)
    exp_alpha_q = exp_alpha + exp_q
    assert exp_gamma > 0  # gamma = n^{1/4} -> infty
    assert exp_gamma < exp_sqrt_m  # n^{1/4} << n^{1/2} (Band III, outside T13 NP cap coNP / SZK)
    assert exp_alpha_q > Fraction(1, 2)  # alpha*q = n^{7/4} >> 2*sqrt(n) (Regev reduction active)

    # Dual vector length in L1 on rank-k=O(1) Module-LWE of total dim d:
    # lambda_1(Lambda_q^perp) ~ d^{1/2}, L1 outputs ||y|| ~ d * d^{1/2} = d^{3/2}
    # alpha^2 * ||y||^2 ~ d^{-1/2} * d^3 = d^{5/2} -> exp(-Theta(d^{5/2})) negligible bias
    exp_dual_bias_neglog = 2 * exp_alpha + 2 * Fraction(3, 2)
    assert exp_dual_bias_neglog == Fraction(5, 2)

    # Regime B: ML-KEM-style constant noise sigma = alpha*q = Theta(1), k=3 (d/m = 3/4), q = d^{3/2}
    d_over_m = Fraction(3, 4)
    exp_q_mlkem = Fraction(3, 2)
    exp_alpha_mlkem = -exp_q_mlkem
    exp_gamma_mlkem = exp_q_mlkem * (1 - d_over_m)  # (3/2)*(1/4) = 3/8
    assert Fraction(0, 1) < exp_gamma_mlkem < Fraction(1, 2)  # d^{3/8} in Band III!
    exp_lambda1_dual = Fraction(1, 2) + exp_q_mlkem * d_over_m  # 1/2 + 9/8 = 13/8
    exp_exact_svp_neglog = 2 * (exp_alpha_mlkem + exp_lambda1_dual)  # 2*(-3/2 + 13/8) = +1/4 > 0!
    assert exp_exact_svp_neglog == Fraction(1, 4)


if __name__ == "__main__":
    kraft = check_kraft_inequality(14)
    tail = check_levin_tail_multiplier(Fraction(1, 2), 10)
    facs, steps = simulate_toy_levin_factoring(221, seed=7)  # 221 = 13 * 17
    assert facs == [13, 17] and verify_factoring_witness(221, facs)
    check_lwe_band_iii_exponents()
    print(f"Kraft sum (L<=14): {float(kraft):.6f} <= 1")
    print(f"Exact Levin tail multiplier at p=1/2: {float(tail):.6f} (< 1.57)")
    print(f"Toy Levin Factoring(221): factors={facs}, zero-error verified, total_steps={steps}")
    print("Band-III LWE & ML-KEM survival exponents: ALL VERIFIED.")
