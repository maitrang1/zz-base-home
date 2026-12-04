# How to use aa-zown-dcom
Run every command from any folder. The program is `~/zz-base-home/as-apps/ws-webs/aa-zown-dcom/zig-out/bin/aa-zown-dcom` (add `.exe` on Windows).

## Check the site files
1. Run `aa-zown-dcom stat`.
2. Read the counts: languages, posts, pages.
```
aa-zown-dcom 0.1.0: 41/41 langs, 7 posts, 4 pages, out <data folder>/deploy (missing), secrets found
```

## Build the site
1. Run `aa-zown-dcom build` to see the counts. Nothing is written.
```
dry-run (nothing written; add --live) 41 langs: 123 pages + 287 posts, sitemap 410 urls, 404 41, assets 23 -> 455 files, 9086162 bytes, out <data folder>/deploy
```
2. Run `aa-zown-dcom build --live` to write the site.
3. One language only: add `--lang vi`. One post only: add `--slug <post-name>`. No posts: add `--core`.

## Look at the site on your computer
1. Build first: `aa-zown-dcom build --live`.
2. Run `aa-zown-dcom serve`. Another port: add `--port 4100`.
```
serving http://127.0.0.1:4100/ from <data folder>/deploy (Ctrl-C to stop)
```
3. Open the address in your browser. Only this computer can reach it.
4. Press Ctrl-C to stop.

## Start a new post
1. Run `aa-zown-dcom post new --slug my-first-post --title "My First Post"`. Nothing is written.
```
dry-run (nothing written; add --live) would create <site folder>/source/blogs/my-first-post.md
```
2. Add `--live` to write the file. The slug uses a-z, 0-9 and `-`.
3. Write the post in that file, then run `build --live`.

## Remove a post
1. Run `aa-zown-dcom post rm --slug my-first-post`. It lists every file it would move. Nothing moves.
```
dry-run (nothing moved; add --live) post my-first-post: 41 items + blog_orde entry
```
2. Add `--live`. The post, its translations and its built pages move into `zz-dele-auto/`. Nothing is deleted.
```
moved post my-first-post: 41 items to <zz-dele-auto folder>, blog_orde updated; run: aa-zown-dcom build --live
```
3. Run `aa-zown-dcom build --live` so the blog list drops the post.

## Find problems before publishing
1. Run `aa-zown-dcom chek`.
2. Read each warning line. Fix the text in `source/`, then run `build --live` again.
3. Exit 3 means it found something. Exit 0 means clean.
```
chek: 0 unresolved tokens, 0 translation gaps, 0 stray folders
```

## Publish to Cloudflare Pages
1. Build first: `aa-zown-dcom build --live`.
2. Put your token and account id in the secrets file `~/.zz-base-home-secr/as-apps/ws-webs/aa-zown-dcom/config.secrets.json` as `"cfApiToken"` and `"cfAccountId"`, or set the env vars `CLOUDFLARE_API_TOKEN` and `CLOUDFLARE_ACCOUNT_ID`.
3. See the plan: `aa-zown-dcom depl`. Nothing is sent.
```
dry-run (nothing sent; add --live) project zzown branch main: 476 files, 9597400 bytes, manifest 35d9f369e3fb7eacc6f2c0b43fb053f2
```
4. Send it: `aa-zown-dcom depl --live`. The last line shows the new address.

## Errors
| Message | Fix |
|---|---|
| bad config | Fix the key named above, or remove `aa-conf-main.json` for defaults |
| site source problem | Restore the file named above under `source/` |
| bad blog post | Start the post with a `---` block that ends with `---` |
| another run is active | Wait for the other run to end |
| out folder is not a built site | Run `build --live` first |
| token or account id missing | Set the token and account id (see Publish) |
| api refused | Check the token rights, the account id and the project name `zzown` |
| port is busy | Pick another port: `serve --port 4100` |
| post already exists | Pick another slug |
| post not found | Use the file name in `source/blogs/` without `.md` |
| move failed | Move the named file or folder into `zz-dele-auto` by hand (a move cannot cross drives) |
