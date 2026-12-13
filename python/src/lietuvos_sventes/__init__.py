"""Lithuanian public holidays (švenčių / nedarbo dienos), memorial days (atmintinos dienos)
and traditional moveable feasts, with their dates for any year.

The list with the dates for the coming years: https://dovanasuvardu.lt/lietuvos-sventes/
Data (CC BY-SA 4.0): https://dovanasuvardu.lt/duomenys/lietuvos-sventes.csv

    >>> import datetime, lietuvos_sventes as s
    >>> [str(d) for d, _ in s.holidays(2027)][:2]
    ['2027-01-01', '2027-02-16']
    >>> s.is_working_day(datetime.date(2027, 3, 29))  # Easter Monday
    False
"""
import datetime as _dt
import json as _json
from importlib.resources import files as _files

__version__ = "1.0.0"
__all__ = ["DAYS", "easter", "date_of", "days", "holidays", "on", "is_holiday", "is_working_day", "working_days", "next_holiday"]

DAYS = _json.loads(_files(__name__).joinpath("lietuvos-sventes.json").read_text(encoding="utf-8"))["dienos"]
_WD = ["MO", "TU", "WE", "TH", "FR", "SA", "SU"]


def easter(year):
    """Western (Gregorian) Easter Sunday."""
    a, b, c = year % 19, year // 100, year % 100
    d, e = b // 4, b % 4
    f = (b + 8) // 25
    g = (b - f + 1) // 3
    h = (19 * a + b - d - g + 15) % 30
    i, k = c // 4, c % 4
    l_ = (32 + 2 * e + 2 * i - h - k) % 7
    m = (a + 11 * h + 22 * l_) // 451
    n = h + l_ - 7 * m + 114
    return _dt.date(year, n // 31, n % 31 + 1)


def date_of(rule, year):
    """The date of a rule (MM-DD, E+N / E-N or MM-XXn) in a year."""
    if rule[0] == "E":
        return easter(year) + _dt.timedelta(days=int(rule[1:]))
    m = int(rule[:2])
    if len(rule) == 5:
        return _dt.date(year, m, int(rule[3:]))
    wd = _WD.index(rule[3:5])
    if rule[5] == "L":
        last = _dt.date(year + (m == 12), m % 12 + 1, 1) - _dt.timedelta(days=1)
        return last - _dt.timedelta(days=(last.weekday() - wd) % 7)
    first = _dt.date(year, m, 1)
    return first + _dt.timedelta(days=(wd - first.weekday()) % 7 + 7 * (int(rule[5]) - 1))


def days(year):
    """Every day of the list with its date in a year: a sorted list of (date, day) pairs."""
    return sorted(((date_of(x["taisykle"], year), x) for x in DAYS), key=lambda p: p[0])


def holidays(year):
    """The public holidays (days off) of a year: a sorted list of (date, day) pairs."""
    return [p for p in days(year) if p[1]["nedarbo_diena"]]


def on(date):
    """The days (holidays, memorial days, feasts) that fall on a date."""
    return [x for d, x in days(date.year) if d == date]


def is_holiday(date):
    """Whether a date is a public holiday in Lithuania."""
    return any(x["nedarbo_diena"] for x in on(date))


def is_working_day(date):
    """Whether a date is a working day: Monday to Friday and not a public holiday."""
    return date.weekday() < 5 and not is_holiday(date)


def working_days(start, end):
    """The number of working days from start to end, both included."""
    return sum(1 for i in range((end - start).days + 1) if is_working_day(start + _dt.timedelta(days=i)))


def next_holiday(date):
    """The first public holiday on or after a date: a (date, day) pair."""
    y = date.year
    while True:
        for p in holidays(y):
            if p[0] >= date:
                return p
        y += 1
