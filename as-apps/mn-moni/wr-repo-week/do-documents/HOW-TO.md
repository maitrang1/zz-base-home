# How to use wr-repo-week
Every command below works the same on Windows, Linux and macOS.

## See last week's report
```
wr-repo-week make
```
It prints the report for the last full week (Monday to Sunday) and saves nothing.

## Another week
```
wr-repo-week make --week 2026-W49
```

## Save it
```
wr-repo-week make --live
```
Running it again with the same result saves nothing new.

## Read saved reports
```
wr-repo-week list
wr-repo-week show 2026-W49
```

## Reading a report
- `qp <niche> <channel> | week: ... | now: ...`: how many posts moved to each status that week, and how many sit in each status right now.
- `fb <account> | listed, sold, live now | actions`: Marketplace listings posted and sold that week, listings live now, and what the account did.

## Exit codes
0 ok · 1 failed · 2 usage, partner not set or no saved report · 4 blocked (another run, unknown queue or report DB).
