// Google Keep v2 — 애플리케이션 시작점
//
// 화면 구성
// 1. NoteListScreen          — 메모 목록 및 FutureBuilder 4상태
// 2. NoteDetailScreen        — 메모 상세 및 중요 메모 상태 공유
// 3. NoteFormScreen          — 메모 작성 및 수정, 입력 검증
// 4. NoteSearchScreen        — 검색, 필터 및 정렬
// 5. NoteContentSearchScreen — 메모 내부 검색 및 강조 표시

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'config.dart';
import 'data/memory_note_repository.dart';
import 'data/note_repository.dart';
import 'screens/note_list_screen.dart';
import 'viewmodels/note_view_model.dart';
import 'viewmodels/settings_view_model.dart';

void main() {
  // 일반 실행에서는 json-server를 사용한다.
  // 데모 모드에서는 서버 없이 메모리 데이터를 사용한다.
  final NoteRepository repository = demoMode
      ? MemoryNoteRepository()
      : HttpNoteRepository();

  runApp(AppRoot(repository: repository));
}

/// Provider를 앱 최상단에 배치하여 모든 화면에서 상태를 공유한다.
class AppRoot extends StatelessWidget {
  const AppRoot({super.key, required this.repository, this.demoState});

  final NoteRepository repository;
  final DemoState? demoState;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        // 메모 목록, 검색, 필터, 정렬 및 중요 메모 상태 관리
        ChangeNotifierProvider(
          create: (_) => NoteViewModel(repository, demoState: demoState),
        ),

        // 다크패턴 예시 및 접근성 설정 관리
        ChangeNotifierProvider(create: (_) => SettingsViewModel()),
      ],
      child: const GoogleKeepApp(),
    );
  }
}

/// Google Keep v2의 전체 디자인 및 시작 화면 설정
class GoogleKeepApp extends StatelessWidget {
  const GoogleKeepApp({super.key});

  @override
  Widget build(BuildContext context) {
    const yellow = Color(0xFFFFD54F);
    const paper = Color(0xFFFFFEF7);

    return MaterialApp(
      title: 'Google Keep v2',
      debugShowCheckedModeBanner: false,

      theme: ThemeData(
        useMaterial3: true,

        // 기존 중간고사 앱의 노란색 디자인을 유지한다.
        colorScheme: ColorScheme.fromSeed(
          seedColor: yellow,
          brightness: Brightness.light,
        ),

        scaffoldBackgroundColor: paper,

        appBarTheme: const AppBarTheme(
          backgroundColor: paper,
          foregroundColor: Colors.black87,
          elevation: 0,
          surfaceTintColor: Colors.transparent,
        ),

        floatingActionButtonTheme: const FloatingActionButtonThemeData(
          backgroundColor: yellow,
          foregroundColor: Colors.black87,
        ),

        inputDecorationTheme: InputDecorationTheme(
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
        ),

        snackBarTheme: const SnackBarThemeData(
          behavior: SnackBarBehavior.floating,
        ),
      ),

      // 앱 실행 시 메모 목록 화면을 표시한다.
      // 다른 화면은 Navigator.push와 motionRoute를 통해 이동한다.
      home: const NoteListScreen(),
    );
  }
}
