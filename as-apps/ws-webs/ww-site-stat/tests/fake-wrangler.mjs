// =====================================================================
// Des: Stand-in for wrangler in tests - checks the token came in the environment and never on the command line, records each call, prints what wrangler prints
// Flo: argv + env > token in env, not in argv ? go on : exit 9 > log line to FAKE_WRANGLER_LOG > mode (ok | fail | slow) > deploy / project create / versions upload answers
// Cre: 2026-10-26                          - | Mod: 2026-10-26
// Who: zzOWN.com - Own Fast. Work Faster.  - | Ema: zzown.com@gmail.com
// Inp: wrangler-like argv, CLOUDFLARE_API_TOKEN, FAKE_WRANGLER_LOG, FAKE_WRANGLER_MODE
// Out: stdout like wrangler, exit 0 | 1 | 9
// Run: not run directly - called through tests/fake-wrangler.sh by tests/e2e.sh
// Exe: n/a
// =====================================================================
import fs from "node:fs";
import path from "node:path";

const args = process.argv.slice(2);
const token = process.env.CLOUDFLARE_API_TOKEN || "";
const log = process.env.FAKE_WRANGLER_LOG || "";
const mode = process.env.FAKE_WRANGLER_MODE || "ok";
if (!token || args.some((a) => a.includes(token))) {
console.error("fake-wrangler: token missing from env or present on argv");
process.exit(9);
}
if (log) fs.appendFileSync(log, JSON.stringify({ args, token_set: true, account: process.env.CLOUDFLARE_ACCOUNT_ID || "" }) + "\n");
if (mode === "fail") {
console.error("Authentication error [code: 10000]");
process.exit(1);
}
if (mode === "slow") await new Promise((r) => setTimeout(r, 15000));
const at = (flag) => { const i = args.indexOf(flag); return i >= 0 ? args[i + 1] : ""; };
if (args[0] === "pages" && args[1] === "deploy") {
const dir = args[2];
if (!fs.existsSync(path.join(dir, "index.html"))) {
console.error("no index.html in " + dir);
process.exit(1);
}
const n = fs.readdirSync(dir, { recursive: true }).length;
console.log(`Uploading... (${n}/${n})`);
console.log(`Deployment complete! Take a peek over at https://abc123.${at("--project-name")}.pages.dev`);
process.exit(0);
}
if (args[0] === "pages" && args[1] === "project" && args[2] === "create") {
console.log(`Successfully created the '${args[3]}' project.`);
process.exit(0);
}
if (args[0] === "deploy" || (args[0] === "versions" && args[1] === "upload")) {
console.log("Uploaded worker (1.0 sec)\nhttps://site.example.workers.dev");
process.exit(0);
}
console.error("fake-wrangler: unknown call " + args.join(" "));
process.exit(2);
// ========================___THIS_IS_THE_END___========================
// ===============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___===============
