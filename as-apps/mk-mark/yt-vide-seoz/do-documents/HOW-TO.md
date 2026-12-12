# How to use yt-vide-seoz
Every command below works the same on Windows, Linux and macOS.

## See the texts it would write
```
yt-vide-seoz runz --nich cars
```
It lists every picked product that has no text yet. Nothing is saved.

## Save them
```
yt-vide-seoz runz --nich cars --live
```
Each product gets its text once. When it is picked again (price dropped), the text is written again.

## Read a saved text
```
yt-vide-seoz list --nich cars
yt-vide-seoz show cars_GYKB_X48G --nich cars
```

## Why a product is skipped
`no copy on the Short channel yet`: de-desc-gene has not written the Short copy for it. It is tried again next run.

## Exit codes
0 ok (also nothing to do) · 1 failed · 2 usage, partner not set, unknown niche or no saved text · 4 blocked (another run, unknown DB).
