// ==== eesti-isikukood
// EXAMPLE: "37605030299"
/// Eleven digits: a century-and-sex digit (1 to 8), YYMMDD, a serial and a check digit from
/// weights 1 2 3 4 5 6 7 8 9 1 modulo 11, or, when that is 10, weights 3 4 5 6 7 8 9 1 2 3 (and
/// 0 if that is 10 too).
fn validate_compact(s: &str) -> Result<(), E> {
    // Only digits (else Characters), exactly eleven (else Length).
    check_digits(s, &[11])?;
    // Digit values: d[0] century and sex, d[1..7] YYMMDD, d[7..10] serial, d[10] check.
    let d = digits_of(s);
    // The first digit is 1-8: odd for men, even for women, with each pair naming a century
    // (1-2 the 1800s, 3-4 the 1900s, 5-6 the 2000s, 7-8 the 2100s). 0 or 9 is Structure.
    if !(1..=8).contains(&d[0]) {
        return Err(E::Structure);
    }
    // Map each pair of first digits to its century: (d - 1) / 2 is 0, 1, 2 or 3.
    let century = 1800 + (d[0] - 1) / 2 * 100;
    // Positions 2-3 year, 4-5 month, 6-7 day; the full date must exist (else Date).
    if !is_calendar_date(century + field(&s[1..3]), field(&s[3..5]), field(&s[5..7])) {
        return Err(E::Date);
    }
    // The eleventh digit is the two-pass Modulus-11 check shared with Lithuania.
    if baltic_check(&d) == d[10] { Ok(()) } else { Err(E::Checksum) }
}
/// The Estonian and Lithuanian check digit over the first ten digits of `d`: the weighted sum
/// with weights 1 2 3 4 5 6 7 8 9 1 modulo 11; if that remainder is 10 (not a single digit), a
/// second pass with weights 3 4 5 6 7 8 9 1 2 3; and if that is 10 as well, the check is 0.
fn baltic_check(d: &[u32]) -> u32 {
    // First pass: first-level weights 1 to 9, then 1 again for the tenth digit.
    let mut check = weighted_sum(d, &[1, 2, 3, 4, 5, 6, 7, 8, 9, 1]) % 11;
    // A remainder of 10 cannot be written as one digit, so the weights are shifted by two
    // (second-level weights 3 to 9, then 1 to 3) and the remainder taken again.
    if check == 10 {
        check = weighted_sum(d, &[3, 4, 5, 6, 7, 8, 9, 1, 2, 3]) % 11;
        // If the second pass also gives 10, the check digit is defined as 0.
        if check == 10 {
            check = 0;
        }
    }
    // The resulting single digit, 0 to 9.
    check
}
// TESTS
#[test]
fn checks_two_pass_modulus11_and_century() {
    assert_eq!(validate("50002290013"), Ok(()));
    assert_eq!(validate("37605030064"), Ok(()));
    assert_eq!(validate("30001010060"), Ok(()));
    assert_eq!(validate("97605030299"), Err(E::Structure));
    assert_eq!(validate("10002290013"), Err(E::Date));
    assert_eq!(validate("37605030290"), Err(E::Checksum));
}
