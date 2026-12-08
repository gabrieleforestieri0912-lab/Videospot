import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

import '../config/app_config.dart';
import '../models/app_user.dart';
import '../providers/auth_provider.dart';
import '../providers/subscription_provider.dart';
import '../providers/supabase_provider.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../theme/app_type.dart';
import '../widgets/buttons.dart';
import '../widgets/google_sign_in_button.dart';
import '../widgets/screen_header.dart';

class AccountScreen extends ConsumerWidget {
  const AccountScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userAsync = ref.watch(currentUserProvider);

    return userAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (_, __) => Center(
        child: EmptyState(
          icon: Icons.cloud_off_rounded,
          title: 'Account non disponibile',
          message: 'Controlla la connessione e riprova.',
          action: SecondaryButton(
            label: 'Riprova',
            onPressed: () => ref.read(currentUserProvider.notifier).refresh(),
          ),
        ),
      ),
      data: (user) {
        if (user == null) return const _GuestAccount();
        return ListView(
          padding: const EdgeInsets.only(bottom: 32),
          children: [
            const ScreenHeader(title: 'Account'),
            _Profile(user: user),
            const SizedBox(height: 24),
            _PlanCard(user: user),
            const _Group('Supporto'),
            ListTile(
              leading: const Icon(Icons.chat_bubble_outline_rounded),
              title: const Text('Invia un feedback'),
              onTap: () => _openFeedback(context, ref),
            ),
            ListTile(
              leading: const Icon(Icons.mail_outline_rounded),
              title: const Text('Scrivi al supporto'),
              subtitle: const Text(AppConfig.supportEmail),
              onTap: () => launchUrl(
                  Uri(scheme: 'mailto', path: AppConfig.supportEmail)),
            ),
            const _Group('Informazioni'),
            ListTile(
              leading: const Icon(Icons.description_outlined),
              title: const Text('Termini di servizio'),
              onTap: () => launchUrl(Uri.parse(AppConfig.termsUrl),
                  mode: LaunchMode.inAppBrowserView),
            ),
            ListTile(
              leading: const Icon(Icons.shield_outlined),
              title: const Text('Informativa privacy'),
              onTap: () => launchUrl(Uri.parse(AppConfig.privacyUrl),
                  mode: LaunchMode.inAppBrowserView),
            ),
            const _Group('Accesso'),
            ListTile(
              leading: const Icon(Icons.logout_rounded),
              title: const Text('Esci'),
              onTap: () => _confirmSignOut(context, ref),
            ),
            ListTile(
              leading: const Icon(Icons.person_remove_outlined,
                  color: AppColors.danger),
              title: Text('Elimina account',
                  style: AppType.body.copyWith(color: AppColors.danger)),
              onTap: () => _confirmDelete(context, ref),
            ),
          ],
        );
      },
    );
  }

  Future<void> _confirmSignOut(BuildContext context, WidgetRef ref) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Uscire dall’account?'),
        content: const Text(
            'La libreria e i download restano su questo telefono. Plus torna attivo quando rientri.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Annulla'),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Esci'),
          ),
        ],
      ),
    );
    if (ok == true) {
      await ref.read(currentUserProvider.notifier).signOut();
    }
  }

  Future<void> _confirmDelete(BuildContext context, WidgetRef ref) async {
    final isPremium = ref.read(isPlusProvider);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Eliminare l’account?'),
        content: Text(
          'Cancelliamo per sempre l’account e i dati salvati sul server. Non si può annullare. La libreria su questo telefono resta.'
          '${isPremium ? '\n\nL’abbonamento non si disdice da solo: disdicilo prima dallo store.' : ''}',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Annulla'),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Elimina',
                style: TextStyle(color: AppColors.danger)),
          ),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await ref.read(currentUserProvider.notifier).deleteAccount();
    } catch (_) {
      if (context.mounted) {
        showErrorToast(context,
            'Account non eliminato. Riprova o scrivi a ${AppConfig.supportEmail}.');
      }
    }
  }

  Future<void> _openFeedback(BuildContext context, WidgetRef ref) async {
    final messageCtrl = TextEditingController();
    final sent = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) {
        var sending = false;
        return StatefulBuilder(
          builder: (ctx, setSheet) => Padding(
            padding: EdgeInsets.fromLTRB(
                20, 0, 20, 20 + MediaQuery.viewInsetsOf(ctx).bottom),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('Invia un feedback',
                    style: AppType.heading.copyWith(fontSize: 20)),
                const SizedBox(height: 6),
                const Text(
                  'Cosa funziona, cosa manca, cosa si rompe. Leggiamo tutto.',
                  style: AppType.secondary,
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: messageCtrl,
                  autofocus: true,
                  minLines: 4,
                  maxLines: 8,
                  textCapitalization: TextCapitalization.sentences,
                  style: AppType.body,
                  decoration: const InputDecoration(
                    hintText: 'Scrivi qui il tuo messaggio',
                  ),
                ),
                const SizedBox(height: 16),
                PrimaryButton(
                  label: 'Invia',
                  loading: sending,
                  onPressed: () async {
                    final message = messageCtrl.text.trim();
                    if (message.isEmpty) return;
                    setSheet(() => sending = true);
                    try {
                      await ref
                          .read(supabaseServiceProvider)
                          .submitFeedback(message: message);
                      if (ctx.mounted) Navigator.of(ctx).pop(true);
                    } catch (_) {
                      setSheet(() => sending = false);
                      if (ctx.mounted) {
                        showErrorToast(
                            ctx, 'Messaggio non inviato. Riprova più tardi.');
                      }
                    }
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
    if (sent == true && context.mounted) {
      showToast(context, 'Grazie, messaggio inviato',
          icon: Icons.check_rounded);
    }
  }
}

/// Account tab without an account: the app works fully without one, so it
/// only explains what signing in is for (Plus) and offers it.
class _GuestAccount extends StatelessWidget {
  const _GuestAccount();

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.only(bottom: 32),
      children: [
        const ScreenHeader(title: 'Account'),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Nessun account, nessun problema',
                  style: AppType.heading.copyWith(fontSize: 19)),
              const SizedBox(height: 6),
              const Text(
                'Libreria, playlist e download restano su questo telefono. '
                'Accedi solo se vuoi Videospot Plus: puoi farlo quando vuoi.',
                style: AppType.secondary,
              ),
              const SizedBox(height: 16),
              const GoogleSignInButton(),
            ],
          ),
        ),
        const SizedBox(height: 24),
        const _PlanCard(user: null),
        const _Group('Supporto'),
        ListTile(
          leading: const Icon(Icons.mail_outline_rounded),
          title: const Text('Scrivi al supporto'),
          subtitle: const Text(AppConfig.supportEmail),
          onTap: () =>
              launchUrl(Uri(scheme: 'mailto', path: AppConfig.supportEmail)),
        ),
        const _Group('Informazioni'),
        ListTile(
          leading: const Icon(Icons.description_outlined),
          title: const Text('Termini di servizio'),
          onTap: () => launchUrl(Uri.parse(AppConfig.termsUrl),
              mode: LaunchMode.inAppBrowserView),
        ),
        ListTile(
          leading: const Icon(Icons.shield_outlined),
          title: const Text('Informativa privacy'),
          onTap: () => launchUrl(Uri.parse(AppConfig.privacyUrl),
              mode: LaunchMode.inAppBrowserView),
        ),
      ],
    );
  }
}

class _Profile extends StatelessWidget {
  const _Profile({required this.user});
  final AppUser user;

  @override
  Widget build(BuildContext context) {
    final initials = user.name
        .trim()
        .split(RegExp(r'\s+'))
        .where((s) => s.isNotEmpty)
        .take(2)
        .map((s) => s[0].toUpperCase())
        .join();
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          CircleAvatar(
            radius: 28,
            backgroundColor: AppColors.slate,
            foregroundImage:
                user.avatarUrl != null ? NetworkImage(user.avatarUrl!) : null,
            child: Text(
              initials.isEmpty ? '?' : initials,
              style: AppType.label.copyWith(fontSize: 18),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(user.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppType.label.copyWith(fontSize: 17)),
                Text(user.email,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppType.secondary),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PlanCard extends ConsumerWidget {
  const _PlanCard({required this.user});

  /// Null without an account: Plus then starts with signing in.
  final AppUser? user;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isPlus = ref.watch(isPlusProvider);
    final user = this.user;
    final end = user?.currentPeriodEnd;
    final date = end != null ? DateFormat('d MMMM y', 'it').format(end) : null;
    final detail = !isPlus || user == null
        ? 'Importa canali interi e sostieni lo sviluppo.'
        : user.billingIssue
            ? 'Problema col pagamento: controlla lo store.'
            : date == null
                ? 'Abbonamento attivo'
                : user.willRenew == false
                    ? 'Attivo fino al $date'
                    : user.isTrial
                        ? 'Prova gratuita fino al $date'
                        : 'Si rinnova il $date';
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Material(
        color: AppColors.graphite,
        borderRadius: BorderRadius.circular(AppTheme.radiusLg - 4),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => context.push('/premium'),
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isPlus ? 'Videospot Plus' : 'Piano gratuito',
                        style: AppType.heading.copyWith(fontSize: 19),
                      ),
                      const SizedBox(height: 4),
                      Text(detail, style: AppType.secondary),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                if (isPlus)
                  Icon(
                    user?.billingIssue ?? false
                        ? Icons.error_outline_rounded
                        : Icons.chevron_right_rounded,
                    color: user?.billingIssue ?? false
                        ? AppColors.danger
                        : AppColors.smoke,
                  )
                else
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    decoration: const ShapeDecoration(
                      color: AppColors.violet,
                      shape: StadiumBorder(),
                    ),
                    child: Text('Passa a Plus',
                        style: AppType.label.copyWith(fontSize: 13.5)),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Group extends StatelessWidget {
  const _Group(this.label);
  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 32, 20, 4),
      child: Semantics(
        header: true,
        child: Text(label,
            style: AppType.secondary.copyWith(fontWeight: FontWeight.w600)),
      ),
    );
  }
}
