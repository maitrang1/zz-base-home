# rv-reti-poli
The retention runner: old files move aside on rules you set. Nothing is ever deleted.

## What it does
Each rule names a folder, a file name pattern and an age in days. Files that fit and are older move into the one trash folder (`zz-dele-auto`) with their folder path kept, and every move is logged. Databases in use, locks and `.git` folders are never touched. With no rules it does nothing.

## Requirements
Windows, Linux or macOS. The data folder and the trash folder on the same drive.

## Quick start
```
rv-reti-poli stat
rv-reti-poli runz
rv-reti-poli runz --live
rv-reti-poli list
```
`runz` alone is a practice run: it lists what would move and moves nothing.

## License
PolyForm Noncommercial 1.0.0: free for personal use, paid for commercial use. See [LICENSE](LICENSE).
