# hb-apps-stat
The health board: one command tells you whether every app and every scheduled job is fine.

## What it does
Runs each app's read-only status command and reads each scheduled job's last log line, then shows one board: ok, RED with the reason, or gone. Every change (a new red, back to ok) is saved as one event, so an alert app can send one message per problem. It never fixes or changes anything.

## Requirements
Windows, Linux or macOS. The apps you list built in the repo; the scheduler (`tr`) for job logs.

## Quick start
```
hb-apps-stat stat
hb-apps-stat runz
hb-apps-stat runz --live
hb-apps-stat list --stat redz
hb-apps-stat show desc-cars
```
The first `runz` is a practice run: it checks everything and saves nothing.

## License
PolyForm Noncommercial 1.0.0: free for personal use, paid for commercial use. See [LICENSE](LICENSE).
