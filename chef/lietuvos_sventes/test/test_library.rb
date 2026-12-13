require_relative '../libraries/lietuvos_sventes'

def check(c, m) = (c or abort("FAIL #{m}"))

check LietuvosSventes.easter(2027) == Date.new(2027, 3, 28), 'easter'
check LietuvosSventes.holidays(2027).map { |d, _| d.iso8601 } == ["2027-01-01", "2027-02-16", "2027-03-11", "2027-03-28", "2027-03-29", "2027-05-01", "2027-05-02", "2027-06-06", "2027-06-24", "2027-07-06", "2027-08-15", "2027-11-01", "2027-11-02", "2027-12-24", "2027-12-25", "2027-12-26"], 'holidays'
check LietuvosSventes.date_of('04-SAL', 2027) == Date.new(2027, 4, 24), '04-SAL'
check LietuvosSventes.date_of('05-FR3', 2027) == Date.new(2027, 5, 21), '05-FR3'
check !LietuvosSventes.working_day?(Date.new(2027, 3, 29)), 'Easter Monday'
check LietuvosSventes.working_days(Date.new(2027, 1, 1), Date.new(2027, 12, 31)) == 252, 'working days'
check LietuvosSventes.next_holiday(Date.new(2027, 12, 27))[0] == Date.new(2028, 1, 1), 'next'
puts 'ok'
