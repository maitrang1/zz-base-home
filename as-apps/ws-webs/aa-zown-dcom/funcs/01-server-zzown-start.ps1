# =====================================================================
# Des: Kill ports 4100 + 4101, then start both local servers in background
#      4100 -> npx serve     (static files, no worker)
#      4101 -> wrangler dev  (runs _worker.js: real geo cookie + lang redirect)
# Run: powershell -NoProfile -ExecutionPolicy Bypass -File ~/zz-base-home/as-apps/ws-webs/aa-zown-dcom/funcs/01-server-zzown-start.ps1 [-DeployDir <built site folder>]   (no Node: `aa-zown-dcom serve` replaces 4100)
#      4100 = static (npx serve) · 4101 = worker (wrangler dev: geo + lang)
#      Silent + hidden. Re-run to restart clean. Stop: 01-server-zzown-stop.ps1
# =====================================================================

param([string]$DeployDir = 'E:\.zz-base-home-tena\as-apps\ws-webs\aa-zown-dcom\deploy')

$ErrorActionPreference = 'SilentlyContinue'

$deploy = $DeployDir
$ports  = @(4100, 4101)

# --- 1. Kill anything already on these ports -------------------------
foreach ($port in $ports) {
  $pids = (Get-NetTCPConnection -LocalPort $port -State Listen).OwningProcess | Sort-Object -Unique
  foreach ($procId in $pids) { if ($procId) { Stop-Process -Id $procId -Force } }
}

# --- 2. Start both servers, hidden + detached ------------------------
Start-Process -WindowStyle Hidden -FilePath 'cmd.exe' -ArgumentList '/c', "npx serve `"$deploy`" -p 4100"
Start-Process -WindowStyle Hidden -FilePath 'cmd.exe' -ArgumentList '/c', "npx wrangler pages dev `"$deploy`" --port 4101"
