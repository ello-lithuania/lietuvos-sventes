package sventes;

/** One holiday or memorial day of the list. **/
typedef Day = {
	/** stable identifier, e.g. `motinos-diena` **/
	var id:String;
	/** `svente` (public holiday), `atmintina` (memorial day) or `tradicine` (traditional feast) **/
	var type:String;
	/** true for public holidays (days off) **/
	var dayOff:Bool;
	/** `MM-DD`, `E+N` / `E-N` (days from Easter) or `MM-XXn` (n-th weekday, `L` – last) **/
	var rule:String;
	/** Lithuanian name **/
	var name:String;
	/** English name (public holidays and feasts) **/
	var nameEn:String;
	var legalAct:String;
}

/** A calendar date. **/
typedef Ymd = {year:Int, month:Int, day:Int};

/** A day of the list with its date in a given year. **/
typedef Occurrence = {date:Ymd, day:Day};

/**
	Lithuanian public holidays (švenčių / nedarbo dienos), memorial days (atmintinos dienos) and
	traditional moveable feasts, with their dates for any year.

	The list with the dates for the coming years is published (in Lithuanian) at
	https://dovanasuvardu.lt/lietuvos-sventes/ – the same data as CSV and JSON (CC BY-SA 4.0):
	https://dovanasuvardu.lt/duomenys/lietuvos-sventes.csv
**/
class Sventes {
	/** Every day of the list. **/
	public static function all():Array<Day>
		return DAYS.copy();

	static inline function div(a:Int, b:Int):Int
		return Math.floor(a / b);

	static function toDays(d:Ymd):Int {
		var y = d.year - (d.month <= 2 ? 1 : 0);
		var era = div(y, 400);
		var yoe = y - era * 400;
		var m = d.month;
		var doy = div(153 * (m > 2 ? m - 3 : m + 9) + 2, 5) + d.day - 1;
		var doe = yoe * 365 + div(yoe, 4) - div(yoe, 100) + doy;
		return era * 146097 + doe - 719468;
	}

	static function fromDays(z:Int):Ymd {
		z += 719468;
		var era = div(z, 146097);
		var doe = z - era * 146097;
		var yoe = div(doe - div(doe, 1460) + div(doe, 36524) - div(doe, 146096), 365);
		var doy = doe - (365 * yoe + div(yoe, 4) - div(yoe, 100));
		var mp = div(5 * doy + 2, 153);
		var day = doy - div(153 * mp + 2, 5) + 1;
		var month = mp < 10 ? mp + 3 : mp - 9;
		return {year: yoe + era * 400 + (month <= 2 ? 1 : 0), month: month, day: day};
	}

	/** The date `n` days later (earlier for a negative `n`). **/
	public static function addDays(d:Ymd, n:Int):Ymd
		return fromDays(toDays(d) + n);

	/** Day of the week, 1 = Monday … 7 = Sunday. **/
	public static function weekday(d:Ymd):Int {
		var w = (toDays(d) + 3) % 7;
		return (w < 0 ? w + 7 : w) + 1;
	}

	/** `YYYY-MM-DD` **/
	public static function format(d:Ymd):String
		return d.year + "-" + StringTools.lpad(Std.string(d.month), "0", 2) + "-" + StringTools.lpad(Std.string(d.day), "0", 2);

	/** Western (Gregorian) Easter Sunday. **/
	public static function easter(year:Int):Ymd {
		var a = year % 19, b = div(year, 100), c = year % 100;
		var d = div(b, 4), e = b % 4, f = div(b + 8, 25);
		var g = div(b - f + 1, 3);
		var h = (19 * a + b - d - g + 15) % 30;
		var i = div(c, 4), k = c % 4;
		var l = (32 + 2 * e + 2 * i - h - k) % 7;
		var m = div(a + 11 * h + 22 * l, 451);
		var n = h + l - 7 * m + 114;
		return {year: year, month: div(n, 31), day: n % 31 + 1};
	}

	static var codes = ["MO", "TU", "WE", "TH", "FR", "SA", "SU"];

	/** The date of a rule (`MM-DD`, `E+N` / `E-N` or `MM-XXn`) in the given year; throws on an invalid rule. **/
	public static function dateOf(rule:String, year:Int):Ymd {
		if (rule.charAt(0) == "E") {
			var n = Std.parseInt(rule.substr(2));
			return addDays(easter(year), rule.charAt(1) == "-" ? -n : n);
		}
		var month = Std.parseInt(rule.substr(0, 2));
		if (rule.length == 5)
			return {year: year, month: month, day: Std.parseInt(rule.substr(3, 2))};
		var wd = codes.indexOf(rule.substr(3, 2)) + 1;
		if (rule.length != 6 || wd == 0)
			throw "invalid rule " + rule;
		var first:Ymd = {year: year, month: month, day: 1};
		if (rule.charAt(5) == "L") {
			var last = addDays({year: month == 12 ? year + 1 : year, month: month == 12 ? 1 : month + 1, day: 1}, -1);
			return addDays(last, -((weekday(last) - wd + 7) % 7));
		}
		var k = Std.parseInt(rule.charAt(5));
		return addDays(first, (wd - weekday(first) + 7) % 7 + 7 * (k - 1));
	}

	static function cmp(a:Ymd, b:Ymd):Int
		return toDays(a) - toDays(b);

	/** Every day of the list with its date in the given year, sorted by date. **/
	public static function days(year:Int):Array<Occurrence> {
		var r = [for (d in DAYS) ({date: dateOf(d.rule, year), day: d} : Occurrence)];
		haxe.ds.ArraySort.sort(r, (x, y) -> cmp(x.date, y.date));
		return r;
	}

	/** The public holidays (days off) of the given year, sorted by date. **/
	public static function holidays(year:Int):Array<Occurrence>
		return days(year).filter(o -> o.day.dayOff);

	/** The days (holidays, memorial days, feasts) that fall on a date. **/
	public static function on(date:Ymd):Array<Day>
		return [for (o in days(date.year)) if (cmp(o.date, date) == 0) o.day];

	/** Whether a date is a public holiday in Lithuania. **/
	public static function isHoliday(date:Ymd):Bool {
		for (d in on(date))
			if (d.dayOff)
				return true;
		return false;
	}

	/** Whether a date is a working day: Monday to Friday and not a public holiday. **/
	public static function isWorkingDay(date:Ymd):Bool
		return weekday(date) <= 5 && !isHoliday(date);

	/** The number of working days from `from` to `to`, both included. **/
	public static function workingDays(from:Ymd, to:Ymd):Int {
		var n = 0, d = from;
		while (cmp(d, to) <= 0) {
			if (isWorkingDay(d))
				n++;
			d = addDays(d, 1);
		}
		return n;
	}

	/** The first public holiday on or after a date. **/
	public static function nextHoliday(date:Ymd):Occurrence {
		for (y in date.year...date.year + 2)
			for (o in holidays(y))
				if (cmp(o.date, date) >= 0)
					return o;
		return null;
	}

	static var DAYS:Array<Day> = [
		{id: "naujuju-metu-diena", type: "svente", dayOff: true, rule: "01-01", name: "Naujųjų metų diena", nameEn: "New Year's Day", legalAct: "Darbo kodekso 123 str. 1 d. 1 p."},
		{id: "lietuvos-valstybes-atkurimo-diena", type: "svente", dayOff: true, rule: "02-16", name: "Lietuvos valstybės atkūrimo diena", nameEn: "Day of Restoration of the State of Lithuania", legalAct: "Darbo kodekso 123 str. 1 d. 2 p."},
		{id: "lietuvos-nepriklausomybes-atkurimo-diena", type: "svente", dayOff: true, rule: "03-11", name: "Lietuvos nepriklausomybės atkūrimo diena", nameEn: "Day of Restoration of Independence of Lithuania", legalAct: "Darbo kodekso 123 str. 1 d. 3 p."},
		{id: "velykos", type: "svente", dayOff: true, rule: "E+0", name: "Velykos (pirmoji diena)", nameEn: "Easter Sunday", legalAct: "Darbo kodekso 123 str. 1 d. 4 p."},
		{id: "antroji-velyku-diena", type: "svente", dayOff: true, rule: "E+1", name: "Antroji Velykų diena", nameEn: "Easter Monday", legalAct: "Darbo kodekso 123 str. 1 d. 4 p."},
		{id: "tarptautine-darbo-diena", type: "svente", dayOff: true, rule: "05-01", name: "Tarptautinė darbo diena", nameEn: "International Workers' Day", legalAct: "Darbo kodekso 123 str. 1 d. 5 p."},
		{id: "motinos-diena", type: "svente", dayOff: true, rule: "05-SU1", name: "Motinos diena", nameEn: "Mother's Day", legalAct: "Darbo kodekso 123 str. 1 d. 6 p."},
		{id: "tevo-diena", type: "svente", dayOff: true, rule: "06-SU1", name: "Tėvo diena", nameEn: "Father's Day", legalAct: "Darbo kodekso 123 str. 1 d. 7 p."},
		{id: "rasos-ir-joniniu-diena", type: "svente", dayOff: true, rule: "06-24", name: "Rasos ir Joninių diena", nameEn: "St. John's Day (Midsummer)", legalAct: "Darbo kodekso 123 str. 1 d. 8 p."},
		{id: "valstybes-ir-tautiskos-giesmes-diena", type: "svente", dayOff: true, rule: "07-06", name: "Valstybės (Lietuvos karaliaus Mindaugo karūnavimo) ir Tautiškos giesmės diena", nameEn: "Statehood Day (Coronation of King Mindaugas)", legalAct: "Darbo kodekso 123 str. 1 d. 9 p."},
		{id: "zoline", type: "svente", dayOff: true, rule: "08-15", name: "Žolinė (Švč. Mergelės Marijos ėmimo į dangų diena)", nameEn: "Assumption Day", legalAct: "Darbo kodekso 123 str. 1 d. 10 p."},
		{id: "visu-sventuju-diena", type: "svente", dayOff: true, rule: "11-01", name: "Visų Šventųjų diena", nameEn: "All Saints' Day", legalAct: "Darbo kodekso 123 str. 1 d. 11 p."},
		{id: "mirusiuju-atminimo-diena", type: "svente", dayOff: true, rule: "11-02", name: "Mirusiųjų atminimo (Vėlinių) diena", nameEn: "All Souls' Day", legalAct: "Darbo kodekso 123 str. 1 d. 12 p."},
		{id: "kuciu-diena", type: "svente", dayOff: true, rule: "12-24", name: "Kūčių diena", nameEn: "Christmas Eve", legalAct: "Darbo kodekso 123 str. 1 d. 13 p."},
		{id: "kaledos", type: "svente", dayOff: true, rule: "12-25", name: "Kalėdos (pirmoji diena)", nameEn: "Christmas Day", legalAct: "Darbo kodekso 123 str. 1 d. 14 p."},
		{id: "antroji-kaledu-diena", type: "svente", dayOff: true, rule: "12-26", name: "Antroji Kalėdų diena", nameEn: "Second Day of Christmas", legalAct: "Darbo kodekso 123 str. 1 d. 14 p."},
		{id: "lietuvos-veliavos-diena", type: "atmintina", dayOff: false, rule: "01-01", name: "Lietuvos vėliavos diena", nameEn: "", legalAct: "Atmintinų dienų įstatymo 1 str. 2 d. 1 p."},
		{id: "pasauline-brailio-rasto-diena", type: "atmintina", dayOff: false, rule: "01-04", name: "Pasaulinė Brailio rašto diena", nameEn: "", legalAct: "Atmintinų dienų įstatymo 1 str. 2 d. 2 p."},
		{id: "laisves-gyneju-diena", type: "atmintina", dayOff: false, rule: "01-13", name: "Laisvės gynėjų diena", nameEn: "", legalAct: "Atmintinų dienų įstatymo 1 str. 2 d. 3 p."},
		{id: "klaipedos-krasto-diena", type: "atmintina", dayOff: false, rule: "01-15", name: "Klaipėdos krašto diena", nameEn: "", legalAct: "Atmintinų dienų įstatymo 1 str. 2 d. 4 p."},
		{id: "1863-1864-m-sukilimo-pries-okupacine-rusijos", type: "atmintina", dayOff: false, rule: "01-22", name: "1863–1864 m. sukilimo prieš okupacinę Rusijos imperijos valdžią pradžios diena", nameEn: "", legalAct: "Atmintinų dienų įstatymo 1 str. 2 d. 5 p."},
		{id: "vilniaus-pagarsinimo-diena-lietuvos-samarieciu-bendrijos-diena", type: "atmintina", dayOff: false, rule: "01-25", name: "Vilniaus pagarsinimo diena, Lietuvos samariečių bendrijos diena", nameEn: "", legalAct: "Atmintinų dienų įstatymo 1 str. 2 d. 6 p."},
		{id: "baltijos-saliu-energetines-nepriklausomybes-diena", type: "atmintina", dayOff: false, rule: "02-09", name: "Baltijos šalių energetinės nepriklausomybės diena", nameEn: "", legalAct: "Atmintinų dienų įstatymo 1 str. 2 d. 7 p."},
		{id: "pasauline-ligoniu-diena-bausmiu-vykdymo-sistemos-pareigunu", type: "atmintina", dayOff: false, rule: "02-11", name: "Pasaulinė ligonių diena, Bausmių vykdymo sistemos pareigūnų diena", nameEn: "", legalAct: "Atmintinų dienų įstatymo 1 str. 2 d. 8 p."},
		{id: "nacionaline-emancipacijos-diena", type: "atmintina", dayOff: false, rule: "02-17", name: "Nacionalinė emancipacijos diena", nameEn: "", legalAct: "Atmintinų dienų įstatymo 1 str. 2 d. 9 p."},
		{id: "pasauline-nevyriausybiniu-organizaciju-diena", type: "atmintina", dayOff: false, rule: "02-27", name: "Pasaulinė nevyriausybinių organizacijų diena", nameEn: "", legalAct: "Atmintinų dienų įstatymo 1 str. 2 d. 10 p."},
		{id: "tarptautine-zmoniu-su-negalia-vezimelio-diena", type: "atmintina", dayOff: false, rule: "03-01", name: "Tarptautinė žmonių su negalia vežimėlio diena", nameEn: "", legalAct: "Atmintinų dienų įstatymo 1 str. 2 d. 11 p."},
		{id: "lietuvos-globejo-sv-kazimiero-diena", type: "atmintina", dayOff: false, rule: "03-04", name: "Lietuvos globėjo šv. Kazimiero diena", nameEn: "", legalAct: "Atmintinų dienų įstatymo 1 str. 2 d. 12 p."},
		{id: "tarptautine-moteru-solidarumo-diena", type: "atmintina", dayOff: false, rule: "03-08", name: "Tarptautinė moterų solidarumo diena", nameEn: "", legalAct: "Atmintinų dienų įstatymo 1 str. 2 d. 13 p."},
		{id: "lietuvos-vardo-diena", type: "atmintina", dayOff: false, rule: "03-09", name: "Lietuvos vardo diena", nameEn: "", legalAct: "Atmintinų dienų įstatymo 1 str. 2 d. 14 p."},
		{id: "europos-kovos-su-smurtu-pries-gydytojus-ir", type: "atmintina", dayOff: false, rule: "03-12", name: "Europos kovos su smurtu prieš gydytojus ir asmens sveikatos priežiūros specialistus diena", nameEn: "", legalAct: "Atmintinų dienų įstatymo 1 str. 2 d. 15 p."},
		{id: "lietuvos-zydu-gelbetoju-diena-pasauline-vartotoju-teisiu", type: "atmintina", dayOff: false, rule: "03-15", name: "Lietuvos žydų gelbėtojų diena, Pasaulinė vartotojų teisių diena", nameEn: "", legalAct: "Atmintinų dienų įstatymo 1 str. 2 d. 16 p."},
		{id: "zemes-diena", type: "atmintina", dayOff: false, rule: "03-20", name: "Žemės diena", nameEn: "", legalAct: "Atmintinų dienų įstatymo 1 str. 2 d. 17 p."},
		{id: "socialinio-draudimo-diena", type: "atmintina", dayOff: false, rule: "03-23", name: "Socialinio draudimo diena", nameEn: "", legalAct: "Atmintinų dienų įstatymo 1 str. 2 d. 18 p."},
		{id: "tarptautine-teatro-diena", type: "atmintina", dayOff: false, rule: "03-27", name: "Tarptautinė teatro diena", nameEn: "", legalAct: "Atmintinų dienų įstatymo 1 str. 2 d. 19 p."},
		{id: "lietuvos-istojimo-i-nato-diena", type: "atmintina", dayOff: false, rule: "03-29", name: "Lietuvos įstojimo į NATO diena", nameEn: "", legalAct: "Atmintinų dienų įstatymo 1 str. 2 d. 20 p."},
		{id: "prokuraturos-diena", type: "atmintina", dayOff: false, rule: "03-30", name: "Prokuratūros diena", nameEn: "", legalAct: "Atmintinų dienų įstatymo 1 str. 2 d. 21 p."},
		{id: "pasauline-autizmo-supratimo-diena", type: "atmintina", dayOff: false, rule: "04-02", name: "Pasaulinė autizmo supratimo diena", nameEn: "", legalAct: "Atmintinų dienų įstatymo 1 str. 2 d. 22 p."},
		{id: "saugaus-eismo-diena", type: "atmintina", dayOff: false, rule: "04-06", name: "Saugaus eismo diena", nameEn: "", legalAct: "Atmintinų dienų įstatymo 1 str. 2 d. 23 p."},
		{id: "pasauline-sveikatos-diena", type: "atmintina", dayOff: false, rule: "04-07", name: "Pasaulinė sveikatos diena", nameEn: "", legalAct: "Atmintinų dienų įstatymo 1 str. 2 d. 24 p."},
		{id: "pasauline-meno-diena", type: "atmintina", dayOff: false, rule: "04-15", name: "Pasaulinė meno diena", nameEn: "", legalAct: "Atmintinų dienų įstatymo 1 str. 2 d. 25 p."},
		{id: "lietuvos-energetiku-diena", type: "atmintina", dayOff: false, rule: "04-17", name: "Lietuvos energetikų diena", nameEn: "", legalAct: "Atmintinų dienų įstatymo 1 str. 2 d. 26 p."},
		{id: "pasauline-intelektines-nuosavybes-diena", type: "atmintina", dayOff: false, rule: "04-26", name: "Pasaulinė intelektinės nuosavybės diena", nameEn: "", legalAct: "Atmintinų dienų įstatymo 1 str. 2 d. 27 p."},
		{id: "medicinos-darbuotoju-diena", type: "atmintina", dayOff: false, rule: "04-27", name: "Medicinos darbuotojų diena", nameEn: "", legalAct: "Atmintinų dienų įstatymo 1 str. 2 d. 28 p."},
		{id: "pasauline-darbuotoju-saugos-ir-sveikatos-diena", type: "atmintina", dayOff: false, rule: "04-28", name: "Pasaulinė darbuotojų saugos ir sveikatos diena", nameEn: "", legalAct: "Atmintinų dienų įstatymo 1 str. 2 d. 29 p."},
		{id: "tarptautine-veterinarijos-diena", type: "atmintina", dayOff: false, rule: "04-SAL", name: "Tarptautinė veterinarijos diena", nameEn: "", legalAct: "Atmintinų dienų įstatymo 1 str. 2 d. 30 p."},
		{id: "pasauline-gyvybes-diena-geologu-diena", type: "atmintina", dayOff: false, rule: "04-SUL", name: "Pasaulinė gyvybės diena, Geologų diena", nameEn: "", legalAct: "Atmintinų dienų įstatymo 1 str. 2 d. 31 p."},
		{id: "lietuvos-istojimo-i-europos-sajunga-diena", type: "atmintina", dayOff: false, rule: "05-01", name: "Lietuvos įstojimo į Europos Sąjungą diena", nameEn: "", legalAct: "Atmintinų dienų įstatymo 1 str. 2 d. 32 p."},
		{id: "pasauline-mamu-psichikos-sveikatos-diena", type: "atmintina", dayOff: false, rule: "05-WE1", name: "Pasaulinė mamų psichikos sveikatos diena", nameEn: "", legalAct: "Atmintinų dienų įstatymo 1 str. 2 d. 33 p."},
		{id: "1791-m-pirmosios-rasytines-konstitucijos-europoje-diena", type: "atmintina", dayOff: false, rule: "05-03", name: "1791 m. pirmosios rašytinės Konstitucijos Europoje diena", nameEn: "", legalAct: "Atmintinų dienų įstatymo 1 str. 2 d. 34 p."},
		{id: "ugniagesiu-globejo-sv-florijono-diena", type: "atmintina", dayOff: false, rule: "05-04", name: "Ugniagesių globėjo šv. Florijono diena", nameEn: "", legalAct: "Atmintinų dienų įstatymo 1 str. 2 d. 35 p."},
		{id: "europos-zmoniu-su-negalia-savarankisko-gyvenimo-diena", type: "atmintina", dayOff: false, rule: "05-05", name: "Europos žmonių su negalia savarankiško gyvenimo diena", nameEn: "", legalAct: "Atmintinų dienų įstatymo 1 str. 2 d. 36 p."},
		{id: "spaudos-atgavimo-kalbos-ir-knygos-diena", type: "atmintina", dayOff: false, rule: "05-07", name: "Spaudos atgavimo, kalbos ir knygos diena", nameEn: "", legalAct: "Atmintinų dienų įstatymo 1 str. 2 d. 37 p."},
		{id: "antrojo-pasaulinio-karo-auku-atminimo-diena", type: "atmintina", dayOff: false, rule: "05-08", name: "Antrojo pasaulinio karo aukų atminimo diena", nameEn: "", legalAct: "Atmintinų dienų įstatymo 1 str. 2 d. 38 p."},
		{id: "europos-diena", type: "atmintina", dayOff: false, rule: "05-09", name: "Europos diena", nameEn: "", legalAct: "Atmintinų dienų įstatymo 1 str. 2 d. 39 p."},
		{id: "pagarbos-mokesciu-moketojams-diena", type: "atmintina", dayOff: false, rule: "05-11", name: "Pagarbos mokesčių mokėtojams diena", nameEn: "", legalAct: "Atmintinų dienų įstatymo 1 str. 2 d. 40 p."},
		{id: "pilietinio-pasipriesinimo-diena-jaunimo-darbuotoju-diena", type: "atmintina", dayOff: false, rule: "05-14", name: "Pilietinio pasipriešinimo diena, Jaunimo darbuotojų diena", nameEn: "", legalAct: "Atmintinų dienų įstatymo 1 str. 2 d. 41 p."},
		{id: "steigiamojo-seimo-susirinkimo-diena-respublikos-diena-tarptautine", type: "atmintina", dayOff: false, rule: "05-15", name: "Steigiamojo Seimo susirinkimo diena, Respublikos diena, Tarptautinė šeimos diena", nameEn: "", legalAct: "Atmintinų dienų įstatymo 1 str. 2 d. 42 p."},
		{id: "pasauline-informacines-visuomenes-diena", type: "atmintina", dayOff: false, rule: "05-17", name: "Pasaulinė informacinės visuomenės diena", nameEn: "", legalAct: "Atmintinų dienų įstatymo 1 str. 2 d. 43 p."},
		{id: "lietuvos-tautiniu-bendriju-diena", type: "atmintina", dayOff: false, rule: "05-21", name: "Lietuvos tautinių bendrijų diena", nameEn: "", legalAct: "Atmintinų dienų įstatymo 1 str. 2 d. 44 p."},
		{id: "vaiko-diena", type: "atmintina", dayOff: false, rule: "05-FR3", name: "Vaiko diena", nameEn: "", legalAct: "Atmintinų dienų įstatymo 1 str. 2 d. 45 p."},
		{id: "partizanu-pagerbimo-kariuomenes-ir-visuomenes-vienybes-diena", type: "atmintina", dayOff: false, rule: "05-SU3", name: "Partizanų pagerbimo, kariuomenės ir visuomenės vienybės diena", nameEn: "", legalAct: "Atmintinų dienų įstatymo 1 str. 2 d. 46 p."},
		{id: "tarptautine-dingusiu-vaiku-diena", type: "atmintina", dayOff: false, rule: "05-25", name: "Tarptautinė dingusių vaikų diena", nameEn: "", legalAct: "Atmintinų dienų įstatymo 1 str. 2 d. 47 p."},
		{id: "sajudzio-diena", type: "atmintina", dayOff: false, rule: "06-03", name: "Sąjūdžio diena", nameEn: "", legalAct: "Atmintinų dienų įstatymo 1 str. 2 d. 48 p."},
		{id: "lietuvos-oreiviu-diena", type: "atmintina", dayOff: false, rule: "06-11", name: "Lietuvos oreivių diena", nameEn: "", legalAct: "Atmintinų dienų įstatymo 1 str. 2 d. 49 p."},
		{id: "gedulo-ir-vilties-diena-palaimintojo-arkivyskupo-teofiliaus", type: "atmintina", dayOff: false, rule: "06-14", name: "Gedulo ir vilties diena, Palaimintojo arkivyskupo Teofiliaus Matulionio diena, Pasaulinė kraujo donorų diena", nameEn: "", legalAct: "Atmintinų dienų įstatymo 1 str. 2 d. 50 p."},
		{id: "okupacijos-ir-genocido-diena", type: "atmintina", dayOff: false, rule: "06-15", name: "Okupacijos ir genocido diena", nameEn: "", legalAct: "Atmintinų dienų įstatymo 1 str. 2 d. 51 p."},
		{id: "birzelio-sukilimo-diena-tarptautine-valstybes-tarnautoju-diena", type: "atmintina", dayOff: false, rule: "06-23", name: "Birželio sukilimo diena, Tarptautinė valstybės tarnautojų diena", nameEn: "", legalAct: "Atmintinų dienų įstatymo 1 str. 2 d. 52 p."},
		{id: "giminiu-diena", type: "atmintina", dayOff: false, rule: "07-SA1", name: "Giminių diena", nameEn: "", legalAct: "Atmintinų dienų įstatymo 1 str. 2 d. 53 p."},
		{id: "globeju-diena", type: "atmintina", dayOff: false, rule: "07-SU1", name: "Globėjų diena", nameEn: "", legalAct: "Atmintinų dienų įstatymo 1 str. 2 d. 54 p."},
		{id: "durbes-musio-diena", type: "atmintina", dayOff: false, rule: "07-13", name: "Durbės mūšio diena", nameEn: "", legalAct: "Atmintinų dienų įstatymo 1 str. 2 d. 55 p."},
		{id: "zalgirio-musio-diena", type: "atmintina", dayOff: false, rule: "07-15", name: "Žalgirio mūšio diena", nameEn: "", legalAct: "Atmintinų dienų įstatymo 1 str. 2 d. 56 p."},
		{id: "agronomu-diena", type: "atmintina", dayOff: false, rule: "07-16", name: "Agronomų diena", nameEn: "", legalAct: "Atmintinų dienų įstatymo 1 str. 2 d. 57 p."},
		{id: "pasaulio-lietuviu-vienybes-diena", type: "atmintina", dayOff: false, rule: "07-17", name: "Pasaulio lietuvių vienybės diena", nameEn: "", legalAct: "Atmintinų dienų įstatymo 1 str. 2 d. 58 p."},
		{id: "juros-diena-zveju-diena", type: "atmintina", dayOff: false, rule: "07-SUL", name: "Jūros diena, Žvejų diena", nameEn: "", legalAct: "Atmintinų dienų įstatymo 1 str. 2 d. 59 p."},
		{id: "medininku-zudyniu-diena", type: "atmintina", dayOff: false, rule: "07-31", name: "Medininkų žudynių diena", nameEn: "", legalAct: "Atmintinų dienų įstatymo 1 str. 2 d. 60 p."},
		{id: "romu-genocido-atminimo-diena", type: "atmintina", dayOff: false, rule: "08-02", name: "Romų genocido atminimo diena", nameEn: "", legalAct: "Atmintinų dienų įstatymo 1 str. 2 d. 61 p."},
		{id: "bitininku-diena", type: "atmintina", dayOff: false, rule: "08-SA1", name: "Bitininkų diena", nameEn: "", legalAct: "Atmintinų dienų įstatymo 1 str. 2 d. 62 p."},
		{id: "lituanistines-mokyklos-diena", type: "atmintina", dayOff: false, rule: "08-10", name: "Lituanistinės mokyklos diena", nameEn: "", legalAct: "Atmintinų dienų įstatymo 1 str. 2 d. 63 p."},
		{id: "tarptautine-jaunimo-diena", type: "atmintina", dayOff: false, rule: "08-12", name: "Tarptautinė jaunimo diena", nameEn: "", legalAct: "Atmintinų dienų įstatymo 1 str. 2 d. 64 p."},
		{id: "europos-diena-stalinizmo-ir-nacizmo-aukoms-atminti", type: "atmintina", dayOff: false, rule: "08-23", name: "Europos diena stalinizmo ir nacizmo aukoms atminti, Baltijos kelio diena", nameEn: "", legalAct: "Atmintinų dienų įstatymo 1 str. 2 d. 65 p."},
		{id: "laisves-diena", type: "atmintina", dayOff: false, rule: "08-31", name: "Laisvės diena", nameEn: "", legalAct: "Atmintinų dienų įstatymo 1 str. 2 d. 66 p."},
		{id: "mokslo-ir-ziniu-diena", type: "atmintina", dayOff: false, rule: "09-01", name: "Mokslo ir žinių diena", nameEn: "", legalAct: "Atmintinų dienų įstatymo 1 str. 2 d. 67 p."},
		{id: "seneliu-diena", type: "atmintina", dayOff: false, rule: "09-SU1", name: "Senelių diena", nameEn: "", legalAct: "Atmintinų dienų įstatymo 1 str. 2 d. 68 p."},
		{id: "siline-vytauto-didziojo-karunavimo-diena-padekos-uz", type: "atmintina", dayOff: false, rule: "09-08", name: "Šilinė (Švč. Mergelės Marijos gimimo diena), Vytauto Didžiojo karūnavimo diena, Padėkos už Lietuvos nepriklausomybės ir laisvės apgynimą diena", nameEn: "", legalAct: "Atmintinų dienų įstatymo 1 str. 2 d. 69 p."},
		{id: "vilko-vaiku-atminimo-diena", type: "atmintina", dayOff: false, rule: "09-14", name: "Vilko vaikų atminimo diena", nameEn: "", legalAct: "Atmintinų dienų įstatymo 1 str. 2 d. 70 p."},
		{id: "statybininku-diena", type: "atmintina", dayOff: false, rule: "09-SA2", name: "Statybininkų diena", nameEn: "", legalAct: "Atmintinų dienų įstatymo 1 str. 2 d. 71 p."},
		{id: "miskininku-diena", type: "atmintina", dayOff: false, rule: "09-SA3", name: "Miškininkų diena", nameEn: "", legalAct: "Atmintinų dienų įstatymo 1 str. 2 d. 72 p."},
		{id: "baltu-vienybes-diena-kulturos-diena", type: "atmintina", dayOff: false, rule: "09-22", name: "Baltų vienybės diena, Kultūros diena", nameEn: "", legalAct: "Atmintinų dienų įstatymo 1 str. 2 d. 73 p."},
		{id: "lietuvos-zydu-genocido-atminimo-diena-tarptautine-gestu", type: "atmintina", dayOff: false, rule: "09-23", name: "Lietuvos žydų genocido atminimo diena, Tarptautinė gestų kalbų diena, Ekologijos diena", nameEn: "", legalAct: "Atmintinų dienų įstatymo 1 str. 2 d. 74 p."},
		{id: "lietuvos-socialiniu-darbuotoju-diena", type: "atmintina", dayOff: false, rule: "09-27", name: "Lietuvos socialinių darbuotojų diena", nameEn: "", legalAct: "Atmintinų dienų įstatymo 1 str. 2 d. 75 p."},
		{id: "tuskulenu-auku-atminimo-diena", type: "atmintina", dayOff: false, rule: "09-28", name: "Tuskulėnų aukų atminimo diena", nameEn: "", legalAct: "Atmintinų dienų įstatymo 1 str. 2 d. 76 p."},
		{id: "tarptautine-pagyvenusiu-zmoniu-diena-besimokanciu-senjoru-diena", type: "atmintina", dayOff: false, rule: "10-01", name: "Tarptautinė pagyvenusių žmonių diena, Besimokančių senjorų diena", nameEn: "", legalAct: "Atmintinų dienų įstatymo 1 str. 2 d. 77 p."},
		{id: "pasauline-gyvunijos-diena-sv-pranciskaus-asyziecio-gyvunu", type: "atmintina", dayOff: false, rule: "10-04", name: "Pasaulinė gyvūnijos diena, Šv. Pranciškaus Asyžiečio, gyvūnų globėjo, diena", nameEn: "", legalAct: "Atmintinų dienų įstatymo 1 str. 2 d. 78 p."},
		{id: "kuno-kulturos-ir-sporto-diena", type: "atmintina", dayOff: false, rule: "10-SA1", name: "Kūno kultūros ir sporto diena", nameEn: "", legalAct: "Atmintinų dienų įstatymo 1 str. 2 d. 79 p."},
		{id: "tarptautine-mokytoju-diena", type: "atmintina", dayOff: false, rule: "10-05", name: "Tarptautinė mokytojų diena", nameEn: "", legalAct: "Atmintinų dienų įstatymo 1 str. 2 d. 80 p."},
		{id: "vietos-savivaldos-diena-pasauline-psichikos-sveikatos-diena", type: "atmintina", dayOff: false, rule: "10-10", name: "Vietos savivaldos diena, Pasaulinė psichikos sveikatos diena", nameEn: "", legalAct: "Atmintinų dienų įstatymo 1 str. 2 d. 81 p."},
		{id: "derliaus-diena", type: "atmintina", dayOff: false, rule: "10-SA2", name: "Derliaus diena", nameEn: "", legalAct: "Atmintinų dienų įstatymo 1 str. 2 d. 82 p."},
		{id: "pasauline-baltosios-lazdeles-diena", type: "atmintina", dayOff: false, rule: "10-15", name: "Pasaulinė baltosios lazdelės diena", nameEn: "", legalAct: "Atmintinų dienų įstatymo 1 str. 2 d. 83 p."},
		{id: "mazosios-lietuvos-gyventoju-genocido-diena", type: "atmintina", dayOff: false, rule: "10-16", name: "Mažosios Lietuvos gyventojų genocido diena", nameEn: "", legalAct: "Atmintinų dienų įstatymo 1 str. 2 d. 84 p."},
		{id: "1791-m-abieju-tautu-tarpusavio-izado-paskelbimo", type: "atmintina", dayOff: false, rule: "10-20", name: "1791 m. Abiejų Tautų (Lietuvos ir Lenkijos) tarpusavio įžado paskelbimo diena", nameEn: "", legalAct: "Atmintinų dienų įstatymo 1 str. 2 d. 85 p."},
		{id: "konstitucijos-diena", type: "atmintina", dayOff: false, rule: "10-25", name: "Konstitucijos diena", nameEn: "", legalAct: "Atmintinų dienų įstatymo 1 str. 2 d. 86 p."},
		{id: "teismo-ekspertu-diena", type: "atmintina", dayOff: false, rule: "10-29", name: "Teismo ekspertų diena", nameEn: "", legalAct: "Atmintinų dienų įstatymo 1 str. 2 d. 87 p."},
		{id: "reformacijos-diena", type: "atmintina", dayOff: false, rule: "10-31", name: "Reformacijos diena", nameEn: "", legalAct: "Atmintinų dienų įstatymo 1 str. 2 d. 88 p."},
		{id: "sv-huberto-medziotoju-globejo-diena", type: "atmintina", dayOff: false, rule: "11-03", name: "Šv. Huberto, medžiotojų globėjo, diena", nameEn: "", legalAct: "Atmintinų dienų įstatymo 1 str. 2 d. 89 p."},
		{id: "karjeros-specialistu-diena", type: "atmintina", dayOff: false, rule: "11-12", name: "Karjeros specialistų diena", nameEn: "", legalAct: "Atmintinų dienų įstatymo 1 str. 2 d. 90 p."},
		{id: "pasauline-diabeto-diena", type: "atmintina", dayOff: false, rule: "11-14", name: "Pasaulinė diabeto diena", nameEn: "", legalAct: "Atmintinų dienų įstatymo 1 str. 2 d. 91 p."},
		{id: "mecenatystes-diena", type: "atmintina", dayOff: false, rule: "11-15", name: "Mecenatystės diena", nameEn: "", legalAct: "Atmintinų dienų įstatymo 1 str. 2 d. 92 p."},
		{id: "tarptautine-tolerancijos-diena-lietuviu-polifoniniu-dainu-sutartiniu", type: "atmintina", dayOff: false, rule: "11-16", name: "Tarptautinė tolerancijos diena, Lietuvių polifoninių dainų – sutartinių diena", nameEn: "", legalAct: "Atmintinų dienų įstatymo 1 str. 2 d. 93 p."},
		{id: "pasauline-vaiko-teisiu-diena", type: "atmintina", dayOff: false, rule: "11-20", name: "Pasaulinė vaiko teisių diena", nameEn: "", legalAct: "Atmintinų dienų įstatymo 1 str. 2 d. 94 p."},
		{id: "lietuvos-kariuomenes-diena", type: "atmintina", dayOff: false, rule: "11-23", name: "Lietuvos kariuomenės diena", nameEn: "", legalAct: "Atmintinų dienų įstatymo 1 str. 2 d. 95 p."},
		{id: "mazosios-lietuvos-prisijungimo-prie-didziosios-lietuvos-akto", type: "atmintina", dayOff: false, rule: "11-30", name: "Mažosios Lietuvos prisijungimo prie Didžiosios Lietuvos akto diena", nameEn: "", legalAct: "Atmintinų dienų įstatymo 1 str. 2 d. 96 p."},
		{id: "lietuvos-advokaturos-diena-tarptautine-zmoniu-su-negalia", type: "atmintina", dayOff: false, rule: "12-03", name: "Lietuvos advokatūros diena, Tarptautinė žmonių su negalia diena", nameEn: "", legalAct: "Atmintinų dienų įstatymo 1 str. 2 d. 97 p."},
		{id: "padekos-savanoriams-diena", type: "atmintina", dayOff: false, rule: "12-05", name: "Padėkos savanoriams diena", nameEn: "", legalAct: "Atmintinų dienų įstatymo 1 str. 2 d. 98 p."},
		{id: "nacionaline-vyno-kulturos-diena", type: "atmintina", dayOff: false, rule: "12-07", name: "Nacionalinė vyno kultūros diena", nameEn: "", legalAct: "Atmintinų dienų įstatymo 1 str. 2 d. 99 p."},
		{id: "tarptautine-zmogaus-teisiu-diena", type: "atmintina", dayOff: false, rule: "12-10", name: "Tarptautinė žmogaus teisių diena", nameEn: "", legalAct: "Atmintinų dienų įstatymo 1 str. 2 d. 100 p."},
		{id: "lietuvos-teismu-diena", type: "atmintina", dayOff: false, rule: "12-15", name: "Lietuvos teismų diena", nameEn: "", legalAct: "Atmintinų dienų įstatymo 1 str. 2 d. 101 p."},
		{id: "trys-karaliai", type: "tradicine", dayOff: false, rule: "01-06", name: "Trys Karaliai", nameEn: "Epiphany (Three Kings' Day)", legalAct: ""},
		{id: "sv-valentino-diena", type: "tradicine", dayOff: false, rule: "02-14", name: "Šv. Valentino diena", nameEn: "St. Valentine's Day", legalAct: ""},
		{id: "uzgavenes", type: "tradicine", dayOff: false, rule: "E-47", name: "Užgavėnės", nameEn: "Shrove Tuesday (Užgavėnės)", legalAct: ""},
		{id: "pelenu-diena", type: "tradicine", dayOff: false, rule: "E-46", name: "Pelenų diena", nameEn: "Ash Wednesday", legalAct: ""},
		{id: "verbu-sekmadienis", type: "tradicine", dayOff: false, rule: "E-7", name: "Verbų sekmadienis", nameEn: "Palm Sunday", legalAct: ""},
		{id: "sestines", type: "tradicine", dayOff: false, rule: "E+42", name: "Šeštinės (Kristaus žengimo į dangų šventė)", nameEn: "Ascension (celebrated on Sunday in Lithuania)", legalAct: ""},
		{id: "sekmines", type: "tradicine", dayOff: false, rule: "E+49", name: "Sekminės", nameEn: "Pentecost", legalAct: ""}
	];
}
