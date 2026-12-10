# =====================================================================
# Des: Kill port 8000, then start the NLLB-200 translate server HIDDEN (silent).
#      No window. Model takes ~20-30s to load; wait ~30s before translating, or
#      test readiness: curl http://127.0.0.1:8000/  (no response yet = still loading).
# Run: powershell -NoProfile -ExecutionPolicy Bypass -File ~/zz-base-home/as-apps/ws-webs/zz-zown-dcom/funcs/02-server-trans-start.ps1 -NllbDir <folder of the translate-local-nllb-200 app> [-EnvDir C:\nllb-env]

# =====================================================================

param([Parameter(Mandatory = $true)][string]$NllbDir, [string]$EnvDir = 'C:\nllb-env')

$ErrorActionPreference = 'SilentlyContinue'

$nllb = $NllbDir
$port = 8000

# --- 1. Kill anything already on port 8000 ---------------------------
$pids = (Get-NetTCPConnection -LocalPort $port -State Listen).OwningProcess | Sort-Object -Unique
foreach ($procId in $pids) {
  if ($procId) {
    Stop-Process -Id $procId -Force
    Write-Host "  killed PID $procId on port $port"
  }
}

# --- 2. Start NLLB uvicorn HIDDEN (no window) ------------------------
# activate venv, cd to project, run uvicorn - runs detached in the background
$cmd = '"' + $EnvDir + '\Scripts\activate.bat" && cd /d "' + $nllb + '" && uvicorn server:app --host 127.0.0.1 --port 8000'
Start-Process -WindowStyle Hidden -FilePath 'cmd.exe' -ArgumentList '/c', $cmd

Write-Host "  NLLB starting in background -> http://127.0.0.1:8000/"
Write-Host "  Wait ~30s for the model to load before translating."
