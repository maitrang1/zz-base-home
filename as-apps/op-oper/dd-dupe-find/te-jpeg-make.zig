// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Test helper: write a tiny baseline JPEG from a grid of luma DC values (gray or YCbCr 4:2:0, optional restart markers, optional AC codes to skip)
// Flo: Opts + DC grid > SOI, DQT, SOF0, DHT x2, DRI, SOS > per MCU: DC diff (+ a few AC + EOB) with FF stuffing > EOI
// I/O: allocator + Opts (test) > JPEG bytes (allocator owned); used by im-jpeg-deco-test, im-dhas-make-test, te-mock-serv
// ===================================================================
const std = @import("std");
const DCNT = [16]u8{ 0, 1, 5, 1, 1, 1, 1, 1, 1, 0, 0, 0, 0, 0, 0, 0 }; const DSYM = [12]u8{ 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 };
const ACNT = [16]u8{ 1, 1, 1, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }; const ASYM = [4]u8{ 0x00, 0x02, 0xF0, 0x31 };
// wide/high in pixels; ydcz = luma DC per 8x8 block, row by row (ceil(wide/8) x ceil(high/8)); colr = 4:2:0 with 2 chroma parts; rint = restart every N MCUs; acon = add AC codes the reader must skip
pub const Opts = struct { wide: u16, high: u16, ydcz: []const i32, colr: bool = false, rint: u16 = 0, acon: bool = false, prog: bool = false };
const Code = struct { code: [256]u16 = @splat(0), lenz: [256]u5 = @splat(0) };
fn codeMake(cnts: [16]u8, syms: []const u8) Code { var outp: Code = .{}; var code: u16 = 0; var kidx: usize = 0; for (0..16) |li| { for (0..cnts[li]) |_| { outp.code[syms[kidx]] = code; outp.lenz[syms[kidx]] = @intCast(li + 1); code += 1; kidx += 1; } code <<= 1; } return outp; }
const Wrtr = struct { allo: std.mem.Allocator, outp: *std.ArrayList(u8), accz: u32 = 0, nbit: u5 = 0,
fn put(self: *Wrtr, valu: u32, cnt: u5) !void { var indx: u5 = cnt; while (indx > 0) { indx -= 1; self.accz = (self.accz << 1) | ((valu >> indx) & 1); self.nbit += 1; if (self.nbit == 8) { const byte: u8 = @intCast(self.accz & 0xFF); try self.outp.append(self.allo, byte); if (byte == 0xFF) try self.outp.append(self.allo, 0); self.accz = 0; self.nbit = 0; } } }
fn pad(self: *Wrtr) !void { while (self.nbit != 0) try self.put(1, 1); } };
fn sizeOf(diff: i32) u5 { var absz: u32 = @abs(diff); var size: u5 = 0; while (absz > 0) : (absz >>= 1) size += 1; return size; }
fn block(wrt: *Wrtr, dcod: *const Code, acod: *const Code, pred: *i32, valu: i32, acon: bool) !void { const diff = valu - pred.*; pred.* = valu; const size = sizeOf(diff); try wrt.put(dcod.code[size], dcod.lenz[size]); if (size > 0) { const bits: u32 = if (diff >= 0) @intCast(diff) else @intCast(diff + (@as(i32, 1) << size) - 1); try wrt.put(bits, size); }
if (acon) { try wrt.put(acod.code[0x02], acod.lenz[0x02]); try wrt.put(2, 2); try wrt.put(acod.code[0xF0], acod.lenz[0xF0]); try wrt.put(acod.code[0x31], acod.lenz[0x31]); try wrt.put(1, 1); } try wrt.put(acod.code[0x00], acod.lenz[0x00]); }
fn seg(allo: std.mem.Allocator, outp: *std.ArrayList(u8), mark: u8, body: []const u8) !void { try outp.appendSlice(allo, &.{ 0xFF, mark, @intCast((body.len + 2) >> 8), @intCast((body.len + 2) & 0xFF) }); try outp.appendSlice(allo, body); }
pub fn make(allo: std.mem.Allocator, opts: Opts) ![]u8 { var outp: std.ArrayList(u8) = .empty; try outp.appendSlice(allo, &.{ 0xFF, 0xD8 }); var dqt: [65]u8 = @splat(1); dqt[0] = 0; try seg(allo, &outp, 0xDB, &dqt); const ncom: u8 = if (opts.colr) 3 else 1;
var sof: std.ArrayList(u8) = .empty; try sof.appendSlice(allo, &.{ 8, @intCast(opts.high >> 8), @intCast(opts.high & 0xFF), @intCast(opts.wide >> 8), @intCast(opts.wide & 0xFF), ncom, 1, if (opts.colr) 0x22 else 0x11, 0 }); if (opts.colr) try sof.appendSlice(allo, &.{ 2, 0x11, 0, 3, 0x11, 0 }); try seg(allo, &outp, if (opts.prog) 0xC2 else 0xC0, sof.items);
var dht: std.ArrayList(u8) = .empty; try dht.append(allo, 0x00); try dht.appendSlice(allo, &DCNT); try dht.appendSlice(allo, &DSYM); try dht.append(allo, 0x10); try dht.appendSlice(allo, &ACNT); try dht.appendSlice(allo, &ASYM); try seg(allo, &outp, 0xC4, dht.items); if (opts.rint > 0) try seg(allo, &outp, 0xDD, &.{ @intCast(opts.rint >> 8), @intCast(opts.rint & 0xFF) });
var sos: std.ArrayList(u8) = .empty; try sos.append(allo, ncom); try sos.appendSlice(allo, &.{ 1, 0x00 }); if (opts.colr) try sos.appendSlice(allo, &.{ 2, 0x00, 3, 0x00 }); try sos.appendSlice(allo, &.{ 0, 63, 0 }); try seg(allo, &outp, 0xDA, sos.items);
const dcod = codeMake(DCNT, &DSYM); const acod = codeMake(ACNT, &ASYM); var wrt: Wrtr = .{ .allo = allo, .outp = &outp }; const ywid = (@as(u32, opts.wide) + 7) / 8; const yhig = (@as(u32, opts.high) + 7) / 8; const msiz: u32 = if (opts.colr) 16 else 8; const mcux = (@as(u32, opts.wide) + msiz - 1) / msiz; const mcuy = (@as(u32, opts.high) + msiz - 1) / msiz; var pred: [3]i32 = @splat(0); var rstn: u8 = 0;
var mcu: u32 = 0; while (mcu < mcux * mcuy) : (mcu += 1) { if (opts.rint > 0 and mcu > 0 and mcu % opts.rint == 0) { try wrt.pad(); try outp.appendSlice(allo, &.{ 0xFF, 0xD0 + rstn }); rstn = (rstn + 1) & 7; pred = @splat(0); } const mx = mcu % mcux; const my = mcu / mcux; const span: u32 = if (opts.colr) 2 else 1;
for (0..span) |vy| { for (0..span) |hx| { const bx = mx * span + @as(u32, @intCast(hx)); const by = my * span + @as(u32, @intCast(vy)); const valu: i32 = if (bx < ywid and by < yhig) opts.ydcz[by * ywid + bx] else 0; try block(&wrt, &dcod, &acod, &pred[0], valu, opts.acon); } } if (opts.colr) { try block(&wrt, &dcod, &acod, &pred[1], 0, opts.acon); try block(&wrt, &dcod, &acod, &pred[2], 0, opts.acon); } }
try wrt.pad(); try outp.appendSlice(allo, &.{ 0xFF, 0xD9 }); return outp.items; }
// a luma grid from a seed: smooth gradient + the seed's own pattern, so two seeds give far-apart dHashes and the same seed gives the same one
pub fn grid(allo: std.mem.Allocator, wide: u16, high: u16, seed: u64) ![]i32 { const ywid = (@as(u32, wide) + 7) / 8; const yhig = (@as(u32, high) + 7) / 8; const outp = try allo.alloc(i32, ywid * yhig); var rand = std.Random.DefaultPrng.init(seed); const rnd = rand.random(); var cell: [8][9]i32 = undefined; for (&cell) |*row| { for (row) |*one| one.* = rnd.intRangeAtMost(i32, -900, 900); } for (0..yhig) |by| { for (0..ywid) |bx| { outp[by * ywid + bx] = cell[by * 8 / yhig][bx * 9 / ywid]; } } return outp; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
