# CONFIG

## Program
- File: `aa-conf-main.json`, found beside the app (two folders up from the exe) or given with `--conf <file>`. The installed copy in `~/.zz-base-bins` reads the one in the repo app folder.
- Run: `wh-sign-recv help`
- Output: results on screen; with `--live` also lines in `recv-ledg.ndjson` and body files in the data folder.
- Built with: Zig 0.17.0, no extra parts.
- A key the app does not know stops it with exit code 2.

## Settings
| key | default | what it does |
|---|---|---|
| data_dirz_wind / data_dirz_unix | `E:\.zz-base-part\as-apps\ws-webs\wh-sign-recv` / `~/.zz-base-part/...` | where events and bodies are saved |
| secr_dirz_wind / secr_dirz_unix | `~\.zz-base-secr\as-apps\ws-webs\wh-sign-recv` | where key files live |
| body_byte_maxz | 1048576 | biggest body accepted (bytes, up to 16 MiB) |
| skew_secs_maxz | 300 | how old or new a signed time may be (seconds) |
| ledg_byte_maxz | 268435456 | event file bigger than this = refuse until archived |
| keep_body | true | save each body under `body\` |
| src_list | github, meta, stripe, generic | the services, one row each |

## One service row
| key | example | meaning |
|---|---|---|
| src_name | `github` | name used with `--src` |
| sign_head | `X-Hub-Signature-256` | header holding the signature |
| sign_algo | `sha256` | `sha256` or `sha512` |
| sign_enco | `hex` | `hex` or `base64` |
| sign_pref | `sha256=` | text before the signature (Stripe: `v1=`) |
| sign_tmpl | `{body}` | what was signed; Stripe: `{time}.{body}` |
| time_head | `X-Timestamp` | header with the signed time (empty = none) |
| time_pref | `t=` | the time inside the signature header instead |
| id_head | `X-GitHub-Delivery` | header with a unique delivery id (empty = body hash) |
| evnt_name | `github.hook` | event name written on each saved row |
| secr_file | empty | key file name; empty = `<src_name>.key` |

## Answers for the front
| code | HTTP |
|---|---|
| exit 0 (ack, dupe) | 200 |
| no_src | 404 |
| too_big | 413 |
| bad_sign | 401 |
| bad_time, stale, bad_id | 400 |
| no_key, ledger_bad, locked | 503 |
