# Lietuvos šventės – Lithuanian public holidays and memorial days

Lithuanian public holidays (nedarbo dienos), memorial days (atmintinos dienos) and moveable feasts with their dates for any year; working day checks. Data embedded.

* **16 public holidays** (švenčių / nedarbo dienos) from Article 123 of the Labour Code,
* **101 memorial days** (atmintinos dienos) from the Law on Memorable Days,
* **7 traditional moveable feasts** (Užgavėnės, Sekminės and others) computed from Easter.

The human-readable list with the dates for the coming years is published at
**[dovanasuvardu.lt/lietuvos-sventes](https://dovanasuvardu.lt/lietuvos-sventes/)** (in Lithuanian). A printable year calendar with long weekends:
[dovanasuvardu.lt/kalendorius-2027](https://dovanasuvardu.lt/kalendorius-2027/).

## Data

| File | Contents |
|---|---|
| [data/lietuvos-sventes.json](data/lietuvos-sventes.json) | 124 days: id, type, day off, rule, Lithuanian and English name, legal act |
| [data/lietuvos-sventes.csv](data/lietuvos-sventes.csv) | the same as CSV (UTF-8) |
| [lietuvos-sventes-datos.csv](https://dovanasuvardu.lt/duomenys/lietuvos-sventes-datos.csv) | every date for 2020–2040 (on dovanasuvardu.lt) |

Each day has a rule: `MM-DD` is a fixed date, `E+N` / `E-N` is N days after / before Western Easter, and
`MM-XXn` is the n-th weekday of a month (`XX` = `MO`…`SU`, `n` = 1–4 or `L` for the last one) – for example
`05-SU1` is Mother's Day (the first Sunday of May) and `04-SAL` the last Saturday of April.

## Public holidays in 2027

| Date | | Lithuanian | English |
|---|---|---|---|
| 2027-01-01 | Fri | Naujųjų metų diena | New Year's Day |
| 2027-02-16 | Tue | Lietuvos valstybės atkūrimo diena | Day of Restoration of the State of Lithuania |
| 2027-03-11 | Thu | Lietuvos nepriklausomybės atkūrimo diena | Day of Restoration of Independence of Lithuania |
| 2027-03-28 | Sun | Velykos (pirmoji diena) | Easter Sunday |
| 2027-03-29 | Mon | Antroji Velykų diena | Easter Monday |
| 2027-05-01 | Sat | Tarptautinė darbo diena | International Workers' Day |
| 2027-05-02 | Sun | Motinos diena | Mother's Day |
| 2027-06-06 | Sun | Tėvo diena | Father's Day |
| 2027-06-24 | Thu | Rasos ir Joninių diena | St. John's Day (Midsummer) |
| 2027-07-06 | Tue | Valstybės (Lietuvos karaliaus Mindaugo karūnavimo) ir Tautiškos giesmės diena | Statehood Day (Coronation of King Mindaugas) |
| 2027-08-15 | Sun | Žolinė (Švč. Mergelės Marijos ėmimo į dangų diena) | Assumption Day |
| 2027-11-01 | Mon | Visų Šventųjų diena | All Saints' Day |
| 2027-11-02 | Tue | Mirusiųjų atminimo (Vėlinių) diena | All Souls' Day |
| 2027-12-24 | Fri | Kūčių diena | Christmas Eve |
| 2027-12-25 | Sat | Kalėdos (pirmoji diena) | Christmas Day |
| 2027-12-26 | Sun | Antroji Kalėdų diena | Second Day of Christmas |

In 2027 there are 252 working days in Lithuania. A holiday falling on a weekend is not moved to Monday;
the working day before a public holiday is one hour shorter (Labour Code, Article 112(5)).

## Libraries

All libraries embed the same data and offer the same functions: the list of days, `holidays(year)`,
`is_holiday(date)`, `is_working_day(date)`, `working_days(from, to)`, `next_holiday(date)` and `easter(year)`.

| Language | Package | Directory |
|---|---|---|
| Go | [`github.com/ello-lithuania/lietuvos-sventes/go`](https://pkg.go.dev/github.com/ello-lithuania/lietuvos-sventes/go) | [go/](go/) |
| Rust | [`lietuvos-sventes`](https://crates.io/crates/lietuvos-sventes) | [rust/](rust/) |
| Java | `io.github.ello-lithuania:lietuvos-sventes` (Maven Central) | [java/](java/) |
| D | [`lietuvos-sventes`](https://code.dlang.org/packages/lietuvos-sventes) (dub) | [d/](d/) |
| Prolog | `lietuvos_sventes` (SWI-Prolog pack) | [prolog/](prolog/) |
| Haxe | [`lietuvos-sventes`](https://lib.haxe.org/p/lietuvos-sventes/) (haxelib) | [haxe/](haxe/) |
| Clojure | `net.clojars.ellolt/lietuvos-sventes` (Clojars) | [clojure/](clojure/) |
| Python | [`lietuvos-sventes`](https://anaconda.org/ellolt/lietuvos-sventes) (conda, channel ellolt) | [python/](python/) |
| Chef | `lietuvos_sventes` cookbook (Chef Supermarket) | [chef/](chef/lietuvos_sventes/) |

```go
for _, h := range sventes.Holidays(2027) {
    fmt.Println(h.Date.Format("2006-01-02"), h.Name)
}
sventes.IsWorkingDay(time.Date(2027, 3, 29, 0, 0, 0, 0, time.UTC)) // false – Easter Monday
```

## Sources and updates

The list follows the laws in force on 2026-12-13 and is applied to every year. When the Seimas changes the
list of holidays or memorial days, the data and the libraries get a new version; corrections are welcome as issues.

## Licence

Code: MIT ([LICENSE](LICENSE)). Data: CC BY-SA 4.0 ([DATA_LICENSE](DATA_LICENSE)) – please credit
[dovanasuvardu.lt – Lietuvos šventės ir atmintinos dienos](https://dovanasuvardu.lt/lietuvos-sventes/).

---

**Lietuviškai.** Visos Lietuvos švenčių (nedarbo) dienos, 101 atmintina diena ir kilnojamos šventės su datomis
bet kuriems metams. Sąrašas su artimiausių metų datomis – [dovanasuvardu.lt/lietuvos-sventes](https://dovanasuvardu.lt/lietuvos-sventes/),
vardadieniai – [dovanasuvardu.lt/vardadieniai](https://dovanasuvardu.lt/vardadieniai/).
