// =====================================================================
// Des: Prints "sha256  path" for every file of a folder or every entry of a stored zip, sorted - the golden lists the e2e test compares builds against
// Flo: argv[2] = folder | file.zip > walk or read the central directory > sha256 per file > sorted lines on stdout
// Cre: 2026-10-26                          - | Mod: 2026-10-26
// Who: zzOWN.com - Own Fast. Work Faster.  - | Ema: zzown.com@gmail.com
// Inp: a folder path or a zip path (stored entries only, as the app writes them)
// Out: stdout lines
// Run: node tests/tree-sums.mjs <folder|file.zip>
// Exe: n/a
// =====================================================================
import fs from "node:fs";
import path from "node:path";
import crypto from "node:crypto";

const target = process.argv[2];
const rows = [];
const sha = (b) => crypto.createHash("sha256").update(b).digest("hex");
if (target.endsWith(".zip")) {
const z = fs.readFileSync(target);
let e = z.length - 22;
while (z.readUInt32LE(e) !== 0x06054b50) e--;
const n = z.readUInt16LE(e + 10);
let p = z.readUInt32LE(e + 16);
for (let i = 0; i < n; i++) {
const size = z.readUInt32LE(p + 24), nl = z.readUInt16LE(p + 28), xl = z.readUInt16LE(p + 30), cl = z.readUInt16LE(p + 32), loc = z.readUInt32LE(p + 42);
const name = z.toString("utf8", p + 46, p + 46 + nl);
const lnl = z.readUInt16LE(loc + 26), lxl = z.readUInt16LE(loc + 28);
const start = loc + 30 + lnl + lxl;
rows.push(sha(z.subarray(start, start + size)) + "  " + name);
p += 46 + nl + xl + cl;
}
} else {
const walk = (d, rel) => {
for (const f of fs.readdirSync(d, { withFileTypes: true })) {
const r = rel ? rel + "/" + f.name : f.name;
if (f.isDirectory()) walk(path.join(d, f.name), r);
else rows.push(sha(fs.readFileSync(path.join(d, f.name))) + "  " + r);
}
};
walk(target, "");
}
rows.sort((x, y) => (x.slice(66) < y.slice(66) ? -1 : x.slice(66) > y.slice(66) ? 1 : 0));
process.stdout.write(rows.join("\n") + "\n");
// ========================___THIS_IS_THE_END___========================
// ===============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___===============
