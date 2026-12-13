# Lithuanian public holidays (švenčių / nedarbo dienos), memorial days (atmintinos dienos) and moveable feasts.
# The list with the dates for the coming years: https://dovanasuvardu.lt/lietuvos-sventes/ (data CC BY-SA 4.0).
#
#   LietuvosSventes.holidays(2027)                         # => [[#<Date 2027-01-01>, {"pavadinimas" => ...}], ...]
#   LietuvosSventes.working_day?(Date.new(2027, 3, 29))    # => false (Easter Monday)
#
# In a recipe: `not_if { LietuvosSventes.holiday?(Date.today) }`.
require 'date'
require 'json'

module LietuvosSventes
  DAYS = JSON.parse(File.read(File.join(__dir__, '..', 'files', 'default', 'lietuvos-sventes.json'), encoding: 'UTF-8'))['dienos'].freeze
  WEEKDAYS = %w(MO TU WE TH FR SA SU).freeze

  module_function

  # Western (Gregorian) Easter Sunday.
  def easter(year)
    a = year % 19
    b, c = year.divmod(100)
    d, e = b.divmod(4)
    f = (b + 8) / 25
    g = (b - f + 1) / 3
    h = (19 * a + b - d - g + 15) % 30
    i, k = c.divmod(4)
    l = (32 + 2 * e + 2 * i - h - k) % 7
    m = (a + 11 * h + 22 * l) / 451
    n = h + l - 7 * m + 114
    Date.new(year, n / 31, n % 31 + 1)
  end

  # The date of a rule (MM-DD, E+N / E-N or MM-XXn) in a year.
  def date_of(rule, year)
    return easter(year) + Integer(rule[1..-1], 10) if rule.start_with?('E')

    month = Integer(rule[0, 2], 10)
    return Date.new(year, month, Integer(rule[3, 2], 10)) if rule.length == 5

    wd = WEEKDAYS.index(rule[3, 2]) or raise ArgumentError, "invalid rule #{rule}"
    if rule[5] == 'L'
      last = Date.new(year, month, -1)
      return last - ((last.cwday - 1 - wd) % 7)
    end
    first = Date.new(year, month, 1)
    first + ((wd - (first.cwday - 1)) % 7) + 7 * (Integer(rule[5], 10) - 1)
  end

  # Every day of the list with its date in a year, sorted by date: [[Date, day], ...].
  def days(year)
    DAYS.map { |x| [date_of(x['taisykle'], year), x] }.each_with_index.sort_by { |(p, i)| [p[0], i] }.map(&:first)
  end

  # The public holidays (days off) of a year.
  def holidays(year)
    days(year).select { |_, x| x['nedarbo_diena'] }
  end

  # The days (holidays, memorial days, feasts) that fall on a date.
  def on(date)
    days(date.year).select { |d, _| d == date }.map(&:last)
  end

  def holiday?(date)
    on(date).any? { |x| x['nedarbo_diena'] }
  end

  # Monday to Friday and not a public holiday.
  def working_day?(date)
    date.cwday <= 5 && !holiday?(date)
  end

  # The number of working days from one date to another, both included.
  def working_days(from, to)
    (from..to).count { |d| working_day?(d) }
  end

  # The first public holiday on or after a date.
  def next_holiday(date)
    (date.year..date.year + 1).each do |y|
      holidays(y).each { |p| return p if p[0] >= date }
    end
  end
end
