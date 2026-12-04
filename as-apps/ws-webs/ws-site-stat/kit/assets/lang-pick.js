// =====================================================================
// Des: Language pick for hosts without an edge worker - on the home page only, a first-time visitor whose browser language is one of the site's languages goes to that version
// Flo: home page ? no lang cookie ? browser languages > first match in data-langs > location.replace("/<code>/") ; else stay (default language)
// Cre: 2026-10-26                          - | Mod: 2026-10-26
// Who: zzOWN.com - Own Fast. Work Faster.  - | Ema: zzown.com@gmail.com
// Inp: data-langs (other languages, comma list) and data-base (base path) on this script tag
// Out: one redirect at most, never on a page that is not the home page
// Run: not run directly - included only for sites with 2+ languages on hosts with no worker
// Exe: n/a
// =====================================================================
(function () {
  "use strict";
  var me = document.currentScript;
  if (!me) return;
  var base = me.getAttribute("data-base") || "";
  var path = location.pathname;
  if (path !== base + "/" && path !== base + "/index.html") return;
  if (/(^|;\s*)lang=/.test(document.cookie)) return;
  var langs = (me.getAttribute("data-langs") || "").split(",").filter(Boolean);
  var wants = navigator.languages || [navigator.language || ""];
  for (var i = 0; i < wants.length; i++) {
    var w = String(wants[i]).toLowerCase();
    for (var j = 0; j < langs.length; j++) {
      var l = langs[j];
      if (w === l || w.split("-")[0] === l.split("-")[0]) {
        document.cookie = "lang=" + l + ";path=/;max-age=31536000;SameSite=Lax";
        location.replace(base + "/" + l + "/");
        return;
      }
    }
    if (w.split("-")[0] === (me.getAttribute("data-default") || "en")) return;
  }
})();
// ========================___THIS_IS_THE_END___========================
// ===============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___===============
