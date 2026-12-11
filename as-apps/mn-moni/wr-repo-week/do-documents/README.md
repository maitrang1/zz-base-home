# wr-repo-week
The weekly Marketplace report: what went through the publish queue and what your Facebook accounts listed and sold, one short page per week.

## What it does
For each week (Monday to Sunday) it counts the posts that moved through the publish queue, the queue as it is now, and per Facebook account the listings posted, sold and still live. It only reads; each week's report is kept.

## Requirements
Windows, Linux or macOS. The publish queue (pq-prod-queu) and Facebook agent (fb-face-webs) data on the same machine.

## Quick start
```
wr-repo-week stat
wr-repo-week make
wr-repo-week make --live
wr-repo-week list
```
`make` alone is a practice run: it prints the report and saves nothing.

## License
PolyForm Noncommercial 1.0.0: free for personal use, paid for commercial use. See [LICENSE](LICENSE).
