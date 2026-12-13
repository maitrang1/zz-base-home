# Config

## Program
| Item | Value |
|---|---|
| File | `gc-ggcr-webs.exe` (`gc-ggcr-webs` on Linux and macOS) |
| Settings | `aa-conf-main.json` next to the program, or `--conf <file>` | The installed copy in `~/.zz-base-bins` reads the one in the repo app folder.
| Output | lines on screen; state in the data folder |
| Built with | Zig, Chrome DevTools, SQLite |

## Settings
| Name | Does | Default | Allowed |
|---|---|---|---|
| base_urlz_main | Sign-in site | https://accounts.google.com | http(s) URL |
| base_appz_main | Console site | https://console.cloud.google.com | http(s) URL |
| base_docz_main | Cloud Run docs site | https://cloud.google.com/run/docs | http(s) URL |
| base_supp_main | Site for docs search and the support page | https://cloud.google.com | http(s) URL |
| proj_main_name | Your project ID; added to console pages as `?project=` | empty | letters, digits, dot, dash, underscore |
| svce_main_name | One Cloud Run service you own, for `doctor`, `map`, `gaps` | empty | service name |
| data_loca_wind / data_loca_unix | Data folder | tena root of this app | path, `~` ok |
| secr_loca_main | Secret folder | `~/.zz-base-secr/as-apps/in-inte/gc-ggcr-webs` | path |
| brow_exec_path | Chrome path | empty (auto) | path |
| brow_head_mode | Hide the window (headless) | false | true, false |
| sess_keep_dayz | Days to keep your Google login after the window closes (0 = off) | 7 | 0 to 365 |
| sess_keep_host | Sites whose login cookies are kept | ["google.com", "gstatic.com"] | list of site names |
| brow_wind_widt / brow_wind_high | Window size in pixels (0 and 0 = Chrome default) | 400 / 900 | both 0, or both 1 to 10000 |
| brow_wind_scal | Page zoom | 1.0 | 0.25 to 4, or 0 |
| brow_wind_left | Window distance from the left screen edge | 0 | -100 to 10000 |
| brow_time_seco | Page wait | 60 | 1 and up |
| brow_vers_minz | Oldest Chrome | 120 | number |
| type_dely_msec | Gap between keys | [90, 260] | low ≤ high |
| acti_dely_secs | Gap between actions | [2, 9] | low ≤ high |
| mous_step_coun | Mouse steps | 18 | 1 to 200 |
| time_scal_perc | Speed of all waits | 100 | 0 to 1000 |
| rand_seed_numb | Fixed random seed | 0 (random) | number |
| acct_maxx_coun | Most accounts in `user-acct.json` | 1 | 1 to 20 |
| acct_gap_secs | Wait between accounts with `--acct all` (min, max seconds) | [300, 1200] | numbers |
| capz_acct_dayz | Account and project acts per day | 10 | number |
| capz_prod_dayz | Service, job, domain acts per day | 60 | number |
| capz_data_dayz | Data views per day | 300 | number |
| capz_mone_dayz | Money views per day | 5 | number |
| capz_acce_dayz | Role, service account, public or private acts per day | 30 | number |
| capz_sett_dayz | API and budget acts per day | 30 | number |
| capz_help_dayz | Help acts per day | 30 | number |
| quie_hour_rang | Quiet hours, start and end | [0, 0] (off) | 0 to 23 |
| quie_zone_minu | Time zone minutes | 0 | -840 to 840 |
| warm_dayz_coun | Slow start days | 0 (off) | number |
| retr_coun_maxz | Tries per button | 3 | 1 to 10 |
| wait_maxx_minu | Longest wait for you | 30 | 1 and up |
| wait_maxx_secs | Same, in seconds (wins if set) | 0 | number |
| sett_wait_minu | Rest after you finish a check | 15 | number |
| cool_hour_coun | Slow-pace hours after a check | 24 | number |
| cool_perc_caps | Cap percent in slow pace | 50 | 1 to 100 |
| noti_chai_orde | Alert ways | ["toas","file"] | toas, file |
| msgs_keep_days | Days to keep logs | 30 | number |
| logz_body_enab | Log full action text | false | true, false |
| lang_main_code | Language | en | en |
| labl_over | Your own button names | {} | key: list of names |
| path_over | Your own page paths | {} | key: path |
| flow_list | Routines | daily-check, cost-guard | name + jobs |

## Input
Commands and flags: run `gc-ggcr-webs help`. Flags: `--text --to --url --title --price --desc --group --photo --opt --date --time --max --conf --head --yes --live --force --read --json --acct`.

## Output
Lines on screen. Exit code: 0 ok, 1 failed, 2 usage, 3 page changed, 4 blocked.

## Files
| File | What |
|---|---|
| `<data>/acct/<id>/stat/gc-state.db` | State, log, page map, proof levels |
| `<data>/acct/<id>/prof/` | Chrome profile |
| `<data>/acct/<id>/stat/alerts.txt` | Alerts to you |
| `<data>/acct/<id>/stat/map-report.txt` | Last `map` report |
| `<data>/acct/<id>/stat/report`, `backup`, `export`, `snaps` | Support, backup, export, page copies |
| `<secret>/user-acct.json` | Your Google logins (one or many accounts) |
