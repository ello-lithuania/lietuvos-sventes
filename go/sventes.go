// Package sventes lists the public holidays (švenčių / nedarbo dienos), the memorial
// days (atmintinos dienos) and the traditional moveable feasts of Lithuania and
// computes their dates for any year: holidays of a year, whether a date is a
// working day, the number of working days in a period and the next holiday.
//
// The list with the dates for the coming years is published (in Lithuanian) at
// https://dovanasuvardu.lt/lietuvos-sventes/ and the year calendar with long weekends at
// https://dovanasuvardu.lt/kalendorius-2027/.
//
// The same data as CSV and JSON (CC BY-SA 4.0) is available at
// https://dovanasuvardu.lt/duomenys/lietuvos-sventes.csv and
// https://dovanasuvardu.lt/duomenys/lietuvos-sventes.json.
//
// Public holidays follow Article 123 of the Labour Code, memorial days the Law on
// Memorable Days (in force on 2026-12-13). Dates are returned as midnight UTC.
//
// Example:
//
//	for _, h := range sventes.Holidays(2027) {
//		fmt.Println(h.Date.Format("2006-01-02"), h.Name)
//	}
//	sventes.IsWorkingDay(time.Date(2027, 3, 29, 0, 0, 0, 0, time.UTC)) // false: Easter Monday
//	sventes.NextHoliday(time.Now())
package sventes

import (
	_ "embed"
	"encoding/json"
	"fmt"
	"sort"
	"strconv"
	"time"
)

//go:embed lietuvos-sventes.json
var raw []byte

// Day types.
const (
	PublicHoliday = "svente"    // švenčių (nedarbo) diena – a day off
	MemorialDay   = "atmintina" // atmintina diena – commemorated, but a working day
	Traditional   = "tradicine" // traditional feast, mostly moveable
)

// Day is one holiday or memorial day of the list.
type Day struct {
	ID       string `json:"id"`
	Type     string `json:"tipas"`         // PublicHoliday, MemorialDay or Traditional
	DayOff   bool   `json:"nedarbo_diena"` // true for public holidays
	Rule     string `json:"taisykle"`      // MM-DD, E+N / E-N or MM-XXn
	Name     string `json:"pavadinimas"`   // Lithuanian name
	NameEN   string `json:"pavadinimas_en"`
	LegalAct string `json:"teises_aktas"`
}

// Occurrence is a Day with its date in a given year.
type Occurrence struct {
	Date time.Time
	Day
}

var days []Day

func init() {
	var f struct {
		Days []Day `json:"dienos"`
	}
	if err := json.Unmarshal(raw, &f); err != nil {
		panic("sventes: " + err.Error())
	}
	days = f.Days
}

// All returns every day of the list in the order of the data file.
func All() []Day { return append([]Day(nil), days...) }

// Easter returns the date of Western (Gregorian) Easter Sunday.
func Easter(year int) time.Time {
	a, b, c := year%19, year/100, year%100
	d, e := b/4, b%4
	f := (b + 8) / 25
	g := (b - f + 1) / 3
	h := (19*a + b - d - g + 15) % 30
	i, k := c/4, c%4
	l := (32 + 2*e + 2*i - h - k) % 7
	m := (a + 11*h + 22*l) / 451
	n := h + l - 7*m + 114
	return time.Date(year, time.Month(n/31), n%31+1, 0, 0, 0, 0, time.UTC)
}

var weekdays = map[string]time.Weekday{"MO": time.Monday, "TU": time.Tuesday, "WE": time.Wednesday,
	"TH": time.Thursday, "FR": time.Friday, "SA": time.Saturday, "SU": time.Sunday}

// DateOf returns the date of a rule (MM-DD, E+N / E-N or MM-XXn) in the given year.
func DateOf(rule string, year int) (time.Time, error) {
	bad := fmt.Errorf("sventes: invalid rule %q", rule)
	if len(rule) > 1 && rule[0] == 'E' {
		n, err := strconv.Atoi(rule[1:])
		if err != nil {
			return time.Time{}, bad
		}
		return Easter(year).AddDate(0, 0, n), nil
	}
	if len(rule) < 5 || rule[2] != '-' {
		return time.Time{}, bad
	}
	month, err := strconv.Atoi(rule[:2])
	if err != nil || month < 1 || month > 12 {
		return time.Time{}, bad
	}
	if len(rule) == 5 {
		day, err := strconv.Atoi(rule[3:])
		if err != nil || day < 1 || day > 31 {
			return time.Time{}, bad
		}
		return time.Date(year, time.Month(month), day, 0, 0, 0, 0, time.UTC), nil
	}
	wd, ok := weekdays[rule[3:5]]
	if len(rule) != 6 || !ok {
		return time.Time{}, bad
	}
	if rule[5] == 'L' {
		last := time.Date(year, time.Month(month)+1, 0, 0, 0, 0, 0, time.UTC)
		return last.AddDate(0, 0, -((int(last.Weekday()) - int(wd) + 7) % 7)), nil
	}
	n := int(rule[5] - '0')
	if n < 1 || n > 4 {
		return time.Time{}, bad
	}
	first := time.Date(year, time.Month(month), 1, 0, 0, 0, 0, time.UTC)
	return first.AddDate(0, 0, (int(wd)-int(first.Weekday())+7)%7+7*(n-1)), nil
}

// Days returns every day of the list with its date in the given year, sorted by date.
func Days(year int) []Occurrence {
	r := make([]Occurrence, 0, len(days))
	for _, d := range days {
		t, err := DateOf(d.Rule, year)
		if err == nil {
			r = append(r, Occurrence{t, d})
		}
	}
	sort.SliceStable(r, func(i, j int) bool { return r[i].Date.Before(r[j].Date) })
	return r
}

// Holidays returns the public holidays (days off) of the given year, sorted by date.
func Holidays(year int) []Occurrence {
	var r []Occurrence
	for _, o := range Days(year) {
		if o.DayOff {
			r = append(r, o)
		}
	}
	return r
}

func dateOnly(t time.Time) time.Time {
	y, m, d := t.Date()
	return time.Date(y, m, d, 0, 0, 0, 0, time.UTC)
}

// On returns the days (holidays, memorial days, feasts) that fall on the date of t.
func On(t time.Time) []Day {
	t = dateOnly(t)
	var r []Day
	for _, o := range Days(t.Year()) {
		if o.Date.Equal(t) {
			r = append(r, o.Day)
		}
	}
	return r
}

// IsHoliday reports whether the date of t is a public holiday in Lithuania.
func IsHoliday(t time.Time) bool {
	for _, d := range On(t) {
		if d.DayOff {
			return true
		}
	}
	return false
}

// IsWorkingDay reports whether the date of t is a working day: Monday to Friday and not a public holiday.
func IsWorkingDay(t time.Time) bool {
	wd := t.Weekday()
	return wd != time.Saturday && wd != time.Sunday && !IsHoliday(t)
}

// WorkingDays returns the number of working days from the date of from to the date of to, both included.
func WorkingDays(from, to time.Time) int {
	n := 0
	for d, end := dateOnly(from), dateOnly(to); !d.After(end); d = d.AddDate(0, 0, 1) {
		if IsWorkingDay(d) {
			n++
		}
	}
	return n
}

// NextHoliday returns the first public holiday on or after the date of t.
func NextHoliday(t time.Time) Occurrence {
	t = dateOnly(t)
	for y := t.Year(); ; y++ {
		for _, o := range Holidays(y) {
			if !o.Date.Before(t) {
				return o
			}
		}
	}
}
