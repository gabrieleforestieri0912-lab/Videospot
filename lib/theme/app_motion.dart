import 'package:flutter/widgets.dart';

/// Motion tokens. Every animation in the app takes its timing and easing from
/// here, so the whole app moves with one rhythm.
///
/// Rules of thumb:
/// - **Frequency of use sets the duration.** What you do dozens of times a
///   day (tabs, chips, toggles) is near-instant; screens take a beat; only
///   rare moments (Plus unlocked) are allowed to be expressive.
/// - **Doherty threshold.** A tap gets visible feedback well under 400 ms:
///   presses react on pointer-down, and slow work shows progress at once.
/// - **Slow in, slow out.** Things entering decelerate into place, things
///   leaving accelerate away, things moving across the screen do both.
/// - **Reduced motion wins.** When the system asks for less motion,
///   [of] returns zero and the widgets skip their effects.
class AppMotion {
  AppMotion._();

  // --- Timing ---------------------------------------------------------------
  /// Tabs, chips, toggles, selection: used constantly, so barely animated.
  static const Duration instant = Duration(milliseconds: 120);

  /// Presses, icon swaps, small state changes.
  static const Duration quick = Duration(milliseconds: 200);

  /// Screens, sheets, the mini player appearing.
  static const Duration standard = Duration(milliseconds: 320);

  /// Rare, celebratory moments (Plus unlocked, a new favourite).
  static const Duration expressive = Duration(milliseconds: 600);

  /// Delay between items of a staggered list, and how many items wait: the
  /// rest appear at once so a long list never feels slow.
  static const Duration stagger = Duration(milliseconds: 40);
  static const int staggerMax = 8;

  // --- Easing ---------------------------------------------------------------
  /// Entering: fast start, gentle landing.
  static const Curve enter = Curves.easeOutCubic;

  /// Leaving: gentle start, fast exit.
  static const Curve exit = Curves.easeInCubic;

  /// Moving from A to B while staying on screen.
  static const Curve move = Curves.easeInOutCubic;

  /// Follow-through: overshoots a little, then settles.
  static const Curve settle = Curves.easeOutBack;

  /// Spring used when something is released: it carries the finger's
  /// velocity, overshoots slightly and settles (follow-through). Because a
  /// spring starts from wherever the value is, it can be interrupted and
  /// grabbed again at any time.
  static const SpringDescription spring = SpringDescription(
    mass: 1,
    stiffness: 420,
    damping: 20,
  );

  /// `true` when the system asks for reduced motion.
  static bool reduced(BuildContext context) =>
      MediaQuery.maybeDisableAnimationsOf(context) ?? false;

  /// [d], or zero when the system asks for reduced motion.
  static Duration of(BuildContext context, Duration d) =>
      reduced(context) ? Duration.zero : d;
}
