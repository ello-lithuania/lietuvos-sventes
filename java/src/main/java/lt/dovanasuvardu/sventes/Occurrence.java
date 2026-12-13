package lt.dovanasuvardu.sventes;

import java.time.LocalDate;

/** A day of the list with its date in a given year. */
public final class Occurrence {
    /** The date. */
    public final LocalDate date;
    /** The day. */
    public final Day day;

    Occurrence(LocalDate date, Day day) {
        this.date = date;
        this.day = day;
    }

    @Override
    public String toString() {
        return date + " " + day.name;
    }
}
