// =====================================================================
// Des: Edge worker for Cloudflare Pages / Workers sites - picks the visitor's language on the home page (cookie, country, browser language), applies the site's redirects and headers, runs optional extra workers, serves the static files
// Flo: stub ? 301 to the new origin : extra workers > path redirects > "/" language pick (302) > static asset > headers + asset cache
// Cre: 2026-10-26                          - | Mod: 2026-10-26
// Who: zzOWN.com - Own Fast. Work Faster.  - | Ema: zzown.com@gmail.com
// Inp: the request; C (filled by the build from the site config)
// Out: a response
// Run: not run directly - generated into deploy/_worker.js (Pages) or host/worker.js (Workers) by the build
// Exe: n/a
// =====================================================================
const C = /*WORKER_CONFIG*/null;
const EXTRA = [];
/*WORKER_EXTRAS*/

function matchRedirect(path) {
  for (const r of C.redirects) {
    if (r.from.endsWith("/*")) {
      const pre = r.from.slice(0, -1);
      if (path.startsWith(pre)) return { to: r.to.replace(":splat", path.slice(pre.length)), code: r.code };
    } else if (path === r.from) {
      return r;
    }
  }
  return null;
}

function cookieLang(req) {
  const m = /(?:^|;\s*)lang=([a-z-]+)/.exec(req.headers.get("Cookie") || "");
  return m && C.langs.includes(m[1]) ? m[1] : "";
}

function pickLang(req) {
  const c = cookieLang(req);
  if (c) return { lang: c, from: "cookie" };
  const country = req.headers.get("CF-IPCountry") || "";
  const g = C.geo[country];
  if (g && C.homes.includes(g)) return { lang: g, from: "geo" };
  const al = (req.headers.get("Accept-Language") || "").split(",").map(function (p) {
    const [tag, q] = p.trim().split(";q=");
    return { tag: tag.toLowerCase(), q: q ? parseFloat(q) : 1 };
  }).filter(function (x) { return x.tag; }).sort(function (x, y) { return y.q - x.q; });
  for (const x of al) {
    for (const l of [C.default].concat(C.homes)) {
      if (x.tag === l || x.tag.split("-")[0] === l.split("-")[0]) return { lang: l, from: "header" };
    }
  }
  return { lang: C.default, from: "default" };
}

function withHeaders(res, path) {
  const h = new Headers(res.headers);
  for (const [n, v] of C.headers) h.set(n, v);
  if (path.startsWith(C.base + "/assets/")) h.set("Cache-Control", C.cache_assets);
  return new Response(res.body, { status: res.status, statusText: res.statusText, headers: h });
}

export default {
  async fetch(request, env, ctx) {
    const url = new URL(request.url);
    if (C.stub) return Response.redirect(C.stub + url.pathname + url.search, 301);
    for (const h of EXTRA) {
      const r = await h(request, env, ctx);
      if (r) return withHeaders(r, url.pathname);
    }
    const red = matchRedirect(url.pathname);
    if (red) {
      const to = new URL(red.to, url);
      if (red.to.startsWith("/")) to.search = url.search;
      return withHeaders(new Response(null, { status: red.code, headers: { Location: to.toString() } }), url.pathname);
    }
    if (C.homes.length && url.pathname === C.base + "/" && request.method === "GET") {
      const pick = pickLang(request);
      if (pick.lang !== C.default) {
        const res = new Response(null, { status: 302, headers: { Location: C.base + "/" + pick.lang + "/" + url.search, Vary: "Cookie, Accept-Language, CF-IPCountry" } });
        if (C.cookie && pick.from !== "cookie") res.headers.append("Set-Cookie", "lang=" + pick.lang + "; Path=/; Max-Age=31536000; SameSite=Lax");
        return withHeaders(res, url.pathname);
      }
    }
    const res = await env.ASSETS.fetch(request);
    return withHeaders(res, url.pathname);
  },
};
// ========================___THIS_IS_THE_END___========================
// ===============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___===============
