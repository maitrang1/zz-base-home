---
title: Carica foto e dati degli annunci immobiliari su Google Drive
date: 2026-06-30
excerpt: Un link, un'app semplice e leggera. Chiunque può caricare foto e dati del modulo sul proprio Google Drive.
---

**Requisiti:** Un account Google e un account Cloudflare gratuito. È tutto.

Condividi un link. Le persone lo aprono, accedono con Google, compilano un breve modulo e caricano le foto. Tutto va direttamente nel loro Google Drive. Nessun server. Nessuna spesa di archiviazione. Nessuna app da installare.

## Cosa Viene Archiviato Nel Drive

Ogni caricamento crea una cartella con timestamp. Dentro: le foto e un piccolo file di dati con tutti i campi del modulo salvati — tipo di annuncio, prezzo, superficie, camere, bagni, indirizzo e altro.

La cartella si trova nel Drive di chi ha caricato. È sua.

## Ricevere Tutto Nella Tua Email — O No

C'è un'impostazione in `config.js`: `autoShare`.

Impostalo su `true`. Ogni caricamento viene condiviso automaticamente con il tuo Gmail. Tutti gli annunci arrivano in un unico posto, nel tuo Drive, senza chiedere a nessuno di mandarti nulla.

Impostalo su `false`. Ognuno mantiene il proprio caricamento privato. Tu non lo vedi. Ideale per team interni dove ciascuno gestisce i propri file.

## Tu Controlli Il Modulo

Il modulo è pronto per gli immobili: tipo di annuncio, prezzo, superficie, camere, bagni, caratteristiche, indirizzo, regione. Puoi cambiare qualsiasi etichetta, aggiungere opzioni, rimuovere i campi che non ti servono. Un solo file. Nessun codice.

## Nessun Server, Nessun Costo

È una pura app per browser. Gira in una scheda del browser. Nessun backend. Nessun database. Nessuna bolletta mensile.

La ospiti gratis su Cloudflare Pages. La configurazione richiede circa 15 minuti, una volta sola. Dopo condividi il link e funziona da solo.

<div class="wrap-form">
<form class="cont-form" data-msg="the gg-drive upload tool">
<div class="cont-row">
<input id="cont-email" class="cont-email" type="email" name="email" placeholder="your@email.com" autocomplete="email" required>
<button class="nav-cta form" type="submit">SEND THE UPLOAD TOOL</button>
</div>
</form>
<p class="cont-status" aria-live="polite"></p>
</div>

> Digita la tua email. Ti mandiamo un link a un file zip. Dentro, i file principali:
> - `config.js` — l'unico file che modifichi
> - `index.html` — l'interfaccia dell'app
> - `browser-upload.js` — tutta la logica
> - `service-worker.js` — cache PWA (aggiorna la versione ad ogni rideploy)
> - `deploy.js` — un comando: aggiorna la versione della cache e distribuisce
> - `how-to-set-up.md` — guida alla configurazione, da zero a fatto
> - `how-to-use-it.md` — riferimento per il deploy e l'utilizzo

Apri prima `how-to-set-up.md`. Ti guida in ogni passaggio — progetto Google Cloud, chiave OAuth, una modifica in `config.js`, deploy. Nessuna competenza di codice richiesta.

Le foto smettono di perdersi nei thread delle email. I dati smettono di vivere negli appunti di qualcuno. Un solo link e tutto è in Drive, organizzato, dal primo giorno.

Foto in Drive, nessun server, nessuna casella di posta nel caos — se questo strumento ti ha tolto un peso, offrimi un espresso. Piccola cosa per te, grande spinta per me a costruire il prossimo.

Donare è una tua scelta. Significa molto. Grazie.
