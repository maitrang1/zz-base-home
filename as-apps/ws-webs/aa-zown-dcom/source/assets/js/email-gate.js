//=====================================================================
// Des: Shared email gate — wires validator + optional GAS capture; used by contact form + blog/tool gates
// Cre: 2026-06-08                         - | Mod: 2026-06-08
// Who: zzOWN.com - Own Fast. Work Faster. - | Ema: zzown.com@gmail.com
// Inp: initEmailGate(inputEl) — attaches validator + border feedback to any email input
//      captureEmail(email)    — fire-and-forget GAS POST; resolves always
// Use: import { initEmailGate, captureEmail } from '/assets/js/email-gate.js'
//=====================================================================

import { initEmailValidator } from '/assets/js/email-validate.js';
import { captrEmail, flushQueue } from '/assets/js/email-ggsheets.js';

// Attach validator + border feedback to an email input — idempotent
export function initEmailGate(inputEl) {
  initEmailValidator(inputEl);
}

// GAS capture — returns { ok } so the caller can show an honest status.
// On failure the payload is queued in localStorage and retried on next load; never throws, never lost.
export async function captureEmail(email, message) {
  try { return await captrEmail(email, message || ""); } catch (_) { return { ok: false }; }
}

// Re-export so callers can drain the failsafe queue on page load
export { flushQueue };

//========================___THIS_IS_THE_END___========================
//===============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___===============
