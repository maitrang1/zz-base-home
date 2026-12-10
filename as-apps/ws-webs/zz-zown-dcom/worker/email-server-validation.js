//=====================================================================
// Des: Cloudflare Worker handler — validates email via format, disposable-domain, DNS MX (DoH)
// Cre: 2026-06-08                         - | Mod: 2026-06-08
// Who: zzOWN.com - Own Fast. Work Faster. - | Ema: zzown.com@gmail.com
// Inp: POST /api/email-server-validation  { email: string }
// Out: { valid: boolean, reason: string }
// Run: format-check > disposable-check > DNS MX via Cloudflare DoH > ok
//=====================================================================

const MX_TIMEOUT_MS = 5000;

const FORM_RE = /^[^\s@]+@[^\s@]+\.[^\s@]{2,}$/;

const DISP_SET = new Set([
  'mailinator.com', 'guerrillamail.com', 'tempmail.com',    'yopmail.com',
  '10minutemail.com', 'trashmail.com',   'maildrop.cc',     'throwam.com',
  'sharklasers.com',  'spam4.me',        'trashmail.me',    'trashmail.net',
  'fakeinbox.com',    'dispostable.com', 'spamgourmet.com', 'mailnull.com',
  'mytrashmail.com',  'mailnesia.com',   'temp-mail.org',
]);

function normEmail(raw) { if (typeof raw !== 'string') return null; const n = raw.trim().toLowerCase(); return n.length > 0 ? n : null; }
function chekFrmt(email) { return FORM_RE.test(email); }
function chekDisp(domain) { return DISP_SET.has(domain); }

// DNS MX lookup via Cloudflare DNS-over-HTTPS
async function chekMxDns(domain) {
  const url = `https://cloudflare-dns.com/dns-query?name=${encodeURIComponent(domain)}&type=MX`;
  try {
    const controller = new AbortController();
    const timer = setTimeout(() => controller.abort(), MX_TIMEOUT_MS);
    const res = await fetch(url, { signal: controller.signal, headers: { Accept: 'application/dns-json' } });
    clearTimeout(timer);
    if (!res.ok) return 'no_mx_record';
    const data = await res.json();
    // NXDOMAIN = 3, SERVFAIL = 2
    if (data.Status === 3) return 'domain_not_found';
    if (data.Status === 2) return 'no_mx_record';
    const answers = data.Answer || [];
    const hasMx = answers.some(a => a.type === 15); // type 15 = MX
    return hasMx ? 'ok' : 'no_mx_record';
  } catch (err) {
    return err.name === 'AbortError' ? 'timeout' : 'no_mx_record';
  }
}

async function valiPipe(norm) {
  if (!chekFrmt(norm))          return { valid: false, reason: 'invalid_format' };
  const domain = norm.split('@')[1];
  if (chekDisp(domain))         return { valid: false, reason: 'disposable_domain' };
  const mx = await chekMxDns(domain);
  if (mx !== 'ok')              return { valid: false, reason: mx };
  return { valid: true, reason: 'ok' };
}

const CORS = {
  'Access-Control-Allow-Origin':  '*',
  'Access-Control-Allow-Methods': 'POST, OPTIONS',
  'Access-Control-Allow-Headers': 'Content-Type',
};

export async function handleEmailValidation(req) {
  if (req.method === 'OPTIONS') return new Response(null, { status: 204, headers: CORS });
  if (req.method !== 'POST')   return new Response(JSON.stringify({ valid: false, reason: 'method_not_allowed' }), { status: 405, headers: { ...CORS, 'Content-Type': 'application/json' } });

  let body;
  try { body = await req.json(); } catch { return new Response(JSON.stringify({ valid: false, reason: 'invalid_json' }), { status: 400, headers: { ...CORS, 'Content-Type': 'application/json' } }); }

  const norm = normEmail(body?.email);
  if (!norm) return new Response(JSON.stringify({ valid: false, reason: 'missing_email' }), { status: 400, headers: { ...CORS, 'Content-Type': 'application/json' } });

  const result = await valiPipe(norm);
  return new Response(JSON.stringify(result), { status: 200, headers: { ...CORS, 'Content-Type': 'application/json' } });
}

//========================___THIS_IS_THE_END___========================
//===============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___===============
