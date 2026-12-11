'use strict';

(function () {

  // === NAV SCROLL SHRINK ===================================
  const header = document.getElementById('header');
  if (header) {
    window.addEventListener('scroll', function () {
      header.classList.toggle('scrolled', window.scrollY > 40);
    }, { passive: true });
  }

  // === BACK TO TOP =========================================
  const backToTop = document.getElementById('back-to-top');
  if (backToTop) {
    backToTop.addEventListener('click', function () {
      window.scrollTo({ top: 0, behavior: 'smooth' });
    });
  }

  // === ACTIVE NAV LINK =====================================
  const curPath = window.location.pathname;
  document.querySelectorAll('.nav-cta').forEach(function (link) {
    const href = link.getAttribute('href');
    if (!href) return;
    if (href === curPath || (curPath.length > 1 && curPath.startsWith(href + '/'))) {
      link.setAttribute('aria-current', 'page');
    }
  });

  // === PAGES DROPDOWN ======================================
  const pagesNav = document.querySelector('.pages-nav');
  if (pagesNav) {
    const btn = pagesNav.querySelector('.pages-cur');
    btn.addEventListener('click', () => pagesNav.classList.toggle('open'));
    document.addEventListener('click', e => {
      if (!pagesNav.contains(e.target)) pagesNav.classList.remove('open');
    });
    document.addEventListener('keydown', e => {
      if (e.key === 'Escape') pagesNav.classList.remove('open');
    });
  }

  // === FOCUS MESSAGE BOX WHEN ARRIVING AT #contact =========
  // Fires on load AND on same-page hash clicks (footer email while already on home).
  function focusContact() {
    if (window.location.hash !== '#contact' && !window.location.pathname.endsWith('/contact/')) return;
    const msg = document.querySelector('.cont-msg');
    if (msg) {
      msg.scrollIntoView({ behavior: 'smooth', block: 'center' });
      msg.focus({ preventScroll: true });
    }
  }
  focusContact();
  window.addEventListener('hashchange', focusContact);

  // === DONATE DROPDOWN (footer, opens upward) ==============
  const donateNav = document.querySelector('.donate-nav');
  if (donateNav) {
    const dbtn = donateNav.querySelector('.donate-cur');
    dbtn.addEventListener('click', () => donateNav.classList.toggle('open'));
    document.addEventListener('click', e => {
      if (!donateNav.contains(e.target)) donateNav.classList.remove('open');
    });
    document.addEventListener('keydown', e => {
      if (e.key === 'Escape') donateNav.classList.remove('open');
    });
  }

  // === USDT DONATE MODAL ===================================
  const usdtModal = document.getElementById('usdt-modal');
  if (usdtModal) {
    const openBtn  = document.querySelector('.donate-usdt-open');
    const closeBtn = usdtModal.querySelector('.usdt-close');
    const copyBtn  = usdtModal.querySelector('.usdt-copy');

    const openModal = e => {
      if (e) e.preventDefault();
      if (donateNav) donateNav.classList.remove('open');
      usdtModal.hidden = false;
    };
    const closeModal = () => { usdtModal.hidden = true; };

    if (openBtn)  openBtn.addEventListener('click', openModal);
    if (closeBtn) closeBtn.addEventListener('click', closeModal);
    usdtModal.addEventListener('click', e => { if (e.target === usdtModal) closeModal(); });
    document.addEventListener('keydown', e => { if (e.key === 'Escape') closeModal(); });

    if (copyBtn) copyBtn.addEventListener('click', () => {
      const t = copyBtn.textContent;
      navigator.clipboard.writeText(copyBtn.dataset.addr).then(() => {
        copyBtn.textContent = 'Copied!';
        setTimeout(() => { copyBtn.textContent = t; }, 1500);
      }).catch(() => {
        // clipboard permission denied — tell the user instead of failing silently
        copyBtn.textContent = 'Copy failed — select the address above';
        setTimeout(() => { copyBtn.textContent = t; }, 2500);
      });
    });
  }

})();
