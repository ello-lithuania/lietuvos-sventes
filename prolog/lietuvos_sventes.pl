:- module(lietuvos_sventes,
          [ lt_day/6,            % ?Id, ?Type, ?DayOff, ?Rule, ?Name, ?NameEn
            easter/2,            % +Year, -date(Y,M,D)
            rule_date/3,         % +Rule, +Year, -date(Y,M,D)
            day_date/3,          % ?Id, +Year, -date(Y,M,D)
            holidays/2,          % +Year, -list of date(Y,M,D)-Id, sorted
            public_holiday/1,    % +date(Y,M,D)
            working_day/1,       % +date(Y,M,D)
            days_on/2            % +date(Y,M,D), -Ids
          ]).

/** <module> Lithuanian public holidays and memorial days

Public holidays (švenčių / nedarbo dienos), memorial days (atmintinos dienos) and
traditional moveable feasts of Lithuania with their dates for any year.
The list with the dates for the coming years is published (in Lithuanian) at
https://dovanasuvardu.lt/lietuvos-sventes/; the same data as CSV and JSON (CC BY-SA 4.0) at
https://dovanasuvardu.lt/duomenys/lietuvos-sventes.csv and
https://dovanasuvardu.lt/duomenys/lietuvos-sventes.json

Type is svente (public holiday), atmintina (memorial day) or tradicine.
Rule is 'MM-DD', 'E+N' / 'E-N' (days from Easter) or 'MM-XXn' (n-th weekday, L - last).

==
?- holidays(2027, L).
?- working_day(date(2027,3,29)).   % false: Easter Monday
==

@license code MIT, data CC BY-SA 4.0
*/

%!  easter(+Year, -Date) is det.
%   Western (Gregorian) Easter Sunday.
easter(Y, date(Y, M, D)) :-
    A is Y mod 19, B is Y // 100, C is Y mod 100,
    D0 is B // 4, E is B mod 4, F is (B + 8) // 25, G is (B - F + 1) // 3,
    H is (19*A + B - D0 - G + 15) mod 30,
    I is C // 4, K is C mod 4,
    L is (32 + 2*E + 2*I - H - K) mod 7,
    M0 is (A + 11*H + 22*L) // 451,
    N is H + L - 7*M0 + 114,
    M is N // 31, D is N mod 31 + 1.

add_days(date(Y, M, D), N, date(Y2, M2, D2)) :-
    D1 is D + N,
    date_time_stamp(date(Y, M, D1, 0, 0, 0, 0, -, -), S),
    stamp_date_time(S, date(Y2, M2, D2, _, _, _, _, _, _), 'UTC').

weekday_code('MO', 1). weekday_code('TU', 2). weekday_code('WE', 3). weekday_code('TH', 4).
weekday_code('FR', 5). weekday_code('SA', 6). weekday_code('SU', 7).

%!  rule_date(+Rule, +Year, -Date) is semidet.
rule_date(Rule, Y, Date) :-
    sub_atom(Rule, 0, 1, _, 'E'), !,
    sub_atom(Rule, 1, 1, _, Sign), sub_atom(Rule, 2, _, 0, NA), atom_number(NA, N0),
    ( Sign == '-' -> N is -N0 ; N = N0 ),
    easter(Y, E), add_days(E, N, Date).
rule_date(Rule, Y, date(Y, M, D)) :-
    atom_length(Rule, 5), !,
    sub_atom(Rule, 0, 2, _, MA), sub_atom(Rule, 3, 2, _, DA),
    atom_number(MA, M), atom_number(DA, D).
rule_date(Rule, Y, Date) :-
    atom_length(Rule, 6),
    sub_atom(Rule, 0, 2, _, MA), atom_number(MA, M),
    sub_atom(Rule, 3, 2, _, WA), weekday_code(WA, W),
    sub_atom(Rule, 5, 1, _, NA),
    (   NA == 'L'
    ->  M1 is M + 1,
        ( M1 =:= 13 -> Y1 is Y + 1, MN = 1 ; Y1 = Y, MN = M1 ),
        add_days(date(Y1, MN, 1), -1, Last),
        day_of_the_week(Last, LW),
        Back is (LW - W + 7) mod 7,
        Neg is -Back, add_days(Last, Neg, Date)
    ;   atom_number(NA, K),
        day_of_the_week(date(Y, M, 1), FW),
        Fwd is (W - FW + 7) mod 7 + 7 * (K - 1),
        add_days(date(Y, M, 1), Fwd, Date)
    ).

%!  day_date(?Id, +Year, -Date) is nondet.
day_date(Id, Y, Date) :-
    lt_day(Id, _, _, Rule, _, _),
    rule_date(Rule, Y, Date).

%!  holidays(+Year, -Holidays) is det.
%   Holidays is a sorted list of Date-Id pairs of the public holidays (days off).
holidays(Y, L) :-
    findall(D-Id, (lt_day(Id, svente, true, Rule, _, _), rule_date(Rule, Y, D)), L0),
    msort(L0, L).

%!  days_on(+Date, -Ids) is det.
days_on(date(Y, M, D), Ids) :-
    findall(Id, day_date(Id, Y, date(Y, M, D)), Ids).

%!  public_holiday(+Date) is semidet.
public_holiday(date(Y, M, D)) :-
    lt_day(Id, svente, true, _, _, _),
    day_date(Id, Y, date(Y, M, D)), !.

%!  working_day(+Date) is semidet.
%   Monday to Friday and not a public holiday.
working_day(Date) :-
    day_of_the_week(Date, W), W =< 5,
    \+ public_holiday(Date).

%!  lt_day(?Id, ?Type, ?DayOff, ?Rule, ?Name, ?NameEn) is nondet.
%   The list: https://dovanasuvardu.lt/lietuvos-sventes/ (CC BY-SA 4.0).
lt_day('naujuju-metu-diena', svente, true, '01-01', "Naujųjų metų diena", "New Year's Day").
lt_day('lietuvos-valstybes-atkurimo-diena', svente, true, '02-16', "Lietuvos valstybės atkūrimo diena", "Day of Restoration of the State of Lithuania").
lt_day('lietuvos-nepriklausomybes-atkurimo-diena', svente, true, '03-11', "Lietuvos nepriklausomybės atkūrimo diena", "Day of Restoration of Independence of Lithuania").
lt_day('velykos', svente, true, 'E+0', "Velykos (pirmoji diena)", "Easter Sunday").
lt_day('antroji-velyku-diena', svente, true, 'E+1', "Antroji Velykų diena", "Easter Monday").
lt_day('tarptautine-darbo-diena', svente, true, '05-01', "Tarptautinė darbo diena", "International Workers' Day").
lt_day('motinos-diena', svente, true, '05-SU1', "Motinos diena", "Mother's Day").
lt_day('tevo-diena', svente, true, '06-SU1', "Tėvo diena", "Father's Day").
lt_day('rasos-ir-joniniu-diena', svente, true, '06-24', "Rasos ir Joninių diena", "St. John's Day (Midsummer)").
lt_day('valstybes-ir-tautiskos-giesmes-diena', svente, true, '07-06', "Valstybės (Lietuvos karaliaus Mindaugo karūnavimo) ir Tautiškos giesmės diena", "Statehood Day (Coronation of King Mindaugas)").
lt_day('zoline', svente, true, '08-15', "Žolinė (Švč. Mergelės Marijos ėmimo į dangų diena)", "Assumption Day").
lt_day('visu-sventuju-diena', svente, true, '11-01', "Visų Šventųjų diena", "All Saints' Day").
lt_day('mirusiuju-atminimo-diena', svente, true, '11-02', "Mirusiųjų atminimo (Vėlinių) diena", "All Souls' Day").
lt_day('kuciu-diena', svente, true, '12-24', "Kūčių diena", "Christmas Eve").
lt_day('kaledos', svente, true, '12-25', "Kalėdos (pirmoji diena)", "Christmas Day").
lt_day('antroji-kaledu-diena', svente, true, '12-26', "Antroji Kalėdų diena", "Second Day of Christmas").
lt_day('lietuvos-veliavos-diena', atmintina, false, '01-01', "Lietuvos vėliavos diena", "").
lt_day('pasauline-brailio-rasto-diena', atmintina, false, '01-04', "Pasaulinė Brailio rašto diena", "").
lt_day('laisves-gyneju-diena', atmintina, false, '01-13', "Laisvės gynėjų diena", "").
lt_day('klaipedos-krasto-diena', atmintina, false, '01-15', "Klaipėdos krašto diena", "").
lt_day('1863-1864-m-sukilimo-pries-okupacine-rusijos', atmintina, false, '01-22', "1863–1864 m. sukilimo prieš okupacinę Rusijos imperijos valdžią pradžios diena", "").
lt_day('vilniaus-pagarsinimo-diena-lietuvos-samarieciu-bendrijos-diena', atmintina, false, '01-25', "Vilniaus pagarsinimo diena, Lietuvos samariečių bendrijos diena", "").
lt_day('baltijos-saliu-energetines-nepriklausomybes-diena', atmintina, false, '02-09', "Baltijos šalių energetinės nepriklausomybės diena", "").
lt_day('pasauline-ligoniu-diena-bausmiu-vykdymo-sistemos-pareigunu', atmintina, false, '02-11', "Pasaulinė ligonių diena, Bausmių vykdymo sistemos pareigūnų diena", "").
lt_day('nacionaline-emancipacijos-diena', atmintina, false, '02-17', "Nacionalinė emancipacijos diena", "").
lt_day('pasauline-nevyriausybiniu-organizaciju-diena', atmintina, false, '02-27', "Pasaulinė nevyriausybinių organizacijų diena", "").
lt_day('tarptautine-zmoniu-su-negalia-vezimelio-diena', atmintina, false, '03-01', "Tarptautinė žmonių su negalia vežimėlio diena", "").
lt_day('lietuvos-globejo-sv-kazimiero-diena', atmintina, false, '03-04', "Lietuvos globėjo šv. Kazimiero diena", "").
lt_day('tarptautine-moteru-solidarumo-diena', atmintina, false, '03-08', "Tarptautinė moterų solidarumo diena", "").
lt_day('lietuvos-vardo-diena', atmintina, false, '03-09', "Lietuvos vardo diena", "").
lt_day('europos-kovos-su-smurtu-pries-gydytojus-ir', atmintina, false, '03-12', "Europos kovos su smurtu prieš gydytojus ir asmens sveikatos priežiūros specialistus diena", "").
lt_day('lietuvos-zydu-gelbetoju-diena-pasauline-vartotoju-teisiu', atmintina, false, '03-15', "Lietuvos žydų gelbėtojų diena, Pasaulinė vartotojų teisių diena", "").
lt_day('zemes-diena', atmintina, false, '03-20', "Žemės diena", "").
lt_day('socialinio-draudimo-diena', atmintina, false, '03-23', "Socialinio draudimo diena", "").
lt_day('tarptautine-teatro-diena', atmintina, false, '03-27', "Tarptautinė teatro diena", "").
lt_day('lietuvos-istojimo-i-nato-diena', atmintina, false, '03-29', "Lietuvos įstojimo į NATO diena", "").
lt_day('prokuraturos-diena', atmintina, false, '03-30', "Prokuratūros diena", "").
lt_day('pasauline-autizmo-supratimo-diena', atmintina, false, '04-02', "Pasaulinė autizmo supratimo diena", "").
lt_day('saugaus-eismo-diena', atmintina, false, '04-06', "Saugaus eismo diena", "").
lt_day('pasauline-sveikatos-diena', atmintina, false, '04-07', "Pasaulinė sveikatos diena", "").
lt_day('pasauline-meno-diena', atmintina, false, '04-15', "Pasaulinė meno diena", "").
lt_day('lietuvos-energetiku-diena', atmintina, false, '04-17', "Lietuvos energetikų diena", "").
lt_day('pasauline-intelektines-nuosavybes-diena', atmintina, false, '04-26', "Pasaulinė intelektinės nuosavybės diena", "").
lt_day('medicinos-darbuotoju-diena', atmintina, false, '04-27', "Medicinos darbuotojų diena", "").
lt_day('pasauline-darbuotoju-saugos-ir-sveikatos-diena', atmintina, false, '04-28', "Pasaulinė darbuotojų saugos ir sveikatos diena", "").
lt_day('tarptautine-veterinarijos-diena', atmintina, false, '04-SAL', "Tarptautinė veterinarijos diena", "").
lt_day('pasauline-gyvybes-diena-geologu-diena', atmintina, false, '04-SUL', "Pasaulinė gyvybės diena, Geologų diena", "").
lt_day('lietuvos-istojimo-i-europos-sajunga-diena', atmintina, false, '05-01', "Lietuvos įstojimo į Europos Sąjungą diena", "").
lt_day('pasauline-mamu-psichikos-sveikatos-diena', atmintina, false, '05-WE1', "Pasaulinė mamų psichikos sveikatos diena", "").
lt_day('1791-m-pirmosios-rasytines-konstitucijos-europoje-diena', atmintina, false, '05-03', "1791 m. pirmosios rašytinės Konstitucijos Europoje diena", "").
lt_day('ugniagesiu-globejo-sv-florijono-diena', atmintina, false, '05-04', "Ugniagesių globėjo šv. Florijono diena", "").
lt_day('europos-zmoniu-su-negalia-savarankisko-gyvenimo-diena', atmintina, false, '05-05', "Europos žmonių su negalia savarankiško gyvenimo diena", "").
lt_day('spaudos-atgavimo-kalbos-ir-knygos-diena', atmintina, false, '05-07', "Spaudos atgavimo, kalbos ir knygos diena", "").
lt_day('antrojo-pasaulinio-karo-auku-atminimo-diena', atmintina, false, '05-08', "Antrojo pasaulinio karo aukų atminimo diena", "").
lt_day('europos-diena', atmintina, false, '05-09', "Europos diena", "").
lt_day('pagarbos-mokesciu-moketojams-diena', atmintina, false, '05-11', "Pagarbos mokesčių mokėtojams diena", "").
lt_day('pilietinio-pasipriesinimo-diena-jaunimo-darbuotoju-diena', atmintina, false, '05-14', "Pilietinio pasipriešinimo diena, Jaunimo darbuotojų diena", "").
lt_day('steigiamojo-seimo-susirinkimo-diena-respublikos-diena-tarptautine', atmintina, false, '05-15', "Steigiamojo Seimo susirinkimo diena, Respublikos diena, Tarptautinė šeimos diena", "").
lt_day('pasauline-informacines-visuomenes-diena', atmintina, false, '05-17', "Pasaulinė informacinės visuomenės diena", "").
lt_day('lietuvos-tautiniu-bendriju-diena', atmintina, false, '05-21', "Lietuvos tautinių bendrijų diena", "").
lt_day('vaiko-diena', atmintina, false, '05-FR3', "Vaiko diena", "").
lt_day('partizanu-pagerbimo-kariuomenes-ir-visuomenes-vienybes-diena', atmintina, false, '05-SU3', "Partizanų pagerbimo, kariuomenės ir visuomenės vienybės diena", "").
lt_day('tarptautine-dingusiu-vaiku-diena', atmintina, false, '05-25', "Tarptautinė dingusių vaikų diena", "").
lt_day('sajudzio-diena', atmintina, false, '06-03', "Sąjūdžio diena", "").
lt_day('lietuvos-oreiviu-diena', atmintina, false, '06-11', "Lietuvos oreivių diena", "").
lt_day('gedulo-ir-vilties-diena-palaimintojo-arkivyskupo-teofiliaus', atmintina, false, '06-14', "Gedulo ir vilties diena, Palaimintojo arkivyskupo Teofiliaus Matulionio diena, Pasaulinė kraujo donorų diena", "").
lt_day('okupacijos-ir-genocido-diena', atmintina, false, '06-15', "Okupacijos ir genocido diena", "").
lt_day('birzelio-sukilimo-diena-tarptautine-valstybes-tarnautoju-diena', atmintina, false, '06-23', "Birželio sukilimo diena, Tarptautinė valstybės tarnautojų diena", "").
lt_day('giminiu-diena', atmintina, false, '07-SA1', "Giminių diena", "").
lt_day('globeju-diena', atmintina, false, '07-SU1', "Globėjų diena", "").
lt_day('durbes-musio-diena', atmintina, false, '07-13', "Durbės mūšio diena", "").
lt_day('zalgirio-musio-diena', atmintina, false, '07-15', "Žalgirio mūšio diena", "").
lt_day('agronomu-diena', atmintina, false, '07-16', "Agronomų diena", "").
lt_day('pasaulio-lietuviu-vienybes-diena', atmintina, false, '07-17', "Pasaulio lietuvių vienybės diena", "").
lt_day('juros-diena-zveju-diena', atmintina, false, '07-SUL', "Jūros diena, Žvejų diena", "").
lt_day('medininku-zudyniu-diena', atmintina, false, '07-31', "Medininkų žudynių diena", "").
lt_day('romu-genocido-atminimo-diena', atmintina, false, '08-02', "Romų genocido atminimo diena", "").
lt_day('bitininku-diena', atmintina, false, '08-SA1', "Bitininkų diena", "").
lt_day('lituanistines-mokyklos-diena', atmintina, false, '08-10', "Lituanistinės mokyklos diena", "").
lt_day('tarptautine-jaunimo-diena', atmintina, false, '08-12', "Tarptautinė jaunimo diena", "").
lt_day('europos-diena-stalinizmo-ir-nacizmo-aukoms-atminti', atmintina, false, '08-23', "Europos diena stalinizmo ir nacizmo aukoms atminti, Baltijos kelio diena", "").
lt_day('laisves-diena', atmintina, false, '08-31', "Laisvės diena", "").
lt_day('mokslo-ir-ziniu-diena', atmintina, false, '09-01', "Mokslo ir žinių diena", "").
lt_day('seneliu-diena', atmintina, false, '09-SU1', "Senelių diena", "").
lt_day('siline-vytauto-didziojo-karunavimo-diena-padekos-uz', atmintina, false, '09-08', "Šilinė (Švč. Mergelės Marijos gimimo diena), Vytauto Didžiojo karūnavimo diena, Padėkos už Lietuvos nepriklausomybės ir laisvės apgynimą diena", "").
lt_day('vilko-vaiku-atminimo-diena', atmintina, false, '09-14', "Vilko vaikų atminimo diena", "").
lt_day('statybininku-diena', atmintina, false, '09-SA2', "Statybininkų diena", "").
lt_day('miskininku-diena', atmintina, false, '09-SA3', "Miškininkų diena", "").
lt_day('baltu-vienybes-diena-kulturos-diena', atmintina, false, '09-22', "Baltų vienybės diena, Kultūros diena", "").
lt_day('lietuvos-zydu-genocido-atminimo-diena-tarptautine-gestu', atmintina, false, '09-23', "Lietuvos žydų genocido atminimo diena, Tarptautinė gestų kalbų diena, Ekologijos diena", "").
lt_day('lietuvos-socialiniu-darbuotoju-diena', atmintina, false, '09-27', "Lietuvos socialinių darbuotojų diena", "").
lt_day('tuskulenu-auku-atminimo-diena', atmintina, false, '09-28', "Tuskulėnų aukų atminimo diena", "").
lt_day('tarptautine-pagyvenusiu-zmoniu-diena-besimokanciu-senjoru-diena', atmintina, false, '10-01', "Tarptautinė pagyvenusių žmonių diena, Besimokančių senjorų diena", "").
lt_day('pasauline-gyvunijos-diena-sv-pranciskaus-asyziecio-gyvunu', atmintina, false, '10-04', "Pasaulinė gyvūnijos diena, Šv. Pranciškaus Asyžiečio, gyvūnų globėjo, diena", "").
lt_day('kuno-kulturos-ir-sporto-diena', atmintina, false, '10-SA1', "Kūno kultūros ir sporto diena", "").
lt_day('tarptautine-mokytoju-diena', atmintina, false, '10-05', "Tarptautinė mokytojų diena", "").
lt_day('vietos-savivaldos-diena-pasauline-psichikos-sveikatos-diena', atmintina, false, '10-10', "Vietos savivaldos diena, Pasaulinė psichikos sveikatos diena", "").
lt_day('derliaus-diena', atmintina, false, '10-SA2', "Derliaus diena", "").
lt_day('pasauline-baltosios-lazdeles-diena', atmintina, false, '10-15', "Pasaulinė baltosios lazdelės diena", "").
lt_day('mazosios-lietuvos-gyventoju-genocido-diena', atmintina, false, '10-16', "Mažosios Lietuvos gyventojų genocido diena", "").
lt_day('1791-m-abieju-tautu-tarpusavio-izado-paskelbimo', atmintina, false, '10-20', "1791 m. Abiejų Tautų (Lietuvos ir Lenkijos) tarpusavio įžado paskelbimo diena", "").
lt_day('konstitucijos-diena', atmintina, false, '10-25', "Konstitucijos diena", "").
lt_day('teismo-ekspertu-diena', atmintina, false, '10-29', "Teismo ekspertų diena", "").
lt_day('reformacijos-diena', atmintina, false, '10-31', "Reformacijos diena", "").
lt_day('sv-huberto-medziotoju-globejo-diena', atmintina, false, '11-03', "Šv. Huberto, medžiotojų globėjo, diena", "").
lt_day('karjeros-specialistu-diena', atmintina, false, '11-12', "Karjeros specialistų diena", "").
lt_day('pasauline-diabeto-diena', atmintina, false, '11-14', "Pasaulinė diabeto diena", "").
lt_day('mecenatystes-diena', atmintina, false, '11-15', "Mecenatystės diena", "").
lt_day('tarptautine-tolerancijos-diena-lietuviu-polifoniniu-dainu-sutartiniu', atmintina, false, '11-16', "Tarptautinė tolerancijos diena, Lietuvių polifoninių dainų – sutartinių diena", "").
lt_day('pasauline-vaiko-teisiu-diena', atmintina, false, '11-20', "Pasaulinė vaiko teisių diena", "").
lt_day('lietuvos-kariuomenes-diena', atmintina, false, '11-23', "Lietuvos kariuomenės diena", "").
lt_day('mazosios-lietuvos-prisijungimo-prie-didziosios-lietuvos-akto', atmintina, false, '11-30', "Mažosios Lietuvos prisijungimo prie Didžiosios Lietuvos akto diena", "").
lt_day('lietuvos-advokaturos-diena-tarptautine-zmoniu-su-negalia', atmintina, false, '12-03', "Lietuvos advokatūros diena, Tarptautinė žmonių su negalia diena", "").
lt_day('padekos-savanoriams-diena', atmintina, false, '12-05', "Padėkos savanoriams diena", "").
lt_day('nacionaline-vyno-kulturos-diena', atmintina, false, '12-07', "Nacionalinė vyno kultūros diena", "").
lt_day('tarptautine-zmogaus-teisiu-diena', atmintina, false, '12-10', "Tarptautinė žmogaus teisių diena", "").
lt_day('lietuvos-teismu-diena', atmintina, false, '12-15', "Lietuvos teismų diena", "").
lt_day('trys-karaliai', tradicine, false, '01-06', "Trys Karaliai", "Epiphany (Three Kings' Day)").
lt_day('sv-valentino-diena', tradicine, false, '02-14', "Šv. Valentino diena", "St. Valentine's Day").
lt_day('uzgavenes', tradicine, false, 'E-47', "Užgavėnės", "Shrove Tuesday (Užgavėnės)").
lt_day('pelenu-diena', tradicine, false, 'E-46', "Pelenų diena", "Ash Wednesday").
lt_day('verbu-sekmadienis', tradicine, false, 'E-7', "Verbų sekmadienis", "Palm Sunday").
lt_day('sestines', tradicine, false, 'E+42', "Šeštinės (Kristaus žengimo į dangų šventė)", "Ascension (celebrated on Sunday in Lithuania)").
lt_day('sekmines', tradicine, false, 'E+49', "Sekminės", "Pentecost").
