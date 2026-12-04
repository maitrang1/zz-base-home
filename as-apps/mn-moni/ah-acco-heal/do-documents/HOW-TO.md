# HOW-TO

Short name used below: `ah-acco-heal` = `E:\zz-base-home\as-apps\mn-moni\ah-acco-heal\zig-out\bin\ah-acco-heal.exe`

## See the setup
```
ah-acco-heal stat
```
It shows the data folder, how many accounts are loaded and how many alerts are open.

## Load account lines
1. Write one line per ad account in a file (format in [CONFIG](CONFIG.md)). Copy the numbers from Ads Manager, or let a platform tool write the file.
2. Try it first (saves nothing):
```
ah-acco-heal load --file C:\path\snap.jsonl
```
3. Save it:
```
ah-acco-heal load --file C:\path\snap.jsonl --live
```
A wrong line stops the whole load and names the line number. Nothing is half loaded. A line older than the one already saved for that account is skipped.

## Check health
```
ah-acco-heal chek
```
Add `--plat meta` or `--acco act_123` to check only some accounts.
To check a file without saving anything: `ah-acco-heal chek --file C:pathsnap.jsonl` (no alerts are written).
| finding | means | severity |
|---|---|---|
| snap_old | the account line is older than `snap_maxz_hour` | critical |
| acco_disabled · acco_unsettled | account disabled, or payment unsettled | critical |
| acco_review · acco_grace · acco_pending · acco_limited | under review, grace period, pending, limited | warning |
| acco_closed | closed (nothing else is checked) | warning |
| paym_fail | the last payment failed | critical |
| spen_capz | spending at `capz_warn_pcnt`% of the limit (warning) or at the limit (critical) | warning / critical |
| fund_lowz | prepaid money lasts under `fund_warn_dayz` days (warning), under `fund_crit_dayz` or 0 left (critical) | warning / critical |
| card_expi | card expires within `card_warn_dayz` days (warning) or has expired (critical) | warning / critical |
| ads_disa | disapproved ads (critical from `disa_crit_coun`) | warning / critical |
| ads_limi | ads with limited delivery | warning |
| admi_lowz | fewer admins than `admi_minz` | warning |
| owne_pers | the account belongs to a person's profile, not the business | warning |
| veri_miss | the business is not verified | warning |

## Save alerts
```
ah-acco-heal chek --live
```
Each new problem is saved once as an event: `rais` (new), `esca` (worse), `down` (better), `remi` (still there after `remi_hour`), `clea` (fixed). Read them:
```
ah-acco-heal outb --after 0
```
A tool that sends you messages keeps the last `seq` it read and asks with `--after <seq>`.

## Stop watching an account
```
ah-acco-heal drop --plat meta --acco act_123 --live
```
Its open alerts are cleared first, then it is removed. Do this for an account you no longer use, or its old line turns critical after 26 hours.

## Get JSON
Add `--json` to any command. You get one JSON document with `ok`, `cmd`, `exit`.

## Errors
| Message | Fix |
|---|---|
| bad snapshot file | fix the line named on screen (format in [CONFIG](CONFIG.md)); nothing was loaded |
| bad usage | a flag is missing or wrong; `drop` needs `--plat` and `--acco`; `--live` works only with load, drop, chek |
| bad config | fix the key named in the message |
| another run is active | wait for the other `--live` run to end |
| state unreadable | check `acco-snap.json` and `heal-outb.ndjson` in the data folder; if the outbox is full, move it aside by hand |
Exit codes: 0 ok · 1 fail · 2 usage · 3 a critical finding · 4 blocked state (lock, state, outbox).

## Hand-tasks for the owner
1. Approve or edit the thresholds in `aa-conf-main.json` (see [CONFIG](CONFIG.md)).
2. Write a first `snap.jsonl` from Ads Manager and load it, until a platform tool writes it for you.
