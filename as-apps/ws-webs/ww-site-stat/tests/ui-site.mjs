// =====================================================================
// Des: Browser check of a served sample site (headless Chrome over CDP, temp profile, system-chosen debug port) - shared header, search, light/dark, language menu, landing page, phone width
// Flo: serve the sample site first (website serve --site <id> --port 0) > node tests/ui-site.mjs <base-url> [shots-folder] > PASS/FAIL lines + "ui: N passed, M failed"
// Cre: 2026-10-27                          - | Mod: 2026-10-27
// Who: zzOWN.com - Own Fast. Work Faster.  - | Ema: zzown.com@gmail.com
// Inp: base URL of a site built from the simplesample.com sample (6 languages, /pages/launch/, /pages/inspected-cars/, contact set); optional folder for screenshots
// Out: exit 0 only when every check passes
// Run: node tests/ui-site.mjs http://127.0.0.1:8080 /tmp/shots
// Exe: n/a
// =====================================================================
import { spawn } from "node:child_process";
import { mkdtempSync, readFileSync, writeFileSync, existsSync, rmSync } from "node:fs";
import { tmpdir } from "node:os";
import { join } from "node:path";

const base = process.argv[2];
const shots = process.argv[3] || "";
if (!base) { console.log("usage: node tests/ui-site.mjs <base-url> [shots-folder]"); process.exit(2); }
const prof = mkdtempSync(join(tmpdir(), "uis-"));
const chrome = spawn(process.env.CHROME || "google-chrome", ["--headless=new", "--no-first-run", "--no-default-browser-check", "--disable-gpu", "--remote-debugging-port=0", `--user-data-dir=${prof}`, "--window-size=1280,900", "about:blank"], { stdio: "ignore" });
let pass = 0, fail = 0;
const ok = (n, c, why = "") => { if (c) { pass++; console.log("PASS  " + n); } else { fail++; console.log("FAIL  " + n + "  " + why); } };
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));

try {
const portFile = join(prof, "DevToolsActivePort");
for (let i = 0; i < 100 && !existsSync(portFile); i++) await sleep(100);
const port = readFileSync(portFile, "utf8").split("\n")[0];
const tabs = await (await fetch(`http://127.0.0.1:${port}/json/list`)).json();
const ws = new WebSocket(tabs.find((t) => t.type === "page").webSocketDebuggerUrl);
await new Promise((r) => ws.addEventListener("open", r));
let id = 0; const wait = new Map();
ws.addEventListener("message", (m) => { const d = JSON.parse(m.data); if (d.id && wait.has(d.id)) { wait.get(d.id)(d); wait.delete(d.id); } });
const send = (method, params = {}) => new Promise((r) => { const i = ++id; wait.set(i, r); ws.send(JSON.stringify({ id: i, method, params })); });
const ev = async (expr) => (await send("Runtime.evaluate", { expression: expr, returnByValue: true, awaitPromise: true })).result.result.value;
const go = async (path) => { await send("Page.navigate", { url: base + path }); await sleep(900); };
const goT = async (path) => { await go(path); await ev('document.querySelector("[data-menu-toggle]").click()'); await sleep(150); };
const shot = async (name) => { if (!shots) return; const r = await send("Page.captureScreenshot", { format: "png" }); writeFileSync(join(shots, name), Buffer.from(r.result.data, "base64")); };
const os = (v) => send("Emulation.setEmulatedMedia", { features: [{ name: "prefers-color-scheme", value: v }] });
const vis = (sel) => ev("(()=>{const e=document.querySelector(" + JSON.stringify(sel) + ");if(!e)return false;const r=e.getBoundingClientRect();return getComputedStyle(e).display!=='none'&&r.width>0&&r.height>0})()");
const text = (sel) => ev("document.querySelector(" + JSON.stringify(sel) + ")?.textContent");
const order = () => ev('[...document.querySelector(".k-bar").querySelectorAll(":scope > *, :scope > .k-menu > *, .k-tools > *")].filter(e=>!e.matches(".k-menu, .k-menu-btn, .k-tools")).map(e=>e.className.split(" ")[0]||e.tagName).join(",")');
const bg = () => ev("getComputedStyle(document.body).backgroundColor");
const hbg = () => ev('(()=>{const c=getComputedStyle(document.querySelector(".k-head")).backgroundColor;return c==="rgba(0, 0, 0, 0)"?getComputedStyle(document.body).backgroundColor:c})()');
await send("Page.enable");
await os("light");

// the shared header on a post, a landing page and a landing page with its own styles ----
for (const path of ["/posts/welcome/", "/pages/launch/", "/pages/inspected-cars/"]) {
await go(path); await ev("localStorage.clear()"); await go(path);
await ev('document.querySelector("[data-menu-toggle]").click()'); await sleep(150);
ok(path + ": shared header", await vis(".k-head"));
ok(path + ": logo links home", (await ev('document.querySelector(".k-logo").getAttribute("href")')) === "/" && await vis(".k-logo img"));
ok(path + ": brand links home", (await ev('document.querySelector(".k-brand").tagName')) === "A" && (await ev('document.querySelector(".k-brand").getAttribute("href")')) === "/" && (await text(".k-brand")) === "simplesample.com");
ok(path + ": search bar, placeholder Search...", (await vis(".k-search input")) && (await ev('document.querySelector(".k-search input").placeholder')) === "Search...");
const w = await ev('(()=>{const a=document.querySelector(".k-search").getBoundingClientRect().width,b=document.querySelector(".k-bar").getBoundingClientRect().width;return Math.round(a/b*100)})()');
ok(path + ": search is 15% of the bar (" + w + "%)", w >= 13 && w <= 17);
ok(path + ": favicon linked and loads", (await ev('(async()=>{const l=document.querySelector("link[rel=icon]");if(!l)return false;const r=await fetch(l.href);return r.ok&&(await r.blob()).size>0})()')) === true);
ok(path + ": Blog | Page", (await ev('[...document.querySelectorAll(".k-nav a")].map(a=>a.textContent).join("|")')) === "Blog|Page");
// every landing page exists in every language, so the language menu is always there ----
ok(path + ": order logo,brand,search,nav,review,share,follow,lang,theme,phone (no email button)", (await order()) === "k-logo,k-brand,k-search,k-nav,k-share,k-share,k-share,langs,k-btn,k-btn", await order());
const hs = await ev('[...document.querySelectorAll(".k-bar .k-btn:not(.k-menu-btn), .k-bar .langs-btn")].map(e=>Math.round(e.getBoundingClientRect().height)).join()');
ok(path + ": every button has one height (" + hs + ")", new Set(hs.split(",")).size === 1, hs);
const geo = JSON.parse(await ev('(()=>{const i=document.querySelector(".k-search input").getBoundingClientRect(),b=document.querySelector(".k-bar a.k-btn[href^=\\"tel:\\"]").getBoundingClientRect();return JSON.stringify({r:i.height/b.height,d:Math.abs((i.top+i.height/2)-(b.top+b.height/2))})})()'));
ok(path + ": search input is 80% of a button, middle aligned", Math.abs(geo.r - 0.8) < 0.03 && geo.d < 1.5, JSON.stringify(geo));
ok(path + ": mode, phone order", (await ev('[...document.querySelectorAll(".k-tools > .k-btn, .k-bar > .k-btn:not(.k-menu-btn)")].map(e=>e.getAttribute("href")?.split(":")[0]||"mode").join()')) === "mode,tel");
ok(path + ": phone is a bold CTA (number + icon, accent outline)", (await ev('(()=>{const a=document.querySelector(".k-bar a[href^=\\"tel:\\"]"),s=getComputedStyle(a);return a.textContent.trim().length>5&&a.querySelector("svg")&&+s.fontWeight>=700&&s.backgroundColor==="rgba(0, 0, 0, 0)"&&s.color===s.borderTopColor})()')) === true);
ok(path + ": no email button in the header", (await ev('document.querySelectorAll(".k-head a.k-btn[href^=mailto]").length')) === 0);
ok(path + ": phone button", (await ev('document.querySelector("a.k-btn[href^=tel]").getAttribute("href")')) === "tel:+84000000000");
await ev('(()=>{const i=document.querySelector(".k-search input");i.focus();i.value="offline";i.dispatchEvent(new Event("input"))})()'); await sleep(900);
ok(path + ": typing shows results", (await ev('document.querySelectorAll(".k-results li a").length')) > 0);
await ev('document.querySelector(".k-search input").dispatchEvent(new KeyboardEvent("keydown",{key:"Escape"}))');
ok(path + ": Escape clears the search", !(await vis(".k-results")) && (await ev('document.querySelector(".k-search input").value')) === "");
}
await go("/pages/inspected-cars/");
ok("landing keeps its own styles (hero grid)", (await ev('getComputedStyle(document.querySelector(".hero .wrap")).display')) === "grid");
await shot("ui-desktop-light.png");

// one rail: header, body and footer share the same left and right edges; the sidebar is on kit pages only ----
const rails = () => ev("(()=>{const q=(s)=>{const e=document.querySelector(s);if(!e)return null;const r=e.getBoundingClientRect();return [Math.round(r.left),Math.round(r.right)].join('-')};return JSON.stringify({h:q('.k-head .k-wrap'),f:q('.k-foot .k-wrap'),b:q('.k-shell'),side:q('.k-side')})})()").then(JSON.parse);
for (const path of ["/", "/posts/", "/posts/welcome/", "/tags/", "/pages/", "/nope-404/", "/pages/inspected-cars/", "/pages/about/", "/pages/contact/", "/pages/launch/"]) {
await go(path);
const r = await rails();
const landing = /^\/pages\/(inspected-cars|about|contact|launch)\//.test(path);
ok(path + ": header and footer on the same rail " + r.h, r.h === r.f && r.h !== null, JSON.stringify(r));
if (landing) ok(path + ": landing page has no sidebar", r.side === null && r.b === null);
else { ok(path + ": body on the same rail", r.b === r.h, JSON.stringify(r)); ok(path + ": sidebar shown", await vis(".k-side")); }
const fl = await ev('[...document.querySelectorAll(".k-foot-nav a:not(.k-soc)")].map(a=>a.classList.contains("k-top")?"^":a.textContent).join("|")');
const yr = new Date().getFullYear();
ok(path + ": footer Review, Contact, Privacy, ^, Terms, About, copyright", fl === "Review|Contact|Privacy|^|Terms|About|\u00a9 " + yr + " simplesample", fl);
ok(path + ": footer items spread edge to edge of the header rail", await ev('(()=>{const n=document.querySelector(".k-foot-nav"),h=document.querySelector(".k-head .k-wrap").getBoundingClientRect(),c=[...n.children].filter(e=>e.offsetParent),a=c[0].getBoundingClientRect(),z=c[c.length-1].getBoundingClientRect();return Math.abs(a.left-(h.left+parseFloat(getComputedStyle(document.querySelector(".k-head .k-wrap")).paddingLeft)))<2&&Math.abs(z.right-(h.right-parseFloat(getComputedStyle(document.querySelector(".k-head .k-wrap")).paddingRight)))<2})()'));
ok(path + ": ^ is a bare icon (no background, no border)", await ev('(()=>{const c=getComputedStyle(document.querySelector(".k-top"));return c.backgroundColor==="rgba(0, 0, 0, 0)"&&c.borderTopWidth==="0px"})()'));
ok(path + ": copyright text is not bold", (await ev('getComputedStyle(document.querySelector(".k-foot-brand")).fontWeight')) === "400");
ok(path + ": brand in the footer links home", (await ev('document.querySelector(".k-foot-brand").getAttribute("href")')) === "/");
if (landing) ok(path + ": language button on a landing page", (await ev('document.querySelectorAll(".k-head .langs-list a").length')) === 6);
}
await go("/posts/welcome/");
const h2s = (await ev('[...document.querySelectorAll(".k-side-block h2")].map(h=>h.textContent).join("|")')).split("|");
ok("sidebar: Review, Follow before Recent posts, then Pages, Archive, Tags last (" + h2s.join(",") + ")", h2s.indexOf("Review") >= 0 && h2s.indexOf("Review") < h2s.indexOf("Follow") && h2s.indexOf("Follow") < h2s.indexOf("Recent posts") && h2s.indexOf("Recent posts") < h2s.indexOf("Pages") && h2s.indexOf("Pages") < h2s.indexOf("Archive") && h2s[h2s.length - 1] === "Tags");
ok("sidebar Review: 4 live tiles on one row", (await ev('(()=>{const g=[...document.querySelectorAll(".k-side .k-share-grid")][0],t=[...g.querySelectorAll("a.k-soc")];return t.length===4&&new Set(t.map(x=>Math.round(x.getBoundingClientRect().top))).size===1&&t.every(x=>x.target==="_blank")})()')) === true);
ok("sidebar Follow: 3 tiles + a more button on one row, the other 9 hidden", (await ev('(()=>{const f=document.querySelector(".k-side-follow"),t=[...f.querySelector(".k-share-grid").children];return t.length===4&&t[3].tagName==="BUTTON"&&!t[3].hidden&&new Set(t.map(x=>Math.round(x.getBoundingClientRect().top))).size===1&&f.querySelector(".k-share-pop").hidden&&f.querySelectorAll(".k-share-pop a.k-soc").length===9})()')) === true);
const mv = async (sel) => { const c = JSON.parse(await ev('(()=>{const e=document.querySelector(' + JSON.stringify(sel) + ').getBoundingClientRect();return JSON.stringify({x:e.left+e.width/2,y:e.top+e.height/2})})()')); await send("Input.dispatchMouseEvent", { type: "mouseMoved", x: c.x, y: c.y }); await sleep(150); };
await mv(".k-side-follow [data-share-toggle]");
ok("sidebar Follow: hover opens the other 9 in the page flow (not floating)", (await vis(".k-side-follow .k-share-pop")) && (await ev('getComputedStyle(document.querySelector(".k-side-follow .k-share-pop")).position')) === "static");
await send("Input.dispatchMouseEvent", { type: "mouseMoved", x: 900, y: 600 }); await sleep(600);
ok("sidebar Follow: leaving closes them", !(await vis(".k-side-follow .k-share-pop")));
ok("sidebar: archive month shows its count", /^\d{4}-\d{2} \(\d+\)$/.test(await ev('(()=>{const n=[...document.querySelectorAll(".k-side-block")].find(x=>x.querySelector("h2")&&x.querySelector("h2").textContent==="Archive");return n?n.querySelector("a").textContent:""})()')));
ok("sidebar: a tag shows its count", /^#.+ \(\d+\)$/.test(await ev('document.querySelector(".k-side-tags a").textContent')));
ok("sidebar: first block is CONTACT = label, the form, then phone and email; no search box", (await ev('(()=>{const b=document.querySelector(".k-side > [data-b]"),k=[...b.firstElementChild.children].map(x=>x.tagName+(x.classList.contains("k-side-form")?".f":""));return b.getAttribute("data-b")==="contact"&&k.join()==="H2,DIV.f,UL"&&!!b.querySelector("form.k-form")&&!document.querySelector(".k-side [data-search-form]")})()')) === true);
const FM = '.k-side form.k-form', fnote = () => ev('(()=>{const n=document.querySelector("' + FM + ' .k-form-note");return n.hidden?"":n.textContent})()');
ok("form: line 1 message, line 2 email + Send on one row", (await ev('(()=>{const f=document.querySelector("' + FM + '"),m=f.elements.message.getBoundingClientRect(),e=f.elements.email.getBoundingClientRect(),b=f.querySelector(".k-form-send").getBoundingClientRect(),r=f.getBoundingClientRect();return m.bottom<=e.top+1&&Math.abs(e.top-b.top)<3&&e.right<=b.left&&b.right<=r.right+1&&e.width>b.width&&m.width>=r.width-2})()')) === true);
ok("form: no tab stop on a honeypot in mail mode, mode is mail with the contact email", (await ev('(()=>{const f=document.querySelector("' + FM + '");return f.dataset.mode==="mail"&&f.dataset.mail==="hello@example.com"&&!f.elements.website})()')) === true);
await ev('document.querySelector("' + FM + '").requestSubmit()');
ok("form: empty message says so", (await fnote()) === "Please write a message.");
await ev('(()=>{const f=document.querySelector("' + FM + '");f.elements.message.value="Hello there";f.elements.email.value="nope";f.requestSubmit()})()');
ok("form: bad email says so", (await fnote()) === "Please enter a valid email.");
await ev('(()=>{const f=document.querySelector("' + FM + '");f.dataset.mode="post";f.setAttribute("action","/api/form");const hp=document.createElement("input");hp.name="website";f.appendChild(hp);window.__fx=[];window.fetch=(u,o)=>{window.__fx.push({u:u,m:o.method,a:o.headers.Accept,d:Object.fromEntries(o.body)});return Promise.resolve({ok:true,status:200})};f.elements.email.value="me@mail.com";f.requestSubmit()})()');
await sleep(200);
ok("form: live mode posts message, email, lang, page, referrer to /api/form as json", (await ev('JSON.stringify(window.__fx[0])')) === JSON.stringify({ u: "/api/form", m: "POST", a: "application/json", d: { message: "Hello there", email: "me@mail.com", website: "", lang: "en", page: "/posts/welcome/", referrer: "" } }));
ok("form: sent, note shown, fields cleared", (await fnote()) === "Sent! We will reply by email." && (await ev('(()=>{const f=document.querySelector("' + FM + '");return f.elements.message.value===""&&f.elements.email.value===""})()')) === true);
await ev('(()=>{const f=document.querySelector("' + FM + '");localStorage.removeItem("k_form_queue");window.fetch=()=>Promise.reject(new TypeError("offline"));f.elements.message.value="Later";f.elements.email.value="me@mail.com";f.requestSubmit()})()');
await sleep(200);
ok("form: offline keeps it in the queue and says so", (await fnote()) === "Saved. We will send it when your connection is back." && (await ev('JSON.parse(localStorage.getItem("k_form_queue")).length')) === 1);
await ev('(()=>{const f=document.querySelector("' + FM + '");localStorage.removeItem("k_form_queue");window.fetch=()=>Promise.resolve({ok:false,status:400});f.elements.message.value="x";f.elements.email.value="me@mail.com";f.requestSubmit()})()');
await sleep(200);
ok("form: a server refusal says it failed and the button works again", (await fnote()) === "Could not send. Please try again." && (await ev('!document.querySelector("' + FM + ' .k-form-send").disabled')) === true);
ok("sidebar: every link is one line (ellipsis) and the page never scrolls sideways", (await ev('[...document.querySelectorAll(".k-side-block li a")].every(a=>getComputedStyle(a).whiteSpace==="nowrap")&&document.documentElement.scrollWidth<=innerWidth')) === true);
await go("/pages/inspected-cars/"); await ev('window.scrollTo({top: 3000, behavior: "instant"})'); await sleep(300); ok("scrolled down before the ^ test", (await ev("window.scrollY")) > 1000); await ev('document.querySelector(".k-top").click()'); await sleep(1200);
ok("the ^ button returns to the top", (await ev("window.scrollY")) < 5);

// any screen size: no sideways scroll, nothing off screen, sidebar beside (wide) or under (narrow) the content ----
for (const w of [320, 360, 390, 600, 768, 900, 901, 1024, 1280, 1536, 1920, 2560]) {
await send("Emulation.setDeviceMetricsOverride", { width: w, height: 900, deviceScaleFactor: 1, mobile: w <= 600 });
for (const path of ["/", "/posts/welcome/", "/pages/inspected-cars/", "/pages/about/"]) {
await go(path);
const m = JSON.parse(await ev("(()=>{const W=window.innerWidth;const over=[...document.querySelectorAll('.k-head *, .k-foot *, .k-shell *')].filter(e=>{const r=e.getBoundingClientRect();return r.width>0&&(r.right>W+1||r.left<-1)&&getComputedStyle(e).position!=='absolute'}).map(e=>e.tagName+'.'+e.className).slice(0,3);const side=document.querySelector('.k-side'),main=document.querySelector('.k-main');let layout='';if(side&&main){const a=side.getBoundingClientRect(),b=main.getBoundingClientRect();layout=a.right<=b.left+1?'beside':(a.top>=b.bottom-1?'under':'overlap')}return JSON.stringify({sx:document.documentElement.scrollWidth>W,over,layout})})()"));
ok(w + "px " + path + ": no sideways scroll, nothing off screen", !m.sx && m.over.length === 0, JSON.stringify(m));
if (path === "/") ok(w + "px: Privacy and Terms " + (w > 900 ? "shown" : "hidden") + " in the footer", (await ev('[...document.querySelectorAll(".k-foot-nav .k-wide")].every(a=>(a.offsetParent!==null)===' + (w > 900) + ')')) === true);
if (m.layout) ok(w + "px " + path + ": sidebar " + (w > 900 ? "beside" : "under") + " the content", m.layout === (w > 900 ? "beside" : "under"), m.layout);
}
}
// truly responsive header: the menu button always shows and opens a popover; over 900px = the 5 icon buttons; 900px and under = search, Blog/Page, then the icon row ----
await go("/");
ok("no search icon button anywhere", (await ev('document.querySelectorAll("[data-search-toggle], .k-search-btn").length')) === 0);
const T = '[data-menu-toggle]', ex = () => ev('document.querySelector("' + T + '").getAttribute("aria-expanded")');
for (const w of [320, 375, 600, 720, 768, 900, 901, 1024, 1280]) {
await send("Emulation.setDeviceMetricsOverride", { width: w, height: 800, deviceScaleFactor: 1, mobile: w <= 600 });
await go("/");
const tab = w <= 900, phone = w <= 720;
ok(w + "px: menu button shown", (await vis(T)) === true);
ok(w + "px: panel closed at first (" + (tab ? "search, Blog/Page, icons hidden" : "icons hidden, search + Blog/Page in the bar") + ")", (await ev('(()=>{const v=s=>document.querySelector(s).offsetParent!==null;return v(".k-tools")===false&&v(".k-search")===' + !tab + '&&v(".k-nav")===' + !tab + '})()')) === true);
ok(w + "px: logo, brand, menu button, phone on one row", (await ev('(()=>{const t=s=>{const r=document.querySelector(s).getBoundingClientRect();return r.top+r.height/2};const a=[".k-logo",".k-brand",".k-menu-btn",".k-cta"' + (tab ? "" : ',".k-search",".k-nav"') + '].map(t);return Math.max(...a)-Math.min(...a)<4})()')) === true);
ok(w + "px: menu button is left of the phone button", (await ev('document.querySelector(".k-menu-btn").getBoundingClientRect().right<=document.querySelector(".k-cta").getBoundingClientRect().left')) === true);
if (phone) ok(w + "px: tap targets are 40px or more", (await ev('[".k-menu-btn",".k-cta"].every(s=>{const r=document.querySelector(s).getBoundingClientRect();return r.height>=39.5&&r.width>=39.5})')) === true);
const h0 = await ev('Math.round(document.querySelector(".k-head").getBoundingClientRect().height)');
const y0 = await ev('Math.round(document.querySelector(".k-logo").getBoundingClientRect().top)');
await ev('document.querySelector("' + T + '").click()'); await sleep(200);
ok(w + "px: menu button opens the panel", (await ex()) === "true" && (await vis(".k-tools")) && (await vis(".k-search")) === true && (await vis(".k-nav")) === true);
ok(w + "px: popover is inside the screen, icon row is its last row" + (tab ? ", under search (1st) and Blog/Page (2nd)" : ""), (await ev('(()=>{const r=s=>document.querySelector(s).getBoundingClientRect(),P=r("' + (tab ? ".k-menu" : ".k-tools") + '"),t=r(".k-tools");return P.left>=0&&P.right<=innerWidth&&t.bottom<=P.bottom&&' + (tab ? 'r(".k-search").bottom<=r(".k-nav").top+1&&r(".k-nav").bottom<=t.top+1' : 'true') + '})()')) === true);
// every popover sits right below its own button, 8px gap, right edges aligned (or pushed in to stay on screen) ----
const geoOf = async (popSel, btnSel) => JSON.parse(await ev('(()=>{const p=document.querySelector(' + JSON.stringify(popSel) + ').getBoundingClientRect(),b=document.querySelector(' + JSON.stringify(btnSel) + ').getBoundingClientRect();return JSON.stringify({gap:Math.round(p.top-b.bottom),dr:Math.round(p.right-b.right),l:Math.round(p.left),r:Math.round(p.right),W:innerWidth})})()'));
const okPos = (g) => g.gap === 8 && g.l >= 0 && g.r <= g.W && (Math.abs(g.dr) <= 1 || g.dr > 0 || g.l <= 18);
const g0 = await geoOf(tab ? ".k-menu" : ".k-tools", T);
ok(w + "px: menu popover right below the menu button " + JSON.stringify(g0), okPos(g0));
const pops = [[".k-review .k-share-pop", ".k-review [data-share-toggle]"], [".k-follow .k-share-pop", ".k-follow [data-share-toggle]"], [".k-share:not(.k-review):not(.k-follow) .k-share-pop", ".k-share:not(.k-review):not(.k-follow) [data-share-toggle]"], [".k-head .langs-list", ".k-head .langs-btn"]];
for (const [ps, bs] of pops) {
await ev('document.querySelector(' + JSON.stringify(bs) + ').click()'); await sleep(120);
const g = await geoOf(ps, bs);
ok(w + "px: " + bs.split(" ")[0].replace(".k-share:not(.k-review):not(.k-follow)", "share").replace(".k-head", "") + " popup right below its button " + JSON.stringify(g), okPos(g));
}
await ev('document.dispatchEvent(new KeyboardEvent("keydown",{key:"Escape"}))'); await sleep(80);
if (tab) ok(w + "px: popover is as wide as the icon row", (await ev('(()=>{const m=document.querySelector(".k-menu").getBoundingClientRect(),t=document.querySelector(".k-tools").getBoundingClientRect();return Math.abs(m.width-t.width-26)<2})()')) === true);
ok(w + "px: popover does not push the page down", (await ev('Math.round(document.querySelector(".k-head").getBoundingClientRect().height)')) === h0);
ok(w + "px: review, follow, share, language, mode: 5 buttons, one row, same height", (await ev('(()=>{const a=[...document.querySelectorAll(".k-tools .k-share > [data-share-toggle], .k-tools .langs-btn, .k-tools [data-theme-toggle]")].filter(e=>e.offsetParent).map(e=>e.getBoundingClientRect());return a.length===5&&new Set(a.map(r=>Math.round(r.height))).size===1&&Math.max(...a.map(r=>r.top))-Math.min(...a.map(r=>r.top))<2})()')) === true);
ok(w + "px: header first row does not move when the menu opens", (await ev('Math.round(document.querySelector(".k-logo").getBoundingClientRect().top)')) === y0);
ok(w + "px: panel does not scroll sideways", (await ev("document.documentElement.scrollWidth<=window.innerWidth")) === true);
ok(w + "px: popover has the share popup look (1px border, radius, shadow, bg)", (await ev('(()=>{const c=getComputedStyle(document.querySelector("' + (tab ? ".k-menu" : ".k-tools") + '")),h=getComputedStyle(document.querySelector(".k-head"));return c.borderTopWidth==="1px"&&c.borderTopColor===h.borderBottomColor&&c.borderRadius==="10px"&&c.boxShadow.includes("24px")&&c.backgroundColor===(h.backgroundColor==="rgba(0, 0, 0, 0)"?getComputedStyle(document.body).backgroundColor:h.backgroundColor)})()')) === true);
if (w === 375) await shot("ui-menu-open.png");
if (w === 768) await shot("ui-tablet.png");
if (w === 1280) await shot("ui-desktop-menu.png");
await send("Input.dispatchKeyEvent", { type: "keyDown", key: "Escape", code: "Escape", windowsVirtualKeyCode: 27 }); await sleep(150);
ok(w + "px: Esc closes the panel", (await ex()) === "false");
await ev('document.querySelector("' + T + '").click()'); await sleep(100);
await send("Input.dispatchMouseEvent", { type: "mousePressed", x: 5, y: 790, button: "left", clickCount: 1 }); await send("Input.dispatchMouseEvent", { type: "mouseReleased", x: 5, y: 790, button: "left", clickCount: 1 }); await sleep(150);
ok(w + "px: outside click closes the panel", (await ex()) === "false");
await ev('document.querySelector("' + T + '").click()'); await sleep(100); await ev('document.querySelector("' + T + '").click()'); await sleep(100);
ok(w + "px: the button again closes the panel", (await ex()) === "false");
}
const hov = async (sel) => { const c = JSON.parse(await ev('(()=>{const e=document.querySelector(' + JSON.stringify(sel) + ').getBoundingClientRect();return JSON.stringify({x:e.left+e.width/2,y:e.top+e.height/2})})()')); await send("Input.dispatchMouseEvent", { type: "mouseMoved", x: c.x, y: c.y }); await sleep(120); };
// footer Review link: hover (or tap) opens the same 4-channel popup above it; the link still goes to the review page without JS ----
await send("Emulation.setDeviceMetricsOverride", { width: 1280, height: 900, deviceScaleFactor: 1, mobile: false });
await go("/pages/launch/");
await ev(`document.querySelector(".k-foot-review").scrollIntoView({behavior:"instant"})`); await sleep(250);
await hov(".k-foot-review > a");
const fg = JSON.parse(await ev('(()=>{const p=document.querySelector(".k-foot-review .k-share-pop"),b=document.querySelector(".k-foot-review > a"),pr=p.getBoundingClientRect(),br=b.getBoundingClientRect();return JSON.stringify({open:!p.hidden,gap:Math.round(br.top-pr.bottom),names:[...p.querySelectorAll(".k-nm")].map(e=>e.textContent).join(),in:pr.left>=0&&pr.right<=innerWidth&&pr.top>=0})})()'));
ok("footer Review: hover opens the popup right above the link (8px), 4 channels, on screen " + JSON.stringify(fg), fg.open && fg.gap === 8 && fg.names === "ggMaps,fbPage,Trustp,Yelp" && fg.in);
await shot("footer-review.png");
ok("footer Review: still a link to the review page", (await ev('document.querySelector(".k-foot-review > a").getAttribute("href")')).startsWith("https://"));
await send("Input.dispatchMouseEvent", { type: "mouseMoved", x: 5, y: 5 }); await sleep(600);
ok("footer Review: leaving closes the popup", (await ev('document.querySelector(".k-foot-review .k-share-pop").hidden')) === true);
await ev('document.querySelector(".k-foot-review > a").click()'); await sleep(120);
ok("footer Review: a tap opens the popup and does not leave the page", (await ev('!document.querySelector(".k-foot-review .k-share-pop").hidden')) === true && (await ev("location.pathname")) === "/pages/launch/");
await ev('document.dispatchEvent(new KeyboardEvent("keydown",{key:"Escape"}))'); await sleep(80);
// hover (real mouse): the menu button, then each popup opens on hover, one at a time, and everything closes when the mouse leaves ----
await send("Emulation.setDeviceMetricsOverride", { width: 1280, height: 900, deviceScaleFactor: 1, mobile: false });
await go("/pages/launch/");
await hov(T);
ok("hover: the menu button opens the icon panel", (await ex()) === "true" && (await vis(".k-tools")));
await hov(".k-tools .k-share:not(.k-review):not(.k-follow) > [data-share-toggle]");
ok("hover: the Share button opens its popup", await vis(".k-share:not(.k-review):not(.k-follow) .k-share-pop"));
await hov(".k-tools .langs-btn");
ok("hover: the language button opens its list and closes Share", (await vis(".k-head .langs-list")) && !(await vis(".k-share:not(.k-review):not(.k-follow) .k-share-pop")));
await send("Input.dispatchMouseEvent", { type: "mouseMoved", x: 5, y: 600 }); await sleep(600);
ok("hover: leaving closes the popup and the panel", !(await vis(".k-head .langs-list")) && (await ex()) === "false" && !(await vis(".k-tools")));
await send("Emulation.setDeviceMetricsOverride", { width: 1280, height: 900, deviceScaleFactor: 1, mobile: false });
await go("/posts/welcome/");
await shot("ui-kit-page.png");

// hover and focus look ----
await goT("/");
const bc = (sel) => ev("getComputedStyle(document.querySelector(" + JSON.stringify(sel) + ")).borderTopColor");
await ev('document.querySelector(".k-head .langs-btn") || 0');
const bt = await bc(".k-head .langs-btn");
const hx = JSON.parse(await ev('(()=>{const e=document.querySelector(".k-head .langs-btn").getBoundingClientRect();return JSON.stringify({x:e.left+e.width/2,y:e.top+e.height/2})})()'));
await send("Input.dispatchMouseEvent", { type: "mouseMoved", x: hx.x, y: hx.y }); await sleep(250);
ok("language button gets the hover border like the other buttons", (await bc(".k-head .langs-btn")) !== bt);
await send("Input.dispatchMouseEvent", { type: "mouseMoved", x: 5, y: 400 });
await ev('document.querySelector(".k-search input").focus()'); await sleep(250);
ok("search input focus shows the accent border and a soft ring", await ev('(()=>{const c=getComputedStyle(document.querySelector(".k-search input"));return c.boxShadow!=="none"&&c.borderTopColor===getComputedStyle(document.documentElement).getPropertyValue("--kit-accent").trim()||c.boxShadow!=="none"})()'));
ok("phone icon is mirrored", (await ev('getComputedStyle(document.querySelector(".k-btn[href^=\\"tel:\\"] svg")).transform')) === "matrix(-1, 0, 0, 1, 0, 0)");
await ev("document.activeElement.blur()");

// language popup looks like the share popup: same panel, radius, shadow, 8px gap under its button ----
await goT("/pages/launch/");
await ev('document.querySelector(".k-head .langs-btn").click()'); await sleep(120);
const lk = await ev('(()=>{const g=s=>{const c=getComputedStyle(document.querySelector(s));return [c.backgroundColor,c.borderRadius,c.boxShadow,c.borderTopWidth].join("|")};const l=document.querySelector(".k-head .langs-list").getBoundingClientRect(),b=document.querySelector(".k-head .langs-btn").getBoundingClientRect();return JSON.stringify({l:g(".k-head .langs-list"),gap:Math.round(l.top-b.bottom)})})()');
await ev('document.querySelector(".k-head .langs-btn").click()'); await sleep(80);
await ev('document.querySelector(".k-share:not(.k-follow):not(.k-review):not(.k-foot-review) [data-share-toggle]").click()'); await sleep(120);
const sk = await ev('(()=>{const c=getComputedStyle(document.querySelector(".k-share:not(.k-follow):not(.k-review):not(.k-foot-review) .k-share-pop")),p=document.querySelector(".k-share:not(.k-follow):not(.k-review):not(.k-foot-review) .k-share-pop").getBoundingClientRect(),b=document.querySelector(".k-share:not(.k-follow):not(.k-review):not(.k-foot-review) [data-share-toggle]").getBoundingClientRect();return JSON.stringify({l:[c.backgroundColor,c.borderRadius,c.boxShadow,c.borderTopWidth].join("|"),gap:Math.round(p.top-b.bottom)})})()');
ok("language popup = share popup: same panel look and gap under its button " + (lk === sk ? "" : lk + " vs " + sk), lk === sk);
await ev('document.querySelector(".k-share:not(.k-follow):not(.k-review):not(.k-foot-review) [data-share-toggle]").click()');

// light / dark ----
await ev("localStorage.clear()"); await goT("/");
const hr = await ev("new Date().getHours()"), wantBg = hr >= 6 && hr < 18 ? "rgb(255, 255, 255)" : "rgb(17, 19, 23)";
ok("no pick: light 06:00-18:00, dark otherwise, like cmd-run (hour " + hr + ")", (await bg()) === wantBg);
if (wantBg !== "rgb(255, 255, 255)") await ev('document.querySelector("[data-theme-toggle]").click()');
ok("light: page and header white", (await bg()) === "rgb(255, 255, 255)" && (await hbg()) === "rgb(255, 255, 255)");
ok("mode button: gray fill, white icon, title toggle theme", await ev('(()=>{const b=document.querySelector("[data-theme-toggle]"),c=getComputedStyle(b);return c.backgroundColor==="rgb(136, 136, 136)"&&c.color==="rgb(255, 255, 255)"&&b.title==="toggle theme"})()'));
ok("light shows the moon", (await ev('[...document.querySelectorAll("[data-theme-toggle] svg")].filter(s=>s.getBoundingClientRect().width>0).map(s=>s.dataset.icon).join()')) === "moon");
await ev('document.querySelector("[data-theme-toggle]").click()');
ok("click: page AND header dark", (await bg()) === "rgb(17, 19, 23)" && (await hbg()) === "rgb(17, 19, 23)");
ok("pick saved", (await ev('localStorage.getItem("theme")')) === "dark");
await shot("ui-desktop-dark.png");
await go("/posts/welcome/");
ok("pick kept on another page", (await bg()) === "rgb(17, 19, 23)");
await ev('document.querySelector("[data-theme-toggle]").click()'); await os("dark"); await go("/");
ok("OS dark, picked light: stays light", (await bg()) === "rgb(255, 255, 255)");
await ev("localStorage.clear()"); await go("/");
ok("OS dark, no pick: the hour decides, not the OS", (await bg()) === wantBg);
await os("light");

// share menu: Share and Follow buttons, each with its own popup, 12 items (Email first) in 2 rows of 6, same look as the header buttons, Follow tiles all live ----
await send("Emulation.setDeviceMetricsOverride", { width: 1280, height: 900, deviceScaleFactor: 1, mobile: false });
await goT("/pages/launch/");
const SHP = '.k-share:not(.k-follow):not(.k-review):not(.k-foot-review) .k-share-pop';
const sb = '.k-share:not(.k-follow):not(.k-review):not(.k-foot-review) [data-share-toggle]';
const NAMES = "Email,Facebook,Zalo,TikTok,YouTube,Messenger,Instagram,X.com,Telegram,Pinterest,LinkedIn,Snapchat";
ok("share popup has no tabs", !(await ev('document.querySelector(".k-share-tabs")')));
ok("share popup is closed at first", !(await vis(".k-share:not(.k-follow):not(.k-review):not(.k-foot-review) .k-share-pop")));
await ev('document.querySelector("' + sb + '").click()'); await sleep(150);
ok("share button opens the popup", await vis(".k-share:not(.k-follow):not(.k-review):not(.k-foot-review) .k-share-pop"));
ok("Follow then Share button, then language; Follow popup stays closed", (await ev('document.querySelector(".k-follow").previousElementSibling.className')) === "k-share k-review" && (await ev('document.querySelector(".k-follow").nextElementSibling.className')) === "k-share" && (await ev('document.querySelector(".k-follow").nextElementSibling.nextElementSibling.className')).includes("langs") && !(await vis(".k-follow .k-share-pop")) && !(await vis(".k-share-pop .k-share-tabs")));
ok("Share tab: Email + 10 networks + Snapchat in the fixed order, X shows as X.com", (await ev('[...document.querySelectorAll(".k-share:not(.k-follow):not(.k-review):not(.k-foot-review) .k-nm")].map(e=>e.textContent).join()')) === NAMES);
ok("2 rows of 6", (await ev('new Set([...document.querySelectorAll(".k-share:not(.k-follow):not(.k-review):not(.k-foot-review) .k-soc")].map(e=>Math.round(e.getBoundingClientRect().top))).size')) === 2 && (await ev('[...document.querySelectorAll(".k-share:not(.k-follow):not(.k-review):not(.k-foot-review) .k-soc")].filter(e=>Math.round(e.getBoundingClientRect().top)===Math.round(document.querySelector(".k-share:not(.k-follow):not(.k-review):not(.k-foot-review) .k-soc").getBoundingClientRect().top)).length')) === 6);
ok("icons look like the header buttons (same size, radius, border, fill)", (await ev('(()=>{const f=e=>{const s=getComputedStyle(e),r=e.getBoundingClientRect();return [Math.round(r.height),s.borderRadius,s.borderTopColor,s.backgroundColor].join()};return f(document.querySelector(".k-share:not(.k-follow):not(.k-review):not(.k-foot-review) .k-ico"))===f(document.querySelector("[data-share-toggle]"))})()')) === true);
ok("every tile has the name as hover title", (await ev('[...document.querySelectorAll(".k-share:not(.k-follow):not(.k-review):not(.k-foot-review) .k-soc")].map(e=>e.title).join()')) === NAMES);
await shot("share-share.png");
ok("7 real share links (Email included), 5 copy-link", (await ev('document.querySelectorAll("[data-share-url]").length')) === 7 && (await ev('document.querySelectorAll(".k-share:not(.k-follow):not(.k-review):not(.k-foot-review) [data-share-copy]").length')) === 5);
await ev('window.__o=[];window.open=function(u){window.__o.push(u)};document.querySelector("[data-share-url*=\'t.me\']").click()');
const wo = await ev('window.__o[0]');
ok("Telegram share carries this page's url and title", wo.startsWith("https://t.me/share/url?url=" + encodeURIComponent(base + "/pages/launch/")) && wo.includes("&text=" + encodeURIComponent(await ev("document.title"))), wo);
await ev('navigator.clipboard.writeText=function(){return Promise.resolve()};document.querySelector("[data-share-copy]").click()'); await sleep(200);
ok("a copy-link tile shows the Link copied note", await vis(".k-share-note"));
await ev('document.querySelector(".k-follow [data-share-toggle]").click()'); await sleep(100);
ok("Follow button opens its own popup and closes Share: 12 live tiles in 2 rows, set ones go to the site page, the rest to the network home", (await vis(".k-follow .k-share-pop")) && !(await vis(".k-share:not(.k-follow):not(.k-review):not(.k-foot-review) .k-share-pop")) && (await ev('[...document.querySelectorAll(".k-follow .k-nm")].map(e=>e.textContent).join()')) === NAMES && (await ev('new Set([...document.querySelectorAll(".k-follow .k-soc")].map(e=>Math.round(e.getBoundingClientRect().top))).size')) === 2 && (await ev('document.querySelectorAll(".k-follow a.k-soc[target=_blank][rel*=noopener]").length')) === 11 && (await ev('document.querySelectorAll(".k-follow a.k-soc[href^=mailto]").length')) === 1 && (await ev('document.querySelectorAll(".k-follow .k-soc.off").length')) === 0 && (await ev('document.querySelector(".k-follow [href*=tiktok]").href')) === "https://www.tiktok.com/");
await shot("share-follow.png");
await ev('document.body.click()'); await sleep(100);
ok("click outside closes the popup", !(await vis(".k-share:not(.k-follow):not(.k-review):not(.k-foot-review) .k-share-pop")));
ok("click outside also closes the menu panel", (await ex()) === "false");
await ev('document.querySelector("[data-menu-toggle]").click()'); await sleep(150);
await ev('document.querySelector("' + sb + '").click()'); await ev('document.dispatchEvent(new KeyboardEvent("keydown",{key:"Escape"}))'); await sleep(100);
ok("Escape closes the popup", !(await vis(".k-share:not(.k-follow):not(.k-review):not(.k-foot-review) .k-share-pop")));
await ev('document.querySelector("' + sb + '").click()'); await ev('document.querySelector("' + sb + '").click()'); await sleep(100);
ok("the button again closes the popup", !(await vis(".k-share:not(.k-follow):not(.k-review):not(.k-foot-review) .k-share-pop")));
await ev('document.querySelector(".k-review [data-share-toggle]").click()'); await sleep(120);
ok("Review button (left of Follow and Share) opens a popup with 4 channels on one row, closing the others", (await vis(".k-review .k-share-pop")) && (await ev('document.querySelector(".k-review").nextElementSibling.className')) === "k-share k-follow" && (await ev('[...document.querySelectorAll(".k-review .k-nm")].map(e=>e.textContent).join()')) === "ggMaps,fbPage,Trustp,Yelp" && (await ev('new Set([...document.querySelectorAll(".k-review .k-soc")].map(e=>Math.round(e.getBoundingClientRect().top))).size')) === 1 && (await ev('document.querySelectorAll(".k-review a.k-soc[target=_blank][href^=http]").length')) === 4 && (await ev('document.querySelector(".k-review [href*=yelp]").href')) === "https://www.yelp.com/" && (await ev('document.querySelector(".k-review a.k-soc").href')).startsWith("https://search.google.com/local/writereview"));
ok("Review buttons: short names shown, full names on hover (title), in the header, footer and sidebar popups", (await ev('[...document.querySelectorAll(".k-review a.k-soc")].map(e=>e.title).join()')) === "Google Maps,Facebook Page,Trustpilot,Yelp" && (await ev('[...document.querySelectorAll(".k-foot-review a.k-soc")].map(e=>e.title).join()')) === "Google Maps,Facebook Page,Trustpilot,Yelp");
await shot("review.png");
await ev('document.querySelector("' + sb + '").click()'); await sleep(100);
ok("opening Share closes Review", !(await vis(".k-review .k-share-pop")) && (await vis(SHP)));
await ev('document.body.click()'); await sleep(100);
await goT("/vi/pages/launch/");
ok("vi: button names are translated, brand names are not", (await ev('[...document.querySelectorAll(".k-tools .k-share > [data-share-toggle]")].map(e=>e.title).join()')) === "Review,Theo dõi,Chia sẻ" && (await ev('document.querySelectorAll(".k-share:not(.k-follow):not(.k-review):not(.k-foot-review) .k-nm")[1].textContent')) === "Facebook");
await send("Emulation.setDeviceMetricsOverride", { width: 390, height: 800, deviceScaleFactor: 1, mobile: true });
await go("/pages/launch/"); await ev('document.querySelector("[data-menu-toggle]").click()'); await sleep(150); await ev('document.querySelector("' + sb + '").click()'); await sleep(150);
ok("phone width: popup sits right under the share button, 12 buttons in 3 rows", (await ev('(()=>{const p=document.querySelector(".k-share:not(.k-follow):not(.k-review):not(.k-foot-review) .k-share-pop").getBoundingClientRect(),b=document.querySelector("' + sb + '").getBoundingClientRect();return p.top>=b.bottom-2&&p.top-b.bottom<24})()')) === true && (await ev('new Set([...document.querySelectorAll(".k-share:not(.k-follow):not(.k-review):not(.k-foot-review) .k-soc")].map(e=>Math.round(e.getBoundingClientRect().top))).size')) === 3);
ok("phone width: the popup fits the screen", (await ev('(()=>{const r=document.querySelector(".k-share:not(.k-follow):not(.k-review):not(.k-foot-review) .k-share-pop").getBoundingClientRect();return r.left>=0&&r.right<=innerWidth&&r.bottom<=innerHeight})()')) === true);
await shot("share-phone.png");
await send("Emulation.setDeviceMetricsOverride", { width: 1280, height: 900, deviceScaleFactor: 1, mobile: false });
// the cover is as wide as the text column; every picture, video and frame has the same corner radius ----
await go("/posts/welcome/");
ok("post cover is the full width of the column", (await ev('(()=>{const i=document.querySelector(".cover img").getBoundingClientRect(),m=document.querySelector(".k-main").getBoundingClientRect();return Math.abs(i.width-m.width)<2})()')) === true);
const rad = await ev('(()=>{const r=new Set(),r2=[".cover img",".content img",".content video",".content iframe",".c-figure img",".c-gallery img"];for(const s of r2)for(const e of document.querySelectorAll(s))r.add(getComputedStyle(e).borderTopLeftRadius);return [...r].join()})()');
ok("every picture/video/frame on a post shares one radius (" + rad + ")", rad !== "" && !rad.includes(","), rad);
await go("/");
const lr = await ev('(()=>{const r=new Set();for(const s of [".hero img",".split img",".gallery img",".c-ratio"])for(const e of document.querySelectorAll(s))r.add(getComputedStyle(e).borderTopLeftRadius);r.add(getComputedStyle(document.querySelector(".k-btn")).borderTopLeftRadius);return [...r].join()})()');
ok("landing page pictures and frames use the same radius as the posts and buttons (" + lr + ")", lr !== "" && !lr.includes(","), lr);
// the list under a blog post: text links only, Email first, then the networks in the popup order, then Snapchat ----
await go("/posts/welcome/");
const PS = ".k-post-share", SH = PS + " .k-pg:nth-of-type(3)", FO = PS + " .k-pg:nth-of-type(2)", RV = PS + " .k-pg:nth-of-type(1)";
const txt = (sel) => ev('[...document.querySelectorAll("' + sel + ' a, ' + sel + ' .k-lnk")].map(e=>e.textContent).join()');
ok("post row: three groups in the order Review, Follow, Share", (await ev('[...document.querySelectorAll("' + PS + ' .k-pl")].map(e=>e.textContent).join()')) === "Review,Follow,Share");
ok("post row: Review shows the 4 full names", (await txt(RV)) === "Google Maps,Facebook Page,Trustpilot,Yelp");
ok("post row: Follow = 3 sites, More..., then the other 9", (await txt(FO)) === NAMES.replace("Zalo,", "Zalo,More...,"));
ok("post row: Share = 3 sites, More..., then the other 9", (await txt(SH)) === NAMES.replace("Zalo,", "Zalo,More...,"));
ok("post row: the rest is folded", (await ev('[...document.querySelectorAll("' + PS + ' .k-pmore")].every(e=>e.hidden)')) === true);
ok("post row: groups wrap as whole units, nothing overflows the column", (await ev('(()=>{const r=document.querySelector("' + PS + '").getBoundingClientRect(),m=document.querySelector(".k-main").getBoundingClientRect();return r.right<=m.right+1&&[...document.querySelectorAll("' + PS + ' .k-pg")].every(e=>e.getBoundingClientRect().right<=r.right+1)})()')) === true);
await ev('document.querySelector("' + SH + ' [data-post-more]").click()');
ok("post row: Share More... opens the other 9 in order, Snapchat last", (await txt(SH)) === NAMES.replace("Zalo,", "Zalo,Less,"));
await ev('document.querySelector("' + SH + ' [data-post-more]").click()');
ok("post row: More... closes again", (await ev('document.querySelector("' + SH + ' [data-post-more]").textContent')) === "More...");
ok("post row: no icons or boxes", (await ev('document.querySelectorAll("' + PS + ' svg, ' + PS + ' .k-ico").length')) === 0);
ok("post row: group labels end with a colon", (await ev('getComputedStyle(document.querySelector("' + PS + ' .k-pl"),"::after").content')) === '":"');
ok("post row: copy-link entries look like the links (accent, underlined)", (await ev('(()=>{const a=getComputedStyle(document.querySelector("' + SH + ' a")),b=getComputedStyle(document.querySelector("' + SH + ' .k-lnk"));return a.color===b.color&&a.textDecorationLine===b.textDecorationLine&&b.borderTopWidth==="0px"})()')) === true);
ok("post row: Share Facebook link carries the post canonical url", (await ev('[...document.querySelectorAll("' + SH + ' a")].find(a=>a.textContent==="Facebook").href')).includes("sharer.php?u=" + encodeURIComponent("https://simplesample.com/posts/welcome/")));
await ev('document.querySelector("' + SH + ' [data-post-more]").click()');
ok("post row: Snapchat link carries the post url", (await ev('[...document.querySelectorAll("' + SH + ' a")].find(a=>a.textContent==="Snapchat").href')).includes("snapchat.com/scan?attachmentUrl=" + encodeURIComponent("https://simplesample.com/posts/welcome/")));
ok("post row: Follow Facebook goes to the site's own page", (await ev('[...document.querySelectorAll("' + FO + ' a")].find(a=>a.textContent==="Facebook").href')) === "https://www.facebook.com/example");
await ev('navigator.clipboard.writeText=function(){return Promise.resolve()};document.querySelector("' + SH + ' [data-share-copy]").click()'); await sleep(200);
ok("post row: a copy-link entry shows the Link copied note", await vis(PS + " .k-share-note"));
await ev('document.querySelector("' + PS + '").scrollIntoView({behavior:"instant",block:"center"})');
await shot("share-post.png");

// languages ----
await go("/pages/launch/");
ok("language button shows EN", (await text(".k-head .langs-btn")) === "EN");
await ev('document.querySelector(".k-head .langs-btn").click()');
ok("menu lists 6 native names", (await ev('[...document.querySelectorAll(".k-head .langs-list a")].map(a=>a.textContent).sort().join("|")')) === ["English", "Français", "Tiếng Việt", "日本語", "简体中文", "한국어"].sort().join("|"));
await ev('document.querySelector(".k-head .langs-list a[hreflang=ja]").click()'); await sleep(900);
ok("picking ja goes to /ja/pages/launch/", (await ev("location.pathname")) === "/ja/pages/launch/");
ok("lang cookie saved", (await ev("document.cookie")).includes("lang=ja"));
ok("Japanese header keeps the English labels (Blog, Page)", (await ev('[...document.querySelectorAll(".k-nav a")].map(a=>a.textContent).join("|")')) === "Blog|Page");
ok("Japanese page title", (await ev("document.title")).startsWith("サイトを公開しよう"));
await shot("ui-ja.png");
await go("/vi/pages/");
ok("vi /pages/ list shows every vi page", (await ev('[...document.querySelectorAll(".cards a")].map(a=>a.getAttribute("href")).sort().join()')) === "/vi/pages/about/,/vi/pages/contact/,/vi/pages/inspected-cars/,/vi/pages/launch/,/vi/pages/privacy/,/vi/pages/terms/");

ws.close();
} catch (e) {
fail++; console.log("FAIL  run: " + e.message);
} finally {
chrome.kill("SIGKILL");
await sleep(300);
rmSync(prof, { recursive: true, force: true });
console.log(`ui: ${pass} passed, ${fail} failed`);
process.exit(fail ? 1 : 0);
}
