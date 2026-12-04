// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Seal unsent log lines into immutable segment files
// Flo: group unsealed by thread > ripe (count, age or force)? > take lines > write NDJSON .part > rename > mark sealed
// I/O: Stor + Conf + outbox dir (caller) > files <yyyymm>-<thread token>-<seq>.ndj; Seal counts
// ===================================================================
const std = @import("std"); const st = @import("st-mess-data.zig"); const cfgz = @import("cf-conf-load.zig");
const CF = .{ .schv = 1, .minz = 60000 };
pub const Seal = struct { files: u32 = 0, lines: u32 = 0 };
const Wire = struct { schv: u8 = CF.schv, vers: []const u8, thre: []const u8, thrn: []const u8, idzz: []const u8, frmz: []const u8, name: []const u8, tsms: i64, kind: []const u8, text: []const u8, quot: []const u8 };
pub fn thrToken(buff: *[13]u8, thre: []const u8) []const u8 { var dig: [32]u8 = undefined; std.crypto.hash.sha2.Sha256.hash(thre, &dig, .{}); const hex = std.fmt.bytesToHex(dig[0..6].*, .lower); buff[0] = 't'; @memcpy(buff[1..13], &hex); return buff[0..13]; }
pub fn yearMon(mill: i64) [6]u8 { var out: [6]u8 = undefined; const secs: u64 = @intCast(@max(@divFloor(mill, 1000), 0)); const epsz: std.time.epoch.EpochSeconds = .{ .secs = secs }; const yday = epsz.getEpochDay().calculateYearDay(); const mday = yday.calculateMonthDay(); _ = std.fmt.bufPrint(&out, "{d:0>4}{d:0>2}", .{ yday.year, mday.month.numeric() }) catch unreachable; return out; }
fn ripe(cfg: cfgz.Conf, thr: st.Thr, nowz: i64, force: bool) bool { if (force) return true; if (thr.cntz >= cfg.seal_msgs_minz) return true; return nowz - thr.olds >= @as(i64, cfg.seal_wait_mins) * CF.minz; }
fn wireText(aren: std.mem.Allocator, rows: []const st.Line, thrn: []const u8) ![]u8 { var out: std.ArrayList(u8) = .empty; for (rows) |row| { const one = try std.json.Stringify.valueAlloc(aren, Wire{ .vers = row.vers, .thre = row.thre, .thrn = thrn, .idzz = row.idzz, .frmz = row.frmz, .name = row.name, .tsms = row.tsms, .kind = row.kind, .text = row.body, .quot = row.quot }, .{}); try out.appendSlice(aren, one); try out.append(aren, '\n'); } return out.items; }
pub fn sealAll(gpaz: std.mem.Allocator, iozz: std.Io, sto: *st.Stor, cfg: cfgz.Conf, outb: []const u8, nowz: i64, force: bool) !Seal { var aren = std.heap.ArenaAllocator.init(gpaz); defer aren.deinit(); const allo = aren.allocator(); var sum: Seal = .{}; const cwdz = std.Io.Dir.cwd(); try cwdz.createDirPath(iozz, outb);
const thrs = try sto.thrUnsealed(allo);
for (thrs) |thr| { if (!ripe(cfg, thr, nowz, force)) continue; while (true) { const rows = try sto.lineTake(allo, thr.thre, cfg.seal_file_maxz); if (rows.len == 0) break; if (!force and rows.len < cfg.seal_msgs_minz and nowz - thr.olds < @as(i64, cfg.seal_wait_mins) * CF.minz) break;
const seqz = try sto.segNext(thr.thre); const thrn = try sto.convName(allo, thr.thre); const body = try wireText(allo, rows, thrn); var tok: [13]u8 = undefined; const ym = yearMon(if (rows[0].tsms > 0) rows[0].tsms else nowz); const namz = try std.fmt.allocPrint(allo, "{s}-{s}-{d:0>6}.ndj", .{ &ym, thrToken(&tok, thr.thre), @as(u64, @intCast(seqz)) }); const finz = try std.fs.path.join(allo, &.{ outb, namz }); const part = try std.fmt.allocPrint(allo, "{s}.part", .{finz});
try cwdz.writeFile(iozz, .{ .sub_path = part, .data = body }); try std.Io.Dir.rename(cwdz, part, cwdz, finz, iozz); try sto.segDone(thr.thre, seqz, namz, @intCast(rows.len), rows[rows.len - 1].rowi, nowz); sum.files += 1; sum.lines += @intCast(rows.len); if (rows.len < cfg.seal_file_maxz) break; } }
return sum; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
