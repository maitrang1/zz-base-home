# db-data-back
The SQLite backup: a clean, checked copy of every database, once a day. Nothing is ever deleted.

## What it does
It finds every SQLite database under your data folder, copies each one safely (even while an app is using it) into a dated folder with the same path, and checks every copy. Older dated folders move to the trash folder (`zz-dele-auto`). Every copy is logged.

## Requirements
Windows, Linux or macOS. Free space for the copies (about the size of all databases, times the sets kept).

## Quick start
```
db-data-back stat
db-data-back runz
db-data-back runz --live
db-data-back list
```
`runz` alone is a practice run: it lists what would be copied and writes nothing.

## License
PolyForm Noncommercial 1.0.0: free for personal use, paid for commercial use. See [LICENSE](LICENSE).
