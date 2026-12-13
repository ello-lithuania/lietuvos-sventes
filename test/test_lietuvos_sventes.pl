:- use_module(library(plunit)).
:- use_module('../prolog/lietuvos_sventes').

:- begin_tests(lietuvos_sventes).

test(easter) :- easter(2027, date(2027,3,28)), easter(2025, date(2025,4,20)), easter(2038, date(2038,4,25)).
test(holidays) :- holidays(2027, L), pairs_keys(L, K), K == [date(2027,1,1), date(2027,2,16), date(2027,3,11), date(2027,3,28), date(2027,3,29), date(2027,5,1), date(2027,5,2), date(2027,6,6), date(2027,6,24), date(2027,7,6), date(2027,8,15), date(2027,11,1), date(2027,11,2), date(2027,12,24), date(2027,12,25), date(2027,12,26)].
test(rules) :- rule_date('04-SAL', 2027, date(2027,4,24)), rule_date('05-FR3', 2027, date(2027,5,21)), rule_date('E-47', 2027, date(2027,2,9)).
test(working) :- \+ working_day(date(2027,3,29)), working_day(date(2027,3,30)), \+ working_day(date(2027,3,27)).
test(count) :- aggregate_all(count, lt_day(_,_,_,_,_,_), 124).

:- end_tests(lietuvos_sventes).
