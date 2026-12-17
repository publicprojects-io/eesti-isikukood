// ==== eesti-isikukood
private static function validateCompact(string $s): ?ErrorKind
{
    // Only digits (else Characters), exactly eleven (else Length).
    $e = self::checkDigits($s, [11]);
    if ($e !== null) {
        return $e;
    }
    // Digit values: d[0] century and sex, d[1..7] YYMMDD, d[7..10] serial, d[10] check.
    $d = self::digitsOf($s);
    // The first digit is 1-8: odd for men, even for women, with each pair naming a century
    // (1-2 the 1800s, 3-4 the 1900s, 5-6 the 2000s, 7-8 the 2100s). 0 or 9 is Structure.
    if ($d[0] < 1 || $d[0] > 8) {
        return ErrorKind::Structure;
    }
    // Map each pair of first digits to its century: (d - 1) / 2 is 0, 1, 2 or 3.
    $century = 1800 + intdiv($d[0] - 1, 2) * 100;
    // Positions 2-3 year, 4-5 month, 6-7 day; the full date must exist (else Date).
    if (
        !self::isCalendarDate(
            $century + self::field(substr($s, 1, 2)),
            self::field(substr($s, 3, 2)),
            self::field(substr($s, 5, 2)),
        )
    ) {
        return ErrorKind::Date;
    }
    // The eleventh digit is the two-pass Modulus-11 check shared with Lithuania.
    return self::balticCheck($d) === $d[10] ? null : ErrorKind::Checksum;
}
/**
 * The Estonian and Lithuanian check digit over the first ten digits of $d: the weighted sum
 * with weights 1 2 3 4 5 6 7 8 9 1 modulo 11; if that remainder is 10 (not a single digit), a
 * second pass with weights 3 4 5 6 7 8 9 1 2 3; and if that is 10 as well, the check is 0.
 *
 * @param list<int> $d
 */
private static function balticCheck(array $d): int
{
    // First pass: first-level weights 1 to 9, then 1 again for the tenth digit.
    $check = self::weightedSum($d, [1, 2, 3, 4, 5, 6, 7, 8, 9, 1]) % 11;
    // A remainder of 10 cannot be written as one digit, so the weights are shifted by two
    // (second-level weights 3 to 9, then 1 to 3) and the remainder taken again.
    if ($check === 10) {
        $check = self::weightedSum($d, [3, 4, 5, 6, 7, 8, 9, 1, 2, 3]) % 11;
        // If the second pass also gives 10, the check digit is defined as 0.
        if ($check === 10) {
            $check = 0;
        }
    }
    // The resulting single digit, 0 to 9.
    return $check;
}
// TESTS
public function testChecksTwoPassModulus11AndCentury(): void
{
    $this->expect('50002290013', null);
    $this->expect('37605030064', null);
    $this->expect('30001010060', null);
    $this->expect('97605030299', ErrorKind::Structure);
    $this->expect('10002290013', ErrorKind::Date);
    $this->expect('37605030290', ErrorKind::Checksum);
}
