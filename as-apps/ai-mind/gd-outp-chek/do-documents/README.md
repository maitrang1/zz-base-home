# gd-outp-chek
The AI output guard: tells you whether an AI answer is safe to use before any app acts on it.

## What it does
It checks one answer against a profile: right shape (JSON keys and types), right length, no AI junk like "As an AI..." or leftover placeholders, no banned phrase, no repeated lines. It lists every fault and never changes the text.

## Requirements
Windows, Linux or macOS. Nothing else.

## Quick start
```
gd-outp-chek prof
gd-outp-chek chek --prof copy-json --file answer.txt
```

## License
PolyForm Noncommercial 1.0.0: free for personal use, paid for commercial use. See [LICENSE](LICENSE).
