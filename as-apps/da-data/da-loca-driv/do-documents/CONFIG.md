# da-loca-driv settings

## Program
| | |
|---|---|
| File | `da-loca-driv.exe` (Windows) · `da-loca-driv` (Linux, macOS) |
| Run | `da-loca-driv <command> [flags]` |
| Output | Your files in Google Drive under the top folder `gdri_fold_namz` (shipped: `pn-part-data/`); a status line or one JSON document |
| Settings file | `aa-conf-main.json` beside the program, or `--conf <file>` | The installed copy in `~/.zz-base-bins` reads the one in the repo app folder.

A setting name the program does not know stops it with `unknown config key`.

## Settings
| Name | Does | Default | Allowed |
|---|---|---|---|
| secr_loca_main | vault folder for your Google keys and login | `~/.zz-base-secr/as-apps/da-data/da-loca-driv` | a folder |
| data_loca_wind · data_loca_unix | where the program keeps its list of sent files (Windows · others) | `E:\.zz-base-part\as-apps\da-data\da-loca-driv` · `~/.zz-base-part/as-apps/da-data/da-loca-driv` | a folder |
| srcs_list | your folders (see below) | one folder `share` | list |
| gdri_clie_idzz | Google client id (or save it in `id-clie-gdri-iden.txt`) | empty | text |
| gdri_apiz_urlz · shee_apiz_urlz | Google Drive · Sheets address | `https://www.googleapis.com` · `https://sheets.googleapis.com` | https address |
| gdri_auth_urlz · gdri_toke_urlz | Google sign-in addresses | Google's | https address |
| gdri_fold_namz | top folder name in your Drive | `zzOWN-share` (the shipped file sets `pn-part-data`, the partner tree) | name without `/` |
| auth_open_mode | open the browser by itself for `auth` | true | true, false |
| auth_port_main | local port for the sign-in reply (0 = any free) | 0 | 0, 1024-65535 |
| auth_wait_secs | how long `auth` waits for you | 300 | 1 or more |
| chun_size_byte | piece size for big files | 8388608 (8 MB) | multiple of 262144, up to 64 MB |
| tabl_maxx_byte | biggest table made into a Sheet | 20971520 (20 MB) | 1 KB-100 MB |
| conv_maxx_byte | biggest office or Markdown file made into a Google file | 52428800 (50 MB) | 1 KB-100 MB |
| shee_cell_maxz | most cells in one Sheet | 5000000 | 1-10000000 |
| shee_batc_byte | size of one Sheet write | 1500000 | 65536-4000000 |
| shee_gapp_msec | pause between Sheet calls | 1100 | 0-60000 |
| sync_file_maxz · sync_byte_maxz | most files · bytes sent in one run | 200 · 2147483648 (2 GB) | 1-100000 · 1048576 or more |
| dele_stop_perc · dele_stop_minz | hold removals when this % and at least this many files vanish at once | 50 · 10 | 1-100 · 0 or more |
| quie_wait_secs | skip files changed in the last N seconds (still being written) | 30 | 0-3600 |
| junk_name_list | names never sent (`*` and `?` allowed) | `.*` `~$*` `*.tmp` `*.part` `*.crdownload` `*.partial` `Thumbs.db` `desktop.ini` `zz-dele-auto` | list of patterns |
| shar_mail_noti | email people when you share with them | false | true, false |
| quot_stop_perc | stop when your Drive is this full | 95 | 50-100 |
| retr_coun_maxz · retr_back_msec | tries per call · first wait between tries | 3 · 1000 | 1-9 · 100 or more |
| time_secs | longest wait for one Google reply | 120 | 1 or more |
| rand_seed_fixd | test setting, keep 0 | 0 | 0 |

### One folder in `srcs_list`
| Name | Does | Default | Allowed |
|---|---|---|---|
| namz | folder name in Drive | (required) | name up to 200 characters, `/` for sub folders; not `zz-dele-auto`, not inside another source |
| dirz_wind · dirz_unix | the folder on this computer (Windows · others) | (required) | a folder |
| conv_mode | make tables and office files into Google files | auto | auto, none |
| shar_mode | who can open it | priv | priv, link, mail |
| shar_root | the Drive folder that gets the sharing, so several sources share one folder | empty (the source's own folder) | the start of `namz`, whole folders only, such as `a000/b000/c000/pa_x/APPs-zzOWN.com/ch-chat` for `namz` `a000/b000/c000/pa_x/APPs-zzOWN.com/ch-chat/za-zalo-mess/ndjs`. A partner config would share at `…/APPs-zzOWN.com`, so one share covers every app of a partner (the shipped config has one database view source, private). Google refuses a share on a folder that holds more than 5 levels of folders, so the app shares this folder first, while it is still shallow; everything added later is shared with it. When you move `shar_root`, the grant left on the old folder is removed after the new one works |
| mail_list | emails that can open it (with `mail`) | empty | emails |
| colz_text | column names always kept as text | empty | names |
| view_list | turns the source into a **database view source**: only the listed views become Sheets, no file in the folder is ever uploaded. `[]` still means a view source | not set (folder source) | list, needs `conv_mode` `auto` |

### One view in `view_list`
| Name | Does | Default | Allowed |
|---|---|---|---|
| file | SQLite database inside the source folder | (required) | file name, no folders |
| view | view (or table) to read | (required) | name |
| name | Sheet name in Drive | (required) | file-safe name, unique in the source |
| cols | the only columns sent, in this order | (required) | names |
| sort | column to order the rows by | empty (the view's own order) | a column name |

Example:
```json
{"namz":"cars/lists","dirz_wind":"E:\\data","dirz_unix":"~/data","shar_mode":"mail","mail_list":["a@b.com"],
"view_list":[{"file":"shop.db","view":"prod_fina","name":"Stock","cols":["prod_publ","bran","modl"],"sort":"prod_publ"}]}
```
- The database is opened read-only. Rename or reshape columns with an SQL view.
- No rows, a wrong column, a missing database or over `shee_cell_maxz` / `tabl_maxx_byte`: the old Sheet stays as it is, with a warning (exit 3).
- A view taken out of `view_list` moves its Sheet to `zz-dele-auto`.
- A folder source may not cover a view source's folder (nothing is sent).
- Keep the `view_list` key: a source without it is a folder source again and uploads every file, the database too.

## Input
Every file in your folders except junk names. Tables: `.csv` `.tsv` `.ndj` `.ndjson` `.jsonl` (UTF-8). Made into Google files: `.xlsx` `.xls` `.ods` `.docx` `.doc` `.odt` `.rtf` `.md` `.pptx` `.ppt` `.odp`.

## Output
In Drive: `<gdri_fold_namz>/<namz>/<your sub folders>/<file>`. Removed files: `<gdri_fold_namz>/zz-dele-auto/<namz>/...`. Sheets and Google files lose the extension in their name.

## Files
| File | Where | What |
|---|---|---|
| `id-clie-gdri-iden.txt` · `sk-clie-gdri-secr.txt` | vault | Google client id · secret (you make them) |
| `au-toke-gdri.json` | vault | your saved login (made by `auth`) |
| `index.db` | data folder | list of sent files and their Drive ids |
| `driv.lock` | data folder | stops two runs at once |
