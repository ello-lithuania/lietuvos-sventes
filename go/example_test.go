package sventes_test

import (
	"fmt"

	sventes "github.com/ello-lithuania/lietuvos-sventes/go"
)

func ExampleHolidays() {
	for _, h := range sventes.Holidays(2027)[:4] {
		fmt.Println(h.Date.Format("2006-01-02"), h.Name)
	}
	// Output:
	// 2027-01-01 Naujųjų metų diena
	// 2027-02-16 Lietuvos valstybės atkūrimo diena
	// 2027-03-11 Lietuvos nepriklausomybės atkūrimo diena
	// 2027-03-28 Velykos (pirmoji diena)
}
