# ax-aler-dedu
One problem, one alert: turns the health board's changes into a few useful alert messages.

## What it does
Reads what changed on the health board (hb-apps-stat) and keeps one incident per app or job that went red. It writes one alert when something goes red and stays red for a few minutes, one when it is fine again, and one reminder when it stays red too long. Alerts made at night wait until morning. It never sends; a sender app reads the ready alerts.

## Requirements
Windows, Linux or macOS. hb-apps-stat run at least once.

## Quick start
```
ax-aler-dedu stat
ax-aler-dedu runz
ax-aler-dedu runz --live
ax-aler-dedu list --stat open
ax-aler-dedu show 1
```
The first `runz` is a practice run: it shows what would change and saves nothing.

## License
PolyForm Noncommercial 1.0.0: free for personal use, paid for commercial use. See [LICENSE](LICENSE).
