//! Lithuanian public holidays (švenčių / nedarbo dienos), memorial days (atmintinos dienos)
//! and traditional moveable feasts, with their dates for any year.
//!
//! The list with the dates for the coming years is published (in Lithuanian) at
//! <https://dovanasuvardu.lt/lietuvos-sventes/>; the same data as CSV and JSON (CC BY-SA 4.0):
//! <https://dovanasuvardu.lt/duomenys/lietuvos-sventes.csv>, <https://dovanasuvardu.lt/duomenys/lietuvos-sventes.json>.
//! A year calendar with long weekends: <https://dovanasuvardu.lt/kalendorius-2027/>.
//!
//! Public holidays follow Article 123 of the Labour Code, memorial days the Law on Memorable Days
//! (in force on 2026-12-13).
//!
//! ```
//! use lietuvos_sventes::{holidays, is_working_day, Date};
//!
//! for (date, day) in holidays(2027) {
//!     println!("{date} {}", day.name);
//! }
//! assert!(!is_working_day(Date::new(2027, 3, 29).unwrap())); // Easter Monday
//! ```
#![forbid(unsafe_code)]

use std::fmt;

mod data;
pub use data::DAYS;

/// The kind of a day.
#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash)]
pub enum Kind {
    /// Švenčių (nedarbo) diena – a public holiday, a day off.
    PublicHoliday,
    /// Atmintina diena – a memorial day, a working day.
    MemorialDay,
    /// A traditional feast, mostly moveable (Užgavėnės, Sekminės and others).
    Traditional,
}

/// One holiday or memorial day of the list.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub struct Day {
    pub id: &'static str,
    pub kind: Kind,
    pub day_off: bool,
    /// `MM-DD`, `E+N` / `E-N` (days from Easter) or `MM-XXn` (n-th weekday, `L` – last).
    pub rule: &'static str,
    /// Lithuanian name.
    pub name: &'static str,
    /// English name (public holidays and feasts), empty for memorial days.
    pub name_en: &'static str,
    pub legal_act: &'static str,
}

/// A calendar date (proleptic Gregorian).
#[derive(Debug, Clone, Copy, PartialEq, Eq, PartialOrd, Ord, Hash)]
pub struct Date {
    pub year: i32,
    pub month: u32,
    pub day: u32,
}

fn is_leap(y: i32) -> bool {
    (y % 4 == 0 && y % 100 != 0) || y % 400 == 0
}

fn days_in_month(y: i32, m: u32) -> u32 {
    match m {
        2 if is_leap(y) => 29,
        2 => 28,
        4 | 6 | 9 | 11 => 30,
        _ => 31,
    }
}

impl Date {
    /// A valid date, or `None`.
    pub fn new(year: i32, month: u32, day: u32) -> Option<Date> {
        if (1..=12).contains(&month) && day >= 1 && day <= days_in_month(year, month) {
            Some(Date { year, month, day })
        } else {
            None
        }
    }

    fn to_days(self) -> i64 {
        let y = self.year as i64 - if self.month <= 2 { 1 } else { 0 };
        let era = y.div_euclid(400);
        let yoe = y - era * 400;
        let m = self.month as i64;
        let doy = (153 * (if m > 2 { m - 3 } else { m + 9 }) + 2) / 5 + self.day as i64 - 1;
        let doe = yoe * 365 + yoe / 4 - yoe / 100 + doy;
        era * 146097 + doe - 719468
    }

    fn from_days(z: i64) -> Date {
        let z = z + 719468;
        let era = z.div_euclid(146097);
        let doe = z - era * 146097;
        let yoe = (doe - doe / 1460 + doe / 36524 - doe / 146096) / 365;
        let doy = doe - (365 * yoe + yoe / 4 - yoe / 100);
        let mp = (5 * doy + 2) / 153;
        let day = (doy - (153 * mp + 2) / 5 + 1) as u32;
        let month = if mp < 10 { mp + 3 } else { mp - 9 } as u32;
        let year = (yoe + era * 400) as i32 + if month <= 2 { 1 } else { 0 };
        Date { year, month, day }
    }

    /// Day of the week, 1 = Monday … 7 = Sunday.
    pub fn weekday(self) -> u32 {
        ((self.to_days() + 3).rem_euclid(7) + 1) as u32
    }

    /// The date `n` days later (or earlier for a negative `n`).
    pub fn add_days(self, n: i64) -> Date {
        Date::from_days(self.to_days() + n)
    }
}

impl fmt::Display for Date {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        write!(f, "{:04}-{:02}-{:02}", self.year, self.month, self.day)
    }
}

/// Western (Gregorian) Easter Sunday.
pub fn easter(year: i32) -> Date {
    let (a, b, c) = (year % 19, year / 100, year % 100);
    let (d, e) = (b / 4, b % 4);
    let f = (b + 8) / 25;
    let g = (b - f + 1) / 3;
    let h = (19 * a + b - d - g + 15) % 30;
    let (i, k) = (c / 4, c % 4);
    let l = (32 + 2 * e + 2 * i - h - k) % 7;
    let m = (a + 11 * h + 22 * l) / 451;
    let n = h + l - 7 * m + 114;
    Date { year, month: (n / 31) as u32, day: (n % 31 + 1) as u32 }
}

/// The date of a rule (`MM-DD`, `E+N` / `E-N` or `MM-XXn`) in the given year.
pub fn date_of(rule: &str, year: i32) -> Option<Date> {
    if let Some(off) = rule.strip_prefix('E') {
        let n: i64 = off.parse().ok()?;
        return Some(easter(year).add_days(n));
    }
    let b = rule.as_bytes();
    if b.len() < 5 || b[2] != b'-' || !rule.is_ascii() {
        return None;
    }
    let month: u32 = rule[..2].parse().ok()?;
    if b.len() == 5 {
        return Date::new(year, month, rule[3..].parse().ok()?);
    }
    if b.len() != 6 {
        return None;
    }
    let wd = match &rule[3..5] {
        "MO" => 1,
        "TU" => 2,
        "WE" => 3,
        "TH" => 4,
        "FR" => 5,
        "SA" => 6,
        "SU" => 7,
        _ => return None,
    };
    if b[5] == b'L' {
        let last = Date::new(year, month, days_in_month(year, month))?;
        return Some(last.add_days(-(((last.weekday() + 7 - wd) % 7) as i64)));
    }
    let n = (b[5] as char).to_digit(10)?;
    if !(1..=4).contains(&n) {
        return None;
    }
    let first = Date::new(year, month, 1)?;
    Some(first.add_days(((wd + 7 - first.weekday()) % 7 + 7 * (n - 1)) as i64))
}

/// Every day of the list with its date in the given year, sorted by date.
pub fn days(year: i32) -> Vec<(Date, &'static Day)> {
    let mut r: Vec<_> = DAYS.iter().filter_map(|d| date_of(d.rule, year).map(|t| (t, d))).collect();
    r.sort_by_key(|p| p.0);
    r
}

/// The public holidays (days off) of the given year, sorted by date.
pub fn holidays(year: i32) -> Vec<(Date, &'static Day)> {
    days(year).into_iter().filter(|p| p.1.day_off).collect()
}

/// The days (holidays, memorial days, feasts) that fall on a date.
pub fn on(date: Date) -> Vec<&'static Day> {
    days(date.year).into_iter().filter(|p| p.0 == date).map(|p| p.1).collect()
}

/// Whether a date is a public holiday in Lithuania.
pub fn is_holiday(date: Date) -> bool {
    on(date).iter().any(|d| d.day_off)
}

/// Whether a date is a working day: Monday to Friday and not a public holiday.
pub fn is_working_day(date: Date) -> bool {
    date.weekday() <= 5 && !is_holiday(date)
}

/// The number of working days from `from` to `to`, both included.
pub fn working_days(from: Date, to: Date) -> u32 {
    let mut n = 0;
    let mut d = from;
    while d <= to {
        if is_working_day(d) {
            n += 1;
        }
        d = d.add_days(1);
    }
    n
}

/// The first public holiday on or after a date.
pub fn next_holiday(date: Date) -> (Date, &'static Day) {
    (date.year..)
        .flat_map(holidays)
        .find(|p| p.0 >= date)
        .expect("every year has public holidays")
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn easter_dates() {
        assert_eq!(easter(2000).to_string(), "2000-04-23");
        assert_eq!(easter(2019).to_string(), "2019-04-21");
        assert_eq!(easter(2024).to_string(), "2024-03-31");
        assert_eq!(easter(2025).to_string(), "2025-04-20");
        assert_eq!(easter(2026).to_string(), "2026-04-05");
        assert_eq!(easter(2027).to_string(), "2027-03-28");
        assert_eq!(easter(2028).to_string(), "2028-04-16");
        assert_eq!(easter(2038).to_string(), "2038-04-25");
        assert_eq!(easter(2049).to_string(), "2049-04-18");
    }

    #[test]
    fn holidays_2027() {
        let want = ["2027-01-01", "2027-02-16", "2027-03-11", "2027-03-28", "2027-03-29", "2027-05-01", "2027-05-02", "2027-06-06", "2027-06-24", "2027-07-06", "2027-08-15", "2027-11-01", "2027-11-02", "2027-12-24", "2027-12-25", "2027-12-26"];
        let got: Vec<String> = holidays(2027).iter().map(|p| p.0.to_string()).collect();
        assert_eq!(got, want);
    }

    #[test]
    fn rules_and_working_days() {
        assert_eq!(date_of("04-SAL", 2027).unwrap().to_string(), "2027-04-24");
        assert_eq!(date_of("05-FR3", 2027).unwrap().to_string(), "2027-05-21");
        assert_eq!(date_of("E-47", 2027).unwrap().to_string(), "2027-02-09");
        assert!(date_of("13-01", 2027).is_none());
        let d = |m, dd| Date::new(2027, m, dd).unwrap();
        assert!(!is_working_day(d(3, 29)) && is_working_day(d(3, 30)) && !is_working_day(d(3, 27)));
        assert_eq!(working_days(d(1, 1), d(12, 31)), 252);
        assert_eq!(next_holiday(d(12, 27)).0.to_string(), "2028-01-01");
        assert_eq!(Date::new(2024, 2, 29).unwrap().add_days(366).to_string(), "2025-03-01");
        assert_eq!(DAYS.len(), 124);
    }
}
