package io.publicprojects.eesti_isikukood;

/**
 * Why a Personal Identification Code (IK) (Estonia) failed validation: which rule it
 * broke.
 *
 * <p>{@link EestiIsikukood#validate} reports the first rule broken. The constants are the same in every
 * identifier package of this family, and match the Rust crates' {@code Error} variants. A
 * constant carries no part of the rejected input, so it is safe to log.
 */
public enum ErrorKind {
    /**
     * Characters that cannot appear in this identifier. For this identifier: a character outside
     * the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or
     * a symbol.
     */
    CHARACTERS("characters that cannot appear in this identifier"),

    /**
     * The wrong number of characters. For this identifier: too few or too many characters once
     * separators are removed.
     */
    LENGTH("the wrong number of characters"),

    /**
     * The check digit or check letter does not match. For this identifier: the check digit or check
     * letter does not match the rest of the number, which usually means a typing mistake.
     */
    CHECKSUM("the check digit or check letter does not match"),

    /**
     * An embedded date of birth that is not a real calendar date. For this identifier: the embedded
     * date of birth is not a real calendar date.
     */
    DATE("an embedded date that is not a real calendar date"),

    /**
     * Another structural rule of the scheme (an unassigned prefix, a reserved block, an impossible
     * serial). For this identifier: a rule of the scheme is broken, such as an unassigned prefix, a
     * reserved block, a region code that does not exist, or a serial that is never issued.
     */
    STRUCTURE("a structural rule of the scheme is broken");

    private final String description;

    ErrorKind(String description) {
        this.description = description;
    }

    /**
     * A short lower-case description of the rule, the same text as the Rust crate's
     * {@code Display}. It never carries any part of the input.
     *
     * @return the fixed description of the rule
     */
    public String description() {
        return description;
    }
}
