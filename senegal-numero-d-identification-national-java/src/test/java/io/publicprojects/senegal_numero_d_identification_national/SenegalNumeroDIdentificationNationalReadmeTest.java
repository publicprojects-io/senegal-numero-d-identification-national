// The README's code examples, run as tests so that the README cannot drift from the code.
// Generated from the same snippets as the README.
package io.publicprojects.senegal_numero_d_identification_national;

import static org.junit.jupiter.api.Assertions.*;

import java.util.List;
import java.util.Optional;
import org.junit.jupiter.api.Test;

class SenegalNumeroDIdentificationNationalReadmeTest {
    /** README: 1. Validate what the user typed */
    @Test
    void tutorial1() {
        String typed = "1 234 1985 01234";
        if (SenegalNumeroDIdentificationNational.validate(typed).isEmpty()) {
            // Accept the value.
        }
        assertTrue(SenegalNumeroDIdentificationNational.isValid(typed));
    }

    /** README: 2. Tell the user what is wrong */
    @Test
    void tutorial2() {
        java.util.function.Function<ErrorKind, String> message = error -> switch (error) {
                case CHARACTERS -> "This number contains characters that are not allowed.";
                case LENGTH -> "This number has the wrong number of characters.";
                case CHECKSUM -> "This number looks mistyped: its check digit does not match.";
                case DATE -> "The date of birth in this number is not a real date.";
                case STRUCTURE -> "This number does not follow the issuing rules.";
        };

        Optional<ErrorKind> error = SenegalNumeroDIdentificationNational.validate("\u00a7 234 1985 01234");
        assertEquals("This number contains characters that are not allowed.", error.map(message).orElse(""));
    }

    /** README: 3. Keep the validated value */
    @Test
    void tutorial3() {
        SenegalNumeroDIdentificationNational id = SenegalNumeroDIdentificationNational.parse("1 234 1985 01234");
        assertEquals("1234198501234", id.value());
        assertEquals("stored 13 characters", "stored " + id.value().length() + " characters");
    }

    /** README: 4. Normalize before storing */
    @Test
    void tutorial4() {
        assertEquals("1234198501234", SenegalNumeroDIdentificationNational.compact("1 234 1985 01234"));
    }

    /** README: 5. Check many values at once */
    @Test
    void tutorial5() {
        List<String> inputs = List.of("1 234 1985 01234", "\u00a7 234 1985 01234", "");
        List<String> accepted = inputs.stream().filter(SenegalNumeroDIdentificationNational::isValid).toList();
        assertEquals(List.of("1 234 1985 01234"), accepted);

        long problems = inputs.stream().map(SenegalNumeroDIdentificationNational::validate).filter(Optional::isPresent).count();
        assertEquals(2, problems);
    }

    /** README: 6. Catch an invalid value */
    @Test
    void tutorial6() {
        IdentifierException thrown = assertThrows(IdentifierException.class, () -> SenegalNumeroDIdentificationNational.parse("\u00a7 234 1985 01234"));
        assertEquals(ErrorKind.CHARACTERS, thrown.kind());
        assertTrue(SenegalNumeroDIdentificationNational.tryParse("\u00a7 234 1985 01234").isEmpty());
    }
}
