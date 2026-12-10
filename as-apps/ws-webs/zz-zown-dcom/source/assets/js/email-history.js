//=====================================================================
// Des: Email history dropdown — saved emails (unlimited, shared), themed to dark UI; focus=show all, type=filter, pick=fill
// Cre: 2026-06-18                         - | Mod: 2026-06-18
// Who: zzOWN.com - Own Fast. Work Faster. - | Ema: zzown.com@gmail.com
// Inp: initEmailHistory(inputEl) — attaches a custom suggest dropdown to an <input>
// Out: localStorage 'user_emails' (newest-first array); fills input + fires 'input' on pick
// Run: focus/input > render list > click/keyboard pick > fill + dispatch input
//=====================================================================

'use strict';

const KEY     = 'user_emails';
const OLD_KEY = 'user_email';   // legacy single-value — migrated once

// --- storage --------------------------------------------------------
export function loadEmails() {
  let arr = [];
  try { arr = JSON.parse(localStorage.getItem(KEY) || '[]'); } catch (_) { arr = []; }
  if (!Array.isArray(arr)) arr = [];
  // One-time migration: fold the old single value into the list, then drop it.
  const old = localStorage.getItem(OLD_KEY);
  if (old) {
    if (!arr.includes(old)) arr.unshift(old);
    try { localStorage.removeItem(OLD_KEY); } catch (_) {}
    save(arr);
  }
  return arr;
}

function save(arr) {
  try { localStorage.setItem(KEY, JSON.stringify(arr)); } catch (_) {}
}

// Newest-first, deduped, unlimited.
export function saveEmail(email) {
  const e = (email || '').trim();
  if (!e) return;
  const arr = loadEmails().filter(x => x !== e);
  arr.unshift(e);
  save(arr);
}

// --- dropdown -------------------------------------------------------
export function initEmailHistory(inputEl) {
  if (!inputEl || inputEl.__ehBound) return;
  inputEl.__ehBound = true;

  // Wrap input so the list can position absolutely against it.
  const wrap = document.createElement('div');
  wrap.className = 'eh-wrap';
  inputEl.parentNode.insertBefore(wrap, inputEl);
  wrap.appendChild(inputEl);

  const list = document.createElement('ul');
  list.className = 'eh-list';
  list.setAttribute('role', 'listbox');
  wrap.appendChild(list);

  let active = -1;   // keyboard-highlighted row index
  let rows   = [];   // current filtered email strings

  function close() { wrap.classList.remove('open'); active = -1; }
  function open()  { if (list.children.length) wrap.classList.add('open'); }

  function render() {
    const q = inputEl.value.trim().toLowerCase();
    rows = loadEmails().filter(e => !q || e.toLowerCase().includes(q));
    list.innerHTML = '';
    active = -1;
    rows.forEach((email, i) => {
      const li = document.createElement('li');
      li.className = 'eh-item';
      li.setAttribute('role', 'option');
      li.dataset.idx = i;

      const span = document.createElement('span');
      span.className = 'eh-text';
      span.textContent = email;

      li.appendChild(span);
      list.appendChild(li);
    });
    if (rows.length) open(); else close();
  }

  let picking = false;   // guard: skip our own re-render on the dispatched input
  function pick(email) {
    picking = true;
    inputEl.value = email;
    inputEl.dispatchEvent(new Event('input', { bubbles: true }));   // re-runs validator
    picking = false;
    close();
    inputEl.focus();
  }

  function highlight(n) {
    const items = list.querySelectorAll('.eh-item');
    items.forEach(el => el.classList.remove('eh-active'));
    if (n >= 0 && items[n]) {
      items[n].classList.add('eh-active');
      items[n].scrollIntoView({ block: 'nearest' });
    }
    active = n;
  }

  // focus / typing → render (skip the synthetic input we fire on pick)
  inputEl.addEventListener('focus', render);
  inputEl.addEventListener('input', () => { if (!picking) render(); });

  // mouse: pick a row
  list.addEventListener('mousedown', e => {
    e.preventDefault();   // keep focus on the input
    const item = e.target.closest('.eh-item');
    if (!item) return;
    pick(rows[+item.dataset.idx]);
  });

  // keyboard nav
  inputEl.addEventListener('keydown', e => {
    if (!wrap.classList.contains('open')) return;
    if (e.key === 'ArrowDown') { e.preventDefault(); highlight(Math.min(active + 1, rows.length - 1)); }
    else if (e.key === 'ArrowUp') { e.preventDefault(); highlight(Math.max(active - 1, 0)); }
    else if (e.key === 'Enter' && active >= 0) { e.preventDefault(); pick(rows[active]); }
    else if (e.key === 'Escape') { close(); }
  });

  // click outside closes
  document.addEventListener('mousedown', e => { if (!wrap.contains(e.target)) close(); });
  inputEl.addEventListener('blur', () => setTimeout(close, 120));
}

//========================___THIS_IS_THE_END___========================
//===============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___===============
