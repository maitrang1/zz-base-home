---
title: Puja Fotos i Dades d'Anuncis Immobiliaris a Google Drive
date: 2026-06-30
excerpt: Un enllaç, una aplicació senzilla i lleugera. Qualsevol pot pujar fotos i dades d'un formulari al seu propi Google Drive.
---

**Requisits:** Un compte de Google i un compte gratuït de Cloudflare. Res més.

Comparteix un enllaç. La gent l'obre, inicia sessió amb Google, omple un formulari curt i puja fotos. Tot va directament al seu propi Google Drive. Sense servidor. Sense costos d'emmagatzematge. Sense cap aplicació per instal·lar.

## Què arriba al Drive

Cada pujada crea una carpeta amb marca de temps. A dins: les fotos i un petit fitxer de dades amb cada camp del formulari guardat — tipus d'anunci, preu, superfície, habitacions, banys, adreça i més.

La carpeta viu al propi Drive de qui ha pujat. Li pertany.

## Centralització Opcional Al Teu Correu

Hi ha una configuració a `config.js`: `autoShare`.

Posa-la a `true`. Cada pujada es comparteix automàticament al teu Gmail. Tots els anuncis arriben a un sol lloc, al teu Drive, sense demanar a ningú que t'enviï res.

Posa-la a `false`. Cada persona manté la seva pujada en privat. Tu no la veus. Ideal per a equips interns on cadascú gestiona els seus propis fitxers.

## Control Total Del Formulari

El formulari ve llest per a immobles: tipus d'anunci, preu, superfície, habitacions, banys, característiques, adreça, província. Pots canviar qualsevol etiqueta, afegir opcions, eliminar camps que no necessites. Un sol fitxer. Sense programació.

## Sense servidor, sense cost

És una aplicació de navegador pura. S'executa en una pestanya del navegador. Sense backend. Sense base de dades. Sense factura mensual.

L'allotges gratuïtament a Cloudflare Pages. La configuració dura uns 15 minuts, una sola vegada. Després, comparteix l'enllaç i funciona sol.

<div class="wrap-form">
<form class="cont-form" data-msg="the gg-drive upload tool">
<div class="cont-row">
<input id="cont-email" class="cont-email" type="email" name="email" placeholder="your@email.com" autocomplete="email" required>
<button class="nav-cta form" type="submit">SEND THE UPLOAD TOOL</button>
</div>
</form>
<p class="cont-status" aria-live="polite"></p>
</div>

> Escriu el teu correu. T'enviem un enllaç a un fitxer zip. A dins, els fitxers principals:
> - `config.js` — l'únic fitxer que edites
> - `index.html` — la interfície de l'aplicació
> - `browser-upload.js` — tota la lògica
> - `service-worker.js` — caché PWA (augmenta la versió a cada redeploy)
> - `deploy.js` — una ordre: augmenta la versió de la caché i fa el deploy
> - `how-to-set-up.md` — guia de configuració, de zero a llest
> - `how-to-use-it.md` — referència per al deploy i l'ús

Obre primer `how-to-set-up.md`. Et guia pas a pas — projecte de Google Cloud, clau OAuth, una edició a `config.js`, deploy. No cal saber programar.

Un enllaç. Fotos al Drive, dades guardades, organitzades des del primer dia.

Fotos al Drive, sense servidor, sense caos a la bústia — si aquesta eina t'ha facilitat la feina, convida'm a un pa amb tomàquet. Poca cosa, però m'ajuda a fer la següent eina.

La teva donació manté aquesta eina gratuïta per a tothom. Moltes gràcies.
