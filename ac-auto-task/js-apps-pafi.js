// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Partners extra fields: the locked key list as typed form boxes
// Flo: key list > one typed box per key > diff against stored meta > meta object
// I/O: partner meta + typed boxes > { key: typed value | null } for pn-part-dire --meta
// ===================================================================
// Mirrors cf-conf-fiel.zig (built-in list). "key:type", default text. A fiel_list in the app config may differ: the app then refuses and says why.
const PAFI = [['Work', 'task_next:list task_done:last pers_note shor_dema long_dema buyi_stag date_next:date'],
['Identity', 'kind lega_name trad_name disp_name alia_list:list sour_name dupe_keyz'],
['Legal', 'lega_form regi_ctry regi_numb taxz_iden vatz_iden leiz_iden duns_iden foun_date:date indu_code size_band webs_urlz'],
['Person', 'firs_name midd_name last_name nick_name birt_date:date gend titl salu role empl_iden lang phot_urlz docu_numb'],
['Address', 'addr_regi:obje addr_bill:obje addr_ship:obje'],
['Contact', 'chat_iden soci_urlz:list pref_chan pers_list:list'],
['Hierarchy', 'pare_iden root_iden repo_iden chil_list:list bran_list:list memb_list:list owne_list:list'],
['Roles', 'role_list:list tier cate ownr_iden'],
['Finance', 'bank_ibaz bank_swif curr payt_term payt_meth taxz_stat cred_limi:real comm_rate:real with_rate:real'],
['Contract', 'agre_iden slaz terr star_date:date stop_date:date rene_date:date pric_list:list sign_list:list'],
['Compliance', 'kycz_stat sanc_stat peps_stat medi_stat taxf_form form_cert insu_cert sanc_date:date insu_date:date rete_date:date bene_list:list lice_list:list risk_scor:real cons_flag:bool'],
['Activity', 'last_cont:date orde_coun:inte tick_coun:inte trai_stat rati:real note tags:list atta_list:list']]
.map(([name, text]) => ({ name, keys: text.split(' ').map((item) => { const [key, typz = 'text'] = item.split(':'); return { key, typz }; }) }));
const PAFI_LABL = { task_next: 'Next tasks', task_done: 'Last task done', pers_note: 'Personal note', shor_dema: 'Short-term demand', long_dema: 'Long-term demand', buyi_stag: 'Deal stage', date_next: 'Next follow-up' };
const PAFI_HINT = { text: 'text', inte: 'whole number', real: 'number', bool: 'yes / no', date: 'YYYY-MM-DD', list: 'items, comma apart', last: 'one item', obje: 'key=value; key=value' };
const pafiKnown = () => new Set(PAFI.flatMap((grup) => grup.keys.map((item) => item.key)));
function pafiShow(typz, val) { if (val === undefined || val === null) return ''; if (typz === 'list' || typz === 'last') return Array.isArray(val) ? val.join(', ') : String(val); if (typz === 'obje') return val && typeof val === 'object' ? Object.entries(val).map(([key, one]) => key + '=' + one).join('; ') : String(val); return String(val); }
// One box: input (or a yes/no select); the stored text is its default, so "changed" = value differs from it.
function pafiBox({ key, typz }, meta) { const dflt = pafiShow(typz, meta[key]); let node;
if (typz === 'bool') node = pavwPick([['', 'not set'], ['true', 'yes'], ['false', 'no']], dflt); else { node = pavwInpt({ placeholder: PAFI_HINT[typz], ...(typz === 'date' ? { type: 'date' } : {}) }); node.value = dflt; }
node.defaultValue = dflt; node.dataset.key = key; node.dataset.typz = typz; node.setAttribute('aria-label', PAFI_LABL[key] || key); return node; }
const pafiRow = (item, meta) => { const node = pafiBox(item, meta); return { node, field: pavwFiel(PAFI_LABL[item.key] ? PAFI_LABL[item.key] + ' · ' + item.key : item.key, node) }; };
// Only changed boxes go out; a cleared box sends null (the app removes the key).
function pafiDiff(boxes) { const meta = {}; for (const node of boxes) { const now = node.value.trim(); if (now === (node.defaultValue || '').trim()) continue; meta[node.dataset.key] = partTyped(node.dataset.typz, now); } return meta; }
// A titled block of boxes; open = shown at once (Work), others fold away.
function pafiGroup(grup, meta, open = false) { const rows = grup.keys.map((item) => pafiRow(item, meta)); const used = grup.keys.filter((item) => meta[item.key] !== undefined).length;
const node = make('details', { class: 'apps-card apps-fgrp', ...(open ? { open: '' } : {}) }, make('summary', { text: grup.name + (used ? ' · ' + used : '') }), make('div', { class: 'apps-fgrd' }, ...rows.map((row) => row.field))); return { node, boxes: rows.map((row) => row.node) }; }
// Keys the app stores that this list does not know (e.g. a custom fiel_list): shown read-only.
function pafiOther(meta) { const known = pafiKnown(); const rest = Object.keys(meta).filter((key) => !known.has(key)); return rest.length ? make('details', { class: 'apps-card apps-fgrp' }, make('summary', { text: 'Other keys · ' + rest.length }), make('pre', { class: 'apps-pre', text: JSON.stringify(Object.fromEntries(rest.map((key) => [key, meta[key]])), null, 2) })) : null; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
