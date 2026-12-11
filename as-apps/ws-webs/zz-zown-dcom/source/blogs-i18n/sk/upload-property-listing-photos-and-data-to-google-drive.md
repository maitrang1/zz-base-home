---
title: Nahrajte Fotografie a Údaje Inzerátov Nehnuteľností do Google Drive
date: 2026-06-30
excerpt: Jeden odkaz, jednoduchá a ľahká aplikácia. Ktokoľvek môže nahrať fotky a údaje formulára do vlastného Google Drive.
---

**Vyžaduje sa:** Účet Google a bezplatný účet Cloudflare. To je všetko.

Zdieľajte jeden odkaz. Ľudia ho otvoria, prihlásia sa cez Google, vyplnia krátky formulár a nahrajú fotky. Všetko ide priamo do ich vlastného Google Drive. Žiadny server. Žiadne poplatky za úložisko. Žiadna aplikácia na inštaláciu.

## Obsah Priečinka V Drive

Každé nahrávanie vytvorí jeden priečinok s časovou pečiatkou. Vo vnútri: fotografie a malý dátový súbor so všetkými uloženými poľami formulára — typ inzerátu, cena, plocha, spálne, kúpeľne, adresa a ďalšie.

Priečinok sa nachádza na vlastnom Drive toho, kto nahrával. Patrí mu.

## Centralizovaný Zber Do Vášho E-mailu — Alebo Nie

V `config.js` je jedno nastavenie: `autoShare`.

Nastavte na `true`. Každé nahrávanie sa automaticky zdieľa s vaším Gmailom. Všetky inzeráty prichádzajú na jedno miesto, do vášho Drive, bez toho, aby ste niekoho žiadali o zaslanie čohokoľvek.

Nastavte na `false`. Každý uchováva svoje nahrávanie súkromne. Vy to nevidíte. Vhodné pre interné tímy, kde každý spravuje vlastné súbory.

## Plná Kontrola Nad Formulárom

Formulár je pripravený pre nehnuteľnosti: typ inzerátu, cena, plocha, spálne, kúpeľne, vlastnosti, adresa, kraj. Môžete zmeniť ľubovoľný popis, pridať možnosti, odstrániť nepotrebné polia. Jeden súbor. Bez kódovania.

## Žiadny Server, Žiadne Náklady

Toto je čistá browserová aplikácia. Beží v karte prehliadača. Žiadny backend. Žiadna databáza. Žiadny mesačný účet.

Hostujete ju zadarmo na Cloudflare Pages. Nastavenie trvá asi 15 minút, raz. Potom zdieľajte odkaz a funguje samo.

<div class="wrap-form">
<form class="cont-form" data-msg="the gg-drive upload app">
<div class="cont-row">
<input id="cont-email" class="cont-email" type="email" name="email" placeholder="your@email.com" autocomplete="email" required>
<button class="nav-cta form" type="submit">SEND THE UPLOAD APP</button>
</div>
</form>
<p class="cont-status" aria-live="polite"></p>
</div>

> Napíšte svoj e-mail. Posielame odkaz na zip súbor. Vo vnútri hlavné súbory:
> - `config.js` — jediný súbor, ktorý upravujete
> - `index.html` — používateľské rozhranie aplikácie
> - `browser-upload.js` — všetka logika
> - `service-worker.js` — PWA caching (zvýšte verziu pri každom redeploy)
> - `deploy.js` — jeden príkaz: zvýši verziu cache a nasadí
> - `how-to-set-up.md` — sprievodca nastavením, od nuly do konca
> - `how-to-use-it.md` — referencia pre nasadenie a použitie

Najprv otvorte `how-to-set-up.md`. Prevedie vás každým krokom — projekt Google Cloud, kľúč OAuth, jedna úprava v `config.js`, nasadenie. Žiadne znalosti kódovania nie sú potrebné.

Jeden odkaz. Fotky v Drive, dáta uložené, usporiadané od prvého dňa.

Fotky v Drive, žiadny server, žiadny chaos v schránke — ak vám táto aplikácia uľahčila prácu, dajte mi langošu. Malá vec, ale pomôže mi vytvoriť ďalšiu aplikáciu.

Vaša donácia pomáha mi robiť viac aplikácií. Ďakujem.
