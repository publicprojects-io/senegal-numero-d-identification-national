# senegal-numero-d-identification-national-with-elixir

Validate the **National Identification Number (NIN)** of **Senegal** — Numéro d'identification national (NIN) (Sénégal) — in Elixir.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Elixir twin of the Rust crate [`senegal-numero-d-identification-national`](https://github.com/publicprojects-io/senegal-numero-d-identification-national/tree/main/implementations/rust): same rules, same results.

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

Add the package to the dependencies in `mix.exs`:

```elixir
def deps do
  [
    {:senegal_numero_d_identification_national, "~> 0.1.0"}
  ]
end
```

The package needs Elixir 1.15 or later and has no dependencies. Its module is `PublicProjects.SenegalNumeroDIdentificationNational`.

## Quick start

```elixir
iex> alias PublicProjects.SenegalNumeroDIdentificationNational
iex> SenegalNumeroDIdentificationNational.validate("1 234 1985 01234")
:ok
iex> SenegalNumeroDIdentificationNational.valid?("1 234 1985 01234")
true
iex> SenegalNumeroDIdentificationNational.validate("§ 234 1985 01234")
{:error, :characters}
```

## Tutorial

### 1. Validate what the user typed

```elixir
iex> alias PublicProjects.SenegalNumeroDIdentificationNational
iex> typed = "1 234 1985 01234"
iex> SenegalNumeroDIdentificationNational.validate(typed)
:ok
iex> SenegalNumeroDIdentificationNational.valid?(typed)
true
```

### 2. Tell the user what is wrong

```elixir
iex> alias PublicProjects.SenegalNumeroDIdentificationNational
iex> message = fn
...>   :ok -> nil
...>   {:error, :characters} -> "This number contains characters that are not allowed."
...>   {:error, :length} -> "This number has the wrong number of characters."
...>   {:error, :checksum} -> "This number looks mistyped: its check digit does not match."
...>   {:error, :date} -> "The date of birth in this number is not a real date."
...>   {:error, :structure} -> "This number does not follow the issuing rules."
...> end
iex> message.(SenegalNumeroDIdentificationNational.validate("§ 234 1985 01234"))
"This number contains characters that are not allowed."
```

### 3. Keep the validated value

```elixir
iex> alias PublicProjects.SenegalNumeroDIdentificationNational
iex> {:ok, id} = SenegalNumeroDIdentificationNational.parse("1 234 1985 01234")
iex> to_string(id)
"1234198501234"
iex> byte_size(to_string(id))
13
```

### 4. Normalize before storing

```elixir
iex> alias PublicProjects.SenegalNumeroDIdentificationNational
iex> SenegalNumeroDIdentificationNational.compact("1 234 1985 01234")
"1234198501234"
```

### 5. Check many values at once

```elixir
iex> alias PublicProjects.SenegalNumeroDIdentificationNational
iex> Enum.split_with(["1 234 1985 01234", "§ 234 1985 01234", ""], &SenegalNumeroDIdentificationNational.valid?/1)
{["1 234 1985 01234"], ["§ 234 1985 01234", ""]}
```

### 6. Catch an invalid value

```elixir
iex> alias PublicProjects.SenegalNumeroDIdentificationNational
iex> SenegalNumeroDIdentificationNational.parse("§ 234 1985 01234")
{:error, :characters}
iex> SenegalNumeroDIdentificationNational.parse!("§ 234 1985 01234")
** (PublicProjects.SenegalNumeroDIdentificationNational.Error) characters that cannot appear in this identifier
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `1 234 1985 01234` | `:ok` |
| `123419850123` | `{:error, :length}` |
| `3234198501234` | `{:error, :structure}` |
| `22341985012341` | `:ok` |
| `§ 234 1985 01234` | `{:error, :characters}` |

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
| `validate(value)` | Check a value: `:ok`, or `{:error, kind}` naming the rule it broke. |
| `valid?(value)` | Check a value when only yes or no matters. |
| `compact(value)` | The normalized form that is validated and stored. |
| `parse(value)` | `{:ok, %PublicProjects.SenegalNumeroDIdentificationNational{value: compact}}` or `{:error, kind}`. |
| `parse!(value)` | The validated `%PublicProjects.SenegalNumeroDIdentificationNational{}`, or raises `PublicProjects.SenegalNumeroDIdentificationNational.Error`. |
| `describe(kind)` | The fixed description of an error kind; it never contains any part of the input. |
| `%PublicProjects.SenegalNumeroDIdentificationNational{}` | A validated value in its compact form; `to_string/1` gives the compact form; two spellings of one identifier give equal structs. |
| `PublicProjects.SenegalNumeroDIdentificationNational.Error` | The exception raised by `parse!/1`; its `:kind` field is the rule broken. |
| kinds | `:characters`, `:length`, `:checksum`, `:date`, `:structure`. |

Every public function accepts any binary and never raises for one (except `parse!/1`, on purpose); a non-binary argument is a `FunctionClauseError`. Full documentation is in the module's `@doc` attributes (`h PublicProjects.SenegalNumeroDIdentificationNational` in IEx).

## Design

- **Specification first.** [spec/index.md](spec/index.md) is the contract. A change to a rule
  changes the spec, the code, the `@doc` documentation and the tests together.
- **Report, never repair.** Invalid input is reported, not corrected.
- **Total.** Validation returns for every string, including empty strings and any Unicode. A
  test feeds it multi-byte characters at every position.
- **Standalone.** No runtime dependencies, and no code shared with the other identifier
  packages in its family: it carries its own copy of every helper it uses.
- **Strict.** Compiles with `--warnings-as-errors` and is `mix format` clean; byte-level ASCII tests, as the Rust crate's.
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
mix test                          # unit tests, doctests, worked examples and the README examples
mix compile --warnings-as-errors
mix format --check-formatted
```

## References

- [National identification number](https://en.wikipedia.org/wiki/National_identification_number)
- [Specification](spec/index.md)
- Lily Design System `senegal-numero-d-identification-national-input` and `senegal-numero-d-identification-national-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
