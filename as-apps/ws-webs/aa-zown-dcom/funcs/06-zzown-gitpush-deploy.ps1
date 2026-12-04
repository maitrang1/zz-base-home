# =====================================================================
# Des: Publish zzown - stage + commit + push zzown/, then deploy to Cloudflare.
#      Push must succeed first; if it fails, deploy is skipped (commit before deploy).
# Run: powershell -NoProfile -ExecutionPolicy Bypass -File ~/zz-base-home/as-apps/ws-webs/aa-zown-dcom/funcs/06-zzown-gitpush-deploy.ps1 -RepoDir <repo root> [-DeployDir <built site folder>]   (new way: the hub pushes, then `aa-zown-dcom depl --live`)
# =====================================================================

param([Parameter(Mandatory = $true)][string]$RepoDir, [string]$DeployDir = 'E:\.zz-base-home-tena\as-apps\ws-webs\aa-zown-dcom\deploy')

$ErrorActionPreference = 'Stop'

# --- 1. Git: stage + commit + push (only zzown/) ---------------------
Write-Host "`n-- git push --------------------------------"
git -C $RepoDir add -A as-apps/ws-webs/aa-zown-dcom/

# Commit only if something is staged - "nothing to commit" must NOT stop the script.
git -C $RepoDir diff --cached --quiet
if ($LASTEXITCODE -ne 0) {
  git -C $RepoDir commit -m "update"
} else {
  Write-Host "  (nothing new to commit - pushing any existing commits)"
}

git -C $RepoDir push origin main
if ($LASTEXITCODE -ne 0) {
  Write-Host "`n  PUSH FAILED - deploy skipped." -ForegroundColor Red
  exit 1
}

# --- 2. Cloudflare deploy (only if push succeeded) -------------------
Write-Host "`n-- cloudflare deploy -----------------------"
npx wrangler pages deploy $DeployDir --project-name=zzown --commit-dirty=true
if ($LASTEXITCODE -ne 0) {
  Write-Host "`n  DEPLOY FAILED." -ForegroundColor Red
  exit 1
}

Write-Host "`n  Done - pushed + deployed." -ForegroundColor Green
