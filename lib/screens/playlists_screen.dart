import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../models/playlist.dart';
import '../providers/playlist_provider.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../theme/app_type.dart';
import '../widgets/artwork.dart';
import '../widgets/buttons.dart';
import '../widgets/screen_header.dart';
import '../widgets/video_sheet.dart';

class PlaylistsScreen extends ConsumerWidget {
  const PlaylistsScreen({super.key});

  Future<void> _create(BuildContext context, WidgetRef ref) async {
    final name = await askPlaylistName(context);
    if (name == null || name.trim().isEmpty) return;
    await ref.read(playlistsProvider.notifier).create(name: name.trim());
    if (context.mounted) {
      showToast(context, 'Playlist creata', icon: Icons.check_rounded);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(playlistsProvider);
    final createButton = IconButton(
      tooltip: 'Nuova playlist',
      onPressed: () => _create(context, ref),
      icon: const Icon(Icons.add_rounded, size: 28),
    );

    return state.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(
        child: EmptyState(
          icon: Icons.cloud_off_rounded,
          title: 'Playlist non disponibili',
          message: 'Controlla la connessione e riprova.',
          action: SecondaryButton(
            label: 'Riprova',
            onPressed: () => ref.read(playlistsProvider.notifier).refresh(),
          ),
        ),
      ),
      data: (playlists) => RefreshIndicator(
        color: AppColors.paper,
        backgroundColor: AppColors.graphite,
        onRefresh: () => ref.read(playlistsProvider.notifier).refresh(),
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: ScreenHeader(title: 'Playlist', action: createButton),
            ),
            if (playlists.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: Center(
                  child: EmptyState(
                    icon: Icons.queue_music_rounded,
                    title: 'Nessuna playlist',
                    message:
                        'Raggruppa i video per momento: allenamento, viaggio, studio.',
                    action: PrimaryButton(
                      label: 'Crea una playlist',
                      icon: Icons.add_rounded,
                      onPressed: () => _create(context, ref),
                    ),
                  ),
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.only(bottom: 24),
                sliver: SliverList.builder(
                  itemCount: playlists.length,
                  itemBuilder: (_, i) => _PlaylistRow(playlist: playlists[i]),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Bottom sheet asking for a playlist name. Returns null when dismissed.
Future<String?> askPlaylistName(BuildContext context, {String? initial}) {
  final ctrl = TextEditingController(text: initial);
  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    builder: (ctx) => Padding(
      padding: EdgeInsets.fromLTRB(
          20, 0, 20, 20 + MediaQuery.viewInsetsOf(ctx).bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(initial == null ? 'Nuova playlist' : 'Rinomina playlist',
              style: AppType.heading.copyWith(fontSize: 20)),
          const SizedBox(height: 16),
          TextField(
            controller: ctrl,
            autofocus: true,
            textCapitalization: TextCapitalization.sentences,
            style: AppType.body,
            decoration: const InputDecoration(hintText: 'Es. Viaggio in treno'),
            onSubmitted: (v) => Navigator.of(ctx).pop(v),
          ),
          const SizedBox(height: 16),
          PrimaryButton(
            label: initial == null ? 'Crea playlist' : 'Salva',
            onPressed: () => Navigator.of(ctx).pop(ctrl.text),
          ),
        ],
      ),
    ),
  );
}

class _PlaylistRow extends ConsumerWidget {
  const _PlaylistRow({required this.playlist});
  final Playlist playlist;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final n = playlist.videos.length;
    final covers = playlist.videos.take(4).map((v) => v.thumbnailUrl).toList();

    return InkWell(
      onTap: () => context.go('/playlists/${playlist.id}'),
      onLongPress: () => _actions(context, ref),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 8, 8),
        child: Row(
          children: [
            SizedBox.square(
              dimension: 64,
              child: _Mosaic(urls: covers),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(playlist.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppType.label),
                  const SizedBox(height: 2),
                  Text(n == 0 ? 'Vuota' : n == 1 ? '1 brano' : '$n brani',
                      style: AppType.secondary),
                ],
              ),
            ),
            IconButton(
              tooltip: 'Altre azioni',
              onPressed: () => _actions(context, ref),
              icon: const Icon(Icons.more_vert, color: AppColors.smoke),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _actions(BuildContext context, WidgetRef ref) {
    return showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SheetTitle(playlist.name),
            ListTile(
              leading: const Icon(Icons.delete_outline_rounded,
                  color: AppColors.danger),
              title: Text('Elimina playlist',
                  style: AppType.body.copyWith(color: AppColors.danger)),
              subtitle: const Text('I video restano nella libreria.'),
              onTap: () {
                Navigator.of(ctx).pop();
                _confirmDelete(context, ref);
              },
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context, WidgetRef ref) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Eliminare “${playlist.name}”?'),
        content: const Text('I video restano nella libreria.'),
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
    if (ok == true) {
      await ref.read(playlistsProvider.notifier).delete(playlist.id);
    }
  }
}

/// Up to four thumbnails in a 2x2 grid: a playlist looks like what is in it.
class _Mosaic extends StatelessWidget {
  const _Mosaic({required this.urls});
  final List<String> urls;

  @override
  Widget build(BuildContext context) {
    if (urls.isEmpty) {
      return Container(
        decoration: BoxDecoration(
          color: AppColors.graphite,
          borderRadius: BorderRadius.circular(AppTheme.radiusSm),
        ),
        child: const Icon(Icons.queue_music_rounded, color: AppColors.smoke),
      );
    }
    if (urls.length < 4) return Artwork(url: urls.first);
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppTheme.radiusSm),
      child: GridView.count(
        crossAxisCount: 2,
        physics: const NeverScrollableScrollPhysics(),
        padding: EdgeInsets.zero,
        children: [for (final u in urls) Artwork(url: u, radius: 0)],
      ),
    );
  }
}
