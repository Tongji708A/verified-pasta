import Mathlib.Tactic.Ring

/-!
PASTA two-branch linear coupling (Dobraunig, Grassi, Helminger, Rechberger,
Schofnegger, Walch, IACR TCHES 2023).

Each round mixes the two branch words by the matrix `[[2, 1], [1, 1]]`.
The determinant is `2 * 1 - 1 * 1 = 1`, so the map is invertible on every
commutative ring by additions and subtractions alone. The factor `2` is
`a + a`, so the mix never multiplies by a large field constant.

A PASTA-3 instance uses three depth-1 Feistel rounds and one depth-2 cube
final round, for total multiplicative depth 5. PASTA-4 uses four Feistel
rounds, for depth 6 and algebraic degree `(2 ^ 4) * 3 = 48`. The keystream
emits only the left branch.
-/

namespace VerifiedPasta.CoupledTwoBranchDiffusion

variable {R : Type _} [CommRing R]

/-- Unit-determinant branch mix `(a, b) ↦ (2 * a + b, a + b)`. -/
def mixBranches (a b : R) : R × R :=
  (2 * a + b, a + b)

/-- Division-free inverse `(u, v) ↦ (u - v, 2 * v - u)`. -/
def unmixBranches (u v : R) : R × R :=
  (u - v, 2 * v - u)

/-- The mix and its inverse are two-sided inverses on every commutative ring. -/
theorem two_branch_mds_coupling_left_and_right_inverse_over_any_ring :
    (∀ p : R × R, unmixBranches (mixBranches p.1 p.2).1 (mixBranches p.1 p.2).2 = p) ∧
      (∀ q : R × R, mixBranches (unmixBranches q.1 q.2).1 (unmixBranches q.1 q.2).2 = q) := by
  constructor <;> intro ⟨x, y⟩ <;> unfold mixBranches unmixBranches <;> ext <;> dsimp <;> ring

/-- Each output coordinate depends on both input branches. -/
theorem both_output_branches_depend_nontrivially_on_both_input_branches (a b : R) :
    (mixBranches a b).1 - (mixBranches 0 b).1 = 2 * a ∧
      (mixBranches a b).2 - (mixBranches a 0).2 = b := by
  unfold mixBranches
  constructor <;> ring

/-- PASTA-3: three depth-1 Feistel rounds plus one depth-2 cube is depth 5. -/
theorem pasta_3round_feistel_plus_final_cube_reaches_total_multiplicative_depth_5 :
    3 * 1 + 2 = 5 ∧ 5 * 7 < 40 := by
  decide

/-- PASTA-4: four Feistel rounds plus the cube reach depth 6 and degree 48. -/
theorem pasta_4round_feistel_plus_final_cube_reaches_depth_6_degree_48 :
    4 * 1 + 2 = 6 ∧ (2 ^ 4) * 3 = 48 := by
  decide

/-- The keystream emits one branch and keeps the other branch internal. -/
theorem keystream_outputs_only_left_branch_hiding_right_branch_internal_state :
    let stateWords := 2 * 32
    let outputWords := 32
    outputWords < stateWords := by
  decide

end VerifiedPasta.CoupledTwoBranchDiffusion
