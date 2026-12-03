import { describe, expect, test } from "vitest";

import { compact, ERROR_MESSAGES, IdentifierError, isValid, validate, EestiIsikukood, type ValidationResult } from "../src/index.js";

/** Every worked example in spec/index.md, with its documented result. */
const WORKED: ReadonlyArray<readonly [string, ValidationResult]> = [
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

describe("@publicprojects/eesti-isikukood-with-typescript", () => {
    test("the documented example is valid, and every constructor agrees with validate", () => {
        expect(validate("37605030299")).toEqual({ valid: true });
        expect(isValid("37605030299")).toBe(true);
        const id = EestiIsikukood.parse("37605030299");
        expect(id.value).toBe(compact("37605030299"));
        expect(id.value).toBe("37605030299");
        expect(String(id)).toBe(id.value);
        expect(JSON.parse(JSON.stringify(id))).toBe(id.value);
        expect(EestiIsikukood.tryParse("37605030299")?.equals(id)).toBe(true);
        expect(id.equals(id)).toBe(true);
        expect(id.equals(EestiIsikukood.parse(compact("37605030299")))).toBe(true);
        expect(id.equals(null)).toBe(false);
        expect(id.equals(undefined)).toBe(false);
        expect(id.equals(id.value)).toBe(false);
        expect(id.equals({})).toBe(false);
    });

    test.each(WORKED)("worked example %j", (value, expected) => {
        expect(validate(value)).toEqual(expected);
        expect(isValid(value)).toBe(expected.valid);
        if (expected.valid) {
            expect(EestiIsikukood.parse(value).value).toBe(compact(value));
        } else {
            expect(() => EestiIsikukood.parse(value)).toThrow(IdentifierError);
            try {
                EestiIsikukood.parse(value);
            } catch (error) {
                expect((error as IdentifierError).kind).toBe(expected.error);
            }
            expect(EestiIsikukood.tryParse(value)).toBeUndefined();
        }
    });

    test("compact is idempotent, and validating a value or its compact form agrees", () => {
        for (const [value] of WORKED) {
            const once = compact(value);
            expect(compact(once)).toBe(once);
            expect(validate(once)).toEqual(validate(value));
        }
    });

    test("validation is total: no string throws", () => {
        const example = [..."37605030299"];
        for (let i = 0; i < example.length; i++) {
            for (const replacement of ["é", "€", "𝟘", "\u0000", "a", "Z", "-", " "]) {
                const chars = [...example];
                chars[i] = replacement;
                expect(() => validate(chars.join(""))).not.toThrow();
                expect(() => compact(chars.join(""))).not.toThrow();
            }
        }
        for (let i = 0; i + 1 < example.length; i++) {
            for (const replacement of ["é", "ß", "Ñ"]) {
                const chars = [...example];
                chars.splice(i, 2, replacement);
                expect(() => validate(chars.join(""))).not.toThrow();
            }
        }
        for (let n = 0; n < 40; n++) {
            for (const c of ["0", "9", "A", "é", "€", "§"]) {
                expect(() => validate(c.repeat(n))).not.toThrow();
            }
        }
        expect(() => validate("\ud800" + "37605030299")).not.toThrow();
    });

    test("errors name the rule and never echo the input", () => {
        const result = validate("§7605030299");
        expect(result).toEqual({ valid: false, error: "Characters" });
        expect(() => EestiIsikukood.parse("§7605030299")).toThrow(IdentifierError);
        try {
            EestiIsikukood.parse("§7605030299");
        } catch (error) {
            expect(error).toBeInstanceOf(IdentifierError);
            expect((error as IdentifierError).kind).toBe("Characters");
            expect((error as IdentifierError).message).toBe(ERROR_MESSAGES.Characters);
            expect((error as IdentifierError).message).not.toContain("§");
        }
        expect(EestiIsikukood.tryParse("§7605030299")).toBeUndefined();
        expect(ERROR_MESSAGES.Checksum).toBe("the check digit or check letter does not match");
        expect(Object.isFrozen(ERROR_MESSAGES)).toBe(true);
    });

    test("a value that is not a string is a programming error", () => {
        expect(() => validate(42 as unknown as string)).toThrow(/^validate:/);
        expect(() => isValid(42 as unknown as string)).toThrow(/^isValid:/);
        expect(() => compact(null as unknown as string)).toThrow(/^compact:/);
        expect(() => EestiIsikukood.parse(undefined as unknown as string)).toThrow(/^EestiIsikukood\.parse:/);
        expect(() => EestiIsikukood.tryParse(undefined as unknown as string)).toThrow(/^EestiIsikukood\.tryParse:/);
    });
});

describe("@publicprojects/eesti-isikukood-with-typescript: scheme-specific cases", () => {
    test("checks two pass modulus11 and century", () => {
        expect(validate("50002290013")).toEqual({ valid: true });
        expect(validate("37605030064")).toEqual({ valid: true });
        expect(validate("30001010060")).toEqual({ valid: true });
        expect(validate("97605030299")).toEqual({ valid: false, error: "Structure" });
        expect(validate("10002290013")).toEqual({ valid: false, error: "Date" });
        expect(validate("37605030290")).toEqual({ valid: false, error: "Checksum" });
    });
});
