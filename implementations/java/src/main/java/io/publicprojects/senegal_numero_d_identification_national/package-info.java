/**
 * Validate the National Identification Number (NIN) of Senegal (Numéro d'identification national (NIN)).
 *
 * <p>Thirteen digits under Decree 2005-787: a sex digit (1 male, 2 female), the three-digit civil
 * registry centre, the four-digit year the birth was registered and a five-digit registration
 * number, sometimes followed by a one-digit differentiation index. There is no check digit.
 *
 * <p>Thirteen digits (Decree 2005-787), the national identification number (NIN): a sex digit (1 male,
 * 2 female), the three-digit civil registry centre, the four-digit year the birth was registered
 * and a five-digit registration number, sometimes followed by a one-digit differentiation index.
 * There is no check digit.
 *
 * <p>The rules are tried in order and the first one broken is reported:
 *
 * <ul>
 *   <li>{@link ErrorKind#CHARACTERS}: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.</li>
 *   <li>{@link ErrorKind#LENGTH}: too few or too many characters once separators are removed.</li>
 *   <li>{@link ErrorKind#STRUCTURE}: a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued.</li>
 * </ul>
 *
 * <p>Nothing is repaired: a value is never trimmed to length, padded, re-cased or guessed. A
 * value that passes is well formed; it does not prove that the identifier was issued.
 *
 * <p>This package is the Java twin of the Rust crate {@code senegal-numero-d-identification-national}: same rules, same error
 * kinds, same worked examples. The contract is in {@code spec/index.md}.
 */
package io.publicprojects.senegal_numero_d_identification_national;
