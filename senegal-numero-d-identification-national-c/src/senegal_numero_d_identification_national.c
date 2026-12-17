/*
 * senegal_numero_d_identification_national.c: the National Identification Number (NIN) (Senegal)
 * validator.
 *
 * The C twin of the Rust crate senegal-numero-d-identification-national; the public API is
 * documented in include/senegal_numero_d_identification_national.h and
 * the contract in spec/index.md. Every helper here is static: the only visible symbols are the
 * senegal_numero_d_identification_national_ functions declared in the header.
 */
#include "senegal_numero_d_identification_national.h"

#include <stdint.h>
#include <stdlib.h>
#include <string.h>

/* The size of the stack buffer validation compacts into. A longer compact form (far longer
 * than any identifier) is built on the heap, so that the answer is the Rust crate's for every
 * input, however long. */
#define COMPACT_STACK_BUFFER 256

/* ---------------------------------------------------------------------------------------------
 * Private helpers. Each identifier library carries its own copy of the helpers it uses, so the
 * libraries share no code and have no dependencies. */

/* Writes byte c at position at of a compact form being built in out (out_size bytes), when it
 * fits with room left for the terminating NUL; otherwise does nothing. Every compact function
 * writes through emit, so a short buffer is never overrun, and returns the full length. */
static void emit(char *out, size_t out_size, size_t at, char c) {
    if (out != NULL && at + 1 < out_size) {
        out[at] = c;
    }
}

/* The identifier (length bytes) with its separators (space, dot, dash, slash) removed; nothing
 * else is touched. Writes what fits into out (see emit) and returns the full length. */
static size_t strip_separators(const char *value, size_t length, char *out, size_t out_size) {
    size_t len = 0;
    for (size_t i = 0; i < length; i++) {
        char c = value[i];
        if (c != ' ' && c != '.' && c != '-' && c != '/') {
            emit(out, out_size, len++, c);
        }
    }
    return len;
}

/* True when byte c is an ASCII digit. */
static bool is_digit(char c) {
    return c >= '0' && c <= '9';
}

/* True when s (n bytes) is non-empty and every byte is an ASCII digit. */
static bool is_digits(const char *s, size_t n) {
    if (n == 0) {
        return false;
    }
    for (size_t i = 0; i < n; i++) {
        if (!is_digit(s[i])) {
            return false;
        }
    }
    return true;
}

/* Every byte a digit (else Characters), and the length one of the count allowed lengths (else
 * Length); SENEGAL_NUMERO_D_IDENTIFICATION_NATIONAL_OK when both hold. */
static senegal_numero_d_identification_national_result check_digits(const char *s, size_t n, const size_t *lengths, size_t count) {
    if (!is_digits(s, n)) {
        return SENEGAL_NUMERO_D_IDENTIFICATION_NATIONAL_CHARACTERS;
    }
    for (size_t i = 0; i < count; i++) {
        if (lengths[i] == n) {
            return SENEGAL_NUMERO_D_IDENTIFICATION_NATIONAL_OK;
        }
    }
    return SENEGAL_NUMERO_D_IDENTIFICATION_NATIONAL_LENGTH;
}

/* ---------------------------------------------------------------------------------------------
 * The compact form, built into a caller's buffer. */

static size_t compact_unchecked(const char *value, size_t length, char *out, size_t out_size);

/* The compact form of value (length bytes) as a NUL-terminated string of *len bytes: in buf
 * (buf_size bytes) when it fits, otherwise in a new heap block that the caller frees. NULL only
 * when that heap allocation fails. */
static char *compact_view(const char *value, size_t length, char *buf, size_t buf_size, size_t *len) {
    size_t n = compact_unchecked(value, length, buf, buf_size);
    *len = n;
    if (n < buf_size) {
        buf[n] = '\0';
        return buf;
    }
    char *heap = malloc(n + 1);
    if (heap == NULL) {
        return NULL;
    }
    (void)compact_unchecked(value, length, heap, n + 1);
    heap[n] = '\0';
    return heap;
}

/* ---------------------------------------------------------------------------------------------
 * The validator. It receives the compact form (s, n bytes; s[n] is NUL) and applies the
 * scheme's rules in order, returning the first rule broken, or
 * SENEGAL_NUMERO_D_IDENTIFICATION_NATIONAL_OK when every rule passes. It
 * returns exactly what the Rust crate's validator returns for the same input. */

static senegal_numero_d_identification_national_result validate_compact(const char *s, size_t n) {
    // Thirteen digits, or fourteen with the differentiation index.
    senegal_numero_d_identification_national_result r = check_digits(s, n, (const size_t[]){13, 14}, 2);
    if (r != SENEGAL_NUMERO_D_IDENTIFICATION_NATIONAL_OK) {
        return r;
    }
    // The first digit is the sex: 1 male, 2 female; anything else is Structure.
    if (s[0] == '1' || s[0] == '2') {
        return SENEGAL_NUMERO_D_IDENTIFICATION_NATIONAL_OK;
    }
    return SENEGAL_NUMERO_D_IDENTIFICATION_NATIONAL_STRUCTURE;
}

/* Removes separators; see the public compact function. */
static size_t compact_unchecked(const char *value, size_t length, char *out, size_t out_size) {
    return strip_separators(value, length, out, out_size);
}

/* ---------------------------------------------------------------------------------------------
 * The public API. */

senegal_numero_d_identification_national_result senegal_numero_d_identification_national_validate(const char *value) {
    if (value == NULL) {
        return SENEGAL_NUMERO_D_IDENTIFICATION_NATIONAL_CHARACTERS;
    }
    return senegal_numero_d_identification_national_validate_n(value, strlen(value));
}

senegal_numero_d_identification_national_result senegal_numero_d_identification_national_validate_n(const char *value, size_t length) {
    if (value == NULL) {
        return SENEGAL_NUMERO_D_IDENTIFICATION_NATIONAL_CHARACTERS;
    }
    /* Separators are removed first, then the identifier's own rules run on what remains. */
    char buf[COMPACT_STACK_BUFFER];
    size_t n;
    char *s = compact_view(value, length, buf, sizeof buf, &n);
    if (s == NULL) {
        /* Only a compact form of COMPACT_STACK_BUFFER bytes or more reaches the heap, and no
         * identifier is that long. */
        return SENEGAL_NUMERO_D_IDENTIFICATION_NATIONAL_LENGTH;
    }
    senegal_numero_d_identification_national_result result = validate_compact(s, n);
    if (s != buf) {
        free(s);
    }
    return result;
}

bool senegal_numero_d_identification_national_is_valid(const char *value) {
    return senegal_numero_d_identification_national_validate(value) == SENEGAL_NUMERO_D_IDENTIFICATION_NATIONAL_OK;
}

bool senegal_numero_d_identification_national_is_valid_n(const char *value, size_t length) {
    return senegal_numero_d_identification_national_validate_n(value, length) == SENEGAL_NUMERO_D_IDENTIFICATION_NATIONAL_OK;
}

size_t senegal_numero_d_identification_national_compact(const char *value, char *out, size_t out_size) {
    return senegal_numero_d_identification_national_compact_n(value, value == NULL ? 0 : strlen(value), out, out_size);
}

size_t senegal_numero_d_identification_national_compact_n(const char *value, size_t length, char *out, size_t out_size) {
    if (out == NULL) {
        out_size = 0;
    }
    size_t n = value == NULL ? 0 : compact_unchecked(value, length, out, out_size);
    if (out_size > 0) {
        out[n < out_size ? n : out_size - 1] = '\0';
    }
    return n;
}

senegal_numero_d_identification_national_result senegal_numero_d_identification_national_parse(const char *value, senegal_numero_d_identification_national_value *out) {
    if (out == NULL) {
        return SENEGAL_NUMERO_D_IDENTIFICATION_NATIONAL_CHARACTERS;
    }
    out->compact[0] = '\0';
    senegal_numero_d_identification_national_result result = senegal_numero_d_identification_national_validate(value);
    if (result != SENEGAL_NUMERO_D_IDENTIFICATION_NATIONAL_OK) {
        return result;
    }
    if (senegal_numero_d_identification_national_compact(value, out->compact, sizeof out->compact) >= sizeof out->compact) {
        /* Unreachable: no valid compact form is that long. */
        out->compact[0] = '\0';
        return SENEGAL_NUMERO_D_IDENTIFICATION_NATIONAL_LENGTH;
    }
    return SENEGAL_NUMERO_D_IDENTIFICATION_NATIONAL_OK;
}

const char *senegal_numero_d_identification_national_describe(senegal_numero_d_identification_national_result result) {
    switch (result) {
    case SENEGAL_NUMERO_D_IDENTIFICATION_NATIONAL_OK:
        return "valid";
    case SENEGAL_NUMERO_D_IDENTIFICATION_NATIONAL_CHARACTERS:
        return "characters that cannot appear in this identifier";
    case SENEGAL_NUMERO_D_IDENTIFICATION_NATIONAL_LENGTH:
        return "the wrong number of characters";
    case SENEGAL_NUMERO_D_IDENTIFICATION_NATIONAL_CHECKSUM:
        return "the check digit or check letter does not match";
    case SENEGAL_NUMERO_D_IDENTIFICATION_NATIONAL_DATE:
        return "an embedded date that is not a real calendar date";
    case SENEGAL_NUMERO_D_IDENTIFICATION_NATIONAL_STRUCTURE:
        return "a structural rule of the scheme is broken";
    }
    return "unknown result";
}
