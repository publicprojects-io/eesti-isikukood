---
title: "Decisions: Personal Identification Code (IK) (Estonia)"
identifier: eesti-isikukood
version: 0.1.0
status: accepted
---

# Decisions: Personal Identification Code (IK) (Estonia)

Design decisions, in the style of architecture decision records. They hold for every
implementation of this specification.

## ADR-1: Report, never repair

- **Status**: accepted
- **Context**: A value that breaks a rule could be "fixed" by trimming, padding, re-casing or
  guessing, but a guess can turn one person's identifier into another's.
- **Decision**: Only separators are removed (`compact`). Every other problem is reported as an
  error kind, so the person who typed the value can correct it.
- **Consequences**: Validation never changes meaning. Callers decide how to word the message;
  the kind tells them which rule failed.

## ADR-2: Standalone packages

- **Status**: accepted
- **Context**: A validator is small, and a dependency is a supply-chain and maintenance cost.
- **Decision**: Every implementation has no runtime dependencies and shares no code with the
  other identifier packages; it carries its own copy of each helper it uses.
- **Consequences**: Some helper code is duplicated across packages; each package can be audited,
  vendored and released on its own.

## ADR-3: Verify the published check digit

- **Status**: accepted
- **Context**: The scheme publishes a check-digit algorithm, which catches most single-character
  mistakes and many transpositions.
- **Decision**: `validate` verifies it and reports a mismatch as `Checksum`. Where the scheme
  defines no check digit, a package never invents one.
- **Consequences**: A mistyped value is caught at the point of entry. Values the issuer never
  hands out because their check would not fit (such as a check of 10 in a one-digit field) are
  invalid.

## ADR-4: Five fixed error kinds for the whole family

- **Status**: accepted
- **Context**: Applications often handle many identifiers and want one way to explain errors.
- **Decision**: Every package defines the same five kinds — `Characters`, `Length`, `Checksum`,
  `Date`, `Structure` — with the same fixed descriptions, even when some are unreachable.
- **Consequences**: One error-message table serves every identifier; this identifier reports
  `Characters`, `Length`, `Structure`, `Date`, `Checksum`.

## ADR-5: The Rust crate is the reference, byte for byte

- **Status**: accepted
- **Context**: Languages model strings differently (UTF-8 bytes, UTF-16 units, code points), and
  edge cases such as non-ASCII input could otherwise give different answers.
- **Decision**: The algorithm is written from the Rust crate `eesti-isikukood`, lengths are UTF-8 byte
  counts, character tests are ASCII-only, and every implementation must give the Rust result for
  every input.
- **Consequences**: All implementations agree on every input, which the family checks by
  differential testing.
