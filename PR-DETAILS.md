# Pull Request Details

Title: Micro decisions, major calm — add breakfast commitments and outfit consensus

Overview:
- Introduces two standalone Clarity contracts with no cross-contract calls or traits.
- breakfast-choice-merkle-tree: submit hashed breakfast commitments and compare against a daily expected root (simple equality check version).
- outfit-selection-gossip: propose options, cast weighted votes, and read the current winner.

What changed:
- New contracts in `contracts/`.
- Updated `Clarinet.toml` via Clarinet scaffolding.
- Initial test scaffolds in `tests/`.

Why:
- Reduce decision fatigue by recording choices and surfacing a single “least risky” option.

How to validate:
- Run `clarinet check` to verify syntax and static checks.

Notes:
- Contracts are intentionally minimal and self-contained.
- No traits, no cross-contract calls, simple data models.
