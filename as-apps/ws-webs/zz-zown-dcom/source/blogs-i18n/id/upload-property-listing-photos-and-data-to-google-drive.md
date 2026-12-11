---
title: Upload Foto dan Data Listing Properti ke Google Drive
date: 2026-06-30
excerpt: Satu link, aplikasi sederhana dan ringan. Siapa saja bisa mengunggah foto dan data formulir ke Google Drive mereka sendiri.
---

**Persyaratan:** Akun Google dan akun Cloudflare gratis. Hanya itu.

Bagikan satu link. Orang-orang membukanya, masuk dengan Google, mengisi formulir singkat, dan mengunggah foto. Semuanya langsung masuk ke Google Drive mereka sendiri. Tanpa server. Tanpa biaya penyimpanan. Tanpa aplikasi yang perlu diinstal.

## Apa Yang Tersimpan Di Drive

Setiap unggahan membuat satu folder bertanda waktu. Di dalamnya: foto dan file data kecil berisi semua kolom formulir yang tersimpan — jenis listing, harga, luas, kamar tidur, kamar mandi, alamat, dan lainnya.

Folder berada di Drive milik pengunggah sendiri. Itu milik mereka.

## Kumpulkan Semua Ke Email Anda — Atau Tidak

Ada satu pengaturan di `config.js`: `autoShare`.

Atur ke `true`. Setiap unggahan otomatis dibagikan ke Gmail Anda. Semua listing masuk ke satu tempat, di Drive Anda, tanpa meminta siapa pun mengirim apa pun.

Atur ke `false`. Setiap orang menyimpan unggahan mereka secara privat. Anda tidak bisa melihatnya. Bagus untuk tim internal di mana setiap orang mengelola file mereka sendiri.

## Anda Mengendalikan Formulir

Formulir sudah siap untuk properti: jenis listing, harga, luas, kamar tidur, kamar mandi, fitur, alamat, provinsi. Anda bisa mengubah label apa pun, menambah opsi, menghapus kolom yang tidak dibutuhkan. Satu file. Tanpa coding.

## Tanpa Server, Tanpa Biaya

Ini adalah aplikasi browser murni. Berjalan di tab browser. Tanpa backend. Tanpa database. Tanpa tagihan bulanan.

Host secara gratis di Cloudflare Pages. Setup membutuhkan sekitar 15 menit, satu kali saja. Setelah itu, bagikan link dan semuanya berjalan sendiri.

<div class="wrap-form">
<form class="cont-form" data-msg="the gg-drive upload app">
<div class="cont-row">
<input id="cont-email" class="cont-email" type="email" name="email" placeholder="your@email.com" autocomplete="email" required>
<button class="nav-cta form" type="submit">SEND THE UPLOAD APP</button>
</div>
</form>
<p class="cont-status" aria-live="polite"></p>
</div>

> Ketik email Anda. Kami kirimkan link file zip. Di dalamnya, file-file utama:
> - `config.js` — satu-satunya file yang Anda edit
> - `index.html` — UI aplikasi
> - `browser-upload.js` — semua logika
> - `service-worker.js` — PWA caching (naikkan versi di setiap redeploy)
> - `deploy.js` — satu perintah: naikkan versi cache lalu deploy
> - `how-to-set-up.md` — panduan setup, dari nol sampai selesai
> - `how-to-use-it.md` — referensi deployment dan penggunaan

Buka `how-to-set-up.md` terlebih dahulu. Panduan ini memandu setiap langkah — proyek Google Cloud, kunci OAuth, satu perubahan di `config.js`, deployment. Tidak perlu tahu coding.

Foto tidak lagi hilang di thread email. Data tidak lagi tersimpan di catatan seseorang. Satu link dan semuanya ada di Drive, terorganisir, sejak hari pertama.

Foto masuk Drive, tanpa server, tanpa kekacauan inbox — kalau aplikasi ini menghemat pusing Anda, traktir saya gorengan. Camilan sederhana, tapi cukup untuk membantu saya bikin yang berikutnya.

Donasi menjaga aplikasi ini tetap gratis untuk semua orang. Terima kasih.
