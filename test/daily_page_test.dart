import 'package:brand_core/brand_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  setUpAll(() => T.useGoogleFonts = false);

  testWidgets('DailyChallengesPage plays an unsolved day', (tester) async {
    tester.view.physicalSize = const Size(390 * 3, 960 * 3);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final today = DateTime.now();
    final day = DateTime(today.year, today.month, today.day);
    DateTime? played, opened;
    await tester.pumpWidget(
      MaterialApp(
        home: StatefulBuilder(
          builder: (context, _) => DailyChallengesPage(
            coins: 10,
            streak: 2,
            firstDay: DateTime(2020),
            isSolved: (d) => false,
            onPlay: (_, d) => played = d,
            onResult: (_, d) => opened = d,
          ),
        ),
      ),
    );
    expect(find.text('Daily Challenge'), findsOneWidget);
    await tester.tap(find.text('Play ${prettyDate(day)}'));
    expect(played, day);
    expect(opened, isNull);
  });

  testWidgets('DailyChallengesPage works without coins and shows a footer', (tester) async {
    tester.view.physicalSize = const Size(390 * 3, 960 * 3);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        home: DailyChallengesPage(
          streak: 0,
          firstDay: DateTime(2020),
          isSolved: (_) => true,
          resultLabel: 'Play again',
          onPlay: (_, _) {},
          onResult: (_, _) {},
          footer: const Text('weekly'),
        ),
      ),
    );
    expect(find.byType(CoinChip), findsNothing);
    expect(find.text('weekly'), findsOneWidget);
    expect(find.textContaining('Play again'), findsOneWidget);
  });

  test('prettyDate', () => expect(prettyDate(DateTime(2026, 12, 15)), 'December 15'));
}
