## Steps

The input `s` is the compact form of the value (see [Normalization](format.md#normalization)).

1. **Characters and length.** Every character of `s` must be an ASCII digit, else report
   `Characters`; `len(s)` must be 11, else report `Length`. This is `check_digits(s, [11])`.
2. **Century-and-sex digit.** `d = digits_of(s)`. `d[0]` must be 1 to 8, else report
   `Structure`.
3. **Date.** `century = 1800 + ((d[0] - 1) div 2) * 100` (1-2 the 1800s, 3-4 the 1900s, 5-6
   the 2000s, 7-8 the 2100s). `is_calendar_date(century + field(s[1..3]), field(s[3..5]),
   field(s[5..7]))` must hold, else report `Date`.
4. **Check digit.** `baltic_check(d)` must equal `d[10]`, else report `Checksum`.
5. Accept.

### baltic_check

`baltic_check(d)` computes the check digit over `d[0]` to `d[9]`: the weighted sum with weights
1 2 3 4 5 6 7 8 9 1 modulo 11; if that is 10, the weighted sum with weights 3 4 5 6 7 8 9 1 2 3
modulo 11; and if that is 10 as well, 0. The result is always 0 to 9.

```text
function baltic_check(d):
    check = weighted_sum(d, [1, 2, 3, 4, 5, 6, 7, 8, 9, 1]) mod 11
    if check == 10:
        check = weighted_sum(d, [3, 4, 5, 6, 7, 8, 9, 1, 2, 3]) mod 11
        if check == 10:
            check = 0
    return check
```

## Pseudocode

```text
function validate_compact(s):
    check_digits(s, [11])                                      # Characters, Length
    d = digits_of(s)
    if not (1 <= d[0] <= 8):
        report Structure                                       # Structure
    century = 1800 + ((d[0] - 1) div 2) * 100
    if not is_calendar_date(century + field(s[1..3]), field(s[3..5]), field(s[5..7])):
        report Date                                            # Date
    if baltic_check(d) != d[10]:
        report Checksum                                        # Checksum
    accept
```

## Notes

- Layout: `d[0]` century and sex (odd men, even women), `d[1..7]` YYMMDD, `d[7..10]` serial,
  `d[10]` check digit.
- Non-ASCII input fails step 1, so it is always `Characters`; so is the empty string.
