import 'package:flutter/material.dart';

import 'theme.dart';

/// One game in the brand family.
class FamilyGame {
  const FamilyGame({
    required this.id,
    required this.name,
    required this.badge,
    required this.tagline,
    this.androidPackage,
    this.iosAppId,
  });

  /// Stable key, used to hide the current game from its own list.
  final String id;
  final String name;

  /// Short glyph shown in the icon square, e.g. "12" or "3+4".
  final String badge;
  final String tagline;

  /// Store ids; null until the game is published.
  final String? androidPackage;
  final String? iosAppId;
}

/// Every game in the family. Add a game here once and it shows up in the
/// "More math games" card of all the others.
const familyGames = [
  FamilyGame(
    id: 'math_solitaire',
    name: 'Math Solitaire',
    badge: '12',
    tagline: 'Build sets that show one number four ways',
  ),
  FamilyGame(id: 'math_sort_tube', name: 'Math Sort Tube', badge: '÷', tagline: 'Sort the tubes by their answers'),
  FamilyGame(
    id: 'number_match',
    name: 'Number Match',
    badge: '3+7',
    tagline: 'Pair numbers that match or make 10',
    androidPackage: 'com.predmeinfotech.numbermatch',
  ),
  FamilyGame(
    id: 'cross_math',
    name: 'Cross Math',
    badge: '+?',
    tagline: 'Crossword sums with one logical answer',
    androidPackage: 'com.predmeinfotech.crossmath',
  ),
];

/// "More math games from us" list for the settings screen.
///
/// [currentGameId] is left out of the list. [onOpen] is called when a game is
/// tapped (open its store page there); without it the rows are not tappable.
class FamilyGamesCard extends StatelessWidget {
  const FamilyGamesCard({super.key, required this.currentGameId, this.onOpen});
  final String currentGameId;
  final void Function(FamilyGame game)? onOpen;

  @override
  Widget build(BuildContext context) {
    final games = familyGames.where((g) => g.id != currentGameId).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('MORE MATH GAMES FROM US', style: T.label(12)),
        const SizedBox(height: 6),
        for (final g in games)
          InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: onOpen == null ? null : () => onOpen!(g),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(color: C.blueSoft, borderRadius: BorderRadius.circular(12)),
                    alignment: Alignment.center,
                    child: FittedBox(
                      child: Padding(
                        padding: const EdgeInsets.all(4),
                        child: Text(
                          g.badge,
                          style: T.display(18, color: C.blueDark, weight: FontWeight.w700),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(g.name, style: T.body(15, weight: FontWeight.w700)),
                        Text(g.tagline, style: T.body(13, color: C.muted)),
                      ],
                    ),
                  ),
                  if (onOpen != null) const Icon(Icons.chevron_right_rounded, color: C.faint),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
