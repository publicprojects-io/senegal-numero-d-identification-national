// ==== senegal-numero-d-identification-national
function validateCompact(s: string): ErrorKind | null {
    // Thirteen digits, or fourteen with the differentiation index.
    const e = checkDigits(s, [13, 14]);
    if (e) return e;
    // The first digit is the sex: 1 male, 2 female; anything else is Structure.
    return s[0] === "1" || s[0] === "2" ? null : "Structure";
}
// TESTS
test("covers worked cases", () => {
    expect(validate("123419850123")).toEqual({ valid: false, error: "Length" });
    expect(validate("3234198501234")).toEqual({ valid: false, error: "Structure" });
    expect(validate("22341985012341")).toEqual({ valid: true });
});
