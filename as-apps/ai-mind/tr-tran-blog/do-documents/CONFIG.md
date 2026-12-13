# tr-tran-blog settings and files

## Program
- File: `~/zz-base-home/as-apps/ai-mind/tr-tran-blog/zig-out/bin/tr-tran-blog` (Windows: `.exe`)
- Settings file: `aa-conf-main.json`, next to the program or one or two folders up. `--conf <file>` picks another. A missing file means the defaults below. The installed copy in `~/.zz-base-bins` reads the one in the repo app folder.
- Built with: Zig 0.17.0. The model runs in `funcs/server.py` (Python, CTranslate2, NLLB-200).
- Exit codes: 0 ok · 1 failed · 2 wrong use or bad settings · 3 findings · 4 another run is active.

## Commands
| Command | Does | Writes |
|---|---|---|
| `stat` | server up or down, counts | nothing |
| `tran --slug s` | translates a post | only with `--live` |
| `chek --slug s` | lists damage per language | nothing |

Flags: `--slug <post>` · `--lang <code>` · `--limit <n>` · `--skip-have` · `--site <folder>` · `--live` · `--dry-run` (default) · `--json` (stat, chek) · `--conf <file>` · `--help`.

## Settings
| Name | Does | Default | Allowed |
|---|---|---|---|
| data_dirz_wind | data folder on Windows | `E:\.zz-base-part\as-apps\ai-mind\tr-tran-blog` | any path |
| data_dirz_unix | data folder on Linux and macOS | `~/.zz-base-part/as-apps/ai-mind/tr-tran-blog` | any path, `~` allowed |
| site_dirz_wind | site folder on Windows | `E:\zz-base-home\as-apps\ws-webs\zz-zown-dcom` | any path |
| site_dirz_unix | site folder on Linux and macOS | `~/zz-base-home/as-apps/ws-webs/zz-zown-dcom` | any path |
| serv_urlz | the translate server | `http://127.0.0.1:8000` | `http://127.0.0.1:<port>` or `http://localhost:<port>`, no trailing `/` |
| reqs_tmom | wait for one reply, ms | 180000 | 1000 to 1800000 |
| reqs_trys | tries per piece | 3 | 1 to 10 |
| glos_name | glossary file name in the data folder | glossary-of-terms.json | a file name |
| skip_lang | codes never translated | en | language codes |
| sour_flor | source language code | eng_Latn | a FLORES-200 code |

## Files
| Path | What |
|---|---|
| `<site>/source/blogs/<post>.md` | the English post, read only |
| `<site>/source/docs/langs.json` | the language list |
| `<site>/source/blogs-i18n/<lang>/<post>.md` | the translations |
| `<data>/glossary-of-terms.json` | optional fixes per language |
| `<data>/zz-dele-auto/` | replaced translations, never deleted |
| `<data>/run.lock` | present only while a run writes |
| `funcs/server.py` · `funcs/requirements.txt` | the model server and its parts |

## Server contract
`GET /health` answers 200. `POST /translate` takes `{"text","source","target"}` and answers `{"translation"}`. Codes are FLORES-200 (for example `vie_Latn`).
