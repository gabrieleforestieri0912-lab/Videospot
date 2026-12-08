import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/auth_provider.dart';
import '../theme/app_colors.dart';
import '../theme/app_type.dart';
import 'buttons.dart';

/// "Continua con Google". Signing in is only needed for Videospot Plus: it
/// opens Google in the browser and the deep link brings the session back to
/// the screen the user was on.
class GoogleSignInButton extends ConsumerStatefulWidget {
  const GoogleSignInButton({super.key});

  @override
  ConsumerState<GoogleSignInButton> createState() => _GoogleSignInButtonState();
}

class _GoogleSignInButtonState extends ConsumerState<GoogleSignInButton> {
  bool _loading = false;

  Future<void> _signIn() async {
    setState(() => _loading = true);
    try {
      await ref.read(currentUserProvider.notifier).signInWithGoogle();
    } catch (_) {
      if (mounted) {
        showErrorToast(context,
            'Non riusciamo ad aprire l’accesso con Google. Controlla la connessione e riprova.');
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return PaperButton(
      label: 'Continua con Google',
      loading: _loading,
      leading: const GoogleMark(),
      onPressed: _signIn,
    );
  }
}

/// Google's "G" drawn as a monochrome glyph: brand guidelines allow the
/// single-colour mark on a light button.
class GoogleMark extends StatelessWidget {
  const GoogleMark({super.key});
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 22,
      height: 22,
      alignment: Alignment.center,
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        color: AppColors.black,
      ),
      child: Text(
        'G',
        style: AppType.label.copyWith(
          color: AppColors.paper,
          fontSize: 13,
          fontWeight: FontWeight.w700,
          height: 1,
        ),
      ),
    );
  }
}
