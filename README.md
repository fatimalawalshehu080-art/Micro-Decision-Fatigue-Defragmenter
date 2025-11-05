# Micro-Decision-Fatigue-Defragmenter

A Clarinet/Clarity project that helps reduce micro-decision fatigue by turning tiny choices into structured, verifiable on-chain data.

It contains two independent smart contracts (no cross-contract calls, no traits):

- breakfast-choice-merkle-tree: Accepts breakfast choice commitments and supports Merkle-proof verification for replaying the day’s micro-decisions without revealing raw data on-chain.
- outfit-selection-gossip: A simple weighted voting/consensus contract to converge on the “least risky hoodie” (or any outfit) using principals’ weighted signals.

## Why

- Consolidate small choices into durable, queryable records.
- Enable privacy (commitment + proof) for sensitive preferences.
- Provide a simple, transparent mechanism to surface the current “winner” among options.

## Tech Stack

- Clarity smart contracts, managed with Clarinet
- No external dependencies, no traits, no cross-contract calls

## Contracts Overview

### breakfast-choice-merkle-tree

- Users submit commitments (hashes) of their breakfast choice for a given day.
- An expected Merkle root for a day can be set (e.g., via an off-chain aggregator).
- Anyone can verify an inclusion proof (leaf + sibling list) against the stored root.
- Storage:
  - leafs: (principal, day) -> 32-byte leaf hash
  - expected-roots: day -> 32-byte root
- Key entrypoints:
  - submit-choice(day, choice, salt) -> commits a leaf (sha256(principal | day | choice | salt))
  - set-expected-root(day, root) -> sets the Merkle root for that day
  - verify-inclusion(day, leaf, proof) -> bool if `leaf` is in the `expected-root` using `proof`

### outfit-selection-gossip

- Principals can propose options (e.g., hoodie colors) and vote with integer weights.
- Current winner is the option with the highest sum of weights.
- Storage:
  - options: option-id -> ascii string
  - weights: (principal, option-id) -> uint (latest weight)
  - totals: option-id -> uint (aggregate weight)
- Key entrypoints:
  - propose(option) -> option-id
  - vote(option-id, weight) -> updates caller’s weight and the aggregate
  - current-winner() -> (option-id, total)

## Development

Prerequisites:
- Node.js (for Clarinet tooling wrapper scripts)
- Clarinet CLI installed and available on PATH

Setup:

```bash
clarinet check
```

Run unit checks and type-checks (where applicable) via the Clarinet toolchain.

## Project Structure

- Clarinet.toml: Project and network configuration
- contracts/: Clarity smart contracts (.clar)
- tests/: Contract tests (JS/TS) – to be added
- settings/: Chain configuration

## Security Notes

- Contracts are intentionally simple; no admin-only backdoors that can move user funds.
- No cross-contract calls; each contract is self-contained.
- Be mindful when setting expected roots; do it with a transparent off-chain pipeline.

## License

MIT
