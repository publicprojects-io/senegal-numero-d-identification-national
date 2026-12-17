---
title: "Identifier: National Identification Number (NIN) (Senegal)"
identifier: senegal-numero-d-identification-national
version: 0.1.1
status: accepted
---

# Identifier: National Identification Number (NIN) (Senegal)

| | |
|---|---|
| Country | Senegal |
| Country (native) | Sénégal |
| ISO 3166 code | `SN` |
| Identifier | National Identification Number (NIN) |
| Native name | Numéro d'identification national (NIN) |
| Check digit | none published; format rules only |
| Error kinds reported | `Characters`, `Length`, `Structure` |

## Description

Thirteen digits under Decree 2005-787: a sex digit (1 male, 2 female), the three-digit civil registry centre, the four-digit year the birth was registered and a five-digit registration number, sometimes followed by a one-digit differentiation index. There is no check digit.

## Where it is found

Printed on the back of the Senegalese ECOWAS biometric identity card, in the electoral block.

## Validation is not verification

A value that passes `validate` is well formed. Only the issuing authority can say whether it was
issued, whether it is current, and to whom it belongs.

## References

- [National identification number](https://en.wikipedia.org/wiki/National_identification_number)
- Lily Design System `senegal-numero-d-identification-national-input` and `senegal-numero-d-identification-national-view` components, whose documented format
  and validator the family follows.
- The reference implementation, the Rust crate [`senegal-numero-d-identification-national`](https://github.com/publicprojects-io/senegal-numero-d-identification-national/tree/main/implementations/rust).
