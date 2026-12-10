#!/usr/bin/env bash
# =====================================================================
# Des: End-to-end test of every command against the real exe - fixture site, golden output per host target, guards sabotaged once, loopback mocks and a fake wrangler only, temp folders only
# Flo: build exe > mock + fake wrangler > fixture site > build/rebuild/golden > check + sabotage > new --from > serve > translate > export/import round trip > domain move + check-moved + undo > deploy plan/live/replay/fail > summary
# Cre: 2026-10-26                          - | Mod: 2026-10-26
# Who: zzOWN.com - Own Fast. Work Faster.  - | Ema: zzown.com@gmail.com
# Inp: env UPDATE_GOLDEN=1 rewrites tests/golden (needs zig 0.17.0, node, curl on PATH)
# Out: PASS/FAIL lines + "e2e: N passed, M failed"; exit 0 only when all pass
# Run: cd ~/zz-base-home/as-apps/ws-webs/ww-site-stat && bash tests/e2e.sh
# Exe: n/a
# =====================================================================
set -u
APP="$(cd "$(dirname "$0")/.." && pwd)"
W="$(mktemp -d)"
MOCK_PIDS=""
cleanup() { for p in $MOCK_PIDS; do kill "$p" 2>/dev/null; done; rm -rf "$W"; }
trap cleanup EXIT
unset CLOUDFLARE_API_TOKEN CLOUDFLARE_ACCOUNT_ID FIXTURE_CF_TOKEN FIXTURE_CF_ACCOUNT WEBSITE_CONFIG WEBSITE_ACCOUNT_ROOT
PASS=0; FAIL=0
ok()   { PASS=$((PASS+1)); echo "PASS  $1"; }
bad()  { FAIL=$((FAIL+1)); echo "FAIL  $1  ($2)"; }
want() { if [ "$2" = "$3" ]; then ok "$1"; else bad "$1" "exit $3, wanted $2: $(tail -c 300 "$W/out" 2>/dev/null)"; fi; }
has()  { if grep -q -- "$3" "$2"; then ok "$1"; else bad "$1" "missing '$3'"; fi; }
hasnt(){ if grep -q -- "$3" "$2"; then bad "$1" "found '$3'"; else ok "$1"; fi; }
file() { if [ -f "$2" ]; then ok "$1"; else bad "$1" "no $2"; fi; }
nofile(){ if [ -e "$2" ]; then bad "$1" "$2 exists"; else ok "$1"; fi; }

( cd "$APP" && zig build -Doptimize=${OPT:-debug} --prefix zig-out/dbg >/dev/null ) || { echo "build failed"; exit 1; }
EXE="$APP/zig-out/dbg/bin/ww-site-stat"

# mocks: one good translator/smoke/301 server, one that breaks structure ----
start_mock() { local out="$1"; shift; env "$@" node "$APP/tests/mock-web.mjs" 0 > "$out" 2>&1 & MOCK_PIDS="$MOCK_PIDS $!"; for i in $(seq 1 50); do grep -q "^port" "$out" 2>/dev/null && break; sleep 0.1; done; sed -n 's/^port //p' "$out"; }
PORT=$(start_mock "$W/mock.out" MOCK_NEW=https://fixture-new.example.com MOCK_LOG="$W/mock.log")
BADPORT=$(start_mock "$W/mockbad.out" MOCK_BAD=1)
LOSEPORT=$(start_mock "$W/mocklose.out" MOCK_LOSE=promo)
[ -n "$PORT" ] && [ -n "$BADPORT" ] && ok "mock servers listen" || { bad "mock servers listen" "no port"; exit 1; }

R="$W/acct"; R2="$W/acct2"; mkdir -p "$R" "$R2"
cat > "$W/c.json" <<EOF
{
"account_root": "$R",
"secrets_dir": "$W/secr",
"wrangler_path": "$APP/tests/fake-wrangler.sh",
"net_timeout_s": 5,
"translate_providers": [
{ "name": "mock", "kind": "openai", "base_url": "http://127.0.0.1:$PORT/v1", "model": "m", "key_env": "", "timeout_s": 20 },
{ "name": "mockbad", "kind": "openai", "base_url": "http://127.0.0.1:$BADPORT/v1", "model": "m", "key_env": "", "timeout_s": 20 },
{ "name": "mocklose", "kind": "openai", "base_url": "http://127.0.0.1:$LOSEPORT/v1", "model": "m", "key_env": "", "timeout_s": 20 }
]
}
EOF
cp "$APP/so-host-limi.json" "$W/so-host-limi.json"
X() { "$EXE" "$@" --config "$W/c.json"; }
S="fixture.example.com"; SD="$R/sites/$S"
mkdir -p "$R/sites"; cp -r "$APP/tests/fixtures/site" "$SD"
printf '[{"id":"%s","enabled":true}]\n' "$S" > "$R/00-config-sites.json"

# build, rebuild, outputs ----
X build > "$W/out" 2>&1; want "fixture build exits 0" 0 $?
cp "$W/out" "$W/build-warn.out"
for f in index.html vi/index.html posts/first/index.html vi/posts/first/index.html posts/second/index.html pages/promo/index.html vi/posts/index.html tags/news/index.html 404.html _headers _redirects _worker.js sitemap.xml robots.txt feed.xml vi/feed.xml search/en/index.json media/dot.png; do file "built $f" "$SD/deploy/$f"; done
file "host bulk-redirects.csv" "$SD/host/bulk-redirects.csv"
file ".build-ok marker" "$SD/.build-ok"
file "00-urls.json" "$SD/00-urls.json"
file "state.db" "$R/.cache/$S/state.db"
ls "$SD/deploy/assets/p/promo/" | grep -q '^bg\.[0-9a-f]*\.png$' && ok "landing assets hashed under /assets/p/" || bad "landing assets hashed under /assets/p/" "$(ls "$SD/deploy/assets/p/promo/")"
has "landing css points at the hashed image" "$(ls "$SD"/deploy/assets/p/promo/style.*.css)" "/assets/p/promo/bg."
has "post has width/height from the PNG" "$SD/deploy/posts/first/index.html" 'width="64" height="48"'
has "tabs component rendered" "$SD/deploy/posts/first/index.html" 'data-tab-title="Two"'
has "CSV table component rendered" "$SD/deploy/posts/first/index.html" '<td>Pro, yearly</td>'
# Markdown pages (pages/<slug>/index.md) ----
file "md page built" "$SD/deploy/pages/terms/index.html"
has "md page uses the kit page template (h1 + content)" "$SD/deploy/pages/terms/index.html" '<h1>Terms</h1>'
has "md page has a contents box (2 headings)" "$SD/deploy/pages/terms/index.html" 'class="toc"'
has "md page has the left sidebar" "$SD/deploy/pages/terms/index.html" 'class="k-side"'
has "md page is in the sitemap" "$SD/deploy/sitemap.xml" 'https://fixture.example.com/pages/terms/'
has "md page is in the /pages/ list" "$SD/deploy/pages/index.html" 'href="/pages/terms/"'
has "hreflang pairs in the sitemap" "$SD/deploy/sitemap.xml" 'hreflang="vi" href="https://fixture.example.com/vi/posts/first/"'
hasnt "second post (no vi) has no hreflang" "$SD/deploy/sitemap.xml" '/vi/posts/second/'
has "worker routes / by language" "$SD/deploy/_worker.js" '"homes":\["vi"\]'
has "proxy-free redirects" "$SD/deploy/_redirects" '/legacy/\* /posts/:splat 301'
has "alias one-hop row" "$SD/host/bulk-redirects.csv" 'fixture-old.example.com/old-promo/,https://fixture.example.com/pages/promo/'
has "JSON-LD organization on home" "$SD/deploy/index.html" '"@type":"Organization"'
node -e 'JSON.parse(require("fs").readFileSync(process.argv[1],"utf8").match(/<script type="application\/ld\+json">(.*?)<\/script>/)[1].replace(/<\\\//g,"</"))' "$SD/deploy/posts/first/index.html" && ok "post JSON-LD is valid JSON" || bad "post JSON-LD is valid JSON" "parse error"
has "landing pages list (/pages/) lists the promo page" "$SD/deploy/pages/index.html" 'href="/pages/promo/"'
has "a landing page gets the shared header" "$SD/deploy/pages/promo/index.html" 'class="k-head"'
has "a landing page gets the theme script" "$SD/deploy/pages/promo/index.html" 'sessionStorage.getItem("theme")'
hasnt "a landing page never gets main.css" "$SD/deploy/pages/promo/index.html" 'assets/main\.[0-9a-f]*\.css'
has "kit pages have the left sidebar" "$SD/deploy/posts/first/index.html" 'class="k-side"'
has "sidebar lists recent posts" "$SD/deploy/posts/first/index.html" 'class="k-side-block"'
has "sidebar archive: month with its count" "$SD/deploy/posts/first/index.html" 'href="/archive/2026-09/" title="2026-09 (2)"'
file "archive month page" "$SD/deploy/archive/2026-09/index.html"
has "archive month page lists its posts" "$SD/deploy/archive/2026-09/index.html" 'href="/posts/second/"'
has "sidebar contact: phone and email" "$SD/deploy/posts/first/index.html" 'href="tel:+84900000000"'
has "sidebar review: 4 live tiles (set link + home fallbacks)" "$SD/deploy/posts/first/index.html" '<h2>Review</h2><div class="k-share-grid k-side-grid"><a class="k-soc" target="_blank" rel="noopener noreferrer" title="Google Maps" href="https://g.page/r/fixture/review">'
has "sidebar review: Yelp falls back to its home" "$SD/deploy/posts/first/index.html" 'title="Yelp" href="https://www.yelp.com/"'
has "sidebar follow: first 3 tiles, then a more button" "$SD/deploy/posts/first/index.html" '<h2>Follow</h2><div class="k-share k-side-follow"><div class="k-share-grid k-side-grid"><a class="k-soc" title="Email" href="mailto:hi@fixture.example.com">'
has "sidebar follow: the other 9 sit in the hover list" "$SD/deploy/posts/first/index.html" 'data-inline hidden><div class="k-share-grid k-side-grid"><a class="k-soc" target="_blank" rel="noopener noreferrer" title="TikTok"'
H=$(grep -o '<h2>[^<]*</h2>' "$SD/deploy/posts/first/index.html" | sed 's/<[^>]*>//g' | head -8 | tr '\n' ','); if [ "$H" = "Contact,Review,Follow,Map,Recent posts,Pages,Archive,Tags," ]; then ok "sidebar order: contact, review, follow, html, recent, pages, archive, tags"; else bad "sidebar order" "got $H"; fi
if grep -q 'data-side-cols="contact,review,follow,html|recent,pages,archive,tags"' "$SD/deploy/posts/first/index.html" && grep -q '<div data-b="tags">' "$SD/deploy/posts/first/index.html"; then ok "side_cols: marker lists both columns, blocks carry data-b"; else bad "side_cols" "marker or data-b missing"; fi
has "sidebar custom html for its language" "$SD/deploy/posts/first/index.html" '<p>Mon-Fri 9-17</p>'
hasnt "custom html is only in its language" "$SD/deploy/vi/posts/first/index.html" 'Mon-Fri'
has "sidebar lists the landing pages" "$SD/deploy/posts/first/index.html" 'href="/pages/promo/"'
hasnt "a landing page has no sidebar" "$SD/deploy/pages/promo/index.html" 'class="k-side"'
has "a landing page gets the shared footer" "$SD/deploy/pages/promo/index.html" 'class="k-foot"'
has "footer: back to top and the brand home link" "$SD/deploy/index.html" 'class="k-foot-brand" href="/"'
hasnt "footer: no Contact link without a contact page" "$SD/deploy/index.html" '>Contact</a>'
has "a landing page lists every language in its menu" "$SD/deploy/pages/promo/index.html" 'hreflang="vi"'
has "a missing translation is warned about" "$W/build-warn.out" 'no vi version'
has "header: logo links home" "$SD/deploy/index.html" 'class="k-logo" href="/"'
has "header: brand links home" "$SD/deploy/index.html" 'class="k-brand" href="/"'
has "header: a search input bar (wide screens)" "$SD/deploy/index.html" '<input type="search" name="q" placeholder="'
has "header: a menu button (the ☰ panel)" "$SD/deploy/index.html" 'data-menu-toggle'
has "header: Blog link" "$SD/deploy/index.html" '>Blog</a>'
has "header: Pages link even with no landing page for vi" "$SD/deploy/vi/index.html" '<a href="/pages/">Page</a>'
has "header has a Pages link" "$SD/deploy/index.html" '<a href="/pages/">'
hasnt "header has no Tags link" "$SD/deploy/index.html" '<a href="/tags/">'
has "a language without pages links to the default list" "$SD/deploy/vi/index.html" '<a href="/pages/">'
X build > "$W/out" 2>&1; has "a second build writes nothing" "$W/out" "(0 written"
echo stray > "$SD/deploy/stray-left.html"; X build > /dev/null 2>&1
test ! -e "$SD/deploy/stray-left.html" && ls "$R"/.trash/"$S"/*/stray-left.html > /dev/null 2>&1 && ok "a stray file in deploy/ goes to the trash (audit A05)" || bad "a stray file in deploy/ goes to the trash (audit A05)" "$(ls "$SD/deploy" | head -3)"

# golden: same input, same bytes, for every target ----
mkdir -p "$APP/tests/golden"
node "$APP/tests/tree-sums.mjs" "$SD/deploy" > "$W/pages.deploy"
if [ "${UPDATE_GOLDEN:-0}" = 1 ] || [ ! -f "$APP/tests/golden/pages.deploy.sha256" ]; then cp "$W/pages.deploy" "$APP/tests/golden/pages.deploy.sha256"; echo "note: golden pages.deploy written"; fi
diff -q "$W/pages.deploy" "$APP/tests/golden/pages.deploy.sha256" > /dev/null && ok "deploy/ matches the golden list" || bad "deploy/ matches the golden list" "$(diff "$W/pages.deploy" "$APP/tests/golden/pages.deploy.sha256" | head -5)"
for t in pages workers netlify nginx apache s3 github-pages plain; do
X export "$S" --target "$t" --out "$W/exp-$t.zip" > "$W/out" 2>&1; want "export --target $t" 0 $?
node "$APP/tests/tree-sums.mjs" "$W/exp-$t.zip" > "$W/exp-$t.sums"
G="$APP/tests/golden/export-$t.sha256"
if [ "${UPDATE_GOLDEN:-0}" = 1 ] || [ ! -f "$G" ]; then cp "$W/exp-$t.sums" "$G"; echo "note: golden export-$t written"; fi
diff -q "$W/exp-$t.sums" "$G" > /dev/null && ok "export $t matches the golden list" || bad "export $t matches the golden list" "$(diff "$W/exp-$t.sums" "$G" | head -5)"
done
grep -q "  host/nginx.conf$" "$W/exp-nginx.sums" && ok "nginx export carries nginx.conf" || bad "nginx export carries nginx.conf" "missing"
grep -q "  deploy/.htaccess$" "$W/exp-apache.sums" && ok "apache export carries .htaccess" || bad "apache export carries .htaccess" "missing"
grep -q "  host/s3-routing-rules.json$" "$W/exp-s3.sums" && ok "s3 export carries routing rules" || bad "s3 export carries routing rules" "missing"
grep -q "  deploy/old-promo/index.html$" "$W/exp-github-pages.sums" && ok "github-pages turns a redirect into a page" || bad "github-pages turns a redirect into a page" "missing"
grep -q "  host/wrangler.jsonc$" "$W/exp-workers.sums" && ok "workers export carries wrangler.jsonc" || bad "workers export carries wrangler.jsonc" "missing"
grep -q "\.secrets" "$W/exp-pages.sums" && bad "exports never hold secrets" "found .secrets" || ok "exports never hold secrets"
diff -q <(node "$APP/tests/tree-sums.mjs" "$SD/deploy") "$W/pages.deploy" > /dev/null && ok "exports did not touch the real deploy/" || bad "exports did not touch the real deploy/" "changed"

# check and its findings ----
X check > "$W/out" 2>&1; want "check on a clean site exits 0" 0 $?
P="$SD/source/posts/second/index.md"; cp "$P" "$W/p.bak"
printf '\nSee [nothing](/missing-page/).\n' >> "$P"
X check > "$W/out" 2>&1; want "a broken link: check exits 3" 3 $?
has "the broken link is named" "$W/out" "/missing-page/"
cp "$W/p.bak" "$P"
printf '\n{{page.nope}}\n' >> "$P"
X build > "$W/out" 2>&1; want "an unknown token fails the build" 2 $?
LINE=$(grep -n "page.nope" "$P" | cut -d: -f1)
has "the token error names file and line" "$W/out" "source/posts/second/index.md:$LINE"
cp "$W/p.bak" "$P"
printf '\nOld [link](https://fixture-old.example.com/x/).\n' >> "$P"
X build > "$W/out" 2>&1; want "a literal old domain fails the build" 2 $?
cp "$W/p.bak" "$P"
cp "$SD/source/redirects.json" "$W/r.bak"; printf '[{"from":"/api/*","to":"https://x.test/:splat","code":200}]\n' > "$SD/source/redirects.json"
X build > "$W/out" 2>&1; want "a proxy (200) rule fails the build" 2 $?
printf '[{"from":"/a/","to":"/b/","code":301},{"from":"/b/","to":"/c/","code":301}]\n' > "$SD/source/redirects.json"
X build > "$W/out" 2>&1; want "a redirect chain fails the build" 2 $?
cp "$W/r.bak" "$SD/source/redirects.json"
printf -- '---\ntitle: Dieu khoan\n---\n\n## Su dung\n\nHay tu te.\n' > "$SD/source/pages/terms/vi.md"
X build > "$W/out" 2>&1; want "a vi copy of a md page builds" 0 $?
has "md page vi has its own text" "$SD/deploy/vi/pages/terms/index.html" 'Hay tu te'
has "md page hreflang pair" "$SD/deploy/sitemap.xml" 'hreflang="vi" href="https://fixture.example.com/vi/pages/terms/"'
rm "$SD/source/pages/terms/vi.md"
printf '<html><head></head><body></body></html>\n' > "$SD/source/pages/terms/index.html"
X build > "$W/out" 2>&1; want "a page folder with index.html and index.md fails" 2 $?
has "that error names the page" "$W/out" "source/pages/terms"
mv "$SD/source/pages/terms/index.html" "$W/terms-index.html.bak"
printf '{}\n' > "$SD/source/pages/terms/page.json"
X build > "$W/out" 2>&1; want "page.json beside index.md fails" 2 $?
mv "$SD/source/pages/terms/page.json" "$W/terms-page.json.bak"
X build > "$W/out" 2>&1; want "restored sources build again" 0 $?

# disabled site writes nothing ----
before=$(node "$APP/tests/tree-sums.mjs" "$SD/deploy" | sha256sum)
X off "$S" > /dev/null 2>&1
printf '\nChanged while off.\n' >> "$P"
X build --site "$S" > "$W/out" 2>&1; want "an off site is refused" 3 $?
X build > "$W/out" 2>&1; has "build all skips an off site" "$W/out" "no site is on"
after=$(node "$APP/tests/tree-sums.mjs" "$SD/deploy" | sha256sum)
[ "$before" = "$after" ] && ok "an off site's deploy/ is untouched" || bad "an off site's deploy/ is untouched" "changed"
cp "$W/p.bak" "$P"; X on "$S" > /dev/null 2>&1

# new and --from ----
X new copy.example.com --from "$S" > "$W/out" 2>&1; want "new --from exits 0" 0 $?
file "the copy has the posts" "$R/sites/copy.example.com/source/posts/first/vi.md"
nofile "the copy has no deploy/" "$R/sites/copy.example.com/deploy"
has "the copy got its own domain" "$R/sites/copy.example.com/00-config-site.json" '"primary": "copy.example.com"'
X new thin.example.com --from "$S" --no-posts > /dev/null 2>&1
nofile "--no-posts leaves the posts" "$R/sites/thin.example.com/source/posts/first"
X new copy.example.com > "$W/out" 2>&1; want "new on an existing site exits 2" 2 $?

# lists.posts_path: default posts, opt-in blogs, bad value refused ----
node -e 'const f=process.argv[1];const c=JSON.parse(require("fs").readFileSync(f));c.lists.posts_path="blogs";require("fs").writeFileSync(f,JSON.stringify(c,null,2))' "$R/sites/copy.example.com/00-config-site.json"
sed -i 's#/posts/#/blogs/#g' "$R"/sites/copy.example.com/source/posts/*/*.md
X on copy.example.com > /dev/null 2>&1
X build --site copy.example.com > "$W/out" 2>&1; want "posts_path blogs builds" 0 $?
file "posts_path blogs: post under blogs/" "$R/sites/copy.example.com/deploy/blogs/first/index.html"
nofile "posts_path blogs: nothing under posts/" "$R/sites/copy.example.com/deploy/posts"
node -e 'const f=process.argv[1];const c=JSON.parse(require("fs").readFileSync(f));c.lists.posts_path="pages";require("fs").writeFileSync(f,JSON.stringify(c,null,2))' "$R/sites/copy.example.com/00-config-site.json"
X build --site copy.example.com > "$W/out" 2>&1; want "posts_path pages (reserved) exits 2" 2 $?
has "posts_path error names the key" "$W/out" "lists.posts_path"
node -e 'const f=process.argv[1];const c=JSON.parse(require("fs").readFileSync(f));c.lists.posts_path="blogs";require("fs").writeFileSync(f,JSON.stringify(c,null,2))' "$R/sites/copy.example.com/00-config-site.json"

# serve ----
X serve --site "$S" --port 0 --max 3 > "$W/serve.out" 2>&1 & SV=$!
for i in $(seq 1 50); do grep -q "serving" "$W/serve.out" 2>/dev/null && break; sleep 0.1; done
SP=$(grep -o '127.0.0.1:[0-9]*' "$W/serve.out" | head -1 | cut -d: -f2)
[ "$(curl -s -o /dev/null -w '%{http_code}' "http://127.0.0.1:$SP/")" = 200 ] && ok "serve: home 200" || bad "serve: home 200" "port $SP"
[ "$(curl -s -o /dev/null -w '%{http_code}' "http://127.0.0.1:$SP/vi/posts/first/")" = 200 ] && ok "serve: vi post 200" || bad "serve: vi post 200" ""
[ "$(curl -s -o /dev/null -w '%{http_code}' "http://127.0.0.1:$SP/nope/")" = 404 ] && ok "serve: unknown 404" || bad "serve: unknown 404" ""
wait $SV; want "serve ends after --max" 0 $?
# a fixed port: a second server is refused, a restart at once works (reuse_address also sets SO_REUSEPORT) ----
FP=$(node -e 'const s=require("net").createServer().listen(0,"127.0.0.1",()=>{console.log(s.address().port);s.close()})')
X serve --site "$S" --port "$FP" --max 2 > "$W/serve1.out" 2>&1 & SV1=$!
for i in $(seq 1 50); do grep -q "serving" "$W/serve1.out" 2>/dev/null && break; sleep 0.1; done
X serve --site "$S" --port "$FP" > "$W/serve2.out" 2>&1; want "a second serve on a used port exits 1" 1 $?
has "the refusal names the port" "$W/serve2.out" "already in use"
[ "$(curl -s -o /dev/null -w '%{http_code}' "http://127.0.0.1:$FP/")" = 200 ] && ok "the first server still answers" || bad "the first server still answers" ""
curl -s -o /dev/null "http://127.0.0.1:$FP/"; wait $SV1
X serve --site "$S" --port "$FP" --max 1 > "$W/serve3.out" 2>&1 & SV3=$!
for i in $(seq 1 50); do grep -q "serving" "$W/serve3.out" 2>/dev/null && break; sleep 0.1; done
[ "$(curl -s -o /dev/null -w '%{http_code}' "http://127.0.0.1:$FP/")" = 200 ] && ok "serve restarts on the same port at once" || bad "serve restarts on the same port at once" "$(head -2 "$W/serve3.out")"
wait $SV3

# translate ----
X translate > "$W/out" 2>&1; want "translate plan exits 0" 0 $?
has "the plan lists the missing vi post" "$W/out" "posts/second -> vi"
has "the plan lists the missing strings" "$W/out" "strings -> vi"
nofile "a plan writes nothing" "$SD/source/posts/second/vi.md"
X translate --live > "$W/out" 2>&1; want "translate --live exits 0" 0 $?
has "the translated post has the mock's title" "$SD/source/posts/second/vi.md" "title: \[vi\] Second post"
file "the promo page got a vi copy" "$SD/source/pages/promo/vi/index.html"
has "translated strings merged" "$SD/source/i18n/langs/vi.json" '"home": "Trang chủ"'
node -e 'const o=JSON.parse(require("fs").readFileSync(process.argv[1]));process.exit(o.tags.title==="Tags"&&o.list.title==="Blog"?0:1)' "$SD/source/i18n/langs/vi.json"; want "keep words (Tags, Blog) are never translated" 0 $?
has "a normal string is translated" "$SD/source/i18n/langs/vi.json" '\[vi\] Next'
node -e 'const o=JSON.parse(require("fs").readFileSync(process.argv[1]));process.exit(o.post.prev==="Previous"?0:1)' "$SD/source/i18n/langs/vi.json"; want "10-keep-en-vi.json: a string that is a listed word is copied in English" 0 $?
node -e 'const o=JSON.parse(require("fs").readFileSync(process.argv[1]));process.exit(o.footer===undefined&&o.side===undefined?0:1)' "$SD/source/i18n/langs/vi.json"; want "translate.en_keys: locked groups (footer, side) are never sent to the translator" 0 $?
X translate > "$W/out" 2>&1; has "nothing left to translate" "$W/out" "0 translations planned"
mv "$SD/source/pages/promo/vi" "$W/promo-vi.moved"
node -e 'const f=process.argv[1];const c=JSON.parse(require("fs").readFileSync(f));c.translate.provider="mocklose";require("fs").writeFileSync(f,JSON.stringify(c,null,2))' "$SD/00-config-site.json"
X translate --live --only pages > "$W/out" 2>&1; want "10-keep-en-vi.json: an answer that translates a listed word is rejected" 1 $?
has "the rejection names the word" "$W/out" "the English word \"promo\" was translated"
nofile "the rejected page is not written" "$SD/source/pages/promo/vi/index.html"
node -e 'const f=process.argv[1];const c=JSON.parse(require("fs").readFileSync(f));c.translate.provider="mockbad";require("fs").writeFileSync(f,JSON.stringify(c,null,2))' "$SD/00-config-site.json"
X translate --live --only pages > "$W/out" 2>&1; want "a structure-breaking answer is not written" 1 $?
nofile "nothing half-written" "$SD/source/pages/promo/vi/index.html"
has "the rejection names the reason" "$W/out" "rejected"
node -e 'const f=process.argv[1];const c=JSON.parse(require("fs").readFileSync(f));c.translate.provider="mockbad";c.translate.fallback="mock";require("fs").writeFileSync(f,JSON.stringify(c,null,2))' "$SD/00-config-site.json"
X translate --live --only pages > "$W/out" 2>&1; want "the fallback provider takes over" 0 $?
file "fallback wrote the page" "$SD/source/pages/promo/vi/index.html"
X build > "$W/out" 2>&1; want "build with the new translations" 0 $?
file "vi second post built" "$SD/deploy/vi/posts/second/index.html"

# export / import round trip ----
X export "$S" > "$W/out" 2>&1; want "export exits 0" 0 $?
ZIP="$R/exports/$S-pages.zip"; file "the zip is in exports/" "$ZIP"
"$EXE" import "$ZIP" --config "$W/c.json" --account-root "$R2" > "$W/out" 2>&1; want "import exits 0" 0 $?
has "an import starts switched off" "$R2/00-config-sites.json" '"enabled": false'
"$EXE" on "$S" --config "$W/c.json" --account-root "$R2" > /dev/null 2>&1
"$EXE" build --config "$W/c.json" --account-root "$R2" > "$W/out" 2>&1; want "the import builds" 0 $?
diff -rq "$SD/deploy" "$R2/sites/$S/deploy" > /dev/null && ok "round trip gives an identical deploy/" || bad "round trip gives an identical deploy/" "$(diff -rq "$SD/deploy" "$R2/sites/$S/deploy" | head -3)"
"$EXE" import "$ZIP" --config "$W/c.json" --account-root "$R2" > "$W/out" 2>&1; want "a second import of the same site exits 2" 2 $?
"$EXE" import "$ZIP" --to copy.example.com --config "$W/c.json" --account-root "$R2" > "$W/out" 2>&1; want "import --to exits 0" 0 $?
has "an import --to gets its own project (audit A13)" "$R2/sites/copy.example.com/00-config-site.json" 'copy-example-com'
X export "$S" > /dev/null 2>&1; ls "$R"/.trash/"$S"/*/"$S-pages.zip" > /dev/null 2>&1 && ok "the old zip went to the trash" || bad "the old zip went to the trash" "not found"

# domain move, check-moved, undo ----
X domain check "$S" --to fixture-new.example.com > "$W/out" 2>&1; want "domain check exits 0" 0 $?
has "dns plan printed" "$W/out" "CNAME fixture-new.example.com fixture-example-com.pages.dev"
X domain move "$S" --to fixture-new.example.com --live > "$W/out" 2>&1; want "domain move --live exits 0" 0 $?
file "the stub is a redirect site" "$R/sites/$S/00-config-site.json"
has "the stub keeps a year" "$R/sites/$S/00-config-site.json" '"kind": "redirect"'
file "the moved site has its prev config" "$R/sites/fixture-new.example.com/00-config-site.prev.json"
has "the stub worker sends to the new domain" "$R/sites/$S/deploy/_worker.js" '"stub":"https://fixture-new.example.com"'
X check-moved "$S" --to "http://127.0.0.1:$PORT/moved" > "$W/out" 2>&1; want "check-moved: one hop, query kept, then 200" 0 $?
N=$(node -e 'process.stdout.write(String(JSON.parse(require("fs").readFileSync(process.argv[1])).urls.length))' "$R/sites/$S/00-urls.json")
[ "$N" -ge 10 ] && ok "the stub kept the old URL list ($N URLs)" || bad "the stub kept the old URL list" "$N URLs"
has "check-moved checked every old URL" "$W/out" "check-moved: $N old URLs"
X check-moved "$S" --to "http://127.0.0.1:$PORT" --max 1 > "$W/out" 2>&1; want "check-moved finds a URL that is not redirected" 3 $?
X domain move fixture-new.example.com --undo --live > "$W/out" 2>&1; want "domain move --undo exits 0" 0 $?
has "undo restored the real site" "$R/sites/$S/00-config-site.json" '"primary": "fixture.example.com"'
nofile "undo left no new-domain folder" "$R/sites/fixture-new.example.com"

# deploy (fake wrangler; the smoke test asks the mock) ----
node -e 'const f=process.argv[1];const c=JSON.parse(require("fs").readFileSync(f));c.deploy.smoke_base=process.argv[2];require("fs").writeFileSync(f,JSON.stringify(c,null,2))' "$SD/00-config-site.json" "http://127.0.0.1:$PORT"
X build > /dev/null 2>&1
X deploy --site "$S" > "$W/out" 2>&1; want "deploy plan exits 0" 0 $?
has "the plan shows the wrangler call" "$W/out" "pages deploy"
hasnt "no token in the plan" "$W/out" "tok-123"
X deploy --site "$S" --live --json > "$W/out" 2>/dev/null; want "deploy without a token exits 4" 4 $?
export FAKE_WRANGLER_LOG="$W/wr.log"
FIXTURE_CF_TOKEN=tok-123 X deploy --site "$S" --live > "$W/out" 2>&1; want "deploy --live exits 0" 0 $?
has "the deploy URL is reported" "$W/out" "https://abc123.fixture-example-com.pages.dev"
has "smoke passed (one short line)" "$W/out" "(smoke 3/3)"
hasnt "smoke ok lines are not printed" "$W/out" "-no-such-page/ -> 404 ok"
has "wrangler got the token in its env" "$W/wr.log" '"token_set":true'
hasnt "the token never reached argv" "$W/wr.log" "tok-123"
has "preview branch" "$W/wr.log" '"--branch","preview"'
FIXTURE_CF_TOKEN=tok-123 X deploy --site "$S" --live > "$W/out" 2>&1; has "same build again is replayed" "$W/out" "replayed"
[ "$(wc -l < "$W/wr.log")" = 1 ] && ok "a replay calls wrangler no second time" || bad "a replay calls wrangler no second time" "$(wc -l < "$W/wr.log") calls"
mkdir -p "$R/.secrets"; printf 'FIXTURE_CF_TOKEN=tok-999\n' > "$R/.secrets/$S.env"
X deploy --site "$S" --live --prod --json > "$W/out" 2>/dev/null; want "<root>/.secrets is never read" 4 $?
has "the token error names the exact file in secrets_dir" "$W/out" "$W/secr/$S.env"
X deploy --site "$S" --live --prod --json --secrets "$W/none.env" > "$W/out" 2>/dev/null; want "--secrets file without the token exits 4" 4 $?
has "the token error names the --secrets file itself" "$W/out" "in $W/none.env"
hasnt "a --secrets file is not used as a folder" "$W/out" "$W/none.env/"
X check --site "$S" > "$W/out" 2>&1; has "check: token not set yet" "$W/out" "deploy token not set"
mkdir -p "$W/secr"; printf 'FIXTURE_CF_TOKEN=tok-456\n' > "$W/secr/$S.env"
X check --site "$S" > "$W/out" 2>&1; has "check sees the token in secrets_dir" "$W/out" "deploy token set"
hasnt "check never prints the token" "$W/out" "tok-456"
X deploy --site "$S" --live --prod > "$W/out" 2>&1; want "production deploy with the token from secrets_dir" 0 $?
has "production branch" "$W/wr.log" '"--branch","main"'
printf '\nOne more line.\n' >> "$P"; X build > /dev/null 2>&1
FAKE_WRANGLER_MODE=fail X deploy --site "$S" --live --json > "$W/out" 2>/dev/null; want "a wrangler auth error exits 4" 4 $?
cp "$W/p.bak" "$P"

# status overview ----
X status --json > "$W/out" 2>/dev/null; want "status --json exits 0" 0 $?
node -e 'const s=JSON.parse(require("fs").readFileSync(process.argv[1],"utf8"));process.exit(s.sites.length>=3?0:1)' "$W/out" && ok "status lists every site" || bad "status lists every site" "$(head -c 200 "$W/out")"

# form-check worker ----
node "$APP/tests/form-worker.mjs" > "$W/out" 2>&1; want "form-check worker: all checks pass" 0 $?

echo; echo "e2e: $PASS passed, $FAIL failed"
[ "$FAIL" = 0 ]
# ========================___THIS_IS_THE_END___========================
# ===============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___===============
