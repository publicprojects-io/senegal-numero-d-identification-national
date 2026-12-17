<?php

declare(strict_types=1);

namespace PublicProjects\SenegalNumeroDIdentificationNational\Tests;

use PHPUnit\Framework\Attributes\DataProvider;
use PHPUnit\Framework\TestCase;
use PublicProjects\SenegalNumeroDIdentificationNational\ErrorKind;
use PublicProjects\SenegalNumeroDIdentificationNational\IdentifierException;
use PublicProjects\SenegalNumeroDIdentificationNational\SenegalNumeroDIdentificationNational;

final class SenegalNumeroDIdentificationNationalTest extends TestCase
{
    /**
     * Every worked example in spec/index.md, with its documented result (null when valid).
     *
     * @return list<array{string, ?ErrorKind}>
     */
    public static function worked(): array
    {
        return [
            ['1 234 1985 01234', null],
            ['123419850123', ErrorKind::Length],
            ['3234198501234', ErrorKind::Structure],
            ['22341985012341', null],
            ['§ 234 1985 01234', ErrorKind::Characters],
        ];
    }

    /**
     * Asserts the result of validate for one value; a null expected kind means valid.
     */
    private function expect(string $value, ?ErrorKind $expected): void
    {
        self::assertSame($expected, SenegalNumeroDIdentificationNational::validate($value), $value);
    }

    public function testExampleIsValidAndEveryConstructorAgrees(): void
    {
        $this->expect('1 234 1985 01234', null);
        self::assertTrue(SenegalNumeroDIdentificationNational::isValid('1 234 1985 01234'));
        $id = SenegalNumeroDIdentificationNational::parse('1 234 1985 01234');
        self::assertSame(SenegalNumeroDIdentificationNational::compact('1 234 1985 01234'), $id->value());
        self::assertSame('1234198501234', $id->value());
        self::assertSame($id->value(), (string) $id);
        $again = SenegalNumeroDIdentificationNational::tryParse('1 234 1985 01234');
        self::assertNotNull($again);
        self::assertTrue($id->equals($again));
        self::assertTrue($id->equals(SenegalNumeroDIdentificationNational::parse(SenegalNumeroDIdentificationNational::compact('1 234 1985 01234'))));
        self::assertFalse($id->equals($id->value()));
        self::assertSame('"1234198501234"', json_encode($id, JSON_UNESCAPED_UNICODE | JSON_UNESCAPED_SLASHES));
    }

    #[DataProvider('worked')]
    public function testWorkedExamples(string $value, ?ErrorKind $expected): void
    {
        $this->expect($value, $expected);
        self::assertSame($expected === null, SenegalNumeroDIdentificationNational::isValid($value));
        if ($expected === null) {
            self::assertSame(SenegalNumeroDIdentificationNational::compact($value), SenegalNumeroDIdentificationNational::parse($value)->value());
        } else {
            try {
                SenegalNumeroDIdentificationNational::parse($value);
                self::fail('parse accepted an invalid value');
            } catch (IdentifierException $e) {
                self::assertSame($expected, $e->kind());
            }
            self::assertNull(SenegalNumeroDIdentificationNational::tryParse($value));
        }
    }

    #[DataProvider('worked')]
    public function testCompactIsIdempotent(string $value, ?ErrorKind $expected): void
    {
        $once = SenegalNumeroDIdentificationNational::compact($value);
        self::assertSame($once, SenegalNumeroDIdentificationNational::compact($once));
        $this->expect($once, $expected);
    }

    public function testValidationIsTotal(): void
    {
        $chars = preg_split('//u', '1 234 1985 01234', -1, PREG_SPLIT_NO_EMPTY);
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
            $result = SenegalNumeroDIdentificationNational::validate($value);
            self::assertSame($result === null, SenegalNumeroDIdentificationNational::isValid($value));
            $once = SenegalNumeroDIdentificationNational::compact($value);
            self::assertSame($once, SenegalNumeroDIdentificationNational::compact($once));
            self::assertSame($result, SenegalNumeroDIdentificationNational::validate($once));
        }
    }

    public function testErrorsNameTheRuleAndNeverEchoTheInput(): void
    {
        $this->expect('§ 234 1985 01234', ErrorKind::Characters);
        try {
            SenegalNumeroDIdentificationNational::parse('§ 234 1985 01234');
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

    public function testCoversWorkedCases(): void
    {
        $this->expect('123419850123', ErrorKind::Length);
        $this->expect('3234198501234', ErrorKind::Structure);
        $this->expect('22341985012341', null);
    }
}
