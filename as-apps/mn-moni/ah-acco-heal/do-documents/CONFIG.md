# CONFIG

## Program
- Settings file: `aa-conf-main.json`, found beside the app (two folders up from the exe) or given with `--conf <file>`. The installed copy in `~/.zz-base-bins` reads the one in the repo app folder.
- Data folder files: `acco-snap.json` (latest line per account), `heal-outb.ndjson` (alert events), `heal.lock` (while a `--live` run works). Account names and ids live only here, never in the code folder.
- Run: `ah-acco-heal help`
- Built with: Zig 0.17.0, no extra parts.
- A key the app does not know stops it with exit code 2.
- No settings file found: it warns on screen and uses the defaults below.

## Settings (`aa-conf-main.json`)
| name | does | default | allowed |
|---|---|---|---|
| data_dirz_wind | data folder (Windows) | `E:\.zz-base-part\as-apps\mn-moni\ah-acco-heal` | any path |
| data_dirz_unix | data folder (Linux, macOS) | `~/.zz-base-part/as-apps/mn-moni/ah-acco-heal` | any path, `~` ok |
| snap_byte_maxz | largest account-line file accepted, in bytes | 4194304 | 1 to 67108864 |
| stat_byte_maxz | largest `acco-snap.json` | 8388608 | 4096 to 67108864 |
| outb_byte_maxz | alert file size limit; past it live runs stop (exit 4) | 52428800 | 4096 or more |
| acco_maxz | most accounts watched | 500 | 1 to 100000 |
| tzzz_minu | time zone for card expiry days, minutes from UTC | 420 (Vietnam) | -720 to 840 |
| snap_maxz_hour | an account line older than this is critical | 26 | 0 (off) to 720 |
| capz_warn_pcnt | spending at this % of the limit warns (at the limit = critical) | 80 | 0 (off) to 99 |
| fund_warn_dayz | prepaid money lasting fewer days warns | 3 | 0 (off) to 365 |
| fund_crit_dayz | prepaid money lasting fewer days is critical | 1 | 0 (off) to `fund_warn_dayz` |
| card_warn_dayz | card expiring within N days warns (expired is always critical) | 30 | 0 (off) to 365 |
| admi_minz | fewer admins warns | 2 | 0 (off) to 10 |
| disa_crit_coun | this many disapproved ads is critical (1 or more warns) | 5 | 0 (never critical) or more |
| remi_hour | remind about an open alert after N hours | 24 | 0 (never) to 720 |
These numbers are a first draft. Check them yourself.

## Account line (one per account, JSON lines)
| field | needed | means |
|---|---|---|
| plat | yes | platform: 1-20 of a-z 0-9 _ - (`meta`, `google`, `tiktok`) |
| acco | yes | account id on that platform, max 80 bytes |
| stat | yes | `active` `disabled` `closed` `unsettled` `review` `grace` `pending` `limited` |
| name | no | your name for the account, max 120 bytes |
| ts_ms | no | when the line was read, Unix milliseconds; missing = load time |
| spen_capz · spen_amou | no | account spending limit and spent so far (same unit; limit 0 = no limit) |
| fund_left · dail_spen | no | prepaid money left and average daily spend (same unit) |
| card_expi | no | card expiry `YYYY-MM` |
| paym_fail | no | `true` when the last payment failed |
| admi_coun | no | number of admins |
| owne_busi | no | `false` when the account belongs to a person's profile |
| veri_okay | no | `false` when the business is not verified |
| ads_disa · ads_limi | no | number of disapproved ads, ads with limited delivery |
A missing field skips its check. Numbers may be sent as strings ("1000"). Any other field stops the load.
Platform words to `stat`: Meta 1 active, 2 disabled, 3 unsettled, 7 review, 8 or 100 pending, 9 grace, 101 closed; Google ENABLED active, SUSPENDED disabled, CANCELED or CLOSED closed; TikTok: map its status the same way.
Example:
```
{"plat":"meta","acco":"act_123","name":"Shop main","stat":"active","ts_ms":1796378550000,"spen_capz":"1000000","spen_amou":"850000","card_expi":"2027-03","admi_coun":2,"owne_busi":true,"veri_okay":true,"ads_disa":0}
{"plat":"google","acco":"123-456-7890","name":"Search","stat":"disabled","paym_fail":true}
```

## Alert line (`heal-outb.ndjson`, read with `outb`)
`seq` · `ts_ms` · `run` · `evnt` (rais esca down remi clea) · `plat` · `acco` · `name` · `kind` (the finding) · `sevr` (warn, crit) · `valu` (short detail).
