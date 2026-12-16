@rem ===================================================================
@rem Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
@rem Des: Tests for ba-cmds-wind.bat with a fake mise
@rem Flo: temp tree > each task id > unknown id > exit code > aa-conf-main.env > env var wins
@rem I/O: none > PASS/FAIL lines, exit code = failed count
@rem Run: "E:\zz-base-home\ac-auto-task\ba-cmds-wind-test.bat"
@rem ===================================================================
@echo off
setlocal
set "T=%TEMP%\ba-cmds-test-%RANDOM%%RANDOM%"
set "PASSZ=0" & set "FAILZ=0"
mkdir "%T%\ac-auto-task" "%T%\as-apps\os-syst\wo-work-mode\zig-out\bin" >nul
copy "%~dp0ba-cmds-wind.bat" "%T%\ac-auto-task\" >nul
set "LOGZ=%T%\calls.log" & set "WOX=%T%\as-apps\os-syst\wo-work-mode\zig-out\bin\wo-work-mode.exe" & set "DISP=%T%\ac-auto-task\ba-cmds-wind.bat"
> "%T%\fake-mise.bat" echo @echo off
>> "%T%\fake-mise.bat" echo ^>^>"%LOGZ%" echo mise %%*
>> "%T%\fake-mise.bat" echo ^>^>"%LOGZ%" echo dev=%%WO_DEVI_NAME%%
>> "%T%\fake-mise.bat" echo ^>^>"%LOGZ%" echo cwd=%%CD%%
>> "%T%\fake-mise.bat" echo echo %%* ^| findstr /c:" feed " ^>nul ^&^& if defined FAKE_RC_FEED exit /b %%FAKE_RC_FEED%%
>> "%T%\fake-mise.bat" echo exit /b %%FAKE_RC%%
set "FAKE_RC=0"
echo -- cmds-wind
for %%P in ("wipz-sync|wipz --live" "docs-sync|docs sync --live" "secr-sync|secr sync --live" "part-sync|part sync --live" "home-beat|beat --live" "home-bkup-stat|bkup stat --live" "home-bkup-nigh|bkup nigh --live" "home-doct|doct" "home-dril|dril --live" "code-sync|sync --live" "cicd-stat|ci stat" "cicd-rele|ci rele" "cicd-test|ci test" "cicd-leak|ci leak" "cicd-lock|ci lock" "cicd-repr|ci repr" "cicd-deps|ci deps") do for /f "tokens=1,2 delims=|" %%A in ("%%~P") do call :runid "%%A" "%%B"
copy "%~dp0ps-zigc-purg.ps1" "%T%\ac-auto-task\" >nul
mkdir "%T%\plain\o\old" >nul
set "ZIGC_PROC=zig-none-xyz" & set "ZIG_LOCAL_CACHE_DIR=%T%\plain" & set "ZIG_GLOBAL_CACHE_DIR=%T%\plain"
call "%DISP%" zigc-purg >nul
if errorlevel 4 (if not errorlevel 5 (call :ok "zigc-purg runs the purge script and passes its exit code (4 for a folder without zig-cache)") else (call :bad "zigc-purg exit code")) else (call :bad "zigc-purg runs the purge script and passes its exit code (4 for a folder without zig-cache)")
set "ZIGC_PROC=" & set "ZIG_LOCAL_CACHE_DIR=" & set "ZIG_GLOBAL_CACHE_DIR="
set "SCX=%T%\as-apps\ws-webs\sc-scra-webs\zig-out\bin\sc-scra-webs.exe"
type nul > "%LOGZ%"
set "WO_DEVI_NAME=" & set "CMDS_MISE=%T%\fake-mise.bat"
call "%DISP%" scra-raws
> "%T%\exp.txt" echo mise exec -- "%SCX%" run --seed-file "%T%\..\.zz-base-part\as-apps\ws-webs\sc-scra-webs\seeds.txt" --follow 800 --live --logs-ters
findstr /b /c:"mise exec -- \"%SCX%\" run" "%LOGZ%" > "%T%\got.txt"
fc "%T%\exp.txt" "%T%\got.txt" >nul && call :ok "scra-raws runs scra run with the tena seeds" || call :bad "scra-raws runs scra run with the tena seeds"
call :runsc scra-cars "cars --live"
call :runsc scra-inge "ingest --live"
call :runsc scra-cont "cont --live"
call :runsc scra-sync "sync --live"
set "FBX=%T%\as-apps\ch-chat\fb-face-webs\zig-out\bin\fb-face-webs.exe" & set "ZAX=%T%\as-apps\ch-chat\za-zalo-webs\zig-out\bin\za-zalo-webs.exe"
call :runapp face-watc "%FBX%" "alive --acct all --logs-ters"
call :runapp zalo-watc "%ZAX%" "alive --acct all --logs-ters"
set "ZLX=%T%\as-apps\ch-chat\za-zalo-mess\zig-out\bin\za-zalo-mess.exe" & set "DAX=%T%\as-apps\da-data\da-loca-clou\zig-out\bin\da-loca-clou.exe"
set "DDX=%T%\as-apps\op-oper\dd-dupe-find\zig-out\bin\dd-dupe-find.exe"
set "MBX=%T%\as-apps\op-oper\mb-medi-bund\zig-out\bin\mb-medi-bund.exe"
set "PBX=%T%\as-apps\op-oper\pb-prod-bund\zig-out\bin\pb-prod-bund.exe"
set "PIX=%T%\as-apps\op-oper\pi-prod-imgs\zig-out\bin\pi-prod-imgs.exe"
set "PDX=%T%\as-apps\dc-docs\pd-prod-desc\zig-out\bin\pd-prod-desc.exe"
set "PMX=%T%\as-apps\op-oper\pm-prod-mast\zig-out\bin\pm-prod-mast.exe"
set "PPX=%T%\as-apps\op-oper\pp-prod-part\zig-out\bin\pp-prod-part.exe"
set "PJX=%T%\as-apps\op-oper\pd-prod-data\zig-out\bin\pd-prod-data.exe"
set "RFX=%T%\as-apps\mk-mark\pr-prod-rank\zig-out\bin\pr-prod-rank.exe"
set "PTX=%T%\as-apps\op-oper\pt-prod-temp\zig-out\bin\pt-prod-temp.exe"
set "VCX=%T%\as-apps\ai-mind\vi-text-clea\zig-out\bin\vi-text-clea.exe"
set "ZLX=%T%\as-apps\ch-chat\za-zalo-mess\zig-out\bin\za-zalo-mess.exe"
> "%T%\ac-auto-task\aa-conf-accts.txt" echo # fake accounts
>> "%T%\ac-auto-task\aa-conf-accts.txt" echo a001 off on pa_one:a000/b000/c000
>> "%T%\ac-auto-task\aa-conf-accts.txt" echo a002 on on pa_two:a000/b000/c000
>> "%T%\ac-auto-task\aa-conf-accts.txt" echo a003 off off pa_off:a000/b000/c000
set "FAKE_RC=0" & type nul > "%LOGZ%"
call "%DISP%" zalo-mess
findstr /x /c:"mise exec -- \"%ZLX%\" --pool pa_two:a000/b000/c000 --acct a002 watch --max-checks 1" "%LOGZ%" >nul && call :ok "zalo-mess reads the account with read on" || call :bad "zalo-mess reads the account with read on"
findstr /x /c:"mise exec -- \"%ZLX%\" --pool pa_one:a000/b000/c000 --acct a001 watch --max-checks 1" "%LOGZ%" >nul && call :bad "zalo-mess skips an account with read off" || call :ok "zalo-mess skips an account with read off"
set "FAKE_RC=0" & type nul > "%LOGZ%"
call "%DISP%" text-cars
findstr /x /c:"mise exec -- \"%VCX%\" sync --nich cars --pool pa_one:a000/b000/c000 --live --logs-ters" "%LOGZ%" >nul && call :ok "text-cars: sync for account 1" || call :bad "text-cars: sync for account 1"
findstr /x /c:"mise exec -- \"%VCX%\" sync --nich cars --pool pa_two:a000/b000/c000 --live --logs-ters" "%LOGZ%" >nul && call :ok "text-cars: sync for account 2" || call :bad "text-cars: sync for account 2"
findstr /x /c:"mise exec -- \"%VCX%\" sync --nich cars --pool pa_off:a000/b000/c000 --live --logs-ters" "%LOGZ%" >nul && call :bad "text-cars: sync skips an off account" || call :ok "text-cars: sync skips an off account"
findstr /x /c:"mise exec -- \"%VCX%\" revi --nich cars --pool pa_one:a000/b000/c000 --live --logs-ters" "%LOGZ%" >nul && call :ok "text-cars: revi for account 1" || call :bad "text-cars: revi for account 1"
findstr /x /c:"mise exec -- \"%VCX%\" revi --nich cars --pool pa_two:a000/b000/c000 --live --logs-ters" "%LOGZ%" >nul && call :ok "text-cars: revi for account 2" || call :bad "text-cars: revi for account 2"
findstr /x /c:"mise exec -- \"%VCX%\" revi --nich cars --pool pa_off:a000/b000/c000 --live --logs-ters" "%LOGZ%" >nul && call :bad "text-cars: revi skips an off account" || call :ok "text-cars: revi skips an off account"
set "FAKE_RC=5" & type nul > "%LOGZ%"
call "%DISP%" text-cars
if "%errorlevel%"=="5" (call :ok "text-cars exits with the first failure") else (call :bad "text-cars exits with the first failure")
findstr /x /c:"mise exec -- \"%VCX%\" revi --nich cars --pool pa_two:a000/b000/c000 --live --logs-ters" "%LOGZ%" >nul && call :ok "text-cars still runs the last account after a failure" || call :bad "text-cars still runs the last account after a failure"
set "FAKE_RC=0" & type nul > "%LOGZ%"
call "%DISP%" bund-cars
findstr /x /c:"mise exec -- \"%PBX%\" bund --nich cars --pool pa_one:a000/b000/c000 --live --logs-ters" "%LOGZ%" >nul && call :ok "bund-cars: bund for account 1" || call :bad "bund-cars: bund for account 1"
findstr /x /c:"mise exec -- \"%PBX%\" bund --nich cars --pool pa_two:a000/b000/c000 --live --logs-ters" "%LOGZ%" >nul && call :ok "bund-cars: bund for account 2" || call :bad "bund-cars: bund for account 2"
findstr /x /c:"mise exec -- \"%PBX%\" bund --nich cars --pool pa_off:a000/b000/c000 --live --logs-ters" "%LOGZ%" >nul && call :bad "bund-cars: bund skips an off account" || call :ok "bund-cars: bund skips an off account"
findstr /x /c:"mise exec -- \"%MBX%\" link --nich cars --pool pa_one:a000/b000/c000 --live --logs-ters" "%LOGZ%" >nul && call :ok "bund-cars: link for account 1" || call :bad "bund-cars: link for account 1"
findstr /x /c:"mise exec -- \"%MBX%\" link --nich cars --pool pa_two:a000/b000/c000 --live --logs-ters" "%LOGZ%" >nul && call :ok "bund-cars: link for account 2" || call :bad "bund-cars: link for account 2"
findstr /x /c:"mise exec -- \"%MBX%\" link --nich cars --pool pa_off:a000/b000/c000 --live --logs-ters" "%LOGZ%" >nul && call :bad "bund-cars: link skips an off account" || call :ok "bund-cars: link skips an off account"
findstr /x /c:"mise exec -- \"%MBX%\" copy --nich cars --pool pa_one:a000/b000/c000 --live --logs-ters" "%LOGZ%" >nul && call :ok "bund-cars: copy for account 1" || call :bad "bund-cars: copy for account 1"
findstr /x /c:"mise exec -- \"%MBX%\" copy --nich cars --pool pa_two:a000/b000/c000 --live --logs-ters" "%LOGZ%" >nul && call :ok "bund-cars: copy for account 2" || call :bad "bund-cars: copy for account 2"
findstr /x /c:"mise exec -- \"%MBX%\" copy --nich cars --pool pa_off:a000/b000/c000 --live --logs-ters" "%LOGZ%" >nul && call :bad "bund-cars: copy skips an off account" || call :ok "bund-cars: copy skips an off account"
findstr /x /c:"mise exec -- \"%PIX%\" look --nich cars --pool pa_one:a000/b000/c000 --live --max 4 --logs-ters" "%LOGZ%" >nul && call :ok "bund-cars: look for account 1" || call :bad "bund-cars: look for account 1"
findstr /x /c:"mise exec -- \"%PIX%\" look --nich cars --pool pa_two:a000/b000/c000 --live --max 4 --logs-ters" "%LOGZ%" >nul && call :ok "bund-cars: look for account 2" || call :bad "bund-cars: look for account 2"
findstr /x /c:"mise exec -- \"%PIX%\" look --nich cars --pool pa_off:a000/b000/c000 --live --max 4 --logs-ters" "%LOGZ%" >nul && call :bad "bund-cars: look skips an off account" || call :ok "bund-cars: look skips an off account"
findstr /x /c:"mise exec -- \"%MBX%\" dele --nich cars --pool pa_one:a000/b000/c000 --live --logs-ters" "%LOGZ%" >nul && call :ok "bund-cars: dele for account 1" || call :bad "bund-cars: dele for account 1"
findstr /x /c:"mise exec -- \"%MBX%\" dele --nich cars --pool pa_two:a000/b000/c000 --live --logs-ters" "%LOGZ%" >nul && call :ok "bund-cars: dele for account 2" || call :bad "bund-cars: dele for account 2"
findstr /x /c:"mise exec -- \"%MBX%\" dele --nich cars --pool pa_off:a000/b000/c000 --live --logs-ters" "%LOGZ%" >nul && call :bad "bund-cars: dele skips an off account" || call :ok "bund-cars: dele skips an off account"
findstr /x /c:"mise exec -- \"%DDX%\" hash --nich cars --pool pa_one:a000/b000/c000 --live --logs-ters" "%LOGZ%" >nul && call :ok "bund-cars: hash for account 1" || call :bad "bund-cars: hash for account 1"
findstr /x /c:"mise exec -- \"%DDX%\" hash --nich cars --pool pa_two:a000/b000/c000 --live --logs-ters" "%LOGZ%" >nul && call :ok "bund-cars: hash for account 2" || call :bad "bund-cars: hash for account 2"
findstr /x /c:"mise exec -- \"%DDX%\" hash --nich cars --pool pa_off:a000/b000/c000 --live --logs-ters" "%LOGZ%" >nul && call :bad "bund-cars: hash skips an off account" || call :ok "bund-cars: hash skips an off account"
findstr /x /c:"mise exec -- \"%DDX%\" find --nich cars --pool pa_one:a000/b000/c000 --live --logs-ters" "%LOGZ%" >nul && call :ok "bund-cars: find for account 1" || call :bad "bund-cars: find for account 1"
findstr /x /c:"mise exec -- \"%DDX%\" find --nich cars --pool pa_two:a000/b000/c000 --live --logs-ters" "%LOGZ%" >nul && call :ok "bund-cars: find for account 2" || call :bad "bund-cars: find for account 2"
findstr /x /c:"mise exec -- \"%DDX%\" find --nich cars --pool pa_off:a000/b000/c000 --live --logs-ters" "%LOGZ%" >nul && call :bad "bund-cars: find skips an off account" || call :ok "bund-cars: find skips an off account"
set "FAKE_RC=5" & type nul > "%LOGZ%"
call "%DISP%" bund-cars
if "%errorlevel%"=="5" (call :ok "bund-cars exits with the first failure") else (call :bad "bund-cars exits with the first failure")
findstr /x /c:"mise exec -- \"%DDX%\" find --nich cars --pool pa_two:a000/b000/c000 --live --logs-ters" "%LOGZ%" >nul && call :ok "bund-cars still runs the last account after a failure" || call :bad "bund-cars still runs the last account after a failure"
set "FAKE_RC=0" & type nul > "%LOGZ%"
call "%DISP%" spec-cars
findstr /x /c:"mise exec -- \"%PTX%\" spec sync --nich cars --pool pa_one:a000/b000/c000 --pool pa_two:a000/b000/c000 --live --logs-ters" "%LOGZ%" >nul && call :ok "spec-cars: spec sync once for every account" || call :bad "spec-cars: spec sync once for every account"
findstr /x /c:"mise exec -- \"%PTX%\" spec sync --nich cars --pool pa_off:a000/b000/c000 --live --logs-ters" "%LOGZ%" >nul && call :bad "spec-cars: spec sync skips an off account" || call :ok "spec-cars: spec sync skips an off account"
findstr /x /c:"mise exec -- \"%PTX%\" spec find --nich cars --pool pa_one:a000/b000/c000 --pool pa_two:a000/b000/c000 --live --logs-ters" "%LOGZ%" >nul && call :ok "spec-cars: spec find once for every account" || call :bad "spec-cars: spec find once for every account"
findstr /x /c:"mise exec -- \"%PTX%\" spec find --nich cars --pool pa_off:a000/b000/c000 --live --logs-ters" "%LOGZ%" >nul && call :bad "spec-cars: spec find skips an off account" || call :ok "spec-cars: spec find skips an off account"
set "FAKE_RC=5" & type nul > "%LOGZ%"
call "%DISP%" spec-cars
if "%errorlevel%"=="5" (call :ok "spec-cars exits with the first failure") else (call :bad "spec-cars exits with the first failure")
findstr /x /c:"mise exec -- \"%PTX%\" spec find --nich cars --pool pa_one:a000/b000/c000 --pool pa_two:a000/b000/c000 --live --logs-ters" "%LOGZ%" >nul && call :ok "spec-cars still runs the last account after a failure" || call :bad "spec-cars still runs the last account after a failure"
set "FAKE_RC=0" & type nul > "%LOGZ%"
call "%DISP%" prod-cars
findstr /x /c:"mise exec -- \"%PMX%\" impo --nich cars --pool pa_one:a000/b000/c000 --live --logs-ters" "%LOGZ%" >nul && call :ok "prod-cars: impo for account 1" || call :bad "prod-cars: impo for account 1"
findstr /x /c:"mise exec -- \"%PMX%\" impo --nich cars --pool pa_two:a000/b000/c000 --live --logs-ters" "%LOGZ%" >nul && call :ok "prod-cars: impo for account 2" || call :bad "prod-cars: impo for account 2"
findstr /x /c:"mise exec -- \"%PMX%\" impo --nich cars --pool pa_off:a000/b000/c000 --live --logs-ters" "%LOGZ%" >nul && call :bad "prod-cars: impo skips an off account" || call :ok "prod-cars: impo skips an off account"
findstr /x /c:"mise exec -- \"%PMX%\" quot --nich cars --pool pa_one:a000/b000/c000 --live --logs-ters" "%LOGZ%" >nul && call :ok "prod-cars: quot for account 1" || call :bad "prod-cars: quot for account 1"
findstr /x /c:"mise exec -- \"%PMX%\" quot --nich cars --pool pa_two:a000/b000/c000 --live --logs-ters" "%LOGZ%" >nul && call :ok "prod-cars: quot for account 2" || call :bad "prod-cars: quot for account 2"
findstr /x /c:"mise exec -- \"%PMX%\" quot --nich cars --pool pa_off:a000/b000/c000 --live --logs-ters" "%LOGZ%" >nul && call :bad "prod-cars: quot skips an off account" || call :ok "prod-cars: quot skips an off account"
set "FAKE_RC=5" & type nul > "%LOGZ%"
call "%DISP%" prod-cars
if "%errorlevel%"=="5" (call :ok "prod-cars exits with the first failure") else (call :bad "prod-cars exits with the first failure")
findstr /x /c:"mise exec -- \"%PMX%\" quot --nich cars --pool pa_two:a000/b000/c000 --live --logs-ters" "%LOGZ%" >nul && call :ok "prod-cars still runs the last account after a failure" || call :bad "prod-cars still runs the last account after a failure"
set "FAKE_RC=0" & type nul > "%LOGZ%"
call "%DISP%" prod-part
findstr /x /c:"mise exec -- \"%PPX%\" runz --nich cars --pool pa_one:a000/b000/c000 --live --logs-ters" "%LOGZ%" >nul && call :ok "prod-part: runz for account 1" || call :bad "prod-part: runz for account 1"
findstr /x /c:"mise exec -- \"%PPX%\" runz --nich cars --pool pa_two:a000/b000/c000 --live --logs-ters" "%LOGZ%" >nul && call :ok "prod-part: runz for account 2" || call :bad "prod-part: runz for account 2"
findstr /x /c:"mise exec -- \"%PPX%\" runz --nich cars --pool pa_off:a000/b000/c000 --live --logs-ters" "%LOGZ%" >nul && call :bad "prod-part: runz skips an off account" || call :ok "prod-part: runz skips an off account"
set "FAKE_RC=5" & type nul > "%LOGZ%"
call "%DISP%" prod-part
if "%errorlevel%"=="5" (call :ok "prod-part exits with the first failure") else (call :bad "prod-part exits with the first failure")
findstr /x /c:"mise exec -- \"%PPX%\" runz --nich cars --pool pa_two:a000/b000/c000 --live --logs-ters" "%LOGZ%" >nul && call :ok "prod-part still runs the last account after a failure" || call :bad "prod-part still runs the last account after a failure"
set "FAKE_RC=0" & type nul > "%LOGZ%"
call "%DISP%" desc-cars
findstr /x /c:"mise exec -- \"%PDX%\" draf --nich cars --pool pa_one:a000/b000/c000 --live --logs-ters" "%LOGZ%" >nul && call :ok "desc-cars: draf for account 1" || call :bad "desc-cars: draf for account 1"
findstr /x /c:"mise exec -- \"%PDX%\" draf --nich cars --pool pa_two:a000/b000/c000 --live --logs-ters" "%LOGZ%" >nul && call :ok "desc-cars: draf for account 2" || call :bad "desc-cars: draf for account 2"
findstr /x /c:"mise exec -- \"%PDX%\" draf --nich cars --pool pa_off:a000/b000/c000 --live --logs-ters" "%LOGZ%" >nul && call :bad "desc-cars: draf skips an off account" || call :ok "desc-cars: draf skips an off account"
set "FAKE_RC=5" & type nul > "%LOGZ%"
call "%DISP%" desc-cars
if "%errorlevel%"=="5" (call :ok "desc-cars exits with the first failure") else (call :bad "desc-cars exits with the first failure")
findstr /x /c:"mise exec -- \"%PDX%\" draf --nich cars --pool pa_two:a000/b000/c000 --live --logs-ters" "%LOGZ%" >nul && call :ok "desc-cars still runs the last account after a failure" || call :bad "desc-cars still runs the last account after a failure"
set "ZPX=%T%\as-apps\ch-chat\za-zalo-post\zig-out\bin\za-zalo-post.exe"
set "FAKE_RC=0" & type nul > "%LOGZ%"
call "%DISP%" prod-part
findstr /c:" --part " "%LOGZ%" >nul && call :bad "prod-part no longer feeds a011" || call :ok "prod-part no longer feeds a011"
set "FAKE_RC=0" & type nul > "%LOGZ%"
call "%DISP%" a011-post
findstr /x /c:"mise exec -- \"%ZPX%\" cars --part pa_0t24ksgt7xxs17m0qmjywkwga25q5v4qa --pool pa_0t24ksgt7xxs17m0qmjywkwga25q5v4qa:a000/b000/c000 --live --logs-ters" "%LOGZ%" >nul && call :ok "a011-post sends from its own cars" || call :bad "a011-post sends from its own cars"
findstr /c:"pa_he3d5e5mr3bbbc02a85vdfwsaw7ddxt7p" "%LOGZ%" >nul && call :bad "a011-post leaves account 2 alone" || call :ok "a011-post leaves account 2 alone"
set "FAKE_RC=4" & type nul > "%LOGZ%"
call "%DISP%" a011-post
if "%errorlevel%"=="0" (call :ok "a011-post: hours or caps is not a failure") else (call :bad "a011-post: hours or caps is not a failure")
set "FAKE_RC=2" & type nul > "%LOGZ%"
call "%DISP%" text-cars
if "%errorlevel%"=="2" (call :ok "text-cars: a sync exit 2 still fails") else (call :bad "text-cars: a sync exit 2 still fails")
set "FAKE_RC=4" & type nul > "%LOGZ%"
call "%DISP%" spec-cars
if "%errorlevel%"=="4" (call :ok "spec-cars: a sync exit 4 still fails") else (call :bad "spec-cars: a sync exit 4 still fails")
move /y "%T%\ac-auto-task\aa-conf-accts.txt" "%T%\ac-auto-task\aa-conf-accts.txt.off" >nul
call "%DISP%" text-cars 2>nul
if "%errorlevel%"=="2" (call :ok "a missing account list is an error") else (call :bad "a missing account list is an error")
move /y "%T%\ac-auto-task\aa-conf-accts.txt.off" "%T%\ac-auto-task\aa-conf-accts.txt" >nul
set "FAKE_RC=0"
set "QPX=%T%\as-apps\mk-mark\pq-prod-queu\zig-out\bin\pq-prod-queu.exe"
call :runapp queu-cars "%QPX%" "runz --nich cars --live"
call :runapp loca-clou "%DAX%" "sync --live --logs-ters"
set "DRX=%T%\as-apps\da-data\da-loca-driv\zig-out\bin\da-loca-driv.exe"
call :runapp loca-driv "%DRX%" "sync --live"
set "SLX=%T%\as-apps\ch-chat\sl-tick-time\zig-out\bin\sl-tick-time.exe"
call :runapp tick-scan "%SLX%" "scan --live"
call :runapp heal-boar "%T%\as-apps\mn-moni\hb-apps-stat\zig-out\bin\hb-apps-stat.exe" "runz --live"
call :runapp aler-dedu "%T%\as-apps\mn-moni\ax-aler-dedu\zig-out\bin\ax-aler-dedu.exe" "runz --live"
call :runapp chat-dige "%T%\as-apps\ch-chat\gp-chat-dige\zig-out\bin\gp-chat-dige.exe" "dige --live"
call :runapp cust-view "%T%\as-apps\sa-sale\cm-cust-view\zig-out\bin\cm-cust-view.exe" "bild --live"
call :runapp data-back "%T%\as-apps\da-data\db-data-back\zig-out\bin\db-data-back.exe" "runz --live"
call :runapp reti-poli "%T%\as-apps\da-data\rv-reti-poli\zig-out\bin\rv-reti-poli.exe" "runz --live"
call :runapp repo-week "%T%\as-apps\mn-moni\wr-repo-week\zig-out\bin\wr-repo-week.exe" "make --live"
call :runapp post-cars "%T%\as-apps\mk-mark\pp-post-send\zig-out\bin\pp-post-send.exe" "runz --nich cars"
for %%S in ("rank-cars|%RFX%" "prod-data|%PJX%") do for /f "tokens=1,2 delims=|" %%a in (%%S) do (
type nul > "%LOGZ%"
call "%DISP%" %%a
findstr /x /c:"mise exec -- \"%%b\" runz --nich cars --pool pa_one:a000/b000/c000 --live --logs-ters" "%LOGZ%" >nul && call :ok "%%a: account 1" || call :bad "%%a: account 1"
findstr /x /c:"mise exec -- \"%%b\" runz --nich cars --pool pa_two:a000/b000/c000 --live --logs-ters" "%LOGZ%" >nul && call :ok "%%a: account 2" || call :bad "%%a: account 2"
findstr /c:"pa_off" "%LOGZ%" >nul && call :bad "%%a skips an off account" || call :ok "%%a skips an off account"
)
call :runapp seoz-cars "%T%\as-apps\mk-mark\yt-vide-seoz\zig-out\bin\yt-vide-seoz.exe" "runz --nich cars --live"
call :runapp face-scra "%FBX%" "read feed --live --acct all --logs-ters"
call :runapp zalo-scra "%ZAX%" "run read --live --acct all --logs-ters"
call :runapp zalo-scra "%ZAX%" "feed --live --acct all --logs-ters"
set "FAKE_RC_FEED=3"
call "%DISP%" zalo-scra
if "%errorlevel%"=="0" (call :ok "zalo-scra: feed with nothing new (3) is ok") else (call :bad "zalo-scra: feed with nothing new (3) is ok")
set "FAKE_RC_FEED=1"
call "%DISP%" zalo-scra
if "%errorlevel%"=="1" (call :ok "zalo-scra: a feed failure (1) still fails") else (call :bad "zalo-scra: a feed failure (1) still fails")
set "FAKE_RC_FEED="
set "WO_DEVI_NAME=" & set "CMDS_MISE=%T%\fake-mise.bat"
call "%DISP%" wipz-sync
findstr /b /c:"cwd=%T%" "%LOGZ%" >nul && call :ok "task runs from the repo root" || call :bad "task runs from the repo root"
call "%DISP%" nope-nope 2>"%T%\err.txt"
if errorlevel 2 (call :ok "unknown id exits 2") else (call :bad "unknown id exits 2")
findstr /c:"unknown task id: nope-nope" "%T%\err.txt" >nul && call :ok "unknown id says so" || call :bad "unknown id says so"
set "FAKE_RC=7"
call "%DISP%" home-doct
if "%errorlevel%"=="7" (call :ok "exit code passes through") else (call :bad "exit code passes through")
set "FAKE_RC=0"
set "CMDS_MISE=" & set "WO_DEVI_NAME="
> "%T%\ac-auto-task\aa-conf-main.env" echo # private
>> "%T%\ac-auto-task\aa-conf-main.env" echo WO_DEVI_NAME=dev9
>> "%T%\ac-auto-task\aa-conf-main.env" echo CMDS_MISE=%T%\fake-mise.bat
type nul > "%LOGZ%"
call "%DISP%" wipz-sync
findstr /x /c:"dev=dev9" "%LOGZ%" >nul && call :ok "aa-conf-main.env sets the device name" || call :bad "aa-conf-main.env sets the device name"
findstr /b /c:"mise exec -- " "%LOGZ%" >nul && call :ok "aa-conf-main.env sets the mise command" || call :bad "aa-conf-main.env sets the mise command"
set "CMDS_MISE=" & set "WO_DEVI_NAME=envwins"
type nul > "%LOGZ%"
call "%DISP%" wipz-sync
findstr /x /c:"dev=envwins" "%LOGZ%" >nul && call :ok "env var beats the file" || call :bad "env var beats the file"
mkdir "%T%\as-apps\ai-mind\sk-skil-tool" >nul
> "%T%\as-apps\ai-mind\sk-skil-tool\ps-bins-inst.ps1" echo Set-Content "%T%\skil.log" 'ran'; exit 3
call "%DISP%" skil-copy
set "RCS=%errorlevel%"
if "%RCS%"=="3" (call :ok "skil-copy exit code passes through") else (call :bad "skil-copy exit code passes through")
findstr /c:"ran" "%T%\skil.log" >nul && call :ok "skil-copy runs the skill installer" || call :bad "skil-copy runs the skill installer"
echo.
echo %PASSZ% passed, %FAILZ% failed
endlocal & exit /b %FAILZ%
:runid
type nul > "%LOGZ%"
set "WO_DEVI_NAME=" & set "CMDS_MISE=%T%\fake-mise.bat"
call "%DISP%" %~1
findstr /x /c:"mise exec -- \"%WOX%\" %~2 --logs-ters" "%LOGZ%" >nul && call :ok "%~1 runs wo %~2" || call :bad "%~1 runs wo %~2"
exit /b 0
:runsc
type nul > "%LOGZ%"
set "WO_DEVI_NAME=" & set "CMDS_MISE=%T%\fake-mise.bat"
call "%DISP%" %~1
findstr /x /c:"mise exec -- \"%SCX%\" %~2 --logs-ters" "%LOGZ%" >nul && call :ok "%~1 runs scra %~2" || call :bad "%~1 runs scra %~2"
exit /b 0
:runapp
type nul > "%LOGZ%"
set "WO_DEVI_NAME=" & set "CMDS_MISE=%T%\fake-mise.bat"
call "%DISP%" %~1
findstr /x /c:"mise exec -- \"%~2\" %~3" "%LOGZ%" >nul && call :ok "%~1 runs %~3" || call :bad "%~1 runs %~3"
exit /b 0
:ok
echo PASS  %~1
set /a PASSZ+=1
exit /b 0
:bad
echo FAIL  %~1
set /a FAILZ+=1
exit /b 0
@rem =======================___THIS_IS_THE_END___=======================
@rem ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
