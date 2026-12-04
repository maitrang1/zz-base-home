---
title: Foto's en gegevens van vastgoedaanbiedingen uploaden naar Google Drive
date: 2026-06-30
excerpt: Eén link, eenvoudige en lichte app. Iedereen uploadt foto's en formuliergegevens naar zijn eigen Google Drive.
---

**Vereist:** Een Google-account en een gratis Cloudflare-account. Dat is alles.

Deel één link. Mensen openen hem, loggen in met Google, vullen een kort formulier in en uploaden foto's. Alles gaat rechtstreeks naar hun eigen Google Drive. Geen server. Geen opslagkosten. Geen app om te installeren.

## Wat er in Drive wordt opgeslagen

Elke upload maakt een map met tijdstempel aan. Daarin: de foto's en een klein gegevensbestand met elk opgeslagen formulierveld — type aanbieding, prijs, oppervlakte, slaapkamers, badkamers, adres en meer.

De map staat in de eigen Drive van de uploader. Die is van hen.

## Alles centraal verzamelen in je e-mail — optioneel

In `config.js` staat één instelling: `autoShare`.

Zet hem op `true`. Elke upload wordt automatisch gedeeld met je Gmail. Alle aanbiedingen komen op één plek binnen, in je Drive, zonder dat je iemand hoeft te vragen iets te sturen.

Zet hem op `false`. Iedereen houdt zijn upload privé. Jij ziet het niet. Ideaal voor interne teams waarbij iedereen zijn eigen bestanden beheert.

## Volledig aanpasbaar formulier

Het formulier is klaar voor vastgoed: type aanbieding, prijs, oppervlakte, slaapkamers, badkamers, kenmerken, adres, provincie. Je kunt elk label aanpassen, opties toevoegen, velden verwijderen die je niet nodig hebt. Één bestand. Geen code.

## Geen server, geen kosten

Dit is een pure browser-app. Hij draait in een browsertabblad. Geen backend. Geen database. Geen maandelijkse rekening.

Je host hem gratis op Cloudflare Pages. De installatie duurt één keer ongeveer 15 minuten. Daarna deel je de link en hij draait vanzelf.

<div class="wrap-form">
<form class="cont-form" data-msg="the gg-drive upload tool">
<div class="cont-row">
<input id="cont-email" class="cont-email" type="email" name="email" placeholder="your@email.com" autocomplete="email" required>
<button class="nav-cta form" type="submit">SEND THE UPLOAD TOOL</button>
</div>
</form>
<p class="cont-status" aria-live="polite"></p>
</div>

> Typ je e-mail. We sturen een link naar een zip-bestand. Daarin de belangrijkste bestanden:
> - `config.js` — het enige bestand dat je aanpast
> - `index.html` — de interface van de app
> - `browser-upload.js` — alle logica
> - `service-worker.js` — PWA-caching (verhoog de versie bij elke herinstallatie)
> - `deploy.js` — één commando: verhoogt de cacheversie en installeert
> - `how-to-set-up.md` — installatiegids, van nul tot klaar
> - `how-to-use-it.md` — referentie voor installatie en gebruik

Open eerst `how-to-set-up.md`. Het begeleidt je door elke stap — Google Cloud-project, OAuth-sleutel, één aanpassing in `config.js`, installatie. Geen code nodig.

Foto's verdwijnen niet meer in e-mailthreads. Gegevens leven niet meer in iemands notities. Één link en alles staat in Drive, georganiseerd, vanaf dag één.

Foto's in Drive, geen server, geen rommel in de inbox — als dit je leven een stuk makkelijker heeft gemaakt, trakteer me op bitterballen. Gewoon als dankjewel, en het helpt me het volgende ding te bouwen.

Gratis te gebruiken. Doneer als het je geholpen heeft. Bedankt.
