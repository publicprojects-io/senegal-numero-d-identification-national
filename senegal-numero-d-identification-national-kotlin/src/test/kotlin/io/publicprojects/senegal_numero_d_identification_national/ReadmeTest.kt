// The README's code examples, run as tests so that the README cannot drift from the code.
// Generated from the same snippets as the README.
package io.publicprojects.senegal_numero_d_identification_national

import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertFailsWith
import kotlin.test.assertNull
import kotlin.test.assertTrue

class ReadmeTest {
    /** README: 1. Validate what the user typed */
    @Test
    fun tutorial1() {
        val typed = "1 234 1985 01234"
        if (SenegalNumeroDIdentificationNational.validate(typed) == null) {
            // Accept the value.
        }
        assertTrue(SenegalNumeroDIdentificationNational.isValid(typed))
    }

    /** README: 2. Tell the user what is wrong */
    @Test
    fun tutorial2() {
        fun message(error: ErrorKind): String = when (error) {
            ErrorKind.CHARACTERS -> "This number contains characters that are not allowed."
            ErrorKind.LENGTH -> "This number has the wrong number of characters."
            ErrorKind.CHECKSUM -> "This number looks mistyped: its check digit does not match."
            ErrorKind.DATE -> "The date of birth in this number is not a real date."
            ErrorKind.STRUCTURE -> "This number does not follow the issuing rules."
        }

        val error = SenegalNumeroDIdentificationNational.validate("\u00a7 234 1985 01234")
        assertEquals("This number contains characters that are not allowed.", error?.let { message(it) })
    }

    /** README: 3. Keep the validated value */
    @Test
    fun tutorial3() {
        val id = SenegalNumeroDIdentificationNational.parse("1 234 1985 01234")
        assertEquals("1234198501234", id.value)
        assertEquals("stored 13 characters", "stored ${id.value.length} characters")
    }

    /** README: 4. Normalize before storing */
    @Test
    fun tutorial4() {
        assertEquals("1234198501234", SenegalNumeroDIdentificationNational.compact("1 234 1985 01234"))
    }

    /** README: 5. Check many values at once */
    @Test
    fun tutorial5() {
        val inputs = listOf("1 234 1985 01234", "\u00a7 234 1985 01234", "")
        val accepted = inputs.filter { SenegalNumeroDIdentificationNational.isValid(it) }
        assertEquals(listOf("1 234 1985 01234"), accepted)

        val problems = inputs.mapNotNull { SenegalNumeroDIdentificationNational.validate(it) }
        assertEquals(2, problems.size)
    }

    /** README: 6. Catch an invalid value */
    @Test
    fun tutorial6() {
        val thrown = assertFailsWith<IdentifierException> { SenegalNumeroDIdentificationNational.parse("\u00a7 234 1985 01234") }
        assertEquals(ErrorKind.CHARACTERS, thrown.kind)
        assertNull(SenegalNumeroDIdentificationNational.parseOrNull("\u00a7 234 1985 01234"))
    }
}
