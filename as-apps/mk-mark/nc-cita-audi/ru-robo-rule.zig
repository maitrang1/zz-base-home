// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Decide if robots.txt lets us read a path
// Flo: split lines > group rules by user-agent > our own group wins over * > longest matching rule wins, allow on a tie > no rule = allow
// I/O: robots.txt text + our product token + path (caller) > bool; RFC 9309 subset: * wildcard and $ end
// ===================================================================
const std = @import("std");
const CF = .{ .patt = 200, .star = 5 };
fn mtch(patt: []const u8, path: []const u8) bool { if (patt.len == 0) return true; if (patt[0] == '$' and patt.len == 1) return path.len == 0; if (patt[0] == '*') { var indx: usize = 0; while (indx <= path.len) : (indx += 1) { if (mtch(patt[1..], path[indx..])) return true; } return false; } if (path.len == 0 or patt[0] != path[0]) return false; return mtch(patt[1..], path[1..]); }
pub fn pattHits(patt: []const u8, path: []const u8) bool { if (patt.len > CF.patt or std.mem.count(u8, patt, "*") > CF.star) return false; return mtch(patt, path); }
const Best = struct { lenz: usize = 0, allw: bool = true, have: bool = false };
fn better(best: *Best, patt: []const u8, allw: bool, path: []const u8) void { if (!pattHits(patt, path)) return; if (!best.have or patt.len > best.lenz or (patt.len == best.lenz and allw)) best.* = .{ .lenz = patt.len, .allw = allw, .have = true }; }
pub fn allow(text: []const u8, tokn: []const u8, path: []const u8) bool { if (std.mem.eql(u8, path, "/robots.txt")) return true; var own: Best = .{}; var star: Best = .{}; var ownSeen = false; var curOwn = false; var curStar = false; var prevAgen = false; var iter = std.mem.splitScalar(u8, text, '\n');
while (iter.next()) |raw| { const cutz = std.mem.indexOfScalar(u8, raw, '#') orelse raw.len; const line = std.mem.trim(u8, raw[0..cutz], " \t\r"); const coln = std.mem.indexOfScalar(u8, line, ':') orelse continue; const keyz = std.mem.trim(u8, line[0..coln], " \t"); const valu = std.mem.trim(u8, line[coln + 1 ..], " \t");
if (std.ascii.eqlIgnoreCase(keyz, "user-agent")) { if (!prevAgen) { curOwn = false; curStar = false; } prevAgen = true; if (std.mem.eql(u8, valu, "*")) { curStar = true; } else if (valu.len > 0 and std.ascii.eqlIgnoreCase(valu, tokn)) { curOwn = true; ownSeen = true; } continue; } prevAgen = false;
const isAllw = std.ascii.eqlIgnoreCase(keyz, "allow"); if (!isAllw and !std.ascii.eqlIgnoreCase(keyz, "disallow")) continue; if (valu.len == 0) continue; if (curOwn) better(&own, valu, isAllw, path); if (curStar) better(&star, valu, isAllw, path); }
const pick = if (ownSeen) own else star; return !pick.have or pick.allw; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
