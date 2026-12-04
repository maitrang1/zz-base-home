# HOW-TO

Short name used below: `lw-clai-chec` = `E:\zz-base-home\as-apps\se-secu\lw-clai-chec\zig-out\bin\lw-clai-chec.exe`

## Check a text
```
lw-clai-chec chek --text "The #1 brand, guaranteed"
```
Output (exit code 3):
```
flagged | 24 bytes
  flag "#1" at 4: unverifiable ranking claim
  flag "guaranteed" at 13: guarantee claim needs real proof
```
`at N` counts from the start of the cleaned text (lowercase, no accents, single spaces). With `--json` you get that cleaned text in the `fold` field.

## Check a file, or text from another program
```
lw-clai-chec chek --file C:\path\ad.txt
```
Use `--file -` to read the text from another program's output.

## Save a log line
Add `--live`. One line (time, verdict, number of hits, text length in bytes, a fingerprint of the text) goes to `clai-audi.ndjson` in the data folder. The text itself is never saved.

## See past checks
```
lw-clai-chec hist
```
Add `--after 10` to skip the first 10 lines, `--limit 20` to show at most 20.

## See the lists
```
lw-clai-chec rulz
```
Shows every banned phrase with its level and note, then the safe phrases.

## Flag or block?
- `flag`: a claim that needs proof. A safe phrase that contains it at that spot clears it.
- `bloc`: never allowed. No safe phrase clears it.
One `bloc` hit makes the whole text blocked.

## Add your own phrase
Edit `aa-conf-main.json` (see [CONFIG](CONFIG.md)). Write phrases with or without accents; both match. Add each word form you want caught (`cure`, `cures`, `cured`): only whole words match.

## Get JSON
Add `--json` to any command. You get one JSON document with `ok`, `cmd`, `exit`.

## Errors
| Message | Fix |
|---|---|
| bad text input | the text is empty, not UTF-8, or over `text_byte_maxz` |
| unknown config key | fix the key named in the message |
| bad config | a phrase is empty, too long, only punctuation, listed twice, or a safe phrase equals a banned one; every row needs `sevz` = `flag` or `bloc` |
| bad text input (bidi) | the text holds a hidden right-to-left control character: remove it |
| another run is active | wait for the other `--live` run to end |
| audit log unreadable | check `clai-audi.ndjson` in the data folder |
Exit codes: 0 clean · 1 fail · 2 usage · 3 flagged or blocked · 4 blocked state (lock, log).
