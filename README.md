# cryptoslop

How much classical arithmetic does it take to factor a fresh RSA modulus or recover a discrete logarithm? How much of that work can be done before the target is known?

The studies give sharply different answers even for keys of similar size. For DSA-2048, they estimate that a calculation on one prime and subgroup can serve every subsequent public key using those parameters. For full-range Ed25519 and secp256k1 secrets, the project finds no workable precomputation speedup among the methods it examines. Some extension-field curves behave differently again.

## Without precomputation

Work begins when the target arrives. The figures are the project's **estimated arithmetic costs in full-adder bit operations**. “Core” counts the dominant relation collection and linear algebra charged to the first target. NIST's classical security strength is a separate reference scale. A dash means we found no NIST rating for that exact target in the guidance cited below.

| Target | Problem | Claimed arithmetic work | NIST strength | Study |
|---|---|---:|---:|---|
| RSA-2048 | Factor a fresh modulus | $2^{98.0 \pm 0.2}$ idealized; $2^{98.7 \pm 0.2}$ with yield penalty | 112 bits | [94][s94] |
| DSA-2048 | Discrete log in a 256-bit subgroup | $2^{99.37}$ core | 112 bits | [125][s125] |
| MODP-2048 | Prime-field discrete log, RFC 3526 group 14 | $2^{100.24}$ core | 112 bits | [125][s125] |
| BN254 | Pairing target-group discrete log | $2^{100.7}$ core | — | [125][s125] |
| MNT4-753 | Pairing target-group discrete log | $2^{113.0}$ core | — | [125][s125] |
| Ed25519 | Full-range elliptic-curve discrete log | $2^{143.19}$ | 128 bits | [113][s113] |
| secp256k1 | Full-range elliptic-curve discrete log | $2^{144.52}$ | 128 bits | [121][s121] |
| NIST P-256 | Full-range elliptic-curve discrete log | $2^{145.29}$ | 128 bits | [113][s113] |
| X9.62 c2pnb176w1 | Binary extension-field curve discrete log | $2^{81.46}$ | — | [124][s124] |

The NIST references are [SP 800-57 Part 1, Table 2](https://csrc.nist.gov/pubs/sp/800/57/pt1/r5/final) for RSA, [SP 800-131A Rev. 2, §5](https://nvlpubs.nist.gov/nistpubs/SpecialPublications/NIST.SP.800-131Ar2.pdf#page=19) for the 2048/256 finite-field parameters, [SP 800-56A Rev. 3, Table 25](https://nvlpubs.nist.gov/nistpubs/SpecialPublications/NIST.SP.800-56Ar3.pdf#page=144) for MODP, and [SP 800-186](https://nvlpubs.nist.gov/nistpubs/SpecialPublications/NIST.SP.800-186.pdf) for Edwards25519, P-256, and secp256k1 (Appendix H.2). Subtracting the two columns would require a common operation count and success criterion.

## With precomputation

Each row gives the setup and online costs reported **together for the same calculation**. For $k$ targets sharing the setup, total work is $T_{\rm setup}+kT_{\rm online}$. Study 104 reports the fixed-group pairs below. Study 125 later revised several one-shot core estimates in the first table.

| Target and reusable parameters | One-time arithmetic work | Subsequent arithmetic work | Study |
|---|---:|---:|---|
| DSA-2048, fixed prime and subgroup | $2^{99.7}$ | $2^{64.4}$ per log | [104][s104] |
| MODP-2048, fixed prime and group | $2^{100.5}$ | $2^{64.4}$ per log | [104][s104] |
| BN254, fixed pairing target group | $2^{101.1}$ | $2^{66.8}$ per log | [104][s104] |
| MNT4-753, fixed pairing target group | $2^{114.4}$ | $2^{64.0}$ per log | [104][s104] |
| GLS-256, fixed degree-four extension curve | $2^{102.0}$ | $2^{26.3}$ per log | [105][s105] |
| X9.62 c2pnb176w1, fixed curve | $2^{81.5}$ | $2^{27.07}$ per log | [124][s124] |
| CL-2048, fixed discriminant, 512-bit conductor parameter | $2^{89.0}$ | $2^{44.0}$ per log | [106][s106] |
| RSA-2048, fixed modulus and public exponent | $2^{98.5}$ to factor the modulus | $2^{22.8}$ per decryption | [111][s111] |

## Why the curve matters

**Ed25519 and secp256k1.** The studies examine algebraic transfers, collision searches, and recovery across multiple public keys. For a full-range secret, they report negligible improvement from the preprocessing methods examined. Knowing a narrow interval containing the secret changes the problem and can make preprocessing effective. [Curve transfers](./112-standard-ecc-cm-isogeny-and-cover-seals/OUTPUT.md) · [Full-range and interval analysis][s121]

**Extension-field curves.** On quartic GLS-256 the project uses a relation to a higher-genus curve over a smaller field. A table of rational-point logarithms can then be reused. The claimed $2^{26.3}$ online cost uses a full table of $2^{64}$ entries. A smaller-table variant gives $2^{81.1}$ online at the same setup exponent. The quartic GLS-256 parameters differ from GLS254. [Study 105][s105]

**Pairing curves.** The BN254 and MNT4-753 rows concern the finite-field target group of the pairing. The source groups have their own analyses. For example, study 89 reports obstructions to several proposed direct approaches to BN254's second source group. [Target groups][s125] · [BN254 source group](./89-bn254-g2-cm-kummer-and-covering-index-calculus/OUTPUT.md)

## What can be shared across RSA keys?

A fresh modulus, a batch of moduli, and many ciphertexts under a single key give three different arithmetic problems. The fixed-key row pays for the factorization once. A separate batch result claims about $2^{97.1}$ operations per RSA-2048 key at a batch size of at least $2^{34.5}$ moduli. For a single fresh modulus, work done before learning the modulus can depend only on public parameters such as its bit length. [Fixed-key analysis][s111] · [Batch analysis](./115-rsa-stage2-hardware-prefilters-sub120-bucket/OUTPUT.md)

## Beyond the concrete estimates

The project also investigates which steps of Shor-style period finding admit classical simulation. Some studies work backward from a proposed simulation to the collision-finding or factoring problem it would still have to solve. Earlier studies cover lattice problems, NTRU, and decoding. [Period finding](./19-1d-hsp-kronecker-and-cyclotomic-komlos/OUTPUT.md) · [Lattice crossover estimates](./34-l1-concrete-bit-security-crossover/OUTPUT.md) · [Research index](./CURRENT_STATUS.md)

## Separate Lean 4 formalization

The [Lean project](./formalization/ROADMAP.md) has 34 numbered build targets. Its [verification entry point](./formalization/33_VerifyAll.lean) groups statements by their dependencies. Lean's `#print axioms` shows which assumptions a theorem uses.

**Status of the DSA-2048 estimate.** Lean proves an arithmetic implication: given bounds on sieve work, linear algebra, and overhead, their modeled total is at most $2^{99.37}$. The [model declaration](./formalization/31_Physical_And_Sub120_Heuristics.lean) supplies those component bounds as assumptions. It contains no DSA instance or algorithm execution connecting the numbers to relation collection or a successful discrete-log computation. The concrete DSA estimate remains heuristic. [Arithmetic proof](./formalization/32_General_Sub120_And_Physical/PhysicalRealismAndSub120Floors.lean) · [Study 125, Theorem 1.1][s125]

The [v2 RSA audit](./formalization-v2/README.md) follows the arithmetic in studies 88 and 94 and identifies where the derivation relies on approximations.

## Reading the studies

Start with the [status index](./CURRENT_STATUS.md) for a scheme, then open its numbered study for the derivation and limitations. The [synthesis log](./SYNTHESIS.md) tracks revisions. The [working theorem base](./AXIOMS.md) and [heuristics inventory](./HEURISTICS_VS_PROVEN_LITERATURE.md) document the premises behind the claims.

[s94]: ./94-sublinear-spectral-sparse-fft-and-tree-sieving/OUTPUT.md
[s104]: ./104-twophase-breaking-stage1-ecm-online-dlp/OUTPUT.md
[s105]: ./105-twophase-extension-ecdlp-gls-edwards-and-pairing-g2/OUTPUT.md
[s106]: ./106-twophase-classgroup-vdf-and-cl2048-online/OUTPUT.md
[s111]: ./111-rsa-sub120-precompute-and-e65537-audit/OUTPUT.md
[s113]: ./113-standard-ecc-mersenne-and-asic-bitop-floors/OUTPUT.md
[s121]: ./121-ecc-joint-sub120-multikey-snowball-and-basins/OUTPUT.md
[s124]: ./124-deployed-composite-binary-ecc-oakley-x962-and-genus3-hecc/OUTPUT.md
[s125]: ./125-fermat-ntt-dedekind-psi-backport-dsa2048-and-fresh-pairings/OUTPUT.md
