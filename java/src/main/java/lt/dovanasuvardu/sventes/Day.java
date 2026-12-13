package lt.dovanasuvardu.sventes;

/** One holiday or memorial day of the list. */
public final class Day {
    /** Stable identifier, e.g. {@code motinos-diena}. */
    public final String id;
    /** {@code svente} (public holiday), {@code atmintina} (memorial day) or {@code tradicine} (traditional feast). */
    public final String type;
    /** True for public holidays (days off). */
    public final boolean dayOff;
    /** {@code MM-DD}, {@code E+N} / {@code E-N} (days from Easter) or {@code MM-XXn} (n-th weekday, {@code L} – last). */
    public final String rule;
    /** Lithuanian name. */
    public final String name;
    /** English name (public holidays and feasts), empty for memorial days. */
    public final String nameEn;
    /** The legal act that sets the day. */
    public final String legalAct;

    Day(String id, String type, boolean dayOff, String rule, String name, String nameEn, String legalAct) {
        this.id = id;
        this.type = type;
        this.dayOff = dayOff;
        this.rule = rule;
        this.name = name;
        this.nameEn = nameEn;
        this.legalAct = legalAct;
    }

    @Override
    public String toString() {
        return name;
    }
}
