@rem ===================================================================
@rem Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
@rem Des: Auto-run dispatcher for tasks with no run line (Windows)
@rem Flo: read task id > load aa-conf-main.env > run its command via one if line > else exit 2
@rem I/O: task id (argv 1, from the scheduler) + optional aa-conf-main.env (CMDS_MISE, WO_DEVI_NAME) > command exit code, or stderr + exit 2
@rem Run: "E:\zz-base-home\ac-auto-task\ba-cmds-wind.bat" <task-id>
@rem ===================================================================
@echo off
rem exit code: "call exit /b %%errorlevel%%" - a plain "exit /b" after a command returns 0 and hides failures
setlocal
for %%I in ("%~dp0..") do set "R=%%~fI"
set "WOZ=%R%\as-apps\os-syst\wo-work-mode\zig-out\bin\wo-work-mode.exe"
set "SCRA=%R%\as-apps\ws-webs\sc-scra-webs\zig-out\bin\sc-scra-webs.exe"
set "FBZ=%R%\as-apps\ch-chat\fb-face-webs\zig-out\bin\fb-face-webs.exe"
set "GLZ=%R%\as-apps\dv-deve\gl-gitl-webs\zig-out\bin\gl-gitl-webs.exe"
set "GHZ=%R%\as-apps\dv-deve\gh-gith-webs\zig-out\bin\gh-gith-webs.exe"
set "GCZ=%R%\as-apps\in-inte\gc-ggcr-webs\zig-out\bin\gc-ggcr-webs.exe"
set "ORZ=%R%\as-apps\in-inte\or-orac-webs\zig-out\bin\or-orac-webs.exe"
set "RDZ=%R%\as-apps\in-inte\rd-rend-webs\zig-out\bin\rd-rend-webs.exe"
set "CFZ=%R%\as-apps\in-inte\cf-cron-webs\zig-out\bin\cf-cron-webs.exe"
set "R2Z=%R%\as-apps\in-inte\cf-cfr2-webs\zig-out\bin\cf-cfr2-webs.exe"
set "GWZ=%R%\as-apps\in-inte\cf-cfla-webs\zig-out\bin\cf-cfla-webs.exe"
set "CJZ=%R%\as-apps\in-inte\cj-cjob-webs\zig-out\bin\cj-cjob-webs.exe"
set "EBZ=%R%\as-apps\in-inte\eb-ebri-webs\zig-out\bin\eb-ebri-webs.exe"
set "BBZ=%R%\as-apps\in-inte\bb-bbb2-webs\zig-out\bin\bb-bbb2-webs.exe"
set "TUZ=%R%\as-apps\in-inte\tu-turs-webs\zig-out\bin\tu-turs-webs.exe"
set "URZ=%R%\as-apps\in-inte\ur-urob-webs\zig-out\bin\ur-urob-webs.exe"
set "BSZ=%R%\as-apps\in-inte\bs-bsta-webs\zig-out\bin\bs-bsta-webs.exe"
set "PYZ=%R%\as-apps\in-inte\os-payo-webs\zig-out\bin\os-payo-webs.exe"
set "MJZ=%R%\as-apps\in-inte\mj-mjet-webs\zig-out\bin\mj-mjet-webs.exe"
set "BRZ=%R%\as-apps\in-inte\br-brev-webs\zig-out\bin\br-brev-webs.exe"
set "ADZ=%R%\as-apps\dv-deve\ad-azur-webs\zig-out\bin\ad-azur-webs.exe"
set "ZAZ=%R%\as-apps\ch-chat\za-zalo-webs\zig-out\bin\za-zalo-webs.exe"
set "ZLZ=%R%\as-apps\ch-chat\za-zalo-mess\zig-out\bin\za-zalo-mess.exe"
set "VCZ=%R%\as-apps\ai-mind\vi-text-clea\zig-out\bin\vi-text-clea.exe"
set "DAZ=%R%\as-apps\da-data\da-loca-clou\zig-out\bin\da-loca-clou.exe"
set "DRZ=%R%\as-apps\da-data\da-loca-driv\zig-out\bin\da-loca-driv.exe"
set "SLZ=%R%\as-apps\ch-chat\sl-tick-time\zig-out\bin\sl-tick-time.exe"
set "SEED=%R%\..\.zz-base-part\as-apps\ws-webs\sc-scra\seeds.txt"
rem no labels in this file: an LF-only copy makes cmd lose them (garbled lines, "unknown task id")
if exist "%~dp0aa-conf-main.env" for /f "usebackq eol=# tokens=1,* delims==" %%a in ("%~dp0aa-conf-main.env") do (
if /i "%%a"=="CMDS_MISE" if not defined CMDS_MISE set "CMDS_MISE=%%b"
if /i "%%a"=="WO_DEVI_NAME" if not defined WO_DEVI_NAME set "WO_DEVI_NAME=%%b"
)
if not defined CMDS_MISE set "CMDS_MISE=mise"
cd /d "%R%"
if "%~1"=="wipz-sync" call "%CMDS_MISE%" exec -- "%WOZ%" wipz --live & call exit /b %%errorlevel%%
if "%~1"=="docs-sync" call "%CMDS_MISE%" exec -- "%WOZ%" docs sync --live & call exit /b %%errorlevel%%
if "%~1"=="secr-sync" call "%CMDS_MISE%" exec -- "%WOZ%" secr sync --live & call exit /b %%errorlevel%%
if "%~1"=="code-sync" call "%CMDS_MISE%" exec -- "%WOZ%" sync --live & call exit /b %%errorlevel%%
if "%~1"=="home-beat" call "%CMDS_MISE%" exec -- "%WOZ%" beat --live & call exit /b %%errorlevel%%
if "%~1"=="home-bkup-stat" call "%CMDS_MISE%" exec -- "%WOZ%" bkup stat --live & call exit /b %%errorlevel%%
if "%~1"=="home-bkup-nigh" call "%CMDS_MISE%" exec -- "%WOZ%" bkup nigh --live & call exit /b %%errorlevel%%
if "%~1"=="home-doct" call "%CMDS_MISE%" exec -- "%WOZ%" doct & call exit /b %%errorlevel%%
if "%~1"=="home-dril" call "%CMDS_MISE%" exec -- "%WOZ%" dril --live & call exit /b %%errorlevel%%
if "%~1"=="cicd-stat" call "%CMDS_MISE%" exec -- "%WOZ%" ci stat & call exit /b %%errorlevel%%
if "%~1"=="cicd-rele" call "%CMDS_MISE%" exec -- "%WOZ%" ci rele & call exit /b %%errorlevel%%
if "%~1"=="cicd-test" call "%CMDS_MISE%" exec -- "%WOZ%" ci test & call exit /b %%errorlevel%%
if "%~1"=="cicd-leak" call "%CMDS_MISE%" exec -- "%WOZ%" ci leak & call exit /b %%errorlevel%%
if "%~1"=="cicd-lock" call "%CMDS_MISE%" exec -- "%WOZ%" ci lock & call exit /b %%errorlevel%%
if "%~1"=="cicd-repr" call "%CMDS_MISE%" exec -- "%WOZ%" ci repr & call exit /b %%errorlevel%%
if "%~1"=="cicd-deps" call "%CMDS_MISE%" exec -- "%WOZ%" ci deps & call exit /b %%errorlevel%%
if "%~1"=="scra-raws" call "%CMDS_MISE%" exec -- "%SCRA%" run --seed-file "%SEED%" --follow 800 --live & call exit /b %%errorlevel%%
if "%~1"=="scra-cars" call "%CMDS_MISE%" exec -- "%SCRA%" cars --live & call exit /b %%errorlevel%%
if "%~1"=="scra-inge" call "%CMDS_MISE%" exec -- "%SCRA%" ingest --live & call exit /b %%errorlevel%%
if "%~1"=="scra-cont" call "%CMDS_MISE%" exec -- "%SCRA%" cont --live & call exit /b %%errorlevel%%
if "%~1"=="scra-sync" call "%CMDS_MISE%" exec -- "%SCRA%" sync --live & call exit /b %%errorlevel%%
if "%~1"=="face-watc" call "%CMDS_MISE%" exec -- "%FBZ%" alive --acct all & call exit /b %%errorlevel%%
if "%~1"=="gl-watc" call "%CMDS_MISE%" exec -- "%GLZ%" alive & call exit /b %%errorlevel%%
if "%~1"=="gl-doct" call "%CMDS_MISE%" exec -- "%GLZ%" doctor & call exit /b %%errorlevel%%
if "%~1"=="gh-watc" call "%CMDS_MISE%" exec -- "%GHZ%" alive --live & call exit /b %%errorlevel%%
if "%~1"=="gh-doct" call "%CMDS_MISE%" exec -- "%GHZ%" doctor & call exit /b %%errorlevel%%
if "%~1"=="gc-watc" call "%CMDS_MISE%" exec -- "%GCZ%" alive --live & call exit /b %%errorlevel%%
if "%~1"=="gc-doct" call "%CMDS_MISE%" exec -- "%GCZ%" doctor & call exit /b %%errorlevel%%
if "%~1"=="rd-watc" call "%CMDS_MISE%" exec -- "%RDZ%" alive --live & call exit /b %%errorlevel%%
if "%~1"=="rd-doct" call "%CMDS_MISE%" exec -- "%RDZ%" doctor & call exit /b %%errorlevel%%
if "%~1"=="cf-watc" call "%CMDS_MISE%" exec -- "%CFZ%" alive --live & call exit /b %%errorlevel%%
if "%~1"=="cf-doct" call "%CMDS_MISE%" exec -- "%CFZ%" doctor & call exit /b %%errorlevel%%
if "%~1"=="r2-watc" call "%CMDS_MISE%" exec -- "%R2Z%" alive --live & call exit /b %%errorlevel%%
if "%~1"=="r2-doct" call "%CMDS_MISE%" exec -- "%R2Z%" doctor & call exit /b %%errorlevel%%
if "%~1"=="gw-watc" call "%CMDS_MISE%" exec -- "%GWZ%" alive --live & call exit /b %%errorlevel%%
if "%~1"=="gw-doct" call "%CMDS_MISE%" exec -- "%GWZ%" doctor & call exit /b %%errorlevel%%
if "%~1"=="cj-watc" call "%CMDS_MISE%" exec -- "%CJZ%" alive --live & call exit /b %%errorlevel%%
if "%~1"=="cj-doct" call "%CMDS_MISE%" exec -- "%CJZ%" doctor & call exit /b %%errorlevel%%
if "%~1"=="eb-watc" call "%CMDS_MISE%" exec -- "%EBZ%" alive --live & call exit /b %%errorlevel%%
if "%~1"=="eb-doct" call "%CMDS_MISE%" exec -- "%EBZ%" doctor & call exit /b %%errorlevel%%
if "%~1"=="bb-watc" call "%CMDS_MISE%" exec -- "%BBZ%" alive --live & call exit /b %%errorlevel%%
if "%~1"=="bb-doct" call "%CMDS_MISE%" exec -- "%BBZ%" doctor & call exit /b %%errorlevel%%
if "%~1"=="tu-watc" call "%CMDS_MISE%" exec -- "%TUZ%" alive --live & call exit /b %%errorlevel%%
if "%~1"=="tu-doct" call "%CMDS_MISE%" exec -- "%TUZ%" doctor & call exit /b %%errorlevel%%
if "%~1"=="ur-watc" call "%CMDS_MISE%" exec -- "%URZ%" alive --live & call exit /b %%errorlevel%%
if "%~1"=="ur-doct" call "%CMDS_MISE%" exec -- "%URZ%" doctor & call exit /b %%errorlevel%%
if "%~1"=="bs-watc" call "%CMDS_MISE%" exec -- "%BSZ%" alive --live & call exit /b %%errorlevel%%
if "%~1"=="bs-doct" call "%CMDS_MISE%" exec -- "%BSZ%" doctor & call exit /b %%errorlevel%%
if "%~1"=="py-watc" call "%CMDS_MISE%" exec -- "%PYZ%" alive --live & call exit /b %%errorlevel%%
if "%~1"=="py-doct" call "%CMDS_MISE%" exec -- "%PYZ%" doctor & call exit /b %%errorlevel%%
if "%~1"=="mj-watc" call "%CMDS_MISE%" exec -- "%MJZ%" alive --live & call exit /b %%errorlevel%%
if "%~1"=="mj-doct" call "%CMDS_MISE%" exec -- "%MJZ%" doctor & call exit /b %%errorlevel%%
if "%~1"=="br-watc" call "%CMDS_MISE%" exec -- "%BRZ%" alive --live & call exit /b %%errorlevel%%
if "%~1"=="br-doct" call "%CMDS_MISE%" exec -- "%BRZ%" doctor & call exit /b %%errorlevel%%
if "%~1"=="or-watc" call "%CMDS_MISE%" exec -- "%ORZ%" alive --live & call exit /b %%errorlevel%%
if "%~1"=="or-doct" call "%CMDS_MISE%" exec -- "%ORZ%" doctor & call exit /b %%errorlevel%%
if "%~1"=="ad-watc" call "%CMDS_MISE%" exec -- "%ADZ%" alive --live & call exit /b %%errorlevel%%
if "%~1"=="ad-doct" call "%CMDS_MISE%" exec -- "%ADZ%" doctor & call exit /b %%errorlevel%%
if "%~1"=="zalo-watc" call "%CMDS_MISE%" exec -- "%ZAZ%" alive --acct all & call exit /b %%errorlevel%%
if "%~1"=="zalo-mess" call "%CMDS_MISE%" exec -- "%ZLZ%" watch --max-checks 1 & call exit /b %%errorlevel%%
if "%~1"=="zalo-keep" (
rem one standing watch (hub loop job, replaces the zalo-mess chain step: never run both); any failed end waits 15 min first so a halted or logged-out page is not reopened every minute; ZALO_KEEP_WAIT = wait seconds (tests)
setlocal EnableDelayedExpansion
call "%CMDS_MISE%" exec -- "%ZLZ%" watch
set "RC=!errorlevel!"
set "KW=900"
if defined ZALO_KEEP_WAIT set "KW=!ZALO_KEEP_WAIT!"
set /a KP=KW+1
if not "!RC!"=="0" ping -n !KP! 127.0.0.1 >nul
exit /b !RC!
)
if "%~1"=="text-cars" (
rem all three run in order even if one fails; the exit code is the first failure; revi is a no-op while revi_enab is false (exit 2 = off, not a failure)
setlocal EnableDelayedExpansion
call "%CMDS_MISE%" exec -- "%VCZ%" sync --live
set "RC1=!errorlevel!"
call "%CMDS_MISE%" exec -- "%VCZ%" sync --cars --live
set "RC2=!errorlevel!"
call "%CMDS_MISE%" exec -- "%VCZ%" revi --live
set "RC3=!errorlevel!"
if "!RC3!"=="2" set "RC3=0"
if not "!RC1!"=="0" exit /b !RC1!
if not "!RC2!"=="0" exit /b !RC2!
exit /b !RC3!
)
if "%~1"=="loca-clou" call "%CMDS_MISE%" exec -- "%DAZ%" sync --live & call exit /b %%errorlevel%%
if "%~1"=="loca-driv" call "%CMDS_MISE%" exec -- "%DRZ%" sync --live & call exit /b %%errorlevel%%
if "%~1"=="tick-scan" call "%CMDS_MISE%" exec -- "%SLZ%" scan --live & call exit /b %%errorlevel%%
if "%~1"=="face-scra" call "%CMDS_MISE%" exec -- "%FBZ%" read feed --live --acct all & call exit /b %%errorlevel%%
if "%~1"=="skil-copy" powershell -NoProfile -ExecutionPolicy Bypass -File "%R%\as-apps\ai-mind\sk-skil-tool\ps-bins-inst.ps1" & call exit /b %%errorlevel%%
if "%~1"=="zalo-scra" (
rem the feed step runs even when one account failed to read; the exit code is the first failure; feed exit 3 = nothing new, not a failure
setlocal EnableDelayedExpansion
call "%CMDS_MISE%" exec -- "%ZAZ%" run read --live --acct all
set "RC1=!errorlevel!"
call "%CMDS_MISE%" exec -- "%ZAZ%" feed --live --acct all
set "RC2=!errorlevel!"
if "!RC2!"=="3" set "RC2=0"
if not "!RC1!"=="0" exit /b !RC1!
exit /b !RC2!
)
echo ba-cmds-wind.bat: unknown task id: %~1 1>&2
exit /b 2
@rem =======================___THIS_IS_THE_END___=======================
@rem ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
