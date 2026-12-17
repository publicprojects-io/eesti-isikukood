# eesti-isikukood

Validate the **Personal Identification Code (IK)** of **Estonia** — Isikukood (IK) (Eesti) — in Rust.

- No dependencies, no `unsafe`, no panics, no allocation beyond the compact string.
- One function to check a value, one newtype to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).

## Introduction

Eleven digits in the form GYYMMDDSSSC: G encodes sex and century of birth (1–2 for the 19th century, 3–4 for the 20th, 5–6 for the 21st, with odd numbers male and even female); YYMMDD is the date of birth; SSS is a serial number; and C is a Modulus-11 check digit.

**Where to find it:** Estonian ID card (ID-kaart), passport, residence permit, driving licence, and digital signing services such as Smart-ID and Mobiil-ID.

| | |
|---|---|
| Country | Estonia (Eesti), ISO 3166 code `EE` |
| Identifier | Personal Identification Code (IK) |
| Native name | Isikukood (IK) |
| Check digit | yes, verified by this crate |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```toml
[dependencies]
eesti-isikukood = "0.1.1"
```

The minimum supported Rust version is 1.100.

## Quick start

```rust
use eesti_isikukood::{is_valid, validate, Error};

// A well-formed value passes.
assert_eq!(validate("37605030299"), Ok(()));
assert!(is_valid("37605030299"));

// A malformed value fails with the rule it broke.
assert_eq!(validate("§7605030299"), Err(Error::Characters));
```

## Tutorial

### 1. Validate what the user typed

`validate` accepts the value as typed and checks its `compact` form: the identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.

```rust
use eesti_isikukood::validate;

let typed = "37605030299";
if validate(typed).is_ok() {
    // Accept the value.
}
```

### 2. Tell the user what is wrong

Each `Error` variant names one rule, so a form can show a specific message. Match on it to
write messages in your own words and language.

```rust
use eesti_isikukood::{validate, Error};

fn message(error: Error) -> &'static str {
    match error {
        Error::Characters => "This number contains characters that are not allowed.",
        Error::Length => "This number has the wrong number of characters.",
        Error::Checksum => "This number looks mistyped: its check digit does not match.",
        Error::Date => "The date of birth in this number is not a real date.",
        Error::Structure => "This number does not follow the issuing rules.",
    }
}

let error = validate("§7605030299").unwrap_err();
assert_eq!(message(error), "This number contains characters that are not allowed.");
```

`Error` also implements `Display` and `std::error::Error`, so it works with `?` and with error
reporting crates. It never contains any part of the input, so it is safe to log.

### 3. Keep the validated value

`EestiIsikukood` holds a value that has passed `validate`, in compact form. Pass it around instead
of a `String`, and the type system remembers that the value was checked.

```rust
use eesti_isikukood::EestiIsikukood;

fn record(id: &EestiIsikukood) -> String {
    format!("stored {} characters", id.as_str().len())
}

let id: EestiIsikukood = "37605030299".parse().unwrap();
assert_eq!(id.as_str(), "37605030299");
println!("{}", record(&id));
```

`EestiIsikukood` implements `FromStr`, `TryFrom<&str>`, `Display`, `AsRef<str>`, `Clone`, `Eq`,
`Ord` and `Hash`. Equality uses the compact form, so different spellings of one identifier
compare equal.

### 4. Normalize before storing

`compact` gives the form to store and compare: the identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.

```rust
use eesti_isikukood::compact;

assert_eq!(compact("37605030299"), "37605030299");
```

### 5. Check many values at once

```rust
use eesti_isikukood::{is_valid, validate};

let inputs = ["37605030299", "§7605030299", ""];
let accepted: Vec<&str> = inputs.into_iter().filter(|value| is_valid(value)).collect();
assert_eq!(accepted, ["37605030299"]);

let problems: Vec<String> = inputs
    .into_iter()
    .filter_map(|value| validate(value).err())
    .map(|error| error.to_string())
    .collect();
assert_eq!(problems.len(), 2);
```

## Examples

Every row below is a test in this crate.

| Input | Result |
|---|---|
| `37605030299` | `Ok(())` |
| `37605030298` | `Err(Error::Checksum)` |
| `07605030299` | `Err(Error::Structure)` |
| `97605030299` | `Err(Error::Structure)` |
| `37613030299` | `Err(Error::Date)` |
| `3760503029` | `Err(Error::Length)` |
| `3760503029x` | `Err(Error::Characters)` |
| `50002290013` | `Ok(())` |
| `37605030064` | `Ok(())` |
| `30001010060` | `Ok(())` |
| `10002290013` | `Err(Error::Date)` |
| `37605030290` | `Err(Error::Checksum)` |
| `§7605030299` | `Err(Error::Characters)` |

```rust
use eesti_isikukood::{validate, Error};

assert_eq!(validate("37605030299"), Ok(()));
assert_eq!(validate("37605030298"), Err(Error::Checksum));
assert_eq!(validate("07605030299"), Err(Error::Structure));
assert_eq!(validate("97605030299"), Err(Error::Structure));
assert_eq!(validate("37613030299"), Err(Error::Date));
assert_eq!(validate("3760503029"), Err(Error::Length));
assert_eq!(validate("3760503029x"), Err(Error::Characters));
assert_eq!(validate("50002290013"), Ok(()));
assert_eq!(validate("37605030064"), Ok(()));
assert_eq!(validate("30001010060"), Ok(()));
assert_eq!(validate("10002290013"), Err(Error::Date));
assert_eq!(validate("37605030290"), Err(Error::Checksum));
assert_eq!(validate("§7605030299"), Err(Error::Characters));
```

## Format

11 digits in the form GYYMMDDSSSC: G is sex and century (odd male, even female; 1-2 19th c., 3-4 20th c., 5-6 21st c.), SSS distinguishes persons born the same day, C is a checksum.

## Validation rules

Eleven digits: a century-and-sex digit (1 to 8), YYMMDD, a serial and a check digit from weights 1 2 3 4 5 6 7 8 9 1 modulo 11, or, when that is 10, weights 3 4 5 6 7 8 9 1 2 3 (and 0 if that is 10 too).

The rules run in order, and the first one broken is reported:

| Variant | Meaning for this identifier | Example input |
|---|---|---|
| `Error::Characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `3760503029x` |
| `Error::Length` | too few or too many characters once separators are removed | `3760503029` |
| `Error::Structure` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `07605030299` |
| `Error::Date` | the embedded date of birth is not a real calendar date | `37613030299` |
| `Error::Checksum` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `37605030298` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `validate(&str) -> Result<(), Error>` | Check a value; on failure, name the rule it broke. |
| `is_valid(&str) -> bool` | Check a value when only yes or no matters. |
| `compact(&str) -> String` | The normalized form that is validated and stored. |
| `EestiIsikukood` | A validated value: `parse`, `as_str`, `into_string`, `FromStr`, `TryFrom<&str>`, `Display`, `AsRef<str>`. |
| `Error` | `Characters`, `Length`, `Checksum`, `Date`, `Structure`; `Display` and `std::error::Error`. |

Full documentation is in the rustdoc: `cargo doc --open`.

## Design

- **Specification first.** [spec/index.md](spec/index.md) is the contract. A change to a rule
  changes the spec, the code, the rustdoc and the tests together.
- **Report, never repair.** Invalid input is reported, not corrected.
- **Total.** `validate` returns for every `&str`, including empty strings and any Unicode; it
  never panics. A test feeds it multi-byte characters at every position.
- **Standalone.** The crate has no dependencies and shares no code with the other identifier
  crates in its family: it carries its own copy of every helper it uses.
- **Strict lints.** `unsafe` is forbidden; missing documentation and every Clippy pedantic lint
  are errors.

## Privacy and security

A national identifier is personal data, and in many countries a sensitive one. Validate it where
it is entered; store it only where it is needed; keep it out of logs, URLs, analytics and error
messages. This crate never logs, stores or transmits anything, and its errors carry no part of
the input.

## Limitations

- A valid value is well formed, not necessarily issued, current or belonging to the person who
  presents it. Only the issuing authority can confirm that.
- Only published rules are applied. The check digit is verified.
- Rules follow the scheme as documented in the references below; issuing practice can change.

## Development

```sh
cargo test                        # unit tests, doctests and the README examples
cargo clippy --all-targets        # pedantic lints are denied
cargo doc --no-deps --open
```

## References

- [National identification number — Estonia](https://en.wikipedia.org/wiki/National_identification_number#Estonia)
- [Specification](spec/index.md)
- Lily Design System `eesti-isikukood-input` and `eesti-isikukood-view` components, whose documented format
  and validator this crate follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
