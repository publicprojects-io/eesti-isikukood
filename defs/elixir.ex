# ==== eesti-isikukood
defp validate_compact(s) do
  # Only digits (else Characters), exactly eleven (else Length).
  with :ok <- check_digits(s, [11]) do
    # Digit values: d[0] century and sex, d[1..7] YYMMDD, d[7..10] serial, d[10] check.
    d = digits_of(s)
    first = hd(d)

    cond do
      # The first digit is 1-8: odd for men, even for women, with each pair naming a century
      # (1-2 the 1800s, 3-4 the 1900s, 5-6 the 2000s, 7-8 the 2100s). 0 or 9 is Structure.
      first not in 1..8 ->
        {:error, :structure}

      # Map each pair of first digits to its century: (d - 1) / 2 is 0, 1, 2 or 3.
      # Positions 2-3 year, 4-5 month, 6-7 day; the full date must exist (else Date).
      not is_calendar_date(
        1800 + div(first - 1, 2) * 100 + field(binary_part(s, 1, 2)),
        field(binary_part(s, 3, 2)),
        field(binary_part(s, 5, 2))
      ) ->
        {:error, :date}

      # The eleventh digit is the two-pass Modulus-11 check shared with Lithuania.
      baltic_check(d) == Enum.at(d, 10) ->
        :ok

      true ->
        {:error, :checksum}
    end
  end
end

# The Estonian and Lithuanian check digit over the first ten digits of `d`: the weighted sum
# with weights 1 2 3 4 5 6 7 8 9 1 modulo 11; if that remainder is 10 (not a single digit), a
# second pass with weights 3 4 5 6 7 8 9 1 2 3; and if that is 10 as well, the check is 0.
defp baltic_check(d) do
  # First pass: first-level weights 1 to 9, then 1 again for the tenth digit.
  check = rem(weighted_sum(d, [1, 2, 3, 4, 5, 6, 7, 8, 9, 1]), 11)

  # A remainder of 10 cannot be written as one digit, so the weights are shifted by two
  # (second-level weights 3 to 9, then 1 to 3) and the remainder taken again.
  if check == 10 do
    second = rem(weighted_sum(d, [3, 4, 5, 6, 7, 8, 9, 1, 2, 3]), 11)
    # If the second pass also gives 10, the check digit is defined as 0.
    if second == 10, do: 0, else: second
  else
    # The resulting single digit, 0 to 9.
    check
  end
end
# TESTS
test "checks two pass modulus11 and century" do
  expect("50002290013", :ok)
  expect("37605030064", :ok)
  expect("30001010060", :ok)
  expect("97605030299", :structure)
  expect("10002290013", :date)
  expect("37605030290", :checksum)
end
