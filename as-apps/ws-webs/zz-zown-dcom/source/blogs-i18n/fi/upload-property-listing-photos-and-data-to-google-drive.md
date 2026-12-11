---
title: Lataa Kiinteistöilmoituksen Kuvat ja Tiedot Google Driveen
date: 2026-06-30
excerpt: Yksi linkki, yksinkertainen ja kevyt sovellus. Kuka tahansa voi ladata kuvia ja lomaketietoja omaan Google Driveen.
---

**Vaaditaan:** Google-tili ja ilmainen Cloudflare-tili. Siinä kaikki.

Jaa yksi linkki. Ihmiset avaavat sen, kirjautuvat Googlella, täyttävät lyhyen lomakkeen ja lataavat kuvia. Kaikki menee suoraan heidän omaan Google Driveen. Ei palvelinta. Ei tallennusmaksuja. Ei asennettavaa sovellusta.

## Mitä Drive Vastaanottaa

Jokainen lataus luo yhden aikaleimalla varustetun kansion. Sisällä: kuvat ja pieni datatiedosto jokaisella tallennetulla lomakekentällä — ilmoitustyyppi, hinta, pinta-ala, makuuhuoneet, kylpyhuoneet, osoite ja muuta.

Kansio on lataajan omassa Drivessa. Se kuuluu heille.

## Ilmoitusten Kokoaminen Sähköpostiisi — Valinnainen

`config.js`-tiedostossa on yksi asetus: `autoShare`.

Aseta `true`. Jokainen lataus jaetaan automaattisesti Gmailiin. Kaikki ilmoitukset saapuvat yhteen paikkaan, Driveesi, ilman että pyydät ketään lähettämään mitään.

Aseta `false`. Jokainen pitää latauksensa yksityisenä. Et näe sitä. Hyvä sisäisille tiimeille, joissa jokainen hallinnoi omia tiedostojaan.

## Lomakkeen Muokattavuus

Lomake on valmis kiinteistöihin: ilmoitustyyppi, hinta, pinta-ala, makuuhuoneet, kylpyhuoneet, ominaisuudet, osoite, maakunta. Voit muuttaa mitä tahansa kenttää, lisätä vaihtoehtoja, poistaa tarpeettomia kenttiä. Yksi tiedosto. Ei koodausta.

## Ei Palvelinta, Ei Kustannuksia

Tämä on puhdas selainpohjainen sovellus. Se toimii selaimen välilehdessä. Ei backendiä. Ei tietokantaa. Ei kuukausilaskua.

Hostaat sen ilmaiseksi Cloudflare Pagesissa. Asennus kestää noin 15 minuuttia, kerran. Sen jälkeen jaat linkin ja se toimii itsestään.

<div class="wrap-form">
<form class="cont-form" data-msg="the gg-drive upload app">
<div class="cont-row">
<input id="cont-email" class="cont-email" type="email" name="email" placeholder="your@email.com" autocomplete="email" required>
<button class="nav-cta form" type="submit">SEND THE UPLOAD APP</button>
</div>
</form>
<p class="cont-status" aria-live="polite"></p>
</div>

> Kirjoita sähköpostisi. Lähetämme zip-tiedostolinkin. Sisällä tärkeimmät tiedostot:
> - `config.js` — ainoa tiedosto jota muokkaat
> - `index.html` — sovelluksen käyttöliittymä
> - `browser-upload.js` — kaikki logiikka
> - `service-worker.js` — PWA-välimuisti (nosta versio jokaisella uudelleenasennuksella)
> - `deploy.js` — yksi komento: nostaa välimuistiversion ja tekee deployn
> - `how-to-set-up.md` — asennusopas, nollasta valmiiseen
> - `how-to-use-it.md` — deploy- ja käyttöohje

Avaa ensin `how-to-set-up.md`. Se opastaa jokaisen vaiheen läpi — Google Cloud -projekti, OAuth-avain, yksi muokkaus `config.js`-tiedostossa, deploy. Ei ohjelmointitaitoja tarvita.

Yksi linkki. Kuvat Drivessa, tiedot tallennettu, järjestetty ensimmäisestä päivästä lähtien.

Kuvat Drivessa, ei palvelinta, ei postilaatikkokaaosta — jos tämä sovellus helpotti arkeasi, osta minulle korvapuusti. Pieni ele, mutta auttaa minua rakentamaan seuraavan.

Lahjoituksesi pitää tämän sovelluksen ilmaisena kaikille. Kiitos.
