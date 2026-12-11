# How to use qp-post-queu
Every command below works the same on Windows, Linux and macOS.

## Check the settings
```
qp-post-queu stat --nich cars
```
Shows the partner folder, items per status and the next post time.

## Fill the queue
```
qp-post-queu runz --nich cars
qp-post-queu runz --nich cars --live
```
The first line is a practice run. The second picks up new copy, checks and labels it, sends AI-written copy to you for a yes or no (at most `askd_maxz` at once; copy from your templates needs no yes), reads your answers and gives ready items a time slot. Run it as often as you like; the hub runs it every few minutes.

## Answer an ask (AI copy only)
```
ap-queu-gate list
ap-queu-gate show --id ap-xxxxxxxx
ap-queu-gate yes --id ap-xxxxxxxx --by <your name> --live
```
`no` instead of `yes` blocks the post. No answer within 24 hours = expired. The next `runz` reads the answer.

## See the queue
```
qp-post-queu list --nich cars --stat slot
qp-post-queu show cars_QPJ9_WNMY --nich cars
```
Statuses: new, bloc (claim found, label refused or you said no), askd (waiting for you), redy, slot (has a time), sent, fail, expd, drop (copy gone). `show` prints the exact text that will be posted.

## Change an item
```
qp-post-queu mark cars_QPJ9_WNMY new --nich cars --chan shor --live
```
`new` sends it through the checks and the ask again (use it after an expired or blocked item). `sent`, `fail` and `drop` are for the poster or for you. A sent item, or one you dropped, stays that way when its copy changes; to reopen a dropped one, mark it `new`. To list a sent car again: set it back to `draf` in pm-prod-mast, then mark it `new` here.

## Exit codes
0 ok · 1 failed (also: a check tool would not run; the item waits) · 2 usage or product not found · 4 blocked (another run, de-desc-gene DB missing or unknown).
