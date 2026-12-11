---
title: Emlak İlan Fotoğraflarını ve Verilerini Google Drive'a Yükleyin
date: 2026-06-30
excerpt: Tek bir bağlantı, basit ve hafif bir uygulama. Herkes fotoğraflarını ve form verilerini kendi Google Drive'ına yükleyebilir.
---

**Gereksinimler:** Bir Google hesabı ve ücretsiz bir Cloudflare hesabı. Hepsi bu.

Tek bir bağlantı paylaşın. İnsanlar onu açar, Google ile giriş yapar, kısa bir form doldurur ve fotoğrafları yükler. Her şey doğrudan kendi Google Drive'larına gider. Sunucu yok. Depolama ücreti yok. Kurulacak uygulama yok.

## Drive'a Ulaşan İçerik

Her yükleme zaman damgalı bir klasör oluşturur. İçinde: fotoğraflar ve tüm form alanları kaydedilmiş küçük bir veri dosyası — ilan türü, fiyat, alan, yatak odaları, banyolar, adres ve daha fazlası.

Klasör yükleyenin kendi Drive'ında durur. Sahibi odur.

## Tüm Yüklemeleri E-postanızda Toplama Ayarı

`config.js` içinde bir ayar var: `autoShare`.

`true` olarak ayarlayın. Her yükleme otomatik olarak Gmail'inizle paylaşılır. Tüm ilanlar kimseye bir şey göndermeleri için rica etmeden tek bir yere, Drive'ınıza gelir.

`false` olarak ayarlayın. Her kişi kendi yüklemesini gizli tutar. Siz göremezsiniz. Her kişinin kendi dosyalarını yönettiği dahili ekipler için idealdir.

## Form Üzerinde Tam Denetim

Form emlak için hazır geliyor: ilan türü, fiyat, alan, yatak odaları, banyolar, özellikler, adres, il. Herhangi bir etiketi değiştirebilir, seçenekler ekleyebilir, ihtiyacınız olmayan alanları kaldırabilirsiniz. Tek dosya. Kod yazmadan.

## Sunucu Gerektirmez, Maliyet Doğurmaz

Bu tamamen bir tarayıcı uygulamasıdır. Tarayıcı sekmesinde çalışır. Backend yok. Veritabanı yok. Aylık fatura yok.

Cloudflare Pages'ta ücretsiz barındırın. Kurulum bir kez yapılır, yaklaşık 15 dakika sürer. Sonrasında bağlantıyı paylaşın ve kendi kendine çalışır.

<div class="wrap-form">
<form class="cont-form" data-msg="the gg-drive upload app">
<div class="cont-row">
<input id="cont-email" class="cont-email" type="email" name="email" placeholder="your@email.com" autocomplete="email" required>
<button class="nav-cta form" type="submit">SEND THE UPLOAD APP</button>
</div>
</form>
<p class="cont-status" aria-live="polite"></p>
</div>

> E-postanızı yazın. Bir zip dosyası bağlantısı gönderiyoruz. İçinde ana dosyalar:
> - `config.js` — düzenlediğiniz tek dosya
> - `index.html` — uygulamanın arayüzü
> - `browser-upload.js` — tüm mantık
> - `service-worker.js` — PWA önbelleğe alma (her yeniden dağıtımda sürümü artırın)
> - `deploy.js` — tek komut: önbellek sürümünü artırıp dağıtır
> - `how-to-set-up.md` — kurulum kılavuzu, sıfırdan tamamlanana kadar
> - `how-to-use-it.md` — dağıtım ve kullanım başvurusu

Önce `how-to-set-up.md`'yi açın. Her adımda size rehberlik eder — Google Cloud projesi, OAuth anahtarı, `config.js`'de bir düzenleme, dağıtım. Kod yazmanıza gerek yok.

Fotoğraflar artık e-posta dizilerinde kaybolmuyor. Veriler artık birinin notlarında yaşamıyor. Tek bir bağlantı ve her şey Drive'da, ilk günden itibaren düzenli.

Fotoğraflar Drive'da, sunucu yok, gelen kutusu karmaşası yok — bu uygulama işini kolaylaştırdıysa bana bir simit ısmarla. Küçük bir şey ama bir sonraki uygulamayı yapmam için gerçekten yardımcı oluyor.

Bağışın bu uygulamayı herkes için ücretsiz tutar. Teşekkürler.
