// ViewModel — 여러 화면에서 공유하는 메모 데이터를 관리한다.
// Provider와 ChangeNotifier를 활용하여 상태 변경을 화면에 반영한다.

import 'package:flutter/foundation.dart';

import '../config.dart';
import '../data/note_repository.dart';
import '../models/note.dart';

/// FutureBuilder의 4가지 상태를 확인하기 위한 데모 기능
enum DemoState {
  normal('정상'),
  slow('느리게(3초 로딩)'),
  error('오류 내기'),
  empty('빈 목록');

  const DemoState(this.label);
  final String label;

  static DemoState fromName(String name) => DemoState.values.firstWhere(
    (s) => s.name == name,
    orElse: () => DemoState.normal,
  );
}

/// 메모 정렬 기준
enum NoteSort {
  updatedNewest('최근 수정순'),
  createdNewest('최신 작성순'),
  createdOldest('오래된 작성순'),
  title('제목순');

  const NoteSort(this.label);
  final String label;
}

class NoteViewModel extends ChangeNotifier {
  NoteViewModel(this._repo, {DemoState? demoState})
    : _demoState = demoState ?? DemoState.fromName(demoStateFromDefine) {
    load();
  }

  final NoteRepository _repo;

  // 전체 메모 목록을 한 곳에서 관리한다.
  List<Note> _notes = [];

  List<Note> get notes => List.unmodifiable(_notes);

  // FutureBuilder에서 사용하는 Future를 한 번 생성하여 보관한다.
  late Future<List<Note>> _notesFuture;

  Future<List<Note>> get notesFuture => _notesFuture;

  // 데모 상태
  DemoState _demoState;

  DemoState get demoState => _demoState;

  // 검색 및 필터 상태
  String _searchQuery = '';
  String _selectedCategory = '전체';
  bool _favoritesOnly = false;
  NoteSort _sort = NoteSort.updatedNewest;

  String get searchQuery => _searchQuery;
  String get selectedCategory => _selectedCategory;
  bool get favoritesOnly => _favoritesOnly;
  NoteSort get sort => _sort;

  // 중복 저장 및 오래된 서버 응답으로 인한 상태 변경을 방지한다.
  bool _isSaving = false;
  bool _disposed = false;
  int _loadVersion = 0;

  bool get isSaving => _isSaving;

  /// 서버에서 전체 메모 목록을 불러온다.
  void load() {
    if (_disposed) return;

    final version = ++_loadVersion;
    _notesFuture = _fetchWithDemo(version);

    notifyListeners();
  }

  /// 로딩, 오류, 빈 목록, 정상 데이터 상태를 구현한다.
  Future<List<Note>> _fetchWithDemo(int version) async {
    List<Note> result;

    switch (_demoState) {
      case DemoState.slow:
        await Future<void>.delayed(const Duration(seconds: 3));
        result = await _repo.fetchAll();

      case DemoState.error:
        await Future<void>.delayed(const Duration(milliseconds: 300));
        throw Exception('데모 오류입니다. 데모 상태를 정상으로 변경해 주세요.');

      case DemoState.empty:
        result = <Note>[];

      case DemoState.normal:
        result = await _repo.fetchAll();
    }

    // 가장 최근에 요청한 데이터만 화면에 반영한다.
    if (!_disposed && version == _loadVersion) {
      _notes = List.of(result);
      notifyListeners();
    }

    return List<Note>.unmodifiable(result);
  }

  /// 데모 상태를 변경하고 목록을 다시 불러온다.
  void setDemoState(DemoState state) {
    _demoState = state;
    load();
  }

  /// ID를 기준으로 특정 메모를 조회한다.
  Note? findById(String id) {
    for (final note in _notes) {
      if (note.id == id) {
        return note;
      }
    }

    return null;
  }

  /// 중요 메모 여부를 확인한다.
  bool isFavorite(String id) {
    return findById(id)?.isFavorite ?? false;
  }

  /// 전체 중요 메모 개수를 반환한다.
  int get favoriteCount {
    return _notes.where((note) => note.isFavorite).length;
  }

  /// 검색어를 변경한다.
  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  /// 카테고리 필터를 변경한다.
  void setCategory(String category) {
    _selectedCategory = category;
    notifyListeners();
  }

  /// 중요 메모만 표시하도록 설정한다.
  void setFavoritesOnly(bool value) {
    _favoritesOnly = value;
    notifyListeners();
  }

  /// 정렬 기준을 변경한다.
  void setSort(NoteSort value) {
    _sort = value;
    notifyListeners();
  }

  /// 검색어, 필터 및 정렬 조건을 초기화한다.
  void resetFilters() {
    _searchQuery = '';
    _selectedCategory = '전체';
    _favoritesOnly = false;
    _sort = NoteSort.updatedNewest;

    notifyListeners();
  }

  /// 검색, 필터 및 정렬 조건을 적용한 메모 목록을 반환한다.
  List<Note> get filteredNotes {
    final query = _searchQuery.trim().toLowerCase();

    final result = _notes.where((note) {
      // 제목과 본문에서 검색어를 찾는다.
      final matchesSearch =
          query.isEmpty ||
          note.title.toLowerCase().contains(query) ||
          note.content.toLowerCase().contains(query);

      // 선택한 카테고리와 일치하는 메모를 찾는다.
      final matchesCategory =
          _selectedCategory == '전체' || note.category == _selectedCategory;

      // 중요 메모 필터를 적용한다.
      final matchesFavorite = !_favoritesOnly || note.isFavorite;

      return matchesSearch && matchesCategory && matchesFavorite;
    }).toList();

    // 원본 목록을 변경하지 않고 검색 결과만 정렬한다.
    switch (_sort) {
      case NoteSort.updatedNewest:
        result.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));

      case NoteSort.createdNewest:
        result.sort((a, b) => b.createdAt.compareTo(a.createdAt));

      case NoteSort.createdOldest:
        result.sort((a, b) => a.createdAt.compareTo(b.createdAt));

      case NoteSort.title:
        result.sort((a, b) => a.title.compareTo(b.title));
    }

    return result;
  }

  /// 중요 메모 상태를 변경하고 서버에 저장한다.
  Future<void> toggleFavorite(String id) async {
    final note = findById(id);

    if (note == null) {
      throw Exception('해당 메모를 찾을 수 없습니다.');
    }

    final updated = note.copyWith(isFavorite: !note.isFavorite);

    await save(updated, isNew: false);
  }

  /// 새로운 메모를 작성하거나 기존 메모를 수정한다.
  Future<Note> save(Note note, {required bool isNew}) async {
    if (_isSaving) {
      throw StateError('다른 저장 작업이 진행 중입니다.');
    }

    _isSaving = true;
    notifyListeners();

    try {
      final saved = isNew ? await _repo.create(note) : await _repo.update(note);

      if (_disposed) return saved;

      // 서버에 저장된 결과를 공유 상태에 반영한다.
      final index = _notes.indexWhere((item) => item.id == saved.id);

      if (index < 0) {
        _notes.add(saved);
      } else {
        _notes[index] = saved;
      }

      // 이전 조회 요청이 수정된 데이터를 덮어쓰지 않도록 한다.
      _loadVersion++;

      _notesFuture = Future.value(List<Note>.unmodifiable(_notes));

      return saved;
    } finally {
      _isSaving = false;

      if (!_disposed) {
        notifyListeners();
      }
    }
  }

  /// 서버에서 메모를 삭제한 후 공유 목록에서도 제거한다.
  Future<void> deleteNote(String id) async {
    if (_isSaving) {
      throw StateError('다른 저장 작업이 진행 중입니다.');
    }

    _isSaving = true;
    notifyListeners();

    try {
      await _repo.delete(id);

      if (_disposed) return;

      _notes.removeWhere((note) => note.id == id);

      _loadVersion++;

      _notesFuture = Future.value(List<Note>.unmodifiable(_notes));
    } finally {
      _isSaving = false;

      if (!_disposed) {
        notifyListeners();
      }
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _loadVersion++;

    if (_repo is HttpNoteRepository) {
      _repo.dispose();
    }

    super.dispose();
  }
}
