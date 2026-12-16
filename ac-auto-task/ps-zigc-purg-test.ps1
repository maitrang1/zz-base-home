# ===================================================================
# Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
# Des: Tests for ps-zigc-purg.ps1 on a scratch cache, never the real one
# Flo: scratch caches with 2 MB entries > dry-run keeps all > under the cap nothing goes > live over the cap empties the folder > bad folder name refused > busy process skips
# I/O: none > PASS/FAIL lines, exit code = failed count
# Run: powershell -NoProfile -File "E:\zz-base-home\ac-auto-task\ps-zigc-purg-test.ps1"
# ===================================================================
$ErrorActionPreference = 'Stop'
$scr = Join-Path $PSScriptRoot 'ps-zigc-purg.ps1'
$t = Join-Path $env:TEMP ('zigc-test-' + [guid]::NewGuid().ToString('N'))
$loc = Join-Path $t 'zig-cache-loc'; $glo = Join-Path $t 'zig-cache-glo'
$pass = 0; $fail = 0
function Chk($name, $cond) { if ($cond) { "PASS  $name"; $script:pass++ } else { "FAIL  $name"; $script:fail++ } }
function Mk($root, $name) {
$p = Join-Path $root "o\$name"
New-Item -ItemType Directory -Force -Path $p | Out-Null
[IO.File]::WriteAllBytes((Join-Path $p 'f.bin'), (New-Object byte[] 2097152))
}
function Run($extra) {
$env:ZIG_LOCAL_CACHE_DIR = $loc; $env:ZIG_GLOBAL_CACHE_DIR = $glo
$out = & powershell -NoProfile -File $scr @extra
[pscustomobject]@{ Out = ($out -join ' '); Code = $LASTEXITCODE }
}
Mk $loc 'a1'; Mk $loc 'a2'; Mk $glo 'b1'
$env:ZIGC_PROC = 'zig-none-xyz'
$r = Run @('-MaxMb', '1')
Chk 'dry-run exits 0 and says would wipe' ($r.Code -eq 0 -and $r.Out -match 'would wipe')
Chk 'dry-run removes nothing' ((Test-Path (Join-Path $loc 'o\a1')) -and (Test-Path (Join-Path $glo 'o\b1')))
$r = Run @('-MaxMb', '100', '-Live')
Chk 'under the cap nothing goes' ($r.Code -eq 0 -and $r.Out -match '^zigc kept' -and (Test-Path (Join-Path $loc 'o\a1')) -and (Test-Path (Join-Path $glo 'o\b1')))
$r = Run @('-MaxMb', '1', '-Live')
Chk 'over the cap live says wiped' ($r.Code -eq 0 -and $r.Out -match '^zigc wiped')
Chk 'over the cap every entry goes, the folders stay' ((Test-Path $loc) -and (Test-Path $glo) -and @(Get-ChildItem $loc -Force).Count -eq 0 -and @(Get-ChildItem $glo -Force).Count -eq 0)
Mk $loc 'a3'
$r = Run @('-MaxMb', '1', '-Live')
Chk 'a cache that grows over the cap again is wiped again' (-not (Test-Path (Join-Path $loc 'o\a3')))
$bad = Join-Path $t 'plain'; New-Item -ItemType Directory -Force -Path (Join-Path $bad 'o\old') | Out-Null
$env:ZIG_LOCAL_CACHE_DIR = $bad; $env:ZIG_GLOBAL_CACHE_DIR = $glo
$out = & powershell -NoProfile -File $scr -MaxMb 0 -Live
Chk 'a folder name without zig-cache is refused (exit 4) and untouched' ($LASTEXITCODE -eq 4 -and (Test-Path (Join-Path $bad 'o\old')))
Mk $loc 'a4'
$env:ZIGC_PROC = 'powershell'
$r = Run @('-MaxMb', '0', '-Live')
Chk 'a running process of that name skips with exit 0' ($r.Code -eq 0 -and $r.Out -match 'busy skip' -and (Test-Path (Join-Path $loc 'o\a4')))
Remove-Item -Recurse -Force -LiteralPath $t -ErrorAction SilentlyContinue
"-- $pass passed, $fail failed"
exit $fail
