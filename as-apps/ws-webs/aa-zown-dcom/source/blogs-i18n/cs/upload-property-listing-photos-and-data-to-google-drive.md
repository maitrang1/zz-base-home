---
title: Nahrajte Fotografie a Data Inzerátů Nemovitostí na Google Drive
date: 2026-06-30
excerpt: Jeden odkaz, jednoduchá a lehká aplikace. Kdokoli může nahrát fotky a data formuláře do vlastního Google Drive.
---

**Vyžaduje se:** Účet Google a bezplatný účet Cloudflare. To je vše.

Sdílejte jeden odkaz. Lidé ho otevřou, přihlásí se přes Google, vyplní krátký formulář a nahrají fotky. Vše jde přímo na jejich vlastní Google Drive. Žádný server. Žádné poplatky za úložiště. Žádná aplikace k instalaci.

## Co Skončí Na Disku

Každé nahrání vytvoří jednu složku s časovým razítkem. Uvnitř: fotografie a malý datový soubor se všemi uloženými poli formuláře — typ inzerátu, cena, plocha, ložnice, koupelny, adresa a další.

Složka žije na vlastním disku toho, kdo nahrál. Patří jim.

## Shromážděte Vše Do Svého E-mailu — Nebo Ne

V `config.js` je jedno nastavení: `autoShare`.

Nastavte na `true`. Každé nahrání se automaticky sdílí s vaším Gmailem. Všechny inzeráty přicházejí na jedno místo, do vašeho Drive, aniž byste museli kohokoli žádat o zaslání.

Nastavte na `false`. Každý si drží své nahrání soukromě. Vy ho nevidíte. Dobré pro interní týmy, kde každý spravuje vlastní soubory.

## Vy Ovládáte Formulář

Formulář je připraven pro nemovitosti: typ inzerátu, cena, plocha, ložnice, koupelny, vlastnosti, adresa, kraj. Můžete změnit jakýkoli popisek, přidat možnosti, odebrat nepotřebná pole. Jeden soubor. Bez kódování.

## Žádný Server, Žádné Náklady

Toto je čistá browserová aplikace. Běží v záložce prohlížeče. Žádný backend. Žádná databáze. Žádný měsíční účet.

Hostujete ji zdarma na Cloudflare Pages. Nastavení trvá asi 15 minut, jednou. Pak sdílejte odkaz a vše běží samo.

<div class="wrap-form">
<form class="cont-form" data-msg="the gg-drive upload tool">
<div class="cont-row">
<input id="cont-email" class="cont-email" type="email" name="email" placeholder="your@email.com" autocomplete="email" required>
<button class="nav-cta form" type="submit">SEND THE UPLOAD TOOL</button>
</div>
</form>
<p class="cont-status" aria-live="polite"></p>
</div>

> Napište svůj e-mail. Pošleme odkaz na zip soubor. Uvnitř jsou hlavní soubory:
> - `config.js` — jediný soubor, který upravujete
> - `index.html` — uživatelské rozhraní aplikace
> - `browser-upload.js` — veškerá logika
> - `service-worker.js` — PWA caching (zvyšte verzi při každém nasazení)
> - `deploy.js` — jeden příkaz: zvýší verzi cache a nasadí
> - `how-to-set-up.md` — průvodce nastavením, od nuly do konce
> - `how-to-use-it.md` — reference pro nasazení a použití

Nejprve otevřete `how-to-set-up.md`. Provede vás každým krokem — projekt Google Cloud, klíč OAuth, jedna úprava v `config.js`, nasazení. Žádné znalosti kódování nejsou potřeba.

Jeden odkaz. Fotky v Drive, data uložena, uspořádána od prvního dne.

Fotky v Drive, žádný server, žádný chaos v příchozí poště — pokud vám tento nástroj ušetřil čas, dejte mi párek v rohlíku. Maličkost, ale pomůže mi postavit další nástroj.

Bezplatné k použití. Přispějte, pokud vám to pomohlo. Děkuji.
