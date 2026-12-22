// 화면 4 — 메모 검색 및 필터 화면
// Provider를 통해 목록 화면과 검색 및 필터 조건을 공유한다.

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/note.dart';
import '../viewmodels/note_view_model.dart';
import '../widgets/motion.dart';
import 'note_detail_screen.dart';

class NoteSearchScreen extends StatefulWidget {
  const NoteSearchScreen({super.key});

  @override
  State<NoteSearchScreen> createState() => _NoteSearchScreenState();
}

class _NoteSearchScreenState extends State<NoteSearchScreen> {
  static const yellow = Color(0xFFFFD54F);
  static const paper = Color(0xFFFFFEF7);

  late final TextEditingController _searchController;

  @override
  void initState() {
    super.initState();

    // 기존 목록 화면에서 입력한 검색어를 유지한다.
    _searchController = TextEditingController(
      text: context.read<NoteViewModel>().searchQuery,
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  /// 검색 및 필터 조건을 초기화한다.
  void _resetFilters() {
    _searchController.clear();
    context.read<NoteViewModel>().resetFilters();
    FocusScope.of(context).unfocus();
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<NoteViewModel>();
    final results = vm.filteredNotes;

    return Scaffold(
      backgroundColor: paper,

      appBar: AppBar(
        backgroundColor: paper,
        title: const Text(
          '메모 검색 및 필터',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: FilledButton.icon(
              key: const Key('btn-reset-filters'),
              onPressed: _resetFilters,
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFFFFECB3),
                foregroundColor: const Color(0xFF493600),
                minimumSize: const Size(100, 48),
                padding: const EdgeInsets.symmetric(horizontal: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                textStyle: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              icon: const Icon(Icons.restart_alt, size: 22),
              label: const Text('초기화'),
            ),
          ),
        ],
      ),

      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 850),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 100),
            children: [
              // 검색창
              TextField(
                key: const Key('search-field'),
                controller: _searchController,
                onChanged: vm.setSearchQuery,
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  hintText: '제목 또는 메모 내용 검색',
                  prefixIcon: const Icon(Icons.search),
                  filled: true,
                  fillColor: const Color(0xFFF1F3F4),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(28),
                    borderSide: BorderSide.none,
                  ),
                  suffixIcon: vm.searchQuery.isNotEmpty
                      ? IconButton(
                          tooltip: '검색어 삭제',
                          icon: const Icon(Icons.close),
                          onPressed: () {
                            _searchController.clear();
                            vm.setSearchQuery('');
                          },
                        )
                      : null,
                ),
              ),

              const SizedBox(height: 28),

              // 카테고리 필터
              const Text(
                '카테고리',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),

              const SizedBox(height: 12),

              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final category in ['전체', ...noteCategories])
                    ChoiceChip(
                      label: Text(category),
                      selected: vm.selectedCategory == category,
                      selectedColor: yellow,
                      backgroundColor: Colors.white,
                      showCheckmark: true,
                      onSelected: (_) {
                        vm.setCategory(category);
                      },
                    ),
                ],
              ),

              const SizedBox(height: 24),

              // 중요 메모 필터
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFE0E0E0)),
                ),
                child: SwitchListTile(
                  secondary: const Icon(Icons.star, color: Color(0xFFF9A825)),
                  title: const Text('중요 메모만 보기'),
                  subtitle: Text('중요 메모 ${vm.favoriteCount}개'),
                  value: vm.favoritesOnly,
                  onChanged: vm.setFavoritesOnly,
                ),
              ),

              const SizedBox(height: 28),

              // 정렬 기준
              const Text(
                '정렬 기준',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),

              const SizedBox(height: 12),

              DropdownButtonFormField<NoteSort>(
                key: const Key('sort-dropdown'),
                initialValue: vm.sort,
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.sort),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                items: [
                  for (final sort in NoteSort.values)
                    DropdownMenuItem(value: sort, child: Text(sort.label)),
                ],
                onChanged: (value) {
                  if (value != null) {
                    vm.setSort(value);
                  }
                },
              ),

              const SizedBox(height: 28),

              const Divider(),

              const SizedBox(height: 16),

              // 검색 결과 개수
              Row(
                children: [
                  const Text(
                    '검색 결과',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(width: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: yellow,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      '${results.length}개',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 16),

              // 검색 결과가 없는 경우
              if (results.isEmpty)
                Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 40),
                    child: Column(
                      children: [
                        const Icon(
                          Icons.search_off,
                          size: 64,
                          color: Colors.grey,
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          '조건에 맞는 메모가 없습니다.',
                          style: TextStyle(fontSize: 16),
                        ),
                        const SizedBox(height: 8),
                        TextButton(
                          onPressed: _resetFilters,
                          child: const Text('필터 초기화'),
                        ),
                      ],
                    ),
                  ),
                ),

              // 검색 결과 목록
              for (final note in results) ...[
                _buildResultCard(context, note),
                const SizedBox(height: 12),
              ],
            ],
          ),
        ),
      ),

      // 현재 선택한 필터를 유지한 채 목록 화면으로 복귀한다.
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
          child: FilledButton.icon(
            key: const Key('apply-filter'),
            onPressed: () {
              Navigator.of(context).pop();
            },
            style: FilledButton.styleFrom(
              backgroundColor: yellow,
              foregroundColor: Colors.black87,
              minimumSize: const Size.fromHeight(54),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
              ),
            ),
            icon: const Icon(Icons.check),
            label: Text(
              '메모 ${results.length}개 보기',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ),
        ),
      ),
    );
  }

  /// 검색 결과 카드
  Widget _buildResultCard(BuildContext context, Note note) {
    return Material(
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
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
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      note.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),

                  if (note.isFavorite)
                    const Icon(Icons.star, color: Color(0xFFF9A825)),
                ],
              ),

              const SizedBox(height: 8),

              Text(
                note.content,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: Colors.grey.shade700, height: 1.5),
              ),

              const SizedBox(height: 12),

              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF3C4),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  note.category,
                  style: const TextStyle(fontSize: 12),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
