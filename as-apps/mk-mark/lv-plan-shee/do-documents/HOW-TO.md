# HOW-TO
Every write is a practice run unless you add `--live`. Add `--json` for one JSON document.

## Plan sessions
File columns (CSV header or JSONL keys): `chan host titl star endz` + optional `note`. Times are ISO UTC (`2026-12-10T12:00:00Z`) or epoch.
```
lv-plan-shee impo sessions.csv
lv-plan-shee impo sessions.csv --live
```
Exit 3 = some rows were refused: read the errors file, fix, rerun that file only.

## Pin products
Columns: `scod ordz skuz offs` + optional `scrp`. `offs` = minutes after the start. Only a planned session takes pins.
```
lv-plan-shee pins pins.csv
lv-plan-shee pins pins.csv --live
```

## Run the clock
```
lv-plan-shee tick
lv-plan-shee tick --live
lv-plan-shee tick 2026-12-10T12:00:01Z --live
```
`tick` writes the reminder, start, pin and stop events that are due, and marks never-started ended sessions as missed.

## Send events to the host tools
```
lv-plan-shee outb --live
```

## Load receipts
Columns: `scod phas kind refz` + optional `remo time`. phas = `start` or `stop`, kind = `okay` or `fail`.
```
lv-plan-shee trak receipts.csv --live
```

## Look
```
lv-plan-shee stat
lv-plan-shee list --stat wait
lv-plan-shee list --chan tkvn --host linh
lv-plan-shee view ls1
```
Status values: plan · live · done · miss · canc · wait (needs a receipt).

## Cancel a session
```
lv-plan-shee retr ls1 --live
```
A live session gets a stop event. Nothing is ever deleted.

Exit codes: 0 ok · 1 not found · 2 bad input · 3 rows refused · 4 blocked (host overlap, phase not reached, started session, another run, file clash).
