# CONFIG

## Program
- File: `vi-text-clea` (`vi-text-clea.exe` on Windows)
- Run: `vi-text-clea <command> [flags]` · `vi-text-clea help`
- Commands: `stat` · `clea` · `chek` · `bulk` · `sync [--nich <id>]` · `freq [--nich <id> [--gate]]` · `revi --nich <id>`
- Niche flag: `--nich <id>` (4 lowercase letters, like `cars`) picks one niche named in `nich_list`. There is no default niche and no built-in one. `sync` without it fills the all-text database. `revi` needs it.
- Output: text on screen, or one JSON document with `--json`. Exit 0 ok · 1 failed · 2 wrong use (also: `part_iden` / `part_fold` not set for `sync`; `--nich` missing for `revi`; a niche not in `nich_list`; `revi` for a niche that has no AI audit) · 3 finding (`chek` would change the text, or `bulk` met a line that is not JSON) · 4 blocked (out file exists, another run is active; for `sync`: Zalo store missing, unknown store version, store rebuilt, our database unusable, or a setting changed since the database was built).
- Built with: Zig 0.17.0 (nothing else).

## Settings
Put `aa-conf-main.json` next to the exe (or pass `--conf <file>`). A missing file means the defaults below. An unknown name stops the program. The installed copy in `~/.zz-base-bins` reads the one in the repo app folder.
| Name | Does | Default | Allowed |
|---|---|---|---|
| data_dirz_wind | Data folder on Windows (holds `run.lock` during a live `bulk`) | `E:\.zz-base-part\as-apps\ai-mind\vi-text-clea` | any path, `~` ok |
| data_dirz_unix | Data folder on Linux and macOS | `~/.zz-base-part/as-apps/ai-mind/vi-text-clea` | any path, `~` ok |
| utf8_keep | Keep a bad byte as the replacement mark (�) instead of dropping it | false | true, false |
| mojb_enab | Repair broken letters like "Ä‘Æ°á»£c" | true | true, false |
| char_enab | Fix odd characters (full-width, hidden, odd spaces, line ends) | true | true, false |
| comp_enab | Join a letter and its separate marks into one letter | true | true, false |
| tone_styl | Where the tone mark goes in hòa / hoà, khỏe / khoẻ, thủy / thuỷ | new | new, old, none |
| stre_minz | Shrink a letter repeated this many times or more to one | 3 | 0 (off), 3-100 |
| punc_maxz | Most copies of a repeated mark (!!! ???) | 3 | 0 (off), 1-100 |
| teen_enab | Expand short forms (ko, dc, lh) | true | true, false |
| teen_skip | Built-in short forms to leave alone (case does not matter) | [] | list of words |
| teen_file | Your own short forms (JSON `{"word": "full form"}`) | "" (none) | file path, `~` ok |
| teen_rows_maxz | Most rows in your file | 5000 | 1-100000 |
| spac_enab | Squeeze spaces, trim lines, cap blank lines | true | true, false |
| line_keep | Most line breaks in a row | 2 | 1-100 |
| text_byte_maxz | Biggest text for `clea` and `chek`, in bytes | 1048576 | 1-1073741824 |
| file_byte_maxz | Biggest file for `bulk`, in bytes | 268435456 | 1-1073741824 |
| bulk_fiel_srcz | Field `bulk` reads | text | letters, digits, `_` |
| bulk_fiel_dest | Field `bulk` writes (must differ from the one it reads) | text_clea | letters, digits, `_` |
| data_loca_wind | Data root on Windows (partner folders sit under it) | `E:\.zz-base-part` | any path, `~` ok |
| data_loca_unix | Data root on Linux and macOS | `~/.zz-base-part` | any path, `~` ok |
| part_iden | Partner id for `sync` and `freq` (empty = sync off) | "" | letters, digits, `_`, `-`, up to 100 |
| part_fold | Partner folder code, like `a123/b456/c789` | "" | `aNNN/bNNN/cNNN` |
| sync_batch | Messages per saved batch in `sync --live` | 500 | 1-100000 |
| freq_topz | Most short forms `freq` prints | 100 | 1-1000 |
| nich_list | The niches, one object per 4-letter id: `{"cars": {"thre": [...], "word": [...], "priv": {...}, "teen": "..."}}`. Each field is below. Empty = no niche (nothing built in). The old `cars_thre`, `cars_words`, `cars_teen_file`, `cars_priv` are gone: an old file stops the program (move them into `nich_list.cars`) | {} | up to 50 niches |
| nich_list.<id>.thre | Only these Zalo thread ids (empty = every thread). A niche needs `thre` or `word` | [] | up to 200 ids, each up to 200 bytes |
| nich_list.<id>.word | Keep a message only if it holds one of these words or phrases (empty = no word limit). Case does not matter. Accents matter only when both the list word and the text have them ("bán" hits "ban" and "BÁN", not "bạn" or "bàn"); only a letter next to a word blocks a hit ("50000km" hits km) | [] | up to 200 words, each up to 64 bytes |
| nich_list.<id>.word_newz | Words added to `word` later. Same matching, but changing this list never blocks an existing database. Only messages that arrive after the change are checked. Text is matched after cleaning, so write the full form ("sản xuất", not "sx"). Needs a non-empty `word` | [] (shipped for cars: ["sản xuất"]) | up to 200 words, each up to 64 bytes |
| nich_list.<id>.teen | Extra short forms for this niche only (same JSON as `teen_file`) | "" (none) | file path, `~` ok |
| nich_list.<id>.priv | Private codes of one Zalo sender, `{"<sender id>": ["kb", "tts"]}`. Those codes stay in the text as typed and are not listed as unknown for that sender in `freq --nich` | {} (none) | up to 200 senders, each up to 200 codes of up to 64 bytes |
| revi_enab | `revi --nich cars --live` runs only when `true`. | false | true, false |
| revi_chai_orde | AI tools in call order; the next one is tried when one fails. `clau` = Claude Code CLI, `llam` = llama.cpp. | ["clau","llam"] | 1-2 of clau, llam |
| revi_clau_exec · revi_clau_argz | The Claude command and its arguments. The prompt goes in on stdin (no tools, no saved session). | claude · ["-p","--output-format","json","--tools","","--strict-mcp-config","--no-session-persistence"] | up to 64 arguments, each up to 1024 bytes |
| revi_llam_exec · revi_llam_argz | The llama.cpp command; `{p}` in the arguments is replaced by the prompt. | llama-cli · ["-p","{p}","-n","1500","--no-display-prompt"] | same |
| revi_time_secs | Seconds one AI call may run | 180 | 5-3600 |
| revi_batc_rows | Messages per AI call | 10 | 1-50 |
| revi_rows_maxz | Most messages asked per run (shipped: 10 = one AI call per scheduled run, so a slow AI cannot hold the job chain for long) | 50 | 1-10000 |
| revi_call_dayz | Most AI calls per day (the run stops with `capped`) | 48 | 1-10000 |

## Short forms built in
ko · hok · hem · k · dc · đc · vs · bth · mn · mng · ae · sdt · sđt · đt · lh · stk · ib · inb · bnh · ntn · j · gj · z · r · wa · wá · cx · thik · bik · đag · dag · trc · nhg · nma · ngta · cty · oke · okie · okê. One-letter ones (k j z r) stay when a number is right before them ("350 k").

## Input
- `clea`, `chek`: one of `--text`, `--in <file>`, `--in -` (stdin). UTF-8 text.
- `bulk`: `--in <file>` with one JSON object per line, `--out <new file>`.
- `sync`, `freq`: the Zalo store `<data_loca>/pn-part-data/<part_fold>/<part_iden>/APPs-zzOWN.com/ch-chat/za-zalo-mess/data/st-mess-rawz.db` (opened read-only, store version 2, same PC).

## Output
- `clea`: the cleaned text. `--json`: `text`, `changed`, `steps`.
- `bulk`: a new file; a count line (`--json`: `lines`, `cleaned`, `unchanged`, `nofield`, `bad`, `blank`, `dry_run`, `out`).
- `sync`: a count line `dry-run|live | all|<niche id> | lines N kept N recl N empty N gate N big N changed N [ext N warn N, niche only] | rowi A > B | out <db>` (`--json`: `prof`, `live`, `lines`, `kept`, `recl`, `skip_empty`, `skip_gate`, `skip_big`, `changed`, `ext`, `warn` (niche only), `from_rowi`, `to_rowi`, `out`).
- `revi`: a count line `dry-run|live | revi | rows N cands N cache N sent N fill N rej N miss N fail N calls N[ capped] cost X.XXXX | out <db>` `calls` = AI calls made today (a dry-run shows the day so far). (`--json`: `rows`, `cands`, `cache`, `sent`, `fill`, `rej`, `miss`, `fail`, `calls`, `capped`, `cost_u` (millionths of a USD), `aiv`, `out`). Exit 1 when a call failed, 2 when `revi_enab` is false for `--live`, 4 when the niche database is missing or older than schema 3. Only the `cars` niche has an AI audit; any other niche gives exit 2 ("no AI audit for this niche").
- `freq`: a header line, then one `abbreviation count` line per short form (`--json`: `rows`, `top`). `freq --nich <id>` counts only that niche's messages and skips its `priv` codes. `freq --nich <id> --gate`: the same layout, but the words of the niche's thread messages that its `word` list misses (3-16 letters, no accents), to tune `nich_list.<id>.word`.

## Files
| File | Where | Holds |
|---|---|---|
| `aa-conf-main.json` | next to the exe | the settings above |
| `run.lock` | data folder | exists only while a live `bulk` runs |
| `<out>.part` | next to `--out` | the file while it is written; renamed at the end |
| `te-text-clea.db` | partner folder, `.../ai-mind/vi-text-clea/data/` | cleaned messages (table `text`), our place in the Zalo store and the settings fingerprint (`metz`) |
| `te-text-clea-cars.db` | same folder | the same, car messages only, plus `extr`: one row per car message with the fields found: `pric_publ`, `pric_priv` (VND), `km` + `km_unit` (`km` or `mile`), `year`, `gear` (AT, MT, CVT), `ton_kg`, `vol_l`, `warn` (why a field was left empty: `price_multi`, `price_range`, `km_multi`, `km_range`, `year_multi`, `gear_multi`, `ton_multi`, `ton_range`, `vol_multi`, `vol_range`) |
| `te-text-clea-<id>.db` | same folder | one per other niche (`bike`, `hous`, `tech`, `elec`, `inte`, ...): the same, that niche's messages only, schema 3, plus `extr` with `pric_publ`, `pric_priv` and `warn` (`price_multi`, `price_range`) only. More fields come later, from real messages |
| `run.lock` | same folder | exists only while a live `sync` runs |
| `revi/run.lock` | data folder next to the databases | exists only while a live `revi` runs |
A database belongs to one niche: its `metz` keeps the niche id, and a run for another niche exits 4 instead of using it. Cars database, schema 4, also holds `extr_ai` (what the AI filled), `revi_cach` (answers by text hash) and the view `extr_fina` (rules value first, else the AI value, column `src`). Before 0.5.1 the table `text` and the view `extr_fina` had older names ([UPDATE](UPDATE.md)): the first live run renames them, rows kept.
