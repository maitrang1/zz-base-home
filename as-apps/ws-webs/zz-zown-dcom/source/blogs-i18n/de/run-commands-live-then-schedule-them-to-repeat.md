---
title: Befehle Live Ausführen, Dann Zur Wiederholung Einplanen
date: 2026-09-21
excerpt: Gib einen Befehl ein und sieh live zu, wie er in deinem Browser läuft. Dann stell ihn so ein, dass er von allein wieder läuft, mit einem Timer oder Auslöser deiner Wahl.
---

**Benötigt:** Windows. Das ist alles.

Gib einen Befehl ein. Drück auf Ausführen. Sieh live zu, wie er läuft. Dann sag ihm, dass er von allein wieder laufen soll, wann immer du willst.

## Eingeben, Laufen Sehen

Öffne es wie eine Webseite. Gib einen Befehl ein, drück auf Ausführen, und die Ausgabe erscheint Zeile für Zeile, in Echtzeit. Kein Terminalfenster, das du suchen musst. Kein Warten, bis alles fertig ist, bevor du etwas siehst.

Starte einen Server auf dieselbe Weise. Er läuft weiter, sein Log läuft weiter, und ein Klick stoppt ihn sauber. Am Port bleibt nichts hängen.

## Nie Wieder Neu Eingeben

Jeder Befehl, den du ausführst, wird gespeichert. Klick auf einen alten, um ihn erneut auszuführen.

Markiere die, die du oft brauchst, mit einem Stern. Gib ihnen ein Label und eine Farbe, damit du sie schnell findest. Öffne mehrere Tabs gleichzeitig, jeder mit eigenem Ordner und eigener Historie. Durchsuche alles, jedes Wort, jede frühere Ausgabe.

## Einrichten Und Vergessen

Das kann ein Terminal für dich nicht.

Wähl einen Befehl, dann wähl, wann er läuft. Jeden Tag um 9 Uhr. Nur einmal, an einem Datum deiner Wahl. In dem Moment, in dem dein Computer startet. In dem Moment, in dem sich eine Datei ändert. Sogar in dem Moment, in dem du dein Ladegerät einsteckst.

Du musst nicht ständig auf die Uhr schauen. Das Tool tut es für dich und führt den Befehl genau in dem Moment aus, in dem er fällig ist.

Klick jederzeit auf einen Job, um zu sehen, wann er zuletzt lief, und lies seine echte Ausgabe. Schalte einen Job aus, ohne ihn zu löschen. Schalte ihn später wieder ein.

<div class="wrap-form">
<form class="cont-form" data-msg="local command runner">
<div class="cont-row">
<input id="cont-email" class="cont-email" type="email" name="email" placeholder="your@email.com" autocomplete="email" required>
<button class="nav-cta form" type="submit">SEND THE CMD RUNNER</button>
</div>
</form>
<p class="cont-status" aria-live="polite"></p>
</div>

> Gib deine E-Mail ein. Wir schicken dir einen Link zur Zip-Datei. Darin ein Ordner, `command-line-local-runner-2/`:
> - `00-start/` — Starter zum Doppelklicken, eine Datei pro System
> - `bin-win/` — das Programm (Windows), `cmd-run.exe`
> - `module/` — Scheduler und Befehls-Engine (Quellcode)
> - `shared/` — der Webserver (Quellcode)
> - `ui-webs/` — die Seite, die du im Browser siehst
>   - `css/` — Stile (`base.css`, `input.css`, `sidebar.css`, `output.css`, `modals.css`, `responsive.css`, `tasks.css`)
>   - `js/` — Logik (`state-globals.js`, `tabs-manager.js`, `run-command.js`, `output-display.js`, `history-sidebar.js`, `browse-files.js`, `ui-controls.js`, `tasks-panel.js`, `init-startup.js`)
> - `ui-mini/` — die schwebende Panel-Version (optional)
> - `.10-documents/` — Einrichtungsanleitung und Bedienschritte

Du solltest dir nicht merken müssen, einen Befehl auszuführen, oder dasitzen und auf den richtigen Moment warten. Gib ihn einmal ein. Lass ihn live laufen, oder lass ihn sich selbst laufen.

Diesmal hat es echte Stunden gekostet, das Timing auf die Sekunde genau hinzubekommen. Wenn es dir jetzt still deine täglichen Aufgaben abnimmt, käme mir ein Eistee gerade recht.

Spenden helfen mir, das nächste Tool zu bauen. Danke.
