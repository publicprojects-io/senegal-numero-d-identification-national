# senegal-numero-d-identification-national-with-ruby

Validate the **National Identification Number (NIN)** of **Senegal** — Numéro d'identification national (NIN) (Sénégal) — in Ruby.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Ruby twin of the Rust crate [`senegal-numero-d-identification-national`](https://github.com/publicprojects-io/senegal-numero-d-identification-national/tree/main/implementations/rust): same rules, same results.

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
gem install publicprojects-senegal-numero-d-identification-national
```

Or in a Gemfile:

```ruby
gem "publicprojects-senegal-numero-d-identification-national"
```

The gem needs Ruby 3.0 or later and has no dependencies. Load it with `require "publicprojects/senegal_numero_d_identification_national"`; everything lives in the module `PublicProjects::SenegalNumeroDIdentificationNational`, so gems of this family can be loaded together.

## Quick start

```ruby
require "publicprojects/senegal_numero_d_identification_national"

# A well-formed value passes.
PublicProjects::SenegalNumeroDIdentificationNational.validate("1 234 1985 01234") # => nil
PublicProjects::SenegalNumeroDIdentificationNational.valid?("1 234 1985 01234") # => true

# A malformed value fails with the rule it broke.
PublicProjects::SenegalNumeroDIdentificationNational.validate("§ 234 1985 01234") # => :characters
```

## Tutorial

### 1. Validate what the user typed

```ruby
require "publicprojects/senegal_numero_d_identification_national"

typed = "1 234 1985 01234"
PublicProjects::SenegalNumeroDIdentificationNational.validate(typed) # => nil
PublicProjects::SenegalNumeroDIdentificationNational.valid?(typed) # => true
```

### 2. Tell the user what is wrong

```ruby
require "publicprojects/senegal_numero_d_identification_national"

messages = {
  characters: "This number contains characters that are not allowed.",
  length: "This number has the wrong number of characters.",
  checksum: "This number looks mistyped: its check digit does not match.",
  date: "The date of birth in this number is not a real date.",
  structure: "This number does not follow the issuing rules."
}

error = PublicProjects::SenegalNumeroDIdentificationNational.validate("§ 234 1985 01234")
error # => :characters
messages.fetch(error) # => "This number contains characters that are not allowed."
```

### 3. Keep the validated value

```ruby
require "publicprojects/senegal_numero_d_identification_national"

number = PublicProjects::SenegalNumeroDIdentificationNational::Identifier.parse("1 234 1985 01234")
number.value # => "1234198501234"
number.to_s # => "1234198501234"
"stored #{number.value.length} characters" # => "stored 13 characters"
```

### 4. Normalize before storing

```ruby
require "publicprojects/senegal_numero_d_identification_national"

PublicProjects::SenegalNumeroDIdentificationNational.compact("1 234 1985 01234") # => "1234198501234"
```

### 5. Check many values at once

```ruby
require "publicprojects/senegal_numero_d_identification_national"

inputs = ["1 234 1985 01234", "§ 234 1985 01234", ""]
inputs.select { |value| PublicProjects::SenegalNumeroDIdentificationNational.valid?(value) } # => ["1 234 1985 01234"]
inputs.count { |value| PublicProjects::SenegalNumeroDIdentificationNational.validate(value) } # => 2
```

### 6. Catch an invalid value

```ruby
require "publicprojects/senegal_numero_d_identification_national"

error =
  begin
    PublicProjects::SenegalNumeroDIdentificationNational::Identifier.parse("§ 234 1985 01234")
  rescue PublicProjects::SenegalNumeroDIdentificationNational::Error => e
    e
  end
error.kind # => :characters
error.message # => "characters that cannot appear in this identifier"
PublicProjects::SenegalNumeroDIdentificationNational.describe(:characters) # => "characters that cannot appear in this identifier"

PublicProjects::SenegalNumeroDIdentificationNational::Identifier.try_parse("§ 234 1985 01234") # => nil
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `1 234 1985 01234` | `nil` |
| `123419850123` | `:length` |
| `3234198501234` | `:structure` |
| `22341985012341` | `nil` |
| `§ 234 1985 01234` | `:characters` |

## Format

Thirteen digits under Decree 2005-787: a sex digit (1 male, 2 female), the three-digit civil registry centre, the four-digit year the birth was registered and a five-digit registration number, sometimes followed by a one-digit differentiation index. There is no check digit.

## Validation rules

Thirteen digits (Decree 2005-787), the national identification number (NIN): a sex digit (1 male, 2 female), the three-digit civil registry centre, the four-digit year the birth was registered and a five-digit registration number, sometimes followed by a one-digit differentiation index. There is no check digit.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `:characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§ 234 1985 01234` |
| `:length` | too few or too many characters once separators are removed | `123419850123` |
| `:structure` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `3234198501234` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `PublicProjects::SenegalNumeroDIdentificationNational.validate(value) -> Symbol or nil` | Check a value; on failure, name the rule it broke. |
| `PublicProjects::SenegalNumeroDIdentificationNational.valid?(value) -> true or false` | Check a value when only yes or no matters. |
| `PublicProjects::SenegalNumeroDIdentificationNational.compact(value) -> String` | The normalized form that is validated and stored. |
| `PublicProjects::SenegalNumeroDIdentificationNational.describe(kind) -> String` | A fixed description of an error kind. |
| `PublicProjects::SenegalNumeroDIdentificationNational::Identifier` | A validated, frozen value: `.parse(value)` or `.new(value)` (raise `Error`), `.try_parse(value)` (returns `nil`), `#value`, `#to_s`; `==`, `eql?`, `hash` and `<=>` use the compact form. |
| `PublicProjects::SenegalNumeroDIdentificationNational::Error` | Raised by `parse`; `#kind` names the rule (`:characters`, `:length`, `:checksum`, `:date`, `:structure`). Subclass of `ArgumentError`. |
| `PublicProjects::SenegalNumeroDIdentificationNational::KINDS` | The five error kinds, in order. |

A value that is not a `String` is a programming error, not invalid data: every function raises `TypeError` for it. Input is read as UTF-8: a string in another encoding is converted, and invalid bytes never raise (they are reported as `:characters` like any other character outside the scheme). Full documentation is in the YARD comments (`yard doc`).

## Design

- **Specification first.** [spec/index.md](spec/index.md) is the contract. A change to a rule
  changes the spec, the code, the YARD documentation comments and the tests together.
- **Report, never repair.** Invalid input is reported, not corrected.
- **Total.** Validation returns for every string, including empty strings and any Unicode. A
  test feeds it multi-byte characters at every position.
- **Standalone.** No runtime dependencies, and no code shared with the other identifier
  packages in its family: it carries its own copy of every helper it uses.
- **Strict.** Warning-free under `ruby -w`; frozen string literals; ASCII-only character tests (explicit ranges such as `[0-9]`, never `[[:digit:]]`, which accepts other scripts), as the Rust crate's byte tests.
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
rake test               # unit tests, worked examples and the README examples
ruby -wc lib/**/*.rb     # syntax and warnings
gem build *.gemspec
```

## References

- [National identification number](https://en.wikipedia.org/wiki/National_identification_number)
- [Specification](spec/index.md)
- Lily Design System `senegal-numero-d-identification-national-input` and `senegal-numero-d-identification-national-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
