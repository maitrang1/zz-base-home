# Update
## 2026-12-11
Added: a Privacy Policy page at `/privacy/` in 41 languages. Each such page is one `source/pages/<name>.md` file; translations sit in `source/pages-i18n/<lang>/`. `.html` files there are landing pages.
Added: a Terms of Service page at `/terms/` in 41 languages.
Added: 11 more pages in 41 languages: data deletion, account deletion, contact, pricing, refund, cancellation, shipping, payment, complaints, warranty and donation.
Changed: the menu reads BLOG and PAGE. PAGE shows in every language and links to Trust & Legal and, where there are some, Landing Pages.
Added: list pages at `/trust-legal/` and `/landing-pages/` with date, title and search, like the blog list.
Changed: landing pages now work like posts, at `/vi/pages/<name>/` with shorter names. Old addresses redirect (`redi_list`).
Changed: legal pages have two-word addresses, for example `/privacy-policy/` (no redirects from the short ones). `/contact/` is its own page with the message form and two lines under it; the footer Contact link points there (the home page keeps `/#contact`). The About page is listed on `/trust-legal/`. Site text says "app", not "tool".
Changed: the Privacy Policy says Google ads may set cookies.
Changed: the header and footer menus open on mouse hover; phones still tap.
Fixed: running the tests can no longer publish a test site to the live website.
## 2026-12-03
Changed: `serve` now opens on port 4100 by default, because the scheduler holds 4000. Use `--port` to pick another.
Added: `serve` shows the built site on your computer. `post new` starts a post. `post rm` moves a post, its translations and its built pages aside.
Added: `funcs/zm-zipp-post-matc`, a small app that matches share zips to blog posts.
Changed: the old helper scripts now live in `funcs/`. The server, post delete and zip matcher moved into the program or were ported.
Added: the first version. `stat`, `build`, `chek` and `depl` replace the old Node build of zzown.com.
Added: the old site guides, prompts and audit, kept word for word in `do-docs-deve/`.
Added: the site is built the same way as before, byte for byte for every page except blog posts, which differ only in blank space between tags.
