# Config
## Program
File `aa-conf-main.json` beside the program (or `--conf <file>`). Run `zz-zown-dcom help`. Output: the site folder. Built with Zig 0.17.0.

## Settings
| Name | Does | Default | Allowed |
|---|---|---|---|
| data_dirz_wind / data_dirz_unix | Data folder (site output, run lock) | `E:\.zz-base-part\as-apps\ws-webs\zz-zown-dcom` / `~/.zz-base-part/as-apps/ws-webs/zz-zown-dcom` | any path |
| secr_dirz_wind / secr_dirz_unix | Secrets folder | `~\.zz-base-secr\as-apps\ws-webs\zz-zown-dcom` / `~/.zz-base-secr/as-apps/ws-webs/zz-zown-dcom` | any path |
| secr_file_name | Secrets file name | config.secrets.json | text |
| site_urlz | Site address in links and the sitemap | https://zzown.com | https, no trailing slash |
| site_wwwz | www address | https://www.zzown.com | https |
| cach_asst / cach_html | Browser cache seconds for assets / pages (0 = always recheck, so a deploy shows at once) | 0 / 3600 | 0 to 31536000 |
| base_jsxx | Scripts on every page | main.js, lang-switcher.js | list of paths |
| modu_jsxx | Module scripts on every page | contact-form.js | list of paths |
| lang_list | Languages to build (empty = all in langs.json) | 41 codes | list of codes |
| rbld_alwy / rbld_igno | Steps to always run / skip: assets inject deploy sitemap 404 home about blogs | all always | list |
| blog_buil | Posts to build when `--core` is used | none | list of post names |
| blog_orde | Posts pinned to the top of the blog list | 2 posts | list of post names |
| page_orde | Landing pages pinned first on the Landing Pages list. Pages sit in `source/pages/` (English) and `source/pages-i18n/<lang>/`, and take their date from `<meta name="date" content="YYYY-MM-DD">` | 4 pages | list of page names |
| redi_list | Moved addresses: each line is `/old /new`, sent as a 301 redirect | 18 lines | two paths starting with `/` |
| lega_list | Plain text pages such as privacy. Each name needs `source/templates/<name>.html` and an `en.json` section (`-` written as `_`) | privacy-policy, terms-service, data-deletion, account-deletion, contact, pricing-policy, refund-policy, cancellation-policy, shipping-policy, payment-methods, complaints-process, warranty-policy, donation-policy | small letters, digits, `-` |
| orgz_name / orgz_logo / orgz_slog | Organization name, logo address, slogan in the page data | zzOwn, logo url, slogan | text |
| pags_time_mill | Wait limit per Cloudflare call (ms) | 120000 | 1000 to 600000 |
| pags_api_urlz | Cloudflare API address | https://api.cloudflare.com/client/v4 | https, no trailing slash |
| pags_proj_name | Pages project name | zzown | text |
| pags_brnc_name | Deploy branch | main | text |
| pags_tokn_envz / pags_acct_envz | Env var names for the token and account id | CLOUDFLARE_API_TOKEN / CLOUDFLARE_ACCOUNT_ID | text |

## Input
`source/` folder: `docs/langs.json`, `i18n/en.json`, `i18n/langs/<lang>.json`, `templates/`, `partials/`, `blogs/`, `blogs-i18n/<lang>/`, `pages/`, `assets/`; plus `so-lang-meta.json`.

## Output
`<data folder>/deploy/`: pages per language, `sitemap.xml`, `robots.txt`, `_headers`, `_redirects`, `404.html`, `assets/`, `pages/`.

## Files
`site.lock` (one run at a time) in the data folder. Secrets file keys: `cfApiToken`, `cfAccountId`, `gasUrl`, `gasSecret`.
`post new` writes `source/blogs/<slug>.md`. `post rm` moves files into `zz-dele-auto/` and removes the slug from `blog_orde` in the config file.
