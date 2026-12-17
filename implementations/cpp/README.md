# eesti-isikukood-with-cpp

Validate the **Personal Identification Code (IK)** of **Estonia** — Isikukood (IK) (Eesti) — in C++.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The C++ twin of the Rust crate [`eesti-isikukood`](https://github.com/publicprojects-io/eesti-isikukood/tree/main/implementations/rust): same rules, same results.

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

The library is a single header, `include/publicprojects/eesti_isikukood.hpp`: copy it into your
project, or let CMake fetch it and link the target `publicprojects::eesti_isikukood`:

```cmake
include(FetchContent)
FetchContent_Declare(eesti_isikukood
  GIT_REPOSITORY https://github.com/publicprojects-io/eesti-isikukood.git
  GIT_TAG implementations/cpp/v0.1.1
  SOURCE_SUBDIR implementations/cpp)
FetchContent_MakeAvailable(eesti_isikukood)
target_link_libraries(your_target PRIVATE publicprojects::eesti_isikukood)
```

After `cmake --install`, `find_package(eesti_isikukood CONFIG REQUIRED)` provides the same target.

The library needs C++17 or later and only the standard library. Include it as `#include <publicprojects/eesti_isikukood.hpp>`; everything is in the namespace `publicprojects::eesti_isikukood`, so it can be used alongside the other identifier libraries of this family.

## Quick start

```cpp
#include <publicprojects/eesti_isikukood.hpp>

namespace id = publicprojects::eesti_isikukood;

// A well-formed value passes.
id::validate("37605030299"); // std::nullopt
id::is_valid("37605030299"); // true

// A malformed value fails with the rule it broke.
id::validate("§7605030299"); // id::error_kind::characters
```

## Tutorial

### 1. Validate what the user typed

```cpp
#include <publicprojects/eesti_isikukood.hpp>

#include <cassert>
#include <string>
#include <string_view>
#include <vector>

namespace id = publicprojects::eesti_isikukood;

int main() {
    const std::string typed = "37605030299";
    if (const auto error = id::validate(typed); !error) {
        // No rule is broken: accept the value.
    }
    assert(id::is_valid(typed));
}
```

### 2. Tell the user what is wrong

```cpp
#include <publicprojects/eesti_isikukood.hpp>

#include <cassert>
#include <string>
#include <string_view>
#include <vector>

namespace id = publicprojects::eesti_isikukood;

int main() {
    const auto message = [](id::error_kind error) -> std::string_view {
        switch (error) {
        case id::error_kind::characters:
            return "This number contains characters that are not allowed.";
        case id::error_kind::length:
            return "This number has the wrong number of characters.";
        case id::error_kind::checksum:
            return "This number looks mistyped: its check digit does not match.";
        case id::error_kind::date:
            return "The date of birth in this number is not a real date.";
        case id::error_kind::structure:
            return "This number does not follow the issuing rules.";
        }
        return "This number is not valid.";
    };

    const auto error = id::validate("§7605030299");
    assert(error && message(*error) == "This number contains characters that are not allowed.");
}
```

### 3. Keep the validated value

```cpp
#include <publicprojects/eesti_isikukood.hpp>

#include <cassert>
#include <string>
#include <string_view>
#include <vector>

namespace id = publicprojects::eesti_isikukood;

int main() {
    const id::identifier parsed = id::identifier::parse("37605030299");
    assert(parsed.value() == "37605030299");
    assert(parsed.value().size() == 11);
}
```

### 4. Normalize before storing

```cpp
#include <publicprojects/eesti_isikukood.hpp>

#include <cassert>
#include <string>
#include <string_view>
#include <vector>

namespace id = publicprojects::eesti_isikukood;

int main() {
    assert(id::compact("37605030299") == "37605030299");
}
```

### 5. Check many values at once

```cpp
#include <publicprojects/eesti_isikukood.hpp>

#include <cassert>
#include <string>
#include <string_view>
#include <vector>

namespace id = publicprojects::eesti_isikukood;

int main() {
    const std::vector<std::string> inputs = {"37605030299", "§7605030299", ""};
    std::vector<std::string> accepted;
    int problems = 0;
    for (const std::string& value : inputs) {
        if (id::is_valid(value)) {
            accepted.push_back(value);
        } else {
            ++problems;
        }
    }
    assert(accepted.size() == 1 && accepted[0] == "37605030299");
    assert(problems == 2);
}
```

### 6. Catch an invalid value

```cpp
#include <publicprojects/eesti_isikukood.hpp>

#include <cassert>
#include <string>
#include <string_view>
#include <vector>

namespace id = publicprojects::eesti_isikukood;

int main() {
    try {
        static_cast<void>(id::identifier::parse("§7605030299"));
        assert(false && "parse accepted an invalid value");
    } catch (const id::identifier_error& e) {
        assert(e.kind() == id::error_kind::characters);
        assert(std::string_view(e.what()) == "characters that cannot appear in this identifier");
    }
    assert(!id::identifier::try_parse("§7605030299"));
}
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `37605030299` | `std::nullopt` |
| `37605030298` | `error_kind::checksum` |
| `07605030299` | `error_kind::structure` |
| `97605030299` | `error_kind::structure` |
| `37613030299` | `error_kind::date` |
| `3760503029` | `error_kind::length` |
| `3760503029x` | `error_kind::characters` |
| `50002290013` | `std::nullopt` |
| `37605030064` | `std::nullopt` |
| `30001010060` | `std::nullopt` |
| `10002290013` | `error_kind::date` |
| `37605030290` | `error_kind::checksum` |
| `§7605030299` | `error_kind::characters` |

## Format

11 digits in the form GYYMMDDSSSC: G is sex and century (odd male, even female; 1-2 19th c., 3-4 20th c., 5-6 21st c.), SSS distinguishes persons born the same day, C is a checksum.

## Validation rules

Eleven digits: a century-and-sex digit (1 to 8), YYMMDD, a serial and a check digit from weights 1 2 3 4 5 6 7 8 9 1 modulo 11, or, when that is 10, weights 3 4 5 6 7 8 9 1 2 3 (and 0 if that is 10 too).

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `error_kind::characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `3760503029x` |
| `error_kind::length` | too few or too many characters once separators are removed | `3760503029` |
| `error_kind::structure` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `07605030299` |
| `error_kind::date` | the embedded date of birth is not a real calendar date | `37613030299` |
| `error_kind::checksum` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `37605030298` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `validate(std::string_view) -> std::optional<error_kind>` | Check a value; on failure, name the rule it broke. |
| `is_valid(std::string_view) -> bool` | Check a value when only yes or no matters. |
| `compact(std::string_view) -> std::string` | The normalized form that is validated and stored. |
| `identifier` | A validated value: `parse` (throws), `try_parse` (returns `std::optional`), `value`, `==`, `!=`, `<`, `<=`, `>`, `>=`, `std::hash`. |
| `error_kind` | `characters`, `length`, `checksum`, `date`, `structure`; `describe(error_kind)` gives a fixed description. |
| `identifier_error` | Thrown by `identifier::parse`; derives from `std::invalid_argument`; `kind()` names the rule broken. |

Every function is total over strings: only `identifier::parse` throws, and only `identifier_error` (or `std::bad_alloc`). The input is read as bytes, as Rust reads a `&str`; UTF-8 is expected but never required. Full documentation is in the header's Doxygen comments.

## Design

- **Specification first.** [spec/index.md](spec/index.md) is the contract. A change to a rule
  changes the spec, the code, the Doxygen comments and the tests together.
- **Report, never repair.** Invalid input is reported, not corrected.
- **Total.** Validation returns for every string, including empty strings and any Unicode. A
  test feeds it multi-byte characters at every position.
- **Standalone.** No runtime dependencies, and no code shared with the other identifier
  packages in its family: it carries its own copy of every helper it uses.
- **Header-only.** One header, no dependencies beyond the C++17 standard library, no macros, no global state; private helpers live in the namespace `detail`.
- **Strict.** Built and tested with `-Wall -Wextra -Wpedantic -Werror -Wconversion -Wsign-conversion -Wshadow`, and again under AddressSanitizer and UndefinedBehaviorSanitizer; byte-level ASCII tests that never consult the locale, as the Rust crate's.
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
make test   # strict warnings, then AddressSanitizer and UBSan; unit tests, worked examples and the README examples
cmake -S . -B build/cmake && cmake --build build/cmake && ctest --test-dir build/cmake
```

## References

- [National identification number — Estonia](https://en.wikipedia.org/wiki/National_identification_number#Estonia)
- [Specification](spec/index.md)
- Lily Design System `eesti-isikukood-input` and `eesti-isikukood-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
