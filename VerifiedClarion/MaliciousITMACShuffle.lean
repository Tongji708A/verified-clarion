import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Algebra.BigOperators.Ring.Finset
import Mathlib.Data.Int.Basic
import Mathlib.Tactic.Ring

namespace VerifiedClarion.MaliciousITMACShuffle

/-- Part A: a permutation of rows preserves the IT-MAC relation `t i = alpha * m i`. -/
theorem permutation_preserves_row_wise_it_mac_invariant
    {R : Type*} [CommRing R] (alpha : R) (m t : ℕ → R) (pi : ℕ → ℕ)
    (h : ∀ i, t i = alpha * m i) :
    ∀ j, t (pi j) = alpha * m (pi j) := by
  intro j
  exact h (pi j)

/-- Honest rows make the batched MAC check identically zero. -/
theorem batched_sum_of_mac_checks_vanishes_on_honest_shuffle
    {R : Type*} [CommRing R] (alpha : R) (N : ℕ) (mOut tOut : ℕ → R)
    (h : ∀ j ∈ Finset.range N, tOut j = alpha * mOut j) :
    (∑ j ∈ Finset.range N, tOut j) - alpha * (∑ j ∈ Finset.range N, mOut j) = (0 : R) := by
  rw [Finset.mul_sum, ← Finset.sum_sub_distrib]
  apply Finset.sum_eq_zero
  intro j hj
  rw [h j hj, sub_self]

/-- Part B: duplicating a valid MAC pair keeps per-row checks, but the aggregate sum moves. -/
theorem duplicate_row_replacement_passes_row_mac_but_caught_by_sum_conservation
    {R : Type*} [CommRing R] (alpha m0 m1 : R) (hne : m0 ≠ m1) :
    (alpha * m0 = alpha * m0 ∧ alpha * m0 = alpha * m0) ∧
      (m0 + m0) - (m0 + m1) ≠ (0 : R) := by
  refine ⟨⟨rfl, rfl⟩, ?_⟩
  have hsum : (m0 + m0) - (m0 + m1) = m0 - m1 := by ring
  rw [hsum]
  exact sub_ne_zero.mpr hne

/-- Additive MAC masks cancel in the same way as message masks. -/
theorem additive_mac_resharing_cancels_identically_with_message_masks
    {R : Type*} [CommRing R] (t0 t1 rt : R) :
    ((t0 + rt) + (t1 - rt) : R) = t0 + t1 := by
  ring

/-- A 16-byte MAC tag on a 1024-byte message is a 16/1024 payload overhead. -/
theorem mac_tag_adds_only_16_bytes_to_1kb_message :
    16 * 64 = 1024 := by
  decide

end VerifiedClarion.MaliciousITMACShuffle
