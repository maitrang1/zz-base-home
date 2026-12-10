# HOW-TO
Every write is a practice run unless you add `--live`. Add `--json` for one JSON document.

## 1. Ask people
Columns: `cont chan kind camp` + optional `note`. kind = `photo`, `video`, `text` or `review`.
```
ug-cust-coll impo asks.csv
ug-cust-coll impo asks.csv --live
```
Exit 3 = some rows were refused: read the errors file, fix, rerun that file only.

## 2. Record the written permission
Columns: `rcod scop proof` + optional `expr` (end of permission). `proof` is the id of the written proof (for example the cn-cons-ledg record).
```
ug-cust-coll cons consent.csv --live
```

## 3. Record the received file
Columns: `rcod path hash` + optional `size`. hash = sha256 in hex.
```
ug-cust-coll recv assets.csv --live
```

## 4. Decide
```
ug-cust-coll appr ug1 --live
ug-cust-coll rjct ug2 --live
ug-cust-coll deny ug3 --live
```
`appr` needs a live permission and a received file, and writes one use event.

## 5. Revoke or expire
```
ug-cust-coll retr ug1 --live
ug-cust-coll expi --live
ug-cust-coll expi 2027-12-03T08:00:00Z --live
```
An approved asset gets one stop event, so the adapters take it down.

## 6. Send events, load receipts
```
ug-cust-coll outb --live
ug-cust-coll trak receipts.csv --live
```
Receipt columns: `rcod phas kind refz` + optional `remo time`. phas = `send`, `use` or `stop`; kind = `okay` or `fail`.

## Look
```
ug-cust-coll stat
ug-cust-coll list --stat wait
ug-cust-coll list --chan zalo --camp tet --cont pn:1
ug-cust-coll view ug1
```
Status values: ask · deny · cons · recv · appr · rjct · revk · wait (needs a receipt).

Exit codes: 0 ok · 1 not found · 2 bad input · 3 rows refused · 4 blocked (state does not fit, consent expired, another run, file clash).
