# HOW-TO

Short name used below: `cn-cons-ledg` = `E:\zz-base-home\as-apps\se-secu\cn-cons-ledg\zig-out\bin\cn-cons-ledg.exe`

## Record an opt-in
```
cn-cons-ledg grant --cont u1 --chan zalo_oa --purp mark --src web_form --word "I agree to get offers" --live
```
`--cont` is the contact's id on that channel. `--src` is where consent came from (a-z, 0-9, `_`). `--word` is the exact text the person agreed to. Without `--live` it only shows what it would write.

## Record an opt-out
```
cn-cons-ledg revoke --cont u1 --chan zalo_oa --purp mark --src stop_keyword --live
```

## Ask before sending
```
cn-cons-ledg chek --cont u1 --chan zalo_oa --purp mark
```
Exit code 0 = send is allowed. 3 = no consent (never asked, revoked or expired). 4 = blocked (unknown channel or purpose, damaged ledger).

## See one contact's history
```
cn-cons-ledg hist --cont u1
```
Add `--chan` or `--purp` to narrow it.

## List channels and purposes
```
cn-cons-ledg chan
```

## Get JSON
Add `--json` to any command. You get one JSON document with `ok`, `cmd`, `exit`.

## Errors
| Message | Fix |
|---|---|
| channel not listed / purpose not listed | run `chan`, use a listed name or add it in the config |
| bad contact id | use a-z A-Z 0-9 and `_ . : @ + -`, up to 80 |
| bad source | short name, a-z 0-9 `_` |
| bad wording | a grant needs `--word` with the exact text shown |
| consent ledger unreadable | a row is damaged or the file is too big: treat as no consent, check `cons-ledg.ndjson` by hand |
| another run is active | wait for the other `--live` run to end |
Exit codes: 0 ok · 1 fail · 2 usage · 3 no consent · 4 blocked.
