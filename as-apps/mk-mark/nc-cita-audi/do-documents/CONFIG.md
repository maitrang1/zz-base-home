# CONFIG
Settings live in `aa-conf-main.json` in the app folder. A missing key uses its default. An unknown key stops the run (exit 2). Pass another file with `--conf`.

## Settings
| Name | Does | Default | Allowed |
|---|---|---|---|
| `data_dirz_wind` | data folder on Windows | `E:\.zz-base-home-tena\as-apps\mk-mark\nc-cita-audi` | any path |
| `data_dirz_unix` | data folder on Linux and macOS | `~/.zz-base-home-tena/as-apps/mk-mark/nc-cita-audi` | any path |
| `fetc_pick_main` | where a page comes from | `file` | `file` (saved pages) or `http` (own GET) |
| `cite_file_namz` | citations file name | `cites.json` | a file name |
| `page_dire_namz` | saved-pages folder name | `pages` | a folder name |
| `hist_file_namz` | audit history name | `audit.ndj` | a file name |
| `user_agen_text` | sent as User-Agent in http mode | `Mozilla/5.0 (compatible; nc-cita-audi/0.1; NAP check)` | printable text, 1-200 bytes |
| `page_runz_maxz` | pages actually fetched per run, http mode | 40 | 1 to 500 |
| `cite_rows_maxz` | citation rows allowed | 200 | 1 to 2000 |
| `pace_medi_mill` | typical wait between calls to one host, ms | 6000 | between `pace_mill_minz` and `pace_mill_maxz` |
| `pace_mill_minz` | shortest wait, ms | 3000 | 1000 and up |
| `pace_mill_maxz` | longest wait, ms | 30000 | up to 600000 |
| `time_secs` | wait for an answer, seconds | 30 | 1 to 600 |
| `name_simi_minz` | word-overlap %% to call a name "near" | 80 | 1 to 100 |
| `addr_simi_minz` | word-overlap %% to call an address "near" | 80 | 1 to 100 |
| `abbr_list` | short forms expanded before comparing (q, p, tp, hcm, ...) | Vietnamese admin short forms | list of `{from, into}` |
| `site_list` | per-site page rules | empty | list of `{site, host, rule_list}` |
| `zone_offs_mins` | your time zone, minutes from UTC | 420 | -840 to 840 |
| `list_rows_dflt` | rows shown by `hist` | 20 | 1 and up |

## Citations file (`cites.json`)
| Field | Does |
|---|---|
| `nap_list[].loca` | your own key for the business |
| `nap_list[].name` / `addr` / `phon` | what the listing should say |
| `nap_list[].webs` | optional, must be `https://` |
| `cite_list[].loca` | must match a `nap_list` key |
| `cite_list[].site` | your own key for the directory |
| `cite_list[].urlz` | the full link to the listing page |

## Site rule (`site_list[].rule_list[]`)
| Field | Does |
|---|---|
| `fiel` | which field this rule finds: `name`, `addr` or `phon` |
| `befo` | the text right before the value |
| `aftr` | the text right after the value (leave out to stop at the next tag) |

## Commands
| Command | Does |
|---|---|
| `status` | health, no network |
| `cites` | check the citations file |
| `audit [--only loca] [--site s] [--live]` | compare listings with the wanted NAP |
| `repo` | score per business and the fix list, from history |
| `hist [--limit n]` | past checks |

Flags for all: `--json` (one JSON answer), `--conf file`.
Exit codes: 0 ok · 1 failed · 2 usage · 3 mismatch or bad citation rows · 4 blocked (a site stopped us, or the lock is held).

## Files
| File | Where | What |
|---|---|---|
| `cites.json` | data folder | your businesses and citations (you write it) |
| `pages/<loca>-<site>.html` | data folder | saved pages, file mode (you save them) |
| `audit.ndj` | data folder | every check, one line each; only grows |
| `ncit.lock` | data folder | exists only while a live run is going |
