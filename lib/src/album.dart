import 'package:flutter/material.dart';

import 'theme.dart';
import 'widgets.dart';

/// Picture Reveal album: finished pictures plus the one in progress, newest
/// first. Every game shows the same page; it passes its own pictures.
///
/// ```dart
/// PictureAlbumPage(
///   picturesCompleted: p.picturesCompleted,
///   piecesInCurrent: p.piecesInCurrent,
///   piecesPerPicture: piecesPerPicture,
///   pictureName: pictureName,
///   pictureBuilder: (context, index, revealed) => PictureView(index: index, revealed: revealed),
/// )
/// ```
class PictureAlbumPage extends StatelessWidget {
  const PictureAlbumPage({
    super.key,
    required this.picturesCompleted,
    required this.piecesInCurrent,
    required this.piecesPerPicture,
    required this.pictureName,
    required this.pictureBuilder,
  });

  final int picturesCompleted;
  final int piecesInCurrent;
  final int piecesPerPicture;
  final String Function(int index) pictureName;
  final Widget Function(BuildContext context, int index, int revealed) pictureBuilder;

  @override
  Widget build(BuildContext context) {
    final count = picturesCompleted + 1;
    return Scaffold(
      body: AppBackground(
        pattern: false,
        child: SafeArea(
          child: Column(
            children: [
              Row(
                children: [
                  BlueIconButton(
                    icon: Icons.arrow_back_ios_new_rounded,
                    tooltip: 'Back',
                    size: 24,
                    onTap: () => Navigator.of(context).pop(),
                  ),
                  Expanded(
                    child: Center(child: Text('Picture Reveal', style: T.body(22, weight: FontWeight.w600))),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(right: 20),
                    child: Text('$picturesCompleted done', style: T.body(14, weight: FontWeight.w700, color: C.muted)),
                  ),
                ],
              ),
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                  itemCount: count,
                  separatorBuilder: (_, _) => const SizedBox(height: 16),
                  itemBuilder: (context, i) {
                    final index = count - 1 - i; // newest first
                    final done = index < picturesCompleted;
                    final revealed = done ? piecesPerPicture : piecesInCurrent;
                    return AppCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(child: Text(pictureName(index), style: T.title(19))),
                              if (done)
                                const Icon(Icons.check_circle_rounded, color: C.green)
                              else
                                Text(
                                  '$revealed/$piecesPerPicture',
                                  style: T.body(14, weight: FontWeight.w700, color: C.blue),
                                ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          pictureBuilder(context, index, revealed),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
