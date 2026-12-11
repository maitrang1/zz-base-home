// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Shared fixture for the real-exe tests: a tiny 3-language site in a scratch folder
// Flo: write source files + conf into .zig-cache/tmp > run zig-out/bin exe with args > Resu (code, stdout, stderr)
// I/O: spawns the built exe against scratch dirs only; never the live data dir, never the real site
// Run: used by te-exez-site-test.zig
// ===================================================================
const std = @import("std"); const builtin = @import("builtin");
pub const Resu = struct { code: u8, outp: []const u8, errz: []const u8 };
const FILES = [_][2][]const u8{
.{ "source/docs/langs.json", "[{\"ord\":1,\"code\":\"en\",\"name_en\":\"English\",\"dir\":\"ltr\"},{\"ord\":2,\"code\":\"vi\",\"name_en\":\"Vietnamese\",\"dir\":\"ltr\"},{\"ord\":3,\"code\":\"ar\",\"name_en\":\"Arabic\",\"dir\":\"rtl\"}]" },
.{ "so-lang-meta.json", "{\"en\":{\"nati\":\"English\",\"ogzz\":\"en_US\"},\"vi\":{\"nati\":\"Tiếng Việt\",\"ogzz\":\"vi_VN\"},\"ar\":{\"nati\":\"العربية\",\"ogzz\":\"ar_AR\"}}" },
.{ "source/i18n/en.json", "{\"meta\":{\"description\":\"Desc EN\"},\"home\":{\"page_title\":\"Home EN\",\"h1\":\"Hello\"},\"about\":{\"page_title\":\"About EN\"},\"blogs\":{\"page_title\":\"Blogs EN\"}}" },
.{ "source/i18n/langs/vi.json", "{\"meta\":{\"description\":\"Mô tả\"},\"home\":{\"page_title\":\"Trang chủ\",\"h1\":\"Xin chào\"}}" },
.{ "source/partials/head.html", "<head><title>{{page_title}}</title>\n  <link rel=\"canonical\" href=\"https://zzown.com{{lang_prefix}}/{{page_slug}}\">\n  <meta property=\"og:url\" content=\"x\">\n  <meta name=\"robots\" content=\"{{page_robots}}\">\n  <meta name=\"description\" content=\"{{page_desc}}\">\n  {{hreflang_tags}}\n  {{extra_css}}\n  {{json_ld}}\n</head>" },
.{ "source/partials/navi.html", "<nav>{{lang_options}}{{pages_nav}}</nav>" }, .{ "source/partials/foot.html", "<footer>{{form_mess}}{{form_emai}}</footer>" }, .{ "source/partials/form-mess.html", "<i>m</i>" }, .{ "source/partials/form-emai.html", "<i>e</i>" },
.{ "source/templates/home.html", "<html lang=\"{{lang_code}}\" dir=\"{{lang_dir}}\" class=\"{{page_class}}\">{{head}}<body>{{nav}}<h1>{{home.h1}}</h1>{{foot}}{{extra_js}}</body></html>" },
.{ "source/templates/about.html", "<html>{{head}}<body>{{nav}}<h1>{{about.page_title}}</h1>{{foot}}{{extra_js}}</body></html>" },
.{ "source/templates/blogs.html", "<html>{{head}}<body>{{nav}}{{blogs_posts}}{{foot}}{{extra_js}}</body></html>" },
.{ "source/templates/blog.html", "<html>{{head}}<body>{{nav}}<h1>{{post_title}}</h1><p>{{post_date_excerpt}}</p>{{post_content}}{{foot}}</body></html>" },
.{ "source/templates/404.html", "<html>{{head}}<body>{{nav}}<h1>404</h1>{{foot}}</body></html>" },
.{ "source/blogs/p1.md", "---\ntitle: First Post\ndate: 2026-07-09\nexcerpt: It's \"quoted\" <b>\n---\n\n## Hi\n\nDon't <script>alert(1)</script> go.\n" },
.{ "source/blogs-i18n/vi/p1.md", "---\ntitle: Bài một\n---\n\n## Chào\n" },
.{ "source/pages/landing-pages/vi/a.html", "<html><title> Page A </title></html>" }, .{ "source/assets/css/x.css", "body{}" } };
pub const Fx = struct { ar: std.heap.ArenaAllocator, tmpz: std.testing.TmpDir, exez: []const u8, conf: []const u8, rela: []const u8, outr: []const u8, datr: []const u8,
pub fn init(self: *Fx, extra: []const u8) !void { self.tmpz = std.testing.tmpDir(.{}); self.ar = std.heap.ArenaAllocator.init(std.testing.allocator); const aa = self.ar.allocator(); const cwdz = try std.process.currentPathAlloc(std.testing.io, aa); self.exez = try std.fs.path.join(aa, &.{ cwdz, "zig-out", "bin", if (builtin.os.tag == .windows) "zz-zown-dcom.exe" else "zz-zown-dcom" }); self.rela = try std.fmt.allocPrint(aa, ".zig-cache/tmp/{s}", .{self.tmpz.sub_path}); const root = try std.fs.path.join(aa, &.{ cwdz, self.rela }); self.conf = try std.fs.path.join(aa, &.{ root, "aa-conf-main.json" }); self.outr = try std.fmt.allocPrint(aa, "{s}/out", .{self.rela}); self.datr = try std.fmt.allocPrint(aa, "{s}/data", .{self.rela}); for (FILES) |row| { const path = try std.fmt.allocPrint(aa, "{s}/{s}", .{ self.rela, row[0] }); if (std.fs.path.dirname(path)) |dirz| try std.Io.Dir.cwd().createDirPath(std.testing.io, dirz); try std.Io.Dir.cwd().writeFile(std.testing.io, .{ .sub_path = path, .data = row[1] }); } try self.confSet(extra); }
pub fn confSet(self: *Fx, extra: []const u8) !void { const aa = self.ar.allocator(); const root = try std.fs.path.join(aa, &.{ std.fs.path.dirname(self.conf).? }); const qdat = try std.json.Stringify.valueAlloc(aa, try std.fs.path.join(aa, &.{ root, "data" }), .{}); const qsec = try std.json.Stringify.valueAlloc(aa, try std.fs.path.join(aa, &.{ root, "secr" }), .{}); const text = try std.fmt.allocPrint(aa, "{{\"data_dirz_wind\":{s},\"data_dirz_unix\":{s},\"secr_dirz_wind\":{s},\"secr_dirz_unix\":{s},\"pags_api_urlz\":\"http://127.0.0.1:9\",\"pags_tokn_envz\":\"TE_NOPE_TOKN\",\"pags_acct_envz\":\"TE_NOPE_ACCT\"{s}}}", .{ qdat, qdat, qsec, qsec, extra }); try std.Io.Dir.cwd().writeFile(std.testing.io, .{ .sub_path = try std.fmt.allocPrint(aa, "{s}/aa-conf-main.json", .{self.rela}), .data = text }); }
pub fn fini(self: *Fx) void { self.ar.deinit(); self.tmpz.cleanup(); }
pub fn exec(self: *Fx, args: []const []const u8, withc: bool) !Resu { const aa = self.ar.allocator(); var argv: std.ArrayList([]const u8) = .empty; try argv.append(aa, self.exez); try argv.appendSlice(aa, args); if (withc) { try argv.append(aa, "--conf"); try argv.append(aa, self.conf); } const res = try std.process.run(aa, std.testing.io, .{ .argv = argv.items }); const code: u8 = switch (res.term) { .exited => |cc| cc, else => 255 }; return .{ .code = code, .outp = res.stdout, .errz = res.stderr }; }
pub fn run(self: *Fx, args: []const []const u8) !Resu { return self.exec(args, true); }
pub fn runRaw(self: *Fx, args: []const []const u8) !Resu { return self.exec(args, false); }
pub fn outp(self: *Fx, args: []const []const u8) !Resu { const aa = self.ar.allocator(); var full: std.ArrayList([]const u8) = .empty; try full.appendSlice(aa, args); try full.append(aa, "--out"); try full.append(aa, try std.fs.path.join(aa, &.{ std.fs.path.dirname(self.conf).?, "out" })); return self.exec(full.items, true); }
pub fn read(self: *Fx, rela: []const u8) ![]const u8 { const aa = self.ar.allocator(); const path = try std.fmt.allocPrint(aa, "{s}/{s}", .{ self.outr, rela }); return std.Io.Dir.cwd().readFileAlloc(std.testing.io, path, aa, .limited(1 << 22)); }
pub fn have(self: *Fx, rela: []const u8) bool { const aa = self.ar.allocator(); const path = std.fmt.allocPrint(aa, "{s}/{s}", .{ self.outr, rela }) catch return false; _ = std.Io.Dir.cwd().statFile(std.testing.io, path, .{}) catch return false; return true; }
pub fn json(self: *Fx, text: []const u8) !std.json.Value { return std.json.parseFromSliceLeaky(std.json.Value, self.ar.allocator(), std.mem.trim(u8, text, " \r\n"), .{}); } };
pub fn has(text: []const u8, part: []const u8) bool { return std.mem.find(u8, text, part) != null; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
