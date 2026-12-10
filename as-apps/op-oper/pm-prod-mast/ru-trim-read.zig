// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: trim + engine size from a product's post texts: only the car's own title lines count; unproven (none, or two different ones) = empty, never guessed
// Flo: per text, first 4 non-blank lines that name the year, brand or model > words > trim names of this brand|model (longest first) + d.d engine sizes with an engine marker > one value across all texts, else empty
// I/O: texts + brand, model, year, trim names (caller) > Hit (names point into the config, engine allocator owned); pure
// ===================================================================
const std = @import("std");
const CF = .{ .linz = 4, .enmn = 6, .enmx = 69 };
const STRG = [_][]const u8{ "l", "at", "mt", "cvt", "d", "tci", "turbo", "ath", "atl", "hybrid", "hev" };
const WEAK = [_][]const u8{ "", "g", "t", "v", "q", "e", "hv", "i" };
const UNIT = [_][]const u8{ "km", "kms", "vkm", "vạn", "van", "tỷ", "tỉ", "ty", "tr", "triệu", "trieu", "tts", "cây" };
pub const Hit = struct { trim: []const u8 = "", engn: []const u8 = "", driv: []const u8 = "" };
const DRV4 = [_][]const u8{ "4x4", "awd", "4wd", "4matic" };
const DRV2 = [_][]const u8{ "4x2", "2wd", "fwd", "rwd" };
const Name = struct { canon: []const u8, toks: []const []const u8 };
const Eng = struct { at: usize, tenz: u32, sufx: []const u8, weak: bool };
const Span = struct { at: usize, lenz: usize, canon: []const u8 };
// one set of different values: none yet, one, or "more than one" (unproven)
const One = struct { valu: []const u8 = "", many: bool = false, fn add(self: *One, text: []const u8) void { if (self.valu.len == 0) { self.valu = text; } else if (!std.mem.eql(u8, self.valu, text)) self.many = true; } fn get(self: One) []const u8 { return if (self.many) "" else self.valu; } };
fn inList(list: []const []const u8, word: []const u8) bool { for (list) |one| { if (std.mem.eql(u8, one, word)) return true; } return false; }
// words: ASCII letters and digits (lowercased) and Vietnamese letters; a dot or comma stays inside a number; everything else (emoji, signs, dashes) splits
// "2.5signature" is two words: the size and the name glued to it
fn wordPut(allo: std.mem.Allocator, outp: *std.ArrayList([]const u8), word: []const u8) !void { if (word.len >= 8 and std.ascii.isDigit(word[0]) and (word[1] == '.' or word[1] == ',') and std.ascii.isDigit(word[2]) and !std.ascii.isDigit(word[3])) { try outp.append(allo, word[0..3]); return outp.append(allo, word[3..]); } try outp.append(allo, word); }
pub fn words(allo: std.mem.Allocator, text: []const u8) ![]const []const u8 { var outp: std.ArrayList([]const u8) = .empty; var word: std.ArrayList(u8) = .empty; var pos: usize = 0; while (pos < text.len) { const chr = text[pos]; const lenz: usize = std.unicode.utf8ByteSequenceLength(chr) catch 1; const end = @min(pos + lenz, text.len);
const dotz = (chr == '.' or chr == ',') and pos > 0 and std.ascii.isDigit(text[pos - 1]) and pos + 1 < text.len and std.ascii.isDigit(text[pos + 1]);
if (std.ascii.isAlphanumeric(chr) or dotz) { try word.append(allo, std.ascii.toLower(chr)); } else if (lenz == 2 or (lenz == 3 and chr == 0xE1)) { try word.appendSlice(allo, text[pos..end]); } else if (word.items.len > 0) { try wordPut(allo, &outp, try word.toOwnedSlice(allo)); }
pos = end; } if (word.items.len > 0) try wordPut(allo, &outp, try word.toOwnedSlice(allo)); return outp.items; }
// "Canon|alias|alias" > the words of each spelling
fn namesOf(allo: std.mem.Allocator, list: []const []const u8) ![]const Name { var outp: std.ArrayList(Name) = .empty; for (list) |entr| { var iter = std.mem.splitScalar(u8, entr, '|'); const canon = iter.first(); const head = try words(allo, canon); if (head.len > 0) try outp.append(allo, .{ .canon = canon, .toks = head }); while (iter.next()) |alis| { const toks = try words(allo, alis); if (toks.len > 0) try outp.append(allo, .{ .canon = canon, .toks = toks }); } } return outp.items; }
// the model ends at word ix: 1-3 words that join to it ("cx 5"), its last part ("cross"), or brand + model glued ("mazda6")
fn modlEnd(allo: std.mem.Allocator, toks: []const []const u8, ix: usize, bran: []const u8, modl: []const u8) !bool { var back: usize = 0; while (back < 3 and back <= ix) : (back += 1) { const join = try std.mem.concat(allo, u8, toks[ix - back .. ix + 1]); if (std.mem.eql(u8, join, modl)) return true; } const word = toks[ix]; if (word.len >= 3 and std.mem.endsWith(u8, modl, word)) return true; return word.len == bran.len + modl.len and std.mem.startsWith(u8, word, bran) and std.mem.endsWith(u8, word, modl); }
fn ownLine(allo: std.mem.Allocator, toks: []const []const u8, bran: []const u8, modl: []const u8, year: []const u8) !bool { for (toks, 0..) |one, ix| { if (std.mem.eql(u8, one, bran) or (year.len > 0 and std.mem.endsWith(u8, one, year))) return true; if (try modlEnd(allo, toks, ix, bran, modl)) return true; } return false; }
// "2.5at" > 2.5 + "at"; a longer number ("1.145tr") is not an engine
fn engOf(toks: []const []const u8, ix: usize) ?Eng { const word = toks[ix]; if (word.len < 3 or !std.ascii.isDigit(word[0]) or (word[1] != '.' and word[1] != ',') or !std.ascii.isDigit(word[2])) return null; var sufx = word[3..]; for (sufx) |chr| { if (std.ascii.isDigit(chr) or chr == '.' or chr == ',') return null; } const tenz: u32 = @as(u32, word[0] - '0') * 10 + (word[2] - '0'); if (tenz < CF.enmn or tenz > CF.enmx) return null; const next: []const u8 = if (ix + 1 < toks.len) toks[ix + 1] else "";
if (sufx.len == 0 and inList(&STRG, next)) sufx = next; const strong = inList(&STRG, sufx); if (!strong and (!inList(&WEAK, sufx) or word[1] == ',' or inList(&UNIT, next))) return null; if (word[1] == ',' and !strong) return null; return .{ .at = ix, .tenz = tenz, .sufx = word[3..], .weak = !strong }; }
fn matchAt(toks: []const []const u8, at: usize, name: Name) bool { if (at + name.toks.len > toks.len) return false; for (name.toks, 0..) |one, ix| { if (!std.mem.eql(u8, one, toks[at + ix])) return false; } return true; }
fn longer(_: void, one: Span, two: Span) bool { return if (one.lenz != two.lenz) one.lenz > two.lenz else one.at < two.at; }
// trim names found in one line, longest first, no overlap; a one-letter trim counts only right after the model or "bản"
fn spansOf(allo: std.mem.Allocator, toks: []const []const u8, names: []const Name, bran: []const u8, modl: []const u8) ![]const Span { var all: std.ArrayList(Span) = .empty; for (names) |name| { for (0..toks.len) |at| { if (!matchAt(toks, at, name)) continue; if (name.toks.len == 1 and name.toks[0].len == 1 and !(at > 0 and (try modlEnd(allo, toks, at - 1, bran, modl) or std.mem.eql(u8, toks[at - 1], "bản")))) continue; try all.append(allo, .{ .at = at, .lenz = name.toks.len, .canon = name.canon }); } }
std.mem.sort(Span, all.items, {}, longer); var outp: std.ArrayList(Span) = .empty; for (all.items) |one| { var free = true; for (outp.items) |old| { if (one.at < old.at + old.lenz and old.at < one.at + one.lenz) free = false; } if (free) try outp.append(allo, one); } return outp.items; }
fn lineRead(allo: std.mem.Allocator, toks: []const []const u8, names: []const Name, bran: []const u8, modl: []const u8, trim: *One, engn: *One, driv: *One) !void { for (toks, 0..) |one, ix| { const pair = ix + 1 < toks.len and std.mem.eql(u8, toks[ix + 1], "cầu"); if (inList(&DRV4, one) or (pair and std.mem.eql(u8, one, "2"))) driv.add("4"); if (inList(&DRV2, one) or (pair and std.mem.eql(u8, one, "1"))) driv.add("2"); }
const spans = try spansOf(allo, toks, names, bran, modl); for (spans) |one| trim.add(one.canon);
for (0..toks.len) |ix| { const eng = engOf(toks, ix) orelse continue; if (eng.weak) { var near = ix > 0 and try modlEnd(allo, toks, ix - 1, bran, modl); for (spans) |one| { if (one.at + one.lenz == ix or one.at == ix + 1) near = true; } if (!near) continue; }
engn.add(try std.fmt.allocPrint(allo, "{d}.{d}", .{ eng.tenz / 10, eng.tenz % 10 })); for (names) |name| { if (name.toks.len == 1 and name.toks[0].len <= 2 and std.mem.eql(u8, name.toks[0], eng.sufx)) trim.add(name.canon); } } }
pub fn read(allo: std.mem.Allocator, texts: []const []const u8, bran: []const u8, modl: []const u8, year: i64, list: []const []const u8) !Hit { if (modl.len == 0) return .{}; const names = try namesOf(allo, list); const yrtx = if (year > 0) try std.fmt.allocPrint(allo, "{d}", .{year}) else ""; var trim: One = .{}; var engn: One = .{}; var driv: One = .{};
for (texts) |text| { var iter = std.mem.splitScalar(u8, text, '\n'); var seen: u32 = 0; while (iter.next()) |line| { const toks = try words(allo, line); if (toks.len == 0) continue; seen += 1; if (seen > CF.linz) break; if (try ownLine(allo, toks, bran, modl, yrtx)) try lineRead(allo, toks, names, bran, modl, &trim, &engn, &driv); } } return .{ .trim = trim.get(), .engn = engn.get(), .driv = driv.get() }; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
