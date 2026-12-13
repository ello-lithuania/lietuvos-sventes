"""lietuvos-sventes [YEAR] [--all] – Lithuanian public holidays of a year (the current one by default)."""
import argparse
import datetime

from . import __version__, days, holidays


def main(argv=None):
    p = argparse.ArgumentParser(prog="lietuvos-sventes", description="Lithuanian public holidays and memorial days. https://dovanasuvardu.lt/lietuvos-sventes/")
    p.add_argument("year", nargs="?", type=int, default=datetime.date.today().year)
    p.add_argument("--all", action="store_true", help="also memorial days and traditional feasts")
    p.add_argument("--version", action="version", version=__version__)
    a = p.parse_args(argv)
    for d, x in (days(a.year) if a.all else holidays(a.year)):
        print(d.isoformat(), x["pavadinimas"])
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
