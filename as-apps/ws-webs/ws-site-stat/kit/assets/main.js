// =====================================================================
// Des: The one small script of kit pages - turns tab blocks into tabs, runs the site search (index loaded only when you type), remembers the language you pick, folds 3+ languages into one menu, switches light/dark
// Flo: tabs: build buttons > show one ; search: first input > fetch index + shards > match all words > list ; language link click > lang cookie + recent list ; 3+ languages > button (current code) + list (recent first), closes on outside click or Escape ; theme button > data-theme on <html> + localStorage "theme"
// Cre: 2026-10-26                          - | Mod: 2026-10-26
// Who: zzOWN.com - Own Fast. Work Faster.  - | Ema: zzown.com@gmail.com
// Inp: data-search-index on this script tag; [data-tabs], [data-search-form], .langs a in the page
// Out: page behavior only, no network except the search index of this site
// Run: not run directly - loaded with defer on every page
// Exe: n/a
// =====================================================================
(function () {
  "use strict";
  var me = document.currentScript;

  // tabs: one button per .c-tab, first one open ----
  document.querySelectorAll("[data-tabs]").forEach(function (box, n) {
    var tabs = box.querySelectorAll(":scope > .c-tab");
    if (!tabs.length) return;
    var bar = document.createElement("div");
    bar.className = "tab-buttons";
    bar.setAttribute("role", "tablist");
    tabs.forEach(function (t, i) {
      var b = document.createElement("button");
      b.type = "button";
      b.textContent = t.getAttribute("data-tab-title") || String(i + 1);
      b.setAttribute("role", "tab");
      b.id = "tab-" + n + "-" + i;
      t.setAttribute("role", "tabpanel");
      t.setAttribute("aria-labelledby", b.id);
      b.addEventListener("click", function () { show(i); });
      bar.appendChild(b);
    });
    box.insertBefore(bar, box.firstChild);
    box.classList.add("ready");
    function show(k) {
      tabs.forEach(function (t, i) { t.hidden = i !== k; bar.children[i].setAttribute("aria-selected", String(i === k)); });
    }
    show(0);
  });

  // search: the index of this language, loaded on first use ----
  var base = me && me.getAttribute("data-search-index");
  var rows = null, loading = null;
  // each search form shows its hits in the list next to it or in the page's one list (header form) ----
  document.querySelectorAll("[data-search-form]").forEach(function (form) {
    var list = form.parentNode.querySelector("[data-search-results]") || document.querySelector(".k-head [data-search-results]");
    if (!list || !base) return;
    var input = form.querySelector("input");
    var load = function () {
      if (loading) return loading;
      loading = fetch(base + "index.json").then(function (r) { return r.json(); }).then(function (ix) {
        var parts = [];
        for (var i = 0; i < ix.shards; i++) parts.push(fetch(base + i + ".json").then(function (r) { return r.json(); }));
        return Promise.all(parts);
      }).then(function (shards) { rows = [].concat.apply([], shards); }).catch(function () { rows = []; });
      return loading;
    };
    var esc = function (s) { var d = document.createElement("div"); d.textContent = s; return d.innerHTML; };
    var run = function () {
      var q = input.value.toLowerCase().trim();
      if (!q) { list.hidden = true; list.innerHTML = ""; return; }
      load().then(function () {
        var words = q.split(/\s+/);
        var hits = rows.filter(function (r) {
          var hay = (r[1] + " " + r[2] + " " + r[3]).toLowerCase();
          return words.every(function (w) { return hay.indexOf(w) >= 0; });
        }).slice(0, 10);
        list.innerHTML = hits.length ? hits.map(function (r) { return '<li><a href="' + esc(r[0]) + '">' + esc(r[1]) + "</a><small>" + esc(r[2]) + "</small></li>"; }).join("") : "<li>" + esc(form.getAttribute("data-none") || "-") + "</li>";
        list.hidden = false;
      });
    };
    input.addEventListener("input", run);
    form.addEventListener("submit", function (e) { e.preventDefault(); run(); });
    input.addEventListener("keydown", function (e) { if (e.key === "Escape") { input.value = ""; list.hidden = true; list.innerHTML = ""; } });
  });

  // light / dark: default by the hour (06-18 light, else dark); the visitor's pick lives in this tab only (sessionStorage, read again by the head script before paint); no pick = flips at 06:00 / 18:00 ----
  var dark = window.matchMedia ? window.matchMedia("(prefers-color-scheme: dark)") : null;
  function theme() {
    var t = document.documentElement.getAttribute("data-theme");
    return t === "light" || t === "dark" ? t : (dark && dark.matches ? "dark" : "light");
  }
  document.querySelectorAll("[data-theme-toggle]").forEach(function (btn) {
    function paint() {
      var d = theme() === "dark";
      // sun in dark (click = light), moon in light (click = dark); SVG has no .hidden property: use the attribute ----
      btn.querySelector('[data-icon="sun"]').toggleAttribute("hidden", !d);
      btn.querySelector('[data-icon="moon"]').toggleAttribute("hidden", d);
      btn.setAttribute("aria-pressed", d ? "true" : "false");
    }
    btn.hidden = false;
    paint();
    btn.addEventListener("click", function () {
      var next = theme() === "dark" ? "light" : "dark";
      document.documentElement.setAttribute("data-theme", next);
      try { sessionStorage.setItem("theme", next); } catch (e) {}
      paint();
    });
    if (dark && dark.addEventListener) dark.addEventListener("change", paint);
    document.addEventListener("k-theme", paint);
  });
  // no pick in this tab: follow the clock while the page stays open ----
  setInterval(function () {
    var p = null;
    try { p = sessionStorage.getItem("theme"); } catch (e) {}
    if (p === "light" || p === "dark") return;
    var h = new Date().getHours(), want = h >= 6 && h < 18 ? "light" : "dark";
    if (document.documentElement.getAttribute("data-theme") !== want) {
      document.documentElement.setAttribute("data-theme", want);
      document.dispatchEvent(new Event("k-theme"));
    }
  }, 30000);

  // share: the link of this page goes to the clipboard, then a short note shows ----
  function copyLink(note) {
    function told() {
      note.hidden = false;
      clearTimeout(note._t);
      note._t = setTimeout(function () { note.hidden = true; }, 2500);
    }
    var u = location.href;
    if (navigator.clipboard && navigator.clipboard.writeText) { navigator.clipboard.writeText(u).then(told, told); return; }
    var t = document.createElement("textarea");
    t.value = u;
    document.body.appendChild(t);
    t.select();
    try { document.execCommand("copy"); } catch (e) {}
    document.body.removeChild(t);
    told();
  }

  // share list under a post: Zalo, TikTok, YouTube, Messenger, Instagram copy the page link ----
  document.querySelectorAll(".k-post-share").forEach(function (row) {
    var note = row.querySelector(".k-share-note");
    row.querySelectorAll("[data-share-copy]").forEach(function (b) { b.addEventListener("click", function () { copyLink(note); }); });
    row.querySelectorAll("[data-post-more]").forEach(function (b) {
      var rest = b.nextElementSibling;
      b.addEventListener("click", function () {
        var open = rest.hidden;
        rest.hidden = !open;
        b.setAttribute("aria-expanded", open ? "true" : "false");
        b.textContent = b.getAttribute(open ? "data-less" : "data-more");
      });
    });
  });

  // popups: a real mouse (pointerType mouse) opens on hover with a short close delay; touch and keyboard toggle on click; one open at a time ----
  var popups = [];
  function place(pop, btn) {
    var op = pop.offsetParent;
    if (!op) return;
    var b = btn.getBoundingClientRect(), p = op.getBoundingClientRect(), w = pop.offsetWidth;
    var pad = parseFloat(getComputedStyle(document.documentElement).getPropertyValue("--kit-pad")) || 14;
    var vw = document.documentElement.clientWidth;
    var x = Math.max(pad, Math.min(b.right - w, vw - pad - w));
    pop.style.right = "auto";
    pop.style.left = (x - p.left - op.clientLeft) + "px";
    var top = b.bottom - p.top - op.clientTop + 8;
    if (pop.hasAttribute("data-up") && b.top - pop.offsetHeight - 8 >= 0) top = b.top - p.top - op.clientTop - pop.offsetHeight - 8;
    pop.style.top = top + "px";
  }
  function popup(box, trigger, isOpen, set, isMenu, pos) {
    var t;
    var me = { isOpen: isOpen, close: function () { clearTimeout(t); if (isOpen()) set(false); } };
    function open() { clearTimeout(t); popups.forEach(function (o) { if (o !== me) o.close(); }); if (!isOpen()) set(true); if (pos) pos(); }
    if (!isMenu) popups.push(me);
    if (pos) window.addEventListener("resize", function () { if (isOpen()) pos(); });
    trigger.addEventListener("click", function (e) {
      if (e.pointerType === "mouse") open();
      else if (isOpen()) me.close(); else open();
    });
    (isMenu ? trigger : box).addEventListener("pointerenter", function (e) { if (e.pointerType === "mouse") open(); });
    box.addEventListener("pointerleave", function (e) { if (e.pointerType === "mouse") { clearTimeout(t); t = setTimeout(me.close, 200); } });
    document.addEventListener("click", function (e) { if (!box.contains(e.target)) me.close(); });
    document.addEventListener("keydown", function (e) { if (e.key === "Escape" && isOpen() && !(isMenu && popups.some(function (o) { return o.isOpen(); }))) { me.close(); trigger.focus(); } });
    return me;
  }

  // the menu button: on 900px and under the panel holds search, Blog/Page and the icon row; above, only the icon row ----
  document.querySelectorAll(".k-head").forEach(function (head) {
    var btn = head.querySelector("[data-menu-toggle]");
    if (!btn) return;
    function set(open) {
      head.setAttribute("data-menu", open ? "open" : "closed");
      btn.setAttribute("aria-expanded", String(open));
    }
    btn.hidden = false;
    set(false);
    var menu = head.querySelector(".k-menu"), tools = head.querySelector(".k-tools");
    popup(head, btn, function () { return btn.getAttribute("aria-expanded") === "true"; }, set, true, function () { place(getComputedStyle(menu).position === "absolute" ? menu : tools, btn); });
    if (window.matchMedia) window.matchMedia("(min-width: 901px)").addEventListener("change", function () { set(false); });
  });

  // share, follow and review menus: a popup under each button; share links get this page's url + title ----
  document.querySelectorAll(".k-share").forEach(function (box) {
    var btn = box.querySelector("[data-share-toggle]");
    var pop = box.querySelector(".k-share-pop");
    var note = box.querySelector(".k-share-note");
    var more = box.querySelector("[data-share-native]");
    function set(on) {
      pop.hidden = !on;
      btn.setAttribute("aria-expanded", on ? "true" : "false");
      if (note) note.hidden = true;
    }
    box.querySelectorAll("[data-share-url]").forEach(function (b) {
      b.addEventListener("click", function () {
        var u = b.getAttribute("data-share-url").replace("{u}", encodeURIComponent(location.href)).replace("{t}", encodeURIComponent(document.title));
        if (u.indexOf("mailto:") === 0) location.href = u;
        else window.open(u, "_blank", "noopener,noreferrer");
      });
    });
    box.querySelectorAll("[data-share-copy]").forEach(function (b) { b.addEventListener("click", function () { copyLink(note); }); });
    if (more) { more.hidden = !navigator.share; more.addEventListener("click", function () { navigator.share({ title: document.title, url: location.href }).catch(function () {}); }); }
    btn.hidden = false;
    if (btn.tagName === "A") btn.addEventListener("click", function (e) { e.preventDefault(); });
    popup(box, btn, function () { return !pop.hidden; }, set, false, pop.hasAttribute("data-inline") ? null : function () { place(pop, btn); });
  });

  // remember the language a visitor picks (cookie for the edge worker and lang-pick.js, recent list for the menu) ----
  function recent() {
    try { return JSON.parse(localStorage.getItem("user_langs") || "[]"); } catch (e) { return []; }
  }
  function pick(code) {
    document.cookie = "lang=" + code + ";path=/;max-age=31536000;SameSite=Lax";
    try { localStorage.setItem("user_langs", JSON.stringify([code].concat(recent().filter(function (c) { return c !== code; })).slice(0, 8))); } catch (e) {}
  }
  document.querySelectorAll(".langs").forEach(function (nav) {
    var links = Array.prototype.slice.call(nav.querySelectorAll("a[hreflang]"));
    links.forEach(function (a) { a.addEventListener("click", function () { pick(a.getAttribute("hreflang")); }); });
    if (links.length < 3) return;
    // 3+ languages: one button with the current code, a list of native names, recent picks first ----
    var cur = links.filter(function (a) { return a.hasAttribute("aria-current"); })[0] || links[0];
    var order = recent();
    links.sort(function (x, y) {
      var i = order.indexOf(x.getAttribute("hreflang")), j = order.indexOf(y.getAttribute("hreflang"));
      return (i < 0 ? 99 : i) - (j < 0 ? 99 : j);
    });
    var btn = document.createElement("button");
    btn.type = "button";
    btn.className = "langs-btn";
    btn.textContent = cur.getAttribute("hreflang").toUpperCase();
    btn.setAttribute("aria-haspopup", "true");
    btn.setAttribute("aria-expanded", "false");
    btn.setAttribute("aria-label", nav.getAttribute("aria-label") || "Language");
    var list = document.createElement("div");
    list.className = "langs-list";
    list.hidden = true;
    links.forEach(function (a) { list.appendChild(a); });
    nav.textContent = "";
    nav.classList.add("langs-menu");
    nav.appendChild(btn);
    nav.appendChild(list);
    function show(on) {
      list.hidden = !on;
      btn.setAttribute("aria-expanded", on ? "true" : "false");
    }
    popup(nav, btn, function () { return !list.hidden; }, show, false, function () { place(list, btn); });
  });
})();
// sidebar on 601-900px: regroup the blocks into the 2 columns listed in lists.side_cols; any other width keeps the config order ----
(function () {
  var side = document.querySelector(".k-side"), mark = side && side.querySelector("[data-side-cols]");
  if (!mark) return;
  var cols = mark.getAttribute("data-side-cols").split("|").map(function (c) { return c.split(","); });
  var items = {}, order = [];
  side.querySelectorAll(":scope > [data-b]").forEach(function (e) { items[e.getAttribute("data-b")] = e; order.push(e); });
  var mq = window.matchMedia("(min-width: 601px) and (max-width: 900px)");
  function apply() {
    side.querySelectorAll(":scope > .k-side-col").forEach(function (c) { c.remove(); });
    order.forEach(function (e) { side.appendChild(e); });
    if (!mq.matches) return;
    var w = [document.createElement("div"), document.createElement("div")];
    w[0].className = w[1].className = "k-side-col";
    var put = {};
    cols.forEach(function (c, i) { c.forEach(function (n) { if (items[n] && !put[n]) { put[n] = 1; w[i].appendChild(items[n]); } }); });
    order.forEach(function (e) { if (!put[e.getAttribute("data-b")]) w[1].appendChild(e); });
    side.appendChild(w[0]); side.appendChild(w[1]);
  }
  apply();
  mq.addEventListener("change", apply);
})();
// contact form (sidebar block and {{page.form}}): checks the fields, posts to /api/form (or opens the mail app), keeps a copy in a queue when offline ----
(function () {
  var forms = document.querySelectorAll("form.k-form");
  if (!forms.length) return;
  var KEY = "k_form_queue", RE = /^[^\s@]+@[^\s@]+\.[^\s@]{2,}$/;
  function read() { try { return JSON.parse(localStorage.getItem(KEY) || "[]"); } catch (e) { return []; } }
  function write(q) { try { localStorage.setItem(KEY, JSON.stringify(q.slice(-20))); } catch (e) {} }
  function post(url, o) {
    var d = new FormData();
    Object.keys(o).forEach(function (k) { d.append(k, o[k]); });
    return fetch(url, { method: "POST", body: d, headers: { Accept: "application/json" } });
  }
  // resend what never left the browser; a bad-data answer (4xx) is dropped, a server error or no network stays queued ----
  function flush() {
    var q = read();
    if (!q.length) return;
    var keep = [];
    (function next(i) {
      if (i >= q.length) { write(keep); return; }
      post(q[i].url, q[i].o).then(function (r) { if (r.status >= 500) keep.push(q[i]); next(i + 1); }, function () { keep = keep.concat(q.slice(i)); write(keep); });
    })(0);
  }
  forms.forEach(function (f) {
    var note = f.querySelector(".k-form-note"), btn = f.querySelector(".k-form-send"), hp = f.elements.website;
    function say(t) { note.textContent = t; note.hidden = !t; }
    f.addEventListener("input", function () { say(""); });
    f.addEventListener("submit", function (ev) {
      ev.preventDefault();
      var m = f.elements.message.value.trim(), em = f.elements.email.value.trim();
      if (!m) { f.elements.message.focus(); say(f.dataset.badMessage); return; }
      if (!RE.test(em)) { f.elements.email.focus(); say(f.dataset.badEmail); return; }
      if (f.dataset.mode === "mail") {
        say(f.dataset.opening);
        location.href = "mailto:" + f.dataset.mail + "?subject=" + encodeURIComponent(document.title) + "&body=" + encodeURIComponent(m + "\n\n" + em);
        return;
      }
      var url = f.getAttribute("action"), o = { message: m, email: em, website: hp ? hp.value : "", lang: document.documentElement.lang || "", page: location.pathname, referrer: document.referrer || "" };
      btn.disabled = true;
      say(f.dataset.sending);
      post(url, o).then(function (r) {
        btn.disabled = false;
        if (r.ok) { say(f.dataset.sent); f.reset(); } else say(f.dataset.fail);
      }, function () {
        var q = read(); q.push({ url: url, o: o }); write(q);
        btn.disabled = false; say(f.dataset.saved); f.reset();
      });
    });
  });
  if (forms[0].dataset.mode === "post") { flush(); window.addEventListener("online", flush); }
})();
// ========================___THIS_IS_THE_END___========================
// ===============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___===============
