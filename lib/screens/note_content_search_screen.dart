// 화면 5 — 메모 내부 검색 화면
// 긴 메모에서 특정 단어를 빠르게 찾을 수 있도록
// 검색어 강조 표시, 결과 개수, 이전·다음 이동 기능을 제공한다.

import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';

import '../models/note.dart';
import '../widgets/motion.dart';

class NoteContentSearchScreen extends StatefulWidget {
  const NoteContentSearchScreen({super.key, required this.note});

  final Note note;

  @override
  State<NoteContentSearchScreen> createState() =>
      _NoteContentSearchScreenState();
}

class _NoteContentSearchScreenState extends State<NoteContentSearchScreen> {
  static const paper = Color(0xFFFFFEF7);

  // 전체 검색 결과 강조 색상
  static const highlightColor = Color(0xFFFFF176);

  // 현재 선택된 검색 결과 강조 색상
  static const activeColor = Color(0xFFFFB74D);

  final _searchController = TextEditingController();
  final _scrollController = ScrollController();

  // 본문에서 검색 결과의 실제 화면 위치를 계산하기 위한 Key
  final _textKey = GlobalKey();

  String _query = '';

  // 검색 결과의 시작 및 종료 위치를 저장한다.
  List<RegExpMatch> _matches = [];

  int _currentIndex = 0;

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  // ── 검색 기능 ──

  /// 검색어가 변경될 때마다 일치하는 모든 단어를 찾는다.
  void _search(String value) {
    final query = value.trim();

    setState(() {
      _query = query;
      _currentIndex = 0;

      if (query.isEmpty) {
        _matches = [];
        return;
      }

      // 특수문자도 일반 검색어로 처리한다.
      // 영문 검색 시 대소문자를 구분하지 않는다.
      final pattern = RegExp(RegExp.escape(query), caseSensitive: false);

      _matches = pattern.allMatches(widget.note.content).toList();
    });

    if (_matches.isNotEmpty) {
      _scrollToMatch();
    } else if (_scrollController.hasClients) {
      _scrollController.jumpTo(0);
    }
  }

  /// 다음 검색 결과로 이동한다.
  void _nextMatch() {
    if (_matches.isEmpty) return;

    setState(() {
      _currentIndex = (_currentIndex + 1) % _matches.length;
    });

    _scrollToMatch();
  }

  /// 이전 검색 결과로 이동한다.
  void _previousMatch() {
    if (_matches.isEmpty) return;

    setState(() {
      _currentIndex = (_currentIndex - 1 + _matches.length) % _matches.length;
    });

    _scrollToMatch();
  }

  /// 검색어를 삭제하고 초기 상태로 돌아간다.
  void _clearSearch() {
    _searchController.clear();
    _search('');
  }

  // ── 자동 스크롤 ──

  /// 현재 선택된 검색 결과의 실제 위치를 계산하여 이동한다.
  void _scrollToMatch() {
    // 강조 표시가 화면에 반영된 이후 위치를 계산한다.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scrollController.hasClients || _matches.isEmpty) {
        return;
      }

      final renderObject = _textKey.currentContext?.findRenderObject();

      if (renderObject is! RenderParagraph) return;

      final match = _matches[_currentIndex];

      // 선택한 단어가 위치한 영역을 확인한다.
      final boxes = renderObject.getBoxesForSelection(
        TextSelection(baseOffset: match.start, extentOffset: match.end),
      );

      if (boxes.isEmpty) return;

      final position = _scrollController.position;

      // 검색 결과가 화면 중앙 부근에 표시되도록 이동한다.
      final targetOffset =
          (boxes.first.top + 24 - position.viewportDimension / 2)
              .clamp(position.minScrollExtent, position.maxScrollExtent)
              .toDouble();

      // 동작 줄이기가 활성화된 경우 즉시 이동한다.
      if (reduceMotion(context)) {
        _scrollController.jumpTo(targetOffset);
      } else {
        _scrollController.animateTo(
          targetOffset,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
        );
      }
    });
  }

  // ── 검색어 강조 표시 ──

  /// 일반 텍스트와 검색 결과를 구분하여 TextSpan으로 구성한다.
  TextSpan _buildHighlightedText() {
    final content = widget.note.content;

    const normalStyle = TextStyle(
      fontSize: 17,
      height: 1.8,
      color: Colors.black87,
    );

    if (_matches.isEmpty) {
      return TextSpan(text: content, style: normalStyle);
    }

    final spans = <TextSpan>[];
    int lastEnd = 0;

    for (int i = 0; i < _matches.length; i++) {
      final match = _matches[i];

      // 검색어 앞의 일반 텍스트
      if (match.start > lastEnd) {
        spans.add(TextSpan(text: content.substring(lastEnd, match.start)));
      }

      // 현재 선택된 결과와 나머지 결과의 색상을 구분한다.
      final isCurrent = i == _currentIndex;

      spans.add(
        TextSpan(
          text: content.substring(match.start, match.end),
          style: TextStyle(
            backgroundColor: isCurrent ? activeColor : highlightColor,
            color: Colors.black,
            fontWeight: FontWeight.bold,
          ),
        ),
      );

      lastEnd = match.end;
    }

    // 마지막 검색 결과 이후의 일반 텍스트
    if (lastEnd < content.length) {
      spans.add(TextSpan(text: content.substring(lastEnd)));
    }

    return TextSpan(style: normalStyle, children: spans);
  }

  // ── 화면 구성 ──

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: paper,

      appBar: AppBar(
        backgroundColor: paper,
        elevation: 0,
        title: const Text(
          '메모 내 검색',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
      ),

      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 850),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 메모 제목
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                child: Text(
                  widget.note.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),

              // 검색창
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: TextField(
                  key: const Key('content-search-field'),
                  controller: _searchController,
                  autofocus: true,
                  onChanged: _search,
                  onSubmitted: (_) {
                    if (_matches.isNotEmpty) {
                      _nextMatch();
                    }
                  },
                  textInputAction: TextInputAction.search,
                  decoration: InputDecoration(
                    hintText: '메모에서 단어 찾기',
                    prefixIcon: const Icon(Icons.search),
                    filled: true,
                    fillColor: const Color(0xFFF1F3F4),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(28),
                      borderSide: BorderSide.none,
                    ),
                    suffixIcon: _query.isNotEmpty
                        ? IconButton(
                            tooltip: '검색어 삭제',
                            icon: const Icon(Icons.close),
                            onPressed: _clearSearch,
                          )
                        : null,
                  ),
                ),
              ),

              const SizedBox(height: 8),

              // 검색 결과 개수 및 이전·다음 이동 버튼
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  children: [
                    Expanded(
                      child: Semantics(
                        liveRegion: true,
                        child: _buildResultCounter(),
                      ),
                    ),

                    IconButton(
                      key: const Key('previous-match'),
                      tooltip: '이전 검색 결과',
                      onPressed: _matches.isEmpty ? null : _previousMatch,
                      icon: const Icon(Icons.keyboard_arrow_up, size: 30),
                    ),

                    IconButton(
                      key: const Key('next-match'),
                      tooltip: '다음 검색 결과',
                      onPressed: _matches.isEmpty ? null : _nextMatch,
                      icon: const Icon(Icons.keyboard_arrow_down, size: 30),
                    ),
                  ],
                ),
              ),

              // 검색 결과 색상 안내
              if (_matches.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
                  child: Wrap(
                    spacing: 16,
                    runSpacing: 8,
                    children: [
                      _buildLegend(activeColor, '현재 결과'),
                      _buildLegend(highlightColor, '다른 결과'),
                    ],
                  ),
                ),

              const Divider(height: 1),

              // 검색 결과가 강조된 메모 본문
              Expanded(
                child: Scrollbar(
                  controller: _scrollController,
                  child: SingleChildScrollView(
                    controller: _scrollController,
                    padding: const EdgeInsets.fromLTRB(24, 24, 24, 60),
                    child: SizedBox(
                      width: double.infinity,
                      child: RichText(
                        key: _textKey,
                        textScaler: MediaQuery.textScalerOf(context),
                        text: _buildHighlightedText(),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// 검색 상태에 따라 결과 개수 및 안내 문구를 표시한다.
  Widget _buildResultCounter() {
    if (_query.isEmpty) {
      return const Text(
        '검색어를 입력하세요.',
        style: TextStyle(fontSize: 14, color: Colors.grey),
      );
    }

    if (_matches.isEmpty) {
      return const Text(
        '검색 결과 없음',
        style: TextStyle(
          fontSize: 15,
          color: Colors.red,
          fontWeight: FontWeight.w500,
        ),
      );
    }

    return Text(
      '${_currentIndex + 1}/${_matches.length}',
      key: const Key('match-counter'),
      style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
    );
  }

  /// 강조 색상의 의미를 설명한다.
  Widget _buildLegend(Color color, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 16,
          height: 16,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: const TextStyle(fontSize: 13, color: Colors.black87),
        ),
      ],
    );
  }
}
