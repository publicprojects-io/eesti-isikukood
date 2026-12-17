# eesti-isikukood-with-python

Validate the **Personal Identification Code (IK)** of **Estonia** — Isikukood (IK) (Eesti) — in Python.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Python twin of the Rust crate [`eesti-isikukood`](https://github.com/publicprojects-io/eesti-isikukood/tree/main/implementations/rust): same rules, same results.

## Introduction

Eleven digits in the form GYYMMDDSSSC: G encodes sex and century of birth (1–2 for the 19th century, 3–4 for the 20th, 5–6 for the 21st, with odd numbers male and even female); YYMMDD is the date of birth; SSS is a serial number; and C is a Modulus-11 check digit.

**Where to find it:** Estonian ID card (ID-kaart), passport, residence permit, driving licence, and digital signing services such as Smart-ID and Mobiil-ID.

| | |
|---|---|
| Country | Estonia (Eesti), ISO 3166 code `EE` |
| Identifier | Personal Identification Code (IK) |
| Native name | Isikukood (IK) |
| Check digit | yes, verified by this package |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
pip install publicprojects-eesti-isikukood
```

The package needs Python 3.10 or later and has no dependencies. Import it as `publicprojects_eesti_isikukood`; it ships type information (`py.typed`), so mypy and other type checkers see its full API.

## Quick start

```python
from publicprojects_eesti_isikukood import ErrorKind, is_valid, validate

# A well-formed value passes.
validate("37605030299")  # None
is_valid("37605030299")  # True

# A malformed value fails with the rule it broke.
validate("§7605030299") is ErrorKind.CHARACTERS  # True
```

## Tutorial

### 1. Validate what the user typed

```python
from publicprojects_eesti_isikukood import is_valid, validate

typed = "37605030299"
if validate(typed) is None:
    # Accept the value.
    pass
assert is_valid(typed)
```

### 2. Tell the user what is wrong

```python
from publicprojects_eesti_isikukood import ErrorKind, validate

messages = {
    ErrorKind.CHARACTERS: "This number contains characters that are not allowed.",
    ErrorKind.LENGTH: "This number has the wrong number of characters.",
    ErrorKind.CHECKSUM: "This number looks mistyped: its check digit does not match.",
    ErrorKind.DATE: "The date of birth in this number is not a real date.",
    ErrorKind.STRUCTURE: "This number does not follow the issuing rules.",
}

error = validate("§7605030299")
assert error is not None
assert messages[error] == "This number contains characters that are not allowed."
```

### 3. Keep the validated value

```python
from publicprojects_eesti_isikukood import EestiIsikukood

number = EestiIsikukood.parse("37605030299")
assert number.value == "37605030299"
assert str(number) == "37605030299"
assert f"stored {len(number.value)} characters" == "stored 11 characters"
```

### 4. Normalize before storing

```python
from publicprojects_eesti_isikukood import compact

assert compact("37605030299") == "37605030299"
```

### 5. Check many values at once

```python
from publicprojects_eesti_isikukood import is_valid, validate

inputs = ["37605030299", "§7605030299", ""]
accepted = [value for value in inputs if is_valid(value)]
assert accepted == ["37605030299"]

problems = sum(1 for value in inputs if validate(value) is not None)
assert problems == 2
```

### 6. Catch an invalid value

```python
from publicprojects_eesti_isikukood import EestiIsikukood, ErrorKind, IdentifierError

try:
    EestiIsikukood.parse("§7605030299")
except IdentifierError as error:
    assert error.kind is ErrorKind.CHARACTERS
    assert str(error) == ErrorKind.CHARACTERS.description
else:
    raise AssertionError("expected IdentifierError")

assert EestiIsikukood.try_parse("§7605030299") is None
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `37605030299` | `None` |
| `37605030298` | `ErrorKind.CHECKSUM` |
| `07605030299` | `ErrorKind.STRUCTURE` |
| `97605030299` | `ErrorKind.STRUCTURE` |
| `37613030299` | `ErrorKind.DATE` |
| `3760503029` | `ErrorKind.LENGTH` |
| `3760503029x` | `ErrorKind.CHARACTERS` |
| `50002290013` | `None` |
| `37605030064` | `None` |
| `30001010060` | `None` |
| `10002290013` | `ErrorKind.DATE` |
| `37605030290` | `ErrorKind.CHECKSUM` |
| `§7605030299` | `ErrorKind.CHARACTERS` |

## Format

11 digits in the form GYYMMDDSSSC: G is sex and century (odd male, even female; 1-2 19th c., 3-4 20th c., 5-6 21st c.), SSS distinguishes persons born the same day, C is a checksum.

## Validation rules

Eleven digits: a century-and-sex digit (1 to 8), YYMMDD, a serial and a check digit from weights 1 2 3 4 5 6 7 8 9 1 modulo 11, or, when that is 10, weights 3 4 5 6 7 8 9 1 2 3 (and 0 if that is 10 too).

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `ErrorKind.CHARACTERS` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `3760503029x` |
| `ErrorKind.LENGTH` | too few or too many characters once separators are removed | `3760503029` |
| `ErrorKind.STRUCTURE` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `07605030299` |
| `ErrorKind.DATE` | the embedded date of birth is not a real calendar date | `37613030299` |
| `ErrorKind.CHECKSUM` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `37605030298` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `validate(value: str) -> ErrorKind | None` | Check a value; on failure, name the rule it broke. |
| `is_valid(value: str) -> bool` | Check a value when only yes or no matters. |
| `compact(value: str) -> str` | The normalized form that is validated and stored. |
| `EestiIsikukood` | A validated, immutable value: `EestiIsikukood(value)` or `EestiIsikukood.parse(value)` (raise `IdentifierError`), `EestiIsikukood.try_parse(value)` (returns `None`), `.value`, `str()`; equality, hashing and ordering use the compact form. |
| `ErrorKind` | Enum `CHARACTERS`, `LENGTH`, `CHECKSUM`, `DATE`, `STRUCTURE`; `.description` gives a fixed description. |
| `IdentifierError` | Raised by `parse`; `.kind` names the rule. Subclass of `ValueError`. |

A value that is not a `str` is a programming error, not invalid data: every function raises `TypeError` for it. Full documentation is in the docstrings (`help(publicprojects_eesti_isikukood)`).

## Design

- **Specification first.** [spec/index.md](spec/index.md) is the contract. A change to a rule
  changes the spec, the code, the docstrings and the tests together.
- **Report, never repair.** Invalid input is reported, not corrected.
- **Total.** Validation returns for every string, including empty strings and any Unicode. A
  test feeds it multi-byte characters at every position.
- **Standalone.** No runtime dependencies, and no code shared with the other identifier
  packages in its family: it carries its own copy of every helper it uses.
- **Strict.** Fully typed (`mypy --strict`), `ruff` clean; ASCII-only character tests (never `str.isdigit`, which accepts other scripts), as the Rust crate's byte tests.
- **Same as Rust.** Results match the Rust crate `eesti-isikukood` for every input.

## Privacy and security

A national identifier is personal data, and in many countries a sensitive one. Validate it where
it is entered; store it only where it is needed; keep it out of logs, URLs, analytics and error
messages. This package never logs, stores or transmits anything, and its errors carry no part
of the input.

## Limitations

- A valid value is well formed, not necessarily issued, current or belonging to the person who
  presents it. Only the issuing authority can confirm that.
- Only published rules are applied. The check digit is verified.
- Rules follow the scheme as documented in the references below; issuing practice can change.

## Development

```sh
pytest                  # unit tests, worked examples and the README examples
mypy                    # strict type check of src and tests
ruff check && ruff format --check
```

## References

- [National identification number — Estonia](https://en.wikipedia.org/wiki/National_identification_number#Estonia)
- [Specification](spec/index.md)
- Lily Design System `eesti-isikukood-input` and `eesti-isikukood-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
