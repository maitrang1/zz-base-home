// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tell a whole-path match from a word piece
// Flo: look at the byte before > look at the byte after > allow or reject (utf16 looks at the low byte of each unit) | a bare name: walk the folders written before it, each must be the old parent's; once all repo folders match, any prefix may follow (mirror roots, copies); a name right after an exe folder (`bin/old`, folders only) or a link folder mapped to old's parent (`.claude/skills/old`) is old; the partner anchor folder stands in for the top repo folder
// I/O: text + match offset/length + kind > bool; text + name offset + old parent folders + repo folder count + exe and link folders > folders matched, or null (another path)
// ===================================================================
const std = @import("std");
const osys = @import("ut-osys-adap.zig");
const vari = @import("ut-path-vari.zig");
fn nameChar(byte: u8) bool { return std.ascii.isAlphanumeric(byte) or byte == '_' or byte == '-'; }
fn befoByte(kind: vari.Kind, prev: u8) bool {
if (kind == .urlz) return !std.ascii.isAlphanumeric(prev);
if (kind == .name or kind == .stem or kind == .data) return !(nameChar(prev) or prev == '.');
return !(nameChar(prev) or prev == '.' or prev == '/' or prev == '\\');
}
fn afteByte(next: u8, nex2: ?u8) bool {
if (next == '/' or next == '\\') return true;
if (nameChar(next)) return false;
if (next == '.') return nex2 == null or !nameChar(nex2.?);
return true;
}
pub fn okBefore(kind: vari.Kind, text: []const u8, offz: usize) bool {
if (kind == .u16l) {
if (offz < 2) return true;
return text[offz - 1] != 0 or befoByte(.nati, text[offz - 2]);
}
if (offz == 0) return true;
return befoByte(kind, text[offz - 1]);
}
pub fn okAfter(text: []const u8, endz: usize) bool {
if (endz >= text.len) return true;
return afteByte(text[endz], if (endz + 1 < text.len) text[endz + 1] else null);
}
pub fn okAfterU16(text: []const u8, endz: usize) bool {
if (endz + 1 >= text.len) return true;
if (text[endz + 1] != 0) return true;
return afteByte(text[endz], if (endz + 3 < text.len and text[endz + 3] == 0) text[endz + 2] else null);
}
pub fn okMatc(kind: vari.Kind, text: []const u8, offz: usize, lenz: usize) bool {
if (kind == .u16l) return okBefore(kind, text, offz) and okAfterU16(text, offz + lenz);
return okBefore(kind, text, offz) and okAfter(text, offz + lenz);
}
fn sepz(byte: u8) bool { return byte == '/' or byte == '\\'; }
fn segChar(byte: u8) bool { return !sepz(byte) and !std.ascii.isWhitespace(byte) and std.mem.indexOfScalar(u8, "\"'`()[]{},;|=*", byte) == null; }
fn stopper(segm: []const u8) bool {
if (std.mem.eql(u8, segm, ".") or std.mem.eql(u8, segm, "..") or std.mem.eql(u8, segm, "...") or std.mem.eql(u8, segm, "…") or std.mem.eql(u8, segm, "~")) return true;
return segm[0] == '$' or segm[0] == '%' or segm[0] == '<' or segm[segm.len - 1] == '>' or segm[segm.len - 1] == ':';
}
fn endDir(osy: osys.Osys, text: []const u8, endz: usize, item: []const u8) bool {
var posz = endz;
var frst = true;
var iter = std.mem.splitBackwardsScalar(u8, item, '/');
while (iter.next()) |segm| {
if (segm.len == 0) continue;
if (!frst) {
if (posz == 0 or !sepz(text[posz - 1])) return false;
while (posz > 0 and sepz(text[posz - 1])) posz -= 1;
}
frst = false;
if (posz < segm.len or !osys.eqlz(osy, text[posz - segm.len .. posz], segm)) return false;
posz -= segm.len;
}
return !frst and (posz == 0 or !segChar(text[posz - 1]));
}
fn anyEnd(osy: osys.Osys, text: []const u8, endz: usize, list: []const []const u8) bool { for (list) |item| { if (endDir(osy, text, endz, item)) return true; } return false; }
pub fn tailDeep(osy: osys.Osys, text: []const u8, offz: usize, tail: []const []const u8, rlen: u8, alid: []const []const u8) ?u8 {
var posz = offz;
var left = tail.len;
var deep: u8 = 0;
while (posz > 0 and sepz(text[posz - 1])) {
while (posz > 0 and sepz(text[posz - 1])) posz -= 1;
if (left == 0) return deep;
const comp = tail[left - 1];
if (posz >= comp.len and osys.eqlz(osy, text[posz - comp.len .. posz], comp) and (posz == comp.len or !segChar(text[posz - comp.len - 1]))) {
posz -= comp.len;
left -= 1;
deep +|= 1;
continue;
}
var segb = posz;
while (segb > 0 and segChar(text[segb - 1])) segb -= 1;
if (segb == posz or stopper(text[segb..posz]) or (rlen > 0 and deep >= rlen) or ((deep == 0 or (rlen > 0 and deep + 1 == rlen)) and anyEnd(osy, text, posz, alid))) return deep;
return null;
}
return deep;
}
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
