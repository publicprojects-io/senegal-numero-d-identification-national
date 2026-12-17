# National Identification Number (NIN) (Senegal)

Validate the **National Identification Number (NIN)** of **Senegal** — Numéro d'identification national (NIN) (Sénégal) across
15 programming languages, backed by a single language-neutral specification.

## At a glance

| | |
|---|---|
| Country | Senegal (Sénégal), ISO 3166 code `SN` |
| Identifier | National Identification Number (NIN) |
| Native name | Numéro d'identification national (NIN) |
| Example | `1 234 1985 01234` (compact form `1234198501234`) |
| Check digit | none published; format rules only |
| Error kinds reported | `Characters`, `Length`, `Structure` |

Thirteen digits under Decree 2005-787: a sex digit (1 male, 2 female), the three-digit civil registry centre, the four-digit year the birth was registered and a five-digit registration number, sometimes followed by a one-digit differentiation index. There is no check digit.

**Where to find it:** Printed on the back of the Senegalese ECOWAS biometric identity card, in the electoral block.

## Format and validation rules

**Format:** Thirteen digits under Decree 2005-787: a sex digit (1 male, 2 female), the three-digit civil registry centre, the four-digit year the birth was registered and a five-digit registration number, sometimes followed by a one-digit differentiation index. There is no check digit.

**Rules:** Thirteen digits (Decree 2005-787), the national identification number (NIN): a sex digit (1 male, 2 female), the three-digit civil registry centre, the four-digit year the birth was registered and a five-digit registration number, sometimes followed by a one-digit differentiation index. There is no check digit.

Validation is not verification: a valid value is well formed, not proof that the identifier was
issued or belongs to a particular person.

## Specification

- [Language-neutral specification](../specifications/senegal-numero-d-identification-national-with-specifications/spec/index.md)
- [Algorithm (pseudocode)](../specifications/senegal-numero-d-identification-national-with-specifications/spec/algorithm.md)
- [Test vectors (JSON)](../specifications/senegal-numero-d-identification-national-with-specifications/test-vectors.json)
- [National identification number](https://en.wikipedia.org/wiki/National_identification_number)

## Implementations

Every package is standalone, has zero runtime dependencies, and agrees with the Rust reference
crate on every input:

| Language | Package | Documentation | Package spec |
|---|---|---|---|
| C | [`senegal-numero-d-identification-national-c`](senegal-numero-d-identification-national-c/) | [README](senegal-numero-d-identification-national-c/README.md) | [spec](senegal-numero-d-identification-national-c/spec/index.md) |
| C++ | [`senegal-numero-d-identification-national-cpp`](senegal-numero-d-identification-national-cpp/) | [README](senegal-numero-d-identification-national-cpp/README.md) | [spec](senegal-numero-d-identification-national-cpp/spec/index.md) |
| C# | [`senegal-numero-d-identification-national-csharp`](senegal-numero-d-identification-national-csharp/) | [README](senegal-numero-d-identification-national-csharp/README.md) | [spec](senegal-numero-d-identification-national-csharp/spec/index.md) |
| Elixir | [`senegal-numero-d-identification-national-elixir`](senegal-numero-d-identification-national-elixir/) | [README](senegal-numero-d-identification-national-elixir/README.md) | [spec](senegal-numero-d-identification-national-elixir/spec/index.md) |
| Go | [`senegal-numero-d-identification-national-go`](senegal-numero-d-identification-national-go/) | [README](senegal-numero-d-identification-national-go/README.md) | [spec](senegal-numero-d-identification-national-go/spec/index.md) |
| Java | [`senegal-numero-d-identification-national-java`](senegal-numero-d-identification-national-java/) | [README](senegal-numero-d-identification-national-java/README.md) | [spec](senegal-numero-d-identification-national-java/spec/index.md) |
| JavaScript | [`senegal-numero-d-identification-national-javascript`](senegal-numero-d-identification-national-javascript/) | [README](senegal-numero-d-identification-national-javascript/README.md) | [spec](senegal-numero-d-identification-national-javascript/spec/index.md) |
| Kotlin | [`senegal-numero-d-identification-national-kotlin`](senegal-numero-d-identification-national-kotlin/) | [README](senegal-numero-d-identification-national-kotlin/README.md) | [spec](senegal-numero-d-identification-national-kotlin/spec/index.md) |
| PHP | [`senegal-numero-d-identification-national-php`](senegal-numero-d-identification-national-php/) | [README](senegal-numero-d-identification-national-php/README.md) | [spec](senegal-numero-d-identification-national-php/spec/index.md) |
| Python | [`senegal-numero-d-identification-national-python`](senegal-numero-d-identification-national-python/) | [README](senegal-numero-d-identification-national-python/README.md) | [spec](senegal-numero-d-identification-national-python/spec/index.md) |
| Ruby | [`senegal-numero-d-identification-national-ruby`](senegal-numero-d-identification-national-ruby/) | [README](senegal-numero-d-identification-national-ruby/README.md) | [spec](senegal-numero-d-identification-national-ruby/spec/index.md) |
| Rust | [`senegal-numero-d-identification-national-rust`](senegal-numero-d-identification-national-rust/) | [README](senegal-numero-d-identification-national-rust/README.md) | [spec](senegal-numero-d-identification-national-rust/spec/index.md) |
| Swift | [`senegal-numero-d-identification-national-swift`](senegal-numero-d-identification-national-swift/) | [README](senegal-numero-d-identification-national-swift/README.md) | [spec](senegal-numero-d-identification-national-swift/spec/index.md) |
| TypeScript | [`senegal-numero-d-identification-national-typescript`](senegal-numero-d-identification-national-typescript/) | [README](senegal-numero-d-identification-national-typescript/README.md) | [spec](senegal-numero-d-identification-national-typescript/spec/index.md) |
| Zig | [`senegal-numero-d-identification-national-zig`](senegal-numero-d-identification-national-zig/) | [README](senegal-numero-d-identification-national-zig/README.md) | [spec](senegal-numero-d-identification-national-zig/spec/index.md) |

## Privacy and security

A national identifier is personal data. Validate it at the point of entry, store it only where
needed, and keep it out of logs, URLs, analytics, and error messages. None of these packages log,
store, or transmit input, and their errors carry no part of the rejected value.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](../LICENSE.md).
