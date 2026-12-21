// 메모 Repository 및 데이터 모델 단위 테스트

import 'package:flutter_test/flutter_test.dart';
import 'package:final_starter/data/memory_note_repository.dart';
import 'package:final_starter/models/note.dart';

import 'fakes.dart';

void main() {
  group('메모 Repository 테스트', () {
    test('초기 메모 목록 조회', () async {
      final repo = MemoryNoteRepository(seed: [sampleNote]);

      final notes = await repo.fetchAll();

      expect(notes.length, 1);
      expect(notes.first.title, '기말 프로젝트');
    });

    test('새로운 메모 생성', () async {
      final repo = MemoryNoteRepository(seed: []);

      final saved = await repo.create(sampleNote);
      final notes = await repo.fetchAll();

      expect(notes.length, 1);
      expect(saved.title, '기말 프로젝트');
      expect(saved.id, isNotEmpty);
    });

    test('기존 메모 수정', () async {
      final repo = MemoryNoteRepository(seed: [sampleNote]);

      final updated = sampleNote.copyWith(title: '수정된 프로젝트');

      await repo.update(updated);

      final notes = await repo.fetchAll();

      expect(notes.first.title, '수정된 프로젝트');
      expect(notes.length, 1);
    });

    test('메모 삭제', () async {
      final repo = MemoryNoteRepository(seed: [sampleNote]);

      await repo.delete(sampleNote.id);

      final notes = await repo.fetchAll();

      expect(notes, isEmpty);
    });

    test('중요 메모 상태 변경', () async {
      final repo = MemoryNoteRepository(seed: [sampleNote]);

      await repo.update(sampleNote.copyWith(isFavorite: true));

      final notes = await repo.fetchAll();

      expect(notes.first.isFavorite, isTrue);
    });
  });

  group('메모 데이터 모델 테스트', () {
    test('JSON 데이터를 Note 객체로 변환', () {
      final json = {
        'id': 1,
        'title': '테스트 메모',
        'content': '테스트 내용',
        'category': '학습',
        'isFavorite': true,
        'createdAt': '2026-12-15T09:00:00',
        'updatedAt': '2026-12-21T10:00:00',
      };

      final note = Note.fromJson(json);

      expect(note, isNotNull);
      expect(note!.id, '1');
      expect(note.title, '테스트 메모');
      expect(note.isFavorite, isTrue);
    });

    test('잘못된 JSON 데이터 처리', () {
      final note = Note.fromJson({'title': '잘못된 데이터'});

      expect(note, isNull);
    });

    test('메모 복사 시 원본 데이터 유지', () {
      final updated = sampleNote.copyWith(title: '변경된 제목');

      expect(sampleNote.title, '기말 프로젝트');
      expect(updated.title, '변경된 제목');
    });
  });
}
