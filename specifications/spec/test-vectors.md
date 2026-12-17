---
title: "Test vectors: National Identification Number (NIN) (Senegal)"
identifier: senegal-numero-d-identification-national
version: 0.1.1
status: accepted
---

# Test vectors: National Identification Number (NIN) (Senegal)

Every row is a test that an implementation MUST pass ([REQ-30](requirements.md#req-30),
[REQ-31](requirements.md#req-31)). The same vectors are in
[test-vectors.json](../test-vectors.json). Each comes from the reference implementation's
documentation and tests and is checked against it. Inputs are shown in backticks;
"(empty string)" is the empty string, and `\|` stands for a vertical bar.

## Worked examples

`Expected` is `Ok` (valid) or the error kind `validate(input)` reports. `Compact form` is
`compact(input)`.

| ID | Input | Expected | Compact form |
|---|---|---|---|
| <a id="tv-1"></a>TV-1 | `1 234 1985 01234` | `Ok` | `1234198501234` |
| <a id="tv-2"></a>TV-2 | `123419850123` | `Length` | `123419850123` |
| <a id="tv-3"></a>TV-3 | `3234198501234` | `Structure` | `3234198501234` |
| <a id="tv-4"></a>TV-4 | `22341985012341` | `Ok` | `22341985012341` |
| <a id="tv-5"></a>TV-5 | `§ 234 1985 01234` | `Characters` | `§234198501234` |

## Compact examples

| ID | Input | `compact(input)` |
|---|---|---|
| <a id="cv-1"></a>CV-1 | `1 234 1985 01234` | `1234198501234` |
