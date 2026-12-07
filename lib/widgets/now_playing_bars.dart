import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Three bars that bounce while audio plays: the same bars as the logo.
/// This is the app's one recurring piece of motion, so it marks exactly one
/// thing: the track you are hearing. Freezes when paused and when the system
/// asks for reduced motion.
class NowPlayingBars extends StatefulWidget {
  const NowPlayingBars({
    super.key,
    required this.playing,
    this.color = AppColors.lilac,
    this.size = 14,
  });

  final bool playing;
  final Color color;
  final double size;

  @override
  State<NowPlayingBars> createState() => _NowPlayingBarsState();
}

class _NowPlayingBarsState extends State<NowPlayingBars>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(covariant NowPlayingBars oldWidget) {
    super.didUpdateWidget(oldWidget);
    _sync();
  }

  void _sync() {
    final reduce = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (widget.playing && !reduce) {
      if (!_c.isAnimating) _c.repeat();
    } else {
      _c.stop();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: widget.playing ? 'In riproduzione' : 'In pausa',
      // Align keeps the bars square when a parent (e.g. a ListView) forces
      // full width.
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        widthFactor: 1,
        heightFactor: 1,
        child: SizedBox.square(
          dimension: widget.size,
          child: AnimatedBuilder(
            animation: _c,
            builder: (_, __) => CustomPaint(
              painter: _BarsPainter(
                t: _c.value,
                color: widget.color,
                active: widget.playing,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _BarsPainter extends CustomPainter {
  _BarsPainter({required this.t, required this.color, required this.active});
  final double t;
  final Color color;
  final bool active;

  static const _phases = [0.0, 0.55, 0.25];
  static const _rest = [0.45, 0.8, 0.6];

  @override
  void paint(Canvas canvas, Size size) {
    final side = size.shortestSide;
    final barW = side / 5;
    final paint = Paint()
      ..color = color
      ..strokeCap = StrokeCap.round
      ..strokeWidth = barW;
    for (var i = 0; i < 3; i++) {
      final h = active
          ? 0.3 + 0.7 * (0.5 + 0.5 * math.sin((t + _phases[i]) * 2 * math.pi))
          : _rest[i];
      final x = barW / 2 + i * barW * 2;
      final top = side * (1 - h) + barW / 2;
      canvas.drawLine(
        Offset(x, side - barW / 2),
        Offset(x, top.clamp(barW / 2, side - barW / 2)),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _BarsPainter old) =>
      old.t != t || old.active != active || old.color != color;
}
