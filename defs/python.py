# ==== senegal-numero-d-identification-national
def _validate_compact(s: str) -> ErrorKind | None:
    # Thirteen digits, or fourteen with the differentiation index.
    shape = _check_digits(s, 13, 14)
    if shape is not None:
        return shape
    # The first digit is the sex: 1 male, 2 female; anything else is Structure.
    return None if s[0] in ("1", "2") else ErrorKind.STRUCTURE
# TESTS
def test_covers_worked_cases() -> None:
    expect("123419850123", ErrorKind.LENGTH)
    expect("3234198501234", ErrorKind.STRUCTURE)
    expect("22341985012341", None)
