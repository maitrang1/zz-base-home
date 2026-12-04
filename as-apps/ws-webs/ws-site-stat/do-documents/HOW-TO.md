# How To

Every task, step by step. See `README.md` first for the quick start. In the commands below `EXE` is `E:\zz-base-home\as-apps\ws-webs\ws-site-stat\zig-out\bin\ws-site-stat.exe` and `ROOT` is your sites folder, for example `E:\.zz-base-home-tena\as-apps\ws-webs\ws-site-stat`.

---

## Write a post
1. Make a folder `ROOT\sites\shop.example.com\source\posts\my-first-post\`.
2. Put `index.md` in it:
```
---
title: My first post
date: 2026-10-26
tags: [News]
cover: cover.jpg
---

Hello! This is **my** post.
```
3. Put `cover.jpg` in the same folder, then build: `EXE build --site shop.example.com --account-root ROOT`.

## Add a video, a note or tabs
Write one of these lines in a post, on its own line:
```
{{c:video src="https://youtu.be/VIDEO_ID" title="Demo"}}
{{c:callout type="tip" title="Tip"}}
Text of the note.
{{/c}}
{{c:table src="prices.csv"}}
```

## Sidebar and footer
- Every page except landing pages has a sidebar on the left, top to bottom: a Contact block (label, the contact form with message then email + Send, phone, email), Review buttons, Follow buttons (hover "more" for the rest), your own content (like a Google Map), recent posts, your pages, an archive by month, and tags on one row. Blocks with nothing in them are left out. Pick and reorder them with `lists.side_blocks`. On phones it moves under the content.
- The footer shows, in order: Review (set `contact.review_url` to your Google Maps review link), Contact, Privacy, a back-to-top arrow, Terms, About (make landing pages named `contact`, `privacy`, `terms`, `about`; a missing page is left out), and "© year name" (`domain.name`, else `domain.brand`). Privacy and Terms show on desktop only. The year is the build year.
- Header, page and footer all line up on one width: `--kit-wrap` in `header.css`.

## Edit the header
- Words: `source\i18n\en.json` (`nav`, `search`, `contact`, `theme`) and `source\i18n\langs\<code>.json`.
- Phone button and Email: set `contact.phone` (header button) and `contact.email` (first item of the Share popup) in the site settings.
- Logo: put your file at `source\assets\logo.svg`.
- Layout of the header: copy the kit's `partials\header.html` to `source\partials\header.html` and edit it. Colors and sizes: `header.css` variables (`--kit-*`).

## Add a plain page (Markdown)
For about, privacy, terms and similar text pages.
1. Make a folder `ROOT\sites\shop.example.com\source\pages\terms\`.
2. Put `index.md` in it:
```
---
title: Terms
description: The rules of our shop.
---

## Use

Be kind.
```
3. Another language: `vi.md` beside it. Pictures go in the same folder.
4. Build. The page appears at `/pages/terms/`, in the Pages list and in the sitemap. It looks like a post without the date and tags.
A page folder holds either `index.md` (this) or `index.html` (the landing page below), never both.

## Add a landing page
Make `source\pages\sale\index.html` with its own CSS and pictures beside it. The page appears at `/pages/sale/` and gets the site header (Blog, Page, search, light/dark, language) at the top; `"header": false` in `page.json` leaves it out. Its title and description come from `page.json`: `{ "title": "Big sale", "desc": "Half price today" }`. Every landing page is also listed at `/pages/` (the "Pages" link in the menu); a page with `"robots": "noindex"` or `"sitemap": false` is left out, and `pages_order` sets the order.

## Add a language
1. In the site settings set `"langs": { "default": "en", "list": ["vi"] }`.
2. Write `posts\<slug>\vi.md` for each translated post, `home.vi.md` for the home page, and `i18n\langs\vi.json` for menu texts.
3. Or let a model fill them: set `"translate": { "provider": "local-llama" }`, then
```
EXE translate --site shop.example.com --account-root ROOT
EXE translate --site shop.example.com --live --account-root ROOT
```
The first command only shows the plan. A translation that changes links, headings, pictures or header fields (like tags) is not saved.
4. A landing page in another language: `source\pages\<slug>\vi\index.html` with its own `<title>` and `<meta name="description">`. Give every landing page every language: a missing one is shown as a warning when you build.
5. With 3 or more languages the header shows one language button; the visitor's recent picks come first.

## Check before you publish
```
EXE check --site shop.example.com --account-root ROOT
```
It lists broken links and how full the host limits are, and writes nothing.

## Publish on Cloudflare
1. Install wrangler once: `npm install -g wrangler`.
2. Make a Cloudflare API token with "Cloudflare Pages: Edit" and save it in `~/.zz-base-home-secr/as-apps/ws-webs/ws-site-stat/shop.example.com.env` as `CLOUDFLARE_API_TOKEN=<YOUR_TOKEN>` (and `CLOUDFLARE_ACCOUNT_ID=<YOUR_ACCOUNT_ID>`).
3. First time: `EXE setup shop.example.com --live --account-root ROOT`, then add your domain in the dashboard as it says.
4. Preview: `EXE deploy --site shop.example.com --live --account-root ROOT`.
5. Real site: `EXE deploy --site shop.example.com --live --prod --account-root ROOT`.
Running it again with the same build sends nothing twice.

## Move to a new domain
```
EXE domain check shop.example.com --to newshop.example.com --account-root ROOT
EXE domain move shop.example.com --to newshop.example.com --live --account-root ROOT
```
Deploy both sites, point the DNS lines it prints, then check every old address: `EXE check-moved shop.example.com --account-root ROOT`. Changed your mind: `EXE domain move newshop.example.com --undo --live --account-root ROOT`.

## Move to another host
```
EXE export shop.example.com --target netlify --account-root ROOT
```
The zip in `ROOT\exports\` has the site, the host settings and `MIGRATE.md` with the steps. On another computer: `EXE import shop.example.com-netlify.zip --account-root ROOT2`.

## Copy a site
`EXE new second.example.com --from shop.example.com --account-root ROOT` (add `--no-posts` to leave the posts out).

---

## When something goes wrong
| Message | What to do |
|---|---|
| `no account root` | add `--account-root ROOT`, or set `account_root` in `aa-conf-main.json` |
| `site ... is off` | `EXE on <site> --account-root ROOT` |
| `...md:8: unknown token: {{page.nope}}` | fix line 8 of that file |
| `broken link /x/ on posts/a/index.html` | fix the link in that post |
| `files limit: ... of 20000` | fewer languages, or move big media elsewhere |
| `no Cloudflare token` | step 2 of "Publish on Cloudflare" |
| `another run is writing` | wait for the other run to finish |
| `... has no finished build` | run `build` first |
