---
title: 即時執行指令，然後安排它重複執行
date: 2026-09-21
excerpt: 輸入一個指令，在瀏覽器裡即時看它執行。接著設定讓它自動重複執行，用你選的時間或條件。
---

**需要：** 只要 Windows。這樣就好。

輸入一個指令。按下執行。即時看它跑起來。接著告訴它，想要的時候自己再跑一次。

## 輸入它，看它執行

像開網頁一樣打開它。輸入一個指令，按下執行，輸出會一行一行馬上顯示出來。不用找終端機視窗。不用等到跑完才看得到東西。

用同樣的方式啟動伺服器。它會持續運作，紀錄也持續更新，一鍵就能乾淨停止。連接埠不會留下任何東西。

## 再也不用重新輸入

你執行過的每個指令都會被儲存。點一下之前任何一個，就能再跑一次。

把常用的指令加上星號。給它們一個名稱和顏色，方便快速找到。同時開好幾個分頁，每個都有自己的資料夾和紀錄。搜尋所有內容，任何字詞，任何過去的輸出。

## 設定好就不用管了

這是終端機沒辦法幫你做到的部分。

選一個指令，再選它什麼時候執行。每天早上九點。只執行一次，在你選的日期。電腦開機的那一刻。檔案改變的那一刻。甚至插上充電器的那一刻。

你不用一直盯著時鐘看。應用程式會替你盯著，時間一到就馬上執行指令。

隨時點一下任務，就能看到它上次執行的時間，讀取真正的輸出結果。關閉任何任務都不會刪除它。之後隨時可以再打開。

<div class="wrap-form">
<form class="cont-form" data-msg="local command runner">
<div class="cont-row">
<input id="cont-email" class="cont-email" type="email" name="email" placeholder="your@email.com" autocomplete="email" required>
<button class="nav-cta form" type="submit">SEND THE CMD RUNNER</button>
</div>
</form>
<p class="cont-status" aria-live="polite"></p>
</div>

> 輸入你的電子郵件。我們會寄一個 zip 檔案連結給你。裡面是一個資料夾，`command-line-local-runner-2/`：
> - `00-start/` — 雙擊啟動器，每個系統各一個檔案
> - `bin-win/` — 程式本體（Windows），`cmd-run.exe`
> - `module/` — 排程器和指令引擎（原始碼）
> - `shared/` — 網頁伺服器（原始碼）
> - `ui-webs/` — 你在瀏覽器裡看到的頁面
>   - `css/` — 樣式（`base.css`、`input.css`、`sidebar.css`、`output.css`、`modals.css`、`responsive.css`、`tasks.css`）
>   - `js/` — 邏輯（`state-globals.js`、`tabs-manager.js`、`run-command.js`、`output-display.js`、`history-sidebar.js`、`browse-files.js`、`ui-controls.js`、`tasks-panel.js`、`init-startup.js`）
> - `ui-mini/` — 浮動面板版本（可選）
> - `.10-documents/` — 安裝指南與使用步驟

你不該還要記得去執行指令，也不該乾坐著等對的時機。輸入一次就好。讓它即時執行，或是讓它自己執行。

這次把時間精準調到秒，真的花了好幾個小時。如果它能安靜地替你把每天的例行工作做完，現在來一杯珍珠奶茶正好。

捐款能幫我做出下一個應用程式。謝謝你。
