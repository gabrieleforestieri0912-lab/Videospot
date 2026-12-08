import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../models/video.dart';
import '../providers/download_provider.dart';
import '../providers/library_provider.dart';
import '../providers/player_provider.dart';
import '../theme/app_colors.dart';
import '../theme/app_motion.dart';
import '../theme/app_type.dart';
import '../widgets/buttons.dart';
import '../widgets/motion.dart';
import '../widgets/screen_header.dart';
import '../widgets/video_sheet.dart';
import '../widgets/video_tile.dart';

enum _Filter { all, favorites, unfinished, downloaded }

class GalleryScreen extends ConsumerStatefulWidget {
  const GalleryScreen({super.key});

  @override
  ConsumerState<GalleryScreen> createState() => _GalleryScreenState();
}

class _GalleryScreenState extends ConsumerState<GalleryScreen> {
  _Filter _filter = _Filter.all;

  /// The list staggers in once, the first time it shows. After that (rows
  /// built by scrolling, filter changes, refreshes) items appear at once:
  /// the library is opened many times a day and should never make you wait.
  bool _entered = false;
  bool _entering = false;

  void _markEntered() {
    if (_entering) return;
    _entering = true;
    Future.delayed(
      AppMotion.standard + AppMotion.stagger * AppMotion.staggerMax,
      () {
        if (mounted) setState(() => _entered = true);
      },
    );
  }

  void _play(Video video, List<Video> queue) {
    // Start loading in the background and open the player immediately:
    // resolving the stream URL can take seconds, and blocking the tap on it
    // made the app look frozen.
    unawaited(
      ref
          .read(playerControllerProvider.notifier)
          .play(video: video, queue: queue)
          .catchError((_) {}),
    );
    context.push('/player');
  }

  List<Video> _apply(List<Video> all) => switch (_filter) {
        _Filter.all => all,
        _Filter.favorites => all.where((v) => v.isFavorite).toList(),
        _Filter.unfinished => all
            .where((v) => !v.completed && v.progressPosition > 0)
            .toList(),
        _Filter.downloaded => all
            .where((v) => ref.read(downloadsProvider)[v.youtubeId]?.done ?? false)
            .toList(),
      };

  @override
  Widget build(BuildContext context) {
    final libraryAsync = ref.watch(libraryProvider);
    ref.watch(downloadsProvider);

    return libraryAsync.when(
      loading: () => const LoadingShimmerList(),
      error: (e, _) => Center(
        child: EmptyState(
          icon: Icons.cloud_off_rounded,
          title: 'Libreria non disponibile',
          message: 'Non riusciamo a leggere la libreria. Riprova.',
          action: SecondaryButton(
            label: 'Riprova',
            onPressed: () => ref.read(libraryProvider.notifier).refresh(),
          ),
        ),
      ),
      data: (videos) {
        if (videos.isEmpty) {
          return Center(
            child: EmptyState(
              icon: Icons.graphic_eq_rounded,
              title: 'La libreria è vuota',
              message:
                  'Su YouTube tocca Condividi e scegli Videospot: lo ascolti qui, anche a schermo spento.',
              action: PrimaryButton(
                label: 'Aggiungi il primo video',
                icon: Icons.add_rounded,
                onPressed: () => context.push('/import'),
              ),
            ),
          );
        }
        final shown = _apply(videos);
        _markEntered();
        return RefreshIndicator(
          color: AppColors.paper,
          backgroundColor: AppColors.graphite,
          onRefresh: () => ref.read(libraryProvider.notifier).refresh(),
          child: CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: ScreenHeader(
                  title: 'Libreria',
                  subtitle: _summary(videos),
                  action: IconButton(
                    tooltip: 'Aggiungi video',
                    onPressed: () => context.push('/import'),
                    icon: const Icon(Icons.add_rounded, size: 28),
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: SizedBox(
                  height: 44,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    children: [
                      for (final f in _Filter.values) ...[
                        ChoiceChip(
                          label: Text(_filterLabel(f)),
                          selected: _filter == f,
                          onSelected: (_) => setState(() => _filter = f),
                        ),
                        const SizedBox(width: 8),
                      ],
                    ],
                  ),
                ),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 8)),
              if (shown.isEmpty)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 32, 20, 0),
                    child: Text(
                      switch (_filter) {
                        _Filter.favorites =>
                          'Nessun preferito. Tocca il cuore nel player per salvarne uno.',
                        _Filter.downloaded =>
                          'Nessun download. Dal menu ⋮ di un video scegli Scarica: poi lo ascolti anche senza rete.',
                        _ => 'Niente da finire: hai ascoltato tutto fino in fondo.',
                      },
                      style: AppType.secondary,
                    ),
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.only(bottom: 24),
                  sliver: SliverList.builder(
                    itemCount: shown.length,
                    itemBuilder: (context, i) {
                      final v = shown[i];
                      return StaggeredEntrance(
                        index: i,
                        animate: !_entered,
                        child: VideoTile(
                          video: v,
                          onTap: () => _play(v, shown),
                          onMore: () => showVideoActions(context, ref, v),
                          onLongPress: () => showVideoActions(context, ref, v),
                        ),
                      );
                    },
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  static String _filterLabel(_Filter f) => switch (f) {
        _Filter.all => 'Tutti',
        _Filter.favorites => 'Preferiti',
        _Filter.unfinished => 'Da finire',
        _Filter.downloaded => 'Scaricati',
      };

  static String _summary(List<Video> videos) {
    final seconds = videos.fold<int>(0, (s, v) => s + v.durationSeconds);
    final h = seconds ~/ 3600;
    final m = (seconds % 3600) ~/ 60;
    final count = videos.length == 1 ? '1 video' : '${videos.length} video';
    if (seconds == 0) return count;
    final length = h > 0 ? '$h h $m min' : '$m min';
    return '$count, $length di ascolto';
  }
}
