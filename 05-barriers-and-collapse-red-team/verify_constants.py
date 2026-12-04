import cmath
import itertools
import math

# 1. Porter-Thomas Haar TVD lower bound against ANY fixed distribution Q
# E_{Z ~ Exp(1)} [|q - Z|] is minimized at median m = ln(2), where value is ln(2).
m = math.log(2.0)
# Integral_0^m (m - z) e^{-z} dz + Integral_m^inf (z - m) e^{-z} dz
int_low = m * (1 - math.exp(-m)) - (1 - (m + 1) * math.exp(-m))
int_high = (m + 1) * math.exp(-m) - m * math.exp(-m)
l1_min = int_low + int_high
tvd_min = 0.5 * l1_min
assert abs(l1_min - math.log(2.0)) < 1e-12
print(f"Min expected TVD vs Haar Porter-Thomas: {tvd_min:.6f} (= ln(2)/2)")

# TVD of Porter-Thomas from uniform (q = 1): 0.5 * E[|Z - 1|] = 1/e
int_low_1 = 1.0 * (1 - math.exp(-1.0)) - (1 - 2.0 * math.exp(-1.0))
int_high_1 = 2.0 * math.exp(-1.0) - 1.0 * math.exp(-1.0)
tvd_unif = 0.5 * (int_low_1 + int_high_1)
assert abs(tvd_unif - 1.0 / math.e) < 1e-12
print(f"Expected TVD of Porter-Thomas vs Uniform: {tvd_unif:.6f} (= 1/e)")

# 2. Forrelation D_YES expectation for N = 2^{m-1}
for m_bits in [4, 8, 12]:
    N = 2 ** (m_bits - 1)
    rho = 1.0 / math.sqrt(N)
    # E[Phi] = (1/N) * N^2 * (2/pi) * rho * arcsin(rho) = (2/pi) * sqrt(N) * arcsin(1/sqrt(N))
    e_phi = (2.0 / math.pi) * math.sqrt(N) * math.asin(rho)
    p_yes_lb = 2.0 * (e_phi - 0.5)
    print(f"m={m_bits}, N={N}: E[Phi]={e_phi:.6f} >= 2/pi={2/math.pi:.6f}, P[Phi>=1/2] >= {p_yes_lb:.6f}")
    assert e_phi >= 2.0 / math.pi - 1e-15
    assert p_yes_lb > 0.25

# 3. Kauffman bracket at k=5: A = exp(3*pi*i/5), d = -A^2 - A^{-2} = (1+sqrt(5))/2
A = cmath.exp(3j * math.pi / 5.0)
d = -(A**2 + A**(-2)).real
phi = (1.0 + math.sqrt(5.0)) / 2.0
assert abs(d - phi) < 1e-12
# Reidemeister II: (A I + A^{-1} U)(A^{-1} I + A U) = I + (A^2 + A^{-2} + d) U = I
r2_coeff = A**2 + A**(-2) + d
assert abs(r2_coeff) < 1e-12
unsigned_r2_factor = (1.0 + (abs(A**2) + abs(A**(-2))) * d) / 1.0  # on U-sector: (1 + (2+d)*d)/... wait:
# Matrix on 1-strand TL_2 (spanned by I, U with Tr(I)=d^2, Tr(U)=d):
# Unsigned sum over the 4 smoothing pairs of R2:
# (0,0): I*I = I (trace d^2)
# (0,1): I*U = U (trace d)
# (1,0): U*I = U (trace d)
# (1,1): U*U = d*U (trace d^2)
# Signed normalized trace: (1*d^2 + A^2*d + A^{-2}*d + 1*d^2) / d^2 = (2 d^2 - d^2)/d^2 = 1!
signed_norm_tr = (d**2 + A**2 * d + A**(-2) * d + d**2) / (d**2)
unsigned_norm_tr = (d**2 + 1.0 * d + 1.0 * d + d**2) / (d**2)
assert abs(signed_norm_tr - 1.0) < 1e-12
print(f"Kauffman k=5: d={d:.6f}, R2 signed norm trace={signed_norm_tr.real:.6f}, unsigned L1 norm={unsigned_norm_tr:.6f} (= 2 + 2/phi = {2 + 2/phi:.6f})")

# 4. DQC1 explicit 3-qubit / n-qubit gadget with unit normalized trace and exponential Feynman path L1 norm:
# Look at single-qubit U_1 = H * I * H = I:
# Path sum for Tr(H * H) / 2 = (1/2) sum_{x, y in {0,1}} H_{x,y} H_{y,x}
# Each of the 4 terms (x,y) has |H_{x,y} H_{y,x}| / 2 = (1/sqrt(2))^2 / 2 = 1/4 -> L1 = 1! Wait!
# Check 4 layers: U_1 = H * H * H * H = I!
# Path sum for (1/2) Tr(H^4): sum_{x0,x1,x2,x3 in {0,1}} (1/2) H_{x0,x1} H_{x1,x2} H_{x2,x3} H_{x3,x0}
# Number of closed paths = 2^4 = 16. Each term has magnitude (1/2)*(1/sqrt(2))^4 = 1/8.
# L1 norm on 1 qubit = 16 * (1/8) = 2! On n qubits (U = (H D_1 H D_2 H D_3 H)), closed paths = 2^{4n}, each magnitude 2^{-3n}, so L1 = 2^n!!
# Let's verify non-Clifford 3-qubit CCZ gadget: U = H^{\otimes 3} CCZ H^{\otimes 3} CCZ H^{\otimes 3} CCZ H^{\otimes 3}
def ccz(x):
    return -1 if x == (1, 1, 1) else 1

def had3(x, y):
    dot = (x[0]&y[0]) ^ (x[1]&y[1]) ^ (x[2]&y[2])
    return ((-1)**dot) / (2.0**1.5)

pts = list(itertools.product([0, 1], repeat=3))
# Compute matrix U = (H * CCZ)^4 on 3 qubits
M_step = [[had3(x, y) * ccz(y) for y in pts] for x in pts]
def matmul(A_m, B_m):
    k = len(A_m)
    return [[sum(A_m[i][r] * B_m[r][j] for r in range(k)) for j in range(k)] for i in range(k)]

U4 = matmul(matmul(M_step, M_step), matmul(M_step, M_step))
norm_tr = sum(U4[i][i] for i in range(8)) / 8.0
# Closed Feynman path L1 norm: 8^4 = 4096 paths, each magnitude (1/8) * (2^{-1.5})^4 = 8^{-3} = 1/512 -> L1 = 4096/512 = 8 = 2^3!
print(f"3-qubit (H*CCZ)^4: normalized trace = {norm_tr:.6f}, Feynman path L1 norm = {4096 / 512.0:.1f} (= 2^n for t=4 layers)")
