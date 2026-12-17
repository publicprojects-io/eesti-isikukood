// ==== eesti-isikukood
private static ErrorKind validateCompact(String s) {
    // Only digits (else CHARACTERS), exactly eleven (else LENGTH).
    ErrorKind shape = checkDigits(s, 11);
    if (shape != null) {
        return shape;
    }
    // Digit values: d[0] century and sex, d[1..7] YYMMDD, d[7..10] serial, d[10] check.
    int[] d = digitsOf(s);
    // The first digit is 1-8: odd for men, even for women, with each pair naming a century
    // (1-2 the 1800s, 3-4 the 1900s, 5-6 the 2000s, 7-8 the 2100s). 0 or 9 is STRUCTURE.
    if (d[0] < 1 || d[0] > 8) {
        return ErrorKind.STRUCTURE;
    }
    // Map each pair of first digits to its century: (d - 1) / 2 is 0, 1, 2 or 3.
    int century = 1800 + (d[0] - 1) / 2 * 100;
    // Positions 2-3 year, 4-5 month, 6-7 day; the full date must exist (else DATE).
    if (!isCalendarDate(century + field(s.substring(1, 3)), field(s.substring(3, 5)),
            field(s.substring(5, 7)))) {
        return ErrorKind.DATE;
    }
    // The eleventh digit is the two-pass Modulus-11 check shared with Lithuania.
    return balticCheck(d) == d[10] ? null : ErrorKind.CHECKSUM;
}
/**
 * The Estonian and Lithuanian check digit over the first ten digits of {@code d}: the weighted
 * sum with weights 1 2 3 4 5 6 7 8 9 1 modulo 11; if that remainder is 10 (not a single digit),
 * a second pass with weights 3 4 5 6 7 8 9 1 2 3; and if that is 10 as well, the check is 0.
 */
private static int balticCheck(int[] d) {
    // First pass: first-level weights 1 to 9, then 1 again for the tenth digit.
    int check = weightedSum(d, new int[] {1, 2, 3, 4, 5, 6, 7, 8, 9, 1}) % 11;
    // A remainder of 10 cannot be written as one digit, so the weights are shifted by two
    // (second-level weights 3 to 9, then 1 to 3) and the remainder taken again.
    if (check == 10) {
        check = weightedSum(d, new int[] {3, 4, 5, 6, 7, 8, 9, 1, 2, 3}) % 11;
        // If the second pass also gives 10, the check digit is defined as 0.
        if (check == 10) {
            check = 0;
        }
    }
    // The resulting single digit, 0 to 9.
    return check;
}
// TESTS
@Test
void checksTwoPassModulus11AndCentury() {
    expect("50002290013", null);
    expect("37605030064", null);
    expect("30001010060", null);
    expect("97605030299", ErrorKind.STRUCTURE);
    expect("10002290013", ErrorKind.DATE);
    expect("37605030290", ErrorKind.CHECKSUM);
}
