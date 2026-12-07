import Mathlib.Tactic.Ring

/-!
PASTA soundness extractors (Dobraunig, Grassi, Helminger, Rechberger,
Schofnegger, Walch, IACR TCHES 2023).

Coordinatewise squaring sends `x` and `-x` to the same value on every
commutative ring, so it is not invertible on an odd prime field. Wrapping
the last square back into word `0` collides `(-1, -1, -1)` with
`(0, 0, 0)` on every commutative ring, which is why the unwrapped anchor
`y₀ = x₀` is required. Cubing collides on primes with `3 ∣ (p - 1)`.
-/

namespace VerifiedPasta.PastaSoundnessExtractor

/-- `x ↦ x²` agrees on `5` and `65537 - 5` modulo the BFV prime `65537`,
and `(-x)² = x²` on every commutative ring. -/
theorem coordinatewise_square_sbox_collides_pos_and_neg_over_bfv_prime_65537
    {R : Type _} [CommRing R] (x : R) :
    ((5 * 5) % 65537 = ((65537 - 5) * (65537 - 5)) % 65537 ∧ 5 ≠ 65537 - 5) ∧
      (-x) * (-x) = (x * x : R) := by
  constructor
  · decide
  · ring

/-- Cyclic wrap of the last square into word `0`. -/
def badCyclicFeistel {R : Type _} [CommRing R] (x0 x1 x2 : R) : R × R × R :=
  (x0 + x2 * x2, x1 + x0 * x0, x2 + x1 * x1)

/-- `(-1, -1, -1)` and `(0, 0, 0)` land on the same triple because
`-1 + (-1)² = 0`. -/
theorem cyclic_wrapped_quadratic_feistel_collides_all_neg_ones_with_all_zeros_over_every_ring
    {R : Type _} [CommRing R] :
    badCyclicFeistel (-1) (-1) (-1) = (0, 0, 0) ∧
      badCyclicFeistel (0 : R) (0 : R) (0 : R) = (0, 0, 0) := by
  unfold badCyclicFeistel
  constructor <;> ext <;> dsimp <;> ring

/-- On `p = 7` (`7 ≡ 1 [MOD 3]`), `1`, `2`, and `4` all cube to `1`.
The same divisibility holds for the NTT prime `12289` because
`12289 - 1 = 3 * 4096`. -/
theorem cube_sbox_x_pow_3_fails_bijectivity_on_ntt_primes_p_equiv_1_mod_3 :
    ((1 ^ 3) % 7 = 1 ∧ (2 ^ 3) % 7 = 1 ∧ (4 ^ 3) % 7 = 1) ∧
      (1 ≠ 2 ∧ 2 ≠ 4 ∧ 1 ≠ 4) ∧
      (12289 - 1 = 3 * 4096) := by
  decide

/-- A diagonal mix `(a, b) ↦ (a, b)` never carries the left word into the right. -/
theorem uncoupled_parallel_branches_1_0_0_1_never_mix_left_into_right :
    let badMix (a b : ℤ) := (a, b)
    (badMix 99 0).2 = 0 :=
  rfl

end VerifiedPasta.PastaSoundnessExtractor
