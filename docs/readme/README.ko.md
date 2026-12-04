<p align="center"><img src="../../assets/logo.svg" width="128" alt="Antigravity Language Pack logo"></p>

# Antigravity Language Pack

[English](../../README.md) | [简体中文](README.zh-CN.md) | [繁體中文](README.zh-TW.md) | [日本語](README.ja.md) | **한국어** | [Español](README.es.md) | [Français](README.fr.md) | [Deutsch](README.de.md) | [Português (Brasil)](README.pt-BR.md) | [Русский](README.ru.md)

Windows와 macOS용 Google Antigravity 데스크톱 앱에서 UI 언어를 네이티브로 전환합니다. **설정 > 모양 > 표시 언어**에서 언어를 선택하세요. 변경 사항은 재시작 없이 즉시 적용됩니다.

비공식 커뮤니티 프로젝트이며 Google과 관련이 없습니다.

<p align="center"><img src="../../assets/screenshots/ko.png" width="800" alt="한국어로 표시된 Antigravity"></p>

## 언어

영어, 중국어(간체), 중국어(번체), 일본어, 한국어, 스페인어, 프랑스어, 독일어, 포르투갈어(브라질), 러시아어 또는 시스템 언어 따르기.

각 언어에는 5,400개 이상의 문자열과 동적 텍스트(개수, 시간, 할당량)용 템플릿 127개가 포함되어 있습니다.

## 설치

[Releases](https://github.com/AntigravityLanguagePack/AntigravityLanguagePack/releases)에서 최신 패키지를 다운로드하세요.

설치 프로그램은 먼저 언어를 묻습니다. 위/아래 화살표 키로 고르고 Enter를 누르세요. 선택한 언어는 설치 프로그램과 Antigravity의 표시 언어에 사용됩니다.

설치에 성공하면 설치 프로그램이 뒷정리를 합니다. 압축을 푼 폴더는 창을 닫은 뒤 삭제되고, 같은 위치에 있는 `agy-i18n-*` zip 파일과 이전 버전 폴더도 함께 삭제됩니다. 남겨 두려면 `-KeepDownloads`(Windows) 또는 `--keep-downloads`(macOS)를 붙여 실행하세요.

**스타 안내.** 설치 창에서 설치가 끝나면 설치 프로그램이 이 프로젝트에 GitHub 스타를 누를지 묻습니다. GitHub CLI(`gh`)가 설치되어 있고 로그인되어 있으면 Enter를 눌러 내 GitHub 계정으로 스타를 누릅니다. 그렇지 않으면 Enter를 눌러 GitHub 페이지를 엽니다. `n`을 누르면 건너뜁니다. 한 번만 묻고, `-NonInteractive`(Windows) 또는 `--non-interactive`(macOS)로 실행하면 묻지 않습니다.

### Windows

1. `agy-i18n-<version>-windows.zip`의 압축을 풉니다. 스마트 앱 컨트롤이 켜져 있으면 압축을 풀기 전에 zip 파일을 마우스 오른쪽 버튼으로 클릭하고 속성을 열어 **차단 해제**를 선택합니다.
2. 트레이 아이콘을 포함해 Antigravity를 완전히 종료합니다.
3. `install.cmd`를 실행합니다.

### macOS

1. `agy-i18n-<version>-macos.zip`의 압축을 풉니다.
2. Antigravity를 종료합니다.
3. `install.command`를 실행합니다. macOS가 차단하면 마우스 오른쪽 버튼으로 클릭하고 열기를 선택하거나 `bash install.command`를 실행합니다.
4. 터미널이 앱을 수정하지 못하도록 차단되었다는 메시지가 나타나면 **시스템 설정 > 개인정보 보호 및 보안 > 앱 관리**에서 터미널을 허용한 뒤 다시 실행합니다.

### AI 에이전트로 설치하기

아래 내용을 AI 코딩 에이전트(예: Antigravity 에이전트)에 붙여 넣으세요. 에이전트가 패키지를 내려받아 검증하고 설치 창을 엽니다. 언어 선택과 Antigravity 종료는 직접 합니다.

```text
이 컴퓨터에 Antigravity 언어 팩(https://github.com/AntigravityLanguagePack/AntigravityLanguagePack)을 설치해 줘:
1. 운영 체제를 확인해. Windows와 macOS만 지원하니, 그 밖의 운영 체제라면 멈추고 알려 줘.
2. https://api.github.com/repos/AntigravityLanguagePack/AntigravityLanguagePack/releases/latest를 읽고 agy-i18n-<버전>-windows.zip 또는 agy-i18n-<버전>-macos.zip을 내 다운로드 폴더에 내려받아.
3. 파일의 SHA-256을 계산해서 릴리스 데이터에 있는 해당 파일의 "digest" 필드와 비교해. 다르면 파일을 지우고 멈춰.
4. zip과 같은 위치에 압축을 풀어. Windows에서는 먼저 zip에 Unblock-File을 실행해.
5. 설치 프로그램은 여기서 실행하지 말고 새 창에서 열어. Windows: Start-Process "<압축을 푼 폴더>\install.cmd". macOS: open "<압축을 푼 폴더>/install.command". Antigravity를 닫거나 강제 종료하지 마. 설치 프로그램이 내가 직접 종료할 때까지 기다려.
6. 설치 창에서 언어를 고르고, 안내가 나오면 Antigravity를 종료하라고 나에게 알려 줘. 마지막에 설치 프로그램이 GitHub에서 프로젝트에 스타를 누를지 물어볼 거야.
```

## 제거

- Windows: **설정 > 앱**에서 'Antigravity 언어 팩'을(를) 찾아 **제거**를 누릅니다. 또는 Win+R을 누르고 `%LOCALAPPDATA%\agy-i18n\uninstall.cmd`를 붙여넣은 뒤 Enter를 누릅니다.
- macOS: 홈 폴더의 '응용 프로그램' 폴더에서 **Antigravity 언어 팩 제거**을(를) 더블 클릭합니다(Finder에서 Shift+Command+H를 누른 뒤 '응용 프로그램'을 엽니다). 또는 터미널에서 `bash ~/Library/Application\ Support/agy-i18n/uninstall.command`를 실행합니다.

원본 `app.asar`는 바이트 단위로 동일하게 재구성되며 SHA-256으로 검증됩니다.

## 업데이트와 자동 복구

Antigravity 업데이트는 `app.asar`를 교체하므로 언어 팩이 제거됩니다. 두 가지 방식으로 복원합니다.

- **업데이트 브리지.** Antigravity가 업데이트를 설치하면 일회성 스크립트가 설치 프로그램이 끝나기를 기다렸다가 팩을 다시 적용하고 Antigravity를 다시 실행합니다.
- **자동 복구**(기본값 켜짐). Windows: 예약된 작업 `\agy-i18n\AutoHeal`이 로그온 시와 5분마다 실행됩니다. macOS: LaunchAgent `com.agy-i18n.autoheal`이 `app.asar`가 변경될 때와 5분마다 실행됩니다. 각 실행은 몇 밀리초 만에 끝나고 종료됩니다. Antigravity가 실행 중이면 사용자가 종료할 때까지 기다리며, 프로세스를 강제로 종료하지 않습니다.

**언어 팩 자동 업데이트**(기본값 켜짐). 자동 복구 작업은 GitHub에 새 언어 팩이 나왔는지도 확인합니다(최대 12시간에 한 번). 새 버전은 다운로드한 뒤 GitHub가 릴리스마다 공개하는 SHA-256으로 검증하고, 다음에 Antigravity가 종료되어 있을 때 백그라운드에서 설치합니다. 완료되면 알림이 표시됩니다. 끄려면 설치 프로그램을 `-NoAutoUpdate`(Windows) 또는 `--no-auto-update`(macOS)와 함께 실행하세요. 1.4.3 이전 버전은 스스로 업데이트할 수 없으므로 1.4.3 이상을 한 번 직접 설치하세요.

로그: `%LOCALAPPDATA%\agy-i18n\logs`(Windows), `~/Library/Application Support/agy-i18n/logs`(macOS).

## 작동 방식

- 패처는 `app.asar`에 파일을 추가하고 메인 엔트리에 `require` 한 줄을 추가합니다. 원본 바이트는 이동하지 않습니다.
- 세션 프리로드가 페이지 스크립트보다 먼저 격리된 월드에서 실행됩니다. 디버깅 포트와 상주 프로세스가 없습니다. 언어 팩 자체는 네트워크에 접속하지 않으며, GitHub에 접속하는 것은 위의 업데이트 확인뿐입니다.
- Antigravity 자체 페이지만 번역합니다. 내장 브라우저 페이지와 외부 사이트는 무시합니다.
- 기존 텍스트 노드의 텍스트를 제자리에서 교체하며, 노드를 추가하거나 제거하지 않습니다. 영어로 되돌리면 원래 텍스트가 복원됩니다.
- 코드, 터미널, 편집기, 채팅 메시지, 대화 제목은 번역하지 않습니다.
- 언어 선택기는 설정 페이지의 네이티브 드롭다운 행을 복제하므로 앱의 글꼴 및 스타일과 일치합니다.
- 네이티브 메뉴, 트레이 메뉴, 대화 상자는 섀도 메뉴를 통해 번역되므로 Antigravity 자체의 레이블 조회가 계속 작동합니다.
- Electron의 ASAR 무결성 검사가 활성화되어 있으면 설치가 중단됩니다.

## 안전성

- 환경 변수 `AGY_I18N=off`로 Antigravity를 시작하면 언어 팩을 완전히 건너뜁니다.
- 팩 내부에서 오류가 발생하면 UI는 영어로 유지되며, Antigravity 시작을 막지 않습니다.
- 공식 설치 프로그램으로 Antigravity를 다시 설치하면 항상 원래 앱으로 복원됩니다.

## 누락된 번역

새 Antigravity 버전에는 새 텍스트가 추가됩니다. 보고하려면:

1. Antigravity를 열고 영어 텍스트가 표시되는 페이지를 방문합니다.
2. `extract-strings.cmd` 또는 `node src/extract-strings.js`를 실행합니다.
3. 바탕 화면에 생성된 `agy-missing-strings.json`을 [이슈](https://github.com/AntigravityLanguagePack/AntigravityLanguagePack/issues/new?template=missing-translation.yml)에 첨부합니다.
4. 번역되지 않은 텍스트가 보이는 스크린샷을 첨부합니다. 업로드하기 전에 이름, 이메일 주소, 프로필 사진, 대화 제목, 파일 경로, 프로젝트 이름 같은 개인 정보는 잘라내거나 가려 주세요.

이 도구는 로컬 UI 캐시와 `app.asar`만 읽으며 아무것도 변경하지 않습니다.

## 개발

```bash
npm install
npm test                                              # unit tests
ELECTRON_BIN=/path/to/electron node test/e2e/run.js   # end-to-end test in real Electron (needs xvfb)
PWSH=/path/to/pwsh bash test/e2e/ps-test.sh           # Windows install/update/uninstall flow
bash test/e2e/mac-test.sh                             # macOS install/update/uninstall flow
npm run release                                       # build release zips
```

`package.json`의 `version`을 올리고 `main`에 푸시하면 GitHub Actions를 통해 릴리스가 게시됩니다.

## 제한 사항

- 데스크톱 앱만 지원합니다. Antigravity IDE(VS Code 포크)는 아직 지원하지 않습니다.
- 새 Antigravity 버전에서 추가된 텍스트는 사전이 업데이트될 때까지 영어로 표시됩니다.

## 라이선스

MIT
