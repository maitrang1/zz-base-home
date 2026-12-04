# Updates

What changed, newest first.

---

**Changed (2026-12-03):** The program moved into the new repo and is now called `ws-site-stat` (was `website`). Settings files are `aa-conf-main.json` (was `00-config.json`) and `so-host-limi.json` (was `01-limits.json`); the per-site files keep their names. Builds with Zig 0.17.0. Same commands, same flags, same built sites; only the export `MIGRATE.md` names the new program.

---

**Added (2026-11-09):** Markdown pages. `source/pages/<slug>/index.md` (+ `<code>.md`) is a plain page in the kit page template, at `/pages/<slug>/`, in the Pages list and the sitemap. `index.html` stays the landing page. One folder holds one of the two. `translate` does not cover Markdown pages yet: write the `<code>.md` copy by hand.

**Changed (2026-11-09):** posts now live at `/posts/<slug>/` (and the list at `/posts/`) instead of `/blogs/<slug>/`. **Added:** `lists.posts_path` (default `posts`). An existing site that must keep its `/blogs/` addresses: set `"lists": { "posts_path": "blogs" }` in its `00-config-site.json`, or add 301s in `redirects.json` and fix the links in your posts. Links to `/blogs/...` inside your content will show up as broken links in `check` after the switch.

**Changed (2026-11-05):** `deploy` prints one short line per site, for example `ok: shop.example.com: deployed https://... (smoke 3/3)`. Passed smoke checks are no longer listed one by one (failed ones still are), and the `deploy: 1 sites ok` summary only shows when you deploy 2 or more sites.

**Added (2026-11-05):** `workers.auto_lang` (default true). Set it to false and the home page `/` always shows the default language: no redirect by visitor country or browser language. The language buttons still work.

**Changed (2026-11-05):** Light or dark now starts by the hour: light from 06:00 to 17:59, dark from 18:00 to 05:59. A visitor's pick with the button is kept only in that browser tab (it stays over reloads and page changes; a new tab or a closed browser starts from the hour again). Without a pick, an open page flips at 06:00 and 18:00 by itself. Before, the pick was saved for good.

**Added (2026-11-03):** `contact.tel`, an optional number for the `tel:` links (header phone button and sidebar hotline). Show the local number you like and let the link dial the international one. Without it nothing changes: the links dial `contact.phone`.

**Changed (2026-10-29):** The sidebar has no search box any more (the header search stays), and the contact details are now the first sidebar block, with the contact form inside it (label, form, phone, email; there is no separate `form` block). If your `lists.side_blocks` lists `"search"` or `"form"`, remove it or the build stops with a clear message. Default is now `["contact","review","follow","html","recent","pages","archive","tags"]`; an own `side_blocks` or `side_cols` keeps its order.

**Added (2026-10-29):** Contact form. It sits at the top of the sidebar Contact block (message on line 1, email + Send on line 2) and you can put `{{page.form}}` in your Contact page. With the `form-check` worker on Cloudflare it posts to `/api/form` and the worker forwards it to your `FORM_WEBHOOK` webhook (the name field is gone; page, language, referrer, country and city are added). If the visitor is offline the message is kept in the browser and sent on the next visit. On any other host the Send button opens the visitor's mail app to `contact.email`. No webhook and no email = no form. New text keys `form.*`.

**Changed (2026-10-29):** A build now also moves the folders it leaves empty (for example after a language or page rename) to the trash, so `deploy/` has no dead folders. Nothing is deleted.

**Changed (2026-10-29):** Simplified Chinese now uses the code `zh` (URLs `/zh/...`, files `zh.md`, `i18n/langs/zh.json`) instead of `zh-hans`. In an existing site, rename those files and change `zh-hans` to `zh` in `langs.list` and in every `lang` field and link, then rebuild; the old `/zh-hans/` pages go to the trash. Traditional Chinese stays `zh-hant`.

**Changed (2026-10-29):** The sidebar is a quarter of the width (`--kit-side-w: 25%`), and every scrollbar track is transparent.

**Changed (2026-10-29):** The share row under each blog post is now three groups: **Review** (Google Maps, Facebook Page, Trustpilot, Yelp), **Follow** (Email, Facebook, Zalo + More...) and **Share** (Email, Facebook, Zalo + More...). More... opens the other 9 in place and turns into Less. The groups wrap as whole lines when the column is too narrow (one line is not possible: the three groups need about 1000px). New optional text key `share.less` (default "Less").

---

## Footer update (2026-10-29)
**Changed:** The Review link in the footer now works like the header Review button: hover it (or tap it) and the 4-channel popup (ggMaps, fbPage, Trustp, Yelp) opens just above the link; moving away closes it. Without JavaScript it is still a plain link to your review page.

## Header update (2026-10-28)
**Changed:** Review, Share and Follow popups now use the same tile size and spacing (every tile is 4rem wide with the same gaps), so the Review buttons are spaced like the others.

## Header update (2026-10-28)
**Changed:** The Review popup buttons are now named ggMaps, fbPage, Trustp and Yelp.

## Header update (2026-10-28)
**Changed:** All popups (menu, Review, Follow, Share, language) now size to their content instead of a fixed width, so they take less space; they still never go wider than the screen. On tablet and phone the menu popover is exactly as wide as its icon row (the search bar and Blog/Page stretch to it).

## Header update (2026-10-28)
**Changed:** Every popup (menu, Review, Follow, Share, language) now opens right below its own button, 8px under it, with its right edge lined up with the button's and kept inside the screen.

## Header update (2026-10-28)
**Changed:** The ☰ menu is now a floating popover under the header, styled like the Share popup (it no longer pushes the page down and the full-width top line is gone). Same contents as before; Share, Follow, Review and language popups open under its icon row.

## Header update (2026-10-28)
**Changed:** The ☰ menu button now shows at every screen size. Over 900px it opens a row with the 5 icon buttons (Review, Follow, Share, language, mode); at 900px and under it also holds the search bar (first row) and Blog/Page (second row), and the icon row is always last. The search icon button is gone. With a mouse, the menu and every popup open on hover and close shortly after the pointer leaves; touch and keyboard still tap to open. One popup is open at a time, and Esc closes the popup first, then the panel.

## Layout update (2026-10-28)
**Changed:** Header button order is now Review, Follow, Share, then language, mode and phone.

## Layout update (2026-10-28)
**Changed:** The header Follow button now shows a bell icon (was a person with a plus), and the Review button a star (was a thumbs-up).

## Layout update (2026-10-28)
**Changed:** The language popup now looks like the Share and Follow popups: same panel, corner radius, shadow, padding and 8px gap under its button, and on phones it opens full width under the ☰ panel row.

## Review button (2026-10-28)
**Added:** A **Review** button in the header, left of Share. It opens a popup with 4 buttons on one row: Google Maps, Facebook Page, Trustpilot, Yelp. Google Maps uses `contact.review_url`; the others use `contact.reviews.*` (empty = that site's home page).

## Follow button (2026-10-28)
**Changed:** The header has two buttons now: **Share** and, right of it, **Follow**. Each opens its own popup with the same 12 icons (Share = this page, Follow = your own pages; a network you did not set opens its home page). The two tabs are gone.

## Layout update (2026-10-28)
**Changed:** On phones the ☰ button now sits left of the phone button. The ☰ panel and the search row (tablet/phone) each get a top line with the same look as the header's bottom line, full screen width. On phones the Share popup opens right under the share button (same as desktop), no longer as a bottom sheet. It shows the 12 items in 3 rows of 4.

## Layout update (2026-10-27)
**Changed:** The email button is gone from the header; Email is now the first item in the Share popup. The popup has 12 items in 2 rows of 6: Email, Facebook, Zalo, TikTok, YouTube, Messenger, Instagram, X.com, Telegram, Pinterest, LinkedIn, Snapchat (Snapchat also in the Follow tab via `contact.social.snapchat`; Email there opens your `contact.email`). The post cover image now spans the full width of the text column, and every picture, video and frame on posts and landing pages uses the same corner radius as the buttons.

## Layout update (2026-10-27)
**Changed:** The share list under every blog post is now plain text links: Share: Email, Facebook, Zalo, TikTok, YouTube, Messenger, Instagram, X.com, Telegram, Pinterest, LinkedIn, Snapchat. Networks without a web share link copy the post link. The header share popup is unchanged.

## Layout update (2026-10-27)
**Changed:** The sidebar is now 30% of the page width. The header is fully responsive. Under 1100px the search bar becomes a search icon button that opens the bar on its own row (Esc, outside click or the button closes it). On phones (720px and under) the header shows logo, name, search, phone and a ☰ button; the ☰ panel holds Blog/Page and the share, email, language and light/dark buttons on one row. Opening the menu no longer moves the header. New text key `nav.menu`.

## Layout update (2026-10-27)
**Changed:** The site is at most 1200px wide, the search bar is 15% of the header, and the sidebar is 33% of the page width. Every page now shows the same tab icon as cmd-run.

## Layout update (2026-10-27)
**Changed:** The light/dark button now looks and acts like the one in cmd-run: gray fill, white icon, title "toggle theme", sun in dark and moon in light. Before a visitor picks, the page is light from 06:00 to 18:00 and dark otherwise (their own clock), no longer following the OS.
**Changed:** Button, search box and soft panels are a bit darker in light mode and a bit lighter in dark mode.
**Added:** A share button in the header, left of the email button. It opens a small popup with two tabs: **Share** (the default; shares the page you are on: Facebook, X.com, Telegram, Pinterest and LinkedIn open their share window; Zalo, TikTok, YouTube, Messenger and Instagram copy the page link) and **Follow** (links to your own social pages from `contact.social`; networks you did not set are greyed out). All icons look like the other header buttons. On phones that support it, a "More..." button opens the phone share sheet. Closes with a click outside, Esc, or the button again.
**Changed:** Under every blog post, the Share line now shows all ten networks in the same order as the popup (then Email), as icon buttons; hover shows the name.
**Changed:** The phone button is now a bold call-to-action: your number plus the phone icon in accent color on a clear background. On small phones only the icon shows.
**Changed:** Header buttons now go email, language, light/dark mode, phone.
**Changed:** Header buttons now go phone, email, language, light/dark mode.
**Changed:** Header polish: the search box is a bit slimmer (80% of the buttons) and centered, every field and button gets the same thin soft blue focus ring, the language button highlights on hover like the others, and the phone icon now points the other way (/).
**Added:** Translation rules from the zzown flow: labels and keywords (Blog, Page, Contact, About ... set in `translate.keep`) are never translated, headings stay short and formal, body stays plain, brand names, emails, URLs and code stay as they are. New: `translate.keep`.
**Added:** A sidebar on the left of every blog page: recent posts, tags with counts, and your pages. On phones it moves under the text.
**Added:** A new footer: Review (your Google Maps link), Contact, Privacy, a back-to-top arrow, Terms, About, and "© year name". Landing pages get it too. Privacy and Terms show on desktop only, and only if you have pages named `privacy` and `terms`.
**Changed:** Header, page and footer all line up on one width, on every screen size.
**Changed:** Landing pages always show the language menu; building warns when a page is missing a language.

---

## Header update (2026-10-27)
**Changed:** The header now reads: logo, site name, a search bar (a fifth of the width), Blog, Page, then email, language, light/dark and phone buttons, all one height. Pages is always shown, even before you have a landing page.
**Added:** `contact.phone` and `contact.email` in the site settings turn on the two contact buttons. The sample logo is `assets/logo.svg`: put your own `source/assets/logo.svg` to replace it.
**Changed:** The site name is plain text now; the logo links home.

---

## Landing pages update (2026-10-27)
**Changed:** Landing pages now live at `/pages/<name>/`, the way posts live at `/blogs/<name>/`. Update any link you typed by hand.
**Added:** Every landing page gets the site header: Blog, Page, a search button, light/dark and the language menu. Turn it off per page with `"header": false` in `page.json`.
**Changed:** The menu says "Page"; search is now a button that opens the search box.

---

## Menu update (2026-10-27)
**Added:** A "Pages" list of your landing pages at `/pages/`, like the blog list, in each language that has them.
**Changed:** The menu shows Blog and Pages. Home is the site name on the left; tags are still on every post.

---

## Light and dark update (2026-10-27)
**Added:** A sun/moon button in the header switches between light and dark. Your pick is kept on every page; with no pick the site follows your device.
**Changed:** No colour is written twice: callout colours are now settings like the others.

---

## Languages update (2026-10-27)
**Added:** With 3 or more languages, one language button in the header lists every language by its own name; your recent picks come first.
**Added:** Chinese, Japanese and Korean pages use fonts made for them.
**Fixed:** A translated landing page now shows its own title and description in search results.
**Changed:** `serve` uses port 8080 every time (change `serve_port` or pass `--port`), so the address never changes between restarts. A second `serve` on a used port now stops with a clear message instead of sharing it.

---

## Safety update (2026-10-27)
**Fixed:** A command now stops on a word it does not use: `deploy shop.com --live` no longer publishes every site (use `--site shop.com`).
**Fixed:** A test (stage) site is published as its own Worker and can never go to the real site.
**Fixed:** A machine translation that adds scripts, changes links or attributes is never saved.
**Fixed:** Importing a zip when the site list has a typo stops and changes nothing.
**Fixed:** Old files left behind by an interrupted build are cleaned up on the next build.
**Changed:** `media.encoder` takes `auto`, `none`, `cwebp` or `ffmpeg`; program paths live in `aa-conf-main.json`.
**Changed:** A copy imported with `--to` gets its own Cloudflare project.
**Changed:** Domain moves can be undone even after a crash half way.

---

## First release (2026-10-26)
**Added:** Build many websites from Markdown posts and your own HTML landing pages, in as many languages as you need.
**Added:** One finished site for Cloudflare Pages or Workers, Netlify, nginx, Apache, Amazon S3, GitHub Pages, or plain files.
**Added:** Search, tags, menus, sitemap with language links, social previews, feeds and fast images, all automatic.
**Added:** Rich blocks inside posts: videos, audio, galleries, notes, tabs, tables from a spreadsheet file.
**Added:** Publish to Cloudflare with one command, safely: a preview first, the same build is never uploaded twice.
**Added:** Move a site to a new domain: the old address keeps sending visitors on for a year, and you can undo the move.
**Added:** Pack a site into one zip for any other host, with a checklist for the move.
**Added:** Fill missing translations with your own local AI model or a cloud one; a bad translation is never saved.

**Changed (2026-10-29):** The sidebar is slimmer (about a quarter of the width) with tags last, all on one row.
**Added (2026-10-29):** New sidebar blocks, in this order: search, Review (4 buttons), Follow (3 buttons and a "more" button that opens the rest on hover), contact details, your own content per language (`side_html`, can hold a Google Map), recent posts, pages, an archive by month (each month has its own page), tags. `lists.side_blocks` chooses which blocks show and in what order.
**Changed (2026-10-29):** Review buttons keep their short names (ggMaps, fbPage, Trustp, Yelp), and hovering one now shows the full name: Google Maps, Facebook Page, Trustpilot, Yelp.
**Changed (2026-10-29):** Text links no longer have an underline. On hover or keyboard focus a thin underline appears and the color brightens. Tags, cards, header, sidebar and footer links keep their own look.
**Changed (2026-10-29):** On screens under 900px the sidebar sits below the page in 2 balanced columns; under 600px it is 1 column.
**Added (2026-10-29):** `lists.side_cols` lists the sidebar blocks of each of the 2 columns, used only on screens 601-900px wide. On every other width the sidebar keeps the `side_blocks` order. Without it, the browser balances the 2 columns.
**Changed (2026-10-29):** Long sidebar links stay on one line and are cut with "...", and the sidebar columns can never make the page wider than the site.
**Added (2026-10-29):** `translate.en_keys` locks UI label groups (menu, buttons, footer, sidebar headings, search, share, form...) to English in every language, while long content is still translated. By default all 14 groups are locked; remove a group from the list to translate it again.
**Added (2026-10-29):** Per-language keep lists: put `10-keep-en-vi.json` (any number prefix, any language code) in the site folder. The translator never translates those words in that language, and rejects any answer that does.
**Changed (2026-10-29):** The sidebar no longer has its own scrollbar. It scrolls with the page on every screen size.
**Changed (2026-10-30):** Space between the header and the page body is 40px.
**Changed (2026-10-30):** The header search box is 24% wide (at least 80px).
**Added (2026-10-30):** The sidebar contact lines now show labels, "Hotline:" and "Email:".
**Changed (2026-10-30):** The header phone button shows the phone icon (original direction) and an arrow before the number.
**Changed (2026-10-30):** The header phone button arrow and the footer "Back to top" icon are now simple chevrons.
