import 'package:flutter/material.dart';

import 'consent.dart';
import 'splash.dart';
import 'theme.dart';
import 'widgets.dart';

/// One on/off switch in the settings dialog.
class SettingToggle {
  const SettingToggle({required this.title, required this.value, required this.onChanged});

  final String title;

  /// Read again after every change, so it can come straight from the game's progress.
  final bool Function() value;
  final void Function(bool value) onChanged;
}

/// The settings dialog every game shares: the game's switches, optional extra
/// rows, How to play, Privacy Policy, Terms and Privacy choices.
///
/// With [inGame] it is the pause dialog (Resume, Restart, Home, How to play) and
/// returns `'restart'` or `'home'` when one of those is chosen.
///
/// [extras] adds rows inside the switch panel (e.g. a game-only option);
/// call the `refresh` it is given after changing a value. [sections] are
/// cards shown under the switch panel (a Remove Ads card, the family games).
Future<String?> showBrandSettings(
  BuildContext context, {
  required List<SettingToggle> toggles,
  required Route<void> Function() howToPlay,
  bool inGame = false,
  Widget Function(BuildContext context, VoidCallback refresh)? extras,
  List<Widget> sections = const [],
}) {
  return showAppDialog<String>(
    context,
    builder: (ctx) => DialogCard(
      title: inGame ? 'Paused' : 'Settings',
      children: [
        StatefulBuilder(
          // Material (not a coloured box) so the switch rows can paint their ink.
          builder: (ctx, setLocal) => Material(
            color: C.tile,
            borderRadius: BorderRadius.circular(16),
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                for (final t in toggles)
                  SwitchListTile(
                    dense: true,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 14),
                    title: Text(t.title, style: T.body(15, weight: FontWeight.w600)),
                    value: t.value(),
                    activeThumbColor: C.white,
                    activeTrackColor: C.blue,
                    onChanged: (v) {
                      t.onChanged(v);
                      setLocal(() {});
                    },
                  ),
                ?extras?.call(ctx, () => setLocal(() {})),
              ],
            ),
          ),
        ),
        for (final w in sections) ...[const SizedBox(height: 14), w],
        const SizedBox(height: 16),
        if (inGame) ...[
          PillButton(label: 'Resume', onTap: () => Navigator.pop(ctx)),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: PillButton(
                  label: 'Restart',
                  primary: false,
                  height: 50,
                  onTap: () => Navigator.pop(ctx, 'restart'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: PillButton(label: 'Home', primary: false, height: 50, onTap: () => Navigator.pop(ctx, 'home')),
              ),
            ],
          ),
          const SizedBox(height: 10),
        ],
        PillButton(
          label: 'How to play',
          primary: !inGame,
          height: inGame ? 50 : 58,
          onTap: () => Navigator.of(ctx).push(howToPlay()),
        ),
        if (!inGame) ...[
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              TextButton(onPressed: () => openLegalPage(LegalPage.privacy), child: const Text('Privacy Policy')),
              TextButton(onPressed: () => openLegalPage(LegalPage.terms), child: const Text('Terms')),
            ],
          ),
          FutureBuilder<bool>(
            future: ConsentService.instance.privacyOptionsRequired(),
            builder: (_, snapshot) => snapshot.data == true
                ? TextButton(onPressed: ConsentService.instance.showPrivacyOptions, child: const Text('Privacy choices'))
                : const SizedBox.shrink(),
          ),
          const SizedBox(height: 10),
          PillButton(label: 'Done', primary: false, height: 50, onTap: () => Navigator.pop(ctx)),
        ],
      ],
    ),
  );
}
