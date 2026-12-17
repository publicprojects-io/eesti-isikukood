# eesti-isikukood-with-go

Validate the **Personal Identification Code (IK)** of **Estonia** — Isikukood (IK) (Eesti) — in Go.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Go twin of the Rust crate [`eesti-isikukood`](https://github.com/publicprojects-io/eesti-isikukood/tree/main/implementations/rust): same rules, same results.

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
go get github.com/publicprojects-io/eesti-isikukood/implementations/go
```

The module needs Go 1.22 or later. Import it as `eesti_isikukood "github.com/publicprojects-io/eesti-isikukood/implementations/go"`.

## Quick start

```go
// A well-formed value passes.
eesti_isikukood.Validate("37605030299") // nil
eesti_isikukood.IsValid("37605030299") // true

// A malformed value fails with the rule it broke.
errors.Is(eesti_isikukood.Validate("§7605030299"), eesti_isikukood.Characters) // true
```

## Tutorial

### 1. Validate what the user typed

```go
package main

import (
	"fmt"

	eesti_isikukood "github.com/publicprojects-io/eesti-isikukood/implementations/go"
)

func main() {
	typed := "37605030299"
	if err := eesti_isikukood.Validate(typed); err == nil {
		// Accept the value.
		fmt.Println("accepted")
	}
	// Output:
	// accepted
}
```

### 2. Tell the user what is wrong

```go
package main

import (
	"errors"
	"fmt"

	eesti_isikukood "github.com/publicprojects-io/eesti-isikukood/implementations/go"
)

func main() {
	message := func(err error) string {
		switch {
		case errors.Is(err, eesti_isikukood.Characters):
			return "This number contains characters that are not allowed."
		case errors.Is(err, eesti_isikukood.Length):
			return "This number has the wrong number of characters."
		case errors.Is(err, eesti_isikukood.Checksum):
			return "This number looks mistyped: its check digit does not match."
		case errors.Is(err, eesti_isikukood.Date):
			return "The date of birth in this number is not a real date."
		case errors.Is(err, eesti_isikukood.Structure):
			return "This number does not follow the issuing rules."
		}
		return "This number is not valid."
	}

	fmt.Println(message(eesti_isikukood.Validate("§7605030299")))
	// Output:
	// This number contains characters that are not allowed.
}
```

### 3. Keep the validated value

```go
package main

import (
	"fmt"

	eesti_isikukood "github.com/publicprojects-io/eesti-isikukood/implementations/go"
)

func main() {
	id, err := eesti_isikukood.Parse("37605030299")
	if err != nil {
		panic(err)
	}
	fmt.Println(id)
	fmt.Printf("stored %d characters\n", len(id.String()))
	// Output:
	// 37605030299
	// stored 11 characters
}
```

### 4. Normalize before storing

```go
package main

import (
	"fmt"

	eesti_isikukood "github.com/publicprojects-io/eesti-isikukood/implementations/go"
)

func main() {
	fmt.Println(eesti_isikukood.Compact("37605030299"))
	// Output:
	// 37605030299
}
```

### 5. Check many values at once

```go
package main

import (
	"fmt"

	eesti_isikukood "github.com/publicprojects-io/eesti-isikukood/implementations/go"
)

func main() {
	inputs := []string{"37605030299", "§7605030299", ""}
	var accepted []string
	problems := 0
	for _, value := range inputs {
		if eesti_isikukood.IsValid(value) {
			accepted = append(accepted, value)
		} else {
			problems++
		}
	}
	fmt.Println(len(accepted), problems)
	// Output:
	// 1 2
}
```

### 6. Catch an invalid value

```go
package main

import (
	"errors"
	"fmt"

	eesti_isikukood "github.com/publicprojects-io/eesti-isikukood/implementations/go"
)

func main() {
	_, err := eesti_isikukood.Parse("§7605030299")
	var kind eesti_isikukood.ErrorKind
	fmt.Println(errors.As(err, &kind), kind == eesti_isikukood.Characters)
	fmt.Println(err)
	// Output:
	// true true
	// characters that cannot appear in this identifier
}
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `37605030299` | `nil` |
| `37605030298` | `eesti_isikukood.Checksum` |
| `07605030299` | `eesti_isikukood.Structure` |
| `97605030299` | `eesti_isikukood.Structure` |
| `37613030299` | `eesti_isikukood.Date` |
| `3760503029` | `eesti_isikukood.Length` |
| `3760503029x` | `eesti_isikukood.Characters` |
| `50002290013` | `nil` |
| `37605030064` | `nil` |
| `30001010060` | `nil` |
| `10002290013` | `eesti_isikukood.Date` |
| `37605030290` | `eesti_isikukood.Checksum` |
| `§7605030299` | `eesti_isikukood.Characters` |

## Format

11 digits in the form GYYMMDDSSSC: G is sex and century (odd male, even female; 1-2 19th c., 3-4 20th c., 5-6 21st c.), SSS distinguishes persons born the same day, C is a checksum.

## Validation rules

Eleven digits: a century-and-sex digit (1 to 8), YYMMDD, a serial and a check digit from weights 1 2 3 4 5 6 7 8 9 1 modulo 11, or, when that is 10, weights 3 4 5 6 7 8 9 1 2 3 (and 0 if that is 10 too).

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `Characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `3760503029x` |
| `Length` | too few or too many characters once separators are removed | `3760503029` |
| `Structure` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `07605030299` |
| `Date` | the embedded date of birth is not a real calendar date | `37613030299` |
| `Checksum` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `37605030298` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `Validate(value string) error` | Check a value; on failure, return the `ErrorKind` of the rule it broke. |
| `IsValid(value string) bool` | Check a value when only yes or no matters. |
| `Compact(value string) string` | The normalized form that is validated and stored. |
| `EestiIsikukood` | A validated value: `Parse` (returns an error), `String`, `MarshalText`, `UnmarshalText`; comparable with `==`. |
| `ErrorKind` | `Characters`, `Length`, `Checksum`, `Date`, `Structure`; implements `error`, so `errors.Is` and `errors.As` work. |

Every exported function is total over strings: none panics. Full documentation is in the Go doc comments (`go doc`).

## Design

- **Specification first.** [spec/index.md](spec/index.md) is the contract. A change to a rule
  changes the spec, the code, the Go doc comments and the tests together.
- **Report, never repair.** Invalid input is reported, not corrected.
- **Total.** Validation returns for every string, including empty strings and any Unicode. A
  test feeds it multi-byte characters at every position.
- **Standalone.** No runtime dependencies, and no code shared with the other identifier
  packages in its family: it carries its own copy of every helper it uses.
- **Strict.** `go vet` clean; byte-level ASCII tests, as the Rust crate's.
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
go test ./...   # unit tests, worked examples and the README examples
go vet ./...
```

## References

- [National identification number — Estonia](https://en.wikipedia.org/wiki/National_identification_number#Estonia)
- [Specification](spec/index.md)
- Lily Design System `eesti-isikukood-input` and `eesti-isikukood-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
