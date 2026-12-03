# Personal Identification Code (IK) (Estonia)

Validate the **Personal Identification Code (IK)** of **Estonia** — Isikukood (IK) (Eesti) across
15 programming languages, backed by a single language-neutral specification.

## At a glance

| | |
|---|---|
| Country | Estonia (Eesti), ISO 3166 code `EE` |
| Identifier | Personal Identification Code (IK) |
| Native name | Isikukood (IK) |
| Example | `37605030299` (compact form `37605030299`) |
| Check digit | yes, verified by every package |
| Error kinds reported | `Characters`, `Length`, `Structure`, `Date`, `Checksum` |

Eleven digits in the form GYYMMDDSSSC: G encodes sex and century of birth (1–2 for the 19th century, 3–4 for the 20th, 5–6 for the 21st, with odd numbers male and even female); YYMMDD is the date of birth; SSS is a serial number; and C is a Modulus-11 check digit.

**Where to find it:** Estonian ID card (ID-kaart), passport, residence permit, driving licence, and digital signing services such as Smart-ID and Mobiil-ID.

## Format and validation rules

**Format:** 11 digits in the form GYYMMDDSSSC: G is sex and century (odd male, even female; 1-2 19th c., 3-4 20th c., 5-6 21st c.), SSS distinguishes persons born the same day, C is a checksum.

**Rules:** Eleven digits: a century-and-sex digit (1 to 8), YYMMDD, a serial and a check digit from weights 1 2 3 4 5 6 7 8 9 1 modulo 11, or, when that is 10, weights 3 4 5 6 7 8 9 1 2 3 (and 0 if that is 10 too).

Validation is not verification: a valid value is well formed, not proof that the identifier was
issued or belongs to a particular person.

## Specification

- [Language-neutral specification](../specifications/eesti-isikukood-with-specifications/spec/index.md)
- [Algorithm (pseudocode)](../specifications/eesti-isikukood-with-specifications/spec/algorithm.md)
- [Test vectors (JSON)](../specifications/eesti-isikukood-with-specifications/test-vectors.json)
- [National identification number — Estonia](https://en.wikipedia.org/wiki/National_identification_number#Estonia)

## Implementations

Every package is standalone, has zero runtime dependencies, and agrees with the Rust reference
crate on every input:

| Language | Package | Documentation | Package spec |
|---|---|---|---|
| C | [`eesti-isikukood-c`](eesti-isikukood-c/) | [README](eesti-isikukood-c/README.md) | [spec](eesti-isikukood-c/spec/index.md) |
| C++ | [`eesti-isikukood-cpp`](eesti-isikukood-cpp/) | [README](eesti-isikukood-cpp/README.md) | [spec](eesti-isikukood-cpp/spec/index.md) |
| C# | [`eesti-isikukood-csharp`](eesti-isikukood-csharp/) | [README](eesti-isikukood-csharp/README.md) | [spec](eesti-isikukood-csharp/spec/index.md) |
| Elixir | [`eesti-isikukood-elixir`](eesti-isikukood-elixir/) | [README](eesti-isikukood-elixir/README.md) | [spec](eesti-isikukood-elixir/spec/index.md) |
| Go | [`eesti-isikukood-go`](eesti-isikukood-go/) | [README](eesti-isikukood-go/README.md) | [spec](eesti-isikukood-go/spec/index.md) |
| Java | [`eesti-isikukood-java`](eesti-isikukood-java/) | [README](eesti-isikukood-java/README.md) | [spec](eesti-isikukood-java/spec/index.md) |
| JavaScript | [`eesti-isikukood-javascript`](eesti-isikukood-javascript/) | [README](eesti-isikukood-javascript/README.md) | [spec](eesti-isikukood-javascript/spec/index.md) |
| Kotlin | [`eesti-isikukood-kotlin`](eesti-isikukood-kotlin/) | [README](eesti-isikukood-kotlin/README.md) | [spec](eesti-isikukood-kotlin/spec/index.md) |
| PHP | [`eesti-isikukood-php`](eesti-isikukood-php/) | [README](eesti-isikukood-php/README.md) | [spec](eesti-isikukood-php/spec/index.md) |
| Python | [`eesti-isikukood-python`](eesti-isikukood-python/) | [README](eesti-isikukood-python/README.md) | [spec](eesti-isikukood-python/spec/index.md) |
| Ruby | [`eesti-isikukood-ruby`](eesti-isikukood-ruby/) | [README](eesti-isikukood-ruby/README.md) | [spec](eesti-isikukood-ruby/spec/index.md) |
| Rust | [`eesti-isikukood-rust`](eesti-isikukood-rust/) | [README](eesti-isikukood-rust/README.md) | [spec](eesti-isikukood-rust/spec/index.md) |
| Swift | [`eesti-isikukood-swift`](eesti-isikukood-swift/) | [README](eesti-isikukood-swift/README.md) | [spec](eesti-isikukood-swift/spec/index.md) |
| TypeScript | [`eesti-isikukood-typescript`](eesti-isikukood-typescript/) | [README](eesti-isikukood-typescript/README.md) | [spec](eesti-isikukood-typescript/spec/index.md) |
| Zig | [`eesti-isikukood-zig`](eesti-isikukood-zig/) | [README](eesti-isikukood-zig/README.md) | [spec](eesti-isikukood-zig/spec/index.md) |

## Privacy and security

A national identifier is personal data. Validate it at the point of entry, store it only where
needed, and keep it out of logs, URLs, analytics, and error messages. None of these packages log,
store, or transmit input, and their errors carry no part of the rejected value.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](../LICENSE.md).
