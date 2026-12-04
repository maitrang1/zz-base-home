// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Command-line parsing for gc-zalo-grou-mana
// Flo: walk argv > flags with values > switches > first word = command > typed BadUsage on anything unknown
// I/O: argv strings (caller) > Args struct (slices into argv)
// ===================================================================
const std = @import("std"); const logz = @import("lo-logz-line.zig");
pub const Args = struct { cmdz: []const u8 = "", json: bool = false, live: bool = false, dryz: bool = false, helz: bool = false, conf: []const u8 = "", gidz: ?[]const u8 = null, name: ?[]const u8 = null, audi: ?[]const u8 = null, acct: ?[]const u8 = null, rule: ?[]const u8 = null, stat: ?[]const u8 = null, whoz: ?[]const u8 = null, want: ?[]const u8 = null, have: ?[]const u8 = null, pidz: ?[]const u8 = null, text: ?[]const u8 = null, when: ?i64 = null, kind: ?[]const u8 = null, file: ?[]const u8 = null, atzz: ?i64 = null, afte: i64 = 0, limz: ?u32 = null, days: ?u32 = null };
fn badz(what: []const u8, toke: []const u8) error{BadUsage} { logz.logz("args", .erro, what, toke, "run: gc-zalo-grou-mana help"); return error.BadUsage; }
fn takz(argv: []const []const u8, indx: *usize) ![]const u8 { const nowz = argv[indx.*]; indx.* += 1; if (indx.* >= argv.len) return badz("missing value after", nowz); return argv[indx.*]; }
fn wholNum(comptime Typz: type, text: []const u8, flag: []const u8) !Typz { return std.fmt.parseInt(Typz, text, 10) catch return badz("not a whole number for", flag); }
fn mill(text: []const u8, flag: []const u8) !i64 { const valu = try wholNum(i64, text, flag); if (valu < 0) return badz("negative time for", flag); return valu; }
fn isFl(item: []const u8, name: []const u8) bool { return std.mem.eql(u8, item, name); }
pub fn argsRead(argv: []const []const u8) !Args { var args: Args = .{}; var indx: usize = 0; while (indx < argv.len) : (indx += 1) { const item = argv[indx];
if (isFl(item, "--json")) { args.json = true; continue; } if (isFl(item, "--live")) { args.live = true; continue; } if (isFl(item, "--dry-run")) { args.dryz = true; continue; } if (isFl(item, "--help") or isFl(item, "-h")) { args.helz = true; continue; }
if (isFl(item, "--conf")) { args.conf = try takz(argv, &indx); continue; } if (isFl(item, "--gid")) { args.gidz = try takz(argv, &indx); continue; } if (isFl(item, "--name")) { args.name = try takz(argv, &indx); continue; } if (isFl(item, "--audi")) { args.audi = try takz(argv, &indx); continue; } if (isFl(item, "--acct")) { args.acct = try takz(argv, &indx); continue; } if (isFl(item, "--rule")) { args.rule = try takz(argv, &indx); continue; } if (isFl(item, "--stat")) { args.stat = try takz(argv, &indx); continue; }
if (isFl(item, "--who")) { args.whoz = try takz(argv, &indx); continue; } if (isFl(item, "--want")) { args.want = try takz(argv, &indx); continue; } if (isFl(item, "--have")) { args.have = try takz(argv, &indx); continue; } if (isFl(item, "--pid")) { args.pidz = try takz(argv, &indx); continue; } if (isFl(item, "--text")) { args.text = try takz(argv, &indx); continue; } if (isFl(item, "--kind")) { args.kind = try takz(argv, &indx); continue; } if (isFl(item, "--file")) { args.file = try takz(argv, &indx); continue; }
if (isFl(item, "--when")) { args.when = try mill(try takz(argv, &indx), item); continue; } if (isFl(item, "--at")) { args.atzz = try mill(try takz(argv, &indx), item); continue; } if (isFl(item, "--after")) { args.afte = try wholNum(i64, try takz(argv, &indx), item); continue; } if (isFl(item, "--limit")) { args.limz = try wholNum(u32, try takz(argv, &indx), item); continue; } if (isFl(item, "--days")) { args.days = try wholNum(u32, try takz(argv, &indx), item); continue; }
if (item.len > 0 and item[0] == '-') return badz("unknown flag", item); if (args.cmdz.len == 0) { args.cmdz = item; } else return badz("unexpected word", item); }
if (args.dryz and args.live) return badz("--dry-run and --live cannot be used", "together"); return args; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
