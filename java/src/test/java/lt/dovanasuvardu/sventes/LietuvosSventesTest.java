package lt.dovanasuvardu.sventes;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertThrows;
import static org.junit.jupiter.api.Assertions.assertTrue;

import java.time.LocalDate;
import java.util.ArrayList;
import java.util.Arrays;
import java.util.List;
import org.junit.jupiter.api.Test;

class LietuvosSventesTest {
    @Test
    void easter() {
        assertEquals("2000-04-23", LietuvosSventes.easter(2000).toString());
        assertEquals("2019-04-21", LietuvosSventes.easter(2019).toString());
        assertEquals("2024-03-31", LietuvosSventes.easter(2024).toString());
        assertEquals("2025-04-20", LietuvosSventes.easter(2025).toString());
        assertEquals("2026-04-05", LietuvosSventes.easter(2026).toString());
        assertEquals("2027-03-28", LietuvosSventes.easter(2027).toString());
        assertEquals("2028-04-16", LietuvosSventes.easter(2028).toString());
        assertEquals("2038-04-25", LietuvosSventes.easter(2038).toString());
        assertEquals("2049-04-18", LietuvosSventes.easter(2049).toString());
    }

    @Test
    void holidays2027() {
        List<String> got = new ArrayList<>();
        for (Occurrence o : LietuvosSventes.holidays(2027)) {
            got.add(o.date.toString());
        }
        assertEquals(Arrays.asList("2027-01-01", "2027-02-16", "2027-03-11", "2027-03-28", "2027-03-29", "2027-05-01", "2027-05-02", "2027-06-06", "2027-06-24", "2027-07-06", "2027-08-15", "2027-11-01", "2027-11-02", "2027-12-24", "2027-12-25", "2027-12-26"), got);
    }

    @Test
    void rulesAndWorkingDays() {
        assertEquals("2027-04-24", LietuvosSventes.dateOf("04-SAL", 2027).toString());
        assertEquals("2027-05-21", LietuvosSventes.dateOf("05-FR3", 2027).toString());
        assertEquals("2027-02-09", LietuvosSventes.dateOf("E-47", 2027).toString());
        assertThrows(IllegalArgumentException.class, () -> LietuvosSventes.dateOf("13-01", 2027));
        assertFalse(LietuvosSventes.isWorkingDay(LocalDate.of(2027, 3, 29)));
        assertTrue(LietuvosSventes.isWorkingDay(LocalDate.of(2027, 3, 30)));
        assertEquals(252, LietuvosSventes.workingDays(LocalDate.of(2027, 1, 1), LocalDate.of(2027, 12, 31)));
        assertEquals("2028-01-01", LietuvosSventes.nextHoliday(LocalDate.of(2027, 12, 27)).date.toString());
        assertEquals(124, LietuvosSventes.all().size());
    }
}
