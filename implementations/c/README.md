# senegal-numero-d-identification-national-with-c

Validate the **National Identification Number (NIN)** of **Senegal** — Numéro d'identification national (NIN) (Sénégal) — in C.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The C twin of the Rust crate [`senegal-numero-d-identification-national`](https://github.com/publicprojects-io/senegal-numero-d-identification-national/tree/main/implementations/rust): same rules, same results.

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

Copy `include/senegal_numero_d_identification_national.h` and `src/senegal_numero_d_identification_national.c` into your project, or build the static library:

```sh
make            # build/libsenegal_numero_d_identification_national.a
make test       # unit tests, worked examples, README examples, and a sanitizer run
```

or with CMake:

```sh
cmake -S . -B build/cmake && cmake --build build/cmake && ctest --test-dir build/cmake
```

The library needs a C11 compiler and nothing else: no allocation in the common case, no global state, no locale. Include it as `#include "senegal_numero_d_identification_national.h"`.

## Quick start

```c
#include "senegal_numero_d_identification_national.h"

/* A well-formed value passes. */
senegal_numero_d_identification_national_validate("1 234 1985 01234"); /* SENEGAL_NUMERO_D_IDENTIFICATION_NATIONAL_OK */
senegal_numero_d_identification_national_is_valid("1 234 1985 01234"); /* true */

/* A malformed value fails with the rule it broke. */
senegal_numero_d_identification_national_validate("§ 234 1985 01234"); /* SENEGAL_NUMERO_D_IDENTIFICATION_NATIONAL_CHARACTERS */
```

## Tutorial

### 1. Validate what the user typed

```c
#include <assert.h>
#include "senegal_numero_d_identification_national.h"

void example_validate(void) {
    const char *typed = "1 234 1985 01234";
    if (senegal_numero_d_identification_national_validate(typed) == SENEGAL_NUMERO_D_IDENTIFICATION_NATIONAL_OK) {
        /* Accept the value. */
    }
    assert(senegal_numero_d_identification_national_is_valid(typed));
}
```

### 2. Tell the user what is wrong

```c
#include <assert.h>
#include <string.h>
#include "senegal_numero_d_identification_national.h"

static const char *message(senegal_numero_d_identification_national_result result) {
    switch (result) {
    case SENEGAL_NUMERO_D_IDENTIFICATION_NATIONAL_OK:
        return "";
    case SENEGAL_NUMERO_D_IDENTIFICATION_NATIONAL_CHARACTERS:
        return "This number contains characters that are not allowed.";
    case SENEGAL_NUMERO_D_IDENTIFICATION_NATIONAL_LENGTH:
        return "This number has the wrong number of characters.";
    case SENEGAL_NUMERO_D_IDENTIFICATION_NATIONAL_CHECKSUM:
        return "This number looks mistyped: its check digit does not match.";
    case SENEGAL_NUMERO_D_IDENTIFICATION_NATIONAL_DATE:
        return "The date of birth in this number is not a real date.";
    case SENEGAL_NUMERO_D_IDENTIFICATION_NATIONAL_STRUCTURE:
        return "This number does not follow the issuing rules.";
    }
    return "This number is not valid.";
}

void example_message(void) {
    assert(strcmp(message(senegal_numero_d_identification_national_validate("§ 234 1985 01234")), "This number contains characters that are not allowed.") == 0);
}
```

### 3. Keep the validated value

```c
#include <assert.h>
#include <string.h>
#include "senegal_numero_d_identification_national.h"

void example_parse(void) {
    senegal_numero_d_identification_national_value id;
    if (senegal_numero_d_identification_national_parse("1 234 1985 01234", &id) == SENEGAL_NUMERO_D_IDENTIFICATION_NATIONAL_OK) {
        /* id.compact holds the compact form, ready to store. */
        assert(strcmp(id.compact, "1234198501234") == 0);
    }
}
```

### 4. Normalize before storing

```c
#include <assert.h>
#include <string.h>
#include "senegal_numero_d_identification_national.h"

void example_compact(void) {
    char out[64];
    /* Returns the length the compact form needs, like snprintf. */
    size_t needed = senegal_numero_d_identification_national_compact("1 234 1985 01234", out, sizeof out);
    assert(needed < sizeof out);
    assert(strcmp(out, "1234198501234") == 0);
}
```

### 5. Check many values at once

```c
#include <assert.h>
#include "senegal_numero_d_identification_national.h"

void example_many(void) {
    const char *inputs[] = {"1 234 1985 01234", "§ 234 1985 01234", ""};
    size_t accepted = 0;
    size_t problems = 0;
    for (size_t i = 0; i < sizeof inputs / sizeof inputs[0]; i++) {
        if (senegal_numero_d_identification_national_is_valid(inputs[i])) {
            accepted++;
        } else {
            problems++;
        }
    }
    assert(accepted == 1 && problems == 2);
}
```

### 6. Describe an invalid value

```c
#include <assert.h>
#include <string.h>
#include "senegal_numero_d_identification_national.h"

void example_describe(void) {
    senegal_numero_d_identification_national_result result = senegal_numero_d_identification_national_validate("§ 234 1985 01234");
    assert(result == SENEGAL_NUMERO_D_IDENTIFICATION_NATIONAL_CHARACTERS);
    /* The description names the rule; it never contains any part of the input. */
    assert(strcmp(senegal_numero_d_identification_national_describe(result), "characters that cannot appear in this identifier") == 0);
}
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `1 234 1985 01234` | `SENEGAL_NUMERO_D_IDENTIFICATION_NATIONAL_OK` |
| `123419850123` | `SENEGAL_NUMERO_D_IDENTIFICATION_NATIONAL_LENGTH` |
| `3234198501234` | `SENEGAL_NUMERO_D_IDENTIFICATION_NATIONAL_STRUCTURE` |
| `22341985012341` | `SENEGAL_NUMERO_D_IDENTIFICATION_NATIONAL_OK` |
| `§ 234 1985 01234` | `SENEGAL_NUMERO_D_IDENTIFICATION_NATIONAL_CHARACTERS` |

## Format

Thirteen digits under Decree 2005-787: a sex digit (1 male, 2 female), the three-digit civil registry centre, the four-digit year the birth was registered and a five-digit registration number, sometimes followed by a one-digit differentiation index. There is no check digit.

## Validation rules

Thirteen digits (Decree 2005-787), the national identification number (NIN): a sex digit (1 male, 2 female), the three-digit civil registry centre, the four-digit year the birth was registered and a five-digit registration number, sometimes followed by a one-digit differentiation index. There is no check digit.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `SENEGAL_NUMERO_D_IDENTIFICATION_NATIONAL_CHARACTERS` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§ 234 1985 01234` |
| `SENEGAL_NUMERO_D_IDENTIFICATION_NATIONAL_LENGTH` | too few or too many characters once separators are removed | `123419850123` |
| `SENEGAL_NUMERO_D_IDENTIFICATION_NATIONAL_STRUCTURE` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `3234198501234` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `senegal_numero_d_identification_national_result senegal_numero_d_identification_national_validate(const char *value)` | Check a value: `SENEGAL_NUMERO_D_IDENTIFICATION_NATIONAL_OK`, or the kind of the first rule it broke. |
| `bool senegal_numero_d_identification_national_is_valid(const char *value)` | Check a value when only yes or no matters. |
| `size_t senegal_numero_d_identification_national_compact(const char *value, char *out, size_t out_size)` | Write the normalized form that is validated and stored; returns the length it needs, like `snprintf`. |
| `senegal_numero_d_identification_national_validate_n`, `senegal_numero_d_identification_national_is_valid_n`, `senegal_numero_d_identification_national_compact_n` | The same, for a string given by pointer and length (which may hold NUL bytes). |
| `senegal_numero_d_identification_national_result senegal_numero_d_identification_national_parse(const char *value, senegal_numero_d_identification_national_value *out)` | Validate and keep the compact form in a `senegal_numero_d_identification_national_value`. |
| `const char *senegal_numero_d_identification_national_describe(senegal_numero_d_identification_national_result result)` | A short description of the rule, which never contains any part of the input. |
| `senegal_numero_d_identification_national_result` | `SENEGAL_NUMERO_D_IDENTIFICATION_NATIONAL_OK` (0), `SENEGAL_NUMERO_D_IDENTIFICATION_NATIONAL_CHARACTERS`, `SENEGAL_NUMERO_D_IDENTIFICATION_NATIONAL_LENGTH`, `SENEGAL_NUMERO_D_IDENTIFICATION_NATIONAL_CHECKSUM`, `SENEGAL_NUMERO_D_IDENTIFICATION_NATIONAL_DATE`, `SENEGAL_NUMERO_D_IDENTIFICATION_NATIONAL_STRUCTURE`. |

Every function is total over NUL-terminated strings, of any length and any bytes, and never reads or writes out of bounds. A `NULL` value is rejected as `SENEGAL_NUMERO_D_IDENTIFICATION_NATIONAL_CHARACTERS` (and compacts to the empty string). Every public symbol starts with `senegal_numero_d_identification_national_` or `SENEGAL_NUMERO_D_IDENTIFICATION_NATIONAL_`, so this library links together with the other libraries of its family. Full documentation is in the Doxygen comments of `include/senegal_numero_d_identification_national.h`.

## Design

- **Specification first.** [spec/index.md](spec/index.md) is the contract. A change to a rule
  changes the spec, the code, the Doxygen comments and the tests together.
- **Report, never repair.** Invalid input is reported, not corrected.
- **Total.** Validation returns for every string, including empty strings and any Unicode. A
  test feeds it multi-byte characters at every position.
- **Standalone.** No runtime dependencies, and no code shared with the other identifier
  packages in its family: it carries its own copy of every helper it uses.
- **Strict.** Built with `-std=c11 -Wall -Wextra -Wpedantic -Werror -Wconversion -Wsign-conversion`, and tested under AddressSanitizer and UndefinedBehaviorSanitizer; byte-level ASCII tests, as the Rust crate's.
- **No allocation in the common case.** The compact form is built in a 256-byte stack buffer; only a compact form longer than that (far beyond any identifier) is built on the heap, so even a very long string gets exactly the Rust crate's answer.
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
make test    # unit tests, worked examples, README examples, sanitizer run
make clean
```

## References

- [National identification number](https://en.wikipedia.org/wiki/National_identification_number)
- [Specification](spec/index.md)
- Lily Design System `senegal-numero-d-identification-national-input` and `senegal-numero-d-identification-national-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
