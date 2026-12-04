# aa-zown-dcom
Builds the zzown.com website from your text files, shows it on your computer, and sends it to Cloudflare Pages.

You write the pages and posts. One command makes the whole site in 41 languages, with the sitemap. Nothing is sent or written until you add `--live`.

## Requirements
- Windows or Linux (macOS: not tested yet)
- The site files in the `source/` folder next to the program
- For publishing: a Cloudflare account, an API token and the account id

## Quick start
1. Check the site files: `~/zz-base-home/as-apps/ws-webs/aa-zown-dcom/zig-out/bin/aa-zown-dcom stat`
```
aa-zown-dcom 0.1.0: 41/41 langs, 7 posts, 4 pages, out ~/.zz-base-home-tena/as-apps/ws-webs/aa-zown-dcom/deploy (missing), secrets found
```
2. See what a build would make: `~/zz-base-home/as-apps/ws-webs/aa-zown-dcom/zig-out/bin/aa-zown-dcom build`
```
dry-run (nothing written; add --live) 41 langs: 123 pages + 287 posts, sitemap 410 urls, 404 41, assets 23 -> 455 files, 9086162 bytes, out ~/.zz-base-home-tena/as-apps/ws-webs/aa-zown-dcom/deploy
```
3. Make the site: `~/zz-base-home/as-apps/ws-webs/aa-zown-dcom/zig-out/bin/aa-zown-dcom build --live`
4. Look at it on your computer: `~/zz-base-home/as-apps/ws-webs/aa-zown-dcom/zig-out/bin/aa-zown-dcom serve` and open http://127.0.0.1:4100/ (Ctrl-C stops it)

The site lands in `~/.zz-base-home-tena/as-apps/ws-webs/aa-zown-dcom/deploy`.

## Key behavior
- Same files in, same site out.
- The program never deletes anything. `chek` lists stray folders so you can move them yourself. `post rm` moves a post aside into `zz-dele-auto/`.
- Blog text is Markdown. Translations live in `source/blogs-i18n/<lang>/`.

## Next
- Old site guides, prompts and audit: `do-docs-deve/`
- [HOW-TO](HOW-TO.md) · [CONFIG](CONFIG.md) · [UPDATE](UPDATE.md)
