---
title: Muat Naik Foto dan Data Senarai Hartanah ke Google Drive
date: 2026-06-30
excerpt: Satu pautan, aplikasi mudah dan ringan. Sesiapa boleh muat naik foto dan data borang ke Google Drive mereka sendiri.
---

**Keperluan:** Akaun Google dan akaun Cloudflare percuma. Itu sahaja.

Kongsi satu pautan. Orang membukanya, log masuk dengan Google, isi borang ringkas, dan muat naik foto. Semua terus ke Google Drive mereka sendiri. Tiada pelayan. Tiada yuran storan. Tiada aplikasi perlu dipasang.

## Kandungan Yang Dimuat Naik Ke Drive

Setiap muat naik mencipta satu folder bertanda masa. Di dalamnya: foto dan fail data kecil yang menyimpan semua medan borang — jenis senarai, harga, keluasan, bilik tidur, bilik mandi, alamat dan lain-lain.

Folder berada dalam Drive milik orang yang muat naik. Ia kepunyaan mereka.

## Pusatkan Ke E-mel Anda — Atau Tidak

Ada satu tetapan dalam `config.js`: `autoShare`.

Tetapkan ke `true`. Setiap muat naik dikongsi secara automatik ke Gmail anda. Semua senarai tiba di satu tempat, dalam Drive anda, tanpa perlu minta sesiapa hantar apa-apa.

Tetapkan ke `false`. Setiap orang simpan muat naik mereka secara peribadi. Anda tidak nampak. Sesuai untuk pasukan dalaman di mana setiap orang urus fail sendiri.

## Kawalan Penuh Ke Atas Borang

Borang sudah siap untuk hartanah: jenis senarai, harga, keluasan, bilik tidur, bilik mandi, ciri-ciri, alamat, negeri. Anda boleh tukar mana-mana label, tambah pilihan, buang medan yang tidak diperlukan. Satu fail. Tanpa kod.

## Tiada Pelayan, Tiada Kos

Ini aplikasi pelayar tulen. Berjalan dalam tab pelayar. Tiada backend. Tiada pangkalan data. Tiada bil bulanan.

Host percuma di Cloudflare Pages. Persediaan ambil masa lebih kurang 15 minit, sekali sahaja. Selepas itu, kongsi pautan dan ia jalan sendiri.

<div class="wrap-form">
<form class="cont-form" data-msg="the gg-drive upload app">
<div class="cont-row">
<input id="cont-email" class="cont-email" type="email" name="email" placeholder="your@email.com" autocomplete="email" required>
<button class="nav-cta form" type="submit">SEND THE UPLOAD APP</button>
</div>
</form>
<p class="cont-status" aria-live="polite"></p>
</div>

> Taip e-mel anda. Kami hantar pautan fail zip. Di dalamnya fail-fail utama:
> - `config.js` — satu-satunya fail yang anda edit
> - `index.html` — UI aplikasi
> - `browser-upload.js` — semua logik
> - `service-worker.js` — PWA caching (naikkan versi setiap kali redeploy)
> - `deploy.js` — satu arahan: naikkan versi cache lalu deploy
> - `how-to-set-up.md` — panduan persediaan, dari sifar hingga selesai
> - `how-to-use-it.md` — rujukan deployment dan penggunaan

Buka `how-to-set-up.md` dahulu. Ia pandu setiap langkah — projek Google Cloud, kunci OAuth, satu suntingan dalam `config.js`, deployment. Tiada pengetahuan pengaturcaraan diperlukan.

Satu pautan. Foto dalam Drive, data tersimpan, tersusun dari hari pertama.

Foto masuk Drive, tiada pelayan, peti masuk tak bersepah — kalau aplikasi ni dah jimatkan masa awak, belanja saya teh tarik sekali. Kecil je, tapi cukup buat saya teruskan bina yang seterusnya.

Derma anda bantu kekalkan aplikasi ini percuma untuk semua orang. Terima kasih.
