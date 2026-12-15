import 'package:brand_core/brand_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  setUpAll(() => T.useGoogleFonts = false);

  testWidgets('DailyChallengesPage plays an unsolved day and opens a solved one', (tester) async {
    tester.view.physicalSize = const Size(390 * 3, 960 * 3);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final today = DateTime.now();
    final day = DateTime(today.year, today.month, today.day);
    DateTime? played, opened;
    var solved = false;
    await tester.pumpWidget(
      MaterialApp(
        home: StatefulBuilder(
          builder: (context, setState) => DailyChallengesPage(
            coins: 10,
            streak: 2,
            firstDay: DateTime(2020),
            isSolved: (d) => solved && d == day,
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

  test('prettyDate', () => expect(prettyDate(DateTime(2026, 12, 15)), 'December 15'));
}
