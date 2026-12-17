// ==== senegal-numero-d-identification-national
private static E? ValidateCompact(string s)
{
    // Thirteen digits, or fourteen with the differentiation index.
    if (CheckDigits(s, 13, 14) is { } shape)
    {
        return shape;
    }
    // The first digit is the sex: 1 male, 2 female; anything else is Structure.
    return s[0] is '1' or '2' ? null : E.Structure;
}
// TESTS
/// <summary>Covers worked cases.</summary>
[Fact]
public void CoversWorkedCases()
{
    Assert.Equal(E.Length, Id.Validate("123419850123"));
    Assert.Equal(E.Structure, Id.Validate("3234198501234"));
    Assert.Null(Id.Validate("22341985012341"));
}
