import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../providers/subscription_provider.dart';
import '../providers/library_provider.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../theme/app_type.dart';
import '../widgets/banner.dart';
import '../widgets/buttons.dart';

class ImportScreen extends ConsumerStatefulWidget {
  const ImportScreen({super.key, this.sharedLink});

  /// A link shared from another app (YouTube > Condividi > Videospot): it is
  /// filled in and added right away, so nothing has to be pasted.
  final String? sharedLink;

  @override
  ConsumerState<ImportScreen> createState() => _ImportScreenState();
}

class _ImportScreenState extends ConsumerState<ImportScreen> {
  final _urlCtrl = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _isChannel = false;
  bool _busy = false;
  String? _hint;
  bool _limitReached = false;

  @override
  void initState() {
    super.initState();
    final shared = widget.sharedLink;
    if (shared == null) return;
    _urlCtrl.text = shared;
    _isChannel = _looksLikeChannel(shared);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      // A channel needs Plus: rather than jumping to the paywall, leave the
      // link here with the switch on, so the user decides.
      if (_isChannel && !ref.read(isPlusProvider)) {
        _formKey.currentState?.validate();
        return;
      }
      _submit();
    });
  }

  @override
  void dispose() {
    _urlCtrl.dispose();
    super.dispose();
  }

  static bool _looksLikeChannel(String text) =>
      text.contains('/@') ||
      text.contains('/channel/') ||
      text.contains('/c/') ||
      text.contains('/user/');

  Future<void> _paste() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    final text = data?.text?.trim();
    if (text == null || text.isEmpty) return;
    setState(() {
      _urlCtrl.text = text;
      _isChannel = _looksLikeChannel(text);
    });
    _formKey.currentState?.validate();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final url = _urlCtrl.text.trim();

    if (_isChannel) {
      if (!ref.read(isPlusProvider)) {
        context.push('/premium');
        return;
      }
    }

    setState(() {
      _busy = true;
      _hint = null;
      _limitReached = false;
    });
    try {
      final r = await ref
          .read(libraryProvider.notifier)
          .importUrl(url, isChannel: _isChannel);
      if (!mounted) return;
      setState(() => _limitReached = r['status'] == 'limit');
      switch (r['status']) {
        case 'success':
          final count = r['count'] as int? ?? 1;
          if (_isChannel && count == 0) {
            setState(() => _hint =
                'Hai già in libreria gli ultimi video di questo canale.');
            return;
          }
          showToast(
            context,
            _isChannel
                ? (count == 1
                    ? '1 video aggiunto alla libreria'
                    : '$count video aggiunti alla libreria')
                : 'Aggiunto alla libreria',
            icon: Icons.check_rounded,
          );
          context.pop();
        case 'limit':
          setState(() => _hint =
              'Con il piano gratuito puoi aggiungere fino a 10 video all’ora. '
              'Riprova più tardi, oppure passa a Plus per aggiungere senza limiti.');
        case 'not_found':
          setState(() => _hint = _isChannel
              ? 'Non troviamo questo canale. Copia il link dalla pagina del canale e riprova.'
              : 'Questo link non porta a un video disponibile. Controlla che sia pubblico e riprova.');
        case 'network_error':
          setState(() => _hint =
              'Connessione non riuscita. Controlla la rete e riprova.');
        default:
          setState(() => _hint =
              'Importazione non riuscita. Controlla la connessione e riprova.');
      }
    } catch (_) {
      if (mounted) {
        setState(() => _hint =
            'Importazione non riuscita. Controlla la connessione e riprova.');
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isPremium = ref.watch(isPlusProvider);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Chiudi',
          icon: const Icon(Icons.close_rounded),
          onPressed: () => context.pop(),
        ),
      ),
      body: SafeArea(
        top: false,
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
            children: [
              Semantics(
                header: true,
                child: const Text('Aggiungi un video', style: AppType.title),
              ),
              const SizedBox(height: 8),
              Text(
                'Su YouTube tocca Condividi e scegli Videospot: il video si aggiunge da solo. Oppure incolla qui il link.',
                style: AppType.secondary.copyWith(fontSize: 15),
              ),
              const SizedBox(height: 28),
              TextFormField(
                controller: _urlCtrl,
                keyboardType: TextInputType.url,
                autocorrect: false,
                style: AppType.body,
                textInputAction: TextInputAction.go,
                onFieldSubmitted: (_) => _submit(),
                decoration: InputDecoration(
                  hintText: 'youtube.com/watch?v=…',
                  prefixIcon: const Icon(Icons.link_rounded),
                  suffixIcon: Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: TextButton(
                      onPressed: _paste,
                      child: const Text('Incolla'),
                    ),
                  ),
                ),
                validator: (v) {
                  final s = (v ?? '').trim();
                  if (s.isEmpty) return 'Incolla un link per continuare.';
                  if (!s.contains('youtube.com') && !s.contains('youtu.be')) {
                    return 'Per ora funzionano solo i link di YouTube.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              Material(
                color: AppColors.graphite,
                borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                clipBehavior: Clip.antiAlias,
                child: SwitchListTile(
                  value: _isChannel,
                  onChanged: (v) => setState(() => _isChannel = v),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                  title: Row(
                    children: [
                      const Text('Importa tutto il canale', style: AppType.label),
                      if (!isPremium) ...[
                        const SizedBox(width: 8),
                        const _PlusTag(),
                      ],
                    ],
                  ),
                  subtitle: const Text(
                    'Aggiunge gli ultimi video pubblicati dal canale.',
                  ),
                ),
              ),
              if (_hint != null) ...[
                const SizedBox(height: 16),
                MessageBanner(message: _hint!, tone: BannerTone.info),
              ],
              if (_limitReached && !isPremium) ...[
                const SizedBox(height: 12),
                SecondaryButton(
                  label: 'Scopri Plus',
                  onPressed: () => context.push('/premium'),
                ),
              ],
              const SizedBox(height: 28),
              PrimaryButton(
                label: _isChannel ? 'Importa canale' : 'Aggiungi alla libreria',
                loading: _busy,
                onPressed: _busy ? null : _submit,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PlusTag extends StatelessWidget {
  const _PlusTag();
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.lilac.withValues(alpha: 0.6)),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        'Plus',
        style: AppType.caption.copyWith(
          color: AppColors.lilac,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
