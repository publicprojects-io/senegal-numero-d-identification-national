// ==== senegal-numero-d-identification-national
func validateCompact(s string) ErrorKind {
	// Thirteen digits, or fourteen with the differentiation index.
	if e := checkDigits(s, 13, 14); e != none {
		return e
	}
	// The first digit is the sex: 1 male, 2 female; anything else is Structure.
	if s[0] == '1' || s[0] == '2' {
		return none
	}
	return Structure
}
// TESTS
func TestCoversWorkedCases(t *testing.T) {
	expect(t, "123419850123", Length)
	expect(t, "3234198501234", Structure)
	expect(t, "22341985012341", none)
}
