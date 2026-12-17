<?php

declare(strict_types=1);

namespace PublicProjects\EestiIsikukood\Tests;

use PHPUnit\Framework\Attributes\DataProvider;
use PHPUnit\Framework\TestCase;
use PublicProjects\EestiIsikukood\ErrorKind;
use PublicProjects\EestiIsikukood\IdentifierException;
use PublicProjects\EestiIsikukood\EestiIsikukood;

final class EestiIsikukoodTest extends TestCase
{
    /**
     * Every worked example in spec/index.md, with its documented result (null when valid).
     *
     * @return list<array{string, ?ErrorKind}>
     */
    public static function worked(): array
    {
        return [
            ['37605030299', null],
            ['37605030298', ErrorKind::Checksum],
            ['07605030299', ErrorKind::Structure],
            ['97605030299', ErrorKind::Structure],
            ['37613030299', ErrorKind::Date],
            ['3760503029', ErrorKind::Length],
            ['3760503029x', ErrorKind::Characters],
            ['50002290013', null],
            ['37605030064', null],
            ['30001010060', null],
            ['10002290013', ErrorKind::Date],
            ['37605030290', ErrorKind::Checksum],
            ['§7605030299', ErrorKind::Characters],
        ];
    }

    /**
     * Asserts the result of validate for one value; a null expected kind means valid.
     */
    private function expect(string $value, ?ErrorKind $expected): void
    {
        self::assertSame($expected, EestiIsikukood::validate($value), $value);
    }

    public function testExampleIsValidAndEveryConstructorAgrees(): void
    {
        $this->expect('37605030299', null);
        self::assertTrue(EestiIsikukood::isValid('37605030299'));
        $id = EestiIsikukood::parse('37605030299');
        self::assertSame(EestiIsikukood::compact('37605030299'), $id->value());
        self::assertSame('37605030299', $id->value());
        self::assertSame($id->value(), (string) $id);
        $again = EestiIsikukood::tryParse('37605030299');
        self::assertNotNull($again);
        self::assertTrue($id->equals($again));
        self::assertTrue($id->equals(EestiIsikukood::parse(EestiIsikukood::compact('37605030299'))));
        self::assertFalse($id->equals($id->value()));
        self::assertSame('"37605030299"', json_encode($id, JSON_UNESCAPED_UNICODE | JSON_UNESCAPED_SLASHES));
    }

    #[DataProvider('worked')]
    public function testWorkedExamples(string $value, ?ErrorKind $expected): void
    {
        $this->expect($value, $expected);
        self::assertSame($expected === null, EestiIsikukood::isValid($value));
        if ($expected === null) {
            self::assertSame(EestiIsikukood::compact($value), EestiIsikukood::parse($value)->value());
        } else {
            try {
                EestiIsikukood::parse($value);
                self::fail('parse accepted an invalid value');
            } catch (IdentifierException $e) {
                self::assertSame($expected, $e->kind());
            }
            self::assertNull(EestiIsikukood::tryParse($value));
        }
    }

    #[DataProvider('worked')]
    public function testCompactIsIdempotent(string $value, ?ErrorKind $expected): void
    {
        $once = EestiIsikukood::compact($value);
        self::assertSame($once, EestiIsikukood::compact($once));
        $this->expect($once, $expected);
    }

    public function testValidationIsTotal(): void
    {
        $chars = preg_split('//u', '37605030299', -1, PREG_SPLIT_NO_EMPTY);
        self::assertIsArray($chars);
        $n = count($chars);
        $values = [];
        for ($i = 0; $i < $n; $i++) {
            foreach (['é', '€', '𝟘', "\0", 'a', 'Z', '-', ' '] as $replacement) {
                $copy = $chars;
                $copy[$i] = $replacement;
                $values[] = implode('', $copy);
            }
        }
        for ($i = 0; $i + 1 < $n; $i++) {
            foreach (['é', 'ß', 'Ñ', '𝟘'] as $replacement) {
                $values[] = implode('', array_slice($chars, 0, $i)) . $replacement . implode('', array_slice($chars, $i + 2));
            }
        }
        for ($k = 0; $k < 40; $k++) {
            foreach (['0', '9', 'A', 'é', '€', '§'] as $c) {
                $values[] = str_repeat($c, $k);
            }
        }
        // Invalid UTF-8 is a PHP string too.
        $values[] = "\xff\xfe";
        foreach ($values as $value) {
            $result = EestiIsikukood::validate($value);
            self::assertSame($result === null, EestiIsikukood::isValid($value));
            $once = EestiIsikukood::compact($value);
            self::assertSame($once, EestiIsikukood::compact($once));
            self::assertSame($result, EestiIsikukood::validate($once));
        }
    }

    public function testErrorsNameTheRuleAndNeverEchoTheInput(): void
    {
        $this->expect('§7605030299', ErrorKind::Characters);
        try {
            EestiIsikukood::parse('§7605030299');
            self::fail('parse accepted an invalid value');
        } catch (IdentifierException $e) {
            self::assertSame(ErrorKind::Characters, $e->kind());
            self::assertSame(ErrorKind::Characters->description(), $e->getMessage());
            self::assertStringNotContainsString('§', $e->getMessage());
        }
        self::assertSame('the check digit or check letter does not match', ErrorKind::Checksum->description());
        self::assertSame(
            [ErrorKind::Characters, ErrorKind::Length, ErrorKind::Checksum, ErrorKind::Date, ErrorKind::Structure],
            ErrorKind::cases(),
        );
        foreach (ErrorKind::cases() as $kind) {
            self::assertSame($kind->name, $kind->value);
        }
    }

    // Scheme-specific cases, ported from the Rust crate's tests.

    public function testChecksTwoPassModulus11AndCentury(): void
    {
        $this->expect('50002290013', null);
        $this->expect('37605030064', null);
        $this->expect('30001010060', null);
        $this->expect('97605030299', ErrorKind::Structure);
        $this->expect('10002290013', ErrorKind::Date);
        $this->expect('37605030290', ErrorKind::Checksum);
    }
}
