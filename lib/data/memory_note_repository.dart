// 메모리 Repository — 서버 없이 실행하는 데모 환경에서 사용한다.
// 메모리 내부의 List를 활용하여 GET, POST, PATCH, DELETE를 구현한다.
// 실제 서버 연동은 HttpNoteRepository에서 담당한다.

import '../models/note.dart';
import 'note_repository.dart';

class MemoryNoteRepository implements NoteRepository {
  MemoryNoteRepository({List<Note>? seed}) : _notes = [...(seed ?? demoNotes)];

  final List<Note> _notes;
  int _nextId = 100;

  // 실제 서버 통신과 유사한 로딩 상태를 구현한다.
  static const _latency = Duration(milliseconds: 400);

  /// GET — 전체 메모 목록을 조회한다.
  @override
  Future<List<Note>> fetchAll() async {
    await Future<void>.delayed(_latency);

    // 원본 데이터를 직접 수정하지 못하도록 복사본을 반환한다.
    return List.of(_notes);
  }

  /// POST — 새로운 메모를 생성한다.
  @override
  Future<Note> create(Note draft) async {
    await Future<void>.delayed(_latency);

    // 기존 메모와 중복되지 않는 ID를 생성한다.
    while (_notes.any((note) => note.id == '$_nextId')) {
      _nextId++;
    }

    final saved = Note(
      id: '${_nextId++}',
      title: draft.title,
      content: draft.content,
      category: draft.category,
      isFavorite: draft.isFavorite,
      createdAt: draft.createdAt,
      updatedAt: draft.updatedAt,
    );

    _notes.add(saved);
    return saved;
  }

  /// PATCH — 기존 메모의 내용 및 중요 상태를 수정한다.
  @override
  Future<Note> update(Note note) async {
    await Future<void>.delayed(_latency);

    final index = _notes.indexWhere((item) => item.id == note.id);

    if (index < 0) {
      throw Exception('해당 메모를 찾을 수 없습니다.');
    }

    _notes[index] = note;
    return note;
  }

  /// DELETE — 선택한 메모를 삭제한다.
  @override
  Future<void> delete(String id) async {
    await Future<void>.delayed(_latency);

    final index = _notes.indexWhere((item) => item.id == id);

    if (index < 0) {
      throw Exception('삭제할 메모를 찾을 수 없습니다.');
    }

    _notes.removeAt(index);
  }
}

/// 데모 환경에서 사용하는 초기 메모 데이터.
/// 검색, 필터, 정렬 및 중요 메모 기능을 확인할 수 있도록 구성한다.
final demoNotes = [
  Note(
    id: '1',
    title: '응용모바일프로그래밍 기말 프로젝트',
    content:
        '기말 프로젝트 제출 기한은 12월 23일 오후 11시 59분이다.\n\n'
        '프로젝트 필수 구현 사항\n'
        '1. Flutter 화면 5개 구성\n'
        '2. Provider 상태 관리\n'
        '3. json-server 데이터 저장\n'
        '4. 사용자 입력 검증\n'
        '5. 애니메이션 구현\n\n'
        '프로젝트 테스트 계획\n'
        '실기기에서 프로젝트를 실행하고 주요 기능을 확인한다.\n\n'
        '프로젝트 제출 준비\n'
        '발표 자료와 프로젝트 시연 영상을 준비한다.',
    category: '학습',
    isFavorite: true,
    createdAt: DateTime(2026, 12, 15, 9),
    updatedAt: DateTime(2026, 12, 21, 14, 30),
  ),
  Note(
    id: '2',
    title: '이번 주 장보기 목록',
    content: '우유 2개\n계란 한 판\n닭가슴살\n바나나\n사과\n커피 원두',
    category: '일상',
    createdAt: DateTime(2026, 12, 20, 10),
    updatedAt: DateTime(2026, 12, 20, 10),
  ),
  Note(
    id: '3',
    title: '운영체제 시험 정리',
    content:
        '프로세스와 스레드의 차이점 정리하기.\n\n'
        'CPU 스케줄링 알고리즘\n'
        '1. FCFS: 먼저 도착한 프로세스부터 실행한다.\n'
        '2. SJF: 실행 시간이 짧은 프로세스를 먼저 실행한다.\n'
        '3. Round Robin: 각 프로세스에 일정한 시간을 할당한다.\n\n'
        '시험 전 프로세스 상태 전이 과정을 복습한다.',
    category: '학습',
    isFavorite: true,
    createdAt: DateTime(2026, 12, 10, 13),
    updatedAt: DateTime(2026, 12, 18, 16, 20),
  ),
  Note(
    id: '4',
    title: '주간 운동 계획',
    content:
        '월요일: 가슴, 삼두\n화요일: 등, 이두\n'
        '수요일: 하체\n목요일: 휴식\n금요일: 어깨, 복근',
    category: '건강',
    createdAt: DateTime(2026, 12, 14, 18),
    updatedAt: DateTime(2026, 12, 19, 8, 30),
  ),
  Note(
    id: '5',
    title: '이메일 마케팅 아이디어',
    content:
        '커피 브랜드 이메일 캠페인 기획\n\n'
        '1. 신규 고객 환영 이메일\n'
        '2. 커피 추출 방법 소개\n'
        '3. 고객 후기 소개\n'
        '4. 할인 프로모션 안내',
    category: '업무',
    isFavorite: true,
    createdAt: DateTime(2026, 12, 17, 11),
    updatedAt: DateTime(2026, 12, 21, 9, 15),
  ),
  Note(
    id: '6',
    title: '겨울방학 여행 계획',
    content:
        '부산 2박 3일 여행\n\n'
        '첫째 날: 감천문화마을\n'
        '둘째 날: 해운대, 광안리\n'
        '셋째 날: 국제시장\n\n'
        '예상 예산: 30만 원',
    category: '개인',
    createdAt: DateTime(2026, 12, 12, 15),
    updatedAt: DateTime(2026, 12, 16, 12),
  ),
];
