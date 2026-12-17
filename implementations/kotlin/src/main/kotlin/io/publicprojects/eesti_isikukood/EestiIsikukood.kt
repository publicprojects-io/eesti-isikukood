package io.publicprojects.eesti_isikukood

/**
 * A Personal Identification Code (IK) (Estonia) that has passed validate, held in its compact form;
 * its companion object holds the functions that validate one.
 *
 * Eleven digits in the form GYYMMDDSSSC: G encodes sex and century of birth (1–2 for the 19th
 * century, 3–4 for the 20th, 5–6 for the 21st, with odd numbers male and even female); YYMMDD is
 * the date of birth; SSS is a serial number; and C is a Modulus-11 check digit.
 *
 * Eleven digits: a century-and-sex digit (1 to 8), YYMMDD, a serial and a check digit from weights
 * 1 2 3 4 5 6 7 8 9 1 modulo 11, or, when that is 10, weights 3 4 5 6 7 8 9 1 2 3 (and 0 if that is
 * 10 too).
 *
 * Nothing is repaired: a value is never trimmed to length, padded, re-cased or guessed. A value
 * that passes is well formed; it does not prove that the identifier was issued.
 *
 * The constructor is private: the only ways to make a value are [parse] and [parseOrNull], and
 * both validate first, so holding one proves the value is well formed. Equality uses the compact
 * form, so two spellings of the same identifier are equal. This is a plain class rather than a
 * value class so that Java callers see ordinary method names.
 *
 * This package is the Kotlin twin of the Rust crate `eesti-isikukood`: same rules, same error
 * kinds, same worked examples. The contract is in `spec/index.md`.
 *
 * ```kotlin
 * EestiIsikukood.validate("37605030299") // null
 * EestiIsikukood.parse("37605030299").value // "37605030299"
 * ```
 *
 * @property value The identifier in its [compact] form.
 */
class EestiIsikukood private constructor(val value: String) : Comparable<EestiIsikukood> {
    /** True when both hold the same compact form. */
    override fun equals(other: Any?): Boolean = other is EestiIsikukood && value == other.value

    override fun hashCode(): Int = value.hashCode()

    /** Orders by the compact form. */
    override fun compareTo(other: EestiIsikukood): Int = value.compareTo(other.value)

    /** The [compact] form, without separators. */
    override fun toString(): String = value

    companion object {
        /**
         * Validates a Personal Identification Code (IK) (Estonia). The value is first
         * reduced to its [compact] form; the rules then run in order and the first one broken is
         * returned. The errors this identifier can report, in that order:
         *
         * - [ErrorKind.CHARACTERS]: a character outside the identifier's alphabet, such as a letter
         *   where only digits belong, a lower-case letter, or a symbol.
         * - [ErrorKind.LENGTH]: too few or too many characters once separators are removed.
         * - [ErrorKind.STRUCTURE]: a rule of the scheme is broken, such as an unassigned prefix, a
         *   reserved block, a region code that does not exist, or a serial that is never issued.
         * - [ErrorKind.DATE]: the embedded date of birth is not a real calendar date.
         * - [ErrorKind.CHECKSUM]: the check digit or check letter does not match the rest of the
         *   number, which usually means a typing mistake.
         *
         * @param value the identifier as typed or stored, with or without separators
         * @return null when every rule passes, otherwise the first rule broken. A passing value is
         *     well formed; it is not proof that the identifier was issued.
         */
        @JvmStatic
        fun validate(value: String): ErrorKind? =
            // Separators are removed first, then the identifier's own rules run on what remains.
            validateCompact(compactUnchecked(value))

        /**
         * True when [validate] accepts the identifier.
         *
         * @param value the identifier as typed or stored
         */
        @JvmStatic
        fun isValid(value: String): Boolean = validate(value) == null

        /**
         * The identifier with its separators (space, dot, dash, slash) removed; nothing else is
         * touched.
         *
         * [validate] calls this first, and [EestiIsikukood] stores its result. It never fails on a
         * string: validation, not normalization, decides whether a value is acceptable. Applying it
         * twice gives the same result as applying it once.
         *
         * @param value the identifier as typed or stored
         * @return the compact form
         */
        @JvmStatic
        fun compact(value: String): String = compactUnchecked(value)

        /**
         * Validates the identifier and keeps its [compact] form.
         *
         * @param value the identifier as typed or stored
         * @return the validated identifier
         * @throws IdentifierException naming the first rule broken
         */
        @JvmStatic
        fun parse(value: String): EestiIsikukood {
            validate(value)?.let { throw IdentifierException(it) }
            return EestiIsikukood(compactUnchecked(value))
        }

        /**
         * Like [parse], but returns null instead of throwing for an invalid value.
         *
         * @param value the identifier as typed or stored
         * @return the validated identifier, or null
         */
        @JvmStatic
        fun parseOrNull(value: String): EestiIsikukood? = if (isValid(value)) EestiIsikukood(compactUnchecked(value)) else null

        // -------------------------------------------------------------------------------------
        // The validator. It receives the compact form and applies the scheme's rules in order,
        // returning the first rule broken, or null when every rule passes. It returns exactly
        // what the Rust crate's validator returns for the same input.

        private fun validateCompact(s: String): ErrorKind? {
            // Only digits (else CHARACTERS), exactly eleven (else LENGTH).
            checkDigits(s, 11)?.let { return it }
            // Digit values: d[0] century and sex, d[1..7] YYMMDD, d[7..10] serial, d[10] check.
            val d = digitsOf(s)
            // The first digit is 1-8: odd for men, even for women, with each pair naming a century
            // (1-2 the 1800s, 3-4 the 1900s, 5-6 the 2000s, 7-8 the 2100s). 0 or 9 is STRUCTURE.
            if (d[0] < 1 || d[0] > 8) {
                return ErrorKind.STRUCTURE
            }
            // Map each pair of first digits to its century: (d - 1) / 2 is 0, 1, 2 or 3.
            val century = 1800 + (d[0] - 1) / 2 * 100
            // Positions 2-3 year, 4-5 month, 6-7 day; the full date must exist (else DATE).
            if (!isCalendarDate(
                    century + field(s.substring(1, 3)),
                    field(s.substring(3, 5)),
                    field(s.substring(5, 7)),
                )
            ) {
                return ErrorKind.DATE
            }
            // The eleventh digit is the two-pass Modulus-11 check shared with Lithuania.
            return if (balticCheck(d) == d[10]) null else ErrorKind.CHECKSUM
        }
        /**
         * The Estonian and Lithuanian check digit over the first ten digits of [d]: the weighted sum
         * with weights 1 2 3 4 5 6 7 8 9 1 modulo 11; if that remainder is 10 (not a single digit), a
         * second pass with weights 3 4 5 6 7 8 9 1 2 3; and if that is 10 as well, the check is 0.
         */
        private fun balticCheck(d: IntArray): Int {
            // First pass: first-level weights 1 to 9, then 1 again for the tenth digit.
            var check = weightedSum(d, intArrayOf(1, 2, 3, 4, 5, 6, 7, 8, 9, 1)) % 11
            // A remainder of 10 cannot be written as one digit, so the weights are shifted by two
            // (second-level weights 3 to 9, then 1 to 3) and the remainder taken again.
            if (check == 10) {
                check = weightedSum(d, intArrayOf(3, 4, 5, 6, 7, 8, 9, 1, 2, 3)) % 11
                // If the second pass also gives 10, the check digit is defined as 0.
                if (check == 10) {
                    check = 0
                }
            }
            // The resulting single digit, 0 to 9.
            return check
        }

        /** Separators removed; see [compact]. */
        private fun compactUnchecked(value: String): String = stripSeparators(value)
    }
}

// ---------------------------------------------------------------------------------------------
// Private helpers. Each identifier package carries its own copy of the helpers it uses, so the
// packages share no code and have no dependencies beyond the Kotlin standard library.

/** The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched. */
private fun stripSeparators(value: String): String =
    value.filter { it != ' ' && it != '.' && it != '-' && it != '/' }

/** True when [s] is non-empty and every character is an ASCII digit. */
private fun isDigits(s: String): Boolean = s.isNotEmpty() && s.all { it in '0'..'9' }

/**
 * Every character a digit (else [ErrorKind.CHARACTERS]), and one of the allowed [lengths] (else
 * [ErrorKind.LENGTH]); null when both hold.
 */
private fun checkDigits(s: String, vararg lengths: Int): ErrorKind? = when {
    !isDigits(s) -> ErrorKind.CHARACTERS
    s.length in lengths -> null
    else -> ErrorKind.LENGTH
}

/** The value of each character of an all-digit string. */
private fun digitsOf(s: String): IntArray = IntArray(s.length) { s[it] - '0' }

/** The decimal value of an all-digit string; a value too large for a Long saturates. */
private fun number(s: String): Long {
    var n = 0L
    for (c in s) {
        val d = (c.code - '0'.code) and 0xFFFF
        n = if (n > (Long.MAX_VALUE - d) / 10) Long.MAX_VALUE else n * 10 + d
    }
    return n
}

/** The decimal value of a short all-digit field (a day, a month, a year). */
private fun field(s: String): Int = minOf(number(s), Int.MAX_VALUE.toLong()).toInt()

/** The sum of each digit times its weight, over as many digits as both lists have. */
private fun weightedSum(digits: IntArray, weights: IntArray): Int {
    var sum = 0
    for (i in 0 until minOf(digits.size, weights.size)) {
        sum += digits[i] * weights[i]
    }
    return sum
}

/** True when [year], [month] (1 to 12) and [day] name a real calendar day; the year is a full year. */
private fun isCalendarDate(year: Int, month: Int, day: Int): Boolean {
    val leap = (year % 4 == 0 && year % 100 != 0) || year % 400 == 0
    val last = when (month) {
        1, 3, 5, 7, 8, 10, 12 -> 31
        4, 6, 9, 11 -> 30
        2 -> if (leap) 29 else 28
        else -> 0
    }
    return day in 1..last
}
