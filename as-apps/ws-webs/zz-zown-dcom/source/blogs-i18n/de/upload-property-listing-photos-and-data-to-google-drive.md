---
title: Immobilienfotos und -daten auf Google Drive hochladen
date: 2026-06-30
excerpt: Ein Link, eine einfache und leichte App. Jeder lädt Fotos und Formulardaten in sein eigenes Google Drive hoch.
---

**Erforderlich:** Ein Google-Konto und ein kostenloses Cloudflare-Konto. Das ist alles.

Teile einen Link. Die Leute öffnen ihn, melden sich mit Google an, füllen ein kurzes Formular aus und laden Fotos hoch. Alles geht direkt in ihr eigenes Google Drive. Kein Server. Keine Speichergebühren. Keine App zum Installieren.

## Was in Drive landet

Jeder Upload erstellt einen Ordner mit Zeitstempel. Darin: die Fotos und eine kleine Datendatei mit jedem gespeicherten Formularfeld — Objekttyp, Preis, Fläche, Zimmer, Bäder, Adresse und mehr.

Der Ordner liegt im eigenen Drive des Uploaders. Er gehört ihm.

## Alles per E-Mail empfangen — oder nicht

In `config.js` gibt es eine Einstellung: `autoShare`.

Auf `true` setzen. Jeder Upload wird automatisch in deinem Gmail geteilt. Alle Angebote kommen an einem Ort an, in deinem Drive, ohne jemanden zu bitten, dir etwas zu schicken.

Auf `false` setzen. Jede Person behält ihren Upload privat. Du siehst ihn nicht. Gut für interne Teams, bei denen jeder seine eigenen Dateien verwaltet.

## Individuell anpassbares Formular

Das Formular kommt fertig für Immobilien: Objekttyp, Preis, Fläche, Zimmer, Bäder, Ausstattung, Adresse, Bundesland. Du kannst jede Beschriftung ändern, Optionen hinzufügen, nicht benötigte Felder entfernen. Eine Datei. Kein Code.

## Kein Server, keine Kosten

Das ist eine reine Browser-App. Sie läuft in einem Browser-Tab. Kein Backend. Keine Datenbank. Keine monatliche Rechnung.

Du hostest sie kostenlos auf Cloudflare Pages. Die Einrichtung dauert einmalig etwa 15 Minuten. Danach teilst du den Link und er läuft von selbst.

<div class="wrap-form">
<form class="cont-form" data-msg="the gg-drive upload tool">
<div class="cont-row">
<input id="cont-email" class="cont-email" type="email" name="email" placeholder="your@email.com" autocomplete="email" required>
<button class="nav-cta form" type="submit">SEND THE UPLOAD TOOL</button>
</div>
</form>
<p class="cont-status" aria-live="polite"></p>
</div>

> Gib deine E-Mail ein. Wir schicken dir einen Zip-Datei-Link. Darin die wichtigsten Dateien:
> - `config.js` — die einzige Datei, die du bearbeitest
> - `index.html` — die App-Oberfläche
> - `browser-upload.js` — die gesamte Logik
> - `service-worker.js` — PWA-Caching (Version bei jedem Redeploy erhöhen)
> - `deploy.js` — ein Befehl: Cache-Version erhöhen und deployen
> - `how-to-set-up.md` — Einrichtungsanleitung, von null bis fertig
> - `how-to-use-it.md` — Referenz für Deployment und Nutzung

Öffne zuerst `how-to-set-up.md`. Es führt dich durch jeden Schritt — Google-Cloud-Projekt, OAuth-Schlüssel, eine Änderung in `config.js`, Deployment. Kein Code nötig.

Fotos gehen nicht mehr in E-Mail-Threads verloren. Daten leben nicht mehr in den Notizen von jemandem. Ein Link, und alles ist vom ersten Tag an geordnet in Drive.

Fotos sicher in Drive, kein Server, kein Postfach-Chaos — wenn das dein Leben leichter gemacht hat, kauf mir eine Bratwurst. Nicht als Pflicht, einfach weil's schön wäre und mir hilft, das nächste Ding zu bauen.

Eine kleine Spende hilft mir sehr. Danke.
