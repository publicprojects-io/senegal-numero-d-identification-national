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
