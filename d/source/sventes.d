/**
 * Lithuanian public holidays (švenčių / nedarbo dienos), memorial days (atmintinos dienos) and
 * traditional moveable feasts, with their dates for any year.
 *
 * The list with the dates for the coming years is published (in Lithuanian) at
 * $(LINK2 https://dovanasuvardu.lt/lietuvos-sventes/, dovanasuvardu.lt/lietuvos-sventes); the same data as CSV and JSON
 * (CC BY-SA 4.0): $(LINK https://dovanasuvardu.lt/duomenys/lietuvos-sventes.csv).
 *
 * Example:
 * ---
 * import sventes, std.stdio, std.datetime.date;
 * foreach (o; holidays(2027)) writeln(o.date, " ", o.day.name);
 * assert(!isWorkingDay(Date(2027, 3, 29))); // Easter Monday
 * ---
 *
 * License: code MIT, data CC BY-SA 4.0.
 */
module sventes;

import core.time : days;
import std.algorithm : canFind, countUntil, filter, map, sort;
import std.array : array;
import std.conv : to;
import std.datetime.date : Date, DayOfWeek;

/// One holiday or memorial day of the list.
struct Day
{
    string id;       /// stable identifier, e.g. `motinos-diena`
    string type;     /// `svente` (public holiday), `atmintina` (memorial day) or `tradicine`
    bool dayOff;     /// true for public holidays
    string rule;     /// `MM-DD`, `E+N` / `E-N` or `MM-XXn` (`L` – last)
    string name;     /// Lithuanian name
    string nameEn;   /// English name (public holidays and feasts)
    string legalAct; /// the legal act that sets the day
}

/// A day of the list with its date in a given year.
struct Occurrence
{
    Date date; ///
    Day day;   ///
}

/// Every day of the list (generated from data/lietuvos-sventes.json).
immutable Day[] allDays = [
    Day("naujuju-metu-diena", "svente", true, "01-01", "Naujųjų metų diena", "New Year's Day", "Darbo kodekso 123 str. 1 d. 1 p."),
    Day("lietuvos-valstybes-atkurimo-diena", "svente", true, "02-16", "Lietuvos valstybės atkūrimo diena", "Day of Restoration of the State of Lithuania", "Darbo kodekso 123 str. 1 d. 2 p."),
    Day("lietuvos-nepriklausomybes-atkurimo-diena", "svente", true, "03-11", "Lietuvos nepriklausomybės atkūrimo diena", "Day of Restoration of Independence of Lithuania", "Darbo kodekso 123 str. 1 d. 3 p."),
    Day("velykos", "svente", true, "E+0", "Velykos (pirmoji diena)", "Easter Sunday", "Darbo kodekso 123 str. 1 d. 4 p."),
    Day("antroji-velyku-diena", "svente", true, "E+1", "Antroji Velykų diena", "Easter Monday", "Darbo kodekso 123 str. 1 d. 4 p."),
    Day("tarptautine-darbo-diena", "svente", true, "05-01", "Tarptautinė darbo diena", "International Workers' Day", "Darbo kodekso 123 str. 1 d. 5 p."),
    Day("motinos-diena", "svente", true, "05-SU1", "Motinos diena", "Mother's Day", "Darbo kodekso 123 str. 1 d. 6 p."),
    Day("tevo-diena", "svente", true, "06-SU1", "Tėvo diena", "Father's Day", "Darbo kodekso 123 str. 1 d. 7 p."),
    Day("rasos-ir-joniniu-diena", "svente", true, "06-24", "Rasos ir Joninių diena", "St. John's Day (Midsummer)", "Darbo kodekso 123 str. 1 d. 8 p."),
    Day("valstybes-ir-tautiskos-giesmes-diena", "svente", true, "07-06", "Valstybės (Lietuvos karaliaus Mindaugo karūnavimo) ir Tautiškos giesmės diena", "Statehood Day (Coronation of King Mindaugas)", "Darbo kodekso 123 str. 1 d. 9 p."),
    Day("zoline", "svente", true, "08-15", "Žolinė (Švč. Mergelės Marijos ėmimo į dangų diena)", "Assumption Day", "Darbo kodekso 123 str. 1 d. 10 p."),
    Day("visu-sventuju-diena", "svente", true, "11-01", "Visų Šventųjų diena", "All Saints' Day", "Darbo kodekso 123 str. 1 d. 11 p."),
    Day("mirusiuju-atminimo-diena", "svente", true, "11-02", "Mirusiųjų atminimo (Vėlinių) diena", "All Souls' Day", "Darbo kodekso 123 str. 1 d. 12 p."),
    Day("kuciu-diena", "svente", true, "12-24", "Kūčių diena", "Christmas Eve", "Darbo kodekso 123 str. 1 d. 13 p."),
    Day("kaledos", "svente", true, "12-25", "Kalėdos (pirmoji diena)", "Christmas Day", "Darbo kodekso 123 str. 1 d. 14 p."),
    Day("antroji-kaledu-diena", "svente", true, "12-26", "Antroji Kalėdų diena", "Second Day of Christmas", "Darbo kodekso 123 str. 1 d. 14 p."),
    Day("lietuvos-veliavos-diena", "atmintina", false, "01-01", "Lietuvos vėliavos diena", "", "Atmintinų dienų įstatymo 1 str. 2 d. 1 p."),
    Day("pasauline-brailio-rasto-diena", "atmintina", false, "01-04", "Pasaulinė Brailio rašto diena", "", "Atmintinų dienų įstatymo 1 str. 2 d. 2 p."),
    Day("laisves-gyneju-diena", "atmintina", false, "01-13", "Laisvės gynėjų diena", "", "Atmintinų dienų įstatymo 1 str. 2 d. 3 p."),
    Day("klaipedos-krasto-diena", "atmintina", false, "01-15", "Klaipėdos krašto diena", "", "Atmintinų dienų įstatymo 1 str. 2 d. 4 p."),
    Day("1863-1864-m-sukilimo-pries-okupacine-rusijos", "atmintina", false, "01-22", "1863–1864 m. sukilimo prieš okupacinę Rusijos imperijos valdžią pradžios diena", "", "Atmintinų dienų įstatymo 1 str. 2 d. 5 p."),
    Day("vilniaus-pagarsinimo-diena-lietuvos-samarieciu-bendrijos-diena", "atmintina", false, "01-25", "Vilniaus pagarsinimo diena, Lietuvos samariečių bendrijos diena", "", "Atmintinų dienų įstatymo 1 str. 2 d. 6 p."),
    Day("baltijos-saliu-energetines-nepriklausomybes-diena", "atmintina", false, "02-09", "Baltijos šalių energetinės nepriklausomybės diena", "", "Atmintinų dienų įstatymo 1 str. 2 d. 7 p."),
    Day("pasauline-ligoniu-diena-bausmiu-vykdymo-sistemos-pareigunu", "atmintina", false, "02-11", "Pasaulinė ligonių diena, Bausmių vykdymo sistemos pareigūnų diena", "", "Atmintinų dienų įstatymo 1 str. 2 d. 8 p."),
    Day("nacionaline-emancipacijos-diena", "atmintina", false, "02-17", "Nacionalinė emancipacijos diena", "", "Atmintinų dienų įstatymo 1 str. 2 d. 9 p."),
    Day("pasauline-nevyriausybiniu-organizaciju-diena", "atmintina", false, "02-27", "Pasaulinė nevyriausybinių organizacijų diena", "", "Atmintinų dienų įstatymo 1 str. 2 d. 10 p."),
    Day("tarptautine-zmoniu-su-negalia-vezimelio-diena", "atmintina", false, "03-01", "Tarptautinė žmonių su negalia vežimėlio diena", "", "Atmintinų dienų įstatymo 1 str. 2 d. 11 p."),
    Day("lietuvos-globejo-sv-kazimiero-diena", "atmintina", false, "03-04", "Lietuvos globėjo šv. Kazimiero diena", "", "Atmintinų dienų įstatymo 1 str. 2 d. 12 p."),
    Day("tarptautine-moteru-solidarumo-diena", "atmintina", false, "03-08", "Tarptautinė moterų solidarumo diena", "", "Atmintinų dienų įstatymo 1 str. 2 d. 13 p."),
    Day("lietuvos-vardo-diena", "atmintina", false, "03-09", "Lietuvos vardo diena", "", "Atmintinų dienų įstatymo 1 str. 2 d. 14 p."),
    Day("europos-kovos-su-smurtu-pries-gydytojus-ir", "atmintina", false, "03-12", "Europos kovos su smurtu prieš gydytojus ir asmens sveikatos priežiūros specialistus diena", "", "Atmintinų dienų įstatymo 1 str. 2 d. 15 p."),
    Day("lietuvos-zydu-gelbetoju-diena-pasauline-vartotoju-teisiu", "atmintina", false, "03-15", "Lietuvos žydų gelbėtojų diena, Pasaulinė vartotojų teisių diena", "", "Atmintinų dienų įstatymo 1 str. 2 d. 16 p."),
    Day("zemes-diena", "atmintina", false, "03-20", "Žemės diena", "", "Atmintinų dienų įstatymo 1 str. 2 d. 17 p."),
    Day("socialinio-draudimo-diena", "atmintina", false, "03-23", "Socialinio draudimo diena", "", "Atmintinų dienų įstatymo 1 str. 2 d. 18 p."),
    Day("tarptautine-teatro-diena", "atmintina", false, "03-27", "Tarptautinė teatro diena", "", "Atmintinų dienų įstatymo 1 str. 2 d. 19 p."),
    Day("lietuvos-istojimo-i-nato-diena", "atmintina", false, "03-29", "Lietuvos įstojimo į NATO diena", "", "Atmintinų dienų įstatymo 1 str. 2 d. 20 p."),
    Day("prokuraturos-diena", "atmintina", false, "03-30", "Prokuratūros diena", "", "Atmintinų dienų įstatymo 1 str. 2 d. 21 p."),
    Day("pasauline-autizmo-supratimo-diena", "atmintina", false, "04-02", "Pasaulinė autizmo supratimo diena", "", "Atmintinų dienų įstatymo 1 str. 2 d. 22 p."),
    Day("saugaus-eismo-diena", "atmintina", false, "04-06", "Saugaus eismo diena", "", "Atmintinų dienų įstatymo 1 str. 2 d. 23 p."),
    Day("pasauline-sveikatos-diena", "atmintina", false, "04-07", "Pasaulinė sveikatos diena", "", "Atmintinų dienų įstatymo 1 str. 2 d. 24 p."),
    Day("pasauline-meno-diena", "atmintina", false, "04-15", "Pasaulinė meno diena", "", "Atmintinų dienų įstatymo 1 str. 2 d. 25 p."),
    Day("lietuvos-energetiku-diena", "atmintina", false, "04-17", "Lietuvos energetikų diena", "", "Atmintinų dienų įstatymo 1 str. 2 d. 26 p."),
    Day("pasauline-intelektines-nuosavybes-diena", "atmintina", false, "04-26", "Pasaulinė intelektinės nuosavybės diena", "", "Atmintinų dienų įstatymo 1 str. 2 d. 27 p."),
    Day("medicinos-darbuotoju-diena", "atmintina", false, "04-27", "Medicinos darbuotojų diena", "", "Atmintinų dienų įstatymo 1 str. 2 d. 28 p."),
    Day("pasauline-darbuotoju-saugos-ir-sveikatos-diena", "atmintina", false, "04-28", "Pasaulinė darbuotojų saugos ir sveikatos diena", "", "Atmintinų dienų įstatymo 1 str. 2 d. 29 p."),
    Day("tarptautine-veterinarijos-diena", "atmintina", false, "04-SAL", "Tarptautinė veterinarijos diena", "", "Atmintinų dienų įstatymo 1 str. 2 d. 30 p."),
    Day("pasauline-gyvybes-diena-geologu-diena", "atmintina", false, "04-SUL", "Pasaulinė gyvybės diena, Geologų diena", "", "Atmintinų dienų įstatymo 1 str. 2 d. 31 p."),
    Day("lietuvos-istojimo-i-europos-sajunga-diena", "atmintina", false, "05-01", "Lietuvos įstojimo į Europos Sąjungą diena", "", "Atmintinų dienų įstatymo 1 str. 2 d. 32 p."),
    Day("pasauline-mamu-psichikos-sveikatos-diena", "atmintina", false, "05-WE1", "Pasaulinė mamų psichikos sveikatos diena", "", "Atmintinų dienų įstatymo 1 str. 2 d. 33 p."),
    Day("1791-m-pirmosios-rasytines-konstitucijos-europoje-diena", "atmintina", false, "05-03", "1791 m. pirmosios rašytinės Konstitucijos Europoje diena", "", "Atmintinų dienų įstatymo 1 str. 2 d. 34 p."),
    Day("ugniagesiu-globejo-sv-florijono-diena", "atmintina", false, "05-04", "Ugniagesių globėjo šv. Florijono diena", "", "Atmintinų dienų įstatymo 1 str. 2 d. 35 p."),
    Day("europos-zmoniu-su-negalia-savarankisko-gyvenimo-diena", "atmintina", false, "05-05", "Europos žmonių su negalia savarankiško gyvenimo diena", "", "Atmintinų dienų įstatymo 1 str. 2 d. 36 p."),
    Day("spaudos-atgavimo-kalbos-ir-knygos-diena", "atmintina", false, "05-07", "Spaudos atgavimo, kalbos ir knygos diena", "", "Atmintinų dienų įstatymo 1 str. 2 d. 37 p."),
    Day("antrojo-pasaulinio-karo-auku-atminimo-diena", "atmintina", false, "05-08", "Antrojo pasaulinio karo aukų atminimo diena", "", "Atmintinų dienų įstatymo 1 str. 2 d. 38 p."),
    Day("europos-diena", "atmintina", false, "05-09", "Europos diena", "", "Atmintinų dienų įstatymo 1 str. 2 d. 39 p."),
    Day("pagarbos-mokesciu-moketojams-diena", "atmintina", false, "05-11", "Pagarbos mokesčių mokėtojams diena", "", "Atmintinų dienų įstatymo 1 str. 2 d. 40 p."),
    Day("pilietinio-pasipriesinimo-diena-jaunimo-darbuotoju-diena", "atmintina", false, "05-14", "Pilietinio pasipriešinimo diena, Jaunimo darbuotojų diena", "", "Atmintinų dienų įstatymo 1 str. 2 d. 41 p."),
    Day("steigiamojo-seimo-susirinkimo-diena-respublikos-diena-tarptautine", "atmintina", false, "05-15", "Steigiamojo Seimo susirinkimo diena, Respublikos diena, Tarptautinė šeimos diena", "", "Atmintinų dienų įstatymo 1 str. 2 d. 42 p."),
    Day("pasauline-informacines-visuomenes-diena", "atmintina", false, "05-17", "Pasaulinė informacinės visuomenės diena", "", "Atmintinų dienų įstatymo 1 str. 2 d. 43 p."),
    Day("lietuvos-tautiniu-bendriju-diena", "atmintina", false, "05-21", "Lietuvos tautinių bendrijų diena", "", "Atmintinų dienų įstatymo 1 str. 2 d. 44 p."),
    Day("vaiko-diena", "atmintina", false, "05-FR3", "Vaiko diena", "", "Atmintinų dienų įstatymo 1 str. 2 d. 45 p."),
    Day("partizanu-pagerbimo-kariuomenes-ir-visuomenes-vienybes-diena", "atmintina", false, "05-SU3", "Partizanų pagerbimo, kariuomenės ir visuomenės vienybės diena", "", "Atmintinų dienų įstatymo 1 str. 2 d. 46 p."),
    Day("tarptautine-dingusiu-vaiku-diena", "atmintina", false, "05-25", "Tarptautinė dingusių vaikų diena", "", "Atmintinų dienų įstatymo 1 str. 2 d. 47 p."),
    Day("sajudzio-diena", "atmintina", false, "06-03", "Sąjūdžio diena", "", "Atmintinų dienų įstatymo 1 str. 2 d. 48 p."),
    Day("lietuvos-oreiviu-diena", "atmintina", false, "06-11", "Lietuvos oreivių diena", "", "Atmintinų dienų įstatymo 1 str. 2 d. 49 p."),
    Day("gedulo-ir-vilties-diena-palaimintojo-arkivyskupo-teofiliaus", "atmintina", false, "06-14", "Gedulo ir vilties diena, Palaimintojo arkivyskupo Teofiliaus Matulionio diena, Pasaulinė kraujo donorų diena", "", "Atmintinų dienų įstatymo 1 str. 2 d. 50 p."),
    Day("okupacijos-ir-genocido-diena", "atmintina", false, "06-15", "Okupacijos ir genocido diena", "", "Atmintinų dienų įstatymo 1 str. 2 d. 51 p."),
    Day("birzelio-sukilimo-diena-tarptautine-valstybes-tarnautoju-diena", "atmintina", false, "06-23", "Birželio sukilimo diena, Tarptautinė valstybės tarnautojų diena", "", "Atmintinų dienų įstatymo 1 str. 2 d. 52 p."),
    Day("giminiu-diena", "atmintina", false, "07-SA1", "Giminių diena", "", "Atmintinų dienų įstatymo 1 str. 2 d. 53 p."),
    Day("globeju-diena", "atmintina", false, "07-SU1", "Globėjų diena", "", "Atmintinų dienų įstatymo 1 str. 2 d. 54 p."),
    Day("durbes-musio-diena", "atmintina", false, "07-13", "Durbės mūšio diena", "", "Atmintinų dienų įstatymo 1 str. 2 d. 55 p."),
    Day("zalgirio-musio-diena", "atmintina", false, "07-15", "Žalgirio mūšio diena", "", "Atmintinų dienų įstatymo 1 str. 2 d. 56 p."),
    Day("agronomu-diena", "atmintina", false, "07-16", "Agronomų diena", "", "Atmintinų dienų įstatymo 1 str. 2 d. 57 p."),
    Day("pasaulio-lietuviu-vienybes-diena", "atmintina", false, "07-17", "Pasaulio lietuvių vienybės diena", "", "Atmintinų dienų įstatymo 1 str. 2 d. 58 p."),
    Day("juros-diena-zveju-diena", "atmintina", false, "07-SUL", "Jūros diena, Žvejų diena", "", "Atmintinų dienų įstatymo 1 str. 2 d. 59 p."),
    Day("medininku-zudyniu-diena", "atmintina", false, "07-31", "Medininkų žudynių diena", "", "Atmintinų dienų įstatymo 1 str. 2 d. 60 p."),
    Day("romu-genocido-atminimo-diena", "atmintina", false, "08-02", "Romų genocido atminimo diena", "", "Atmintinų dienų įstatymo 1 str. 2 d. 61 p."),
    Day("bitininku-diena", "atmintina", false, "08-SA1", "Bitininkų diena", "", "Atmintinų dienų įstatymo 1 str. 2 d. 62 p."),
    Day("lituanistines-mokyklos-diena", "atmintina", false, "08-10", "Lituanistinės mokyklos diena", "", "Atmintinų dienų įstatymo 1 str. 2 d. 63 p."),
    Day("tarptautine-jaunimo-diena", "atmintina", false, "08-12", "Tarptautinė jaunimo diena", "", "Atmintinų dienų įstatymo 1 str. 2 d. 64 p."),
    Day("europos-diena-stalinizmo-ir-nacizmo-aukoms-atminti", "atmintina", false, "08-23", "Europos diena stalinizmo ir nacizmo aukoms atminti, Baltijos kelio diena", "", "Atmintinų dienų įstatymo 1 str. 2 d. 65 p."),
    Day("laisves-diena", "atmintina", false, "08-31", "Laisvės diena", "", "Atmintinų dienų įstatymo 1 str. 2 d. 66 p."),
    Day("mokslo-ir-ziniu-diena", "atmintina", false, "09-01", "Mokslo ir žinių diena", "", "Atmintinų dienų įstatymo 1 str. 2 d. 67 p."),
    Day("seneliu-diena", "atmintina", false, "09-SU1", "Senelių diena", "", "Atmintinų dienų įstatymo 1 str. 2 d. 68 p."),
    Day("siline-vytauto-didziojo-karunavimo-diena-padekos-uz", "atmintina", false, "09-08", "Šilinė (Švč. Mergelės Marijos gimimo diena), Vytauto Didžiojo karūnavimo diena, Padėkos už Lietuvos nepriklausomybės ir laisvės apgynimą diena", "", "Atmintinų dienų įstatymo 1 str. 2 d. 69 p."),
    Day("vilko-vaiku-atminimo-diena", "atmintina", false, "09-14", "Vilko vaikų atminimo diena", "", "Atmintinų dienų įstatymo 1 str. 2 d. 70 p."),
    Day("statybininku-diena", "atmintina", false, "09-SA2", "Statybininkų diena", "", "Atmintinų dienų įstatymo 1 str. 2 d. 71 p."),
    Day("miskininku-diena", "atmintina", false, "09-SA3", "Miškininkų diena", "", "Atmintinų dienų įstatymo 1 str. 2 d. 72 p."),
    Day("baltu-vienybes-diena-kulturos-diena", "atmintina", false, "09-22", "Baltų vienybės diena, Kultūros diena", "", "Atmintinų dienų įstatymo 1 str. 2 d. 73 p."),
    Day("lietuvos-zydu-genocido-atminimo-diena-tarptautine-gestu", "atmintina", false, "09-23", "Lietuvos žydų genocido atminimo diena, Tarptautinė gestų kalbų diena, Ekologijos diena", "", "Atmintinų dienų įstatymo 1 str. 2 d. 74 p."),
    Day("lietuvos-socialiniu-darbuotoju-diena", "atmintina", false, "09-27", "Lietuvos socialinių darbuotojų diena", "", "Atmintinų dienų įstatymo 1 str. 2 d. 75 p."),
    Day("tuskulenu-auku-atminimo-diena", "atmintina", false, "09-28", "Tuskulėnų aukų atminimo diena", "", "Atmintinų dienų įstatymo 1 str. 2 d. 76 p."),
    Day("tarptautine-pagyvenusiu-zmoniu-diena-besimokanciu-senjoru-diena", "atmintina", false, "10-01", "Tarptautinė pagyvenusių žmonių diena, Besimokančių senjorų diena", "", "Atmintinų dienų įstatymo 1 str. 2 d. 77 p."),
    Day("pasauline-gyvunijos-diena-sv-pranciskaus-asyziecio-gyvunu", "atmintina", false, "10-04", "Pasaulinė gyvūnijos diena, Šv. Pranciškaus Asyžiečio, gyvūnų globėjo, diena", "", "Atmintinų dienų įstatymo 1 str. 2 d. 78 p."),
    Day("kuno-kulturos-ir-sporto-diena", "atmintina", false, "10-SA1", "Kūno kultūros ir sporto diena", "", "Atmintinų dienų įstatymo 1 str. 2 d. 79 p."),
    Day("tarptautine-mokytoju-diena", "atmintina", false, "10-05", "Tarptautinė mokytojų diena", "", "Atmintinų dienų įstatymo 1 str. 2 d. 80 p."),
    Day("vietos-savivaldos-diena-pasauline-psichikos-sveikatos-diena", "atmintina", false, "10-10", "Vietos savivaldos diena, Pasaulinė psichikos sveikatos diena", "", "Atmintinų dienų įstatymo 1 str. 2 d. 81 p."),
    Day("derliaus-diena", "atmintina", false, "10-SA2", "Derliaus diena", "", "Atmintinų dienų įstatymo 1 str. 2 d. 82 p."),
    Day("pasauline-baltosios-lazdeles-diena", "atmintina", false, "10-15", "Pasaulinė baltosios lazdelės diena", "", "Atmintinų dienų įstatymo 1 str. 2 d. 83 p."),
    Day("mazosios-lietuvos-gyventoju-genocido-diena", "atmintina", false, "10-16", "Mažosios Lietuvos gyventojų genocido diena", "", "Atmintinų dienų įstatymo 1 str. 2 d. 84 p."),
    Day("1791-m-abieju-tautu-tarpusavio-izado-paskelbimo", "atmintina", false, "10-20", "1791 m. Abiejų Tautų (Lietuvos ir Lenkijos) tarpusavio įžado paskelbimo diena", "", "Atmintinų dienų įstatymo 1 str. 2 d. 85 p."),
    Day("konstitucijos-diena", "atmintina", false, "10-25", "Konstitucijos diena", "", "Atmintinų dienų įstatymo 1 str. 2 d. 86 p."),
    Day("teismo-ekspertu-diena", "atmintina", false, "10-29", "Teismo ekspertų diena", "", "Atmintinų dienų įstatymo 1 str. 2 d. 87 p."),
    Day("reformacijos-diena", "atmintina", false, "10-31", "Reformacijos diena", "", "Atmintinų dienų įstatymo 1 str. 2 d. 88 p."),
    Day("sv-huberto-medziotoju-globejo-diena", "atmintina", false, "11-03", "Šv. Huberto, medžiotojų globėjo, diena", "", "Atmintinų dienų įstatymo 1 str. 2 d. 89 p."),
    Day("karjeros-specialistu-diena", "atmintina", false, "11-12", "Karjeros specialistų diena", "", "Atmintinų dienų įstatymo 1 str. 2 d. 90 p."),
    Day("pasauline-diabeto-diena", "atmintina", false, "11-14", "Pasaulinė diabeto diena", "", "Atmintinų dienų įstatymo 1 str. 2 d. 91 p."),
    Day("mecenatystes-diena", "atmintina", false, "11-15", "Mecenatystės diena", "", "Atmintinų dienų įstatymo 1 str. 2 d. 92 p."),
    Day("tarptautine-tolerancijos-diena-lietuviu-polifoniniu-dainu-sutartiniu", "atmintina", false, "11-16", "Tarptautinė tolerancijos diena, Lietuvių polifoninių dainų – sutartinių diena", "", "Atmintinų dienų įstatymo 1 str. 2 d. 93 p."),
    Day("pasauline-vaiko-teisiu-diena", "atmintina", false, "11-20", "Pasaulinė vaiko teisių diena", "", "Atmintinų dienų įstatymo 1 str. 2 d. 94 p."),
    Day("lietuvos-kariuomenes-diena", "atmintina", false, "11-23", "Lietuvos kariuomenės diena", "", "Atmintinų dienų įstatymo 1 str. 2 d. 95 p."),
    Day("mazosios-lietuvos-prisijungimo-prie-didziosios-lietuvos-akto", "atmintina", false, "11-30", "Mažosios Lietuvos prisijungimo prie Didžiosios Lietuvos akto diena", "", "Atmintinų dienų įstatymo 1 str. 2 d. 96 p."),
    Day("lietuvos-advokaturos-diena-tarptautine-zmoniu-su-negalia", "atmintina", false, "12-03", "Lietuvos advokatūros diena, Tarptautinė žmonių su negalia diena", "", "Atmintinų dienų įstatymo 1 str. 2 d. 97 p."),
    Day("padekos-savanoriams-diena", "atmintina", false, "12-05", "Padėkos savanoriams diena", "", "Atmintinų dienų įstatymo 1 str. 2 d. 98 p."),
    Day("nacionaline-vyno-kulturos-diena", "atmintina", false, "12-07", "Nacionalinė vyno kultūros diena", "", "Atmintinų dienų įstatymo 1 str. 2 d. 99 p."),
    Day("tarptautine-zmogaus-teisiu-diena", "atmintina", false, "12-10", "Tarptautinė žmogaus teisių diena", "", "Atmintinų dienų įstatymo 1 str. 2 d. 100 p."),
    Day("lietuvos-teismu-diena", "atmintina", false, "12-15", "Lietuvos teismų diena", "", "Atmintinų dienų įstatymo 1 str. 2 d. 101 p."),
    Day("trys-karaliai", "tradicine", false, "01-06", "Trys Karaliai", "Epiphany (Three Kings' Day)", ""),
    Day("sv-valentino-diena", "tradicine", false, "02-14", "Šv. Valentino diena", "St. Valentine's Day", ""),
    Day("uzgavenes", "tradicine", false, "E-47", "Užgavėnės", "Shrove Tuesday (Užgavėnės)", ""),
    Day("pelenu-diena", "tradicine", false, "E-46", "Pelenų diena", "Ash Wednesday", ""),
    Day("verbu-sekmadienis", "tradicine", false, "E-7", "Verbų sekmadienis", "Palm Sunday", ""),
    Day("sestines", "tradicine", false, "E+42", "Šeštinės (Kristaus žengimo į dangų šventė)", "Ascension (celebrated on Sunday in Lithuania)", ""),
    Day("sekmines", "tradicine", false, "E+49", "Sekminės", "Pentecost", "")
];

/// Western (Gregorian) Easter Sunday.
Date easter(int year) @safe pure
{
    immutable a = year % 19, b = year / 100, c = year % 100;
    immutable d = b / 4, e = b % 4, f = (b + 8) / 25, g = (b - f + 1) / 3;
    immutable h = (19 * a + b - d - g + 15) % 30;
    immutable i = c / 4, k = c % 4;
    immutable l = (32 + 2 * e + 2 * i - h - k) % 7;
    immutable m = (a + 11 * h + 22 * l) / 451;
    immutable n = h + l - 7 * m + 114;
    return Date(year, n / 31, n % 31 + 1);
}

private immutable string[] weekdayCodes = ["SU", "MO", "TU", "WE", "TH", "FR", "SA"];

/// The date of a rule (`MM-DD`, `E+N` / `E-N` or `MM-XXn`) in the given year; throws on an invalid rule.
Date dateOf(string rule, int year) @safe
{
    if (rule.length > 1 && rule[0] == 'E')
        return easter(year) + rule[1 .. $].to!int.days;
    if (rule.length < 5 || rule[2] != '-')
        throw new Exception("invalid rule " ~ rule);
    immutable month = rule[0 .. 2].to!int;
    if (rule.length == 5)
        return Date(year, month, rule[3 .. 5].to!int);
    immutable wd = weekdayCodes.countUntil(rule[3 .. 5]);
    if (rule.length != 6 || wd < 0)
        throw new Exception("invalid rule " ~ rule);
    if (rule[5] == 'L')
    {
        immutable last = Date(year, month, 1).endOfMonth;
        return last - ((cast(int) last.dayOfWeek - cast(int) wd + 7) % 7).days;
    }
    immutable n = rule[5] - '0';
    if (n < 1 || n > 4)
        throw new Exception("invalid rule " ~ rule);
    immutable first = Date(year, month, 1);
    return first + ((cast(int) wd - cast(int) first.dayOfWeek + 7) % 7 + 7 * (n - 1)).days;
}

/// Every day of the list with its date in the given year, sorted by date.
Occurrence[] daysOf(int year) @safe
{
    auto r = allDays.map!(d => Occurrence(dateOf(d.rule, year), d)).array;
    r.sort!((x, y) => x.date < y.date, SwapStrategy.stable);
    return r;
}

import std.algorithm : SwapStrategy;

/// The public holidays (days off) of the given year, sorted by date.
Occurrence[] holidays(int year) @safe
{
    return daysOf(year).filter!(o => o.day.dayOff).array;
}

/// The days (holidays, memorial days, feasts) that fall on a date.
Day[] on(Date date) @safe
{
    return daysOf(date.year).filter!(o => o.date == date).map!(o => o.day).array;
}

/// Whether a date is a public holiday in Lithuania.
bool isHoliday(Date date) @safe
{
    return on(date).canFind!(d => d.dayOff);
}

/// Whether a date is a working day: Monday to Friday and not a public holiday.
bool isWorkingDay(Date date) @safe
{
    return date.dayOfWeek != DayOfWeek.sat && date.dayOfWeek != DayOfWeek.sun && !isHoliday(date);
}

/// The number of working days from `from` to `to`, both included.
int workingDays(Date from, Date to) @safe
{
    int n;
    for (auto d = from; d <= to; d += 1.days)
        if (isWorkingDay(d))
            n++;
    return n;
}

/// The first public holiday on or after a date.
Occurrence nextHoliday(Date date) @safe
{
    for (int y = date.year;; y++)
        foreach (o; holidays(y))
            if (o.date >= date)
                return o;
}

@safe unittest
{
    assert(easter(2000).toISOExtString == "2000-04-23");
    assert(easter(2019).toISOExtString == "2019-04-21");
    assert(easter(2024).toISOExtString == "2024-03-31");
    assert(easter(2025).toISOExtString == "2025-04-20");
    assert(easter(2026).toISOExtString == "2026-04-05");
    assert(easter(2027).toISOExtString == "2027-03-28");
    assert(easter(2028).toISOExtString == "2028-04-16");
    assert(easter(2038).toISOExtString == "2038-04-25");
    assert(easter(2049).toISOExtString == "2049-04-18");
    assert(holidays(2027).map!(o => o.date.toISOExtString).array == ["2027-01-01", "2027-02-16", "2027-03-11", "2027-03-28", "2027-03-29", "2027-05-01", "2027-05-02", "2027-06-06", "2027-06-24", "2027-07-06", "2027-08-15", "2027-11-01", "2027-11-02", "2027-12-24", "2027-12-25", "2027-12-26"]);
    assert(dateOf("04-SAL", 2027) == Date(2027, 4, 24));
    assert(dateOf("05-FR3", 2027) == Date(2027, 5, 21));
    assert(dateOf("E-47", 2027) == Date(2027, 2, 9));
    assert(!isWorkingDay(Date(2027, 3, 29)) && isWorkingDay(Date(2027, 3, 30)));
    assert(workingDays(Date(2027, 1, 1), Date(2027, 12, 31)) == 252);
    assert(nextHoliday(Date(2027, 12, 27)).date == Date(2028, 1, 1));
    assert(allDays.length == 124);
}
