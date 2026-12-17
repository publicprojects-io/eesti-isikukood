// The README's code examples, run as tests so that the README cannot drift from the code.
// Generated from the same snippets as the README.
package io.publicprojects.eesti_isikukood;

import static org.junit.jupiter.api.Assertions.*;

import java.util.List;
import java.util.Optional;
import org.junit.jupiter.api.Test;

class EestiIsikukoodReadmeTest {
    /** README: 1. Validate what the user typed */
    @Test
    void tutorial1() {
        String typed = "37605030299";
        if (EestiIsikukood.validate(typed).isEmpty()) {
            // Accept the value.
        }
        assertTrue(EestiIsikukood.isValid(typed));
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

        Optional<ErrorKind> error = EestiIsikukood.validate("\u00a77605030299");
        assertEquals("This number contains characters that are not allowed.", error.map(message).orElse(""));
    }

    /** README: 3. Keep the validated value */
    @Test
    void tutorial3() {
        EestiIsikukood id = EestiIsikukood.parse("37605030299");
        assertEquals("37605030299", id.value());
        assertEquals("stored 11 characters", "stored " + id.value().length() + " characters");
    }

    /** README: 4. Normalize before storing */
    @Test
    void tutorial4() {
        assertEquals("37605030299", EestiIsikukood.compact("37605030299"));
    }

    /** README: 5. Check many values at once */
    @Test
    void tutorial5() {
        List<String> inputs = List.of("37605030299", "\u00a77605030299", "");
        List<String> accepted = inputs.stream().filter(EestiIsikukood::isValid).toList();
        assertEquals(List.of("37605030299"), accepted);

        long problems = inputs.stream().map(EestiIsikukood::validate).filter(Optional::isPresent).count();
        assertEquals(2, problems);
    }

    /** README: 6. Catch an invalid value */
    @Test
    void tutorial6() {
        IdentifierException thrown = assertThrows(IdentifierException.class, () -> EestiIsikukood.parse("\u00a77605030299"));
        assertEquals(ErrorKind.CHARACTERS, thrown.kind());
        assertTrue(EestiIsikukood.tryParse("\u00a77605030299").isEmpty());
    }
}
