// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Unit tests for ru-depl-runz.zig
// Flo: alias every decl of the source > run its tests
// I/O: ru-depl-runz.zig (read only) > pass or fail
// ===================================================================
const std = @import("std");
const zsrc = @import("ru-depl-runz.zig");
const ctxm = zsrc.ctxm;
const out = zsrc.out;
const sc = zsrc.sc;
const sr = zsrc.sr;
const jl = zsrc.jl;
const fa = zsrc.fa;
const ds = zsrc.ds;
const er = zsrc.er;
const br = zsrc.br;
const sm = zsrc.sm;
const cb = zsrc.cb;
const smk = zsrc.smk;
const CF = zsrc.CF;
const fromFile = zsrc.fromFile;
const secret = zsrc.secret;
const urlIn = zsrc.urlIn;
const Ledger = zsrc.Ledger;
const ledgerGet = zsrc.ledgerGet;
const ledgerSet = zsrc.ledgerSet;
const childEnv = zsrc.childEnv;
const Outcome = zsrc.Outcome;
const internal = zsrc.internal;
const deployOne = zsrc.deployOne;
const deployCmd = zsrc.deployCmd;
const setupCmd = zsrc.setupCmd;
test "secrets file lines, deployment URL in wrangler output" {
var ar = std.heap.ArenaAllocator.init(std.testing.allocator);
defer ar.deinit();
const a = ar.allocator();
try std.testing.expectEqualStrings("abc", fromFile(a, "# token\nOTHER=1\nCLOUDFLARE_API_TOKEN = \"abc\"\n", "CLOUDFLARE_API_TOKEN").?);
try std.testing.expect(fromFile(a, "X=1", "Y") == null);
try std.testing.expectEqualStrings("https://1a2b.shop.pages.dev", urlIn("Uploading... (3/3)\nDeployment complete! Take a peek over at https://1a2b.shop.pages.dev.\n"));
try std.testing.expectEqualStrings("https://dash.cloudflare.com/x", urlIn("see https://dash.cloudflare.com/x"));
}
test "secrets dir: ~ expands to home, a plain path stays, no home = null" {
var ar = std.heap.ArenaAllocator.init(std.testing.allocator);
defer ar.deinit();
const a = ar.allocator();
const sep = std.fs.path.sep_str;
try std.testing.expectEqualStrings("/h" ++ sep ++ ".zz-base-home-secr/as-apps/ws-webs/ws-site-stat", zsrc.secrDir(a, "~/.zz-base-home-secr/as-apps/ws-webs/ws-site-stat", "/h").?);
try std.testing.expectEqualStrings("/h", zsrc.secrDir(a, "~", "/h").?);
try std.testing.expectEqualStrings("/tmp/secr", zsrc.secrDir(a, "/tmp/secr", null).?);
try std.testing.expect(zsrc.secrDir(a, "~/x", null) == null);
try std.testing.expect(zsrc.secrDir(a, "~/x", "") == null);
}
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
