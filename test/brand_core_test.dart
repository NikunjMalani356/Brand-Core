import 'package:brand_core/brand_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  versionTests();
  serviceTests();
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

void serviceTests() {

  test('the ads manager counts finished levels and saves the count', () async {
    final store = MemoryStore();
    final manager = AdsManager(store: store, removeAds: () => false, firstSession: () => false);
    expect(manager.levelsSince, 0);
    manager.levelFinished();
    manager.levelFinished();
    expect(manager.levelsSince, 2);
    expect(AdsManager(store: store, removeAds: () => false, firstSession: () => false).levelsSince, 2);
    // Nothing can be shown in a test, so the count stays.
    expect(await manager.beforeNextLevel(10), isFalse);
    expect(manager.levelsSince, 2);
  });

  test('no banner in the first session or after Remove Ads', () {
    var removed = false, first = true;
    final manager = AdsManager(store: MemoryStore(), removeAds: () => removed, firstSession: () => first);
    expect(manager.showBanner, isFalse);
    first = false;
    expect(manager.showBanner, isTrue);
    removed = true;
    expect(manager.showBanner, isFalse);
  });

  group('daily challenge', () {
    test('day keys cross months and years', () {
      expect(Days.key(DateTime(2026, 11, 29)), 20261129);
      expect(Days.previous(20270101), 20261231);
      expect(Days.previous(20280301), 20280229);
      expect(Days.next(20261231), 20270101);
      expect(Days.daysInMonth(2027, 2), 28);
    });

    test('the streak survives until the end of the next day', () {
      final log = DayLog([20261127, 20261128]);
      expect(log.streak(20261129), 2);
      expect(log.add(20261129), isTrue);
      expect(log.add(20261129), isFalse);
      expect(log.streak(20261129), 3);
      expect(log.streak(20261201), 0);
    });

    test('best run, month count, trophy and saving', () {
      final log = DayLog([20261001, 20261002, 20261003, 20261010]);
      expect(log.best, 3);
      expect(log.doneInMonth(2026, 10), 4);
      expect(log.trophy(2026, 10), isFalse);
      for (var day = 20270201; day <= 20270228; day++) {
        log.add(day);
      }
      expect(log.trophy(2027, 2), isTrue);
      expect(DayLog.fromJson(log.toJson()).total, log.total);
      expect(DayLog.fromJson('broken').total, 0);
    });
  });
}
