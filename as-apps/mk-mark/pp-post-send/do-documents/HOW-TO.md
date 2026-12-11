# How to use pp-post-send
Every command below works the same on Windows, Linux and macOS.

## See what would go out now
```
pp-post-send runz --nich cars
```
Each queued post shows `redy` (would go out) or `bloc` with the reason. Nothing is posted or saved.

## Post for real
```
pp-post-send runz --nich cars --live
```
It posts at most `run_maxz` items, then tells the publish queue.

## A post was cut off
If a run stopped mid-post, every later run stops with "a send is unsure". Look at Facebook, then:
```
pp-post-send list --nich cars --stat pend
pp-post-send settle <code> --nich cars --chan shor --stat sent --live
```
Use `--stat fail` when the listing is not there.

## Common block reasons
- `photos are JPEG XL only ... px-imag-batc has not made their JPEG yet`: wait for the px-imag-batc runs (the hub does them); Marketplace needs JPEG or PNG photos.
- `product is sold`: the product master says it is gone.
- `no adapter for channel X yet`: that channel has no poster yet.

## Exit codes
0 ok · 1 failed · 2 usage, partner not set, unknown niche or nothing to settle · 4 blocked (another run, unsure post, Facebook tool blocked, unknown DB).
