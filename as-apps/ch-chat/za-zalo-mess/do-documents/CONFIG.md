# CONFIG: za-zalo-mess

## Program
File `aa-conf-main.json` in the app folder (found up to 2 folders above the exe). Missing file = defaults. An unknown key stops the program. Run `E:\zz-base-home\as-apps\ch-chat\za-zalo-mess\zig-out\bin\za-zalo-mess.exe help` for commands. Built with Zig 0.17.0.

## Settings
| name | does | default | allowed |
|---|---|---|---|
| data_loca_wind | tenant data root on Windows (the partner folder is made inside it) | `E:\.zz-base-part` | any path |
| data_loca_unix | tenant data root on Linux and macOS | `~/.zz-base-part` | any path, `~` = home |
| part_iden | partner id (the `pa_...` id from `pn-part-dire`); names the partner folder | empty (must be set before any command except `help`) | letters, digits, `_`, `-`, up to 100 |
| part_fold | the partner shard folder from `pn-part-dire view <email>` (`fold`); sits between `pn-part-data` and the partner id | empty (must be set) | exactly `aNNN/bNNN/cNNN` (3 digits each), never changes for a partner |
| acct_list | your Zalo accounts, one 4-character alias each (never a phone number) | `["a001"]` | 1 to 16 aliases of 4 lowercase letters or digits, no repeats |
| prof_dirz_path | base folder for the Chrome profiles, one subfolder per account (empty = `prof` in the partner folder; use a short path if Windows paths get too long) | empty | any path |
| brow_exec_path | Chrome or Edge program (empty = find it) | empty | file path |
| brow_head_mode | true = no window (headless). Not advised on a real account: a headless Chrome says `HeadlessChrome` in its user agent. Park the window with `brow_wind_left` instead | false | true, false |
| brow_wind_widt / brow_wind_high | window size, both or neither | 400 / 800 | 0 to 10000 |
| brow_wind_scal | page zoom, 0 = off | 0.8 | 0.25 to 4 |
| brow_wind_left | window left edge. `watch` with a value below -100 parks the window off-screen (use -32000); `login`, `probe`, `shape` and `backfill` then still show it at -7 | -7 | -32000 to 10000 |
| brow_time_secs | wait for Chrome and the page | 60 | 1 and up |
| zalo_page_urlz | page to open | `https://chat.zalo.me/` | https, or http://127.0.0.1 for tests |
| logi_wait_secs | how long `login` waits for the QR scan | 300 | 1 and up |
| chek_gaps_secs | wait between checks, random in this range (also sets when a left-over lock counts as stale: 3 times the max + 60 s) | [180, 300] | [5 and up, max not below min] |
| chek_deadl_mins | `watch` ends after this many minutes, 0 = never; the hub starts a fresh Chrome after it | 720 | 0 and up |
| msgs_page_maxz | messages read per page | 60 | 1 to 500 |
| fill_conv_maxz | chats handled per first sync or backfill run | 20 | 1 and up |
| fill_page_maxz | messages per chat per backfill run | 200 | 1 to 5000 |
| name_edit_maxz | name-only updates (a new `edit` line each) per run | 500 | 1 to 5000 |
| fill_gaps_secs | wait between chats in backfill | [2, 6] | [1 and up, max not below min] |
| fail_strk_maxz | bad rounds in a row before `watch` stops | 3 | 1 to 20 |
| halt_word_list | words in a popup or page title that stop the run | lock, captcha, logged-in-elsewhere phrases | list of non-empty words |
| rand_seed_fixd | test only | 0 | must be 0 |

## Input
Zalo Web page in the app's own Chrome profile (one profile per account).

## Output
Database `data/st-mess-rawz.db` (SQLite, schema version 2). It is the only output: tables `thre` (chats), `mess` (latest version of each message), `medi` (media links `urlz`, `thum`, `name`, `size`, `mime`, `dura`; links only, nothing is downloaded), `vers` (append-only log, one line per new, edited or recalled version; `rowi` only grows, so a reader keeps the last `rowi` it saw) and `metz` (small notes). Every row is keyed by account. Exit codes 0 ok · 1 failed · 2 usage · 3 finding · 4 blocked.

## Files
Everything sits in one partner folder: `<data root>/pn-part-data/<part_fold>/<part_iden>/APPs-zzOWN.com/ch-chat/za-zalo-mess/`
`prof/<acct>/` Chrome profile per account · `data/st-mess-rawz.db` · `data/lock.txt` · `data/stop.flag` · `data/consent.txt`. Other apps may read the database on the same PC, read-only. Never upload or share `prof/` or `data/`.
