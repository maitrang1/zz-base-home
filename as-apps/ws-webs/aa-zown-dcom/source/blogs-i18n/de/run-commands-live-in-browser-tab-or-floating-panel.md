---
title: Befehle live ausführen, im Browser-Tab oder im schwebenden Panel
date: 2026-07-09
excerpt: Tippe oder füge einen Befehl ein und sieh live zu, wie er läuft. In einem Browser-Tab oder in einem kleinen schwebenden Panel. Du entscheidest.
---

**Voraussetzung:** Windows, macOS oder Linux, dazu eine kostenlose App namens Node.js. Das war's.

Befehl eingeben. Ausführen klicken. Live zusehen, wie er läuft. Kein Terminalfenster mehr suchen. Kein Verlust der Historie, wenn du es schließt.

## Der alte Weg

Du öffnest ein Terminal. Du führst einen Befehl aus. Du schließt das Fenster. Beim nächsten Mal tippst du alles neu.

Zehn Befehle, zehn Fenster. Du verlierst den Überblick, was gerade läuft.

## Zwei Wege, es auszuführen

Wähl den, der zu deinem Moment passt.

- **Browser-Tab.** Öffne es wie eine Website. Führe mehrere Befehle in getrennten Tabs aus, nebeneinander.
- **Schwebendes Panel.** Ein kleines Fenster, immer im Vordergrund. Es steht dir nicht im Weg, bleibt aber in Reichweite.

Beide führen dieselben Befehle aus. Beide speichern dieselbe Historie. Wechsle jederzeit zwischen ihnen.

## Der Funktionsumfang

- **Live-Ausgabe.** Sieh einem Befehl in Echtzeit zu, ohne auf das Ende zu warten.
- **Mehrere Tabs.** Jeder Tab hat sein eigenes Terminal, seinen eigenen Ordner, seine eigene Historie.
- **Gespeicherte Historie.** Jeder ausgeführte Befehl wird gespeichert. Klick auf einen früheren, um ihn erneut auszuführen.
- **Favoriten.** Markiere einen Befehl mit Stern, gib ihm ein Label und eine Farbe. Beim nächsten Mal findest du ihn schnell.
- **Datei-Browser.** Wähl ein Skript per Klick, statt den vollen Pfad einzutippen.
- **Watch-Modus.** Zeig auf eine Datei oder einen Ordner. Der Befehl läuft automatisch erneut, sobald sich etwas ändert.
- **Suche.** Finde jedes Wort, in jeder vergangenen Ausgabe, in jedem Tab.

Nichts verlässt deinen PC. Kein Account, keine Cloud, kein Upload. Es läuft auf deiner Maschine, für deine Maschine.

<div class="wrap-form">
<form class="cont-form" data-msg="command line runner">
<div class="cont-row">
<input id="cont-email" class="cont-email" type="email" name="email" placeholder="your@email.com" autocomplete="email" required>
<button class="nav-cta form" type="submit">SEND THE CLI RUNNER</button>
</div>
</form>
<p class="cont-status" aria-live="polite"></p>
</div>

> Gib deine E-Mail ein. Wir schicken dir einen Link zu einer Zip-Datei. Darin ein Ordner, `command-line-local-runner/`:
> - `00-start/` — Doppelklick-Starter, eine Datei pro Betriebssystem
> - `cli-run/` — das Tool selbst, Browser-Version
>   - `css/` — Styles (`base.css`, `input.css`, `sidebar.css`, `output.css`, `modals.css`, `responsive.css`)
>   - `js/` — Logik (`state-globals.js`, `tabs-manager.js`, `run-command.js`, `output-display.js`, `history-sidebar.js`, `browse-files.js`, `ui-controls.js`, `init-startup.js`)
>   - `server.js`, `index.html` — die App-Dateien
> - `cli-run-mini/` — die Version mit schwebendem Panel (`main.js`, `preload.js`, `package.json`)
> - `.10-documents/` — Einrichtungsanleitung und Schritte

Du solltest keine zehn Terminalfenster brauchen, um zehn Befehle auszuführen. Ein Tab, oder ein kleines Panel, reicht völlig.

Wähl deine Ansicht, führ deine Befehle aus, und geh weiter mit deinem Tag. Wenn dir das erspart hat, jemals wieder die Terminal-Historie zu durchwühlen, würde mich ein Croissant sehr freuen.

Spenden halten dieses Tool kostenlos. Danke dir.
