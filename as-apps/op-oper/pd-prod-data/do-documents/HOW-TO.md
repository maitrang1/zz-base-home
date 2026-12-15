# How to use pd-prod-data
Every command works the same on Windows, Linux and macOS.

## Build the joined database
```
pd-prod-data runz --nich cars --live
```
Run it again any time. If nothing changed, it says `same` and does nothing.

## Use another account
```
pd-prod-data runz --nich cars --pool pa_ID:a000/b000/c000 --live
```

## Read it from another app
| Read | You get |
|---|---|
| `full_fina` | one row per car, everything (private too) |
| `sale_fina` | cars for sale, public details, best rank first |
| `medi_fina` | each car's photos and videos; `here` = 1 means the file is still on disk at `path` |

Photo files are removed after 24 hours by mb-medi-bund. The row stays.

## When something goes wrong
| Message | What to do |
|---|---|
| `the car database is missing` | Run pm-prod-mast `impo` for this account first. |
| `a source database cannot be read` | Run again. If it stays, check that app. |
| `joined DB is not usable` | Move that file aside. |
| `another run is active` | Wait for it to finish. |
