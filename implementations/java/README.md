# eesti-isikukood-with-java

Validate the **Personal Identification Code (IK)** of **Estonia** — Isikukood (IK) (Eesti) — in Java.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Java twin of the Rust crate [`eesti-isikukood`](https://github.com/publicprojects-io/eesti-isikukood/tree/main/implementations/rust): same rules, same results.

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

Maven:

```xml
<dependency>
  <groupId>io.publicprojects</groupId>
  <artifactId>eesti-isikukood-with-java</artifactId>
  <version>0.1.0</version>
</dependency>
```

Gradle:

```kotlin
implementation("io.publicprojects:eesti-isikukood-with-java:0.1.0")
```

The package needs Java 17 or later. Its Java package is `io.publicprojects.eesti_isikukood` (the JPMS module has the same name), so it can be used alongside the other identifier packages of this family.

## Quick start

```java
import io.publicprojects.eesti_isikukood.EestiIsikukood;

// A well-formed value passes.
EestiIsikukood.validate("37605030299"); // Optional.empty
EestiIsikukood.isValid("37605030299"); // true

// A malformed value fails with the rule it broke.
EestiIsikukood.validate("\u00a77605030299"); // Optional[CHARACTERS]
```

## Tutorial

### 1. Validate what the user typed

```java
import io.publicprojects.eesti_isikukood.EestiIsikukood;
import io.publicprojects.eesti_isikukood.ErrorKind;
import io.publicprojects.eesti_isikukood.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

String typed = "37605030299";
if (EestiIsikukood.validate(typed).isEmpty()) {
    // Accept the value.
}
assertTrue(EestiIsikukood.isValid(typed));
```

### 2. Tell the user what is wrong

```java
import io.publicprojects.eesti_isikukood.EestiIsikukood;
import io.publicprojects.eesti_isikukood.ErrorKind;
import io.publicprojects.eesti_isikukood.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

java.util.function.Function<ErrorKind, String> message = error -> switch (error) {
        case CHARACTERS -> "This number contains characters that are not allowed.";
        case LENGTH -> "This number has the wrong number of characters.";
        case CHECKSUM -> "This number looks mistyped: its check digit does not match.";
        case DATE -> "The date of birth in this number is not a real date.";
        case STRUCTURE -> "This number does not follow the issuing rules.";
};

Optional<ErrorKind> error = EestiIsikukood.validate("\u00a77605030299");
assertEquals("This number contains characters that are not allowed.", error.map(message).orElse(""));
```

### 3. Keep the validated value

```java
import io.publicprojects.eesti_isikukood.EestiIsikukood;
import io.publicprojects.eesti_isikukood.ErrorKind;
import io.publicprojects.eesti_isikukood.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

EestiIsikukood id = EestiIsikukood.parse("37605030299");
assertEquals("37605030299", id.value());
assertEquals("stored 11 characters", "stored " + id.value().length() + " characters");
```

### 4. Normalize before storing

```java
import io.publicprojects.eesti_isikukood.EestiIsikukood;
import io.publicprojects.eesti_isikukood.ErrorKind;
import io.publicprojects.eesti_isikukood.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

assertEquals("37605030299", EestiIsikukood.compact("37605030299"));
```

### 5. Check many values at once

```java
import io.publicprojects.eesti_isikukood.EestiIsikukood;
import io.publicprojects.eesti_isikukood.ErrorKind;
import io.publicprojects.eesti_isikukood.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

List<String> inputs = List.of("37605030299", "\u00a77605030299", "");
List<String> accepted = inputs.stream().filter(EestiIsikukood::isValid).toList();
assertEquals(List.of("37605030299"), accepted);

long problems = inputs.stream().map(EestiIsikukood::validate).filter(Optional::isPresent).count();
assertEquals(2, problems);
```

### 6. Catch an invalid value

```java
import io.publicprojects.eesti_isikukood.EestiIsikukood;
import io.publicprojects.eesti_isikukood.ErrorKind;
import io.publicprojects.eesti_isikukood.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

IdentifierException thrown = assertThrows(IdentifierException.class, () -> EestiIsikukood.parse("\u00a77605030299"));
assertEquals(ErrorKind.CHARACTERS, thrown.kind());
assertTrue(EestiIsikukood.tryParse("\u00a77605030299").isEmpty());
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `37605030299` | `Optional.empty()` |
| `37605030298` | `Optional.of(ErrorKind.CHECKSUM)` |
| `07605030299` | `Optional.of(ErrorKind.STRUCTURE)` |
| `97605030299` | `Optional.of(ErrorKind.STRUCTURE)` |
| `37613030299` | `Optional.of(ErrorKind.DATE)` |
| `3760503029` | `Optional.of(ErrorKind.LENGTH)` |
| `3760503029x` | `Optional.of(ErrorKind.CHARACTERS)` |
| `50002290013` | `Optional.empty()` |
| `37605030064` | `Optional.empty()` |
| `30001010060` | `Optional.empty()` |
| `10002290013` | `Optional.of(ErrorKind.DATE)` |
| `37605030290` | `Optional.of(ErrorKind.CHECKSUM)` |
| `§7605030299` | `Optional.of(ErrorKind.CHARACTERS)` |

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
| `EestiIsikukood.validate(String) : Optional<ErrorKind>` | Check a value; on failure, name the rule it broke. |
| `EestiIsikukood.isValid(String) : boolean` | Check a value when only yes or no matters. |
| `EestiIsikukood.compact(String) : String` | The normalized form that is validated and stored. |
| `EestiIsikukood` | A validated value: `parse` (throws), `tryParse` (returns `Optional`), `value`, `toString`, `equals`, `hashCode`, `compareTo`. |
| `ErrorKind` | `CHARACTERS`, `LENGTH`, `CHECKSUM`, `DATE`, `STRUCTURE`; `description()` gives a fixed description. |
| `IdentifierException` | Thrown by `parse`; `kind()` names the rule. Extends `IllegalArgumentException`. |

A null string is a programming error, not invalid data: every method throws `NullPointerException` for it. Full documentation is in the Javadoc.

## Design

- **Specification first.** [spec/index.md](spec/index.md) is the contract. A change to a rule
  changes the spec, the code, the Javadoc and the tests together.
- **Report, never repair.** Invalid input is reported, not corrected.
- **Total.** Validation returns for every string, including empty strings and any Unicode. A
  test feeds it multi-byte characters at every position.
- **Standalone.** No runtime dependencies, and no code shared with the other identifier
  packages in its family: it carries its own copy of every helper it uses.
- **Strict.** Compiled with `-Xlint:all -Werror`; the class is final and immutable.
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
mvn verify        # compile with all lint warnings as errors, then run the tests
mvn javadoc:javadoc
```

## References

- [National identification number — Estonia](https://en.wikipedia.org/wiki/National_identification_number#Estonia)
- [Specification](spec/index.md)
- Lily Design System `eesti-isikukood-input` and `eesti-isikukood-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
