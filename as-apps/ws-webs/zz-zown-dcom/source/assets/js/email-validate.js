//=====================================================================
// Des: Vanilla JS client module — real-time email validation via regex only; sets border + aria-invalid
// Cre: 2026-06-08                         - | Mod: 2026-06-08
// Who: zzOWN.com - Own Fast. Work Faster. - | Ema: zzown.com@gmail.com
// Inp: initEmailValidator(inputEl, options) — attaches to any <input type="email">
// Out: border-bottom color feedback + aria-invalid attribute
// Run: input-event > debounce > regex > set state
//=====================================================================

const FORM_RE = /^[^\s@]+@[^\s@]+\.[^\s@]{2,}$/;

function injcCss() {
  if (document.getElementById('evali-css')) return;
  const s = document.createElement('style');
  s.id = 'evali-css';
  s.textContent = [
    '.evali-inp{transition:border-bottom-color .2s}',
    '.evali-inp-idle{border-bottom-color:inherit}',
    '.evali-inp-loading{border-bottom-color:#f97316!important}',
    '.evali-inp-valid{border-bottom-color:var(--acce)!important}',
  ].join('');
  document.head.appendChild(s);
}

function setBorder(inputEl, state) {
  inputEl.classList.add('evali-inp');
  ['idle','loading','valid'].forEach(s => inputEl.classList.remove('evali-inp-' + s));
  inputEl.classList.add('evali-inp-' + state);
}

function setAria(inputEl, state) {
  inputEl.setAttribute('aria-invalid', state === 'valid' ? 'false' : state === 'idle' ? 'false' : 'true');
}

export function initEmailValidator(inputEl) {
  injcCss();
  let timerID = null;
  inputEl.addEventListener('input', () => {
    clearTimeout(timerID);
    const raw = inputEl.value;
    if (!raw.trim()) { setBorder(inputEl, 'idle'); setAria(inputEl, 'idle'); return; }
    setBorder(inputEl, 'loading'); setAria(inputEl, 'loading');
    timerID = setTimeout(() => {
      const email = inputEl.value.trim();
      if (!email) return;
      if (FORM_RE.test(email)) { setBorder(inputEl, 'valid'); setAria(inputEl, 'valid'); }
      else { setBorder(inputEl, 'loading'); setAria(inputEl, 'loading'); }
    }, 300);
  });
}

//========================___THIS_IS_THE_END___========================
//===============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___===============
