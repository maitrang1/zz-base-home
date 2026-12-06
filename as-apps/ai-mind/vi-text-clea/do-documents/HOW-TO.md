# How to use vi-text-clea
Every command below starts with `E:\zz-base-home\as-apps\ai-mind\vi-text-clea\zig-out\bin\vi-text-clea.exe`. Shortened here to `vi-text-clea`. Add `--json` to any command to get one JSON document instead of text.

## Clean a text
1. Pick one source: `--text "..."`, `--in file.txt`, or `--in -` to read what you pipe in.
2. Run:
```
vi-text-clea clea --text "xe  đẹpppp ko dc"
```
Output: `xe đẹp không được`
3. With `--json` you also see what each step fixed:
```
vi-text-clea clea --text "ko" --json
```
Output: `{"ok":true,"cmd":"clea","exit":0,"text":"không","changed":true,"steps":{"bad":0,"mojb":0,"char":0,"comp":0,"tone":0,"stre":0,"punc":0,"teen":1,"spac":0}}`
- Steps: `bad` bad bytes dropped · `mojb` broken letters repaired · `char` odd characters · `comp` split letters joined · `tone` tone marks moved · `stre` stretched letters · `punc` repeated marks · `teen` short forms · `spac` spaces and blank lines.

## Find out if a text needs cleaning
```
vi-text-clea chek --text "xe ko dc"
```
Output: `needs cleaning | bad 0 mojb 0 char 0 comp 0 tone 0 stre 0 punc 0 teen 2 spac 0` (exit code 3). A clean text prints `clean` (exit code 0). Nothing is written.

## Clean a whole file of messages
1. Your file has one JSON message per line, with the text in a field called `text`.
2. Practice run (nothing is written):
```
vi-text-clea bulk --in E:\data\in.ndj --out E:\data\out.ndj
```
Output: `dry-run | lines 3 cleaned 1 unchanged 1 nofield 1 bad 0 blank 0 | out E:\data\out.ndj`
3. Write it for real:
```
vi-text-clea bulk --in E:\data\in.ndj --out E:\data\out.ndj --live
```
Output: `live | lines 3 cleaned 1 unchanged 1 nofield 1 bad 0 blank 0 | out E:\data\out.ndj`
- Each line gets a new field `text_clea`. The old `text` stays. Other fields stay in the same order.
- `nofield` = lines with no text (a photo, for example). They are copied as they are. `bad` = lines that are not JSON. They are copied too, and the exit code is 3.
- The out file must not exist. Pick a new name each time.

## Copy the Zalo messages, cleaned (`sync`)
`sync` reads the Zalo store of `za-zalo-mess` (never writes it) and keeps the cleaned text in its own database. Each message is copied once. A later edit replaces the text, a recall blanks it.
1. Set your partner in `aa-conf-main.json` (same values as in the `za-zalo-mess` settings): `"part_iden": "..."` and `"part_fold": "a123/b456/c789"`. Check: `vi-text-clea stat` says `sync ready`.
2. Practice run (nothing is written):
```
vi-text-clea sync
```
Output: `dry-run | all | lines 120 kept 100 recl 2 empty 18 gate 0 big 0 changed 61 | rowi 0 > 120 | out ...\te-text-clea.db`
- `kept` messages cleaned · `recl` recalls applied · `empty` photos, stickers and texts that are blank after cleaning · `changed` kept messages the cleaning changed.
3. Write it for real: `vi-text-clea sync --live`. Run it again later: only the new messages are read. Nothing is read twice.
- Run it by hand, or let the hub do it: the steps `text-clea` and `text-cars` run every 4 minutes in the chain `puls-04mi`, right after `zalo-mess`.
- `sync --cars` does the same into `te-text-clea-cars.db`, but keeps only the car messages: the thread is in `cars_thre` (empty = any thread) AND the text has one of `cars_words` (empty = any text).
- Change a setting that shapes the text (a step switch, a limit, the tone style, the word list, the car settings) and `sync` stops with exit 4. Move the old `.db` aside by hand, then run `sync --live` again to rebuild. It never deletes or overwrites a database.

## Find the short forms your word list lacks (`freq`)
```
vi-text-clea freq --cars
```
Output: `freq | cars | messages 842 | unknown abbreviations 3 (vowel-less, 2-6 letters)` then one `bstp 17` style line per short form, most used first. Read-only.
1. Put the ones you understand in a JSON file, for example `{"bstp": "bao sang tên phí"}`.
2. Set `"cars_teen_file": "E:\\data\\cars-words.json"`. Those words work only for the cars database. This changes the setup, so move the old cars database aside first.
3. A code only one sender uses (like "kb" or "tts" after a price) is not a short form. Put it under that sender: `"cars_priv": {"<sender id>": ["kb", "tts"]}`. It stays in the text as typed and `freq --cars` stops listing it. This setting does not change the stored text, so no rebuild is needed.

## See which words the cars set misses (`freq --gate`)
```
vi-text-clea freq --cars --gate
```
Output: `freq | gate | messages 15 | words 33 (...)` then one `word count` line each, most used first. Read-only. These are words of car-thread messages that `cars_words` does not hold: add the useful ones to `cars_words`. This changes the setup, so move the old cars database aside first.

## Read the car fields (`extr`)
`sync --cars` also fills table `extr` of `te-text-clea-cars.db`, one row per message. Check with `sqlite3 -readonly <db> "select * from extr limit 5"`.
- Price: `Chào` = `pric_publ`, `Thu` = `pric_priv`, in VND. "2tỷ 250tr" = 2.25 billion, "1.145tr" = 1.145 billion, "tỏi" = tỷ, "củ" and "chai" = triệu, "lít" = 100,000.
- Km: "7v" = 70,000, "7v4" = 74,000, "1,8 vạn km", "60.000 km". Miles stay miles (`km_unit` = `mile`).
- Year: only after "sx", "đời" or "sản xuất". Gearbox: AT, MT, CVT (also "số sàn", "số tự động"). Trucks: "tấn" as `ton_kg`, "khối" as `vol_l`.
- A field it cannot read for sure stays empty and `warn` says why (`price_multi` = two different prices, `km_range` = km out of range, and so on). It never guesses.
- A new rule set changes the setup: an older cars database stops `sync --cars` with exit 4. Move it aside and run `sync --cars --live` again.

## Choose the tone style
Put `"tone_styl": "new"` (hòa, khỏe, thủy) or `"old"` (hoà, khoẻ, thuỷ) in `aa-conf-main.json`. `"none"` leaves tone marks where they are.

## Switch a step off or change it
In `aa-conf-main.json`: `"teen_enab": false` stops short-form expanding; `"stre_minz": 0` stops stretched-letter fixing; `"punc_maxz": 0` stops repeated-mark fixing. Every setting is in [CONFIG](CONFIG.md).

## Add your own words
1. Make a file, for example `E:\data\words.json`:
```
{"xs": "xe số", "dc": "được rồi"}
```
2. Put its path in `aa-conf-main.json`: `"teen_file": "E:\\data\\words.json"`.
3. Check:
```
vi-text-clea clea --text "ko xs dc"
```
Output: `không xe số được rồi`
- Your words win over the built-in ones. To keep a built-in word as it is, put it in `"teen_skip": ["ko"]`.

## Errors
| Message | Fix |
|---|---|
| `bad input - clea and chek need exactly one of --text, --in file or --in -; bulk needs --in and --out` | Give exactly one source (or both `--in` and `--out` for bulk). |
| `input too big - the text or file is over text_byte_maxz or file_byte_maxz` | Split it, or raise the limit in `aa-conf-main.json`. |
| `output file exists - bulk never overwrites a file` | Pass a new `--out` name. |
| `another run is active - run.lock in the data folder is held by a live process` | Wait for the other run to end. |
| `bad word list - teen_file is missing, not a JSON object of text to text …` | Fix the file named in `teen_file`. |
| `partner folder not set` (exit 2) | Copy `part_iden` and `part_fold` from the `za-zalo-mess` settings. |
| `Zalo store not found` (exit 4) | Run `za-zalo-mess` once on this PC, or check `part_iden`, `part_fold`, `data_loca_*`. |
| `Zalo store has an unknown schema` (exit 4) | Update `za-zalo-mess` and `vi-text-clea` to matching versions. |
| `Zalo store was rebuilt` (exit 4) | Move our `.db` aside by hand, then run `sync` again to rebuild it from the first line. |
| `output DB is not usable` (exit 4) | Move that file aside by hand and run `sync` again. |
| `settings changed since this DB was built` (exit 4) | Put the old setting back, or move the old `.db` aside and run `sync` again. |
| `unknown flag` | Check the flag name with `vi-text-clea help`. |
