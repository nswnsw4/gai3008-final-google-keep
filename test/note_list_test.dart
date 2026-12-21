// 메모 목록 화면 및 Provider 상태 관리 테스트

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:final_starter/main.dart';
import 'package:final_starter/viewmodels/note_view_model.dart';

import 'fakes.dart';

void main() {
  testWidgets('서버 데이터가 목록 화면에 표시된다', (tester) async {
    final repo = FakeNoteRepository(seed: [sampleNote]);

    await tester.pumpWidget(AppRoot(repository: repo));

    await tester.pumpAndSettle();

    expect(find.text('기말 프로젝트'), findsOneWidget);
    expect(find.text('학습'), findsOneWidget);
  });

  testWidgets('빈 메모 목록 안내 메시지 표시', (tester) async {
    final repo = FakeNoteRepository();

    await tester.pumpWidget(AppRoot(repository: repo));

    await tester.pumpAndSettle();

    expect(find.text('저장된 메모가 없습니다.'), findsOneWidget);
  });

  testWidgets('서버 오류 및 다시 시도 버튼 표시', (tester) async {
    final repo = FakeNoteRepository(fail: true);

    await tester.pumpWidget(AppRoot(repository: repo));

    await tester.pumpAndSettle();

    expect(find.text('다시 시도'), findsOneWidget);

    // 서버 정상화 후 재시도
    repo.fail = false;

    await tester.tap(find.text('다시 시도'));
    await tester.pumpAndSettle();

    expect(find.text('저장된 메모가 없습니다.'), findsOneWidget);
  });

  testWidgets('로딩 상태 표시', (tester) async {
    final repo = FakeNoteRepository(seed: [sampleNote]);

    await tester.pumpWidget(
      AppRoot(repository: repo, demoState: DemoState.slow),
    );

    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();

    expect(find.text('기말 프로젝트'), findsOneWidget);
  });

  testWidgets('검색어에 따라 메모 목록이 변경된다', (tester) async {
    final repo = FakeNoteRepository(seed: [sampleNote]);

    await tester.pumpWidget(AppRoot(repository: repo));

    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), '존재하지 않는 검색어');

    await tester.pumpAndSettle();

    expect(find.text('검색 결과가 없습니다.'), findsOneWidget);

    await tester.enterText(find.byType(TextField), '프로젝트');

    await tester.pumpAndSettle();

    expect(find.text('기말 프로젝트'), findsOneWidget);
  });

  testWidgets('중요 메모 상태 변경 및 저장', (tester) async {
    final repo = FakeNoteRepository(seed: [sampleNote]);

    await tester.pumpWidget(AppRoot(repository: repo));

    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('중요 메모 설정'));
    await tester.pumpAndSettle();

    expect(repo.notes.first.isFavorite, isTrue);
    expect(find.byTooltip('중요 메모 해제'), findsOneWidget);
  });

  testWidgets('메모 내부 검색 결과 개수와 이동 기능', (tester) async {
    final repo = FakeNoteRepository(seed: [sampleNote]);

    await tester.pumpWidget(AppRoot(repository: repo));

    await tester.pumpAndSettle();

    await tester.tap(find.text('기말 프로젝트'));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('메모 내 검색'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('content-search-field')),
      '프로젝트',
    );

    await tester.pumpAndSettle();

    expect(find.text('1/2'), findsOneWidget);

    await tester.tap(find.byKey(const Key('next-match')));
    await tester.pumpAndSettle();

    expect(find.text('2/2'), findsOneWidget);

    await tester.tap(find.byKey(const Key('previous-match')));
    await tester.pumpAndSettle();

    expect(find.text('1/2'), findsOneWidget);
  });
}
