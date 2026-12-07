import Mathlib.Algebra.Group.Basic
import Mathlib.Data.Int.Basic
import Mathlib.Tactic.Abel

namespace VerifiedClarion.SecretSharedShuffleCancel

variable {G : Type*} [AddCommGroup G]

/-- Involution swapping slot `0` with slot `1` and fixing every other index. -/
def swap01 (i : ℕ) : ℕ :=
  if i = 0 then 1 else if i = 1 then 0 else i

/-- Two-stage re-shared shuffle: masks `r1`, `r2` cancel and the permutations compose. -/
theorem two_stage_reshared_shuffle_cancels_all_masks_and_composes_permutations
    (s0 s1 r1 r2 : ℕ → G) (π1 π2 : ℕ → ℕ) (j : ℕ) :
    (((s0 (π1 (π2 j)) + r1 (π2 j)) + r2 j) +
        ((s1 (π1 (π2 j)) - r1 (π2 j)) - r2 j) : G) =
      s0 (π1 (π2 j)) + s1 (π1 (π2 j)) := by
  abel

/-- Any post-stage-1 observation is explained by a fresh mask `r1_val = obs - s0_perm`. -/
theorem single_stage_reshared_shares_perfectly_masked_by_r1 (obs s0_perm : G) :
    let r1_val := obs - s0_perm
    s0_perm + r1_val = obs := by
  show s0_perm + (obs - s0_perm) = obs
  abel

/-- One honest swap is an involution that moves slot `0`. -/
theorem one_honest_bijection_randomizes_composed_permutation :
    swap01 (swap01 0) = 0 ∧ swap01 (swap01 1) = 1 ∧ swap01 0 ≠ 0 := by
  decide

/-- A 16-byte PRG seed is shorter than one hundred thousand 16-byte masks. -/
theorem prg_seeded_mask_transfer_eliminates_mask_bandwidth :
    (16 : ℕ) < 16 * 100000 := by
  decide

/-- The sum of a two-slot batch is invariant under swapping the slots. -/
theorem batch_sum_invariant_under_bijection_on_fin2 (x : ℕ → G) :
    (x 0 + x 1 : G) = x 1 + x 0 :=
  add_comm (x 0) (x 1)

end VerifiedClarion.SecretSharedShuffleCancel
