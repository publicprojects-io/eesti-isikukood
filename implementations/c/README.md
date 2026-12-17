# eesti-isikukood-with-c

Validate the **Personal Identification Code (IK)** of **Estonia** — Isikukood (IK) (Eesti) — in C.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The C twin of the Rust crate [`eesti-isikukood`](https://github.com/publicprojects-io/eesti-isikukood/tree/main/implementations/rust): same rules, same results.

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

Copy `include/eesti_isikukood.h` and `src/eesti_isikukood.c` into your project, or build the static library:

```sh
make            # build/libeesti_isikukood.a
make test       # unit tests, worked examples, README examples, and a sanitizer run
```

or with CMake:

```sh
cmake -S . -B build/cmake && cmake --build build/cmake && ctest --test-dir build/cmake
```

The library needs a C11 compiler and nothing else: no allocation in the common case, no global state, no locale. Include it as `#include "eesti_isikukood.h"`.

## Quick start

```c
#include "eesti_isikukood.h"

/* A well-formed value passes. */
eesti_isikukood_validate("37605030299"); /* EESTI_ISIKUKOOD_OK */
eesti_isikukood_is_valid("37605030299"); /* true */

/* A malformed value fails with the rule it broke. */
eesti_isikukood_validate("§7605030299"); /* EESTI_ISIKUKOOD_CHARACTERS */
```

## Tutorial

### 1. Validate what the user typed

```c
#include <assert.h>
#include "eesti_isikukood.h"

void example_validate(void) {
    const char *typed = "37605030299";
    if (eesti_isikukood_validate(typed) == EESTI_ISIKUKOOD_OK) {
        /* Accept the value. */
    }
    assert(eesti_isikukood_is_valid(typed));
}
```

### 2. Tell the user what is wrong

```c
#include <assert.h>
#include <string.h>
#include "eesti_isikukood.h"

static const char *message(eesti_isikukood_result result) {
    switch (result) {
    case EESTI_ISIKUKOOD_OK:
        return "";
    case EESTI_ISIKUKOOD_CHARACTERS:
        return "This number contains characters that are not allowed.";
    case EESTI_ISIKUKOOD_LENGTH:
        return "This number has the wrong number of characters.";
    case EESTI_ISIKUKOOD_CHECKSUM:
        return "This number looks mistyped: its check digit does not match.";
    case EESTI_ISIKUKOOD_DATE:
        return "The date of birth in this number is not a real date.";
    case EESTI_ISIKUKOOD_STRUCTURE:
        return "This number does not follow the issuing rules.";
    }
    return "This number is not valid.";
}

void example_message(void) {
    assert(strcmp(message(eesti_isikukood_validate("§7605030299")), "This number contains characters that are not allowed.") == 0);
}
```

### 3. Keep the validated value

```c
#include <assert.h>
#include <string.h>
#include "eesti_isikukood.h"

void example_parse(void) {
    eesti_isikukood_value id;
    if (eesti_isikukood_parse("37605030299", &id) == EESTI_ISIKUKOOD_OK) {
        /* id.compact holds the compact form, ready to store. */
        assert(strcmp(id.compact, "37605030299") == 0);
    }
}
```

### 4. Normalize before storing

```c
#include <assert.h>
#include <string.h>
#include "eesti_isikukood.h"

void example_compact(void) {
    char out[64];
    /* Returns the length the compact form needs, like snprintf. */
    size_t needed = eesti_isikukood_compact("37605030299", out, sizeof out);
    assert(needed < sizeof out);
    assert(strcmp(out, "37605030299") == 0);
}
```

### 5. Check many values at once

```c
#include <assert.h>
#include "eesti_isikukood.h"

void example_many(void) {
    const char *inputs[] = {"37605030299", "§7605030299", ""};
    size_t accepted = 0;
    size_t problems = 0;
    for (size_t i = 0; i < sizeof inputs / sizeof inputs[0]; i++) {
        if (eesti_isikukood_is_valid(inputs[i])) {
            accepted++;
        } else {
            problems++;
        }
    }
    assert(accepted == 1 && problems == 2);
}
```

### 6. Describe an invalid value

```c
#include <assert.h>
#include <string.h>
#include "eesti_isikukood.h"

void example_describe(void) {
    eesti_isikukood_result result = eesti_isikukood_validate("§7605030299");
    assert(result == EESTI_ISIKUKOOD_CHARACTERS);
    /* The description names the rule; it never contains any part of the input. */
    assert(strcmp(eesti_isikukood_describe(result), "characters that cannot appear in this identifier") == 0);
}
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `37605030299` | `EESTI_ISIKUKOOD_OK` |
| `37605030298` | `EESTI_ISIKUKOOD_CHECKSUM` |
| `07605030299` | `EESTI_ISIKUKOOD_STRUCTURE` |
| `97605030299` | `EESTI_ISIKUKOOD_STRUCTURE` |
| `37613030299` | `EESTI_ISIKUKOOD_DATE` |
| `3760503029` | `EESTI_ISIKUKOOD_LENGTH` |
| `3760503029x` | `EESTI_ISIKUKOOD_CHARACTERS` |
| `50002290013` | `EESTI_ISIKUKOOD_OK` |
| `37605030064` | `EESTI_ISIKUKOOD_OK` |
| `30001010060` | `EESTI_ISIKUKOOD_OK` |
| `10002290013` | `EESTI_ISIKUKOOD_DATE` |
| `37605030290` | `EESTI_ISIKUKOOD_CHECKSUM` |
| `§7605030299` | `EESTI_ISIKUKOOD_CHARACTERS` |

## Format

11 digits in the form GYYMMDDSSSC: G is sex and century (odd male, even female; 1-2 19th c., 3-4 20th c., 5-6 21st c.), SSS distinguishes persons born the same day, C is a checksum.

## Validation rules

Eleven digits: a century-and-sex digit (1 to 8), YYMMDD, a serial and a check digit from weights 1 2 3 4 5 6 7 8 9 1 modulo 11, or, when that is 10, weights 3 4 5 6 7 8 9 1 2 3 (and 0 if that is 10 too).

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `EESTI_ISIKUKOOD_CHARACTERS` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `3760503029x` |
| `EESTI_ISIKUKOOD_LENGTH` | too few or too many characters once separators are removed | `3760503029` |
| `EESTI_ISIKUKOOD_STRUCTURE` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `07605030299` |
| `EESTI_ISIKUKOOD_DATE` | the embedded date of birth is not a real calendar date | `37613030299` |
| `EESTI_ISIKUKOOD_CHECKSUM` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `37605030298` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `eesti_isikukood_result eesti_isikukood_validate(const char *value)` | Check a value: `EESTI_ISIKUKOOD_OK`, or the kind of the first rule it broke. |
| `bool eesti_isikukood_is_valid(const char *value)` | Check a value when only yes or no matters. |
| `size_t eesti_isikukood_compact(const char *value, char *out, size_t out_size)` | Write the normalized form that is validated and stored; returns the length it needs, like `snprintf`. |
| `eesti_isikukood_validate_n`, `eesti_isikukood_is_valid_n`, `eesti_isikukood_compact_n` | The same, for a string given by pointer and length (which may hold NUL bytes). |
| `eesti_isikukood_result eesti_isikukood_parse(const char *value, eesti_isikukood_value *out)` | Validate and keep the compact form in a `eesti_isikukood_value`. |
| `const char *eesti_isikukood_describe(eesti_isikukood_result result)` | A short description of the rule, which never contains any part of the input. |
| `eesti_isikukood_result` | `EESTI_ISIKUKOOD_OK` (0), `EESTI_ISIKUKOOD_CHARACTERS`, `EESTI_ISIKUKOOD_LENGTH`, `EESTI_ISIKUKOOD_CHECKSUM`, `EESTI_ISIKUKOOD_DATE`, `EESTI_ISIKUKOOD_STRUCTURE`. |

Every function is total over NUL-terminated strings, of any length and any bytes, and never reads or writes out of bounds. A `NULL` value is rejected as `EESTI_ISIKUKOOD_CHARACTERS` (and compacts to the empty string). Every public symbol starts with `eesti_isikukood_` or `EESTI_ISIKUKOOD_`, so this library links together with the other libraries of its family. Full documentation is in the Doxygen comments of `include/eesti_isikukood.h`.

## Design

- **Specification first.** [spec/index.md](spec/index.md) is the contract. A change to a rule
  changes the spec, the code, the Doxygen comments and the tests together.
- **Report, never repair.** Invalid input is reported, not corrected.
- **Total.** Validation returns for every string, including empty strings and any Unicode. A
  test feeds it multi-byte characters at every position.
- **Standalone.** No runtime dependencies, and no code shared with the other identifier
  packages in its family: it carries its own copy of every helper it uses.
- **Strict.** Built with `-std=c11 -Wall -Wextra -Wpedantic -Werror -Wconversion -Wsign-conversion`, and tested under AddressSanitizer and UndefinedBehaviorSanitizer; byte-level ASCII tests, as the Rust crate's.
- **No allocation in the common case.** The compact form is built in a 256-byte stack buffer; only a compact form longer than that (far beyond any identifier) is built on the heap, so even a very long string gets exactly the Rust crate's answer.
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
make test    # unit tests, worked examples, README examples, sanitizer run
make clean
```

## References

- [National identification number — Estonia](https://en.wikipedia.org/wiki/National_identification_number#Estonia)
- [Specification](spec/index.md)
- Lily Design System `eesti-isikukood-input` and `eesti-isikukood-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
