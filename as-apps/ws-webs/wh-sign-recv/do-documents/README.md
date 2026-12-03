# wh-sign-recv

The front door for webhooks: messages that other services (payments, chat, GitHub) send to you.

## What it does
When a service sends you a webhook, it signs it with a secret you share. This app checks that signature, so fakes are refused. It drops repeats, saves the message, says "OK" right away, and adds one line to an event list that your other apps read.

## Requirements
Windows, Linux or macOS. A small front (a web proxy or cloud function) that receives the web request and hands it to this app. The shared secret of each service, saved in its key file.

## Quick start
1. See the services it knows and whether each has a key:
```
E:\zz-base-home\as-apps\ws-webs\wh-sign-recv\zig-out\bin\wh-sign-recv.exe srcs
```
2. Check one saved webhook without saving anything:
```
E:\zz-base-home\as-apps\ws-webs\wh-sign-recv\zig-out\bin\wh-sign-recv.exe recv --src github --file C:\path\body.json --head "X-Hub-Signature-256: sha256=..."
```
3. The front adds `--live` to save it for real.

## Key behavior
- No key for a service, a wrong signature, or a message that is too old: it is refused and nothing is saved.
- The same message twice: answered "OK" once more, saved once.
- It never listens on the internet itself.

## Next
[HOW-TO](HOW-TO.md) · [CONFIG](CONFIG.md) · [UPDATE](UPDATE.md)
