# Config Reference

Plain facts: where things go, every setting, what each file is. For steps, see `HOW-TO.md`.

---

## The Program
| Item | Value |
|---|---|
| File | `ww-site-stat.exe` (Windows) · `ww-site-stat` (Linux) |
| Run | `ww-site-stat <command> [flags]` · `ww-site-stat help` lists every command |
| Settings | `aa-conf-main.json` and `so-host-limi.json` beside the program (or `--config <file>`; limits beside that file, else beside the program) | The installed copy in `~/.zz-base-bins` reads the one in the repo app folder.
| Your sites | the folder given by `--account-root`, or `account_root` in `aa-conf-main.json`, or the `WEBSITE_ACCOUNT_ROOT` variable |
| Built with | Zig 0.17.0 and SQLite (built in) |
| Exit codes | `0` ok · `1` failed · `2` wrong command or setting · `3` stopped on purpose (limit, site off, problems found) · `4` key or token missing · `5` some sites failed |

A setting with a typo, a wrong kind of value or a value out of range stops the program and names it.

---

## Settings (`aa-conf-main.json`)
| Setting | What it does | Default | Allowed |
|---|---|---|---|
| `account_root` | folder of your sites when `--account-root` is not given | `""` | a folder |
| `jobs` | sites built at the same time | `2` | 1-16 (`--jobs` overrides) |
| `serve_port` | port of `serve` (`--port` overrides; `0` = the system picks a free one; a port already answering is refused) | `8080` | 0-65535 |
| `wrangler_path` | the wrangler program | `wrangler` | a program name or path |
| `encoder_paths.cwebp` · `.avifenc` · `.ffmpeg` | image programs | `cwebp` · `avifenc` · `ffmpeg` | names or paths |
| `net_timeout_s` | time limit of one web request (smoke test, check-moved) | `20` | 1-600 |
| `run_budget_s` | longest run; a lock older than this (+5 min) is taken over | `1800` | 60-86000 |
| `max_file_mib` | biggest single source file read | `64` | 1-1024 |
| `kit_dir` | use a kit folder on disk instead of the built-in kit | `""` | a folder |
| `secrets_dir` | folder of the per-site token files `<site>.env` (`NAME=value` lines); `~` = your home | `"~/.zz-base-secr/as-apps/ws-webs/ww-site-stat"` | a folder (never under the account root) |
| `trash.exe` · `trash.repo` | the git-sync-safe-guard program that moves old files to `zzzz-dele-90da` | `""` | paths |
| `trash.dir` | trash folder when `trash.exe` is empty | `""` = `<account-root>\.trash` | a folder |
| `translate_providers[]` | translation services: `name`, `kind` (`openai` or `nllb`), `base_url`, `model`, `key_env` (the NAME of the variable holding the key; with a key the URL must be `https://`, or `http://` only to 127.0.0.1/localhost), `timeout_s` | one: `local-llama` at `http://127.0.0.1:3010/v1` | see `HOW-TO.md` |

## Host limits (`so-host-limi.json`)
| Setting | What it does | Default |
|---|---|---|
| `as_of` | the date these numbers were checked | `2026-10-25` |
| `warn_pct` | warn when a limit is this full | `80` (stop at 100) |
| `sitemap_urls` · `sitemap_mib` | split the sitemap past these | `50000` · `50` |
| `pages` · `workers` | files 20000, file 25 MiB, header rules 100, header line 2000 chars, redirects 2000 static + 100 dynamic | Cloudflare free plan |
| `s3` | routing rules | `50` |
| `github_pages` | whole site | `1024` MiB |
| `netlify` · `nginx` · `apache` · `plain` | no limits checked | `0` = none |
| `dns.<host>` | the DNS lines `domain dns-plan` prints (`{host}`, `{project}` filled in) | per host |

## Site settings (`sites\<domain>\00-config-site.json`)
| Setting | What it does | Default | Allowed |
|---|---|---|---|
| `kind` | normal site or a redirect stub for a moved domain | `site` | `site` · `redirect` |
| `redirect_to` · `keep_until` | stubs only: the new domain, and the date to keep the stub until | `""` | domain · `YYYY-MM-DD` |
| `domain.primary` | the domain (also the folder name) | set by `new` | lowercase domain |
| `domain.aliases` | other domains that send visitors to this one | `[]` | domains |
| `domain.www` | the www twin | `none` | `none` · `to_apex` · `to_www` |
| `domain.canonical` | force one main address | `""` = `https://<primary>` | `https://<host>` |
| `domain.brand` | site name shown on every page | the domain | text |
| `domain.name` | short name in the footer "© year name" | the brand | text (e.g. `example`) |
| `host.target` | where the site runs | `pages` | `pages` `workers` `netlify` `nginx` `apache` `s3` `github-pages` `plain` |
| `host.project` | Cloudflare project / worker name | from the domain | a-z 0-9 - |
| `host.base_path` | site lives in a sub-folder, e.g. `/blog` | `""` | `/name` |
| `host.options` | `compatibility_date` (Workers), `bucket`, `region` (S3), `server_root` (nginx) | `2026-10-01`, `""`, `""`, `/var/www/site` | text; `server_root` = letters, digits, `/ . _ - ~` |
| `stage.enabled` · `stage.domain` | a hidden test copy (`build --stage`) | `false` · `""` | bool · domain |
| `langs.default` · `langs.list` | main language and the others | `en` · `[]` | codes from the built-in list |
| `base_js` | scripts on every page | `["main.js"]` | names in assets |
| `base_css` | the site's own stylesheets, linked after the kit CSS on every page (restyle the header, footer and pages for one site; the kit stays shared) | `[]` | `.css` names in `source/assets/` |
| `cache.html_s` · `cache.asset_s` | browser cache for pages and media (hashed files: 1 year) | `0` · `86400` | seconds |
| `contact.phone` · `contact.email` | the phone button in the header and the Email item of the share popup (each shows only when set) | `""` · `""` | phone: digits and `+ ( ) . -`; email: `name@host` |
| `contact.tel` | the number the `tel:` links dial, when it differs from the number you show (for example show `0944-255-874`, dial `+84 944 255 874` so callers abroad can reach you) | `""` (the links dial `contact.phone`) | digits and `+ ( ) . -` |
| `contact.reviews.<channel>` | the fbPage, Trustp and Yelp buttons of the header Review popup: `facebook` `trustpilot` `yelp`; a channel you leave empty still works: its button opens that site's home page | `""` | an http(s) URL |
| `contact.social.<network>` | the Follow button (right of Share) in the header: `facebook` `zalo` `tiktok` `youtube` `messenger` `instagram` `x` `telegram` `pinterest` `linkedin` `snapchat` (Email there is `contact.email`); a network you leave empty still works: its button opens that network's home page | `""` | an http(s) URL |
| `contact.review_url` | your Google Maps review link: the "Review" link in the footer and the Google Maps button of the header Review popup | `""` (no link) | an http(s) URL |
| `lists.side_blocks` | which sidebar blocks show, in this order: `contact` (label, the contact form with the message on line 1 and email + Send on line 2, then phone and email), `review` (the 4 review buttons), `follow` (3 buttons and a "more" button that shows the other 9 on hover), `html` (your own content, see `side_html`), `recent`, `pages`, `archive` (months with counts, each opens a month page), `tags`. Tags always sit last, on one row. A block with nothing in it is left out | `["contact","review","follow","html","recent","pages","archive","tags"]` | those 8 names |
| `lists.side_cols` | which sidebar blocks sit in each of the 2 columns, only on screens 601-900px wide: two lists, e.g. `[["contact","review","follow","html"],["recent","pages","archive","tags"]]`; a block you leave out goes to the end of column 2. On other widths (1 column) the `side_blocks` order is used. Without it the browser balances the columns | `[]` | exactly 2 lists of block names |
| `side_html` | your own text in the sidebar: a list of `{ "lang": "en", "title": "Hours", "html": "<p>Mon-Fri 9-17</p>" }`, one entry per language; `title` is optional; the html is used as you write it. To show a Google Map, paste its embed code: Google Maps > Share > Embed a map > copy the `<iframe ...></iframe>` into `html` (use `\"` inside the JSON) | none | list of objects |
| `lists.posts_path` | the folder posts and the post list live in: `posts` gives `/posts/<slug>/` and `/posts/` (also `/<code>/posts/...`); set `blogs` to keep old `/blogs/` addresses | `posts` | a-z 0-9 - (max 30); not `pages` `tags` `archive` `search` `media` `assets` `host` `api` or a language code |
| `lists.side_recent` | how many recent posts the sidebar lists | `5` | 0-20 |
| `security.csp` · `csp_value` | content security policy | `off` · a safe default | `off` `report_only` `enforce` · `csp_value`: one line, no `"` or `\` |
| `security.hsts` | force HTTPS for a year (only when the domain will stay) | `false` | bool |
| `security.referrer` · `permissions_deny` | referrer policy, blocked browser features | `strict-origin-when-cross-origin` · camera, microphone, geolocation | text |
| `media.encoder` · `widths` · `formats` | smaller images | `auto` · `[480,960,1600]` · `["webp"]` | `auto` `none` `cwebp` `ffmpeg` (program paths go in `encoder_paths` of `aa-conf-main.json`) · 16-8192 · `webp` `avif` |
| `markdown.raw_html` | allow HTML inside posts | `true` | bool |
| `seo.feeds` · `og_default` · `description` · `org` | Atom feeds, default share image, site description, organization name/logo/links | `true` · `""` · `""` · empty | |
| `translate.provider` · `fallback` · `model` · `per_type` | translation services by name (`per_type.strings/posts/pages` override) | `""` = off | names from `translate_providers` |
| `translate.keep` | words a translation never changes: labels and keywords like Blog, Page, Contact, About. A UI string that is exactly one of them is copied as it is; the AI is told to leave them in posts and pages | new sites get Home, Blog, Page, Post, Tags, Search, Contact, About, Privacy, Terms, Review, Email | list of short words |
| `translate.en_keys` | UI label groups that always stay in English, in every language: the translator skips them and pages read the English text. Long content (home, pages, posts) is still translated. Groups: `nav` `contact` `post` `list` `tags` `toc` `search` `lang` `theme` `notfound` `footer` `side` `share` `form`. Remove a group to translate it again | all 14 groups | a list of group names, no dots |
| `*-keep-en-<lang>.json` (in the site folder, next to `00-config-site.json`) | words that always stay English in that language, e.g. `10-keep-en-vi.json` = `["blog","email","hotline"]`. `<lang>` must be the exact language code (`vi`, `fr`, `zh`, `ja`, `ko`). The number prefix is only for ordering. When the translator runs, a string that is exactly one of these words is copied as it is, the model is told to keep the words that occur in the text, and an answer that translates one of them is rejected and retried (nothing wrong is saved). Matching ignores case and whole words only | no files = no change | a flat JSON list of strings |
| `rebuild.always` · `rebuild.ignore` | `always: ["media"]` re-makes all images; `ignore` keeps old files of `media` `search` `feeds` `sitemap` `robots` | `[]` | step names |
| `deploy.token_env` · `account_env` | NAMES of the variables with the Cloudflare token and account id | `CLOUDFLARE_API_TOKEN` · `CLOUDFLARE_ACCOUNT_ID` | A-Z 0-9 _ |
| `deploy.preview_branch` · `prod_branch` | Pages branches | `preview` · `main` | a-z 0-9 - |
| `deploy.git_push` · `smoke_base` · `timeout_s` | commit + push first; address for the after-deploy check; wrangler time limit | `false` · `""` · `600` | bool · URL · 10-3600 |
| `workers.names` · `workers.geo_cookie` · `workers.auto_lang` (default true; false = `/` always serves the default language, no redirect by country or browser language) | extra edge workers (e.g. `form-check`: receives the contact form at `/api/form` and forwards it to the `FORM_WEBHOOK` secret you set in the Cloudflare dashboard, with page, language, referrer, visitor country and city); remember a language picked by country | `[]` · `false` | |
| `lists.per_page` · `related` · `home_recent` | posts per page, related posts, posts on the home page | `10` · `3` · `5` | 1-500 |
| `posts_order` · `pages_order` | fixed order first, then newest (posts) / by folder name (the `/pages/` list) | `[]` | slugs |

---

## Input (`sites\<domain>\source\`)
| Part | Meaning |
|---|---|
| `posts\<slug>\index.md` | a post; `<code>.md` beside it = the same post in that language; other files there are its pictures |
| post header | `title` `description` `date` `updated` `excerpt` `cover` `tags` `author` `draft` `og` `canonical` |
| `pages\<slug>\index.html` | a landing page with its own files; `page.json`: `title desc og canonical robots sitemap langs fingerprint header footer` (`"header": false` / `"footer": false` = no shared site header / footer); `<code>\index.html` = translation (its own `<title>` and `<meta name="description">` win over `page.json`) |
| `pages\<slug>\index.md` | a plain page in Markdown (about, privacy, terms), shown in the kit page template with the site header, sidebar and footer; header: `title` (needed) `description` `date` `updated` `og` `canonical` `draft`; `<code>.md` beside it = the same page in that language; other files there are its pictures; a folder holds `index.html` or `index.md`, never both, and no `page.json` | 
| `home.md` · `home.<code>.md` · `404.md` · `404.<code>.md` | home and not-found pages |
| `media\` · `static\` · `assets\` | pictures at `/media/`, files copied to the top (favicon, ads.txt), your own CSS/JS |
| `i18n\<default>.json` · `i18n\langs\<code>.json` | texts of menus and labels (`nav.blogs` `nav.pages` `search.placeholder` `contact.phone` `contact.email` `theme.toggle` `share.title` `share.follow` `share.share` `share.copied` `share.more` `share.less` `form.message` `form.email` `form.send` `form.sending` `form.sent` `form.saved` `form.bad_email` `form.bad_message` `form.fail` `form.opening` `list.no_pages`) |
| `templates\` `partials\` `components\` `workers\` | your own copies override the built-in ones |
| `redirects.json` | `[{"from":"/old/","to":"/new/","code":301}]`; codes 301 302 307 308 only; `from`/`to` use letters, digits and `/ . _ ~ % - * :` (plus `? & = + #` in `to`) |
| `{{site.brand}}` `{{i18n:nav.home}}` `{{c:video src="..."}}` | tokens; components: `video audio gallery figure callout tabs tab details toc table code` |

## Output
| Item | Value |
|---|---|
| `sites\<domain>\deploy\` | the website; `host\` = host settings (bulk-redirects.csv, nginx.conf, wrangler.jsonc, s3 files) |
| `sites\<domain>\00-urls.json` | every address of the site |
| `exports\<domain>-<host>.zip` | `export` result with `MIGRATE.md` |
| `.cache\<domain>\state.db` | the program's memory: what was built, translated, deployed |
| `.trash\` | old files moved here (when no trash program is set) |
