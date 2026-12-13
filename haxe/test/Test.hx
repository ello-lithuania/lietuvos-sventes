import sventes.Sventes;

class Test {
	static function main() {
		if (Sventes.format(Sventes.easter(2027)) != "2027-03-28") throw "easter 2027";
		if (Sventes.format(Sventes.easter(2038)) != "2038-04-25") throw "easter 2038";
		var h = [for (o in Sventes.holidays(2027)) Sventes.format(o.date)].join(",");
		if (h != "2027-01-01,2027-02-16,2027-03-11,2027-03-28,2027-03-29,2027-05-01,2027-05-02,2027-06-06,2027-06-24,2027-07-06,2027-08-15,2027-11-01,2027-11-02,2027-12-24,2027-12-25,2027-12-26") throw "holidays " + h;
		if (Sventes.format(Sventes.dateOf("04-SAL", 2027)) != "2027-04-24") throw "04-SAL";
		if (Sventes.format(Sventes.dateOf("05-FR3", 2027)) != "2027-05-21") throw "05-FR3";
		if (Sventes.isWorkingDay({year: 2027, month: 3, day: 29})) throw "Easter Monday";
		var n = Sventes.workingDays({year: 2027, month: 1, day: 1}, {year: 2027, month: 12, day: 31});
		if (n != 252) throw "working days " + n;
		if (Sventes.format(Sventes.nextHoliday({year: 2027, month: 12, day: 27}).date) != "2028-01-01") throw "next";
		if (Sventes.all().length != 124) throw "all";
		trace("ok");
	}
}
