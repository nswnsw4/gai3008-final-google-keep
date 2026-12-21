// 화면 2 — 메모 상세 화면
// Provider를 활용하여 목록 화면과 동일한 메모 상태를 공유한다.

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/note.dart';
import '../viewmodels/note_view_model.dart';
import '../widgets/motion.dart';
import 'note_form_screen.dart';
import 'note_content_search_screen.dart';

class NoteDetailScreen extends StatelessWidget {
  const NoteDetailScreen({super.key, required this.note});

  final Note note;

  static const paper = Color(0xFFFFFEF7);

  /// 날짜 및 시간을 읽기 쉬운 형식으로 변환한다.
  String _formatDate(DateTime date) {
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    final hour = date.hour.toString().padLeft(2, '0');
    final minute = date.minute.toString().padLeft(2, '0');

    return '${date.year}.$month.$day $hour:$minute';
  }

  /// 메모 수정 화면으로 이동한다.
  Future<void> _edit(BuildContext context, Note currentNote) async {
    final saved = await Navigator.of(
      context,
    ).push<Note>(motionRoute(context, NoteFormScreen(initial: currentNote)));

    if (saved != null && context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('메모가 수정되었습니다.')));
    }
  }

  /// 메모 내부 검색 화면으로 이동한다.
  void _search(BuildContext context, Note currentNote) {
    Navigator.of(
      context,
    ).push(motionRoute(context, NoteContentSearchScreen(note: currentNote)));
  }

  /// 삭제 전 사용자에게 확인을 요청하여 실수로 인한 삭제를 방지한다.
  Future<void> _delete(
    BuildContext context,
    NoteViewModel vm,
    Note currentNote,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('메모 삭제'),
          content: const Text(
            '이 메모를 삭제하시겠습니까?\n'
            '삭제된 메모는 복구할 수 없습니다.',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('취소'),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: const Text('삭제', style: TextStyle(color: Colors.red)),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !context.mounted) return;

    try {
      await vm.deleteNote(currentNote.id);

      if (!context.mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('메모가 삭제되었습니다.')));

      Navigator.of(context).pop();
    } catch (_) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('메모를 삭제하지 못했습니다. 다시 시도해 주세요.')),
      );
    }
  }

  /// 중요 메모 상태를 변경하고 서버에 저장한다.
  Future<void> _toggleFavorite(
    BuildContext context,
    NoteViewModel vm,
    Note currentNote,
  ) async {
    try {
      await vm.toggleFavorite(currentNote.id);

      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            currentNote.isFavorite ? '중요 메모에서 해제되었습니다.' : '중요 메모에 추가되었습니다.',
          ),
          duration: const Duration(seconds: 1),
        ),
      );
    } catch (_) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('중요 메모 상태를 변경하지 못했습니다.')));
    }
  }

  @override
  Widget build(BuildContext context) {
    // Provider에서 최신 메모 데이터를 가져온다.
    final vm = context.watch<NoteViewModel>();
    final currentNote = vm.findById(note.id) ?? note;

    return Scaffold(
      backgroundColor: paper,

      appBar: AppBar(
        backgroundColor: paper,
        elevation: 0,
        actions: [
          // 메모 내부 검색
          IconButton(
            tooltip: '메모 내 검색',
            icon: const Icon(Icons.search),
            onPressed: () => _search(context, currentNote),
          ),

          // 중요 메모 설정
          IconButton(
            tooltip: currentNote.isFavorite ? '중요 메모 해제' : '중요 메모 설정',
            icon: Icon(currentNote.isFavorite ? Icons.star : Icons.star_border),
            color: currentNote.isFavorite
                ? Colors.amber.shade800
                : Colors.black87,
            onPressed: vm.isSaving
                ? null
                : () => _toggleFavorite(context, vm, currentNote),
          ),

          // 메모 수정
          IconButton(
            tooltip: '메모 수정',
            icon: const Icon(Icons.edit_outlined),
            onPressed: vm.isSaving ? null : () => _edit(context, currentNote),
          ),

          // 메모 삭제
          IconButton(
            tooltip: '메모 삭제',
            icon: const Icon(Icons.delete_outline),
            onPressed: vm.isSaving
                ? null
                : () => _delete(context, vm, currentNote),
          ),

          const SizedBox(width: 8),
        ],
      ),

      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 850),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(24, 12, 24, 40),
            children: [
              // Hero 애니메이션:
              // 목록에서 선택한 메모 제목이 상세 화면으로 이어져
              // 사용자가 현재 보고 있는 메모의 맥락을 유지하도록 한다.
              HeroMode(
                enabled: !MediaQuery.disableAnimationsOf(context),
                child: Hero(
                  tag: 'note-title-${currentNote.id}',
                  child: Material(
                    type: MaterialType.transparency,
                    child: Text(
                      currentNote.title,
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        height: 1.4,
                        color: Colors.black87,
                      ),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // 카테고리 및 중요 메모 표시
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  Chip(
                    avatar: const Icon(Icons.label_outline, size: 18),
                    label: Text(currentNote.category),
                    backgroundColor: const Color(0xFFFFF3C4),
                    side: BorderSide.none,
                  ),

                  if (currentNote.isFavorite)
                    const Chip(
                      avatar: Icon(
                        Icons.star,
                        size: 18,
                        color: Color(0xFFF9A825),
                      ),
                      label: Text('중요 메모'),
                      backgroundColor: Color(0xFFFFF3C4),
                      side: BorderSide.none,
                    ),
                ],
              ),

              const SizedBox(height: 16),

              // 작성 및 수정 날짜
              Text(
                '작성일  ${_formatDate(currentNote.createdAt)}',
                style: TextStyle(fontSize: 13, color: Colors.grey.shade700),
              ),

              const SizedBox(height: 4),

              Text(
                '수정일  ${_formatDate(currentNote.updatedAt)}',
                style: TextStyle(fontSize: 13, color: Colors.grey.shade700),
              ),

              const SizedBox(height: 20),

              const Divider(),

              const SizedBox(height: 20),

              // 메모 본문 — 사용자가 텍스트를 선택하고 복사할 수 있다.
              SelectableText(
                currentNote.content.isEmpty
                    ? '(메모 내용 없음)'
                    : currentNote.content,
                style: const TextStyle(
                  fontSize: 17,
                  height: 1.8,
                  color: Colors.black87,
                ),
              ),

              const SizedBox(height: 32),

              // 내부 검색 기능을 쉽게 발견할 수 있도록 버튼을 제공한다.
              OutlinedButton.icon(
                onPressed: () => _search(context, currentNote),
                icon: const Icon(Icons.search),
                label: const Text('이 메모에서 검색'),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
              ),

              const SizedBox(height: 24),

              const Divider(),

              const SizedBox(height: 20),

              // 외부 API를 사용하지 않는 모의 AI 추천 기능
              NoteAiSuggestionCard(note: currentNote),

              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }
}

/// 모의 AI 카테고리 추천 카드
/// 실제 AI API를 호출하지 않고 키워드 기반 규칙을 사용한다.
class NoteAiSuggestionCard extends StatelessWidget {
  const NoteAiSuggestionCard({super.key, required this.note});

  final Note note;

  /// 제목과 본문에 포함된 키워드를 분석하여 카테고리를 추천한다.
  String _recommendCategory() {
    final text = '${note.title} ${note.content}'.toLowerCase();

    final keywords = <String, List<String>>{
      '학습': ['시험', '과제', '수업', '공부', '강의', '기말', '중간고사', '복습'],
      '업무': ['회의', '마케팅', '고객', '업무', '보고서', '이메일', '캠페인'],
      '건강': ['운동', '헬스', '식단', '유산소', '스트레칭', '건강'],
      '일상': ['장보기', '마트', '청소', '우유', '식료품', '쇼핑'],
      '개인': ['여행', '독서', '취미', '방학', '일기', '휴가'],
    };

    String recommended = '기타';
    int highestScore = 0;

    for (final entry in keywords.entries) {
      final score = entry.value.where((word) => text.contains(word)).length;

      if (score > highestScore) {
        highestScore = score;
        recommended = entry.key;
      }
    }

    return recommended;
  }

  @override
  Widget build(BuildContext context) {
    final recommendation = _recommendCategory();

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFFF0EDFF),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.auto_awesome, color: Color(0xFF6750A4)),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'AI 추천 예시 (모의 기능)',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF6750A4),
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          Text(
            '추천 카테고리: $recommendation',
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),

          const SizedBox(height: 8),

          const Text(
            '메모의 제목과 본문에 포함된 키워드를 바탕으로 '
            '카테고리를 추천합니다.',
            style: TextStyle(fontSize: 14, height: 1.5, color: Colors.black87),
          ),

          const SizedBox(height: 8),

          const Text(
            '실제 AI 모델을 호출하지 않는 키워드 기반 시뮬레이션입니다.',
            style: TextStyle(fontSize: 12, color: Colors.black54),
          ),
        ],
      ),
    );
  }
}
