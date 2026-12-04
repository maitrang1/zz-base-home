// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Build the contact form markup
// Flo: mode (form-check worker listed > post; else contact.email set > mail; else off) > texts of this lang > one <form> with the status texts as data-* for main.js
// I/O: Bld (site config, i18n, target), lang > html string ("" when the site has no way to receive a message)
// ===================================================================
pub const std = @import("std");
pub const bc = @import("bu-buil-ctxz.zig");
pub const he = @import("ec-html-esca.zig");
pub const Mode = enum { post, mail, off };
pub const Text = struct {
message: []const u8,
email: []const u8,
send: []const u8,
sending: []const u8,
sent: []const u8,
saved: []const u8,
bad_email: []const u8,
bad_message: []const u8,
fail: []const u8,
opening: []const u8,
};
pub fn modeOf(b: *const bc.Bld) Mode {
const cf = std.mem.eql(u8, b.target, "pages") or std.mem.eql(u8, b.target, "workers");
if (cf) for (b.site.workers.names) |n| if (std.mem.eql(u8, n, "form-check")) return .post;
return if (b.site.contact.email.len > 0) .mail else .off;
}
pub fn attr(a: std.mem.Allocator, o: *std.ArrayListUnmanaged(u8), k: []const u8, v: []const u8) !void {
try o.appendSlice(a, " ");
try o.appendSlice(a, k);
try o.appendSlice(a, "=\"");
try he.put(a, o, v);
try o.append(a, '"');
}
pub fn build(a: std.mem.Allocator, mode: Mode, email: []const u8, t: Text) ![]u8 {
var o: std.ArrayListUnmanaged(u8) = .empty;
if (mode == .off) return o.toOwnedSlice(a);
try o.appendSlice(a, "<form class=\"k-form\" method=\"post\" novalidate");
if (mode == .post) {
try attr(a, &o, "data-mode", "post");
try attr(a, &o, "action", "/api/form");
} else {
try attr(a, &o, "data-mode", "mail");
try attr(a, &o, "data-mail", email);
try o.appendSlice(a, " enctype=\"text/plain\"");
try o.appendSlice(a, " action=\"mailto:");
try he.put(a, &o, email);
try o.append(a, '"');
}
try attr(a, &o, "data-sending", t.sending);
try attr(a, &o, "data-sent", t.sent);
try attr(a, &o, "data-saved", t.saved);
try attr(a, &o, "data-bad-email", t.bad_email);
try attr(a, &o, "data-bad-message", t.bad_message);
try attr(a, &o, "data-fail", t.fail);
try attr(a, &o, "data-opening", t.opening);
try o.appendSlice(a, "><textarea name=\"message\" rows=\"2\" maxlength=\"5000\" required");
try attr(a, &o, "placeholder", t.message);
try attr(a, &o, "aria-label", t.message);
try o.appendSlice(a, "></textarea><div class=\"k-form-row\"><input type=\"email\" name=\"email\" maxlength=\"200\" autocomplete=\"email\" required");
try attr(a, &o, "placeholder", t.email);
try attr(a, &o, "aria-label", t.email);
try o.appendSlice(a, "><button type=\"submit\" class=\"k-form-send\">");
try he.put(a, &o, t.send);
try o.appendSlice(a, "</button></div>");
if (mode == .post) try o.appendSlice(a, "<input type=\"text\" name=\"website\" class=\"k-hp\" tabindex=\"-1\" autocomplete=\"off\" aria-hidden=\"true\">");
try o.appendSlice(a, "<p class=\"k-form-note\" role=\"status\" hidden></p></form>");
return o.toOwnedSlice(a);
}
pub fn html(b: *bc.Bld, lang: []const u8) ![]const u8 {
const m = modeOf(b);
return build(b.a, m, b.site.contact.email, .{
.message = b.i18n.get(lang, "form.message") orelse "Message",
.email = b.i18n.get(lang, "form.email") orelse "Your email",
.send = b.i18n.get(lang, "form.send") orelse "Send",
.sending = b.i18n.get(lang, "form.sending") orelse "Sending...",
.sent = b.i18n.get(lang, "form.sent") orelse "Sent! We will reply by email.",
.saved = b.i18n.get(lang, "form.saved") orelse "Saved. We will send it when your connection is back.",
.bad_email = b.i18n.get(lang, "form.bad_email") orelse "Please enter a valid email.",
.bad_message = b.i18n.get(lang, "form.bad_message") orelse "Please write a message.",
.fail = b.i18n.get(lang, "form.fail") orelse "Could not send. Please try again.",
.opening = b.i18n.get(lang, "form.opening") orelse "Opening your email app...",
});
}
pub const T = Text{ .message = "Message", .email = "Your email", .send = "Send", .sending = "S", .sent = "OK", .saved = "Q", .bad_email = "BE", .bad_message = "BM", .fail = "F", .opening = "O" };
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
