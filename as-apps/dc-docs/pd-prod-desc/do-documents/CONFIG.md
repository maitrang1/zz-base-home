# CONFIG
File: `aa-conf-main.json` beside the app (or `--conf <file>`). The installed copy in `~/.zz-base-bins` reads the one in the repo app folder (`E:/zz-base-home` on Windows, `~/zz-base-home` elsewhere). An unknown key stops the app.

## Program
| key | default | meaning |
|---|---|---|
| data_loca_wind / data_loca_unix | `E:\.zz-base-part` / `~/.zz-base-part` | data root on Windows / other OS |
| part_iden / part_fold | empty | partner id and folder (copy from pm-prod-mast) |
| draf_maxz | 500 | products written per run at most (1-100000) |
| list_maxz | 50 | rows `list` shows by default (1-1000) |

## AI rewrite (`rewr_call`)
| key | default | meaning |
|---|---|---|
| enab | false | turns command `rewr` on |
| scrb_enab | false | turns the AI check of command `scrb` on (same tools below; needs `ai_chek` in the partner file too) |
| runz / dayz | 2 / 100 | AI calls per run (1-100) / per day (1-10000) |
| time_secs | 120 | time limit per call (10-600) |
| tryz / gap_secs | 2 / 15 | calls per tool when one fails (1-5) / wait between them in seconds (0-120) |
| tool_list | `["clau","llam"]` | tools tried in order |
| clau_exec / clau_argz | `claude` + safe-mode flags | Claude Code CLI; the prompt goes on stdin |
| llam_exec / llam_argz | empty (off) | llama.cpp program and its arguments (`{p}` = prompt) |

### Partner file
`<partner>/dc-docs/pd-prod-desc/data/aa-conf-main.json`, per partner. `rewr` (and `draf` and `chek`, which read saved AI answers) use the AI only when `enab` is true here **and** in the app file above. No file = off. Unknown keys and other settings are refused.
| key | default | meaning |
|---|---|---|
| rewr_call.enab | false | this partner gets AI rewrites (needs the app `enab` too) |
| rewr_call.runz | app value | AI calls per run for this partner (1-100) |
| rewr_call.dayz | app value | AI calls per day for this partner (1-10000) |
| cont_line | none | this partner's contact line (one line, up to 120 bytes). It replaces the niche `cont_line` of the app file, so keep phone numbers here and out of the app file. `desc-edit.json` still beats it |
| scrb.enab | false | command `scrb` runs for this partner |
| scrb.ai_chek | false | one AI yes/no check per car (needs `rewr_call.scrb_enab` in the app file, or `scrb` stops with a config error) |
| scrb.pool | the partner itself | `pa_..:a000/b000/c000`: whose `pd-prod-data` joined DB `scrb` reads (`scrb --from` beats it for one run) |
| scrb.sort | false | only the cars the partner's own `pp-prod-part` sort kept (view `memb_fina` in `pp-prod-part-<nich>.db`); no sort DB = `scrb` stops (exit 4) |

`scrb` saves into `pd-prod-desc-scrb-<niche>.db` in the partner data folder (table `scrb`: code, state ok or held, why, text). Private: never copy it into a public place.

Prompts: `tt-titl-rewr.txt`, `de-desc-rewr.txt` (app folder; the same name in the partner data folder wins). Hand edits: `desc-edit.json` in the partner data folder (see HOW-TO.md).

## Niche settings
`nich_list.<id>` (id = 4 lowercase letters, e.g. `cars`).
| key | default | meaning |
|---|---|---|
| stat_list | `["draf","redy"]` | pm statuses that get copy |
| chan_list | none (1-20 needed) | channels, see below |
| name_map | empty | lowercase word → shown text (brand, model), e.g. `"cx5": "CX-5"`, `"vfe34": "VFe34"` (letters + digits not listed = upper case: `vf8` = `VF8`) |
| cont_line | empty | the shop's contact line, slot `{cont}` |
| cont_pick | `false` | `true` = the last caption line (price, contact, code) is one of 80 built-in patterns (`ru-cont-mauz.zig`), one per car, filled by the app, no AI. A `cont_line` written as `label: number` also gets one of 6 labels per car (`Zalo/Gọi` `Gọi/Zalo` `Zalo/Call` `Call/Zalo` `Zalo/Phone` `Gọi/Phone`). Turning it on writes a new version of every car's copy. `pp-prod-part desc` reads any line that holds the car code and a price |
| pric_none | `Liên hệ` | shown in captions and scripts when there is no asking price |
| titl_none | `Liên_Hệ` | the same for titles (no space, so it stays one word) |
| trim_none | `Base` | the title word when a real sheet's trim cannot be written (Vietnamese, or only gear and engine words) |
| gear_mapz | empty | sheet gear code → title abbreviation, e.g. `"auto": "AT"` (keys lowercase; a code not listed = no gear in the title) |
| fuel_mapz | empty | sheet fuel code → title word, e.g. `"gaso": "xăng"` (a code not listed, e.g. `elec`, = no fuel word; `plug` is listed as `hybrid`) |
| gear_capz | empty | sheet gear code → caption words, e.g. `"auto": "tự động AT"`, `"cvt": "tự động vô cấp CVT"` (keys lowercase; a code not listed = the clause is dropped) |
| body_capz / orig_capz | empty | sheet body (`suv`, `mpv` ...) and origin (`impo`, `dome`) code → caption words |
| driv_capz | empty | sheet drive code (`fwd` `rwd` `awd` `4wd`) → caption words, e.g. `"4wd": "2 cầu (4WD)"` |
| driv_4wdz | empty | `brand|model` of the sheet (lowercase, up to 200) → the 4wd words of that model (`2 cầu, có gài cầu (4WD)` or `2 cầu, toàn thời gian (4WD)`); a model not listed gets `driv_capz.4wd` |
| pino_capz | empty | `rent` / `own` → caption words (`thuê pin` / `mua pin`) for slot `{pinv}` |
| xtra_list | empty (up to 500 rows) | facts taken from the post text: `[slot, shown, trigger...]`, triggers in lowercase; slots `colr owne hist pain opts regi tyre plac inte engz tryz newz zinx safe good spar inew warr insu chrg vatz serv city regy` (colour, owner, service history, paint, features, registration, tyres, plate region, interior colour, original engine, test allowed, near-new, untouched car, no crash or flood, no faults, unused spare, new interior, maker warranty, body insurance, free charging, VAT, seller services, viewing city, first registration). A trigger turned down ("không ...", "... 95%") is skipped; two different values = none, except `opts` `engz` `safe` `serv` `good`; a longer phrase holding the shorter one wins |
| pitc_dupl | empty | up to 500 rows `["our phrase", "seller wording", ...]`: when the pitch holds a seller wording, our phrase is left out; the seller's words stay whole |
| pitc_drop | empty (no pitch) | up to 500 words or word groups; a seller clause holding one is never shown in slot `{pitc}` (the seller's own words). Clauses with a digit or `@` are always dropped |
| clai_drop | empty (off) | up to 500 claim phrases, whole words, any case: cut from the title; a caption line or seller clause holding one is left out. The product still gets copy. Write accented and plain spellings |
| info_priv | empty (off) | data never shown in public: `sell_name sell_phon sell_pho2 sell_iden sell_addr sell_mapz sell_webs gara_name gara_phon gara_pho2 zalo_grou list_link plat_numb vinz_numb pric_priv pric_mark comm_note`. Phone, link, plate and chassis numbers are cut from titles and captions; the other items are never read at all. `cont_line` stays |
| word_bill / word_mill | `tỷ` / `triệu` | price words |

Channel `chan_list.<id>` (4 lowercase letters). One channel now: `shor` = every small post (Facebook post, group, profile, Zalo, Marketplace ...). Each product gets a title and a caption; there is no script. Keys: `titl`, `titl_elec` (title of an electric car), `capt`, `capt_elec` (caption of an electric car; the sheet's fuel is `elec`; empty = `capt`), `titl_maxz` (10-500), `capt_maxz` (50-10000) in characters. `scri` and `scri_maxz` are still accepted but unused (always empty). Slots: `{bran} {modl} {year} {kmzz} {pric} {gear} {code} {cont}` and the sheet slots `{trim} {fuel} {engn} {seat} {vanz} {pino} {batt} {body} {driv} {orig} {pinv}`, and the `xtra_list` slots `{newz} {zinx} {safe} {good} {spar} {inew} {warr} {insu} {chrg} {vatz} {serv} {city} {regy} {pitc} {colr} {owne} {hist} {pain} {opts} {regi} {tyre} {plac} {inte} {engz} {tryz}`.
- Caption engine: a sentence ends at `. `, a clause at `, `. A clause with an empty slot is dropped; a sentence with no clause left is dropped; a line with no sentence left is dropped. Clauses join with `, ` and a sentence that ended with a dot gets it back; the last piece (`{cont}`) has no dot. The first letter of a sentence is capitalized only when it starts with template text (never a code). A sentence that contains the title is cut. Slot values are put in after the split, so a value with a comma never splits. Each template line is one paragraph, parted by a blank line; over `capt_maxz` the text before the last paragraph is shortened.
- Caption words: `{gear}` = `gear_capz` (the sheet; with no sheet the seller's AT MT CVT DCT AMT), `{pric}` = `799 triệu`, `{kmzz}` = `39.000 km` (dropped with no km), `{driv}` = `driv_capz` or `driv_4wdz`, `{pinv}` = `pino_capz` (`rent` only when the sheet says `leased`, else `own`: never dropped), `{body}` `body_capz`, `{orig}` `orig_capz`. `{trim}` `{engn}` `{seat}` `{batt}` follow the title rules.
- Removing a channel from `chan_list` (e.g. the old `long`) marks its current rows `drop` on the next run (rows and history kept, event `copy_drop`).
- Title: a part between spaces with an empty slot is dropped (`{engn}L`, `{seat}Chỗ`, `Odo{vanz}V`, `{pino}_{batt}kWh` each go whole). `titl_elec` = the title of an electric car (the sheet's fuel is `elec`); empty = `titl`.
- In a title `{gear}` = the sheet's abbreviation (`gear_mapz`), `{pric}` = `799Triệu` or `3.799Tỷ` (unit glued; the title writes its fuel, version, own/rent and price words in Title Case, and a Vietnamese version name as `trim_none`) and `{vanz}` = odo in 10.000 km (`3.9`); captions keep the long words.
- Title slot rules: `{trim}` the product's own trim, else a non-"base" sheet's, else dropped · `{engn}` `#.#` litres (cc is converted), 0.6-8.0 · `{seat}` 2-60 · `{batt}` kWh `#.#`, 10.0-299.9 · `{pino}` `rent` (sheet `leased`) or `own`, unknown = `own` · `{vanz}` km ÷ 10.000 rounded up to `#.#`, no km = the odo part is dropped · `{pric}` rounded up to a whole triệu, 1 tỷ or more = `#.###tỷ`, no price = `titl_none`. `{trim} {pino} {pric}` are never dropped; `{gear} {fuel} {engn} {seat} {batt} {vanz}` drop when there is nothing valid. `{trim}` is cleaned: a Vietnamese (non-ASCII) trim = `trim_none`; gear words, engine sizes and the model words are cut out.

## Files
Our DB: `<data root>/pn-part-data/<fold>/<part>/APPs-zzOWN.com/dc-docs/pd-prod-desc/data/pd-prod-desc-<id>.db` + `run-copy.lock` while a live run is active. Sources (read-only): `.../op-oper/pm-prod-mast/data/pm-prod-mast-<id>.db` and the shared spec sheets `<data root>/as-apps/op-oper/pt-prod-temp/pt-prod-temp-<id>.db` (not per partner; missing = titles without sheet values, one warn line).
