# Settings

## Program
`fb-face-post` · run: `E:\zz-base-home\as-apps\ch-chat\fb-face-post\zig-out\bin\fb-face-post.exe help` · output: text, or JSON with `--json` · built with Zig and SQLite.

## Settings (aa-conf-main.json)
| Name | Does | Default | Allowed |
|---|---|---|---|
| data_loca_wind, data_loca_unix | data folder root | `E:\.zz-base-part`, `~/.zz-base-part` | path |
| part_list | partners (below) | empty | list |
| fbzz_exez_wind, fbzz_exez_unix | fb-face-webs program | repo program, `fb-face-webs` | path |
| pdzz_exez_wind, pdzz_exez_unix | pd-prod-data program (used by `pick`) | repo program, `pd-prod-data` | path |
| pick_nich | product group `pick` reads | `cars` | letters, digits, `_`, `-` |
| pick_phot_minz | fewest photos on disk a car needs | 3 | 1-30 |
| pick_cool_days | days before a sent car can be picked again (0 = no wait) | 14 | 0-365 |
| pick_scan_maxz | most cars `pick` checks, best rank first | 200 | 1-1000 |
| tool_secs | longest wait for one post, seconds | 900 | 10-3600 |
| run_maxz | posts per live run | 3 | 1-20 |
| gap_secs_minz, gap_secs_maxz | pause between posts, seconds | 60, 180 | 0-3600 |
| rest_mins | wait after a block | 60 | 0-1440 |
| tick_maxz | groups ticked in one listing | 10 | 1-20 |
| media_maxz | files per post | 10 | 1-30 |
| media_mbyt_maxz | largest file, MB | 100 | 1-1024 |
| text_maxz | longest text, bytes | 8000 | 1-20000 |
| utcz_mins | your time zone, minutes from UTC | 420 | -720 to 840 |
| list_maxz | rows shown | 50 | 1-1000 |

Each partner in `part_list`: `iden` (partner id) · `fold` (like `a000/b000/c000`) · `acct` (one fb-face-webs account, empty = main) · `page_url` · `loca` (Marketplace location) · `regi` (your region).

## Input
- Text file, UTF-8.
- Media: jpg, jpeg, png, gif, mp4, mov (Marketplace: images only). Separate with commas; no commas in file names.
- `grou-list.json`: `url`, `name`, `tags`, `regi`.

## Output and files
- `fb-face-post.db`: what was posted.
- `run-post.lock`: there while a live run is active.
