---
title: Mag-upload ng mga Larawan at Data ng Listahan ng Ari-arian sa Google Drive
date: 2026-06-30
excerpt: Isang link, simple at magaang na app. Sinuman ay maaaring mag-upload ng mga larawan at data ng form sa kanilang sariling Google Drive.
---

**Kinakailangan:** Isang Google account at isang libreng Cloudflare account. Iyon lang.

Magbahagi ng isang link. Binubuksan ito ng mga tao, nag-sign in sa Google, pinupunan ang isang maikling form, at nag-a-upload ng mga larawan. Lahat ay diretso sa kanilang sariling Google Drive. Walang server. Walang bayad sa storage. Walang app na kailangang i-install.

## Ano Ang Napupunta Sa Drive

Ang bawat upload ay gumagawa ng isang timestamped na folder. Sa loob: ang mga larawan at isang maliit na data file na may bawat naka-save na field ng form — uri ng listahan, presyo, lugar, kwarto, banyo, address, at iba pa.

Ang folder ay nasa Drive ng nag-upload. Kanya iyon.

## Pagsama-samahin Sa Iyong Email — O Hindi

May isang setting sa `config.js`: `autoShare`.

Itakda sa `true`. Ang bawat upload ay awtomatikong ibinabahagi sa iyong Gmail. Lahat ng listahan ay napupunta sa isang lugar, sa iyong Drive, nang hindi hihingi sa sinuman na magpadala ng kahit ano.

Itakda sa `false`. Ang bawat tao ay nagpapanatiling pribado ang kanilang upload. Hindi mo ito makikita. Maganda para sa mga internal na team kung saan ang bawat isa ay namamahala ng sariling mga file.

## Ikaw Ang May Kontrol Sa Form

Ang form ay handa na para sa real estate: uri ng listahan, presyo, lugar, kwarto, banyo, mga feature, address, lalawigan. Maaari mong baguhin ang anumang label, magdagdag ng mga opsyon, alisin ang mga field na hindi mo kailangan. Isang file. Walang coding.

## Walang Server, Walang Gastos

Ito ay isang purong browser app. Tumatakbo ito sa isang browser tab. Walang backend. Walang database. Walang buwanang bayarin.

I-host mo ito nang libre sa Cloudflare Pages. Ang setup ay tumatagal ng mga 15 minuto, isang beses. Pagkatapos nito, ibahagi ang link at tatakbo na ito nang mag-isa.

<div class="wrap-form">
<form class="cont-form" data-msg="the gg-drive upload tool">
<div class="cont-row">
<input id="cont-email" class="cont-email" type="email" name="email" placeholder="your@email.com" autocomplete="email" required>
<button class="nav-cta form" type="submit">SEND THE UPLOAD TOOL</button>
</div>
</form>
<p class="cont-status" aria-live="polite"></p>
</div>

> I-type ang iyong email. Magpapadala kami ng zip file link. Sa loob ang mga pangunahing file:
> - `config.js` — ang nag-iisang file na ine-edit mo
> - `index.html` — ang UI ng app
> - `browser-upload.js` — lahat ng logic
> - `service-worker.js` — PWA caching (itaas ang bersyon sa bawat redeploy)
> - `deploy.js` — isang utos: itataas ang cache version tapos mag-de-deploy
> - `how-to-set-up.md` — gabay sa setup, mula sa simula hanggang matapos
> - `how-to-use-it.md` — sanggunian para sa deploy at paggamit

Buksan muna ang `how-to-set-up.md`. Gagabay ito sa iyo sa bawat hakbang — Google Cloud project, OAuth key, isang edit sa `config.js`, deploy. Hindi kailangan ng kaalaman sa coding.

Isang link. Mga larawan sa Drive, data naka-save, organisado mula sa unang araw.

Mga larawan sa Drive, walang server, walang gulo sa inbox — kung nakatulong ang tool na ito sa iyo, bilhan mo ako ng fishball. Maliit lang iyon, pero malaking tulong para makagawa ng susunod na tool.

Ang iyong donasyon ay nagpapanatiling libre ang tool na ito para sa lahat. Maraming salamat.
