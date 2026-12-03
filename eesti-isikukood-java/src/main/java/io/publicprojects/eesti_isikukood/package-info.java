/**
 * Validate the Personal Identification Code (IK) of Estonia (Isikukood (IK)).
 *
 * <p>Eleven digits in the form GYYMMDDSSSC: G encodes sex and century of birth (1–2 for the 19th
 * century, 3–4 for the 20th, 5–6 for the 21st, with odd numbers male and even female); YYMMDD is
 * the date of birth; SSS is a serial number; and C is a Modulus-11 check digit.
 *
 * <p>Eleven digits: a century-and-sex digit (1 to 8), YYMMDD, a serial and a check digit from weights
 * 1 2 3 4 5 6 7 8 9 1 modulo 11, or, when that is 10, weights 3 4 5 6 7 8 9 1 2 3 (and 0 if that is
 * 10 too).
 *
 * <p>The rules are tried in order and the first one broken is reported:
 *
 * <ul>
 *   <li>{@link ErrorKind#CHARACTERS}: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.</li>
 *   <li>{@link ErrorKind#LENGTH}: too few or too many characters once separators are removed.</li>
 *   <li>{@link ErrorKind#STRUCTURE}: a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued.</li>
 *   <li>{@link ErrorKind#DATE}: the embedded date of birth is not a real calendar date.</li>
 *   <li>{@link ErrorKind#CHECKSUM}: the check digit or check letter does not match the rest of the number, which usually means a typing mistake.</li>
 * </ul>
 *
 * <p>Nothing is repaired: a value is never trimmed to length, padded, re-cased or guessed. A
 * value that passes is well formed; it does not prove that the identifier was issued.
 *
 * <p>This package is the Java twin of the Rust crate {@code eesti-isikukood}: same rules, same error
 * kinds, same worked examples. The contract is in {@code spec/index.md}.
 */
package io.publicprojects.eesti_isikukood;
