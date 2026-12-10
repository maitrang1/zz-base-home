# gp-chat-dige
The daily chat digest: one short page per Zalo group per day.

## What it does
Reads the messages that za-zalo-mess saved and keeps, for each group and day: how many messages (text, photo, other), who posted most, the busiest hour, the top words and the questions people asked. Phone numbers are hidden as `###`. An AI summary (topics, deals, open questions) can be turned on. It never sends anything.

## Requirements
Windows, Linux or macOS. za-zalo-mess saving your chats. For the AI summary: Claude Code CLI.

## Quick start
```
gp-chat-dige stat
gp-chat-dige dige
gp-chat-dige dige --live
gp-chat-dige list
gp-chat-dige show 2026-12-08
```
`dige` alone is a practice run for yesterday: it prints the digest and saves nothing.

## License
PolyForm Noncommercial 1.0.0: free for personal use, paid for commercial use. See [LICENSE](LICENSE).
