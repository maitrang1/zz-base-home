---
title: Spúšťaj Príkazy Naživo, Potom Naplánuj Ich Opakovanie
date: 2026-09-21
excerpt: Napíš príkaz, sleduj ho bežať naživo v prehliadači. Potom ho nastav, aby znova bežal sám od seba, na časovač alebo spúšťač, ktorý si vyberieš.
---

**Vyžaduje:** Iba Windows. To je všetko.

Napíš príkaz. Stlač spustiť. Sleduj ho bežať naživo. Potom mu povedz, aby znova bežal sám, kedykoľvek budeš chcieť.

## Napíš To, Pozri Sa Ako To Beží

Otvor to ako webovú stránku. Napíš príkaz, stlač spustiť, a výstup sa zobrazí riadok po riadku, hneď ako sa to deje. Nemusíš hľadať okno terminálu. Nemusíš čakať, kým to skončí, aby si niečo videl.

Spusti server rovnakým spôsobom. Ďalej beží, jeho záznam ďalej plynie, a jedno kliknutie ho čisto zastaví. Na porte nič nezostáva visieť.

## Už Nikdy To Nepíš Znova

Každý príkaz, ktorý spustíš, sa uloží. Klikni na ktorýkoľvek starší, aby si ho spustil znova.

Označ hviezdičkou tie, ktoré používaš často. Daj im štítok a farbu, aby si ich rýchlo našiel. Otvor niekoľko kariet naraz, každá s vlastným priečinkom a vlastnou históriou. Prehľadaj čokoľvek, akékoľvek slovo, akýkoľvek minulý výstup.

## Nastav A Zabudni

Toto je časť, ktorú terminál za teba neurobí.

Vyber príkaz, potom vyber, kedy sa spustí. Každý deň o 9 ráno. Iba raz, v deň, ktorý si vyberieš. V okamihu, keď sa zapne tvoj počítač. V okamihu, keď sa zmení súbor. Dokonca aj v okamihu, keď zapojíš nabíjačku.

Nemusíš sám sledovať hodiny. Táto aplikácia ich sleduje za teba a spustí príkaz presne v správnej chvíli.

Klikni na úlohu kedykoľvek, aby si videl, kedy naposledy bežala, a prečítaj si jej skutočný výstup. Vypni ktorúkoľvek úlohu bez toho, aby si ju vymazal. Zapni ju znova neskôr.

<div class="wrap-form">
<form class="cont-form" data-msg="local command runner">
<div class="cont-row">
<input id="cont-email" class="cont-email" type="email" name="email" placeholder="your@email.com" autocomplete="email" required>
<button class="nav-cta form" type="submit">SEND THE CMD RUNNER</button>
</div>
</form>
<p class="cont-status" aria-live="polite"></p>
</div>

> Napíš svoj e-mail. Pošleme ti odkaz na zip súbor. Vnútri jeden priečinok, `command-line-local-runner-2/`:
> - `00-start/` — spúšťač na dvojklik, jeden súbor pre každý systém
> - `bin-win/` — samotný program (Windows), `cmd-run.exe`
> - `module/` — plánovač a jadro na spúšťanie príkazov (zdrojový kód)
> - `shared/` — webový server (zdrojový kód)
> - `ui-webs/` — stránka, ktorú vidíš v prehliadači
>   - `css/` — štýly (`base.css`, `input.css`, `sidebar.css`, `output.css`, `modals.css`, `responsive.css`, `tasks.css`)
>   - `js/` — logika (`state-globals.js`, `tabs-manager.js`, `run-command.js`, `output-display.js`, `history-sidebar.js`, `browse-files.js`, `ui-controls.js`, `tasks-panel.js`, `init-startup.js`)
> - `ui-mini/` — verzia s plávajúcim panelom (voliteľné)
> - `.10-documents/` — návod na inštaláciu a použitie

Nemalo by ti to nútiť pamätať si spustenie príkazu, ani sedieť a čakať na správnu chvíľu. Napíš to raz. Nech to beží naživo, alebo nech to beží samo.

Doladiť časovanie na sekundu presne mi zabralo naozaj hodiny práce. Keby to potichu začalo robiť tvoje každodenné úlohy za teba, ľadový čaj by teraz padol vhod.

Dary mi pomáhajú postaviť ďalšiu aplikáciu. Ďakujem.
