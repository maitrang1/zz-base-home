# ah-acco-heal

Watches the health of your ad accounts (Facebook/Meta, Google, TikTok) and warns you before your ads stop running.

## What it does
You give it one line per ad account with its current state. It checks:
- the account is active (not disabled, under review, unpaid or closed),
- the last payment did not fail,
- spending is not close to the account's spending limit,
- prepaid money will last more than a few days,
- the card on file is not about to expire,
- no ads are disapproved or limited,
- the account is safe as a business asset: at least 2 admins, owned by the business (not a person's profile), business verified.
Each problem is a warning or critical. A live check saves an alert event once (new, worse, better, reminder, cleared), so another tool can send you the message.

## Requirements
Windows, Linux or macOS. No install, no internet. The account lines come from a platform tool (coming later) or you type them from Ads Manager (see [CONFIG](CONFIG.md)).

## Quick start
1. Save a file `snap.jsonl` with one line per account:
```
{"plat":"meta","acco":"act_123","name":"Shop main","stat":"active","spen_capz":1000000,"spen_amou":850000,"fund_left":200000,"dail_spen":150000,"admi_coun":1}
```
2. Load it:
```
E:\zz-base-home\as-apps\mn-moni\ah-acco-heal\zig-out\bin\ah-acco-heal.exe load --file snap.jsonl --live
```
3. Check:
```
E:\zz-base-home\as-apps\mn-moni\ah-acco-heal\zig-out\bin\ah-acco-heal.exe chek
```
Output (exit code 0, warnings only):
```
ok | accounts 1 | critical 0 | warning 3 | events 3 | outbox none
  meta act_123 Shop main | active | 0h old
    warn spen_capz 85% of the cap
    warn fund_lowz 1.3 days left
    warn admi_lowz admins 1 (want 2)
```

## Key behavior
- Exit code 0 = no critical problem. Exit code 3 = at least one critical problem: act now.
- Without `--live` nothing is saved. `chek --live` saves alert events; the same problem is not saved twice, only reminded every 24 hours.
- Data older than 26 hours is itself critical: a feed that stopped must not look healthy.
- It never logs in to a platform and never changes an ad account.

## Next
[HOW-TO](HOW-TO.md) · [CONFIG](CONFIG.md) · [UPDATE](UPDATE.md)
