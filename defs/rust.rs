// ==== senegal-numero-d-identification-national
// EXAMPLE: "1 234 1985 01234"
/// Thirteen digits (Decree 2005-787), the national identification number (NIN): a sex digit
/// (1 male, 2 female), the three-digit civil registry centre, the four-digit year the birth was
/// registered and a five-digit registration number, sometimes followed by a one-digit
/// differentiation index. There is no check digit.
fn validate_compact(s: &str) -> Result<(), E> {
    // Thirteen digits, or fourteen with the differentiation index.
    check_digits(s, &[13, 14])?;
    // The first digit is the sex: 1 male, 2 female; anything else is Structure.
    if matches!(s.as_bytes()[0], b'1' | b'2') { Ok(()) } else { Err(E::Structure) }
}
// TESTS
#[test]
fn covers_worked_cases() {
    assert_eq!(validate("123419850123"), Err(E::Length));
    assert_eq!(validate("3234198501234"), Err(E::Structure));
    assert_eq!(validate("22341985012341"), Ok(()));
}
