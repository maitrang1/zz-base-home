# How to use ax-aler-dedu
Every command below works the same on Windows, Linux and macOS.

## Make the alerts
```
hb-apps-stat runz --live
ax-aler-dedu runz --live
```
Run it right after the health board. Each run reads only the board's new changes.

## See incidents
```
ax-aler-dedu list --stat open
ax-aler-dedu show 3
```
`show` prints the incident and every alert made for it (wait, ready or skipped).

## Read the ready alerts (for a sender)
View `aler_fina` in `ax-aler-dedu.db` lists ready alerts in order.

## Tune it
`dbnc_mins` (wait before the first alert), `esca_mins` (reminder), `quie_from` / `quie_toto` (quiet hours) in `aa-conf-main.json` (see CONFIG.md).

## Exit codes
0 ok · 1 failed · 2 usage or incident not found · 4 blocked (another run, health board DB missing or unknown).
