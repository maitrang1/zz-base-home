# How to use db-data-back
Every command below works the same on Windows, Linux and macOS.

## See what would be backed up
```
db-data-back stat
db-data-back runz
```
The second line lists the databases found (first 20; `--json` lists all). Nothing is written.

## Back up today
```
db-data-back runz --live
```
Each database is copied into `back/<yyMMdd>/` with its path kept and checked. Running it again the same day skips what is already there.

## Read the log
```
db-data-back list
db-data-back list --fail --max 20
```
A database that could not be copied (busy, broken) is logged with the reason; the run then ends with exit 1.

## Restore a database
1. Stop the app that uses it.
2. Move the live file aside (into `zz-dele-auto`), then copy `back/<yyMMdd>/<same path>` to its place.

## Old sets
Sets past `keep_sets` (7 by default) move to `zz-dele-auto` with their path kept, until the trash is emptied.

## Exit codes
0 ok · 1 failed (also: a database not backed up) · 2 usage · 4 blocked (another run, data root or trash folder missing, unknown log DB).
