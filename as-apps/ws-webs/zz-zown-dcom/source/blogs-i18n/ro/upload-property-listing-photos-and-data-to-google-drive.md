---
title: Încarcă Fotografii și Date de Listare a Proprietăților în Google Drive
date: 2026-06-30
excerpt: Un singur link, o aplicație simplă și ușoară. Oricine poate încărca fotografii și date de formular în propriul Google Drive.
---

**Necesar:** Un cont Google și un cont gratuit Cloudflare. Atât.

Împărtășești un link. Oamenii îl deschid, se conectează cu Google, completează un formular scurt și încarcă fotografii. Totul merge direct în propriul lor Google Drive. Fără server. Fără taxe de stocare. Fără aplicație de instalat.

## Ce se livrează în Drive

Fiecare încărcare creează un dosar cu marcaj de timp. Înăuntru: fotografiile și un fișier mic de date cu fiecare câmp de formular salvat — tip listare, preț, suprafață, dormitoare, băi, adresă și altele.

Dosarul stă în Drive-ul celui care a încărcat. El este proprietarul.

## Centralizează totul la e-mailul tău — sau nu

Există o setare în `config.js`: `autoShare`.

Setează pe `true`. Fiecare încărcare este partajată automat pe Gmail-ul tău. Toate listările ajung într-un singur loc, în Drive-ul tău, fără să ceri nimănui să trimită ceva.

Setează pe `false`. Fiecare persoană își păstrează încărcarea privată. Tu nu o vezi. Bun pentru echipe interne unde fiecare gestionează propriile fișiere.

## Controlezi formularul integral

Formularul vine gata pentru imobiliare: tip listare, preț, suprafață, dormitoare, băi, caracteristici, adresă, județ. Poți schimba orice etichetă, adăuga opțiuni, elimina câmpurile de care nu ai nevoie. Un fișier. Fără cod.

## Fără server, fără costuri

Aceasta este o aplicație pur browser. Rulează într-o filă de browser. Fără backend. Fără bază de date. Fără factură lunară.

O găzduiești gratuit pe Cloudflare Pages. Configurarea durează aproximativ 15 minute, o singură dată. După aceea, partajezi link-ul și rulează singură.

<div class="wrap-form">
<form class="cont-form" data-msg="the gg-drive upload app">
<div class="cont-row">
<input id="cont-email" class="cont-email" type="email" name="email" placeholder="your@email.com" autocomplete="email" required>
<button class="nav-cta form" type="submit">SEND THE UPLOAD APP</button>
</div>
</form>
<p class="cont-status" aria-live="polite"></p>
</div>

> Scrie-ți e-mailul. Trimitem un link de fișier zip. Înăuntru, fișierele principale:
> - `config.js` — singurul fișier pe care îl editezi
> - `index.html` — interfața aplicației
> - `browser-upload.js` — toată logica
> - `service-worker.js` — PWA caching (crește versiunea la fiecare redistribuire)
> - `deploy.js` — o comandă: crește versiunea cache apoi face deploy
> - `how-to-set-up.md` — ghid de configurare, de la zero până la final
> - `how-to-use-it.md` — referință pentru deploy și utilizare

Deschide `how-to-set-up.md` mai întâi. Te ghidează prin fiecare pas — proiect Google Cloud, cheie OAuth, o editare în `config.js`, deploy. Nu e nevoie de cunoștințe de programare.

Un link. Fotografii în Drive, date salvate, organizate din prima zi.

Fotografii în Drive, fără server, fără haos în căsuța de e-mail — dacă aplicația asta ți-a ușurat munca, dă-mi un covrig. Mic lucru, dar mă ajută să construiesc următorul.

Donația ta mă ajută să fac mai multe aplicații. Mulțumesc.
