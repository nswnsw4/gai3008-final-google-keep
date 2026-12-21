// 데이터 모델 — server/db.json의 "notes" 한 항목.
// 메모 작성, 수정, 검색 및 정렬에 필요한 데이터를 관리한다.

class Note {
  const Note({
    required this.id,
    required this.title,
    required this.content,
    required this.category,
    required this.createdAt,
    required this.updatedAt,
    this.isFavorite = false,
  });

  // json-server 버전에 따라 숫자 또는 문자열 id를 사용할 수 있다.
  final String id;
  final String title;
  final String content;
  final String category;
  final bool isFavorite;
  final DateTime createdAt;
  final DateTime updatedAt;

  /// 서버 JSON(Map) → Note 객체로 변환한다.
  /// 형식이 잘못된 데이터는 null을 반환하여 앱 오류를 방지한다.
  static Note? fromJson(Object? json) {
    if (json is! Map) return null;

    final id = json['id'];
    final title = json['title'];
    final content = json['content'];
    final category = json['category'];
    final isFavorite = json['isFavorite'];
    final createdAt = json['createdAt'];
    final updatedAt = json['updatedAt'];

    // 필수 데이터의 존재 여부와 자료형을 확인한다.
    if (id is! int && id is! String) return null;

    if (title is! String ||
        content is! String ||
        category is! String ||
        createdAt is! String ||
        updatedAt is! String) {
      return null;
    }

    // 날짜 문자열을 DateTime 객체로 변환한다.
    final createdDate = DateTime.tryParse(createdAt);
    final updatedDate = DateTime.tryParse(updatedAt);

    if (createdDate == null || updatedDate == null) {
      return null;
    }

    return Note(
      id: '$id',
      title: title,
      content: content,
      category: category,
      isFavorite: isFavorite is bool ? isFavorite : false,
      createdAt: createdDate,
      updatedAt: updatedDate,
    );
  }

  /// Note 객체 → 서버에 전송할 JSON 데이터로 변환한다.
  /// id는 json-server에서 자동으로 생성한다.
  Map<String, Object?> toJson() => {
    'title': title,
    'content': content,
    'category': category,
    'isFavorite': isFavorite,
    'createdAt': createdAt.toIso8601String(),
    'updatedAt': updatedAt.toIso8601String(),
  };

  /// 기존 객체를 직접 변경하지 않고 수정된 복사본을 생성한다.
  /// 메모 수정 및 중요 메모 상태 변경에 사용한다.
  Note copyWith({
    String? title,
    String? content,
    String? category,
    bool? isFavorite,
    DateTime? updatedAt,
  }) {
    return Note(
      id: id,
      title: title ?? this.title,
      content: content ?? this.content,
      category: category ?? this.category,
      isFavorite: isFavorite ?? this.isFavorite,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

/// 메모 작성 화면과 검색 및 필터 화면에서 공통으로 사용한다.
const noteCategories = ['학습', '업무', '일상', '건강', '개인', '기타'];
