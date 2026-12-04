# lw-clai-chec

Checks your ad and post text for risky claims ("cures", "#1", "guaranteed", "100%", "best") before it goes out.

## What it does
You give it a text. It looks for banned phrases from a list you control and tells you if the text is clean, flagged or blocked, and which phrase it found. It reads Vietnamese with or without accents, and ignores case and punctuation. A word only counts as a whole word: "secure" never counts as "cure". A few phrases you list as safe (like "100% cotton") are allowed. Blocked phrases (like cure claims) are never allowed.

## Requirements
Windows, Linux or macOS. No install, no internet.

## Quick start
1. Check a text:
```
E:\zz-base-home\as-apps\se-secu\lw-clai-chec\zig-out\bin\lw-clai-chec.exe chek --text "Kem này chữa khỏi mụn, cam kết hiệu quả"
```
Output (exit code 3):
```
blocked | 52 bytes
  bloc "chữa khỏi" at 8: medical cure claim, Vietnamese
  flag "cam kết" at 22: guarantee claim, Vietnamese
```
2. A clean text:
```
E:\zz-base-home\as-apps\se-secu\lw-clai-chec\zig-out\bin\lw-clai-chec.exe chek --text "Áo thun 100% cotton"
```
Output: `clean | 20 bytes` (exit code 0).

## Key behavior
- Exit code 0 = clean, publish it. Exit code 3 = flagged or blocked, fix the wording first.
- Without `--live` nothing is saved. With `--live` it adds one line to a log (time, verdict, a fingerprint of the text; never the text).
- Hidden characters, fullwidth letters and look-alike letters (Cyrillic, Greek) don't hide a phrase. Hidden right-to-left marks are refused.
- It is a word list, not a lawyer: it catches the listed phrases, not every misleading idea.

## Next
[HOW-TO](HOW-TO.md) · [CONFIG](CONFIG.md) · [UPDATE](UPDATE.md)
