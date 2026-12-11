'use strict';
// lang-switcher.js
// Custom lang dropdown: collapsed shows code, list shows native name
// EN pages live at root (/), all others at /{lang}/

(function () {

  // window.__LANGS injected by inline <script> in head.html at build time
  var LANGS = new Set(window.__LANGS || []);

  function getLangFromUrl() {
    const m = window.location.pathname.match(/^\/([a-z]{2}(?:-[A-Z]{2})?)(?:\/|$)/i);
    return (m && LANGS.has(m[1])) ? m[1] : 'en';
  }

  function stripLangPrefix(pathname, lang) {
    if (lang === 'en') return pathname;
    const safe = lang.replace(/[.*+?^${}()|[\]\\]/g, '\\$&');
    return pathname.replace(new RegExp(`^/${safe}(?=/|$)`), '') || '/';
  }

  function buildUrl(code) {
    const cur      = getLangFromUrl();
    const stripped = stripLangPrefix(window.location.pathname, cur);
    const newPath  = code === 'en' ? stripped : '/' + code + stripped;
    return newPath + window.location.search + window.location.hash;
  }

  function loadPickedLangs() {
    try { return JSON.parse(localStorage.getItem('user_langs') || '[]'); } catch { return []; }
  }

  function savePickedLang(code) {
    const arr = loadPickedLangs().filter(c => c !== code);
    arr.unshift(code);
    localStorage.setItem('user_langs', JSON.stringify(arr));
  }

  function switchLang(code) {
    savePickedLang(code);
    // Sync cookie so the root-redirect worker honors the user's manual choice
    document.cookie = 'lang=' + code + ';path=/;max-age=31536000;SameSite=Lax';
    if (code === getLangFromUrl()) return;
    window.location.href = buildUrl(code);
  }

  function initDropdown() {
    const wrap = document.getElementById('lang-sel');
    if (!wrap) return;

    const btn  = wrap.querySelector('.lang-cur');
    const list = wrap.querySelector('.lang-list');
    const cur  = getLangFromUrl();

    // Set button label to current lang code
    btn.textContent = cur;

    // Mark active item
    list.querySelectorAll('li[data-val]').forEach(li => {
      li.classList.toggle('lang-active', li.dataset.val === cur);
    });

    // Pin picked langs to top — newest first (en pinnable like any other lang)
    const picked = loadPickedLangs().filter(c => LANGS.has(c));
    // Prepend in reverse so newest ends up at position #1
    const pinnedEls = [];
    for (let i = picked.length - 1; i >= 0; i--) {
      const li = list.querySelector(`li[data-val="${picked[i]}"]`);
      if (li) { li.classList.add('lang-pinned'); list.prepend(li); pinnedEls.unshift(li); }
    }
    // Set stacked top offsets on first open (list is display:none at init — offsetHeight=0)
    let offsetsSet = false;
    function setPinnedOffsets() {
      if (offsetsSet || !pinnedEls.length) return;
      let offset = 0;
      pinnedEls.forEach(li => {
        li.style.top = offset + 'px';
        offset += li.getBoundingClientRect().height;
      });
      offsetsSet = true;
    }

    // Reset langs item — always at bottom
    const resetLi = document.createElement('li');
    resetLi.className = 'lang-reset';
    resetLi.textContent = 'Reset Langs';
    list.appendChild(resetLi);

    resetLi.addEventListener('click', () => {
      localStorage.removeItem('user_langs');
      wrap.classList.remove('open');
      btn.setAttribute('aria-expanded', 'false');
      window.location.reload();
    });

// Hover opens the list through CSS, so size the pinned rows then too
wrap.addEventListener('mouseenter', setPinnedOffsets);

    // Toggle open/close
    btn.addEventListener('click', () => {
      const isOpen = wrap.classList.toggle('open');
      btn.setAttribute('aria-expanded', String(isOpen));
      if (isOpen) setPinnedOffsets();
    });

    // Pick item
    list.addEventListener('click', e => {
      const li = e.target.closest('li[data-val]');
      if (!li) return;
      wrap.classList.remove('open');
      btn.setAttribute('aria-expanded', 'false');
      switchLang(li.dataset.val);
    });

    // Close on outside click
    document.addEventListener('click', e => {
      if (!wrap.contains(e.target)) {
        wrap.classList.remove('open');
        btn.setAttribute('aria-expanded', 'false');
      }
    });

    // Close on Escape
    document.addEventListener('keydown', e => {
      if (e.key === 'Escape') {
        wrap.classList.remove('open');
        btn.setAttribute('aria-expanded', 'false');
        btn.focus();
      }
    });
  }

  if (document.readyState === 'loading') {
    document.addEventListener('DOMContentLoaded', initDropdown);
  } else {
    initDropdown();
  }

})();
