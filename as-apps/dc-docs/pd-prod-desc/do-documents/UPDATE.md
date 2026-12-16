# UPDATE

## 2026-12-16 (0.21.0)
1. Changed: when an AI call fails, the same tool is asked once more after `gap_secs` (15 s) in the same run (`tryz`, 2 calls). Before, the car waited for the next hub pass (about 9 minutes).
2. Changed: the shipped `aa-conf-main.json` sets `rewr_call.runz` to 3 (was 1): a burst of cars no longer waits one pass per car.

## 2026-12-16 (0.20.0)
1. Changed: `scrb` no longer cuts a car's text to 3 paragraphs; the whole text stays. Saved copies are redone (rule version 4).

## 2026-12-16 (0.19.0)
1. New: `scrb --from pa_..:aNNN/bNNN/cNNN` picks whose cars `scrb` reads for this run. It beats `scrb.pool` in the partner file.

## 2026-12-15 (0.18.1)
1. Changed: `scrb` adds the partner's `cont_line` as the last line of the last paragraph, never as a new paragraph. Saved copies are redone on the next `scrb --live`.

## 2026-12-15 (0.18.0)
1. Changed: scrub rules. Plate lines (`BKS`, `biển số`) are cut. Prices are never touched, the `Giá thu` line stays. At most 3 paragraphs stay, then the partner line. Saved copies are redone (rule version 2).
2. New: partner file key `scrb.sort`. `scrb` works only on the cars the partner's own `pp-prod-part` sort kept. No sort result = it stops with exit 4.

## 2026-12-15 (0.17.0)
1. New: command `scrb`. For one partner it turns each ready car's own seller text into a private, scrubbed copy: contact and address lines, the seller's name, phones, links, plates and chassis numbers are cut, one AI yes/no check looks for what is left, and the partner's own contact line is added. Off unless the partner file turns it on. Saved in `pd-prod-desc-scrb-<niche>.db`.
2. New: the partner file can hold `cont_line`. It replaces the niche contact line, so no phone number has to live in the app settings. Move yours there before you clear the app one.
3. New: app setting `rewr_call.scrb_enab` (off) for the `scrb` AI check.

## 2026-12-15 (0.16.0)
1. New: the AI rewrite is switched on per partner. It runs only when `rewr_call.enab` is true in the app settings and in the partner's own `data/aa-conf-main.json`. That file can also set its own `runz` and `dayz`.
2. Changed: a partner with no such file gets no AI rewrite, even when the app switch is on. A partner that already had AI copies needs the file.

## 2026-12-15 (0.15.0)
1. New: `rewr` lets AI rewrite titles and descriptions (off until you turn it on), with your own prompt files.
2. New: edit one partner's titles, descriptions and contact line in `desc-edit.json`.
3. Changed: no AI label line on AI-written captions; the `rewr_call.labe` setting is gone.

## 2026-12-14 (0.14.0)
- New: `--pool pa_..:aNNN/bNNN/cNNN` runs on that partner's data; every other setting stays the same.

## 2026-12-12 (0.13.2)
1. A caption no longer says the same thing twice: when the seller's own line already covers a fact (service history, no accidents, spare tire, colour), it appears once.

## 2026-12-12 (0.13.1)
1. The seller's lines in a caption read cleanly: each is its own sentence, stray "+" marks are gone, and a repeated gearbox line is left out.

## 2026-12-12 (0.13.0)
1. Claims stay out of your copy: the new `clai_drop` list in the settings (100%, số 1, #1, chữa khỏi ...). Only the words or the line go; every product still gets copy.

## 2026-12-12 (new name)
1. The program is now `pd-prod-desc` (was `de-desc-gene`); its job is still `desc-cars`. Your copies and past versions carry over.
2. The installed copy finds its settings by itself.

## 2026-12-12 (0.12.0)
1. The AI rewrite is gone: no `copy_call` setting, no `ai_on` on a channel, no AI counts in `stat` and `draf`, no source word in `list` and `show`.
2. The copy is rule text only. Old settings files that still hold `copy_call` or `ai_on` are refused: remove those keys.
3. The database lost its AI columns and its AI history lines (a backup of the old file was kept); the current copy is unchanged.

## 2026-12-11 (0.11.2)
1. A seller's `->` or `=>` no longer leaves a stray mark at the start of a line.
2. Equipment the seller already names is no longer listed a second time.

## 2026-12-11 (settings)
1. Posts may say "cam kết" again: the claim check no longer blocks it.

## 2026-12-10 (new name)
1. The program is now `de-desc-gene` (was `sc-scri-writ`), and its job is `desc-cars`. Your copies and past versions carry over.

## 2026-12-10 (0.11.1)
1. A very long caption is shortened before the price line, which always stays.
2. After an update, a copy whose text would change is rewritten by itself.
3. AI text, when on, passes the same private-data cut as other copy.

## 2026-12-10 (0.11.0)
1. Captions now read as three paragraphs: the car, its extras, then the price line. A blank line parts them.
2. Changed captions queue again at the back.

## 2026-12-10 (config)
1. The pitch no longer shows the "gà lên chuồng" hook.

## 2026-12-10 (config)
1. The last line now reads `Sale: … - Zalo … - Code: ….`
2. Changed captions queue again at the back.

## 2026-12-10 (0.10.0)
1. The seller's words are kept as written. A repeat is now removed from our own words instead.
2. Config: `pitc_trim` is replaced by `pitc_dupl`.
3. Changed captions queue again at the back.

## 2026-12-10 (0.9.1)
1. The pitch no longer repeats what the caption already says.

## 2026-12-10 (config)
1. An Innova Cross is named "Innova Cross" and shows as imported (new spec sheets in pt-prod-temp).

## 2026-12-10 (config)
1. A Yaris Cross is named "Yaris Cross" and shows as an SUV (with a new spec sheet in pt-prod-temp).

## 2026-12-10 (0.9.0)
1. Captions now carry the seller's own sales pitch, with private parts removed.
2. Our market price (`pric_mark`) is private.
3. Read the pitch before you approve a post: a person's name or an oddly written address could slip through.
4. Changed captions queue again at the back.

## 2026-12-10 (0.8.0)
1. Two-tone cars show both colours ("vàng nóc trắng", "nội thất đen đỏ").
2. Captions now carry every car fact we found in the posts: equipment, first registration year, how much paint is original, upkeep, loan terms.
3. A seller who words something in a new way is missed until the phrase is added to `xtra_list`.
4. Changed captions queue again at the back.

## 2026-12-10 (config)
1. The price label in captions is now `Sale:` (was `Price:`). Unsent posts queue again.

## 2026-12-10 (0.7.0)
1. Captions are two paragraphs: the facts, then `Price: … Code: … contact`.
2. Prices of 1 tỷ or more show as `1.082 tỷ`.
3. Exterior and interior colour sit side by side; pairs like "trắng nâu" or "đen/nâu" are now read.
4. More facts from the seller's post, including services (trả góp, sang tên, warranty) and the viewing city. Check you can deliver those services: the post is under your name.
5. Every caption changes once and queues again at the back.

## 2026-12-10 (0.6.0)
1. Captions gain one line with what the seller wrote: colour, one owner, private registration, plate region, service history, original paint and engine, tyres, interior colour, features, test allowed. Nothing said = no line.
2. New setting `info_priv`: private data that never appears in a title or caption.
3. Check the original-engine and test claims: they are the seller's words, posted under your name.
4. Changed captions queue again at the back.

## 2026-12-10 (config)
1. The caption contact line is now "Zalo: 0900_000_000" (no "Gọi/").

## 2026-12-10 (0.5.1)
1. Titles are in Title Case: `7Chỗ Odo4.0V 959Triệu`, `Xăng`, `Dầu`, `Own`, `Rent`.
2. A Vietnamese version name ("Tiêu chuẩn") shows as `Base` in titles.
3. Captions do not change. Every title changes once, so unsent posts queue again at the back.

## 2026-12-10 (0.5.0)
1. A "base" spec sheet now keeps the engine, gearbox or fuel that its `same_list` says is the same on every version of that model year.
2. The seller's own fuel words ("máy dầu", "bản xăng", "diesel", "hybrid") beat the sheet.
3. A plug-in hybrid shows "hybrid".
4. Many titles change once, so pq-prod-queu queues them again at the back.

## 2026-12-10 (0.4.2)
1. A car whose seller counts miles now shows km in the caption, matching the title.
2. A Pajero Sport is named Pajero Sport.

## 2026-12-10 (0.4.1)
1. An electric car whose seller writes "thuê pin" now shows a rented battery, not a bought one.

## 2026-12-10 (0.4.0)
1. Price, trim and engine now come from pm-prod-mast 0.4.0 (needs its database upgraded first).
2. A "base" spec sheet no longer puts "Base", an engine, a drive, a gear or a fuel in titles and captions; only what the post proves is written.
3. Most titles change once, so pq-prod-queu queues them again at the back.

## 2026-12-09 (0.1.0)
1. First version: `stat`, `draf`, `list`, `show`, `chek`.
2. Rule copy per channel from templates (Marketplace `fbmp`, Shorts `shor`); only the asking price is shown.
3. Every version kept; products no longer for sale have their copy marked dropped.
4. Optional AI rewrite (off by default), capped and checked.

## 2026-12-09 (0.2.0)
1. Two copies per product: `shor` (every small post: Marketplace, Facebook group and profile, Zalo ...; was `fbmp`) and `long` (the video voice script; was the Shorts `shor`). The DB ids are moved by schema step 2; every version and event is kept.
2. New title patterns (ICE and EV) with spec-sheet slots `{trim} {fuel} {engn} {seat} {vanz} {pino} {batt}`; `{gear}` is an abbreviation (MT, AT ...); `{pric}` is `799triệu` or `3.799tỷ`; odo in vạn (`odo3.9v`).
3. Reads the shared pt-prod-temp sheets (read-only); no sheet = `Base` and no spec parts. A fall-back sheet is ignored.
4. A product year outside 1940 to next year is too thin.
5. New config keys: `titl_elec` (channel), `titl_none`, `trim_none`, `gear_mapz`, `fuel_mapz` (niche).
6. Captions and scripts are unchanged. Consumers renamed to the new ids: pq-prod-queu (`shor`), pp-post-send (`shor`), yt-vide-seoz (`long`), pr-prod-rank (`shor` in the pp ledger).
7. (same day) Title trim is cleaned: a Vietnamese trim ("Tiêu chuẩn") = `Base`; gear words, engine sizes and the model's own words are cut out. A product with no km gets no `odo...v` part (was `odo0.0v`).

## 2026-12-09 (0.3.0)
1. New caption (ICE and EV): full Vietnamese sentences from the spec sheet (body, origin, gearbox, fuel, engine size, drive, seats, km), then price, code and contact. A fact we do not have is left out; a caption never repeats its title.
2. The app writes a title and a caption only. The video script and the channel `long` are gone (the old `long` rows are marked dropped, kept). One channel, `shor`, serves every small post.
3. New conf: `capt_elec`, the word maps `gear_capz` `body_capz` `orig_capz` `driv_capz` `driv_4wdz` `pino_capz`; VinFast names without a space (VF3, VF8, VFe34); contact line `Gọi/Zalo: 0900_000_000`.
4. `chek` has a new finding kind `dupl`.

## 2026-12-09 (0.3.1)
1. Fixed: the caption-vs-title check now ignores case for Vietnamese letters too (Đ, Ă, Ơ, Ư and the accented block), not only ASCII.
2. Fixed: the optional AI rewrite (off) is told the caption words and no longer mentions a script.
3. Internal: the draft and fingerprint code moved to its own file; nothing changes in the text (the fingerprints are the same, no copy was rewritten).
