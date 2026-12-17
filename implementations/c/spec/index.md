# Spec: National Identification Number (NIN) (Senegal) — C

- **Package**: `senegal-numero-d-identification-national-with-c`
- **Source**: [`src/senegal_numero_d_identification_national.c`](../src/senegal_numero_d_identification_national.c)
- **Status**: implemented
- **Twin**: the Rust crate `senegal-numero-d-identification-national`, whose spec has the same rules and worked examples
- **Rules source**: Lily Design System `senegal-numero-d-identification-national` components and validator; [National identification number](https://en.wikipedia.org/wiki/National_identification_number)

This file is the contract for the package and the source of truth. Where the code, the
Doxygen comments, the README or the tests disagree with it, this file wins: fix the other file, or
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

### `size_t senegal_numero_d_identification_national_compact(const char *value, char *out, size_t out_size)`

- The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
- Total over strings; `NULL` compacts to the empty string; returns the full length and writes at most `out_size` bytes, NUL included.
- Idempotent: `compact(compact(x)) == compact(x)`.

| Input | `compact` |
|---|---|
| `1 234 1985 01234` | `1234198501234` |

## Contract

### `senegal_numero_d_identification_national_result senegal_numero_d_identification_national_validate(const char *value)`

- Validates the compact form; therefore validating `x` and validating `compact(x)` agree.
- Rules: Thirteen digits (Decree 2005-787), the national identification number (NIN): a sex digit (1 male, 2 female), the three-digit civil registry centre, the four-digit year the birth was registered and a five-digit registration number, sometimes followed by a one-digit differentiation index. There is no check digit.
- The rules are tried in this order and the first broken is returned:

1. `SENEGAL_NUMERO_D_IDENTIFICATION_NATIONAL_CHARACTERS`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
2. `SENEGAL_NUMERO_D_IDENTIFICATION_NATIONAL_LENGTH`: too few or too many characters once separators are removed.
3. `SENEGAL_NUMERO_D_IDENTIFICATION_NATIONAL_STRUCTURE`: a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued.

- Nothing is repaired: no trimming to length, padding, re-casing or guessing.
- `SENEGAL_NUMERO_D_IDENTIFICATION_NATIONAL_OK` means well formed, not issued.
- For every string, the result is the same as the Rust crate's `validate`
  (`Ok(())` ↔ `SENEGAL_NUMERO_D_IDENTIFICATION_NATIONAL_OK`, `Err(Error::K)` ↔ `SENEGAL_NUMERO_D_IDENTIFICATION_NATIONAL_K`).

- `senegal_numero_d_identification_national_validate` returns `SENEGAL_NUMERO_D_IDENTIFICATION_NATIONAL_OK` (zero) or exactly one of the five error kinds; `NULL` gives `SENEGAL_NUMERO_D_IDENTIFICATION_NATIONAL_CHARACTERS`.
- `senegal_numero_d_identification_national_is_valid(x)` is true exactly when `senegal_numero_d_identification_national_validate(x)` is `SENEGAL_NUMERO_D_IDENTIFICATION_NATIONAL_OK`.
- `senegal_numero_d_identification_national_compact(x, out, size)` returns the length of the compact form and, when `out` is not `NULL` and `size` is not zero, writes as much of it as fits followed by a NUL (as `snprintf` does); `out` may be `NULL` (then nothing is written).
- `senegal_numero_d_identification_national_parse(x, &v)` returns what `senegal_numero_d_identification_national_validate(x)` returns; on `SENEGAL_NUMERO_D_IDENTIFICATION_NATIONAL_OK`, `v.compact` holds the compact form, otherwise the empty string.
- `senegal_numero_d_identification_national_describe(k)` returns the fixed description of `k`, the same text as the Rust crate's `Display`.

### Error kinds

| Kind | Description | Reachable in this package |
|---|---|---|
| `SENEGAL_NUMERO_D_IDENTIFICATION_NATIONAL_CHARACTERS` | `characters that cannot appear in this identifier` | yes |
| `SENEGAL_NUMERO_D_IDENTIFICATION_NATIONAL_LENGTH` | `the wrong number of characters` | yes |
| `SENEGAL_NUMERO_D_IDENTIFICATION_NATIONAL_CHECKSUM` | `the check digit or check letter does not match` | no |
| `SENEGAL_NUMERO_D_IDENTIFICATION_NATIONAL_DATE` | `an embedded date that is not a real calendar date` | no |
| `SENEGAL_NUMERO_D_IDENTIFICATION_NATIONAL_STRUCTURE` | `a structural rule of the scheme is broken` | yes |

No error carries any part of the input.

## Worked examples

Each row is asserted by the package's tests, and by the Rust twin's.

| Input | Result |
|---|---|
| `1 234 1985 01234` | `SENEGAL_NUMERO_D_IDENTIFICATION_NATIONAL_OK` |
| `123419850123` | `SENEGAL_NUMERO_D_IDENTIFICATION_NATIONAL_LENGTH` |
| `3234198501234` | `SENEGAL_NUMERO_D_IDENTIFICATION_NATIONAL_STRUCTURE` |
| `22341985012341` | `SENEGAL_NUMERO_D_IDENTIFICATION_NATIONAL_OK` |
| `§ 234 1985 01234` | `SENEGAL_NUMERO_D_IDENTIFICATION_NATIONAL_CHARACTERS` |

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
2. the code in `src/senegal_numero_d_identification_national.c`, and the Rust twin's;
3. the Doxygen comments and the README;
4. the tests, including the worked examples table above.

## References

- [National identification number](https://en.wikipedia.org/wiki/National_identification_number)
- Lily Design System `senegal-numero-d-identification-national-input` and `senegal-numero-d-identification-national-view` component documentation.
