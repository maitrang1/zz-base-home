# tr-tran-blog

Translate a blog post into every language of your site, on your own computer. No cloud, no fee per word.

## What it does
- Reads one English post and writes one translated file per language.
- Keeps code, links, the email form and the page shape as they are.
- Prints one line per finished language, so you can fix each file right away.
- Checks every translated file against the English one and lists the usual damage.

The English post is never changed. Nothing is deleted. An older translation moves aside.

## Requirements
- Windows or Linux (macOS builds, not tested).
- A local translate server on `http://127.0.0.1:8000` (the NLLB-200 model). Setup is in HOW-TO.
- A site folder with `source/blogs/<post>.md` and `source/docs/langs.json`.

## Quick start
1. Check the server and the site:
```
~/zz-base-home/as-apps/ai-mind/tr-tran-blog/zig-out/bin/tr-tran-blog stat
```
2. Preview a post. Nothing is written:
```
~/zz-base-home/as-apps/ai-mind/tr-tran-blog/zig-out/bin/tr-tran-blog tran --slug my-post
```
3. Add `--live` to translate. Then run `chek --slug my-post`. Steps are in HOW-TO.

Files land in `<site>/source/blogs-i18n/<language>/<post>.md`.

## Next
- [HOW-TO.md](HOW-TO.md) every command, step by step, and the model server setup
- [CONFIG.md](CONFIG.md) every setting and file
- [UPDATE.md](UPDATE.md) what changed
