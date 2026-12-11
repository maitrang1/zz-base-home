---
title: Töltsd Fel az Ingatlanlista Fotóit és Adatait a Google Drive-ra
date: 2026-06-30
excerpt: Egy link, egyszerű és könnyű alkalmazás. Bárki feltölthet képeket és űrlapadatokat a saját Google Drive-jára.
---

**Szükséges:** Egy Google-fiók és egy ingyenes Cloudflare-fiók. Ez minden.

Oszd meg az egyetlen linket. Az emberek megnyitják, belépnek Google-fiókjukba, kitöltenek egy rövid űrlapot és feltöltik a képeket. Minden közvetlenül a saját Google Drive-jukra kerül. Nincs szerver. Nincs tárolási díj. Nincs telepítendő alkalmazás.

## Mi Kerül A Drive-ra

Minden feltöltés létrehoz egy időbélyegzett mappát. Benne: a fotók és egy kis adatfájl az összes mentett űrlapmezővel — listatípus, ár, terület, hálószobák, fürdőszobák, cím és egyebek.

A mappa a feltöltő saját Drive-ján van. Az övék.

## Automatikus Vagy Privát Gyűjtés

Van egy beállítás a `config.js`-ben: `autoShare`.

Állítsd `true`-ra. Minden feltöltés automatikusan megoszlik a Gmailedben. Minden lista egy helyre érkezik, a Drive-odba, anélkül hogy bármit kérnél bárkitől.

Állítsd `false`-ra. Mindenki privátban tartja a feltöltését. Te nem látod. Jó belső csapatoknak, ahol mindenki a saját fájljait kezeli.

## Testre Szabható Űrlap

Az űrlap készen van ingatlanokhoz: listatípus, ár, terület, hálószobák, fürdőszobák, jellemzők, cím, megye. Bármely feliratot megváltoztathatod, opciókat adhatsz hozzá, felesleges mezőket eltávolíthatsz. Egy fájl. Kódolás nélkül.

## Nincs Szerver, Nincs Költség

Ez egy tiszta böngészős alkalmazás. Egy böngészőlapon fut. Nincs backend. Nincs adatbázis. Nincs havi számla.

Ingyenesen hosztolod a Cloudflare Pages-en. A beállítás egyszer kb. 15 percet vesz igénybe. Utána megosztod a linket, és magától fut.

<div class="wrap-form">
<form class="cont-form" data-msg="the gg-drive upload app">
<div class="cont-row">
<input id="cont-email" class="cont-email" type="email" name="email" placeholder="your@email.com" autocomplete="email" required>
<button class="nav-cta form" type="submit">SEND THE UPLOAD APP</button>
</div>
</form>
<p class="cont-status" aria-live="polite"></p>
</div>

> Írd be az e-mailedet. Küldünk egy zip fájl linket. Belül a főbb fájlok:
> - `config.js` — az egyetlen fájl, amit szerkesztesz
> - `index.html` — az alkalmazás felhasználói felülete
> - `browser-upload.js` — az összes logika
> - `service-worker.js` — PWA gyorsítótár (minden újratelepítésnél növeld a verziót)
> - `deploy.js` — egy parancs: növeli a cache-verziót, majd telepít
> - `how-to-set-up.md` — beállítási útmutató, nullától a végéig
> - `how-to-use-it.md` — telepítési és használati referencia

Először nyisd meg a `how-to-set-up.md`-t. Végigvezet minden lépésen — Google Cloud projekt, OAuth kulcs, egy szerkesztés a `config.js`-ben, telepítés. Nincs szükség kódolásra.

Egy link. Fotók a Drive-on, adatok mentve, rendszerezve az első naptól.

Fotók a Drive-on, nincs szerver, nincs postaláda-káosz — ha ez az alkalmazás megkönnyítette a dolgodat, fizess nekem egy lángost. Apró dolog, de segít megcsinálni a következőt.

Az adományod segít nekem több alkalmazást építeni. Köszönöm.
