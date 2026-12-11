// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: The left bar: one job per icon, across all apps
// Flo: list icons > add the screens they open (made-up rows)
// I/O: none (static) > RAIL, extra SCRN entries
// ===================================================================
// key = data-side of the icon in ht-apps-main.html, scrn = the screen it opens
const RAIL = Object.fromEntries([['inbox'], ['queue'], ['favo', 'term'], ['sche'], ['actv'], ['hlth'], ['logz'], ['data'], ['file'], ['ship'], ['sync'], ['bkup'], ['secr'], ['rept']].map(([key, scrn = key]) => [key, { scrn }]));
const sample = (titl, icoz, cmdz, cols, rows) => ({ titl, icon: icoz, info: 'sample data', actz: { main: { labl: titl, type: 'list', cols, rows, cmdz } } });
Object.assign(SCRN.queue, { titl: 'Approve', icon: 'square-check' });
Object.assign(SCRN, {
inbox: sample('Inbox', 'inbox', 'ax-aler-dedu list', ['From', 'What', 'Since'], [['alert', 'puls-04mi failed', '2 h'], ['chat', '3 replies waiting', '40 min'], ['review', '1 new review', '1 d']]),
actv: sample('Activity', 'loader', 'tr list', ['What', 'State', 'Since'], [['price check', 'running', '1 min'], ['2 messages', 'pending', '5 min']]),
hlth: sample('Health', 'heart-pulse', 'hb-apps-stat list', ['App', 'State', 'Since'], [['scheduler', 'ok', '3 d'], ['post sender', 'ok', '1 d'], ['backup', 'failed', '2 h']]),
logz: sample('Logs', 'scroll-text', 'sn-send-ledg list', ['Time', 'What', 'Result'], [['09:12', 'partner add preview', 'ok'], ['08:40', 'approve car', 'ok'], ['07:54', 'bundle run', 'failed']]),
data: sample('Data', 'database', 'pm-prod-mast stat', ['Set', 'Records'], [['partners', '3'], ['products', '3'], ['messages', '1200']]),
file: sample('Files', 'folder-tree', 'dir', ['Folder', 'Holds'], [['repo', 'code and docs'], ['data root', 'app data'], ['trash', 'moved files']]),
ship: sample('Ship', 'rocket', 'zig build dist', ['What', 'State', 'When'], [['site', 'ok', '1 d'], ['apps build', 'ok', '3 d']]),
sync: sample('Sync', 'git-branch', 'wo-work-mode drift', ['Part', 'State'], [['code', 'ok'], ['docs', 'ok'], ['drive', 'pending']]),
bkup: sample('Backup', 'archive', 'db-data-back stat', ['Backup', 'State', 'When'], [['databases', 'ok', '12 h'], ['restore drill', 'pending', '9 d']]),
secr: sample('Secrets', 'key-round', 'wo-work-mode secrets', ['Account', 'State'], [['hosting', 'ok'], ['mail', 'ok'], ['storage', 'pending']]),
rept: sample('Reports', 'chart-column', 'wr-repo-week list', ['Report', 'Value'], [['posts this week', '12'], ['sends this week', '84'], ['vendor cost', '0']]) });
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
