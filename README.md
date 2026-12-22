# Google Keep v2

## 1. 앱 소개

**대학생이 여러 메모 중에서 원하는 메모를 찾고, 긴 본문에서 필요한 문장까지 바로 이동할 수 있도록 돕는다.**

Google Keep v2는 강의 노트, 과제 일정, 회의록을 한곳에 기록하는 Flutter 앱이다. 제목과 본문을 함께 검색하고 카테고리나 중요 표시로 결과를 좁힐 수 있다. 예를 들어 ‘프로젝트’를 검색해 기말 과제 메모를 연 뒤, 본문에서 같은 단어가 등장하는 일곱 곳을 화살표로 오갈 수 있다. 현재 위치는 주황색과 밑줄로, 나머지는 노란색으로 표시해 읽던 위치를 구분할 수 있다.

| 메모 목록 | 검색 및 필터 | 메모 내 검색 |
|---|---|---|
| ![메모 목록](docs/screenshots/17_mobile_list.png) | ![검색 조건](docs/screenshots/20_mobile_filter.png) | ![본문의 두 번째 검색 결과](docs/screenshots/21_mobile_search.png) |

[전체 실행 화면 보기](docs/screenshots/README.md)

## 2. 문제와 목적

수업과 팀 활동을 병행하는 학생은 같은 단어가 들어간 메모를 여러 개 저장한다. 과제 제출 직전에 ‘프로젝트’라는 단어만 기억난다면 어떤 메모를 열어야 할까?

**사용자 여정에서 가장 불편한 순간**은 메모를 찾은 뒤에도 긴 본문을 처음부터 훑어야 할 때다. 예시 데이터에서 [‘프로젝트’로 검색하면 메모 두 개](docs/screenshots/02_note_search.png)가 나오고, 그중 [기말 프로젝트 메모 본문에만 일곱 곳](docs/screenshots/06_content_search.png)이 일치한다. 이 사례를 기준으로 목록 검색과 본문 검색을 분리했다.

### 성공 기준

- 예시 메모 8개에서 ‘프로젝트’를 검색하면 2개가 나오고, ‘학습’ 필터를 적용하면 기말 프로젝트 메모 1개만 남는다.
- 해당 메모 본문에서 ‘프로젝트’를 검색하면 일치 항목 7개가 표시되고, 다음 버튼을 누르면 직접 스크롤하지 않아도 두 번째 결과와 위치 표시가 함께 바뀐다.

## 3. 사용 기술

| 기술 | 역할 | 적용 파일 |
|---|---|---|
| Flutter · Dart | 목록, 상세, 작성 및 검색 화면 구현 | [main.dart](lib/main.dart), [screens](lib/screens/) |
| Provider · ChangeNotifier | 메모 목록과 중요 표시, 앱 설정 공유 | [main.dart](lib/main.dart), [note_view_model.dart](lib/viewmodels/note_view_model.dart), [settings_view_model.dart](lib/viewmodels/settings_view_model.dart) |
| http · JSON | 서버 요청과 응답 처리, JSON과 메모 객체 간 변환 | [note_repository.dart](lib/data/note_repository.dart), [note.dart](lib/models/note.dart) |
| json-server 0.17.4 | 메모 조회·작성·수정·삭제와 파일 저장 | [package.json](server/package.json), [db.json](server/db.json) |
| Flutter Test | 데이터 모델, 저장소, 입력 검증 및 목록 동작 검사 | [test](test/) |

## 4. 설계와 구현

### 시스템 구조

```mermaid
flowchart TD
  subgraph UI[화면]
    A[목록 · 상세 · 작성 및 수정]
    B[검색 및 필터 · 메모 내 검색]
  end
  subgraph State[상태 관리]
    C[NoteViewModel]
    D[SettingsViewModel]
  end
  subgraph Data[데이터]
    E[NoteRepository]
    F[HTTP 저장소]
    G[메모리 저장소]
  end
  A <--> C
  B <--> C
  D --> A
  C <--> E
  E <--> F
  E <--> G
  F <--> H[json-server /notes]
  H <--> I[db.json]
```

### 데이터 흐름

1. **가져오기** — 목록을 열면 HTTP 저장소가 `GET /notes`로 메모를 요청한다.
2. **정리하기** — JSON을 `Note` 객체로 변환하고 검색어, 카테고리, 중요 표시와 정렬 기준에 맞춰 목록을 구성한다.
3. **보여 주기** — 요청 상태에 따라 로딩, 오류, 빈 목록, 메모 카드를 표시한다.
4. **쓰기** — 작성 폼에서 제목·카테고리·본문을 검사한다. 새 메모는 `POST /notes`, 수정과 중요 표시 변경은 `PATCH /notes/:id`, 삭제는 확인 후 `DELETE /notes/:id`로 처리한다.
5. **공유하기** — Provider를 통해 변경된 상태를 화면에 반영한다. 예를 들어 목록에서 별을 누르면 카드의 별과 상단 중요 메모 개수가 함께 바뀐다.

### 화면 5개와 이동 경로

| 화면 | 진입 방법과 주요 동작 | 구현 파일 |
|---|---|---|
| 1. 목록 | 시작 화면에서 검색, 보기 방식 전환, 중요 표시 | [note_list_screen.dart](lib/screens/note_list_screen.dart) |
| 2. 상세 | 메모 선택 후 본문 확인, 수정, 삭제, 본문 검색 | [note_detail_screen.dart](lib/screens/note_detail_screen.dart) |
| 3. 작성·수정 | 목록의 메모 작성 또는 상세의 연필 버튼으로 진입해 저장 | [note_form_screen.dart](lib/screens/note_form_screen.dart) |
| 4. 검색 및 필터 | 목록에서 정렬 및 필터를 열고 조건별 결과 수 확인 | [note_search_screen.dart](lib/screens/note_search_screen.dart) |
| 5. 메모 내 검색 | 상세에서 돋보기를 눌러 일치 항목 사이를 이동 | [note_content_search_screen.dart](lib/screens/note_content_search_screen.dart) |

**애니메이션과 접근성** — 목록에서 선택한 제목이 상세 화면 제목으로 이어지는 Hero 애니메이션으로 어떤 메모를 열었는지 보여 준다. 움직임 줄이기를 켜면 전환 동작을 생략한다.

**카테고리 추천** — 제목과 본문의 키워드로 카테고리를 추천한다. 화면에 모의 기능임을 명시했으며 외부 AI 모델에 메모를 전송하지 않는다.

## 5. 검증과 고찰

| 검증 항목 | 결과와 실행 화면 |
|---|---|
| 정적 분석과 자동화 테스트 | Windows에서 Flutter 3.50.1로 분석 결과 문제 0건, 테스트 18개 통과 |
| 웹 빌드 | Windows에서 아이콘 최적화 도구 실행이 차단되어 `--no-tree-shake-icons` 옵션으로 빌드 성공 |
| 목록 상태 | [로딩](docs/screenshots/12_loading.png) · [오류](docs/screenshots/13_error.png) · [빈 목록](docs/screenshots/14_empty.png) · [정상](docs/screenshots/01_note_list.png) |
| 입력과 저장 | [필수 입력 검증](docs/screenshots/08_validation.png) · [POST 후 목록](docs/screenshots/09_create.png) · [PATCH 후 상세](docs/screenshots/10_update.png) |
| 삭제와 중요 표시 | [삭제 확인](docs/screenshots/11_delete.png) · [삭제 후 목록](docs/screenshots/22_after_delete.png) · [중요 메모 개수 변경](docs/screenshots/07_favorite.png) |
| iPhone Safari | 같은 Wi-Fi에서 PC 서버에 연결해 5개 화면, 본문 검색 자동 스크롤, 움직임 줄이기를 확인했다. 모바일 가독성을 위해 글자 크기와 입력 영역을 조정했다. |

### 사용자 리뷰

두 사용자의 의견을 바탕으로 검색 화면과 메모 작성 화면을 수정했다.

| 사용자 | 유용했던 기능 | 불편했던 점 | 반영 내용 | 처리 결과 |
|---|---|---|---|---|
| 사용자 A | 메모 내부 검색 | 초기화 버튼이 작아 누르기 어려움 | 버튼 크기 확대, 초기화 아이콘 추가 및 배경색 적용 | 반영 |
| 사용자 B | 정렬 및 필터 | 오류 메시지 등 일부 안내 문구의 가독성이 낮음 | 글자 크기 확대, 색상 대비 강화 및 글자 굵기 조정 | 반영 |

#### 개선 전후 비교

| 개선 항목 | 개선 전 | 개선 후 |
|---|---|---|
| 초기화 버튼 | [기존 화면](docs/screenshots/05_note_filter.png) | [개선 화면](docs/screenshots/24_reset_improved.png) |
| 입력 오류 메시지 | [기존 화면](docs/screenshots/08_validation.png) | [개선 화면](docs/screenshots/25_validation_improved.png) |

두 사용자의 개선 의견을 모두 반영했다. 수정 이후 Chrome에서 화면을 확인했으며, 정적 분석 오류 0건, 자동화 테스트 18개 통과 및 웹 빌드 성공을 확인했다.

### 다크패턴 비교

[메모 공유 옵션 비교 화면](docs/screenshots/16_dark_pattern.png)에서 **사전 선택(Preselection)**의 영향을 보여 준다. 공유 옵션이 처음부터 선택되어 있으면 사용자가 저장만 하려다가 공유에도 동의할 수 있다. 정직한 버전은 기본값을 비공개로 두고 공유가 선택 사항임을 알린다. 두 예시 모두 학습용이며 체크 상태를 저장하거나 실제로 메모를 공유하지 않는다.

### 알려진 한계

- iPhone에서는 Safari로 Flutter 웹 버전을 검증했다. Windows 개발 환경에서 iOS 네이티브 설치는 검증하지 못했고 Android 에뮬레이터는 메모리 사용량 때문에 테스트를 마치지 못했다.
- 키워드가 여러 카테고리에 걸치면 추천이 사용자의 의도와 다를 수 있다.
- json-server에 사용자 인증이 없어 신뢰할 수 있는 로컬 네트워크에서 예시 데이터로만 사용한다.

## 6. 실행 방법

Flutter SDK, Node.js, npm, Chrome이 설치된 환경에서 저장소를 내려받는다. 아래 명령은 Windows PowerShell 기준이다.

```powershell
git clone https://github.com/nswnsw4/gai3008-final-google-keep.git
cd gai3008-final-google-keep
flutter pub get
```

**터미널 1**에서 서버를 실행하고 창을 열어 둔다.

```powershell
cd server
npm.cmd install
npm.cmd run mock
```

[메모 API](http://localhost:3000/notes)에서 데이터가 보이면 **터미널 2**를 프로젝트 루트에서 열어 앱을 실행한다.

```powershell
flutter run -d chrome
```

| 실행 환경 | API 기본 주소 또는 지정할 주소 |
|---|---|
| PC Chrome | `http://localhost:3000` |
| Android 에뮬레이터 | `http://10.0.2.2:3000` |
| iOS 시뮬레이터 | `http://localhost:3000` |
| 같은 Wi-Fi의 스마트폰 | `http://<PC의 IPv4 주소>:3000` |

스마트폰에서 확인하려면 PC에서 `ipconfig`로 Wi-Fi IPv4 주소를 찾고 아래 예시의 주소를 바꾼다. 터미널 2에서 Chrome 실행 명령 대신 다음 명령을 사용한다.

```powershell
$pcIp = "192.168.0.10"
flutter run -d web-server --web-hostname=$pcIp --web-port=8080 --dart-define="API_BASE=http://${pcIp}:3000"
```

스마트폰 브라우저에서 `http://<PC의 IPv4 주소>:8080`을 연다. 8080은 앱 화면, 3000은 메모 API에 사용한다. [서버 실행과 초기화 안내](server/README.md)

### 분석·테스트·웹 빌드

```powershell
flutter analyze
flutter test
flutter build web --no-tree-shake-icons
```

## 7. 참고 자료와 AI 사용 기록

[Flutter](https://docs.flutter.dev/) · [Provider](https://pub.dev/packages/provider) · [http](https://pub.dev/packages/http) · [json-server 0.17.4](https://github.com/typicode/json-server/tree/v0.17.4)

| 도구 | 받아들인 제안 | 프로젝트에 맞게 고친 부분 | 제외한 제안 |
|---|---|---|---|
| ChatGPT | 개발 환경 설정, 메모 CRUD와 검색, 테스트 구성, 문서 및 캡처 정리 | 장소 템플릿을 메모 구조로 바꾸고 iPhone 화면에 맞춰 글자 크기와 입력 영역 조정 | 외부 AI API 연동, 전체 UI 재설계 |

[프로젝트 계획](docs/goal.md) · [확장 기능 선정 이유](docs/menu.md) · [커밋별 진행 기록](docs/progress.md)
