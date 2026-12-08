import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';
import 'package:flutter/services.dart';

import '../theme/app_colors.dart';
import '../theme/app_motion.dart';

/// Press feedback for buttons and cards.
///
/// - **Anticipation:** shrinks as soon as the finger lands, before the
///   action happens, so the tap is acknowledged instantly (Doherty).
/// - **Follow-through:** on release a spring carries it slightly past its
///   size and lets it settle.
/// - **Interruptible:** the spring starts from the current scale, so rapid
///   taps never jump.
///
/// It only listens to raw pointer events, so the child's own gestures
/// (InkWell, buttons) keep working. Moving the finger past the touch slop
/// (the start of a scroll) releases the press.
class Pressable extends StatefulWidget {
  const Pressable({
    super.key,
    required this.child,
    this.pressedScale = 0.96,
    this.haptic = false,
    this.enabled = true,
  });

  final Widget child;

  /// Scale while pressed. Smaller targets can afford a deeper press.
  final double pressedScale;

  /// Light haptic tick on press. Use it for primary controls only.
  final bool haptic;
  final bool enabled;

  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable>
    with SingleTickerProviderStateMixin {
  late final AnimationController _scale = AnimationController.unbounded(
    vsync: this,
    value: 1,
  );
  Offset? _down;

  void _press(PointerDownEvent e) {
    if (!widget.enabled) return;
    _down = e.position;
    if (widget.haptic) HapticFeedback.lightImpact();
    _scale.animateTo(
      widget.pressedScale,
      duration: const Duration(milliseconds: 90),
      curve: Curves.easeOut,
    );
  }

  void _move(PointerMoveEvent e) {
    final d = _down;
    if (d != null && (e.position - d).distance > kTouchSlop) _release();
  }

  void _release([PointerEvent? _]) {
    if (_down == null) return;
    _down = null;
    _scale.animateWith(
      SpringSimulation(AppMotion.spring, _scale.value, 1, _scale.velocity),
    );
  }

  @override
  void dispose() {
    _scale.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (AppMotion.reduced(context)) return widget.child;
    return Listener(
      onPointerDown: _press,
      onPointerMove: _move,
      onPointerUp: _release,
      onPointerCancel: _release,
      child: ScaleTransition(scale: _scale, child: widget.child),
    );
  }
}

/// Fades and lifts its child into place after a delay that grows with
/// [index] (staggering), so a list reads top to bottom instead of popping
/// in as one block. Only the first [AppMotion.staggerMax] items wait.
///
/// Set [animate] to false once the list has entered: items built later by
/// scrolling must appear at once.
class StaggeredEntrance extends StatefulWidget {
  const StaggeredEntrance({
    super.key,
    required this.index,
    required this.child,
    this.animate = true,
    this.offset = 14,
    this.duration = AppMotion.standard,
    this.interval = AppMotion.stagger,
  });

  final int index;
  final Widget child;
  final bool animate;

  /// How far below its place the child starts, in logical pixels.
  final double offset;
  final Duration duration;
  final Duration interval;

  @override
  State<StaggeredEntrance> createState() => _StaggeredEntranceState();
}

class _StaggeredEntranceState extends State<StaggeredEntrance>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: widget.duration,
  );
  late final Animation<double> _t = CurvedAnimation(
    parent: _c,
    curve: AppMotion.enter,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_c.isAnimating || _c.isCompleted) return;
    final i = math.min(widget.index, AppMotion.staggerMax);
    if (!widget.animate ||
        widget.index > AppMotion.staggerMax ||
        AppMotion.reduced(context)) {
      _c.value = 1;
      return;
    }
    Future.delayed(widget.interval * i, () {
      if (mounted) _c.forward();
    });
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _t,
      child: widget.child,
      builder: (_, child) => Opacity(
        opacity: _t.value,
        child: Transform.translate(
          offset: Offset(0, widget.offset * (1 - _t.value)),
          child: child,
        ),
      ),
    );
  }
}

/// The favourite heart.
///
/// Becoming a favourite is the positive moment, so it is **exaggerated**:
/// the heart stretches up, **squashes** as it lands, settles, and a ring
/// bursts out behind it (secondary action). Removing a favourite just swaps
/// the icon quickly: no celebration for undoing something.
class FavoriteButton extends StatefulWidget {
  const FavoriteButton({
    super.key,
    required this.isFavorite,
    required this.onPressed,
    this.size = 26,
    this.idleColor = AppColors.paper,
  });

  final bool isFavorite;
  final VoidCallback onPressed;
  final double size;
  final Color idleColor;

  @override
  State<FavoriteButton> createState() => _FavoriteButtonState();
}

class _FavoriteButtonState extends State<FavoriteButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: AppMotion.expressive,
    value: 1,
  );

  // Horizontal and vertical scale: stretch tall on the way up, squash wide
  // on landing, then settle.
  static final _sx = TweenSequence<double>([
    TweenSequenceItem(tween: Tween(begin: 0.6, end: 1.2), weight: 30),
    TweenSequenceItem(tween: Tween(begin: 1.2, end: 1.18), weight: 20),
    TweenSequenceItem(tween: Tween(begin: 1.18, end: 1.0), weight: 50),
  ]);
  static final _sy = TweenSequence<double>([
    TweenSequenceItem(tween: Tween(begin: 0.6, end: 1.4), weight: 30),
    TweenSequenceItem(tween: Tween(begin: 1.4, end: 0.86), weight: 20),
    TweenSequenceItem(tween: Tween(begin: 0.86, end: 1.0), weight: 50),
  ]);

  @override
  void didUpdateWidget(covariant FavoriteButton old) {
    super.didUpdateWidget(old);
    if (widget.isFavorite && !old.isFavorite && !AppMotion.reduced(context)) {
      _c.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final on = widget.isFavorite;
    return IconButton(
      tooltip: on ? 'Togli dai preferiti' : 'Aggiungi ai preferiti',
      onPressed: () {
        HapticFeedback.lightImpact();
        widget.onPressed();
      },
      icon: AnimatedBuilder(
        animation: _c,
        builder: (_, __) {
          final t = _c.value;
          final burst = on && _c.isAnimating;
          return Stack(
            alignment: Alignment.center,
            clipBehavior: Clip.none,
            children: [
              // Always in the tree (painting nothing at rest), so the heart
              // keeps its place and state when the burst starts.
              CustomPaint(
                size: Size.square(widget.size),
                painter: _BurstPainter(burst ? t : 1),
              ),
              Transform(
                alignment: Alignment.bottomCenter,
                transform: on && t < 1
                    ? (Matrix4.identity()..scaleByDouble(
                        _sx.transform(t),
                        _sy.transform(t),
                        1,
                        1,
                      ))
                    : Matrix4.identity(),
                child: AnimatedSwitcher(
                  duration: AppMotion.of(context, AppMotion.instant),
                  child: Icon(
                    on ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                    key: ValueKey(on),
                    color: on ? AppColors.lilac : widget.idleColor,
                    size: widget.size,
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

/// A lilac ring that grows and fades behind the heart.
class _BurstPainter extends CustomPainter {
  _BurstPainter(this.t);
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final p = Curves.easeOutCubic.transform((t / 0.7).clamp(0.0, 1.0));
    if (p <= 0 || p >= 1) return;
    final r = size.shortestSide * (0.45 + 0.6 * p);
    canvas.drawCircle(
      size.center(Offset.zero),
      r,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3 * (1 - p)
        ..color = AppColors.lilac.withValues(alpha: 0.7 * (1 - p)),
    );
  }

  @override
  bool shouldRepaint(covariant _BurstPainter old) => old.t != t;
}

/// Lets a full-screen page be dragged down to close it, like a card.
///
/// The page follows the finger 1:1 downwards. Upwards it **rubber-bands**:
/// it moves less and less the further you pull. Released past a quarter of
/// the screen (or flung), it closes; otherwise a spring brings it back, and
/// that spring can be grabbed again mid-flight (interruptible).
///
/// Only the areas wrapped in [DragToCloseHandle] start the drag, so sliders
/// and lists inside the page keep their own gestures.
class DragToClose extends StatefulWidget {
  const DragToClose({super.key, required this.child, required this.onClose});
  final Widget child;
  final VoidCallback onClose;

  @override
  State<DragToClose> createState() => _DragToCloseState();
}

class _DragToCloseState extends State<DragToClose>
    with SingleTickerProviderStateMixin {
  late final AnimationController _offset = AnimationController.unbounded(
    vsync: this,
  );
  double _raw = 0;
  bool _closing = false;

  double get _height => MediaQuery.sizeOf(context).height;

  /// iOS-style resistance: approaches [limit] but never reaches it.
  static double _rubber(double x, double limit) =>
      (1 - 1 / (x * 0.55 / limit + 1)) * limit;

  void _start(DragStartDetails _) {
    _offset.stop();
    _raw = _offset.value;
  }

  void _update(DragUpdateDetails d) {
    if (_closing) return;
    _raw += d.delta.dy;
    _offset.value = _raw >= 0 ? _raw : -_rubber(-_raw, _height * 0.25);
  }

  void _end(DragEndDetails d) {
    if (_closing) return;
    final v = d.velocity.pixelsPerSecond.dy;
    if (_offset.value > _height * 0.25 || v > 900) {
      _closing = true;
      HapticFeedback.selectionClick();
      widget.onClose();
      return;
    }
    _offset
        .animateWith(SpringSimulation(AppMotion.spring, _offset.value, 0, v))
        .whenCompleteOrCancel(() {
          // A spring stops within a tolerance of its target, not on it: snap,
          // so the page drops its transform and clip once at rest.
          if (!_closing && _offset.value.abs() < 1) _offset.value = 0;
        });
  }

  @override
  void dispose() {
    _offset.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduced = AppMotion.reduced(context);
    return _DragToCloseScope(
      state: this,
      child: AnimatedBuilder(
        animation: _offset,
        child: widget.child,
        // The tree keeps the same shape at rest and while dragged: swapping
        // wrappers in and out would rebuild the page (and lose the drag)
        // the moment it starts moving.
        builder: (_, child) {
          final raw = _offset.value;
          final dy = raw.abs() < 0.5 || reduced ? 0.0 : raw;
          // The page lifts into a card as it is pulled: corners round off and
          // it shrinks a touch, so it reads as something you are holding.
          final pull = (dy / _height).clamp(0.0, 1.0);
          final radius = math.max(0.0, math.min(dy / 3, 28.0));
          return Transform(
            alignment: Alignment.topCenter,
            transform: Matrix4.translationValues(0, dy, 0)
              ..scaleByDouble(1 - pull * 0.06, 1 - pull * 0.06, 1, 1),
            child: ClipRRect(
              clipBehavior: radius > 0 ? Clip.antiAlias : Clip.none,
              borderRadius: BorderRadius.vertical(top: Radius.circular(radius)),
              child: child,
            ),
          );
        },
      ),
    );
  }
}

class _DragToCloseScope extends InheritedWidget {
  const _DragToCloseScope({required this.state, required super.child});
  final _DragToCloseState state;

  @override
  bool updateShouldNotify(_DragToCloseScope old) => old.state != state;
}

/// Marks an area of a [DragToClose] page that can be dragged.
class DragToCloseHandle extends StatelessWidget {
  const DragToCloseHandle({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final scope = context
        .dependOnInheritedWidgetOfExactType<_DragToCloseScope>();
    if (scope == null || AppMotion.reduced(context)) return child;
    final s = scope.state;
    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      dragStartBehavior: DragStartBehavior.down,
      onVerticalDragStart: s._start,
      onVerticalDragUpdate: s._update,
      onVerticalDragEnd: s._end,
      child: child,
    );
  }
}

/// Hero tag shared by the mini player's thumbnail and the player's artwork.
String artworkHeroTag(String videoId) => 'artwork-$videoId';

/// Heroes travel along an arc, not a straight line: a natural path for
/// something that grows as it moves.
RectTween arcRectTween(Rect? begin, Rect? end) =>
    MaterialRectArcTween(begin: begin, end: end);
