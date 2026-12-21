// 자동화 테스트용 가짜 Repository
// 실제 서버 없이 메모의 생성, 조회, 수정, 삭제를 검증한다.

import 'package:final_starter/data/note_repository.dart';
import 'package:final_starter/models/note.dart';

class FakeNoteRepository implements NoteRepository {
  FakeNoteRepository({List<Note>? seed, this.fail = false})
    : notes = List.of(seed ?? []);

  final List<Note> notes;
  bool fail;

  int _nextId = 100;

  @override
  Future<List<Note>> fetchAll() async {
    if (fail) {
      throw Exception('테스트 서버 오류');
    }

    return List.of(notes);
  }

  @override
  Future<Note> create(Note draft) async {
    if (fail) {
      throw Exception('저장 실패');
    }

    while (notes.any((note) => note.id == '$_nextId')) {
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

    notes.add(saved);

    return saved;
  }

  @override
  Future<Note> update(Note note) async {
    if (fail) {
      throw Exception('수정 실패');
    }

    final index = notes.indexWhere((item) => item.id == note.id);

    if (index < 0) {
      throw Exception('메모를 찾을 수 없습니다.');
    }

    notes[index] = note;

    return note;
  }

  @override
  Future<void> delete(String id) async {
    if (fail) {
      throw Exception('삭제 실패');
    }

    final index = notes.indexWhere((note) => note.id == id);

    if (index < 0) {
      throw Exception('메모를 찾을 수 없습니다.');
    }

    notes.removeAt(index);
  }
}

/// 테스트에서 공통으로 사용하는 메모 데이터
final sampleNote = Note(
  id: '1',
  title: '기말 프로젝트',
  content: '프로젝트 개발 및 프로젝트 발표 준비',
  category: '학습',
  createdAt: DateTime(2026, 12, 15),
  updatedAt: DateTime(2026, 12, 21),
);
