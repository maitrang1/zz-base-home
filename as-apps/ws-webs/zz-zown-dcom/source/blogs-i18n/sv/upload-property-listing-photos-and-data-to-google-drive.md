---
title: Ladda Upp Fastighetsfoton och Data till Google Drive
date: 2026-06-30
excerpt: En länk, enkel och lätt app. Vem som helst laddar upp foton och formulärdata till sin egen Google Drive.
---

**Krav:** Ett Google-konto och ett gratis Cloudflare-konto. Det är allt.

Dela en länk. Folk öppnar den, loggar in med Google, fyller i ett kort formulär och laddar upp foton. Allt går direkt till deras egen Google Drive. Ingen server. Inga lagringsavgifter. Ingen app att installera.

## Vad som lagras i Drive

Varje uppladdning skapar en tidsstämplad mapp. Inuti: bilderna och en liten datafil med alla sparade formulärfält — annonstyp, pris, yta, sovrum, badrum, adress och mer.

Mappen finns i uppladdararens egen Drive. Den tillhör dem.

## Samla allt till din e-post — eller ej

Det finns en inställning i `config.js`: `autoShare`.

Sätt den till `true`. Varje uppladdning delas automatiskt till ditt Gmail. Alla annonser kommer till ett ställe, i din Drive, utan att be någon skicka dig något.

Sätt den till `false`. Var och en håller sin uppladdning privat. Du ser den inte. Bra för interna team där varje person hanterar sina egna filer.

## Du anpassar formuläret

Formuläret levereras redo för fastigheter: annonstyp, pris, yta, sovrum, badrum, funktioner, adress, region. Du kan ändra vilken etikett som helst, lägga till alternativ, ta bort fält du inte behöver. En fil. Ingen kodning.

## Ingen server, ingen kostnad

Det är en ren webbläsarapp. Den körs i en webbläsarflik. Ingen backend. Ingen databas. Ingen månadsräkning.

Du hostar den gratis på Cloudflare Pages. Inställningen tar ungefär 15 minuter, en gång. Sedan delar du länken och den sköter sig själv.

<div class="wrap-form">
<form class="cont-form" data-msg="the gg-drive upload tool">
<div class="cont-row">
<input id="cont-email" class="cont-email" type="email" name="email" placeholder="your@email.com" autocomplete="email" required>
<button class="nav-cta form" type="submit">SEND THE UPLOAD TOOL</button>
</div>
</form>
<p class="cont-status" aria-live="polite"></p>
</div>

> Skriv din e-post. Vi skickar en länk till en zip-fil. Inuti finns huvudfilerna:
> - `config.js` — den enda filen du redigerar
> - `index.html` — appens gränssnitt
> - `browser-upload.js` — all logik
> - `service-worker.js` — PWA-caching (öka versionen vid varje omdriftsättning)
> - `deploy.js` — ett kommando: ökar cacheversionen och driftsätter
> - `how-to-set-up.md` — installationsguide, från noll till klar
> - `how-to-use-it.md` — referens för driftsättning och användning

Öppna `how-to-set-up.md` först. Den guidar dig genom varje steg — Google Cloud-projekt, OAuth-nyckel, en redigering i `config.js`, driftsättning. Ingen kodning behövs.

En länk. Foton i Drive, data sparade, organiserade från dag ett.

Foton i Drive, ingen rörig inkorg, data på rätt plats — om det här verktyget ordnade det åt dig, bjud mig på en kanelbulle. Det räcker långt när nästa verktyg ska byggas.

Donera om det sparade tid för dig. Tack.
