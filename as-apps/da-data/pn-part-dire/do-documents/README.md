# pn-part-dire
Keep a clean list of partners. Add one, change one, or load a whole file of them. Safe to repeat.

## What it does
pn-part-dire stores each partner once, by email. Every partner gets a random ID that starts with `pa_`. A typo in the ID is caught before anything is looked up. You can add a partner, change a partner, or import a CSV or JSONL file. Every change is written to a history. Nothing is ever deleted: "delete" only marks the partner, hides it from `list`, and `anew` with the same email brings it back. Every write is a practice run until you add `--live`. Each partner also has a work diary and a backlog that only ever grow (`diar` and `back`).

## Requirements
Windows, Linux or macOS, 64-bit. Zig 0.17.0 to build it. No internet needed.

## Quick start
1. Build it:
```
cd E:\zz-base-home\as-apps\da-data\pn-part-dire
zig build
```
2. See that it runs:
```
E:\zz-base-home\as-apps\da-data\pn-part-dire\zig-out\bin\pn-part-dire.exe stat
```
Output (empty directory):
```
pn-part-dire 0.1.0 | read-only | partners 0 | pending 0 active 0 suspended 0 deleted 0 | data E:\.zz-base-part\as-apps\da-data\pn-part-dire
```
3. Practice an anew (nothing is saved):
```
E:\zz-base-home\as-apps\da-data\pn-part-dire\zig-out\bin\pn-part-dire.exe anew --mail foo@example.com --full_name "Foo Bar"
```
Output ends with `dry-run (add --live to apply)`.
4. Save it for real: run the same command with `--live` at the end.

Your data goes to the folder shown after `data` in the status line.

## Key behavior
- The same email never makes two partners. Upper and lower case count as the same.
- Changing a partner needs the version you last saw (`--ver`). If someone else changed it first, you get a clear refusal.
- Exit codes: 0 ok, 1 failed, 2 wrong input, 3 import finished with some refused rows, 4 refused (already there, old version, deleted, busy).

## Next
- [HOW-TO.md](HOW-TO.md): every task, step by step
- [CONFIG.md](CONFIG.md): every setting
- [UPDATE.md](UPDATE.md): what changed
