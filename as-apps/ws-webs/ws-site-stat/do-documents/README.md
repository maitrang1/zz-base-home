# Website

Build fast websites on your own computer, put them on Cloudflare, and move them to another host or domain whenever you like.
Works offline. No account is needed until you publish. Nothing to install except the program itself.

---

## What it does

You write posts in plain text (Markdown) and, if you want, design your own landing pages in HTML. The program turns them into a complete website: pages in every language you choose, search, menus, tags, a sitemap for Google, social-media previews and fast images. One program handles as many websites as you like. When you are happy, it uploads the site to Cloudflare Pages. If you ever change domain or host, it moves the site without breaking old links.

---

## Requirements

- Windows 10 or later, or Linux (64-bit).
- To publish on Cloudflare: the free `wrangler` tool and a Cloudflare token (see `HOW-TO.md`).
- Optional, for smaller images: `cwebp` or `ffmpeg`. Without them your original images are used.

---

## Quick Start

1. Pick the folder that keeps your sites, for example `E:\.zz-base-home-tena\as-apps\ws-webs\ws-site-stat`.
2. Create a site:
```
E:\zz-base-home\as-apps\ws-webs\ws-site-stat\zig-out\bin\ws-site-stat.exe new shop.example.com --account-root E:\.zz-base-home-tena\as-apps\ws-webs\ws-site-stat
```
```
ok: new site shop.example.com, 5 files, switched off (run: ws-site-stat on shop.example.com)
```
3. Switch it on and build it:
```
E:\zz-base-home\as-apps\ws-webs\ws-site-stat\zig-out\bin\ws-site-stat.exe on shop.example.com --account-root E:\.zz-base-home-tena\as-apps\ws-webs\ws-site-stat
E:\zz-base-home\as-apps\ws-webs\ws-site-stat\zig-out\bin\ws-site-stat.exe build --account-root E:\.zz-base-home-tena\as-apps\ws-webs\ws-site-stat
```
```
ok: shop.example.com: build 12 files (12 written, 0 unchanged, 0 kept, 0 moved to the trash)
build: 1 sites ok
```
4. Look at it in your browser:
```
E:\zz-base-home\as-apps\ws-webs\ws-site-stat\zig-out\bin\ws-site-stat.exe serve --site shop.example.com --account-root E:\.zz-base-home-tena\as-apps\ws-webs\ws-site-stat
```
Open the address it prints, for example `http://127.0.0.1:33545/`.

---

## Where your files go

Everything about your sites stays in the folder you gave with `--account-root`:
- `sites\<domain>\source\` - what you write: `posts\`, `pages\`, `media\`, `i18n\`.
- `sites\<domain>\00-config-site.json` - the settings of that site.
- `sites\<domain>\deploy\` - the finished website. The program makes it; do not edit it by hand.
- Old files are never deleted: they are moved to the trash folder.

---

## Next
- **`HOW-TO.md`** - every task, step by step
- **`CONFIG.md`** - every setting and file
- **`UPDATE.md`** - what changed, by date
