// Repository — 서버와의 데이터 통신을 담당한다.
// 화면에서는 직접 HTTP 요청을 보내지 않고 ViewModel을 통해 접근한다.

import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config.dart';
import '../models/note.dart';

/// 메모 데이터 관리에 필요한 기능을 정의하는 인터페이스.
/// 테스트 및 데모 환경에서는 다른 구현체로 교체할 수 있다.
abstract class NoteRepository {
  Future<List<Note>> fetchAll();
  Future<Note> create(Note draft);
  Future<Note> update(Note note);
  Future<void> delete(String id);
}

/// json-server를 활용한 메모 데이터 관리 (CRUD)
class HttpNoteRepository implements NoteRepository {
  final _client = http.Client();

  static const _timeout = Duration(seconds: 5);

  static const _json = {'Content-Type': 'application/json; charset=utf-8'};

  /// config.dart에서 관리하는 서버 주소를 사용한다.
  Uri _uri(String path) => Uri.parse('$apiBase/$path');

  /// GET /notes — 서버에 저장된 모든 메모를 조회한다.
  @override
  Future<List<Note>> fetchAll() async {
    final res = await _client.get(_uri('notes')).timeout(_timeout);

    _check(res);

    // 한글 데이터가 깨지지 않도록 UTF-8로 디코딩한다.
    final decoded = jsonDecode(utf8.decode(res.bodyBytes));

    if (decoded is! List) {
      throw const FormatException('메모 목록 형식이 올바르지 않습니다.');
    }

    // 데이터 형식이 올바른 메모만 목록에 추가한다.
    final notes = <Note>[];

    for (final item in decoded) {
      final note = Note.fromJson(item);

      if (note != null) {
        notes.add(note);
      }
    }

    return notes;
  }

  /// POST /notes — 새로운 메모를 서버에 저장한다.
  @override
  Future<Note> create(Note draft) async {
    final res = await _client
        .post(_uri('notes'), headers: _json, body: jsonEncode(draft.toJson()))
        .timeout(_timeout);

    return _parseOne(res);
  }

  /// PATCH /notes/{id} — 기존 메모의 내용 및 중요 상태를 수정한다.
  @override
  Future<Note> update(Note note) async {
    final res = await _client
        .patch(
          _uri('notes/${note.id}'),
          headers: _json,
          body: jsonEncode(note.toJson()),
        )
        .timeout(_timeout);

    return _parseOne(res);
  }

  /// DELETE /notes/{id} — 선택한 메모를 서버에서 삭제한다.
  @override
  Future<void> delete(String id) async {
    final res = await _client.delete(_uri('notes/$id')).timeout(_timeout);

    _check(res);
  }

  /// 서버에서 반환한 JSON 데이터를 Note 객체로 변환한다.
  Note _parseOne(http.Response res) {
    _check(res);

    final note = Note.fromJson(jsonDecode(utf8.decode(res.bodyBytes)));

    if (note == null) {
      throw const FormatException('메모 데이터 형식이 올바르지 않습니다.');
    }

    return note;
  }

  /// HTTP 응답 상태를 확인하고 실패 시 예외를 발생시킨다.
  void _check(http.Response res) {
    if (res.statusCode < 200 || res.statusCode >= 300) {
      throw http.ClientException('HTTP ${res.statusCode}', res.request?.url);
    }
  }

  /// 사용이 끝난 HTTP 클라이언트의 자원을 정리한다.
  void dispose() {
    _client.close();
  }
}
