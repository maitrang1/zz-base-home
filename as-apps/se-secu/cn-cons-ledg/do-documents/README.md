# cn-cons-ledg

Keeps proof of who agreed to get your messages, and who said stop.

## What it does
You record each opt-in (who, which channel, which purpose, where, and the exact words they saw) and each opt-out. Before every send, you ask it "may I send?". It answers yes only when an opt-in is on record and nobody has revoked it since. Rows are only ever added, never changed, so the ledger works as proof.

## Requirements
Windows, Linux or macOS. No install, no internet.

## Quick start
1. Record an opt-in (nothing is saved until you add `--live`):
```
E:\zz-base-home\as-apps\se-secu\cn-cons-ledg\zig-out\bin\cn-cons-ledg.exe grant --cont u1 --chan zalo_oa --purp mark --src web_form --word "Tôi đồng ý nhận tin" --live
```
2. Ask before you send:
```
E:\zz-base-home\as-apps\se-secu\cn-cons-ledg\zig-out\bin\cn-cons-ledg.exe chek --cont u1 --chan zalo_oa --purp mark
```
Output: `allowed: granted` (exit code 0). Anything else is exit code 3 or 4: do not send.

## Key behavior
- No record means no consent. A damaged ledger means no consent.
- The newest row for a contact, channel and purpose wins.
- Nothing is edited or deleted.

## Next
[HOW-TO](HOW-TO.md) · [CONFIG](CONFIG.md) · [UPDATE](UPDATE.md)
