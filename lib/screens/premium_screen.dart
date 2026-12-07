import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../config/app_config.dart';
import '../models/subscription_plan.dart';
import '../providers/auth_provider.dart';
import '../providers/subscription_provider.dart';
import '../providers/supabase_provider.dart';
import '../services/stripe_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../theme/app_type.dart';
import '../widgets/buttons.dart';
import '../widgets/now_playing_bars.dart';

/// Paywall for Videospot Plus. Opened from Account and from any gated
/// feature (channel import). Plans and their feature lists come from the
/// `subscription_plans` table, so copy and prices change without a release.
class PremiumScreen extends ConsumerStatefulWidget {
  const PremiumScreen({super.key});

  @override
  ConsumerState<PremiumScreen> createState() => _PremiumScreenState();
}

class _PremiumScreenState extends ConsumerState<PremiumScreen> {
  String? _selectedId;
  bool _busy = false;

  Future<void> _subscribe(SubscriptionPlan plan) async {
    final user = ref.read(currentUserProvider).valueOrNull;
    if (user == null) return;
    setState(() => _busy = true);
    try {
      // TODO(billing): replace with store billing (see docs/AUDIT_STORE.md):
      // Google Play and the App Store require their own in-app purchase for
      // digital subscriptions.
      await ref.read(stripeServiceProvider).openCheckout(
            priceId: plan.isYearly ? StripePrices.yearly : StripePrices.monthly,
            userId: user.id,
          );
    } catch (_) {
      if (mounted) {
        showErrorToast(
            context, 'Pagamento non avviato. Riprova tra qualche minuto.');
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final plansAsync = ref.watch(subscriptionProvider);
    final isPremium =
        ref.watch(currentUserProvider).valueOrNull?.isPremium ?? false;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Chiudi',
          icon: const Icon(Icons.close_rounded),
          onPressed: () => context.pop(),
        ),
      ),
      body: plansAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, __) => Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Text(
              'Non riusciamo a caricare i piani. Controlla la connessione e riprova.',
              style: AppType.secondary.copyWith(fontSize: 15),
            ),
          ),
        ),
        data: (plans) {
          final paid = plans.where((p) => p.price > 0).toList()
            ..sort((a, b) => (b.isYearly ? 1 : 0) - (a.isYearly ? 1 : 0));
          final selected = paid.firstWhere(
            (p) => p.id == _selectedId,
            orElse: () => paid.isEmpty ? _none : paid.first,
          );
          final features = selected.features;

          return SafeArea(
            top: false,
            child: Column(
              children: [
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
                    children: [
                      const NowPlayingBars(playing: true, size: 32),
                      const SizedBox(height: 24),
                      Semantics(
                        header: true,
                        child: const Text('Videospot Plus', style: AppType.title),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        isPremium
                            ? 'Il tuo abbonamento è attivo. Grazie per sostenere Videospot.'
                            : 'Per chi ascolta tanto: canali interi in un tocco, e un’app che resta senza pubblicità.',
                        style: AppType.body.copyWith(color: AppColors.ash),
                      ),
                      const SizedBox(height: 28),
                      for (final f in features) _Feature(f),
                      if (!isPremium && paid.isNotEmpty) ...[
                        const SizedBox(height: 28),
                        for (final p in paid) ...[
                          _PlanOption(
                            plan: p,
                            selected: p.id == selected.id,
                            saving: _yearlySaving(paid),
                            onTap: () => setState(() => _selectedId = p.id),
                          ),
                          const SizedBox(height: 10),
                        ],
                      ],
                    ],
                  ),
                ),
                if (!isPremium && paid.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
                    child: Column(
                      children: [
                        PrimaryButton(
                          label: 'Abbonati a ${selected.displayPeriod}',
                          loading: _busy,
                          onPressed: () => _subscribe(selected),
                        ),
                        const SizedBox(height: 12),
                        const _RenewalNote(),
                      ],
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  /// Percent saved by paying yearly instead of 12 months, if both exist.
  static int? _yearlySaving(List<SubscriptionPlan> paid) {
    final y = paid.where((p) => p.isYearly).firstOrNull;
    final m = paid.where((p) => !p.isYearly).firstOrNull;
    if (y == null || m == null || m.price == 0) return null;
    final pct = (100 - (y.price / (m.price * 12)) * 100).round();
    return pct > 0 ? pct : null;
  }

  static const _none = SubscriptionPlan(
    id: '',
    name: '',
    price: 0,
    currency: 'EUR',
    interval: 'month',
    features: [],
  );
}

class _Feature extends StatelessWidget {
  const _Feature(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 2),
            child: Icon(Icons.check_rounded, size: 20, color: AppColors.lilac),
          ),
          const SizedBox(width: 14),
          Expanded(child: Text(text, style: AppType.body)),
        ],
      ),
    );
  }
}

class _PlanOption extends StatelessWidget {
  const _PlanOption({
    required this.plan,
    required this.selected,
    required this.saving,
    required this.onTap,
  });

  final SubscriptionPlan plan;
  final bool selected;
  final int? saving;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final perMonth = plan.isYearly
        ? '${(plan.price / 12).toStringAsFixed(2).replaceAll('.', ',')} € al mese'
        : null;
    return Semantics(
      selected: selected,
      button: true,
      child: Material(
        color: selected ? AppColors.graphite : AppColors.black,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTheme.radiusMd),
          side: BorderSide(
            color: selected ? AppColors.paper : AppColors.line,
            width: selected ? 1.5 : 1,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
            child: Row(
              children: [
                Icon(
                  selected
                      ? Icons.radio_button_checked_rounded
                      : Icons.radio_button_off_rounded,
                  color: selected ? AppColors.paper : AppColors.smoke,
                  size: 22,
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(plan.isYearly ? 'Annuale' : 'Mensile',
                              style: AppType.label),
                          if (plan.isYearly && saving != null) ...[
                            const SizedBox(width: 8),
                            Text('risparmi il $saving%',
                                style: AppType.caption
                                    .copyWith(color: AppColors.lilac)),
                          ],
                        ],
                      ),
                      if (perMonth != null)
                        Text(perMonth, style: AppType.secondary),
                    ],
                  ),
                ),
                Text(
                  plan.displayAmount,
                  style: AppType.label.copyWith(
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Auto-renewal disclosure. Both stores require it next to the buy button.
class _RenewalNote extends StatefulWidget {
  const _RenewalNote();
  @override
  State<_RenewalNote> createState() => _RenewalNoteState();
}

class _RenewalNoteState extends State<_RenewalNote> {
  late final _terms = TapGestureRecognizer()
    ..onTap = () => launchUrl(Uri.parse(AppConfig.termsUrl),
        mode: LaunchMode.inAppBrowserView);
  late final _privacy = TapGestureRecognizer()
    ..onTap = () => launchUrl(Uri.parse(AppConfig.privacyUrl),
        mode: LaunchMode.inAppBrowserView);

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
      textAlign: TextAlign.center,
      TextSpan(
        style: AppType.caption,
        children: [
          const TextSpan(
            text:
                'Si rinnova in automatico allo stesso prezzo finché non lo disdici. Puoi disdire in qualsiasi momento. ',
          ),
          TextSpan(text: 'Termini', style: link, recognizer: _terms),
          const TextSpan(text: ' e '),
          TextSpan(text: 'Privacy', style: link, recognizer: _privacy),
          const TextSpan(text: '.'),
        ],
      ),
    );
  }
}
