// Personal Identification Code (IK) — Estonia.
//
// The C# twin of the Rust crate `eesti-isikukood`: same rules, same error kinds, same worked
// examples. The contract is in spec/index.md.

using System;
using System.Diagnostics.CodeAnalysis;
using E = PublicProjects.EestiIsikukoodError;

namespace PublicProjects;

/// <summary>
/// Why a Personal Identification Code (IK) (Estonia) failed validation: which rule it broke.
/// </summary>
/// <remarks>
/// <see cref="EestiIsikukood.Validate"/> reports the first rule broken. The members are the same in every
/// identifier package of this family, and match the Rust crates' <c>Error</c> variants. A value
/// carries no part of the rejected input, so it is safe to log.
/// </remarks>
public enum EestiIsikukoodError
{
    /// <summary>
    /// Characters that cannot appear in this identifier. For this identifier: a character outside
    /// the identifier's alphabet, such as a letter where only digits belong, a lower-case letter,
    /// or a symbol.
    /// </summary>
    Characters,

    /// <summary>
    /// The wrong number of characters. For this identifier: too few or too many characters once
    /// separators are removed.
    /// </summary>
    Length,

    /// <summary>
    /// The check digit or check letter does not match. For this identifier: the check digit or
    /// check letter does not match the rest of the number, which usually means a typing mistake.
    /// </summary>
    Checksum,

    /// <summary>
    /// An embedded date of birth that is not a real calendar date. For this identifier: the
    /// embedded date of birth is not a real calendar date.
    /// </summary>
    Date,

    /// <summary>
    /// Another structural rule of the scheme (an unassigned prefix, a reserved block, an impossible
    /// serial). For this identifier: a rule of the scheme is broken, such as an unassigned prefix,
    /// a reserved block, a region code that does not exist, or a serial that is never issued.
    /// </summary>
    Structure,
}

/// <summary>
/// The exception thrown by <see cref="EestiIsikukood.Parse(string)"/>. Its <see cref="Error"/> names the
/// rule that failed, and its message is the fixed description of that rule: it never carries any
/// part of the rejected input, so it is safe to log.
/// </summary>
public sealed class EestiIsikukoodException : FormatException
{
    /// <summary>Makes the exception for a failed validation with an unspecified rule.</summary>
    public EestiIsikukoodException()
        : this(E.Characters)
    {
    }

    /// <summary>Makes the exception for one rule.</summary>
    /// <param name="error">The rule that failed.</param>
    public EestiIsikukoodException(E error)
        : base(EestiIsikukood.Describe(error))
    {
        Error = error;
    }

    /// <summary>Makes the exception with a custom message.</summary>
    /// <param name="message">The message.</param>
    public EestiIsikukoodException(string message)
        : base(message)
    {
    }

    /// <summary>Makes the exception with a custom message and an inner exception.</summary>
    /// <param name="message">The message.</param>
    /// <param name="innerException">The exception that caused this one.</param>
    public EestiIsikukoodException(string message, Exception innerException)
        : base(message, innerException)
    {
    }

    /// <summary>The rule that failed.</summary>
    public E Error { get; }
}

/// <summary>
/// A Personal Identification Code (IK) (Estonia) that has passed Validate, held in its compact
/// form, together with the static functions that validate one.
/// </summary>
/// <remarks>
/// <para>
/// Eleven digits in the form GYYMMDDSSSC: G encodes sex and century of birth (1–2 for the 19th
/// century, 3–4 for the 20th, 5–6 for the 21st, with odd numbers male and even female); YYMMDD is
/// the date of birth; SSS is a serial number; and C is a Modulus-11 check digit.
/// </para>
/// <para>
/// Eleven digits: a century-and-sex digit (1 to 8), YYMMDD, a serial and a check digit from weights
/// 1 2 3 4 5 6 7 8 9 1 modulo 11, or, when that is 10, weights 3 4 5 6 7 8 9 1 2 3 (and 0 if that
/// is 10 too).
/// </para>
/// <para>
/// The only ways to make a value are <see cref="Parse(string)"/> and
/// <see cref="TryParse(string?, out EestiIsikukood)"/>, and each validates first, so holding one proves the
/// value is well formed. Equality uses the compact form, so two spellings of the same identifier
/// are equal. A valid value is well formed; it does not prove that the identifier was issued.
/// </para>
/// </remarks>
/// <example>
/// <code>
/// EestiIsikukood.Validate("37605030299"); // null
/// EestiIsikukood.Parse("37605030299").Value; // "37605030299"
/// </code>
/// </example>
public readonly struct EestiIsikukood : IEquatable<EestiIsikukood>, IParsable<EestiIsikukood>
{
    private readonly string? _value;

    private EestiIsikukood(string value)
    {
        _value = value;
    }

    /// <summary>The identifier in its <see cref="Compact"/> form.</summary>
    /// <remarks>The <c>default</c> value, which was never validated, gives an empty string.</remarks>
    public string Value => _value ?? string.Empty;

    /// <summary>
    /// Validates a Personal Identification Code (IK) (Estonia). The value is first reduced to its
    /// <see cref="Compact"/> form; the rules then run in order and the first one broken is
    /// returned.
    /// </summary>
    /// <remarks>
    /// The errors this identifier can report, in the order they are tried:
    /// <list type="bullet">
    /// <item><description><c>Characters</c>: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.</description></item>
    /// <item><description><c>Length</c>: too few or too many characters once separators are removed.</description></item>
    /// <item><description><c>Structure</c>: a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued.</description></item>
    /// <item><description><c>Date</c>: the embedded date of birth is not a real calendar date.</description></item>
    /// <item><description><c>Checksum</c>: the check digit or check letter does not match the rest of the number, which usually means a typing mistake.</description></item>
    /// </list>
    /// </remarks>
    /// <param name="value">The identifier as typed or stored, with or without separators.</param>
    /// <returns>
    /// <c>null</c> when every rule passes, otherwise the first rule broken. A passing value is
    /// well formed; it is not proof that the identifier was issued.
    /// </returns>
    /// <exception cref="ArgumentNullException"><paramref name="value"/> is null.</exception>
    public static E? Validate(string value)
    {
        ArgumentNullException.ThrowIfNull(value);
        // Separators are removed first, then the identifier's own rules run on what remains.
        return ValidateCompact(CompactUnchecked(value));
    }

    /// <summary>True when <see cref="Validate"/> accepts the identifier.</summary>
    /// <param name="value">The identifier as typed or stored; null is not valid.</param>
    /// <returns>Whether the identifier is well formed.</returns>
    public static bool IsValid([NotNullWhen(true)] string? value) =>
        value is not null && Validate(value) is null;

    /// <summary>
    /// The identifier with its separators (space, dot, dash, slash) removed; nothing else is
    /// touched.
    /// </summary>
    /// <remarks>
    /// <see cref="Validate"/> calls this first, and <see cref="EestiIsikukood"/> stores its result. It
    /// never fails on a string: validation, not normalization, decides whether a value is
    /// acceptable. Applying it twice gives the same result as applying it once.
    /// </remarks>
    /// <param name="value">The identifier as typed or stored.</param>
    /// <returns>The compact form.</returns>
    /// <exception cref="ArgumentNullException"><paramref name="value"/> is null.</exception>
    public static string Compact(string value)
    {
        ArgumentNullException.ThrowIfNull(value);
        return CompactUnchecked(value);
    }

    /// <summary>
    /// A short lower-case description of a rule, the same text as the Rust crate's
    /// <c>Display</c>. It never carries any part of the input.
    /// </summary>
    /// <param name="error">The rule.</param>
    /// <returns>The fixed description of the rule.</returns>
    public static string Describe(E error) => error switch
    {
        E.Characters => "characters that cannot appear in this identifier",
        E.Length => "the wrong number of characters",
        E.Checksum => "the check digit or check letter does not match",
        E.Date => "an embedded date that is not a real calendar date",
        E.Structure => "a structural rule of the scheme is broken",
        _ => throw new ArgumentOutOfRangeException(nameof(error)),
    };

    /// <summary>Validates the identifier and keeps its <see cref="Compact"/> form.</summary>
    /// <param name="value">The identifier as typed or stored.</param>
    /// <returns>The validated identifier.</returns>
    /// <exception cref="ArgumentNullException"><paramref name="value"/> is null.</exception>
    /// <exception cref="EestiIsikukoodException">
    /// The identifier breaks a rule; <see cref="EestiIsikukoodException.Error"/> names the first one.
    /// </exception>
    public static EestiIsikukood Parse(string value)
    {
        ArgumentNullException.ThrowIfNull(value);
        string normalized = CompactUnchecked(value);
        if (ValidateCompact(normalized) is { } error)
        {
            throw new EestiIsikukoodException(error);
        }
        return new EestiIsikukood(normalized);
    }

    /// <summary>Validates the identifier and, when it passes, keeps its compact form.</summary>
    /// <param name="value">The identifier as typed or stored; null is not valid.</param>
    /// <param name="result">The validated identifier, or <c>default</c> when it is invalid.</param>
    /// <returns>Whether the identifier is well formed.</returns>
    public static bool TryParse([NotNullWhen(true)] string? value, out EestiIsikukood result)
    {
        if (value is not null)
        {
            string normalized = CompactUnchecked(value);
            if (ValidateCompact(normalized) is null)
            {
                result = new EestiIsikukood(normalized);
                return true;
            }
        }
        result = default;
        return false;
    }

    /// <inheritdoc cref="Parse(string)"/>
    /// <param name="s">The identifier as typed or stored.</param>
    /// <param name="provider">Ignored: the rules do not depend on culture.</param>
    static EestiIsikukood IParsable<EestiIsikukood>.Parse(string s, IFormatProvider? provider) => Parse(s);

    /// <inheritdoc cref="TryParse(string?, out EestiIsikukood)"/>
    /// <param name="s">The identifier as typed or stored.</param>
    /// <param name="provider">Ignored: the rules do not depend on culture.</param>
    /// <param name="result">The validated identifier, or <c>default</c> when it is invalid.</param>
    static bool IParsable<EestiIsikukood>.TryParse([NotNullWhen(true)] string? s, IFormatProvider? provider, out EestiIsikukood result) =>
        TryParse(s, out result);

    /// <summary>True when both hold the same compact form.</summary>
    /// <param name="other">The other identifier.</param>
    /// <returns>Whether the two are equal.</returns>
    public bool Equals(EestiIsikukood other) => string.Equals(Value, other.Value, StringComparison.Ordinal);

    /// <inheritdoc/>
    public override bool Equals(object? obj) => obj is EestiIsikukood other && Equals(other);

    /// <inheritdoc/>
    public override int GetHashCode() => StringComparer.Ordinal.GetHashCode(Value);

    /// <summary>The <see cref="Compact"/> form, without separators.</summary>
    /// <returns>The compact form.</returns>
    public override string ToString() => Value;

    /// <summary>True when both hold the same compact form.</summary>
    /// <param name="left">The first identifier.</param>
    /// <param name="right">The second identifier.</param>
    /// <returns>Whether the two are equal.</returns>
    public static bool operator ==(EestiIsikukood left, EestiIsikukood right) => left.Equals(right);

    /// <summary>True when the two hold different compact forms.</summary>
    /// <param name="left">The first identifier.</param>
    /// <param name="right">The second identifier.</param>
    /// <returns>Whether the two differ.</returns>
    public static bool operator !=(EestiIsikukood left, EestiIsikukood right) => !left.Equals(right);

    // -----------------------------------------------------------------------------------------
    // The validator. It receives the compact form and applies the scheme's rules in order,
    // returning the first rule broken, or null when every rule passes. It returns exactly what
    // the Rust crate's validator returns for the same input.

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

    /// <summary>Separators removed; see <see cref="Compact"/>.</summary>
    private static string CompactUnchecked(string value) => StripSeparators(value);

    // -----------------------------------------------------------------------------------------
    // Private helpers. Each identifier package carries its own copy of the helpers it uses, so
    // the packages share no code and have no dependencies.

    /// <summary>The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.</summary>
    private static string StripSeparators(string value)
    {
        var chars = new char[value.Length];
        var n = 0;
        foreach (var c in value)
        {
            if (c is not (' ' or '.' or '-' or '/'))
            {
                chars[n++] = c;
            }
        }
        return new string(chars, 0, n);
    }

    /// <summary>True when <paramref name="s"/> is non-empty and every character is an ASCII digit.</summary>
    private static bool IsDigits(string s)
    {
        if (s.Length == 0)
        {
            return false;
        }
        foreach (var c in s)
        {
            if (c is < '0' or > '9')
            {
                return false;
            }
        }
        return true;
    }

    /// <summary>
    /// Every character a digit (else <c>Characters</c>), and one of the allowed lengths (else
    /// <c>Length</c>); <c>null</c> when both hold.
    /// </summary>
    private static E? CheckDigits(string s, params int[] lengths)
    {
        if (!IsDigits(s))
        {
            return E.Characters;
        }
        if (Array.IndexOf(lengths, s.Length) < 0)
        {
            return E.Length;
        }
        return null;
    }

    /// <summary>The value of each character of an all-digit string.</summary>
    private static int[] DigitsOf(string s)
    {
        var digits = new int[s.Length];
        for (var i = 0; i < s.Length; i++)
        {
            digits[i] = s[i] - '0';
        }
        return digits;
    }

    /// <summary>The decimal value of an all-digit string; a value too large for a long saturates.</summary>
    private static long Number(string s)
    {
        long n = 0;
        foreach (var c in s)
        {
            long d = (c - '0') & 0xFFFF;
            n = n > (long.MaxValue - d) / 10 ? long.MaxValue : n * 10 + d;
        }
        return n;
    }

    /// <summary>The decimal value of a short all-digit field (a day, a month, a year).</summary>
    private static int Field(string s) => (int)Math.Min(Number(s), int.MaxValue);

    /// <summary>The sum of each digit times its weight, over as many digits as both lists have.</summary>
    private static int WeightedSum(int[] digits, int[] weights)
    {
        var sum = 0;
        var n = Math.Min(digits.Length, weights.Length);
        for (var i = 0; i < n; i++)
        {
            sum += digits[i] * weights[i];
        }
        return sum;
    }

    /// <summary>True when year, month (1 to 12) and day name a real calendar day; the year is a full year.</summary>
    private static bool IsCalendarDate(int year, int month, int day)
    {
        var leap = (year % 4 == 0 && year % 100 != 0) || year % 400 == 0;
        var last = month switch
        {
            1 or 3 or 5 or 7 or 8 or 10 or 12 => 31,
            4 or 6 or 9 or 11 => 30,
            2 => leap ? 29 : 28,
            _ => 0,
        };
        return day >= 1 && day <= last;
    }
}
