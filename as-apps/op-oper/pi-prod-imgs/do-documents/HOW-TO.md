# How to
## Check what is waiting
```
E:\zz-base-home\as-apps\op-oper\pi-prod-imgs\zig-out\bin\pi-prod-imgs.exe chek --nich cars
```
Shows how many photos still have no verdict. Exit 3 means some are waiting.

## Turn AI on
1. Open `E:\zz-base-home\as-apps\op-oper\pi-prod-imgs\aa-conf-main.json`.
2. Change `"ai_on": false` to `"ai_on": true`. Save.
3. Start the local vision server (llama.cpp on port 4008) or make sure the Claude Code app is logged in. The server is asked first; Claude is the backup. To use Claude only, set `"chai_orde": ["clau"]` under `smar`.

## Try one car first
1. Pick a car code from `list` or from your product list, like `cars_AAAA_BBBB`.
2. Run:
```
E:\zz-base-home\as-apps\op-oper\pi-prod-imgs\zig-out\bin\pi-prod-imgs.exe look --nich cars --code cars_AAAA_BBBB --live --max 2
```
3. See the result, one line per photo:
```
E:\zz-base-home\as-apps\op-oper\pi-prod-imgs\zig-out\bin\pi-prod-imgs.exe show cars_AAAA_BBBB --nich cars
```
`pending` = no verdict yet. `doc` = never post. `hold` = kept back.
4. Check by eye: is every paper marked `doc`? Is the brand right?

## Judge many cars
```
E:\zz-base-home\as-apps\op-oper\pi-prod-imgs\zig-out\bin\pi-prod-imgs.exe look --nich cars --live --max 6
```
Each call looks at up to 10 photos and takes about 10 seconds. Run again until `chek` shows nothing waiting. Photos on disk are removed by `mb-medi-bund` after 24 hours, so judge new cars soon.

## See the guesses
```
E:\zz-base-home\as-apps\op-oper\pi-prod-imgs\zig-out\bin\pi-prod-imgs.exe list --nich cars
```
`brand differs from text` means the photos say another brand than the seller's text. `mixed cars` means the photos show two brands.

## Change how the AI looks
Add lines to `prompt` in `aa-conf-main.json`, for example `"Prefer a front view with the badge visible."`. Every photo is judged again after a change.

## Errors
| Message | Fix |
|---|---|
| AI is off | Set `ai_on` to `true` (see above). |
| no joined product DB | Run `pd-prod-data` first, or check `part_iden` and `part_fold`. |
| another run is active | Wait for it to end, then run again. |
| AI gave no usable answer, photos stay pending | The AI program did not answer. Check it is installed and logged in. The photos are tried again next run. |
| unknown niche | Use a niche from `stat`. |
| car not found | Check the car code. |
| our DB is not usable | Update the app, or ask for help before moving the file. |
