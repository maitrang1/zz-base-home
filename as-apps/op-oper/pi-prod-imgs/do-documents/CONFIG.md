# Settings
## Program
| Item | Value |
|---|---|
| File | `aa-conf-main.json` in the app folder |
| Run | `zig-out/bin/pi-prod-imgs(.exe) <command>` |
| Output | text, or JSON with `--json` |
| Built with | Zig 0.17.0, SQLite |

## Settings
| Name | Does | Default | Allowed |
|---|---|---|---|
| `data_loca_wind` | Data root on Windows | `E:\.zz-base-part` | a path, up to 300 characters |
| `data_loca_unix` | Data root on Linux and macOS | `~/.zz-base-part` | a path, up to 300 characters |
| `part_iden` | Partner whose data is used | empty (must be set) | letters, digits, `_`, `-` |
| `part_fold` | Partner folder | empty (must be set) | like `a000/b000/c000` |
| `nich_list` | Product kinds | `["cars"]` | 1-20 words, lowercase letters |
| `stat_list` | Car statuses that are looked at | `["draf","redy","live"]` | 1-8 lowercase words |
| `ai_on` | Lets `look --live` call the AI | `false` | `true`, `false` |
| `photo_maxz` | Most photos judged per car; the rest are kept back (`hold`) | `20` | 1-100 |
| `shot_maxz` | Photos sent in one AI call | `10` | 1-20 |
| `bran_bar` | Lowest sureness (percent) to save a brand guess | `80` | 1-100 |
| `modl_bar` | Lowest sureness (percent) to save a model guess | `70` | 1-100 |
| `prompt` | Your own lines added to the AI's instructions (one per line); changing them judges every photo again | `[]` | up to 20 lines, 4000 characters in all |
| `list_maxz` | Rows shown by `list` | `50` | 1-1000 |
| `smar.clau_exec` | The AI program | `claude` | a program name or path |
| `smar.clau_argz` | Its arguments (the prompt goes in on stdin) | `["-p","--safe-mode","--tools","Read","--strict-mcp-config","--no-session-persistence"]` | up to 20 |
| `smar.time_secs` | Seconds to wait for one AI call | `180` | 5-900 |
| `smar.call_maxz` | AI calls per run (`--max` overrides) | `6` | 1-1000 |
| `smar.chai_orde` | Which AI to try, in order. `llam` = the local llama.cpp vision server, `clau` = the Claude Code app. The next one is tried when the first gives no usable answer | `["llam","clau"]` | 1 or 2 of `llam`, `clau`, no repeats |
| `smar.llam_url` | Where the local vision server listens (this computer only) | `http://127.0.0.1:4008` | `http://127.0.0.1:<port>` or `http://localhost:<port>` |
| `smar.llam_secs` | Seconds to wait for one llama call | `300` | 5-1800 |
| `smar.llam_shot` | Photos sent in one call when `llam` is first (replaces `shot_maxz` then) | `4` | 1-20 |

## Input
The joined product DB of `pd-prod-data` (read-only): cars, their photos on disk, and the spec sheet brands and models.

## Output
| Item | Where |
|---|---|
| Verdicts and car summaries | `<partner folder>/op-oper/pi-prod-imgs/data/pi-prod-imgs-<niche>.db` |
| Photo copies for the AI (emptied after each call) | `<partner folder>/op-oper/pi-prod-imgs/data/work/` |
| Run lock | `<partner folder>/op-oper/pi-prod-imgs/data/run-look.lock` |

## For other apps
View `phot_fina`: `hash`, `stat` (`ok`, `doc`, `hold`), `kind`, `over` (a phone number or watermark is on the photo), `scor` (cover score). No row means not judged yet: wait. Only `ok` may be downloaded, posted or used as a cover. View `look_fina`: per car, `bran`, `modl`, `bran_conf`, `modl_conf`, `bdif` and `mdif` (the guess differs from the seller's text), `mixd` (photos of two brands), `cov1` to `cov3` (best cover photo hashes), `nphot`.
