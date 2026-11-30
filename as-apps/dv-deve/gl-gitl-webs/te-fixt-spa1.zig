// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Mock GitLab pages, part 1: account, access, settings, money, help (paths match ut-loca-pack)
// Flo: Spec rows (path, title, boxes, combos, buttons "label=>result text") > rendered by te-fixt-spec
// I/O: none (constants) > []Spec (project path is acme/demo; every combo also offers "o", buttons "T" "u1" "/u" stand for list rows)
// ===================================================================
const t = @import("te-fixt-type.zig"); const Spec = t.Spec;
pub const SPECS = [_]Spec{
.{ .path = "/users/sign_up", .pre = false, .title = "Create your account", .boxes = &.{ .{ .lab = "First name" }, .{ .lab = "Last name" }, .{ .lab = "Username" }, .{ .lab = "Email" }, .{ .lab = "Password" } }, .btns = &.{"Register=>Check your email: confirmation email sent"} },
.{ .path = "/users/sign_in", .pre = false, .title = "Sign in to GitLab", .boxes = &.{ .{ .lab = "Username or primary email" }, .{ .lab = "Password" } }, .btns = &.{ "Sign in=>Welcome to GitLab: Dashboard Your work", "Forgot your password?=>Reset your password" } },
.{ .path = "/users/password/new", .pre = false, .title = "Forgot your password", .boxes = &.{.{ .lab = "Email" }}, .btns = &.{"Reset password=>Password reset: you will receive an email with reset instructions"} },
.{ .path = "/users/confirmation/new", .pre = false, .title = "Resend confirmation instructions", .boxes = &.{.{ .lab = "Email" }}, .btns = &.{"Resend=>Check your email: confirmation email sent"} },
.{ .path = "/", .pre = false, .title = "Welcome to GitLab Dashboard Your work Documentation", .btns = &.{ "User menu", "Sign out=>Sign in to GitLab", "Explore" }, .boxes = &.{.{ .lab = "Search GitLab Docs" }}, .links = &.{ .{ .href = "/explore", .lab = "Explore page", .text = "Explore" }, .{ .href = "/dashboard/projects?x=1", .lab = "Projects page", .text = "Projects" }, .{ .href = "/users/sign_out", .lab = "Exit page", .text = "Exit" }, .{ .href = "https://other.example/x", .lab = "Outside", .text = "Outside" } } },
.{ .path = "/-/user_settings/profile", .pre = false, .title = "Public avatar Main settings Edit profile", .file = true, .boxes = &.{ .{ .lab = "Full name" }, .{ .lab = "Bio" }, .{ .lab = "What's your status?" } }, .btns = &.{ "Update profile settings=>Profile updated successfully", "Set status", "Save status=>Status updated" } },
.{ .path = "/-/user_settings/account", .pre = false, .title = "Account Change username Delete account", .boxes = &.{ .{ .lab = "Username" }, .{ .lab = "Current password" } }, .btns = &.{ "Update username", "Yes, change username=>Username was changed: username updated", "Delete account" } },
.{ .path = "/-/user_settings/password/edit", .pre = false, .title = "Password", .boxes = &.{ .{ .lab = "Current password" }, .{ .lab = "New password" }, .{ .lab = "Confirm password" } }, .btns = &.{"Save password=>Password saved: updated successfully"} },
.{ .path = "/-/user_settings/two_factor_auth", .pre = false, .title = "Two-Factor Authentication", .boxes = &.{.{ .lab = "Current password" }}, .btns = &.{ "Enable two-factor authentication=>Scan the QR code", "Disable two-factor authentication", "Confirm disable=>Two-factor authentication disabled" } },
.{ .path = "/-/user_settings/emails", .pre = false, .title = "Email addresses Emails", .boxes = &.{.{ .lab = "Email" }}, .btns = &.{ "Add email address=>Email was added: added", "T", "Delete email", "Yes, delete=>Email removed: deleted" } },
.{ .path = "/-/user_settings/preferences", .pre = false, .title = "Preferences Language Color theme", .combos = &.{ .{ .lab = "Language", .opts = &.{ "English", "o" } }, .{ .lab = "Color theme", .opts = &.{ "Dark", "o" } } }, .btns = &.{"Save changes=>Preferences saved: updated successfully"} },
.{ .path = "/-/user_settings/notifications", .pre = false, .title = "Notification settings", .combos = &.{.{ .lab = "Global notification level", .opts = &.{ "Mention", "o" } }} },
.{ .path = "/-/user_settings/active_sessions", .pre = false, .title = "Active Sessions", .btns = &.{ "T", "Revoke session", "Yes, revoke=>Session revoked" } },
.{ .path = "/-/user_settings/authentication_log", .pre = false, .title = "Authentication log" },
.{ .path = "/-/user_settings/applications", .pre = false, .title = "Applications Your applications", .boxes = &.{ .{ .lab = "Name" }, .{ .lab = "Redirect URI" } }, .btns = &.{ "Add new application", "Save application=>Application created: application was created" } },
.{ .path = "/-/user_settings/personal_access_tokens", .pre = false, .title = "Personal access tokens", .boxes = &.{ .{ .lab = "Token name" }, .{ .lab = "Expiration date" } }, .btns = &.{ "Add new token", "o", "Create personal access token=>Token created: Your new personal access token", "T", "Revoke token", "Yes, revoke=>Token revoked: token has been revoked" } },
.{ .path = "/-/user_settings/ssh_keys", .pre = false, .title = "SSH Keys", .boxes = &.{ .{ .lab = "Key" }, .{ .lab = "Title" } }, .btns = &.{ "Add key=>Key added: key was added", "Copy key", "T", "Delete key", "Yes, delete=>Key removed: deleted" } },
.{ .path = "/-/user_settings/gpg_keys", .pre = false, .title = "GPG Keys", .boxes = &.{.{ .lab = "Key" }}, .btns = &.{"Add key=>Key added: key was added"} },
.{ .path = "/acme/demo/-/settings/repository", .pre = false, .title = "Repository settings Deploy keys", .boxes = &.{ .{ .lab = "Name" }, .{ .lab = "Title" }, .{ .lab = "Key" }, .{ .lab = "Branch" } }, .btns = &.{ "Create deploy token=>Token created: Your new deploy token", "Add key=>Key added: key was added", "Protect branch=>Branch protected: protected" } },
.{ .path = "/acme/demo/-/settings/access_tokens", .pre = false, .title = "Project access tokens", .boxes = &.{.{ .lab = "Name" }}, .combos = &.{.{ .lab = "Select a role", .opts = &.{ "Developer", "o" } }}, .btns = &.{"Create project access token=>Token created: Your new project access token"} },
.{ .path = "/acme/demo/-/project_members", .pre = false, .title = "Project members", .boxes = &.{.{ .lab = "Username or email address" }}, .combos = &.{.{ .lab = "Select a role", .opts = &.{ "Developer", "o" } }}, .btns = &.{ "Invite member=>Member invited: invited", "u1", "Update role=>Role saved: updated successfully", "Remove member", "Yes, delete=>Removed: deleted" } },
.{ .path = "/groups/acme/demo/-/group_members", .pre = false, .title = "Group members", .boxes = &.{.{ .lab = "Username or email address" }}, .combos = &.{.{ .lab = "Select a role", .opts = &.{ "Developer", "o" } }}, .btns = &.{"Invite member=>Member invited: invited"} },
.{ .path = "/acme/demo/-/hooks", .pre = false, .title = "Webhooks", .boxes = &.{.{ .lab = "URL" }}, .btns = &.{ "Add webhook=>Webhook created: webhook was created", "/u", "Delete webhook", "Yes, delete=>Removed: deleted" } },
.{ .path = "/groups/acme/demo/-/billings", .pre = false, .title = "Billing Subscription Plan Invoices Billing history", .btns = &.{ "Add payment method", "Upgrade to Premium", "Cancel subscription" } },
.{ .path = "/-/trials/new", .pre = false, .title = "Start your free trial" },
.{ .path = "/help", .pre = false, .title = "GitLab Help" },
.{ .path = "/hc/en-us/requests/new", .pre = false, .title = "Submit a request", .boxes = &.{ .{ .lab = "Subject" }, .{ .lab = "Description" } }, .btns = &.{"Submit=>Thank you: request was submitted"} },
.{ .path = "/popup/", .title = "Popup page", .btns = &.{"Do thing"}, .popup = true },
.{ .path = "/toggle/", .title = "Toggles", .togs = &.{ "Notifications", "Sounds" } },
.{ .path = "/fixture/upload", .pre = false, .title = "Upload", .file = true },
.{ .path = "/fixture/form", .pre = false, .title = "Form", .boxes = &.{.{ .lab = "Name", .init = "Old Name" }}, .btns = &.{"Create"} },
.{ .path = "/support", .pre = false, .title = "Support", .boxes = &.{.{ .lab = "Message" }}, .btns = &.{"Send"} },
};
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
