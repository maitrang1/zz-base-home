---
title: Komutları Canlı Çalıştır, Sonra Tekrarlanmasını Planla
date: 2026-09-21
excerpt: Bir komut yaz, tarayıcında canlı çalışmasını izle. Sonra istediğin bir zamanlayıcı ya da tetikleyiciyle, kendi kendine tekrar çalışacak şekilde ayarla.
---

**Gerekli:** Sadece Windows. Hepsi bu.

Bir komut yaz. Çalıştır'a bas. Canlı akışını izle. Sonra ne zaman istersen kendi kendine tekrar çalışmasını söyle.

## Yaz, Çalışmasını İzle

Bir web sitesi gibi aç. Bir komut yaz, çalıştır'a bas, ve çıktı satır satır anında görünür. Aranacak bir terminal penceresi yok. Bir şey görmeden önce bitmesini beklemek yok.

Bir sunucuyu da aynı şekilde başlat. Çalışmaya devam eder, günlüğü akmaya devam eder, ve tek bir tıklama onu tertemiz durdurur. Portta hiçbir şey takılı kalmaz.

## Bir Daha Asla Yeniden Yazma

Çalıştırdığın her komut kaydedilir. Yeniden çalıştırmak için önceki bir komuta tıkla.

Sık kullandıklarını yıldızla işaretle. Onlara bir etiket ve renk ver, böylece hızlıca bulursun. Aynı anda birden fazla sekme aç, her birinin kendi klasörü ve kendi geçmişi olsun. Her şeyde ara, herhangi bir kelime, geçmiş herhangi bir çıktı.

## Ayarla Ve Unut

Bu, bir terminalin senin için yapamayacağı kısım.

Bir komut seç, sonra ne zaman çalışacağını seç. Her gün sabah 9'da. Sadece bir kez, seçtiğin bir tarihte. Bilgisayarın açıldığı an. Bir dosyanın değiştiği an. Şarj cihazını taktığın an bile.

Saati sürekli izlemek zorunda değilsin. Bu uygulama senin yerine izler, ve tam doğru an geldiğinde komutu çalıştırır.

İstediğin an bir işe tıkla, en son ne zaman çalıştığını gör, gerçek çıktısını oku. Bir işi silmeden kapatabilirsin. Sonra tekrar açabilirsin.

<div class="wrap-form">
<form class="cont-form" data-msg="local command runner">
<div class="cont-row">
<input id="cont-email" class="cont-email" type="email" name="email" placeholder="your@email.com" autocomplete="email" required>
<button class="nav-cta form" type="submit">SEND THE CMD RUNNER</button>
</div>
</form>
<p class="cont-status" aria-live="polite"></p>
</div>

> E-postanı yaz. Sana bir zip dosyası bağlantısı gönderelim. İçinde, bir klasör, `command-line-local-runner-2/`:
> - `00-start/` — çift tıkla başlat, her sistem için bir dosya
> - `bin-win/` — programın kendisi (Windows), `cmd-run.exe`
> - `module/` — zamanlayıcı ve komut motoru (kaynak kod)
> - `shared/` — web sunucusu (kaynak kod)
> - `ui-webs/` — tarayıcında gördüğün sayfa
>   - `css/` — stiller (`base.css`, `input.css`, `sidebar.css`, `output.css`, `modals.css`, `responsive.css`, `tasks.css`)
>   - `js/` — mantık (`state-globals.js`, `tabs-manager.js`, `run-command.js`, `output-display.js`, `history-sidebar.js`, `browse-files.js`, `ui-controls.js`, `tasks-panel.js`, `init-startup.js`)
> - `ui-mini/` — yüzen panel sürümü (isteğe bağlı)
> - `.10-documents/` — kurulum rehberi ve kullanım adımları

Bir komutu çalıştırmayı hatırlamak zorunda kalmamalısın, doğru anı bekleyip oturmak zorunda da değilsin. Bir kez yaz. İster canlı çalışsın, ister kendi kendine çalışsın.

Zamanlamayı saniyesine kadar doğru ayarlamak gerçekten saatler sürdü. Sessizce her gün senin işlerini yapmaya başlarsa, şu an bir buzlu çay tam kararında olur.

Bağışlar bir sonraki uygulamayı yapmama yardımcı oluyor. Teşekkürler.
