# CONFIG

## Program
- File: `aa-conf-main.json`, found beside the app (two folders up from the exe) or given with `--conf <file>`. The installed copy in `~/.zz-base-bins` reads the one in the repo app folder.
- Run: `tm-hour-gate help`
- Output: results on screen; with `--live` (on `mark`) also a line in `hour-ledg.ndjson` in the data folder.
- Built with: Zig 0.17.0, no extra parts.
- A key the app does not know stops it with exit code 2.

## Settings
| key | default | what it does |
|---|---|---|
| data_dirz_wind / data_dirz_unix | `E:\.zz-base-part\as-apps\se-secu\tm-hour-gate` / `~/.zz-base-part/...` | where the ledger and lock live |
| ledg_byte_maxz | 268435456 | ledger file bigger than this = refuse until archived |
| chan_list | zalo_oa, messenger, email | rows below |

## One channel row
| key | example | meaning |
|---|---|---|
| chan_name | `zalo_oa` | name used with `--chan` |
| open_hour | `8` | send-hours window opens at this local hour (0-23) |
| close_hour | `21` | window closes at this hour; if less than `open_hour` the window wraps past midnight |
| tzof_mins | `420` | minutes east of UTC used to compute the channel's local hour (420 = UTC+7, Vietnam) |
| cap_count | `3` | at or over this many marks inside the window = refused |
| cap_dayz | `7` | the rolling window length, in days, that `cap_count` applies to |

## Exit codes
| code | meaning |
|---|---|
| exit 0 (`chek` allowed, a live or dry-run `mark`) | ok |
| exit 2 | bad usage, bad config, or an unknown channel name |
| exit 3 (`outside_hours`, `cap_hit`) | refused by the gate, nothing written |
| exit 4 (`ledger_bad`, `locked`) | blocked: damaged/oversize ledger or another run holds the lock |
| exit 1 | other failure |
