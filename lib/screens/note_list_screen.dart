// 화면 1 — 메모 목록 화면
// FutureBuilder를 활용하여 로딩, 오류, 빈 목록, 데이터 상태를 표시한다.
// Provider를 활용하여 여러 화면의 메모 데이터를 공유한다.

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../config.dart';
import '../models/note.dart';
import '../viewmodels/note_view_model.dart';
import '../widgets/app_drawer.dart';
import '../widgets/motion.dart';
import '../widgets/state_views.dart';
import 'note_detail_screen.dart';
import 'note_form_screen.dart';
import 'note_search_screen.dart';

class NoteListScreen extends StatefulWidget {
  const NoteListScreen({super.key});

  @override
  State<NoteListScreen> createState() => _NoteListScreenState();
}

class _NoteListScreenState extends State<NoteListScreen> {
  // 화면 내부에서만 사용하는 보기 방식 상태
  bool _isGrid = true;

  late final TextEditingController _searchController;

  static const yellow = Color(0xFFFFD54F);
  static const paper = Color(0xFFFFFEF7);

  @override
  void initState() {
    super.initState();

    _searchController = TextEditingController(
      text: context.read<NoteViewModel>().searchQuery,
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  /// 검색 및 필터 화면으로 이동한다.
  Future<void> _openSearch() async {
    await Navigator.of(
      context,
    ).push(motionRoute(context, const NoteSearchScreen()));

    if (!mounted) return;

    _searchController.text = context.read<NoteViewModel>().searchQuery;
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<NoteViewModel>();

    return Scaffold(
      backgroundColor: paper,
      drawer: const AppDrawer(),

      // 상단 앱 바
      appBar: AppBar(
        backgroundColor: paper,
        elevation: 0,
        title: Text(
          demoMode ? 'Google Keep v2 · 데모' : 'Google Keep v2',
          style: const TextStyle(fontSize: 21, fontWeight: FontWeight.bold),
        ),
        actions: [
          // 중요 메모만 보기
          IconButton(
            tooltip: '중요 메모 ${vm.favoriteCount}개',
            icon: Badge(
              label: Text('${vm.favoriteCount}'),
              isLabelVisible: vm.favoriteCount > 0,
              child: Icon(
                vm.favoritesOnly ? Icons.star : Icons.star_border,
                color: vm.favoritesOnly
                    ? Colors.amber.shade800
                    : Colors.black87,
              ),
            ),
            onPressed: () {
              vm.setFavoritesOnly(!vm.favoritesOnly);
            },
          ),

          // 목록 및 그리드 보기 전환
          IconButton(
            tooltip: _isGrid ? '목록 보기' : '그리드 보기',
            icon: Icon(
              _isGrid ? Icons.view_agenda_outlined : Icons.grid_view_outlined,
            ),
            onPressed: () {
              setState(() {
                _isGrid = !_isGrid;
              });
            },
          ),

          // 서버 데이터 새로고침
          IconButton(
            tooltip: '새로고침',
            icon: const Icon(Icons.refresh),
            onPressed: vm.load,
          ),
        ],
      ),

      body: Column(
        children: [
          // 검색창
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: TextField(
              controller: _searchController,
              onChanged: vm.setSearchQuery,
              decoration: InputDecoration(
                hintText: '메모 검색',
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: const Color(0xFFF1F3F4),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(28),
                  borderSide: BorderSide.none,
                ),
                suffixIcon: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (vm.searchQuery.isNotEmpty)
                      IconButton(
                        tooltip: '검색어 삭제',
                        icon: const Icon(Icons.close),
                        onPressed: () {
                          _searchController.clear();
                          vm.setSearchQuery('');
                        },
                      ),
                    IconButton(
                      tooltip: '검색 및 필터',
                      icon: const Icon(Icons.tune),
                      onPressed: _openSearch,
                    ),
                  ],
                ),
              ),
            ),
          ),

          // 현재 적용된 필터 및 정렬 상태
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    '${vm.selectedCategory} · ${vm.sort.label}'
                    '${vm.favoritesOnly ? ' · 중요 메모' : ''}',
                    style: TextStyle(fontSize: 13, color: Colors.grey.shade700),
                  ),
                ),
                TextButton.icon(
                  onPressed: _openSearch,
                  icon: const Icon(Icons.sort, size: 18),
                  label: const Text('정렬 및 필터'),
                ),
              ],
            ),
          ),

          // FutureBuilder를 활용한 4가지 화면 상태
          Expanded(
            child: FutureBuilder<List<Note>>(
              future: vm.notesFuture,
              builder: (context, snapshot) {
                // ① 로딩 상태
                if (snapshot.connectionState != ConnectionState.done) {
                  return const LoadingView();
                }

                // ② 오류 상태
                if (snapshot.hasError) {
                  return ErrorView(
                    message:
                        '메모를 불러오지 못했습니다.\n'
                        '${snapshot.error}',
                    onRetry: vm.load,
                  );
                }

                // ③ 저장된 메모가 없는 상태
                if (vm.notes.isEmpty) {
                  return const Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.lightbulb_outline,
                          size: 72,
                          color: Colors.grey,
                        ),
                        SizedBox(height: 16),
                        Text(
                          '저장된 메모가 없습니다.',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 8),
                        Text('아래 버튼을 눌러 메모를 작성하세요.'),
                      ],
                    ),
                  );
                }

                final notes = vm.filteredNotes;

                // 검색 및 필터 결과가 없는 상태
                if (notes.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.search_off,
                          size: 64,
                          color: Colors.grey,
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          '검색 결과가 없습니다.',
                          style: TextStyle(fontSize: 18),
                        ),
                        const SizedBox(height: 12),
                        TextButton(
                          onPressed: () {
                            _searchController.clear();
                            vm.resetFilters();
                          },
                          child: const Text('검색 및 필터 초기화'),
                        ),
                      ],
                    ),
                  );
                }

                // ④ 정상 데이터 상태
                return RefreshIndicator(
                  onRefresh: () async {
                    vm.load();

                    try {
                      await vm.notesFuture;
                    } catch (_) {
                      // 오류는 FutureBuilder에서 표시한다.
                    }
                  },
                  child: _isGrid ? _buildGrid(notes) : _buildList(notes),
                );
              },
            ),
          ),
        ],
      ),

      // 새로운 메모 작성 버튼
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: yellow,
        foregroundColor: Colors.black87,
        onPressed: () {
          Navigator.of(
            context,
          ).push(motionRoute(context, const NoteFormScreen()));
        },
        icon: const Icon(Icons.add),
        label: const Text(
          '메모 작성',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  /// 화면 너비에 맞게 열의 개수를 조절하는 그리드 보기
  Widget _buildGrid(List<Note> notes) {
    return GridView.builder(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 340,
        mainAxisExtent: 245,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      itemCount: notes.length,
      itemBuilder: (context, index) {
        return NoteCard(note: notes[index], isGrid: true);
      },
    );
  }

  /// 메모를 한 줄씩 표시하는 목록 보기
  Widget _buildList(List<Note> notes) {
    return ListView.separated(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
      itemCount: notes.length,
      separatorBuilder: (context, index) {
        return const SizedBox(height: 12);
      },
      itemBuilder: (context, index) {
        return NoteCard(note: notes[index], isGrid: false);
      },
    );
  }
}

/// StatelessWidget: 전달받은 메모 데이터를 카드 형태로 표시한다.
class NoteCard extends StatelessWidget {
  const NoteCard({super.key, required this.note, required this.isGrid});

  final Note note;
  final bool isGrid;

  /// 카테고리에 따라 메모 카드의 배경색을 구분한다.
  Color _categoryColor(String category) {
    switch (category) {
      case '학습':
        return const Color(0xFFFFF8D6);
      case '업무':
        return const Color(0xFFE3F2FD);
      case '일상':
        return const Color(0xFFE8F5E9);
      case '건강':
        return const Color(0xFFFCE4EC);
      case '개인':
        return const Color(0xFFF3E5F5);
      default:
        return Colors.white;
    }
  }

  /// 날짜 표시 형식 변환
  String _formatDate(DateTime date) {
    return '${date.year}. '
        '${date.month.toString().padLeft(2, '0')}. '
        '${date.day.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<NoteViewModel>();

    final favorite = vm.isFavorite(note.id);

    return Material(
      color: _categoryColor(note.category),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: Color(0xFFE0E0E0)),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () {
          Navigator.of(
            context,
          ).push(motionRoute(context, NoteDetailScreen(note: note)));
        },
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  // Hero: 선택한 메모 제목과 상세 화면의 연결 관계를 보여 준다.
                  Expanded(
                    child: HeroMode(
                      enabled: !MediaQuery.disableAnimationsOf(context),
                      child: Hero(
                        tag: 'note-title-${note.id}',
                        child: Material(
                          type: MaterialType.transparency,
                          child: Text(
                            note.title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                              color: Colors.black87,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),

                  // 중요 메모 상태를 서버와 공유 상태에 반영한다.
                  IconButton(
                    tooltip: favorite ? '중요 메모 해제' : '중요 메모 설정',
                    icon: Icon(favorite ? Icons.star : Icons.star_border),
                    color: favorite ? Colors.amber.shade800 : Colors.black54,
                    onPressed: vm.isSaving
                        ? null
                        : () async {
                            try {
                              await vm.toggleFavorite(note.id);
                            } catch (_) {
                              if (!context.mounted) return;

                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('중요 메모 상태를 변경하지 못했습니다.'),
                                ),
                              );
                            }
                          },
                  ),
                ],
              ),

              const SizedBox(height: 8),

              // 메모 본문 미리보기
              if (isGrid)
                Expanded(
                  child: Text(
                    note.content,
                    maxLines: 5,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 14,
                      height: 1.4,
                      color: Colors.black87,
                    ),
                  ),
                )
              else
                Text(
                  note.content,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 14,
                    height: 1.4,
                    color: Colors.black87,
                  ),
                ),

              const SizedBox(height: 12),

              // 카테고리 표시
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: const Color(0x99FFFFFF),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  note.category,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),

              const SizedBox(height: 8),

              // 마지막 수정 날짜
              Text(
                _formatDate(note.updatedAt),
                style: TextStyle(fontSize: 11, color: Colors.grey.shade700),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
