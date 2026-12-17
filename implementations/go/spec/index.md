# Spec: National Identification Number (NIN) (Senegal) — Go

- **Package**: `github.com/publicprojects-io/senegal-numero-d-identification-national/implementations/go`
- **Source**: [`senegal_numero_d_identification_national.go`](../senegal_numero_d_identification_national.go)
- **Status**: implemented
- **Twin**: the Rust crate `senegal-numero-d-identification-national`, whose spec has the same rules and worked examples
- **Rules source**: Lily Design System `senegal-numero-d-identification-national` components and validator; [National identification number](https://en.wikipedia.org/wiki/National_identification_number)

This file is the contract for the package and the source of truth. Where the code, the
Go doc comments, the README or the tests disagree with it, this file wins: fix the other file, or
change this spec on purpose and bring the others, and the Rust twin, into line in the same change.

## Identifier

| | |
|---|---|
| Country | Senegal (Sénégal) |
| ISO 3166 code | `SN` |
| Identifier | National Identification Number (NIN) |
| Native name | Numéro d'identification national (NIN) |
| Check digit | none published |

Thirteen digits under Decree 2005-787: a sex digit (1 male, 2 female), the three-digit civil registry centre, the four-digit year the birth was registered and a five-digit registration number, sometimes followed by a one-digit differentiation index. There is no check digit.

Where a person finds it: Printed on the back of the Senegalese ECOWAS biometric identity card, in the electoral block.

## Format

Thirteen digits under Decree 2005-787: a sex digit (1 male, 2 female), the three-digit civil registry centre, the four-digit year the birth was registered and a five-digit registration number, sometimes followed by a one-digit differentiation index. There is no check digit.

## Normalization

### `Compact(value string) string`

- The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
- Total over strings; never panics.
- Idempotent: `Compact(Compact(x)) == Compact(x)`.

| Input | `compact` |
|---|---|
| `1 234 1985 01234` | `1234198501234` |

## Contract

### `Validate(value string) error`

- Validates the compact form; therefore validating `x` and validating `compact(x)` agree.
- Rules: Thirteen digits (Decree 2005-787), the national identification number (NIN): a sex digit (1 male, 2 female), the three-digit civil registry centre, the four-digit year the birth was registered and a five-digit registration number, sometimes followed by a one-digit differentiation index. There is no check digit.
- The rules are tried in this order and the first broken is returned:

1. `Characters`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
2. `Length`: too few or too many characters once separators are removed.
3. `Structure`: a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued.

- Nothing is repaired: no trimming to length, padding, re-casing or guessing.
- `nil` means well formed, not issued.
- For every string, the result is the same as the Rust crate's `validate`
  (`Ok(())` ↔ `nil`, `Err(Error::K)` ↔ the `ErrorKind` constant `K`).

- `Validate` returns either `nil` or an `ErrorKind` value.
- `IsValid(x)` is true exactly when `Validate(x)` is nil.
- `Parse(x)` returns the error `e` exactly when `Validate(x)` returns `e`; otherwise a `SenegalNumeroDIdentificationNational` holding `Compact(x)`.
- `SenegalNumeroDIdentificationNational.String()` and `MarshalText` give the compact form; `UnmarshalText` validates as `Parse` does; two values are `==` when their compact forms are equal.
- The zero `SenegalNumeroDIdentificationNational` holds an empty string and was never validated.

### Error kinds

| Kind | Description | Reachable in this package |
|---|---|---|
| `Characters` | `characters that cannot appear in this identifier` | yes |
| `Length` | `the wrong number of characters` | yes |
| `Checksum` | `the check digit or check letter does not match` | no |
| `Date` | `an embedded date that is not a real calendar date` | no |
| `Structure` | `a structural rule of the scheme is broken` | yes |

No error carries any part of the input.

## Worked examples

Each row is asserted by the package's tests, and by the Rust twin's.

| Input | Result |
|---|---|
| `1 234 1985 01234` | `nil` |
| `123419850123` | `senegal_numero_d_identification_national.Length` |
| `3234198501234` | `senegal_numero_d_identification_national.Structure` |
| `22341985012341` | `nil` |
| `§ 234 1985 01234` | `senegal_numero_d_identification_national.Characters` |

## Invariants

- Pure: no I/O, no global state, no locale; the same input always gives the same result.
- Total: no string makes validation fail with anything other than an error kind, including empty
  strings, multi-byte characters at any position and strings of any length.
- No runtime dependencies, no code shared with other packages.
- Errors never echo the input.

## Out of scope

- Whether the identifier was issued, is current, or belongs to a particular person.
- Formatting an identifier for display with separators.
- Other identifiers issued by the same authority with a different shape.

## Change workflow

A change to a rule, a signature or an error condition updates, together and in the same change:

1. this file, and the Rust twin's spec;
2. the code in `senegal_numero_d_identification_national.go`, and the Rust twin's;
3. the Go doc comments and the README;
4. the tests, including the worked examples table above.

## References

- [National identification number](https://en.wikipedia.org/wiki/National_identification_number)
- Lily Design System `senegal-numero-d-identification-national-input` and `senegal-numero-d-identification-national-view` component documentation.
