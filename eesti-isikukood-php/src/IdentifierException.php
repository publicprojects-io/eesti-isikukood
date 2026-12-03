<?php

declare(strict_types=1);

namespace PublicProjects\EestiIsikukood;

use InvalidArgumentException;

/**
 * Thrown by EestiIsikukood::parse() for a value that EestiIsikukood::validate() rejects. Its kind() names the
 * rule broken and its message is that rule's ErrorKind::description(); neither contains any part
 * of the input, so it is safe to log.
 */
final class IdentifierException extends InvalidArgumentException
{
    /**
     * Makes the exception for one rule.
     *
     * @param ErrorKind $kind the rule the value broke
     */
    public function __construct(private readonly ErrorKind $kind)
    {
        parent::__construct($kind->description());
    }

    /**
     * The rule the value broke.
     */
    public function kind(): ErrorKind
    {
        return $this->kind;
    }
}
