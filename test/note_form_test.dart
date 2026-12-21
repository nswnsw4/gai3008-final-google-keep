// 메모 작성 화면 및 입력 검증 위젯 테스트

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:final_starter/main.dart';

import 'fakes.dart';

void main() {
  testWidgets('메모 작성 화면 이동 확인', (tester) async {
    final repo = FakeNoteRepository();

    await tester.pumpWidget(AppRoot(repository: repo));

    await tester.pumpAndSettle();

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('field-title')), findsOneWidget);
    expect(find.byKey(const Key('field-content')), findsOneWidget);
    expect(find.byKey(const Key('field-category')), findsOneWidget);
  });

  testWidgets('빈 입력 시 유효성 검사 메시지 표시', (tester) async {
    final repo = FakeNoteRepository();

    await tester.pumpWidget(AppRoot(repository: repo));

    await tester.pumpAndSettle();

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();

    // 상단 저장 버튼을 눌러 입력 검증 실행
    await tester.tap(find.byIcon(Icons.check));
    await tester.pumpAndSettle();

    expect(find.text('메모 제목을 입력하세요.'), findsOneWidget);
    expect(find.text('카테고리를 선택하세요.'), findsOneWidget);

    expect(repo.notes, isEmpty);
  });

  testWidgets('올바른 메모 입력 후 저장 확인', (tester) async {
    final repo = FakeNoteRepository();

    await tester.pumpWidget(AppRoot(repository: repo));

    await tester.pumpAndSettle();

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const Key('field-title')), '새로운 메모');

    await tester.tap(find.byKey(const Key('field-category')));

    await tester.pumpAndSettle();

    await tester.tap(find.text('학습').last);
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('field-content')),
      '자동화 테스트 내용',
    );

    await tester.tap(find.byIcon(Icons.check));
    await tester.pumpAndSettle();

    expect(repo.notes.length, 1);
    expect(repo.notes.first.title, '새로운 메모');
    expect(repo.notes.first.content, '자동화 테스트 내용');
    expect(find.text('새로운 메모'), findsOneWidget);
  });
}
