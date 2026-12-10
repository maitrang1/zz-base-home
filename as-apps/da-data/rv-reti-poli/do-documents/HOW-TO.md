# How to use rv-reti-poli
Every command below works the same on Windows, Linux and macOS.

## Add a rule
Add an entry to `rule_list` in `aa-conf-main.json` (see CONFIG.md), then check it:
```
rv-reti-poli stat
rv-reti-poli runz --rule old-photos
```
The second line lists up to 20 files per rule that would move. Nothing moves yet.

## Move old files
```
rv-reti-poli runz --live
```
Files go to `zz-dele-auto` with their path kept. A name already taken there gets the date and time added.

## Read the log
```
rv-reti-poli list
rv-reti-poli list --rule old-photos --max 20
```
A file that could not move (busy, changed, another drive) is logged with the reason and stays where it was.

## Get a file back
Move it back from `zz-dele-auto/<data root name>/<same path>` before the trash is emptied.

## Exit codes
0 ok · 1 failed · 2 usage or unknown rule · 4 blocked (another run, trash folder missing, unknown log DB).
