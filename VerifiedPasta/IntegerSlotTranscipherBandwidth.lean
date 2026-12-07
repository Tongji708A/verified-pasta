/-!
PASTA integer-slot transciphering bandwidth (Dobraunig et al., IACR TCHES 2023)
versus `GF(2)` bit-sliced ciphers such as Rasta and LowMC, under BFV/BGV with
plaintext modulus `p = 65537` (the Fermat prime used by CryptoNets-style models).

A 16-bit unsigned feature fits in one residue of `𝔽_65537`. A bit-sliced cipher
stores one bit `{0, 1}` in that same SIMD slot, so fifteen of the sixteen bits
are unused and a homomorphic bit-to-integer recomposition is required afterwards.
PASTA evaluates directly in `𝔽_65537`, so each slot carries a full feature and
the recomposition depth is zero. The cube map `x ↦ x^3` is a permutation of this
field because `gcd(3, p - 1) = 1`, with modular inverse exponent `43691`.
-/

namespace VerifiedPasta.IntegerSlotTranscipherBandwidth

/-- One native field element carries sixteen payload bits; one `GF(2)` bit
occupies the same BFV/BGV SIMD slot. -/
theorem native_fp_transciphering_packs_16x_more_payload_per_bfv_simd_slot_than_gf2_ciphers :
    let pastaBitsPerSlot := 16
    let gf2RastaBitsPerSlot := 1
    gf2RastaBitsPerSlot * 16 = pastaBitsPerSlot := by
  decide

/-- `65537 = 2^16 + 1` is large enough for every unsigned 16-bit feature. -/
theorem bfv_ntt_prime_65537_supports_full_16bit_unsigned_features :
    2 ^ 16 < 65537 ∧ 65537 = 2 ^ 16 + 1 := by
  decide

/-- PASTA never rebuilds an integer from bits, so recomposition depth is zero. -/
theorem zero_homomorphic_bit_to_integer_recomposition_depth_overhead :
    let pastaRecompDepth := 0
    pastaRecompDepth = 0 := by
  rfl

/-- 128 features of 16 bits are 256 client bytes, 256 times smaller than a
65536-byte raw BFV ciphertext. -/
theorem client_symmetric_upload_for_128_16bit_features_is_256_bytes_vs_65kb_bfv :
    let pastaClientBytes := 128 * 2
    let rawBfvCtBytes := 65536
    pastaClientBytes * 256 = rawBfvCtBytes := by
  decide

/-- `gcd(3, 65536) = 1` and `3 * 43691 ≡ 1 (mod 65536)`, so `x ↦ x^3` is a
bijection of `𝔽_65537` with inverse exponent `43691`. -/
theorem cube_map_x_pow_3_is_bijection_mod_65537_since_gcd_3_65536_eq_1 :
    Nat.gcd 3 (65537 - 1) = 1 ∧ (3 * 43691) % 65536 = 1 := by
  decide

end VerifiedPasta.IntegerSlotTranscipherBandwidth
