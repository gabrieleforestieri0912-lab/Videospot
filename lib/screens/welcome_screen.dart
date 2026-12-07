import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../config/app_config.dart';
import '../providers/auth_provider.dart';
import '../theme/app_colors.dart';
import '../theme/app_type.dart';
import '../widgets/banner.dart';
import '../widgets/buttons.dart';
import '../widgets/now_playing_bars.dart';

/// First screen for signed-out users, and the only sign-in screen: the app
/// signs in with Google, so "log in" and "create account" are the same tap.
class WelcomeScreen extends ConsumerStatefulWidget {
  const WelcomeScreen({super.key});

  @override
  ConsumerState<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends ConsumerState<WelcomeScreen> {
  bool _loading = false;
  String? _error;

  Future<void> _signIn() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      // Opens Google in the browser; the deep link brings the session back
      // and the router moves to the library on its own.
      await ref.read(currentUserProvider.notifier).signInWithGoogle();
    } catch (_) {
      if (!mounted) return;
      setState(() => _error =
          'Non riusciamo ad aprire l’accesso con Google. Controlla la connessione e riprova.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, box) => SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: box.maxHeight),
              child: IntrinsicHeight(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        Image.asset(
                          'assets/videospot.png',
                          width: 32,
                          height: 32,
                          semanticLabel: 'Videospot',
                        ),
                        const SizedBox(width: 10),
                        Text(
                          'Videospot',
                          style: AppType.label.copyWith(
                            fontFamily: AppType.display,
                            fontSize: 18,
                          ),
                        ),
                      ],
                    ),
                    const Spacer(),
                    const NowPlayingBars(playing: true, size: 40),
                    const SizedBox(height: 28),
                    Semantics(
                      header: true,
                      child: const Text(
                        'Ascolta YouTube\na schermo spento.',
                        style: AppType.hero,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Salva i video che ami e ascoltali in background, con i comandi sulla schermata di blocco e un timer per quando ti addormenti.',
                      style: AppType.body.copyWith(color: AppColors.ash),
                    ),
                    const SizedBox(height: 40),
                    if (_error != null) ...[
                      MessageBanner(message: _error!),
                      const SizedBox(height: 16),
                    ],
                    PaperButton(
                      label: 'Continua con Google',
                      loading: _loading,
                      leading: const _GoogleMark(),
                      onPressed: _signIn,
                    ),
                    const SizedBox(height: 16),
                    const _LegalNote(),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Google's "G" drawn as a monochrome glyph: brand guidelines allow the
/// single-colour mark on a light button.
class _GoogleMark extends StatelessWidget {
  const _GoogleMark();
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

class _LegalNote extends StatefulWidget {
  const _LegalNote();
  @override
  State<_LegalNote> createState() => _LegalNoteState();
}

class _LegalNoteState extends State<_LegalNote> {
  late final _terms = TapGestureRecognizer()
    ..onTap = () => _open(AppConfig.termsUrl);
  late final _privacy = TapGestureRecognizer()
    ..onTap = () => _open(AppConfig.privacyUrl);

  Future<void> _open(String url) =>
      launchUrl(Uri.parse(url), mode: LaunchMode.inAppBrowserView);

  @override
  void dispose() {
    _terms.dispose();
    _privacy.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final link = AppType.caption.copyWith(
      color: AppColors.ash,
      decoration: TextDecoration.underline,
      decorationColor: AppColors.smoke,
    );
    return Text.rich(
      TextSpan(
        style: AppType.caption,
        children: [
          const TextSpan(text: 'Continuando accetti i '),
          TextSpan(text: 'Termini di servizio', style: link, recognizer: _terms),
          const TextSpan(text: ' e l’'),
          TextSpan(text: 'Informativa privacy', style: link, recognizer: _privacy),
          const TextSpan(text: '.'),
        ],
      ),
    );
  }
}
