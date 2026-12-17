// ==== senegal-numero-d-identification-national
static E validate_compact(const char *s, size_t n) {
    // Thirteen digits, or fourteen with the differentiation index.
    E r = check_digits(s, n, (const size_t[]){13, 14}, 2);
    if (r != E_OK) {
        return r;
    }
    // The first digit is the sex: 1 male, 2 female; anything else is Structure.
    if (s[0] == '1' || s[0] == '2') {
        return E_OK;
    }
    return E_STRUCTURE;
}
// TESTS
static void test_covers_worked_cases(void) {
    expect("123419850123", E_LENGTH);
    expect("3234198501234", E_STRUCTURE);
    expect("22341985012341", E_OK);
}
