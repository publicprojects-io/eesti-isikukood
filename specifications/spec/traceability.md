---
title: "Traceability: Personal Identification Code (IK) (Estonia)"
identifier: eesti-isikukood
version: 0.1.0
status: accepted
---

# Traceability: Personal Identification Code (IK) (Estonia)

Each requirement of [requirements.md](requirements.md) with the way it is verified and the
vectors of [test-vectors.md](test-vectors.md) that test it. "Inspection" means the requirement
is checked by reading the implementation and its documentation.

| Requirement | Title | Verification | Vectors |
|---|---|---|---|
| <a id="req-1"></a>[REQ-1](requirements.md#req-1) | Validate | Test | [TV-1](test-vectors.md#tv-1), [TV-2](test-vectors.md#tv-2), [TV-3](test-vectors.md#tv-3), [TV-4](test-vectors.md#tv-4), [TV-5](test-vectors.md#tv-5), [TV-6](test-vectors.md#tv-6), [TV-7](test-vectors.md#tv-7), [TV-8](test-vectors.md#tv-8), [TV-9](test-vectors.md#tv-9), [TV-10](test-vectors.md#tv-10), [TV-11](test-vectors.md#tv-11), [TV-12](test-vectors.md#tv-12), [TV-13](test-vectors.md#tv-13) |
| <a id="req-2"></a>[REQ-2](requirements.md#req-2) | Is valid | Test | [TV-1](test-vectors.md#tv-1), [TV-2](test-vectors.md#tv-2), [TV-3](test-vectors.md#tv-3), [TV-4](test-vectors.md#tv-4), [TV-5](test-vectors.md#tv-5), [TV-6](test-vectors.md#tv-6), [TV-7](test-vectors.md#tv-7), [TV-8](test-vectors.md#tv-8), [TV-9](test-vectors.md#tv-9), [TV-10](test-vectors.md#tv-10), [TV-11](test-vectors.md#tv-11), [TV-12](test-vectors.md#tv-12), [TV-13](test-vectors.md#tv-13) |
| <a id="req-3"></a>[REQ-3](requirements.md#req-3) | Compact | Test | [CV-1](test-vectors.md#cv-1), [TV-1](test-vectors.md#tv-1), [TV-2](test-vectors.md#tv-2), [TV-3](test-vectors.md#tv-3), [TV-4](test-vectors.md#tv-4), [TV-5](test-vectors.md#tv-5), [TV-6](test-vectors.md#tv-6), [TV-7](test-vectors.md#tv-7), [TV-8](test-vectors.md#tv-8), [TV-9](test-vectors.md#tv-9), [TV-10](test-vectors.md#tv-10), [TV-11](test-vectors.md#tv-11), [TV-12](test-vectors.md#tv-12), [TV-13](test-vectors.md#tv-13) |
| <a id="req-4"></a>[REQ-4](requirements.md#req-4) | Compact is idempotent | Test | [CV-1](test-vectors.md#cv-1) |
| <a id="req-5"></a>[REQ-5](requirements.md#req-5) | Validate reads the compact form | Test | [TV-1](test-vectors.md#tv-1), [TV-2](test-vectors.md#tv-2), [TV-3](test-vectors.md#tv-3), [TV-4](test-vectors.md#tv-4), [TV-5](test-vectors.md#tv-5), [TV-6](test-vectors.md#tv-6), [TV-7](test-vectors.md#tv-7), [TV-8](test-vectors.md#tv-8), [TV-9](test-vectors.md#tv-9), [TV-10](test-vectors.md#tv-10), [TV-11](test-vectors.md#tv-11), [TV-12](test-vectors.md#tv-12), [TV-13](test-vectors.md#tv-13) |
| <a id="req-6"></a>[REQ-6](requirements.md#req-6) | Validated value type | Test | [TV-1](test-vectors.md#tv-1), [TV-8](test-vectors.md#tv-8), [TV-9](test-vectors.md#tv-9), [TV-10](test-vectors.md#tv-10), [TV-2](test-vectors.md#tv-2) |
| <a id="req-7"></a>[REQ-7](requirements.md#req-7) | Error kinds | Inspection | — |
| <a id="req-8"></a>[REQ-8](requirements.md#req-8) | Errors never echo the input | Test, inspection | [TV-2](test-vectors.md#tv-2), [TV-3](test-vectors.md#tv-3), [TV-4](test-vectors.md#tv-4), [TV-5](test-vectors.md#tv-5), [TV-6](test-vectors.md#tv-6), [TV-7](test-vectors.md#tv-7), [TV-11](test-vectors.md#tv-11), [TV-12](test-vectors.md#tv-12), [TV-13](test-vectors.md#tv-13) |
| <a id="req-10"></a>[REQ-10](requirements.md#req-10) | Rule order | Test | [TV-2](test-vectors.md#tv-2), [TV-3](test-vectors.md#tv-3), [TV-4](test-vectors.md#tv-4), [TV-5](test-vectors.md#tv-5), [TV-6](test-vectors.md#tv-6), [TV-7](test-vectors.md#tv-7), [TV-11](test-vectors.md#tv-11), [TV-12](test-vectors.md#tv-12), [TV-13](test-vectors.md#tv-13) |
| <a id="req-11"></a>[REQ-11](requirements.md#req-11) | Same result as the reference algorithm | Test | [TV-1](test-vectors.md#tv-1), [TV-2](test-vectors.md#tv-2), [TV-3](test-vectors.md#tv-3), [TV-4](test-vectors.md#tv-4), [TV-5](test-vectors.md#tv-5), [TV-6](test-vectors.md#tv-6), [TV-7](test-vectors.md#tv-7), [TV-8](test-vectors.md#tv-8), [TV-9](test-vectors.md#tv-9), [TV-10](test-vectors.md#tv-10), [TV-11](test-vectors.md#tv-11), [TV-12](test-vectors.md#tv-12), [TV-13](test-vectors.md#tv-13) |
| <a id="req-12"></a>[REQ-12](requirements.md#req-12) | Totality | Test | [TV-13](test-vectors.md#tv-13) |
| <a id="req-13"></a>[REQ-13](requirements.md#req-13) | Text model | Test | [TV-13](test-vectors.md#tv-13) |
| <a id="req-14"></a>[REQ-14](requirements.md#req-14) | Report, never repair | Test | [TV-2](test-vectors.md#tv-2), [TV-3](test-vectors.md#tv-3), [TV-4](test-vectors.md#tv-4), [TV-5](test-vectors.md#tv-5), [TV-6](test-vectors.md#tv-6), [TV-7](test-vectors.md#tv-7), [TV-11](test-vectors.md#tv-11), [TV-12](test-vectors.md#tv-12), [TV-13](test-vectors.md#tv-13) |
| <a id="req-15"></a>[REQ-15](requirements.md#req-15) | Purity | Inspection | — |
| <a id="req-16"></a>[REQ-16](requirements.md#req-16) | Privacy | Inspection | — |
| <a id="req-17"></a>[REQ-17](requirements.md#req-17) | Standalone | Inspection | — |
| <a id="req-18"></a>[REQ-18](requirements.md#req-18) | Valid is not issued | Inspection | — |
| <a id="req-20"></a>[REQ-20](requirements.md#req-20) | `Characters` | Test | [TV-7](test-vectors.md#tv-7), [TV-13](test-vectors.md#tv-13) |
| <a id="req-21"></a>[REQ-21](requirements.md#req-21) | `Length` | Test | [TV-6](test-vectors.md#tv-6) |
| <a id="req-22"></a>[REQ-22](requirements.md#req-22) | `Checksum` | Test | [TV-2](test-vectors.md#tv-2), [TV-12](test-vectors.md#tv-12) |
| <a id="req-23"></a>[REQ-23](requirements.md#req-23) | `Date` | Test | [TV-5](test-vectors.md#tv-5), [TV-11](test-vectors.md#tv-11) |
| <a id="req-24"></a>[REQ-24](requirements.md#req-24) | `Structure` | Test | [TV-3](test-vectors.md#tv-3), [TV-4](test-vectors.md#tv-4) |
| <a id="req-30"></a>[REQ-30](requirements.md#req-30) | Worked examples | Test | [TV-1](test-vectors.md#tv-1), [TV-2](test-vectors.md#tv-2), [TV-3](test-vectors.md#tv-3), [TV-4](test-vectors.md#tv-4), [TV-5](test-vectors.md#tv-5), [TV-6](test-vectors.md#tv-6), [TV-7](test-vectors.md#tv-7), [TV-8](test-vectors.md#tv-8), [TV-9](test-vectors.md#tv-9), [TV-10](test-vectors.md#tv-10), [TV-11](test-vectors.md#tv-11), [TV-12](test-vectors.md#tv-12), [TV-13](test-vectors.md#tv-13) |
| <a id="req-31"></a>[REQ-31](requirements.md#req-31) | Compact examples | Test | [CV-1](test-vectors.md#cv-1) |

## Coverage

Every requirement verified by test has at least one vector.
