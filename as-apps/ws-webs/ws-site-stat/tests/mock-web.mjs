// =====================================================================
// Des: One loopback server for the end-to-end tests - a fake OpenAI-style translator, the pages a smoke test asks for, and an old host that answers each path first with a 301 then with 200
// Flo: listen 127.0.0.1:<port> (0 = system pick, printed on stdout) > POST /v1/chat/completions: echo the document "translated" (title and text marked), or broken when MOCK_BAD=1 > GET /: 200 > GET /posts/*: 200 > GET /moved/*: 301 then 200 > else 404
// Cre: 2026-10-26                          - | Mod: 2026-10-26
// Who: zzOWN.com - Own Fast. Work Faster.  - | Ema: zzown.com@gmail.com
// Inp: argv[2] port, env MOCK_BAD, MOCK_NEW (origin the 301s point at), MOCK_LOG (request log file)
// Out: HTTP answers; "port N" on stdout once listening
// Run: node tests/mock-web.mjs 0
// Exe: n/a
// =====================================================================
import http from "node:http";
import fs from "node:fs";

const bad = process.env.MOCK_BAD === "1";
const newOrigin = process.env.MOCK_NEW || "https://b.example.com";
const lose = process.env.MOCK_LOSE || "";
const logFile = process.env.MOCK_LOG || "";
const seen = new Map();

function translate(doc) {
const r = translate1(doc);
return lose ? r.replace(new RegExp("\\b" + lose + "\\b", "gi"), "XX") : r;
}

function translate1(doc) {
const m = /BEGIN-DOCUMENT\n([\s\S]*)\nEND-DOCUMENT/.exec(doc);
const body = m ? m[1] : doc;
if (body.trim().startsWith("{")) {
const o = JSON.parse(body);
for (const k of Object.keys(o)) o[k] = "[vi] " + o[k];
if (bad) delete o[Object.keys(o)[0]];
return JSON.stringify(o);
}
if (body.includes("<html")) {
let h = body.replace(/<html lang="[a-z-]+"/, '<html lang="vi"').replace(/<h1>/, "<h1>[vi] ");
if (bad) h = h.replace(/<img[^>]*>/, "");
return h;
}
let t = body.replace(/^title: (.*)$/m, "title: [vi] $1");
if (bad) t = t.replace(/^## .*$/gm, "");
return "```markdown\n" + t + "\n```";
}

const server = http.createServer((req, res) => {
let data = "";
req.on("data", (c) => (data += c));
req.on("end", () => {
if (logFile) fs.appendFileSync(logFile, req.method + " " + req.url + "\n");
const url = new URL(req.url, "http://x");
if (req.method === "POST" && url.pathname === "/v1/chat/completions") {
const j = JSON.parse(data);
const user = j.messages.find((m) => m.role === "user").content;
res.writeHead(200, { "content-type": "application/json" });
res.end(JSON.stringify({ choices: [{ message: { role: "assistant", content: translate(user) } }] }));
return;
}
if (url.pathname.startsWith("/moved/")) {
const n = (seen.get(url.pathname) || 0) + 1;
seen.set(url.pathname, n);
if (n % 2 === 1) {
res.writeHead(301, { location: newOrigin + url.pathname.slice("/moved".length) + url.search });
res.end();
} else {
res.writeHead(200);
res.end("new page");
}
return;
}
if (url.pathname === "/" || url.pathname.startsWith("/posts/")) {
res.writeHead(200, { "content-type": "text/html" });
res.end("<p>ok</p>");
return;
}
res.writeHead(404);
res.end("not found");
});
});
server.listen(Number(process.argv[2] || 0), "127.0.0.1", () => console.log("port " + server.address().port));
// ========================___THIS_IS_THE_END___========================
// ===============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___===============
