# PublicProjects.EestiIsikukood

Validate the **Personal Identification Code (IK)** of **Estonia** — Isikukood (IK) (Eesti) — in C#.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The C# twin of the Rust crate [`eesti-isikukood`](https://github.com/publicprojects-io/eesti-isikukood/tree/main/implementations/rust): same rules, same results.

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
dotnet add package PublicProjects.EestiIsikukood
```

The package targets .NET 8 or later. Everything is in the `PublicProjects` namespace, under names unique to this identifier, so it can be used alongside the other identifier packages of this family.

## Quick start

```csharp
using PublicProjects;

// A well-formed value passes.
EestiIsikukood.Validate("37605030299"); // null
EestiIsikukood.IsValid("37605030299"); // true

// A malformed value fails with the rule it broke.
EestiIsikukood.Validate("\u00a77605030299"); // EestiIsikukoodError.Characters
```

## Tutorial

### 1. Validate what the user typed

```csharp
using PublicProjects;
using Xunit;

var typed = "37605030299";
if (EestiIsikukood.Validate(typed) is null)
{
    // Accept the value.
}
Assert.True(EestiIsikukood.IsValid(typed));
```

### 2. Tell the user what is wrong

```csharp
using PublicProjects;
using Xunit;

static string Message(EestiIsikukoodError error) => error switch
{
        EestiIsikukoodError.Characters => "This number contains characters that are not allowed.",
        EestiIsikukoodError.Length => "This number has the wrong number of characters.",
        EestiIsikukoodError.Checksum => "This number looks mistyped: its check digit does not match.",
        EestiIsikukoodError.Date => "The date of birth in this number is not a real date.",
        EestiIsikukoodError.Structure => "This number does not follow the issuing rules.",
    _ => "This number is not valid.",
};

var error = EestiIsikukood.Validate("\u00a77605030299");
Assert.Equal("This number contains characters that are not allowed.", error is { } e ? Message(e) : "");
```

### 3. Keep the validated value

```csharp
using PublicProjects;
using Xunit;

static string Record(EestiIsikukood id) => $"stored {id.Value.Length} characters";

var id = EestiIsikukood.Parse("37605030299");
Assert.Equal("37605030299", id.Value);
Assert.Equal("stored 11 characters", Record(id));
```

### 4. Normalize before storing

```csharp
using PublicProjects;
using Xunit;

Assert.Equal("37605030299", EestiIsikukood.Compact("37605030299"));
```

### 5. Check many values at once

```csharp
using PublicProjects;
using Xunit;

string[] inputs = ["37605030299", "\u00a77605030299", ""];
var accepted = inputs.Where(EestiIsikukood.IsValid).ToArray();
Assert.Equal(new[] { "37605030299" }, accepted);

var problems = inputs.Select(EestiIsikukood.Validate).Where(error => error is not null).ToArray();
Assert.Equal(2, problems.Length);
```

### 6. Catch an invalid value

```csharp
using PublicProjects;
using Xunit;

var thrown = Assert.Throws<EestiIsikukoodException>(() => EestiIsikukood.Parse("\u00a77605030299"));
Assert.Equal(EestiIsikukoodError.Characters, thrown.Error);
Assert.False(EestiIsikukood.TryParse("\u00a77605030299", out _));
```

## Examples

Every row below is a test in this package.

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

## Format

11 digits in the form GYYMMDDSSSC: G is sex and century (odd male, even female; 1-2 19th c., 3-4 20th c., 5-6 21st c.), SSS distinguishes persons born the same day, C is a checksum.

## Validation rules

Eleven digits: a century-and-sex digit (1 to 8), YYMMDD, a serial and a check digit from weights 1 2 3 4 5 6 7 8 9 1 modulo 11, or, when that is 10, weights 3 4 5 6 7 8 9 1 2 3 (and 0 if that is 10 too).

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `EestiIsikukoodError.Characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `3760503029x` |
| `EestiIsikukoodError.Length` | too few or too many characters once separators are removed | `3760503029` |
| `EestiIsikukoodError.Structure` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `07605030299` |
| `EestiIsikukoodError.Date` | the embedded date of birth is not a real calendar date | `37613030299` |
| `EestiIsikukoodError.Checksum` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `37605030298` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `EestiIsikukood.Validate(string) : EestiIsikukoodError?` | Check a value; on failure, name the rule it broke. |
| `EestiIsikukood.IsValid(string?) : bool` | Check a value when only yes or no matters. |
| `EestiIsikukood.Compact(string) : string` | The normalized form that is validated and stored. |
| `EestiIsikukood` | A validated value: `Parse` (throws), `TryParse`, `Value`, `ToString`, equality; implements `IParsable`. |
| `EestiIsikukoodError` | `Characters`, `Length`, `Checksum`, `Date`, `Structure`. |
| `EestiIsikukood.Describe(EestiIsikukoodError) : string` | A fixed description of each error kind. |
| `EestiIsikukoodException` | Thrown by `Parse`; `Error` names the rule. Extends `FormatException`. |

A null string is a programming error, not invalid data: `Validate`, `Compact` and `Parse` throw `ArgumentNullException`, while `IsValid` and `TryParse` return false. Full documentation is in the XML documentation comments.

## Design

- **Specification first.** [spec/index.md](spec/index.md) is the contract. A change to a rule
  changes the spec, the code, the XML documentation and the tests together.
- **Report, never repair.** Invalid input is reported, not corrected.
- **Total.** Validation returns for every string, including empty strings and any Unicode. A
  test feeds it multi-byte characters at every position.
- **Standalone.** No runtime dependencies, and no code shared with the other identifier
  packages in its family: it carries its own copy of every helper it uses.
- **Strict.** Nullable reference types, warnings as errors, and the recommended .NET analyzers; trimming- and AOT-compatible.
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
dotnet test     # unit tests, worked examples and the README examples
dotnet pack -c Release
```

## References

- [National identification number — Estonia](https://en.wikipedia.org/wiki/National_identification_number#Estonia)
- [Specification](spec/index.md)
- Lily Design System `eesti-isikukood-input` and `eesti-isikukood-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
