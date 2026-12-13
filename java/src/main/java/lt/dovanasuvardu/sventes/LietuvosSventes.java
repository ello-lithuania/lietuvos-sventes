package lt.dovanasuvardu.sventes;

import java.time.DayOfWeek;
import java.time.LocalDate;
import java.time.temporal.TemporalAdjusters;
import java.util.ArrayList;
import java.util.Arrays;
import java.util.Collections;
import java.util.Comparator;
import java.util.List;

/**
 * Lithuanian public holidays (švenčių / nedarbo dienos), memorial days (atmintinos dienos) and
 * traditional moveable feasts, with their dates for any year.
 *
 * <p>The list with the dates for the coming years is published (in Lithuanian) at
 * <a href="https://dovanasuvardu.lt/lietuvos-sventes/">dovanasuvardu.lt/lietuvos-sventes</a>; the same data as CSV and JSON (CC BY-SA 4.0):
 * <a href="https://dovanasuvardu.lt/duomenys/lietuvos-sventes.csv">lietuvos-sventes.csv</a>,
 * <a href="https://dovanasuvardu.lt/duomenys/lietuvos-sventes.json">lietuvos-sventes.json</a>.
 * Public holidays follow Article 123 of the Labour Code, memorial days the Law on Memorable Days
 * (in force on 2026-12-13).
 *
 * <pre>{@code
 * for (Occurrence o : LietuvosSventes.holidays(2027)) System.out.println(o);
 * LietuvosSventes.isWorkingDay(LocalDate.of(2027, 3, 29)); // false: Easter Monday
 * }</pre>
 */
public final class LietuvosSventes {
    private LietuvosSventes() {
    }

    private static final List<String> WEEKDAYS = Arrays.asList("MO", "TU", "WE", "TH", "FR", "SA", "SU");

    /** @return every day of the list in the order of the data file */
    public static List<Day> all() {
        return Collections.unmodifiableList(Arrays.asList(Data.DAYS));
    }

    /**
     * @param year the year
     * @return Western (Gregorian) Easter Sunday
     */
    public static LocalDate easter(int year) {
        int a = year % 19, b = year / 100, c = year % 100;
        int d = b / 4, e = b % 4, f = (b + 8) / 25, g = (b - f + 1) / 3;
        int h = (19 * a + b - d - g + 15) % 30;
        int i = c / 4, k = c % 4;
        int l = (32 + 2 * e + 2 * i - h - k) % 7;
        int m = (a + 11 * h + 22 * l) / 451;
        int n = h + l - 7 * m + 114;
        return LocalDate.of(year, n / 31, n % 31 + 1);
    }

    /**
     * @param rule {@code MM-DD}, {@code E+N} / {@code E-N} or {@code MM-XXn}
     * @param year the year
     * @return the date of the rule in the year
     * @throws IllegalArgumentException for an invalid rule
     */
    public static LocalDate dateOf(String rule, int year) {
        try {
            if (rule.startsWith("E")) {
                return easter(year).plusDays(Integer.parseInt(rule.substring(1)));
            }
            int month = Integer.parseInt(rule.substring(0, 2));
            if (rule.length() == 5) {
                return LocalDate.of(year, month, Integer.parseInt(rule.substring(3)));
            }
            int wd = WEEKDAYS.indexOf(rule.substring(3, 5));
            if (rule.length() != 6 || rule.charAt(2) != '-' || wd < 0) {
                throw new IllegalArgumentException("invalid rule " + rule);
            }
            DayOfWeek dow = DayOfWeek.of(wd + 1);
            LocalDate first = LocalDate.of(year, month, 1);
            char n = rule.charAt(5);
            if (n == 'L') {
                return first.with(TemporalAdjusters.lastInMonth(dow));
            }
            if (n < '1' || n > '4') {
                throw new IllegalArgumentException("invalid rule " + rule);
            }
            return first.with(TemporalAdjusters.firstInMonth(dow)).plusWeeks(n - '1');
        } catch (RuntimeException ex) {
            throw new IllegalArgumentException("invalid rule " + rule, ex);
        }
    }

    /**
     * @param year the year
     * @return every day of the list with its date in the year, sorted by date
     */
    public static List<Occurrence> days(int year) {
        List<Occurrence> r = new ArrayList<>();
        for (Day d : Data.DAYS) {
            r.add(new Occurrence(dateOf(d.rule, year), d));
        }
        r.sort(Comparator.comparing(o -> o.date));
        return r;
    }

    /**
     * @param year the year
     * @return the public holidays (days off) of the year, sorted by date
     */
    public static List<Occurrence> holidays(int year) {
        List<Occurrence> r = new ArrayList<>();
        for (Occurrence o : days(year)) {
            if (o.day.dayOff) {
                r.add(o);
            }
        }
        return r;
    }

    /**
     * @param date the date
     * @return the days (holidays, memorial days, feasts) that fall on the date
     */
    public static List<Day> on(LocalDate date) {
        List<Day> r = new ArrayList<>();
        for (Occurrence o : days(date.getYear())) {
            if (o.date.equals(date)) {
                r.add(o.day);
            }
        }
        return r;
    }

    /**
     * @param date the date
     * @return whether the date is a public holiday in Lithuania
     */
    public static boolean isHoliday(LocalDate date) {
        for (Day d : on(date)) {
            if (d.dayOff) {
                return true;
            }
        }
        return false;
    }

    /**
     * @param date the date
     * @return whether the date is a working day: Monday to Friday and not a public holiday
     */
    public static boolean isWorkingDay(LocalDate date) {
        DayOfWeek w = date.getDayOfWeek();
        return w != DayOfWeek.SATURDAY && w != DayOfWeek.SUNDAY && !isHoliday(date);
    }

    /**
     * @param from the first date
     * @param to the last date (included)
     * @return the number of working days from {@code from} to {@code to}
     */
    public static int workingDays(LocalDate from, LocalDate to) {
        int n = 0;
        for (LocalDate d = from; !d.isAfter(to); d = d.plusDays(1)) {
            if (isWorkingDay(d)) {
                n++;
            }
        }
        return n;
    }

    /**
     * @param date the date
     * @return the first public holiday on or after the date
     */
    public static Occurrence nextHoliday(LocalDate date) {
        for (int y = date.getYear(); ; y++) {
            for (Occurrence o : holidays(y)) {
                if (!o.date.isBefore(date)) {
                    return o;
                }
            }
        }
    }

    /**
     * Prints the public holidays of a year (the current one by default).
     *
     * @param args optional year
     */
    public static void main(String[] args) {
        int year = args.length > 0 ? Integer.parseInt(args[0]) : LocalDate.now().getYear();
        for (Occurrence o : holidays(year)) {
            System.out.println(o);
        }
    }
}
