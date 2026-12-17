// ==== eesti-isikukood
/// The longest compact form a valid value can have.
const max_compact_length: usize = 11;

fn validateCompact(s: []const u8) ?ErrorKind {
    // Only digits (else Characters), exactly eleven (else Length).
    if (checkDigits(s, &.{11})) |e| return e;
    // Digit values: d[0] century and sex, d[1..7] YYMMDD, d[7..10] serial, d[10] check.
    var buf: [11]i64 = undefined;
    const d = digitsOf(s, &buf);
    // The first digit is 1-8: odd for men, even for women, with each pair naming a century
    // (1-2 the 1800s, 3-4 the 1900s, 5-6 the 2000s, 7-8 the 2100s). 0 or 9 is Structure.
    if (!(d[0] >= 1 and d[0] <= 8)) return .structure;
    // Map each pair of first digits to its century: (d - 1) / 2 is 0, 1, 2 or 3.
    const century = 1800 + @divTrunc(d[0] - 1, 2) * 100;
    // Positions 2-3 year, 4-5 month, 6-7 day; the full date must exist (else Date).
    if (!isCalendarDate(century + field(s[1..3]), field(s[3..5]), field(s[5..7]))) return .date;
    // The eleventh digit is the two-pass Modulus-11 check shared with Lithuania.
    if (balticCheck(d) == d[10]) return null;
    return .checksum;
}

/// The Estonian and Lithuanian check digit over the first ten digits of `d`: the weighted sum
/// with weights 1 2 3 4 5 6 7 8 9 1 modulo 11; if that remainder is 10 (not a single digit), a
/// second pass with weights 3 4 5 6 7 8 9 1 2 3; and if that is 10 as well, the check is 0.
fn balticCheck(d: []const i64) i64 {
    // First pass: first-level weights 1 to 9, then 1 again for the tenth digit.
    var chk = @mod(weightedSum(d, &.{ 1, 2, 3, 4, 5, 6, 7, 8, 9, 1 }), 11);
    // A remainder of 10 cannot be written as one digit, so the weights are shifted by two
    // (second-level weights 3 to 9, then 1 to 3) and the remainder taken again.
    if (chk == 10) {
        chk = @mod(weightedSum(d, &.{ 3, 4, 5, 6, 7, 8, 9, 1, 2, 3 }), 11);
        // If the second pass also gives 10, the check digit is defined as 0.
        if (chk == 10) chk = 0;
    }
    // The resulting single digit, 0 to 9.
    return chk;
}
// TESTS
test "checks_two_pass_modulus11_and_century" {
    try expect("50002290013", null);
    try expect("37605030064", null);
    try expect("30001010060", null);
    try expect("97605030299", .structure);
    try expect("10002290013", .date);
    try expect("37605030290", .checksum);
}
