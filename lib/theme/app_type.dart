import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Type scale. Funnel Display for headings (same family as videospot's site),
/// Funnel Sans for everything you read or tap.
///
/// Sizes follow a 1.25 ratio from a 15 px body:
/// 12 · 13.5 · 15 · 18.75 · 23.5 · 29 · 37
class AppType {
  AppType._();

  static const String display = 'FunnelDisplay';
  static const String text = 'FunnelSans';

  static const List<FontFeature> _tabular = [FontFeature.tabularFigures()];

  /// Welcome headline.
  static const TextStyle hero = TextStyle(
    fontFamily: display,
    fontSize: 40,
    height: 1.02,
    fontWeight: FontWeight.w500,
    letterSpacing: -1.4,
    color: AppColors.paper,
  );

  /// Screen titles ("Libreria", "Playlist").
  static const TextStyle title = TextStyle(
    fontFamily: display,
    fontSize: 32,
    height: 1.05,
    fontWeight: FontWeight.w500,
    letterSpacing: -0.9,
    color: AppColors.paper,
  );

  /// Player track title, sheet titles.
  static const TextStyle heading = TextStyle(
    fontFamily: display,
    fontSize: 23,
    height: 1.15,
    fontWeight: FontWeight.w500,
    letterSpacing: -0.4,
    color: AppColors.paper,
  );

  /// Row titles, card titles.
  static const TextStyle label = TextStyle(
    fontFamily: text,
    fontSize: 15,
    height: 1.3,
    fontWeight: FontWeight.w600,
    color: AppColors.paper,
  );

  static const TextStyle body = TextStyle(
    fontFamily: text,
    fontSize: 15,
    height: 1.45,
    fontWeight: FontWeight.w400,
    color: AppColors.paper,
  );

  static const TextStyle secondary = TextStyle(
    fontFamily: text,
    fontSize: 13.5,
    height: 1.35,
    fontWeight: FontWeight.w400,
    color: AppColors.ash,
  );

  static const TextStyle caption = TextStyle(
    fontFamily: text,
    fontSize: 12,
    height: 1.3,
    fontWeight: FontWeight.w500,
    color: AppColors.smoke,
    fontFeatures: _tabular,
  );

  /// Times on the progress bar, durations on thumbnails.
  static const TextStyle time = TextStyle(
    fontFamily: text,
    fontSize: 12,
    fontWeight: FontWeight.w500,
    color: AppColors.ash,
    fontFeatures: _tabular,
  );

  static const TextStyle button = TextStyle(
    fontFamily: text,
    fontSize: 15.5,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.1,
  );
}
