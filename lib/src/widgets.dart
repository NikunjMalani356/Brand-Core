import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'theme.dart';

const softShadow = [BoxShadow(color: Color(0x142B3B55), blurRadius: 24, offset: Offset(0, 8))];

/// Light background with faint, scattered maths symbols.
class AppBackground extends StatelessWidget {
  const AppBackground({super.key, required this.child, this.pattern = true});
  final Widget child;
  final bool pattern;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(painter: pattern ? _PatternPainter() : null, child: child);
  }
}

class _PatternPainter extends CustomPainter {
  static const _symbols = ['+', '=', '÷', '×', '10'];

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = C.bg);
    final rng = Random(7);
    final ring = Paint()
      ..color = C.line.withValues(alpha: 0.45)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    // Only along the edges so content stays clean.
    for (var i = 0; i < 14; i++) {
      final left = i.isEven;
      final x = left ? rng.nextDouble() * 70 : size.width - rng.nextDouble() * 70;
      final y = rng.nextDouble() * size.height;
      final r = 18.0 + rng.nextDouble() * 10;
      canvas.drawCircle(Offset(x, y), r, ring);
      final tp = TextPainter(
        text: TextSpan(
          text: _symbols[i % _symbols.length],
          style: TextStyle(fontSize: r * 0.9, color: C.line.withValues(alpha: 0.7), fontWeight: FontWeight.w500),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(x - tp.width / 2, y - tp.height / 2));
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// White rounded card with a soft shadow.
class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(18),
    this.color = C.surface,
    this.radius = 20,
  });
  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color color;
  final double radius;

  @override
  Widget build(BuildContext context) => Container(
    padding: padding,
    decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(radius), boxShadow: softShadow),
    child: child,
  );
}

/// Full-width pill button. [primary] = blue fill, otherwise white with blue text.
class PillButton extends StatelessWidget {
  const PillButton({
    super.key,
    required this.label,
    required this.onTap,
    this.primary = true,
    this.icon,
    this.height = 58,
    this.enabled = true,
  });

  final String label;
  final VoidCallback? onTap;
  final bool primary;
  final IconData? icon;
  final double height;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final fg = primary ? C.white : C.blue;
    return Opacity(
      opacity: enabled ? 1 : 0.45,
      child: Container(
        height: height,
        decoration: ShapeDecoration(
          color: primary ? C.blue : C.surface,
          shape: const StadiumBorder(),
          shadows: primary
              ? const [BoxShadow(color: Color(0x332F80ED), blurRadius: 18, offset: Offset(0, 8))]
              : softShadow,
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            customBorder: const StadiumBorder(),
            onTap: enabled && onTap != null
                ? () {
                    HapticFeedback.selectionClick();
                    onTap!();
                  }
                : null,
            child: Center(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (icon != null) ...[Icon(icon, color: fg, size: 22), const SizedBox(width: 8)],
                  Flexible(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: T.body(19, weight: FontWeight.w700, color: fg),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Round tool button (undo / hint / tube) with optional corner badge.
class RoundTool extends StatelessWidget {
  const RoundTool({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.badge,
    this.enabled = true,
    this.highlighted = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final String? badge;
  final bool enabled;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      enabled: enabled,
      label: badge == null ? label : '$label, $badge',
      excludeSemantics: true,
      child: Opacity(
        opacity: enabled ? 1 : 0.4,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                Material(
                  color: highlighted ? C.surface : C.tile,
                  shape: const CircleBorder(),
                  elevation: highlighted ? 6 : 0,
                  shadowColor: const Color(0x332B3B55),
                  child: InkWell(
                    customBorder: const CircleBorder(),
                    onTap: enabled
                        ? () {
                            HapticFeedback.selectionClick();
                            onTap();
                          }
                        : null,
                    child: SizedBox(width: 68, height: 68, child: Icon(icon, size: 30, color: C.ink)),
                  ),
                ),
                if (badge != null)
                  Positioned(
                    top: -6,
                    right: -8,
                    child: Container(
                      constraints: const BoxConstraints(minWidth: 26),
                      height: 26,
                      padding: const EdgeInsets.symmetric(horizontal: 7),
                      decoration: BoxDecoration(
                        color: C.blue,
                        borderRadius: BorderRadius.circular(13),
                        border: Border.all(color: C.bg, width: 2),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        badge!,
                        style: T.body(12, weight: FontWeight.w700, color: C.white),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              label,
              style: T.body(13, weight: FontWeight.w600, color: C.muted),
            ),
          ],
        ),
      ),
    );
  }
}

/// Plain icon button in the brand blue (back arrow, settings gear...).
class BlueIconButton extends StatelessWidget {
  const BlueIconButton({super.key, required this.icon, required this.onTap, required this.tooltip, this.size = 30});
  final IconData icon;
  final VoidCallback onTap;
  final String tooltip;
  final double size;

  @override
  Widget build(BuildContext context) =>
      IconButton(onPressed: onTap, tooltip: tooltip, iconSize: size, color: C.blue, icon: Icon(icon));
}

class StarIcon extends StatelessWidget {
  const StarIcon({super.key, required this.filled, this.size = 26});
  final bool filled;
  final double size;

  @override
  Widget build(BuildContext context) => Icon(Icons.star_rounded, size: size, color: filled ? C.gold : C.line);
}

/// Centered card dialog.
Future<R?> showAppDialog<R>(BuildContext context, {required Widget Function(BuildContext) builder}) {
  return showGeneralDialog<R>(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'Close',
    barrierColor: C.ink.withValues(alpha: 0.35),
    transitionDuration: const Duration(milliseconds: 200),
    pageBuilder: (ctx, _, _) => SafeArea(
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Material(type: MaterialType.transparency, child: builder(ctx)),
        ),
      ),
    ),
    transitionBuilder: (_, anim, _, child) => FadeTransition(
      opacity: anim,
      child: ScaleTransition(scale: Tween(begin: 0.94, end: 1.0).animate(anim), child: child),
    ),
  );
}

class DialogCard extends StatelessWidget {
  const DialogCard({super.key, required this.title, required this.children, this.top});
  final String title;
  final List<Widget> children;
  final Widget? top;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 380),
      child: AppCard(
        radius: 28,
        padding: const EdgeInsets.fromLTRB(22, 26, 22, 22),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ?top,
            Text(title, textAlign: TextAlign.center, style: T.title(24)),
            const SizedBox(height: 14),
            ...children,
          ],
        ),
      ),
    );
  }
}
