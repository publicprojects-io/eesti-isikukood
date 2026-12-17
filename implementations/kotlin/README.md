# eesti-isikukood-with-kotlin

Validate the **Personal Identification Code (IK)** of **Estonia** — Isikukood (IK) (Eesti) — in Kotlin.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Kotlin twin of the Rust crate [`eesti-isikukood`](https://github.com/publicprojects-io/eesti-isikukood/tree/main/implementations/rust): same rules, same results.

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

Gradle (Kotlin DSL):

```kotlin
implementation("io.publicprojects:eesti-isikukood-with-kotlin:0.1.1")
```

Maven:

```xml
<dependency>
  <groupId>io.publicprojects</groupId>
  <artifactId>eesti-isikukood-with-kotlin</artifactId>
  <version>0.1.1</version>
</dependency>
```

The package targets the JVM, Java 17 or later, and its only runtime dependency is the Kotlin standard library. Its Kotlin package is `io.publicprojects.eesti_isikukood`, so it can be used alongside the other identifier packages of this family. It is usable from Java too: the companion functions are `@JvmStatic`.

## Quick start

```kotlin
import io.publicprojects.eesti_isikukood.EestiIsikukood

// A well-formed value passes.
EestiIsikukood.validate("37605030299") // null
EestiIsikukood.isValid("37605030299") // true

// A malformed value fails with the rule it broke.
EestiIsikukood.validate("\u00a77605030299") // ErrorKind.CHARACTERS
```

## Tutorial

### 1. Validate what the user typed

```kotlin
import io.publicprojects.eesti_isikukood.EestiIsikukood
import io.publicprojects.eesti_isikukood.ErrorKind
import io.publicprojects.eesti_isikukood.IdentifierException
import kotlin.test.*

val typed = "37605030299"
if (EestiIsikukood.validate(typed) == null) {
    // Accept the value.
}
assertTrue(EestiIsikukood.isValid(typed))
```

### 2. Tell the user what is wrong

```kotlin
import io.publicprojects.eesti_isikukood.EestiIsikukood
import io.publicprojects.eesti_isikukood.ErrorKind
import io.publicprojects.eesti_isikukood.IdentifierException
import kotlin.test.*

fun message(error: ErrorKind): String = when (error) {
    ErrorKind.CHARACTERS -> "This number contains characters that are not allowed."
    ErrorKind.LENGTH -> "This number has the wrong number of characters."
    ErrorKind.CHECKSUM -> "This number looks mistyped: its check digit does not match."
    ErrorKind.DATE -> "The date of birth in this number is not a real date."
    ErrorKind.STRUCTURE -> "This number does not follow the issuing rules."
}

val error = EestiIsikukood.validate("\u00a77605030299")
assertEquals("This number contains characters that are not allowed.", error?.let { message(it) })
```

### 3. Keep the validated value

```kotlin
import io.publicprojects.eesti_isikukood.EestiIsikukood
import io.publicprojects.eesti_isikukood.ErrorKind
import io.publicprojects.eesti_isikukood.IdentifierException
import kotlin.test.*

val id = EestiIsikukood.parse("37605030299")
assertEquals("37605030299", id.value)
assertEquals("stored 11 characters", "stored ${id.value.length} characters")
```

### 4. Normalize before storing

```kotlin
import io.publicprojects.eesti_isikukood.EestiIsikukood
import io.publicprojects.eesti_isikukood.ErrorKind
import io.publicprojects.eesti_isikukood.IdentifierException
import kotlin.test.*

assertEquals("37605030299", EestiIsikukood.compact("37605030299"))
```

### 5. Check many values at once

```kotlin
import io.publicprojects.eesti_isikukood.EestiIsikukood
import io.publicprojects.eesti_isikukood.ErrorKind
import io.publicprojects.eesti_isikukood.IdentifierException
import kotlin.test.*

val inputs = listOf("37605030299", "\u00a77605030299", "")
val accepted = inputs.filter { EestiIsikukood.isValid(it) }
assertEquals(listOf("37605030299"), accepted)

val problems = inputs.mapNotNull { EestiIsikukood.validate(it) }
assertEquals(2, problems.size)
```

### 6. Catch an invalid value

```kotlin
import io.publicprojects.eesti_isikukood.EestiIsikukood
import io.publicprojects.eesti_isikukood.ErrorKind
import io.publicprojects.eesti_isikukood.IdentifierException
import kotlin.test.*

val thrown = assertFailsWith<IdentifierException> { EestiIsikukood.parse("\u00a77605030299") }
assertEquals(ErrorKind.CHARACTERS, thrown.kind)
assertNull(EestiIsikukood.parseOrNull("\u00a77605030299"))
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `37605030299` | `null` |
| `37605030298` | `ErrorKind.CHECKSUM` |
| `07605030299` | `ErrorKind.STRUCTURE` |
| `97605030299` | `ErrorKind.STRUCTURE` |
| `37613030299` | `ErrorKind.DATE` |
| `3760503029` | `ErrorKind.LENGTH` |
| `3760503029x` | `ErrorKind.CHARACTERS` |
| `50002290013` | `null` |
| `37605030064` | `null` |
| `30001010060` | `null` |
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
| `EestiIsikukood.validate(value: String): ErrorKind?` | Check a value; on failure, name the rule it broke (`null` means valid). |
| `EestiIsikukood.isValid(value: String): Boolean` | Check a value when only yes or no matters. |
| `EestiIsikukood.compact(value: String): String` | The normalized form that is validated and stored. |
| `EestiIsikukood` | A validated value: `parse` (throws), `parseOrNull`, `value`, `toString`, `equals`, `hashCode`, `compareTo`. |
| `ErrorKind` | `CHARACTERS`, `LENGTH`, `CHECKSUM`, `DATE`, `STRUCTURE`; `description` gives a fixed description. |
| `IdentifierException` | Thrown by `parse`; `kind` names the rule. Extends `IllegalArgumentException`. |

Parameters are non-null `String`s; a Java caller passing null gets a `NullPointerException`, a programming error rather than invalid data. Full documentation is in the KDoc.

## Design

- **Specification first.** [spec/index.md](spec/index.md) is the contract. A change to a rule
  changes the spec, the code, the KDoc and the tests together.
- **Report, never repair.** Invalid input is reported, not corrected.
- **Total.** Validation returns for every string, including empty strings and any Unicode. A
  test feeds it multi-byte characters at every position.
- **Standalone.** No runtime dependencies, and no code shared with the other identifier
  packages in its family: it carries its own copy of every helper it uses.
- **Strict.** Compiled with all warnings as errors; `EestiIsikukood` is a final, immutable class (a plain class rather than a value class, so that Java callers see ordinary, unmangled method names).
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
mvn verify        # compile with all warnings (and -Wextra checks) as errors, then run the tests
```

## References

- [National identification number — Estonia](https://en.wikipedia.org/wiki/National_identification_number#Estonia)
- [Specification](spec/index.md)
- Lily Design System `eesti-isikukood-input` and `eesti-isikukood-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
