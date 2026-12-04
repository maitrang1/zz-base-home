// =====================================================================
// Des: Optional extra worker "form-check" - checks a contact form POST to /api/form (same site, email + message, size, honeypot) and forwards it with the page, language and visitor country to the webhook named by the FORM_WEBHOOK secret, then sends the visitor to /thanks/
// Flo: POST /api/form ? origin same host > form fields > honeypot "website" empty > email + message present and short (name optional) > fetch(env.FORM_WEBHOOK) > JSON {ok:true} when the page asks for JSON, else 303 /thanks/ ; else null (not ours)
// Cre: 2026-10-26                          - | Mod: 2026-10-26
// Who: zzOWN.com - Own Fast. Work Faster.  - | Ema: zzown.com@gmail.com
// Inp: request, env.FORM_WEBHOOK (a secret set in the Cloudflare dashboard, never in the site files)
// Out: a Response, or null when the request is not for this worker
// Run: not run directly - added to the edge worker when the site config lists "form-check" in workers.names
// Exe: n/a
// =====================================================================
async function handle(request, env) {
  const url = new URL(request.url);
  if (url.pathname !== "/api/form") return null;
  if (request.method !== "POST") return new Response("Method not allowed", { status: 405, headers: { Allow: "POST" } });
  const origin = request.headers.get("Origin") || "";
  if (origin && new URL(origin).host !== url.host) return new Response("Forbidden", { status: 403 });
  const len = Number(request.headers.get("Content-Length") || "0");
  if (len > 20000) return new Response("Too large", { status: 413 });
  const form = await request.formData();
  const json = (request.headers.get("Accept") || "").includes("application/json");
  const done = () => json ? new Response('{"ok":true}', { headers: { "Content-Type": "application/json" } }) : Response.redirect(new URL("/thanks/", url).toString(), 303);
  if ((form.get("website") || "") !== "") return done();
  const name = String(form.get("name") || "").trim();
  const email = String(form.get("email") || "").trim();
  const message = String(form.get("message") || "").trim();
  if (!message || !/^[^@\s]+@[^@\s]+\.[^@\s]{2,}$/.test(email) || email.length > 200 || name.length > 200 || message.length > 5000) {
    return new Response("Please fill in a valid email and a message.", { status: 400, headers: { "Content-Type": "text/plain; charset=utf-8" } });
  }
  if (env.FORM_WEBHOOK) {
    const cf = request.cf || {};
    const page = String(form.get("page") || request.headers.get("Referer") || "").slice(0, 500);
    const body = { name, email, message, page, lang: String(form.get("lang") || "").slice(0, 12), referrer: String(form.get("referrer") || "").slice(0, 500), country: cf.country || "", city: cf.city || "", time: new Date().toISOString() };
    const r = await fetch(env.FORM_WEBHOOK, { method: "POST", headers: { "Content-Type": "application/json" }, body: JSON.stringify(body) });
    if (!r.ok && r.status >= 500) return new Response("Try again later.", { status: 502, headers: { "Content-Type": "text/plain; charset=utf-8" } });
  }
  return done();
}
// ========================___THIS_IS_THE_END___========================
// ===============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___===============
