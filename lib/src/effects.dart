import 'dart:math';

import 'package:flutter/material.dart';

import 'theme.dart';

const effectColors = [C.blue, C.gold, C.green, Color(0xFFEF5B8B), Color(0xFF8E6CF0), Color(0xFFFF9F43)];

/// Fades and slides its child in once, after [delay].
class Entrance extends StatefulWidget {
  const Entrance({super.key, required this.child, this.delay = Duration.zero, this.offset = 24, this.scale = false});
  final Widget child;
  final Duration delay;
  final double offset;
  final bool scale;

  @override
  State<Entrance> createState() => _EntranceState();
}

class _EntranceState extends State<Entrance> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 520));
  late final _t = CurvedAnimation(parent: _c, curve: widget.scale ? Curves.easeOutBack : Curves.easeOutCubic);

  @override
  void initState() {
    super.initState();
    Future.delayed(widget.delay, () {
      if (mounted) _c.forward();
    });
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _t,
    child: widget.child,
    builder: (context, child) {
      final v = _t.value;
      return Opacity(
        opacity: _c.value.clamp(0.0, 1.0),
        child: Transform.translate(
          offset: Offset(0, (1 - v) * widget.offset),
          child: widget.scale ? Transform.scale(scale: 0.6 + 0.4 * v, child: child) : child,
        ),
      );
    },
  );
}

/// One-shot match effect: a glowing line between the two tiles, a burst of
/// particles from each, and a floating "+10" label. Calls [onDone] at the end.
class MatchBurst extends StatefulWidget {
  const MatchBurst({
    super.key,
    required this.a,
    required this.b,
    required this.label,
    required this.onDone,
    this.big = false,
  });
  final Offset a;
  final Offset b;
  final String label;
  final bool big;
  final VoidCallback onDone;

  @override
  State<MatchBurst> createState() => _MatchBurstState();
}

class _MatchBurstState extends State<MatchBurst> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(
    vsync: this,
    duration: Duration(milliseconds: widget.big ? 1100 : 800),
  )..forward().whenComplete(widget.onDone);
  late final _seed = Random().nextInt(1 << 20);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final mid = Offset.lerp(widget.a, widget.b, 0.5)!;
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _c,
        builder: (context, _) {
          final t = _c.value;
          final rise = Curves.easeOutCubic.transform(t);
          return Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned.fill(child: CustomPaint(painter: _BurstPainter(widget.a, widget.b, t, _seed, widget.big))),
              Positioned(
                left: mid.dx - 80,
                top: mid.dy - 30 - rise * 60,
                width: 160,
                child: Opacity(
                  opacity: (t < 0.7 ? 1.0 : (1 - t) / 0.3).clamp(0.0, 1.0),
                  child: Transform.scale(
                    scale: 0.6 + Curves.elasticOut.transform(min(1, t * 2.2)) * 0.5,
                    child: Text(
                      widget.label,
                      textAlign: TextAlign.center,
                      style: T
                          .display(
                            widget.big ? 30 : 24,
                            color: widget.big ? const Color(0xFFE08A00) : C.green,
                            weight: FontWeight.w800,
                          )
                          .copyWith(shadows: const [Shadow(color: Color(0xAAFFFFFF), blurRadius: 6)]),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _BurstPainter extends CustomPainter {
  _BurstPainter(this.a, this.b, this.t, this.seed, this.big);
  final Offset a;
  final Offset b;
  final double t;
  final int seed;
  final bool big;

  @override
  void paint(Canvas canvas, Size size) {
    // Connecting line: draws in, then fades.
    final draw = Curves.easeOut.transform(min(1, t * 3));
    final fade = (1 - t).clamp(0.0, 1.0);
    final end = Offset.lerp(a, b, draw)!;
    canvas.drawLine(
      a,
      end,
      Paint()
        ..color = C.gold.withValues(alpha: 0.35 * fade)
        ..strokeWidth = 14
        ..strokeCap = StrokeCap.round
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
    );
    canvas.drawLine(
      a,
      end,
      Paint()
        ..color = C.gold.withValues(alpha: fade)
        ..strokeWidth = 4
        ..strokeCap = StrokeCap.round,
    );

    // Expanding rings.
    final ring = Curves.easeOut.transform(t);
    for (final c in [a, b]) {
      canvas.drawCircle(
        c,
        10 + ring * 34,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3 * fade
          ..color = C.green.withValues(alpha: 0.7 * fade),
      );
    }

    // Particles.
    final rng = Random(seed);
    final n = big ? 18 : 11;
    for (final c in [a, b]) {
      for (var i = 0; i < n; i++) {
        final ang = rng.nextDouble() * pi * 2;
        final speed = 40 + rng.nextDouble() * (big ? 90 : 55);
        final d = Curves.easeOutCubic.transform(t) * speed;
        final p = c + Offset(cos(ang), sin(ang)) * d + Offset(0, t * t * 30);
        final r = (2 + rng.nextDouble() * 3.5) * (1 - t);
        canvas.drawCircle(p, r, Paint()..color = effectColors[i % effectColors.length].withValues(alpha: fade));
      }
    }
  }

  @override
  bool shouldRepaint(covariant _BurstPainter old) => old.t != t;
}

/// Falling confetti for the win screen. Plays once (about 3 s).
class Confetti extends StatefulWidget {
  const Confetti({super.key});

  @override
  State<Confetti> createState() => _ConfettiState();
}

class _ConfettiState extends State<Confetti> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 3200))..forward();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: AnimatedBuilder(
      animation: _c,
      builder: (context, _) => CustomPaint(size: Size.infinite, painter: _ConfettiPainter(_c.value)),
    ),
  );
}

class _ConfettiPainter extends CustomPainter {
  _ConfettiPainter(this.t);
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    if (t >= 1) return;
    final rng = Random(11);
    for (var i = 0; i < 90; i++) {
      final x0 = rng.nextDouble() * size.width;
      final delay = rng.nextDouble() * 0.35;
      final speed = 0.6 + rng.nextDouble() * 0.6;
      final lt = ((t - delay) / (1 - delay)).clamp(0.0, 1.0);
      if (lt <= 0) continue;
      final y = -30 + lt * speed * (size.height + 80);
      final x = x0 + sin(lt * pi * 4 + i) * 26;
      final spin = lt * pi * 6 * (i.isEven ? 1 : -1);
      final alpha = lt > 0.85 ? (1 - lt) / 0.15 : 1.0;
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(spin);
      final paint = Paint()..color = effectColors[i % effectColors.length].withValues(alpha: alpha);
      if (i % 3 == 0) {
        canvas.drawCircle(Offset.zero, 4, paint);
      } else {
        canvas.drawRect(Rect.fromCenter(center: Offset.zero, width: 10, height: 5 + (i % 4) * 1.5), paint);
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _ConfettiPainter old) => old.t != t;
}

/// Gentle repeating pulse (used on the play button).
class Pulse extends StatefulWidget {
  const Pulse({super.key, required this.child, this.amount = 0.06});
  final Widget child;
  final double amount;

  @override
  State<Pulse> createState() => _PulseState();
}

class _PulseState extends State<Pulse> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1400))..repeat(reverse: true);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ScaleTransition(
    scale: Tween(begin: 1.0, end: 1 + widget.amount).animate(CurvedAnimation(parent: _c, curve: Curves.easeInOut)),
    child: widget.child,
  );
}
