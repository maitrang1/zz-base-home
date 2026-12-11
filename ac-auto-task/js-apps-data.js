// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Made-up data for the screens not wired yet
// Flo: list apps > define screens > expose both
// I/O: none (static) > KIND, SCRN, SIDE globals
// ===================================================================
const KIND = [['chat', 'za-zalo-mess za-zalo-webs fb-face-webs cm-welc-mess rp-rule-matc sl-tick-time hf-huma-queu em-repl-draf gc-zalo-grou-mana gp-chat-dige sn-send-ledg'], ['sales', 'cm-cust-view gv-refe-code lk-refe-trac ld-form-capt ls-kocz-mast'], ['marketing', 'pp-post-send rf-prom-rank yt-vide-seoz bp-busi-prof hr-prof-hour ph-prof-phot nc-cita-audi hs-flas-sche lv-plan-shee ug-cust-coll kf-kocz-find fk-kocz-scor bf-kocz-brie cd-kocz-issu sd-kocz-ship rs-kocz-trac'], ['ops', 'pb-prod-bund mb-medi-bund dd-dupe-find pt-prod-temp pl-chat-link tk-prod-sync'], ['content', 'de-desc-gene vi-text-clea tr-tran-blog gd-outp-chek'], ['media', 'px-imag-batc'], ['web', 'ww-site-stat zz-zown-dcom sc-scra-webs wh-sign-recv'], ['vendors', 'ac-acfr-webs bb-bbb2-webs br-brev-webs bs-bsta-webs cf-cfla-webs cf-cfr2-webs cf-cron-webs cj-cjob-webs eb-ebri-webs gc-ggcr-webs mj-mjet-webs ne-neon-webs or-orac-webs os-payo-webs po-pola-webs rd-rend-webs ti-tigr-webs tu-turs-webs ur-urob-webs zr-zrow-webs'], ['dev', 'gh-gith-webs gl-gitl-webs ad-azur-webs zi-zipp-shar'], ['data', 'da-loca-driv da-loca-clou db-data-back rv-reti-poli'], ['monitor', 'hb-apps-stat ax-aler-dedu ah-acco-heal wr-repo-week'], ['safety', 'lw-clai-chec lw-disc-chec ai-labe-stam cn-cons-ledg tm-hour-gate ap-queu-gate'], ['system', 'wo-work-mode ru-runn-clou rr-name-upda id-edit-iden']].map(([name, list]) => ({ name, appz: list.split(' ') }));
const STAT = { red: 1, appr: 2, due: 3, live: 51 };
const RECE = [['09:12', 'Preview: partner add'], ['08:40', 'Approved: Sample Sedan 2019'], ['08:05', 'Price check: 1 high'], ['07:54', 'bund-cars failed']];
const SCRN = {
home: { titl: 'Home', icon: 'house', info: 'all apps', actz: { main: { labl: 'Today', type: 'home', cardz: [['circle-alert', STAT.red, 'red job', 'sche/list', 'err'], ['check', STAT.appr, 'to approve', 'queue/list', 'warn'], ['send', STAT.due, 'posts due', 'queue/due', ''], ['car', STAT.live, 'cars live', 'products/list', '']], needz: [['err', 'bund-cars job failed 2 h ago', 'sche/list'], ['warn', STAT.appr + ' posts wait for your yes', 'queue/list'], ['info', '1 price looks too high', 'products/price']] } } },
partners: { titl: 'Partners', icon: 'users', info: '3 partners', actz: {
main: { labl: 'Partners', type: 'partn', solo: true, cmdz: 'pn-part-dire list' } } },
products: { titl: 'Products', icon: 'car', info: '3 products', actz: {
main: { labl: 'Products', type: 'prodn', solo: true, cmdz: 'pm-prod-mast list' } } },
queue: { titl: 'Post queue', icon: 'send', info: 'next slot 14:00', actz: {
list: { labl: 'Approve', type: 'appr', rows: [['Sample Sedan 2019', 'Clean one-owner sedan. Contact us.'], ['Sample SUV 2021', 'Family SUV, full service history. Contact us.']], cmdz: 'ap-queu-gate yes' },
due: { labl: 'Post due', type: 'list', cols: ['Time', 'Car', 'Channel', 'State'], rows: [['09:00', 'Sample Hatch 2020', 'Marketplace', 'ready'], ['11:00', 'Sample Pickup 2018', 'Marketplace', 'ready'], ['14:00', 'Sample SUV 2021', 'Marketplace', 'waiting']], cmdz: 'pp-post-send runz' } } },
term: { titl: 'Terminal', icon: 'square-terminal', info: 'shell: auto', actz: { main: { labl: 'bash', type: 'term' } } },
sche: { titl: 'Schedule', icon: 'calendar-clock', info: '4 jobs', actz: { list: { labl: 'Jobs', type: 'list', cols: ['Job', 'When', 'Last run', 'State'], rows: [['puls-04mi', 'every 4 min', '2 h ago', 'failed'], ['puls-15mi', 'every 15 min', '3 min ago', 'ok'], ['code-sync', 'every 10 min', '6 min ago', 'ok'], ['bkup-nigh', 'daily 02:00', '12 h ago', 'ok']], cmdz: 'tr list' } } },
conf: { titl: 'Settings', icon: 'settings', info: 'this PC only', actz: { main: { labl: 'Look', type: 'conf' } } } };
const GENR = (name) => ({ titl: name, icon: 'layout-grid', info: 'sample app', actz: { main: { labl: 'Status', type: 'list', cols: ['Check', 'Value'], rows: [['Health', 'ok'], ['Last run', '5 min ago'], ['Items', '42']], cmdz: name + ' stat' }, run: { labl: 'Run', type: 'form', fldz: [['text', 'Option', 'optional', false, 'text']], cmdz: name + ' runz', okay: '3 items would change', save: '3 items changed' }, empt: { labl: 'History', type: 'list', cols: ['When', 'What'], rows: [], cmdz: name + ' list' } } });
const SIDE = { sche: ['Schedule', ['puls-04mi', 'puls-15mi', 'code-sync', 'bkup-nigh'], 'sche/list'], favo: ['Favorite', ['pn-part-dire stat', 'hb-apps-stat list', 'zig build test'], 'term/main'], hist: ['History', ['pm-prod-mast stat --nich cars', 'tr list', 'hb-apps-stat runz'], 'term/main'] };
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
