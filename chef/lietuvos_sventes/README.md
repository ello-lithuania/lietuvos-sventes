# lietuvos_sventes cookbook

Installs the list of Lithuanian public holidays (nedarbo dienos), memorial days (atmintinos dienos) and moveable
feasts as `lietuvos-sventes.json` and `lietuvos-sventes.csv` into `node['lietuvos_sventes']['dir']`
(`/usr/share/lietuvos-sventes` by default) and offers the `LietuvosSventes` helpers for recipes – for example
to skip a deployment on a public holiday:

```ruby
execute 'deploy' do
  command '/opt/app/deploy.sh'
  not_if { LietuvosSventes.holiday?(Date.today) }
end
```

`LietuvosSventes.holidays(2027)`, `working_day?(date)`, `working_days(from, to)`, `next_holiday(date)`, `easter(year)`.

The list with the dates for the coming years is published (in Lithuanian) at
[dovanasuvardu.lt/lietuvos-sventes](https://dovanasuvardu.lt/lietuvos-sventes/); the same data as CSV and JSON:
[lietuvos-sventes.csv](https://dovanasuvardu.lt/duomenys/lietuvos-sventes.csv), [lietuvos-sventes.json](https://dovanasuvardu.lt/duomenys/lietuvos-sventes.json).
Libraries for Go, Rust, Java, D, Prolog, Haxe, Clojure and Python: https://github.com/ello-lithuania/lietuvos-sventes

## Licence

Code MIT, data CC BY-SA 4.0 – credit [dovanasuvardu.lt](https://dovanasuvardu.lt/lietuvos-sventes/).
