// ==== senegal-numero-d-identification-national
private fun validateCompact(s: String): ErrorKind? {
    // Thirteen digits, or fourteen with the differentiation index.
    checkDigits(s, 13, 14)?.let { return it }
    // The first digit is the sex: 1 male, 2 female; anything else is Structure.
    return if (s[0] == '1' || s[0] == '2') null else ErrorKind.STRUCTURE
}
// TESTS
@Test
fun coversWorkedCases() {
    expect("123419850123", ErrorKind.LENGTH)
    expect("3234198501234", ErrorKind.STRUCTURE)
    expect("22341985012341", null)
}
