// ==== senegal-numero-d-identification-national
private static function validateCompact(string $s): ?ErrorKind
{
    // Thirteen digits, or fourteen with the differentiation index.
    $e = self::checkDigits($s, [13, 14]);
    if ($e !== null) {
        return $e;
    }
    // The first digit is the sex: 1 male, 2 female; anything else is Structure.
    return in_array($s[0], ['1', '2'], true) ? null : ErrorKind::Structure;
}
// TESTS
public function testCoversWorkedCases(): void
{
    $this->expect('123419850123', ErrorKind::Length);
    $this->expect('3234198501234', ErrorKind::Structure);
    $this->expect('22341985012341', null);
}
