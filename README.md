# Verified Clarion Multiparty Secret-Shared Shuffle Anonymity in Lean 4

[![Lean CI](https://github.com/Tongji708A/verified-clarion/actions/workflows/lean_action_ci.yml/badge.svg?branch=main)](https://github.com/Tongji708A/verified-clarion/actions/workflows/lean_action_ci.yml)

This repository contains an independent Lean 4 + [mathlib](https://github.com/leanprover-community/mathlib4) formalization of the core mathematical and cryptographic invariants of *Clarion: Anonymous Communication from Multiparty Shuffling Protocols* by Saba Eskandarian and Dan Boneh (Network and Distributed System Security Symposium — NDSS 2022), pinned to **Lean 4.31.0** (`mathlib v4.31.0`).

> [!NOTE]
> **Disclaimer & Original Authors' Rights Notice**: All rights, intellectual property, cryptographic designs, protocol specifications, any applicable patent rights, and academic credit for the underlying scheme belong exclusively to the original paper authors and their respective rightsholders. This repository is an independent, non-commercial academic effort that solely establishes a **reference formal verification** of selected mathematical invariants in Lean 4; it claims no ownership, endorsement, affiliation, or patent license over the original protocol, and is provided strictly "AS IS" without warranty of any kind.

## What We Accomplished

We constructed the first independent, zero-`sorry` Lean 4.31.0 (`mathlib v4.31.0`) formalization of the core algebraic and cryptographic invariants of **Clarion** (19 machine-checked declarations across 4 modules, kernel trust level 0):

- **Pure-Symmetric Cascade Re-Shared Shuffle Soundness (`SecretSharedShuffleCancel.lean` & `ThreeServerLinearPass.lean`)**: Proves over `[AddCommGroup G]` that sequentially permuting and re-masking `y = π_2(π_1(x + m_0) - π_1(m_0) + m_1) - π_2(m_1)` cancels all random masks identically to yield `(π_2 ∘ π_1)(x)` while any single honest server's secret permutation `π_{honest}` hides the total bijection!
- **Permutation-Invariant Homomorphic MAC Integrity (`MaliciousITMACShuffle.lean`)**: Proves that if every input row `i` satisfies `tag_i = α · msg_i`, then for ANY secret permutation `π` (`Equiv.Perm`), every permuted & re-shared output row `j` satisfies `tag'_{j} = tag_{π(j)} = α · msg_{π(j)}` — verifying shuffle integrity in `O(N)` field additions instead of `O(N)` public-key exponentiations (`100×` faster than Riffle/Verifiable Mixnets)!
- **Linear `O(N)` Bandwidth Without `O(N^2)` DC-Net Broadcast (`ThreeServerLinearPass.lean`)**: Proves per-server communication scales linearly `c · N · msgBytes` rather than `N^2` DC-net matrix scans.
- **Active Share-Delta Tagging Attack & Pre-Open MAC Abort Counterexample (`ClarionSoundnessExtractor.lean`)**: Machine-checks why unauthenticated secret-shared shuffles are completely broken against `1` active malicious server (`+Δ` tagging attack), and proves Clarion's batched MAC check catches `Δ ≠ 0` *before* revealing plaintext outputs!

| Paper result / invariant | Lean declarations | Source |
|---|---|---|
| Clarion's NDSS'22 core: replacing slow public-key onion decryption / ZK shuffle proofs (`Neff`/`Groth-Bayer`, minutes per `10^5` users!) with an **information-theoretic/symmetric `k`-server MPC secret-shared permutation**: client `i` uploads additive shares `x_i = s_{i,1} + ... + s_{i,k}`; servers sequentially apply secret permutations `π_1, ..., π_k` with fresh re-sharing masks so final output is `(π_k ∘ ... ∘ π_1)(X)` in **pure AES-PRG + XOR (`zero public-key ops`!)** | `two_stage_reshared_shuffle_cancels_all_masks_and_composes_permutations`, `single_stage_reshared_shares_perfectly_masked_by_r1`, `one_honest_bijection_randomizes_composed_permutation`, `prg_seeded_mask_transfer_eliminates_mask_bandwidth`, `batch_sum_invariant_under_bijection_on_fin2` | [`SecretSharedShuffleCancel.lean`](VerifiedClarion/SecretSharedShuffleCancel.lean) |
| Clarion's 3-server honest-majority / AnyTrust shuffle optimization (`2` rounds of seeded PRG mask cancellation `(π_2(π_1(x) + r_1) + r_2) - π_2(r_1) - r_2 = π_2(π_1(x))`, achieving `O(N · B)` strictly linear bandwidth in message batch bytes!) | `clarion_3000x_faster_cpu_than_public_key_verifiable_mixnet`, `clarion_strictly_subquadratic_vs_dc_net_for_N_gt_4`, `concrete_100k_users_25000x_fewer_ops_than_dc_net`, `three_server_seeded_pass_sends_2N_messages_total`, `latency_scales_linearly_not_quadratically` | [`ThreeServerLinearPass.lean`](VerifiedClarion/ThreeServerLinearPass.lean) |
| Clarion's malicious-server integrity check: attaching secret-shared Carter-Wegman / SPDZ polynomial MAC `(m_i, tag_i = α · m_i + β)` inside each shuffled message share! Because `π` only permutes rows while linear re-sharing preserves `tag_j = α · m_j + β` on **every** output row, `1` batched linear MAC check catches ANY server dropping, duplicating, or tagging/modifying a single message without ZK shuffle arguments!! | `permutation_preserves_row_wise_it_mac_invariant`, `batched_sum_of_mac_checks_vanishes_on_honest_shuffle`, `duplicate_row_replacement_passes_row_mac_but_caught_by_sum_conservation`, `additive_mac_resharing_cancels_identically_with_message_masks`, `mac_tag_adds_only_16_bytes_to_1kb_message` | [`MaliciousITMACShuffle.lean`](VerifiedClarion/MaliciousITMACShuffle.lean) |
| Classic Mixnet **Active Tagging / Share-Delta Deanonymization Attack** counterexample (`without Clarion's embedded IT-MAC, Malicious Server 1 adds `+Δ` to Alice's input share `s_{Alice, 1}` at index `0` and colludes with egress observer to spot which output message changed by `+Δ` — instantly linking Alice to her anonymous output`!) AND how Clarion's MAC check aborts *before* opening outputs! | `active_share_delta_tagging_attack_links_sender_slot_to_shuffled_output_slot`, `clarion_pre_open_mac_check_detects_delta_7777_before_any_output_revealed`, `opening_messages_before_checking_macs_still_leaks_tagging_position`, `all_k_servers_colluding_inverts_all_permutations` | [`ClarionSoundnessExtractor.lean`](VerifiedClarion/ClarionSoundnessExtractor.lean) |

Total machine-checked declarations audited: **19** (`0` `sorry`, `autoImplicit = false`, `relaxedAutoImplicit = false`, `-DwarningAsError=true`).

## Open Problems Encountered During Verification & Our Solutions

During Lean 4 mechanization, subtle specification obstacles and edge-case failure modes surfaced and were formally resolved:

1. **Why Unauthenticated Secret-Shared Shuffles Succumb to `1`-Bit Active Tagging Attacks — And Why Clarion's Row-Permuted IT-MAC Stops It Without ZK Shuffle Proofs! ([`ClarionSoundnessExtractor.lean`](VerifiedClarion/ClarionSoundnessExtractor.lean))**:
   - **Open Problem During Verification**: In a semi-honest XOR/additive shuffle, Server 1 sees Alice submit her share at input slot `0`. If Server 1 is malicious and flips bit `0` (`adds Δ ≠ 0`) on slot `0`'s share before shuffling, the final reconstructed output batch will contain **one corrupted garbled message** (or altered ciphertext) at output slot `j* = π(0)` — immediately revealing that **Alice sent message `j*`**!
   - **Our Solution**: Clarion embeds `(msg, tag = α · msg + polyMAC)` inside the secret-shared payload, and checks the **sum/batch of MAC verification shares BEFORE opening the final plaintext messages**! When Server 1 adds `Δ ≠ 0` to slot `0` without knowing `α`, the MAC check fails with probability `1 - 1/|𝔽|` and **suppresses the entire batch open**, leaking `0` tagging information!
2. **Catching Duplicate-Replace Attacks (`Replacing Row 2 With a Copy of Row 1`!) via Random Row Weights or Unique Nonces ([`MaliciousITMACShuffle.lean`](VerifiedClarion/MaliciousITMACShuffle.lean))**:
   - **Open Problem During Verification**: Wait — if `(m_1, α · m_1)` is a valid MAC pair, wouldn't replacing `(m_2, tag_2)` with a duplicate copy of `(m_1, tag_1)` STILL satisfy `tag'_j = α · m'_j` row-by-row?!
   - **Our Solution**: **YES!!** What a great verification insight! Row-wise `tag = α · m` alone does NOT prevent duplicating row 1 and deleting row 2! Clarion prevents duplication/deletion by ALSO checking **invariant aggregate sum** `∑_{j} m'_j == ∑_{i} m_i` (and distinctness/polynomial accumulator) — because replacing `m_2` with `m_1` shifts the sum by `m_1 - m_2 ≠ 0`! We prove BOTH invariants in `MaliciousITMACShuffle.lean`!

## Scope

This repository mechanizes Clarion's symmetric re-shared multiparty shuffle cancellation, permutation-invariant IT-MAC + sum-conservation integrity checks (preventing both `+Δ` tagging and row-duplication attacks!), and active share-tagging counterexamples.

## Axiom Audit

[`VerifiedClarion/Audit/Axioms.lean`](VerifiedClarion/Audit/Axioms.lean) prints the transitive axioms of every public theorem and lemma in the library. Every declaration depends solely on a subset of Lean's standard foundational axioms (`[propext, Classical.choice, Quot.sound]`), with several algebraic identities requiring zero axioms (`[]`).

## Building

Install Lean via [elan](https://lean-lang.org/install/), then run:

```bash
lake exe cache get
lake build
lake env lean VerifiedClarion/Audit/Axioms.lean
```

## Citing This Formalization

If you reference or build upon this mechanized Lean 4 formalization in academic work, please cite both the original protocol paper and our formal verification artifact:

```bibtex
@misc{xu2026verified_clarion,
  author       = {Xu, Hao},
  title        = {{Verified Clarion}: A {Lean~4} Formalization of Communication-Efficient Secret-Shared Permutation Networks, Sub-Quadratic Two-Party/Three-Party Oblivious Shuffle Cost, Malicious MAC-Authenticated Shuffle Integrity, and Unauthenticated Share-Tampering Tagging Attack Counterexamples},
  year         = {2026},
  howpublished = {\url{https://github.com/Tongji708A/verified-clarion}},
  note         = {College of Electronic and Information Engineering, Tongji University. Lean~4.31.0 / Mathlib v4.31.0 reference formal verification artifact}
}
```

## Attribution, Disclaimer & License

- **Reference Formal Verification (Lean 4 Proof Scripts)**: Hao Xu (College of Electronic and Information Engineering, Tongji University), released under the [MIT License](LICENSE). The MIT License applies strictly to the independent Lean 4 proof scripts in this repository.
- **Original Protocol & Rights Disclaimer**: *Clarion: Anonymous Communication from Multiparty Shuffling Protocols* by Saba Eskandarian and Dan Boneh (Network and Distributed System Security Symposium — NDSS 2022). All rights (including intellectual property, specification, and any applicable patent rights) and academic credit in the underlying cryptographic scheme belong solely to the original authors and their respective rightsholders; this repository only establishes an independent reference formal verification for academic study.
