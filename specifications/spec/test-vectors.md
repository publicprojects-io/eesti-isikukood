---
title: "Test vectors: Personal Identification Code (IK) (Estonia)"
identifier: eesti-isikukood
version: 0.1.1
status: accepted
---

# Test vectors: Personal Identification Code (IK) (Estonia)

Every row is a test that an implementation MUST pass ([REQ-30](requirements.md#req-30),
[REQ-31](requirements.md#req-31)). The same vectors are in
[test-vectors.json](../test-vectors.json). Each comes from the reference implementation's
documentation and tests and is checked against it. Inputs are shown in backticks;
"(empty string)" is the empty string, and `\|` stands for a vertical bar.

## Worked examples

`Expected` is `Ok` (valid) or the error kind `validate(input)` reports. `Compact form` is
`compact(input)`.

| ID | Input | Expected | Compact form |
|---|---|---|---|
| <a id="tv-1"></a>TV-1 | `37605030299` | `Ok` | `37605030299` |
| <a id="tv-2"></a>TV-2 | `37605030298` | `Checksum` | `37605030298` |
| <a id="tv-3"></a>TV-3 | `07605030299` | `Structure` | `07605030299` |
| <a id="tv-4"></a>TV-4 | `97605030299` | `Structure` | `97605030299` |
| <a id="tv-5"></a>TV-5 | `37613030299` | `Date` | `37613030299` |
| <a id="tv-6"></a>TV-6 | `3760503029` | `Length` | `3760503029` |
| <a id="tv-7"></a>TV-7 | `3760503029x` | `Characters` | `3760503029x` |
| <a id="tv-8"></a>TV-8 | `50002290013` | `Ok` | `50002290013` |
| <a id="tv-9"></a>TV-9 | `37605030064` | `Ok` | `37605030064` |
| <a id="tv-10"></a>TV-10 | `30001010060` | `Ok` | `30001010060` |
| <a id="tv-11"></a>TV-11 | `10002290013` | `Date` | `10002290013` |
| <a id="tv-12"></a>TV-12 | `37605030290` | `Checksum` | `37605030290` |
| <a id="tv-13"></a>TV-13 | `§7605030299` | `Characters` | `§7605030299` |

## Compact examples

| ID | Input | `compact(input)` |
|---|---|---|
| <a id="cv-1"></a>CV-1 | `37605030299` | `37605030299` |
