// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: CLI entry: parse command, check flags, run, exit code
// Flo: no args > usage exit 2 ; help/-h > usage exit 0 ; -V > version ; flags check > dispatch > --json envelope > exit code
// I/O: CLI args - <subcommand> [flags] > stdout result, stderr errors, exit 0 ok | 1 failed | 2 usage or config | 3 blocked | 4 needs you | 5 partial
// Run: zig build && zig-out/bin/ww-site-stat status
// ===================================================================
const std = @import("std");
const out = @import("io-outp-text.zig");
const ap = @import("ct-ctrl-args.zig");
const fl = @import("ct-flag-list.zig");
const build_options = @import("build_options");
const cmd_status = @import("cm-comm-stat.zig");
const cmd_site = @import("cm-comm-site.zig");
const cmd_build = @import("cm-comm-buil.zig");
const serve_run = @import("sv-serv-runz.zig");
const trn_run = @import("tr-tran-runz.zig");
const dom_run = @import("ru-doma-runz.zig");
const site_zip = @import("ru-site-zipz.zig");
const moved_check = @import("ru-move-chek.zig");
const dep_run = @import("ru-depl-runz.zig");
const USAGE =
\\ww-site-stat <command> [flags]
\\  status                          read-only: config, account root, every site (on/off, counts, built, limits, stub expiry)
\\  list                            sites with state, file counts, keep_until warnings
\\  new <domain> [--starter blank | --from <site> [--no-posts]]   new site (off until `on`); --from copies config + source, never deploy or secrets
\\  on <site> | off <site>          switch a site on or off (off = build and deploy skip it)
\\  build [--site <id>|all] [--jobs N] [--stage] [--core] [--dry-run]   build sites into deploy/ (only changed files written, old ones to the trash)
\\  check [--site <id>|all] [--stage]   build in memory only: configs, tokens, broken links, hreflang, redirects, limits (exit 3 = problems)
\\  serve --site <id> [--stage] [--port N] [--max N]   preview a built site on http://127.0.0.1 (port 0 = system pick)
\\  translate [--site <id>|all] [--lang x] [--only strings|posts|pages] [--slug x] [--live]   fill missing or outdated translations (dry-run unless --live)
\\  domain check|dns-plan|add-alias|move <site> [--to host] [--undo] [--live]   move a site to a new domain with a 1-year redirect stub (move is a dry-run unless --live)
\\  export <site> [--target x] [--out file.zip]   one zip for any host: deploy + host files + config + source + URL list + MIGRATE.md (no secrets)
\\  import <file.zip> [--to new.domain] [--dry-run]   restore an export as a new site (switched off)
\\  check-moved <site> [--to base-url] [--max N]   read-only: every old URL = one 301 hop to the new URL, query kept, then 200 (exit 3 = problems)
\\  deploy [--site <id>|all] [--stage] [--live [--prod]] [--yes] [--secrets path]   upload to Cloudflare Pages/Workers with wrangler (no flag = plan; --live = preview; --live --prod = production)
\\  setup <site> [--live]           create the Pages project and print the custom-domain steps
\\flags for every command: --config <file> --account-root <dir> --json -q --no-input -h --version
\\local writes (new, on, off, build, import) take --dry-run; network writes (translate, deploy, setup, domain move) are a dry-run unless --live
\\exit: 0 ok | 1 failed | 2 usage or config | 3 blocked by a guard | 4 needs you (token, key) | 5 partial (some sites failed)
;
pub fn main(init: std.process.Init) void {
const a = init.arena.allocator();
var it = init.minimal.args.iterateAllocator(a) catch std.process.exit(2);
_ = it.next();
var words: std.ArrayListUnmanaged([]const u8) = .empty;
while (it.next()) |w| words.append(a, w) catch std.process.exit(2);
if (words.items.len == 0) {
out.err(init.io, "{s}", .{USAGE});
std.process.exit(2);
}
const first = words.items[0];
if (std.mem.eql(u8, first, "help") or sw(words.items, "-h") or sw(words.items, "--help")) {
out.say(init.io, "{s}", .{USAGE});
std.process.exit(0);
}
if (std.mem.eql(u8, first, "--version") or std.mem.eql(u8, first, "-V")) {
if (sw(words.items, "--json")) {
out.json(init.io, .{ .app = "ww-site-stat", .version = build_options.version, .schema = 1 });
} else out.say(init.io, "ww-site-stat {s}", .{build_options.version});
std.process.exit(0);
}
const rest = words.items[1..];
var rid: [3]u8 = undefined;
init.io.random(&rid);
out.run_id = a.dupe(u8, &std.fmt.bytesToHex(rid, .lower)) catch "000000";
out.quiet = sw(rest, "-q") or sw(rest, "--quiet");
if (sw(rest, "--json")) out.json_mode = .wrap;
const code = dispatch(init, first, rest);
out.finish(init.io, first, code, isDry(first, rest));
std.process.exit(code);
}
fn isDry(sub: []const u8, rest: []const []const u8) bool {
if (sw(rest, "--dry-run")) return true;
const net = [_][]const u8{ "translate", "deploy", "setup" };
var is_net = false;
for (net) |n| if (std.mem.eql(u8, n, sub)) {
is_net = true;
};
if (std.mem.eql(u8, sub, "domain")) is_net = std.mem.eql(u8, ap.countPos(rest, &fl.VALUES, 0) orelse "", "move");
return is_net and !sw(rest, "--live");
}
fn maxPos(sub: []const u8) usize {
const one = [_][]const u8{ "new", "on", "off", "export", "import", "check-moved", "setup" };
for (one) |c| if (std.mem.eql(u8, c, sub)) return 1;
if (std.mem.eql(u8, sub, "domain")) return 2;
return 0;
}
fn sw(words: []const []const u8, flag: []const u8) bool {
return ap.hasSwitch(words, &fl.VALUES, flag);
}
fn dispatch(init: std.process.Init, sub: []const u8, rest: []const []const u8) u8 {
if (ap.firstUnknown(rest, &fl.SWITCHES, &fl.VALUES)) |bad_flag| return out.fail(init.io, 2, "usage", "unknown flag {s} (see: ww-site-stat help)", .{bad_flag});
if (ap.firstDash(rest, &fl.VALUES)) |bad_flag| return out.fail(init.io, 2, "usage", "unknown flag {s} (flags start with --, see: ww-site-stat help)", .{bad_flag});
if (sw(rest, "--dry-run") and sw(rest, "--live")) return out.fail(init.io, 2, "usage", "--dry-run and --live contradict each other: pick one", .{});
if (sw(rest, "--stage") and sw(rest, "--prod")) return out.fail(init.io, 2, "usage", "--stage and --prod contradict each other: a stage build never goes to production", .{});
if (ap.countPos(rest, &fl.VALUES, maxPos(sub))) |extra| return out.fail(init.io, 2, "usage", "{s} does not take '{s}' (sites go in --site <id>, see: ww-site-stat help)", .{ sub, extra });
if (std.mem.eql(u8, sub, "status")) return cmd_status.run(init, rest);
if (std.mem.eql(u8, sub, "list")) return cmd_site.list(init, rest);
if (std.mem.eql(u8, sub, "new")) return cmd_site.newCmd(init, rest);
if (std.mem.eql(u8, sub, "on")) return cmd_site.onOff(init, rest, true);
if (std.mem.eql(u8, sub, "off")) return cmd_site.onOff(init, rest, false);
if (std.mem.eql(u8, sub, "build")) return cmd_build.run(init, rest);
if (std.mem.eql(u8, sub, "check")) return cmd_build.checkCmd(init, rest);
if (std.mem.eql(u8, sub, "serve")) return serve_run.run(init, rest);
if (std.mem.eql(u8, sub, "translate")) return trn_run.run(init, rest);
if (std.mem.eql(u8, sub, "domain")) return dom_run.run(init, rest);
if (std.mem.eql(u8, sub, "export")) return site_zip.exportCmd(init, rest);
if (std.mem.eql(u8, sub, "import")) return site_zip.importCmd(init, rest);
if (std.mem.eql(u8, sub, "check-moved")) return moved_check.run(init, rest);
if (std.mem.eql(u8, sub, "deploy")) return dep_run.deployCmd(init, rest);
if (std.mem.eql(u8, sub, "setup")) return dep_run.setupCmd(init, rest);
return out.fail(init.io, 2, "usage", "unknown command '{s}'\n{s}", .{ sub, USAGE });
}
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
