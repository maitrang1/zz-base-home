// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Choose each copy's text: hand edit, then AI, then rule
// Flo: rule draft > split caption (body | last paragraph) > hand edit, else saved AI for the same rule text > label > cap > fingerprint
// I/O: Fact + niche + channel + Book (edits, saved rows) > Pick; pure, no disk, no clock
// ===================================================================
const std = @import("std"); const cfgz = @import("cf-conf-load.zig"); const tmpl = @import("ru-copy-tmpl.zig"); const drft = @import("ru-copy-draf.zig"); const priv = @import("ru-copy-priv.zig"); const clai = @import("ru-copy-clai.zig"); const edit = @import("ru-edit-read.zig"); const aire = @import("st-aire-sqli.zig");
const CF = .{ .hexz = 16, .gapz = "\n\n" };
pub const Src = enum { rule, ai, edit };
pub const Parts = struct { body: []const u8, tail: []const u8 };
pub const Book = struct { edits: edit.Edits = .{}, seen: aire.Map = .empty, ai: bool = false, labe: []const u8 = "" };
pub const Pick = struct { draft: tmpl.Draft, rule: tmpl.Draft, src: Src = .rule, hash: []const u8, base: []const u8, edkey: []const u8 = "" };
// the last paragraph (price, contact, code) is never handed to AI or a hand edit
pub fn parts(capt: []const u8) Parts { const at = std.mem.lastIndexOf(u8, capt, CF.gapz) orelse return .{ .body = "", .tail = capt }; return .{ .body = capt[0..at], .tail = capt[at + CF.gapz.len ..] }; }
pub fn hexOf(allo: std.mem.Allocator, list: []const []const u8) ![]const u8 { var hash = std.crypto.hash.sha2.Sha256.init(.{}); for (list) |one| { hash.update(one); hash.update("\x00"); } var outp: [32]u8 = undefined; hash.final(&outp); const hexz = std.fmt.bytesToHex(outp, .lower); return allo.dupe(u8, hexz[0..CF.hexz]); }
pub fn baseOf(allo: std.mem.Allocator, rule: tmpl.Draft) ![]const u8 { return hexOf(allo, &.{ rule.titl, parts(rule.capt).body }); }
pub fn join(allo: std.mem.Allocator, body: []const u8, labe: []const u8, tail: []const u8) ![]const u8 { var list: std.ArrayList([]const u8) = .empty; for ([_][]const u8{ body, labe, tail }) |one| { if (one.len > 0) try list.append(allo, one); } return std.mem.join(allo, CF.gapz, list.items); }
fn safe(allo: std.mem.Allocator, nich: cfgz.Nich, text: []const u8) ![]const u8 { return priv.scrub(allo, nich.info_priv, nich.cont_line, std.mem.trim(u8, text, " \r\n\t")); }
pub fn pick(allo: std.mem.Allocator, nich: cfgz.Nich, name: []const u8, chan: cfgz.Chan, fact: tmpl.Fact, book: *const Book) !Pick { const rule = try drft.drafOf(allo, nich, chan, fact); const rhash = try drft.hashOf(allo, nich, chan, fact); const base = try baseOf(allo, rule); var outp: Pick = .{ .draft = rule, .rule = rule, .hash = rhash, .base = base };
const hand = try edit.of(allo, book.edits, fact.publ); const seen: aire.Seen = if (book.ai) book.seen.get(try aire.keyOf(allo, fact.priv, name, "ai")) orelse .{} else .{}; const good = std.mem.eql(u8, seen.base, base); const cut = parts(rule.capt);
var titl = rule.titl; var body = cut.body; var tail = cut.tail; var labe: []const u8 = "";
if (good and seen.titl.len > 0 and hand.titl.len == 0) { titl = seen.titl; labe = book.labe; outp.src = .ai; } if (good and seen.capt.len > 0 and hand.capt.len == 0 and cut.body.len > 0) { body = seen.capt; labe = book.labe; outp.src = .ai; }
if (hand.titl.len > 0) { titl = try safe(allo, nich, try clai.words(allo, nich.clai_drop, hand.titl)); if (titl.len == 0) titl = rule.titl; outp.src = .edit; } if (hand.capt.len > 0) { body = try safe(allo, nich, try clai.lines(allo, nich.clai_drop, hand.capt)); if (cut.body.len == 0) tail = rule.capt; outp.src = .edit; }
if (outp.src == .rule) return outp; outp.draft.titl = tmpl.cpCut(titl, chan.titl_maxz); outp.draft.capt = try tmpl.capKeep(allo, try join(allo, body, labe, tail), chan.capt_maxz); outp.hash = try hexOf(allo, &.{ rhash, outp.draft.titl, outp.draft.capt }); if (outp.src == .edit) outp.edkey = try hexOf(allo, &.{ hand.titl, hand.capt }); return outp; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
