import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../theme/app_type.dart';

enum BannerTone { error, info, success }

/// Inline message under a form (error / info / success).
class MessageBanner extends StatelessWidget {
  const MessageBanner({
    super.key,
    required this.message,
    this.tone = BannerTone.error,
  });

  final String message;
  final BannerTone tone;

  @override
  Widget build(BuildContext context) {
    final (color, icon) = switch (tone) {
      BannerTone.error => (AppColors.danger, Icons.error_outline),
      BannerTone.info => (AppColors.ash, Icons.info_outline),
      BannerTone.success => (AppColors.success, Icons.check_circle_outline),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.graphite,
        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 18),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: AppType.secondary.copyWith(color: AppColors.paper),
            ),
          ),
        ],
      ),
    );
  }
}
