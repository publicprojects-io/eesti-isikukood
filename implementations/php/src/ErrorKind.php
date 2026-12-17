<?php

declare(strict_types=1);

namespace PublicProjects\EestiIsikukood;

/**
 * Why a Personal Identification Code (IK) (Estonia) failed validation: which rule it broke.
 *
 * EestiIsikukood::validate() reports the first rule broken. The cases are the same in every identifier
 * package of this family, and match the Rust crates' Error variants; each case's value is its
 * name. A case carries no part of the rejected input, so it is safe to log.
 */
enum ErrorKind: string
{
    /**
     * Characters that cannot appear in this identifier. For this identifier: a character outside
     * the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or
     * a symbol.
     */
    case Characters = 'Characters';

    /**
     * The wrong number of characters. For this identifier: too few or too many characters once
     * separators are removed.
     */
    case Length = 'Length';

    /**
     * The check digit or check letter does not match. For this identifier: the check digit or check
     * letter does not match the rest of the number, which usually means a typing mistake.
     */
    case Checksum = 'Checksum';

    /**
     * An embedded date of birth that is not a real calendar date. For this identifier: the embedded
     * date of birth is not a real calendar date.
     */
    case Date = 'Date';

    /**
     * Another structural rule of the scheme (an unassigned prefix, a reserved block, an impossible
     * serial). For this identifier: a rule of the scheme is broken, such as an unassigned prefix, a
     * reserved block, a region code that does not exist, or a serial that is never issued.
     */
    case Structure = 'Structure';

    /**
     * A short lower-case description of the rule, the same text as the Rust crate's Display.
     * It never carries any part of the input.
     */
    public function description(): string
    {
        return match ($this) {
            self::Characters => 'characters that cannot appear in this identifier',
            self::Length => 'the wrong number of characters',
            self::Checksum => 'the check digit or check letter does not match',
            self::Date => 'an embedded date that is not a real calendar date',
            self::Structure => 'a structural rule of the scheme is broken',
        };
    }
}
