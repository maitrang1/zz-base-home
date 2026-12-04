---
title: 브라우저 탭이나 부동 패널에서 명령어를 바로 실행하기
date: 2026-07-09
excerpt: 명령어를 입력하거나 붙여넣고, 실시간으로 실행되는 걸 지켜보세요. 브라우저 탭에서든, 작은 부동 패널에서든, 원하는 대로 고르세요.
---

**필요한 것:** Windows, macOS, Linux 중 하나, 그리고 Node.js라는 무료 앱뿐입니다. 그게 전부입니다.

명령어를 입력하세요. 실행을 누르세요. 출력이 실시간으로 흐르는 걸 지켜보세요. 터미널 창을 찾아 헤맬 필요도, 닫을 때 기록이 사라질 걱정도 없습니다.

## 기존 방식의 한계

터미널을 엽니다. 명령어를 실행합니다. 창을 닫습니다. 다음번엔 처음부터 다시 입력해야 합니다.

명령어 열 개면 창도 열 개. 어느 창이 뭘 하고 있는지 금방 헷갈립니다.

## 두 가지 실행 방식

그때그때 편한 쪽을 고르세요.

- **브라우저 탭.** 웹사이트처럼 열면 됩니다. 여러 명령어를 각각의 탭에서 나란히 실행할 수 있습니다.
- **부동 패널.** 항상 맨 위에 떠 있는 작은 창입니다. 방해되지 않으면서도 가까이 둘 수 있습니다.

둘 다 같은 명령어를 실행하고, 같은 기록을 저장합니다. 언제든 자유롭게 오갈 수 있습니다.

## 주요 기능

- **실시간 출력.** 명령어가 끝나길 기다릴 필요 없이, 실행 과정을 실시간으로 볼 수 있습니다.
- **다중 탭.** 탭마다 독립된 터미널, 독립된 폴더, 독립된 기록을 가집니다.
- **기록 저장.** 실행한 모든 명령어가 저장됩니다. 이전 명령어를 클릭하면 바로 재실행됩니다.
- **즐겨찾기.** 명령어에 별표를 달고 라벨과 색을 지정하세요. 다음번엔 금방 찾을 수 있습니다.
- **파일 탐색기.** 전체 경로를 입력할 필요 없이, 클릭만으로 스크립트를 선택합니다.
- **감시 모드.** 파일이나 폴더를 지정하면, 변경이 생길 때마다 명령어를 자동으로 재실행합니다.
- **검색.** 어떤 탭의 어떤 과거 출력에서든, 원하는 단어를 찾을 수 있습니다.

아무것도 내 PC를 벗어나지 않습니다. 계정도, 클라우드도, 업로드도 없습니다. 오직 내 컴퓨터에서, 내 컴퓨터만을 위해 실행됩니다.

<div class="wrap-form">
<form class="cont-form" data-msg="command line runner">
<div class="cont-row">
<input id="cont-email" class="cont-email" type="email" name="email" placeholder="your@email.com" autocomplete="email" required>
<button class="nav-cta form" type="submit">SEND THE CLI RUNNER</button>
</div>
</form>
<p class="cont-status" aria-live="polite"></p>
</div>

> 이메일을 입력하면 zip 파일 링크를 보내드립니다. 안에는 `command-line-local-runner/` 폴더 하나가 들어 있습니다:
> - `00-start/` — 더블클릭 실행 파일, OS별로 하나씩
> - `cli-run/` — 도구 본체, 브라우저 버전
>   - `css/` — 스타일 (`base.css`, `input.css`, `sidebar.css`, `output.css`, `modals.css`, `responsive.css`)
>   - `js/` — 로직 (`state-globals.js`, `tabs-manager.js`, `run-command.js`, `output-display.js`, `history-sidebar.js`, `browse-files.js`, `ui-controls.js`, `init-startup.js`)
>   - `server.js`, `index.html` — 앱 파일
> - `cli-run-mini/` — 부동 패널 버전 (`main.js`, `preload.js`, `package.json`)
> - `.10-documents/` — 설치 안내서와 사용법

명령어 열 개를 실행하려고 터미널 창을 열 개나 열 필요는 없습니다. 탭 하나, 혹은 작은 패널 하나면 충분합니다.

원하는 방식을 고르고, 명령어를 실행하고, 하루를 편하게 보내세요. 터미널 기록을 다시 뒤지지 않게 도와드렸다면, 붕어빵 하나 사주셔도 좋습니다.

기부는 이 도구를 무료로 유지하는 힘이 됩니다. 감사합니다.
