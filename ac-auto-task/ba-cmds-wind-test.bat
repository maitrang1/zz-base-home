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
for %%P in ("wipz-sync|wipz --live" "docs-sync|docs sync --live" "secr-sync|secr sync --live" "home-beat|beat --live" "home-bkup-stat|bkup stat --live" "home-bkup-nigh|bkup nigh --live" "home-doct|doct" "home-dril|dril --live" "code-sync|sync --live" "cicd-stat|ci stat" "cicd-rele|ci rele" "cicd-test|ci test" "cicd-leak|ci leak" "cicd-lock|ci lock" "cicd-repr|ci repr" "cicd-deps|ci deps") do for /f "tokens=1,2 delims=|" %%A in ("%%~P") do call :runid "%%A" "%%B"
set "SCX=%T%\as-apps\ws-webs\sc-scra-webs\zig-out\bin\sc-scra-webs.exe"
type nul > "%LOGZ%"
set "WO_DEVI_NAME=" & set "CMDS_MISE=%T%\fake-mise.bat"
call "%DISP%" scra-raws
> "%T%\exp.txt" echo mise exec -- "%SCX%" run --seed-file "%T%\..\.zz-base-part\as-apps\ws-webs\sc-scra\seeds.txt" --follow 800 --live
findstr /b /c:"mise exec -- \"%SCX%\" run" "%LOGZ%" > "%T%\got.txt"
fc "%T%\exp.txt" "%T%\got.txt" >nul && call :ok "scra-raws runs scra run with the tena seeds" || call :bad "scra-raws runs scra run with the tena seeds"
call :runsc scra-cars "cars --live"
call :runsc scra-inge "ingest --live"
call :runsc scra-cont "cont --live"
call :runsc scra-sync "sync --live"
set "FBX=%T%\as-apps\ch-chat\fb-face-webs\zig-out\bin\fb-face-webs.exe" & set "ZAX=%T%\as-apps\ch-chat\za-zalo-webs\zig-out\bin\za-zalo-webs.exe"
call :runapp face-watc "%FBX%" "alive --acct all"
call :runapp zalo-watc "%ZAX%" "alive --acct all"
set "ZLX=%T%\as-apps\ch-chat\za-zalo-mess\zig-out\bin\za-zalo-mess.exe" & set "DAX=%T%\as-apps\da-data\da-loca-clou\zig-out\bin\da-loca-clou.exe"
call :runapp zalo-mess "%ZLX%" "watch --max-checks 1"
call :runapp zalo-keep "%ZLX%" "watch"
rem zalo-keep: a clean end returns at once; a failed end keeps its exit code and waits first (ZALO_KEEP_WAIT, seconds)
set "ZALO_KEEP_WAIT=2" & set "FAKE_RC=4"
set "S0=%TIME:~6,2%"
call "%DISP%" zalo-keep
set "RCK=%errorlevel%" & set "S1=%TIME:~6,2%"
set /a DTK=(1%S1% - 1%S0% + 60) %% 60
if "%RCK%"=="4" (echo PASS  zalo-keep keeps the exit code of a failed watch& set /a PASSZ+=1) else (echo FAIL  zalo-keep keeps the exit code of a failed watch& set /a FAILZ+=1)
if %DTK% GEQ 1 (echo PASS  zalo-keep waits after a failed watch& set /a PASSZ+=1) else (echo FAIL  zalo-keep waits after a failed watch& set /a FAILZ+=1)
set "FAKE_RC=0"
set "S0=%TIME:~6,2%"
call "%DISP%" zalo-keep
set "RCK=%errorlevel%" & set "S1=%TIME:~6,2%"
set /a DTK=(1%S1% - 1%S0% + 60) %% 60
if "%RCK%"=="0" (echo PASS  zalo-keep returns 0 after a clean watch& set /a PASSZ+=1) else (echo FAIL  zalo-keep returns 0 after a clean watch& set /a FAILZ+=1)
if %DTK% LEQ 1 (echo PASS  zalo-keep does not wait after a clean watch& set /a PASSZ+=1) else (echo FAIL  zalo-keep does not wait after a clean watch& set /a FAILZ+=1)
set "ZALO_KEEP_WAIT="
set "VCX=%T%\as-apps\ai-mind\vi-text-clea\zig-out\bin\vi-text-clea.exe"
call :runapp text-cars "%VCX%" "sync --live"
call :runapp text-cars "%VCX%" "sync --cars --live"
call :runapp text-cars "%VCX%" "revi --live"
set "FAKE_RC=5" & type nul > "%LOGZ%"
call "%DISP%" text-cars
if "%errorlevel%"=="5" (call :ok "text-cars exits with the first failure") else (call :bad "text-cars exits with the first failure")
findstr /x /c:"mise exec -- \"%VCX%\" revi --live" "%LOGZ%" >nul && call :ok "text-cars still runs revi after a failure" || call :bad "text-cars still runs revi after a failure"
set "FAKE_RC=0"
call :runapp loca-clou "%DAX%" "sync --live"
set "DRX=%T%\as-apps\da-data\da-loca-driv\zig-out\bin\da-loca-driv.exe"
call :runapp loca-driv "%DRX%" "sync --live"
set "SLX=%T%\as-apps\ch-chat\sl-tick-time\zig-out\bin\sl-tick-time.exe"
call :runapp tick-scan "%SLX%" "scan --live"
call :runapp face-scra "%FBX%" "read feed --live --acct all"
call :runapp zalo-scra "%ZAX%" "run read --live --acct all"
call :runapp zalo-scra "%ZAX%" "feed --live --acct all"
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
findstr /x /c:"mise exec -- \"%WOX%\" %~2" "%LOGZ%" >nul && call :ok "%~1 runs wo %~2" || call :bad "%~1 runs wo %~2"
exit /b 0
:runsc
type nul > "%LOGZ%"
set "WO_DEVI_NAME=" & set "CMDS_MISE=%T%\fake-mise.bat"
call "%DISP%" %~1
findstr /x /c:"mise exec -- \"%SCX%\" %~2" "%LOGZ%" >nul && call :ok "%~1 runs scra %~2" || call :bad "%~1 runs scra %~2"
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
