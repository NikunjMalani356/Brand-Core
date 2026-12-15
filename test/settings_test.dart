import 'package:brand_core/brand_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  setUpAll(() => T.useGoogleFonts = false);

  testWidgets('settings dialog flips a switch; pause returns restart', (tester) async {
    tester.view.physicalSize = const Size(390 * 3, 960 * 3);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    var haptics = true;
    String? result;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () async => result = await showBrandSettings(
              context,
              inGame: true,
              toggles: [SettingToggle(title: 'Vibration', value: () => haptics, onChanged: (v) => haptics = v)],
              howToPlay: () => MaterialPageRoute(builder: (_) => const SizedBox()),
            ),
            child: const Text('open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(find.text('Paused'), findsOneWidget);
    await tester.tap(find.text('Vibration'));
    await tester.pump();
    expect(haptics, isFalse);
    await tester.tap(find.text('Restart'));
    await tester.pumpAndSettle();
    expect(result, 'restart');
  });
}
