// ==== senegal-numero-d-identification-national
private static ErrorKind validateCompact(String s) {
    // Thirteen digits, or fourteen with the differentiation index.
    ErrorKind shape = checkDigits(s, 13, 14);
    if (shape != null) {
        return shape;
    }
    // The first digit is the sex: 1 male, 2 female; anything else is Structure.
    char sex = s.charAt(0);
    return sex == '1' || sex == '2' ? null : ErrorKind.STRUCTURE;
}
// TESTS
@Test
void coversWorkedCases() {
    expect("123419850123", ErrorKind.LENGTH);
    expect("3234198501234", ErrorKind.STRUCTURE);
    expect("22341985012341", null);
}
