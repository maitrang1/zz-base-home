# CONFIG: zl-zalo-mess-read

## Program
File `aa-conf-main.json` in the app folder (found up to 2 folders above the exe). Missing file = defaults. An unknown key stops the program. Run `E:\zz-base-home\as-apps\ch-chat\zl-zalo-mess-read\zig-out\bin\zl-zalo-mess-read.exe help` for commands. Built with Zig 0.17.0.

## Settings
| name | does | default | allowed |
|---|---|---|---|
| data_loca_wind | data folder on Windows | `E:\.zz-base-home-tena\as-apps\ch-chat\zl-zalo-mess-read` | any path |
| data_loca_unix | data folder on Linux and macOS | `~/.zz-base-home-tena/as-apps/ch-chat/zl-zalo-mess-read` | any path, `~` = home |
| outb_dirz_path | outbox folder (empty = `outb` in the data folder) | empty | any path |
| brow_exec_path | Chrome or Edge program (empty = find it) | empty | file path |
| brow_head_mode | true = no window (headless) | false | true, false |
| brow_wind_widt / brow_wind_high | window size, both or neither | 0 / 0 | 0 to 10000 |
| brow_wind_scal | page zoom, 0 = off | 0 | 0.25 to 4 |
| brow_wind_left | window left edge | 0 | -100 to 10000 |
| brow_time_secs | wait for Chrome and the page | 60 | 1 and up |
| zalo_page_urlz | page to open | `https://chat.zalo.me/` | https, or http://127.0.0.1 for tests |
| logi_wait_secs | how long `login` waits for the QR scan | 300 | 1 and up |
| chek_gaps_secs | wait between checks, random in this range | [20, 60] | [5 and up, max not below min] |
| chek_deadl_mins | `watch` ends after this many minutes, 0 = never | 0 | 0 and up |
| msgs_page_maxz | messages read per page | 60 | 1 to 500 |
| fill_conv_maxz | chats handled per first sync or backfill run | 20 | 1 and up |
| fill_page_maxz | messages per chat per backfill run | 200 | 1 to 5000 |
| fill_gaps_secs | wait between chats in backfill | [2, 6] | [1 and up, max not below min] |
| seal_msgs_minz | write a file when a chat has this many new lines | 50 | 1 and up |
| seal_wait_mins | or when its oldest new line is this old | 30 | 1 and up |
| seal_file_maxz | most lines in one file | 2000 | seal_msgs_minz to 20000 |
| fail_strk_maxz | bad rounds in a row before `watch` stops | 3 | 1 to 20 |
| halt_word_list | words in a popup or page title that stop the run | lock, captcha, logged-in-elsewhere phrases | list of non-empty words |
| rand_seed_fixd | test only | 0 | must be 0 |

## Input
Zalo Web page in the app's own Chrome profile.

## Output
Database `stat/mess.db`, outbox files `<yyyymm>-<thread>-<seq>.ndj` (one JSON message per line), exit codes 0 ok · 1 failed · 2 usage · 3 finding · 4 blocked.

## Files
`prof/` Chrome profile · `stat/mess.db` · `stat/lock.txt` · `stat/stop.flag` · `stat/consent.txt` · `outb/`. All under the data folder.
