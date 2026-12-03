//! # Personal Identification Code (IK) — Estonia
//!
//! Validate the Personal Identification Code (IK) of Estonia (Isikukood (IK)).
//!
//! Eleven digits in the form GYYMMDDSSSC: G encodes sex and century of birth (1–2 for the 19th
//! century, 3–4 for the 20th, 5–6 for the 21st, with odd numbers male and even female); YYMMDD is
//! the date of birth; SSS is a serial number; and C is a Modulus-11 check digit.
//!
//! **Where to find it:** Estonian ID card (ID-kaart), passport, residence permit, driving licence,
//! and digital signing services such as Smart-ID and Mobiil-ID.
//!
//! |  |  |
//! |---|---|
//! | Country | Estonia (Eesti), ISO 3166 code `EE` |
//! | Identifier | Personal Identification Code (IK) |
//! | Native name | Isikukood (IK) |
//! | Check digit | yes, verified by this crate |
//! | Errors this crate can report | [`Error::Characters`], [`Error::Length`], [`Error::Structure`], [`Error::Date`], [`Error::Checksum`] |
//!
//! ## Format
//!
//! 11 digits in the form GYYMMDDSSSC: G is sex and century (odd male, even female; 1-2 19th c., 3-4
//! 20th c., 5-6 21st c.), SSS distinguishes persons born the same day, C is a checksum.
//!
//! ## Validation rules
//!
//! Eleven digits: a century-and-sex digit (1 to 8), YYMMDD, a serial and a check digit from weights
//! 1 2 3 4 5 6 7 8 9 1 modulo 11, or, when that is 10, weights 3 4 5 6 7 8 9 1 2 3 (and 0 if that
//! is 10 too).
//!
//! The rules are tried in order and the first one broken is reported:
//!
//! - [`Error::Characters`]: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
//! - [`Error::Length`]: too few or too many characters once separators are removed.
//! - [`Error::Structure`]: a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued.
//! - [`Error::Date`]: the embedded date of birth is not a real calendar date.
//! - [`Error::Checksum`]: the check digit or check letter does not match the rest of the number, which usually means a typing mistake.
//!
//! A string that breaks a rule is invalid data, so it is reported, never repaired: nothing is
//! trimmed to length, padded, re-cased or guessed. A value that passes is well formed; it does not
//! prove that the identifier was issued, or that it belongs to the person presenting it.
//!
//! ## Normalization
//!
//! The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
//! See [`compact`].
//!
//! ## Quick start
//!
//! ```
//! use eesti_isikukood::{is_valid, validate, Error};
//!
//! assert_eq!(validate("37605030299"), Ok(()));
//! assert!(is_valid("37605030299"));
//! assert_eq!(validate("§7605030299"), Err(Error::Characters));
//! ```
//!
//! ## Handling errors
//!
//! Every [`Error`] variant names the rule that failed, so a form can say exactly what is wrong.
//!
//! ```
//! use eesti_isikukood::{validate, Error};
//!
//! match validate("37605030299") {
//!     Ok(()) => println!("valid"),
//!     Err(Error::Characters) => println!("characters: {error_text}", error_text = Error::Characters),
//!     Err(Error::Length) => println!("length: {error_text}", error_text = Error::Length),
//!     Err(Error::Structure) => println!("structure: {error_text}", error_text = Error::Structure),
//!     Err(Error::Date) => println!("date: {error_text}", error_text = Error::Date),
//!     Err(Error::Checksum) => println!("checksum: {error_text}", error_text = Error::Checksum),
//!     Err(other) => println!("invalid: {other}"),
//! }
//! ```
//!
//! ## Keeping a validated value
//!
//! [`EestiIsikukood`] holds an identifier that has passed [`validate`], in its [`compact`] form, so
//! code that
//! receives one never needs to validate it again.
//!
//! ```
//! use eesti_isikukood::EestiIsikukood;
//!
//! let id: EestiIsikukood = "37605030299".parse()?;
//! assert_eq!(id.as_str(), "37605030299");
//! # Ok::<(), eesti_isikukood::Error>(())
//! ```
//!
//! ## Worked examples
//!
//! ```
//! use eesti_isikukood::{validate, Error};
//!
//! assert_eq!(validate("37605030299"), Ok(()));
//! assert_eq!(validate("37605030298"), Err(Error::Checksum));
//! assert_eq!(validate("07605030299"), Err(Error::Structure));
//! assert_eq!(validate("97605030299"), Err(Error::Structure));
//! assert_eq!(validate("37613030299"), Err(Error::Date));
//! assert_eq!(validate("3760503029"), Err(Error::Length));
//! assert_eq!(validate("3760503029x"), Err(Error::Characters));
//! assert_eq!(validate("50002290013"), Ok(()));
//! assert_eq!(validate("37605030064"), Ok(()));
//! assert_eq!(validate("30001010060"), Ok(()));
//! assert_eq!(validate("10002290013"), Err(Error::Date));
//! assert_eq!(validate("37605030290"), Err(Error::Checksum));
//! assert_eq!(validate("§7605030299"), Err(Error::Characters));
//! ```
//!
//! ## Privacy
//!
//! A national identifier is personal data. Validate it where it is entered, store it only where
//! it is needed, and keep it out of logs, URLs and error messages. This crate never logs, stores or
//! transmits anything; [`Error`] values carry no part of the input.
//!
//! ## Specification
//!
//! The contract this crate implements, with every rule and worked example, is in `spec/index.md`
//! in the crate's source. The spec is the source of truth: a change to a rule changes the spec,
//! the code, this documentation and the tests together.
//!
//! ## References
//!
//! - [National identification number — Estonia](https://en.wikipedia.org/wiki/National_identification_number#Estonia)
//! - Lily Design System `eesti-isikukood-input` and `eesti-isikukood-view` components, whose documented format
//!   and validator this crate follows.
//!
#![forbid(unsafe_code)]
#![deny(missing_docs)]
#![deny(clippy::pedantic)]

use core::fmt;
use core::str::FromStr;

/// Why an identifier failed validation: which rule it broke.
///
/// [`validate`] reports the first rule broken. The variants are the same in every identifier
/// crate of this family, so code that handles several identifiers can treat their errors alike.
/// An `Error` carries no part of the rejected input, so it is safe to log.
///
/// # Examples
///
/// ```
/// use eesti_isikukood::{validate, Error};
///
/// let error = validate("§7605030299").unwrap_err();
/// assert_eq!(error, Error::Characters);
/// assert_eq!(error.to_string(), "characters that cannot appear in this identifier");
/// ```
#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash, PartialOrd, Ord)]
pub enum Error {
    /// Characters that cannot appear in this identifier. This crate reports it for a character
    /// outside the identifier's alphabet, such as a letter where only digits belong, a lower-case
    /// letter, or a symbol.
    ///
    /// ```
    /// assert_eq!(eesti_isikukood::validate("3760503029x"), Err(eesti_isikukood::Error::Characters));
    /// ```
    Characters,

    /// The wrong number of characters. This crate reports it for too few or too many characters
    /// once separators are removed.
    ///
    /// ```
    /// assert_eq!(eesti_isikukood::validate("3760503029"), Err(eesti_isikukood::Error::Length));
    /// ```
    Length,

    /// The check digit or check letter does not match. This crate reports it for the check digit or
    /// check letter does not match the rest of the number, which usually means a typing mistake.
    ///
    /// ```
    /// assert_eq!(eesti_isikukood::validate("37605030298"), Err(eesti_isikukood::Error::Checksum));
    /// ```
    Checksum,

    /// An embedded date of birth that is not a real calendar date. This crate reports it for the
    /// embedded date of birth is not a real calendar date.
    ///
    /// ```
    /// assert_eq!(eesti_isikukood::validate("37613030299"), Err(eesti_isikukood::Error::Date));
    /// ```
    Date,

    /// Another structural rule of the scheme (an unassigned prefix, a reserved block, an impossible
    /// serial). This crate reports it for a rule of the scheme is broken, such as an unassigned
    /// prefix, a reserved block, a region code that does not exist, or a serial that is never
    /// issued.
    ///
    /// ```
    /// assert_eq!(eesti_isikukood::validate("07605030299"), Err(eesti_isikukood::Error::Structure));
    /// ```
    Structure,
}

/// Writes a short lower-case description of the rule that failed, suitable for a log line or
/// as the basis of a user-facing message.
impl fmt::Display for Error {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        f.write_str(match self {
            Self::Characters => "characters that cannot appear in this identifier",
            Self::Length => "the wrong number of characters",
            Self::Checksum => "the check digit or check letter does not match",
            Self::Date => "an embedded date that is not a real calendar date",
            Self::Structure => "a structural rule of the scheme is broken",
        })
    }
}

/// `Error` is a standard error, so it works with `?`, `Box<dyn std::error::Error>` and error
/// reporting crates.
impl std::error::Error for Error {}

/// Short alias used by the validator below, so that each rule reads `Err(E::Checksum)`.
type E = Error;

/// Validates a Personal Identification Code (IK) (Estonia).
///
/// Eleven digits: a century-and-sex digit (1 to 8), YYMMDD, a serial and a check digit from weights
/// 1 2 3 4 5 6 7 8 9 1 modulo 11, or, when that is 10, weights 3 4 5 6 7 8 9 1 2 3 (and 0 if that
/// is 10 too).
///
/// The value is first reduced to its [`compact`] form; the rules then run in order and the
/// first one broken is returned.
///
/// # Arguments
///
/// * `value` — the identifier as typed or stored, with or without separators.
///
/// # Returns
///
/// `Ok(())` when every rule passes. A passing value is well formed; it is not proof that the
/// identifier was issued.
///
/// # Errors
///
/// - [`Error::Characters`]: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
/// - [`Error::Length`]: too few or too many characters once separators are removed.
/// - [`Error::Structure`]: a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued.
/// - [`Error::Date`]: the embedded date of birth is not a real calendar date.
/// - [`Error::Checksum`]: the check digit or check letter does not match the rest of the number, which usually means a typing mistake.
///
/// # Examples
///
/// ```
/// use eesti_isikukood::{validate, Error};
///
/// assert_eq!(validate("37605030299"), Ok(()));
/// assert_eq!(validate("§7605030299"), Err(Error::Characters));
/// ```
pub fn validate(value: &str) -> Result<(), Error> {
    // Separators are removed first, then the identifier's own rules run on what remains.
    validate_compact(&compact(value))
}

/// True when [`validate`] accepts the identifier.
///
/// Use it where only a yes or no is needed, such as filtering a list; use [`validate`] when the
/// reason for a rejection matters.
///
/// # Examples
///
/// ```
/// use eesti_isikukood::is_valid;
///
/// assert!(is_valid("37605030299"));
/// assert!(!is_valid(""));
/// ```
#[must_use]
pub fn is_valid(value: &str) -> bool {
    validate(value).is_ok()
}

/// A Personal Identification Code (IK) (Estonia) that has passed [`validate`], held in its
/// [`compact`] form.
///
/// The only ways to make one are [`EestiIsikukood::parse`], [`str::parse`] and [`TryFrom<&str>`], and each
/// validates first, so holding a `EestiIsikukood` proves the value is well formed. Equality, ordering
/// and hashing use the compact form, so two spellings of the same identifier compare equal.
///
/// # Examples
///
/// ```
/// use eesti_isikukood::EestiIsikukood;
///
/// let id: EestiIsikukood = "37605030299".parse()?;
/// assert_eq!(id.as_str(), "37605030299");
/// assert_eq!(id.to_string(), "37605030299");
/// # Ok::<(), eesti_isikukood::Error>(())
/// ```
#[derive(Debug, Clone, PartialEq, Eq, Hash, PartialOrd, Ord)]
pub struct EestiIsikukood(String);

impl EestiIsikukood {
    /// Validates the identifier and keeps its [`compact`] form.
    ///
    /// # Errors
    ///
    /// The first rule the identifier breaks, as an [`Error`]; see [`validate`].
    ///
    /// # Examples
    ///
    /// ```
    /// use eesti_isikukood::{EestiIsikukood, Error};
    ///
    /// assert!(EestiIsikukood::parse("37605030299").is_ok());
    /// assert_eq!(EestiIsikukood::parse("§7605030299"), Err(Error::Characters));
    /// ```
    pub fn parse(value: &str) -> Result<Self, Error> {
        let normalized = compact(value);
        validate_compact(&normalized)?;
        Ok(Self(normalized))
    }

    /// The identifier in its [`compact`] form.
    ///
    /// # Examples
    ///
    /// ```
    /// let id = eesti_isikukood::EestiIsikukood::parse("37605030299").unwrap();
    /// assert_eq!(id.as_str(), "37605030299");
    /// ```
    #[must_use]
    pub fn as_str(&self) -> &str {
        &self.0
    }

    /// The identifier in its [`compact`] form, as an owned string.
    ///
    /// # Examples
    ///
    /// ```
    /// let id = eesti_isikukood::EestiIsikukood::parse("37605030299").unwrap();
    /// assert_eq!(id.into_string(), "37605030299");
    /// ```
    #[must_use]
    pub fn into_string(self) -> String {
        self.0
    }
}

/// Parses with [`EestiIsikukood::parse`], so `"...".parse::<EestiIsikukood>()` validates.
impl FromStr for EestiIsikukood {
    type Err = Error;

    fn from_str(value: &str) -> Result<Self, Error> {
        Self::parse(value)
    }
}

/// Converts with [`EestiIsikukood::parse`], so `EestiIsikukood::try_from("...")` validates.
impl TryFrom<&str> for EestiIsikukood {
    type Error = Error;

    fn try_from(value: &str) -> Result<Self, Error> {
        Self::parse(value)
    }
}

/// Writes the [`compact`] form, without separators.
impl fmt::Display for EestiIsikukood {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        f.write_str(&self.0)
    }
}

/// Borrows the [`compact`] form.
impl AsRef<str> for EestiIsikukood {
    fn as_ref(&self) -> &str {
        &self.0
    }
}

/// The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
///
/// [`validate`] calls this first, and [`EestiIsikukood`] stores its result. It never fails and never
/// panics: validation, not normalization, decides whether the value is acceptable. Applying it
/// twice gives the same result as applying it once.
///
/// # Examples
///
/// ```
/// assert_eq!(eesti_isikukood::compact("37605030299"), "37605030299");
/// ```
#[must_use]
pub fn compact(value: &str) -> String {
    strip_separators(value)
}

// ---------------------------------------------------------------------------------------------
// The validator. It receives the compact form and applies the scheme's rules in order,
// returning the first rule broken. Every slice it takes is preceded by a character or
// length check, so slicing never splits a multi-byte character and never panics.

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
    if baltic_check(&d) == d[10] {
        Ok(())
    } else {
        Err(E::Checksum)
    }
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

// ---------------------------------------------------------------------------------------------
// Private helpers. Each identifier crate carries its own copy of the helpers it uses, so the
// crates share no code and have no dependencies.

/// The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
fn strip_separators(value: &str) -> String {
    value
        .chars()
        .filter(|c| !matches!(c, ' ' | '.' | '-' | '/'))
        .collect()
}

/// True when `s` is non-empty and every character is an ASCII digit.
fn is_digits(s: &str) -> bool {
    !s.is_empty() && s.bytes().all(|b| b.is_ascii_digit())
}

/// Every character a digit (else `Characters`), and one of the allowed lengths (else `Length`).
fn check_digits(s: &str, lengths: &[usize]) -> Result<(), Error> {
    if !is_digits(s) {
        return Err(Error::Characters);
    }
    if !lengths.contains(&s.len()) {
        return Err(Error::Length);
    }
    Ok(())
}

/// The value of each character of an all-digit string.
fn digits_of(s: &str) -> Vec<u32> {
    s.bytes().map(|b| u32::from(b.wrapping_sub(b'0'))).collect()
}

/// The decimal value of an all-digit string; long input saturates.
fn number(s: &str) -> u64 {
    s.bytes().fold(0u64, |n, b| {
        n.saturating_mul(10)
            .saturating_add(u64::from(b.wrapping_sub(b'0')))
    })
}

/// The decimal value of a short all-digit field (a day, a month, a year).
fn field(s: &str) -> u32 {
    u32::try_from(number(s)).unwrap_or(u32::MAX)
}

/// The sum of each digit times its weight, over as many digits as there are weights.
fn weighted_sum(digits: &[u32], weights: &[u32]) -> u32 {
    digits.iter().zip(weights).map(|(d, w)| d * w).sum()
}

/// True when year, month (1 to 12) and day name a real calendar day; the year is a full year.
fn is_calendar_date(year: u32, month: u32, day: u32) -> bool {
    let leap = (year.is_multiple_of(4) && !year.is_multiple_of(100)) || year.is_multiple_of(400);
    let last = match month {
        1 | 3 | 5 | 7 | 8 | 10 | 12 => 31,
        4 | 6 | 9 | 11 => 30,
        2 if leap => 29,
        2 => 28,
        _ => return false,
    };
    (1..=last).contains(&day)
}

/// The README's code examples, compiled and run as doctests so that the README cannot drift
/// from the code.
#[cfg(doctest)]
#[doc = include_str!("../README.md")]
pub struct ReadmeDoctests;

#[cfg(test)]
mod tests {
    use super::*;

    /// The documented example is valid, and every constructor agrees with `validate`.
    #[test]
    fn example_is_valid() {
        assert_eq!(validate("37605030299"), Ok(()));
        assert!(is_valid("37605030299"));
        let id = EestiIsikukood::parse("37605030299").unwrap();
        assert_eq!(id.as_str(), compact("37605030299"));
        assert_eq!(id.as_str(), "37605030299");
        assert_eq!(id.to_string(), id.as_ref());
        assert_eq!(EestiIsikukood::try_from("37605030299"), Ok(id.clone()));
        assert_eq!("37605030299".parse::<EestiIsikukood>(), Ok(id.clone()));
        assert_eq!(id.into_string(), compact("37605030299"));
    }

    /// Every worked example in the spec gives the documented result.
    #[test]
    fn worked_examples() {
        assert_eq!(validate("37605030299"), Ok(()));
        assert_eq!(validate("37605030298"), Err(E::Checksum));
        assert_eq!(validate("07605030299"), Err(E::Structure));
        assert_eq!(validate("97605030299"), Err(E::Structure));
        assert_eq!(validate("37613030299"), Err(E::Date));
        assert_eq!(validate("3760503029"), Err(E::Length));
        assert_eq!(validate("3760503029x"), Err(E::Characters));
        assert_eq!(validate("50002290013"), Ok(()));
        assert_eq!(validate("37605030064"), Ok(()));
        assert_eq!(validate("30001010060"), Ok(()));
        assert_eq!(validate("10002290013"), Err(E::Date));
        assert_eq!(validate("37605030290"), Err(E::Checksum));
        assert_eq!(validate("§7605030299"), Err(E::Characters));
    }

    /// Invariant: `compact` is idempotent, and validating a value or its compact form agrees.
    #[test]
    fn compact_is_idempotent() {
        for (value, _) in WORKED {
            let once = compact(value);
            assert_eq!(compact(&once), once);
            assert_eq!(validate(value), validate(&once));
        }
    }

    /// Invariant: validation is total. No input panics, including multi-byte characters at
    /// every position and strings of every length up to well past the identifier's.
    #[test]
    fn never_panics() {
        let example: Vec<char> = "37605030299".chars().collect();
        for i in 0..example.len() {
            for replacement in ['é', '€', '𝟘', '\u{0}', 'a', 'Z', '-', ' '] {
                let mut chars = example.clone();
                chars[i] = replacement;
                let value: String = chars.iter().collect();
                let _ = validate(&value);
                let _ = compact(&value);
            }
        }
        // A two-byte character in place of two one-byte characters keeps the byte length the
        // same, which catches a validator that checks the length in bytes and then slices.
        for i in 0..example.len().saturating_sub(1) {
            for replacement in ['é', 'ß', 'Ñ'] {
                let mut chars = example.clone();
                chars[i] = replacement;
                chars.remove(i + 1);
                let _ = validate(&chars.iter().collect::<String>());
            }
        }
        for n in 0..40 {
            for c in ['0', '9', 'A', 'é', '€', '§'] {
                let _ = validate(&c.to_string().repeat(n));
            }
        }
    }

    /// Invariant: an `Error` displays as a fixed description and never echoes the input.
    #[test]
    fn errors_do_not_echo_input() {
        let error = validate("§7605030299").unwrap_err();
        assert_eq!(error, E::Characters);
        assert!(!error.to_string().contains('§'));
        assert_eq!(
            E::Checksum.to_string(),
            "the check digit or check letter does not match"
        );
    }

    /// The worked examples, shared by the tests above.
    const WORKED: &[(&str, Result<(), Error>)] = &[
        ("37605030299", Ok(())),
        ("37605030298", Err(Error::Checksum)),
        ("07605030299", Err(Error::Structure)),
        ("97605030299", Err(Error::Structure)),
        ("37613030299", Err(Error::Date)),
        ("3760503029", Err(Error::Length)),
        ("3760503029x", Err(Error::Characters)),
        ("50002290013", Ok(())),
        ("37605030064", Ok(())),
        ("30001010060", Ok(())),
        ("10002290013", Err(Error::Date)),
        ("37605030290", Err(Error::Checksum)),
        ("§7605030299", Err(Error::Characters)),
    ];

    /// The `WORKED` table and the assertions in `worked_examples` agree.
    #[test]
    fn worked_table() {
        for (value, expected) in WORKED {
            assert_eq!(validate(value), *expected, "{value}");
        }
    }

    #[test]
    fn checks_two_pass_modulus11_and_century() {
        assert_eq!(validate("50002290013"), Ok(()));
        assert_eq!(validate("37605030064"), Ok(()));
        assert_eq!(validate("30001010060"), Ok(()));
        assert_eq!(validate("97605030299"), Err(E::Structure));
        assert_eq!(validate("10002290013"), Err(E::Date));
        assert_eq!(validate("37605030290"), Err(E::Checksum));
    }
}
