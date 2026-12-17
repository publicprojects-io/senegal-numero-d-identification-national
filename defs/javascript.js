// ==== senegal-numero-d-identification-national
function validateCompact(s) {
    // Thirteen digits, or fourteen with the differentiation index.
    const e = checkDigits(s, [13, 14]);
    if (e) return e;
    // The first digit is the sex: 1 male, 2 female; anything else is Structure.
    return s[0] === "1" || s[0] === "2" ? null : "Structure";
}
// TESTS
test("covers worked cases", () => {
    assert.deepEqual(validate("123419850123"), { valid: false, error: "Length" });
    assert.deepEqual(validate("3234198501234"), { valid: false, error: "Structure" });
    assert.deepEqual(validate("22341985012341"), { valid: true });
});
