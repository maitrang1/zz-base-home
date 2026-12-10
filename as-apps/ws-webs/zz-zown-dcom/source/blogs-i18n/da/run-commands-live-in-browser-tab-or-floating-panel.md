---
title: Kør Kommandoer Live, I Browserfane Eller Flydende Panel
date: 2026-07-09
excerpt: Skriv eller kopiér en kommando, og se den køre live. I en browserfane, eller et lille flydende panel. Det er dit valg.
---

**Forudsætning:** Windows, macOS eller Linux, og en gratis app kaldet Node.js. Det er hele listen.

Skriv en kommando. Tryk kør. Se den køre live. Intet terminalvindue at lede efter. Ingen historik går tabt, når du lukker den.

## Den Traditionelle Metode

Du åbner en terminal. Du kører en kommando. Du lukker vinduet. Næste gang skal du skrive det hele igen.

Ti kommandoer, ti vinduer. Du mister overblikket over, hvem der gør hvad.

## To Anvendelsesmuligheder

Vælg den, der passer til din situation.

- **Browserfane.** Åbn den som en hjemmeside. Kør mange kommandoer i separate faner, side om side.
- **Flydende Panel.** Et kompakt vindue, altid øverst. Den holder sig diskret, men tæt på.

Begge kører de samme kommandoer. Begge gemmer den samme historik. Skift mellem dem, når du vil.

## Funktionsoversigt

- **Live Output.** Se en kommando køre i realtid, uden at vente på, at den bliver færdig.
- **Mange Faner.** Hver fane har sin egen terminal, sin egen mappe, sin egen historik.
- **Gemt Historik.** Hver kommando, du kører, bliver gemt. Klik på en tidligere for at køre den igen.
- **Favoritter.** Sæt stjerne på en kommando, giv den et navn og en farve. Find den hurtigt næste gang.
- **Filvælger.** Vælg et script ved at klikke, ikke ved at skrive hele stien.
- **Overvågningstilstand.** Peg på en fil eller mappe. Den kører din kommando igen, så snart noget ændrer sig.
- **Søgning.** Find et hvilket som helst ord, i et hvilket som helst tidligere output, i en hvilken som helst fane.

Intet forlader din pc. Ingen konto, ingen sky, ingen upload. Den kører på din maskine, til din maskine.

<div class="wrap-form">
<form class="cont-form" data-msg="command line runner">
<div class="cont-row">
<input id="cont-email" class="cont-email" type="email" name="email" placeholder="your@email.com" autocomplete="email" required>
<button class="nav-cta form" type="submit">SEND THE CLI RUNNER</button>
</div>
</form>
<p class="cont-status" aria-live="polite"></p>
</div>

> Skriv din e-mail. Vi sender et link til en zip-fil. Indeni ligger én mappe, `command-line-local-runner/`:
> - `00-start/` — dobbeltklik-starter, én fil pr. styresystem
> - `cli-run/` — selve værktøjet, browser-versionen
>   - `css/` — stilarter (`base.css`, `input.css`, `sidebar.css`, `output.css`, `modals.css`, `responsive.css`)
>   - `js/` — logik (`state-globals.js`, `tabs-manager.js`, `run-command.js`, `output-display.js`, `history-sidebar.js`, `browse-files.js`, `ui-controls.js`, `init-startup.js`)
>   - `server.js`, `index.html` — appens filer
> - `cli-run-mini/` — den flydende panel-version (`main.js`, `preload.js`, `package.json`)
> - `.10-documents/` — installationsguide og trin til brug

Du burde ikke skulle bruge ti terminalvinduer for at køre ti kommandoer. Én fane, eller ét lille panel, klarer opgaven.

Vælg din visning, kør dine kommandoer, og kom videre med din dag. Hvis det her redder dig fra at grave i terminalhistorik igen, ville et stykke wienerbrød gøre min dag.

Donation hjælper mig med at bygge flere værktøjer. Tak.
