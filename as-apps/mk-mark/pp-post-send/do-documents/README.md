# pp-post-send
The poster: when a queued post's time comes, it posts it on Facebook Marketplace, records the result and tells the publish queue. It never posts the same item twice.

## What it does
It takes the posts ready in the publish queue, oldest first, checks each product is still for sale with a price and JPEG or PNG photos, and posts the ready ones (up to 10 photos each) through the Facebook agent. Anything it cannot post is listed with the reason.

## Requirements
Windows, Linux or macOS. The publish queue (qp-post-queu), product master (pm-prod-mast) and Facebook agent (fb-face-webs) on the same machine.

## Quick start
```
pp-post-send stat --nich cars
pp-post-send runz --nich cars
pp-post-send runz --nich cars --live
```
`runz` alone is a practice run: it shows each plan and posts nothing.

## License
PolyForm Noncommercial 1.0.0: free for personal use, paid for commercial use. See [LICENSE](LICENSE).
