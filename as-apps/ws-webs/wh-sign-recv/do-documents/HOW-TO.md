# HOW-TO

Short name used below: `wh-sign-recv` = `E:\zz-base-home\as-apps\ws-webs\wh-sign-recv\zig-out\bin\wh-sign-recv.exe`

## Add a service's secret (hand task)
1. Copy the webhook signing secret from the service's dashboard (GitHub: repo settings, Webhooks, Secret · Meta: App secret · Stripe: the `whsec_...` value of the endpoint).
2. Save it alone on one line in the key file `srcs` names, in `%USERPROFILE%\.zz-base-home-secr\as-apps\ws-webs\wh-sign-recv\` (for example `github.key`).
3. Check: `wh-sign-recv srcs` shows `key set`.
To change a secret without downtime, put the new one on line 1 and keep the old one on line 2 until the service uses the new one, then remove line 2.

## Receive one webhook (what the front runs)
```
wh-sign-recv recv --src github --file - --head "X-Hub-Signature-256: sha256=..." --head "X-GitHub-Delivery: 72d3..." --live --json
```
- Pass the raw body unchanged (`--file -` reads stdin, or a file path) and every request header as `--head "Name: value"`.
- Exit 0: answer HTTP 200. Exit 4: answer with the HTTP code for the `code` in the JSON (see `wh-sign-recv help`).

## Read new events (what other apps run)
```
wh-sign-recv outb --after 0
```
One JSON line per event. Remember the last `seq` you read and pass it as `--after` next time. Filter with `--src github`. Saved bodies are in the data folder under `body\`.

## Check one delivery
```
wh-sign-recv show --src github --id 72d3...
```

## Status
`wh-sign-recv stat` shows sources, how many have keys, and the event count.
