# Google Keep v2 — JSON Server

Google Keep v2의 메모 데이터를 저장하고 관리하기 위한 REST API 서버입니다.
json-server 0.17.4를 사용하여 메모 조회, 작성, 수정 및 삭제 기능을 제공합니다.

## 1. 서버 실행 방법

프로젝트 루트 디렉터리에서 다음 명령어를 실행합니다.

```bash
cd server
npm install
npm run mock
```

서버 실행 후 아래 주소에서 메모 데이터를 확인할 수 있습니다.

http://localhost:3000/notes

## 2. 실행 명령어

| 명령어 | 설명 |
|---|---|
| `npm install` | 필요한 패키지 설치 |
| `npm run mock` | JSON Server 실행 (포트 3000) |
| `npm run mock:slow` | 응답을 2초 지연하여 로딩 상태 확인 |
| `npm run reset` | 초기 메모 데이터로 복원 |

## 3. REST API

| HTTP 메서드 | 엔드포인트 | 기능 |
|---|---|---|
| GET | `/notes` | 전체 메모 조회 |
| GET | `/notes/:id` | 특정 메모 조회 |
| POST | `/notes` | 새로운 메모 작성 |
| PATCH | `/notes/:id` | 기존 메모 수정 및 중요 메모 상태 변경 |
| DELETE | `/notes/:id` | 메모 삭제 |

## 4. 데이터 구조

메모 데이터는 `db.json`의 `notes` 배열에 저장됩니다.

| 필드 | 자료형 | 설명 |
|---|---|---|
| id | Number | 메모 고유 식별자 |
| title | String | 메모 제목 |
| content | String | 메모 본문 |
| category | String | 메모 카테고리 |
| isFavorite | Boolean | 중요 메모 여부 |
| createdAt | String | 최초 작성 일시 (ISO 8601) |
| updatedAt | String | 마지막 수정 일시 (ISO 8601) |

### 데이터 예시

```json
{
  "id": 1,
  "title": "응용모바일프로그래밍 기말 프로젝트",
  "content": "기말 프로젝트 제출 준비 및 기능 테스트",
  "category": "학습",
  "isFavorite": true,
  "createdAt": "2026-12-15T09:00:00",
  "updatedAt": "2026-12-21T14:30:00"
}
```

## 5. 실행 환경별 서버 주소

| 실행 환경 | 서버 주소 |
|---|---|
| Chrome (PC) | `http://localhost:3000` |
| Android 에뮬레이터 | `http://10.0.2.2:3000` |
| iOS 시뮬레이터 | `http://localhost:3000` |
| 모바일 실기기 | `http://<PC의 IPv4 주소>:3000` |

모바일 실기기에서 테스트할 경우 PC와 스마트폰을 동일한 Wi-Fi에 연결합니다.

서버 주소는 `lib/config.dart`에서 관리하며,
`--dart-define=API_BASE` 옵션을 통해 변경할 수 있습니다.

## 6. 데이터 초기화

- `db.json`은 앱에서 사용하는 실제 메모 데이터입니다.
- `db.seed.json`은 초기 상태 복원을 위한 예시 데이터입니다.
- 메모 작성, 수정 및 삭제 시 `db.json`에 변경 사항이 반영됩니다.

초기 데이터로 복원하려면 서버를 종료한 후 다음 명령어를 실행합니다.

```bash
npm run reset
```

초기화하면 기존 변경 사항이 사라지므로 주의해야 합니다.

## 7. 주의 사항

- 본 서버는 수업 프로젝트 및 테스트 목적으로 사용합니다.
- 실제 개인정보, 학번, 전화번호 등 민감한 정보를 저장하지 않습니다.
- 인증 기능이 없으므로 신뢰할 수 있는 네트워크에서만 실행합니다.
- `node_modules` 디렉터리는 Git 저장소에 포함하지 않습니다.