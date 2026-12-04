# How to use tr-tran-blog

The program is `~/zz-base-home/as-apps/ai-mind/tr-tran-blog/zig-out/bin/tr-tran-blog`. Commands show a preview first. Add `--live` to write.

## Start the translate server (once per session)
1. Install the parts once: `pip install -r ~/zz-base-home/as-apps/ai-mind/tr-tran-blog/funcs/requirements.txt`, and put the NLLB-200 model (CTranslate2 format) in a folder.
2. Run the server from the `funcs` folder. Keep the window open until it says `Application startup complete.`:
```
cd ~/zz-base-home/as-apps/ai-mind/tr-tran-blog/funcs && NLLB_DIR=/path/to/nllb-model uvicorn server:app --host 127.0.0.1 --port 8000
```
On Windows set the folder first: `set NLLB_DIR=C:\nllb-model-3.3b`.
3. Check it: `tr-tran-blog stat`
```
tr-tran-blog 0.1.0: server http://127.0.0.1:8000 up, 40 langs (40 with a FLORES code), 7 posts, site <site folder>
```

## Translate a post
1. Preview: `tr-tran-blog tran --slug my-post`. One line per language, then the plan. Nothing is written.
```
  vi vie_Latn (new)
dry-run (nothing written; add --live) tran my-post: 40 langs, 0 have a file, server http://127.0.0.1:8000 up -> <site folder>/source/blogs-i18n
```
2. Add `--live`. Each finished language prints a line:
```
DONE:vi
ALL-DONE 40 ok, 0 failed; next: tr-tran-blog chek --slug my-post
```
3. One language only: add `--lang vi`. Only the first few: add `--limit 3`. Pick up after a stop: add `--skip-have`.
4. A line `FAIL:<lang> NetFail` means that language wrote nothing. Run again with `--skip-have`.

## Check the result
1. Run `tr-tran-blog chek --slug my-post`.
```
FIND vi title ends with a period
MISS ar
my-post: 39 checked, 1 missing, 1 findings
```
2. Fix each line by hand, then run it again. Exit code 3 means something is left.
3. For a program to read: add `--json`.

## Fix repeat mistakes with a glossary
1. Create `<data folder>/glossary-of-terms.json`:
```
{"_global":{"fixes":[["wrong","right"]]},"es":{"fixes":[["llave","tecla"]]}}
```
2. The next `tran --live` applies it after the model, longest find first. Plain text match, no patterns.

## If something goes wrong
| Message | Fix |
|---|---|
| translate server not reachable | Start the server (first section), then run again. |
| translate request failed | The server timed out or stopped. Check its window, run again with `--skip-have`. |
| post not found | Use the file name in `source/blogs/` without `.md`. |
| no languages | Check `source/docs/langs.json`, or the `--lang` code. |
| bad blog post | Start the post with a `---` block that ends with `---`. |
| bad glossary | The file must look like the example above. |
| findings | Fix each `FIND` or `MISS` line, run `chek` again. |
| another run is active | Wait for the other run to end. |
| bad config | Fix the key the line names, or remove `aa-conf-main.json`. |
