# CONFIG
## Program
File: `bp-busi-prof.exe` · run: `bp-busi-prof <command>` · output: text lines, or one JSON document with `--json` · built with Zig 0.17.0.
Commands: status · offers · post · ledg · sett · help.
## Settings (aa-conf-main.json)
An unknown name stops the program with exit 2.
| name | does | default | allowed |
|---|---|---|---|
| data_dirz_wind / data_dirz_unix | folder for offers, record, outbox | `E:\.zz-base-home-tena\as-apps\mk-mark\bp-busi-prof` / `~/.zz-base-home-tena/...` | any folder |
| secr_loca_main | folder holding oauth.json | `~/.zz-base-home-secr/as-apps/mk-mark/bp-busi-prof` | any folder |
| vend_pick_main | where posts go | outb | outb (files) or gbpz (Google) |
| gbpz_apiz_urlz | Google API address | https://mybusiness.googleapis.com | web address |
| gbpz_toke_urlz | Google token address | https://oauth2.googleapis.com/token | web address |
| loca_list | your places: keyz, acct, loca | empty | keyz without `:` or `/` |
| offe_file_namz | offers file name | offers.json | plain file name |
| ledg_file_namz | record file name | ledger.ndj | plain file name |
| outb_dire_namz | outbox folder name | outb | plain folder name |
| zone_offs_mins | minutes from UTC | 420 | -840 to 840 |
| wind_star_hour | first hour posts may go out | 8 | 0-23, below the end |
| wind_endz_hour | hour posts stop (not included) | 21 | 1-24 |
| posz_dayz_maxz | posts per place per day | 1 | 0 or more (0 = never post) |
| posz_wekz_maxz | posts per place in 7 days | 3 | 0 or more |
| text_byte_maxz | longest post text, bytes | 1500 | 1-1500 |
| titl_byte_maxz | longest title, bytes | 58 | 1-58 |
| bans_list | banned claims, any letter case | 8 phrases | any words |
| time_secs | wait for Google, seconds | 30 | 1-600 |
| list_rows_dflt | rows `ledg` shows | 20 | 1 or more |
## Input
offers.json in the data folder. Fields per offer: idzz · loca · kind · titl · text · star · endz · acti · urlz · code · term · lang.
## Output
Text lines on screen or JSON. Files in the data folder: ledger.ndj (record), outb/ (saved posts), bpro.lock (while a live run is active).
