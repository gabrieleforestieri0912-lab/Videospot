import 'package:flutter/material.dart';

/// Videospot palette.
///
/// The app is a listening tool used mostly with the screen off, so the base
/// is OLED black and the chrome is neutral graphite. Colour comes from the
/// videos themselves (the player tints itself with the artwork); the brand
/// violet is kept for the few things that mean "this is the action" or
/// "this is what's playing".
class AppColors {
  AppColors._();

  // --- Neutrals -------------------------------------------------------------
  /// Screen background. True black: saves battery on OLED, where Videospot
  /// spends most of its time.
  static const Color black = Color(0xFF000000);

  /// Sheets, cards, the tab bar.
  static const Color graphite = Color(0xFF141416);

  /// Inputs, pressed rows, chips.
  static const Color slate = Color(0xFF1E1E21);

  /// Hairlines and dividers.
  static const Color line = Color(0xFF2A2A2E);

  /// Primary text: a warm off-white, softer than #FFF on black.
  static const Color paper = Color(0xFFF3F1ED);

  /// Secondary text (channel names, captions).
  static const Color ash = Color(0xFFA3A19C);

  /// Tertiary text, disabled icons, timestamps.
  static const Color smoke = Color(0xFF6E6D69);

  // --- Brand ----------------------------------------------------------------
  /// Logo violet, slightly lifted so fills read on black.
  static const Color violet = Color(0xFF7A3CFF);

  /// Violet for text and thin strokes on dark backgrounds (AA on black).
  static const Color lilac = Color(0xFFB9A2FF);

  // --- Feedback -------------------------------------------------------------
  static const Color danger = Color(0xFFFF6A5C);
  static const Color success = Color(0xFF4FD18B);

  // --- Semantic aliases -----------------------------------------------------
  static const Color background = black;
  static const Color surface = graphite;
  static const Color surfaceRaised = slate;
  static const Color textPrimary = paper;
  static const Color textSecondary = ash;
  static const Color textMuted = smoke;
  static const Color accent = violet;
  static const Color accentText = lilac;
}
