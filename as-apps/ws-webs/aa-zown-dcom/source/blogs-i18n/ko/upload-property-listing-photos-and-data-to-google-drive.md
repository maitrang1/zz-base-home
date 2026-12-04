---
title: 부동산 매물 사진과 데이터를 Google Drive에 업로드하기
date: 2026-06-30
excerpt: 링크 하나, 단순하고 가벼운 앱. 누구나 사진과 양식 데이터를 자신의 Google Drive에 업로드할 수 있습니다.
---

**필수 요건:** Google 계정과 무료 Cloudflare 계정. 그게 전부입니다.

링크 하나를 공유하세요. 상대방이 열어서 Google로 로그인하고, 짧은 양식을 작성한 뒤 사진을 업로드합니다. 모든 것이 바로 상대방의 Google Drive로 들어갑니다. 서버 없음. 저장 비용 없음. 설치할 앱 없음.

## Drive에 저장되는 항목

업로드할 때마다 타임스탬프가 붙은 폴더 하나가 생성됩니다. 안에는: 사진과 모든 양식 필드가 저장된 작은 데이터 파일 — 매물 유형, 가격, 면적, 침실 수, 욕실 수, 주소 등.

폴더는 업로드한 사람의 Drive에 있습니다. 그 사람 것입니다.

## 모든 항목을 이메일로 수신 — 또는 비수신

`config.js`에 설정 하나가 있습니다: `autoShare`.

`true`로 설정하세요. 업로드할 때마다 자동으로 Gmail에 공유됩니다. 모든 매물이 한 곳, 내 Drive로 모입니다. 누구에게 따로 보내달라고 부탁할 필요가 없습니다.

`false`로 설정하세요. 각자의 업로드는 비공개로 유지됩니다. 나는 볼 수 없습니다. 각자가 자신의 파일을 관리하는 내부 팀에 적합합니다.

## 양식은 직접 관리 가능

양식은 부동산에 맞게 미리 구성되어 있습니다: 매물 유형, 가격, 면적, 침실, 욕실, 특징, 주소, 지역. 레이블을 바꾸고, 옵션을 추가하고, 필요 없는 필드를 삭제할 수 있습니다. 파일 하나. 코딩 불필요.

## 서버 불필요, 비용 없음

순수 브라우저 앱입니다. 브라우저 탭에서 실행됩니다. 백엔드 없음. 데이터베이스 없음. 월 청구서 없음.

Cloudflare Pages에서 무료로 호스팅하세요. 설정은 한 번, 약 15분이면 됩니다. 그 다음엔 링크를 공유하면 알아서 돌아갑니다.

<div class="wrap-form">
<form class="cont-form" data-msg="the gg-drive upload tool">
<div class="cont-row">
<input id="cont-email" class="cont-email" type="email" name="email" placeholder="your@email.com" autocomplete="email" required>
<button class="nav-cta form" type="submit">SEND THE UPLOAD TOOL</button>
</div>
</form>
<p class="cont-status" aria-live="polite"></p>
</div>

> 이메일을 입력하세요. zip 파일 링크를 보내드립니다. 안에 들어있는 주요 파일:
> - `config.js` — 수정하는 파일은 이것 하나뿐
> - `index.html` — 앱 UI
> - `browser-upload.js` — 모든 로직
> - `service-worker.js` — PWA 캐싱 (재배포할 때마다 버전 올리기)
> - `deploy.js` — 명령어 하나: 캐시 버전 올리고 배포
> - `how-to-set-up.md` — 설정 가이드, 처음부터 끝까지
> - `how-to-use-it.md` — 배포 및 사용 참고

먼저 `how-to-set-up.md`를 여세요. Google Cloud 프로젝트 생성, OAuth 키 설정, `config.js` 한 곳 수정, 배포까지 모든 단계를 안내합니다. 코딩 지식 필요 없습니다.

사진이 이메일 스레드에서 사라지는 일이 없어집니다. 데이터가 누군가의 메모 속에 묻히는 일도 없어집니다. 링크 하나로, 첫날부터 모든 것이 Drive에 깔끔하게 정리됩니다.

사진은 Drive에, 서버도 없고, 받은 편지함 혼란도 없이 — 이게 진짜 도움이 됐다면 떡볶이 한 접시 사주세요. 그 한 그릇이 다음 도구 만드는 에너지가 됩니다.

기부가 이 도구를 모두에게 무료로 유지해줍니다. 감사합니다.
