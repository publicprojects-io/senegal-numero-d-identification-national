// ==== senegal-numero-d-identification-national
private func validateCompact(_ s: [UInt8]) -> ErrorKind? {
    // Thirteen digits, or fourteen with the differentiation index.
    if let e = checkDigits(s, 13, 14) {
        return e
    }
    // The first digit is the sex: 1 male, 2 female; anything else is Structure.
    if s[0] == UInt8(ascii: "1") || s[0] == UInt8(ascii: "2") {
        return nil
    }
    return .structure
}
// TESTS
func testCoversWorkedCases() {
    expect("123419850123", .length)
    expect("3234198501234", .structure)
    expect("22341985012341", nil)
}
