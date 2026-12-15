import 'dart:math';

import 'package:flutter/material.dart';

import 'theme.dart';
import 'widgets.dart';

/// Month medals: bronze at 7 solved days, silver at 15, gold for every day.
class _Medal {
  const _Medal(this.color, this.at);
  final Color color;

  /// Solved days needed; null means "every day of the month".
  final int? at;

  int target(int daysInMonth) => at ?? daysInMonth;
}

const _medals = [_Medal(Color(0xFFD08A4E), 7), _Medal(Color(0xFF9AA8BC), 15), _Medal(C.gold, null)];

const monthNames = [
  'January',
  'February',
  'March',
  'April',
  'May',
  'June',
  'July',
  'August',
  'September',
  'October',
  'November',
  'December',
];

/// "December 15".
String prettyDate(DateTime d) => '${monthNames[d.month - 1]} ${d.day}';

/// Month calendar of daily puzzles. Today and past days are playable.
class DailyChallengesPage extends StatefulWidget {
  const DailyChallengesPage({
    super.key,
    this.coins,
    required this.streak,
    required this.firstDay,
    required this.isSolved,
    required this.onPlay,
    required this.onResult,
    this.resultLabel = 'Result',
    this.resultIcon = Icons.emoji_events_rounded,
    this.footer,
  });

  /// Coin chip in the header; leave null for a game without coins.
  final int? coins;

  /// Button text for a solved day: "$resultLabel · December 15".
  final String resultLabel;
  final IconData resultIcon;

  /// Extra content under the Play button (e.g. a second puzzle button).
  final Widget? footer;

  /// Days in a row solved, shown with a flame when above zero.
  final int streak;

  /// First day that has a puzzle; earlier days are locked.
  final DateTime firstDay;

  /// True when the puzzle of this day is solved (a date with no time).
  final bool Function(DateTime day) isSolved;

  /// Opens the puzzle of an unsolved, playable day.
  final void Function(BuildContext context, DateTime day) onPlay;

  /// Opens the result of a solved day.
  final void Function(BuildContext context, DateTime day) onResult;

  @override
  State<DailyChallengesPage> createState() => _DailyChallengesPageState();
}

class _DailyChallengesPageState extends State<DailyChallengesPage> {
  late DateTime _month;
  late DateTime _selected;

  static DateTime _dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

  @override
  void initState() {
    super.initState();
    final today = _dateOnly(DateTime.now());
    _month = DateTime(today.year, today.month);
    _selected = today;
  }

  bool _playable(DateTime d) => !d.isAfter(_dateOnly(DateTime.now())) && !d.isBefore(widget.firstDay);

  void _shiftMonth(int delta) {
    setState(() {
      _month = DateTime(_month.year, _month.month + delta);
      // Today in the current month, otherwise the month's last day.
      final today = _dateOnly(DateTime.now());
      final sameMonth = today.year == _month.year && today.month == _month.month;
      _selected = sameMonth ? today : DateTime(_month.year, _month.month + 1, 0);
    });
  }

  @override
  Widget build(BuildContext context) {
    final today = _dateOnly(DateTime.now());
    final daysInMonth = DateTime(_month.year, _month.month + 1, 0).day;
    final solvedCount = [
      for (var d = 1; d <= daysInMonth; d++)
        if (widget.isSolved(DateTime(_month.year, _month.month, d))) d,
    ].length;
    final canGoBack = DateTime(_month.year, _month.month).isAfter(DateTime(widget.firstDay.year, widget.firstDay.month));
    final canGoForward = DateTime(_month.year, _month.month).isBefore(DateTime(today.year, today.month));
    final selectedSolved = widget.isSolved(_selected);

    return AppBackground(
      child: SafeArea(
        bottom: false,
        child: LayoutBuilder(
          builder: (context, box) => Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(child: Text('Daily Challenge', style: T.title(26))),
                    if (widget.streak > 0) ...[
                      const Icon(Icons.local_fire_department_rounded, color: Color(0xFFF2762E), size: 24),
                      const SizedBox(width: 2),
                      Text('${widget.streak}', style: T.body(17, weight: FontWeight.w700)),
                      const SizedBox(width: 12),
                    ],
                    if (widget.coins != null) CoinChip(coins: widget.coins!),
                  ],
                ),
                // The trophy takes whatever room is left (shrinks on short screens).
                Expanded(
                  child: Row(
                    children: [
                      _arrow(Icons.chevron_left_rounded, 'Previous month', canGoBack ? () => _shiftMonth(-1) : null),
                      Expanded(
                        // Medium size: capped in height, centred in the free space.
                        child: Center(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxHeight: 170),
                            child: _MonthTrophy(
                              label: '${monthNames[_month.month - 1]} ${_month.year}',
                              progress: solvedCount / daysInMonth,
                            ),
                          ),
                        ),
                      ),
                      _arrow(Icons.chevron_right_rounded, 'Next month', canGoForward ? () => _shiftMonth(1) : null),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                _MedalTrack(solved: solvedCount, daysInMonth: daysInMonth),
                const SizedBox(height: 8),
                // Fixed height (header + 6 compact rows) so every month looks alike.
                SizedBox(height: 24 + 6 * 32.0, child: _grid(today, daysInMonth)),
                const SizedBox(height: 10),
                PillButton(
                  icon: _playable(_selected)
                      ? (selectedSolved ? widget.resultIcon : Icons.play_arrow_rounded)
                      : Icons.lock_clock_rounded,
                  label: !_playable(_selected)
                      ? 'Opens ${prettyDate(_selected)}'
                      : (selectedSolved ? '${widget.resultLabel} · ${prettyDate(_selected)}' : 'Play ${prettyDate(_selected)}'),
                  enabled: _playable(_selected),
                  onTap: () {
                    if (selectedSolved) {
                      widget.onResult(context, _selected);
                    } else {
                      widget.onPlay(context, _selected);
                    }
                  },
                ),
                if (widget.footer != null) ...[const SizedBox(height: 10), widget.footer!],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _arrow(IconData icon, String tooltip, VoidCallback? onTap) =>
      IconButton(onPressed: onTap, icon: Icon(icon, size: 34), color: C.blue, disabledColor: C.line, tooltip: tooltip);

  /// Calendar that sizes its cells to the space it is given (no scrolling).
  Widget _grid(DateTime today, int daysInMonth) {
    const names = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    final leading = DateTime(_month.year, _month.month, 1).weekday - 1;
    final rows = ((leading + daysInMonth) / 7).ceil();
    return LayoutBuilder(
      builder: (context, box) {
        const headerH = 24.0;
        // Always sized for 6 rows, so tiles and numbers look identical in
        // every month (5-week and 6-week months alike).
        final rowH = (box.maxHeight - headerH) / 6;
        return Column(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            SizedBox(
              height: headerH,
              child: Row(
                children: [
                  for (final n in names)
                    Expanded(
                      child: Center(
                        child: Text(
                          n,
                          style: T.body(13, weight: FontWeight.w600, color: C.muted),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            for (var r = 0; r < rows; r++)
              SizedBox(
                height: rowH,
                child: Row(
                  children: [
                    for (var c = 0; c < 7; c++)
                      Expanded(child: _cell(today, r * 7 + c - leading + 1, daysInMonth, rowH)),
                  ],
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _cell(DateTime today, int day, int daysInMonth, double rowH) {
    if (day < 1 || day > daysInMonth) return const SizedBox.shrink();
    final date = DateTime(_month.year, _month.month, day);
    final playable = _playable(date);
    final solved = widget.isSolved(date);
    final selected = date == _selected;
    final isToday = date == today;

    // Rounded tiles: solved days are tinted with a star, today has a blue
    // ring, the selected day is solid blue, future days are faint.
    Color? fill;
    var text = playable ? C.ink : C.faint;
    if (solved) {
      fill = C.blueSoft;
      text = C.blueDark;
    }
    if (selected) {
      fill = C.blue;
      text = C.white;
    }
    final size = rowH - 4;

    return Semantics(
      button: playable,
      selected: selected,
      label: '${prettyDate(date)}${solved ? ', solved' : ''}${isToday ? ', today' : ''}',
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => setState(() => _selected = date),
        child: Center(
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            width: size,
            height: size,
            decoration: BoxDecoration(
              color: fill,
              borderRadius: BorderRadius.circular(size * 0.32),
              border: isToday && !selected ? Border.all(color: C.blue, width: 2) : null,
              boxShadow: selected
                  ? const [BoxShadow(color: Color(0x402F80ED), blurRadius: 10, offset: Offset(0, 4))]
                  : null,
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                Text(
                  '$day',
                  style: T.body(
                    17,
                    weight: isToday || selected || solved ? FontWeight.w700 : FontWeight.w600,
                    color: text,
                  ),
                ),
                if (solved)
                  Positioned(
                    top: 1,
                    right: 1,
                    child: Icon(Icons.star_rounded, size: size * 0.32, color: selected ? C.white : C.gold),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Our own month trophy: a tilted playing card that fills with blue, like a
/// glass, as days are solved (gold when the month is complete), standing on
/// a ribbon with the month name.
class _MonthTrophy extends StatelessWidget {
  const _MonthTrophy({required this.label, required this.progress});
  final String label;
  final double progress;

  @override
  Widget build(BuildContext context) {
    final done = progress >= 1;
    return Semantics(
      label: '$label, ${(progress * 100).round()} percent solved',
      excludeSemantics: true,
      child: LayoutBuilder(
        builder: (context, box) {
          const ribbonH = 40.0;
          final cardH = max(60.0, box.maxHeight - ribbonH * 0.55);
          final cardW = cardH * 0.72;
          // Fill the given box; otherwise the Stack shrinks to the ribbon.
          return SizedBox.fromSize(
            size: box.biggest,
            child: Stack(
              alignment: Alignment.bottomCenter,
              children: [
                Positioned(
                  top: 0,
                  child: TweenAnimationBuilder<double>(
                    tween: Tween(end: progress),
                    duration: const Duration(milliseconds: 600),
                    curve: Curves.easeOutCubic,
                    builder: (context, v, _) => Transform.rotate(
                      angle: -0.06,
                      child: CustomPaint(size: Size(cardW, cardH), painter: _FillCardPainter(v, done)),
                    ),
                  ),
                ),
                Container(
                  height: ribbonH,
                  width: min(box.maxWidth, 230),
                  padding: const EdgeInsets.symmetric(horizontal: 22),
                  decoration: ShapeDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: done
                          ? const [Color(0xFFFFD25E), Color(0xFFE9A514)]
                          : const [Color(0xFF4A93F0), C.blueDark],
                    ),
                    shape: const StadiumBorder(),
                    shadows: const [BoxShadow(color: Color(0x332B3B55), blurRadius: 12, offset: Offset(0, 6))],
                  ),
                  alignment: Alignment.center,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      label,
                      style: T.body(19, weight: FontWeight.w700, color: C.white),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _FillCardPainter extends CustomPainter {
  _FillCardPainter(this.progress, this.done);
  final double progress;
  final bool done;

  @override
  void paint(Canvas canvas, Size size) {
    final card = RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(size.width * 0.14));
    canvas.drawRRect(
      card.shift(const Offset(0, 6)),
      Paint()
        ..color = const Color(0x262B3B55)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10),
    );
    canvas.drawRRect(card, Paint()..color = C.surface);

    // Liquid fill with a gentle wave on top.
    final accent = done ? C.gold : C.blue;
    final level = size.height * (1 - progress.clamp(0.0, 1.0));
    if (progress > 0) {
      canvas.save();
      canvas.clipRRect(card);
      final wave = Path()..moveTo(0, level);
      for (var x = 0.0; x <= size.width; x += 4) {
        wave.lineTo(x, level + sin(x / size.width * 2 * pi) * (progress < 1 ? 4 : 0));
      }
      wave
        ..lineTo(size.width, size.height)
        ..lineTo(0, size.height)
        ..close();
      canvas.drawPath(
        wave,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [accent.withValues(alpha: 0.55), accent],
          ).createShader(Offset.zero & size),
      );
      canvas.restore();
    }

    // Inner frame, like a playing card.
    final inset = size.width * 0.08;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(inset, inset, size.width - inset * 2, size.height - inset * 2),
        Radius.circular(size.width * 0.09),
      ),
      Paint()
        ..color = C.line
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );
    canvas.drawRRect(
      card,
      Paint()
        ..color = C.line
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1,
    );

    // Big star in the middle; it turns white once the fill reaches it.
    final star = Icons.star_rounded;
    final tp = TextPainter(
      text: TextSpan(
        text: String.fromCharCode(star.codePoint),
        style: TextStyle(
          fontFamily: star.fontFamily,
          package: star.fontPackage,
          fontSize: size.width * 0.62,
          color: progress >= 0.5 ? C.white : C.blueSoft,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, Offset((size.width - tp.width) / 2, (size.height - tp.height) / 2 - size.height * 0.06));
  }

  @override
  bool shouldRepaint(covariant _FillCardPainter old) => old.progress != progress || old.done != done;
}

/// Progress track with three medals for solved days this month.
class _MedalTrack extends StatelessWidget {
  const _MedalTrack({required this.solved, required this.daysInMonth});
  final int solved;
  final int daysInMonth;

  @override
  Widget build(BuildContext context) {
    final fraction = (solved / daysInMonth).clamp(0.0, 1.0);
    return Semantics(
      label: '$solved of $daysInMonth days solved',
      excludeSemantics: true,
      child: SizedBox(
        height: 54,
        child: LayoutBuilder(
          builder: (context, box) {
            const medal = 34.0;
            final trackW = box.maxWidth - medal;
            return Stack(
              children: [
                Positioned(
                  left: medal / 2,
                  right: medal / 2,
                  top: medal / 2 - 5,
                  child: Container(
                    height: 10,
                    decoration: BoxDecoration(color: C.line, borderRadius: BorderRadius.circular(5)),
                    alignment: Alignment.centerLeft,
                    child: FractionallySizedBox(
                      widthFactor: fraction,
                      child: Container(
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(colors: [Color(0xFF6FB0FF), C.blue]),
                          borderRadius: BorderRadius.circular(5),
                        ),
                      ),
                    ),
                  ),
                ),
                for (final m in _medals)
                  Positioned(
                    left: trackW * (m.target(daysInMonth) / daysInMonth).clamp(0.0, 1.0),
                    top: 0,
                    child: _badge(m, solved >= m.target(daysInMonth), medal, daysInMonth),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _badge(_Medal m, bool earned, double size, int daysInMonth) {
    return Column(
      children: [
        Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: earned ? m.color : C.surface,
            border: Border.all(color: earned ? C.surface : m.color.withValues(alpha: 0.6), width: 2.5),
            boxShadow: softShadow,
          ),
          child: Icon(
            earned ? Icons.workspace_premium_rounded : Icons.lock_rounded,
            size: size * 0.55,
            color: earned ? C.white : m.color,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          '${m.target(daysInMonth)}',
          style: T.body(11, weight: FontWeight.w700, color: earned ? C.ink : C.muted),
        ),
      ],
    );
  }
}
