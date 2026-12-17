# PublicProjects.SenegalNumeroDIdentificationNational

Validate the **National Identification Number (NIN)** of **Senegal** — Numéro d'identification national (NIN) (Sénégal) — in C#.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The C# twin of the Rust crate [`senegal-numero-d-identification-national`](https://github.com/publicprojects-io/senegal-numero-d-identification-national/tree/main/implementations/rust): same rules, same results.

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

```sh
dotnet add package PublicProjects.SenegalNumeroDIdentificationNational
```

The package targets .NET 8 or later. Everything is in the `PublicProjects` namespace, under names unique to this identifier, so it can be used alongside the other identifier packages of this family.

## Quick start

```csharp
using PublicProjects;

// A well-formed value passes.
SenegalNumeroDIdentificationNational.Validate("1 234 1985 01234"); // null
SenegalNumeroDIdentificationNational.IsValid("1 234 1985 01234"); // true

// A malformed value fails with the rule it broke.
SenegalNumeroDIdentificationNational.Validate("\u00a7 234 1985 01234"); // SenegalNumeroDIdentificationNationalError.Characters
```

## Tutorial

### 1. Validate what the user typed

```csharp
using PublicProjects;
using Xunit;

var typed = "1 234 1985 01234";
if (SenegalNumeroDIdentificationNational.Validate(typed) is null)
{
    // Accept the value.
}
Assert.True(SenegalNumeroDIdentificationNational.IsValid(typed));
```

### 2. Tell the user what is wrong

```csharp
using PublicProjects;
using Xunit;

static string Message(SenegalNumeroDIdentificationNationalError error) => error switch
{
        SenegalNumeroDIdentificationNationalError.Characters => "This number contains characters that are not allowed.",
        SenegalNumeroDIdentificationNationalError.Length => "This number has the wrong number of characters.",
        SenegalNumeroDIdentificationNationalError.Checksum => "This number looks mistyped: its check digit does not match.",
        SenegalNumeroDIdentificationNationalError.Date => "The date of birth in this number is not a real date.",
        SenegalNumeroDIdentificationNationalError.Structure => "This number does not follow the issuing rules.",
    _ => "This number is not valid.",
};

var error = SenegalNumeroDIdentificationNational.Validate("\u00a7 234 1985 01234");
Assert.Equal("This number contains characters that are not allowed.", error is { } e ? Message(e) : "");
```

### 3. Keep the validated value

```csharp
using PublicProjects;
using Xunit;

static string Record(SenegalNumeroDIdentificationNational id) => $"stored {id.Value.Length} characters";

var id = SenegalNumeroDIdentificationNational.Parse("1 234 1985 01234");
Assert.Equal("1234198501234", id.Value);
Assert.Equal("stored 13 characters", Record(id));
```

### 4. Normalize before storing

```csharp
using PublicProjects;
using Xunit;

Assert.Equal("1234198501234", SenegalNumeroDIdentificationNational.Compact("1 234 1985 01234"));
```

### 5. Check many values at once

```csharp
using PublicProjects;
using Xunit;

string[] inputs = ["1 234 1985 01234", "\u00a7 234 1985 01234", ""];
var accepted = inputs.Where(SenegalNumeroDIdentificationNational.IsValid).ToArray();
Assert.Equal(new[] { "1 234 1985 01234" }, accepted);

var problems = inputs.Select(SenegalNumeroDIdentificationNational.Validate).Where(error => error is not null).ToArray();
Assert.Equal(2, problems.Length);
```

### 6. Catch an invalid value

```csharp
using PublicProjects;
using Xunit;

var thrown = Assert.Throws<SenegalNumeroDIdentificationNationalException>(() => SenegalNumeroDIdentificationNational.Parse("\u00a7 234 1985 01234"));
Assert.Equal(SenegalNumeroDIdentificationNationalError.Characters, thrown.Error);
Assert.False(SenegalNumeroDIdentificationNational.TryParse("\u00a7 234 1985 01234", out _));
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `1 234 1985 01234` | `null` |
| `123419850123` | `SenegalNumeroDIdentificationNationalError.Length` |
| `3234198501234` | `SenegalNumeroDIdentificationNationalError.Structure` |
| `22341985012341` | `null` |
| `§ 234 1985 01234` | `SenegalNumeroDIdentificationNationalError.Characters` |

## Format

Thirteen digits under Decree 2005-787: a sex digit (1 male, 2 female), the three-digit civil registry centre, the four-digit year the birth was registered and a five-digit registration number, sometimes followed by a one-digit differentiation index. There is no check digit.

## Validation rules

Thirteen digits (Decree 2005-787), the national identification number (NIN): a sex digit (1 male, 2 female), the three-digit civil registry centre, the four-digit year the birth was registered and a five-digit registration number, sometimes followed by a one-digit differentiation index. There is no check digit.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `SenegalNumeroDIdentificationNationalError.Characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§ 234 1985 01234` |
| `SenegalNumeroDIdentificationNationalError.Length` | too few or too many characters once separators are removed | `123419850123` |
| `SenegalNumeroDIdentificationNationalError.Structure` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `3234198501234` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `SenegalNumeroDIdentificationNational.Validate(string) : SenegalNumeroDIdentificationNationalError?` | Check a value; on failure, name the rule it broke. |
| `SenegalNumeroDIdentificationNational.IsValid(string?) : bool` | Check a value when only yes or no matters. |
| `SenegalNumeroDIdentificationNational.Compact(string) : string` | The normalized form that is validated and stored. |
| `SenegalNumeroDIdentificationNational` | A validated value: `Parse` (throws), `TryParse`, `Value`, `ToString`, equality; implements `IParsable`. |
| `SenegalNumeroDIdentificationNationalError` | `Characters`, `Length`, `Checksum`, `Date`, `Structure`. |
| `SenegalNumeroDIdentificationNational.Describe(SenegalNumeroDIdentificationNationalError) : string` | A fixed description of each error kind. |
| `SenegalNumeroDIdentificationNationalException` | Thrown by `Parse`; `Error` names the rule. Extends `FormatException`. |

A null string is a programming error, not invalid data: `Validate`, `Compact` and `Parse` throw `ArgumentNullException`, while `IsValid` and `TryParse` return false. Full documentation is in the XML documentation comments.

## Design

- **Specification first.** [spec/index.md](spec/index.md) is the contract. A change to a rule
  changes the spec, the code, the XML documentation and the tests together.
- **Report, never repair.** Invalid input is reported, not corrected.
- **Total.** Validation returns for every string, including empty strings and any Unicode. A
  test feeds it multi-byte characters at every position.
- **Standalone.** No runtime dependencies, and no code shared with the other identifier
  packages in its family: it carries its own copy of every helper it uses.
- **Strict.** Nullable reference types, warnings as errors, and the recommended .NET analyzers; trimming- and AOT-compatible.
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
dotnet test     # unit tests, worked examples and the README examples
dotnet pack -c Release
```

## References

- [National identification number](https://en.wikipedia.org/wiki/National_identification_number)
- [Specification](spec/index.md)
- Lily Design System `senegal-numero-d-identification-national-input` and `senegal-numero-d-identification-national-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
