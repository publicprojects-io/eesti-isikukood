---
title: "Change workflow: Personal Identification Code (IK) (Estonia)"
identifier: eesti-isikukood
version: 0.1.0
status: accepted
---

# Change workflow: Personal Identification Code (IK) (Estonia)

This specification comes first. A change to a rule, an operation or an error condition is made
here, and every implementation follows in the same change.

## Steps

1. **Propose.** Describe the change and its reason, with a source (the issuer's documentation)
   for any rule change. Record a design decision in [decisions.md](decisions.md) if it is one.
2. **Specify.** Update [requirements.md](requirements.md), [algorithm.md](algorithm.md) and
   [format.md](format.md) as needed. A changed requirement keeps its ID; a new one gets the next
   free ID in its range; a removed one is never reused.
3. **Add vectors.** Add a vector to [test-vectors.md](test-vectors.md) and `test-vectors.json`
   for every new or changed behaviour, and update [traceability.md](traceability.md).
4. **Implement.** Change the reference implementation, the Rust crate `eesti-isikukood`, then every
   sibling implementation listed in the [README](../README.md#implementations).
5. **Verify.** Every implementation passes every vector, and the differential test shows that
   every implementation gives the Rust result for every generated input.
6. **Release.** Bump the version (currently 0.1.0) of the specification and of every
   implementation together: a patch for clarifications, a minor version for new optional
   operations, a major version for any change of result.

## Where the sources are

These documents are generated. Edit the generator, not the generated files: the metadata and
the validator are in the Rust generator (`generator/defs/*.rs`, `generator/*.tsv`), and the
algorithm text is in the identifier's `defs/algorithm.md`. Regenerate with
`generator/specifications/generate_specifications.py` and check with
`generator/specifications/check.sh`.
