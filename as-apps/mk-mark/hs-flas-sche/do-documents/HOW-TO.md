# HOW-TO
Every write is a practice run unless you add `--live`. Add `--json` for one JSON document.

## Plan deals
File columns (CSV header or JSONL keys): `chan skuz bpri dpri star endz` + optional `note`. Prices are whole VND. Times are ISO UTC (`2026-12-10T12:00:00Z`) or epoch.
```
hs-flas-sche impo deals.csv
hs-flas-sche impo deals.csv --live
```
Exit 3 = some rows were refused: read the errors file, fix, rerun that file only.

## Start and stop on time
```
hs-flas-sche tick
hs-flas-sche tick --live
hs-flas-sche tick 2026-12-10T12:00:01Z --live
```
`tick` starts deals whose start came, stops ended ones, and marks never-started ended deals as missed.

## Send events to the adapters
```
hs-flas-sche outb --live
```

## Load receipts
Columns: `dcod phas kind refz` + optional `remo time`. phas = `start` or `stop`, kind = `okay` or `fail`.
```
hs-flas-sche trak receipts.csv --live
```

## Look
```
hs-flas-sche stat
hs-flas-sche list --stat wait
hs-flas-sche list --chan tkvn --sku abc
hs-flas-sche view fd1
```
Status values: plan · live · done · miss · canc · wait (needs a receipt).

## Cancel a deal
```
hs-flas-sche retr fd1 --live
```
A live deal gets a stop event. Nothing is ever deleted.

Exit codes: 0 ok · 1 not found · 2 bad input · 3 rows refused · 4 blocked (overlap, phase not reached, another run, file clash).
