# ld-form-capt
Catch every lead from forms, QR codes and chats in one list, with consent, one record per person.

## What it does
Each time someone leaves their phone or email (a site form, a QR scan, a Messenger or Zalo chat, a lead ad, a call), you record it here with its source and a source tag, like the ad or QR code it came from. The app keeps the lead only when the person agreed to be contacted, and it saves the exact words they agreed to. The same phone or email later is the same person, so you get one record with every touch. You can count leads per ad or QR code, hand leads to your partner directory, and erase a person on request. Every write is a practice run until you add `--live`.

## Requirements
Windows, Linux or macOS, 64-bit. Zig 0.17.0 to build it. No internet needed.

## Quick start
1. Build it:
```
cd E:\zz-base-home\as-apps\sa-sale\ld-form-capt
zig build
```
2. Check it runs:
```
E:\zz-base-home\as-apps\sa-sale\ld-form-capt\zig-out\bin\ld-form-capt.exe stat
```
Output (empty folder):
```
ld-form-capt 0.1.0 | read-only | events 0 | leads 0 | no email 0 | new 0 | touch 0 | split 0 | refused 0 | notify 0 | data E:\.zz-base-part\as-apps\sa-sale\ld-form-capt
```
3. Record a lead from a form, with the consent text the person ticked:
```
E:\zz-base-home\as-apps\sa-sale\ld-form-capt\zig-out\bin\ld-form-capt.exe capt --evid f-1001 --src form --tag fb-ad:2291 --phon "0901 234 567" --name "Lan Tran" --purp mark --word "I agree to get offers by Zalo and SMS" --live
```
Output:
```
new | form | tag fb-ad:2291 | lead ld_94d82f687576762a | evid f-1001 | recorded
```
4. The same person scans a QR code later:
```
E:\zz-base-home\as-apps\sa-sale\ld-form-capt\zig-out\bin\ld-form-capt.exe capt --evid z-77 --src zalo --tag qr:shop1 --phon +84901234567 --mail lan@example.com --purp care --word "OK to get order updates" --live
```
Output:
```
touch | zalo | tag qr:shop1 | lead ld_94d82f687576762a | evid z-77 | recorded
```
5. See your leads:
```
E:\zz-base-home\as-apps\sa-sale\ld-form-capt\zig-out\bin\ld-form-capt.exe list
```
Output:
```
ld_94d82f687576762a | Lan Tran | +849****567 | l***@example.com | first form:fb-ad:2291 | last zalo:qr:shop1 | touches 2 | care
```

## Key behavior
- No consent, no lead: without `--purp` and `--word` the visit is counted as refused, and no name, phone or email is kept.
- One person, one lead: `0901 234 567`, `+84 901 234 567` and `0084901234567` are the same phone. Emails ignore upper and lower case.
- Unsure matches are never merged: a phone of one lead with the email of another is marked `split` for you to check.
- Safe to repeat: sending the same event id with the same data again changes nothing.
- It never messages anyone.

## Next
- Every task step by step: `HOW-TO.md`
- Every setting: `CONFIG.md`
- What changed: `UPDATE.md`
