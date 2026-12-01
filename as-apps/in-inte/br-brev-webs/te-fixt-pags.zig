// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Data rows of the mock Brevo pages (one row per page)
// Flo: Spec rows (path, title words, buttons, boxes, combos, toggles) > te-fixt-spec renders them to HTML
// I/O: none (constants) > []Spec (the title words are what the jobs expect to see)
// ===================================================================
const typ = @import("te-fixt-type.zig"); const Spec = typ.Spec; const Link = typ.Link; const Box = typ.Box; const Combo = typ.Combo;
const HL: []const Link = &.{ .{ .href = "/camp/listing", .lab = "Campaigns page", .text = "Campaigns" }, .{ .href = "/settings/keys/api?x=1", .lab = "API keys page", .text = "API keys" }, .{ .href = "/logout", .lab = "Exit page", .text = "Exit" }, .{ .href = "https://other.example/x", .lab = "Outside", .text = "Outside" } };
const DEL = "Delete this item? This cannot be undone. Are you sure";
pub const PAGES = [_]Spec{
.{ .path = "/account/register", .pre = false, .title = "Sign Up Create your account Terms of Service", .btns = &.{"Sign up free=>Create your account: Terms of Service, email"} },
.{ .path = "/login", .pre = false, .title = "Log in Welcome back", .boxes = &.{ .{ .lab = "Email address" }, .{ .lab = "Password" } }, .btns = &.{ "Log in=>Home Welcome", "Forgot your password?=>Reset your password Check your email" } },
.{ .path = "/", .pre = false, .title = "Home Welcome", .btns = &.{ "Account menu", "Log out=>Log in Welcome back" }, .links = HL },
.{ .path = "/contact/index", .pre = false, .title = "Contacts All contacts Contact details Contact information", .boxes = &.{ .{ .lab = "Search contacts" }, .{ .lab = "Contact email" } }, .combos = &.{.{ .lab = "Add to lists", .opts = &.{ "ci-list", "Newsletter" } }}, .btns = &.{ "Add a contact", "Save contact=>Contact added, Contact saved", "ci-friend@example.com", "Add to blocklist=>Contact blocklisted", "Remove from blocklist=>Contact unblocked", "Delete contact=>" ++ DEL, "Import contacts=>Choose your import file: Upload a file", "Export contacts=>Export your contacts: Choose the export" } },
.{ .path = "/contact/list", .pre = false, .title = "Lists Contact lists List details Contacts in this list", .boxes = &.{.{ .lab = "List name" }}, .btns = &.{ "Create a list", "Create list=>List created, List saved", "ci-list", "Rename list", "Delete list=>" ++ DEL } },
.{ .path = "/contact/segment", .pre = false, .title = "Segments Segment details Conditions", .btns = &.{"ci-seg"} },
.{ .path = "/contact/forms", .pre = false, .title = "Forms Subscription forms" },
.{ .path = "/contact/attributes", .pre = false, .title = "Attributes Contact attributes" },
.{ .path = "/camp/listing", .pre = false, .title = "Campaigns Email campaigns Campaign details Subject line Campaign report Opens and clicks", .boxes = &.{ .{ .lab = "Campaign name" }, .{ .lab = "Subject line" } }, .btns = &.{ "Create a campaign", "ci-camp", "Report", "Save campaign=>Campaign saved, Saved", "Rename campaign", "Duplicate=>Campaign saved, Saved", "Schedule=>Schedule your campaign: Ready to send", "Delete campaign=>" ++ DEL } },
.{ .path = "/camp/template", .pre = false, .title = "Templates Email templates Template details Template preview", .btns = &.{"ci-tpl"} },
.{ .path = "/automation/listing", .pre = false, .title = "Automations Workflows Workflow details Workflow steps", .btns = &.{ "ci-flow", "Activate=>Workflow updated, Saved", "Deactivate=>Workflow updated, Saved", "Delete workflow=>" ++ DEL } },
.{ .path = "/camp/sms", .pre = false, .title = "SMS campaigns SMS" },
.{ .path = "/camp/whatsapp", .pre = false, .title = "WhatsApp campaigns WhatsApp" },
.{ .path = "/conversations", .pre = false, .title = "Conversations Inbox" },
.{ .path = "/crm", .pre = false, .title = "CRM Deals" },
.{ .path = "/transactional/email/logs", .pre = false, .title = "Transactional email logs Email logs", .boxes = &.{.{ .lab = "Search logs" }} },
.{ .path = "/transactional/templates", .pre = false, .title = "Transactional templates Templates Template details Template preview", .btns = &.{"ci-tpl"} },
.{ .path = "/transactional/settings", .pre = false, .title = "Transactional settings Tracking" },
.{ .path = "/transactional/blocked", .pre = false, .title = "Blocked contacts Blocked domains" },
.{ .path = "/senders/list", .pre = false, .title = "Senders Your senders", .boxes = &.{ .{ .lab = "Sender name" }, .{ .lab = "Sender email" } }, .btns = &.{ "Add a sender", "Save sender=>Sender added, Check your email", "ci-sender@example.com", "Delete sender=>" ++ DEL } },
.{ .path = "/senders/domain/list", .pre = false, .title = "Domains Your domains Domain details DNS records", .boxes = &.{.{ .lab = "Domain name" }}, .btns = &.{ "Add a domain", "Save domain=>Domain added, Authenticate this domain", "ci.example.com", "Delete domain=>" ++ DEL } },
.{ .path = "/senders/ip/list", .pre = false, .title = "Dedicated IPs IP addresses" },
.{ .path = "/statistics/email", .pre = false, .title = "Statistics Email statistics" },
.{ .path = "/statistics/transactional", .pre = false, .title = "Transactional statistics Statistics" },
.{ .path = "/account/profile", .pre = false, .title = "Profile Personal information", .combos = &.{.{ .lab = "Time zone", .opts = &.{ "UTC", "Europe/Berlin" } }}, .btns = &.{"Save changes=>Changes saved, Saved"} },
.{ .path = "/account/company", .pre = false, .title = "Company Account information", .btns = &.{"Close account=>Close your account? Are you sure"} },
.{ .path = "/settings/users", .pre = false, .title = "Users Team members", .boxes = &.{.{ .lab = "User email" }}, .btns = &.{ "Add a user", "Send invitation=>Invitation sent, Invited", "ci-user@example.com", "Remove user=>" ++ DEL } },
.{ .path = "/account/notifications", .pre = false, .title = "Notifications Notification settings", .togs = &.{"Campaign sent"}, .btns = &.{"Save notifications=>Notifications saved, Saved"} },
.{ .path = "/account/security", .pre = false, .title = "Security Two-factor authentication" },
.{ .path = "/account/logs", .pre = false, .title = "Activity logs Account logs" },
.{ .path = "/settings/keys/api", .pre = false, .title = "API keys", .btns = &.{ "Generate a new API key=>API key name: Name your key", "ci-key", "Delete API key=>" ++ DEL } },
.{ .path = "/settings/keys/smtp", .pre = false, .title = "SMTP SMTP settings" },
.{ .path = "/settings/keys/webhook", .pre = false, .title = "Webhooks", .boxes = &.{.{ .lab = "Webhook URL" }}, .btns = &.{ "Add a new webhook", "Save webhook=>Webhook added, Saved", "https://ci.example/hook", "Delete webhook=>" ++ DEL } },
.{ .path = "/security/authorised_ips", .pre = false, .title = "Authorized IPs" },
.{ .path = "/billing/account/plan", .pre = false, .title = "Your plan Plan Subscription", .btns = &.{"Upgrade plan=>Choose your plan: Checkout, pay by hand"} },
.{ .path = "/billing/account", .pre = false, .title = "Billing Billing information" },
.{ .path = "/billing/account/invoices", .pre = false, .title = "Invoices Invoice history" },
.{ .path = "/docs", .pre = false, .title = "Documentation Developers" },
.{ .path = "/search", .pre = false, .title = "Search Search results" },
.{ .path = "/reference", .pre = false, .title = "API reference Brevo API" },
.{ .path = "/hc/en-us", .pre = false, .title = "How can we help? Help Center" },
.{ .path = "/hc/en-us/search", .pre = false, .title = "Search Search results" },
.{ .path = "/hc/en-us/articles/208580669", .pre = false, .title = "limits of the Free plan Free plan" },
};
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
