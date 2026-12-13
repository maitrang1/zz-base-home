# CONFIG

## Program
- File: `aa-conf-main.json`, found beside the app (two folders up from the exe) or given with `--conf <file>`. The installed copy in `~/.zz-base-bins` reads the one in the repo app folder.
- Run: `ap-queu-gate help`
- Output: results on screen; with `--live` also lines in `queu-ledg.ndjson` and action files in the data folder.
- Built with: Zig 0.17.0, no extra parts.
- A key the app does not know stops it with exit code 2.

## Settings
| key | default | what it does |
|---|---|---|
| data_dirz_wind / data_dirz_unix | `E:\.zz-base-part\as-apps\se-secu\ap-queu-gate` / `~/.zz-base-part/...` | where the ledger, actions and lock live |
| body_byte_maxz | 262144 | biggest action accepted (bytes, up to 16 MiB) |
| ledg_byte_maxz | 268435456 | ledger file bigger than this = refuse until archived |
| take_secs_maxz | 3600 | how long a yes stays usable before it expires (60..86400 s) |
| appr_list | `["owner"]` | names allowed to call `yes`/`no` |
| kind_list | money, publish, ai_copy, delete | rows below |

## One kind row
| key | example | meaning |
|---|---|---|
| kind_name | `money` | name used with `--kind` |
| ttl_secs | `14400` | how long an ask waits for a decision before it expires (1..604800 s) |
| note | `spend, refund, payout` | shown in `ap-queu-gate kind`, free text |

## Exit codes
| code | HTTP-style meaning |
|---|---|
| exit 0 (ask, yes, no, take, same) | ok |
| exit 2 | bad usage or bad config |
| exit 4 (no_kind, too_big, no_ask, pending, denied, expired, changed, used, done, not_appr, self_appr, wrong_from, key_clash, ledger_bad, locked) | refused, nothing saved |
| exit 1 | other failure |
