// ==== eesti-isikukood
private static E? ValidateCompact(string s)
{
    // Only digits (else Characters), exactly eleven (else Length).
    if (CheckDigits(s, 11) is { } shape)
    {
        return shape;
    }
    // Digit values: d[0] century and sex, d[1..7] YYMMDD, d[7..10] serial, d[10] check.
    var d = DigitsOf(s);
    // The first digit is 1-8: odd for men, even for women, with each pair naming a century
    // (1-2 the 1800s, 3-4 the 1900s, 5-6 the 2000s, 7-8 the 2100s). 0 or 9 is Structure.
    if (d[0] is < 1 or > 8)
    {
        return E.Structure;
    }
    // Map each pair of first digits to its century: (d - 1) / 2 is 0, 1, 2 or 3.
    var century = 1800 + (d[0] - 1) / 2 * 100;
    // Positions 2-3 year, 4-5 month, 6-7 day; the full date must exist (else Date).
    if (!IsCalendarDate(century + Field(s[1..3]), Field(s[3..5]), Field(s[5..7])))
    {
        return E.Date;
    }
    // The eleventh digit is the two-pass Modulus-11 check shared with Lithuania.
    return BalticCheck(d) == d[10] ? null : E.Checksum;
}
/// <summary>
/// The Estonian and Lithuanian check digit over the first ten digits of <paramref name="d"/>:
/// the weighted sum with weights 1 2 3 4 5 6 7 8 9 1 modulo 11; if that remainder is 10 (not a
/// single digit), a second pass with weights 3 4 5 6 7 8 9 1 2 3; and if that is 10 as well,
/// the check is 0.
/// </summary>
private static int BalticCheck(int[] d)
{
    // First pass: first-level weights 1 to 9, then 1 again for the tenth digit.
    var check = WeightedSum(d, [1, 2, 3, 4, 5, 6, 7, 8, 9, 1]) % 11;
    // A remainder of 10 cannot be written as one digit, so the weights are shifted by two
    // (second-level weights 3 to 9, then 1 to 3) and the remainder taken again.
    if (check == 10)
    {
        check = WeightedSum(d, [3, 4, 5, 6, 7, 8, 9, 1, 2, 3]) % 11;
        // If the second pass also gives 10, the check digit is defined as 0.
        if (check == 10)
        {
            check = 0;
        }
    }
    // The resulting single digit, 0 to 9.
    return check;
}
// TESTS
/// <summary>Checks two pass modulus11 and century.</summary>
[Fact]
public void ChecksTwoPassModulus11AndCentury()
{
    Assert.Null(Id.Validate("50002290013"));
    Assert.Null(Id.Validate("37605030064"));
    Assert.Null(Id.Validate("30001010060"));
    Assert.Equal(E.Structure, Id.Validate("97605030299"));
    Assert.Equal(E.Date, Id.Validate("10002290013"));
    Assert.Equal(E.Checksum, Id.Validate("37605030290"));
}
