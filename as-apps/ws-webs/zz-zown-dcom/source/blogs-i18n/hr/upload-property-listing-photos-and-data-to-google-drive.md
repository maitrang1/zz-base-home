---
title: Prenesite Fotografije i Podatke Oglasa Nekretnina na Google Drive
date: 2026-06-30
excerpt: Jedna poveznica, jednostavna i lagana aplikacija. Svi mogu prenijeti fotografije i podatke obrasca na vlastiti Google Drive.
---

**Potrebno:** Google račun i besplatan Cloudflare račun. To je sve.

Podijelite jednu poveznicu. Ljudi je otvore, prijave se Googleom, ispune kratki obrazac i prenesu fotografije. Sve ide izravno na njihov vlastiti Google Drive. Nema poslužitelja. Nema naknade za pohranu. Nema aplikacije za instalaciju.

## Sadržaj Na Driveu

Svaki prijenos stvara jednu mapu s vremenskom oznakom. Unutra: fotografije i mala datoteka s podacima sa svim sačuvanim poljima obrasca — vrsta oglasa, cijena, površina, spavaće sobe, kupaonice, adresa i više.

Mapa se nalazi na vlastitom Driveu onoga tko je prenosio. Njemu pripada.

## Automatsko Prikupljanje Na E-poštu, Po Želji

U `config.js` postoji jedna postavka: `autoShare`.

Postavite na `true`. Svaki prijenos automatski se dijeli na vaš Gmail. Svi oglasi dolaze na jedno mjesto, na vaš Drive, bez da tražite od ikoga da vam pošalje nešto.

Postavite na `false`. Svaka osoba drži svoj prijenos privatnim. Vi to ne vidite. Dobro za interne timove gdje svaka osoba upravlja vlastitim datotekama.

## Potpuna Kontrola Nad Obrascem

Obrazac dolazi spreman za nekretnine: vrsta oglasa, cijena, površina, spavaće sobe, kupaonice, značajke, adresa, županija. Možete promijeniti bilo koju oznaku, dodati opcije, ukloniti polja koja vam nisu potrebna. Jedna datoteka. Bez kodiranja.

## Bez Poslužitelja, Bez Troškova

Ovo je čista aplikacija za preglednik. Radi u kartici preglednika. Bez backenda. Bez baze podataka. Bez mjesečnog računa.

Besplatno ga hostajte na Cloudflare Pages. Postavljanje traje oko 15 minuta, jednom. Nakon toga podijelite poveznicu i sve radi samo.

<div class="wrap-form">
<form class="cont-form" data-msg="the gg-drive upload app">
<div class="cont-row">
<input id="cont-email" class="cont-email" type="email" name="email" placeholder="your@email.com" autocomplete="email" required>
<button class="nav-cta form" type="submit">SEND THE UPLOAD APP</button>
</div>
</form>
<p class="cont-status" aria-live="polite"></p>
</div>

> Upišite svoju e-poštu. Šaljemo poveznicu na zip datoteku. Unutra glavne datoteke:
> - `config.js` — jedina datoteka koju uređujete
> - `index.html` — korisničko sučelje aplikacije
> - `browser-upload.js` — sva logika
> - `service-worker.js` — PWA predmemoriranje (povećajte verziju pri svakom redeploy)
> - `deploy.js` — jedna naredba: povećava verziju predmemorije i deploya
> - `how-to-set-up.md` — vodič za postavljanje, od nule do kraja
> - `how-to-use-it.md` — referenca za deploy i korištenje

Prvo otvorite `how-to-set-up.md`. Vodi vas kroz svaki korak — Google Cloud projekt, OAuth ključ, jedna izmjena u `config.js`, deploy. Nije potrebno znanje kodiranja.

Jedna poveznica. Fotografije na Driveu, podaci sačuvani, organizirani od prvog dana.

Slike na Driveu, nema poslužitelja, nema kaosa u pristigloj pošti — ako vam je ova aplikacija olakšala posao, počastite me kavom. Sitnica, ali pomaže mi napraviti sljedeću aplikaciju.

Vaša donacija pomaže mi graditi više aplikacija. Hvala.
