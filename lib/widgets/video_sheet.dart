import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/video.dart';
import '../providers/download_provider.dart';
import '../providers/library_provider.dart';
import '../providers/playlist_provider.dart';
import '../theme/app_colors.dart';
import '../theme/app_type.dart';
import 'artwork.dart';
import 'buttons.dart';

/// Title row used at the top of every bottom sheet.
class SheetTitle extends StatelessWidget {
  const SheetTitle(this.text, {super.key, this.subtitle});
  final String text;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(text, style: AppType.heading.copyWith(fontSize: 20)),
          if (subtitle != null) ...[
            const SizedBox(height: 4),
            Text(subtitle!, style: AppType.secondary),
          ],
        ],
      ),
    );
  }
}

/// Actions for one video: favourite, add to playlist, remove.
Future<void> showVideoActions(
  BuildContext context,
  WidgetRef ref,
  Video video, {
  VoidCallback? onRemoved,
}) {
  return showModalBottomSheet<void>(
    context: context,
    builder: (ctx) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
            child: Row(
              children: [
                SizedBox(
                  width: 72,
                  height: 40.5,
                  child: Artwork(url: video.thumbnailUrl, radius: 6),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(video.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppType.label),
                      Text(video.channelName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppType.secondary),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const Divider(),
          ListTile(
            leading: Icon(
              video.isFavorite
                  ? Icons.favorite_rounded
                  : Icons.favorite_border_rounded,
            ),
            title: Text(video.isFavorite
                ? 'Togli dai preferiti'
                : 'Aggiungi ai preferiti'),
            onTap: () {
              Navigator.of(ctx).pop();
              ref
                  .read(libraryProvider.notifier)
                  .toggleFavorite(video.id)
                  .catchError((Object _) {
                if (context.mounted) {
                  showErrorToast(context, 'Preferito non salvato. Riprova.');
                }
              });
            },
          ),
          _DownloadTile(video: video, sheetContext: ctx, context: context),
          ListTile(
            leading: const Icon(Icons.playlist_add_rounded),
            title: const Text('Aggiungi a una playlist'),
            onTap: () {
              Navigator.of(ctx).pop();
              showPlaylistPicker(context, ref, video);
            },
          ),
          ListTile(
            leading: const Icon(Icons.delete_outline_rounded,
                color: AppColors.danger),
            title: Text('Rimuovi dalla libreria',
                style: AppType.body.copyWith(color: AppColors.danger)),
            onTap: () async {
              Navigator.of(ctx).pop();
              await ref.read(libraryProvider.notifier).deleteVideo(video.id);
              onRemoved?.call();
            },
          ),
          const SizedBox(height: 8),
        ],
      ),
    ),
  );
}

/// Download for listening offline, its progress, or removing it.
class _DownloadTile extends ConsumerWidget {
  const _DownloadTile({
    required this.video,
    required this.sheetContext,
    required this.context,
  });

  final Video video;
  final BuildContext sheetContext;

  /// The screen under the sheet, which outlives it (for the toasts).
  final BuildContext context;

  @override
  Widget build(BuildContext _, WidgetRef ref) {
    final status = ref.watch(downloadsProvider)[video.youtubeId];
    final downloads = ref.read(downloadsProvider.notifier);
    if (status == null) {
      return ListTile(
        leading: const Icon(Icons.download_rounded),
        title: const Text('Scarica per ascoltarlo offline'),
        onTap: () {
          Navigator.of(sheetContext).pop();
          downloads.download(video.youtubeId).then((_) {
            if (context.mounted) {
              showToast(context, 'Scaricato: lo ascolti anche senza rete',
                  icon: Icons.download_done_rounded);
            }
          }).catchError((Object _) {
            if (context.mounted) {
              showErrorToast(context,
                  'Download non riuscito. Controlla la connessione e riprova.');
            }
          });
        },
      );
    }
    if (!status.done) {
      final pct = ((status.progress ?? 0) * 100).round();
      return ListTile(
        leading: SizedBox(
          width: 24,
          height: 24,
          child: CircularProgressIndicator(
            value: status.progress == 0 ? null : status.progress,
            strokeWidth: 2.5,
          ),
        ),
        title: Text('Download in corso, $pct%'),
        trailing: TextButton(
          onPressed: () => downloads.cancel(video.youtubeId),
          child: const Text('Annulla'),
        ),
      );
    }
    return ListTile(
      leading: const Icon(Icons.download_done_rounded),
      title: const Text('Rimuovi il download'),
      subtitle: const Text('Il video resta in libreria'),
      onTap: () {
        Navigator.of(sheetContext).pop();
        downloads.remove(video.youtubeId);
      },
    );
  }
}

/// Lets the user drop [video] into one of their playlists.
Future<void> showPlaylistPicker(
  BuildContext context,
  WidgetRef ref,
  Video video,
) async {
  await ref.read(playlistsProvider.notifier).refresh();
  if (!context.mounted) return;
  final playlists = ref.read(playlistsProvider).valueOrNull ?? [];
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (ctx) => SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(ctx).height * 0.7,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SheetTitle('Aggiungi a una playlist'),
            if (playlists.isEmpty)
              const Padding(
                padding: EdgeInsets.fromLTRB(20, 0, 20, 24),
                child: Text(
                  'Non hai ancora playlist. Creane una dalla scheda Playlist.',
                  style: AppType.secondary,
                ),
              )
            else
              Flexible(
                child: ListView(
                  shrinkWrap: true,
                  children: [
                    for (final p in playlists)
                      ListTile(
                        leading: const Icon(Icons.queue_music_rounded),
                        title: Text(p.name),
                        subtitle: Text(_tracks(p.videos.length)),
                        onTap: () async {
                          Navigator.of(ctx).pop();
                          await ref
                              .read(playlistsProvider.notifier)
                              .addVideo(playlistId: p.id, videoId: video.id);
                          if (context.mounted) {
                            showToast(context, 'Aggiunto a ${p.name}',
                                icon: Icons.check_rounded);
                          }
                        },
                      ),
                  ],
                ),
              ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    ),
  );
}

String _tracks(int n) => n == 1 ? '1 brano' : '$n brani';
