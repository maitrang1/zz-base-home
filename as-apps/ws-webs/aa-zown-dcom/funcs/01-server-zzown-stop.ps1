# =====================================================================
# Des: Stop both local servers (silent) - kills any process on 4100 + 4101
# Run: powershell -NoProfile -ExecutionPolicy Bypass -File ~/zz-base-home/as-apps/ws-webs/aa-zown-dcom/funcs/01-server-zzown-stop.ps1
# =====================================================================

$ErrorActionPreference = 'SilentlyContinue'

foreach ($port in @(4100, 4101)) {
  $pids = (Get-NetTCPConnection -LocalPort $port -State Listen).OwningProcess | Sort-Object -Unique
  foreach ($procId in $pids) { if ($procId) { Stop-Process -Id $procId -Force } }
}
