// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Find secret-like values in text before a folder is shared
// Flo: skip binary > per line: private key block, AWS key id, token prefix, secret word + value > Find (path, line, rule); never the value
// I/O: text + Conf > Find list; reads only
// ===================================================================
const std = @import("std"); const cfgz = @import("cf-conf-load.zig");
pub const Find = struct { rela: []const u8, line: u32, rule: []const u8 };
const CF = .{ .head = 4096, .gapz = 48, .pref = [_][]const u8{ "ghp_", "github_pat_", "xoxb-", "sk-ant-", "sk-" }, .pmin = 20 };
fn tokCh(chr: u8) bool { return std.ascii.isAlphanumeric(chr) or chr == '_' or chr == '-' or chr == '+' or chr == '/' or chr == '=' or chr == '.'; }
pub fn isText(text: []const u8) bool { return std.mem.indexOfScalar(u8, text[0..@min(text.len, CF.head)], 0) == null; }
fn awsKey(line: []const u8) bool { var from: usize = 0; while (std.mem.find(u8, line[from..], "AKIA")) |off| { const pos = from + off; if (pos + 20 <= line.len) { var okay = true; for (line[pos + 4 .. pos + 20]) |chr| { if (!(std.ascii.isUpper(chr) or std.ascii.isDigit(chr))) okay = false; } if (okay) return true; } from = pos + 4; } return false; }
fn prefTok(line: []const u8) bool { for (CF.pref) |pre| { var from: usize = 0; while (std.mem.find(u8, line[from..], pre)) |off| { const pos = from + off + pre.len; var end = pos; while (end < line.len and tokCh(line[end])) end += 1; if (end - pos >= CF.pmin) return true; from = pos; } } return false; }
fn hasFake(conf: cfgz.Conf, valu: []const u8) bool { for (conf.scan_fake) |fak| { if (std.ascii.findIgnoreCase(valu, fak) != null) return true; } return false; }
fn valueOk(conf: cfgz.Conf, valu: []const u8) bool { if (valu.len < conf.scan_minl) return false; var dig = false; var alp = false; for (valu) |chr| { if (std.ascii.isDigit(chr)) dig = true; if (std.ascii.isAlphabetic(chr)) alp = true; } return dig and alp and !hasFake(conf, valu); }
fn wordVal(allo: std.mem.Allocator, conf: cfgz.Conf, line: []const u8) !bool { const lowz = try allo.alloc(u8, line.len); defer allo.free(lowz); for (line, 0..) |chr, idx| lowz[idx] = std.ascii.toLower(chr); for (conf.scan_wordz) |wrd| { var from: usize = 0; while (std.mem.find(u8, lowz[from..], wrd)) |off| { const pos = from + off + wrd.len; from = pos; var cur = pos; const lim = @min(line.len, pos + CF.gapz); while (cur < lim and line[cur] != ':' and line[cur] != '=') cur += 1; if (cur >= lim) continue; cur += 1; while (cur < line.len and (line[cur] == ' ' or line[cur] == '"' or line[cur] == '\'' or line[cur] == '\t')) cur += 1; var end = cur; while (end < line.len and tokCh(line[end])) end += 1; if (valueOk(conf, line[cur..end])) return true; } } return false; }
pub fn scanText(allo: std.mem.Allocator, conf: cfgz.Conf, rela: []const u8, text: []const u8) ![]Find { var outp: std.ArrayList(Find) = .empty; if (!isText(text)) return outp.items; var itr = std.mem.splitScalar(u8, text, '\n'); var numb: u32 = 0; while (itr.next()) |line| { numb += 1; var rule: ?[]const u8 = null; if (std.mem.find(u8, line, "-----BEGIN") != null and std.mem.find(u8, line, "PRIVATE KEY-----") != null) rule = "private key block" else if (awsKey(line)) rule = "aws key id" else if (prefTok(line)) rule = "token prefix" else if (try wordVal(allo, conf, line)) rule = "secret word with a real-looking value"; if (rule) |rul| try outp.append(allo, .{ .rela = rela, .line = numb, .rule = rul }); } return outp.items; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
