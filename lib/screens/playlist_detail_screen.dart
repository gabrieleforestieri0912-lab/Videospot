import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../models/playlist.dart';
import '../models/video.dart';
import '../providers/player_provider.dart';
import '../providers/playlist_provider.dart';
import '../theme/app_colors.dart';
import '../theme/app_type.dart';
import '../widgets/buttons.dart';
import '../widgets/screen_header.dart';
import '../widgets/video_sheet.dart';
import '../widgets/video_tile.dart';

class PlaylistDetailScreen extends ConsumerWidget {
  const PlaylistDetailScreen({super.key, required this.playlistId});
  final String playlistId;

  Playlist? _find(List<Playlist> list) {
    for (final p in list) {
      if (p.id == playlistId) return p;
    }
    return null;
  }

  void _play(BuildContext context, WidgetRef ref, Video v, List<Video> q) {
    unawaited(ref
        .read(playerControllerProvider.notifier)
        .play(video: v, queue: q)
        .catchError((_) {}));
    context.push('/player');
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(playlistsProvider);
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Indietro',
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.go('/playlists'),
        ),
      ),
      body: state.when(
        loading: () => const LoadingShimmerList(),
        error: (e, _) => Center(
          child: EmptyState(
            icon: Icons.cloud_off_rounded,
            title: 'Playlist non disponibile',
            message: 'Controlla la connessione e riprova.',
            action: SecondaryButton(
              label: 'Riprova',
              onPressed: () => ref.read(playlistsProvider.notifier).refresh(),
            ),
          ),
        ),
        data: (list) {
          final p = _find(list);
          if (p == null) {
            return const Center(
              child: EmptyState(
                icon: Icons.search_off_rounded,
                title: 'Playlist non trovata',
                message: 'Forse è stata eliminata da un altro dispositivo.',
              ),
            );
          }
          final n = p.videos.length;
          return CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: ScreenHeader(
                  title: p.name,
                  subtitle: n == 1 ? '1 brano' : '$n brani',
                ),
              ),
              if (p.videos.isEmpty)
                const SliverFillRemaining(
                  hasScrollBody: false,
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(20, 16, 20, 0),
                    child: Text(
                      'Vuota per ora. Dal player tocca “Aggiungi a una playlist” per riempirla.',
                      style: AppType.secondary,
                    ),
                  ),
                )
              else ...[
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
                    child: Row(
                      children: [
                        Expanded(
                          child: PrimaryButton(
                            label: 'Riproduci',
                            icon: Icons.play_arrow_rounded,
                            onPressed: () =>
                                _play(context, ref, p.videos.first, p.videos),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: SecondaryButton(
                            label: 'Casuale',
                            icon: Icons.shuffle_rounded,
                            onPressed: () {
                              final q = [...p.videos]..shuffle();
                              _play(context, ref, q.first, q);
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.only(bottom: 24),
                  sliver: SliverList.builder(
                    itemCount: n,
                    itemBuilder: (_, i) {
                      final v = p.videos[i];
                      return VideoTile(
                        video: v,
                        onTap: () => _play(context, ref, v, p.videos),
                        onMore: () => _rowActions(context, ref, p, v),
                      );
                    },
                  ),
                ),
              ],
            ],
          );
        },
      ),
    );
  }

  Future<void> _rowActions(
      BuildContext context, WidgetRef ref, Playlist p, Video v) {
    return showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SheetTitle(v.title),
            ListTile(
              leading: const Icon(Icons.remove_circle_outline_rounded,
                  color: AppColors.danger),
              title: Text('Togli da questa playlist',
                  style: AppType.body.copyWith(color: AppColors.danger)),
              onTap: () async {
                Navigator.of(ctx).pop();
                await ref
                    .read(playlistsProvider.notifier)
                    .removeVideo(playlistId: p.id, videoId: v.id);
              },
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}
