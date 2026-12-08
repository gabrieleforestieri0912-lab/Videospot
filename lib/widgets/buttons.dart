import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_motion.dart';
import '../theme/app_theme.dart';
import '../theme/app_type.dart';
import 'motion.dart';

enum _Kind { primary, secondary, quiet }

/// The one filled button style in the app. Solid violet, no gradient, no glow.
/// Use it for the single most important action on a screen.
class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.loading = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool loading;

  @override
  Widget build(BuildContext context) => _AppButton(
        kind: _Kind.primary,
        label: label,
        onPressed: onPressed,
        icon: icon,
        loading: loading,
      );
}

/// Outlined button for the second choice next to a [PrimaryButton].
class SecondaryButton extends StatelessWidget {
  const SecondaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.loading = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool loading;

  @override
  Widget build(BuildContext context) => _AppButton(
        kind: _Kind.secondary,
        label: label,
        onPressed: onPressed,
        icon: icon,
        loading: loading,
      );
}

/// Light-on-dark filled button used where violet would compete with content
/// (e.g. Google sign-in, on top of artwork).
class PaperButton extends StatelessWidget {
  const PaperButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.leading,
    this.loading = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final Widget? leading;
  final bool loading;

  @override
  Widget build(BuildContext context) => _AppButton(
        kind: _Kind.quiet,
        label: label,
        onPressed: onPressed,
        icon: icon,
        leading: leading,
        loading: loading,
      );
}

class _AppButton extends StatelessWidget {
  const _AppButton({
    required this.kind,
    required this.label,
    required this.onPressed,
    this.icon,
    this.leading,
    this.loading = false,
  });

  final _Kind kind;
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final Widget? leading;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    final disabled = onPressed == null || loading;
    final (bg, fg, border) = switch (kind) {
      _Kind.primary => (AppColors.violet, AppColors.paper, null),
      _Kind.quiet => (AppColors.paper, AppColors.black, null),
      _Kind.secondary => (
          Colors.transparent,
          AppColors.paper,
          const BorderSide(color: AppColors.line, width: 1),
        ),
    };

    final content = Row(
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (loading) ...[
          SizedBox(
            width: 18,
            height: 18,
            child: CircularProgressIndicator(strokeWidth: 2, color: fg),
          ),
          const SizedBox(width: 12),
        ] else if (leading != null) ...[
          leading!,
          const SizedBox(width: 10),
        ] else if (icon != null) ...[
          Icon(icon, size: 20, color: fg),
          const SizedBox(width: 10),
        ],
        Flexible(
          child: Text(
            label,
            overflow: TextOverflow.ellipsis,
            style: AppType.button.copyWith(color: fg),
          ),
        ),
      ],
    );

    return Semantics(
      button: true,
      enabled: !disabled,
      child: AnimatedOpacity(
        duration: AppMotion.of(context, AppMotion.instant),
        opacity: disabled && !loading ? 0.4 : 1,
        child: Pressable(
          enabled: !disabled,
          pressedScale: 0.97,
          child: SizedBox(
            width: double.infinity,
            height: 54,
            child: Material(
              color: bg,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                side: border ?? BorderSide.none,
              ),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: disabled ? null : onPressed,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: AnimatedSwitcher(
                    duration: AppMotion.of(context, AppMotion.quick),
                    child: KeyedSubtree(key: ValueKey(loading), child: content),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Short confirmation at the bottom of the screen ("Aggiunto a Viaggio").
void showToast(BuildContext context, String message, {IconData? icon}) {
  final messenger = ScaffoldMessenger.maybeOf(context);
  if (messenger == null) return;
  messenger
    ..clearSnackBars()
    ..showSnackBar(
      SnackBar(
        duration: const Duration(seconds: 2),
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        content: Row(
          children: [
            if (icon != null) ...[
              Icon(icon, size: 18, color: AppColors.black),
              const SizedBox(width: 10),
            ],
            Expanded(child: Text(message)),
          ],
        ),
      ),
    );
}

/// Error variant of [showToast]: same placement, red text so it is not
/// mistaken for a confirmation.
void showErrorToast(BuildContext context, String message) {
  final messenger = ScaffoldMessenger.maybeOf(context);
  if (messenger == null) return;
  messenger
    ..clearSnackBars()
    ..showSnackBar(
      SnackBar(
        duration: const Duration(seconds: 4),
        backgroundColor: AppColors.slate,
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        content: Row(
          children: [
            const Icon(Icons.error_outline, size: 18, color: AppColors.danger),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                message,
                style: AppType.label.copyWith(color: AppColors.paper),
              ),
            ),
          ],
        ),
      ),
    );
}
