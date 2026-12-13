package sventes

import (
	"testing"
	"time"
)

func TestEaster(t *testing.T) {
	for y, want := range map[int]string{
		2000: "2000-04-23",
		2019: "2019-04-21",
		2024: "2024-03-31",
		2025: "2025-04-20",
		2026: "2026-04-05",
		2027: "2027-03-28",
		2028: "2028-04-16",
		2038: "2038-04-25",
		2049: "2049-04-18",
	} {
		if got := Easter(y).Format("2006-01-02"); got != want {
			t.Errorf("Easter(%d) = %s, want %s", y, got, want)
		}
	}
}

func TestHolidays2027(t *testing.T) {
	want := []string{"2027-01-01", "2027-02-16", "2027-03-11", "2027-03-28", "2027-03-29", "2027-05-01", "2027-05-02", "2027-06-06", "2027-06-24", "2027-07-06", "2027-08-15", "2027-11-01", "2027-11-02", "2027-12-24", "2027-12-25", "2027-12-26"}
	got := Holidays(2027)
	if len(got) != len(want) {
		t.Fatalf("%d holidays, want %d", len(got), len(want))
	}
	for i, o := range got {
		if o.Date.Format("2006-01-02") != want[i] {
			t.Errorf("holiday %d = %s, want %s", i, o.Date.Format("2006-01-02"), want[i])
		}
	}
}

func TestRules(t *testing.T) {
	for rule, want := range map[string]string{"04-SAL": "2027-04-24", "05-FR3": "2027-05-21", "09-SU1": "2027-09-05", "E-47": "2027-02-09"} {
		got, err := DateOf(rule, 2027)
		if err != nil || got.Format("2006-01-02") != want {
			t.Errorf("DateOf(%q) = %v %v, want %s", rule, got, err, want)
		}
	}
	if _, err := DateOf("13-01", 2027); err == nil {
		t.Error("invalid month accepted")
	}
}

func TestWorkingDays(t *testing.T) {
	d := func(m time.Month, day int) time.Time { return time.Date(2027, m, day, 12, 0, 0, 0, time.UTC) }
	if IsWorkingDay(d(3, 29)) || !IsWorkingDay(d(3, 30)) || IsWorkingDay(d(3, 27)) {
		t.Error("IsWorkingDay around Easter 2027")
	}
	if n := WorkingDays(d(1, 1), d(12, 31)); n != 252 {
		t.Errorf("working days in 2027 = %d, want 252", n)
	}
	if h := NextHoliday(d(12, 27)); h.Date.Format("2006-01-02") != "2028-01-01" {
		t.Errorf("NextHoliday = %s", h.Date)
	}
	if len(All()) != 124 {
		t.Errorf("All() = %d days", len(All()))
	}
}
