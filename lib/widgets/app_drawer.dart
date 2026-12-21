// 서랍 메뉴 — 주요 화면 이동 및 데모 설정
// Provider를 통해 메모 상태와 앱 설정을 공유한다.

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../screens/note_form_screen.dart';
import '../screens/note_search_screen.dart';
import '../viewmodels/note_view_model.dart';
import '../viewmodels/settings_view_model.dart';
import 'motion.dart';

class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key, this.onSearch});

  final VoidCallback? onSearch;

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<NoteViewModel>();
    final settings = context.watch<SettingsViewModel>();
    final nav = Navigator.of(context);

    return Drawer(
      backgroundColor: const Color(0xFFFFFEF7),

      child: ListView(
        padding: EdgeInsets.zero,

        children: [
          // 앱 이름 및 메모 통계
          DrawerHeader(
            decoration: const BoxDecoration(color: Color(0xFFFFD54F)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                const Icon(
                  Icons.lightbulb_outline,
                  size: 40,
                  color: Colors.black87,
                ),

                const SizedBox(height: 12),

                const Text(
                  'Google Keep v2',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),

                const SizedBox(height: 6),

                Text(
                  '전체 메모 ${vm.notes.length}개 · '
                  '중요 메모 ${vm.favoriteCount}개',
                  style: const TextStyle(fontSize: 14, color: Colors.black87),
                ),
              ],
            ),
          ),

          // ── 주요 기능 ──
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Text(
              '메모 관리',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: Colors.grey,
              ),
            ),
          ),

          // 메모 목록
          ListTile(
            leading: const Icon(Icons.lightbulb_outline),
            title: const Text('메모 목록'),
            onTap: () {
              nav.pop();
            },
          ),

          // 메모 작성
          ListTile(
            leading: const Icon(Icons.edit_note),
            title: const Text('메모 작성'),
            onTap: () {
              final route = motionRoute(context, const NoteFormScreen());

              nav.pop();
              nav.push(route);
            },
          ),

          // 검색 및 필터
          ListTile(
            leading: const Icon(Icons.search),
            title: const Text('메모 검색 및 필터'),
            onTap: () {
              if (onSearch != null) {
                nav.pop();
                onSearch!();
              } else {
                final route = motionRoute(context, const NoteSearchScreen());

                nav.pop();
                nav.push(route);
              }
            },
          ),

          // 상세 화면 및 내부 검색 이동 방법 안내
          const ListTile(
            leading: Icon(Icons.description_outlined),
            title: Text('메모 상세 및 수정'),
            subtitle: Text('목록에서 메모를 선택하세요.'),
            enabled: false,
          ),

          const ListTile(
            leading: Icon(Icons.find_in_page_outlined),
            title: Text('메모 내부 검색'),
            subtitle: Text('상세 화면에서 검색 버튼을 누르세요.'),
            enabled: false,
          ),

          const Divider(),

          // ── FutureBuilder 4상태 시연 ──
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Text(
              '데모 상태',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ),

          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              '목록 화면의 로딩, 오류, 빈 목록 및 정상 상태를 확인합니다.',
              style: TextStyle(fontSize: 13, color: Colors.grey),
            ),
          ),

          const SizedBox(height: 12),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final state in DemoState.values)
                  ChoiceChip(
                    label: Text(state.label),
                    selected: vm.demoState == state,
                    selectedColor: const Color(0xFFFFD54F),
                    onSelected: (_) {
                      vm.setDemoState(state);
                      nav.pop();
                    },
                  ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          const Divider(),

          // ── 앱 설정 ──
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Text(
              '앱 설정',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ),

          // 다크패턴 비교 기능
          SwitchListTile(
            secondary: const Icon(Icons.visibility_outlined),
            title: const Text('다크패턴 예시 보기'),
            subtitle: const Text('메모 작성 화면에서 다크패턴과 정직한 디자인을 비교합니다.'),
            value: settings.showDarkPattern,
            onChanged: settings.setShowDarkPattern,
          ),

          // 접근성 기능
          SwitchListTile(
            secondary: const Icon(Icons.accessibility_new),
            title: const Text('움직임 줄이기'),
            subtitle: const Text('화면 전환 애니메이션을 줄입니다.'),
            value: settings.forceReduceMotion,
            onChanged: settings.setForceReduceMotion,
          ),

          const Divider(),

          const Padding(
            padding: EdgeInsets.all(20),
            child: Text(
              'Google Keep v2\n응용모바일프로그래밍 기말 프로젝트',
              style: TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ),
        ],
      ),
    );
  }
}
