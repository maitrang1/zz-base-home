// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: expo command: export every partner to a CSV or JSONL file, dry-run unless --live
// Flo: check flags > refuse an existing file (unless --again) > count > (live) stream pages to a temp file > sync > rename > print result
// I/O: Ctxz (caller) > one stdout document; the output file (live only)
// ===================================================================
const std = @import("std"); const ctx3 = @import("ct-ctrl-ctxz.zig"); const rows = @import("st-part-rows.zig"); const sqli = @import("st-part-sqli.zig"); const line = @import("ru-impo-line.zig"); const xlin = @import("ru-expo-line.zig"); const getz = @import("ct-comm-getz.zig"); const erro = @import("er-erro-type.zig");
const CF = .{ .page = 1000, .bufz = 65536 };
const Eout = struct { file: []const u8, format: []const u8, rows: u64, written: bool, full: bool, stat: []const u8 };
fn writRows(ctx2: *ctx3.Ctxz, dbzz: *sqli.Dbzz, fmtz: line.Fmtz, stat: []const u8, full: bool, path: []const u8) !u64 { const temp = try std.fmt.allocPrint(ctx2.allo, "{s}.part", .{path}); const cwdz = std.Io.Dir.cwd(); var cntz: u64 = 0; {
var file = cwdz.createFile(ctx2.iozz, temp, .{}) catch return error.BadFile; defer file.close(ctx2.iozz); var wbuf: [CF.bufz]u8 = undefined; var wrtz = file.writer(ctx2.iozz, &wbuf); const wrt = &wrtz.interface; var pagz = std.heap.ArenaAllocator.init(ctx2.init.gpa); defer pagz.deinit(); var afte: i64 = 0;
if (fmtz == .csv) { try wrt.writeAll(xlin.csvHead(full)); try wrt.writeAll("\n"); }
while (true) { _ = pagz.reset(.retain_capacity); const pa = pagz.allocator(); const list = try rows.listAfter(dbzz, pa, stat, afte, CF.page); if (list.len == 0) break; for (list) |part| { try wrt.writeAll(if (fmtz == .csv) try xlin.csvLine(pa, part, full) else try xlin.jsonLine(pa, part, full)); try wrt.writeAll("\n"); cntz += 1; afte = part.keyz; } }
try wrt.flush(); file.sync(ctx2.iozz) catch {}; }
try std.Io.Dir.rename(cwdz, temp, cwdz, path, ctx2.iozz); return cntz; }
pub fn runzExpo(ctx2: *ctx3.Ctxz) !u8 { const args = ctx2.args; const allo = ctx2.allo; if (args.sele.len == 0) return erro.usag("expo needs", "an output file path (.csv or .jsonl)"); const fmtz = line.fmtzFrom(args.fmtz, args.sele) catch return erro.usag("cannot tell the file format, use", "--format csv or --format jsonl"); const stat = args.stat orelse ""; if (stat.len > 0 and !getz.statOkay(stat)) return erro.usag("--stat must be pending, active, suspended or deleted:", stat); if (!args.agai) { if (std.Io.Dir.cwd().statFile(ctx2.iozz, args.sele, .{})) |_| return error.ExpoClash else |_| {} }
var cntz: u64 = 0; var dbzz: ?sqli.Dbzz = null; defer if (dbzz) |*dbz| dbz.close(); if (ctx3.dbHave(ctx2)) { dbzz = try ctx3.dbOpen(ctx2, .read); const cnt2 = if (stat.len == 0) try rows.countAll(&dbzz.?) else try rows.countStat(&dbzz.?, stat); cntz = @intCast(cnt2); } if (args.live) { if (dbzz) |*dbz| { cntz = try writRows(ctx2, dbz, fmtz, stat, args.full, args.sele); } else { cntz = 0; var empt = try ctx3.dbOpen(ctx2, .dry); defer empt.close(); cntz = try writRows(ctx2, &empt, fmtz, stat, args.full, args.sele); } }
const outc: Eout = .{ .file = args.sele, .format = @tagName(fmtz), .rows = cntz, .written = args.live, .full = args.full, .stat = stat }; const plai = try std.fmt.allocPrint(allo, "expo | {s} | {s} | rows {d} | {s}", .{ outc.file, outc.format, outc.rows, if (args.live) "live | file written" else "dry-run (add --live to write)" }); try ctx3.outz(ctx2, try ctx3.jsonOrzz(ctx2, outc, plai)); return 0; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
