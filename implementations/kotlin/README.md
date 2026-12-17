# senegal-numero-d-identification-national-with-kotlin

Validate the **National Identification Number (NIN)** of **Senegal** — Numéro d'identification national (NIN) (Sénégal) — in Kotlin.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Kotlin twin of the Rust crate [`senegal-numero-d-identification-national`](https://github.com/publicprojects-io/senegal-numero-d-identification-national/tree/main/implementations/rust): same rules, same results.

## Introduction

Thirteen digits under Decree 2005-787: a sex digit (1 male, 2 female), the three-digit civil registry centre, the four-digit year the birth was registered and a five-digit registration number, sometimes followed by a one-digit differentiation index. There is no check digit.

**Where to find it:** Printed on the back of the Senegalese ECOWAS biometric identity card, in the electoral block.

| | |
|---|---|
| Country | Senegal (Sénégal), ISO 3166 code `SN` |
| Identifier | National Identification Number (NIN) |
| Native name | Numéro d'identification national (NIN) |
| Check digit | none published; format rules only |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

Gradle (Kotlin DSL):

```kotlin
implementation("io.publicprojects:senegal-numero-d-identification-national-with-kotlin:0.1.1")
```

Maven:

```xml
<dependency>
  <groupId>io.publicprojects</groupId>
  <artifactId>senegal-numero-d-identification-national-with-kotlin</artifactId>
  <version>0.1.1</version>
</dependency>
```

The package targets the JVM, Java 17 or later, and its only runtime dependency is the Kotlin standard library. Its Kotlin package is `io.publicprojects.senegal_numero_d_identification_national`, so it can be used alongside the other identifier packages of this family. It is usable from Java too: the companion functions are `@JvmStatic`.

## Quick start

```kotlin
import io.publicprojects.senegal_numero_d_identification_national.SenegalNumeroDIdentificationNational

// A well-formed value passes.
SenegalNumeroDIdentificationNational.validate("1 234 1985 01234") // null
SenegalNumeroDIdentificationNational.isValid("1 234 1985 01234") // true

// A malformed value fails with the rule it broke.
SenegalNumeroDIdentificationNational.validate("\u00a7 234 1985 01234") // ErrorKind.CHARACTERS
```

## Tutorial

### 1. Validate what the user typed

```kotlin
import io.publicprojects.senegal_numero_d_identification_national.SenegalNumeroDIdentificationNational
import io.publicprojects.senegal_numero_d_identification_national.ErrorKind
import io.publicprojects.senegal_numero_d_identification_national.IdentifierException
import kotlin.test.*

val typed = "1 234 1985 01234"
if (SenegalNumeroDIdentificationNational.validate(typed) == null) {
    // Accept the value.
}
assertTrue(SenegalNumeroDIdentificationNational.isValid(typed))
```

### 2. Tell the user what is wrong

```kotlin
import io.publicprojects.senegal_numero_d_identification_national.SenegalNumeroDIdentificationNational
import io.publicprojects.senegal_numero_d_identification_national.ErrorKind
import io.publicprojects.senegal_numero_d_identification_national.IdentifierException
import kotlin.test.*

fun message(error: ErrorKind): String = when (error) {
    ErrorKind.CHARACTERS -> "This number contains characters that are not allowed."
    ErrorKind.LENGTH -> "This number has the wrong number of characters."
    ErrorKind.CHECKSUM -> "This number looks mistyped: its check digit does not match."
    ErrorKind.DATE -> "The date of birth in this number is not a real date."
    ErrorKind.STRUCTURE -> "This number does not follow the issuing rules."
}

val error = SenegalNumeroDIdentificationNational.validate("\u00a7 234 1985 01234")
assertEquals("This number contains characters that are not allowed.", error?.let { message(it) })
```

### 3. Keep the validated value

```kotlin
import io.publicprojects.senegal_numero_d_identification_national.SenegalNumeroDIdentificationNational
import io.publicprojects.senegal_numero_d_identification_national.ErrorKind
import io.publicprojects.senegal_numero_d_identification_national.IdentifierException
import kotlin.test.*

val id = SenegalNumeroDIdentificationNational.parse("1 234 1985 01234")
assertEquals("1234198501234", id.value)
assertEquals("stored 13 characters", "stored ${id.value.length} characters")
```

### 4. Normalize before storing

```kotlin
import io.publicprojects.senegal_numero_d_identification_national.SenegalNumeroDIdentificationNational
import io.publicprojects.senegal_numero_d_identification_national.ErrorKind
import io.publicprojects.senegal_numero_d_identification_national.IdentifierException
import kotlin.test.*

assertEquals("1234198501234", SenegalNumeroDIdentificationNational.compact("1 234 1985 01234"))
```

### 5. Check many values at once

```kotlin
import io.publicprojects.senegal_numero_d_identification_national.SenegalNumeroDIdentificationNational
import io.publicprojects.senegal_numero_d_identification_national.ErrorKind
import io.publicprojects.senegal_numero_d_identification_national.IdentifierException
import kotlin.test.*

val inputs = listOf("1 234 1985 01234", "\u00a7 234 1985 01234", "")
val accepted = inputs.filter { SenegalNumeroDIdentificationNational.isValid(it) }
assertEquals(listOf("1 234 1985 01234"), accepted)

val problems = inputs.mapNotNull { SenegalNumeroDIdentificationNational.validate(it) }
assertEquals(2, problems.size)
```

### 6. Catch an invalid value

```kotlin
import io.publicprojects.senegal_numero_d_identification_national.SenegalNumeroDIdentificationNational
import io.publicprojects.senegal_numero_d_identification_national.ErrorKind
import io.publicprojects.senegal_numero_d_identification_national.IdentifierException
import kotlin.test.*

val thrown = assertFailsWith<IdentifierException> { SenegalNumeroDIdentificationNational.parse("\u00a7 234 1985 01234") }
assertEquals(ErrorKind.CHARACTERS, thrown.kind)
assertNull(SenegalNumeroDIdentificationNational.parseOrNull("\u00a7 234 1985 01234"))
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `1 234 1985 01234` | `null` |
| `123419850123` | `ErrorKind.LENGTH` |
| `3234198501234` | `ErrorKind.STRUCTURE` |
| `22341985012341` | `null` |
| `§ 234 1985 01234` | `ErrorKind.CHARACTERS` |

## Format

Thirteen digits under Decree 2005-787: a sex digit (1 male, 2 female), the three-digit civil registry centre, the four-digit year the birth was registered and a five-digit registration number, sometimes followed by a one-digit differentiation index. There is no check digit.

## Validation rules

Thirteen digits (Decree 2005-787), the national identification number (NIN): a sex digit (1 male, 2 female), the three-digit civil registry centre, the four-digit year the birth was registered and a five-digit registration number, sometimes followed by a one-digit differentiation index. There is no check digit.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `ErrorKind.CHARACTERS` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§ 234 1985 01234` |
| `ErrorKind.LENGTH` | too few or too many characters once separators are removed | `123419850123` |
| `ErrorKind.STRUCTURE` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `3234198501234` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `SenegalNumeroDIdentificationNational.validate(value: String): ErrorKind?` | Check a value; on failure, name the rule it broke (`null` means valid). |
| `SenegalNumeroDIdentificationNational.isValid(value: String): Boolean` | Check a value when only yes or no matters. |
| `SenegalNumeroDIdentificationNational.compact(value: String): String` | The normalized form that is validated and stored. |
| `SenegalNumeroDIdentificationNational` | A validated value: `parse` (throws), `parseOrNull`, `value`, `toString`, `equals`, `hashCode`, `compareTo`. |
| `ErrorKind` | `CHARACTERS`, `LENGTH`, `CHECKSUM`, `DATE`, `STRUCTURE`; `description` gives a fixed description. |
| `IdentifierException` | Thrown by `parse`; `kind` names the rule. Extends `IllegalArgumentException`. |

Parameters are non-null `String`s; a Java caller passing null gets a `NullPointerException`, a programming error rather than invalid data. Full documentation is in the KDoc.

## Design

- **Specification first.** [spec/index.md](spec/index.md) is the contract. A change to a rule
  changes the spec, the code, the KDoc and the tests together.
- **Report, never repair.** Invalid input is reported, not corrected.
- **Total.** Validation returns for every string, including empty strings and any Unicode. A
  test feeds it multi-byte characters at every position.
- **Standalone.** No runtime dependencies, and no code shared with the other identifier
  packages in its family: it carries its own copy of every helper it uses.
- **Strict.** Compiled with all warnings as errors; `SenegalNumeroDIdentificationNational` is a final, immutable class (a plain class rather than a value class, so that Java callers see ordinary, unmangled method names).
- **Same as Rust.** Results match the Rust crate `senegal-numero-d-identification-national` for every input.

## Privacy and security

A national identifier is personal data, and in many countries a sensitive one. Validate it where
it is entered; store it only where it is needed; keep it out of logs, URLs, analytics and error
messages. This package never logs, stores or transmits anything, and its errors carry no part
of the input.

## Limitations

- A valid value is well formed, not necessarily issued, current or belonging to the person who
  presents it. Only the issuing authority can confirm that.
- Only published rules are applied. This scheme publishes no check-digit algorithm, so format rules are all that can be checked.
- Rules follow the scheme as documented in the references below; issuing practice can change.

## Development

```sh
mvn verify        # compile with all warnings (and -Wextra checks) as errors, then run the tests
```

## References

- [National identification number](https://en.wikipedia.org/wiki/National_identification_number)
- [Specification](spec/index.md)
- Lily Design System `senegal-numero-d-identification-national-input` and `senegal-numero-d-identification-national-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
