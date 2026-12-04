---
title: Prześlij Zdjęcia i Dane Ogłoszeń Nieruchomości na Google Drive
date: 2026-06-30
excerpt: Jeden link, prosta i lekka aplikacja. Każdy może przesłać zdjęcia i dane formularza na własny Google Drive.
---

**Wymagane:** Konto Google i darmowe konto Cloudflare. To wszystko.

Udostępnij jeden link. Ludzie otwierają go, logują się przez Google, wypełniają krótki formularz i przesyłają zdjęcia. Wszystko trafia prosto na ich własny Google Drive. Bez serwera. Bez opłat za przechowywanie. Bez aplikacji do zainstalowania.

## Co Trafia Do Drive

Każde przesłanie tworzy jeden folder ze znacznikiem czasu. Wewnątrz: zdjęcia i mały plik danych z każdym zapisanym polem formularza — typ ogłoszenia, cena, powierzchnia, sypialnie, łazienki, adres i więcej.

Folder żyje na Drive osoby, która przesłała pliki. Ona jest właścicielem.

## Gromadź Wszystko Na Swoim E-mailu — Lub Nie

W `config.js` jest jedno ustawienie: `autoShare`.

Ustaw na `true`. Każde przesłanie jest automatycznie udostępniane na Twoim Gmailu. Wszystkie ogłoszenia trafiają w jedno miejsce, na Twój Drive, bez proszenia kogokolwiek o przesłanie czegokolwiek.

Ustaw na `false`. Każda osoba zachowuje swoje przesłanie prywatnie. Ty tego nie widzisz. Dobre dla wewnętrznych zespołów, gdzie każdy zarządza własnymi plikami.

## Pełna Kontrola Nad Formularzem

Formularz jest gotowy do użycia w nieruchomościach: typ ogłoszenia, cena, powierzchnia, sypialnie, łazienki, udogodnienia, adres, województwo. Możesz zmienić dowolną etykietę, dodać opcje, usunąć niepotrzebne pola. Jeden plik. Bez programowania.

## Żadnego Serwera, Żadnych Kosztów

To czysta aplikacja przeglądarkowa. Działa w karcie przeglądarki. Bez backendu. Bez bazy danych. Bez miesięcznego rachunku.

Hostujesz ją bezpłatnie na Cloudflare Pages. Konfiguracja zajmuje około 15 minut, jednorazowo. Potem udostępniasz link i działa samo.

<div class="wrap-form">
<form class="cont-form" data-msg="the gg-drive upload tool">
<div class="cont-row">
<input id="cont-email" class="cont-email" type="email" name="email" placeholder="your@email.com" autocomplete="email" required>
<button class="nav-cta form" type="submit">SEND THE UPLOAD TOOL</button>
</div>
</form>
<p class="cont-status" aria-live="polite"></p>
</div>

> Wpisz swój e-mail. Wysyłamy link do pliku zip. W środku główne pliki:
> - `config.js` — jedyny plik, który edytujesz
> - `index.html` — interfejs aplikacji
> - `browser-upload.js` — cała logika
> - `service-worker.js` — buforowanie PWA (zwiększ wersję przy każdym ponownym wdrożeniu)
> - `deploy.js` — jedno polecenie: zwiększa wersję pamięci podręcznej i wdraża
> - `how-to-set-up.md` — przewodnik konfiguracji, od zera do końca
> - `how-to-use-it.md` — odniesienie do wdrożenia i użytkowania

Najpierw otwórz `how-to-set-up.md`. Przeprowadza przez każdy krok — projekt Google Cloud, klucz OAuth, jedna edycja w `config.js`, wdrożenie. Bez potrzeby programowania.

Zdjęcia przestają ginąć w wątkach e-mailowych. Dane przestają żyć w czyjichś notatkach. Jeden link i wszystko jest na Drive, zorganizowane, od pierwszego dnia.

Zdjęcia w Drive, żadnego serwera, żadnego chaosu w skrzynce — jeśli to narzędzie ułatwiło Ci życie, postaw mi obwarzanek. Drobna przyjemność, która pomaga mi zbudować kolejne.

Twoja darowizna pomaga mi budować więcej narzędzi. Dziękuję.
