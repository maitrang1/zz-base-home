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
| `unknown flag` | Check the flag name with `vi-text-clea help`. |
