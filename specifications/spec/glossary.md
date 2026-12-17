---
title: "Glossary: Personal Identification Code (IK) (Estonia)"
identifier: eesti-isikukood
version: 0.1.1
status: accepted
---

# Glossary: Personal Identification Code (IK) (Estonia)

| Term | Meaning |
|---|---|
| ASCII digit | One of the characters `0` to `9` (U+0030 to U+0039). No other Unicode digit counts. |
| ASCII upper-case letter | One of the characters `A` to `Z` (U+0041 to U+005A). |
| Check digit | A digit (or letter) computed from the other characters, so that most typing mistakes are detected. |
| Compact form | The value after normalization by `compact`: separators removed. It is what `validate` reads and what a validated value holds. |
| Conformance | An implementation conforms when it meets every MUST of the requirements and passes every test vector. |
| Error kind | One of `Characters`, `Length`, `Checksum`, `Date`, `Structure`: the reason a value is invalid. |
| Inspection | Verification by reading the code and documentation rather than by running a test. |
| Length | The number of UTF-8 bytes of a string; equal to its number of characters when it is ASCII. |
| Personal Identification Code (IK) | The identifier this specification is about; natively Isikukood (IK). |
| Reference implementation | The Rust crate `eesti-isikukood`, which this specification is written from and checked against. |
| RFC 2119 key words | MUST, MUST NOT, SHOULD, SHOULD NOT, MAY, with the meanings of RFC 2119 and RFC 8174 when in capitals. |
| Separator | A character removed by normalization: space, full stop `.`, hyphen-minus `-`, solidus `/`. |
| Test vector | An input with its expected result and compact form (TV-n), or an input with its compact form (CV-n). |
| Valid | Accepted by `validate`: well formed. Not the same as issued, current or belonging to a person. |
