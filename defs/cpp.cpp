// ==== senegal-numero-d-identification-national
inline std::optional<error_kind> validate_compact(std::string_view s) {
    // Thirteen digits, or fourteen with the differentiation index.
    if (auto e = check_digits(s, {13, 14})) {
        return e;
    }
    // The first digit is the sex: 1 male, 2 female; anything else is Structure.
    if (s[0] == '1' || s[0] == '2') {
        return std::nullopt;
    }
    return error_kind::structure;
}
// TESTS
void test_covers_worked_cases() {
    expect("123419850123", error_kind::length);
    expect("3234198501234", error_kind::structure);
    expect("22341985012341", std::nullopt);
}
