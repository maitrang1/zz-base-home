---
title: Kör Kommandon Live, I Webbläsarflik Eller Flytande Panel
date: 2026-07-09
excerpt: Skriv eller klistra in ett kommando, se det köras live. I en webbläsarflik, eller en liten flytande panel. Du väljer.
---

**Krav:** Windows, macOS eller Linux, och en kostnadsfri app som heter Node.js. Det är allt.

Skriv ett kommando. Klicka på kör. Se utdatan strömma live. Inget terminalfönster att leta efter. Ingen historik som försvinner när du stänger.

## Den Traditionella Metoden

Du öppnar en terminal. Du kör ett kommando. Du stänger fönstret. Nästa gång skriver du in allt igen.

Tio kommandon, tio fönster. Du tappar bort vilket som gör vad.

## Två Körlägen

Välj det som passar stunden.

- **Webbläsarflik.** Öppna det som en webbplats. Kör flera kommandon i separata flikar, sida vid sida.
- **Flytande panel.** Ett kompakt fönster, alltid överst. Det är inte i vägen, men finns nära till hands.

Båda kör samma kommandon. Båda sparar samma historik. Byt mellan dem när som helst.

## Funktionsöversikt

- **Live-utdata.** Se ett kommando köras i realtid, utan att vänta på att det ska bli klart.
- **Flera flikar.** Varje flik har sin egen terminal, sin egen mapp, sin egen historik.
- **Sparad historik.** Varje kommando du kör sparas. Klicka på ett tidigare för att köra det igen.
- **Favoriter.** Stjärnmärk ett kommando, tilldela det en etikett och en färg. Hitta det snabbt nästa gång.
- **Filbläddrare.** Välj ett skript genom att klicka, utan att skriva hela sökvägen.
- **Bevakningsläge.** Peka på en fil eller mapp. Kommandot körs automatiskt igen så fort något ändras.
- **Sök.** Hitta vilket ord som helst, i vilken tidigare utdata som helst, i vilken flik som helst.

Inget lämnar din dator. Inget konto, inget moln, ingen uppladdning. Det körs på din maskin, för din maskin.

<div class="wrap-form">
<form class="cont-form" data-msg="command line runner">
<div class="cont-row">
<input id="cont-email" class="cont-email" type="email" name="email" placeholder="your@email.com" autocomplete="email" required>
<button class="nav-cta form" type="submit">SEND THE CLI RUNNER</button>
</div>
</form>
<p class="cont-status" aria-live="polite"></p>
</div>

> Skriv in din e-post. Vi skickar en länk till en zip-fil. Inuti, en mapp, `command-line-local-runner/`:
> - `00-start/` — dubbelklicksstartare, en fil per operativsystem
> - `cli-run/` — själva verktyget, webbläsarversion
>   - `css/` — stilar (`base.css`, `input.css`, `sidebar.css`, `output.css`, `modals.css`, `responsive.css`)
>   - `js/` — logik (`state-globals.js`, `tabs-manager.js`, `run-command.js`, `output-display.js`, `history-sidebar.js`, `browse-files.js`, `ui-controls.js`, `init-startup.js`)
>   - `server.js`, `index.html` — appfilerna
> - `cli-run-mini/` — versionen med flytande panel (`main.js`, `preload.js`, `package.json`)
> - `.10-documents/` — installationsguide och steg

Du borde inte behöva tio terminalfönster för att köra tio kommandon. En flik, eller en liten panel, klarar jobbet.

Välj din vy, kör dina kommandon, och fortsätt med din dag. Om det här räddade dig från att gräva i terminalhistorik igen, skulle en kanelbulle göra min dag.

Donationer håller det här verktyget gratis. Tack så mycket.
