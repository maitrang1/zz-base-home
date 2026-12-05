// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Page state for probe and halt scan, no chat text
// Flo: page url + title + IndexedDB names + word hits in dialogs and title
// I/O: arg (JSON list of halt words) > JSON {url, ttl, dbs[], hit, qr}
// ===================================================================
async function(words){
var out = { url: location.href, ttl: document.title, dbs: [], hit: '', qr: false };
try { var dbs = await indexedDB.databases(); out.dbs = dbs.map(function(d) { return String(d.name) + '@' + String(d.version); }); } catch (e) {}
var box = ''; var els = document.querySelectorAll('[role=dialog],[role=alertdialog],[class*=modal],[class*=popup]'); for (var i = 0; i < els.length && i < 20; i++) box += ' ' + (els[i].innerText || '');
var bt = document.body ? String(document.body.innerText || '') : ''; if (bt.length > 600) bt = '';
var hay = (document.title + ' ' + box + ' ' + bt).toLowerCase();
for (var j = 0; j < words.length; j++) { if (hay.indexOf(String(words[j]).toLowerCase()) >= 0) { out.hit = String(words[j]); break; } }
out.qr = !!document.querySelector('[class*=qrcode],[class*=qr-code],canvas[class*=qr],[aria-label*="QR"]');
return JSON.stringify(out);
}
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
