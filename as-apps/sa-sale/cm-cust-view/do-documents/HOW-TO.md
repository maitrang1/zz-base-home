# How to use cm-cust-view
Every command below works the same on Windows, Linux and macOS.

## Build the view
```
cm-cust-view bild
cm-cust-view bild --live
```
BOTH = a partner who is also a Zalo sender · part = partner with no Zalo match · zalo = sender who is not a partner.

## Look people up
```
cm-cust-view list --kind both
cm-cust-view show za-a001-2218807331751995144
```

## Check a link
"linked by phon" means the partner's number was in that sender's messages; a shared number can link the wrong person. The line shows the Zalo name so you can tell.

## Exit codes
0 ok · 1 failed · 2 usage, partner not set, or id not found · 4 blocked (another run, a source missing or unknown, unknown view DB).
