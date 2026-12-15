import 'package:brand_core/brand_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  setUpAll(() => T.useGoogleFonts = false);

  testWidgets('HomeShell switches tabs and back returns to the first', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: HomeShell(
          tabs: [
            ShellTab(icon: Icons.home_rounded, label: 'Main', builder: (_) => const Text('page-a')),
            ShellTab(icon: Icons.event_available_rounded, label: 'Daily', builder: (_) => const Text('page-b')),
          ],
        ),
      ),
    );
    expect(find.text('page-a').hitTestable(), findsOneWidget);
    await tester.tap(find.text('Daily'));
    await tester.pump();
    expect(find.text('page-b').hitTestable(), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pump();
    expect(find.text('page-a').hitTestable(), findsOneWidget);
  });

  testWidgets('HomeLayout shows the buttons and calls back', (tester) async {
    var played = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: HomeLayout(
          coins: 5,
          topActions: const [],
          picture: (_, w) => SizedBox(width: w, height: 40),
          hero: const Text('hero'),
          primaryLabel: 'Start Playing',
          onPrimary: () => played++,
          secondary: [
            HomeAction(label: 'Relax', icon: Icons.self_improvement_rounded, onTap: () {}),
            HomeAction(label: 'Collection', icon: Icons.collections_bookmark_outlined, onTap: () {}),
          ],
        ),
      ),
    );
    await tester.tap(find.text('Start Playing'));
    expect(played, 1);
    expect(find.text('Relax'), findsOneWidget);
  });

  testWidgets('HomeLayout accepts a leading widget instead of coins', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: HomeLayout(
          leading: const Text('streak 3'),
          pictureAspect: 7 / 4.6,
          pictureMaxWidth: 280,
          topActions: const [],
          picture: (_, w) => SizedBox(width: w, height: 40),
          hero: const Text('hero'),
          primaryLabel: 'Start Playing',
          onPrimary: () {},
          secondary: [
            HomeAction(label: 'A', icon: Icons.tune_rounded, onTap: () {}),
            HomeAction(label: 'B', icon: Icons.tune_rounded, onTap: () {}),
          ],
        ),
      ),
    );
    expect(find.text('streak 3'), findsOneWidget);
  });
}
