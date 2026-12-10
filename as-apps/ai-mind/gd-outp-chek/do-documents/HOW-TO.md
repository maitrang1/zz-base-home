# How to use gd-outp-chek
Every command below works the same on Windows, Linux and macOS.

## Check one answer
```
gd-outp-chek chek --prof copy-json --file answer.txt
gd-outp-chek chek --prof text-line --text "Xe đẹp giá tốt"
```
Or pipe it in: `some-tool | gd-outp-chek chek --prof copy-json`.

## Read the result
`ok` (exit 0) or `rejected` (exit 4), then one line per fault: `junk | AI junk or placeholder: "as an ai"`, `missing | key titl is missing`, `long | key titl: 130 characters, at most 100`.

## See the profiles
```
gd-outp-chek prof
```

## Exit codes
0 ok · 1 failed · 2 usage, unknown profile, unreadable file or text too big · 4 rejected.
