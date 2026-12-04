# lw-disc-chec

Checks a creator's post caption carries a clear ad disclosure ("#ad", "#quangcao", "hợp tác quảng cáo") and the campaign's contract terms, before the post counts as published.

## What it does
You give it the caption and the campaign name. It checks:
- the caption says it is an ad, near the top (or the platform's own "paid partnership" label is on),
- nothing says the opposite ("not sponsored", "ko phải quảng cáo"),
- the required tags, @mentions and codes are there, and no banned name is,
- the post is on an allowed platform and inside the campaign dates.
It answers pass or fail, with every reason. It reads Vietnamese with or without accents, ignores case and punctuation, and only counts whole words: "#adidas" is not "#ad", and "@zzown_vn" is not "@zzown".

## Requirements
Windows, Linux or macOS. No install, no internet. A `camp-term.json` file with your campaigns (see [CONFIG](CONFIG.md)).

## Quick start
1. Check a caption:
```
E:\zz-base-home\as-apps\se-secu\lw-disc-chec\zig-out\bin\lw-disc-chec.exe chek --camp tet26 --plat tiktok --date 2026-01-12 --text "#quảngcáo Tết này mình dùng @zzown, mã LINH10 #zzowntet"
```
Output (exit code 0): `pass | camp tet26 | disclosure text | date 2026-01-12 | 64 bytes | ledger none`
2. A caption that fails:
```
E:\zz-base-home\as-apps\se-secu\lw-disc-chec\zig-out\bin\lw-disc-chec.exe chek --camp tet26 --plat tiktok --date 2026-01-12 --text "Mê @zzown quá, ko phải quảng cáo đâu"
```
Output (exit code 3):
```
fail | camp tet26 | disclosure none | date 2026-01-12 | 45 bytes | ledger none
  disc_nega "ko" at 22
  disc_miss
  term_miss "#zzowntet"
  term_miss "LINH10"
```
(The `tet26` campaign here is the sample in [CONFIG](CONFIG.md).)

## Key behavior
- Exit code 0 = pass, count the post. Exit code 3 = fail, ask the creator to fix the caption.
- Without `--live` nothing is saved. With `--live` it adds one line to a ledger (campaign, creator, post id, verdict, reasons, a fingerprint of the caption; never the caption). The same post passing twice is counted once.
- It checks the caption text only. A disclosure spoken in a video or shown on screen is not seen: use `--labl` only when the platform's paid-partnership label is really on.
- It is a word list, not a lawyer.

## Next
[HOW-TO](HOW-TO.md) · [CONFIG](CONFIG.md) · [UPDATE](UPDATE.md)
