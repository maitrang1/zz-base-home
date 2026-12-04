---
title: Upload Billeder og Data fra Ejendomslister til Google Drive
date: 2026-06-30
excerpt: Et enkelt link, simpel og let app. Alle kan uploade billeder og formulardata til deres eget Google Drive.
---

**Forudsætning:** En Google-konto og en gratis Cloudflare-konto. Det er det hele.

Del ét link. Folk åbner det, logger ind med Google, udfylder en kort formular og uploader billeder. Alt går direkte til deres eget Google Drive. Ingen server. Ingen opbevaringsgebyrer. Ingen app at installere.

## Hvad Der Gemmes I Drive

Hver upload opretter én mappe med tidsstempel. Indeni: billederne og en lille datafil med hvert gemt formularfelt — listetype, pris, areal, soveværelser, badeværelser, adresse og mere.

Mappen ligger på uploaderens eget drev. De ejer den.

## Saml Alt I Din E-mail — Eller Lad Være

Der er én indstilling i `config.js`: `autoShare`.

Sæt den til `true`. Hver upload deles automatisk til din Gmail. Alle lister ankommer ét sted, i dit Drive, uden at bede nogen om at sende dig noget.

Sæt den til `false`. Alle beholder deres upload privat. Du kan ikke se det. Godt for interne teams, hvor alle håndterer deres egne filer.

## Du Styrer Formularen

Formularen er klar til ejendomme: listetype, pris, areal, soveværelser, badeværelser, funktioner, adresse, region. Du kan ændre enhver etiket, tilføje muligheder, fjerne felter du ikke har brug for. Én fil. Ingen kode.

## Ingen Server, Ingen Omkostninger

Dette er en ren browser-app. Den kører i en browserfane. Ingen backend. Ingen database. Ingen månedlig regning.

Du hoster den gratis på Cloudflare Pages. Opsætningen tager cirka 15 minutter, én gang. Derefter deler du linket, og det kører af sig selv.

<div class="wrap-form">
<form class="cont-form" data-msg="the gg-drive upload tool">
<div class="cont-row">
<input id="cont-email" class="cont-email" type="email" name="email" placeholder="your@email.com" autocomplete="email" required>
<button class="nav-cta form" type="submit">SEND THE UPLOAD TOOL</button>
</div>
</form>
<p class="cont-status" aria-live="polite"></p>
</div>

> Skriv din e-mail. Vi sender et zip-fillink. Indeni de vigtigste filer:
> - `config.js` — den eneste fil du redigerer
> - `index.html` — appens brugergrænseflade
> - `browser-upload.js` — al logikken
> - `service-worker.js` — PWA-caching (hæv versionen ved hvert redeploy)
> - `deploy.js` — én kommando: hæver cache-versionen og deployer
> - `how-to-set-up.md` — opsætningsvejledning, fra nul til færdig
> - `how-to-use-it.md` — reference til deploy og brug

Åbn `how-to-set-up.md` først. Den guider dig igennem hvert trin — Google Cloud-projekt, OAuth-nøgle, én redigering i `config.js`, deploy. Ingen kodningsviden nødvendig.

Ét link. Billeder i Drive, data gemt, organiseret fra dag ét.

Billeder i Drive, ingen server, ingen roderi i indbakken — hvis dette værktøj har gjort det nemmere for dig, så giv mig en pølse. Lille ting, men det hjælper mig med at bygge det næste.

Din donation holder dette værktøj gratis for alle. Tak.
