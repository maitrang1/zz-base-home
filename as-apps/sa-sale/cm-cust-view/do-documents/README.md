# cm-cust-view
The customer view: one line per person, from your partner list and your Zalo chats.

## What it does
Joins each partner with the Zalo sender who is the same person (their phone shows up in that sender's messages, or the same name), and shows how much they talk, in how many chats, and when you last heard from them. Phones show only as `+84…678`. It never sends or changes anything. Orders will join when an orders app exists.

## Requirements
Windows, Linux or macOS. pn-part-dire and za-zalo-mess on this computer.

## Quick start
```
cm-cust-view stat
cm-cust-view bild
cm-cust-view bild --live
cm-cust-view list
cm-cust-view show pa_...
```
`bild` alone is a practice run: it prints the view and saves nothing.

## License
PolyForm Noncommercial 1.0.0: free for personal use, paid for commercial use. See [LICENSE](LICENSE).
