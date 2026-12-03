import assert from "node:assert/strict";
import { describe, test } from "node:test";

import { compact, EestiIsikukood, ERROR_MESSAGES, IdentifierError, isValid, validate } from "../src/index.js";

/** @typedef {import("../src/index.js").ValidationResult} ValidationResult */

/**
 * Every worked example in spec/index.md, with its documented result.
 *
 * @type {ReadonlyArray<readonly [string, ValidationResult]>}
 */
const WORKED = [
    ["37605030299", { valid: true }],
    ["37605030298", { valid: false, error: "Checksum" }],
    ["07605030299", { valid: false, error: "Structure" }],
    ["97605030299", { valid: false, error: "Structure" }],
    ["37613030299", { valid: false, error: "Date" }],
    ["3760503029", { valid: false, error: "Length" }],
    ["3760503029x", { valid: false, error: "Characters" }],
    ["50002290013", { valid: true }],
    ["37605030064", { valid: true }],
    ["30001010060", { valid: true }],
    ["10002290013", { valid: false, error: "Date" }],
    ["37605030290", { valid: false, error: "Checksum" }],
    ["§7605030299", { valid: false, error: "Characters" }],
];

describe("@publicprojects/eesti-isikukood-with-javascript", () => {
    test("the documented example is valid, and every constructor agrees with validate", () => {
        assert.deepEqual(validate("37605030299"), { valid: true });
        assert.equal(isValid("37605030299"), true);
        const id = EestiIsikukood.parse("37605030299");
        assert.equal(id.value, compact("37605030299"));
        assert.equal(id.value, "37605030299");
        assert.equal(String(id), id.value);
        assert.equal(JSON.parse(JSON.stringify(id)), id.value);
        assert.equal(EestiIsikukood.tryParse("37605030299")?.equals(id), true);
        assert.equal(EestiIsikukood.parse(compact("37605030299")).equals(id), true);
        assert.equal(id.equals(null), false);
        assert.equal(id.equals(undefined), false);
        assert.equal(id.equals(id.value), false);
        assert.equal(id.equals({}), false);
    });

    for (const [value, expected] of WORKED) {
        test(`worked example ${JSON.stringify(value)}`, () => {
            assert.deepEqual(validate(value), expected);
            assert.equal(isValid(value), expected.valid);
            if (expected.valid) {
                assert.equal(EestiIsikukood.parse(value).value, compact(value));
            } else {
                assert.throws(() => EestiIsikukood.parse(value), { name: "IdentifierError", kind: expected.error });
                assert.equal(EestiIsikukood.tryParse(value), undefined);
            }
        });
    }

    test("compact is idempotent, and validating a value or its compact form agrees", () => {
        for (const [value] of WORKED) {
            const once = compact(value);
            assert.equal(compact(once), once);
            assert.deepEqual(validate(once), validate(value));
        }
    });

    test("validation is total: no string throws", () => {
        const example = [..."37605030299"];
        for (let i = 0; i < example.length; i++) {
            for (const replacement of ["é", "€", "𝟘", "\u0000", "a", "Z", "-", " "]) {
                const chars = [...example];
                chars[i] = replacement;
                assert.doesNotThrow(() => validate(chars.join("")));
                assert.doesNotThrow(() => compact(chars.join("")));
            }
        }
        for (let i = 0; i + 1 < example.length; i++) {
            for (const replacement of ["é", "ß", "Ñ", "𝟘"]) {
                const chars = [...example];
                chars.splice(i, 2, replacement);
                assert.doesNotThrow(() => validate(chars.join("")));
            }
        }
        for (let n = 0; n < 40; n++) {
            for (const c of ["0", "9", "A", "é", "€", "§"]) {
                assert.doesNotThrow(() => validate(c.repeat(n)));
            }
        }
        // A lone surrogate is a JavaScript string too.
        assert.doesNotThrow(() => validate("\ud800" + "37605030299"));
    });

    test("errors name the rule and never echo the input", () => {
        assert.deepEqual(validate("§7605030299"), { valid: false, error: "Characters" });
        assert.throws(() => EestiIsikukood.parse("§7605030299"), IdentifierError);
        try {
            EestiIsikukood.parse("§7605030299");
            assert.fail("expected an IdentifierError");
        } catch (error) {
            assert.ok(error instanceof IdentifierError);
            assert.equal(error.kind, "Characters");
            assert.equal(error.message, ERROR_MESSAGES.Characters);
            assert.equal(error.message.includes("§"), false);
        }
        assert.equal(EestiIsikukood.tryParse("§7605030299"), undefined);
        assert.equal(ERROR_MESSAGES.Checksum, "the check digit or check letter does not match");
        assert.equal(Object.isFrozen(ERROR_MESSAGES), true);
    });

    test("a value that is not a string is a programming error", () => {
        // @ts-expect-error: a number is not a string.
        assert.throws(() => validate(42), { name: "TypeError", message: /^validate:/ });
        // @ts-expect-error: a number is not a string.
        assert.throws(() => isValid(42), { name: "TypeError", message: /^isValid:/ });
        // @ts-expect-error: null is not a string.
        assert.throws(() => compact(null), { name: "TypeError", message: /^compact:/ });
        // @ts-expect-error: undefined is not a string.
        assert.throws(() => EestiIsikukood.parse(undefined), { name: "TypeError", message: /^EestiIsikukood\.parse:/ });
        // @ts-expect-error: undefined is not a string.
        assert.throws(() => EestiIsikukood.tryParse(undefined), { name: "TypeError", message: /^EestiIsikukood\.tryParse:/ });
    });

    test("the constructor is private", () => {
        // @ts-expect-error: the constructor is private.
        assert.throws(() => new EestiIsikukood(Symbol("EestiIsikukood"), "37605030299"), TypeError);
    });
});

describe("@publicprojects/eesti-isikukood-with-javascript: scheme-specific cases", () => {
    test("checks two pass modulus11 and century", () => {
        assert.deepEqual(validate("50002290013"), { valid: true });
        assert.deepEqual(validate("37605030064"), { valid: true });
        assert.deepEqual(validate("30001010060"), { valid: true });
        assert.deepEqual(validate("97605030299"), { valid: false, error: "Structure" });
        assert.deepEqual(validate("10002290013"), { valid: false, error: "Date" });
        assert.deepEqual(validate("37605030290"), { valid: false, error: "Checksum" });
    });
});
