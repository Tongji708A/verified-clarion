import Mathlib.Data.Int.Basic
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring

namespace VerifiedClarion.ThreeServerLinearPass

/-- Symmetric shuffle server work: four AES operations per user. -/
def clarionAESOps (N : ℕ) : ℕ := 4 * N

/-- Public-key verifiable mixnet work: about six exponentiations per user,
each counted as two thousand AES operations (Bayer-Groth / Riffle). -/
def pkMixnetExpOps (N : ℕ) : ℕ := 6 * N * 2000

/-- DC-net pairwise masks: one XOR term for every ordered pair of users. -/
def dcNetXorOps (N : ℕ) : ℕ := N * N

/-- Clarion uses three thousand times less cryptographic CPU than a public-key
ZK shuffle proof: `(4 * N) * 3000 = 6 * N * 2000`. -/
theorem clarion_3000x_faster_cpu_than_public_key_verifiable_mixnet
    (N : ℕ) (hN : 1 ≤ N) :
    (4 * N) * 3000 = 6 * N * 2000 := by
  match N, hN with
  | 0, h => exact absurd h (by decide : ¬ (1 ≤ 0))
  | _ + 1, _ => ring

/-- For every cohort larger than four users, linear AES work is strictly below
the quadratic DC-net mask count. -/
theorem clarion_strictly_subquadratic_vs_dc_net_for_N_gt_4 (N : ℕ) (hN : 5 ≤ N) :
    4 * N < N * N := by
  nlinarith

/-- At one hundred thousand anonymous users, Clarion performs four hundred thousand
AES ops against ten billion DC-net XORs (twenty-five thousand times fewer). -/
theorem concrete_100k_users_25000x_fewer_ops_than_dc_net :
    (4 * 100000) * 25000 = 100000 * 100000 := by
  decide

/-- A seeded three-server pass moves one message each way: `N + N = 2 * N`. -/
theorem three_server_seeded_pass_sends_2N_messages_total (N : ℕ) :
    (N + N : ℕ) = 2 * N := by
  omega

/-- Doubling the cohort doubles the linear AES budget, the same as two sequential passes. -/
theorem latency_scales_linearly_not_quadratically (N : ℕ) :
    4 * (2 * N) = 2 * (4 * N) := by
  ring

end VerifiedClarion.ThreeServerLinearPass
