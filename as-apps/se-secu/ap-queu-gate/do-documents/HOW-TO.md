# HOW-TO

Short name used below: `ap-queu-gate` = `E:\zz-base-home\as-apps\se-secu\ap-queu-gate\zig-out\bin\ap-queu-gate.exe`

## Hand-tasks
None. This cell needs no sign-up, no key, no 2FA. You can start approving as soon as a job asks.

## See what's waiting
```
ap-queu-gate list --st pending
```
Add `--kind money` to filter, `--json` for a machine-readable list.

## Read one ask before deciding
```
ap-queu-gate show --id ap-xxxxxxxxxxxx
```
Shows the raw action (control characters masked), who asked, the kind, and the deadline. Read it carefully: a yes approves exactly these bytes.

## Decide
```
ap-queu-gate yes --id ap-xxxxxxxxxxxx --by owner --live
ap-queu-gate no --id ap-xxxxxxxxxxxx --by owner --note "wrong amount" --live
```
- `--by` must be a name listed in `appr_list` (default: `owner`), and must not be the job that asked.
- Add `--hash <first few hex chars of the action's sha256>` (from `show`) to double-check you're approving the action you just read, not a different one with the same id.
- Drop `--live` to dry-run first: it checks everything and changes nothing.

## What the job does next
The job calls `take` once, right after a yes, passing the same raw action bytes:
```
ap-queu-gate take --id ap-xxxxxxxxxxxx --from <job-name> --file action.bin --live
```
This only succeeds once. A retry, a duplicate job run, or a changed action all fail.

## Status
`ap-queu-gate stat` shows kinds, approvers, and counts by state (pending, yes, no, expired, used).
