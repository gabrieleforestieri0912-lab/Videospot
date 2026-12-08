import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../config/app_config.dart';
import '../providers/onboarding_provider.dart';
import '../theme/app_colors.dart';
import '../theme/app_type.dart';
import '../widgets/buttons.dart';
import '../widgets/now_playing_bars.dart';

/// Shown once, at the first launch. No account needed: "Inizia" opens the
/// library, which is saved on the phone. Signing in is only for Plus.
class WelcomeScreen extends ConsumerStatefulWidget {
  const WelcomeScreen({super.key});

  @override
  ConsumerState<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends ConsumerState<WelcomeScreen> {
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
                      'Salva i video che ami e ascoltali in background, anche senza connessione. Nessun account: la libreria resta sul tuo telefono.',
                      style: AppType.body.copyWith(color: AppColors.ash),
                    ),
                    const SizedBox(height: 40),
                    PaperButton(
                      label: 'Inizia',
                      onPressed: () => finishOnboarding(ref),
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
