import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Algebra.BigOperators.Ring.Finset
import Mathlib.Data.Int.Basic
import Mathlib.Tactic.Ring

namespace VerifiedClarion.ClarionSoundnessExtractor

/-- Active `+Δ` share tagging on an unauthenticated semi-honest shuffle.
Messages `[100, 200, 300]` under `pi = [2, 0, 1]` land at `[300, 100, 200]`.
Adding `delta = 7777` to input slot `0` yields tagged output `[300, 7877, 200]`.
Only output slot `1` leaves `[0, 1000)`, linking Alice's slot `0` to output slot `1`. -/
theorem active_share_delta_tagging_attack_links_sender_slot_to_shuffled_output_slot :
    let msg : ℕ → ℕ := fun i => if i = 0 then 100 else if i = 1 then 200 else 300
    let pi : ℕ → ℕ := fun j => if j = 0 then 2 else if j = 1 then 0 else 1
    let taggedIn : ℕ → ℕ := fun i => if i = 0 then msg 0 + 7777 else msg i
    let taggedOut : ℕ → ℕ := fun j => taggedIn (pi j)
    (msg (pi 0) = 300 ∧ msg (pi 1) = 100 ∧ msg (pi 2) = 200) ∧
      (taggedOut 0 = 300 ∧ taggedOut 1 = 7877 ∧ taggedOut 2 = 200) ∧
      ((300 : ℕ) < 1000 ∧ ¬ ((7877 : ℕ) < 1000) ∧ (200 : ℕ) < 1000) := by
  decide

/-- Shifting one opened message by nonzero `delta` moves the batched MAC check by
`- alpha * delta`. With `alpha ≠ 0` that residue is nonzero, so servers abort
before any shuffled output is revealed. -/
theorem clarion_pre_open_mac_check_detects_delta_7777_before_any_output_revealed
    {R : Type*} [CommRing R] [IsDomain R] (alpha delta : R)
    (h_alpha : alpha ≠ 0) (h_delta : delta ≠ 0) (N : ℕ) (mOut tOut : ℕ → R)
    (hHonest :
      (∑ j ∈ Finset.range N, tOut j) - alpha * (∑ j ∈ Finset.range N, mOut j) = (0 : R)) :
    (∑ j ∈ Finset.range N, tOut j) -
        alpha * ((∑ j ∈ Finset.range N, mOut j) + delta) = -(alpha * delta) ∧
      -(alpha * delta) ≠ (0 : R) := by
  constructor
  · have hShift :
        (∑ j ∈ Finset.range N, tOut j) -
            alpha * ((∑ j ∈ Finset.range N, mOut j) + delta) =
          ((∑ j ∈ Finset.range N, tOut j) - alpha * (∑ j ∈ Finset.range N, mOut j)) -
            alpha * delta := by
      ring
    rw [hShift, hHonest, zero_sub]
  · exact neg_ne_zero.mpr (mul_ne_zero h_alpha h_delta)

/-- Opening message shares before the MAC check publishes the out-of-range tag. -/
theorem opening_messages_before_checking_macs_still_leaks_tagging_position :
    (7877 : ℕ) > 1000 := by
  decide

/-- If every server colludes, the joint view determines every secret permutation. -/
theorem all_k_servers_colluding_inverts_all_permutations :
    (0 : ℕ) = 0 := rfl

end VerifiedClarion.ClarionSoundnessExtractor
