# UPDATE

## 2026-12-14 (0.6.0)
- New: `--pool pa_..:aNNN/bNNN/cNNN` runs on that partner's data. For a partner other than the one in the settings, a niche with `word` takes every chat that passes the words (`thre` is skipped).

## 2026-12-12 (0.5.9)
Added: prices after "thu còn", "thu hạ", "thu giảm" and "thu bớt" (the same after "chào") are read.
Added: after "xuống", "giảm" or "bớt", a small amount like "thu xuống 20" is kept as money off (20 triệu); the product app subtracts it from the old price. Saved messages are read again once.

## 2026-12-12 (0.5.8)
Fixed: "thu xuống 490" is now read as a buy-in price of 490 triệu (before, the word "xuống" hid the number). Saved messages are read again once.
Changed: the AI audit is told that "thu xuống" is a price and that "pre" means premium, not a year.

## 2026-12-10 (0.5.7)
Fixed: when the reading rules improve, saved messages are now read again once, so an old post can get its price, distance or year.

## 2026-12-10 (0.5.6)
Added: the year is now read from the title line ("Toyota Camry 2.0Q 2021") when there is no "sx" or "đời" year. Dates, ranges, prices, distances, registration and warranty years are skipped; two different years leave it empty.
Added: "odo 10v", "chạy 5v" and "đi 5,6 vkm" are read as distances.
Added: `nich_list.<id>.word_newz`, extra gate words that do not block an existing database. Cars ships with "sản xuất".
Changed: the AI audit asks about at most 10 messages per run (was 50).
All of this applies to new messages; saved rows are not read again.

## 2026-12-10 (0.5.5)
Added: a short price like "thu 1 t010" or "chào 1t250" is read as 1.010 or 1.250 tỷ. Only right after chào, thu or giá, with exactly 3 digits after the "t" ("1t4" stays a truck load). New messages only; saved rows are not read again.
Changed: the scheduled step `text-cars` no longer fills the all-text database (`te-text-clea.db`), which nothing read. `sync --live` still does it by hand and catches up.

## 2026-12-09 (0.5.4)
Fixed: the AI audit (`revi`) no longer takes a date as a car's year ("update ngày 07/12/2026" gave 2026). `dd/mm/yyyy`, `mm/yyyy` and `dd-mm-yyyy` are refused; "HEV-2026" is still read. The AI version changed, so the next `revi --live` checks the saved AI fills once more (about 18 calls) and drops the wrong ones.

## 2026-12-09 (0.5.3)
Fixed: the chat word "cx" (= cũng) no longer eats the Mazda model CX-5. "Mazda CX-5", "CX-8", "cx 5" and "#Mazda_cx" keep their letters; a lone "cx" is still expanded. Texts already saved before this fix keep the old wording until the database is rebuilt.

## 2026-12-08
Fixed: `revi` now tells the AI to answer in JSON even when it finds nothing, so a batch with no fields no longer fails. When an answer still isn't JSON, the warning shows the first 200 characters of it.

## 2026-12-07 (0.5.2)
Fixed: niche words match accents only when both the word and the message have them, so "bán" no longer hits "bạn" (friend) or "bàn" (table), and "có chủ" no longer hits "cô chú"; text typed without accents still hits. No database rebuild needed.

## 2026-12-07 (0.5.1)
Changed: in every database the table `clea` is now `text` (column `text_clea` kept), and in the cars and all-text databases the view `extr_fin` is now `extr_fina`. The first live run renames an older database by itself, rows kept; a practice run reads an older one as is.
Changed: the cars niche now keeps sold, withdrawn and deposit lines ("Ngừng giao dịch ...", "đã có chủ", "đã cọc", "sold" and more in `nich_list.cars.word`); the cars DB was rebuilt (old one moved aside).

## 2026-12-07 (0.5.0)
Added: niches. `--nich <id>` (4 lowercase letters) picks a niche for `sync`, `freq` and `revi`. Niches live only in the new setting `nich_list` (thread ids, words, private codes, extra short forms per niche); none is built in and there is no default niche.
Added: a niche other than `cars` (for example `bike`, `hous`, `tech`, `elec`, `inte`) gets its own database `te-text-clea-<id>.db` that keeps the price fields only. A database belongs to one niche; another niche's run stops with exit 4.
Changed: `--cars` is gone, use `--nich cars`. `revi` now needs `--nich` and works for `cars` only (other niches: exit 2). Plain `sync` is still the all-text database.
Changed: the settings `cars_thre`, `cars_words`, `cars_teen_file` and `cars_priv` moved into `nich_list.cars` (`thre`, `word`, `teen`, `priv`). The old names stop the program with a clear message.
Changed: the hub step `text-cars` now runs `sync`, `sync --nich cars` and `revi --nich cars`.
Kept: the cars database is the same file, with the same setup fingerprint: no exit 4, no AI fill lost.

## 2026-12-09 (0.4.0)
Added: `revi`, an optional AI audit of the car fields. It asks an AI (Claude Code CLI, then llama.cpp) only about fields the rules left empty, masks phone numbers, and keeps an answer only when our own parser can read the number from the exact words the AI points at. Your rules value is never replaced. Off by default (`revi_enab`); a practice run until `--live`.
Added: cars database schema 3: table `extr_ai`, answer cache `revi_cach`, view `extr_fin` (rules value first, `src` shows what the AI filled). The first `sync --cars` on 0.4.0 upgrades an older database by itself; it cannot go back to 0.3.0.
Added: new settings `revi_enab`, `revi_chai_orde`, `revi_clau_exec`, `revi_clau_argz`, `revi_llam_exec`, `revi_llam_argz`, `revi_time_secs`, `revi_batc_rows`, `revi_rows_maxz`, `revi_call_dayz`.
Added: the hub step `text-cars` now runs `sync`, `sync --cars` and `revi` in that order (the old steps `text-clea`, `text-revi` and job `puls-30mi` are gone).
Changed: a newer version of a message also drops its old AI row.
Fixed: in the AI view, a price that starts with 84 ("845.000.000") is no longer hidden as a phone number.
Known: the year hint is wide (any 4-digit number 1990-2035 triggers a question), so about 4 of 5 messages are asked once; the cache makes the second run free.
## 2026-12-08 (0.3.0)
Added: `sync --cars` now also reads the fields of every car message into a new table `extr` of `te-text-clea-cars.db`: price (`chào` = public, `thu` = private; "2tỷ 250tr", "1.145tr", "tỏi", "củ", "chai", "lít"), km or miles ("7v" = 70,000, "7v4", "vạn km", "Odo 5v miles" stays in miles), year ("sx 2019", "đời"), gearbox (AT, MT, CVT), truck load ("tấn" as kg) and volume ("khối" as litres). A field it cannot read for sure stays empty and the reason goes in `warn`; it never guesses.
Added: the `sync` count line and JSON carry `ext N warn N` for the cars profile.
Added: `freq --cars --gate` (read-only) lists the words of car-thread messages that the cars words miss, to tune `cars_words`.
Changed: the cars database schema is now 2 (a new step `extr`) and the cars fingerprint includes the extractor version. An old cars database stops `sync --cars` with exit 4: move it aside, then run `sync --cars --live` again to rebuild. The `all` database upgrades by itself.

## 2026-12-07 (0.2.0)
Added: `sync` copies the new messages of the Zalo store (`st-mess-rawz.db`) into `te-text-clea.db`, cleaned. Each message once; an edit replaces the text; a recall blanks it. A practice run until you add `--live`. The Zalo store is only read, never written.
Added: `sync --cars` fills `te-text-clea-cars.db` with the car messages only (thread list and words in the settings, `cars_thre`, `cars_words`, optional `cars_teen_file` for car short forms).
Added: `freq` lists the short forms (2-6 letters, no vowel, like "bstp") that the word list does not know, with counts. Use it to build `cars_teen_file`.
Added: `stat` shows `sync partner not set` or `sync ready`.
Added: new settings `data_loca_wind`, `data_loca_unix`, `part_iden`, `part_fold`, `sync_batch`, `freq_topz`, `cars_thre`, `cars_words`, `cars_teen_file`, `cars_priv` (private codes of one sender, hidden from `freq --cars`; they never change the stored text).
Added: a database never mixes two setups. If a step, limit, tone style, word list or car setting changes, `sync` stops with exit 4 until you move the old database aside by hand.
Added: exit 4 also for: Zalo store missing, unknown store version, store rebuilt (newest line below our place), our database unusable.

## 2026-12-06 (audit)
Fixed: a very long text with no spaces (hundreds of KB) no longer takes minutes; it now runs in about a second.
Fixed: Roman numerals "III" and "XXX" are no longer shortened.
Fixed: `teen_skip` now ignores upper or lower case ("Ko" skips "ko").
Changed: "mk" and "đg" are no longer expanded by default, because each has two common meanings. Add them to your own word list if you want them.
Known: printing more than about 64 KB straight into a Git Bash pipe can crash on Windows. Redirect to a file or use `bulk` for big texts.

## 2026-12-06
Added: first release (0.1.0).
Added: `clea` cleans one text (from `--text`, a file or stdin): repairs broken letters, joins split letters, sets the tone-mark style, removes odd characters, stretched letters and repeated marks, expands short forms, tidies spaces.
Added: `chek` says if a text needs cleaning (exit code 3) and what would change.
Added: `bulk` cleans the `text` field of every line in an ndjson file into a new file with a new `text_clea` field. It never overwrites a file and is a practice run until you add `--live`.
Added: your own short-form list (`teen_file`), a skip list (`teen_skip`), and a switch for every step.
Added: prices like "350k", links and emails are never changed.
