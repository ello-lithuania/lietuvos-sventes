# lietuvos-sventes – Lithuanian public holidays for Rust

Lithuanian public holidays (nedarbo dienos), memorial days (atmintinos dienos) and moveable feasts with their dates for any year; working day checks. Data embedded.

The list itself – all public holidays with the dates for the coming years, the 101 memorial days by month and
the moveable feasts – is published at **[dovanasuvardu.lt/lietuvos-sventes](https://dovanasuvardu.lt/lietuvos-sventes/)**.
The same data as CSV and JSON: [lietuvos-sventes.csv](https://dovanasuvardu.lt/duomenys/lietuvos-sventes.csv),
[lietuvos-sventes.json](https://dovanasuvardu.lt/duomenys/lietuvos-sventes.json) and all dates for 2020–2040 in
[lietuvos-sventes-datos.csv](https://dovanasuvardu.lt/duomenys/lietuvos-sventes-datos.csv).

## Install

```toml
[dependencies]
lietuvos-sventes = "1"
```

## Example

```rust
use lietuvos_sventes::{holidays, is_working_day, next_holiday, Date};

for (date, day) in holidays(2027) {
    println!("{date} {} ({})", day.name, day.name_en);
}
let d = Date::new(2027, 3, 29).unwrap();
assert!(!is_working_day(d)); // Easter Monday
println!("{:?}", next_holiday(d));
```

## Rules

Each day has a rule: `MM-DD` is a fixed date, `E+N` / `E-N` is N days after / before Western Easter, and
`MM-XXn` is the n-th weekday of a month (`XX` = `MO`…`SU`, `n` = 1–4 or `L` for the last one): `05-SU1` is
Mother's Day, the first Sunday of May. A day falling on a weekend is not moved to Monday in Lithuania.

Libraries for other languages (Go, Rust, Java, D, Prolog, Haxe, Clojure, Python, Chef): https://github.com/ello-lithuania/lietuvos-sventes

## Licence

Code: MIT. Data: CC BY-SA 4.0 – please credit [dovanasuvardu.lt](https://dovanasuvardu.lt/lietuvos-sventes/).
