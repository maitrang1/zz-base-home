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
set "ACCS=%~dp0aa-conf-accts.txt"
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
set "PBZ=%R%\as-apps\op-oper\pb-prod-bund\zig-out\bin\pb-prod-bund.exe"
set "MBZ=%R%\as-apps\op-oper\mb-medi-bund\zig-out\bin\mb-medi-bund.exe"
set "DDZ=%R%\as-apps\op-oper\dd-dupe-find\zig-out\bin\dd-dupe-find.exe"
set "PIZ=%R%\as-apps\op-oper\pi-prod-imgs\zig-out\bin\pi-prod-imgs.exe"
set "PTZ=%R%\as-apps\op-oper\pt-prod-temp\zig-out\bin\pt-prod-temp.exe"
set "PMZ=%R%\as-apps\op-oper\pm-prod-mast\zig-out\bin\pm-prod-mast.exe"
set "PPPZ=%R%\as-apps\op-oper\pp-prod-part\zig-out\bin\pp-prod-part.exe"
set "ZPOZ=%R%\as-apps\ch-chat\za-zalo-post\zig-out\bin\za-zalo-post.exe"
set "PJZ=%R%\as-apps\op-oper\pd-prod-data\zig-out\bin\pd-prod-data.exe"
set "PDZ=%R%\as-apps\dc-docs\pd-prod-desc\zig-out\bin\pd-prod-desc.exe"
set "PQZ=%R%\as-apps\mk-mark\pq-prod-queu\zig-out\bin\pq-prod-queu.exe"
set "DAZ=%R%\as-apps\da-data\da-loca-clou\zig-out\bin\da-loca-clou.exe"
set "DRZ=%R%\as-apps\da-data\da-loca-driv\zig-out\bin\da-loca-driv.exe"
set "SLZ=%R%\as-apps\ch-chat\sl-tick-time\zig-out\bin\sl-tick-time.exe"
set "HBZ=%R%\as-apps\mn-moni\hb-apps-stat\zig-out\bin\hb-apps-stat.exe"
set "AXZ=%R%\as-apps\mn-moni\ax-aler-dedu\zig-out\bin\ax-aler-dedu.exe"
set "GPZ=%R%\as-apps\ch-chat\gp-chat-dige\zig-out\bin\gp-chat-dige.exe"
set "CMZ=%R%\as-apps\sa-sale\cm-cust-view\zig-out\bin\cm-cust-view.exe"
set "SQZ=%R%\as-apps\da-data\db-data-back\zig-out\bin\db-data-back.exe"
set "RVZ=%R%\as-apps\da-data\rv-reti-poli\zig-out\bin\rv-reti-poli.exe"
set "WRZ=%R%\as-apps\mn-moni\wr-repo-week\zig-out\bin\wr-repo-week.exe"
set "PPZ=%R%\as-apps\mk-mark\pp-post-send\zig-out\bin\pp-post-send.exe"
set "RFZ=%R%\as-apps\mk-mark\pr-prod-rank\zig-out\bin\pr-prod-rank.exe"
set "YTZ=%R%\as-apps\mk-mark\yt-vide-seoz\zig-out\bin\yt-vide-seoz.exe"
set "SEED=%R%\..\.zz-base-part\as-apps\ws-webs\sc-scra-webs\seeds.txt"
rem no labels in this file: an LF-only copy makes cmd lose them (garbled lines, "unknown task id")
if exist "%~dp0aa-conf-main.env" for /f "usebackq eol=# tokens=1,* delims==" %%a in ("%~dp0aa-conf-main.env") do (
if /i "%%a"=="CMDS_MISE" if not defined CMDS_MISE set "CMDS_MISE=%%b"
if /i "%%a"=="WO_DEVI_NAME" if not defined WO_DEVI_NAME set "WO_DEVI_NAME=%%b"
)
if not defined CMDS_MISE set "CMDS_MISE=mise"
cd /d "%R%"
if "%~1"=="wipz-sync" call "%CMDS_MISE%" exec -- "%WOZ%" wipz --live --logs-ters & call exit /b %%errorlevel%%
if "%~1"=="docs-sync" call "%CMDS_MISE%" exec -- "%WOZ%" docs sync --live --logs-ters & call exit /b %%errorlevel%%
if "%~1"=="secr-sync" call "%CMDS_MISE%" exec -- "%WOZ%" secr sync --live --logs-ters & call exit /b %%errorlevel%%
if "%~1"=="part-sync" call "%CMDS_MISE%" exec -- "%WOZ%" part sync --live --logs-ters & call exit /b %%errorlevel%%
if "%~1"=="code-sync" call "%CMDS_MISE%" exec -- "%WOZ%" sync --live --logs-ters & call exit /b %%errorlevel%%
if "%~1"=="sync-doct" call "%CMDS_MISE%" exec -- "%WOZ%" sync --live --logs-ters & call exit /b %%errorlevel%%
if "%~1"=="home-beat" call "%CMDS_MISE%" exec -- "%WOZ%" beat --live --logs-ters & call exit /b %%errorlevel%%
if "%~1"=="home-bkup-stat" call "%CMDS_MISE%" exec -- "%WOZ%" bkup stat --live --logs-ters & call exit /b %%errorlevel%%
if "%~1"=="home-bkup-nigh" call "%CMDS_MISE%" exec -- "%WOZ%" bkup nigh --live --logs-ters & call exit /b %%errorlevel%%
if "%~1"=="home-doct" call "%CMDS_MISE%" exec -- "%WOZ%" doct --logs-ters & call exit /b %%errorlevel%%
if "%~1"=="home-dril" call "%CMDS_MISE%" exec -- "%WOZ%" dril --live --logs-ters & call exit /b %%errorlevel%%
if "%~1"=="cicd-stat" call "%CMDS_MISE%" exec -- "%WOZ%" ci stat --logs-ters & call exit /b %%errorlevel%%
if "%~1"=="cicd-rele" call "%CMDS_MISE%" exec -- "%WOZ%" ci rele --logs-ters & call exit /b %%errorlevel%%
if "%~1"=="cicd-test" call "%CMDS_MISE%" exec -- "%WOZ%" ci test --logs-ters & call exit /b %%errorlevel%%
if "%~1"=="cicd-leak" call "%CMDS_MISE%" exec -- "%WOZ%" ci leak --logs-ters & call exit /b %%errorlevel%%
if "%~1"=="cicd-lock" call "%CMDS_MISE%" exec -- "%WOZ%" ci lock --logs-ters & call exit /b %%errorlevel%%
if "%~1"=="cicd-repr" call "%CMDS_MISE%" exec -- "%WOZ%" ci repr --logs-ters & call exit /b %%errorlevel%%
if "%~1"=="cicd-deps" call "%CMDS_MISE%" exec -- "%WOZ%" ci deps --logs-ters & call exit /b %%errorlevel%%
if "%~1"=="zigc-purg" powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0ps-zigc-purg.ps1" -Live & call exit /b %%errorlevel%%
if "%~1"=="scra-raws" call "%CMDS_MISE%" exec -- "%SCRA%" run --seed-file "%SEED%" --follow 800 --live --logs-ters & call exit /b %%errorlevel%%
if "%~1"=="scra-cars" call "%CMDS_MISE%" exec -- "%SCRA%" cars --live --logs-ters & call exit /b %%errorlevel%%
if "%~1"=="scra-inge" call "%CMDS_MISE%" exec -- "%SCRA%" ingest --live --logs-ters & call exit /b %%errorlevel%%
if "%~1"=="scra-cont" call "%CMDS_MISE%" exec -- "%SCRA%" cont --live --logs-ters & call exit /b %%errorlevel%%
if "%~1"=="scra-sync" call "%CMDS_MISE%" exec -- "%SCRA%" sync --live --logs-ters & call exit /b %%errorlevel%%
if "%~1"=="face-watc" call "%CMDS_MISE%" exec -- "%FBZ%" alive --acct all --logs-ters & call exit /b %%errorlevel%%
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
if "%~1"=="zalo-watc" call "%CMDS_MISE%" exec -- "%ZAZ%" alive --acct all --logs-ters & call exit /b %%errorlevel%%
rem car chain: one run per account line of aa-conf-accts.txt (column 2 = read chats, column 3 = car records); all run even if one fails; the exit code is the first failure
if "%~1"=="zalo-mess" call :each read zalo-mess & call exit /b %%errorlevel%%
if "%~1"=="text-cars" call :each cars text-cars & call exit /b %%errorlevel%%
if "%~1"=="bund-cars" call :each cars bund-cars & call exit /b %%errorlevel%%
if "%~1"=="spec-cars" goto :spec-cars
if "%~1"=="prod-cars" call :each cars prod-cars & call exit /b %%errorlevel%%
if "%~1"=="slow-cars" call :each cars slow-cars & call exit /b %%errorlevel%%
if "%~1"=="prod-part" call :each cars prod-part & call exit /b %%errorlevel%%
if "%~1"=="a011-post" goto :a011-post
if "%~1"=="desc-cars" call :each cars desc-cars & call exit /b %%errorlevel%%
if "%~1"=="bund-chek" call "%CMDS_MISE%" exec -- "%PBZ%" chek --nich cars --logs-ters & call echo. & call exit /b %%errorlevel%%
if "%~1"=="queu-cars" call "%CMDS_MISE%" exec -- "%PQZ%" runz --nich cars --live & call exit /b %%errorlevel%%
if "%~1"=="loca-clou" call "%CMDS_MISE%" exec -- "%DAZ%" sync --live --logs-ters & call exit /b %%errorlevel%%
if "%~1"=="loca-driv" call "%CMDS_MISE%" exec -- "%DRZ%" sync --live & call exit /b %%errorlevel%%
if "%~1"=="tick-scan" call "%CMDS_MISE%" exec -- "%SLZ%" scan --live & call exit /b %%errorlevel%%
if "%~1"=="heal-boar" call "%CMDS_MISE%" exec -- "%HBZ%" runz --live & call exit /b %%errorlevel%%
if "%~1"=="aler-dedu" call "%CMDS_MISE%" exec -- "%AXZ%" runz --live & call exit /b %%errorlevel%%
if "%~1"=="chat-dige" call "%CMDS_MISE%" exec -- "%GPZ%" dige --live & call exit /b %%errorlevel%%
if "%~1"=="cust-view" call "%CMDS_MISE%" exec -- "%CMZ%" bild --live & call exit /b %%errorlevel%%
if "%~1"=="data-back" call "%CMDS_MISE%" exec -- "%SQZ%" runz --live & call exit /b %%errorlevel%%
if "%~1"=="reti-poli" call "%CMDS_MISE%" exec -- "%RVZ%" runz --live & call exit /b %%errorlevel%%
if "%~1"=="repo-week" call "%CMDS_MISE%" exec -- "%WRZ%" make --live & call exit /b %%errorlevel%%
if "%~1"=="post-cars" call "%CMDS_MISE%" exec -- "%PPZ%" runz --nich cars & call exit /b %%errorlevel%%
if "%~1"=="rank-cars" call :each cars rank-cars & call exit /b %%errorlevel%%
if "%~1"=="prod-data" call :each cars prod-data & call exit /b %%errorlevel%%
if "%~1"=="seoz-cars" call "%CMDS_MISE%" exec -- "%YTZ%" runz --nich cars --live & call exit /b %%errorlevel%%
if "%~1"=="face-scra" call "%CMDS_MISE%" exec -- "%FBZ%" read feed --live --acct all --logs-ters & call exit /b %%errorlevel%%
if "%~1"=="skil-copy" powershell -NoProfile -ExecutionPolicy Bypass -File "%R%\as-apps\ai-mind\sk-skil-tool\ps-bins-inst.ps1" & call exit /b %%errorlevel%%
if "%~1"=="zalo-scra" (
rem the feed step runs even when one account failed to read; the exit code is the first failure; feed exit 3 = nothing new, not a failure
setlocal EnableDelayedExpansion
call "%CMDS_MISE%" exec -- "%ZAZ%" run read --live --acct all --logs-ters
set "RC1=!errorlevel!"
call "%CMDS_MISE%" exec -- "%ZAZ%" feed --live --acct all --logs-ters
set "RC2=!errorlevel!"
if "!RC2!"=="3" set "RC2=0"
if not "!RC1!"=="0" exit /b !RC1!
exit /b !RC2!
)
echo ba-cmds-wind.bat: unknown task id: %~1 1>&2
exit /b 2
rem %~1 = column that must be on (read or cars), %~2 = step; a step gets partner:folder as %~1 and the account as %~2
:each
if not exist "%ACCS%" echo ba-cmds-wind.bat: missing %ACCS% 1>&2 & exit /b 2
set "ERC=0"
for /f "usebackq eol=# tokens=1-4" %%a in ("%ACCS%") do if /i "%~1"=="read" (if /i "%%b"=="on" call :%~2 "%%d" %%a) else (if /i "%%c"=="on" call :%~2 "%%d" %%a)
exit /b %ERC%
rem %~1 = an exit code that is not a failure
:keep
if "%errorlevel%"=="%~1" exit /b 0
if "%ERC%"=="0" set "ERC=%errorlevel%"
exit /b 0
:zalo-mess
call "%CMDS_MISE%" exec -- "%ZLZ%" --pool %~1 --acct %~2 watch --max-checks 1
call :keep
exit /b 0
:text-cars
rem revi is a no-op while revi_enab is false (exit 2 = off, not a failure)
call "%CMDS_MISE%" exec -- "%VCZ%" sync --nich cars --pool %~1 --live --logs-ters
call :keep
call "%CMDS_MISE%" exec -- "%VCZ%" revi --nich cars --pool %~1 --live --logs-ters
call :keep 2
echo.
exit /b 0
:bund-cars
rem pb bund, mb link = DB only, mb copy = downloads, pi look = AI photo judge, dd hash = photo dHashes, dd find = duplicate groups + pric_lowe (mb dele moved to slow-cars)
call "%CMDS_MISE%" exec -- "%PBZ%" bund --nich cars --pool %~1 --live --logs-ters
call :keep
call "%CMDS_MISE%" exec -- "%MBZ%" link --nich cars --pool %~1 --live --logs-ters
call :keep
call "%CMDS_MISE%" exec -- "%MBZ%" copy --nich cars --pool %~1 --live --logs-ters
call :keep
rem pi look = AI judges new car photos from the local copies (4 AI calls per run; exit 4 = locked or blocked, a skip)
call "%CMDS_MISE%" exec -- "%PIZ%" look --nich cars --pool %~1 --live --max 4 --logs-ters
call :keep 4
call "%CMDS_MISE%" exec -- "%DDZ%" hash --nich cars --pool %~1 --live --logs-ters
call :keep
call "%CMDS_MISE%" exec -- "%DDZ%" find --nich cars --pool %~1 --live --logs-ters
call :keep
echo.
exit /b 0
:spec-cars
rem one run for all accounts (the spec DB is shared). spec sync = link dd groups to spec sheets, spec find = AI for misses (exit 4 = AI off), sync again = link the new sheets
set "POOLS="
call :each cars gather
if errorlevel 1 call exit /b %%errorlevel%%
if not defined POOLS exit /b 0
call "%CMDS_MISE%" exec -- "%PTZ%" spec sync --nich cars%POOLS% --live --logs-ters
call :keep
call "%CMDS_MISE%" exec -- "%PTZ%" spec find --nich cars%POOLS% --live --logs-ters
call :keep 4
call "%CMDS_MISE%" exec -- "%PTZ%" spec sync --nich cars%POOLS% --live --logs-ters
call :keep
echo.
exit /b %ERC%
:gather
set "POOLS=%POOLS% --pool %~1"
exit /b 0
:prod-cars
rem pm impo = products (pm quot moved to slow-cars)
call "%CMDS_MISE%" exec -- "%PMZ%" impo --nich cars --pool %~1 --live --logs-ters
call :keep
echo.
exit /b 0
:slow-cars
rem not needed to post, so off the fast chain: mb dele = media over 24h old deleted for good, pm quot = AI market price (exit 4 = AI off or locked, not a failure)
call "%CMDS_MISE%" exec -- "%MBZ%" dele --nich cars --pool %~1 --live --logs-ters
call :keep
call "%CMDS_MISE%" exec -- "%PMZ%" quot --nich cars --pool %~1 --live --logs-ters
call :keep 4
echo.
exit /b 0
:prod-part
if /i "%~2"=="a011" goto :prod-part-a011
call "%CMDS_MISE%" exec -- "%PPPZ%" runz --nich cars --pool %~1 --live --logs-ters
call :keep
echo.
exit /b 0
:prod-part-a011
rem a011 sorts by its own rules (its partner conf), over its own cars
call "%CMDS_MISE%" exec -- "%PPPZ%" runz --nich cars --part pa_0t24ksgt7xxs17m0qmjywkwga25q5v4qa --fold a000/b000/c000 --pool pa_0t24ksgt7xxs17m0qmjywkwga25q5v4qa:a000/b000/c000 --live --logs-ters
call :keep
rem then the scrubbed copy of each new sorted car (saved cars are skipped; AI only for new ones)
call "%CMDS_MISE%" exec -- "%PDZ%" scrb --nich cars --pool pa_0t24ksgt7xxs17m0qmjywkwga25q5v4qa:a000/b000/c000 --from pa_0t24ksgt7xxs17m0qmjywkwga25q5v4qa:a000/b000/c000 --live --logs-ters
call :keep
echo.
exit /b 0
:a011-post
rem partner a011: send the best ready car of its own cars to its cars_chat (else its own cloud chat); rank-cars and prod-data built them earlier in the chain (exit 4 = hours, caps or switched off)
set "ERC=0"
call "%CMDS_MISE%" exec -- "%ZPOZ%" cars --part pa_0t24ksgt7xxs17m0qmjywkwga25q5v4qa --pool pa_0t24ksgt7xxs17m0qmjywkwga25q5v4qa:a000/b000/c000 --live --logs-ters
call :keep 4
exit /b %ERC%
:desc-cars
rem rewr = AI title/desc rewrite, saved for draf; does nothing unless rewr_call.enab is true
call "%CMDS_MISE%" exec -- "%PDZ%" rewr --nich cars --pool %~1 --live --logs-ters
call :keep
call "%CMDS_MISE%" exec -- "%PDZ%" draf --nich cars --pool %~1 --live --logs-ters
call :keep
echo.
exit /b 0
:rank-cars
call "%CMDS_MISE%" exec -- "%RFZ%" runz --nich cars --pool %~1 --live --logs-ters
call :keep
echo.
exit /b 0
:prod-data
rem pj = one database per account with everything about each car (read by other apps); unchanged sources = nothing to do
call "%CMDS_MISE%" exec -- "%PJZ%" runz --nich cars --pool %~1 --live --logs-ters
call :keep
echo.
exit /b 0
@rem =======================___THIS_IS_THE_END___=======================
@rem ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
