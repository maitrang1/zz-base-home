# CONFIG

## Program
| | |
|---|---|
| Name | ls-kocz-mast |
| Exe | `zig-out\bin\ls-kocz-mast.exe` |
| Config file | `aa-conf-main.json`, next to the exe or given with `--conf` | The installed copy in `~/.zz-base-bins` reads the one in the repo app folder.
| Data folder | see Data folder below |

## Settings
| Key | Default | Meaning |
|---|---|---|
| data_dirz_wind | `E:\.zz-base-part\as-apps\sa-sale\ls-kocz-mast` | Data folder on Windows |
| data_dirz_unix | `~/.zz-base-part/as-apps/sa-sale/ls-kocz-mast` | Data folder on Linux/macOS |
| busy_msec | 5000 | How long to wait for the db lock before giving up |
| sqli_sync_mode | FULL | SQLite durability mode |
| impo_batc_rows | 1000 | Rows per commit while importing a file |
| impo_rows_maxz | 2000000 | Most rows one import file may have |
| impo_errs_maxz | 10000 | Most refused rows kept in the errors file |
| impo_file_maxz | 536870912 | Largest import file accepted (bytes, 512 MB) |
| text_byte_maxz | 4096 | Longest note/link/text field accepted |
| list_rows_dflt | 50 | Rows shown by `list` with no `--limit` |
| list_rows_maxz | 1000 | Most rows `list` may return |
| plat_list | tiktok, facebook, instagram, youtube, xiaohongshu | Allowed platforms |
| tier_list | tiny, nano, micr, midz, macr, mega | Allowed creator tiers |
| fee_maxz | 1000000000000 | Largest deal fee accepted |
| dlvr_maxz | 1000 | Largest deliverable count accepted |
| dues_days_dflt | 30 | Window for `dues` with no `--days` |
| hist_rows_view | 20 | Status-history rows shown by `view` |
| inbx_dirz_wind | kf-kocz-find, sd-kocz-ship, cd-kocz-issu outbox folders (Windows paths) | Where `inbx` reads upstream events from with no path given |
| inbx_dirz_unix | same, as Linux/macOS paths | Same, non-Windows |
| outb_dirz | outbox | Subfolder where `outb` writes event files |
| outb_evnt_maxz | 1000 | Most events written to one outbox file |

Check `inbx_dirz_wind`/`inbx_dirz_unix` point at where `kf-kocz-find`, `sd-kocz-ship` and `cd-kocz-issu` actually write their outbox files before the first real `inbx --live` run — a wrong path is reported as missing, not an error, and the other sources still run.

## Data folder
`mast.db` (SQLite, WAL) and `mast.lock` (run lock) live directly in the data folder. `outbox/` holds the event files this app writes for the next cell. `kocz-<id>.errs.txt`, `deal-<id>.errs.txt` and `inbx-<id>.errs.txt` hold refused rows or lines from the matching `--live` run, named by that run's id. Nothing in this folder is ever deleted by the app.
