import datetime as dt

import lietuvos_sventes as s


def test_all():
    assert str(s.easter(2027)) == "2027-03-28" and str(s.easter(2038)) == "2038-04-25"
    assert [str(d) for d, _ in s.holidays(2027)] == ["2027-01-01", "2027-02-16", "2027-03-11", "2027-03-28", "2027-03-29", "2027-05-01", "2027-05-02", "2027-06-06", "2027-06-24", "2027-07-06", "2027-08-15", "2027-11-01", "2027-11-02", "2027-12-24", "2027-12-25", "2027-12-26"]
    assert str(s.date_of("04-SAL", 2027)) == "2027-04-24"
    assert not s.is_working_day(dt.date(2027, 3, 29))
    assert s.working_days(dt.date(2027, 1, 1), dt.date(2027, 12, 31)) == 252
    assert str(s.next_holiday(dt.date(2027, 12, 27))[0]) == "2028-01-01"
    assert len(s.DAYS) == 124
