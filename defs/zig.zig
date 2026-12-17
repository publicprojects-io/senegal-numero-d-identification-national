// ==== senegal-numero-d-identification-national
/// The longest compact form a valid value can have.
const max_compact_length: usize = 14;

fn validateCompact(s: []const u8) ?ErrorKind {
    // Thirteen digits, or fourteen with the differentiation index.
    if (checkDigits(s, &.{ 13, 14 })) |e| return e;
    // The first digit is the sex: 1 male, 2 female; anything else is Structure.
    if (s[0] == '1' or s[0] == '2') return null;
    return .structure;
}
// TESTS
test "covers_worked_cases" {
    try expect("123419850123", .length);
    try expect("3234198501234", .structure);
    try expect("22341985012341", null);
}
