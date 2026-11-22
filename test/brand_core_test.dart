import 'package:brand_core/brand_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  setUpAll(() => T.useGoogleFonts = false);

  Widget wrap(Widget child) => MaterialApp(
    theme: buildTheme(),
    home: Scaffold(body: child),
  );

  testWidgets('PillButton calls onTap', (tester) async {
    var taps = 0;
    await tester.pumpWidget(wrap(PillButton(label: 'Play', onTap: () => taps++)));
    await tester.tap(find.text('Play'));
    expect(taps, 1);
  });

  testWidgets('family card hides the current game', (tester) async {
    await tester.pumpWidget(wrap(const FamilyGamesCard(currentGameId: 'number_match')));
    expect(find.text('Math Solitaire'), findsOneWidget);
    expect(find.text('Math Sort Tube'), findsOneWidget);
    expect(find.text('Number Match'), findsNothing);
    expect(find.text('Cross Math'), findsOneWidget);
  });

  test('family game ids are unique', () {
    final ids = familyGames.map((g) => g.id).toSet();
    expect(ids.length, familyGames.length);
  });

  testWidgets('effects run to completion', (tester) async {
    var done = false;
    await tester.pumpWidget(
      wrap(
        Stack(
          children: [
            const Entrance(child: Text('hi')),
            const Positioned.fill(child: Confetti()),
            Positioned.fill(
              child: MatchBurst(
                a: const Offset(10, 10),
                b: const Offset(60, 10),
                label: '+10',
                onDone: () => done = true,
              ),
            ),
          ],
        ),
      ),
    );
    await tester.pump(const Duration(seconds: 4));
    expect(done, isTrue);
    expect(find.text('hi'), findsOneWidget);
  });
}
