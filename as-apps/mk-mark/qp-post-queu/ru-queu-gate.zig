// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: The three gates on one queue item: lw-clai-chec (banned claims), ai-labe-stam (bot + AI label, gives the final post text), ap-queu-gate (ask a person; read the answer); each tool's JSON read back
// Flo: claim check (title + caption + script) > label stamp (title + caption) > ask with a stable key > later: show > st; a tool that will not run or answers oddly = fail (item stays new), a refusal = bloc with the reason
// I/O: Gate (tools, timeouts, folder, live) + texts (caller) > Res; the tools write their own audit rows only with --live
// ===================================================================
const std = @import("std"); const cfgz = @import("cf-conf-load.zig"); const call = @import("ru-tool-call.zig");
const CF = .{ .from = "qp-post-queu", .whyz = 120 };
pub const Gate = struct { allo: std.mem.Allocator, iozz: std.Io, tool: cfgz.Tool, secs: u32, cwd: []const u8, live: bool, run: call.ToolFn = call.run };
pub const Res = union(enum) { okay: []const u8, bloc: []const u8, fail: []const u8 };
fn jsonOf(allo: std.mem.Allocator, text: []const u8) ?std.json.ObjectMap { const trim = std.mem.trim(u8, text, " \r\n\t"); const valu = std.json.parseFromSliceLeaky(std.json.Value, allo, trim, .{}) catch return null; if (valu != .object) return null; return valu.object; }
fn strOf(objz: std.json.ObjectMap, keyz: []const u8) []const u8 { const valu = objz.get(keyz) orelse return ""; return if (valu == .string) valu.string else ""; }
fn clip(text: []const u8) []const u8 { return text[0..@min(text.len, CF.whyz)]; }
fn exec(g: Gate, argv: []const []const u8, stdn: []const u8) ?call.Outp { return g.run(g.allo, g.iozz, argv, stdn, g.secs, g.cwd) catch null; }
fn args(g: Gate, base: []const []const u8) ![]const []const u8 { var outp: std.ArrayList([]const u8) = .empty; try outp.appendSlice(g.allo, base); try outp.append(g.allo, "--json"); if (g.live) try outp.append(g.allo, "--live"); return outp.items; }
// the text the claim check reads: everything that may go public
pub fn chekText(allo: std.mem.Allocator, titl: []const u8, capt: []const u8, scri: []const u8) ![]const u8 { return if (scri.len > 0) std.fmt.allocPrint(allo, "{s}\n{s}\n{s}", .{ titl, capt, scri }) else std.fmt.allocPrint(allo, "{s}\n{s}", .{ titl, capt }); }
// exit 0 = clean; 3 = flagged: the words found; anything else = the tool failed
pub fn claimRead(allo: std.mem.Allocator, outp: call.Outp) !Res { if (outp.code == 0) return .{ .okay = "" }; if (outp.code != 3) return .{ .fail = try std.fmt.allocPrint(allo, "lw-clai-chec exit {d}", .{outp.code}) }; const objz = jsonOf(allo, outp.text) orelse return .{ .bloc = "claim: flagged" }; var word: std.ArrayList(u8) = .empty; try word.appendSlice(allo, "claim:"); if (objz.get("hitz")) |hitz| { if (hitz == .array) { for (hitz.array.items) |one| { if (one != .object) continue; try word.append(allo, ' '); try word.appendSlice(allo, strOf(one.object, "word")); } } } return .{ .bloc = clip(word.items) }; }
pub fn claim(g: Gate, text: []const u8) !Res { const outp = exec(g, try args(g, &.{ g.tool.lwcc, "chek", "--file", "-" }), text) orelse return .{ .fail = "lw-clai-chec did not run" }; return claimRead(g.allo, outp); }
// exit 0 = the stamped text; 4 = refused (limit, channel): its code; else failed
pub fn stampRead(allo: std.mem.Allocator, outp: call.Outp) !Res { const objz = jsonOf(allo, outp.text); if (outp.code == 0) { const text = if (objz) |obj| strOf(obj, "text") else ""; if (text.len == 0) return .{ .fail = "ai-labe-stam gave no text" }; return .{ .okay = try allo.dupe(u8, text) }; } if (outp.code == 4) return .{ .bloc = clip(try std.fmt.allocPrint(allo, "label: {s}", .{if (objz) |obj| strOf(obj, "code") else "refused"})) }; return .{ .fail = try std.fmt.allocPrint(allo, "ai-labe-stam exit {d}", .{outp.code}) }; }
pub fn stamp(g: Gate, chan: cfgz.Chan, aizz: bool, text: []const u8) !Res { var base: std.ArrayList([]const u8) = .empty; try base.appendSlice(g.allo, &.{ g.tool.labe, "stam", "--chan", chan.labl_chan, "--kind", chan.labl_kind, "--file", "-" }); if (aizz) try base.append(g.allo, "--ai"); const outp = exec(g, try args(g, base.items), text) orelse return .{ .fail = "ai-labe-stam did not run" }; return stampRead(g.allo, outp); }
// a stable key per product, channel and version: a repeat ask with the same bytes is "same", never a second ask
// the text hash keeps a re-ask with a new text (label wording, mark new) from clashing with an older open ask
pub fn keyOf(allo: std.mem.Allocator, publ: []const u8, chan: []const u8, vers: i64, text: []const u8) ![]const u8 { const lowr = try std.ascii.allocLowerString(allo, publ); var hash: [32]u8 = undefined; std.crypto.hash.sha2.Sha256.hash(text, &hash, .{}); return std.fmt.allocPrint(allo, "qp-{s}-{s}-v{d}-{x}", .{ lowr, chan, vers, hash[0..4] }); }
// exit 0 = the ask id (empty in a dry-run); 4 = refused: its code; else failed
pub fn askRead(allo: std.mem.Allocator, outp: call.Outp) !Res { const objz = jsonOf(allo, outp.text); if (outp.code == 0) return .{ .okay = if (objz) |obj| try allo.dupe(u8, strOf(obj, "id")) else "" }; if (outp.code == 4) return .{ .bloc = clip(try std.fmt.allocPrint(allo, "ask: {s}", .{if (objz) |obj| strOf(obj, "code") else "refused"})) }; return .{ .fail = try std.fmt.allocPrint(allo, "ap-queu-gate exit {d}", .{outp.code}) }; }
pub fn ask(g: Gate, kind: []const u8, keyz: []const u8, fina: []const u8) !Res { const outp = exec(g, try args(g, &.{ g.tool.apqg, "ask", "--kind", kind, "--from", CF.from, "--key", keyz, "--file", "-" }), fina) orelse return .{ .fail = "ap-queu-gate did not run" }; return askRead(g.allo, outp); }
// read-only: the ask's status word (pending yes no expired used); never --live
pub fn answer(g: Gate, iden: []const u8) ![]const u8 { const outp = g.run(g.allo, g.iozz, &.{ g.tool.apqg, "show", "--id", iden, "--json" }, "", g.secs, g.cwd) catch return ""; if (outp.code != 0) return ""; const objz = jsonOf(g.allo, outp.text) orelse return ""; return g.allo.dupe(u8, strOf(objz, "st")); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
