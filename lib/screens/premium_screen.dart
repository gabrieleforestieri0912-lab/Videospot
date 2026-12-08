import 'dart:io';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

import '../config/app_config.dart';
import '../models/app_user.dart';
import '../providers/auth_provider.dart';
import '../providers/subscription_provider.dart';
import '../services/purchases_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_motion.dart';
import '../theme/app_theme.dart';
import '../theme/app_type.dart';
import '../widgets/banner.dart';
import '../widgets/buttons.dart';
import '../widgets/google_sign_in_button.dart';
import '../widgets/motion.dart';
import '../widgets/now_playing_bars.dart';

const _fallbackFeatures = [
  'Importa tutti i video di un canale in un tocco',
  'Aggiungi video senza limiti',
  'Sostieni lo sviluppo di nuove funzioni',
];

/// Paywall for Videospot Plus. Prices and trials come from the store via
/// RevenueCat; feature copy comes from `subscription_plans`.
class PremiumScreen extends ConsumerStatefulWidget {
  const PremiumScreen({super.key});

  @override
  ConsumerState<PremiumScreen> createState() => _PremiumScreenState();
}

class _PremiumScreenState extends ConsumerState<PremiumScreen> {
  bool? _yearly;
  bool _buying = false;
  bool _restoring = false;

  /// Set after a successful purchase: the screen turns into a short
  /// celebration instead of closing with a toast (peak-end rule: the end of
  /// the purchase is what people remember of it).
  bool _unlocked = false;

  Future<void> _buy(PlanOption option) async {
    setState(() => _buying = true);
    try {
      final ok = await ref.read(purchaseActionsProvider).buy(option);
      if (!mounted || !ok) return;
      HapticFeedback.mediumImpact();
      setState(() => _unlocked = true);
    } catch (e) {
      if (mounted) showErrorToast(context, PurchasesService.describeError(e));
    } finally {
      if (mounted) setState(() => _buying = false);
    }
  }

  Future<void> _restore() async {
    setState(() => _restoring = true);
    try {
      final ok = await ref.read(purchaseActionsProvider).restore();
      if (!mounted) return;
      if (ok) {
        showToast(context, 'Abbonamento ripristinato', icon: Icons.check_rounded);
      } else {
        showErrorToast(context,
            'Nessun abbonamento attivo su questo account dello store.');
      }
    } catch (e) {
      if (mounted) showErrorToast(context, PurchasesService.describeError(e));
    } finally {
      if (mounted) setState(() => _restoring = false);
    }
  }

  Future<void> _manage() async {
    final info = ref.read(customerInfoProvider).valueOrNull;
    final url = info?.managementURL ??
        (Platform.isIOS
            ? 'https://apps.apple.com/account/subscriptions'
            : 'https://play.google.com/store/account/subscriptions');
    await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    final plansAsync = ref.watch(subscriptionProvider);
    final offeringAsync = ref.watch(offeringProvider);
    final isPlus = ref.watch(isPlusProvider);
    final user = ref.watch(currentUserProvider).valueOrNull;

    final loading = plansAsync.isLoading || offeringAsync.isLoading;
    final plans = plansAsync.valueOrNull ?? const [];
    final options = buildPlanOptions(offeringAsync.valueOrNull, plans);
    final features = plans
            .where((p) => p.isPaid && p.features.isNotEmpty)
            .firstOrNull
            ?.features ??
        _fallbackFeatures;

    final selected = options.isEmpty
        ? null
        : options.firstWhere(
            (o) => o.yearly == (_yearly ?? options.first.yearly),
            orElse: () => options.first,
          );
    final storeReady = options.any((o) => o.purchasable);

    if (_unlocked) {
      return _PlusUnlocked(onDone: () => context.pop());
    }

    // Plus belongs to an account (it follows the user to a new phone), so
    // it starts with signing in. The deep link brings the user back here.
    final userAsync = ref.watch(currentUserProvider);
    if (user == null && !userAsync.isLoading) {
      return const _SignInFirst();
    }

    // Features and plans arrive one after the other (staggering). The paywall
    // is opened rarely, so it can afford a slower, more deliberate entrance.
    var order = 0;
    Widget enter(Widget child) => StaggeredEntrance(
          index: order++,
          interval: const Duration(milliseconds: 60),
          child: child,
        );

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Chiudi',
          icon: const Icon(Icons.close_rounded),
          onPressed: () => context.pop(),
        ),
        actions: [
          if (!isPlus && storeReady)
            TextButton(
              onPressed: _restoring ? null : _restore,
              child: Text(_restoring ? 'Ripristino…' : 'Ripristina'),
            ),
          const SizedBox(width: 8),
        ],
      ),
      body: loading && options.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : SafeArea(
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
                          child: const Text('Videospot Plus',
                              style: AppType.title),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          isPlus
                              ? 'Il tuo abbonamento è attivo. Grazie per sostenere Videospot.'
                              : 'Per chi ascolta tanto: canali interi in un tocco, e un’app che resta senza pubblicità.',
                          style: AppType.body.copyWith(color: AppColors.ash),
                        ),
                        const SizedBox(height: 28),
                        for (final f in features) enter(_Feature(f)),
                        if (isPlus && user != null) ...[
                          const SizedBox(height: 28),
                          _StatusCard(user: user),
                        ] else if (options.isNotEmpty) ...[
                          const SizedBox(height: 28),
                          for (final o in options) ...[
                            enter(_PlanTile(
                              option: o,
                              selected: identical(o, selected),
                              saving: _yearlySaving(options),
                              onTap: () => setState(() => _yearly = o.yearly),
                            )),
                            const SizedBox(height: 10),
                          ],
                          if (!storeReady) ...[
                            const SizedBox(height: 6),
                            const MessageBanner(
                              tone: BannerTone.info,
                              message:
                                  'Lo store non è raggiungibile: i prezzi sono indicativi e per ora non puoi abbonarti da qui.',
                            ),
                          ],
                        ],
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
                    child: isPlus
                        ? SecondaryButton(
                            label: 'Gestisci abbonamento',
                            icon: Icons.open_in_new_rounded,
                            onPressed: _manage,
                          )
                        : selected == null
                            ? const SizedBox.shrink()
                            : Column(
                                children: [
                                  PrimaryButton(
                                    label: _ctaLabel(selected),
                                    loading: _buying,
                                    onPressed: selected.purchasable && !_restoring
                                        ? () => _buy(selected)
                                        : null,
                                  ),
                                  const SizedBox(height: 12),
                                  _RenewalNote(option: selected),
                                ],
                              ),
                  ),
                ],
              ),
            ),
    );
  }

  static String _ctaLabel(PlanOption o) {
    final trial = o.trialLabel;
    if (trial != null) return 'Prova gratis per $trial';
    return 'Abbonati a ${o.priceString} ${o.periodLabel}';
  }

  /// Percent saved by paying yearly instead of 12 months.
  static int? _yearlySaving(List<PlanOption> options) {
    final y = options.where((o) => o.yearly).firstOrNull;
    final m = options.where((o) => !o.yearly).firstOrNull;
    if (y == null || m == null || m.price == 0) return null;
    final pct = (100 - (y.price / (m.price * 12)) * 100).round();
    return pct > 0 ? pct : null;
  }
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

class _PlanTile extends StatelessWidget {
  const _PlanTile({
    required this.option,
    required this.selected,
    required this.saving,
    required this.onTap,
  });

  final PlanOption option;
  final bool selected;
  final int? saving;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final trial = option.trialLabel;
    final sub = [
      if (trial != null) '$trial gratis',
      if (option.perMonthString != null) option.perMonthString!,
    ].join(', poi ');
    // Picking a plan is a quick, repeated choice: the border and fill
    // change fast, the radio dot pops in with a little follow-through.
    final duration = AppMotion.of(context, AppMotion.instant);
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppTheme.radiusMd),
      side: BorderSide(
        color: selected ? AppColors.paper : AppColors.line,
        width: selected ? 1.5 : 1,
      ),
    );
    return Semantics(
      selected: selected,
      button: true,
      child: Pressable(
        pressedScale: 0.98,
        child: AnimatedContainer(
          duration: duration,
          curve: AppMotion.move,
          decoration: ShapeDecoration(
            color: selected ? AppColors.graphite : AppColors.black,
            shape: shape,
          ),
          child: Material(
            type: MaterialType.transparency,
            shape: shape,
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: onTap,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                child: Row(
                  children: [
                    AnimatedSwitcher(
                      duration: AppMotion.of(context, AppMotion.quick),
                      switchInCurve: AppMotion.settle,
                      transitionBuilder: (c, a) =>
                          ScaleTransition(scale: a, child: c),
                      child: Icon(
                        selected
                            ? Icons.radio_button_checked_rounded
                            : Icons.radio_button_off_rounded,
                        key: ValueKey(selected),
                        color: selected ? AppColors.paper : AppColors.smoke,
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                option.yearly ? 'Annuale' : 'Mensile',
                                style: AppType.label,
                              ),
                              if (option.yearly && saving != null) ...[
                                const SizedBox(width: 8),
                                // Von Restorff: the one filled badge on the
                                // screen, so the better deal is what stands out.
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 7,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.lilac,
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    'risparmi il $saving%',
                                    style: AppType.caption.copyWith(
                                      color: AppColors.black,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                          if (sub.isNotEmpty)
                            Text(sub, style: AppType.secondary),
                        ],
                      ),
                    ),
                    Text(
                      option.priceString,
                      style: AppType.label.copyWith(
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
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

/// Shown once, right after buying Plus. The one expressive moment in the
/// app: the logo bars rise out of a violet glow, then the text and the
/// button follow (staggering, follow-through on the bars).
class _PlusUnlocked extends StatefulWidget {
  const _PlusUnlocked({required this.onDone});
  final VoidCallback onDone;

  @override
  State<_PlusUnlocked> createState() => _PlusUnlockedState();
}

class _PlusUnlockedState extends State<_PlusUnlocked>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: AppMotion.expressive * 2,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (AppMotion.reduced(context)) {
      _c.value = 1;
    } else if (!_c.isAnimating && !_c.isCompleted) {
      _c.forward();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  /// [begin, end] slice of the timeline, eased.
  Animation<double> _part(double begin, double end, Curve curve) =>
      CurvedAnimation(
        parent: _c,
        curve: Interval(begin, end, curve: curve),
      );

  @override
  Widget build(BuildContext context) {
    final glow = _part(0, 0.7, AppMotion.enter);
    final mark = _part(0.05, 0.55, AppMotion.settle);
    final title = _part(0.35, 0.75, AppMotion.enter);
    final body = _part(0.45, 0.85, AppMotion.enter);
    final cta = _part(0.6, 1, AppMotion.enter);

    Widget rise(Animation<double> a, Widget child) => AnimatedBuilder(
      animation: a,
      child: child,
      builder: (_, child) => Opacity(
        opacity: a.value.clamp(0.0, 1.0),
        child: Transform.translate(
          offset: Offset(0, 16 * (1 - a.value)),
          child: child,
        ),
      ),
    );

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
          child: Column(
            children: [
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      height: 140,
                      child: Stack(
                        alignment: AlignmentDirectional.centerStart,
                        clipBehavior: Clip.none,
                        children: [
                          // Secondary action: the glow spreads behind the
                          // bars while they pop up.
                          AnimatedBuilder(
                            animation: glow,
                            builder: (_, __) => Transform.scale(
                              scale: 0.4 + 0.8 * glow.value,
                              child: Container(
                                width: 140,
                                height: 140,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  gradient: RadialGradient(
                                    colors: [
                                      AppColors.violet.withValues(
                                        alpha: 0.45 * glow.value,
                                      ),
                                      AppColors.violet.withValues(alpha: 0),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsetsDirectional.only(
                              start: 38,
                            ),
                            child: ScaleTransition(
                              scale: mark,
                              alignment: Alignment.bottomCenter,
                              child: const NowPlayingBars(
                                playing: true,
                                size: 64,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    rise(
                      title,
                      Semantics(
                        header: true,
                        liveRegion: true,
                        child: const Text(
                          'Benvenuto in Plus',
                          style: AppType.title,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    rise(
                      body,
                      Text(
                        'Ora puoi aggiungere video senza limiti e importare un canale intero in un tocco. Grazie per sostenere Videospot.',
                        style: AppType.body.copyWith(color: AppColors.ash),
                      ),
                    ),
                  ],
                ),
              ),
              rise(
                cta,
                PrimaryButton(
                  label: 'Inizia ad ascoltare',
                  onPressed: widget.onDone,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// What the subscriber needs to know: when it renews or ends, and whether
/// a payment failed.
class _StatusCard extends StatelessWidget {
  const _StatusCard({required this.user});
  final AppUser user;

  @override
  Widget build(BuildContext context) {
    final end = user.currentPeriodEnd;
    final date = end != null ? DateFormat('d MMMM y', 'it').format(end) : null;
    final line = switch (user) {
      _ when user.billingIssue =>
        'Il rinnovo non è andato a buon fine. Aggiorna il metodo di pagamento nello store per non perdere Plus.',
      _ when date == null => 'Plus senza scadenza.',
      _ when user.isTrial && user.willRenew != false =>
        'Prova gratuita fino al $date, poi parte l’abbonamento.',
      _ when user.willRenew == false =>
        'Disdetto: Plus resta attivo fino al $date.',
      _ => 'Si rinnova il $date.',
    };
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.graphite,
        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            user.billingIssue
                ? Icons.error_outline_rounded
                : Icons.event_repeat_rounded,
            color: user.billingIssue ? AppColors.danger : AppColors.ash,
            size: 20,
          ),
          const SizedBox(width: 12),
          Expanded(child: Text(line, style: AppType.body)),
        ],
      ),
    );
  }
}

/// Auto-renewal disclosure. Both stores require it next to the buy button.
class _RenewalNote extends StatefulWidget {
  const _RenewalNote({required this.option});
  final PlanOption option;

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
    final o = widget.option;
    final trial = o.trialLabel;
    final price = '${o.priceString} ${o.periodLabel}';
    final lead = trial != null
        ? 'Gratis per $trial, poi $price. Disdici prima della fine della prova e non paghi nulla. '
        : '$price. ';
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
          TextSpan(
            text:
                '${lead}Si rinnova in automatico finché non lo disdici dalle impostazioni dello store. ',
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

/// The paywall without an account: sign in first.
class _SignInFirst extends StatelessWidget {
  const _SignInFirst();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Chiudi',
          icon: const Icon(Icons.close_rounded),
          onPressed: () => context.pop(),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Spacer(),
              const NowPlayingBars(playing: true, size: 40),
              const SizedBox(height: 28),
              Semantics(
                header: true,
                child: const Text('Accedi per\npassare a Plus',
                    style: AppType.hero),
              ),
              const SizedBox(height: 16),
              Text(
                'Plus è legato al tuo account Google, così lo ritrovi anche su '
                'un altro telefono. La libreria resta dov’è, su questo telefono.',
                style: AppType.body.copyWith(color: AppColors.ash),
              ),
              const SizedBox(height: 32),
              const GoogleSignInButton(),
            ],
          ),
        ),
      ),
    );
  }
}
