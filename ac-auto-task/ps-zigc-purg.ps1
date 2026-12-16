# ===================================================================
# Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
# Des: Wipe a zig cache folder that grew past a size cap, so it cannot grow forever (Windows). Never a partial delete: zig does not recheck its manifests, a half-deleted cache breaks the next build
# Flo: skip if zig runs > read ZIG_LOCAL_CACHE_DIR + ZIG_GLOBAL_CACHE_DIR > refuse a path without zig-cache > a folder over -MaxMb loses every entry (-Live) or is only counted
# I/O: [-MaxMb N (default 4096)] [-Live] + env ZIG_LOCAL_CACHE_DIR, ZIG_GLOBAL_CACHE_DIR (user env fallback), ZIGC_PROC (process name, default zig) > one line "zigc wiped N MB" or "zigc kept N MB"; exit 0 ok or skip, 4 refused path
# Run: powershell -NoProfile -File "E:\zz-base-home\ac-auto-task\ps-zigc-purg.ps1" -Live
# ===================================================================
param([int]$MaxMb = 4096, [switch]$Live)
$ErrorActionPreference = 'Stop'
$proc = if ($env:ZIGC_PROC) { $env:ZIGC_PROC } else { 'zig' }
if (Get-Process -Name $proc -ErrorAction SilentlyContinue) { 'zigc busy skip'; exit 0 }
$dirs = @()
foreach ($n in 'ZIG_LOCAL_CACHE_DIR', 'ZIG_GLOBAL_CACHE_DIR') {
$v = [Environment]::GetEnvironmentVariable($n)
if (-not $v) { $v = [Environment]::GetEnvironmentVariable($n, 'User') }
if ($v) { $dirs += $v }
}
if ($dirs.Count -eq 0) { 'zigc no cache env skip'; exit 0 }
$wiped = 0; $kept = 0
foreach ($d in $dirs) {
if ((Split-Path $d -Leaf) -notmatch '^zig-cache') { "zigc refuse $d"; exit 4 }
if (-not (Test-Path -LiteralPath $d)) { continue }
$sz = (Get-ChildItem -LiteralPath $d -Recurse -File -Force -ErrorAction SilentlyContinue | Measure-Object Length -Sum).Sum
if ($sz / 1MB -le $MaxMb) { $kept += $sz; continue }
if ($Live) { Get-ChildItem -LiteralPath $d -Force | Remove-Item -Recurse -Force -ErrorAction SilentlyContinue }
$wiped += $sz
}
if ($wiped -gt 0) { 'zigc {0} {1} MB, kept {2} MB' -f $(if ($Live) { 'wiped' } else { 'would wipe' }), [int]($wiped / 1MB), [int]($kept / 1MB) } else { 'zigc kept {0} MB' -f [int]($kept / 1MB) }
