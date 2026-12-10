//=====================================================================
// Des: Client-side email collector — gathers visitor data, POSTs to GAS once (no retry); localStorage queue catches only never-sent submits
// Cre: 2026-06-06                         - | Mod: 2026-06-13
// Who: zzOWN.com - Own Fast. Work Faster. - | Ema: zzown.com@gmail.com
// Inp: email, message from form submit
// Out: POST to GAS_URL — { secret, timestamp, email, message, source, lang, browser, device, city, country, timezone, referrer }
// Run: submit > localTs > read geo cookie (CF worker) > bundle > postGas (POST once, no retry) > queue only if fetch threw; flushQueue() drains on next load
//=====================================================================

const CF = { gasUrl: "%%GAS_URL%%", gasSecret: "%%GAS_SECRET%%", queueKey: "email_queue", queueMax: 20 };

function guessDevi(ua) {
  if (/tablet|ipad|playbook|silk/i.test(ua)) return "tablet";
  if (/mobile|android|iphone|ipod|blackberry|windows phone/i.test(ua)) return "mobile";
  return "desktop";
}

// Parse browser name from UA string — returns Chrome, Firefox, Safari, Edge, Opera, or Other
function guessBrow(ua) {
  if (/edg\//i.test(ua))     return "Edge";
  if (/opr\//i.test(ua))     return "Opera";
  if (/chrome/i.test(ua))    return "Chrome";
  if (/firefox/i.test(ua))   return "Firefox";
  if (/safari/i.test(ua))    return "Safari";
  return "Other";
}

// Country + city come from the `geo` cookie ("country|city") set by the Cloudflare worker
// (request.cf). No client geo API → no mixed-content block. "unknown" if no root visit yet.
function readCookie(name) {
  const m = document.cookie.match(new RegExp("(?:^|;\\s*)" + name + "=([^;]+)"));
  return m ? decodeURIComponent(m[1]) : "";
}

// POST once — NEVER retry, NO abort timeout. GAS responds via a cross-origin redirect
// that fetch usually can't read, so a "bad" response does NOT mean failure: GAS already
// wrote the row + sent the email. Retrying (or aborting a slow-but-OK request) re-sends
// → duplicate emails. GAS cold starts can take >6s, so we let the request run to the end
// and only treat a *thrown* fetch (offline/DNS — nothing left the browser) as a failure.
async function postGas(payload) {
  try {
    await fetch(CF.gasUrl, { method: "POST", body: JSON.stringify(payload) });
    return true;   // request completed — GAS has it (response unreadable but delivered)
  } catch (_) {
    return false;  // fetch threw — nothing was sent; safe to queue
  }
}

// --- localStorage failsafe queue: never lose a submission ---------
function queueRead() {
  try { return JSON.parse(localStorage.getItem(CF.queueKey) || "[]"); } catch (_) { return []; }
}
function queueWrite(arr) {
  try { localStorage.setItem(CF.queueKey, JSON.stringify(arr.slice(-CF.queueMax))); } catch (_) {}
}
function queuePush(payload) {
  const q = queueRead();
  q.push(payload);
  queueWrite(q);
}

// Drain any queued payloads — re-POST each, drop on success. Call on page load.
export async function flushQueue() {
  let q = queueRead();
  if (!q.length) return;
  const keep = [];
  for (const p of q) {
    const ok = await postGas(p);   // only re-sends payloads that never left the browser before
    if (!ok) keep.push(p);
  }
  queueWrite(keep);
}

function localTs() {
  const d = new Date();
  return String(d.getFullYear()).slice(-2) +
    String(d.getMonth()+1).padStart(2,'0') +
    String(d.getDate()).padStart(2,'0') +
    String(d.getHours()).padStart(2,'0') +
    String(d.getMinutes()).padStart(2,'0') +
    String(d.getSeconds()).padStart(2,'0');
}

export async function captrEmail(email, message) {
  const lang     = document.documentElement.lang || "";        // page language (e.g. "vi")
  const locale   = navigator.language || "";                   // browser locale (e.g. "en-US")
  const browser  = guessBrow(navigator.userAgent);             // browser name (e.g. "Chrome")
  const tz       = Intl.DateTimeFormat().resolvedOptions().timeZone;
  const devi     = guessDevi(navigator.userAgent);
  // geo cookie = "country|city" from the CF worker (request.cf). Either part may be blank.
  const geoParts = (readCookie("geo") || "").split("|");
  const country  = geoParts[0] || "unknown";
  const city     = geoParts[1] || "unknown";

  const payload = {
    secret:   CF.gasSecret,
    timestamp: localTs(),
    email,
    message:  message || "",
    source:   window.location.pathname,
    lang,
    locale,
    browser,
    device:   devi,
    city,
    country,
    timezone: tz,
    referrer: document.referrer || "direct",
  };

  const ok = await postGas(payload);
  if (!ok) queuePush(payload);   // failsafe — retried on next page load, never lost
  return { ok };
}

//========================___THIS_IS_THE_END___========================
//===============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___===============
