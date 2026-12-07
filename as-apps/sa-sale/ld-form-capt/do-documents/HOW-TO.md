# How to use ld-form-capt
Every command below starts with the full program path. Writes are practice runs until you add `--live`.

## Record one lead
1. Pick a source: `form` (site form), `qrcd` (QR scan), `msgr` (Messenger), `zalo`, `site` (site chat), `mail`, `adsz` (lead ad) or `call`.
2. Pick a source tag: the ad, campaign, QR code or page, like `fb-ad:2291` or `qr:shop1`. Letters, digits and `. _ : -` only.
3. Give an event id: the form, chat or webhook id, so a resend counts once.
4. Give a phone (`--phon`), an email (`--mail`), or both.
5. Give the consent: `--purp` (`mark` offers, `care` order and service updates, `news` newsletters) and `--word`, the exact text the person agreed to.
```
E:\zz-base-home\as-apps\sa-sale\ld-form-capt\zig-out\bin\ld-form-capt.exe capt --evid f-1001 --src form --tag fb-ad:2291 --phon "0901 234 567" --name "Lan Tran" --purp mark --word "I agree to get offers by Zalo and SMS"
```
Output:
```
new | form | tag fb-ad:2291 | lead ld_94d82f687576762a | evid f-1001 | dry-run
```
6. Run it again with `--live` to save it. Add `--cid` with the chat id if it came from a chat, and `--at` with the time in milliseconds if it happened earlier.

What the first word means: `new` a new person · `touch` a person you already have · `split` the phone and email point at different people (check it) · `refu` no consent, nothing personal kept · `repeat` already recorded. `split` and `refu` end with exit code 3.

## Record many leads from a file
1. Put one lead per line in a `.jsonl` file:
```
{"evid":"a-1","src":"adsz","tag":"lead-form:7","phon":"0912000111","name":"Minh","purp":"mark","word":"I agree","at":1796000000000}
{"evid":"a-2","src":"adsz","tag":"lead-form:7","mail":"hoa@example.com","purp":"mark","word":"I agree","at":1796000060000}
```
2. Try it:
```
E:\zz-base-home\as-apps\sa-sale\ld-form-capt\zig-out\bin\ld-form-capt.exe load --file E:\path\to\leads.jsonl
```
Output:
```
load | E:\path\to\leads.jsonl | lines 2 | new 2 | touch 0 | split 0 | refused 0 | repeat 0 | dry-run
```
3. Save it: add `--live`. One bad line stops the whole file and names the line; nothing is saved.

## See your leads
List, newest first (phone and email partly hidden). Filter with `--src form` or `--tag qr:shop1`:
```
E:\zz-base-home\as-apps\sa-sale\ld-form-capt\zig-out\bin\ld-form-capt.exe list
```
One person in full, with every visit. Use `--phon`, `--mail` or `--lead`:
```
E:\zz-base-home\as-apps\sa-sale\ld-form-capt\zig-out\bin\ld-form-capt.exe show --phon 0901234567
```
Output:
```
ld_94d82f687576762a | Lan Tran | +84901234567 | lan@example.com | chat - | touches 2 | consent care at 1796606032963: OK to get order updates
  new | form:fb-ad:2291 | evid f-1001 | at 1796606032819
  touch | zalo:qr:shop1 | evid z-77 | at 1796606032963
```

## Count leads per ad or QR code
```
E:\zz-base-home\as-apps\sa-sale\ld-form-capt\zig-out\bin\ld-form-capt.exe tags
```
Output:
```
form:fb-ad:2291 | new 1 | touch 0 | split 0 | refused 0
site:home | new 0 | touch 0 | split 0 | refused 1
zalo:qr:shop1 | new 0 | touch 1 | split 0 | refused 0
```

## Send leads to the partner directory
1. Make the import file (leads with an email; a phone-only lead is counted as `no email`):
```
E:\zz-base-home\as-apps\sa-sale\ld-form-capt\zig-out\bin\ld-form-capt.exe expo --file E:\path\to\export-leads.jsonl --live
```
Output:
```
expo | E:\path\to\export-leads.jsonl | leads 2 | no email 1 | written
```
2. Import it there: `pn-part-dire impo E:\path\to\export-leads.jsonl`, then again with `--live`.
It never writes over a file: pick a new name each time.

## Let other apps follow new leads
```
E:\zz-base-home\as-apps\sa-sale\ld-form-capt\zig-out\bin\ld-form-capt.exe outb --after 0
```
Each line is one event, with no name, phone or email. Keep the last `seqz` and pass it as `--after` next time.

## Erase a person on request
1. Find the lead id with `show`.
2. Try it:
```
E:\zz-base-home\as-apps\sa-sale\ld-form-capt\zig-out\bin\ld-form-capt.exe forg --lead ld_94d82f687576762a
```
Output:
```
forg | lead ld_94d82f687576762a | events blanked 2 | dry-run
```
3. Add `--live`. The person's record is gone; the visit counts per source tag stay. If they come back and agree again, they start as a new lead.

## Errors
| Message | Fix |
|---|---|
| bad source | Use form, qrcd, msgr, zalo, site, mail, adsz or call. |
| no contact | Give `--phon` or `--mail`. |
| bad phone | Write it like 0901234567 or +84901234567. |
| bad consent | Give `--purp` and `--word` together, or neither. |
| event id reused | The same id came with other data. Use a new id. |
| lead not found | Check the id, phone or email with `list`. |
| export file exists | Pick a new file name. |
| another run is active | Wait for the other run to end. |
