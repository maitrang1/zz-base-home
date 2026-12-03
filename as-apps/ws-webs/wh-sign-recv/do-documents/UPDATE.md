# UPDATE

## 2026-12-03
Added: first release (0.1.0).
Added: `recv` checks a webhook's signature on the raw body (HMAC sha256 or sha512, hex or base64), refuses old signed times, drops repeats, saves the body and writes one event line.
Added: ready-made rows for GitHub, Meta, Stripe and a generic sender; secret rotation with two keys.
Added: `outb` and `show` to read events, `srcs` and `stat` to check setup (keys shown only as set or NONE).
