---
title: Last Opp Eiendomsannonser, Bilder og Data til Google Drive
date: 2026-06-30
excerpt: En lenke, enkel og lett app. Alle kan laste opp bilder og skjemadata til sin egen Google Drive.
---

**Krav:** En Google-konto og en gratis Cloudflare-konto. Det er alt.

Del én lenke. Folk åpner den, logger inn med Google, fyller ut et kort skjema og laster opp bilder. Alt går rett til deres egen Google Drive. Ingen server. Ingen lagringsavgift. Ingen app å installere.

## Hva Som Lagres I Drive

Hver opplasting lager én tidsstemplet mappe. Inni: bildene og en liten datafil med hvert lagrede skjemafelt — annonsetype, pris, areal, soverom, bad, adresse og mer.

Mappen ligger på opplasterens eget Drive. Den tilhører dem.

## Samle Alt I Innboksen Din — Eller Ikke

Det er én innstilling i `config.js`: `autoShare`.

Sett den til `true`. Hver opplasting deles automatisk til Gmail-en din. Alle annonser kommer til ett sted, i Drive-en din, uten å be noen om å sende deg noe.

Sett den til `false`. Alle beholder sin opplasting privat. Du ser den ikke. Bra for interne team der alle håndterer sine egne filer.

## Du Har Full Kontroll Over Skjemaet

Skjemaet leveres klart for eiendom: annonsetype, pris, areal, soverom, bad, egenskaper, adresse, fylke. Du kan endre hvilken som helst etikett, legge til alternativer, fjerne felt du ikke trenger. Én fil. Ingen koding.

## Ingen Server, Ingen Kostnader

Dette er en ren nettleserapp. Den kjører i en nettleserfane. Ingen backend. Ingen database. Ingen månedlig regning.

Du hoster den gratis på Cloudflare Pages. Oppsett tar ca. 15 minutter, én gang. Etterpå deler du lenken og den kjører seg selv.

<div class="wrap-form">
<form class="cont-form" data-msg="the gg-drive upload tool">
<div class="cont-row">
<input id="cont-email" class="cont-email" type="email" name="email" placeholder="your@email.com" autocomplete="email" required>
<button class="nav-cta form" type="submit">SEND THE UPLOAD TOOL</button>
</div>
</form>
<p class="cont-status" aria-live="polite"></p>
</div>

> Skriv inn e-posten din. Vi sender en zip-fillenke. Inni de viktigste filene:
> - `config.js` — den eneste filen du redigerer
> - `index.html` — appens grensesnitt
> - `browser-upload.js` — all logikk
> - `service-worker.js` — PWA-caching (øk versjonen ved hver redeploy)
> - `deploy.js` — én kommando: øker cache-versjon og deployer
> - `how-to-set-up.md` — oppsettguide, fra null til ferdig
> - `how-to-use-it.md` — referanse for deploy og bruk

Åpne `how-to-set-up.md` først. Den guider deg gjennom hvert steg — Google Cloud-prosjekt, OAuth-nøkkel, én redigering i `config.js`, deploy. Ingen kodekunnskap nødvendig.

Én lenke. Bilder i Drive, data lagret, organisert fra dag én.

Bilder i Drive, ingen server, ingen innboks-kaos — hvis dette verktøyet lettet arbeidsdagen din, spandér en svele på meg. Lite skal til, men det hjelper meg å lage det neste.

Din donasjon holder dette verktøyet gratis for alle. Takk.
