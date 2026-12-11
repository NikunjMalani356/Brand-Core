import 'dart:convert';

import 'package:brand_core/brand_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

// 1 x 1 transparent PNG.
final _icon = MemoryImage(
  base64Decode('iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNkYPhfDwAChwGA60e6kgAAAABJRU5ErkJggg=='),
);

Future<void> _wait(WidgetTester tester, int ms) async {
  for (var t = 0; t < ms; t += 50) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}

void main() {
  setUpAll(() => T.useGoogleFonts = false);

  Widget app({required bool needsConsent, required Future<void> Function() onAccept, required VoidCallback onDone}) =>
      MaterialApp(
        home: BrandSplash(icon: _icon, needsConsent: needsConsent, onAccept: onAccept, onDone: onDone),
      );

  testWidgets('first launch: text splash, then icon with the consent dialog', (tester) async {
    var accepted = 0, done = 0;
    await tester.pumpWidget(
      app(needsConsent: true, onAccept: () async => accepted++, onDone: () => done++),
    );
    await _wait(tester, 1000);
    expect(find.text('Vayro Games'), findsOneWidget);
    expect(find.text('Continue'), findsNothing);

    await _wait(tester, 3500);
    expect(find.text('Vayro Games'), findsNothing);
    expect(find.text('Welcome'), findsOneWidget);
    expect(done, 0, reason: 'waits for Continue');

    await tester.tap(find.text('Continue'));
    await _wait(tester, 1500);
    expect(accepted, 1);
    expect(done, 1);
  });

  testWidgets('later launches: no dialog, finishes on its own', (tester) async {
    var done = 0;
    await tester.pumpWidget(
      app(needsConsent: false, onAccept: () async => fail('no dialog'), onDone: () => done++),
    );
    await _wait(tester, 6000);
    expect(find.text('Continue'), findsNothing);
    expect(done, 1);
  });
}
