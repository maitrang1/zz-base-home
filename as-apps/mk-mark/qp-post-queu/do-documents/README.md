# qp-post-queu
The publish queue: every sale copy waits here for a claims check, a bot or AI label and (for AI-written copy) a person's yes, then gets a time slot to be posted.

## What it does
Reads the sale copy from sc-scri-writ, one item per product and channel. Each item is checked for banned claims (lw-clai-chec), gets the required label (ai-labe-stam) and, when AI wrote it, is sent to a person for a yes or no (ap-queu-gate); copy from your own templates needs no yes. A ready item gets a slot inside the channel's posting hours, a few posts a day. The poster reads only slotted items. It never posts anything itself.

## Requirements
Windows, Linux or macOS. sc-scri-writ run at least once. lw-clai-chec, ai-labe-stam and ap-queu-gate installed.

## Quick start
```
qp-post-queu stat --nich cars
qp-post-queu runz --nich cars
qp-post-queu runz --nich cars --live
qp-post-queu list --nich cars --stat askd
qp-post-queu show cars_QPJ9_WNMY --nich cars
```
The first `runz` is a practice run: it shows what would change, writes nothing and calls no tool.

## License
PolyForm Noncommercial 1.0.0: free for personal use, paid for commercial use. See [LICENSE](LICENSE).
