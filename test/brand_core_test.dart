import 'package:brand_core/brand_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  versionTests();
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

  test('interstitial rules follow the game policy', () async {
    // Desktop/tests: init only stores the policy and completes at once.
    await AdService.instance.init(policy: const AdPolicy(interstitialMinLevel: 5, interstitialEvery: 3));
    final ads = AdService.instance;
    bool ok({int level = 5, int since = 3, bool removeAds = false, bool first = false}) =>
        ads.shouldShowInterstitial(level: level, levelsSince: since, removeAds: removeAds, firstSession: first);
    expect(ok(), isTrue);
    expect(ok(level: 4), isFalse);
    expect(ok(since: 2), isFalse);
    expect(ok(removeAds: true), isFalse);
    expect(ok(first: true), isFalse);
    await ads.ready;
    expect(ads.supported, isFalse);
  });

  testWidgets('banner slot takes no space where ads cannot run', (tester) async {
    await tester.pumpWidget(wrap(const Column(children: [Text('game'), BannerSlot()])));
    expect(tester.getSize(find.byType(BannerSlot)).height, 0);
    await tester.pumpWidget(wrap(const Column(children: [Text('game'), BannerSlot(removeAds: true)])));
    expect(tester.getSize(find.byType(BannerSlot)).height, 0);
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

void versionTests() {
  test('isVersionOlder compares part by part', () {
    expect(RemoteConfigService.isVersionOlder('1.9.0', '1.10.0'), isTrue);
    expect(RemoteConfigService.isVersionOlder('1.10.0', '1.9.0'), isFalse);
    expect(RemoteConfigService.isVersionOlder('1.0.0', '1.0.0'), isFalse);
  });
}
