# Spec: Personal Identification Code (IK) (Estonia) — C#

- **Package**: `PublicProjects.EestiIsikukood`
- **Source**: [`src/PublicProjects.EestiIsikukood/EestiIsikukood.cs`](../src/PublicProjects.EestiIsikukood/EestiIsikukood.cs)
- **Status**: implemented
- **Twin**: the Rust crate `eesti-isikukood`, whose spec has the same rules and worked examples
- **Rules source**: Lily Design System `eesti-isikukood` components and validator; [National identification number — Estonia](https://en.wikipedia.org/wiki/National_identification_number#Estonia)

This file is the contract for the package and the source of truth. Where the code, the
XML documentation, the README or the tests disagree with it, this file wins: fix the other file, or
change this spec on purpose and bring the others, and the Rust twin, into line in the same change.

## Identifier

| | |
|---|---|
| Country | Estonia (Eesti) |
| ISO 3166 code | `EE` |
| Identifier | Personal Identification Code (IK) |
| Native name | Isikukood (IK) |
| Check digit | yes |

Eleven digits in the form GYYMMDDSSSC: G encodes sex and century of birth (1–2 for the 19th century, 3–4 for the 20th, 5–6 for the 21st, with odd numbers male and even female); YYMMDD is the date of birth; SSS is a serial number; and C is a Modulus-11 check digit.

Where a person finds it: Estonian ID card (ID-kaart), passport, residence permit, driving licence, and digital signing services such as Smart-ID and Mobiil-ID.

## Format

11 digits in the form GYYMMDDSSSC: G is sex and century (odd male, even female; 1-2 19th c., 3-4 20th c., 5-6 21st c.), SSS distinguishes persons born the same day, C is a checksum.

## Normalization

### `EestiIsikukood.Compact(string value) : string`

- The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
- Total over strings; throws `ArgumentNullException` only for null.
- Idempotent: `Compact(Compact(x)) == Compact(x)`.

| Input | `compact` |
|---|---|
| `37605030299` | `37605030299` |

## Contract

### `EestiIsikukood.Validate(string value) : EestiIsikukoodError?`

- Validates the compact form; therefore validating `x` and validating `compact(x)` agree.
- Rules: Eleven digits: a century-and-sex digit (1 to 8), YYMMDD, a serial and a check digit from weights 1 2 3 4 5 6 7 8 9 1 modulo 11, or, when that is 10, weights 3 4 5 6 7 8 9 1 2 3 (and 0 if that is 10 too).
- The rules are tried in this order and the first broken is returned:

1. `EestiIsikukoodError.Characters`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
2. `EestiIsikukoodError.Length`: too few or too many characters once separators are removed.
3. `EestiIsikukoodError.Structure`: a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued.
4. `EestiIsikukoodError.Date`: the embedded date of birth is not a real calendar date.
5. `EestiIsikukoodError.Checksum`: the check digit or check letter does not match the rest of the number, which usually means a typing mistake.

- Nothing is repaired: no trimming to length, padding, re-casing or guessing.
- `null` means well formed, not issued.
- For every string, the result is the same as the Rust crate's `validate`
  (`Ok(())` ↔ `null`, `Err(Error::K)` ↔ `EestiIsikukoodError.K`).

- `EestiIsikukood.IsValid(x)` is true exactly when `Validate(x)` is null; it is false for null.
- `EestiIsikukood.Parse(x)` throws `EestiIsikukoodException` with `Error == e` exactly when `Validate(x) == e`; otherwise it holds `Compact(x)`.
- `EestiIsikukood.TryParse(x, out id)` returns false exactly when `Parse` would throw.
- `Value` and `ToString()` give the compact form; equality and hashing compare it.
- The constructor is private; `default` holds an empty string and was never validated.

### Error kinds

| Kind | Description | Reachable in this package |
|---|---|---|
| `EestiIsikukoodError.Characters` | `characters that cannot appear in this identifier` | yes |
| `EestiIsikukoodError.Length` | `the wrong number of characters` | yes |
| `EestiIsikukoodError.Checksum` | `the check digit or check letter does not match` | yes |
| `EestiIsikukoodError.Date` | `an embedded date that is not a real calendar date` | yes |
| `EestiIsikukoodError.Structure` | `a structural rule of the scheme is broken` | yes |

No error carries any part of the input.

## Worked examples

Each row is asserted by the package's tests, and by the Rust twin's.

| Input | Result |
|---|---|
| `37605030299` | `null` |
| `37605030298` | `EestiIsikukoodError.Checksum` |
| `07605030299` | `EestiIsikukoodError.Structure` |
| `97605030299` | `EestiIsikukoodError.Structure` |
| `37613030299` | `EestiIsikukoodError.Date` |
| `3760503029` | `EestiIsikukoodError.Length` |
| `3760503029x` | `EestiIsikukoodError.Characters` |
| `50002290013` | `null` |
| `37605030064` | `null` |
| `30001010060` | `null` |
| `10002290013` | `EestiIsikukoodError.Date` |
| `37605030290` | `EestiIsikukoodError.Checksum` |
| `§7605030299` | `EestiIsikukoodError.Characters` |

## Invariants

- Pure: no I/O, no global state, no locale; the same input always gives the same result.
- Total: no string makes validation fail with anything other than an error kind, including empty
  strings, multi-byte characters at any position and strings of any length.
- No runtime dependencies, no code shared with other packages.
- Errors never echo the input.

## Out of scope

- Whether the identifier was issued, is current, or belongs to a particular person.
- Formatting an identifier for display with separators.
- Other identifiers issued by the same authority with a different shape.

## Change workflow

A change to a rule, a signature or an error condition updates, together and in the same change:

1. this file, and the Rust twin's spec;
2. the code in `src/PublicProjects.EestiIsikukood/EestiIsikukood.cs`, and the Rust twin's;
3. the XML documentation and the README;
4. the tests, including the worked examples table above.

## References

- [National identification number — Estonia](https://en.wikipedia.org/wiki/National_identification_number#Estonia)
- Lily Design System `eesti-isikukood-input` and `eesti-isikukood-view` component documentation.
