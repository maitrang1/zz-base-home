//=====================================================================
// Des: Generate the social/OG share image (1200x630) from brand colors.
//      Draws "zzOWN" + tagline on the dark zzOwn background via SVG -> PNG (sharp).
// Out: source/assets/img/logo---zzown-com---own-fast-work-faster.png  (build copies it to deploy/)
// Run: node ~/zz-base-home/as-apps/ws-webs/aa-zown-dcom/funcs/07-make-default-og-image.js
//      Re-run any time branding changes. Then: node build.js
//=====================================================================

'use strict';

const path  = require('path');
const fse   = require('fs-extra');
const sharp = require('sharp');

const OUT = path.join(__dirname, '..', 'source', 'assets', 'img', 'logo---zzown-com---own-fast-work-faster.png');

// brand colors (match 0core.css)
const BG   = '#161616';
const TEXT = '#cccccc';
const ACCE = '#45b39d';
const TEX3 = '#666666';
const FONT = "Verdana, Geneva, sans-serif";

// 1200x630 is the universal OG/Twitter card size.
const svg = `
<svg width="1200" height="630" viewBox="0 0 1200 630" xmlns="http://www.w3.org/2000/svg">
  <rect width="1200" height="630" fill="${BG}"/>
  <g font-family="${FONT}" font-weight="700" text-anchor="middle">
    <text x="600" y="320" font-size="280" letter-spacing="-50px">
      <tspan fill="${TEXT}">zz</tspan><tspan dx="-50" fill="${ACCE}">OWN</tspan>
    </text>
    <text x="600" y="490" font-size="80" letter-spacing="5" fill="${TEX3}">Own Fast. Work Faster.</text>
  </g>
</svg>`;

sharp(Buffer.from(svg))
  .png()
  .toFile(OUT)
  .then(() => {
    fse.ensureDirSync(path.dirname(OUT));
    console.log(`  og image written -> ${path.relative(path.join(__dirname, '..'), OUT)}  (1200x630)`);
    console.log('  next: aa-zown-dcom build --live  (copies it to deploy/)');
  })
  .catch(err => { console.error('  failed:', err.message); process.exit(1); });
