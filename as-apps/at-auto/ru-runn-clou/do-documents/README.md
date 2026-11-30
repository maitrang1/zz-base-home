# ru-runn-clou
A tiny cloud runner. A scheduler calls it, it runs one job you named in advance, answers, and goes back to sleep.

- Runs only jobs from your own list. Nothing typed in a request ever runs.
- Needs a secret token. No token set, it will not start.
- One small program. No database, no disk, no account.

## Requirements
- A host that runs Docker, such as Render (free plan).
- A scheduler that can send a web call with a header, such as cron-job.org.

## Quick start
1. Pick a long secret (32+ characters). Keep it in your password manager.
2. Deploy the folder to Render as a Docker Web Service (steps in HOW-TO). Put the secret in the `RUNN_TOKEN` setting.
3. Open `https://<your-service>.onrender.com/ping`. You should see `{"ok":true,"name":"ru-runn-clou"}`.
4. Run the built-in test job from a terminal:
```
curl -X POST -H "Authorization: Bearer <your secret>" https://<your-service>.onrender.com/run/ping
```
You get `{"ok":true,"job":"ping","code":0,"out":"ok ping at ..."}`.

## Where output goes
Back in the reply, and one short log line per run in the host's log. The secret is never logged.

## Next
[HOW-TO](HOW-TO.md) · [CONFIG](CONFIG.md) · [UPDATE](UPDATE.md) · [LICENSE](LICENSE)

## License
PolyForm Noncommercial 1.0.0: free for personal use, paid for commercial use.
