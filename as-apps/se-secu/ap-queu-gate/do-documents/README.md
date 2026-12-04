# ap-queu-gate

The approval gate: before a job spends money, posts to everyone, deletes something, or uses AI-written copy, it asks here first. A person says yes or no. No answer counts as no.

## What it does
A job queues its raw action (the exact text or data it's about to use). You read it and say yes or no. If you say yes, the job may use that approval exactly once, and only for that same action — if it changed even one byte, the job is refused. If you say nothing before the deadline, it's refused too.

## Requirements
Windows, Linux or macOS. No sign-up, no keys: you just run the CLI (or a relaying chat bot does, later).

## Quick start
1. See what's waiting for your answer:
```
E:\zz-base-home\as-apps\se-secu\ap-queu-gate\zig-out\bin\ap-queu-gate.exe list
```
2. Read one ask in full:
```
E:\zz-base-home\as-apps\se-secu\ap-queu-gate\zig-out\bin\ap-queu-gate.exe show --id ap-xxxxxxxxxxxx
```
3. Approve or deny:
```
E:\zz-base-home\as-apps\se-secu\ap-queu-gate\zig-out\bin\ap-queu-gate.exe yes --id ap-xxxxxxxxxxxx --by owner --live
E:\zz-base-home\as-apps\se-secu\ap-queu-gate\zig-out\bin\ap-queu-gate.exe no --id ap-xxxxxxxxxxxx --by owner --live
```

## Key behavior
- A yes is used once. The job must act with it right away (within the kind's take window) or it expires.
- The job that asked is the only one allowed to use its own approval.
- No answer by the deadline is the same as no.

## Next
[HOW-TO](HOW-TO.md) · [CONFIG](CONFIG.md) · [UPDATE](UPDATE.md)
