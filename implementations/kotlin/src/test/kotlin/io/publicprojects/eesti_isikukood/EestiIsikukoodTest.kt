package io.publicprojects.eesti_isikukood

import io.publicprojects.eesti_isikukood.EestiIsikukood.Companion.compact
import io.publicprojects.eesti_isikukood.EestiIsikukood.Companion.isValid
import io.publicprojects.eesti_isikukood.EestiIsikukood.Companion.parse
import io.publicprojects.eesti_isikukood.EestiIsikukood.Companion.parseOrNull
import io.publicprojects.eesti_isikukood.EestiIsikukood.Companion.validate
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertFailsWith
import kotlin.test.assertFalse
import kotlin.test.assertNotNull
import kotlin.test.assertNull
import kotlin.test.assertTrue

class EestiIsikukoodTest {
    /** Every worked example in spec/index.md, with its documented result (null when valid). */
    private val worked: List<Pair<String, ErrorKind?>> = listOf(
            "37605030299" to null,
            "37605030298" to ErrorKind.CHECKSUM,
            "07605030299" to ErrorKind.STRUCTURE,
            "97605030299" to ErrorKind.STRUCTURE,
            "37613030299" to ErrorKind.DATE,
            "3760503029" to ErrorKind.LENGTH,
            "3760503029x" to ErrorKind.CHARACTERS,
            "50002290013" to null,
            "37605030064" to null,
            "30001010060" to null,
            "10002290013" to ErrorKind.DATE,
            "37605030290" to ErrorKind.CHECKSUM,
            "\u00a77605030299" to ErrorKind.CHARACTERS,
    )

    /** Asserts the result of validate for one value; a null expected kind means valid. */
    private fun expect(value: String, expected: ErrorKind?) {
        assertEquals(expected, validate(value), value)
    }

    @Test
    fun exampleIsValidAndEveryConstructorAgrees() {
        expect("37605030299", null)
        assertTrue(isValid("37605030299"))
        val id = parse("37605030299")
        assertEquals(compact("37605030299"), id.value)
        assertEquals("37605030299", id.value)
        assertEquals(id.value, id.toString())
        assertEquals(id, parseOrNull("37605030299"))
        assertEquals(id.hashCode(), assertNotNull(parseOrNull("37605030299")).hashCode())
        assertEquals(0, id.compareTo(parse("37605030299")))
    }

    @Test
    fun workedExamples() {
        for ((value, expected) in worked) {
            expect(value, expected)
            assertEquals(expected == null, isValid(value), value)
            if (expected == null) {
                assertEquals(compact(value), parse(value).value, value)
            } else {
                val thrown = assertFailsWith<IdentifierException>(value) { parse(value) }
                assertEquals(expected, thrown.kind, value)
                assertNull(parseOrNull(value), value)
            }
        }
    }

    @Test
    fun compactIsIdempotent() {
        for ((value, expected) in worked) {
            val once = compact(value)
            assertEquals(once, compact(once), value)
            expect(once, expected)
        }
    }

    @Test
    fun validationIsTotal() {
        val chars = "37605030299".codePoints().toArray().map { String(Character.toChars(it)) }
        for (i in chars.indices) {
            for (replacement in listOf("\u00e9", "\u20ac", "\ud835\udfd8", "\u0000", "a", "Z", "-", " ")) {
                val value = chars.toMutableList().also { it[i] = replacement }.joinToString("")
                validate(value)
                compact(value)
            }
        }
        for (i in 0 until chars.size - 1) {
            for (replacement in listOf("\u00e9", "\u00df", "\u00d1", "\ud835\udfd8")) {
                val value = chars.subList(0, i).joinToString("") + replacement +
                    chars.subList(i + 2, chars.size).joinToString("")
                validate(value)
            }
        }
        for (n in 0 until 40) {
            for (c in listOf("0", "9", "A", "\u00e9", "\u20ac", "\u00a7")) {
                validate(c.repeat(n))
            }
        }
    }

    @Test
    fun errorsNameTheRuleAndNeverEchoTheInput() {
        expect("\u00a77605030299", ErrorKind.CHARACTERS)
        val thrown = assertFailsWith<IdentifierException> { parse("\u00a77605030299") }
        assertEquals(ErrorKind.CHARACTERS, thrown.kind)
        assertEquals(ErrorKind.CHARACTERS.description, thrown.message)
        assertFalse(assertNotNull(thrown.message).contains("\u00a7"))
        assertEquals("the check digit or check letter does not match", ErrorKind.CHECKSUM.description)
        assertEquals(
            listOf(ErrorKind.CHARACTERS, ErrorKind.LENGTH, ErrorKind.CHECKSUM, ErrorKind.DATE, ErrorKind.STRUCTURE),
            ErrorKind.entries.toList(),
        )
    }

    // Scheme-specific cases, ported from the Rust crate's tests.

    @Test
    fun checksTwoPassModulus11AndCentury() {
        expect("50002290013", null)
        expect("37605030064", null)
        expect("30001010060", null)
        expect("97605030299", ErrorKind.STRUCTURE)
        expect("10002290013", ErrorKind.DATE)
        expect("37605030290", ErrorKind.CHECKSUM)
    }
}
