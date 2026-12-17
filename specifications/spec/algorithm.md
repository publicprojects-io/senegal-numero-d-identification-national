---
title: "Algorithm: National Identification Number (NIN) (Senegal)"
identifier: senegal-numero-d-identification-national
version: 0.1.0
status: accepted
---

# Algorithm: National Identification Number (NIN) (Senegal)

This document defines `validate` and `compact` exactly. It is written from the reference
implementation, the Rust crate [`senegal-numero-d-identification-national`](https://github.com/publicprojects-io/senegal-numero-d-identification-national/tree/main/implementations/rust) (validator `senegal-numero-d-identification-national`), and
its comments; an implementation that follows it gives the same result as the Rust crate for every
input ([REQ-11](requirements.md#req-11)).

## Conventions

- Strings are sequences of characters (Unicode scalar values). `len(s)` is the number of
  **bytes** of the UTF-8 encoding of `s`; once a step has established that `s` is all ASCII,
  bytes and characters coincide. Where a length is measured before the ASCII check, the steps
  say so.
- Positions are 0-based. `s[i]` is the character at position `i`; `s[a..b]` is the characters
  at positions `a` to `b - 1`; `s[a..]` runs to the end.
- `report K` stops and returns the error kind `K`; `accept` stops and returns success. `x mod n`
  is the non-negative remainder. Integer arithmetic is exact unless a step says otherwise.
- `code(c)` is the code point of a character; `utf8(s)` is the sequence of bytes of the UTF-8
  encoding of `s`. Character tests are ASCII-only: a digit is `0`-`9`,
  an upper-case letter is `A`-`Z`, and no other Unicode digit or letter qualifies.
- Helpers called by name are defined in [Helpers](#helpers) at the end.

## Overview

```text
function validate(value):
    return validate_compact(compact(value))

function is_valid(value):
    return validate(value) is success
```

Normalization: `compact(value) = strip_separators(value)`: every space, full stop `.`, hyphen-minus `-` and solidus `/` is removed; nothing else is touched. See [strip_separators](#strip_separators).

Summary of the rules: Thirteen digits (Decree 2005-787), the national identification number (NIN): a sex digit (1 male, 2 female), the three-digit civil registry centre, the four-digit year the birth was registered and a five-digit registration number, sometimes followed by a one-digit differentiation index. There is no check digit.

The error kinds this identifier can report, in the order its rules first reach them:

1. `Characters`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
2. `Length`: too few or too many characters once separators are removed.
3. `Structure`: a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued.

## Steps

The input `s` is the compact form of the value (see [Normalization](format.md#normalization)).

There is no check digit.

1. **Characters and length.** `check_digits(s, [13, 14])`: every character of `s` must be an
   ASCII digit (an empty `s` fails too), else report `Characters`; `len(s)` must be 13, or 14
   with the differentiation index, else report `Length`.
2. **Sex digit.** `s[0]` must be `1` (male) or `2` (female), else report `Structure`.
3. Accept.

## Pseudocode

```text
function validate_compact(s):
    check_digits(s, [13, 14])                  # Characters, Length
    if s[0] not in {"1", "2"}:
        report Structure                       # Structure
    accept
```

## Notes

- Non-ASCII input: a non-ASCII character is never a digit, so it fails step 1 and is always
  reported as `Characters`; so is the empty string.
- The civil registry centre (positions 1-3), the year of registration (4-7), the registration
  number (8-12) and the optional index (13) are not checked.

## Helpers

The shared helpers this algorithm uses, with the same names and meaning as in the reference
implementation.

### strip_separators

`strip_separators(value) -> string`

The value with every space (U+0020), full stop `.`, hyphen-minus `-` and solidus `/` removed. Every
other character, including other whitespace and non-ASCII characters, is kept in order.

```text
function strip_separators(value):
    out = ""
    for each character c of value:
        if c is not one of ' ', '.', '-', '/':
            out = out + c
    return out
```

### is_digits

`is_digits(s) -> boolean`

True when `s` is non-empty and every character is an ASCII digit `0`-`9`.

```text
function is_digits(s):
    return len(s) > 0 and every character of s is in '0'..'9'
```

### check_digits

`check_digits(s, lengths) -> success or error`

Reports `Characters` unless `is_digits(s)` (so the empty string and any non-ASCII character
report `Characters`), then `Length` unless `len(s)` is one of `lengths`. Because the character
test comes first, the length is only ever measured on an all-ASCII string.

```text
function check_digits(s, lengths):
    if not is_digits(s):
        report Characters
    if len(s) is not in lengths:
        report Length
    succeed
```

## Source

The reference implementation is section `senegal-numero-d-identification-national` of `generator/defs/senegal-numero-d-identification-national/defs/rust.rs` in the Rust
generator, emitted as the crate [`senegal-numero-d-identification-national`](https://github.com/publicprojects-io/senegal-numero-d-identification-national/tree/main/implementations/rust).
