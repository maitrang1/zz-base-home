---
title: Kjør Kommandoer Live, I Nettleserfane Eller Flytende Panel
date: 2026-07-09
excerpt: Skriv inn eller lim inn en kommando, se den kjøre live. I en nettleserfane, eller et lite flytende panel. Du velger.
---

**Forutsetter:** Windows, macOS, eller Linux, og en gratis app kalt Node.js. Det er alt.

Skriv inn en kommando. Trykk kjør. Se den kjøre live. Ikke let etter noe terminalvindu. Ingen historikk går tapt når du lukker den.

## Den Gamle Måten

Du åpner en terminal. Du kjører en kommando. Du lukker vinduet. Neste gang må du skrive alt på nytt.

Ti kommandoer, ti vinduer. Du mister oversikten over hva som gjør hva.

## To Måter Å Kjøre Den På

Velg den som passer øyeblikket ditt.

- **Nettleserfane.** Åpne den som en nettside. Kjør mange kommandoer i separate faner, side om side.
- **Flytende Panel.** Et lite vindu, alltid øverst. Det er ikke i veien, men holder seg nær.

Begge kjører de samme kommandoene. Begge lagrer den samme historikken. Bytt mellom dem når du vil.

## Hva Du Får

- **Live Output.** Se en kommando kjøre i sanntid, uten å vente på at den blir ferdig.
- **Mange Faner.** Hver fane har sin egen terminal, sin egen mappe, sin egen historikk.
- **Lagret Historikk.** Hver kommando du kjører blir lagret. Klikk på en tidligere for å kjøre den igjen.
- **Favoritter.** Sett stjerne på en kommando, gi den et navn og en farge. Finn den raskt neste gang.
- **Filutforsker.** Velg et skript ved å klikke, ikke ved å skrive hele stien.
- **Overvåkningsmodus.** Pek på en fil eller mappe. Den kjører kommandoen din på nytt så snart noe endrer seg.
- **Søk.** Finn et hvilket som helst ord, i en hvilken som helst tidligere output, i en hvilken som helst fane.

Ingenting forlater PC-en din. Ingen konto, ingen sky, ingen opplasting. Den kjører på din maskin, for din maskin.

<div class="wrap-form">
<form class="cont-form" data-msg="command line runner">
<div class="cont-row">
<input id="cont-email" class="cont-email" type="email" name="email" placeholder="your@email.com" autocomplete="email" required>
<button class="nav-cta form" type="submit">SEND THE CLI RUNNER</button>
</div>
</form>
<p class="cont-status" aria-live="polite"></p>
</div>

> Skriv inn e-posten din. Vi sender en lenke til en zip-fil. Inni ligger én mappe, `command-line-local-runner/`:
> - `00-start/` — dobbeltklikk-starter, én fil per operativsystem
> - `cli-run/` — selve verktøyet, nettleserversjonen
>   - `css/` — stiler (`base.css`, `input.css`, `sidebar.css`, `output.css`, `modals.css`, `responsive.css`)
>   - `js/` — logikk (`state-globals.js`, `tabs-manager.js`, `run-command.js`, `output-display.js`, `history-sidebar.js`, `browse-files.js`, `ui-controls.js`, `init-startup.js`)
>   - `server.js`, `index.html` — app-filene
> - `cli-run-mini/` — den flytende panel-versjonen (`main.js`, `preload.js`, `package.json`)
> - `.10-documents/` — installasjonsguide og bruksstegene

Du burde ikke trenge ti terminalvinduer for å kjøre ti kommandoer. Én fane, eller ett lite panel, gjør jobben.

Velg visningen din, kjør kommandoene dine, og fortsett med dagen din. Hvis dette reddet deg fra å grave i terminalhistorikk igjen, ville en skillingsbolle gjort dagen min.

Donasjon hjelper meg å lage flere verktøy. Takk.
