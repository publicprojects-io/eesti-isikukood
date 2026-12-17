# eesti-isikukood-with-ruby

Validate the **Personal Identification Code (IK)** of **Estonia** — Isikukood (IK) (Eesti) — in Ruby.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Ruby twin of the Rust crate [`eesti-isikukood`](https://github.com/publicprojects-io/eesti-isikukood/tree/main/implementations/rust): same rules, same results.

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
gem install publicprojects-eesti-isikukood
```

Or in a Gemfile:

```ruby
gem "publicprojects-eesti-isikukood"
```

The gem needs Ruby 3.0 or later and has no dependencies. Load it with `require "publicprojects/eesti_isikukood"`; everything lives in the module `PublicProjects::EestiIsikukood`, so gems of this family can be loaded together.

## Quick start

```ruby
require "publicprojects/eesti_isikukood"

# A well-formed value passes.
PublicProjects::EestiIsikukood.validate("37605030299") # => nil
PublicProjects::EestiIsikukood.valid?("37605030299") # => true

# A malformed value fails with the rule it broke.
PublicProjects::EestiIsikukood.validate("§7605030299") # => :characters
```

## Tutorial

### 1. Validate what the user typed

```ruby
require "publicprojects/eesti_isikukood"

typed = "37605030299"
PublicProjects::EestiIsikukood.validate(typed) # => nil
PublicProjects::EestiIsikukood.valid?(typed) # => true
```

### 2. Tell the user what is wrong

```ruby
require "publicprojects/eesti_isikukood"

messages = {
  characters: "This number contains characters that are not allowed.",
  length: "This number has the wrong number of characters.",
  checksum: "This number looks mistyped: its check digit does not match.",
  date: "The date of birth in this number is not a real date.",
  structure: "This number does not follow the issuing rules."
}

error = PublicProjects::EestiIsikukood.validate("§7605030299")
error # => :characters
messages.fetch(error) # => "This number contains characters that are not allowed."
```

### 3. Keep the validated value

```ruby
require "publicprojects/eesti_isikukood"

number = PublicProjects::EestiIsikukood::Identifier.parse("37605030299")
number.value # => "37605030299"
number.to_s # => "37605030299"
"stored #{number.value.length} characters" # => "stored 11 characters"
```

### 4. Normalize before storing

```ruby
require "publicprojects/eesti_isikukood"

PublicProjects::EestiIsikukood.compact("37605030299") # => "37605030299"
```

### 5. Check many values at once

```ruby
require "publicprojects/eesti_isikukood"

inputs = ["37605030299", "§7605030299", ""]
inputs.select { |value| PublicProjects::EestiIsikukood.valid?(value) } # => ["37605030299"]
inputs.count { |value| PublicProjects::EestiIsikukood.validate(value) } # => 2
```

### 6. Catch an invalid value

```ruby
require "publicprojects/eesti_isikukood"

error =
  begin
    PublicProjects::EestiIsikukood::Identifier.parse("§7605030299")
  rescue PublicProjects::EestiIsikukood::Error => e
    e
  end
error.kind # => :characters
error.message # => "characters that cannot appear in this identifier"
PublicProjects::EestiIsikukood.describe(:characters) # => "characters that cannot appear in this identifier"

PublicProjects::EestiIsikukood::Identifier.try_parse("§7605030299") # => nil
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `37605030299` | `nil` |
| `37605030298` | `:checksum` |
| `07605030299` | `:structure` |
| `97605030299` | `:structure` |
| `37613030299` | `:date` |
| `3760503029` | `:length` |
| `3760503029x` | `:characters` |
| `50002290013` | `nil` |
| `37605030064` | `nil` |
| `30001010060` | `nil` |
| `10002290013` | `:date` |
| `37605030290` | `:checksum` |
| `§7605030299` | `:characters` |

## Format

11 digits in the form GYYMMDDSSSC: G is sex and century (odd male, even female; 1-2 19th c., 3-4 20th c., 5-6 21st c.), SSS distinguishes persons born the same day, C is a checksum.

## Validation rules

Eleven digits: a century-and-sex digit (1 to 8), YYMMDD, a serial and a check digit from weights 1 2 3 4 5 6 7 8 9 1 modulo 11, or, when that is 10, weights 3 4 5 6 7 8 9 1 2 3 (and 0 if that is 10 too).

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `:characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `3760503029x` |
| `:length` | too few or too many characters once separators are removed | `3760503029` |
| `:structure` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `07605030299` |
| `:date` | the embedded date of birth is not a real calendar date | `37613030299` |
| `:checksum` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `37605030298` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `PublicProjects::EestiIsikukood.validate(value) -> Symbol or nil` | Check a value; on failure, name the rule it broke. |
| `PublicProjects::EestiIsikukood.valid?(value) -> true or false` | Check a value when only yes or no matters. |
| `PublicProjects::EestiIsikukood.compact(value) -> String` | The normalized form that is validated and stored. |
| `PublicProjects::EestiIsikukood.describe(kind) -> String` | A fixed description of an error kind. |
| `PublicProjects::EestiIsikukood::Identifier` | A validated, frozen value: `.parse(value)` or `.new(value)` (raise `Error`), `.try_parse(value)` (returns `nil`), `#value`, `#to_s`; `==`, `eql?`, `hash` and `<=>` use the compact form. |
| `PublicProjects::EestiIsikukood::Error` | Raised by `parse`; `#kind` names the rule (`:characters`, `:length`, `:checksum`, `:date`, `:structure`). Subclass of `ArgumentError`. |
| `PublicProjects::EestiIsikukood::KINDS` | The five error kinds, in order. |

A value that is not a `String` is a programming error, not invalid data: every function raises `TypeError` for it. Input is read as UTF-8: a string in another encoding is converted, and invalid bytes never raise (they are reported as `:characters` like any other character outside the scheme). Full documentation is in the YARD comments (`yard doc`).

## Design

- **Specification first.** [spec/index.md](spec/index.md) is the contract. A change to a rule
  changes the spec, the code, the YARD documentation comments and the tests together.
- **Report, never repair.** Invalid input is reported, not corrected.
- **Total.** Validation returns for every string, including empty strings and any Unicode. A
  test feeds it multi-byte characters at every position.
- **Standalone.** No runtime dependencies, and no code shared with the other identifier
  packages in its family: it carries its own copy of every helper it uses.
- **Strict.** Warning-free under `ruby -w`; frozen string literals; ASCII-only character tests (explicit ranges such as `[0-9]`, never `[[:digit:]]`, which accepts other scripts), as the Rust crate's byte tests.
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
rake test               # unit tests, worked examples and the README examples
ruby -wc lib/**/*.rb     # syntax and warnings
gem build *.gemspec
```

## References

- [National identification number — Estonia](https://en.wikipedia.org/wiki/National_identification_number#Estonia)
- [Specification](spec/index.md)
- Lily Design System `eesti-isikukood-input` and `eesti-isikukood-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
