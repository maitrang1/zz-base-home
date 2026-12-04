'use strict';
(function () {
  const btn   = document.getElementById('search-btn');
  const bar   = document.getElementById('search-bar');
  const input = document.getElementById('search-input');
  const items = document.querySelectorAll('[data-title]');
  if (!btn || !bar || !input) return;

  const labelOpen  = btn.dataset.labelOpen  || 'Search';
  const labelClose = btn.dataset.labelClose || 'Close';

  const origHTML = new WeakMap();
  items.forEach(function (el) {
    origHTML.set(el, el.innerHTML);
  });

  function openSearch() {
    bar.classList.add('open');
    input.focus();
    btn.textContent = labelClose;
  }

  function closeSearch() {
    bar.classList.remove('open');
    input.value = '';
    filterItems('');
    btn.textContent = labelOpen;
  }

  btn.addEventListener('click', function () {
    if (bar.classList.contains('open')) {
      closeSearch();
    } else {
      openSearch();
    }
  });

  input.addEventListener('input', function () {
    filterItems(input.value.trim().toLowerCase());
  });

  document.addEventListener('click', function (e) {
    if (!bar.classList.contains('open')) return;
    if (!btn.contains(e.target) && !bar.contains(e.target)) {
      closeSearch();
    }
  });

  document.addEventListener('keydown', function (e) {
    if (e.key === 'Escape' && bar.classList.contains('open')) closeSearch();
  });

  function escHtml(str) {
    return str
      .replace(/&/g, '&amp;')
      .replace(/</g, '&lt;')
      .replace(/>/g, '&gt;')
      .replace(/"/g, '&quot;');
  }

  function highlight(text, q) {
    if (!q) return escHtml(text);
    const lower  = text.toLowerCase();
    let result   = '';
    let cursor   = 0;
    let idx;
    while ((idx = lower.indexOf(q, cursor)) !== -1) {
      result += escHtml(text.slice(cursor, idx)) + '<mark>' + escHtml(text.slice(idx, idx + q.length)) + '</mark>';
      cursor = idx + q.length;
    }
    return result + escHtml(text.slice(cursor));
  }

  function setHighlight(el, highlighted, original) {
    if (highlighted === escHtml(original)) return;
    el.innerHTML = highlighted;
  }

  function filterItems(q) {
    items.forEach(function (el) {
      const title = (el.getAttribute('data-title') || '').toLowerCase();
      const date  = (el.getAttribute('data-date')  || '').toLowerCase();
      const desc  = (el.getAttribute('data-desc')  || '').toLowerCase();
      const match = q === '' || title.indexOf(q) !== -1 || date.indexOf(q) !== -1 || desc.indexOf(q) !== -1;
      el.classList.toggle('hidden', !match);
      el.innerHTML = origHTML.get(el);
      if (q && match) {
        const metaSpan = el.querySelector('.posts-meta');
        if (metaSpan) {
          setHighlight(metaSpan, highlight(metaSpan.textContent, q), metaSpan.textContent);
        }
        let titleNode = metaSpan ? metaSpan.nextSibling : null;
        while (titleNode && titleNode.nodeType !== 3) titleNode = titleNode.nextSibling;
        if (titleNode && titleNode.nodeType === 3 && titleNode.textContent.trim()) {
          const raw         = titleNode.textContent;
          const highlighted = highlight(raw, q);
          if (highlighted !== escHtml(raw)) {
            const frag = document.createElement('span');
            frag.innerHTML = highlighted;
            titleNode.parentNode.replaceChild(frag, titleNode);
          }
        }
      }
    });
  }
}());
