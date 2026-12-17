---
title: "Identifier: Personal Identification Code (IK) (Estonia)"
identifier: eesti-isikukood
version: 0.1.0
status: accepted
---

# Identifier: Personal Identification Code (IK) (Estonia)

| | |
|---|---|
| Country | Estonia |
| Country (native) | Eesti |
| ISO 3166 code | `EE` |
| Identifier | Personal Identification Code (IK) |
| Native name | Isikukood (IK) |
| Check digit | yes, verified by `validate` |
| Error kinds reported | `Characters`, `Length`, `Structure`, `Date`, `Checksum` |

## Description

Eleven digits in the form GYYMMDDSSSC: G encodes sex and century of birth (1–2 for the 19th century, 3–4 for the 20th, 5–6 for the 21st, with odd numbers male and even female); YYMMDD is the date of birth; SSS is a serial number; and C is a Modulus-11 check digit.

## Where it is found

Estonian ID card (ID-kaart), passport, residence permit, driving licence, and digital signing services such as Smart-ID and Mobiil-ID.

## Validation is not verification

A value that passes `validate` is well formed. Only the issuing authority can say whether it was
issued, whether it is current, and to whom it belongs.

## References

- [National identification number — Estonia](https://en.wikipedia.org/wiki/National_identification_number#Estonia)
- Lily Design System `eesti-isikukood-input` and `eesti-isikukood-view` components, whose documented format
  and validator the family follows.
- The reference implementation, the Rust crate [`eesti-isikukood`](https://github.com/publicprojects-io/eesti-isikukood/tree/main/implementations/rust).
