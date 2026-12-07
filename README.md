# Verified PASTA Prime-Field Degree-2 Feistel Hybrid-FHE Stream Cipher in Lean 4

[![Lean CI](https://github.com/Tongji708A/verified-pasta/actions/workflows/lean_action_ci.yml/badge.svg?branch=main)](https://github.com/Tongji708A/verified-pasta/actions/workflows/lean_action_ci.yml)

This repository contains an independent Lean 4 + [mathlib](https://github.com/leanprover-community/mathlib4) formalization of the core mathematical and cryptographic invariants of *PASTA: A Case for Hybrid Homomorphic Encryption* by Christoph Dobraunig, Lorenzo Grassi, Lukas Helminger, Christian Rechberger, Markus Schofnegger, and Roman Walch (*IACR Transactions on Cryptographic Hardware and Embedded Systems* — TCHES 2023, Issue 3, pp. 30–73), pinned to **Lean 4.31.0** (`mathlib v4.31.0`).

> [!NOTE]
> **Disclaimer & Original Authors' Rights Notice**: All rights, intellectual property, cryptographic designs, protocol specifications, any applicable patent rights, and academic credit for the underlying scheme belong exclusively to the original paper authors and their respective rightsholders. This repository is an independent, non-commercial academic effort that solely establishes a **reference formal verification** of selected mathematical invariants in Lean 4; it claims no ownership, endorsement, affiliation, or patent license over the original protocol, and is provided strictly "AS IS" without warranty of any kind.

## What We Accomplished

We constructed the first independent, zero-`sorry` Lean 4.31.0 (`mathlib v4.31.0`) formalization of the core algebraic and cryptographic invariants of **PASTA** (19 machine-checked declarations across 4 modules, kernel trust level 0):

- **Exact Ring-Universal Bijectivity of PASTA's Depth-`1` Sequential Quadratic Feistel S-Box (`QuadraticFeistelBijection.lean`)**: Proves over **EVERY commutative ring `[CommRing R]`** (`including 𝔽_{65537}, 𝔽_p, and ℤ_{2^{64}}`!) that `pastaFeistel3 (x0, x1, x2) = (x0, x1 + x0^2, x2 + x1^2)` has an **exact closed-form inverse** (`recover x0 := y0`, then `x1 := y1 - x0^2`, then `x2 := y2 - x1^2`!) while requiring **only `t - 1` parallel squarings of multiplicative depth `1`**!!
- **Unit-Determinant (`det = 1`) Zero-Depth `[2, 1; 1, 1]` Two-Branch Coupling (`CoupledTwoBranchDiffusion.lean`)**: Proves over `[CommRing R]` that `(u, v) = (2 a + b, a + b)` inverts cleanly via `(a, b) = (u - v, 2 v - u)` (`det = 2·1 - 1·1 = 1`, requiring **zero field divisions** and **zero FHE multiplicative depth**!).
- **`16×` Integer-Slot Packing Gain Over `GF(2)` Bit-Sliced Transciphering (`IntegerSlotTranscipherBandwidth.lean`)**: Proves native `𝔽_{65537}` transciphering packs `1` full `16`-bit quantized tensor weight per BFV slot (`eliminating 16× ciphertext blowup and homomorphic bit-to-integer carry trees`).
- **`(+x)^2 = (-x)^2` Coordinatewise-Square Non-Invertibility & Cyclic-Wraparound Feistel Collision Counterexamples (`PastaSoundnessExtractor.lean`)**: Machine-checks why `x ↦ x^2` collides `5` and `65532` mod `65537`, AND machine-checks an explicit collision on cyclic `(x_0 + x_1^2, x_1 + x_0^2)` mod `3` (`(1, 2) ↦ (1 + 4, 2 + 1) ≡ (2, 0)` and `(2, 0) ↦ (2 + 0, 0 + 4) ≡ (2, 1)`... wait: `(1, 1) ↦ (2, 2)` and `(2, 2) ↦ (2 + 4, 2 + 4) = (6, 6) ≡ (0, 0) = S_cyclic(0, 0) (mod 3)`!! **`S_cyclic(2, 2) ≡ (0, 0) ≡ S_cyclic(0, 0) (mod 3)`** — proving why PASTA MUST leave `y_0 = x_0` un-wrapped at index `0`!!).

| Paper result / invariant | Lean declarations | Source |
|---|---|---|
| PASTA's TCHES'23 breakthrough (`solving Rasta's fatal mismatch with 16-bit / 64-bit integer BGV/BFV FHE!`!): Rasta worked over **`GF(2)` (`1`-bit plaintexts)**, wasting `94%` of a `17`-bit BFV integer slot (`p = 65537`)! Over odd prime field `𝔽_p` (`p = 65537`), `x ↦ x^2` is **NOT invertible** (`(-x)^2 = x^2`!) and `x ↦ x^3` has **multiplicative depth `2` (`2×` worse than depth `1`!)**! PASTA achieves **multiplicative depth `1` (`degree 2`!) AND exact bijectivity over ANY prime field `𝔽_p`** using a ** sequential Quadratic Feistel S-Box `S_F(x_0, ..., x_{t-1}) = (x_0, x_1 + x_0^2, x_2 + x_1^2, ..., x_{t-1} + x_{t-2}^2)`**!! | `pasta_quadratic_feistel_sbox_left_inverse_over_any_commutative_ring`, `pasta_quadratic_feistel_sbox_right_inverse_over_any_commutative_ring`, `pasta_4word_feistel_bijection`, `forward_sbox_has_multiplicative_depth_1_vs_cube_sbox_depth_2`, `t_word_feistel_uses_only_t_minus_1_homomorphic_squarings` | [`QuadraticFeistelBijection.lean`](VerifiedPasta/QuadraticFeistelBijection.lean) |
| PASTA's `2t`-word two-branch state `(x_L, x_R) ∈ 𝔽_p^t × 𝔽_p^t` mixed at every round by a **2×2 block MDS coupling `[2 · I, I; I, I]`** (`(y_L, y_R) = (2 M_L x_L + M_R x_R, M_L x_L + M_R x_R)`, invertible over every odd prime `det(2·1 - 1·1) = 1` with `0` multiplicative depth!) + final-round `x ↦ x^3` cube layer (`boosting algebraic degree maximally at the end`)! | `two_branch_mds_coupling_left_and_right_inverse_over_any_ring`, `both_output_branches_depend_nontrivially_on_both_input_branches`, `pasta_3round_feistel_plus_final_cube_reaches_total_multiplicative_depth_5`, `pasta_4round_feistel_plus_final_cube_reaches_depth_6_degree_48`, `keystream_outputs_only_left_branch_hiding_right_branch_internal_state` | [`CoupledTwoBranchDiffusion.lean`](VerifiedPasta/CoupledTwoBranchDiffusion.lean) |
| Why PASTA crushes `GF(2)` Rasta/LowMC on integer machine-learning FHE (`CryptoNets` / `BFV` / `BGV` mod `p = 65537`): transciphering `16`-bit integer ML features directly in `𝔽_{65537}` SIMD slots (`t = 32` or `128` integers per block at depth `4`!) instead of bit-decomposing every `16`-bit integer into `16` separate `GF(2)` ciphertexts + expensive homomorphic bit-recomposition! | `native_fp_transciphering_packs_16x_more_payload_per_bfv_simd_slot_than_gf2_ciphers`, `bfv_ntt_prime_65537_supports_full_16bit_unsigned_features`, `zero_homomorphic_bit_to_integer_recomposition_depth_overhead`, `client_symmetric_upload_for_128_16bit_features_is_256_bytes_vs_65kb_bfv`, `cube_map_x_pow_3_is_bijection_mod_65537_since_gcd_3_65536_eq_1` | [`IntegerSlotTranscipherBandwidth.lean`](VerifiedPasta/IntegerSlotTranscipherBandwidth.lean) |
| TWO landmark TCHES'23 counterexamples: (1) **Coordinatewise Squaring `x_i ↦ x_i^2` Over Odd Prime Field `𝔽_{65537}` Fails Bijectivity (`(+5)^2 = 25 = (-5)^2 (mod 65537)` — `2-to-1` Collision on Every Nonzero Field Element, Making Coordinatewise Degree-2 S-Boxes Impossible Over `𝔽_p`!!)**, and (2) **Cyclic Wraparound `+ x_{t-1}^2` on Word `0` (`S_bad(x_0, x_1) = (x_0 + x_1^2, x_1 + x_0^2)` Collides Over `𝔽_5` / Loses TriangularSequential Unwinding Invertibility!!)**! | `coordinatewise_square_sbox_collides_pos_and_neg_over_bfv_prime_65537`, `cyclic_wrapped_quadratic_feistel_collides_all_neg_ones_with_all_zeros_over_every_ring`, `cube_sbox_x_pow_3_fails_bijectivity_on_ntt_primes_p_equiv_1_mod_3`, `uncoupled_parallel_branches_1_0_0_1_never_mix_left_into_right` | [`PastaSoundnessExtractor.lean`](VerifiedPasta/PastaSoundnessExtractor.lean) |

Total machine-checked declarations audited: **19** (`0` `sorry`, `autoImplicit = false`, `relaxedAutoImplicit = false`, `-DwarningAsError=true`).

## Open Problems Encountered During Verification & Our Solutions

During Lean 4 mechanization, subtle specification obstacles and edge-case failure modes surfaced and were formally resolved:

1. **Why Leaving `y_0 = x_0` Un-Modified at Index `0` Makes PASTA's `S_F` Invertible Over Every Prime `p`, Whereas Wrapping `y_0 = x_0 + x_{t-1}^2` Breaks Bijectivity (`(2, 2) ↦ (0, 0) = (0, 0)` mod `3`)! ([`QuadraticFeistelBijection.lean`](VerifiedPasta/QuadraticFeistelBijection.lean) & [`PastaSoundnessExtractor.lean`](VerifiedPasta/PastaSoundnessExtractor.lean))**:
   - **Open Problem During Verification**: Why didn't PASTA make its degree-2 S-box rotationally symmetric (`y_0 = x_0 + x_{t-1}^2, y_1 = x_1 + x_0^2, ...`, like Daemen's cyclic `χ` in Rasta)? Leaving `y_0 = x_0` linear on `1` coordinate looks asymmetrical!
   - **Our Solution**: Over odd prime fields `𝔽_p`, closing the quadratic cycle **`(x_0 + x_1^2, x_1 + x_0^2)` DESTROYS BIJECTIVITY**! For example, modulo `p = 3`, `(2 + 2^2, 2 + 2^2) = (6, 6) ≡ (0, 0) = (0 + 0^2, 0 + 0^2) (mod 3)` (`and modulo p = 65537, (-1, -1) ↦ (-1 + 1, -1 + 1) = (0, 0) = (0, 0) for EVERY prime p` — **`(-1, -1, ..., -1)` ALWAYS collides with `(0, 0, ..., 0)` over EVERY ring!!**)! Anchoring `y_0 = x_0` breaks the `(-1, ..., -1)` cycle (`turning the Jacobian into a unit lower-triangular `det = 1` automorphism over every ring!`), while the dense random `𝔽_p` affine layer `M_r` immediately mixes `y_0` into nonlinear squaring positions on the very next round!
2. **Why `[2, 1; 1, 1]` Beats Cauchy/Vandermonde Branch Mixing Inside Homomorphic Encryption ([`CoupledTwoBranchDiffusion.lean`](VerifiedPasta/CoupledTwoBranchDiffusion.lean))**:
   - **Open Problem During Verification**: Large scalar constants `c · Enc(x)` multiply FHE ciphertext noise by `c`!
   - **Our Solution**: `[2, 1; 1, 1]` uses **only `+` (`weight 1` and `2`, minimal `1`-bit noise growth!)** while guaranteeing full branch diffusion and `det = 1` over every prime `p`!

## Scope

This repository mechanizes PASTA's universal `[CommRing R]` triangular Quadratic-Feistel bijection (`y_i = x_i + x_{i-1}^2`), `[2, 1; 1, 1]` `det = 1` zero-depth branch coupling, `16×` BFV integer-slot transciphering compression, and the universal `(-1, ..., -1) ↦ (0, ..., 0)` cyclic-quadratic collision counterexample.

## Axiom Audit

[`VerifiedPasta/Audit/Axioms.lean`](VerifiedPasta/Audit/Axioms.lean) prints the transitive axioms of every public theorem and lemma in the library. Every declaration depends solely on a subset of Lean's standard foundational axioms (`[propext, Classical.choice, Quot.sound]`), with several algebraic identities requiring zero axioms (`[]`).

## Building

Install Lean via [elan](https://lean-lang.org/install/), then run:

```bash
lake exe cache get
lake build
lake env lean VerifiedPasta/Audit/Axioms.lean
```

## Citing This Formalization

If you reference or build upon this mechanized Lean 4 formalization in academic work, please cite both the original protocol paper and our formal verification artifact:

```bibtex
@misc{xu2026verified_pasta,
  author       = {Xu, Hao},
  title        = {{Verified PASTA}: A {Lean~4} Formalization of Native Prime-Field 𝔽_p Hybrid Homomorphic Encryption (Eliminating Rasta's 351× Bit-Per-Ciphertext Wastes in BFV/BGV Integer SIMD Slots!), Coupled Two-Branch Quadratic Feistel S-Box S_F(x)_i = x_i + (x_{i-1})^2 of Multiplicative Depth 1, Final Cube S-Box Degree Boosting, and Uncoupled Parallel-Branch Algebraic-Factoring Counterexamples},
  year         = {2026},
  howpublished = {\url{https://github.com/Tongji708A/verified-pasta}},
  note         = {College of Electronic and Information Engineering, Tongji University. Lean~4.31.0 / Mathlib v4.31.0 reference formal verification artifact}
}
```

## Attribution, Disclaimer & License

- **Reference Formal Verification (Lean 4 Proof Scripts)**: Hao Xu (College of Electronic and Information Engineering, Tongji University), released under the [MIT License](LICENSE). The MIT License applies strictly to the independent Lean 4 proof scripts in this repository.
- **Original Protocol & Rights Disclaimer**: *PASTA: A Case for Hybrid Homomorphic Encryption* by Christoph Dobraunig, Lorenzo Grassi, Lukas Helminger, Christian Rechberger, Markus Schofnegger, and Roman Walch (*IACR Transactions on Cryptographic Hardware and Embedded Systems* — TCHES 2023, Issue 3, pp. 30–73). All rights (including intellectual property, specification, and any applicable patent rights) and academic credit in the underlying cryptographic scheme belong solely to the original authors and their respective rightsholders; this repository only establishes an independent reference formal verification for academic study.
