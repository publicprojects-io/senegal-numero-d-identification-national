import { describe, expect, test } from "vitest";

import { compact, ERROR_MESSAGES, IdentifierError, isValid, validate, SenegalNumeroDIdentificationNational, type ValidationResult } from "../src/index.js";

/** Every worked example in spec/index.md, with its documented result. */
const WORKED: ReadonlyArray<readonly [string, ValidationResult]> = [
    ["1 234 1985 01234", { valid: true }],
    ["123419850123", { valid: false, error: "Length" }],
    ["3234198501234", { valid: false, error: "Structure" }],
    ["22341985012341", { valid: true }],
    ["§ 234 1985 01234", { valid: false, error: "Characters" }],
];

describe("@publicprojects/senegal-numero-d-identification-national-with-typescript", () => {
    test("the documented example is valid, and every constructor agrees with validate", () => {
        expect(validate("1 234 1985 01234")).toEqual({ valid: true });
        expect(isValid("1 234 1985 01234")).toBe(true);
        const id = SenegalNumeroDIdentificationNational.parse("1 234 1985 01234");
        expect(id.value).toBe(compact("1 234 1985 01234"));
        expect(id.value).toBe("1234198501234");
        expect(String(id)).toBe(id.value);
        expect(JSON.parse(JSON.stringify(id))).toBe(id.value);
        expect(SenegalNumeroDIdentificationNational.tryParse("1 234 1985 01234")?.equals(id)).toBe(true);
        expect(id.equals(id)).toBe(true);
        expect(id.equals(SenegalNumeroDIdentificationNational.parse(compact("1 234 1985 01234")))).toBe(true);
        expect(id.equals(null)).toBe(false);
        expect(id.equals(undefined)).toBe(false);
        expect(id.equals(id.value)).toBe(false);
        expect(id.equals({})).toBe(false);
    });

    test.each(WORKED)("worked example %j", (value, expected) => {
        expect(validate(value)).toEqual(expected);
        expect(isValid(value)).toBe(expected.valid);
        if (expected.valid) {
            expect(SenegalNumeroDIdentificationNational.parse(value).value).toBe(compact(value));
        } else {
            expect(() => SenegalNumeroDIdentificationNational.parse(value)).toThrow(IdentifierError);
            try {
                SenegalNumeroDIdentificationNational.parse(value);
            } catch (error) {
                expect((error as IdentifierError).kind).toBe(expected.error);
            }
            expect(SenegalNumeroDIdentificationNational.tryParse(value)).toBeUndefined();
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
        const example = [..."1 234 1985 01234"];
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
        expect(() => validate("\ud800" + "1 234 1985 01234")).not.toThrow();
    });

    test("errors name the rule and never echo the input", () => {
        const result = validate("§ 234 1985 01234");
        expect(result).toEqual({ valid: false, error: "Characters" });
        expect(() => SenegalNumeroDIdentificationNational.parse("§ 234 1985 01234")).toThrow(IdentifierError);
        try {
            SenegalNumeroDIdentificationNational.parse("§ 234 1985 01234");
        } catch (error) {
            expect(error).toBeInstanceOf(IdentifierError);
            expect((error as IdentifierError).kind).toBe("Characters");
            expect((error as IdentifierError).message).toBe(ERROR_MESSAGES.Characters);
            expect((error as IdentifierError).message).not.toContain("§");
        }
        expect(SenegalNumeroDIdentificationNational.tryParse("§ 234 1985 01234")).toBeUndefined();
        expect(ERROR_MESSAGES.Checksum).toBe("the check digit or check letter does not match");
        expect(Object.isFrozen(ERROR_MESSAGES)).toBe(true);
    });

    test("a value that is not a string is a programming error", () => {
        expect(() => validate(42 as unknown as string)).toThrow(/^validate:/);
        expect(() => isValid(42 as unknown as string)).toThrow(/^isValid:/);
        expect(() => compact(null as unknown as string)).toThrow(/^compact:/);
        expect(() => SenegalNumeroDIdentificationNational.parse(undefined as unknown as string)).toThrow(/^SenegalNumeroDIdentificationNational\.parse:/);
        expect(() => SenegalNumeroDIdentificationNational.tryParse(undefined as unknown as string)).toThrow(/^SenegalNumeroDIdentificationNational\.tryParse:/);
    });
});

describe("@publicprojects/senegal-numero-d-identification-national-with-typescript: scheme-specific cases", () => {
    test("covers worked cases", () => {
        expect(validate("123419850123")).toEqual({ valid: false, error: "Length" });
        expect(validate("3234198501234")).toEqual({ valid: false, error: "Structure" });
        expect(validate("22341985012341")).toEqual({ valid: true });
    });
});
