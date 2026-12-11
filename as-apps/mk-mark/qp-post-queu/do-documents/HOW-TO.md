# How to use qp-post-queu
Every command below works the same on Windows, Linux and macOS.

## Check the settings
```
qp-post-queu stat --nich cars
```
Shows the partner folder and the items per status.

## Fill the queue
```
qp-post-queu runz --nich cars
qp-post-queu runz --nich cars --live
```
The first line is a practice run. The second picks up new copy, checks and labels it, and marks what passed as ready to post. Run it as often as you like; the hub runs it every few minutes.

## See the queue
```
qp-post-queu list --nich cars --stat redy
qp-post-queu show cars_QPJ9_WNMY --nich cars
```
Statuses: new, bloc (claim found or label refused), redy (waiting to be posted), sent, fail, drop (copy gone or dropped by you). `show` prints the exact text that will be posted.

## Change an item
```
qp-post-queu mark cars_QPJ9_WNMY new --nich cars --chan shor --live
```
`new` sends it through the checks again (use it after a blocked item or a label wording change). `sent`, `fail` and `drop` are for the poster or for you. A sent item, or one you dropped, stays that way when its copy changes; to reopen a dropped one, mark it `new`. To list a sent car again: set it back to `draf` in pm-prod-mast, then mark it `new` here.

## Exit codes
0 ok · 1 failed (also: a check tool would not run; the item waits) · 2 usage or product not found · 4 blocked (another run, de-desc-gene DB missing or unknown).
