# =====================================================================
# Des: Stop the NLLB-200 translate server (silent) - kills any process on 8000
# Run: powershell -NoProfile -ExecutionPolicy Bypass -File ~/zz-base-home/as-apps/ws-webs/aa-zown-dcom/funcs/02-server-trans-stop.ps1

# =====================================================================

$ErrorActionPreference = 'SilentlyContinue'

$pids = (Get-NetTCPConnection -LocalPort 8000 -State Listen).OwningProcess | Sort-Object -Unique
foreach ($procId in $pids) { if ($procId) { Stop-Process -Id $procId -Force } }
