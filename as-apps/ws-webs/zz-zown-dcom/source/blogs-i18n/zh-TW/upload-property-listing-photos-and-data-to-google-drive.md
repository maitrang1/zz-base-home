---
title: 上傳房產清單照片與資料到 Google 雲端硬碟
date: 2026-06-30
excerpt: 一個連結，簡單輕巧的應用程式。任何人都能將照片和表單資料上傳到自己的 Google 雲端硬碟。
---

**系統需求：** 一個 Google 帳號和一個免費的 Cloudflare 帳號。就這樣。

分享一個連結。對方打開它，用 Google 登入，填寫簡短表單並上傳照片。所有資料直接進入他們自己的 Google 雲端硬碟。沒有伺服器。沒有儲存費用。不需要安裝任何應用程式。

## 上傳後的雲端硬碟結構

每次上傳會建立一個附有時間戳記的資料夾。裡面有：照片，以及一個記錄所有表單欄位的小型資料檔案——清單類型、價格、坪數、臥室、衛浴、地址等。

資料夾存在上傳者自己的雲端硬碟裡。歸他們所有。

## 是否集中彙整至你的信箱

`config.js` 裡有一個設定：`autoShare`。

設為 `true`。每次上傳都會自動分享到你的 Gmail。所有清單集中在一個地方，在你的雲端硬碟裡，不需要請任何人傳送。

設為 `false`。每個人的上傳保持私密。你看不到。適合內部團隊，讓每個人管理自己的檔案。

## 表單內容完全由你掌控

表單已為房地產預設好：清單類型、價格、坪數、臥室、衛浴、特色、地址、縣市。你可以修改任何標籤、新增選項、刪除不需要的欄位。一個檔案。不需要寫程式。

## 無需伺服器，零費用

這是純瀏覽器應用程式。在瀏覽器分頁裡執行。沒有後端。沒有資料庫。沒有月費帳單。

免費託管在 Cloudflare Pages。設定一次，大約 15 分鐘。之後分享連結，它就自動運作。

<div class="wrap-form">
<form class="cont-form" data-msg="the gg-drive upload app">
<div class="cont-row">
<input id="cont-email" class="cont-email" type="email" name="email" placeholder="your@email.com" autocomplete="email" required>
<button class="nav-cta form" type="submit">SEND THE UPLOAD APP</button>
</div>
</form>
<p class="cont-status" aria-live="polite"></p>
</div>

> 輸入你的電子郵件。我們會寄送 zip 檔案連結。裡面的主要檔案：
> - `config.js` — 唯一需要編輯的檔案
> - `index.html` — 應用程式介面
> - `browser-upload.js` — 所有邏輯
> - `service-worker.js` — PWA 快取（每次重新部署時更新版本號）
> - `deploy.js` — 一個指令：更新快取版本後部署
> - `how-to-set-up.md` — 設定指南，從零到完成
> - `how-to-use-it.md` — 部署與使用說明

先打開 `how-to-set-up.md`。它會帶你走過每個步驟——Google Cloud 專案、OAuth 金鑰、在 `config.js` 裡做一處修改、部署。不需要會寫程式。

一個連結。照片在雲端硬碟，資料已儲存，從第一天起就井井有條。

照片進雲端、沒有伺服器、信箱不再亂——如果這應用程式幫你省了麻煩，請我喝一杯珍珠奶茶吧。小小心意，但夠我繼續做下一個應用程式。

捐款讓這個應用程式對所有人保持免費。謝謝你。
