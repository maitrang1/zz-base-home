// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Data-driven mock Azure DevOps pages: spec rows become HTML
// Flo: Spec (path, buttons, boxes, combos, toggles) > render HTML with role + aria-label > clicks record to /_rec and show a result line (label=>result)
// I/O: path string (caller) > Spec pointer or null; render(spec) > HTML bytes (caller frees)
// ===================================================================
const std = @import("std");
pub const Box = struct { lab: []const u8, init: []const u8 = "" };
pub const Combo = struct { lab: []const u8, opts: []const []const u8 };
pub const Hov = struct { lab: []const u8, items: []const []const u8 };
pub const Item = struct { name: []const u8, btns: []const []const u8 = &.{}, box: []const u8 = "" };
pub const Link = struct { href: []const u8, lab: []const u8, text: []const u8 };
pub const Spec = struct { path: []const u8, pre: bool = true, title: []const u8, btns: []const []const u8 = &.{}, boxes: []const Box = &.{}, combos: []const Combo = &.{}, togs: []const []const u8 = &.{}, hovs: []const Hov = &.{}, items: []const Item = &.{}, links: []const Link = &.{}, popup: bool = false, file: bool = false };
pub const SPECS = [_]Spec{
.{ .path = "/_signin", .pre = false, .title = "Sign in to Azure DevOps", .boxes = &.{ .{ .lab = "Email, phone, or Skype" }, .{ .lab = "Password" } }, .btns = &.{ "Next", "Sign in=>Projects Home", "Yes" } },
.{ .path = "/_signout", .pre = false, .title = "Sign out", .btns = &.{"Sign out=>Sign in to Azure DevOps"} },
.{ .path = "/", .pre = false, .title = "Projects Home Azure DevOps Docs Documentation", .btns = &.{ "Profile", "Sign out=>Sign in to Azure DevOps" }, .boxes = &.{ .{ .lab = "Search" }, .{ .lab = "Search Azure DevOps Docs" } }, .links = &.{ .{ .href = "/ci-org/_settings/billing", .lab = "Billing page", .text = "Billing" }, .{ .href = "/ci-org/_settings/users", .lab = "Users page", .text = "Users" }, .{ .href = "/_signout", .lab = "Exit page", .text = "Exit" }, .{ .href = "https://other.example/x", .lab = "Outside", .text = "Outside" } } },
.{ .path = "/dashboard", .title = "Dashboard Welcome" },
.{ .path = "/me", .pre = false, .title = "Profile Personal info Azure DevOps Organizations", .btns = &.{"New organization=>Get started with Azure DevOps"} },
.{ .path = "/ci-org/_usersSettings/preferences", .pre = false, .title = "Preferences User settings", .combos = &.{.{ .lab = "Theme", .opts = &.{ "Light", "Dark" } }}, .btns = &.{"Save=>Preferences saved"} },
.{ .path = "/ci-org/_usersSettings/notifications", .pre = false, .title = "Notifications Notification settings", .togs = &.{"Email notifications"} },
.{ .path = "/ci-org/_usersSettings/tokens", .pre = false, .title = "Personal Access Tokens", .boxes = &.{.{ .lab = "Name" }}, .btns = &.{ "New Token", "Create=>Success! Make sure to copy your personal access token", "Revoke", "Confirm=>Token revoked, removed" } },
.{ .path = "/ci-org/_usersSettings/keys", .pre = false, .title = "SSH Public Keys", .boxes = &.{ .{ .lab = "Description" }, .{ .lab = "Public Key Data" } }, .btns = &.{ "New Key", "Add=>Key added: SSH key added", "Delete", "Confirm=>Key deleted, removed" } },
.{ .path = "/ci-org/_usersSettings/authorizations", .pre = false, .title = "Authorizations", .btns = &.{ "Revoke", "Confirm=>Access revoked" } },
.{ .path = "/ci-org/_settings/organizationOverview", .pre = false, .title = "Overview Organization settings", .boxes = &.{.{ .lab = "Organization name", .init = "ci-org" }}, .btns = &.{ "Save=>Organization renamed", "Delete organization=>Type the organization name to confirm: permanently delete this organization" } },
.{ .path = "/ci-org/_settings/organizationPolicy", .pre = false, .title = "Policies Security policies" },
.{ .path = "/ci-org/_settings/audit", .pre = false, .title = "Auditing Audit log" },
.{ .path = "/ci-org/_settings/extensions", .pre = false, .title = "Extensions Installed" },
.{ .path = "/ci-org/_settings/groups", .pre = false, .title = "Permissions Groups" },
.{ .path = "/ci-org/_settings/users", .pre = false, .title = "Users", .boxes = &.{ .{ .lab = "Users or service principals" }, .{ .lab = "Filter by name or email" } }, .btns = &.{ "Add new users", "Add=>User added", "More actions", "Delete", "Delete user=>User removed" } },
.{ .path = "/ci-org/_settings/billing", .pre = false, .title = "Billing Billing and licensing", .btns = &.{"Set up billing=>Select an Azure subscription to continue"} },
.{ .path = "/ci-org/_settings/buildqueue", .pre = false, .title = "Parallel jobs Parallel CI/CD jobs" },
.{ .path = "/ci-org", .pre = false, .title = "Projects", .boxes = &.{ .{ .lab = "Project name" }, .{ .lab = "Description" } }, .combos = &.{.{ .lab = "Visibility", .opts = &.{ "Private", "Public" } }}, .btns = &.{ "New project", "Create=>Project created: your project has been created" } },
.{ .path = "/ci-org/ci-proj", .pre = false, .title = "Summary About this project" },
.{ .path = "/ci-org/ci-proj/_settings/projectOverview", .pre = false, .title = "Overview Project details", .boxes = &.{.{ .lab = "Project name", .init = "ci-proj" }}, .combos = &.{.{ .lab = "Visibility", .opts = &.{ "Private", "Public" } }}, .btns = &.{ "Save=>Project updated", "Delete=>Type the project name to confirm: permanently delete this project" } },
.{ .path = "/ci-org/ci-proj/_settings/teams", .pre = false, .title = "Teams", .boxes = &.{.{ .lab = "Team name" }}, .btns = &.{ "New team", "Create=>Team created" } },
.{ .path = "/ci-org/ci-proj/_settings/permissions", .pre = false, .title = "Project permissions Permissions" },
.{ .path = "/ci-org/ci-proj/_settings/repositories", .pre = false, .title = "Repositories Branch policies Policies", .boxes = &.{.{ .lab = "Repository name" }}, .btns = &.{ "New repository", "Create=>Repository created", "Rename repository", "Rename=>Repository renamed", "Delete repository=>Type the repository name to confirm: permanently delete this repository" } },
.{ .path = "/ci-org/ci-proj/_git/demo", .pre = false, .title = "Files Clone" },
.{ .path = "/ci-org/ci-proj/_git/demo/branches", .pre = false, .title = "Branches" },
.{ .path = "/ci-org/ci-proj/_git/demo/commits", .pre = false, .title = "Commits History" },
.{ .path = "/ci-org/ci-proj/_git/demo/tags", .pre = false, .title = "Tags" },
.{ .path = "/ci-org/ci-proj/_git/demo/pullrequests", .pre = false, .title = "Pull requests" },
.{ .path = "/ci-org/ci-proj/_git/demo/pullrequestcreate", .pre = false, .title = "New pull request", .boxes = &.{ .{ .lab = "Title" }, .{ .lab = "Description" } }, .btns = &.{"Create=>Pull request created"} },
.{ .path = "/ci-org/ci-proj/_git/demo/pullrequest/7", .pre = false, .title = "Overview Updates", .boxes = &.{.{ .lab = "Write a comment" }}, .btns = &.{ "Comment=>Comment added", "Approve=>You approved", "Complete", "Complete merge=>Pull request completed: merged", "Abandon", "Abandon pull request=>Pull request abandoned" } },
.{ .path = "/ci-org/ci-proj/_workitems/recentlyupdated", .pre = false, .title = "Work Items Recently updated" },
.{ .path = "/ci-org/ci-proj/_workitems/create/Task", .pre = false, .title = "New Task", .boxes = &.{ .{ .lab = "Enter title" }, .{ .lab = "Description" } }, .btns = &.{"Save=>Work item saved"} },
.{ .path = "/ci-org/ci-proj/_workitems/create/7", .pre = false, .title = "New Task", .boxes = &.{ .{ .lab = "Enter title" }, .{ .lab = "Description" } }, .btns = &.{"Save=>Work item saved"} },
.{ .path = "/ci-org/ci-proj/_workitems/edit/7", .pre = false, .title = "Discussion Related Work", .boxes = &.{.{ .lab = "Add a comment" }}, .combos = &.{.{ .lab = "State", .opts = &.{ "New", "Active", "Done" } }}, .btns = &.{ "Save=>Saved: work item saved", "Add comment=>Comment posted" } },
.{ .path = "/ci-org/ci-proj/_boards", .pre = false, .title = "Boards" },
.{ .path = "/ci-org/ci-proj/_backlogs", .pre = false, .title = "Backlogs" },
.{ .path = "/ci-org/ci-proj/_sprints", .pre = false, .title = "Sprints" },
.{ .path = "/ci-org/ci-proj/_queries", .pre = false, .title = "Queries" },
.{ .path = "/ci-org/ci-proj/_build", .pre = false, .title = "Pipelines", .btns = &.{ "Run pipeline", "Run=>Run started: queued", "New pipeline=>Where is your code?" } },
.{ .path = "/ci-org/ci-proj/_build/results", .pre = false, .title = "Summary Logs", .btns = &.{ "Cancel", "Yes=>Run canceling: canceled" } },
.{ .path = "/ci-org/ci-proj/_environments", .pre = false, .title = "Environments" },
.{ .path = "/ci-org/ci-proj/_library", .pre = false, .title = "Library Variable groups" },
.{ .path = "/ci-org/ci-proj/_release", .pre = false, .title = "Releases" },
.{ .path = "/ci-org/ci-proj/_artifacts", .pre = false, .title = "Artifacts" },
.{ .path = "/ci-org/ci-proj/_testPlans", .pre = false, .title = "Test Plans" },
.{ .path = "/ci-org/ci-proj/_wiki", .pre = false, .title = "Wiki" },
.{ .path = "/ci-org/ci-proj/_dashboards", .pre = false, .title = "Dashboards" },
.{ .path = "/ci-org/_search", .pre = false, .title = "Search Results" },
.{ .path = "/azure/devops/", .pre = false, .title = "Azure DevOps documentation Docs", .boxes = &.{.{ .lab = "Search" }} },
.{ .path = "/report", .pre = false, .title = "Report a problem", .boxes = &.{ .{ .lab = "Title" }, .{ .lab = "Description" } }, .btns = &.{"Submit=>Thank you: submitted"} },
.{ .path = "/ci-org/_upload", .pre = false, .title = "Upload", .file = true },
.{ .path = "/popup/", .title = "Popup page", .btns = &.{"Do thing"}, .popup = true },
.{ .path = "/toggle/", .title = "Toggles", .togs = &.{ "Notifications", "Sounds" } },
};
pub fn find(path: []const u8) ?*const Spec { for (&SPECS) |*sp| { if (sp.pre) { if (std.mem.startsWith(u8, path, sp.path)) return sp; } else if (std.mem.eql(u8, path, sp.path)) return sp; } return null; }
const HEAD = "<!DOCTYPE html><html><head><meta charset=\"utf-8\"><title>fixture</title></head><body><script>function rec(k,t){fetch('/_rec?k='+k+'&t='+encodeURIComponent(t))}function vals(){return Array.from(document.querySelectorAll('[data-box]')).map(function(b){return b.innerText||''}).join('|')}function act(b){var l=b.getAttribute('aria-label');rec('btn',l+'|'+vals());var o=b.getAttribute('data-out');var p=document.createElement('p');p.textContent=o||('Done: '+l);document.body.appendChild(p)}function item(b){var l=b.getAttribute('aria-label');rec('item',l+'@'+b.parentNode.getAttribute('aria-label'));b.parentNode.remove()}document.addEventListener('keydown',function(e){var t=e.target;if(e.key==='Enter'&&t.getAttribute&&t.getAttribute('data-box')){e.preventDefault();var x=t.innerText.trim();rec('key',t.getAttribute('aria-label')+'='+x);var p=document.createElement('p');p.textContent=x;document.body.appendChild(p)}})</script>";
fn put(out: *std.ArrayList(u8), allo: std.mem.Allocator, comptime fmtz: []const u8, args: anytype) !void { const txt = try std.fmt.allocPrint(allo, fmtz, args); defer allo.free(txt); try out.appendSlice(allo, txt); }
pub fn render(allo: std.mem.Allocator, sp: *const Spec) ![]u8 { var out: std.ArrayList(u8) = .empty; errdefer out.deinit(allo); try out.appendSlice(allo, HEAD); try put(&out, allo, "<h1>{s}</h1>", .{sp.title}); if (sp.popup) try out.appendSlice(allo, "<div role=\"dialog\" id=\"pp\"><p>Welcome</p><div role=\"button\" tabindex=\"0\" aria-label=\"Not now\" onclick=\"document.getElementById('pp').remove();rec('popup','closed')\">Not now</div></div>"); for (sp.btns) |raw| { const cut = std.mem.find(u8, raw, "=>"); const lab = if (cut) |ix| raw[0..ix] else raw; const res = if (cut) |ix| raw[ix + 2 ..] else ""; try put(&out, allo, "<div role=\"button\" tabindex=\"0\" aria-label=\"{s}\" data-out=\"{s}\" onclick=\"act(this)\">{s}</div>", .{ lab, res, lab }); } for (sp.boxes) |bx| try put(&out, allo, "<div role=\"textbox\" contenteditable=\"true\" data-box=\"1\" aria-label=\"{s}\">{s}</div>", .{ bx.lab, bx.init }); for (sp.combos) |cb| { try put(&out, allo, "<div role=\"combobox\" tabindex=\"0\" aria-label=\"{s}\" aria-expanded=\"false\" onclick=\"this.nextElementSibling.hidden=false\">{s}</div><div hidden>", .{ cb.lab, cb.lab }); for (cb.opts) |op| try put(&out, allo, "<div role=\"option\" tabindex=\"0\" aria-label=\"{s}\" onclick=\"rec('opt',this.parentNode.previousElementSibling.getAttribute('aria-label')+'='+this.getAttribute('aria-label'));this.parentNode.hidden=true\">{s}</div>", .{ op, op }); try out.appendSlice(allo, "</div>"); } for (sp.togs) |tg| try put(&out, allo, "<div role=\"checkbox\" tabindex=\"0\" aria-checked=\"false\" aria-label=\"{s}\" onclick=\"var on=this.getAttribute('aria-checked')!=='true';this.setAttribute('aria-checked',on);rec('tog',this.getAttribute('aria-label')+'='+(on?'on':'off'))\">{s}</div>", .{ tg, tg }); for (sp.hovs) |hv| { try put(&out, allo, "<div onmouseenter=\"this.lastElementChild.hidden=false\"><div role=\"button\" tabindex=\"0\" aria-label=\"{s}\">{s}</div><div hidden>", .{ hv.lab, hv.lab }); for (hv.items) |it| try put(&out, allo, "<div role=\"menuitem\" tabindex=\"0\" aria-label=\"{s}\" onclick=\"rec('hov','{s}>{s}')\">{s}</div>", .{ it, hv.lab, it, it }); try out.appendSlice(allo, "</div></div>"); } for (sp.items) |im| { try put(&out, allo, "<div role=\"article\" aria-label=\"{s}\"><span>{s}</span>", .{ im.name, im.name }); if (im.box.len > 0) try put(&out, allo, "<div role=\"textbox\" contenteditable=\"true\" data-box=\"1\" aria-label=\"{s}\"></div>", .{im.box}); for (im.btns) |lab| try put(&out, allo, "<div role=\"button\" tabindex=\"0\" aria-label=\"{s}\" onclick=\"item(this)\">{s}</div>", .{ lab, lab }); try out.appendSlice(allo, "</div>"); } for (sp.links) |lk| try put(&out, allo, "<a href=\"{s}\" aria-label=\"{s}\">{s}</a>", .{ lk.href, lk.lab, lk.text }); if (sp.file) try out.appendSlice(allo, "<input type=\"file\" aria-label=\"Upload\" onchange=\"rec('file',this.files.length)\">"); try out.appendSlice(allo, "</body></html>"); return out.toOwnedSlice(allo); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
