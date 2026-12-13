# CONFIG

## Program
- Settings file: `aa-conf-main.json`, found beside the app (two folders up from the exe) or given with `--conf <file>`. The installed copy in `~/.zz-base-bins` reads the one in the repo app folder.
- Campaign file: `camp-term.json` in the data folder (your business data, never in the code folder).
- Run: `lw-disc-chec help`
- Built with: Zig 0.17.0, no extra parts.
- A key the app does not know stops it with exit code 2 (both files).
- No settings file found: it warns on screen and uses the defaults below.

## Settings (`aa-conf-main.json`)
| name | does | default | allowed |
|---|---|---|---|
| data_dirz_wind | data folder (Windows) | `E:\.zz-base-part\as-apps\se-secu\lw-disc-chec` | any path |
| data_dirz_unix | data folder (Linux, macOS) | `~/.zz-base-part/as-apps/se-secu/lw-disc-chec` | any path, `~` ok |
| text_byte_maxz | longest caption accepted, in bytes | 65536 | 1 to 1048576 |
| ledg_byte_maxz | ledger size limit; past it live runs stop (exit 4) | 52428800 | 4096 or more |
| disc_head_maxz | the disclosure must fully sit in the first N characters | 125 | 0 (anywhere) to 65536 |
| tzzz_minu | time zone for "today" when `--date` is not given, minutes from UTC | 420 (Vietnam) | -720 to 840 |
| negw_maxz | how many words before a disclosure a negation word cancels it | 2 | 0 (off) to 5 |
| disc_list | phrases that count as a disclosure | 11 phrases | 1 to 100, each 1 to 80 bytes, unique after folding |
| nega_list | phrases that deny the ad anywhere in the caption (fail) | 9 phrases | 0 to 100, never equal to a disclosure |
| negw_list | single words that cancel a disclosure just after them | 11 words | 0 to 100, one word each, never equal to a disclosure |
Default `disc_list`: #ad · #ads · #sponsored · #quangcao · #taitro · #hoptacquangcao · quảng cáo · tài trợ · hợp tác quảng cáo · paid partnership · sponsored.
Default `nega_list`: #notsponsored · #notanad · #nonsponsored · #khongquangcao · #khongphaiquangcao · no sponsorship · không nhận tiền · tự bỏ tiền · not paid.
Default `negw_list`: không · ko · k · hông · chẳng · chả · chưa · not · no · non · never.
These lists are a first draft: the law says "disclose", not a fixed word. Check them yourself.

## Campaign file (`camp-term.json`)
```
{"camp_list":[
{"camp":"tet26","must_list":["@zzown","#zzowntet","LINH10"],"bann_list":["brandx"],"plat_list":["tiktok","facebook"],"date_from":"2026-01-10","date_till":"2026-02-10","note":"Tet deal"},
{"camp":"open"}
]}
```
| name | does | default | allowed |
|---|---|---|---|
| camp | campaign id used with `--camp` | none (required) | 1 to 40 of a-z 0-9 - _, unique |
| must_list | tags, @mentions, codes or words the caption must hold | empty | up to 100, each 1 to 300 bytes |
| bann_list | names that must not appear (also as #tag or @mention) | empty | up to 100, never equal to a must phrase |
| plat_list | allowed platforms; empty = any | empty | lowercase a-z 0-9 - _, up to 20 bytes each |
| date_from / date_till | campaign dates, both days included; empty = open | empty | YYYY-MM-DD, from not after till |
| note | your note | empty | up to 200 bytes |
An @mention must match exactly: `@zzown` is not met by `zzown`, `@zzown_vn` or `@zzown.vn`. A plain word (`brandx`) also matches `#brandx` and `@brandx`.

## Output
Verdict on screen (or JSON with `--json`). Ledger lines only with `--live`.

## Files
| file | in | what |
|---|---|---|
| aa-conf-main.json | app folder | settings and lists |
| camp-term.json | data folder | your campaigns (you write it) |
| disc-ledg.ndjson | data folder | ledger, one line per live check, never rotated |
| disc.lock | data folder | exists only during a live run |
