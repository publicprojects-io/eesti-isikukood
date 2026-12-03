defmodule PublicProjects.EestiIsikukood do
  @moduledoc ~S"""
  Validates the Personal Identification Code (IK) of Estonia (Isikukood (IK)).

  Eleven digits in the form GYYMMDDSSSC: G encodes sex and century of birth (1–2 for the 19th
  century, 3–4 for the 20th, 5–6 for the 21st, with odd numbers male and even female); YYMMDD is
  the date of birth; SSS is a serial number; and C is a Modulus-11 check digit.

  Eleven digits: a century-and-sex digit (1 to 8), YYMMDD, a serial and a check digit from weights
  1 2 3 4 5 6 7 8 9 1 modulo 11, or, when that is 10, weights 3 4 5 6 7 8 9 1 2 3 (and 0 if that
  is 10 too).

  The rules are tried in order and the first one broken is reported:

  * `:characters`: a character outside the identifier's alphabet, such as a letter where only
    digits belong, a lower-case letter, or a symbol.
  * `:length`: too few or too many characters once separators are removed.
  * `:structure`: a rule of the scheme is broken, such as an unassigned prefix, a reserved block,
    a region code that does not exist, or a serial that is never issued.
  * `:date`: the embedded date of birth is not a real calendar date.
  * `:checksum`: the check digit or check letter does not match the rest of the number, which
    usually means a typing mistake.

  Nothing is repaired: a value is never trimmed to length, padded, re-cased or guessed. A value
  that passes is well formed; it does not prove that the identifier was issued.

  ## Examples

      iex> PublicProjects.EestiIsikukood.validate("37605030299")
      :ok
      iex> PublicProjects.EestiIsikukood.validate("§7605030299")
      {:error, :characters}
      iex> PublicProjects.EestiIsikukood.compact("37605030299")
      "37605030299"

  This module is the Elixir twin of the Rust crate `eesti-isikukood`: same rules, same error
  kinds, same worked examples. The contract is in `spec/index.md`.
  """

  @enforce_keys [:value]
  defstruct [:value]

  @typedoc """
  A Personal Identification Code (IK) (Estonia) that has passed `validate/1`, held in its compact
  form. Make one with `parse/1` or `parse!/1`; two spellings of one identifier give equal structs.
  """
  @type t :: %__MODULE__{value: String.t()}

  @typedoc """
  Why an identifier failed validation: which rule it broke. The kinds are the same in every
  identifier package of this family, and match the Rust crates' `Error` variants:

  * `:characters`: Characters that cannot appear in this identifier. For this identifier: a
    character outside the identifier's alphabet, such as a letter where only digits belong, a
    lower-case letter, or a symbol.
  * `:length`: The wrong number of characters. For this identifier: too few or too many characters
    once separators are removed.
  * `:checksum`: The check digit or check letter does not match. For this identifier: the check
    digit or check letter does not match the rest of the number, which usually means a typing
    mistake.
  * `:date`: An embedded date of birth that is not a real calendar date. For this identifier: the
    embedded date of birth is not a real calendar date.
  * `:structure`: Another structural rule of the scheme (an unassigned prefix, a reserved block,
    an impossible serial). For this identifier: a rule of the scheme is broken, such as an
    unassigned prefix, a reserved block, a region code that does not exist, or a serial that is
    never issued.
  """
  @type kind :: :characters | :length | :checksum | :date | :structure

  defmodule Error do
    @moduledoc """
    Raised by `PublicProjects.EestiIsikukood.parse!/1` when a value fails validation. The `:kind`
    field is the rule broken; the message is `PublicProjects.EestiIsikukood.describe(kind)` and
    never contains any part of the input, so it is safe to log.
    """
    defexception [:kind]

    @type t :: %__MODULE__{kind: PublicProjects.EestiIsikukood.kind()}

    @impl true
    def message(%__MODULE__{kind: kind}), do: PublicProjects.EestiIsikukood.describe(kind)
  end

  @doc ~S"""
  Validates a Personal Identification Code (IK) (Estonia). The value is first reduced to its
  compact form; the rules then run in order and the first one broken is returned as `{:error,
  kind}`. Returns `:ok` when every rule passes. A passing value is well formed; it is not proof
  that the identifier was issued.

  ## Examples

      iex> PublicProjects.EestiIsikukood.validate("37605030299")
      :ok
      iex> PublicProjects.EestiIsikukood.validate("§7605030299")
      {:error, :characters}
  """
  @spec validate(String.t()) :: :ok | {:error, kind()}
  def validate(value) when is_binary(value) do
    # Separators are removed first, then the identifier's own rules run on what remains.
    validate_compact(compact_unchecked(value))
  end

  @doc ~S"""
  Returns `true` when `validate/1` accepts the identifier.

  ## Examples

      iex> PublicProjects.EestiIsikukood.valid?("37605030299")
      true
      iex> PublicProjects.EestiIsikukood.valid?("")
      false
  """
  @spec valid?(String.t()) :: boolean()
  def valid?(value) when is_binary(value), do: validate(value) == :ok

  @doc ~S"""
  Returns the form that is validated and stored. The identifier with its separators (space, dot,
  dash, slash) removed; nothing else is touched. It never fails: validation, not normalization,
  decides whether a value is acceptable. Applying it twice gives the same result as applying it
  once.

  ## Examples

      iex> PublicProjects.EestiIsikukood.compact("37605030299")
      "37605030299"
  """
  @spec compact(String.t()) :: String.t()
  def compact(value) when is_binary(value), do: compact_unchecked(value)

  @doc ~S"""
  Returns the fixed, lower-case description of an error kind, the same text as the Rust crate's
  `Display`. It never contains any part of the input.

  ## Examples

      iex> PublicProjects.EestiIsikukood.describe(:checksum)
      "the check digit or check letter does not match"
  """
  @spec describe(kind()) :: String.t()
  def describe(:characters), do: "characters that cannot appear in this identifier"

  def describe(:length), do: "the wrong number of characters"

  def describe(:checksum), do: "the check digit or check letter does not match"

  def describe(:date), do: "an embedded date that is not a real calendar date"

  def describe(:structure), do: "a structural rule of the scheme is broken"

  @doc ~S"""
  Validates the identifier and keeps its compact form in a `PublicProjects.EestiIsikukood` struct.

  ## Examples

      iex> PublicProjects.EestiIsikukood.parse("37605030299")
      {:ok, %PublicProjects.EestiIsikukood{value: "37605030299"}}
      iex> PublicProjects.EestiIsikukood.parse("§7605030299")
      {:error, :characters}
  """
  @spec parse(String.t()) :: {:ok, t()} | {:error, kind()}
  def parse(value) when is_binary(value) do
    case validate(value) do
      :ok -> {:ok, %__MODULE__{value: compact_unchecked(value)}}
      {:error, kind} -> {:error, kind}
    end
  end

  @doc ~S"""
  Like `parse/1`, but returns the struct itself and raises `PublicProjects.EestiIsikukood.Error` when the value
  is not valid.

  ## Examples

      iex> to_string(PublicProjects.EestiIsikukood.parse!("37605030299"))
      "37605030299"
      iex> PublicProjects.EestiIsikukood.parse!("§7605030299")
      ** (PublicProjects.EestiIsikukood.Error) characters that cannot appear in this identifier
  """
  @spec parse!(String.t()) :: t()
  def parse!(value) when is_binary(value) do
    case parse(value) do
      {:ok, id} -> id
      {:error, kind} -> raise Error, kind: kind
    end
  end

  defimpl String.Chars do
    def to_string(%{value: value}), do: value
  end

  # -------------------------------------------------------------------------------------------
  # The validator. It receives the compact form and applies the scheme's rules in order,
  # returning the first rule broken as {:error, kind}, or :ok when every rule passes. It
  # returns exactly what the Rust crate's validator returns for the same input.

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

  # Removes separators; see compact/1.
  defp compact_unchecked(value) do
    strip_separators(value)
  end

  # -------------------------------------------------------------------------------------------
  # Private helpers. Each identifier package carries its own copy of the helpers it uses, so
  # the packages share no code and have no dependencies.

  # The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
  # The separators are ASCII, so working on bytes leaves every multi-byte character intact.
  defp strip_separators(value) do
    for <<b <- value>>, b not in [?\s, ?., ?-, ?/], into: "", do: <<b>>
  end

  # True when `s` is non-empty and every byte is an ASCII digit.
  defp is_digits(s) do
    s != "" and Enum.all?(:binary.bin_to_list(s), &(&1 in ?0..?9))
  end

  # Every byte a digit (else :characters), and one of the allowed lengths (else :length).
  defp check_digits(s, lengths) do
    cond do
      not is_digits(s) -> {:error, :characters}
      byte_size(s) not in lengths -> {:error, :length}
      true -> :ok
    end
  end

  # The value of each byte of an all-digit string, as a list.
  defp digits_of(s) do
    for <<b <- s>>, do: rem(b + 208, 256)
  end

  # The decimal value of an all-digit string; long input saturates at 2^64 - 1, as Rust's u64.
  defp number(s) do
    for <<b <- s>>, reduce: 0 do
      n -> min(n * 10 + rem(b + 208, 256), 18_446_744_073_709_551_615)
    end
  end

  # The decimal value of a short all-digit field (a day, a month, a year); saturates at 2^32 - 1.
  defp field(s) do
    min(number(s), 4_294_967_295)
  end

  # The sum of each digit times its weight, over as many digits as there are weights.
  defp weighted_sum(digits, weights) do
    digits |> Enum.zip(weights) |> Enum.map(fn {d, w} -> d * w end) |> Enum.sum()
  end

  # True when year, month (1 to 12) and day name a real calendar day; the year is a full year.
  defp is_calendar_date(year, month, day) do
    leap = (rem(year, 4) == 0 and rem(year, 100) != 0) or rem(year, 400) == 0

    last =
      case month do
        m when m in [1, 3, 5, 7, 8, 10, 12] -> 31
        m when m in [4, 6, 9, 11] -> 30
        2 -> if leap, do: 29, else: 28
        _ -> 0
      end

    day >= 1 and day <= last
  end
end
