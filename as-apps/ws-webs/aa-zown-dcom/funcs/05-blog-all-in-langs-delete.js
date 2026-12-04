//=====================================================================
// Des: Delete a blog post everywhere — source .md, all 40 translations, all
//      deploy folders (every lang), and its entry in config.json blogs_order.
// Inp: slug (folder/file name, no .md)
// Run: node ~/zz-base-home/as-apps/ws-webs/aa-zown-dcom/funcs/05-blog-all-in-langs-delete.js <slug>   (old: `aa-zown-dcom post rm --slug <slug>` moves instead of deleting)
// Out: removes files, edits config, prints next step. Then run: node build.js
//=====================================================================

'use strict';

const fs   = require('fs');
const path = require('path');
const fse  = require('fs-extra');
const { execSync } = require('child_process');

// --- resolve paths ---------------------------------------------------
const ROOT      = path.join(__dirname, '..');           // the app folder
const SRC_BLOG  = path.join(ROOT, 'source', 'blogs');
const SRC_I18N  = path.join(ROOT, 'source', 'blogs-i18n');
const DEPLOY    = path.join(ROOT, 'deploy');
const CONFIG    = path.join(ROOT, 'config.json');

// --- arg -------------------------------------------------------------
const slug = (process.argv[2] || '').trim();
if (!slug) {
  console.error('  ERROR: no slug given.\n  Use: node 05-blog-all-in-langs-delete.js <slug>');
  process.exit(1);
}

let src = 0, dep = 0, cfgDone = false;

// helper: remove a path if it exists, count by bucket
function rm(p, bucket) {
  if (fs.existsSync(p)) { fse.removeSync(p); if (bucket === 'src') src++; else dep++; }
}

// 1. source markdown
rm(path.join(SRC_BLOG, `${slug}.md`), 'src');

// 2. every translation: source/blogs-i18n/<lang>/<slug>.md
if (fs.existsSync(SRC_I18N)) {
  for (const lang of fs.readdirSync(SRC_I18N)) {
    rm(path.join(SRC_I18N, lang, `${slug}.md`), 'src');
  }
}

// 3. deploy folders: EN root deploy/blogs/<slug>/ + every lang deploy/<lang>/blogs/<slug>/
rm(path.join(DEPLOY, 'blogs', slug), 'dep');
if (fs.existsSync(DEPLOY)) {
  for (const entry of fs.readdirSync(DEPLOY, { withFileTypes: true })) {
    if (entry.isDirectory()) {
      rm(path.join(DEPLOY, entry.name, 'blogs', slug), 'dep');
    }
  }
}

// 4. config.json blogs_order — remove the slug line WITHOUT reformatting the file.
//    (config.json is hand-formatted; a JSON.parse→stringify would wipe spacing/comments.)
let cfg = fs.readFileSync(CONFIG, 'utf8');
const before = cfg;
const re = new RegExp(`\\n?\\s*"${slug.replace(/[.*+?^${}()|[\\]\\\\]/g, '\\$&')}"\\s*,?`, 'g');
cfg = cfg.replace(re, '').replace(/,(\s*\])/g, '$1');
if (cfg !== before) { fs.writeFileSync(CONFIG, cfg, 'utf8'); cfgDone = true; }

// --- final result only ----------------------------------------------
const total = src + dep;
if (!total && !cfgDone) {
  console.log(`  nothing found for "${slug}" — check the slug`);
} else {
  // rebuild so the blogs list drops the deleted post (silent)
  execSync(`node "${path.join(ROOT, 'build', 'build.js')}"`, { stdio: 'ignore' });
  console.log(`  deleted "${slug}": ${src} source + ${dep} deploy${cfgDone ? ' + config blogs_order' : ''} (${total} files) — rebuilt`);
}
