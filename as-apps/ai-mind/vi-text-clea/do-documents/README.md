# vi-text-clea
Clean messy Vietnamese chat text so every other tool reads it right.

## What it does
Chat text arrives with broken letters, odd spaces, stretched words ("đẹpppp") and short forms ("ko dc"). vi-text-clea fixes them: it repairs broken encodings, joins split letters, puts tone marks in one style, removes noise and expands short forms. Prices like "350k", links and emails stay as they are. It checks one text, or cleans a whole file of messages into a new file. It can also copy the new messages of the Zalo store (`za-zalo-mess`) into its own database, cleaned, each message once (`sync`), keep one database per niche, like cars, with only that niche's messages (`sync --nich cars`; you name each niche in the settings, none is built in), list the short forms your word list does not know yet (`freq`), and read price, km or miles, year, gearbox, tấn and khối of each car message into a table (`extr`). It never edits your original, never writes the Zalo store and never sends anything.

## Requirements
Windows, Linux or macOS, 64-bit. Zig 0.17.0 to build it. No internet needed.

## Quick start
1. Build it:
```
cd E:\zz-base-home\as-apps\ai-mind\vi-text-clea
zig build
```
2. Check it runs:
```
E:\zz-base-home\as-apps\ai-mind\vi-text-clea\zig-out\bin\vi-text-clea.exe stat
```
Output:
```
vi-text-clea 0.5.2 | read-only | mojb true char true comp true | tone new | stre 3 punc 3 | teen true rows 39 | spac true | sync partner not set | data E:\.zz-base-part\as-apps\ai-mind\vi-text-clea
```
3. Clean a text:
```
E:\zz-base-home\as-apps\ai-mind\vi-text-clea\zig-out\bin\vi-text-clea.exe clea --text "xe  đẹpppp ko dc"
```
Output:
```
xe đẹp không được
```
4. Fix a text with broken letters:
```
E:\zz-base-home\as-apps\ai-mind\vi-text-clea\zig-out\bin\vi-text-clea.exe clea --text "Ä‘Æ°á»£c, hoà"
```
Output:
```
được, hòa
```

## Key behavior
- Same text in, same text out. Cleaning a clean text changes nothing.
- Prices ("350k", "2tr"), links and emails are never changed.
- `bulk` writes a new file with a new field. Your file stays as it was, and an existing file is never overwritten.
- Writes are a practice run until you add `--live`. `sync` too.
- `sync` needs your partner id and folder in the settings (`part_iden`, `part_fold`). Until then `stat` says `sync partner not set`.
- If you change a setting that shapes the cleaned text, `sync` stops (exit 4) instead of mixing two setups in one database.
- Every step can be switched off in the settings file.
- Niches have no default: every niche command takes `--nich <id>` (4 letters) and the id must be in `nich_list`. Plain `sync` is the all-text database.
- `revi --nich cars` is an optional AI audit of the car fields. It is off by default, asks only where a field is empty, masks phone numbers, and an answer counts only if our own parser can read it from the exact words of the message. Your rules value is never replaced.

## Next
[HOW-TO](HOW-TO.md) · [CONFIG](CONFIG.md) · [UPDATE](UPDATE.md)
