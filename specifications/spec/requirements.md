---
title: "Requirements: Personal Identification Code (IK) (Estonia)"
identifier: eesti-isikukood
version: 0.1.0
status: accepted
---

# Requirements: Personal Identification Code (IK) (Estonia)

The key words MUST, MUST NOT, SHOULD, SHOULD NOT and MAY are to be read as described in RFC 2119
and RFC 8174 when, and only when, they appear in capitals. Requirement IDs are stable across the
whole family of identifier specifications: the same ID means the same requirement everywhere.
Every requirement is mapped to its tests in [traceability.md](traceability.md).

## API contract

### REQ-1

**Validate.** An implementation MUST provide an operation `validate(value)` that accepts any string and returns either success (`Ok`) or exactly one error kind from [REQ-7](#req-7).

Verification: test; see [traceability](traceability.md#req-1).

### REQ-2

**Is valid.** An implementation MUST provide an operation `is_valid(value)` that returns true exactly when `validate(value)` returns `Ok`, and false otherwise.

Verification: test; see [traceability](traceability.md#req-2).

### REQ-3

**Compact.** An implementation MUST provide an operation `compact(value)` that returns the normalized form of any string: the identifier with its separators (space, dot, dash, slash) removed; nothing else is touched. It MUST NOT fail for any input. See [format.md](format.md#normalization).

Verification: test; see [traceability](traceability.md#req-3).

### REQ-4

**Compact is idempotent.** For every string `x`, `compact(compact(x))` MUST equal `compact(x)`.

Verification: test; see [traceability](traceability.md#req-4).

### REQ-5

**Validate reads the compact form.** `validate(value)` MUST apply the rules of [algorithm.md](algorithm.md) to `compact(value)`, so that `validate(x)` and `validate(compact(x))` give the same result for every string `x`.

Verification: test; see [traceability](traceability.md#req-5).

### REQ-6

**Validated value type.** An implementation SHOULD provide a validated value type (named `EestiIsikukood` or the idiomatic equivalent) that can only be made by parsing. Parsing `x` MUST fail with the error kind `validate(x)` returns, and otherwise MUST hold `compact(x)`. Its string form MUST be the compact form, and two values MUST be equal exactly when their compact forms are equal. Where the language offers both a throwing and a non-throwing parse (`parse`, `try_parse`), both SHOULD be provided.

Verification: test; see [traceability](traceability.md#req-6).

### REQ-7

**Error kinds.** An implementation MUST define exactly five error kinds, named `Characters`, `Length`, `Checksum`, `Date` and `Structure` (in the language's idiomatic casing), in that order. The short description of each kind (its message or display text) MUST be exactly the text in the table below; the long description SHOULD be as given.

Verification: inspection; see [traceability](traceability.md#req-7).

| Kind | Short description (exact) | Long description | Reachable here |
|---|---|---|---|
| `Characters` | `characters that cannot appear in this identifier` | Characters that cannot appear in this identifier. | yes |
| `Length` | `the wrong number of characters` | The wrong number of characters. | yes |
| `Checksum` | `the check digit or check letter does not match` | The check digit or check letter does not match. | yes |
| `Date` | `an embedded date that is not a real calendar date` | An embedded date of birth that is not a real calendar date. | yes |
| `Structure` | `a structural rule of the scheme is broken` | Another structural rule of the scheme (an unassigned prefix, a reserved block, an impossible serial). | yes |

### REQ-8

**Errors never echo the input.** An error, message, exception or log line produced by `validate`, `is_valid`, `compact` or parsing MUST NOT contain any part of the input. The error kind and its fixed description are the whole error.

Verification: test, inspection; see [traceability](traceability.md#req-8).

## General rules

### REQ-10

**Rule order.** The rules MUST be tried in the order of [algorithm.md](algorithm.md), and the first rule broken MUST be the one reported. For this identifier the kinds are first reached in the order `Characters`, then `Length`, then `Structure`, then `Date`, then `Checksum`.

Verification: test; see [traceability](traceability.md#req-10).

### REQ-11

**Same result as the reference algorithm.** For every string `x`, `validate(x)` MUST return the same result as the algorithm in [algorithm.md](algorithm.md), and `compact(x)` the same string as its normalization rule. The Rust crate [`eesti-isikukood`](https://github.com/publicprojects-io/eesti-isikukood/tree/main/implementations/rust) is the reference implementation of both.

Verification: test; see [traceability](traceability.md#req-11).

### REQ-12

**Totality.** `validate`, `is_valid` and `compact` MUST return a result for every string, including the empty string, strings of any length, and strings containing non-ASCII and multi-byte characters at any position. They MUST NOT throw, panic, crash or loop for any input; a bad value is reported only as an error kind.

Verification: test; see [traceability](traceability.md#req-12).

### REQ-13

**Text model.** Character tests MUST be ASCII-only: a digit is `0`-`9` and an upper-case letter is `A`-`Z`; no other Unicode digit or letter qualifies. Lengths and positions MUST be those of [algorithm.md](algorithm.md): counted in bytes of the UTF-8 encoding, which equal characters once a step has established that the value is ASCII. An implementation whose strings are UTF-16 or code points MUST give the same results as one that works on UTF-8 bytes.

Verification: test; see [traceability](traceability.md#req-13).

### REQ-14

**Report, never repair.** An implementation MUST NOT trim, pad, re-case, transliterate, reorder or otherwise correct a value beyond `compact`. A value that breaks a rule MUST be reported, never repaired.

Verification: test; see [traceability](traceability.md#req-14).

### REQ-15

**Purity.** `validate`, `is_valid` and `compact` MUST be pure: no input or output, no global or shared mutable state, no dependence on locale, time zone, clock or environment. The same input MUST always give the same result.

Verification: inspection; see [traceability](traceability.md#req-15).

### REQ-16

**Privacy.** An implementation MUST NOT log, store, cache or transmit the values it validates. Its documentation SHOULD advise keeping identifiers out of logs, URLs, analytics and error messages.

Verification: inspection; see [traceability](traceability.md#req-16).

### REQ-17

**Standalone.** An implementation SHOULD have no runtime dependencies and SHOULD share no code with the other identifier packages of its family; it carries its own copy of every helper it uses.

Verification: inspection; see [traceability](traceability.md#req-17).

### REQ-18

**Valid is not issued.** Documentation MUST NOT present a successful validation as proof that the identifier was issued, is current or belongs to a person: a valid value is only well formed.

Verification: inspection; see [traceability](traceability.md#req-18).

## Error kinds of this identifier

The kinds are listed in their fixed order. A kind this identifier never reports is still
defined ([REQ-7](#req-7)).

### REQ-20

**`Characters`.** `validate` MUST report `Characters` when a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol, at the step of [algorithm.md](algorithm.md) that names `Characters`, provided no earlier step has reported.

Verification: test; see [traceability](traceability.md#req-20).

### REQ-21

**`Length`.** `validate` MUST report `Length` when too few or too many characters once separators are removed, at the step of [algorithm.md](algorithm.md) that names `Length`, provided no earlier step has reported.

Verification: test; see [traceability](traceability.md#req-21).

### REQ-22

**`Checksum`.** `validate` MUST report `Checksum` when the check digit or check letter does not match the rest of the number, which usually means a typing mistake, at the step of [algorithm.md](algorithm.md) that names `Checksum`, provided no earlier step has reported.

Verification: test; see [traceability](traceability.md#req-22).

### REQ-23

**`Date`.** `validate` MUST report `Date` when the embedded date of birth is not a real calendar date, at the step of [algorithm.md](algorithm.md) that names `Date`, provided no earlier step has reported.

Verification: test; see [traceability](traceability.md#req-23).

### REQ-24

**`Structure`.** `validate` MUST report `Structure` when a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued, at the step of [algorithm.md](algorithm.md) that names `Structure`, provided no earlier step has reported.

Verification: test; see [traceability](traceability.md#req-24).

## Identifier-specific requirements

### REQ-30

**Worked examples.** An implementation MUST give the documented result for every worked example in [test-vectors.md](test-vectors.md#worked-examples) and in `test-vectors.json`.

Verification: test; see [traceability](traceability.md#req-30).

### REQ-31

**Compact examples.** An implementation MUST give the documented compact form for every compact example in [test-vectors.md](test-vectors.md#compact-examples) and in `test-vectors.json`.

Verification: test; see [traceability](traceability.md#req-31).
